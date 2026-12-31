"""Run from the repo root: python3 -B sample2125ctil/returns.py | python3 -B sample2125ctil/compare.py"""

import csv
import subprocess
import sys
from math import ceil
from types import SimpleNamespace

from check import ct, dollar, il


def estimate(r, agi):
    """Approximate separate payments using this row as a proxy for 2021."""
    if r.year != 2022:
        return 0
    joint = r.mstat == 2
    if r.state == 7:
        # OLR 2022-R-0110 pp.1-2, Table 1. All sampled children are under 19.
        limit = 200000 if joint else 160000 if r.mstat == 1 and r.depx else 100000
        cuts = min(10, max(0, ceil((agi - limit) / 1000)))
        return 25 * (10 - cuts) * min(3, r.depx)
    # PA 102-0700 §§212.1 and 208.5 as summarized in doc/state-rebates-237.md.
    cash = 50 * (1 + joint) + 100 * min(3, r.depx)
    prop = min(300, r.proptax / 20)
    return (cash if agi < 200000 * (1 + joint) else 0) + (
        prop if agi <= 250000 * (1 + joint) else 0
    )


def compare(data):
    rows = list(csv.DictReader(data.splitlines()))
    result = subprocess.run(
        ["build/taxsim"], input=data, text=True, stdout=subprocess.PIPE, check=True
    )
    output = list(csv.DictReader(result.stdout.splitlines()))
    assert len(output) == len(rows) > 0
    for source, f in zip(rows, output):
        r = SimpleNamespace(**{k: int(v) for k, v in source.items()})
        assert (r.taxsimid, r.year, r.state) == tuple(
            float(f[k]) for k in ("taxsimid", "year", "state")
        )
        # Detailed federal results: AGI, taxable Social Security and EIC.
        agi, ss, eic = [dollar(float(f[k])) for k in ("v10", "v12", "v25")]
        form = {7: ct, 14: il}[r.state](r, agi, ss, eic)
        tax = float(f["siitax"])
        rebate = float(f["srebate"])
        delta = round(tax - form, 2)
        yield (
            r.taxsimid, r.year, r.state, agi, ss, eic, tax, form, delta,
            estimate(r, agi), rebate, round(delta + rebate, 2),
        )


if __name__ == "__main__":
    print("taxsimid,year,state,agi,taxable_ss,eic,taxsim,form,difference,estimate,srebate,adjusted")
    csv.writer(sys.stdout, lineterminator="\n").writerows(
        row for row in compare(sys.stdin.read()) if abs(row[8]) > 5 or abs(row[-1]) > 5
    )
