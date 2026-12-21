open! Core
open Protocol_emulator
open Protocol_emulator_test

(* Run the refused words on the cycle model alone. On the board they never start. *)
let misses t k =
  let v = Delay_variants.variant t k in
  let { Delay_variants.Model.fault; moved } = force v.model in
  let missed = fault.missed_deadline in
  assert (Machine.Fault.equal fault { Machine.Fault.none with missed_deadline = missed });
  assert ((not moved) || missed);
  assert (Bool.equal (Delay_variants.Variant.accepted v) (k <= t.slack));
  assert (not (Delay_variants.Variant.accepted v && missed));
  if missed then '1' else '0'
;;

let () =
  let can = List.find_exn Library.swept ~f:(fun p -> String.equal p.name "can") in
  let frame byte = [ Can.words (Can.Frame.data ~id:0x4a [ byte ]) ] in
  assert (List.equal (List.equal Int.equal) can.bursts (frame 0x61));
  for byte = 0 to 255 do
    let t = Delay_variants.of_swept { can with bursts = frame byte } in
    assert (t.slack = 1785);
    let outcomes = String.init 4 ~f:(fun i -> misses t (t.slack + i)) in
    printf "%02x %s\n" byte outcomes
  done
;;
