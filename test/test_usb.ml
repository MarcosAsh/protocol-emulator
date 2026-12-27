open! Core
open Protocol_emulator
open Firmware
open Protocol_models

let%expect_test "usb low speed packets survive the wire" =
  (* The SETUP token to address 0, endpoint 0, and a DATA0 packet with its crc. *)
  let setup = [ 0x2d; 0x00; 0x10 ] in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes data) in
  let data0 = (0xc3 :: data) @ [ crc land 0xff; crc lsr 8 ] in
  let token_crc = Usb_ls.crc5 (List.take (Usb_ls.bits_of_bytes [ 0x00; 0x10 ]) 11) in
  let bit_period = 32 in
  let sniffer =
    List.fold
      [ setup; data0 ]
      ~init:(Usb_ls.Sniffer.create ~bit_period)
      ~f:(fun sniffer packet ->
        let idle = List.init 3 ~f:(fun _ -> Usb_ls.Line.J) in
        List.fold
          (Usb_ls.encode packet @ idle)
          ~init:sniffer
          ~f:(fun sniffer line ->
            let dp, dm =
              match line with
              | J -> 0, 1
              | K -> 1, 0
              | Se0 -> 0, 0
            in
            Fn.apply_n_times
              ~n:bit_period
              (fun s -> Usb_ls.Sniffer.step s ~dp ~dm)
              sniffer))
  in
  print_s
    [%message
      (token_crc : Int.Hex.t)
        (crc : Int.Hex.t)
        (Usb_ls.Sniffer.packets sniffer : int list list)];
  [%expect
    {|
    ((token_crc 0x2) (crc 0x94dd)
     ("Usb_ls.Sniffer.packets sniffer"
      ((45 0 16) (195 128 6 0 1 0 0 64 0 221 148))))
    |}]
;;

let%expect_test "usb sniffer drops a packet that is not stuffed" =
  let bit_period = 8 in
  let sniff lines =
    List.fold
      (List.init 3 ~f:(fun _ -> Usb_ls.Line.J) @ lines)
      ~init:(Usb_ls.Sniffer.create ~bit_period)
      ~f:(fun sniffer (line : Usb_ls.Line.t) ->
        let dp, dm =
          match line with
          | J -> 0, 1
          | K -> 1, 0
          | Se0 -> 0, 0
        in
        Fn.apply_n_times ~n:bit_period (fun s -> Usb_ls.Sniffer.step s ~dp ~dm) sniffer)
    |> Usb_ls.Sniffer.packets
  in
  let packet = [ 0xc3; 0xff; 0xff ] in
  (* NRZI with no stuff bits: a one holds the line, a zero toggles it. *)
  let _, unstuffed =
    List.fold_map
      (Usb_ls.bits_of_bytes (0x80 :: packet))
      ~init:Usb_ls.Line.J
      ~f:(fun line bit ->
        let line : Usb_ls.Line.t =
          match bit, line with
          | 1, line -> line
          | _, J -> K
          | _, (K | Se0) -> J
        in
        line, line)
  in
  let stuffed = sniff (Usb_ls.encode packet @ [ J ]) in
  let unstuffed = sniff (unstuffed @ [ Se0; Se0; J; J ]) in
  print_s [%message (stuffed : int list list) (unstuffed : int list list)];
  [%expect {| ((stuffed ((195 255 255))) (unstuffed ())) |}]
;;

let%expect_test "usb tx builds the crc and stuffs the get descriptor packet" =
  let bit_period = 32 in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let words =
    (bit_period :: 0x80 :: 0xc3 :: (List.length data - 1) :: data)
    @ [ 0x80; 0xc3; 0; 0xff ]
  in
  let t =
    Machine.create ~config:Usb.config ~program:(Timed_program.words Usb.tx) |> ok_exn
  in
  let feed (t : Machine.t) words =
    match words with
    | w :: rest when List.length t.tx_fifo < Machine.fifo_depth ->
      Machine.write_tx t w |> ok_exn, rest
    | words -> t, words
  in
  let rec loop (t : Machine.t) words sniffer n =
    if n = 0
    then t, sniffer
    else (
      let t, words = feed t words in
      let t = Machine.step t ~inputs:0 in
      let pin p = (t.pin_out lsr p) land 1 in
      let sniffer =
        Usb_ls.Sniffer.step sniffer ~dp:(pin Usb.dp_pin) ~dm:(pin Usb.dm_pin)
      in
      loop t words sniffer (n - 1))
  in
  let t, sniffer = loop t words (Usb_ls.Sniffer.create ~bit_period) (bit_period * 200) in
  print_s
    [%message
      (Usb_ls.Sniffer.packets sniffer : int list list) (t.fault : Machine.Fault.t)];
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer"
      ((195 128 6 0 1 0 0 64 0 221 148) (195 255 0 255)))
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

(* Every change of the line, including the EOP's SE0 and the J after it, lands on the bit
   grid the SYNC's first edge sets. USB 2.0 table 7-10 allows the EOP -40 to +100 ns
   (TLDEOP), which is under two cycles early at 48 MHz. *)
let%expect_test "usb tx keeps every line change on the bit grid, the eop's too" =
  let bit_period = 32 in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let words = bit_period :: 0x80 :: 0xc3 :: (List.length data - 1) :: data in
  let t =
    Machine.create ~config:Usb.config ~program:(Timed_program.words Usb.tx) |> ok_exn
  in
  let line (t : Machine.t) =
    let pin p = (t.pin_out lsr p) land 1 in
    pin Usb.dp_pin, pin Usb.dm_pin
  in
  let changes = Queue.create () in
  let rec loop (t : Machine.t) words cycle =
    if cycle < bit_period * 120
    then (
      let t, words =
        match words with
        | w :: rest when List.length t.tx_fifo < Machine.fifo_depth ->
          Machine.write_tx t w |> ok_exn, rest
        | words -> t, words
      in
      let after = Machine.step t ~inputs:0 in
      if not ([%equal: int * int] (line t) (line after))
      then Queue.enqueue changes (cycle, line after);
      loop after words (cycle + 1))
  in
  loop t words 0;
  let changes = Queue.to_list changes in
  let first = fst (List.nth_exn changes 1) in
  let off_grid =
    List.filter_map (List.drop changes 1) ~f:(fun (cycle, (dp, dm)) ->
      let off = (cycle - first) % bit_period in
      if off = 0 then None else Some (off - bit_period, dp, dm))
  in
  print_s [%message (List.length changes : int) (off_grid : (int * int * int) list)];
  [%expect {| (("List.length changes" 80) (off_grid ())) |}]
