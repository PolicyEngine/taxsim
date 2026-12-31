"""Print synthetic returns. Frequencies are assumptions, not survey estimates."""

import csv
import random
import sys

rng = random.Random(20270118)
pick = rng.randint


def chance(p):
    return rng.random() < p


def wages(age):
    if chance(0.67 if age >= 65 else 0.045):
        return 0
    if chance(0.78):
        return pick(15000, 120000)
    return pick(1, 14999) if chance(0.55) else pick(120001, 250000)


def sample():
    for year in range(2021, 2026):
        for state in (11, 4):
            ages = [pick(19, 64) for _ in range(60)] + [pick(65, 85) for _ in range(20)]
            rng.shuffle(ages)
            statuses = [1] * 40 + [2] * 36 + [6] * 4
            rng.shuffle(statuses)
            earners = [True, False] * 18
            rng.shuffle(earners)
            for i, (age, status) in enumerate(zip(ages, statuses)):
                joint = status == 2
                spouse = min(85, max(19, age + pick(-8, 8))) if joint else 0
                pw = wages(age)
                sw = 0
                if joint and earners.pop():
                    pw = pw or pick(5000, 85000)
                    sw = pick(2000, min(120000, 250000 - pw))
                kids = []
                if age < 61 and chance(0.64 if joint else 0.41):
                    count = rng.choices([1, 2, 3, 4], [42, 36, 16, 6])[0]
                    kids = [pick(0, min(17, age - 18)) or 0.5 for _ in range(count)]
                owner = chance(0.74 if age > 40 else 0.47)
                business = pick(-7000, 30000) if chance(0.16) else 0
                invested = chance(0.28)
                care = min(kids, default=18) < 13 and chance(0.44)
                yield dict(
                    taxsimid=(year - 2021) * 160 + (state == 4) * 80 + i + 1,
                    year=year, state=state, mstat=status, page=age, sage=spouse,
                    depx=len(kids),
                    **{f"age{j + 1}": v for j, v in enumerate(kids + [0] * (4 - len(kids)))},
                    pwages=pw, swages=sw, pbusinc=business,
                    intrec=pick(1, 3000) if chance(0.49) else 0,
                    dividends=pick(1, 6500) if invested else 0,
                    ltcg=pick(1, 24000) if invested and chance(0.63) else 0,
                    stcg=pick(1, 4000) if invested and chance(0.28) else 0,
                    pensions=pick(2000, 62000) if age >= 60 and chance(0.62) else 0,
                    gssi=pick(10000, 33000) if age >= 62 and chance(0.84) else 0,
                    ui=pick(500, 12500) if age < 65 and chance(0.06) else 0,
                    rentpaid=0 if owner else pick(5400, 30000),
                    proptax=pick(600, 6500) if owner else 0,
                    mortgage=pick(1500, 22000) if owner and chance(0.7) else 0,
                    charcash=pick(20, 4800) if chance(0.46) else 0,
                    childcare=pick(500, 13500) if care else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


if __name__ == "__main__":
    rows = list(sample())
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
