open! Core
open! Hardcaml
open! Hardcaml_verify
open Protocol_emulator

(* [Comb_gates] with each product built once, so the kernel's product of a slope and the
   value [set x] loads shares gates with the proof's product of the same two vectors. SAT
   can't see that two separate multipliers agree. *)
module G = struct
  include Comb_gates

  let products = Hashtbl.create (module String)

  let ( *+ ) a b =
    let key =
      List.map [ a; b ] ~f:(fun bits ->
        List.map bits ~f:(fun bit -> Basic_gates.Uid.to_string (Basic_gates.uid bit))
        |> String.concat ~sep:" ")
      |> String.concat ~sep:" * "
    in
    Hashtbl.find_or_add products key ~default:(fun () -> Comb_gates.( *+ ) a b)
  ;;
end

module K = Kernel.Make (G)
module Decoder = Decoder.Make (G)
module Opcode = Isa.Opcode.Make_comb (G)
module Wait_source = Isa.Wait_source.Make_comb (G)
module Jmp_cond = Isa.Jmp_cond.Make_comb (G)
module Set_dest = Isa.Set_dest.Make_comb (G)

let row_input name =
  Kernel.Row.map2 Kernel.Row.port_names Kernel.Row.port_widths ~f:(fun field width ->
    G.input (name ^ "_" ^ field) width)
;;

let all (h : _ Kernel.Holds.t) = Kernel.Holds.to_list h |> G.reduce ~f:G.( &: )

let all_but_offset_and_edges (h : _ Kernel.Holds.t) =
  all { h with offset = G.vdd; edge_a = G.vdd; edge_b = G.vdd }
;;

(* Proves that an accepted row maps into its successors and meets its deadline, in claims
   SAT finds easier apart: [bounds] (the core stays inside the next row's bounds and a
   deadline wait in time), [offset], and per pin that each edge it may make is spaced.
   That the edge bounds carry to the next row is too much for SAT: pair_step.sby. *)
type claims =
  { cases : G.t list
  ; bounds : G.t
  ; offset : G.t
  ; spaced_a : G.t
  ; spaced_b : G.t
  }

let spacing_input name =
  Kernel.Spaced.map2
    Kernel.Spaced.port_names
    Kernel.Spaced.port_widths
    ~f:(fun field width -> G.input (name ^ "_" ^ field) width)
;;

let edge_input name =
  Kernel.Edge.map2 Kernel.Edge.port_names Kernel.Edge.port_widths ~f:(fun field width ->
    G.input (name ^ "_" ^ field) width)
;;

(* The kernel accepts under the single-edge assumption that [single_edge] sets. The step
   uses [step_edge] of that, and the kernel checks the spacing [check_spacing] makes of
   the step's edge. *)
let accepted_rows_hold ?(check_spacing = Fn.id) ~step_edge () =
  let side_set_count = G.input "side_set_count" 2 in
  let fraction = G.input "fraction" 1 in
  let loaded =
    { Kernel.Loaded.valid = G.input "loads_period" 1
    ; value = G.input "loaded_period" Isa.data_bits
    ; floor = G.input "floor" 1
    }
  in
  let capture =
    { Kernel.Capture.pin = G.input "capture_pin" Isa.Field.wait_index.width
    ; rising = G.input "capture_rising" 1
    ; single_edge = G.input "single_edge" 1
    }
  in
  let spacing = spacing_input "spacing" in
  let word = G.input "word" Isa.data_bits in
  let phase = G.input "phase" Isa.timer_bits in
  let period = G.input "period" Isa.data_bits in
  let x = G.input "x" Isa.data_bits in
  let y = G.input "y" Isa.data_bits in
  let arm = G.input "arm" Isa.timer_bits in
  let arm_known = G.input "arm_known" 1 in
  let captured = G.input "captured" 1 in
  let awaiting = G.input "awaiting" 1 in
  let a = edge_input "a" in
  let b = edge_input "b" in
  let carry = G.input "carry" 1 in
  let any name width = G.input ("any_" ^ name) width in
  let row = row_input "row" in
  let next = row_input "next" in
  let target = row_input "target" in
  let s =
    K.step
      ~side_set_count
      ~fraction
      ~loaded
      ~capture:{ capture with single_edge = step_edge capture.single_edge }
      ~spacing
      ~word
      ~phase
      ~period
      ~x
      ~y
      ~arm
      ~arm_known
      ~captured
      ~awaiting
      ~a
      ~b
      ~data_a:(G.input "data_a" 1)
      ~data_b:(G.input "data_b" 1)
  in
  let d = Decoder.decode ~side_set_count word in
  let is op = Opcode.is d.opcode op in
  let deadline = G.(is Wait &: Wait_source.is d.wait_source Deadline) in
  (* what the core holds at the next entry, by the step lemma. After [mov t, capture]
     that's only a range, from one cycle past the instruction up to the step *)
  let free_phase = any "phase" Isa.timer_bits in
  let cycles = G.(uresize d.delay ~width:Isa.timer_bits +:. 1) in
  let in_capture_range =
    G.(cycles +:. 1 <=: free_phase &: (free_phase <=: s.next_phase))
  in
  let phase' =
    G.(
      mux2
        s.bounded
        (s.next_phase -: uresize (carry &: s.may_carry) ~width:Isa.timer_bits)
        free_phase)
  in
  let known k v name = G.mux2 k v (any name Isa.data_bits) in
  let x' = known s.x_known s.next_x "x" in
  (* SAT can't follow a multiplication, so [offset] (the core's [phase - row.slope * x]
     modulo the timer), [next_offset] and [target_offset] are free inputs, constrained by
     axioms that hold of the true offsets and each stated only where the kernel needs it.
     The proof is sound only because they hold, which formal/offset_axioms.smt2 proves. *)
  let offset = G.input "offset" Isa.timer_bits in
  let next_offset = G.input "next_offset" Isa.timer_bits in
  let target_offset = G.input "target_offset" Isa.timer_bits in
  let set_x = G.(is Set &: Set_dest.is d.set_dest X) in
  let x_dec = G.(is Jmp &: Jmp_cond.is d.jmp_cond X_dec) in
  let steady = G.(s.bounded &: ~:deadline) in
  let moved = G.(offset +: (phase' -: phase)) in
  let axioms (r : _ Kernel.Row.t) r_offset =
    let same_slope = G.(r.slope ==: row.slope) in
    let set_value = G.uresize d.set_value ~width:(Isa.Field.set_value.width + 1) in
    G.(
      ~:set_x
      |: (r_offset ==: phase' -: sel_bottom (r.slope *+ set_value) ~width:Isa.timer_bits)
      &: (~:(steady &: s.x_known &: (x' ==: x) &: same_slope) |: (r_offset ==: moved))
      &: (~:(x_dec &: (x <>:. 0) &: (x' ==: x -:. 1) &: same_slope)
          |: (r_offset ==: moved +: row.slope)))
  in
  let period' = known s.period_known s.next_period "period" in
  let lies_in' r ~offset =
    K.within
      r
      ~spacing
      ~phase:phase'
      ~offset
      ~period:period'
      ~x:x'
      ~y:(known s.y_known s.next_y "y")
      ~arm:s.next_arm
      ~arm_known:s.next_arm_known
      ~captured:s.next_captured
      ~awaiting:s.next_awaiting
      ~a:s.next_a
      ~b:s.next_b
  in
  let arrives =
    Kernel.Holds.map2
      (lies_in' target ~offset:target_offset)
      (lies_in' next ~offset:next_offset)
      ~f:(fun target next ->
        G.(
          mux2
            (is Jmp)
            (mux2 s.taken_known (mux2 s.taken target next) (target &: next))
            next))
  in
  let conjuncts =
    K.conjuncts
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~spacing:(check_spacing spacing)
      ~word
      ~row
      ~next
      ~target
  in
  let inside =
    G.(
      all
        (K.within
           row
           ~spacing
           ~phase
           ~offset
           ~period
           ~x
           ~y
           ~arm
           ~arm_known
           ~captured
           ~awaiting
           ~a
           ~b)
      &: (~:x_dec |: (x <>:. 0) |: (offset ==: phase))
      &: (~:(s.capture_bounded) |: in_capture_range))
  in
  (* a run-time write under a floor leaves at least the loaded period, since the core's
     guard enforces it at each use *)
  let floored =
    G.(~:(~:(s.period_known) &: loaded.valid) |: (period' >=: loaded.value))
  in
  let hypothesis = G.(inside &: floored &: ~:(s.halts)) in
  (* jumps one condition at a time, ALU instructions one destination and operation at a
     time *)
  let cases =
    let values (field : Isa.Field.t) =
      List.init (1 lsl field.width) ~f:(fun v ->
        G.(Isa.Field.select (module G) field word ==:. v))
    in
    List.concat_map Isa.Opcode.Cases.all ~f:(fun op ->
      let parts =
        match op with
        | Jmp -> values Isa.Field.jmp_cond
        | Alu ->
          List.cartesian_product (values Isa.Field.alu_dest) (values Isa.Field.alu_op)
          |> List.map ~f:(fun (dest, op) -> G.(dest &: op))
        | Wait | In | Out | Mov | Set | Sys -> [ G.vdd ]
      in
      List.map parts ~f:(fun part -> G.(is op &: part)))
  in
  (* a halt has no next entry, but its side-set still moves the pins *)
  let spaced ~wide ~step = G.(~:(inside &: wide) |: step) in
  { cases
  ; bounds =
      G.(
        ~:(hypothesis
           &: conjuncts.in_time
           &: all_but_offset_and_edges conjuncts.next
           &: all_but_offset_and_edges conjuncts.target)
        |: (~:deadline
            |: (phase <=+ zero Isa.timer_bits)
            &: all_but_offset_and_edges arrives))
  ; offset =
      G.(
        ~:(hypothesis
           &: axioms next next_offset
           &: axioms target target_offset
           &: conjuncts.next.offset
           &: conjuncts.target.offset)
        |: arrives.offset)
  ; spaced_a = spaced ~wide:conjuncts.wide_a ~step:s.wide_a
  ; spaced_b = spaced ~wide:conjuncts.wide_b ~step:s.wide_b
  }
;;

let%expect_test "an accepted row maps into its successors and meets its deadline" =
  let { cases; bounds; offset; spaced_a; spaced_b } =
    accepted_rows_hold ~step_edge:Fn.id ()
  in
  Checked_unsat.prove "accepts => step stays in the rows" ~cases ~claim:bounds;
  Checked_unsat.prove "accepts => offset stays in the rows" ~cases ~claim:offset;
  Checked_unsat.prove "accepts => pin a's edges spaced" ~cases ~claim:spaced_a;
  Checked_unsat.prove "accepts => pin b's edges spaced" ~cases ~claim:spaced_b;
  [%expect
    {|
    (QED "accepts => step stays in the rows")
    (QED "accepts => offset stays in the rows")
    (QED "accepts => pin a's edges spaced")
    (QED "accepts => pin b's edges spaced")
    |}]
;;

(* [fall_through] is the tightest row the kernel allows for the next pc. Take a row with
   no slope and a full offset, as every row on the chip is, falling through to any row
   with a full offset and no spacing. Each bound the chip keeps holds exactly where the
   image lies inside it, and where that way isn't asked every conjunct holds. *)
let%expect_test "the fall-through image is the tightest next row" =
  let side_set_count = G.input "side_set_count" 2 in
  let fraction = G.input "fraction" 1 in
  let loaded =
    { Kernel.Loaded.valid = G.input "loads_period" 1
    ; value = G.input "loaded_period" Isa.data_bits
    ; floor = G.input "floor" 1
    }
  in
  let capture =
    { Kernel.Capture.pin = G.input "capture_pin" Isa.Field.wait_index.width
    ; rising = G.input "capture_rising" 1
    ; single_edge = G.input "single_edge" 1
    }
  in
  let word = G.input "word" Isa.data_bits in
  let row = row_input "row" in
  let next = row_input "next" in
  let fallen, falls =
    K.fall_through ~side_set_count ~fraction ~loaded ~capture ~word ~row
  in
  let holds =
    (K.conjuncts
       ~side_set_count
       ~fraction
       ~loaded
       ~capture
       ~spacing:K.no_spacing
       ~word
       ~row
       ~next
       ~target:(row_input "target"))
      .next
  in
  let inside lo hi ~image_lo ~image_hi ~signed =
    if signed
    then G.(lo <=+ image_lo &: (image_hi <=+ hi))
    else G.(lo <=: image_lo &: (image_hi <=: hi))
  in
  let contained =
    { holds with
      Kernel.Holds.phase =
        inside
          next.phase_lo
          next.phase_hi
          ~image_lo:fallen.phase_lo
          ~image_hi:fallen.phase_hi
          ~signed:true
    ; period =
        inside
          next.period_lo
          next.period_hi
          ~image_lo:fallen.period_lo
          ~image_hi:fallen.period_hi
          ~signed:false
    ; x =
        inside
          next.x_lo
          next.x_hi
          ~image_lo:fallen.x_lo
          ~image_hi:fallen.x_hi
          ~signed:false
    ; y =
        inside
          next.y_lo
          next.y_hi
          ~image_lo:fallen.y_lo
          ~image_hi:fallen.y_hi
          ~signed:false
    ; arm =
        inside
          next.arm_lo
          next.arm_hi
          ~image_lo:fallen.arm_lo
          ~image_hi:fallen.arm_hi
          ~signed:false
    ; captured = G.(~:(next.captured) |: fallen.captured)
    ; awaiting = G.(~:(next.awaiting) |: fallen.awaiting)
    }
  in
  let offset_full =
    G.(K.offset_is_full next &: K.offset_is_full row &: (row.slope ==:. 0))
  in
  let d = Decoder.decode ~side_set_count word in
  let cases =
    let values (field : Isa.Field.t) =
      List.init (1 lsl field.width) ~f:(fun v ->
        G.(Isa.Field.select (module G) field word ==:. v))
    in
    List.concat_map Isa.Opcode.Cases.all ~f:(fun op ->
      let parts =
        match op with
        | Jmp -> values Isa.Field.jmp_cond
        | Alu ->
          List.cartesian_product (values Isa.Field.alu_dest) (values Isa.Field.alu_op)
          |> List.map ~f:(fun (dest, op) -> G.(dest &: op))
        | Wait | In | Out | Mov | Set | Sys -> [ G.vdd ]
      in
      List.map parts ~f:(fun part -> G.(Opcode.is d.opcode op &: part)))
  in
  List.iter
    [ ("phase", fun (h : _ Kernel.Holds.t) -> h.phase)
    ; ("period", fun h -> h.period)
    ; ("x", fun h -> h.x)
    ; ("y", fun h -> h.y)
    ; ("arm", fun h -> h.arm)
    ; ("captured", fun h -> h.captured)
    ; ("awaiting", fun h -> h.awaiting)
    ]
    ~f:(fun (name, field) ->
      Checked_unsat.prove
        ("falling through, next " ^ name ^ " holds iff the image lies inside")
        ~cases
        ~claim:G.(~:falls |: ~:offset_full |: (field holds ==: field contained)));
  Checked_unsat.prove "a way not asked holds" ~cases ~claim:G.(falls |: all holds);
  [%expect
    {|
    (QED "falling through, next phase holds iff the image lies inside")
    (QED "falling through, next period holds iff the image lies inside")
    (QED "falling through, next x holds iff the image lies inside")
    (QED "falling through, next y holds iff the image lies inside")
    (QED "falling through, next arm holds iff the image lies inside")
    (QED "falling through, next captured holds iff the image lies inside")
    (QED "falling through, next awaiting holds iff the image lies inside")
    (QED "a way not asked holds")
    |}]
;;

(* [one_way] is [conjuncts] on the way [taken] picks, with the other way holding, plus
   [fall_through] where [taken] is low. The load checker does one way at a time with the
   image computed once, which amounts to the kernel's two. *)
let%expect_test "one way at a time is both ways" =
  let side_set_count = G.input "side_set_count" 2 in
  let fraction = G.input "fraction" 1 in
  let loaded =
    { Kernel.Loaded.valid = G.input "loads_period" 1
    ; value = G.input "loaded_period" Isa.data_bits
    ; floor = G.input "floor" 1
    }
  in
  let capture =
    { Kernel.Capture.pin = G.input "capture_pin" Isa.Field.wait_index.width
    ; rising = G.input "capture_rising" 1
    ; single_edge = G.input "single_edge" 1
    }
  in
  let word = G.input "word" Isa.data_bits in
  let row = row_input "row" in
  let s = row_input "s" in
  let taken = G.input "taken" 1 in
  let both =
    K.conjuncts
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~spacing:K.no_spacing
      ~word
      ~row
      ~next:s
      ~target:s
  in
  let fallen, falls =
    K.fall_through ~side_set_count ~fraction ~loaded ~capture ~word ~row
  in
  let same to_list a b = List.map2_exn (to_list a) (to_list b) ~f:G.( ==: ) in
  let conjuncts ~taken_by =
    let way, _, _ =
      K.one_way ~side_set_count ~fraction ~loaded ~capture ~word ~row ~taken:taken_by s
    in
    G.(
      mux2
        taken
        (all (Kernel.Holds.map2 way.target both.target ~f:( ==: )) &: all way.next)
        (all (Kernel.Holds.map2 way.next both.next ~f:( ==: ))
         &: all way.target
         &: (way.in_time ==: both.in_time)
         &: (way.wide_a ==: both.wide_a)
         &: (way.wide_b ==: both.wide_b)))
  in
  let _, way_fallen, way_falls =
    K.one_way ~side_set_count ~fraction ~loaded ~capture ~word ~row ~taken s
  in
  let falling =
    G.(
      taken
      |: (reduce ~f:( &: ) (same Kernel.Row.to_list way_fallen fallen)
          &: (way_falls ==: falls)))
  in
  let d = Decoder.decode ~side_set_count word in
  let cases = List.map Isa.Opcode.Cases.all ~f:(fun op -> Opcode.is d.opcode op) in
  Checked_unsat.prove
    "one way's conjuncts are that way's"
    ~cases
    ~claim:(conjuncts ~taken_by:taken);
  Checked_unsat.prove
    "falling through, one way's row is fall_through's"
    ~cases
    ~claim:falling;
  (* the full row bounds nothing, so the load checker skips a lookup of pc 0 *)
  let full_way, _, _ =
    K.one_way
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~word
      ~row
      ~taken
      (Kernel.Row.map
         (Kernel.Table.of_analyser []).(0)
         ~f:(fun bits -> G.of_constant (Bits.to_constant bits)))
  in
  Checked_unsat.prove
    "every conjunct on a way holds into the full row"
    ~cases
    ~claim:G.(all full_way.next &: all full_way.target);
  (* teeth: the other way's conjuncts in its place *)
  Checked_unsat.prove
    "the other way's conjuncts are this way's"
    ~show:[ "taken" ]
    ~cases
    ~claim:(conjuncts ~taken_by:G.(~:taken));
  [%expect
    {|
    (QED "one way's conjuncts are that way's")
    (QED "falling through, one way's row is fall_through's")
    (QED "every conjunct on a way holds into the full row")
    (counterexample "the other way's conjuncts are this way's"
     (model ((taken 0))))
    |}]
;;

(* The load checker reads a successor with no stored row as the empty row, though the walk
   later holds a real one there. So holding into [stand_in] must imply holding into any
   row the walk can hold (no slope, full offset). Gives the cases and claims for the next
   row and the target. *)
let holds_into_any_walked_row ~(stand_in : Bits.t Kernel.Row.t) =
  let side_set_count = G.input "side_set_count" 2 in
  let fraction = G.input "fraction" 1 in
  let loaded =
    { Kernel.Loaded.valid = G.input "loads_period" 1
    ; value = G.input "loaded_period" Isa.data_bits
    ; floor = G.input "floor" 1
    }
  in
  let capture =
    { Kernel.Capture.pin = G.input "capture_pin" Isa.Field.wait_index.width
    ; rising = G.input "capture_rising" 1
    ; single_edge = G.input "single_edge" 1
    }
  in
  let word = G.input "word" Isa.data_bits in
  let row = row_input "row" in
  let other = row_input "other" in
  let stand_in =
    Kernel.Row.map stand_in ~f:(fun bits -> G.of_constant (Bits.to_constant bits))
  in
  let conjuncts ~next ~target =
    K.conjuncts
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~spacing:K.no_spacing
      ~word
      ~row
      ~next
      ~target
  in
  let walked (r : _ Kernel.Row.t) = G.(K.offset_is_full r &: (r.slope ==:. 0)) in
  let d = Decoder.decode ~side_set_count word in
  let cases = List.map Isa.Opcode.Cases.all ~f:(fun op -> Opcode.is d.opcode op) in
  let into_stand_in = conjuncts ~next:stand_in ~target:stand_in in
  let into_other = conjuncts ~next:other ~target:other in
  let claim (holds : _ Kernel.Conjuncts.t -> _ Kernel.Holds.t) =
    G.(
      ~:(walked row &: walked other)
      |: ~:(all (holds into_stand_in))
      |: all (holds into_other))
  in
  cases, claim (fun c -> c.next), claim (fun c -> c.target)
;;

let%expect_test "what holds into the empty row holds into any row the walk holds" =
  let cases, next, target =
    holds_into_any_walked_row ~stand_in:(Kernel.Table.of_analyser []).(1)
  in
  Checked_unsat.prove
    "next: into the empty row implies into any walked row"
    ~cases
    ~claim:next;
  Checked_unsat.prove
    "target: into the empty row implies into any walked row"
    ~cases
    ~claim:target;
  [%expect
    {|
    (QED "next: into the empty row implies into any walked row")
    (QED "target: into the empty row implies into any walked row")
    |}]
;;

(* Teeth: swap in the row at pc 0, which bounds nothing. *)
let%expect_test "what holds into the full row need not hold into a walked row" =
  let cases, _, target =
    holds_into_any_walked_row ~stand_in:(Kernel.Table.of_analyser []).(0)
  in
  Checked_unsat.prove
    "target: into the full row implies into any walked row"
    ~show:[ "word" ]
    ~cases
    ~claim:target;
  [%expect
    {|
    (counterexample "target: into the full row implies into any walked row"
     (model ((word 0000000000000000))))
    |}]
;;

(* Teeth for the single-edge assumption. A row the kernel accepts under it need not hold
   for a core whose capture pin may make a second edge (the step without the assumption).
   Any counterexample has the kernel assuming one edge while the core awaits it. *)
let%expect_test "the rows hold only under the single-edge assumption" =
  let { cases; bounds; _ } = accepted_rows_hold ~step_edge:(Fn.const G.gnd) () in
  Checked_unsat.prove
    "accepts => step stays in the rows, with a second edge"
    ~show:[ "single_edge"; "awaiting" ]
    ~cases
    ~claim:bounds;
  [%expect
    {|
    (counterexample "accepts => step stays in the rows, with a second edge"
     (model ((awaiting 1) (single_edge 1))))
    |}]
;;

(* Teeth for the spacing: a row accepted with no spacing to keep need not keep the step's. *)
let%expect_test "an edge is spaced only where the kernel checks the spacing" =
  let { cases; spaced_a; _ } =
    accepted_rows_hold ~check_spacing:(Fn.const K.no_spacing) ~step_edge:Fn.id ()
  in
  Checked_unsat.prove
    "accepts with no spacing => pin a's edges spaced"
    ~show:[ "spacing_valid" ]
    ~cases
    ~claim:spaced_a;
  [%expect
    {|
    (counterexample "accepts with no spacing => pin a's edges spaced"
     (model ((spacing_valid 1))))
    |}]
;;

let assemble (c : Certified.t) =
  let program = Asm.assemble c.source |> ok_exn in
  program, Asm.Program.configure program c.config
;;

(* The kernel on the analyser's rows, using [at_pc_0] for the row at pc 0 and, given a
   [spacing], the edge bounds [Kernel.Table.with_edges] adds. *)
let check ?(at_pc_0 = Fn.id) ?spacing (c : Certified.t) =
  let program, config = assemble c in
  let single_capture_edge = c.single_capture_edge in
  let words = Asm.Program.words program |> ok_exn in
  let rows =
    Analyser.analyse ?period:c.period ~single_capture_edge ~config program.instructions
  in
  let table =
    Option.value_map spacing ~default:(Kernel.Table.of_analyser rows) ~f:(fun spec ->
      Kernel.Table.with_edges
        ~single_capture_edge
        (Kernel.Table.of_analyser rows)
        ~config
        ~spacing:(Kernel.Spacing.of_spec config spec)
        ~words)
  in
  table.(0) <- at_pc_0 table.(0);
  Kernel.check ?period:c.period ~single_capture_edge ?spacing ~config ~words table
;;

let%expect_test "the kernel on the firmware library, from the analyser's rows" =
  List.iter Library.certified ~f:(fun (c : Certified.t) ->
    let verdict = check c in
    print_s [%message c.name (verdict : unit Or_error.t)]);
  [%expect
    {|
    (uart_tx (verdict (Ok ())))
    (uart_tx16 (verdict (Ok ())))
    (uart_tx_host_rate (verdict (Ok ())))
    (uart_rx (verdict (Ok ())))
    (uart_rx_host_rate (verdict (Ok ())))
    (spi_master (verdict (Ok ())))
    (spi_slave (verdict (Ok ())))
    (i2c_master (verdict (Ok ())))
    (i2c_slave (verdict (Ok ())))
    (i2c_logger (verdict (Ok ())))
    (i2c_master_standard (verdict (Ok ())))
    (i2c_master_fast (verdict (Ok ())))
    (i2c_master_standard_asym (verdict (Ok ())))
    (i2c_master_fast_asym (verdict (Ok ())))
    (i2c_controller_wire (verdict (Ok ())))
    (i2c_target_wire (verdict (Ok ())))
    (usb_tx (verdict (Ok ())))
    (usb_rx (verdict (Ok ())))
    (usb_device (verdict (Ok ())))
    (edge_meter (verdict (Ok ())))
    (ws2812 (verdict (Ok ())))
    (ws2812_standard (verdict (Ok ())))
    (ethernet (verdict (Ok ())))
    (one_wire (verdict (Ok ())))
    (ps2 (verdict (Ok ())))
    (jtag (verdict (Ok ())))
    (can (verdict (Ok ())))
    (dshot600 (verdict (Ok ())))
    (sent (verdict (Ok ())))
    (cec (verdict (Ok ())))
    (spi_cs_mode0 (verdict (Ok ())))
    (spi_cs_mode1 (verdict (Ok ())))
    (spi_cs_mode2 (verdict (Ok ())))
    (spi_cs_mode3 (verdict (Ok ())))
    (spi_cs_mode0_default_pins (verdict (Ok ())))
    (spi_cs_mode1_default_pins (verdict (Ok ())))
    (spi_cs_mode2_default_pins (verdict (Ok ())))
    (spi_cs_mode3_default_pins (verdict (Ok ())))
    (spi_target_mode0 (verdict (Ok ())))
    (spi_target_mode1 (verdict (Ok ())))
    (spi_target_mode2 (verdict (Ok ())))
    (spi_target_mode3 (verdict (Ok ())))
    (spi_target_fast_mode0 (verdict (Ok ())))
    (spi_target_fast_mode1 (verdict (Ok ())))
    (spi_target_fast_mode2 (verdict (Ok ())))
    (spi_target_fast_mode3 (verdict (Ok ())))
    (swd (verdict (Ok ())))
    (table (verdict (Ok ())))
    (table_open_drain (verdict (Ok ())))
    (nec_tx (verdict (Ok ())))
    (nec_rx (verdict (Ok ())))
    (snorble (verdict (Ok ())))
    (plinkoo (verdict (Ok ())))
    (microwire (verdict (Ok ())))
    (ir_rc6 (verdict (Ok ())))
    (caliper (verdict (Ok ())))
    (xy2_100 (verdict (Ok ())))
    (lfast (verdict (Ok ())))
    (tdm_audio (verdict (Ok ())))
    (usb_fs_device (verdict (Ok ())))
    (dali (verdict (Ok ())))
    (lin (verdict (Ok ())))
    (spdif (verdict (Ok ())))
    (usb_power_delivery (verdict (Ok ())))
    (dmx512 (verdict (Ok ())))
    (wiegand (verdict (Ok ())))
    (swd_blind (verdict (Ok ())))
    (ir_nec (verdict (Ok ())))
    (tlc5620 (verdict (Ok ())))
    (modbus_rtu (verdict (Ok ())))
    (avr_isp (verdict (Ok ())))
    (midi (verdict (Ok ())))
    |}]
;;

(* the fewest whole cycles at [clock_mhz] that last at least [ns] *)
let cycles_at ~clock_mhz ns = ((ns * clock_mhz) + 999) / 1000
let cycles = cycles_at ~clock_mhz:50

(* UM10204's master [timings] in cycles at [clock_mhz], as a spacing on i2c_master's pins.
   SCL is [a] and SDA is [b], each as its pindirs bit (1 pulls the line low). tBUF holds
   SDA high before any START, repeated ones too, which UM10204 doesn't require. fSCL is
   two edges back, so it isn't a spacing. *)
let i2c_spacing ~clock_mhz timings =
  let limit name = cycles_at ~clock_mhz (I2c_timing.min_ns timings name) in
  { Kernel.Spacing.Spec.a = I2c.scl
  ; b = I2c.sda
  ; dirs = true
  ; hold_a = (fun ~own ~other:_ -> limit (if own then "tLOW" else "tHIGH"))
  ; apart_a = (fun ~own ~other:_ -> limit (if own then "tSU;DAT" else "tHD;STA"))
  ; hold_b = (fun ~own ~other -> if (not own) && not other then limit "tBUF" else 0)
  ; apart_b =
      (fun ~own ~other ->
        if other then 0 else limit (if own then "tSU;STO" else "tSU;STA"))
  }
;;

let fast_mode_plus = i2c_spacing ~clock_mhz:50 I2c_timing.fast_mode_plus

(* Cut the SCL low before a repeated START short, or make the quarter one cycle short (SCL
   low 24 cycles against Fm+'s 25). Each keeps every deadline, and the kernel refuses each
   once it spaces the edges. *)
let%expect_test "i2c_master keeps Fast-mode Plus spacing, and a short SCL low is refused" =
  let c = Library.find_certified_exn "i2c_master" in
  let short_low =
    { c with
      name = "i2c_master_short_low"
    ; source =
        String.substr_replace_first
          c.source
          ~pattern:"release SDA\n    wait t+ side 1\n"
          ~with_:"release SDA\n"
    }
  in
  let short_quarter =
    { c with name = "i2c_master_quarter_12"; source = I2c.master ~quarter:12 }
  in
  List.iter [ c; short_low; short_quarter ] ~f:(fun c ->
    print_s
      [%message
        c.name
          ~deadlines:(check c : unit Or_error.t)
          ~spaced:(check ~spacing:fast_mode_plus c : unit Or_error.t)]);
  [%expect
    {|
    (i2c_master (deadlines (Ok ())) (spaced (Ok ())))
    (i2c_master_short_low (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects" (rejected (((pc 40) (fails ("a spaced")))))))))
    (i2c_master_quarter_12 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 9) (fails ("a spaced"))) ((pc 36) (fails ("a spaced")))
          ((pc 43) (fails ("b spaced"))) ((pc 45) (fails ("a spaced")))
          ((pc 54) (fails ("a spaced"))) ((pc 62) (fails ("a spaced")))
          ((pc 72) (fails ("a spaced"))) ((pc 83) (fails ("a spaced")))
          ((pc 94) (fails ("a spaced"))) ((pc 96) (fails ("b spaced")))))))))
    |}]
;;

(* Cutting the bus clear's SCL low to a quarter keeps every deadline, and the kernel
   refuses it once it spaces the edges. At 6 MHz a quarter of 29 (test_i2c.ml) is refused
   only at pc 47, the SCL fall for a host word with no START: the SDA edge before it is a
   STOP behind the host wait, past the kernel's bound. 28 misses tSU;STA too. *)
let%expect_test "i2c_master's bus clear is spaced, and a short pulse is refused" =
  let c = Library.find_certified_exn "i2c_master" in
  let short_pulse =
    { c with
      name = "i2c_master_short_pulse"
    ; source =
        String.substr_replace_first
          c.source
          ~pattern:"; SCL low\n    wait t+ side 1\n"
          ~with_:"; SCL low\n"
    }
  in
  let quarter n =
    { c with
      name = [%string "i2c_master_quarter_%{n#Int}"]
    ; source = I2c.master ~quarter:n
    }
  in
  let standard_mode = i2c_spacing ~clock_mhz:6 I2c_timing.standard_mode in
  List.iter
    [ "Fm+", c, fast_mode_plus
    ; "Fm+", short_pulse, fast_mode_plus
    ; "Sm at 6 MHz", quarter 29, standard_mode
    ; "Sm at 6 MHz", quarter 28, standard_mode
    ]
    ~f:(fun (mode, c, spacing) ->
      print_s
        [%message
          c.name
            mode
            ~deadlines:(check c : unit Or_error.t)
            ~spaced:(check ~spacing c : unit Or_error.t)]);
  [%expect
    {|
    (i2c_master Fm+ (deadlines (Ok ())) (spaced (Ok ())))
    (i2c_master_short_pulse Fm+ (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects" (rejected (((pc 8) (fails ("a spaced")))))))))
    (i2c_master_quarter_29 "Sm at 6 MHz" (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects" (rejected (((pc 47) (fails ("a spaced")))))))))
    (i2c_master_quarter_28 "Sm at 6 MHz" (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 43) (fails ("b spaced"))) ((pc 47) (fails ("a spaced")))))))))
    |}]
;;

(* The kernel's bound matches i2c_master's exact widths: SCL low for two quarters (26
   cycles), and SCL high for a quarter (13) before SDA moves for a repeated START or a
   STOP. One cycle more of either is refused. *)
let%expect_test "the spacing i2c_master passes is its own, to the cycle" =
  let c = Library.find_certified_exn "i2c_master" in
  let low n =
    { fast_mode_plus with hold_a = (fun ~own ~other:_ -> if own then n else 13) }
  in
  let before_sda n =
    { fast_mode_plus with apart_b = (fun ~own:_ ~other -> if other then 0 else n) }
  in
  List.iter
    [ "tLOW", 26, low 26
    ; "tLOW", 27, low 27
    ; "tSU;STA, tSU;STO", 13, before_sda 13
    ; "tSU;STA, tSU;STO", 14, before_sda 14
    ]
    ~f:(fun (timing, cycles, spacing) ->
      print_s [%message timing (cycles : int) ~_:(check ~spacing c : unit Or_error.t)]);
  [%expect
    {|
    (tLOW (cycles 26) (Ok ()))
    (tLOW (cycles 27)
     (Error
      ("rows the kernel rejects"
       (rejected
        (((pc 9) (fails ("a spaced"))) ((pc 54) (fails ("a spaced")))
         ((pc 62) (fails ("a spaced"))) ((pc 72) (fails ("a spaced")))
         ((pc 83) (fails ("a spaced"))) ((pc 94) (fails ("a spaced"))))))))
    ("tSU;STA, tSU;STO" (cycles 13) (Ok ()))
    ("tSU;STA, tSU;STO" (cycles 14)
     (Error
      ("rows the kernel rejects"
       (rejected (((pc 43) (fails ("b spaced"))) ((pc 96) (fails ("b spaced"))))))))
    |}]
;;

(* Library firmware where the host loads [period], named after it. *)
let at_period name period =
  let c = Library.find_certified_exn name in
  { c with name = [%string "%{name}_%{period#Int}"]; period = Some period }
;;

(* A spacing that holds [pin] for at least [at0] cycles at bit 0 and [at1] at bit 1 (as
   its pindirs bit if [dirs]). [b] is the next pin, which the firmware leaves alone. *)
let holding ~pin ~dirs ~at0 ~at1 =
  { Kernel.Spacing.Spec.a = pin
  ; b = pin + 1
  ; dirs
  ; hold_a = (fun ~own ~other:_ -> if own then at1 else at0)
  ; apart_a = (fun ~own:_ ~other:_ -> 0)
  ; hold_b = (fun ~own:_ ~other:_ -> 0)
  ; apart_b = (fun ~own:_ ~other:_ -> 0)
  }
;;

(* MIDI 1.0: 31.25 kbaud +-1%, so a bit is at least 50 MHz / 31562.5, 1584.2 cycles *)
let midi_bit = Float.iround_up_exn (50e6 /. (31_250. *. 1.01))

let uart_bits bit =
  holding ~pin:Program_config.default.set_base ~dirs:false ~at0:bit ~at1:bit
;;

(* Bosch CAN 2.0: 125 kbit/s with an oscillator at most 1.58% fast, so bits of 393.8
   cycles *)
let can_bit = Float.iround_up_exn (400. /. 1.0158)
let can_bits bit = holding ~pin:Can.tx_pin ~dirs:false ~at0:bit ~at1:bit

(* IBM PS/2: CLK low for 30 us or more (T4), DATA moving 5 us or more after CLK rises (T2)
   and before it falls (T1). CLK high (T3) is left out: the kernel can't see how long the
   host holds CLK low to ask to send, and the first fall comes a quarter after. Each is
   the standard's unless given. *)
let ps2 ?(clock_low = cycles 30_000) ?(t1 = cycles 5_000) ?(t2 = cycles 5_000) () =
  { Kernel.Spacing.Spec.a = Ps2.clock_pin
  ; b = Ps2.data_pin
  ; dirs = true
  ; hold_a = (fun ~own ~other:_ -> if own then clock_low else 0)
  ; apart_a = (fun ~own ~other:_ -> if own then 0 else t1)
  ; hold_b = (fun ~own:_ ~other:_ -> 0)
  ; apart_b = (fun ~own:_ ~other -> if other then 0 else t2)
  }
;;

(* DS18B20: a write-1 low (tLOW1) and the recovery high (tREC), each at least 1 us unless
   given *)
let one_wire ?(low = cycles 1_000) ?(recovery = cycles 1_000) () =
  holding ~pin:One_wire.pin ~dirs:true ~at0:recovery ~at1:low
;;

(* WS2812B: T0H 400 ns and T1L 450 ns, each +-150 ns, so highs of 250 ns or more and lows
   of 300, unless given. T1H's 650 ns and T0L's 700 are left out, since the spacing bounds
   every high and low, not the bit it carries. *)
let ws2812 ?(low = cycles 300) ?(high = cycles 250) () =
  holding ~pin:Ws2812.pin ~dirs:false ~at0:low ~at1:high
;;

(* ws2812 with [third] cycles per third and [Ws2812.standard]'s tail. The standard's third
   is 20. The library uses 6, a T0H of 120 ns, which no WS2812B accepts. *)
let ws2812_at third =
  { (Library.find_certified_exn "ws2812") with
    name = [%string "ws2812_third_%{third#Int}"]
  ; source = Ws2812.firmware ~third ~tail:2
  }
;;

(* At its standard's rate, each firmware keeps the minimum widths above. One cycle outside
   them it still keeps every deadline, and the kernel refuses it. *)
let%expect_test "a standard's least widths are kept, and one cycle outside is refused" =
  List.iter
    [ ( uart_bits midi_bit
      , at_period "uart_tx_host_rate" 1600
      , at_period "uart_tx_host_rate" 1584 )
    ; can_bits can_bit, at_period "can" 400, at_period "can" 393
    ; ps2 (), at_period "ps2" 1000, at_period "ps2" 749
    ; one_wire (), at_period "one_wire" 300, at_period "one_wire" 49
    ; ws2812 (), ws2812_at 20, ws2812_at 12
    ]
    ~f:(fun (spacing, firmware, outside) ->
      List.iter [ firmware; outside ] ~f:(fun (c : Certified.t) ->
        print_s
          [%message
            c.name
              ~deadlines:(check c : unit Or_error.t)
              ~spaced:(check ~spacing c : unit Or_error.t)]));
  [%expect
    {|
    (uart_tx_host_rate_1600 (deadlines (Ok ())) (spaced (Ok ())))
    (uart_tx_host_rate_1584 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 11) (fails ("a spaced"))) ((pc 14) (fails ("a spaced")))))))))
    (can_400 (deadlines (Ok ())) (spaced (Ok ())))
    (can_393 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 19) (fails ("a spaced"))) ((pc 23) (fails ("a spaced")))
          ((pc 29) (fails ("a spaced"))) ((pc 37) (fails ("a spaced")))
          ((pc 41) (fails ("a spaced"))) ((pc 47) (fails ("a spaced")))
          ((pc 51) (fails ("a spaced")))))))))
    (ps2_1000 (deadlines (Ok ())) (spaced (Ok ())))
    (ps2_749 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 18) (fails ("a spaced"))) ((pc 27) (fails ("a spaced")))
          ((pc 59) (fails ("a spaced")))))))))
    (one_wire_300 (deadlines (Ok ())) (spaced (Ok ())))
    (one_wire_49 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 11) (fails ("a spaced"))) ((pc 14) (fails ("a spaced")))))))))
    (ws2812_third_20 (deadlines (Ok ())) (spaced (Ok ())))
    (ws2812_third_12 (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects"
        (rejected
         (((pc 19) (fails ("a spaced"))) ((pc 21) (fails ("a spaced")))))))))
    |}]
