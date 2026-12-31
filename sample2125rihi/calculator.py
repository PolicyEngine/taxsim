"""Synthetic full-year resident comparison, 2021-25.

Fetch data/forms-text-2021-2025 at 04ecfa7927a16d8c7933039122abfa3b685c6cde
and run tools/build.sh. From the root, run python3 sample2125rihi/calculator.py
with draw (returns), compare (all differences), or outliers (absolute delta > 5).
Output is CSV on stdout. For a new sample use the same returns.csv schema.
All children qualify, all gifts are cash, no disability, spouse income on a
separate return is assumed zero, no carryovers or payments from earlier years.
The before columns preserve the initial assumptions after mapping federal fields.
"""

import csv
import math
import random
import subprocess
import sys
from bisect import bisect_left, bisect_right
from functools import cache
from pathlib import Path
from types import SimpleNamespace

HERE = Path(__file__).parent


def draw():
    rng = random.Random(20270124)
    pick = rng.randint

    def occasional(probability, low, high):
        return pick(low, high) if rng.random() < probability else 0

    for year in range(2021, 2026):
        for state in (40, 12):
            statuses = [1] * 40 + [2] * 36 + [6] * 4
            rng.shuffle(statuses)
            seniors = set(rng.sample(range(80), 20))
            dual = set(rng.sample([k for k, m in enumerate(statuses) if m == 2], 18))
            for i, status in enumerate(statuses):
                old = i in seniors
                age = pick(65, 85) if old else pick(19, 64)
                joint = status == 2
                spouse = min(85, max(19, age + pick(-7, 7))) if joint else 0
                kids = rng.choices(range(5), [20, 14, 13, 5, 2])[0] if 23 <= age <= 57 else 0
                ages = sorted(pick(0, min(17, age - 18)) or 0.5 for _ in range(kids))
                wages = pick(0, 250000) if rng.random() < 0.28 else pick(15000, 120000)
                if i not in dual and rng.random() < (0.7 if old else 0.04):
                    wages = 0
                second = pick(1, wages // 2) if i in dual else 0
                owner = rng.random() < (0.78 if old else 0.56)
                business = occasional(0.16, -9000, 38000)
                yield dict(
                    taxsimid=(year - 2021) * 160 + (state == 12) * 80 + i + 1,
                    year=year, state=state, mstat=status, page=age, sage=spouse,
                    depx=kids, **{f"age{k+1}": a for k, a in enumerate(ages + [0] * (4-kids))},
                    pwages=wages-second, swages=second, pbusinc=business,
                    intrec=occasional(0.52, 1, 3200), dividends=occasional(0.27, 1, 5700),
                    ltcg=occasional(0.19, -3500, 18000), stcg=occasional(0.09, -2500, 4300),
                    pensions=occasional(0.63 if old else 0.04, 3000, 62000),
                    gssi=occasional(0.92, 11000, 36000) if age >= 65 else 0,
                    ui=occasional(0.05, 500, 10500),
                    rentpaid=0 if owner else pick(6600, 33000),
                    proptax=pick(950, 10500) if owner else 0,
                    mortgage=occasional(0.63, 700, 19000) if owner else 0,
                    charcash=occasional(0.46, 1, 3600),
                    childcare=occasional(0.54, 800, 15300) if ages and ages[0] < 13 else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


def dollar(x):
    return math.floor(x + 0.50000001)


def rhode(r, f, status, people, seniors):
    i = r.year - 2021
    # RI-1040 lines 4, 6 and 8, annual WE and tax computation worksheets.
    single, joint, head, sep, exemption, start, step, low, high = [
        (9050,18100,13550,9050,4250,210750,6000,66200,150550),
        (9300,18600,13950,9300,4350,217050,6200,68200,155050),
        (10000,20050,15050,10025,4700,233750,6700,73450,166950),
        (10550,21150,15850,10575,4950,246450,7050,77450,176050),
        (10900,21800,16350,10900,5100,254250,7250,79900,181650),
    ][i]
    # Schedule M, taxable Social Security and pension worksheets.
    # Pub 2025-01 FRA chart. For comparison assume a midyear birthday
    # in 2021 and a December birthday thereafter. Split equally among
    # eligible recipients in the absence of individual ownership data.
    limit = [(87200,109050),(95800,119750),(101000,126250),
             (104200,130250),(107000,133750)][i][status == 1]
    agi = f.agi
    cutoff = 66 if i == 0 or (f.first and i <= 2) else 67
    recipients = int(r.page >= cutoff) + int(not f.first and r.sage >= cutoff)
    # Social Security worksheet line 6 differs from the pension worksheet
    # on separate returns in 2023 and 2024.
    if status == 3 and not f.first and i == 0:
        limit += 25
    ss_limit = limit + (25 if status == 3 and i in (2,3) and not f.first else 0)
    if recipients and agi < ss_limit:
        agi -= f.ss
    if recipients and f.agi < limit:
        agi -= min(r.pensions, recipients*[15000,15000,20000,20000,50000][i])
    fraction = max(0, 5 - max(0, math.ceil((agi-start)/step))) / 5
    deduction = dollar(fraction * ([single,joint,head,sep][status] + people*exemption))
    taxable = max(0, agi - deduction)
    # T-2 ff., $50 bands below $100,000. T-1 above.
    x = taxable // 50 * 50 + 25 if 50 <= taxable < 100000 else taxable
    if not f.first and taxable < 50:
        x = 0  # T-2, first row
    gross = dollar(.0375*x + .01*max(0,x-low) + .0124*max(0,x-high))
    # Schedule I lines 20-22 and Schedule EIC, final two lines.
    care = min(gross, dollar(f.care / 4))
    earned = dollar(f.eic * (.15 if i < 3 else .16))
    # RI-1040H p.2 lines 14-32, p.3 computation table, p.1 lines 6/12.
    a,b,c,d,ceiling,cap = [
        (6000,9000,12000,15000,30000,415),(6000,9000,12000,15000,35000,600),
        (6495,9740,12985,16230,37870,650),(6740,10105,13470,16835,39275,675),
        (6990,10480,13970,17460,40730,700),
    ][i]
    income = f.agi + r.gssi - f.ss + max(0,-r.pbusinc) + min(1500 if status==3 else 3000,max(0,-r.ltcg-r.stcg))
    relief = 0
    if seniors and income <= ceiling:
        larger = bool(r.rentpaid) if f.first else people > 1
        rate = 3 + bisect_left([a,b,d if larger else c],income)
        relief = min(cap,max(0,r.proptax+dollar(.2*r.rentpaid)-dollar(income*rate/100)))
    return agi,taxable,gross,care,earned,relief,0


@cache
def printed(year):
    # N-11 instructions pp.36-47. Same rate schedules in 2021-24.
    ref = "04ecfa7927a16d8c7933039122abfa3b685c6cde"
    path = f"{ref}:HI/{max(2024, year)}/n11ins.txt"
    lines = subprocess.check_output(["git", "show", path], text=True).splitlines()
    table = {}
    for line in lines:
        cells = line.replace(",", "").split()
        for k in range(len(cells)-4):
            if all(x.isdigit() for x in cells[k:k+5]):
                a,b,*values = map(int,cells[k:k+5])
                if a % 50 == 0 and b == a+50 and max(values) < b:
                    table[a] = values
    if set(table) != set(range(0,100000,50)):
        raise ValueError(f"Incomplete Hawaii table in {path}")
    return table


def sales_proxy(r, f, people):
    # Federal Schedule A line 5a is not separately printed by idtl=2.
    # Use the same imputed expenditure as saletx.for:203,232-237 and
    # misc.for:1791-1805. This is an input assumption, not a state rule.
    factor = [2.512278,2.59048,2.77388,2.92366952,3.01137][r.year-2021]/2.12
    income = max(0,f.agi+r.gssi-f.ss)
    return dollar(factor*math.exp(.161)*(income/factor)**.5639*people**.2237)


def hawaii(r, f, status, people, seniors, paid=0):
    year = r.year
    scale = [1,2,1.5,1][status]
    # N-11 lines 7,13,14,20. First pass employer-funded, then taxable
    # distributions (funding is not in the input).
    agi = f.agi - (r.pensions if f.first else 0) - f.ss
    # Lines 21b-d, A-2 to A-4 and line 22 limited deductions worksheet.
    # Gift limits use the qualified cash election in 2021 and the 60%
    # federal rule thereafter (see also higift, src/12hi.for:805-824).
    gift_limit = .5 if f.first else 1 if year==2021 else .6
    item = r.proptax + r.mortgage + min(r.charcash, dollar(max(0,agi)*gift_limit))
    if not f.first and not f.omit_payment and f.agi < 100000*scale:
        item += max(paid,sales_proxy(r,f,people))
    excess = max(0,agi-(83400 if status == 3 else 166800))
    item -= dollar(min(.8*item,.03*excess))
    standard = [2200,4400,3212,2200][status]*(1+(year>=2024))  # line 23
    if year==2021 and not f.first and item < standard:
        # 2021 N-11 instructions, changes for nonitemizers.
        agi -= min(r.charcash,600 if status==1 else 300)
    taxable = max(0,agi-max(standard,item)-1144*(people+seniors))  # lines 25-26

    def tax(x):
        # Line 27, schedules I-III. Use the printed whole-dollar base.
        if x < 100000:
            return printed(year)[x//50*50][status % 3]
        edges = ([9600,14400,19200,24000,36000,48000,125000,175000,225000,275000,325000]
                 if year == 2025 else
                 [2400,4800,9600,14400,19200,24000,36000,48000,150000,175000,200000])
        rates = [140,320,550,640,680,720,760,790,825,900,1000,1100]
        if not f.first:
            bases = (
                [[2539,8391,12341,16466,20966,25966],
                 [5078,16782,24682,32932,41932,51932],
                 [3809,12587,18512,24699,31449,38949]]
                if year == 2025 else
                [[1354,2266,3214,11629,13879,16379],
                 [2707,4531,6427,23257,27757,32757],
                 [2030,3398,4820,17443,20818,24568]]
            )
            band = bisect_left(edges,x/scale)-1
            excess = x-edges[band]*scale
            return bases[status%3][band-5]+dollar(excess*rates[band+1]/10000)
        return dollar((140*x+sum(max(0,x-e*scale)*(b-a)
                                 for e,a,b in zip(edges,rates,rates[1:])))/10000)

    # Tax on Capital Gains Worksheet lines 8,12-19.
    gain = max(0,min(r.ltcg,r.ltcg+r.stcg,taxable-24000*scale))
    gross = min(tax(taxable),tax(taxable-gain)+dollar(.0725*gain))
    # N-311 lines 7-9 (2022 proxy for 2021, 2024 for 2025).
    if year < 2023:
        bounds, amounts = [5,10,15,20,30,40,50],[110,100,85,70,55,45,35,0]
    else:
        bounds, amounts = [15,20,25,30,40,50,60],[220,200,170,140,110,90,70,0]
    food = people*amounts[bisect_right(bounds,f.agi/1000)]
    if status == 0 and f.agi >= (30000 if year < 2023 else 40000):
        food = 0
    # Schedule X I lines 8-12, II lines 21-25. No spouse income supplied for MFS.
    rent = 50*(people+seniors) if agi < 30000 and r.rentpaid > 1000 else 0
    count = sum(0 < getattr(r,f"age{k}") < 13 for k in range(1,5))
    # Schedule X rate chart absent. HRS 235-55.6(a)(2) as quoted in
    # #1697 and #1356. Expense ceilings inferred from their examples.
    limit = (2400 if year < 2023 else 10000)*min(2,count)
    # Schedule X II lines 23-24. Recover deductible SE tax from federal
    # AGI using the only adjustment present in these synthetic returns.
    net_gain = max(-1500 if status==3 else -3000,r.ltcg+r.stcg)
    se_deduction = (r.pwages+r.swages+r.pbusinc+r.intrec+r.dividends+net_gain+
                    r.pensions+f.ss+r.ui-f.agi) if r.pbusinc>0 and not f.first else 0
    base = max(0,min(limit,r.childcare,r.pwages+r.pbusinc-se_deduction,
                     r.swages if status==1 else limit))
    rate = max(15,25-max(0,math.ceil((agi-22000)/2000)))
    if not f.first:
        rate = 15 if agi>50000 else 25-max(0,math.ceil((agi-25000)/5000))
    care = 0 if status==3 else dollar(base*rate/100)
    # Schedule CR line 8, Act 163 note and N-356 line 3.
    earned = dollar(f.eic*(.2 if year<2023 else .4))
    if year < 2023 and not f.first:
        # Act 114 applies AFTER 2022. N-11 lines 33-36.
        earned = min(earned,max(0,gross-food-rent-care))
    elif year == 2021:
        earned = min(earned,gross)
    return agi,taxable,gross,care,earned,rent,food


def compare(rows):
    data = (HERE/"returns.csv").read_text()
    output = subprocess.check_output(["build/taxsim"], input=data, text=True)
    lines = output.replace(","," ").splitlines()
    fields = lines[0].lower().split()
    for raw,line in zip(rows,lines[1:],strict=True):
        values = dict(zip(fields,map(float,line.split()),strict=True))
        r = SimpleNamespace(**{k:float(v) if "." in v else int(v) for k,v in raw.items()})
        assert r.taxsimid == values["taxsimid"]
        f = SimpleNamespace(omit_payment=False,agi=dollar(values["v10"]),ss=dollar(values["v12"]),
                            care=dollar(values["v24"]),eic=dollar(values["v25"]))
        status = 1 if r.mstat==2 else 3 if r.mstat==6 else 2 if r.depx else 0
        people = 1+(status==1)+r.depx
        seniors = (r.page>=65)+(r.sage>=65)
        args = r,f,status,people,seniors
        f.first = True
        initial = (rhode if r.state==40 else hawaii)(*args)
        before = initial[2]-sum(initial[3:])
        f.first = False
        payment = sales = 0
        settled = True
        if r.state==40:
            result = rhode(*args)
        else:
            # Same-year payment convention. Iterate the form, never feed
            # the observed state tax into the independent calculation. A
            # printed step can cause a two-cycle. Record pass 16 and flag it.
            sales = sales_proxy(r,f,people)
            paid = 0
            for _ in range(16):
                payment = paid
                result = hawaii(*args,paid)
                new = max(0,result[2]-sum(result[3:]))
                if paid==new:
                    break
                paid = new
            else:
                settled = False
        form = result[2]-sum(result[3:])
        alternate = form
        if not settled:
            # One more evaluation must reproduce the other endpoint.
            other = hawaii(*args,form)
            alternate = other[2]-sum(other[3:])
            if alternate != payment:
                raise ValueError(f"Unresolved payment on return {r.taxsimid}")
        sim = round(values["siitax"]+values["srebate"],2)
        changes = []
        if r.state == 40 and initial[0]!=result[0]:
            changes.append("retirement ownership or age")
        if r.state == 12:
            if r.pensions:
                changes.append("pension funding")
            if r.year==2021 and result[0] != f.agi-f.ss:
                changes.append("nonitemizer gift")
            f.omit_payment = True
            without_payment = hawaii(*args)
            if result[1] != without_payment[1]:
                changes.append("tax payment or sales estimate")
            if initial[3]!=result[3]:
                changes.append("care rate or earnings")
            if initial[4]!=result[4]:
                changes.append("EIC limit")
            if initial[5]!=result[5]:
                changes.append("rent eligibility")
        labels = ("agi","taxable","gross","care","earned","housing","food")
        yield dict(
            taxsimid=r.taxsimid,year=r.year,state=r.state,
            siitax=values["siitax"],srebate=values["srebate"],adjusted=sim,
            before=before,before_delta=round(sim-before,2),
            form=form,delta=round(sim-form,2),
            changes=" | ".join(changes),payment=payment,sales=sales,settled=settled,
            alternate=alternate,alternate_delta=round(sim-alternate,2),
            **{k:values[k] for k in ("v10","v12","v24","v25","v32","v36","staxbc")},
            **{"before_"+k:v for k,v in zip(labels,initial)},
            **dict(zip(labels,result)),
        )


if __name__ == "__main__":
    if sys.argv[1:] == ["draw"]:
        records = list(draw())
    elif sys.argv[1:] in (["compare"],["outliers"]):
        with (HERE/"returns.csv").open() as source:
            records = list(compare(csv.DictReader(source)))
    else:
        sys.exit("Choose draw, compare or outliers")
    writer = csv.DictWriter(sys.stdout,records[0],lineterminator="\n")
    writer.writeheader()
    writer.writerows(x for x in records if sys.argv[1]!="outliers" or abs(x["delta"])>5)
