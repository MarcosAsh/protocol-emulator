open! Core
open! Hardcaml
open! Protocol_emulator

let print_rtl ~name create_circuit =
  let scope = Scope.create ~auto_label_hierarchical_ports:true () in
  let circuit = create_circuit ~name scope in
  let rtl = Rtl.create ~database:(Scope.circuit_database scope) Verilog [ circuit ] in
  print_endline (Rtl.full_hierarchy rtl |> Rope.to_string)
;;

let memory =
  [%map_open.Command
    let sram = flag "-sram" no_arg ~doc:" use the IHP SRAM macro for program memory" in
    if sram then Engine.Memory.Ihp_sram else Flops]
;;

let engine_count =
  Command.Arg_type.map Command.Param.int ~f:(fun n ->
    if n < 1 || n > 2 then raise_s [%message "not one or two engines" (n : int)];
    n)
;;

let engines =
  Command.Param.(
    flag
      "-engines"
      (optional_with_default 1 engine_count)
      ~doc:"N cores, each with its own program memory")
;;

let engine_rtl_command =
  Command.basic
    ~summary:"Verilog for the core"
    [%map_open.Command
      let memory = memory
      and timer_bits =
        flag
          "-timer-bits"
          (optional int)
          ~doc:
            "N the core alone, its timer N bits wide, so a bounded proof reaches the wrap"
      in
      fun () ->
        match timer_bits with
        | None ->
          let module C = Circuit.With_interface (Solo.I) (Solo.O) in
          print_rtl ~name:"engine_top" (fun ~name scope ->
            C.create_exn ~name (Solo.hierarchical ~memory scope))
        | Some timer_bits ->
          let module Narrow =
            Engine.Make (struct
              let timer_bits = timer_bits
            end)
          in
          let module C = Circuit.With_interface (Engine.I) (Narrow.O) in
          print_rtl ~name:"engine_top" (fun ~name scope ->
            C.create_exn ~name (Narrow.hierarchical ~memory scope))]
;;

let engines_rtl_command =
  Command.basic
    ~summary:"Verilog for the cores and the pins between them, with no host port"
    [%map_open.Command
      let memory = memory
      and engines = engines
      and ungated =
        flag
          "-ungated"
          no_arg
          ~doc:" a start counts without a certificate, as the proofs of the cores take it"
      in
      fun () ->
        let module Engines =
          Engines.Make (struct
            let engines = engines
          end)
        in
        let module C = Circuit.With_interface (Engines.I) (Engines.O) in
        print_rtl ~name:"engines_top" (fun ~name scope ->
          C.create_exn ~name (Engines.hierarchical ~gated:(not ungated) ~memory scope))]
;;

let top_rtl_command =
  Command.basic
    ~summary:"Verilog for the tiny tapeout top"
    [%map_open.Command
      let memory = memory
      and engines = engines in
      fun () ->
        let module C = Circuit.With_interface (Top.I) (Top.O) in
        print_rtl ~name:"protocol_emulator" (fun ~name scope ->
          C.create_exn ~name (Top.hierarchical ~memory ~engines scope))]
;;

let provenance_command =
  Command.basic
    ~summary:"The src line each Verilog name of the tiny tapeout top came from, as JSON"
    ~readme:(fun () ->
      "Takes the same flags as top and gives the names it prints. A name with no src \
       line is null.")
    [%map_open.Command
      let memory = memory
      and engines = engines in
      fun () ->
        let module C = Circuit.With_interface (Top.I) (Top.O) in
        Provenance.traced (fun () ->
          let scope = Scope.create ~auto_label_hierarchical_ports:true () in
          let circuit =
            C.create_exn
              ~name:"protocol_emulator"
              (Top.hierarchical ~memory ~engines scope)
          in
          Rtl.create ~database:(Scope.circuit_database scope) Verilog [ circuit ])
        |> Provenance.of_rtl
        |> Provenance.to_json
        |> print_string]
;;

