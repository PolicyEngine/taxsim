"""From the repo root, fetch data/forms-text-2021-2025 and run tools/build.sh.

python draw2vawv/check.py returns prints the seeded CSV.
python draw2vawv/check.py draw2vawv/returns.csv prints differences.csv.
Supply another CSV of the same shape for other full-year resident households.
The comparison is for private pensions, no special subtractions or other
household income and ordinary gifts.
"""

import csv
import io
import re
import subprocess
import sys
from functools import cache
from itertools import pairwise
from random import Random
from types import SimpleNamespace

FORMS = "830015173fed10653ceb155c520e713f625122fd"
FIELDS = (
    "taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,age4,age5,age6,"
    "pwages,swages,pbusinc,intrec,dividends,ltcg,stcg,pensions,gssi,pui,"
    "rentpaid,proptax,mortgage,charcash,childcare,opt1,opt1v,idtl"
)


def sample():
    rng = Random(20270216)
    draw = rng.randint

    def chance(p):
        return rng.random() < p

    def occasional(p, high):
        return draw(1, high) if chance(p) else 0

    def select(pool, size):
        return set(rng.sample(sorted(pool), size))

    pool = set(range(5000))
    separate = select(pool, 333)
    low = select(pool, 500)
    high = select(pool - low, 500)
    losses = select(pool, 625)
    mixed = select(pool, 625)
    owners = select(pool - low, 1667)

    for group in range(10):
        for i in range(group * 500, group * 500 + 500):
            status = 6 if i in separate else 2 if chance(0.47) else 1
            a = draw(65, 90) if chance(0.25) else draw(18, 64)
            b = min(90, max(18, a + draw(-7, 7))) if status == 2 else 0
            n = rng.choices(range(7), [42 if b else 65, 17, 13, 6, 3, 2, 1])[0]
            if a > 55:
                n = int(chance(0.13))
            ages = [
                draw(60, 90) if chance(0.09) else draw(0, min(24, a - 17)) or 0.5
                for _ in range(n)
            ]
            total = draw(75000 if i in owners else 15000, 250000)
            if i in low:
                total = draw(0, 14999)
            if i in high:
                total = draw(250001, 580000)
            s = int(total * rng.uniform(0.1, 0.7)) if b and chance(0.69) else 0
            p = total - s
            types = ["business", "ui"]
            if max(a, b) >= 55:
                types.append("pension")
            if max(a, b) >= 62:
                types.append("ss")
            sources = rng.sample(types, draw(2, len(types)) if i in mixed else int(chance(0.45)))
            business = draw(1, 39000) if "business" in sources else 0
            gain = occasional(0.17, 24000)
            if i in losses:
                if business and chance(0.5):
                    business = -draw(1, 18000)
                else:
                    gain = -draw(1, 26000)
            rent = 0 if i in owners else occasional(0.55, 33000)
            care = 0
            if ages and min(ages) < 13 and p and (not b or s) and status != 6:
                care = occasional(0.43, 14000)
            yield [
                i + 1,
                2021 + group // 2,
                47 + 2 * (group % 2),
                status,
                a,
                b,
                n,
                *ages,
                *([0] * (6 - n)),
                p,
                s,
                business,
                occasional(0.48, 2100),
                occasional(0.29, 5200),
                gain,
                occasional(0.09, 5500) if gain >= 0 else 0,
                draw(1, 58000) if "pension" in sources else 0,
                draw(1, 39000) if "ss" in sources else 0,
                draw(1, 11000) if "ui" in sources else 0,
                rent,
                0 if rent else draw(450, 9500),
                draw(26000, 42000) if i in owners else 0,
                draw(6500, 15000) if i in owners else occasional(0.46, 1700),
                care,
                88,
                1,
                2,
            ]


def dollars(x):
    return int(x + 0.50000001)


def poverty(year, size):
    # 760 ADJ line 11 and IT-140 Family Tax Credit Table 1, rows 1-8
    base, step = [
        (12880, 4540),
        (13590, 4720),
        (14580, 5140),
        (15060, 5380),
        (15650, 5500),
    ][year - 2021]
    return base + step * (size - 1)


