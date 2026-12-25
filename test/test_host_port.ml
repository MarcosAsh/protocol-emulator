open! Core
open! Hardcaml
open Hardcaml_lws
open! Hardcaml_waveterm
open Protocol_emulator
module Reg = Host_port.Reg

let ( <--. ) = Bits.( <--. )

module Bench (Config : Host_port.Config) = struct
  module Dut = Host_port.Make (Config)
  module Harness = Hardcaml_test_harness.Lws_harness.Make (Dut.I) (Dut.O)

  let run ~half f =
    Harness.run
      ~random_initial_state:`All
      ~create:Dut.hierarchical
      (fun (h @ local) ~inputs ~outputs ->
         let cycle ?n () = Lws.step ?n h in
         let o = Before_and_after_edge.after_edge outputs in
         let events = ref [] in
         let watch n =
           for _ = 1 to n do
             cycle ();
             let int r = Bits.to_unsigned_int !r in
             List.iteri o.engines ~f:(fun engine (o : _ Engine.Host.t) ->
               let note e =
                 events
                 := (if Config.engines = 1 then e else [%string "%{engine#Int}: %{e}"])
                    :: !events
               in
               if Bits.to_bool !(o.start) then note "start";
               if Bits.to_bool !(o.clear_irq) then note "clear_irq";
               if Bits.to_bool !(o.stop) then note "stop";
               if Bits.to_bool !(o.flush) then note "flush";
               if Bits.to_bool !(o.check) then note "check";
               if Bits.to_bool !(o.config_written) then note "config_written";
               if Bits.to_bool !(o.program_write.valid)
               then
                 note
                   [%string
                     "program[%{int o.program_write.addr#Int}] <- %{int \
                      o.program_write.data#Int}"];
               if Bits.to_bool !(o.data_write.valid)
               then
                 note
                   [%string
                     "data[%{int o.data_write.addr#Int}] <- %{int o.data_write.data#Int}"];
               if Bits.to_bool !(o.tx.valid)
               then note [%string "tx <- %{int o.tx.value#Int}"];
               if Bits.to_bool !(o.rx_pop) then note "rx_pop";
               if Bits.to_bool !(o.line_write.valid)
               then
                 note
                   [%string
                     "line[%{int o.line_write.addr#Int}] <- %{int o.line_write.data#Int}"]);
             if Bits.to_bool !(o.start_all) then events := "start_all" :: !events
           done
         in
         inputs.clocking.clear := Bits.vdd;
         cycle ();
         inputs.clocking.clear := Bits.gnd;
         let master =
           Spi_master.create
             ~sck:inputs.sck
             ~mosi:inputs.mosi
             ~cs_n:inputs.cs_n
             ~miso:o.miso
             ~half
         in
         cycle ~n:2 ();
         f master ~watch inputs o;
         let events = List.rev !events in
         print_s [%message (events : string list)])
  ;;
end

module One = Bench (struct
    let engines = 1
  end)

module Two = Bench (struct
    let engines = 2
  end)

module Three = Bench (struct
    let engines = 3
  end)

let run = One.run

let%expect_test "program load, control and fifo strobes" =
  run ~half:4 (fun m ~watch _ _ ->
    Spi_master.write m ~watch Reg.program_addr [ 3 ];
    Spi_master.write m ~watch Reg.program [ 0xa010; 0x20e0; 0x0001 ];
    let program_addr = Spi_master.read m ~watch Reg.program_addr ~count:1 in
    print_s [%message (program_addr : int list)];
    Spi_master.write m ~watch Reg.tx [ 0x55; 0xa3 ];
    Spi_master.write m ~watch Reg.control [ 1 ];
    Spi_master.write m ~watch Reg.control [ 2 ];
    Spi_master.write m ~watch Reg.control [ 4 ];
    Spi_master.write m ~watch Reg.control [ 8 ]);
  [%expect
    {|
    (program_addr (6))
    (events
     ("program[3] <- 40976" "program[4] <- 8416" "program[5] <- 1" "tx <- 85"
      "tx <- 163" start clear_irq stop flush))
    |}]
;;

let%expect_test "status and fifo reads" =
  run ~half:4 (fun m ~watch inputs _ ->
    let status = List.hd_exn inputs.status in
    status.halted := Bits.vdd;
    status.fault.missed_deadline := Bits.vdd;
    status.tx_level <--. 2;
    status.rx_level <--. 3;
    status.pc <--. 0x1ab;
    status.now <--. 0x123456;
    status.capture <--. 0xabcdef;
    status.rx_head <--. 0xbeef;
    List.iter
      [ "status", Reg.status, 1
      ; "pc", Reg.pc, 1
      ; "now_lo", Reg.now_lo, 1
      ; "now_hi", Reg.now_hi, 1
      ; "capture_lo", Reg.capture_lo, 1
      ; "capture_hi", Reg.capture_hi, 1
      ; "rx", Reg.rx, 2
      ]
      ~f:(fun (name, reg, count) ->
        let words = Spi_master.read m ~watch reg ~count in
        print_s [%message name (words : int list)]);
    ());
  [%expect
    {|
    (status (words (3217)))
    (pc (words (427)))
    (now_lo (words (13398)))
    (now_hi (words (18)))
    (capture_lo (words (52719)))
    (capture_hi (words (171)))
    (rx (words (48879 48879)))
    (events (rx_pop rx_pop))
    |}]
;;

(* the fields reach the engine, and the host reads them back as zero *)
let%expect_test "config registers are write only" =
  run ~half:4 (fun m ~watch inputs o ->
    (List.hd_exn inputs.status).halted := Bits.vdd;
    let fields = Engine.Config.to_list Engine.Config.port_names in
    List.iteri Reg.configs ~f:(fun n reg -> Spi_master.write m ~watch reg [ n + 1 ]);
    let back =
      List.map Reg.configs ~f:(fun reg ->
        List.hd_exn (Spi_master.read m ~watch reg ~count:1))
    in
    let live =
      Engine.Config.to_list
        (Engine.Config.map (List.hd_exn o.engines).config ~f:(fun r ->
           Bits.to_unsigned_int !r))
    in
    let read_back =
      List.map3_exn fields Reg.configs back ~f:(fun field (reg : Int.Hex.t) back ->
        field, reg, back)
    in
    print_s [%message (read_back : (string * Int.Hex.t * int) list) (live : int list)]);
  [%expect
    {|
    ((read_back
      ((side_set_count 0x10 0) (side_set_base 0x11 0) (side_set_pindirs 0x12 0)
       (in_base 0x13 0) (in_count 0x14 0) (out_base 0x15 0) (out_count 0x16 0)
       (set_base 0x17 0) (set_count 0x18 0) (jmp_pin 0x19 0) (capture_pin 0x1a 0)
       (capture_rising 0x1b 0) (in_shift_right 0x1c 0) (out_shift_right 0x1d 0)
       (autopush 0x1e 0) (push_threshold 0x1f 0) (autopull 0x20 0)
       (pull_threshold 0x21 0) (crc_width 0x22 0) (crc_poly 0x23 0)
       (crc_init 0x24 0) (crc_reflect 0x25 0) (stuff_threshold 0x26 0)
       (stuff_level 0x27 0) (wrap_bottom 0x28 0) (wrap_top 0x29 0)
       (period_fraction 0x2a 0) (autopull_data 0x2d 0) (manchester 0x2e 0)
       (line_code 0x2f 0) (route 0x30 0) (crc_poly_high 0x31 0)
       (crc_init_high 0x32 0) (crc_complement 0x33 0)))
     (live
      (1 2 1 4 5 6 7 8 1 10 11 0 1 0 1 16 1 18 19 20 21 0 23 0 25 26 27 0 1 0 1
       32 33 0)))
    (events
     (config_written config_written config_written config_written config_written
      config_written config_written config_written config_written config_written
      config_written config_written config_written config_written config_written
      config_written config_written config_written config_written config_written
      config_written config_written config_written config_written config_written
      config_written config_written config_written config_written config_written
      config_written config_written config_written config_written))
    |}]
;;

(* reserved registers ignore writes and read zero, and control bits 6 and up do nothing *)
let%expect_test "the reserved registers and control bits do nothing" =
  run ~half:4 (fun m ~watch inputs o ->
    Host_port.Status.iter (List.hd_exn inputs.status) ~f:(fun port ->
      port := Bits.ones (Bits.width !port));
    List.iter Reg.reserved ~f:(fun reg -> Spi_master.write m ~watch reg [ 0xffff ]);
    Spi_master.write m ~watch Reg.control [ 0xffc0 ];
    let back =
      List.map Reg.reserved ~f:(fun reg ->
        List.hd_exn (Spi_master.read m ~watch reg ~count:1))
    in
    let live =
      Engine.Config.to_list
        (Engine.Config.map (List.hd_exn o.engines).config ~f:(fun r ->
           Bits.to_unsigned_int !r))
    in
    print_s [%message (back : int list) (live : int list)]);
  [%expect
    {|
    ((back (0 0))
     (live (0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0)))
    (events ())
    |}]
;;

(* Line table words go to the selected engine and step its state, which reads back.
   Control bit 5 starts every engine at once, and status bit 14 is the assumption fault. *)
let%expect_test "the line table, the start of every engine and the assumption fault" =
  Two.run ~half:4 (fun m ~watch inputs _ ->
    (List.nth_exn inputs.status 1).fault.assumption := Bits.vdd;
    Spi_master.write m ~watch Reg.select [ 1 ];
    Spi_master.write m ~watch Reg.line_addr [ 14 ];
    Spi_master.write m ~watch Reg.line [ 0x1234; 0x5678; 0x9abc ];
    let state = Spi_master.read m ~watch Reg.line_addr ~count:1 in
    let status = Spi_master.read m ~watch Reg.status ~count:1 in
    Spi_master.write m ~watch Reg.select [ 0 ];
    Spi_master.write m ~watch Reg.control [ 0x20 ];
    print_s
      [%message
        (state : int list) ~status:(List.map status ~f:(fun s -> s lsr 14) : int list)]);
  [%expect
    {|
    ((state (17)) (status (1)))
    (events
     ("1: line[14] <- 4660" "1: line[15] <- 22136" "1: line[16] <- 39612"
      start_all))
    |}]
;;

(* The check registers: what the host sets reaches the load checker and reads back. The
   check strobes only the selected engine, and the verdict and that engine's bits read
   back. *)
let%expect_test "the load checker's registers" =
  run ~half:4 (fun m ~watch inputs o ->
    (List.hd_exn inputs.status).halted := Bits.vdd;
    (List.hd_exn inputs.status).certified := Bits.vdd;
    let verdict = List.hd_exn inputs.check in
    verdict.accepted := Bits.vdd;
    verdict.reject_pc <--. 0x123;
    verdict.reason <--. 30;
    Spi_master.write m ~watch Reg.check_base [ 0x105 ];
    Spi_master.write m ~watch Reg.check_loaded [ 434 ];
    Spi_master.write m ~watch Reg.check_flags [ 0b11 ];
    let setup =
      Load_checker.Setup.map o.check_setup ~f:(fun r -> Bits.to_unsigned_int !r)
    in
    Spi_master.write m ~watch Reg.control [ 0x10 ];
    let back reg = List.hd_exn (Spi_master.read m ~watch reg ~count:1) in
    print_s
      [%message
        (setup : int Load_checker.Setup.t)
          ~base:(back Reg.check_base : int)
          ~loaded:(back Reg.check_loaded : int)
          ~flags:(back Reg.check_flags : int)
          ~status:(back Reg.check_status : int)
          ~reject_pc:(back Reg.reject_pc : int)
          ~reason:(back Reg.reject_reason : int)]);
  [%expect
    {|
    ((setup
      ((base 261) (loaded ((valid 1) (value 434))) (floor 0) (single_edge 1)))
     (base 261) (loaded 434) (flags 3) (status 6) (reject_pc 291) (reason 30))
    (events (check))
    |}]
;;

(* the program a core runs was checked against the config it started with *)
let%expect_test "config writes wait until the core is halted" =
  run ~half:4 (fun m ~watch inputs o ->
    let status = List.hd_exn inputs.status in
    let write ~halted value =
      status.halted := Bits.of_bool halted;
      Spi_master.write m ~watch (Reg.config + 1) [ value ];
      let live = Bits.to_unsigned_int !((List.hd_exn o.engines).config.side_set_base) in
      print_s [%message (halted : bool) (value : int) (live : int)]
    in
    write ~halted:true 7;
    write ~halted:false 9;
    write ~halted:true 9 [@nontail]);
  [%expect
    {|
    ((halted true) (value 7) (live 7))
    ((halted false) (value 9) (live 7))
    ((halted true) (value 9) (live 9))
    (events (config_written config_written))
    |}]
;;

(* selecting the absent fourth engine reads nothing, not even another engine's irq *)
let%expect_test "a select past the last engine reads zeros" =
  Three.run ~half:4 (fun m ~watch inputs _ ->
    List.iter inputs.status ~f:(fun status ->
      status.halted := Bits.vdd;
      status.irq := Bits.vdd;
      status.pc <--. 0x1ff);
    Spi_master.write m ~watch Reg.select [ 3 ];
    let status = Spi_master.read m ~watch Reg.status ~count:1 in
    let pc = Spi_master.read m ~watch Reg.pc ~count:1 in
    let side_set_base = Spi_master.read m ~watch (Reg.config + 1) ~count:1 in
    print_s [%message (status : int list) (pc : int list) (side_set_base : int list)]);
  [%expect {|
    ((status (0)) (pc (0)) (side_set_base (0)))
    (events ())
    |}]
;;

(* with three engines the frame receiver's owner takes two bits at the top of control *)
let%expect_test "the frame owner names each of three engines" =
  Three.run ~half:4 (fun m ~watch _ _ ->
    let owners =
      List.map [ 1; 2; 0 ] ~f:(fun owner ->
        Spi_master.write m ~watch Reg.frame_control [ owner lsl (Frame_rx.pin_bits + 3) ];
        List.hd_exn (Spi_master.read m ~watch Reg.frame_control ~count:1))
    in
    print_s [%message (owners : Int.Hex.t list)]);
  [%expect {|
    (owners (0x100 0x200 0x0))
    (events ())
    |}]
;;

let%expect_test "select routes every register but the program address" =
  Two.run ~half:4 (fun m ~watch inputs o ->
    List.iteri inputs.status ~f:(fun n status ->
      status.halted := Bits.vdd;
      status.pc <--. 0x100 + n;
      status.rx_head <--. 0xbe00 + n);
    (List.nth_exn inputs.status 1).irq := Bits.vdd;
    let read name reg =
      let words = Spi_master.read m ~watch reg ~count:1 in
      print_s [%message name (words : int list)]
    in
    let to_engine n =
      Spi_master.write m ~watch Reg.select [ n ];
      read "select" Reg.select;
      Spi_master.write m ~watch Reg.program_addr [ 8 * (n + 1) ];
      Spi_master.write m ~watch Reg.program [ 0xa010 + n ];
      Spi_master.write m ~watch Reg.tx [ 0x55 + n ];
      Spi_master.write m ~watch Reg.control [ 0xf ];
      Spi_master.write m ~watch (Reg.config + 1) [ 12 + n ];
      read "status" Reg.status;
      read "pc" Reg.pc;
      read "rx" Reg.rx
    in
    to_engine 0;
    to_engine 1;
    let live =
      List.map o.engines ~f:(fun e -> Bits.to_unsigned_int !(e.config.side_set_base))
    in
    print_s [%message (live : int list)]);
  [%expect
    {|
    (select (words (0)))
    (status (words (32769)))
    (pc (words (256)))
    (rx (words (48640)))
    (select (words (1)))
    (status (words (3)))
    (pc (words (257)))
    (rx (words (48641)))
    (live (12 13))
    (events
     ("0: program[8] <- 40976" "0: tx <- 85" "0: start" "0: clear_irq" "0: stop"
      "0: flush" "0: config_written" "0: rx_pop" "1: program[16] <- 40977"
      "1: tx <- 86" "1: start" "1: clear_irq" "1: stop" "1: flush"
      "1: config_written" "1: rx_pop"))
    |}]
;;

(* the select keeps its low bits, so with two engines 2 selects engine 0 *)
let%expect_test "a select past the last of two engines wraps to the first" =
  Two.run ~half:4 (fun m ~watch inputs _ ->
    List.iteri inputs.status ~f:(fun n status ->
      status.halted := Bits.vdd;
      status.pc <--. 0x100 + n);
    Spi_master.write m ~watch Reg.select [ 2 ];
    let select = Spi_master.read m ~watch Reg.select ~count:1 in
    let pc = Spi_master.read m ~watch Reg.pc ~count:1 in
    Spi_master.write m ~watch Reg.tx [ 0x55 ];
    print_s [%message (select : int list) (pc : int list)]);
  [%expect {|
    ((select (0)) (pc (256)))
    (events ("0: tx <- 85"))
    |}]
;;

(* set and then clear every bit of every engine's config, the select and the data address,
   reading the third engine through the select *)
let%expect_test "every config bit goes both ways on every engine" =
  Three.run ~half:4 (fun m ~watch inputs o ->
    List.iteri inputs.status ~f:(fun n status ->
      status.halted := Bits.vdd;
      status.pc <--. 0x100 + n;
      status.rx_head <--. 0xbe00 + n);
    let widths = Engine.Config.to_list Engine.Config.port_widths in
    let sweep value =
      List.iter [ 0; 1; 2 ] ~f:(fun n ->
        Spi_master.write m ~watch Reg.select [ n ];
        List.iter Reg.configs ~f:(fun reg -> Spi_master.write m ~watch reg [ value ])
        [@nontail])
      [@nontail];
      Spi_master.write m ~watch Reg.data_addr [ value ];
      let data_addr = Spi_master.read m ~watch Reg.data_addr ~count:1 in
      let pc = Spi_master.read m ~watch Reg.pc ~count:1 in
      let rx = Spi_master.read m ~watch Reg.rx ~count:1 in
      let all_set =
        List.map o.engines ~f:(fun e ->
          List.for_all2_exn widths (Engine.Config.to_list e.config) ~f:(fun width r ->
            Bits.to_unsigned_int !r = value land ((1 lsl width) - 1)))
      in
      print_s
        [%message
          (value : Int.Hex.t)
            (all_set : bool list)
            (data_addr : int list)
            (pc : int list)
            (rx : int list)]
    in
    sweep 0xffff;
    sweep 0;
    Spi_master.write m ~watch Reg.select [ 0 ];
    let select = Spi_master.read m ~watch Reg.select ~count:1 in
    print_s [%message (select : int list)]);
  [%expect
    {|
    ((value 0xffff) (all_set (true true true)) (data_addr (511)) (pc (258))
     (rx (48642)))
    ((value 0x0) (all_set (true true true)) (data_addr (0)) (pc (258))
     (rx (48642)))
    (select (0))
    (events
     ("0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written" "2: rx_pop"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "0: config_written" "0: config_written"
      "0: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "1: config_written"
      "1: config_written" "1: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written"
      "2: config_written" "2: config_written" "2: config_written" "2: rx_pop"))
    |}]
;;

(* set and then clear each bit of the checker, line table, frame and stamp registers,
   checking they read back what was written *)
let%expect_test "every host register bit goes both ways" =
  let regs =
    Reg.
      [ check_base
      ; check_loaded
      ; check_flags
      ; line_addr
      ; frame_control
      ; frame_base
      ; stamp_mask
      ; stamp_control
      ]
  in
  Two.run ~half:4 (fun m ~watch _ _ ->
    let sweep value =
      List.iter regs ~f:(fun reg -> Spi_master.write m ~watch reg [ value ]);
      let back =
        List.map regs ~f:(fun reg -> List.hd_exn (Spi_master.read m ~watch reg ~count:1))
      in
      print_s [%message (value : Int.Hex.t) (back : Int.Hex.t list)]
    in
    sweep 0xffff;
    sweep 0;
    (* then the read-only registers: we ask for every one the port answers *)
    let read_only =
      List.map
        Reg.
          [ program_addr
          ; data_addr
          ; check_status
          ; reject_pc
          ; reject_reason
          ; frame_status
          ; stamp_time_lo
          ; stamp_time_hi
          ; stamp_pins_lo
          ; stamp_pins_hi
          ; select
          ]
        ~f:(fun reg -> List.hd_exn (Spi_master.read m ~watch reg ~count:1))
    in
    print_s [%message (read_only : Int.Hex.t list)]);
  [%expect
    {|
    ((value 0xffff) (back (0x1ff 0xffff 0x7 0x1f 0x1fe 0x1ff 0xffff 0x1f)))
    ((value 0x0) (back (0x0 0x0 0x0 0x0 0x0 0x0 0x0 0x0)))
    (read_only (0x0 0x0 0x0 0x0 0x0 0x0 0x0 0x0 0x0 0x0 0x0))
    (events ())
    |}]
;;

let%expect_test "waveform of a control write" =
  let display_rules =
    [ Display_rule.port_name_is "host_port$sm" ~wave_format:(Index Host_port.State.names)
    ]
    @ List.map [ "cmd"; "write" ] ~f:(fun name ->
      Display_rule.port_name_is ("host_port$" ^ name) ~wave_format:(Bit_or Unsigned_int))
    @ [ Display_rule.port_name_is "engines$start_0" ~wave_format:Bit ]
  in
  One.Harness.run
    ~create:One.Dut.hierarchical
    ~trace:`All_named
    ~print_waves_after_test:(fun waves ->
      Waveform.print
        ~display_rules
        ~signals_width:20
        ~display_width:90
        ~wave_width:(-1)
        waves)
    (fun (h @ local) ~inputs ~outputs ->
      let cycle ?n () = Lws.step ?n h in
      let o = Before_and_after_edge.after_edge outputs in
      let watch n = cycle ~n () in
      inputs.clocking.clear := Bits.vdd;
      cycle ();
      inputs.clocking.clear := Bits.gnd;
      let master =
        Spi_master.create
          ~sck:inputs.sck
          ~mosi:inputs.mosi
          ~cs_n:inputs.cs_n
          ~miso:o.miso
          ~half:1
      in
      cycle ~n:2 ();
      Spi_master.write master ~watch Reg.control [ 1 ];
      watch 4;
      ());
  [%expect
    {|
    ┌Signals───────────┐┌Waves───────────────────────────────────────────────────────────────┐
    │                  ││───────────────────────┬───────────────┬───────────────┬─────       │
    │host_port$sm      ││ C                     │H              │L              │H           │
    │                  ││───────────────────────┴───────────────┴───────────────┴─────       │
    │                  ││───────────────────────┬─────────────────────────────────────       │
    │host_port$cmd     ││ 0                     │128                                         │
    │                  ││───────────────────────┴─────────────────────────────────────       │
    │host_port$write   ││                                                      ┌┐            │
    │                  ││──────────────────────────────────────────────────────┘└─────       │
    │engines$start_0   ││                                                      ┌┐            │
    │                  ││──────────────────────────────────────────────────────┘└─────       │
    └──────────────────┘└────────────────────────────────────────────────────────────────────┘
    |}]
