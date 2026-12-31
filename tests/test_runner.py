"""Exercise both command-line checkers with synthetic inputs and executables."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
INPUT = "taxsimid,year,state,mstat,idtl\n"
HEADER = 'taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar,tfica,"cd2026120313"\n'
WARNING = ("TAXSIM warning: no convergence after 21 passes for record 1 "
           "taxsimid=7. year=2024 state=5\n")

DETAIL = (HEADER.split('"')[0] + ",".join(f"v{i}" for i in range(10, 42))
          + ',staxbc,srebate,senergy,sctc,sptcr,samt,qbid,niit,addmed,cares,actc,"cd2026120313"\n')
MICHIGAN = DETAIL + "1.,2021,23" + ",0" * 51 + "\n"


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
                              capture_output=True, env={**os.environ, **env}, timeout=120)


class RunnerTest(CommandTest):
    def setUp(self):
        super().setUp()
        tests = self.root / "tests"
        for directory in ("cases", "expected", "pe"):
            (tests / directory).mkdir(parents=True)
        self.runner = tests / "runner.py"
        self.configure()
        self.case = tests / "cases/a.csv"
        self.case.write_text(INPUT + "7,2024,5,1,0\n")
        self.snapshot = tests / "expected/a.csv"
        self.snapshot.write_text(HEADER + row())
        self.pe = tests / "pe/a.csv"

    def configure(self, checks=(), setup=""):
        # Run the CLI against temporary fixtures and only the probes under test.
        self.runner.write_text(f"""
from pathlib import Path
import sys
sys.path.insert(0, {str(ROOT / "tests")!r})
import run
run.TESTS = Path(__file__).parent
run.INPUT_CHECKS = tuple(getattr(run, name) for name in {checks!r})
run.TAX_CHECKS = ()
{setup}
try:
    run.main()
except OSError as err:
    sys.exit(str(err))
""")

    def reject(self, script, reason):
        before = self.snapshot.read_bytes()
        result = self.invoke(self.runner, self.executable(script), "--update")
        self.assertEqual(result.returncode, 1, result)
        self.assertIn(reason, result.stderr)
        self.assertNotIn("Traceback", result.stderr)
        self.assertNotIn("TOTAL:", result.stdout)
        self.assertEqual(self.snapshot.read_bytes(), before)
        return result

    def test_process_failures(self):
        self.reject("sys.exit(7)", "exit status 7")
        good = f"sys.stdout.write({(HEADER + row())!r})\n"
        self.reject(good + "sys.exit(2)", "exit status 2")
        self.reject(good + "print('warning', file=sys.stderr)", "warning")
        self.reject(good + "print(' ', file=sys.stderr)", r"stderr: ' \n'")

    def test_stderr_snapshot_requires_an_exact_match_and_can_be_refreshed(self):
        warning = self.snapshot.with_suffix(".stderr")
        warning.write_text(WARNING)
        exe = self.executable(f"sys.stdout.write({(HEADER + row())!r})\n"
                              f"sys.stderr.write({WARNING!r})")
        self.assertEqual(self.invoke(self.runner, exe).returncode, 0)
        warning.write_text(WARNING.rstrip() + " \n")
        result = self.invoke(self.runner, exe)
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("a.stderr", result.stderr)
        self.assertEqual(self.invoke(self.runner, exe, "--update").returncode, 0)
        self.assertEqual(warning.read_text(), WARNING)

    def test_warning_snapshot_cannot_authorize_other_diagnostics(self):
        warning = self.snapshot.with_suffix(".stderr")
        warning.write_text(WARNING)
        for stderr in ("STOP 1\n", WARNING + "STOP 1\n", "ERROR STOP 2\n",
                       "TAXSIM warning: unexpected diagnostic\n"):
            with self.subTest(stderr=stderr):
                self.reject(f"sys.stdout.write({(HEADER + row(tax=20))!r})\n"
                            f"sys.stderr.write({stderr!r})", stderr.splitlines()[-1])
                self.assertEqual(warning.read_text(), WARNING)

    def test_saved_stop_is_invalid_even_on_an_exact_match(self):
        warning = self.snapshot.with_suffix(".stderr")
        warning.write_text("STOP 1\n")
        exe = self.executable(f"sys.stdout.write({(HEADER + row())!r})\n"
                              "print('STOP 1', file=sys.stderr)")
        for args in ((), ("--update",)):
            with self.subTest(args=args):
                result = self.invoke(self.runner, exe, *args)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("STOP 1", result.stderr)
                self.assertEqual(warning.read_text(), "STOP 1\n")

    def test_floating_point_notes_cannot_be_snapshotted(self):
        note = "Note: The following floating-point exceptions are signalling: IEEE_DENORMAL\n"
        warning = self.snapshot.with_suffix(".stderr")
        script = f"sys.stdout.write({(HEADER + row())!r})\nsys.stderr.write({note!r})"
        warning.write_text(note)
        self.assertEqual(self.invoke(self.runner, self.executable(script)).returncode, 1)
        warning.write_text("warning\n")
        self.reject(script, "IEEE_DENORMAL")
        self.assertEqual(warning.read_text(), "warning\n")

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

    def test_wrong_or_extra_rejection_diagnostic_blocks_updates(self):
        self.configure(("check_state_year",))
        for terminal in ("Abandoning processing : 21", "Abandoning processing : 160",
                         "Another error\n TAXSIM: Abandoning processing : 16"):
            with self.subTest(terminal=terminal):
                self.reject(f"""
