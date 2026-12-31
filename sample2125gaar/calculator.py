"""Run from repository root with the forms commit available locally.

Fetch data/forms-text-2021-2025 (commit below), then run tools/build.sh.
python sample2125gaar/draw.py prints the input CSV.
python sample2125gaar/calculator.py sample2125gaar/returns.csv prints differences.
Other files should use the same columns, whole dollars and nonnegative gains.
Full-year residents, equally shared investments and unemployment, ordinary
qualified employer pensions, no special child care facility certification.
"""

import csv
import re
import subprocess
import sys
from functools import cache
from math import ceil, floor
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def dollar(x):
    return floor(x + 0.500000001)


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


@cache
def tables(state, year):
    folder = f"{state}/{year}"
    paths = git("ls-tree", "-r", "--name-only", FORMS, folder).splitlines()
    key = "IT-511" if state == "GA" else "AR1000NR"
    path, = [p for p in paths if key in p]
    book = git("show", FORMS + ":" + path).replace(",", "").replace("$", "")
    low = [[] for _ in range(5)]
    regular = {}
    if state == "AR":
        # AR1000F instructions pp22-28, 25-31, 25-31, 24-30, 24-30.
        special, book = book.split(f"{year} Regular Income Tax Table", 1)
        pages = special.split(f"{year} Low Income Tax Tables")[1:]
        for joint, page in enumerate(pages):
            for line in page.splitlines():
                for m in re.finditer(r"\b(0|\d{5})\s+(\d{5})\s+(\d{1,3})\b", line):
                    column = (3 if joint else int(m.start() > 85)) + (m.start() > 40)
                    low[column].append(tuple(map(int, m.groups())))
        # Wrapped cells in the two head-of-household columns of the first page.
        wrapped = {
            2021: [(1, 20700, 259), (2, 24000, 309), (2, 24700, 396), (2, 25900, 732)],
            2022: [(1, 22200, 344)],
            2023: [(1, 22700, 346)],
            2025: [(1, 22600, 227), (1, 23900, 349), (1, 25200, 471)],
        }
        for column, end, tax in wrapped.get(year, []):
            low[column].append((end - 99, end, tax))
        for bands in low:
            bands.sort()
            assert all(x[1] + 1 == z[0] for x, z in zip(bands, bands[1:]))
        if year == 2022:  # Regular table p31, two more wrapped cells
            regular.update({79601: [3275], 84601: [3520]})
    # GA IT-511 tax table following rate schedules, columns A, B/D, C.
    width = 5 if state == "GA" else 3
    for line in book.splitlines():
        nums = list(map(int, re.findall(r"\b\d+\b", line)))
        for i in range(0, len(nums) - width + 1, width):
            a, b, *tax = nums[i:i + width]
            if (b - a == 100 or (a, b) == (74900, 75001)) and a % 100 in (0, 1):
                regular[a] = tax
    return regular, low


def spouse_pension(r, age):
    # Ownership scenario only. Use the same age proxy as penalloc (misc.for).
    if r.mstat != 2 or r.sage < age <= r.page:
        return 0
    return r.pensions if r.page < age <= r.sage else r.pensions // 2


