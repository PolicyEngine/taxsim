#!/usr/bin/env python3
"""Check that no answer comes from a variable that was never set.

Usage: python3 tests/unset_values.py [--rounds N] [--seed N] [--jobs N]
       (after tools/build.sh, on Linux x86-64 with gfortran and gcc)

gfortran leaves a local variable as it finds it, so reading one too early
gives whatever an earlier routine left there. This builds TAXSIM again with
the unset variables filled in different ways and runs the rows of
tests/row_order.py, and a household with some of every income in each state,
year and filing status. Every output column must be equal in all builds, and
so must the detailed reports (idtl=5) of rows drawn at random.

  zero, high, low        local variables at 0, +infinity or -infinity (integers
                         at 0, 77777 or -77777)
  one, few               integers at 1 or 5, the rest at 0
  commons, commons-high  common blocks without DATA start as a signalling NaN,
                         or at 77777 (a test such as x > 5 takes NaN for 0)
  trace                  local variables start as a signalling NaN, and
                         tests/unset_trace.c lists every place that uses one
                         or computes a new NaN, such as 0/0

The compiler fills no EQUIVALENCE variables, and it fills SAVE variables only
once. tests/row_order.py covers what they keep from one row to the next.

tests/unset-known.json lists known faults by issue. "changes" has entries like
those of tests/row-order-known.json. An entry of "uses" has the "file" and
"line" of the source that uses an unset value. Each has a "header" and one
"example" row. A new fault fails, and so does an example that no longer shows
its fault: remove the entry.
"""
import argparse
import collections
import json
import os
import random
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor
from itertools import zip_longest
from pathlib import Path

import row_order

TESTS = Path(__file__).resolve().parent
BUILD = TESTS.parent / "build"
FC = os.environ.get("FC", "gfortran")
REPORTS = 4000
MIN_BLOCKS = 20  # fewer common blocks than this means nm printed something else
FLAGS = "-O0 -w -fdefault-real-8 -fdefault-double-8".split()
FILLS = {
    "plain": [],
    "zero": ["-finit-local-zero"],
    "high": ["-finit-real=inf", "-finit-integer=77777", "-finit-logical=true"],
    "low": ["-finit-real=-inf", "-finit-integer=-77777", "-finit-logical=false"],
    "one": ["-finit-real=zero", "-finit-integer=1", "-finit-logical=true"],
    "few": ["-finit-real=zero", "-finit-integer=5"],
    "commons": [],
    "commons-high": [],
    "trace": ["-finit-real=snan", "-finit-integer=-99999999", "-ffpe-trap=invalid",
              "-fno-backtrace", "-g"],
}
FILL_COMMONS = """#include <stdint.h>
#include <string.h>
%s
static void fill(char *p, unsigned long size)
{
    union {uint64_t bits; double number;} value = {%s};
    for (; size >= 8; p += 8, size -= 8) memcpy(p, &value, 8);
}
__attribute__((constructor)) static void start(void)
{
%s
}
"""


def sh(*command):
    return subprocess.run(command, check=True, stdout=subprocess.PIPE, text=True).stdout


def build(name):
    source, thing, exe = BUILD / "taxsim.f", BUILD / f"unset-{name}.o", BUILD / f"unset-{name}"
    sh(FC, *FLAGS, *FILLS[name], "-c", str(source), "-o", str(thing))
    extra = []
    if name.startswith("commons"):
        # nm marks a block without DATA as C (common) or B (starts at zero).
        blocks = re.findall(r"^\S+ (\S+) [BC] (\w+_)$", sh("nm", "-S", str(thing)), re.M)
        if len(blocks) < MIN_BLOCKS:
            sys.exit(f"nm finds only {len(blocks)} common blocks without DATA")
        extra = [BUILD / f"unset-{name}.c"]
        extra[0].write_text(FILL_COMMONS % (
            "\n".join(f"extern char {block}[];" for _, block in blocks),
            ".number = 77777" if name == "commons-high" else ".bits = 0x7ff4000000000000u",
            "\n".join(f"    fill({block}, 0x{size});" for size, block in blocks)))
    if name == "trace":
        extra = [TESTS / "unset_trace.c"]
    # The trap flag puts the switch in the main program, so only -c needs it.
    sh(FC, "-no-pie", "-O1", str(thing), *map(str, extra), "-o", str(exe))
    return str(exe)


