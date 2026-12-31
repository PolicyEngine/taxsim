"""Run from repository root with the forms commit fetched. Output all rows."""

import csv
import re
import subprocess
import sys
from bisect import bisect_left
from functools import cache
from math import ceil, floor
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def dollars(x):
    return floor(x + 0.50000001)


def schedule(x, limits, rates):
    return dollars(sum(max(0, min(x, b) - a) * r for a, b, r in
                       zip([0] + limits, limits + [1000000], rates)) / 100)


@cache
def form(path):
    return subprocess.check_output(["git", "show", FORMS + ":" + path], text=True).replace(",", "")


@cache
def eic_table(year):
    # FTB 3514 instructions, Earned Income Tax Credit Table.
    suffix = "instructions" if year == 2021 else "booklet"
    table = {}
    for line in form(f"CA/{year}/{year}-3514-{suffix}.txt").splitlines():
        numbers = list(map(int, re.findall(r"\d+", line)))
        for i in range(len(numbers) - 5):
            lo, hi = numbers[i:i+2]
            if hi == lo + 49 and hi % 50 == 0:
                table[hi] = numbers[i+2:i+6]
    return table


def california(p, federal, agi, earned, items, ages, status, i):
    # 540 lines 7-10, 18 and 32. Schedule CA Part I lines 6b and 7.
    joint = status == 1
    income = agi - p.pui
    personal = [129, 140, 144, 149, 153][i]
    dependent = [400, 433, 446, 461, 475][i]
    standard = [4803, 5202, 5363, 5540, 5706][i] * (1 if not status else 2)
    # Line 32 worksheet, amounts also quoted in doc/ca-schedule-p.md.
    threshold = [(212288, 424581, 318437), (229908, 459821, 344867),
                 (237035, 474075, 355558), (244857, 489719, 367291),
                 (252203, 504411, 378310)][i][status]
    excess = max(0, federal.agi - threshold)
    reduction = 6 * ceil(excess / (1250 if p.mstat == 6 else 2500))
    exemptions = (1 + joint + (p.page >= 65) + (p.sage >= 65)) * max(0, personal - reduction)
    exemptions += len(ages) * max(0, dependent - reduction)
    # Schedule CA, Part II itemized deductions worksheet lines 4, 8-10.
    items -= min(dollars(items * 0.8), dollars(excess * 0.06))
    taxable = max(0, income - max(standard, items))
    # 540 line 31 schedules X, Y and Z. Estimate missing 2022/25
    # schedules by indexing adjacent schedules with the standard deduction.
    single = [[9325, 22107, 34892, 48435, 61214], None,
              [10412, 24684, 38959, 54081, 68350],
              [10756, 25499, 40245, 55866, 70606]]
    head = [[18663, 44217, 56999, 70542, 83324], None,
            [20839, 49371, 63644, 78765, 93037],
            [21527, 51000, 65744, 81364, 96107]]
    base = {1: 2, 4: 3}.get(i, i)
    index = {1: 5202/5363, 4: 5706/5540}.get(i, 1)
    limits = [dollars(v * index) * (1 + joint) for v in (head if status == 2 else single)[base]]
    x = (taxable + 49) // 100 * 100 if taxable <= 100000 else taxable
    gross = schedule(x, limits, [1, 2, 4, 6, 8, 9.3])
    # 540 lines 40 and 46. FTB 3506 percentages provisional.
    # 3506 lines 3-9 retain pre-expansion limits in 2021 (05ca.for:1856).
    expenses = min(p.childcare, 3000 * min(2, sum(a < 13 for a in ages)),
                   earned-p.swages, p.swages if joint else earned)
    rate = max(20, 35-ceil(max(0, federal.agi-15000)/2000))
    care = dollars(dollars(max(0, expenses)*rate/100) *
                   [0.5, 0.43, 0.34, 0][bisect_left([40000, 70000, 100000], federal.agi)])
    renter = 0
    # Missing 2022 and 2025 renter limits from 05ca.for:1586, unverified.
    if p.rentpaid and income <= [45448, 49220, 50746, 52421, 53994][i] * (1 + bool(status)):
        renter = 60 * (1 + bool(status))
    # 3514 lines 19-28. Estimate investment test from Step 2 in 2021/24.
    eic = young = 0
    cap = [30000, 30000, 30950, 31950, 32900][i]
    investment = p.intrec + p.dividends + p.ltcg + p.stcg
    investment_limit = dollars(4674 * [4053/4674, 5202/5540, 5363/5540, 1, 5706/5540][i])
    if p.mstat != 6 and max(earned, federal.agi) <= cap and investment <= investment_limit:
        if earned > 0:
            eic = ca_credit(i, earned, federal.agi, min(3, len(ages)))
        if ages and min(ages) < 6 and (earned > 0 or i):
            start = [25000, 25000, 25775, 26626, 27425][i]
            reduction = max(0, earned-start) * [2000, 2166, 2167, 2167, 2171][i] // 100
            young = max(1, dollars([1000, 1083, 1117, 1154, 1189][i] - reduction/100))
    return income, taxable, gross, exemptions, renter, care, eic, young, max(0, gross-exemptions-care-renter)-eic-young


