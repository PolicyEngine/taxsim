"""Full-year residents with qualified pensions and no exempt interest."""

import subprocess
from functools import lru_cache
from math import ceil, floor

FORMS = "830015173fed10653ceb155c520e713f625122fd"


def dollar(x):
    return floor(x + 0.50000001)


def steps(x, start, width, limit):
    return min(limit, max(0, ceil((x - start) / width)))


def ct(r, agi, ss, eic):
    y = r.year
    joint = r.mstat == 2
    separate = r.mstat == 6
    head = r.mstat == 1 and r.depx > 0
    i = 1 if joint else 2 if separate else 3 if head else 0
    scale = [1, 2, 1, 1.6][i]
    # CT-1040 Schedule 1 line 41, Social Security worksheet A-F.
    excess = agi - ss + r.gssi / 2 - (32000 if joint else 25000)
    retained = min(ss, dollar(max(0, min(r.gssi, excess)) / 4))
    if agi < (100000 if joint or head else 75000):
        retained = 0
    # Schedule 1 line 48b and 2024-25 Pension and Annuity Phase-Out Table.
    gap = agi - (100000 if joint else 75000)
    fraction = 0.42 if y == 2021 else 1
    if gap >= 0:
        band = gap // (5000 if joint else 2500)
        rates = [.85, .70, .55, .40, .25, .10, .05, .05, .025, .025, 0]
        fraction = rates[min(10, band)] if y >= 2024 else 0
    a = agi - ss + retained - dollar(r.pensions * fraction)
    # Tax Calculation Schedule lines 2-4, Tables A and B.
    exemption = [15000, 24000, 12000, 19000][i]
    exemption -= 1000 * steps(a, exemption * 2, 1000, exemption // 1000)
    base = max(0, a - exemption)
    new = y >= 2024
    rates = [.02, .045] if new else [.03, .05]
    tax = 0
    lower = 0
    for top, rate in zip([10, 50, 100, 200, 250, 500], rates + [.055, .06, .065, .069]):
        upper = top * 1000 * scale
        tax += max(0, min(base, upper) - lower) * rate
        lower = upper
    tax += max(0, base - lower) * .0699  # Table B, final row per status
    # Lines 5-7, Tables C and D.
    add = steps(a, [56500, 100500, 50250, 78500][i], [5000, 5000, 2500, 4000][i], 10)
    tax = dollar(tax) + add * (25 if new else 20) * scale
    if new:
        tax += steps(a, 105000 * scale, 5000 * scale, 10) * 25 * scale
    tax += steps(a, 200000 * scale, 5000 * scale, 30) * [90, 180, 90, 140][i]
    # Table D p. 4, last nine steps above $500k/$1m/$800k.
    tax += steps(a, 500000 * scale, 5000 * scale, 9) * 50 * scale
    # Lines 8-10, Table E.
    credit = 75
    for start, drop, count in [
        ([18800, 30000, 15000, 24000], 5, 8),
        ([25000, 40000, 20000, 34000], 5, 4),
        ([31300, 50000, 25000, 44000], 1, 5),
        ([60000, 96000, 48000, 74000], 1, 10),
    ]:
        credit -= drop * steps(a, start[i], 500, count)
    tax -= dollar(tax * credit / 100)
    # Schedule 3 lines 65-68, Property Tax Credit Table.
    prop = min(r.proptax, 200 if y == 2021 else 300)
    if y == 2021 and not r.depx and max(r.page, r.sage) < 65:
        prop = 0
    loss = steps(a, [49500, 70500, 35250, 54500][i], 5000 if separate else 10000, 7)
    prop -= dollar(prop * min(1, loss * .15))
    # Line 20a, Schedule CT-EITC including 2025 lines 5 and 15a.
    refund = dollar(eic * (.305 if y <= 2022 else .40))
    if y == 2025 and eic and r.depx and r.age1 < 19:
        refund += 250
    return max(0, dollar(tax) - prop) - refund


@lru_cache(None)
def childless_table(year):
    """1040 instructions, line 27 EIC Table, zero-child columns."""
    data = subprocess.check_output(
        ["git", "show", f"{FORMS}:US/{year}/i1040gi.txt"], text=True
    )
    table = {}
    for line in data.splitlines():
        fields = line.replace(",", "").split()
        if len(fields) != 20 or not fields[0].isdigit():
            continue
        for offset in (0, 10):
            row = fields[offset:offset + 10]
            if row[1].isdigit() and row[0].isdigit() and int(row[1]) == int(row[0]) + 50:
                for joint, col in enumerate((2, 6)):
                    if row[col].isdigit():
                        table[int(row[0]), joint] = int(row[col])
    return table


def expanded(r, agi):
    # IL-1040 2023 What's New, expanded EITC. Federal line 27 steps 1-5
    # and worksheet B. In this draw positive SE here is below the SS cap.
    if r.mstat == 6 or (r.depx and r.age1 < 19) or any(
        25 <= age < 65 for age in (r.page, r.sage)
    ):
        return 0
    i = r.year - 2023
    joint = r.mstat == 2
    limit = ([24210, 25511, 26214] if joint else [17640, 18591, 19104])[i]
    if agi >= limit or r.intrec + r.dividends + max(0, r.ltcg + r.stcg) > [11000, 11600, 11950][i]:
        return 0
    # Schedule SE lines 4a, 10-13.
    net = dollar(r.psemp * .9235)
    half = dollar((dollar(net * .124) + dollar(net * .029)) / 2) if net >= 400 else 0
    earned = r.pwages + r.swages + r.psemp - half
    if not 0 < earned < limit:
        return 0
    table = childless_table(r.year)
    credit = table[earned // 50 * 50, joint]
    if agi >= ([16370, 17250, 17730] if joint else [9800, 10330, 10620])[i]:
        credit = min(credit, table[agi // 50 * 50, joint])
    return credit


def il(r, agi, ss, eic):
    y = r.year
    joint = r.mstat == 2
    # IL-1040 lines 1, 5, 9, 10a-d (Income Exceptions), 11-12.
    eligible = agi <= (500000 if joint else 250000)
    unit = [2375, 2425, 2425, 2775, 2850][y - 2021]
    allowance = unit * (1 + joint + r.depx) + 1000 * ((r.page >= 65) + (r.sage >= 65))
    base = agi - ss - r.pensions - (allowance if eligible else 0)
    tax = dollar(max(0, base) * .0495)
    # Line 16 Schedule ICR and Schedule IL-E/EIC (2021 line 6).
    # ICR and later EITC schedules absent: assume 5%, 18% then 20%.
    prop = dollar(r.proptax * .05) if eligible else 0
    if y >= 2023 and not eic:
        eic = expanded(r, agi)
    refund = dollar(eic * (.18 if y < 2023 else .20))
    # IL-1040 instructions Child Tax Credit, Schedule IL-E/EITC step 5.
    if r.depx and r.age1 < 12:
        refund += dollar(refund * {2024: .20, 2025: .40}.get(y, 0))
    return max(0, tax - prop) - refund
