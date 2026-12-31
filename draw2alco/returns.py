"""Synthetic returns in seed form. Run to print the input CSV."""

import csv
import random
import sys


def sample(seed=20270211):
    rng = random.Random(seed)
    draw = rng.randint

    def amount(chance, low, high):
        return draw(low, high) if rng.random() < chance else 0

    for block in range(10):
        separate = 33 + (block % 3 == 1)
        statuses = [1] * (300-separate) + [2] * 200 + [6] * separate
        rng.shuffle(statuses)
        seniors = rng.sample(range(500), 125)
        dual = rng.sample([i for i, s in enumerate(statuses) if s == 2], 100)
        order = rng.sample(range(500), 500)
        low, high = order[:50], order[50:100]
        big = rng.sample(order[50:], 167 - (block % 3 == 1))
        loss = rng.sample(range(500), 62 + block % 2)
        mixed = rng.sample(range(500), 63 - block % 2)
        for i, status in enumerate(statuses):
            age = draw(65, 90) if i in seniors else draw(18, 64)
            spouse = min(90, max(18, age + draw(-7, 7))) if status == 2 else 0
            chance = .04 if age >= 60 else .61 if spouse else .32
            n = rng.choice([1]*6 + [2]*5 + [3]*3 + [4, 5, 6]) if rng.random() < chance else 0
            ages = sorted(draw(60, 90) if rng.random() < .06 else
                          draw(0, min(24, age - 18)) or .5 for _ in range(n))
            wages = (draw(2, 14999) if i in low else draw(250001, 395000)
                     if i in high else draw(65000 if i in big else 15000,
                                            rng.choice([120000, 250000])))
            second = draw(1, wages - 1) if i in dual else 0
            owner = i in big or rng.random() < (.78 if age >= 45 else .49)
            business_loss = i in loss and rng.random() < .5
            sources = ["se", "ui"]
            if age >= 55:
                sources += ["pension"] * 3
            if age >= 62:
                sources += ["ss"] * 5
            active = {"se"} if business_loss else set()
            if i in mixed or active or rng.random() < (.95 if age >= 65 else .27):
                while len(active) < (2 if i in mixed else 1):
                    active.add(rng.choice(sources))
            care = n and ages[0] < 13 and wages and (status == 1 or second)
            yield dict(
                taxsimid=500 * block + i + 1, year=2021 + block // 2,
                state=(1, 6)[block % 2], mstat=status, page=age, sage=spouse,
                depx=n, **{f"age{k+1}": a for k, a in enumerate(ages + [0]*(6-n))},
                pwages=wages-second, swages=second,
                psemp=-draw(1, 6000) if business_loss else draw(1, 31000) if "se" in active else 0,
                intrec=amount(.53, 1, 2600), dividends=amount(.26, 1, 6300),
                ltcg=-draw(1, 1400) if i in loss and not business_loss else amount(.18, 1, 17000),
                stcg=0 if i in loss else amount(.09, 1, 3500),
                pensions=draw(1200, 46000) if "pension" in active else 0,
                gssi=draw(8000, 36000) if "ss" in active else 0,
                ui=draw(500, 12500) if "ui" in active else 0,
                rentpaid=0 if owner else draw(5400, 29000),
                proptax=draw(4500, 9500) if i in big else draw(400, 4500) if owner else 0,
                mortgage=draw(29000, 39000) if i in big else amount(.7 if owner else 0, 800, 9500),
                charcash=draw(7500, 14000) if i in big else amount(.45, 20, min(4800, wages//4+20)),
                childcare=amount(.44 if care else 0, 300, 12500),
                opt1=88, opt1v=1, idtl=2,
            )


if __name__ == "__main__":
    rows = list(sample())
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
