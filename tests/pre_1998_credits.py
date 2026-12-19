"""Compare two CSV executables on synthetic federal returns.

Run with python3 tests/pre_1998_credits.py build/main build/taxsim.
Use printed 1040 inputs (AGI, taxable benefits, regular tax, AMTI, AMT
and EIC) to isolate the credits from unrelated tax calculations.
IRS prior forms https://www.irs.gov/pub/irs-prior/ for each year
1987 through 1997, f2441, f1040sr, f6251 and f1040sd (1997).
"""
import csv
import io
import os
import random
import subprocess
import sys


def credits(row, federal):
    year, status, age, spouse, children, wages, second, benefits, gain, care = row
    joint = status == 2
    separate = status in (6, 66)
    agi, taxable_ss, taxable, amti, regular = (
        float(federal[key]) for key in ('v10', 'v12', 'v18', 'v26', 'v28')
    )
    # Form 6251 before the foreign tax credit. The generated incomes
    # stay below exemption phaseout and the second AMT bracket.
    exemption = (40000 if joint else 30000) if year < 1993 else (
        45000 if joint else 33750)
    if separate:
        exemption = 20000 if year < 1993 else 22500
    base = max(0, amti - exemption)
    rate = 0.21 if year <= 1990 else 0.24 if year <= 1992 else 0.26
    minimum = base * rate
    if year == 1997:
        # Schedule D line 36 and Form 6251 Part IV.
        top = 41200 if joint else 20600 if separate else 33050 if children else 24650
        special = min(gain, base)
        low = min(special, max(0, min(top, taxable) - max(0, taxable - gain)))
        minimum = (base - special) * rate + low * .10 + (special - low) * .20
    room = max(0, regular - minimum)
    # Form 2441 uses inclusive upper bounds.
    percent = 30 - sum(agi > upper for upper in range(10000, 30000, 2000))
    eligible = min(care, 2400 * min(children, 2), wages, second if joint else wages)
    first = 0 if separate else min(room, eligible * percent / 100)
    # Schedule R, Part III.
    count = (age >= 65) + (spouse >= 65)
    initial = 7500 if count == 2 else 5000
    reduction = max(0, agi - (10000 if joint else 7500)) / 2
    tentative = .15 * max(0, initial - benefits + taxable_ss - reduction)
    elderly = min(room - first, tentative) if count and not separate else 0
    return first, elderly


def run(exe, data):
    result = subprocess.run([exe], input=data, text=True, capture_output=True, check=True)
    if result.stderr or 'Error in TWN' in result.stdout:
        raise ValueError(result.stderr or 'Error in TWN')
    return csv.DictReader(io.StringIO(result.stdout))


def compare(year, count, main, head):
    if os.getenv('BATCH_CHECK'):
        subprocess.run(['sh', os.environ['BATCH_CHECK']], check=True,
                       stdout=subprocess.DEVNULL)
    rng = random.Random(year)
    draw = rng.randrange
    rows = []
    data = io.StringIO()
    out = csv.writer(data, lineterminator='\n')
    out.writerow('taxsimid year mstat page sage depx pwages swages gssi ltcg childcare '
                 'pensions mortgage proptax age1 age2 age3 state idtl opt1 opt1v'.split())
    for i in range(count):
        status = (1, 2, 3, 6, 8, 33, 66, 2, 1, 2)[i % 10]
        n = 0 if status in (8, 66) else draw(4)
        joint = status == 2
        row = (year, status, draw(30, 81), draw(30, 81) if joint else 0,
               n, draw(50, 2700) * 20, draw(50, 1200) * 10 if joint else 0,
               draw(5) * 500, draw(9) * 500, draw(13) * 500)
        rows.append(row)
        out.writerow([i + 1, *row, draw(7) * 500, draw(8) * 1000, draw(5) * 3000,
                      5 if n else 0, 7 if n >= 2 else 0, 9 if n >= 3 else 0, 0, 2, 30, 1])
    results = [run(exe, data.getvalue()) for exe in (main, head)]
    bad = [0, 0]
    regressions = changed = 0
    for row, a, b in zip(rows, *results, strict=True):
        assert a['taxsimid'] == b['taxsimid']
        if year >= 1998:
            if a != b:
                changed += 1
                _, status, age, spouse, *_ = row
                if not ((status == 2 and (age >= 65) != (spouse >= 65)) or
                        (status in (6, 66) and age >= 65)):
                    regressions += 1
            continue
        wrong = []
        for j, result in enumerate((a, b)):
            care, elderly = credits(row, result)
            tax = float(result['v28']) + float(result['v27']) - care - elderly - float(result['v25'])
            # Each input column is already rounded to cents.
            error = max(abs(float(result['fiitax']) - tax), abs(float(result['v24']) - care))
            wrong.append(round(error, 5) > .01)
            bad[j] += wrong[-1]
            if j and wrong[-1] and bad[j] <= 2:
                print('example', row, result['taxsimid'], result['fiitax'], tax, care, elderly)
        regressions += wrong[1] and not wrong[0]
    print(year, count, *bad, regressions, changed, flush=True)


if __name__ == '__main__':
    for year in range(1987, 2026):
        compare(year, 10000 if year < 1998 else 500, *sys.argv[1:])
