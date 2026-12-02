# SPDX-License-Identifier: Apache-2.0
# Evidence that outlives CI's 90 days: release assets pinned in test/evidence.sha256, the
# board ledgers inside them and the gds and mutation runs they keep. Each asset is
# downloaded once and checked against its pin on every read. Needs gh.
# EVIDENCE_CACHE overrides the cache dir (default ~/.cache/protocol-emulator).
import csv
import hashlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import time
import zipfile
from functools import cache
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PINS = ROOT / "test/evidence.sha256"
CACHE = Path(os.environ.get("EVIDENCE_CACHE", Path.home() / ".cache/protocol-emulator"))
REPO = "MarcosAsh/protocol-emulator"


class Unverifiable(Exception):
    """Evidence that is unpinned, can't be fetched, or doesn't match its pin."""


@cache
def pins():
    """{(release tag, asset name): sha256} from test/evidence.sha256."""
    found = {}
    for line in PINS.read_text().splitlines():
        if line.strip() and not line.startswith("#"):
            sha, path = line.split(maxsplit=1)
            tag, name = path.lstrip("*").split("/", 1)
            found[tag, name] = sha
    return found


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def release_url(tag):
    return f"https://github.com/{REPO}/releases/tag/{tag}"


@cache
def asset(tag, name):
    """Path of the pinned asset, downloaded once and checked against its pin."""
    want = pins().get((tag, name))
    if want is None:
        raise Unverifiable(f"{tag}/{name} is not pinned in test/evidence.sha256")
    path = CACHE / "evidence" / want / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        done = subprocess.run(["gh", "release", "download", tag, "-R", REPO, "-p", name,
                               "-D", str(path.parent), "--clobber"],
                              capture_output=True, text=True)
        if done.returncode != 0:
            raise Unverifiable(f"release {tag} gives no {name}: {done.stderr.strip()}")
    if sha256(path) != want:
        path.unlink()
        raise Unverifiable(f"{tag}/{name} does not match its sha256 in test/evidence.sha256")
    return path


@cache
def unpacked(tag, name):
    """Unpack the pinned tarball, checking each file in its SHA256SUMS once."""
    tarball = asset(tag, name)
    out = CACHE / "unpacked" / pins()[tag, name]
    if not (out / ".checked").exists():
        out.mkdir(parents=True, exist_ok=True)
        with tarfile.open(tarball) as t:
            t.extractall(out, filter="data")
        for sums in out.rglob("SHA256SUMS"):
            for line in sums.read_text().splitlines():
                sha, path = line.split(maxsplit=1)
                if sha256(sums.parent / path.lstrip("*")) != sha:
                    raise Unverifiable(f"{tag}/{name}: {path} does not match "
                                       f"{sums.relative_to(out)}")
        (out / ".checked").touch()
    return out


@cache
def ledger():
    """Every demo run in the pinned board evidence: its ledger.txt fields, the python/
    scripts run.txt shows it running, its location, and the release that holds it."""
    entries = []
    for tag, name in sorted(pins()):
        if not name.startswith("board-evidence-"):
            continue
        root = unpacked(tag, name)
        for f in sorted(root.rglob("ledger.txt")):
            entry = dict(re.findall(r"^(\w+): (.*)$", f.read_text(), re.M))
            run = f.parent / "run.txt"
            entry["scripts"] = re.findall(r" run (python/\w+\.py)",
                                          run.read_text() if run.exists() else "")
            entry.update(dir=f.parent, release=tag, path=str(f.parent.relative_to(root)))
            entries.append(entry)
    return entries


def passes(demo):
    """The ledger's passes of demo (a name like self_timing or a script like
    python/demo_self_timing.py), newest first."""
    found = [e for e in ledger() if e.get("result") == "PASS"
             and (e.get("demo") == demo or demo in e["scripts"])]
    return sorted(found, key=lambda e: e.get("time", ""), reverse=True)


def edges(entry):
    """[(label, edges, all on time)] from a timing demo's log, one per capture. Holds the
    edges of each measured row and whether every row says ok."""
    log = entry["dir"] / f"{entry['demo']}.log"
    if not log.exists():
        return []
    found = []
    for label, body in re.findall(r"^(\w+), \d+ SPI frames:\n(.*?)(?=^\w+, \d+ SPI|\Z)",
                                  log.read_text(), re.M | re.S):
        # each byte has a predicted row followed by a measured row
        lines = body.splitlines()
        rows = [lines[i + 1] for i, r in enumerate(lines[:-1]) if re.match(r"'.' 0x\w\w ", r)]
        on_time = bool(rows) and all(r.rstrip().endswith(" ok") for r in rows)
        found.append((label, sum(len(re.findall(r"\b\d+\b", r)) for r in rows), on_time))
    return found