;;

(* the four stamp registers read the head and only the last pops it, and a write to the
   mask or the control empties the queue *)
let%expect_test "stamps pop on the last read and flush on a write" =
  Two.run ~half:4 (fun m ~watch i o ->
    let strobes = ref [] in
    let watch n =
      for _ = 1 to n do
        watch 1;
        if Bits.to_bool !(o.stamps.flush) then strobes := "flush" :: !strobes;
        if Bits.to_bool !(o.stamps.pop) then strobes := "pop" :: !strobes
      done
    in
    let strobed () =
      let seen = List.rev !strobes in
      strobes := [];
      seen
    in
    i.stamps.head.time := Bits.ones Isa.timer_bits;
    i.stamps.head.pins := Bits.ones Isa.num_pins;
    List.iter
      Reg.
        [ "time_lo", stamp_time_lo
        ; "time_hi", stamp_time_hi
        ; "pins_lo", stamp_pins_lo
        ; "pins_hi", stamp_pins_hi
        ]
      ~f:(fun (reg, addr) ->
        let read = List.hd_exn (Spi_master.read m ~watch addr ~count:1) in
        print_s [%message reg (read : Int.Hex.t) ~strobes:(strobed () : string list)]);
    List.iter
      Reg.[ "mask", stamp_mask; "control", stamp_control; "frame_base", frame_base ]
      ~f:(fun (reg, addr) ->
        Spi_master.write m ~watch addr [ 0 ];
        print_s [%message reg ~strobes:(strobed () : string list)]);
    (* a queue of pads 16 to 19, whose head moves on the clock edge after a pop shows *)
    let entry = ref 1 in
    let popped = ref false in
    let queue n =
      for _ = 1 to n do
        i.stamps.head.pins := Bits.of_unsigned_int ~width:Isa.num_pins (!entry lsl 16);
        watch 1;
        if !popped then Int.incr entry;
        popped := Bits.to_bool !(o.stamps.pop)
      done
    in
    let pins = Spi_master.read m ~watch:queue Reg.stamp_pins_hi ~count:3 in
    print_s
      [%message "one frame" (pins : Int.Hex.t list) ~strobes:(strobed () : string list)]);
  [%expect
    {|
    (time_lo (read 0xffff) (strobes ()))
    (time_hi (read 0xff) (strobes ()))
    (pins_lo (read 0xffff) (strobes ()))
    (pins_hi (read 0xf) (strobes (pop)))
    (mask (strobes (flush)))
    (control (strobes (flush)))
    (frame_base (strobes ()))
    ("one frame" (pins (0x1 0x2 0x3)) (strobes (pop pop pop)))
    (events ())
    |}]
;;
