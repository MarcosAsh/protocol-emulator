# SPDX-License-Identifier: Apache-2.0
# Writes a results table from GitHub Actions: each claim, the job that checks it, its last
# green run on main, the weakened copies that had to fail, and the time taken. It reads the
# job logs, so it can only report what CI printed. A cancelled run is never cited, and a
# claim whose job is gone from CI's newest runs is not verified. Needs gh, logged in.
import argparse
import html
import json
import re
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from functools import cache
from pathlib import Path

REPO = None
# how far back on main each workflow is searched for a green run, and how many of its newest
# runs must still have a claim's job
RUNS = 300
CURRENT = 5

STAMP = re.compile(r"^\ufeff?(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)\.\d+Z (.*)$")
SBY_LINE = re.compile(r"^SBY +[\d:]+ \[([A-Za-z0-9_]+)\] (.*)$")
SBY_DONE = re.compile(r"^DONE \((\w+), rc=(\d+)\)")
ABC_GREP = re.compile(r"^grep 'Status = ([01]) ' (\w+)/")
ABC_STATUS = re.compile(r"^Status = ([01]) ")
WITNESS = re.compile(r"^(\w+): (\w+) (verified|fails)$")
SYNC_RUN = re.compile(r"^cd sync_\w+ && if \[ -z '(.*?)' \]")
COCOTB = re.compile(r"\*\* TESTS=(\d+) PASS=(\d+) FAIL=(\d+)")
DECODE = re.compile(r"^(PASS|XFAIL|TOOTH|FAIL|MISSED) \w+: ")
BOARD_LINE = re.compile(r"^(PASS|PARTIAL|TOOTH|FAIL|MISSED) (\w+): (.*)$")
ROOT = Path(__file__).resolve().parent.parent


def gh(*args):
    # the API occasionally drops a request under parallel load, so retry before giving up
    for attempt in range(4):
        done = subprocess.run(["gh", *args], capture_output=True, text=True)
        if done.returncode == 0:
            return done.stdout
        time.sleep(2 ** attempt)
    sys.exit(f"gh {' '.join(args)}: {done.stderr.strip()}")


def when(stamp):
    return datetime.fromisoformat(stamp.replace("Z", "+00:00"))


@cache
def workflow_path(name):
    out = gh("api", f"repos/{REPO}/actions/workflows", "--paginate", "--jq", ".workflows[]")
    found = [json.loads(line) for line in out.splitlines() if line]
    return next(w["path"].split("/")[-1] for w in found if w["name"] == name)


PAGE = 100


@cache
def run_page(workflow, page):
    # the API sometimes returns an empty first page, so ask again before believing it
    for attempt in range(4 if page == 1 else 1):
        out = gh("api", f"repos/{REPO}/actions/workflows/{workflow_path(workflow)}/runs"
                 f"?branch=main&status=completed&per_page={PAGE}&page={page}",
                 "--jq", ".workflow_runs[]")
        found = [json.loads(line) for line in out.splitlines() if line]
        if found:
            break
        time.sleep(2 ** attempt)
    return [{"databaseId": r["id"], "conclusion": r["conclusion"], "createdAt": r["created_at"],
             "headSha": r["head_sha"], "url": r["html_url"]} for r in found]


