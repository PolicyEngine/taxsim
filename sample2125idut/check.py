"""From repository root, run python3 sample2125idut/check.py draw for inputs
or replace draw with the input filename for differences. Both print CSV.
Needs tools/build.sh and git fetch --depth 1 origin data/forms-text-2021-2025.
Full-year residents, private pensions, ordinary securities, no SNAP,
excluded care benefits, exempt interest or special-purpose donations.
"""

import csv
import io
import math
import random
import subprocess
import sys
from functools import cache
from types import SimpleNamespace


def draw():
    rng = random.Random(20270111)
    pick, chance = rng.randint, rng.random
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow([
        "taxsimid", "year", "state", "mstat", "page", "sage", "depx", "age1",
        "age2", "age3", "age4", "pwages", "swages", "pbusinc", "intrec",
        "dividends", "ltcg", "stcg", "pensions", "gssi", "ui", "rentpaid",
        "proptax", "mortgage", "charcash", "childcare", "opt1", "opt1v", "idtl",
    ])
    for block in range(10):
        statuses = [1] * 40 + [2] * 36 + [6] * 4
        rng.shuffle(statuses)
        seniors = [True] * 20 + [False] * 60
        rng.shuffle(seniors)
        for i, (status, old) in enumerate(zip(statuses, seniors)):
            joint = status == 2
            age = pick(65, 85) if old else pick(19, 64)
            spouse = min(85, max(19, age + pick(-6, 6))) if joint else 0
            n = 0
            if 20 <= age <= 60 and chance() < (0.65 if joint else 0.36):
                n = rng.choices([1, 2, 3, 4], [42, 36, 16, 6])[0]
            kids = sorted([pick(0, min(17, age - 19)) or 0.5 for _ in range(n)])
            wages = 0 if chance() < (0.68 if old else 0.055) else round(
                rng.triangular(0, 250000 if chance() < 0.22 else 120000, 48000))
            second = int(wages * rng.uniform(0.15, 0.5)) if joint and chance() < 0.5 else 0
            business = pick(-9500, 39000) if chance() < 0.15 else 0
            owner = chance() < (0.82 if old or joint else 0.47)
            care = (kids and kids[0] < 13 and status != 6 and wages
                    and (not joint or second) and chance() < 0.45)
            out.writerow([
                block * 80 + i + 1, 2021 + block // 2, (13, 45)[block % 2],
                status, age, spouse, n, *kids, *([0] * (4 - n)), wages - second,
                second, business, pick(1, 4200) if chance() < 0.43 else 0,
                pick(1, 8000) if chance() < 0.24 else 0,
                pick(-5000, 22000) if chance() < 0.18 else 0,
                pick(-3000, 4000) if chance() < 0.09 else 0,
                pick(3000, 65000) if age >= 55 and chance() < 0.56 else 0,
                pick(9000, 42000) if age >= 62 and chance() < 0.86 else 0,
                pick(500, 11000) if chance() < 0.05 else 0,
                0 if owner else pick(5200, 28500), pick(700, 9200) if owner else 0,
                pick(1500, 24000) if owner and chance() < 0.69 else 0,
                pick(25, 6000) if chance() < 0.46 else 0,
                pick(500, 15300) if care else 0, 88, 1, 2])


@cache
def table(year):
    # Idaho Form 40 instructions pp. 53-64, groups of four across the page.
    name = ("11-15-2021", "03-01-2023")[year - 2021]
    source = f"830015173fed10653ceb155c520e713f625122fd:ID/{year}/EIN00046_{name}.txt"
    pages = subprocess.check_output(["git", "show", source], text=True)
    result = {}
    for line in pages.splitlines():
        fields = line.replace(",", "").split()
        if len(fields) in (4, 8, 12) and all(x.isdecimal() for x in fields):
            for low, high, single, married in zip(*[iter(map(int, fields))] * 4):
                if high == low + 50 and low % 50 == 0:
                    result[low] = single, married
    assert len(result) == 2000, len(result)
    return result


def rate(amount, points):
    return (max(0, amount) * points + 50000) // 100000


def standard(r):
    # Idaho Form 40 line 16 worksheet, base and age boxes 12a-b.
    i = r.year - 2021
    base = (12550, 12950, 13850, 14600, 15000)[i]
    married = r.mstat != 1
    extra = ((1350, 1400, 1500, 1550, 1600) if married else
             (1700, 1750, 1850, 1950, 2000))[i]
    if r.mstat == 2:
        base *= 2
    elif not married and r.depx:
        base = (18800, 19400, 20800, 21900, 22500)[i]
    return base + extra * ((r.page >= 65) + (r.sage >= 65))


def senior_deduction(r, f):
    # US 2025 Schedule 1-A lines 31-37, also Utah line 21 worksheet step 3.
    if r.year != 2025 or r.mstat == 6:
        return 0
    threshold = 150000 if r.mstat == 2 else 75000
    amount = max(0, 6000 - rate(f.agi - threshold, 6000))
    return amount * ((r.page >= 65) + (r.sage >= 65))


