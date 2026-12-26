"""The smallest changes, together: one more kind of header, missing counts filled so that REFUSED is empty, header and other lines and NaN checked."""
import re, sys
from pathlib import Path
d = Path(sys.argv[1]); p = d / 'tests/row_order.py'; s = p.read_text()
def one(a, b):
    global s; assert s.count(a) == 1, a; s = s.replace(a, b)
one('HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE}', 'HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE,\n           "few": [x for x in BASE if x not in ("pui", "sui")] + ["dep13"]}')
one('                    kind = rng.choice(("ages",) * 4 + ("counts", "depx"))', '                    kind = rng.choice(("ages",) * 3 + ("few", "counts", "depx"))')
one('                    elif kind == "counts":', '                    elif kind in ("counts", "few"):\n                        if kind == "few":\n                            row["ui"] = round(row.get("ui", 0) + row.pop("pui") + row.pop("sui"), 2)')
s = re.sub(r'REFUSED = \{\n.*?\n\}\n', 'REFUSED = {}\n', s, flags=re.S)
one('            row = dict(zip(header, (cell.strip() for cell in cells)))\n', '''            row = dict(zip(header, (cell.strip() for cell in cells)))
            if kind == "counts":
                have = {n: float(row[n] or 0) for n in COUNTS if n in header}
                for i, n in enumerate(COUNTS):
                    if n not in have:
                        low = max([have[x] for x in COUNTS[:i] if x in have], default=0)
                        high = [have[x] for x in COUNTS[i + 1:] if x in have][:1]
                        row[n] = float(row["depx"] or 0) if n == "dep18" else min([low, *high])
''')
one('def listed(result):\n    """(taxsimid, the rest of the line) for each line of output."""\n', '''def listed(result):
    """(taxsimid, the rest of the line) for each line of output."""
    lines = result.stdout.decode(errors="replace").splitlines()
    if result.returncode == 0 and not any("NBER TAXSIM" in x for x in lines):
        head = "taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar,tfica,"
        for x in lines[1:]:
            if not re.fullmatch(r" *[0-9]+\\.,[-0-9., ]*", x):
                raise SystemExit("OTHER TEXT: " + x[:200])
        if lines and not lines[0].startswith(head):
            raise SystemExit("HEADER: " + lines[0][:200])
''')
p.write_text(s)
