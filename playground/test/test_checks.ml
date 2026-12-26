open! Core
open Protocol_emulator
open Playground_checks

let%expect_test "a pin held high from before the start makes no rising edge" =
  List.iter [ "IN0=1"; "IN0=1@5" ] ~f:(fun inputs ->
    let r =
      Checks.simulate
        ~single_capture_edge:false
        ~config:Program_config.default
        ~tx:""
        ~inputs
        ~cycles:12
        "wait rise pin 0\nset pins, 1\nhalt"
    in
    print_s [%message inputs (r.error : string) (r.lanes : string list)]);
  [%expect
    {|
    (IN0=1 (r.error "") (r.lanes (IN0)))
    (IN0=1@5 (r.error "") (r.lanes (IN0 OUT0)))
    |}]
;;

let%expect_test "a refusal names the lines at fault, counting labels and comments" =
  let pwm = In_channel.read_all "../../test/assemble/pwm.asm" in
  let check source =
    let r =
      Checks.check ~single_capture_edge:false ~config:Program_config.default source
    in
    print_endline [%string "%{r.verdict}\n%{r.detail}"]
  in
  check pwm;
  [%expect
    {|
    accepted
    22 words, 7 deadline waits, worst slack 7
    kernel: accepted, so no deadline is missed
    chip: its load check accepts the 29-word certificate
    |}];
  check (String.substr_replace_first pwm ~pattern:"pins, 1 " ~with_:"pins, 1 [10] ");
  [%expect
    {|
    refused by the timing check
    line 14: this deadline wait can be reached 3 cycles late (slack -3)
    line 20: this deadline wait can be reached 3 cycles late (slack -3)
    |}];
  check (In_channel.read_all "../gap_adding_x.asm");
  [%expect
    {|
    refused by the kernel
    line 15: the analyser passed this row, and the kernel refuses it: in time, next phase
    12 words, 1 deadline wait, worst slack 15, but the kernel rejects the analyser's rows
    ("rows the kernel rejects"
     (rejected (((pc 10) (fails ("in time" "next phase"))))))
    |}];
  check (String.substr_replace_first pwm ~pattern:"wait t+" ~with_:"wait q");
  [%expect
    {|
    refused by the assembler
    line 10: expected: wait 0|1|rise|fall pin N, wait t, wait t+, wait tx, wait rx
    |}]
;;