@cache
def table(state, year):
    # Read the actual tax bands from the two annual instruction booklets.
    files = subprocess.check_output(
        ["git", "ls-tree", "-r", "--name-only", FORMS, f"{state}/{year}/"],
        text=True,
    )
    path = next(
        f
        for f in files.splitlines()
        if f.endswith("760-instructions.txt") or "Instructions" in f or "booklet" in f
    )
    book = subprocess.check_output(["git", "show", f"{FORMS}:{path}"], text=True)
    rows = []
    for line in book.replace(",", "").replace("$", "").splitlines():
        if state == "VA":
            rows.extend(re.findall(r"(\d+)\s*[–-]\s*(\d+)\s+(\d+)\.00", line))
        elif re.fullmatch(r"(?:\s*\d+\s+\d+\s+\d+){4,5}\s*", line):
            cols = line.split()
            rows.extend(zip(cols[::3], cols[1::3], cols[2::3]))
    bands = sorted(tuple(map(int, row)) for row in rows)
    assert all(a[1] == b[0] for a, b in pairwise(bands))
    assert (bands[0][0], bands[-1][1]) == (
        (0, 98356) if state == "VA" else (25, 100000)
    )
    return bands


def va_tax(year, x):
    # 760 line 16, table and rate schedule
    for lo, hi, tax in table("VA", year):
        if lo <= x < hi:
            return tax
    return dollars(720 + (x - 17000) * 0.0575)


def shared(r, revised):
    # Both states require actual ownership. For a comparable joint return
    # assume equal joint investment income, and pensions to the only 55+
    # spouse if there is one. All business profit/loss and UI are primary.
    # Joint Schedule D line 21. Only the loss in FAGI can be split.
    gain = r.ltcg + r.stcg
    share = (r.intrec + r.dividends + (max(-3000, gain) if revised else gain)) / 2
    if (r.page >= 55) == (r.sage >= 55):
        return share + r.pensions / 2
    return share + r.pensions * (r.sage >= 55)


def limited(r, f, base, payment):
    # VA Schedule A limited worksheet line 6 (2024 Schedule A instructions,
    # "Limited Itemized Deductions"). Single, HOH, joint, separate.
    limits = [
        (278450, 306300, 334150, 167075),
        (286600, 315300, 343950, 171975),
        (307400, 338150, 368900, 184450),
        (323650, 356000, 388400, 194200),
        (332700, 365950, 399200, 199600),
    ]
    status = {1: int(bool(r.depx)), 2: 2, 6: 3}[r.mstat]
    excess = max(0, f.agi - limits[r.year - 2021][status])
    if not excess:
        return base
    # Lines 1-4, 8-12a and 13-15. Real estate tax is separate on 5b.
    width = 2 if r.mstat == 6 else 1
    cap = 10000 / width
    if r.year == 2025 and payment is not None:
        # Revised line 5a per doc/co-mt-va-salt-cap.md and federal
        # Schedule A line 5e worksheet. None uses the original print.
        phase = 0.30 * max(0, f.agi - 500000 / width)
        cap = max(cap, (40000 - phase) / width)
    paid = cap if payment is None else min(payment, cap)
    total = base + paid
    cut = dollars(min(0.8 * total, 0.03 * excess))
    ratio = dollars(1000 * cut / total) / 1000
    return base - cut + dollars(paid * ratio)


