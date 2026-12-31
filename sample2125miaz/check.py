"""From the repo root, after tools/build.sh:

python3 sample2125miaz/check.py draw | diff sample2125miaz/returns.csv -
results=$(build/taxsim < sample2125miaz/returns.csv)
printf '%s\n' "$results" | python3 sample2125miaz/check.py

Use --first to reproduce the initial comparison. Replace returns.csv with
another sample of the same schema to compare other full-year residents.
The draw uses illustrative frequencies, not population weights. Assume
private qualifying pensions, recent assets, separate homes for MFS, cash
gifts without state credits, no other adjustments, ordinary eligible homes
and separately billed heat (standard credit only). Ages are at year end.
Forms refer to the corresponding state and year under forms-text commit
04ecfa7927a16d8c7933039122abfa3b685c6cde. Delta is TAXSIM less form.
"""

import csv
import random
import sys
from collections import Counter
from decimal import Decimal, ROUND_HALF_UP
from math import ceil
from pathlib import Path
from types import SimpleNamespace


def draw():
    rng = random.Random(20270117)
    pick, chance = rng.randint, rng.random
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("taxsimid year state mstat page sage depx age1 age2 age3 age4 "
                     "pwages swages pbusinc intrec dividends ltcg stcg pensions gssi "
                     "pui rentpaid proptax mortgage charcash childcare opt1 opt1v idtl").split())
    i = 0
    for year in range(2021, 2026):
        for state in (23, 3):
            for j in range(80):
                i += 1
                joint = j < 36
                status = 2 if joint else 6 if j >= 76 else 1
                age = pick(65, 85) if j % 4 == 0 else pick(19, 64)
                spouse = min(85, max(19, age + pick(-6, 6))) if joint else 0
                kids = 0
                if chance() < (.64 if joint else .4) and 21 <= age <= 57:
                    kids = rng.choices([1, 2, 3, 4], [40, 38, 16, 6])[0]
                ages = [pick(0, min(18, age - 19)) or .5 for _ in range(kids)]
                old = age >= 65
                wages = round(rng.triangular(0, 155000, 42000))
                if chance() < .08:
                    wages = pick(120000, 250000)
                if chance() < (.72 if old else .06):
                    wages = 0
                dual = joint and j % 4 in (1, 2)
                if dual and not wages:
                    wages = pick(15000, 120000)
                second = round(wages * rng.uniform(.18, .5)) if dual else 0
                business = pick(-8000, 32000) if chance() < .15 else 0
                interest = round(7000 * chance() ** 4) if chance() < .61 else 0
                dividends = pick(1, 5500) if chance() < .29 else 0
                long = pick(-4000, 23000) if chance() < .17 else 0
                short = pick(-3000, 4500) if chance() < .1 else 0
                pension = pick(3000, 52000) if age >= 60 and chance() < .55 else 0
                ss = pick(9000, 36000) if age >= 62 and chance() < (.93 if old else .22) else 0
                ui = pick(500, 12500) if not old and chance() < .07 else 0
                rent = prop = mortgage = 0
                if chance() < (.76 if old or joint else .49):
                    prop = pick(700, 7200)
                    if chance() < (.36 if old else .75):
                        mortgage = pick(1000, 18000)
                else:
                    rent = pick(550, 2300) * 12
                gifts = round(6000 * chance() ** 2) if chance() < .46 else 0
                care = pick(700, 14000) if min(ages, default=99) < 13 and chance() < .45 else 0
                writer.writerow([i, year, state, status, age, spouse, kids, *ages,
                                 *([0] * (4 - kids)), wages - second, second, business,
                                 interest, dividends, long, short, pension, ss, ui,
                                 rent, prop, mortgage, gifts, care, 88, 1, 2])


def pct(x, rate):
    """Whole dollars. Rates are basis points."""
    return (x * rate + 5000) // 10000


