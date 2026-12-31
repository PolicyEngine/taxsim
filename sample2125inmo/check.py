"""Compare synthetic full-year residents with private pensions.

From the repository root, after tools/build.sh:
    git fetch --depth 1 origin data/forms-text-2021-2025
    python3 sample2125inmo/check.py draw
    python3 sample2125inmo/check.py < sample2125inmo/returns.csv

Use the same header and options for other households. All businesses are
primary Schedule C, otherprop is taxable interest, and homes qualify.
No other adjustments, disabilities, prior-year elections or local taxes.
Delta is TAXSIM plus rebate less form tax. The last column changes just
one rule in the form calculation, leaving the other inputs fixed.
"""
import csv
import io
import random
import re
import subprocess
import sys
from functools import cache
from types import SimpleNamespace


def draw(out):
    rng = random.Random(20270112)
    pick, chance = rng.randint, rng.random
    out.writerow([
        "taxsimid", "year", "state", "mstat", "page", "sage", "depx",
        "age1", "age2", "age3", "age4", "pwages", "swages", "pbusinc",
        "otherprop", "dividends", "ltcg", "stcg", "pensions", "gssi", "ui",
        "rentpaid", "proptax", "mortgage", "charcash", "childcare",
        "opt1", "opt1v", "idtl",
    ])
    for year in range(2021, 2026):
        for state in (15, 26):
            statuses = [6]*4 + [2]*34 + [1]*42
            rng.shuffle(statuses)
            for i, status in enumerate(statuses):
                age = pick(65, 85) if i < 20 else pick(19, 64)
                joint = status == 2
                spouse = min(85, max(19, age + pick(-7, 7))) if joint else 0
                n = rng.choices(range(5), (42, 24, 23, 8, 3))[0] if 23 <= age <= 58 else 0
                kids = sorted([pick(0, min(17, age-18)) or 0.5 for _ in range(n)])
                care = pick(500, 11000) if kids and kids[0]<13 and chance()<.38 else 0
                retired = age >= 65 and chance()<.76
                wages = 0 if retired or chance()<.06 else int(rng.triangular(0, 250000 if chance()<.17 else 125000, 38000))
                second = pick(28, 65)*wages//100 if joint and chance()<.5 else 0
                business = pick(-7000, 30000) if chance()<.15 else 0
                interest = pick(1, 2500) if chance()<.4 else 0
                dividends = pick(1, 5500) if chance()<.22 else 0
                long = pick(-4500, 18000) if chance()<.15 else 0
                short = pick(-3000, 5000) if chance()<.07 else 0
                pension = pick(2500, 55000) if age>=55 and chance()<(.75 if retired else .28) else 0
                ss = pick(11500, 36000) if age>=62 and chance()<(.95 if retired else .42) else 0
                ui = pick(700, 11000) if not retired and chance()<.055 else 0
                rent = pick(5000, 24500) if chance()<(.65 if age<35 else .25) else 0
                prop = 0 if rent else pick(850, 6500)
                mortgage = pick(1500, 19000) if prop and chance()<(.27 if retired else .72) else 0
                gift = pick(50, 4500) if chance()<.37 else 0
                out.writerow([(year-2021)*160 + (state==26)*80+i+1, year, state,
                              status, age, spouse, n, *kids, *([0]*(4-n)), wages-second,
                              second, business, interest, dividends, long, short, pension,
                              ss, ui, rent, prop, mortgage, gift, care, 88, 1, 2])


def whole(x):
    return int(max(x, 0)+.50000001)


@cache
def eic_table(year):
    # Fetch data/forms-text-2021-2025 once before running. Read only
    # the matching Indiana table. Blank columns disappear in PDF text.
    source = "830015173fed10653ceb155c520e713f625122fd"
    path = ("IN/2021/IT-40_Instructions_12-21_.txt" if year==2021
            else "IN/2022/Pub_EIC_12-22_.txt")
    data = subprocess.check_output(["git","show",source+":"+path],text=True)
    table = {}
    for line in data.splitlines():
        fields = re.match(r"^\s*((?:\d+\s+){2,}\d+)",line)
        if not fields:
            continue
        nums = list(map(int,fields[1].split()))
        while len(nums)>=3:
            lo,hi = nums[:2]
            if not 0<hi-lo<=50:
                break
            start = int(lo>=(15950 if year==2021 else 16450))
            start += int(lo>=(42150 if year==2021 else 43500))
            table[lo] = [0]*start+nums[2:5-start]
            nums = nums[5-start:]
    return table


