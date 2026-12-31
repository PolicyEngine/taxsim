"""Emit the synthetic input on stdout."""

import csv
import random
import sys

r = random.Random(20270116)
pick = r.randint
out = csv.writer(sys.stdout, lineterminator="\n")
out.writerow("taxsimid year state mstat page sage depx age1 age2 age3 age4 pwages swages pbusinc intrec dividends ltcg stcg pensions gssi pui rentpaid proptax mortgage charcash childcare opt1 opt1v idtl".split())


def chance(p):
    return r.random() < p


for year in range(2021, 2026):
    for state in (21, 50):
        statuses = [1] * 40 + [2] * 36 + [6] * 4
        r.shuffle(statuses)
        earners = [True, False] * 18
        r.shuffle(earners)
        for i, status in enumerate(statuses):
            joint = status == 2
            age = pick(65, 85) if i < 20 else pick(19, 64)
            spouse = min(85, max(19, age + pick(-7, 7))) if joint else 0
            weights = [39 if joint else 65, 19, 16, 6, 2]
            n = r.choices(range(5), weights)[0] if 22 <= age <= 59 else 0
            kids = sorted(pick(0, min(age - 18, 17)) or .5 for _ in range(n))
            two = joint and earners.pop()
            pay = 0
            if two or chance(.29 if age >= 65 else .93):
                pay = pick(15000, 120000) if chance(.8) else pick(1, 14999) if chance(.55) else pick(120001, 249999)
            second = pick(1, min(115000, 250000 - pay)) if two else 0
            business = pick(-10000, 40000) if chance(.14) else 0
            interest = pick(1, 3200) if chance(.48) else 0
            div = pick(1, 6000) if chance(.28) else 0
            long = pick(-3000, 23000) if chance(.18) else 0
            short = pick(-2000, 6000) if chance(.09) else 0
            pension = pick(2500, 62000) if chance(.63 if age >= 62 else .035) else 0
            ss = pick(9500, 38000) if age >= 62 and chance(.91 if age >= 67 else .45) else 0
            ui = pick(500, 12500) if age < 67 and chance(.09) else 0
            rent = pick(5600, 29500) if chance(.64 if age < 35 else .28) else 0
            prop = 0 if rent else pick(1000, 9200)
            mortgage = pick(1500, 21000) if prop and chance(.36 if age >= 65 else .8) else 0
            gift = pick(10, 5500) if chance(.43) else 0
            care = pick(500, 13500) if kids and kids[0] < 13 and pay and (not joint or second) and chance(.45) else 0
            out.writerow([(year-2021)*160 + (state == 50)*80 + i+1, year, state, status,
                          age, spouse, n, *kids, *([0]*(4-n)), pay, second, business,
                          interest, div, long, short, pension, ss, ui, rent, prop,
                          mortgage, gift, care, 88, 1, 2])
