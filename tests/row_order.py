#!/usr/bin/env python3
"""Check that no return's answer depends on the other rows of its file.

Usage: python3 tests/row_order.py [path/to/taxsim] [--rounds N] [--seed N]
                                  [--jobs N] [--part files|settings]
                                  [--out FILE]

Runs each row in a process of its own, then the same rows together in files.
Every output column must be equal. The rows are every row of tests/cases and
made-up returns for every state, year and filing status, half with an option.
The files hold them

  forward, backward and shuffled
  shuffled, with blank cells for zeros
  all in one file, each with taxsimid 0

Three more checks:

  settings  In every state and year, a household with each option setting in
            turn, and after each one an ordinary household with some of every
            income, first of the same year, then of any year.
  faulty    Rows that the program can't read, comments and blank lines (see
            FAULTY) between ordinary rows.
  reports   Detailed reports (idtl=5) after other rows.

--part settings runs only the check of that name, about half of the work, and
--part files runs everything else.

A row that the program refuses checks nothing. REFUSED names the ones in
tests/cases. Any other refused row fails, and so does a listed one that runs.

tests/row-order-known.json lists known differences by issue:

  {"#123": {"header": "depx", "where": {"state": [18, 18], "year": [1979, 1988]},
            "columns": ["siitax"], "example": [{...}, {...}]}}

An entry covers a difference only if the header is the same, each input in
"where" is in its range, and only its columns change. "state" also covers a
state given as statefip, and "year" is the year of the state law. The last
row of the example changes after the rows before it. When it no longer does,
the check fails: remove the entry.
"""
import argparse
import collections
import csv
import itertools
import json
import os
import random
import re
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from itertools import zip_longest
from pathlib import Path

TESTS = Path(__file__).resolve().parent
TIMEOUT = 300
REPORTS = 20000  # A fault in one line of the report shows in few of them.
YEARS = range(1960, 2026)  # and 1977 on for a state
STATUSES = (1, 2, 3, 5, 6, 8)
AGES = [f"age{i}" for i in range(1, 11)]
COUNTS = ["dep6", "dep13", "dep17", "dep18"]
# Each amount, and a usual size in 2025 for a household that has all of them.
MONEY = dict(
    pwages=40000, swages=30000, psemp=8000, ssemp=6000, dividends=3000,
    intrec=3000, stcg=2000, ltcg=8000, otherprop=3000, nonprop=1500,
    pensions=12000, gssi=9000, pui=3000, sui=3000, transfers=1500,
    rentpaid=6000, proptax=4000, otheritem=3000, childcare=4000,
    mortgage=8000, scorp=5000, pbusinc=10000, sbusinc=10000, pprofinc=5000,
    sprofinc=5000, charcash=2000, charprop=500)
BASE = ("taxsimid year state mstat page sage depx".split() + list(MONEY)
        + "ui statefip mtr idtl opt1 opt1v opt2 opt2v".split())
# A header has ages, counts by age, or only depx. src/begin.for reads the
# header once, so the three kinds need files of their own.
HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE}
SPOUSE = "sage swages ssemp sui sbusinc sprofinc".split()
# The statefip code of states 1 to 51.
FIPS = [n for n in range(1, 57) if n not in (3, 7, 14, 43, 52)]

# Options 1 to 100 with a value that switches each on; 1 for the rest.
# 30=147 and 30=150 print debug output. 21 is a year and 79 a shift in years.
VALUES = {8: (10000, 40000, -1), 9: (200000,), 10: (30,), 11: (5000,),
          14: (1, 2), 15: (.5, 1), 18: (.02,), 19: (.02,), 24: (500,),
          25: (1, -1), 27: (0, 1, 2), 36: (5000,), 39: (1000,), 42: (20000,),
          43: (60000,), 45: (.25,), 46: (.02,), 48: (.02,), 51: (1, 2, 3, 4),
          52: (100, 1, -1), 57: (.5, 1), 59: (.1,), 60: (.02,), 61: (12000,),
          63: (.02,), 64: (.02,), 65: (.02,), 68: (500, -500), 69: (10,),
          70: (30000,), 71: (.1,), 72: (20000,), 75: (500, -500), 76: (10,),
          77: (10,), 86: (1, .5), 91: (1, 3), 93: (1.1,)}
