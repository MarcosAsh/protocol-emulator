open! Core
open Protocol_emulator
open Firmware

let period = 16

(* A transmitter on one engine and a receiver on the other, with nothing outside the chip. *)
let cross_wired ~line ~transmitter =
  let rx_config =
    { Uart.rx_config with in_base = line; jmp_pin = line; capture_pin = line }
  in
  let system =
    System_lockstep.lockstep
      ~cycles:500
      ~pads:(fun _ -> 0)
      [ { config = { Program_config.default with set_base = line; out_base = line }
        ; program = assemble transmitter
        ; preload = [ 0x55; 0xa3 ]
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ; { config = rx_config
        ; program = assemble (Uart.rx_on ~pin:line ~period)
        ; preload = []
        ; data = []
        ; assumptions =
            { System_lockstep.Assumptions.none with single_capture_edge = true }
        }
      ]
  in
  List.iteri system.engines ~f:(fun engine m ->
    print_s
      [%message
        ""
          (engine : int)
          (m.rx_fifo : int list)
          (m.irq : bool)
          (m.fault : Machine.Fault.t)])
;;

let%expect_test "uart from one engine to the other over a pin" =
  cross_wired
    ~line:Isa.first_bidir_pin
    ~transmitter:("    set pindirs, 1\n" ^ Uart.tx ~period);
  [%expect
    {|
    ("lockstep held" (cycles 500))
    ((engine 0) (m.rx_fifo ()) (m.irq false)
     (m.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    ((engine 1) (m.rx_fifo (85 163)) (m.irq false)
     (m.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

let%expect_test "uart from one engine to the other over a wire" =
  cross_wired ~line:Isa.num_pins ~transmitter:(Uart.tx ~period);
  [%expect
    {|
    ("lockstep held" (cycles 500))
    ((engine 0) (m.rx_fifo ()) (m.irq false)
     (m.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    ((engine 1) (m.rx_fifo (85 163)) (m.irq false)
     (m.fault
      ((underflow false) (overflow false) (missed_deadline false) (decode false)
       (assumption false))))
    |}]
;;

(* Random programs, pads and host traffic on both engines: chip and model agree. *)
let%expect_test "random programs on two engines in lockstep" =
  let random = Splittable_random.of_int 5 in
  let int hi = Splittable_random.int random ~lo:0 ~hi in
  let failed =
    List.init 32 ~f:(fun seed ->
      let setups =
        List.init 2 ~f:(fun _ ->
          let config = Random_program.config random in
          { System_lockstep.Setup.config
          ; program = Random_program.program ~waits:`Input_pins random ~config
          ; preload = []
          ; data = []
          ; assumptions = System_lockstep.Assumptions.none
          })
      in
      let levels = ref [ 0; 0 ] in
      let host _ =
        List.map !levels ~f:(fun level ->
          { Lockstep.Host.idle with
            tx =
              (if level < Machine.fifo_depth && int 3 = 0 then Some (int 0xffff) else None)
          ; pop_rx = int 3 = 0
          })
      in
      let react (system : System.t) =
        levels := List.map system.engines ~f:(fun m -> List.length m.tx_fifo)
      in
      let pads _ = int ((1 lsl Isa.num_pins) - 1) in
      match System_lockstep.run ~cycles:1000 ~host ~react ~pads setups with
      | _, None -> None
      | _, Some mismatch ->
        print_s [%message "MISMATCH" (seed : int) (mismatch : System_lockstep.Mismatch.t)];
        Some seed)
    |> List.filter_opt
  in
  print_s [%message (failed : int list)];
  if not (List.is_empty failed)
  then raise_s [%message "random programs out of lockstep" (failed : int list)];
  [%expect {| (failed ()) |}]
;;

(* Engine 0 sends two bytes at 115200 baud over a wire and engine 1 stamps every edge. The
   host pops the stamps whenever it likes. The certificate puts each edge a whole number
   of bit periods after its start bit. The one unbounded edge is the line going idle,
   which comes before any deadline. *)
let%expect_test "one engine times the other's uart edges" =
  let line = Isa.num_pins in
  let period = 434 in
  let bytes = [ 0x55; 0xa3 ] in
  let transmitter = { Program_config.default with set_base = line; out_base = line } in
  Timing_report.print ~config:transmitter ~period Uart.tx_host_rate;
  let random = Splittable_random.of_int 1 in
  let fifo = ref [] in
  let stamps = ref [] in
  let host _ =
    let pop = (not (List.is_empty !fifo)) && Splittable_random.bool random in
    if pop then stamps := List.hd_exn !fifo :: !stamps;
    [ Lockstep.Host.idle; { Lockstep.Host.idle with pop_rx = pop } ]
  in
  let react (system : System.t) = fifo := (List.nth_exn system.engines 1).rx_fifo in
  let (_ : System.t) =
    System_lockstep.lockstep
      ~cycles:10_000
      ~host
      ~react
      ~pads:(fun _ -> 0)
      [ { config = transmitter
        ; program = assemble Uart.tx_host_rate
        ; preload = period :: bytes
        ; data = []
        ; assumptions = { System_lockstep.Assumptions.none with period = Some period }
        }
      ; { config = edge_logger_config ~pin:line
        ; program = assemble (edge_logger ~pin:line)
        ; preload = []
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ]
  in
  (* The first stamp is the line going idle, then each frame, start bit first. *)
  let frame byte =
    let levels = (0 :: List.init 8 ~f:(fun i -> (byte lsr i) land 1)) @ [ 1 ] in
    List.filter_mapi levels ~f:(fun bit level ->
      let before = if bit = 0 then 1 else List.nth_exn levels (bit - 1) in
      Option.some_if (level <> before) (level, bit * period))
  in
  let rec table stamps = function
    | [] -> ()
    | byte :: rest ->
      let edges = frame byte in
      let #(measured, stamps) = List.split_n stamps (List.length edges) in
      let start = List.hd_exn measured in
      List.iter2_exn edges measured ~f:(fun (level, predicted) stamp ->
        printf
          "0x%02x  %s  %9d  %8d\n"
          byte
          (if level = 1 then "rise" else "fall")
          predicted
          ((stamp - start) land 0xffff));
      table stamps rest
  in
  print_endline "byte  edge  predicted  measured";
  table (List.drop (List.rev !stamps) 1) bytes;
  [%expect
    {|
      3  set pins, 1                  phase ?..?  edge ?..?  jitter ?  gap ?..?
      8  set pins, 0                  phase 1  edge 2  gap 5..?
     11  out pins, 1                  phase -433  edge -432  gap 433..435
     14  set pins, 1                  phase -433  edge -432  gap 434
    ((words 17) (edge_jitter unbounded) (sample_jitter 0) (side_jitter 0)
     (may_miss 0))
    ("lockstep held" (cycles 10000))
    byte  edge  predicted  measured
    0x55  fall          0         0
    0x55  rise        434       434
    0x55  fall        868       868
    0x55  rise       1302      1302
    0x55  fall       1736      1736
    0x55  rise       2170      2170
    0x55  fall       2604      2604
    0x55  rise       3038      3038
    0x55  fall       3472      3472
    0x55  rise       3906      3906
    0xa3  fall          0         0
    0xa3  rise        434       434
    0xa3  fall       1302      1302
    0xa3  rise       2604      2604
    0xa3  fall       3038      3038
    0xa3  rise       3472      3472
    |}]
;;

(* Engine 0's pushes go to engine 1's tx fifo, waiting while it is full. Engine 1 copies
   each word to its own rx fifo more slowly, and the host empties that now and then.
   Nothing is lost and nothing faults. *)
let%expect_test "a routed engine feeds the other with no host between" =
  let random = Splittable_random.of_int 3 in
  let popped = ref [] in
  let rx = ref [] in
  let host _ =
    let pop = (not (List.is_empty !rx)) && Splittable_random.int random ~lo:0 ~hi:7 = 0 in
    if pop then popped := List.hd_exn !rx :: !popped;
    [ Lockstep.Host.idle; { Lockstep.Host.idle with pop_rx = pop } ]
  in
  let react (system : System.t) = rx := (List.nth_exn system.engines 1).rx_fifo in
  let system =
    System_lockstep.lockstep
      ~cycles:1500
      ~host
      ~react
      ~pads:(fun _ -> 0)
      [ { config = { Program_config.default with route = true }
        ; program =
            assemble
              {|
loop:
    wait rx                  ; room in engine 1's tx fifo
    mov isr, x
    push
    add x, 1
    jmp loop
|}
        ; preload = []
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ; { config = Program_config.default
        ; program =
            assemble
              {|
loop:
    wait tx
    pull
    mov isr, osr
    wait rx
    push [15]
    jmp loop
|}
        ; preload = []
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ]
  in
  let popped = List.rev !popped in
  print_s
    [%message
      ""
        ~in_order:
          ([%equal: int list] popped (List.init (List.length popped) ~f:Fn.id) : bool)
        ~words:(List.length popped : int)
        ~faults:(List.map system.engines ~f:(fun m -> m.fault) : Machine.Fault.t list)];
  [%expect
    {|
    ("lockstep held" (cycles 1500))
    ((in_order true) (words 68)
     (faults
      (((underflow false) (overflow false) (missed_deadline false) (decode false)
        (assumption false))
       ((underflow false) (overflow false) (missed_deadline false) (decode false)
        (assumption false)))))
    |}]
;;

(* As above, but routing, line tables, premises and the start of every engine are drawn at
   random too. The host writes no tx fifo another engine feeds. *)
let%expect_test "random programs on two engines with the add-ons in lockstep" =
  let random = Splittable_random.of_int 8 in
  let int hi = Splittable_random.int random ~lo:0 ~hi in
  let bool () = Splittable_random.bool random in
  let routed = ref 0 in
  let failed =
    List.init 24 ~f:(fun seed ->
      let setups =
        List.init 2 ~f:(fun _ ->
          let config =
            { (Random_program.config random) with route = bool (); line_code = bool () }
          in
          { System_lockstep.Setup.config
          ; program = Random_program.program ~waits:`Input_pins random ~config
          ; preload = []
          ; data = []
          ; assumptions =
              { System_lockstep.Assumptions.none with single_capture_edge = bool () }
          })
      in
      let line_tables =
        List.init 2 ~f:(fun _ ->
          Line_code.of_words
            (List.init Line_code.states ~f:(fun _ -> int 0xffff land 0x3f3f)
             @ [ int 0xff ])
          |> ok_exn)
      in
      let fed n =
        (List.nth_exn setups ((n + 1) % 2)).System_lockstep.Setup.config.route
      in
      let levels = ref [ 0; 0 ] in
      let host _ =
        List.mapi !levels ~f:(fun n level ->
          { Lockstep.Host.idle with
            tx =
              (if (not (fed n)) && level < Machine.fifo_depth && int 3 = 0
               then Some (int 0xffff)
               else None)
          ; pop_rx = int 3 = 0
          })
      in
      let saw_routed = ref false in
      let react (system : System.t) =
        levels := List.map system.engines ~f:(fun m -> List.length m.tx_fifo);
        if List.exists system.engines ~f:(fun m -> Option.is_some m.routed)
        then saw_routed := true
      in
      let pads _ = int ((1 lsl Isa.num_pins) - 1) in
      match
        System_lockstep.run
          ~cycles:800
          ~host
          ~react
          ~line_tables
          ~start_all:(bool ())
          ~pads
          setups
      with
      | _, None ->
        if !saw_routed then incr routed;
        None
      | _, Some mismatch ->
        print_s [%message "MISMATCH" (seed : int) (mismatch : System_lockstep.Mismatch.t)];
        Some seed)
    |> List.filter_opt
  in
  print_s [%message (failed : int list) (!routed : int)];
  [%expect {| ((failed ()) (!routed 9)) |}]
;;

(* Engine 0 drives pin 12 and OUT0, then pulls from its empty fifo, while engine 1 toggles
   pin 13. From the edge where the underflow shows, the chip drives none of engine 0's
   pins (including the word after the pull), and an edge later engine 0 halts. *)
let%expect_test "a faulted engine stops and lets go of its pins" =
  let pin = Isa.first_bidir_pin in
  let rows = Queue.create () in
  let (_ : System.t) =
    System_lockstep.lockstep
      ~cycles:12
      ~react:(Queue.enqueue rows)
      ~pads:(fun _ -> 0)
      [ { config =
            { Program_config.default with
              set_base = pin
            ; side_set_count = 1
            ; side_set_base = Isa.first_output_pin
            }
        ; program =
            assemble
              {|
.side_set 1
    set pindirs, 1 side 1
    set pins, 1 side 1
    pull side 1
    set pins, 0 side 0
    halt side 0
|}
        ; preload = []
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ; { config = { Program_config.default with set_base = pin + 1 }
        ; program =
            assemble
              {|
    set pindirs, 1
loop:
    set pins, 1
    set pins, 0
    jmp loop
|}
        ; preload = []
        ; data = []
        ; assumptions = System_lockstep.Assumptions.none
        }
      ]
  in
  print_endline "cycle  pin_dir  pin_out  underflow  halted";
  Queue.iteri rows ~f:(fun cycle (system : System.t) ->
    let halted = List.map system.engines ~f:(fun m -> m.halted) in
    printf
      "%5d    %05x    %05x  %9b  %s\n"
      cycle
      (System.pin_dir system)
      (System.pin_out system)
      (List.hd_exn system.engines).fault.underflow
      (String.concat ~sep:" " (List.map halted ~f:Bool.to_string)));
  [%expect
    {|
    ("lockstep held" (cycles 12))
    cycle  pin_dir  pin_out  underflow  halted
        0    03000    00020      false  false false
        1    03000    03020      false  false false
        2    02000    00000       true  false false
        3    02000    00000       true  true false
        4    02000    00000       true  true false
        5    02000    02000       true  true false
        6    02000    00000       true  true false
        7    02000    00000       true  true false
        8    02000    00000       true  true false
        9    02000    02000       true  true false
       10    02000    00000       true  true false
       11    02000    00000       true  true false
    |}]
;;

module Two = Engines.Make (struct
    let engines = 2
  end)

module Harness = Hardcaml_test_harness.Lws_harness.Make (Two.I) (Two.O)

(* The host starts engine 0, which underflows, then starts it again. This is ungated, so
   the fault alone must hold it. *)
let%expect_test "a start does nothing while a fault is held" =
  Harness.run
    ~random_initial_state:`All
    ~create:(Two.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let cycle ?(n = 1) () =
         for _ = 1 to n do
           Hardcaml_lws.Lws.cycle h
         done
       in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host = List.hd_exn i.hosts in
       let show what =
         let o = List.hd_exn (Before_and_after_edge.after_edge outputs).engines in
         print_s
           [%message
             what
               ~pc:(Bits.to_unsigned_int !(o.pc) : int)
               ~x:(Bits.to_unsigned_int !(o.x) : int)
               ~halted:(Bits.to_bool !(o.halted) : bool)
               ~underflow:(Bits.to_bool !(o.fault.underflow) : bool)]
       in
       pulse i.clocking.clear;
       Engine.Config.iter2
         host.config
         (Engine.Config.of_program_config Program_config.default)
         ~f:( := );
       host.program_write.valid := Bits.vdd;
       List.iteri
         (assemble {|
    set x, 1
    pull
    set x, 2
    set x, 3
|})
         ~f:(fun addr word ->
           Bits.(host.program_write.addr <--. addr);
           Bits.(host.program_write.data <--. word);
           cycle ());
       host.program_write.valid := Bits.gnd;
       pulse host.start;
       cycle ~n:8 ();
       show "faulted";
       pulse host.start;
       cycle ~n:8 ();
       show "started again");
  [%expect
    {|
    (faulted (pc 3) (x 2) (halted true) (underflow true))
    ("started again" (pc 3) (x 2) (halted true) (underflow true))
    |}]
;;

(* The checker serves one engine per turn. Engine 0's check is aborted at the last pcs by
   the host writing the certificate under it and engine 1's is accepted; then each is
   refused on a corrupted certificate and twice on an out-of-order first entry, under both
   premises then neither. A start stays refused until its engine's check accepts. *)
let%expect_test "each engine's check is its own, kept through the other's turn" =
  let case =
    List.find_exn Firmware_inventory.all ~f:(fun c -> String.equal c.name "uart_tx")
  in
  let config = Timed_program.config case.timed in
  let words = Timed_program.words case.timed in
  let certified =
    Load_check.of_table
      ~config
      ~words
      (Kernel.Table.of_analyser (Timed_program.rows case.timed))
    |> ok_exn
    |> Load_check.to_words
  in
  let corrupted = List.mapi certified ~f:(fun n w -> if n = 3 then 0xa505 else w) in
  let misordered = List.mapi certified ~f:(fun n w -> if n = 2 then 0 else w) in
  let model certificate =
    match
      Load_check.walk
        ~floor:case.floor
        ~single_capture_edge:case.single_capture_edge
        ~config
        ~words
        ~memory:(fun at -> Option.value (List.nth certificate at) ~default:0)
        ~base:0
        ()
    with
    | Ok _ -> "accepted"
    | Error { pc; reason } -> sprintf "refused at %d: %s" pc reason
  in
  print_s
    [%message
      "the model"
        ~certified:(model certified)
        ~corrupted:(model corrupted)
        ~misordered:(model misordered)];
  Harness.run
    ~create:(Two.hierarchical ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let cycle ?(n = 1) () =
         for _ = 1 to n do
           Hardcaml_lws.Lws.cycle h
         done
       in
       let o = Before_and_after_edge.after_edge outputs in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host n = List.nth_exn i.hosts n in
       let write_data words =
         let port = (host 0).data_write in
         port.valid := Bits.vdd;
         List.iteri words ~f:(fun addr word ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       (* A value no check reads with no loaded period valid: all ones, then all zeros. *)
       let loaded value = Bits.(i.check_setup.loaded.value <--. value) in
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       loaded 0xffff;
       (host 0).check := Bits.vdd;
       pulse i.clocking.clear;
       cycle ();
       (host 0).check := Bits.gnd;
       (* The walk over the empty memories takes 8182 cycles, so write near its end. *)
       cycle ~n:8_170 ();
       write_data certified;
       List.iter [ 0; 1 ] ~f:(fun n ->
         let port = (host n).program_write in
         Engine.Config.iter2
           (host n).config
           (Engine.Config.of_program_config config)
           ~f:( := );
         port.valid := Bits.vdd;
         List.iteri words ~f:(fun addr word ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd);
       pulse (host 0).start;
       pulse (host 1).check;
       let show () =
         let check = o.check in
         List.iteri check.verdicts ~f:(fun n v ->
           print_s
             [%message
               ""
                 ~engine:(n : int)
                 ~accepted:(Bits.to_bool !(v.accepted) : bool)
                 ~reject_pc:(Bits.to_unsigned_int !(v.reject_pc) : int)
                 ~reason:(Bits.to_unsigned_int !(v.reason) : int)
                 ~refused:(Bits.to_bool !(List.nth_exn check.refused n) : bool)])
       in
       let await n =
         let busy () = Bits.to_bool !((List.nth_exn o.check.verdicts n).busy) in
         let waited = ref 0 in
         while busy () do
           cycle ();
           incr waited;
           if !waited > 3 * Two.turn_cycles then raise_s [%message "no verdict" (n : int)]
         done
       in
       await 1;
       show ();
       (* engine 1 is certified and engine 0 is not, so a start of both starts neither *)
       pulse i.start_all;
       cycle ();
       print_s
         [%message
           "after start_all"
             ~halted:
               (List.map o.engines ~f:(fun e -> Bits.to_bool !(e.halted)) : bool list)];
       write_data corrupted;
       loaded 0;
       pulse (host 0).check;
       pulse (host 1).check;
       await 0;
       await 1;
       show ();
       write_data misordered;
       List.iter [ true; false ] ~f:(fun premise ->
         i.check_setup.floor := Bits.of_bool premise;
         i.check_setup.single_edge := Bits.of_bool premise;
         pulse (host 0).check;
         pulse (host 1).check;
         await 0;
         await 1;
         show ());
       write_data certified;
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       pulse (host 1).start;
       show ();
       pulse (host 1).check;
       await 1;
       show ();
       (* engine 0's last refusal leaves nothing behind once it is certified *)
       pulse (host 0).check;
       await 0;
       show () [@nontail]);
  [%expect
    {|
    ("the model" (certified accepted) (corrupted "refused at 1: next phase")
     (misordered "refused at 0: a table entry out of order"))
    ((engine 0) (accepted false) (reject_pc 510) (reason 29) (refused true))
    ((engine 1) (accepted true) (reject_pc 0) (reason 0) (refused false))
    ("after start_all" (halted (true true)))
    ((engine 0) (accepted false) (reject_pc 1) (reason 3) (refused false))
    ((engine 1) (accepted false) (reject_pc 1) (reason 3) (refused false))
    ((engine 0) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 1) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 0) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 1) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 0) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 1) (accepted false) (reject_pc 0) (reason 30) (refused true))
    ((engine 0) (accepted false) (reject_pc 0) (reason 30) (refused false))
    ((engine 1) (accepted true) (reject_pc 0) (reason 0) (refused false))
    ((engine 0) (accepted true) (reject_pc 0) (reason 0) (refused false))
    ((engine 1) (accepted true) (reject_pc 0) (reason 0) (refused false))
    |}]
;;

(* A host writes data word 500, outside engine 0's certificate, while engine 0's walk
   runs. Engine 1's host write is dropped and the walk runs on and accepts. Engine 0's own
   host write takes the walk's data turn and ends it. *)
let%expect_test "another engine's host's data write leaves a walk running" =
  let case =
    List.find_exn Firmware_inventory.all ~f:(fun c -> String.equal c.name "uart_tx")
  in
  let config = Timed_program.config case.timed in
  let words = Timed_program.words case.timed in
  let certificate =
    Load_check.of_table
      ~config
      ~words
      (Kernel.Table.of_analyser (Timed_program.rows case.timed))
    |> ok_exn
    |> Load_check.to_words
  in
  Harness.run
    ~create:(Two.hierarchical ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let now = ref 0 in
       let cycle ?(n = 1) () =
         for _ = 1 to n do
           Hardcaml_lws.Lws.cycle h;
           incr now
         done
       in
       let o = Before_and_after_edge.after_edge outputs in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host n = List.nth_exn i.hosts n in
       let write (port : _ Engine.Program_write.t) words =
         port.valid := Bits.vdd;
         List.iter words ~f:(fun (addr, word) ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       pulse i.clocking.clear;
       now := 0;
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       i.check_setup.loaded.valid := Bits.of_bool (Option.is_some case.period);
       Bits.(i.check_setup.loaded.value <--. Option.value case.period ~default:0);
       write (host 0).data_write (List.mapi certificate ~f:Tuple2.create);
       Engine.Config.iter2
         (host 0).config
         (Engine.Config.of_program_config config)
         ~f:( := );
       write (host 0).program_write (List.mapi words ~f:Tuple2.create);
       let verdict = List.hd_exn o.check.verdicts in
       (* Host [n] writes 3,000 cycles into engine 0's walk, which begins at engine 0's
          next turn. *)
       let check_beside n =
         pulse (host 0).check;
         let turns = 2 * Two.turn_cycles in
         cycle ~n:((((!now / turns) + 1) * turns) + 3_000 - !now) ();
         write (host n).data_write [ 500, 0x1234 ];
         while Bits.to_bool !(verdict.busy) do
           cycle ();
           if !now > 10 * turns then raise_s [%message "no verdict"]
         done;
         print_s
           [%message
             ""
               ~host:(n : int)
               ~accepted:(Bits.to_bool !(verdict.accepted) : bool)
               ~reason:(Bits.to_unsigned_int !(verdict.reason) : int)
               ~certified:(Bits.to_bool !(List.hd_exn o.check.certified) : bool)]
       in
       check_beside 1;
       check_beside 0 [@nontail]);
  [%expect
    {|
    ((host 1) (accepted true) (reason 0) (certified true))
    ((host 0) (accepted false) (reason 29) (certified false))
    |}]
;;

(* Engine 0's certificate goes at a write of its program, its configuration or its line,
   each alone, and each ends a walk it lands under. A walk begins with its engine's turn,
   so every accepting verdict lands the same count into one. *)
let%expect_test "a write of what a walk reads ends it and takes the certificate" =
  let case =
    List.find_exn Firmware_inventory.all ~f:(fun c -> String.equal c.name "uart_tx")
  in
  let config = Timed_program.config case.timed in
  let words = Timed_program.words case.timed in
  let certificate =
    Load_check.of_table
      ~config
      ~words
      (Kernel.Table.of_analyser (Timed_program.rows case.timed))
    |> ok_exn
    |> Load_check.to_words
  in
  Harness.run
    ~create:(Two.hierarchical ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let now = ref 0 in
       let cycle ?(n = 1) () =
         for _ = 1 to n do
           Hardcaml_lws.Lws.cycle h;
           incr now
         done
       in
       let o = Before_and_after_edge.after_edge outputs in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host = List.hd_exn i.hosts in
       let write (port : _ Engine.Program_write.t) words =
         port.valid := Bits.vdd;
         List.iter words ~f:(fun (addr, word) ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       pulse i.clocking.clear;
       now := 0;
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       i.check_setup.loaded.valid := Bits.of_bool (Option.is_some case.period);
       Bits.(i.check_setup.loaded.value <--. Option.value case.period ~default:0);
       write host.data_write (List.mapi certificate ~f:Tuple2.create);
       Engine.Config.iter2 host.config (Engine.Config.of_program_config config) ~f:( := );
       write host.program_write (List.mapi words ~f:Tuple2.create);
       let verdict = List.hd_exn o.check.verdicts in
       let certified () = Bits.to_bool !(List.hd_exn o.check.certified) in
       let turns = 2 * Two.turn_cycles in
       let await () =
         let asked = !now in
         while Bits.to_bool !(verdict.busy) do
           cycle ();
           if !now > asked + (2 * turns) then raise_s [%message "no verdict"]
         done;
         cycle ()
       in
       let touch = function
         | `Program -> write host.program_write [ 0, List.hd_exn words ]
         | `Configuration -> pulse host.config_written
         | `Line -> pulse host.line_write.valid
       in
       List.iter [ `Program; `Configuration; `Line ] ~f:(fun written ->
         pulse host.check;
         await ();
         let landed = !now % turns in
         let before = certified () in
         touch written;
         cycle ();
         let after = certified () in
         (* the same write 3,000 cycles into the next walk *)
         pulse host.check;
         cycle ~n:((((!now / turns) + 1) * turns) + 3_000 - !now) ();
         touch written;
         await ();
         print_s
           [%message
             ""
               (written : [ `Program | `Configuration | `Line ])
               (landed : int)
               ~certified:((before, after) : bool * bool)
               ~under_a_walk:
                 (( Bits.to_bool !(verdict.accepted)
                  , Bits.to_unsigned_int !(verdict.reason)
                  , certified () )
                  : bool * int * bool)])
       [@nontail]);
  [%expect
    {|
    ((written Program) (landed 8430) (certified (true false))
     (under_a_walk (false 29 false)))
    ((written Configuration) (landed 8430) (certified (true false))
     (under_a_walk (false 29 false)))
    ((written Line) (landed 8430) (certified (true false))
     (under_a_walk (false 29 false)))
    |}]
;;

let uart_tx () =
  let case =
    List.find_exn Firmware_inventory.all ~f:(fun c -> String.equal c.name "uart_tx")
  in
  let config = Timed_program.config case.timed in
  let words = Timed_program.words case.timed in
  let certificate =
    Load_check.of_table
      ~config
      ~words
      (Kernel.Table.of_analyser (Timed_program.rows case.timed))
    |> ok_exn
    |> Load_check.to_words
  in
  case, config, words, certificate
;;

(* a word to the host every other cycle, which takes all of the engine's turns *)
let streaming = assemble {|
    out isr, 16
    push
|}

let streaming_config =
  { Program_config.default with
    autopull = true
  ; autopull_data = true
  ; pull_threshold = 16
  ; wrap_top = 1
  }
;;

module One = Engines.Make (struct
    let engines = 1
  end)

module Alone = Hardcaml_test_harness.Lws_harness.Make (One.I) (One.O)

(* Ungated, since the gate keeps a walked engine halted. Engine 0 starts 3,000 cycles into
   its walk, which ends there as aborted. *)
let%expect_test "a start ends its engine's walk" =
  let case, config, words, certificate = uart_tx () in
  Alone.run
    ~create:(One.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let cycle ?(n = 1) () =
         for _ = 1 to n do
           Hardcaml_lws.Lws.cycle h
         done
       in
       let o = Before_and_after_edge.after_edge outputs in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host = List.hd_exn i.hosts in
       let write (port : _ Engine.Program_write.t) words =
         port.valid := Bits.vdd;
         List.iteri words ~f:(fun addr word ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       pulse i.clocking.clear;
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       i.check_setup.loaded.valid := Bits.of_bool (Option.is_some case.period);
       Bits.(i.check_setup.loaded.value <--. Option.value case.period ~default:0);
       write host.data_write certificate;
       Engine.Config.iter2 host.config (Engine.Config.of_program_config config) ~f:( := );
       write host.program_write words;
       let verdict = List.hd_exn o.check.verdicts in
       pulse host.check;
       cycle ~n:3_000 ();
       let walking = Bits.to_bool !(verdict.busy) in
       pulse host.start;
       let waited = ref 0 in
       while Bits.to_bool !(verdict.busy) do
         cycle ();
         incr waited;
         if !waited > 20_000 then raise_s [%message "no verdict"]
       done;
       print_s
         [%message
           ""
             (walking : bool)
             ~waited:(!waited : int)
             ~halted:(Bits.to_bool !((List.hd_exn o.engines).halted) : bool)
             ~accepted:(Bits.to_bool !(verdict.accepted) : bool)
             ~reject_pc:(Bits.to_unsigned_int !(verdict.reject_pc) : int)
             ~reason:(Bits.to_unsigned_int !(verdict.reason) : int)]);
  [%expect
    {|
    ((walking true) (waited 1) (halted false) (accepted false) (reject_pc 172)
     (reason 29))
    |}]
;;

(* Engine 1 streams the data memory to its host while engine 0's walk reads its
   certificate in engine 0's turns. Each word engine 1 hands over is the one at its
   pointer. *)
let%expect_test "a walk's reads leave a running engine's data alone" =
  let case, config, words, certificate = uart_tx () in
  let memory =
    Array.init (1 lsl Isa.data_addr_bits) ~f:(fun addr ->
      match List.nth certificate addr with
      | Some word -> word
      | None -> ((addr * 0x9e37) + 0x55) land 0xffff)
  in
  Harness.run
    ~create:(Two.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let o = Before_and_after_edge.after_edge outputs in
       let one = List.nth_exn o.engines 1 in
       let handed = ref [] in
       (* the host takes every word engine 1 pushes *)
       let cycle () =
         let pop = Bits.to_unsigned_int !(one.rx_level) > 0 in
         if pop then handed := Bits.to_unsigned_int !(one.rx_head) :: !handed;
         (List.nth_exn i.hosts 1).rx_pop := Bits.of_bool pop;
         Hardcaml_lws.Lws.cycle h
       in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host n = List.nth_exn i.hosts n in
       let write (port : _ Engine.Program_write.t) words =
         port.valid := Bits.vdd;
         List.iteri words ~f:(fun addr word ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       pulse i.clocking.clear;
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       i.check_setup.loaded.valid := Bits.of_bool (Option.is_some case.period);
       Bits.(i.check_setup.loaded.value <--. Option.value case.period ~default:0);
       write (host 0).data_write (Array.to_list memory);
       List.iter
         [ 0, config, words; 1, streaming_config, streaming ]
         ~f:(fun (n, config, words) ->
           Engine.Config.iter2
             (host n).config
             (Engine.Config.of_program_config config)
             ~f:( := );
           write (host n).program_write words);
       (* the memories keep their words through the clear, which starts engine 0's turn *)
       pulse i.clocking.clear;
       (host 1).start := Bits.vdd;
       (host 0).check := Bits.vdd;
       cycle ();
       (host 1).start := Bits.gnd;
       (host 0).check := Bits.gnd;
       let verdict = List.hd_exn o.check.verdicts in
       let waited = ref 0 in
       while Bits.to_bool !(verdict.busy) do
         cycle ();
         incr waited;
         if !waited > Two.turn_cycles then raise_s [%message "no verdict"]
       done;
       let handed = List.rev !handed in
       let expected = List.mapi handed ~f:(fun n _ -> memory.(n % Array.length memory)) in
       print_s
         [%message
           ""
             ~accepted:(Bits.to_bool !(verdict.accepted) : bool)
             ~handed:(List.length handed : int)
             ~each_from_its_pointer:([%equal: int list] handed expected : bool)]);
  [%expect {| ((accepted true) (handed 4213) (each_from_its_pointer true)) |}]
;;

(* Engine 1 sits halted beside engine 0's walk, and its program memory keeps reading its
   own fetch address. *)
let%expect_test "a walk reads only its own engine's program memory" =
  let case, config, words, certificate = uart_tx () in
  Harness.run
    ~create:(Two.hierarchical ~gated:false ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let cycle () = Hardcaml_lws.Lws.cycle h in
       let o = Before_and_after_edge.after_edge outputs in
       let pulse field =
         field := Bits.vdd;
         cycle ();
         field := Bits.gnd
       in
       let host n = List.nth_exn i.hosts n in
       let write (port : _ Engine.Program_write.t) words =
         port.valid := Bits.vdd;
         List.iteri words ~f:(fun addr word ->
           Bits.(port.addr <--. addr);
           Bits.(port.data <--. word);
           cycle ());
         port.valid := Bits.gnd
       in
       pulse i.clocking.clear;
       Bits.(i.check_setup.base <--. 0);
       i.check_setup.floor := Bits.of_bool case.floor;
       i.check_setup.single_edge := Bits.of_bool case.single_capture_edge;
       i.check_setup.loaded.valid := Bits.of_bool (Option.is_some case.period);
       Bits.(i.check_setup.loaded.value <--. Option.value case.period ~default:0);
       write (host 0).data_write certificate;
       Engine.Config.iter2
         (host 0).config
         (Engine.Config.of_program_config config)
         ~f:( := );
       write (host 0).program_write words;
       write (host 1).program_write (List.mapi words ~f:(fun pc _ -> 0x100 + pc));
       pulse i.clocking.clear;
       pulse (host 0).check;
       let verdict = List.hd_exn o.check.verdicts in
       let seen = Hash_set.create (module Int) in
       let waited = ref 0 in
       while Bits.to_bool !(verdict.busy) do
         Hash_set.add
           seen
           (Bits.to_unsigned_int !((List.nth_exn o.engines 1).program_word));
         cycle ();
         incr waited;
         if !waited > Two.turn_cycles then raise_s [%message "no verdict"]
       done;
       print_s
         [%message
           ""
             ~accepted:(Bits.to_bool !(verdict.accepted) : bool)
             ~engine_1_words:(List.sort (Hash_set.to_list seen) ~compare : int list)]);
  [%expect {| ((accepted true) (engine_1_words (256))) |}]
;;
