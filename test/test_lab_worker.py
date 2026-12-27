# SPDX-License-Identifier: Apache-2.0
"""Runs demo/lab.py against stand-ins for the checker (test/lab's examples), openFPGALoader,
mpremote and sigrok-cli, so neither a board nor OCaml is needed. Checks what reaches the
bench and what doesn't, the fallbacks to the model, the limits and the seal."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "demo"))
import lab  # noqa: E402

EXAMPLES = ROOT / "test/lab"
# the checker stand-in: returns an example's files for a job whose diagram matches it, or a
# firmware job that is the example
GENERATE = """#!%s
import json, os, shutil, sys
from pathlib import Path
_, _, job, _, out = sys.argv
text = Path(job).read_text()
try:
    sent = json.loads(text)
except ValueError:
    sent = {}
for example in sorted(Path(%r).glob("*.job.json")):
    known = json.loads(example.read_text())
    if (set(sent) <= {"lab", "diagram", "frames", "decode"} and "diagram" in known and
            known["diagram"] == sent.get("diagram")) or ("firmware" in known and known == sent):
        shutil.copytree(example.with_name(example.name[:-len(".job.json")]), out, dirs_exist_ok=True)
        Path(out, "job.json").write_text(text)
        verdict = json.loads(Path(out, "check.json").read_text())["verdict"]
        sys.exit({"certified": 0, "refused": 1}[verdict])
os.makedirs(out, exist_ok=True)
Path(out, "check.json").write_text(json.dumps({"verdict": "malformed", "why": "no example"}))
sys.exit(2)
""" % (sys.executable, str(EXAMPLES))
STANDINS = {
    "openFPGALoader": 'echo "$*" >> "$TMP/loads"\n',
    "mpremote": """echo "$*" >> "$TMP/mpremote"
shift 2
case $1 in
exec) [ -z "$PICO_DOWN" ] ;;
cat) printf 'ran 2 ms, faults 0x0, the model'"'"'s 0x0\\nPASS\\n' ;;
esac
""",
    "sigrok-cli": """while [ $# -gt 0 ]; do
    case $1 in
    --scan) [ -n "$NO_ANALYSER" ] || echo "fx2lafw:conn=3.4 - Saleae Logic"; exit 0 ;;
    -o) case $ANALYSER in B) cp "$RAW_B" "$2" ;; *) cp "$RAW" "$2" ;; esac; exit 0 ;;
    -i) echo "$SIGROKDECODE_DIR $(basename "$2") $3 $4 $5 $6" >> "$TMP/decodes"
        echo "uart-1: A3"; echo "uart-1: 5C"
        [ -z "$DECODE_BIG" ] || yes "uart-1: 00" | head -n 5000
        exit 0 ;;
    esac
    shift
