#!/usr/bin/env python3
"""Check that no return's answer depends on the other rows of its file.

Usage: python3 tests/row_order.py [path/to/taxsim] [--rounds N] [--seed N]
                                  [--jobs N] [--out FILE]

Runs each row in a process of its own. Then runs the same rows in one file
forward, backward and shuffled. Every output column must be equal. The rows
are every row of tests/cases and made-up returns: every state and year, every
filing status, with and without each option, in turn. Every second made-up
row has an option, so rows without one follow rows with one.

Also puts a faulty row (see FAULTY) and a detailed report (idtl=5) between
ordinary rows.

tests/row-order-known.json lists the known differences by issue: the states,
years of state law and columns, and an example whose last row changes after the
rows before it. A difference outside that list fails, and so does an example that no longer
changes: remove its entry when you repair the fault.
"""
import argparse
import collections
import csv
import json
import os
import random
import re
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor
from itertools import zip_longest
from pathlib import Path

TESTS = Path(__file__).resolve().parent
TIMEOUT = 600
STATUSES = (1, 2, 3, 5, 6, 8)
AGES = [f"age{i}" for i in range(1, 11)]
COUNTS = ["dep6", "dep13", "dep17", "dep18"]
MONEY = """pwages swages psemp ssemp dividends intrec stcg ltcg otherprop nonprop
pensions gssi pui sui transfers rentpaid proptax otheritem childcare mortgage
scorp pbusinc sbusinc pprofinc sprofinc charcash charprop""".split()
BASE = ("taxsimid year state mstat page sage depx".split() + MONEY
        + "ui statefip mtr idtl opt1 opt1v opt2 opt2v".split())
# A header has ages, counts by age, or only depx. src/begin.for reads the
# header once, so the three kinds need files of their own.
HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE}
SPOUSE = "sage swages ssemp sui sbusinc sprofinc".split()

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
OPTIONS = [(o, v) for o in range(1, 101) if o not in (21, 49, 79)
           for v in VALUES.get(o, (1,))]
OPTIONS += [(49, slot) for slot in SLOTS]
OPTIONS += [(21, None)] * 2 + [(79, None)] * 6 + [(30, 1), (88, 1)] * 3
FIPS = [n for n in range(1, 57) if n not in (3, 7, 14, 43, 52)]
MTR = (0, 11, 12, 14, 17, 20, 21, 22, 41, 51, 54, 55, 56, 58, 60, 62, 64, 66,
       68, 70, 79, 82, 86, 91)

# A row in the middle of a file that the program cannot read or accept.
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
    put(.25, 18000, "rentpaid", "mortgage")
    put(.35, 12000, "proptax")
    row["page"] = (rng.choice((55, 59, 60, 62, 64, 65, 66, 70, 72, 75, 80, 90))
                   if old else rng.choice((0, 19, 22, 25, 30, 40, 50, 58)))
    row["sage"] = max(18, row["page"] + rng.choice((-15, -5, 0, 0, 3)))
    if rng.random() < .1:
        row["sage"] = 0
    row["depx"] = rng.choice((1, 1, 2, 2, 3, 5)) if kind == "parent" else 0
    if status == 5:
        row["depx"] = max(1, row["depx"])
    if status == 8:
        row["depx"] = 0
        row["page"] = rng.choice((16, 20, 23, 66))
    if status != 2:
        row.update(dict.fromkeys(SPOUSE, 0))
    if row["depx"]:
        put(.5, 9000, "childcare")
    row["ages"] = sorted(rng.choice((1, 3, 5, 6, 9, 12, 13, 14, 16, 17, 18, 19))
                         for _ in range(row["depx"]))
    return row