# Option 49 leaves out the federal amount in one slot of the return.
SLOTS = (1, 2, 4, 7, 8, 9, 11, 12, 14, 15, 17, 18, 19, 20, 21, 22, 23, 24, 25,
         26, 41, 43, 47, 48, 49, 50, 51, 52, 54, 55, 56, 57, 58, 59, 60, 61,
         62, 64, 66, 68, 70, 71, 72, 79, 81, 82, 85, 86, 88, 91, 92, 96, 105,
         124, 142, 160, 163, 176, 180, 203, 205, 206, 207, 208, 210, 211, 212,
         213, 214, 215, 216, 224, 225, 243, 253)
SETTINGS = [(o, v) for o in range(1, 101) if o not in (21, 49, 79)
            for v in VALUES.get(o, (1,))]
SETTINGS += [(49, slot) for slot in SLOTS]
SETTINGS += [(21, None)] * 2 + [(79, None)] * 3
OPTIONS = SETTINGS + [(79, None)] * 3 + [(30, 1), (88, 1)] * 3
MTR = (0, 11, 12, 14, 17, 20, 21, 22, 41, 51, 54, 55, 56, 58, 60, 62, 64, 66,
       68, 70, 79, 82, 86, 91)

# Rows of tests/cases that these checks can't use, by taxsimid. Each file has
# only some of dep6, dep13, dep17 and dep18. The checks write 0 for the others,
# and the program refuses a row with more children under 13 than under 17.
REFUSED = {
    "louisiana-care-credit-2006-2020-partial.csv": ["111"],
    "nc-216-counts.csv": ["1", "2", "3", "4"],
    "nc-child-deduction-missing-dep17.csv": ["1"],
    "numlt-no-dep17.csv": ["462405"],
    "numlt-no-dep18.csv": ["222405"],
    "older-dependents-dep13.csv": ["1", "2", "3"],
    "or-care-age-counts.csv": ["1", "2", "3"],
}

# A line in the middle of a file that the program cannot read or accept.
# "stop": it prints a message, gives the rows before it, and stops with a
# status other than 0. "ignored": the other rows all get their answers.
# "ends": it stops without a message, and the later rows get no answer.
GOOD = dict(year=2019, state=6, mstat=1, page=40, pwages=30000, idtl=2)
FAULTY = [
    ("filing status 7", dict(mstat=7), "stop"),
    ("filing status 4", dict(mstat=4), "stop"),
    ("filing status 1.5", dict(mstat=1.5), "stop"),
    ("text for an amount", dict(pwages="many"), "stop"),
    ("text for the year", dict(year="abc"), "stop"),
    ("year 1959", dict(year=1959, state=0), "stop"),
    ("year 2026", dict(year=2026), "stop"),
    ("year 2019.5", dict(year=2019.5), "stop"),
    ("state 52", dict(state=52), "stop"),
    ("state law before 1977", dict(year=1976), "stop"),
    ("negative rent", dict(rentpaid=-5), "stop"),
    ("age 150", dict(page=150), "stop"),
    ("spouse's wages on a single return", dict(swages=500), "stop"),
    ("option 101", dict(opt1=101, opt1v=1), "stop"),
    ("idtl 7", dict(idtl=7), "stop"),
    ("too few cells", 5, "stop"),
    ("one cell", 1, "stop"),
    ("a blank line", "", "ignored"),
    ("a comment", "# note", "ignored"),
    ("a comment of 1,500 characters", "# " + "x" * 1500, "ignored"),
    ("a line with a colon", "note: 5", "ignored"),
    ("a detailed report, idtl 5", dict(idtl=5), "ends"),
]


def prices(year):
    """The price level against 2025, near enough to keep amounts in range."""
    points = ((1960, .092), (1970, .12), (1980, .256), (1990, .406),
              (2000, .535), (2010, .677), (2025, 1))
    for (a, low), (b, high) in zip(points, points[1:]):
        if year <= b:
            return low + (high - low) * (year - a) / (b - a)


def settle(rng, row, status):
    """Make the people and amounts of a row fit its filing status."""
    if status == 5:
        row["depx"] = max(1, row["depx"])
    if status == 8:
        row["depx"] = 0
        row["page"] = rng.choice((16, 20, 23, 66))
    if status != 2:
        row.update(dict.fromkeys(SPOUSE, 0))
    if not row["depx"]:
        row["childcare"] = 0
    row["ages"] = sorted(rng.choice((1, 3, 5, 6, 9, 12, 13, 14, 16, 17, 18, 19))
                         for _ in range(row["depx"]))
    return row


