"""Read the pinned printed tables directly. All money in whole dollars."""
import csv
import re
import subprocess
import sys
from functools import cache
from math import ceil, floor
from types import SimpleNamespace

from sample import returns

FORMS = "b7bc33d34f71515604d7526d4bf89cab8ceff85c"


def dollar(value):
    return floor(value + 0.50000001)


def lines(path):
    data = subprocess.check_output(["git", "show", f"{FORMS}:MN/{path}.txt"])
    for line in data.decode().replace(",", "").replace("$", "").splitlines():
        yield " ".join(line.split())


@cache
def tables(i):
    book = ["m1_inst_21", "m1_inst_22", "m1-inst-23", "m1-inst-24_0", "m1-inst-25_0"][i]
    tax, work, rent, worksheet, marriage = {}, {}, {}, [], {}
    for line in lines(f"{2021+i}/{book}"):
        # Renter's Worksheet, columns for steps 3, 6 and 8.
        match = re.search(r"(\d+) (\d+) (0\.\d{3}) (0\.\d\d) (\d+)$", line)
        if match:
            worksheet.append(tuple(map(float, match.groups())))
        nums = re.match(r"^[\d ]+", line)
        if not nums:
            continue
        row = list(map(int, nums.group().split()))
        if len(row) < 6:
            continue
        if i >= 3 and row[1] - row[0] in range(2000, 2300):
            # Earlier panels collapse high incomes into one zero row.
            if row[0] == 0:
                panel = len(rent.get(tuple(row[:2]), []))
            rent.setdefault(tuple(row[:2]), [0]*panel).extend(row[2:])
        # M1 tax and M1WFC tables print two sets of columns per line.
        if row[1] - row[0] in (99, 100, 20, 80):
            width = 10 if i < 2 and len(row) in (10, 20) else 6
            for start in range(0, len(row) - width + 1, width):
                lo, hi, *cells = row[start:start + width]
                if 0 < hi - lo <= 100:
                    (work if width == 10 else tax)[lo] = cells
    # M1MA line 8. The 2024 copy is filed under 2022.
    path = ["2021/m1ma_21", "2022/m1ma_22", "2023/m1ma-23",
            "2022/m1ma-24", "2025/m1ma-25"][i]
    for line in lines(path):
        if re.fullmatch(r"\d+( \d+){10,}", line):
            lo, hi, *cells = map(int, line.split())
            if hi - lo == 2000:
                marriage[lo] = cells
    return tax, work, rent, worksheet, marriage


