# SPDX-License-Identifier: Apache-2.0
"""Draw the three LIN traces and pack the samples with their checker for the site."""
import json
import sys
import zipfile
from pathlib import Path

import check

HEADER = "#7ce1cf"
REPLY = "#ffcf62"
WINDOW = check.RATE * 4 // 1000


def x(sample):
    return 32 + round(936 * sample / WINDOW, 2)


def trace(frame):
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 213">',
           '<style>text{font:17px monospace;text-anchor:middle;fill:#dce7ff}'
           '.value{font-size:20px;font-weight:bold}'
           '@media(max-width:570px){.label{display:none}text,.value{font-size:32px}'
           '.value{transform:translateY(-9px)}}</style>',
           '<rect width="100%" height="100%" fill="#101e36"/>']

    def field(start, end, label, value, colour):
        mid = (x(start) + x(end)) / 2
        svg.append(f'<rect x="{x(start)}" y="10" width="{x(end)-x(start)-2:.2f}" '
                   f'height="60" fill="{colour}" opacity=".09"/>')
        svg.append(f'<text class="label" x="{mid:.2f}" y="32">{label}</text>')
        svg.append(f'<text class="value" x="{mid:.2f}" y="58" style="fill:{colour}">{value}</text>')

    starts = frame["starts"]
    field(0, starts[0], "Start", "Break", HEADER)
    labels = ["Sync", "PID", "Data", "Data", "Data", "Checksum"]
    for i, (start, byte) in enumerate(zip(starts, frame["values"])):
        field(start, start + 10 * check.BIT, labels[i], f"0x{byte:02X}", HEADER if i < 2 else REPLY)
    if len(starts) == 2:
        field(frame["end"], WINDOW, "Idle", "No reply", "#dce7ff")

    for tick in range(9):
        at = x(tick * WINDOW // 8)
        svg.append(f'<path d="M{at} 79V166" stroke="#405372"/>')
        svg.append(f'<text x="{at}" y="198">{tick/2:.1f}</text>')

    def draw(path, colour):
        svg.append(f'<path d="{path}" fill="none" stroke="{colour}" stroke-width="3.4"/>')

    path, colour = "M10 89", HEADER
    for i, edge in enumerate(frame["edges"]):
        path += f"H{x(edge)}"
        if len(starts) > 2 and edge == starts[2]:
            draw(path, HEADER)
            path, colour = f"M{x(edge)} 89", REPLY
        path += "V156" if i % 2 == 0 else "V89"
    draw(path + "H990", colour)
    return "\n".join(svg + ["</svg>", ""])


def publish(out):
    frames = check.check_all()
    original = json.loads(check.capture("november").with_name("witness.json").read_text())
    check.require(original["bitstream_sha256"] == check.RECORD["bitstream_sha256"],
                  "LIN bitstream differs from the November run")
    with zipfile.ZipFile(out / "lin-reply.zip", "w") as bundle:
        def add(name, data):
            bundle.writestr(zipfile.ZipInfo(name), data, compress_type=zipfile.ZIP_DEFLATED)

        for name in ("check.py", "captures.json", "demo_lin_other_id.py"):
            add(name, (check.ROOT / name).read_bytes())
        for name, frame in frames.items():
            record = check.RECORD["captures"][name]
            add(name + ".sr", check.capture(name).read_bytes())
            add(name + ".decode", "\n".join(record["decode"]) + "\n")
            if "pico" in record:
                add(name + ".log", record["pico"])
            filename = "lin_november" if name == "november" else name
            (out / (filename + ".svg")).write_text(trace(frame))


if __name__ == "__main__":
    publish(Path(sys.argv[1]))