def ca_credit(i, earned, agi, k):
    # FTB 3514 worksheet lines 2-6. For missing years use a proxy:
    # 2024 printed cells indexed to annual ceiling, except 2022 where
    # ceiling stayed flat. 2022 parameters from caeictab (05ca.for:824-845).
    def lookup(amount):
        if i == 1:
            mid = 50 * ceil(amount/50) - 24.5
            base = [4969, 10755, 16208, 16397][k]
            peak = [4248, 6379, 8954, 8954][k]
            value = [765, 3400, 4000, 4500][k] * min(mid, 2*peak-mid)
            if mid >= base:
                value = [545, 633, 420, 415][k]*base - [108, 354, 494, 501][k]*(mid-base)
            return max(1, dollars(0.000085*value))
        scale = [1, 1, 30950/31950, 1, 32900/31950][i]
        table = eic_table(2021 if i == 0 else 2024)
        return dollars(table[50 * ceil(amount / scale / 50)][k] * scale)

    # Line 5 omits the second lookup below the peak. Missing years
    # use the thresholds quoted in 05ca.for:825-827.
    peaks = [(3922, 5890, 8268), (4248, 6379, 8954), (4380, 6577, 9232),
             (4525, 6794, 9537), (4661, 6998, 9823)]
    if agi < peaks[i][min(k, 2)]:
        return lookup(earned)
    return min(lookup(earned), lookup(agi))


def ny_rate(x, income, status, i):
    # IT-201-I line 39 NYS schedules and tax computation worksheets.
    limits = [[8500, 11700, 13900, 80650, 215400],
              [17150, 23600, 27900, 161550, 323200],
              [12800, 17650, 20900, 107650, 269300]][status]
    low = [5.97, 5.85, 5.5][min(i, 2)]
    high = [6.33, 6.25, 6][min(i, 2)]
    rates = [4, 4.5, 5.25, low, high, 6.85]
    if i == 0:
        limits.insert(3, [21400, 43000, 32200][status])
        rates.insert(3, 5.9)
    if income <= 107650:
        # IT-201-I state table. Reconstruct missing tables using the
        # schedule's printed base and midpoint (doc/ny-table.md).
        if x < 50:
            return (x >= 13) + (x >= 25)
        x = x // 50 * 50 + 25 if x < 65000 else x
        band = bisect_left(limits, x)
        lo = ([0] + limits)[band]
        base = schedule(lo, limits, rates)
        if i and lo == 23600:
            base = 976.25
        return dollars(base + (x-lo)*rates[band]/100)
    normal = schedule(x, limits, rates)
    target = low if status == 1 else high
    base = 0
    start = 107650
    if status == 1 and x > limits[-2]:
        start = limits[-2]
        base = dollars(start * low / 100) - schedule(start, limits, rates)
        target = high
    if x > limits[-1]:
        start = limits[-1]
        base = dollars(start * high / 100) - schedule(start, limits, rates)
        target = 6.85
    fraction = min(1, round((income - start)/50000, 4))
    return normal + base + dollars((dollars(x * target/100) - normal - base) * fraction)


