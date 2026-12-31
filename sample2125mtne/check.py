"""Run from the checkout root with the forms commit fetched and tools/build.sh built.
python3 sample2125mtne/check.py [input.csv] prints initial or corrected discrepancies over $5.

Fetch data/forms-text-2021-2025 before running. Input must follow sample.py,
with full-year residents, ordinary pensions and no prior-year carryovers.
Assume no prior refunds, no certified or allocated credits, and no other
household income. Use federal liability as a proxy for withholding.
The first pass is retained for comparison. Deltas are adjusted TAXSIM less
the form. The last two columns show competing Form 2 elections through 2023.
"""
import csv
import functools
import re
import subprocess
import sys
from pathlib import Path
from types import SimpleNamespace

FORMS = "04ecfa7927a16d8c7933039122abfa3b685c6cde"


def rnd(x):
    return int(x + .50000001)


@functools.cache
def table(y):
    # Nebraska 1040N line 15, paper Tax Table. Columns single, joint, MFS, head.
    book = ["f_1040n_booklet", "2022_Ne_Individual_Income_Tax_Booklet_8-307-2022_final_4",
            "f_1040n_booklet_2023_Final_1_", "f_Individual_Income_Tax_Booklet",
            "f_Individual_Income_Tax_Booklet"][y]
    raw = subprocess.check_output(["git", "show", f"{FORMS}:NE/{2021+y}/{book}.txt"], text=True)
    amounts = {}
    for line in raw.replace(",", "").replace("$", "").splitlines():
        for group in re.findall(r"(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)", line):
            lo, hi, *taxes = map(int, group)
            if hi == lo + 100:
                amounts[lo] = taxes
    end = [64460, 66460, 71560, 75360, 77760][y]
    assert set(amounts) == set(range(60, end, 100))
    return amounts, end


