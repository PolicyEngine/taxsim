"""Check the committed sample, including a fresh sequential TAXSIM run."""

import csv
import subprocess
import sys
from collections import Counter
from pathlib import Path

from compare import care_rate, dollars, eic_table


folder = Path(__file__).parent
assert len(eic_table(2021)) == 600
assert len(eic_table(2024)) == 639
# IT-216-I p. 7, line 13. IT-216 lines 5, 10, 14.
assert care_rate(2022, 61327) == 0.922
assert care_rate(2025, 53848) == 0.925
assert dollars(6000 * 0.20 * 0.922) == 1106
assert dollars(7500 * 0.20 * 0.925) == 1388
print("Credit tables passed", flush=True)


def reproduce(script, filename, *args):
    output = subprocess.check_output([sys.executable, folder / script, *args])
    assert output == (folder / filename).read_bytes(), filename
    return list(csv.DictReader(output.decode().splitlines()))


inputs = reproduce("sample.py", "returns.csv")
assert len(inputs) == 800
assert Counter((r["year"], r["state"]) for r in inputs) == {
    (str(y), s): 80 for y in range(2021, 2026) for s in ("5", "33")
}
assert sum(r["mstat"] == "6" for r in inputs) == 40
assert sum(int(r["page"]) >= 65 for r in inputs) == 200
assert all((r["opt1"], r["opt1v"], r["idtl"]) == ("88", "1", "2") for r in inputs)
print("Synthetic inputs passed", flush=True)

results = reproduce("compare.py", "differences.csv", folder / "returns.csv")
by_id = {r["id"]: r for r in results}
assert len(by_id) == len(results) == 800
with (folder / "first.csv").open() as stream:
    first = list(csv.DictReader(stream))
assert len({r["id"] for r in first}) == len(first) == 80
for r in first:
    assert abs(float(by_id[r["id"]]["adjusted"]) - int(r["initial_form"])) > 5
large = [r for r in results if abs(float(r["delta"])) > 5]
assert [(r["id"], int(r["form"])) for r in large] == [
    ("254", 1950 - 330 - 1106),
    ("791", 1580 - 2330 - 938 - 1388),
]
for y in range(2021, 2026):
    before = sum(by_id[r["id"]]["year"] == str(y) for r in first)
    after = sum(r["year"] == str(y) for r in large)
    print(y, "within $5 before and after", 160 - before, 160 - after)
print("Comparison passed")
