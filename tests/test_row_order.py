"""Exercise the row order check with a fake TAXSIM executable."""

import collections
import contextlib
import io
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

import row_order

# Each answer is the row's wages, but a few states make a mistake.
FAKE = """#!%s
import sys
header = sys.stdin.readline().strip().split(",")
last, last_id, omit = 0, None, False
for number, text in enumerate(sys.stdin):
    cells = text.rstrip("\\n").split(",")
    row = {name: cell or "0" for name, cell in zip(header, cells)}
    if row["mstat"] == "7" or row["state"] == "42" and number:
        print("TAXSIM: bad row")
        sys.exit(1)
    wages = tax = float(row["pwages"])
    omit = omit or row["opt1"] == "49" and row["opt1v"] == "70" and row["state"] == "3"
    if row["state"] == "18":  # adds the wages of the row before
        tax += last
    if row["state"] == "3" and omit:  # an option stays
        tax = 0
    if row["state"] == "40" and row["taxsimid"] == last_id:
        tax = -1
    if row["state"] == "41" and "" in cells:
        tax = -2
    for state in ("1", "2") if row["state"] == "-1" else (row["state"],):
        print(f'{row["taxsimid"]}.,{row["year"]},{state},{tax:.2f},0')
    last, last_id = wages, row["taxsimid"]
"""


def rows(*states, kind="ages"):
    return [(kind, dict(year=1988, state=s, mstat=1, pwages=100 * i, idtl=2))
            for i, s in enumerate(states, 1)]


class RowOrderTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        exe = Path(self.folder.name) / "taxsim"
        exe.write_text(FAKE % sys.executable)
        exe.chmod(0o755)
        self.exe = str(exe)

    def compare(self, made):
        with contextlib.redirect_stdout(io.StringIO()):
            return row_order.compare(self.exe, made, 1, 0)

    def test_equal_answers(self):
        self.assertEqual(self.compare(rows(1, 2, -1, 3)), ({}, [], [], 20))

    def test_answer_from_the_row_before(self):
        found, *_ = self.compare(rows(1, 18, 2))
        self.assertEqual(list(found), [2])
        d = found[2]
        self.assertEqual(list(d["columns"]), ["fiitax"])
        self.assertEqual(d["columns"]["fiitax"][0], "200.00")
        self.assertEqual(len(row_order.shorten(
            self.exe, "ages", d["file"][:d["place"]], d["file"][d["place"]], d["own"])), 1)

    def test_one_taxsimid_and_blank_cells(self):
        for state, order in ((40, "one file, taxsimid 0"), (41, "blank cells")):
            with self.subTest(order=order):
                found, *_ = self.compare(rows(state, state, state))
                self.assertEqual({d["order"] for d in found.values()}, {order})

    def test_program_stops_after_other_rows(self):
        found, refused, *_ = self.compare(rows(1, 42, 2))
        self.assertEqual((list(found), refused), ([2], []))
        self.assertEqual(list(found[2]["columns"]), ["answer"])

    def test_refused_row(self):
        bad = rows(1, 1, 1)
        bad[1][1]["mstat"] = 7
        found, refused, *_ = self.compare(bad)
        self.assertEqual((found, refused), ({}, [2]))
        with contextlib.redirect_stdout(io.StringIO()) as shown:
            self.assertFalse(row_order.refusals([("a.csv", "5")], {"a.csv": ["5"]}))
            for other in ([("a.csv", "6")], [], [("a.csv", "5"), ("made-up rows", "x")]):
                self.assertTrue(row_order.refusals(other, {"a.csv": ["5"]}))
        for text in ("a.csv 6", "now runs: a.csv 5", "made-up rows x"):
            self.assertIn(text, shown.getvalue())

    def test_option_that_stays(self):
        with mock.patch.multiple(row_order, SETTINGS=[(1, 1), (49, 70)], MTR=(0, 70),
                                 STATUSES=(1, 6), YEARS=range(1988, 1990)):
            for state, wrong in ((3, True), (4, False)):
                with self.subTest(state=state):
                    found, refused, size = row_order.after_settings(self.exe, state, 1)
                    self.assertEqual((bool(found), refused, size), (wrong, [], 24))
                    for d in found:
                        self.assertEqual(list(d["columns"]), ["fiitax"])
                        self.assertEqual(d["columns"]["fiitax"][1], "0.00")

    def test_known_list(self):
        found, *_ = self.compare(rows(1, 18))
        entry = dict(header="ages", where=dict(state=[18, 18], year=[1979, 1988], pwages=[1, 500]),
                     columns=["fiitax"], example=[x for _, x in rows(1, 18)])
        def covers(difference, **change):
            return row_order.known_issue({"#1": {**entry, **change}}, difference) == "#1"
        self.assertTrue(covers(found[2]))
        for name, limits in (("state", [1, 1]), ("year", [1989, 1990]), ("pwages", [0, 99])):
            with self.subTest(name=name):
                self.assertFalse(covers(found[2], where={**entry["where"], name: limits}))
        self.assertFalse(covers(found[2], columns=["siitax"]))
        self.assertFalse(covers(found[2], header="depx"))
        for change in (dict(year=2020, state=18, opt1=79, opt1v=-41),
                       dict(year=1980, statefip=21), dict(year=1980, statefip=22)):
            with self.subTest(change=change):
                other = dict(found[2], row=row_order.line("ages", dict(change, pwages=100)))
                self.assertEqual(covers(other), change.get("statefip") != 22)
        self.assertTrue(row_order.still_changes(self.exe, entry))
        entry["example"][1]["state"] = 1
        self.assertFalse(row_order.still_changes(self.exe, entry))

    def test_made_up_rows(self):
        made = [row for _, row in row_order.made_up(1)]
        states = collections.defaultdict(set)
        for row in made:
            state = row_order.state_of({"statefip": 0, **row})
            if state >= 0:
                states[row["year"]].add(state)
        for year in row_order.YEARS:
            self.assertLessEqual(set(range(52)) if year >= 1977 else {0}, states[year])
        self.assertLessEqual({0, 1, 2, 3, 5, 6, 8, 66}, {r["mstat"] for r in made})
        used = {(r.get(f"opt{i}"), r.get(f"opt{i}v")) for r in made for i in (1, 2)}
        self.assertLessEqual({x for x in row_order.SETTINGS if x[1] is not None}, used)
        self.assertTrue(any(r["state"] == -1 for r in made))
        self.assertTrue(any(r.get("opt2") and not r.get("opt1") for r in made))


if __name__ == "__main__":
    unittest.main()