;;

(* The most cycles the kernel accepts for each width at the standard's rate. One more is
   refused. PS/2's T1 binds at the acknowledge (pc 24), one cycle under the 998 the
   emulator measures between a sent bit and its fall. *)
let%expect_test "the kernel's bound on each width, to the cycle" =
  List.concat_map
    [ "MIDI bit", at_period "uart_tx_host_rate" 1600, 1600, uart_bits
    ; "CAN bit", at_period "can" 400, 400, can_bits
    ; ("PS/2 CLK low", at_period "ps2" 1000, 2000, fun clock_low -> ps2 ~clock_low ())
    ; ("PS/2 T1", at_period "ps2" 1000, 997, fun t1 -> ps2 ~t1 ())
    ; ("PS/2 T2", at_period "ps2" 1000, 1000, fun t2 -> ps2 ~t2 ())
    ; ("1-Wire tLOW1", at_period "one_wire" 300, 300, fun low -> one_wire ~low ())
    ; ("1-Wire tREC", at_period "one_wire" 300, 300, fun recovery -> one_wire ~recovery ())
    ; ("WS2812 T0H", ws2812_at 20, 20, fun high -> ws2812 ~high ())
    ; ("WS2812 T1L", ws2812_at 20, 22, fun low -> ws2812 ~low ())
    ]
    ~f:(fun (timing, c, own, spacing) ->
      List.map [ own; own + 1 ] ~f:(fun cycles -> timing, c, cycles, spacing cycles))
  |> List.iter ~f:(fun (timing, c, cycles, spacing) ->
    print_s [%message timing (cycles : int) ~_:(check ~spacing c : unit Or_error.t)]);
  [%expect
    {|
    ("MIDI bit" (cycles 1600) (Ok ()))
    ("MIDI bit" (cycles 1601)
     (Error
      ("rows the kernel rejects"
       (rejected (((pc 11) (fails ("a spaced"))) ((pc 14) (fails ("a spaced"))))))))
    ("CAN bit" (cycles 400) (Ok ()))
    ("CAN bit" (cycles 401)
     (Error
      ("rows the kernel rejects"
       (rejected
        (((pc 19) (fails ("a spaced"))) ((pc 23) (fails ("a spaced")))
         ((pc 29) (fails ("a spaced"))) ((pc 37) (fails ("a spaced")))
         ((pc 41) (fails ("a spaced"))) ((pc 47) (fails ("a spaced")))
         ((pc 51) (fails ("a spaced"))))))))
    ("PS/2 CLK low" (cycles 2000) (Ok ()))
    ("PS/2 CLK low" (cycles 2001)
     (Error
      ("rows the kernel rejects"
       (rejected
        (((pc 18) (fails ("a spaced"))) ((pc 27) (fails ("a spaced")))
         ((pc 59) (fails ("a spaced"))))))))
    ("PS/2 T1" (cycles 997) (Ok ()))
    ("PS/2 T1" (cycles 998)
     (Error
      ("rows the kernel rejects" (rejected (((pc 24) (fails ("a spaced"))))))))
    ("PS/2 T2" (cycles 1000) (Ok ()))
    ("PS/2 T2" (cycles 1001)
     (Error
      ("rows the kernel rejects" (rejected (((pc 29) (fails ("b spaced"))))))))
    ("1-Wire tLOW1" (cycles 300) (Ok ()))
    ("1-Wire tLOW1" (cycles 301)
     (Error
      ("rows the kernel rejects" (rejected (((pc 14) (fails ("a spaced"))))))))
    ("1-Wire tREC" (cycles 300) (Ok ()))
    ("1-Wire tREC" (cycles 301)
     (Error
      ("rows the kernel rejects" (rejected (((pc 11) (fails ("a spaced"))))))))
    ("WS2812 T0H" (cycles 20) (Ok ()))
    ("WS2812 T0H" (cycles 21)
     (Error
      ("rows the kernel rejects" (rejected (((pc 21) (fails ("a spaced"))))))))
    ("WS2812 T1L" (cycles 22) (Ok ()))
    ("WS2812 T1L" (cycles 23)
     (Error
      ("rows the kernel rejects" (rejected (((pc 19) (fails ("a spaced"))))))))
    |}]
