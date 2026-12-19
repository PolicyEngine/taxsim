"""Write a TAXSIM input grid that reaches most state code paths.

Every state and year from 1977 to 2025, with households chosen to reach
the paths where a local variable was once read before it was set:
retirees with pensions and social security, joint returns with
self-employment income, families with children, itemizers.

Usage: python tools/uninit_grid.py [--order forward|reverse|shuffle]
           > build/uninit-grid.csv
The same rows in another order test that no row depends on the rows
before it.
"""

import argparse
import csv
import random
import sys

COLUMNS = [
    "taxsimid", "year", "state", "mstat", "page", "sage", "depx",
    "age1", "age2", "age3", "pwages", "swages", "psemp", "ssemp",
    "dividends", "intrec", "ltcg", "pensions", "gssi", "rentpaid",
    "proptax", "mortgage", "otheritem", "childcare", "idtl",
]

HOUSEHOLDS = [
    # Single worker
    dict(mstat=1, page=40, pwages=30000),
    # Single parent of three, wages
    dict(mstat=1, page=40, depx=3, age1=5, age2=8, age3=12,
         pwages=60000, childcare=4000),
    # Head of household, low wages, two children
    dict(mstat=1, page=30, depx=2, age1=3, age2=9, pwages=18000,
         rentpaid=9000),
    # Joint, wages and spouse self-employment
    dict(mstat=2, page=40, sage=40, depx=1, age1=6, pwages=40000,
         ssemp=30000),
    # Single retiree
    dict(mstat=1, page=70, pwages=3200, intrec=800, pensions=24000,
         gssi=16000, rentpaid=9600, proptax=1600),
    # Joint retirees, itemizing
    dict(mstat=2, page=70, sage=66, intrec=5000, dividends=3000,
         ltcg=4000, pensions=40000, gssi=30000, proptax=7000,
         mortgage=9000, otheritem=6000),
    # Joint, high income, itemizing
    dict(mstat=2, page=50, sage=48, depx=2, age1=10, age2=14,
         pwages=180000, swages=90000, proptax=15000, mortgage=20000,
         otheritem=8000),
    # Single, self-employed
    dict(mstat=1, page=58, psemp=35000, intrec=1200),
]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--order", choices=["forward", "reverse", "shuffle"],
                        default="forward")
    order = parser.parse_args().order
    rows = []

    def add(year, state, **household):
        row = dict.fromkeys(COLUMNS, 0)
        row.update(household, taxsimid=len(rows) + 1, year=year,
                   state=state, idtl=2)
        if state == 49 and 2008 <= year <= 2015 and row["page"] >= 65:
            row["proptax"] = 0
        rows.append([row[c] for c in COLUMNS])

    for year in range(1977, 2026):
        for state in range(1, 52):
            for household in HOUSEHOLDS:
                add(year, state, **household)

    # Rhode Island has no retirement subtraction in 1977, even
    # immediately after a high-income Pennsylvania joint return.
    add(1977, 39, mstat=2, page=40, pwages=500000)
    add(1977, 40, mstat=1, page=40, pwages=50000)
    add(2008, 45, mstat=1, page=40, pwages=50000, mortgage=35000)

    # The nonfiler must have empty state results. The federal-only
    # return is valid before 1977 even after a state request.
    add(2020, 34, mstat=1, page=40, pwages=60000)
    add(2020, 34, mstat=0, page=40)
    add(1976, 0, mstat=1, page=40, pwages=30000)

    if order == "reverse":
        rows.reverse()
    elif order == "shuffle":
        random.Random(0).shuffle(rows)
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(COLUMNS)
    writer.writerows(rows)


if __name__ == "__main__":
    main()
