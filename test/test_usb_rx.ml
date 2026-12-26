open! Core
open Hardcaml
open Hardcaml_lws
open! Hardcaml_waveterm
open Protocol_emulator
open Protocol_models

let bit_ns = 1000. /. 12.
let in_ = 0x69

let pins : Usb_ls.Line.t -> int * int = function
  | J -> 1, 0
  | K -> 0, 1
  | Se0 -> 0, 0
;;

(* Packets on D+ and D- from J, with [gap] bits of J around each and the sender's bit
   [ppm] long. Each change of line state moves by up to [jitter] ns, and D- follows D+ by
   [skew] ns. [corrupt] edits a packet's states to give a stuffing error. *)
let line ?(corrupt = Fn.id) ~random ~ppm ~jitter ~skew ~gap packets =
  let idle = List.init gap ~f:(fun _ -> Usb_ls.Line.J) in
  let states =
    idle @ List.concat_map packets ~f:(fun p -> corrupt (Usb_ls.encode p) @ idle)
  in
  let length = bit_ns *. (1. +. (ppm /. 1e6)) in
  let edges = Queue.create () in
  let (_ : Usb_ls.Line.t) =
    List.foldi states ~init:Usb_ls.Line.J ~f:(fun n before state ->
      if not (Usb_ls.Line.equal before state)
      then (
        let moved =
          if Float.(jitter = 0.)
          then 0.
          else Random.State.float random (2. *. jitter) -. jitter
        in
        let at = 100. +. (Float.of_int n *. length) +. moved in
        let dp, dm = pins before in
        let dp', dm' = pins state in
        if dp <> dp' then Queue.enqueue edges (at, `Dp, dp');
        if dm <> dm' then Queue.enqueue edges (at +. skew, `Dm, dm'));
      state)
  in
  ( Queue.to_list edges
    |> List.stable_sort ~compare:(fun (a, _, _) (b, _, _) -> Float.compare a b)
  , 200. +. (Float.of_int (List.length states) *. length) )
;;

(* D+ and D- sampled [per_bit] times per bit from a random phase, [per_cycle] to a cycle,
   earliest first. *)
let sample ~random ~per_bit ~per_cycle (edges, stop) =
  let period = bit_ns /. Float.of_int per_bit in
  let first = Random.State.float random period in
  let count = Float.iround_down_exn ((stop -. first) /. period) / per_cycle in
  let edges = ref edges in
  let dp = ref 1 in
  let dm = ref 0 in
  let at time =
    let rec catch_up () =
      match !edges with
      | (t, wire, level) :: rest when Float.(t <= time) ->
        (match wire with
         | `Dp -> dp := level
         | `Dm -> dm := level);
        edges := rest;
        catch_up ()
      | _ -> ()
    in
    catch_up ();
    !dp, !dm
  in
  (* In time order, as [at] carries the levels on. *)
  let cycles = Queue.create () in
  for cycle = 0 to count - 1 do
    let samples = Queue.create () in
    for k = 0 to per_cycle - 1 do
      Queue.enqueue
        samples
        (at (first +. (Float.of_int ((cycle * per_cycle) + k) *. period)))
    done;
    Queue.enqueue cycles (List.unzip (Queue.to_list samples))
  done;
  Queue.to_list cycles
;;

let random_packet random =
  let byte () = if Random.State.bool random then 0xff else Random.State.int random 256 in
  Usb.data ~pid:Usb.data0 (List.init 32 ~f:(fun _ -> byte ()))
;;

module Result = struct
  type t =
    { words : int list
    ; aligned : bool
    ; stuff_error : bool
    }
  [@@deriving sexp_of, equal]

  let of_packet bytes =
    { words = Manchester_line.words bytes; aligned = true; stuff_error = false }
  ;;
end

