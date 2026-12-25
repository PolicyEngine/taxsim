#!/usr/bin/env python3
"""Compare two TAXSIM builds on the PolicyEngine CPS census, against PolicyEngine.

Usage: python3 tools/census_check.py OLD_EXE NEW_EXE [--states NY,AL] [--years 2021,2022] [--show N]

Needs the census batches (CENSUS_BATCHES, default
~/taxsim-discrepancy-audit/rerun-20261011/batches, files YYYY-SS-NNN.json) and the
PolicyEngine output (CENSUS_PE, default ~/taxsim-discrepancy-audit/delta/LATEST/batches,
files YYYY-SS-NNN.pe.csv). These stay outside the repository.

Prints, for fiitax and siitax: records changed, moved toward / away from
PolicyEngine, and agreement (|diff| < $1) before and after. Lists the records
that moved away. Fail if either build fails, records are missing, no records
were compared, or any record moved away.
"""
import argparse, collections, csv, glob, io, json, os, subprocess, sys
from decimal import Decimal

from taxsim_csv import (decimal_number, duplicate_columns, integer, layout, resolved_state,
                        rows, wrong_width)

H = os.path.expanduser("~")
BATCHES = os.environ.get("CENSUS_BATCHES", f"{H}/taxsim-discrepancy-audit/rerun-20261011/batches")
# Compare every batch with the same release, even if LATEST moves mid-run.
PE = os.path.realpath(os.environ.get("CENSUS_PE", f"{H}/taxsim-discrepancy-audit/delta/LATEST/batches"))


def by_id(records, label):
    result = {}
    for row in records:
        raw = row.get("taxsimid")
        try:
            t = integer(raw)
        except ValueError:
            raise ValueError(f"{label}: invalid taxsimid {raw!r}") from None
        if t in result:
            raise ValueError(f"{label}: duplicate taxsimid {t}")
        result[t] = row
    return result


def csv_rows(source, label):
    reader = csv.DictReader(source, strict=True)
    if duplicate_columns(reader.fieldnames):
        raise ValueError(f"{label}: duplicate CSV columns")
    for row in reader:
        if wrong_width(row):
            raise ValueError(f"{label}: wrong column count on line {reader.line_num}")
        yield row


def run(exe, label, text, columns):
    result = subprocess.run([exe], input=text, capture_output=True, text=True, timeout=60)
    if result.returncode or result.stderr:
        raise ValueError(f"{label} build ({exe}) exited {result.returncode}, "
                         f"stderr: {result.stderr.strip() or repr(result.stderr)}")
    try:
        output = list(rows(result.stdout, columns))
    except (ValueError, csv.Error) as err:
        raise ValueError(f"{label}: {err}") from None
    return by_id(output, label)


def batch(path, stem, old, new):
    with open(path) as source:
        records = json.load(source)
    if not isinstance(records, list) or not records:
        raise ValueError("expected a nonempty input batch")
    inputs = []
    for pos, record in enumerate(records, 1):
        if not isinstance(record, dict) or not isinstance(record.get("input"), dict):
            raise ValueError(f"input row {pos}: missing or invalid input object")
        inputs.append(record["input"])
    # Establish the expected returns before CSV comment filtering can hide a row.
    expected = {}
    for t, row in by_id(inputs, "input").items():
        year = integer(row.get("year"))
        expected[t] = {"year": year, "state": resolved_state(row, year)}

    buf = io.StringIO()
    writer = csv.DictWriter(buf, inputs[0].keys())
    writer.writeheader()
    writer.writerows(inputs)
    text = buf.getvalue()
    columns, keys = layout(text)
    if list(keys.values()) != [(t, r["year"], r["state"]) for t, r in expected.items()]:
        raise ValueError("input identities changed during CSV conversion")

    before = run(old, "old", text, columns)
    after = run(new, "new", text, columns)
    with open(os.path.join(PE, stem + ".pe.csv")) as reference:
        pe = by_id(csv_rows(reference, "PolicyEngine"), "PolicyEngine")

    problems = []
    for label, records in (("old", before), ("new", after), ("PolicyEngine", pe)):
        missing = expected.keys() - records.keys()
        extra = records.keys() - expected.keys()
        if missing:
            problems.append(f"{label} missing IDs {sorted(missing)}")
        if extra:
            problems.append(f"{label} unexpected IDs {sorted(extra)}")
        if not missing and not extra:
            for pos, (wanted, got) in enumerate(zip(expected, records), 1):
                if wanted != got:
                    problems.append(f"{label} row {pos}: expected taxsimid {wanted}, got {got}")
                    break
        for t in expected.keys() & records.keys():
            row = records[t]
            # Some references contain only taxsimid and the two taxes.
            for field, target in expected[t].items():
                if field not in row and label == "PolicyEngine":
                    continue
                try:
                    actual = integer(row[field])
                except ValueError:
                    problems.append(f"{label} id {t} invalid {field}")
                    continue
                if actual != target:
                    problems.append(f"{label} id {t} expected {field} {target}, got {actual}")
    for t, row in pe.items():
        for field in ("fiitax", "siitax"):
            try:
                decimal_number(row.get(field))
            except ValueError:
                problems.append(f"PolicyEngine id {t} invalid {field}")
    if problems:
        raise ValueError(", ".join(problems))
    return before, after, pe


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("old"); ap.add_argument("new")
    ap.add_argument("--states", default=""); ap.add_argument("--years", default="")
    ap.add_argument("--show", type=int, default=20)
    a = ap.parse_args()
    states = {s.strip().upper() for s in a.states.split(",") if s.strip()}
    years = {y.strip() for y in a.years.split(",") if y.strip()}
    st = collections.Counter(); away = []; changed_cols = collections.Counter()
    for p in sorted(glob.glob(os.path.join(BATCHES, "20??-??-???.json"))):
        stem = os.path.basename(p)[:-5]; y, s = stem[:4], stem[5:7]
        if (states and s not in states) or (years and y not in years):
            continue
        try:
            o, n, pe = batch(p, stem, a.old, a.new)
        except (OSError, csv.Error, ValueError, KeyError, subprocess.TimeoutExpired) as err:
            sys.exit(f"{stem}: {err}")
        for t in o:
            st["records"] += 1
            for k in o[t]:
                if o[t][k] != n[t][k]:
                    changed_cols[k] += 1
            for side in ("fiitax", "siitax"):
                x, z, c = Decimal(o[t][side]), Decimal(n[t][side]), Decimal(pe[t][side])
                st[side + " agree before"] += abs(x - c) < 1
                st[side + " agree after"] += abs(z - c) < 1
                if abs(x - z) > Decimal("0.05"):
                    st[side + " changed"] += 1
                    if abs(z - c) < abs(x - c):
                        st[side + " toward"] += 1
                    else:
                        st[side + " away"] += 1
                        away.append((stem, t, side, x, z, c))
    if not st["records"]:
        sys.exit("No records compared. Check CENSUS_BATCHES and the state/year filters.")
    for k in sorted(st): print(f"{k}: {st[k]}")
    print("columns changed:", dict(changed_cols.most_common(15)))
    for r in away[: a.show]:
        print("AWAY %s id %s %s: %.2f -> %.2f (PE %.2f)" % r)
    sys.exit(1 if away else 0)


if __name__ == "__main__":
    main()
