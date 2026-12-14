"""Run each CSV row in a fresh bounds-checked TAXSIM process."""

import csv
import json
from pathlib import Path
import subprocess
import sys

TESTS = Path(__file__).resolve().parent
TIMEOUT = 60


def main(exe):
    known = json.loads((TESTS / "bounds-known.json").read_text())
    expected = {}
    for issue, group in known.items():
        for name, ids in group["taxsimids"].items():
            for row_id in ids:
                key = (name, str(row_id))
                if key in expected:
                    print(f"Duplicate exception for {name} taxsimid {row_id} "
                          f"({expected[key][0]} and {issue}).")
                    return 1
                expected[key] = (issue, group["error"])

    total = matched = failures = 0
    for case in sorted((TESTS / "cases").glob("*.csv")):
        with case.open() as f:
            header = f.readline()
            id_column = next(csv.reader([header])).index("taxsimid")
            for row in f:
                if not row.strip() or row.startswith("#"):
                    continue
                row_id = next(csv.reader([row]))[id_column]
                label = f"{case.name} taxsimid {row_id}"
                total += 1
                try:
                    result = subprocess.run(
                        [exe], input=header + row, capture_output=True,
                        text=True, timeout=TIMEOUT,
                    )
                except subprocess.TimeoutExpired:
                    expected.pop((case.name, row_id), None)
                    print(f"{label} did not finish in {TIMEOUT} seconds")
                    failures += 1
                    continue
                exception = expected.pop((case.name, row_id), None)
                errors = [line for line in result.stderr.splitlines()
                          if "Fortran runtime error:" in line]
                if exception:
                    issue, error = exception
                    if result.returncode == 2 and errors == [error]:
                        matched += 1
                        continue
                if result.returncode or errors:
                    print(f"{label} exited with {result.returncode}")
                    print(result.stderr or result.stdout)
                    failures += 1
                elif exception:
                    print(f"{label} passed. Remove it from bounds-known.json ({issue}).")
                    failures += 1

    for (name, row_id), (issue, _) in expected.items():
        print(f"{name} taxsimid {row_id} is missing. Update bounds-known.json ({issue}).")
    print(f"Checked {total} rows, {matched} known failures, {failures} unexpected results, "
          f"{len(expected)} missing rows.")
    return 1 if not total or failures or expected else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else TESTS.parent / "build/bounds"))