def run_all(task):
    """Answers for all rows. A row that stops the program has none; go on after it."""
    exe, kind, rows = task
    found, sites, start = {}, collections.Counter(), 0
    with tempfile.TemporaryDirectory() as tmp:
        log = Path(tmp) / "log"
        os.environ["UNSET_LOG"] = str(log)
        while start < len(rows):
            part = rows[start:]
            try:
                got, status = row_order.together((exe, kind, part))
            except subprocess.TimeoutExpired:
                if len(part) == 1:
                    got, status = {}, 1
                else:
                    # A loop that never ends: find its row by halves.
                    middle = len(part) // 2
                    for half in (part[:middle], part[middle:]):
                        a, b = run_all((exe, kind, half))
                        found.update(a)
                        sites.update(b)
                    break
            if log.exists():
                for entry in log.read_text().splitlines():
                    address, count, row = entry.split()
                    sites[address, int(row)] += int(count)
                log.unlink()
            found.update(got)
            if status == 0:
                break
            start += next(i for i, (n, _) in enumerate(part) if n not in got) + 1
    return found, sites


def every_income(seed):
    """A row with some of every income for each year, state and status, half with an option."""
    rng = random.Random(seed)
    for year in row_order.YEARS:
        for state in range(52) if year >= 1977 else [0]:
            for status in row_order.STATUSES:
                row = row_order.every_income(rng, year, status, (.3, 1.5, 6, 30))
                if rng.random() < .5:
                    row_order.set_option(rng, row, 1, rng.choice(row_order.SETTINGS))
                yield "ages", dict(row, state=state)


def reports(task):
    """The builds whose detailed report of a row differs from the plain build's."""
    programs, kind, text = task
    cells = text.split(",")
    cells[row_order.HEADERS[kind].index("idtl")] = "5"
    text, out = ",".join(cells), {}
    for name, exe in programs.items():
        result = row_order.run(exe, kind, [text])
        out[name] = result.stdout.decode(errors="replace").splitlines()
        if result.returncode:
            out[name].append(f"exit status {result.returncode}")
    return text, {name: [f"{x} | {y}" for x, y in zip_longest(out["plain"], lines, fillvalue="")
                         if x != y][:3] for name, lines in out.items() if lines != out["plain"]}


def places():
    """For each line of build/taxsim.f, its file in src/ and its text."""
    out = [None]
    for path in sorted((TESTS.parent / "src").glob("*.for")):
        for text in path.read_bytes().decode("latin-1").split("\n")[:-1]:
            out.append((path.name, text))
    return out