def indiana(r, f, j, old, inv):
    # IT-40 lines 1-8, Schedule 2 lines 1,2,5 and unemployment worksheet lines 3-7
    sep = r.mstat == 6
    home = min(r.rentpaid, 1500 if sep else 3000) + min(r.proptax, 1250 if sep else 2500)
    ui = max(0, r.ui-whole((f.agi-(18000 if j else 0 if sep else 12000))/2))
    # Schedule 3 lines 1-5 and IN-DEP box 6 (first eligible year)
    exempt = 1000*(1+j+old)+2500*r.depx+500*old*(f.agi<(20000 if sep else 40000))
    first = 0
    if r.year >= 2023:
        first = 1500*sum(a==.5 for a in (r.age1,r.age2,r.age3,r.age4))
    rate = [323,323,315,305,300][int(r.year)-2021]
    base = whole(f.agi-home-ui-f.ssagi-exempt-first)
    tax = whole(base*rate/10000)
    f.trace = [base, "", "", first, whole((base+first)*rate/10000)-tax]
    # Schedule 5 Unified Tax Credit for the Elderly, tables A/B
    if old and f.agi<10000:
        tax -= (100 if f.agi<1000 else 50 if f.agi<3000 else 40)+40*(old==2)
    # Schedule 5 EIC. 2021 booklet Worksheet A and 2022 Pub EIC p18 ff.
    if r.year >= 2023:
        return tax-whole(.1*f.eitc)
    newer = r.year==2022
    if not f.eitc or sep or inv>(3800 if newer else 3650):
        return tax
    k = min(2, int(r.depx))
    if not k and not any(25<=a<65 for a in (r.page,r.sage)):
        return tax
    earned = r.pwages+r.swages+r.pbusinc-f.setax/2
    # Worksheet 3 lines 3,12 and Worksheet B lines 6-16.
    modified = f.agi+min(3000,max(0,-r.ltcg-r.stcg))+.75*max(0,-r.pbusinc)
    table = eic_table(r.year)
    def lookup(amount):
        band = whole(amount)//50*50
        return table[band][k] if band<=max(table) else 0
    credit = lookup(earned)
    if modified>earned:
        credit = min(credit,lookup(modified))
    pct = .10 if newer else .09
    return tax-min(max(0,credit-whole(pct*f.v21)),whole(pct*f.eitc))


