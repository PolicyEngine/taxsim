"""Draw synthetic full-year resident returns and emit CSV on stdout."""

import csv
import random
import sys


def sample():
    rng = random.Random(20270121)
    draw = rng.randint

    def amount(prob, low, high):
        return draw(low, high) if rng.random() < prob else 0

    for year in range(2021, 2026):
        for state in (17, 19):
            statuses = [1] * 40 + [2] * 36 + [6] * 4
            rng.shuffle(statuses)
            senior = set(rng.sample(range(80), 20))
            dual = set(rng.sample([i for i, s in enumerate(statuses) if s == 2], 18))
            for i, status in enumerate(statuses):
                key = (year - 2021) * 160 + (state - 17) * 40 + i + 1
                age = draw(65, 85) if i in senior else draw(19, 64)
                spouse = max(19, min(85, age + draw(-7, 5))) if status == 2 else 0
                kids = 0
                if status != 6 and rng.random() < (0.06 if age >= 60 else 0.47):
                    kids = rng.choice([1, 1, 1, 1, 2, 2, 2, 3, 3, 4])
                ages = sorted(draw(0, min(age - 18, 17)) or 0.5 for _ in range(kids))
                wages = rng.choice([draw(1, 14999), draw(120001, 250000)]
                                   + [draw(15000, 120000)] * 7)
                if i not in dual and rng.random() < (0.65 if age >= 65 else 0.05):
                    wages = 0
                second = int(wages * rng.uniform(0.15, 0.5)) if i in dual else 0
                business = amount(0.14, -8000, 38000)
                owned = rng.random() < (0.8 if age >= 55 else 0.54)
                care = kids and ages[0] < 13 and (status == 1 or second) and wages
                yield dict(
                    taxsimid=key, year=year, state=state, mstat=status, page=age,
                    sage=spouse, depx=kids, **dict(zip(
                        ("age1", "age2", "age3", "age4"), ages + [0] * 4)),
                    pwages=wages-second, swages=second, pbusinc=business,
                    intrec=amount(0.48, 1, 2300), dividends=amount(0.25, 10, 5500),
                    ltcg=amount(0.17, -4000, 18000), stcg=amount(0.09, -2000, 5500),
                    pensions=amount(0.64 if age >= 60 else 0.018, 1500, 54000),
                    gssi=amount(0.93 if age >= 65 else 0.37, 8500, 34000)
                    if age >= 62 else 0, pui=amount(0.045, 500, 9500),
                    rentpaid=0 if owned else draw(4200, 26400),
                    proptax=draw(500, 6200) if owned else 0,
                    mortgage=amount(0.46 if age >= 65 else 0.78, 900, 17600)
                    if owned else 0, charcash=amount(0.51, 20, 3500),
                    childcare=amount(0.48, 700, 12400) if care else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


if __name__ == "__main__":
    rows = list(sample())
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
