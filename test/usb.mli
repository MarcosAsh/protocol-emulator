(** USB low speed: a transmitter, a receiver and a device on the core, plus a host port
    and the demo board around a [Machine] that runs [device], with D+ and D- as a shared
    wire. The host side sends tokens and data and listens. The board side reads the words
    the core pushes, answers requests from a table of descriptors after [latency] cycles
    (which makes the core send NAKs), and reloads the core when the address changes. *)

open! Core
open Protocol_emulator

(** Low speed USB packets with the core's CRC and stuff counter. Host words: the bit
    period once, then per packet SYNC, PID, data bytes less one, and the data. *)
val tx : Timed_program.t

val dp_pin : int
val dm_pin : int
val config : Program_config.t

(** Receives low speed packets on [rx_dp_pin] and [rx_dm_pin]: one host word per byte (the
    byte in the high half), then the CRC register as a final word. *)
val rx : half_period:int -> string

val rx_dm_pin : int
val rx_dp_pin : int
val rx_config : Program_config.t

(** USB low speed device for [address], endpoints 0 and 1. The host sends the bit period
    first. Only data right after our SETUP or OUT goes to the host, tag 1 (DATA0) or 2
    (DATA1) first, ACKed if the CRC is good. Our IN gets a NAK 2.5 bit times after its
    EOP, or the queued reply, whose ACK is tag 3. D+ is IO0, D- IO1.

    Tag 4 says a reply is gone, as an IN on the other endpoint found it or the packet
    after it was not its ACK. *)
val device : address:int -> half_period:int -> string

(** Starts at address zero. Append [device_token ~address ~endpoint:0] to each IN reply.
    The core takes that address on ACK. A nonzero sixth SETUP word means a bad CRC. *)
val live_device : half_period:int -> string

(** The sixteen bits after the PID, including CRC5, first bit in the high position. *)
val device_token : address:int -> endpoint:int -> int

val device_dp_pin : int
val device_dm_pin : int
val device_config : Program_config.t

module Request : sig
  type t =
    { request_type : int
    ; request : int
    ; value : int
    ; index : int
    ; length : int
    }

  val get_descriptor : ?interface:bool -> kind:int -> length:int -> unit -> t
  val set_address : int -> t
  val set_configuration : int -> t
end

type t

(** Cycles per bit at 48 MHz. *)
val bit_period : int

(** PIDs, with their check bits. *)
val ack : int

val nak : int
val data0 : int
val data1 : int

(** A token's bytes after SYNC, PID first, CRC5 last. *)
val token : address:int -> pid:int -> endpoint:int -> int list

(** A data packet's bytes after SYNC, PID first, CRC16 last. *)
val data : pid:int -> int list -> int list

(** The words a board queues to answer an IN on [endpoint] with [payload]. *)
val reply : endpoint:int -> pid:int -> int list -> int list

(** [descriptors] by descriptor type. *)
val create
  :  ?reset_cycles:int
  -> descriptors:(int * int list) list
  -> latency:int
  -> unit
  -> t

(** The host holds SE0 long enough for a bus reset. The board sees it on the wire and
    reloads the core for address 0. *)
val reset : t -> unit

(** A control read: SETUP, IN until the data is complete, the status OUT. *)
val control_in : t -> Request.t -> int list

(** A control write with no data: SETUP and the status IN. *)
val control_out : t -> Request.t -> unit

(** The board queues a report for the next IN on the interrupt endpoint. *)
val report : t -> int list -> unit

(** One IN; [None] is a NAK. With [lose_ack] the device never gets the host's ACK. *)
val interrupt_in : ?lose_ack:bool -> t -> endpoint:int -> int list option

(** What each load of the core saw, in order: the address it was assembled for and, per
    cycle, the input pins and the word the board wrote, if any. Enough to run the same
    thing again somewhere else. *)
val recording : t -> (int * (int * int option) list) list

val naks : t -> int
val faults : t -> Machine.Fault.t

(** A low speed host at the pins. Swap [dp] and [dm] for a full speed one. It sends each
    group of packets at its cycle, three bit times apart, and an ACK two bit times after
    each data packet the device sends. *)
val host_on
  :  dp:int
  -> dm:int
  -> bit_period:int
  -> (int * int list list) list
  -> unit
  -> Pin_trace.Peer.t

val protocol : Protocol.t
