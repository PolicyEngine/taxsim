#!/usr/bin/env python3
"""Check TAXSIM output against tests/expected and report PolicyEngine agreement.

Usage: python3 tests/run.py [path/to/taxsim] [--update]

Only validated runs can refresh snapshots. PolicyEngine is advisory: count rows
within $1 on both fiitax and siitax, and report missing comparisons separately.
"""
import argparse
import csv
import io
import math
import re
import subprocess
import sys
from collections import defaultdict, deque
from itertools import zip_longest
from pathlib import Path
from tempfile import TemporaryDirectory

TESTS = Path(__file__).resolve().parent
TIMEOUT = 60

# src/out.for appends a compile-date column to either of these headers.
BASIC = "taxsimid year state fiitax siitax fica frate srate ficar tfica".split()
DETAIL = BASIC + [f"v{i}" for i in range(10, 42)] + (
    "staxbc srebate senergy sctc sptcr samt qbid niit addmed cares actc".split()
)
# SOI state codes follow FIPS order, omitting the gaps (src/staten.for).
FIPS = [i for i in range(57) if i not in (3, 7, 14, 43, 52)]


def integer(value):
    # TAXSIM formats identifiers as e.g. "6846.". Don't truncate fractions.
    if not value or not re.fullmatch(r"[+-]?\d+(?:\.0*)?", value.strip()):
        raise ValueError(f"expected integer, got {value!r}")
    return int(value.split(".")[0])


def identity(row):
    return tuple(integer(row[k]) for k in ("taxsimid", "year", "state"))


def layout(text):
    """Map each (input position, emitted state) to its required CSV identity."""
    keys = {}
    columns = None
    for pos, row in enumerate(csv.DictReader(io.StringIO(text), strict=True), 1):
        detail = integer(row.get("idtl") or "0")
        fields = {0: BASIC, 2: DETAIL}.get(detail)
        if fields is None or (columns and fields != columns):
            raise ValueError(f"input row {pos}: unsupported or mixed idtl {detail}")
        columns = fields
        state = integer(row.get("state") or "0")
        fips = integer(row.get("statefip") or "0")
        # FIPS codes 1-56 name a state (56 is Wyoming, state 51); gaps and
        # codes above 56 name none.
        if not state and fips in FIPS:
            state = FIPS.index(fips)
        tid, year = integer(row["taxsimid"]), integer(row["year"])
        states = range(1, 52) if state == -1 else (state,)
        for emitted in states:
            keys[pos, emitted] = (tid, year, emitted)
    if not keys:
        raise ValueError("no input rows")
    return columns, keys


def label(position, expected):
    tid, year, state = expected
    return f"row {position} (taxsimid {tid}, year {year}, state {state})"


