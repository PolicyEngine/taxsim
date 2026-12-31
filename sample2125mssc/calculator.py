"""Independent resident form calculations for 2021-25.

From the repository root, fetch data/forms-text-2021-2025 (FORMS below)
and run tools/build.sh. Both commands below print CSV to stdout.

python3 sample2125mssc/calculator.py draw
python3 sample2125mssc/calculator.py sample2125mssc/returns.csv

Use the same header for another sample. Assumes eligible children, normal
retirement, positive investment income, deductible mortgage and cash gifts,
and no adjustments except half of SE tax. Draw probabilities are illustrative.
The output covers the union of differences over $5 across four scenarios.
Initial reproduces the first comparison. Primary corrects the rules but keeps
all unassigned income with A. Shared splits investments and eligible pensions.
Form also shares household unemployment when the sui column is absent.
Difference is siitax plus srebate minus form, before any display rounding.
"""

import csv
import random
import re
import subprocess
import sys
from functools import cache
from types import SimpleNamespace

FORMS = "830015173fed10653ceb155c520e713f625122fd"
HEADER = (
    "taxsimid year state mstat page sage depx age1 age2 age3 age4 pwages "
    "swages psemp dividends intrec ltcg stcg pensions gssi pui rentpaid "
    "proptax mortgage childcare charcash opt1 opt1v idtl"
).split()


