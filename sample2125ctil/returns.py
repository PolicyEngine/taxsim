"""Print the synthetic returns to stdout."""

import csv
import random
import sys

HEADER = (
    "taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,age4,"
    "pwages,swages,psemp,intrec,dividends,ltcg,stcg,pensions,gssi,"
    "pui,rentpaid,proptax,mortgage,charcash,childcare,opt1,opt1v,idtl"
)


def sample(seed=20270101):
    rng = random.Random(seed)
    draw = rng.randint

    def chance(p):
        return rng.random() < p

    def amount(p, low, high):
        return draw(low, high) if chance(p) else 0

    for year in range(2021, 2026):
        for state in (7, 14):
            # Randomly pair age and filing strata in each group of 80.
            statuses = [6] * 4 + [2] * 36 + [1] * 40
            rng.shuffle(statuses)
            couples = 0
            for j, status in enumerate(statuses):
                key = (year - 2021) * 160 + (state == 14) * 80 + j + 1
                age = draw(65, 85) if j < 20 else draw(19, 64)
                spouse = 0
                if status == 2:
                    couples += 1
                    spouse = min(85, max(19, age + draw(-6, 6)))
                n = 0
                if chance(.04 if age >= 60 else .62 if spouse else .36):
                    n = rng.choice([1, 1, 1, 2, 2, 2, 3, 4])
                kids = sorted(draw(1, min(age - 17, 17)) for _ in range(n))
                dual = spouse and couples % 2
                retired = age >= 65 and not dual
                wages = amount(.22 if retired else .94, 1, 250000)
                if wages and chance(.81):
                    wages = draw(15000, 120000)
                second = 0
                if dual:
                    wages = wages or draw(5000, 120000)
                    second = int(wages * rng.uniform(.15, .55))
                owner = chance(.76 if age >= 45 else .47)
                yield [
                    key, year, state, status, age, spouse, n, *kids, *([0] * (4 - n)),
                    wages - second, second, amount(.16, -8000, 33000),
                    amount(.58, 1, 2700), amount(.32, 1, 7000),
                    amount(.21, -6000, 24000), amount(.11, -4000, 7500),
                    amount(.72 if age >= 60 else .025, 2000, 55000),
                    amount(.90 if age >= 65 else .25 if age >= 62 else .015, 5000, 37000),
                    amount(.065, 300, 12000), 0 if owner else draw(4800, 32000),
                    draw(900, 15000) if owner else 0,
                    amount(.65, 1200, 22000) if owner else 0,
                    amount(.45, 50, 5500),
                    amount(.50, 500, 15000) if kids and kids[0] < 13 else 0,
                    88, 1, 2,
                ]


if __name__ == "__main__":
    print(HEADER)
    csv.writer(sys.stdout, lineterminator="\n").writerows(sample())
