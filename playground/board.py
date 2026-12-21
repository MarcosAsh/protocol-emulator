# SPDX-License-Identifier: Apache-2.0
"""Pair the saved load decisions with the Pico's RESULT lines."""

import hashlib
import json
import sys
from pathlib import Path


def checked_data(board, sweep):
    files = ("board.log", "verdicts.tsv", "ledger.txt")
    lines = (board / "SHA256SUMS").read_text().splitlines()
    sums = {name: digest for digest, name in (line.split() for line in lines)}
    for name in files:
        if hashlib.sha256((board / name).read_bytes()).hexdigest() != sums[name]:
            raise ValueError(f"{name} differs from the recording")
    ledger = dict(s.split(": ", 1) for s in (board / "ledger.txt").read_text().splitlines())
    logged = {}
    for n, line in enumerate((board / "board.log").read_text().splitlines(), 1):
        row = sweep.parse(line)
        if row:
            fields = line.split()
            if fields[3] != row["board"] or " ".join(fields) != line:
                raise ValueError(f"unexpected board log format at line {n}")
            key = row["firmware"], row["k"]
            if key in logged:
                raise ValueError(f"duplicate board result {key}")
            logged[key] = n, line, row

    programs = {}
    verdicts = sweep.read_verdicts((board / "verdicts.tsv").read_text())
    for n, v in enumerate(verdicts, 1):
        name, k = v["firmware"], v["k"]
        line_no, text, row = logged.pop((name, k))
        pc, slack = v["wait_pc"], v["slack"]
        p = programs.setdefault(name, {"pc": pc, "slack": slack, "rows": []})
        if k != len(p["rows"]) or (pc, slack) != (p["pc"], p["slack"]):
            raise ValueError(f"unexpected variant {name} {k}")
        decision = v["chip_model"]
        if row["board"] == "ran":
            ok = (decision == "accepted" and row["exact"] > 0
                  and not any(row[key] for key in ("within", "out", "fault0", "fault1")))
        else:
            ok = (decision == "refused: pc %d: in time" % row["chip_pc"]
                  and row["chip_reason"] == 0 and row["stays_halted"])
        if not (ok and (k <= slack) == v["accepted"] == (decision == "accepted")):
            raise ValueError(f"load check or timing mismatch for {name} {k}")
        # Keep the original text so a visitor can check the line on GitHub.
        p["rows"].append([n, decision, line_no, text])
    if logged or not programs or any(len(p["rows"]) != p["slack"] + 4 for p in programs.values()):
        raise ValueError("the recording does not cover the whole sweep")
    return {"programs": programs, "image": ledger["bitstream_sha256"], "date": ledger["time"][:10]}


def can_bytes(path):
    results = []
    for line in path.read_text().splitlines():
        byte, misses = line.split()
        if int(byte, 16) != len(results) or misses not in ("0000", "0111", "0011", "0001"):
            raise ValueError(f"unexpected model result for 0x{byte}")
        results.append(misses)
    if len(results) != 256 or results[0x61] != "0000" or results[0x65] != "0000" or results[0x64] != "0111":
        raise ValueError("the CAN example no longer matches the cycle model")
    return results


if __name__ == "__main__":
    template, driver, folder, model = map(Path, sys.argv[1:])
    sys.path.insert(0, str(driver.parent))
    import kernel_vs_board

    records = checked_data(folder, kernel_vs_board)
    records["can"] = can_bytes(model)
    data = json.dumps(records, separators=(",", ":")).replace("<", "\\u003c")
    print(template.read_text().replace("BOARD_RECORDS", data), end="")
