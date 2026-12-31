"""Run from the repository root with Python 3.10+.

git fetch --depth 1 origin data/forms-text-2021-2025
tools/build.sh
python sample2125ksla/sample.py
python sample2125ksla/compare.py [input.csv]

Both scripts emit CSV to stdout. The second defaults to returns.csv.
Use the same columns, options and household assumptions for new rows.
Positive differences mean TAXSIM charges more. primary_only assigns
all private pension income to the first filer. final_step_gap measures
continuous tax less printed tax only above Louisiana's table limits.
Assume no disability, other household income, disqualifying property
value, special assessments, prior-year carryovers or star-rated care.
Children aged one through seventeen lived at home all year.
"""

import csv
import math
import re
import subprocess
import sys
from functools import cache
from pathlib import Path
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def dollar(x):
    return math.floor(x + 0.50000001)


@cache
def table(state, year):
    # K-40 line 8, IT-540 line 11 (2021) or 10 (2022-24).
    if state == 17:
        path = f"KS/{year}/ip{year % 100}.txt"
    else:
        name = ("IT540TT_2021_", "IT540_2022_Tax_Table", "IT540_2023_TT",
                "IT540_2024_D13_TT")[year - 2021]
        path = f"LA/{year}/{name}.txt"
    data = subprocess.check_output(["git", "show", f"{FORMS}:{path}"], text=True)
    cells = {}
    status = "single"
    for line in data.splitlines():
        if "LOUISIANA TAX TABLE" in line.upper():
            status = ("joint" if "JOINT" in line.upper() else
                      "head" if "HEAD" in line.upper() else "single")
        # The 2021 head table splits two thousands groups in the text.
        line = line.replace("27,0 00", "27,000").replace("27,50 0", "27,500")
        nums = [int(n) for n in re.findall(r"\d+", line.replace(",", ""))]
        width = 4 if state == 17 else 9 if status == "joint" else 10
        while len(nums) >= width:
            lo, hi = nums[:2]
            if ((hi - lo == 49 or (lo, hi) == (26, 50)) and hi % 50 == 0 if state == 17
                    else hi - lo == 250 and hi % 250 == 0):
                cells[status, hi] = nums[2:width]
                nums = nums[width:]
            else:
                nums = nums[1:]
    return cells


def homestead(r, f):
    # K-40H booklet 2021 pp. 3-6 lines 4-15 and K-40PT lines 3-12.
    # Carry forward percentage bands where later booklets are missing.
    # Each year's ip booklet p. 5 supplies both income limits.
    # K-40H booklet p. 2 rounds half dollars up. Assume current EIC received.
    i = r.year - 2021
    age = max(r.page, r.sage)
    if not r.proptax or (age < 56 and not any(
        1 <= getattr(r, f"age{i}") < 18 for i in range(1, 5)
    )):
        return 0
    base = f.agi - f.ss + max(0, -r.pbusinc)
    base += min(1500 if r.mstat == 6 else 3000, max(0, -r.ltcg - r.stcg))
    base = max(0, base) + f.eic
    income = base + dollar(r.gssi / 2)
    band = math.ceil(income / 1000)
    pct = max(5, 100 - 4 * max(0, band - 6) - max(0, band - 16))
    refund = 0
    if income <= (36600, 37750, 40500, 42600, 43389)[i]:
        refund = dollar(min(700, r.proptax) * pct / 100)
    if age >= 66 and base + r.gssi <= (20900, 22000, 23700, 24500, 25380)[i]:
        refund = max(refund, dollar(0.75 * r.proptax))
    return refund


