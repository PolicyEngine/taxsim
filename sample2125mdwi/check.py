"""Run from checkout root with forms commit fetched. Read returns on stdin."""

import csv
import io
import re
import subprocess
import sys
from functools import cache
from math import ceil, floor, exp
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def dollar(x):
    return floor(x + .50000001)


@cache
def tables(year):
    # Form 1 instructions pp. 34-43, standard deduction and income tax.
    book = subprocess.check_output(["git", "show", f"{FORMS}:WI/{year}/{year}-Form1-Inst.txt"]).decode()
    sd, tax = {}, {}
    for page in book.split("\f"):
        title = page.split("\n")[0]
        if "Standard Deduction Table" in title:
            table, width = sd, 6
        elif "Tax Table for" in title:
            table, width = tax, 5
        else:
            continue
        for line in page.replace(",", "").splitlines():
            nums = list(map(int, re.match(r"[\d\s]*",line)[0].split()))
            for i in range(0, len(nums)-width+1, width):
                lo, hi, *values = nums[i:i+width]
                if hi > lo:
                    table[lo] = hi, values
    return sd, tax


def lookup(table, income, column):
    for lo, (hi, values) in table.items():
        if lo <= income < hi:
            return values[column]
    raise ValueError((income, column, max(table)))


def wi_tax(x, income):
    sd, tax = tables(x.year)
    col = 1 if x.joint else 2 if x.sep else 3 if x.depx else 0
    standard = lookup(sd, max(0, income), col) if income < sd[max(sd)][0] else 0
    # Form 1 lines 10-12, tax computation worksheet sections A-C.
    net = max(0, income-standard-700*x.people-250*x.old)
    col = min(col, 2) if col != 3 else 0
    if net < 100000:
        return standard, net, lookup(tax, net, col)
    offset = [(292.16,389.52,194.73),(307.52,410.01,205.03),(372.96,497.34,248.67),
              (386.64,515.52,257.76),(586.44,781.92,390.96)][x.i][col]
    top = [177960,187300,202780,210210,215530][x.i]
    extra = .0235*max(0, net-top) if x.sep else 0
    return standard, net, dollar(.053*net-offset+extra)


