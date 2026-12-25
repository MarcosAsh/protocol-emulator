open! Core
open Protocol_emulator
open Both_roles

let spi_case = List.find_exn Case.all ~f:(fun c -> String.is_prefix c.name ~prefix:"SPI")

(* What every mode pushes at the cases' half period. *)
let spi_expected =
  model
    ~cycles:spi_case.cycles
    ~controller:{ timed = spi_case.controller; words = spi_case.controller_words }
    ~target:{ timed = spi_case.target; words = spi_case.target_words }
    ()
;;

(* Each target with its source and config on any pins, and the smallest half period it
   claims. *)
let targets =
  [ "firmware", Spi_target.firmware, Spi_target.config, Spi_target.shortest_half
  ; "fast", Spi_target.fast, Spi_target.fast_config, Spi_target.fast_shortest_half
  ]
;;

let spi_ok ~source ~config ~mode ~half_period ~hold ~deselect =
  let expected = spi_expected in
  let outcome =
    model
      ~cycles:(1000 + (150 * half_period))
      ~controller:
        { timed =
            Timed_program.of_source_exn
              ~config:Wire_spi.controller_config
              (Spi_cs.master
                 ~mode
                 ~half_period
                 ~setup:Spi_cs.shortest_setup
                 ~hold
                 ~deselect)
        ; words = spi_case.controller_words
        }
      ~target:
        { timed =
            Timed_program.of_source_exn
              ~config:(config Wire_spi.pins)
              (source ~mode Wire_spi.pins)
        ; words = spi_case.target_words
        }
      ()
  in
  [%equal: int list] outcome.controller expected.controller
  && [%equal: int list] outcome.target expected.target
;;

(* Every half period up to the master's 31, with CS held and kept high for as short and as
   long as the master allows. *)
let%expect_test "the target keeps up from its shortest half period" =
  List.iter targets ~f:(fun (name, source, config, shortest) ->
    let passes half_period =
      List.for_all Spi_cs.Mode.all ~f:(fun mode ->
        List.for_all
          [ Spi_cs.shortest_hold, 9; Spi_cs.longest_hold, 40 ]
          ~f:(fun (hold, deselect) ->
            spi_ok ~source ~config ~mode ~half_period ~hold ~deselect))
    in
    print_s
      [%message
        name
          ~from_shortest:(List.for_all (List.range shortest 32) ~f:passes : bool)
          ~one_less:(passes (shortest - 1) : bool)]);
  [%expect
    {|
    (firmware (from_shortest true) (one_less false))
    (fast (from_shortest true) (one_less false))
    |}]
;;

let%expect_test "the kernel accepts the fast target in every mode" =
  List.iter Spi_cs.Mode.all ~f:(fun mode ->
    let timed =
      Timed_program.of_source_exn
        ~config:(Spi_target.fast_config Spi_target.pads)
        (Spi_target.fast ~mode Spi_target.pads)
    in
    let config = Timed_program.config timed in
    let words = Timed_program.words timed in
    let table = Kernel.Table.of_analyser (Timed_program.rows timed) in
    print_s
      [%message
        ""
          ~mode:(Spi_cs.Mode.to_int mode : int)
          ~words:(List.length words : int)
          ~kernel:(Kernel.check ~config ~words table : unit Or_error.t)]);
  [%expect
    {|
    ((mode 0) (words 63) (kernel (Ok ())))
    ((mode 1) (words 73) (kernel (Ok ())))
    ((mode 2) (words 63) (kernel (Ok ())))
    ((mode 3) (words 73) (kernel (Ok ())))
    |}]
;;

(* A controller on its own clock, across the pads, in ns. Each pin reaches the core
   through the top's two flops. MISO is read [delay] after the chip's edge that drives it,
   covering the pad, board and controller's setup. CS falls and rises a half period from
   SCK and stays high two half periods or the shortest the target takes, whichever is
   longer. A [first] frame of ones can come before the others. *)
module Over_pads = struct
  let cycle = 1000. /. 48.
  let flops = 2
  let delay = 15.
  let pins = Spi_target.pads

  let frames =
    [ [ 0xa5; 0x3c; 0x5a; 0xc3 ]; [ 0x0f; 0xf0; 0x69; 0x96 ]; [ 0x81; 0x7e; 0x55; 0xaa ] ]
  ;;

  (* Each frame's first reply starts with a 1, since MISO is 0 while CS is high. *)
  let replies = [ 0xed; 0x12; 0x34; 0xcb; 0x80; 0x01; 0xfe; 0x7f; 0x99; 0x66; 0x3a; 0xc5 ]

  (* CS rises [hold] cycles after the last edge and stays high for [deselect]. When
     [late], the last trailing edge comes after CS rises and [deselect] runs from it. *)
  type first =
    { bits : int
    ; hold : float
    ; late : bool
    ; deselect : int
    }

  (* Where the controller's first edge falls against the chip's clock, in cycles. *)
  let phases = [ 0.; 0.13; 0.37; 0.5; 0.71; 0.93 ]

  (* Each move as time, pin and level in time order, and where MISO is read. *)
  type plan =
    { moves : (float * int * int) list
    ; samples : float list
    ; finish : float
    }

  let bits byte = List.init 8 ~f:(fun i -> (byte lsr (7 - i)) land 1)

  let plan ?first ~frames ~(mode : Spi_cs.Mode.t) ~half ~phase () =
    let idle = Bool.to_int mode.cpol in
    let start = (40. +. phase) *. cycle in
    let shortest =
      match first with
      | None -> Spi_target.shortest_deselect
      | Some _ -> Spi_target.shortest_deselect_after_cut
    in
    let deselect = Float.max (2. *. half) (Float.of_int shortest *. cycle) in
    let frame ?(hold = half) ?(late = false) ?(deselect = deselect) acc bits =
      let moves, samples, select = acc in
      let first = select +. half in
      let edges =
        List.concat_mapi bits ~f:(fun k bit ->
          let leading = first +. (2. *. Float.of_int k *. half) in
          let trailing = leading +. half in
          (* CPHA 0 shows the bit before its leading edge, the first as CS falls. *)
          let shown =
            if mode.cpha then leading else if k = 0 then select else leading -. half
          in
          [ leading, pins.sck, 1 - idle; trailing, pins.sck, idle; shown, pins.mosi, bit ])
      in
      let sampled =
        List.mapi bits ~f:(fun k _ ->
          first +. (2. *. Float.of_int k *. half) +. if mode.cpha then half else 0.)
      in
      let trailing = first +. (((2. *. Float.of_int (List.length bits)) -. 1.) *. half) in
      let rise = trailing +. hold -. if late then half else 0. in
      let idle_from = if late then rise +. half else rise in
      let edges =
        if late
        then
          List.map edges ~f:(fun (at, pin, level) ->
            if pin = pins.sck && Float.equal at trailing
            then idle_from, pin, level
            else at, pin, level)
        else edges
      in
      ( moves @ [ select, pins.cs, 0 ] @ edges @ [ rise, pins.cs, 1 ]
      , samples @ sampled
      , idle_from +. deselect )
    in
    let moves, _, start =
      match first with
      | None -> [], [], start
      | Some { bits; hold; late; deselect } ->
        frame
          ~hold:(hold *. cycle)
          ~late
          ~deselect:(Float.of_int deselect *. cycle)
          ([], [], start)
          (List.init bits ~f:(fun _ -> 1))
    in
    let moves, samples, finish =
      List.map frames ~f:(List.concat_map ~f:bits)
      |> List.fold ~init:(moves, [], start) ~f:(fun acc bits -> frame acc bits)
    in
    { moves =
        List.stable_sort moves ~compare:(fun (a, _, _) (b, _, _) -> Float.compare a b)
    ; samples
    ; finish
    }
  ;;

  (* The pins as the core reads them each cycle, [flops] cycles late. *)
  let inputs plan ~(mode : Spi_cs.Mode.t) ~cycles =
    let idle = (1 lsl pins.cs) lor (Bool.to_int mode.cpol lsl pins.sck) in
    let levels = Array.create ~len:cycles idle in
    let level = ref idle
    and moves = ref plan.moves in
    for n = 0 to cycles - 1 do
      let rec apply () =
        match !moves with
        | (at, pin, bit) :: rest when Float.( <= ) at (Float.of_int n *. cycle) ->
          level := !level land lnot (1 lsl pin) lor (bit lsl pin);
          moves := rest;
          apply ()
        | _ -> ()
      in
      apply ();
      levels.(n) <- !level
    done;
    fun n -> if n < flops then idle else levels.(n - flops)
  ;;

  (* The bytes the target pushed and the replies the controller read, run on the model, or
     on the RTL beside it when [rtl] is set. [None] if the two disagree. *)
  let run ?(rtl = false) ?first ~frames ~(timed : Timed_program.t) ~mode ~half ~phase () =
    let plan = plan ?first ~frames ~mode ~half:(half *. cycle) ~phase () in
    let cycles = Float.iround_up_exn (plan.finish /. cycle) + 40 in
    let config = Timed_program.config timed in
    let program = Timed_program.words timed in
    let inputs = inputs plan ~mode ~cycles in
    let miso = Array.create ~len:(cycles + 1) 0 in
    let step = ref 0 in
    let react (m : Machine.t) =
      miso.(!step) <- (m.pin_out lsr pins.miso) land 1;
      incr step
    in
    let begun =
      Option.value_map first ~default:0 ~f:(fun { bits; _ } -> (bits + 7) / 8)
    in
    let lost = List.init begun ~f:(fun _ -> 0x2d) in
    let preload = List.map (lost @ replies) ~f:(fun byte -> byte lsl 8) in
    let pushed =
      if rtl
      then (
        let m, mismatch =
          Lockstep.run ~cycles ~preload ~react ~config ~program ~inputs ()
        in
        Option.some_if (Option.is_none mismatch) m.rx_fifo)
      else (
        let m =
          List.fold
            preload
            ~init:(Machine.create ~config ~program |> ok_exn)
            ~f:(fun m w -> Machine.write_tx m w |> ok_exn)
        in
        let m =
          List.fold (List.range 0 cycles) ~init:m ~f:(fun m n ->
            let m = Machine.step m ~inputs:(inputs n) in
            react m;
            m)
        in
        Some m.rx_fifo)
    in
    let read =
      List.map plan.samples ~f:(fun at ->
        miso.(Int.max 0 (Float.iround_down_exn ((at -. delay) /. cycle))))
      |> List.chunks_of ~length:8
      |> List.map ~f:(List.fold ~init:0 ~f:(fun byte bit -> (byte lsl 1) lor bit))
    in
    Option.map pushed ~f:(fun pushed -> pushed, read)
  ;;

  let passes ?rtl ?first ?(frames = frames) ?(phases = phases) ~timed ~mode half =
    let sent = List.concat frames in
    let whole = Option.value_map first ~default:0 ~f:(fun { bits; _ } -> bits / 8) in
    let expected = List.init whole ~f:(fun _ -> 0xff) @ sent in
    List.for_all phases ~f:(fun phase ->
      match run ?rtl ?first ~frames ~timed ~mode ~half ~phase () with
      | Some (pushed, read) ->
        [%equal: int list] pushed expected
        && [%equal: int list] read (List.take replies (List.length sent))
      | None -> false)
  ;;

  (* Walks down from [most] a quarter cycle at a time to the last value before a failure. *)
  let most = 16.

  let least ?cut ~timed ~mode () =
    let passes half =
      let first =
        Option.map cut ~f:(fun bits ->
          let deselect = Spi_target.shortest_deselect_after_cut in
          { bits; hold = half; late = false; deselect })
      in
      passes ?first ~timed ~mode half
    in
    let rec down half =
      let lower = half -. 0.25 in
      if Float.( > ) lower 0. && passes lower then down lower else half
    in
    if passes most then Some (down most) else None
  ;;
end

(* The smallest half period, in quarter cycles, from which every one up to 16 passes in
   every phase on the model, and on the RTL at that value. SCK is in MHz at 48 MHz. The
   last column is the same after a frame of one, four or seven bits. *)
let%expect_test "the least half period over the pads" =
  List.iter targets ~f:(fun (name, source, config, _) ->
    List.iter Spi_cs.Mode.all ~f:(fun mode ->
      let timed =
        Timed_program.of_source_exn
          ~config:(config Over_pads.pins)
          (source ~mode Over_pads.pins)
      in
      let least = Over_pads.least ~timed ~mode () in
      let after_a_cut =
        List.map [ 1; 4; 7 ] ~f:(fun cut -> Over_pads.least ~cut ~timed ~mode ())
        |> Option.all
        |> Option.bind ~f:(List.max_elt ~compare:Float.compare)
      in
      let rtl =
        Option.map least ~f:(fun half -> Over_pads.passes ~rtl:true ~timed ~mode half)
      in
      let mhz = Option.map least ~f:(fun half -> sprintf "%.2f" (48. /. (2. *. half))) in
      print_s
        [%message
          name
            ~mode:(Spi_cs.Mode.to_int mode : int)
            (least : float option)
            (mhz : string option)
            (rtl : bool option)
            (after_a_cut : float option)]));
  [%expect
    {|
    (firmware (mode 0) (least (14)) (mhz (1.71)) (rtl (true))
     (after_a_cut (14.25)))
    (firmware (mode 1) (least (16)) (mhz (1.50)) (rtl (true)) (after_a_cut (16)))
    (firmware (mode 2) (least (14)) (mhz (1.71)) (rtl (true))
     (after_a_cut (14.25)))
    (firmware (mode 3) (least (16)) (mhz (1.50)) (rtl (true)) (after_a_cut (16)))
    (fast (mode 0) (least (7.5)) (mhz (3.20)) (rtl (true)) (after_a_cut (8)))
    (fast (mode 1) (least (5.5)) (mhz (4.36)) (rtl (true)) (after_a_cut (5.5)))
    (fast (mode 2) (least (7.5)) (mhz (3.20)) (rtl (true)) (after_a_cut (8)))
    (fast (mode 3) (least (5.5)) (mhz (4.36)) (rtl (true)) (after_a_cut (5.5)))
    |}]
;;

(* A late frame's last edge comes after CS rises. CS rising within 6 cycles of a byte's
   first edge can keep that byte's reply, so late frames start there. The phases keep off
   the chip's edges, where rounding could move one. *)
let%expect_test "the targets take a frame after the shortest deselect" =
  let open Over_pads in
  List.iter targets ~f:(fun (name, source, config, half) ->
    let least ~lengths ?(late = false) stated =
      let holds = List.range (if late then 6 else Spi_target.shortest_hold) 20 in
      let passes deselect =
        List.for_all Spi_cs.Mode.all ~f:(fun mode ->
          let timed =
            Timed_program.of_source_exn ~config:(config pins) (source ~mode pins)
          in
          List.for_all lengths ~f:(fun bits ->
            List.for_all holds ~f:(fun hold ->
              let first = { bits; hold = Float.of_int hold; late; deselect } in
              passes
                ~first
                ~frames:[ [ 0xa5 ] ]
                ~phases:[ 0.1; 0.85 ]
                ~timed
                ~mode
                (Float.of_int half))))
      in
      List.take_while (List.range ~stride:(-1) stated 0) ~f:passes |> List.last
    in
    let whole = least ~lengths:[ 8; 16 ] Spi_target.shortest_deselect in
    let cut = least ~lengths:(List.range 1 8) in
    let after_cut = Spi_target.shortest_deselect_after_cut in
    print_s
      [%message
        name
          (whole : int option)
          ~cut:(cut after_cut : int option)
          ~late:(cut ~late:true after_cut : int option)]);
  [%expect
    {|
    (firmware (whole (13)) (cut (17)) (late (19)))
    (fast (whole (13)) (cut (20)) (late (17)))
    |}]
;;

(* CPHA 0 samples on the leading edge, so there CS rises before the trailing one. *)
let%expect_test "a byte is whole after the shortest hold" =
  let open Over_pads in
  List.iter targets ~f:(fun (name, source, config, half) ->
    let passes hold =
      List.for_all Spi_cs.Mode.all ~f:(fun mode ->
        let timed =
          Timed_program.of_source_exn ~config:(config pins) (source ~mode pins)
        in
        let first =
          { bits = 8
          ; hold = Float.of_int hold
          ; late = not mode.cpha
          ; deselect = Spi_target.shortest_deselect_after_cut
          }
        in
        passes ~first ~frames:[ [ 0xa5 ] ] ~timed ~mode (Float.of_int half))
    in
    let hold = Spi_target.shortest_hold in
    print_s
      [%message
        name
          (hold : int)
          ~passes:(passes hold : bool)
          ~one_less:(passes (hold - 1) : bool)]);
  [%expect
    {|
    (firmware (hold 3) (passes true) (one_less false))
    (fast (hold 3) (passes true) (one_less false))
    |}]
;;

(* A target on the model with the pins moved by hand, SCK slow enough for either one. *)
module By_hand = struct
  let pins = Spi_target.pads
  let half = 20

  (* CS rises in place of the last bit's trailing edge when [late]. *)
  type frame =
    { bits : int list
    ; late : bool
    }

  let frame ?(late = false) bits = { bits; late }
  let byte = Over_pads.bits

  (* The bytes pushed and what MISO held at each frame's samples. [wiggle] moves MOSI and
     back between edges, SCK idle. *)
  let run ?(wiggle = false) ~source ~config ~(mode : Spi_cs.Mode.t) ~replies frames =
    let timed = Timed_program.of_source_exn ~config:(config pins) (source ~mode pins) in
    let config = Timed_program.config timed in
    let target =
      ref (Machine.create ~config ~program:(Timed_program.words timed) |> ok_exn)
    in
    let replies = Queue.of_list replies in
    let received = Queue.create () in
    let idle = Bool.to_int mode.cpol in
    (* [n] cycles at these levels, then MISO as they left it. *)
    let hold ?(cs = 0) ?(sck = idle) ?(mosi = 0) n =
      let inputs = (mosi lsl pins.mosi) lor (sck lsl pins.sck) lor (cs lsl pins.cs) in
      for _ = 1 to n do
        if List.length !target.tx_fifo < Machine.fifo_depth
        then
          Option.iter (Queue.dequeue replies) ~f:(fun reply ->
            target := Machine.write_tx !target (reply lsl 8) |> ok_exn);
        target := Machine.step !target ~inputs;
        Option.iter (Machine.read_rx !target) ~f:(fun (word, t) ->
          Queue.enqueue received word;
          target := t)
      done;
      (!target.pin_out lsr pins.miso) land 1
    in
    let idle_half ?cs mosi =
      if wiggle
      then (
        let (_ : int) = hold ?cs ~mosi (half / 2) in
        let (_ : int) = hold ?cs ~mosi:(1 - mosi) (half / 4) in
        hold ?cs ~mosi (half / 4))
      else hold ?cs ~mosi half
    in
    (* MOSI holds from the edge before the one the target samples on. MISO is read at the
       end of the first half: the leading edge in CPHA 0, the trailing one in CPHA 1. *)
    let bit ~cs_after mosi =
      if mode.cpha
      then (
        let miso = hold ~sck:(1 - idle) ~mosi half in
        if cs_after = 1
        then ignore (hold ~cs:1 ~sck:(1 - idle) ~mosi half : int)
        else ignore (idle_half mosi : int);
        miso)
      else (
        let miso = idle_half mosi in
        let (_ : int) = hold ~sck:(1 - idle) ~mosi half in
        if cs_after = 1 then ignore (hold ~cs:1 ~sck:(1 - idle) ~mosi half : int);
        miso)
    in
    let (_ : int) = hold ~cs:1 200 in
    let miso =
      List.map frames ~f:(fun { bits; late } ->
        let last = List.length bits - 1 in
        let (_ : int) = hold half in
        let miso =
          List.foldi bits ~init:0 ~f:(fun i acc b ->
            (acc lsl 1) lor bit ~cs_after:(Bool.to_int (late && i = last)) b)
        in
        let cs = Bool.to_int late in
        let (_ : int) = hold ~cs half in
        let (_ : int) = hold ~cs:1 (5 * half) in
        List.length bits, miso)
    in
    Queue.to_list received, miso
  ;;
end

(* CS rising inside a byte drops that byte: the bits it took and its reply. The frames
   after it line up again, in every mode. The last column has CS rise before the eighth
   trailing edge, when only CPHA 0 has the whole byte. *)
let%expect_test "a frame cut short inside a byte loses that byte and no more" =
  let open By_hand in
  List.iter targets ~f:(fun (name, source, config, _) ->
    List.iter Spi_cs.Mode.all ~f:(fun mode ->
      let run cut =
        run
          ~source
          ~config
          ~mode
          ~replies:[ 0x81; 0x7e; 0x42 ]
          [ cut; frame (byte 0xa5); frame (byte 0x3c) ]
      in
      let ones n = List.init n ~f:(fun _ -> 1) in
      let recovers n =
        [%equal: int list * (int * int) list]
          (run (frame (ones n)))
          ([ 0xa5; 0x3c ], [ n, 0x81 lsr (8 - n); 8, 0x7e; 8, 0x42 ])
      in
      let received, miso = run (frame (ones 4)) in
      let late, _ = run (frame ~late:true (ones 8)) in
      print_s
        [%message
          name
            ~mode:(Spi_cs.Mode.to_int mode : int)
            (received : Int.Hex.t list)
            ~miso:(miso : (int * Int.Hex.t) list)
            ~every_length:(List.for_all (List.range 1 8) ~f:recovers : bool)
            ~cs_before_the_last_edge:(late : Int.Hex.t list)]));
  [%expect
    {|
    (firmware (mode 0) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xff 0xa5 0x3c)))
    (firmware (mode 1) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xa5 0x3c)))
    (firmware (mode 2) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xff 0xa5 0x3c)))
    (firmware (mode 3) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xa5 0x3c)))
    (fast (mode 0) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xff 0xa5 0x3c)))
    (fast (mode 1) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xa5 0x3c)))
    (fast (mode 2) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xff 0xa5 0x3c)))
    (fast (mode 3) (received (0xa5 0x3c)) (miso ((4 0x8) (8 0x7e) (8 0x42)))
     (every_length true) (cs_before_the_last_edge (0xa5 0x3c)))
    |}]
