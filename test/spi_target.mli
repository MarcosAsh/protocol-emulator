(** SPI target in any of the four modes, MSB first. It shifts only while CS is low, drives
    MISO to 0 while CS is high, and pushes each byte it takes. CS rising inside a byte
    drops that byte's bits and reply. Replies are host words [byte lsl 8], fetched as the
    previous byte ends (or at the start). A reply the frame never clocks is kept for the
    next frame's first byte. With none queued the reply is 0xff. *)

open! Core
open Protocol_emulator

(** [sck] has to be [mosi + 1]: between bytes one read of the two tells the next byte's
    leading edge from MOSI. *)
module Pins : sig
  type t =
    { mosi : int
    ; sck : int
    ; cs : int
    ; miso : int
    }
end

(** IN1 to IN3, MISO on OUT0. *)
val pads : Pins.t

val config : Pins.t -> Program_config.t
val firmware : mode:Spi_cs.Mode.t -> Pins.t -> string

(** Smallest SCK half period in cycles, with CS at any distance from SCK that
    [shortest_cs_gap] allows. *)
val shortest_half : int

(** Either edge of CS has to be this many cycles from SCK's nearest edge, with SCK idle.
    For [firmware] and [fast]. *)
val shortest_cs_gap : int

(** CS has to stay high for this many cycles between frames. For [firmware] and [fast]. *)
val shortest_deselect : int

(** A faster [firmware]: each MISO bit goes out as soon as the controller has sampled the
    one before, and its poll finds an SCK edge within seven cycles. Same bytes, replies
    and frames. CS has to be [mosi + 2]. *)
val fast : mode:Spi_cs.Mode.t -> Pins.t -> string

val fast_config : Pins.t -> Program_config.t

(** As [shortest_half], for [fast]. *)
val fast_shortest_half : int

(** A target in each mode on [pads], certified: none waits on a deadline. Its runs against
    [Spi_cs.master] are in [Both_roles]. *)
val protocol : Protocol.t