;;

(* Without its wait the stop bit lasts 7 cycles when the host has the next byte ready. The
   kernel takes a high of 7 and refuses 8, which also fails MIDI's bit. *)
let%expect_test "a MIDI stop bit cut short is refused" =
  let c = at_period "uart_tx_host_rate" 1600 in
  let short_stop =
    { c with
      name = "uart_tx_host_rate_short_stop"
    ; source = String.substr_replace_first c.source ~pattern:"    wait t\n" ~with_:""
    }
  in
  List.iter [ 7; 8 ] ~f:(fun high ->
    let spacing =
      holding ~pin:Program_config.default.set_base ~dirs:false ~at0:0 ~at1:high
    in
    print_s [%message (high : int) ~_:(check ~spacing short_stop : unit Or_error.t)]);
  print_s
    [%message
      short_stop.name
        ~deadlines:(check short_stop : unit Or_error.t)
        ~spaced:(check ~spacing:(uart_bits midi_bit) short_stop : unit Or_error.t)];
  [%expect
    {|
    ((high 7) (Ok ()))
    ((high 8)
     (Error
      ("rows the kernel rejects" (rejected (((pc 8) (fails ("a spaced"))))))))
    (uart_tx_host_rate_short_stop (deadlines (Ok ()))
     (spaced
      (Error
       ("rows the kernel rejects" (rejected (((pc 8) (fails ("a spaced")))))))))
    |}]
;;

(* With a spacing a run can also start with the pins at either level, so the row at pc 0
   must bound neither. *)
let%expect_test "with a spacing, the row at pc 0 bounds no pin" =
  let at_pc_0 (r : _ Kernel.Row.t) =
    { r with a = { r.a with at1 = { r.a.at1 with may = Bits.gnd } } }
  in
  let verdict =
    check (Library.find_certified_exn "i2c_master") ~at_pc_0 ~spacing:fast_mode_plus
  in
  print_s [%message (verdict : unit Or_error.t)];
  [%expect {| (verdict (Error "the row at pc 0 must be the full range")) |}]
;;

(* At reset the phase, offset, every register and the capture state can be anything, and
   the proof of [accepts] assumes the row at pc 0 holds for them. So [Kernel.check]
   refuses a table whose pc 0 row bounds any of them. Here that is uart_tx's table
   (accepted as is) with one bound added at pc 0. *)
let%expect_test "the row at pc 0 bounds nothing" =
  let c = Library.find_certified_exn "uart_tx" in
  let signed n = Bits.of_signed_int ~width:Isa.timer_bits n in
  let data n = Bits.of_unsigned_int ~width:Isa.data_bits n in
  List.iter
    [ "nothing", Fn.id
    ; ("phase", fun (r : _ Kernel.Row.t) -> { r with phase_hi = signed 0 })
    ; ( "offset"
      , fun r -> { r with slope = signed 1; offset_lo = signed 0; offset_hi = signed 0 }
      )
    ; ("period", fun r -> { r with period_hi = data 0 })
    ; ("x", fun r -> { r with x_hi = data 0 })
    ; ("y", fun r -> { r with y_hi = data 0 })
    ; ("arm", fun r -> { r with arm_hi = Bits.zero Isa.timer_bits })
    ; ("captured", fun r -> { r with captured = Bits.vdd })
    ; ("awaiting", fun r -> { r with awaiting = Bits.vdd })
    ]
    ~f:(fun (bound, at_pc_0) ->
      let verdict = check c ~at_pc_0 in
      print_s [%message bound (verdict : unit Or_error.t)]);
  [%expect
    {|
    (nothing (verdict (Ok ())))
    (phase (verdict (Error "the row at pc 0 must be the full range")))
    (offset (verdict (Error "the row at pc 0 must be the full range")))
    (period (verdict (Error "the row at pc 0 must be the full range")))
    (x (verdict (Error "the row at pc 0 must be the full range")))
    (y (verdict (Error "the row at pc 0 must be the full range")))
    (arm (verdict (Error "the row at pc 0 must be the full range")))
    (captured (verdict (Error "the row at pc 0 must be the full range")))
    (awaiting (verdict (Error "the row at pc 0 must be the full range")))
    |}]
;;

(* ws2812 with the reset gap's wait after the loop rather than in it. Each pass moves [t]
   23 cycles further ahead of [now], so the loop head's row has no phase bound short of
   the full range. Intervals can't show the wait is in time, but the offset can: phase
   less 23 times x stays constant round the loop, and x is zero at its exit. *)
let ws2812_waiting_after_gap =
  let c = Library.find_certified_exn "ws2812" in
  { c with
    name = "ws2812_waiting_after_gap"
  ; source =
      String.substr_replace_first
        c.source
        ~pattern:"wait t\n    jmp x--, gap"
        ~with_:"jmp x--, gap\n    wait t"
  }
;;

(* [ws2812_waiting_after_gap] with the last [add t, p] of its gap loop changed to
   [add t, x]. Each pass moves [t] ahead by a different amount, so neither the phase nor
   the phase less any multiple of x stays constant round the loop. *)
let gap_adding_x =
  { ws2812_waiting_after_gap with
    name = "gap_adding_x"
  ; source =
      String.substr_replace_first
        ws2812_waiting_after_gap.source
        ~pattern:"add t, p\n    jmp x--, gap"
        ~with_:"add t, x\n    jmp x--, gap"
  }
;;

let print_rejection (c : Certified.t) =
  match check c with
  | Ok () -> ()
  | Error _ ->
    if Table_query.some_table_passes c
    then
      print_s [%message c.name "some table passes, so the analyser's rows are at fault"]
    else print_s [%message c.name "no table passes"]
;;

let%expect_test "a rejection is the kernel's or the analyser's" =
  List.iter Library.certified ~f:print_rejection;
  [%expect {| |}];
  List.iter [ ws2812_waiting_after_gap; gap_adding_x ] ~f:print_rejection;
  [%expect {| (gap_adding_x "no table passes") |}]
;;

(* The analyser's rows are one table that passes, so the query must find a table for
   firmware the kernel accepts, including a receiver and a loaded period. *)
let%expect_test "some table passes for firmware the kernel accepts" =
  List.iter [ "uart_tx"; "uart_rx"; "ethernet"; "jtag" ] ~f:(fun name ->
    let passes = Table_query.some_table_passes (Library.find_certified_exn name) in
    print_s [%message name (passes : bool)]);
  [%expect
    {|
    (uart_tx (passes true))
    (uart_rx (passes true))
    (ethernet (passes true))
    (jtag (passes true))
    |}]
;;

(* Falling through [jmp x!=y] leaves x = y, so a later wait timed by x is in time even
   though x comes from the isr. *)
let%expect_test "the way through jmp x!=y knows x is y" =
  let c =
    { Certified.name = "x_is_y"
    ; source =
        {|
    start:
        mov t, now
        mov x, isr
        set y, 12
        jmp x!=y, start
        add t, x
        wait t
        jmp start
    |}
    ; config = Program_config.default
    ; period = None
    ; period_floor = None
    ; single_capture_edge = false
    ; no_wrap = false
    ; any_data = false
    }
  in
  let verdict = check c in
  let passes = Table_query.some_table_passes c in
  print_s [%message (verdict : unit Or_error.t) (passes : bool)];
  [%expect {| ((verdict (Ok ())) (passes true)) |}]
;;

(* The library's ws2812 waits inside its gap loop instead, holding the line low for the
   same 160 thirds with no need for the offset. [accepted] is the kernel's verdict on the
   analyser's rows. *)
let%expect_test "ws2812's gap loop needs an offset, or its wait moved into the loop" =
  List.iter
    [ ws2812_waiting_after_gap; Library.find_certified_exn "ws2812" ]
    ~f:(fun c ->
      let intervals = Table_query.some_table_passes ~offsets:false c in
      let offsets = Table_query.some_table_passes c in
      let accepted = Result.is_ok (check c) in
      print_s [%message c.name (intervals : bool) (offsets : bool) (accepted : bool)]);
  [%expect
    {|
    (ws2812_waiting_after_gap (intervals false) (offsets true) (accepted true))
    (ws2812 (intervals true) (offsets true) (accepted true))
    |}]
;;

(* spi_slave arming the capture once sck is high, so the falling edge it answers is the
   captured one. The single-edge assumption needs sck still high when the arm issues, two
   cycles after the wait for it to rise releases. *)
let spi_slave_captured =
  let c = Library.find_certified_exn "spi_slave" in
  { c with
    name = "spi_slave_captured"
  ; source =
      String.substr_replace_first
        c.source
        ~pattern:"in pins, 1\n"
        ~with_:"in pins, 1\n    capture_arm\n"
  ; config = { c.config with capture_pin = Spi.slave_sck_pin; capture_rising = false }
  ; single_capture_edge = true
  }
;;

(* the rows that write pins, as the jitter bound below counts them *)
let writes_pins (r : Analyser.Row.t) =
  Option.is_some r.flip
  || Option.is_some r.side_event
  ||
  match r.pin_event with
  | Some (Edge _) -> true
  | Some (Sample _) | None -> false
;;

module Reaction = struct
  type t =
    { pc : int
    ; at_most : int
    }
  [@@deriving sexp_of]

  (* the widest of [rows] (as held in [table]) that writes pins, has seen the captured
     edge and bounds the arm *)
  let of_rows rows ~(table : Kernel.Table.t) =
    let module Kernel_bits = Kernel.Make (Bits) in
    let arm_hi pc = Bits.to_unsigned_int table.(pc).arm_hi in
    List.filter_map rows ~f:(fun (r : Analyser.Row.t) ->
      let row = table.(r.pc) in
      Option.some_if
        (writes_pins r
         && Bits.to_bool Bits.(row.captured &: ~:(Kernel_bits.arm_is_full row)))
        r.pc)
    |> List.max_elt ~compare:(Comparable.lift Int.compare ~f:arm_hi)
    |> Option.map ~f:(fun pc -> { pc; at_most = arm_hi pc })
  ;;
end

let reaction (c : Certified.t) =
  let program, config = assemble c in
  let rows =
    Analyser.analyse
      ?period:c.period
      ~single_capture_edge:c.single_capture_edge
      ~config
      program.instructions
  in
  Reaction.of_rows rows ~table:(Kernel.Table.of_analyser rows) |> Option.value_exn
;;

(* Every row the analyser gives the library has no slope and the full offset, so each
   table is a table of intervals covered by formal/phase_table.sby. The exceptions are
   ethernet's counted preamble loops (covered by formal/phase_table_affine.sby) and the
   old ws2812's gap loop. *)
let%expect_test "the library's tables are rows of intervals" =
  let module Kernel_bits = Kernel.Make (Bits) in
  List.iter
    (Library.certified @ [ ws2812_waiting_after_gap ])
    ~f:(fun (c : Certified.t) ->
      let program, config = assemble c in
      let rows =
        Analyser.analyse
          ?period:c.period
          ~single_capture_edge:c.single_capture_edge
          ~config
          program.instructions
      in
      Array.iteri (Kernel.Table.of_analyser rows) ~f:(fun pc row ->
        if Bits.to_bool Bits.(row.slope <>:. 0 |: ~:(Kernel_bits.offset_is_full row))
        then print_s [%message c.name (pc : int)]));
  [%expect
    {|
    (ethernet (pc 18))
    (ethernet (pc 19))
    (ethernet (pc 22))
    (ethernet (pc 23))
    (ws2812_waiting_after_gap (pc 5))
    (ws2812_waiting_after_gap (pc 6))
    (ws2812_waiting_after_gap (pc 7))
    (ws2812_waiting_after_gap (pc 8))
    (ws2812_waiting_after_gap (pc 9))
    (ws2812_waiting_after_gap (pc 10))
    |}]
;;

(* [Kernel.check] spaces edges only where formal/phase_spacing.sby proves it: two pins, no
   Manchester or line code, and a table of intervals. *)
let%expect_test "a spacing is checked only where it is proved" =
  let i2c = Library.find_certified_exn "i2c_master" in
  List.iter
    [ "one pin", i2c, { fast_mode_plus with b = I2c.scl }
    ; ( "manchester"
      , { i2c with config = { i2c.config with manchester = true } }
      , fast_mode_plus )
    ; ( "line code"
      , { i2c with config = { i2c.config with line_code = true } }
      , fast_mode_plus )
    ; "offsets", ws2812_waiting_after_gap, fast_mode_plus
    ]
    ~f:(fun (why, c, spacing) ->
      print_s [%message why ~_:(check ~spacing c : unit Or_error.t)]);
  [%expect
    {|
    ("one pin"
     (Error
      "edges are spaced only for two pins, no Manchester or line code and a table of intervals"))
    (manchester
     (Error
      "edges are spaced only for two pins, no Manchester or line code and a table of intervals"))
    ("line code"
     (Error
      "edges are spaced only for two pins, no Manchester or line code and a table of intervals"))
    (offsets
     (Error
      "edges are spaced only for two pins, no Manchester or line code and a table of intervals"))
    |}]
;;

(* A row's phase is [now - t] at its entry ([formal/phase_step.sv]). A pin edge shows the
   cycle after an instruction that writes pins ([formal/edge_step.sv]), so the widest such
   row bounds its edges' jitter against its deadline, side-set counted where the level
   holds. A row unbounded is untimed. Reaction assumes one edge, [Top]'s adds two. *)
let%expect_test "a bound on the jitter of every pin edge, in firmware the kernel accepts" =
  let module Kernel_bits = Kernel.Make (Bits) in
  List.iter (Library.certified @ [ spi_slave_captured ]) ~f:(fun (c : Certified.t) ->
    if Result.is_ok (check c)
    then (
      let program, config = assemble c in
      let rows =
        Analyser.analyse
          ?period:c.period
          ~single_capture_edge:c.single_capture_edge
          ~config
          program.instructions
      in
      let table = Kernel.Table.of_analyser rows in
      let width_at pc =
        let row = table.(pc) in
        Bits.to_signed_int row.phase_hi - Bits.to_signed_int row.phase_lo
      in
      let untimed, timed =
        List.filter_map rows ~f:(fun r -> Option.some_if (writes_pins r) r.pc)
        |> List.partition_tf ~f:(fun pc -> Bits.to_bool (Kernel_bits.is_full table.(pc)))
      in
      let widest =
        List.max_elt timed ~compare:(Comparable.lift Int.compare ~f:width_at)
      in
      let reaction = Reaction.of_rows rows ~table in
      match widest, untimed with
      | Some pc, _ ->
        print_s
          [%message
            c.name
              (pc : int)
              ~jitter_bound:(width_at pc : int)
              (untimed : int list)
              (reaction : (Reaction.t option[@sexp.option]))]
      | None, [] -> print_s [%message c.name "writes no pins"]
      | None, _ ->
        print_s
          [%message
            c.name
              "no edge has a deadline"
              (untimed : int list)
              (reaction : (Reaction.t option[@sexp.option]))]));
  [%expect
    {|
    (uart_tx (pc 6) (jitter_bound 0) (untimed (1)))
    (uart_tx16 (pc 6) (jitter_bound 0) (untimed (1)))
    (uart_tx_host_rate (pc 8) (jitter_bound 0) (untimed (3)))
    (uart_rx "writes no pins")
    (uart_rx_host_rate "writes no pins")
    (spi_master (pc 9) (jitter_bound 2) (untimed (0 1 2 3 4 5)))
    (spi_slave "no edge has a deadline" (untimed (0 4)))
    (i2c_master (pc 50) (jitter_bound 10) (untimed (0 1 2 18 19 26 27)))
    (i2c_slave "no edge has a deadline" (untimed (2 19 22 40 43 53 60 64)))
    (i2c_logger (pc 24) (jitter_bound 2) (untimed (0 1 2 3)))
    (i2c_master_standard (pc 62) (jitter_bound 118)
     (untimed (0 1 2 3 4 24 25 32 33)))
    (i2c_master_fast (pc 57) (jitter_bound 29) (untimed (0 1 2 3 4 22 23 30 31)))
    (i2c_master_standard_asym (pc 62) (jitter_bound 155)
     (untimed (0 1 2 3 4 24 25 32 33)))
    (i2c_master_fast_asym (pc 57) (jitter_bound 29)
     (untimed (0 1 2 3 4 22 23 30 31)))
    (i2c_controller_wire (pc 36) (jitter_bound 118)
     (untimed (0 1 2 3 4 5 12 13)))
    (i2c_target_wire "no edge has a deadline" (untimed (2 20 23 44 47 58 65 69)))
    (usb_tx (pc 11) (jitter_bound 0) (untimed (2)))
    (usb_rx "writes no pins")
    (usb_device (pc 109) (jitter_bound 0) (untimed (2 3)))
    (edge_meter (pc 6) (jitter_bound 0) (untimed (1)))
    (ws2812 (pc 1) (jitter_bound 0) (untimed ()))
    (ws2812_standard (pc 1) (jitter_bound 0) (untimed ()))
    (ethernet (pc 9) (jitter_bound 0)
     (untimed (2 18 19 22 23 26 27 28 29 31 32 33 34)))
    (one_wire (pc 11) (jitter_bound 0) (untimed ()))
    (ps2 (pc 15) (jitter_bound 0) (untimed ()))
    (jtag (pc 8) (jitter_bound 2) (untimed (0 1 2 3 4)))
    (can (pc 6) (jitter_bound 0) (untimed ()))
    (dshot600 (pc 1) (jitter_bound 0) (untimed ()))
    (sent (pc 4) (jitter_bound 0) (untimed ()))
    (cec (pc 4) (jitter_bound 0) (untimed ()))
    (spi_cs_mode0 (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode1 (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode2 (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode3 (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode0_default_pins (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode1_default_pins (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode2_default_pins (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_cs_mode3_default_pins (pc 10) (jitter_bound 3)
     (untimed (0 1 2 3 4 5 6 22 23 24 25 26)))
    (spi_target_mode0 "no edge has a deadline" (untimed (4 9 20 35 44)))
    (spi_target_mode1 "no edge has a deadline" (untimed (4 15 26 37)))
    (spi_target_mode2 "no edge has a deadline" (untimed (4 9 17 29 38)))
    (spi_target_mode3 "no edge has a deadline" (untimed (4 15 23 31)))
    (spi_target_fast_mode0 "no edge has a deadline" (untimed (6 8 24 36 56)))
    (spi_target_fast_mode1 "no edge has a deadline" (untimed (6 8 25 37 56)))
    (spi_target_fast_mode2 "no edge has a deadline" (untimed (6 8 24 36 56)))
    (spi_target_fast_mode3 "no edge has a deadline" (untimed (6 8 25 37 56)))
    (swd (pc 32) (jitter_bound 6)
     (untimed
      (0 1 2 3 4 5 13 14 15 16 21 22 24 25 27 40 41 44 46 120 121 125 126 138 139
       140 141)))
    (table (pc 6) (jitter_bound 0) (untimed ()))
    (table_open_drain (pc 6) (jitter_bound 0) (untimed ()))
    (nec_tx (pc 1) (jitter_bound 0) (untimed ()))
    (nec_rx "writes no pins")
    (snorble (pc 38) (jitter_bound 0) (untimed (0)))
    (plinkoo (pc 27) (jitter_bound 0) (untimed (0)))
    (microwire (pc 16) (jitter_bound 0) (untimed (0 1 8)))
    (ir_rc6 (pc 48) (jitter_bound 2) (untimed ()))
    (caliper (pc 14) (jitter_bound 0) (untimed (3 6)))
    (xy2_100 (pc 5) (jitter_bound 5) (untimed (0 1 2 3)))
    (lfast (pc 8) (jitter_bound 0) (untimed (1)))
    (tdm_audio "no edge has a deadline"
     (untimed
      (0 1 2 3 4 5 7 8 9 10 11 13 15 17 18 19 21 22 23 24 25 27 29 31 32 33 35 36
       37 38 39 41 43 45 46 47 49 50 51 52 53 55 57 59 60 61 63 64 65 66 67 69 71
       73 74 75 77 78 79 80 81 83 85 87 88 89 91 92 93 94 95 97 99 101 102 103
       105 106 107 108 109 111 113 115)))
    (usb_fs_device (pc 222) (jitter_bound 6)
     (untimed
      (0 1 41 43 44 45 48 49 52 54 57 61 63 66 67 70 74 77 79 82 85 86 88 90 93
       94 109 111 112 113 191 193 194 195 225 227 228 229)))
    (dali (pc 12) (jitter_bound 0) (untimed (0)))
    (lin (pc 14) (jitter_bound 0) (untimed (3 4)))
    (spdif (pc 10) (jitter_bound 1) (untimed (0)))
    (usb_power_delivery (pc 17) (jitter_bound 0) (untimed (0)))
    (dmx512 (pc 7) (jitter_bound 0) (untimed (0)))
    (wiegand (pc 21) (jitter_bound 0) (untimed (0)))
    (swd_blind (pc 8) (jitter_bound 2) (untimed (0 1 2 3 4 5 6)))
    (ir_nec (pc 28) (jitter_bound 0) (untimed (3)))
    (tlc5620 (pc 11) (jitter_bound 0) (untimed (0)))
    (modbus_rtu (pc 17) (jitter_bound 0) (untimed (0)))
    (avr_isp (pc 27) (jitter_bound 3) (untimed (0)))
    (midi (pc 8) (jitter_bound 0) (untimed (0)))
    (spi_slave_captured "no edge has a deadline" (untimed (0 5))
     (reaction ((pc 5) (at_most 2))))
    |}]
;;

(* Watches miso answer the falling edges of sck. Every reply bit is the opposite level to
   the one before, so each answer moves miso. [worst] is the most cycles from the core
   first sampling sck low to miso changing. *)
module Answers = struct
  type t =
    { mutable sck : int
    ; mutable fall : int option
    ; mutable miso : int option
    ; mutable worst : int
    ; mutable count : int
    }

  let create () = { sck = 0; fall = None; miso = None; worst = 0; count = 0 }

  let record t (m : Machine.t) ~sck =
    if t.sck = 1 && sck = 0 then t.fall <- Some (m.now - 1);
    t.sck <- sck;
    let miso = (m.pin_out lsr Spi.slave_miso_pin) land 1 in
    (match t.miso, t.fall with
     | Some before, Some fall when before <> miso ->
       t.worst <- Int.max t.worst (m.now - fall);
       t.count <- t.count + 1
     | _ -> ());
    t.miso <- Some miso
  ;;

  (* [c] in lockstep with the RTL. [sck] and [mosi] give the master's pins each cycle, and
     [step] is told miso after it *)
  let run t (c : Certified.t) ~premise ~cycles ~sck ~mosi ~step =
    let program, config = assemble c in
    let sampled = ref 0 in
    Lockstep.run
      ~cycles
      ~preload:(List.init Machine.fifo_depth ~f:(fun _ -> 0x55 lsl 8))
      ~premise
      ~config
      ~program:(Asm.Program.words program |> ok_exn)
      ~inputs:(fun n ->
        sampled := sck n;
        (!sampled lsl Spi.slave_sck_pin) lor (mosi n lsl Spi.slave_mosi_pin))
      ~react:(fun m ->
        record t m ~sck:!sampled;
        step ((m.pin_out lsr Spi.slave_miso_pin) land 1))
      ()
  ;;
end

(* [spi_slave_captured] answering [cycles] later, after a nop. *)
let answering_later cycles =
  { spi_slave_captured with
    name = [%string "answering_%{cycles#Int}_later"]
  ; source =
      String.substr_replace_first
        spi_slave_captured.source
        ~pattern:"    out pins, 1\n    jmp bit"
        ~with_:[%string "    nop [%{cycles - 1#Int}]\n    out pins, 1\n    jmp bit"]
  }
;;

(* Runs each firmware against a mode 0 master over a range of half periods and byte gaps,
   in lockstep with the RTL. [worst] must meet the bound. *)
let%expect_test "every answer to a captured edge comes within the reaction bound" =
  let module Spi_peer = Protocol_models.Spi_peer in
  List.iter
    [ spi_slave_captured, [ 4; 5; 6; 8 ]
    ; answering_later 1, [ 6; 8 ]
    ; answering_later 4, [ 8; 10 ]
    ]
    ~f:(fun ((c : Certified.t), half_periods) ->
      let answers = Answers.create () in
      let premise = Premise.create () in
      let bytes = [ 0xa5; 0x3c; 0xf0 ] in
      let exchanged =
        List.for_all half_periods ~f:(fun half_period ->
          List.for_all [ 0; 1; 3 ] ~f:(fun gap ->
            let master = ref (Spi_peer.create ~gap ~half_period bytes) in
            let m, mismatch =
              Answers.run
                answers
                c
                ~premise
                ~cycles:((64 * half_period) + 32)
                ~sck:(fun _ -> Spi_peer.sck !master)
                ~mosi:(fun _ -> Spi_peer.mosi !master)
                ~step:(fun miso -> master := Spi_peer.step !master ~miso)
            in
            Option.is_none mismatch
            && [%equal: int list] m.rx_fifo bytes
            && [%equal: int list]
                 (Spi_peer.received !master)
                 (List.map bytes ~f:(fun _ -> 0x55))))
      in
      print_s
        [%message
          c.name
            ~reaction:(reaction c : Reaction.t)
            ~worst:(answers.worst : int)
            ~answers:(answers.count : int)
            (exchanged : bool)
            ~premise:(Premise.count premise : Premise.Count.t)]);
  [%expect
    {|
    (spi_slave_captured (reaction ((pc 5) (at_most 2))) (worst 2) (answers 288)
     (exchanged true)
     (premise ((arms 288) (at_captured_level 0) (left_captured_level 0))))
    (answering_1_later (reaction ((pc 6) (at_most 3))) (worst 3) (answers 144)
     (exchanged true)
     (premise ((arms 144) (at_captured_level 0) (left_captured_level 0))))
    (answering_4_later (reaction ((pc 6) (at_most 6))) (worst 6) (answers 144)
     (exchanged true)
     (premise ((arms 144) (at_captured_level 0) (left_captured_level 0))))
    |}]
;;

(* Teeth: sck is high for one cycle only, so the arm finds it low already and the capture
   misses the edge. The answer then comes later than the bound allows. *)
let%expect_test "the reaction bound rests on the single-edge assumption" =
  let answers = Answers.create () in
  let premise = Premise.create () in
  let _, mismatch =
    Answers.run
      answers
      spi_slave_captured
      ~premise
      ~cycles:240
      ~sck:(fun n -> Bool.to_int (n % 12 = 0))
      ~mosi:(Fn.const 0)
      ~step:ignore
  in
  print_s
    [%message
      spi_slave_captured.name
        ~reaction:(reaction spi_slave_captured : Reaction.t)
        ~worst:(answers.worst : int)
        (mismatch : (int * Lockstep.State.t * Lockstep.State.t) option)
        ~premise:(Premise.count premise : Premise.Count.t)];
  [%expect
    {|
    (spi_slave_captured (reaction ((pc 5) (at_most 2))) (worst 4) (mismatch ())
     (premise ((arms 19) (at_captured_level 19) (left_captured_level 0))))
    |}]
;;

(* [Kernel.Table.with_edges] stops following the marks round a loop once a pc has joined
   [widen_after] times. For each firmware under its spacing, this finds the fewest joins
   that lose nothing (more joins lose nothing either). *)
let%expect_test "edge bounds are widened only where they have not settled by widen_after" =
  List.iter
    [ "i2c_master", Library.find_certified_exn "i2c_master", fast_mode_plus
    ; "uart_tx_host_rate", at_period "uart_tx_host_rate" 1600, uart_bits midi_bit
    ; "can", at_period "can" 400, can_bits can_bit
    ; "ps2", at_period "ps2" 1000, ps2 ()
    ; "one_wire", at_period "one_wire" 300, one_wire ()
    ; "ws2812", ws2812_at 20, ws2812 ()
    ]
    ~f:(fun (name, (c : Certified.t), spacing) ->
      let program, config = assemble c in
      let words = Asm.Program.words program |> ok_exn in
      let single_capture_edge = c.single_capture_edge in
      let table =
        Analyser.analyse
          ?period:c.period
          ~single_capture_edge
          ~config
          program.instructions
        |> Kernel.Table.of_analyser
      in
      let edges widen_after =
        Kernel.Table.with_edges
          ~single_capture_edge
          ~widen_after
          table
          ~config
          ~spacing:(Kernel.Spacing.of_spec config spacing)
          ~words
        |> [%sexp_of: Bits.t Kernel.Row.t array]
        |> Sexp.to_string
      in
      let settled = edges 256 in
      let lossless = List.init 64 ~f:(fun joins -> String.equal (edges joins) settled) in
      let enough =
        List.findi_exn lossless ~f:(fun n _ ->
          List.for_all (List.drop lossless n) ~f:Fn.id)
        |> fst
      in
      printf "%s: nothing lost from %d joins\n" name enough);
  [%expect
    {|
    i2c_master: nothing lost from 5 joins
    uart_tx_host_rate: nothing lost from 3 joins
    can: nothing lost from 3 joins
    ps2: nothing lost from 7 joins
    one_wire: nothing lost from 3 joins
    ws2812: nothing lost from 3 joins
    |}]
;;

let%expect_test "the host can skip empty rows" =
  let module Step = Load_check.Step.Make (G) in
  let side_set_count = G.input "side_set_count" 2 in
  let fraction = G.input "fraction" 1 in
  let loaded =
    let open Kernel.Loaded in
    map2 port_names port_widths ~f:(fun name width -> G.input ("loaded_" ^ name) width)
  in
  let capture =
    let open Kernel.Capture in
    map2 port_names port_widths ~f:(fun name width -> G.input ("capture_" ^ name) width)
  in
  let word = G.input "word" Isa.data_bits in
  let row = row_input "row" in
  let next = row_input "next" in
  let target = row_input "target" in
  let accepted =
    K.accepts
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~spacing:(spacing_input "spacing")
      ~word
      ~row
      ~next
      ~target
  in
  let stored = G.input "stored" 1 in
  let stored_row = row_input "stored" in
  let after, fails, _, _ =
    Step.step
      ~side_set_count
      ~fraction
      ~loaded
      ~capture
      ~pc:(G.input "pc" Isa.pc_bits)
      ~word
      ~row
      ~stored
      ~stored_row
      ~next_pc:(G.input "next_pc" Isa.pc_bits)
      ~next
      ~target
  in
  let expected =
    Kernel.Row.map2
      stored_row
      (Kernel.Table.of_analyser []).(1)
      ~f:(fun saved absent ->
        G.mux2 stored saved (G.of_constant (Bits.to_constant absent)))
  in
  let same =
    Kernel.Row.map2 after expected ~f:G.( ==: )
    |> Kernel.Row.to_list
    |> G.reduce ~f:G.( &: )
  in
  let cases = [ stored; G.(~:stored) ] in
  Checked_unsat.prove
    "every conjunct holds on an empty row"
    ~cases
    ~claim:G.(~:(K.is_empty row) |: accepted);
  Checked_unsat.prove
    "the walk takes the stored row or the empty row"
    ~cases
    ~claim:G.(~:(K.is_empty row) |: (~:fails &: same));
  [%expect
    {|
    (QED "every conjunct holds on an empty row")
    (QED "the walk takes the stored row or the empty row")
    |}]
;;