def household(rng, year, status):
    """One made-up return: a worker, a parent or a retiree."""
    level = prices(year)
    kind = rng.choice(("worker", "worker", "parent", "parent", "retiree",
                       "retiree", "any"))
    old = kind == "retiree" or kind == "any" and rng.random() < .5
    row = dict.fromkeys(MONEY, 0)

    def put(chance, top, *names, loss=False):
        for name in names:
            if rng.random() < chance:
                amount = rng.uniform(-top / 3 if loss else 0, top) * level
                row[name] = round(amount, rng.choice((0, 2)))

    wages = rng.choice((0, 5000, 12000, 20000, 32000, 50000, 80000, 130000,
                        250000, 700000))
    if not old or rng.random() < .3:
        put(1, wages, "pwages")
    put(.5, wages, "swages")
    put(.15, 60000, "psemp", "ssemp", loss=True)
    put(.25, 15000, "dividends", "intrec")
    put(.12, 40000, "stcg", "ltcg", "otherprop", "scorp", loss=True)
    put(.06, 15000, "nonprop", "transfers", "otheritem", "charcash")
    put(.05, 40000, "pbusinc", "sbusinc", "pprofinc", "sprofinc", "charprop")
    put(.7 if old else .05, 60000, "pensions")
    put(.75 if old else .04, 40000, "gssi")
    put(.08, 15000, "pui", "sui")
    if not row["pui"] and not row["sui"]:
        put(.04, 15000, "ui")
    put(.25, 18000, "rentpaid", "mortgage")
    put(.35, 12000, "proptax")
    put(.5, 9000, "childcare")
    row["page"] = (rng.choice((55, 59, 60, 62, 64, 65, 66, 70, 72, 75, 80, 90))
                   if old else rng.choice((0, 19, 22, 25, 30, 40, 50, 58)))
    row["sage"] = max(18, row["page"] + rng.choice((-15, -5, 0, 0, 3)))
    if rng.random() < .1:
        row["sage"] = 0
    row["depx"] = (rng.choice((1, 1, 1, 2, 2, 2, 3, 3, 5, 9))
                   if kind == "parent" else 0)
    return settle(rng, row, status)


def every_income(rng, year, status, sizes):
    """A return with some of every income and expense."""
    size = prices(year) * rng.choice(sizes)
    row = {name: max(1, round(rng.uniform(.3, 1) * usual * size))
           for name, usual in MONEY.items()}
    row.update(page=rng.choice((30, 45, 63, 67, 76)), depx=rng.choice((0, 1, 2, 3)))
    row["sage"] = row["page"] + rng.choice((-4, 0, 3))
    settle(rng, row, status)
    row.update(zip(AGES, row.pop("ages")), year=year, mstat=status, idtl=2)
    return row


def set_option(rng, row, slot, setting):
    """Give the row an option. Options 21 and 79 get a value that fits its year."""
    number, value = setting
    if number == 21:
        value = rng.randint(1987, 2025)
    if number == 79:
        low = 1977 if row["year"] >= 1977 else row["year"]
        value = rng.randint(low, 2025) - row["year"]
    row[f"opt{slot}"], row[f"opt{slot}v"] = number, value


