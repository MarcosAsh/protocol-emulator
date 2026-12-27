# Flexibility

I ran 14 protocols the chip wasn't built for on one frozen FPGA build. A public random beacon
drew six and I'd sealed the other eight by hash a month before. All 14 passed the deadline
check, and on the board 11 passed the first time.

| Protocol | Picked by | Timing limits | Board, November | Newer RTL, 24 December |
|---|---|---|---|---|
| Microwire | beacon | from the spec | PASS | PASS |
| XY2-100 | beacon | from the spec | PASS | PASS |
| Caliper | beacon | assumed | PASS | PASS |
| LFAST | beacon | none that bind | PASS | PASS |
| RC-6 | beacon | none | PASS | PASS |
| TDM audio | beacon | none | PASS | PASS |
| SWD | sealed | from the spec | PASS | PASS |
| LIN | sealed | from the spec | header only | header only |
| DMX512 | sealed | from the spec | PASS on a rerun | PASS |
| DALI | sealed | from the spec | PASS | PASS |
| NEC infrared | sealed | assumed | PASS | PASS |
| Wiegand | sealed | none | PASS | PASS on a second launch |
| S/PDIF | sealed | from the spec | PASS on a rerun | PASS |
| USB Power Delivery | sealed | from the spec | PASS | PASS |

