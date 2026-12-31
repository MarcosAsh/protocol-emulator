<img src="docs/cat.svg" width="96" align="right" alt="the carrier board's surprised cat">

# protocol-emulator: proved on time, or it doesn't run

This is a small chip that bit-bangs protocols from firmware. If a program fails its timing
check, the chip won't start it. It's written in Hardcaml for Jane Street's protocol emulator
ASIC competition and built on IHP CMOS5L through Tiny Tapeout, in 8 x 4 tiles at 48 MHz.

[Watch the demo on YouTube (7 min)](https://youtu.be/0gLVKmCeBdY)

[![the hardened die, each cell coloured by its block](docs/die.png)](https://marcosash.github.io/protocol-emulator/die/)

The layout, coloured by block. The [live die](https://marcosash.github.io/protocol-emulator/die/)
shows its wires switching.

## Protocols it wasn't built for

The competition asks for flexibility first, so I froze one FPGA build and tried 14 protocols my
library didn't have. A public random beacon drew six. I'd sealed the other eight by hash a month
before.

Eleven passed on the board the first time. DMX512 and S/PDIF passed on a rerun with the same
firmware, once the test gave sigrok a clean start. LIN sent its header with nothing on the bench
to answer it, and the second engine [answered it later](docs/flexibility.md#a-lin-reply-on-the-same-fpga).
On 30 December I ran the same firmware on the final RTL and got 13 passes and the LIN header.

Eight of the 14 have timing limits that constrain the test. [Flexibility](docs/flexibility.md)
has a table with each result.

An AI model could have seen all of those in training, so I had Codex invent
[24 timed exchanges](docs/flexibility.md#twenty-four-invented-exchanges). It knew the wire
and its limits but nothing about the chip. Fresh Claude agents wrote the firmware with the
chip's docs and a simulator. All 24 passed their first scored run on the same build. I ran
both models and set those limits, so it isn't an outside test.

## Both sides of a bus

I ran both cores at once, each with its own certified program. Engine 0 was the controller and
engine 1 the target. The wires between them don't reach a pad, so no outside part was on the
bus. The 100 and 400 kHz I2C modes ran at 99.2 and 375 kHz. I also tried SPI modes 0 to 3 and
UART at six rates from 9600 to 230400 baud. [CI runs all 12 on the
RTL](test/test_both_roles.ml). All 12 passed [on the FPGA](python/demo_both_roles.py) on 19
November. In separate tests over the pins, my LIN responder answered a Pico and a Linux PC
enumerated my USB device.

## How it works

Two small cores drive the pins from firmware, much like the RP2040's PIO. The difference is
time. Each core has a 24-bit clock, a deadline register `t` and a period `p`. `wait t+`
releases on the exact cycle of the deadline and moves it on by one period, so a frame never
drifts. You write a UART bit or an I2C hold time as a deadline, so you don't count instructions to
hit it.

A small kernel checks a certificate of each program's timing and refuses anything it can't
check. The kernel is proved against the RTL. If it accepts a program, that program never
misses a deadline on its core, under [stated assumptions](docs/verification.md#what-is-not-proved).
It can still send the wrong bits, and the proof can't see how slowly a wire rises.

The chip runs that check itself. Before it lets an engine start, it walks the program
against its certificate, and it refuses the start if the walk fails. If a deadline is ever
missed anyway, the engine lets go of its pins and halts, and that is proved too. The chip
also takes USB full speed packets off the pins into the data memory with their CRCs
checked, and 10BASE-T frames when clocked at 40 or 50 MHz. USB needs 48 MHz, so one clock
can't do both.

There's no silicon yet, so every board result is from the FPGA.

![from firmware to silicon](docs/chain.svg)

## A timing bug is a compile error

This is the bit loop of `test/uart_tx.asm`, a UART transmitter at 16 cycles a bit. `wait t+`
holds until the deadline, then moves it on by one period.

```
bit:
    wait t+
    out pins, 1
    jmp x--, bit
```

Try [12 cycles of delay](https://marcosash.github.io/protocol-emulator/playground/?delay=12)
on the `out`. The loop fits exactly. With
[13 cycles](https://marcosash.github.io/protocol-emulator/playground/?delay=13)
the analyser refuses it. Press "Ignore the warning and try loading anyway" to run
the chip's load check in your browser. You edited instruction 9. Why does the model
stop at 8?

```
$ dune exec -- bin/generate.exe assemble late.asm
late.asm: 3 of 3 deadline waits may be missed
  8  wait t+                      phase -13..?  slack ?..13  MAY MISS
```

## At a glance

| | | Source |
|---|---|---|
| Process | IHP SG13CMOS5L through Tiny Tapeout, 8 x 4 tiles | `info.yaml`, `.github/workflows/gds.yaml` |
| Clock | 48 MHz | `info.yaml` |
| Cores | 2 cores, 3 IHP 512 x 16 SRAM macros: a program memory each and a data memory they share | `src/protocol_emulator.v` |
| Pins | 4 for the host's SPI, 5 in, 7 out, 8 bidirectional, and 8 wires between the cores | `info.yaml`, `src/isa.ml` |
| Hardened | 48,649 standard cells at 66.6% utilisation, setup slack +1.584 ns at the slow corner, hold slack +0.067 ns, precheck clean | gds run [52019619315](https://github.com/MarcosAsh/protocol-emulator/actions/runs/52019619315) |
| Firmware | 72 library firmwares the kernel accepts. Twelve of them have no deadline to check | `test/test_kernel.ml` |
| Proved | a program the kernel accepts never misses a deadline on each core's RTL, under the assumptions in [Verification](docs/verification.md#what-is-not-proved) | `formal/phase_table.sby`, `formal/phase_table_affine.sby` |
| Board | the 8 x 4 RTL on an Icepi Zero (ECP5 FPGA), 42 recorded runs: 34 PASS, 6 learning runs, LIN in part and one FAIL, which is pico-examples' pio_i2c holding START too short. Each is listed under [On the board](docs/verification.md#on-the-board). No silicon yet | `test/board/` |


## Try it

No install: the [playground](https://marcosash.github.io/protocol-emulator/playground/) runs
the kernel in your browser. Paste firmware and it accepts or refuses it, and says why.

## Run it on the real board

The Icepi Zero FPGA on my desk runs the chip's RTL at 48 MHz. I designed a
[carrier board](https://github.com/MarcosAsh/protocol-emulator-bench) to connect it to
two Raspberry Pi Picos and two logic analysers.

Open an issue with a waveform and the bench runs your job and answers there.
[Issue #2](https://github.com/MarcosAsh/protocol-emulator/issues/2)
sent two UART bytes at 1.846 Mbaud this way. The
[lab page](https://marcosash.github.io/protocol-emulator/playground/lab.html) checks a job in
your browser and fills in the issue for you. [How the remote lab works](docs/lab.md) says what
a job is and what comes back.

## Docs

The [site](https://marcosash.github.io/protocol-emulator/) has the rest:

- [Write-up](docs/writeup/writeup.pdf): the whole entry in 14 pages, its LaTeX beside it
- [Getting started](docs/getting-started.md): write your own program and load it without OCaml, or build from source
- [How the remote lab works](docs/lab.md): send a job to the bench board and check the answer
- [Architecture](docs/architecture.md): the engines, the deadlines and the kernel
- [Datasheet](docs/info.md): the instruction set, the pins and the host's registers
- [Compared with PIO and PRU](docs/comparison.md)
- [Protocols](docs/protocols.md): the library and what each firmware does
- [Verification](docs/verification.md): what is proved, what is not, and how I tried to break it
- [Flexibility](docs/flexibility.md): the drawn and held-out protocols, with every result
- [How AI was used](docs/ai-use.md)
- [Hardware](docs/hardware.md): the harden, the FPGA board and the bench

## Contributing

Bug reports and pull requests are welcome. [Getting started](docs/getting-started.md) has the
build. CI runs `dune build @fmt`, `dune build @runtest` and `ruff check python/ demo/ test/`,
so run them before you open a pull request. Every OCaml module has an `.mli`. A change to the
chip's Verilog starts a harden that takes hours, so say in the pull request if yours needs
one.