def ne(r, f, y, j, h, old):
    # 1040N lines 6-10 standard deduction chart and Schedule A net of income tax
    status = 1 if j else 2 if r.mstat == 6 else 3 if h else 0
    std = [7100,7350,7900,8350,8600][y] * (1+j)
    if h:
        std = [10450,10750,11600,12250,12600][y]
    std += old * ([1350,1400,1500,1600,1650] if status in (1,2)
                  else [1650,1700,1850,1950,2000])[y]
    # Schedule I social security line 27 (2021-22), 28 (2023), full thereafter
    fraction = 1
    if y < 3 and f.agi > ([59960,61760,66510] if j else [44460,45790,49310])[y]:
        fraction = [.05,.4,.6][y]
    taxable = max(0, f.agi - max(std, f.items) - rnd(f.ss*fraction))
    amounts, end = table(y)
    if taxable < 60:
        tax = 0
    elif taxable < end:
        tax = amounts[60+100*((taxable-60)//100)][status]
    else:
        # Worksheet immediately below last table row
        base = [(3485,2560,3485,2990),(3594,2642,3594,3084),(3798,2844,3798,3283),
                (3697,2993,3697,3300),(3566,3088,3566,3276)][y]
        tax = base[status] + rnd((taxable-end)*[.0684,.0684,.0664,.0584,.052][y])
    # 1040N lines 18,23 and Federal Tax Liability Worksheet line 3
    credit = [142,146,157,166,171][y]*(1+j+r.depx)
    refund = rnd(.1*f.eic)  # 1040N earned income credit
    if f.agi > 29000:
        credit += rnd(.25*f.care)
    elif r.childcare and status != 2:
        # 2441N lines 2-10
        n = sum(0 < a < 13 for a in (r.age1,r.age2,r.age3,r.age4))
        cost = min(r.childcare, min(2,n)*(8000 if y==0 and not f.initial else 3000), r.pwages+r.pbusinc, r.swages if j else r.childcare)
        fed = .35 - .01*max(0,(f.agi-15000+1999)//2000)
        if y == 0 and not f.initial:  # 2021 Form 2441N lines 3 and 8
            fed = .50
        state = 1 - .1*max(0,(f.agi-22000+999)//1000)
        refund += rnd(max(0,cost)*fed*state)
    return min(f.before, max(0,tax-credit))-refund


# Ownership convention for missing pension and benefit recipients.
# Age cutoffs used here are modeling assumptions.
def shares(amount,r,age):
    if (r.page>=age) != (r.sage>=age):
        return (amount,0) if r.page>=age else (0,amount)
    return amount/2,amount/2


def elderly(r, f, y):
    # Form 2 p10 lines 1-22, then Schedule 2EC lines 1-30 from 2024.
    if max(r.page,r.sage) < 62:
        return 0
    gross = f.agi+r.gssi-f.ss-min(0,r.pbusinc)-min(0,f.gain)
    gross += rnd(f.stimulus)  # 2021 Form 2 p10 line 7
    if y >= 3:
        gross += f.half
    net = max(0,gross-(6300 if y == 0 else 12600))
    rates = [0,0,.006,.016,.024,.028,.032,.035,.039,.042,.045,.048,.05]
    burden = rnd(net*rates[min(12,net//1000)])
    relief = min(1000 if y == 0 else 1150, max(0,r.proptax+rnd(.15*r.rentpaid)-burden))
    factor = next(v for limit,v in [(34999,1),(37500,.4),(40000,.3),(42500,.2),
                                     (44999,.1),(float("inf"),0)] if gross <= limit)
    return rnd(relief*factor)


def mt(r,f,y,j,h,old):
    refund = elderly(r,f,y)
    if y >= 3:
        # Form 2 lines 1-8,15. No QBI. 2025 Schedule 1-A lines 32-37.
        senior = 0
        if y == 4 and r.mstat != 6:
            senior = old*max(0,6000-rnd(.06*max(0,f.agi-75000*(1+j))))
        taxable = max(0,f.agi-max(f.standard,f.items)-old*[5500,5660][y-3]-senior)
        # Form 2 p2 tax worksheet lines 1-13
        gain = min(taxable,max(0,r.ltcg))
        ordinary = taxable-gain
        cut = [(20500,30750,41000),(21100,31700,42200)][y-3][2 if j else int(h)]
        low = min(gain,max(0,cut-ordinary))
        tax = rnd(.047*min(cut,ordinary)+.059*max(0,ordinary-cut))
        return tax+rnd(.03*low)+rnd(.041*(gain-low))-refund-rnd(.1*f.eic)
    # Form 2 p5 subtractions 3,34 and p6 pension and SS worksheets
    limit = [4400,4640,5060][y]
    threshold = [36700,38660,42140][y]
    pens = shares(r.pensions,r,55) if j and not f.initial else (r.pensions,0)
    pension = max(0,sum(min(p,limit) for p in pens)-2*max(0,f.agi-threshold))
    other = f.agi-f.ss-r.pui-min((old if f.initial else 1+j)*800 if old else 0,r.intrec)-pension
    base, width = (32000,12000) if j else (16000,6000) if r.mstat == 6 else (25000,9000)
    excess = max(0,other+rnd(.5*r.gssi)-base)
    ss = min(rnd(.85*r.gssi),rnd(.85*max(0,excess-width))+rnd(.5*min(excess,width,r.gssi)))
    agi = other+ss
    # p7 standard worksheet and itemized lines 4-5, interest, charity and 2441-M
    scale = 2 if j or h else 1
    std = min(scale*[4830,5090,5540][y],max(scale*[2140,2260,2460][y],rnd(.2*max(0,agi))))
    item = min(5000*(1+j),f.paid)+min(5000 if r.mstat==6 else 10000,r.proptax)
    # Form 2 p7 gifts (cash to public charities, Schedule A line 11).
    item += r.mortgage + min(r.charcash,rnd(.6*max(0,agi)))
    n = sum(0<a<13 for a in (r.age1,r.age2,r.age3,r.age4))
    item += max(0,min(r.childcare,[0,2400,3600,4800,4800][n])-rnd(.5*max(0,agi-18000)))
    # p1 lines 16-18 and p8 tax table, p9 line 1 and p1 line 23b
    taxable = max(0,agi-max(std,item)-[2580,2710,2960][y]*(1+j+old+r.depx))
    cuts = [(3100,5500,8400,11400,14600,18800),(3300,5800,8900,12000,15400,19800),
            (3600,6300,9700,13000,16800,21600)][y]
    less = [(0,31,86,170,284,430,599),(0,33,91,180,300,454,603),(0,36,99,196,326,494,656)][y]
    def levy(amount):
        b = sum(amount>cut for cut in cuts)
        rate = [.01,.02,.03,.04,.05,.06,.069 if y==0 else .0675][b]
        return rnd(amount*rate-less[b])

    credit = rnd(.02*max(0,f.gain))
    best = max(0,levy(taxable)-credit)
    if j and not f.initial:
        f.joint = best-refund-rnd(.03*f.eic)
        pairs = []
        # Status 2a, filing separately on one form. Assume equal ownership
        # of investments and housing, with withholding proportional to income.
        incomes = []
        for k,age in enumerate((r.page,r.sage)):
            benefits = shares(r.gssi,r,65 if old else 62)[k]
            business = r.pbusinc-f.half if not k else 0
            own = (r.swages if k else r.pwages)+business+pens[k]+(r.intrec+r.dividends+f.gain)/2
            fed = own+(0 if k else r.pui)+shares(f.ss,r,65 if old else 62)[k]
            own -= max(0,min(pens[k],limit)-2*max(0,fed-threshold))
            if age>=65:
                own -= min(800,r.intrec/2)
            over = max(0,own+benefits/2-16000)
            own += min(.85*benefits,.5*min(benefits,6000,over)+.85*max(0,over-6000))
            incomes.append(max(0,own))
        for children in range(r.depx+1):
            totals = [0,0]
            for k,own in enumerate(incomes):
                exempt = [2580,2710,2960][y]*(1+([r.page,r.sage][k]>=65)+
                                               (children if not k else r.depx-children))
                standard = min([4830,5090,5540][y],max([2140,2260,2460][y],.2*own))
                paid = min(5000,f.paid*own/max(1,sum(incomes)))
                detailed = paid+(item-min(10000,f.paid))/2
                for method,ded in enumerate((standard,detailed)):
                    line18 = levy(max(0,own-exempt-ded))
                    # Form 2 p1 lines 19-20 cap the p9 line 1 credit in
                    # each column. Half of the gain belongs to each spouse.
                    totals[method] += max(0,line18-rnd(.01*max(0,f.gain)))
            pairs.extend(totals)
        f.pair = min(pairs)-refund-rnd(.03*f.eic)
        best = min(best,min(pairs))
    return rnd(best)-refund-rnd(.03*f.eic)


def form(r,f):
    j = r.mstat == 2
    h = r.mstat == 1 and r.depx > 0
    old = (r.page>=65)+(r.sage>=65)
    y = r.year-2021
    if r.state == 27:
        return mt(r,f,y,j,h,old)
    # 1040N line 8 removes Schedule A income tax even above the SALT
    # ceiling. Infer line 5a from v17. An uncapped excess over income
    # tax indicates the sales tax election. Solve capped cases iteratively.
    tax = ne(r,f,y,j,h,old)
    if f.schedule and not f.initial:
        salt = f.schedule-r.mortgage-r.charcash
        cap = (40000 if y==4 else 10000)/(2 if r.mstat==6 else 1)
        if salt < cap and salt-r.proptax > tax+5:
            f.items = rnd(f.schedule)
            tax = ne(r,f,y,j,h,old)
        elif salt >= cap:
            for _ in range(8):
                f.items = rnd(max(0,f.schedule-max(0,tax)))
                new = ne(r,f,y,j,h,old)
                if new == tax:
                    break
                tax = new
    return tax


def federal(r,t):
    # Form 1040 line 7, Schedule D line 21. These rows have no AGI
    # adjustments other than the deductible half of self-employment tax.
    gain = max(r.ltcg+r.stcg,-1500 if r.mstat==6 else -3000)
    half = r.pwages+r.swages+r.pbusinc+r.intrec+r.dividends+gain+r.pensions+r.pui+t.v12-t.v10
    items = min(t.v17,r.mortgage+r.proptax+r.charcash)
    return SimpleNamespace(agi=rnd(t.v10),ss=rnd(t.v12),gain=gain,half=rnd(half),
                           standard=t.v13,items=rnd(items),before=rnd(t.v28+t.v27),
                           # Infer current withholding before refundable credits.
                           paid=max(0,rnd(t.fiitax+t.cares+t.actc+t.v25+
                                          (t.v24 if r.year==2021 and r.mstat!=6 else 0))),
                           care=t.v24,eic=t.v25,stimulus=t.cares,schedule=t.v17,initial=False)


def cases(path):
    raw = path.read_text()
    result = subprocess.check_output(["build/taxsim"],input=raw,text=True)
    for row, output in zip(csv.DictReader(raw.splitlines()),csv.DictReader(result.splitlines()),strict=True):
        r = SimpleNamespace(**{k:float(v) if "." in v else int(v) for k,v in row.items()})
        t = SimpleNamespace(**{k:float(v) for k,v in output.items()})
        assert r.taxsimid == t.taxsimid
        f = federal(r,t)
        first = federal(r,t)
        first.initial = True
        first.paid = max(0,rnd(t.fiitax))
        first.stimulus = 0
        yield r,t,f,form(r,first),form(r,f)


if __name__ == "__main__":
    print("taxsimid,year,state,siitax,srebate,adjusted,first_form,first_delta,form,delta,mt_joint,mt_2a")
    for r,t,f,first,expected in cases(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name("returns.csv")):
        actual = round(t.siitax+t.srebate,2)
        if max(abs(actual-expected),abs(actual-first)) > 5:
            print(r.taxsimid,r.year,r.state,t.siitax,t.srebate,actual,first,round(actual-first,2),
                  expected,round(actual-expected,2),getattr(f,"joint",""),getattr(f,"pair",""),sep=",")
