"""Print the synthetic returns to stdout."""

import csv
import random
import sys

HEADER = (
    "taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,age4,age5,age6,"
    "pwages,swages,psemp,intrec,dividends,ltcg,stcg,pensions,gssi,"
    "pui,rentpaid,proptax,mortgage,charcash,childcare,opt1,opt1v,idtl"
)


def sample(seed=20270212):
    rng = random.Random(seed)
    draw = rng.randint

    def chance(p):
        return rng.random() < p

    def amount(p, low, high):
        return draw(low, high) if chance(p) else 0

    def group(size):
        return set(rng.sample(range(500), size))

    for year in range(2021, 2026):
        for state in (7, 14):
            cell = (year - 2021) * 2 + (state == 14)
            separate = 33 + (cell % 3 == 1)
            statuses = [6] * separate + [2] * 225 + [1] * (275 - separate)
            rng.shuffle(statuses)
            tails = rng.sample(range(500), 100)
            losses = group(62 + cell % 2)
            mixed = group(63 - cell % 2)
            large = group(167 - (cell % 3 == 1))
            for j, status in enumerate(statuses):
                key = cell * 500 + j + 1
                age = draw(18, 90)
                spouse = min(90, max(18, age + draw(-6, 6))) if status == 2 else 0
                n = 0
                if chance(.10 if age >= 60 else .62 if spouse else .36):
                    n = rng.choice([1, 1, 1, 2, 2, 2, 3, 4, 5, 6])
                kids = sorted(
                    draw(60, 95) if chance(.10) else (draw(0, min(age - 17, 24)) or .5)
                    for _ in range(n)
                )
                if j in tails[:50]:
                    wages = draw(0, 14999)
                elif j in tails[50:]:
                    wages = draw(250001, 720000)
                else:
                    wages = draw(15000, 120000 if chance(.81) else 250000)
                second = int(wages * rng.uniform(.15, .55)) if spouse and chance(.5) else 0
                business_loss = j in losses and chance(.5)
                sources = [0] if business_loss else []
                count = rng.choice([2, 2, 2, 3, 4]) if j in mixed else int(
                    business_loss or chance(.95 if age >= 65 else .28)
                )
                while len(sources) < count:
                    pool = [0, 1, 1, 2, 2, 2, 3] if age >= 65 else [0, 0, 0, 1, 3]
                    sources.append(rng.choice([i for i in pool + [2] if i not in sources]))
                owner = j in large or chance(.55)
                stock_loss = j in losses and not business_loss
                yield [
                    key, year, state, status, age, spouse, n, *kids, *([0] * (6 - n)),
                    wages - second, second,
                    -draw(1, 40000) if business_loss else draw(1, 45000) if 0 in sources else 0,
                    amount(.58, 1, 2700), amount(.32, 1, 7000),
                    -draw(1, 30000) if stock_loss else amount(.21, 1, 24000),
                    0 if stock_loss else amount(.11, 1, 7500),
                    draw(2000, 65000) if 1 in sources else 0,
                    draw(5000, 37000) if 2 in sources else 0,
                    draw(300, 12000) if 3 in sources else 0,
                    0 if owner else draw(4800, 32000),
                    draw(900, 15000) if owner else 0,
                    draw(34000, 45000) if j in large else amount(.65, 1200, 22000) if owner else 0,
                    draw(2000, 12000) if j in large else amount(.45, 50, 5500),
                    amount(.50, 500, 15000) if kids and kids[0] < 13 else 0,
                    88, 1, 2,
                ]


if __name__ == "__main__":
    print(HEADER)
    csv.writer(sys.stdout, lineterminator="\n").writerows(sample())
