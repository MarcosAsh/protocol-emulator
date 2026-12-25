# SPDX-License-Identifier: Apache-2.0
# Runs python/demo_board.py and demo_board_check.py on ttboard_fake's RP2 against a
# clock-by-clock model of the host port (host_spi.ml's synchronisers and shifters over a
# register file). The waveforms must keep SCK <= clock / 8. test/test_demo_board.py runs
# the same scripts on the RTL.
import contextlib
import io
import sys
import types

sys.path[:0] = sys.argv[1:3]
import bench  # noqa: E402
import bench_firmware  # noqa: E402
import demo_plinkoo  # noqa: E402
import ethernet  # noqa: E402
import protocol_emulator as pe  # noqa: E402
import ttboard_fake  # noqa: E402

HEX = sys.argv[3]


class Chip:
    """Two engines' registers behind host_spi.ml's frame logic. A started engine whose
    program begins with `uart` takes the bit period, then sends each word on uo[1]. A
    check accepts any program (the RTL test runs the real checker), and a start only
    counts after one."""

    def __init__(self, uart=None, miso_lag=0):
        self.uart, self.miso_lag = uart, miso_lag
        self.ui, self.rst_n, self.carry, self.now, self.settle = 0b100, 1, 0, 0, 0
        self.programs, self.data = [[0] * 512 for _ in range(2)], [0] * 512
        self.reset()

    def reset(self):
        """Resets the flops; the SRAM keeps its words."""
        self.sync = [0b100, 0b100]
        self.sck, self.selected, self.count, self.shift_in, self.shift_out = 0, False, 0, 0, 0
        self.misos = [0] * (1 + self.miso_lag)
        self.state, self.cmd, self.high, self.value = "cmd", 0, 0, 0
        self.program_addr, self.data_addr, self.select, self.accepted = 0, 0, 0, 0
        self.engines = [dict(halted=1, tx=[], rx=[], program=program, config={}, period=None,
                             free_at=0, frames=[], certified=0, refused=0, lines=[])
                        for program in self.programs]

    def power_down(self):
        """Deselected: every flop and SRAM word becomes arbitrary."""
        self.reset()
        for words in self.programs + [self.data]:
            words[:] = [(i * 0x6F4B + 0x3A) & 0xFFFF for i in range(len(words))]

    # backend
    def run(self, board, ticks, stop=None):
        ttboard_fake.run_sync(self, board, ticks, stop)

    def drive(self, ui, rst_n):
        self.ui, self.rst_n = ui, rst_n
        self.settle = 5 + self.miso_lag

    def pads(self):
        """MISO arrives miso_lag clocks late, as longer pads and mux would make it."""
        return self.misos[0] | self.line(self.engines[0]) << 1, 0

    def elapse(self, board, ticks):
        if not board.clock_hz:
            return
        cycles, self.carry = divmod(self.carry + ticks * board.clock_hz, board.sys_hz)
        while cycles and self.settle:
            self.clock()
            cycles -= 1
            self.settle -= 1
        self.now += cycles
        for e in self.engines:
            self.serve(e)

    def clock(self):
        self.now += 1
        if not self.rst_n:
            self.reset()
            return
        # the edge detect's register: shift_out moves on the third edge, like in the RTL
        ui = self.sync[0]
        self.sync = [self.sync[1], self.ui]
        sck, mosi, selected = ui & 1, (ui >> 1) & 1, not (ui >> 2) & 1
        rise = selected and sck and not self.sck
        fall = selected and not sck and self.sck
        start = selected and not self.selected
        self.sck, self.selected = sck, selected
        if start:
            self.count, self.state, self.shift_out = 0, "cmd", 0
        if rise:
            self.shift_in = ((self.shift_in << 1) | mosi) & 0xFF
            self.count = (self.count + 1) & 7
            if self.count == 0:
                self.byte(self.shift_in)
        if fall:
            if self.count == 0:
                self.shift_out = self.load()
            else:
                self.shift_out = (self.shift_out << 1) & 0xFF
        for e in self.engines:
            self.serve(e)
        self.misos = self.misos[1:] + [int(self.selected and self.shift_out >> 7)]

    # register layer
    def byte(self, b):
        if self.state == "cmd":
            self.cmd, self.state = b, "high"
        elif self.state == "high":
            self.high, self.state = b, "low"
        else:
            self.state = "high"
            reg = self.cmd & 0x7F
            if self.cmd & 0x80:
                self.write(reg, self.high << 8 | b)
            elif reg == pe.RX and self.engines[self.select]["rx"]:
                self.engines[self.select]["rx"].pop(0)

    def load(self):
        if self.state == "high":
            self.value = 0 if self.cmd & 0x80 else self.read(self.cmd & 0x7F)
            return self.value >> 8
        return self.value & 0xFF

    def read(self, reg):
        e = self.engines[self.select]
        return {
            pe.STATUS: e["halted"] | len(e["tx"]) << 6 | len(e["rx"]) << 10,
            pe.NOW_LO: self.now & 0xFFFF, pe.NOW_HI: (self.now >> 16) & 0xFF,
            pe.PROGRAM_ADDR: self.program_addr, pe.DATA_ADDR: self.data_addr,
            pe.SELECT: self.select, pe.RX: e["rx"][0] if e["rx"] else 0,
            pe.CHECK_STATUS: self.accepted << 1 | e["certified"] << 2 | e["refused"] << 3,
        }.get(reg, 0)

    def write(self, reg, w):
        e = self.engines[self.select]
        if reg == pe.CONTROL:
            if w & 0x10 and e["halted"]:
                self.accepted = 1
                e.update(certified=1, refused=0)
            elif w & 1 and e["halted"] and not e["certified"]:
                e["refused"] = 1
            elif w & 1 and e["halted"]:
                e.update(halted=0, free_at=self.now + 4)
            if w & 4:
                e.update(halted=1, period=None, frames=[])
            if w & 8 and e["halted"]:
                e.update(tx=[], rx=[])
        elif reg == pe.LINE and e["halted"]:
            e["lines"].append(w)
            e["certified"] = 0
        elif reg == pe.PROGRAM_ADDR:
            self.program_addr = w & 511
        elif reg == pe.PROGRAM:
            if all(x["halted"] for x in self.engines):
                e["program"][self.program_addr] = w
                e["certified"] = 0
            self.program_addr = (self.program_addr + 1) & 511
        elif reg == pe.SELECT:
            self.select = w & 1
        elif reg == pe.DATA_ADDR:
            self.data_addr = w & 511
        elif reg == pe.DATA:
            if all(x["halted"] for x in self.engines):
                self.data[self.data_addr] = w
            self.data_addr = (self.data_addr + 1) & 511
        elif pe.CONFIG <= reg < pe.CHECK_BASE and e["halted"]:
            e["config"][reg] = w
            e["certified"] = 0
        elif reg == pe.TX and len(e["tx"]) < 8:
            e["tx"].append(w)

    # uart_tx_host_rate, as a schedule of frames
    def serve(self, e):
        if e["halted"] or not self.uart or e["program"][:len(self.uart)] != self.uart:
            return
        while e["tx"] and e["free_at"] <= self.now:
            w = e["tx"].pop(0)
            if e["period"] is None:
                e["period"], e["idle_from"], e["free_at"] = w, e["free_at"], e["free_at"] + 4
            else:
                start = max(e["free_at"], self.now) + 5
                e["frames"].append((start, w))
                e["free_at"] = start + 10 * e["period"] + 2

    def line(self, e):
        if e["period"] is None:
            return 0
        for start, w in e["frames"]:
            bit = (self.now - start) // e["period"]
            if 0 <= bit < 10:
                return 0 if bit == 0 else 1 if bit == 9 else (w >> (bit - 1)) & 1
        return int(self.now >= e["idle_from"])


