# SPDX-License-Identifier: Apache-2.0
# The remote lab's worker. A job is a WaveDrom diagram and its frames, or firmware with its
# certificate, and a refusal by the kernel or the chip's load check comes before anything
# reaches the chip. A job the bench can take runs on --backend bench, rtl or model; any
# other gets the model's trace, labelled simulated. Results go to RESULTS/<id>/ and EVIDENCE/.

import argparse
import datetime
import fcntl
import hashlib
import itertools
import json
import math
import os
import re
import shutil
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
import bench_run  # noqa: E402
import ledger  # noqa: E402
import sigrok  # noqa: E402

RESULTS = Path.home() / ".local/share/protocol-emulator/lab"
GENERATE = ROOT / "bin/generate.exe"
PICO_FILES = ["python/protocol_emulator.py", "python/pico_board.py", "python/bench.py",
              "python/demo_lab.py"]
FLASH = ["openFPGALoader", "-b", "icepi-zero", "-r"]
# how long the analyser runs; the script waits bench.START_MS before it loads the chip
CAPTURE_MS = 2000
TIMEOUT = {"check": 30, "health": 20, "load": 120, "copy": 60, "capture": 120, "log": 30,
           "decode": 60, "rtl": 900}
# limits per submitter, except all_bench_hour: bench runs per hour and per day, jobs per hour
LIMITS = {"bench_hour": 3, "bench_day": 10, "jobs_hour": 30, "all_bench_hour": 30}
# Remote_lab.Job.max_bytes, so a bigger job never reaches the checker
MAX_JOB = 16_384
# jobs taken per poll, oldest first; the rest wait
QUEUE_TAKE = 50
# how many bench errors in a row before the bench counts as down, and for how long
DOWN_AFTER = 2
DOWN_S = 1800
SUBMITTER = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{0,38}")
# the decoders remote_lab.ml's Decode allows, and the shape of what check.json may pass to
# sigrok-cli for them
DECODERS = {"uart", "spi", "i2c", "rgb_led_ws281x", "ir_nec", "ir_rc5", "onewire_link", "can",
            "pwm", "dcf77", "ps2", "dali", "caliper", "lfast", "snorble", "plinkoo",
            "i2c_timing"}
DECODE_P = re.compile(r"([a-z0-9_]+)((?::[a-z_]+=[A-Za-z0-9_.-]+)*)")
DECODE_A = re.compile(r"([a-z0-9_]+)=[a-z0-9_:-]+")
# the decoders written here (demo/decoders), searched before sigrok's own
DECODER_DIR = HERE / "decoders"
DECODE_LIMIT = 16_384
# Remote_lab's max_edges less the starting level
MAX_CHANGES = 2047
# stripped from a published result: local paths, Pico A's serial, the USB tree
PRIVATE = {"run.txt", "make.txt", "scan.txt"}
ANALYSERS = ("A", "B")
LABELS = {
    "bench": "captured on the bench by the analysers on the pins it drives",
    "rtl": "rehearsed on the RTL in cocotb, not the bench",
    "model": "simulated: the model of the core, not the bench",
}


def iso(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).isoformat(
        timespec="seconds").replace("+00:00", "Z")


def sha256_text(text):
    return hashlib.sha256(text.encode()).hexdigest()


def capture_name(analyser):
    return "lab_%s.sr" % analyser.lower()


def decode_args(args):
    """Whether args is ["-P", P] or ["-P", P, "-A", A] for one allowed decoder, its values
    letters, digits, _ . and - alone."""
    if not (isinstance(args, list) and len(args) in (2, 4) and all(isinstance(a, str) for a in args)
            and args[0] == "-P" and (len(args) == 2 or args[2] == "-A")):
        return False
    p = DECODE_P.fullmatch(args[1])
    a = DECODE_A.fullmatch(args[3]) if len(args) == 4 else p
    return bool(p and a and p.group(1) in DECODERS and a.group(1) == p.group(1))


