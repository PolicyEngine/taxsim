"""Run from repository root. Default stdout is TAXSIM input."""

import csv
import io
import math
import random
import subprocess
import sys
from bisect import bisect_left
from types import SimpleNamespace


def households():
    rng = random.Random(20270215)
    integer = rng.randint

    def flags(n):
        return set(rng.sample(range(5000), n))

    separate, loss, mixed, large = map(flags, (333, 625, 625, 1667))
    order = rng.sample(range(5000), 1000)
    low, high = set(order[:500]), set(order[500:])
    for i in range(5000):
        age = integer(18, 90)
        status = 6 if i in separate else rng.choice([1, 2])
        spouse = max(18, min(90, age + integer(-6, 6))) if status == 2 else 0
        kids = []
        if 23 <= age <= 64:
            n = rng.choices(range(7), [52, 19, 15, 7, 4, 2, 1])[0]
            kids = [integer(0, min(age - 18, 24)) or 0.5 for _ in range(n)]
        if len(kids) < 6 and age <= 72 and rng.random() < 0.1:
            kids.append(integer(max(age + 18, 60), 90))
        kids.sort()
        wages = (integer(0, 14999) if i in low else integer(250001, 500000)
                 if i in high else integer(15000, 150000))
        second = int(wages * rng.uniform(0.2, 0.65)) if spouse and rng.random() < 0.5 else 0
        business_loss = i in loss and rng.random() < 0.5
        sources = ["ui", "business"]
        if age >= 60:
            sources.append("pension")
        if age >= 65:
            sources.extend(["ss", "ss", "pension"])
        selected = {"business"} if business_loss else set()
        target = 2 if i in mixed else int(business_loss or rng.random() < (0.8 if age >= 60 else 0.24))
        while len(selected) < target:
            selected.add(rng.choice(sources))
        business = -integer(1, 30000) if business_loss else (
            integer(1, 60000) if "business" in selected else 0)
        shares = i in loss and not business_loss
        owner = i in large or rng.random() < 0.55
        yield dict(
            taxsimid=i + 1, year=2021 + i // 1000, state=36 if i % 1000 < 500 else 39,
            mstat=status, page=age, sage=spouse, depx=len(kids),
            **dict(zip((f"age{k}" for k in range(1, 7)), kids + [0] * 6)),
            pwages=wages - second, swages=second, psemp=business,
            intrec=integer(1, 2200) if rng.random() < 0.55 else 0,
            dividends=integer(1, 6000) if rng.random() < 0.28 else 0,
            ltcg=-integer(1, 30000) if shares else (integer(1, 18000) if rng.random() < 0.17 else 0),
            stcg=integer(1, 3000) if not shares and rng.random() < 0.08 else 0,
            pensions=integer(1500, 58000) if "pension" in selected else 0,
            gssi=integer(9000, 41000) if "ss" in selected else 0,
            ui=integer(500, 12000) if "ui" in selected else 0,
            rentpaid=0 if owner else integer(4800, 30000),
            proptax=integer(9000, 16000) if i in large else (integer(800, 5000) if owner else 0),
            mortgage=integer(30000, 41000) if i in large else (integer(0, 5000) if owner else 0),
            charcash=integer(4000, 12000) if i in large else integer(0, 2000),
            childcare=integer(600, 14000) if kids and kids[0] < 13 and rng.random() < 0.4 else 0,
            opt1=88, opt1v=1, idtl=2,
        )


def inputs(rows):
    stream = io.StringIO()
    writer = csv.DictWriter(stream, rows[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return stream.getvalue()


if __name__ == "__main__":
    sys.stdout.write(inputs(list(households())))
