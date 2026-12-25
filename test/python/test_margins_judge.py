# SPDX-License-Identifier: Apache-2.0
# Checks that demo/margins.py judges a DS18B20 sweep from the replies alone. With no part on
# the wire every read is 0xff, before the sweep and during it, and no point may pass.
import contextlib
import io
import json
import os
import sys
import tempfile
import types
from pathlib import Path

sys.path[:0] = sys.argv[1:3]
import bench  # noqa: E402
import margins  # noqa: E402

POINT = {"config": {"in_base": 3}, "words": [1, 2], "load": 1, "model_words": [],
         "certificate": [7, 8], "loaded": 96, "floor": False, "single_edge": True}
ABSENT = [0xFF] * 8
# the ROM a DS18B20 sends: family 0x28, a serial, then the CRC of those seven bytes
ROM = [0x28, 0x61, 0x64, 0x12, 0x3C, 0x7C, 0x2F]
ROM.append(margins.crc8(ROM))


def judged(present, rom):
    """Two repeats of the read sample point: a reset, READ ROM and its eight bytes each."""
    reply = [0 if present else 1, 0x33] + rom
    out = {"before": [present, rom, [0xFF] * 9], "after": [present, rom, [0xFF] * 9],
           "replies": [reply, reply], "stopped": None}
    ok, _ = margins.judge({"part": "DS18B20", "parameter": "read sample"}, out, 2)
    return ok


def test_no_part_passes_no_point():
    assert judged(True, ROM) == [True, True]
    assert judged(False, ABSENT) == [False, False]


def test_a_point_that_never_starts_has_no_log():
    """The Pico refuses the point's script but answers the rest, the last point's log still
    on it."""
    log = [json.dumps({"replies": []})]

    def mpremote(pico, *args, timeout=60):
        if args[1] == margins.CLEAR:
            log.clear()
        said = log[0] if log and "margins.log" in args[1] else ""
        return types.SimpleNamespace(returncode=0 if said or args[1] == margins.CLEAR else 1,
                                     stdout=said, stderr="")

    def run(command, **kwargs):
        return types.SimpleNamespace(returncode=1, stdout="", stderr="no raw repl")

    stubbed = margins.mpremote, margins.subprocess, margins.time, margins.reset_chip
    margins.mpremote, margins.subprocess = mpremote, types.SimpleNamespace(run=run)
    margins.time = types.SimpleNamespace(monotonic=lambda: 0.0, sleep=lambda s: None)
    margins.reset_chip = lambda: None
    try:
        with tempfile.TemporaryDirectory() as where:
            sweep = {"part": "24LC256", "parameter": "tBUF"}
            args = types.SimpleNamespace(pico="fake", repeats=2)
            out = margins.run_point(args, sweep, POINT, Path(where))
    finally:
        margins.mpremote, margins.subprocess, margins.time, margins.reset_chip = stubbed
    assert out == {"error": "no log"}, out


def test_a_point_with_no_log_is_not_kept():
    """No result is saved, so the next run measures the point, and this run fails."""
    stubbed = margins.run_point, margins.reset_chip, margins.subprocess
    margins.run_point = lambda *args: {"error": "no log"}
    margins.reset_chip = lambda: None
    margins.subprocess = types.SimpleNamespace(run=lambda *args, **kwargs: None)
    try:
        with tempfile.TemporaryDirectory() as where:
            point = dict(POINT, cycles=17, ns=354, label="", in_spec=True)
            sweep = {"part": "SK6812", "parameter": "T0H", "points": [point]}
            (Path(where) / "margins").write_text(json.dumps({"sweeps": [sweep]}))
            args = types.SimpleNamespace(margins=Path(where) / "margins", out=where, part=None,
                                         parameter=None, repeats=2, cycles=None, again=False,
                                         pico="fake")
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    margins.run(args)
            except SystemExit as stop:
                assert "1 point" in stop.code, stop.code
            else:
                raise AssertionError("the run passed")
            assert not list(Path(where).rglob("result.json"))
            margins.point_dir(where, sweep, point).mkdir(parents=True)
            with contextlib.redirect_stdout(io.StringIO()):
                margins.table(args)
            assert "not measured, no log, at 354 ns" in (Path(where) / "TABLE.txt").read_text()
    finally:
        margins.run_point, margins.reset_chip, margins.subprocess = stubbed


def test_a_point_carries_its_certificate():
    """The Pico's bench.load certifies what the point's script hands it."""
    ran, certified = [], []

    class Host:
        def __getattr__(self, name):
            return lambda *args: [0]

        def certify(self, certificate, **premises):
            certified.append((certificate, premises))

    sys.modules["demo_margins"] = types.SimpleNamespace(main=lambda *args: ran.append(args))
    try:
        exec(margins.code({"part": "SK6812", "parameter": "T0H"}, POINT, 2), {})
    finally:
        del sys.modules["demo_margins"]
    bench.load(Host(), ran[0][1])
    assert certified == [([7, 8], {"loaded": 96, "floor": False, "single_edge": True})]


def test_clear_fails_if_the_log_stays():
    """The Pico's exec fails on an error, and no log to remove is not one."""
    kept, remove = os.getcwd(), os.remove
    with tempfile.TemporaryDirectory() as where:
        os.chdir(where)
        try:
            exec(margins.CLEAR, {})
            Path("margins.log").write_text("{}")
            exec(margins.CLEAR, {})
            assert not Path("margins.log").exists()
            Path("margins.log").write_text("{}")

            def read_only(path):
                raise OSError(30, "read-only filesystem")

            os.remove = read_only
            try:
                exec(margins.CLEAR, {})
            except OSError:
                pass
            else:
                raise AssertionError("the last point's log stays and nothing says so")
        finally:
            os.remove = remove
            os.chdir(kept)


test_no_part_passes_no_point()
test_a_point_that_never_starts_has_no_log()
test_clear_fails_if_the_log_stays()
test_a_point_with_no_log_is_not_kept()
test_a_point_carries_its_certificate()