def care_rate(year, income):
    # IT-216-I, line 13 state credit limitation table.
    suffix = f"_{year}" if year < 2024 else ""
    data = form(f"NY/{year}/it216i{suffix}.txt")
    for a, b, rate in re.findall(r"(\d*)\s*[-–]\s*(\d+|No Limit)\*?\s+([01]\.\d{3})", data):
        if (not a or int(a) < income) and (b == "No Limit" or income <= int(b)):
            return float(rate)
    raise ValueError((year, income))


def property_credit(p, federal, i):
    # IT-214 lines 3, 16-33 (2025 lines 8-20), Tables 1, A and B.
    # Assume eligible property value, no STAR, twelve months of residence.
    y = max(0, federal.agi + (p.gssi-federal.taxable_ss if i < 4 else 0))
    if y > 18000 or p.rentpaid > 12*450:
        return 0
    band = bisect_left([3000, 5000, 7000, 9000, 11000, 14000], y)
    threshold = dollars(y * (35+5*band)/1000)
    over = p.proptax + dollars(p.rentpaid/4) - threshold
    senior = max(p.page, p.sage) >= 65
    if over <= 0:
        return 0
    if i == 4:
        if senior:
            return [375, 330, 300, 260, 230, 200, 150][band]
        return [75, 70, 60, 50][bisect_left([5000, 9000, 14000], y)]
    steps = max(0, ceil(y/1000)-1)
    return min(dollars(over/2), 375-17*steps if senior else 75-2*steps)