def made_up(seed):
    """(header kind, row) for every year, state and status, option off and on."""
    rng = random.Random(seed)
    options = []
    for year in YEARS:
        # The years before state law have one state, so they get more rows.
        states = range(52) if year >= 1977 else [0] * 12
        for state in states:
            for status in STATUSES:
                for option in (False, True):
                    row = household(rng, year, status)
                    row.update(year=year, state=state, mstat=status, idtl=2)
                    if rng.random() < .02:
                        row["idtl"] = 0
                    if status == 6 and rng.random() < .1:
                        row["mstat"] = 66
                    if status == 1 and rng.random() < .05:
                        row["mstat"] = 0
                    if rng.random() < .25:
                        row["mtr"] = rng.choice(MTR)
                    if option:
                        # Go through all options before one comes again.
                        slots = rng.choice(((1,),) * 4 + ((2,),) * 2 + ((1, 2),))
                        for slot in slots:
                            if not options:
                                options = OPTIONS[:]
                                rng.shuffle(options)
                            set_option(rng, row, slot, options.pop())
                        # Before 1977 a shift that reaches 1977 allows a state.
                        shift = sum(row.get(f"opt{i}v", 0) for i in (1, 2)
                                    if row.get(f"opt{i}") == 79)
                        if year < 1977 <= year + shift and len(slots) == 1:
                            row["state"] = rng.randint(1, 51)
                    elif year >= 1977 and rng.random() < .005:
                        row["state"] = -1  # one answer for each state
                    if row["state"] > 0 and rng.random() < .2:
                        row["statefip"], row["state"] = FIPS[row["state"] - 1], 0
                    ages = row.pop("ages")
                    kind = rng.choice(("ages",) * 4 + ("counts", "depx"))
                    if kind == "ages":
                        row.update(zip(AGES, ages))
                    elif kind == "counts":
                        for name, limit in zip(COUNTS, (6, 13, 17, 19)):
                            row[name] = sum(age < limit for age in ages)
                    yield kind, row


def case_rows():
    """(header kind, row, file and taxsimid) for every row of tests/cases."""
    for path in sorted((TESTS / "cases").glob("*.csv")):
        text = path.read_text(errors="replace").splitlines()
        lines = [x for x in text if x.strip() and not x.startswith("#")]
        table = list(csv.reader(lines))
        header = [name.strip() for name in table[0]]
        kind = ("ages" if set(header) & set(AGES) else
                "counts" if set(header) & set(COUNTS) else "depx")
        for cells in table[1:]:
            row = dict(zip(header, (cell.strip() for cell in cells)))
            yield (kind, {k: v for k, v in row.items() if k in HEADERS[kind]},
                   (path.name, row.get("taxsimid")))


def line(kind, row):
    cells = []
    for name in HEADERS[kind]:
        value = row.get(name) or 0
        if isinstance(value, float):
            value = f"{value:.2f}".rstrip("0").rstrip(".")
        cells.append(str(value))
    return ",".join(cells)


def blank(text):
    """The same row with a blank cell for each zero but the first and the last."""
    first, *cells, last = text.split(",")
    return ",".join([first, *("" if x == "0" else x for x in cells), last])


def run(exe, kind, lines):
    text = "\n".join([",".join(HEADERS[kind]), *lines, ""])
    return subprocess.run([exe], input=text.encode(), timeout=TIMEOUT,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE)


ANSWER = re.compile(rb"^ *([0-9]+)\.,(.*)$", re.MULTILINE)


def listed(result):
    """(taxsimid, the rest of the line) for each line of output."""
    return [(int(x[1]), x[2].decode().strip()) for x in ANSWER.finditer(result.stdout)]


def answers(result):
    """The output of each taxsimid. State -1 gives a row 51 lines."""
    found = {}
    for number, text in listed(result):
        found[number] = f"{found[number]}\n{text}" if number in found else text
    return found


def alone(task):
    """The answer of each row in a process of its own, None if it is refused."""
    exe, kind, rows = task
    out = []
    for number, text in rows:
        try:
            result = run(exe, kind, [text])
        except subprocess.TimeoutExpired:
            out.append((number, None))
            continue
        own = answers(result).get(number)
        out.append((number, own if result.returncode == 0 else None))
    return out


def together(task):
    exe, kind, rows = task
    result = run(exe, kind, [text for _, text in rows])
    return answers(result), result.returncode


def chunks(items, size):
    return [items[i:i + size] for i in range(0, len(items), size)]


NAMES = ("year state fiitax siitax fica frate srate ficar tfica "
         + " ".join(f"v{i}" for i in range(10, 42))
         + " staxbc srebate senergy sctc sptcr samt qbid niit addmed cares actc"
         ).split()


def changed(own, other):
    """{column: (value alone, value in the file)} for the columns that differ."""
    own, other = (own or "").split("\n"), (other or "").split("\n")
    columns = {}
    for a, b in zip_longest(own, other, fillvalue=""):
        a, b = a.split(","), b.split(",")
        if len(a) != len(b):
            return {"answer": (",".join(a) or "none", ",".join(b) or "none")}
        for name, x, y in zip(NAMES, a, b):
            if x != y:
                columns.setdefault(name, (x, y))
    return columns


