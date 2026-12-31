"""From repository root, run each check in order and stop on failure."""
import csv
import hashlib
from pathlib import Path
import subprocess
import sys

from check import compare, tables
from sample import returns


folder = Path(__file__).parent
sample = subprocess.check_output([sys.executable, "-B", folder / "sample.py"])
lines = sample.splitlines(keepends=True)[1:]
rows = list(returns())
assert len(lines) == len(rows) == 800
with (folder / "returns.csv").open() as source:
    for group in csv.DictReader(source):
        start = int(group["first"]) - 1
        end = int(group["last"])
        digest = hashlib.sha256(b"".join(lines[start:end])).hexdigest()
        assert digest == group["sha256_without_header"], group
        block = rows[start:end]
        assert len(block) == 80
        assert all(r["state"] == int(group["state"]) and
                   r["year"] == int(group["year"]) for r in block)
        assert sum(r["mstat"] == 6 for r in block) == 4
        assert sum(r["page"] >= 65 for r in block) == 20
        assert sum(r["swages"] > 0 for r in block) == 17
print("Synthetic sample and ten digests passed", flush=True)

# 2022 M1 instructions pp 26-29. M1WFC line 5 and M1 line 10.
tax, work, *_ = tables(1)
assert work[43700][6] == 1340 and tax[9000][1] == 484
assert work[39900][7] == 2136 and tax[800][1] == 45
assert work[49600][2] == 71 and tax[21300][3] == 1142
# 2025 M1 instructions pp 29 and 37, M1MA p2 line 8.
tax, _, rent, _, marriage = tables(4)
assert rent[15530, 17730][1550 // 25] == 1144
assert tax[67500][1] == 3903 and marriage[45000][0] == 151
print("Printed cells passed", flush=True)

output = subprocess.check_output(["build/taxsim"], input=sample)
report = list(compare(rows, csv.DictReader(output.decode().splitlines())))
with (folder / "differences.csv").open() as source:
    expected = {int(row["id"]): row for row in csv.DictReader(source)}
for row in report:
    gaps = [abs(row[k] - row[t]) for k in ("raw", "actual") for t in ("before", "form")]
    if max(gaps) > 5:
        saved = expected.pop(row["id"])
        assert float(saved["siitax"]) == row["raw"], row
        assert float(saved["outside_m1"]) == row["rebate"] + row["home"], row
        assert float(saved["form"]) == row["form"], row
        assert float(saved["delta"]) == row["delta"], row
assert not expected, expected
cases = (folder / "cases.csv").read_bytes().splitlines()
assert cases == [sample.splitlines()[0]] + [
    line.rstrip() for line, r in zip(lines, report, strict=True) if abs(r["delta"]) > 5
]
print("All 800 comparisons and saved differences passed")
for year in range(2021, 2026):
    for state in (24, 34):
        group = [r for r in report if r["year"] == year and r["state"] == state]
        counts = [sum(abs(r[k] - r[t]) <= 5 for r in group)
                  for k in ("raw", "actual") for t in ("before", "form")]
        print(year, state, "raw before/after", *counts[:2], "form before/after", *counts[2:])
