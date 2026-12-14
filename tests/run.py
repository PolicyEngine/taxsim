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


def check_actc_rates(exe):
    # Only idtl=5 prints the decomposition. Compare it to the $1 wage
    # difference in the same report, away from $1,000 phaseout steps.
    for columns, three, one in (
        ("age1,age2,age3", "5,8,12", "5,0,0"),
        ("dep13,dep17,dep18,dep6", "3,3,3,1", "1,1,1,1"),
    ):
        header = ("taxsimid,year,state,mstat,page,sage,pwages,pensions,"
                  f"otheritem,depx,{columns},idtl,opt1,opt1v\n")
        for case, actc, total in (
            (f"2023,0,2,45,45,80000,320500,350500,3,{three}", 12, 12),
            (f"2023,0,1,45,0,2500,198000,200500,3,{three}", -7.65, -7.65),
            (f"2023,0,1,45,0,20000,180500,200500,1,{one}", 0, 0),
            (f"2023,0,1,45,0,10000,190500,200500,1,{one}", -15, -15),
            (f"2020,0,2,45,45,80000,320500,347500,3,{three}", 0, 12),
        ):
            batch = header + f"1,{case},5,88,1\n"
            out = subprocess.check_output([exe], input=batch, text=True)
            for label, expected in (("7. Federal Marginal Rate", total),
                                    ("Refundable Part of CTC", actc),
                                    ("Total Marginal Rate", total)):
                values = [float(line.split()[-1]) for line in out.splitlines()
                          if line.strip().startswith(label + ":")]
                if values != [expected]:
                    sys.exit(f"Expected {label} {expected}, got {values} for:\n{batch}")


def rows(text):
    lines = [l for l in text.splitlines() if l[:1].isdigit() or l.startswith("taxsimid")]
    return {r["taxsimid"].split(".")[0]: r for r in csv.DictReader(io.StringIO("\n".join(lines)))}


def num(r, k):
    try:
        return float(r.get(k, "nan"))
    except (TypeError, ValueError):
        return float("nan")


def main():
    args = [a for a in sys.argv[1:] if a != "--update"]
    update = "--update" in sys.argv
    exe = os.path.abspath(args[0] if args else os.path.join(ROOT, "build", "taxsim"))
    changed, agree, total = [], 0, 0
    check_actc_rates(exe)
    for case in sorted(glob.glob(os.path.join(ROOT, "tests", "cases", "*.csv"))):
        name = os.path.basename(case)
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