def run(exe, text, keys=None, *, rejection=False):
    try:
        result = subprocess.run([exe], input=text, capture_output=True, text=True,
                                timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        raise ValueError(f"timed out after {TIMEOUT}s") from None
    status = 1 if rejection else 0
    # gfortran writes STOP 1 for the deliberate pre-1977 rejection.
    expected_stop = rejection and result.stderr.strip() == "STOP 1"
    if result.returncode != status or (result.stderr and not expected_stop):
        where = ""
        if keys:
            # The first missing output identifies the input that stopped a batch.
            done = max(0, len(result.stdout.splitlines()) - 1)
            if done < len(keys):
                key = list(keys)[done]
                where = label(key[0], keys[key]) + ": "
        raise ValueError(f"{where}exit status {result.returncode}, "
                         f"stderr: {result.stderr.strip() or '(empty)'}")
    return result.stdout


def rows(text, columns=None):
    reader = csv.reader(io.StringIO(text), strict=True)
    header = next(reader, [])
    if (header[:-1] not in (BASIC, DETAIL)
            or not re.fullmatch(r"cd20\d{8}", header[-1])
            or (columns and header[:-1] != columns)):
        raise ValueError(f"missing or unexpected TAXSIM header: {header}")
    for n, values in enumerate(reader, 1):
        if len(values) != len(header):
            raise ValueError(f"output row {n}: expected {len(header)} columns, got {len(values)}")
        for field, value in zip(header, values):
            try:
                valid = math.isfinite(float(value))
            except ValueError:
                valid = False
            if not valid:
                raise ValueError(f"output row {n}: invalid {field} {value!r}")
        # Ignore the build stamp when comparing snapshots.
        yield dict(zip(header[:-1], values))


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


def check_state_year(exe):
    # Rejections have no CSV row to snapshot. Check them both as the first
    # request and after a successful Michigan calculation.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,statefip,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,0,0,0\n"
    for request in (
        "2,1976,5,0,40,90000,2,0,0,0",
        "2,1976,-1,0,40,90000,2,0,0,0",
        "2,1976,0,0,40,90000,2,6,0,0",
        "2,1976,5,1,40,90000,2,0,51,4",
        "2,1976,5,1,40,90000,2,0,91,0.5",
        "2,1976,5,1,40,90000,2,0,0,0",
    ):
        for previous in ("", michigan):
            batch = header + previous + request + "\n"
            out = run(exe, batch, rejection=True)
            prefix, message, rest = out.partition("State tax calculator available 1977+ only")
            if not message or any(not line.lstrip().startswith("TAXSIM:")
                                  for line in rest.splitlines() if line.strip()):
                raise ValueError(f"Expected a pre-1977 state rejection for:\n{batch}{out}")
            data = prefix.removesuffix("TAXSIM: ").rstrip()
            if previous:
                validated(data, *layout(header + previous))
            elif data:
                raise ValueError(f"Unexpected output before rejection: {data}")


def check_verbose(exe):
    # idtl=5 ends the run and prints a report instead of a CSV row.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr\n"
    michigan = "1,2021,23,1,40,0,2,56\n"
    for mstat in (0, 1):
        request = f"2,2024,5,{mstat},40,90000,5,0\n"
        alone = run(exe, header + request)
        after = run(exe, header + michigan + request)
        if "Basic Output" not in alone or not after.endswith(alone):
            raise ValueError(f"Verbose report changed after Michigan for {request}")
        validated(after.removesuffix(alone), *layout(header + michigan))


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


def score(path, new):
    # A PE row can score only one occurrence, even if the inputs repeat an ID.
    pe = defaultdict(deque)
    with path.open() as source:
        for row in csv.DictReader(source):
            try:
                pe[identity(row)].append(row)
            except (KeyError, ValueError):
                continue  # An unidentifiable reference cannot score an input.
    agree = scored = 0
    for row in new.values():
        matches = pe[identity(row)]
        if not matches:
            continue
        ref = matches.popleft()
        try:
            errors = [abs(float(row[k]) - float(ref[k])) for k in ("fiitax", "siitax")]
        except (KeyError, TypeError, ValueError):
            continue
        if not all(map(math.isfinite, errors)):
            continue
        scored += 1
        agree += max(errors) < 1
    return agree, scored


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", nargs="?", type=Path, default=TESTS.parent / "build/taxsim")
    parser.add_argument("--update", action="store_true")
    args = parser.parse_args()
    exe = args.exe.resolve()
    cases = sorted((TESTS / "cases").glob("*.csv"))
    if not cases:
        sys.exit("No test cases found")
    pending, changed, scores, errors = {}, [], [], []
    total = scored = agree = 0
    for case in cases:
        try:
            text = case.read_text()
            columns, keys = layout(text)
            out = run(exe, text, keys)
            new = validated(out, columns, keys)
            path = TESTS / "expected" / case.name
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
        except (OSError, ValueError, csv.Error, KeyError) as err:
            errors.append(f"{case.name}: {err}")

    for check in (check_state_year, check_verbose):
        try:
            check(exe)
        except (OSError, ValueError, csv.Error) as err:
            errors.append(f"{check.__name__}: {err}")
    if errors:
        # Show every failure at once, and never refresh a snapshot after one.
        if changed:
            print("Output changed from tests/expected:")
            print("\n".join(changed), flush=True)
        sys.exit("\n".join(errors))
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
    # Finish writing every replacement before swapping any snapshot into place.
    expected = TESTS / "expected"
    expected.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=expected) as tmp:
        for path, out in pending.items():
            (Path(tmp) / path.name).write_text(out)
        for path in pending:
            (Path(tmp) / path.name).replace(path)
    print(f"Updated {len(pending)} snapshots.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, csv.Error) as err:
        sys.exit(str(err))
