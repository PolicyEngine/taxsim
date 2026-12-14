"""Exercise both command-line checkers with synthetic inputs and executables."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
INPUT = "taxsimid,year,state,mstat,idtl\n"
HEADER = 'taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar,tfica,"cd2026120313"\n'


def row(tid=7, state=5, tax=10):
    return f"{tid}.,2024,{state},{tax},2,0,0,0,0,0,0\n"


class CommandTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def executable(self, script, name="taxsim"):
        path = self.root / name
        path.write_text(f"#!{sys.executable}\nimport sys\ndata = sys.stdin.read()\n" + script)
        path.chmod(0o755)
        return path

    def invoke(self, *args, **env):
        return subprocess.run([sys.executable, *args], cwd=self.root, text=True,
                              capture_output=True, env={**os.environ, **env}, timeout=30)


class RunnerTest(CommandTest):
    def setUp(self):
        super().setUp()
        tests = self.root / "tests"
        for directory in ("cases", "expected", "pe"):
            (tests / directory).mkdir(parents=True)
        self.runner = shutil.copy(ROOT / "tests/run.py", tests)
        self.case = tests / "cases/a.csv"
        self.case.write_text(INPUT + "7,2024,5,1,0\n")
        self.snapshot = tests / "expected/a.csv"
        self.snapshot.write_text(HEADER + row())
        self.pe = tests / "pe/a.csv"

    def fake(self, script):
        # Satisfy the built-in rejection and verbose checks in successful runs.
        detail = (HEADER.split('"')[0] + ",".join(f"v{i}" for i in range(10, 42))
                  + ',staxbc,srebate,senergy,sctc,sptcr,samt,qbid,niit,addmed,cares,actc,"cd2026120313"\n')
        michigan = detail + "1.,2021,23" + ",0" * 51 + "\n"
        return self.executable(f"""
if '1976' in data or 'mtr' in data:
    if '1,2021,23,' in data:
        sys.stdout.write({michigan!r})
    if '1976' in data:
        print(' TAXSIM: State tax calculator available 1977+ only')
        sys.exit(1)
    print('Basic Output')
    sys.exit(0)