def chart(x, t):
    # Annual MO tax charts, section A, printed dollar bases
    step = [1088,1121,1207,1273,1313][t]
    bases = [[0,16,38,65,98,136,180,229,283],
             [0,17,39,67,101,140,185,235,291],
             [0,0,24,54,90,132,180,234],
             [0,0,25,57,95,140,191,248],
             [0,0,26,59,98,144,197,256]][t]
    if x < [109,112,1208,1274,1314][t]:
        return 0
    b = min(len(bases)-1, (x-1)//step)
    rate = [540,530,495,480,470][t] if b==len(bases)-1 else 150+50*b
    return whole(bases[b]+(x-step*b)*rate/10000)


def property_credit(r, income, j):
    # MO-PTS lines 9-14 and claim chart, first column, $25 steps
    income -= (2000 if r.rentpaid else 4000)*j
    if max(r.page,r.sage)<65 or income>(27200 if r.rentpaid else 30000):
        return 0
    paid = min(1100, r.proptax+min(750,whole(.2*r.rentpaid)))
    if income<=14300:
        return paid
    amounts = [1078,1069,1059,1049,1039,1028,1016,1005,993,980,968,954,941,
               927,913,898,883,868,852,836,819,802,785,767,749,731,712,693,
               673,653,633,613,591,570,548,526,504,481,457,434,410,385,361,
               335,310,284,258,231,204,177,149,121,95]
    return max(0, amounts[int((income-14301)//300)]-25*int((1100-paid)//25))


def missouri(r, f, j, old, inv):
    t = int(r.year)-2021
    head = r.mstat==1 and r.depx>0
    # MO-A Part 1 lines 17-18, MO-1040 lines 5-7. Split unassigned
    # investment income, benefits and pensions equally when both eligible.
    # 2022-23 line 17 worksheets missing. Assumed 15%, 20% respectively.
    business = whole(r.pbusinc*[.10,.15,.20,.20,.20][t])
    agi = f.agi-business
    if t==4:
        agi -= max(0,r.ltcg+r.stcg)
    pool = agi-r.pwages-r.swages-r.pbusinc+f.setax/2+business
    if r.page>=55>r.sage:
        pool -= r.pensions
    if r.sage<62:
        pool -= f.ssagi
    raw = 100*(r.swages+pool/2)/agi if j and agi>0 else 0
    raw = max(0,min(100,raw))
    # MO-1040 instructions line 7 (2021 p6, 2024-25 p7).
    share = whole(raw)
    # MO-A Part 3 private pensions lines 1-9, Social Security calculation
    limit = 32000 if j else 16000 if r.mstat==6 else 25000
    owners = 1 + (j and r.sage>=55)
    pension = max(0,min(6000*owners,r.pensions)-max(0,agi-f.ssagi-limit))
    ss = max(0,f.ssagi-(max(0,agi-(100000 if j else 85000)) if t<3 else 0))
    # MO-1040 lines 9-13. Federal 1040 line 22 less EIC
    pct = sum(agi<=a for a in (25000,50000,100000,125000))
    # 2021 refundable CTC and care credit go to 1040 line 28 and
    # Schedule 3 line 13g, outside line 22. v28 includes preferential rates.
    nonref = f.ctc+f.cdc if t else max(0,f.ctc-f.v23)
    federal = min(5000*(1+j),whole((f.v28-nonref-f.eitc)*[0,.05,.15,.25,.35][pct]))
    # MO-1040 lines 14-15 and MO-A Part 2 lines 1-10
    standard = ([18800,19400,20800,21900,23625][t] if head else
                (1+j)*[12550,12950,13850,14600,15750][t])
    standard += old*([1350,1400,1500,1550,1600] if r.mstat!=1 else [1700,1750,1850,1950,2000])[t]
    item = 0
    payroll = whole(f.tfica-f.setax/2)
    # MO-1040 lines 25-30 (2021 lines 23-28), MO-WFTC lines 3,6,10
    # MO-PTS line 7 adds back nonbusiness losses used on line 1.
    loss = min(1500 if r.mstat==6 else 3000,max(0,-r.stcg-r.ltcg))
    pts = property_credit(r,max(0,agi+loss)+r.gssi-f.ssagi,j)
    def combined(base, percent):
        spouse = chart(whole(base*percent/100),t)
        primary = chart(whole(base*(100-percent)/100),t)
        credit = 0
        if t>=2 and inv<=[0,0,4049,4300,4400][t] and r.mstat!=6:
            credit = whole(f.eitc*(.1 if t==2 else .2))
        return max(0,primary+spouse-credit)

    for _ in range(10):
        base = whole(agi-pension-ss-federal-max(item,standard)-1400*head)
        tax = combined(base, share)
        if not f.item:
            break
        # MO-A Part 2 line 11 worksheet. Infer Schedule A line 5a
        # from v17 and the known gifts, interest and real estate tax.
        cap = (40000 if t==4 else 10000)/(2 if r.mstat==6 else 1)
        salt = f.item-r.charcash-r.mortgage
        net = max(0,salt-r.proptax)
        if salt>=cap:
            net = cap*tax/(tax+r.proptax) if tax else 0
        elif net>tax+5:  # Schedule A sales tax election
            net = 0
        revised = whole(f.item+payroll-net)
        if revised==item:
            break
        item = revised
    # The December 2021 MO-1040 line 23 omits the $1,400 listed
    # in the 2022 reference guide for line 15. Preserve both readings.
    # RSMo 143.161.2 as quoted in tests/cases/mo-head-1400-2018-21.csv.
    if t==0 and head:
        printed_base = whole(agi-pension-ss-federal-max(item,standard))
        f.printed = combined(printed_base, share)-pts
    f.trace = [base,round(raw,5),share,"",combined(base, raw)-tax]
    return tax-pts


def rows(data):
    for row in csv.DictReader(io.StringIO(data)):
        yield SimpleNamespace(**{k.strip():float(v) for k,v in row.items()})


def compare(data,out):
    result = subprocess.check_output(["build/taxsim"],text=True,input=data)
    out.writerow(["taxsimid","year","state","taxsim","printed","printed_delta",
                  "with_exemption","delta","srebate",
                  "taxable_with_exemption","spouse_pct","line7S","first_year_extra",
                  "tax_change_without_extra_or_with_unrounded_share"])
    for r,f in zip(rows(data),rows(result),strict=True):
        assert r.taxsimid==f.taxsimid
        f.agi,f.ssagi,f.item = f.v10,f.v12,f.v17
        f.ctc,f.cdc,f.eitc = f.v22,f.v24,f.v25
        # Employee plus SE minus employer share. Additional Medicare
        # has no employer match (MO-A Part 2, lines 4-7).
        f.setax = max(0,2*f.tfica-f.fica-f.addmed)
        method = indiana if r.state==15 else missouri
        inv = r.otherprop+r.dividends+max(0,r.ltcg+r.stcg)
        form = method(r,f,r.mstat==2,(r.page>=65)+(r.sage>=65),inv)
        tax = round(f.siitax+f.srebate,2)
        printed = getattr(f,"printed",form)
        if max(abs(tax-form),abs(tax-printed))>5:
            out.writerow([int(r.taxsimid),int(r.year),int(r.state),tax,
                          printed,round(tax-printed,2),form,
                          round(tax-form,2),f.srebate,*f.trace])


if __name__=="__main__":
    out = csv.writer(sys.stdout,lineterminator="\n")
    if sys.argv[1:]==["draw"]:
        draw(out)
    else:
        compare(sys.stdin.read(),out)