def analysers_of(check):
    """The analysers check.json captures with, or None unless they are A or B."""
    found = set(check["bench"].get("analysers") or ())
    return sorted(found) if found and found <= set(ANALYSERS) else None


class Spool:
    """A directory queue of inbox/*.json envelopes (submitter, received, job), taken oldest
    first. Each is moved to done/ once answered."""

    def __init__(self, root):
        self.root = Path(root)
        for d in ("inbox", "done"):
            (self.root / d).mkdir(parents=True, exist_ok=True)

    def submit(self, job_text, submitter, now=None):
        now = time.time() if now is None else now
        name = "%d-%d.json" % (time.time_ns(), os.getpid())
        envelope = {"submitter": submitter, "received": iso(now), "job": job_text,
                    "ref": "spool:" + name}
        tmp = self.root / ("." + name)
        tmp.write_text(json.dumps(envelope))
        tmp.rename(self.root / "inbox" / name)
        return self.root / "inbox" / name

    def pending(self):
        items = []
        for path in sorted((self.root / "inbox").glob("*.json"))[:QUEUE_TAKE]:
            try:
                envelope = json.loads(path.read_text())
            except ValueError:
                envelope = {"submitter": "?", "received": "?", "job": None}
            envelope["ref"] = "spool:" + path.name
            items.append((path, envelope))
        return items

    def done(self, item, outcome):
        path, _ = item
        shutil.move(str(path), str(self.root / "done" / path.name))


class Issues:
    """Reads `gh issue list --label lab --json number,author,createdAt,body` saved to FILE. A
    job is the body's first ```json block. Read-only; answered issues are recorded in
    RESULTS/issues_taken. Anyone can open an issue on a public repo, so the fetch should only
    take a label the owner sets or authors they allow."""

    FENCE = re.compile(r"```json\s*\n(.*?)\n```", re.S)

    def __init__(self, path, results):
        self.path = Path(path)
        self.taken = Path(results) / "issues_taken"

    def seen(self):
        return set(self.taken.read_text().split()) if self.taken.exists() else set()

    def pending(self):
        seen = self.seen()
        items = []
        for issue in sorted(json.loads(self.path.read_text()), key=lambda i: i["createdAt"]):
            ref = "issue#%d" % int(issue["number"])
            if ref in seen:
                continue
            found = self.FENCE.search(issue.get("body") or "")
            items.append((ref, {"submitter": (issue.get("author") or {}).get("login", "?"),
                                "received": issue["createdAt"], "ref": ref,
                                "job": found.group(1) if found else None}))
        return items[:QUEUE_TAKE]

    def done(self, item, outcome):
        with open(self.taken, "a") as f:
            f.write(item[0] + "\n")


class Limits:
    """Logs to RESULTS/admitted.tsv: time, submitter, job id, and the run it got."""

    def __init__(self, path, limits):
        self.path = Path(path)
        self.limits = limits

    def rows(self):
        if not self.path.exists():
            return []
        rows = []
        for line in self.path.read_text().splitlines():
            t, who, ident, run = line.split("\t")
            rows.append((float(t), who, ident, run))
        return rows

    def count(self, now, seconds, who=None, bench=False):
        return sum(1 for t, w, _, run in self.rows()
                   if now - t < seconds and (who is None or w == who)
                   and (not bench or run in ("bench", "rtl")))

    def jobs(self, who, now):
        """Returns why the job is not checked at all, or None."""
        n = self.count(now, 3600, who)
        if n >= self.limits["jobs_hour"]:
            return "rate limited: %d jobs from %s this hour" % (n, who)
        return None

    def bench(self, who, now):
        """Returns why the job gets the model and not the bench, or None."""
        for seconds, key, who_ in ((3600, "bench_hour", who), (86400, "bench_day", who),
                                   (3600, "all_bench_hour", None)):
            n = self.count(now, seconds, who_, bench=True)
            if n >= self.limits[key]:
                return "rate limited: %d bench runs %s this %s" % (
                    n, "from " + who if who_ else "in all", "hour" if seconds == 3600 else "day")
        return None

    def record(self, now, who, ident, run):
        with open(self.path, "a") as f:
            f.write("%f\t%s\t%s\t%s\n" % (now, who, ident, run or "-"))


