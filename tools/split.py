#!/usr/bin/env python3
"""Split Dan Feenberg's single-file taxsim.f into src/*.for, one file per state.

Usage: python3 tools/split.py path/to/taxsim.f

Each program unit (subroutine, function, program) goes to the file that
tools/units.tsv names for it. Comment lines just above a unit travel with it.
A unit that is not in units.tsv goes to the state file named by its first two
letters when they are a state code (for example "aztax23" -> 03az.for), or to
misc.for; new assignments are appended to units.tsv so the next split is the
same. `cat src/*.for` rebuilds a program that compiles to the same output.
"""
import collections, os, re, sys

UNIT = re.compile(
    r"^\s{6}\s*(?:(?:double precision|real|integer|logical)\s+)?"
    r"(subroutine|function|program|block data)\s*(\w*)", re.I)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAP = os.path.join(ROOT, "tools", "units.tsv")
STATES = ("al ak az ar ca co ct de dc fl ga hi id il in ia ks ky la me md ma mi mn "
          "ms mo mt ne nv nh nj nm ny nc nd oh ok or pa ri sc sd tn tx ut vt va wa "
          "wv wi wy").split()
STATE_FILE = {s: f"{i + 1:02d}{s}.for" for i, s in enumerate(STATES)}


def is_code(line):
    return line[:1] not in "cC*!" and line.strip() != ""


def main(path):
    lines = open(path, errors="surrogateescape").read().split("\n")
    starts = [i for i, l in enumerate(lines) if is_code(l) and UNIT.match(l)]
    bounds = []
    for k, s in enumerate(starts):
        j, prev = s, (starts[k - 1] if k else -1)
        while j - 1 > prev and not is_code(lines[j - 1]):
            j -= 1
        bounds.append(j)
    bounds[0] = 0
    owner = dict(l.rstrip("\n").split("\t") for l in open(MAP)) if os.path.exists(MAP) else {}
    files, added = collections.defaultdict(list), []
    for k, b in enumerate(bounds):
        end = bounds[k + 1] if k + 1 < len(bounds) else len(lines)
        m = UNIT.match(lines[starts[k]])
        name = (m.group(2) or m.group(1)).lower()
        if name not in owner:
            owner[name] = STATE_FILE.get(name[:2], "misc.for") if name != "taxsim" else "taxsim.for"
            added.append(name)
        files[owner[name]].append("\n".join(lines[b:end]))
    src = os.path.join(ROOT, "src")
    for f in os.listdir(src):
        if f.endswith(".for"):
            os.remove(os.path.join(src, f))
    for f, parts in files.items():
        with open(os.path.join(src, f), "w", errors="surrogateescape") as out:
            out.write("\n".join(parts) + "\n")
    with open(MAP, "w") as out:
        for name in sorted(owner, key=lambda n: (owner[n], n)):
            out.write(f"{name}\t{owner[name]}\n")
    print(f"{len(starts)} units -> {len(files)} files; new in units.tsv: {', '.join(added) or 'none'}")


if __name__ == "__main__":
    main(sys.argv[1])