def runs(workflow):
    """The completed runs of workflow on main, newest first, at most RUNS of them, fetched a
    page at a time as they are asked for."""
    for page in range(1, (RUNS + PAGE - 1) // PAGE + 1):
        found = run_page(workflow, page)
        yield from found[:RUNS - (page - 1) * PAGE]
        if len(found) < PAGE:
            return


@cache
def jobs(run_id):
    # a page of 100 gets a 502 on a run with over a hundred jobs
    out = gh("api", f"repos/{REPO}/actions/runs/{run_id}/jobs?per_page=50", "--paginate",
             "--jq", ".jobs[]")
    return [json.loads(line) for line in out.splitlines() if line]


@cache
def raw_flags():
    # newer gh rejects a response containing escape codes (colored logs) without this flag
    return [f for f in ["--allow-escape-sequences"] if f in gh("api", "--help")]


@cache
def log(job_id):
    """(time, text) for each line of the job's log."""
    lines = []
    for raw in gh("api", *raw_flags(), f"repos/{REPO}/actions/jobs/{job_id}/logs").splitlines():
        m = STAMP.match(raw)
        if m:
            lines.append((datetime.fromisoformat(m[1] + "+00:00"), m[2]))
    return lines


def step_lines(job, step):
    if step is None:
        return log(job["id"])
    s = next(s for s in job["steps"] if s["name"] == step)
    start, end = when(s["started_at"]), when(s["completed_at"])
    return [(t, text) for t, text in log(job["id"]) if start <= t.replace(microsecond=0) <= end]


def seconds(job, step=None):
    if step is None:
        return (when(job["completed_at"]) - when(job["started_at"])).total_seconds()
    s = next(s for s in job["steps"] if s["name"] == step)
    return (when(s["completed_at"]) - when(s["started_at"])).total_seconds()


def span(intervals):
    """Wall time covered by the intervals, which can overlap."""
    total, reach = 0.0, None
    for start, end in sorted(intervals):
        if reach is None or start > reach:
            total += (end - start).total_seconds()
            reach = end
        elif end > reach:
            total += (end - reach).total_seconds()
            reach = end
    return total


def joined(*notes):
    """The notes, each once, in order."""
    return "; ".join(dict.fromkeys(n for n in notes if n))


class Result:
    """What a claim's logs show. unknown counts teeth that only went unproved, counts holds
    numbers summed over jobs by the note they fill, and absent names passes the log lacks."""
    def __init__(self, passes=0, teeth=0, wrong=0, time=None, note="", teeth_note="",
                 covers=0, unknown=0, counts=None, absent=()):
        self.passes, self.teeth, self.wrong, self.time, self.note = passes, teeth, wrong, time, note
        self.teeth_note, self.covers, self.unknown = teeth_note, covers, unknown
        self.counts, self.absent = counts or {}, list(absent)

    def __add__(self, other):
        time = None if self.time is None or other.time is None else self.time + other.time
        counts = dict(self.counts)
        for fmt, values in other.counts.items():
            counts[fmt] = [a + b for a, b in zip(counts[fmt], values)] if fmt in counts else values
        return Result(self.passes + other.passes, self.teeth + other.teeth,
                      self.wrong + other.wrong, time, joined(self.note, other.note),
                      joined(self.teeth_note, other.teeth_note), self.covers + other.covers,
                      self.unknown + other.unknown, counts, self.absent + other.absent)

    def notes(self):
        return joined(self.note, *(fmt.format(*v) for fmt, v in self.counts.items()))


def sby(*prefixes):
    """SymbiYosys tasks by name. A pass is a proof, or a cover if the task's name says so. A
    FAIL or UNKNOWN with rc 0 is a tooth its .sby expects to fail, and anything else is
    wrong."""
    def read(lines):
        first, done = {}, {}
        for t, text in lines:
            m = SBY_LINE.match(text)
            if not m or not m[1].startswith(prefixes):
                continue
            first.setdefault(m[1], t)
            d = SBY_DONE.match(m[2])
            if d:
                done[m[1]] = (t, d[1], d[2])
        r = Result(time=span((first[task], t) for task, (t, _, _) in done.items()))
        for task, (_, status, rc) in done.items():
            if status == "PASS" and rc == "0" and "cover" in task:
                r.covers += 1
            elif status == "PASS" and rc == "0":
                r.passes += 1
            elif status in ("FAIL", "UNKNOWN") and rc == "0":
                r.teeth += 1
                r.unknown += status == "UNKNOWN"
            else:
                r.wrong += 1
        return r
    return read


def abc(*prefixes, controls=()):
    """ABC's dprove through the Makefile's greps. A directory with any 'Status = 0' is a
    refuted mutant, and one with only 'Status = 1' is a proof unless controls names it.
    The grep must print that status."""
    def read(lines):
        status, touched = {}, []
        for i, (t, text) in enumerate(lines):
            if re.match(r"^(rm -rf|grep 'Status) .*\b(" + "|".join(prefixes) + ")", text):
                touched.append(t)
            m = ABC_GREP.match(text)
            if not m or not m[2].startswith(prefixes):
                continue
            printed = i + 1 < len(lines) and ABC_STATUS.match(lines[i + 1][1])
            ok = printed and printed[1] == m[1]
            status.setdefault(m[2], []).append(m[1] if ok else "wrong")
        r = Result(time=span([(min(touched), max(touched))]) if touched else None)
        for name, seen in status.items():
            if "wrong" in seen:
                r.wrong += 1
            elif name in controls:
                continue
            elif "0" in seen:
                r.teeth += 1
            else:
                r.passes += 1
        return r
    return read


def sync(lines):
    """formal/sync/check.tcl runs through the Makefile, which echoes each run's FAILS.
    Empty means the check, and a name is a mutant that must fail there."""
    r, touched = Result(), []
    for i, (t, text) in enumerate(lines):
        m = SYNC_RUN.match(text)
        if m:
            touched += [t, lines[min(i + 1, len(lines) - 1)][0]]
            if m[1]:
                r.teeth += 1
            else:
                r.passes += 1
    r.time = span([(min(touched), max(touched))]) if touched else None
    return r


def witness(lines):
    """Witnesses whose every Certifaiger check cake_lpr verified, and weakened models whose
    witness it rejected, each counted once however many checks it took."""
    verified, failed = set(), set()
    for _, text in lines:
        m = WITNESS.match(text)
        if m:
            (verified if m[3] == "verified" else failed).add(m[1])
    return Result(passes=len(verified - failed), teeth=len(failed - verified))


def cocotb(lines):
    r = Result()
    for _, text in lines:
        m = COCOTB.search(text)
        if m:
            r.passes += int(m[2])
            r.wrong += int(m[3])
    return r


def rtl_tests(lines):
    # The replay job runs the carrier test in a separate simulation afterwards.
    end = next((i for i, (_, line) in enumerate(lines)
                if "COCOTB_RESULTS_FILE=results_carrier_check.xml" in line), len(lines))
    result = cocotb(lines[:end])
    if not result.passes:
        result.absent.append("RTL test summary")
    return result


def decoded(lines):
    """demo/decode.py's verdicts. A refused tooth counts as a tooth, and a fail or miss is wrong."""
    r = Result()
    for _, text in lines:
        m = DECODE.match(text)
        if m and m[1] in ("PASS", "XFAIL"):
            r.passes += 1
        elif m and m[1] == "TOOTH":
            r.teeth += 1
        elif m:
            r.wrong += 1
    return r


def summed(pattern, fmt):
    """The integers of the first line matching pattern, added up over the claim's jobs."""
    def read(lines):
        found = next((m for m in (re.search(pattern, text) for _, text in lines) if m), None)
        return Result(counts={fmt: [int(g) for g in found.groups()]} if found else {})
    return read


def board(names, single=False):
    """demo/witness.py check's verdicts on the test/board directories names gives. A PASS is
    a pass, a PARTIAL a pass named in the note, a refused tooth a tooth, and a fail or a tooth
    that passed is wrong. Each name must have a PASS or PARTIAL. With single, the note is the
    one line's own words."""
    def read(lines):
        r, passed, partial, bitstreams = Result(), {}, [], []
        for _, text in lines:
            m = BOARD_LINE.match(text)
            if not m or m[2] not in names:
                continue
            if m[1] in ("PASS", "PARTIAL"):
                if m[1] == "PARTIAL" and m[2] not in partial:
                    partial.append(m[2])
                passed[m[2]] = m[3]
                bitstreams += re.findall(r"bitstream ([0-9a-f]{16})", m[3])
            elif m[1] == "TOOTH":
                r.teeth += 1
            else:
                r.wrong += 1
        r.passes = len(passed)
        r.absent = [n for n in names if n not in passed]
        if single and passed:
            r.note = next(iter(passed.values()))
        elif bitstreams and len(set(bitstreams)) == 1 and len(bitstreams) == len(names):
            r.note = f"all on bitstream {bitstreams[0]}"
        if partial and not single:
            r.note = "; ".join(filter(None, [r.note, "partial: " + ", ".join(partial)]))
        return r
    return read


def matching(pattern, fmt):
    """A note from the last line matching pattern, formatted with its groups."""
    def read(lines):
        found = [re.search(pattern, text) for _, text in lines]
        found = [m for m in found if m]
        return Result(note=fmt.format(*found[-1].groups()) if found else "")
    return read


def both(*readers):
    def read(lines):
        results = [f(lines) for f in readers]
        r = results[0]
        for other in results[1:]:
            r = r + other
            r.time = results[0].time
        return r
    return read


def green(lines):
    return Result()


def mutation(lines):
    """The score job's report: the scope from its env, then the output of test/mutate.py --report."""
    texts = [t for _, t in lines]
    killed = [m for m in (re.search(r"total: killed (\d+) of (\d+) valid mutants", t) for t in texts) if m]
    scope = [m[1] for m in (re.match(r"\s*SCOPE: (\w+)", t) for t in texts) if m]
    refused = sum(1 for t in texts if re.match(r"survived: .*: NOT ALLOWED$", t))
    if not killed:
        return Result()
    k, n = int(killed[-1][1]), int(killed[-1][2])
    return Result(wrong=refused,
                  teeth_note=f"{k} of {n} mutants killed; of the {n - k} survivors "
                  f"{n - k - refused} allowed with a reason, {refused} not"
                  + (f"; {scope[-1]} scope" if scope else ""))


def engine_scope(found):
    """True if a shard skipped the proof tools (every scope except engine installs them)."""
    shards = [j for j in found if j["name"].startswith("mutate (")]
    return any(s["name"] == "Install OSS CAD Suite" and s["conclusion"] == "skipped"
               for j in shards for s in j["steps"])


def split(lines):
    counts = dict(re.findall(r"\(\(verdict (\w+)\) \(count (\d+)\)\)", "\n".join(t for _, t in lines)))
    return Result(note=", ".join(f"{v} {c}" for v, c in counts.items()))


# Each claim's status word, once a green run on main logs its check (until then, the last status).
STATUSES = {
    "proved for all time": "a proof over every state, input or program it names, with no "
    "bound on time: induction, PDR, or an UNSAT checked by cake_lpr",
    "proved to depth N": "a bounded proof: every run of N steps from the clear, nothing "
    "past it",
    "checked": "a structural check of every cell of a netlist, or Tiny Tapeout's precheck",
    "tested": "many runs, mutants or variants, not all of them",
    "simulated": "cocotb tests and recorded pin traces on a design in simulation",
    "on the board": "a run of the chip's Verilog on an Icepi Zero, recorded in test/board. "
    "CI decodes each capture again and checks its hashes, the bytes sent and the timing "
    "windows, and that each tooth is refused. CI can't rerun the board",
    "not verified": "no green run on main shows the check, or its log shows no pass",
}


FORMAL = ROOT / "formal"


def depth(sby_file, task):
    """The status of a bounded proof, at the depth formal/sby_file gives task."""
    found = re.search(rf"^{task}: depth (\d+)$", (FORMAL / sby_file).read_text(), re.M)
    return f"proved to depth {found[1]}"


def status_word(status):
    return "proved to depth N" if status.startswith("proved to depth") else status


class Claim:
    def __init__(self, text, workflow, job, target, read, step=None, teeth_note="",
                 status="proved for all time", reads=lambda job: True,
                 accept=lambda found: True):
        self.text, self.workflow, self.job, self.target = text, workflow, job, target
        self.read, self.step, self.teeth_note, self.status = read, step, teeth_note, status
        # reads picks the jobs whose logs hold the check (the rest only have to be green);
        # accept says whether a run with these jobs counts as the claim's
        self.reads, self.accept = reads, accept

    def jobs_of(self, run):
        found = [j for j in jobs(run["databaseId"]) if self.job(j["name"])]
        if self.step:
            found = [j for j in found if any(s["name"] == self.step for s in j["steps"])]
        return found

    def ok(self, found):
        if not found:
            return False
        if self.step:
            return all(s["conclusion"] == "success"
                       for j in found for s in j["steps"] if s["name"] == self.step)
        return all(j["conclusion"] == "success" for j in found)

    def current(self):
        """Whether one of the workflow's CURRENT newest runs with any jobs still has the job,
        green or not, skipped included."""
        seen = 0
        for run in runs(self.workflow):
            names = [j["name"] for j in jobs(run["databaseId"])]
            if names:
                if any(self.job(n) for n in names):
                    return True
                seen += 1
                if seen == CURRENT:
                    return False
        return False

    def evaluate(self):
        """The last run on main, not cancelled, where every matching job (or step) is green.
        If there is none, the last such run that has the job at all. Nothing if CI's newest
        runs no longer have the job."""
        if not self.current():
            return None, None, False
        latest = None
        for run in runs(self.workflow):
            if run["conclusion"] == "cancelled":
                continue
            found = self.jobs_of(run)
            if found and latest is None:
                latest = (run, found)
            if self.ok(found) and self.accept(found):
                return run, found, True
        return (*latest, False) if latest else (None, [], False)


def exactly(name):
    return lambda job: job == name


def matrix(name, keep=lambda value: True):
    pattern = re.compile(rf"^{re.escape(name)} \((.*)\)$")
    return lambda job: bool(pattern.match(job)) and keep(pattern.match(job)[1])


def plain_certificate(value):
    return value not in ("stamped", "data") and not value.startswith("data_")


def data_certificate(value):
    return value == "data" or value.startswith("data_")


TESTED = "the mutation row"


def spec_ids(tsv):
    """The protocol ids a demo/*_specs.tsv lists, as test/board names their runs. The library's
    swd entered after the seal, so the held-out SWD run is swd_blind."""
    ids = [line.split("\t")[0] for line in (ROOT / tsv).read_text().splitlines()
           if line and not line.startswith("#")]
    return [{"swd": "swd_blind"}.get(i, i.replace("-", "_")) for i in ids]


BOARD = sorted(p.parent.name for p in (ROOT / "test/board").glob("*/witness.json"))
HELD_OUT = spec_ids("demo/heldout_specs.tsv")
LEARNED = [n for n in BOARD if n.startswith("learn_")]

BOARD_RUNS = Claim(
    "Every run committed in test/board: its hashes, sigrok's decode, the bytes sent "
    "and the timing windows check again, and each tooth is refused", "ocaml",
    exactly("decode"), "demo/witness.py check test/board/*/", board(BOARD),
    step="Board witnesses", status="on the board")

CLAIMS = [
    ("The theorem", [
        Claim("For any program, and any table of intervals the kernel accepts, the core never "
              "misses a deadline: step lemma and kernel check in one run",
              "ocaml", exactly("phase_table"), "phase_table_proof", sby("phase_table_")),
        Claim("The same for rows that also bound the phase less a multiple of the loop "
              "counter, with the kernel's check of one step proved per opcode",
              "ocaml", exactly("phase_table_affine"), "phase_table_affine_proof",
              sby("row_step_", "phase_table_affine_")),
        Claim("For any program, the core moves between entries as the kernel's step says, "
              "and a deadline wait entered in time never faults (k-induction on the RTL). "
              "A timer that stops at its top instead of wrapping has to fail it",
              "ocaml", lambda job: job in ("test", "saturating"), "phase_step saturating_proof",
              sby("phase_step_"), step="Prove"),
        Claim("For any program and any table of intervals the kernel accepts with a spacing, "
              "each counted edge of a watched pair is spaced (no Manchester or line code)", "ocaml",
              matrix("phase_spacing"), "phase_spacing_part", sby("pair_step_", "phase_spacing_")),
        Claim("Inside the two-engine chip, each engine running a table the kernel accepts never "
              "misses a deadline, and each edge it drives comes the cycle after an entry inside "
              "its row, or is the release when it faults", "ocaml",
              exactly("fail_safe_table"), "fail_safe_table_proof", sby("fail_safe_table_")),
        Claim("An accepted table is closed under the kernel's step, over every instruction "
              "word and row; every UNSAT is cadical's, checked by cake_lpr",
              "ocaml", exactly("test"), "dune build @runtest", green, step="Run tests",
              teeth_note="expect tests: a proof with one line corrupted is refused"),
        Claim("The kernel's Verilog, which the RTL proofs read, equals the gates its SAT "
              "proofs build", "ocaml", exactly("test"), "kernel_equiv",
              abc("kernel_equiv_"), step="Prove"),
        Claim("Seven of the k-inductions each have a Certifaiger witness, every check of it an "
              "UNSAT that cake_lpr verifies", "ocaml", matrix("witness"), "witness_proof",
              witness),
        Claim("Across one-field variants of the library, no firmware the kernel accepts "
              "misses a deadline in a run", "reject split", exactly("total"), "split.exe",
              split, status="tested"),
    ]),
    ("The chip's own check", [
        Claim("A start reaches an engine only while it is certified, and it is certified only "
              "by an accepted walk that began after the last program, configuration or line "
              "table write to it, on the chip as built", "ocaml", exactly("test"), "gate",
              sby("gate_"), step="Prove"),
        Claim("An accepted walk checked every pc against the rows at its successor and its "
              "target", "ocaml", exactly("test"), "certify", sby("certify_"), step="Prove"),
        Claim("The walk always ends, with the verdict, reject pc and reason of "
              "src/load_check.ml's model", "ocaml", exactly("complete"), "complete_proof",
              sby("complete_")),
    ]),
    ("Lemmas on the RTL", [
        Claim("The pins change only the cycle after an entry that writes them",
              "ocaml", exactly("test"), "edge_step", sby("edge_step_"), step="Prove"),
        Claim("A pin wait releases, and a jump on the pin goes, by the sample of its own cycle",
              "ocaml", exactly("test"), "event_step", sby("event_step_"), step="Prove"),
        Claim("A pin outside an engine's footprint keeps 0 from the clear",
              "ocaml", exactly("test"), "frame_step", sby("frame_step_"), step="Prove"),
        Claim("Two engines with disjoint footprints drive and read their pads as they would "
              "alone", "ocaml", exactly("test"), "chip_frame", sby("chip_frame_"), step="Prove"),
        Claim("Engine 0's pins and host reads are the same whatever engine 1 is given, under "
              "the premises formal/isolation.sv lists", "ocaml", exactly("test"),
              "isolation_proof", sby("isolation_"), step="Prove"),
        Claim("A faulted engine drives no pin from the edge its fault shows, halts within two "
              "edges and stays halted until the next clear, with each engine's configuration "
              "fixed", "ocaml", exactly("test"), "fail_safe", sby("fail_safe_"), step="Prove"),
        Claim("What out, mov, in, push and pull write is the ISA's function of the shift "
              "registers", "ocaml", exactly("test"), "value_step", sby("value_step_"),
              step="Prove"),
        Claim("Each out sends the bits of the last pulled word that the osr count names",
              "ocaml", exactly("test"), "data_step", sby("data_step_"), step="Prove"),
        Claim("Issue timing depends on nothing but the delay field",
              "ocaml", exactly("test"), "issue_timing", sby("issue_timing_"), step="Prove"),
        Claim("When and how the host talks reaches the pins only through the program's own "
              "fifo waits and tests, or a fault", "ocaml", exactly("test"),
              "host_timing late_host", sby("host_timing_", "late_host_"), step="Prove"),
        Claim("The fifos keep their order", "ocaml", exactly("test"), "fifo_order",
              sby("fifo_order_"), step="Prove"),
    ]),
    ("Receivers", [
        Claim("The USB receiver writes any one packet to the data memory as it was sent, at "
              "any sampling phase and exactly 8 samples a bit: data up to 8 bytes with its "
              "CRC-16, a token with its CRC-5, or a handshake", "ocaml", exactly("test"),
              "usb_roundtrip_proof", sby("usb_roundtrip_"), step="Prove"),
        Claim("USB's bit stuffing sends any stream of up to 96 bits with a 0 after six 1s, and "
              "otherwise each bit once and in order", "ocaml", exactly("test"),
              "line_stuff_proof", sby("line_stuff_"), step="Prove",
              status=depth("line_stuff.sby", "prove")),
        Claim("The 10BASE-T receiver writes any one frame as it was sent, with its FCS verdict, "
              "at 40 and 50 MHz, at any sampling phase, with drift and jitter",
              "ocaml", exactly("test"), "frame_roundtrip_proof", sby("frame_roundtrip_"),
              step="Prove"),
    ]),
    ("Per-firmware proofs", [
        Claim("Each library firmware's certificate holds for all time, by induction, under "
              "the assumptions test/test_certified.ml lists",
              "ocaml", matrix("inductive_certificate", plain_certificate), "inductive_proof",
              sby("certificate_")),
        Claim("For the five transmitters that pull by hand, the pins show the right bit of "
              "the right host word", "ocaml",
              matrix("inductive_certificate", data_certificate), "data_proof",
              sby("certificate_data_")),
        Claim("Each uart_tx_stamped frame carries the low 16 bits of the cycle its start bit "
              "showed on the pin",
              "ocaml", matrix("inductive_certificate", lambda v: v == "stamped"),
              "stamped_proof", sby("certificate_stamped_")),
        Claim("uart_tx on engine 0 to uart_rx on engine 1 over an on-chip wire, 10 cycles a "
              "bit: engine 1 pushes the low byte of each word engine 0 pulled, once a frame",
              "ocaml", exactly("link"), "link_proof", sby("link_")),
        Claim("The UART to SPI bridge on both engines: each frame on IN0 reaches SCK and MOSI, "
              "every edge a fixed number of steps after its stop bit", "ocaml", exactly("link"),
              "bridge_proof", sby("bridge_")),
        Claim("hardcaml_hobby_boards' Uart.Tx, compiled to firmware, drives the core's pin as "
              "the circuit drives its line, 4 cycles later, at 4 clocks a bit, for bytes at "
              "least 4 cycles after ready", "ocaml", exactly("test"), "fsm_miter_proof",
              sby("fsm_miter_"), step="Prove"),
        Claim("Self_check.checker, for one set of edges on pin 0, rows at 0, on one engine "
              "with a private data memory, its program and rows as ROMs and the host idle: no "
              "irq, no halt and none of its own deadlines missed until the line leaves its "
              "rows", "ocaml", exactly("self_check"), "self_check_clean_proof",
              sby("self_check_clean_"), step="Prove"),
        Claim("Self_check.checker's irq only after a break and by the contract's deadline, "
              "for 116 cycles from the clear, which reach the first frame's deadline only if "
              "the first fall comes by about cycle 22", "ocaml", exactly("self_check"),
              "self_check_proof",
              sby(*(f"self_check_{t}" for t in ["bmc", "cover", "stamp", "least", "silent",
                                                "slow"])),
              step="Prove", status=depth("self_check.sby", "bmc")),
    ]),
    ("From RTL to silicon", [
        Claim("The flop program memory equals IHP's model of the 512x16 SRAM, step for step "
              "from any contents", "ocaml", exactly("test"), "sram_equiv",
              abc("sram_equiv_", controls=["sram_equiv_zero"]), step="Prove"),
        Claim("Power-up is deterministic: two copies of the chip from any two states of their "
              "flops and fifos, with the same words in their SRAMs, reset at the first edge "
              "and given the same pins, drive the same pins", "ocaml", exactly("test"),
              "powerup", sby("powerup_"), step="Prove"),
        Claim("The hardened netlist equals the RTL for all time from all flops 0",
              "gds", exactly("netlist_equiv"),
              "netlist_equiv netlist_equiv_teeth",
              both(abc("netlist_equiv_"),
                   matching(r"netlist: (\d+) logic cells", "{} logic cells compared")),
              step="Prove the netlist equal to the RTL, and fail on five mutants"),
        Claim("The same from any state, once reset", "gds", exactly("netlist_equiv"),
              "netlist_anystate netlist_anystate_teeth",
              abc("netlist_equiv_run", "netlist_anystate_"),
              step="Prove the netlist from any state equal to the RTL after reset, and fail on "
              "two mutants"),
        Claim("One clock, and every other pin read by one two-flop synchroniser, on the RTL",
              "ocaml", exactly("test"), "sync_rtl sync_rtl_teeth", sync, step="Prove",
              status="checked"),
        Claim("The same on the hardened netlist", "gds", exactly("netlist_equiv"),
              "sync_gate sync_gate_teeth", sync,
              step="Check one clock and a two-flop synchroniser on every pin, and fail on "
              "five mutants", status="checked"),
        Claim("The hardened design passes Tiny Tapeout's precheck", "gds",
              exactly("precheck"), "tt-gds-action/precheck", green,
              teeth_note="none, a check", status="checked"),
        Claim("Yosys's ECP5 netlist of each bitstream the bench loads, at 48 and 40 MHz, "
              "equals the RTL, from all flops 0 and from the configured state", "ocaml",
              matrix("icepi_equiv"), "make -C icepi equiv; icepi_equiv_teeth",
              abc("icepi_equiv_")),
    ]),
    ("Tests", [
        Claim("The cocotb tests and recorded pin traces pass on the RTL", "test",
              lambda job: job in ("test", "replay"), "make -C test; make replay", rtl_tests,
              accept=lambda found: {j["name"] for j in found} == {"test", "replay"},
              teeth_note=TESTED,
              status="simulated"),
        Claim("The same on the hardened gate-level netlist", "gds",
              lambda job: job == "gl_test" or job.startswith("gl_replay ("),
              "tt-gds-action/gl_test; make replay GATES=yes", cocotb, teeth_note=TESTED,
              status="simulated"),
        Claim("The same again with the router's delays, at the slow, typical and fast corners",
              "gds", matrix("gl_sdf"), "make -C test sdf_slow sdf_typ sdf_fast", cocotb,
              teeth_note=TESTED, status="simulated"),
        Claim("The same on the Icepi Zero's ECP5 netlist, timing met at 48 MHz", "ocaml",
              matrix("fpga"), "make -C icepi; make ICEPI=yes; make replay ICEPI=yes",
              both(cocotb, matching(r"Max frequency for clock [^:]*: ([\d.]+) MHz",
                                    "{} MHz routed")),
              step="Build for the Icepi Zero and simulate the netlist", teeth_note=TESTED,
              status="simulated"),
        Claim("sigrok's decoders read the gate-level netlist's outputs as they read the RTL's",
              "gds", matrix("gl_replay"), "demo/decode.py on the gate level's traces",
              both(decoded, summed(r"^sigrok on the gate-level netlist: (\d+) of (\d+) ",
                                   "{} of {} protocols")),
              step="Decode the gate level's traces with sigrok", status="simulated"),
        Claim("Every textual mutant of the engine, decoder, pins and host port is killed by "
              "the tests, or allowed with a reason", "mutation",
              lambda job: job == "score" or job.startswith("mutate ("),
              "test/mutate.py", mutation, status="tested", reads=exactly("score"),
              accept=engine_scope),
    ]),
    ("On the board", [
        BOARD_RUNS,
        Claim("The eight sealed held-out protocols, written blind from their specs, on the "
              "board (LIN only in part, see docs/flexibility.md)", "ocaml",
              exactly("decode"), "demo/witness.py check test/board/*/", board(HELD_OUT),
              step="Board witnesses", status="on the board"),
        Claim("Delay variants of the swept firmware through the chip's own check: none it "
              "accepted ran late, none it refused started, and each verdict is its model's",
              "ocaml", exactly("decode"),
              "demo/witness.py check test/board/kernel_vs_board", board(["kernel_vs_board"],
                                                                        single=True),
              step="Board witnesses", status="on the board"),
        Claim("A fault lets go of the pins and halts the engine while the other runs on",
              "ocaml", exactly("decode"), "demo/witness.py check test/board/fault_release",
              board(["fault_release"], single=True), step="Board witnesses",
              status="on the board"),
        Claim("The chip records a transmitter it was not told about, and firmware learned from "
              "that sends a message never recorded, which sigrok reads", "ocaml",
              exactly("decode"), "demo/witness.py check test/board/learn_*",
              board(LEARNED), step="Board witnesses", status="on the board"),
    ]),
]

METRICS = re.compile(r"^commit,date,(.*)$")


def minutes(s):
    if s is None:
        return ""
    s = int(round(s))
    if s >= 3600:
        return f"{s // 3600} h {s % 3600 // 60:02d} min"
    return f"{s // 60} min {s % 60:02d} s" if s >= 60 else f"{s} s"


NOW = datetime.now(timezone.utc)


def age(run):
    """How old the run is, when that is a week or more."""
    days = (NOW - when(run["createdAt"])).days
    return f"{days} days old" if days >= 7 else ""


@cache
def rtl_changed(sha):
    """Whether src/protocol_emulator.v differs between sha and this checkout, or None when
    git can't tell (a shallow clone, say)."""
    done = subprocess.run(["git", "-C", str(ROOT), "diff", "--quiet", sha, "HEAD", "--",
                           "src/protocol_emulator.v"], capture_output=True)
    return {0: False, 1: True}.get(done.returncode)


def staleness(run):
    """The run's age and whether the chip changed since, where worth saying."""
    return joined(age(run), "the chip's Verilog has changed since" if rtl_changed(run["headSha"])
                  else "")


def run_cell(run, good):
    if run is None:
        return "no run on main"
    date = run["createdAt"][:10]
    mark = "" if good else " **(not green)**"
    stale = f" **({staleness(run)})**" if staleness(run) else ""
    return f"[{run['databaseId']}]({run['url']}) {date} `{run['headSha'][:7]}`{mark}{stale}"


class Row:
    """What CI shows for one claim. missing is set when its green run logged no pass, or
    lacks a pass the claim names."""
    def __init__(self, claim, run=None, good=False, where="", result=None, teeth="",
                 missing=False):
        result = result or Result()
        self.claim, self.run, self.good, self.where = claim, run, good, where
        self.passes, self.covers, self.wrong = result.passes, result.covers, result.wrong
        self.note, self.absent, self.time = result.notes(), result.absent, result.time
        self.teeth, self.missing = teeth, missing

    def evidence(self, passed=""):
        """The passes, covers, failures and notes. passed is appended to the count of passes."""
        if self.claim.status == "on the board":
            passed = " rechecked"
        counts = [f"{self.passes}{passed}"] if self.passes else []
        counts += [f"{self.covers} cover{'s' * (self.covers > 1)} reached"] if self.covers else []
        counts += [f"{self.wrong} failed"] if self.wrong else []
        absent = f"no pass in the log for {', '.join(self.absent)}" if self.absent else ""
        return joined(", ".join(counts), self.note, absent)

    @property
    def status(self):
        shown = self.run and self.good and not self.wrong and not self.missing
        return self.claim.status if shown else "not verified"


def row(claim):
    run, found, good = claim.evaluate()
    if run is None:
        return Row(claim, where="no such job in CI's newest runs" if found is None else "")
    result = Result(time=0.0)
    for job in found:
        if not claim.reads(job["name"]):
            result.time += seconds(job)
            continue
        r = claim.read(step_lines(job, claim.step))
        if r.time is None:
            r.time = seconds(job, claim.step)
        result = result + r
    job_names = sorted({j["name"].split(" (")[0] for j in found})
    where = f"{claim.workflow} / {', '.join(job_names)}"
    if claim.step:
        where += f" / {claim.step}"
    if len(found) > 1:
        where += f" ({len(found)} jobs)"
    # a green job may never have run the check (for example before it was added), so the
    # log has to show a pass, or for mutation and split their tally
    if claim.read is green:
        missing = False
    elif claim.read in (mutation, split):
        missing = not (result.note or result.teeth_note)
    else:
        missing = not result.passes or bool(result.absent)
    if missing:
        result.time = None
    if result.unknown:
        teeth = (f"{result.teeth}: {result.teeth - result.unknown} failed and "
                 f"{result.unknown} could not be proved, as expected")
    elif result.teeth:
        teeth = f"{result.teeth}, all failed as expected"
    else:
        teeth = result.teeth_note or claim.teeth_note or "none in the log"
    return Row(claim, run, good, where, result, teeth, missing)


def markdown_row(r):
    claim = r.claim
    if r.run is None:
        return (f"| {claim.text} | `{claim.target}` ({claim.workflow}) "
                f"| {joined('no run on main', r.where)} | | | |")
    passes = r.evidence() or ("**none in the log**" if r.missing else "")
    return (f"| {claim.text} | `{claim.target}`<br>{r.where} | {run_cell(r.run, r.good)} "
            f"| {passes} | {r.teeth} | {minutes(r.time)} |")


PAGE_STYLE = """
  :root { --bg: #fff; --fg: #1a1a1a; --muted: #666; --code: #f4f4f4; --line: #ddd;
    --ok: #1a7f37; --bad: #c62828; }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) { --bg: #161616; --fg: #e8e8e8; --muted: #9a9a9a;
      --code: #232323; --line: #333; --ok: #57c27a; --bad: #ef6a6a; }
  }
  :root[data-theme="dark"] { --bg: #161616; --fg: #e8e8e8; --muted: #9a9a9a;
    --code: #232323; --line: #333; --ok: #57c27a; --bad: #ef6a6a; }
  body { font: 14px/1.4 system-ui, sans-serif; margin: 0 auto; padding: 16px;
    max-width: 76rem; background: var(--bg); color: var(--fg); }
  a { color: inherit; }
  code { font: 12px/1.4 ui-monospace, monospace; background: var(--code); padding: 0 3px;
    overflow-wrap: anywhere; }
  table { border-collapse: collapse; width: 100%; }
  th, td { text-align: left; vertical-align: top; padding: 6px 8px;
    border-bottom: 1px solid var(--line); }
  thead th { font-weight: 600; white-space: nowrap; }
  tr.section th { padding-top: 20px; font-size: 1.05rem; }
  .status { font-weight: 600; }
  .status, .nowrap { white-space: nowrap; }
  .proved { color: var(--ok); }
  .unverified, .bad { color: var(--bad); }
  .muted, dd { color: var(--muted); }
  .headline { display: flex; flex-wrap: wrap; gap: 8px 32px; margin: 16px 0; }
  .figure { font-size: 1.6rem; font-weight: 600; }
  dl { display: grid; grid-template-columns: max-content 1fr; gap: 2px 16px; }
  dd { margin: 0; }
  /* narrow: each row a card, the roles in the markup keep it a table to a screen reader */
  @media (max-width: 720px) {
    table, tbody, tr, th, td { display: block; }
    thead { position: absolute; width: 1px; height: 1px; overflow: hidden;
      clip-path: inset(50%); }
    tr { border-bottom: 1px solid var(--line); padding: 8px 0; }
    th, td { border: 0; padding: 2px 0; }
    td[data-label]::before { content: attr(data-label) ": "; color: var(--muted); }
    dl { grid-template-columns: 1fr; }
    dd { margin-bottom: 6px; }
  }
"""


def html_row(r):
    e = html.escape
    claim = r.claim
    kind = {"proved for all time": "proved", "not verified": "unverified"}.get(r.status, "")
    passes = r.evidence(" passed") or ("none in the log" if r.missing else "")
    passes = f'<br><span class="muted">{e(passes)}</span>' if passes else ""
    status = f'<span class="status {kind}">{e(r.status)}</span>{passes}'
    if r.run is None:
        where, run, date = e(claim.workflow), e(joined("no run on main", r.where)), ""
    else:
        sha = r.run["headSha"]
        where, date = e(r.where), r.run["createdAt"][:10]
        run = (f'<a href="{e(r.run["url"])}">{r.run["databaseId"]}</a> at <a href='
               f'"https://github.com/{e(REPO)}/commit/{sha}"><code>{sha[:7]}</code></a>')
        if not r.good:
            run += ' <span class="bad">(not green)</span>'
        if staleness(r.run):
            run += f' <span class="bad">({e(staleness(r.run))})</span>'
    nowrap = ' class="nowrap"'
    cells = [("Status", "", status), ("CI job", "", f"<code>{e(claim.target)}</code><br>{where}"),
             ("Last green run", "", run), ("Date", nowrap, date), ("Teeth", "", e(r.teeth)),
             ("Job time", nowrap, minutes(r.time))]
    return (f'<tr role="row"><th scope="row" role="rowheader">{e(claim.text)}</th>'
            + "".join(f'<td role="cell" data-label="{label}"{style}>{text}</td>'
                      for label, style, text in cells)
            + "</tr>")


def headline(rows):
    """The page's top numbers as (label, figure, run), each taken from the rows that hold it."""
    e = html.escape
    by_target = {r.claim.target: r for r in rows.values()}

    def link(r, text):
        if r.run is None:
            return e(text)
        return f'<a href="{e(r.run["url"])}">{e(text)}</a>'

    def shown(r):
        return r.status != "not verified"

    cells = []
    mutants = by_target.get("test/mutate.py")
    found = mutants and re.match(r"(\d+) of (\d+) mutants killed", mutants.teeth)
    if found and shown(mutants):
        cells.append(("Mutants killed", link(mutants, f"{found[1]} of {found[2]}")))
    # the same count, under the same words, as the tally below and the landing page
    proved = [r for r in rows.values() if r.status == "proved for all time"]
    if proved:
        runs = [r.run["databaseId"] for r in proved]
        common = max(set(runs), key=runs.count)
        newest = next(r for r in proved if r.run["databaseId"] == common)
        cells.append(("Claims proved for all time", link(newest, str(len(proved)))))
    netlist = by_target.get("netlist_equiv netlist_equiv_teeth")
    if netlist and shown(netlist):
        cells_of = re.match(r"(\d+) logic cells", netlist.note)
        cells.append(("Netlist equals RTL", link(netlist, f"{cells_of[1]} cells" if cells_of
                                                 else f"{netlist.passes} proofs")))
    for label, target in [("RTL tests", "make -C test; make replay"),
                          ("Gate-level tests", "tt-gds-action/gl_test; make replay GATES=yes"),
                          ("Gate-level tests with the router's delays",
                           "make -C test sdf_slow sdf_typ sdf_fast")]:
        r = by_target.get(target)
        if r and shown(r):
            cells.append((label, link(r, str(r.passes))))
    board_row = rows.get(id(BOARD_RUNS))
    if board_row and shown(board_row):
        cells.append(("Board recordings rechecked", link(board_row, str(board_row.passes))))
    return "".join(f'<div><div class="figure">{figure}</div><div class="muted">{e(label)}'
                   "</div></div>" for label, figure in cells)


def html_page(rows, now):
    """All the claims as one table, for GitHub Pages."""
    e = html.escape
    counts = {}
    for r in rows.values():
        counts[r.status] = counts.get(r.status, 0) + 1
    tally = f"{len(rows)} claims: " + ", ".join(
        f"{n} {status}" for word in STATUSES for status, n in counts.items()
        if status_word(status) == word)
    legend = "\n".join(f"<dt>{e(s)}</dt><dd>{e(m)}</dd>" for s, m in STATUSES.items())
    body = []
    for title, section in CLAIMS:
        body.append('<tbody role="rowgroup"><tr role="row" class="section">'
                    f'<th colspan="7" scope="rowgroup" role="rowheader">{e(title)}</th></tr>')
        body += [html_row(rows[id(claim)]) for claim in section]
        body.append("</tbody>")
    body = "\n".join(body)
    heads = ["Claim", "Status", "CI job", "Last green run", "Date", "Teeth", "Job time"]
    heads = "".join(f'<th scope="col" role="columnheader">{h}</th>' for h in heads)
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>Protocol Emulator Results</title>
<style>{PAGE_STYLE}</style>
</head>
<body>
<p><a href="../">protocol-emulator</a></p>
<h1>Results</h1>
<p class="muted">The claims CI checks, the job that checks each, and its last run on main where
every job behind it was green. Written by <code>test/results.py</code> at {e(now)} from the
job logs, so it shows only what CI printed. Teeth are weakened copies and mutants that have
to fail. Job time adds up jobs that ran in parallel. The assumptions and the tools trusted
are under
<a href="../verification.html#what-is-not-proved">What is not proved</a>. The board runs are
recorded in <code>test/board</code>, and CI checks the recordings again but can't rerun the
board.
<a href="https://github.com/{e(REPO)}">Repository</a>, <a href="../playground/">playground</a>,
<a href="../corpus/">corpus</a>.</p>
<div class="headline">{headline(rows)}</div>
<p id="tally">{e(tally)}.</p>
<table role="table">
<thead role="rowgroup"><tr role="row">{heads}</tr></thead>
{body}
</table>
<h2>Status</h2>
<dl>
{legend}
</dl>
</body>
</html>
"""


def die():
    claim = Claim("", "gds", exactly("gds"), "", green)
    run, found, good = claim.evaluate()
    if run is None:
        return ["No gds run on main."]
    lines = [text for _, text in log(found[0]["id"])]
    header = next((i for i, t in enumerate(lines) if METRICS.match(t)), None)
    if header is None:
        return [f"No metrics in gds run {run_cell(run, good)}."]
    names = lines[header].split(",")
    values = lines[header + 1].split(",")
    out = [f"From gds run {run_cell(run, good)}, `test/check_metrics.py --csv`:", "",
           "| " + " | ".join(names) + " |", "|" + "---|" * len(names),
           "| " + " | ".join(values) + " |"]
    return out


def readme_table(readme):
    """Update the first table in readme with the numbers, runs and dates its sources give,
    leaving the words as the README has them. Prints each change to stderr."""
    import check_docs as docs
    import evidence

    table = next(u for u in re.split(r"\n\s*\n", readme) if u.startswith("|"))
    count, words, bits = docs.sram()
    pins = docs.pinout()
    fresh = {
        "Process": [(r"\d+ x \d+(?= tiles)", docs.tiles())],
        "Clock": [(r"\d+(?= MHz)", docs.clock_mhz())],
        "Cores": [(r"\d+(?= cores)", docs.instances().get("engine")),
                  (r"\d+(?= IHP)", count), (r"\d+ x \d+(?= SRAM)", f"{words} x {bits}")],
        "Pins": [(r"\d+(?= for the host)", pins["host"]), (r"\d+(?= in,)", pins["in"]),
                 (r"\d+(?= out,)", pins["out"]), (r"\d+(?= bidirectional)", pins["bidirectional"]),
                 (r"\d+(?= wires)", docs.isa("num_wires"))],
        "Firmware": [(r"\d+(?= library firmwares)", len(docs.library_firmwares()))],
    }
    if (best := docs.best_gds_run()) and (m := docs.gds_numbers(best)[0]):
        fresh["Hardened"] = [
            (r"[\d,]+(?= standard cells)", f"{int(m['std_cells']):,}"),
            (r"[\d.]+(?=% utilisation)", f"{round(float(m['utilisation']) * 100, 6):g}"),
            (r"[+-][\d.]+(?= ns at the slow corner)", f"{float(m['setup_slow_ns']):+.3f}"),
            (r"(?<=hold slack )[+-][\d.]+", f"{float(m['hold_ns']):+.3f}"),
            (r"(?<=gds run \[)\d+|(?<=actions/runs/)\d+|(?<=gds run )\d+", best)]
        if bad := docs.failed_jobs(best, "precheck"):
            print(f"gds run {best}'s precheck job is {', '.join(bad)}", file=sys.stderr)
    board = re.search(r"passed the ([\w-]+) demo on", table)
    if board and (passed := evidence.passes(board[1].replace("-", "_"))):
        newest = passed[0]
        link = f"[{newest['release']}]({evidence.release_url(newest['release'])})"
        fresh["Board"] = [(r"(?<=demo on )\d{4}-\d\d-\d\d", newest["time"][:10]),
                          (r"\[[\w.-]+\]\(https://github\.com/[^)]*/releases/tag/[^)]*\)", link)]
    out = []
    for line in table.splitlines():
        cells = line.split("|")
        label = cells[1].strip() if len(cells) > 2 else ""
        for pattern, value in fresh.get(label, []):
            changed = re.sub(pattern, str(value), line)
            if changed == line and not re.search(pattern, line):
                if label == "Board" and "releases/tag/" in pattern:
                    changed = line.rstrip().removesuffix("|").rstrip() + f", {link} |"
                else:
                    print(f"{label}: nothing like {pattern} to put {value} in", file=sys.stderr)
            if changed != line:
                print(f"{label}: {line.strip()}\n  now {changed.strip()}", file=sys.stderr)
            line = changed
        out.append(line)
    return "\n".join(out)


def board_table():
    """Every demo run in the pinned board evidence, newest first per demo."""
    import evidence

    lines = ["| Demo | Result | When | Bitstream sha256 | Evidence |", "|---|---|---|---|---|"]
    newest_first = sorted(evidence.ledger(), key=lambda e: e.get("time", ""), reverse=True)
    for e in sorted(newest_first, key=lambda e: e.get("demo", "")):
        where = f"[{e['release']}]({evidence.release_url(e['release'])}) `{e['path']}`"
        when = e.get("time", "").replace("T", " ")
        lines.append(f"| {e.get('demo')} | {e.get('result')} | {when} "
                     f"| `{e.get('bitstream_sha256', '')[:16]}` | {where} |")
    return "\n".join(lines)


def main():
    global REPO, RUNS
    p = argparse.ArgumentParser()
    p.add_argument("--repo", help="OWNER/NAME, by default this checkout's")
    p.add_argument("--runs", type=int, default=RUNS,
                   help="completed runs on main to search per workflow")
    p.add_argument("--html", metavar="PAGE", help="also write the results page to PAGE")
    p.add_argument("--readme-table", action="store_true",
                   help="print the README's first table with fresh numbers, and stop")
    p.add_argument("--board-table", action="store_true",
                   help="print the pinned board ledgers as a table, and stop")
    args = p.parse_args()
    if args.readme_table:
        readme = Path(__file__).resolve().parent.parent / "README.md"
        return print(readme_table(readme.read_text()))
    if args.board_table:
        return print(board_table())
    REPO = args.repo or gh("repo", "view", "--json", "nameWithOwner", "-q", ".nameWithOwner").strip()
    RUNS = args.runs
    claims = [c for _, section in CLAIMS for c in section]
    with ThreadPoolExecutor(8) as pool:
        rows = dict(zip(map(id, claims), pool.map(row, claims)))
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    if args.html:
        with open(args.html, "w") as f:
            f.write(html_page(rows, now))
    print("# Results")
    print()
    print(f"Written by `test/results.py` at {now} from the GitHub Actions runs on main. Each "
          "row is the last run where every job behind the claim was green. Passes counts the "
          "proofs, covers and tests that passed; teeth are the weakened copies and mutants "
          "that have to fail, counted from the log. Job time is how long the checks took in "
          "their jobs, added up over jobs that ran in parallel.")
    for title, section in CLAIMS:
        print()
        print(f"## {title}")
        print()
        print("| Claim | Checked by | Last green | Passes | Teeth | Job time |")
        print("|---|---|---|---|---|---|")
        for claim in section:
            print(markdown_row(rows[id(claim)]))
    print()
    print("## The die")
    print()
    print("\n".join(die()))


if __name__ == "__main__":
    main()
