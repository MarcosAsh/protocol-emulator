# SPDX-License-Identifier: Apache-2.0
"""Runs demo/ledger.py against stand-ins for openFPGALoader, mpremote and sigrok-cli, so no
board is needed. Checks the rows it adds, the hashes it keeps, and that evidence is never
overwritten."""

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

# VERDICT is what Pico A reports, CAPTURE is what the analyser records and DECODE is what
# sigrok reads from it
STANDINS = {
    "openFPGALoader": 'exit "${LOAD:-0}"\n',
    "mpremote": """shift 2
case "$1 $*" in
cat*) printf 'faults 0x0\\n%s\\n' "${VERDICT:-PASS}" ;;
run*--no-follow*) ;;
run*) printf 'uart_tx  line  1  1  0  0  0 0  PASS\\n%s\\n' "${VERDICT:-PASS}" ;;
exec*pico_listener*) sleep 100 ;;
exec*status*) printf "{'halted': 1}\\n%s\\n" "${VERDICT:-PASS}" ;;
esac
""",
    "sigrok-cli": """while [ $# -gt 0 ]; do
    case $1 in
    -o) cp "$CAPTURE" "$2"; exit 0 ;;
    -i) if [ -n "$DECODE" ]; then cat "$DECODE"; else echo "uart-1: 4a"; fi; exit 0 ;;
    esac
    shift
done
""",
}


