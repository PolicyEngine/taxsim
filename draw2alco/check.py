"""Full-year residents. Form references use the forms-text branch, 2021–25."""

from bisect import bisect_left
from math import ceil, floor


def whole(x):
    return floor(x + .5)


def payroll(r):
    # US Schedule SE lines 4a, 7–12 and W-2 boxes 4 and 6
    cap = (142800, 147000, 160200, 168600, 176100)[r.year - 2021]
    wages = sum(whole(min(cap, w) * .062) + whole(w * .0145)
                for w in (r.pwages, r.swages))
    base = whole(r.psemp * .9235)
    se = 0 if base < 400 else (
        whole(min(base, max(0, cap-r.pwages)) * .124) + whole(base * .029)
    )
    return wages, se


def table(income, rate, offset=0):
    # $100 bands. Callers handle the corrected worksheet cutoffs.
    base = income if income >= 100000 else 100 * (income // 100) + 50
    return max(0, whole(base * rate - offset)) if income > 0 else 0


def owners(r):
    # No ownership field. Split when both spouses are at least 55.
    if r.mstat == 2 and not r.first:
        if min(r.page, r.sage) >= 55:
            return [r.page, r.sage]
        return [max(r.page, r.sage)]
    return [r.page]


def childless(r, f, year):
    # US 1040 EIC table, no children, $50 bands. Parameters also in
    # doc/federal-eitc.md rows 2020 and 2022–25. Use both EIC worksheet tests.
    cap, start, married, limit = {
        2020: (538, 8790, 14680, 3650),
        2022: (560, 9160, 15290, 10300),
        2023: (600, 9800, 16370, 11000),
        2024: (632, 10330, 17250, 11600),
        2025: (649, 10620, 17730, 11950),
    }[year]
    if r.mstat == 6 or r.intrec + r.dividends + max(0, r.ltcg+r.stcg) > limit:
        return 0
    wages = r.pwages + r.swages + r.psemp - payroll(r)[1]/2
    begin = married if r.mstat == 2 else start
    mid = lambda x: 50*(x//50) + 25
    return max(0, whole(min(mid(wages)*.0765,
                            cap - .0765*max(0, mid(max(wages, f.v10))-begin))))


def alabama(r, f, kids):
    joint, separate = r.mstat == 2, r.mstat == 6
    head = r.mstat == 1 and bool(kids)
    old = r.year == 2021
    # Form 40 lines 5–10, Part I and Schedule RS II line 10.
    # Taxable defined contribution distributions. RS absent for 2023.
    ages = owners(r)
    exclusion = sum(min(6000, r.pensions/len(ages)) for age in ages
                    if age >= 65 and r.year >= 2023)
    agi = (r.pwages + r.swages + r.psemp + r.intrec + r.dividends +
           r.ltcg + r.stcg + max(0, r.pensions - exclusion))
    # Standard deduction chart p.9, columns joint, separate, family, single.
    col = 0 if joint else 1 if separate else 2 if head else 3
    top = ((7500, 3750, 4700, 2500) if old else (8500, 4250, 5200, 3000))[col]
    bottom = (2000 if old else 2500) * (1 + joint)
    start = (10750 if separate else 23500) if old else (13000 if separate else 26000)
    steps = max(0, 1 + (agi-start) // (250 if separate else 500))
    standard = max(bottom, top - steps * (175, 88, 135, 25)[col])
    # Schedule A line 6 takes actual W-2 withholding (8959 lines 5–7, 19–24)
    # plus SE tax paid for prior years. Proxy the latter by this year's SE.
    wages, se = payroll(r)
    item = wages + r.proptax + r.mortgage + r.charcash
    if not r.first:
        item += sum(whole(.009*max(0, w-200000)) for w in (r.pwages, r.swages))
        if not r.no_prior:
            item += se
            if r.revised:
                # Form 8959 lines 8–13. Include the SE component in the
                # prior-payment proxy separately from W-2 withholding.
                threshold = 250000 if joint else 125000 if separate else 200000
                room = max(0, threshold-r.pwages-r.swages)
                item += whole(.009*max(0, whole(.9235*r.psemp)-room))
    # Federal deduction worksheet p.31 (40A p.20), lines 1–6.
    federal = max(0, f.fiitax)
    if old and not r.first:
        # Part I excludes stimulus and refundable care (neither on lines 4a–d).
        federal = max(0, f.fiitax + f.cares + f.v24)
    if old and r.revised and not kids:
        # Form 40 p.31 Part II lines 7, 8b, 14–15. 2020 age test.
        eligible = any(25 <= age < 65 for age in (r.page, r.sage))
        eic = childless(r, f, 2020) if eligible else 0
        federal = max(federal, f.v28 + f.niit - eic)
    if old and kids:
        # 2021 Part II lines 3–15, approximate 2020 credit recomputation.
        child = sum(2000 if a < 17 else 500 for a in kids)
        if not r.first:
            child = max(0, child - 50*max(0, ceil((f.v10-200000*(1+joint))/1000)))
        pct = max(20, 35 - max(0, ceil((f.v10-15000)/2000)))
        care = whole(min(r.childcare, 3000*min(2, sum(a < 13 for a in kids)),
                         r.swages if joint else r.pwages) * pct / 100)
        federal = max(federal, f.v28 + (0 if r.first else f.niit) - child - care - f.v25)
    # Form 40 boxes 1–4, dependent chart p.10 (40A p.8), lines 13–16.
    personal = 3000 if joint or head else 1500
    dep = 1000 if agi <= (20000 if old else 50000) else 500 if agi <= 100000 else 300
    base = max(0, agi - max(item, standard) - federal - personal - dep*r.depx)
    if not r.first:
        # Form 40 p.7 rounds each entry. Table starts with a $0–49 row.
        # Over $100,000 worksheet p.30 lines 2, 4 and 6 (40A p.19).
        base = max(0, whole(agi) - max(item, standard) - whole(federal)
                   - personal - dep*r.depx)
    # Tax rate schedule, single vs joint. Lower brackets 2% and 4%.
    k = 1 + joint
    tax = table(base, .05, 40*k)
    if 0 < base < 3000*k:
        mid = base // 100 * 100 + 50
        tax = whole(.02*mid + .02*max(0, mid-500*k))
    if not r.first:
        if base < 50:
            tax = 0
        elif base >= 100000:
            tax = (4918 if joint else 4958) + whole((base-100000)*.05)
    return tax, (agi, standard, item, federal, personal, dep*r.depx, base)


# DR 0104 state sales tax refund tables following modified AGI lines
# 31, 32, 33, 34, 37. 2023 line 34 is flat.
REFUND = {
    2021: ([44, 88, 139, 193, 246], [37, 49, 56, 68, 74, 117]),
    2022: ([48, 95, 151, 209, 268], [153, 208, 234, 285, 300, 486]),
    2023: ([], [800]),
    2024: ([53, 105, 166, 233, 302], [177, 240, 277, 323, 350, 565]),
    2025: ([52, 105, 168, 233, 299], [19, 25, 29, 35, 37, 59]),
}


def children(r, f, kids):
    y = r.year
    joint = r.mstat == 2
    young = sum(a < 6 for a in kids)
    older = sum(6 <= a < 17 for a in kids)
    if y == 2021:
        return 0
    # DR 0104CN applicable percentage or child credit table.
    agi = f.v10 - 10000*joint
    tier = bisect_left([26000, 51000, 77000] if y == 2025 else [25000, 50000, 75000], agi)
    if y <= 2023:
        # CN B–E lines 3–24 (2022), 3–22 (2023), under-six children only.
        limited = min(2000*young, max(0, f.v28 - f.v24))
        wages, se = payroll(r)
        earned = r.pwages + r.swages + r.psemp - whole(se/2)
        extra = max(0, whole((earned-2500)*.15))
        if young >= 3:
            extra = max(extra, wages + whole(se/2) - f.v25)
        extra = min(extra, 2000*young-limited, young*(1500 if y == 2022 else 1600))
        return whole((limited + extra)*(.6, .3, .1, 0)[tier])
    credit = young * (1200, 600, 200, 0)[tier]
    # CN family affordability tables for ages 0–5 and 6–16.
    band = max(0, ceil((agi - 15000 - 1000*(joint and y == 2025))/5000))
    if band <= 14:
        if y == 2024:
            credit += young*(3200-220*band) + older*(2400-165*band)
        else:
            amounts = (2455, 2286, 2117, 1949, 1780, 1611, 1442, 1274,
                       1105, 936, 767, 598, 430, 261, 92)
            credit += young*(3273-225*band) + older*amounts[band]
    return credit


def standard(r, f):
    # US 1040 line 12 standard deduction charts, age additions included.
    # v13 is zero on some earlier itemized returns.
    if r.mstat == 6:
        return 0  # spouse assumed to itemize too
    if f.v13:
        return f.v13
    i = r.year-2021
    single = (12550, 12950, 13850, 14600, 15750)[i]
    seniors = (r.page >= 65) + (r.sage >= 65)
    if r.mstat == 2:
        return single*2 + seniors*(1350, 1400, 1500, 1550, 1600)[i]
    base = (18800, 19400, 20800, 21900, 23625)[i] if r.depx else single
    return base + seniors*(1700, 1750, 1850, 1950, 2000)[i]


def colorado(r, f, kids):
    y = r.year
    joint = r.mstat == 2
    # DR 0104 lines 1–2, AD pension/social security and charitable lines.
    pension = 0
    ages = owners(r)
    for age in ages:
        cap = 24000 if age >= 65 else 20000 if age >= 55 else 0
        full = (y >= 2022 and age >= 65) or (
            y == 2025 and age >= 55 and f.v10 <= 75000 + 20000*joint
        )
        pension += max(f.v12/len(ages) if full else 0,
                       min(cap, (f.v12+r.pensions)/len(ages)))
    gifts = 0 if f.v17 else max(0, r.charcash-500)
    add = max(0, f.v17 - r.proptax - r.mortgage - r.charcash)
    if not r.first:
        # DR 0104 line 2 worksheet (2021 a–d). Sales tax is excluded.
        add = min(add, max(0, f.v17-standard(r, f)))
    base = max(0, f.v18 + add - pension - gifts)
    gross = table(base, {2021: .045, 2024: .0425}.get(y, .044))
    # CR COEITC line 4 (2021), 5 thereafter. DR 0347 lines 7–12.
    earned = whole(f.v25 * {2021: .1, 2022: .2}.get(y, .5))
    # DR 0104CR line 9, certain under-25 filers. Assume nonstudents.
    if (r.revised and y >= 2022 and not kids and not f.v25
            and 19 <= max(r.page, r.sage) < 25):
        earned = whole(childless(r, f, y) * (.2 if y == 2022 else .5))
    care = whole(.5*f.v24) if f.v10 <= 60000 else 0
    if not f.v24 and f.v10 <= 25000:
        cost = r.childcare
        if r.revised:
            # DR 0347 lines 2e–g, 3, 10–12
            cost = max(0, min(cost, r.pwages+r.psemp-payroll(r)[1]/2,
                              r.swages if joint else cost))
        care = min(whole(.25*cost), 500*min(2, sum(a < 13 for a in kids)))
    child = children(r, f, kids)
    # CR senior housing tables 2022 line 11, 2024 lines 20–21.
    # No exemption or special grant unless testing the initial assumptions.
    housing = 0
    if max(r.page, r.sage) >= 65 and (r.rentpaid or not r.first) and y in (2022, 2024):
        step = max(0, (f.v10-25000)//500)
        housing = max(0, 1000-10*step if y == 2022 else 800-(4 if joint else 8)*step)
        if r.mstat == 6:
            housing //= 2
    tiers, amounts = REFUND[y]
    refund = amounts[bisect_left(tiers, (f.v10+r.gssi-f.v12)/1000)] * (1+joint)
    # DR 0104 2021 p.8 line 32, 2024 line 35. No withholding refund
    # or required filing assumed for the two-young-spouse and single cases.
    if r.revised and max(r.page, r.sage) == 18 and f.v10 < standard(r, f) and not r.psemp:
        refund = 0
    if not r.first:
        rate = {2021: .045, 2024: .0425}.get(y, .044)
        # Schedule A line 5a election isn't in idtl=2. If the residual
        # deduction exceeds even net income tax WITH the addback, infer
        # sales tax. Exclude the separate cash payment from this test.
        residual = f.v17 - r.proptax - r.mortgage - r.charcash
        upper = base*rate - earned - care - child - housing - refund
        if add and residual > upper + 1:
            add = 0
        if r.revised:
            # DR 0104 line 2. Uncapped taxes must match the iterated
            # income tax payment if Schedule A used income tax.
            salt = residual + r.proptax
            ceiling = (40000 if y == 2025 else 10000)/(2 if r.mstat == 6 else 1)
            if add and salt < ceiling and abs(residual-upper) > 1:
                add = 0
            # DR 0104 line 4, 2022 book pp.5–6, 2023 p.6, 2024–25 pp.8–9.
            if y == 2022 and f.v10 > 400000:
                add += max(0, f.v17 - 30000*(1+joint))
            if y >= 2023 and f.v10 > 300000:
                add = max(add, (f.v17 or f.v13) - 12000 - 4000*joint)
        base = max(0, whole(f.v18) + whole(add) - whole(pension) - gifts)
        # DR 0104 income tax table ends at $50,000.
        gross = whole(base*rate) if base >= 50000 else table(base, rate)
    return gross-earned-care-child-housing-refund, (
        base, gross, earned, care, child, housing, refund, add, pension, gifts
    )
