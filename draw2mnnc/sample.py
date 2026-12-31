"""Synthetic full-year residents. CSV on stdout."""
import csv
import random
import sys


def returns(seed=20270214):
    rng = random.Random(seed)
    draw = rng.randint

    def sometimes(p, low, high):
        return draw(low, high) if rng.random() < p else 0

    for year in range(2021, 2026):
        for state in (24, 34):
            group = (year - 2021) * 2 + (state == 34)
            separate = 33 + (group % 3 == 1)
            statuses = [1] * (260 - separate) + [2] * 240 + [6] * separate
            rng.shuffle(statuses)
            def pick(n):
                return set(rng.sample(range(500), n))

            seniors = pick(110)
            losses = pick(62 + group % 2)
            mixed = pick(63 - group % 2)
            large = pick(167 - (group % 3 == 1))
            ranks = rng.sample(range(500), 500)
            couples = 0
            for i, status in enumerate(statuses):
                joint = status == 2
                couples += joint
                age = draw(65, 90) if i in seniors else draw(18, 64)
                spouse = min(90, max(18, age + draw(-7, 7))) if joint else 0
                children = []
                if 21 <= age <= 66 and rng.random() < (.66 if joint else .39):
                    count = rng.choices(range(1, 7), [32, 30, 16, 10, 7, 5])[0]
                    youngest = draw(max(0, age - 46), min(24, age - 19))
                    children = [youngest]
                    while len(children) < count:
                        older = children[-1] + draw(1, 4)
                        if older > min(24, age - 18):
                            break
                        children.append(older)
                if age <= 70 and len(children) < 6 and rng.random() < .09:
                    children.append(draw(max(60, age + 18), 95))
                wages = (draw(0, 14999) if ranks[i] < 50 else draw(250001, 460000)
                         if ranks[i] >= 450 else int(rng.triangular(15000, 230000, 42000)))
                if joint and couples % 2 == 0:
                    second = int(wages * rng.uniform(.15, .7))
                else:
                    second = 0
                retired = age >= 62
                owner = i in large or rng.random() < (.55 if joint or retired else .33)
                business = -draw(100, 16000) if i in losses and draw(0, 1) else 0
                shares = -draw(100, 13000) if i in losses and not business else sometimes(.17, 1, 18000)
                sources = [0, 1, 2] if retired else [0, 2, 3]
                if business:
                    sources.remove(2)
                count = draw(2, len(sources)) if i in mixed else int(not business and rng.random() < (.9 if retired else .3))
                selected = rng.sample(sources, count)
                # TAXSIM reserves zero for unknown age. Newborns are under one.
                ages = [a or .5 for a in children] + [0] * (6 - len(children))
                yield dict(
                    taxsimid=group * 500 + i + 1,
                    year=year, state=state, mstat=status, page=age, sage=spouse,
                    depx=len(children), age1=ages[0], age2=ages[1], age3=ages[2], age4=ages[3],
                    age5=ages[4], age6=ages[5],
                    pwages=wages - second, swages=second,
                    pbusinc=business or (draw(500, 42000) if 2 in selected else 0),
                    intrec=sometimes(.48, 1, 1900), dividends=sometimes(.24, 1, 4500),
                    ltcg=shares, stcg=sometimes(.08, 1, 4000) if shares >= 0 else 0,
                    pensions=draw(2000, 52000) if 0 in selected else 0,
                    gssi=draw(10500, 41000) if 1 in selected else 0,
                    pui=draw(500, 12000) if 3 in selected else 0,
                    rentpaid=0 if owner else draw(6500, 26500),
                    proptax=draw(4000, 15000) if i in large else draw(900, 3500) if owner else 0,
                    mortgage=draw(19000, 34000) if i in large else sometimes(.68, 1000, 4500) if owner else 0,
                    charcash=draw(7200, 15000) if i in large else sometimes(.48, 50, 2300),
                    childcare=sometimes(.48, 900, 12500) if children and children[0] < 13
                    and wages and (not joint or second) else 0,
                    opt1=88, opt1v=1, idtl=2,
                )


if __name__ == "__main__":
    rows = list(returns())
    if "--cases" in sys.argv:
        ids = {int(r["id"]) for r in csv.DictReader(sys.stdin)
               if "difference" in r["flags"].split("|")}
        rows = [r for r in rows if r["taxsimid"] in ids]
    writer = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