if "1976" not in data:
    sys.stdout.write({(HEADER + row(tax=20))!r})
    sys.exit(0)
if "1,2021,23" in data:
    sys.stdout.write({MICHIGAN!r})
print(" TAXSIM: State tax calculator available 1977+ only")
print(" TAXSIM: Logical Record Number :", int("1,2021,23" in data))
print(" TAXSIM: Law Year : 1976")
print(" TAXSIM: State id (SOI/FIPS) : 5 0")
print(" TAXSIM: Data record, as converted:")
print(" TAXSIM: taxsimid 2 year 1976 state 5 mstat 0")
for i in range(12):
    print(" TAXSIM: a 0 b 0 c 0 d 0")
print(" TAXSIM: psemp 0 ssemp 0 statefip 0 charcash 0")
print(" TAXSIM: charprop 0")
print(" TAXSIM:", {terminal!r})
print(" TAXSIM: Taxsimtest version of : 2026120313")
print("STOP 1", file=sys.stderr)
sys.exit(1)
""", "pre-1977")

    def test_federal_rejection_must_end_without_a_result(self):
        self.configure(("check_federal_year",))
        for suffix, stop in [(HEADER + row(tid=1, state=0).replace("2024", "1959"), "STOP 1\n"),
                             ("", ""), ("", "STOP 1\nextra\n")]:
            with self.subTest(suffix=suffix, stop=stop):
                self.reject(f"""
if data.startswith({INPUT!r}):
    sys.stdout.write({(HEADER + row(tax=20))!r})
    sys.exit(0)
year = data.splitlines()[1].split(",")[1]
print(" TAXSIM: Federal tax calculator available 1960 - 2025 only.")
print(" TAXSIM: Logical Record Number : 0")
print(" TAXSIM: Law Year :", year)
print(" TAXSIM: State id (SOI/FIPS) : 0 0")
print(" TAXSIM: Data record, as converted:")
print(" TAXSIM: taxsimid 1 year", year, "state 0 mstat 1")
for i in range(12):
    print(" TAXSIM: a 0 b 0 c 0 d 0")
print(" TAXSIM: psemp 0 ssemp 0 statefip 0 charcash 0")
print(" TAXSIM: charprop 0")
print(" TAXSIM: Abandoning processing : 14")
print(" TAXSIM: Taxsimtest version of : 2026120313")
sys.stdout.write({suffix!r})
sys.stderr.write({stop!r})
sys.exit(1)
""", "check_federal_year")

    def test_padded_rejection_shows_the_extra_space(self):
        self.configure(("check_federal_year",))
        self.reject(f"""
if data.startswith({INPUT!r}):
    sys.stdout.write({(HEADER + row(tax=20))!r})
    sys.exit(0)
print("STOP 1 ", file=sys.stderr)
sys.exit(1)
""", r"exit status 1, stderr: 'STOP 1 \n'")

    def test_truncated_verbose_reports_block_updates(self):
        for check in ("check_verbose", "check_get"):
            with self.subTest(check=check):
                self.configure((check,))
                self.reject(f"""
if data.startswith({INPUT!r}):
    sys.stdout.write({(HEADER + row(tax=20))!r})
else:
    if "1,2021,23" in data:
        sys.stdout.write({MICHIGAN!r})
    print("Basic Output:")
""", "Expected verbose report")

    def test_verbose_identity_and_terminal_fields(self):
        self.configure(("check_get",))
        fields = [*range(4, 30), 42, 43, 44]
        components = """(taxpayer earned income)
