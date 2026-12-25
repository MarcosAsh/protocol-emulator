# SPDX-License-Identifier: Apache-2.0
# Checks how demo/kernel_vs_board.py reads the Pico's lines. Each pairing of the kernel's
# verdict and what the board did gets its own word, and a late accepted variant is unsound.
# With the chip's check on, the board is held to chip_model.
import contextlib
import io
import json
import pathlib
import sys
import tempfile

sys.path.insert(0, sys.argv[1])
import kernel_vs_board as kvb


def verdict(accepted, line, chip=False, model="accepted"):
    result = kvb.parse(line)
    result["chip"] = chip
    return kvb.outcome({"accepted": accepted, "chip_model": model}, result).split()[0]


def test_broken():
    def run(k, outcome):
        return {"firmware": "uart", "k": k, "outcome": outcome}

    fine = [run(1, "ok accepted, on time"), run(2, "gap the chip refuses"),
            run(3, "pessimism refused, on time")]
    assert not kvb.broken(fine)
    for word in ("UNSOUND", "MISMATCH", "BUG", "inconclusive"):
        assert kvb.broken(fine + [run(4, word + " x")]), word
    # a rerun replaces the variant's earlier row
    assert not kvb.broken([run(1, "UNSOUND x"), run(1, "ok accepted, on time")])


def test_outcomes():
    on_time = "RESULT uart_tx 3 ran 28 0 0 0 0"
    within = "RESULT can 3 ran 20 2 0 0 0"
    missed = "RESULT uart_tx 6 ran 28 0 0 10 0"
    moved = "RESULT uart_tx 6 ran 20 0 8 0 0"
    refused = "RESULT uart_tx 6 refused 9 0 1"
    started = "RESULT uart_tx 6 refused 9 0 0"
    assert verdict(True, on_time) == "ok"
    assert verdict(True, within) == "ok"
    assert verdict(True, missed) == "UNSOUND"
    assert verdict(True, moved) == "UNSOUND"
    assert verdict(False, missed) == "ok"
    assert verdict(False, on_time) == "pessimism"
    assert verdict(True, refused) == "MISMATCH"
    assert verdict(False, refused) == "ok"
    assert verdict(False, started) == "BUG"
    assert kvb.parse("DONE") is None


def test_chip_outcomes():
    on_time = "RESULT uart_tx 3 ran 28 0 0 0 0"
    missed = "RESULT uart_tx 6 ran 28 0 0 10 0"
    refused = "RESULT uart_tx 6 refused 9 0 1"
    started = "RESULT uart_tx 6 refused 9 0 0"
    no = "refused: pc 9: spacing"
    assert verdict(True, on_time, chip=True) == "ok"
    assert verdict(False, refused, chip=True, model=no) == "ok"
    assert verdict(True, refused, chip=True, model=no) == "gap"
    assert verdict(True, refused, chip=True) == "MISMATCH"
    assert verdict(True, on_time, chip=True, model=no) == "MISMATCH"
    assert verdict(False, on_time, chip=True) == "pessimism"
    assert verdict(True, missed, chip=True) == "UNSOUND"
    assert verdict(False, missed, chip=True) == "UNSOUND"
    assert verdict(False, started, chip=True, model=no) == "BUG"
    result = dict(kvb.parse(refused), chip=True)
    assert "spacing" in kvb.outcome({"accepted": True, "chip_model": no}, result)
    elsewhere = "refused: pc 10: spacing"
    assert verdict(False, refused, chip=True, model=elsewhere) == "MISMATCH"
    assert verdict(True, refused, chip=True, model=elsewhere) == "MISMATCH"
    aborted = "RESULT uart_tx 6 refused 9 29 1"
    assert verdict(False, aborted, chip=True, model=no) == "inconclusive"


def test_summary():
    variants = [{"firmware": "uart_tx", "k": k, "wait_pc": 5, "slack": 2, "accepted": k < 3}
                for k in range(4)]
    results = [{"firmware": "uart_tx", "k": 0, "board": "ran", "out": 0, "fault0": 0,
                "outcome": "ok accepted, on time"},
               {"firmware": "uart_tx", "k": 1, "board": "refused",
                "outcome": "gap the chip refuses what the kernel accepts"}]
    row = kvb.summary(variants, results).splitlines()[1].split()
    # unsound, pessimism, gap, mismatches
    assert row[-4:] == ["0", "0", "1", "0"]
    results[1]["outcome"] = "inconclusive the chip's check was aborted"
    assert "inconclusive: 1 of 4" in kvb.summary(variants, results)


