# SPDX-License-Identifier: Apache-2.0
"""Runs demo/bench_run.py against stand-ins for openFPGALoader, mpremote, sigrok-cli and
dune, so no board is needed. Checks the result folder, the row with its protocol, and the
reset and retry."""

import csv
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "demo"))
import ledger  # noqa: E402
import sigrok  # noqa: E402
import traffic  # noqa: E402

# HANG_ONCE is a file the stand-in removes, making one load fail and the retry work
STANDINS = {
    "openFPGALoader": 'echo "$*" >> "$TMP/loads"\n'
                      '[ "$1 $2 $3" = "-b icepi-zero -r" ] && exit 0\n'
                      'exit "${LOAD:-0}"\n',
    "mpremote": """shift 2
case "$1 $*" in
cp*|exec*) ;;
cat*) printf '%s\\n' "${VERDICT:-PASS}" ;;
run*) ;;
esac
""",
    "sigrok-cli": """while [ $# -gt 0 ]; do
    case $1 in
    -o) if [ -n "$HANG" ]; then sleep 30; fi
        if [ -f "$TMP/hang_once" ]; then rm "$TMP/hang_once"; sleep 30; fi
        cp "$CAPTURE" "$2"; exit 0 ;;
    -i) cat "$DECODE"; exit 0 ;;
    esac
    shift
done
""",
    "dune": 'cat > /dev/null\necho "${LIMITS_SAID:-t_HD;STA ok}"\nexit "${LIMITS_EXIT:-0}"\n',
}