let memory_rtl_command =
  Command.basic
    ~summary:
      "Verilog for one program memory, which formal/sram_equiv proves the same either way"
    [%map_open.Command
      let memory = memory in
      fun () ->
        let module C = Circuit.With_interface (Program_memory.I) (Program_memory.O) in
        print_rtl ~name:"memory_top" (fun ~name scope ->
          C.create_exn
            ~name
            (match memory with
             | Flops -> Program_memory.hierarchical scope
             | Ihp_sram -> Sram_macro.hierarchical scope))]
;;

let kernel_rtl_command =
  Command.basic
    ~summary:
      "Verilog for the kernel's step, which formal/phase_step.sv proves the core keeps"
    [%map_open.Command
      let timer_bits =
        flag
          "-timer-bits"
          (optional_with_default Isa.timer_bits int)
          ~doc:"N for a core whose timer is N bits wide, as engine -timer-bits"
      in
      fun () ->
        let module Kernel =
          Kernel.Make_timer (struct
            let timer_bits = timer_bits
          end)
        in
        let module C = Circuit.With_interface (Kernel.I) (Kernel.O) in
        print_rtl ~name:"kernel_step_top" (fun ~name scope ->
          C.create_exn ~name (Kernel.hierarchical scope))]
;;

(* Wired like [Kernel.hierarchical] and [Kernel.Accepts.hierarchical], but over gates. *)
let kernel_gates_command =
  Command.basic
    ~summary:
      "The kernel's step, or its check of a row, as the gates its SAT proofs build, \
       which formal/kernel_equiv proves equal to the Verilog"
    [%map_open.Command
      let accepts =
        flag "-accepts" no_arg ~doc:" the kernel's check of a row, as kernel-accepts"
      in
      fun () ->
        let module A = Aig.Make () in
        let module K = Kernel.Make (A) in
        let outputs =
          if accepts
          then
            let module Accepts = Kernel.Accepts in
            let module Row = Kernel.Row.Make_comb (A) in
            let i =
              Accepts.I.map2 Accepts.I.port_names Accepts.I.port_widths ~f:A.input
            in
            let row = Row.unpack ~rev:true i.row in
            let next_pc, target_pc =
              K.successors
                ~wrap_top:i.wrap_top
                ~wrap_bottom:i.wrap_bottom
                ~pc:i.pc
                ~word:i.word
            in
            { Accepts.O.next_pc
            ; target_pc
            ; accepts =
                K.accepts
                  ~side_set_count:i.side_set_count
                  ~fraction:i.fraction
                  ~loaded:i.loaded
                  ~capture:i.capture
                  ~spacing:i.spacing
                  ~word:i.word
                  ~row
                  ~next:(Row.unpack ~rev:true i.next)
                  ~target:(Row.unpack ~rev:true i.target)
            ; within =
                K.within
                  row
                  ~spacing:i.spacing
                  ~phase:i.phase
                  ~offset:i.offset
                  ~period:i.period
                  ~x:i.x
                  ~y:i.y
                  ~arm:i.arm
                  ~arm_known:i.arm_known
                  ~captured:i.captured
                  ~awaiting:i.awaiting
                  ~a:i.a
                  ~b:i.b
                |> Kernel.Holds.to_list
                |> A.reduce ~f:A.( &: )
            ; starts_open = K.starts_open row ~spacing:i.spacing
            }
            |> Accepts.O.zip Accepts.O.port_names
            |> Accepts.O.to_list
          else (
            let i = Kernel.I.map2 Kernel.I.port_names Kernel.I.port_widths ~f:A.input in
            K.step
              ~side_set_count:i.side_set_count
              ~fraction:i.fraction
              ~loaded:i.loaded
              ~capture:i.capture
              ~spacing:i.spacing
              ~word:i.word
              ~phase:i.phase
              ~period:i.period
              ~x:i.x
              ~y:i.y
              ~arm:i.arm
              ~arm_known:i.arm_known
              ~captured:i.captured
              ~awaiting:i.awaiting
              ~a:i.a
              ~b:i.b
              ~data_a:i.data_a
              ~data_b:i.data_b
            |> Kernel.O.zip Kernel.O.port_names
            |> Kernel.O.to_list)
        in
        print_string (A.to_aiger outputs)]
;;

