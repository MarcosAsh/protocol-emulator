# Protocols

The library is `test/library.ml`.
These are the 72 library firmwares the kernel accepts in `test/test_kernel.ml`.

| Protocol | Firmware the kernel accepts |
|---|---|
| UART | uart_tx, uart_tx16, uart_tx_host_rate, uart_rx, uart_rx_host_rate |
| SPI | spi_master, spi_slave |
| I2C | i2c_master, i2c_slave, i2c_logger, i2c_master_standard, i2c_master_fast, i2c_master_standard_asym, i2c_master_fast_asym, i2c_controller_wire, i2c_target_wire |
| USB, low speed | usb_tx, usb_rx, usb_device |
| USB, full speed | usb_fs_device |
| Edge meter | edge_meter, which stamps every rising edge of OUT0 wired back to IN0. That's faster than SPI can empty the fifo, so only for short bursts |
| WS2812 | ws2812, ws2812_standard |
| 10BASE-T Ethernet | ethernet |
| 1-Wire | one_wire |
| PS/2 | ps2 |
| JTAG | jtag |
| CAN | can, which only transmits: no arbitration, and it doesn't read the ACK |
| DShot600 | dshot600 |
| SENT | sent |
| CEC | cec |
| SPI with chip select | spi_cs_mode0 to spi_cs_mode3, each also with default pins |
| SPI target | spi_target_mode0 to spi_target_mode3, spi_target_fast_mode0 to spi_target_fast_mode3. They drive MISO low while deselected, so they can't share it with another target |
| SWD | swd |
| Tables | table, table_open_drain |
| NEC infrared | nec_tx, nec_rx |
| SNB-1 Snorble Sensor Beacon, Rev. C, invented for the 2026-10-18 blind rehearsal | snorble |
| PLK-2 Plinkoo Two-Wire Packet Bus, revision 1.3, invented for the 2026-10-18 blind rehearsal | plinkoo, whose 16-cycle tB fails the sheet's maximum with the one-cycle margin (`test/test_plinkoo.ml`) |
| FGL-0 Frumbleglide Clockless Telemetry Link, revision 0.9, invented for the 2026-10-18 blind rehearsal | none: no whole number of cycles meets its cell limits at 48 MHz, and the limits refuse the nearest firmware |
| Microwire | microwire |
| RC-6 | ir_rc6 |
| Caliper | caliper |
| XY2-100 | xy2_100 |
| LFAST | lfast |
| TDM audio | tdm_audio |
| DALI | dali |
| LIN 2.x | lin |
| S/PDIF | spdif |
| USB Power Delivery | usb_power_delivery |
| DMX512 | dmx512 |
| Wiegand | wiegand |
| SWD, written blind | swd_blind |
| NEC infrared, written blind | ir_nec |
| TLC5620 DAC | tlc5620 |
| Modbus RTU | modbus_rtu |
| AVR in-system programming | avr_isp |
| MIDI | midi |

