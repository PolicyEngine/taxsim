# Can the checks pass when the program or the check is broken?
export FC=gfortran FFLAGS='-O0 -w -static'; R=$PWD
echo "## what gfortran fills"; gfortran --version | head -1; gfortran -O0 -w -fdefault-real-8 -fdefault-double-8 -finit-real=inf -finit-integer=77777 -finit-logical=true dev/fill.f -o /tmp/fill && /tmp/fill
sh tools/build.sh build/taxsim; mkdir -p /tmp/x
mk() { printf '%s\n' "$2" > /tmp/x/$1; chmod +x /tmp/x/$1; }
mk empty '#!/bin/sh
exit 0'
mk header '#!/bin/sh
echo taxsimid,year,state,fiitax,siitax'
mk crash '#!/bin/sh
kill -SEGV $$'
mk constant '#!/usr/bin/env python3
import sys
h = sys.stdin.readline().strip().split(",")
for x in sys.stdin:
    c = x.strip().split(",")
    for s in range(51 if c[h.index("state")] == "-1" else 1): print(c[0] + ".,2000,0,1.00,1.00")'
mk noheader "#!/bin/sh
$R/build/taxsim | grep -v taxsimid"
mk stops "#!/bin/sh
head -c 200000 | $R/build/taxsim"
for x in empty header crash constant noheader stops; do for p in files settings; do
  timeout 1500 python3 tests/row_order.py /tmp/x/$x --rounds 1 --part $p > out/break-$x-$p.txt 2>&1; echo "## $x $p: exit $?"; tail -2 out/break-$x-$p.txt | cut -c1-200; done; done
echo "## no such program"; python3 tests/row_order.py /tmp/x/none --part settings 2>&1 | tail -1; 
echo "## old program: the source changes after the build"
sed -i 's/^      ecred=0\.$//' src/36oh.for; git diff --stat; python3 tests/unset_values.py --rounds 1 > out/stale.txt 2>&1; echo "unset without a new build: exit $?"; tail -1 out/stale.txt
sh tools/build.sh build/taxsim; python3 tests/unset_values.py --rounds 1 > out/fresh.txt 2>&1; echo "unset after a build: exit $?"; git checkout -q src
echo "## other number of processors"; sh tools/build.sh build/taxsim
for j in 1 3 16; do python3 tests/row_order.py build/taxsim --rounds 1 --part files --jobs $j > out/jobs$j.txt 2>&1; echo "jobs $j exit $?"; grep -vE seconds out/jobs$j.txt | sha256sum; done
echo "## under load"; for i in $(seq 12); do timeout 900 sh -c 'while :; do :; done' & done
time python3 tests/row_order.py build/taxsim --rounds 4 --part files > out/load.txt 2>&1; echo "loaded exit $?"; grep seconds out/load.txt; time python3 tests/unset_values.py --rounds 3 > out/loadu.txt 2>&1; echo "loaded unset exit $?"; tail -2 out/loadu.txt
