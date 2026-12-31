"""Check the draw, printed bands and repeatability. Run from checkout root."""

import csv
import io
import subprocess
import sys
from collections import Counter
from pathlib import Path

from check import tables


folder = Path(__file__).parent
data = (folder / "returns.csv").read_bytes()
assert data == subprocess.check_output([sys.executable, folder / "draw.py"])
rows = list(csv.DictReader(io.StringIO(data.decode())))
assert [int(row["taxsimid"]) for row in rows] == list(range(1, 801))
assert len(rows) == 800
for row in rows:
    assert (row["opt1"], row["opt1v"], row["idtl"]) == ("88", "1", "2")
    for i in range(1, 5):
        assert (float(row[f"age{i}"]) > 0) == (i <= int(row["depx"]))

for year in range(2021, 2026):
    for state in ("21", "50"):
        group = [r for r in rows if r["year"] == str(year) and r["state"] == state]
        assert Counter(r["mstat"] for r in group) == {"1": 40, "2": 36, "6": 4}
        assert sum(int(r["page"]) >= 65 for r in group) == 20
        assert sum(int(r["swages"]) > 0 for r in group) == 18
    standard, tax = tables(year)
    for table in (standard, tax):
        starts = sorted(table)
        assert starts[0] == 0
        assert all(table[a][0] == b for a, b in zip(starts, starts[1:]))
    assert tax[max(tax)][0] == 100000
    print(year, "draw OK,", len(standard), "deduction bands,", len(tax), "tax bands")

output = subprocess.check_output([sys.executable, folder / "check.py"], input=data)
differences = list(csv.DictReader(io.StringIO(output.decode())))
amounts = {int(row["taxsimid"]): int(row["form"]) for row in differences}
# MD 2021 table pp. 25, 27, 31. Respect the separate Schedule A line 5e cap.
assert amounts[44] == 1545  # 53891 - 17048 - 3200 = 33643
assert amounts[66] == 4395  # 115448 - 20211 - 1600 = 93637
# WI H pp. 25-26. Tax after nonrefundable credits is zero on all three.
assert amounts[474] == -164  # 1460 - 1258 = 202
assert amounts[752] == -2569 - 76  # 34% of 7556, then 1460 - 1369 = 91
assert amounts[761] == -163 - 20  # 4% of 4068, then 1460 - 1440 = 20
print("Five printed amounts OK")
assert output == (folder / "differences.csv").read_bytes()
for year in range(2021, 2026):
    counts = Counter(r["state"] for r in differences if int(r["year"]) == year)
    print(year, "within $5: MD", 80-counts["21"], "WI", 80-counts["50"])
print("Reproduced both CSVs")