MOST = 1000  # differences kept from one file


def check_file(exe, kind, order, rows, own):
    """Run rows as one file and compare each with its answer alone, own[n].

    Returns the differences, and the answers of the rows that own leaves out.
    Goes by place, not by taxsimid, so a file can repeat a taxsimid.
    """
    differences, learned = [], {}

    def differs(i, found, columns=None):
        n, text = rows[i]
        true = own[n] if n in own else alone((exe, kind, [rows[i]]))[0][1]
        differences.append(dict(
            n=n, kind=kind, order=order, row=text, own=true, found=found, file=rows,
            place=i, columns=columns or changed(true, found)))

    try:
        result = run(exe, kind, [text for _, text in rows])
    except subprocess.TimeoutExpired:
        differs(len(rows) - 1, None, {"answer": ("an answer", "a file that never ends")})
        differences[0]["file"] = None
        return differences, learned
    found, at = listed(result), 0
    for i, (n, text) in enumerate(rows):
        size = own[n].count("\n") + 1 if n in own else 1
        part = found[at:at + size]
        at += size
        same = {number for number, _ in part} == {int(text.split(",", 1)[0])}
        if len(part) < size or not same:
            # The program stopped here, so the later rows have no place.
            differs(i, None, {"answer": ("the row's own", "none, or another row's")})
            break
        got = "\n".join(answer for _, answer in part)
        if n not in own:
            learned[n] = got
        elif got != own[n] and len(differences) < MOST:
            differs(i, got)
    else:
        if at < len(found) or result.returncode:
            differs(len(rows) - 1, None, {"answer": (
                "exit status 0", f"exit status {result.returncode}, "
                f"{len(found) - at} answers too many")})
    return differences, learned


def after_settings(exe, state, seed):
    """In one state, an ordinary household after each option setting in each year.

    A setting stands in two files, each time after and before other rows, so
    its own answer needs a run alone only where the two differ.
    Returns the differences, the refused rows and the number of rows.
    """
    rng = random.Random(f"{seed} {state}")
    numbers, texts, settings, ordinary = itertools.count(1), {}, {}, {}

    def add(group, year, row):
        n = next(numbers)
        texts[n] = line("ages", dict(row, taxsimid=n, state=state))
        group.setdefault(year, []).append(n)

    for year in (year for year in YEARS if year >= 1977 or not state):
        for setting in SETTINGS + [("mtr", code) for code in MTR if code]:
            row = every_income(rng, year, rng.choice(STATUSES), (.3, 1.5, 6, 30, 30))
            if setting[0] == "mtr":
                row["mtr"] = setting[1]
            else:
                set_option(rng, row, rng.choice((1, 1, 2)), setting)
            add(settings, year, row)
        for status in STATUSES:
            for sizes in ((.3, 1.5), (6, 30)):
                add(ordinary, year, every_income(rng, year, status, sizes))

    def pairs(firsts, seconds):
        rng.shuffle(firsts)
        rng.shuffle(seconds)
        return [n for pair in zip(firsts, itertools.cycle(seconds)) for n in pair]

    own = dict(alone((exe, "ages", [(n, texts[n]) for x in ordinary.values() for n in x])))
    refused = [texts[n] for n in own if own[n] is None]
    ordinary = {year: [n for n in x if own[n] is not None] for year, x in ordinary.items()}
    same = [n for year in rng.sample(sorted(settings), len(settings)) if ordinary[year]
            for n in pairs(settings[year], ordinary[year])]
    other = pairs(sum(settings.values(), []), sum(ordinary.values(), []))
    first, second = ([(n, texts[n]) for n in order] for order in (same, other))
    differences, learned = check_file(exe, "ages", "same year after each setting", first, own)
    more, _ = check_file(exe, "ages", "any year after each setting", second, {**own, **learned})
    place = {n: i for i, (n, _) in enumerate(first)}
    checked = 0
    for d in more:
        n = d["n"]
        if n in learned and d["found"] is not None:
            if checked == 100:
                continue
            checked += 1
            (_, true), = alone((exe, "ages", [(n, texts[n])]))
            if learned[n] != true:
                d.update(order="same year after each setting", file=first,
                         place=place[n], found=learned[n])
            d.update(own=true, columns=changed(true, d["found"]))
        differences.append(d)
    return differences, refused, len(first) + len(second)