(* What [Kernel.check] and [Osr_kernel.check] decide about a row, over gates. Every field
   gets its own port, so a mutant that changes a row's width shows up as a port change. *)
let check_gates_command =
  Command.basic
    ~summary:
      "The kernel's check of a row as its software check decides it: the successors, \
       every conjunct, the open start and, for a spacing, an interval row; test/mutant \
       compares a mutant's with the original's"
    [%map_open.Command
      let osr = flag "-osr" no_arg ~doc:" the osr kernel's check instead" in
      fun () ->
        let module A = Aig.Make () in
        let conjuncts names values =
          List.map (List.zip_exn names values) ~f:(fun (name, value) ->
            "conjunct$" ^ name, value)
        in
        let outputs =
          if osr
          then
            let module O = Osr_kernel.Make (A) in
            let module Row = Osr_kernel.Row in
            let rows name =
              Row.map2 Row.port_names Row.port_widths ~f:(fun field width ->
                A.input (name ^ "$" ^ field) width)
            in
            let side_set_count = A.input "side_set_count" 2 in
            let autopull = A.input "autopull" 1 in
            let pull_threshold = A.input "pull_threshold" Isa.count_bits in
            let word = A.input "word" Isa.data_bits in
            let x_lo = A.input "x_lo" Isa.data_bits in
            let x_hi = A.input "x_hi" Isa.data_bits in
            let row = rows "row" in
            let c =
              O.conjuncts
                ~side_set_count
                ~autopull
                ~pull_threshold
                ~word
                ~x_lo
                ~x_hi
                ~row
                ~next:(rows "next")
                ~target:(rows "target")
            in
            conjuncts
              (Osr_kernel.Conjuncts.to_list Osr_kernel.Conjuncts.port_names)
              (Osr_kernel.Conjuncts.to_list c)
            @ [ "is_full", O.is_full row ]
          else
            let module K = Kernel.Make (A) in
            let module Row = Kernel.Row in
            let rows name =
              Row.map2 Row.port_names Row.port_widths ~f:(fun field width ->
                A.input (name ^ "$" ^ field) width)
            in
            let i =
              Kernel.Accepts.I.map2
                Kernel.Accepts.I.port_names
                Kernel.Accepts.I.port_widths
                ~f:(fun name width -> name, width)
            in
            let input (name, width) = A.input name width in
            let spacing = Kernel.Spaced.map i.spacing ~f:input in
            let word = input i.word in
            let wrap_top = input i.wrap_top in
            let wrap_bottom = input i.wrap_bottom in
            let pc = input i.pc in
            let row = rows "row" in
            let next_pc, target_pc = K.successors ~wrap_top ~wrap_bottom ~pc ~word in
            let c =
              K.conjuncts
                ~side_set_count:(input i.side_set_count)
                ~fraction:(input i.fraction)
                ~loaded:(Kernel.Loaded.map i.loaded ~f:input)
                ~capture:(Kernel.Capture.map i.capture ~f:input)
                ~spacing
                ~word
                ~row
                ~next:(rows "next")
                ~target:(rows "target")
            in
            [ "next_pc", next_pc; "target_pc", target_pc ]
            @ conjuncts
                (Kernel.Conjuncts.to_list Kernel.Conjuncts.port_names)
                (Kernel.Conjuncts.to_list c)
            @ [ "starts_open", K.starts_open row ~spacing
              ; ("interval", A.(K.offset_is_full row &: (row.slope ==:. 0)))
              ]
        in
        print_string (A.to_aiger outputs)]
;;

let osr_rtl_command =
  Command.basic
    ~summary:
      "Verilog for the osr kernel's step, which formal/data_step.sv proves the core keeps"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Osr_kernel.I) (Osr_kernel.O) in
        print_rtl ~name:"osr_step_top" (fun ~name scope ->
          C.create_exn ~name (Osr_kernel.hierarchical scope))]
;;