DMX512 and S/PDIF first came out in part, because sigrok lost the start of each capture. I
changed what the test sends first and reran both on 18 November with the same firmware and
bitstream. LIN needs a responder to answer its header, and the bench didn't have one.
The second engine [answered it later](#a-lin-reply-on-the-same-fpga).

PASS means sigrok read back what I sent. At 24 MS/s the analyser was too coarse to settle
DMX512's exact bit width or TDM audio's clock period.

"Assumed" means the source only gives nominal values and I
[read them as minimums](#which-timing-limits-came-from-the-spec). The last column is
[the same firmware on 24 December](#the-14-again-in-december).

Those protocols are public, so I also ran [24 exchanges](#twenty-four-invented-exchanges) that
an AI model invented for the test. All 24 passed.

## Twenty-four invented exchanges

An AI model may have seen those 14 in training. On 22 December I tried exchanges that didn't
exist until that day.

One AI model, Codex, invented 24 timed exchanges on a single open-drain wire. It knew the
wire's limits but nothing about the chip. A second Codex run got the specs, their examples and
the hidden requests without the answers. It worked out its own, and they matched the first
run's on every request. Fresh Claude agents then wrote the firmware. Each had one spec with a worked example, the chip's docs and a kit with a
simulator and notes on the chip's traps. I pushed
[hashes of the specs and hidden requests](https://github.com/MarcosAsh/protocol-emulator/commit/3e37d45f)
before any firmware existed, and
[hashes of the firmware](https://github.com/MarcosAsh/protocol-emulator/commit/23cb5a47)
before the board runs.

All 24 passed on their first scored capture, on the November bitstream. The chip got 1,210
replies right within each spec's tolerance and stayed silent on all 718 requests that called
for it. I ran each one again with the engines stopped, and nothing replied.

- I ran both AI models and set the wire limits, so this isn't an outside test.
- The agents for 02, 04, 11 and 16 warned that their firmware can misjudge a pulse on the
  edge of its allowed range, or a clock or two past it. 16 also accepts two lows that differ
  by 63 clocks where the spec asks for 64. The hidden requests didn't catch any of this, and
  I haven't fixed it.
- The worked examples overlap the scored set a little. 48 of the 1,928 requests are also in
  an example, 30 of them with the same answer.
- I sealed the inventor's references and the log comparing the two Codex runs, but not the
  second run's own programs.
- The first launch of 20 stopped before it reached the board, because the bench PC was short
  of memory. Its result comes from the second launch.
- The bitstream is older than [four RTL fixes](#the-held-out-list) made on 19 November.
  Later on 22 December I ran the same firmware on the nightly bench's bitstream, which has
  those fixes. All 24 passed again. The
  [second set of recordings](https://github.com/MarcosAsh/protocol-emulator/releases/download/evidence-2026-12-22/blind-rerun.zip)
  has its own checker. My first try at 16 lost its connection to the bench PC before anything
  was sent, so I launched it twice.

[Download the specs, firmware and recordings](https://github.com/MarcosAsh/protocol-emulator/releases/download/evidence-2026-12-22/blind-exchanges.zip).
Unzip them and run `python3 verify.py` to check the hashes and score all 48 recordings again.
The agents' transcripts aren't in there, only their hashes.

| | Exchange | Level | Replies | Silences | Board | Agent run |
|---|---|---|---|---|---|---|
| 01 | Lever gauge | easy | 40 | 24 | PASS | 10 min |
| 02 | Coin tray | easy | 45 | 27 | PASS | 9 min |
| 03 | Three pans | easy | 42 | 24 | PASS | 41 min |
| 04 | Two contacts | easy | 45 | 27 | PASS | 15 min |
| 05 | Ratchet dial | easy | 48 | 24 | PASS | 15 min |
| 06 | Paper comb | easy | 44 | 24 | PASS | 32 min |
| 07 | Door chime | easy | 44 | 36 | PASS | 19 min |
| 08 | Pace glass | easy | 48 | 24 | PASS | 16 min |
| 09 | Seam finder | medium | 50 | 30 | PASS | 25 min |
| 10 | Fare box | medium | 48 | 29 | PASS | 38 min |
| 11 | Lamp wheel | medium | 48 | 24 | PASS | 19 min |
| 12 | Ticket rack | medium | 53 | 29 | PASS | 26 min |
| 13 | Hill recorder | medium | 48 | 28 | PASS | 10 min |
| 14 | Chalk rover | medium | 48 | 32 | PASS | 19 min |
| 15 | Frost probe | medium | 48 | 34 | PASS | 22 min |
| 16 | Seed sorter | medium | 48 | 24 | PASS | 19 min |
| 17 | Drum loop | hard | 55 | 33 | PASS | 20 min |
| 18 | Parts drawers | hard | 60 | 36 | PASS | 27 min |
| 19 | Ribbon printer | hard | 56 | 33 | PASS | 40 min |
| 20 | Maze board | hard | 56 | 38 | PASS | 44 min |
| 21 | Gear jig | hard | 56 | 36 | PASS | 24 min |
| 22 | Pocket calculator | hard | 57 | 39 | PASS | 23 min |
| 23 | Rehearsal keys | hard | 63 | 31 | PASS | 52 min |
| 24 | Beacon mixer | hard | 60 | 32 | PASS | 36 min |

## A LIN reply on the same FPGA

On 15 December I tried LIN again with the November bitstream. Engine 0 ran the original
master. I loaded a responder on engine 1. The two engines shared IO5 and the 48 MHz clock, so
the [isolation proof](verification.md) doesn't cover this run. Each engine's deadlines still hold.
I kept this follow-up separate from the original 14 results.

<div class="lin-traces" role="group" aria-label="Compare LIN captures">
  <input type="radio" id="lin-reply" name="lin" checked>
  <label for="lin-reply">Two engines · ID 0x16</label>
  <input type="radio" id="lin-other" name="lin">
  <label for="lin-other">Other ID · 0x3B</label>
  <input type="radio" id="lin-original" name="lin">
  <label for="lin-original">Original · ID 0x16</label>
  <figure class="lin-reply">
    <img src="lin_pair.svg" alt="Break, sync, protected ID D6, then data 4C 49 4E and checksum 45.">
    <figcaption>15 December. The master read back <code>4C 49 4E</code> ("LIN") and the enhanced checksum <code>45</code>. The logic analyser saw the same four bytes.</figcaption>
  </figure>
  <figure class="lin-other">
    <img src="lin_other_id.svg" alt="Break, sync and protected ID FB followed by an idle line.">
    <figcaption>15 December. I changed the ID to <code>0x3B</code>. The responder saw the protected byte <code>0xFB</code> and stayed silent. The master received nothing.</figcaption>
  </figure>
  <figure class="lin-original">
    <img src="lin_november.svg" alt="Break, sync and protected ID D6 followed by an idle line.">
    <figcaption>7 November. The master sent the same header as in the first trace. There was no responder on IO5.</figcaption>
  </figure>
</div>

The axis shows milliseconds from the start of the break. Analyser A sampled IO5 on D7
at 24 MS/s. These traces show the logic pin, without a LIN transceiver.

<a href="lin-reply.zip" download>Download the three captures and the checker</a>.
Unzip the files and run `python3 check.py`. It reads the edges, checks the identifier
parity and checksum, and compares the bytes with sigrok and the Pico logs.

On 20 December a second Pico sent the header on its own clock. The same FPGA
bitstream ran the responder on IO2. It answered three times at each of 19,008,
19,200 and 19,392 baud. A different ID, a bad parity bit and a short break each
left the line quiet. The [recordings and checker](https://github.com/MarcosAsh/protocol-emulator/releases/download/evidence-2026-12-20/icepi-lin-and-usb.zip)
include a control with the responder off. This was also a logic-level test.

## Which timing limits came from the spec?

The deadline check asks whether the firmware reaches its waits on time. A separate
check asks whether the resulting pulses meet the device's timing requirements.

I originally counted nine protocols with binding limits. That included the caliper
and left out NEC infrared. Both sources give nominal times, and I treated both as
minimums in the tests. Here is how the 14 break down if I count them the same way.

- Eight have limits in the pinned sources that constrain the test at the bench rate.
  Those are Microwire, XY2-100, SWD, LIN, DMX512, DALI, S/PDIF and USB Power Delivery.
- For the caliper and NEC infrared I chose minimums. For example, I read "about 90 kHz"
  as a ceiling for the caliper clock. For NEC I took the 38 kHz carrier period as a
  minimum. The [clock sweep](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/test_clock_window.ml)
  reaches 48.420 MHz and 48.070 MHz respectively under those assumptions.
- RC-6, TDM audio and Wiegand have no timing bounds in the tests. LFAST's 320 Mb/s
  ceiling is too high to constrain this transmitter at 48 MHz.

## Follow-up tests in simulation

I chose these tests after the draw and kept them separate from the 14 FPGA results.

- [Bit-synchronous PPP](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/test_ppp.ml)
  sends two frames at 24 cycles per bit, or 2 Mbit/s at 48 MHz. One carries the flag
  byte `0x7e` inside the frame. The other ends its checksum in five ones. The transmitter
  must insert a zero even there, just before the closing flag. I compared every cycle
  on OUT0 with the bits I expected from [RFC 1662, section 5](https://www.rfc-editor.org/rfc/rfc1662.html#section-5).
  This tests framing only. It doesn't negotiate a PPP link.
- [LIN on two engines](https://github.com/MarcosAsh/protocol-emulator/blob/main/python/demo_lin_pair.py)
  runs the same two exchanges in simulation. The bench command is `demo/outside.sh lin_pair`.
  The original `demo/outside.sh lin` still checks the header alone.

## Protocols drawn at random

To show the chip handles protocols it wasn't built for, I let a public random beacon pick
six from sigrok's decoders. I pinned each one's spec before any run and had an agent write
the firmware blind from it (`demo/corpus_draw_33346612.json`, `demo/corpus_specs.tsv`,
`demo/intake.sh`). Two readers pulled the timing limits out of each spec separately, and I
ruled where they disagreed ([the rulings](#how-i-ruled-on-the-specs)). Each run took 24 to
50 minutes.

| Protocol | Spec | Result |
|---|---|---|
| Microwire | National AN-452 | certified against the limits in its tables |
| XY2-100 | rhothor X7 datasheet | certified against its setup and hold limits |
| Caliper | ShumaTech's page | certified, but the page only gives "about" values, read as minimums |
| LFAST | NXP AN5134 | certified, but the one limit that applies is a top speed, so it binds nothing |
| RC-6 | SB-Projects page | certified, but the page gives no limits at all |
| TDM audio | Cirrus AN301 | certified, but the note gives no timing limits, so nothing binds |

## The held-out list

Eight more protocols, none of them in the library when sealed, went into
`test/heldout.sha256`, the SHA-256 of a salted list committed on 2026-10-02. The list was
opened on 2026-11-02 (`test/heldout.txt`, specs pinned in `demo/heldout_specs.tsv`) and all
eight went through the same pipeline. Each spec's limits were read twice blind. All eight
readings disagreed somewhere and were ruled by hand.

The board runs were on 2026-11-07, DMX512 and S/PDIF again on 2026-11-18, on the Icepi Zero
with the frozen 8x4 bitstream (sha256 012dc5e1b0769f12), each witnessed in `test/board/`.
That bitstream is older than four RTL fixes made on 19 November:

- An engine start can't race a load check (`2c7886f1`).
- Overwriting a data word an engine has kept updates the kept copy (`830ccd6a`).
- A USB packet with a stuffing error is never reported good (`2c0f2fd0`).
- The USB receiver checks the PID's check bits (`bb99e25d`).

| Protocol | Spec | Verdict | Board | Agent run |
|---|---|---|---|---|
| SWD (`swd_blind`) | ARM IHI 0031C (ADIv5.2) | certified | PASS | 40.2 min |
| LIN 2.x | LIN 2.2A (consortium package) | certified | partial | 67.8 min |
| DMX512 | Wikipedia rev. 1380777110 | certified | PASS | 68.5 min |
| DALI | Wikipedia rev. 1363488623 | certified | PASS | 36.8 min |
| NEC IR (`ir_nec`) | SB-Projects, NEC Protocol | certified, nominal times treated as minimums | PASS | 54.6 min |
| Wiegand | Wikipedia rev. 1374164469 | certified, no timing bounds | PASS | 60.5 min |
| S/PDIF | Wikipedia rev. 1378032122 | certified | PASS | 49.0 min |
| USB Power Delivery | USB PD R3.2 V1.2 | certified | PASS | 52.3 min |

### The 14 again in December

On 24 December I ran the six drawn and eight held-out protocols on commit `bf8e2072`
(bitstream sha256 f133f16390f8e9f5). The firmware was byte for byte what I ran in November. I
wrote
[the rules](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/board_rerun/RULES.txt)
before the first run. The chip has had five fixes since, so these runs don't cover them. Four
are in the USB and Ethernet receivers, and one is in how the host reads edge stamps.

Thirteen passed. LIN sent the same header and still had nothing to answer it. Wiegand's first
launch stopped before any capture, because the bench's fresh checkout was missing a file for
the second Pico
([its log](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/board_rerun/wiegand_first_launch.txt)).
I added the file and it passed on the one repeat the rules allowed. The first-time count at the top of this page is November's.

The recordings are in
[`test/board_rerun`](https://github.com/MarcosAsh/protocol-emulator/tree/main/test/board_rerun),
and CI decodes them the same way as the originals.

### How I ruled on the specs

The two readers of each spec worked separately. A script compared their tables field by field
and left me 388 fields to settle over the 14 protocols. TDM audio had none.

Of those, 223 were a min, typ or max value, and 204 of them come from 68 rows the script
couldn't match to one from the other reader. Either only one reader had listed the parameter
or they'd named it differently. In the 19 left, the two never gave different numbers for the
same limit. They wrote it differently (`~300` and `300`) or one left it blank. For S/PDIF's
50 ppm clock accuracy, one said typical and the other maximum. The other 165 fields were page
numbers, table names, dates and revisions.

[`demo/spec_rulings.tsv`](https://github.com/MarcosAsh/protocol-emulator/blob/main/demo/spec_rulings.tsv)
has both readings and my ruling for each field.
[`demo/spec_limits.tsv`](https://github.com/MarcosAsh/protocol-emulator/blob/main/demo/spec_limits.tsv)
has the limits that came out, with the page of the spec they're on.

## Each held-out run

Limit rows give three counts: all, those with a min or max, and those typical only. The clock windows include the assumed minimums. The binding rows
are the limits that fail a hertz past each end of the firmware's clock window
(`test/test_clock_window.ml`). Times, cost and turns are the intake agent's.

### SWD (`swd_blind`)

- Limit rows: 9 / 8 / 1, with 75 of 82 fields ruled
- Binding rows (low end / high end, MHz): none / 49.000, Trn >= 1000 ns
- sigrok from simulation: PASS, 7 lines, 2 teeth refused
- Board: PASS. DPIDR read ACK OK, 0x0bc12477. sigrok reads the dormant wake and TARGETSEL before it as FAULT, ERROR, WAIT and NOREPLY lines, then IDCODE, OK, 0x0bc12477
- Agent run: 40.2 min, $9.04, 151 turns
- Library overlap: the library's `swd` entered after the seal, so it was run with `--hide nec,swd`, 0 tool inputs name its files

### LIN 2.x

- Limit rows: 54 / 39 / 15, with 105 of 342 fields ruled
- Binding rows (low end / high end, MHz): 47.780, FTOL_RES_MASTER bit <= 52343.8 ns / 48.222, FTOL_RES_MASTER bit >= 51822.9 ns
- sigrok from simulation: PASS, 9 lines, 2 teeth refused
- Board: partial. Break, Sync, ID 0x16 parity 3, on IO5 (moved from IO0, which no analyser sees). Nothing on the bench answers, so there is no response
- Agent run: 67.8 min, $8.86, 163 turns

### DMX512

- Limit rows: 10 / 8 / 2, with 8 of 57 fields ruled
- Binding rows (low end / high end, MHz): 48.000, longest channel low <= 4000 ns / 48.000, shortest low >= 4000 ns
- sigrok from simulation: PASS joined, 1033 lines, 2 teeth refused. From reset it is misframed, as recorded
- Board: PASS. both packets exact, start code and 512 channels each, then the third's break and start code, 2060 lines. The host holds the line low from reset, then at mark, over a second each, as sigrok takes a level held 88 us to 1 s for a break
- Agent run: 68.5 min, $8.22, 168 turns

### DALI

- Limit rows: 7 / 2 / 5, with 2 of 37 fields ruled
- Binding rows (low end / high end, MHz): none / 48.800, forward frames 25 ms apart >= 2.5e+07 ns
- sigrok from simulation: PASS, 38 lines, 1 tooth refused
- Board: PASS. short address 1, Query Level (160), reply 254, both frames sent by the chip
- Agent run: 36.8 min, $4.18, 87 turns

### NEC IR (`ir_nec`)

- Limit rows: 13 / 0 / 13, with 1 of 67 fields ruled
- Binding rows (low end / high end, MHz): none / 48.070, carrier frequency as its period >= 26315.8 ns
- sigrok from simulation: PASS, 45 lines, 2 teeth refused
- Board: PASS. address 0x59, command 0x16, repeat code
- Agent run: 54.6 min, $7.41, 143 turns
- Library overlap: the library's `nec` entered after the seal, so this run was with `--hide nec,swd`, 0 tool inputs name its files. A first run (2026-11-02 17:33, 36.7 min, $5.01, 91 turns) read `test/nec.ml` a minute in and is kept as a record only

### Wiegand

- Limit rows: 0 / 0 / 0, with 1 of 2 fields ruled
- Binding rows (low end / high end, MHz): none / none
- sigrok from simulation: PASS joined, 1 line, 2 teeth refused
- Board: PASS. 26 bits 00010101000010010001101001, facility 42 and card 4660 with both parities. DATA1 on OUT1 read on analyser A D5 through CAN board A, Pico B on can_node to hold the bus recessive
- Agent run: 60.5 min, $4.08, 113 turns

### S/PDIF

- Limit rows: 7 / 4 / 3, with 6 of 37 fields ruled
- Binding rows (low end / high end, MHz): 47.947, a block of 192 frames, 44.1 kHz less 1100 ppm <= 4.35854e+06 ns / 48.052, the same, plus 1100 ppm, >= 4.34896e+06 ns
- sigrok from simulation: PASS joined, 17 lines, 2 teeth refused
- Board: PASS, from where the line idles, as the trace joins: all six samples after a frame of zeros, then silence. The whole capture decodes to nothing, as sigrok's spdif takes its clock from the line low from reset
- Agent run: 49.0 min, $7.37, 121 turns

### USB Power Delivery

- Limit rows: 153 / 131 / 22, with 23 of 777 fields ruled
- Binding rows (low end / high end, MHz): 43.514, tUnitInterval max <= 3700 ns / 52.470, fBitRate max, each bit cell >= 3030.3 ns
- sigrok from simulation: PASS, 33 lines, 3 teeth refused
- Board: PASS. header 0x11a1, Source_Capabilities, PDO 0x0001912c (Fixed 5 V 3 A), CRC 0x312c2eda
- Agent run: 52.3 min, $6.82, 134 turns