class Stages(bench_run.Runner):
    """Returns bench_run's runner, logging to run.txt in a folder that already exists. With
    dry_run it prints each stage and reports it as passed."""

    def open(self, directory):
        if not self.dry_run:
            self.log = open(directory / "run.txt", "a")


class Bench:
    """Drives Pico A and analyser A the way demo/outside.sh does. The Icepi is reset to its
    flash (or loaded with BITSTREAM) before and after every job, so faults never carry over
    and the pins go back to idle."""

    name = "bench"

    def __init__(self, runner, pico, bitstream):
        self.runner, self.pico, self.bitstream = runner, pico, bitstream
        self.bitstream_sha256 = ledger.sha256(bitstream) if bitstream else "flash"

    def mpremote(self, *args):
        return ["mpremote", "connect", self.pico, *args]

    def reset(self):
        argv = (["openFPGALoader", "-b", "icepi-zero", str(self.bitstream)] if self.bitstream
                else FLASH)
        stage = self.runner.run("load", argv, TIMEOUT["load"])
        self.runner.sleep(2)
        return stage.status == 0

    def healthy(self, folder):
        """Returns why the bench cannot take a job now, or None."""
        r = self.runner
        r.open(folder)
        try:
            if r.run("health", self.mpremote("exec", "print('lab')"), TIMEOUT["health"]).status:
                return "Pico A does not answer"
            out = folder / "scan.txt"
            if r.run("scan", ["sigrok-cli", "--scan"], TIMEOUT["health"], out=out).status or (
                    not r.dry_run and "fx2lafw" not in out.read_text()):
                return "no analyser"
            return None
        finally:
            r.close()

    def run(self, folder, firmware, analysers):
        """Returns whether every stage ran. Each analyser's pass is a fresh run of the same
        job: its capture is folder/lab_a.sr or lab_b.sr, and Pico A's log lab_a.log or
        lab_b.log."""
        r = self.runner
        r.open(folder)
        ok = True
        try:
            for analyser in analysers:
                ok = ok and self.reset()
                capture = folder / capture_name(analyser)
                stages = [
                    ("copy", self.mpremote("cp", *PICO_FILES, ":"), {}),
                    ("copy", self.mpremote("cp", str(firmware), ":lab.json"), {}),
                    ("copy", self.mpremote("exec", "import os\ntry:\n    os.remove('outside.log')"
                                           "\nexcept OSError:\n    pass"), {}),
                    ("capture", ["demo/capture.sh", str(capture), str(CAPTURE_MS),
                                 *self.mpremote("run", "--no-follow", "python/demo_lab.py")],
                     {"env": {"ANALYSER": analyser}}),
                ]
                for name, argv, kw in stages:
                    ok = ok and r.run(name, argv, TIMEOUT[name], **kw).status == 0
                r.sleep(1)
                ok = ok and r.run("log", self.mpremote("cat", ":outside.log"), TIMEOUT["log"],
                                  out=capture.with_suffix(".log")).status == 0
            return ok
        finally:
            # put the pins back to idle whatever happened
            self.reset()
            r.close()


class Rtl:
    """Runs test/test_lab_rtl.py via make lab: the script Pico A would run, on the RTL."""

    name = "rtl"
    bitstream_sha256 = "-"

    def __init__(self, runner):
        self.runner = runner

    def healthy(self, folder):
        return None

    def run(self, folder, firmware, analysers):
        r = self.runner
        r.open(folder)
        try:
            # one run writes every analyser's capture, from the probes in firmware.json
            env = {"LAB_FIRMWARE": str(firmware), "LAB_OUT": str(folder)}
            return r.run("rtl", ["make", "-C", "test", "lab"], TIMEOUT["rtl"], env=env,
                         out=folder / "make.txt").status == 0
        finally:
            r.close()


def changes(edges, ns_a_step):
    """Converts [t, level] pairs (the first is the starting level) to (ns, level) per change."""
    return [(t * ns_a_step, level) for t, level in edges[1:]]