def uses(sites, known):
    """Print each source line that uses an unset variable. Also returns whether
    the lines differ from the known ones."""
    addresses = sorted({address for address, _ in sites})
    if not addresses:
        print("No line uses an unset variable or computes 0/0.")
        where = {}
    else:
        lines = subprocess.run(["addr2line", "-f", "-e", str(BUILD / "unset-trace")],
                               input="\n".join(addresses), check=True, text=True,
                               stdout=subprocess.PIPE).stdout.splitlines()
        where = dict(zip(addresses, zip(lines[::2], lines[1::2])))
    source, found = places(), {}
    for (address, row), count in sites.items():
        routine, place = where[address]
        match = re.search(r"taxsim\.f:([0-9]+)", place)
        name, text = source[int(match[1])] if match else ("unknown", place)
        key = name, " ".join(text.split())
        entry = found.setdefault(key, [routine.rstrip("_"), 0, row, int(match[1]) if match else 0])
        entry[1] += count
        entry[2] = min(entry[2], row)
    first = {}
    for number, place in enumerate(source):
        if place:
            first.setdefault(place[0], number)
    expected = {(entry["file"], entry["line"]) for entry in known.values()}
    for (name, text), (routine, count, row, number) in sorted(found.items()):
        new = (name, text) not in expected
        print(f"{'UNSET VALUE OR 0/0' if new else 'Known use'}: src/{name}:"
              f"{number - first.get(name, 0) + 1} ({routine}) {count} times, "
              f"first in row {row}: {text}")
    for name, text in sorted(expected - set(found)):
        print(f"This line no longer uses an unset value. Remove it from unset-known.json: "
              f"{name}: {text}")
    return found, set(found) != expected


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--rounds", type=int, default=1, help="times 33,000 made-up rows")
    parser.add_argument("--seed", type=int, default=20270101)
    parser.add_argument("--jobs", type=int, default=os.cpu_count())
    parser.add_argument("--known", default=TESTS / "unset-known.json")
    parser.add_argument("--out", help="write every change and read to this file")
    args = parser.parse_args()
    known = json.loads(Path(args.known).read_text())

    made = [x for i in range(args.rounds) for x in row_order.made_up(args.seed + i)]
    made += every_income(args.seed)
    cases = list(row_order.case_rows())
    rows = [(kind, row) for kind, row, _ in cases] + made
    examples = {}
    for name, entry in [*known["changes"].items(), *known["uses"].items()]:
        rows.append((entry["header"], entry["example"]))
        examples[name] = len(rows)
    texts = collections.defaultdict(list)
    for n, (kind, row) in enumerate(rows, 1):
        texts[kind].append((n, row_order.line(kind, dict(row, taxsimid=n))))
    parts = [(kind, part) for kind, x in texts.items() for part in row_order.chunks(x, 2000)]

    changes, sites = {}, collections.Counter()
    with ProcessPoolExecutor(args.jobs) as pool:
        programs = dict(zip(FILLS, pool.map(build, FILLS)))
        plain = {}
        for name, exe in programs.items():
            tasks = [(exe, kind, part) for kind, part in parts]
            for (_, kind, part), (found, seen) in zip(tasks, pool.map(run_all, tasks)):
                sites.update(seen)
                if name == "plain":
                    plain.update(found)
                if name in ("plain", "trace"):
                    continue
                for n, text in part:
                    if found.get(n) != plain.get(n) and n not in changes:
                        changes[n] = dict(kind=kind, fill=name, row=text,
                                          columns=row_order.changed(plain.get(n), found.get(n)))
        # The trace build differs from the plain one only in what it logs.
        shown = {name: exe for name, exe in programs.items() if name != "trace"}
        ran = [(kind, text) for kind, part in parts for n, text in part if n in plain]
        sample = random.Random(1).sample(ran, min(REPORTS, len(ran)))
        different = [x for x in pool.map(reports, [(shown, *x) for x in sample], chunksize=20) if x[1]]
    refused = [n for n in range(1, len(rows) + 1) if n not in plain]
    print(f"{len(rows)} rows and {len(sample)} detailed reports in {len(programs)} builds, "
          f"{len(refused)} rows refused.")

    failed = row_order.refusals([cases[n - 1][2] if n <= len(cases) else
                                 ("made-up rows", row_order.line(*rows[n - 1])) for n in refused])
    failed = failed or bool(different)
    for text, builds in different[:3]:
        print(f"UNSET VALUE CHANGES A DETAILED REPORT ({len(different)} do), such as {text}")
        for name, lines in builds.items():
            print(f"  build {name}:", *lines, sep="\n    ")
    groups, seen = collections.defaultdict(list), collections.Counter()
    for change in changes.values():
        issue = row_order.known_issue(known["changes"], change)
        seen[issue] += 1
        if issue is None:
            state = row_order.inputs(change)["state"]
            groups[state, change["fill"], tuple(change["columns"])].append(change)
    if len(groups) > 40:
        print(f"{len(groups)} kinds of change. The 40 most frequent:")
    failed = failed or bool(groups)
    for (state, fill, columns), group in sorted(groups.items(), key=lambda x: -len(x[1]))[:40]:
        years = sorted({x["row"].split(",")[1] for x in group})
        print(f"UNSET VALUE CHANGES AN ANSWER: state {state}, {len(group)} rows, "
              f"{years[0]} to {years[-1]}, build {fill}: {' '.join(columns)}")
        row = dict(zip(row_order.HEADERS[group[0]["kind"]], group[0]["row"].split(",")))
        row = {name: value for name, value in row.items() if value != "0"}
        print("    " + ",".join(row) + "\n    " + ",".join(row.values()))
        for name, (x, y) in group[0]["columns"].items():
            print(f"    {name}: {x} in the plain build, {y} in build {fill}")
    for name in known["changes"]:
        print(f"Known: {name}: {seen[name]} rows")
        if examples[name] not in changes:
            print(f"The example of {name} no longer changes. Remove it from unset-known.json.")
            failed = True
    found, wrong = uses(sites, known["uses"])
    if args.out:
        with open(args.out, "w") as f:
            for change in changes.values():
                print(json.dumps(change), file=f)
            for (name, text), entry in sorted(found.items()):
                print(json.dumps(dict(read=name, text=text, at=entry)), file=f)
    if failed or wrong:
        return 1
    print("No answer depends on an unset variable" + (
        ", but for the known faults." if known["changes"] else "."))
    return 0


if __name__ == "__main__":
    sys.exit(main())
