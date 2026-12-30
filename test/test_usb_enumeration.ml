open! Core
open Usb

(* A keyboard and a mouse behind one interrupt endpoint, told apart by the report ID. *)
let report_descriptor =
  [ 0x05
  ; 0x01
  ; 0x09
  ; 0x06
  ; 0xa1
  ; 0x01
  ; 0x85
  ; 0x01
  ; 0x05
  ; 0x07
  ; 0x19
  ; 0xe0
  ; 0x29
  ; 0xe7
  ; 0x15
  ; 0x00
  ; 0x25
  ; 0x01
  ; 0x75
  ; 0x01
  ; 0x95
  ; 0x08
  ; 0x81
  ; 0x02
  ; 0x95
  ; 0x06
  ; 0x75
  ; 0x08
  ; 0x15
  ; 0x00
  ; 0x25
  ; 0x65
  ; 0x05
  ; 0x07
  ; 0x19
  ; 0x00
  ; 0x29
  ; 0x65
  ; 0x81
  ; 0x00
  ; 0xc0
  ; 0x05
  ; 0x01
  ; 0x09
  ; 0x02
  ; 0xa1
  ; 0x01
  ; 0x85
  ; 0x02
  ; 0x09
  ; 0x01
  ; 0xa1
  ; 0x00
  ; 0x05
  ; 0x09
  ; 0x19
  ; 0x01
  ; 0x29
  ; 0x03
  ; 0x15
  ; 0x00
  ; 0x25
  ; 0x01
  ; 0x95
  ; 0x03
  ; 0x75
  ; 0x01
  ; 0x81
  ; 0x02
  ; 0x95
  ; 0x01
  ; 0x75
  ; 0x05
  ; 0x81
  ; 0x03
  ; 0x05
  ; 0x01
  ; 0x09
  ; 0x30
  ; 0x09
  ; 0x31
  ; 0x15
  ; 0x81
  ; 0x25
  ; 0x7f
  ; 0x75
  ; 0x08
  ; 0x95
  ; 0x02
  ; 0x81
  ; 0x06
  ; 0xc0
  ; 0xc0
  ]
;;

let device_descriptor =
  [ 18; 1; 0x10; 0x01; 0; 0; 0; 8; 0x09; 0x12; 0x01; 0x00; 0x00; 0x01; 0; 0; 0; 1 ]
;;

let configuration_descriptor =
  let report_length = List.length report_descriptor in
  [ 9; 2; 34; 0; 1; 1; 0; 0x80; 50 ]
  @ [ 9; 4; 0; 0; 1; 3; 0; 0; 0 ]
  @ [ 9; 0x21; 0x11; 0x01; 0; 1; 0x22; report_length land 0xff; report_length lsr 8 ]
  @ [ 7; 5; 0x81; 3; 8; 0; 10 ]
;;

let descriptors =
  [ 1, device_descriptor; 2, configuration_descriptor; 0x22, report_descriptor ]
;;

