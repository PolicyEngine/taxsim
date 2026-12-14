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
import argparse, collections, csv, glob, io, json, math, os, subprocess, sys
from decimal import Decimal, InvalidOperation

H = os.path.expanduser("~")
BATCHES = os.environ.get("CENSUS_BATCHES", f"{H}/taxsim-discrepancy-audit/rerun-20261011/batches")
PE = os.environ.get("CENSUS_PE", f"{H}/taxsim-discrepancy-audit/delta/LATEST/batches")


def by_id(records, label):
    result = {}
    for row in records:
        raw = row.get("taxsimid")
        try:
            number = Decimal(str(raw))
        except InvalidOperation:
            raise ValueError(f"{label}: invalid taxsimid {raw!r}") from None
        if not number.is_finite() or number != number.to_integral_value():
            raise ValueError(f"{label}: invalid taxsimid {raw!r}")
        t = int(number)
        if t in result:
            raise ValueError(f"{label}: duplicate taxsimid {t}")
        result[t] = row
    return result


def csv_rows(source, label):
    reader = csv.DictReader(source, strict=True)
    header = reader.fieldnames or []
    if len(header) != len(set(header)):
        raise ValueError(f"{label}: duplicate CSV columns")
    for row in reader:
        if None in row or None in row.values():
            raise ValueError(f"{label}: wrong column count on line {reader.line_num}")
        yield row


def run(exe, label, text):
    result = subprocess.run([exe], input=text, capture_output=True, text=True, timeout=60)
    if result.returncode or result.stderr:
        raise ValueError(f"{label} build ({exe}) exited {result.returncode}, "
                         f"stderr: {result.stderr.strip()}")
    return by_id(csv_rows(io.StringIO(result.stdout), label), label)


def batch(path, stem, old, new):
    with open(path) as source:
        inputs = [r["input"] for r in json.load(source)]
    if not inputs:
        raise ValueError("empty input batch")
    expected = by_id(inputs, "input").keys()
    buf = io.StringIO()
    writer = csv.DictWriter(buf, inputs[0].keys())
    writer.writeheader()
    writer.writerows(inputs)
    before = run(old, "old", buf.getvalue())
    after = run(new, "new", buf.getvalue())
    with open(os.path.join(PE, stem + ".pe.csv")) as reference:
        pe = by_id(csv_rows(reference, "PolicyEngine"), "PolicyEngine")

    problems = []
    for label, rows in (("old", before), ("new", after), ("PolicyEngine", pe)):
        missing = expected - rows.keys()
        extra = rows.keys() - expected
        if missing:
            problems.append(f"{label} missing IDs {sorted(missing)}")
        if extra:
            problems.append(f"{label} unexpected IDs {sorted(extra)}")
        for t, row in rows.items():
            for field in ("fiitax", "siitax"):
                try:
                    value = float(row.get(field))
                except (TypeError, ValueError):
                    value = math.nan
                if not math.isfinite(value):
                    problems.append(f"{label} id {t} invalid {field}")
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
                if not k.startswith("cd20") and o[t][k] != n[t].get(k):
                    changed_cols[k] += 1
            for side in ("fiitax", "siitax"):
                x, z, c = float(o[t][side]), float(n[t][side]), float(pe[t][side])
                st[side + " agree before"] += abs(x - c) < 1
                st[side + " agree after"] += abs(z - c) < 1
                if abs(x - z) > 0.05:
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