let manchester_rx_rtl_command =
  Command.basic
    ~summary:"Verilog for the 10BASE-T receiver of the 8x4 die, which no engine wires yet"
    [%map_open.Command
      let samples_per_bit =
        flag
          "-samples-per-bit"
          (optional_with_default 4 int)
          ~doc:"N samples in a 100 ns bit"
      and samples_per_cycle =
        flag
          "-samples-per-cycle"
          (optional_with_default 1 int)
          ~doc:"N samples to a cycle"
      and gain_shift =
        flag
          "-gain-shift"
          (optional_with_default 0 int)
          ~doc:"N the clock recovery moves a transition's error over 2^N"
      in
      fun () ->
        let module Rx =
          Manchester_rx.Make (struct
            let samples_per_bit = [ samples_per_bit ]
            let samples_per_cycle = samples_per_cycle
            let gain_shift = gain_shift
          end)
        in
        let module C = Circuit.With_interface (Rx.I) (Rx.O) in
        print_rtl ~name:"manchester_rx_top" (fun ~name scope ->
          C.create_exn ~name (Rx.hierarchical scope))]
;;

let usb_rx_rtl_command =
  Command.basic
    ~summary:"Verilog for the USB full speed receiver into the data memory, unwired"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Usb_frame_rx.I) (Usb_frame_rx.O) in
        print_rtl ~name:"usb_frame_rx_top" (fun ~name scope ->
          C.create_exn ~name (Usb_frame_rx.hierarchical scope))]
;;

let line_stuff_rtl_command =
  Command.basic
    ~summary:"Verilog for the line path's bit stuffing, which formal/line_stuff.sv proves"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Line_stuff.I) (Line_stuff.O) in
        print_rtl ~name:"line_stuff_top" (fun ~name scope ->
          C.create_exn ~name (Line_stuff.hierarchical scope))]
;;

let frame_rx_rtl_command =
  Command.basic
    ~summary:"Verilog for the 10BASE-T receiver into the data memory, unwired"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Frame_rx.I) (Frame_rx.O) in
        print_rtl ~name:"frame_rx_top" (fun ~name scope ->
          C.create_exn ~name (Frame_rx.hierarchical scope))]
;;

let kernel_accepts_rtl_command =
  Command.basic
    ~summary:
      "Verilog for the kernel's check of a row, which formal/phase_step.sv with TABLE \
       proves keeps every deadline"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Kernel.Accepts.I) (Kernel.Accepts.O) in
        print_rtl ~name:"kernel_accepts_top" (fun ~name scope ->
          C.create_exn ~name (Kernel.Accepts.hierarchical scope))]
;;

let load_check_step_rtl_command =
  Command.basic
    ~summary:
      "Verilog for the load check's walk at a pc, which formal/complete.sv proves the \
       load checker keeps"
    [%map_open.Command
      let () = return () in
      fun () ->
        let module C = Circuit.With_interface (Load_check.Step.I) (Load_check.Step.O) in
        print_rtl ~name:"load_check_step_top" (fun ~name scope ->
          C.create_exn ~name (Load_check.Step.hierarchical scope))]
;;

