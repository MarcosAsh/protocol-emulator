# SPDX-License-Identifier: Apache-2.0
"""Generate a finite SpaceWire Data/Strobe test burst for the emulator."""

import argparse
import json
from pathlib import Path

from protocol_emulator import PROGRAM_WORDS

# ECSS-E-ST-50-12C Rev.1, figures 5-11 through 5-16. Control types are
# integers here. Like data bytes, they leave the transmitter low bit first.
FCT, EEP, EOP, ESC = range(4)
NULL = ((ESC, 2), (FCT, 2))
# Two NULLs, a terminator, one setup instruction and a halt.
INLINE_MAX = (PROGRAM_WORDS - 2 * 8 - 4 - 2) // 10
# Remote_lab serialises at most 2048 edges per lane including its initial level.
MAX_BYTES = (2048 - 1 - 20) // 10
TX_SOURCE = Path(__file__).resolve().parents[1] / "test" / "spacewire_tx.asm"
# Load-check words for exactly this transmitter and configuration. The lab
# places this image at address zero in the same RAM that feeds autopull.
CERTIFICATE = (6, 0, 896, 0, 0, 1280, 0, 0, 1408, 0, 4, 1792, 0, 4, 1920, 0,
               1024, 2304, 0, 0, 0, 65534, 65535, 65535)


def packet_bits(payload, *, error=False):
    """One NULL, data characters, EOP (or EEP), then a NULL to cover the terminator."""
    if not 1 <= len(payload) <= MAX_BYTES:
        raise ValueError(f"expected 1 to {MAX_BYTES} bytes")
    data = [(byte, 8) for byte in bytes(payload)]
    symbols = [*NULL, *data, (EEP if error else EOP, 2), *NULL]
    previous = 0  # As if the preceding character was FCT.
    bits = []
    for value, width in symbols:
        control = int(width == 2)
        parity = 1 ^ control ^ (previous.bit_count() & 1)
        bits.extend((parity, control))
        bits.extend((value >> i) & 1 for i in range(width))
        previous = value
    return bits


def firmware(payload, *, error=False):
    """OUT0 is Data, OUT2 is Strobe. Assemble with -config side_set_base=7."""
    if len(payload) > INLINE_MAX:
        raise ValueError(f"inline firmware holds {INLINE_MAX} bytes, use --job")
    lines = ["    .side_set 1", "    set pins, 0 side 0 [11]"]
    data = strobe = 0
    for bit in packet_bits(payload, error=error):
        if bit == data:
            strobe ^= 1
        data = bit
        # One instruction and eleven delay cycles per bit, including boundaries.
        lines.append(f"    set pins, {data} side {strobe} [11]")
    lines.append(f"    halt side {strobe}")
    return "\n".join(lines) + "\n"


def lab_job(payload, *, error=False):
    """Reuse the same program for every payload. Only TX and RAM change."""
    bits = packet_bits(payload, error=error)
    words = [0] * ((len(bits) + 7) // 8)
    for i, data in enumerate(bits):
        # D xor S alternates on every bit, starting high.
        strobe = data ^ ((i + 1) & 1)
        words[i // 8] |= (strobe | data << 1) << (2 * (i % 8))
    source = TX_SOURCE.read_text()
    image = [*CERTIFICATE, *words]
    if len(source.encode()) > 8192 or len(image) > 512:
        raise ValueError("firmware or data exceeds Remote Lab capacity")
    job = {
        "lab": 1, "firmware": source, "decode": "none",
        "config": {"side_set_base": 7, "autopull": 1, "autopull_data": 1},
        "tx": [len(bits) - 1, len(CERTIFICATE)], "certificate": image,
        "cycles": 12 * len(bits) + 32,
    }
    if len(json.dumps(job).encode()) > 16384:
        raise ValueError("job exceeds Remote Lab JSON limit")
    return job


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("hex_bytes", help='packet bytes, e.g. "20 5c"')
    parser.add_argument("--eep", action="store_true", help="send an error end marker")
    parser.add_argument("--job", action="store_true", help="emit a reusable Remote Lab job as JSON")
    args = parser.parse_args()
    try:
        payload = bytes.fromhex(args.hex_bytes)
        if args.job:
            print(json.dumps(lab_job(payload, error=args.eep)))
        else:
            print(firmware(payload, error=args.eep), end="")
    except ValueError as exc:
        parser.error(str(exc))