Regular Income Tax
Bracket rate from X,Y or Z 10.00
Deduction Phaseout: 0.00
Exemption Phaseout: 0.00
Social Security Phasein: 0.00
Child Tax Credit: 0.00
Child Care Credit: 0.00
Refundable Part of CTC: 0.00
Earned Income Credit: 0.00
Surtax on 15% bracket: 0.00
Exemption Surtax: 0.00
Unemployment Insurance: 0.00
Elderly Credit: 0.00
Percentage Std Deduction: 0.00
Medicare tax on Unearned Inco 0.00
Cares Recovery Rebates: 0.00
Alternative Minimum Income Tax
AMT Bracket Rate 26.00
AMT Phaseout 0.00
Only Regular Tax Relevant
"""
        report = ("Basic Output:\n1. Record ID: 1.\n2. Year: 2025\nState not specified\n"
                  + "".join(f"{i}. Amount 0.00 0.00\n" for i in fields)
                  + "Inflation adjustment 0.00 0.00\n"
                  + "Total Credits 0.00 0.00\n"
                  + "Decomposition of Federal Marginal Rate\n" + components
                  + "Total Marginal Rate: 0.00\n"
                    "FICA (selected mtr): 0.00")

        def script(output):
            return f"""
if data.startswith({INPUT!r}):
    sys.stdout.write({(HEADER + row(tax=20))!r})
else:
    print({output!r})
"""

        result = self.invoke(self.runner, self.executable(script(report)), "--inputs-only")
        self.assertEqual(result.returncode, 0, result)
        for line in ("Total Credits NaN 0.00", "Total Credits 0.00 -Inf",
                     "QBI deduction +Infinity 0.00", "Rebate 0.00 1e999",
                     "Additional CTC************ 0.00", "Total Credits 0.00 ****"):
            with self.subTest(line=line):
                bad = report.replace("Total Credits 0.00 0.00", line)
                self.reject(script(bad), line)
        for bad in (report.replace("ID: 1.", "ID: 2."), report.replace("2025", "2024"),
                    report.replace("10. Amount 0.00", "10. Amount NaN"),
                    report.replace("10. Amount 0.00 0.00\n", ""), report[:-1],
                    report.replace(components, ""),
                    report.replace("Total Marginal Rate:",
                                   "Not in the parts above: 5.50\nTotal Marginal Rate:"),
                    report.replace("Elderly Credit: 0.00\n", ""),
                    report.replace("AMT Phaseout 0.00\n", ""),
                    report.replace("Elderly Credit: 0.00\n",
                                   "Elderly Credit: 0.00\nDependent Care Credit: 300.00\n"),
                    report.replace("Z 10.00", "Z NaN"),
                    report.replace("Rate 26.00", "Rate 1e999"),
                    report.replace("FICA (selected mtr)", "extra line\nFICA (selected mtr)")):
            with self.subTest(report=bad):
                self.reject(script(bad), "verbose")
        note = "Note: The following floating-point exceptions are signalling: IEEE_INVALID_FLAG"
        self.reject(script(report + "\n" + note), "IEEE_INVALID_FLAG")

    def test_timeout(self):
        self.configure(setup="run.TIMEOUT = 0.2")
        self.reject("import time\ntime.sleep(30)", "timed out")

    def test_underscores_are_not_numeric(self):
        self.reject(f"sys.stdout.write({(HEADER + row(tax='1_0'))!r})", "invalid fiitax")
        bad = HEADER + row().replace("7.,", "7_,")
        self.reject(f"sys.stdout.write({bad!r})", "invalid taxsimid")

    def test_malformed_input_amount_cannot_become_a_fixture(self):
        self.case.write_text("taxsimid,year,state,mstat,idtl,pwages\n7,2024,5,1,0,1_0\n")
        self.reject(f"sys.stdout.write({(HEADER + row(tax=20))!r})", "invalid pwages")

    def check_score(self, output, reference, *, agree, scored, unscored):
        self.snapshot.write_text(output)
        self.pe.write_text(reference)
        exe = self.executable(f"sys.stdout.write({output!r})")
        result = self.invoke(self.runner, exe)
        self.assertEqual(result.returncode, 0, result)
        self.assertIn(f"TOTAL: {agree}/{scored} rows agree with PolicyEngine, "
                      f"{scored - agree} disagree, {unscored} unscored", result.stdout)

    def test_duplicate_reference_columns_are_unscored(self):
        for repeated in ("fiitax", " fiitax", "fiitax\t"):
            with self.subTest(repeated=repeated):
                header = HEADER.replace("fiitax,", f"{repeated},fiitax,")
                reference = header + row().replace(",10,", ",999,10,")
                self.check_score(HEADER + row(), reference, agree=0, scored=0, unscored=1)

    def test_duplicate_output_columns_block_updates(self):
        duplicate = HEADER.replace("fica,", "fica,fica,", 1) + row().rstrip() + ",0\n"
        self.reject(f"sys.stdout.write({duplicate!r})", "duplicate")

    def test_duplicate_case_columns_block_updates(self):
        for repeated in ("statefip", " statefip", "statefip "):
            with self.subTest(repeated=repeated):
                self.case.write_text(f"taxsimid,year,state,mstat,idtl,{repeated},statefip\n"
                                     "7,2024,0,1,0,87,0\n")
                self.reject(f"sys.stdout.write({(HEADER + row(state=0, tax=20))!r})", "duplicate")

    def test_unique_padded_input_column_retains_its_meaning(self):
        self.case.write_text("taxsimid,year,state,mstat,idtl, statefip\t\n7,2024,0,1,0,6\n")
        exe = self.executable(f"sys.stdout.write({(HEADER + row())!r})")
        result = self.invoke(self.runner, exe)
        self.assertEqual(result.returncode, 0, result)

    def test_last_field_is_data_only_the_header_name_can_change(self):
        for name, ok in (("cd2026120414", True), ("taxsim_75_0_0", True),
                         ("taxsim_75_0_0_rc_1", True), ("taxsim_75_0", False),
                         ("taxsim_75_0_0_", False), ("taxsim_75_0_0_RC", False)):
            with self.subTest(name=name):
                changed = HEADER.replace("cd2026120313", name)
                exe = self.executable(f"sys.stdout.write({(changed + row())!r})")
                self.assertEqual(self.invoke(self.runner, exe).returncode == 0, ok)
        changed = HEADER.replace("2026120313", "2026120414")
        bad = changed + row().rstrip()[:-1] + "88\n"
        script = f"sys.stdout.write({bad!r})"
        result = self.invoke(self.runner, self.executable(script))
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("trailer", result.stderr)
        self.reject(script, "trailer")

    def test_invalid_statefip_cannot_become_a_fixture(self):
        for state, fips in ((0, 87), (0, -1), (5, 56), (5, 3), (-1, 6)):
            with self.subTest(state=state, statefip=fips):
                self.case.write_text("taxsimid,year,state,mstat,idtl,statefip\n"
                                     f"7,2024,{state},1,0,{fips}\n")
                states = range(1, 52) if state == -1 else [state]
                output = HEADER + "".join(row(state=s, tax=20) for s in states)
                self.reject(f"sys.stdout.write({output!r})", "statefip")

    def pair_executable(self, a, b):
        return self.executable(f"""