def shorten(exe, kind, before, row, own):
    """The fewest rows before this one that still change its answer."""
    size = own.count("\n") + 1

    def differs(rows):
        found = listed(run(exe, kind, [text for _, text in rows + [row]]))
        return "\n".join(text for _, text in found[-size:]) != own

    count = 1
    while not differs(before[-count:]):
        if count >= len(before):
            return None
        count *= 2
    rows = before[-count:]
    while len(rows) > 1:
        half = len(rows) // 2
        for part in (rows[half:], rows[:half]):
            if differs(part):
                rows = part
                break
        else:
            break
    return rows


def faulty_rows(exe):
    """Put each faulty row between good ones. Returns a list of problems."""
    problems, kind = [], "ages"
    # Every second row is a couple, so a line before it can touch the spouse.
    good = [line(kind, dict(GOOD, taxsimid=n, state=n, year=1990 + n, pwages=9000 * n,
                            pensions=8000, page=67, mstat=1 + n % 2, sage=70 * (n % 2)))
            for n in range(1, 21)]
    own = [answers(run(exe, kind, [text])) for text in good]
    own = {n: text for part in own for n, text in part.items()}
    if len(own) != len(good):
        return ["the ordinary rows have no answers"]
    for name, fault, expected in FAULTY:
        if isinstance(fault, dict):
            text = line(kind, dict(GOOD, **fault, taxsimid=99))
        elif isinstance(fault, int):
            text = ",".join(line(kind, dict(GOOD, taxsimid=99)).split(",")[:fault])
        else:
            text = fault
        if expected == "ignored":  # before every row
            rows = [x for row in good for x in (text, row)]
        else:
            rows = good[:10] + [text] + good[10:]
        result = run(exe, kind, rows)
        found = {n: x for n, x in answers(result).items() if n != 99}
        wrong = [n for n in found if found[n] != own.get(n)]
        first, message = list(range(1, 11)), b"TAXSIM:" in result.stdout or (
            b"Bad mstat" in result.stdout)
        if result.returncode and message and sorted(found) == first:
            does = "stop"
        elif result.returncode == 0 and len(found) == len(good):
            does = "ignored"
        elif result.returncode == 0 and sorted(found) == first:
            does = "ends"
        else:
            does = f"status {result.returncode}, answers for {sorted(found)}"
        print(f"  {name}: {does}")
        if wrong:
            problems.append(f"{name}: other rows change: {wrong}")
        if does != expected:
            problems.append(f"{name}: expected {expected!r}, got {does!r}")
    return problems


def report(task):
    """A detailed report after other rows must equal the report alone."""
    exe, kind, before, row = task
    text = line(kind, dict(row, taxsimid=99, idtl=5))
    parts = []
    for rows in ([text], before + [text]):
        result = run(exe, kind, rows)
        start = result.stdout.find(b" NBER TAXSIM")
        if result.returncode or start < 0:
            return kind, rows[-2:], [f"no report: exit status {result.returncode}"]
        parts.append(result.stdout[start:].decode(errors="replace").splitlines())
    if parts[0] != parts[1]:
        return kind, before[-1:] + [text], [
            f"{x} | {y}" for x, y in zip_longest(*parts, fillvalue="") if x != y][:4]
    return None


def report_tasks(exe, rows, count):
    """Rows drawn at random, each after ten others and the rows just before it."""
    rng, tasks = random.Random(1), []
    for i in rng.sample(range(len(rows)), min(count, len(rows))):
        kind, row = rows[i]
        before = [x for x in rng.sample(rows, min(30, len(rows))) if x[0] == kind][:10]
        before += [x for x in rows[max(0, i - 20):i] if x[0] == kind]
        tasks.append((exe, kind, [line(k, dict(r, taxsimid=7)) for k, r in before], row))
    return tasks


