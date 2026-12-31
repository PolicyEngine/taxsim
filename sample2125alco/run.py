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


def compare(rows, first=False, no_prior=False):
    data = io.StringIO()
    writer = csv.DictWriter(data, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    out = subprocess.run(["build/taxsim"], input=data.getvalue(), text=True,
                         check=True, capture_output=True)
    for raw, result in zip(rows, csv.DictReader(io.StringIO(out.stdout)), strict=True):
        r = SimpleNamespace(**raw, first=first, no_prior=no_prior)
        f = SimpleNamespace(**{k: float(v) for k, v in result.items()})
        assert (r.taxsimid, r.year, r.state) == (f.taxsimid, f.year, f.state)
        kids = [raw[f"age{i+1}"] for i in range(r.depx)]
        calc = {1: alabama, 6: colorado}[r.state]
        tax, lines = calc(r, f, kids)
        yield r, f, tax, lines


if __name__ == "__main__":
    first = "--first" in sys.argv
    rows = list(sample(first=first and "--encoded" not in sys.argv))
    files = [arg for arg in sys.argv[1:] if not arg.startswith("--")]
    if files:
        with Path(files[0]).open() as source:
            rows = [{k: int(v) for k, v in row.items()} for row in csv.DictReader(source)]
    counts = Counter()
    print("id,year,state,taxsim,form,off_return,delta,work")
    for r, f, tax, lines in compare(rows, first, "--no-prior" in sys.argv):
        # doc/salt-rebates.md, AL Act 2023-511 §2 and CO SB 22-233 §2.
        paid = {(2023, 1): 150, (2022, 6): 750}.get((r.year, r.state), 0)
        paid *= 1 + (r.mstat == 2)
        delta = round(f.siitax + (0 if first or "--raw" in sys.argv else paid) - tax, 2)
        counts[r.year, r.state, abs(delta) <= 5] += 1
        if abs(delta) > 5 or "--all" in sys.argv:
            print(r.taxsimid, r.year, r.state, f.siitax, tax, paid, delta,
                  " ".join(map(str, lines)), sep=",")
    for y, s in sorted({key[:2] for key in counts}):
        print(y, s, counts[y,s,True], "agree", counts[y,s,False], "outside", file=sys.stderr)