def idaho(r, f, kids, federal_update=False):
    i = r.year - 2021
    wide = r.mstat == 2 or (r.mstat == 1 and r.depx > 0)
    # 39R B6 worksheet lines 1-7, B7 taxable Social Security.
    # 2021 corrections quoted in doc/state-child-mfs-co-id-md-mo-ne-nm.md.
    limit = min(2, sum(a < 13 for a in kids)) * (8000 if not i else 3000)
    if i >= 2 and limit:
        limit = 12000
    care = max(0, min(r.childcare, limit, r.pwages + r.pbusinc - f.halfse,
                      r.swages if r.mstat == 2 else limit))
    # Form 40 lines 13-19, 2021 line 16 worksheet step 6.
    std = standard(r) + (min(r.charcash, 600 if r.mstat == 2 else 300) if not i else 0)
    # Sensitivity only. The September 2025 booklet predates the March revision.
    # US 1040 line 12e and Schedule 1-A lines 31-37.
    extra = 0
    if federal_update and i == 4:
        std += 1500 if r.mstat == 2 else (1125 if r.mstat == 1 and kids else 750)
        extra = senior_deduction(r, f)
    deduction = max(std, f.item - f.salt) + extra
    income = max(0, f.agi - f.ss - care - deduction - f.qbi)
    if i < 2:  # Line 20, p. 64 schedules above the printed table.
        if income < 100000:
            gross = table(r.year)[income // 50 * 50][wide]
        else:
            gross = ((6257, 6014), (5767, 5535))[i][wide]
            gross += rate(income - 100000, (6500, 6000)[i])
    else:  # Line 20 tax worksheet steps 2-4.
        floor = (4489, 4673, 4811)[i - 2] * (1 + wide)
        gross = rate(income - floor, (5800, 5695, 5300)[i - 2])
    # Form 40 child credit line 25 (24 in 2025), grocery/food line 43.
    child = 205 * sum(a < (18 if not i else 17) for a in kids)
    food = (100, 100, 120, 120, 155)[i] * (1 + (r.mstat == 2) + r.depx)
    if i < 4:
        food += 20 * ((r.page >= 65) + (r.sage >= 65))
    # Who Must File p. 2 and Form 40 line 32 (31 in 2025).
    receipts = sum(max(0, x) for x in (
        r.pwages, r.swages, r.pbusinc, r.intrec, r.dividends, r.ltcg, r.stcg,
        r.pensions, f.ss, r.ui))
    cutoff = 5 if r.mstat == 6 else (std if i else standard(r))
    fund = 10 if receipts >= cutoff else 0
    return max(0, gross - child) - food + fund, (
        income, gross, deduction, care, child, food, fund)


def utah(r, f, kids, diagnostic=False):
    i = r.year - 2021
    # TC-40 p. 1 lines 2, 4-11, 17. Single, joint, head, separate.
    status = 3 if r.mstat == 6 else (1 if r.mstat == 2 else int(bool(kids)) * 2)
    points, exemption, single, head = (
        (4950, 1750, 15095, 22643), (4850, 1802, 15548, 23322),
        (4650, 1941, 16742, 25114), (4550, 2046, 17652, 26478),
        (4500, 2111, 18213, 27320))[i]
    gross = rate(f.agi, points)
    count = r.depx + (sum(a < 1 for a in kids) if i >= 2 and not diagnostic else 0)
    # TC-40 lines 12-22, line 14 changed to Schedule A 5e less 5b/c in 2025.
    tax = f.salt if i == 4 else min(10000, f.state_paid)
    initial = rate(count * exemption + f.deduction - tax, 6000)
    phase = rate(f.agi - (single, 2 * single, head, single)[status], 1300)
    credit = max(0, initial - phase)
    # Qualified Exempt Taxpayer worksheet step 2 uses the base amounts.
    exempt = ((12550, 25100, 18800, 12550), (12950, 25900, 19400, 12950),
              (13850, 27700, 20800, 13850), (14600, 29200, 21900, 14600),
              (15750, 31500, 23625, 15750))[i][status]
    if f.agi <= exempt + senior_deduction(r, f):
        gross = 0
    # TC-40A Part 3 codes 18 and AH, mutually exclusive worksheets.
    eligible = sum(a >= r.year - 1952 for a in (r.page, r.sage))
    retirement = 450 * eligible - rate(f.agi - (25000, 32000, 32000, 16000)[status], 2500)
    low = (30000, 37000, 45000, 45000, 54000)[i]
    if diagnostic and i == 1:
        low = 37200  # uttax21 lines 530-535
    high = (50000, 62000, 75000, 75000, 90000)[i]
    ss = rate(f.ss, points) - rate(f.agi - (low, high, high, high // 2)[status], 2500)
    senior = max(0, retirement, ss)
    # TC-40A AM worksheet and AT lines 1-11.
    earned = rate(f.eic, (0, 15000, 20000, 20000, 20000)[i])
    if i >= 2:
        earned = min(earned, r.pwages + r.swages)
    young = sum(1 <= a <= 3 if i == 3 else a < 6 for a in kids) if i >= 3 else 0
    if diagnostic and i == 3:
        young = sum(a < 4 for a in kids)  # uttax21 lines 553-558
    child = max(0, 1000 * young - rate(f.agi - (43000, 54000, 43000, 27000)[status], 10000))
    return max(0, gross - credit - senior - earned - child), (
        f.agi, gross, credit, senior, earned, child, 0)


def federal(r, data):
    # idtl=2 v17 is the elected Schedule A amount. v13 can still show
    # the unused standard deduction. Recover 5e from this sample's expenses.
    v = {k: math.floor(float(x) + 0.5) for k, x in data.items()}
    item = v["v17"]
    salt = max(0, item - r.proptax - r.mortgage - r.charcash)
    paid = max(0, v["siitax"]) if item else 0
    if r.state == 45 and item:
        # idtl=2 omits the federal sales election. Reproduce saletx.for
        # (UT 2015 coefficients, misc.for xndxa) even when 5e is capped.
        index = (2.512278, 2.59048, 2.77388, 2.92366952, 3.01137)[r.year - 2021]
        scale = index / 2.120
        base = float(data["v10"]) + r.gssi - float(data["v12"])
        people = 1 + (r.mstat == 2) + r.depx
        sales = scale * math.exp(0.460) * (max(0, base) / scale)**0.5401 * people**0.1839
        if sales > float(data["siitax"]):
            paid = salt = 0
    # Only the primary has business income. Recover Schedule 1 line 15
    # as the adjustment between gross taxable receipts and federal AGI.
    loss = 1500 if r.mstat == 6 else 3000
    half = (r.pwages + r.swages + r.pbusinc + r.intrec + r.dividends +
            r.pensions + r.ui + max(-loss, r.ltcg + r.stcg) + v["v12"] - v["v10"])
    return SimpleNamespace(agi=v["v10"], ss=v["v12"], qbi=v["qbid"],
                           item=item, deduction=item or v["v13"],
                           halfse=half, salt=salt, state_paid=paid, eic=v["v25"])


def explain(r, f, kids, net, form, detail):
    """Change only the suspected lines and show the residual against TAXSIM.

    These counterfactuals never feed the independent form calculation.
    """
    scenario = ""
    if r.state == 45:
        trial = utah(r, f, kids, diagnostic=True)[0]
        if r.year == 2022:
            cause = "single Social Security phase-out"
        else:
            cause = "newborn exemption"
            if r.year == 2024 and net < form:
                cause += " and child credit age"
    elif r.year == 2021:
        cause = "cash gifts on line 16"
        no_gift = SimpleNamespace(**(vars(r) | {"charcash": 0}))
        trial = idaho(no_gift, f, kids)[0]
    elif r.year == 2025:
        scenario, adjusted = idaho(r, f, kids, True)
        trial = scenario
        cause = "2025 revision unverified"
        if adjusted[-1] != detail[-1]:
            cause += " - filing threshold"
        elif senior_deduction(r, f):
            cause += " - senior deduction"
        else:
            cause += " - standard deduction"
        # idtax22 lines 586-590 still constrain the subtraction to $10,000.
        limited = min(f.salt, max(0, (5000 if r.mstat == 6 else 10000) - r.proptax))
        if limited < f.salt:
            capped = SimpleNamespace(**(vars(f) | {"salt": limited}))
            trial = idaho(r, capped, kids, True)[0]
            if trial != scenario:
                cause = "Schedule A line 5e cap"
    else:
        trial = form
        cause = "review"
    residual = round(net - trial, 2)
    return scenario, cause if abs(residual) <= 5 else "review", trial, residual


def compare(path):
    with open(path) as stream:
        inputs = stream.read()
    results = subprocess.check_output(["build/taxsim"], input=inputs, text=True)
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow([
        "taxsimid", "year", "state", "siitax", "srebate", "net", "form", "delta",
        "taxable", "gross", "deduction_or_credit", "care_or_senior", "child_or_eic",
        "food_or_child", "fund", "federal_update", "cause", "trial", "residual",
    ])
    counts = {}
    for raw, data in zip(csv.DictReader(io.StringIO(inputs)),
                         csv.DictReader(io.StringIO(results)), strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in raw.items()})
        assert r.taxsimid == float(data["taxsimid"])
        kids = [getattr(r, f"age{j + 1}") for j in range(r.depx)]
        f = federal(r, data)
        form, detail = (idaho if r.state == 13 else utah)(r, f, kids)
        net = round(float(data["siitax"]) + float(data["srebate"]), 2)
        delta = round(net - form, 2)
        key = r.year, r.state
        counts[key] = counts.get(key, 0) + (abs(delta) <= 5)
        if abs(delta) > 5:
            audit = explain(r, f, kids, net, form, detail)
            out.writerow([r.taxsimid, *key, data["siitax"], data["srebate"],
                          net, form, delta, *detail, *audit])
    print(counts, file=sys.stderr)


if __name__ == "__main__":
    if sys.argv[1] == "draw":
        draw()
    else:
        compare(sys.argv[1])
