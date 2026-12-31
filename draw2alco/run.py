"""Run from repository root after tools/build.sh. Optional argument is a CSV."""

import csv
import io
import subprocess
import sys
from collections import Counter
from pathlib import Path
from types import SimpleNamespace

from check import alabama, colorado
from returns import sample


def compare(rows, baseline=False):
    data = io.StringIO()
    writer = csv.DictWriter(data, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    out = subprocess.run(["build/taxsim"], input=data.getvalue(), text=True,
                         check=True, capture_output=True)
    for raw, result in zip(rows, csv.DictReader(io.StringIO(out.stdout)), strict=True):
        r = SimpleNamespace(**raw, first=False, no_prior=False, revised=not baseline)
        f = SimpleNamespace(**{k: float(v) for k, v in result.items()})
        assert (r.taxsimid, r.year, r.state) == (f.taxsimid, f.year, f.state)
        kids = [raw[f"age{i+1}"] for i in range(r.depx)]
        calc = {1: alabama, 6: colorado}[r.state]
        tax, lines = calc(r, f, kids)
        yield r, f, tax, lines


if __name__ == "__main__":
    rows = list(sample())
    files = [arg for arg in sys.argv[1:] if not arg.startswith("--")]
    if files:
        with Path(files[0]).open() as source:
            rows = [{k: float(v) if "." in v else int(v) for k, v in row.items()}
                    for row in csv.DictReader(source)]
    counts = Counter()
    print("id,year,state,siitax,srebate,comparable,baseline,initial_delta,form,delta,work")
    for r, f, tax, lines in compare(rows, "--baseline" in sys.argv):
        paid = f.srebate
        comparable = round(f.siitax + paid, 2)
        delta = round(comparable - tax, 2)
        r.revised = False
        kids = [getattr(r, f"age{i+1}") for i in range(r.depx)]
        initial, _ = (alabama if r.state == 1 else colorado)(r, f, kids)
        before = round(comparable - initial, 2)
        counts[r.year, r.state, "before"] += abs(before) <= 5
        counts[r.year, r.state, "after"] += abs(delta) <= 5
        if max(abs(before), abs(delta)) > 5 or "--all" in sys.argv:
            print(r.taxsimid, r.year, r.state, f.siitax, paid, comparable,
                  initial, before, tax, delta, " ".join(f"{x:.2f}" for x in lines), sep=",")
    for y, s in sorted({key[:2] for key in counts}):
        print(y, s, counts[y,s,"before"], "before", counts[y,s,"after"], "after", file=sys.stderr)