;;

let%expect_test "usb rx decodes, unstuffs and checks two packets" =
  let bit_period = 32 in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes data) in
  let data0 = (0xc3 :: data) @ [ crc land 0xff; crc lsr 8 ] in
  let ones = [ 0xc3; 0xff; 0x00; 0xff ] in
  let line_levels packet =
    List.concat_map
      (Usb_ls.encode packet @ List.init 4 ~f:(fun _ -> Usb_ls.Line.J))
      ~f:(fun line ->
        let dp, dm =
          match line with
          | J -> 0, 1
          | K -> 1, 0
          | Se0 -> 0, 0
        in
        List.init bit_period ~f:(fun _ ->
          (dp lsl Usb.rx_dp_pin) lor (dm lsl Usb.rx_dm_pin)))
  in
  let levels =
    List.init 40 ~f:(fun _ -> 1 lsl Usb.rx_dm_pin) @ line_levels data0 @ line_levels ones
  in
  let t =
    Machine.create
      ~config:Usb.rx_config
      ~program:(assemble (Usb.rx ~half_period:(bit_period / 2)))
    |> ok_exn
  in
  let t = Machine.write_tx t bit_period |> ok_exn in
  let t, words =
    List.fold levels ~init:(t, []) ~f:(fun (t, words) inputs ->
      let t = Machine.step t ~inputs in
      match Machine.read_rx t with
      | Some (w, t) -> t, w :: words
      | None -> t, words)
  in
  let words = List.rev words in
  let bytes = List.map words ~f:(fun w -> w lsr 8) in
  let residuals =
    List.filteri words ~f:(fun i _ ->
      i = List.length data0 + 1 || i = List.length words - 1)
  in
  let expected = List.map [ data0; ones ] ~f:Usb_ls.residual in
  print_s
    [%message
      (bytes : int list)
        (residuals : Int.Hex.t list)
        (expected : Int.Hex.t list)
        (t.fault : Machine.Fault.t)];
  [%expect
    {|
    ((bytes (128 195 128 6 0 1 0 0 64 0 221 148 140 128 195 255 0 255 234))
     (residuals (0x8ce4 0xea69)) (expected (0x8ce4 0xea69))
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "usb tx in lockstep" =
  let bit_period = 32 in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let sniffer = ref (Usb_ls.Sniffer.create ~bit_period) in
  let pending =
    ref ((0x80 :: 0xc3 :: (List.length data - 1) :: data) @ [ 0x80; 0xc3; 0; 0xff ])
  in
  let level = ref 0 in
  let host _ =
    match !pending with
    | w :: rest when !level < Machine.fifo_depth ->
      pending := rest;
      { Lockstep.Host.idle with tx = Some w; pop_rx = false }
    | _ -> Lockstep.Host.idle
  in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(bit_period * 200)
      ~config:Usb.config
      ~program:(Timed_program.words Usb.tx)
      ~preload:[ bit_period ]
      ~inputs:(fun _ -> 0)
      ~host
      ~react:(fun m ->
        level := List.length m.tx_fifo;
        let pin p = (m.pin_out lsr p) land 1 in
        sniffer := Usb_ls.Sniffer.step !sniffer ~dp:(pin Usb.dp_pin) ~dm:(pin Usb.dm_pin))
      ()
  in
  print_s [%message (Usb_ls.Sniffer.packets !sniffer : int list list)];
  [%expect
    {|
    ("lockstep held" (cycles 6400))
    ("Usb_ls.Sniffer.packets (!sniffer)"
     ((195 128 6 0 1 0 0 64 0 221 148) (195 255 0 255)))
    |}]
;;

let%expect_test "usb rx in lockstep" =
  let bit_period = 32 in
  let data = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ] in
  let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes data) in
  let packet = (0xc3 :: data) @ [ crc land 0xff; crc lsr 8 ] in
  let levels =
    List.init 40 ~f:(fun _ -> 1 lsl Usb.rx_dm_pin)
    @ List.concat_map
        (Usb_ls.encode packet @ List.init 4 ~f:(fun _ -> Usb_ls.Line.J))
        ~f:(fun line ->
          let dp, dm =
            match line with
            | J -> 0, 1
            | K -> 1, 0
            | Se0 -> 0, 0
          in
          List.init bit_period ~f:(fun _ ->
            (dp lsl Usb.rx_dp_pin) lor (dm lsl Usb.rx_dm_pin)))
    |> Array.of_list
  in
  let words = ref [] in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(Array.length levels)
      ~config:Usb.rx_config
      ~program:(assemble (Usb.rx ~half_period:(bit_period / 2)))
      ~preload:[ bit_period ]
      ~inputs:(fun n -> levels.(n))
      ~host:(fun _ -> { Lockstep.Host.idle with tx = None; pop_rx = true })
      ~react:(fun m ->
        match m.rx_fifo with
        | w :: _ -> words := w :: !words
        | [] -> ())
      ()
  in
  let bytes = List.rev_map !words ~f:(fun w -> w lsr 8) in
  print_s [%message (bytes : int list)];
  [%expect
    {|
    ("lockstep held" (cycles 3336))
    (bytes (128 195 128 6 0 1 0 0 64 0 221 148 140))
    |}]
;;

(* A sender off in rate, with its bit [num / den] of the receiver's, each bit starting on
   the first cycle at or after it is due. USB allows a low speed sender 1.5% off. The
   receiver re-anchors on every J-to-K edge, at most fourteen bits apart once stuffed, so
   the drift is that of fourteen bits. Eight-byte DATA0 packets of each byte, then 1s. *)
let%expect_test "usb rx follows a sender off in rate" =
  let bit_period = 32 in
  let level (line : Usb_ls.Line.t) =
    match line with
    | J -> 1 lsl Usb.rx_dm_pin
    | K -> 1 lsl Usb.rx_dp_pin
    | Se0 -> 0
  in
  let data payload =
    let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes payload) in
    (0xc3 :: payload) @ [ crc land 0xff; crc lsr 8 ]
  in
  let receive payloads ~num ~den =
    let packets = List.map payloads ~f:data in
    let lines =
      List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
      @ List.concat_map packets ~f:(fun packet -> Usb_ls.encode packet @ [ J; J ])
      @ List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
    in
    let start k = ((k * bit_period * num) + den - 1) / den in
    let levels =
      List.concat_mapi lines ~f:(fun k line ->
        List.init (start (k + 1) - start k) ~f:(fun _ -> level line))
    in
    let expected =
      List.concat_map packets ~f:(fun packet ->
        List.map (0x80 :: packet) ~f:(fun byte -> byte lsl 8) @ [ Usb_ls.residual packet ])
    in
    let t =
      Machine.create
        ~config:Usb.rx_config
        ~program:(assemble (Usb.rx ~half_period:(bit_period / 2)))
      |> ok_exn
    in
    let t = Machine.write_tx t bit_period |> ok_exn in
    let t, words =
      List.fold levels ~init:(t, []) ~f:(fun (t, words) inputs ->
        let t = Machine.step t ~inputs in
        match Machine.read_rx t with
        | Some (word, t) -> t, word :: words
        | None -> t, words)
    in
    [%equal: int list] (List.rev words) expected, t.fault.missed_deadline
  in
  let every_byte = List.chunks_of (List.init 256 ~f:Fn.id) ~length:8 in
  let all_ones = List.init 4 ~f:(fun _ -> List.init 8 ~f:(fun _ -> 0xff)) in
  printf "%-10s %-10s %-10s %s\n" "sender" "every byte" "all ones" "missed";
  List.iter
    [ "4% fast", 24, 25
    ; "2.5% fast", 39, 40
    ; "2% fast", 49, 50
    ; "1.5% fast", 197, 200
    ; "exact", 1, 1
    ; "1.5% slow", 203, 200
    ; "3% slow", 103, 100
    ; "4% slow", 26, 25
    ]
    ~f:(fun (sender, num, den) ->
      let every_ok, every_missed = receive every_byte ~num ~den in
      let ones_ok, ones_missed = receive all_ones ~num ~den in
      let intact ok = if ok then "intact" else "garbled" in
      printf
        "%-10s %-10s %-10s %b\n"
        sender
        (intact every_ok)
        (intact ones_ok)
        (every_missed || ones_missed));
  [%expect
    {|
    sender     every byte all ones   missed
    4% fast    garbled    garbled    false
    2.5% fast  garbled    garbled    false
    2% fast    intact     intact     false
    1.5% fast  intact     intact     false
    exact      intact     intact     false
    1.5% slow  intact     intact     false
    3% slow    intact     intact     false
    4% slow    garbled    garbled    false
    |}]
