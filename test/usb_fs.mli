(** USB full speed: a device on engine 0, fed every packet by [Usb_frame_rx] (re-armed),
    that answers from records the host loads into the data memory before the start. *)

open! Core
open Protocol_emulator

(** D+ is IO0 and D- is IO1. The receiver's finished, good and receiving are status pins. *)
val dp_pin : int

val dm_pin : int

(** Out through the line table's NRZI on D+, with D- its complement. Set on both, so SE0
    and J go out as they are. *)
val config : Program_config.t

val line_table : Line_code.t

(** Where the receiver lands each packet. *)
val rx_base : int

(** The records the program reads at fixed places, and where a host's may start. *)
val nak_record : int

val ack_record : int
val first_record : int

(** Cycles from the [mov t, now] after a good packet to the deadline the reply's SYNC
    starts at, on every way to a reply. *)
val turnaround : int

(** The device. Host sends its endpoint 0 IN token word first. An IN matching the pending
    reply's token word gets its record if in the fifo, else a NAK. A SETUP or OUT to
    endpoint 0 readies an ACK. With nothing pending it takes the next fifo word: a reply's
    IN token word and record address, or another IN token word, the new address.

    With the rx fifo full a SETUP gets no answer, as USB allows it no NAK, and an OUT gets
    a NAK, so the host sends either again. The ACK goes out before the program can tell
    that only part of a SETUP's five words fit, and then the push overflows, a fault. *)
val device : string

(** The firmware that sends a reply from the record at x, its SYNC [turnaround] cycles
    after [t], then jumps to [then_]. *)
val send_data : name:string -> then_:string -> string list

(** A handshake's record: its PID after SYNC as line bits. The line table adds the NRZI. *)
val record : int list -> int list

(** A reply's record from its PID and data: the data bits plus one (0 for a handshake),
    SYNC and the PID, then the data, two bytes per word, first lowest. The chip adds a
    data packet's CRC-16 and the stuffing. *)
val data_record : int list -> int list

(** The token word a reply for an IN to this address and endpoint waits behind. *)
val in_token : address:int -> endpoint:int -> int

(** The data memory the host loads: NAK and ACK at their fixed places, then a record for
    each data packet, given as its PID and data. *)
module Layout : sig
  type t =
    { words : int array
    ; addresses : (int list * int) list
    }

  val create : int list list -> t
  val address : t -> int list -> int
end

(** Certified with the data memory read as anything, as packets land in it, and the core
    within 84 ms of its deadline, since it waits on the bus for as long as the host is
    quiet. *)
val certified : Certified.t

(** The device at the pins with a full speed host. It is in [Pin_scenarios.all] and not in
    [protocol], since [Protocol.lockstep] runs a protocol's scenarios on an engine with no
    receiver beside it. *)
val scenario : Pin_trace.Scenario.t

val protocol : Protocol.t
