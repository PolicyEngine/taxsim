"""Synthetic returns in seed form. Run to print the input CSV."""

import csv
import random
import sys


def sample(seed=20270100, first=False):
    rng = random.Random(seed)
    draw = rng.randint

    def amount(chance, low, high):
        return draw(low, high) if rng.random() < chance else 0

    for block in range(10):
        statuses = [1] * 44 + [2] * 32 + [6] * 4
        rng.shuffle(statuses)
        seniors = rng.sample(range(80), 20)
        dual = rng.sample([i for i, s in enumerate(statuses) if s == 2], 16)
        for i, status in enumerate(statuses):
            age = draw(65, 85) if i in seniors else draw(19, 64)
            spouse = min(85, max(19, age + draw(-7, 7))) if status == 2 else 0
            chance = .04 if age >= 60 else .61 if spouse else .32
            n = rng.choice([1, 1, 1, 1, 2, 2, 2, 3, 3, 4]) if rng.random() < chance else 0
            ages = sorted(draw(0, min(17, age - 18)) for _ in range(n))
            # Zero means an unused slot. See check.for:135 and doc/federal-eitc.md.
            if not first:
                ages = [max(1, a) for a in ages]
            wages = amount(.27 if age >= 65 else .94, 1, 250000)
            if wages and rng.random() < .77:
                wages = draw(15000, 120000)
            if i in dual and wages < 2:
                wages = draw(15000, 120000)
            second = draw(1, wages - 1) if i in dual else 0
            owner = rng.random() < (.78 if age >= 45 else .49)
            care = n and ages[0] < 13 and wages and (status == 1 or second)
            yield dict(
                taxsimid=80 * block + i + 1, year=2021 + block // 2,
                state=(1, 6)[block % 2], mstat=status, page=age, sage=spouse,
                depx=n, **{f"age{k+1}": a for k, a in enumerate(ages + [0]*(4-n))},
                pwages=wages-second, swages=second, psemp=amount(.16, -6000, 31000),
                intrec=amount(.53, 1, 2600), dividends=amount(.26, 1, 6300),
                ltcg=amount(.18, -2500, 17000), stcg=amount(.09, -1500, 3500),
                pensions=amount(.64 if age >= 65 else .21 if age >= 55 else 0,
                                1200, 46000),
                gssi=amount(.89 if age >= 65 else .23 if age >= 62 else 0,
                            8000, 36000),
                ui=amount(.06 if wages else .02, 500, 12500),
                rentpaid=0 if owner else draw(5400, 29000),
                proptax=draw(400, 7000) if owner else 0,
                mortgage=amount(.7 if owner else 0, 800, 18500),
                charcash=amount(.45, 20, 4800),
                childcare=amount(.44 if care else 0, 300, 12500),
                opt1=88, opt1v=1, idtl=2,
            )


if __name__ == "__main__":
    rows = list(sample())
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