def refusals(refused, listed=None):
    """Name the refused rows. Returns whether they aren't the listed ones."""
    listed = REFUSED if listed is None else listed
    expected = collections.Counter((name, n) for name, ids in listed.items() for n in ids)
    refused = collections.Counter(refused)
    print(f"  refused, as REFUSED says: {sum((refused & expected).values())} rows of "
          + (", ".join(sorted({name for name, _ in refused & expected})) or "no file"))
    new, gone = refused - expected, expected - refused
    for name, which in list(new)[:20]:
        print(f"REFUSED ROW: {name} {which}")
    if len(new) > 20:
        print(f"REFUSED ROWS: {len(new)} in all")
    for name, which in gone:
        print(f"REFUSED ROW that now runs: {name} {which}")
    if new or gone:
        print("If a row of tests/cases should be refused, or no longer is, "
              "change REFUSED in tests/row_order.py.")
    return bool(new or gone)


def state_of(row):
    """The state of a row, by its own number even if it is given as statefip."""
    state, code = int(row["state"]), int(row["statefip"])
    return FIPS.index(code) + 1 if not state and code in FIPS else state


def inputs(difference):
    """The inputs of a row as numbers, with its state and the year of its state law."""
    row = {name: float(cell or 0) for name, cell in
           zip(HEADERS[difference["kind"]], difference["row"].split(","))}
    # Option 79 shifts the state law from the federal year.
    shift = sum(row[f"opt{i}v"] for i in (1, 2) if row[f"opt{i}"] == 79)
    return dict(row, state=state_of(row), year=row["year"] + shift)


def known_issue(known, difference):
    """The entry of the known list that covers this difference, or None."""
    row = inputs(difference)
    for name, entry in known.items():
        if (difference["kind"] == entry["header"]
                and set(difference["columns"]) <= set(entry["columns"])
                and all(low <= row[x] <= high for x, (low, high) in entry["where"].items())):
            return name
    return None


def still_changes(exe, entry):
    """Whether the last row of a known entry's example still depends on the rest."""
    kind = entry["header"]
    rows = [(n, line(kind, dict(row, taxsimid=n)))
            for n, row in enumerate(entry["example"], 1)]
    found, _ = together((exe, kind, rows))
    return found.get(len(rows)) != alone((exe, kind, rows[-1:]))[0][1]


def show(exe, group):
    """One example, with the fewest rows before it that change the answer."""
    best = None
    for d in group[:2]:
        rows = d["file"] and d["own"] and shorten(
            exe, d["kind"], d["file"][:d["place"]], d["file"][d["place"]], d["own"])
        if rows and len(rows) <= 20 and (best is None or len(rows) < len(best[1])):
            best = d, rows
    d, rows = best or (group[0], [])
    lines = [text.split(",") for _, text in rows + [(0, d["row"])]]
    keep = [i for i, name in enumerate(HEADERS[d["kind"]])
            if name == "taxsimid" or any(cells[i] not in ("", "0") for cells in lines)]
    print("    " + ",".join(HEADERS[d["kind"]][i] for i in keep))
    for cells in lines:
        print("    " + ",".join(cells[i] for i in keep))
    if not rows:
        print(f"    (only after more rows: {d['order']})")
    for name, (x, y) in d["columns"].items():
        print(f"    {name}: {x} alone, {y} after other rows")


