open! Core
open Protocol_emulator

let data = List.init 12 ~f:(fun n -> 0x1000 * (n + 1) lor n)

(* Sixteen pins from IO0, so a whole word shows at once. *)
let config =
  { Program_config.default with
    out_base = Isa.first_bidir_pin
  ; out_count = Isa.data_bits
  ; autopull = true
  ; autopull_data = true
  }
;;

(* Runs [source] with [data] in lockstep and prints every word on the sixteen pins. *)
let stream ?(preload = []) ?restarts ?host ~cycles source =
  let shown = ref [] in
  let react (m : Machine.t) =
    let word = (m.pin_out lsr Isa.first_bidir_pin) land 0xffff in
    match !shown with
    | last :: _ when last = word -> ()
    | _ -> shown := word :: !shown
  in
  let program = Asm.assemble source |> ok_exn in
  let m =
    Lockstep.lockstep
      ~cycles
      ?restarts
      ?host
      ~preload
      ~data
      ~config:(Asm.Program.configure program config)
      ~program:(Asm.Program.words program |> ok_exn)
      ~inputs:(fun _ -> 0)
      ~react
      ()
  in
  print_s
    [%message
      "" ~shown:(List.rev !shown : Int.Hex.t list) ~underflow:(m.fault.underflow : bool)];
  (match Analyser.check ~config program with
   | Ok verdict -> print_endline (Analyser.Verdict.to_string verdict)
   | Error error -> print_endline (Error.to_string_hum error));
  (* and every pull the model refuses is one the analyser warned of *)
  let { Soundness.issues; violations; _ } =
    Soundness.check
      ~preload
      ~config:(Asm.Program.configure program config)
      (List.init 4 ~f:(fun n -> Soundness.Stimulus.random ~seed:(n + 1) ~cycles))
      (Asm.Program.words program |> ok_exn)
  in
  print_s [%message (issues : int) (violations : (int * int * int * int) list)]
;;

let%expect_test "a start puts the pointer back at word 0" =
  stream
    ~cycles:40
    ~restarts:[ 24 ]
    ~host:(fun n -> { Lockstep.Host.idle with stop = n = 12 })
    {|
.wrap_target
    out pins, 16 [1]
.wrap
|};
  [%expect
    {|
    ("lockstep held" (cycles 40))
    ((shown
      (0x1000 0x2001 0x3002 0x4003 0x5004 0x6005 0x7006 0x1000 0x2001 0x3002
       0x4003 0x5004 0x6005 0x7006 0x8007))
     (underflow false))
    1 words, 0 deadline waits
    ((issues 80) (violations ()))
    |}]
;;

(* An autopull every other cycle, the fastest the shared memory is ever read. *)
let%expect_test "every other cycle takes the next word from where seek pointed" =
  stream
    ~cycles:22
    {|
    set x, 3
    seek [1]
.wrap_target
    out pins, 16 [1]
.wrap
|};
  [%expect
    {|
    ("lockstep held" (cycles 22))
    ((shown
      (0x0 0x4003 0x5004 0x6005 0x7006 0x8007 0x9008 0xa009 0xb00a 0xc00b 0x0))
     (underflow false))
    3 words, 0 deadline waits
    ((issues 48) (violations ()))
    |}]
;;

(* A pull the cycle after the pointer moved is refused, since the word may not have
   arrived; the next one takes it. *)
let%expect_test "a data pull the cycle after a seek or a pull is refused" =
  stream ~cycles:12 {|
    set x, 3
    seek
.wrap_target
    out pins, 16
.wrap
|};
  [%expect
    {|
    ("lockstep held" (cycles 12))
    ((shown (0x0 0x4003 0x0 0x5004 0x0 0x6005 0x0 0x7006 0x0 0x8007))
     (underflow true))
    1 data pull may come within 1 cycle of the pointer moving
      2  out pins, 16                 phase ?..?  edge ?..?  jitter ?  gap 1 from 2, ?..? from 1  MAY UNDERRUN
    ((issues 12) (violations ()))
    |}]
;;

