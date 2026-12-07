# Flexibility

The chip was tested on 14 protocols we didn't choose: six drawn by a public random beacon
and eight sealed in advance. All 14 were certified, five of them against specs whose limits
bind nothing. Of the eight held out, seven pass on the board and LIN passes in part.

## Protocols drawn at random

To show the chip handles protocols it wasn't built for, we let a public random beacon pick
six from sigrok's decoders. We pinned each one's spec before any run and had an agent write
the firmware blind from it (`demo/corpus_draw_33346612.json`, `demo/corpus_specs.tsv`,
`demo/intake.sh`). Two readers pulled the timing limits out of each spec separately, and I
ruled where they disagreed. Each run took 24 to 50 minutes.

| Protocol | Spec | Result |
|---|---|---|
| Microwire | National AN-452 | certified against the limits in its tables |
| XY2-100 | rhothor X7 datasheet | certified against its setup and hold limits |
| Caliper | ShumaTech's page | certified, but the page only gives "about" values, read as minimums |
| LFAST | NXP AN5134 | certified, but its one limit is a top speed, so it binds nothing |
| RC-6 | SB-Projects page | certified, but the page gives no limits at all |
| TDM audio | Cirrus AN301 | certified, but the note gives no timing limits, so nothing binds |

That's three real certificates and three that are hollow because the spec is. TDM was first
listed here as a failure and is now certified with no limits, like RC-6. Every result stays
here, including the ones that don't flatter us.

## The held-out list

Eight more protocols, none of them in the library when sealed, went into
`test/heldout.sha256`, the SHA-256 of a salted list committed on 2026-10-02. The list was
opened on 2026-11-02 (`test/heldout.txt`, specs pinned in `demo/heldout_specs.tsv`) and all
eight went through the same pipeline. Each spec's limits were read twice blind. All eight
readings disagreed somewhere and were ruled by hand (rulings in each run directory).

The board runs were on 2026-11-07, DMX512 and S/PDIF again on 2026-11-18, on the Icepi Zero
with the frozen 8x4 bitstream (sha256 012dc5e1b0769f12), each witnessed in `test/board/`.

| Protocol | Spec | Verdict | Board | Agent run |
|---|---|---|---|---|
| SWD (`swd_blind`) | ARM IHI 0031C (ADIv5.2) | certified | PASS | 40.2 min |
| LIN 2.x | LIN 2.2A (consortium package) | certified | partial | 67.8 min |
| DMX512 | Wikipedia rev. 1380777110 | certified | PASS | 68.5 min |
| DALI | Wikipedia rev. 1363488623 | certified | PASS | 36.8 min |
| NEC IR (`ir_nec`) | SB-Projects, NEC Protocol | certified, hollow | PASS | 54.6 min |
| Wiegand | Wikipedia rev. 1374164469 | certified, hollow | PASS | 60.5 min |
| S/PDIF | Wikipedia rev. 1378032122 | certified | PASS | 49.0 min |
| USB Power Delivery | USB PD R3.2 V1.2 | certified | PASS | 52.3 min |

## Each held-out run

Limit rows give three counts: all, those with a min or max, and those typical only. The binding rows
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
- Board: PASS. short address 1, Query Level (160), reply 254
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
