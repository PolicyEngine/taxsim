"""Compare 2021-25 full-year returns with the printed forms, from repo root.

git fetch --depth 1 origin data/forms-text-2021-2025
python sample2125mevt/calculator.py draw
build/taxsim < sample2125mevt/returns.csv | python sample2125mevt/calculator.py compare sample2125mevt/returns.csv

Use the same input twice for a different sample. Dollar amounts, no other
income or deductions, employer pensions, ordinary stocks and cash gifts,
no special provider status. 'aligned' splits joint pensions and benefits
and assumes accredited Vermont care. Positive delta means higher TAXSIM tax.
The first column of each tax table is inclusive. No survey weights.
"""

import csv
import random
import re
import subprocess
import sys
from functools import cache
from math import ceil, floor
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def draw():
    # Fill each state-year quota without changing any household totals.
    rng = random.Random(20270122)
    rows = list(households())
    for offset in range(0, len(rows), 80):
        block = rows[offset:offset + 80]
        available = [r for r in block if r["mstat"] == 2 and r["pwages"] and not r["swages"]]
        needed = 17 - sum(r["swages"] > 0 for r in block)
        for r in rng.sample(available, needed):
            r["swages"] = int(r["pwages"] * rng.uniform(.2, .6))
            r["pwages"] -= r["swages"]
    return rows


