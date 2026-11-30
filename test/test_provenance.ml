open! Core
open! Hardcaml
open Protocol_emulator

(* the design and flags src/protocol_emulator.v is generated from *)
let rtl () =
  let module C = Circuit.With_interface (Top.I) (Top.O) in
  let scope = Scope.create ~auto_label_hierarchical_ports:true () in
  let circuit =
    C.create_exn
      ~name:"protocol_emulator"
      (Top.hierarchical ~memory:Ihp_sram ~engines:2 scope)
  in
  Rtl.create ~database:(Scope.circuit_database scope) Verilog [ circuit ]
;;

(* with the newline bin/generate.exe prints after it *)
let verilog rtl = (Rtl.full_hierarchy rtl |> Rope.to_string) ^ "\n"

let%expect_test "tracing leaves the committed verilog byte for byte" =
  let committed = In_channel.read_all "../src/protocol_emulator.v" in
  let plain = verilog (rtl ()) in
  let traced = Provenance.traced (fun () -> verilog (rtl ())) in
  print_s
    [%message
      ""
        ~bytes:(String.length committed : int)
        ~untraced_identical:(String.equal plain committed : bool)
        ~traced_identical:(String.equal traced committed : bool)];
  [%expect {| ((bytes 841162) (untraced_identical true) (traced_identical true)) |}]
;;

(* no module's lines are an interface's fields, where its derived code sits *)
let%expect_test "the share of verilog names that resolve to a src line" =
  let modules = Provenance.traced rtl |> Provenance.of_rtl in
  let names = List.concat_map modules ~f:snd in
  let count f = List.count names ~f:(fun (_, source) -> f source) in
  let lines =
    List.filter_map names ~f:snd
    |> List.map ~f:Provenance.Source.to_string
    |> List.dedup_and_sort ~compare:String.compare
  in
  print_s
    [%message
      ""
        ~names:(List.length names : int)
        ~named_at:
          (count (function
             | Some { named; _ } -> named
             | None -> false)
           : int)
        ~made_at:
          (count (function
             | Some { named; _ } -> not named
             | None -> false)
           : int)
        ~unresolved:(count Option.is_none : int)
        ~distinct_lines:(List.length lines : int)];
  List.iter modules ~f:(fun (module_name, names) ->
    print_s
      [%message
        module_name
          ~names:(List.length names : int)
          ~unresolved:
            (List.count names ~f:(fun (_, source) -> Option.is_none source) : int)
          ~files:
            (List.filter_map names ~f:(fun (_, source) ->
               Option.map source ~f:(fun source -> source.file))
             |> List.dedup_and_sort ~compare:String.compare
             : string list)]);
  [%expect
    {|
    ((names 8019) (named_at 588) (made_at 6201) (unresolved 1230)
     (distinct_lines 1257))
    (both_edges (names 16) (unresolved 12) (files (src/both_edges.ml)))
    (data_memory (names 133) (unresolved 44) (files (src/data_memory.ml)))
    (edge_stamps (names 111) (unresolved 89) (files (src/edge_stamps.ml)))
    (engine (names 2544) (unresolved 141)
     (files
      (src/crc.ml src/deadline.ml src/decoder.ml src/engine.ml src/pins.ml)))
    (engines (names 920) (unresolved 286) (files (src/engines.ml)))
    (frame_rx (names 132) (unresolved 20) (files (src/crc.ml src/frame_rx.ml)))
    (host_fifo (names 93) (unresolved 84) (files (src/host_fifo.ml)))
    (host_port (names 1315) (unresolved 310) (files (src/host_port.ml)))
    (host_spi (names 69) (unresolved 21) (files (src/host_spi.ml)))
    (line_stuff (names 84) (unresolved 18) (files (src/line_stuff.ml)))
    (load_checker (names 1706) (unresolved 107)
     (files
      (src/decoder.ml src/kernel_accepts.ml src/kernel_step.ml
       src/load_checker.ml)))
    (manchester_rx (names 181) (unresolved 12) (files (src/manchester_rx.ml)))
    (protocol_emulator (names 17) (unresolved 17) (files ()))
    (sram_macro (names 21) (unresolved 19) (files (src/sram_macro.ml)))
    (top (names 332) (unresolved 11) (files (src/top.ml)))
    (usb_frame_rx (names 201) (unresolved 27)
     (files (src/crc.ml src/usb_frame_rx.ml)))
    (usb_rx (names 144) (unresolved 12) (files (src/usb_rx.ml)))
    |}]
;;

(* [Circuit_utilization] raises on the host port's [cases], so we size the core alone. *)
let%expect_test "the core's area" =
  let module C = Circuit.With_interface (Engine.I) (Engine.O) in
  let scope = Scope.create ~flatten_design:true () in
  let circuit =
    C.create_exn ~name:"engine" (Engine.hierarchical ~memory:Ihp_sram scope)
  in
  print_s [%message (Circuit_utilization.create circuit : Circuit_utilization.t)];
  [%expect
    {|
    ("Circuit_utilization.create circuit"
     ((name engine) (adders ((count 21) (total_bits 235) (max_instance_bits 24)))
      (subtractors ((count 17) (total_bits 216) (max_instance_bits 24)))
      (and_gates ((count 272) (total_bits 1382)))
      (or_gates ((count 54) (total_bits 394)))
      (xor_gates ((count 19) (total_bits 149)))
      (not_gates ((count 99) (total_bits 643)))
      (equals ((count 126) (total_bits 126) (max_instance_bits 1)))
      (comparators ((count 22) (total_bits 22) (max_instance_bits 1)))
      (multiplexers
       ((count 410) (total_bits 16515)
        (multiplexers
         (((number_of_data_elements 2) (max_instance_bits 64) (total_bits 13644)
           (count 372))
          ((number_of_data_elements 3) (max_instance_bits 72) (total_bits 336)
           (count 6))
          ((number_of_data_elements 4) (max_instance_bits 20) (total_bits 36)
           (count 4))
          ((number_of_data_elements 5) (max_instance_bits 5) (total_bits 80)
           (count 1))
          ((number_of_data_elements 8) (max_instance_bits 256) (total_bits 1880)
           (count 14))
          ((number_of_data_elements 12) (max_instance_bits 12) (total_bits 12)
           (count 1))
          ((number_of_data_elements 15) (max_instance_bits 15) (total_bits 15)
           (count 1))
          ((number_of_data_elements 16) (max_instance_bits 16) (total_bits 192)
           (count 1))
          ((number_of_data_elements 32) (max_instance_bits 32) (total_bits 320)
           (count 10))))))
      (registers ((count 100) (total_bits 794)))
      (memories
       ((count 2) (total_bits 512)
        (memories (((data_width 16) (depth 16) (total_bits 256) (count 2))))))
      (constants ((count 430) (total_bits 3806)))
      (wires ((count 231) (total_bits 1608)))
      (concatenation ((count 249) (total_bits 6032)))
      (part_selects ((count 1022) (total_bits 5424)))
      (instantiations ((Instantiation RM_IHPSG13_1P_512x16_c2_bm_bist)))))
    |}]
;;
