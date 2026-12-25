open! Core
open! Hardcaml
open! Signal

module Status = struct
  type 'a t =
    { pc : 'a [@bits Isa.pc_bits]
    ; now : 'a [@bits Isa.timer_bits]
    ; capture : 'a [@bits Isa.timer_bits]
    ; halted : 'a
    ; irq : 'a
    ; fault : 'a Engine.Fault.t
    ; tx_level : 'a [@bits Host_fifo.level_bits]
    ; rx_level : 'a [@bits Host_fifo.level_bits]
    ; rx_head : 'a [@bits Isa.data_bits]
    ; certified : 'a
    ; refused : 'a
    }
  [@@deriving hardcaml]
end

module Reg = struct
  let control = 0x00
  let status = 0x01
  let pc = 0x02
  let now_lo = 0x03
  let now_hi = 0x04
  let capture_lo = 0x05
  let capture_hi = 0x06
  let tx = 0x07
  let rx = 0x08
  let program_addr = 0x09
  let program = 0x0a
  let select = 0x0b
  let data_addr = 0x0c
  let data = 0x0d
  let config = 0x10
  let check_base = 0x40
  let check_loaded = 0x41
  let check_flags = 0x42
  let check_status = 0x43
  let reject_pc = 0x44
  let reject_reason = 0x45
  let line_addr = 0x46
  let line = 0x47
  let frame_control = 0x48
  let frame_base = 0x49
  let frame_status = 0x4a
  let usb_status = 0x4b
  let stamp_mask = 0x4c
  let stamp_control = 0x4d
  let stamp_time_lo = 0x4e
  let stamp_time_hi = 0x4f
  let stamp_pins_lo = 0x50
  let stamp_pins_hi = 0x51

  (* 0x2b and 0x2c are unused so the fields after them stay where existing hosts expect *)
  let reserved = [ 0x2b; 0x2c ]

  let configs =
    List.take
      (List.filter (List.range config 0x80) ~f:(fun reg ->
         not (List.mem reserved reg ~equal:Int.equal)))
      (List.length (Engine.Config.to_list Engine.Config.port_names))
  ;;
end

module State = struct
  type t =
    | Command
    | High
    | Low
  [@@deriving sexp_of, compare ~localize, enumerate]

  let names =
    List.map all ~f:(function
      | Command -> "C"
      | High -> "H"
      | Low -> "L")
  ;;
end

module type Config = sig
  val engines : int
end