def draw():
    rng = random.Random(20270114)
    integer = rng.randint

    def sometimes(probability, maximum):
        return integer(1, maximum) if rng.random() < probability else 0

    for block in range(10):
        statuses = [1] * 44 + [2] * 32 + [6] * 4
        rng.shuffle(statuses)
        couples = 0
        for i, status in enumerate(statuses):
            old = i % 4 == 0
            age = integer(65, 85) if old else integer(19, 64)
            spouse = 0
            dual = False
            if status == 2:
                couples += 1
                dual = couples % 2 == 0
                spouse = max(19, min(85, age + integer(-6, 6)))
            children = 0
            if 22 <= age <= 60 and rng.random() < (.68 if spouse else .39):
                children = rng.choice([1, 1, 1, 2, 2, 2, 3, 4])
            ages = [integer(0, min(17, age - 18)) or .5 for _ in range(children)]
            care = sometimes(.48, 11000) if any(a < 13 for a in ages) else 0
            total = int(rng.triangular(0, rng.choice([120000] * 4 + [250000]), 39000))
            if not dual and rng.random() < (.77 if old else .065):
                total = 0
            second = integer(total // 5, total // 2) if dual else 0
            business = sometimes(.15, 44000) * rng.choice([1, 1, 1, 1, -1])
            home = rng.random() < (.78 if old else .61)
            yield [
                block * 80 + i + 1, 2021 + block // 2, (25, 41)[block % 2],
                status, age, spouse, children, *ages, *([0] * (4 - children)),
                total - second, second, business, sometimes(.28, 4500),
                sometimes(.55, 2400), sometimes(.19, 22000), sometimes(.08, 5000),
                sometimes(.76 if old else .28, 58000) if age >= 60 else 0,
                sometimes(.94 if old else .28, 38000) if age >= 62 else 0,
                sometimes(.045, 9500) if total else 0,
                0 if home else integer(4200, 28000), integer(450, 7500) if home else 0,
                sometimes(.46 if old else .8, 19000) if home else 0, care,
                sometimes(.52, 5600), 88, 1, 2,
            ]


def dollar(x):
    return int(x + .50000001) if x >= 0 else -int(-x + .50000001)


@cache
def table(year):
    # SC1040TT: each printed interval includes the left endpoint only.
    name = {2021: "SC1040TT", 2023: "SC1040TT", 2024: "IIT_Packet"}.get(year, "IITPacket")
    path = f"{FORMS}:SC/{year}/{name}_{year}.txt"
    raw = subprocess.check_output(["git", "show", path], text=True)
    result = {}
    for line in raw.replace(",", "").splitlines():
        for a, b, t in re.findall(r"(\d+)\s+(\d+)\s+\$(\d+)", line):
            if int(b) - int(a) in (50, 100):
                result.update(dict.fromkeys(range(int(a), int(b), 50), int(t)))
    return result


def sc_tax(year, income):
    if income < 100000:
        return table(year)[income // 50 * 50]
    # SC1040TT final page, tax rate schedule.
    rate, offset = [(70, 529), (65, 658), (64, 670), (62, 659), (60, 642)][year - 2021]
    return dollar(income * rate / 1000 - offset)


def mississippi(r, se, corrected, shared, household_ui):
    # 80-105 p2 lines 38-49 and 61 (2021: 37-48 and 60).
    # Normal pensions and Social Security excluded. Nonwage items held by A.
    a = r.pwages + r.psemp - se + r.dividends + r.intrec + r.ltcg + r.stcg + r.pui
    b = r.swages
    if shared and r.mstat == 2:
        # Assume jointly owned investments, split the odd dollar to A.
        half = (r.dividends + r.intrec + r.ltcg + r.stcg) // 2
        # No sui header: household convention documented in ky-primary-ui.csv.
        # 80-105 p2 line 47 (46 in 2021) needs each recipient's 1099-G.
        if household_ui:
            half += r.pui // 2
        a -= half
        b += half
    # 80-100 pp5-7, 80-105 lines 7-15, 80-108 Schedule A lines 3-5.
    exempt, standard = {2: (12000, 4600), 6: (6000, 2300)}.get(
        r.mstat, (8000, 3400) if r.depx else (6000, 2300)
    )
    exempt += 1500 * (r.depx + (r.page >= 65) + (r.sage >= 65))
    prop = r.proptax
    if corrected:
        # 80-105 line 15 halves line 12. 80-100, Schedule A lines 3a-c.
        if r.mstat == 6:
            exempt = 6000 + (exempt - 6000) // 2
        prop = min(prop, (40000 if r.year == 2025 else 10000) // (1 + (r.mstat == 6)))
    net = max(0, a + b - exempt - max(standard, prop + r.mortgage + r.charcash))
    # Schedule of Tax Computation, line 17. Allocate deductions to use
    # both lower bands to the extent each spouse actually has income.
    small = max(0, min(a, b, net // 2))
    large = net - small

    def excess(limit):
        return max(0, small - limit) + max(0, large - limit)

    if r.year <= 2022:
        return (dollar(.03 * (excess(4000) - excess(5000))) * (r.year == 2021)
                + dollar(.04 * (excess(5000) - excess(10000)))
                + dollar(.05 * excess(10000)))
    return dollar(excess(10000) * {2023: .05, 2024: .047, 2025: .044}[r.year])


def carolina(r, agi, ss, itemized, standard, eic, se, corrected, shared):
    i = r.year - 2021
    # SC1040 1, a, e, r: undo 199A, retain negative FTI, add back
    # deducted income taxes only up to excess over standard deduction.
    other = r.proptax + r.mortgage + r.charcash
    addback = min(max(0, itemized - standard), max(0, itemized - other))
    base = agi - max(standard, itemized) + addback
    if corrected and r.year == 2025:
        # Packet Conformity and line e, nonadopted deductions (IL 26-4
        # item 6 cited in src/41sc.for). Use pre-Act standard amounts.
        if itemized:
            base += max(0, r.proptax - (5000 if r.mstat == 6 else 10000))
        else:
            base += 1125 if r.mstat == 1 and r.depx else 750 * (1 + (r.mstat == 2))
    # SC1040 i, Social Security subtraction, p and q. For the shared
    # scenario use two pension recipients when both are at least 55.
    base -= dollar(.44 * r.ltcg) + ss
    second = r.pensions // 2 if shared and r.mstat == 2 and min(r.page, r.sage) >= 55 else 0
    base -= 15000 if r.page >= 65 else min(3000, r.pensions - second)
    base -= 15000 if r.sage >= 65 else min(3000, second)
    # t and w, dependent worksheets.
    kids = [r.age1, r.age2, r.age3, r.age4]
    base -= [4300, 4430, 4610, 4790, 4930][i] * (r.depx + sum(0 < a < 6 for a in kids))
    tax = sc_tax(r.year, max(0, base))
    # SC1040 lines 11-13, two wage earner worksheet, SC1040TC code 060.
    # 2021 TC-60 percentage absent from packet, assumed per 41sc.for:130.
    earned = max(0, r.pwages + r.psemp - se)
    lower = min(earned, r.swages) if r.mstat == 2 else earned
    two = dollar(.007 * min(lower, [43333, 46667, 50000, 50000, 50000][i])) if r.mstat == 2 else 0
    expenses = min(r.childcare, lower, 3000 * min(2, sum(0 < a < 13 for a in kids)))
    care = dollar(.07 * expenses) if r.mstat != 6 else 0
    return max(0, tax - two - care - dollar(eic * [.8333, 1.0417, 1.25, 1.25, 1.25][i]))


def compare(filename):
    with open(filename) as file:
        data = file.read()
    output = subprocess.check_output(["build/taxsim"], input=data, text=True)
    rows = csv.DictReader(data.splitlines())
    results = csv.DictReader(output.splitlines())
    for row, result in zip(rows, results, strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in row.items()})
        f = SimpleNamespace(**{k: float(v) for k, v in result.items()})
        assert r.taxsimid == f.taxsimid
        # v10 AGI includes taxable benefits v12. For these income types
        # the only above-the-line adjustment is deductible SE tax.
        gross = (r.pwages + r.swages + r.psemp + r.intrec + r.dividends + r.ltcg
                 + r.stcg + r.pensions + r.pui + f.v12)
        se = dollar(gross - f.v10) if r.psemp > 0 else 0
        # 1040 instructions, standard deduction charts (SC1040 line a worksheet).
        single, head, married_age, single_age = [
            (12550, 18800, 1350, 1700), (12950, 19400, 1400, 1750),
            (13850, 20800, 1500, 1850), (14600, 21900, 1550, 1950),
            (15750, 23625, 1600, 2000),
        ][r.year - 2021]
        std = head if r.mstat == 1 and r.depx else single * (1 + (r.mstat == 2))
        std += (single_age if r.mstat == 1 else married_age) * ((r.page >= 65) + (r.sage >= 65))
        # Use the reported amount when available. For itemizers the
        # worksheet needs the hypothetical standard deduction above.
        if f.v13 and not f.v17:
            std = dollar(f.v13)

        def calculate(corrected, shared, household_ui=False):
            if r.state == 25:
                value = mississippi(r, se, corrected, shared, household_ui)
                # 80-100 dependent care credit 44, 80-105 line 19.
                if corrected and r.year >= 2023 and f.v10 <= 50000:
                    value = max(0, value - dollar(.25 * f.v24))
                return value
            return carolina(r, dollar(f.v10), dollar(f.v12), dollar(f.v17),
                            std, f.v25, se, corrected, shared)

        initial = calculate(False, False)
        primary = calculate(True, False)
        shared = calculate(True, True)
        form = calculate(True, True, True)
        tax = round(f.siitax + f.srebate, 2)
        yield r, f, form, tax, round(tax - form, 2), initial, primary, shared


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    if sys.argv[1] == "draw":
        writer.writerow(HEADER)
        writer.writerows(draw())
    else:
        writer.writerow(["taxsimid", "year", "state", "taxsim", "initial", "primary",
                         "shared", "form", "difference", "srebate", "cause",
                         "federal_agi", "federal_itemized", "federal_care_credit",
                         "taxsim_state_taxable", "taxsim_before_credits"])
        for r, f, form, tax, diff, initial, primary, shared in compare(sys.argv[1]):
            if max(abs(diff), abs(tax - initial), abs(tax - primary), abs(tax - shared)) > 5:
                causes = []
                if initial != primary:
                    if r.state == 41:
                        causes.append("2025 property cap" if f.v17 else "2025 standard deduction")
                    elif r.mstat != 6:
                        causes.append("dependent care credit")
                    else:
                        causes.append("property cap" if r.proptax > 5000 else "half exemption")
                if primary != shared:
                    causes.append("investment ownership" if r.state == 25 else "pension ownership")
                if shared != form:
                    causes.append("missing sui header")
                if abs(diff) > 5:
                    if r.state == 41 and r.year == 2023 and 16680 <= f.v36 < 100000:
                        causes.append("SC1040TT step and offset")
                    else:
                        causes.append("review")
                writer.writerow([r.taxsimid, r.year, r.state, tax, initial, primary,
                                 shared, form, diff, f.srebate, " + ".join(causes),
                                 f.v10, f.v17, f.v24, f.v36, f.staxbc])
