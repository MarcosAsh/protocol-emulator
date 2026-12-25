# SPDX-License-Identifier: Apache-2.0
# Tests the chip's own USB full speed receiver on the board against a real host. Loads the
# chip built with FS=1. Pico A (demo/usb_fs_chip_pico.py) holds the port detached during the
# load, then arms the receiver and reads its verdict on every packet: a good CRC-5 on tokens,
# CRC-16 on data, whole bytes, no stuffing error, no dropped word. openFPGALoader -r
# restores the chip.

import argparse
import collections
import os
import pathlib
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent


def verdict(status, flags):
    """Describes a packet's shape and says whether the chip found it good."""
    words, half = status & 0x3FF, (status >> 12) & 1
    dropped = (status >> 13) & 1
    crc5, crc16, stuffed = flags & 1, (flags >> 1) & 1, (flags >> 2) & 1
    aligned = (flags >> 3) & 1
    size = 2 * words - half
    if size == 1:
        kind, good = "handshake", True
    elif size == 3 and (crc5 or not crc16):
        # no register has the PID, so a good CRC-16 tells a zero-length DATA apart
        kind, good = "token", bool(crc5)
    else:
        kind, good = f"data {size} bytes", bool(crc16)
    return kind, good and bool(aligned) and not stuffed and not dropped


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=pathlib.Path)
    args = parser.parse_args()
    rev = os.environ.get("REV", "v1.3")
    pico = ["mpremote", "connect", "id:" + os.environ["PICO_A"]]
    subprocess.run(
        [*pico, "cp", "python/protocol_emulator.py", "python/pico_board.py", ":"],
        cwd=ROOT,
        check=True,
        stdout=subprocess.DEVNULL,
    )
    # Pico A keeps the port detached while the chip loads, so the host only sees it
    # attach once the receiver is armed
    pico_run = subprocess.Popen(
        [*pico, "run", str(ROOT / "demo/usb_fs_chip_pico.py")],
        stdout=subprocess.PIPE,
        text=True,
    )
    assert pico_run.stdout.readline().strip() == "ready"
    subprocess.run(
        ["make", "-C", "icepi", "REV=" + rev, "FS=1", "prog"],
        cwd=ROOT,
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    since = time.strftime("%Y-%m-%d %H:%M:%S")
    output = pico_run.stdout.read()
    pico_run.wait()
    subprocess.run(
        ["openFPGALoader", "-b", "icepi-zero", "-r"],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    kernel = subprocess.run(
        ["journalctl", "-k", "--since", since, "--no-pager", "-q"],
        check=False,
        capture_output=True,
        text=True,
    ).stdout
    lines = [line.split() for line in output.splitlines()]
    seen = [
        (int(s, 16), int(f, 16), int(n))
        for s, f, n in (x for x in lines if len(x) == 3)
    ]
    tally = collections.Counter()
    for status, flags, count in seen:
        tally[verdict(status, flags)] += count
    packets = sum(tally.values())
    summary = [
        f"packets {packets}",
        *(
            f"  {kind}: {'good' if good else 'BAD'} {count}"
            for (kind, good), count in sorted(tally.items())
        ),
        "kernel:",
        *(line for line in kernel.splitlines() if "usb" in line),
    ]
    print("\n".join(summary))
    if args.out:
        args.out.mkdir(parents=True, exist_ok=True)
        (args.out / "summary.txt").write_text("\n".join(summary) + "\n")
        (args.out / "pico.txt").write_text(output)
    full_speed = "new full-speed USB device" in kernel
    sys.exit(0 if packets and full_speed and all(good for _, good in tally) else 1)


if __name__ == "__main__":
    main()
