"""Federal liability for the sample's facts. All amounts are whole dollars."""
import csv
import re
import subprocess
import sys
from functools import cache
from types import SimpleNamespace

SOURCE = "830015173fed10653ceb155c520e713f625122fd"


def facts(row):
    return SimpleNamespace(**{k: .5 if v == "0.5" else int(v) for k, v in row.items()})


def pct(amount, rate, scale=100):
    return (amount * rate + scale // 2) // scale


@cache
def tables(year):
    # Form 1040 instructions, EIC Table, Tax Table and Tax Computation
    # Worksheet sections A-D. Read the printed columns, not fitted rates.
    doc = subprocess.check_output(
        ["git", "show", f"{SOURCE}:US/{year}/i1040gi.txt"], text=True
    ).replace(",", "").replace("$", "")
    eic, tax, high = {}, {5: [1]*4, 15: [2]*4}, []
    before, after = re.split(r"(?m)^ +0 +5 +0 +0 +0 +0 *$", doc)
    tax[0] = [0]*4
    for block, size, dest in [(before, 10, eic), (after, 6, tax)]:
        for line in block.splitlines():
            fields = re.sub(r"[*]+", "*", line).split()
            if not fields or not fields[0].isdigit():
                continue
            for i in range(0, len(fields)-size+1, size):
                group = fields[i:i+size]
                if not all(v.isdigit() or v == "*" for v in group):
                    continue
                lo, hi, *values = [int(v) if v != "*" else -1 for v in group]
                if hi-lo in (14, 25, 37, 49, 50):
                    dest[lo] = values
    notes = re.findall(
        r"[*]+ If the amount you are looking up from the worksheet is at least "
        r"(\d+) but less than (\d+).{0,120}?your credit (?:is )?(\d+)",
        " ".join(before.split()))
    assert len(notes) == 8
    for low, stop, credit in notes:
        row = eic[int(low)]
        row[row.index(-1)] = (int(stop), int(credit))
    for section in re.split(r"Section [ABCD]—Use", after)[1:5]:
        rows = []
        for line in section.splitlines()[:16]:
            if "×" in line and "%" in line:
                nums = re.findall(r"\d+(?:\.\d+)?", line)
                rows.append((int(nums[0]), int(nums[-3]), int(nums[-1].replace(".", ""))))
        high.append(rows)
    return tax, high, eic


def ordinary(year, status, amount):
    tax, high, _ = tables(year)
    if amount < 100000:
        step = 25 if amount < 3000 else 50
        key = amount // step * step if amount >= 25 else (
            15 if amount >= 15 else 5 if amount >= 5 else 0)
        return tax[key][status]
    for low, rate, subtract in reversed(high[status]):
        if amount > low or low == 100000:
            return (amount*rate - subtract + 50)//100
    raise ValueError((year, status, amount))


