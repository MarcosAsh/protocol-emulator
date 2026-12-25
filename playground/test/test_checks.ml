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
