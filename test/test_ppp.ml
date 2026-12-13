open! Core
open Protocol_emulator

(* RFC 1662 section 5 and appendix C. One bit-synchronous frame, NRZ on OUT0. The host
   supplies the byte count less one and the unstuffed bytes without the FCS. *)
let config = { Program_config.default with crc_poly = 0x8408; stuff_threshold = 5 }

let firmware =
  [%firmware
    {|
    set pins, 1
    set p, 24
    pull
    mov y, osr
    mov t, now
    add t, p
    wait t+
    set pins, 0
    wait t+
    set pins, 1
    set x, 4
open_flag:
    wait t+
    jmp x--, open_flag
    wait t+
    set pins, 0
    crc_init
    stuff_reset
byte:
    pull
    set x, 7
bit:
    wait t+
    out pins, 1
    jmp stuff, zero
next:
    jmp x--, bit
    jmp y--, byte
    crc_send
    set x, 15
fcs:
    wait t+
    out pins, 1
    jmp stuff, fcs_zero
more:
    jmp x--, fcs
    wait t+
    set pins, 0
    wait t+
    set pins, 1
    set x, 4
close_flag:
    wait t+
    jmp x--, close_flag
    wait t+
    set pins, 0
    wait t+
    set pins, 1
    halt
zero:
    wait t+
    set pins, 0
    stuff_reset
    jmp next
fcs_zero:
    wait t+
    set pins, 0
    stuff_reset
    jmp more
|}
      ~config]
;;

let bits byte = List.init 8 ~f:(fun i -> (byte lsr i) land 1)

let wire bytes =
  let flag = bits 0x7e in
  let body =
    List.concat_map bytes ~f:bits
    |> List.folding_map ~init:0 ~f:(fun ones bit ->
      match bit, ones with
      | 0, _ -> 0, [ 0 ]
      | _, 4 -> 0, [ 1; 0 ]
      | _ -> ones + 1, [ 1 ])
    |> List.concat
  in
  flag @ body @ flag
;;

(* LCP Terminate-Request. One ID looks like a flag. The other ends the FCS in five ones,
   so the wire needs two zeros before the six ones of the closing flag. *)
let check ~id ~fcs =
  let frame = [ 0xff; 0x03; 0xc0; 0x21; 0x05; id; 0x00; 0x04 ] in
  let expected = wire (frame @ [ fcs land 255; fcs lsr 8 ]) in
  let samples = Queue.create () in
  let machine =
    Lockstep.lockstep
      ~config
      ~program:(Timed_program.words firmware)
      ~preload:((List.length frame - 1) :: frame)
      ~inputs:(Fn.const 0)
      ~cycles:((List.length expected + 3) * 24)
      ~react:(fun m -> Queue.enqueue samples ((m.pin_out lsr config.out_base) land 1))
      ()
  in
  [%test_result: Machine.Fault.t] machine.fault ~expect:Machine.Fault.none;
  assert machine.halted;
  let levels = Queue.to_list samples |> List.drop_while ~f:(( = ) 1) in
  let cells = List.concat_map expected ~f:(fun bit -> List.init 24 ~f:(Fn.const bit)) in
  [%test_result: int list] (List.take levels (List.length cells)) ~expect:cells;
  [%test_result: int] (List.nth_exn levels (List.length cells)) ~expect:1
;;

let%expect_test "the flags, data, stuffed zeros and FCS each keep 24 cycles per bit" =
  (match Chip_verdict.of_timed firmware with
   | Accepted _ -> ()
   | chip -> failwith (Chip_verdict.to_string chip));
  check ~id:0x7e ~fcs:0x0d22;
  check ~id:0x44 ~fcs:0xf8f6;
  [%expect
    {|
    ("lockstep held" (cycles 2448))
    ("lockstep held" (cycles 2448))
  |}]
;;