(* The host's word gives the count; the data comes through autopull. *)
let%expect_test "a pull reads the host while autopull reads the data" =
  stream
    ~preload:[ 3 ]
    ~cycles:40
    {|
    wait tx
    pull
    mov y, osr
    out null, 16
loop:
    out pins, 16
    jmp y--, loop
    halt
|};
  [%expect
    {|
    ("lockstep held" (cycles 40))
    ((shown (0x0 0x1000 0x2001 0x3002 0x4003)) (underflow false))
    7 words, 0 deadline waits
    ((issues 52) (violations ()))
    |}]
;;

let%expect_test "a data memory serves one or two engines" =
  List.iter [ 0; 3 ] ~f:(fun engines ->
    let made =
      Or_error.try_with (fun () ->
        let module _ =
          Data_memory.Make (struct
            let engines = engines
          end)
        in
        ())
    in
    print_s [%message (made : unit Or_error.t)]);
  [%expect
    {|
    (made (Error ("BUG: one data memory serves one or two engines" (engines 0))))
    (made (Error ("BUG: one data memory serves one or two engines" (engines 3))))
    |}]
;;

module Two = Data_memory.Make (struct
    let engines = 2
  end)

module Harness = Hardcaml_test_harness.Lws_harness.Make (Two.I) (Two.O)

let%expect_test "a write lands only while both engines are halted" =
  Harness.run
    ~random_initial_state:`All
    ~create:(Two.hierarchical ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let words = (Before_and_after_edge.after_edge outputs).words in
       let write = List.hd_exn i.writes in
       let halt halted =
         List.iter2_exn i.halted halted ~f:(fun r b -> r := Bits.of_bool b)
       in
       i.clocking.clear := Bits.vdd;
       Hardcaml_lws.Lws.cycle h;
       i.clocking.clear := Bits.gnd;
       List.iter
         [ [ true; true ], 0, 0x1111
         ; [ true; true ], 1, 0x2222
         ; [ true; false ], 0, 0xdead
         ; [ false; true ], 1, 0xbeef
         ]
         ~f:(fun (halted, addr, data) ->
           halt halted;
           write.valid := Bits.vdd;
           Bits.(write.addr <--. addr);
           Bits.(write.data <--. data);
           Hardcaml_lws.Lws.cycle h);
       write.valid := Bits.gnd;
       halt [ true; true ];
       List.iteri i.reads ~f:(fun n r -> Bits.(r <--. n));
       List.iter (List.range 0 4) ~f:(fun _ -> Hardcaml_lws.Lws.cycle h);
       print_s [%message "" ~words:(List.map words ~f:( ! ) : Bits.Hex.t list)]);
  [%expect {| (words (16'h1111 16'h2222)) |}]
;;

(* A received frame's word lands where both pointers are parked, in either engine's turn. *)
let%expect_test "a write to the word an engine keeps shows the cycle after" =
  List.iter [ 0; 1 ] ~f:(fun turn ->
    Harness.run
      ~random_initial_state:`All
      ~create:(Two.hierarchical ~memory:Flops)
      (fun (h @ local) ~inputs:i ~outputs ->
         let open Hardcaml in
         let words = (Before_and_after_edge.after_edge outputs).words in
         let write = List.hd_exn i.writes in
         i.clocking.clear := Bits.vdd;
         Hardcaml_lws.Lws.cycle h;
         i.clocking.clear := Bits.gnd;
         List.iter i.halted ~f:(fun r -> r := Bits.vdd);
         write.valid := Bits.vdd;
         Bits.(write.addr <--. 5);
         Bits.(write.data <--. 0x1111);
         Hardcaml_lws.Lws.cycle h;
         write.valid := Bits.gnd;
         List.iter i.halted ~f:(fun r -> r := Bits.gnd);
         List.iter i.reads ~f:(fun r -> Bits.(r <--. 5));
         Hardcaml_lws.Lws.cycle ~n:(4 + turn) h;
         i.dma.valid := Bits.vdd;
         Bits.(i.dma.addr <--. 5);
         Bits.(i.dma.data <--. 0x2222);
         let seen = ref [] in
         List.iter (List.range 0 3) ~f:(fun _ ->
           Hardcaml_lws.Lws.cycle h;
           i.dma.valid := Bits.gnd;
           seen := List.map words ~f:( ! ) :: !seen);
         print_s [%message (turn : int) ~seen:(List.rev !seen : Bits.Hex.t list list)]));
  [%expect
    {|
    ((turn 0)
     (seen ((16'h2222 16'h2222) (16'h2222 16'h2222) (16'h2222 16'h2222))))
    ((turn 1)
     (seen ((16'h2222 16'h2222) (16'h2222 16'h2222) (16'h2222 16'h2222))))
    |}]
;;

(* Random pointers, host writes while both are halted, and a receiver's writes as
   [Engines] lets them in. A pointer that has stayed four cycles shows what a plain memory
   holds there. *)
