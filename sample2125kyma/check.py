"""Synthetic full-year residents with private pensions and positive gains."""

import csv
import io
import random
import subprocess
import sys
from types import SimpleNamespace


def sample():
    rng = random.Random(20270102)
    rows = list(draw_rows(rng))
    # Complete the quota across ALL couples, including retired couples.
    candidates = [r for r in rows if r["mstat"] == 2 and r["pwages"] and not r["swages"]]
    needed = 160-sum(bool(r["swages"]) for r in rows)
    for row in rng.sample(candidates,needed):
        row["swages"] = rng.randint(15000,120000)
    return rows


def draw_rows(rng):
    draw = rng.randint

    def chance(p):
        return rng.random() < p

    def wages():
        return draw(15000,120000) if chance(.78) else rng.choice(
            [draw(1,14999),draw(120001,250000)]
        )

    for block in range(10):
        statuses = [2]*32 + [6]*4 + [1]*44
        rng.shuffle(statuses)
        for i, status in enumerate(statuses):
            age = draw(65,85) if i%4 == 0 else draw(19,64)
            joint = status == 2
            spouse = min(85,max(19,age+draw(-6,6))) if joint else 0
            kids = rng.choices([1,2,3,4],[45,35,15,5])[0] if (
                22 <= age <= 60 and chance(.65 if joint else .47)
            ) else 0
            ages = [draw(1,min(17,age-18)) for _ in range(kids)]
            working = chance(.25 if age >= 65 else .92)
            pw = wages() if working else 0
            sw = wages() if joint and working and chance(.5) else 0
            owner = chance(.75 if joint or age >= 55 else .45)
            business = draw(-9000,30000) if chance(.15) else 0
            care = any(a < 13 for a in ages) and pw and (sw or status == 1)
            yield dict(
                taxsimid=80*block+i+1, year=2021+block//2, state=18+4*(block%2),
                mstat=status, page=age, sage=spouse, depx=kids,
                **{f"age{j+1}": a for j,a in enumerate(ages+[0]*(4-kids))},
                pwages=pw, swages=sw, pbusinc=business,
                intrec=draw(1,3000) if chance(.52) else 0,
                dividends=draw(1,6500) if chance(.28) else 0,
                ltcg=draw(1,17500) if chance(.19) else 0,
                stcg=draw(1,4500) if chance(.08) else 0,
                pensions=draw(1000,60000) if age >= 55 and chance(.63) else 0,
                gssi=draw(8000,35000)*(1+joint) if age >= 62 and chance(.86) else 0,
                ui=draw(500,9000) if age < 65 and chance(.07) else 0,
                rentpaid=0 if owner else draw(4800,30000),
                proptax=draw(700,9500) if owner else 0,
                mortgage=draw(1200,19500) if owner and chance(.65) else 0,
                charcash=draw(50,4500) if chance(.41) else 0,
                childcare=draw(600,15000) if care and chance(.55) else 0,
                opt1=88, opt1v=1, idtl=2,
            )


def d(x):
    return int(x+.5)


