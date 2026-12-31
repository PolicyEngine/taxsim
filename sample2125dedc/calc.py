"""Synthetic returns and state worksheets. Run from the repository root.

python3 sample2125dedc/calc.py draw
build/taxsim < sample2125dedc/returns.csv | python3 sample2125dedc/calc.py compare
Forms snapshot 04ecfa7927a16d8c7933039122abfa3b685c6cde.

Both modes print CSV. For another sample pass its path after compare and
feed the same rows to TAXSIM in the same order, using the draw schema.
Use whole-dollar inputs, full-year insured residents, unsubsidized rent,
eligible gifts and licensed care. This covers the sample's income range
and components. It is not a general return preparer. Where a D-40
worksheet is missing, the form column estimates it from adjacent years.
The statutory column changes only the DC childless EITC phaseout.
"""

import csv
import random
import sys
from types import SimpleNamespace


def draw():
    r = random.Random(20270120)
    pick = r.randint

    def chance(p, lo, hi):
        return pick(lo, hi) if r.random() < p else 0

    def wage():
        return pick(15000, 120000) if r.random() < .80 else pick(1, 250000)

    for block in range(10):
        statuses = [1] * 40 + [2] * 36 + [6] * 4
        r.shuffle(statuses)
        seniors = set(r.sample(range(80), 20))
        dual = set(r.sample([i for i, m in enumerate(statuses) if m == 2], 18))
        for i, m in enumerate(statuses):
            a = pick(65, 85) if i in seniors else pick(19, 64)
            b = min(85, max(19, a + pick(-7, 7))) if m == 2 else 0
            kids = []
            if 21 <= a <= 59 and r.random() < (.68 if b else .42):
                n = r.choices([1, 2, 3, 4], [44, 36, 15, 5])[0]
                kids = sorted(r.sample(range(min(18, a - 16)), n))
            ages = [k or .5 for k in kids] + [0] * (4 - len(kids))
            w = wage() if i in dual or r.random() > (.74 if a >= 65 else .07) else 0
            s = wage() if i in dual else 0
            business = chance(.16, -8500, 32000)
            owner = r.random() < (.76 if a >= 50 else .45)
            yield {
                "taxsimid": block * 80 + i + 1,
                "year": 2021 + block // 2,
                "state": 8 + block % 2,
                "mstat": m, "page": a, "sage": b, "depx": len(kids),
                "age1": ages[0], "age2": ages[1], "age3": ages[2], "age4": ages[3],
                "pwages": w, "swages": s, "pbusinc": business,
                "intrec": chance(.56, 1, 3000),
                "dividends": chance(.28, 1, 6000),
                "ltcg": chance(.2, -4000, 18000),
                "stcg": chance(.10, -2500, 5000),
                "pensions": chance(.68 if a >= 60 else .025, 2000, 55000),
                "gssi": chance(.91 if a >= 65 else .22 if a >= 62 else 0, 8000, 38000),
                "pui": chance(.065 if a < 65 else .01, 500, 11500),
                "rentpaid": 0 if owner else pick(6000, 33000),
                "proptax": pick(800, 9000) if owner else 0,
                "mortgage": chance(.48 if a >= 65 else .82, 1200, 24500) if owner else 0,
                "charcash": chance(.48, 20, 5500),
                "childcare": chance(.53, 600, 16000) if kids and kids[0] < 13 else 0,
                "opt1": 88, "opt1v": 1, "idtl": 2,
            }


def dollar(x):
    return int(x + .50000001)


def tax(x, de, year):
    # PIT-RES 23 (2021-23), 24 (2024-25), TY23/24 table and schedule.
    # DE 2021 3-PIT rate schedule. D-40 20, Calc I
    # and tables (2024 pp85-94). Reconstruct $50 bands at their midpoints.
    if x <= 0:
        return 0
    if de:
        if x >= 60000:
            return dollar(2943.50 + .066 * (x - 60000))
        bands = [(2000, 2.2), (5000, 3.9), (10000, 4.8), (20000, 5.2), (25000, 5.55)]
    else:
        bands = [(0, 4), (10000, 6), (40000, 6.5), (60000, 8.5)]
        bands.append((350000, 8.75) if year == 2021 else (250000, 9.25))
    if x < (60000 if de else 100000):
        x = x // 50 * 50 + 25
    total = 0
    for start, rate in reversed(bands):
        total += max(0, x - start) * rate
        x = min(x, start)
    return dollar(total / 100)


