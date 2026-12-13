open! Core
open Hardcaml
open Protocol_emulator
open Protocol_emulator_test

let () =
  print_string
    "# Written by test/python/write_bench_firmware.ml; `dune promote` after a change.\n\
     # The outside chip demos' firmware as words and the configuration it runs under,\n\
     # at the bench's 48 MHz but for 10BASE-T's 40.\n";
  (* the keyboard's log isn't written here, but it is still held to its limits *)
  Datasheet.check_exn Library.limits ~exempt:Library.exempt Uart.log;
  let write (bench : Bench.t) =
    let timed = Bench.timed bench in
    (* the assumptions the chip's checker takes along with the certificate *)
    let loaded, floor, single_edge =
      match bench.assumption with
      | Nothing -> None, false, false
      | Floor period -> Some period, true, false
      | Period period -> Some period, false, false
      | Receiver period -> Some period, false, true
    in
    let certificate =
      Load_check.of_table
        ~config:(Timed_program.config timed)
        ~words:(Timed_program.words timed)
        (Kernel.Table.of_analyser (Timed_program.rows timed))
      |> ok_exn
      |> Load_check.to_words
    in
    let fields =
      Engine.Config.map2
        Engine.Config.port_names
        (Engine.Config.of_program_config (Timed_program.config timed))
        ~f:(fun name value -> name, Bits.to_unsigned_int value)
      |> Engine.Config.to_list
    in
    printf "\n# %s\n%s = {\n    \"config\": {\n" bench.what (String.uppercase bench.name);
    List.iter fields ~f:(fun (field, value) -> printf "        \"%s\": %d,\n" field value);
    print_string "    },\n    \"words\": [\n";
    List.chunks_of (Timed_program.words timed) ~length:8
    |> List.iter ~f:(fun chunk ->
      printf
        "        %s,\n"
        (String.concat ~sep:", " (List.map chunk ~f:(sprintf "0x%04X"))));
    print_string "    ],\n    \"certificate\": [\n";
    List.chunks_of certificate ~length:8
    |> List.iter ~f:(fun chunk ->
      printf
        "        %s,\n"
        (String.concat ~sep:", " (List.map chunk ~f:(sprintf "0x%04X"))));
    printf
      "    ],\n    \"loaded\": %s,\n    \"floor\": %d,\n    \"single_edge\": %d,\n}\n"
      (Option.value_map loaded ~default:"None" ~f:Int.to_string)
      (Bool.to_int floor)
      (Bool.to_int single_edge)
  in
  List.iter Library.bench ~f:(fun bench ->
    Datasheet.check_exn Library.limits ~exempt:Library.exempt bench;
    write bench);
  write Lin.responder
;;