module Make (Config : Config) = struct
  let engines = Config.engines
  let select_bits = Int.ceil_log2 engines
  let owner_bits = Int.max 1 select_bits

  let () =
    if engines < 1
    then raise_s [%message "BUG: there has to be an engine" (engines : int)]
  ;;

  module I = struct
    type 'a t =
      { clocking : 'a Clocking.t
      ; sck : 'a
      ; mosi : 'a
      ; cs_n : 'a
      ; status : 'a Status.t list [@length engines]
      ; check : 'a Load_checker.Verdict.t list [@length engines]
      ; frame : 'a Frame_rx.Status.t
      ; usb : 'a Usb_frame_rx.Status.t
      ; stamps : 'a Edge_stamps.O.t
      }
    [@@deriving hardcaml]
  end

  module O = struct
    type 'a t =
      { miso : 'a
      ; engines : 'a Engine.Host.t list [@length engines]
      ; check_setup : 'a Load_checker.Setup.t
      ; start_all : 'a
      ; frame : 'a Frame_rx.Control.t
      ; frame_pin : 'a [@bits Frame_rx.pin_bits]
      ; frame_usb : 'a
      ; frame_owner : 'a [@bits owner_bits]
      ; stamps : 'a Edge_stamps.Control.t
      }
    [@@deriving hardcaml]
  end

  let create (scope : Scope.t) (i : Signal.t I.t) =
    let spec = Clocking.to_spec i.clocking in
    (* with one engine there's no select, so that build is unchanged *)
    let select =
      Option.some_if
        (engines > 1)
        (Always.Variable.reg spec ~width:(Int.max 1 select_bits))
    in
    let select_value =
      Option.map select ~f:(fun select ->
        let%hw select = select.value in
        select)
    in
    let mine n x =
      match select_value with
      | None -> x
      | Some select -> x &: (select ==:. n)
    in
    let%hw_list.Engine.Config.Of_always configs =
      List.init engines ~f:(fun _ -> Engine.Config.Of_always.reg spec)
    in
    let config_values = List.map configs ~f:Engine.Config.Of_always.value in
    let other_irqs =
      List.mapi i.status ~f:(fun n _ ->
        List.filteri i.status ~f:(fun m _ -> m <> n)
        |> List.fold ~init:gnd ~f:(fun irq (s : _ Status.t) -> irq |: s.irq))
    in
    (* a select past the last engine reads zeros, not the last engine again *)
    let pick values ~zero =
      match select_value with
      | None -> List.hd_exn values
      | Some select ->
        let spare = (1 lsl select_bits) - engines in
        mux select (values @ List.init spare ~f:(fun _ -> zero))
    in
    let%hw.Always.State_machine sm = Always.State_machine.create (module State) spec in
    let%hw_var cmd = Always.Variable.reg spec ~width:8 in
    let%hw_var high = Always.Variable.reg spec ~width:8 in
    let%hw_var word = Always.Variable.reg spec ~width:Isa.data_bits in
    let%hw_var program_addr = Always.Variable.reg spec ~width:Isa.pc_bits in
    let%hw_var data_addr = Always.Variable.reg spec ~width:Isa.data_addr_bits in
    let%hw_var check_base = Always.Variable.reg spec ~width:Isa.data_addr_bits in
    let%hw_var check_loaded = Always.Variable.reg spec ~width:Isa.data_bits in
    let%hw_var check_flags = Always.Variable.reg spec ~width:3 in
    let%hw_var line_addr = Always.Variable.reg spec ~width:Line_code.address_bits in
    let%hw_var frame_fifty = Always.Variable.reg spec ~width:1 in
    let%hw_var frame_usb = Always.Variable.reg spec ~width:1 in
    let%hw_var frame_owner = Always.Variable.reg spec ~width:owner_bits in
    let%hw_var frame_pin = Always.Variable.reg spec ~width:Frame_rx.pin_bits in
    let%hw_var frame_base = Always.Variable.reg spec ~width:Isa.data_addr_bits in
    let%hw_var stamp_mask = Always.Variable.reg spec ~width:Isa.num_pins in
    let%hw_var stamp_engine = Always.Variable.reg spec ~width:1 in
    let%hw_var write = Always.Variable.wire ~default:gnd () in
    let%hw_var read_done = Always.Variable.wire ~default:gnd () in
    let%hw is_write = msb cmd.value in
    let%hw addr = cmd.value.:[6, 0] in
    let at n = addr ==:. n in
    let reg16 x = uresize x ~width:Isa.data_bits in
    let key n = of_unsigned_int ~width:(width addr) n in
    (* muxed next to each engine, so only one word per engine crosses the chip *)
    let engine_read read_addr ((s : _ Status.t), other_irq) =
      let status_word =
        concat_msb
          [ other_irq
          ; s.fault.assumption
          ; s.rx_level
          ; s.tx_level
          ; s.fault.decode
          ; s.fault.missed_deadline
          ; s.fault.overflow
          ; s.fault.underflow
          ; s.irq
          ; s.halted
          ]
      in
      [ Reg.status, status_word
      ; Reg.pc, reg16 s.pc
      ; Reg.now_lo, sel_bottom s.now ~width:Isa.data_bits
      ; Reg.now_hi, reg16 (sel_top s.now ~width:(Isa.timer_bits - Isa.data_bits))
      ; Reg.capture_lo, sel_bottom s.capture ~width:Isa.data_bits
      ; Reg.capture_hi, reg16 (sel_top s.capture ~width:(Isa.timer_bits - Isa.data_bits))
      ; Reg.rx, s.rx_head
      ]
      |> List.map ~f:(fun (n, v) -> key n, v)
      |> cases ~default:(zero Isa.data_bits) read_addr
    in
    (* the command byte's register is read while the byte arrives, [addr]'s after it *)
    let%hw spi_rx_byte = wire 8 in
    let%hw read_addr = mux2 (sm.is Command) spi_rx_byte.:[6, 0] addr in
    (* the selected engine's own check *)
    let verdict (field : Signal.t Load_checker.Verdict.t -> Signal.t) =
      let values = List.map i.check ~f:field in
      pick values ~zero:(zero (width (List.hd_exn values)))
    in
    let%hw check_status =
      concat_msb
        [ pick (List.map i.status ~f:(fun s -> s.refused)) ~zero:gnd
        ; pick (List.map i.status ~f:(fun s -> s.certified)) ~zero:gnd
        ; verdict (fun v -> v.accepted)
        ; verdict (fun v -> v.busy)
        ]
    in
    let%hw stamp_pins_hi = reg16 i.stamps.head.pins.:[Isa.num_pins - 1, 16] in
    let%hw read_value =
      [ Reg.program_addr, reg16 program_addr.value
      ; Reg.data_addr, reg16 data_addr.value
      ; Reg.check_base, reg16 check_base.value
      ; Reg.check_loaded, check_loaded.value
      ; Reg.check_flags, reg16 check_flags.value
      ; Reg.check_status, reg16 check_status
      ; Reg.reject_pc, reg16 (verdict (fun v -> v.reject_pc))
      ; Reg.reject_reason, reg16 (verdict (fun v -> v.reason))
      ; Reg.line_addr, reg16 line_addr.value
      ; ( Reg.frame_control
        , reg16
            (concat_msb
               [ frame_owner.value
               ; frame_usb.value
               ; frame_pin.value
               ; frame_fifty.value
               ; gnd
               ]) )
      ; Reg.frame_base, reg16 frame_base.value
      ; ( Reg.frame_status
        , let f = i.frame in
          let u = i.usb in
          let pick f u = mux2 frame_usb.value u f in
          concat_msb
            [ pick f.armed u.armed
            ; pick f.receiving u.receiving
            ; pick f.dropped u.dropped
            ; pick f.half u.half
            ; pick f.fcs_ok u.crc16_ok
            ; pick f.finished u.finished
            ; pick f.words u.words
            ] )
      ; ( Reg.usb_status
        , let u = i.usb in
          reg16 (concat_msb [ u.aligned; u.stuff_error; u.crc16_ok; u.crc5_ok ]) )
      ; Reg.stamp_mask, stamp_mask.value.:[15, 0]
      ; ( Reg.stamp_control
        , reg16 (stamp_engine.value @: stamp_mask.value.:[Isa.num_pins - 1, 16]) )
      ; Reg.stamp_time_lo, i.stamps.head.time.:[15, 0]
      ; ( Reg.stamp_time_hi
        , concat_msb
            [ i.stamps.lost
            ; zero (15 - Edge_stamps.level_bits - 8)
            ; i.stamps.level
            ; i.stamps.head.time.:[Isa.timer_bits - 1, 16]
            ] )
      ; Reg.stamp_pins_lo, i.stamps.head.pins.:[15, 0]
      ; Reg.stamp_pins_hi, stamp_pins_hi
      ]
      @ (Option.map select_value ~f:(fun select -> Reg.select, reg16 select)
         |> Option.to_list)
      |> List.map ~f:(fun (n, v) -> key n, v)
      |> cases
           ~default:
             (pick
                (List.map2_exn i.status other_irqs ~f:(fun s irq ->
                   engine_read read_addr (s, irq)))
                ~zero:(zero Isa.data_bits))
           read_addr
    in
    let%hw rx_head =
      pick (List.map i.status ~f:(fun s -> s.rx_head)) ~zero:(zero Isa.data_bits)
    in
    (* live, since a word loaded early would repeat the entry just popped *)
    let%hw tx_word =
      mux2 (at Reg.rx) rx_head @@ mux2 (at Reg.stamp_pins_hi) stamp_pins_hi word.value
    in
    let spi =
      Host_spi.hierarchical
        scope
        { clocking = i.clocking
        ; sck = i.sck
        ; mosi = i.mosi
        ; cs_n = i.cs_n
        ; tx_byte = mux2 (sm.is Low) tx_word.:[7, 0] tx_word.:[15, 8]
        }
    in
    spi_rx_byte <-- spi.rx_byte;
    let%hw value = high.value @: spi.rx_byte in
    (* a running engine keeps the configuration its program was loaded and checked with *)
    let config_writes =
      List.concat_mapi
        (List.zip_exn configs i.status)
        ~f:(fun engine (config, (status : _ Status.t)) ->
          List.map2_exn
            (Engine.Config.to_list
               (Engine.Config.map2 Engine.Config.port_widths config ~f:(fun w v -> w, v)))
            Reg.configs
            ~f:(fun (width, v) reg ->
              Always.(
                when_
                  (mine engine (at reg) &: status.halted)
                  [ v <-- sel_bottom value ~width ])))
    in
    let select_write =
      Option.map select ~f:(fun select ->
        Always.(when_ (at Reg.select) [ select <-- sel_bottom value ~width:select_bits ]))
      |> Option.to_list
    in
    Always.(
      compile
        [ when_ spi.frame_start [ sm.set_next Command ]
        ; when_
            spi.rx_valid
            [ sm.switch
                [ Command, [ cmd <-- spi.rx_byte; word <-- read_value; sm.set_next High ]
                ; High, [ high <-- spi.rx_byte; sm.set_next Low ]
                ; ( Low
                  , [ if_ is_write [ write <-- vdd ] [ read_done <-- vdd ]
                    ; sm.set_next High
                    ] )
                ]
            ]
        ; when_ read_done.value [ word <-- read_value ]
        ; when_
            write.value
            ([ when_
                 (at Reg.program_addr)
                 [ program_addr <-- sel_bottom value ~width:Isa.pc_bits ]
             ; when_ (at Reg.program) [ program_addr <-- program_addr.value +:. 1 ]
             ; when_
                 (at Reg.data_addr)
                 [ data_addr <-- sel_bottom value ~width:Isa.data_addr_bits ]
             ; when_ (at Reg.data) [ data_addr <-- data_addr.value +:. 1 ]
             ; when_
                 (at Reg.check_base)
                 [ check_base <-- sel_bottom value ~width:Isa.data_addr_bits ]
             ; when_ (at Reg.check_loaded) [ check_loaded <-- value ]
             ; when_ (at Reg.check_flags) [ check_flags <-- sel_bottom value ~width:3 ]
             ; when_
                 (at Reg.line_addr)
                 [ line_addr <-- sel_bottom value ~width:Line_code.address_bits ]
             ; when_ (at Reg.line) [ line_addr <-- line_addr.value +:. 1 ]
             ; when_
                 (at Reg.frame_control)
                 [ frame_fifty <-- value.:(1)
                 ; frame_pin <-- value.:[Frame_rx.pin_bits + 1, 2]
                 ; frame_usb <-- value.:(Frame_rx.pin_bits + 2)
                 ; frame_owner
                   <-- value.:[Frame_rx.pin_bits + 2 + owner_bits, Frame_rx.pin_bits + 3]
                 ]
             ; when_
                 (at Reg.frame_base)
                 [ frame_base <-- sel_bottom value ~width:Isa.data_addr_bits ]
             ; when_
                 (at Reg.stamp_mask)
                 [ stamp_mask <-- stamp_mask.value.:[Isa.num_pins - 1, 16] @: value ]
             ; when_
                 (at Reg.stamp_control)
                 [ stamp_mask
                   <-- value.:[Isa.num_pins - 17, 0] @: stamp_mask.value.:[15, 0]
                 ; stamp_engine <-- value.:(Isa.num_pins - 16)
                 ]
             ]
             @ select_write
             @ config_writes)
        ]);
    let strobe n = write.value &: at n in
    let%hw writes_config =
      write.value &: (List.map Reg.configs ~f:at |> List.reduce_exn ~f:( |: ))
    in
    { O.miso = spi.miso
    ; engines =
        List.mapi config_values ~f:(fun n config ->
          let mine = mine n in
          { Engine.Host.config
          ; start = mine (strobe Reg.control &: value.:(0))
          ; clear_irq = mine (strobe Reg.control &: value.:(1))
          ; stop = mine (strobe Reg.control &: value.:(2))
          ; flush = mine (strobe Reg.control &: value.:(3))
          ; data_write =
              { valid = mine (strobe Reg.data); addr = data_addr.value; data = value }
          ; program_write =
              { valid = mine (strobe Reg.program)
              ; addr = program_addr.value
              ; data = value
              }
          ; tx = { valid = mine (strobe Reg.tx); value }
          ; rx_pop = mine (read_done.value &: at Reg.rx)
          ; check = mine (strobe Reg.control &: value.:(4))
          ; config_written = mine writes_config &: (List.nth_exn i.status n).halted
          ; line_write =
              { valid = mine (strobe Reg.line); addr = line_addr.value; data = value }
          })
    ; check_setup =
        { base = check_base.value
        ; loaded = { valid = check_flags.value.:(0); value = check_loaded.value }
        ; floor = check_flags.value.:(2)
        ; single_edge = check_flags.value.:(1)
        }
    ; start_all = strobe Reg.control &: value.:(5)
    ; frame =
        { (* a cycle late, so it arms the receiver that the same write selects *)
          arm = reg spec (strobe Reg.frame_control &: value.:(0))
        ; base = frame_base.value
        ; fifty = frame_fifty.value
        }
    ; frame_pin = frame_pin.value
    ; frame_usb = frame_usb.value
    ; frame_owner = frame_owner.value
    ; stamps =
        { mask = stamp_mask.value
        ; engine = stamp_engine.value
        ; flush = strobe Reg.stamp_mask |: strobe Reg.stamp_control
        ; pop = read_done.value &: at Reg.stamp_pins_hi
        }
    }
  ;;

  let hierarchical ?instance scope i =
    let module H = Hierarchy.In_scope (I) (O) in
    H.hierarchical ?instance ~scope ~name:"host_port" create i
  ;;
end