def michigan(r, agi, taxable_ss, eic, first=False):
    y = r.year - 2021
    adults = 1 + (r.mstat == 2)
    people = adults + r.depx
    age = max(r.page, r.sage)
    birth = r.year - age
    # MI-1040 lines 9a, 15. Schedule 1 Social Security subtraction.
    exempt = people * (4900, 5000, 5400, 5600, 5800)[y]
    income = agi - taxable_ss
    # Schedule 1 retirement and investment lines (2025 lines 25-28),
    # Form 4884 and Worksheet 3.3. Elect the larger permitted subtraction.
    standard = 0
    if age >= 67 and birth >= 1946:
        standard = 20000 * adults
        if birth > 1952:
            standard = max(0, standard - exempt - taxable_ss)
    cap = (54404, 56961, 61518, 64040, 65897)[y] if birth < 1946 else 0
    if 1946 <= birth < (0, 0, 1959, 1963, 1967)[y]:
        cap = (0, 0, 15380, 32020, 49423)[y]
    pension = min(r.pensions, adults * cap)
    investment = 0
    if birth < 1946:
        limit = (12127, 12697, 13712, 14274, 14688)[y] * adults
        investment = min(max(0, limit - pension),
                         r.intrec + r.dividends + max(0, r.ltcg + r.stcg))
    deduction = max(standard, pension + investment)
    # MI-1040 lines 16-17, 27 (28 in 2025). 2022 original filing.
    # Schedule 1 line 2. The only federal adjustment in these inputs is
    # Schedule 1 line 15, so recover it from gross income less federal AGI.
    gain = max(-1500 if r.mstat == 6 else -3000, r.ltcg + r.stcg)
    gross = (r.pwages + r.swages + r.pbusinc + r.intrec + r.dividends
             + gain + r.pensions + r.pui + taxable_ss)
    addback = max(0, gross - agi) if r.pbusinc > 0 and not first else 0
    tax = pct(max(0, income + addback - deduction - exempt), 405 if y == 2 else 425)
    earned = pct(eic, 600 if y < 2 else 3000)
    # CR lines 12, 14-35 and instructions Tables 2, A and B.
    resources = max(0, income + r.gssi - min(0, r.pbusinc))
    senior = age >= 65
    rate = 320
    if senior and resources <= 6000:
        rate = max(0, ceil(resources / 1000) - 3) * 100
    excess = max(0, r.proptax + pct(r.rentpaid, 2300) - pct(resources, rate))
    share = max(60, 100 - 4 * max(0, ceil(resources / 1000) - 21)) if senior else 60
    cap = (1500, 1600, 1700, 1800, 1900)[y]
    start = (51600, 54000, 58300, 60700, 62500)[y]
    phase = max(0, min(10, 10 - ceil((resources - start) / 1000)))
    home = pct(min(cap, pct(excess, share * 100)), phase * 1000)
    if senior and r.rentpaid and phase:  # CR Worksheet 5 B-E
        home = max(home, min(cap, r.rentpaid - pct(resources, 4000)))
    # CR-7 Table A, lines 38-41 and 47 (36-39 and 45 in 2025).
    allowance = ((497, 672, 846, 1021, 1196, 1371),
                 (524, 706, 888, 1069, 1251, 1433),
                 (562, 760, 958, 1156, 1354, 1552),
                 (581, 788, 995, 1202, 1409, 1616),
                 (604, 815, 1027, 1239, 1451, 1662))[y][people - 1]
    ceiling = ((14186, 19186, 24157, 29156, 34157, 39157),
               (14957, 20157, 25357, 30528, 35729, 40929),
               (16043, 21700, 27357, 33013, 38671, 44329),
               (16586, 22500, 28414, 34328, 40243, 46157),
               (17243, 23271, 29329, 35385, 41443, 47471))[y][people - 1]
    heat = 0
    if resources < ceiling:
        heat = pct(max(0, allowance - pct(resources, 350)), (100, 90, 56, 52, 60)[y] * 100)
    return tax - home - heat - earned, (deduction, tax, earned, home, heat, resources)