def renter(i, income, rent):
    # M1RENT lines 9-12 (10-13 in 2025), M1 instructions, Renter's Credit Table.
    if not rent or i < 3:
        return 0
    _, _, grid, worksheet, _ = tables(i)
    paid = dollar(.17 * rent)
    for (lo, hi), cells in grid.items():
        if lo <= income < hi:
            if paid < 2500:
                return cells[paid // 25]
            for low, high, rate, share, cap in worksheet:
                if low <= income < high:
                    return min(int(cap), dollar(max(0, paid - dollar(rate * income)) * share))
            return cells[-1]
    return 0


def rate_tax(i, status, amount):
    # M1 instructions, Tax Rate Schedules pp 35,35,35,37,39.
    single, joint, head = [
        ((27230, 89440, 166040), (39810, 158140, 276200), (33520, 134700, 220730)),
        ((28080, 92230, 171220), (41050, 163060, 284810), (34570, 138890, 227600)),
        ((30070, 98760, 183340), (43950, 174610, 304970), (37010, 148730, 243720)),
        ((31690, 104090, 193240), (46330, 184040, 321450), (39010, 156760, 256880)),
        ((32570, 106990, 198630), (47620, 189180, 330410), (40100, 161130, 264050)),
    ][i]
    a, b, c = (single, joint, tuple(x / 2 for x in joint), head)[status]
    return dollar(.0535 * amount + .0145 * max(0, amount-a)
                  + .0105 * max(0, amount-b) + .02 * max(0, amount-c))


def credits(r, i, agi, earned, kids, joint, separate):
    # M1WFC eligibility and lines 1-5, M1CWFC section 1 lines 1-15.
    investment = r.intrec + r.dividends + max(0, r.ltcg + r.stcg)
    if separate or investment > [3650, 10300, 11000, 11600, 11950][i]:
        return 0
    if not kids and min(r.page, r.sage or r.page) >= 65:
        return 0
    if i < 2:
        grid = tables(i)[1]
        n = min(3, len(kids))
        threshold = [
            [(8960, 23380, 27720, 28030), (14960, 29380, 33720, 34030)],
            [(9240, 24110, 28590, 28900), (15430, 30290, 34770, 35090)],
        ][i][joint][n]

        def lookup(x):
            return grid.get(max(1, x // 100 * 100), [0]*8)[4*joint+n] if x else 0

        return min(lookup(earned), lookup(agi)) if agi >= threshold else lookup(earned)
    older = kids.count(18)
    young = len(kids) - older
    cap, bonus, start, married = [
        (8750, [0, 925, 2100, 2500], 29500, 35000),
        (9220, [0, 970, 2210, 2630], 31090, 36880),
        (9480, [0, 1000, 2270, 2710], 31950, 37910),
    ][i-2]
    gross = dollar(.04 * min(cap, earned)) + bonus[min(older, 3)] + 1750 * young
    excess = max(0, max(agi, earned) - (married if joint else start))
    return max(0, gross - dollar(excess * (.09 if older and not young else .12)))


def calculate(r, agi, ss, initial=False):
    i = r.year - 2021
    joint, separate = r.mstat == 2, r.mstat == 6
    kids = [getattr(r, f"age{k+1}") for k in range(r.depx)]
    head = bool(kids and r.mstat == 1)
    status = 1 if joint else 2 if separate else 3 if head else 0
    if r.state == 34:
        # D-400 lines 6-15, D-401 p14 child worksheet, Sch S taxable SS,
        # Sch A mortgage + property tax limit and federal cash gifts.
        scale = 2 if joint else 1.5 if head else 1
        band = max(0, ceil(agi / (10000 * scale)) - 2)
        child = max(0, (3000 if i else 2500) - 500 * band)
        deduction = child * sum(age < (17 if i else 18) for age in kids)
        standard = int((12750 if i else 10750) * scale)
        item = min(20000, r.mortgage + r.proptax) + min(r.charcash, dollar(.6*max(0, agi)))
        base = max(0, agi - ss - deduction - max(standard, item))
        return (dollar(base * [.0525, .0499, .0475, .045, .0425][i]), base)

    # M1 lines 4-5, standard deduction table, Worksheet A and dependent worksheet.
    standard, extra, married_extra, hoh, exemption, limit, upper = [
        (12525, 1650, 1300, 18800, 4350, 199850, 10**9),
        (12900, 1700, 1350, 19400, 4450, 206050, 10**9),
        (13825, 1850, 1450, 20800, 4800, 220650, 304970),
        (14575, 1950, 1550, 21900, 5050, 232500, 321350),
        (14950, 2000, 1550, 22500, 5200, 238950, 330300),
    ][i]
    old = (r.page >= 65) + (r.sage >= 65)
    std = (hoh if head else standard*(1+joint)) + old*(married_extra if joint or separate else extra)
    factor = 1 + separate
    reduction = dollar(.03*max(0, min(agi, upper/factor)-limit/factor))
    reduction += dollar(.10*max(0, agi-upper/factor))

    def reduced(x):
        return x - min(reduction, dollar(.8*x))

    # M1SA lines 5-18, M1M line 11.
    gifts = min(r.charcash, dollar(.6*max(0, agi)))
    item = min(10000//factor, r.proptax) + r.mortgage + gifts
    ded = max(reduced(item), reduced(std) + dollar(.5*max(0, gifts-500)))
    threshold = [(199850,299750,149875,249800), (206050,309050,154525,257550),
                 (220650,330950,165475,275800), (232550,348850,174425,290700),
                 (239050,358550,179275,298800)][i][status]
    steps = max(0, ceil((agi-threshold)*factor/2500))
    dep = r.depx*exemption
    ded += max(0, dep-dollar(dep*.02*steps))
    # M1M line 12. 2022 p4 quoted in tests/cases/mn-worksheets.md.
    # 2024 Inflation Adjusted Amounts, 290.0132 subd. 26.
    start, cap = [(62710,4130), (64650 if initial else 64670,4260),
                  (69250,4560), (69250,4560), (69250,4560)][i]
    if joint or separate:
        start, cap = [(80270,5290), (82760 if initial else 82770,5450),
                      (88630,5840), (88630,5840), (88630,5840)][i]
        start, cap = start//factor, cap//factor
    alternate = max(0, cap-dollar(.2*max(0, agi-ss+dollar(r.gssi/2)-start)))
    simple = 0
    if i >= 2:
        cutoff = [(78000,100000), (82190,105380), (84490,108320)][i-2][joint or separate]
        simple = ss-dollar(.1*ss*max(0, ceil((agi*factor-cutoff)/4000)))
    ded += min(ss, max(simple, alternate))
    # M1R lines 1-13. Separate spouses assumed living together.
    if old and not separate:
        ded += max(0, (12000 if joint else 9600)-r.gssi+ss
                   - dollar(.5*max(0, agi-(18000 if old == 2 else 14500))))
    base = max(0, agi-ded)
    grid, _, _, _, marriage = tables(i)
    gross = rate_tax(i, status, base)
    if 100 <= base < (86800 if i == 4 else 90000):
        gross = grid[base//100*100][status]
    # Infer Schedule SE deduction from 1040 income less AGI (only adjustment).
    wages = r.pwages + r.swages
    adjustment = wages + r.pbusinc + r.intrec + r.dividends + r.pensions + ss + r.pui
    adjustment += max(-3000//factor, r.ltcg+r.stcg) - agi
    primary = max(0, r.pwages+r.pbusinc-adjustment)
    earned = max(0, wages+r.pbusinc-adjustment)
    # M1MA lines 1-19. Initially primary owned all retirement income.
    # Match TAXSIM's equal split to isolate the table calculation.
    retirement = r.pensions + ss
    share = 0 if initial else retirement//2
    lesser = min(primary+retirement-share, r.swages+share)
    first = [40000,42000,44000,47000,48000][i]
    credit = 0
    if joint and base >= first and lesser >= min(marriage):
        row = min(marriage) + (lesser-min(marriage))//2000*2000
        if row in marriage:
            cells = marriage[row]
            credit = cells[min(len(cells)-1, (base-first)//20000)]
        else:
            a = lesser-standard
            credit = max(0, gross-rate_tax(i,0,a)-rate_tax(i,0,base-a))
    work = credits(r, i, agi, earned, kids, joint, separate)
    # M1CD lines 1-9, Table 3 and worksheets for line 8 and newborns.
    n = min(2, sum(age < 13 for age in kids))
    expense = min(3000*n, r.childcare, primary, r.swages if joint else primary)
    if (initial or joint or i >= 2) and any(age < 1 for age in kids):
        expense = min(6000, min(3000, primary+r.swages) + (expense if n > 1 else 0))
    rate = max(.20, .35-.01*max(0, ceil((agi-15000)/2000)))
    excess = max(0, agi-[53630,55300,59210,62410,64150][i])
    care = 0 if separate else max(0, min(dollar(expense*rate), 600*n-dollar(.05*excess)
                                        if excess else 2100))
    # M1RENT lines 6-7 and dependent subtraction table.
    income = max(0, agi-exemption*bool(old)-dollar(exemption*[0,1.4,2.7,3.9,5][r.depx]))
    rent = renter(i, income, r.rentpaid)
    return max(0, gross-credit)-work-care-rent, base, gross, credit, work, care, rent


def compare(rows, results):
    for row, result in zip(rows, results, strict=True):
        r = SimpleNamespace(**row)
        for key in ("taxsimid", "year", "state"):
            if float(result[key]) != row[key]:
                raise ValueError(f"Unmatched {key} on {r.taxsimid}")
        agi = dollar(float(result["v10"]))
        ss = dollar(float(result["v12"]))
        before = calculate(r, agi, ss, initial=True)[0]
        tax, base, *detail = calculate(r, agi, ss)
        raw = float(result["siitax"])
        # Isolate M1. The 2023 direct payment and M1PR homeowner refund
        # are outside this return. Keep M1RENT, which is on M1REF.
        rebate = float(result["srebate"]) if r.state == 24 else 0
        home = float(result["v37"]) if r.state == 24 and r.proptax else 0
        actual = round(raw+rebate+home, 2)
        yield dict(id=r.taxsimid, year=r.year, state=r.state, agi=agi, ss=ss,
                   raw=raw, rebate=rebate, home=home, actual=actual, before=before,
                   form=tax, delta=round(actual-tax, 2), base=base,
                   **dict(zip(("gross", "marriage", "work", "care", "rent"), detail)))


if __name__ == "__main__":
    # An optional CSV argument replaces the synthetic draw with like inputs.
    rows = returns()
    if len(sys.argv) > 1:
        with open(sys.argv[1], newline="") as source:
            rows = [{k: float(v) if k.startswith("age") else int(v)
                     for k, v in row.items()} for row in csv.DictReader(source)]
    report = list(compare(rows, csv.DictReader(sys.stdin)))
    writer = csv.DictWriter(sys.stdout, report[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(report)