def test_batch_script():
    variant = {"firmware": "jtag", "k": 1, "words": [1, 2], "certificate": [3]}
    assert "[[\"jtag\", 1, [1, 2], None]]" in kvb.batch_script([variant], chip=False)
    assert "[[\"jtag\", 1, [1, 2], [3]]]" in kvb.batch_script([variant], chip=True)


def command(said, *args, model="accepted", earlier=None, ks=(3,)):
    """Runs the command on a variant for each k, the Pico answering each run with `said`, or
    with its next entry if it is a list. Returns the exit status and the last outcome."""
    kept = kvb.mpremote, kvb.load_bitstream, sys.argv
    runs = []

    def mpremote(*command, log):
        if command[0] == "run":
            runs.append(command)
            assert len(runs) < 10, "the command never gives up"
            return said if isinstance(said, str) else said[len(runs) - 1]
        return ""

    kvb.mpremote, kvb.load_bitstream = mpremote, lambda bitstream, log: None
    try:
        with tempfile.TemporaryDirectory() as where:
            where = pathlib.Path(where)
            variants = [{"firmware": "uart_tx", "k": k, "words": [1], "certificate": [2],
                         "wait_pc": 5, "slack": 2, "accepted": True, "chip_model": model}
                        for k in ks]
            (where / "variants").write_text("\n".join(map(json.dumps, variants)))
            (where / "bit").write_bytes(b"")
            results = where / "results.jsonl"
            if earlier:
                results.write_text(json.dumps(earlier) + "\n")
            sys.argv = ["kernel_vs_board.py", str(where / "variants"), "--bitstream",
                        str(where / "bit"), "--out", str(where), *args]
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    kvb.main()
            except SystemExit as stop:
                rows = results.read_text().splitlines() if results.exists() else []
                return stop.code, json.loads(rows[-1])["outcome"] if rows else None
    finally:
        kvb.mpremote, kvb.load_bitstream, sys.argv = kept


def test_command():
    clean = "RESULT uart_tx 3 ran 28 0 0 0 0\nDONE\n"
    logger = "RESULT uart_tx 3 ran 28 0 0 0 8\n"
    assert command(clean) == (0, "ok accepted, on time")
    status, outcome = command(logger)
    assert status and outcome.startswith("inconclusive"), (status, outcome)
    status, outcome = command(logger, "--chip", model="refused: pc 9: spacing")
    assert status and outcome.startswith("MISMATCH"), (status, outcome)


def test_no_variant_is_no_pass():
    earlier = dict(kvb.parse("RESULT uart_tx 3 ran 28 0 0 0 0"), outcome="ok accepted, on time")
    status, _ = command("DONE\n", "--only", "nonexistent", earlier=earlier)
    assert status


def test_an_empty_batch_gives_up():
    status, _ = command("DONE\n", "--batch", "0")
    assert "three times" in status


def test_a_missing_variant_runs_again():
    line = "RESULT uart_tx %d ran 28 0 0 0 0\n"
    status, _ = command([line % 1 + "DONE\n", line % 0 + "DONE\n"], ks=(0, 1))
    assert status == 0, status
    status, _ = command([line % 1 + "DONE\n"] + ["DONE\n"] * 3, ks=(0, 1))
    assert "three times" in status
    # nor does the wrong variant's result count
    status, _ = command(line % 0 + "DONE\n", "--batch", "1", ks=(0, 1))
    assert "three times" in status


def test_empty_batches_apart_do_not_add_up():
    said = [text for k in range(3)
            for text in ("", "RESULT uart_tx %d ran 28 0 0 0 0\nDONE\n" % k)]
    status, _ = command(said, "--batch", "1", ks=range(3))
    assert status == 0, status


test_outcomes()
test_chip_outcomes()
test_summary()
test_batch_script()
test_broken()
test_command()
test_no_variant_is_no_pass()
test_an_empty_batch_gives_up()
test_a_missing_variant_runs_again()
test_empty_batches_apart_do_not_add_up()
