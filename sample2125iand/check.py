"""Synthetic returns and independent state worksheets. Run from repository root."""
import csv
import io
import random
import subprocess
import sys
from bisect import bisect_right
from functools import cache
from types import SimpleNamespace


def draw():
    rng = random.Random(20270113)
    pick = rng.randint

    def chance(p):
        return rng.random() < p

    def amount(p, low, high):
        return pick(low, high) if chance(p) else 0

    for year in range(2021, 2026):
        for state in (16, 35):
            slots = list(range(80))
            rng.shuffle(slots)
            for i, slot in enumerate(slots):
                status = 6 if slot < 4 else 2 if slot < 40 else 1
                joint = status == 2
                age = pick(65, 85) if i < 20 else pick(19, 64)
                spouse = min(85, max(19, age + pick(-6, 6))) if joint else 0
                kids = []
                if chance(.04 if age >= 60 else .56 if joint else .35):
                    kids = [pick(0, min(17, age - 18)) or .5
                            for _ in range(rng.choice([1, 1, 1, 2, 2, 3, 4]))]
                care = amount(.42, 500, 12500) if any(k < 13 for k in kids) else 0
                kids.extend([0] * (4 - len(kids)))
                dual = joint and slot % 2 == 0
                w = int(rng.triangular(1000, 125000, 39000)) if chance(.88) else pick(120001, 250000)
                if not dual and chance(.82 if age >= 65 else .09):
                    w = 0
                sw = int(w * rng.uniform(.2, .65)) if dual else 0
                owner = chance(.76 if age > 40 else .43)
                business = amount(.15, 500, 38000)
                if chance(.19):
                    business = -business // 3
                yield {
                    "taxsimid": (year-2021)*160+(80 if state == 35 else 0)+i+1,
                    "year": year, "state": state, "mstat": status, "page": age, "sage": spouse,
                    "depx": sum(k > 0 for k in kids), "age1": kids[0], "age2": kids[1],
                    "age3": kids[2], "age4": kids[3], "pwages": w-sw, "swages": sw,
                    "pbusinc": business, "intrec": amount(.56, 1, 2300),
                    "dividends": amount(.28, 15, 5300), "ltcg": amount(.19, 100, 18500),
                    "stcg": amount(.09, -3000, 5500),
                    "pensions": amount(.62 if age >= 65 else .18, 2500, 55000) if age >= 55 else 0,
                    "gssi": amount(.91 if age >= 65 else .27, 8500, 39800) if age >= 62 else 0,
                    "pui": amount(.055, 500, 11000), "rentpaid": 0 if owner else pick(4800, 26000),
                    "proptax": pick(800, 9100) if owner else 0,
                    "mortgage": amount(.68, 1200, 20500) if owner else 0,
                    "charcash": amount(.44, 25, 3500), "childcare": care,
                    "opt1": 88, "opt1v": 1, "idtl": 2,
                }


def whole(x):
    return int(max(0, x) + .500000001)


def schedule(x, cuts, rates):
    return sum(max(0, min(x, end) - start) * rate
               for start, end, rate in zip([0, *cuts], [*cuts, x], rates)) / 10000


# ND-1 Tax Rate Schedules, booklets pp. 32, 32, 28, 27 (S, J, MFS, H).
ND = {
    2021: [(40525,98100,204675,445000), (67700,163550,249150,445000),
           (33850,81775,124575,222500), (54300,140200,226950,445000)],
    2022: [(41775,101050,210825,458350), (69700,168450,256650,458350),
           (34850,84225,128325,229175), (55900,144400,233750,458350)],
    2023: [(44725,225975), (74750,275100), (37375,137550), (59950,250550)],
    2025: [(48475,244825), (80975,298075), (40475,149025), (64950,271450)],
}
# Marriage Penalty Credit Worksheet, ND-1 line 22, steps 2, 5, 6, 13.
MARRIAGE = {2021:(67812,39830,12550,201), 2022:(69812,40979,12950,208),
            2023:(74862,43980,13850,287), 2025:(81036,47550,15750,312)}


@cache
def nd_table(year):
    """Read the ND-1 tax table from the pinned booklet without checking it out."""
    commit = "830015173fed10653ceb155c520e713f625122fd"
    path = f"ND/{year}/{year}-individual-income-tax-booklet.txt"
    text = subprocess.check_output(["git", "show", f"{commit}:{path}"], text=True)
    rows = {}
    for line in text.splitlines():
        cells = line.replace(",", "").split()
        for index in range(len(cells)-5):
            group = cells[index:index+6]
            if all(cell.isdigit() for cell in group):
                low, high, *values = map(int, group)
                if high-low in (25,50) and low%25 == 0 and max(values) <= high*.03+1:
                    rows[low] = values
    if year in (2021,2022):
        # First tax table page, two column-major pairs in both booklets.
        for low in (825,850,2125,2150):
            rows[low] = [9 if low < 1000 else 24]*4
    if year == 2023:
        # These two pairs read down the columns in the text extraction.
        for low, separate_tax in [(38650,25),(38700,26),(41250,76),(41300,77)]:
            rows[low] = [0,0,separate_tax,0]
    start = {2021:25,2022:25,2023:37350,2025:40450}[year]
    assert all(low in rows for low in range(start,100000,50 if year>=2023 else 25)
               if low < 3000 or low%50 == 0)
    return rows


