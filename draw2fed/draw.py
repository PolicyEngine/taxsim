"""Print synthetic returns to standard output."""
import csv
import random
import sys


def sample():
    rng = random.Random(20270217)
    rand = rng.randint

    def chance(p):
        return rng.random() < p

    for year in range(2021, 2026):
        separate = 66 + (year % 3 != 0)
        statuses = [6] * separate + [2] * 400 + [1] * (600-separate)
        rng.shuffle(statuses)
        seniors = rng.sample(range(1000), 250)
        earners = rng.sample([i for i, m in enumerate(statuses) if m == 2], 200)
        bands = rng.sample(range(1000), 200)
        losses = rng.sample(range(1000), 125)
        mixed = rng.sample(range(1000), 125)
        large = rng.sample(range(1000), 333 + (year % 3 == 0))
        for i, m in enumerate(statuses):
            age = rand(65, 90) if i in seniors else rand(18, 64)
            spouse = min(90, max(18, age + rand(-7, 7))) if m == 2 else 0
            kids = []
            if 23 <= age < 61 and chance(.68 if spouse else .42):
                n = rng.choices(range(1, 7), [36, 30, 16, 9, 6, 3])[0]
                kids = rng.sample([.5, *range(1, min(25, age-16))], n)
            if age < 65 and len(kids) < 6 and chance(.1):
                kids.append(rand(max(60, age+16), 92))
            kids.sort()
            retired = age >= 65
            wages = (rand(0, 14999) if i in bands[:100] else
                     rand(250001, 330000) if i in bands else
                     rand(15000, 120000) if chance(.8) else rand(120001, 250000))
            second = int(wages * rng.uniform(.12, .6)) if i in earners else 0
            sources = ["se", "ui", "pension"] + (["ss"] if age >= 62 else [])
            chosen = (rng.sample(sources, rand(2, len(sources))) if i in mixed
                      else [rng.choice(sources)] if chance(.94 if retired else .32) else [])
            loss = i in losses and "se" in chosen
            se = -rand(500, 18000) if loss else rand(500, 35000) if "se" in chosen else 0
            big = i in large
            owner = big or chance(.56)
            yield dict(
                taxsimid=(year - 2021) * 1000 + i + 1, year=year, state=0,
                mstat=m, page=age, sage=spouse, depx=len(kids),
                **{f"age{k+1}": a for k, a in enumerate(kids + [0]*(6-len(kids)))},
                pwages=wages-second, swages=second, psemp=se,
                intrec=int(5000*rng.random()**3) if chance(.49) else 0,
                dividends=rand(50, 6000) if chance(.25) else 0,
                ltcg=-rand(500, 18000) if i in losses and not loss else rand(1, 22000) if chance(.17) else 0,
                stcg=rand(1, 5500) if i not in losses and chance(.09) else 0,
                pensions=rand(2500, 61000) if "pension" in chosen else 0,
                gssi=rand(9000, 42000) if "ss" in chosen else 0,
                ui=rand(500, 13000) if "ui" in chosen else 0,
                rentpaid=0 if owner else rand(5000, 32000),
                proptax=rand(6500, 17000) if big else rand(650, 4800) if owner else 0,
                mortgage=rand(29000, 41000) if big else rand(1000, 5500) if owner else 0,
                charcash=rand(2500, 8500) if big else rand(20, 2100) if chance(.37) else 0,
                childcare=rand(400, 15500) if kids and kids[0]<13 and chance(.4) else 0,
                opt1=88, opt1v=1, idtl=2)


if __name__ == "__main__":
    rows = list(sample())
    out = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    out.writeheader()
    out.writerows(rows)
