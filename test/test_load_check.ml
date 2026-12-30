open! Core
open! Hardcaml
open Protocol_emulator

let base = 0

let memory words =
  let words = Array.of_list words in
  fun at -> if at < Array.length words then words.(at) else 0
;;

let certify (case : Firmware_inventory.t) =
  let config = Timed_program.config case.timed in
  let words = Timed_program.words case.timed in
  let table = Kernel.Table.of_analyser (Timed_program.rows case.timed) in
  let certificate = Load_check.of_table ~config ~words table |> ok_exn in
  config, words, Load_check.to_words certificate
;;

let walk (case : Firmware_inventory.t) ~config ~words ~certificate =
  Load_check.walk
    ?loaded:case.period
    ~floor:case.floor
    ~single_capture_edge:case.single_capture_edge
    ~config
    ~words
    ~memory:(memory certificate)
    ~base
    ()
;;

(* Each firmware's certificate, as the host would write it, and the chip's verdict on it.
   Where the walk accepts, the kernel accepts the rows it held, so the kernel's theorem
   covers the run. *)
let%expect_test "every firmware against the chip's walk" =
  printf "%-26s %5s  %5s  %s\n" "firmware" "words" "table" "walk";
  List.iter Firmware_inventory.all ~f:(fun case ->
    let config, words, certificate = certify case in
    let verdict =
      match walk case ~config ~words ~certificate with
      | Error { pc; reason } -> sprintf "refused at %d: %s" pc reason
      | Ok rows ->
        (match
           Kernel.check
             ?period:(if case.floor then None else case.period)
             ?period_floor:(if case.floor then case.period else None)
             ~single_capture_edge:case.single_capture_edge
             ~config
             ~words
             rows
         with
         | Ok () -> "accepted"
         | Error e ->
           "accepted, BUT the kernel refuses its rows: " ^ Error.to_string_hum e)
    in
    printf
      "%-26s %5d  %5d  %s\n"
      case.name
      (List.length words)
      (List.length certificate)
      verdict);
  [%expect
    {|
    firmware                   words  table  walk
    uart_tx                       15     15  accepted
    uart_tx16                     15     15  accepted
    uart_tx_host_rate             17     15  accepted
    uart_rx                       19     20  accepted
    uart_rx_host_rate             22     18  accepted
    spi_master                    16     15  accepted
    spi_slave                      6      5  accepted
    i2c_master                    99     80  accepted
    i2c_slave                     88     65  accepted
    i2c_logger                    73     40  accepted
    i2c_master_standard          113     77  accepted
    i2c_master_fast              107     77  accepted
    i2c_master_standard_asym     121     80  accepted
    i2c_master_fast_asym         111     80  accepted
    i2c_controller_wire           87     63  accepted
    i2c_target_wire               88     65  accepted
    usb_tx                        67     84  accepted
    usb_rx                        92    102  accepted
    usb_device                   470    503  accepted
    edge_meter                    12     10  accepted
    ws2812                        32     48  accepted
    ws2812_standard               32     48  accepted
    ethernet                      38     42  accepted
    one_wire                      48     49  accepted
    ps2                           65     40  accepted
    jtag                          15     15  accepted
    can                           56     73  accepted
    dshot600                      21     28  accepted
    sent                          83     58  accepted
    cec                           71     93  accepted
    spi_cs_mode0                  43     25  accepted
    spi_cs_mode1                  43     25  accepted
    spi_cs_mode2                  43     25  accepted
    spi_cs_mode3                  43     25  accepted
    spi_cs_mode0_default_pins     43     25  accepted
    spi_cs_mode1_default_pins     43     25  accepted
    spi_cs_mode2_default_pins     43     25  accepted
    spi_cs_mode3_default_pins     43     25  accepted
    spi_target_mode0              47     35  accepted
    spi_target_mode1              47     39  accepted
    spi_target_mode2              45     43  accepted
    spi_target_mode3              45     45  accepted
    spi_target_fast_mode0         63     47  accepted
    spi_target_fast_mode1         73     50  accepted
    spi_target_fast_mode2         63     47  accepted
    spi_target_fast_mode3         73     50  accepted
    swd                          232    179  accepted
    table                        112     87  accepted
    table_open_drain             112     87  accepted
    nec_tx                        80     91  accepted
    nec_rx                        37     39  accepted
    snorble                       84     40  accepted
    plinkoo                       90     49  accepted
    microwire                     69     55  accepted
    ir_rc6                        64     67  accepted
    caliper                       57     74  accepted
    xy2_100                       35     26  accepted
    lfast                         64     15  accepted
    tdm_audio                    117     80  accepted
    usb_fs_device                251    132  accepted
    dali                          34     35  accepted
    lin                           60     48  accepted
    spdif                        108     85  accepted
    usb_power_delivery           113     57  accepted
    dmx512                        51     37  accepted
    wiegand                       32     37  accepted
    swd_blind                     22     29  accepted
    ir_nec                       107    123  accepted
    tlc5620                       27     22  accepted
    modbus_rtu                    28     31  accepted
    avr_isp                       47     23  accepted
    midi                          17     15  accepted
    asm/blink                      4      5  accepted
    asm/crc_send                  12     12  accepted
    asm/data_stream                4      5  accepted
    asm/edge_logger_echo          13     11  accepted
    asm/edge_logger_wire           8      8  accepted
    asm/ethernet                  38     42  accepted
    asm/ethernet_rx                9      5  accepted
    asm/fault_release              7      2  accepted
    asm/fault_release_low          6      2  accepted
    asm/i2c_master_marked         84     66  accepted
    asm/i2c_start_watch           10      7  accepted
    asm/quiet_watch               23     18  refused at 8: in time
    asm/quiet_watch_slow          25     18  refused at 10: in time
    asm/scl_rise                  12      5  accepted
    asm/scrub                      4      2  accepted
    asm/self_check_wire           69     47  accepted
    asm/spacewire_rx              14      5  accepted
    asm/spacewire_tx              21     24  accepted
    asm/uart_rx_wire              19     20  accepted
    asm/uart_tx                   15     15  accepted
    asm/uart_tx_host_rate         17     15  accepted
    asm/wrapped_loop               5     10  accepted
    bench/uart_tx_9600            17     15  accepted
    bench/uart_tx_19200           17     15  accepted
    bench/uart_tx_38400           17     15  accepted
    bench/uart_tx_57600           17     15  accepted
    bench/uart_tx_115200          17     15  accepted
    bench/uart_tx_230400          17     15  accepted
    bench/i2c_master             101     80  accepted
    bench/i2c_master_stretch     169    134  accepted
    bench/start_hold               9      2  accepted
    bench/i2c_standard           113     80  accepted
    bench/i2c_fast               107     80  accepted
    bench/i2c_standard_asym      121     80  accepted
    bench/i2c_fast_asym          111     80  accepted
    bench/sk6812                  35     58  accepted
    bench/ethernet                38     42  accepted
    bench/one_wire                48     49  accepted
    bench/ps2                     65     40  accepted
    bench/can                     58     80  accepted
    bench/can_sender              66     81  accepted
    bench/can_receiver           267    305  accepted
    bench/cec                     71     93  accepted
    bench/spi_cs_mode0            43     25  accepted
    bench/spi_cs_mode1            43     25  accepted
    bench/spi_cs_mode2            43     25  accepted
    bench/spi_cs_mode3            43     25  accepted
    bench/swd                    232    179  accepted
    bench/nec_tx                  80     91  accepted
    bench/nec_rx                  37     39  accepted
    bench/snorble                 84     40  accepted
    bench/microwire               69     55  accepted
    bench/ir_rc6                  64     67  accepted
    bench/caliper                 57     74  accepted
    bench/xy2_100                 35     26  accepted
    bench/lfast                   64     15  accepted
    bench/tdm_audio              117     80  accepted
    bench/dali                    34     35  accepted
    bench/lin                     60     48  accepted
    bench/spdif                  108     85  accepted
    bench/usb_power_delivery     113     57  accepted
    bench/dmx512                  51     37  accepted
    bench/wiegand                 32     37  accepted
    bench/swd_blind               22     29  accepted
    bench/ir_nec                 107    123  accepted
    bench/tlc5620                 27     22  accepted
    bench/modbus_rtu              28     31  accepted
    bench/avr_isp                 47     23  accepted
    bench/midi                    17     15  accepted
    |}]
