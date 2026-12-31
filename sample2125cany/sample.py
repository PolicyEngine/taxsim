"""Print synthetic TAXSIM inputs to stdout."""

import csv
import random
import sys


def sample():
    rng = random.Random(20270115)
    draw = rng.randint
    chance = rng.random
    for year in range(2021, 2026):
        for state in (5, 33):
            statuses = [1] * 44 + [2] * 32 + [6] * 4
            rng.shuffle(statuses)
            for i, status in enumerate(statuses):
                joint = status == 2
                age = draw(65, 85) if i % 4 == 0 else draw(19, 64)
                spouse = max(19, min(85, age + draw(-8, 8))) if joint else 0
                children = 0
                if 22 <= age <= 60 and chance() < (0.68 if joint else 0.42):
                    children = rng.choices([1, 2, 3, 4], [45, 35, 15, 5])[0]
                ages = sorted(draw(0, min(age - 18, 17)) or 0.5 for _ in range(children))
                retired = age >= 65 and chance() < 0.72
                wage = draw(15000, 120000) if chance() < 0.76 else draw(0, 250000)
                if retired or chance() < 0.05:
                    wage = 0
                second = int(wage * rng.uniform(0.2, 0.55)) if joint and chance() < 0.5 else 0
                business = draw(-6000, 32000) if chance() < 0.14 else 0
                owner = chance() < (0.73 if age > 45 else 0.43)
                care = ages and ages[0] < 13 and wage and (second or not joint)
                yield [
                    (year - 2021) * 160 + (state == 33) * 80 + i + 1,
                    year, state, status, age, spouse, children, *ages, *([0] * (4 - children)),
                    wage - second, second, business,
                    draw(1, 2200) if chance() < 0.5 else 0,
                    draw(1, 5000) if chance() < 0.27 else 0,
                    draw(1, 18000) if chance() < 0.17 else 0,
                    draw(1, 6000) if chance() < 0.08 else 0,
                    draw(3000, 60000) if age >= 60 and chance() < 0.65 else 0,
                    draw(9000, 36000) if age >= 62 and chance() < 0.84 else 0,
                    draw(500, 9000) if not retired and chance() < 0.055 else 0,
                    0 if owner else draw(7200, 36000),
                    draw(1500, 12500) if owner else 0,
                    draw(2000, 18000) if owner and chance() < 0.68 else 0,
                    draw(50, 4500) if chance() < 0.41 else 0,
                    draw(1000, 15500) if care and chance() < 0.42 and status != 6 else 0,
                    88, 1, 2,
                ]


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(
        "taxsimid year state mstat page sage depx age1 age2 age3 age4 pwages swages "
        "pbusinc intrec dividends ltcg stcg pensions gssi pui rentpaid proptax "
        "mortgage charcash childcare opt1 opt1v idtl".split()
    )
    writer.writerows(sample())
