"""Print synthetic returns to standard output."""
import csv
import random
import sys


def sample():
    rng = random.Random(20270199)
    rand = rng.randint

    def chance(p):
        return rng.random() < p

    for year in range(2021, 2026):
        statuses = [6] * 8 + [2] * 64 + [1] * 88
        rng.shuffle(statuses)
        seniors = rng.sample(range(160), 40)
        earners = rng.sample([i for i, m in enumerate(statuses) if m == 2], 32)
        for i, m in enumerate(statuses):
            age = rand(65, 85) if i in seniors else rand(19, 64)
            spouse = min(85, max(19, age + rand(-7, 7))) if m == 2 else 0
            kids = []
            if 23 <= age < 61 and chance(.68 if spouse else .42):
                n = rng.choices(range(1, 5), [44, 36, 15, 5])[0]
                kids = sorted(rng.sample(range(1, min(19, age - 17)), n))
            retired = age >= 65
            wages = rand(15000, 120000) if chance(.76) else (
                rand(1, 14999) if chance(.55) else rand(120001, 250000))
            if i not in earners and chance(.79 if retired else .09):
                wages = 0
            second = int(wages * rng.uniform(.12, .6)) if i in earners else 0
            se = rand(-8500, 35000) if chance(.14) else 0
            owner = chance(.76 if retired else .56)
            yield dict(
                taxsimid=(year - 2021) * 160 + i + 1, year=year, state=0,
                mstat=m, page=age, sage=spouse, depx=len(kids),
                **{f"age{k+1}": a for k, a in enumerate(kids + [0]*(4-len(kids)))},
                pwages=wages-second, swages=second, psemp=se,
                intrec=int(5000*rng.random()**3) if chance(.49) else 0,
                dividends=rand(50, 6000) if chance(.25) else 0,
                ltcg=rand(-6000, 22000) if chance(.17) else 0,
                stcg=rand(-5000, 5500) if chance(.09) else 0,
                pensions=rand(2500, 61000) if chance(.69 if retired else .05) else 0,
                gssi=rand(9000, 42000) if age >= 62 and chance(.9) else 0,
                ui=rand(500, 13000) if chance(.11 if year == 2021 else .04) else 0,
                rentpaid=0 if owner else rand(5000, 32000),
                proptax=rand(650, 12500) if owner else 0,
                mortgage=rand(1000, 21000) if owner and chance(.65) else 0,
                charcash=rand(20, 4200) if chance(.37) else 0,
                childcare=rand(400, 15500) if kids and kids[0]<13 and chance(.4) else 0,
                opt1=88, opt1v=1, idtl=2)


if __name__ == "__main__":
    rows = list(sample())
    out = csv.DictWriter(sys.stdout, rows[0], lineterminator="\n")
    out.writeheader()
    out.writerows(rows)
