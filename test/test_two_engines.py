# SPDX-License-Identifier: Apache-2.0
# UART transmitter on engine 0 and receiver on engine 1, connected by wire 20.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

from test import AsyncHost, Pins, assembled, padded, reset
from protocol_emulator import CONTROL, DATA, DATA_ADDR, DEFAULT_CONFIG, FAULTS, PC, PROGRAM, PROGRAM_ADDR, RX, SELECT, STATUS, TX, config_writes

WIRE = 20


async def load(host, engine, config, name):
    """Load and certify. Every engine must be halted for the certificate write."""
    await host.write(SELECT, [engine])
    for reg, word in config_writes(config):
        await host.write(reg, [word])
    await host.write(PROGRAM_ADDR, [0])
    await host.write(PROGRAM, padded(assembled(name)))
    await host.certify_firmware(name)


async def start(host, engine, tx=()):
    await host.write(SELECT, [engine])
    if tx:
        await host.write(TX, list(tx))
    await host.write(CONTROL, [1])


@cocotb.test()
async def test_uart_between_engines(dut):
    await reset(dut)
    host = AsyncHost(Pins(dut).transfer)

    receiver = dict(DEFAULT_CONFIG, in_base=WIRE, jmp_pin=WIRE, capture_pin=WIRE)
    await load(host, 1, receiver, "uart_rx_wire")
    transmitter = dict(DEFAULT_CONFIG, set_base=WIRE, out_base=WIRE)
    await load(host, 0, transmitter, "uart_tx")
    await start(host, 1)
    await start(host, 0, tx=[0x55, 0xA3])

    for _ in range(400):
        await ClockCycles(dut.clk, 1)
        assert int(dut.uo_out.value) >> 1 == 0, "a wire reached a pin"
    # both idle: the sender took its two words and there is no fault or irq
    assert (await host.read(STATUS))[0] == 0

    await host.write(SELECT, [1])
    assert (await host.read(SELECT))[0] == 1
    assert (await host.read(STATUS))[0] == 2 << 10, "two words wait in engine 1's rx fifo"
    assert await host.read(RX, 2) == [0x55, 0xA3]


@cocotb.test()
async def test_one_engine_times_the_other(dut):
    """Engine 1 stamps engine 0's edges. Each is a whole number of bit periods after its
    start bit, as the certificate says. When the host reads the stamps doesn't move any."""
    await reset(dut)
    host = AsyncHost(Pins(dut).transfer)
    period = 434
    data = [0x55, 0xA3]

    logger = dict(DEFAULT_CONFIG, jmp_pin=WIRE, autopush=1)
    await load(host, 1, logger, "edge_logger_wire")
    transmitter = dict(DEFAULT_CONFIG, set_base=WIRE, out_base=WIRE)
    await load(host, 0, transmitter, "uart_tx_host_rate")
    await start(host, 1)
    await start(host, 0, tx=[period] + data)

    frames = []
    for byte in data:
        levels = [0] + [(byte >> i) & 1 for i in range(8)] + [1]
        edges = [bit for bit in range(10) if levels[bit] != (levels[bit - 1] if bit else 1)]
        frames.append((byte, edges))
    expected = 1 + sum(len(edges) for _, edges in frames)

    await host.write(SELECT, [1])
    stamps = []
    for _ in range(200):
        level = ((await host.read(STATUS))[0] >> 10) & 15
        if level:
            stamps += await host.read(RX, level)
        if len(stamps) >= expected:
            break
        await ClockCycles(dut.clk, 100)
    assert len(stamps) == expected, f"{len(stamps)} edges seen, {expected} expected"
    # both still running, no irq, no fault
    assert (await host.read(STATUS))[0] & (FAULTS | 3) == 0
    await host.write(SELECT, [0])
    assert (await host.read(STATUS))[0] & (FAULTS | 3) == 0

    # the first stamp is the line going idle, then come the frames, start bit first
    stamps = stamps[1:]
    for byte, edges in frames:
        measured, stamps = stamps[: len(edges)], stamps[len(edges):]
        offsets = [(stamp - measured[0]) & 0xFFFF for stamp in measured]
        predicted = [bit * period for bit in edges]
        dut._log.info(f"0x{byte:02x} predicted {predicted} measured {offsets}")
        assert offsets == predicted