;;

(* D+ and D- as a wire: the device wins where it drives, otherwise the host's level. *)
let usb_bus (t : Machine.t) ~host =
  let pin n = if (t.pin_dir lsr n) land 1 = 1 then (t.pin_out lsr n) land 1 else host n in
  pin Usb.device_dp_pin, pin Usb.device_dm_pin
;;

let simulate_device ?(drain = true) ~program ~queue (lines : Usb_ls.Line.t list) =
  let bit_period = 32 in
  let t = Machine.create ~config:Usb.device_config ~program |> ok_exn in
  let t =
    List.fold (bit_period :: queue) ~init:t ~f:(fun t word ->
      Machine.write_tx t word |> ok_exn)
  in
  let words = ref [] in
  let levels =
    List.concat_map lines ~f:(fun line ->
      let level =
        match line with
        | J -> 0, 1
        | K -> 1, 0
        | Se0 -> 0, 0
      in
      List.init bit_period ~f:(fun _ -> level))
  in
  (* Reply delay per spec: host SE0 end to device's first K, 2 to 6.5 bit times. *)
  let host_se0_ends = ref 0 in
  let replied = ref true in
  let reply_delays = ref [] in
  let cycle = ref 0 in
  let t, sniffer =
    List.fold
      levels
      ~init:(t, Usb_ls.Sniffer.create ~bit_period)
      ~f:(fun (t, sniffer) (dp, dm) ->
        Int.incr cycle;
        if dp = 0 && dm = 0
        then (
          host_se0_ends := !cycle + 1;
          replied := false);
        let host n = if n = Usb.device_dp_pin then dp else dm in
        let inputs = (dp lsl Usb.device_dp_pin) lor (dm lsl Usb.device_dm_pin) in
        let t = Machine.step t ~inputs in
        let t =
          match if drain then Machine.read_rx t else None with
          | Some (word, t) ->
            words := word :: !words;
            t
          | None -> t
        in
        let dp, dm = usb_bus t ~host in
        let drives = (t.pin_dir lsr Usb.device_dp_pin) land 1 = 1 in
        if drives && dp = 1 && not !replied
        then (
          replied := true;
          reply_delays := (!cycle - !host_se0_ends) :: !reply_delays);
        t, Usb_ls.Sniffer.step sniffer ~dp ~dm)
  in
  let reply_after_bit_times =
    List.rev_map !reply_delays ~f:(fun cycles ->
      Float.of_int cycles /. Float.of_int bit_period)
  in
  t, sniffer, reply_after_bit_times, List.rev !words
;;

let run_usb_device ?(queue = []) ~address packets ~idle =
  let program = assemble (Usb.device ~address ~half_period:16) in
  let lines =
    List.concat_map packets ~f:(fun packet ->
      List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
      @ Usb_ls.encode packet
      @ List.init idle ~f:(fun _ -> Usb_ls.Line.J))
  in
  let t, sniffer, reply_after_bit_times, words = simulate_device ~program ~queue lines in
  (* The first bit received is the top bit of a word. *)
  let reverse byte =
    List.init 8 ~f:(fun i -> ((byte lsr i) land 1) lsl (7 - i))
    |> List.sum (module Int) ~f:Fn.id
  in
  let tag, bytes =
    match words with
    | [] -> None, []
    | tag :: words ->
      ( Some tag
      , List.concat_map words ~f:(fun w -> [ reverse (w lsr 8); reverse (w land 0xff) ]) )
  in
  print_s
    [%message
      (Usb_ls.Sniffer.packets sniffer : int list list)
        (reply_after_bit_times : float list)
        (tag : int option)
        (bytes : int list)
        (t.irq : bool)
        (t.fault : Machine.Fault.t)]
;;

let%expect_test "usb device answers an IN for its address with NAK" =
  run_usb_device ~address:0 [ [ 0x69; 0x00; 0x10 ] ] ~idle:40;
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer" ((105 0 16) (90)))
     (reply_after_bit_times (2.625)) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let usb_token ?(endpoint = 0) ~pid ~address () =
  let bits =
    List.init 11 ~f:(fun i ->
      if i < 7 then (address lsr i) land 1 else (endpoint lsr (i - 7)) land 1)
  in
  [ pid
  ; address lor ((endpoint land 1) lsl 7)
  ; (endpoint lsr 1) lor (Usb_ls.crc5 bits lsl 3)
  ]
;;

let%expect_test "usb device ignores other addresses, bad token crcs and SETUP tokens" =
  let in_pid = 0x69 in
  run_usb_device ~address:0 [ usb_token ~pid:in_pid ~address:5 () ] ~idle:40;
  run_usb_device ~address:5 [ usb_token ~pid:in_pid ~address:5 () ] ~idle:40;
  run_usb_device ~address:0 [ [ in_pid; 0x00; 0x18 ] ] ~idle:40;
  run_usb_device ~address:0 [ usb_token ~pid:0x2d ~address:0 () ] ~idle:40;
  run_usb_device
    ~address:0
    [ usb_token ~pid:in_pid ~address:0 (); usb_token ~pid:in_pid ~address:0 () ]
    ~idle:40;
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer" ((105 5 208))) (reply_after_bit_times ())
     (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((105 5 208) (90)))
     (reply_after_bit_times (2.625)) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((105 0 24))) (reply_after_bit_times ())
     (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((45 0 16))) (reply_after_bit_times ())
     (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((105 0 16) (90) (105 0 16) (90)))
     (reply_after_bit_times (2.625 2.625)) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "usb device in lockstep" =
  let bit_period = 32 in
  let levels =
    List.concat_map
      [ usb_token ~pid:0x69 ~address:3 (); usb_token ~pid:0x69 ~address:0 () ]
      ~f:(fun packet ->
        List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
        @ Usb_ls.encode packet
        @ List.init 40 ~f:(fun _ -> Usb_ls.Line.J))
    |> List.concat_map ~f:(fun line ->
      let dp, dm =
        match (line : Usb_ls.Line.t) with
        | J -> 0, 1
        | K -> 1, 0
        | Se0 -> 0, 0
      in
      List.init bit_period ~f:(fun _ ->
        (dp lsl Usb.device_dp_pin) lor (dm lsl Usb.device_dm_pin)))
    |> Array.of_list
  in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(Array.length levels)
      ~config:Usb.device_config
      ~program:(assemble (Usb.device ~address:3 ~half_period:(bit_period / 2)))
      ~preload:[ bit_period ]
      ~inputs:(fun n -> levels.(n))
      ()
  in
  [%expect {| ("lockstep held" (cycles 5312)) |}]
;;

(* A data packet: PID, payload, CRC-16 low byte first. *)
let usb_data ~pid payload =
  let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes payload) in
  (pid :: payload) @ [ crc land 0xff; crc lsr 8 ]