def kansas(r, f):
    joint = r.mstat == 2
    head = r.mstat == 1 and r.depx > 0
    new = r.year >= 2024
    # K-40 lines 1-3, Schedule S Social Security subtraction A9/A10.
    agi = f.agi - (f.ss if new or f.agi <= 75000 else 0)
    # K-40 lines 4-6, age worksheet and Schedule A taxes, interest, gifts.
    standard = 8000 if joint else 6000 if head else 4000 if r.mstat == 6 else 3500
    standard = dollar(standard * (1.03 if new else 1))
    standard += f.seniors * (700 if r.mstat != 1 else 850)
    gifts = min(r.charcash, max(0, f.agi) * (1 if r.year == 2021 else 0.6))
    deduction = max(standard, r.proptax + r.mortgage + dollar(gifts))
    exemptions = (9160 if new else 2250) * (1 + joint)
    exemptions += (2320 if new else 2250) * (r.depx + head)
    taxable = max(0, agi - deduction - exemptions)
    # K-40 lines 7-8 and Tax Computation Worksheet, final rate row.
    if taxable < 26:
        tax = 0
    elif taxable <= 100000:
        tax = table(17, r.year)["single", 50 * math.ceil(taxable / 50)][joint]
    elif new:
        tax = dollar(taxable * 0.0558) - (175 if joint else 87)
    else:
        tax = dollar(taxable * 0.057) - (915 if joint else 458)
    # K-40 lines 14, 17, 18 and refundable EITC worksheet. Food A-H
    # requires age 55 throughout year or a child under 18, through 2024.
    care = dollar(f.care * (0.5 if new else 0.25))
    food = 0
    child = any(1 <= getattr(r, f"age{i}") < 18 for i in range(1, 5))
    if r.year < 2025 and f.agi <= 30615 and (child or max(r.page, r.sage) >= 56):
        food = 125 * (1 + joint + r.depx)
    # Worksheet lines 2-4 compare with line 16 before food sales tax.
    balance = max(0, tax - care) - dollar(f.eic * 0.17)
    refund = homestead(r, f)
    return min(balance, max(0, balance - food)) - refund, taxable, tax, refund


def must_file(r, f):
    # IT-540 balance after priority 1 credits (2021, 2025 line 13,
    # 2022-24 line 12). Federal 1040 instructions charts A and C.
    i = r.year - 2021
    if r.mstat == 6:
        limit = 5
    elif r.mstat == 2:
        limit = (25100, 25900, 27700, 29200, 31500)[i]
        limit += (1350, 1400, 1500, 1550, 1600)[i] * f.seniors
    else:
        limit = ((18800, 19400, 20800, 21900, 23625) if r.depx else
                 (12550, 12950, 13850, 14600, 15750))[i]
        limit += (1700, 1750, 1850, 1950, 2000)[i] * f.seniors
    # Gross receipts unknown. Use positive profit. Schedule SE line 4a.
    gross = (r.pwages + r.swages + r.intrec + r.dividends + r.pui + r.pensions
             + f.ss + max(0, r.ltcg) + max(0, r.stcg) + max(0, r.pbusinc))
    return gross >= limit or r.pbusinc * 0.9235 >= 400 or f.amt > 0


