# SPDX-License-Identifier: Apache-2.0
"""Runs the outside-chip demos' own Python on the RTL at the bench's 48 MHz, blocking in a
thread like Pico A, against a third-party model of the part where one exists. Pins are
sampled the way the analyser samples them and decoded with the same sigrok decoders
demo/outside.sh runs on the bench capture."""

import math
import os
import random
import re
import subprocess
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.task import bridge, resume
from cocotb.triggers import ClockCycles, FallingEdge, First, RisingEdge, Timer
from cocotb.utils import get_sim_time
from cocotbext.i2c import I2cMemory

from test import Pins
import bench_firmware
import demo_can
import demo_can_node
import demo_ds18b20
import demo_eeprom
import demo_flash
import demo_lin_pair
import demo_neopixel
import demo_pio_spi
import demo_pio_uart_tx
import demo_pio_ws2812
import demo_referee
import demo_snorble
import demo_start_hold

sys.path.insert(0, "../demo")
import sigrok
import start_hold

# 48 MHz, what the Icepi's PLL produces
CLOCK_PS = 20834
# the analyser's rate on the bench
RATE = 24_000_000
# cycles per millisecond; the demos' pauses are kept because CAN's idle time and the
# SK6812's latch need them
MS = 48_000


def decoders():
    """Each demo's sigrok arguments from demo/outside.sh, so the rehearsal decodes exactly
    what the bench decodes."""
    with open("../demo/outside.sh") as f:
        text = f.read()
    return {
        act: args.split()
        for act, args in re.findall(
            r"^(\w+)\)\n(?:\s+#.*\n)*\s+ms=\d+\n\s+decode=\"([^\"]*)\"", text, re.M)
    }


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PS, unit="ps").start())
    dut.ena.value = 1
    dut.ui_in.value = 0b100
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)