def kept(kind, run_id):
    """(release, asset) of the pinned tarball named for a gds or mutation run, or None."""
    return next(((tag, name) for tag, name in sorted(pins())
                 if re.fullmatch(rf"{kind}-[\w.-]*-run{run_id}\.tar\.gz", name)), None)


@cache
def gds_kept(run_id):
    """The metrics.csv row of a gds run kept by a pinned release, with that release. None
    if no pinned asset is named for the run."""
    if (found := kept("gds", run_id)) is None:
        return None
    tag, name = found
    with tarfile.open(asset(tag, name)) as t:
        members = {Path(m.name).relative_to(Path(m.name).parts[0]).as_posix(): m
                   for m in t.getmembers() if m.isfile()}
        for wanted in ["metrics.csv", "submission/commit_id.json"]:
            if wanted not in members:
                raise Unverifiable(f"{tag}/{name} has no {wanted}")
        row = next(csv.DictReader(io.TextIOWrapper(t.extractfile(members["metrics.csv"]))))
        commit = json.load(t.extractfile(members["submission/commit_id.json"]))
    if not commit.get("workflow_url", "").endswith(f"/runs/{run_id}"):
        raise Unverifiable(f"{tag}/{name} was made by {commit.get('workflow_url')}, "
                           f"not run {run_id}")
    return {**row, "release": tag, "commit_full": commit["commit"]}


@cache
def mutation_kept(run_id):
    """A mutation run kept by a pinned release: its head sha and the logs that hold its
    score (the score job's, else every job's). None if no pinned asset is named for it."""
    if (found := kept("mutation", run_id)) is None:
        return None
    tag, name = found
    top = unpacked(tag, name) / name.removesuffix(".tar.gz")
    meta = json.loads((top / "run.json").read_text())
    if meta.get("id") != int(run_id):
        raise Unverifiable(f"{tag}/{name} keeps run {meta.get('id')}, not run {run_id}")
    score = top / "logs/score.txt"
    logs = [score] if score.exists() else sorted((top / "logs").glob("*.txt"))
    return {"head_sha": meta["head_sha"], "logs": [f.read_text() for f in logs],
            "release": tag}


def cited_gds_run():
    """The gds run README.md's Hardened row cites, whose chip the site and releases ship."""
    row = re.search(r"^\| Hardened \|.*$", (ROOT / "README.md").read_text(), re.M)
    if not (m := row and re.search(r"[Gg]ds run \[?(\d{10,12})", row[0])):
        raise Unverifiable("README.md's Hardened row cites no gds run")
    return m[1]


def chip(out):
    """Puts the cited run's tt_submission and gds_render in out as gh run download would,
    from the run or, once they expire, the pinned release that keeps it. Returns the run
    and where they came from."""
    run_id = cited_gds_run()
    names = ["tt_submission", "gds_render"]
    # GitHub's artifact store answers 503 for minutes at a time
    for wait in [0, 60, 120, 240]:
        time.sleep(wait)
        for n in names:
            shutil.rmtree(out / n, ignore_errors=True)
        got = subprocess.run(["gh", "run", "download", run_id, "-R", REPO, "-D", str(out),
                              *(arg for n in names for arg in ["-n", n])],
                             capture_output=True, text=True)
        if got.returncode == 0 or "HTTP 5" not in got.stderr:
            break
    source = "run"
    # gh exits 0 with an artifact missing
    if got.returncode != 0 or not all((out / n).is_dir() for n in names):
        for n in names:
            shutil.rmtree(out / n, ignore_errors=True)
        if (found := kept("gds", run_id)) is None:
            raise Unverifiable(f"gds run {run_id} gives no artifacts ({got.stderr.strip()}) "
                               "and no pinned release keeps it")
        source = found[0]
        for n in names:
            with zipfile.ZipFile(asset(source, f"{n}.zip")) as z:
                z.extractall(out / n)
    made = json.loads((out / "tt_submission/tt_submission/commit_id.json").read_text())
    if not made.get("workflow_url", "").endswith(f"/runs/{run_id}"):
        raise Unverifiable(f"the chip from {source} was made by {made.get('workflow_url')}, "
                           f"not gds run {run_id}")
    return run_id, source


if __name__ == "__main__":
    if sys.argv[1:2] != ["chip"] or len(sys.argv) != 3:
        sys.exit("usage: python3 test/evidence.py chip DIR")
    run_id, source = chip(Path(sys.argv[2]))
    print(f"run={run_id}\nsource={source}\nkept={(kept('gds', run_id) or [''])[0]}")