def made_up(seed):
    """(header kind, row) for every year, state and status, option off and on."""
    rng = random.Random(seed)
    options = []
    for year in range(1960, 2026):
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
                        chosen = []
                        for _ in range(2 if rng.random() < .15 else 1):
                            if not options:
                                options = OPTIONS[:]
                                rng.shuffle(options)
                            chosen.append(options.pop())
                        for i, (number, value) in enumerate(chosen, 1):
                            if number == 21:
                                value = rng.randint(1987, 2025)
                            if number == 79:
                                low = 1977 if year >= 1977 else year
                                value = rng.randint(low, 2025) - year
                            row[f"opt{i}"], row[f"opt{i}v"] = number, value
                        # Before 1977 a shift that reaches 1977 allows a state.
                        shift = sum(row.get(f"opt{i}v", 0) for i in (1, 2)
                                    if row.get(f"opt{i}") == 79)
                        if year < 1977 <= year + shift and len(chosen) == 1:
                            row["state"] = rng.randint(1, 51)
                    if row.get("opt1") and not row.get("opt2") and rng.random() < .3:
                        row["opt2"], row["opt2v"] = row.pop("opt1"), row.pop("opt1v")
                    if row["state"] and rng.random() < .2:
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
    for path in sorted((TESTS / "cases").glob("*.csv")):
        text = path.read_text(errors="replace").splitlines()
        lines = [x for x in text if x.strip() and not x.startswith("#")]
        table = list(csv.reader(lines))
        header = [name.strip() for name in table[0]]
        kind = ("ages" if set(header) & set(AGES) else
                "counts" if set(header) & set(COUNTS) else "depx")
        for cells in table[1:]:
            row = dict(zip(header, (cell.strip() for cell in cells)))
            yield kind, {k: v for k, v in row.items() if k in HEADERS[kind]}


def line(kind, row):
    cells = []
    for name in HEADERS[kind]:
        value = row.get(name) or 0
        if isinstance(value, float):
            value = f"{value:.2f}".rstrip("0").rstrip(".")
        cells.append(str(value))
    return ",".join(cells)


def run(exe, kind, lines):
    text = "\n".join([",".join(HEADERS[kind]), *lines, ""])
    return subprocess.run([exe], input=text.encode(), timeout=TIMEOUT,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE)


ANSWER = re.compile(rb"^ *([0-9]+)\.,.*$", re.MULTILINE)


def answers(result):
    """The output lines of each taxsimid. State -1 gives a row 51 of them."""
    found = {}
    for match in ANSWER.finditer(result.stdout):
        number, text = int(match[1]), match[0].decode().strip()
        found[number] = f"{found[number]}\n{text}" if number in found else text
    return found


def alone(task):
    exe, kind, rows = task
    out = []
    for number, text in rows:
        result = run(exe, kind, [text])
        own = answers(result).get(number)
        out.append((number, own if result.returncode == 0 else None))
    return out


def together(task):
    exe, kind, rows = task
    result = run(exe, kind, [text for _, text in rows])
    found = answers(result)
    return found, result.returncode, result.stderr.decode(errors="replace")[-300:]


def chunks(items, size):
    return [items[i:i + size] for i in range(0, len(items), size)]