def louisiana(r, f, split=True):
    joint = r.mstat == 2
    head = r.mstat == 1 and r.depx > 0
    # IT-540 line 7, Schedule E 07E and 06E. Equal shares for couples
    # aged 55+ like penalloc. Also calculate primary-only sensitivity.
    cap = 12000 if r.year == 2025 else 6000
    if split and joint and min(r.page, r.sage) >= 55:
        pension = f.seniors * min(cap, r.pensions / 2)
    else:
        pension = min(cap, r.pensions) if r.page >= 65 else 0
    exempt = f.ss + dollar(pension)
    agi = f.agi - exempt
    if r.year == 2021:
        # Lines 8A-C, 9 and Federal Income Tax Deduction Worksheet.
        agi -= max(0, f.item - (25100 if joint else 18800 if head else 12550))
        agi -= f.fedtax
        # Schedule E line 4I, smaller of options 1 and 2. Truncate
        # the percentage to hundredths before multiplying.
        if f.agi > 0 and f.fedtax > 0:
            share = min(10000, exempt * 10000 // f.agi)
            first = (0.25 * max(0, min(50000, exempt) - 15000)
                     + 0.4 * max(0, exempt - 50000))
            agi += dollar(min(first, f.fedtax * share / 10000))
    # From 2022 only excess medical expenses count. Sample has none.
    if r.year == 2025:
        # IT-540 lines 8-11.
        tax = dollar(max(0, agi - (25000 if joint or head else 12500)) * 0.03)
    elif agi < (9000 if joint or head else 4500):
        tax = 0
    else:
        # Line 6 exemptions above basic count. Tax table final row
        # plus percentage of excess on final page for each status.
        status = "joint" if joint else "head" if head else "single"
        limit = 101000 if joint else 51000
        hi = min(limit, (agi // 250 + 1) * 250)
        tax = table(19, r.year)[status, hi][r.depx + f.seniors]
        tax += dollar(max(0, agi - limit) * (0.06 if r.year == 2021 else 0.0425))
    # Diagnostic only. Compare the printed final step with continuous
    # brackets (R.S. 47:32, 47:295, as described in src/19la.for).
    continuous = tax
    if r.year <= 2024 and agi >= (101000 if joint else 51000):
        low, middle, high = ((0.02, 0.04, 0.06) if r.year == 2021
                             else (0.0185, 0.035, 0.0425))
        first = 12500 * (1 + joint)
        allowance = (9000 if joint or head else 4500) + 1000 * (r.depx + f.seniors)
        continuous = (low * max(0, first - allowance)
                      + middle * (4 * first - max(allowance, first))
                      + high * (agi - 4 * first))
    if not must_file(r, f):
        tax = 0
        continuous = 0
    gross_tax = tax
    # IT-540 child care worksheets, refundable lines 3-11 and
    # nonrefundable lines 1-2A. EIC line 16 (2022-24 line 15).
    if f.agi <= 25000:
        count = sum(0 < getattr(r, f"age{i}") < 13 for i in range(1, 5))
        eligible = min(r.childcare, min(count, 2) * (8000 if r.year == 2021 else 3000),
                       max(0, r.pwages + r.pbusinc), r.swages if joint else math.inf)
        rate = 50 if r.year == 2021 else 35 - max(0, math.ceil((f.agi - 15000) / 2000))
        tax -= dollar(dollar(eligible * rate / 100) / 2)
    else:
        care = dollar(f.care * (0.3 if f.agi <= 35000 else 0.1))
        tax = max(0, tax - (min(care, 25) if f.agi > 60000 else care))
    net = tax - dollar(f.eic * 0.05)
    taxable = max(0, agi - (25000 if joint or head else 12500)) if r.year == 2025 else max(0, agi)
    return net, taxable, gross_tax, continuous - gross_tax


def federal(r, out):
    return SimpleNamespace(
        agi=dollar(out["v10"]), ss=dollar(out["v12"]), item=dollar(out["v17"]),
        # 2021 1040 line 22 plus 8960 line 17. Only refundable child
        # credits in this sample. v28 includes preferential rates.
        fedtax=dollar(out["v28"] + out["v27"]) + dollar(out["niit"]),
        amt=out["v27"], care=dollar(out["v24"]), eic=dollar(out["v25"]),
        seniors=(r.page >= 65) + (r.sage >= 65),
    )


def compare(data):
    result = subprocess.check_output(["build/taxsim"], input=data, text=True)
    reader = csv.DictReader(result.splitlines(), skipinitialspace=True)
    for row, output in zip(csv.DictReader(data.splitlines()), reader, strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in row.items()})
        out = {k.strip(): float(v) for k, v in output.items()}
        assert out["taxsimid"] == r.taxsimid
        f = federal(r, out)
        if r.state == 17:
            expected, income, tax, refund = kansas(r, f)
            primary, step = expected, 0
        else:
            expected, income, tax, step = louisiana(r, f)
            primary = louisiana(r, f, False)[0]
            refund = 0
        actual = out["siitax"] + out["srebate"]
        gap = round(actual - expected, 2)
        cause = ""
        if abs(gap) > 5:
            cause = "review"
            if step and abs(gap - step) <= 1:
                cause = "LA final table step"
            if r.state == 17 and r.year <= 2022 and refund > 700 and abs(
                gap - refund + out["v37"]
            ) <= 1:
                cause = "KS missing K-40PT"
        yield (r.taxsimid, r.year, r.state, actual, expected, gap, out["srebate"],
               primary, income, tax, refund, round(step, 2), cause)


if __name__ == "__main__":
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("returns.csv")
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("taxsimid year state taxsim form difference srebate primary_only "
                     "taxable before_credits property_refund final_step_gap cause").split())
    writer.writerows(compare(path.read_text()))