def kentucky(r, agi, taxable_ss, care, revised=False):
    i = r.year-2021
    # 740 lines 5–9, Schedule M Social Security and line 9 pension exclusion.
    income = agi-taxable_ss-min(31110,r.pensions)
    # 740 line 10 (joint), Schedule A lines 6–7.
    standard = [2690,2770,2980,3160,3270][i]
    if revised and r.mstat == 2 and min(r.page,r.sage) >= 55:
        # Assume equal ownership, each excludes up to 31,110 (M line 9).
        income = agi-taxable_ss-min(62220,r.pensions)
    cash = min(r.charcash,.60*max(0,income)) if revised else r.charcash
    deduction = max(standard,r.mortgage+cash)
    rate = [.05,.05,.045,.04,.04][i]  # 12
    tax = d(max(0,income-deduction)*rate)
    personal = 40*((r.page >= 65)+(r.sage >= 65))  # ITC B lines 1,5
    # ITC C p2, four family columns, 100% through 10%, MGI worksheet.
    size = min(4,1+(r.mstat == 2)+r.depx)
    base = [(12880,4540),(13590,4720),(14580,5140),(15060,5380),(15650,5500)]
    poverty = base[i][0]+(size-1)*base[i][1]
    pct = sum(max(agi,income) <= (poverty*j+50)//100
              for j in (100,104,108,112,116,120,124,127,130,133))
    net = max(0,tax-personal)
    if revised and r.mstat == 2:
        # 740 instructions filing status 2, lines 10–19. Equal shared
        # investments and UI. All business and its adjustment are primary.
        other = r.swages+(r.intrec+r.dividends+r.ltcg+r.stcg+r.ui)/2
        if min(r.page,r.sage) >= 55:
            other += max(0,r.pensions/2-31110)
        if 0 < other < income:
            combined = sum(
                max(0,d(max(0,part-standard)*rate)-40*(age >= 65))
                for part,age in [(income-other,r.page),(other,r.sage)]
            )
            # Proportional itemizing cannot beat joint at these flat rates.
            net = min(net,combined)
    # 740 lines 21 and 24. 2021 2441-K missing, estimate pre-expansion.
    if i == 0 and r.childcare:
        n = sum(0 < a < 13 for a in (r.age1,r.age2,r.age3,r.age4))
        care = min(r.childcare,3000*min(n,2))*max(.2,.35-.01*max(0,(agi-13001)//2000))
    return max(0,net-d(net*pct/10)-d(.2*care))


def massachusetts(r, eitc, revised=False, federal_agi=0, outside=False):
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
    if outside:  # Schedule B instead of Form 1 line 5
        income -= r.intrec
        dividends += r.intrec
    # 11a/b, employee withholding and US Schedule SE lines 4,10–12.
    payroll = min(2000,d(.0765*r.pwages+.153*.9235*max(0,r.pbusinc)))
    payroll += min(2000,d(.0765*r.swages))
    rent = min(d(r.rentpaid/2),(3000 if i < 2 else 4000)//(1+separate))  # 14
    gifts = r.charcash if i >= 2 else 0  # 15, Sch Y 9c
    bank = min(100*(1+joint),r.intrec) if revised and i <= 2 and not outside else 0  # 5b
    if revised:
        gifts = min(gifts,.6*max(0,federal_agi))  # Sch Y 9c, US Schedule A
        # 2021 Schedule Y 9c worksheet, one UI recipient.
        if i == 0 and federal_agi <= 25520+8960*(joint+r.depx):
            gifts += min(10200,r.ui)
    net = max(0,income-bank-payroll-rent-gifts)-exemption
    if revised and separate:  # 2023 instructions p11, B36/D20 worksheet
        net = max(0,net)
    # 19–24 and excess exemptions worksheet, B and D.
    regular = max(0,net+dividends)
    short = max(0,min(r.stcg,net+dividends+r.stcg))
    long = max(0,min(r.ltcg,net+dividends+r.stcg+r.ltcg))
    tax = d(.05*(regular if regular > 24000 else regular//50*50+25)) if regular else 0
    if revised and regular <= 24000:
        # Line 22, 2025 table also used for missing 2021–24 tables.
        tax = 0 if regular < 10 else d(((regular-1)//50*50+25)*.05)
    tax += d(short*(.12 if i < 2 else .085))+d(long*.05)
    # Lines 27 and 29, Massachusetts AGI and limited income worksheets.
    agi = max(0,income)+dividends+r.stcg+r.ltcg
    floor = (16400 if joint else 14400 if head else 8000)+1000*r.depx
    if not separate and agi <= 1.75*floor:
        tax = min(tax,d(.10*max(0,agi-floor)))
    tax -= d(eitc*(.3 if i < 2 else .4))  # 43
    # 44, Schedule CB lines 3–21. No subsidy, valuation below ceiling.
    ceiling = [(62,78,93),(64,80,96),(69,86,103),(72,91,109),(75,94,112)]
    qualifying = agi+r.gssi-extra
    if seniors and not separate and qualifying <= 1000*ceiling[i][2 if joint else int(head)]:
        burden = r.proptax+d(r.rentpaid/4)-d(qualifying*.1)
        tax -= min([1170,1200,2590,2730,2820][i],max(0,burden))
    # 45–46, dependent care or household credit, then child & family.
    ages = [a for a in (r.age1,r.age2,r.age3,r.age4) if a]
    young = sum(a < 13 for a in ages)
    if not separate:
        if i < 2:
            tax -= max(min(r.childcare,240*min(young,2)),180*min(2,sum(a<12 for a in ages)))
        else:
            tax -= young*(310 if i == 2 else 440)
    return tax


def inputs(rows):
    data = io.StringIO()
    writer = csv.DictWriter(data,rows[0].keys(),lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return data.getvalue()


def compare(rows, exe):
    output = subprocess.run([exe],input=inputs(rows),text=True,stdout=subprocess.PIPE,check=True)
    for row,values in zip(rows,csv.DictReader(io.StringIO(output.stdout)),strict=True):
        r = SimpleNamespace(**row)
        f = SimpleNamespace(**{k:float(v) for k,v in values.items()})
        assert (r.taxsimid,r.year,r.state) == (f.taxsimid,f.year,f.state)
        first = (kentucky(r,f.v10,f.v12,f.v24) if r.state == 18
                 else massachusetts(r,f.v25))
        yield r,f,first


def reason(r, f, first, form):
    if abs(round(f.siitax+f.srebate-form,2)) > 5:
        if r.state == 22 and r.intrec and r.charcash and r.year >= 2023:
            return "check gift against bank location"
        return "review"
    if abs(round(f.siitax-form,2)) > 5:
        return "prior-year refund estimate"
    if abs(round(f.siitax-first,2)) > 5:
        if r.state == 18 and r.mstat == 2:
            if r.pensions > 31110 and min(r.page,r.sage) >= 55:
                return "pension ownership and filing choice"
            return "combined return"
        if r.state == 22 and r.year <= 2023 and r.intrec:
            return "bank exemption"
        return "review"
    return ""


def audit(rows, exe):
    for r,f,first in compare(rows,exe):
        if r.state == 18:
            form = kentucky(r,f.v10,f.v12,f.v24,True)
            alternative = ""
        else:
            form = massachusetts(r,f.v25,True,f.v10)
            alternative = massachusetts(r,f.v25,True,f.v10,True)
        comparable = round(f.siitax+f.srebate,2)
        yield dict(
            year=r.year,state=r.state,taxsimid=r.taxsimid,siitax=f.siitax,
            first=first,form=form,rebate=f.srebate,outside_bank=alternative,
            initial_gap=round(f.siitax-first,2),raw_gap=round(f.siitax-form,2),
            form_gap=round(comparable-form,2),
            explanation=reason(r,f,first,form),federal_agi=f.v10,
            taxable_ss=f.v12,federal_care=f.v24,federal_eitc=f.v25,
        )


def summary(records):
    for year,state in sorted({(x["year"],x["state"]) for x in records}):
        group = [x for x in records if (x["year"],x["state"]) == (year,state)]
        out = dict(year=year,state=state,n=len(group))
        for key in ("initial_gap","raw_gap","form_gap"):
            gaps = [abs(x[key]) for x in group]
            out[key+"_over5"] = sum(g > 5 for g in gaps)
            out[key+"_max"] = max(gaps)
        yield out


if __name__ == "__main__":
    rows = sample()
    if len(sys.argv) == 1:
        print(inputs(rows),end="")
    else:
        if "--stdin" in sys.argv:
            rows = [{k:int(v) for k,v in row.items()} for row in csv.DictReader(sys.stdin)]
        results = list(audit(rows,sys.argv[1]))
        if "--detail" in sys.argv:
            results = [x for x in results if any(abs(x[k]) > 5 for k in
                       ("initial_gap","raw_gap","form_gap"))]
        elif "--all" not in sys.argv:
            results = list(summary(results))
        if results:
            print(inputs(results),end="")