let%expect_test "a host enumerates the keyboard and mouse and reads reports" =
  let t = create ~descriptors ~latency:6000 () in
  let read name request expected =
    let bytes = control_in t request in
    print_s
      [%message
        name
          ~bytes:(List.length bytes : int)
          ~correct:([%equal: int list] bytes expected : bool)
          ~naks_so_far:(naks t : int)]
  in
  reset t;
  read
    "first eight bytes of the device descriptor"
    (Request.get_descriptor ~kind:1 ~length:8 ())
    (List.take device_descriptor 8);
  reset t;
  control_out t (Request.set_address 7);
  print_s [%message "address set" ~naks_so_far:(naks t : int)];
  read
    "device descriptor"
    (Request.get_descriptor ~kind:1 ~length:18 ())
    device_descriptor;
  read
    "configuration header"
    (Request.get_descriptor ~kind:2 ~length:9 ())
    (List.take configuration_descriptor 9);
  read
    "configuration"
    (Request.get_descriptor ~kind:2 ~length:34 ())
    configuration_descriptor;
  control_out t (Request.set_configuration 1);
  read
    "report descriptor"
    (Request.get_descriptor
       ~interface:true
       ~kind:0x22
       ~length:(List.length report_descriptor)
       ())
    report_descriptor;
  let poll () = interrupt_in t ~endpoint:1 in
  print_s [%message "nothing to report" ~_:(poll () : int list option)];
  (* The letter h down, then up, then the mouse five right and three up. *)
  List.iter
    [ [ 1; 0; 0x0b; 0; 0; 0; 0; 0 ]; [ 1; 0; 0; 0; 0; 0; 0; 0 ]; [ 2; 0; 5; 0xfd ] ]
    ~f:(fun payload ->
      report t payload;
      let rec until_data tries =
        match poll () with
        | Some bytes -> bytes
        | None when tries > 0 -> until_data (tries - 1)
        | None -> []
      in
      print_s [%message "report" ~_:(until_data 20 : int list)]);
  (* A report pending when a control transfer starts is dropped, and the board requeues
     it. *)
  report t [ 2; 1; 0; 0 ];
  read
    "device descriptor with a report in the way"
    (Request.get_descriptor ~kind:1 ~length:18 ())
    device_descriptor;
  let rec until_data tries =
    match poll () with
    | Some bytes -> bytes
    | None when tries > 0 -> until_data (tries - 1)
    | None -> []
  in
  print_s [%message "the report afterwards" ~_:(until_data 20 : int list)];
  (* After a bus reset the device is back at address 0. *)
  reset t;
  read
    "device descriptor at address 0 after a reset"
    (Request.get_descriptor ~kind:1 ~length:8 ())
    (List.take device_descriptor 8);
  print_s [%message (faults t : Protocol_emulator.Machine.Fault.t)];
  [%expect
    {|
    ("first eight bytes of the device descriptor" (bytes 8) (correct true)
     (naks_so_far 1))
    ("address set" (naks_so_far 2))
    ("device descriptor" (bytes 18) (correct true) (naks_so_far 5))
    ("configuration header" (bytes 9) (correct true) (naks_so_far 7))
    (configuration (bytes 34) (correct true) (naks_so_far 12))
    ("report descriptor" (bytes 93) (correct true) (naks_so_far 25))
    ("nothing to report" ())
    (report (1 0 11 0 0 0 0 0))
    (report (1 0 0 0 0 0 0 0))
    (report (2 0 5 253))
    ("device descriptor with a report in the way" (bytes 18) (correct true)
     (naks_so_far 38))
    ("the report afterwards" (2 1 0 0))
    ("device descriptor at address 0 after a reset" (bytes 8) (correct true)
     (naks_so_far 39))
    ("faults t"
     ((underflow false) (overflow false) (missed_deadline false) (decode false)
      (assumption false)))
    |}]
;;

