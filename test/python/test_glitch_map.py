# SPDX-License-Identifier: Apache-2.0
# Checks how demo/glitch_map.py reads the Pico's lines. A frame agrees with the rows only
# when its bytes and its framing error both do, and a fault is never an agreement.
import contextlib
import io
import json
import pathlib
import sys
import tempfile

sys.path.insert(0, sys.argv[1])
import glitch_map as gm


def verdict(predict, framing_error, line):
    return gm.verdict({"predict": predict, "framing_error": framing_error}, gm.parse(line))


def test_verdicts():
    assert verdict([0xFE], False, "RESULT 24 0 0 0 fe") == "ok"
    assert verdict([0xFE], False, "RESULT 24 0 0 0 ff") == "DIFFERS"
    assert verdict([0xFF], True, "RESULT 150 0 1 0 ff") == "ok"
    assert verdict([0xFF], True, "RESULT 150 0 0 0 ff") == "DIFFERS"
    assert verdict([0xFF, 0xFF], False, "RESULT 160 1 0 0 ff ff") == "ok"
    assert verdict([0xFF, 0xFF], False, "RESULT 160 1 0 0 ff") == "DIFFERS"
    assert verdict([0xFF], False, "RESULT 30 0 0 8 ff") == "FAULT 8"
    refused = {"predict": [0xFF], "framing_error": False, "refused": True}
    assert gm.verdict(refused, gm.parse("RESULT 152 0 0 4000 ff")) == "ok"
    assert gm.verdict(refused, gm.parse("RESULT 152 0 0 0 ff")) == "DIFFERS"
    assert verdict([0xFF], False, "RESULT 152 0 0 4000 ff") == "DIFFERS"
    assert gm.parse("DONE") is None


def test_summary():
    images = [{"k": k, "predict": [0xFF], "framing_error": False} for k in (23, 25)]
    images.insert(1, {"k": 24, "predict": [0xFE], "framing_error": False})
    results = [dict(gm.parse(line), verdict="ok")
               for line in ("RESULT 23 0 0 0 ff", "RESULT 24 0 0 0 fe", "RESULT 25 0 0 0 ff")]
    text = gm.summary(images, results)
    assert "23        ff                  ff\n24        fe" in text, text
    assert "3 frames over 3 of 3 k: 3 as the rows say, 0 not" in text
    assert "bit 0 cleared at k = 24\n" in text


def test_status():
    assert gm.status([{"verdict": "ok"}]) == 0
    for results in ([{"verdict": "ok"}, {"verdict": "DIFFERS"}], [{"verdict": "FAULT 8"}], []):
        assert gm.status(results) == 1, results


def test_batch_script():
    head = {"receiver": [1, 2], "config": {"in_base": 20},
            "check": {"certificate": [4], "loaded": None, "single_edge": True}}
    image = {"k": 17, "words": [3], "config": {"set_base": 20}, "check": {"certificate": [5]}}
    script = gm.batch_script(head, [image], 2)
    assert "def run(" in script
    assert "run(spi.transfer, [1, 2], {'in_base': 20}, " \
        "{'certificate': [4], 'loaded': None, 'single_edge': True}, " \
        "[[17, [3], {'set_base': 20}, {'certificate': [5]}]], frames=2)" in script


def command(said, frames, ks=(17,)):
    """Runs the command on an image for each k, the Pico answering each run with `said`, or
    with its next entry if it is a list. Returns the exit status."""
    kept = gm.mpremote, gm.load_bitstream, sys.argv
    runs = []

    def mpremote(*command, log):
        if command[0] == "run":
            runs.append(command)
            assert len(runs) < 10, "the command never gives up"
            return said if isinstance(said, str) else said[len(runs) - 1]
        return ""

    gm.mpremote, gm.load_bitstream = mpremote, lambda bitstream, log: None
    try:
        with tempfile.TemporaryDirectory() as where:
            where = pathlib.Path(where)
            head = {"receiver": [1], "config": {}, "check": {}}
            images = [{"k": k, "words": [3], "config": {}, "check": {}, "predict": [0xFF],
                       "framing_error": False} for k in ks]
            (where / "images").write_text("\n".join(map(json.dumps, [head] + images)))
            (where / "bit").write_bytes(b"")
            sys.argv = ["glitch_map.py", str(where / "images"), "--bitstream",
                        str(where / "bit"), "--out", str(where), "--frames", str(frames), "--batch", "1"]
            try:
                with contextlib.redirect_stdout(io.StringIO()):
                    gm.main()
            except SystemExit as stop:
                return stop.code
    finally:
        gm.mpremote, gm.load_bitstream, sys.argv = kept


def test_an_unfinished_image_gives_up():
    frame = "RESULT 17 0 0 0 ff\n"
    assert command(frame * 2 + "DONE\n", 2) == 0
    assert "three times" in command("DONE\n", 0)
    assert "three times" in command(frame, 2)


def test_empty_batches_apart_do_not_add_up():
    said = [text for k in range(3) for text in ("", "RESULT %d 0 0 0 ff\nDONE\n" % k)]
    assert command(said, 1, ks=range(3)) == 0


test_verdicts()
test_summary()
test_batch_script()
test_status()
test_an_unfinished_image_gives_up()
test_empty_batches_apart_do_not_add_up()