def board(chip=None, **kwargs):
    b = ttboard_fake.Board(chip or Chip(), **kwargs)
    return b, b.install()


def edges(b, clock_hz):
    """Each change on the pads as (chip cycle, ui byte)."""
    return [(t * clock_hz, ui) for t, ui in b.trace]


def assert_spi_timing(trace, clock_hz, sck_hz):
    """Checks that SCK's half periods are four clocks or more, MOSI only moves with SCK low,
    and CS_N frames whole bytes, each more than two clocks from an SCK edge."""
    half = clock_hz / sck_hz / 2
    rises = falls = 0
    last_sck, last_edge, cs_n = None, None, 1
    for (at, ui), (_, before) in zip(trace[1:], trace):
        sck, mosi, new_cs = ui & 1, (ui >> 1) & 1, (ui >> 2) & 1
        if sck != before & 1:
            if last_sck is not None:
                assert at - last_sck >= min(half, 4) - 0.01, (at - last_sck, half)
            assert not new_cs, "SCK moved outside a frame"
            last_sck = last_edge = at
            rises += sck
            falls += not sck
        if mosi != (before >> 1) & 1:
            assert not sck, "MOSI moved with SCK high"
        if new_cs != cs_n:
            assert sck == 0
            assert last_edge is None or at - last_edge > 2, "CS_N on an SCK edge"
            if new_cs:
                assert rises == falls and rises % 8 == 0, (rises, falls)
            last_edge, last_sck, cs_n = at, None, new_cs
    return rises


