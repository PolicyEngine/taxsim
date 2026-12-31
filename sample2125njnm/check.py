"""Run from repository root. Use draw for CSV, or supply a CSV path to compare."""
import csv
import io
import re
import subprocess
import sys
from bisect import bisect_left
from functools import cache
from math import ceil, floor
from random import Random
from types import SimpleNamespace

FORMS = "b7bc33d34f71515604d7526d4bf89cab8ceff85c"
HEADER = [
    "taxsimid", "year", "state", "mstat", "page", "sage", "depx",
    "age1", "age2", "age3", "age4", "pwages", "swages", "psemp",
    "intrec", "dividends", "ltcg", "stcg", "pensions", "gssi", "ui",
    "rentpaid", "proptax", "mortgage", "charcash", "childcare",
    "opt1", "opt1v", "idtl",
]


def draw():
    rng = Random(20270104)
    pick = rng.randint

    def occasional(prob, low, high):
        return pick(low, high) if rng.random() < prob else 0

    for block in range(10):
        statuses = [1] * 42 + [2] * 34 + [6] * 4
        rng.shuffle(statuses)
        seniors = rng.sample(range(80), 20)
        dual = set(rng.sample([i for i, s in enumerate(statuses) if s == 2], 17))
        for i, status in enumerate(statuses):
            age = pick(65, 85) if i in seniors else pick(19, 64)
            spouse = min(85, max(19, age + pick(-6, 6))) if status == 2 else 0
            n = rng.choice([0, 0, 0, 1, 1, 2, 2, 3, 4]) if 24 <= age <= 54 else 0
            kids = sorted(rng.sample(range(min(age - 17, 18)), n))
            kids = [a or 0.5 for a in kids]  # zero is an unused age slot
            wages = pick(15000, 120000) if rng.random() < .72 else pick(0, 250000)
            if i not in dual and rng.random() < (.76 if age >= 65 else .06):
                wages = 0
            second = pick(wages // 5, wages // 2) if i in dual else 0
            business = occasional(.15, -6500, 32000)
            interest = occasional(.58, 1, 3200)
            dividends = occasional(.28, 20, 5500)
            long = occasional(.19, 10, 27000)
            short = occasional(.09, 10, 4000)
            pension = occasional(.7 if age >= 62 else .18, 2500, 65000) if age >= 55 else 0
            ss = occasional(.94 if age >= 65 else .35, 9500, 34000) if age >= 62 else 0
            ui = occasional(.055, 500, 11500)
            rent = occasional(.60 if age < 40 else .25, 6500, 29000)
            prop = 0 if rent else pick(2700, 17000) if block % 2 == 0 else pick(550, 4800)
            mortgage = occasional(.72 if age < 65 else .3, 850, 19500) if prop else 0
            gifts = occasional(.39, 25, 4500)
            care = 0
            if kids and kids[0] < 13 and wages and (status == 1 or second):
                care = occasional(.45, 1500, 12000)
            yield [block*80+i+1, 2021+block//2, 31+block%2, status, age, spouse,
                   n, *kids, *([0]*(4-n)), wages-second, second, business, interest,
                   dividends, long, short, pension, ss, ui, rent, prop, mortgage,
                   gifts, care, 88, 1, 2]


def dollar(x):
    return floor(x + .50000001)


def expanded_eic(r, f, joint):
    # US Form 1040 instructions, EIC table. Wages only in eligible sample.
    earned = r.pwages+r.swages
    y = r.year-2021
    limit = ([27380,22610,24210,25511,26214] if joint else
             [21430,16480,17640,18591,19104])[y]
    if not earned or max(earned,f.agi) >= limit:
        return 0
    doc = subprocess.check_output(
        ["git","show",f"{FORMS}:US/{r.year}/i1040gi.txt"],text=True)
    table = {}
    for line in doc.replace(",", "").splitlines():
        cells = line.partition("Continued on page")[0].split()
        if len(cells) == 20 and all(v.isdigit() for v in cells):
            for j in (0,10):
                lo,hi = map(int,cells[j:j+2])
                if hi-lo == 50:
                    table[lo] = int(cells[j+6 if joint else j+2])
    return min(table[earned//50*50],table[f.agi//50*50])


@cache
def printed(year, state):
    # NJ-1040 tax table (at least / less than) and PIT-TRT (over / through).
    if state == 31:
        path = f"NJ/{year}/1040i"
        width, size = 50, 4
    else:
        path = "NM/2025/2025trt" if year == 2025 else f"NM/{year}/PITbook{year}"
        width, size = 100, 6
    doc = subprocess.check_output(["git","show",f"{FORMS}:{path}.txt"],text=True)
    values = {}
    for line in doc.replace(",", "").splitlines():
        cells = line.partition("Continued on page")[0].split()
        if len(cells) < size or not all(v.isdigit() for v in cells):
            continue
        for j in range(0,len(cells)-size+1,size):
            lo,hi,*row = map(int,cells[j:j+size])
            if hi-lo == width and lo % width == 0:
                values[lo] = row
    return values


def nm_printed(x, year, broad, separate):
    # PIT-TRT T-6 (2022/23) or T-7 (2025), upper schedule.
    column = 1 if broad else 2 if separate else 0
    cutoff = 100000 if year == 2025 else 96000
    if x <= 100:
        return int(x > 60)
    if x <= cutoff:
        return printed(year,32)[(x-1)//100*100][column]
    top = [210000,315000,157500][column]
    if x > top:
        bases = [9746,14622,7310] if year == 2025 else [10008,15025,7512]
        return dollar(bases[column]+.059*(x-top))
    bases = [4356,4087,4492] if year == 2025 else [4422,4294,4498]
    return dollar(bases[column]+.049*(x-cutoff))


def tax(x, limits, rates, width):
    # NJ-1040 line 43 and PIT-1 line 18 tables below $100,000.
    # Band midpoints. Rates in thousandths of a percent.
    if width and 0 < x < 100000:
        x = x // width * width + width // 2
    return dollar(sum(max(0, min(x, hi)-lo)*rate for lo, hi, rate in
                      zip([0]+limits, limits+[1000000], rates))/100000)


def jersey(r, f, broad, joint, separate, old):
    # NJ-1040 lines 15–27. All gains positive, pension belongs to primary.
    earned = r.pwages+r.swages+max(0, r.psemp)
    total = earned+r.intrec+r.dividends+r.ltcg+r.stcg+r.pensions
    exclusion = 0
    if r.page >= 62 and total <= 150000:  # 28a and Worksheet D, 28b
        cap = 100000 if joint else 50000 if separate else 75000
        if total <= 100000:
            exclusion = cap if earned <= 3000 else min(cap, r.pensions)
        else:
            base = total if earned <= 3000 else r.pensions
            exclusion = dollar(base*cap/(200000 if total <= 125000 else 400000))
    gross = max(0, total-exclusion)
    filing = gross > (20000 if broad else 10000)  # p.3
    # Lines 6–13, 30, 39
    net = max(0, gross-1000*(1+joint+old)-1500*r.depx) if filing else 0

    def liability(x):  # Rate schedules A/B, through $500,000
        if not f.initial and x < 100000:
            return printed(r.year,31)[x//50*50][int(broad)]
        if broad:
            return tax(x, [20000,50000,70000,80000,150000],
                       [1400,1750,2450,3500,5525,6370], 50)
        return tax(x, [20000,35000,40000,75000], [1400,1750,3500,5525,6370], 50)

    # Worksheet H and NJ-1040-HW. Separate filers share the home.
    factor = 2 if separate else 1
    # Inputs give the filer's own payments. In the first pass they
    # represented the entire household's payments on separate returns.
    paid = dollar((r.proptax+.18*r.rentpaid)/(factor if f.initial else 1))
    reduced = max(0, net-min(15000//factor, paid))
    credit = 50//factor if paid and (filing or old) else 0
    if liability(net)-liability(reduced) >= credit:
        net, credit = reduced, 0
    # Lines 58, 64 (Worksheet J), 65 (2022 onward)
    eic = dollar(.4*f.eic)
    if not f.initial and not separate and not r.depx and r.year >= 2022:
        # NJ-1040 line 58, childless age waiver. Federal 1040 EIC step 1.
        y = r.year-2022
        adult = any(25 <= a < 65 for a in (r.page,r.sage))
        limit = ([22610,24210,25511,26214] if joint else [16480,17640,18591,19104])[y]
        investment = r.dividends+r.intrec+r.ltcg+r.stcg
        if (not adult and 0 < earned < limit and f.agi < limit
                and investment <= [10300,11000,11600,11950][y]):
            eic = [224,240,253,260][y]
    care = dollar(f.care*max(0, 5-bisect_left([30000,60000,90000,120000,150000],net))/10)
    child = 0
    if r.year >= 2022 and not separate:
        count = sum(a < 6 for a in [r.age1,r.age2,r.age3,r.age4][:r.depx])
        child = count*(100 if r.year == 2022 else 200)*(5-bisect_left(
            [30000,40000,50000,60000,80000], net))
    return net, liability(net), credit, eic, care, child


@cache
def rebate_table(year):
    # PIT-RC Table 1, all six columns, read from the independent forms tree.
    name = f"{year}pit-rc-ins" if year not in (2022,2023) else f"PITbook{year}"
    doc = subprocess.check_output(["git","show",f"{FORMS}:NM/{year}/{name}.txt"],text=True)
    table = doc.replace("Low-Income", "Low Income").split(f"{year} Low Income Comprehensive Tax Rebate Table")[1]
    rows = []
    for line in table.replace(",", "").splitlines():
        match = re.search(r"\b(\d+)\s+(\d+)((?:\s+\d+){6})\s*$",line)
        if match and int(match[1]) == (rows[-1][0]+1 if rows else 0):
            rows.append(list(map(int, match[0].split()[1:])))
            if rows[-1][0] == 36000:
                return rows
    raise ValueError((year,rows))


def mexico(r, f, broad, joint, separate, old):
    y = r.year-2021
    agi = f.agi
    people = 1+joint+r.depx
    # PIT-1 lines 10,12, Form 1040 line 12 and aged deduction chart
    standard = ([18800,19400,20800,21900,23625][y] if broad and not joint
                else (1+joint)*[12550,12950,13850,14600,15750][y])
    standard += old*([1350,1400,1500,1550,1600] if joint or separate
                     else [1700,1750,1850,1950,2000])[y]
    item = f.item
    salt = max(0,item-r.charcash-r.mortgage)
    income = max(0, f.state)
    if not f.initial:
        # Schedule A 5e is the residual of v17 after mortgage and gifts.
        # For capped returns use pre-payment income tax for the 5a/5d ratio.
        cap = (40000 if y == 4 else 10000)//(1+separate)
        income = max(0, salt-r.proptax) if salt < cap else max(0,f.on_return)
    ratio = dollar(10000*income/max(1,income+r.proptax))/10000
    add = min(max(0,item-standard), dollar(salt*ratio))
    # PIT-1 lines 13–14 worksheets, PIT-ADJ Table 1, lines 12/13
    deps = 4000*max(0,r.depx-1) if broad else 0
    start,rate,base,step = ((30000,.10,30000,3000) if broad else
                           (15000,.20,15000,1500) if separate else
                           (20000,.15,18000,1500))
    low = people*max(0,2500-dollar(rate*max(0,agi-start)))
    senior = old*1000*max(0,8-max(0,ceil((agi-base)/step)))
    # PIT-ADJ net capital gains (15/16), social security (Table 3)
    gain = min(r.ltcg,2500 if y == 4 else max(1000,dollar(.4*r.ltcg)))
    if separate and not f.initial:  # PIT-ADJ 15/16, half the joint deduction
        gain = dollar(gain/2)
    social = f.ss if y and agi <= (150000 if broad else 75000 if separate else 100000) else 0
    net = max(0,agi+add-max(item,standard)-deps-low-senior-gain-social)
    # PIT rates 2005–2025 pp.1–2, sections A–C
    if y == 4:
        limits = ([8000,25000,50000,100000,315000] if broad else
                  [4000,12500,25000,50000,157500] if separate else
                  [5500,16500,33500,66500,210000])
        rates = [1500,3200,4300,4700,4900,5900]
    else:
        limits = ([8000,16000,24000,315000] if broad else
                  [4000,8000,12000,157500] if separate else [5500,11000,16000,210000])
        rates = [1700,3200,4700,4900,5900]
    # PIT-RC lines 1–14. Initially assumed high spouse income. Revised
    # separate returns assume a resident spouse under 65 with no income.
    mgi = (r.pwages+r.swages+max(0,r.psemp)+r.intrec+r.dividends+r.ltcg+
           r.stcg+r.pensions+r.gssi+r.ui)
    rebate = 0
    if mgi <= 36000 and (not separate or not f.initial):
        column = min(6,people+old*2+separate)
        full = next(row[column] for row in rebate_table(r.year) if row[0]>=mgi)
        rebate = dollar(full/(1+separate))
    if not separate and old and mgi <= 16000:  # PIT-RC lines 15–17, Table 2
        threshold = [20,25,30,35,40,45,50,55,60,75,90,105,120,135,150,180]
        rebate += min(250,max(0,r.proptax+dollar(.06*r.rentpaid)-threshold[max(0,mgi-1)//1000]))
    # PIT-RC 19–22, one child in care for 150+ days. Line 25 child income table.
    care = max(0,min(480,dollar(.4*r.childcare))-f.care) if mgi <= 30160 else 0
    if not f.initial and mgi <= 30160:
        # PIT-RC worksheet columns D–G. Equal fees, 150 days per child.
        n = sum(a < 15 for a in [r.age1,r.age2,r.age3,r.age4][:r.depx])
        allowed = min(1200,480*n,dollar(.4*r.childcare))
        # 2021 refundable care is on Schedule 3 line 13g, not line 2.
        care = max(0,allowed-(f.care if y else 0))
    child = 0
    if y >= 2:
        amounts = [[600,400,200,100,75,50,25],[622,414,207,103,77,51,25],
                   [637,424,212,106,79,53,26]][y-2]
        child = r.depx*amounts[bisect_left([25000,50000,75000,100000,200000,350000],agi)]
        if separate and not f.initial:  # PIT-RC line 25, married filing separately
            child = dollar(child/2)
    eic = dollar(f.eic*(.20 if y < 2 else .25))  # PIT-1 line 25
    if not f.initial and not separate and not r.depx and 18 <= r.page < 25 and not eic:
        # PIT-1 line 25a expansion, federal EIC table (no qualifying children).
        eic = dollar(expanded_eic(r, f, joint)*(.20 if y < 2 else .25))
    gross = tax(net,limits,rates,100)
    if not f.initial and r.year in (2022,2023,2025):
        gross = nm_printed(net, r.year, broad, separate)
    elif not f.initial:
        # No standalone 2021/24 PIT-TRT found. Apply the published
        # 2021–24 schedule directly and cross-check the 2023 table.
        gross = tax(net,limits,rates,0)
        assert abs(gross-nm_printed(net,2023,broad,separate)) <= 5
    return net,gross,rebate,eic,care,child


def main():
    writer = csv.writer(sys.stdout, lineterminator="\n")
    if sys.argv[1] == "draw":
        writer.writerow(HEADER)
        writer.writerows(draw())
        return
    with open(sys.argv[1]) as stream:
        data = stream.read()
    header = "id year state taxable gross property_or_rebate eic care child forms taxsim delta prior_payment form_gap"
    if "--audit" not in sys.argv:
        writer.writerow(header.split())
        for _, row, _ in calculate(data, "--initial" in sys.argv):
            writer.writerow(row)
        return
    # Finish the initial calculation before launching the corrected run.
    first = list(calculate(data, True))
    writer.writerow(header.split()+["initial_forms","initial_taxsim","initial_delta",
                    "initial_payment","initial_form_gap","changes","remaining"])
    for old, new in zip(first,calculate(data,False),strict=True):
        _, before, _ = old
        r, after, t = new
        assert before[0] == after[0]
        reasons = []
        if r.age1 == .5:
            reasons.append("infant age")
        if r.state == 31 and r.mstat == 6 and before[3:6] != after[3:6]:
            reasons.append("individual housing payments")
        if before[6] != after[6] and r.age1 != .5:
            reasons.append("EIC age waiver")
        if r.state == 32:
            if r.mstat == 6:
                if before[5] != after[5]:
                    reasons.append("spouse exemptions and income")
                if r.ltcg:
                    reasons.append("half joint gain deduction")
                if after[8]:
                    reasons.append("half joint child credit")
            if before[7] != after[7]:
                reasons.append("day care worksheet")
            if not (r.ltcg and r.mstat == 6) and t["v17"] and before[3] != after[3]:
                reasons.append("Schedule A allocation")
        if before[4] != after[4] and before[3] == after[3]:
            reasons.append("printed tax table")
        causes = []
        if after[12]:
            causes.append("prior-year payment")
        if abs(after[13]) > 5:
            if r.state == 32 and r.mstat == 6 and r.ltcg:
                causes.append("separate gain cap" if r.year == 2025 else "joint gains unknown")
            elif r.state == 32 and t["v17"] and r.year in (2022,2023,2025):
                causes.append("SALT limit" if r.year == 2025 else "standard deduction floor")
            else:
                causes.append("review")
        writer.writerow(after+before[9:14]+[" | ".join(reasons)," | ".join(causes)])


def calculate(data, initial):
    if initial:
        data = data.replace(",0.5,", ",0,")
    result = subprocess.check_output(["build/taxsim"],input=data,text=True)
    output = csv.DictReader(io.StringIO(result.replace(" ", "")))
    for raw,line in zip(csv.DictReader(io.StringIO(data)),output,strict=True):
        r = SimpleNamespace(**{k:float(v) if k.startswith("age") else int(v) for k,v in raw.items()})
        t = {k:dollar(float(v)) for k,v in line.items()}
        assert t["taxsimid"] == r.taxsimid
        f = SimpleNamespace(agi=t["v10"],ss=t["v12"],item=t["v17"],
                            eic=t["v25"],care=t["v24"],state=t["siitax"],
                            on_return=t["siitax"]+t["srebate"],initial=initial)
        joint = r.mstat == 2
        broad = joint or (r.mstat == 1 and r.depx>0)
        calc = jersey if r.state == 31 else mexico
        fields = calc(r,f,broad,joint,r.mstat==6,(r.page>=65)+(r.sage>=65))
        expected = fields[1]-sum(fields[2:])
        actual = float(line["siitax"])
        payment = float(line["srebate"])
        delta = round(actual-expected, 2)
        gap = round(delta+payment, 2)
        yield r, [r.taxsimid,r.year,r.state,*fields,expected,actual,delta,payment,gap], t


if __name__ == "__main__":
    main()
