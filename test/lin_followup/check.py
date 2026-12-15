# SPDX-License-Identifier: Apache-2.0
"""Decode D7 and compare each exchange with sigrok and the master's log."""

import configparser
import hashlib
import json
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RATE = 24_000_000
BIT = RATE // 19_200
# Allow for the pull-up delay on rising edges and the analyser's sample interval.
TOLERANCE = 8
RECORD = json.loads((ROOT / "captures.json").read_text())


def capture(name):
    path = ROOT / (name + ".sr")
    # The download keeps all three captures together.
    if name == "november" and not path.exists():
        return ROOT.parent / "board/lin/lin.sr"
    return path


def require(ok, error):
    if not ok:
        raise ValueError(error)


def samples(path):
    with zipfile.ZipFile(path) as capture:
        parser = configparser.ConfigParser()
        parser.read_string(capture.read("metadata").decode())
        device = parser["device 1"]
        require(device["samplerate"] == "24 MHz" and device["probe8"] == "D7" and
                device.getint("unitsize") == 1, "expected D7 at 24 MS/s")
        prefix = device["capturefile"] + "-"
        chunks = sorted((n for n in capture.namelist() if n.startswith(prefix)),
                        key=lambda n: int(n[len(prefix):]))
        require(len(chunks) > 0 and sum(capture.getinfo(n).file_size for n in chunks)
                == 2 * RATE, "expected a two-second capture")
        d7 = bytes(i >> 7 for i in range(256))
        return b"".join(capture.read(n).translate(d7) for n in chunks)


def protected_id(ident):
    b = [(ident >> i) & 1 for i in range(6)]
    p0 = b[0] ^ b[1] ^ b[2] ^ b[4]
    p1 = 1 ^ b[1] ^ b[3] ^ b[4] ^ b[5]
    return ident | (p0 << 6) | (p1 << 7)


def enhanced(values):
    total = 0
    for value in values:
        total += value
        if total > 255:
            total -= 255
    return 255 - total


def decode(wire, ident, reply):
    edges = []
    pos = 0
    while (pos := wire.find(1 - wire[pos], pos + 1)) >= 0:
        edges.append(pos)
        require(len(edges) <= 2 + 6 * 10, "more edges than a break and six bytes can have")
    require(len(edges) >= 3 and wire[0] == wire[-1] == 1, "missing break or idle")
    start, rise, sync = edges[:3]
    require(13 * BIT <= rise - start <= 14 * BIT, "unexpected break length")
    require(BIT <= sync - rise <= 2 * BIT, "unexpected break delimiter")
    starts = []
    values = []
    cursor = sync
    while True:
        at = wire.find(b"\x00", cursor)
        if at < 0:
            break
        require(at + 10 * BIT <= len(wire), "truncated byte")
        frame = [wire[at + BIT // 2 + j * BIT] for j in range(10)]
        require(frame[0] == 0 and frame[9] == 1, "invalid start or stop bit")
        starts.append(at)
        values.append(sum(b << i for i, b in enumerate(frame[1:9])))
        cursor = at + 9 * BIT + BIT // 2
    require(values[:2] == [0x55, protected_id(ident)], "bad sync, identifier or parity")
    require(abs(starts[1] - sync - 10 * BIT) <= TOLERANCE, "unexpected gap before PID")
    if reply:
        require(len(values) == 6, "expected a three-byte reply and checksum")
        require(enhanced(values[1:-1]) == values[-1], "bad enhanced checksum")
        require(bytes(values[2:-1]) == b"LIN", "wrong data bytes")
        require(abs(starts[2] - starts[1] - 11 * BIT) <= TOLERANCE, "unexpected response space")
        require(all(abs(b - a - 10 * BIT) <= TOLERANCE for a, b in zip(starts[2:], starts[3:])),
                "unexpected gap in reply")
    else:
        require(len(values) == 2, "unexpected reply")
    end = starts[-1] + 10 * BIT
    require(len(wire) - end >= RATE // 2, "less than half a second of trailing idle")
    # Sampling at the bit centres alone would miss glitches.
    expected = [start, rise]
    for t, value in zip(starts, values):
        bits = [0] + [(value >> j) & 1 for j in range(8)] + [1]
        expected.extend(t + j * BIT for j, b in enumerate(bits) if b != bits[j - 1])
    require(len(edges) == len(expected), "unexpected edge count")
    error = max(abs(a - b) for a, b in zip(edges, expected))
    require(error <= TOLERANCE, f"edge off by {error} samples, limit {TOLERANCE}")
    return dict(values=values, edges=[t - start for t in edges],
                starts=[t - start for t in starts], end=end - start)


def check(name, ident, reply):
    path = capture(name)
    record = RECORD["captures"][name]
    require(hashlib.sha256(path.read_bytes()).hexdigest() == record["sha256"],
            name + " capture hash mismatch")
    try:
        info = decode(samples(path), ident, reply)
    except ValueError as e:
        raise ValueError(f"{name} {e}") from e
    vals = info["values"]
    lines = ["lin-1: Break condition", "lin-1: Sync",
             "lin-1: ID: %02X Parity: %d (ok)" % (ident, vals[1] >> 6)]
    if reply:
        lines.extend("lin-1: Data: 0x%02X" % v for v in vals[2:-1])
        lines.append("lin-1: Checksum: 0x%02X" % vals[-1])
    require(lines == record["decode"], name + " differs from sigrok")
    if name != "november":
        logged = [s.strip() for s in record["pico"].splitlines()]
        received = ("reply " + bytes(vals[2:]).hex(" ")).strip()
        require(logged == [received, "responder irq %d" % int(not reply), "PASS"],
                name + " differs from the Pico log")
    return info


def check_all():
    return {name: check(name, ident, reply) for name, ident, reply in
            [("november", 0x16, False), ("lin_pair", 0x16, True), ("lin_other_id", 0x3B, False)]}


if __name__ == "__main__":
    for name, frame in check_all().items():
        print(name, bytes(frame["values"]).hex(" "), "ok")