def test_frames_and_timing():
    for kind, clock_hz, sck_hz in (("dbv3", 48_000_000, None), ("dbv3", 48_000_000, 6_000_000),
                                   ("dbv3", 10_000_000, None), ("tt06", 48_000_000, 6_000_000)):
        chip = Chip()
        b, m = board(chip, kind=kind)
        spi = m.demo_board.DemoBoardSpi(clock_hz=clock_hz, sck_hz=sck_hz)
        host = pe.Host(spi.transfer)
        assert host.status()["halted"] == 1
        for word in (0x1A5, 0x05A, 0x1FF, 0):
            host.write(pe.PROGRAM_ADDR, [word])
            assert host.read(pe.PROGRAM_ADDR) == [word]
        # every frame length up to a 31-byte rx read, in chunks of four
        chip.engines[0]["rx"] = list(range(0x100, 0x10F))
        assert host.pop(15) == list(range(0x100, 0x10F))
        assert host.status()["rx_level"] == 0
        words = [(i * 0x9E37) & 0xFFFF for i in range(300)]
        host.load(words)
        assert chip.engines[0]["program"] == words + [0] * 212
        assert host.read(pe.PROGRAM_ADDR) == [0]
        rises = assert_spi_timing(edges(b, clock_hz), clock_hz, spi.sck_hz)
        assert rises > 8 * 1025, rises
        # on the RP2350B the PIO reaches GPIO 33 from base 16; the RP2040 needs no base
        assert b.pios[1].base == (16 if kind == "dbv3" else 0), (kind, b.pios[1].base)
        b.uninstall()


def test_sck_margin():
    """At SCK = clock / 8 every bit reads correctly with MISO up to three clocks later than
    the fake's 20 ns of pads and mux, but not four."""
    for lag, intact in ((0, True), (3, True), (4, False)):
        b, m = board(Chip(miso_lag=lag))
        spi = m.demo_board.DemoBoardSpi(clock_hz=48_000_000, sck_hz=6_000_000)
        host = pe.Host(spi.transfer)
        got = []
        for word in (0x1A5, 0x05A, 0x1FF):
            host.write(pe.PROGRAM_ADDR, [word])
            got += host.read(pe.PROGRAM_ADDR)
        assert (got == [0x1A5, 0x05A, 0x1FF]) == intact, (lag, got)
        b.uninstall()


def test_setup():
    """Setup order: mode before enable, then stop enable's clock and the button's monitor,
    start the PWM at the requested clock and reset the project under it. uio is left to
    the chip."""
    b, m = board()
    spi = m.demo_board.DemoBoardSpi(clock_hz=48_000_000)
    events = [(what, value) for _, what, value in b.log]
    assert events == [
        ("mode", 1), ("enable", "tt_um_marcosash_protocol_emulator"), ("clock", 50_000_000),
        ("clock", 0), ("clock", 48_000_000), ("reset", True), ("reset", False),
    ], events
    held = [t for t, what, _ in b.log if what == "reset"]
    assert (held[1] - held[0]) * 48_000_000 > 10_000
    assert m.tt.manual_project_clock.monitoring is False
    assert m.tt.uio_oe_pico.value == 0
    assert b.sys_hz == 96_000_000 and spi.sck_hz == 3_000_000
    assert spi.selected()
    b.uninstall()
    # ui[6] and ui[7] are left to the input Pmod and the RP drives the rest
    b, m = board()
    m.demo_board.DemoBoardSpi(ui_inputs=0b1100_0000)
    assert [g in b.outputs for g in b.ui] == [True] * 6 + [False] * 2, b.outputs
    b.uninstall()


