#!/usr/bin/env python3
"""Compare two TAXSIM builds on the PolicyEngine CPS census, against PolicyEngine.

Usage: python3 tools/census_check.py OLD_EXE NEW_EXE [--states NY,AL] [--years 2021,2022] [--show N]

Needs the census batches (CENSUS_BATCHES, default
~/taxsim-discrepancy-audit/rerun-20261011/batches, files YYYY-SS-NNN.json) and the
PolicyEngine output (CENSUS_PE, default ~/taxsim-discrepancy-audit/delta/LATEST/batches,
files YYYY-SS-NNN.pe.csv). These stay outside the repository.

Prints, for fiitax and siitax: records changed, moved toward / away from
PolicyEngine, and agreement (|diff| < $1) before and after. Lists the records
that moved away. Exit status 1 if any record moved away.
"""
import argparse, collections, csv, glob, io, json, os, subprocess, sys

H = os.path.expanduser("~")
BATCHES = os.environ.get("CENSUS_BATCHES", f"{H}/taxsim-discrepancy-audit/rerun-20261011/batches")
PE = os.environ.get("CENSUS_PE", os.path.realpath(f"{H}/taxsim-discrepancy-audit/delta/LATEST") + "/batches")


def rows(text):
    lines = [l for l in text.splitlines() if l[:1].isdigit() or l.startswith("taxsimid")]
    return {str(int(float(r["taxsimid"]))): r for r in csv.DictReader(io.StringIO("\n".join(lines)))}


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
        recs = json.load(open(p)); f = list(recs[0]["input"].keys())
        buf = io.StringIO(); w = csv.DictWriter(buf, f); w.writeheader()
        for r in recs: w.writerow(r["input"])
        o = rows(subprocess.run([a.old], input=buf.getvalue(), capture_output=True, text=True).stdout)
        n = rows(subprocess.run([a.new], input=buf.getvalue(), capture_output=True, text=True).stdout)
        pe = {str(int(float(q["taxsimid"]))): q for q in csv.DictReader(open(os.path.join(PE, stem + ".pe.csv")))}
        for t in o:
            st["records"] += 1
            for k in o[t]:
                if not k.startswith("cd20") and o[t][k] != n.get(t, {}).get(k):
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
    for k in sorted(st): print(f"{k}: {st[k]}")
    print("columns changed:", dict(changed_cols.most_common(15)))
    for r in away[: a.show]:
        print("AWAY %s id %s %s: %.2f -> %.2f (PE %.2f)" % r)
    sys.exit(1 if away else 0)


if __name__ == "__main__":
    main()
