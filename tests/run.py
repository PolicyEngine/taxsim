#!/usr/bin/env python3
"""Check TAXSIM output against tests/expected and report PolicyEngine agreement.

Usage: python3 tests/run.py [path/to/taxsim] [--update | --inputs-only]

Only validated runs can refresh snapshots. PolicyEngine is advisory: count rows
within $1 on both fiitax and siitax, and report missing comparisons separately.
"""
import argparse
import csv
import ctypes
import hashlib
import io
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections import defaultdict
from decimal import Decimal
from itertools import zip_longest
from pathlib import Path

TESTS = Path(__file__).resolve().parent
TIMEOUT = 60
# The nonconvergence diagnostic in src/tcalc2.for is the only saved warning.
CONVERGENCE_WARNING = re.compile(
    r"TAXSIM warning: no convergence after 21 passes for record [0-9]+ "
    r"taxsimid=-?[0-9]+\. year=[0-9]+ state=-?[0-9]+"
)

sys.path.insert(0, str(TESTS.parent / "tools"))
from taxsim_csv import (decimal_number, duplicate_columns, identity, integer, layout,
                        number, rows, wrong_width)
sys.path.pop(0)


def label(position, expected):
    tid, year, state = expected
    return f"row {position} (taxsimid {tid}, year {year}, state {state})"


def execute(exe, text, keys=None, *, rejection=False, allow_stderr=False, cwd=None):
    try:
        result = subprocess.run([exe], input=text, capture_output=True, text=True,
                                timeout=TIMEOUT, cwd=cwd)
    except subprocess.TimeoutExpired:
        raise ValueError(f"timed out after {TIMEOUT}s") from None
    status = 1 if rejection else 0
    if rejection:
        stderr_ok = result.stderr in ("STOP 1", "STOP 1\n")
    elif allow_stderr:
        stderr_ok = all(CONVERGENCE_WARNING.fullmatch(line)
                        for line in result.stderr.splitlines())
    else:
        stderr_ok = not result.stderr
    if (result.returncode != status or not stderr_ok
            or "floating-point exceptions" in result.stderr or "IEEE_" in result.stderr):
        where = ""
        if keys:
            # The first missing output identifies the input that stopped a batch.
            done = max(0, len(result.stdout.splitlines()) - 1)
            if done < len(keys):
                key = list(keys)[done]
                where = label(key[0], keys[key]) + ": "
        raise ValueError(f"{where}exit status {result.returncode}, stderr: {result.stderr!r}")
    # A wrapper can merge a runtime note into the verbose report's debug tail.
    note = re.search(r"^.*(?:IEEE_|floating-point exceptions).*$", result.stdout, re.MULTILINE)
    if note:
        raise ValueError(f"Unexpected floating-point note on stdout: {note[0]}")
    return result


def run(exe, text, keys=None, *, rejection=False):
    return execute(exe, text, keys, rejection=rejection).stdout


def validated(text, columns, keys):
    result = {}
    for key, row in zip_longest(keys, rows(text, columns)):
        if key is None:
            raise ValueError(f"unexpected extra output row {identity(row)}")
        expected = keys[key]
        if row is None:
            raise ValueError(f"missing {label(key[0], expected)}")
        if identity(row) != expected:
            raise ValueError(f"expected {label(key[0], expected)}, got {identity(row)}")
        result[key] = row
    return result


def run_csv(exe, batch):
    columns, keys = layout(batch, default_id="0")
    return validated(run(exe, batch, keys), columns, keys)


def rejection(exe, batch, message, code, control=None):
    out = run(exe, batch, rejection=True)
    prefix, _, diagnostic = out.partition("TAXSIM:")
    lines = [" ".join(line.split()) for line in diagnostic.splitlines()]
    # List-directed Fortran output pads decimal arguments with trailing zeros.
    reasons = message.splitlines()
    for i, line in enumerate(lines[:len(reasons)]):
        lines[i] = re.sub(r"\d+\.\d+", lambda m: m[0].rstrip("0").rstrip("."), line)
    count = int(bool(control))
    request = list(csv.DictReader(io.StringIO(batch)))[count]
    fips = int(number(request.get("statefip", "0")))
    # src/check.for prints the reason, converted record, error code and version.
    start = [
        *reasons,
        f"TAXSIM: Logical Record Number : {count}",
        f"TAXSIM: Law Year : {request['year']}",
        f"TAXSIM: State id (SOI/FIPS) : {request['state']} {fips}",
        "TAXSIM: Data record, as converted:",
    ]
    # The converted record has 57 fields, four per line except the last.
    record = lines[len(start):-2]
    if (lines[:len(start)] != start or len(record) != 15
            or any(not re.fullmatch(r"TAXSIM:(?: [a-z][a-z0-9]* -?[0-9]+){4}", line)
                   for line in record[:-1])
            or not re.fullmatch(r"TAXSIM:(?: [a-z][a-z0-9]* -?[0-9]+){1}", record[-1])
            or lines[-2] != f"TAXSIM: Abandoning processing : {code}"
            or not re.fullmatch(r"TAXSIM: Taxsimtest version of : [0-9]{10}", lines[-1])):
        reason = "pre-1977 state" if code == 16 else message
        raise ValueError(f"Expected {reason} rejection (code {code}) for:\n{batch}{out}")
    if control:
        return next(iter(validated(prefix.rstrip(), *layout(control)).values()))
    if prefix.strip():
        raise ValueError(f"Unexpected output before rejection: {prefix}")


def validate_report(out, tid, year, state):
    # Input Data echoes the ID too. Validate the calculation itself, through
    # the final two F12.2 rates. Debug dumps can follow them (src/out.for).
    parts = out.split("Basic Output:")
    if len(parts) != 2:
        raise ValueError("Missing or duplicate verbose report")
    lines = [" ".join(line.split()) for line in parts[1].splitlines() if line.strip()]
    if (len(lines) < 3 or lines[0] != f"1. Record ID: {tid}."
            or lines[1] != f"2. Year: {year}"
            or (state and not lines[2].startswith(f"3. State (SOI code): {state} "))
            or (not state and lines[2] != "State not specified")):
        raise ValueError(f"Expected verbose report for ID {tid}, year {year}, state {state}")

    # Field 23 has no period. The state and later-law sections are conditional.
    expected = list(range(4, 41 if state else 30))
    if year > 2018:
        expected.append(42)
    if year >= 2013:
        expected.extend((43, 44))
    if year in (2020, 2021):
        expected.append(45)
    fields = []
    for index, line in enumerate(lines[3:], 3):
        if line == "Decomposition of Federal Marginal Rate":
            break
        # Unnumbered subtotals like Total Credits also have two F12.2
        # amounts. Overflow fills the field right up against its label.
        if "****" in line:
            raise ValueError(f"Overflow in verbose calculation: {line}")
        for token in line.split():
            try:
                value = float(token)
            except ValueError:
                continue  # Heading or label
            if not math.isfinite(value):
                raise ValueError(f"Nonfinite verbose calculation: {line}")
        match = re.match(r"([0-9]{1,2})\.? ", line)
        if match:
            field = int(match[1])
            fields.append(field)
            for value in line.split()[-(2 if field >= 10 else 1):]:
                number(value)
    else:
        raise ValueError("Missing verbose rate decomposition")
    if fields != expected:
        raise ValueError(f"Incomplete verbose calculation for ID {tid}: fields {fields}")
    # src/out.for prints both sets of components even when only one applies.
    regular = [
        "Bracket rate from X,Y or Z", "Deduction Phaseout:", "Exemption Phaseout:",
        "Social Security Phasein:", "Child Tax Credit:", "Child Care Credit:",
        "Refundable Part of CTC:", "Earned Income Credit:", "Surtax on 15% bracket:",
        "Exemption Surtax:", "Unemployment Insurance:",
    ]
    if 1971 <= year <= 1981:
        regular.append("Max Tax on Earned Income:")
    regular.extend(["Elderly Credit:", "Percentage Std Deduction:",
                    "Medicare tax on Unearned Inco", "Cares Recovery Rebates:"])
    tail = iter(lines[index + 1:])
    if next(tail, "") != "(taxpayer earned income)":
        raise ValueError("Missing verbose rate components")
    for heading, components in (
        ("Regular Income Tax", regular),
        ("Alternative Minimum Income Tax", ["AMT Bracket Rate", "AMT Phaseout"]),
    ):
        if next(tail, "") != heading:
            raise ValueError(f"Missing verbose section: {heading}")
        for component in components:
            name, _, value = next(tail, "").rpartition(" ")
            if name != component:
                raise ValueError(f"Missing verbose rate: {component}")
            try:
                number(value)
            except ValueError:
                raise ValueError(f"Invalid verbose rate: {name} {value}") from None
    if next(tail, "") not in ("Only Regular Tax Relevant", "Only AMT Rate Relevant"):
        raise ValueError("Incomplete verbose final rates")
    # 1977-86 wage reports print a measured total and, when it differs
    # from the internal formula total, the gap on the line above it.
    total = next(tail, "")
    if 1977 <= year <= 1986 and total.startswith("Not in the parts above:"):
        if not re.fullmatch(r"Not in the parts above: -?[0-9]+\.[0-9]{2}", total):
            raise ValueError(f"Invalid verbose rate: {total}")
        total = next(tail, "")
    if (not re.fullmatch(r"Total Marginal Rate: -?[0-9]+\.[0-9]{2}", total)
            or not re.fullmatch(r"FICA \(selected mtr\): -?[0-9]+\.[0-9]{2}", next(tail, ""))):
        raise ValueError("Incomplete verbose final rates")


def report_for(exe, batch):
    row = next(csv.DictReader(io.StringIO(batch)))
    out = run(exe, batch)
    # F20.0 rounds the special -1.5 diagnostic ID to -2.
    validate_report(out, round(number(row.get("taxsimid", "0"))),
                    integer(row["year"]), integer(row.get("state", "0")))
    return out


def check_report(exe, batch, checks):
    out = report_for(exe, batch)
    for label, index, expected in checks:
        values = [number(line.split()[index]) for line in out.splitlines()
                  if line.strip().startswith(label)]
        if values != [expected]:
            raise ValueError(f"Expected {label} {expected}, got {values} for:\n{batch}")
    return out


def check_1976_credit_rates(exe):
    # Form 1040 line 17b stops at $180. The standard deduction
    # still grows by 16 cents, so the 25% bracket costs 21%.
    header = "taxsimid,year,state,mstat,page,pwages,idtl\n"
    for age, wages, general, rate in (
        (40, 12500, 180, 21),
        (40, 11000, 169.80, 19.32),
        (40, 10625, 163.50, 19.32),
        # Schedule R starts withdrawing at $7,500.
        (65, 7500, 86, 26.5),
    ):
        check_report(exe, header + f"1,1976,0,1,{age},{wages},5\n", [
            ("21. General Tax Credit", -2, general),
            ("7. Federal Marginal Rate:", -1, rate),
            ("Total Marginal Rate:", -1, rate),
        ])

    # The two-senior phaseout ends at the standard deduction cap.
    check_report(exe, "taxsimid,year,state,mstat,page,sage,pwages,idtl\n"
                 "1,1976,0,2,65,65,17500,5\n", [
        ("7. Federal Marginal Rate:", -1, 22),
        ("Total Marginal Rate:", -1, 22),
    ])


def check_gift_limit_rates(exe):
    # #453. An extra dollar of AGI raises a binding gift limit, by 60 cents
    # for cash alone and 30 for property. AGI is $100,000. With $65,000 of
    # cash the rate is 12% x (1 - .6). With $20,000 of cash and $40,000 of
    # property, both fit 50% exactly and 30% binds: 22% x (1 - .3).
    header = "year,state,mstat,page,pwages,charcash,charprop,mortgage,mtr,idtl\n"
    for year in (2023, 2024, 2025):
        for gifts, rate in (("65000,0,10000", 4.80), ("20000,40000,0", 15.40)):
            check_report(exe, header + f"{year},0,1,40,100000,{gifts},86,5\n",
                         [("Total Marginal Rate:", -1, rate)])
    # Gifts a cent under, at and a cent over each limit at $120,001 of AGI,
    # compared in whole cents. Up to the limit an extra dollar of AGI adds
    # nothing to the gift, so the bracket rate applies. Limits: 60% in cash,
    # 30% in property, and 50% in all, with property at and below 30%.
    header = "year,state,mstat,page,pwages,pensions,charcash,charprop,mortgage,mtr,idtl\n"
    for year in (2019, 2020, 2021, 2023, 2024, 2025):
        cases = [("0,36000.29", 22), ("0,36000.30", 22), ("0,36000.31", 15.40)]
        if year not in (2020, 2021):
            mixed = 22 if year == 2019 else 12
            cases += [("72000.59,0", 12), ("72000.60,0", 12), ("72000.61,0", 4.80),
                      ("24000.19,36000.30", mixed), ("24000.20,36000.30", mixed),
                      ("24000.21,36000.30", mixed * .5),
                      ("24000.20,36000.31", mixed * .7),
                      ("36000.30,24000.19", mixed), ("36000.30,24000.20", mixed),
                      ("36000.30,24000.21", mixed * .5)]
        for gifts, rate in cases:
            check_report(exe, header + f"{year},0,1,40,100001,20000,{gifts},17000,86,5\n",
                         [("Total Marginal Rate:", -1, round(rate, 2))])
    # 60% of $120,001.01 is $72,000.606 and rounds up to the gift.
    check_report(exe, header + "2024,0,1,40,100001.01,20000,72000.61,0,17000,86,5\n",
                 [("Total Marginal Rate:", -1, 12)])


def check_rebate_rates(exe):
    # #811. Each 2020 payment loses 5%. In 2021 divide the full
    # payment by the range, adding 5% for the enhanced child credit.
    header = "taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,pwages,pensions,mtr,idtl\n"

    def check(year, status, children, agi, rate):
        ages = ",".join(str(age if i < children else 0) for i, age in enumerate((10, 9, 8)))
        fields = f"{year},0,{status},40,{40 if status == 2 else 0},{children},{ages},{agi - 20000}"
        check_report(exe, header + f"1,{fields},20000,86,5\n",
                     [("Total Marginal Rate:", -1, round(rate, 2))])
        batch = header + f"1,{fields},20000,86,2\n2,{fields},20001,86,2\n"
        base, raised = run_csv(exe, batch).values()
        change = round(100 * (number(raised["fiitax"]) - number(base["fiitax"])))
        # Each printed tax is rounded to cents.
        if abs(change - rate) >= 1:
            raise ValueError(f"Expected {rate}%, got {change}% for:\n{batch}")

    check(2020, 2, 0, 160000, 22 + 5 + 5)
    check(2020, 1, 0, 78000, 22 + 5 + 5)
    check(2020, 1, 0, 95000, 22 + 5)
    check(2021, 2, 0, 155000, 22 + 100 * 2800 / 10000)
    check(2021, 1, 0, 77000, 22 + 100 * 1400 / 5000)
    check(2021, 1, 1, 116000, 24 + 5 + 100 * 2800 / 7500)
    check(2021, 2, 3, 154000, 22 + 5 + 100 * 7000 / 10000)

    # Within half a cent the next dollar starts at the boundary.
    check(2020, 1, 0, 74999.996, 32)
    check(2020, 1, 0, 86999.996, 27)
    check(2020, 1, 0, 98999.996, 24)
    check(2021, 1, 0, 74999.996, 50)
    check(2021, 1, 0, 79999.996, 22)

    # Status, children, start, bracket, 2020 endpoints, 2021 width.
    for status, kids, start, bracket, small, large, width in (
            (1, 0, 75000, 22, 87000, 99000, 5000),
            (6, 0, 75000, 22, 87000, 99000, 5000),
            (2, 0, 150000, 22, 174000, 198000, 10000),
            (1, 1, 112500, 24, 136500, 146500, 7500),
            (5, 1, 150000, 22, 174000, 184000, 10000)):
        credit = 1400 * (1 + (status == 2) + kids)
        enhanced = 5 if kids else 0
        for step in (-1, 0, 1):
            active = step >= 0
            check(2020, status, kids, start + step, bracket + 10 * active)
            check(2020, status, kids, small + step, bracket + (5 if active else 10))
            # Singles, separate and joint cross into 24% before the last payment ends.
            last = 22 if status == 5 else 24
            check(2020, status, kids, large + step, last + (0 if active else 5))
            rebate = 100 * credit / width
            check(2021, status, kids, start + step, bracket + (enhanced + rebate) * active)
            check(2021, status, kids, start + width + step,
                  bracket + enhanced + (0 if active else rebate))

    # #822. The case file works these totals out by hand.
    totals = {1: 59.20, 2: 92.50, 5: 66.33, 6: 24, 7: 66.33, 8: 41.81, 9: 48.43,
              10: 32, 11: -8, 12: 0, 13: 32, 14: 22, 15: 40, 16: 10, 17: 24,
              18: 33.98, 19: 13.5, 20: 12, 21: 36.30, 22: 31.80}
    rebates = {1: 18.50, 2: 51.80, 5: 37.33, 6: 0, 13: 10, 14: 0}
    with (TESTS / "cases/rebate-marginal-rates.csv").open() as f:
        for row in csv.DictReader(line for line in f if not line.startswith("#")):
            tid = int(row["taxsimid"])
            if tid not in totals:
                continue
            row["idtl"] = 5
            batch = ",".join(row) + "\n" + ",".join(map(str, row.values())) + "\n"
            checks = [("Total Marginal Rate:", -1, totals[tid])]
            if tid in rebates:
                checks.append(("Cares Recovery Rebates:", -1, rebates[tid]))
            check_report(exe, batch, checks)


def check_elderly_thresholds(exe):
    # #249. The Wisconsin row is a separate return with one dependent.
    # Compare Schedule Y ($4,200) with Schedule X ($5,200) for a single.
    header = "year,state,mstat,page,depx,age1,pwages,idtl\n"
    for case, tax in (("1984,50,6,40,1,5,6200,5", 297.50),
                      ("1984,0,1,40,0,0,6200,5", 353)):
        check_report(exe, header + case + "\n", [
            ("Tentative Elderly Credit", -2, 0),
            ("4. Federal IIT Liability:", -1, tax),
        ])

    # #203. Montana row 1 earns 15% of ($5,000 - $1,500) at age 65.
    # Inspect the tentative amount before any federal tax limit.
    header = "year,state,mstat,page,depx,age1,pwages,mortgage,idtl\n"
    for age, credit in ((40, 0), (65, 525)):
        check_report(exe, header + f"1986,27,1,{age},1,10,10500,2400,5\n",
                     [("Tentative Elderly Credit", -2, credit)])

    # Schedule R onset and exhaustion, including either qualifying
    # spouse. At the former separate-return cutoffs no credit applies.
    header = "taxsimid,year,state,mstat,page,sage,pwages,swages,gssi,ui,idtl"
    batch = [header]
    expected = []
    for year in range(1976, 1987):
        for status, age, spouse, onset, base in (
                (1, 65, 0, 7500, 2500), (6, 65, 0, 5000, 1875),
                (2, 65, 40, 10000, 2500), (2, 40, 65, 10000, 2500),
                (2, 65, 65, 10000, 3750)):
            if year >= 1984:
                base *= 2
            for benefits in (0, 1500):
                taxable = benefits // 2 if status == 6 and year >= 1984 else 0
                for threshold in (onset, onset + 2 * (base - benefits)):
                    for step in (-1, 0, 1):
                        agi = threshold + step
                        credit = .15 * max(0, base - benefits - max(0, agi - onset) / 2)
                        if status == 6:
                            credit = 0
                        fields = f"{status},{age},{spouse},{agi - taxable},0,{benefits},0"
                        if year == 1976:
                            case = f"{header}\n1,1976,0,{fields},5\n"
                            report = report_for(exe, case)
                            # The base dollar amount precedes the +$1 column.
                            amounts = [number(line.split()[-2]) for line in report.splitlines()
                                       if line.strip().startswith("Tentative Elderly Credit")]
                            rates = [number(line.split()[-1]) for line in report.splitlines()
                                     if line.strip().startswith(("Total Marginal Rate:",
                                                                 "7. Federal Marginal Rate:"))]
                            if (len(amounts) != 1 or abs(amounts[0] - credit) > .0051 or
                                    len(rates) != 2 or abs(rates[0] - rates[1]) > .0101):
                                raise ValueError(f"Expected credit {credit} and matching rates, "
                                                 f"got {amounts}, {rates} for {case}")
                        else:
                            batch.append(f"{len(batch)},{year},40,{fields},2")
                            expected.append((agi, credit))

        # $1,000 UI at the start of inclusion and, with two
        # earners, where the entire benefit becomes taxable.
        for step in (-1, 0, 1):
            if year >= 1979:
                wages = (19000 if year < 1982 else 11000) + step
                agi = wages + max(0, step / 2)
                limit = 2500 if year < 1984 else 5000
                batch.append(f"{len(batch)},{year},40,1,65,0,{wages},0,0,1000,2")
                expected.append((agi, .15 * max(0, limit - (agi - 7500) / 2)))
            if year < 1982:
                continue
            pct = .05 if year == 1982 else .10
            wages = 8000 + step
            agi = wages * (1 - pct) + 11000 + 1000 + min(0, step / 2)
            batch.append(f"{len(batch)},{year},40,2,65,40,{wages},11000,0,1000,2")
            expected.append((agi, .15 * max(0, limit - (agi - 10000) / 2)))
            for age, spouse in ((65, 40), (40, 65), (65, 65)):
                amount = limit * (1.5 if age == spouse else 1)
                for threshold in (10000, 10000 + 2 * amount):
                    secondary = threshold - 3000 * (1 - pct)
                    agi = threshold + step * (1 - pct)
                    batch.append(f"{len(batch)},{year},40,2,{age},{spouse},"
                                 f"{3000 + step},{secondary},0,0,2")
                    expected.append((agi, .15 * max(0, amount - max(0, agi - 10000) / 2)))

    for i, row in enumerate(run_csv(exe, "\n".join(batch) + "\n").values(), 1):
        agi, credit = expected[i - 1]
        tax = max(0, number(row["v19"]) - number(row["v21"]) - credit)
        if (abs(number(row["v10"]) - agi) > .0051 or
                abs(number(row["fiitax"]) - tax) > .0101 or
                abs(number(row["srate"]) - number(row["v41"])) > .0101):
            raise ValueError(f"Expected AGI {agi}, tax {tax} and matching RI rates "
                             f"for {batch[i]}, got {row}")