def captured(sr, channel):
    """Returns the capture's rate, its starting level (None with no samples) and each change on
    channel as (ns, level)."""
    rate, names, samples = sigrok.read(sr)
    bit = {name: b for b, name in names.items()}[channel]
    at, levels = sigrok.edges(samples, bit)
    first = (samples[0] >> bit) & 1 if samples else None
    return rate, first, [(int(a) * 1e9 / rate, int(level)) for a, level in zip(at, levels)]


def drift(changes, sample):
    """Yields each (model ns, captured ns) change's worst (ns past the tolerance, ns late,
    against which) over all before it. The tolerance is two samples and 200 ppm of the time
    between them (the two crystals), with 1 ps for rounding."""
    early = late = None
    for i, (t, at) in enumerate(changes):
        off, ppm = at - t, 2e-4 * t
        early = min(early or (off - ppm, i, off), (off - ppm, i, off))
        late = max(late or (off + ppm, i, off), (off + ppm, i, off))
        yield max((off - ppm - early[0] - 2 * sample - 1e-3, off - early[2], early[1]),
                  (late[0] - off - ppm - 2 * sample - 1e-3, off - late[2], late[1]))


def line_up(model, capture, start, sample):
    """Returns how many model changes line up from start and the worst interval's error."""
    pairs = [(m[0], c[0]) for m, c in itertools.takewhile(
        lambda mc: mc[0][1] == mc[1][1], zip(model, capture[start:start + len(model)]))]
    lined = sum(1 for _ in itertools.takewhile(lambda d: d[0] <= 0, drift(pairs, sample)))
    offs = [at - t for t, at in pairs[:lined]]
    return lined, max((abs(b - a) for a, b in zip(offs, offs[1:])), default=0.0)


def compare(model, capture, rate, level, first):
    """Compares the capture with the model's changes, aligned on whichever of the capture's
    first 64 changes lines up the most of them."""
    if not model:
        why = "the model's lane never changes"
        if capture:
            verdict = "differs"
        elif first == level:
            verdict = "matches the model"
        else:
            verdict = "differs"
            why += (": it stays %d, the capture %s" % (
                level, "has no samples" if first is None else "stays %d" % first))
        return {"verdict": verdict, "why": why, "changes": len(capture)}
    sample = 1e9 / rate
    lined, start, worst = 0, None, 0.0
    for s in range(min(64, len(capture))):
        n, w = line_up(model, capture, s, sample)
        if n > lined:
            lined, start, worst = n, s, w
        if n == len(model):
            break
    out = {"model_changes": len(model), "lined_up": lined, "worst_ns": round(worst, 1),
           "tolerance": "two samples (%.1f ns) and 200 ppm an interval" % (2 * sample)}
    if lined == len(model):
        out.update(verdict="matches the model", start=start,
                   extra=len(capture) - start - len(model))
    elif start is None:
        out.update(verdict="differs", why="no change on the capture to the model's first level")
    else:
        i = lined
        why = "change %d: the model %.1f ns after the last, the capture " % (
            i, model[i][0] - model[i - 1][0])
        if start + i >= len(capture):
            why += "has no more"
        else:
            why += "%.1f ns" % (capture[start + i][0] - capture[start + i - 1][0])
            why += " (%.1f and %.1f ns after the first)" % (
                model[i][0] - model[0][0], capture[start + i][0] - capture[start][0])
        out.update(verdict="differs", start=start, why=why)
    return out


