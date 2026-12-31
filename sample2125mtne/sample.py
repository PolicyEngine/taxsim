"""Stratified synthetic sample. Frequencies are illustrative."""
import random

g = random.Random(20270123)
draw = g.randint


def chance(p):
    return g.random() < p


def rows():
    for year in range(2021, 2026):
        for state in (27, 28):
            for i in range(80):
                status = 6 if i < 4 else 2 if i < 40 else 1
                age = draw(65, 85) if i % 4 == 0 else draw(19, 64)
                spouse = max(19, min(85, age + draw(-6, 6))) if status == 2 else 0
                kids = [0] * 4
                n = 0
                if chance(.05 if age > 59 else .64 if spouse else .35):
                    n = g.choices([1, 2, 3, 4], [45, 35, 15, 5])[0]
                    for k in range(n):
                        kids[k] = draw(0, min(age - 17, 17)) or .5
                wages = int(g.triangular(0, 150000, 43000))
                if chance(.11):
                    wages = draw(120001, 250000)
                if chance(.72 if age >= 65 else .07):
                    wages = 0
                second = int(wages * g.uniform(.2, .5)) if spouse and i % 2 else 0
                business = draw(-8000, 32000) if chance(.15) else 0
                owner = chance(.8 if age >= 55 else .53)
                rent = 0 if owner else draw(450, 2200) * 12
                prop = draw(700, 7800) if owner else 0
                mortgage = draw(1200, 18000) if owner and chance(.45 if age >= 65 else .8) else 0
                care = 0
                if any(0 < a < 13 for a in kids) and wages and (second or not spouse) and chance(.42):
                    care = draw(800, 13000)
                yield (
                    160 * (year - 2021) + 80 * (state - 27) + i + 1,
                    year, state, status, age, spouse, n, *kids, wages - second, second,
                    business, int(g.random() ** 3 * 4500) if chance(.55) else 0,
                    draw(50, 5600) if chance(.27) else 0,
                    draw(-3000, 22000) if chance(.21) else 0,
                    draw(-1500, 4500) if chance(.09) else 0,
                    draw(3500, 54000) if age >= 58 and chance(.56) else 0,
                    draw(9500, 36000) if age >= 62 and chance(.86) else 0,
                    draw(500, 9000) if age < 65 and chance(.055) else 0,
                    rent, prop, mortgage, draw(100, 6500) if chance(.42) else 0,
                    care, 88, 1, 2,
                )


if __name__ == "__main__":
    print("taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,age4,pwages,swages,"
          "pbusinc,intrec,dividends,ltcg,stcg,pensions,gssi,pui,rentpaid,proptax,"
          "mortgage,charcash,childcare,opt1,opt1v,idtl")
    for row in rows():
        print(*row, sep=",")
