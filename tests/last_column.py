"""Check the name of the results' last column.

Usage: python3 tests/last_column.py EXECUTABLE RELEASE

RELEASE is what tools/build.sh was given, or none. A release names the column
after its version; any other build uses its build stamp.
"""

import csv
import io
from pathlib import Path
import re
import subprocess
import sys

exe, release = sys.argv[1:]
source = (Path(__file__).parents[1] / "src/cdates.for").read_bytes()
stamp = "cd" + re.search(rb'^ +cdatev="([0-9]{10})"', source, re.M).group(1).decode()
name = stamp if release == "none" else "taxsim_" + re.sub("[.-]", "_", release)
HEADER = "taxsimid,year,state,mstat,page,pwages,idtl\n"
SHORT = "$params ratmul=1"
# TAXSIM keeps the first 80 characters.
LONG = SHORT + ", cgmul=1" * 7


def run(params, detail):
    lines = f"{params} /\n" if params else ""
    done = subprocess.run([exe], input=f"{lines}{HEADER}1,2024,0,1,40,100000,{detail}\n",
                          text=True, capture_output=True, timeout=30)
    assert done.returncode == 0, (done.stdout, done.stderr)
    return done.stdout


for detail, width in ((0, 11), (2, 54)):
    for params in ("", SHORT, LONG):
        text = run(params, detail)
        header, row = csv.reader(io.StringIO(text), strict=True)
        assert len(header) == len(row) == width, (params, len(header), len(row))
        assert header[-1].rstrip() == name + params, (params, header[-1])
        assert row[3] == "13841.00" and row[-1] == "0", row
        assert text.splitlines()[0].endswith('"'), text.splitlines()[0][-90:]

# The detailed printout gives the build stamp's date, release or not.
banner = run("", 5).splitlines()[0]
assert f"$Version of: {stamp[2:]} " in banner, banner
print(f"last column checks passed: {name}")