def test_refusals():
    b, m = board()
    for kwargs, message in (({"sck_hz": 6_000_001}, "over 1/8"),
                            ({"ui_inputs": 0b100}, "host port"),
                            ({"project": "tt_um_missing"}, "not on this chip")):
        try:
            m.demo_board.DemoBoardSpi(**kwargs)
            raise AssertionError(kwargs)
        except (ValueError, RuntimeError) as e:
            assert message in str(e), e
    b.uninstall()
    # a danger level above safe, which ProjectMux.enable refuses without force
    b, m = board(risky=("tt_um_marcosash_protocol_emulator",))
    try:
        m.demo_board.DemoBoardSpi()
        raise AssertionError("enabled")
    except RuntimeError as e:
        assert "would not enable" in str(e), e
    b.uninstall()
    b, m = board(switches=0b010)
    said = []
    assert not m.demo_board_check.run(window_ms=2, say=said.append)
    assert said == ["FAIL setup: ui[1] reads high: turn its DIP switch off", "FAIL"], said
    b.uninstall()


def test_check():
    with open(HEX) as f:
        words = pe.hex_words(f.read())
    b, m = board(Chip(uart=words))
    assert m.demo_board_check.UART_TX == words
    said = []
    assert m.demo_board_check.run(window_ms=2, say=said.append), said
    assert said == [
        "pass status 0: 0x0001, wants 0x0001",
        "pass status 1: 0x0001, wants 0x0001",
        "pass readback: program address and select read 0x1a5 0x05a 0x001 0x000",
        "pass clock: %s" % said[3].split(": ", 1)[1],
        "pass load: program address 0x000 after 512 words",
        "pass uart: 0x55 0xa3 0x00 0xff at 417 cycles a bit, faults 0x00",
        "PASS",
    ], said
    b.uninstall()
    # run in one session after a host, and twice: each instance loads its programs afresh
    b, m = board(Chip(uart=words))
    host = m.demo_board.host()
    assert host.status()["halted"] == 1
    for _ in range(2):
        said = []
        assert m.demo_board_check.run(window_ms=2, say=said.append), said
    b.uninstall()
    # a chip that never starts the uart, and one running at half the clock
    for chip, clock_hz, failed in ((Chip(), 48_000_000, "FAIL uart"),
                                   (Chip(uart=words), 24_000_000, "FAIL clock")):
        b, m = board(chip)
        m.tt.clock_project_PWM = lambda hz, set_clock=b.set_clock: set_clock(clock_hz)
        said = []
        assert not m.demo_board_check.run(window_ms=2, say=said.append)
        assert any(line.startswith(failed) for line in said), said
        b.uninstall()


def test_reselect():
    """Selecting another design powers ours down. ensure notices from the SDK's enables and
    restores both engines' configs and programs and the data, with engine 1 selected."""
    chip = Chip()
    b, m = board(chip)
    host = m.demo_board.host(sck_hz=6_000_000)
    assert not host.ensure()
    programs = [[(i * 0x9E37 + e) & 0xFFFF for i in range(40)] for e in range(2)]
    for e in (0, 1):
        host.select(e)
        host.configure(dict(pe.DEFAULT_CONFIG, out_base=5 + e))
        host.load([0xFFFF] * 8)
        host.load(programs[e])
        host.load([0x1234], address=100)
    host.load_data([0xBEEF, 0xCAFE], address=7)
    expect = [list(chip.programs[e]) for e in (0, 1)]
    configs = [dict(chip.engines[e]["config"]) for e in (0, 1)]
    assert expect[1][:41] == programs[1] + [0] and expect[1][100] == 0x1234
    assert configs[1][pe.CONFIG + pe.CONFIG_FIELDS.index("out_base")] == 6
    m.tt.shuttle.get("tt_um_other").enable()
    assert not host.spi.selected() and chip.programs[0] != expect[0]
    assert host.ensure()
    assert [chip.programs[e] for e in (0, 1)] == expect
    assert [chip.engines[e]["config"] for e in (0, 1)] == configs
    assert chip.data[7:9] == [0xBEEF, 0xCAFE] and chip.select == 1
    assert host.read(pe.SELECT) == [1] and not host.ensure()
    # enabling ours again through the SDK powers it down as well
    m.tt.shuttle.get(m.demo_board.PROJECT).enable()
    assert not host.spi.selected() and host.ensure()
    assert [chip.programs[e] for e in (0, 1)] == expect
    b.uninstall()