def misfit(lanes, starts, sample):
    """Returns the worst (ns past the tolerance, lane, why) between lanes, each (pin, model,
    capture). An extra change between the first and last matched ones is infinitely far past."""
    merged = sorted((t, capture[start + i][0], n)
                    for n, ((_, model, capture), start) in enumerate(zip(lanes, starts))
                    for i, (t, _) in enumerate(model))
    begin = min(at for _, at, _ in merged) + 2 * sample + 1e-3
    end = max(at for _, at, _ in merged) - 2 * sample - 1e-3
    for n, ((_, model, capture), start) in enumerate(zip(lanes, starts)):
        after = start + len(model)
        # the lane goes on after a model's trace cut at MAX_CHANGES
        if ((start and capture[start - 1][0] > begin)
                or (len(model) < MAX_CHANGES and after < len(capture)
                    and capture[after][0] < end)):
            return math.inf, n, "a change the model doesn't have, while the other lanes run"
    (over, late, against), n = max(
        zip(drift([m[:2] for m in merged], sample), (m[2] for m in merged)))
    other = merged[against][2]
    if other > n:
        n, other, late = other, n, -late
    return over, n, "%.1f ns %s against %s" % (
        abs(late), "late" if late > 0 else "early", lanes[other][0])


def compare_together(lanes, rate):
    """Compares one capture's lanes, each (pin, model, capture, level, first), on their own
    and then against each other, since they share a clock."""
    matches = [dict(compare(*lane[1:3], rate, *lane[3:]), pin=lane[0]) for lane in lanes]
    moving = [n for n, lane in enumerate(lanes) if lane[1]]
    if len(moving) < 2 or any(m["verdict"] != "matches the model" for m in matches):
        return matches
    sample = 1e9 / rate
    traces = [lanes[n][:3] for n in moving]
    # a repeating pattern fits in several places, so look for one that suits every lane
    fits = [[s for s in range(min(64, len(capture)))
             if line_up(model, capture, s, sample)[0] == len(model)]
            for _, model, capture in traces]

    def beside(first, n):
        """Returns lane n's start that goes best with the first lane's."""
        (_, model0, capture0), (_, model, capture) = traces[0], traces[n]
        gap = model[0][0] - model0[0][0]

        def off(start):
            return abs(capture[start][0] - capture0[first][0] - gap)

        near = [s for s in fits[n] if off(s) <= 2 * sample + 2e-4 * abs(gap) + 1e-3]
        if len(near) < 2:
            return min(fits[n], key=off)
        return min(near, key=lambda s: misfit([traces[0], traces[n]], [first, s], sample)[0])

    tries = []
    for first in fits[0]:
        starts = [first] + [beside(first, n) for n in range(1, len(traces))]
        tries.append((misfit(traces, starts, sample), starts))
        if tries[-1][0][0] <= 0:
            break
    (over, late, why), starts = min(tries)
    for n, start in zip(moving, starts):
        _, model, capture = lanes[n][:3]
        matches[n].update(start=start, extra=len(capture) - start - len(model),
                          worst_ns=round(line_up(model, capture, start, sample)[1], 1))
    if over > 0:
        matches[moving[late]].update(verdict="differs", why=why)
    return matches


