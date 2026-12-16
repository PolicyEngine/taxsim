"""Exercise the bounds runner with a fake TAXSIM executable."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


ERROR_A = "Fortran runtime error: A"
ERROR_B = "Fortran runtime error: B"


def exception(error, *ids):
    return {"error": error, "taxsimids": {"case.csv": ids}}


class BoundsTest(unittest.TestCase):
    def run_bounds(self, known, *lines):
        with tempfile.TemporaryDirectory() as tmp:
            tests = Path(tmp)
            runner = tests / "bounds.py"
            shutil.copyfile(Path(__file__).with_name("bounds.py"), runner)
            (tests / "cases").mkdir()
            (tests / "cases/case.csv").write_text("taxsimid,year\n# A comment\n1,2022\n")
            (tests / "bounds-known.json").write_text(json.dumps(known))
            fake = tests / "taxsim"
            stderr = "\n".join(lines)
            fake.write_text(f"#!/bin/sh\ncat >&2 <<'END'\n{stderr}\nEND\nexit 2\n")
            fake.chmod(0o755)
            return subprocess.run(
                [sys.executable, runner, fake], capture_output=True, text=True,
            )

    def test_duplicate_exception(self):
        first = exception(ERROR_A, 1)
        second = exception(ERROR_B, "1")
        for known in (
            {"#1": first, "#2": second},
            {"#2": second, "#1": first},
            {"#2": exception(ERROR_B, 1, 1)},
        ):
            with self.subTest(known=known):
                result = self.run_bounds(known, ERROR_B)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn("Duplicate exception for case.csv taxsimid 1", result.stdout)

    def test_additional_runtime_error(self):
        known = {"#1": exception(ERROR_A, 1)}
        for lines in ((ERROR_A, ERROR_B), (ERROR_B, ERROR_A), (ERROR_A, ERROR_A)):
            with self.subTest(lines=lines):
                result = self.run_bounds(known, *lines)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn("case.csv taxsimid 1 exited with 2", result.stdout)
                self.assertIn("\n".join(lines), result.stdout)

    def test_expected_error_with_backtrace(self):
        known = {"#1": exception(ERROR_A, 1)}
        result = self.run_bounds(known, "At line 12", ERROR_A, "Error termination. Backtrace:")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Checked 1 rows, 1 known failures", result.stdout)


if __name__ == "__main__":
    unittest.main()
