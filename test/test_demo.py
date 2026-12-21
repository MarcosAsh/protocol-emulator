# SPDX-License-Identifier: Apache-2.0
"""The bench demos' own Python, run blocking in a thread like the host Pico does, with
each SPI frame as one cocotb transfer."""

import collections
import os
import sys
import types

import cocotb
from cocotb.task import bridge, resume
from cocotb.triggers import ClockCycles, Timer
from cocotb.utils import get_sim_time

from test import AsyncHost, Pins, reset
from test_usb_board import J, SE0, Wire, data_packet, token
import protocol_emulator
from protocol_emulator import CONTROL, FAULTS, SELECT, STATUS, TX, Host
import demo_draw
import demo_self_check
import demo_self_timing
import demo_sweep
import demo_usb
import sweep_firmware
import usb_board
import usb_device_firmware
import usb_live

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "demo"))
import draw  # noqa: E402
import outline  # noqa: E402

# cycles per microsecond at 48 MHz, for the Pico's pauses
US = 48


def cycle():
    return int(get_sim_time("ns")) // 20


async def watch_out0(dut, out0):
    """Append OUT0's (cycle, level) every time it changes."""
    while True:
        await dut.uo_out.value_change
        level = 1 if str(dut.uo_out.value)[-2] == "1" else 0
        if level != out0[-1][1]:
            out0.append((cycle(), level))


async def assert_no_faults(pins):
    host = AsyncHost(pins.transfer)
    for engine in (0, 1):
        await host.write(SELECT, [engine])
        assert (await host.read(STATUS))[0] & FAULTS == 0, f"engine {engine} faulted"


@cocotb.test()
async def test_self_timing(dut):
    await reset(dut)
    pins = Pins(dut)

    @resume
    async def transfer(data):
        return await pins.transfer(data)

    @resume
    async def pause():
        await ClockCycles(dut.clk, 300 * US)

    # OUT0's level from each cycle onwards
    out0 = [(0, 0)]

    def level_at(cycle):
        return [level for at, level in out0 if at <= cycle][-1]

    watcher = cocotb.start_soon(watch_out0(dut, out0))
    text = b"Hi!"
    ok = await bridge(demo_self_timing.run)(transfer, text=text, pause=pause)
    watcher.cancel()
    assert ok
    # OUT0 echoes the wire, so the text appears twice at 9600 baud
    period = demo_self_timing.PERIOD
    falls = [at for at, level in out0 if level == 0][1:]
    received, next_start = [], 0
    for fall in falls:
        if fall < next_start:
            continue
        middle = fall + period // 2
        bits = [level_at(middle + (i + 1) * period) for i in range(8)]
        assert level_at(middle + 9 * period) == 1, "stop bit"
        received.append(sum(b << i for i, b in enumerate(bits)))
        next_start = middle + 9 * period
    assert bytes(received) == text * 2, received


@cocotb.test()
async def test_sweep(dut):
    """Demo 2 for every swept firmware, with each poll taking as long as the table allows
    the Pico. Every edge must land where the kernel's rows along the model's path put it."""
    await reset(dut)
    pins = Pins(dut)

    @resume
    async def transfer(data):
        return await pins.transfer(data)

    @resume
    async def pause():
        await ClockCycles(dut.clk, sweep_firmware.POLL)

    assert await bridge(demo_sweep.run)(transfer, pause=pause)


class Done(Exception):
    """Raised to end serve(), which runs forever on the Pico."""