Microwire, XY2-100, Caliper, LFAST, RC-6 and TDM audio came from the [random draw](flexibility.md).
DALI to NEC infrared, written blind, are the [held-out list](flexibility.md#the-held-out-list).
`test/test_datasheet.ml` checks the bench's firmware against its datasheet's timing limits,
where the datasheet gives any.
spi_slave, i2c_slave, i2c_target_wire, the eight spi_target firmwares and tdm_audio have no
deadline wait, so there is no deadline to certify.

The decoders that check the protocols at the RTL's pins, and what is only tested, are on
[Verification](verification.md#what-is-not-proved).

## SpaceWire Data/Strobe experiment

Transmit one finite burst at 4 Mbit/s, observe both lines on analyser A and
replay them through a synchronous receiver in the model. The lab has no
SpaceWire peer, so its physical test covers transmission only.

### Generate a Remote Lab job

From the repository root, create a job for one byte, 0x5C. Use `--eep` to send
an error end marker in place of EOP.

```sh
python3 -B python/spacewire.py --job 5c > /tmp/spacewire.job.json
dune exec -- bin/generate.exe lab /tmp/spacewire.job.json -out /tmp/spacewire-check
```

The [lab](lab.md) accepts the JSON as a firmware job. **Check** runs the model.
Submitting a job publishes the firmware, data and results. The lab compares
edges without a protocol decoder (`"decode": "none"`).

[spacewire_tx.asm](../test/spacewire_tx.asm) uses OUT0 for Data (D4) and
side-set on OUT2 for Strobe (D6). Each path through the 21-word program’s loop
takes 12 cycles per bit at 48 MHz. A NULL precedes the bytes and another
follows the terminator so its parity can be checked. The initial parity
assumes a preceding FCT.

The two TX words give the bit count minus one and the first sample address.
The lab loads its certificate array into shared RAM. The first 24 words are
the load certificate. Each subsequent 16-bit word holds up to eight Strobe/Data pairs,
least significant bit first. Autopull fetches the next word. The certificate
covers the program and configuration. It does not validate the packet bytes.
If changing the loop, regenerate the certificate with
`generate.exe assemble -config side_set_base=7 -autopull-data 16 -certificate test/spacewire_tx.asm`
and check the new trace.

The generator accepts 1–202 bytes so even a lane changing every bit fits the
lab's 2048-entry edge list. It also checks the 8192-byte firmware, 512-word
RAM and 16384-byte job limits. For a standalone assembly listing without RAM,
omit `--job` and use `-config side_set_base=7`. That unrolled version fits 49
bytes in program memory but only 27 in the lab source limit. Use `--job`
for bench runs.

### Receive and verify

```sh
python3 -B demo/spacewire_capture.py capture.sr
python3 -B test/test_spacewire.py
dune build @test/assemble/runtest
```

Use a 24 MS/s sigrok session containing one burst, both lines initially low.
The decoder expects one transition every six samples, allows individual
intervals of five to seven and limits cumulative drift to two samples plus
200 ppm. It checks framing and odd parity. Compare the decoded bytes with the
original too, since parity can miss multiple errors. Expect `5c  EOP` above.

The Dune test checks the actual OUT0/OUT2 trace and replays short examples on
IN0/IN1 through [spacewire_rx.asm](../test/spacewire_rx.asm). Supply the number
of eight-bit groups minus one via TX and drain RX during the burst. Each RX
word holds eight sampled pairs, Data first. The host decoder discards padding
using the known bit count. The receiver synchronises to the first Strobe rise
and assumes matched clocks thereafter. It does not track asynchronous edges.

### Hardware results

Both captures are from analyser A at 24 MS/s. Download the linked file and run
the decoder above on it. Each capture has six samples between successive
transitions across the two lines.

| Test | Capture | Decoded bytes | Data / Strobe transitions |
|---|---|---|---|
| [Inline program, #5](https://github.com/MarcosAsh/protocol-emulator/issues/5#issuecomment-8129080646) | [lab_a.sr](https://github.com/MarcosAsh/protocol-emulator/raw/bench-runs/runs/lab/7cdad94633af082d/lab_a.sr) | 5C, EOP | 16 / 14 |
| [RAM autopull, #7](https://github.com/MarcosAsh/protocol-emulator/issues/7#issuecomment-8134677309) | [lab_a.sr](https://github.com/MarcosAsh/protocol-emulator/raw/bench-runs/runs/lab/823ebc8723ba1dcf/lab_a.sr) | 00 through 1F, EOP | 140 / 200 |

[ECSS-E-ST-50-12C Rev.1](https://ecss.nl/wp-content/uploads/2019/05/ECSS-E-ST-50-12C-Rev.1%2815May2019%29.pdf#page=65)
defines encoding in §5.4.3, startup at 10 ± 1 Mbit/s in §5.4.10 and link
control in §5.5. The 4 Mbit/s test represents a burst after startup. A live
link still needs differential hardware, asynchronous reception and continuous
bidirectional link control on the device.