if '8,2024' in data:
    sys.stdout.write({(HEADER + row(tid=8, tax=b))!r})
else:
    sys.stdout.write({(HEADER + row(tax=a))!r})
""", f"taxsim-{a}-{b}")

    def update_pair(self, setup=""):
        self.configure(setup=setup)
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        self.snapshot.with_name("b.csv").write_text(HEADER + row(tid=8))
        self.snapshot.with_name("unchanged").write_text("keep")
        return self.invoke(self.runner, self.pair_executable(20, 20), "--update")

    def check_pair(self, tax):
        tests = self.snapshot.parent.parent
        self.assertEqual({p.name for p in tests.iterdir()},
                         {"cases", "expected", "pe", "runner.py"})
        self.assertEqual({p.name: p.read_text() for p in self.snapshot.parent.iterdir()}, {
            "a.csv": HEADER + row(tax=tax),
            "b.csv": HEADER + row(tid=8, tax=tax),
            "unchanged": "keep",
        })

    def test_update_replaces_the_set(self):
        result = self.update_pair()
        self.assertEqual(result.returncode, 0, result)
        self.check_pair(20)

    def test_update_refuses_symlinked_snapshot_directory(self):
        expected = self.snapshot.parent
        target = expected.rename(self.root / "outside")
        expected.symlink_to(target, target_is_directory=True)
        self.reject(f"sys.stdout.write({(HEADER + row(tax=20))!r})", str(expected))
        self.assertTrue(expected.is_symlink())
        self.assertEqual((target / "a.csv").read_text(), HEADER + row())

    def test_update_refuses_symlinked_snapshots_even_if_unchanged(self):
        warning = self.snapshot.with_suffix(".stderr")
        warning.write_text(WARNING)
        script = (f"sys.stdout.write({(HEADER + row(tax=20))!r})\n"
                  f"sys.stderr.write({WARNING!r})")
        for path in (self.snapshot, warning):
            with self.subTest(path=path):
                before = path.read_bytes()
                target = path.rename(self.root / path.name)
                path.symlink_to(target)
                self.reject(script, str(path))
                self.assertTrue(path.is_symlink())
                self.assertEqual(target.read_bytes(), before)
                path.unlink()
                target.rename(path)

    def test_update_refuses_linked_siblings_when_only_target_changes(self):
        self.case.with_name("b.csv").write_text(INPUT + "7,2024,5,2,0\n")
        target = self.snapshot.rename(self.snapshot.with_name("b.csv"))
        script = (f"sys.stdout.write({(HEADER + row(tax=20))!r} if '5,2,0' in data "
                  f"else {(HEADER + row())!r})")
        for link in ("symlink", "hard-link"):
            with self.subTest(link=link):
                if link == "symlink":
                    self.snapshot.symlink_to(target.name)
                else:
                    os.link(target, self.snapshot)
                self.reject(script, link)
                self.assertTrue(self.snapshot.samefile(target))
                self.assertEqual(target.read_text(), HEADER + row())
                self.snapshot.unlink()

    def test_comparison_works_without_fcntl_on_windows(self):
        # Stub the executable so this test also runs without POSIX shebangs.
        self.configure(setup=f"""
