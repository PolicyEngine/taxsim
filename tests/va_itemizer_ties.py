"""Check Virginia zero-bracket elections, loss limits and convergence.

Run python3 tests/va_itemizer_ties.py [path/to/taxsim].
"""

import csv
import io
import subprocess
import sys
from decimal import Decimal
from pathlib import Path


def run(binary, batch):
    result = subprocess.run(
        [binary], input=batch, text=True, capture_output=True, check=True
    )
    if result.stderr or "Error in TWN" in result.stdout:
        raise SystemExit(result.stderr or "Error in TWN")
    return csv.DictReader(io.StringIO(result.stdout))


def check_ties(binary):
    batch = io.StringIO()
    writer = csv.writer(batch, lineterminator="\n")
    writer.writerow(
        "taxsimid year state mstat page sage depx age1 age2 pwages "
        "swages childcare mortgage idtl opt1 opt1v".split()
    )
    expected = {}
    rate = Decimal("0.0575")
    for year in (1977, 1978):
        for j in range(601):
            tid = len(expected) + 1
            wages = Decimal(3480300 - 377 * j) / 100
            mortgage = Decimal(600 + 23 * j) / 100
            writer.writerow([
                tid, year, 47, 2, 40, 40, 2, 5, 8, wages, 34803,
                4000, mortgage, 2, 51, 3,
            ])
            # Each spouse pays $470 on the first $12,000 of taxable income.
            excess = wages + 34803 - 2400 - 24000
            itemized = 940 + rate * (excess - mortgage - 4000)
            assert itemized + mortgage == 3200
            standard = 940 + rate * (excess - 2000)
            expected[tid] = year, j, standard, 0, -99

    for year in (1982, 1983, 1984):
        for j in range(7952):
            tid = len(expected) + 1
            wages = Decimal(4440904 - 377 * j) / 100
            mortgage = Decimal(104 + 23 * j) / 100
            writer.writerow([
                tid, year, 47, 1, 40, 0, 0, 0, 0, wages, 0, 0, mortgage, 2, 51, 2,
            ])
            excess = wages - 600 - 12000
            itemized = 470 + rate * (excess - mortgage)
            assert itemized + mortgage == 2300
            # The standard deduction can put the filer in the 5% bracket.
            bracket = rate if excess >= 2000 else Decimal("0.05")
            standard = 470 + bracket * (excess - 2000)
            # Mode 2 still forces federal itemization in law79 (#378).
            expected[tid] = year, j, standard, standard + mortgage, 999

    for row in run(binary, batch.getvalue()):
        tid = int(Decimal(row["taxsimid"]))
        year, j, tax, federal_itemized, slope = expected.pop(tid)
        # At a half-cent either adjacent printed cent represents the amount.
        # One cent more in wages must sustain itemization in both families.
        if (
            int(row["year"]) != year
            or Decimal(row["v34"]) != 2000
            or Decimal(row["v35"]) != 0
            or Decimal(row["srate"]) != slope
            or abs(Decimal(row["siitax"]) - tax) > Decimal(".005")
            or abs(Decimal(row["v17"]) - federal_itemized) > Decimal(".005")
        ):
            raise SystemExit(
                f"{year}, j={j} expected VA standard, tax {tax}, "
                f"federal itemized {federal_itemized}, got {row}"
            )
    if expected:
        raise SystemExit(f"Missing {len(expected)} returns")
    print("All 1,202 joint and 23,856 single zero-bracket ties passed.")


def check_review(binary):
    cases = Path(__file__).with_name("cases") / "va-itemizer-ties.csv"
    batch = "".join(
        line for line in cases.read_text().splitlines(True) if not line.startswith("#")
    )
    expected = {}
    for offset in (0, 10):  # Trillion-dollar losses and $10 million controls.
        expected[1 + offset] = expected[2 + offset] = dict(staxbc=0, srate=999)
        expected[3 + offset] = dict(v35="4741.29", siitax="16937.05", srate="5.81")
        expected[4 + offset] = dict(srate="5.84")
        expected[1003 + offset] = dict(v35="4736.29", siitax="16937.34", srate=-99)
        expected[1004 + offset] = dict(srate="5.92")
        expected[5 + offset] = expected[6 + offset] = dict(v34=0, v35=2000, siitax=200)
    for offset in (20, 30):  # One pass and iterated.
        for i in (1, 2, 3, 4):
            expected[offset + i] = dict(
                v34=2000, v35=0, siitax="2182.94" if i <= 2 else "2183.15"
            )
    for tid in range(41, 47):
        expected[tid] = dict(v34=2000, v35=0, siitax="461.38")
    # The continuous fraction smooths the midpoint in both default runs.
    expected[51] = expected[52] = dict(v35="15200.90", siitax="13935.06", srate="5.84")
    # Under option 88 the first payment carries the dividend (#161). Clearing slot 12
    # before the first pass restores the statutory .002 worksheet fraction.
    expected[1051] = dict(v35="15193.94", siitax="13935.46", srate=-99)
    expected[1052] = dict(v35="15207.87", siitax="13934.66", srate="5.92")
    for row in run(binary, batch):
        tid = int(Decimal(row["taxsimid"]))
        for field, value in expected.pop(tid).items():
            if Decimal(row[field]) != Decimal(value):
                raise SystemExit(f"{tid} expected {field}={value}, got {row[field]}")
    if expected:
        raise SystemExit(f"Missing review rows {list(expected)}")
    print("All 34 Virginia review cases passed without warnings.")


if __name__ == "__main__":
    binary = sys.argv[1] if len(sys.argv) > 1 else "build/taxsim"
    check_review(binary)
    check_ties(binary)
