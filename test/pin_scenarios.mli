(** The firmwares the replay runs at the pins: every protocol's in [Library], then the
    wrapped loop, a program that polls both fifos while the host keeps the SPI port busy,
    the bridge and the full speed USB device. *)

open! Core

val all : Pin_trace.Scenario.t list