def compare(exe, rows, jobs, seed, settings=False, reports=0):
    """Run the rows alone and in every order. Returns the differences by row, the
    numbers or texts of refused rows, the reports that change, and a count."""
    texts = [(n, kind, line(kind, dict(row, taxsimid=n)))
             for n, (kind, row) in enumerate(rows, 1)]
    differences, refused, files, start = {}, [], [], time.time()
    with ProcessPoolExecutor(jobs) as pool:
        parts = [(exe, kind, part) for kind in HEADERS for part in
                 chunks([(n, text) for n, k, text in texts if k == kind], 200)]
        own = dict(x for part in pool.map(alone, parts) for x in part)
        print(f"{len(own)} rows alone: {time.time() - start:.0f} seconds", flush=True)
        refused += [n for n in own if own[n] is None]
        for kind in HEADERS:
            mine = [(n, text) for n, k, text in texts if k == kind and own[n] is not None]
            if not mine:
                continue
            mixed = random.Random(seed).sample(mine, len(mine))
            again = random.Random(seed + 1).sample(mine, len(mine))
            files.append(("one file, taxsimid 0", kind, [
                (n, "0" + text[text.index(","):]) for n, text in again]))
            size = max(1, min(20000, -(-len(mine) // jobs)))
            for order, x in (("forward", mine), ("backward", mine[::-1]), ("shuffled", mixed),
                             ("blank cells", [(n, blank(text)) for n, text in again])):
                files += [(order, kind, part) for part in chunks(x, size)]
        # The longest first, so that no processor waits for them at the end.
        files.sort(key=lambda x: -len(x[2]))
        waiting = [pool.submit(check_file, exe, kind, order, part, {n: own[n] for n, _ in part})
                   for order, kind, part in files]
        more = [pool.submit(after_settings, exe, state, seed)
                for state in (range(52) if settings else ())]
        used = [row for n, row in enumerate(rows, 1) if own[n] is not None]
        written = pool.map(report, report_tasks(exe, used, reports), chunksize=20)
        count = sum(len(part) for _, _, part in files)
        for future in waiting:
            for d in future.result()[0]:
                d["row"] = texts[d["n"] - 1][2]
                differences.setdefault(d["n"], d)
        print(f"{count} rows in files: {time.time() - start:.0f} seconds", flush=True)
        for state, future in enumerate(more):
            found, bad, size = future.result()
            count += size
            refused += bad
            for d in found:
                differences.setdefault((state, d["n"]), d)
        print(f"{count} rows with the settings: {time.time() - start:.0f} seconds", flush=True)
        changes = [x for x in written if x]
        print(f"{reports} reports: {time.time() - start:.0f} seconds", flush=True)
    return differences, refused, changes, count


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("exe", nargs="?", default=TESTS.parent / "build/taxsim")
    parser.add_argument("--rounds", type=int, default=1,
                        help="times 33,000 made-up rows")
    parser.add_argument("--seed", type=int, default=20261225)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--known", default=TESTS / "row-order-known.json")
    parser.add_argument("--part", choices=("all", "files", "settings"), default="all")
    parser.add_argument("--out", help="write every difference to this file")
    args = parser.parse_args()
    exe = str(Path(args.exe).resolve())
    known = json.loads(Path(args.known).read_text())

    problems, cases, made = [], [], []
    if args.part != "settings":
        print("A faulty row in the middle of a file:")
        problems = faulty_rows(exe)
        for problem in problems:
            print("FAULTY ROW:", problem)
        cases = list(case_rows())
        made = [x for i in range(args.rounds) for x in made_up(args.seed + i)]
    differences, refused, reports, runs = compare(
        exe, [(kind, row) for kind, row, _ in cases] + made, args.jobs, args.seed,
        args.part != "files", REPORTS if made else 0)
    print(f"{len(cases)} case rows and {len(made)} made-up rows alone, "
          f"{runs} rows in files, {len(refused)} rows refused.")
    failed = refusals([cases[n - 1][2] if isinstance(n, int) and n <= len(cases) else
                       ("made-up rows", n if isinstance(n, str) else line(*made[n - len(cases) - 1]))
                       for n in refused], None if cases else {}) or bool(problems or reports)
    for kind, rows, lines in reports[:5]:
        print(f"DETAILED REPORT changes after other rows ({len(reports)} do):")
        print(",".join(HEADERS[kind]), *rows, *lines, sep="\n    ")

    groups, seen = collections.defaultdict(list), collections.Counter()
    for d in differences.values():
        issue = known_issue(known, d)
        seen[issue] += 1
        if issue is None:
            groups[inputs(d)["state"], tuple(d["columns"])].append(d)
    if len(groups) > 40:
        print(f"{len(groups)} kinds of difference. The 40 most frequent:")
    ranked = sorted(groups.items(), key=lambda x: -len(x[1]))
    for place, ((state, columns), group) in enumerate(ranked[:40]):
        years = sorted({d["row"].split(",")[1] for d in group})
        print(f"ROW ORDER: state {state}, {len(group)} rows, {years[0]} to "
              f"{years[-1]}: {' '.join(columns)}")
        if place < 10:
            show(exe, group)
    for name, entry in known.items():
        print(f"Known: {name}: {seen[name]} rows")
        if not still_changes(exe, entry):
            print(f"The example of {name} no longer changes. "
                  "Remove it from row-order-known.json.")
            failed = True
    if args.out:
        with open(args.out, "w") as f:
            for d in differences.values():
                print(json.dumps(dict(d, file=None)), file=f)
    if failed or ranked:
        return 1
    print("No row depends on another row" + (", but for the known faults." if known else "."))
    return 0


if __name__ == "__main__":
    sys.exit(main())