def georgia(r, f):
    y = r.year
    joint = r.mstat == 2
    col = 2 if r.mstat == 6 else int(joint or r.depx > 0)
    old = (r.page >= 65) + (r.sage >= 65)
    # Form 500 lines 8-11, Schedule 1, retirement worksheet lines 1-17.
    passive = r.intrec + r.dividends + r.stcg + r.ltcg + r.pensions + r.ui

    def exclusion(age, earned, other):
        cap = 65000 if age >= 65 else 35000 if age >= 62 else 0
        return min(cap, other + max(0, min(5000 if y >= 2024 else 4000, earned)))

    share = spouse_pension(r, 62) + joint * ((passive - r.pensions) // 2)
    agi = dollar(f.v10) - dollar(f.v12)
    agi -= exclusion(r.page, r.pwages + r.pbusinc, passive - share)
    agi -= exclusion(r.sage, r.swages, share)
    if y == 2021 and not f.v17:
        # IT-511 p16 adjustment 27. Recover 1040 line 12b from federal
        # lines 11, 12a, 13 and 15, bounded by the eligible cash gift.
        gift = min(r.charcash, 300 * (1 + joint))
        if f.v18 > 0:
            gift = min(gift, max(0, dollar(f.v10 - f.v13 - f.qbid - f.v18)))
        agi -= gift
    # Form 500 lines 11-15. Only Georgia income tax in this sample.
    item = dollar(f.v17)
    if y == 2025 and item:
        # IT-511 line 12c note, state SALT ceiling.
        item = min(item, r.mortgage + r.charcash + (5000 if col == 2 else 10000))
    if y < 2024:
        standard = (4600, 6000, 3000) if y == 2021 else (5400, 7100, 3550)
        ded = standard[2 if col == 2 else int(joint)] + 1300 * old
        exempt = (2700 if r.mstat == 1 else 3700) * (1 + joint) + 3000 * r.depx
    else:
        ded = 12000 * (1 + joint)
        exempt = 4000 * r.depx
    net = max(0, agi - (item or ded) - exempt)
    # Form 500 line 16, IT-511 tax table and rate schedules.
    if y >= 2024:
        tax = dollar(net * (0.0539 if y == 2024 else 0.0519))
    elif net >= 100000:
        tax = dollar((230, 340, 170)[col] + 0.0575 * (net - (7000, 10000, 5000)[col]))
    else:
        tax = tables("GA", y)[0][net // 100 * 100][col]
    # Line 17 low income worksheet lines 1-6 and IND-CR 202 lines 1-4.
    unit = next((v for k, v in [(6000, 26), (8000, 20), (10000, 14),
                                (15000, 8), (20000, 5)] if f.v10 < k), 0)
    credit = unit * (1 + joint + old + r.depx)
    if y >= 2024 and item:
        credit += 300 * (1 + joint)  # Form 500 line 19, resident itemizer
    care = dollar(f.v24 * (0.5 if y == 2025 else 0.3))
    return max(0, tax - care - credit), (agi, net, tax, credit, care)


def regular_tax(y, net):
    # AR1000F line 29, final page of annual regular table, PLEASE NOTE.
    limit, base, rate = [(91000, 5119, 5.9), (94000, 4436, 4.9),
                         (100000, 4544, 4.7), (100000, 3811, 3.9),
                         (100000, 3809, 3.9)][y - 2021]
    if net > limit:
        return dollar(base + (net - limit) * rate / 100)
    if net < 5100 and y >= 2023:
        return 0
    table = tables("AR", y)[0]
    for a in (74900 if net == 75000 else net // 100 * 100, (net - 1) // 100 * 100 + 1):
        if a in table:
            return table[a][0]
    raise ValueError((y, net))


def arkansas(r, f):
    # Instructions p11 (2021), p12 thereafter. Each taxpayer can forgo
    # line 18 and, if 65+, claim 65 Special. Compare after all credits.
    second = spouse_pension(r, 55)
    return min(
        (ar_return(r, f, second, a, b)
         for a in {0, min(6000, r.pensions - second)}
         for b in {0, min(6000, second)}),
        key=lambda result: result[0],
    )


def ar_return(r, f, second, primary_exempt, spouse_exempt):
    y = r.year
    joint = r.mstat == 2
    head = r.mstat == 1 and r.depx > 0
    # AR1000F lines 8-25, AR1000D lines 7-12, 2021 instructions Act 154.
    gross = (r.pwages + r.swages + r.pbusinc + r.intrec + r.dividends
             + r.stcg + r.ltcg + r.pensions + r.ui + r.gssi)
    pension = primary_exempt + spouse_exempt
    agi = gross - r.gssi - pension - dollar(r.ltcg / 2) - (r.ui if y == 2021 else 0)
    # 7A-7C, including 65 Special when no retirement exemption.
    units = 1 + joint + head + r.depx + (r.sage >= 65) * (2 - bool(spouse_exempt))
    units += (r.page >= 65) * (2 - bool(primary_exempt))
    # Lines 26-29 and AR3 lines 5, 8-12, 13-17 and 30-35.
    std = [2200, 2270, 2340, 2410, 2470][y - 2021]
    item = r.mortgage + r.proptax + r.charcash

    def relief(net, people):
        # AR1000TC line 7, inflationary relief table, instructions pp21-22.
        if y == 2021:
            return 0
        # AR1000TC line 6, qualified individuals worksheet (pp23, 23, 21, 21).
        start = [24300, 25000, 25800, 26500][y - 2022]
        extra = people * max(0, 60 - 5 * max(0, ceil((net - start) / 100)))
        if y >= 2024 or net < 1:
            return extra
        excess = net / people - (87000 if y == 2022 else 89600)
        return extra + people * max(0, 150 - 10 * max(0, ceil(excess / 1000)))

    choices = []

    def add(nets, people, low=None):
        tax = low if low is not None else sum(regular_tax(y, n) for n in nets)
        credit = units * 29 + sum(relief(n, people) for n in nets)  # 7A-7C, AR1000TC
        choices.append((tax - credit, (agi, nets, tax, credit)))

    add([max(0, agi - max(item, std * (1 + joint)))], 1 + joint)
    shared = r.intrec + r.dividends + r.stcg + r.ltcg // 2 + (r.ui if y > 2021 else 0)
    spouse = r.swages + shared // 2 + second - spouse_exempt
    if joint and agi >= spouse:
        # Line 27 mandates the larger total. AR3 lines 33-35 require a whole percent.
        deduction = max(2 * std, item)
        percent = dollar(100 * (agi - spouse) / max(1, agi))
        first = dollar(item * percent / 100) if item > 2 * std else std
        add([max(0, agi - spouse - first), max(0, spouse - deduction + first)], 1)
    if not pension and r.mstat != 6:
        # Low income qualifications 1-5. Each column begins with a zero band.
        low = tables("AR", y)[1]
        index = (3 if joint else 1 if head else 0) + (r.depx >= 2)
        bands = low[index]
        if gross <= bands[-1][1]:
            value = next(c for a, b, c in bands if agi <= b)
            add([agi], 1 + joint, value)
    # AR2441 lines 3-10, AR1000F line 35.
    count = sum(0 < getattr(r, f"age{i}") < 13 for i in range(1, 5))
    expense = min(r.childcare, 3000 * min(2, count), max(0, r.pwages + r.pbusinc))
    if joint:
        expense = min(expense, r.swages)
    rate = max(20, 35 - max(0, ceil((f.v10 - 15000) / 2000)))
    care = dollar(dollar(expense * rate / 100) * 0.2) if r.mstat != 6 else 0
    due, details = min(choices, key=lambda v: v[0])
    return max(0, due - care), (*details, care)


def records(data):
    for row in csv.DictReader(data.splitlines()):
        yield SimpleNamespace(**{k.strip(): int(float(v)) if float(v).is_integer() else float(v)
                                 for k, v in row.items()})


def compare(data):
    result = subprocess.check_output(["build/taxsim"], input=data, text=True)
    for r, f in zip(records(data), records(result), strict=True):
        assert r.taxsimid == f.taxsimid
        tax, details = (georgia if r.state == 11 else arkansas)(r, f)
        yield r, f, round(f.siitax + f.srebate, 2), tax, details


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["taxsimid", "year", "state", "taxsim", "form", "difference", "srebate",
                     "form_agi", "taxable_a", "taxable_b", "before_credits",
                     "other_credits", "care_credit"])
    with open(sys.argv[1]) as source:
        for r, f, actual, expected, details in compare(source.read()):
            if abs(actual - expected) > 5:
                agi, net, before, other, care = details
                bases = net if isinstance(net, list) else [net]
                writer.writerow([r.taxsimid, r.year, r.state, actual, expected,
                                 f"{actual - expected:.2f}", f.srebate, agi,
                                 bases[0], bases[1] if len(bases) == 2 else "",
                                 before, other, care])
