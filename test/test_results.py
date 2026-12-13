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


if __name__ == "__main__":
    unittest.main()
