"""Check that a header stops the run if TAXSIM would ignore a named column.

Usage: python3 tests/header_width.py EXECUTABLE
"""

import subprocess
import sys

KNOWN = ["taxsimid", "year", "state", "mstat", "page", "pwages", "idtl"]
ROW = ["1", "2024", "0", "1", "40", "100000", "2"]
LIMIT = 57


def run(names, values):
    text = ",".join(names) + "\n" + ",".join(values) + "\n"
    done = subprocess.run([sys.argv[1]], input=text, text=True,
                          capture_output=True, timeout=30)
    return done.returncode, done.stdout + done.stderr


def padded(width, last, value):
    fill = width - len(KNOWN) - 1
    return KNOWN + ["dummy"] * fill + [last], ROW + ["0"] * fill + [value]


# The last slot still counts: a $30,000 gift lowers the tax.
code, full = run(*padded(LIMIT, "charprop", "30000"))
assert code == 0 and ",10453.00," in full, (code, full)

# One more column stops the run, whether TAXSIM knows its name or not.
for name in ("charprop", "charother"):
    code, out = run(*padded(LIMIT + 1, name, "30000"))
    assert code != 0 and "The header has over 57 columns" in out, (code, out)
    assert f"'{name}'" in out and "13841" not in out, out

# A name after an empty column stops the run, inside the limit or past it.
for width in (len(KNOWN) + 1, LIMIT):
    names, values = padded(width, "", "")
    code, out = run(names + ["charprop"], values + ["30000"])
    assert code != 0 and f"Column {width} has no name" in out, (code, out)
    assert "'charprop' would be ignored" in out and "13841" not in out, out
names, values = padded(LIMIT, "dummy", "0")
code, out = run(names + ["", "charprop"], values + ["", "30000"])
assert code != 0 and "'charprop' would be ignored" in out, (code, out)

# So does a header longer than the program can hold.
names, values = padded(LIMIT + 1, "charprop", "30000")
names = [name.ljust(17) for name in names[:-1]] + names[-1:]
code, out = run(names, values)
assert code != 0 and "The header is over 1024" in out, (code, out)

# However far out the name is.
far = [""] * 20000
code, out = run(KNOWN + far + ["charprop"], ROW + far + ["30000"])
assert code != 0 and "The header is over 1024" in out, (code, out)

# A UTF-8 byte-order mark doesn't hide an empty first column.
code, out = run(["\ufeff"] + KNOWN, [""] + ROW)
assert code != 0 and "Column 1 has no name" in out, (code, out)
code, out = run(["\ufeff" + KNOWN[0]] + KNOWN[1:], ROW)
assert code == 0 and ",13841.00," in out, (code, out)

# Padding alone doesn't stop the run: the gift in column 57 still counts.
names, values = padded(LIMIT, "charprop", "30000")
code, out = run(names + ["".ljust(17)] * 60, values)
assert code == 0 and ",10453.00," in out, (code, out)

# Trailing empty names, as spreadsheets write them, are still ignored.
code, out = run(KNOWN + [""] * 60, ROW + [""] * 60)
assert code == 0 and ",13841.00," in out, (code, out)
print("header width: 12 checks passed")