;;

let uart_tx =
  List.find_exn Firmware_inventory.all ~f:(fun c -> String.equal c.name "uart_tx")
;;

(* The chip checks the program in its own memory. A certificate for one program doesn't
   pass another, and a table that's out of order or short is refused. *)
let%expect_test "the walk refuses what it was not given" =
  let config, words, certificate = certify uart_tx in
  let show what result =
    printf
      "%s: %s\n"
      what
      (match result with
       | Ok _ -> "accepted"
       | Error { Load_check.Rejection.pc; reason } ->
         sprintf "refused at %d: %s" pc reason)
  in
  show "as written" (walk uart_tx ~config ~words ~certificate);
  (* the README's late firmware: the bit loop's out given 13 cycles of delay *)
  let late =
    String.substr_replace_first
      (Timed_program.source uart_tx.timed)
      ~pattern:"out pins, 1"
      ~with_:"out pins, 1 [13]"
    |> Asm.assemble
    |> ok_exn
    |> Asm.Program.words
    |> ok_exn
  in
  show "out pins, 1 [13]" (walk uart_tx ~config ~words:late ~certificate);
  let count = List.hd_exn certificate in
  show
    "an entry left off"
    (walk uart_tx ~config ~words ~certificate:((count - 1) :: List.tl_exn certificate));
  show
    "an entry twice"
    (walk
       uart_tx
       ~config
       ~words
       ~certificate:
         ((count + 1)
          :: List.nth_exn certificate 1
          :: (List.sub certificate ~pos:2 ~len:3 @ List.drop certificate 2)));
  [%expect
    {|
    as written: accepted
    out pins, 1 [13]: refused at 10: target phase
    an entry left off: refused at 1: next period
    an entry twice: refused at 2: a table entry out of order
    |}]
;;

(* A floor lets the host load any period from it up. A certificate made for exactly that
   period fails when the rows pin it to a point, and passes again only where the analyser
   widened them from the start. *)
let%expect_test "a floor certificate's rows, not an exact one's, hold every load above it"
  =
  let case =
    List.find_exn Firmware_inventory.all ~f:(fun c ->
      String.equal c.name "asm/uart_tx_host_rate")
  in
  let config, words, certificate = certify case in
  let verdict ~floor =
    match
      Load_check.walk
        ?loaded:case.period
        ~floor
        ~config
        ~words
        ~memory:(memory certificate)
        ~base
        ()
    with
    | Ok _ -> "accepted"
    | Error { pc; reason } -> sprintf "refused at %d: %s" pc reason
  in
  printf "exact: %s\nas a floor: %s\n" (verdict ~floor:false) (verdict ~floor:true);
  [%expect {|
    exact: accepted
    as a floor: refused at 3: next period
    |}]
;;

(* USB's device address is in its words and gets patched at SET_ADDRESS. A certificate for
   address 0, with x and y left whole, passes every address's program, so the chip checks
   a patch against the certificate already in its data memory. *)
let%expect_test "one usb certificate serves every address" =
  let config = Usb.device_config in
  let program address =
    Asm.assemble (Usb.device ~address ~half_period:16)
    |> ok_exn
    |> Asm.Program.words
    |> ok_exn
  in
  let certificate =
    Load_check.of_program
      ~registers_whole:true
      ~period:32
      ~single_capture_edge:true
      ~config
      (program 0)
    |> ok_exn
    |> Load_check.to_words
  in
  let refused =
    List.filter (List.range 0 128) ~f:(fun address ->
      Result.is_error
        (Load_check.walk
           ~loaded:32
           ~single_capture_edge:true
           ~config
           ~words:(program address)
           ~memory:(memory certificate)
           ~base
           ()))
  in
  print_s [%message (List.length certificate : int) (refused : int list)];
  [%expect {| (("List.length certificate" 483) (refused ())) |}]
;;

(* A program of 510 jumps, each to one of [targets] places. The host refuses to make a
   certificate longer than the data memory, since the chip would read it wrapped. *)
let%expect_test "a certificate past the data memory's end is refused" =
  List.iter [ 2; 250 ] ~f:(fun targets ->
    let source =
      "    set x, 31\n"
      ^ String.concat
          (List.init 510 ~f:(fun n ->
             let k = n + 1 in
             sprintf
               "l%d:\n    jmp x--, l%d\n"
               k
               (1 + (k * 37 % targets * (510 / targets)))))
      ^ "l511:\n    jmp l1\n"
    in
    let words = Asm.assemble source |> ok_exn |> Asm.Program.words |> ok_exn in
    match Load_check.of_program ~config:Program_config.default words with
    | Ok certificate ->
      printf
        "%d targets: %d words\n"
        targets
        (List.length (Load_check.to_words certificate))
    | Error error -> printf "%d targets: %s\n" targets (Error.to_string_hum error));
  [%expect
    {|
    2 targets: 10 words
    250 targets: ("the certificate outgrows the data memory" (length 758) (data_words 512))
    |}]
;;