class BenchRun(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        bin = self.tmp / "bin"
        bin.mkdir()
        for name, body in STANDINS.items():
            (bin / name).write_text("#!/bin/sh\n" + body)
            (bin / name).chmod(0o755)
        self.bit = self.tmp / "chip.bit"
        self.bit.write_bytes(b"bitstream")
        sigrok.write(self.tmp / "capture.sr", 12_000_000, bytes([0, 0xFF, 0]))
        p = traffic.demo_neopixel.PIXELS
        decode = self.tmp / "neopixel.decode"
        decode.write_text("".join(d + "\n" for d in traffic.stick([p, p[1:] + p[:1]])))
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("ANALYSER")}
        self.env.update(PATH="%s:%s" % (bin, os.environ["PATH"]), PICO="id:a", TMP=str(self.tmp),
                        CAPTURE=str(self.tmp / "capture.sr"), DECODE=str(decode), TRIES="1",
                        # not the carrier's analyser ports, which only the bench has
                        DEVICE="fx2lafw")

    def run_bench(self, *args, **env):
        return subprocess.run(
            [sys.executable, str(ROOT / "demo/bench_run.py"), "neopixel",
             "--timeout-run", "10", *args,
             "--evidence", str(self.tmp / "evidence"), "--results", str(self.tmp / "runs.tsv")],
            env=self.env | env, capture_output=True, text=True, timeout=120)

    def rows(self):
        with open(self.tmp / "runs.tsv") as f:
            return list(csv.DictReader(f, delimiter="\t"))

    def test_folder_and_row(self):
        run = self.run_bench("--bitstream", str(self.bit),
                             "--measure", "sk6812", "--probe", "IO0=D4")
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        (row,) = self.rows()
        self.assertEqual((row["protocol"], row["demo"], row["result"], row["attempts"],
                          row["measured"]), ("ws2812", "neopixel", "PASS", "1", "hold"))
        self.assertEqual(row["bitstream_sha256"], ledger.sha256(self.bit))
        folder = self.tmp / "evidence" / row["evidence"]
        self.assertEqual(folder.parts[-2:], ("ws2812", "neopixel"))
        for name in ("neopixel.sr", "neopixel.decode", "neopixel.log", "measure.txt",
                     "result.txt", "SHA256SUMS", "attempt1/run.txt"):
            self.assertTrue((folder / name).exists(), name)
        self.assertEqual(row["capture_sha256"], ledger.sha256(folder / "neopixel.sr"))
        text = (folder / "result.txt").read_text()
        self.assertIn("verdict: PASS\n", text)
        self.assertIn("commit: " + row["commit"], text)
        subprocess.run(["sha256sum", "--quiet", "-c", "SHA256SUMS"], cwd=folder, check=True)

    def test_limit_failure_is_fail_without_retry(self):
        run = self.run_bench("--from-flash", "--measure", "sk6812", "--probe", "IO0=D4",
                             LIMITS_EXIT="1")
        self.assertEqual(run.returncode, 1)
        (row,) = self.rows()
        self.assertEqual((row["result"], row["attempts"], row["measured"]), ("FAIL", "1", "fail"))
        self.assertEqual(row["bitstream_sha256"], "flash")

    def test_nothing_measured_is_not_a_hold(self):
        line = "sk6812  T0H  >=  200 ns  measured none  Unmeasured      SK6812, p.3"
        run = self.run_bench("--from-flash", "--measure", "sk6812", "--probe", "IO0=D4",
                             LIMITS_SAID=line)
        (row,) = self.rows()
        self.assertEqual(row["measured"], "nothing", run.stdout + run.stderr)
        text = (self.tmp / "evidence" / row["evidence"] / "result.txt").read_text()
        self.assertIn("note: measured: nothing to measure", text)
        self.assertNotIn("limits hold", text)

    def test_a_failed_capture_is_not_packed(self):
        """A sigrok-cli that fails, at once or after an early stop, leaves no capture."""
        body = ('if [ -n "$SHORT" ] && [ ! -f "$TMP/said" ]; then\n'
                '    touch "$TMP/said"; printf x > "${10}"; echo "only sent 1"; exit 0\nfi\n'
                'printf x > "${10}"; exit 1\n')
        (self.tmp / "bin/sigrok-cli").write_text("#!/bin/sh\n" + body)
        for short in ("", "1"):
            out = self.tmp / "cut.sr"
            run = subprocess.run(["sh", str(ROOT / "demo/capture.sh"), str(out), "10"],
                                 env=self.env | {"SHORT": short, "PAUSE": "0", "TRIES": "3"},
                                 capture_output=True, text=True, timeout=60)
            self.assertNotEqual(run.returncode, 0, run.stderr)
            self.assertFalse(out.exists(), short)

    def test_an_empty_capture_is_tried_again(self):
        """sigrok-cli only warns of a short capture when it has some samples."""
        (self.tmp / "bin/sigrok-cli").write_text(
            '#!/bin/sh\necho >> "$TMP/tries"\n: > "${10}"\n')
        run = subprocess.run(["sh", str(ROOT / "demo/capture.sh"), str(self.tmp / "cut.sr"), "10"],
                             env=self.env | {"PAUSE": "0", "TRIES": "3"},
                             capture_output=True, text=True, timeout=60)
        self.assertNotEqual(run.returncode, 0, run.stderr)
        self.assertEqual((self.tmp / "tries").read_text(), "\n" * 3)

    def test_a_refused_learn_sends_no_earlier_message(self):
        """learn_board.sh into a folder that still holds the last run's send.json."""
        for name, body in {"python3": "echo 1", "sleep": "exit 0", "generate": "exit 1",
                           "mpremote": 'echo "$*" >> "$TMP/mpremote.txt"'}.items():
            (self.tmp / "bin" / name).write_text("#!/bin/sh\n%s\n" % body)
            (self.tmp / "bin" / name).chmod(0o755)
        out = self.tmp / "out"
        (out / "learned").mkdir(parents=True)
        (out / "learned/send.json").write_text("{}")
        run = subprocess.run(["sh", "demo/learn_board.sh", str(out), "line"], cwd=ROOT,
                             env=self.env | {"BIT": str(self.bit), "PAUSE": "0",
                                             "GENERATE": str(self.tmp / "bin/generate")},
                             capture_output=True, text=True, timeout=60)
        self.assertNotIn("send.json", (self.tmp / "mpremote.txt").read_text())
        self.assertEqual(run.returncode, 1, run.stdout + run.stderr)
        self.assertIn("nothing learned to send", run.stdout)

    def test_measured_is_what_the_limits_said(self):
        """The row reports measure.exe's own outcome, whatever else decided the verdict."""
        self.run_bench("--from-flash", "--measure", "sk6812", "--probe", "IO0=D4",
                       VERDICT="FAIL")
        self.run_bench("--from-flash", "--measure", "sk6812", "--probe", "IO0=D4",
                       LIMITS_EXIT="2")
        self.assertEqual([(row["result"], row["measured"]) for row in self.rows()],
                         [("FAIL", "hold"), ("ERROR", "error")])

    def test_hung_capture_resets_to_flash_and_retries(self):
        (self.tmp / "hang_once").write_text("")
        run = self.run_bench("--bitstream", str(self.bit), "--timeout-run", "3")
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        (row,) = self.rows()
        self.assertEqual((row["result"], row["attempts"]), ("PASS", "2"))
        loads = (self.tmp / "loads").read_text().splitlines()
        self.assertEqual(loads, ["-b icepi-zero %s" % self.bit, "-b icepi-zero -r"])
        folder = self.tmp / "evidence" / row["evidence"]
        self.assertIn("stopped after 3 s", (folder / "attempt1/run.txt").read_text())
        self.assertIn("attempt1: ERROR", (folder / "result.txt").read_text())
        self.assertTrue((folder / "attempt2/neopixel.sr").exists())

    def test_failed_load_is_recovered_from_flash(self):
        run = self.run_bench("--bitstream", str(self.bit), LOAD="1")
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        (row,) = self.rows()
        self.assertEqual((row["result"], row["attempts"]), ("PASS", "2"))

    def test_two_hung_attempts_are_an_error(self):
        run = self.run_bench("--bitstream", str(self.bit), "--timeout-run", "2", HANG="1")
        self.assertEqual(run.returncode, 1)
        (row,) = self.rows()
        self.assertEqual((row["result"], row["attempts"]), ("ERROR", "2"))

    def test_dry_run_runs_nothing(self):
        run = self.run_bench("--bitstream", str(self.bit), "--dry-run")
        self.assertEqual(run.returncode, 0, run.stderr)
        for word in ("openFPGALoader -b icepi-zero %s" % self.bit,
                     "demo/outside.sh neopixel", "-b icepi-zero -r"):
            self.assertIn(word, run.stdout)
        self.assertFalse((self.tmp / "evidence").exists())
        self.assertFalse((self.tmp / "runs.tsv").exists())
        self.assertFalse((self.tmp / "loads").exists())

    def test_needs_a_chip_source(self):
        self.assertIn("--bitstream", self.run_bench().stderr)


if __name__ == "__main__":
    unittest.main()