done
""",
}


def raw(example="uart_tx", analyser="A", stretch=0, late=0):
    """An analyser's samples at 24 MS/s of the example's lanes it probes: idle, two glitches
    on the first, then the model's changes, with the fifth interval stretch samples longer
    and the second lane late samples behind."""
    simulated = json.loads((EXAMPLES / example / "simulated.json").read_text())
    probes = json.loads((EXAMPLES / example / "check.json").read_text())["bench"]["probes"]
    lanes = {lane["pin"]: lane["edges"] for lane in simulated["lanes"]}
    lead, length = 5000, 5000 + simulated["cycles"] // 2 + 4000
    samples = bytearray(length)
    for n, probe in enumerate(p for p in probes if p["analyser"] == analyser):
        bit = 1 << int(probe["channel"][1:])
        edges = lanes[probe["pin"]]
        changes = ([(1000, 1), (1003, 0)] if n == 0 else []) + [
            (lead + c // 2 + (stretch if i >= 5 else 0) + (late if n == 1 else 0), level)
            for i, (c, level) in enumerate(edges[1:])] + [(length, 0)]
        level, at = edges[0][1], 0
        for t, new in changes:
            if level:
                for i in range(at, t):
                    samples[i] |= bit
            level, at = new, t
    return bytes(samples)


def job(name, frames=None):
    j = json.loads((EXAMPLES / (name + ".job.json")).read_text())
    if frames is not None:
        j["frames"] = frames
    return json.dumps(j)


class Worker(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        bin = self.tmp / "bin"
        bin.mkdir()
        for name, body in STANDINS.items():
            (bin / name).write_text("#!/bin/sh\n" + body)
            (bin / name).chmod(0o755)
        self.generate = bin / "generate.exe"
        self.generate.write_text(GENERATE)
        self.generate.chmod(0o755)
        (self.tmp / "raw.bin").write_bytes(raw())
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("ANALYSER")}
        # DEVICE keeps capture.sh off /sys
        self.env.update(PATH="%s:%s" % (bin, os.environ["PATH"]), PICO="id:a",
                        TMP=str(self.tmp), RAW=str(self.tmp / "raw.bin"),
                        RAW_B=str(self.tmp / "raw_b.bin"), TRIES="1", DEVICE="fx2lafw")
        self.queue = lab.Spool(self.tmp / "queue")
        self.results = self.tmp / "results"

    def work(self, *args, backend="bench", **env):
        run = subprocess.run(
            [sys.executable, str(ROOT / "demo/lab.py"), "work", "--queue", str(self.tmp / "queue"),
             "--backend", backend, "--once", "--results", str(self.results),
             "--evidence", str(self.tmp / "evidence"), "--generate", str(self.generate),
             *(["--from-flash"] if backend == "bench" else []), *args],
            env=self.env | env, capture_output=True, text=True, timeout=120)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        return run

    def results_of(self):
        return [json.loads(p.read_text()) for p in sorted(self.results.glob("*/result.json"),
                                                          key=lambda p: p.stat().st_mtime)]

    def lines(self, name):
        path = self.tmp / name
        return path.read_text().splitlines() if path.exists() else []

    def test_a_bench_run_matches_the_model_and_is_sealed(self):
        self.queue.submit(job("uart_tx"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual((r["verdict"], r["run"]), ("certified", "bench"))
        self.assertEqual(r["match"]["verdict"], "matches the model", r["match"])
        self.assertEqual(r["decode"], "uart-1: A3\nuart-1: 5C\n")
        self.assertIn("PASS", r["pico_log"])
        self.assertEqual(r["bitstream_sha256"], "flash")
        # reset before and after, and only lab.json and the scripts are copied over
        self.assertEqual(self.lines("loads"), ["-b icepi-zero -r"] * 2)
        copies = [line for line in self.lines("mpremote") if " cp " in line]
        self.assertEqual(copies[1].split()[-2:], [str(self.results / r["id"] / "firmware.json"),
                                                  ":lab.json"])
        folder = self.results / r["id"]
        subprocess.run(["sha256sum", "--quiet", "-c", "SHA256SUMS"], cwd=folder, check=True)
        self.assertNotIn("run.txt", r["public"])
        self.assertTrue(list((self.tmp / "evidence").glob("*/lab/" + r["id"] + "/lab_a.sr")))
        self.assertEqual(list((self.tmp / "queue/inbox").iterdir()), [])
        self.assertEqual(r["captures"]["lab_a.sr"], r["files"]["lab_a.sr"])

    def test_lanes_on_both_analysers_take_a_pass_each(self):
        (self.tmp / "raw.bin").write_bytes(raw("four_lanes", "A"))
        (self.tmp / "raw_b.bin").write_bytes(raw("four_lanes", "B"))
        self.queue.submit(job("four_lanes"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["run"], "bench", r.get("why"))
        self.assertEqual(r["match"]["verdict"], "matches the model", r["match"])
        self.assertEqual([(c["pin"], c["analyser"], c["channel"]) for c in r["captured"]],
                         [("OUT0", "A", "D4"), ("OUT2", "A", "D6"), ("OUT3", "B", "D4")])
        self.assertEqual(sorted(r["captures"]), ["lab_a.sr", "lab_b.sr"])
        # a reset before each pass and one after
        self.assertEqual(len(self.lines("loads")), 3)
        self.assertEqual(self.lines("decodes"), ["%s lab_a.sr -P spi:clk=D6:mosi=D4 -A spi=mosi-data"
                                                 % (ROOT / "demo/decoders")])

    def test_a_long_decode_is_cut_in_the_result(self):
        self.queue.submit(job("uart_tx"), "judge")
        self.work(DECODE_BIG="1")
        (r,) = self.results_of()
        self.assertLess(len(r["decode"]), lab.DECODE_LIMIT + 100)
        self.assertTrue(r["decode"].endswith("decode.txt has all]\n"))
        self.assertEqual(len((self.results / r["id"] / "decode.txt").read_text().splitlines()), 5002)

    def test_decode_args_that_are_not_an_allowed_decoders_never_run(self):
        good = ["-P", "uart:rx=D4:baudrate=115200", "-A", "uart=rx-data"]
        self.assertTrue(lab.decode_args(good))
        self.assertTrue(lab.decode_args(["-P", "spi:clk=D6:mosi=D4"]))
        for bad in (["-P", "uart:rx=D4;rm -rf ~"], ["-P", "uart:rx=$(id)"],
                    ["-P", "../../tmp/x:rx=D4"], ["-P", "os:rx=D4"],
                    ["-P", "uart:rx=D4", "-A", "spi=mosi-data"], ["-P", "uart", "-o", "/tmp/x"],
                    ["-P", "uart:rx=D4 -o /tmp/x"], ["-P", "uart", "-A", "uart=rx-data", "-O", "x"],
                    ["-i", "/etc/passwd"], "uart", [], ["-P", "uart:rx=D4\n-o"]):
            self.assertFalse(lab.decode_args(bad), bad)

    def test_a_pass_that_strays_on_b_differs(self):
        (self.tmp / "raw.bin").write_bytes(raw("four_lanes", "A"))
        (self.tmp / "raw_b.bin").write_bytes(raw("four_lanes", "B", stretch=4))
        self.queue.submit(job("four_lanes"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["match"]["verdict"], "differs")
        self.assertTrue(r["match"]["why"].startswith("OUT3: "), r["match"])

    def test_a_lane_late_against_another_on_its_analyser_differs(self):
        (self.tmp / "raw.bin").write_bytes(raw("four_lanes", "A", late=6))
        (self.tmp / "raw_b.bin").write_bytes(raw("four_lanes", "B"))
        self.queue.submit(job("four_lanes"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["match"]["verdict"], "differs")
        self.assertEqual(r["match"]["why"], "OUT2: 250.0 ns late against OUT0")

    def test_a_refusal_never_reaches_the_bench(self):
        self.queue.submit(job("ws2812_slow"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual((r["verdict"], r["run"]), ("refused", None))
        self.assertIn("T1H", r["check"]["certificate"])
        self.assertEqual((self.lines("loads"), self.lines("mpremote")), ([], []))

    def test_firmware_as_words_is_not_a_job(self):
        self.queue.submit('{"lab": 1, "firmware": [1, 2, 3]}', "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["verdict"], "malformed")
        self.assertEqual((self.lines("loads"), self.lines("mpremote")), ([], []))

    def test_firmware_with_its_certificate_runs_on_its_pins(self):
        (self.tmp / "raw_b.bin").write_bytes(raw("blink_out3", "B"))
        self.queue.submit((EXAMPLES / "blink_out3.job.json").read_text(), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual((r["verdict"], r["run"]), ("certified", "bench"), r.get("why"))
        self.assertEqual(r["match"]["verdict"], "matches the model", r["match"])
        self.assertEqual(list(r["captures"]), ["lab_b.sr"])
        copies = [line for line in self.lines("mpremote") if " cp " in line]
        self.assertTrue(copies[1].endswith("firmware.json :lab.json"))
        firmware = json.loads((self.results / r["id"] / "firmware.json").read_text())
        self.assertEqual(firmware["certificate"][:5], [1, 0, 128, 0, 0])

    def test_a_certificate_that_does_not_match_never_reaches_the_bench(self):
        self.queue.submit((EXAMPLES / "blink_tampered.job.json").read_text(), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual((r["verdict"], r["run"]), ("refused", None))
        self.assertIn("load check refuses", r["check"]["certificate"])
        self.assertNotIn("firmware.json", r["files"])
        self.assertEqual((self.lines("loads"), self.lines("mpremote")), ([], []))

    def test_an_oversized_job_never_reaches_the_checker(self):
        self.queue.submit('{"lab": 1, "firmware": "%s"}' % ("x" * lab.MAX_JOB), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual((r["verdict"], r["why"]), ("malformed", "a job is at most 16384 bytes"))
        self.assertFalse((self.results / r["id"] / "check.txt").exists())

    def test_hostile_text_stays_data(self):
        """Shell and path text in a job only ever reaches the checker as a file's contents,
        and nothing is written outside the results folder."""
        marker = self.tmp / "pwned"
        for text in ('{"lab": 1, "diagram": "$(touch %s)", "frames": "1"}' % marker,
                     '{"lab": 1, "firmware": "`touch %s`", "certificate": []}' % marker,
                     '{"lab": 1, "diagram": "x", "frames": "1", "decode": "uart:rx=../../x"}',
                     "; touch %s" % marker):
            self.queue.submit(text, "judge")
        before = set(self.tmp.rglob("*"))
        self.work()
        self.assertFalse(marker.exists())
        added = set(self.tmp.rglob("*")) - before
        self.assertTrue(all(p.is_relative_to(self.results)
                            or p.is_relative_to(self.tmp / "queue/done") for p in added),
                        sorted(map(str, added)))
        self.assertEqual({r["verdict"] for r in self.results_of()}, {"malformed"})

    def test_what_the_bench_declines_gets_the_model(self):
        self.queue.submit(job("uart_rx"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["run"], "model")
        self.assertTrue(r["label"].startswith("simulated"))
        self.assertTrue(r["why"].startswith("the bench declines it"), r["why"])
        self.assertIn("simulated", r)
        self.assertEqual(self.lines("loads"), [])

    def test_a_bench_that_is_down_gives_the_model(self):
        self.queue.submit(job("uart_tx"), "judge")
        self.work(PICO_DOWN="1")
        (r,) = self.results_of()
        self.assertEqual((r["run"], r["why"]), ("model", "the bench is down: Pico A does not answer"))
        self.assertEqual(self.lines("loads"), [])

    def test_a_capture_that_strays_differs(self):
        (self.tmp / "raw.bin").write_bytes(raw(stretch=4))
        self.queue.submit(job("uart_tx"), "judge")
        self.work()
        (r,) = self.results_of()
        self.assertEqual(r["run"], "bench")
        self.assertEqual(r["match"]["verdict"], "differs")
        self.assertIn("change 5", r["match"]["why"])

    def test_limits_and_duplicates(self):
        for frames in ("11000101", "00111010", "11000101"):
            self.queue.submit(job("uart_tx", frames), "same")
        self.work("--limits", "bench_hour=1")
        first, second = self.results_of()
        self.assertEqual(first["run"], "bench")
        self.assertEqual((second["run"], second["why"]),
                         ("model", "rate limited: 1 bench runs from same this hour"))
        self.assertEqual(len(self.lines("loads")), 2)
        self.assertIn("duplicate", (self.results / "admitted.tsv").read_text())
        for frames in ("10000000", "01000000"):
            self.queue.submit(job("uart_tx", frames), "same")
        self.work("--limits", "jobs_hour=4")
        self.assertEqual([r["verdict"] for r in self.results_of()][-1], "rate limited")

    def test_issues(self):
        issues = self.tmp / "issues.json"
        issues.write_text(json.dumps([
            {"number": 7, "author": {"login": "judge"}, "createdAt": "2026-10-18T10:00:00Z",
             "body": "please\n```json\n%s\n```\n" % job("uart_rx")},
            {"number": 8, "author": {"login": "bad name!"}, "createdAt": "2026-10-18T10:01:00Z",
             "body": "no job here"}]))
        args = ["--issues", str(issues), "--backend", "model", "--once", "--results",
                str(self.results), "--generate", str(self.generate)]
        for _ in range(2):
            subprocess.run([sys.executable, str(ROOT / "demo/lab.py"), "work", *args],
                           env=self.env, check=True, capture_output=True, timeout=60)
        rows = (self.results / "admitted.tsv").read_text().splitlines()
        self.assertEqual([r.split("\t")[1] for r in rows], ["judge", "unnamed"])
        self.assertEqual({r["verdict"] for r in self.results_of()}, {"certified", "malformed"})


REAL_GENERATE = ROOT / "_build/default/bin/generate.exe"


@unittest.skipUnless(REAL_GENERATE.exists(), "needs dune build --root . bin/generate.exe")
class Hostile(unittest.TestCase):
    """Hostile jobs through the real checker and the model backend: each is refused or
    malformed, or runs on the model alone, and nothing lands outside the results folder."""

    def test_hostile_jobs(self):
        tmp = Path(tempfile.mkdtemp())
        marker = tmp / "pwned"
        blink = json.loads((EXAMPLES / "blink_out3.job.json").read_text())
        flash = dict(blink, config={"set_base": 9})
        io = dict(blink, config={"set_base": 12})
        jobs = {
            "shell in a diagram": {"lab": 1, "diagram": "$(touch %s)" % marker, "frames": "1"},
            "shell in a firmware": dict(blink, firmware="`touch %s`; $(id)" % marker),
            "a path for a decode": dict(blink, decode="../../../%s:rx=OUT3" % marker),
            "shell in a decode option": dict(blink, decode="uart:baudrate=9600;touch %s" % marker),
            "a decode option naming a file": dict(blink, decode="uart:file=%s" % marker),
            "the flash's DI": flash,
            "IO0's direction": io,
            "a certificate that does not match": json.loads(
                (EXAMPLES / "blink_tampered.job.json").read_text()),
            "too long": dict(blink, firmware="; " + "x" * 9000),
        }
        queue = lab.Spool(tmp / "queue")
        for who, job in enumerate(jobs.values()):
            queue.submit(json.dumps(job), "judge%d" % who)
        before = set(tmp.rglob("*"))
        subprocess.run([sys.executable, str(ROOT / "demo/lab.py"), "work", "--queue",
                        str(tmp / "queue"), "--backend", "model", "--once", "--results",
                        str(tmp / "results"), "--generate", str(REAL_GENERATE)],
                       check=True, capture_output=True, timeout=300, cwd=tmp)
        self.assertFalse(marker.exists())
        added = set(tmp.rglob("*")) - before
        self.assertTrue(all(p.is_relative_to(tmp / "results") or p.is_relative_to(tmp / "queue/done")
                            for p in added), sorted(map(str, added)))
        results = [json.loads(p.read_text()) for p in (tmp / "results").glob("*/result.json")]
        verdicts = sorted((r["verdict"], r.get("run") or "-") for r in results)
        self.assertEqual(verdicts, [("certified", "model")] * 2 + [("malformed", "-")] * 5
                         + [("refused", "-")] * 2, verdicts)
        for r in results:
            self.assertNotIn("firmware.json", r["files"])


class Compare(unittest.TestCase):
    def test_aligns_past_glitches(self):
        model = [(100.0, 1), (600.0, 0), (1100.0, 1)]
        capture = [(5.0, 1), (7.0, 0), (2000.0, 1), (2500.0, 0), (3000.0, 1), (3500.0, 0)]
        m = lab.compare(model, capture, 24e6, 0, 0)
        self.assertEqual((m["verdict"], m["start"], m["extra"]), ("matches the model", 2, 1))

    def test_past_the_tolerance(self):
        model = [(0.0, 1), (10_000.0, 0)]
        capture = [(0.0, 1), (10_000.0 + 2 * 1e9 / 24e6 + 3, 0)]
        self.assertEqual(lab.compare(model, capture, 24e6, 0, 0)["verdict"], "differs")

    def test_a_clock_that_runs_slow_differs(self):
        model = [(250.0 * i, i % 2) for i in range(100)]
        capture = [(t * 1.01, level) for t, level in model]
        self.assertEqual(lab.compare(model, capture, 24e6, 0, 0)["verdict"], "differs")

    # a Data/Strobe burst, one change a 250 ns bit between them
    DATA = [(500.0, 1), (1250.0, 0), (1500.0, 1)]
    STROBE = [(250.0, 1), (750.0, 0), (1000.0, 1)]

    def together(self, data, strobe):
        lanes = [("OUT0", self.DATA, data, 0, 0), ("OUT2", self.STROBE, strobe, 0, 0)]
        return lab.compare_together(lanes, 24e6)

    def test_lanes_of_a_capture_share_an_alignment(self):
        six = 6 * 1e9 / 24e6
        for data, strobe, verdict in ((0, 0, True), (six, six, True), (1e6, 1e6, True),
                                      (0, 40, True), (0, six, False), (six, 0, False)):
            m = self.together([(t + data, v) for t, v in self.DATA],
                              [(t + strobe, v) for t, v in self.STROBE])
            self.assertEqual(all(x["verdict"] == "matches the model" for x in m), verdict,
                             (data, strobe, m))
        self.assertEqual(m[1]["why"], "250.0 ns early against OUT0")

    def test_lanes_against_each_other(self):
        # each lane's model and capture, in 24 MS/s samples
        for why, lanes, verdict in (
                ("a repeat, 50 ppm fast", (([1, 120001], [1, 119995]),
                                           ([120001, 120004], [119995, 119998, 120001, 120004])),
                 True),
                ("two samples apart", (([6, 12], [13, 19]), ([6, 18], [15, 27])), True),
                ("a pulse too many before", (([6, 30], [6, 30]),
                                             ([18, 21, 24, 27], [12, 15, 18, 21, 24, 27])),
                 False),
                ("a pulse too many after", (([6, 30], [6, 30]), ([9, 12], [9, 12, 18, 21])),
                 False),
                ("a pulse too many in a long capture", (([6, 12, 30, 36, 120006, 120012],) * 2,
                                                        ([30, 36], [18, 24, 30, 36])), False),
                ("drift after a long gap", (([6, 12, 30006, 30012], [6, 12, 30006, 30014]),
                                            ([30018, 30024], [30022, 30030])), False),
                ("a glitch before the start", (([6, 30], [106, 130]), ([9, 12], [3, 5, 109, 112])),
                 True),
                ("drift from lane to lane", (([6, 12], [6, 14]), ([18, 24], [22, 30])), False)):
            def trace(samples):
                return [(t * 1e9 / 24e6, (i + 1) % 2) for i, t in enumerate(samples)]
            m = lab.compare_together([("OUT%d" % n, trace(model), trace(capture), 0, 0)
                                      for n, (model, capture) in enumerate(lanes)], 24e6)
            self.assertEqual(all(x["verdict"] == "matches the model" for x in m), verdict,
                             (why, m))

    def test_a_repeat_aligns_every_lane_on_the_same_one(self):
        # the strobe misses the first burst
        data = [(t + r, v) for r in (0, 9000, 18000) for t, v in
                self.DATA + [(2000.0, 0)]]
        strobe = [(t + r, v) for r in (9000, 18000) for t, v in
                  self.STROBE + [(2000.0, 0)]]
        m = self.together(data, strobe)
        self.assertEqual([(x["verdict"], x["start"]) for x in m],
                         [("matches the model", 4), ("matches the model", 0)])

    def test_a_still_lane_is_held_to_its_level(self):
        for first, verdict in ((0, "matches the model"), (1, "differs"), (None, "differs")):
            self.assertEqual(lab.compare([], [], 24e6, 0, first)["verdict"], verdict, first)


if __name__ == "__main__":
    unittest.main()
