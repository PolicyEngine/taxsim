"""From repository root, run each check in order and stop on failure."""
import csv
import hashlib
from pathlib import Path
import subprocess
import sys

from check import compare, reasons, tables
from sample import returns


folder = Path(__file__).parent
sample = subprocess.check_output([sys.executable, "-B", folder / "sample.py"])
lines = sample.splitlines(keepends=True)[1:]
rows = list(returns())
assert len(lines) == len(rows) == 5000
assert sample == (folder / "returns.csv").read_bytes()
assert hashlib.sha256(sample).hexdigest() == "0fb2fd211e9c82f5b1e6f3a7554d5dbb5ac70fe1956c2cd6787871ac7a68fd61"
for group in range(10):
    block = rows[group*500:(group+1)*500]
    assert len(block) == 500
    assert all(r["state"] == (24,34)[group%2] and r["year"] == 2021+group//2 for r in block)
    assert sum(r["mstat"] == 6 for r in block) == 33 + (group%3 == 1)
    assert sum(r["page"] >= 65 for r in block) == 110
    assert sum(r["swages"] > 0 for r in block) == 120
    assert sum(r["pwages"]+r["swages"] < 15000 for r in block) == 50
    assert sum(r["pwages"]+r["swages"] > 250000 for r in block) == 50
assert sum(r["pbusinc"] < 0 or r["ltcg"] < 0 for r in rows) == 625
assert sum(sum(bool(r[k]) for k in ("pensions","gssi","pui","pbusinc")) >= 2 for r in rows) == 625
assert sum(r["mortgage"] >= 19000 for r in rows) == 1667
assert all((r["opt1"], r["opt1v"], r["idtl"]) == (88,1,2) for r in rows)
print("Synthetic sample, digest and ten groups passed", flush=True)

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
    assert abs(row["m1gap"]) <= 5, row
    assert (abs(row["delta"]) > 5) == (row["home"] > 5), row
    if any(reasons(row)):
        saved = expected.pop(row["id"])
        assert saved == dict({k:str(v) for k,v in row.items()}, flags="|".join(reasons(row))), row
assert not expected, expected
cases = (folder / "cases.csv").read_bytes().splitlines()
assert cases == [sample.splitlines()[0]] + [
    line.rstrip() for line, r in zip(lines, report, strict=True) if abs(r["delta"]) > 5
]
print("All 5000 comparisons and saved differences passed")
for year in range(2021, 2026):
    for state in (24, 34):
        group = [r for r in report if r["year"] == year and r["state"] == state]
        print(year, state, "before/after",
              sum(abs(r["actual"]-r["before"]) <= 5 for r in group),
              sum(abs(r["delta"]) <= 5 for r in group))
