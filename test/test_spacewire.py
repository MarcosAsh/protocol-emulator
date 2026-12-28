# SPDX-License-Identifier: Apache-2.0
"""Check SpaceWire bursts without an FPGA or the OCaml toolchain."""

import json
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))
sys.path.insert(0, str(ROOT / "demo"))
import sigrok  # noqa: E402
import spacewire  # noqa: E402
from spacewire_capture import decode_bits, decode_capture, decode_rx  # noqa: E402


class SpaceWire(unittest.TestCase):
    def trace(self, payload, **kwargs):
        lines = spacewire.firmware(payload, **kwargs).splitlines()
        self.assertLessEqual(len(lines) - 1, 512)
        self.assertEqual(lines[:2], ["    .side_set 1", "    set pins, 0 side 0 [11]"])
        previous = 0
        data = []
        for line in lines[2:-1]:
            self.assertRegex(line, r"^    set pins, [01] side [01] \[11\]$")
            pins = int(line.split()[2]) | (int(line.split()[4]) << 1)
            self.assertIn(previous ^ pins, (1, 2))
            data.append(str(pins & 1))
            previous = pins
        self.assertEqual(lines[-1], f"    halt side {previous >> 1}")
        return "".join(data)

    def test_wire_order(self):
        # NULL, 0x5C, 0x01, EOP, NULL. The odd-weight byte flips EOP parity.
        self.assertEqual(self.trace(b"\x5c\x01"),
                         "01110100" "1000111010" "1010000000" "1101" "11110100")
        self.assertEqual(self.trace(b"\x00", error=True),
                         "01110100" "1000000000" "0110" "11110100")

    def test_every_byte(self):
        for byte in range(256):
            bits = self.trace(bytes([byte, 0]))
            self.assertEqual(bits[8:10], "10")
            self.assertEqual(int(bits[10:18][::-1], 2), byte)
            self.assertEqual(bits[10:20].count("1") % 2, 1)
            self.assertEqual(bits[19:28], "000000000")

    def test_capture(self):
        # Sample the generated pin writes at half the core clock. Swap the probe
        # order in the file to check the decoder follows names, not bit offsets.
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "burst.sr"
            for payload, error in [(b"\x20\x5c", False), (bytes(range(49)), True)]:
                lines = spacewire.firmware(payload, error=error).splitlines()
                samples = bytearray(6)
                for line in lines[2:-1]:
                    fields = line.split()
                    level = (int(fields[2]) << 1) | int(fields[4])
                    samples.extend([level] * 6)
                sigrok.write(path, 24_000_000, samples, names=["D6", "D4"])
                self.assertEqual(decode_capture(path), (payload, "EEP" if error else "EOP"))
            samples[6] ^= 2
            sigrok.write(path, 24_000_000, samples, names=["D6", "D4"])
            with self.assertRaisesRegex(ValueError, "both lines"):
                decode_capture(path)
            samples[6] ^= 2
            del samples[6:9]
            sigrok.write(path, 24_000_000, samples, names=["D6", "D4"])
            with self.assertRaisesRegex(ValueError, "interval"):
                decode_capture(path)

    def test_corruption(self):
        bits = self.trace(b"\x01\xff")
        for i in range(len(bits)):
            with self.subTest(bit=i), self.assertRaises(ValueError):
                decode_bits(bits[:i] + str(1 - int(bits[i])) + bits[i + 1:])
        with self.assertRaisesRegex(ValueError, "incomplete"):
            decode_bits(bits[:-1])

    def test_rate(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "speed.sr"
            for widths in [(5,), (7,), (5, 6, 7)]:
                samples = bytearray(6)
                for i, bit in enumerate(spacewire.packet_bits(b"Z")):
                    pins = (bit << 4) | ((bit ^ (1 - i % 2)) << 6)
                    samples.extend([pins] * widths[i % len(widths)])
                sigrok.write(path, 24_000_000, samples)
                if len(widths) == 1:
                    with self.assertRaisesRegex(ValueError, "timing drift"):
                        decode_capture(path)
                else:
                    self.assertEqual(decode_capture(path), (b"Z", "EOP"))

    def test_packed_job(self):
        for size in range(1, spacewire.MAX_BYTES + 1):
            payload = bytes(range(size))
            job = spacewire.lab_job(payload, error=size % 2)
            count, offset = job["tx"]
            self.assertLessEqual(len(job["firmware"].encode()), 8192)
            self.assertLessEqual(len(job["certificate"]), 512)
            self.assertEqual(count + 1, 20 + 10 * size)
            words = job["certificate"][offset:]
            # TX shifts Strobe first. The receiver sees Data on its lower pin.
            rx = [((w & 0x5555) << 1) | ((w & 0xaaaa) >> 1) for w in words]
            self.assertEqual(decode_rx(rx, count + 1), (payload, "EEP" if size % 2 else "EOP"))
        with self.assertRaises(ValueError):
            spacewire.lab_job(bytes(spacewire.MAX_BYTES + 1))
        with self.assertRaisesRegex(ValueError, "receive words"):
            decode_rx([], 30)
        with self.assertRaisesRegex(ValueError, "transition"):
            decode_rx([0], 8)

    def test_program_size(self):
        self.assertEqual(len(self.trace(bytes(49))), 510)
        for payload in (b"", bytes(50)):
            with self.assertRaises(ValueError):
                spacewire.firmware(payload)


def check_model(generate):
    """Run the actual lab worker model, then replay its two output lanes on IN0/IN1."""
    certificate = subprocess.check_output([
        generate, "assemble", "-config", "side_set_base=7", "-autopull-data", "16",
        "-certificate", str(spacewire.TX_SOURCE)
    ], text=True)
    if tuple(int(x, 16) for x in certificate.split()) != spacewire.CERTIFICATE:
        raise AssertionError("regenerate the SpaceWire load certificate")
    cases = [(b"\x5c", False), (b"\x20\x01", True), (bytes(range(32)), False),
             (bytes(range(spacewire.MAX_BYTES)), False)]
    for payload, error in cases:
        job = spacewire.lab_job(payload, error=error)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "job.json"
            path.write_text(json.dumps(job))
            subprocess.run([generate, "lab", str(path), "-out", folder], check=True)
            verdict = json.loads((Path(folder) / "check.json").read_text())
            trace = json.loads((Path(folder) / "simulated.json").read_text())
        if not verdict["bench"]["takes"] or trace["faults"]:
            raise AssertionError(verdict)
        lanes = {lane["pin"]: lane["edges"] for lane in trace["lanes"]}
        events = sorted((t, i, v) for i, pin in enumerate(("OUT0", "OUT2"))
                        for t, v in lanes[pin] if t)
        expected = spacewire.packet_bits(payload, error=error)
        data = 0
        recovered = []
        if len(events) != len(expected):
            raise AssertionError("incorrect number of transitions")
        for i, (cycle, pin, value) in enumerate(events):
            if pin == 0:
                data = value
            recovered.append(str(data))
            if cycle != 13 + 12 * i or data != expected[i]:
                raise AssertionError((i, cycle, pin, value))
        if decode_bits("".join(recovered)) != (payload, "EEP" if error else "EOP"):
            raise AssertionError("wrong bytes or end marker in model trace")
        # Keep the CLI replay short: it scans the input list on every cycle.
        if len(payload) > 2:
            continue
        inputs = ",".join(f"IN{pin}={value}@{t}" for t, pin, value in events)
        groups = (len(events) + 7) // 8
        report = subprocess.check_output([
            generate, "run", "-tx", str(groups - 1), "-input", inputs,
            "-cycles", str(96 * groups + 48), str(ROOT / "test/spacewire_rx.asm")
        ], text=True)
        rx = next(line for line in report.splitlines() if line.startswith("rx:"))
        words = [int(w, 16) for w in re.findall(r"([0-9a-f]{4}) at ", rx)]
        if decode_rx(words, len(events)) != (payload, "EEP" if error else "EOP"):
            raise AssertionError(report)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--model":
        check_model(sys.argv[2])
    else:
        unittest.main()