class Worker:
    def __init__(self, args, queue, backend, runner, clock=time.time):
        self.args, self.queue, self.backend, self.runner, self.clock = (
            args, queue, backend, runner, clock)
        self.results = Path(args.results)
        self.limits = Limits(self.results / "admitted.tsv", args.limits)
        self.errors, self.down_until = 0, 0.0

    def check(self, job_text, out):
        """Returns generate.exe lab's exit status and check.json. The binary is called
        directly so no dune runs alongside anything else."""
        job = out / "submitted.json"
        job.write_text(job_text)
        stage = self.runner.run("check", [str(self.args.generate), "lab", str(job), "-out",
                                          str(out)], TIMEOUT["check"],
                                out=out / "check.txt")
        job.unlink()
        path = out / "check.json"
        return stage.status, (json.loads(path.read_text()) if path.exists() else None)

    def choose(self, check, who, now, folder):
        """Returns the run, the backend's name or "model", and why it is not the backend."""
        bench = check["bench"]
        if not bench["takes"]:
            return "model", "the bench declines it: " + bench["why"]
        if not analysers_of(check):
            return "model", "the check names no analyser the bench has"
        if self.backend is None:
            return "model", "this worker runs the model alone"
        why = self.limits.bench(who, now)
        if why:
            return "model", why
        if now < self.down_until:
            return "model", "the bench is down until %s" % iso(self.down_until)
        why = self.backend.healthy(folder)
        if why:
            return "model", "the bench is down: " + why
        return self.backend.name, None

    def process(self, item):
        r, a = self.runner, self.args
        _, envelope = item
        who = envelope.get("submitter") or "?"
        who = who if SUBMITTER.fullmatch(who) else "unnamed"
        now = self.clock()
        result = {"lab": 1, "received": envelope.get("received"), "started": iso(now),
                  "commit": ledger.commit(), "verdict": None, "run": None}
        why = self.limits.jobs(who, now)
        work = Path(tempfile.mkdtemp(prefix=".work-", dir=self.results))
        job_text = envelope.get("job")
        if why or not isinstance(job_text, str) or len(job_text) > MAX_JOB:
            result.update(verdict="rate limited" if why else "malformed",
                          why=why or ("a job is at most %d bytes" % MAX_JOB
                                      if isinstance(job_text, str)
                                      else "no job in the submission"))
            status, check = None, None
        else:
            status, check = self.check(job_text, work)
        if check is not None:
            result["verdict"] = check["verdict"]
            result["check"] = check
        elif status is not None:
            result.update(verdict="malformed", why="the checker failed, status %s" % status)
        job_file = work / "job.json"
        ident = (ledger.sha256(job_file) if job_file.exists() else
                 sha256_text(job_text if isinstance(job_text, str) else json.dumps(envelope)))
        result["id"] = ident[:16]
        result["job_sha256"] = ident
        folder = self.results / result["id"]
        if (folder / "result.json").exists() and result["verdict"] not in ("rate limited",):
            shutil.rmtree(work)
            self.limits.record(now, who, result["id"], "duplicate")
            self.queue.done(item, "duplicate")
            print("%s %s: duplicate of %s" % (envelope.get("ref"), who, folder))
            return folder
        if folder.exists():
            shutil.rmtree(folder)
        work.rename(folder)
        run, why = (None, None)
        if result["verdict"] == "certified":
            run, why = self.choose(check, who, now, folder)
            if run != "model":
                analysers = analysers_of(check)
                ok = (self.backend.run(folder, folder / "firmware.json", analysers)
                      and (self.backend.runner.dry_run
                           or all((folder / capture_name(a)).exists() for a in analysers)))
                self.errors = 0 if ok else self.errors + 1
                if self.errors >= DOWN_AFTER:
                    self.down_until = now + DOWN_S
                if not ok:
                    run, why = "model", "the %s run failed, see run.txt" % self.backend.name
            result.update(run=run, label=LABELS[run], why=why)
            self.finish(folder, result, run)
        self.limits.record(now, who, result["id"], run)
        result["finished"] = iso(self.clock())
        seal(folder, result)
        if run == "bench" and not r.dry_run:
            evidence = ledger.fresh(a.evidence / now_date(now) / "lab", result["id"])
            shutil.copytree(folder, evidence)
        append(self.results / "lab.tsv", [result["finished"], result["id"], who,
                                          result["verdict"], run or "-",
                                          result.get("match", {}).get("verdict", "-")])
        self.queue.done(item, result["verdict"])
        print("%s %s: %s, %s: %s" % (envelope.get("ref"), who, result["verdict"],
                                     result.get("label", "not run"), folder))
        return folder

    def finish(self, folder, result, run):
        """Returns the model's trace next to the capture, the comparison, and sigrok's decode."""
        simulated = json.loads((folder / "simulated.json").read_text())
        result["simulated"] = simulated
        result["certificate"] = (folder / "certificate.txt").read_text()
        firmware = folder / "firmware.json"
        if firmware.exists():
            words = json.loads(firmware.read_text())["words"]
            result["interpreter_sha256"] = sha256_text(json.dumps(words))
            result["firmware_sha256"] = ledger.sha256(firmware)
        if run == "model":
            return
        result["bitstream_sha256"] = self.backend.bitstream_sha256
        logs = sorted(folder.glob("lab*.log"))
        result["pico_log"] = "".join(log.read_text() for log in logs) if logs else None
        bench = result["check"]["bench"]
        lanes = {lane["pin"]: lane for lane in simulated["lanes"]}
        result["captures"] = {}
        result["captured"], matches = [], {}
        lanes_of = {}
        for probe in bench["probes"]:
            lanes_of.setdefault(probe["analyser"], []).append(probe)
        for analyser, probes in lanes_of.items():
            sr = folder / capture_name(analyser)
            if not sr.exists():
                for probe in probes:
                    matches[probe["pin"]] = {"verdict": "differs", "why": "no capture",
                                             "pin": probe["pin"]}
                continue
            result["captures"][sr.name] = ledger.sha256(sr)
            traces = []
            for probe in probes:
                rate, first, capture = captured(sr, probe["channel"])
                edges = lanes[probe["pin"]]["edges"]
                model = changes(edges, 1e9 / simulated["clock_hz"])
                traces.append((probe["pin"], model, capture, edges[0][1], first))
            compared = compare_together(traces, rate)
            for probe, (pin, model, capture, _, first), match in zip(probes, traces, compared):
                matches[pin] = match
                start = match.get("start") or 0
                result["captured"].append({
                    "rate": rate, "pin": pin, "analyser": analyser,
                    "channel": probe["channel"], "first": first, "capture": sr.name,
                    "capture_sha256": result["captures"][sr.name],
                    # from the change that lines up with the model, at most its count plus a few
                    "changes": [[round(t, 1), level] for t, level in
                                capture[start:start + len(model) + 64]],
                })
        matches = [matches[probe["pin"]] for probe in bench["probes"]]
        differs = [m for m in matches if m["verdict"] != "matches the model"]
        result["match"] = {
            "verdict": "differs" if differs or not matches else "matches the model",
            "lanes": matches}
        if differs:
            result["match"]["why"] = "%s: %s" % (differs[0]["pin"], differs[0].get("why"))
        decode = bench.get("decode")
        if decode and decode_args(decode["args"]) and decode["analyser"] in ANALYSERS:
            sr = folder / capture_name(decode["analyser"])
            out = folder / "decode.txt"
            if sr.exists():
                self.runner.open(folder)
                self.runner.run("decode", ["sigrok-cli", "-i", str(sr), *decode["args"]],
                                TIMEOUT["decode"], out=out,
                                env={"SIGROKDECODE_DIR": str(DECODER_DIR)})
                self.runner.close()
            text = out.read_text(errors="replace") if out.exists() else None
            # a busy line decodes past what a comment holds, and decode.txt keeps it all
            if text and len(text) > DECODE_LIMIT:
                text = text[:DECODE_LIMIT] + "[the first %d of %d bytes, decode.txt has all]\n" % (
                    DECODE_LIMIT, len(text))
            result["decode"] = text

    def work(self):
        while True:
            for item in self.queue.pending():
                self.process(item)
            if self.args.once:
                return
            time.sleep(self.args.poll)