let%expect_test "settled pointers read what a plain memory holds, under random writes" =
  let words_in_play = 8 in
  let checked = ref 0 in
  let wrong = ref 0 in
  List.iter (List.range 0 20) ~f:(fun seed ->
    Harness.run
      ~random_initial_state:`All
      ~create:(Two.hierarchical ~memory:Flops)
      (fun (h @ local) ~inputs:i ~outputs ->
         let open Hardcaml in
         let outputs = Before_and_after_edge.after_edge outputs in
         let random = Random.State.make [| seed |] in
         let owner = Random.State.int random 2 in
         let memory = Array.create ~len:words_in_play 0 in
         let reads = Array.create ~len:2 0 in
         let settled = Array.create ~len:2 0 in
         let since_owner_written = ref 0 in
         let halted = ref true in
         let host = List.hd_exn i.writes in
         let step ?write () =
           host.valid := Bits.gnd;
           i.dma.valid := Bits.gnd;
           Option.iter write ~f:(fun (port, addr, data) ->
             let (port : _ Engine.Program_write.t) =
               match port with
               | `Host -> host
               | `Receiver -> i.dma
             in
             port.valid := Bits.vdd;
             Bits.(port.addr <--. addr);
             Bits.(port.data <--. data));
           List.iter i.halted ~f:(fun r -> r := Bits.of_bool !halted);
           List.iteri i.reads ~f:(fun n r -> Bits.(r <--. reads.(n)));
           Hardcaml_lws.Lws.cycle h;
           Option.iter write ~f:(fun (_, addr, data) ->
             memory.(addr) <- data;
             if addr = reads.(owner) then since_owner_written := 0);
           incr since_owner_written;
           List.iteri outputs.words ~f:(fun n word ->
             settled.(n) <- (if !halted then 0 else settled.(n) + 1);
             if settled.(n) >= 4
             then (
               incr checked;
               if Bits.to_unsigned_int !word <> memory.(reads.(n)) then incr wrong))
         in
         let any_write port =
           port, Random.State.int random words_in_play, Random.State.int random 0x10000
         in
         i.clocking.clear := Bits.vdd;
         Hardcaml_lws.Lws.cycle h;
         i.clocking.clear := Bits.gnd;
         List.iter (List.range 0 words_in_play) ~f:(fun addr ->
           step ~write:(`Host, addr, Random.State.int random 0x10000) ())
         [@nontail];
         List.iter (List.range 0 2000) ~f:(fun _ ->
           if Random.State.int random 40 = 0 then halted := not !halted;
           Array.iteri reads ~f:(fun n _ ->
             if Random.State.int random 6 = 0
             then (
               reads.(n) <- Random.State.int random words_in_play;
               settled.(n) <- 0));
           let owners_turn = Bits.to_unsigned_int !(outputs.whose_turn) = owner in
           if !halted
           then
             if Random.State.bool random
             then step ~write:(any_write `Host) ()
             else step ()
           else if owners_turn
                   && settled.(owner) >= 4
                   && !since_owner_written > 3
                   && Random.State.bool random
           then step ~write:(any_write `Receiver) ()
           else step ())
         [@nontail])
    [@nontail]);
  print_s [%message "" ~checked:(!checked : int) ~wrong:(!wrong : int)];
  [%expect {| ((checked 20827) (wrong 0)) |}]
;;