sys.platform = "win32"
sys.modules["fcntl"] = None
def execute(*args, **kwargs):
    return run.subprocess.CompletedProcess(args, 0, {(HEADER + row())!r}, "")
run.execute = execute
""")
        result = self.invoke(self.runner)
        self.assertEqual(result.returncode, 0, result)
        self.assertIn("Output matches", result.stdout)
        update = self.invoke(self.runner, "--update")
        self.assertEqual(update.returncode, 1, update)
        self.assertIn("Atomic snapshot updates require", update.stderr)

    def test_comparison_cannot_span_an_update(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        second = self.snapshot.with_name("b.csv")
        second.write_text(HEADER + row(tid=8))
        self.configure(setup="""
original = run.differences
def pause_after_first(path, new):
    yield from original(path, new)
    if path.name == "a.csv":
        print("ready", flush=True)
        sys.stdin.readline()
if "pause" in sys.argv:
    sys.argv.remove("pause")
    run.differences = pause_after_first
""")
        # The paused reader would match (10, 20) only if it saw the first
        # file before publication of (20, 20) and the second file after it.
        with subprocess.Popen(
            [sys.executable, self.runner, self.pair_executable(10, 20), "pause"],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True,
        ) as reader:
            self.assertEqual(reader.stdout.readline().strip(), "ready")
            other = self.invoke(self.runner, self.pair_executable(10, 10))
            writer = self.invoke(self.runner, self.pair_executable(20, 20), "--update")
            output, _ = reader.communicate("\n", timeout=30)
        self.assertEqual(other.returncode, 0, other)
        self.assertEqual(writer.returncode, 1, writer)
        self.assertIn("comparison", writer.stderr)
        self.assertEqual(reader.returncode, 1, output)
        self.assertIn("b.csv", output)
        self.assertEqual(self.snapshot.read_text(), HEADER + row())
        self.assertEqual(second.read_text(), HEADER + row(tid=8))

    def test_concurrent_updates_cannot_mix_snapshots(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        second = self.snapshot.with_name("b.csv")
        self.configure(setup="""
def pause_after_comparison(exe):
    print("ready", flush=True)
    sys.stdin.readline()
if "pause" in sys.argv:
    sys.argv.remove("pause")
    run.INPUT_CHECKS = (pause_after_comparison,)
""")
        for first, other in [((20, 10), (10, 30)), ((10, 30), (20, 10))]:
            with self.subTest(first=first):
                self.snapshot.write_text(HEADER + row())
                second.write_text(HEADER + row(tid=8))
                writer = self.pair_executable(*first)
                with subprocess.Popen(
                    [sys.executable, self.runner, writer, "--update", "pause"],
                    stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True,
                ) as active:
                    self.assertEqual(active.stdout.readline().strip(), "ready")
                    result = self.invoke(self.runner, self.pair_executable(*other), "--update")
                    reader = self.invoke(self.runner, self.pair_executable(10, 10))
                    active.communicate("\n", timeout=30)
                self.assertEqual(active.returncode, 0)
                self.assertEqual(self.snapshot.read_text(), HEADER + row(tax=first[0]))
                self.assertEqual(second.read_text(), HEADER + row(tid=8, tax=first[1]))
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("another update", result.stderr)
                self.assertEqual(reader.returncode, 1, reader)
                self.assertIn("update is in progress", reader.stderr)

    def test_second_write_or_replacement_fails(self):
        for method in ("write_text", "replace"):
            with self.subTest(method=method):
                result = self.update_pair(f"""
original = Path.{method}
def fail_second(path, *args, **kwargs):
    if path.name == "b.csv":
        raise OSError("injected {method} failure")
    return original(path, *args, **kwargs)
