"""Second draw. Adapted from sample2125kyma/check.py at 4b58fdc."""

import csv
import io
import random
import subprocess
import sys
from types import SimpleNamespace


def sample():
    rng = random.Random(20270213)
    draw = rng.randint

    def shuffled(items):
        rng.shuffle(items)
        return items

    def quota(n):
        return shuffled([True]*n + [False]*(5000-n))

    statuses = shuffled([2]*2000 + [6]*333 + [1]*2667)
    bands = shuffled([(1,14999)]*500 + [(15000,250000)]*4000 + [(250001,620000)]*500)
    losses, mixed, large = quota(625), quota(625), quota(1667)
    rows = []
    for i, status in enumerate(statuses):
        age = draw(18,90)
        joint = status == 2
        spouse = min(90,max(18,age+draw(-6,6))) if joint else 0
        kids = rng.choices(range(1,7),[40,30,14,8,5,3])[0] if (
            22 <= age <= 64 and rng.random() < (.65 if joint else .47)
        ) else 0
        ages = [rng.choice([.5,*range(1,min(24,age-18)+1)]) for _ in range(kids)]
        if kids and rng.random() < .25:
            ages[-1] = draw(max(60,age+18),90)
        wages = draw(*bands[i])
        sw = draw(1,wages-1) if joint and wages > 1 and rng.random() < .5 else 0
        business_loss = losses[i] and rng.choice([True,False])
        sources = ['business'] if business_loss else []
        choices = ['ui'] + (['pension'] if age >= 55 else []) + (
            ['ss'] if age >= 62 else []) + ([] if business_loss else ['business'])
        count = 2 if mixed[i] else int(business_loss or rng.random() < (.9 if age >= 55 else .28))
        sources += rng.sample(choices,count-len(sources))
        business = draw(-18000,-1) if business_loss else (
            draw(1,30000) if 'business' in sources else 0)
        short = draw(1,4500) if rng.random() < .08 else 0
        long = draw(1,17500) if rng.random() < .19 else 0
        if losses[i] and not business_loss:
            short, long = rng.sample([0,-draw(1,18000)],2)
        owner = large[i] or rng.random() < (.75 if joint or age >= 55 else .45)
        care = any(a < 13 for a in ages) and (sw or status == 1)
        rows.append(dict(
            taxsimid=i+1, year=2021+i//1000, state=18+4*(i//500%2),
            mstat=status, page=age, sage=spouse, depx=kids,
            **{f"age{j+1}": a for j,a in enumerate(ages+[0]*(6-kids))},
            pwages=wages-sw, swages=sw, pbusinc=business,
            intrec=draw(1,3000) if rng.random() < .52 else 0,
            dividends=draw(1,6500) if rng.random() < .28 else 0,
            ltcg=long, stcg=short,
            pensions=draw(1000,60000) if 'pension' in sources else 0,
            gssi=draw(8000,35000)*(1+joint) if 'ss' in sources else 0,
            ui=draw(500,9000) if 'ui' in sources else 0,
            rentpaid=0 if owner else draw(4800,30000),
            proptax=draw(3500,16500) if large[i] else draw(700,9500) if owner else 0,
            mortgage=draw(36000,49000) if large[i] else (
                draw(1200,19500) if owner and rng.random() < .65 else 0),
            charcash=draw(500,9500) if large[i] else draw(50,4500) if rng.random() < .41 else 0,
            childcare=draw(600,15000) if care and rng.random() < .55 else 0,
            opt1=88, opt1v=1, idtl=2,
        ))
    return rows


