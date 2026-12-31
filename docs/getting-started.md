# Getting started

This chip speaks wired protocols, like UART or I2C, from small programs you load into it. It
won't start a program if it can't prove the timing.

## Pick a program

Look in the [library](protocols.md) first, as your protocol may already have a program. For a
UART or a pulse code at your own speed, open the playground's
[Datasheet tab](https://marcosash.github.io/protocol-emulator/playground/#datasheet), type in
the timing and it writes the program. The MIDI example there is a UART, so for another baud
rate you only change its `rate` line.

If neither has what you need, [write your own](#your-own-program). They all get to the chip the
same way:

1. You write or generate the program, as text.
2. The assembler checks its timing on your PC and writes two files, the program's words and a
   certificate. The certificate is a table of timing bounds.
3. A host, such as a Raspberry Pi Pico, [sends both over SPI](#load-it).
4. The chip checks one against the other, then starts.

With no hardware, the [playground](https://marcosash.github.io/protocol-emulator/playground/)
runs the checks and a model of the chip in your browser, and the
[remote lab](https://marcosash.github.io/protocol-emulator/playground/lab.html) can run a
program on my board.

## Your own program

You can do this in the browser, on Windows too. Here's a small protocol that isn't in the
library. Each bit takes 48 cycles, and the line is high for 12 of them to send a 0 or 36 to
send a 1.

![OUT0 is high for 12 cycles and low for 36 to send a 0, and high for 36 and low for 12 to send a 1](pwm.svg)

```
    set p, 12              ; deadlines are 12 cycles apart
    set pins, 0
idle:
    wait tx                ; until the host sends a byte
    pull
    set x, 7               ; eight bits
    mov t, now
    add t, p
bit:
    wait t+
    set pins, 1            ; rise
    out y, 1               ; the next bit, lowest first
    jmp y--, one
    wait t+
    set pins, 0            ; a 0 falls after 12
    wait t+
    wait t+
    jmp next
one:
    wait t+
    wait t+
    wait t+
    set pins, 0            ; a 1 falls after 36
next:
    jmp x--, bit
    jmp idle
```

### In the browser

Open the [playground](https://marcosash.github.io/protocol-emulator/playground/), pick `pwm`
from the Example menu and press Check. It says "accepted", and the waveform below shows the
byte `0xa5` going out, lowest bit first.

Now change `set pins, 1` to `set pins, 1 [10]`, which adds ten cycles after it, and press Check
again. The timing check refuses it:

```
line 14: this deadline wait can be reached 3 cycles late (slack -3)
line 20: this deadline wait can be reached 3 cycles late (slack -3)
```

The timing check doesn't know what your protocol should look like, so read the waveform too.

### On Linux

This is how you get the files the chip loads. You don't need OCaml. On Ubuntu 24.04 or newer,
with `libgmp10` installed, download the assembler from the
[v0.6.1 release](https://github.com/MarcosAsh/protocol-emulator/releases/tag/v0.6.1):

```
curl -LO https://github.com/MarcosAsh/protocol-emulator/releases/download/v0.6.1/generate-linux-x86_64
chmod +x generate-linux-x86_64
```

Save the program as `pwm.asm`. `run` checks it, then runs it on the cycle model and prints the
first 32 edges of each pin:

```
$ ./generate-linux-x86_64 run -tx 0xA5 -cycles 700 pwm.asm
22 words, 7 deadline waits, worst slack 7
...
OUT0  starts low, rise 18, fall 54 +36, rise 66 +12, fall 78 +12, rise 114 +36,
      fall 150 +36, rise 162 +12, fall 174 +12, rise 210 +36, fall 222 +12, rise 258 +36,
      fall 294 +36, rise 306 +12, fall 318 +12, rise 354 +36, fall 390 +36

rx: empty
faults: none
```

Each `+` is the cycles since the edge before, so the first bit is 36 high and 12 low, a 1. If
you add the `[10]` here, the refusal gives each wait's address in memory, 11 and 16. Addresses
count from 0 and skip labels.

The chip needs the program and its certificate:

```
./generate-linux-x86_64 assemble pwm.asm > pwm.hex
./generate-linux-x86_64 assemble -certificate pwm.asm > pwm.cert.hex
```

### Load it

The host loads both files over SPI with `python/protocol_emulator.py`, and the chip checks the
words against the certificate before a start. This loads the library's UART, `test/uart_tx.hex`
and `test/uart_tx.cert.hex`. For your own program, use its two files.

```python
import demo_board
from protocol_emulator import DEFAULT_CONFIG, hex_words

host = demo_board.host()
host.configure(DEFAULT_CONFIG)  # set and out base at pin 5, which is uo[1]
host.load(hex_words(open("uart_tx.hex").read()))
host.certify(hex_words(open("uart_tx.cert.hex").read()))  # raises Refused if the chip says no
host.push([0x55, 0xA3])
host.start()
```

On the Tiny Tapeout demo board that sends 0x55 and 0xA3 as two frames on `uo[1]`. No Tiny
Tapeout board has run it yet. `make -C test COCOTB_TEST_FILTER=test_uart_over_spi` runs it
under cocotb.
You'll need Icarus Verilog and Python 3.11 to 3.13. After `pip install -r test/requirements.txt`,
the `make` command takes about a minute and a half on my laptop.

For an [Icepi Zero](hardware.md#icepi-zero) with a Raspberry Pi Pico as the host, copy
`python/pico_board.py`, `python/protocol_emulator.py` and the two hex files to the Pico. The
top of `pico_board.py` lists the four wires. Change two lines, the import and the host:

```python
import pico_board

host = pico_board.host()
```

### Syntax

The assembly looks like the RP2040's PIO. [The datasheet](https://marcosash.github.io/protocol-emulator/datasheet.html#how-it-works) lists every
operand.

| Write | Meaning |
|---|---|
| `; text` | a comment |
| `name:` | a label for `jmp` |
| `set pins, 1 [3]` | three more cycles after the instruction, up to 31, or 15 with `.side_set 1`. `jmp` takes no delay |
| `jmp x--, bit` | jump if `x` isn't zero, then take one off, so `set x, 7` gives eight passes |
| `jmp tx, name`, `jmp !tx, name` | jump if a word from the host is waiting, or isn't |
| `wait tx`, `pull` | wait for a word from the host, then take it |
| `wait t`, `wait t+` | wait for the deadline. `t+` also adds `p` to it |
| `wait 1 pin 3`, `wait rise pin 3` | wait for a level (`0` or `1`) or an edge (`rise` or `fall`) |
| `mov x, !y`, `mov x, ::y` | copy inverted, or with the bits reversed |
| `.side_set 1`, then `side 1` on each instruction | drive a second pin in the same cycle. `jmp` takes none |
| `.wrap_target`, `.wrap` | the ends of a loop that costs no cycles |

`set` takes 0 to 31. For a longer period the host sends it as the first word, as the UART in
the datasheet does. Pass that number to the assembler as `-period 417` and to `certify` as
`loaded=417`.

`set pins` and `out pins` drive `OUT0`, pin 5, unless you change the configuration. To use
`OUT1`, give the assembler `-config set_base=6,out_base=6` and the host
`dict(DEFAULT_CONFIG, set_base=6, out_base=6)`.

The hex files hold only words, so set the directives in the host's configuration too.
`.side_set 1` needs `side_set_count=1`. The side pin is also 5 by default, so give both the
assembler and the host `side_set_base=6` to drive a second one. For `.wrap_target` and
`.wrap`, set `wrap_bottom` and `wrap_top` to the addresses of the loop's first and last
instructions.

## Build from source

You need OxCaml, Jane Street's branch of the OCaml compiler, as an opam switch, plus OSS CAD
Suite and cocotb for `formal/` and `test/`. Without
OCaml, the [v0.6.1 release](https://github.com/MarcosAsh/protocol-emulator/releases/tag/v0.6.1)
has `generate-linux-x86_64` (Ubuntu 24.04 or newer).

On Ubuntu 24.04 with opam 2.3, CI makes the switch with the OxCaml repository pinned:

```
sudo apt-get install git curl ca-certificates build-essential unzip bubblewrap rsync m4 \
  pkg-config libgmp-dev libffi-dev zlib1g-dev autoconf cmake python3
opam switch create . ocaml-variants.5.2.0+ox --no-install --repos \
  ox=git+https://github.com/oxcaml/opam-repository.git#a70ed316f02290fa267f9105f30cf21e3c7f5f05,default
opam install . --deps-only --with-test --locked
make -C formal sat_tools   # cadical and cake_lpr; put formal/sat_tools/bin on PATH
dune build @runtest
dune exec -- bin/generate.exe top -sram -engines 2 > src/protocol_emulator.v
make -C formal             # hours; CI runs the long proofs in jobs of their own
```

With the switch, `dune exec` runs the assembler you built.
`test/uart_tx.asm` is a UART transmitter at 16 cycles a bit, with 12 of them to spare. Give its
`out` 12 cycles of delay and it still passes, at slack 0. At 13 the bit loop no longer fits in a
period, so the assembler says where and exits 1.

```
$ dune exec -- bin/generate.exe assemble -listing test/uart_tx.asm
...
15 words, 3 deadline waits, worst slack 12
kernel: accepted, so no deadline is missed
chip: its load check accepts the 15-word certificate
$ sed 's/out pins, 1/out pins, 1 [13]/' test/uart_tx.asm > late.asm
$ dune exec -- bin/generate.exe assemble late.asm
late.asm: 3 of 3 deadline waits may be missed
  8  wait t+                      phase -13..?  slack ?..13  MAY MISS
...
```

For the RTL simulations, use Python 3.11 to 3.13, which cocotb 2.0.1 needs, and
`pip install -r test/requirements.txt`. `make -C test COCOTB_TEST_MODULES=test_demo` runs the self-timing and keyboard demos with no
board in about 75 minutes. Each claim's last green run in CI is on the
[results page](https://marcosash.github.io/protocol-emulator/results/).

To harden the chip, see [Hardware](hardware.md#harden).