Path.{method} = fail_second
""")
                self.assertEqual(result.returncode, 1, result)
                self.assertIn(f"injected {method} failure", result.stderr)
                self.check_pair(10)

    def test_read_only_snapshots_keep_their_contents_and_modes(self):
        expected = self.snapshot.parent
        other = expected / "other"
        other.write_text("keep")
        self.snapshot.chmod(0o444)
        other.chmod(0o644)
        before = {p: (p.read_bytes(), p.stat().st_mode) for p in expected.iterdir()}
        expected.chmod(0o555)
        self.addCleanup(expected.chmod, 0o755)
        exe = self.executable(f"sys.stdout.write({(HEADER + row(tax=20))!r})")
        result = self.invoke(self.runner, exe, "--update")
        self.assertEqual(result.returncode, 1, result)
        self.assertEqual(expected.stat().st_mode & 0o777, 0o555)
        self.assertEqual({p: (p.read_bytes(), p.stat().st_mode) for p in expected.iterdir()},
                         before)

    def test_cleanup_does_not_chmod_outside_hard_links(self):
        outside = self.root / "outside"
        outside.write_text("keep")
        outside.chmod(0o644)
        child = self.snapshot.parent / "readonly"
        child.mkdir()
        os.link(outside, child / "copy")
        child.chmod(0o555)
        self.addCleanup(child.chmod, 0o755)
        exe = self.executable(f"sys.stdout.write({(HEADER + row(tax=20))!r})")
        result = self.invoke(self.runner, exe, "--update")
        self.assertEqual(outside.read_text(), "keep")
        self.assertEqual(outside.stat().st_mode & 0o777, 0o644)
        self.assertEqual(result.returncode, 1, result)
        self.assertEqual(self.snapshot.read_text(), HEADER + row())

    def test_abrupt_exit_during_second_replacement(self):
        result = self.update_pair("""
import os
original = Path.replace
def interrupt(path, target):
    if target.name == "b.csv":
        os._exit(9)
    return original(path, target)