;;

let get_descriptor = [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ]

let%expect_test "usb device takes a SETUP and its data and acknowledges" =
  run_usb_device
    ~address:0
    [ usb_token ~pid:0x2d ~address:0 (); usb_data ~pid:0xc3 get_descriptor ]
    ~idle:40;
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer"
      ((45 0 16) (195 128 6 0 1 0 0 64 0 221 148) (210)))
     (reply_after_bit_times (3.625)) (tag (1))
     (bytes (128 6 0 1 0 0 64 0 221 148 0 0)) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "usb device stays silent on a bad data crc, a status packet is fine" =
  let corrupt =
    List.mapi (usb_data ~pid:0xc3 get_descriptor) ~f:(fun i b ->
      if i = 3 then b lxor 0x10 else b)
  in
  run_usb_device ~address:0 [ usb_token ~pid:0x2d ~address:0 (); corrupt ] ~idle:40;
  run_usb_device
    ~address:0
    [ usb_token ~pid:0xe1 ~address:0 (); usb_data ~pid:0x4b [] ]
    ~idle:40;
  run_usb_device
    ~address:0
    [ usb_token ~pid:0x2d ~address:9 ()
    ; usb_data ~pid:0xc3 get_descriptor
    ; usb_token ~pid:0x69 ~address:0 ()
    ]
    ~idle:40;
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer"
      ((45 0 16) (195 128 6 16 1 0 0 64 0 221 148)))
     (reply_after_bit_times ()) (tag (1))
     (bytes (128 6 16 1 0 0 64 0 221 148 0 0)) (t.irq true)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((225 0 16) (75 0 0) (210)))
     (reply_after_bit_times (3.625)) (tag (2)) (bytes (0 0 0 0)) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer"
      ((45 9 152) (195 128 6 0 1 0 0 64 0 221 148) (105 0 16) (90)))
     (reply_after_bit_times (2.625)) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "usb device takes a SETUP in lockstep" =
  let bit_period = 32 in
  let levels =
    List.concat_map
      [ usb_token ~pid:0x2d ~address:0 ()
      ; usb_data ~pid:0xc3 get_descriptor
      ; usb_token ~pid:0x69 ~address:0 ()
      ]
      ~f:(fun packet ->
        List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
        @ Usb_ls.encode packet
        @ List.init 40 ~f:(fun _ -> Usb_ls.Line.J))
    |> List.concat_map ~f:(fun line ->
      let dp, dm =
        match (line : Usb_ls.Line.t) with
        | J -> 0, 1
        | K -> 1, 0
        | Se0 -> 0, 0
      in
      List.init bit_period ~f:(fun _ ->
        (dp lsl Usb.device_dp_pin) lor (dm lsl Usb.device_dm_pin)))
    |> Array.of_list
  in
  let program = assemble (Usb.device ~address:0 ~half_period:(bit_period / 2)) in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(Array.length levels)
      ~config:Usb.device_config
      ~program
      ~preload:[ bit_period ]
      ~inputs:(fun n -> levels.(n))
      ~host:(fun _ -> { Lockstep.Host.idle with pop_rx = true })
      ()
  in
  print_s [%message "program" ~words:(List.length program : int)];
  [%expect {|
    ("lockstep held" (cycles 10016))
    (program (words 388))
    |}]
;;

(* An IN reply: endpoint and PID, data bits and words, then the data two bytes per word,
   first byte low. *)