def check_1983_86_brackets(exe):
    # PL 97-34 sections 101 and 104. Each threshold starts the
    # indicated rate on the next cent. Separate returns halve Y.
    single = (2300, 3400, 4400, 6500, 8500, 10800, 12900, 15000,
              18200, 23500, 28800, 34100, 41500, 55300, 81800)
    joint = (3400, 5500, 7600, 11900, 16000, 20200, 24600, 29900,
             35200, 45800, 60000, 85600, 109400, 162400)
    head = (2300, 4400, 6500, 8700, 11800, 15000, 18200, 23500,
            28800, 34100, 44700, 60600, 81800, 108300)
    rates83 = {
        single: (11, 13, 15, 15, 17, 19, 21, 24, 28, 32, 36, 40, 45, 50),
        joint: (11, 13, 15, 17, 19, 23, 26, 30, 35, 40, 44, 48, 50),
        head: (11, 13, 15, 18, 19, 21, 25, 29, 34, 37, 44, 48, 50),
    }
    rates84 = {
        single: (11, 12, 14, 15, 16, 18, 20, 23, 26, 30, 34, 38, 42, 48, 50),
        joint: (11, 12, 14, 16, 18, 22, 25, 28, 33, 38, 42, 45, 49, 50),
        head: (11, 12, 14, 17, 18, 20, 24, 28, 32, 35, 42, 45, 48, 50),
    }
    # Form 1040 instructions, p. 43 in both years. Accumulate the
    # base tax from bracket widths independently of the Fortran tables.
    limits = {
        1985: {
            single: (2390, 3540, 4580, 6760, 8850, 11240, 13430, 15610,
                     18940, 24460, 29970, 35490, 43190, 57550, 85130),
            joint: (3540, 5720, 7910, 12390, 16650, 21020, 25600, 31120,
                    36630, 47670, 62450, 89090, 113860, 169020),
            head: (2390, 4580, 6760, 9050, 12280, 15610, 18940, 24460,
                   29970, 35490, 46520, 63070, 85130, 112720),
        },
        1986: {
            single: (2480, 3670, 4750, 7010, 9170, 11650, 13920, 16190,
                     19640, 25360, 31080, 36800, 44780, 59670, 88270),
            joint: (3670, 5940, 8200, 12840, 17270, 21800, 26550, 32270,
                    37980, 49420, 64750, 92370, 118050, 175250),
            head: (2480, 4750, 7010, 9390, 12730, 16190, 19640, 25360,
                   31080, 36800, 48240, 65390, 88270, 116870),
        },
    }
    # Pensions avoid Schedule W. Specify no children under 19 so
    # the first cent of wages cannot earn EIC in the rate check.
    # A single pass prevents state tax from feeding back into deductions.
    batch = ["taxsimid,year,state,mstat,page,depx,dep18,pensions,opt1,opt1v,idtl"]
    expected = []
    for year, exemption, ri in ((1983, 1000, .2675), (1984, 1000, .255),
                                (1985, 1040, .2315), (1986, 1080, .2221)):
        rates = rates83 if year == 1983 else rates84
        filers = [(1, 0, single), (2, 0, joint), (6, 0, joint), (1, 1, head)]
        if year >= 1985:
            filers.append((5, 1, joint))  # Qualifying surviving spouse.
        for status, deps, schedule in filers:
            thresholds = limits[year][schedule] if year >= 1985 else schedule
            divisor = 2 if status == 6 else 1
            exempt = exemption * (1 + deps + (status == 2))
            previous = rate = tax = 0
            # 1983 ends one bracket earlier than 1984.
            for limit, following in zip(thresholds, rates[schedule]):
                boundary = limit // divisor
                tax += (boundary - previous) * rate / 100
                for step, marginal in ((-1, rate), (0, following), (1, following)):
                    income = boundary + exempt + step
                    batch.append(f"{len(batch)},{year},40,{status},40,{deps},0,{income},91,1,2")
                    expected.append((tax + step * marginal / 100, ri * marginal,
                                     thresholds[0] // divisor, exempt))
                previous, rate = boundary, following
    results = run_csv(exe, "\n".join(batch) + "\n")
    for i, (row, (tax, rate, zba, exempt)) in enumerate(zip(results.values(), expected), 1):
        if (number(row["v13"]) != zba or number(row["v14"]) != exempt or
                abs(number(row["v19"]) - tax) > .0051 or
                abs(number(row["v41"]) - rate) > .0051):
            raise ValueError(f"Expected zero bracket {zba}, exemptions {exempt}, tax {tax} "
                             f"and RI rate {rate} for {batch[i]}, got {row}")


def check_2001_credit(exe):
    # The verbose report separates the regular rate from the total
    # and shows the credits applied to regular tax plus AMT.
    header = "taxsimid,year,state,mstat,page,pwages,proptax,ltcg,depx,age1,idtl\n"
    for inputs, credits, rate in (
        ("8,20,8000,0,0,0,0", 0, 15),
        ("1,20,7450,0,0,0,0", 0, 10),
        ("1,40,7450,0,4000,0,0", 200, 10),
        ("1,40,80000,77100,0,0,0", 0, 21),
        ("1,40,80000,73000,0,0,0", 205, 21),
        # CTC after line 47. The refundable amount falls from
        # $100 to zero. EIC withdrawal adds 15.98 points in both.
        ("1,40,17450,0,0,1,7", 750, 25.98),
        ("1,40,18450,0,0,1,7", 900, 25.98),
    ):
        check_report(exe, header + f"1,2001,0,{inputs},5\n", [
            ("Total Credits", -2, credits),
            ("Bracket rate from X,Y or Z", -1, 15),
            ("7. Federal Marginal Rate:", -1, rate),
            ("Total Marginal Rate:", -1, rate),
        ])


def check_eic_age_rates(exe):
    # idtl=5 prints the EIC's rate. When the age test removes the credit,
    # it removes the rate too, and the decomposition's total falls by that
    # rate. Joint, no qualifying children: in 2021 (law87) the phase-out
    # ends at $27,376.99 and the age floor is 19; in 2024 (law24) it
    # starts at $17,250 and the floor is 25.
    joint = "taxsimid,year,state,mstat,page,sage,depx,pwages,idtl\n"
    for year, wages, eic, cases in (
        (2021, 27370, 15.3, ((30, 1.07, 15.3, 25.3), (18, 0, 0, 10))),
        (2024, 20000, 7.65, ((30, 421.62, 7.65, 7.65), (24, 0, 0, 0))),
    ):
        totals = []
        for age, credit, rate, federal in cases:
            out = check_report(exe, joint + f"1,{year},0,2,{age},{age},0,{wages},5\n", [
                ("7. Federal Marginal Rate:", -1, federal),
                ("Earned Income Credit:", -1, rate),
                ("25. Earned Income Credit", -2, credit),
            ])
            totals += [number(line.split()[-1]) for line in out.splitlines()
                       if line.strip().startswith("Total Marginal Rate:")]
        if len(totals) != 2 or round(totals[0] - totals[1], 2) != eic:
            raise ValueError(f"Expected the {year} decomposition total to fall by {eic}, got {totals}")
    # A dependent aged 20 isn't a qualifying child, so the age test
    # applies: $983.33 at age 30, nothing at 18.
    single = "taxsimid,year,state,mstat,page,depx,age1,pwages,idtl\n"
    for age, credit, rate in ((30, 983.33, 15.3), (18, 0, 0)):
        check_report(exe, single + f"1,2021,0,1,{age},1,20,15000,5\n", [
            ("7. Federal Marginal Rate:", -1, rate),
            ("Earned Income Credit:", -1, rate),
            ("25. Earned Income Credit", -2, credit),
        ])


def check_child_eitc_dependents(exe, case, results):
    # Check the worksheet amounts even during snapshot updates.
    with case.open() as stream:
        records = {int(row["taxsimid"]): row for row in csv.DictReader(
            line for line in stream if not line.startswith("#"))}

    def report(tid, checks, **overrides):
        row = dict(records[tid], idtl=5, **overrides)
        batch = ",".join(row) + "\n" + ",".join(map(str, row.values())) + "\n"
        check_report(exe, batch, checks)

    for tid, deduction, tax in ((1, 19, 2185.80), (2, 0, 2186.75), (3, 0, 2186.75),
                                (4, 0, 2186.75), (5, 8090, 3658)):
        report(tid, [("Federal tax deduction", -2, deduction), ("5. State IIT Liability:", -1, tax)])

    for tid in (11, 12):
        report(tid, [
            ("Social Security Phasein:", -1, 12.75),
            ("Child Tax Credit:", -1, 0),
            ("Earned Income Credit:", -1, 0),
            ("Total Marginal Rate:", -1, 27.75),
            ("Bracket Rate", -2, 7.22),
        ])
    # Pub. 915. The lower tier, the flat after half the benefits,
    # the upper tier, the overall cap and supplied MFS benefits.
    for year, lower in ((1993, 7.50), (2000, 7.50), (2024, 5), (2025, 5)):
        report(44, [("Social Security Phasein:", -1, lower)],
               year=year, pwages=1000, pensions=22000, gssi=12000)
        report(44, [("Social Security Phasein:", -1, 0)],
               year=year, pwages=1000, pensions=29000, gssi=4000)
    for tid in (43, 44, 45, 46):
        report(tid, [("Social Security Phasein:", -1, 10.20 if tid % 2 == 0 else 0)])
    for year in (2000, 2023, 2024, 2025):
        report(12, [("Social Security Phasein:", -1, 0)],
               year=year, state=0, pwages=20000, gssi=50000, opt1=86, opt1v=1)

    # Form 8812 payroll limit, then Schedule 8812 lines 16a and 16b.
    # Option 88 keeps the joint credit on the same $50 step.
    for tid, amount, rate in (
        (13, 76.50, -7.65), (14, 76.50, -7.65), (15, 76.50, -7.65),
        (16, 141.25, -5.65), (17, 141.25, -5.65),
        (19, 439, 17), (21, 1052, 17), (59, 414, 12), (61, 1027, 12),
        (20, 1700, 0), (22, 1700, 0), (60, 1700, 0), (62, 1700, 0),
    ):
        report(tid, [
            ("Additional CTC", -2, amount),
            ("Refundable Part of CTC:", -1, rate),
            ("Total Marginal Rate:", -1, rate),
            ("7. Federal Marginal Rate:", -1, rate),
        ])

    # 2021 enhancement and ordinary phaseouts, with a plateau between.
    for wages, option, rate, total in ((100000, 0, 0, 12), (160000, 0, 5, 27),
                                       (160100, 88, 0, 22), (200000, 0, 0, 24),
                                       (412000, 0, 5, 37)):
        report(18, [("Child Tax Credit:", -1, rate), ("Total Marginal Rate:", -1, total),
                    ("7. Federal Marginal Rate:", -1, total)],
               pwages=wages, opt1=option, opt1v=int(bool(option)))

    # The phase-in is 34% of wages. Only the declining limit
    # sees the extra 85 cents in AGI (15.98% x 1.85).
    for tid, rate, total in ((23, -34, -34), (63, -34, -11.80), (64, 29.56, 51.76),
                             (65, -34, -34), (66, 29.56, 51.76),
                             (67, -34, -34), (68, 29.56, 48.06)):
        checks = [("Earned Income Credit:", -1, rate), ("Total Marginal Rate:", -1, total),
                  ("7. Federal Marginal Rate:", -1, total)]
        if rate < 0:
            checks.extend([("25. Earned Income Credit", -2, 340),
                           ("25. Earned Income Credit", -1, 340.34)])
        report(tid, checks)

    for tid, fields in {
        6: dict(siitax=842.69), 7: dict(siitax=858.69), 8: dict(siitax=874.69),
        11: dict(v12=9600, v41=7.22), 12: dict(v12=7650, v41=7.22),
        24: dict(v13=4150), 25: dict(v13=4400),
        26: dict(v13=17450, v18=4050, fiitax=405),
        27: dict(v13=1329.35, fiitax=48), 28: dict(v13=1329.35, fiitax=48),
        29: dict(v18=100), 30: dict(v10=1000), 31: dict(siitax=1680),
        32: dict(v14=2050, v15=0, v18=16700), 33: dict(v14=2800, v15=0),
        34: dict(v18=480), 35: dict(v36=9500, siitax=210.90),
        36: dict(v34=500, siitax=108.50),
        37: dict(v25=0, srebate=0), 38: dict(v25=0, srebate=0),
        39: dict(v25=0, srebate=0), 40: dict(v13=3400, v18=1600),
        41: dict(v13=3450, v18=1550), 42: dict(v13=3450, v18=1550),
        # 1977 and 1979 subtract $8, then $20 from 1980.
        47: dict(staxbc=1028.60), 48: dict(staxbc=1069.68),
        49: dict(staxbc=767.68), 50: dict(staxbc=820.60),
        51: dict(staxbc=970.44), 57: dict(staxbc=1274.84),
        69: dict(v14=3100, v22=1000), 70: dict(v14=0, v15=0, v22=0),
        71: dict(v14=2744, v15=56), 72: dict(v14=2800, v18=13200),
        73: dict(v18=480, fiitax=48, frate=8),
        74: dict(v34=1000), 75: dict(v34=1000), 76: dict(v36=4500),
        77: dict(v36=4500), 78: dict(v36=2500), 79: dict(v36=4500),
        80: dict(v13=1379.35, fiitax=44), 81: dict(v13=1379.35, fiitax=44),
    }.items():
        for field, expected in fields.items():
            actual = num(results[str(tid)], field)
            if actual != expected:
                raise ValueError(f"ID {tid} expected {field} {expected}, got {actual}")


def check_verbose_rate_decomposition(exe):
    # In 1998 the $1,200 CTC absorbs all regular tax. The EIC
    # exceeds payroll, so the refund is zero. From 2005 a dependent
    # cannot claim the children for either credit.
    # In 2021 the ODC appears only in the nonrefundable credit total.
    header = "year,state,mstat,page,pwages,depx,dep13,dep17,dep18,dep6,childcare,idtl\n"
    for year, wages, counts, expenses, ctc, credits, care, total in (
        (1998, 20000, "3,3,3,3,1", 0, 1147.50, 1147.50, 0, 21.06),
        (2005, 20000, "3,3,3,3,1", 0, 0, 0, 0, 15),
        (2018, 30000, "1,1,1,1,1", 1500, 0, 0, 0, 12),
        (2021, 90000, "3,1,2,3,1", 0, 0, 0, 0, 22),
    ):
        check_report(exe, header + f"{year},0,8,20,{wages},{counts},{expenses},5\n", [
            ("22. Child Tax Credit", -2, ctc),
            ("Additional CTC", -2, 0),
            ("Total Credits", -2, credits),
            ("Child Tax Credit:", -1, 0),
            ("Refundable Part of CTC:", -1, 0),
            *([("Earned Income Credit:", -1, 0)] if year >= 2005 else []),
            ("Child Care Credit:", -1, care),
            ("7. Federal Marginal Rate:", -1, total),
            ("Total Marginal Rate:", -1, total),
        ])

    # Schedule R loses 15% of half the extra dollar. The general
    # credit grows by two cents, so the total is 21 + 7.5 - 2.
    header = "year,state,mstat,page,pwages,idtl\n"
    check_report(exe, header + "1977,0,1,70,8000,5\n", [
        ("Tentative Elderly Credit", -2, 337.50),
        ("Elderly Credit:", -1, 7.50),
        ("Not in the parts above:", -1, -2),
        ("7. Federal Marginal Rate:", -1, 26.50),
        ("Total Marginal Rate:", -1, 26.50),
    ])

    # validate_report requires exactly one care rate. Compare it with
    # the base dollars separately. The 1984 and 2020 phase-down costs
    # one percentage point per $2,000 of AGI, or 0.75 on $1,500.
    header = "year,state,mstat,page,depx,age1,pwages,intrec,childcare,idtl\n"
    for year, wages, interest, amount, care, total in (
        (1976, 1000, 20000, 200, -20, 11),  # earned income limits expenses
        (1978, 30000, 0, 300, 0, 41),
        (1984, 20000, 0, 375, .75, 20.75),
        (2020, 30000, 0, 412.50, .75, 26.73),
        # Law24 steps between percentages. The credit stays at 27%
        # across this dollar, but the 2025 ACTC hits its $1,700 cap.
        (2024, 30000, 0, 405, 0, 25.98),
        (2025, 30000, 0, 405, 0, 15.98),
    ):
        checks = [
            ("24. Child Care Credit", -2, amount),
            ("Child Care Credit:", -1, care),
            ("Elderly Credit:", -1, 0),
            ("7. Federal Marginal Rate:", -1, total),
            ("Total Marginal Rate:", -1, total),
        ]
        if year >= 2024:
            # More tax after care unlocks the same amount of CTC.
            checks.extend([("Child Tax Credit:", -1, -10),
                           ("Refundable Part of CTC:", -1, 10 if year == 2024 else 0)])
        check_report(exe, header + f"{year},0,3,40,1,4,{wages},{interest},1500,5\n", checks)

    # The 27% band includes $31,000. The next dollar drops the
    # credit by $15. Only line 7 clips the difference to 999.
    check_report(exe, header + "2024,0,3,40,1,4,30999,0,1500,5\n", [
        ("24. Child Care Credit", -2, 405),
        ("24. Child Care Credit", -1, 405),
        ("Child Care Credit:", -1, 0),
    ])
    check_report(exe, header + "2024,0,3,40,1,4,31000,0,1500,5\n", [
        ("24. Child Care Credit", -2, 405),
        ("24. Child Care Credit", -1, 390),
        ("Child Care Credit:", -1, 1500),
        ("7. Federal Marginal Rate:", -1, 999),
        ("Total Marginal Rate:", -1, 1525.98),
    ])

    # Crossing the step costs 15 cents on $15 of care. Option 73
    # makes the credit refundable and removes it from line 24.
    check_report(exe, "year,state,mstat,page,depx,age1,pwages,childcare,opt1,opt1v,idtl\n"
                 "2024,0,3,40,1,4,31000,15,73,1,5\n", [
        ("24. Child Care Credit", -2, 0),
        ("Child Care Credit:", -1, 15),
        ("Total Marginal Rate:", -1, 40.98),
    ])

    # With option 86 the supplied benefits stay fixed even in the
    # range where the Social Security worksheet would phase them in.
    check_report(exe, "year,state,mstat,page,pwages,gssi,opt1,opt1v,idtl\n"
                 "2024,0,6,67,20000,50000,86,1,5\n", [
        ("Social Security Phasein:", -1, 0),
        ("Total Marginal Rate:", -1, 10),
    ])

    # Slot 138 holds $22,800 on this AMT worksheet. Only law60
    # stores the percentage standard deduction rate there.
    check_report(exe, "year,state,mstat,page,pwages,ltcg,idtl\n"
                 "1999,0,1,40,10000,80000,5\n", [
        ("Percentage Std Deduction:", -1, 0),
        ("AMT Phaseout", -1, 0),
    ])
    for wages, label in ((60000, "Surtax on 15% bracket:"), (100000, "Exemption Surtax:")):
        check_report(exe, f"year,state,mstat,page,pwages,idtl\n1988,0,1,40,{wages},5\n", [
            (label, -1, 5),
            ("Total Marginal Rate:", -1, 33),
        ])
    # Just inside the old surtax range, between 1991 exemption steps.
    check_report(exe, "year,state,mstat,page,pwages,opt1,opt1v,idtl\n"
                 "1991,0,1,40,107835,88,1,5\n", [
        ("20. Exemption Surtax 1988-90", -2, 0),
        ("Exemption Surtax:", -1, 0),
        ("Total Marginal Rate:", -1, 31),
    ])


def check_early_care_rates(exe):
    # Form 2441 lines 4-7. On a joint return at $29,000 AGI the
    # lower primary wage also raises the two-earner deduction.
    header = ("taxsimid,year,state,mstat,page,sage,depx,age1,pwages,"
              "swages,intrec,childcare,idtl,opt1,opt1v\n")
    for year in (1977, 1981):
        for primary, spouse, care in ((1000, 23000, -20), (23000, 1000, 0), (1000, 1000, 0)):
            batch = (header + f"1,{year},0,2,35,35,1,5,{primary},{spouse},"
                     "20000,2400,5,0,0\n")
            check_report(exe, batch, [("Child Care Credit:", -1, care)])

    for wages, spouse, interest, option, care, total in (
        (27000, 0, 0, 88, 0, 28),
        (1000, 0, 28000, 0, -20, 8),
        (1000, 28000, 100, 0, -20.05, 2.45),
        (1000, 28000, 100, 88, -20, 2.50),
        (28000, 1000, 100, 0, .50, 25.50),
        (1000, 1000, 27100, 0, .50, 25.50),
    ):
        status = "2,35,35" if spouse else "1,35,0"
        batch = (header + f"1,1984,0,{status},1,5,{wages},{spouse},{interest},"
                 f"2400,5,{option},{int(option != 0)}\n")
        checks = [
            ("Child Care Credit:", -1, care),
            ("7. Federal Marginal Rate:", -1, total),
        ]
        # Schedule W's separate contribution to the analytical total
        # on a rising lower wage is covered by #241.
        if not spouse or wages >= spouse:
            checks.append(("Total Marginal Rate:", -1, total))
        check_report(exe, batch, checks)

    # With no expenses, the care calculation cannot change the rate.
    header = "taxsimid,year,state,mstat,page,sage,pwages,swages,psemp,idtl\n"
    check_report(exe, header + "1,1984,0,2,35,35,29000,31000,10000,5\n", [
        ("Child Care Credit:", -1, 0),
        ("Total Marginal Rate:", -1, 42),
    ])


def check_care_credit_limit(exe):
    # 1998-99 Forms 2441 and 1040 cap care at regular tax, before
    # AMT. With the CTC phased out, check total credits (c(58)) too.
    header = ("taxsimid,year,state,mstat,page,sage,depx,age1,pwages,swages,"
              "childcare,proptax,otheritem,idtl")
    for year, prop, other, regular, amt, utah in (
        (1999, 44250, 67500, 0, 1950, 25.01),
        (1998, 44400, 67500, 0, 1950, 24.15),
        # At $2,040 taxable income both years' 1040 tax tables and
        # the continuous schedule give $306, below $480 of care.
        (1999, 0, 109710, 306, 0, 130.31),
        (1998, 0, 109860, 306, 0, 128.73),
    ):
        batch = (header + ",opt1,opt1v\n"
                 f"1,{year},45,2,45,45,1,5,60000,60000,2400,{prop},{other},5,30,1\n")
        check_report(exe, batch, [
            ("28. Income Tax Before Credits", -2, regular),
            ("24. Child Care Credit", -2, regular),
            ("Total Credits", -2, regular),
            ("27. AMT", -2, amt),
            ("Federal tax deduction", -2, amt / 2),
            ("5. State IIT Liability:", -1, utah),
            # 26% tentative minimum tax less 15% regular tax.
            ("Total Marginal Rate:", -1, 11 if amt else 0),
        ])

    # Without option 30 the state deduction feeds back into federal
    # tax for three passes. The credit cap must hold at +$0.01 too.
    for options in ("0,0", "88,1"):
        batch = (header + ",opt1,opt1v\n"
                 f"1,1999,45,2,45,45,1,5,60000,60000,2400,39750,70000,2,{options}\n")
        row = next(iter(run_csv(exe, batch).values()))
        actual = tuple(number(row[k]) for k in ("fiitax", "siitax", "frate", "srate"))
        expected = (1016.09, 107.29, 11.59, 3.96)
        if actual != expected:
            raise ValueError(f"Expected {expected}, got {actual} for:\n{batch}")


def check_la_or_actc_ia(exe, case, results):
    # Some worksheet amounts and internal rates have no CSV column.
    with case.open() as stream:
        records = {int(row["taxsimid"]): row for row in csv.DictReader(
            line for line in stream if not line.startswith("#"))}

    def report(tid, checks, **overrides):
        row = dict(records[tid], idtl=5, **overrides)
        batch = ",".join(row) + "\n" + ",".join(map(str, row.values())) + "\n"
        return check_report(exe, batch, checks)

    # OR takes tax including AMT, subject to the cap. IA stops in
    # 2023, even if option 79 moves only the state across that date.
    for tid, deduction, taxable in (
        (20, 1100, 27400), (21, 3000, 25500), (22, 1100, 27400),
        (23, 1100, 27400), (24, 1300, 10700), (26, 1260, 8040),
        (28, 1200, 43960), (30, 1200, 43305), (31, 800, 43530),
        (100, 1950, 6300), (101, 1950, 6150), (102, 49155, 69845),
        (103, 9936, 104614), (104, 0, 92300), (105, 0, 94100), (106, 8921, 105629),
    ):
        report(tid, [("Federal tax deduction", -2, deduction),
                     ("36. Taxable Income", -2, taxable)])

    # law24 prints the $1 difference on primary-wage reports. Inspect
    # c(144) and c(72) separately to catch a wrong local rate (#247).
    for tid, rate in (
        (40, 26), (41, 26), (42, -7.65), (43, -7.65), (44, 31), (45, 31),
        (46, 26), (47, 26), (48, -7.65), (49, -7.65), (50, 31), (51, 31),
        (52, 20.80), (53, 1), (54, 26), (55, -7.65), (56, -7.65),
        (57, 26), (58, 15), (80, -1.90), (81, -1.90), (82, -1.90), (97, -7.65),
    ):
        dollar = 25.89 if tid == 58 else rate
        out = report(tid, [("7. Federal Marginal Rate:", -1, dollar),
                           ("Refundable Part of CTC:", -1, dollar),
                           ("Total Marginal Rate:", -1, dollar)], taxsimid=-1.5)
        base = out.split("comnew=", 1)[1].split()
        rates = number(base[143]), number(base[71]), num(results[str(tid)], "frate")
        if rates != (rate, rate, rate):
            raise ValueError(f"ID {tid} expected {rate}% ACTC, total and frate, got {rates}")

    # The historical table is flat inside the band, but AMT can
    # still reduce the EIC. IDs 90-92 have AGI of $56,499.60.
    # The 2023 cent probe stays in that band. Law24 displays
    # the $1 step, from $721 to $711 or $1,070 to $1,059.
    for tid, eic, actc, total in (
        (64, 0, -7.65, -7.65), (67, 21.06, -28.71, -7.65),
        (75, 11, -18.65, 3.35), (79, 11, -7, 15),
        (90, 0, -7.65, -7.65), (91, 1000, -15, 985), (92, 1100, -15, 1085),
        (93, 0, -15, -15), (94, 0, -15, -15), (95, 0, -15, -15),
        (96, 0, 0, 0), (97, 0, -7.65, -7.65),
    ):
        report(tid, [("Earned Income Credit:", -1, eic),
                     ("Refundable Part of CTC:", -1, actc),
                     ("Total Marginal Rate:", -1, total)])

    # The original count-only input omits dep17. All $750 is used.
    check_report(exe, "year,mstat,page,depx,dep6,dep18,pwages,idtl\n"
                 "1999,1,40,3,3,3,90000,5\n",
                 [("22. Child Tax Credit", -2, 750), ("Additional CTC", -2, 0)])

    # Pub. 596's two-or-more column starts at $1, includes both
    # partial plateau bands and ends with a short final band.
    for year, start, peak, end, next_credit, cutoff, last in (
        (1998, 9350, 3756, 12300, 3742, 30095, 5),
        (1999, 9500, 3816, 12500, 3802, 30580, 3),
        (2000, 9700, 3888, 12700, 3881, 31152, 1),
    ):
        checks = ((.99, 0), (1, 10), (start, peak), (end - .01, peak),
                  (end, next_credit), (cutoff - .01, last), (cutoff, 0))
        batch = "taxsimid,year,mstat,page,depx,dep18,pwages,opt1,opt1v,idtl\n"
        batch += "".join(f"{i},{year},1,40,3,3,{wages},88,1,2\n"
                         for i, (wages, _) in enumerate(checks, 1))
        for row, (wages, amount) in zip(run_csv(exe, batch).values(), checks):
            if num(row, "v25") != amount:
                raise ValueError(f"{year} EIC at {wages} expected {amount}, got {row['v25']}")

    for tid, fields in {
        1: dict(v32=103602.07), 2: dict(v32=103602.10, srate=1.65),
        3: dict(v32=103602.07), 5: dict(v32=103720.80), 6: dict(v32=103727.58),
        15: dict(srate=1.65), 16: dict(srate=-2.76),
        60: dict(v22=450, actc=0), 61: dict(v22=750, actc=0), 62: dict(v22=750, actc=0),
        63: dict(v25=1068, actc=921), 64: dict(v25=1170, actc=819),
        65: dict(v25=1290, actc=699), 67: dict(v25=1175.08, actc=813.92),
        76: dict(actc=125), 77: dict(actc=150),
        80: dict(actc=13632.18), 81: dict(actc=14152.98), 82: dict(actc=14617.98),
    }.items():
        for field, expected in fields.items():
            actual = num(results[str(tid)], field)
            if actual != expected:
                raise ValueError(f"ID {tid} expected {field} {expected}, got {actual}")


def check_actc_rates(exe):
    # idtl=5 prints both the local rates and the $1 wage difference.
    for columns, three, one in (
        ("age1,age2,age3", "5,8,12", "5,0,0"),
        ("dep13,dep17,dep18,dep6", "3,3,3,1", "1,1,1,1"),
    ):
        header = ("taxsimid,year,state,mstat,page,sage,pwages,pensions,"
                  f"otheritem,depx,{columns},intrec,psemp,idtl,opt1,opt1v,opt2,opt2v\n")

        def check(case, actc, total, *, eic=0, credit=0, interest=0, amt=0,
                  refund=None, difference=None, se=0, option="88,1"):
            batch = header + f"1,{case},{interest},{se},5,{option},{68 if amt else 0},{amt}\n"
            # Amounts have base and +$1 columns. Rates have just one.
            checks = [
                ("7. Federal Marginal Rate:", -1, total if difference is None else difference),
                ("Refundable Part of CTC:", -1, actc),
                ("Earned Income Credit:", -1, eic),
                ("Total Marginal Rate:", -1, total),
                ("25. Earned Income Credit", -2, credit),
            ]
            if refund is not None:
                checks.append(("Additional CTC", -2, refund))
            check_report(exe, batch, checks)

        check(f"2023,0,2,45,45,80000,320500,350500,3,{three}", 12, 12)
        check(f"2023,0,1,45,0,2500,198000,200500,3,{three}", -7.65, -7.65)
        check(f"2023,0,1,45,0,20000,180500,200500,1,{one}", 0, 0)
        check(f"2023,0,1,45,0,10000,190500,200500,1,{one}", -15, -15)
        check(f"2020,0,2,45,45,80000,320500,347500,3,{three}", 0, 12)

        # Continuous controls. taxsim.for adds .001 to dividends. At $46,560 AGI the EIC
        # phaseout is exactly $3,995. A cent below, +$1 crosses it.
        check(f"2023,0,1,45,0,1000,45559.999,50000,1,{one}", 0, 0, option="0,0")
        check(f"2023,0,1,45,0,1000,45559.989,50000,1,{one}", 0, 15.98,
              eic=15.98, difference=0.16, option="0,0")

        # Part II-B subtracts a positive EIC ($71.64) from $191.25
        # of payroll tax. Excess investment income instead bars the EIC.
        check(f"2023,0,1,45,0,2500,54000,60000,3,{three}", -28.71, -7.65,
              eic=21.06, credit=71.64, refund=119.61, option="0,0")
        # The EIC runs out within $1 but survives the first cent.
        # Schedule 8812 lines 23-26 cancel its local rate even under AMT.
        check(f"2023,0,1,45,0,2500,54337.85,0,3,{three}", -29.62, -7.65,
              eic=21.97, credit=0.03, refund=191.22, amt=43000, option="0,0")
        # #253. At $0.001 below the $56,838 cutoff, the first cent
        # moves the entire remaining EIC to the payroll alternative.
        check(f"2023,0,1,45,0,2500,54337.999,0,3,{three}", -9.85, -7.65,
              eic=2.20, refund=191.25, amt=43000, option="0,0")
        # Pub. 596 (2023) pp. 34-36. The $1 trial loses $1 in the
        # last one-child band. In Part II-B the payroll alternative
        # absorbs both the $66 credit and the $4 final-band credit.
        for pension in (45559.999, 45559.989):
            check(f"2023,0,1,45,0,1000,{pension},50000,1,{one}", 0, 0,
                  credit=1, difference=100)
        check(f"2023,0,1,45,0,2500,54000,60000,3,{three}", -7.65, -7.65,
              credit=66, refund=125.25)
        check(f"2023,0,1,45,0,2500,54337.85,0,3,{three}", -7.65, -7.65,
              credit=4, refund=187.25, amt=43000)
        # The cent probe crosses the cutoff. EIC and ACTC offset.
        check(f"2023,0,1,45,0,2500,54337.999,0,3,{three}", -40007.65, -7.65,
              eic=40000, credit=4, refund=187.25, amt=43000)
        for pension in (54338, 54340, 54340.15):
            check(f"2023,0,1,45,0,2500,{pension},0,3,{three}", -7.65, -7.65,
                  refund=191.25, amt=43000)

        # Option 49 removes combined wages after payroll. Neither the
        # phase-out nor the phase-in changes the EIC on the wage probe.
        high = f"2023,0,1,45,0,2500,54800,0,3,{three}"
        low = f"2023,0,1,45,0,2500,12000,0,3,{three}"
        for high_amt, low_amt in ((0, 0), (43000, 70000)):
            check(high, -7.65, -7.65, se=1000, option="49,11", amt=high_amt,
                  credit=233.93, refund=27.96)
            check(low, -7.65, -7.65, option="49,11", amt=low_amt, refund=191.25)
            # At the OASDI cap the SE deduction falls by 6.2 cents
            # per dollar. The EIC rises by 45% of that, even with 49=11.
            check(f"2023,0,1,45,0,160000,12000,0,3,{three}", 0, -2.79,
                  se=1000, option="49,11", amt=low_amt,
                  eic=-2.79, credit=438.39, refund=4800)

        # Restoring wages exhausts the first EIC. The second control
        # starts earning ACTC on the next cent, even under AMT.
        check(high, -7.65, -7.65, se=1000, option="0,0", amt=43000, refund=261.90)
        for amt in (0, 70000):
            check(low, -15, -60, eic=-45, credit=1125, option="0,0", amt=amt, refund=0)

        # Exercise both active slopes away from the boundaries. Removing
        # primary wages alone (49=85) still leaves combined wages in AGI.
        phaseout = f"2023,0,1,45,0,2500,53300,0,3,{three}"
        phasein = f"2023,0,1,45,0,2501,12000,0,3,{three}"
        # Here the EIC exceeds payroll tax, leaving no ACTC to probe.
        check(phaseout, 0, 0, se=1000, option="49,11", amt=43000,
              credit=418.21, refund=0)
        check(phasein, -7.65, -7.65, option="49,11", amt=70000, refund=191.33)
        for option in ("0,0", "49,85"):
            check(phaseout, -28.71, -7.65, se=1000, option=option, amt=43000,
                  eic=21.06, credit=23.33)
            check(phasein, -15, -60, option=option, amt=70000, eic=-45, credit=1125.45)

        for year in (2001, 2013, 2020, 2022, 2023):
            check(f"{year},0,1,45,0,2500,0,0,3,{three}", -7.65, -7.65,
                  interest=4000 if year < 2022 else 12000, refund=191.25)

        # Option 68 leaves $22,100 after each year's AMT exemption.
        # $5,950 less 26% of $22,100 leaves $204 refundable.
        for year, adjustment in ((2018, 81500), (2019, 83800), (2020, 85500),
                                 (2022, 90200), (2023, 98600)):
            check(f"{year},0,2,45,45,80000,320500,350500,3,{three}", 26, 26,
                  amt=adjustment, refund=204)


def check_actc_start(exe):
    # #253. Law24 prints the actual $1 wage difference. Inspect the
    # internal ACTC and total as well to check both federal routines.
    header = ("taxsimid,year,mstat,page,depx,age1,age2,age3,pwages,pensions,"
              "mtr,idtl,opt1,opt1v\n")
    for year in (2023, 2024, 2025):
        for wages, ages, mtr, option, actc in (
            (2499, "5,8,12", 85, 0, 0),
            (2500, "5,8,12", 85, 0, -15),
            (2500, "5,8,12", 11, 0, -15),
            (2500, "5,8,12", 14, 0, 0),   # Interest is unearned.
            (2500, "5,8,12", 85, 15, 0),  # ACTC disabled.
            (2500, "18,18,18", 85, 0, 0),  # EIC only.
        ):
            batch = header + (f"-1.5,{year},1,45,3,{ages},{wages},12000,"
                              f"{mtr},5,{option},{int(option != 0)}\n")
            report = check_report(exe, batch, [
                ("Additional CTC", -2, 0),
                ("Refundable Part of CTC:", -1, actc),
                ("Earned Income Credit:", -1, -45),
            ])
            base = report.split("comnew=", 1)[1].split()
            rates = tuple(number(base[i - 1]) for i in (144, 72))
            if rates != (actc, actc - 45):
                raise ValueError(f"Unexpected ACTC and total rates {rates} for:\n{batch}")


def check_actc_amt(exe):
    header = ("taxsimid,year,state,mstat,page,sage,pwages,swages,ltcg,scorp,otheritem,"
              "intrec,childcare,depx,age1,age2,age3,idtl,opt1,opt1v,opt2,opt2v\n")
    # #253. Form 2441 line 8 is 28% at both $27,001.99 and $27,002.
    # The one-cent ACTC probe must see the same $840 as the $1 trial.
    batch = header + "1,2023,0,2,45,45,7500,7501.99,0,0,0,12000,3000,3,5,8,12,5,88,1,68,121500\n"
    check_report(exe, batch, [
        ("24. Child Care Credit", -2, 840),
        ("24. Child Care Credit", -1, 840),
        ("Child Care Credit:", -1, 0),
        ("Refundable Part of CTC:", -1, 26),
        ("Total Marginal Rate:", -1, 26),
        ("7. Federal Marginal Rate:", -1, 26),
    ])
    # The 22% to 21% step costs $15 at $41,000. Midway through
    # the new band, the care credit stays fixed. The ACTC absorbs
    # the 12% bracket and any change in the allowed care credit.
    for year in (2023, 2024, 2025):
        for wages, care in ((41000, 1500), (42000, 0)):
            batch = ("taxsimid,year,mstat,page,depx,age1,pwages,childcare,opt1,opt1v,idtl\n"
                     f"-1.5,{year},1,40,1,4,{wages},1500,88,1,5\n")
            report = report_for(exe, batch)
            base = report.split("comnew=", 1)[1].split()
            rates = tuple(number(base[i - 1]) for i in (116, 144, 72))
            if rates != (care, 12 + care, 12 + care):
                raise ValueError(f"Unexpected care, ACTC and total rates {rates} for:\n{batch}")

    # Form 6251 Part III: only the first cent faces 15%. The next
    # 99 cents face 26%, so the verbose $1 difference is 25.89%.
    batch = header + "1,2023,0,2,45,45,26749.99,0,93000,0,0,0,0,1,5,0,0,5,88,1,68,99750\n"
    check_report(exe, batch, [
        ("Refundable Part of CTC:", -1, 15),
        ("Total Marginal Rate:", -1, 15),
        ("7. Federal Marginal Rate:", -1, 25.89),
    ])
    for wages, case, adjustment, refund, rate in (
        # Form 6251 Part III: $3,700 of gains taxed at 15%.
        (26700, "0,93000,0,0,0,0,1,5,0,0", 99750, 1445, 15),
        # Form 8995 line 14: $0.80 of the next dollar taxed at 26%.
        (20000, "0,0,75000,32500,0,0,3,5,8,12", 98600, 254, 20.80),
        # Form 2441 lines 4-8: $0.25 more care credit against $0.26 AMT.
        (2000, "20000,0,0,0,12000,3000,3,5,8,12", 115500, 520, 1),
    ):
        def request(pay):
            return header + f"-1.5,2023,0,2,45,45,{pay},{case},5,88,1,68,{adjustment}\n"

        out = check_report(exe, request(wages), [
            ("Refundable Part of CTC:", -1, rate),
            ("Total Marginal Rate:", -1, rate),
            ("7. Federal Marginal Rate:", -1, rate),
        ])
        # ID -1.5 dumps c(93) to three decimals. The normal +$1
        # column rounds the QBI example's $253.792 to $253.79.
        higher = report_for(exe, request(wages + 1))
        base, extra = (number(r.split("comnew=", 1)[1].split()[93 - 1]) for r in (out, higher))
        difference = round(100 * (base - extra), 2)
        if (base, difference) != (refund, rate):
            raise ValueError(f"Unexpected ACTC {base} or $1 change {difference}% for:\n{request(wages)}")


def check_actc_payroll(exe):
    def check(batch, payroll, applied, difference=None):
        out = check_report(exe, batch, [
            ("7. Federal Marginal Rate:", -1, applied if difference is None else difference),
        ])
        base = out.split("comnew=", 1)[1].split()
        # c(207), c(118), c(144) and c(72) are the payroll alternative,
        # EIC, applied ACTC and total marginal rates, respectively.
        rates = tuple(number(base[i - 1]) for i in (207, 118, 144, 72))
        expected = (payroll, 0, applied, applied)
        if rates != expected:
            raise ValueError(f"Expected payroll, EIC, ACTC and total rates {expected}, "
                     f"got {rates} for:\n{batch}")

    header = ("taxsimid,year,state,mstat,page,depx,age1,age2,age3,"
              "pwages,pensions,otheritem,idtl,opt1,opt1v\n")
    for year in (2011, 2012):
        batch = header + f"-1.5,{year},0,1,45,3,5,8,12,2500,51000,40000,5,88,1\n"
        check(batch, -5.65, -5.65)

    # 2023 Pub. 15 and Form 8959. The losses keep the earnings
    # alternative below payroll tax at both wage thresholds.
    header = ("taxsimid,year,state,mstat,page,sage,pwages,psemp,otheritem,"
              "depx,dep13,dep17,dep18,dep6,idtl,opt1,opt1v\n")
    for wages, loss, children, rate in (
        (160199, -81000, 8, -7.65),
        (160200, -81000, 8, -1.45),
        (161000, -81000, 8, -1.45),
        (249999, -170000, 9, -1.45),
        (250000, -170000, 9, -2.35),
        (250001, -170000, 9, -2.35),
    ):
        counts = ",".join([str(children)] * 4)
        check(header + f"-1.5,2023,0,2,45,45,{wages},{loss},50000,{counts},0,5,88,1\n",
              rate, rate)
    # Without a dep17 column law87 counts children with numlt(17).
    check(header.replace("dep17,", "") +
          "-1.5,2023,0,2,45,45,160199,-81000,50000,8,8,8,0,5,88,1\n",
          -7.65, -7.65)
    # One cent below the base, only the first cent of the $1
    # difference is subject to OASDI. The local rate is still 7.65%.
    for options in ("0,0", "68,110000"):
        check(header.rstrip() + ",opt2,opt2v\n"
              f"-1.5,2023,0,2,45,45,160199.99,-81000,50000,8,8,8,8,0,5,88,1,{options}\n",
              -7.65, -7.65, difference=-1.51)
    # With only three children the unused balance binds instead.
    check(header + "-1.5,2023,0,2,45,45,161000,-81000,50000,3,3,3,3,0,5,88,1\n",
          -1.45, 12)

    # Option 49 suppresses primary wages only after computing payroll.
    header = ("taxsimid,year,state,mstat,page,depx,age1,age2,age3,pwages,intrec,"
              "idtl,opt1,opt1v,opt2,opt2v\n")
    for options in ("0,0", "68,70000"):
        check(header + f"-1.5,2023,0,1,45,3,5,8,12,2500,12000,5,49,85,{options}\n",
              -7.65, -7.65)
        # With combined wages suppressed, the Part II-B alternative
        # must also exclude the analytical EIC phase-in.
        check(header.replace("intrec", "pensions") +
              f"-1.5,2023,0,1,45,3,5,8,12,2500,12000,5,49,11,{options}\n",
              -7.65, -7.65)

    # The AMT probe must then zero those wages for Form 2441 line 4.
    # Without eligible care expenses, all 26% of AMT reduces the ACTC.
    header = ("taxsimid,year,state,mstat,page,sage,pwages,swages,intrec,childcare,"
              "depx,age1,age2,age3,idtl,opt1,opt1v,opt2,opt2v\n")
    check(header + "-1.5,2023,0,2,45,45,2000,20000,12000,3000,3,5,8,12,5,49,85,68,115500\n",
          -7.65, 26)

    # Schedule 8812 worksheet line 7 counts half of Form 8959 line 13.
    # Below $250,000 the next dollar increases the spouse's SE tax.
    header = ("taxsimid,year,state,mstat,page,sage,pwages,psemp,ssemp,otheritem,"
              "depx,dep13,dep17,dep18,dep6,idtl,opt1,opt1v,opt2,opt2v\n")
    for options in ("0,0", "68,110000"):
        for wages, rate in ((249999, -1.90), (250000, -2.35)):
            check(header + f"-1.5,2023,0,2,45,45,{wages},-170000,1000,50000,"
                  f"9,9,9,9,0,5,88,1,{options}\n", rate, rate)

    # Below $125,000 each extra dollar moves $1 of SE into Part II.
    # At the threshold the full wage surtax applies instead.
    # Option 49 at 11 leaves wages out of the earnings alternative only.
    header = ("taxsimid,year,state,mstat,page,pwages,psemp,nonprop,depx,dep17,"
              "idtl,opt1,opt1v\n")
    for year in (2023, 2024, 2025):
        for wages, rate in ((124999, -8.10), (125000, -8.55)):
            check(header + f"-1.5,{year},0,6,40,{wages},20000,-20000,8,8,5,49,11\n",
                  rate, rate)


def check_additional_medicare(exe):
    # SSA contribution and benefit bases, https://www.ssa.gov/oact/cola/cbb.html
    caps = (113700, 117000, 118500, 118500, 127200, 128400, 132900,
            137700, 142800, 147000, 160200, 168600, 176100)
    lines = ["taxsimid,year,state,mstat,page,sage,pwages,swages,psemp,nonprop,"
             "depx,dep17,dep13,dep18,dep6,mortgage,idtl,opt1,opt1v,intrec"]
    expected = {}
    for year, cap in enumerate(caps, 2013):
        for status, threshold in ((6, 125000), (1, 200000), (2, 250000)):
            spouse = 40 if status == 2 else 0
            for wage, profit in ((0, threshold + 25000), (threshold - 20000, 20000),
                                 (threshold - 10000, 20000), (threshold, 20000),
                                 (threshold + 5000, 20000),
                                 (threshold + 25000, 0)):
                # Form 8959 lines 7 and 13. Wages use the threshold first.
                se = .9235 * profit
                wage_tax = .009 * max(0, wage - threshold)
                se_tax = .009 * max(0, se - max(0, threshold - wage))
                # Joint wages share the Medicare threshold but have two OASDI caps.
                swage = 10000 if status == 2 and wage else 0
                pay = f"{status},40,{spouse},{wage - swage},{swage},{profit}"
                oasdi = .062 * (min(cap, wage - swage + se) + swage)
                payroll = oasdi + .0145 * (wage + se) + wage_tax
                # Leave wages, or profit without wages, out of the earnings
                # alternative (option 49) and allow enough children for the
                # payroll alternative to bind. The interest rules out the EIC,
                # which would lower it. The 2021 credit was fully refundable.
                tid = len(lines)
                left, item = (-profit - 12000, 11) if wage else (-12000, 17)
                lines.append(f"{tid},{year},0,{pay},{left},15,15,15,15,0,0,2,49,{item},12000")
                refund = 45000 if year == 2021 else payroll + se_tax / 2
                expected[tid] = dict(addmed=wage_tax + se_tax, actc=refund)

                # MO-A Part 2 lines 6-7 include both surtaxes in full. Keep AGI
                # at or below the Pease threshold with federal feedback enabled.
                tid = len(lines)
                lines.append(f"{tid},{year},26,{pay},0,0,0,0,0,0,30000,2,0,0,0")
                expected[tid] = dict(addmed=wage_tax + se_tax, v35=30000 + payroll + se_tax)

    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        for field, amount in expected[pos].items():
            if abs(number(row[field]) - amount) > .00501:
                raise ValueError(f"Expected {field} {amount}, got {row[field]} for {lines[pos]}")


def check_federal_year(exe):
    # A positive age1 exercises the age tables before year validation.
    header = "taxsimid,year,state,mstat,page,depx,age1,pwages,idtl\n"
    for year, age in ((1959, 8), (2026, 6), (2026, 8), (2027, 8)):
        batch = header + f"1,{year},0,1,40,1,{age},24000,2\n"
        rejection(exe, batch, "Federal tax calculator available 1960 - 2025 only.", 14)


def check_options(exe):
    # Accept the last slot, then stop at the unsupported request.
    for field, option in (("opt1", 101), ("opt2", 112), ("opt1", 30.5),
                          ("opt2", 0.5), ("opt1", -0.5), ("opt2", 100.5)):
        batch = (f"taxsimid,year,state,mstat,page,pwages,{field},{field}v\n"
                 "1,1960,0,1,40,24000,100,1\n"
                 f"2,1960,0,1,40,24000,{option},1\n"
                 "3,1960,0,1,40,24000,0,0\n")
        control = "".join(batch.splitlines(keepends=True)[:2])
        rejection(exe, batch, f"Unsupported option {field} = {option}", 25, control)


def check_option89(exe):
    # #191. Option 89 reports QBI and its slope in siitax and srate.
    # All other fields, including the state calculation, must match
    # direct inputs even when the SOI and FIPS codes differ.
    header = ("taxsimid,year,state,statefip,mstat,page,pwages,pbusinc,"
              "pprofinc,rentpaid,otherprop,idtl,opt1,opt1v\n")
    for business, profession, prop in (
        (0, 0, 0), (0, 20000, 0), (20000, 0, 0), (8000, 12000, 750)
    ):
        fields = f"1,45,50000,{business}"
        option = f"{fields},0,{profession},{prop},2,89,1\n"
        direct = f"{fields},{profession},0,{prop},2,0,0\n"
        batch = (header + "1,2024,22,0," + option + "2,2024,0,25," + option
                 + "3,2024,22,0," + direct + "4,2024,0,0," + option
                 + "5,2024,50,0," + option)
        soi, fips, control, federal, wi = run_csv(exe, batch).values()
        for field in soi.keys() - {"taxsimid", "siitax", "srate"}:
            if soi[field] != control[field] or fips[field] != control[field]:
                raise ValueError(f"Option 89 changed {field} for:\n{batch}")
        # Half the SE tax is $1,412.95 on $20,000. Schedule E stays
        # separate from that profit and the 20% QBI deduction.
        agi, qbi = (68587.05, 3717.41) if business or profession else (50000, 0)
        for row in (soi, fips, federal, wi):
            if (number(row["v10"]) != agi + prop or number(row["qbid"]) != qbi
                    or row["siitax"] != row["qbid"] or number(row["srate"]) != 0):
                raise ValueError(f"Unexpected Option 89 result for:\n{batch}{row}")
        if number(soi["v32"]) != 50000 + business + profession + prop:
            raise ValueError(f"Unexpected Massachusetts AGI for:\n{batch}{soi}")


def check_spouse_income(exe):
    # #245. Separate filers report only their own income, even if the
    # spouse's wages cancel another amount. The control earns $1,000.
    header = ("taxsimid,year,state,mstat,pwages,swages,ssemp,sbusinc,sprofinc,"
              "sui,mtr,idtl,opt1,opt1v\n")
    control = header + "1,2024,0,6,1000,0,0,0,0,0,11,2,52,100\n"
    for wages, se, business, profession, ui in (
        (-1000, 1000, 0, 0, 0),
        (-1000, 0, 1000, 0, 0),
        (-1000, 0, 0, -1000, 0),
        (-1000, 0, 0, 0, 1000),
        (0, 0, 1000, -1000, 0),
        (-1000, 0, 0, 0, 0),
        (0, -1000, 0, 0, 0),
        (0, 0, -1000, 0, 0),
        (0, 0, 0, -1000, 0),
        (0, 0, 0, 0, 1000),
    ):
        batch = control + (f"2,2024,0,6,1000,{wages},{se},{business},{profession},"
                           f"{ui},11,2,52,100\n")
        message = (f"Secondary wage {wages}\n"
                   f"TAXSIM: Secondary SE {se}\n"
                   f"TAXSIM: Secondary QBI,SSBI {business} {profession}\n"
                   f"TAXSIM: Secondary UI {ui}\n"
                   "TAXSIM: Non-joint return with spousal income\n"
                   "TAXSIM: Separate filers report only own income")
        row = rejection(exe, batch, message, 22, control)
        if number(row["fica"]) != 153 or number(row["ficar"]) != 15.30:
            raise ValueError(f"Unexpected separate-filer payroll tax for {control}{row}")


def check_property_tax_options(exe):
    # 2008 Form 1040, line 40 worksheet. The preliminary calculation
    # stands for a skipped return, zero iterations or no matching trial.
    header = "taxsimid,year,state,mstat,page,pwages,proptax,mortgage,intrec,idtl,opt1,opt1v\n"
    owner = "1,2008,0,1,40,30000,2500,0,0,2,0,0\n"
    for second in (
        "2,2008,0,0,40,30000,0,0,0,2,0,0\n",
        "2,2008,0,1,40,30000,0,0,0,2,91,0.5\n",
        "2,2008,0,1,40,30000,0,0,0,2,51,4\n",
        "2,2008,0,1,40,30000,2500,0,0,2,49,51\n",
    ):
        for pair in (owner + second, second + owner):
            batch = header + pair
            result = by_taxsimid(run_csv(exe, batch))
            for key, expected in (("1", 5950), ("2", 5450)):
                actual = number(result[key]["v13"])
                if actual != expected:
                    raise ValueError(f"Expected row {key} v13={expected}, got {actual} for:\n{batch}")


def check_household_income_rates(exe):
    # With option 52 set to $100 the dollar difference equals the
    # percentage rate. Compare to a second, explicitly changed return.
    def check(year, state, slot, field, expected, *, wages=15000, age=8, start=0):
        amounts = dict(pwages=wages)
        amounts[field] = start
        lines = ["taxsimid,year,state,mstat,page,depx,age1,rentpaid,idtl,mtr,opt1,opt1v,"
                 + ",".join(amounts)]
        for tid, delta in ((1, 0), (2, 100)):
            amounts[field] = start + delta
            lines.append(f"{tid},{year},{state},1,40,{int(age > 0)},{age},6000,2,{slot},52,100,"
                         + ",".join(map(str, amounts.values())))
        batch = "\n".join(lines) + "\n"
        base, raised = run_csv(exe, batch).values()
        rate = number(base["srate"])
        change = round(number(raised["siitax"]) - number(base["siitax"]), 2)
        if rate != expected or rate != change:
            raise ValueError(f"Expected {expected}%, got {rate}% and ${change} for:\n{batch}")

    for year, state in ((1985, 50), (2021, 50), (2021, 23), (2005, 9)):
        check(year, state, 66, "otheritem", 0)
        # A 15-year-old keeps the care expense outside the care credit in all years.
        check(year, state, 64, "childcare", 0, age=15)
    # With an eight-year-old, qualifying care can still reduce state tax.
    check(1985, 50, 64, "childcare", -8.25)
    check(2021, 50, 64, "childcare", -7.03, start=100)
    check(2021, 23, 64, "childcare", 0)
    check(2005, 9, 64, "childcare", -11.20)
    # Wisconsin and D.C. count alimony in their own Schedule H totals.
    check(1985, 50, 21, "nonprop", 18.75)
    check(2021, 50, 21, "nonprop", 7.03)
    check(2005, 9, 21, "nonprop", 13.59)

    # MI-1040CR. The 4.25% tax and 60% of the 3.2% housing threshold
    # give 6.17% until a loss exceeds the $3,000 limit.
    for slot, field in ((68, "stcg"), (70, "ltcg")):
        for loss, rate in ((-3500, 0), (-500, 6.17), (-50, 6.17), (0, 6.17)):
            check(2021, 23, slot, field, rate, wages=30000, age=0, start=loss)
    check(2021, 23, 21, "nonprop", 6.17, wages=30000, age=0)
    check(2021, 23, 21, "nonprop", 4.25, wages=30000, age=0, start=-100)
    for slot in (11, 85):
        check(2021, 23, slot, "pwages", 6.17, age=0, start=30000)


def check_wv_homestead(exe):
    # WV Code 11-21-23(g), (h)(2). The Part I test starts in 2012.
    # Use the actual HHS table for seven people in 2016 (81 FR 4036).
    header = "taxsimid,year,state,mstat,page,sage,depx,pwages,proptax,mortgage,idtl\n"
    cases = []

    def add(year, wages, credit, *, joint=False, tax=7000, mortgage=12000):
        family = "2,72,40,5" if joint else "1,72,0,0"
        row = f"{len(cases)+1},{year},49,{family},{wages},{tax},{mortgage},2\n"
        cases.append((row, credit))

    add(2009, 30000, 1000, tax=3000, mortgage=8000)
    add(2011, 33511, 1000)
    add(2016, 110170, 1000, joint=True)
    add(2016, 110190, 1000, joint=True)
    add(2016, 110190.01, 0, joint=True)
    add(2024, 46000, 0)
    limits = (33510, 34470, 35010, 35310, 35640, 36180, 36420,
              37470, 38280, 38640, 40770, 43740, 45180, 46950)
    for year, limit in enumerate(limits, 2012):
        add(year, limit, 1000)
        add(year, limit + .01, 0)

    batch = header + "".join(row for row, _ in cases)
    for result, (row, credit) in zip(run_csv(exe, batch).values(), cases):
        if num(result, "v27") != 0 or num(result, "v37") != credit:
            raise ValueError(f"Expected no AMT and HEPTC {credit} for {row}{result}")


def check_ne_projected_child_credit(exe):
    # Option 79 projects $21,150 for two people to $21,784.63 and
    # the Nebraska parent credit to $2,060.01. No child care expenses.
    header = "taxsimid,year,state,mstat,page,depx,age1,pwages,opt1,opt1v,opt2,opt2v,idtl\n"
    for wages, credit in ((18000, 2060.01), (21784.63, 2060.01), (21784.64, 0)):
        batch = header + f"1,2025,28,1,40,1,4,{wages},30,1,79,1,2\n"
        row, = run_csv(exe, batch).values()
        if num(row, "v38") != credit:
            raise ValueError(f"Expected Nebraska child credit {credit} for {batch}{row}")


def check_ks_homestead(exe):
    # K-40H lines 10 and 13-15, annual sources in doc/ks-homestead.md.
    # Pensions avoid the federal EIC. Age 60 avoids the SAFESR election.
    limits = (29100, 29700, 31300, 30800, 31200, 32400, 32900, 33400,
              34000, 34100, 34450, 35000, 35700, 36300, 36600, 37750,
              40500, 42600, 43389)
    rates = (100, 96, 92, 88, 84, 80, 76, 72, 68, 64, 60, 55,
             50, 45, 40, 35, 30, 25, 20, 15, 10, 5)
    # Food sales tax refund for one filer, paid above the tax through 2012.
    # At $6,000 the tax is 3.5% of 6000 - 3000 - 2250, or $26.25.
    food = {2007: 78, 2008: 80, 2009: 84, 2010: 90, 2011: 91, 2012: 94}
    header = "taxsimid,year,state,mstat,page,pensions,proptax,rentpaid,opt1,opt1v,idtl\n"
    cases = []

    def add(year, income, option, refund, tax=900, rent=0):
        row = f"{len(cases)+1},{year},17,1,60,{income},{tax},{rent},88,{option},2\n"
        cases.append((row, refund))

    for year, limit in enumerate(limits, 2007):
        for option in (0, 1):
            add(year, 6000, option, 700)
            add(year, 6000, option, 450 if year <= 2012 else 0, tax=0, rent=3000)
            add(year, limit, option, 35)
            add(year, limit + 1, option, 0)
        add(year, limit - .01, 0, 35)
        add(year, limit + .01, 0, 0)
        # Option 88 rounds the entries on the form to whole dollars.
        add(year, limit + .49, 1, 35)
        add(year, limit + .50, 1, 0)
        for i, (left, right) in enumerate(zip(rates, rates[1:])):
            edge = 6000 + 1000 * i
            add(year, edge, 1, 7 * left)
            add(year, edge + 1, 1, 7 * right)
            add(year, edge + 500, 0, 7 * (left + right) / 2)

    batch = header + "".join(row for row, _ in cases)
    for result, (row, refund) in zip(run_csv(exe, batch).values(), cases):
        if num(result, "v37") != refund or num(result, "sptcr") != 0:
            raise ValueError(f"Expected K-40H {refund} in v37 only for {row}{result}")
        if refund and abs(num(result, "staxbc") - num(result, "v40")
                          - num(result, "siitax")) > .011:
            raise ValueError(f"Kansas credits do not reconcile for {row}{result}")
        year = int(row.split(",")[1])
        tax = 26.25 - food[year] if year in food else 0
        if num(result, "v30") == 6000 and num(result, "siitax") != tax - refund:
            raise ValueError(f"Expected Kansas tax of {tax - refund} for {row}{result}")


def check_dependent_additions(exe):
    # IRC 63(c)(5) limits the basic amount. Add age and any eligible
    # property tax afterwards (2008 Form 1040, line 40 worksheet).
    header = "taxsimid,year,state,mstat,page,pwages,proptax,intrec,idtl,mtr\n"
    for year, basic, age, prop in (
        (1987, 1000, 750, 0),
        (1998, 1250, 1050, 0),
        (2008, 1300, 1350, 500),
        (2013, 1350, 1500, 0),
        (2023, 1400, 1850, 0),
    ):
        batch = header + f"1,{year},0,8,66,1000,1000,2300,2,85\n"
        row = by_taxsimid(run_csv(exe, batch))["1"]
        deduction = basic + age + prop
        actual = number(row["v13"]), number(row["v18"])
        if actual != (deduction, 3300 - deduction):
            raise ValueError(f"Expected v13={deduction}, v18={3300-deduction}, got {actual} for:\n{batch}")


def check_vehicle_addition(exe):
    # The verbose marginal pass adds $1 to d(55). Schedule L adds
    # this after the dependent limit. Idaho uses the full amount,
    # Minnesota and Nebraska exclude both taxes, DC accepts property.
    header = "taxsimid,year,state,mstat,page,pwages,proptax,intrec,idtl,mtr,opt1,opt1v\n"
    for year, prop in ((2009, 100), (2010, 0)):
        federal = 1300 + 1400 + prop
        for state, standard in ((13, federal + 1), (24, 2700), (28, 2700), (9, 4000 + prop)):
            for option in (0, 1, 3):
                batch = header + f"1,{year},{state},8,66,1000,100,5000,5,55,51,{option}\n"
                check_report(exe, batch, [
                    ("13. Zero Bracket Amount", -2, federal),
                    ("13. Zero Bracket Amount", -1, federal + 1),
                    ("18. Federal Taxable Income", -1, 6000 - federal - 1),
                    ("34. Standard Deduction", -1, standard),
                ])


def check_get(exe):
    # Ten encoded equals signs let the decoder reach byte 1024. Keep
    # &idtl= literal for GET detection and put the wages at the very end.
    fields = ("taxsimid=1&year=2025&state=0&mstat=1&page=40&depx=0"
              "&swages=0&intrec=0&rentpaid=0&dividend=0")
    short = fields + "&idtl=5&pwages=24000"
    prefix = fields.replace("=", "%3D") + "&idtl=5&pwages="
    full = prefix.ljust(1024 - len("24000"), "+") + "24000"
    expected = run(exe, short + "\n")
    actual = run(exe, full + "\n")
    validate_report(expected, 1, 2025, 0)
    validate_report(actual, 1, 2025, 0)
    if actual != expected:
        raise ValueError("The 1024-character GET did not reproduce the short report")


def check_standard_sentence(exe):
    # Virginia follows the federal choice. The standard deduction costs this
    # filer 54.43 of federal tax and saves 126.50 of state tax.
    base = "taxsimid,year,state,mstat,page,pwages,mortgage,idtl\n1,2024,47,1,40,{},{},5\n"
    words = "takes the standard deduction"
    # The report's own amounts with each deduction forced decide it, also
    # where they end on half a cent: at 275000.30 the federal tax is
    # 61514.855 or 61514.8515, and both print as 61514.85.
    def taxes(wages, loan, choice):
        out = run(exe, base.replace("idtl\n", "idtl,opt1,opt1v\n").replace(
            "5\n", f"5,51,{choice}\n").format(wages, loan))
        return [round(100 * float(line.split()[-1])) for line in out.split("\n")
                if "IIT Liability:" in line][:2]
    for wages, loan, expected in (
        (160000, 6300, True), (160000.03, 6059.40, True), (160000, 6059.35, False),
        (160000, 0, False), (160000.01, 6059.42, False), (160000, 6554.02, False),
        (275000.30, 4600.01, False), (275000.31, 4600.01, True),
        (275000.60, 5150.30, False), (275000.30, 5150.29, True),
    ):
        (fed, state), (fed2, state2) = (taxes(wages, loan, choice) for choice in (1, 2))
        if (fed > fed2 and state2 - state > fed - fed2) != expected:
            raise ValueError(f"The taxes for {wages}, {loan} aren't as worked out")
        if (words in run(exe, base.format(wages, loan))) != expected:
            raise ValueError(f"The report is wrong on the standard deduction for {wages}, {loan}")


def check_get_children(exe):
    # A web request gives the report of a CSV with the same values: ages,
    # counts of dependents and child care costs.
    base = "taxsimid=1&year=2024&state={}&mstat=1&page=35&sage=0"
    cases = (
        (0, "&depx=1&age1=20&pwages=30000"),
        (0, "&depx=1&age1=17&pwages=60000"),
        (0, "&depx=1&dep13=0&dep17=0&dep18=1&pwages=60000"),
        (0, "&depx=1&age1=10&pwages=60000&childcare=3000"),
        (33, "&depx=2&age1=2&age2=16&pwages=60000"),
        (33, "&depx=2&pwages=60000"),
    )
    for state, extra in cases:
        fields = base.format(state) + extra
        names, values = zip(*(field.split("=") for field in fields.split("&")))
        csv = f"{','.join(names)},idtl\n{','.join(values)},5\n"
        expected = run(exe, csv)
        actual = run(exe, fields + "&idtl=5\n")
        validate_report(expected, 1, 2024, state)
        validate_report(actual, 1, 2024, state)
        if actual.split("Basic Output:")[1] != expected.split("Basic Output:")[1]:
            raise ValueError(f"The web request {extra} and the CSV give different reports")
    # Ages win over counts, which are then as good as absent.
    young = base.format(0).replace("2024", "2021") + "&depx=2&pwages=60000&age1=2&age2=18"
    if run(exe, young + "&dep6=1&dep13=1&dep17=1&dep18=2&idtl=5\n") != run(exe, young + "&idtl=5\n"):
        raise ValueError("Counts change a web request that gives ages")
    # Ages of only some dependents beside counts don't change the tax.
    for state, extra in ((33, "&dep6=1&dep13=2&age1=5"), (0, "&dep18=1&age1=17"),
                         (0, "&dep13=1&age1=16&childcare=3000")):
        pair = base.format(state) + "&depx=2&pwages=60000"
        mixed, plain = (run(exe, f"{pair}{field}&idtl=5\n").split("Basic Output:")[1]
                        for field in (extra, ""))
        if mixed != plain:
            raise ValueError(f"A web request with {extra} isn't read as one without")
    # A child of 10 beside dep13=1 and dep17=2, and one of 17 beside dep18=1.
    for year, extra, tax in ((2021, "&age1=10&dep13=1&dep17=2&dep18=2", "-5540.00"),
                             (2024, "&age1=17&dep18=1", "241.00")):
        pair = base.format(0).replace("2024", str(year)) + "&depx=2&pwages=60000"
        report = run(exe, pair + extra + "&idtl=5\n")
        if not re.search(rf"Federal IIT Liability:?\s+{tax}\s", report):
            raise ValueError(f"A web request with {extra} must owe {tax}")
        # The report lists as many ages as dep13 says.
        if "dep13" in extra and not re.search(r"Birth years\s+2011\s", report):
            raise ValueError(f"The report of {extra} must show the age sent")
    # A dependent without an age is a child of 10 when no count is given.
    pair = base.format(0) + "&depx=2&pwages=60000&age1=16"
    mixed, ages = (run(exe, f"{pair}{field}&idtl=5\n").split("Basic Output:")[1]
                   for field in ("", "&age2=10"))
    if mixed != ages:
        raise ValueError("A request with one age for two dependents loses a child")
    # A child under 17 is under 18: Pennsylvania's tax is forgiven.
    child = base.format(39) + "&depx=1&pwages=14000&dep17=1"
    if run(exe, child + "&idtl=5\n") != run(exe, child + "&dep18=1&idtl=5\n"):
        raise ValueError("dep17 without dep18 loses a child in a web request")
    # A blank count is absent, and text in quotes isn't a field.
    count = base.format(6) + "&depx=1&pwages=60000&dep18=1"
    for extra in ("&dep17=", "&PARAMS=%22dep6%3D0,dep17%3D0%22"):
        if run(exe, count + extra + "&idtl=5\n") != run(exe, count + "&idtl=5\n"):
            raise ValueError(f"{extra} changes a web request")
    # Zeros in every field leave the children as they are without them.
    zeros = base.format(0) + "&depx=1&pwages=60000&idtl=5"
    if run(exe, zeros + "&age1=0&dep13=0&dep17=0&dep18=0\n") != run(exe, zeros + "\n"):
        raise ValueError("Zero ages and counts change a web request")
    # Without idtl 5 the program prints one return and ends.
    short = run(exe, base.format(0) + "&depx=0&pwages=60000&idtl=2\n")
    if len([line for line in short.splitlines() if line.strip().startswith("1.")]) != 1:
        raise ValueError("A web request with idtl 2 must print one return")


def check_state_year(exe):
    # Rejections have no CSV row to snapshot. Check them both as the first
    # request and after a successful Michigan calculation.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,statefip,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,0,0,0\n"
    for request in (
        # Option 79 must still leave a supported state year.
        "2,1976,20,1,66,13000,2,0,79,-1",
        "2,1977,20,1,66,13000,2,0,79,-1",
        "2,1976,5,0,40,90000,2,0,0,0",
        "2,1976,-1,0,40,90000,2,0,0,0",
        "2,1976,0,0,40,90000,2,6,0,0",
        "2,1976,0,1,40,90000,2,56,0,0",
        "2,1976,5,1,40,90000,2,0,51,4",
        "2,1976,5,1,40,90000,2,0,91,0.5",
        "2,1976,5,1,40,90000,2,0,0,0",
    ):
        for previous in ("", michigan):
            batch = header + previous + request + "\n"
            rejection(exe, batch, "State tax calculator available 1977+ only", 16,
                      header + previous if previous else None)


def check_dependent_counts(exe):
    # Each run should emit the control at depx, then stop at depx + 1.
    # The 2021 exception for dep13 vs dep17 does not apply to depx.
    for columns, row in (
        ("dep6,dep13,dep17,dep18", "2024,22,1,40,20000,1,{},1,1,1,2"),
        ("dep13", "2021,0,1,40,20000,1,{},2"),
        ("dep17", "2024,0,1,40,20000,1,{},2"),
        ("dep18", "2024,0,1,40,20000,1,{},2"),
    ):
        column = columns.split(",")[0]
        batch = (f"taxsimid,year,state,mstat,page,pwages,depx,{columns},idtl\n"
                 f"1,{row.format(1)}\n2,{row.format(2)}\n")
        first = "".join(batch.splitlines(keepends=True)[:2])
        control = rejection(exe, batch, f"{column} exceeds depx: 2 1", 7, first)
        if column == "dep6" and (number(control["sctc"]), number(control["v25"])) != (440, 4213):
            raise ValueError(f"Wrong one-child Massachusetts credit or EITC:\n{control}")


def check_credit_counts(exe):
    # Check the legal amount with individual ages, then give the same
    # family as complete counts. Only override a count result where the
    # relevant birthday falls inside a band. A missing count requires a
    # different header, since a named zero is an explicit answer.
    def check(year, state, wages, ages, field, expected, *, keep="",
              count_expected=None, mstat=1, **extras):
        individual = {f"age{i}": age for i, age in enumerate(ages, 1)}
        counts = dict(dep6=sum(age < 6 for age in ages),
                      dep13=sum(age < 13 for age in ages),
                      dep17=sum(age < (18 if year == 2021 else 17) for age in ages),
                      dep18=sum(age <= 18 for age in ages))
        if count_expected is None:
            count_expected = expected
        examples = [(individual, expected), (counts, count_expected)]
        if keep:
            examples.append(({k: counts[k] for k in keep.split()}, count_expected))
        for columns, target in examples:
            detail = 5 if field in ("2008 Recovery Rebate", "Federal tax deduction") else 2
            row = dict(taxsimid=1, year=year, state=state, mstat=mstat, page=40,
                       pwages=wages, depx=len(ages), idtl=detail, **extras, **columns)
            batch = ",".join(row) + "\n" + ",".join(map(str, row.values())) + "\n"
            if detail == 5:
                out = report_for(exe, batch)
                # The verbose report shows the base and the +$1 trial.
                actual = next((number(line.split()[-2]) for line in out.splitlines()
                               if line.strip().startswith(field)), None)
            else:
                out = next(iter(run_csv(exe, batch).values()))
                actual = number(out[field])
            if actual != target:
                raise ValueError(f"Expected {field} {target} for:\n{batch}{out}")

    # Maine and Vermont apply 25% and 38% of the one-child federal EITC.
    # An 18-year-old still qualifies even with an explicit dep17 of zero.
    for ages, keep in (((5,), "dep6"), ((18,), "dep17")):
        check(2024, 20, 20000, ages, "v39", 1053.25, keep=keep)
        check(2025, 46, 20000, ages, "v39", 1644.64, keep=keep)
    check(2021, 33, 50000, (12,), "sctc", 330, keep="dep13 dep18")

    # WI 908 has two CTC children and one other dependent. Only the
    # 2021 rebate includes the third dependent. Assume no prior payments.
    mixed = (14, 16, 19)
    check(2020, 50, 18000, mixed, "cares", 4000, keep="dep18", pui=10000)
    check(2021, 50, 18000, mixed, "cares", 5600, keep="dep18", pui=10000)
    check(2020, 0, 18000, (18,), "cares", 1800, keep="dep17 dep18")

    # #203. Montana deducts federal tax after Form 2441 and before EIC.
    # At $23,500 the care credit reduces $1,860 of tax by 23% of expenses.
    for care, deduction in ((0, 7860), (2400, 7308)):
        check(1996, 27, 23500, (10,), "v35", deduction, mortgage=6000,
              childcare=care, opt1=30, opt1v=1)

    # 2008 Form 1040 instructions, pp. 62-63. Assume no advance payment.
    partial = "dep6 dep18"

    def check_rebate(amount, wages=0, ages=(5,), **extras):
        check(2008, 0, wages, ages, "2008 Recovery Rebate", amount,
              keep=partial, **extras)

    # #203. The $300 minimum starts at $3,000 even with no tax.
    # Lines 5-9 add back the CTC alone. The $1,377.50 tax reaches the
    # $600 cap. With care, $1,100 less $750 leaves $350 before the CTC.
    for wages, rebate in ((2999, 0), (3000, 300)):
        check(2008, 44, wages, (), "2008 Recovery Rebate", rebate)
    for mortgage, care, rebate in ((14000, 0, 900), (16000, 3000, 650)):
        check(2008, 44, 34000, (10,), "2008 Recovery Rebate", rebate,
              mortgage=mortgage, childcare=care, opt1=30, opt1v=1)

    # The $8,000 standard deduction and two exemptions shelter $15,000.
    # Schedule A line 30 permits itemizing zero. The CTC absorbs the
    # added tax, so the automatic election also takes the larger rebate.
    # At $10,000, continuous tax gives $300 versus $303 in the tax table.
    for interest, standard, itemized in (
        (10000, 0, 300), (15000, 0, 900), (16000, 600, 900)
    ):
        check_rebate(standard, intrec=interest, opt1=51, opt1v=1)
        check_rebate(itemized, intrec=interest, opt1=51, opt1v=2)
        check_rebate(itemized, intrec=interest)

    # Line 11 requires gross income strictly above $11,500. Hold taxable
    # income at $3,030. Taxable alimony counts here but not on Worksheet B.
    check_rebate(303, intrec=11500, mortgage=1470, opt1=51, opt1v=2)
    check_rebate(603, intrec=11501, mortgage=1471, opt1=51, opt1v=2)
    check_rebate(603, intrec=9501, nonprop=2000, mortgage=1471, opt1=51, opt1v=2)
    check_rebate(0, ages=(), nonprop=3000)
    check_rebate(300, wages=3000, ages=())
    check_rebate(0, wages=3000, ages=(), mstat=8)

    # Line 11 counts each business, rental and S corporation separately.
    # $300 of receipts and a different activity's $300 loss leave $104
    # tax but raise gross income from $11,500 to $11,800.
    boundary = dict(intrec=8500, nonprop=3000, mortgage=3460, opt1=51, opt1v=2)
    for income in (
        dict(pbusinc=300, pprofinc=-300),
        dict(pprofinc=300, psemp=-300),
        dict(psemp=300, pbusinc=-300),
        dict(otherprop=300, scorp=-300),
        dict(otherprop=-300, scorp=300),
    ):
        check_rebate(600, **boundary, **income)

    # Even a negative remainder outside Schedule E cannot reduce gross
    # income below the $11,501 of S corporation income.
    check_rebate(600, intrec=-1, otherprop=-1, scorp=11501, mortgage=3459,
                 opt1=51, opt1v=2)

    # Option 86 replaces all Schedule E components with a single zero.
    # Option 89 keeps the separate rental and S corporation amounts.
    for option, amount in ((86, 104), (89, 600)):
        check_rebate(amount, **boundary, otherprop=300, scorp=-300,
                     opt2=option, opt2v=1)

    # Option 89's $1 of professional income puts gross income exactly
    # at the limit. A property loss cannot erase that dollar when
    # interest is $1 higher. Use the same mortgage as the controls.
    for interest, otherprop, amount in ((8499, 0, 104), (8500, -1, 600)):
        check_rebate(amount, intrec=interest, nonprop=3000, mortgage=3460,
                     rentpaid=1, otherprop=otherprop, opt1=51, opt1v=2, opt2=89, opt2v=1)

    # CSV has no rental income field. Probe d(73) with a signed step
    # against the opposite S corporation amount. The CTC absorbs tax,
    # so frate measures the rebate change ($44 to $600 or $600 to $600).
    for rent, rate in ((600, -92.67), (-600, 0)):
        check(2008, 0, 0, (5,), "frate", rate, **boundary,
              scorp=-rent, mtr=73, opt2=52, opt2v=rent)

    # Split $300 of receipts and $300 of expenses across or within spouses.
    # Gross income exceeds $17,900, though net business income is zero.
    for business, amount in (
        (dict(psemp=300, ssemp=-300), 903),
        (dict(psemp=-300, ssemp=300), 903),
        (dict(pbusinc=300, sbusinc=-300), 903),
        (dict(pprofinc=300, sprofinc=-300), 903),
        (dict(sbusinc=300, sprofinc=-300), 903),
        (dict(sprofinc=300, ssemp=-300), 903),
        (dict(ssemp=300, sbusinc=-300), 903),
        (dict(psemp=0, ssemp=0), 603),
    ):
        check_rebate(amount, mstat=2, sage=40, intrec=17700, mortgage=1170,
                     opt1=51, opt1v=2, **business)

    # Same-sign controls keep taxable income at $6,030. Eight profits
    # bring gross income to exactly $17,900. Eight losses leave $17,901.
    fields = "psemp pbusinc pprofinc ssemp sbusinc sprofinc otherprop scorp".split()
    for value, interest, mortgage, amount in (
        (50, 17500, 1370, 603), (-50, 17901, 971, 903)
    ):
        check_rebate(amount, mstat=2, sage=40, intrec=interest, mortgage=mortgage,
                     opt1=51, opt1v=2, **dict.fromkeys(fields, value))

    # Test the qualifying-income route independently of the election.
    for election in ({}, dict(opt1=51, opt1v=1)):
        for wages, amount in ((2999, 0), (3000, 600), (10000, 600), (23000, 900)):
            check_rebate(amount, wages=wages, **election)
        check_rebate(900, wages=3000, mstat=2, sage=40, swages=0, **election)
        check_rebate(600, psemp=4000, **election)
        check_rebate(0, gssi=3500, psemp=-1000, **election)

    # Alabama recomputes 2020 credits on $16,857 of tax. A 17-year-old
    # is in 2021 dep17, so only explicit ages can identify the $500 ODC.
    deduction = "Federal tax deduction"
    check(2021, 1, 120000, (16,), deduction, 14857)
    check(2021, 1, 120000, (17,), deduction, 16357, count_expected=14857)
    check(2021, 1, 120000, (18,), deduction, 16357)

    # NM PIT-RC covers ages 13 and 14, but dep17 also includes older
    # children. In the mixed family all expenses are for the 5-year-old.
    check(2025, 32, 20000, (5, 16), "v38", 480, childcare=2400)
    check(2025, 32, 20000, (14,), "v38", 480, count_expected=0,
          keep="dep17", childcare=1200)
    check(2025, 32, 20000, (5,), "v38", 480, keep=partial, childcare=1200)
    for age in (5, 14):
        check(2021, 32, 20000, (age,), "v38", 0, mstat=2, sage=40,
              swages=0, childcare=1200)
    check(2021, 32, 19000, (14,), "v38", 480, count_expected=0,
          mstat=2, sage=40, swages=1000, childcare=1200)

    # MN follows federal TAXSIM's under-13 rule. The input provides no
    # dates to identify care before a child's 13th birthday.
    check(2024, 24, 33000, (12,), "v38", 780, childcare=3000)
    for age in (13, 14):
        for field in ("v24", "v38"):
            check(2024, 24, 33000, (age,), field, 0, childcare=3000)
    check(2022, 7, 50000, (18,), "srebate", 250)

    # IRC 44A(e) (1976), later 21(d), limits joint expenses to the
    # lower earner's $500. On a single return SE losses reduce wages.
    for year in (1976, 1979):
        for primary, spouse in ((30000, 500), (500, 30000)):
            check(year, 0, primary, (5,), "v24", 100, keep=partial,
                  mstat=2, sage=40, swages=spouse, childcare=2000)
        check(year, 0, 30000, (5,), "v24", 100, keep=partial, mstat=2, sage=40,
              ssemp=500, childcare=2000)
        for business, amount in (
            (dict(pbusinc=-2000), 0), (dict(pprofinc=-1500), 100), (dict(pbusinc=0), 400)
        ):
            check(year, 0, 2000, (5,), "v24", amount, keep=partial,
                  intrec=30000, childcare=2000, **business)

    # NC D-401 (2012), p. 17. At $50,000, ages 7-12 get 7% of expenses.
    check(2012, 34, 50000, (12,), "v38", 210, keep=partial, childcare=3000)
    check(2012, 34, 50000, (14,), "v38", 0, keep="dep13 dep18", childcare=3000)

    # NY age 3 isolates family relief in total credits (no Empire State
    # child credit). Exercise both IT-216 expense tables as well.
    check(2016, 33, 45000, (3,), "v40", 350, keep=partial)
    for year in (2016, 2021):
        check(year, 33, 45000, (3,), "v38", 600, keep=partial, childcare=3000)
    check(2020, 31, 45000, (5,), "v38", 120, keep=partial, childcare=3000)

    # Exercise both federal routines and independent state expense caps.
    check(2023, 0, 33000, (5,), "v24", 780, keep=partial, childcare=3000)
    check(2024, 0, 29900, (5,), "actc", 1700, keep=partial, childcare=3000)
    check(2024, 0, 29900, (14,), "v24", 0, keep="dep13 dep18", childcare=3000)
    check(2024, 6, 20000, (5,), "v38", 500, keep=partial, childcare=3000)
    check(2024, 41, 50000, (5,), "v38", 210, keep=partial, childcare=3000)
    check(2022, 7, 50000, (5,), "srebate", 250, keep=partial)
    check(2017, 34, 30000, (5,), "v40", 125, keep=partial)

    # IRC section 21 covered children under 15 through 1988.
    check(1988, 0, 30000, (14,), "v24", 400, count_expected=0, childcare=2000)
    check(1989, 0, 30000, (14,), "v24", 0, childcare=2000)


def check_statefip(exe):
    # A conflict stops the run even when both codes name valid states.
    header = "taxsimid,year,state,statefip,mstat,pwages,idtl\n"
    invalid = ("{} is not a valid FIPS state code\n"
               "TAXSIM:https://usa.ipums.org/usa-action/variables/STATEFIP")
    for state, fips, message, code in (
        (5, 26, "State and statefip disagree. 5 26", 21),
        (5, 56, "State and statefip disagree. 5 56", 21),
        (5, 3, "State and statefip disagree. 5 3", 21),
        (0, 1.5, "State code must be integer. 0 1.5", 13),
        (0, -1, invalid.format(-1), 20),
        (0, 87, invalid.format(87), 20),
    ):
        batch = header + f"1,2024,{state},{fips},1,50000,2\n"
        rejection(exe, batch, message, code)
    # A nonzero state must match FIPS 1-56 and wins outside that range.
    for state, fips, expected in (
        (0, 3, 0), (0, 57, 0), (0, 72, 0), (0, 86, 0), (51, 86, 51),
        (0, 56, 51), (51, 56, 51), (5, 6, 5), (23, 26, 23),
        (5, -1, 5), (5, 87, 5),
    ):
        batch = header + f"1,2024,{state},{fips},1,50000,2\n"
        got = next(iter(run_csv(exe, batch).values()))
        if integer(got["state"]) != expected:
            raise ValueError(f"Expected state {expected} for:\n{batch}{got}")


def check_all_state_ficar(exe):
    # All states share one taxsimid.
    request = ("year,state,mstat,pwages,swages,mtr,idtl\n"
               "2024,-1,2,180000,60000,11,2\n")
    rates = [(integer(r["state"]), r["ficar"]) for r in run_csv(exe, request).values()]
    # The taxpayer's 75% share faces 2.90% and the spouse's 25% faces 15.30%.
    if rates != [(state, "6.00") for state in range(1, 52)]:
        raise ValueError(f"Expected 6.00% FICA in all 51 states, got {rates}")


def verbose_rates(report):
    labels = ("7. Federal Marginal Rate", "8. State Marginal Rate",
              "9. FICA Marginal Rate", "FICA (selected mtr)")
    return [line.split()[-1] for line in report.splitlines()
            if line.strip().startswith(labels)]


def check_dividend_marker(exe):
    # #456. The first two returns differ only in whether option 49
    # suppresses the dividend offset. The third has AGI 87500.099934745
    # and a rebate of 574.995003263 before rounding.
    header = ("taxsimid,year,state,mstat,page,pwages,psemp,otheritem,dividends,"
              "mtr,opt1,opt1v,opt2,opt2v,idtl\n")
    batch = (header
             + "1,2020,0,1,40,100000,0,60000,0,56,52,.001,0,0,2\n"
             + "2,2020,0,1,40,100000,0,60000,0,56,52,.001,49,12,2\n"
             + "3,2020,0,1,40,87034.29,501.22,0,0,0,49,12,0,0,2\n")
    base, omitted, rebate = run_csv(exe, batch).values()
    if (number(base["frate"]), number(omitted["frate"]), number(rebate["cares"])) != (
            -12, -12, 575):
        raise ValueError(f"Unexpected dividend rates or rebate for:\n{batch}")

    # At the zero-rate ceiling a real mill of dividends doubles the
    # benefit of a mortgage step. Immediately below it the first mill
    # of dividends is tax-free. At $50,000 ordinary income it pays 15%.
    for year, ceiling in ((2020, 40000), (2024, 47025)):
        wages = ceiling + 60000
        batch = (header
                 + f"1,{year},0,1,40,{wages},0,60000,0,56,52,.01,0,0,2\n"
                 + f"2,{year},0,1,40,{wages},0,60000,.001,56,52,.001,0,0,2\n"
                 + f"3,{year},0,1,40,{wages-1}.999,0,60000,0,12,52,.001,0,0,2\n"
                 + f"4,{year},0,1,40,110000,0,60000,3000,12,52,.001,0,0,2\n"
                 + f"5,{year},0,1,40,110000,0,60000,3000,12,52,.001,49,12,2\n")
        rates = [number(row["frate"]) for row in run_csv(exe, batch).values()]
        if rates != [-12, -24, 0, 15, 0]:
            raise ValueError(f"Unexpected dividend rates {rates} for:\n{batch}")


def check_dividend_rates(exe):
    # Alaska follows Alabama. Neither the dividend nor the federal
    # exclusion from Alabama's increase may survive into Alaska's base.
    header = "taxsimid,year,state,mstat,page,pwages,intrec,dividends,idtl,mtr,opt1,opt1v"
    # Option 49 removes dividends from the federal return, including
    # the dividend credit in early years and preferential rates later.
    batch = [header]
    for year in range(1960, 2026):
        filer = f"{year},{year},0,1,40,30000,0"
        batch.extend([f"{filer},500,2,85,49,12", f"{filer},0,2,85,0,0",
                      f"{filer},500,2,12,49,12", f"{filer},500,2,85,0,0"])
    results = list(run_csv(exe, "\n".join(batch) + "\n").values())
    for start in range(0, len(results), 4):
        excluded, control, probe, included = results[start:start + 4]
        if (any(excluded[k] != control[k] for k in ("fiitax", "v10", "v25", "frate"))
                or num(probe, "frate") != 0 or num(included, "v10") <= 30000):
            raise ValueError(f"Option 49 dividend exclusion failed in {excluded['year']}")

    batch = header + ",mortgage\n2,1986,-1,1,40,60000,500,1000,2,12,52,100,6000\n"
    states = run_csv(exe, batch)
    alaska = states[1, 2]
    # Schedule X includes the $2,480 zero bracket in $56,800.
    if (number(alaska["fiitax"]), number(alaska["frate"])) != (16182.60, 42):
        raise ValueError(f"Expected Alaska federal tax $16182.60 and rate 42%, got {alaska}")
    # Deducting $6 of Tennessee tax leaves $94 in the 42% federal bracket.
    tn = states[1, 43]
    if (number(tn["frate"]), number(tn["srate"])) != (39.48, 6):
        raise ValueError(f"Expected Tennessee rates (39.48, 6), got {tn}")

    # Kansas's increase must not affect Kentucky. Compare the same
    # filer alone so this isolation test also works after #319.
    batch = header + "\n1,1986,-1,1,40,30000,0,0,2,12,52,90\n"
    ky = run_csv(exe, batch)[1, 18]
    alone = run_csv(exe, batch.replace(",-1,", ",18,"))[1, 18]
    if any(ky[k] != alone[k] for k in ("fiitax", "siitax", "frate", "srate")):
        raise ValueError(f"Kentucky differs after Kansas: {ky} vs {alone}")

    # Printed taxes can hide fractions of a cent. Check the last excluded
    # cent and the first taxable cent directly, net of the credit through 1964.
    for year, interest, limit, rate in (
        (1963, 0, 50, 58), (1964, 0, 100, 54),
        (1976, 0, 100, 45), (1978, 0, 100, 45),
        (1981, 0, 200, 43.45), (1981, 100, 100, 43.45), (1986, 0, 100, 30),
    ):
        filer = f"{year},0,1,40,30000,{interest}"
        batch = (header + f"\n1,{filer},{limit - 0.01:.2f},2,12,0,0\n"
                 f"2,{filer},{limit},2,12,0,0\n")
        actual = [number(r["frate"]) for r in run_csv(exe, batch).values()]
        if actual != [0, rate]:
            raise ValueError(f"Expected dividend rates [0, {rate}], got {actual} for:\n{batch}")

    # Illinois adds the federal exclusion back. Tennessee's small-income
    # cutoff is strict, including when cents sum to just under $25 in binary.
    for row, rates in (
        ("1986,14,1,40,30000,0,500,2,12,0,0", (30, 2.5)),
        ("1980,43,1,40,30000,3.90,21.08,2,12,52,0.02", (0, 999)),
        ("1980,43,1,40,30000,0,25,2,12,52,1", (0, 6)),
    ):
        result = next(iter(run_csv(exe, header + f"\n1,{row}\n").values()))
        actual = number(result["frate"]), number(result["srate"])
        if actual != rates:
            raise ValueError(f"Expected dividend rates {rates}, got {actual} for {row}")

    # Verbose uses $1. At $99.50 only half of that dollar is taxable.
    for dividends, rate in ((99, 0), (99.50, 15)):
        batch = header + f"\n1,1986,0,1,40,30000,0,{dividends},5,12,0,0\n"
        check_report(exe, batch, [("7. Federal Marginal Rate:", -1, rate)])

    # Option 30 repeats the base calculation in both verbose columns.
    for row, label, tax in (
        ("1986,0,1,40,30000,0,100.05", "19. Federal Regular Tax", 5509.02),
        ("1986,7,1,40,53099,0,1000", "Tax before credits", 0),
    ):
        batch = header + f"\n1,{row},5,12,30,1\n"
        check_report(exe, batch, [(label, -2, tax), (label, -1, tax)])

    # For a $100 increase, the tax change in dollars is the rate in percent.
    # Test both explicitly calculated returns, including the ordinary dividend
    # treatment under AMT and suppression of qualified dividends by option 49.
    cases = [(year, 0, 30000, 500, 1000)
             for year in (1960, 1964, 1970, 1978, 1981, 1986, 2003, 2021)]
    cases += [(1981, 0, 30000, 0, 50), (2003, 0, 90000, 500, 1000),
              (1978, 22, 30000, 500, 1000), (1986, 19, 30000, 500, 1000),
              (2021, 35, 90000, 500, 1000)]
    pairs = [(f"{year},{state},1,40,{wages},{interest}", dividends, "0,0,0,0", None)
             for year, state, wages, interest, dividends in cases]
    for year, prop in ((2001, 39170), (2002, 39070)):
        filer = f"{year},0,1,40,40000,0"
        pairs.append((filer, 2000, "1000,41000,0,0", (1825, 1851)))
        # In 2001 the increase leaves $50 taxable and a $2.50 credit
        # against AMT. The 2002 rate reduction is in the brackets.
        raised = 1588.70 if year == 2001 else 1591.20
        pairs.append((filer, 1020, f"1000,{prop},0,0", (1570.20, raised)))
    pairs.append(("2023,0,1,40,30000,0", 0, "0,0,49,12", (1718, 1718)))
    for filer, dividends, extra, taxes in pairs:
        batch = (header + ",ltcg,proptax,opt2,opt2v\n"
                 f"1,{filer},{dividends},2,12,52,100,{extra}\n"
                 f"2,{filer},{dividends + 100},2,12,52,100,{extra}\n")
        base, raised = run_csv(exe, batch).values()
        if taxes and (number(base["fiitax"]), number(raised["fiitax"])) != taxes:
            raise ValueError(f"Expected federal taxes {taxes} for:\n{batch}{base}\n{raised}")
        for rate, tax in (("frate", "fiitax"), ("srate", "siitax")):
            expected = number(raised[tax]) - number(base[tax])
            actual = number(base[rate])
            if abs(actual - expected) > 0.0150001:
                raise ValueError(f"Expected dividend {rate} {expected:.2f}, got {actual} for:\n{batch}")


def check_combined_wages(exe):
    # 2010 Schedule SE leaves $14,450 of the $106,800 Social Security
    # base after $92,350 of net earnings. Only a joint return puts
    # another $25,000 under the spouse's cap. Medicare covers all $50,000.
    header = "year,mstat,pwages,swages,psemp,mtr,opt1,opt1v,idtl\n"
    for mstat in (1, 2, 3, 6, 8, 33, 66):
        request = header + f"2010,{mstat},0,0,100000,11,52,50000,"
        out = run_csv(exe, request + "2\n")
        report = report_for(exe, request + "5\n")
        rate = "12.68" if mstat == 2 else "6.48"
        csv_rates = [r["ficar"] for r in out.values()]
        verbose = verbose_rates(report)[2:]
        if csv_rates != [rate] or verbose != [rate, rate]:
            raise ValueError(f"Expected {rate}% FICA for mstat={mstat}, "
                     f"got CSV {csv_rates} and verbose {verbose}")


def check_verbose(exe):
    # idtl=5 ends the run and prints a report instead of a CSV row.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,56,0,0\n"
    for request, federal, state, fica in (
        ("2,2024,5,0,40,90000,5,0,0,0\n", "0.00", "0.00", "0.00"),
        ("2,2024,5,1,40,90000,5,0,0,0\n", "22.00", "9.30", "15.30"),
        # ficar.csv row 16 crosses the $168,600 wage base halfway.
        ("16,2024,0,1,0,168550,5,85,52,100\n", "24.00", "0.00", "9.10"),
        # Cross federal and California brackets. Only FICA uses the full
        # increase in verbose mode, so the income rates stay at their +$1 values.
        ("3,2024,5,1,40,50000,5,85,52,150000\n", "12.00", "6.00", "12.70"),
    ):
        alone = report_for(exe, header + request)
        after = run(exe, header + michigan + request)
        if not after.endswith(alone):
            raise ValueError(f"Verbose report changed after Michigan for {request}")
        validated(after.removesuffix(alone), *layout(header + michigan))
        rates = verbose_rates(alone)
        expected = [federal, state, fica, fica]
        if rates != expected:
            raise ValueError(f"Expected verbose rates {expected}, got {rates} for {request}")

    # The default cent stays below the 2024 wage base. The $1 detail
    # crosses it halfway, unless option 30 suppresses the marginal pass.
    for options, federal, rate, agi, fica in (
        ("0,0", "24.00", "15.30", "168600.50", "25795.81"),
        ("52,1", "24.00", "9.10", "168600.50", "25795.81"),
        ("30,1", "0.00", "0.00", "168599.50", "25795.72"),
    ):
        request = f"4,2024,0,1,0,168599.50,5,85,{options}\n"
        report = report_for(exe, header + request)
        rates = verbose_rates(report)
        detail = [line.split()[-2:] for line in report.splitlines()
                  if line.strip().startswith(("10. Federal AGI", "29. FICA"))]
        expected = [["168599.50", agi], ["25795.72", fica]]
        if rates != [federal, "0.00", rate, rate] or detail != expected:
            raise ValueError(f"Unexpected verbose rates {rates} or AGI/FICA {detail} for {request}")

    batch = ("year,mstat,page,depx,dep13,dep17,dep18,pwages,idtl\n"
             "2025,1,40,14,14,14,14,24000,5\n")
    report = report_for(exe, batch)
    # Ten age slots, but all fourteen dependents count for the credits.
    expected = ("7. Dependent Ages " + "0 " * 10 + "Birth years " + "2025 " * 10
                + "8. #deps for CCC/CTC/EIC: 14 14 14")
    if expected not in " ".join(report.split()):
        raise ValueError(f"Unexpected dependent ages for:\n{batch}{report}")

    # Echo the amounts entered, even when the federal deduction is capped.
    header = "year,mstat,pwages,charcash,charprop,idtl\n"
    for gifts, expected in (
        ("15000,12000", ["31. Cash gifts (charcash): 15000.00",
                         "32. Property (charprop): 12000.00"]),
        ("0,40000", ["32. Property (charprop): 40000.00"]),
        ("0,0", []),
    ):
        report = report_for(exe, header + f"2024,1,100000,{gifts},5\n")
        inputs = report.split("Basic Output:")[0]
        lines = [" ".join(line.split()) for line in inputs.splitlines()
                 if line.strip().startswith(("31.", "32."))]
        if lines != expected:
            raise ValueError(f"Expected gift inputs {expected}, got {lines}")


def check_ca_deductions(results):
    # 2019 Schedule CA Part II, lines 5a, 5e and 28-30. With no property
    # tax the only item left is mortgage interest. Form 540 Schedule X
    # and line 32 give $122 - 20 * $6 = $2 of exemption credit.
    # 59331 takes $4,537 standard. $2,545.91 + .093 * (245463 - 57824)
    # less $2 = $19,994.34. TAXSIM indexes brackets and smooths line 32.
    # 1 loses min(.8 * 10000, .06 * (250000 - 200534)) = $2,967.96.
    # $2,545.91 + .093 * (242967.96 - 57824) less $2 = $19,762.30.
    checks = {
        "59331": dict(v34=4537, v35=0, v36=245463),
        "1": dict(v35=7032.04, v36=242967.96),
        # Option 30 isolates property tax. MFS caps are $5k and $20k.
        "2": dict(v17=15000, v35=18000),
        "5": dict(v17=20000, v35=25000),
        "3": dict(v35=5000),     # 2020, 80% of $25,000 is phased out.
        "4": dict(v35=7737.28),  # 2021, $10,000 - .06 * (250000 - 212288).
        # Form 540 lines 31-33. In 2020 $124 + $383 applies in full
        # against $637 table tax ($637.22 continuous).
        # In 2024 $610 exceeds .02*38920 - .01*21527 ($563 table).
        # In 2010 add refundable care to .0125*7660 ($96 table).
        "52019": dict(v38=0, v40=507, siitax=130.22),
        "6": dict(v38=0, v40=563.13, siitax=0),
        "7": dict(v38=525, v40=620.75, siitax=-525),
        # X stays below $371,479 at both ends of a one-cent step.
        "8": dict(v35=28523.06, v36=371478.94, v41=9.30, srate=9.86,
                  siitax=30986.18),
        "9": dict(v35=28523.06, v36=371478.95, v41=9.30, srate=9.86,
                  siitax=30986.18),
        "10": dict(v35=39383.14),
        "11": dict(v35=12132.18),
        "12": dict(v40=0, siitax=116957.94),
        "13": dict(v35=52132.18),
        "14": dict(v35=19531.16),
        # 2021 survivor. The $1,058 exemptions cover Schedule Y tax
        # before the care credit. Keep federal and state AGI fixed.
        "64755": dict(v10=72239, v32=72239, v35=24929, v36=47310,
                      staxbc=821.62, v38=0, v40=821.62, srebate=1100,
                      siitax=-1100, srate=0),
    }
    check_ca_fields(results, checks, "deductions")


def check_ca_schedule_p(results):
    # The CSV comments give the form values. Use continuous regular
    # tax here, including for care and total credits on partial claims.
    def check(tax, credits=0, care=0, **fields):
        return dict(siitax=tax, v40=credits, v38=care, **fields)

    checks = {
        "1": check(6621.06, 118, v35=18000, v36=102000),
        "2": check(6359.29, 129, v35=18000, v36=102000),
        "3": check(671.01, 467, samt=0),
        "4": check(688.83, 485),
        "5": check(128.47, 628, samt=0),
        "6": check(87.50),
        "7": check(87.85),
        "14": check(15810.48, v35=149032.04),
        # Regular tax less TMT is v40. Remove the exemptions for v38.
        # In 2018, 6% of 57000 less 1.1461 * (.01*14920 + .02*35351
        # + .02*45571) gives 1394.11. 2020 uses 55000 and 1.198.
        "15": check(837.83, 556.28, 71.28, staxbc=1394.11),
        # .04*61000 - .01*22173 - .02*52530
        "16": check(494.27, 673.40, 45.40, staxbc=1167.67),
        # .06*53000 - 1.491 * (.01*9817 + .02*23264 + .02*29988)
        "17": check(962.08, 483.57, 66.57, staxbc=1445.65),
        "18": check(575.40, 606.97, 99.97, staxbc=1182.37),
        # On $6,000 the second bracket gives $120 less 1% of
        # $3,650 x 1.048 (1988), $3,650 x 1.1014 (1989), or $4,908.
        "19": check(29.75, 52),
        "20": check(63, 16.80),
        "21": check(42, 28.92),
        "22": check(343.66, 72),
        # Same brackets as 15 and 16, plus 6% of $5.5675 or 4% of
        # $0.28375. Both get all $204 after the business exclusion.
        "23": check(705.44, 689, 204, staxbc=1394.44, samt=0),
        "24": check(335.68, 832, 204, staxbc=1167.68, samt=0),
        # 1992 Schedule Z uses .02 * income - .01 * 9105.
        "25": check(255, 0, samt=46.05),
        "26": check(127.50, 81.45, samt=0),
        "27": check(85, 143.95, 19.95, samt=0),
        "28": check(37525.60),
        "29": check(245),
        "30": check(7892.06),
        "31": check(67200),
        "32": check(7744.05, 118),
        "33": check(0, 578.27, samt=0),
        "34": check(17847.13),
        "35": check(17862.88),
        "36": check(15670.48),
        "37": check(4006.02, 326),
        "38": check(5375.75, 79),
        "39": check(7168.26, 99),
        "56": check(13387.89, 236),
        "57": check(10637.31, 306),
        "58": check(27200),
        "59": check(19950),
        "60": check(30800),
        "61": check(30975),
        "62": check(105, 122, 20),
        "63": check(29349, 51),
        "64": check(30748, 52),
        # Signed Schedule P income, dependent cap and surviving spouse.
        "65": check(31595.34, samt=31595.34, srate=0, v36=0),
        "66": check(6317.50, samt=6317.50, staxbc=0),
        # Schedule Y regular tax = .02 * 10000 - .01 * 9816.
        "67": check(4200, staxbc=101.84, samt=4098.16),
        "68": check(0, samt=0),
        # 2025 X, Y and Z. The wage increment in 69-70 also reduces
        # deductions by 6%, so the CSV prints 10.918% as 10.92%.
        "69": check(30995.33, v35=28432.18, v41=10.30, srate=10.92),
        "70": check(30995.33, v35=28432.18, v41=10.30, srate=10.92),
        "71": check(66672.26, v41=10.30),
        "72": check(49982.86, v41=10.30),
        # Child exemption starts in 1998. The age rule expands
        # in 2010. Earnings increase both AMTI and the cap in 76.
        "73": check(2450, samt=2450),
        "74": check(0, samt=0),
        "75": check(2414.25, samt=2414.25),
        "76": check(2250.50, samt=2250.50),
        "77": check(0, samt=0),
        # Wages count despite the loss. The federal single allowance
        # applies to the dependent in 79 too.
        "78": check(0, samt=0),
        "79": check(0, v32=25000, staxbc=0, samt=0),
        "80": check(0, samt=0, v32=12000),
        "81": check(9889.51, 631, staxbc=6347.28, samt=4173.23),
        "82": check(39168.52, 693.10, v34=11412, v41=9.30, srate=10.02),
        "83": check(39178.54, 692.38, v34=11412, v41=9.30, srate=10.02),
        "84": check(9634.96, 781, staxbc=10415.96),
        "85": check(1417.50, samt=1417.50),
        "86": check(283.50, samt=283.50),
        "87": check(41038.90, 452.76, v35=27264.66, srate=10.58),
        # Exact Schedule Y and exemption boundaries with income
        # split across wages, interest and business profit.
        "88": check(1656.92, 405, v36=59700, v41=8, srate=8),
        "89": check(19684.26, 405, v32=261664, srate=10.02),
        "90": check(31939.25, 658, v32=424581, srate=10.02),
        "91": check(2687.74, 658, v36=96870, v41=8, srate=8),
        "92": check(37945.18, 781, v32=504411, srate=10.02),
        "93": check(3193.82, 781, v36=115084, v41=8, srate=8),
        # Large offsetting amounts at the same 2021 boundaries.
        "94": check(2687.74, 658, v32=106476, v36=96870, v41=8),
        "95": check(31939.25, 658, v32=424581, srate=10.02),
    }
    # No AMT preference. Form 540 line 40 refunds the full rent credit.
    for row in range(8, 14):
        checks[str(row)] = check(-60, 60, staxbc=0, samt=0, srate=0)
    for row in range(40, 48):
        checks[str(row)] = check(13387.89, 236)
        checks[str(row + 8)] = check(11337.31, 306)
    check_ca_fields(results, checks, "Schedule P")


def check_ca_business_loss(results):
    checks = {}
    for row, agi, tax in (
        (1, 195000, 13107.50), (2, 191000, 12813.50),
        (3, 191000, 8135.40), (4, 145000, 9488.50),
        (5, 137000, 8907.50), (6, 145000, 9488.50),
        (7, 137000, 8907.50),
    ):
        checks[str(row)] = dict(v32=agi, siitax=tax, samt=tax)
    for row in (9, 10, 16, 17):
        checks[str(row)] = dict(v32=191000, siitax=14339.77, samt=0)
    for row in (11, 12, 13, 20, 21, 22, 23):
        checks[str(row)] = dict(siitax=0, samt=0)
    for row in (24, 25, 26, 27):
        checks[str(row)] = dict(siitax=70000, srate=7)
    checks["8"] = dict(v32=195000)
    checks["18"] = dict(v32=190000)
    checks["19"] = dict(v32=182000)
    checks["28"] = dict(samt=62027.44)
    checks["29"] = dict(samt=0)
    checks["30"] = dict(v32=65000)
    checks["31"] = dict(v32=90000)
    check_ca_fields(results, checks, "business loss")


def check_ca_credits_thresholds(results):
    # Keep the issue reproductions and the worksheet boundaries checked
    # independently of the CSV snapshots, including during --update.
    checks = {
        "1": dict(srate=-9.30),
        "10": dict(v38=0, siitax=0),
        "11": dict(v40=60, siitax=-60),
        "13": dict(v38=51.23, siitax=-120),
        "23": dict(v38=50, sptcr=84),
        # 1985 low-income credit = 20% of ($220.34 - $97 - $26).
        "38": dict(v38=26, sptcr=116, siitax=78.34),
        # 1977 care uses the $30 left after exemptions. Rent is a payment.
        "39": dict(v38=30, siitax=-37),
        "40": dict(v35=5000),
        # Investment interest saves the full marginal rate in both eras.
        "42": dict(srate=-11),
        "48": dict(srate=-12.30),
        "51": dict(srate=-4.92),  # $10,000 allowed on a $25,000 step
        "60": dict(v35=39383.14, v40=238),
        "70": dict(v35=39383.14, v40=248.65),
        "86": dict(v40=112),  # 2 * ($62 - $6)
        "87": dict(v40=59),   # $62 - $6 * $625 / $1,250
    }
    for row, credit, count in ((61, 298, 2), (63, 610, 2), (65, 153, 1)):
        checks[str(row)] = dict(v35=40000, v40=credit)
        checks[str(row + 1)] = dict(v35=39999.94, v40=credit - 6 * count)
    check_ca_fields(results, checks, "credits and thresholds")


def check_ca_worksheet(results):
    checks = {}
    for row, credit in ((1, 186), (3, 631), (5, 781), (7, 763), (9, 763)):
        checks[str(row)] = dict(v40=credit, srate=10.02)
        checks[str(row + 1)] = dict(v40=credit, srate=9.30)
    # Only the exact calculation starts a new step at half a dollar.
    for row, credit in ((11, 763), (15, 195)):
        for offset in range(4):
            checks[str(row + offset)] = dict(v40=credit - (18 if offset == 3 else 0))
    check_ca_fields(results, checks, "exemption worksheet")


def by_taxsimid(results):
    """Key validated rows by taxsimid, as the California checks expect."""
    return {str(integer(row["taxsimid"])): row for row in results.values()}


def num(row, field):
    return number(row[field])


def check_ca_fields(results, checks, label):
    for row, fields in checks.items():
        for field, expected in fields.items():
            actual = num(results[row], field)
            if actual != expected:
                sys.exit(f"California {label} row {row} {field}: expected {expected}, got {actual}")


def base_diagnostics(exe, case):
    """Return the input records and their base-pass /newshr/ values."""
    with open(case) as f:
        records = list(csv.DictReader(line for line in f if not line.startswith("#")))
    # taxsim.for dumps the base result (comnew) to stdout for IDs below -1.
    # Stay above -2 to avoid tcalc2.for's separate unit 90 file.
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=records[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(dict(r, taxsimid="-1.5") for r in records)
    out = run(exe, buf.getvalue())
    # taxsim.for prints one block per marginal-rate pass (isgn=0 is the
    # base pass, isgn=1 adds the rate difference); keep the base pass.
    results = []
    for block in out.split("isgn=")[1:]:
        head, _, rest = block.partition("comnew=")
        if integer(head.split()[0]) == 0:
            results.append(rest.split())
    if len(results) != len(records):
        raise ValueError(f"Expected {len(records)} diagnostics, "
                         f"got {len(results)}")
    return records, results


def check_pre87_itemization(exe, case):
    # A zero v17 alone cannot distinguish an empty Schedule A from
    # nonitemization. Check the election and the signed ZBA adjustment.
    elections = {1: (0, 0), 7: (1, 0), 9: (0, 0), 12: (0, 0),
                 40: (0, 0), 41: (1, 0), 42: (1, -1100),
                 59: (1, -980), 64: (0, 0), 66: (1, -2480)}
    # Colorado 2022 payments exclude the separate $750 refund.
    # Income tax is uncapped. Property never enters either slot.
    payments = {112: 15966.48, 113: 24752.78, 114: 15981, 115: 21879,
                116: 0, 117: 0, 119: 0, 120: 0, 121: 0, 123: 15790.48}
    for record, base in zip(*base_diagnostics(exe, case)):
        tid = integer(record["taxsimid"])
        if tid in elections:
            actual = number(base[25]), number(base[79])
            if actual != elections[tid]:
                raise ValueError(f"Row {tid} expected election and adjustment {elections[tid]}, got {actual}")
        if tid in payments:
            actual = number(base[214]), number(base[216])
            if actual != (payments[tid], payments[tid]):
                raise ValueError(f"Row {tid} expected tax {payments[tid]} in 215 and 217, got {actual}")


def check_ptc(exe, case):
    """Check PTC MAGI, credit and rates omitted from the CSV."""
    records, results = base_diagnostics(exe, case)

    # IRC 36B(d)(2)(B): AGI plus untaxed Social Security, tax-exempt
    # interest and section 911 exclusions. The last two are zero here.
    # Each trio is wages alone, wages with transfers, then wages with
    # Social Security. Transfers add nothing. For the third row, add
    # only the benefits missing from AGI.
    expected_hagi = (
        11_490, 11_490, 17_490,  #  1-3
        61_950, 61_950, 62_050,  #  4-6    62,035 + 15
        18_210, 18_210, 22_210,  #  7-9
        16_460, 16_460, 25_460,  # 10-12
        51_430, 51_430, 51_530,  # 13-15   51,515 + 15
        26_130, 26_130, 31_130,  # 16-18
        35_000, 35_000, 50_000,  # 19-21   46,725 + (15,000 - 11,725)
        30_660, 30_660, 32_660,  # 22-24
        61_614, 61_614, 61_714,  # 25-27   61,699 + 15
        20_936, 20_936, 31_436,  # 28-30
    )
    if len(records) != len(expected_hagi):
        raise ValueError(f"Expected {len(expected_hagi)} PTC rows, got {len(records)}")
    hagi_slot = 196  # /newshr/ in law87 and law24
    for record, result, magi in zip(records, results, expected_hagi):
        hagi = number(result[hagi_slot - 1])
        # taxsim.for adds $0.001 to dividends (data(12)), even when omitted.
        # Include it to check all three decimal places of the diagnostic.
        expected = magi + 0.001
        if hagi != expected:
            raise ValueError(f"PTC row {record['taxsimid']} hagi: expected {expected}, got {hagi}")
        # #206. No premium in CSV, even for the $61,950 joint return
        # just below 400% of the poverty line (row 5).
        ptc = tuple(map(number, result[190:193]))
        if ptc != (0, 0, 0):
            raise ValueError(f"PTC row {record['taxsimid']} unexpected ptcr, pptcr, rptcr {ptc}")

    for i in range(0, len(records), 3):
        base, transfers = (number(r[72 - 1]) for r in results[i:i + 2])
        if transfers != base:
            raise ValueError(f"PTC rows {i+1}, {i+2} total rate changed with transfers "
                             f"(base {base}, transfers {transfers})")
    for tid, rate in ((5, 15), (20, 12)):
        # Neither return owes AMT. The internal total keeps the bracket.
        rates = tuple(number(results[tid - 1][i - 1]) for i in (66, 72, 120))
        if rates != (rate, rate, 0):
            raise ValueError(f"PTC row {tid} unexpected bracket, total, AMT rates {rates}")

    batch = "taxsimid,year,state,mstat,page,pwages,transfers,idtl\n-1.5,2014,44,6,40,12000,40000,5\n"
    report = check_report(exe, batch, [
        ("7. Federal Marginal Rate:", -1, 10),
        ("Total Marginal Rate:", -1, 10),
    ])
    ptc = tuple(map(number, report.split("comnew=", 1)[1].split()[190:193]))
    if ptc != (0, 0, 0):
        raise ValueError(f"Unexpected separate filer ptcr, pptcr, rptcr {ptc}")

    # Option 79 applies Rhode Island's 2000 piggyback rate to the
    # federal return for 2014. Both rates are 26% of the federal 15%.
    batch = ("year,state,mstat,page,pwages,transfers,idtl,opt1,opt1v\n"
             "2014,40,1,40,35000,15000,2,79,-14\n")
    row = next(iter(run_csv(exe, batch).values()))
    rates = tuple(num(row, field) for field in ("frate", "srate", "v41"))
    if rates != (15, 3.90, 3.90):
        raise ValueError(f"Unexpected RI frate, srate, v41 {rates} for:\n{batch}")


def check_maximum_tax_rates(exe):
    # Form 4726. In 1977 and default mode the service share varies with
    # wages; from 1978 under option 88 the rounded share stays fixed on
    # each 0.01% step. In 1981 only the schedule portion gets .9875.
    # Also test combined elections, including the 1978 line 24 cap
    # and the additional tax on gains above $50,000.
    header = "taxsimid,year,state,mstat,page,pwages,intrec,ltcg,opt1,opt1v,idtl\n"
    for year, wage, interest, gain, opt1, opt1v, tax, rate in (
        (1977, 42560, 10640, 0, 0, 0, 20077, 57.01),
        (1977, 42560, 10640, 0, 88, 1, 20077, 57.01),
        (1978, 42560, 10640, 0, 0, 0, 20077, 57.01),
        (1978, 42560, 10640, 0, 88, 1, 20077, 58),
        (1980, 50000, 12500, 0, 0, 0, 24503, 58.02),
        (1980, 50000, 12500, 0, 88, 1, 24503, 59),
        (1981, 50000, 12700, 0, 0, 0, 24244.84, 57.91),
        (1981, 50000, 12700, 0, 88, 1, 24244.84, 58.76),
        (1978, 80000, 0, 30000, 0, 0, 40135, 50),
        (1978, 80000, 0, 30000, 88, 1, 40135, 50),
        (1978, 70000, 10000, 30000, 0, 0, 41650.89, 52.03),
        (1978, 70000, 10000, 30000, 88, 1, 41650.50, 55.35),
        (1977, 110000, 10000, 60000, 0, 0, 76185, 54.02),
        (1978, 130000, 0, 60000, 88, 1, 72935, 50),
        # 1981 lines 21-33. Line 22 caps $119,200 at $119,000.
        # $13,392 * .9875 + ($119,000 - $41,500) / 2 + $15,000.
        (1981, 120000, 0, 75000, 0, 0, 66974.60, 50),
        (1981, 120000, 0, 75000, 88, 1, 66974.60, 50),
        # Line 24 is zero. The next dollar enters the 50% band.
        (1981, 42500, 0, 75000, 0, 0, 28224.60, 50),
        # Below the line 22 cap, subtract Schedule X on the service
        # share of $89,000 from tax on $69,000 before the 1.25% cut.
        (1981, 60000, 10200, 50000, 0, 0, 38155.14, 50.05),
        (1981, 60000, 10200, 50000, 88, 1, 38154.78, 54.07),
    ):
        row = f"1,{year},0,1,35,{wage},{interest},{gain},{opt1},{opt1v},5\n"
        check_report(exe, header + row, [
            ("4. Federal IIT Liability:", -1, tax),
            ("7. Federal Marginal Rate:", -1, rate),
            ("Max Tax on Earned Income:", -1, rate),
            ("Total Marginal Rate:", -1, rate),
        ])


def check_maximum_tax(exe):
    # law79, 1977-78 Forms 4726 and 4625. Keep the form amounts
    # independent of the snapshots refreshed by --update.
    header = "taxsimid,year,state,mstat,page,sage,pwages,mortgage,ltcg,proptax,ui,idtl\n"
    cases = []

    def add(year, status, wages, mortgage, before, *, gain=0, prop=0, ui=0, minimum=0):
        spouse = 40 if status == 2 else 0
        row = (f"{len(cases) + 1},{year},0,{status},40,{spouse},{wages},"
               f"{mortgage},{gain},{prop},{ui},2\n")
        # Schedule TC general credit is capped at $180 on these returns.
        total = before - (180 if year <= 1978 else 0) + minimum
        cases.append((row, (mortgage + prop, round(before, 2), round(total, 2))))

    # Lines 1-3 give 100%. Line 4 deducts only items above the zero
    # bracket, plus $750 per exemption. With line 6 zero, lines 4,
    # 5 and 7 agree and lines 11-13 give no additional tax.
    for year in (1977, 1978):
        # Large enough to itemize even without the maximum tax.
        for wages, mortgage in ((100000, 30000), (500000, 150000)):
            single = wages - (mortgage - 2200) - 750
            joint = wages - (mortgage - 3200) - 1500
            # Lines 8-10 and 14-15.
            add(year, 1, wages, mortgage, 13290 + (single - 40200) / 2)
            add(year, 2, wages, mortgage, 18060 + (joint - 55200) / 2)

    # No material-capital field in the CSV. All $30,000 of business
    # profit counts as services, just like the other $30,000 of wages.
    for year in (1977, 1978):
        check_report(exe, "year,mstat,page,pwages,psemp,mortgage,idtl\n"
                     f"{year},1,40,30000,30000,10000,5\n",
                     [("4. Federal IIT Liability:", -1, 18735)])

    # Non-itemizers. Schedule Y below the cutoff, then line 4 = $99,250.
    add(1977, 2, 50000, 0, 14060 + (48500 - 47200) / 2)
    add(1978, 1, 100000, 0, 13290 + (99250 - 40200) / 2)
    # Unemployment is neither taxable nor a preference in 1977.
    add(1977, 1, 100000, 30000, 28915, ui=3000)

    # No itemization. Even below the $10,000 minimum-tax floor, line 7
    # is .95 * 99,250 - 5,000 = 89,287.50. Schedule X gives lines
    # 11 and 12. Lines 23-27 replace tax on the gain with $2,500.
    line15 = 13290 + (89287.50 - 40200) / 2 + 51054.50 - 44209.50
    add(1977, 1, 95000, 0, line15 - (51054.50 - 47604.50) + 2500, gain=10000)

    # 1977 lines 1-7 give 120/160 * 150,000 - 40,000 = 72,500.
    # Lines 18-22 give T(150k) - T(135k), line 23 is T(110k).
    line15 = 13290 + (72500 - 40200) / 2 + 86550 - 32988
    line27 = (86550 - 76050) + line15 - (86550 - 58550) + 12500
    # Form 4625 lines 8-10 use half of tax AFTER the credit.
    add(1977, 1, 120000, 11450, line27, gain=80000,
        minimum=.15 * (40000 - (line27 - 180) / 2))

    # Both Schedule X amounts are in the 70% bracket. Keep full
    # precision through line 13. Lines 16-27 save (70%-50%) of $25k.
    for gain in (50000, 125000):
        agi = 500000 + gain / 2
        line4 = agi - (30000 - 2200) - 750
        line7 = line4 * 500000 / agi - gain / 2
        line15 = 13290 + (line7 - 40200) / 2 + .70 * (line4 - line7)
        add(1977, 1, 500000, 30000, line15 - 5000, gain=gain)

    # 1978 post-October gain. The $45,000 deduction stays on 4625
    # but leaves 4726 line 6. Line 7 = .8 * 140,000 = 112,000.
    # Lines 18, 20 are $110k, $130k. Apply line 24's special rule.
    line15 = 13290 + (112000 - 40200) / 2 + 79550 - 59950
    line24 = 59950 - (112000 - 110000) / 2
    line28 = (79550 - 72550) + line15 - (79550 - line24) + 12500
    add(1978, 1, 120000, 11450, line28, gain=75000,
        minimum=.15 * (45000 - (line28 - 180) / 2))

    # Form 4625 line 1(a). $130k - .6 * $200k offsets $10k on 4726.
    # At $80k - .6 * $100k, only the minimum tax applies.
    add(1978, 1, 200000, 130000, 13290 + (61450 - 40200) / 2 + 32310 - 25925)
    add(1978, 1, 100000, 80000, 4510 + .36 * 1250, minimum=.15 * (20000 - 10000))

    # 1979 Form 4726 line 8 includes $122k - .6 * ($200k - $10k).
    # Lines 6 and 9 are $69,300 and $61,300, both in the 63% bracket.
    add(1979, 1, 200000, 122000, 13392 + (61300 - 41500) / 2 + .63 * 8000, prop=10000)
    # Form 6251 lines 3-7. $54k + ($395k - .6 * $450k) - $20k = $159k.
    # Schedule X on $56,300. The 25% AMT bracket ends after 1981.
    for year, regular, tentative in (
        (1979, 20982 + .63 * 1000, 4000 + 8000 + .25 * 79000),
        (1982, 12068 + .50 * 14800, 4000 + .20 * 119000),
    ):
        add(year, 1, 500000, 395000, regular, prop=50000, minimum=tentative - regular)

    batch = header + "".join(row for row, _ in cases)
    result = by_taxsimid(run_csv(exe, batch))
    for i, (row, expected) in enumerate(cases, 1):
        actual = tuple(num(result.get(str(i), {}), k) for k in ("v17", "v28", "fiitax"))
        if actual != expected:
            raise ValueError(f"Expected itemized deductions, tax before credits and final tax {expected}, "
                             f"got {actual} for:\n{header}{row}")


def check_maximum_tax_limits(exe):
    header = ("taxsimid,year,state,mstat,page,sage,depx,age1,pwages,intrec,"
              "dividends,ltcg,mortgage,childcare,gssi,idtl,opt1,opt1v\n")
    cases = []

    def add(year, wages, tax, *, status=1, age=40, deps=0, interest=0, dividends=0,
            gain=0, mortgage=0, care=0, ss=0, exact=False, **checks):
        spouse = age if status == 2 else 0
        options = "88,1" if exact else "0,0"
        row = (f"{len(cases)+1},{year},0,{status},{age},{spouse},{deps},{4 if care else 0},"
               f"{wages},{interest},{dividends},{gain},{mortgage},{care},{ss},2,{options}\n")
        cases.append((row, dict(fiitax=tax, **checks)))

    # #264. Schedule R is unavailable. Form 4625 lines 1a, 1k and
    # 8-10 give .15 * ($2,225 + $15,000 - $10,000) on top of $114.
    check_report(exe, "year,mstat,page,ltcg,mortgage,idtl\n"
                 "1978,1,40,25000,8225,5\n", [
        ("Tentative Elderly Credit", -2, 0),
        ("4. Federal IIT Liability:", -1, 1197.75),
    ])
    # At $9,000 all $35 of general credit is used. One more dollar
    # leaves $0.14 unused, sheltering just $1 of preferences.
    for mortgage, tax in ((8999, 1199.99), (9000, 1200), (9001, 1200)):
        add(1978, 0, tax, gain=25000, mortgage=mortgage)

    # Form 4625 line 17. Apply the elderly and care credits to tax
    # after the general credit. $187.50 - $79 and $300 - $74 cover
    # even the minimum tax before the tax-benefit adjustment.
    add(1978, 4000, 0, age=70, gain=15000, mortgage=7475, v28=149)
    for year in (1977, 1978):
        add(year, 35000, 0, status=3, deps=1, care=1500, mortgage=32475, v28=144)
        # Schedule Z less $210 general credit uses $90 or $86 of
        # Form 2441 line 10. Reg. 1.58-9(c)(5)(ii) reduces the
        # line 17 credit by the tax saved on lines 8-10.
        # .15 * (17500 - 10000) - 210, then .15 * 7525 - 314.
        add(year, 60000, 915, status=3, deps=5, care=1500, mortgage=53500,
            v28=300, frate=9)
        add(year, 60000, 814.75, status=3, deps=5, care=2000, mortgage=53525,
            v28=296, frate=7)
        # $70 schedule tax uses all $70 of general credit. Restoring
        # deductions frees another $110 of general credit, covering
        # $500 + $40/.16. Its reduction cannot reduce line 17(c).
        add(year, 60000, .15 * (22000 - 750 - 10000) - 300,
            status=3, deps=1, care=1500, mortgage=58000, v28=70)

        # Schedule Y and Reg. 1.42A-1(b)(2). Only $35 per exemption.
        # Form 4625 line 10 adds .15 * (15000 - 5000).
        add(year, 100000, 8155 - 35 + 1500, status=6, mortgage=75000,
            v28=8155, v21=35, frate=41)
        # Schedules Y and X, above the zero bracket. Only the single
        # filer's credit grows by 2% (Reg. 1.42A-1(a)(2)).
        add(year, 8000, 1053 - 35, status=6, ss=10000, v21=35, frate=22)
        add(year, 8000, 910.50 - 101, ss=10000, v21=101, frate=19)

        # Form 4625 line 1, section 58(h). Even the full $10k gain
        # is below $9k exemptions plus the $1,600 zero bracket.
        # With $20k, $420 general credit covers the first $2,000
        # plus $110/.19. Only the rest benefits from the deduction.
        for gain, tax in ((10000, 0), (20000, 273.16)):
            add(year, 0, tax, status=6, deps=11, gain=gain, ss=10000,
                frate=15 if gain == 20000 else 0)

    # 1978 Form 4726 line 3. Move one cent each way around 81.195%
    # and just above 84.305% (after the $100 dividend exclusion).
    # Lines 15 and 28 use .50 on line 7 above $40,200, .70 on
    # the rest, and save (.70*.40-.25) times the gain.
    for delta, first, second in (
        (-.01, 120450.44, 101183.99),
        (0,    120450.45, 101184.00),
        (.01,  120455.24, 101188.12),
    ):
        add(1978, 194868, first, interest=29394+delta, gain=39345, frate=53.76, exact=True)
        add(1978, 174105, second, dividends=16953+delta, gain=38900, frate=53.14, exact=True)
        # Default mode keeps the actual share on both wage passes.
        for wages, agi, gain, income in (
            (194868, 240000+delta, 39345, dict(interest=29394+delta)),
            (174105, 206518+delta, 38900, dict(dividends=16953+delta)),
        ):
            personal = (agi - 750) * wages / agi
            tax = 13290 + .5 * (personal - 40200) + .7 * (agi - 750 - personal)
            add(1978, wages, round(tax - .03 * gain - 180, 2), gain=gain, frate=50.01, **income)

    # 1979-81 Form 4726 line 5. Keep AGI at $200k on both sides
    # of 95.005%. Line 9 = $81,296.75 * rounded share - $3.25.
    for year in (1979, 1980, 1981):
        for wages, share in ((190009.99, .95), (190010, .9501),
                             (190010.01, .9501), (190012, .9501)):
            interest = round(200000 - wages + (200 if year == 1981 else 0), 2)
            for exact, ratio in ((False, wages / 200000), (True, share)):
                personal = 81296.75 * ratio - 3.25
                schedule = 13392 + .63 * (81296.75 - personal)
                tax = .5 * (personal - 41500) + schedule * (.9875 if year == 1981 else 1)
                add(year, wages, round(tax, 2), interest=interest, mortgage=120003.25, exact=exact)

    # Form 4726 lines 13-15. The 47.37% share gives $89,529.30
    # on line 9. Keep both schedule taxes unrounded ($106,660.726).
    add(1979, 90000, 106660.73, gain=250000, exact=True)
    # At 9/19 instead of .4737, line 9 falls to $89,526.3158.
    add(1979, 90000, 106661.26, gain=250000)

    # 1981 Form 4726 lines 12-20 give a marginal rate of
    # .5*1.6 + .9875*(.64 - .59*1.6).
    add(1981, 361500, 52103.65, status=2, mortgage=242900, frate=49.98)
    # Schedule Z times .9875 less 20% of $2,000 gives $21,898.745005.
    # An inexact .2 for the care credit loses the last cent.
    add(1981, 10000, 21898.75, status=3, deps=1, interest=52857.64, care=2000)

    # Below the line 23 threshold use Schedule D alone. Joint
    # returns have a $60,000 threshold and $19,678 base on line 16.
    add(1981, 42499, 28224.12, gain=75000, frate=48.39)
    add(1981, 120000, 63432.03, status=2, gain=75000, frate=50)

    # 1981 Form 6251 lines 22-27. Tax on AMTI less the full gain
    # is $0 or $700. The third return keeps the lower Part IV tax.
    add(1981, 200000, 60000, gain=300000, mortgage=207000, v26=307000, v27=1585.75)
    add(1981, 250000, 60700, gain=300000, mortgage=290000, v26=327000)
    add(1981, 50000, 11000, gain=100000, mortgage=80000, v26=95000)

    # Form 6251 lines 23-27, ERTA 102(b) as amended by PL 97-448
    # sec. 101(aa). Line 25 is zero. Cap line 26 at 20% of AMTI.
    # Each $100 adds $40 of AMTI until the gain ceiling binds.
    for wages, mortgage, amti, rate in (
        (0, 150000, 303000, 8),
        (235000, 325000, 397000, 8),
        (235100, 325000, 397040, 8),
        (242500, 325000, 400000, 0),
        (242600, 325000, 400040, 0),
    ):
        add(1981, wages, min(400000, amti) / 5, gain=400000,
            mortgage=mortgage, v26=amti, frate=rate)
    # Schedule Y and rate reduction worksheet, $332,666.20 * .9875.
    add(1981, 500006, 328507.87, status=6, v28=328507.87)
    # Schedule D lines 32-35, Schedule Y and ERTA 102(a). Reduce
    # $682,872 and $1,972.50 by 1.25%, then add 20% of the gain.
    add(1981, 1000000, 676336.10, status=6, interest=500, gain=10000)
    add(1981, 0, 201947.84, status=6, interest=500, dividends=12000, gain=1000000)

    batch = header + "".join(row for row, _ in cases)
    result = by_taxsimid(run_csv(exe, batch))
    for i, (row, expected) in enumerate(cases, 1):
        actual = {k: num(result.get(str(i), {}), k) for k in expected}
        if actual != expected:
            raise ValueError(f"Expected {expected}, got {actual} for:\n{header}{row}")


def check_wage_rate_reports(exe):
    # In 1977-86 the primary wage total uses the same +$1 as line 7.
    def check(year, wages, rate, *, total=None, gap=0, **fields):
        data = dict(year=year, mstat=1, page=40, pwages=wages, idtl=5)
        data.update(fields)
        request = ",".join(data) + "\n" + ",".join(map(str, data.values())) + "\n"
        checks = [
            ("7. Federal Marginal Rate:", -1, rate),
            ("Total Marginal Rate:", -1, rate if total is None else total),
        ]
        label = "Not in the parts above"
        if gap:
            checks.append((label, -1, gap))
        report = check_report(exe, request, checks)
        if not gap and label in report:
            raise ValueError(f"Unexpected {label} for:\n{request}")

    # Section 170 limits. The analytical rate must match the extra
    # dollar of wages, including at ties and on Form 4726.
    check(1971, 100000, 42, charprop=40000)
    check(1972, 100000, 35, charprop=40000)
    check(1972, 80000, 36.42, intrec=20000, charprop=40000)
    check(1980, 80000, 34.97, intrec=20000, charprop=40000)
    check(1980, 100000.20, 50, charprop=30000.06)
    check(1980, 100000, 35, charcash=20000, charprop=40000)
    check(1980, 100000, 25, charcash=30000, charprop=30000)
    check(1985, 100000, 40.8, charprop=40000, opt1=51, opt1v=1)
    check(1986, 100000, 33.6, charprop=40000)
    # Form 4625 adds 15% of the change in the preference.
    for year in (1976, 1977, 1978):
        check(year, 100000, 20.7, charprop=40000, otheritem=50000)
    # #264. Form 6251 line 4a falls by 60 cents for a dollar of
    # wages. Check the analytic AMT component and the measured rate.
    for year in range(1979, 1983):
        rate = 8 if year == 1982 else 10
        request = ("year,mstat,page,pwages,mortgage,proptax,idtl\n"
                   f"{year},1,40,500000,395000,50000,5\n")
        report = check_report(exe, request, [
            ("7. Federal Marginal Rate:", -1, rate),
            ("AMT Bracket Rate", -1, rate),
            ("Total Marginal Rate:", -1, rate),
        ])
        if "Only AMT Rate Relevant" not in report or "Not in the parts above" in report:
            raise ValueError(f"AMT components do not explain the wage rate for {year}")

    # Form 6251. Through 1982 the adjusted deduction preference
    # cancels the growth in gifts when it binds.
    for year, rate, pref_rate in ((1980, 17.5, 10), (1982, 14, 8)):
        check(year, 0, rate, ltcg=250000, charprop=40000)
        check(year, 0, pref_rate, ltcg=250000, charprop=40000, otheritem=60000)
    for year in range(1983, 1987):
        check(year, 100000, 14, otheritem=50000, charprop=40000)
    check(1985, 100000, 10, otheritem=50000, charcash=30000, charprop=30000)
    check(1986, 1000, 21, ui=30000, ltcg=100000, charprop=40000)

    # General credit grows by 2% while elderly credit phases out (#241 adds rold).
    check(1977, 8000, 26.5, page=70, mtr=11, gap=-2.0)
    # The first cent offsets the loss. Only $0.99 earns the 20% credit.
    check(1978, 3000.01, 12.2, mstat=2, sage=40, depx=1, age1=4,
          psemp=-3000.02, swages=26000, childcare=1500, gap=-19.8)
    # Switching to itemizing keeps the minimum tax at zero.
    check(1978, 2000, 0, mstat=6, depx=5, ltcg=10506.25, gssi=10000, mortgage=3000)
    # The 1.25% cut takes the 32% bracket to 31.60% (rgrate includes .9875 after #278).
    check(1981, 30000, 31.6, mstat=2, sage=40, mtr=11)
    # A split increase and a spouse-only increase match 31.60%.
    for mtr in (11, 86):
        check(1981, 15000, 31.6, mstat=2, sage=40, swages=15000, mtr=mtr)
    # With neither spouse earning wages, mtr=11 splits the dollar evenly.
    check(1981, 0, 31.6, mstat=2, sage=40, intrec=30400, mtr=11)
    # Unemployment raises AGI by another $0.50 during the elderly phaseout (#241 adds rold).
    check(1984, 12000, 38.25, page=70, ui=2000)
    # Two-earner deduction and care credit give .90 * 28% - 20% (no gap after #228).
    check(1986, 1000, 5.2, mstat=2, sage=40, depx=1, age1=4, swages=35000,
          childcare=1500, mtr=85)
    # 2024 single, age 70. No taxable income or gap line.
    check(2024, 8000, 0, page=70)


def check_eitc_duplicate_limits():
    # Ignore fixed-form comments, continuation markers and whitespace.
    # In each (1987:last,0:3,1:2) table, years vary fastest.
    with (TESTS.parent / "src/misc.for").open() as f:
        source = "".join(line[6:72] for line in f if line.startswith(" "))
    source = "".join(source.lower().split())
    for name in ("amaxa", "crmaxa", "ymaxa"):
        data = source.partition(f"data{name}/")[2].partition("/")[0]
        values = []
        for item in data.split(","):
            # ymaxa begins each status with 7*0.d0.
            count, _, value = item.rpartition("*")
            values.extend([number(value.replace("d", "e"))] * int(count or 1))
        years, remainder = divmod(len(values), 8)
        if remainder or years < 2009 - 1987:
            raise ValueError(f"Unexpected EITC {name} table size")
        for status in (1, 2):
            for year in range(1987, 2009):
                top = 1 if year <= 1990 else 2
                i = ((status - 1) * 4 + top) * years + year - 1987
                for children in range(top + 1, 4):
                    if values[i] != values[i + (children - top) * years]:
                        raise ValueError(f"EITC {name} {year} status {status} differs "
                                         f"for {top} and {children} children")


def check_eitc_limits(exe):
    # fed-eitc-thresholds uses the amounts cited above amax in misc.for.
    # 1-112: at phase-out + $0/$1, v25 is the maximum less 0/one
    # phase-out increment (7.65, 15.98, 20.22 or 21.06 cents per dollar).
    # Rows 7-10 use 20.22 for 2+ children in 1995 (PL 103-66 §13131).
    # 113-154: at the earned income amount, $1 more and $1,050,
    # use min(rate * wages, published maximum). At 7.65%, $1,050
    # distinguished a double precision rate from a REAL literal in
    # builds before #457, which compiled unsuffixed literals as REAL.
    # 155-204: at the published end and $1 more, the rounded maximum
    # can leave a residual. E.g. 1996: 323 - .0765 * (9500 - 5280)
    # = .17. Check both the option 30 limit and the zero credit.
    # 205-216: keep the 1991 zero-credit probes at $21,242 and $21,243.
    # Rev. Proc. 91-46 §2 sets the table cutoff at $21,250.
    # 217: 2002 single, 376 - .0765 * (9001 - 6150) = 157.8985.
    # Before 2009 eiccr caps the count at two (one through 1990).
    # The 1991 and 1999 three-child cases therefore read the two-child
    # limits. eitcr has no callers. Check the unused cells in source.
    check_eitc_duplicate_limits()
    first, last = 155, 216
    with (TESTS / "cases/fed-eitc-thresholds.csv").open() as f:
        records = [r for r in csv.DictReader(line for line in f if not line.startswith("#"))
                   if first <= integer(r["taxsimid"]) <= last]
    limits = {}
    for record in records:
        row = integer(record["taxsimid"])
        limits[row] = (21250 if record["year"] == "1991"
                       else integer(record["pwages"]) - (row - first) % 2)
    if len(records) != last - first + 1 or len(limits) != len(records):
        raise ValueError("Missing or duplicate EITC completed phase-out cases")
    batch = io.StringIO()
    writer = csv.DictWriter(batch, fieldnames=[*records[0], "opt1", "opt1v"],
                            lineterminator="\n")
    writer.writeheader()
    writer.writerows(dict(r, opt1=30, opt1v=160) for r in records)
    text = batch.getvalue()
    columns, keys = layout(text)

    # Each federal pass prints a namelist before the CSV row. The first
    # row's dumps also precede the header. Validate the remaining CSV as usual.
    output = []
    reported = set()
    lines = iter(run(exe, text, keys).splitlines())
    for line in lines:
        if line.strip() == "&EICCRNML":
            fields = {}
            for field in lines:
                if field.strip() == "/":
                    break
                name, _, value = field.strip().partition("=")
                if name in fields:
                    raise ValueError(f"Duplicate EITC diagnostic field {name}")
                fields[name] = number(value.rstrip(","))
            else:
                raise ValueError("Incomplete EITC diagnostic")
            if "AM" not in fields:
                raise ValueError("Missing EITC amax diagnostic")
            reported.add(fields["AM"])
            continue
        output.append(line)
        if line.startswith("taxsimid,"):
            continue
        row = integer(line.split(",")[0])
        limit = limits.get(row)
        if reported != {limit}:
            raise ValueError(f"EITC row {row} expected amax {limit}, got {reported}")
        reported.clear()
    if reported:
        raise ValueError("Unexpected trailing EITC diagnostics")
    for record in validated("\n".join(output), columns, keys).values():
        row = integer(record["taxsimid"])
        if row <= 204 and number(record["v25"]) != 0:
            raise ValueError(f"EITC row {row} has credit at or above amax")


def check_pre87_rates(exe, case, results):
    # The regular CSV rate is measured. Read the analytical EIC
    # component separately, including at a tie and at zero earnings.
    out85 = round(100 * 550 / 4500, 3)
    rates = {
        21: -11, 22: -10, 23: out85, 24: out85,
        26854: -10, 27266: 12.5, 31546: 12.5, 37444: out85, 34172: 0,
        26: -10, 27: 12.5, 28: -10, 29: 0, 30: 0, 31: 12.5, 32: out85,
        33: 0, 34: 0,
        # One cent below, exactly at and one cent above each crossover.
        35: -10, 36: 12.5, 37: 12.5, 38: -11, 39: out85, 40: out85,
        41: -11, 42: 0, 43: 0, 44: 0, 45: 12.5,
        # Schedule W makes the next wage dollar add 90 cents to AGI.
        46: 11.25, 47: 11, 48: 0, 49: 0, 50: 0, 51: 0, 52: 0,
        53: out85, 54: 18.75, 59: 0, 98: 18.75, 99: -11,
        # The credit loses the 20% AMT slope less 12% regular tax.
        # In 102 the table is flat. In 103 interest eliminates AMT.
        101: -3, 102: 8, 103: -11, 104: -3,
    }
    records, diagnostics = base_diagnostics(exe, case)
    if not set(map(str, rates)).issubset(results):
        raise ValueError("Missing pre-1987 EIC rate cases")
    for record, base in zip(records, diagnostics):
        tid = integer(record["taxsimid"])
        row = results[str(tid)]
        if tid in rates:
            rate = rates[tid]
            peic, reic = number(base[116]), number(base[117])
            if (peic, reic) != (int(rate != 0), rate):
                raise ValueError(f"Pre-1987 EIC row {tid} expected rate {rate}, "
                                 f"got peic={peic}, reic={reic}")
            # On 35 and 38 a one-cent bump crosses the tie. On 59
            # option 49 removes the entire combined wage input.
            # In 52 the 1983 EIC jumps from $98 to $103 after $1,000.
            if tid == 52 and (num(row, "v25"), num(row, "frate")) != (98, -99):
                raise ValueError("1983 EIC did not step above $1,000")
            if tid not in (35, 38, 52, 59) and abs(number(base[71]) - num(row, "frate")) > .0051:
                raise ValueError(f"Pre-1987 wage rate differs from measured tax in row {tid}")
        if 91 <= tid <= 97 and num(row, "v41") != num(row, "srate"):
            raise ValueError(f"RI rate disagrees with the change in tax for row {tid}")


def check_eitc_rate_components(exe, case, results):
    # IRC 32(a)-(b), continuous rates in doc/federal-eitc.md. The CSV
    # reports the measured wage rate but omits peic and reic (#504).
    # Rev. Proc. 99-42 §3.03. IDs 1 and 3 still earn 34% above $12,690.
    # IDs 4-6 straddle .40 * 3402 = 3888 - .2106 * 12000. At equality
    # the next dollar reduces the credit. Option 49=12 removes the
    # dividend marker here and at the other ties in 16, 19 and 20.
    rates = {
        1: -34, 3: -34, 2: 0, 4: -40, 5: 21.06, 6: 21.06,
        # Zero wages with room to earn credit, exhaustion and plateau.
        7: -34, 8: 0, 9: 0, 10: 0,
        11: -36, 12: -45, 13: -7.65, 14: -40, 15: -45,
        # In 16 roundoff puts the $6,833.64 cap just above earnings
        # times 40%. The exact amounts are equal.
        16: 21.06, 17: 15.98, 18: -34,
        # In 19 the ceiling is zero. In 20 both amounts equal $1,782.
        19: 0, 20: 21.06, 21: 15.98,
    }
    if set(results) != set(map(str, rates)):
        raise ValueError("Unexpected EITC rate component cases")
    records, diagnostics = base_diagnostics(exe, case)
    slots = (117, 118, 72, 193)
    for record, base in zip(records, diagnostics):
        tid = record["taxsimid"]
        row = results[tid]
        rate = rates[integer(tid)]
        peic, reic, total, ptc = (number(base[i - 1]) for i in slots)
        if (peic, reic) != (int(rate != 0), rate):
            raise ValueError(f"EITC row {tid} expected rate {rate}, "
                             f"got peic={peic}, reic={reic}")
        if ptc != 0:
            raise ValueError(f"EITC row {tid} unexpected PTC rate {ptc}")
        federal = round(total, 2)
        if federal != num(row, "frate"):
            raise ValueError(f"EITC row {tid} expected {federal}, "
                             f"got frate={row['frate']}")
        # R.I. Gen. Laws 44-30-2(a)(1)(x) and (b). All these returns
        # have positive liability at 26% of federal tax after the EIC.
        srate = num(row, "srate")
        if row["state"] == "40" and num(row, "v41") != srate:
            raise ValueError(f"EITC row {tid} RI v41={row['v41']}, "
                             f"srate={srate}")


def check_eitc(exe):
    # idtl=5 exposes the EITC component of the marginal rate.
    header = "taxsimid,year,state,mstat,page,depx,age1,pwages,intrec,pbusinc,scorp,idtl\n"

    def check(row, credit, rate, ri=None, tolerance=0):
        request = header + f"1,{row},5\n"
        report = report_for(exe, request)

        def value(label, column=-1):
            for line in report.splitlines():
                if line.strip().startswith(label):
                    return number(line.split()[column])
            raise ValueError(f"Missing {label} for {request}")

        # The first of the two dollar amounts is the base return (v25).
        actual = value("25. Earned Income Credit", -2)
        component = value("Earned Income Credit:")
        if not (abs(actual - credit) <= tolerance and component == rate):
            raise ValueError(f"Expected EITC ${credit} +/- {tolerance} and {rate}% for {request}"
                     f"Got ${actual} and {component}%")
        if ri is not None and value("Bracket Rate", -2) != ri:
            raise ValueError(f"Expected Rhode Island v41 {ri}% for {request}{report}")

    # IRS one-child EIC tables (1996 Form 1040 instructions, 1997-2012
    # Pub. 596, 2013-25 Form 1040 instructions). Each pair gives the
    # investment limit and the phase-out credit at $21,025 plus that limit.
    # $2,025 and $21,025 put both slopes at the middle of $50 brackets.
    limits = [
        (2200, 296), (2250, 397), (2300, 503), (2350, 568), (2400, 637),  # 1996-2000
        (2450, 768), (2550, 899), (2600, 965), (2650, 1065), (2700, 1167),
        (2800, 1307), (2900, 1489), (2950, 1601), (3100, 1812), (3100, 1823),
        (3150, 1898), (3200, 2029), (3300, 2165), (3350, 2259), (3400, 2350),
        (3400, 2376), (3450, 2420), (3500, 2524), (3600, 2632), (3650, 2729),
        (10000, 1779), (10300, 1944), (11000, 2323), (11600, 2630), (11950, 2790),
    ]
    for year, (limit, table_credit) in enumerate(limits, 1996):
        # Allow $1 for rounding the maximum credit and the IRS table entry.
        for delta in (-1, 0, 1):
            phase_in = f"{year},0,1,35,1,18,2025,{limit + delta},0,0"
            phase_out = f"{year},0,1,35,1,18,21025,{limit + delta},0,0"
            if delta > 0:
                check(phase_in, 0, 0)
                check(phase_out, 0, 0)
            else:
                check(phase_in, 689, -34, tolerance=0.50)
                check(phase_out, table_credit, 15.98, tolerance=1 - 0.1598 * delta)

    # TAXSIM uses continuous slopes. The corresponding 2000 Pub. 596
    # table credits (p. 49) are $637, $581 and $781.
    check("2000,40,1,35,1,18,21000,2400,0,0", 641.54, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,0,3000,0", 579.53, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,0,0,1500", 785.36, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,2400.01,0,0", 0, 0, ri=3.90)

    # Pub. 596 rules 9 and 11. Assume no student or disability exception.
    # The $2,000-$2,049 bracket pays $689 (p. 47), $680 at 34% of $2,000.
    for age in (19, 35):
        check(f"2000,0,8,{age},1,2,2000,0,0,0", 680, -34)
    for age in (17, 18):
        check(f"2000,0,8,{age},1,2,2000,0,0,0", 0, 0)
    check("2000,0,8,35,0,0,2000,0,0,0", 0, 0)
    check("2000,0,8,35,1,19,2000,0,0,0", 0, 0)


def check_al_mfs_standard(exe):
    lines = ["taxsimid,year,state,mstat,page,depx,age1,pwages,idtl,opt1,opt1v"]
    expected = {}

    def add(year, wages, amount, *, stepped=1, child=0):
        tid = len(lines)
        lines.append(f"{tid},{year},1,6,40,{child},{8 * child},{wages},2,88,{stepped}")
        expected[tid] = amount

    # Act 1965-748 and Rule 810-3-15-.19(1). Test both sides of the cap.
    for year in range(1977, 2007):
        cap = 1000 if year < 1982 else 2000
        add(year, 5000, cap / 2)
        add(year, 15000, cap)

    # Form 40 booklet p. 9, married filing separate. The 2022 expansion
    # raised every amount by $500. Test both ends of each published band.
    chart = (3750, 3662, 3574, 3486, 3398, 3310, 3222, 3134, 3046, 2958,
             2870, 2782, 2694, 2606, 2518, 2430, 2342, 2254, 2166, 2078, 2000)
    for year in range(2007, 2026):
        first = 10250 if year < 2019 else 10750 if year < 2022 else 13000
        increase = 500 if year >= 2022 else 0
        add(year, 5000, chart[0] + increase)
        for i in range(1, len(chart)):
            boundary = first + 250 * (i - 1)
            add(year, boundary - 1, chart[i - 1] + increase)
            add(year, boundary, chart[i] + increase, child=1)
            add(year, boundary - 125, (chart[i - 1] + chart[i]) / 2 + increase, stepped=0)
        add(year, 30000, chart[-1] + increase, stepped=0)

    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        if number(row["v34"]) != expected[pos]:
            raise ValueError(f"Expected AL deduction {expected[pos]}, got {row['v34']} "
                             f"for {lines[pos]}")


def check_ga_personal_exemptions(exe):
    # Georgia counts a claimed filer on their own return through 2023.
    # Keep the three #408 IDs for the $30,000 wage examples.
    examples = {1980: 1107, 1990: 1105, 1996: 1104}
    taxable = {1107: 26500, 1105: 26200, 1104: 26200}
    lines = ["taxsimid,year,state,mstat,page,sage,pwages,idtl"]
    exemptions = {}
    for year in range(1977, 2026):
        single = 1500 if year < 1998 else 2700 if year < 2024 else 0
        joint = 7400 if 2013 <= year <= 2023 else 2 * single
        for status, spouse, amount in ((8, 0, single), (1, 0, single), (2, 18, joint)):
            tid = year * 10 + status
            if status == 8:
                tid = examples.get(year, tid)
            lines.append(f"{tid},{year},11,{status},18,{spouse},30000,2")
            exemptions[tid] = amount
    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        tid = integer(row["taxsimid"])
        if number(row["v33"]) != exemptions[tid]:
            raise ValueError(f"Expected exemption {exemptions[tid]} for {lines[pos]}, "
                             f"got {row['v33']}")
        if tid in taxable and number(row["v36"]) != taxable[tid]:
            raise ValueError(f"Unexpected Georgia taxable income {row['v36']} for {lines[pos]}")


def check_indiana_eic(exe):
    lines = ["taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,pwages,"
             "intrec,pbusinc,scorp,otherprop,pensions,nonprop,idtl,opt1,opt1v"]
    expected = {}

    def add(year, wages, credit, *, interest=0, business=0, scorp=0, rent=0,
            pension=0, nonprop=0, children=1, omit=0):
        i = len(lines)
        ages = ",".join(str(age if j < children else 0) for j, age in enumerate((8, 6, 4)))
        lines.append(f"{i},{year},15,2,30,30,{children},{ages},{wages},{interest},"
                     f"{business},{scorp},{rent},{pension},{nonprop},2,49,{omit}")
        expected[i] = credit

    # #316. 2022 Publication EIC, Worksheets 1 and 3. The $45,000
    # loss gives $43,750 modified AGI. Active losses cannot offset
    # passive income in the investment test.
    add(2022, 55000, 0, business=-45000)
    add(2022, 15000, 373.30, scorp=4000)
    add(2022, 15000, 373.30, interest=3799)
    add(2022, 15000, 373.30, interest=3800)
    add(2022, 15000, 0, interest=3800.01)
    add(2022, 15000, 373.30, interest=3800, omit=12)
    add(2022, 15000, 330.63, interest=3800, scorp=4000)
    add(2022, 15000, 0, rent=3800.01, scorp=-4000)
    add(2022, 15000, 373.30, rent=3800.01, scorp=-4000, omit=79)
    # At $31,000 AGI, net Schedule E first ($34,000 modified AGI).
    # A separate Schedule C loss adds back $6,000 instead ($37,000).
    add(2022, 25000, 151.66, rent=-8000, scorp=4000, pension=10000)
    add(2022, 25000, 103.72, business=-8000, scorp=4000, pension=10000)
    add(2022, 25000, 71.76, business=-8000, scorp=4000, pension=10000, omit=211)
    # Step 6 starts with wages. Nonprop changes AGI only.
    add(2022, 5000, 170, nonprop=-1000)
    # Strict income ceilings, no joint increment and at most two children.
    add(2022, 16399.99, .61, children=0)
    add(2022, 16400, 0, children=0)
    add(2022, 15000, .65, pension=28449.99)
    add(2022, 15000, 0, pension=28450)
    add(2022, 43449.99, .65, rent=-1000)
    add(2022, 43450, 0, rent=-1000)
    add(2022, 18000, 616.40, children=3)
    add(2022, 49399, 0, children=2)

    # 2023-25 Schedule IN-EIC, A-1 and A-3. The federal investment
    # limits apply, with no separate state adjustment for losses.
    for year, limit, maximum in ((2023, 11000, 399.50), (2024, 11600, 421.30),
                                 (2025, 11950, 432.80)):
        add(year, 55000, 340, business=-45000)
        add(year, 15000, maximum, scorp=4000)
        add(year, 15000, maximum, interest=limit - .01)
        add(year, 15000, maximum, interest=limit)
        add(year, 15000, 0, interest=limit + .01)

    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        if number(row["v39"]) != expected[pos]:
            raise ValueError(f"Expected Indiana EIC {expected[pos]} for {lines[pos]}, "
                             f"got {row['v39']}")


def check_dc_schedule_h_1978_81(exe):
    lines = ["taxsimid,year,state,mstat,page,pwages,proptax,rentpaid,dividends,"
             "idtl,opt1,opt1v,opt2,opt2v"]
    expected = {}

    def add(age, wages, credit, *, tax=700, rent=0, dividends=0, omit=0):
        i = len(lines)
        lines.append(f"{i},{year},9,1,{age},{wages},{tax},{rent},{dividends},"
                     f"2,88,{exact},49,{omit}")
        expected[i] = credit

    for year in range(1978, 1982):
        for exact in (0, 1):
            # #388. DC Law 2-130 section 6, pp. 11-12.
            add(40, 18000, 360, tax=1200)
            add(70, 19999, 0, tax=450)
            add(70, 20000, 0, tax=450)
            add(70, 20000, 500, tax=1000)
            add(40, 18000, 360, tax=0, rent=8000)
            add(40, 20000, 300, tax=1200)
            add(40, 20000.01, 0, tax=1200)
            for omit in (0, 12):
                add(70, 19999.99, 500, tax=1000, dividends=.01, omit=omit)
                add(70, 19999.99, 0, tax=1000, dividends=.02, omit=omit)
            # For $700 tax, both modes follow the statutory brackets
            # (already restored by #232 across 1978-2013).
            add(61, 0, 665)
            add(62, 0, 700)
            for age, income, credit, below in (
                (61, 3000, 480, 622.25), (61, 5000, 431.25, 450),
                (61, 7000, 367.50, 393.75), (61, 10000, 262.50, 300),
                (61, 15000, 75, 131.25), (62, 5000, 625, 650),
                (62, 10000, 500, 550), (62, 15000, 325, 400),
            ):
                add(age, income, credit)
                add(age, income - .01, below)
            add(61, 1200, 647.90)
            add(61, 4000, 465)
            add(62, 12500, 450)
            # Law 3-37 section 5(c) restored the $750 cap in 1979.
            add(61, 10000, 900 if year == 1978 else 750, tax=1550)
            add(62, 10000, 800 if year == 1978 else 750, tax=1000)

    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        if number(row["v37"]) != expected[pos]:
            raise ValueError(f"Expected DC Schedule H {expected[pos]} for {lines[pos]}, "
                             f"got {row['v37']}")


def check_dc_schedule_h_limits(exe):
    # Schedule H p. 3 includes the last cent of the under-70 band.
    # At $24,000 rent, 20% of rent less 5% of AGI exceeds both caps.
    for year, limit, cap in ((2024, 63900, 1375), (2025, 66000, 1425)):
        lines = ["taxsimid,year,state,mstat,page,pwages,pensions,gssi,rentpaid,idtl"]
        for cents in range(100):
            wages = 32000 + cents / 100
            lines.append(f"{cents + 1},{year},9,1,68,{wages:.2f},{limit - wages:.2f},0,24000,2")
        # The federal taxable benefit reaches 85% throughout this range.
        for n in range(1, 101):
            lines.append(f"{100 + n},{year},9,1,68,{limit - 85*n},0,{100*n},24000,2")
        rows = run_csv(exe, "\n".join(lines) + "\n")
        for (pos, _), row in rows.items():
            if number(row["v10"]) != limit or number(row["v37"]) != cap:
                raise ValueError(f"Expected AGI {limit} and Schedule H credit {cap} "
                                 f"for {lines[pos]}, got {row['v10']} and {row['v37']}")


def check_cash_gift_ceiling(exe):
    # The marginal return already owes zero federal tax. Use the -2
    # trace from tcalc2 to check the actual gift and Schedule A total.
    # Mode 3 keeps the inputs and gives one trial per pass.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr,opt1,opt1v,opt2,opt2v\n"
    for year, state in ((2020, 33), (2020, 24), (2021, 33)):
        batch = header + f"-2,{year},{state},1,40,2000000,2,58,52,2500000,51,3\n"
        with tempfile.TemporaryDirectory(dir=TESTS.parent) as work:
            result = execute(exe, batch, cwd=work)
            validated("\n".join(result.stdout.splitlines()[-2:]), *layout(batch))
            with open(os.path.join(work, "fort.90")) as trace:
                marginal = trace.read().rsplit("data and c after iter i=", 1)[-1]
        # 21 lines of inputs, 18 of federal results, then state results.
        lines = [line for line in marginal.splitlines()[1:] if line.strip()]
        gifts = lines[21 + 2]
        gift, schedule = float(gifts[20:30]), float(gifts[30:40])
        if (gift, schedule) != (2000000, 2010000):
            raise ValueError(f"Unexpected c(23), c(24): {gift}, {schedule} for:\n{batch}")
        # Minnesota replaces the federal amount with 60% of AGI in
        # 2020, then limits items by 3% of AGI over $197,850.
        if state == 24 and float(lines[21 + 18][50:60]) != 1145935.50:
            raise ValueError(f"Unexpected Minnesota items for:\n{batch}")


def check_forced_standard(exe):
    # No CSV medical fields. Probe all three expense slots on every
    # federal law, including the 1964 separate-return $500 boundary.
    lines = ["taxsimid,year,mstat,page,pwages,idtl,mtr,opt1,opt1v,opt2,opt2v",
             "1,1964,6,40,6000,2,49,52,681,51,1"]
    for year in range(1960, 2026):
        for slot in (47, 48, 49):
            lines.append(f"{len(lines)},{year},1,40,50000,2,{slot},52,30000,51,1")
    for (pos, _), row in run_csv(exe, "\n".join(lines) + "\n").items():
        if number(row["frate"]) or number(row["v17"]):
            raise ValueError(f"Expected standard deduction and zero medical rate for "
                             f"{lines[pos]}, got v17={row['v17']}, frate={row['frate']}")


def check_deduction_passes(exe):
    # A negative ID traces the passes. With no state tax and one
    # election (51=3), the federal result repeats on the second pass.
    header = "taxsimid,year,state,mstat,page,pwages,opt1,opt1v,opt2,opt2v\n"
    # Option 30 overrides 91 and skips the wage increase.
    for options, count, calls in (
        ("51,3,0,0", 2, 3),
        ("51,3,91,3", 3, 3),
        ("51,3,91,60", 60, 3),
        ("30,1,91,60", 1, 2),
    ):
        batch = header + f"-1,2024,0,1,40,50000,{options}\n"
        output = run(exe, batch)
        lines = output.splitlines()
        passes = [int(line.split()[1]) for line in lines
                  if line.lstrip().startswith("iteration ")]
        if passes != list(range(1, count + 1)) * calls:
            raise ValueError(f"Expected {count} passes per calculation for:\n{batch}Got {passes}")
        output = validated("\n".join(lines[-2:]), *layout(batch))
        if number(output[1, 0]["fiitax"]) != 4016:
            raise ValueError(f"Unexpected federal tax for:\n{batch}{lines[-1]}")


def check_rows_after_others(exe):
    # A return pays the same whatever family stands before it in the file.
    text = (TESTS / "cases/kentucky-children-from-earlier-household.csv").read_text()
    header, *lines = [x for x in text.splitlines() if not x.startswith("#")]
    for order in (lines, lines[::-1]):
        batch = "\n".join([header, *order]) + "\n"
        for line, together in zip(order, run_csv(exe, batch).values()):
            alone, = run_csv(exe, f"{header}\n{line}\n").values()
            if together != alone:
                raise ValueError(f"After other rows this return changes:\n{header}\n{line}\n"
                                 f"Alone {alone}\nafter others {together}")


def check_deduction_limit(exe):
    # Force Oklahoma's naive election (51=3). Repeat the ID around a
    # fixed run to check that warnings are once per record, not per ID.
    # California's records settle since #259 kept Schedule CA's cents.
    # Minnesota's last bits affect srate rounding but should not warn.
    batch = (
        "taxsimid,year,state,mstat,page,sage,pwages,mortgage,opt1,opt1v,opt2,opt2v\n"
        "5546,1992,37,2,40,40,100000,0,51,3,0,0\n"
        "5546,1992,37,2,40,40,100000,0,51,3,91,21\n"
        "5546,1992,37,2,40,40,100000,0,51,3,0,0\n"
        "4,2020,5,1,40,0,250000,10269,0,0,0,0\n"
        "4,2020,5,1,40,0,250000,10269,0,0,91,21\n"
        "5012,1992,24,1,40,0,250000,10100,0,0,0,0\n"
        "5012,1992,24,1,40,0,250000,10100,0,0,91,21\n"
        # The automatic trial cycles, but the settled itemized trial wins.
        "5546,1992,37,2,40,40,100000,0,0,0,0,0\n"
        "5546,1992,37,2,40,40,100000,0,51,2,91,60\n"
        # Before #259, grid row 59331 cycled at both its base and its +$100
        # trial, and its $250,000.31 twin's base cycled while the one-cent
        # increase settled, which clipped that twin's state rate to -99.
        # Both now settle at the same rates.
        "59331,2019,5,1,40,0,250000,0,0,0,0,0\n"
        "232,2019,5,1,40,0,250000.31,0,0,0,0,0\n"
    )
    result = execute(exe, batch, allow_stderr=True)
    lines = result.stdout.splitlines()
    output = validated(result.stdout, *layout(batch))
    warning = "TAXSIM warning: no convergence after 21 passes for record "
    if (
        len(lines) != 12
        or not (lines[1] == lines[2] == lines[3])
        or lines[4] != lines[5]
        or lines[6] != lines[7]
        or lines[8] != lines[9]
        # Schedule CA removes the whole state income tax and adds back only
        # the federally disallowed SALT, so both take the standard deduction.
        or any((number(output[i, 5]["frate"]), number(output[i, 5]["srate"])) != (35, 9.54)
               for i in (10, 11))
        or result.stderr.splitlines() != [
            warning + "1 taxsimid=5546. year=1992 state=37",
            warning + "3 taxsimid=5546. year=1992 state=37",
            warning + "8 taxsimid=5546. year=1992 state=37",
        ]
    ):
        raise ValueError(f"Unexpected deduction limit output:\n{result.stdout}{result.stderr}")


def snapshot_digest(new):
    # Census batches store a single digest keyed by unique TAXSIM ID.
    # validated() has checked row order, identity and the literal trailer.
    data = {}
    for row in new.values():
        tid = str(identity(row)[0])
        if tid in data:
            raise ValueError(f"duplicate taxsimid {tid} in digest snapshot")
        data[tid] = {k: v for k, v in row.items() if k != "trailer"}
    return hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()


def check_mn_m1m(exe):
    # With the standard deduction and no other modifications, the
    # difference from AGI less exemptions and standard is M1M alone.
    lines = ["taxsimid,year,state,mstat,page,depx,age1,pwages,gssi,idtl,opt1,opt1v,opt2,opt2v"]
    amounts = []

    def probe(year, wages, benefits, stepped, amount):
        lines.append(f"{len(lines)},{year},24,{status},50,{deps},{10*deps},"
                     f"{wages},{benefits},2,51,1,88,{stepped}")
        amounts.append(amount)

    # The exemption and Social Security worksheets group heads of
    # household differently. Status 1 with a child is head of household.
    for status, deps, excol, col in (
        (1, 0, 0, 0), (1, 1, 2, 0), (2, 0, 1, 1), (5, 1, 1, 1), (6, 0, 3, 2),
    ):
        # M1M line 3. Test exact boundaries, fractions and the last step.
        for year, exemption, thresholds in (
            (2011, 3700, (169550, 254350, 211950, 127175)),
            (2012, 3800, (173650, 260500, 217100, 130250)),
        ):
            threshold = thresholds[excol]
            step = 1250 if status == 6 else 2500
            total = exemption * (1 + deps + (status == 2))
            for excess in (0, 1, step, step + 1, 49 * step + step // 2, 51 * step):
                for stepped in (0, 1):
                    count = excess / step
                    if stepped:
                        count = math.ceil(count)
                    probe(year, threshold + excess, 0, stepped, total * min(1, .02 * count))

        # M1M Social Security worksheets. $20,000 of benefits adds
        # $10,000 to provisional income and $17,000 to AGI here.
        for year, limits in (
            (2017, ((60200, 3500), (77000, 4500), (38500, 2250))),
            (2018, ((61400, 3500), (78530, 4500), (39270, 2250))),
            (2019, ((61080, 4020), (78180, 5150), (39090, 2575))),
            (2020, ((62090, 4090), (79480, 5240), (39740, 2620))),
            (2021, ((62710, 4130), (80270, 5290), (40135, 2645))),
            (2022, ((64670, 4260), (82770, 5450), (41385, 2725))),
        ):
            threshold, cap = limits[col]
            probe(year, threshold - 10000, 20000, 0, -cap)
            probe(year, threshold - 9995, 20000, 1, 1 - cap)
        for year, starts in ((2023, (78000, 100000, 50000)),
                             (2024, (82190, 105380, 52690)),
                             (2025, (84490, 108320, 54160))):
            wages = starts[col] - 17000
            step = 2000 if status == 6 else 4000
            probe(year, wages, 20000, 1, -17000)
            probe(year, wages + step // 2, 20000, 0, -16150)
            probe(year, wages + step, 20000, 1, -15300)
            probe(year, wages + step + 1, 20000, 1, -13600)

    rows = run_csv(exe, "\n".join(lines) + "\n")
    for (pos, _), row in rows.items():
        actual = number(row["v36"]) + number(row["v33"]) + number(row["v34"]) - number(row["v10"])
        if abs(actual - amounts[pos - 1]) > .005:
            raise ValueError(f"M1M expected {amounts[pos - 1]:.2f}, got {actual:.2f} for {lines[pos]}")


def check_ny_itemized(exe):
    # See cases/ny-itemized-worksheets.md for the worksheet calculations.
    header = ("year,state,mstat,page,pwages,proptax,mortgage,otheritem,pensions,"
              "gssi,idtl,opt1,opt1v,opt2,opt2v,mtr\n")

    def check(request, **expected):
        result, = run_csv(exe, header + request + "\n").values()
        for key, value in expected.items():
            if number(result[key]) != round(value, 2):
                raise ValueError(f"NY {key}: expected {value:.2f}, got {result[key]} for {request}")
        return result

    # Before IT-196, omitting income tax federally must produce the same
    # state deduction as the first pass, when no state tax has been paid.
    for year in range(1985, 2018):
        base = f"{year},33,1,40,500000,80000,40000,0,0,0,2,"
        control = check(base + "91,1,0,0,0")
        check(base + "49,50,0,0,0", v35=number(control["v35"]))
    for prop in (60000, 70000, 75000, 79000, 80000, 85000, 90000):
        deduction = (prop + 40000 - 11842.50) * .625
        check(f"1992,33,1,40,500000,{prop},40000,0,0,0,2,49,50,0,0,0",
              v35=deduction, siitax=.07875 * (500000 - deduction))

    # With only tax and medical expenses, removing the surviving tax
    # leaves all deductible medical expenses, even at the 80% cap.
    for year in range(1991, 2018):
        base = f"{year},33,1,70,475001,0,0,0,0,0,2,52,70000,"
        control = check(base + "49,50,47")
        check(base + "0,0,47", srate=number(control["srate"]))
    for status, age, pension, ss, agi, start, stop in (
        (6, 40, 0, 0, 475001, 47000, 54000),
        (1, 70, 20000, 30000, 520501, 50000, 56000),
    ):
        for cost in range(start, stop + 1, 1000):
            deduction = (cost - .075 * agi) * (.75 - .25 / 50000)
            check(f"2017,33,{status},{age},475001,0,0,0,{pension},{ss},2,52,{cost},0,0,47",
                  srate=-6.85 * max(0, deduction - 8000) / cost)

    # IT-196 allows qualifying attendant care under either federal election.
    for year in range(2018, 2026):
        for care in (0, 150, 10000, 20000, 30000):
            base = f"{year},33,1,40,90000,30000,0,{care},0,0,2,"
            control = check(base + "0,0,30,1,0", v35=30000 + care)
            check(base + "49,66,30,1,0", **{k: number(control[k]) for k in ("v35", "v36", "siitax")})

    # Line 6 first includes IT-214 in 2022. Table A changed in 2025.
    for year, credit in ((2021, 0), (2022, 103), (2023, 103), (2024, 103), (2025, 150)):
        check(f"{year},33,1,70,17000,1975,7000,100,0,0,2,49,66,30,1,0", v35=9075 - credit)
    for cost in range(50, 301, 50):
        tax = .04 * (17000 - (8975 - 150 + cost)) - 45 - 150
        check(f"2025,33,1,70,17000,1975,7000,{cost},0,0,2,49,66,30,1,0", siitax=tax)
        check(f"2025,33,1,70,17000,8975,{cost},0,0,0,2,49,56,30,1,0", siitax=tax)


def differences(path, new):
    old = list(rows(path.read_text())) if path.exists() else []
    for before, item in zip_longest(old, new.items()):
        if item is None:
            yield f"{path.name}: removed {identity(before)}"
            continue
        (pos, _), after = item
        name = f"{path.name} {label(pos, identity(after))}"
        if before is None:
            yield f"{name}: added"
            continue
        diff = [f"{k} {before.get(k)} -> {after.get(k)}"
                for k in sorted(before.keys() | after.keys()) if before.get(k) != after.get(k)]
        if diff:
            yield name + ": " + ", ".join(diff)


def by_identity(records):
    groups = defaultdict(list)
    for row in records:
        try:
            groups[identity(row)].append(row)
        except (KeyError, ValueError):
            continue  # An unidentifiable reference cannot score a validated input.
    return groups


def score(path, new):
    with path.open(newline="") as source:
        reader = csv.DictReader(source, strict=True)
        try:
            if duplicate_columns(reader.fieldnames):
                return 0, 0
            pe = by_identity(reader)
        except csv.Error:
            return 0, 0

    agree = scored = 0
    for key, actual in by_identity(new.values()).items():
        # Pair repeated identities in input order only when every occurrence
        # has a reference. A malformed row still occupies its position.
        refs = pe[key]
        if len(refs) != len(actual):
            continue
        for row, ref in zip(actual, refs):
            if wrong_width(ref):
                continue
            try:
                errors = [abs(Decimal(row[k]) - decimal_number(ref[k]))
                          for k in ("fiitax", "siitax")]
            except (KeyError, ValueError):
                continue
            scored += 1
            agree += max(errors) < 1
    return agree, scored


# The helper owns the directory. Even os._exit() or SIGKILL in the runner
# closes the pipe, letting the helper clean up the unpublished or old set.
STAGING_HELPER = """
import shutil
import sys
from tempfile import mkdtemp
tmp = mkdtemp(dir=sys.argv[1])
try:
    print(tmp, flush=True)
    sys.stdin.read()
finally:
    # TemporaryDirectory can chmod shared files when unlink fails.
    shutil.rmtree(tmp)
"""


def exchange(left, right):
    """Swap two nonempty directories in one filesystem operation."""
    libc = ctypes.CDLL(None, use_errno=True)
    a, b = os.fsencode(left), os.fsencode(right)
    if sys.platform == "darwin":
        result = libc.renamex_np(a, b, 2)  # RENAME_SWAP
    elif sys.platform.startswith("linux") and hasattr(libc, "renameat2"):
        # AT_FDCWD, RENAME_EXCHANGE
        result = libc.renameat2(-100, a, -100, b, 2)
    else:
        raise OSError("Atomic snapshot updates require renameat2 or renamex_np")
    if result:
        error = ctypes.get_errno()
        raise OSError(error, os.strerror(error), right)


def update_snapshots(pending):
    expected = TESTS / "expected"
    # After the swap we must be able to remove the old tree without changing
    # its permissions. A read-only file is fine in a writable directory.
    for directory, _, _ in os.walk(expected):
        if not os.stat(directory).st_mode & 0o222 or not os.access(directory, os.W_OK):
            raise PermissionError(f"Read-only snapshot directory: {directory}")
    with subprocess.Popen([sys.executable, "-c", STAGING_HELPER, str(TESTS)],
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True, start_new_session=True) as helper:
        name = helper.stdout.readline().rstrip("\n")
        if not name:
            raise OSError("Could not create snapshot staging directory")
        tmp = Path(name)
        staged = tmp / "expected"
        if expected.exists():
            shutil.copytree(expected, staged, symlinks=True)
        else:
            staged.mkdir()
        for path, out in pending.items():
            (tmp / path.name).write_text(out)
        for path in pending:
            (tmp / path.name).replace(staged / path.name)
        if expected.exists():
            exchange(staged, expected)
        else:
            staged.replace(expected)
    if helper.returncode:
        raise OSError("Snapshots updated but could not clean up staging directory")


INPUT_CHECKS = (check_federal_year, check_options, check_option89, check_spouse_income,
                check_get, check_get_children, check_standard_sentence,
                check_state_year,
                check_dependent_counts, check_statefip, check_all_state_ficar,
                check_verbose, check_combined_wages, check_dividend_marker)
TAX_CHECKS = (check_credit_counts, check_eitc, check_eitc_limits,
              check_maximum_tax, check_maximum_tax_limits,
              check_maximum_tax_rates, check_wage_rate_reports,
              check_forced_standard, check_deduction_passes, check_deduction_limit,
              check_rows_after_others,
              check_mn_m1m, check_ny_itemized, check_cash_gift_ceiling, check_actc_rates,
              check_1976_credit_rates, check_gift_limit_rates, check_rebate_rates,
              check_elderly_thresholds, check_1983_86_brackets,
              check_2001_credit, check_eic_age_rates, check_early_care_rates,
              check_verbose_rate_decomposition, check_dividend_rates,
              check_care_credit_limit, check_actc_start, check_actc_amt, check_actc_payroll,
              check_additional_medicare, check_al_mfs_standard,
              check_ga_personal_exemptions, check_indiana_eic,
              check_dc_schedule_h_1978_81, check_dc_schedule_h_limits,
              check_property_tax_options, check_household_income_rates, check_ks_homestead,
              check_wv_homestead, check_ne_projected_child_credit,
              check_dependent_additions, check_vehicle_addition)


def check_snapshot_links():
    # A directory swap replaces links instead of updating their targets.
    expected = TESTS / "expected"
    if expected.is_symlink():
        sys.exit(f"Cannot update symlinked snapshot directory: {expected}")
    for path in expected.rglob("*"):
        if path.is_symlink():
            sys.exit(f"Cannot update symlinked snapshot: {path}")
        if path.is_file() and path.stat().st_nlink > 1:
            sys.exit(f"Cannot update hard-linked snapshot: {path}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", nargs="?", type=Path, default=TESTS.parent / "build/taxsim")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--update", action="store_true")
    mode.add_argument("--inputs-only", action="store_true")
    args = parser.parse_args()
    if args.inputs_only:
        return check_cases(args)
    # On Windows and other platforms without atomic updates there is no
    # writer to exclude. Comparisons need neither fcntl nor a directory fd.
    if sys.platform != "darwin" and not sys.platform.startswith("linux"):
        if args.update:
            sys.exit("Atomic snapshot updates require renameat2 or renamex_np")
        return check_cases(args)
    import fcntl

    # Hold one lock for the entire set. Publication swaps out expected itself,
    # so readers and writers must lock its stable parent.
    lock = os.open(TESTS, os.O_RDONLY)
    try:
        lock_mode = fcntl.LOCK_EX if args.update else fcntl.LOCK_SH
        try:
            fcntl.flock(lock, lock_mode | fcntl.LOCK_NB)
        except BlockingIOError:
            if args.update:
                sys.exit("Cannot refresh snapshots during another update or comparison")
            sys.exit("Cannot compare snapshots while an update is in progress")
        if args.update:
            check_snapshot_links()
        check_cases(args)
    finally:
        os.close(lock)


def check_cases(args):
    exe = args.exe.resolve()
    cases = [] if args.inputs_only else sorted((TESTS / "cases").glob("*.csv"))
    if not cases and not args.inputs_only:
        sys.exit("No test cases found")
    pending, changed, scores, errors = {}, [], [], []
    total = scored = agree = 0
    for case in cases:
        try:
            text = case.read_text()
            columns, keys = layout(text)
            if case.name == "ar-transfers.csv":
                invalid = (text.splitlines()[0] + "\n"
                           "21,2015,4,1,40,13000,-100,2101,2,0,0\n")
                rejection_text = run(exe, invalid, rejection=True)
                if not re.search(r"Item in error\s*:\s*22 transfers\s+-100", rejection_text):
                    raise ValueError("Expected rejection of negative transfers")
            if case.name == "ptc-magi-transfers.csv":
                check_ptc(exe, case)
            if case.name == "fed-1982-86-itemization.csv":
                check_pre87_itemization(exe, case)
            path = TESTS / "expected" / case.name
            stderr_path = path.with_suffix(".stderr")
            stderr = stderr_path.read_text() if stderr_path.exists() else None
            result = execute(exe, text, keys, allow_stderr=stderr is not None)
            if stderr is not None and result.stderr != stderr:
                if not args.update:
                    raise ValueError(f"stderr differs from {stderr_path.name}: {result.stderr!r}")
                changed.append(f"{stderr_path.name}: {stderr!r} -> {result.stderr!r}")
                pending[stderr_path] = result.stderr
            out = result.stdout
            new = validated(out, columns, keys)
            if case.name == "fed-pre87-amt-eic-opt49.csv":
                check_pre87_rates(exe, case, by_taxsimid(new))
            if case.name == "fed-eitc-rate-component.csv":
                check_eitc_rate_components(exe, case, by_taxsimid(new))
            if case.name == "child-eitc-dep-229-189.csv":
                check_child_eitc_dependents(exe, case, by_taxsimid(new))
            if case.name == "la-or-actc-ia-247.csv":
                check_la_or_actc_ia(exe, case, by_taxsimid(new))
            if case.name == "ca-deduction-order.csv":
                check_ca_deductions(by_taxsimid(new))
            if case.name == "ca-270-credits-thresholds.csv":
                check_ca_credits_thresholds(by_taxsimid(new))
            if case.name == "ca-schedule-p.csv":
                check_ca_schedule_p(by_taxsimid(new))
            if case.name == "ca-business-loss.csv":
                check_ca_business_loss(by_taxsimid(new))
            if case.name == "ca-survivor-worksheet.csv":
                check_ca_worksheet(by_taxsimid(new))
            digest_path = path.with_suffix(".csv.sha256")
            if digest_path.exists():
                if path.exists():
                    raise ValueError("found both CSV and digest snapshots")
                digest = snapshot_digest(new)
                if digest != digest_path.read_text().strip():
                    changed.append(f"{case.name}: output SHA-256 changed to {digest}")
                    pending[digest_path] = digest + "\n"
            else:
                diff = list(differences(path, new))
                if diff:
                    changed.extend(diff)
                    pending[path] = out
            total += len(new)
            pe = TESTS / "pe" / case.name
            if pe.exists():
                n, count = score(pe, new)
                agree += n
                scored += count
                scores.append(f"{case.name}: {n}/{count} rows agree with PolicyEngine, "
                              f"{len(new) - count} unscored")
        except (OSError, ValueError, csv.Error, LookupError) as err:
            errors.append(f"{case.name}: {err}")

    for check in INPUT_CHECKS + (() if args.inputs_only else TAX_CHECKS):
        try:
            check(exe)
        except (OSError, ValueError, csv.Error, LookupError) as err:
            errors.append(f"{check.__name__}: {err}")
    if errors:
        # Limit this diagnostic to validated cases. Reserve TOTAL for a full run.
        if scored:
            print("Partial results for validated rows only: "
                  f"{agree}/{scored} agree with PolicyEngine, {total - scored} unscored",
                  file=sys.stderr)
        if changed:
            print("Output changed from tests/expected:")
            print("\n".join(changed), flush=True)
        sys.exit("\n".join(errors))
    if args.inputs_only:
        return
    for line in scores:
        print(line)
    print(f"TOTAL: {agree}/{scored} rows agree with PolicyEngine, "
          f"{scored - agree} disagree, {total - scored} unscored")
    if not changed:
        print("Output matches tests/expected.")
        return
    print("\nOutput changed from tests/expected:")
    print("\n".join(changed), flush=True)
    if not args.update:
        sys.exit(1)
    update_snapshots(pending)
    print(f"Updated {len(pending)} snapshots.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, csv.Error) as err:
        sys.exit(str(err))