(* a missing file ends the command with the system's message, not a backtrace *)
let read_source file =
  try In_channel.read_all file with
  | Sys_error message ->
    eprintf "%s\n" message;
    exit 1
;;

(* Parses [FIELD=VALUE], going through the record's sexp so fields keep their names. *)
let config_field =
  Command.Arg_type.create (fun text ->
    match String.lsplit2 text ~on:'=' with
    | Some (field, value) -> field, Sexp.of_string value
    | None -> raise_s [%message "expected FIELD=VALUE" (text : string)])
;;

(* [Asm.Program.configure] reads these from the source, so a flag can't set them. *)
let from_source = [ "side_set_count"; "wrap_bottom"; "wrap_top" ]

let set_fields config fields =
  match Program_config.sexp_of_t config with
  | Atom _ as sexp -> raise_s [%message "BUG: config is not a record" (sexp : Sexp.t)]
  | List pairs ->
    let field_of = function
      | Sexp.List [ Atom field; _ ] -> Some field
      | _ -> None
    in
    List.iter fields ~f:(fun (field, _) ->
      if List.mem from_source field ~equal:String.equal
      then raise_s [%message "the source file sets this field" (field : string)]);
    let present = List.filter_map pairs ~f:field_of in
    (* a [@sexp_drop_default] field at its default isn't in [pairs]; t_of_sexp still
       rejects a name that isn't a field *)
    let missing =
      List.filter_map fields ~f:(fun (field, value) ->
        Option.some_if
          (not (List.mem present field ~equal:String.equal))
          (Sexp.List [ Atom field; value ]))
    in
    List
      (List.map pairs ~f:(fun pair ->
         match field_of pair with
         | None -> pair
         | Some field ->
           List.Assoc.find fields field ~equal:String.equal
           |> Option.value_map ~default:pair ~f:(fun value ->
             Sexp.List [ Atom field; value ]))
       @ missing)
    |> Program_config.t_of_sexp
;;

(* The capture pin and autopull live in the configuration the host loads, not in the
   source file. *)
let program_config =
  [%map_open.Command
    let fields =
      flag
        "-config"
        (optional_with_default [] (Arg_type.comma_separated config_field))
        ~doc:"FIELD=VALUE,... a field of the configuration, over the other flags"
    and capture_pin =
      flag
        "-capture-pin"
        (optional_with_default Program_config.default.capture_pin int)
        ~doc:"N the capture pin that assumption is about"
    and capture_falling =
      flag "-capture-falling" no_arg ~doc:" the capture is of a falling edge"
    and autopull_data =
      flag
        "-autopull-data"
        (optional int)
        ~doc:"N every out autopulls from the data memory once N bits are shifted out"
    in
    set_fields
      { Program_config.default with
        capture_pin
      ; capture_rising = not capture_falling
      ; autopull = Option.is_some autopull_data
      ; autopull_data = Option.is_some autopull_data
      ; pull_threshold =
          Option.value autopull_data ~default:Program_config.default.pull_threshold
      }
      fields]
;;

(* The flags are the analyser's assumptions under the analyser's names. Checks the rows
   against them unless [-no-timing-check] is set, and writes the verdicts to [verdicts]. *)
let timing_check =
  [%map_open.Command
    let period =
      flag
        "-period"
        (optional int)
        ~doc:"N cycles every run-time load of p is assumed to carry"
    and period_floor =
      flag
        "-period-floor"
        (optional int)
        ~doc:"N the least cycles every run-time load of p is assumed to carry"
    and single_capture_edge =
      flag
        "-single-capture-edge"
        no_arg
        ~doc:" assume the capture pin makes one edge from capture_arm to the wait for it"
    and no_timing_check =
      flag "-no-timing-check" no_arg ~doc:" assemble firmware that may miss a deadline"
    in
    fun ?(verdicts = Out_channel.stderr) ~config ~source (program : Asm.Program.t) ->
      let print_chip chip = fprintf verdicts "%s\n" (Chip_verdict.to_string chip) in
      if Option.is_some period && Option.is_some period_floor
      then Or_error.error_s [%message "-period or -period-floor, not both"]
      else if no_timing_check
      then (
        let config = Asm.Program.configure program config in
        let%bind.Or_error () = Timed_program.validate ?period ?period_floor config in
        let rows =
          Analyser.analyse
            ?period
            ?period_floor
            ~single_capture_edge
            ~config
            program.instructions
        in
        Result.iter (Asm.Program.words program) ~f:(fun words ->
          print_chip
            (Chip_verdict.check
               ?period
               ?period_floor
               ~single_capture_edge
               ~config
               ~words
               rows));
        Ok rows)
      else (
        let print_verdict verdict =
          fprintf verdicts "%s\n" (Analyser.Verdict.to_string verdict)
        in
        match
          Timed_program.check ?period ?period_floor ~single_capture_edge ~config source
        with
        | Ok timed ->
          print_verdict (Timed_program.verdict timed);
          fprintf
            verdicts
            "kernel: accepted, so no deadline is missed by the step lemma\n";
          print_chip (Chip_verdict.of_timed timed);
          Ok (Timed_program.rows timed)
        | Error { faults = _; verdict; error } ->
          Option.iter verdict ~f:print_verdict;
          Error error)]
;;

let assemble_command =
  Command.basic
    ~summary:"Assemble a source file and print the words in hex"
    ~readme:(fun () ->
      "Firmware that can reach a deadline wait late is refused, with the waits at fault. \
       Firmware the analyser passes is assembled only if the kernel accepts the \
       analyser's rows for it; otherwise it is refused with each pc and the conjuncts \
       that fail there. -no-timing-check turns off both. A refusal prints no words and \
       exits 1.\n\n\
       Then the chip's load check walks the program against its certificate, as the chip \
       does before a start. The host kernel accepts rows a certificate can't carry, so \
       the chip can refuse what the kernel accepts. That line is a warning. The words \
       still print and the exit code is 0, as a refusal demo needs them.")
    [%map_open.Command
      let file = anon ("FILE" %: string)
      and config = program_config
      and timing_check = timing_check
      and listing =
        flag
          "-listing"
          no_arg
          ~doc:" print each word with its address and the instruction"
      and print_rows =
        flag
          "-rows"
          no_arg
          ~doc:" print the analyser's rows, each edge's phase to the deadline, not words"
      and print_certificate =
        flag
          "-certificate"
          no_arg
          ~doc:
            " print the certificate the chip checks the program against at load, not \
             words"
      in
      fun () ->
        let assembled =
          let open Or_error.Let_syntax in
          let source = read_source file in
          let%bind program = Asm.assemble source in
          let%bind rows = timing_check ~config ~source program in
          let%map words = Asm.Program.words program in
          program, words, rows
        in
        match assembled with
        | Ok (program, _, rows) when print_rows ->
          print_endline (Analyser.to_string ~side_set_count:program.side_set_count rows)
        | Ok (program, words, rows) when print_certificate ->
          (match
             Load_check.of_table
               ~config:(Asm.Program.configure program config)
               ~words
               (Kernel.Table.of_analyser rows)
           with
           | Ok certificate ->
             List.iter (Load_check.to_words certificate) ~f:(printf "%04x\n")
           | Error e ->
             eprintf "%s: %s\n" file (Error.to_string_hum e);
             exit 1)
        | Ok (program, words, _) ->
          List.iteri
            (List.zip_exn words program.instructions)
            ~f:(fun address (word, instruction) ->
              if listing
              then
                printf
                  "%3d  %04x  %s\n"
                  address
                  word
                  (Asm.to_string ~side_set_count:program.side_set_count instruction)
              else printf "%04x\n" word)
        | Error e ->
          eprintf "%s: %s\n" file (Error.to_string_hum e);
          exit 1]
;;

let run_command =
  Command.basic
    ~summary:"Run a source file on the model of the core and print its pins"
    ~readme:(fun () ->
      "Checks the firmware as assemble does, then runs it anyway. Inputs are low until \
       set, and the host writes the tx words as the fifo has room. Exits 1 if the \
       firmware was refused or the model set a fault.")
    [%map_open.Command
      let file = anon ("FILE" %: string)
      and config = program_config
      and timing_check = timing_check
      and cycles =
        flag
          "-cycles"
          (optional_with_default
             1000
             (Arg_type.map int ~f:(fun cycles ->
                if cycles <= 0 then raise_s [%message "not positive" (cycles : int)];
                cycles)))
          ~doc:"N steps of the model (default 1000)"
      and tx =
        flag
          "-tx"
          (listed (Arg_type.comma_separated (Arg_type.create Machine_trace.Tx.of_string)))
          ~doc:"WORD[@CYCLE],... words the host writes into the tx fifo, in order"
      and inputs =
        flag
          "-input"
          (listed
             (Arg_type.comma_separated (Arg_type.create Machine_trace.Input.of_string)))
          ~doc:"PIN=LEVEL[@CYCLE],... an input pin's level from that cycle on"
      and data =
        flag
          "-data"
          (optional_with_default [] (Arg_type.comma_separated int))
          ~doc:"WORD,... the data memory from address 0"
      and vcd = flag "-vcd" (optional string) ~doc:"FILE write the pins there as a VCD" in
      fun () ->
        let source = read_source file in
        let machine =
          let open Or_error.Let_syntax in
          let%bind program = Asm.assemble source in
          let checked =
            timing_check ~verdicts:Out_channel.stdout ~config ~source program
          in
          let%bind words = Asm.Program.words program in
          let%bind machine =
            Machine.create ~config:(Asm.Program.configure program config) ~program:words
          in
          let%map machine = Machine.load_data machine data in
          checked, machine
        in
        match machine with
        | Error e ->
          eprintf "%s: %s\n" file (Error.to_string_hum e);
          exit 1
        | Ok (checked, machine) ->
          Result.iter_error checked ~f:(fun e ->
            printf "%s: %s\n" file (Error.to_string_hum e));
          let trace =
            Machine_trace.run
              machine
              ~cycles
              ~tx:(List.concat tx)
              ~inputs:(List.concat inputs)
          in
          printf "\n%s" (Machine_trace.to_string trace);
          Option.iter vcd ~f:(fun vcd ->
            Out_channel.write_all vcd ~data:(Machine_trace.to_vcd trace));
          if Result.is_error checked || Machine_trace.faulted trace then exit 1]
;;

let self_check_command =
  Command.basic
    ~summary:"Print the rows a checker checks a firmware's frames against, in hex"
    ~readme:(fun () ->
      "The frame runs from the pin write at -first to the one at -last; the words go \
       into the data memory from -base, for the engine that runs Self_check.checker with \
       the same base.")
    [%map_open.Command
      let file = anon ("FILE" %: string)
      and period =
        flag
          "-period"
          (optional int)
          ~doc:"N cycles every run-time load of p is assumed to carry"
      and first = flag "-first" (required int) ~doc:"PC the frame's first pin write"
      and last = flag "-last" (required int) ~doc:"PC the frame's last pin write"
      and base =
        flag
          "-base"
          (optional_with_default 0 int)
          ~doc:"ADDRESS where the rows go in the data memory (default 0)"
      in
      fun () ->
        let rows =
          let open Or_error.Let_syntax in
          let%bind program = read_source file |> Asm.assemble in
          let%bind edges =
            Self_check.edges ?period ~config:Program_config.default program ~first ~last
          in
          Self_check.rows ~base edges
        in
        match rows with
        | Ok rows -> List.iter rows ~f:(printf "%04x\n")
        | Error e ->
          eprintf "%s: %s\n" file (Error.to_string_hum e);
          exit 1]
;;

(* Prints what the host loads besides the words, and the window it may check verdicts
   against, as one [name value] per line for the cocotb test. *)
let predicate_settings (firmware : Predicate.Firmware.t) =
  (* destructure every field so a new one fails to compile here *)
  let { Program_config.side_set_count
      ; side_set_base
      ; side_set_pindirs
      ; in_base
      ; in_count
      ; out_base
      ; out_count
      ; set_base
      ; set_count
      ; jmp_pin
      ; capture_pin
      ; capture_rising
      ; in_shift
      ; out_shift
      ; autopush
      ; push_threshold
      ; autopull
      ; pull_threshold
      ; crc_width
      ; crc_poly
      ; crc_init
      ; crc_reflect
      ; crc_complement
      ; stuff_threshold
      ; stuff_level
      ; wrap_bottom
      ; wrap_top
      ; period_fraction
      ; autopull_data
      ; manchester
      ; line_code
      ; route
      }
    =
    firmware.config
  in
  let right : Program_config.Shift_direction.t -> bool = function
    | Right -> true
    | Left -> false
  in
  (* a 32-bit CRC's polynomial and init each take two registers *)
  let low v = v land ((1 lsl Isa.data_bits) - 1) in
  let high v = v lsr Isa.data_bits in
  let config =
    List.map
      [ "side_set_pindirs", side_set_pindirs
      ; "capture_rising", capture_rising
      ; "in_shift_right", right in_shift
      ; "out_shift_right", right out_shift
      ; "autopush", autopush
      ; "autopull", autopull
      ; "crc_reflect", crc_reflect
      ; "crc_complement", crc_complement
      ; "stuff_level", stuff_level
      ; "autopull_data", autopull_data
      ; "manchester", manchester
      ; "line_code", line_code
      ; "route", route
      ]
      ~f:(fun (name, flag) -> name, Bool.to_int flag)
    @ [ "side_set_count", side_set_count
      ; "side_set_base", side_set_base
      ; "in_base", in_base
      ; "in_count", in_count
      ; "out_base", out_base
      ; "out_count", out_count
      ; "set_base", set_base
      ; "set_count", set_count
      ; "jmp_pin", jmp_pin
      ; "capture_pin", capture_pin
      ; "push_threshold", push_threshold
      ; "pull_threshold", pull_threshold
      ; "crc_width", crc_width
      ; "crc_poly", low crc_poly
      ; "crc_poly_high", high crc_poly
      ; "crc_init", low crc_init
      ; "crc_init_high", high crc_init
      ; "stuff_threshold", stuff_threshold
      ; "wrap_bottom", wrap_bottom
      ; "wrap_top", wrap_top
      ; "period_fraction", period_fraction
      ]
  in
  let { Predicate.Certificate.latency; jitter; sampling; _ } = firmware.certificate in
  let sampling =
    match sampling with
    | Waits _ -> []
    | Polls { min_run; unseen_before_verdict } ->
      [ "min_run", min_run; "unseen_before_verdict", unseen_before_verdict ]
  in
  config
  @ [ "latency", latency; "jitter", jitter ]
  @ sampling
  @ Option.value_map firmware.budget_from_host ~default:[] ~f:(fun budget ->
    [ "budget_from_host", budget ])
  |> List.map ~f:(fun (name, value) -> [%string "%{name} %{value#Int}"])
  |> String.concat_lines
;;

let predicate_command =
  Command.basic
    ~summary:"Compile a predicate over pin events to firmware and print its source"
    ~readme:(fun () ->
      "As in \"pin 0 falls while pin 1 is high\" or \"pin 2 stops moving\". The \
       certificate goes to stderr, with the config and host budget it depends on, and \
       whether the chip's load check would start the firmware, as for assemble. A \
       latency the code cannot meet is refused with the cycles it is short by, and exits \
       1.")
    [%map_open.Command
      let text = anon ("PREDICATE" %: string)
      and latency =
        flag "-latency" (required int) ~doc:"N cycles from the event to the verdict"
      and verdict_pin =
        flag "-verdict-pin" (optional int) ~doc:"N the pin that pulses (default OUT0)"
      and settings =
        flag
          "-settings"
          (optional string)
          ~doc:"FILE write the config, host budget and window there, one per line"
      in
      fun () ->
        match
          Or_error.bind
            (Predicate.of_string text)
            ~f:(Predicate.compile ?verdict_pin ~latency)
        with
        | Ok firmware ->
          print_string firmware.source;
          Option.iter settings ~f:(fun file ->
            Out_channel.write_all file ~data:(predicate_settings firmware));
          eprint_s
            [%message
              ""
                ~certificate:(firmware.certificate : Predicate.Certificate.t)
                ~budget_from_host:(firmware.budget_from_host : int option)
                ~config:(firmware.config : Program_config.t)];
          (match
             Timed_program.check
               ?period:firmware.budget_from_host
               ~config:firmware.config
               firmware.source
           with
           | Ok timed ->
             eprintf "%s\n" (Chip_verdict.to_string (Chip_verdict.of_timed timed))
           | Error { error; _ } ->
             raise_s
               [%message "BUG: the kernel refuses compiled firmware" (error : Error.t)])
        | Error e ->
          eprintf "%s\n" (Error.to_string_hum e);
          exit 1]
;;

let () =
  Command_unix.run
    ~version:Version.t
    ~build_info:("OCaml " ^ Stdlib.Sys.ocaml_version)
    (Command.group
       ~summary:""
       [ "engine", engine_rtl_command
       ; "engines", engines_rtl_command
       ; "top", top_rtl_command
       ; "provenance", provenance_command
       ; "memory", memory_rtl_command
       ; "kernel", kernel_rtl_command
       ; "kernel-gates", kernel_gates_command
       ; "check-gates", check_gates_command
       ; "osr", osr_rtl_command
       ; "manchester-rx", manchester_rx_rtl_command
       ; "usb-rx", usb_rx_rtl_command
       ; "line-stuff", line_stuff_rtl_command
       ; "frame-rx", frame_rx_rtl_command
       ; "kernel-accepts", kernel_accepts_rtl_command
       ; "load-check-step", load_check_step_rtl_command
       ; "assemble", assemble_command
       ; "run", run_command
       ; "self-check", self_check_command
       ; "predicate", predicate_command
       ; "new-protocol", New_protocol.command
       ; "lab", Lab.command
       ; "learn", Learn_protocol.command
       ])
;;