module Run (Config : Usb_rx.Config) = struct
  module Rx = Usb_rx.Make (Config)
  module Harness = Hardcaml_test_harness.Lws_harness.Make (Rx.I) (Rx.O)

  (* The packets the receiver ends, in order. *)
  let run ?(random_initial_state = false) cycles =
    let results = ref [] in
    Harness.run
      ?random_initial_state:(Option.some_if random_initial_state `All)
      ~create:Rx.hierarchical
      (fun (h @ local) ~inputs ~outputs ->
         let outputs = Before_and_after_edge.after_edge outputs in
         let words = ref [] in
         inputs.clocking.clear := Bits.vdd;
         Lws.step h;
         inputs.clocking.clear := Bits.gnd;
         List.iter cycles ~f:(fun (dp, dm) ->
           inputs.dp := Bits.of_bit_list (List.rev dp);
           inputs.dm := Bits.of_bit_list (List.rev dm);
           Lws.step h;
           let flag x = Bits.to_bool !x in
           if flag outputs.sync_seen then words := [];
           if flag outputs.word.valid
           then words := Bits.to_unsigned_int !(outputs.word.value) :: !words;
           if flag outputs.packet_end
           then
             results
             := { Result.words = List.rev !words
                ; aligned = flag outputs.aligned
                ; stuff_error = flag outputs.stuff_error
                }
                :: !results)
         [@nontail]);
    List.rev !results
  ;;
end

module Both_edges_8 = Run (struct
    let samples_per_bit = 8
    let samples_per_cycle = 2
  end)

module Rising_4 = Run (struct
    let samples_per_bit = 4
    let samples_per_cycle = 1
  end)

let intact ~per_bit ~per_cycle ~run ~ppm ~jitter ~skew ~seed =
  let random = Random.State.make [| seed |] in
  let packets = List.init 40 ~f:(fun _ -> random_packet random) in
  let got =
    line ~random ~ppm ~jitter ~skew ~gap:3 packets
    |> sample ~random ~per_bit ~per_cycle
    |> run
  in
  let want = List.map packets ~f:Result.of_packet in
  (* A lost packet shifts the rest, so match each packet against all the results. *)
  List.count want ~f:(fun w -> List.mem got w ~equal:Result.equal)
;;

(* Forty DATA0 packets of 32 bytes, half 0xff so a stuffed 0 comes every few bytes, back
   to back with three bits of J between. The sender is 0.25% fast and slow (the standard's
   limit). Jitter is uniform and independent per line-state change, so two edges can be up
   to twice it from their spacing (9.25 of 18.5 ns). A cell is intact of 40. *)
let%expect_test "packets intact under jitter, both edges against one" =
  let jitters = [ 0.; 2.; 5.; 9.25; 12.; 15.; 18. ] in
  printf "%-12s %6s" "sampling" "ppm";
  List.iter jitters ~f:(fun j -> printf " %6s" (sprintf "%gns" j));
  printf "\n";
  List.iter
    [ "8 a bit", 8, 2, Both_edges_8.run ?random_initial_state:None
    ; "4 a bit", 4, 1, Rising_4.run ?random_initial_state:None
    ]
    ~f:(fun (name, per_bit, per_cycle, run) ->
      List.iter [ 2500.; -2500. ] ~f:(fun ppm ->
        printf "%-12s %+6.0f" name ppm;
        List.iter jitters ~f:(fun jitter ->
          printf
            " %6s"
            (sprintf
               "%d/40"
               (intact ~per_bit ~per_cycle ~run ~ppm ~jitter ~skew:0. ~seed:3)));
        printf "\n"));
  [%expect
    {|
    sampling        ppm    0ns    2ns    5ns 9.25ns   12ns   15ns   18ns
    8 a bit       +2500  40/40  40/40  40/40  40/40  40/40  40/40  38/40
    8 a bit       -2500  40/40  40/40  40/40  40/40  40/40  40/40  34/40
    4 a bit       +2500  40/40  40/40  40/40  40/40  40/40  25/40   5/40
    4 a bit       -2500  40/40  40/40  40/40  40/40  36/40  12/40   1/40
    |}]
;;

(* The margin on rate: past the standard's 0.25% at 2 ns of jitter. With at most seven
   bits between edges, and the last centre half a bit plus a sample from the next edge,
   this gives about 5%. *)
let%expect_test "packets intact off rate" =
  List.iter [ 10000.; 20000.; 40000.; 50000.; 60000. ] ~f:(fun ppm ->
    printf "%4.0f%%" (ppm /. 1e4);
    List.iter [ ppm; -.ppm ] ~f:(fun ppm ->
      printf
        " %6s"
        (sprintf
           "%d/40"
           (intact
              ~per_bit:8
              ~per_cycle:2
              ~run:(Both_edges_8.run ?random_initial_state:None)
              ~ppm
              ~jitter:2.
              ~skew:0.
              ~seed:7)));
    printf "\n");
  [%expect
    {|
    1%  40/40  40/40
    2%  40/40  40/40
    4%  40/40  40/40
    5%  40/40  35/40
    6%  40/40   0/40
    |}]
;;

(* D- late on D+ by [skew], at 2 ns of jitter and 0.25% slow. SE0 and SE1 glitches appear
   at every J/K change, and only the centre sample has to miss them. The centre is 42 to
   52 ns after the D+ edge it counts from, so D- may lead by about 30 ns and lag by 40. *)
let%expect_test "packets intact with D- skewed against D+" =
  List.iter [ 0.; 10.; 20.; 30.; -10.; -20.; -30. ] ~f:(fun skew ->
    printf
      "skew %+3.0fns: %d/40\n"
      skew
      (intact
         ~per_bit:8
         ~per_cycle:2
         ~run:(Both_edges_8.run ?random_initial_state:None)
         ~ppm:(-2500.)
         ~jitter:2.
         ~skew
         ~seed:5));
  [%expect
    {|
    skew  +0ns: 40/40
    skew +10ns: 40/40
    skew +20ns: 40/40
    skew +30ns: 40/40
    skew -10ns: 40/40
    skew -20ns: 40/40
    skew -30ns: 4/40
    |}]
;;

(* The first stuffed 0 is held at J: the line stays put for a seventh bit. *)
let seventh_one states =
  let rec go ~ones ~before = function
    | [] -> []
    | (state : Usb_ls.Line.t) :: rest ->
      if ones = 6 && not (Usb_ls.Line.equal state before)
      then before :: rest
      else (
        let ones = if Usb_ls.Line.equal state before then ones + 1 else 0 in
        state :: go ~ones ~before:state rest)
  in
  go ~ones:0 ~before:J states
;;

(* A token, a data packet with a stuffed run and an odd length, and the data packet again
   with seven 1s on the line, from a random power-up state. We check the words, CRCs and
   stuffing error as the data memory and the status would see them. *)
let%expect_test "a token, a stuffed data packet and a stuffing error into the data memory"
  =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let token = Usb.token ~address:5 ~pid:in_ ~endpoint:1 in
  let data = Usb.data ~pid:Usb.data1 [ 0xff; 0xff; 0x3c; 0x7e; 0x01 ] in
  let random = Random.State.make [| 9 |] in
  let cycles packet ~corrupt =
    line ~corrupt ~random ~ppm:2500. ~jitter:2. ~skew:0. ~gap:3 [ packet ]
    |> sample ~random ~per_bit:8 ~per_cycle:2
  in
  Harness.run
    ~random_initial_state:`All
    ~create:Usb_frame_rx.hierarchical
    (fun (h @ local) ~inputs ~outputs ->
       let outputs = Before_and_after_edge.after_edge outputs in
       inputs.clocking.clear := Bits.vdd;
       Lws.step h;
       inputs.clocking.clear := Bits.gnd;
       inputs.may_write := Bits.vdd;
       List.iter
         [ "token", token, Fn.id; "data", data, Fn.id; "seventh 1", data, seventh_one ]
         ~f:(fun (name, packet, corrupt) ->
           inputs.control.arm := Bits.vdd;
           inputs.control.base := Bits.of_unsigned_int ~width:Isa.data_addr_bits 0x40;
           Lws.step h;
           inputs.control.arm := Bits.gnd;
           let writes = ref [] in
           List.iter (cycles packet ~corrupt) ~f:(fun (dp, dm) ->
             inputs.dp := Bits.of_bit_list (List.rev dp);
             inputs.dm := Bits.of_bit_list (List.rev dm);
             Lws.step h;
             if Bits.to_bool !(outputs.write.valid)
             then
               writes
               := (Bits.to_unsigned_int !(outputs.write.addr), !(outputs.write.data))
                  :: !writes);
           let s = outputs.status in
           let flag x = Bits.to_bool !x in
           print_s
             [%message
               name
                 ~sent:(Manchester_line.words packet : Int.Hex.t list)
                 ~writes:(List.rev !writes : (Int.Hex.t * Bits.Hex.t) list)
                 ~words:(Bits.to_unsigned_int !(s.words) : int)
                 ~finished:(flag s.finished : bool)
                 ~crc5_ok:(flag s.crc5_ok : bool)
                 ~crc16_ok:(flag s.crc16_ok : bool)
                 ~half:(flag s.half : bool)
                 ~aligned:(flag s.aligned : bool)
                 ~stuff_error:(flag s.stuff_error : bool)
                 ~dropped:(flag s.dropped : bool)]) [@nontail]);
  [%expect
    {|
    (token (sent (0x8569 0x60)) (writes ((0x40 16'h8569) (0x41 16'h0060)))
     (words 2) (finished true) (crc5_ok true) (crc16_ok false) (half true)
     (aligned true) (stuff_error false) (dropped false))
    (data (sent (0xff4b 0x3cff 0x17e 0x93df))
     (writes ((0x40 16'hff4b) (0x41 16'h3cff) (0x42 16'h017e) (0x43 16'h93df)))
     (words 4) (finished true) (crc5_ok false) (crc16_ok true) (half false)
     (aligned true) (stuff_error false) (dropped false))
    ("seventh 1" (sent (0xff4b 0x3cff 0x17e 0x93df)) (writes ()) (words 0)
     (finished true) (crc5_ok false) (crc16_ok false) (half false)
     (aligned false) (stuff_error true) (dropped false))
    |}]
;;

(* Good is the CRC-16's for a data packet and the CRC-5's for a token. The corrupt DATA0
   leaves the CRC-5 at its residue, as about 1 in 32 do, and is not good. Nor is a token
   of any length but three bytes (USB 2.0 8.4.1), whatever its CRC-5. *)
let%expect_test "good follows the packet's type" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let random = Random.State.make [| 3 |] in
  let packets =
    [ "token", Usb.token ~address:5 ~pid:in_ ~endpoint:1
    ; "data", Usb.data ~pid:Usb.data0 [ 0x12; 0x34 ]
    ; "corrupt data", [ 0xc3; 0xa8; 0xb8; 0xa8; 0x9b ]
    ; "two byte token", [ in_; 0x11 ]
    ; "four byte token", [ in_; 0x85; 0x60; 0x08 ]
    ; "five byte token", [ in_; 0x85; 0x60; 0x12; 0x09 ]
    ]
  in
  Harness.run ~create:Usb_frame_rx.hierarchical (fun (h @ local) ~inputs ~outputs ->
    let outputs = Before_and_after_edge.after_edge outputs in
    inputs.clocking.clear := Bits.vdd;
    Lws.step h;
    inputs.clocking.clear := Bits.gnd;
    inputs.may_write := Bits.vdd;
    List.iter packets ~f:(fun (name, packet) ->
      inputs.control.arm := Bits.vdd;
      Lws.step h;
      inputs.control.arm := Bits.gnd;
      line ~random ~ppm:0. ~jitter:0. ~skew:0. ~gap:3 [ packet ]
      |> sample ~random ~per_bit:8 ~per_cycle:2
      |> List.iter ~f:(fun (dp, dm) ->
        inputs.dp := Bits.of_bit_list (List.rev dp);
        inputs.dm := Bits.of_bit_list (List.rev dm);
        Lws.step h);
      let s = outputs.status in
      let flag x = Bits.to_bool !x in
      print_s
        [%message
          name
            ~bytes:(packet : Int.Hex.t list)
            ~finished:(flag s.finished : bool)
            ~crc5_ok:(flag s.crc5_ok : bool)
            ~crc16_ok:(flag s.crc16_ok : bool)
            ~good:(flag s.good : bool)])
    [@nontail]);
  [%expect
    {|
    (token (bytes (0x69 0x85 0x60)) (finished true) (crc5_ok true)
     (crc16_ok false) (good true))
    (data (bytes (0xc3 0x12 0x34 0xf3 0x38)) (finished true) (crc5_ok false)
     (crc16_ok true) (good true))
    ("corrupt data" (bytes (0xc3 0xa8 0xb8 0xa8 0x9b)) (finished true)
     (crc5_ok true) (crc16_ok false) (good false))
    ("two byte token" (bytes (0x69 0x11)) (finished true) (crc5_ok true)
     (crc16_ok false) (good false))
    ("four byte token" (bytes (0x69 0x85 0x60 0x8)) (finished true)
     (crc5_ok true) (crc16_ok false) (good false))
    ("five byte token" (bytes (0x69 0x85 0x60 0x12 0x9)) (finished true)
     (crc5_ok true) (crc16_ok false) (good false))
    |}]
;;

(* One bit time's state swapped between J and K, or the packet cut short at any bit time.
   Only a swap in SYNC's first three bit times still reads good, where the receiver locks
   on the rest. In the last five a swap moves or breaks a stuffed 0 and the CRC still
   matches. The last also reads good cut before its final stuffed 0, with every byte in. *)
let%expect_test "no packet with one line fault past SYNC is good" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let random = Random.State.make [| 5 |] in
  let packets =
    [ "token", Usb.token ~address:5 ~pid:in_ ~endpoint:1
    ; "data", Usb.data ~pid:Usb.data0 [ 0x12; 0x34 ]
    ; "stuffed data", Usb.data ~pid:Usb.data1 [ 0xff; 0xff; 0x3c; 0x7e; 0x01 ]
    ; "token read as 25 bits", Usb.token ~address:63 ~pid:0x2d ~endpoint:0
    ; "token read as 23 bits", Usb.token ~address:95 ~pid:0x2d ~endpoint:0
    ; "data read as 57 bits", Usb.data ~pid:Usb.data0 [ 0xfb; 0xf7; 0xfb; 0xdf ]
    ; "data read as 55 bits", Usb.data ~pid:Usb.data0 [ 0xfb; 0xef; 0xfb; 0xdf ]
    ; "data with a stuffing error", Usb.data ~pid:Usb.data1 [ 0x14; 0xba ]
    ]
  in
  let end_ = [ Usb_ls.Line.Se0; Se0; J ] in
  let swap n states =
    List.mapi states ~f:(fun m (state : Usb_ls.Line.t) ->
      match state with
      | J when m = n -> Usb_ls.Line.K
      | K when m = n -> J
      | state -> state)
  in
  let cut n states = List.take states n @ end_ in
  Harness.run ~create:Usb_frame_rx.hierarchical (fun (h @ local) ~inputs ~outputs ->
    let outputs = Before_and_after_edge.after_edge outputs in
    inputs.clocking.clear := Bits.vdd;
    Lws.step h;
    inputs.clocking.clear := Bits.gnd;
    inputs.may_write := Bits.vdd;
    let good packet ~corrupt =
      inputs.control.arm := Bits.vdd;
      Lws.step h;
      inputs.control.arm := Bits.gnd;
      line ~corrupt ~random ~ppm:0. ~jitter:0. ~skew:0. ~gap:12 [ packet ]
      |> sample ~random ~per_bit:8 ~per_cycle:2
      |> List.iter ~f:(fun (dp, dm) ->
        inputs.dp := Bits.of_bit_list (List.rev dp);
        inputs.dm := Bits.of_bit_list (List.rev dm);
        Lws.step h);
      Bits.to_bool !(outputs.status.good)
    in
    List.iter packets ~f:(fun (name, packet) ->
      let bits = List.length (Usb_ls.encode packet) - List.length end_ in
      let faults fault =
        List.filter (List.range 0 bits) ~f:(fun n -> good packet ~corrupt:(fault n))
        [@nontail]
      in
      print_s
        [%message
          name
            (bits : int)
            ~intact:(good packet ~corrupt:Fn.id : bool)
            ~good_swapped:(faults swap : int list)
            ~good_cut:(faults cut : int list)])
    [@nontail]);
  [%expect
    {|
    (token (bits 32) (intact true) (good_swapped (0 1 2)) (good_cut ()))
    (data (bits 48) (intact true) (good_swapped (0 1 2)) (good_cut ()))
    ("stuffed data" (bits 75) (intact true) (good_swapped (0 1 2)) (good_cut ()))
    ("token read as 25 bits" (bits 33) (intact true) (good_swapped (0 1 2))
     (good_cut ()))
    ("token read as 23 bits" (bits 32) (intact true) (good_swapped (0 1 2))
     (good_cut ()))
    ("data read as 57 bits" (bits 67) (intact true) (good_swapped (0 1 2))
     (good_cut ()))
    ("data read as 55 bits" (bits 67) (intact true) (good_swapped (0 1 2))
     (good_cut ()))
    ("data with a stuffing error" (bits 49) (intact true) (good_swapped (0 1 2))
     (good_cut (48)))
    |}]
;;

(* A data packet of 1100 bytes from 0x40, past the data memory's end, then a token. The
   words past the end are dropped but still counted, and the token's count starts again. *)
let%expect_test "a packet past the data memory's end, then a token" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let random = Random.State.make [| 3 |] in
  let long =
    Usb.data ~pid:Usb.data0 (List.init 1100 ~f:(fun _ -> Random.State.int random 256))
  in
  let token = Usb.token ~address:5 ~pid:in_ ~endpoint:1 in
  Harness.run ~create:Usb_frame_rx.hierarchical (fun (h @ local) ~inputs ~outputs ->
    let outputs = Before_and_after_edge.after_edge outputs in
    inputs.clocking.clear := Bits.vdd;
    Lws.step h;
    inputs.clocking.clear := Bits.gnd;
    inputs.may_write := Bits.vdd;
    List.iter
      [ "long", long; "token", token ]
      ~f:(fun (name, packet) ->
        inputs.control.arm := Bits.vdd;
        inputs.control.base := Bits.of_unsigned_int ~width:Isa.data_addr_bits 0x40;
        Lws.step h;
        inputs.control.arm := Bits.gnd;
        let writes = ref [] in
        line ~random ~ppm:2500. ~jitter:2. ~skew:0. ~gap:3 [ packet ]
        |> sample ~random ~per_bit:8 ~per_cycle:2
        |> List.iter ~f:(fun (dp, dm) ->
          inputs.dp := Bits.of_bit_list (List.rev dp);
          inputs.dm := Bits.of_bit_list (List.rev dm);
          Lws.step h;
          if Bits.to_bool !(outputs.write.valid)
          then writes := Bits.to_unsigned_int !(outputs.write.addr) :: !writes);
        let s = outputs.status in
        let flag x = Bits.to_bool !x in
        print_s
          [%message
            name
              ~sent:(List.length (Manchester_line.words packet) : int)
              ~writes:(List.length !writes : int)
              ~last:(List.hd !writes : Int.Hex.t option)
              ~words:(Bits.to_unsigned_int !(s.words) : int)
              ~finished:(flag s.finished : bool)
              ~crc_ok:(flag s.crc5_ok || flag s.crc16_ok : bool)
              ~dropped:(flag s.dropped : bool)]) [@nontail]);
  [%expect
    {|
    (long (sent 552) (writes 448) (last (0x1ff)) (words 552) (finished true)
     (crc_ok true) (dropped true))
    (token (sent 2) (writes 2) (last (0x41)) (words 2) (finished true)
     (crc_ok true) (dropped false))
    |}]
;;

(* A SETUP, its DATA0 and an IN three bits apart, as a host sends a control read, armed
   once. With [rearm] each lands from the base as it ends and finished falls at the next
   SYNC. Without it only the first lands. *)
let%expect_test "re-armed, packets three bits apart each land from the base" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let packets =
    [ Usb.token ~address:5 ~pid:0x2d ~endpoint:0
    ; Usb.data ~pid:Usb.data0 [ 0x80; 0x06; 0x00; 0x01; 0x00; 0x00; 0x40; 0x00 ]
    ; Usb.token ~address:5 ~pid:in_ ~endpoint:0
    ]
  in
  List.iter [ true; false ] ~f:(fun rearm ->
    let random = Random.State.make [| 11 |] in
    let cycles =
      line ~random ~ppm:2500. ~jitter:2. ~skew:0. ~gap:3 packets
      |> sample ~random ~per_bit:8 ~per_cycle:2
    in
    Harness.run
      ~random_initial_state:`All
      ~create:Usb_frame_rx.hierarchical
      (fun (h @ local) ~inputs ~outputs ->
         let outputs = Before_and_after_edge.after_edge outputs in
         let flag x = Bits.to_bool !x in
         inputs.clocking.clear := Bits.vdd;
         Lws.step h;
         inputs.clocking.clear := Bits.gnd;
         inputs.may_write := Bits.vdd;
         inputs.control.rearm := Bits.of_bool rearm;
         inputs.control.base := Bits.of_unsigned_int ~width:Isa.data_addr_bits 0x40;
         inputs.control.arm := Bits.vdd;
         Lws.step h;
         inputs.control.arm := Bits.gnd;
         let writes = ref [] in
         let ends = ref [] in
         let was_finished = ref false in
         List.iter cycles ~f:(fun (dp, dm) ->
           inputs.dp := Bits.of_bit_list (List.rev dp);
           inputs.dm := Bits.of_bit_list (List.rev dm);
           Lws.step h;
           let s = outputs.status in
           if flag outputs.write.valid
           then
             writes
             := (Bits.to_unsigned_int !(outputs.write.addr), !(outputs.write.data))
                :: !writes;
           let finished = flag s.finished in
           if finished && not !was_finished
           then (
             ends
             := (List.rev !writes, Bits.to_unsigned_int !(s.words), flag s.good) :: !ends;
             writes := []);
           was_finished := finished);
         print_s
           [%message
             ""
               (rearm : bool)
               ~ends:(List.rev !ends : ((Int.Hex.t * Bits.Hex.t) list * int * bool) list)
               ~sent:(List.map packets ~f:Manchester_line.words : Int.Hex.t list list)
               ~armed:(flag outputs.status.armed : bool)])
    [@nontail]);
  [%expect
    {|
    ((rearm true)
     (ends
      ((((0x40 16'h052d) (0x41 16'h00d0)) 2 true)
       (((0x40 16'h80c3) (0x41 16'h0006) (0x42 16'h0001) (0x43 16'h4000)
         (0x44 16'hdd00) (0x45 16'h0094))
        6 true)
       (((0x40 16'h0569) (0x41 16'h00d0)) 2 true)))
     (sent ((0x52d 0xd0) (0x80c3 0x6 0x1 0x4000 0xdd00 0x94) (0x569 0xd0)))
     (armed true))
    ((rearm false) (ends ((((0x40 16'h052d) (0x41 16'h00d0)) 2 true)))
     (sent ((0x52d 0xd0) (0x80c3 0x6 0x1 0x4000 0xdd00 0x94) (0x569 0xd0)))
     (armed false))
    |}]
;;

(* A DATA0 holding the bytes of a SYNC and an IN token, one swap breaking a stuffed 0
   before them, then a real token. The last sender stops with no SE0. *)
let%expect_test "no packet starts inside one with a stuffing error" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let hidden = [ 0xc3; 0xff; 0x29; 0x80; 0x69; 0xbf; 0xe9 ] in
  let token = Usb.token ~address:5 ~pid:in_ ~endpoint:1 in
  let encoded = Usb_ls.encode hidden in
  let break states =
    List.mapi states ~f:(fun n (state : Usb_ls.Line.t) ->
      match state with
      | J when n = 12 -> Usb_ls.Line.K
      | K when n = 12 -> J
      | state -> state)
  in
  let stop states = List.take (break states) 20 in
  List.iter
    [ "intact", 3, Fn.id; "broken", 3, break; "stopped", 8, stop ]
    ~f:(fun (name, gap, fault) ->
      let corrupt states =
        if [%equal: Usb_ls.Line.t list] states encoded then fault states else states
      in
      let random = Random.State.make [| 23 |] in
      let cycles =
        line ~corrupt ~random ~ppm:0. ~jitter:0. ~skew:0. ~gap [ hidden; token ]
        |> sample ~random ~per_bit:8 ~per_cycle:2
      in
      Harness.run ~create:Usb_frame_rx.hierarchical (fun (h @ local) ~inputs ~outputs ->
        let outputs = Before_and_after_edge.after_edge outputs in
        let s = outputs.status in
        let flag x = Bits.to_bool !x in
        inputs.clocking.clear := Bits.vdd;
        Lws.step h;
        inputs.clocking.clear := Bits.gnd;
        inputs.may_write := Bits.vdd;
        inputs.control.rearm := Bits.vdd;
        inputs.control.arm := Bits.vdd;
        Lws.step h;
        inputs.control.arm := Bits.gnd;
        let was_finished = ref false in
        List.iter cycles ~f:(fun (dp, dm) ->
          inputs.dp := Bits.of_bit_list (List.rev dp);
          inputs.dm := Bits.of_bit_list (List.rev dm);
          Lws.step h;
          let finished = flag s.finished in
          if finished && not !was_finished
          then
            print_s
              [%message
                name
                  ~words:(Bits.to_unsigned_int !(s.words) : int)
                  ~good:(flag s.good : bool)
                  ~stuff_error:(flag s.stuff_error : bool)];
          was_finished := finished)
        [@nontail]));
  [%expect
    {|
    (intact (words 4) (good true) (stuff_error false))
    (intact (words 2) (good true) (stuff_error false))
    (broken (words 0) (good false) (stuff_error true))
    (broken (words 2) (good true) (stuff_error false))
    (stopped (words 0) (good false) (stuff_error true))
    (stopped (words 2) (good true) (stuff_error false))
    |}]
;;

(* An ACK at 0 ppm and no jitter, from SYNC's last bits: the PID alone in a low half, then
   the EOP. *)
let%expect_test "waveform of an ACK" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Both_edges_8.Rx.I) (Both_edges_8.Rx.O)
  in
  let random = Random.State.make [| 1 |] in
  let cycles =
    line ~random ~ppm:0. ~jitter:0. ~skew:0. ~gap:1 [ [ Usb.ack ] ]
    |> sample ~random ~per_bit:8 ~per_cycle:2
  in
  let display_rules =
    List.map
      [ "bit$valid"; "bit$value"; "sync_seen"; "packet_active"; "packet_end" ]
      ~f:(fun name -> Display_rule.port_name_is name ~wave_format:Bit)
    @ [ Display_rule.port_name_is "dp" ~wave_format:Binary
      ; Display_rule.port_name_is "dm" ~wave_format:Binary
      ; Display_rule.port_name_is "word$valid" ~wave_format:Bit
      ; Display_rule.port_name_is "word$value" ~wave_format:Hex
      ; Display_rule.port_name_is "usb_rx$phase" ~wave_format:Unsigned_int
      ]
  in
  Harness.run
    ~create:Both_edges_8.Rx.hierarchical
    ~trace:`All_named
    ~print_waves_after_test:(fun waves ->
      Waveform.print
        ~display_rules
        ~start_cycle:36
        ~signals_width:16
        ~display_width:150
        ~wave_width:0
        waves)
    (fun (h @ local) ~inputs ~outputs:_ ->
      inputs.clocking.clear := Bits.vdd;
      Lws.step h;
      inputs.clocking.clear := Bits.gnd;
      List.iter cycles ~f:(fun (dp, dm) ->
        inputs.dp := Bits.of_bit_list (List.rev dp);
        inputs.dm := Bits.of_bit_list (List.rev dm);
        Lws.step h)
      [@nontail]);
  [%expect
    {|
    ┌Signals───────┐┌Waves───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
    │bit$valid     ││                ┌─┐     ┌─┐     ┌─┐     ┌─┐     ┌─┐     ┌─┐     ┌─┐     ┌─┐                                                         │
    │              ││────────────────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └───────────────────────────────────────────              │
    │bit$value     ││                        ┌───────┐               ┌───────┐       ┌─────────────────────────────────────────────────────              │
    │              ││────────────────────────┘       └───────────────┘       └───────┘                                                                   │
    │sync_seen     ││        ┌─┐                                                                                                                         │
    │              ││────────┘ └───────────────────────────────────────────────────────────────────────────────────────────────────────────              │
    │packet_active ││        ┌───────────────────────────────────────────────────────────────────────┐                                                   │
    │              ││────────┘                                                                       └─────────────────────────────────────              │
    │packet_end    ││                                                                                ┌─┐                                                 │
    │              ││────────────────────────────────────────────────────────────────────────────────┘ └───────────────────────────────────              │
    │              ││──────────┬─┬─────────────┬─┬─────┬─┬─────────────┬─┬─────────────────────────────────────┬─┬─────────────────────────              │
    │dp            ││ 00       │.│11           │.│00   │.│11           │.│00                                   │.│11                                     │
    │              ││──────────┴─┴─────────────┴─┴─────┴─┴─────────────┴─┴─────────────────────────────────────┴─┴─────────────────────────              │
    │              ││──────────┬─┬─────────────┬─┬─────┬─┬─────────────┬─┬─────────────────────┬─┬─────────────────────────────────────────              │
    │dm            ││ 11       │.│00           │.│11   │.│00           │.│11                   │.│00                                                     │
    │              ││──────────┴─┴─────────────┴─┴─────┴─┴─────────────┴─┴─────────────────────┴─┴─────────────────────────────────────────              │
    │word$valid    ││                                                                                ┌─┐                                                 │
    │              ││────────────────────────────────────────────────────────────────────────────────┘ └───────────────────────────────────              │
    │              ││────────────────────────────────────────────────────────────────────────────────┬─────────────────────────────────────              │
    │word$value    ││ 0000                                                                           │00D2                                               │
    │              ││────────────────────────────────────────────────────────────────────────────────┴─────────────────────────────────────              │
    │              ││──┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─              │
    │usb_rx$phase  ││ 4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0│2│4│6│0              │
    │              ││──┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─              │
    └──────────────┘└────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘
    |}]
;;

let%expect_test "the residues are the CRCs of a good packet" =
  let residue ~width ~poly bits =
    List.fold
      bits
      ~init:((1 lsl width) - 1)
      ~f:(fun crc bit -> Crc.step ~width ~poly ~reflect:true crc ~bit)
  in
  let token = List.tl_exn (Usb.token ~address:5 ~pid:in_ ~endpoint:1) in
  let data = List.tl_exn (Usb.data ~pid:Usb.data0 [ 1; 2; 3 ]) in
  print_s
    [%message
      ""
        ~crc5:(residue ~width:5 ~poly:0x14 (Usb_ls.bits_of_bytes token) : Int.Hex.t)
        ~crc16:(residue ~width:16 ~poly:0xa001 (Usb_ls.bits_of_bytes data) : Int.Hex.t)
        ~rtl:(Usb_frame_rx.crc5_residue : Int.Hex.t)
        ~rtl16:(Usb_frame_rx.crc16_residue : Int.Hex.t)];
  [%expect {| ((crc5 0x6) (crc16 0xb001) (rtl 0x6) (rtl16 0xb001)) |}]
;;

(* Full speed transmit, a bit every four cycles: the 10BASE-T sender's loop with the line
   table's NRZI on D+ and D-. The bits come from the data memory, stuffed beforehand,
   since [jmp stuff] would cost the loop two more cycles. The pins, sampled twice a cycle,
   go back through the receiver. *)
let fs_transmitter =
  {|
    set pins, 1              ; J
    set pindirs, 3
    pull                     ; the line bits less one
    mov y, osr
    set x, 0
    seek
    out null, 16             ; so the next out pulls from the data memory
bit:
    out pins, 1 [1]
    jmp y--, bit
    set pins, 0 [7]          ; SE0, two bits
    set pins, 1 [3]          ; J
    set pindirs, 0
    halt
|}
;;

let%expect_test "full speed transmit at four cycles a bit, back through the receiver" =
  let pair = Isa.first_bidir_pin in
  let config =
    { Program_config.default with
      out_base = pair
    ; out_count = 2
    ; set_base = pair
    ; set_count = 2
    ; autopull = true
    ; autopull_data = true
    ; line_code = true
    }
  in
  let packet = Usb.data ~pid:Usb.data0 [ 0xff; 0xff; 0x3c; 0x7e; 0x01; 0xfe; 0xff ] in
  let stuffed =
    Usb_ls.bits_of_bytes (0x80 :: packet)
    |> List.folding_map ~init:0 ~f:(fun ones bit ->
      match bit, ones with
      | 1, 5 -> 0, [ 1; 0 ]
      | 1, _ -> ones + 1, [ 1 ]
      | _ -> 0, [ 0 ])
    |> List.concat
  in
  let words =
    List.chunks_of stuffed ~length:16
    |> List.map ~f:(List.foldi ~init:0 ~f:(fun n word bit -> word lor (bit lsl n)))
  in
  let line = Queue.create () in
  let (_ : Machine.t) =
    Lockstep.lockstep
      ~cycles:(40 + (4 * List.length stuffed) + 24)
      ~preload:[ List.length stuffed - 1 ]
      ~data:words
      ~line_table:Line_code.nrzi
      ~config
      ~program:(Firmware.assemble fs_transmitter)
      ~inputs:(fun _ -> 0)
      ~react:(fun m ->
        let driven = (m.pin_dir lsr pair) land 3 = 3 in
        Queue.enqueue line (if driven then (m.pin_out lsr pair) land 3 else 1))
      ()
  in
  let line = Queue.to_list line in
  let edges =
    List.filter_mapi
      (List.zip_exn (List.drop_last_exn (1 :: line)) line)
      ~f:(fun n (before, now) -> Option.some_if (before land 1 <> now land 1) n)
  in
  let gaps =
    List.zip_exn (List.drop_last_exn edges) (List.tl_exn edges)
    |> List.map ~f:(fun (a, b) -> b - a)
  in
  let cycles =
    List.map line ~f:(fun pins ->
      let dp = pins land 1 in
      let dm = (pins lsr 1) land 1 in
      [ dp; dp ], [ dm; dm ])
  in
  let got = Both_edges_8.run cycles in
  print_s
    [%message
      ""
        ~line_bits:(List.length stuffed : int)
        ~stuffed_zeros:(List.length stuffed - (8 * (1 + List.length packet)) : int)
        ~edge_gaps_all_fours:(List.for_all gaps ~f:(fun g -> g % 4 = 0) : bool)
        ~shortest_gap:(List.min_elt gaps ~compare : int option)
        ~received:([%equal: Result.t list] got [ Result.of_packet packet ] : bool)];
  [%expect
    {|
    ("lockstep held" (cycles 440))
    ((line_bits 94) (stuffed_zeros 6) (edge_gaps_all_fours true)
     (shortest_gap (4)) (received true))
    |}]
;;

let ( <--. ) = Bits.( <--. )

module Two = Engines.Make (struct
    let engines = 2
  end)

module Chip = Hardcaml_test_harness.Lws_harness.Make (Two.I) (Two.O)

(* Eight words from [x] over and over, a pull every four cycles, so the pointer moves
   every other turn. *)
let stream =
  {|
top:
    seek [1]
    set y, 7
loop:
    out isr, 16 [1]
    jmp y--, loop
    jmp top
|}
;;

let hand_over = {|
    seek [2]
loop:
    out isr, 16
    wait rx
    push
    jmp loop
|}

let streaming =
  { Program_config.default with
    autopull = true
  ; autopull_data = true
  ; pull_threshold = 16
  }
;;

(* Both engines stream their own eight words in lockstep with [System] while a data packet
   lands at 24, and between turns they keep their words. Engine 1 then hands the packet's
   words to its host. *)
let%expect_test "a packet on the chip, beside two engines streaming data" =
  let random = Random.State.make [| 5 |] in
  let packet =
    Usb.data ~pid:Usb.data0 (List.init 20 ~f:(fun n -> ((n * 29) + 3) land 0xff))
  in
  let cycles =
    line ~random ~ppm:2500. ~jitter:2. ~skew:0. ~gap:3 [ packet ]
    |> sample ~random ~per_bit:8 ~per_cycle:2
  in
  let base = 24 in
  let memory =
    List.init (1 lsl Isa.data_addr_bits) ~f:(fun addr ->
      if addr < 16 then addr * 0x1111 lxor 0x5a5a else 0)
  in
  let program_of x = Firmware.assemble ([%string "    set x, %{x#Int}\n"] ^ stream) in
  let programs = [ program_of 0; program_of 8 ] in
  Chip.run
    ~random_initial_state:`All
    ~create:(Two.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let cycle () = Lws.cycle h in
       let o = Before_and_after_edge.after_edge outputs in
       let int r = Bits.to_unsigned_int !r in
       let port n = List.nth_exn i.hosts n in
       let load n config program =
         let p = port n in
         Engine.Config.iter2 p.config (Engine.Config.of_program_config config) ~f:( := );
         List.iteri program ~f:(fun addr word ->
           p.program_write.valid := Bits.vdd;
           p.program_write.addr <--. addr;
           p.program_write.data <--. word;
           cycle ());
         p.program_write.valid := Bits.gnd
       in
       i.clocking.clear := Bits.vdd;
       cycle ();
       i.clocking.clear := Bits.gnd;
       List.iteri programs ~f:(fun n program -> load n streaming program);
       let p = port 0 in
       List.iteri memory ~f:(fun addr word ->
         p.data_write.valid := Bits.vdd;
         p.data_write.addr <--. addr;
         p.data_write.data <--. word;
         cycle ());
       p.data_write.valid := Bits.gnd;
       let machine program =
         Machine.create ~config:streaming ~program
         |> ok_exn
         |> Fn.flip Machine.load_data memory
         |> ok_exn
       in
       let model = ref (System.create (List.map programs ~f:machine)) in
       (* A start pulse, a cycle for the fetch, then the cores as [Machine.create] has
          them. *)
       List.iter [ 0; 1 ] ~f:(fun n -> (port n).start := Bits.vdd);
       cycle ();
       List.iter [ 0; 1 ] ~f:(fun n -> (port n).start := Bits.gnd);
       cycle ();
       i.frame.base <--. base;
       i.frame_usb := Bits.vdd;
       i.frame.arm := Bits.vdd;
       let mismatch = ref None in
       let step () =
         cycle ();
         i.frame.arm := Bits.gnd;
         model := System.step !model ~pads:0;
         List.iteri (List.zip_exn !model.engines o.engines) ~f:(fun n (m, out) ->
           if Option.is_none !mismatch
              && not
                   (Lockstep.State.equal
                      (Lockstep.State.of_machine m)
                      (Lockstep.State.of_outputs out))
           then mismatch := Some n)
       in
       List.iter cycles ~f:(fun (dp, dm) ->
         i.rd := Bits.of_bit_list (List.rev dp);
         i.dm := Bits.of_bit_list (List.rev dm);
         step ());
       i.rd <--. 0b11;
       i.dm <--. 0;
       for _ = 1 to 100 do
         step ()
       done;
       let s = Usb_frame_rx.Status.map o.usb ~f:int in
       (* Engine 1 hands the packet over. *)
       let p = port 1 in
       p.stop := Bits.vdd;
       cycle ();
       p.stop := Bits.gnd;
       load
         1
         streaming
         (Firmware.assemble ([%string "    set x, %{base#Int}\n"] ^ hand_over));
       p.start := Bits.vdd;
       cycle ();
       p.start := Bits.gnd;
       let sent = Manchester_line.words packet in
       let handed = ref [] in
       for _ = 1 to 400 do
         if List.length !handed < List.length sent
            && int (List.nth_exn o.engines 1).rx_level > 0
         then (
           handed := int (List.nth_exn o.engines 1).rx_head :: !handed;
           p.rx_pop := Bits.vdd)
         else p.rx_pop := Bits.gnd;
         cycle ()
       done;
       p.rx_pop := Bits.gnd;
       print_s
         [%message
           ""
             ~lockstep:(!mismatch : int option)
             ~status:(s : int Usb_frame_rx.Status.t)
             ~handed_as_sent:([%equal: int list] (List.rev !handed) sent : bool)])
  [@nontail];
  [%expect
    {|
    ((lockstep ())
     (status
      ((words 12) (finished 1) (crc5_ok 0) (crc16_ok 1) (good 1) (half 1)
       (aligned 1) (stuff_error 0) (dropped 0) (receiving 0) (armed 0)))
     (handed_as_sent true))
    |}]
;;

(* Engine 0 streams its words and reads the status pins every eight. Engine 1, the
   receivers' owner, waits on the finished pin, then hands over the pins and the packet. *)
let watch =
  {|
    set x, 0
top:
    seek [1]
    set y, 7
loop:
    out null, 16 [1]
    jmp y--, loop
    in pins, 4
    wait rx
    push
    jmp top
|}
;;

let owned ~base =
  [%string
    {|
    set x, %{base#Int}
    wait 1 pin %{Isa.first_status_pin#Int}
    in pins, 4
    push
    seek [2]
loop:
    out isr, 16
    wait rx
    push
    jmp loop
|}]
;;

(* Both engines against [System] every cycle, with the status pins the chip shows given to
   the model's owner and the packet's words given to its memory once they are in. The
   owner sees finished and good as it leaves the wait, and engine 0 reads 0 on every
   status pin. A stuffing error lands no words, so only the owner's pins are shown. *)
let owner_waits ?corrupt packet =
  let random = Random.State.make [| 7 |] in
  let cycles =
    line ?corrupt ~random ~ppm:(-2500.) ~jitter:2. ~skew:0. ~gap:3 [ packet ]
    |> sample ~random ~per_bit:8 ~per_cycle:2
  in
  let base = 24 in
  let sent = Manchester_line.words packet in
  let memory =
    List.init (1 lsl Isa.data_addr_bits) ~f:(fun addr ->
      if addr < 16 then addr * 0x1111 lxor 0xa5a5 else 0)
  in
  let config = { streaming with in_base = Isa.first_status_pin; in_shift = Left } in
  let programs = [ Firmware.assemble watch; Firmware.assemble (owned ~base) ] in
  Chip.run
    ~random_initial_state:`All
    ~create:(Two.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let cycle () = Lws.cycle h in
       let o = Before_and_after_edge.after_edge outputs in
       let int r = Bits.to_unsigned_int !r in
       let port n = List.nth_exn i.hosts n in
       i.clocking.clear := Bits.vdd;
       cycle ();
       i.clocking.clear := Bits.gnd;
       List.iteri programs ~f:(fun n program ->
         let p = port n in
         Engine.Config.iter2 p.config (Engine.Config.of_program_config config) ~f:( := );
         List.iteri program ~f:(fun addr word ->
           p.program_write.valid := Bits.vdd;
           p.program_write.addr <--. addr;
           p.program_write.data <--. word;
           cycle ());
         p.program_write.valid := Bits.gnd);
       let p = port 0 in
       List.iteri memory ~f:(fun addr word ->
         p.data_write.valid := Bits.vdd;
         p.data_write.addr <--. addr;
         p.data_write.data <--. word;
         cycle ());
       p.data_write.valid := Bits.gnd;
       i.frame_owner := Bits.vdd;
       i.frame_usb := Bits.vdd;
       i.frame.base <--. base;
       i.frame.arm := Bits.vdd;
       cycle ();
       i.frame.arm := Bits.gnd;
       let machine program =
         Machine.create ~config ~program
         |> ok_exn
         |> Fn.flip Machine.load_data memory
         |> ok_exn
       in
       let model = ref (System.create (List.map programs ~f:machine)) in
       List.iter [ 0; 1 ] ~f:(fun n -> (port n).start := Bits.vdd);
       cycle ();
       List.iter [ 0; 1 ] ~f:(fun n -> (port n).start := Bits.gnd);
       cycle ();
       (* Finished, good, receiving and error, as the owner reads them this cycle. *)
       let status () =
         let u = Usb_frame_rx.Status.map o.usb ~f:int in
         u.finished
         lor (u.good lsl 1)
         lor (u.receiving lsl 2)
         lor ((u.dropped lor u.stuff_error) lsl 3)
       in
       let handed = Array.create ~len:2 [] in
       let mismatch = ref None in
       let landed = ref false in
       let step dp dm =
         i.rd := Bits.of_bit_list (List.rev dp);
         i.dm := Bits.of_bit_list (List.rev dm);
         let status = status () in
         if status land 1 = 1 && not !landed
         then (
           landed := true;
           List.iteri sent ~f:(fun n word ->
             (List.nth_exn !model.engines 1).data.(base + n) <- word));
         List.iter [ 0; 1 ] ~f:(fun n ->
           let m = List.nth_exn !model.engines n in
           let pop = not (List.is_empty m.rx_fifo) in
           (port n).rx_pop := Bits.of_bool pop;
           if pop
           then (
             handed.(n) <- int (List.nth_exn o.engines n).rx_head :: handed.(n);
             model
             := System.update !model n ~f:(fun m ->
                  Machine.read_rx m |> Option.value_exn |> snd)));
         cycle ();
         model := System.step !model ~owner:1 ~status ~pads:0;
         List.iteri (List.zip_exn !model.engines o.engines) ~f:(fun n (m, out) ->
           if Option.is_none !mismatch
              && not
                   (Lockstep.State.equal
                      (Lockstep.State.of_machine m)
                      (Lockstep.State.of_outputs out))
           then mismatch := Some n)
       in
       List.iter cycles ~f:(fun (dp, dm) -> step dp dm);
       for _ = 1 to 200 do
         step [ 1; 1 ] [ 0; 0 ]
       done;
       let handed = Array.map handed ~f:List.rev in
       let owner = handed.(1) in
       if Option.is_some corrupt
       then print_s [%message "" ~owner_saw:(List.hd owner : int option)]
       else
         print_s
           [%message
             ""
               ~lockstep:(!mismatch : int option)
               ~owner_saw:(List.hd owner : int option)
               ~handed_as_sent:
                 ([%equal: int list]
                    (List.take (List.drop owner 1) (List.length sent))
                    sent
                  : bool)
               ~other_reads:(handed.(0) |> List.dedup_and_sort ~compare : int list)
               ~other_pushes:(List.length handed.(0) : int)])
  [@nontail]
;;

let%expect_test "the receivers' owner waits on its status pin for a packet" =
  owner_waits
    (Usb.data ~pid:Usb.data0 (List.init 20 ~f:(fun n -> ((n * 41) + 9) land 0xff)));
  [%expect
    {|
    ((lockstep ()) (owner_saw (3)) (handed_as_sent true) (other_reads (0))
     (other_pushes 25))
    |}];
  (* finished and error, with good low *)
  owner_waits
    ~corrupt:seventh_one
    (Usb.data ~pid:Usb.data1 [ 0xff; 0xff; 0x3c; 0x7e; 0x01 ]);
  [%expect {| (owner_saw (9)) |}]
;;

(* The bytes of the packet that sigrok's usb_packet prints as [line], which leaves out the
   CRC. The decode job fails if sigrok finds one wrong. *)
let bytes_of_annotation line =
  match String.split line ~on:' ' with
  | [ "ACK" ] -> [ Usb.ack ]
  | [ "NAK" ] -> [ Usb.nak ]
  | [ "SOF"; frame ] ->
    let frame = Int.of_string frame in
    Usb.token ~pid:0xa5 ~address:(frame land 0x7f) ~endpoint:(frame lsr 7)
  | [ (("OUT" | "IN" | "SETUP") as kind); "ADDR"; address; "EP"; endpoint ] ->
    let pid =
      match kind with
      | "OUT" -> 0xe1
      | "IN" -> in_
      | _ -> 0x2d
    in
    Usb.token ~pid ~address:(Int.of_string address) ~endpoint:(Int.of_string endpoint)
  | (("DATA0" | "DATA1") as kind) :: "[" :: data ->
    List.filter data ~f:(fun byte -> not (String.equal byte "]"))
    |> List.map ~f:(fun byte -> Int.of_string ("0x" ^ byte))
    |> Usb.data ~pid:(if String.equal kind "DATA0" then Usb.data0 else Usb.data1)
  | _ -> raise_s [%message "not a packet's line" line]
;;

(* A host setting up a CP2102 serial adapter, from sigrok-dumps, sampled at 50 MS/s. The
   file lists the packets sigrok reads there. Each must land with its bytes and CRC, and
   be good unless it is a handshake, which has no CRC. The receiver samples at 96 MS/s, so
   each of its samples repeats the capture's most recent one. *)
let%expect_test "a real host and device, packet for packet as sigrok reads them" =
  let module Harness =
    Hardcaml_test_harness.Lws_harness.Make (Usb_frame_rx.I) (Usb_frame_rx.O)
  in
  let notes, runs =
    In_channel.read_lines "captures/usb_cp2102.trace"
    |> List.partition_tf ~f:(String.is_prefix ~prefix:"#")
  in
  let sent =
    List.filter_map notes ~f:(String.chop_prefix ~prefix:"# sigrok expect usb_packet-1: ")
    |> List.map ~f:(fun line ->
      let bytes = bytes_of_annotation line in
      Manchester_line.words bytes, List.length bytes > 1)
  in
  let levels =
    Array.concat_map (Array.of_list runs) ~f:(fun run ->
      match String.split run ~on:' ' with
      | samples :: _ :: uio_in :: _ ->
        Array.create ~len:(Int.of_string samples) (Int.of_string ("0x" ^ uio_in))
      | _ -> raise_s [%message "not a trace line" run])
  in
  let received = Queue.create () in
  Harness.run ~create:Usb_frame_rx.hierarchical (fun (h @ local) ~inputs ~outputs ->
    let outputs = Before_and_after_edge.after_edge outputs in
    let flag x = Bits.to_bool !x in
    inputs.clocking.clear := Bits.vdd;
    Lws.step h;
    inputs.clocking.clear := Bits.gnd;
    inputs.may_write := Bits.vdd;
    inputs.control.rearm := Bits.vdd;
    inputs.control.arm := Bits.vdd;
    Lws.step h;
    inputs.control.arm := Bits.gnd;
    let words = Queue.create () in
    let was_finished = ref false in
    for cycle = 0 to (Array.length levels * 48 / 50) - 1 do
      let samples pin =
        List.init 2 ~f:(fun k -> (levels.(((2 * cycle) + k) * 50 / 96) lsr pin) land 1)
        |> List.rev
        |> Bits.of_bit_list
      in
      inputs.dp := samples 0;
      inputs.dm := samples 1;
      Lws.step h;
      if flag outputs.write.valid
      then Queue.enqueue words (Bits.to_unsigned_int !(outputs.write.data));
      let finished = flag outputs.status.finished in
      if finished && not !was_finished
      then (
        Queue.enqueue received (Queue.to_list words, flag outputs.status.good);
        Queue.clear words);
      was_finished := finished
    done);
  let received = Queue.to_list received in
  [%test_result: (Int.Hex.t list * bool) list] received ~expect:sent;
  print_s
    [%message
      "" ~packets:(List.length received : int) ~good:(List.count received ~f:snd : int)];
  [%expect {| ((packets 417) (good 242)) |}]
;;
