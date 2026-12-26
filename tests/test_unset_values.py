"""Build a small program with unset variables and see that the check finds them.

Needs gfortran and gcc on Linux x86-64, like tests/unset_values.py.
"""

import contextlib
import io
from pathlib import Path
import tempfile
import unittest

import unset_values

# From 1990 on, z has no value. COMMON /never/ never gets one; 1970 adds it and 1971 tests it.
PROGRAM = """\
      program fake
      implicit double precision(a-h,o-z)
      common/xcom/x(55)
      character(len=1024) line
      read(*,'(a)') line
1     read(*,'(a)',end=9) line
      read(line,*) (x(i),i=1,30)
      if(x(4).eq.7d0) stop 1
      call tax(y)
      write(*,'(f0.0,",",i0,",",i0,",",f0.2)') x(1),int(x(2)),
     & int(x(3)),y
      goto 1
9     end
"""
TAX = """\
      subroutine tax(y)
      implicit double precision(a-h,o-z)
      common/xcom/x(55)
      common/never/w
      if(x(2).lt.1990d0) z=0d0
      y=x(8)
      if(x(2).eq.1970d0) y=y+w
      if(x(2).eq.1971d0.and.w.gt.5d0) y=y+1d0
c     A use that changes no answer
      if(x(2).eq.1995d0.and.z.gt.5d0) y=x(8)*1d0
      if(x(2).ge.2000d0) y=y+z
      end
"""


class UnsetValues(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        root = Path(folder.name)
        for name in ("src", "build", "tests"):
            (root / name).mkdir()
        (root / "src/fake.for").write_text(PROGRAM)
        (root / "src/tax.for").write_text(TAX)
        (root / "build/taxsim.f").write_text(PROGRAM + TAX)
        trace = unset_values.TESTS / "unset_trace.c"
        (root / "tests/unset_trace.c").write_text(trace.read_text())
        for name, value in dict(TESTS=root / "tests", BUILD=root / "build", MIN_BLOCKS=2).items():
            self.addCleanup(setattr, unset_values, name, getattr(unset_values, name))
            setattr(unset_values, name, value)

    def answers(self, name, *years):
        rows = [(n, unset_values.row_order.line("ages", dict(
            taxsimid=n, year=year or 1980, state=1, mstat=1 if year else 7, pwages=100)))
            for n, year in enumerate(years, 1)]
        found, sites = unset_values.run_all((unset_values.build(name), "ages", rows))
        return {n: text.split(",")[2] for n, text in found.items()}, sites

    def test_fills(self):
        self.assertEqual(self.answers("zero", 1980, 1995, 2005)[0],
                         {1: "100.00", 2: "100.00", 3: "100.00"})
        for name, value in (("high", "Inf"), ("low", "-Inf")):
            with self.subTest(fill=name):
                found, _ = self.answers(name, 1980, 1995, 2005)
                self.assertEqual(found, {1: "100.00", 2: "100.00", 3: value})
        self.assertEqual(self.answers("plain", 1970)[0], {1: "100.00"})
        self.assertEqual(self.answers("commons", 1970, 1971)[0], {1: "NaN", 2: "100.00"})
        self.assertEqual(self.answers("commons-high", 1970, 1971)[0], {1: "77877.00", 2: "101.00"})

    def test_detailed_report(self):
        programs = {name: unset_values.build(name) for name in ("plain", "zero", "high")}
        for year, different in ((1980, []), (2005, ["high"])):
            text = unset_values.row_order.line("ages", dict(
                taxsimid=1, year=year, state=1, mstat=1, pwages=100))
            _, builds = unset_values.reports(({**programs, "plain": programs["zero"]}, "ages", text))
            self.assertEqual(list(builds), different)

    def test_goes_on_after_a_refused_row(self):
        self.assertEqual(self.answers("plain", 1980, None, 1985)[0],
                         {1: "100.00", 3: "100.00"})

    def test_trace(self):
        _, sites = self.answers("trace", 1980, 1985)
        self.assertFalse(sites)
        _, sites = self.answers("trace", 1980, 1995, 2005, 2006)
        shown = io.StringIO()
        with contextlib.redirect_stdout(shown):
            found, new = unset_values.uses(sites, {})
        self.assertTrue(new)
        self.assertEqual(set(found), {
            ("tax.for", "if(x(2).eq.1995d0.and.z.gt.5d0) y=x(8)*1d0"),
            ("tax.for", "if(x(2).ge.2000d0) y=y+z")})
        self.assertIn("src/tax.for:11 (tax)", shown.getvalue())
        known = {str(i): dict(file=name, line=text) for i, (name, text) in enumerate(found)}
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertFalse(unset_values.uses(sites, known)[1])
            self.assertTrue(unset_values.uses({}, known)[1])


if __name__ == "__main__":
    unittest.main()
