"""Check that a header with more columns than TAXSIM holds stops the run.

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

# Trailing empty names, as spreadsheets write them, are still ignored.
code, out = run(KNOWN + [""] * 60, ROW + [""] * 60)
assert code == 0 and ",13841.00," in out, (code, out)
print("header width: 4 checks passed")