async def self_check(dut, period):
    """Engine 1 checks engine 0's frames against the certificate's rows at 256 in data
    memory (above the words another program could stream from 0), and reports whether it
    raised its irq. It only does that with a halt."""
    await reset(dut)
    host = AsyncHost(Pins(dut).transfer)
    checker = dict(
        DEFAULT_CONFIG, in_base=WIRE, in_count=1, jmp_pin=WIRE, capture_pin=WIRE, in_shift_right=0,
        autopull=1, pull_threshold=16, autopull_data=1,
    )
    await load(host, 1, checker, "self_check_wire")
    transmitter = dict(DEFAULT_CONFIG, set_base=WIRE, out_base=WIRE)
    await load(host, 0, transmitter, "uart_tx_host_rate")
    # this overrides the certificates, which hold once checked
    await host.write(DATA_ADDR, [0])
    await host.write(DATA, [0x0101] * 16)
    await host.write(DATA_ADDR, [256])
    await host.write(DATA, assembled("uart_tx_host_rate_rows"))
    await start(host, 1)
    await start(host, 0, tx=[period, 0x55, 0xA3])

    await ClockCycles(dut.clk, 3 * 11 * period)
    caught = (await host.read(STATUS))[0] >> 15
    await host.write(SELECT, [1])
    assert (await host.read(STATUS))[0] & (FAULTS | 3) == 3 * caught, "halted with the irq, no fault"
    return caught


@cocotb.test()
async def test_the_chip_passes_its_certified_edges(dut):
    assert not await self_check(dut, 434)


@cocotb.test()
async def test_the_chip_catches_a_bit_period_a_cycle_long(dut):
    assert await self_check(dut, 435)


def underflow_flop(dut):
    """Engine 0's underflow flop in the RTL, or None in a netlist (no hierarchy)."""
    try:
        engine = dut.user_project.core.top.engines.engine_0
    except AttributeError:
        return None
    return next(h for h in engine if "fault$underflow" in h._name)


@cocotb.test()
async def test_a_faulted_engine_lets_go_of_its_pins(dut):
    """Engine 0 drives uio 0 and OUT0 until it underflows. From the edge where the fault
    shows, the chip drives neither, and engine 0 stays halted through a start until a
    reset. Engine 1 toggles uio 1 throughout."""
    await reset(dut)
    host = AsyncHost(Pins(dut).transfer)
    releaser = dict(DEFAULT_CONFIG, set_base=12, side_set_count=1, side_set_base=5)

    async def start_both():
        await load(host, 1, dict(DEFAULT_CONFIG, set_base=13), "blink")
        await load(host, 0, releaser, "fault_release")
        await start(host, 1)
        await start(host, 0)
        await ClockCycles(dut.clk, 10)
        assert int(dut.uio_oe.value) & 3 == 3 and int(dut.uio_out.value) & 1 == 1
        assert int(dut.uo_out.value) >> 1 & 1 == 1, "OUT0 driven high"
        assert (await host.read(STATUS))[0] & (FAULTS | 1) == 0, "running, no fault"

    await start_both()
    flop = underflow_flop(dut)
    samples = []

    async def sample():
        while True:
            await FallingEdge(dut.clk)
            fault = None if flop is None else int(flop.value)
            samples.append((int(dut.uio_oe.value), int(dut.uio_out.value), fault))

    watcher = cocotb.start_soon(sample())
    # one word for the first pull and none for the second
    await host.write(TX, [0])
    status = (await host.read(STATUS))[0]
    watcher.cancel()
    assert status & (FAULTS | 1) == 0x05, f"halted with the underflow, STATUS {status:#06x}"
    released = next(n for n, (oe, _, _) in enumerate(samples) if not oe & 1)
    if flop is not None:
        shows = next(n for n, (_, _, fault) in enumerate(samples) if fault)
        assert released == shows, f"uio 0 let go {released - shows} cycles after the fault"
    assert all(not oe & 1 for oe, _, _ in samples[released:])
    assert int(dut.uo_out.value) >> 1 & 1 == 0, "OUT0 back at its power-up level"
    assert all(oe & 2 for oe, _, _ in samples), "engine 1 drives throughout"
    assert {out & 2 for _, out, _ in samples[released:]} == {0, 2}, "and toggles on"

    pc = (await host.read(PC))[0]
    await host.write(CONTROL, [1])
    await ClockCycles(dut.clk, 20)
    assert (await host.read(STATUS))[0] & (FAULTS | 1) == 0x05, "a start leaves it halted"
    assert (await host.read(PC))[0] == pc
    assert int(dut.uio_oe.value) & 1 == 0

    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    assert int(dut.uio_oe.value) == 0
    await start_both()
