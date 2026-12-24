# Architecture

![the host port, two engines, their program SRAMs and the shared data SRAM](architecture.svg)

The host talks to the chip over SPI on 4 pins. Each of the two engines runs its own program
from its own 512 x 16 SRAM, and the two take turns at a data SRAM they share. The
[datasheet](datasheet.md) has the instruction set, the pins and the host's registers.

## Deadlines

Each core has a 24-bit clock, a deadline register `t` and a period `p`. `wait t+` releases
on the exact cycle of the deadline and moves it on by one period, so a frame never drifts.
A UART bit or an I2C hold time is a deadline written in the program, not a count of
instructions you hope adds up.

## The kernel

A small kernel checks a certificate of each program's timing and refuses anything it can't
check. The chip runs that check itself before it starts an engine. The checker is
`src/kernel_types.ml`, `kernel_step.ml`, `kernel_accepts.ml` and `kernel_table.ml`, 1,837
lines. The chip's own check is `src/load_check.ml` and `load_checker.ml`.
[Verification](verification.md) says what it guarantees, and under which assumptions.

The chip's check is the stricter one, because its certificates leave out two kinds of row the
host's kernel can use. `assemble` prints both verdicts, and the `chip:` line decides whether
a program starts.

## One piece of Hardcaml, two uses

Every deadline release comes from one compare, in `src/deadline.ml`:

```ocaml
module Make (Comb : Comb.S) = struct
  open Comb

  let phase ~now ~t = now -: t
  let release ~now ~t = ~:(msb (phase ~now ~t))
  let late ~now ~t = release ~now ~t &: (phase ~now ~t <>:. 0)
end
```

The engine builds it from `Signal`, so it becomes gates on the chip. `test/test_deadline.ml`
builds the same functor from `Comb_gates` and has a SAT solver prove, for every value of the
clock and the deadline, that release means `now - t >= 0` as a signed number, wrapping and
all. The chip and the proof can't drift apart because they're the same code.