""" + script)

    def reject(self, script, reason):
        before = self.snapshot.read_bytes()
        result = self.invoke(self.runner, self.fake(script), "--update")
        self.assertEqual(result.returncode, 1, result)
        self.assertIn(reason, result.stderr)
        self.assertNotIn("Traceback", result.stderr)
        self.assertNotIn("TOTAL:", result.stdout)
        self.assertEqual(self.snapshot.read_bytes(), before)

    def test_process_failures(self):
        self.reject("sys.exit(7)", "exit status 7")
        good = f"sys.stdout.write({(HEADER + row())!r})\n"
        self.reject(good + "sys.exit(2)", "exit status 2")
        self.reject(good + "print('warning', file=sys.stderr)", "warning")

    def test_invalid_output(self):
        for reason, output in [
            ("header", ""),
            ("header", HEADER.replace("fiitax", "bad") + row()),
            ("missing row", HEADER),
            ("columns", HEADER + row().rstrip() + ",0\n"),
            ("columns", HEADER + "7.,2024,5,10,2\n"),
            ("invalid fiitax", HEADER + row(tax="NaN")),
            ("invalid fiitax", HEADER + row(tax="Inf")),
            ("unexpected extra", HEADER + row() * 2),
            ("expected row", HEADER + row(tid=8)),
            ("expected row", HEADER + row(state=6)),
        ]:
            with self.subTest(output=output):
                self.reject(f"sys.stdout.write({output!r})", reason)

    def test_timeout(self):
        exe = self.fake("import time\ntime.sleep(30)")
        before = self.snapshot.read_bytes()
        result = self.invoke("-c", "import sys; sys.path.insert(0, 'tests'); "
                             "import run; run.TIMEOUT = 0.2; run.main()", exe, "--update")
        self.assertIn("timed out", result.stderr)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(self.snapshot.read_bytes(), before)

    def test_late_crash_preserves_earlier_snapshot(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        second = self.snapshot.with_name("b.csv")
        second.write_text(HEADER + row(tid=8))
        script = "if '8,2024' in data: sys.exit(4)\n"
        self.reject(script + f"sys.stdout.write({(HEADER + row(tax=20))!r})", "b.csv")
        self.assertEqual(second.read_text(), HEADER + row(tid=8))

    def test_reports_every_failing_case(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        self.snapshot.with_name("b.csv").write_text(HEADER + row(tid=8))
        result = self.invoke(self.runner, self.fake("sys.exit(3)"))
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("a.csv: ", result.stderr)
        self.assertIn("b.csv: ", result.stderr)

    def test_duplicate_id_replaces_an_expected_row(self):
        self.case.write_text(INPUT + "7,2024,5,1,0\n8,2024,5,1,0\n")
        self.snapshot.write_text(HEADER + row() + row(tid=8))
        self.reject(f"sys.stdout.write({(HEADER + row() * 2)!r})", "taxsimid 8")

    def test_all_states(self):
        self.case.write_text(INPUT + "7,2024,-1,1,0\n")
        states = [row(state=s) for s in range(1, 52)]
        expected = HEADER + "".join(states)
        self.snapshot.write_text(expected)
        # Keep the row count and last ID correct while duplicating state 2.
        bad = expected.replace(states[0], states[1])
        self.reject(f"sys.stdout.write({bad!r})", "state 1")
        changed = expected.replace(states[0], row(state=1, tax=30))
        exe = self.fake(f"sys.stdout.write({changed!r})")
        result = self.invoke(self.runner, exe)
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("state 1)", result.stdout)
        self.assertIn("fiitax 10 -> 30", result.stdout)
        self.assertEqual(self.snapshot.read_text(), expected)
        result = self.invoke(self.runner, exe, "--update")
        self.assertEqual(result.returncode, 0, result)
        self.assertIn("fiitax 10 -> 30", result.stdout)
        self.assertEqual(self.snapshot.read_text(), changed)

    def test_repeated_input_id_keeps_both_positions(self):
        self.case.write_text(INPUT + "7,2024,5,1,0\n7,2024,5,1,0\n")
        self.snapshot.write_text(HEADER + row() + row(tax=20))
        changed = HEADER + row(tax=30) + row(tax=20)
        result = self.invoke(self.runner, self.fake(f"sys.stdout.write({changed!r})"))
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("row 1 (taxsimid 7", result.stdout)
        self.assertIn("fiitax 10 -> 30", result.stdout)

    def test_policyengine_scores_only_matched_rows(self):
        self.case.write_text(INPUT + "".join(f"{i},2024,5,1,0\n" for i in range(1, 5)))
        output = HEADER + "".join(row(tid=i) for i in range(1, 5))
        self.snapshot.write_text(output)
        self.pe.write_text(HEADER + row(tid=1) + row(tid=2, tax=12) + row(tid=4, tax=""))
        result = self.invoke(self.runner, self.fake(f"sys.stdout.write({output!r})"))
        self.assertEqual(result.returncode, 0, result)
        self.assertIn("1/2 rows agree with PolicyEngine, 1 disagree, 2 unscored", result.stdout)


class CensusTest(CommandTest):
    def setUp(self):
        super().setUp()
        self.stem = self.root / "2024-CA-001"
        self.inputs = self.stem.with_suffix(".json")
        self.inputs.write_text(json.dumps([{"input": {"taxsimid": i}} for i in (7, 8)]))
        self.output = HEADER + row() + row(tid=8)
        self.reference = self.stem.with_suffix(".pe.csv")
        self.reference.write_text(self.output)
        self.good = self.executable(f"sys.stdout.write({self.output!r})", "good")

    def compare(self, old, new, *args):
        result = self.invoke(ROOT / "tools/census_check.py", old, new, *args,
                             CENSUS_BATCHES=str(self.root), CENSUS_PE=str(self.root))
        self.assertNotIn("Traceback", result.stderr)
        return result

    def test_complete_and_empty(self):
        result = self.compare(self.good, self.good)
        self.assertEqual(result.returncode, 0, result)
        self.assertIn("records: 2", result.stdout)
        self.inputs.unlink()
        result = self.compare(self.good, self.good)
        self.assertEqual(result.returncode, 1)
        self.assertIn("No records compared", result.stderr)

    def test_either_build_can_fail(self):
        for script, reason in [
            ("sys.exit(3)", "exited 3"),
            (f"sys.stdout.write({self.output!r})\nprint('warning', file=sys.stderr)", "warning"),
            (f"sys.stdout.write({(HEADER + row())!r})", "missing IDs [8]"),
            (f"sys.stdout.write({(HEADER + row() * 2)!r})", "duplicate taxsimid"),
        ]:
            bad = self.executable(script)
            for side, old, new in [("old", bad, self.good), ("new", self.good, bad)]:
                with self.subTest(side=side, reason=reason):
                    result = self.compare(old, new)
                    self.assertEqual(result.returncode, 1, result)
                    self.assertIn(side, result.stderr)
                    self.assertIn(reason, result.stderr)

    def test_missing_from_both_builds_or_reference(self):
        partial = self.executable(f"sys.stdout.write({(HEADER + row())!r})")
        result = self.compare(partial, partial)
        self.assertEqual(result.returncode, 1)
        self.assertIn("old missing IDs [8]", result.stderr)
        self.assertIn("new missing IDs [8]", result.stderr)
        self.reference.write_text(HEADER + row(tid=8))
        result = self.compare(self.good, self.good)
        self.assertEqual(result.returncode, 1)
        self.assertIn("PolicyEngine missing IDs [7]", result.stderr)


if __name__ == "__main__":
    unittest.main()
