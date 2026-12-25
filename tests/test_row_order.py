"""Exercise the row order check with a fake TAXSIM executable."""

from pathlib import Path
import sys
import tempfile
import unittest

import row_order

# Each answer is the row's wages, plus the last row's when LEAK is in its state.
FAKE = """#!%s
import sys
header = sys.stdin.readline().strip().split(",")
last = 0
for text in sys.stdin:
    row = dict(zip(header, text.strip().split(",")))
    if row["mstat"] == "7":
        print("TAXSIM: bad mstat")
        sys.exit(1)
    wages = float(row["pwages"])
    tax = wages + (last if row["state"] == "18" else 0)
    print(f'{row["taxsimid"]}.,{row["year"]},{row["state"]},{tax:.2f},0')
    last = wages
"""


def rows(*states):
    return [("ages", dict(year=1988, state=s, mstat=1, pwages=100 * i, idtl=2))
            for i, s in enumerate(states, 1)]


class RowOrderTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        exe = Path(self.folder.name) / "taxsim"
        exe.write_text(FAKE % sys.executable)
        exe.chmod(0o755)
        self.exe = str(exe)

    def test_equal_answers(self):
        found, refused, runs = row_order.compare(self.exe, rows(1, 2, 3), 1, 0, 2)
        self.assertEqual((found, refused, runs), ({}, [], 12))

    def test_answer_from_the_row_before(self):
        found, *_ = row_order.compare(self.exe, rows(1, 18, 2), 1, 0, 1)
        self.assertEqual(list(found), [2])
        self.assertEqual(found[2]["columns"], {"fiitax": ("200.00", "300.00")})
        before = found[2]["file"][:found[2]["place"]]
        self.assertEqual(len(row_order.shorten(
            self.exe, "ages", before, (2, found[2]["row"]), found[2]["own"])), 1)

    def test_refused_row(self):
        bad = rows(1, 1, 1)
        bad[1][1]["mstat"] = 7
        found, refused, _ = row_order.compare(self.exe, bad, 1, 0, 1)
        self.assertEqual((found, len(refused)), ({}, 1))

    def test_known_list(self):
        found, *_ = row_order.compare(self.exe, rows(1, 18), 1, 0, 1)
        entry = dict(header="ages", states=[18], years=[1979, 1988], columns=["fiitax"],
                     example=[x for _, x in rows(1, 18)])
        self.assertEqual(row_order.known_issue({"#1": entry}, found[2]), "#1")
        for change in (dict(states=[1]), dict(years=[1989, 1990]), dict(columns=["siitax"])):
            with self.subTest(change=change):
                self.assertIsNone(row_order.known_issue({"#1": dict(entry, **change)}, found[2]))
        shifted = dict(found[2], row=row_order.line("ages", dict(
            year=2020, state=18, opt1=79, opt1v=-41)))
        self.assertEqual(row_order.known_issue({"#1": entry}, shifted), "#1")
        self.assertTrue(row_order.still_changes(self.exe, entry))
        entry["example"][1]["state"] = 1
        self.assertFalse(row_order.still_changes(self.exe, entry))

    def test_made_up_rows(self):
        made = [row for _, row in row_order.made_up(1)]
        self.assertEqual({(r["year"], r["state"]) for r in made if r["year"] >= 1977},
                         {(y, s) for y in range(1977, 2026) for s in range(52)})
        self.assertEqual({r["year"] for r in made}, set(range(1960, 2026)))
        self.assertLessEqual({1, 2, 3, 5, 6, 8}, {r["mstat"] for r in made})
        used = {r.get(name) for r in made for name in ("opt1", "opt2")}
        self.assertLessEqual({30, 49, 51, 75, 79, 85, 87, 88}, used)
        self.assertLessEqual(set(row_order.SLOTS), {
            r.get(name + "v") for r in made for name in ("opt1", "opt2") if r.get(name) == 49})


if __name__ == "__main__":
    unittest.main()
