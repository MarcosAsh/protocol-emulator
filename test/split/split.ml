open! Core
open Protocol_emulator_test

(* Prints every variant of the firmware named on the command line, or of the whole
   library. [-shard i/n] keeps every [n]th variant, from the [i]th. *)
let () =
  let shard, names =
    match List.tl_exn (Array.to_list (Sys.get_argv ())) with
    | "-shard" :: shard :: names -> Some shard, names
    | names -> None, names
  in
  let firmware =
    match names with
    | [] -> Reject_split.firmware
    | names -> List.map names ~f:Library.find_certified_exn
  in
  let variants = List.concat_map firmware ~f:Reject_split.variants in
  Reject_split.print_split
    (match shard with
     | None -> variants
     | Some shard ->
       let i, n = String.lsplit2_exn shard ~on:'/' in
       let i = Int.of_string i
       and n = Int.of_string n in
       assert (0 <= i && i < n);
       List.filteri variants ~f:(fun j _ -> j % n = i))
;;