def calculate(r, *, sufficient_wages=False, schedule_r=True):
    y = r.year
    t = y - 2021
    joint, separate = r.mstat == 2, r.mstat == 6
    kids = [getattr(r, f"age{i+1}") for i in range(r.depx)]
    status = 1 if joint else 2 if separate else 3 if kids else 0
    seniors = (r.page >= 65) + (r.sage >= 65)
    wages = r.pwages + r.swages
    # Schedule SE lines 4a, 7-13. One Schedule C, primary filer only.
    base = [142800, 147000, 160200, 168600, 176100][t]
    net = pct(max(0, r.psemp), 9235, 10000)
    se = 0 if net < 400 else (
        pct(min(net, max(0, base-r.pwages)), 124, 1000) + pct(net, 29, 1000))
    half = pct(se, 50)
    business = r.psemp - half
    earned = wages + business
    # Schedule D lines 15, 16, 21. Form 1040 lines 1-11.
    gain = max(-1500 if separate else -3000, r.stcg + r.ltcg)
    pref = r.dividends + max(0, min(gain, r.ltcg))
    other = earned + r.intrec + r.dividends + gain + r.pensions + r.ui
    # Social Security Benefits Worksheet lines 2, 7-18, spouses together.
    half_ss = pct(r.gssi, 50)
    excess = max(0, other + half_ss - (0 if separate else 32000 if joint else 25000))
    band = 0 if separate else 12000 if joint else 9000
    ss = min(pct(r.gssi, 85), min(half_ss, pct(min(band, excess), 50))
             + pct(max(0, excess-band), 85))
    agi = other + ss
    # 1040 standard deduction chart and chart for people 65 or older.
    standard = ([18800, 19400, 20800, 21900, 23625][t] if status == 3 else
                [12550, 12950, 13850, 14600, 15750][t]*(1+joint))
    standard += seniors * ([1350, 1400, 1500, 1550, 1600] if joint or separate
                           else [1700, 1750, 1850, 1950, 2000])[t]
    # Schedule A lines 5e, 8, 11, 17. 2021 1040 line 12b.
    # 2025 Schedule A instructions, line 5e worksheet lines 5–10.
    limit = 10000
    if y == 2025:
        excess = max(0, agi-500000//(1+separate))
        limit = max(limit, 40000-pct(excess, 30))
    salt = min(r.proptax, pct(limit, 1, 1+separate))
    gift = min(r.charcash, pct(max(0, agi), 100 if y == 2021 else 60))
    item = salt + r.mortgage + gift
    if y == 2021:
        standard += min(r.charcash, 300*(1+joint))
    deduction = max(standard, item)
    # Schedule 1-A lines 32-37.
    senior = 0
    if y == 2025 and not separate:
        senior = seniors*max(0, 6000-pct(max(0, agi-75000*(1+joint)), 6))
    # 8995 lines 1-5, 11-15 and instructions line 11. Above the header
    # threshold assume non-SSTB with zero W-2 wages and zero UBIA.
    # 8995-A absent. Estimate linear phase-in using i8995 SSTB range.
    before = max(0, agi-deduction-senior)
    threshold = [164900, 170050, 182100, 191950, 197300][t]*(1+joint)
    if separate and y == 2021:
        threshold = 164925
    width = 50000*(1+joint)
    phase = 0 if sufficient_wages else min(width, max(0, before-threshold))
    component = pct(max(0, business), 20)
    qbi = min(component-pct(component, phase, width), pct(max(0, before-pref), 20))
    taxable = before-qbi
    # Qualified Dividends and Capital Gain Tax Worksheet lines 5-25.
    zero = ([54100, 55800, 59750, 63000, 64750][t] if status == 3 else
            [40400, 41675, 44625, 47025, 48350][t]*(1+joint))
    ceiling = [[445850, 501600, 250800, 473750], [459750, 517200, 258600, 488500],
               [492300, 553850, 276900, 523050], [518900, 583750, 291850, 551350],
               [533400, 600050, 300000, 566700]][t][status]
    regular = max(0, taxable-pref)
    middle = max(0, min(ceiling, taxable)-max(regular, zero))
    top = max(0, taxable-max(regular, ceiling))
    tax = min(ordinary(y, status, taxable),
              ordinary(y, status, regular)+pct(middle, 15)+pct(top, 20))
    # 6251 lines 2a, 5-7. Full ordinary rate is an upper bound on
    # tentative minimum tax. Require Part III if this cannot rule out AMT.
    exemption = ([114600, 118100, 126500, 133300, 137000][t]//(1+separate)
                 if joint or separate else [73600, 75900, 81300, 85700, 88100][t])
    amti = agi-deduction-senior-qbi+(salt if item > standard else standard)
    assert amti <= 523600  # lowest exemption phaseout, 2021 line 5
    amt_base = max(0, amti-exemption)
    split = [199900, 206100, 220700, 232600, 239100][t]//(1+separate)
    bound = pct(amt_base, 26)+pct(max(0, amt_base-split), 2)
    if bound > tax and pref:
        # Form 6251 Part III lines 17–40, no special-rate gains.
        normal = max(0, amt_base-pref)
        zero_band = max(0, zero-regular)
        rest = max(0, amt_base-normal-zero_band)
        mid = min(rest, max(0, ceiling-zero_band-regular))
        bound = min(bound, pct(normal, 26)+pct(max(0, normal-split), 2)
                    + pct(mid, 15)+pct(rest-mid, 20))
    amt = max(0, bound-tax)
    # 8960 lines 1-3, 5, 12-17 and instructions line 14.
    nii = max(0, r.intrec+r.dividends+gain)
    limit = [200000, 250000, 125000, 200000][status]
    niit = pct(min(nii, max(0, agi-limit)), 38, 1000)
    # Form 2441 Part II lines 3-11, 2021 instructions line 8 table.
    persons = min(2, sum(a < 13 for a in kids))
    costs = max(0, min(r.childcare, persons*(8000 if y == 2021 else 3000),
                       r.pwages+business, r.swages if joint else earned))
    if separate:
        costs = 0
    start = 125000 if y == 2021 else 15000
    rate = max(20, (50 if y == 2021 else 35)-max(0, agi-start+1999)//2000)
    if y == 2021:  # 2441 instructions line 8, second phaseout
        rate = max(0, rate-max(0, agi-400000+1999)//2000)
    care = pct(costs, rate)
    if y != 2021:
        care = min(care, tax+amt)
    # 1040 EIC steps 1-5, Worksheet B lines 4-11. The second table
    # lookup can only lower credit past the plateau.
    # 1040 EIC steps 3–4, no students, disability or special youth status.
    count = min(3, sum(a < 19 for a in kids))
    eligible = count or (max(r.page, r.sage) >= 19 if y == 2021 else
                         any(25 <= a < 65 for a in (r.page, r.sage)))
    investment = r.intrec+r.dividends+max(0, gain)
    eic = 0
    if (eligible and not separate and earned > 0 and
            investment <= [10000, 10300, 11000, 11600, 11950][t]):
        def lookup(amount):
            table = tables(y)[2]
            if amount >= max(table)+50:
                return 0
            value = table[max(1, amount//50*50)][count+4*joint]
            if isinstance(value, tuple):
                return value[1] if amount < value[0] else 0
            return value

        # Worksheet B lines 7-11. Use the smaller of the two credits
        # only when AGI reaches the second lookup threshold.
        start = ([[19550, 25500], [20150, 26300], [21560, 28120],
                  [22720, 29640], [23350, 30470]] if count else
                 [[11650, 17600], [9200, 15300], [9800, 16370],
                  [10330, 17250], [10620, 17730]])[t][joint]
        eic = lookup(earned)
        if agi >= start:
            eic = min(eic, lookup(agi))
    # Schedule 3 line 6d, before 8812 Credit Limit Worksheet A.
    # Schedule R lines 10–22 reconstructed from tests/cases/pre-1998-credits.md
    # (Schedule R boundaries) and doc/maine/me-elderly-allowed.md.
    elderly = 0
    if schedule_r and seniors and not separate:
        amount = 7500 if seniors == 2 else 5000
        reduction = r.gssi-ss + pct(max(0, agi-(10000 if joint else 7500)), 50)
        elderly = min(tax+amt-(care if y != 2021 else 0),
                      pct(max(0, amount-reduction), 15))
    # Schedule 8812 Part I, 2021 line 5 worksheet and lines 14a-i.
    children = sum(a < (18 if y == 2021 else 17) for a in kids)
    total = children*(2200 if y == 2025 else 2000)
    odc = 500*(len(kids)-children)
    if y == 2021:
        extra = 1000*children+600*sum(a < 6 for a in kids)
        start = [75000, 150000, 75000, 112500][status]
        total += extra-min(extra, [6250, 12500, 6250, 4375][status],
                           50*(max(0, agi-start+999)//1000))
    total = max(0, total+odc-50*(max(0, agi-200000*(1+joint)+999)//1000))
    if y == 2021:
        child = min(tax+amt-elderly, odc, total)
        refundable = max(0, total-odc)
    else:
        # Schedule 8812 Part II lines 16-27.
        child = min(total, tax+amt-care-elderly)
        cap = [0, 1500, 1600, 1700, 1700][t]*children
        potential = pct(max(0, earned-2500), 15)
        if children >= 3:
            payroll = sum(pct(min(base, w), 62, 1000)+pct(w, 145, 10000)
                          for w in (r.pwages, r.swages))
            potential = max(potential, payroll+half-eic)
        refundable = min(total-child, cap, potential)
    # 2021 1040 Recovery Rebate Credit Worksheet lines 6-14, no EIP 3.
    rebate = 0
    if y == 2021:
        end = [80000, 160000, 80000, 120000][status]
        span = [5000, 10000, 5000, 7500][status]
        rebate = pct(1400*(1+joint+len(kids)), min(span, max(0, end-agi)), span)
    result = tax+amt+niit-care-child-refundable-eic-rebate-elderly
    return dict(elderly=elderly, rebate=rebate,
                agi=agi, ss=ss, half_se=half, deduction=deduction, senior=senior,
                qbi=qbi, estimated=int(phase > 0 and component > 0), taxable=taxable,
                tax=tax, amt=amt, niit=niit, child=child, refundable=refundable,
                care=care, eic=eic, fiitax=result)


def compute(stream):
    for row in csv.DictReader(stream):
        r = facts(row)
        initial = calculate(r, schedule_r=False)["fiitax"]
        yield dict(taxsimid=r.taxsimid, year=r.year, initial=initial, **calculate(r))


if __name__ == "__main__":
    rows = list(compute(sys.stdin))
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