def homestead(x):
    # H lines 1-12c, assume no other household income or disability.
    # Schedule 4 adds disqualified business and capital losses back.
    income = x.agi-x.ss+x.gssi-500*x.depx-min(x.pbusinc,0)-x.loss
    if x.year==2021:
        income -= x.care
    if income >= 24680 or (max(x.page,x.sage)<62 and max(x.earned-x.swages,x.swages)<=0):
        return 0
    # H lines 13-19, tables A and B (115 and 10 dollar bands).
    base = min(1460, x.proptax+dollar(.20*x.rent))
    band = (income-8060)//115
    reduction = 0 if band < 0 else dollar(1460/(24680-8060)*(115*band+57.5))
    if income >= 24620:
        reduction = 1457
    left = base-reduction
    return 0 if left<=0 else 1168 if left>=1460 else max(10, 8*(left//10)+4)


def wisconsin(x):
    # SB unemployment worksheet lines 1-10, Social Security, WD net long gains.
    income = x.agi-x.ss
    threshold = 18000 if x.joint else 0 if x.sep else 12000
    income -= max(0, x.pui-dollar(max(0,income-threshold)/2))
    income -= dollar(.30*max(0,x.ltcg+min(x.stcg,0)))
    if x.year<=2022:
        income -= min(0,x.loss+500)  # WD loss limit, 2023 Form 1 p. 1
    if x.year == 2021:
        income -= x.care  # SB line 12
    # SB retirement income worksheet, primary owns the pension.
    small = min(5000,x.pensions) if x.page>=65 and x.agi<15000*(1+x.joint) else 0
    standard, net, tax = wi_tax(x, income-small)
    # Schedule 1 lines 2-9 and Schedule 2 lines 1-8
    item = dollar(.05*max(0,x.mortgage+x.gifts-standard))
    # Schedule 2 line 4 omits the half-SE deduction (Schedule 1 line 15).
    couple = dollar(.03*max(0,min(16000,x.swages,x.earned-x.swages)))
    # Form 1 line 16 homeowner and renter tables, heat included.
    school = 3*(x.proptax//25)+2 if x.proptax else dollar(.024*(x.rent//100*100+50)) if x.rent else 0
    school = min(150 if x.sep else 300,school)
    # Line 14, WI-2441 lines 6-14 from 2024.
    care = 0 if x.year==2021 else dollar(.5*x.cdcc)
    if x.year>=2024:
        rate = max(20,35-ceil(max(0,x.agi-15000)/2000))
        care = dollar(min(x.cost,10000*x.units)*rate/100)
    # Lines 30 and 33
    eic = dollar(x.eic*[0,.04,.11,.34][min(3,x.depx)])
    if x.year<=2022 and x.intrec+x.dividends+max(0,x.ltcg+x.stcg)>[3650,3800][x.i]:
        eic = 0  # Form 1 earned income credit instructions
    home = homestead(x)
    result = max(0,tax-item-couple-school-care)-eic-home
    if x.year==2025 and max(x.page,x.sage)>=67 and x.pensions:
        # SB line 16 election precludes credits.
        big = min(x.pensions,24000*((x.page>=67)+(x.sage>=67)))
        result = min(result,wi_tax(x,income-big)[2])
    return result, locals()


@cache
def no_child_table(year):
    # Instruction 18 waives minimum age. Pub. 596 EIC Table, zero children.
    path = f"{FORMS}:US/{year}/p596.txt"
    book = subprocess.check_output(["git", "show", path], text=True)
    table = {}
    for line in book.replace(",", "").splitlines():
        if not re.fullmatch(r"[\d\s]+", line):
            continue
        cells = list(map(int, line.split()))
        for i in range(0, len(cells)-9, 10):
            lo, hi, *values = cells[i:i+10]
            if hi-lo in (49,50) and hi%50==0:
                table[lo] = hi, values
    return table


def md_eic(x):
    if x.eic or x.depx or x.sep or x.year==2021 or max(x.page,x.sage)>=25:
        return x.eic
    # Pub. 596 rules 6, 7 and 15, worksheet B.
    investment = x.intrec+x.dividends+max(0,x.ltcg+x.stcg)
    earned = x.earned-x.half_se
    ceiling = ([22610,24210,25511,26214] if x.joint else [16480,17640,18591,19104])[x.i-1]
    if earned<=0 or max(x.agi,earned)>=ceiling or investment>[10300,11000,11600,11950][x.i-1]:
        return 0
    table = no_child_table(x.year)
    col = 4 if x.joint else 0
    return min(lookup(table,earned,col),lookup(table,max(earned,x.agi),col))


def maryland(x):
    # Form 502 lines 8-14, worksheets 13A and 13D
    family = x.joint or (not x.sep and x.depx>0)
    limit = [34300,34300,36200,39500,41200][x.i]
    # Attribute to the sole eligible spouse or split evenly between peers.
    pension = min(x.pensions,max(0,limit*x.old-x.gssi)) if x.old else 0
    income = x.agi-x.ss-pension-x.care
    ui = x.pui
    if x.year==2021 and x.agi<(100000 if family else 75000):
        income -= ui  # 502SU yy
        ui = 0
    if x.joint:
        # Without a sui column, pui is household unemployment (splitagi).
        shared = (x.intrec+x.dividends+max(-3000,x.ltcg+x.stcg)+ui-x.care)/2
        age = 65 if x.old else 55
        fraction = .5 if (x.page>=age)==(x.sage>=age) else float(x.sage>=age)
        spouse = x.swages+shared+fraction*(x.pensions-pension)
        income -= max(0,min(1200,spouse,income-spouse))
    # Instruction 14 and worksheet 14A
    low = ([3100,3200,3450,3650,6700] if family else [1550,1600,1700,1800,3350])[x.i]
    high = ([4700,4850,5150,5450,6700] if family else [2350,2400,2550,2700,3350])[x.i]
    standard = min(high,max(low,dollar(.15*income)))
    item = x.item
    if x.year==2025:
        item -= dollar(.075*max(0,x.agi-(100000 if x.sep else 200000)))
    # Exemption chart instruction 10, lines 17-20.
    levels = [150000,175000,200000] if family else [100000,125000,150000]
    exempt = [3200,1600,800,0][sum(x.agi>v for v in levels)]*x.people+1000*x.old
    net = max(0,income-max(item,standard)-exempt)
    # Instruction 17, printed table midpoints below 100,000, schedules I/II above.
    net = dollar(net)
    t = net if net>=100000 else net//50*50+25
    if net<100:
        t = 0 if net<50 else 62 if net<75 else 87
    bounds = [150000,175000,225000,300000] if family else [100000,125000,150000,250000]
    tax = dollar(.02*t+.01*max(0,t-1000)+.01*max(0,t-2000)+.0075*max(0,t-3000)
                 +.0025*sum(max(0,t-b) for b in bounds))
    # Instruction 1 tables 1-2. Gross before losses, excluding Social Security.
    single = [12550,12950,13850,14600,15750][x.i]
    threshold = single
    if x.joint:
        threshold = 2*single+x.old*[1350,1400,1500,1550,1600][x.i]
    elif not x.sep:
        if family:
            threshold = [18800,19400,20800,21900,23625][x.i]
        threshold += x.old*[1700,1750,1850,1950,2000][x.i]
    gross = (x.pwages+x.swages+max(0,x.pbusinc)+x.pensions+x.pui+
             x.intrec+x.dividends+max(0,x.ltcg)+max(0,x.stcg))
    if gross<threshold:
        tax = 0
    # Instruction 18 worksheets A, A.1, B and line 44
    childless = not x.depx and not (x.joint or x.sep)
    eic = md_eic(x)
    credit = min(eic,530 if x.year<=2022 else eic) if childless else dollar(.5*eic)
    refund = max(0,(credit if childless else dollar(.45*eic))-tax)
    poverty = [12880,13590,14580,15060,15650][x.i]+(x.people-1)*[4540,4720,5140,5380,5500][x.i]
    poor = max(x.agi,x.earned)<poverty
    # 502CR Part B and worksheet 21B
    steps = ceil(max(0,x.agi-(50000 if x.joint else 30000))/(3000 if x.joint else 2000))
    cap = ([149050,159500,161100,169900,174300] if x.joint else [95900,102600,103650,109300,112100])[x.i]
    care = dollar(x.cdcc*(100-steps)*.0032) if x.agi<=cap else 0
    # Instruction 18 Senior Tax Credit and worksheet 21 child credit
    senior = 0
    if x.year>=2022 and x.old and x.agi<=(150000 if family else 100000):
        senior = 1750 if family and (not x.joint or x.old==2) else 1000
    child = 0
    if x.year>=2023 and x.agi<=(24000 if x.year==2025 else 15000):
        child = sum(a<6 for a in x.kids)*(500-50*ceil(max(0,x.agi-15000)/1000))
    # Line 23 and worksheet 21B. Stop before county tax.
    relief = dollar(.05*max(0,x.earned)) if poor else 0
    refundable = ([78150,83650,84500,89100,91400] if x.joint else [52100,55750,56300,59400,60900])[x.i]
    extra = max(0,care-tax) if x.agi<=refundable else 0
    state = max(0,tax-credit-senior-care-relief)
    result = state-refund-child-extra
    return result, locals()


def compare(data):
    run = subprocess.run(["build/taxsim"],input=data,text=True,capture_output=True,check=True)
    rows = csv.DictReader(io.StringIO(data))
    federal = csv.DictReader(io.StringIO(run.stdout))
    for row, output in zip(rows,federal,strict=True):
        f = {k.strip():float(v) for k,v in output.items()}
        x = SimpleNamespace(**{k:float(v) if "." in v else int(v) for k,v in row.items()})
        assert f["taxsimid"]==x.taxsimid
        x.rent = x.rentpaid
        x.agi, x.ss, x.eic, x.cdcc = map(dollar,[f["v10"],f["v12"],f["v25"],f["v24"]])
        x.i = x.year-2021
        x.joint, x.sep = x.mstat==2, x.mstat==6
        x.people = 1+x.joint+x.depx
        x.old = (x.page>=65)+(x.sage>=65)
        x.kids = [getattr(x,f"age{i+1}") for i in range(x.depx)]
        x.earned = x.pwages+x.swages+x.pbusinc
        x.loss = max(-1500 if x.sep else -3000,min(0,x.stcg+x.ltcg))
        x.half_se = max(0,x.earned+x.pensions+x.intrec+x.dividends+x.pui+
                        max(x.loss,x.stcg+x.ltcg)+x.ss-x.agi)
        x.units = min(2,sum(a<13 for a in x.kids))
        # Federal Form 2441 lines 3-6, also used by 502 line 9.
        primary = x.earned-x.swages-x.half_se
        x.cost = max(0,min(x.childcare,primary,x.swages if x.joint else primary)) if not x.sep else 0
        x.care = min(x.cost,3000*x.units)
        # Schedule A line 11, public charities and 2021 election.
        x.gifts = min(x.charcash,max(0,dollar(x.agi*(1 if x.year==2021 else .6))))
        # Federal Schedule A 5e and 17. Identify sales tax in the federal
        # total using saletx.for's MD estimate and misc.for xndxa indexes.
        salt = (40000 if x.year==2025 else 10000)//(1+x.sep)
        base = x.mortgage+x.gifts+min(x.proptax,salt)
        scale = [2.512278,2.59048,2.77388,2.92366952,3.01137][x.i]/2.120
        sales = exp(-.109)*(max(0,x.agi+x.gssi-x.ss)/scale)**.587*x.people**.1539*scale
        x.item = base if f["v17"] else 0
        x.sales = False
        if x.state==21 and f["v17"]:
            # At the federal cap either election can yield the same total.
            # Compare with the form's income-tax trial, never the observed tax.
            if abs(f["v17"]-x.mortgage-x.gifts-salt)<.01:
                x.sales = sales>maryland(x)[0]
            else:
                x.sales = abs(f["v17"]-base-sales)<.1
            if x.sales:
                x.item = dollar(f["v17"])
        result, detail = (maryland if x.state==21 else wisconsin)(x)
        yield x,f,result,detail


if __name__=="__main__":
    writer = csv.writer(sys.stdout,lineterminator="\n")
    writer.writerow("taxsimid year state siitax srebate form difference".split())
    for x,f,result,detail in compare(sys.stdin.read()):
        delta = round(f["siitax"]+f["srebate"]-result,2)
        if abs(delta)>5:
            writer.writerow([x.taxsimid,x.year,x.state,f["siitax"],f["srebate"],result,delta])
