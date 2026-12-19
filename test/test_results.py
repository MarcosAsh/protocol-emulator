# SPDX-License-Identifier: Apache-2.0
import unittest
from unittest.mock import patch

import results


class RtlTests(unittest.TestCase):
    def setUp(self):
        self.claim = next(c for _, group in results.CLAIMS for c in group
                          if c.read is results.rtl_tests)
        self.logs = {
            "test": ["** TESTS=52 PASS=51 FAIL=0 SKIP=1 **"],
            "replay": ["** TESTS=27 PASS=27 FAIL=0 SKIP=0 **",
                       "COCOTB_RESULTS_FILE=results_carrier_check.xml",
                       "** TESTS=3 PASS=3 FAIL=0 SKIP=0 **"],
        }

    def report(self):
        jobs = [{"id": name, "name": name, "conclusion": "success"} for name in self.logs]
        run = {"databaseId": 1, "conclusion": "success"}

        def log(name):
            return [(None, line) for line in self.logs[name]]

        with (patch.object(results, "runs", return_value=[run]),
              patch.object(results, "jobs", return_value=jobs),
              patch.object(results, "seconds", return_value=1),
              patch.object(results, "log", side_effect=log)):
            return results.row(self.claim)

    def test_counts_replay_and_excludes_carrier(self):
        row = self.report()
        self.assertEqual(row.status, "simulated")
        self.assertEqual(row.passes, 78)

    def test_needs_both_jobs(self):
        del self.logs["replay"]
        self.assertEqual(self.report().status, "not verified")

    def test_carrier_alone_cannot_pass_for_replay(self):
        self.logs["replay"].pop(0)
        self.assertEqual(self.report().status, "not verified")


class BoardTests(unittest.TestCase):
    def report(self, names):
        claims = [c for _, group in results.CLAIMS for c in group
                  if c.target == "demo/witness.py check test/board/*/"]
        run = {"databaseId": 1, "url": "run"}
        lines = [(None, f"{'PARTIAL' if name == 'lin' else 'PASS'} {name}: capture")
                 for name in names]
        evaluation = (run, [{"name": "decode"}], True)
        with (patch.object(results.Claim, "evaluate", return_value=evaluation),
              patch.object(results, "step_lines", return_value=lines),
              patch.object(results, "seconds", return_value=1)):
            return {id(c): results.row(c) for c in claims}

    def test_headline_counts_every_recording_once(self):
        rows = self.report(results.BOARD)
        headline = results.headline(rows)
        self.assertIn(f">{len(results.BOARD)}</a>", headline)
        self.assertEqual(results.headline(dict(reversed(rows.items()))), headline)
        self.assertEqual(sorted(r.passes for r in rows.values()),
                         [len(results.HELD_OUT), len(results.BOARD)])
        for row in rows.values():
            self.assertIn("partial: lin", row.note)
            self.assertIn("rechecked", row.evidence())

    def test_repeated_line_counts_once(self):
        rows = self.report(results.BOARD + ["lin"])
        self.assertIn(f">{len(results.BOARD)}</a>", results.headline(rows))
        for row in rows.values():
            self.assertEqual(row.note.count("lin"), 1)

    def test_partial_and_failure_stay_visible_after_a_pass(self):
        verdicts = ["PASS", "PARTIAL", "FAIL", "PASS"]
        result = results.board(["lin"])([(None, f"{v} lin: header") for v in verdicts])
        self.assertEqual((result.passes, result.wrong), (1, 1))
        self.assertIn("partial: lin", result.note)

    def test_held_out_alone_cannot_stand_in_for_the_board(self):
        self.assertEqual(results.headline(self.report(results.HELD_OUT)), "")


if __name__ == "__main__":
    unittest.main()