def calculate(t, agi, ss, itemized, care, eic, *, statute=False):
    y = t.year - 2021
    joint = t.mstat == 2
    ages = [t.page, t.sage] if joint else [t.page]
    n = len(ages)
    gains = max(t.ltcg + t.stcg, -1500 if t.mstat == 6 else -3000)
    inv = gains + t.intrec + t.dividends
    # PIT-RES allocation worksheet, D-40 Schedule S J. Joint accounts,
    # private pensions shared unless only one spouse is at least 55.
    # Match penalloc for ownership only. pui and pbusinc belong to the
    # primary on the PIT-RES line 1 worksheet, rows 12 and 6 respectively.
    spouse_pension = 0
    if joint:
        if (t.page >= 55) == (t.sage >= 55):
            spouse_pension = round(t.pensions / 2)
        elif t.sage >= 55:
            spouse_pension = t.pensions
    # DC D-40 2024 booklet, Unemployment Insurance (effective 2021)
    # and DE 2021 PIT-RES instructions, Unemployment Benefits.
    exempt_ui = t.state == 9 or y == 0
    income = agi - ss - (t.pui if exempt_ui else 0)
    other = t.swages + spouse_pension + round(inv / 2) if joint else 0
    parts = [income - other, other][:n]
    earned = [t.pwages + t.pbusinc, t.swages][:n]
    gifts = min(t.charcash, max(0, dollar(.60 * agi)))  # Schedule A 11
    if t.state == 8:
        # PIT-RES 6,7,8 (8a from 2022). Joint bank example, instructions p6.
        for i, age in enumerate(ages):
            pension = [t.pensions - spouse_pension, spouse_pension][i]
            eligible = inv - min(0, gains)  # net gains only
            share = eligible if not joint else [eligible - round(eligible / 2), round(eligible / 2)][i]
            parts[i] -= min(12500, max(0, pension + share)) if age >= 60 else min(2000, pension)
        # PIT-RSA 5f,10,14,17. PIT-RES 20-21, 27a/b, 31,34
        # (2021-23 lines 19-20,26a/b,30,33), RSS II 12-17.
        cap = (40000 if y == 4 else 10000) // (2 if t.mstat == 6 else 1)
        items = min(t.proptax, cap) + t.mortgage + gifts
        std = [3250 + 2500 * (a >= 65) for a in ages]
        extra = [110 * (a >= 60) for a in ages]
        choices = []
        for split in range(n):
            # Line 11 worksheet
            base = parts[:] if split else [sum(parts)]
            for i, amount in enumerate(base):
                k = 1 if split else n
                if (ages[i] if split else min(ages)) >= 60 and amount <= 10000*k and (
                    earned[i] if split else sum(earned)
                ) < 2500*k:
                    base[i] -= 2000*k
            positive = sum(max(0, x) for x in base)
            share = dollar(items * max(0, base[0]) / positive) if positive else 0
            for ded in ([std, [share, items-share]] if split else [[sum(std)], [items]]):
                taxable = [v-d for v,d in zip(base, ded)]
                hi = taxable.index(max(taxable))
                net = [tax(v, True, t.year) - (extra[i] if split else sum(extra))
                       for i,v in enumerate(taxable)]
                net[1-hi if split else 0] -= dollar(care * .5)
                # Personal credits example: one per spouse. Only the
                # dependents can move between the columns.
                credits = n + t.depx
                for first in range(1, credits) if split else [credits]:
                    due = [max(0, v - 110*c) for v,c in zip(net, [first, credits-first])]
                    choices.append(sum(due) - max(dollar(.045*eic), min(due[hi], dollar(.2*eic))))
        return min(choices)

    # D-40 4,10,16-20. Schedule S G-1 and Calculation F a-n.
    head = t.mstat == 1 and t.depx
    std = ([18800,19400,20800,21900,22500][y] if head else
           n * [12550,12950,13850,14600,15000][y])
    old = ([1700,1750,1850,1950,2000] if t.mstat == 1 else
           [1350,1400,1500,1550,1600])[y]
    ded = std + old * sum(a >= 65 for a in ages)
    if itemized:
        limit = 100000 if t.mstat == 6 else 200000
        ded = max(0, t.proptax + t.mortgage + gifts - dollar(.05*max(0,income-limit)))
    # Schedule S J(f) allows free allocation. Equalize taxable amounts
    # subject to each column's income and compare with joint tax.
    gross = tax(income-ded, False, t.year)
    if joint:
        first = min(max(round((parts[0]-parts[1]+ded)/2), 0), ded)
        gross = min(gross, tax(parts[0]-first, False, t.year)
                    + tax(parts[1]-ded+first, False, t.year))
    # Schedule H worksheet. Missing 2023 limits use 09dc.for:1221.
    senior = max(ages) >= 70
    ceiling = ([76700,78600,83700,87100,90000] if senior else
               [56200,57600,61300,63900,66000])[y]
    rate = .03 if senior or agi < 25000 else .04 if agi < 52000 else .05
    h = min([1225,1250,1325,1375,1425][y],
            max(0, t.proptax + dollar(.2*t.rentpaid) - dollar(rate*max(0,agi)))) if agi <= ceiling else 0
    # Line 27d/e and childless worksheet A-C (2024 pp22-23).
    # Missing worksheets: doc/older-dependents.md annual table and
    # 2021 age rule. Contrast Section C lines 2, 6-8 with DC Code
    # 47-1806.04(f)(1)(C)(ii), which reduces the maximum instead.
    credit = dollar(eic * [.4,.7,.7,.7,1][y])
    if not t.depx:
        credit = 0
        if (t.mstat != 6 and (not y or any(25 <= a < 65 for a in ages))
                and inv <= [10000,10300,11000,11600,11950][y]):
            wages = agi - ss - inv - t.pensions - t.pui
            peak = [1502,560,600,632,649][y]
            start = [19743,20532,21888,22566,23288][y]
            credit = max(0, min(peak, dollar(max(0,wages)*(.153 if not y else .0765)))
                         - dollar(.0848 * max(0,max(agi,wages)-start)))
            if statute:
                rate = .153 if not y else .0765
                maximum = rate * [9820,7320,7840,8260,8490][y]
                credit = dollar(max(0, min(rate*wages, maximum-.0848*max(0,max(agi,wages)-start))))
    # Schedule ELC 10-12, care assumed equally divided among under-13s.
    children = [a for a in (t.age1,t.age2,t.age3,t.age4) if 0 < a < 13]
    elc = 0
    # ELC instructions exclusion 6 uses taxable income. For illegible
    # early limits use 09dc.for:101-105.
    limit = ([76700,78600,83700,87100,90000] if t.mstat == 6 else
             [153400,157200,167400,174300,180100])[y]
    if children and income - ded <= limit:
        elc = sum(min([1020,1045,1115,1160,1200][y], dollar(t.childcare/len(children)))
                  for a in children if a < 4)
    # D-40 21 needs Form 2441 line 9c, before line 10 limits v24.
    # Reconstruct lines 3-9 only where the federal credit can be capped.
    if y and children and t.mstat != 6 and t.childcare:
        wages = agi - ss - inv - t.pensions - t.pui - t.swages
        expenses = min(t.childcare, 3000*min(2,len(children)), max(0,wages))
        if joint:
            expenses = min(expenses, t.swages)
        percent = max(20, 35 - (max(0, agi-15000)+1999)//2000)
        care = max(care, dollar(expenses*percent/100))
    return max(0, gross - dollar(.32*care)) - h - credit - elc  # D-40 21,27-29


def main():
    out = csv.writer(sys.stdout, lineterminator="\n")
    if sys.argv[1] == "draw":
        for i, row in enumerate(draw()):
            if not i:
                out.writerow(row)
            out.writerow(row.values())
        return
    if sys.argv[1] != "compare":
        raise SystemExit("Use draw or compare")
    out.writerow(["taxsimid", "year", "state", "siitax", "srebate", "taxsim",
                  "form", "delta", "statutory"])
    path = sys.argv[2] if len(sys.argv) > 2 else "sample2125dedc/returns.csv"
    with open(path) as file:
        for row, result in zip(csv.DictReader(file), csv.DictReader(sys.stdin), strict=True):
            t = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k,v in row.items()})
            f = {k.strip(): dollar(float(v)) if float(v) >= 0 else -dollar(-float(v))
                 for k,v in result.items()}
            if (t.taxsimid, t.year, t.state) != (f["taxsimid"], f["year"], f["state"]):
                raise ValueError(f"Unmatched TAXSIM row for {t.taxsimid}")
            # out.for 181-205. v17 identifies the federal election. Rebuild
            # Schedule A excluding state income taxes from its components.
            federal = f["v10"], f["v12"], f["v17"], f["v24"], f["v25"]
            form = calculate(t, *federal)
            actual = float(result["siitax"]) + f["srebate"]
            if abs(actual-form) > 5:
                law = calculate(t, *federal, statute=True)
                out.writerow([t.taxsimid,t.year,t.state,result["siitax"],f["srebate"],
                              f"{actual:.2f}",form,f"{actual-form:.2f}",law])


if __name__ == "__main__":
    main()
