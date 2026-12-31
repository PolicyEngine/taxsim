"""Synthetic full-year residents. CSV on stdout."""
import csv
import random
import sys


def returns(seed=20270103):
    rng = random.Random(seed)
    draw = rng.randint

    def sometimes(p, low, high):
        return draw(low, high) if rng.random() < p else 0

    for year in range(2021, 2026):
        for state in (24, 34):
            statuses = [1] * 42 + [2] * 34 + [6] * 4
            rng.shuffle(statuses)
            seniors = [True] * 20 + [False] * 60
            rng.shuffle(seniors)
            couples = 0
            for i, status in enumerate(statuses):
                joint = status == 2
                couples += joint
                age = draw(65, 85) if seniors[i] else draw(19, 64)
                spouse = min(85, max(19, age + draw(-7, 7))) if joint else 0
                children = []
                if 21 <= age <= 60 and rng.random() < (.66 if joint else .39):
                    count = rng.choices([1, 2, 3, 4], [43, 36, 15, 6])[0]
                    youngest = draw(max(0, age - 46), min(18, age - 19))
                    children = [youngest]
                    while len(children) < count:
                        older = children[-1] + draw(1, 4)
                        if older > min(18, age - 18):
                            break
                        children.append(older)
                wages = int(rng.triangular(0, 250000 if rng.random() < .21 else 120000, 42000))
                if rng.random() < (.73 if seniors[i] else .055):
                    wages = 0
                if joint and couples % 2 == 0:
                    wages = wages or draw(4000, 90000)
                    second = int(wages * rng.uniform(.15, .7))
                else:
                    second = 0
                retired = age >= 62
                owner = rng.random() < (.78 if joint or retired else .46)
                # TAXSIM reserves zero for unknown age. Newborns are under one.
                ages = [age or .5 for age in children] + [0] * (4 - len(children))
                yield dict(
                    taxsimid=(year - 2021) * 160 + (state - 24) * 8 + i + 1,
                    year=year, state=state, mstat=status, page=age, sage=spouse,
                    depx=len(children), age1=ages[0], age2=ages[1], age3=ages[2], age4=ages[3],
                    pwages=wages - second, swages=second,
                    pbusinc=sometimes(.14, -7000, 32000),
                    intrec=sometimes(.48, 1, 1900), dividends=sometimes(.24, 1, 4500),
                    ltcg=sometimes(.17, -4000, 18000), stcg=sometimes(.08, -3000, 4000),
                    pensions=sometimes(.64 if retired else .035, 2000, 52000),
                    gssi=sometimes(.93 if age >= 65 else .23, 10500, 41000) if retired else 0,
                    pui=sometimes(.055, 500, 12000) if not retired else 0,
                    rentpaid=0 if owner else draw(6500, 26500),
                    proptax=draw(900, 8500) if owner else 0,
                    mortgage=sometimes(.68, 1600, 15900) if owner else 0,
                    charcash=sometimes(.48, 50, 4800),
                    childcare=sometimes(.48, 900, 12500) if children and youngest < 13
                    and wages and (not joint or second) else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


if __name__ == "__main__":
    rows = list(returns())
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
