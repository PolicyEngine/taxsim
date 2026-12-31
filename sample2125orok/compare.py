"""Run from the repository root with build/taxsim and the forms commit.

python3 sample2125orok/compare.py sample2125orok/returns.csv
Print rows over $5 on either pass. Append --all to audit every row.
Income is OK line 7 or OR income after subtractions. Credit is the OK
child credit or OR exemption before limitation. Relief combines OK 538-S/H
or OR Kids and WFHDC. Deltas are adjusted TAXSIM minus worksheet.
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


def frozen_eic(r, agi):
    # 511-G line 1. Reconstruct the absent 511-EIC table from the
    # 2020 rows and midpoint rules in doc/federal-eitc.md.
    n = min(3, r.depx)
    investment = r.intrec + r.dividends + max(0, r.ltcg + r.stcg)
    if r.mstat == 6 or investment > 3650:
        return 0
    if not n and not (25 <= r.page < 65 or 25 <= r.sage < 65):
        return 0
    earned = r.pwages + r.swages + r.psemp
    if r.psemp * .9235 >= 400:
        earned -= dollar(r.psemp * .9235 * .0765)
    if earned <= 0:
        return 0
    start = (19330 if n else 8790) + 5890 * (r.mstat == 2)
    rate = (.0765, .34, .4, .45)[n]
    maximum = (7030, 10540, 14800, 14800)[n] * rate
    top = max(earned, agi) // 50 * 50 + 25
    reduction = max(0, top - start) * (.0765, .1598, .2106, .2106)[n]
    return dollar(max(0, min((earned // 50 * 50 + 25) * rate, maximum - reduction)))


def care_credit(r, kids, people, agi):
    # OR-WFHDC lines 16-24. Percentage table missing from archive.
    # Conditional reconstruction using src/38or.for:970-980,1078-81,
    # 1256-90 and src/povertf.for. Cannot validate those rates here.
    if not r.childcare or r.mstat == 6 or not kids or agi <= 0:
        return 0
    base, step = [(12880, 4540), (13590, 4720), (14580, 5140),
                  (15060, 5380), (15650, 5500)][r.year - 2021]
    poverty = base + (people - 1) * step
    upper = [10,20,30,40,50,60,70,80,90,110,120,130,
             140,150,160,200,210,220,230,240,250,260,280,300]
    rates = [8,18,28,38,48,53,58,63,68,73,69,64,59,53,48,45,43,38,33,28,18,8,6,4]
    index = sum(agi * 100 > poverty * limit for limit in upper)
    if index == len(upper):
        return 0
    rate = rates[index]
    if index < 22:
        rate += 2 if min(kids) < 4 else -3 if min(kids) >= 7 else 0
    elif index == 22 and min(kids) >= 7:
        rate = 4
    earned = r.pwages + r.psemp - dollar(max(0, r.psemp) * .9235 * .0765)
    if r.mstat == 2:
        earned = min(earned, r.swages)
    limit = 12000 * min(2, sum(k < 13 for k in kids))
    expenses = min(r.childcare, limit, max(0, earned))
    return dollar(expenses * rate / 100)


@cache
def table(state, year):
    # OR-40 tax tables and 511 tax tables. Retain both printed columns.
    path = (f"OK/{year}/511-Pkt.txt" if state == 37 else
            f"OR/{year}/form-or-40-inst_101-040-1_{year}.txt")
    data = subprocess.check_output(["git", "show", f"{FORMS}:{path}"], text=True)
    result = {}
    for line in data.replace(",", "").replace("–", " ").splitlines():
        numbers = [int(x) for x in re.findall(r"\b\d+\b", line)]
        for a, b, s, j in zip(numbers, numbers[1:], numbers[2:], numbers[3:]):
            step = 50 if state == 37 or a == 50 else 100
            if a % step == 0 and b == a + step and j <= s <= b * 0.1 + 1:
                result[a] = (s, j)
    return result


def tax(state, y, x, wide, first):
    if state == 37:
        if x < 100000:
            return table(state, y)[x // 50 * 50][wide]
        # 511 last tax table page, computation for $100,000 or more.
        base = (4812, 4645) if y == 2021 else (4562, 4395 if y < 2024 else 4373)
        return dollar(base[wide] + (x - 100000) * (0.05 if y == 2021 else 0.0475))
    # 2025 instructions absent. Conditional rates from src/38or.for:1099.
    if y == 2025 and not first:
        scale = 1 + wide
        point = x if x >= 50000 else (x // 100 * 100 + 50 if x >= 100 else x)
        bottom = total = 0
        for limit, rate in [(4400, .0475), (11100, .0675), (125000, .0875), (x, .099)]:
            top = min(limit * scale, point)
            part = (top - bottom) * rate
            total += dollar(part) if x < 50000 else part
            bottom = top
        return dollar(total)
    y = min(2024, y)
    if x < 50:
        return 2 if x >= 20 else 0
    if x < 50000:
        return table(state, y)[max(50, x // 100 * 100)][wide]
    # OR-40 instructions, rate charts S and J after tables.
    low, high = [
        ((4118, 3861), (10681, 21361)),
        ((4111, 3847), (10674, 21347)),
        ((4090, 3805), (10652, 21305)),
        ((4073, 3774), (10636, 21274)),
    ][y - 2021]
    cut = 250000 if wide else 125000
    if x > cut:
        return dollar(high[wide] + (x - cut) * 0.099)
    return dollar(low[wide] + (x - 50000) * 0.0875)


def calculate(r, f, first):
    y = r.year
    i = y - 2021
    joint = r.mstat == 2
    separate = r.mstat == 6
    head = r.mstat == 1 and r.depx > 0
    wide = joint or head
    people = 1 + joint + r.depx
    old = (r.page >= 65) + (r.sage >= 65)
    kids = [r.age1, r.age2, r.age3, r.age4][:r.depx]
    a = f.agi
    if r.state == 37:
        # 511-A Social Security and line 6, one qualified pension recipient.
        # Match the equal-share assumption of penalloc when both spouses
        # are on the same side of 55. Ownership is not observed.
        split = joint and (r.page >= 55) == (r.sage >= 55) and not first
        income = a - f.ss - min(10000 * (1 + split), r.pensions)
        # 511 lines 10-11, schedule D lines 1-11 and age boxes.
        deduction = 12700 if joint else 9350 if head else 6350
        if f.item:
            cap = (40000 if y == 2025 else 10000) // (1 + separate)
            # 511-D line 2 removes only the part of 5a included in 5e.
            # Allocate limited SALT to property tax first.
            other = min(cap, r.proptax) + r.mortgage + r.charcash
            net = f.item - max(0, f.item - other)
            if first:
                net = r.proptax + r.mortgage + r.charcash
            deduction = min(17000 + r.charcash, net)
        limit = 25000 if joint else 19000 if head else 12500 if separate else 15000
        exempt = 1000 * (people + old * (a <= limit))
        taxable = max(0, income - deduction - exempt)
        before = tax(37, y, taxable, wide, first)
        # 511-F lines 1-7, 511-G lines 1-4. Current federal EIC is a
        # first-pass proxy for missing 511-EIC (2020 rules from 2022).
        ratio = max(0, min(1, income / a)) if a > 0 else 1
        ctc = f.ctc + (f.actc if not first and y > 2021 else 0)
        child = dollar(max(f.care * .2, ctc * .05)) if a <= 100000 else 0
        credit = dollar(child * ratio)
        base = f.eic if first or y == 2021 else frozen_eic(r, a)
        eic = dollar(dollar(base * .05) * ratio)
        # 538-S lines 1-15 and steps 2-3. Assume no other household
        # income or prior-year EIC receipts, no TANF, all eligible.
        gross = sum(max(0, x) for x in (
            r.pwages, r.swages, r.psemp, r.gssi, r.pensions, r.intrec,
            r.dividends, r.ltcg, r.stcg, r.ui))
        if not first:
            gross += f.eic + eic  # current credits as proxy for receipts
        relief = 40 * people if gross <= (50000 if old or kids else 20000) else 0
        if not first and old and gross <= 12000:
            # 511 line 24, 538-H line 16 (1% per src/37ok.for:1024).
            relief += dollar(min(200, max(0, r.proptax - .01 * gross)))
        net = max(0, before - credit) - eic
        if y == 2021:  # 511 line 16, nonrefundable
            net = max(0, net)
        return net - relief, income, deduction, taxable, before, credit, eic, relief

    # OR-40 line 10 federal tax liability worksheet, Tables 5 / 4.
    caps = [
        (7050, 5650, 4200, 2800, 1400, 0),
        (7250, 5800, 4350, 2900, 1450, 0),
        (7800, 6250, 4700, 3100, 1550, 0),
        (8250, 6600, 4950, 3300, 1650, 0),
        (8500, 6800, 5100, 3400, 1700, 0),  # provisional, src/38or.for:1070
    ][min(i, 3) if first else i]
    band = max(0, min(5, a // (10000 if wide else 5000) - 24))
    federal = f.liability
    if y == 2021:
        # Worksheet lines 8-14, EIP3 estimated on current circumstances.
        start = 150000 if joint else 112500 if head else 75000
        span = 10000 if joint else 7500 if head else 5000
        estimate = dollar(1400 * people * min(1, max(0, 1 - (a-start)/span)))
        federal -= estimate if first else f.cares
    income = a - f.ss - min(max(0, federal), caps[band] // (1 + separate))
    # OR-40 deductions block and age worksheet. OR-A taxes, interest, gifts.
    basic = [(2350, 4700, 3780), (2420, 4840, 3895), (2605, 5210, 4195),
             (2745, 5495, 4420), (2835, 5670, 4560)][i][joint + 2 * head]
    salt = (40000 if y == 2025 else 10000) // (1 + separate)
    deduction = max(basic + old * (1000 if joint or separate else 1200),
                    min(r.proptax, salt) + r.mortgage + r.charcash)
    taxable = max(0, income - deduction)
    before = tax(38, y, taxable, wide, first)
    # OR-40 exemption worksheet, EIC percentage table, Kids Credit lines 1-9.
    credit = people * [213, 219, 236, 249, 256][i] if a <= 100000 * (1 + wide) else 0
    eic = dollar(f.eic * (.12 if kids and min(kids) < 3 else .09))
    relief = 0
    if y >= 2023 and not separate:
        threshold = 25000 if y == 2023 else 25750
        fraction = min(1, max(0, (threshold + 5000 - income) / 5000))
        maximum = 1000
        if not first:
            if y == 2025:  # provisional, src/38or.for:1073,1085
                threshold, maximum = 26550, 1050
            losses = max(0, -r.psemp) + min(3000, max(0, -r.ltcg-r.stcg))
            excess = income + max(0, losses - 20000) - threshold
            fraction = 1 - dollar(min(5000, max(0, excess)) / 50) / 100
        relief = dollar(maximum * sum(age < 6 for age in kids) * fraction)
    if not first:
        relief += care_credit(r, kids, people, a)
        # OR-17 (2024), pp. 106-107, code 811, lines 1-12.
        pension = r.pensions
        if joint and (r.page >= 55) == (r.sage >= 55):
            pension *= ((r.page >= 62) + (r.sage >= 62)) / 2
        elif max(r.page, r.sage) < 62:
            pension = 0
        household = a - f.ss + max(0, -r.psemp - 1000)
        household += max(0, min(1500 if separate else 3000, -r.ltcg-r.stcg) - 1000)
        excess = max(0, household - 15000 * (1 + joint))
        available = max(0, 7500 * (1 + joint) - r.gssi - excess)
        credit += dollar(.09 * min(pension, available))
    return max(0, before - credit) - eic - relief, income, deduction, taxable, before, credit, eic, relief


def main():
    data = Path(sys.argv[1]).read_text()
    output = subprocess.check_output(["build/taxsim"], input=data, text=True)
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow([
        "id", "year", "state", "taxsim", "initial", "initial_delta", "form",
        "delta", "income", "deduction", "taxable", "before", "credit", "eic",
        "relief", "explanation",
    ])
    for row, result in zip(csv.DictReader(data.splitlines()), csv.DictReader(output.splitlines()), strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in row.items()})
        t = {k.strip(): dollar(float(v)) for k, v in result.items()}
        assert t["taxsimid"] == r.taxsimid
        # In 2021 v22 already includes the refundable child credit.
        f = SimpleNamespace(agi=t["v10"], ss=t["v12"], item=t["v17"],
                            care=t["v24"], ctc=t["v22"], eic=t["v25"],
                            actc=t["actc"], cares=t["cares"],
                            liability=t["v28"] - t["v22"] - t["v24"])
        initial = calculate(r, f, True)
        corrected = calculate(r, f, False)
        amount, *details = corrected
        actual = round(float(result["siitax"]) + float(result["srebate"]), 2)
        old = round(actual - initial[0], 2)
        delta = round(actual - amount, 2)
        reasons = []
        if r.state == 37:
            labels = {1: "pension split", 2: "511-D SALT cap", 5: "additional CTC",
                      6: "2020 EIC rules", 7: "538-H" if r.page >= 65 else "538-S receipts"}
            reasons.extend(label for k, label in labels.items() if initial[k] != corrected[k])
            if r.year >= 2022 and 0 < corrected[1] < f.agi and frozen_eic(r, f.agi):
                reasons.append("511-G share #1617")
        else:
            if r.year == 2025:
                reasons.append("2025 instructions unavailable")
            if initial[1] != corrected[1]:
                reasons.append("federal subtraction")
            if initial[5] != corrected[5]:
                reasons.append("retirement credit")
            care = care_credit(r, [r.age1, r.age2, r.age3, r.age4][:r.depx],
                               1 + (r.mstat == 2) + r.depx, f.agi)
            if care:
                reasons.append("WFHDC rate assumed")
            if initial[7] != corrected[7] - care:
                reasons.append("Kids amount" if r.year == 2025 else "Kids worksheet rounding")
        if max(abs(old), abs(delta)) > 5 or "--all" in sys.argv:
            writer.writerow([r.taxsimid, r.year, r.state, actual, initial[0], old,
                             amount, delta, *details, " + ".join(reasons)])


if __name__ == "__main__":
    main()
