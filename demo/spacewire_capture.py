# SPDX-License-Identifier: Apache-2.0
"""Decode one 4 Mbit/s SpaceWire test burst from analyser A's sigrok capture."""

import argparse
import zipfile

import sigrok


def decode_bits(bits):
    """Read the finite NULL, data, EOP/EEP, NULL format of python/spacewire.py."""
    if len(bits) < 30 or (len(bits) - 20) % 10:
        raise ValueError(f"incomplete burst ({len(bits)} bits)")
    # The initial ESC follows an assumed FCT. Check subsequent parity across
    # character boundaries, independently of the transmitter's bit packing.
    if bits[:8] != "01110100":
        raise ValueError("expected initial NULL")
    previous = bits[6:8]
    payload = bytearray()
    for pos in range(8, len(bits) - 12, 10):
        char = bits[pos:pos + 10]
        if char[1] != "0":
            raise ValueError(f"expected data at bit {pos}")
        if (previous + char[:2]).count("1") % 2 != 1:
            raise ValueError(f"bad parity at bit {pos}")
        previous = char[2:]
        payload.append(int(previous[::-1], 2))
    if (previous + bits[-12:-10]).count("1") % 2 != 1:
        raise ValueError("bad parity at packet end")
    marker = {"101": "EOP", "110": "EEP"}.get(bits[-11:-8])
    if not marker:
        raise ValueError("expected EOP or EEP")
    # Either marker has one set type bit, so the final ESC parity must be 1.
    if bits[-8:] != "11110100":
        raise ValueError("bad trailing NULL or marker parity")
    return bytes(payload), marker


def decode_rx(words, bit_count):
    """Unpack spacewire_rx.asm samples. Ignore held levels after the last bit."""
    if bit_count <= 0 or len(words) != (bit_count + 7) // 8:
        raise ValueError("wrong number of receive words")
    bits = []
    previous = 0
    for i in range(bit_count):
        pins = (words[i // 8] >> (2 * (i % 8))) & 3
        if pins ^ previous not in (1, 2):
            raise ValueError(f"invalid Data/Strobe transition at bit {i}")
        bits.append(str(pins & 1))
        previous = pins
    return decode_bits("".join(bits))


def decode_capture(path):
    rate, names, samples = sigrok.read(path)
    channels = {name: bit for bit, name in names.items()}
    if not {"D4", "D6"} <= channels.keys():
        raise ValueError("expected analyser A channels D4 and D6")
    if rate != 24_000_000:
        raise ValueError("expected 24 MS/s")
    data = 1 << channels["D4"]
    mask = data | (1 << channels["D6"])
    if not samples or samples[0] & mask:
        raise ValueError("capture must start with Data and Strobe low")
    previous = 0
    first = last = None
    bits = []
    for index, sample in enumerate(samples):
        pins = sample & mask
        if pins == previous:
            continue
        if pins ^ previous == mask:
            raise ValueError(f"both lines changed at sample {index}")
        if last is not None and abs(index - last - 6) > 1:
            raise ValueError(f"unexpected edge interval at sample {index}")
        if first is None:
            first = index
        # The bench allows two samples of uncertainty plus 200 ppm between
        # clocks. Apply it from the first transition to catch sustained drift.
        expected = 6 * len(bits)
        if abs(index - first - expected) > 2 + expected * 0.0002:
            raise ValueError(f"4 Mbit/s timing drift at sample {index}")
        bits.append("1" if pins & data else "0")
        previous, last = pins, index
    return decode_bits("".join(bits))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", help="single-burst .sr file")
    args = parser.parse_args()
    try:
        payload, marker = decode_capture(args.capture)
    except (ValueError, OSError, KeyError, zipfile.BadZipFile) as exc:
        parser.error(str(exc))
    print(f"{payload.hex(' ')}  {marker}")
