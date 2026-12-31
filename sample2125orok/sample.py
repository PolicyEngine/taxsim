"""Print the synthetic returns in TAXSIM input order."""

import csv
import random
import sys

HEADER = [
    "taxsimid", "year", "state", "mstat", "page", "sage", "depx",
    "age1", "age2", "age3", "age4", "pwages", "swages", "psemp",
    "intrec", "dividends", "ltcg", "stcg", "pensions", "gssi", "ui",
    "rentpaid", "proptax", "mortgage", "charcash", "childcare",
    "opt1", "opt1v", "idtl",
]


def draw():
    rng = random.Random(20270119)
    pick = rng.randint

    def occasional(chance, low, high):
        return pick(low, high) if rng.random() < chance else 0

    for year in range(2021, 2026):
        for state in (37, 38):
            ages = [pick(19, 64) for _ in range(60)] + [pick(65, 85) for _ in range(20)]
            rng.shuffle(ages)
            statuses = [1] * 42 + [2] * 34 + [6] * 4
            rng.shuffle(statuses)
            earners = [True, False] * 17
            rng.shuffle(earners)
            for i, (age, status) in enumerate(zip(ages, statuses)):
                joint = status == 2
                spouse = min(85, max(19, age + pick(-6, 6))) if joint else 0
                two = joint and earners.pop()
                n = 0
                if 22 <= age <= 59 and rng.random() < (0.57 if joint else 0.34):
                    n = rng.choices([1, 2, 3, 4], [42, 36, 16, 6])[0]
                kids = [pick(0, min(17, age - 19)) or 0.5 for _ in range(n)]
                wages = rng.choices(
                    [0, pick(1, 14999), pick(15000, 120000), pick(120001, 250000)],
                    [58, 18, 21, 3] if age >= 65 else [4, 10, 71, 15],
                )[0]
                if two:
                    wages = max(2, wages or pick(5000, 120000))
                second = pick(1, wages // 2) if two else 0
                owner = rng.random() < (0.75 if age >= 45 else 0.46)
                care = kids and min(kids) < 13 and wages and (two or status == 1)
                yield [
                    (year - 2021) * 160 + (state - 37) * 80 + i + 1,
                    year, state, status, age, spouse, n, *kids, *([0] * (4 - n)),
                    wages - second, second, occasional(0.16, -8000, 38000),
                    occasional(0.55, 1, 3300), occasional(0.28, 1, 5500),
                    occasional(0.19, -5000, 23500), occasional(0.08, -3000, 5000),
                    occasional(0.61 if age >= 62 else 0.025, 2500, 56000),
                    occasional(0.94 if age >= 65 else 0.33 if age >= 62 else 0, 10000, 39000),
                    occasional(0.08 if year == 2021 else 0.035, 400, 13000),
                    0 if owner else pick(5400, 30000), pick(800, 9400) if owner else 0,
                    occasional(0.42 if age >= 65 else 0.82, 900, 19000) if owner else 0,
                    occasional(0.42, 25, 4500), occasional(0.48, 800, 15500) if care else 0,
                    88, 1, 2,
                ]


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(HEADER)
    writer.writerows(draw())
