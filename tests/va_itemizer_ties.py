"""Check the Virginia zero-bracket ties from review row 971.

Run python3 tests/va_itemizer_ties.py [path/to/taxsim].
"""

import csv
import io
import subprocess
import sys
from decimal import Decimal, ROUND_HALF_UP


def check(binary):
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
            tax = standard.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
            expected[tid] = year, j, tax

    result = subprocess.run(
        [binary], input=batch.getvalue(), text=True, capture_output=True, check=True
    )
    if result.stderr or "Error in TWN" in result.stdout:
        raise SystemExit(result.stderr or "Error in TWN")
    for row in csv.DictReader(io.StringIO(result.stdout)):
        year, j, tax = expected.pop(int(Decimal(row["taxsimid"])))
        if (
            int(row["year"]) != year
            or Decimal(row["v34"]) != 2000
            or Decimal(row["v35"]) != 0
            or Decimal(row["siitax"]) != tax
        ):
            raise SystemExit(f"{year}, j={j} expected standard and {tax}, got {row}")
    if expected:
        raise SystemExit(f"Missing {len(expected)} returns")
    print("All 601 ties take the standard deduction in both 1977 and 1978.")


if __name__ == "__main__":
    check(sys.argv[1] if len(sys.argv) > 1 else "build/taxsim")