let usb_reply ?(endpoint = 0) ~pid payload =
  let rec words = function
    | [] -> []
    | [ a ] -> [ a ]
    | a :: b :: rest -> (a lor (b lsl 8)) :: words rest
  in
  let data = words payload in
  (endpoint lor (pid lsl 8))
  :: (8 * List.length payload lor (List.length data lsl 8))
  :: data
;;

let%test_unit "SET_ADDRESS leaves room for the first SETUP while the Pico is idle" =
  let program = assemble (Usb.live_device ~half_period:16) in
  let address = 16 in
  let queue = usb_reply ~pid:Usb.data1 [] @ [ Usb.device_token ~address ~endpoint:0 ] in
  let idle n = List.init n ~f:(fun _ -> Usb_ls.Line.J) in
  let poll = usb_token ~pid:0x69 ~address:0 () in
  let setup = usb_token ~pid:0x2d ~address () in
  let data = usb_data ~pid:0xc3 [ 0x80; 6; 0; 1; 0; 0; 18; 0 ] in
  let lines =
    idle 8
    @ Usb_ls.encode poll
    @ idle 41
    @ Usb_ls.encode [ Usb.ack ]
    (* 2 ms at 1.5 Mbit/s, measured from the end of the status ACK. *)
    @ idle 3000
    @ Usb_ls.encode setup
    @ idle 3
    @ Usb_ls.encode data
    @ idle 24
  in
  let t, sniffer, _, _ = simulate_device ~drain:false ~program ~queue lines in
  [%test_eq: int list list]
    (Usb_ls.Sniffer.packets sniffer)
    [ poll; usb_data ~pid:Usb.data1 []; [ Usb.ack ]; setup; data; [ Usb.ack ] ];
  [%test_eq: int list] t.rx_fifo [ 3; 1; 0x0160; 0x0080; 0; 0x4800; 0x072f; 0 ];
  assert (Machine.Fault.equal t.fault Machine.Fault.none)
;;

let%test_unit "SET_ADDRESS with a bad CRC leaves a marker for the host" =
  let program = assemble (Usb.live_device ~half_period:16) in
  let setup = usb_token ~pid:0x2d ~address:0 () in
  let packet = usb_data ~pid:0xc3 [ 0; 5; 16; 0; 0; 0; 0; 0 ] in
  let idle n = List.init n ~f:(fun _ -> Usb_ls.Line.J) in
  for bit = 0 to 15 do
    let bad =
      List.mapi packet ~f:(fun i byte ->
        if i = 9 + (bit / 8) then byte lxor (1 lsl (bit % 8)) else byte)
    in
    let lines = idle 8 @ Usb_ls.encode setup @ idle 3 @ Usb_ls.encode bad @ idle 24 in
    let t, _, delays, words = simulate_device ~program ~queue:[] lines in
    assert (List.is_empty delays && t.irq);
    [%test_eq: int] (List.length words) 7;
    assert (List.last_exn words <> 0)
  done
;;

let%test_unit "SET_ADDRESS changes both endpoints on the status ACK" =
  let program = assemble (Usb.live_device ~half_period:16) in
  let idle n = List.init n ~f:(fun _ -> Usb_ls.Line.J) in
  let poll address endpoint = usb_token ~pid:0x69 ~address ~endpoint () in
  let status = usb_data ~pid:Usb.data1 [] in
  let check address handshake accepted =
    let queue = usb_reply ~pid:Usb.data1 [] @ [ Usb.device_token ~address ~endpoint:0 ] in
    let active = if accepted then address else 0 in
    let other = if active = 0 then 1 else 0 in
    let polls = [ poll other 0; poll active 0; poll active 1 ] in
    let lines =
      idle 8
      @ Usb_ls.encode (poll 0 0)
      @ idle (5 + List.length (Usb_ls.encode status))
      @ handshake
      @ List.concat_map polls ~f:(fun p -> idle 4 @ Usb_ls.encode p @ idle 24)
    in
    let t, sniffer, delays, tags = simulate_device ~program ~queue lines in
    let packets = Usb_ls.Sniffer.packets sniffer in
    [%test_eq: int list list] (List.take packets 2) [ poll 0 0; status ];
    (* A broken EOP can also make the sniffer miss the next token. Count the device's
       replies on the pins, then decode the two addressed polls. *)
    [%test_eq: int] (List.length delays) 3;
    [%test_eq: int list list]
      (List.drop packets (List.length packets - 4))
      [ poll active 0; [ Usb.nak ]; poll active 1; [ Usb.nak ] ];
    [%test_eq: int list] tags [ (if accepted then 3 else 4) ];
    [%test_eq: int list] t.tx_fifo [];
    assert (Machine.Fault.equal t.fault Machine.Fault.none);
    assert (List.for_all delays ~f:(fun d -> Float.(d >= 2. && d <= 6.5)))
  in
  let ack = Usb_ls.encode [ Usb.ack ] in
  for address = 0 to 127 do
    check address ack true
  done;
  let reject packet = check 127 packet false in
  reject [];
  reject (Usb_ls.encode [ Usb.nak ]);
  for bit = 0 to 7 do
    reject (Usb_ls.encode [ Usb.ack lxor (1 lsl bit) ])
  done;
  List.iteri ack ~f:(fun i state ->
    List.iter
      Usb_ls.Line.[ J; K; Se0 ]
      ~f:(fun replacement ->
        if not (Usb_ls.Line.equal state replacement)
        then reject (List.mapi ack ~f:(fun j s -> if i = j then replacement else s))))
;;