class Ledger(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        bin = self.tmp / "bin"
        bin.mkdir()
        for name, body in STANDINS.items():
            (bin / name).write_text("#!/bin/sh\n" + body)
            (bin / name).chmod(0o755)
        self.bit = self.tmp / "chip.bit"
        self.bit.write_bytes(b"bitstream")
        # every channel goes high once and low once
        sigrok.write(self.tmp / "capture.sr", 12_000_000, bytes([0, 0xFF, 0]))
        p = traffic.demo_neopixel.PIXELS
        self.neopixel = self.tmp / "neopixel.decode"
        self.neopixel.write_text("".join(d + "\n" for d in traffic.stick([p, p[1:] + p[:1]])))
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("ANALYSER")}
        # no firmware for demo/pico_b.sh, so it stops before looking for a Pico
        self.env.update(PATH="%s:%s" % (bin, os.environ["PATH"]), PICO="id:a",
                        PICO_B_SERIAL="nobody", MICROPYTHON_UF2="/nowhere",
                        CAPTURE=str(self.tmp / "capture.sr"),
                        CAN_NODE_UF2="/nowhere", START_HOLD_DIR="/nowhere",
                        # not the carrier's analyser ports, which only the bench has
                        DEVICE="fx2lafw")

    def test_smoke_sees_a_fault_on_either_engine(self):
        """A broken assumption is bit 14, and engine 1 can hold one while 0 is clean."""
        (self.tmp / "protocol_emulator.py").write_text("STATUS, FAULTS = 1, 0x403C\n")
        (self.tmp / "pico_board.py").write_text(
            "import os\n"
            "class Host:\n"
            "    def select(self, engine): self.engine = engine\n"
            "    def read(self, reg):\n"
            "        return [int(os.environ['STATUS%d' % self.engine])]\n"
            "def host(): return Host()\n")
        for first, second, said in ((1, 1, "PASS"), (0x4001, 1, "FAIL"), (1, 0x4001, "FAIL")):
            run = subprocess.run(
                [sys.executable, "-B", "-c", ledger.SMOKE], cwd=self.tmp, capture_output=True,
                text=True, env=os.environ | {"STATUS0": str(first), "STATUS1": str(second)})
            self.assertEqual(run.stdout.split()[-1:], [said], run.stderr)

    def run_ledger(self, *demos, **env):
        only = [w for d in demos for w in ("--only", d)]
        return subprocess.run(
            [sys.executable, str(ROOT / "demo/ledger.py"), str(self.bit), *only,
             "--evidence", str(self.tmp / "evidence"), "--results", str(self.tmp / "ledger.tsv")],
            env=self.env | env, capture_output=True, text=True, timeout=120)

    def rows(self):
        with open(self.tmp / "ledger.tsv") as f:
            return list(csv.DictReader(f, delimiter="\t"))

    def check_sums(self, row):
        d = self.tmp / "evidence" / row["evidence"]
        subprocess.run(["sha256sum", "--quiet", "-c", "SHA256SUMS"], cwd=d, check=True)
        self.assertEqual(row["sums_sha256"], ledger.sha256(d / "SHA256SUMS"))
        return d

    def test_rows_and_hashes(self):
        run = self.run_ledger("smoke", "self_timing", "sweep", "neopixel",
                              DECODE=str(self.neopixel))
        self.assertEqual(run.returncode, 1, run.stdout + run.stderr)
        rows = {r["demo"]: r for r in self.rows()}
        self.assertEqual(list(rows), ["smoke", "self_timing", "sweep", "neopixel"])
        # Pico B isn't on USB, so the demo that needs its listener never runs
        self.assertEqual({d: r["result"] for d, r in rows.items()},
                         {"smoke": "PASS", "self_timing": "ERROR", "sweep": "PASS",
                          "neopixel": "PASS"})
        bit_hash = ledger.sha256(self.bit)
        for d, row in rows.items():
            self.assertEqual(row["bitstream_sha256"], bit_hash)
            self.assertEqual(row["commit"].removesuffix("+dirty"),
                             subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True,
                                            capture_output=True).stdout.strip())
            evidence = self.check_sums(row)
            self.assertIn("$ openFPGALoader", (evidence / "run.txt").read_text())
            captures = list(evidence.glob("*.sr"))
            if d in ("sweep", "neopixel"):
                self.assertEqual(row["capture_sha256"], ledger.sha256(captures[0]))
            else:
                self.assertEqual((captures, row["capture_sha256"]), ([], "-"))
        neopixel = self.tmp / "evidence" / rows["neopixel"]["evidence"]
        self.assertEqual(sorted(p.name for p in neopixel.iterdir()),
                         ["SHA256SUMS", "ledger.txt", "neopixel.decode", "neopixel.log",
                          "neopixel.sr", "outside.txt", "run.txt"])
        runs = self.tmp / "evidence" / rows["smoke"]["date"] / "ledger"
        self.assertEqual(neopixel.parent, runs)
        kept = runs / "bitstreams" / (bit_hash[:16] + ".bit")
        self.assertEqual(kept.read_bytes(), self.bit.read_bytes())

    def test_netlist(self):
        """The netlist hash comes from the .sha256 icepi/Makefile writes next to the
        bitstream. It is "-" when that file names another bitstream or is missing."""
        bit_hash = ledger.sha256(self.bit)
        self.assertEqual(ledger.netlist(self.bit, bit_hash), "-")
        sums = self.tmp / "chip.sha256"
        sums.write_text("%s  usb1.json\n%s  chip.bit\n" % ("ab" * 32, bit_hash))
        self.assertEqual(ledger.netlist(self.bit, bit_hash), "ab" * 32)
        self.assertEqual(ledger.netlist(self.bit, "cd" * 32), "-")
        self.run_ledger("smoke")
        (row,) = self.rows()
        self.assertIn("netlist_sha256: %s\n" % ("ab" * 32),
                      (self.check_sums(row) / "ledger.txt").read_text())
        kept = self.tmp / "evidence" / row["date"] / "ledger" / "bitstreams"
        self.assertEqual((kept / (bit_hash[:16] + ".sha256")).read_text(), sums.read_text())

    def test_fail_and_no_overwrite(self):
        self.assertEqual(self.run_ledger("smoke").returncode, 0)
        run = self.run_ledger("smoke", VERDICT="FAIL")
        self.assertEqual(run.returncode, 1)
        first, second = self.rows()
        self.assertEqual((first["result"], second["result"]), ("PASS", "FAIL"))
        self.assertEqual(second["evidence"], first["evidence"] + ".2")
        self.assertIn("result: PASS", (self.check_sums(first) / "ledger.txt").read_text())

    def test_capture_without_traffic(self):
        """Pico A's PASS becomes a FAIL if the capture lacks the stick's two frames."""
        self.run_ledger("neopixel")
        (row,) = self.rows()
        self.assertEqual(row["result"], "FAIL")
        text = (self.check_sums(row) / "ledger.txt").read_text()
        self.assertIn("pico_a_says: PASS\ntraffic: two frames: decode line 1 reads 'uart-1: 4a'",
                      text)
        self.assertIn("\nFAIL\n", (self.tmp / "evidence" / row["evidence"] / "outside.txt")
                      .read_text())

    def test_no_bitstream_load(self):
        self.run_ledger("smoke", LOAD="1")
        (row,) = self.rows()
        self.assertEqual(row["result"], "ERROR")
        self.assertFalse((self.tmp / "evidence" / row["evidence"] / "smoke.log").exists())

    def test_dry_run_runs_nothing(self):
        run = subprocess.run(
            [sys.executable, str(ROOT / "demo/ledger.py"), "chip.bit", "--dry-run", "--keyboard",
             "--evidence", str(self.tmp / "evidence"), "--results", str(self.tmp / "ledger.tsv")],
            env=self.env, capture_output=True, text=True, check=True)
        for demo in ledger.DEMOS:
            self.assertEqual("\n%s, expect" % demo.name in run.stdout, demo.mhz == 48)
        self.assertFalse((self.tmp / "evidence").exists())
        self.assertFalse((self.tmp / "ledger.tsv").exists())
        # only the 40 MHz build's demos
        run = subprocess.run(
            [sys.executable, str(ROOT / "demo/ledger.py"), "chip-40mhz.bit", "--dry-run",
             "--evidence", str(self.tmp / "evidence"), "--results", str(self.tmp / "ledger.tsv")],
            env=self.env, capture_output=True, text=True, check=True)
        for demo in ledger.DEMOS:
            self.assertEqual("\n%s, expect" % demo.name in run.stdout, demo.mhz == 40)

    def test_keyboard_needs_its_flag(self):
        run = self.run_ledger("keyboard")
        self.assertIn("--keyboard", run.stderr)
        self.assertFalse((self.tmp / "evidence").exists())

    def test_verdicts(self):
        self.assertEqual(ledger.last_verdict("PASS\n  x\r\n FAIL\r\nPASS within a cycle\n"), "FAIL")
        self.assertIsNone(ledger.last_verdict("faults 0x0\n"))
        self.assertEqual(traffic.typed("typed h\r\ntyped i\r\ntyped  \r\nreplugged\r\n"), "hi ")
        hold = "host, against t_HD;STA >= 4000 ns (192 cycles): %s, 0 of 64 short\nthe stick\n"
        self.assertEqual(ledger.hold_verdict(hold % "PASS within a cycle of it"), "PASS")
        self.assertEqual(ledger.hold_verdict(hold % "FAIL"), "FAIL")
        self.assertIsNone(ledger.hold_verdict("no START in 5000 ms\nno verdict\n"))

    def test_judged(self):
        self.assertEqual(ledger.judged(True, "PASS", [], "PASS"), "PASS")
        self.assertEqual(ledger.judged(True, "PASS", ["D5 never changes"], "PASS"), "FAIL")
        self.assertEqual(ledger.judged(True, "FAIL", ["D5 never changes"], "PASS"), "FAIL")
        self.assertEqual(ledger.judged(False, "PASS", [], "PASS"), "ERROR")
        # a capture with no traffic is no evidence of the failure the demo should show
        self.assertEqual(ledger.judged(True, "FAIL", [], "FAIL"), "FAIL")
        self.assertEqual(ledger.judged(True, "FAIL", ["D6 never changes"], "FAIL"), "ERROR")


if __name__ == "__main__":
    unittest.main()
