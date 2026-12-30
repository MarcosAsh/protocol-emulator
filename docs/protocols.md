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

[spacewire_tx.asm](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/spacewire_tx.asm)
sends a 4 Mbit/s burst on OUT0 (Data, D4) and OUT2 (Strobe, D6).
The loop takes 12 cycles per bit at 48 MHz. Autopull fetches samples from RAM.

Generate a [Remote Lab](lab.md) job for 1–202 bytes and check it locally.
This example sends `5C` followed by EOP. Add `--eep` to send EEP instead.

```sh
python3 -B python/spacewire.py --job 5c > /tmp/spacewire.job.json
dune exec -- bin/generate.exe lab /tmp/spacewire.job.json -out /tmp/spacewire-check
```

Decode either 24 MS/s capture with `python3 -B demo/spacewire_capture.py lab_a.sr`.
Compare the bytes too, since parity can miss multiple errors.

| Test | Capture | Decoded bytes | Data / Strobe transitions |
|---|---|---|---|
| [Inline program, #5](https://github.com/MarcosAsh/protocol-emulator/issues/5#issuecomment-8129080646) | [lab_a.sr](https://github.com/MarcosAsh/protocol-emulator/raw/bench-runs/runs/lab/7cdad94633af082d/lab_a.sr) | 5C, EOP | 16 / 14 |
| [RAM autopull, #7](https://github.com/MarcosAsh/protocol-emulator/issues/7#issuecomment-8134677309) | [lab_a.sr](https://github.com/MarcosAsh/protocol-emulator/raw/bench-runs/runs/lab/823ebc8723ba1dcf/lab_a.sr) | 00 through 1F, EOP | 140 / 200 |

The lab tests transmission only. In the model, `dune build @test/assemble/runtest`
replays bursts through [spacewire_rx.asm](https://github.com/MarcosAsh/protocol-emulator/blob/main/test/spacewire_rx.asm).
The receiver assumes matched clocks. This experiment omits link startup and control.
