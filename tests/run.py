#!/usr/bin/env python3
"""Run every test case through a TAXSIM build.

Usage: python3 tests/run.py [path/to/taxsim]   (default build/taxsim)

For each tests/cases/<name>.csv it:
  1. compares the output with tests/expected/<name>.csv (the snapshot of the
     current build). Any change in any column fails the run, so an edit cannot
     change results without the change being visible.
  2. reports how many rows agree with PolicyEngine (tests/pe/<name>.csv) on
     fiitax and siitax within $1. This is the scoreboard for fixes; it never
     fails the run, because PolicyEngine is a comparison, not ground truth.

After an intended change, refresh the snapshot with --update and commit the
new tests/expected files together with the source change.
"""
import csv, glob, io, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rows(text):
    lines = [l for l in text.splitlines() if l[:1].isdigit() or l.startswith("taxsimid")]
    return {r["taxsimid"].split(".")[0]: r for r in csv.DictReader(io.StringIO("\n".join(lines)))}


def num(r, k):
    try:
        return float(r.get(k, "nan"))
    except (TypeError, ValueError):
        return float("nan")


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
            result = subprocess.run([exe], input=batch, capture_output=True, text=True)
            if (
                result.returncode != 1
                or "State tax calculator available 1977+ only" not in result.stdout
                or set(rows(result.stdout)) != ({"1"} if previous else set())
            ):
                sys.exit(f"Expected a pre-1977 state rejection for:\n{batch}"
                         f"{result.stdout}{result.stderr}")


def check_verbose(exe):
    # idtl=5 ends the run and prints a report instead of a CSV row.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr\n"
    michigan = "1,2021,23,1,40,0,2,56\n"
    for mstat in (0, 1):
        request = f"2,2024,5,{mstat},40,90000,5,0\n"
        alone = subprocess.check_output([exe], input=header + request, text=True)
        after = subprocess.check_output([exe], input=header + michigan + request, text=True)
        if "Basic Output" not in alone or not after.endswith(alone):
            sys.exit(f"Verbose report changed after Michigan for {request}")


def check_ptc(exe, case):
    """The CSV omits the federal PTC and the total marginal rate shown by idtl=5."""
    with open(case) as f:
        records = list(csv.DictReader(f))
    # taxsim.for dumps the base result (comnew) to stdout for IDs below -1.
    # Stay above -2 to avoid tcalc2.for's separate unit 90 file.
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=records[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(dict(r, taxsimid="-1.5") for r in records)
    out = subprocess.run([exe], input=buf.getvalue(), capture_output=True,
                         text=True, check=True).stdout
    # taxsim.for prints one block per marginal-rate pass (isgn=0 is the
    # base pass, isgn=1 adds the rate difference); keep the base pass.
    results = []
    for block in out.split("isgn=")[1:]:
        head, _, rest = block.partition("comnew=")
        if int(head.split()[0]) == 0:
            results.append(rest.split())
    if len(results) != len(records):
        sys.exit(f"Expected {len(records)} PTC diagnostics, got {len(results)}")

    # Each trio adds the same amount as transfers or as Social Security.
    # CSV leaves the premium d(222) at zero, so compare changes in the
    # /newshr/ values from law87 and law24 for otherwise identical filers.
    for i in range(0, len(records), 3):
        for slot, label in [(191, "ptcr"), (193, "rptcr"), (72, "total marginal rate")]:
            base, transfers, gssi = (float(r[slot - 1]) for r in results[i:i + 3])
            if transfers != base or gssi == base:
                ids = ", ".join(r["taxsimid"] for r in records[i:i + 3])
                sys.exit(f"PTC rows {ids} {label} should change only for Social Security "
                         f"(base {base}, transfers {transfers}, Social Security {gssi})")


def main():
    args = [a for a in sys.argv[1:] if a != "--update"]
    update = "--update" in sys.argv
    exe = os.path.abspath(args[0] if args else os.path.join(ROOT, "build", "taxsim"))
    check_state_year(exe)
    check_verbose(exe)
    changed, agree, total = [], 0, 0
    for case in sorted(glob.glob(os.path.join(ROOT, "tests", "cases", "*.csv"))):
        name = os.path.basename(case)
        if name == "ptc-magi-transfers.csv":
            check_ptc(exe, case)
        out = subprocess.run([exe], stdin=open(case), capture_output=True, text=True).stdout
        exp_path = os.path.join(ROOT, "tests", "expected", name)
        if update:
            open(exp_path, "w").write(out)
        new, old = rows(out), rows(open(exp_path).read())
        for t in sorted(set(new) | set(old), key=lambda x: int(x)):
            a, b = old.get(t, {}), new.get(t, {})
            diff = [k for k in set(a) | set(b) if not k.startswith("cd20") and a.get(k) != b.get(k)]
            if diff:
                changed.append(f"{name} row {t}: " + ", ".join(
                    f"{k} {a.get(k)} -> {b.get(k)}" for k in sorted(diff)))
        pe_path = os.path.join(ROOT, "tests", "pe", name)
        if os.path.exists(pe_path):
            pe = rows(open(pe_path).read())
            n = sum(1 for t in new if t in pe and all(
                abs(num(new[t], k) - num(pe[t], k)) < 1 for k in ("fiitax", "siitax")))
            total += len(new)
            agree += n
            print(f"{name}: {n}/{len(new)} rows agree with PolicyEngine")
    print(f"TOTAL: {agree}/{total} rows agree with PolicyEngine")
    if changed:
        print("\nOutput changed from tests/expected:")
        print("\n".join(changed))
        sys.exit(0 if update else 1)
    print("Output matches tests/expected.")


if __name__ == "__main__":
    main()