;;

(* Frames of any length push each whole byte and take a reply for each byte begun. *)
let%expect_test "random frames against the interface" =
  let open By_hand in
  let bits n = List.gen_with_length n (Int.gen_incl 0 1) in
  let generator =
    let open Quickcheck.Generator.Let_syntax in
    let%bind lengths = List.gen_with_length 5 (Int.gen_incl 0 20) in
    let%bind frames = Quickcheck.Generator.all (List.map lengths ~f:bits) in
    let%map replies = List.gen_with_length 15 (Int.gen_uniform_incl 0 0xff)
    and wiggle = Bool.quickcheck_generator in
    frames, replies, wiggle
  in
  let value = List.fold ~init:0 ~f:(fun acc b -> (acc lsl 1) lor b) in
  let expected frames replies =
    let _, received, miso =
      List.fold frames ~init:(replies, [], []) ~f:(fun (replies, received, miso) bits ->
        let bytes = List.chunks_of bits ~length:8 in
        let whole = List.filter bytes ~f:(fun b -> List.length b = 8) in
        let sent = List.take replies (List.length bytes) in
        let shown = List.take (List.concat_map sent ~f:byte) (List.length bits) in
        ( List.drop replies (List.length bytes)
        , received @ List.map whole ~f:value
        , miso @ [ List.length bits, value shown ] ))
    in
    received, miso
  in
  List.iter targets ~f:(fun (name, source, config, _) ->
    List.iter Spi_cs.Mode.all ~f:(fun mode ->
      let trials = 20 in
      let right =
        Sequence.take (Quickcheck.random_sequence generator) trials
        |> Sequence.count ~f:(fun (frames, replies, wiggle) ->
          [%equal: int list * (int * int) list]
            (run ~wiggle ~source ~config ~mode ~replies (List.map frames ~f:frame))
            (expected frames replies))
      in
      print_s
        [%message name ~mode:(Spi_cs.Mode.to_int mode : int) (right : int) (trials : int)]));
  [%expect
    {|
    (firmware (mode 0) (right 20) (trials 20))
    (firmware (mode 1) (right 20) (trials 20))
    (firmware (mode 2) (right 20) (trials 20))
    (firmware (mode 3) (right 20) (trials 20))
    (fast (mode 0) (right 20) (trials 20))
    (fast (mode 1) (right 20) (trials 20))
    (fast (mode 2) (right 20) (trials 20))
    (fast (mode 3) (right 20) (trials 20))
    |}]
;;