let%expect_test "a bus reset with a report still queued" =
  let t = create ~descriptors ~latency:6000 () in
  reset t;
  control_out t (Request.set_address 7);
  control_out t (Request.set_configuration 1);
  (* Nobody polls, so the report is in the tx fifo when the reset ends. *)
  report t [ 1; 0; 0x0b; 0; 0; 0; 0; 0 ];
  reset t;
  let bytes = control_in t (Request.get_descriptor ~kind:1 ~length:18 ()) in
  print_s
    [%message
      "device descriptor at address 0"
        ~correct:([%equal: int list] bytes device_descriptor : bool)
        ~nothing_to_report:(interrupt_in t ~endpoint:1 : int list option)
        (faults t : Protocol_emulator.Machine.Fault.t)];
  [%expect
    {|
    ("device descriptor at address 0" (correct true) (nothing_to_report ())
     ("faults t"
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "a report whose ACK is lost comes again" =
  let t = create ~descriptors ~latency:3000 () in
  report t [ 2; 1; 0; 0 ];
  List.iter [ true; false; false ] ~f:(fun lose_ack ->
    let rec poll tries =
      match interrupt_in ~lose_ack t ~endpoint:1 with
      | None when tries > 0 -> poll (tries - 1)
      | payload -> payload
    in
    print_s [%message (lose_ack : bool) (poll 20 : int list option)]);
  [%expect
    {|
    ((lose_ack true) ("poll 20" ((2 1 0 0))))
    ((lose_ack false) ("poll 20" ((2 1 0 0))))
    ((lose_ack false) ("poll 20" ()))
    |}]
;;

(* A shorter enumeration ending in an endpoint 1 report, for the replay tests below. *)
let conversation () =
  let t = create ~reset_cycles:4000 ~descriptors ~latency:3000 () in
  reset t;
  let (_ : int list) = control_in t (Request.get_descriptor ~kind:1 ~length:8 ()) in
  reset t;
  control_out t (Request.set_address 7);
  let (_ : int list) = control_in t (Request.get_descriptor ~kind:1 ~length:18 ()) in
  let (_ : int list) = control_in t (Request.get_descriptor ~kind:2 ~length:34 ()) in
  control_out t (Request.set_configuration 1);
  report t [ 2; 1; 0; 0 ];
  let (_ : int list) = control_in t (Request.get_descriptor ~kind:1 ~length:8 ()) in
  let rec until_data tries =
    match interrupt_in t ~endpoint:1 with
    | Some bytes -> bytes
    | None when tries > 0 -> until_data (tries - 1)
    | None -> []
  in
  t, until_data 20
;;

(* Every load replayed in the lockstep harness: the Hardcaml core must match the model's
   state after every edge. The host keeps to the single-edge premise the certificate rests
   on: no arm finds D+ already high, and none sees it fall again before the wait. *)
let%expect_test "the enumeration in lockstep with the hardware" =
  let t, report = conversation () in
  print_s [%message (report : int list)];
  List.iter (recording t) ~f:(fun (address, cycles) ->
    let cycles = Array.of_list cycles in
    let program = Firmware.assemble (Usb.device ~address ~half_period:(bit_period / 2)) in
    let premise = Premise.create () in
    let (_ : Protocol_emulator.Machine.t), mismatch =
      Lockstep.run
        ~cycles:(Array.length cycles)
        ~premise
        ~config:Usb.device_config
        ~program
        ~preload:[ bit_period ]
        ~inputs:(fun n -> fst cycles.(n))
        ~host:(fun n -> { Lockstep.Host.idle with tx = snd cycles.(n); pop_rx = true })
        ()
    in
    print_s
      [%message
        "load"
          (address : int)
          ~cycles:(Array.length cycles : int)
          ~held:(Option.is_none mismatch : bool)
          ~premise:(Premise.count premise : Premise.Count.t)]);
  [%expect
    {|
    (report (2 1 0 0))
    (load (address 0) (cycles 5441) (held true)
     (premise ((arms 1) (at_captured_level 0) (left_captured_level 0))))
    (load (address 0) (cycles 28000) (held true)
     (premise ((arms 8) (at_captured_level 0) (left_captured_level 0))))
    (load (address 0) (cycles 21215) (held true)
     (premise ((arms 6) (at_captured_level 0) (left_captured_level 0))))
    (load (address 7) (cycles 168032) (held true)
     (premise ((arms 47) (at_captured_level 0) (left_captured_level 0))))
    |}]
;;

(* Every load against the analyser, assuming [single_capture_edge] as the published
   certificate does (a standard host gives it). Every issue must fall inside the analysis. *)
let%expect_test "the enumeration stays inside the analysis of the device" =
  let t, (_ : int list) = conversation () in
  List.iter (recording t) ~f:(fun (address, cycles) ->
    let cycles = Array.of_list cycles in
    let words = Firmware.assemble (Usb.device ~address ~half_period:(bit_period / 2)) in
    (* As in the lockstep harness: push after an edge, pop before one. *)
    let host n m =
      let m =
        if n = 0
        then m
        else
          Option.fold
            (snd cycles.(n - 1))
            ~init:m
            ~f:(fun m word -> Protocol_emulator.Machine.write_tx m word |> ok_exn)
      in
      match Protocol_emulator.Machine.read_rx m with
      | Some (_, m) -> m
      | None -> m
    in
    let { Soundness.issues; reached; violations; _ } =
      Soundness.check
        ~period:bit_period
        ~single_capture_edge:true
        ~preload:[ bit_period ]
        ~config:Usb.device_config
        [ { cycles = Array.length cycles; inputs = (fun n -> fst cycles.(n)); host } ]
        words
    in
    let reached = [%string "%{reached#Int}/%{List.length words#Int}"] in
    let violations = List.take violations 3 in
    print_s
      [%message
        "load"
          (address : int)
          (issues : int)
          (reached : string)
          (violations : (int * int * int * int) list)]);
  [%expect
    {|
    (load (address 0) (issues 8) (reached 8/388) (violations ()))
    (load (address 0) (issues 2889) (reached 300/388) (violations ()))
    (load (address 0) (issues 1942) (reached 283/388) (violations ()))
    (load (address 7) (issues 18319) (reached 340/388) (violations ()))
    |}]
;;