def uart_frames(edges, period):
    """(start, byte) for each frame in a line's (cycle, level) edges; the first edge is the
    line going idle. Every edge must be a whole number of periods after its start bit."""
    assert edges[0][1] == 1, "idle high"
    frames, rest = [], edges[1:]
    while rest:
        start = rest[0][0]
        frame = [(at - start, level) for at, level in rest if at < start + 10 * period]
        assert all(offset % period == 0 for offset, _ in frame), frame
        levels = {offset // period: level for offset, level in frame}
        bits = [0]
        for bit in range(1, 10):
            bits.append(levels.get(bit, bits[-1]))
        assert bits[9] == 1, "stop bit"
        frames.append((start, sum(b << n for n, b in enumerate(bits[1:9]))))
        rest = rest[len(frame):]
    return frames


def assert_typed(dut, out0, period, taken, text):
    """OUT0 carries text, each key after the laptop acknowledges its report and before the
    next report. taken holds the cycle of each report's ACK, three per key."""
    frames = uart_frames(out0[1:], period)
    dut._log.info(f"OUT0 frames at {[start for start, _ in frames]}, report ACKs at {taken}")
    assert bytes(byte for _, byte in frames) == text, frames
    for n, (start, _) in enumerate(frames):
        key = text[n:n + 1]
        assert taken[3 * n] < start < taken[3 * n + 1], f"{key} out of step with its report"


async def act3(dut, queue, logs):
    """Demo 3's enumeration as the Pico runs it, serving queue and logging with logs(host).
    Returns the host's handles, OUT0's edges, the board, and end(), which stops the Pico
    and checks that neither engine faulted."""
    await reset(dut)
    dut.uio_in.value = 2
    pins = Pins(dut)
    wire = Wire(dut)
    board = usb_board.Board(demo_usb.DESCRIPTORS)
    # engine 0's starts (engine 1's start comes first)
    starts, selected, done = [], [0], [False]

    @resume
    async def transfer(data):
        if done[0]:
            raise Done
        replies = await pins.transfer(data)
        if data[:2] == [0x80 | SELECT, 0]:
            selected.append(data[2])
        if data == [0x80 | CONTROL, 0, 1] and selected[-1] == 0:
            starts.append(get_sim_time("ns") // 20)
        return replies

    @resume
    async def lines():
        return int(dut.uio_in.value) & 3

    # a millisecond is 1,000 cycles here, which keeps the reset short enough to simulate
    @resume
    async def ms():
        return get_sim_time("ns") // 20_000

    out0 = [(0, 0)]
    watcher = cocotb.start_soon(watch_out0(dut, out0))

    def serve():
        host = Host(transfer)
        log = logs(host)
        try:
            demo_usb.serve(host, board, queue, demo_usb.se0_reset(lines, ms), log)
        except Done:
            pass

    server = cocotb.start_soon(bridge(serve)())

    async def until(condition, cycles=200_000):
        for _ in range(cycles // 100):
            if condition():
                return
            await ClockCycles(dut.clk, 100)
        raise AssertionError("timed out")

    async def setup(address, request):
        await wire.send(token(0x2D, address, 0))
        await wire.drive(J, 3)
        await wire.send(data_packet(0xC3, request))
        assert await wire.listen() == [0xD2]

    # the cycle where each IN's ACK starts
    acked = []

    async def poll_in(address, endpoint):
        """An IN's data packet, requested again after each NAK, then acknowledged."""
        for _ in range(100):
            await wire.send(token(0x69, address, endpoint))
            packet = await wire.listen()
            if packet != [0x5A]:
                break
            await wire.drive(J, 200)
        acked.append(int(get_sim_time("ns")) // 20)
        await wire.send([0xD2])
        await wire.drive(J, 4)
        return packet

    async def status_out(address=0):
        await wire.send(token(0xE1, address, 0))
        await wire.drive(J, 3)
        await wire.send(data_packet(0x4B, []))
        assert await wire.listen() == [0xD2]

    # both certificates and both programs go over SPI first (about 1,500 words), and each
    # check waits up to two of the checker's 65,536-cycle turns for its engine
    await until(lambda: starts, cycles=700_000)
    await wire.drive(SE0, 150)
    # idle; the reset rereads this until the reload is done
    dut.uio_in.value = 2
    await until(lambda: len(starts) == 2, cycles=400_000)
    dut._log.info(f"engine 0 started at cycles {starts}")
    await wire.drive(J, 40)

    await setup(0, [0x80, 6, 0, 1, 0, 0, 8, 0])
    assert await poll_in(0, 0) == data_packet(0x4B, demo_usb.DEVICE[:8])
    await status_out()

    await setup(0, [0x00, 5, 3, 0, 0, 0, 0, 0])
    assert await poll_in(0, 0) == data_packet(0x4B, [])
    await until(lambda: len(starts) == 3)

    # reports wait for SET_CONFIGURATION, then for the report descriptor read
    await setup(3, [0x00, 9, 1, 0, 0, 0, 0, 0])
    assert await poll_in(3, 0) == data_packet(0x4B, [])
    length = len(demo_usb.REPORT)
    await setup(3, [0x81, 6, 0, 0x22, 0, 0, length & 0xFF, length >> 8])
    report, pid = [], 0x4B
    while len(report) < length:
        packet = await poll_in(3, 0)
        assert packet == data_packet(pid, packet[1:-2]), packet
        report += packet[1:-2]
        pid = 0xC3 if pid == 0x4B else 0x4B
    assert report == demo_usb.REPORT
    await status_out(3)

    async def end():
        done[0] = True
        await wire.drive(J, 400)
        await server
        watcher.cancel()
        await assert_no_faults(pins)

    return types.SimpleNamespace(
        poll_in=poll_in, setup=setup, until=until, acked=acked, out0=out0, board=board,
        wire=wire, end=end)


def start_log(host):
    """Engine 1 on uart_tx_host_rate at the testbench's 50 MHz, which is 434 cycles per bit."""
    return demo_usb.start_log(
        host,
        demo_usb.words("uart_tx_host_rate"),
        demo_usb.words("uart_tx_host_rate.cert"),
        clock_hz=50_000_000,
    )


@cocotb.test()
async def test_keyboard(dut):
    """Demo 3 typing. After a SET_IDLE the keyboard sends its reports, and engine 1 sends
    each key the host took, out of OUT0, with every edge on its certified cycle."""
    laptop = await act3(dut, demo_usb.reports("hi"), start_log)
    board = laptop.board

    # SET_IDLE once typing has started, with h's report in the fifo. The status packet
    # queues behind it, the status IN drops the report, and the next ACK is the status
    # packet's.
    await laptop.until(lambda: board.pending_report is not None and not board.replies)
    await laptop.setup(3, [0x21, 0x0A, 0, 0, 0, 0, 0, 0])
    await laptop.wire.drive(J, 100)
    assert await laptop.poll_in(3, 0) == data_packet(0x4B, [])

    h, i = demo_usb.KEYS["h"], demo_usb.KEYS["i"]
    # the fifth report, i's release, is only queued once i is logged
    received = [await laptop.poll_in(3, 1) for _ in range(5)]
    taken = laptop.acked[-5:]
    await laptop.end()
    assert received == [
        data_packet(0xC3, [1, 0, h, 0, 0, 0, 0, 0]),
        data_packet(0x4B, [1, 0, 0, 0, 0, 0, 0, 0]),
        data_packet(0xC3, [2, 0, 3, 0]),
        data_packet(0x4B, [1, 0, i, 0, 0, 0, 0, 0]),
        data_packet(0xC3, [1, 0, 0, 0, 0, 0, 0, 0]),
    ], received
    assert board.address == 3
    assert_typed(dut, laptop.out0, 434, taken, b"hi")


@cocotb.test()
async def test_mouse_draw(dut):
    """The drawing's first stroke, the tile's outline split at 127. Each IN carries the next
    report, the reports add up to the outline, and engine 1 sends each report taken."""
    die, cells, _ = outline.read()
    strokes = outline.pen_path(outline.outlines(outline.regions(die, cells)), die, 800)
    data = demo_draw.encode(strokes, 0)
    assert list(data[1:4]) == [1, 0, 0], "the tile starts where the pointer does"
    release = next(at for at in range(4, len(data), 3) if data[at] == 0)
    count = (release - 1) // 3 + 1
    data = data[:release + 3]
    queue = demo_draw.Reports(data, lambda: 0)
    queue.start(0)

    def logs(host):
        start_log(host)
        return demo_draw.logger(host, queue, count, lambda: 0, dut._log.info)

    laptop = await act3(dut, queue, logs)
    received = []
    for _ in range(count):
        received.append(await laptop.poll_in(3, 1))
        # the next poll comes after three bytes at 115200 baud, like the laptop's 10 ms
        await laptop.wire.drive(J, 500)
    taken = laptop.acked[-count:]
    await laptop.end()

    reports = [list(data[at:at + 3]) for at in range(1, len(data), 3)]
    assert received == [
        data_packet(0xC3 if n % 2 == 0 else 0x4B, [2] + report)
        for n, report in enumerate(reports)
    ], received
    drawn, _, end = draw.replay(bytes([0]) + bytes(b for p in received for b in p[2:5]))
    assert draw.drift(strokes[:1], drawn, end) <= 0.5, drawn
    frames = uart_frames(laptop.out0[1:], 434)
    assert [byte for _, byte in frames] == [b for report in reports for b in report], frames
    for n in range(count):
        assert taken[n] < frames[3 * n][0], f"report {n} logged before it was taken"


# test_keyboard_slow_host counts 48 cycles per us even for sleeps. A reload
# can exceed USB's 2 ms after SET_ADDRESS and still fit the bench laptop's 10.7 ms.
#
# Only Verilator runs this test. PICO_SCALE multiplies the costs below.

# Pico A's costs in microseconds: before the call's SPI frame, after it, per word moved,
# then the bytes allocated per call and per word. The frame's simulated wire time is
# subtracted from the first two. bench: timed on Pico A at 200 MHz on 2026-10-01 (8 us call
# included); fit: solved from the bench's load times; est: read off the code.
COSTS = {
    "Host.status": (60, 281, 0, 320, 0),  # bench 341; split, bytes est
    "Host.read": (60, 186, 0, 210, 0),  # bench 246 a word
    "Host.pop": (60, 168, 20.6, 210, 4),  # bench 228 for none, 372 for seven
    "Host.write": (80, 12, 28, 80, 42),  # fit: 120 a word, a full load 21.4 ms
    "PicoHost.write": (40, 12, 18, 64, 0),  # fit: six words 188 (bench), loads 1.3-1.7 ms
    "Board.feed": (50, 0, 0, 8, 0),  # bench: a status OUT's three words 152
    "_reverse": (118, 0, 0, 48, 0),  # bench: a SETUP fed in 2359, in 949 with the table
    "word_bytes": (10, 0, 0, 32, 0),  # est
    "Board._setup": (440, 0, 0, 600, 0),  # bench: that 949 less its feeds and lookups
    "reply": (100, 0, 0, 100, 0),  # est
    "service": (40, 0, 0, 32, 0),  # est; the bench's 260-461 idle is mostly collections
    "bus_reset": (30, 0, 0, 0, 0),  # bench 24 less its Pin reads, and serve's loop 15 est
    "words": (1000, 0, 0, 1900, 0),  # fit: a same address load 1.4 ms less four writes
    "Host.load": (1000, 0, 0, 4100, 0),  # est: the words copied again, then zeros
    "config_writes": (400, 0, 0, 1100, 0),  # est
    "say": (300, 0, 0, 100, 0),  # est: a line printed over the Pico's USB serial
}
# PicoSpi.drain_quiet's native loop, per status read and per rx read and its words, with
# the frame's wire time included in each. est: a PicoHost.status of the bench's 95 minus
# its dict, and a PicoHost.pop of 84 and 7.1 per word minus its call and list
DRAIN_STATUS_US = 60
DRAIN_POP_US, DRAIN_WORD_US = 50, 7.1
PIN_US = 4.7  # est: a Pin read, as a CS edge
# bench: gc.mem_free() with the demo imported, and r3's pauses in serve (660 ms apart there)
GC_HEAP = 200_000
GC_PAUSE_US = 11_000

# The bench laptop, Linux on an xHCI root port. bench: the r1 and r3 logs on Pico A.
RESET_US = 50_000  # USB 2.0 7.1.7.5, a root port's
RESET_RECOVERY_US = 60_000  # bench: 110 ms from each reset to the next SETUP
SET_ADDRESS_US = 10_700  # bench: 10.7 and 10.9 ms from the status ACK to the next SETUP
# est: a completion interrupt, the hub thread waking, the next URB queued. r3 bounds it
# below about 370 us, and nothing else here is less certain
TURNAROUND_US = float(os.environ.get("TURNAROUND_US", 100))
BIND_US = 1_000  # est: driver bound before SET_CONFIGURATION, usbhid before SET_IDLE
OPEN_US = 10_000  # est: input device opened, then EP1 polled
POLL_US = 8_000  # xHCI's interval for bInterval 10 at low speed
# bits between a transfer's transactions, before retrying after a NAK, and before retrying
# after no good reply. bench, the analyser on 2026-10-02: 2.2 us, 57 to 197 us, 20 us
GAP = 3
NAK_RETRY = 85
ERROR_RETRY = 30
TIMEOUT = 17  # bits a host waits for the reply, USB 2.0's 16 to 18
NAK_LIMIT_US = 50_000  # in place of the kernel's 5 s, past any pause the Pico takes
ADDRESS = 16  # bench r3

ACK, NAK, DATA0, DATA1 = 0xD2, 0x5A, 0xC3, 0x4B
PIDS = {ACK: "ACK", NAK: "NAK", 0x1E: "STALL", DATA0: "DATA0", DATA1: "DATA1"}


def bus(dut):
    """D+ | D- << 1 as a Pico watching the bus sees it: the device's level where it drives."""
    if int(dut.uio_oe.value) & 3 == 3:
        return int(dut.uio_out.value) & 3
    return int(dut.uio_in.value) & 3


class Pico:
    """Pico A's clock and the MicroPython it runs on. A call's cost goes on a tab that is
    paid in chip cycles before the Pico next touches the chip, and a garbage collection is
    added to it each time calls have allocated a heap's worth."""

    def __init__(self, dut, scale):
        self.dut = dut
        self.pins = Pins(dut)
        self.scale = scale
        self.owed = 0.0
        self.free = GC_HEAP
        self.depth = 0
        # inside a native loop, where frames are charged one at a time
        self.native = False
        self.done = False
        self.collections = []
        self.undo = []

    def spend(self, us, allocates=0):
        self.owed += us * US * self.scale
        self.free -= allocates
        if self.free <= 0:
            self.collect()

    def collect(self):
        self.collections.append(cycle() + round(self.owed))
        self.owed += GC_PAUSE_US * US * self.scale
        self.free = GC_HEAP

    async def settle(self):
        if self.done:
            raise Done
        cycles = round(self.owed)
        self.owed -= cycles
        if cycles > 0:
            await Timer(cycles * 20, "ns")

    @resume
    async def frame(self, data):
        await self.settle()
        return await self.pins.transfer(data)

    @resume
    async def line(self, pin):
        await self.settle()
        return bus(self.dut) >> (pin - 6) & 1

    @resume
    async def ticks_ms(self):
        await self.settle()
        return cycle() // (1000 * US)

    def costly(self, cost, function, words=None):
        """Wrap function so it costs what COSTS says. With words (which returns the words its
        SPI frame moves) it counts as I/O and is charged at the outermost call only."""
        before, after, per_word, allocates, per_word_allocates = COSTS[cost]

        def charged(*args, **kwargs):
            if words is None:
                self.spend(before, allocates)
                return function(*args, **kwargs)
            if self.depth:
                return function(*args, **kwargs)
            n = words(*args, **kwargs)
            first, then = (before + per_word * n, after) if cost.endswith("write") else (
                before, after + per_word * n)
            cut = max(0, 1 - (64 * (1 + 2 * n) + 11) / US / (first + then))
            self.spend(first * cut, allocates + per_word_allocates * n)
            self.depth += 1
            try:
                return function(*args, **kwargs)
            finally:
                self.depth -= 1
                self.spend(then * cut)

        return charged

    def native_frame(self, out):
        n = (len(out) - 1) // 2
        us = DRAIN_STATUS_US if out[0] == STATUS else DRAIN_POP_US + DRAIN_WORD_US * n
        self.spend(max(0, us - (64 * len(out) + 11) / US), 4 * n)

    def natively(self, function):
        """Wrap function, a native loop over SPI frames, charging each frame as native_frame says."""

        def charged(*args):
            self.native = True
            try:
                return function(*args)
            finally:
                self.native = False

        return charged

    def patch(self, owner, name, value):
        self.undo.append((owner, name, getattr(owner, name)))
        setattr(owner, name, value)

    def charge(self, owner, name, cost, words=None):
        if name in vars(owner):
            self.patch(owner, name, self.costly(cost, vars(owner)[name], words))

    def install(self):
        """Patch in machine and micropython as pico_board uses them and the clock as
        demo_usb.run does, and charge every call, as far as the code in python/ allows."""
        pico = self

        class Pin:
            IN, OUT, PULL_UP, IRQ_FALLING = 0, 1, 1, 2

            def __init__(self, pin, mode=IN, value=0):
                self.pin = pin

            # nobody presses REPLUG here
            def irq(self, handler, trigger):
                pass

            # chip select's edges frame each transfer, which is one cocotb transfer here
            def __call__(self, value=None):
                if value is not None:
                    return None
                pico.spend(PIN_US)
                return pico.line(self.pin)

        class SPI:
            MSB = 0

            def __init__(self, *args, **kwargs):
                pass

            def write_readinto(self, out, into):
                if pico.native:
                    pico.native_frame(out)
                into[:] = bytes(pico.frame(list(out)))

            def write(self, out):
                pico.frame(list(out))

        machine = types.SimpleNamespace(Pin=Pin, SPI=SPI, freq=lambda hz=None: None)
        sys.modules["machine"] = machine
        sys.modules["micropython"] = types.SimpleNamespace(native=lambda f: f)
        sys.modules.pop("pico_board", None)
        import pico_board

        # the laptop enumerates from the start, so detach before attach takes no time
        self.patch(demo_usb, "time",
                   types.SimpleNamespace(ticks_ms=self.ticks_ms, ticks_diff=lambda a, b: a - b,
                                         sleep_ms=lambda ms: None))
        if hasattr(usb_board, "gc"):
            self.patch(usb_board, "gc", types.SimpleNamespace(collect=self.collect))
        se0_reset = demo_usb.se0_reset
        self.patch(demo_usb, "se0_reset",
                   lambda *args, **kwargs: self.costly("bus_reset", se0_reset(*args, **kwargs)))
        def one(*args):
            return 1

        def count(host, count=1):
            return count

        for owner, prefix in ((Host, "Host"), (getattr(pico_board, "PicoHost", None), "PicoHost")):
            if owner is None:
                continue
            self.charge(owner, "status", f"{prefix}.status", one)
            self.charge(owner, "read", f"{prefix}.read", lambda host, reg, count=1: count)
            self.charge(owner, "pop", f"{prefix}.pop", count)
            self.charge(owner, "write", f"{prefix}.write", lambda host, reg, words: len(words))
        if hasattr(pico_board.PicoSpi, "drain_quiet"):
            self.patch(pico_board.PicoSpi, "drain_quiet",
                       self.natively(pico_board.PicoSpi.drain_quiet))
        self.charge(Host, "load", "Host.load")
        self.charge(protocol_emulator, "config_writes", "config_writes")
        self.charge(usb_board.Board, "feed", "Board.feed")
        self.charge(usb_board.Board, "_setup", "Board._setup")
        for name in ("_reverse", "word_bytes", "reply", "service"):
            self.charge(usb_board, name, name)
        self.charge(usb_device_firmware, "words", "words")

    def uninstall(self):
        for owner, name, value in reversed(self.undo):
            setattr(owner, name, value)
        for name in ("machine", "micropython", "pico_board"):
            sys.modules.pop(name, None)


class Failed(Exception):
    """The laptop gave up; carries the kernel's error."""


class Laptop:
    """Linux enumerating a low-speed device on an xHCI root port. A transfer's packets go
    back to back, a NAKed transaction is retried within 60 us, and it gives up with -71
    after three tries."""

    def __init__(self, dut, overflowed):
        self.dut = dut
        self.wire = Wire(dut)
        self.overflowed = overflowed
        self.events = collections.deque(maxlen=20_000)
        self.naks = 0
        # (cycles from a transaction's first try to its answer, the transfer, the kind)
        self.waits = []
        self.addressed = None

    def note(self, what):
        self.events.append((cycle(), what))

    async def idle(self, us, state=J):
        self.dut.uio_in.value = state[0] | (state[1] << 1)
        await Timer(round(us * US) * 20, "ns")

    async def send(self, packet, what):
        self.note(what)
        await self.wire.send(packet)

    async def reply(self):
        packet = await self.wire.listen(TIMEOUT)
        if packet is None:
            self.note("no reply")
        else:
            payload = bytes(packet[1:-2]).hex() if len(packet) > 1 else ""
            self.note(f"{PIDS.get(packet[0], hex(packet[0]))} {payload}".strip())
        return packet

    async def transaction(self, what, kind, send):
        """send() puts a transaction on the wire and returns the reply, either a handshake or
        a good data packet. We send again after a NAK, and after a bad reply up to three
        times."""
        errors, since = 0, cycle()
        while True:
            reply = await send()
            if self.overflowed():
                raise Failed(f"{what}: the rx fifo overflowed")
            if reply == [NAK]:
                self.naks += 1
                if cycle() - since > NAK_LIMIT_US * US:
                    raise Failed(f"{what}: -110, NAKed for {NAK_LIMIT_US // 1000} ms")
            elif reply and (len(reply) == 1 or reply == data_packet(reply[0], reply[1:-2])):
                self.waits.append((cycle() - since, what, kind))
                return reply
            else:
                errors += 1
                if errors == 3:
                    raise Failed(f"{what}: -71, {reply or 'no reply'} to {kind}")
            await self.wire.drive(J, NAK_RETRY if reply == [NAK] else ERROR_RETRY)

    async def setup(self, address, request, what):
        async def send():
            await self.send(token(0x2D, address, 0), f"SETUP {address}")
            await self.wire.drive(J, 3)
            await self.send(data_packet(DATA0, request), f"DATA0 {bytes(request).hex()}")
            return await self.reply()

        if await self.transaction(what, "SETUP", send) != [ACK]:
            raise Failed(f"{what}: SETUP not acknowledged")

    async def data_in(self, address, endpoint, pid, what):
        async def send():
            await self.send(token(0x69, address, endpoint), f"IN {address}/{endpoint}")
            return await self.reply()

        packet = await self.transaction(what, "IN", send)
        if packet[0] != pid:
            raise Failed(f"{what}: {PIDS.get(packet[0], hex(packet[0]))} where {PIDS[pid]} was due")
        await self.send([ACK], "ACK")
        return packet[1:-2]

    async def status_out(self, address, what):
        async def send():
            await self.send(token(0xE1, address, 0), f"OUT {address}")
            await self.wire.drive(J, 3)
            await self.send(data_packet(DATA1, []), "DATA1")
            return await self.reply()

        if await self.transaction(what, "OUT", send) != [ACK]:
            raise Failed(f"{what}: status OUT not acknowledged")

    async def control_read(self, address, request, what):
        await self.setup(address, request, what)
        length, data, pid = request[6] | request[7] << 8, [], DATA1
        while True:
            await self.wire.drive(J, GAP)
            payload = await self.data_in(address, 0, pid, what)
            data += payload
            pid = DATA0 if pid == DATA1 else DATA1
            if len(payload) < 8 or len(data) >= length:
                break
        await self.wire.drive(J, GAP)
        await self.status_out(address, what)
        return data

    async def control_write(self, address, request, what):
        await self.setup(address, request, what)
        await self.wire.drive(J, GAP)
        if await self.data_in(address, 0, DATA1, what) != []:
            raise Failed(f"{what}: data in the status stage")

    async def reset(self):
        self.note("reset")
        await self.idle(RESET_US, SE0)
        await self.idle(RESET_RECOVERY_US)


async def enumerate_and_type(laptop, text, address_us=SET_ADDRESS_US):
    """Replay what the bench laptop did: hub_port_init's two resets around the first read,
    then the descriptors, the configuration, usbhid's requests, and EP1 polling until text
    is typed. Returns the reports and the cycle of each one's ACK."""

    def get(kind, length, recipient=0x80):
        return [recipient, 6, 0, kind, 0, 0, length & 0xFF, length >> 8]

    async def read(address, request, what, expected):
        data = await laptop.control_read(address, request, what)
        if data != expected:
            raise Failed(f"{what}: {bytes(data).hex()}")
        await laptop.idle(TURNAROUND_US)

    await laptop.reset()
    await read(0, get(1, 64), "device descriptor read/64", demo_usb.DEVICE)
    await laptop.reset()
    await laptop.control_write(0, [0, 5, ADDRESS, 0, 0, 0, 0, 0], "SET_ADDRESS")
    laptop.addressed = cycle()
    await laptop.idle(address_us)
    await read(ADDRESS, get(1, 18), "device descriptor read/all", demo_usb.DEVICE)
    configuration = demo_usb.CONFIGURATION
    await read(ADDRESS, get(2, 9), "config index 0 descriptor/start", configuration[:9])
    await read(ADDRESS, get(2, len(configuration)), "config index 0 descriptor/all", configuration)
    await laptop.idle(BIND_US)
    await laptop.control_write(ADDRESS, [0, 9, 1, 0, 0, 0, 0, 0], "SET_CONFIGURATION")
    await laptop.idle(BIND_US)
    await laptop.control_write(ADDRESS, [0x21, 0x0A, 0, 0, 0, 0, 0, 0], "SET_IDLE")
    await laptop.idle(TURNAROUND_US)
    report = demo_usb.REPORT
    await read(ADDRESS, get(0x22, len(report), 0x81), "report descriptor", report)
    await laptop.idle(OPEN_US)

    reports, taken, pid = [], [], DATA0
    for _ in range(10 * len(text)):
        if len(reports) == 3 * len(text):
            break
        start = cycle()
        await laptop.send(token(0x69, ADDRESS, 1), f"IN {ADDRESS}/1")
        packet = await laptop.reply()
        if packet != [NAK]:
            if not packet or packet[0] != pid or packet != data_packet(pid, packet[1:-2]):
                raise Failed(f"EP1 poll: {packet}")
            taken.append(cycle())
            await laptop.send([ACK], "ACK")
            reports.append(packet[1:-2])
            pid = DATA0 if pid == DATA1 else DATA1
        await laptop.idle(POLL_US - (cycle() - start) / US)
    return reports, taken


def timeline(laptop, levels, halts, pico, start, end, span_us=12_000):
    """Text timeline of the laptop's packets, the rx fifo level, engine 0 halting and
    starting, and the Pico's garbage collections over the span up to end. Each is one line,
    and a run of NAKed INs shares one."""
    lines = [(at, what) for at, what in laptop.events]
    lines += [(at, f"    rx fifo {level}") for at, level in levels]
    lines += [(at, f"    engine 0 {'halted' if halted else 'started'}") for at, halted in halts]
    lines += [(at, f"    GC {GC_PAUSE_US * pico.scale / 1000:.0f} ms") for at in pico.collections]
    rows = []
    for at, what in sorted(lines, key=lambda line: line[0]):
        if not end - span_us * US <= at <= end or what == "NAK" and not rows:
            continue
        if rows and rows[-1][1].startswith("IN") and what == "NAK":
            rows[-1][2] += 1
        elif not (rows and rows[-1][2] and what == rows[-1][1]):
            rows.append([at, what, 0])
    return "\n".join(
        f"{(at - start) / (1000 * US):10.3f} ms  {what}" + (f", NAKed {naks} times" if naks else "")
        for at, what, naks in rows)


@cocotb.test(skip=cocotb.SIM_NAME != "Verilator")
async def test_keyboard_slow_host(dut):
    """Demo 3 as demo_usb.run runs it on Pico A, at Pico A's speed, against the bench laptop."""
    await keyboard(dut, live=False)


@cocotb.test(skip=cocotb.SIM_NAME != "Verilator")
async def test_keyboard_address_recovery(dut):
    """Send the first SETUP at the new address as soon as USB 2.0 section 9.2.6.3 allows."""
    await keyboard(dut, live=True)


async def keyboard(dut, live):
    await reset(dut)
    start = cycle()
    scale = float(os.environ.get("PICO_SCALE", 1))
    engine = dut.user_project.core.top.engines.engine_0
    overflow = next(h for h in engine if "fault$overflow" in h._name)
    levels, halts, overflowed, out0 = [(0, 0)], [], [], [(0, 0)]

    async def watch(signal, changes):
        while True:
            await signal.value_change
            changes.append((cycle(), int(signal.value)))

    async def watch_overflow():
        while int(overflow.value) == 0:
            await overflow.value_change
        overflowed.append(cycle())

    watchers = [
        cocotb.start_soon(w)
        for w in (watch(engine.rx_level, levels), watch(engine.halted, halts), watch_overflow(),
                  watch_out0(dut, out0))
    ]
    pico = Pico(dut, scale)
    pico.install()

    said = []

    def run():
        try:
            say = pico.costly("say", said.append)
            if live:
                usb_live.run(demo_usb.reports("hi"), say=say)
            else:
                demo_usb.run("hi", say=say)
        except Done:
            pass

    server = cocotb.start_soon(bridge(run)())
    laptop = Laptop(dut, lambda: overflowed)
    try:
        reports, taken = await enumerate_and_type(laptop, b"hi", 2000 if live else SET_ADDRESS_US)
    except Failed as failure:
        failed, failed_at = failure, cycle()
    else:
        failed = None
        await laptop.idle(500)
    finally:
        pico.done = True
        await server
        pico.uninstall()
    for watcher in watchers:
        watcher.cancel()
    peak = max(level for _, level in levels)
    dut._log.info(
        f"k {scale}: {(cycle() - start) / (1000 * US):.1f} ms of chip, peak rx level {peak}, "
        f"{laptop.naks} NAKs, collections at "
        f"{[round((at - start) / (1000 * US), 1) for at in pico.collections]} ms")
    # USB 2.0 9.2.6: a request's data within 500 ms, a status stage within 50 ms, and the
    # new address within 2 ms of SET_ADDRESS's status stage (Linux waits 10)
    if laptop.waits:
        waited, what, kind = max(laptop.waits)
        dut._log.info(f"longest wait for an answer {waited / (1000 * US):.3f} ms, {kind} of {what}")
    if live and not failed and not overflowed:
        after = [(at - laptop.addressed, packet) for at, packet in laptop.events
                 if at > laptop.addressed]
        assert after[0] == (2000 * US, f"SETUP {ADDRESS}"), after[:3]
        assert after[2][1] == "ACK", after[:3]
        assert not any(at >= laptop.addressed and stopped for at, stopped in halts), halts
        dut._log.info(f"first packets after the SET_ADDRESS ACK (clocks) {after[:3]}")
    elif not live and laptop.addressed is not None:
        ready = next((at for at, halted in halts if not halted and at > laptop.addressed), None)
        dut._log.info(
            "engine 0 never started at the new address" if ready is None else
            f"engine 0 started at the new address {(ready - laptop.addressed) / (1000 * US):.3f}"
            " ms after SET_ADDRESS's status stage")
    if failed or overflowed:
        end = overflowed[0] if overflowed else failed_at
        host = AsyncHost(pico.pins.transfer)
        await host.write(SELECT, [0])
        status = (await host.read(STATUS))[0]
        faults = [name for bit, name in ((2, "underflow"), (3, "overflow")) if status >> bit & 1]
        raise AssertionError(
            f"{failed}; peak rx level {peak}"
            + (f", overflow at {(end - start) / (1000 * US):.3f} ms" if overflowed else "")
            + f", engine 0 faults {faults}\n" + timeline(laptop, levels, halts, pico, start, end))
    assert reports == demo_usb.reports("hi"), reports
    # where the fifo came closest to overflowing
    at = next(at for at, level in levels if level == peak)
    dut._log.info(f"the first peak:\n{timeline(laptop, levels, halts, pico, start, at + 50 * US, 600)}")
    dut._log.info(f"the Pico said {said}")
    assert any(line.startswith("engine 0 is serving") for line in said), said
    assert said[-4:] == [f"address {ADDRESS}", "configured", "typed h", "typed i"], said
    # run() starts the logger for 48 MHz
    assert_typed(dut, out0, (48_000_000 + demo_usb.BAUD // 2) // demo_usb.BAUD, taken, b"hi")
    await assert_no_faults(pico.pins)


@cocotb.test()
async def test_self_check(dut):
    """The self-check as the Pico runs it: the quiet frames all appear on the wire with no
    alarm, then one alarm per glitch from the check the script names, then quiet again.
    Wire 20 never reaches a pad, so the testbench reads it, and engine 1's irq, from the RTL."""
    await reset(dut)
    pins = Pins(dut)
    engines = dut.user_project.core.top.engines

    def cycle():
        return int(get_sim_time("ns")) // 20

    # (cycle, period) of each restart's push
    pushes = []

    @resume
    async def transfer(data):
        if data[0] == 0x80 | TX:
            pushes.append((cycle(), data[1] << 8 | data[2]))
        return await pins.transfer(data)

    @resume
    async def pause():
        await ClockCycles(dut.clk, 300 * US)

    # the wire's level from each cycle it changes, and each rise of engine 1's irq
    wire, irqs = [(0, 0)], []

    async def watch_wire():
        while True:
            await engines.engine_0.pin_out.value_change
            level = (int(engines.engine_0.pin_out.value) >> demo_self_check.WIRE) & 1
            if level != wire[-1][1]:
                wire.append((cycle(), level))

    async def watch_irq():
        while True:
            await engines.engine_1.irq.value_change
            if int(engines.engine_1.irq.value):
                irqs.append(cycle())

    watchers = [cocotb.start_soon(watch_wire()), cocotb.start_soon(watch_irq())]
    frames = 14
    ok = await bridge(demo_self_check.run)(transfer, frames=frames, pause=pause)
    for watcher in watchers:
        watcher.cancel()
    assert ok

    period = demo_self_check.PERIOD
    glitches = [(at, p) for at, p in pushes if p != period]
    assert [p for _, p in glitches] == list(demo_self_check.GLITCHES), pushes
    first, last = glitches[0][0], glitches[-1][0]
    rearmed = next(at for at, _ in pushes if at > last)
    # each quiet run puts every byte on the wire in turn, starting from the line idle high
    before = [edge for edge in wire[1:] if edge[0] < first]
    after = [(rearmed, 1)] + [edge for edge in wire if edge[0] > rearmed]
    for line in before, after:
        quiet = uart_frames(line, period)
        assert bytes(byte for _, byte in quiet) == bytes(range(frames)), quiet
    # one alarm per glitch, none on the quiet frames
    assert len(irqs) == len(glitches), (irqs, glitches)
    # the frame test_self_check.ml prints, as the script reads it from the rows
    edges = [bit * period for bit in range(1, 10)] + [10 * period + 6]
    with open("uart_tx_host_rate_rows.hex") as f:
        assert demo_self_check.certified([int(w, 16) for w in f.read().split()]) == edges
    # the checker's irq shows six cycles after the write it checks appears on the wire
    for (pushed, glitch), irq in zip(glitches, irqs):
        start = next(at for at, level in wire if at > pushed and level == 0)
        moved, check = demo_self_check.caught_by(edges, demo_self_check.GLITCH_BYTE, glitch)
        dut._log.info(f"period {glitch}: moved at {moved}, irq {irq - start} after the start bit")
        assert irq - start == check + 6, (glitch, irq - start, check)