def dakota(r, f, revised):
    y = r.year
    if y not in ND:
        return None, {}
    col = 1 if r.mstat == 2 else 2 if r.mstat == 6 else 3 if r.depx else 0
    # ND-1 lines 1b, 7 (6 from 2023, worksheet 1-8), 13, 15, 18.
    gain = whole(.4 * min(r.ltcg, r.ltcg + r.stcg))
    x = max(0, f.taxable - gain - whole(.4*r.dividends) - f.ss)
    rates = [110,204,227,264,290] if y < 2023 else [0,195,250]

    def tax(base, status):
        return whole(schedule(base, ND[y][status], rates))

    # ND-1 line 19/20, $50 table bands below $100,000. Finer bands at
    # the bottom in 2021-22 cannot survive the line 20 credit.
    gross = tax(x//50*50+25 if x < 100000 else x, col)
    if revised and x < 100000:
        width = 25 if x < 3000 else 50
        start = {2021:25,2022:25,2023:37350,2025:40450}[y]
        gross = nd_table(y)[x//width*width][col] if x >= start else 0
    credit = 0
    gate, threshold, deduction, limit = MARRIAGE[y]
    # ND-1 p. 15, line 22: subtract line 15 again in qualified income.
    # Split pensions equally when both spouses are at least 55.
    other = r.pensions/2 if revised and r.sage >= 55 else 0
    retirement = r.pensions if revised else r.pensions+f.ss
    lower = min(r.pwages + r.pbusinc - f.sehalf + retirement - other, r.swages+other)
    if col == 1 and x > gate and lower > threshold:
        split = lower - deduction
        credit = min(limit, max(0, tax(x,1) - tax(split,0) - tax(x-split,0)))
    relief = 350*(1+(col == 1)) if y <= 2022 else 0  # ND-1 line 20
    return max(0, gross-credit-relief), {
        "base": x, "gross": gross, "marriage": credit, "relief": relief,
        "lower": lower, "step": gross-tax(x,col),
    }


def care_base(r, f):
    # IA 1040 line 24 (old 60), federal 2441 lines 3-9c BEFORE line 10.
    # v24 is the allowed credit. 2021 uses refundable line 10 instead.
    if r.year == 2021 or r.mstat == 6 or not r.childcare:
        return f.care
    count = sum(0 < age < 13 for age in (r.age1,r.age2,r.age3,r.age4))
    earned = r.pwages+r.pbusinc-f.sehalf
    if r.mstat == 2:
        earned = min(earned,r.swages)
    expenses = min(r.childcare, earned, min(2,count)*3000)
    pct = max(20,35-max(0,(f.agi-15000+1999)//2000))
    return whole(expenses*pct/100)


def old_rate(x, unit):
    # 2021 Individual Income Tax Report Table 1. Continuous approximation.
    return whole(schedule(x, [unit*k for k in (1,2,4,9,15,20,30,45)],
                          [33,67,225,414,563,596,625,744,853]))


def minimum(x, taxes, status):
    # IA 1040 line 41, IA 6251 line 31 missing. Sensitivity calculation
    # only, using parameters in 16ia.for:57-61 and amt_ia:4-14.
    exempt, gate = {1:(26000,112500), 2:(35000,150000), 6:(17500,75000)}[status]
    base = x+taxes
    return whole(.064*(base-max(0,exempt-.25*max(0,base-gate))))


def separate(r, f, net, pension, standard, items, sales, federal, qbi, unit):
    # IA status 3. Lines 2-3, 6, 9 and 21: jointly owned investments,
    # pension split equally when both eligible. Primary owns the business
    # and receives all pui (line 12, 2021 Expanded Instructions p. 21).
    shared = net-r.pwages-r.swages-r.pbusinc+f.sehalf-r.pui
    if r.sage < 55:
        shared -= r.pensions-pension
    spouse = r.swages+shared/2
    if spouse <= 0 or net <= spouse:
        return None
    # Schedule A lines 22-26 prorate items to nearest tenth percent.
    # Assume payments proportional to net income on line 31.
    fraction = (net-spouse)/net
    share = whole(1000*fraction)/1000
    itemize = items > 2*standard
    bills = []
    first_items = whole(items*share)
    first_paid = whole(federal*fraction)
    primary = whole(net-spouse)
    for inc, part, costs, paid, age, business in (
            (primary,share,first_items,first_paid,r.page,qbi),
            (net-primary,1-share,items-first_items,federal-first_paid,r.sage,0)):
        deduction = costs if itemize else standard
        base = max(0,inc-deduction-paid-business)
        regular = old_rate(base,unit)-40-20*(age>=65)
        floor = minimum(base,whole((r.proptax+sales)*part) if itemize else 0,6)
        bills.append((regular,floor,base))
    # Step 3: assign each dependent once.
    total = min(sum(max(floor,reg-40*n) for (reg,floor,_),n in zip(bills,(k,r.depx-k)))
                for k in range(r.depx+1))
    return total, bills[0][2], bills[1][2]


def iowa(r, f, revised, sales=0):
    y = r.year
    joint = r.mstat == 2
    single = r.mstat == 1 and not r.depx
    senior = max(r.page, r.sage) >= 65
    # Step 3, IA 1040. All sampled pensions qualify for age relief.
    exemptions = 40*(1 + int(joint or (r.mstat == 1 and r.depx > 0)) + r.depx)
    exemptions += 20*((r.page >= 65)+(r.sage >= 65))
    pension = r.pensions if r.page >= 55 else 0  # line 21 / Schedule 1 line 7
    if y <= 2022:
        pension = min(pension, 12000 if joint else 6000)
        net = f.agi - f.ss - pension  # line 26
        # Step 4 reportable Social Security worksheet lines 2, 10-13.
        threshold = 32000 if joint else 0 if r.mstat == 6 else 25000
        report = whole(.5*min(r.gssi, f.agi-f.ss+r.gssi/2-threshold))
        income = net+pension+report
        # Lines 27-35. Estimate net federal payments by same-year liability.
        federal = f.payments if revised else f.federal
        qbi = whole(f.qbi*(.5 if y == 2021 else .75))
        standard = (2130,5240) if y == 2021 else (2210,5450)  # line 37
        items = r.proptax+r.mortgage+r.charcash+sales
        deduction = max(standard[int(joint or (r.mstat == 1 and r.depx > 0))], items)
        x = max(0, net-federal-qbi-deduction)
        # 2021 Individual Income Tax Report Table 1. 2022 scale provisional,
        # matches 16ia.for:844-846. Actual line 39 tax tables absent.
        unit = 1676 if y == 2021 else 1743
        gross = old_rate(x,unit)
    else:
        # IA 1040 lines 1-4 and Schedule 1 lines 5 and 7.
        x = max(0, f.taxable-f.ss-pension)
        net = x
        income = x+f.agi-f.taxable  # 41-145 and 41-146, line 1
        # 41-026 worksheets pp. 1-2 (2023 filed in IA/2022), 2025 line 5.
        unit = (6000 if y == 2023 else 6210)*(1+joint)
        cuts = [unit,5*unit] + ([unit*12.5] if y == 2023 else [])
        gross = whole(schedule(x, cuts, [440,482,570,600]) if y < 2025 else .038*x)
    # Single reduction after exemptions, otherwise alternate tax before them.
    # Expanded Instructions line 39 / line 5, 41-145 line 4, 41-146 line 5.
    if revised and r.mstat == 6:
        # 41-145: no alternate election without spouse income.
        tax = gross-exemptions
    elif single:
        tax = min(gross-exemptions, income-(24000 if senior else 9000))
    else:
        rate = [.0853,.0853,.06,.057,.043][y-2021]
        alternate = whole((income-(32000 if senior else 13500))*rate)
        tax = min(gross, alternate)-exemptions
    method = "regular" if tax == gross-exemptions else "reduction"
    left = right = None
    if revised and y <= 2022:
        floor = minimum(x,r.proptax+sales if deduction == items else 0,r.mstat)
        if floor > max(0,tax) and income > ((24000 if senior else 9000) if single else (32000 if senior else 13500)):
            tax, method = floor, "minimum proxy"
        if joint:
            split = separate(r,f,net,pension,standard[0],items,sales,federal,qbi,unit)
            if split is not None and split[0] < tax:
                tax, left, right = split
                method = "two columns"
    # Child and Dependent Care Credit worksheet lines 1-3 and EITC lines 61/25.
    band = bisect_right([10000,20000,25000,35000,40000,90000], net)
    care = whole((care_base(r,f) if revised else f.care)*[.75,.65,.55,.5,.4,.3,0][band])
    eitc = whole(.15*f.eic)
    result = max(0,tax)-care-eitc
    if revised and y <= 2022 and not sales:
        # IA Schedule A 4b: infer a federal sales-tax election only when
        # uncapped Schedule A exceeds other items plus modeled income tax.
        residual = f.items-r.mortgage-r.charcash-r.proptax
        if residual > max(0,result)+5 and residual+r.proptax < (5000 if r.mstat==6 else 10000):
            return iowa(r,f,revised,residual)
    return result, {
        "base": x, "gross": gross, "income": income, "exempt": exemptions,
        "care": care, "eitc": eitc, "method": method, "sales": sales,
        "left": left, "right": right,
    }


def emit(rows, stream=sys.stdout):
    rows = list(rows)
    writer = csv.DictWriter(stream, list(dict.fromkeys(k for row in rows for k in row)),
                            lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)


def compare(data):
    output = subprocess.check_output(["build/taxsim"], input=data, text=True)
    for a, b in zip(csv.DictReader(data.splitlines()), csv.DictReader(output.splitlines()), strict=True):
        r = SimpleNamespace(**{k:float(v) if "." in v else int(v) for k,v in a.items()})
        t = SimpleNamespace(**{k:float(v) for k,v in b.items()})
        assert r.taxsimid == t.taxsimid and r.year == t.year and r.state == t.state
        sehalf = r.pwages+r.swages+r.pbusinc+r.intrec+r.dividends+r.pensions+r.pui
        sehalf += max(-1500 if r.mstat == 6 else -3000, r.ltcg+r.stcg)+t.v12-t.v10
        # Proxy for IA lines 27-31 excludes refundable credits and stimulus.
        paid = t.v28+t.niit-t.v22+(t.v23 if r.year == 2021 else -t.v24)
        f = SimpleNamespace(agi=whole(t.v10), taxable=whole(t.v18), ss=whole(t.v12),
                            payments=whole(paid), items=whole(t.v17),
                            sehalf=whole(sehalf), federal=whole(t.fiitax), qbi=whole(t.qbid),
                            care=whole(t.v24), eic=whole(t.v25))
        calculate = iowa if r.state == 16 else dakota
        first, initial = calculate(r,f,False)
        form, work = calculate(r,f,True)
        sim = round(t.siitax+t.srebate,2)
        reasons = []
        if form is None:
            reasons.append("no 2024 schedule")
        elif abs(sim-first)>5 or abs(sim-form)>5:
            if r.state == 35:
                reasons.append("line 22 pension ownership and line 15 subtraction")
            else:
                if r.year <= 2022 and f.payments != f.federal:
                    reasons.append("federal payments")
                if work["method"] in ("two columns","minimum proxy"):
                    reasons.append(work["method"])
                if work["sales"]:
                    reasons.append("sales tax")
                if initial["care"] != work["care"]:
                    reasons.append("2441 before limit")
                if r.mstat == 6 and r.year >= 2023:
                    reasons.append("no spouse income supplied")
                if abs(sim-form)>5 and r.mstat == 2 and r.pui:
                    reasons.append("check pui without sui")
        yield dict(id=r.taxsimid, year=r.year, state=r.state, sim=sim, rebate=t.srebate,
                   form=form, delta=None if form is None else round(sim-form,2),
                   simbase=t.v36, simgross=t.staxbc, first=first,
                   original=None if first is None else round(sim-first,2),
                   paid=f.payments, oldcare=initial.get("care"), reason=" + ".join(reasons), **work)


def verify():
    folder = "sample2125iand/"
    returns = list(draw())
    stream = io.StringIO()
    emit(returns,stream)
    with open(folder+"returns.csv") as file:
        assert file.read() == stream.getvalue()
    rows = list(compare(stream.getvalue()))
    assert len(rows) == len(returns) == 800
    assert all(row["rebate"] == 0 for row in rows)
    for year in range(2021,2026):
        for state in (16,35):
            group = [r for r in returns if r["year"] == year and r["state"] == state]
            assert len(group) == 80
            assert sum(r["page"] >= 65 for r in group) == 20
            assert sum(r["mstat"] == 6 for r in group) == 4
            assert sum(r["swages"] > 0 for r in group) == 18
        scored = [r for r in rows if r["year"] == year and r["form"] is not None]
        print(year,len(scored),*(sum(abs(r[k])<=5 for r in scored) for k in ("original","delta")))
    assert [r["id"] for r in rows if abs(r["delta"] or 0)>5] == [29,52,54]
    saved = io.StringIO()
    emit(rows,saved)
    with open(folder+"differences.csv") as file:
        assert file.read() == saved.getvalue()
    # Only change the header and explicitly specify zero spouse benefits.
    probe = io.StringIO()
    emit((dict(r,sui=0) for r in returns if r["taxsimid"] in (29,52,54)),probe)
    for r in compare(probe.getvalue()):
        print(r["id"],r["sim"],r["form"])
        assert abs(r["delta"])<=5


if __name__ == "__main__":
    if len(sys.argv) == 1:
        emit(draw())
    elif sys.argv[1] == "--verify":
        verify()
    else:
        with open(sys.argv[1]) as file:
            emit(compare(file.read()))