Path.replace = interrupt
""")
        self.assertEqual(result.returncode, 9, result)
        self.check_pair(10)

    def test_late_crash_preserves_earlier_snapshot(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        second = self.snapshot.with_name("b.csv")
        second.write_text(HEADER + row(tid=8))
        script = "if '8,2024' in data: sys.exit(4)\n"
        self.pe.write_text(HEADER + row(tax=20))
        result = self.reject(script + f"sys.stdout.write({(HEADER + row(tax=20))!r})", "b.csv")
        self.assertIn("Partial results for validated rows only: 1/1 agree", result.stderr)
        self.assertEqual(second.read_text(), HEADER + row(tid=8))

    def test_reports_every_failing_case(self):
        self.case.with_name("b.csv").write_text(INPUT + "8,2024,5,1,0\n")
        self.snapshot.with_name("b.csv").write_text(HEADER + row(tid=8))
        result = self.invoke(self.runner, self.executable("sys.exit(3)"))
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
        exe = self.executable(f"sys.stdout.write({changed!r})")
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
        result = self.invoke(self.runner, self.executable(f"sys.stdout.write({changed!r})"))
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("row 1 (taxsimid 7", result.stdout)
        self.assertIn("fiitax 10 -> 30", result.stdout)

    def test_policyengine_scores_only_matched_rows(self):
        self.case.write_text(INPUT + "".join(f"{i},2024,5,1,0\n" for i in range(1, 6)))
        output = HEADER + "".join(row(tid=i) for i in range(1, 6))
        reference = (HEADER + row(tid=1) + row(tid=2, tax=12) + row(tid=4, tax="")
                     + row(tid=5, tax="1_0"))
        self.check_score(output, reference, agree=1, scored=2, unscored=3)

    def test_malformed_or_conflicting_references_leave_other_ids_scorable(self):
        self.case.write_text(INPUT + "7,2024,5,1,0\n8,2024,5,1,0\n")
        output = HEADER + row() + row(tid=8)
        extra = row().rstrip() + ",extra\n"
        short = row().rsplit(",", 1)[0] + "\n"
        for bad in (extra, short, row(tax="1e-99999999999999999999"), row() * 2,
                    row() + row(tax=20), row(tax=20) + row(), row() + extra):
            with self.subTest(bad=bad):
                self.check_score(output, HEADER + bad + row(tid=8), agree=1, scored=1, unscored=1)

    def test_malformed_reference_quoting_is_unscored(self):
        reference = HEADER + row() + '8.,2024,5,"unclosed\n'
        self.check_score(HEADER + row(), reference, agree=0, scored=0, unscored=1)

    def test_repeated_inputs_need_one_reference_per_occurrence(self):
        self.case.write_text(INPUT + "7,2024,5,1,0\n7,2024,5,2,0\n")
        output = HEADER + row() + row(tax=20)
        self.check_score(output, HEADER + row(), agree=0, scored=0, unscored=2)
        self.check_score(output, output, agree=2, scored=2, unscored=0)
        self.check_score(output, HEADER + row(tax=20) + row(), agree=0, scored=2, unscored=0)

    def test_policyengine_agreement_is_strictly_less_than_one_dollar(self):
        self.case.write_text(INPUT + "7,2024,5,1,0\n8,2024,5,1,0\n")
        output = HEADER + row(tax="1.14") + row(tid=8, tax="1.13")
        reference = HEADER + row(tax="0.14") + row(tid=8, tax="0.14")
        self.check_score(output, reference, agree=1, scored=2, unscored=0)


class CensusTest(CommandTest):
    def setUp(self):
        super().setUp()
        self.stem = self.root / "2024-CA-001"
        self.inputs = self.stem.with_suffix(".json")
        self.write_inputs()
        self.output = HEADER + row() + row(tid=8)
        self.reference = self.stem.with_suffix(".pe.csv")
        self.reference.write_text(self.output)
        self.good = self.executable(f"sys.stdout.write({self.output!r})", "good")

    def write_inputs(self, state=5, statefip=0, idtl=0):
        self.inputs.write_text(json.dumps([
            {"input": dict(taxsimid=i, year=2024, state=state, statefip=statefip,
                           mstat=1, idtl=idtl)} for i in (7, 8)
        ]))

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

    def test_json_ids_are_validated_before_csv_conversion(self):
        inputs = json.loads(self.inputs.read_text())
        partial = HEADER + row()
        self.reference.write_text(partial)
        one = self.executable(f"sys.stdout.write({partial!r})")
        for tid in ("#8", "8,9", "\n8", "8\r", "8x", "8.5", None):
            with self.subTest(taxsimid=tid):
                inputs[1]["input"]["taxsimid"] = tid
                self.inputs.write_text(json.dumps(inputs))
                result = self.compare(one, one)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("input: invalid taxsimid", result.stderr)
                self.assertNotIn("records:", result.stdout)

    def test_every_json_record_must_have_a_unique_identity(self):
        for bad, reason in ((None, "input row 2"), ({}, "invalid taxsimid"),
                            ({"taxsimid": "7."}, "duplicate taxsimid")):
            with self.subTest(bad=bad):
                inputs = json.loads(self.inputs.read_text())
                inputs[1]["input"] = bad
                self.inputs.write_text(json.dumps(inputs))
                result = self.compare(self.good, self.good)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn(reason, result.stderr)
                self.assertNotIn("records:", result.stdout)

    def test_reference_width_and_padded_duplicate_columns(self):
        for reference, reason in (
            (HEADER + row().rstrip() + ",extra\n" + row(tid=8), "wrong column count"),
            (HEADER.replace("fiitax,", " fiitax,fiitax,") + row() + row(tid=8),
             "duplicate CSV columns"),
        ):
            with self.subTest(reason=reason):
                self.reference.write_text(reference)
                result = self.compare(self.good, self.good)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("PolicyEngine: " + reason, result.stderr)

    def test_csv_comment_cannot_hide_an_input_with_a_valid_id(self):
        # The first column can be something other than taxsimid.
        self.inputs.write_text(json.dumps([
            {"input": dict(mstat=1, taxsimid=7, year=2024, state=5)},
            {"input": dict(mstat="#1", taxsimid=8, year=2024, state=5)},
        ]))
        partial = HEADER + row()
        self.reference.write_text(partial)
        one = self.executable(f"sys.stdout.write({partial!r})")
        result = self.compare(one, one)
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("input identities", result.stderr)
        self.assertNotIn("records:", result.stdout)

    def test_decimal_agreement_and_movement_boundaries(self):
        self.reference.write_text(HEADER + row(tax="0.14") + row(tid=8, tax="0.10"))
        # In binary floats, these two nickel changes round in opposite directions.
        for start, end, moved in (("0.10", "0.15", False), ("0.15", "0.20", False),
                                  ("0.15", "0.21", True)):
            with self.subTest(start=start, end=end):
                before = HEADER + row(tax="1.13") + row(tid=8, tax=start)
                after = HEADER + row(tax="1.14") + row(tid=8, tax=end)
                old = self.executable(f"sys.stdout.write({before!r})", "old")
                new = self.executable(f"sys.stdout.write({after!r})", "new")
                result = self.compare(old, new)
                self.assertEqual(result.returncode, int(moved), result)
                self.assertIn("fiitax agree before: 2", result.stdout)
                self.assertIn("fiitax agree after: 1", result.stdout)
                if moved:
                    self.assertIn("fiitax away: 1", result.stdout)
                else:
                    self.assertNotIn("fiitax changed:", result.stdout)

    def test_reference_directory_is_pinned_across_batches(self):
        original = self.root / "original"
        newer = self.root / "newer"
        latest = self.root / "LATEST"
        original.mkdir()
        newer.mkdir()
        latest.symlink_to(original)
        self.reference.rename(original / self.reference.name)
        second = self.root / "2024-CA-002"
        second.with_suffix(".json").write_text(json.dumps([
            {"input": dict(taxsimid=9, year=2024, state=5, mstat=1, idtl=0)}
        ]))
        for release, tax in ((original, 10), (newer, 20)):
            (release / "2024-CA-002.pe.csv").write_text(HEADER + row(tid=9, tax=tax))
        old = self.executable(f"""