let%expect_test "usb device answers an IN with the data the host queued" =
  let in_token = usb_token ~pid:0x69 ~address:0 () in
  let descriptor = [ 18; 1; 0x10; 1; 0; 0; 0; 8 ] in
  List.iter
    [ descriptor; [ 0xff; 0xff; 0xff; 0x7f ]; [ 0x2a ]; [] ]
    ~f:(fun payload ->
      run_usb_device
        ~queue:(usb_reply ~pid:0x4b payload)
        ~address:0
        [ in_token; [ 0xd2 ] ]
        ~idle:140;
      let crc = Usb_ls.crc16 (Usb_ls.bits_of_bytes payload) in
      print_s [%message "expected" ~crc:([ crc land 0xff; crc lsr 8 ] : int list)]);
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer"
      ((105 0 16) (75 18 1 16 1 0 0 0 8 17 119) (210)))
     (reply_after_bit_times (2.625)) (tag (3)) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (expected (crc (17 119)))
    (("Usb_ls.Sniffer.packets sniffer"
      ((105 0 16) (75 255 255 255 127 255 239) (210)))
     (reply_after_bit_times (2.625)) (tag (3)) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (expected (crc (255 239)))
    (("Usb_ls.Sniffer.packets sniffer" ((105 0 16) (75 42 193 96) (210)))
     (reply_after_bit_times (2.625)) (tag (3)) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (expected (crc (193 96)))
    (("Usb_ls.Sniffer.packets sniffer" ((105 0 16) (75 0 0) (210)))
     (reply_after_bit_times (2.625)) (tag (3)) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (expected (crc (0 0)))
    |}]
;;

let%expect_test "usb device answers an IN with queued data in lockstep" =
  let bit_period = 32 in
  let levels =
    List.concat_map
      [ usb_token ~pid:0x69 ~address:0 (); [ 0xd2 ]; usb_token ~pid:0x69 ~address:0 () ]
      ~f:(fun packet ->
        List.init 8 ~f:(fun _ -> Usb_ls.Line.J)
        @ Usb_ls.encode packet
        @ List.init 100 ~f:(fun _ -> Usb_ls.Line.J))
    |> List.concat_map ~f:(fun line ->
      let dp, dm =
        match (line : Usb_ls.Line.t) with
        | J -> 0, 1
        | K -> 1, 0
        | Se0 -> 0, 0
      in
      List.init bit_period ~f:(fun _ ->
        (dp lsl Usb.device_dp_pin) lor (dm lsl Usb.device_dm_pin)))
    |> Array.of_list
  in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(Array.length levels)
      ~config:Usb.device_config
      ~program:(assemble (Usb.device ~address:0 ~half_period:(bit_period / 2)))
      ~preload:(bit_period :: usb_reply ~pid:0x4b [ 0xff; 0xff; 0x7f; 0x2a ])
      ~inputs:(fun n -> levels.(n))
      ~host:(fun _ -> { Lockstep.Host.idle with pop_rx = true })
      ()
  in
  [%expect {| ("lockstep held" (cycles 13216)) |}]
;;

let%expect_test "usb device answers on endpoint 1 and on no other" =
  let report = [ 2; 0; 5; 0xfb ] in
  List.iter [ 1; 2; 9 ] ~f:(fun endpoint ->
    run_usb_device
      ~queue:(usb_reply ~endpoint:1 ~pid:0xc3 report)
      ~address:6
      [ usb_token ~endpoint ~pid:0x69 ~address:6 (); [ 0xd2 ] ]
      ~idle:100);
  [%expect
    {|
    (("Usb_ls.Sniffer.packets sniffer"
      ((105 134 32) (195 2 0 5 251 188 176) (210)))
     (reply_after_bit_times (2.625)) (tag (3)) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((105 6 185) (210)))
     (reply_after_bit_times ()) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    (("Usb_ls.Sniffer.packets sniffer" ((105 134 132) (210)))
     (reply_after_bit_times ()) (tag ()) (bytes ()) (t.irq false)
     (t.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

(* Both devices at address 0, with the word the live one takes behind each reply. *)
let devices =
  [ "usb_device", assemble (Usb.device ~address:0 ~half_period:16), []
  ; ( "live_device"
    , assemble (Usb.live_device ~half_period:16)
    , [ Usb.device_token ~address:0 ~endpoint:0 ] )
  ]
;;

(* A device with what it has sent and pushed. The state is a value, so one conversation
   can go on in many ways. *)
module Talk = struct
  type t =
    { machine : Machine.t
    ; sniffer : Usb_ls.Sniffer.t
    ; pushed : int list
    }

  let host t lines =
    List.concat_map lines ~f:(fun line -> List.init 32 ~f:(fun _ -> line))
    |> List.fold ~init:t ~f:(fun t (line : Usb_ls.Line.t) ->
      let dp, dm =
        match line with
        | J -> 0, 1
        | K -> 1, 0
        | Se0 -> 0, 0
      in
      let inputs = (dp lsl Usb.device_dp_pin) lor (dm lsl Usb.device_dm_pin) in
      let machine = Machine.step t.machine ~inputs in
      let machine, pushed =
        match Machine.read_rx machine with
        | Some (word, machine) -> machine, word :: t.pushed
        | None -> machine, t.pushed
      in
      (* only what the device drives, on an idle bus *)
      let dp, dm = usb_bus machine ~host:(fun n -> Bool.to_int (n = Usb.device_dm_pin)) in
      { machine; sniffer = Usb_ls.Sniffer.step t.sniffer ~dp ~dm; pushed })
  ;;

  let idle t count = host t (List.init count ~f:(fun _ -> Usb_ls.Line.J))
  let send t packet ~idle:count = idle (host t (Usb_ls.encode packet)) count

  let start ?(queue = []) program =
    let machine = Machine.create ~config:Usb.device_config ~program |> ok_exn in
    let machine =
      List.fold (32 :: queue) ~init:machine ~f:(fun machine word ->
        Machine.write_tx machine word |> ok_exn)
    in
    idle { machine; sniffer = Usb_ls.Sniffer.create ~bit_period:32; pushed = [] } 8
  ;;

  let sent t = Usb_ls.Sniffer.packets t.sniffer
  let pushed t = List.rev t.pushed

  let print t what =
    print_s
      [%message
        what
          ~sent:(sent t : Int.Hex.t list list)
          ~pushed:(pushed t : Int.Hex.t list)
          ~queued:(List.length t.machine.tx_fifo : int)];
    if not (Machine.Fault.equal t.machine.fault Machine.Fault.none)
    then print_s [%sexp (t.machine.fault : Machine.Fault.t)]
  ;;
end

let setup_token = usb_token ~pid:0x2d ~address:0 ()
let in_token = usb_token ~pid:0x69 ~address:0 ()
let reply_queue tail = usb_reply ~pid:Usb.data1 [ 0x12; 1 ] @ tail

(* bit times from the IN's end until that reply is over *)
let reply_over = 60

(* Every PID byte in each place: the CRCs leave the PID out, so only its check bits can
   tell a damaged one. *)
let%expect_test "usb devices take a packet only with the PID's check bits right" =
  let pids = List.init 256 ~f:Fn.id in
  List.iter devices ~f:(fun (name, program, tail) ->
    let idle = Talk.start program in
    let announced = Talk.send idle setup_token ~idle:3 in
    let queued = Talk.start ~queue:(reply_queue tail) program in
    let waiting = Talk.send queued in_token ~idle:reply_over in
    let answers t = List.length (Talk.sent t) in
    let acked t = [%equal: int list list] (Talk.sent t) [ [ Usb.ack ] ] in
    let in_ =
      List.filter pids ~f:(fun pid ->
        let t = Talk.send queued (pid :: List.tl_exn in_token) ~idle:reply_over in
        answers t > 0)
    in
    let setup_or_out =
      List.filter pids ~f:(fun pid ->
        let t = Talk.send idle (pid :: List.tl_exn in_token) ~idle:3 in
        acked (Talk.send t (usb_data ~pid:Usb.data1 []) ~idle:24))
    in
    let data =
      List.filter pids ~f:(fun pid ->
        acked (Talk.send announced (usb_data ~pid []) ~idle:24))
    in
    let ack =
      List.filter pids ~f:(fun pid ->
        List.mem (Talk.pushed (Talk.send waiting [ pid ] ~idle:24)) 3 ~equal:Int.equal)
    in
    print_s
      [%message
        name
          (in_ : Int.Hex.t list)
          (setup_or_out : Int.Hex.t list)
          (data : Int.Hex.t list)
          (ack : Int.Hex.t list)]);
  [%expect
    {|
    (usb_device (in_ (0x69)) (setup_or_out (0x2d 0xe1)) (data (0x4b 0xc3))
     (ack (0xd2)))
    (live_device (in_ (0x69)) (setup_or_out (0x2d 0xe1)) (data (0x4b 0xc3))
     (ack (0xd2)))
    |}]
;;

let%expect_test "usb devices leave alone data that no token of theirs announced" =
  let data = usb_data ~pid:Usb.data0 get_descriptor in
  let other = usb_token ~pid:0x2d ~address:9 () in
  (* one line state of the PID is wrong, so nobody can tell whose data comes next *)
  let damaged = 0x2f :: List.tl_exn other in
  List.iter devices ~f:(fun (name, program, _) ->
    List.iter
      [ "data alone", []
      ; "after another device's token", [ other ]
      ; "after a damaged token", [ damaged ]
      ; "after ours, then another's", [ setup_token; other ]
      ; "after ours, then an ACK", [ setup_token; [ Usb.ack ] ]
      ; "after ours, asked twice", [ setup_token; setup_token ]
      ]
      ~f:(fun (what, before) ->
        let t =
          List.fold before ~init:(Talk.start program) ~f:(fun t packet ->
            Talk.send t packet ~idle:3)
        in
        Talk.print (Talk.send t data ~idle:24) [%string "%{name}, %{what}"]));
  [%expect
    {|
    ("usb_device, data alone" (sent ()) (pushed ()) (queued 0))
    ("usb_device, after another device's token" (sent ()) (pushed ()) (queued 0))
    ("usb_device, after a damaged token" (sent ()) (pushed ()) (queued 0))
    ("usb_device, after ours, then another's" (sent ()) (pushed ()) (queued 0))
    ("usb_device, after ours, then an ACK" (sent ()) (pushed ()) (queued 0))
    ("usb_device, after ours, asked twice" (sent ((0xd2)))
     (pushed (0x1 0x160 0x80 0x0 0x200 0xbb29 0x0)) (queued 0))
    ("live_device, data alone" (sent ()) (pushed ()) (queued 0))
    ("live_device, after another device's token" (sent ()) (pushed ())
     (queued 0))
    ("live_device, after a damaged token" (sent ()) (pushed ()) (queued 0))
    ("live_device, after ours, then another's" (sent ()) (pushed ()) (queued 0))
    ("live_device, after ours, then an ACK" (sent ()) (pushed ()) (queued 0))
    ("live_device, after ours, asked twice" (sent ((0xd2)))
     (pushed (0x1 0x160 0x80 0x0 0x200 0xbb29 0x0)) (queued 0))
    |}]
;;

let%expect_test "usb devices take only the ACK of their own data" =
  let ack = Usb_ls.encode [ Usb.ack ] in
  List.iter devices ~f:(fun (name, program, tail) ->
    let queued = Talk.start ~queue:(reply_queue tail) program in
    let other = Talk.send queued (usb_token ~pid:0x69 ~address:9 ()) ~idle:reply_over in
    Talk.print
      (Talk.send other [ Usb.ack ] ~idle:24)
      [%string "%{name}, the ACK of another device's data"];
    let waiting = Talk.send queued in_token ~idle:reply_over in
    (* the ACK with each of its line states replaced by each other one *)
    let tags =
      List.concat_mapi ack ~f:(fun at state ->
        List.filter
          Usb_ls.Line.[ J; K; Se0 ]
          ~f:(fun line -> not (Usb_ls.Line.equal line state))
        |> List.map ~f:(fun line ->
          let damaged = List.mapi ack ~f:(fun i l -> if i = at then line else l) in
          Talk.pushed (Talk.idle (Talk.host waiting damaged) 24)))
      |> List.map ~f:[%sexp_of: int list]
      |> List.map ~f:Sexp.to_string
      |> List.sort_and_group ~compare:String.compare
      |> List.map ~f:(fun same -> List.hd_exn same, List.length same)
    in
    print_s [%message name ~tags_after_a_damaged_ack:(tags : (string * int) list)]);
  [%expect
    {|
    ("usb_device, the ACK of another device's data" (sent ()) (pushed ())
     (queued 3))
    (usb_device (tags_after_a_damaged_ack (("(4)" 38))))
    ("live_device, the ACK of another device's data" (sent ()) (pushed ())
     (queued 4))
    (live_device (tags_after_a_damaged_ack (("(4)" 38))))
    |}]
;;

let%expect_test "usb devices say when the host did not ACK their data" =
  List.iter devices ~f:(fun (name, program, tail) ->
    let waiting =
      Talk.send (Talk.start ~queue:(reply_queue tail) program) in_token ~idle:reply_over
    in
    Talk.print (Talk.send waiting in_token ~idle:24) [%string "%{name}, asked again"];
    let next = Talk.send waiting setup_token ~idle:3 in
    Talk.print
      (Talk.send next (usb_data ~pid:Usb.data0 get_descriptor) ~idle:24)
      [%string "%{name}, a SETUP instead"]);
  [%expect
    {|
    ("usb_device, asked again" (sent ((0x4b 0x12 0x1 0x33 0x2f) (0x5a)))
     (pushed (0x4)) (queued 0))
    ("usb_device, a SETUP instead" (sent ((0x4b 0x12 0x1 0x33 0x2f) (0xd2)))
     (pushed (0x4 0x1 0x160 0x80 0x0 0x200 0xbb29 0x0)) (queued 0))
    ("live_device, asked again" (sent ((0x4b 0x12 0x1 0x33 0x2f) (0x5a)))
     (pushed (0x4)) (queued 0))
    ("live_device, a SETUP instead" (sent ((0x4b 0x12 0x1 0x33 0x2f) (0xd2)))
     (pushed (0x4 0x1 0x160 0x80 0x0 0x200 0xbb29 0x0)) (queued 0))
    |}]
;;

(* The line state flipped moves a stuffed bit, so a bit more reaches the CRC-16, which
   still comes out right. *)
let%expect_test "usb devices refuse data that is not whole bytes" =
  let flip lines at =
    List.mapi lines ~f:(fun i (line : Usb_ls.Line.t) ->
      if i <> at
      then line
      else (
        match line with
        | J -> K
        | K -> J
        | Se0 -> Se0))
  in
  List.iter devices ~f:(fun (name, program, _) ->
    let announced = Talk.send (Talk.start program) setup_token ~idle:3 in
    List.iter
      [ [ 0x7e; 0xff ], 24; [ 0x52; 0x74; 0x3d; 0xff; 0x7b ], 43 ]
      ~f:(fun (payload, at) ->
        let lines = Usb_ls.encode (usb_data ~pid:Usb.data0 payload) in
        Talk.print (Talk.idle (Talk.host announced lines) 24) [%string "%{name}, as sent"];
        let t = Talk.idle (Talk.host announced (flip lines at)) 24 in
        Talk.print t [%string "%{name}, line state %{at#Int} flipped"]));
  [%expect
    {|
    ("usb_device, as sent" (sent ((0xd2))) (pushed (0x1 0x7eff 0xf9f5 0x0))
     (queued 0))
    ("usb_device, line state 24 flipped" (sent ())
     (pushed (0x1 0x7f7d 0xfcfa 0x1)) (queued 0))
    ("usb_device, as sent" (sent ((0xd2)))
     (pushed (0x1 0x4a2e 0xbcff 0xde97 0x3b)) (queued 0))
    ("usb_device, line state 43 flipped" (sent ())
     (pushed (0x1 0x4a2e 0xbce5 0xef4b 0x13b)) (queued 0))
    ("live_device, as sent" (sent ((0xd2))) (pushed (0x1 0x7eff 0xf9f5 0x0))
     (queued 0))
    ("live_device, line state 24 flipped" (sent ())
     (pushed (0x1 0x7f7d 0xfcfa 0x4ffe)) (queued 0))
    ("live_device, as sent" (sent ((0xd2)))
     (pushed (0x1 0x4a2e 0xbcff 0xde97 0x0)) (queued 0))
    ("live_device, line state 43 flipped" (sent ())
     (pushed (0x1 0x4a2e 0xbce5 0xef4b 0x4ffe)) (queued 0))
    |}]
;;

(* Two packets in three have a line state changed. The random pins of [test_analyser]
   never get past SYNC. *)
let%expect_test "usb devices stay inside their analysis on damaged packets" =
  let random = Splittable_random.of_int 1 in
  let pick choices =
    List.nth_exn
      choices
      (Splittable_random.int random ~lo:0 ~hi:(List.length choices - 1))
  in
  let packets =
    [ setup_token
    ; in_token
    ; usb_token ~endpoint:1 ~pid:0x69 ~address:0 ()
    ; usb_token ~pid:0xe1 ~address:0 ()
    ; usb_token ~pid:0x69 ~address:9 ()
    ; usb_data ~pid:Usb.data0 [ 0xff; 0x7e; 0xff ]
    ; usb_data ~pid:Usb.data1 [ 0xff; 0xff ]
    ; [ Usb.ack ]
    ]
  in
  let lines =
    List.init 600 ~f:(fun _ ->
      let packet = Usb_ls.encode (pick packets) in
      let at = Splittable_random.int random ~lo:0 ~hi:((2 * List.length packet) - 1) in
      List.mapi packet ~f:(fun i line ->
        if i = at then pick Usb_ls.Line.[ J; K; Se0 ] else line)
      @ List.init (pick [ 3; reply_over ]) ~f:(fun _ -> Usb_ls.Line.J))
    |> List.concat
    |> Array.of_list
  in
  let inputs n =
    match lines.(n / 32) with
    | J -> 1 lsl Usb.device_dm_pin
    | K -> 1 lsl Usb.device_dp_pin
    | Se0 -> 0
  in
  List.iter devices ~f:(fun (name, words, tail) ->
    let replies =
      [ usb_reply ~pid:Usb.data1 [ 0xff; 0xff; 0xff ] @ tail
      ; usb_reply ~endpoint:1 ~pid:Usb.data0 [] @ tail
      ]
    in
    (* The rx fifo never fills, and a reply comes now and then. *)
    let host n (m : Machine.t) =
      let m = Option.value_map (Machine.read_rx m) ~default:m ~f:snd in
      if n % 9000 = 8999 && List.is_empty m.tx_fifo
      then
        List.fold
          (List.nth_exn replies (n / 9000 % 2))
          ~init:m
          ~f:(fun m word -> Machine.write_tx m word |> ok_exn)
      else m
    in
    let { Soundness.issues; reached; violations; _ } =
      Soundness.check
        ~period:32
        ~single_capture_edge:true
        ~preload:[ 32 ]
        ~config:Usb.device_config
        [ { cycles = 32 * Array.length lines; inputs; host } ]
        words
    in
    let reached = [%string "%{reached#Int}/%{List.length words#Int}"] in
    let violations = List.take violations 3 in
    print_s
      [%message
        name (issues : int) (reached : string) (violations : (int * int * int * int) list)]);
  [%expect
    {|
    (usb_device (issues 133070) (reached 368/388) (violations ()))
    (live_device (issues 130887) (reached 377/397) (violations ()))
    |}]
;;