NAMES = ("taxsimid year state fiitax siitax fica frate srate ficar tfica "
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


def blank(text):
    """The same row with blank cells for zeros. The first five and the last cell stay."""
    cells = text.split(",")
    return ",".join(cells[:5] + [x if x != "0" else "" for x in cells[5:-1]] + cells[-1:])


def same_id(exe, kind, rows, own):
    """Rows that differ when every row has taxsimid 0, as in a file without that column."""
    result = run(exe, kind, ["0" + text[text.index(","):] for _, text in rows])
    lines = [m[0].decode().strip() for m in ANSWER.finditer(result.stdout)]
    if len(lines) != len(rows):
        return [(rows[0][0], own[rows[0][0]], f"{len(lines)} answers for {len(rows)} rows with one taxsimid")]
    return [(n, own[n], text) for (n, _), text in zip(rows, lines)
            if own[n].split(",", 1)[1] != text.split(",", 1)[1]]


def shorten(exe, kind, before, row, own):
    """The fewest rows before this one that still change its answer."""
    def differs(rows):
        found, *_ = together((exe, kind, rows + [row]))
        return found.get(row[0]) != own

    size = 1
    while not differs(before[-size:]):
        if size >= len(before):
            return None
        size *= 2
    rows = before[-size:]
    while len(rows) > 1:
        half = len(rows) // 2
        for part in (rows[half:], rows[:half]):
            if differs(part):
                rows = part
                break
        else:
            break
    return rows


def compare(exe, rows, jobs, seed, shuffles):
    """Run the rows alone and in each order. Returns the differences."""
    texts = [(n, kind, line(kind, dict(row, taxsimid=n)))
             for n, (kind, row) in enumerate(rows, 1)]
    differences, refused, runs = {}, [], 0
    with ProcessPoolExecutor(jobs) as pool:
        for kind in HEADERS:
            mine = [(n, text) for n, k, text in texts if k == kind]
            own = {}
            for part in pool.map(alone, [(exe, kind, x) for x in chunks(mine, 200)]):
                own.update(part)
            refused += [(kind, text) for n, text in mine if own[n] is None]
            mine = [x for x in mine if own[x[0]] is not None]
            orders = [("forward", mine), ("backward", mine[::-1])]
            for i in range(shuffles):
                other = mine[:]
                random.Random(seed + i).shuffle(other)
                orders.append((f"shuffle {i + 1}", other))
            orders.append(("blank cells", [(n, blank(text)) for n, text in orders[-1][1]]))
            for n, a, b in same_id(exe, kind, mine, own):
                differences.setdefault(n, dict(kind=kind, order="one taxsimid", row=dict(mine)[n], own=a, found=b,
                                               file=mine[:1], place=0, columns=changed(a, b)))
            size = max(1, min(20000, -(-len(mine) // jobs)))
            tasks = [(name, (exe, kind, part)) for name, order in orders
                     for part in chunks(order, size)]
            if mine:
                tasks.append(("one file", (exe, kind, orders[2][1] if len(orders) > 3 else mine)))
            for (name, task), result in zip(
                    tasks, pool.map(together, [task for _, task in tasks])):
                found, status, message = result
                runs += len(task[2])
                if status:
                    print(f"{name}: exit status {status}: {message.split(chr(10))[0]}")
                    differences[f"{kind} {name}"] = None
                for i, (n, text) in enumerate(task[2]):
                    if found.get(n) != own[n] and n not in differences:
                        differences[n] = dict(
                            kind=kind, order=name, row=text, own=own[n],
                            found=found.get(n), file=task[2], place=i,
                            columns=changed(own[n], found.get(n)))
    return differences, refused, runs


def faulty_rows(exe):
    """Put each faulty row between good ones. Returns a list of problems."""
    problems, kind = [], "ages"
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
        result = run(exe, kind, good[:10] + [text] + good[10:])
        found = {n: x for n, x in answers(result).items() if n != 99}
        wrong = [n for n in found if found[n] != own[n]]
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


def reports(exe, rows, count):
    """A detailed report after other rows must equal the report alone."""
    problems = []
    for i in random.Random(1).sample(range(20, len(rows)), min(count, len(rows) - 20)):
        kind, row = rows[i]
        before = [line(k, dict(r, taxsimid=7)) for k, r in rows[i - 20:i] if k == kind]
        text = line(kind, dict(row, taxsimid=99, idtl=5))
        one, many = run(exe, kind, [text]), run(exe, kind, before + [text])
        if one.returncode or many.returncode:
            continue
        start = b" NBER TAXSIM"
        a, b = (x.stdout[x.stdout.find(start):] for x in (one, many))
        if a != b:
            problems.append((kind, before[-1:] + [text], [
                (x.decode(), y.decode()) for x, y in
                zip(a.splitlines(), b.splitlines()) if x != y][:4]))
    return problems


def known_issue(known, difference):
    """The entry of the known list that covers this difference, or None."""
    row = dict(zip(HEADERS[difference["kind"]], difference["row"].split(",")))
    # The year of the state law, which option 79 shifts from the federal year.
    year = float(row["year"]) + sum(
        float(row[f"opt{i}v"]) for i in (1, 2) if float(row[f"opt{i}"]) == 79)
    for name, entry in known.items():
        if (difference["kind"] == entry["header"]
                and int(float(row["state"])) in entry["states"]
                and entry["years"][0] <= year <= entry["years"][1]
                and set(difference["columns"]) <= set(entry["columns"])):
            return name
    return None


def still_changes(exe, entry):
    """Whether the last row of a known entry's example still depends on the rest."""
    kind = entry["header"]
    rows = [(n, line(kind, dict(row, taxsimid=n)))
            for n, row in enumerate(entry["example"], 1)]
    found, *_ = together((exe, kind, rows))
    return found.get(len(rows)) != alone((exe, kind, rows[-1:]))[0][1]


def show(exe, group):
    """One example, with the fewest rows before it that change the answer."""
    best = None
    for d in group[:3]:
        rows = shorten(exe, d["kind"], d["file"][:d["place"]],
                       d["file"][d["place"]], d["own"])
        if rows and (best is None or len(rows) < len(best[1])):
            best = d, rows
    d, rows = best or (group[0], None)
    keep = [i for i, name in enumerate(HEADERS[d["kind"]]) if name == "taxsimid" or any(
        text.split(",")[i] != "0" for _, text in (rows or []) + [(0, d["row"])])]
    print("    " + ",".join(HEADERS[d["kind"]][i] for i in keep))
    for text in [text for _, text in rows or []] + [d["row"]]:
        cells = text.split(",")
        print("    " + ",".join(cells[i] for i in keep))
    if not rows:
        print(f"    (only after more rows, in the {d['order']} order)")
    for name, (x, y) in d["columns"].items():
        print(f"    {name}: {x} alone, {y} after other rows")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("exe", nargs="?", default=TESTS.parent / "build/taxsim")
    parser.add_argument("--rounds", type=int, default=2,
                        help="times 33,000 made-up rows")
    parser.add_argument("--seed", type=int, default=20261225)
    parser.add_argument("--shuffles", type=int, default=3)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--known", default=TESTS / "row-order-known.json")
    parser.add_argument("--no-cases", action="store_true")
    parser.add_argument("--no-options", action="store_true")
    parser.add_argument("--out", help="write every difference to this file")
    args = parser.parse_args()
    exe = str(Path(args.exe).resolve())
    known = json.loads(Path(args.known).read_text())

    failed = False
    print("A faulty row in the middle of a file:")
    for problem in faulty_rows(exe):
        print("FAULTY ROW:", problem)
        failed = True

    made = [x for i in range(args.rounds) for x in made_up(args.seed + i)
            if not (args.no_options and (x[1].get("opt1") or x[1].get("mtr")))]
    cases = [] if args.no_cases else list(case_rows())
    differences, refused, runs = compare(
        exe, cases + made, args.jobs, args.seed, args.shuffles)
    print(f"{len(cases)} case rows and {len(made)} made-up rows alone, "
          f"{runs} rows in files, {len(refused)} rows refused.")
    if len(refused) > 14:  # the ones of tests/cases
        print("TOO MANY REFUSED ROWS, such as", *refused[:3], sep="\n")
        failed = True

    different_reports = reports(exe, made, 6000)
    for kind, rows, lines in different_reports[:5]:
        print("DETAILED REPORT changes after other rows:")
        print(",".join(HEADERS[kind]), *rows, *lines, sep="\n    ")
    failed = failed or bool(different_reports)

    groups, seen = collections.defaultdict(list), collections.Counter()
    for d in differences.values():
        if d is None:
            failed = True
            continue
        issue = known_issue(known, d)
        seen[issue] += 1
        state = int(float(d["row"].split(",")[2]))
        if issue is None:
            groups[state, tuple(d["columns"])].append(d)
    if len(groups) > 40:
        print(f"{len(groups)} kinds of difference. The 40 most frequent:")
    ranked = sorted(groups.items(), key=lambda x: -len(x[1]))
    failed = failed or bool(ranked)
    for (state, columns), group in ranked[:40]:
        years = sorted({d["row"].split(",")[1] for d in group})
        print(f"ROW ORDER: state {state}, {len(group)} rows, {years[0]} to "
              f"{years[-1]}: {' '.join(columns)}")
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
                if d:
                    print(json.dumps(dict(d, file=None)), file=f)
    if not failed:
        print("No row depends on another row" + (", but for the known faults." if known else "."))
    return failed


if __name__ == "__main__":
    sys.exit(main())