def inputs(rows):
    data = io.StringIO()
    writer = csv.DictWriter(data,rows[0].keys(),lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return data.getvalue()


def d(x):
    return int(x+.5)


def ages(r):
    return [getattr(r,f"age{k+1}") for k in range(r.depx)]


def kentucky(r,f,fix):
    i = r.year-2021
    # 740 lines 5–9, Schedule M Social Security and line 9 pension exclusion.
    split = min(r.page,r.sage) >= 55
    income = f.v10-f.v12-min(31110*(1+split),r.pensions)
    standard = [2690,2770,2980,3160,3270][i]  # 10
    cash = min(r.charcash,.60*max(0,income))  # A lines 6–7
    deduction = max(standard,r.mortgage+cash)
    rate = [.05,.05,.045,.04,.04][i]  # 12
    tax = d(max(0,income-deduction)*rate)
    personal = 40*((r.page >= 65)+(r.sage >= 65))  # ITC B lines 1,5
    # ITC C p2 and 740 instructions Family Size, student age test.
    size = min(4,1+(r.mstat == 2)+(sum(a < 24 for a in ages(r)) if fix else r.depx))
    base = [(12880,4540),(13590,4720),(14580,5140),(15060,5380),(15650,5500)]
    poverty = base[i][0]+(size-1)*base[i][1]
    pct = sum(max(f.v10,income) <= (poverty*j+50)//100
              for j in (100,104,108,112,116,120,124,127,130,133))
    net = max(0,tax-personal)
    if r.mstat == 2:
        # 740 status 2, lines 10–19. US Schedule D line 21 loss limit.
        gains = r.ltcg+r.stcg
        other = r.swages+(r.intrec+r.dividends+(max(-3000,gains) if fix else gains)+r.ui)/2
        if split:
            other += max(0,r.pensions/2-31110)
        if 0 < other < income:
            combined = sum(
                max(0,d(max(0,part-standard)*rate)-40*(age >= 65))
                for part,age in [(income-other,r.page),(other,r.sage)]
            )
            net = min(net,combined)
    care = f.v24
    if i == 0 and r.childcare:
        n = sum(a < 13 for a in ages(r)[:6 if fix else 4])
        # 740 line 24, pre-ARP estimate (2441-K absent). US 2441
        # lines 3–6, 8–11: lower earner and pre-credit tax limits.
        expenses = min(r.childcare,3000*min(n,2))
        if fix:
            expenses = min(expenses,max(0,r.pwages+r.pbusinc))
            if r.mstat == 2:
                expenses = min(expenses,r.swages)
        care = expenses*max(.2,.35-.01*max(0,(f.v10-13001)//2000))
        if fix:
            care = min(f.v28,care)
    return max(0,net-d(net*pct/10)-d(.2*care))


def massachusetts(r,f,fix):
    i = r.year-2021
    joint = r.mstat == 2
    separate = r.mstat == 6
    head = r.mstat == 1 and r.depx > 0
    seniors = (r.page >= 65)+(r.sage >= 65)
    # Form 1 lines 2a–d, 3–10. Interest assumed in-state.
    extra = 1000*r.depx+700*seniors
    exemption = (8800 if joint else 6800 if head else 4400)+extra
    income = r.pwages+r.swages+r.pensions+r.intrec+r.pbusinc+r.ui
    dividends = r.dividends
    st, lt = r.stcg, r.ltcg
    if fix:
        # Schedule B 20,30–33. Draw has no opposite gain on a loss row.
        dividends -= min(dividends,2000,max(0,-st-lt))
        st, lt = max(0,st), max(0,lt)
    # 11a/b and US Schedule SE lines 4,10–12.
    payroll = min(2000,d(.0765*r.pwages+.153*.9235*max(0,r.pbusinc)))
    payroll += min(2000,d(.0765*r.swages))
    rent = min(d(r.rentpaid/2),(3000 if i < 2 else 4000)//(1+separate))  # 14
    gifts = min(r.charcash,.6*max(0,f.v10)) if i >= 2 else 0  # 15, Y 9c
    bank = min(100*(1+joint),r.intrec) if i <= 2 else 0  # 5b
    if i == 0 and f.v10 <= 25520+8960*(joint+r.depx):
        gifts += min(10200,r.ui)  # 2021 Y 9c
    net = max(0,income-bank-payroll-rent-gifts)-exemption
    if separate:  # B36/D20 worksheet
        net = max(0,net)
    regular = max(0,net+dividends)
    short = max(0,min(st,net+dividends+st))
    long = max(0,min(lt,net+dividends+st+lt))
    tax = d(.05*regular) if regular > 24000 else (
        0 if regular < 10 else d(((regular-1)//50*50+25)*.05))  # 22
    tax += d(short*(.12 if i < 2 else .085))+d(long*.05)  # 23–24
    agi = max(0,income)+dividends+st+lt  # 27,29
    # CB line 3 worksheet lines 7–11,20 uses B9 before B30/32.
    cb_income = agi+r.dividends-dividends
    if fix and i == 0:
        agi -= gifts  # Line 27 worksheet step 2 includes Y9c (UI).
    floor = (16400 if joint else 14400 if head else 8000)+1000*r.depx
    if not separate and agi <= 1.75*floor:
        tax = min(tax,d(.10*max(0,agi-floor)))
    tax -= d(f.v25*(.3 if i < 2 else .4))  # 43
    # 44, Schedule CB lines 3–21.
    ceiling = [(62,78,93),(64,80,96),(69,86,103),(72,91,109),(75,94,112)]
    qualifying = cb_income+r.gssi-extra
    if seniors and not separate and qualifying <= 1000*ceiling[i][2 if joint else int(head)]:
        burden = r.proptax+d(r.rentpaid/4)-d(qualifying*.1)
        tax -= min([1170,1200,2590,2730,2820][i],max(0,burden))
    # 45–46, dependent care or household credit, then child & family.
    dependents = ages(r)[:6 if fix else 4]
    young = sum(a < 13 for a in dependents)
    older = sum(a >= 65 for a in ages(r)) if fix else 0
    if not separate:
        if i < 2:
            tax -= max(min(r.childcare,240*min(young,2)),
                       180*min(2,older+sum(a < 12 for a in dependents)))
        else:
            tax -= (young+older)*(310 if i == 2 else 440)
    return tax


def audit(rows):
    output = subprocess.run(["build/taxsim"],input=inputs(rows),text=True,
                            stdout=subprocess.PIPE,check=True)
    for row,values in zip(rows,csv.DictReader(io.StringIO(output.stdout)),strict=True):
        r = SimpleNamespace(**row)
        f = SimpleNamespace(**{k:float(v) for k,v in values.items()})
        assert (r.taxsimid,r.year,r.state) == (f.taxsimid,f.year,f.state)
        calc = kentucky if r.state == 18 else massachusetts
        first, form = calc(r,f,False), calc(r,f,True)
        comparable = round(f.siitax+f.srebate,2)
        yield dict(year=r.year,state=r.state,taxsimid=r.taxsimid,siitax=f.siitax,
                   rebate=f.srebate,first=first,form=form,
                   initial_gap=round(comparable-first,2),form_gap=round(comparable-form,2),
                   agi=f.v10,ss=f.v12,care=f.v24,eitc=f.v25)


if __name__ == "__main__":
    rows = sample()
    print(inputs(list(audit(rows)) if "--all" in sys.argv else rows),end="")
