"""Run from the repo root with returns.csv on stdin."""

import csv
import subprocess
import sys
from types import SimpleNamespace

from check import ct, dollar, il


def compare(data):
    rows = list(csv.DictReader(data.splitlines()))
    result = subprocess.run(
        ["build/taxsim"], input=data, text=True, stdout=subprocess.PIPE, check=True
    )
    output = list(csv.DictReader(result.stdout.splitlines()))
    assert len(output) == len(rows) > 0
    for source, f in zip(rows, output):
        r = SimpleNamespace(**{
            k: float(v) if k.startswith("age") else int(v) for k, v in source.items()
        })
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
            rebate, round(delta + rebate, 2),
        )


if __name__ == "__main__":
    print("taxsimid,year,state,agi,taxable_ss,eic,taxsim,form,difference,srebate,adjusted")
    csv.writer(sys.stdout, lineterminator="\n").writerows(
        row for row in compare(sys.stdin.read()) if abs(row[-1]) > 5
    )
