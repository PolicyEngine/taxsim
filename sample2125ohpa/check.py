"""Full-year residents. Run from repository root. Default stdout is TAXSIM input."""

import csv
import io
import math
import random
import subprocess
import sys
from bisect import bisect_left
from pathlib import Path
from types import SimpleNamespace


def households(initial=False):
    rng = random.Random(20270105)
    integer = rng.randint

    def maybe(p, lo, hi):
        return integer(lo, hi) if rng.random() < p else 0

    for i in range(800):
        year, pos = divmod(i, 160)
        status = 6 if i % 20 == 0 else 2 if i % 2 else 1
        senior = i % 4 == (i // 4) % 4
        age = integer(65, 85) if senior else integer(19, 64)
        spouse = max(19, min(85, age + integer(-6, 6))) if status == 2 else 0
        n = rng.choices(range(5), [57, 19, 16, 6, 2])[0] if 23 <= age <= 58 else 0
        kids = sorted(integer(0, min(17, age - 19)) for _ in range(n))
        if not initial:
            # src/taxsim.for:238 tests positive ages. Zero denotes missing.
            kids = [age or .5 for age in kids]
        wages = rng.choices(
            [0, integer(1, 14999), integer(15000, 120000), integer(120001, 250000)],
            [60, 15, 21, 4] if senior else [4, 10, 72, 14],
        )[0]
        second = int(wages * rng.uniform(.2, .65)) if i % 4 == 1 else 0
        owner = rng.random() < (.8 if senior else .6)
        yield dict(
            taxsimid=i + 1, year=2021 + year, state=36 if pos < 80 else 39,
            mstat=status, page=age, sage=spouse, depx=n,
            **dict(zip(("age1", "age2", "age3", "age4"), kids + [0] * 4)),
            pwages=wages - second, swages=second, psemp=maybe(.16, -8000, 32000),
            intrec=maybe(.55, 1, 2200), dividends=maybe(.28, 1, 6000),
            ltcg=maybe(.17, 1, 18000), stcg=maybe(.08, 1, 3000),
            pensions=maybe(.69 if senior else .32, 1500, 58000) if age >= 60 else 0,
            gssi=maybe(.95, 9000, 41000) if senior else 0,
            ui=maybe(.06, 500, 12000) if not senior else 0,
            rentpaid=0 if owner else integer(4800, 30000),
            proptax=integer(800, 9500) if owner else 0,
            mortgage=maybe(.68, 1800, 18000) if owner else 0,
            charcash=maybe(.48, 50, 6000),
            childcare=maybe(.4, 600, 14000) if kids and kids[0] < 13 else 0,
            opt1=88, opt1v=1, idtl=2,
        )


def inputs(rows):
    stream = io.StringIO()
    writer = csv.DictWriter(stream, rows[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return stream.getvalue()


def dollar(x):
    return math.floor(x + .500000001)


# IT 1040 line 8a, annual tax schedules (2024 booklet p.18).
# Missing 2025 instructions: use 2024 as an explicit baseline.
RATES = {
    2021: [(25000, 346.16, 2765), (44250, 878.42, 3226),
           (88450, 2304.31, 3688), (110650, 3123.05, 3990)],
    2022: [(26050, 360.69, 2765), (46100, 915.07, 3226),
           (92150, 2400.64, 3688), (115300, 3254.41, 3990)],
    2023: [(26050, 360.69, 2750), (100000, 2394.32, 3688),
           (115300, 2958.58, 3750)],
    2024: [(26050, 360.69, 2750), (100000, 2394.32, 3500)],
}


def ohio(r, f, mode):
    # IT 1040 lines 1-7, Adjustments (2025 lines 13,16), IT BUS 10-15.
    # All profits below even the MFS cap.
    magi = f.agi - f.taxable_ss
    count = 1 + (r.mstat == 2) + r.depx
    exemption = count * [2400, 2150, 1900][bisect_left([40000, 80000], magi)]
    net = magi - exemption  # MAGI less exemptions worksheet line 5
    base = max(0, net - max(0, r.psemp))
    tax = 0
    for floor, start, rate in RATES[min(r.year, 2024)]:
        if base > floor:
            tax = dollar(start + (base - floor) * rate / 100000)
    # Diagnostic only, NOT independent evidence of 2025 law. IT 1040
    # line 8a points outside the bundle. src/36oh.for:542, tab24.
    if mode == "aligned" and r.year == 2025 and base > 26050:
        tax = dollar(base * .0275 - 374.37 if base <= 100000
                     else base * .03125 - 730.68)
    # Schedule of Credits lines 2,4 and Table 2 (2024 pp.28,44)
    retirement = senior = 0
    if net < 100000:
        retirement = [0, 25, 50, 80, 130, 200][
            bisect_left([500, 1500, 3000, 5000, 8000], r.pensions)
        ]
        senior = 50 * (max(r.page, r.sage) >= 65)
    # Line 6 worksheet (2024 p.45), 2021 refundable federal line 10.
    care = f.care_full if magi < 20000 else dollar(f.care / 4) if magi < 40000 else 0
    relief = count * 20 if net < 30000 else 0  # line 9
    balance = max(0, tax - retirement - senior - care - relief)
    # Lines 11-13 (2024 pp.29-30). Pension and UI belong to primary.
    joint = 0
    split = r.pensions / 2 if mode in ("owners", "aligned") and r.sage >= 55 else 0
    if r.mstat == 2 and min(r.pwages + r.pensions - split + r.ui, r.swages + split) >= 500:
        pct = [20, 15, 10, 5][bisect_left([25000, 50000, 75000], net)]
        joint = min(650, dollar(balance * pct / 100))
    earned = dollar(.30 * f.eic)
    return max(0, balance - joint - earned), locals()


def pennsylvania(r, f, mode):
    # PA-40 lines 1-12, instructions pp.9-20. No cross-class loss offsets.
    base = (r.pwages + r.swages + r.intrec + r.dividends
            + max(0, r.psemp) + max(0, r.ltcg + r.stcg))
    if mode in ("owners", "aligned") and 55 <= r.sage < 60:
        # Alternative pension owner and early distribution, patax 73-76.
        base += r.pensions / 2
    tax = dollar(.0307 * base)
    # PA-40 SP III line 11, IV tables 1-2. MFS spouse has zero income.
    # SP line 10 (2025 p.38) lists supplemental unemployment benefits
    # from cafeteria plans, not ordinary unemployment compensation.
    ceiling = (6500 if r.mstat == 1 else 13000) + 9500 * r.depx
    eligibility = base + (r.ui if mode == "initial" else 0)
    steps = min(10, max(0, math.ceil((eligibility - ceiling) / 250)))
    forgiveness = dollar(tax * (10 - steps) / 10)
    # PA-40 line 23, Schedule DC (2025 line 2, federal 2441 9a).
    # Earlier DC schedules absent. Provisionally use same fraction from 2022.
    care = f.care_full if r.year >= 2022 else 0
    if mode != "initial":
        # DC instructions p.1 require receipt of federal credit. Prior
        # percentages quoted in doc/state-medical-rules.md:35.
        if not f.care:
            care = 0
        elif r.year == 2022:
            care = dollar(.30 * care)
    # Diagnostic only: patax 213-219. Missing from supplied 2025 PA-40IN.
    earned = dollar(.10 * f.eic) if mode == "aligned" and r.year == 2025 else 0
    return tax - forgiveness - care - earned, locals()


def federal(r, out):
    agi = float(out["v10"])
    care = float(out["v24"])
    full = care
    if r.year >= 2022 and r.childcare and r.mstat != 6:
        # Form 2441 lines 3-9a, before the limit (not in idtl=2).
        children = sum(getattr(r, f"age{k+1}") < 13 for k in range(r.depx))
        own = r.pwages + r.psemp - max(0, r.psemp) * .9235 * .0765
        costs = min(r.childcare, 3000 * min(2, children), max(0, own))
        if r.mstat == 2:
            costs = min(costs, r.swages)
        pct = max(20, 35 - max(0, math.ceil((agi - 15000) / 2000)))
        full = dollar(costs * pct / 100)
    return SimpleNamespace(agi=dollar(agi), taxable_ss=dollar(float(out["v12"])),
                           care=dollar(care), care_full=dollar(full),
                           eic=dollar(float(out["v25"])))


def compare(rows, initial=False):
    run = subprocess.run(["build/taxsim"], input=inputs(rows), text=True,
                         capture_output=True, check=True)
    results = csv.DictReader(io.StringIO(run.stdout))
    for row, out in zip(rows, results, strict=True):
        r = SimpleNamespace(**row)
        assert r.taxsimid == float(out["taxsimid"])
        calc = ohio if r.state == 36 else pennsylvania
        f = federal(r, out)
        form, info = calc(r, f, "initial" if initial else "printed")
        aligned, matched = calc(r, f, "aligned")
        actual = float(out["siitax"])
        yield r, actual, form, aligned, info, matched


def report(rows, first):
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow("id year state initial_sim initial_form sim baseline aligned "
                    "sim_minus_aligned base tax credits aligned_base aligned_tax "
                    "aligned_credits factors owners_only care retirement senior "
                    "exemption_credit joint earned forgiveness".split())
    for before, after in zip(first, compare(rows), strict=True):
        r, actual, form, aligned, info, matched = after
        _, old, estimate, *_ = before
        if max(abs(old-estimate), abs(actual-form), abs(actual-aligned)) <= 5:
            continue
        factors = []
        if old != actual:
            factors.append("infant")
        if r.state == 36:
            if info["tax"] != matched["tax"]:
                factors.append("OH25-rate")
            if info["joint"] == 0 and matched["joint"]:
                factors.append("joint-pension")
        else:
            if info["base"] != matched["base"]:
                factors.append("pension")
            if info["care"] != before[4]["care"]:
                factors.append("DC")
            if matched["earned"]:
                factors.append("PA25-EIC")
            if info["steps"] != before[4]["steps"]:
                factors.append("SP-UI")
            if r.mstat == 6 and abs(actual-aligned) > 5:
                factors.append("SP-spouse")
        calc = ohio if r.state == 36 else pennsylvania
        owners, _ = calc(r, info["f"], "owners")
        breakdown = [matched.get(k, 0) for k in
                     ("care", "retirement", "senior", "relief", "joint", "earned", "forgiveness")]
        writer.writerow([r.taxsimid, r.year, r.state, old, estimate, actual, form,
                         aligned, round(actual-aligned, 2), info["base"], info["tax"],
                         info["tax"]-form, matched["base"], matched["tax"],
                         matched["tax"]-aligned, "+".join(factors), owners, *breakdown])


if __name__ == "__main__":
    if len(sys.argv) == 1:
        sys.stdout.write(inputs(list(households())))
    elif sys.argv[1] == "sample":
        first = list(compare(list(households(True)), True))
        report(list(households()), first)
    else:
        with Path(sys.argv[1]).open() as source:
            rows = [{k: float(v) if "." in v else int(v) for k, v in row.items()}
                    for row in csv.DictReader(source)]
        report(rows, list(compare(rows, True)))