def now_date(t):
    return datetime.datetime.fromtimestamp(t).date().isoformat()


def seal(folder, result):
    """Writes result.json holding every other file's hash, then SHA256SUMS over all of them."""
    files = sorted(p for p in folder.rglob("*")
                   if p.is_file() and p.name not in ("result.json", "SHA256SUMS"))
    result["files"] = {str(p.relative_to(folder)): ledger.sha256(p) for p in files}
    result["public"] = sorted(["result.json"] + [n for n in result["files"] if n not in PRIVATE])
    (folder / "result.json").write_text(json.dumps(result, indent=1) + "\n")
    files.append(folder / "result.json")
    (folder / "SHA256SUMS").write_text("".join(
        "%s  %s\n" % (ledger.sha256(p), p.relative_to(folder)) for p in sorted(files)))


def append(path, row):
    with open(path, "a") as f:
        f.write("\t".join(str(c) for c in row) + "\n")


def fake(queue):
    """Builds fake jobs: test/diagrams' host-fed diagrams with their playground frames,
    ws2812 with T1H drawn too long, a receiver, a malformed job, and one submitter past
    the hourly cap."""
    frames = {"uart_tx": "11000101\n00111010", "dshot": "1000001011000110",
              "ws2812": "000100001111111100000000", "uart_rx": "11000101\n00111010"}
    decode = {"uart_tx": "uart:1846154", "ws2812": "ws281x"}

    def job(diagram, frames, decode="none"):
        return json.dumps({"lab": 1, "diagram": diagram, "frames": frames, "decode": decode})

    def diagram(name):
        return (ROOT / "test/diagrams" / (name + ".json")).read_text()

    for name, f in frames.items():
        queue.submit(job(diagram(name), f, decode.get(name, "none")), "judge-" + name)
    slow = diagram("ws2812").replace("[0, 26, 19, 28, 2496]", "[0, 26, 21, 28, 2496]")
    queue.submit(job(slow, frames["ws2812"]), "judge-slow")
    queue.submit('{"lab": 1, "firmware": [1, 2, 3]}', "judge-firmware")
    for i in range(4):
        queue.submit(job(diagram("uart_tx"), format(i, "08b")), "spammer")