def new_york(p, federal, agi, earned, items, ages, status, i):
    # IT-201 lines 27-38. Allocate private pensions to eligible spouses
    # up to each exclusion, as the input gives only a combined amount.
    income = agi - min(20000*((p.page >= 60)+(p.sage >= 60)), p.pensions)
    prop = property_credit(p, federal, i)
    # IT-196 line 6 and line 46 worksheet 3 (2024 instructions).
    if i:
        items -= min(prop, p.proptax)
    # IT-196-I line 40 worksheet and worksheet 2. Separate filers
    # only reach this limit in this sample. 2022/25 thresholds are
    # provisional (nyitem, 33ny.for:204-209). Approximate state tax
    # paid using a first pass, since withholding is unknown.
    if p.mstat == 6:
        excess = federal.agi - [169400, 174500, 187900, 198100, 204400][i]
        if excess > 0:
            paid = ny_rate(max(0, income-items), income, status, i)
            subject = items + paid
            if subject:
                loss = dollars(min(0.8*subject, 0.03*excess))
                items -= loss - dollars(paid * round(loss/subject, 4))
    excess = max(0, income - [100000, 200000, 150000][status])
    items -= dollars(dollars(items/4) * min(1, round(excess/50000, 4)))
    taxable = max(0, income - max(items, [8000, 16050, 11200][status]) - 1000 * len(ages))
    gross = ny_rate(taxable, income, status, i)
    # IT-201-I line 40 tables 1-3 and IT-215 lines 11-16.
    f = federal.agi
    k = bisect_left([5000, 6000, 7000, 20000, 22000, 25000, 28000, 32000], f)
    hh = [75, 60, 50, 45, 40, 40, 20, 0, 0][k]
    if status or p.mstat == 6:
        hh = [90, 75, 65, 60, 60, 50, 40, 20, 0][k]
        hh += [15, 15, 15, 15, 10, 10, 5, 5, 0][k] * (len(ages) + (status == 1))
        if p.mstat == 6:
            hh = ceil(hh / 2)
    hh = min(hh, gross)
    eic = max(0, dollars(federal.eitc * 0.30) - hh)
    if not i:
        # IT-215 lines 1-2, 10. Age test per doc/state-childless-eitc-195.md.
        if p.intrec + p.dividends + p.ltcg + p.stcg > 3650:
            eic = 0
        elif not ages:
            eic = 0
            if any(25 <= age < 65 for age in (p.page, p.sage)) and federal.eitc:
                # IT-215-I childless table, $50 bands.
                wage = earned//50*50 + 25
                top = 21900 if status == 1 else 15950
                credit = min(543, dollars(0.0765*min(wage, top-max(wage, f//50*50+25))))
                eic = max(0, dollars(credit*0.30)-hh)
    # IT-213 lines 5-16 through 2022, then lines 5-10, 2025 lines 1-9.
    limit = 55000 if p.mstat == 6 else (110000 if status == 1 else 75000)
    n = sum(a < (18 if i == 0 else 17) for a in ages)
    eligible = sum((4 if i < 2 else 0) <= a < 17 for a in ages)
    if i == 4:
        child = 330*n + 670*sum(a < 4 for a in ages)
        child = max(0, child - dollars(max(0, f//1000*1000-limit)*0.0165))
    else:
        # IT-213-I worksheets A/B, pre-2018 federal credit.
        potential = max(0, 1000*n - 50*ceil(max(0, f-limit)/1000))
        # Refundable 2021 care credit is outside Schedule 3 line 2.
        available = max(0, dollars(federal.taxbc) - (federal.cdcc if i else 0))
        available += dollars(max(0, earned-3000)*0.15)
        child = max(eligible*100 if f <= limit else 0,
                    dollars(0.33 * min(available, potential) * eligible/max(1, n)))
    # IT-216 lines 5-14.
    care = 0
    if p.childcare:
        expenses = min(p.childcare, [0, 3000, 6000, 7500, 8500][sum(a < 13 for a in ages)],
                       earned-p.swages, p.swages if status == 1 else earned)
        rate = max(20, 35-ceil(max(0, f-15000)/2000))
        care = dollars(dollars(max(0, expenses)*rate/100)*care_rate(p.year, income))
    return income, taxable, gross, hh, prop, care, eic, child, gross-hh-prop-care-eic-child


def calculate(p, federal):
    ages = [getattr(p, f"age{k+1}") for k in range(p.depx)]
    status = 1 if p.mstat == 2 else 2 if p.mstat == 1 and ages else 0
    # IT-201 line 27 or Schedule CA line 6b. Schedule SE lines 4a, 13
    # approximate the above-the-line deduction for earned income tests.
    agi = federal.agi - federal.taxable_ss
    earned = p.pwages + p.swages + p.pbusinc - dollars(max(0, p.pbusinc)*0.9235*0.0765)
    # Schedule CA part II and IT-196 lines 6, 10, 19. Rebuild from
    # components because v17 combines SALT and omits standard filers.
    items = p.proptax + p.mortgage + p.charcash
    method = california if p.state == 5 else new_york
    return method(p, federal, agi, earned, items, ages, status, p.year-2021)


def rows(data):
    for row in csv.DictReader(data):
        yield SimpleNamespace(**{k.strip(): int(float(v)) if float(v).is_integer() else float(v)
                                 for k, v in row.items() if k and v.strip()})


def main(path):
    with open(path) as stream:
        inputs = stream.read()
    result = subprocess.run(["build/taxsim"], input=inputs, text=True, stdout=subprocess.PIPE, check=True)
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow("id year state income taxable gross exemption_or_household housing care eic child form siitax srebate adjusted delta".split())
    for p, federal in zip(rows(inputs.splitlines()), rows(result.stdout.splitlines()), strict=True):
        assert p.taxsimid == federal.taxsimid
        # IDTL 2 gives AGI, taxable benefits, tax before credits, care and EIC.
        federal.agi, federal.taxable_ss = dollars(federal.v10), dollars(federal.v12)
        federal.taxbc, federal.cdcc, federal.eitc = federal.v28, federal.v24, federal.v25
        parts = calculate(p, federal)
        adjusted = round(federal.siitax + federal.srebate, 2)
        writer.writerow([p.taxsimid, p.year, p.state, *parts, federal.siitax, federal.srebate,
                         adjusted, round(adjusted - parts[-1], 2)])


if __name__ == "__main__":
    main(sys.argv[1])
