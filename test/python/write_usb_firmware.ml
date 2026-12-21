open! Core
open Hardcaml
open Protocol_emulator
open Protocol_emulator_test

(* The recorded demo patches the program. The live device takes the token over SPI. *)
let bit_period = 32
let addresses = 128

let () =
  let live =
    match Array.to_list (Sys.get_argv ()) with
    | [ _ ] -> false
    | [ _; "live" ] -> true
    | _ -> failwith "usage: write_usb_firmware [live]"
  in
  (* checked like the command line does, under test_analyser's certificate assumptions *)
  let program address =
    let half_period = bit_period / 2 in
    let source =
      if live then Usb.live_device ~half_period else Usb.device ~address ~half_period
    in
    let program = Asm.assemble source |> ok_exn in
    let (_ : Analyser.Verdict.t) =
      Analyser.check
        ~period:bit_period
        ~single_capture_edge:true
        ~config:Usb.device_config
        program
      |> ok_exn
    in
    Asm.Program.words program |> ok_exn |> Array.of_list
  in
  let programs = Array.init (if live then 1 else addresses) ~f:program in
  (* x and y are left whole so the one certificate passes every address's program *)
  let certificate =
    Load_check.of_program
      ~registers_whole:true
      ~period:bit_period
      ~single_capture_edge:true
      ~config:Usb.device_config
      (Array.to_list programs.(0))
    |> ok_exn
    |> Load_check.to_words
  in
  let base = programs.(0) in
  let patch_at =
    List.filter
      (List.range 0 (Array.length base))
      ~f:(fun i -> Array.exists programs ~f:(fun p -> p.(i) <> base.(i)))
  in
  let config =
    Engine.Config.map2
      Engine.Config.port_names
      (Engine.Config.of_program_config Usb.device_config)
      ~f:(fun name value -> name, Bits.to_unsigned_int value)
    |> Engine.Config.to_list
  in
  let hex words = List.map words ~f:(sprintf "0x%04x") |> String.concat ~sep:", " in
  let lines words = List.chunks_of words ~length:10 |> List.map ~f:hex in
  print_endline
    "# Written by test/python/write_usb_firmware.ml; `dune promote` after a change.";
  print_endline
    (if live
     then "# Usb.live_device takes a new address on the status ACK."
     else "# Usb.device for every address, as the words that differ from address 0.");
  printf "\nBIT_PERIOD = %d\n\nCONFIG = {\n" bit_period;
  List.iter config ~f:(fun (name, value) -> printf "    \"%s\": %d,\n" name value);
  print_endline "}\n\nWORDS = [";
  List.iter (lines (Array.to_list base)) ~f:(printf "    %s,\n");
  print_endline "]\n\nCERTIFICATE = [";
  List.iter (lines certificate) ~f:(printf "    %s,\n");
  if live
  then (
    print_endline "]\n\nTOKENS = [";
    let tokens =
      List.init addresses ~f:(fun address -> Usb.device_token ~address ~endpoint:0)
    in
    List.iter (lines tokens) ~f:(printf "    %s,\n");
    print_endline "]")
  else (
    printf
      "]\n\nPATCH_AT = [%s]\n\nPATCHES = [\n"
      (List.map patch_at ~f:Int.to_string |> String.concat ~sep:", ");
    Array.iter programs ~f:(fun p ->
      printf "    [%s],\n" (hex (List.map patch_at ~f:(fun i -> p.(i)))));
    print_endline "]\n\n";
    print_endline "def words(address):";
    print_endline "    \"\"\"The program for a device at this address.\"\"\"";
    print_endline "    program = list(WORDS)";
    print_endline "    for at, word in zip(PATCH_AT, PATCHES[address]):";
    print_endline "        program[at] = word";
    print_endline "    return program")
;;