def limits(text):
    out = dict(LIMITS)
    for pair in filter(None, (text or "").split(",")):
        key, value = pair.split("=")
        if key not in out:
            raise argparse.ArgumentTypeError("no limit %s" % key)
        out[key] = int(value)
    return out


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="command", required=True)
    s = sub.add_parser("submit")
    s.add_argument("job", type=Path)
    s.add_argument("--queue", type=Path, required=True)
    s.add_argument("--as", dest="submitter", default="local")
    f = sub.add_parser("fake")
    f.add_argument("--queue", type=Path, required=True)
    w = sub.add_parser("work")
    w.add_argument("--queue", type=Path)
    w.add_argument("--issues", type=Path, help="gh issue list's JSON, fetched by something else")
    w.add_argument("--backend", choices=["bench", "rtl", "model"], required=True)
    w.add_argument("--bitstream", type=Path)
    w.add_argument("--from-flash", action="store_true")
    w.add_argument("--results", type=Path, default=RESULTS / "results")
    w.add_argument("--evidence", type=Path, default=ledger.EVIDENCE)
    w.add_argument("--generate", type=Path, default=GENERATE)
    w.add_argument("--limits", type=limits, default=dict(LIMITS),
                   help="key=n,... over %s" % ",".join(LIMITS))
    w.add_argument("--poll", type=float, default=30)
    w.add_argument("--once", action="store_true")
    w.add_argument("--dry-run", action="store_true", help="print the bench's commands")
    a = p.parse_args()
    if a.command == "submit":
        print(Spool(a.queue).submit(a.job.read_text(), a.submitter))
        return
    if a.command == "fake":
        fake(Spool(a.queue))
        return
    if bool(a.queue) == bool(a.issues):
        sys.exit("one of --queue DIR and --issues FILE")
    if a.backend == "bench":
        if bool(a.bitstream) == a.from_flash:
            sys.exit("the bench needs one of --bitstream FILE and --from-flash")
        if "PICO" not in os.environ and not a.dry_run:
            sys.exit("PICO=id:<serial of Pico A> is unset")
    if not a.generate.exists():
        sys.exit("no %s: dune build --root . bin/generate.exe first" % a.generate)
    a.results.mkdir(parents=True, exist_ok=True)
    # one worker per results folder, so two never drive the bench at once
    lock = open(a.results / "worker.lock", "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        sys.exit("another worker holds %s" % (a.results / "worker.lock"))
    backend = {"bench": lambda: Bench(Stages(a.dry_run), os.environ.get("PICO", "$PICO"),
                                      a.bitstream and a.bitstream.resolve()),
               "rtl": lambda: Rtl(Stages(False)),
               "model": lambda: None}[a.backend]()
    queue = Spool(a.queue) if a.queue else Issues(a.issues, a.results)
    Worker(a, queue, backend, Stages(False)).work()


if __name__ == "__main__":
    main()
