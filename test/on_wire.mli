(** Firmware moved between pins. A wire is the OR of what the engines drive on it, so an
    open drain line rides on one as its pull, 1 while an engine holds the line low. *)

open! Core

(** Open drain firmware moved from pads to wires, [pins] mapping each pad to its wire.
    Drives of [pindirs] become drives of [pins], waits and jumps on a line take the other
    level, each [mov] from the pins reads the wires inverted, bits above [in_count] as
    ones, and each [in pins] does so through [y]. Same program and host words. Nothing may
    sit in [y] across an [in pins]. Raises on any other use of a pin. *)
val open_drain_on_wire : pins:(int * int) list -> string -> string

(** The pins a firmware's waits name, moved by [pins] like the rest of its configuration. *)
val move_pins : pins:(int * int) list -> string -> string
