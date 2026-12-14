"""Compare a state-year grid one state at a time, never writing the grid."""
from collections import Counter
from decimal import Decimal
from itertools import product
from pathlib import Path
import csv
import io
import subprocess
import sys

main, head, bounds = sys.argv[1:4]
cases = Path("tests/cases/state-property-credits-standard-pass.csv")
states = "US AL AK AZ AR CA CO CT DE DC FL GA HI ID IL IN IA KS KY LA ME MD MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC SD TN TX UT VT VA WA WV WI WY".split()
affected = set("AZ CA CO CT IL IN KS ME MA MI MO MT NJ NM NY OK RI VT WI".split())
wages = {
    "AZ": (1500, 3000, 3700, 5000), "CO": (3000, 5000, 6200, 7350),
    "CT": (18000, 30000, 40000, 55000), "IL": (3000, 18000, 40000, 90000),
    "IN": (2400, 4600, 16000, 30000), "KS": (3000, 5500, 15000, 22000),
    "ME": (4000, 10000, 20000, 30000), "MA": (15000, 30000, 40000, 60000),
    "MI": (12000, 20000, 30000, 50000), "MO": (8000, 14400, 20000, 28000),
    "MT": (8000, 20000, 30000, 40000), "NJ": (1500, 7000, 15000, 30000, 46000),
    "NM": (3000, 9000, 14000, 15950), "NY": (4000, 10000, 14000, 17000),
    "OK": (3000, 6000, 10000, 11900), "RI": (6000, 12000, 20000, 29000),
    "VT": (3800, 10000, 20000, 30000), "WI": (4000, 8000, 18000, 40000),
    "CA": (12000, 25000, 40000, 60000),
}
default = (4000, 12000, 25000, 40000)
header = "taxsimid,year,state,mstat,page,pwages,proptax,mortgage,rentpaid,idtl\n"

def run(exe, data):
    result = subprocess.run([exe], input=data, text=True, capture_output=True)
    lines = result.stdout.splitlines()
    if (result.returncode or not lines or len(lines) != data.count("\n")
            or not lines[0].startswith("taxsimid,")):
        raise RuntimeError((exe, result.returncode, len(lines), data[:150],
                            result.stderr[-500:], result.stdout[-500:]))
    return lines

def total(row):
    return int(100 * (Decimal(row[3]) + Decimal(row[4])))

def examples():
    data = cases.read_text()
    for name, exe in [("BASE",main), ("HEAD",head)]:
        lines = run(exe, data)
        for line in lines:
            print(name, line)
    rows = data.splitlines()
    bad = []
    for item, row in zip(rows[1:], lines[1:], strict=True):
        try:
            solo = run(bounds, rows[0]+"\n"+item+"\n")
            if solo[1] != row:
                print("BOUNDS_DIFFERENCE", item, solo[1])
                bad.append(item)
        except RuntimeError as exc:
            print("BOUNDS_ERROR", item, str(exc))
            bad.append(item)
    print("BOUNDS", len(rows)-1, "bad", len(bad))
    return bad

def grid(code, state):
    # Tax without rent, rent without tax, neither, and California mixed inputs.
    housing = [(p, 0) for p in (0, 100, 600, 1000, 2000, 2500, 3000, 4000, 5000, 6000, 7000)]
    housing += [(0, 4800), (0, 12000)]
    if state == "CA":
        housing += [(600, 12000), (4000, 12000)]
    for year, age, pay, (tax, rent), loan in product(
            range(1977,2026), (40,65,72), wages.get(state, default), housing, (0,30000)):
        if state == "WV" and 2008 <= year <= 2015 and age >= 65 and tax:
            continue
        yield f"{year},{code},1,{age},{pay},{tax},{loan},{rent},2"

bad = examples()
for exe in (main,head):
    print("WI_INTEREST",exe,run(exe,header+"1,2024,50,1,40,160000,0,4000,0,2\n2,2024,50,1,40,160000,0,0,0,2\n")[1:])
grand = Counter()
unplanned = []
rises = Counter()
samples = {}
for code, state in enumerate(states):
    inputs = [f"{n},{r}" for n,r in enumerate(grid(code,state),1)]
    data = header+"\n".join(inputs)+"\n"
    x = run(main, data)
    y = run(head, data)
    assert x[0] == y[0]
    columns = next(csv.reader([x[0]]))
    stats = Counter(rows=len(inputs))
    for n, (request, a, b) in enumerate(zip(inputs, x[1:], y[1:], strict=True),1):
        assert a.startswith(f"{n}.,") and b.startswith(f"{n}.,")
        if a == b:
            continue
        old, new = a.split(","), b.split(",")
        assert len(old) == len(new) == len(columns)
        diff = total(new)-total(old)
        stats['changed'] += 1
        stats['down' if diff < 0 else 'up' if diff else 'flat'] += 1
        stats['federal'] += old[3] != new[3]
        stats['state'] += old[4] != new[4]
        stats['cents'] += diff
        _, year, _, _, age, income, prop, loan, rent, _ = request.split(',')
        group = 'mixed' if int(prop)*int(rent) else 'owner' if int(prop) else 'renter' if int(rent) else 'neither'
        stats[group] += 1
        if state not in affected and state not in unplanned:
            unplanned.append(state)
            print("UNEXPECTED", request, a, b)
        if diff > 0:
            if state=="NJ":
                category = "old nonfiler" if int(year) <= 2020 else "worksheet"
                assert (int(year) <= 2020 and int(income) <= 10000 and age=="40") or (int(year) >= 2021 and diff==4000), (request,a,b)
            elif state=="IN":
                category = "ATR"
                assert year=="2012" and Decimal(old[40])-Decimal(new[40])==111, (request,a,b)
            elif state=="CA":
                category = "owner exclusion"
                assert group=="mixed" and diff<=6000
            else:
                category = "other"
            key = (state,group,loan,category)
            rises[key] += 1
            samples.setdefault(key, [year,year,diff,diff,request,a,b])
            z = samples[key]
            z[:4] = [min(z[0],year),max(z[1],year),min(z[2],diff),max(z[3],diff)]
            if rises[key] <= 1:
                print("RISE", request, diff, [(k,u,v) for k,u,v in zip(columns,old,new) if u!=v])
    fields = 'rows changed down flat up federal state cents owner renter mixed neither'.split()
    print("GRID",state,*(stats[k] for k in fields),flush=True)
    grand.update(stats)
for key,num in sorted(rises.items()):
    print("RISES",key,num,*samples[key][:4])
print("TOTAL_GRID",*(grand[k] for k in fields))
if bad or unplanned:
    sys.exit(1)
