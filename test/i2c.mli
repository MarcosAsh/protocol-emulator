(** I2C: a master the host drives one byte per word, the same master waiting on a slave
    that stretches SCL, a slave, and a logger that reads a slave and sends each byte over
    UART. *)

open! Core
open Protocol_emulator

val sda : int
val scl : int

(** Master with an SCL quarter period of [quarter] cycles. It first clears the bus
    (UM10204 3.1.16): up to nine SCL pulses while SDA reads low, then a START and a STOP. *)
val master : quarter:int -> string

(** The master without the bus clear, as the bench's marked copy runs it. *)
val master_without_bus_clear : quarter:int -> string

(** [master] with the quarter period from the host as its first word, for buses slower
    than a 31-cycle quarter (the longest [set] can make). *)
val master_host_rate : string

(** [master_host_rate] without the bus clear. Its START then STOP is read by [slave] as
    the first bit of an address, so use it on a bus no outside slave can hold. *)
val master_host_rate_without_bus_clear : string

(** [master_host_rate] with each START held and each repeated START and STOP set up for
    [quarters] quarter periods where it has one (UM10204: 3 Standard-mode, 2 Fast-mode).
    Without [clear_bus] it starts at [idle]. [high] and [low] are newline-ended
    instructions with the level's side-set that cut SCL short, [sub t] by 7 at most. *)
val master_host_rate_held
  :  ?clear_bus:bool
  -> ?high:string
  -> ?low:string
  -> quarters:int
  -> unit
  -> string

val config : Program_config.t

(** [master] under [stretch_config], each SCL high timed from the poll that sees it, 0 to
    3 cycles after the input. SCL low after 65536 polls, or at an idle bus, lets both
    lines go and answers 0xffff up to a START word. The bus clear ignores SCL. *)
val master_stretch : quarter:int -> string

(** [master_stretch] with the quarter from the host, as [master_host_rate]. *)
val master_stretch_host_rate : string

(** [config] with SCL the jump pin, and [mov pins] reading SDA alone. *)
val stretch_config : Program_config.t

(** Slave. The host sends [address lsl 1] first, then reads every byte the master writes
    to that address and supplies every byte it reads. A START or STOP anywhere in a byte
    resets it (UM10204 3.1.10), and a byte cut short is not pushed. SDA has to fall 13
    cycles after SCL rises for a repeated START (UM10204: 29 in Fast-mode at 48 MHz). *)
val slave : Timed_program.t

val slave_config : Program_config.t

(** Reads bytes from the slave at 0x50 and logs each one over UART on [logger_uart_pin],
    with a quarter period of 8 and a bit period of 16. *)
val logger : Timed_program.t

val logger_uart_pin : int
val logger_config : Program_config.t

(** Listens to an I2C bus and, for every START or repeated START, pushes the cycles from
    SDA's fall to SCL's (UM10204's t_HD;STA), low 16 bits. Drives no pin. A START that
    finds the rx fifo full is dropped. *)
val start_hold : sda:int -> scl:int -> string

val start_hold_config : scl:int -> Program_config.t

(** A host word for [master]: start[15] read[14] data[13:6] stop[5]. A read without stop
    is ACKed, so the slave drives its next byte. If that begins with a 0, or the slave has
    none queued and faults, a START right after puts none on the bus, and its address can
    still read back as ACKed. End a read with stop before the next START. *)
val word : ?start:bool -> ?read:bool -> ?stop:bool -> int -> int

(** The quarters for Standard-mode (121, 99.2 kHz) and Fast-mode (32, 375 kHz): the
    fastest UM10204's limits allow at 48 MHz with an even clock. *)
val standard_quarter : int

val fast_quarter : int

(** [master] and [slave] on wires 20 (SDA) and 21 (SCL) via [On_wire.open_drain_on_wire],
    with the master lacking its bus clear. Host words are theirs. *)
val wire_sda : int

val wire_scl : int
val master_on_wires : string
val master_on_wires_config : Program_config.t
val slave_on_wires : string
val slave_on_wires_config : Program_config.t

(** [config] with SCL on the bench's IO2, SDA on IO3, and [jmp_pin]. *)
val on_bench_pins : jmp_pin:int -> Program_config.t -> Program_config.t

val protocol : Protocol.t