from pathlib import Path
if '9,2024' in data:
    Path('LATEST').unlink()
    Path('LATEST').symlink_to('newer')
    sys.stdout.write({(HEADER + row(tid=9))!r})
else:
    sys.stdout.write({self.output!r})
""", "old")
        new = self.executable(f"sys.stdout.write({(HEADER + row(tid=9, tax=20))!r} "
                              f"if '9,2024' in data else {self.output!r})", "new")
        result = self.invoke(ROOT / "tools/census_check.py", old, new,
                             CENSUS_BATCHES=str(self.root), CENSUS_PE=str(latest))
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("fiitax away: 1", result.stdout)
        self.assertNotIn("fiitax toward:", result.stdout)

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

    def test_rejects_mismatched_year_or_state_and_bad_numbers(self):
        for field, output in [
            ("year", self.output.replace(",2024,", ",2023,")),
            ("state", HEADER + row() + row(tid=8, state=6)),
            ("taxsimid", self.output.replace("8.,", "8_,")),
            ("fiitax", HEADER + row() + row(tid=8, tax="1_0")),
        ]:
            bad = self.executable(f"sys.stdout.write({output!r})")
            for source in ("old", "new", "PolicyEngine"):
                with self.subTest(source=source, field=field):
                    self.reference.write_text(output if source == "PolicyEngine" else self.output)
                    result = self.compare(bad if source == "old" else self.good,
                                          bad if source == "new" else self.good)
                    self.assertEqual(result.returncode, 1, result)
                    self.assertIn(source, result.stderr)
                    self.assertIn(field, result.stderr)
                    self.assertNotIn("records:", result.stdout)

    def test_checks_the_requested_layout_and_every_build_field(self):
        for detail, reason, output in [
            (0, "header", "taxsimid,fiitax,siitax\n7,10,2\n8,10,2\n"),
            (0, "header", self.output.replace("ficar,tfica", "tfica,ficar")),
            (2, "header", self.output),
            (0, "fica", self.output.replace(",10,2,0,", ",10,2,NaN,")),
        ]:
            with self.subTest(detail=detail, output=output):
                self.write_inputs(idtl=detail)
                bad = self.executable(f"sys.stdout.write({output!r})")
                result = self.compare(bad, self.good)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("old", result.stderr)
                self.assertIn(reason, result.stderr)

    def test_rows_must_follow_input_order(self):
        reverse = HEADER + row(tid=8) + row()
        bad = self.executable(f"sys.stdout.write({reverse!r})")
        for source in ("old", "new", "PolicyEngine", "input"):
            with self.subTest(source=source):
                self.reference.write_text(reverse if source == "PolicyEngine" else self.output)
                if source == "input":
                    self.inputs.write_text(json.dumps(json.loads(self.inputs.read_text())[::-1]))
                result = self.compare(bad if source == "old" else self.good,
                                      bad if source == "new" else self.good)
                self.assertEqual(result.returncode, 1, result)
                self.assertIn("old" if source == "input" else source, result.stderr)
                ids = "8, got 7" if source == "input" else "7, got 8"
                self.assertIn(f"row 1: expected taxsimid {ids}", result.stderr)
                self.assertNotIn("records:", result.stdout)

    def test_resolves_fips_and_accepts_sparse_reference(self):
        self.write_inputs(state=0, statefip=6)
        self.reference.write_text("taxsimid,fiitax,siitax\n7,10,2\n8,10,2\n")
        result = self.compare(self.good, self.good)
        self.assertEqual(result.returncode, 0, result)
        self.assertIn("records: 2", result.stdout)
        wrong = HEADER + row(state=0) + row(tid=8, state=0)
        bad = self.executable(f"sys.stdout.write({wrong!r})")
        result = self.compare(bad, bad)
        self.assertEqual(result.returncode, 1, result)
        self.assertIn("state", result.stderr)


if __name__ == "__main__":
    unittest.main()