def arizona(r, agi, taxable_ss, itemized):
    joint = r.mstat == 2
    head = r.mstat == 1 and r.depx > 0
    people = 1 + joint + r.depx
    y = r.year - 2021
    seniors = (r.page >= 65) + (r.sage >= 65)
    # Form 140 lines 12, 23-24 (post-2011 assets), 30, 38 and 42.
    income = max(0, agi - taxable_ss - pct(max(0, r.ltcg), 2500) - seniors * 2100)
    # Lines 43-45 and page 3 line 7C. No credits for gifts.
    standard = (12550, 12950, 13850, 14600, 15750)[y] * (1 + joint)
    if head:
        standard = (18800, 19400, 20800, 21900, 23625)[y]
    standard += pct(r.charcash, (25, 27, 31, 33, 34)[y] * 100)
    deduction = max(standard, itemized)
    base = max(0, income - deduction)
    # Line 46, Tables X/Y (also allowed below $50,000), then flat tax.
    if y == 0:
        brackets = [(0, 0, 259), (27808, 720, 334), (55615, 1649, 417),
                    (166843, 6287, 450)]
        if joint or head:
            brackets = [(0, 0, 259), (55615, 1440, 334), (111229, 3298, 417),
                        (333684, 12574, 450)]
    elif y == 1:
        brackets = [(0, 0, 255), (57305, 1461, 298) if joint or head else (28653, 731, 298)]
    else:
        brackets = [(0, 0, 250)]
    floor, fixed, rate = max(b for b in brackets if base >= b[0])
    tax = fixed + pct(base - floor, rate)
    # Line 49 Tables I-V, line 50 Worksheet I and Tables I-III.
    credit = sum(100 if getattr(r, f"age{i}") < 17 else 25 for i in range(1, r.depx + 1))
    steps = max(0, ceil((agi - 200000 * (1 + joint)) / 1000))
    credit = pct(credit, max(0, 10000 - 500 * steps))
    limit = 10000
    if joint:
        limit = (20000, 20000, 23600, 27300, 31000)[r.depx]
    if head:
        limit = (20000, 20000, 20135, 23800, 25200)[r.depx]
    family = min(40 * people, 240 if joint or head else 120) if income + 2100 * seniors <= limit else 0
    # Line 56 excise worksheet, 57 Form 140PTC Part 1 and credit table.
    excise = min(100, people * 25) if agi <= (25000 if joint or head else 12500) else 0
    resources = (r.pwages + r.swages + r.intrec + r.dividends + r.pensions
                 + r.pbusinc + max(-1500, r.ltcg + r.stcg))
    start, width = (1750, 100) if people == 1 else (2500, 150)
    band = max(0, ceil((resources - start) / width))
    table = (502, 479, 457, 435, 412, 390, 368, 345, 323, 301, 279,
             256, 234, 212, 189, 167, 145, 123, 100, 78, 56)
    # Assume landlord's allocated property tax covers the maximum.
    home = min(r.proptax or 502, table[band]) if seniors and band < len(table) else 0
    return max(0, tax - credit - family) - excise - home, (deduction, tax, credit, family, excise, home)


def explain(r, f, detail, first):
    """Attribute only after comparison. Keep overlapping causes visible."""
    if r.state == 23:
        return "MI Schedule 1 line 2 omitted" if first else "review"
    deduction, tax, _, _, _, home = detail
    if first and not f["v17"] and f["v35"] > deduction:
        return "AZ Schedule A omitted"
    causes = []
    if f["v37"] != home:
        causes.append("140PTC D (#1574)")
    if f["staxbc"] != tax:
        if r.year == 2025 and max(r.page, r.sage) >= 65 and r.mstat != 6:
            causes.append("federal senior deduction")
        if r.charcash and r.year >= 2022 and deduction > f["v35"]:
            causes.append("140 line 7C")
    return " + ".join(causes) or "review"


def compare(first=False):
    counts = Counter()
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("taxsimid year state taxsim_plus_rebate form delta rebate agi "
                     "taxable_ss deduction gross credit home_or_family heat_or_excise "
                     "resources_or_ptc taxsim_gross taxsim_ptc cause").split())
    with Path(__file__).with_name("returns.csv").open() as inputs:
        for row, result in zip(csv.DictReader(inputs), csv.DictReader(sys.stdin), strict=True):
            r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in row.items()})
            f = {k: int(Decimal(result[k]).to_integral_value(rounding=ROUND_HALF_UP))
                 for k in ("taxsimid", "year", "state", "v10", "v12", "v17", "v25",
                           "v35", "v37", "staxbc", "srebate")}
            if any(getattr(r, k) != f[k] for k in ("taxsimid", "year", "state")):
                raise ValueError(f"Mismatched output for {r.taxsimid}")
            agi, ss = f["v10"], f["v12"]
            if r.state == 23:
                form, detail = michigan(r, agi, ss, f["v25"], first)
            else:
                # AZ Schedule A line 11. v17 is zero if federal standard
                # wins. For these inputs v35 retains federal Schedule A
                # (no medical costs or state-credit gifts to adjust).
                items = f["v17"] if first else f["v17"] or f["v35"]
                form, detail = arizona(r, agi, ss, items)
            paid = round(float(result["siitax"]) + float(result["srebate"]), 2)
            delta = round(paid - form, 2)
            counts[r.year, r.state, abs(delta) <= 5] += 1
            if abs(delta) > 5:
                writer.writerow([r.taxsimid, r.year, r.state, paid, form, delta,
                                 f["srebate"], agi, ss, *detail, f["staxbc"], f["v37"],
                                 explain(r, f, detail, first)])
    print(sorted(counts.items()), file=sys.stderr)


if __name__ == "__main__":
    draw() if sys.argv[1:] == ["draw"] else compare("--first" in sys.argv)
