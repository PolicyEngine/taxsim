"""Run from repository root. Default stdout is TAXSIM input."""

import csv
import io
import math
import random
import subprocess
import sys
from bisect import bisect_left
from types import SimpleNamespace


def households():
    rng = random.Random(20270215)
    integer = rng.randint

    def flags(n):
        return set(rng.sample(range(5000), n))

    separate, loss, mixed, large = map(flags, (333, 625, 625, 1667))
    order = rng.sample(range(5000), 1000)
    low, high = set(order[:500]), set(order[500:])
    for i in range(5000):
        age = integer(18, 90)
        status = 6 if i in separate else rng.choice([1, 2])
        spouse = max(18, min(90, age + integer(-6, 6))) if status == 2 else 0
        kids = []
        if 23 <= age <= 64:
            n = rng.choices(range(7), [52, 19, 15, 7, 4, 2, 1])[0]
            kids = [integer(0, min(age - 18, 24)) or 0.5 for _ in range(n)]
        if len(kids) < 6 and age <= 72 and rng.random() < 0.1:
            kids.append(integer(max(age + 18, 60), 90))
        kids.sort()
        wages = (integer(0, 14999) if i in low else integer(250001, 500000)
                 if i in high else integer(15000, 150000))
        second = int(wages * rng.uniform(0.2, 0.65)) if spouse and rng.random() < 0.5 else 0
        business_loss = i in loss and rng.random() < 0.5
        sources = ["ui", "business"]
        if age >= 60:
            sources.append("pension")
        if age >= 65:
            sources.extend(["ss", "ss", "pension"])
        selected = {"business"} if business_loss else set()
        target = 2 if i in mixed else int(business_loss or rng.random() < (0.8 if age >= 60 else 0.24))
        while len(selected) < target:
            selected.add(rng.choice(sources))
        business = -integer(1, 30000) if business_loss else (
            integer(1, 60000) if "business" in selected else 0)
        shares = i in loss and not business_loss
        owner = i in large or rng.random() < 0.55
        yield dict(
            taxsimid=i + 1, year=2021 + i // 1000, state=36 if i % 1000 < 500 else 39,
            mstat=status, page=age, sage=spouse, depx=len(kids),
            **dict(zip((f"age{k}" for k in range(1, 7)), kids + [0] * 6)),
            pwages=wages - second, swages=second, psemp=business,
            intrec=integer(1, 2200) if rng.random() < 0.55 else 0,
            dividends=integer(1, 6000) if rng.random() < 0.28 else 0,
            ltcg=-integer(1, 30000) if shares else (integer(1, 18000) if rng.random() < 0.17 else 0),
            stcg=integer(1, 3000) if not shares and rng.random() < 0.08 else 0,
            pensions=integer(1500, 58000) if "pension" in selected else 0,
            gssi=integer(9000, 41000) if "ss" in selected else 0,
            ui=integer(500, 12000) if "ui" in selected else 0,
            rentpaid=0 if owner else integer(4800, 30000),
            proptax=integer(9000, 16000) if i in large else (integer(800, 5000) if owner else 0),
            mortgage=integer(30000, 41000) if i in large else (integer(0, 5000) if owner else 0),
            charcash=integer(4000, 12000) if i in large else integer(0, 2000),
            childcare=integer(600, 14000) if kids and kids[0] < 13 and rng.random() < 0.4 else 0,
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


# Annual IT 1040 line 8a schedules, 2021–22 p.31, 2023 p.46, 2024 p.18.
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
    # IT 1040 lines 1–7, Adjustments 13 and 16 (2025), IT BUS 2,10–15.
    # Loss already in AGI. Only positive profits qualify, all below cap.
    magi = f.agi - f.taxable_ss
    count = 1 + (r.mstat == 2) + r.depx
    exemption = count * [2400, 2150, 1900][bisect_left([40000, 80000], magi)]
    net = magi - exemption
    base = max(0, net - max(0, r.psemp))
    tax = 0
    for floor, start, rate in RATES[min(r.year, 2024)]:
        if base > floor:
            tax = dollar(start + (base - floor) * rate / 100000)
    # First draw diagnostic only. No independent 2025 rate schedule.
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
    # Lines 11–13 (2024 pp.29–30). Primary owns UI and pension.
    joint = 0
    split = r.pensions / 2 if mode in ("owners", "aligned") and r.sage >= 55 else 0
    if r.mstat == 2 and min(r.pwages + r.pensions - split + r.ui, r.swages + split) >= 500:
        pct = [20, 15, 10, 5][bisect_left([25000, 50000, 75000], net)]
        joint = min(650, dollar(balance * pct / 100))
    earned = dollar(.30 * f.eic)
    return max(0, balance - joint - earned), locals()


def pennsylvania(r, f, mode):
    # PA-40 lines 1–12, 2024 p.15. No cross-class loss offsets.
    base = (r.pwages + r.swages + r.intrec + r.dividends
            + max(0, r.psemp) + max(0, r.ltcg + r.stcg))
    if mode in ("owners", "aligned") and 55 <= r.sage < 60:
        base += r.pensions / 2
    tax = dollar(.0307 * base)
    # PA-40 SP III line 11, IV tables 1–2. Separate spouse earns zero.
    # 2024 PA-40IN p.38, II line 2 excludes dependent parents.
    children = sum(a < 60 for a in f.ages) if mode != "first" else r.depx
    ceiling = (6500 if r.mstat == 1 else 13000) + 9500 * children
    steps = min(10, max(0, math.ceil((base - ceiling) / 250)))
    forgiveness = dollar(tax * (10 - steps) / 10)
    # PA-40 line 23, DC line 2 (2025), doc/state-medical-rules.md:35.
    care = f.care_full if r.year >= 2022 and f.care else 0
    if r.year == 2022:
        care = dollar(.30 * care)
    # Diagnostic only, missing from supplied 2025 PA-40IN.
    earned = dollar(.10 * f.eic) if mode == "aligned" and r.year == 2025 else 0
    return tax - forgiveness - care - earned, locals()


def federal(r, out):
    ages = [getattr(r, f"age{k+1}") for k in range(r.depx)]
    agi = float(out["v10"])
    care = float(out["v24"])
    full = care
    if r.year >= 2022 and r.childcare and r.mstat != 6:
        # Form 2441 lines 3–9a. At most two expense allowances.
        children = sum(a < 13 for a in ages)
        own = r.pwages + r.psemp - max(0, r.psemp) * .9235 * .0765
        costs = min(r.childcare, 3000 * min(2, children), max(0, own))
        if r.mstat == 2:
            costs = min(costs, r.swages)
        pct = max(20, 35 - max(0, math.ceil((agi - 15000) / 2000)))
        full = dollar(costs * pct / 100)
    return SimpleNamespace(ages=ages, agi=dollar(agi), taxable_ss=dollar(float(out["v12"])),
                           care=dollar(care), care_full=dollar(full), eic=dollar(float(out["v25"])))


def compare(rows):
    run = subprocess.run(["build/taxsim"], input=inputs(rows), text=True,
                         capture_output=True, check=True)
    results = csv.DictReader(io.StringIO(run.stdout))
    for row, out in zip(rows, results, strict=True):
        r = SimpleNamespace(**row)
        assert r.taxsimid == float(out["taxsimid"])
        calc = ohio if r.state == 36 else pennsylvania
        f = federal(r, out)
        values = [calc(r, f, m)[0] for m in ("first", "printed", "owners", "aligned")]
        actual = round(float(out["siitax"]) + float(out["srebate"]), 2)
        yield r, actual, values, f, out


def report(rows):
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow("id year state siitax srebate sim first corrected owners aligned "
                    "sim_minus_aligned factors model_sp sim_minus_model".split())
    for r, actual, values, f, out in compare(rows):
        first, corrected, owners, aligned = values
        factors = []
        if first != corrected:
            factors.append("SP-parent")
        if owners != corrected:
            factors.append("joint-pension" if r.state == 36 else "pension")
        if aligned != owners:
            factors.append("OH25-rate" if r.state == 36 else "PA25-EIC")
        model = aligned
        if r.state == 39:
            # Diagnostic only, patax lines 34–36, 109–110 and 145.
            # Change one SP assumption at a time, keeping all credits.
            info = pennsylvania(r, f, "aligned")[1]
            ceiling = info["ceiling"]
            for label, reduction in [
                ("SP-age", 9500 * sum(19 <= a < 60 for a in f.ages)),
                ("SP-spouse", 6500 * (r.mstat == 6)),
            ]:
                ceiling -= reduction
                steps = min(10, max(0, math.ceil((info["base"] - ceiling) / 250)))
                credit = dollar(info["tax"] * (10 - steps) / 10)
                revised = aligned + info["forgiveness"] - credit
                if revised != model:
                    factors.append(label)
                model = revised
        if max(abs(actual - v) for v in values) > 5:
            writer.writerow([r.taxsimid, r.year, r.state, out["siitax"], out["srebate"],
                             actual, *values, round(actual - aligned, 2), "+".join(factors),
                             model, round(actual - model, 2)])


if __name__ == "__main__":
    if len(sys.argv) == 1:
        sys.stdout.write(inputs(list(households())))
    else:
        with open(sys.argv[1]) as source:
            rows = [{k: float(v) if "." in v else int(v) for k, v in row.items()}
                    for row in csv.DictReader(source)]
        report(rows)