def households():
    rng = random.Random(20270122)
    pick = rng.randint
    chance = rng.random
    for year in range(2021, 2026):
        for state in (20, 46):
            statuses = [1] * 42 + [2] * 34 + [6] * 4
            seniors = [True] * 20 + [False] * 60
            rng.shuffle(statuses)
            rng.shuffle(seniors)
            couples = 0
            for i, (status, old) in enumerate(zip(statuses, seniors)):
                joint = status == 2
                age = pick(65, 85) if old else pick(19, 64)
                spouse = min(85, max(19, age + pick(-6, 6))) if joint else 0
                kids = []
                if 21 <= age <= 60 and chance() < (.62 if joint else .31):
                    kids = sorted(
                        pick(0, min(17, age - 19)) or .5
                        for _ in range(rng.choice([1, 1, 1, 2, 2, 2, 3, 4]))
                    )
                wages = int(rng.triangular(0, rng.choice([120000] * 5 + [250000]), 45000))
                if chance() < (.74 if old else .045):
                    wages = 0
                if joint:
                    couples += 1
                second = int(wages * rng.uniform(.2, .6)) if joint and couples % 2 else 0
                owner = chance() < (.8 if old else .62 if age >= 35 else .32)
                invest = chance() < (.46 if old else .21)
                yield dict(
                    taxsimid=(year - 2021) * 160 + 80 * (state == 46) + i + 1,
                    year=year, state=state, mstat=status, page=age, sage=spouse,
                    depx=len(kids), **dict(zip(("age1", "age2", "age3", "age4"), kids + [0] * 4)),
                    pwages=wages - second, swages=second,
                    psemp=pick(-6500, 33000) if chance() < .14 else 0,
                    intrec=int(5000 * chance() ** 3) if chance() < .54 else 0,
                    dividends=pick(50, 5500) if invest else 0,
                    ltcg=pick(-3000, 17000) if invest and chance() < .55 else 0,
                    stcg=pick(-2000, 4000) if invest and chance() < .26 else 0,
                    pensions=pick(3500, 52000) if age >= 58 and chance() < (.67 if old else .2) else 0,
                    gssi=pick(9000, 37000) if age >= 62 and chance() < (.91 if old else .16) else 0,
                    ui=pick(600, 11500) if not old and chance() < .06 else 0,
                    rentpaid=0 if owner else pick(6600, 25800),
                    proptax=pick(900, 9000) if owner else 0,
                    mortgage=pick(1800, 16500) if owner and chance() < (.36 if old else .76) else 0,
                    charcash=int(6000 * chance() ** 2) if chance() < .41 else 0,
                    childcare=pick(500, 11200) if kids and kids[0] < 13 and (not joint or second) and chance() < .45 else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


def dollar(x):
    return floor(x + .500000001)


@cache
def schedules(state, year):
    # 1040ME line 20 and IN-111 line 8. Read the actual tax tables and
    # rate schedules from git, including their independently rounded bases.
    path = ("ME" if state == 20 else "VT") + "/" + str(year)
    names = subprocess.check_output(
        ["git", "ls-tree", "-r", "--name-only", FORMS, path], text=True
    ).splitlines()
    name, = [n for n in names if "gen_instr" in n or "Booklet" in n]
    book = subprocess.check_output(["git", "show", FORMS + ":" + name], text=True)
    cols = 3 if state == 20 else 4
    rows = {}
    rates = [[] for _ in range(cols)]
    for line in book.splitlines():
        line = " ".join(line.replace(",", "").replace("$", "").split())
        words = line.split()
        for i in range(len(words) - cols - 1):
            group = words[i:i + cols + 2]
            if all(s.isdecimal() for s in group):
                a, b, *values = map(int, group)
                if a % 100 == 0 and b == a + 100 and max(values) <= b * .1:
                    rows[a] = values
        if state == 20:
            match = re.search(r"(\d+) plus (6.75|7.15)% of excess over (\d+)", line)
            if match:
                base, rate, start = match.groups()
                rates[(0, 2, 1)[sum(map(len, rates)) // 2]].append(
                    (int(start), int(base), float(rate) / 100)
                )
        else:
            # Single/separate panel, then joint/head. Only rows >= 75k.
            for start, base, rate in re.findall(
                r"(\d+) (?:\d+|-) (\d+)\.00 ([0-9.]+)% \1\b", line
            ):
                if int(start) >= 75000:
                    col = 0 if len(rates[2]) < 3 else 1
                    if len(rates[col]) > len(rates[col + 2]) + (col == 1 and year >= 2023):
                        col += 2
                    rates[col].append((int(start), int(base), float(rate) / 100))
    return rows, rates


def income_tax(r, taxable, status):
    rows, rates = schedules(r.state, r.year)
    if r.state == 20:
        status %= 3
        if taxable < 100:
            return 3 if taxable >= (1 if r.year < 2024 else 50) else 0
    elif taxable < 75000:
        return rows[taxable // 100 * 100][(0, 1, 3, 2)[status]]
    else:
        status = (0, 1, 3, 2)[status]
    if taxable // 100 * 100 in rows:
        return rows[taxable // 100 * 100][status]
    for start, base, rate in reversed(rates[status]):
        if taxable >= start:
            return dollar(base + rate * (taxable - start))
    return dollar(.058 * taxable)


def fairness(r, y, s, old, initial=False):
    # PTFC/STFC lines 2a-d, 3. Restore losses and untaxed benefits.
    total = (r.pwages + r.swages + max(0, r.psemp) + r.intrec + r.dividends
             + max(0, r.ltcg + r.stcg) + r.pensions + r.gssi + r.ui)
    if s == 3:
        return 0, 0
    # Lines 4-12 (4-16 from 2023), no utilities or VA disability.
    group = (0, 1 + (r.depx >= 1), 1 + (r.depx >= 2))[s]
    cap = [(2100,2750,3400),(2200,2800,3450),(2300,3000,3700),
           (2450,3200,3900),(2550,3300,4050)][y][group]
    if old and y >= 3:
        cap = [4000,4100][y - 3]
    cost = min(cap, r.proptax + dollar(.15 * r.rentpaid))
    limit = (2000 if y >= 3 else 1500) if old else 1000
    pt = min(limit, max(0, cost - dollar(total * (.04 if y else .05))))
    # Sales tax tables, final page. First band ends and step sizes.
    end = [(21350,42700,32000),(21850,43700,32800),(23300,46600,34950),
           (24750,49500,37100),(25450,50950,38200)][y][s]
    # Head columns are 0-1, 2, 3+. Joint columns are 0, 1, 2+.
    column = min(2, max(0, r.depx - (s == 2 and not initial)))
    amount = [(180,205,235),(185,210,240),(200,225,255),
              (210,240,270),(215,250,280)][y][column]
    if s == 0:
        amount = [130,130,140,150,155][y]
    steps = max(0, ceil((total - end) / (500,1000,750)[s]))
    return pt, max(0, amount - steps * (10,20,15)[s])


@cache
def childless_table(year, joint):
    # Pub 596 EIC Table, columns 0 children, single or married joint.
    book = subprocess.check_output(
        ["git", "show", f"{FORMS}:US/{year}/p596.txt"], text=True
    )
    values = {}
    for line in book.splitlines():
        words = line.replace(",", "").replace("*", "0").split()
        for i in range(len(words) - 9):
            group = words[i:i + 10]
            if all(w.isdecimal() for w in group):
                low, high, *credit = map(int, group)
                if low == 1 and high == 50:
                    values[0] = credit[4 if joint else 0]
                elif 0 < low < 30000 and low % 50 == 0 and high == low + 50:
                    values[low] = credit[4 if joint else 0]
    return values


def maine_eic(r, f, y, s):
    # Maine EIC worksheet line 1 special instructions, pro forma
    # federal Worksheet A/B. Assume valid SSNs, no foreign income.
    if not y or r.depx or s == 3 or max(r.page, r.sage) >= 25:
        return f.eic
    investment = r.intrec + r.dividends + max(0, r.ltcg + r.stcg)
    if investment > [0,10300,11000,11600,11950][y]:  # Pub 596 rule 6
        return 0
    values = childless_table(r.year, s == 1)
    # The young filers in this sample have wages only as earned income.
    earned = r.pwages + r.swages + r.psemp
    if r.psemp:
        earned -= dollar(.5 * .153 * max(0, .9235 * r.psemp))
    if earned <= 0:
        return 0
    credit = values.get(earned // 50 * 50, 0)
    maximum = max(values.values())
    if f.agi > max(k for k,v in values.items() if v == maximum):
        credit = min(credit, values.get(f.agi // 50 * 50, 0))
    return credit


def maine(r, f, y, s, old, aligned=False):
    # 1040ME lines 14-16, Schedule 1S line 4 and Social Security.
    # One pension and benefits with the same owner. For the missing
    # 2024 Schedule 1S P2 see doc/maine/me-credits.md (pension table).
    cap = [10000,25000,30000,45864,48216][y]
    pension = min(r.pensions, max(0, cap - r.gssi))
    if aligned and s == 1 and min(r.page, r.sage) >= 55:
        pension = min(r.pensions, max(0, 2 * cap - r.gssi))
    agi = f.agi - f.taxable_ss - pension
    # Line 17 chart, Schedule 2 (real estate taxes restored, no income tax).
    standard = [(12550,25100,18800),(12950,25900,19400),(13850,27700,20800),
                (14600,29200,21900),(15000,30000,22500)][y][s % 3]
    standard += old * ([1700,1750,1850,1950,2000] if s in (0,2)
                       else [1350,1400,1500,1550,1600])[y]
    item = min(r.proptax + r.mortgage + min(r.charcash, max(0, .6 * f.agi)),
               [30400,31150,33200,35250,36300][y])
    # Schedule 2 lines 1, 2a, 3b. Only federal itemizers. The CSV
    # gives total Schedule A but not line 5e, so reconstruct non-tax
    # components from the only two expenses in these households.
    if not f.item and not f.initial:
        item = 0
    # Deduction phaseout worksheet lines 2-8.
    start = [(83850,167700,125750),(85850,171700,128750),(91500,183050,137300),
             (97150,194300,145750),(100000,200050,150000)][y][s % 3]
    fraction = min(1, max(0, (agi - start) / (75000,150000,112500)[s % 3]))
    deduction = max(standard, item)
    deduction -= dollar(deduction * dollar(fraction * 10000) / 10000)
    # Lines 18-20. No spouse exemption on separate returns.
    exemption = [4300,4450,4700,5000,5150][y] * (1 + (s == 1))
    # Personal exemption phaseout worksheet lines 2-8.
    threshold = [(279500,335400,307450,167700),(286200,343400,314800,171700),
                 (305150,366100,335650,183050),(323900,388650,356300,194325),
                 (333450,400100,366750,200050)][y][s]
    fraction = min(1, max(0, (agi - threshold) / (62500 if s == 3 else 125000)))
    exemption -= dollar(exemption * dollar(fraction * 10000) / 10000)
    taxable = max(0, agi - deduction - exemption)
    gross = income_tax(r, taxable, s)
    # Schedule A dependent exemption, line 8 then line 1 from 2024.
    dep = 300 * r.depx
    if y == 4:
        start = (100000,150000,125000,75000)[s]
        dep = max(0, 305 * (r.depx + r.young) - 20 * max(0, ceil((agi - start) / 500)))
    # Child care worksheet lines 2-6, EIC worksheet lines 1-3.
    care = dollar(.25 * f.care)
    federal = f.eic if f.initial else maine_eic(r, f, y, s)
    earned = dollar(federal * (.2 if not y else .25 if r.depx else .5))
    pt, st = fairness(r, y, s, old, f.initial)
    net = max(0, gross - max(0, care - 500) - (dep if y < 3 else 0))
    tax = net - min(500, care) - earned - pt - st - (dep if y >= 3 else 0)
    return {
        "tax": tax, "taxable": taxable, "gross": gross, "dep": dep, "care": care,
        "earned": earned, "property": pt, "sales": st, "gift": 0,
    }


def vermont(r, f, y, s, old, aligned=False):
    # IN-112 retirement worksheet lines 4-10 and IN-153 lines 1,9,19-21.
    end = [55000,60000,60000,60000,65000][y] + 15000 * (s == 1)
    share = min(100, max(0, dollar((end - f.agi) / 100)))
    ss = dollar(f.taxable_ss * share / 100)
    gains = max(0, min(5000, r.ltcg, r.ltcg + r.stcg, dollar(.4 * f.ti)))
    # IN-111 lines 4-7.
    standard = [(6350,12700,9500),(6500,13050,9800),(7000,14050,10550),
                (7400,14850,11100),(7650,15300,11450)][y][s % 3]
    standard += old * [1050,1050,1150,1200,1250][y]
    exemption = [4350,4500,4850,5100,5300][y] * (1 + (s == 1) + r.depx)
    taxable = max(0, f.agi - ss - gains - standard - exemption)
    # IN-111 lines 8, 11-13. IN-119 regular care credit in 2021.
    gross = max(income_tax(r, taxable, s), dollar(.03 * f.agi) if f.agi > 150000 else 0)
    gift = dollar(.05 * min(20000, r.charcash))
    care = dollar((.72 if y else .24) * f.care)
    # IN-112 refundable credits, child table and EIC lines 6-7 (10-11 in 2022).
    children = r.young + (y == 4) * r.six
    dep = children * max(0, 1000 - 20 * max(0, ceil((f.agi - 125000) / 1000))) if y else 0
    earned = dollar(f.eic * (.36 if not y else 1 if y == 4 and not r.depx else .38))
    tax = max(0, gross - gift - (0 if y else care)) - dep - earned - (care if y else 0)
    # 2021 IN-112 Part II line 1 alternative for accredited providers.
    if aligned and not y and f.agi < (40000 if s == 1 else 30000):
        care = dollar(.5 * f.care)
        tax = max(0, gross - gift) - earned - care
    # Schedule SE 4a,4c,6 and IN-111 child care contribution worksheet
    # lines 1-6 (2024), 1-4 (2025). All work in Vermont.
    se = dollar(.9235 * r.psemp)
    contribution = dollar(se * .0011 * (.5 if y == 3 else 1)) if y >= 3 and se >= 400 else 0
    if f.initial:
        contribution = 0
    return {
        "tax": tax + contribution, "taxable": taxable, "gross": gross,
        "dep": dep, "care": care, "earned": earned, "property": 0, "sales": 0,
        "gift": gift, "contribution": contribution,
    }


def compare(inputs, results):
    for raw, output in zip(csv.DictReader(inputs), csv.DictReader(results, skipinitialspace=True), strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k,v in raw.items()})
        o = {k.strip(): float(v) for k,v in output.items() if v.strip()}
        assert r.taxsimid == o["taxsimid"]
        ages = [r.age1, r.age2, r.age3, r.age4]
        r.young = sum(0 < a < 6 for a in ages)
        r.six = ages.count(6)
        s = 1 if r.mstat == 2 else 3 if r.mstat == 6 else 2 if r.depx else 0
        old = (r.page >= 65) + (r.sage >= 65)
        f = SimpleNamespace(agi=dollar(o["v10"]), taxable_ss=dollar(o["v12"]), item=o["v17"],
                            ti=dollar(o["v18"]), care=dollar(o["v24"]), eic=dollar(o["v25"]))
        calculate = maine if r.state == 20 else vermont
        f.initial = True
        first = calculate(r, f, r.year - 2021, s, old)["tax"]
        f.initial = False
        line = calculate(r, f, r.year - 2021, s, old)
        line.setdefault("contribution", 0)
        aligned = calculate(r, f, r.year - 2021, s, old, aligned=True)["tax"]
        sim = round(o["siitax"] + o["srebate"], 2)
        reason = "review"
        if abs(sim - line["tax"]) <= 5:
            if r.state == 46:
                reason = "contribution" if first != line["tax"] else "within tolerance"
            elif first == line["tax"]:
                reason = "within tolerance"
            else:
                reason = "sales table" if s == 2 else "pro forma EIC"
        elif abs(sim - aligned) <= 5:
            reason = "pension ownership" if r.state == 20 else "provider accreditation"
        elif (
            r.state == 46 and r.year >= 2022 and not f.item and line["gift"]
            and abs(sim - aligned - min(line["gross"], line["gift"])) <= 5
        ):
            reason = "#1581 gifts"
        yield dict(taxsimid=r.taxsimid, year=r.year, state=r.state, sim=sim,
                   rebate=o["srebate"], delta=round(sim-line["tax"], 2), **line,
                   aligned=aligned, first=first, first_delta=round(sim-first, 2), reason=reason)


def emit(rows):
    for i, row in enumerate(rows):
        if not i:
            writer = csv.DictWriter(sys.stdout, row.keys(), lineterminator="\n")
            writer.writeheader()
        writer.writerow(row)


if __name__ == "__main__":
    if sys.argv[1] == "draw":
        emit(draw())
    else:
        with open(sys.argv[2]) as inputs:
            emit(r for r in compare(inputs, sys.stdin)
                 if max(abs(r["delta"]), abs(r["first_delta"])) > 5)