(* Each engine's word moves on its own cycle, every other one, and holds between. *)
let%expect_test "waveform of two engines reading the shared memory" =
  let open Hardcaml_waveterm in
  Harness.run
    ~create:(Two.hierarchical ~memory:Flops)
    ~trace:`All_named
    ~print_waves_after_test:(fun waves ->
      let display_rules =
        [ "halted_0"
        ; "halted_1"
        ; "writes$valid_0"
        ; "writes$addr_0"
        ; "writes$data_0"
        ; "reads_0"
        ; "reads_1"
        ; "words_0"
        ; "words_1"
        ]
        |> List.map ~f:(fun name ->
          Display_rule.port_name_is name ~wave_format:(Bit_or Hex))
      in
      Waveform.print
        ~display_rules
        ~signals_width:15
        ~display_width:80
        ~wave_width:2
        waves)
    (fun (h @ local) ~inputs:i ~outputs:_ ->
      let open Hardcaml in
      let write = List.hd_exn i.writes in
      i.clocking.clear := Bits.vdd;
      Hardcaml_lws.Lws.cycle h;
      i.clocking.clear := Bits.gnd;
      List.iter i.halted ~f:(fun r -> r := Bits.vdd);
      write.valid := Bits.vdd;
      List.iteri [ 0x1111; 0x2222; 0x3333 ] ~f:(fun addr data ->
        Bits.(write.addr <--. addr);
        Bits.(write.data <--. data);
        Hardcaml_lws.Lws.cycle h);
      write.valid := Bits.gnd;
      List.iter i.halted ~f:(fun r -> r := Bits.gnd);
      List.iteri i.reads ~f:(fun n r -> Bits.(r <--. n));
      Hardcaml_lws.Lws.cycle ~n:3 h;
      List.iteri i.reads ~f:(fun n r -> Bits.(r <--. n + 1));
      Hardcaml_lws.Lws.cycle ~n:5 h);
  [%expect
    {|
    ┌Signals──────┐┌Waves──────────────────────────────────────────────────────────┐
    │halted_0     ││      ┌─────────────────┐                                      │
    │             ││──────┘                 └──────────────────────────────────────│
    │halted_1     ││      ┌─────────────────┐                                      │
    │             ││──────┘                 └──────────────────────────────────────│
    │writes$valid_││      ┌─────────────────┐                                      │
    │             ││──────┘                 └──────────────────────────────────────│
    │             ││────────────┬─────┬────────────────────────────────────────────│
    │writes$addr_0││ 000        │001  │002                                         │
    │             ││────────────┴─────┴────────────────────────────────────────────│
    │             ││──────┬─────┬─────┬────────────────────────────────────────────│
    │writes$data_0││ 0000 │1111 │2222 │3333                                        │
    │             ││──────┴─────┴─────┴────────────────────────────────────────────│
    │             ││──────────────────────────────────────────┬────────────────────│
    │reads_0      ││ 000                                      │001                 │
    │             ││──────────────────────────────────────────┴────────────────────│
    │             ││────────────────────────┬─────────────────┬────────────────────│
    │reads_1      ││ 000                    │001              │002                 │
    │             ││────────────────────────┴─────────────────┴────────────────────│
    │             ││────────────┬───────────────────────────────────┬──────────────│
    │words_0      ││ 0000       │1111                               │2222          │
    │             ││────────────┴───────────────────────────────────┴──────────────│
    │             ││────────────┬─────────────────┬───────────────────────┬────────│
    │words_1      ││ 0000       │1111             │2222                   │3333    │
    │             ││────────────┴─────────────────┴───────────────────────┴────────│
    └─────────────┘└───────────────────────────────────────────────────────────────┘
    |}]
;;

(* [keeps] waits for the engine's own turn after a start, holds through a write elsewhere
   and drops for one refetch after a write to the kept word. *)
let%expect_test "an engine keeps its word from its own turn until a write to it" =
  Harness.run
    ~random_initial_state:`All
    ~create:(Two.hierarchical ~memory:Flops)
    (fun (h @ local) ~inputs:i ~outputs ->
       let open Hardcaml in
       let keeps = (Before_and_after_edge.after_edge outputs).keeps in
       let halt halted =
         List.iter2_exn i.halted halted ~f:(fun r b -> r := Bits.of_bool b)
       in
       let show what ~cycles =
         let seen =
           List.map (List.range 0 cycles) ~f:(fun _ ->
             Hardcaml_lws.Lws.cycle h;
             i.dma.valid := Bits.gnd;
             String.concat (List.map keeps ~f:(fun k -> Bits.to_string !k)))
         in
         print_s [%message what (seen : string list)]
       in
       let land_at addr =
         i.dma.valid := Bits.vdd;
         Bits.(i.dma.addr <--. addr)
       in
       i.clocking.clear := Bits.vdd;
       Hardcaml_lws.Lws.cycle h;
       i.clocking.clear := Bits.gnd;
       halt [ true; true ];
       List.iteri i.reads ~f:(fun n r -> Bits.(r <--. 5 + n));
       show "halted" ~cycles:4;
       halt [ false; false ];
       show "started" ~cycles:4;
       land_at 9;
       show "a write elsewhere" ~cycles:3;
       land_at 5;
       show "a write to the first's word" ~cycles:4;
       halt [ false; true ];
       show "the second halts" ~cycles:2;
       halt [ false; false ];
       show "and starts again" ~cycles:3;
       ());
  [%expect
    {|
    (halted (seen (00 00 00 00)))
    (started (seen (10 11 11 11)))
    ("a write elsewhere" (seen (11 11 11)))
    ("a write to the first's word" (seen (01 11 11 11)))
    ("the second halts" (seen (10 10)))
    ("and starts again" (seen (11 11 11)))
    |}]
;;