def virginia(r, f, revised=False, waive=False, sales=False, payment=None):
    j = int(r.mstat == 2)
    count = 1 + j + r.depx
    old = (r.page >= 65) + (r.sage >= 65)
    i = r.year - 2021
    # 760 lines 4-9, age worksheet lines 9-14, ADJ code 37
    adjusted = f.agi - f.ss
    if waive:
        old = 0
    # Line 4: assume midyear birthdays. Born before 1939 has no phaseout.
    fixed = [
        not waive and a and r.year - a < 1939 for a in (r.page, r.sage)
    ]
    tested = old - sum(fixed)
    limit = 50000 if r.mstat == 1 else 75000
    allowed = max(0, 12000 * tested - max(0, adjusted - limit))
    age = 12000 * sum(fixed) + allowed
    agi = adjusted - age - r.pui
    # 760 lines 10-12, VA Schedule A lines 5 and 18 (property tax first)
    deduction = (4500, 8000, 8000, 8500, 8750)[i] * (1 + j)
    if f.item:
        deduction = r.proptax + r.mortgage + r.charcash
        if sales:
            deduction = dollars(f.item)
        elif revised:
            deduction = limited(r, f, deduction, payment)
    # ADJ code 101, federal 2441 expense limit
    kids = sum(0 < getattr(r, f"age{k}") < 13 for k in range(1, 7))
    care = min(
        r.childcare,
        min(kids, 2) * (8000 if not i else 3000),
        max(0, r.pwages + r.pbusinc),
    )
    if j:
        care = min(care, r.swages)
    x = max(0, agi - deduction - 930 * count - 800 * old - care)
    tax = va_tax(r.year, x) if agi >= 11950 * (1 + j) else 0
    # 760 line 17 spouse adjustment worksheet lines 1-12.
    spouse = r.swages + dollars(shared(r, revised))
    if r.sage >= 65 and not waive:
        spouse -= 12000 if fixed[1] else allowed // tested
    low = min(
        spouse - 930 - 800 * (r.sage >= 65 and not waive),
        agi - spouse - 930 - 800 * (r.page >= 65 and not waive),
    )
    sta = 0
    if j and low > 0:
        part = min(low, x // 2)
        sta = min(259, max(0, tax - va_tax(r.year, part) - va_tax(r.year, x - part)))
        if low > 17000 and x > 34000:
            sta = min(259, tax)
    # ADJ lines 11-17. Seniors claiming extra exemptions are ineligible.
    cli = 300 * count if agi <= poverty(r.year, count) else 0
    refund = dollars(f.eic * (0, 0.15, 0.15, 0.15, 0.20)[i])
    credit = 0 if old else max(refund, min(tax - sta, max(cli, dollars(0.2 * f.eic))))
    result = agi, x, tax, sta, credit, tax - sta - credit
    if old:
        alternative = virginia(r, f, revised, True, sales, payment)
        if alternative[-1] < result[-1]:
            result = alternative
    # The CSV lacks a Schedule A line 5a election. Infer sales tax when
    # federal v17 exceeds expenses plus our own income tax estimate beyond
    # table rounding (up to $1 each on the three STA tax lookups).
    expenses = r.proptax + r.mortgage + r.charcash
    if not (sales or waive) and f.item > expenses + max(0, result[-1]) + 3:
        return virginia(r, f, revised, sales=True, payment=payment)
    return result


def updated_va(r, f, printed):
    # Approximate income tax paid by iterating the form's own liability.
    result = printed
    for _ in range(12):
        payment = max(0, result[-1])
        new = virginia(r, f, True, payment=payment)
        if new == result:
            break
        result = new
    return result


def west_virginia(r, f, revised=False, split_ui=False):
    j = int(r.mstat == 2)
    sep = r.mstat == 6
    count = 1 + j + r.depx
    i = r.year - 2021
    # IT-140 Schedule M Social Security and senior boxes c,d.
    # Assume private pensions and primary UI unless testing equal allocation.
    pct = (
        (0.65 if not i else 1) if f.agi <= 50000 * (1 + j) else (0, 0, 0, 0.35, 0.65)[i]
    )
    ss = dollars(pct * f.ss)
    spouse = r.swages
    spouse_ss = 0
    if j:
        # Assume split benefits, except a sole senior receives all in 2021.
        ratio = 0.5 if i or (r.page >= 65) == (r.sage >= 65) else int(r.sage >= 65)
        spouse += dollars(shared(r, revised) + ratio * f.ss + split_ui * r.pui / 2)
        spouse_ss = dollars(ratio * ss)
    senior = 0
    if r.page >= 65:
        senior += max(0, min(8000, f.agi - spouse) - ss + spouse_ss)
    if r.sage >= 65:
        senior += max(0, min(8000, spouse) - spouse_ss)
    agi = f.agi - ss - senior
    x = max(0, agi - 2000 * count)  # IT-140 lines 5-7
    # IT-140 line 8, schedules I and II (half-width for separate)
    rates = [
        (3, 4, 4.5, 6, 6.5),
        (2.36, 3.15, 3.54, 4.72, 5.12),
        (2.22, 2.96, 3.33, 4.44, 4.82),
    ][(i >= 2) + (i >= 4)]
    width = 1 + sep
    # IT-140 line 5, Low-Income Earned Income Exclusion worksheet A-D
    if f.agi <= 10000 // width:
        earned = r.pwages + r.swages + r.pbusinc
        x = max(0, x - max(0, min(f.agi, earned)))
    tax = dollars(
        sum(
            max(0, min(x, hi // width) - lo // width) * rate / 100
            for lo, hi, rate in zip(
                (0, 10000, 25000, 40000, 60000),
                (10000, 25000, 40000, 60000, 2 * x),
                rates,
            )
        )
    )
    if not sep and x < 100000:
        tax = next((t for lo, hi, t in table("WV", r.year) if lo <= x < hi), 0)
    # Family Tax Credit schedule lines 4-8, tables 1 & 2, RECAP line 18
    steps = max(0, (f.agi * width - poverty(r.year, count) + 299) // 300)
    family = dollars(tax * max(0, 10 - steps) / 10)
    care = dollars(f.care / 2) if i >= 3 else 0
    net = max(0, tax - family - care)
    # HEPTC-1 Part I and Part II lines 1-9. Owner occupied, no senior
    # credit, no additional household income or federal AMT.
    if f.agi <= 3 * poverty(r.year, count) and not f.amt:
        income = f.agi + r.gssi - f.ss
        home = min(1000, max(0, r.proptax - dollars(0.04 * max(0, income))))
        net -= home
    return agi, x, tax, family, care, net


def returns():
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    buf.write(FIELDS + "\n")
    writer.writerows(sample())
    return buf.getvalue()


def compare(data):
    result = subprocess.run(
        ["build/taxsim"], input=data, text=True, stdout=subprocess.PIPE, check=True
    )
    inputs = csv.DictReader(io.StringIO(data))
    outputs = csv.DictReader(io.StringIO(result.stdout))
    for inp, out in zip(inputs, outputs, strict=True):
        r = SimpleNamespace(**{k: float(v) if "." in v else int(v) for k, v in inp.items()})
        t = SimpleNamespace(**{k: float(v) for k, v in out.items()})
        assert (r.taxsimid, r.year, r.state) == (t.taxsimid, t.year, t.state)
        f = SimpleNamespace(
            agi=round(t.v10),
            ss=round(t.v12),
            item=t.v17,
            eic=t.v25,
            care=t.v24,
            amt=t.v27,
        )
        calc = virginia if r.state == 47 else west_virginia
        a = calc(r, f)
        b = calc(r, f, revised=True)
        alt = updated_va(r, f, b) if r.state == 47 else calc(r, f, True, True)
        yield r, t, f, a, b, alt


def differences(data):
    # Deltas are TAXSIM minus form. Preserve both the unadjusted comparison
    # and the one excluding separately reported, off-return rebate payments.
    buf = io.StringIO()
    buf.write(
        "taxsimid,year,state,agi,ss,itemized,eic,care,siitax,srebate,first,"
        "first_delta,first_form_delta,state_agi,taxable,table_tax,"
        "sta_or_family,va_credit_or_wv_care,home,form,raw_delta,form_delta,"
        "revised_va_or_split_ui,alternative_delta,reason\n"
    )
    writer = csv.writer(buf, lineterminator="\n")
    for r, t, f, a, b, alt in compare(data):
        before = t.siitax + t.srebate
        home = 0
        reasons = []
        if r.state == 49:
            home = max(0, b[2] - b[3] - b[4]) - b[5]
            if a[0] != b[0]:
                reasons.append("Schedule M deductible loss")
            if b[-1] != alt[-1]:
                reasons.append("UI allocation")
        else:
            if a[1] != b[1]:
                reasons.append("limited deductions")
            if a[3] != b[3] and r.ltcg < -3000:
                reasons.append("STA deductible loss")
            if b[-1] != alt[-1]:
                reasons.append("revised cap or payment")
            if abs(before - alt[-1]) > 5:
                reasons.append("sales tax election obscured by federal cap")
        writer.writerow(
            [
                r.taxsimid,
                r.year,
                r.state,
                f.agi,
                f.ss,
                f.item,
                f.eic,
                f.care,
                t.siitax,
                t.srebate,
                a[-1],
                round(t.siitax - a[-1], 2),
                round(before - a[-1], 2),
                *b[:-1],
                home,
                b[-1],
                round(t.siitax - b[-1], 2),
                round(before - b[-1], 2),
                alt[-1],
                round(before - alt[-1], 2),
                " + ".join(reasons),
            ]
        )
    return buf.getvalue()


if __name__ == "__main__":
    if sys.argv[1:] == ["returns"]:
        print(returns(), end="")
    else:
        data = returns()
        if sys.argv[1:]:
            with open(sys.argv[1]) as stream:
                data = stream.read()
        print(differences(data), end="")