def test_reload_keeps_the_check():
    """A start after reload runs: the line table is back and the certificates checked."""
    chip = Chip()
    b, m = board(chip)
    host = m.demo_board.host(sck_hz=6_000_000)
    for e in (0, 1):
        host.select(e)
        host.configure(pe.DEFAULT_CONFIG)
        host.load([0xFFFF] * 8)
        host.load_line_table([e + 1, e + 2])
        host.certify([0xABCD], base=20 + e)
    m.tt.shuttle.get("tt_um_other").enable()
    assert host.ensure() and host.read(pe.SELECT) == [1]
    assert [e["lines"] for e in chip.engines] == [[1, 2], [2, 3]]
    for e in (0, 1):
        host.select(e)
        host.start()
        assert not host.status()["halted"], e
    b.uninstall()


def test_reload_replays_each_check_on_its_own_data():
    """Engines may reuse one certificate space. A check counts for the data it read, and a
    refused one leaves nothing to restore."""
    chip = Chip()
    b, m = board(chip)
    host = m.demo_board.host(sck_hz=6_000_000)
    write, read, checked = chip.write, chip.read, []

    def checking(reg, w):
        write(reg, w)
        if reg == pe.CHECK_BASE:
            chip.base = w
        elif reg == pe.CONTROL and w & 0x10:
            found = chip.data[chip.base]
            checked.append((chip.select, found))
            chip.engines[chip.select]["certified"] = int(found == 0xC0 + chip.select)

    chip.write = checking
    chip.read = lambda reg: 30 if reg == pe.REJECT_REASON else read(reg)
    for e in (1, 0):
        host.select(e)
        host.configure(pe.DEFAULT_CONFIG)
        host.load([0xFFFF] * 8)
        host.certify([0xC0 + e])
    host.load_data([0xBEEF])
    del checked[:]
    m.tt.shuttle.get("tt_um_other").enable()
    assert host.ensure()
    assert checked == [(1, 0xC1), (0, 0xC0)], checked
    assert chip.data[0] == 0xBEEF and chip.select == 0
    # a running core drops the check, so the certificate it runs on still holds
    host.start()
    try:
        host.check()
        raise AssertionError("checked while running")
    except OSError:
        host.stop()
    m.tt.shuttle.get("tt_um_other").enable()
    del checked[:]
    assert host.ensure() and checked == [(1, 0xC1), (0, 0xC0)], checked
    try:
        host.certify([0xBAD], base=20)
        raise AssertionError("accepted")
    except pe.Refused:
        pass
    m.tt.shuttle.get("tt_um_other").enable()
    del checked[:]
    assert host.ensure() and checked == [(1, 0xC1)], checked
    # nor does one the host gave up on
    host.select(1)
    chip.read = lambda reg: 1 if reg == pe.CHECK_STATUS else read(reg)
    try:
        host.check(polls=1)
        raise AssertionError("a busy check passed")
    except OSError:
        pass
    m.tt.shuttle.get("tt_um_other").enable()
    del checked[:]
    assert host.ensure() and checked == [], checked
    b.uninstall()


