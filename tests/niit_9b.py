"""Check the federal-niit fixtures against individual Form 8960, 2013–25.

Run with python3 tests/niit_9b.py. No foreign income, investment interest,
investment property taxes or other investment deductions. For 2013–17
the mortgage alone covers any overall itemized deduction reduction.

Annual IRS forms and instructions (substitute the return year for YYYY)
https://www.irs.gov/pub/irs-prior/f8960--YYYY.pdf
https://www.irs.gov/pub/irs-prior/i8960--YYYY.pdf (line 9b)
https://www.irs.gov/pub/irs-prior/f1040sa--YYYY.pdf (line 5 or 5e)
https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf#page=7
"""

import csv
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

TESTS = Path(__file__).resolve().parent


def niit(year, status, agi, investment, income_tax, *, cap=None):
    """Income tax is the elected Schedule A payment before the SALT cap.

    Pass zero for sales tax or the standard deduction. Use the IRS
    reasonable allocation example (gross investment income over AGI).
    """
    separate = status == 6
    if cap is None and year >= 2018:
        cap = 10000
        if year == 2025:
            excess = max(0, agi - (250000 if separate else 500000))
            cap = max(cap, 40000 - Decimal("0.30") * excess)
        if separate:
            cap /= 2
    if cap is not None:
        income_tax = min(income_tax, cap)

    line9b = Decimal(income_tax) * investment / agi
    line9d = line9b  # 9a and 9c are zero
    line10 = 0
    line11 = line9d + line10
    line12 = max(0, investment - line11)
    line13 = agi
    line14 = {1: 200000, 2: 250000, 6: 125000}[status]
    line15 = max(0, line13 - line14)
    line16 = min(line12, line15)
    return (Decimal("0.038") * line16).quantize(Decimal(".01"), ROUND_HALF_UP)


def check(name):
    with (TESTS / "cases" / name).open() as inputs, (
        TESTS / "expected" / name
    ).open() as outputs:
        count = 0
        for case, result in zip(csv.DictReader(inputs), csv.DictReader(outputs),
                                strict=True):
            row = {k: int(v) for k, v in case.items()}
            tid = row["taxsimid"]
            assert tid == Decimal(result["taxsimid"])
            # Option 86 supplies a zero Schedule E total throughout.
            assert row["opt1"] == 86 or not (row.get("scorp") or row.get("otherprop"))
            interest = row["intrec"]
            agi = row["pwages"] + row.get("pensions", 0) + interest
            paid = Decimal(result["siitax"])
            if row["state"] == 39:
                # PA excludes the pension. Only the higher wage in
                # each $1 pair elects income tax (IDs ending in 4).
                paid = (row["pwages"] + interest) * Decimal(".0307") if tid % 10 == 4 else 0
            if row["opt1"] == 91 and row["opt1v"] == 1:
                paid = 0  # No state payment in the first federal pass.
            cap = None
            if row["opt1"] == 8 and row["opt1v"]:
                cap = max(0, row["opt1v"])
            expected = niit(row["year"], row["mstat"], agi, interest, paid, cap=cap)
            assert Decimal(result["niit"]) == expected, (tid, result["niit"], expected)
            count += 1
        print(f"{name} passed {count} Form 8960 checks")


if __name__ == "__main__":
    check("federal-niit-9b.csv")
    check("federal-niit-sales.csv")
