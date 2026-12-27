# Hardware

Nothing has run on silicon yet. The 8 x 4 chip's RTL runs on an Icepi Zero FPGA, and the
bench measures it there. What passed on the board is on
[Verification](verification.md#what-is-not-proved).

## Harden

To harden, clone TinyTapeout/tt-support-tools, branch `main`, into `tt/`. Install the
LibreLane that `tt-gds-action@ttihp27a` installs (3.1.0rc1 for the run below), then run
`tt/tt_tool.py --create-user-config --pdk ihp-sg13cmos5l` and
`--harden --pdk ihp-sg13cmos5l`. Gds run 52019619315, on
this Verilog, signs off with setup slack +1.584 ns at the slow corner, at 66.6%
utilisation. That slack is against the harden's 20 ns clock, and the chip runs at 48 MHz,
a 20.83 ns period. Hold slack is +0.067 ns at the fast corner, on top of 0.25 ns of clock
uncertainty and a 5% derate. No pin misses a slew or capacitance limit at any corner. The picture is
this harden's die by RTL module. `demo/die.py` draws it
from its `GDS_logs` artifact. 4,303 of 4,310 flops map by RTL line and net name. Each gate goes
with the nearest flop it feeds, which gets 96.3% of gates right on the RTL synthesised a
module at a time (`--check`).

The three SRAM macros take power from Metal4 stripes that the flow's ExtendPowerStripes step
(`odb_sram_stripes.py`) moves onto their power columns, as Tiny Tapeout's SRAM example does.
The macro's LEF differs from IHP's in one way: its Metal4 obstruction is open under each
stripe, and the power pins are where IHP put them. In that run LVS matches, and the IR-drop
report finds every VPWR and VGND shape connected.

![the hardened die, each cell coloured by its RTL module](die.png)

The [live die](https://marcosash.github.io/protocol-emulator/die/) lights the cells and
wires as they switch. The last green gds run on main is also in Tiny Tapeout's
[GDS viewer](https://gds-viewer.tinytapeout.com/?pdk=ihp-sg13cmos5l&model=https%3A%2F%2Fmarcosash.github.io%2Fprotocol-emulator%2Ftinytapeout.oas).

## Icepi Zero

`make -C icepi` builds the chip for an Icepi Zero (ECP5 LFE5U-25F) with yosys and nextpnr:
its 50 MHz oscillator through the PLL to 48 MHz, or 40 MHz for 10BASE-T, and the pins on
the 40-pin header. The SRAM macro is its IHP behavioural model, mapped to block RAM. 48 MHz
is tight and placement moves with the seed, so the build takes the first of 16 seeds whose
clock reaches 1.6 MHz over 48 MHz.
`make -C icepi equiv` proves that yosys's netlist, before nextpnr places and routes it,
equals the RTL (`formal/icepi_equiv`, the `icepi_equiv` job).

## Bench

<figure class="bench-photo">
  <a href="_static/bench.jpg">
    <img src="_static/bench.jpg" width="998" height="1331" loading="lazy"
         alt="The spare carrier in front shows the sockets for the Icepi Zero and two Picos fitted to the board behind it.">
  </a>
</figure>

The bench has one permanent wiring, the carrier PCB's. That PCB is
[protocol-emulator-bench](https://github.com/MarcosAsh/protocol-emulator-bench), KiCad,
CERN-OHL-P v2. `src/bench_wiring.ml` says which logic analyser channel each chip pin
reaches. `demo/ledger.py` runs every bench demo in turn, each from a fresh load of the
bitstream, and keeps its capture, decode and logs. `demo/witness.py` turns a run into a
witness in `test/board/` and checks one again offline
(`python3 demo/witness.py check test/board/eeprom/`). `test/test_outside.py` runs the same
demos' Python on the RTL at the bench's 48 MHz and decodes the pins with the sigrok
decoders the bench uses.

## Downloads

[Release v0.6.1](https://github.com/MarcosAsh/protocol-emulator/releases/tag/v0.6.1) has
`generate-linux-x86_64`, the Icepi Zero bitstream, and the chip's GDS and render.
[Evidence 2026-12-24](https://github.com/MarcosAsh/protocol-emulator/releases/tag/evidence-2026-12-24)
keeps the layout from 23 December, with its timing and precheck reports.
[Evidence 2026-11-03](https://github.com/MarcosAsh/protocol-emulator/releases/tag/evidence-2026-11-03)
holds the
[board runs](https://github.com/MarcosAsh/protocol-emulator/releases/download/evidence-2026-11-03/board-evidence-2026-11-03.tar.gz)
of the 8 x 4 chip from 2026-11-03.