def test_plinkoo_wants_both_acks():
    class Host:
        def __init__(self, transfer):
            pass

        def start(self):
            pass

        def push(self, words):
            pass

        def status(self):
            return {"rx_level": level}

        def pop(self, count):
            return [1] * min(count, level) + [0] * (count - level)

    kept = pe.Host, bench.load, bench.faults
    pe.Host, bench.load, bench.faults = Host, lambda host, firmware: None, lambda host: 0
    # the demo's firmware is refused at the margin, so bench_firmware has none to give it
    bench_firmware.PLINKOO = None
    try:
        for level, passes in ((0, False), (1, False), (2, True)):
            assert demo_plinkoo.run(None, lambda ms: None, lambda line: None) == passes
    finally:
        pe.Host, bench.load, bench.faults = kept
        del bench_firmware.PLINKOO


class EthernetHost(pe.Host):
    """The chip's side of demo_ethernet.py: the receiver takes each frame back with `tail`
    after its FCS, and engine 1 hands over its words, with `fault` in its status."""

    def __init__(self, transfer=None, tail=(), fault=0):
        self.tail, self.fault = list(tail), fault
        self.engine, self.frame, self.rx, self.reads = 0, [], [], 0

    def write(self, reg, words):
        if reg == pe.SELECT:
            self.engine = words[0]
        elif reg == pe.DATA:
            body = [b for w in words for b in (w & 0xFF, w >> 8)][len(ethernet.PREAMBLE):]
            self.frame = ethernet.wire(body)[len(ethernet.PREAMBLE):] + self.tail
            self.rx = ethernet.words(self.frame)

    def read(self, reg, count=1):
        self.reads += 1
        assert self.reads < 100_000, "the host never gives up"
        if reg == pe.FRAME_STATUS:
            return [len(self.frame) // 2 | 1 << 10 | 1 << 11]
        if reg == pe.RX:
            taken, self.rx = self.rx[:count], self.rx[count:]
            return taken
        return [min(len(self.rx), 8) << 10 | self.fault if self.engine else 0]

    def certify(self, *args, **kwargs):
        pass


def test_ethernet_passes_only_the_frame_sent():
    """demo_ethernet.py and demo_pi_ethernet.py."""
    chip = {}
    sys.modules["demo_board"] = types.SimpleNamespace(
        DemoBoardSpi=lambda clock_hz: types.SimpleNamespace(transfer=None),
        Host=lambda transfer: EthernetHost(**chip))
    import demo_ethernet
    import demo_pi_ethernet

    def passes(count=2, **kwargs):
        chip.clear()
        chip.update(kwargs)
        with contextlib.redirect_stdout(io.StringIO()):
            tt = demo_ethernet.run(count)
        pi = demo_pi_ethernet.run(None, lambda ms: None, count, lambda line: None)
        assert tt == pi, (tt, pi)
        return tt

    kept = ethernet.load_receiver, demo_ethernet.time, pe.Host, bench.load
    pe.Host, bench.load = (lambda transfer: EthernetHost(**chip)), lambda host, firmware: None
    ethernet.load_receiver = lambda host, engine: None
    demo_ethernet.time = types.SimpleNamespace(sleep=lambda s: None)
    try:
        assert passes()
        assert not passes(fault=1 << 5), "engine 1 faulted"
        assert not passes(tail=[1, 2, 3, 4]), "a longer frame"
        assert not passes(count=0), "no frame"
    finally:
        ethernet.load_receiver, demo_ethernet.time, pe.Host, bench.load = kept
        del sys.modules["demo_board"], sys.modules["demo_ethernet"]


def test_standin():
    """The run from demo/etr_standin.sh on Pico A, using python/etr_standin.py as the SDK."""
    b = ttboard_fake.Board(Chip(), kind="pico_a")
    b.install(sdk="etr_standin")
    said = []
    assert sys.modules["etr_standin"].main(say=said.append), said
    assert sum(line.startswith("pass load") for line in said) == 3, said
    assert "pass reselect: stale True, reloaded True" in said and said[-1] == "PASS", said
    b.uninstall()


test_frames_and_timing()
test_sck_margin()
test_setup()
test_refusals()
test_check()
test_reselect()
test_reload_keeps_the_check()
test_reload_replays_each_check_on_its_own_data()
test_plinkoo_wants_both_acks()
test_ethernet_passes_only_the_frame_sent()
test_standin()