class Analyser:
    """Records every change on its channels, sampled at RATE into a sigrok session."""

    def __init__(self, channels):
        self.channels = channels
        self.edges = {channel: [(0, level())] for channel, (_, level) in channels.items()}
        for channel in channels:
            cocotb.start_soon(self.watch(channel))

    async def watch(self, channel):
        signal, level = self.channels[channel]
        edges = self.edges[channel]
        while True:
            await signal.value_change
            now = level()
            if now != edges[-1][1]:
                edges.append((get_sim_time("ps"), now))

    def levels(self, channel):
        return self.edges[channel]

    def write(self, path):
        period = 10**12 / RATE
        count = int(get_sim_time("ps") // period)
        samples = 0
        for channel, edges in self.edges.items():
            ends = [at for at, _ in edges[1:]] + [count * period]
            pieces = [
                bytes([level << channel]) * (
                    min(count, math.ceil(end / period)) - min(count, math.ceil(at / period)))
                for (at, level), end in zip(edges, ends)
            ]
            samples |= int.from_bytes(b"".join(pieces), "big")
        sigrok.write(path, RATE, samples.to_bytes(count, "big"))


def bit(signal, n=None):
    """A line's level: 1 for anything not driven low."""
    def level():
        text = str(signal.value)
        return 0 if (text[len(text) - 1 - n] if n is not None else text) == "0" else 1

    return signal, level


def outside_line(act):
    """The sigrok arguments from the "# outside:" line of a protocol's own demo, read the
    way demo/outside.sh reads them."""
    with open("../python/demo_%s.py" % act) as f:
        line = next(ln for ln in f if ln.startswith("# outside: "))
    return line.split("decode=", 1)[1].split()


def decode(analyser, act, args=None):
    """What sigrok decodes, using the demo's arguments unless others are given."""
    path = "outside_%s.sr" % act
    analyser.write(path)
    args = args or decoders()[act]
    # sigrok's decoders use the system Python, not the simulator's, and ours sit next to
    # its own, as demo/decode.py arranges
    env = {k: v for k, v in os.environ.items() if not k.startswith("PYTHON")}
    env.setdefault("SIGROKDECODE_DIR", os.path.abspath("../demo/decoders"))
    run = subprocess.run(
        ["sigrok-cli", "-i", path] + args, capture_output=True, text=True, env=env
    )
    assert run.returncode == 0, run.stderr
    out = run.stdout
    cocotb.log.info("sigrok, as demo/outside.sh %s decodes the bench:\n%s", act, out)
    return out.splitlines()


def acted(dut, pins=None):
    """The transfer and pause_ms functions for a demo's thread, and the log it writes to."""
    pins = pins or Pins(dut)
    lines = []

    @resume
    async def transfer(data):
        return await pins.transfer(data)

    @resume
    async def pause_ms(n):
        await ClockCycles(dut.clk, n * MS)

    def log(text=""):
        cocotb.log.info(text)
        lines.append(text)

    return transfer, pause_ms, log, lines


@cocotb.test()
async def test_lin_pair(dut):
    await reset(dut)
    transfer, pause_ms, log, _ = acted(dut)
    analyser = Analyser({7: bit(dut.lin)})
    assert await bridge(demo_lin_pair.run)(transfer, pause_ms, log)
    assert decode(analyser, "lin_pair", outside_line("lin_pair")) == demo_lin_pair.lines()


@cocotb.test()
async def test_lin_other_id(dut):
    await reset(dut)
    transfer, pause_ms, log, _ = acted(dut)
    assert await bridge(demo_lin_pair.run)(transfer, pause_ms, log, pid=0xFB)


def in_mode(args, mode):
    """sigrok arguments with the spi decoder set to mode."""
    return [a.replace("spi:", "spi:cpol=%d:cpha=%d:" % (mode >> 1, mode & 1), 1) for a in args]


@cocotb.test()
@cocotb.parametrize(mode=[0, 3])
async def test_flash(dut, mode):
    """The flash demo's commands against picosoc's spiflash.v. That model only covers
    release from power down and reads, so the test wakes it and reads back a page it was
    loaded with, in mode 0 (as the demo runs) and in mode 3 (the flash's other mode). JEDEC
    ID, status, program and erase aren't modelled, so they are only scripted."""
    await reset(dut)
    page = [(0x5A + 11 * i) & 0xFF for i in range(demo_flash.PAGE)]
    for i, value in enumerate(page):
        dut.flash.memory[demo_flash.SECTOR + i].value = value
    # CS is low from reset until the firmware starts, like on the bench
    dut.flash_wired.value = 1
    analyser = Analyser({
        0: bit(dut.uo_out, 6), 1: bit(dut.uo_out, 5), 2: bit(dut.miso), 3: bit(dut.uo_out, 7),
    })
    transfer, pause_ms, log, _ = acted(dut)

    def act():
        host = demo_flash.pe.Host(transfer)
        demo_flash.start(host, getattr(demo_flash.bench_firmware, "SPI_CS_MODE%d" % mode))
        flash = demo_flash.Flash(host, pause_ms)
        flash.wake()
        back = flash.read(demo_flash.SECTOR, demo_flash.PAGE)
        log("read 0x%06x: %s ..." % (demo_flash.SECTOR, demo_flash.bench.hexs(back[:8])))
        return back, demo_flash.bench.faults(host)

    back, faults = await bridge(act)()
    lines = decode(analyser, "flash", in_mode(decoders()["flash"], mode))
    assert back == page
    assert faults == 0
    assert "spiflash-1: Command: Release from deep powerdown / Read electronic ID (RDP/RES)" in lines
    read = "spiflash-1: Read data (addr 0x%06x, %d bytes): %s" % (
        demo_flash.SECTOR, demo_flash.PAGE, demo_flash.bench.hexs(page))
    assert read in lines, lines


def cocotbext_spi():
    """cocotbext-spi 0.5.0 predates cocotb 2, which dropped BaseClock (only the master's
    base uses it) and a scalar's .integer (which the slaves read)."""
    import cocotb.clock
    from cocotb.types import Logic

    cocotb.clock.BaseClock = getattr(cocotb.clock, "BaseClock", object)
    if not hasattr(Logic, "integer"):
        Logic.integer = property(int)
    from cocotbext import spi
    from cocotbext.spi.devices.generic import SpiSlaveLoopback

    return spi, SpiSlaveLoopback


# 9 cycles at 48 MHz is the minimum CS high time the kernel proves, 187.5 ns; 190 fails
FRAME_SPACING_NS = 180


@cocotb.test()
@cocotb.parametrize(mode=[0, 1, 2, 3])
async def test_spi_modes(dut, mode):
    """The SPI master with chip select in each mode against cocotbext-spi's loopback slave
    of that mode. The slave answers each 16-bit frame with the previous one and fails if CS
    rises inside a frame or falls less than FRAME_SPACING_NS after it rose. The pins are
    decoded by sigrok's spi decoder with the mode's cpol and cpha."""
    spi, SpiSlaveLoopback = cocotbext_spi()
    await reset(dut)
    # test_flash leaves the flash wired
    dut.flash_wired.value = 0
    config = spi.SpiConfig(word_width=16, cpol=bool(mode >> 1), cpha=bool(mode & 1),
                           frame_spacing_ns=FRAME_SPACING_NS)
    SpiSlaveLoopback(spi.SpiBus.from_prefix(dut, "spi"), config)
    analyser = Analyser({
        0: bit(dut.uo_out, 6), 1: bit(dut.uo_out, 5), 2: bit(dut.miso), 3: bit(dut.uo_out, 7),
    })
    transfer, _, log, _ = acted(dut)
    frames = [[0x12, 0x34], [0x56, 0x78], [0x9A, 0xBC]]

    def act():
        host = demo_flash.pe.Host(transfer)
        demo_flash.start(host, getattr(demo_flash.bench_firmware, "SPI_CS_MODE%d" % mode))
        # all in one go, so the next frame's words wait in the fifo and CS stays high the minimum time
        words = [w for high, low in frames for w in (high, low | demo_flash.LAST)]
        got = [b & 0xFF for b in demo_flash.bench.exchange(host, words)]
        replies = [got[i:i + 2] for i in range(0, len(got), 2)]
        log("mode %d replies %s" % (mode, replies))
        return replies, demo_flash.bench.faults(host)

    replies, faults = await bridge(act)()
    assert faults == 0
    assert replies == [[0, 0]] + frames[:-1], replies
    # the flash demo's spi decoder, without the spiflash one stacked on top
    decoder = in_mode(["-P", decoders()["flash"][1].split(",")[0]], mode)

    # CS is low from reset until the firmware starts, which shows up as a transfer with no bytes
    def transfers(frames):
        return ["spi-1: "] + ["spi-1: " + " ".join("%02X" % b for b in f) for f in frames]

    name = "spi_mode%d" % mode
    assert decode(analyser, name, decoder + ["-A", "spi=mosi-transfer"]) == transfers(frames)
    assert decode(analyser, name, decoder + ["-A", "spi=miso-transfer"]) == transfers(replies)


class Memory(I2cMemory):
    """cocotbext-i2c 0.1.2's memory keeps bits of the old address when a two-byte one comes
    in, because its mask isn't shifted to the byte. Here each byte is set in place instead."""

    async def handle_write(self, data):
        if self.addr_ptr < 0:
            await super().handle_write(data)
            return
        shift = 8 * self.addr_ptr
        self.ptr = (self.ptr & ~(0xFF << shift)) | (data << shift)
        self.addr_ptr -= 1


@cocotb.test()
async def test_eeprom(dut):
    """The EEPROM demo against cocotbext-i2c's I2C memory (32 KiB at 0x52), which the demo
    has to find. The model never ends a write cycle, so ACK polling sees no NACK."""
    await reset(dut)
    memory = Memory(
        sda=dut.sda, sda_o=dut.sda_o, scl=dut.scl, scl_o=dut.scl_o, addr=0x52, size=32768
    )
    analyser = Analyser({6: bit(dut.sda), 7: bit(dut.scl)})
    transfer, pause_ms, log, lines = acted(dut)

    @resume
    async def clock():
        return get_sim_time("ns") // 1_000_000

    assert await bridge(demo_eeprom.run)(transfer, clock, pause_ms, log=log)
    page = [(1 + 13 * i) & 0xFF for i in range(demo_eeprom.PAGE)]
    assert list(memory.read_mem(demo_eeprom.PAGE_ADDRESS, demo_eeprom.PAGE)) == page
    assert memory.read_mem(demo_eeprom.BYTE_ADDRESS, 1) == b"\x01"
    # every START, repeated ones included: SCL is high this long before SDA falls. On the
    # bench SCL's rise eats into this, against Fast-mode's 600 ns
    scl = analyser.levels(7)
    setups = [
        (fall - max(at for at, level in scl if at <= fall and level == 1)) / 1000
        for fall, level in analyser.levels(6)[1:]
        if level == 0 and [v for at, v in scl if at <= fall][-1] == 1
    ]
    cocotb.log.info("least START setup: %d ns", min(setups))
    assert min(setups) >= 1000
    decoded = decode(analyser, "eeprom")
    data = " ".join("%02X" % b for b in page)
    for line in [
        "Page write (addr=%04X, 1 byte): 01" % demo_eeprom.BYTE_ADDRESS,
        "Page write (addr=%04X, 64 bytes): %s" % (demo_eeprom.PAGE_ADDRESS, data),
        "Sequential random read (addr=%04X, 64 bytes): %s" % (demo_eeprom.PAGE_ADDRESS, data),
    ]:
        assert "eeprom24xx-1: " + line in decoded, (line, decoded)


class StretchingMemory(Memory):
    """Holds SCL low for a random 0 to 1499 cycles before each byte it takes or gives, as
    cocotbext-i2c does. After a read's first byte, 0.1.2 calls handle_read as the ACK's SCL
    rises, and a hold there would cut that high to nothing, which no slave may do, so this
    one first lets SCL go until the ACK's fall."""

    def __init__(self, *args, seed, **kwargs):
        super().__init__(*args, **kwargs)
        self.random = random.Random(seed)
        self.stretches = []
        self.reading = False

    def handle_start(self):
        super().handle_start()
        self.reading = False

    async def stretch(self):
        cycles = self.random.randrange(1500)
        self.stretches.append(cycles)
        if cycles:
            await Timer(cycles * CLOCK_PS, unit="ps")

    async def handle_write(self, data):
        await self.stretch()
        await super().handle_write(data)

    async def handle_read(self):
        if self.reading:
            self._set_scl(1)
            await FallingEdge(self.scl)
            self._set_scl(0)
        self.reading = True
        await self.stretch()
        return await super().handle_read()


def scl_highs(analyser):
    """How many cycles SCL stays high each time, ignoring the idle bus around a transfer."""
    scl = analyser.levels(7)
    highs = [round((end - at) / CLOCK_PS) for (at, level), (end, _) in zip(scl, scl[1:]) if level]
    return [n for n in highs if n < 4 * demo_eeprom.QUARTER]


@cocotb.test()
async def test_eeprom_stretch(dut):
    """The EEPROM demo on the master that waits on SCL, against a memory that stretches SCL
    before every byte. Every SCL high lasts two quarters from the rise the core sees."""
    await reset(dut)
    memory = StretchingMemory(
        sda=dut.sda, sda_o=dut.sda_o, scl=dut.scl, scl_o=dut.scl_o, addr=0x52, size=32768,
        seed=1,
    )
    analyser = Analyser({6: bit(dut.sda), 7: bit(dut.scl)})
    transfer, pause_ms, log, _ = acted(dut)

    @resume
    async def clock():
        return get_sim_time("ns") // 1_000_000

    assert await bridge(demo_eeprom.run)(
        transfer, clock, pause_ms, log=log, firmware=bench_firmware.I2C_MASTER_STRETCH)
    page = [(1 + 13 * i) & 0xFF for i in range(demo_eeprom.PAGE)]
    assert list(memory.read_mem(demo_eeprom.PAGE_ADDRESS, demo_eeprom.PAGE)) == page
    assert memory.read_mem(demo_eeprom.BYTE_ADDRESS, 1) == b"\x01"
    stretched = [n for n in memory.stretches if n > 2 * demo_eeprom.QUARTER]
    highs = scl_highs(analyser)
    cocotb.log.info(
        "%d stretches past the master's low, up to %d cycles; SCL high %d to %d cycles",
        len(stretched), max(stretched), min(highs), max(highs))
    assert stretched
    assert min(highs) >= 2 * demo_eeprom.QUARTER
    decoded = decode(analyser, "eeprom_stretch")
    data = " ".join("%02X" % b for b in page)
    for line in [
        "Page write (addr=%04X, 1 byte): 01" % demo_eeprom.BYTE_ADDRESS,
        "Page write (addr=%04X, 64 bytes): %s" % (demo_eeprom.PAGE_ADDRESS, data),
        "Sequential random read (addr=%04X, 64 bytes): %s" % (demo_eeprom.PAGE_ADDRESS, data),
    ]:
        assert "eeprom24xx-1: " + line in decoded, (line, decoded)


@cocotb.test()
async def test_eeprom_beside_a_master(dut):
    """The EEPROM demo with another master's reads on the bus, like Pico B's start hold
    build makes them. The run hears the STARTs, refuses, and never drives either line."""
    await reset(dut)
    driven = []

    async def watch():
        while True:
            await dut.uio_oe.value_change
            if int(dut.uio_oe.value) & 0b1100:
                driven.append(get_sim_time("ns"))

    async def reads():
        while True:
            await i2c_reads(dut, 4_424_000)
            await Timer(20, unit="ms")

    watcher = cocotb.start_soon(watch())
    master = cocotb.start_soon(reads())
    transfer, pause_ms, log, lines = acted(dut)

    @resume
    async def clock():
        return get_sim_time("ns") // 1_000_000

    assert not await bridge(demo_eeprom.run)(transfer, clock, pause_ms, log=log)
    master.cancel()
    watcher.cancel()
    # leave the bus released for the later demos, which share it
    dut.sda_o.value = 1
    dut.scl_o.value = 1
    assert "Pico B is mastering the bus: load MicroPython or can_node" in lines, lines
    assert not driven, "the chip drove the bus at %s ns" % driven[:3]


@cocotb.test()
async def test_i2c_stuck_scl(dut):
    """SCL held low from the address's second bit. The master that waits on SCL answers
    that word 0xffff after 65536 polls of four cycles, the others answer at once, and both
    lines are released."""
    await reset(dut)
    transfer, _, log, _ = acted(dut)
    held = []

    async def hold(falls):
        # the bus clear's START, the word's START, and its first bit
        for _ in range(falls):
            await FallingEdge(dut.scl)
        dut.scl_o.value = 0
        held.append(get_sim_time("ns"))

    cocotb.start_soon(hold(3))

    def act():
        host = demo_eeprom.pe.Host(transfer)
        demo_eeprom.bench.load(host, bench_firmware.I2C_MASTER_STRETCH)
        host.start()
        host.push([demo_eeprom.QUARTER])
        words = [
            demo_eeprom.word(0xA4, start=True), demo_eeprom.word(0),
            demo_eeprom.word(0, stop=True), demo_eeprom.word(0xA4, start=True, stop=True),
        ]
        return demo_eeprom.bench.exchange(host, words), demo_eeprom.bench.faults(host)

    replies, faults = await bridge(act)()
    log("replies %s, %d us after SCL was held" % (
        [hex(r) for r in replies], (get_sim_time("ns") - held[0]) // 1000))
    assert replies == [0xFFFF] * 4
    assert faults == 0
    assert (int(dut.uio_oe.value) >> 2) & 3 == 0
    # the later demos share the bus
    dut.scl_o.value = 1


class Ds18b20:
    """A DS18B20 timed per its datasheet. There is no third-party model, so this one is
    ours. It gives a presence pulse 30 to 150 us after a reset, reads a zero held 30 us
    from the falling edge, and supports READ ROM, SKIP ROM, CONVERT T (busy for CONVERTING
    read slots) and READ SCRATCHPAD."""

    CONVERTING = 12

    def __init__(self, dut, rom, scratchpad):
        self.dut = dut
        self.rom = rom
        self.scratchpad = scratchpad
        self.sending = []
        self.received = []
        self.busy = 0
        self.log = []
        self.resets = []
        cocotb.start_soon(self.run())

    async def hold(self, us):
        self.dut.dq_o.value = 0
        await Timer(us, unit="us")
        self.dut.dq_o.value = 1

    def take(self, value):
        self.received.append(value)
        if len(self.received) < 8:
            return
        byte = sum(b << i for i, b in enumerate(self.received))
        self.received = []
        self.log.append("0x%02x" % byte)
        if byte == 0x33:
            self.sending = [(b >> i) & 1 for b in self.rom for i in range(8)]
        elif byte == 0x44:
            self.busy = self.CONVERTING
        elif byte == 0xBE:
            self.sending = [(b >> i) & 1 for b in self.scratchpad for i in range(8)]

    async def run(self):
        while True:
            await RisingEdge(self.dut.dq_held)
            start = get_sim_time("ns")
            # a read slot sends a bit of the pending data, or a zero while converting
            sent = None
            if self.sending:
                sent = self.sending.pop(0)
            elif self.busy:
                self.busy -= 1
                sent = 0
            if sent == 0:
                cocotb.start_soon(self.hold(30))
            await FallingEdge(self.dut.dq_held)
            low = (get_sim_time("ns") - start) / 1000
            if low >= 480:
                self.sending, self.received, self.busy = [], [], 0
                self.log.append("reset")
                self.resets.append(low)
                await Timer(30, unit="us")
                await self.hold(120)
            elif sent is None:
                self.take(1 if low < 15 else 0)


def with_crc(data):
    return data + [demo_ds18b20.crc8(data)]


@cocotb.test()
async def test_ds18b20(dut):
    """The DS18B20 demo against our own model, with its line decoded by sigrok's 1-Wire
    link and network layers."""
    await reset(dut)
    rom = with_crc([0x28, 0xD1, 0xC3, 0x5A, 0x0B, 0x00, 0x00])
    # +25.0625 C (the datasheet's own example) at 12-bit resolution
    pad = with_crc([0x91, 0x01, 0x4B, 0x46, 0x7F, 0xFF, 0x0C, 0x10])
    device = Ds18b20(dut, rom, pad)
    analyser = Analyser({5: bit(dut.dq)})
    transfer, _, log, lines = acted(dut)
    assert await bridge(demo_ds18b20.run)(transfer, log=log)
    assert any("25.0625 C" in line for line in lines), lines
    assert device.log[:3] == ["reset", "0x33", "reset"], device.log
    # 84 units of 6 us, which clears 480 by more than the clock's rounding
    cocotb.log.info("resets low for %s us", sorted(set(round(r, 1) for r in device.resets)))
    assert min(device.resets) >= 500
    decoded = decode(analyser, "ds18b20")
    serial = sum(b << (8 * i) for i, b in enumerate(rom))
    for line in ["ROM command: 0x33 'Read ROM'", "ROM: 0x%016x" % serial, "Data: 0xbe"]:
        assert "onewire_network-1: " + line in decoded, (line, decoded)


class SlowPins(Pins):
    """The host SPI at a different clock: half a period is half cycles, with gap half
    periods between bytes. The RP2040's SPI in mode 0 pauses 1.5 bit times after each byte."""

    def __init__(self, dut, half, gap):
        super().__init__(dut)
        self.half = half
        self.gap = gap

    async def byte(self, out):
        acc = 0
        for b in range(7, -1, -1):
            self.mosi = (out >> b) & 1
            await self.wait(self.half)
            bit = 1 if str(self.dut.uo_out.value)[-1] == "1" else 0
            self.sck = 1
            await self.wait(self.half)
            self.sck = 0
            acc = (acc << 1) | bit
        await self.wait(self.gap * self.half)
        return acc


# SK6812-012 Rev. B/1 p.7, in ns; T0L and T1L have a minimum and no maximum
SK6812 = {"T0H": (250, 400), "T1H": (650, 1000), "T0L": (800, float("inf")), "T1L": (200, float("inf"))}


async def neopixel(dut, gap):
    """The NeoPixel demo with Pico A's SPI at its clock and gap half periods between bytes.
    Every pixel must chain so sigrok sees each frame whole, and nothing may fault."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 4)})
    half = 48_000_000 // demo_neopixel.SPI_HZ // 2
    transfer, pause_ms, log, _ = acted(dut, SlowPins(dut, half, gap))
    # engine 0's tx fifo, which drops a push when full without raising a fault
    level = dut.user_project.core.top.engines.engine_0.tx.level
    most = [0]

    async def watch():
        while True:
            await level.value_change
            most[0] = max(most[0], int(level.value))

    watcher = cocotb.start_soon(watch())
    assert await bridge(demo_neopixel.run)(transfer, pause_ms, log=log)
    watcher.cancel()
    cocotb.log.info("most words waiting: %d of 8", most[0])
    assert most[0] < 8
    decoded = decode(analyser, "neopixel")
    colours = [line.split(": ")[1] for line in decoded if ": #" in line]
    expected = ["#%02x%02x%02x" % p for p in demo_neopixel.PIXELS]
    assert colours == expected + expected[1:] + expected[:1], colours
    assert decoded.count("rgb_led_ws281x-1: RESET") == 2, decoded
    return analyser


@cocotb.test()
async def test_neopixel_back_to_back(dut):
    """The fifo at its fullest, with no pause between bytes."""
    await neopixel(dut, gap=0)


@cocotb.test()
async def test_neopixel(dut):
    """The words at their latest (a byte plus its pause is 9.5 SPI clocks), with every high
    and low time held to the SK6812's datasheet."""
    analyser = await neopixel(dut, gap=3)

    # each bit is a high time followed by a low time, except the last of a frame
    edges = analyser.levels(4)
    times = {name: [] for name in SK6812}
    for (rise, high), (fall, _), (next_rise, _) in zip(edges[1::2], edges[2::2], edges[3::2]):
        assert high == 1
        width, gap = (fall - rise) / 1000, (next_rise - fall) / 1000
        if gap > 5000:
            continue
        one = width > 500
        times["T1H" if one else "T0H"].append(width)
        times["T1L" if one else "T0L"].append(gap)
    for name, (low, high) in SK6812.items():
        seen = sorted(set(round(t) for t in times[name]))
        cocotb.log.info("%s: %s ns, the SK6812 allows %d to %s", name, seen, low, high)
        assert seen and all(low <= t <= high for t in seen), (name, seen)


@cocotb.test()
async def test_can(dut):
    """The CAN demo as demo/outside.sh runs it, armed before the capture. Its frames on OUT1
    are decoded by sigrok as the receiving transceiver's R line. The run arms again, and
    OUT1 stays recessive through that, with the first SOF at least 11 recessive bits after
    the first arm. Nothing ACKs here; on the bench Pico B does."""
    await reset(dut)
    line = Analyser({5: bit(dut.uo_out, 2)})
    transfer, pause_ms, log, _ = acted(dut)
    await bridge(demo_can.arm)(transfer)
    # the capture starts on a recessive line
    await ClockCycles(dut.clk, 2 * demo_can.PERIOD)
    analyser = Analyser({5: bit(dut.uo_out, 2)})
    assert await bridge(demo_can.run)(transfer, pause_ms, log=log)
    edges = line.levels(5)
    assert edges[0][1] == 0, "dominant from reset"
    recessive, first_sof = edges[1][0], edges[2][0]
    bits = (first_sof - recessive) / (CLOCK_PS * demo_can.PERIOD)
    cocotb.log.info("OUT1 recessive %.1f bits before the first SOF", bits)
    assert bits >= 11
    decoded = decode(analyser, "can")
    ids = [line.partition("Identifier: ")[2] for line in decoded if "Identifier: " in line]
    assert ids == ["%d (0x%x)" % (ident, ident) for ident, _ in demo_can.FRAMES], ids
    assert decoded.count("can-1: ACK slot: NACK") == len(demo_can.FRAMES), decoded
    assert not any("must be" in line or "arning" in line for line in decoded), decoded


@cocotb.test()
async def test_can_from_reset(dut):
    """The CAN demo's run with no arm before it, the transmitter wired from reset. Module A's
    R is dominant until the run sets the period, then idle at least 11 bits before the first
    SOF, and sigrok reads every frame from where R let go. A capture from reset wouldn't
    work: sigrok 0.5.3 treats a low level as SOF, so demo/outside.sh arms before it captures."""
    await reset(dut)
    line = Analyser({5: bit(dut.can_rx)})
    later = []

    async def on_recessive():
        await RisingEdge(dut.can_rx)
        later.append(Analyser({5: bit(dut.can_rx)}))

    cocotb.start_soon(on_recessive())
    transfer, pause_ms, log, _ = acted(dut)
    assert await bridge(demo_can.run)(transfer, pause_ms, log=log)
    edges = line.levels(5)
    assert edges[0][1] == 0, "dominant from reset"
    recessive, first_sof = edges[1][0], edges[2][0]
    bits = (first_sof - recessive) / (CLOCK_PS * demo_can.PERIOD)
    cocotb.log.info("R recessive %.1f bits before the first SOF", bits)
    assert bits >= 11
    decoded = decode(later[0], "can")
    assert can_ids(decoded) == ["%d (0x%x)" % (i, i) for i, _ in demo_can.FRAMES], decoded
    assert decoded.count("can-1: ACK slot: NACK") == len(demo_can.FRAMES), decoded
    assert not any("must be" in line or "arning" in line for line in decoded), decoded


# can2040's own lines (SOF to the CRC delimiter) for demo/can_node.c's replies, as printed
# by demo/can_node/golden.c and checked by test/test_can_node.ml
REPLY_LINES = [
    "0000101000010000011100000100100000101000001001111100011110011001",
    "00001010001010000101010011001010101",
    "0110101100010001000111110111110111110111110111110111110111110111110111110111110111110111110111110010101011011101",
    "000001000001000001001000001000001000001000100101101100011",
]
# Pico B's bit time, from a crystal at 500 kbit/s; the chip's is 96 of its cycles
CAN_BIT_PS = 2_000_000


def crc15(bits):
    crc = 0
    for bit in bits:
        top = ((crc >> 14) & 1) ^ bit
        crc = (crc << 1) & 0x7FFF
        if top:
            crc ^= 0x4599
    return crc


class PicoB:
    """Pico B as demo/can_node.c runs can2040, on its own transceiver. It ACKs each frame
    whose CRC holds, and after a frame with ID request waits delay_ms, then sends the replies
    gap_ms apart, each repeated until ACKed. This model samples each bit three quarters in
    from the SOF's fall with no resynchronising, which the simulator's steady clocks allow."""

    def __init__(self, dut, request, replies, delay_ms, gap_ms):
        self.dut = dut
        self.request = request
        self.replies = replies
        self.delay_ms = delay_ms
        self.gap_ms = gap_ms
        self.received = []
        self.attempts = []
        self.pending = []
        self.due = 0
        cocotb.start_soon(self.run())

    def level(self):
        return bit(self.dut.can_rx)[1]()

    async def until(self, ps):
        now = get_sim_time("ps")
        if ps > now:
            await Timer(ps - now, unit="ps")

    async def idle(self, bits):
        """Wait until the bus has been recessive for that many bits, checking every quarter bit."""
        quarters = 0
        while quarters < 4 * bits:
            await Timer(CAN_BIT_PS // 4, unit="ps")
            quarters = quarters + 1 if self.level() else 0

    async def receive(self, sof):
        """Receive the frame whose SOF fell at sof as (id, rtr, dlc, data), ACKing it if its
        CRC holds. Returns None on a stuff, form or CRC error."""
        raw, bits = [], []
        last, run, need = None, 0, None
        while need is None or len(bits) < need or run == 5:
            await self.until(sof + (4 * len(raw) + 3) * CAN_BIT_PS // 4)
            level = self.level()
            raw.append(level)
            if run == 5:
                if level == last:
                    return None
                last, run = level, 1
                continue
            run, last = (run + 1 if level == last else 1), level
            bits.append(level)
            if len(bits) == 19:
                rtr, dlc = bits[12], int("".join(map(str, bits[15:19])), 2)
                need = 19 + (0 if rtr else 8 * min(dlc, 8)) + 15
        await self.until(sof + (4 * len(raw) + 3) * CAN_BIT_PS // 4)
        crc = int("".join(map(str, bits[-15:])), 2)
        if not self.level() or crc != crc15(bits[:-15]):
            return None
        await self.until(sof + (len(raw) + 1) * CAN_BIT_PS)
        self.dut.can_o.value = 0
        await Timer(CAN_BIT_PS, unit="ps")
        self.dut.can_o.value = 1
        def value(b):
            return int("".join(map(str, b)), 2) if b else 0

        data = [value(bits[19 + 8 * i:27 + 8 * i]) for i in range((need - 34) // 8)]
        return value(bits[1:12]), bits[12], value(bits[15:19]), data

    async def send(self, line):
        """Send line once, after an idle bus. Returns whether a receiver ACKed it."""
        await self.idle(11)
        for level in line:
            self.dut.can_o.value = int(level)
            await Timer(CAN_BIT_PS, unit="ps")
        self.dut.can_o.value = 1
        await Timer(3 * CAN_BIT_PS // 4, unit="ps")
        acked = not self.level()
        await Timer(CAN_BIT_PS // 4, unit="ps")
        return acked

    async def run(self):
        await self.idle(11)
        while True:
            if self.pending and get_sim_time("ps") >= self.due:
                tries = 1
                while not await self.send(self.pending[0]):
                    tries += 1
                self.attempts.append(tries)
                self.pending.pop(0)
                self.due = get_sim_time("ps") + self.gap_ms * 10**9
                continue
            fell = FallingEdge(self.dut.can_rx)
            if await First(fell, Timer(CAN_BIT_PS, unit="ps")) is not fell:
                continue
            frame = await self.receive(get_sim_time("ps"))
            await self.idle(7)
            if frame is None:
                continue
            self.received.append(frame)
            if frame[0] == self.request and not frame[1] and not self.pending:
                self.pending = list(self.replies)
                self.due = get_sim_time("ps") + self.delay_ms * 10**9


def can_ids(decoded):
    return [line.partition("Identifier: ")[2] for line in decoded if "Identifier: " in line]


@cocotb.test()
async def test_can_node(dut):
    """The can_node demo against a model of Pico B. After arming, the sender sends four
    frames, each ACKed and the ACK read back, the last one asking for Pico B's four, which
    the receiver ACKs. sigrok decodes both directions on module A's R."""
    await reset(dut)
    # demo/can_node.c waits 300 ms. It's shorter here, but still longer than the host's
    # switch to the receiver (load, certify, wait for its check's turn), 6.7 ms after the
    # request
    pico_b = PicoB(dut, demo_can_node.REQUEST, REPLY_LINES, delay_ms=10, gap_ms=2)
    transfer, pause_ms, log, _ = acted(dut)
    await bridge(demo_can_node.arm)(transfer, log=log)
    await ClockCycles(dut.clk, 2 * demo_can_node.PERIOD)
    analyser = Analyser({5: bit(dut.can_rx)})
    assert await bridge(demo_can_node.run)(transfer, pause_ms, log=log)
    sent = [(ident, 0, len(data), data) for ident, data in demo_can_node.FRAMES]
    assert pico_b.received == sent, pico_b.received
    cocotb.log.info("Pico B's attempts at each reply: %s", pico_b.attempts)
    assert pico_b.attempts == [1] * len(REPLY_LINES)
    decoded = decode(analyser, "can_node")
    frames = sent + demo_can_node.REPLIES
    assert can_ids(decoded) == ["%d (0x%x)" % (f[0], f[0]) for f in frames], decoded
    # sigrok 0.5.3 reads a remote frame's DLC as data bytes (test/can_node.ml's
    # can_remote), so the CRC and ACK slot aren't where it looks for them
    data_frames = [f for f in frames if not f[1]]
    assert decoded.count("can-1: ACK slot: ACK") == len(data_frames), decoded
    assert not any("must be" in line or "arning" in line for line in decoded), decoded


def two_engines(transfer, pause_ms):
    """Set up the receiver in engine 1 with its ACK on OUT2, and the sender in engine 0,
    which gets its period and leaves OUT1 recessive. The receiver then hears eleven idle
    bits."""
    host = demo_can_node.pe.Host(transfer)
    bench = demo_can_node.bench
    firmware = demo_can_node.bench_firmware
    config = dict(firmware.CAN_RECEIVER["config"], set_base=7, out_base=7)
    bench.load(host, dict(firmware.CAN_RECEIVER, config=config), engine=1)
    bench.load(host, firmware.CAN_SENDER, engine=0)
    host.select(1)
    host.start()
    host.select(0)
    host.start()
    host.push([demo_can_node.PERIOD])
    pause_ms(1)


def send(transfer, pause_ms, log, frames):
    """Send frames from engine 0. Returns the ACKs it read, what engine 1 heard, and their faults."""
    host = demo_can_node.pe.Host(transfer)
    bench = demo_can_node.bench
    acks, words = [], []
    for ident, data in frames:
        host.push(demo_can.words(ident, data))
        pause_ms(demo_can_node.FRAME_MS)
        acks += host.pop(bench.rx_level(host))
        # a long frame is seven words, so read each before the next
        host.select(1)
        words += host.pop(bench.rx_level(host))
        host.select(0)
    heard, _ = demo_can_node.frames(words)
    log("engine 0 read %s, engine 1 heard %s" % (acks, heard))
    faults = bench.faults(host)
    host.select(1)
    faults |= bench.faults(host)
    host.select(0)
    return acks, heard, faults


def stop_engine_1(transfer):
    """Stop engine 1; its OUT2 holds the recessive level it left."""
    host = demo_can_node.pe.Host(transfer)
    host.select(1)
    host.stop()
    host.select(0)


@cocotb.test()
async def test_can_chip_to_chip(dut):
    """The chip's sender in engine 0 on OUT1 and its receiver in engine 1 on OUT2, through
    two transceivers on one bus. Engine 1 takes and ACKs each frame and engine 0 reads the
    ACK. With engine 1 stopped, engine 0 reads none. sigrok decodes the bus."""
    await reset(dut)
    dut.can_out2.value = 1
    transfer, pause_ms, log, _ = acted(dut)
    await bridge(two_engines)(transfer, pause_ms)
    analyser = Analyser({5: bit(dut.can_rx)})
    frames = demo_can.FRAMES[:2]
    acks, heard, faults = await bridge(send)(transfer, pause_ms, log, frames)
    assert acks == [0] * len(frames)
    assert heard == [(ident, 0, len(data), data) for ident, data in frames], heard
    assert faults == 0
    await bridge(stop_engine_1)(transfer)
    acks, heard, faults = await bridge(send)(transfer, pause_ms, log, frames)
    assert acks == [1] * len(frames)
    assert heard == [] and faults == 0
    decoded = decode(analyser, "can_node")
    idents = [ident for ident, _ in frames] * 2
    assert can_ids(decoded) == ["%d (0x%x)" % (i, i) for i in idents], decoded
    slots = [line for line in decoded if "ACK slot" in line]
    assert slots == ["can-1: ACK slot: ACK"] * len(frames) + ["can-1: ACK slot: NACK"] * len(
        frames
    ), slots


# Standard-mode at 100 kHz: SCL is low and high 5 us each, and SDA moves a quarter of the way into the low
HALF_PS = 5_000_000
QUARTER_PS = 1_250_000
READS = 3


async def i2c_reads(dut, hold_ps):
    """READS reads from a master that holds each START for hold_ps: START, 0x50 to write,
    repeated START, 0x50 to read, STOP. Nothing answers, so both addresses are NACKed."""

    async def wait(ps):
        await Timer(ps, unit="ps")

    async def clock(sda):
        await wait(QUARTER_PS)
        dut.sda_o.value = sda
        await wait(HALF_PS - QUARTER_PS)
        dut.scl_o.value = 1
        await wait(HALF_PS)

    async def start():
        dut.sda_o.value = 0
        await wait(hold_ps)
        dut.scl_o.value = 0

    async def address(byte):
        for b in [(byte >> i) & 1 for i in range(7, -1, -1)] + [1]:
            await clock(b)
            dut.scl_o.value = 0

    for _ in range(READS):
        await start()
        await address(0xA0)
        await clock(1)
        await start()
        await address(0xA1)
        await clock(0)
        dut.sda_o.value = 1
        await wait(2 * HALF_PS)


async def start_holds(dut, hold_ps):
    """The start hold demo against a master holding every START for hold_ps, with Pico A's
    SPI at the NeoPixel demo's clock. The chip's measured hold must be within a cycle of
    that, the analyser's within a sample, nothing may be driven on the bus, and the stick
    is lit with the host's verdict, which is returned."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 4), 6: bit(dut.sda), 7: bit(dut.scl)})
    driven = []

    async def watch():
        while True:
            await dut.uio_oe.value_change
            if int(dut.uio_oe.value) & 0b1100:
                driven.append(get_sim_time("ns"))

    watcher = cocotb.start_soon(watch())
    half = 48_000_000 // demo_neopixel.SPI_HZ // 2
    transfer, pause_ms, log, _ = acted(dut, SlowPins(dut, half, 3))
    host = demo_start_hold.pe.Host(transfer)
    await bridge(demo_start_hold.arm)(host)
    master = cocotb.start_soon(i2c_reads(dut, hold_ps))
    holds = await bridge(demo_start_hold.collect)(host, pause_ms, 2 * READS, 5)
    await master
    faults = await bridge(demo_start_hold.bench.faults)(host)
    watcher.cancel()
    verdict = demo_start_hold.judge(holds, log)
    cycles = hold_ps / CLOCK_PS
    assert len(holds) == 2 * READS, holds
    assert all(abs(h - cycles) <= 1 for h in holds), (holds, cycles)
    assert faults == 0
    assert not driven, "the chip drove the bus at %s ns" % driven[:3]
    decoded = decode(analyser, "start_hold")
    assert decoded.count("i2c-1: Start") == READS, decoded
    assert decoded.count("i2c-1: Start repeat") == READS, decoded
    seen, sample = start_hold.holds("outside_start_hold.sr")
    cocotb.log.info("analyser: %s ns, each +-%.1f", sorted(set(round(h) for h in seen)), sample)
    assert len(seen) == 2 * READS
    assert all(abs(h - hold_ps / 1000) <= sample for h in seen), seen
    await bridge(demo_start_hold.light)(host, verdict, pause_ms)
    colours = [line.split(": ")[1] for line in decode(analyser, "neopixel") if ": #" in line]
    colour = demo_start_hold.GREEN if verdict else demo_start_hold.RED
    assert colours == ["#%02x%02x%02x" % colour] * 8, colours
    return verdict


@cocotb.test()
async def test_start_hold_pio_i2c(dut):
    """pio/i2c's START is 10 PIO cycles at 125 MHz over 39.0625, i.e. 3.125 us, which the
    host must FAIL against 4.0 us."""
    assert await start_holds(dut, 3_125_000) is False


@cocotb.test()
async def test_start_hold_hardware_i2c(dut):
    """The RP2040 I2C block's START, taken as its SCL high time: HCNT + SPKLEN + 7 = 553
    cycles at 125 MHz, i.e. 4.424 us, which the host must PASS."""
    assert await start_holds(dut, 4_424_000) is True


async def refereed(dut, act, **kwargs):
    """Run act(referee) as Pico A does, switching the SPI clock as the script switches it.
    Returns the demo's result, each cheat's start bit fall on wire 20 and its period,
    engine 1's irq rises, the analyser on OUT3 and the log. Wire 20 and the irq never
    reach a pad, so they come from the RTL."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 4)})
    pins = SlowPins(dut, 48_000_000 // demo_referee.HOST_HZ // 2, 3)
    _, pause_ms, log, lines = acted(dut, pins)
    engines = dut.user_project.core.top.engines
    check = demo_referee.check

    def cycle():
        return int(get_sim_time("ps")) // CLOCK_PS

    def rate(hz):
        pins.half = 48_000_000 // hz // 2

    # (cycle, period) of each restart's push to engine 0, whose first word is the period
    pushes = []
    periods = {check.PERIOD + slip for slip in (-2, -1, 0, 1, 2)}

    @resume
    async def transfer(data):
        if data[0] == 0x80 | demo_referee.pe.TX and (data[1] << 8 | data[2]) in periods:
            pushes.append((cycle(), data[1] << 8 | data[2]))
        return await pins.transfer(data)

    wire, irqs = [(0, 0)], []

    async def watch_wire():
        while True:
            await engines.engine_0.pin_out.value_change
            level = (int(engines.engine_0.pin_out.value) >> check.WIRE) & 1
            if level != wire[-1][1]:
                wire.append((cycle(), level))

    async def watch_irq():
        while True:
            await engines.engine_1.irq.value_change
            if int(engines.engine_1.irq.value):
                irqs.append(cycle())

    watchers = [cocotb.start_soon(watch_wire()), cocotb.start_soon(watch_irq())]
    referee = await bridge(demo_referee.Referee)(transfer, rate, pause_ms, log, **kwargs)
    ok = await bridge(act)(referee)
    for watcher in watchers:
        watcher.cancel()
    cheats = [
        (next(at for at, level in wire if at > pushed and level == 0), period)
        for pushed, period in pushes
        if period != check.PERIOD
    ]
    return ok, cheats, irqs, analyser, lines


def assert_refereed(cheats, irqs, analyser, lines, slips, frames):
    """One alarm per cheat and none on the honest frames, each six cycles after the write
    the rows name appears on wire 20. The stick shows frames after the catches, and there
    are no faults."""
    check = demo_referee.check
    period = check.PERIOD
    assert [p - period for _, p in cheats] == slips, cheats
    assert len(irqs) == len(cheats), (irqs, cheats)
    # the frame test_self_check.ml prints
    edges = [bit * period for bit in range(1, 10)] + [10 * period + 6]
    for (start, glitch), irq in zip(cheats, irqs):
        _, at = check.caught_by(edges, check.GLITCH_BYTE, glitch)
        cocotb.log.info("period %d: irq %d after the start bit, the rows' %d", glitch,
                        irq - start, at)
        assert irq - start == at + 6, (glitch, irq - start, at)
    decoded = decode(analyser, "referee")
    colours = [line.split(": ")[1] for line in decoded if ": #" in line]
    assert colours == [c for frame in frames for c in frame], colours
    assert decoded.count("rgb_led_ws281x-1: RESET") == len(frames), decoded
    assert "faults [0, 0]" in lines, lines


def lit(colour, n):
    return [colour] * n + ["#000000"] * (8 - n)


RED = "#200000"
GREEN = "#002000"


@cocotb.test()
async def test_referee_auto(dut):
    """The referee's auto mode, with cheats one and two cycles late and early. Each cheat is
    caught at the check the rows name, the stick goes red one pixel per catch and sweeps
    green after 21 honest frames, and the checker re-arms and stays quiet on the honest
    frames between."""

    def act(referee):
        return demo_referee.auto(referee, cheats=4, frames=7, linger_ms=0)

    ok, cheats, irqs, analyser, lines = await refereed(
        dut, act, sweep_every=21, sweep_ms=demo_neopixel.LATCH_MS)
    assert ok
    assert "slipped past: 0 of 4" in lines, lines
    sweep = [lit(GREEN, n) for n in range(1, 9)]
    frames = [lit(RED, 1), lit(RED, 2)] + sweep + [lit(RED, 2), lit(RED, 3), lit(RED, 4)]
    assert_refereed(cheats, irqs, analyser, lines, [1, -1, 2, -2], frames)


@cocotb.test()
async def test_referee_play(dut):
    """The game with BOOTSEL pressed on the second and fourth polls: one cycle late, then
    one cycle early. Each is caught, with honest frames before each, and the second press
    is held to the end."""
    reads = iter([False, True, False, True, True, True])

    @resume
    async def poll():
        await ClockCycles(dut.clk, 10)

    def act(referee):
        pressed = demo_referee.button(lambda: next(reads), hold=3)
        ok = demo_referee.play(referee, pressed, poll, restart_every=1)
        return not referee.faults() and ok

    ok, cheats, irqs, analyser, lines = await refereed(dut, act)
    assert ok
    assert "you 0, referee 2" in lines, lines
    assert_refereed(cheats, irqs, analyser, lines, [1, -1], [lit(RED, 1), lit(RED, 2)])


# ws2812.pio's T1 = 3, T2 = 3 and T3 = 4 PIO cycles of 125 ns, at ws2812.c's 800 kHz
WS2812_PIO = {"T0H": 375, "T0L": 875, "T1H": 750, "T1L": 500}


@cocotb.test()
async def test_pio_ws2812(dut):
    """Raspberry Pi's ws2812.pio as demo_pio_ws2812 runs it, with Pico A's SPI at its clock
    and its pause after each byte. Both frames must arrive whole with no fault, and each
    bit's high and low times must be what the program makes on an RP2040, inside the
    SK6812 B/1 sheet's limits."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 4)})
    half = 48_000_000 // demo_pio_ws2812.SPI_HZ // 2
    transfer, pause_ms, log, _ = acted(dut, SlowPins(dut, half, 3))
    assert await bridge(demo_pio_ws2812.run)(transfer, pause_ms, log=log)
    decoded = decode(analyser, "pio_ws2812")
    expected = []
    for pixels in demo_pio_ws2812.FIRMWARE["data"]:
        expected += ["rgb_led_ws281x-1: #%02x%02x%02x" % p for p in pixels]
        expected.append("rgb_led_ws281x-1: RESET")
    assert decoded == expected, decoded
    edges = analyser.levels(4)
    times = {name: set() for name in WS2812_PIO}
    for (rise, high), (fall, _), (next_rise, _) in zip(edges[1::2], edges[2::2], edges[3::2]):
        assert high == 1
        width, gap = round((fall - rise) / 1000), round((next_rise - fall) / 1000)
        if gap > 5000:
            continue
        one = width > 500
        times["T1H" if one else "T0H"].add(width)
        times["T1L" if one else "T0L"].add(gap)
    cocotb.log.info("ns: %s, an RP2040's %s", times, WS2812_PIO)
    assert times == {name: {ns} for name, ns in WS2812_PIO.items()}, times
    assert all(SK6812[name][0] <= ns <= SK6812[name][1] for name, ns in WS2812_PIO.items())


@cocotb.test()
async def test_pio_uart_tx(dut):
    """Raspberry Pi's uart_tx.pio sends uart_tx.c's string on OUT0, which sigrok decodes
    at 115200 baud, with no fault."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 1)})
    transfer, pause_ms, log, _ = acted(dut)
    assert await bridge(demo_pio_uart_tx.run)(transfer, pause_ms, log=log)
    decoded = decode(analyser, "pio_uart_tx")
    data = demo_pio_uart_tx.FIRMWARE["data"].encode()
    assert decoded == ["uart-1: %02X" % b for b in data], decoded


async def w25q64(dut, ident):
    """A W25Q64JV's Read JEDEC ID in mode 0 on spi_miso, which needs no flash model. The
    command's bits are taken on SCK's rising edges and the reply is put out on its falling
    ones."""
    command, taken, reply = 0, 0, []
    while True:
        await First(RisingEdge(dut.spi_sclk), FallingEdge(dut.spi_sclk), RisingEdge(dut.spi_cs))
        if dut.spi_cs.value == 1:
            command, taken, reply = 0, 0, []
            dut.spi_miso.value = 1
        elif dut.spi_sclk.value == 1 and taken < 8:
            command, taken = (command << 1) | int(dut.spi_mosi.value), taken + 1
            if taken == 8 and command == 0x9F:
                reply = [(b >> n) & 1 for b in ident for n in range(7, -1, -1)]
        elif dut.spi_sclk.value == 0 and reply:
            dut.spi_miso.value = reply.pop(0)


@cocotb.test()
async def test_pio_spi(dut):
    """Raspberry Pi's spi.pio spi_cpha0_cs reads the JEDEC ID of a W25Q64JV, which sigrok
    decodes, with no fault."""
    await reset(dut)
    # test_flash leaves the flash wired
    dut.flash_wired.value = 0
    cocotb.start_soon(w25q64(dut, (0xEF, 0x40, 0x17)))
    analyser = Analyser({
        0: bit(dut.uo_out, 6), 1: bit(dut.uo_out, 5), 2: bit(dut.miso), 3: bit(dut.uo_out, 7),
    })
    transfer, pause_ms, log, lines = acted(dut)
    assert await bridge(demo_pio_spi.run)(transfer, pause_ms, log=log)
    assert "JEDEC ID ef 40 17: W25Q64JV" in lines, lines
    decoded = decode(analyser, "pio_spi")
    jedec = re.compile(r"spiflash-1: (Manufacturer ID|Memory type|Device ID): ")
    ident = [d for d in decoded if jedec.match(d)]
    assert ident == ["spiflash-1: Manufacturer ID: 0xef", "spiflash-1: Memory type: 0x40",
                     "spiflash-1: Device ID: 0x17"], decoded


@cocotb.test()
async def test_snorble(dut):
    """Snorble's demo, written from the SNB-1 sheet for the rehearsal. Every byte, each with
    odd parity, must decode on OUT0 with sigrok's snorble decoder and no fault."""
    await reset(dut)
    analyser = Analyser({4: bit(dut.uo_out, 1)})
    transfer, pause_ms, log, _ = acted(dut)
    assert await bridge(demo_snorble.run)(transfer, pause_ms, log=log)
    decoded = decode(analyser, "snorble", outside_line("snorble"))
    expected = []
    for b in demo_snorble.BYTES:
        expected += ["snorble-1: %02X" % b, "snorble-1: Parity OK"]
    assert decoded == expected, decoded
