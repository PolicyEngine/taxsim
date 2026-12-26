# Can the checks pass when the program or the check is broken?
export FC=gfortran FFLAGS='-O0 -w -static'; R=$PWD
case $1 in
one)
echo "## what gfortran fills"; gfortran --version | head -1; gfortran -O0 -w -fdefault-real-8 -fdefault-double-8 -finit-real=inf -finit-integer=77777 -finit-logical=true dev/fill.f -o /tmp/fill && /tmp/fill
sh tools/build.sh build/taxsim; mkdir -p /tmp/x
mk() { printf '%s\n' "$2" > /tmp/x/$1; chmod +x /tmp/x/$1; }
cat > /tmp/x/k.c <<'C'
#include <stdio.h>
#include <string.h>
int main(void){char h[9000],x[9000];int st=0;if(!fgets(h,9000,stdin))return 0;
 while(fgets(x,9000,stdin)){char*p=strchr(x,',');if(!p)continue;*p=0;char*q=strchr(p+1,',');int n=q&&!strncmp(q+1,"-1,",3)?51:1;for(int s=0;s<n;s++)printf("%s.,2000,0,1.00,1.00\n",x);}return 0;}
C
gcc -o /tmp/x/constant /tmp/x/k.c
cat > /tmp/x/n.c <<'C'
#include <stdio.h>
#include <string.h>
int main(void){char h[9000],x[9000];if(!fgets(h,9000,stdin))return 0;
 while(fgets(x,9000,stdin)){char*p=strchr(x,',');if(!p)continue;*p=0;char*q=strchr(p+1,',');int n=q&&!strncmp(q+1,"-1,",3)?51:1;for(int s=0;s<n;s++)printf("%s.,2000,0,NaN,NaN\n",x);}return 0;}
C
gcc -o /tmp/x/nan /tmp/x/n.c
mk empty '#!/bin/sh
exit 0'
mk header '#!/bin/sh
echo taxsimid,year,state,fiitax,siitax'
mk crash '#!/bin/sh
kill -SEGV $$'
mk noheader "#!/bin/sh
$R/build/taxsim | grep -v taxsimid"
for x in empty header crash constant nan noheader; do for p in files settings; do
  timeout 600 python3 tests/row_order.py /tmp/x/$x --rounds 1 --part $p > out/break-$x-$p.txt 2>&1; echo "## $x $p: exit $?"; grep -E "REFUSED ROWS|FAULTY|^No |rows alone,|Error" out/break-$x-$p.txt | cut -c1-160 | head -4; done; done
echo "## no such program"; python3 tests/row_order.py /tmp/x/none --part settings 2>&1 | tail -1
;;
two)
sh tools/build.sh build/taxsim
echo "## old program: the source changes after the build"
sed -i 's/^      ecred=0\. *$//' src/36oh.for; git diff --stat; python3 tests/unset_values.py --rounds 1 > out/stale.txt 2>&1; echo "unset without a new build: exit $?"; tail -1 out/stale.txt
sh tools/build.sh build/taxsim; python3 tests/unset_values.py --rounds 1 > out/fresh.txt 2>&1; echo "unset after a build: exit $?"; git checkout -q src
echo "## other number of processors"; sh tools/build.sh build/taxsim
for j in 1 3 16; do python3 tests/row_order.py build/taxsim --rounds 1 --part files --jobs $j > out/jobs$j.txt 2>&1; echo "jobs $j exit $?"; grep -vE seconds out/jobs$j.txt | sha256sum; done
;;
three)
sh tools/build.sh build/taxsim
echo "## under load"; for i in $(seq 12); do timeout 900 sh -c 'while :; do :; done' & done
time python3 tests/row_order.py build/taxsim --rounds 4 --part files > out/load.txt 2>&1; echo "loaded exit $?"; grep seconds out/load.txt; time python3 tests/unset_values.py --rounds 3 > out/loadu.txt 2>&1; echo "loaded unset exit $?"; tail -2 out/loadu.txt
;;
four)
from() { python3 -c "import sys; sys.path.insert(0,'dev'); from planted import X; from pathlib import Path; X[next(k for k in X if k.startswith('$1'))][1](Path('.'))"; }
for k in p00 p18 p19 p01; do git checkout -q src tests; from $k; python3 dev/suggest.py .; sh tools/build.sh build/taxsim
for c in "row_order.py build/taxsim --rounds 4 --part files" "unset_values.py --rounds 3"; do python3 tests/$c > out/four-$k.txt 2>&1; echo "$k ${c%% *} exit $?"; grep -E '^(ROW|UNSET|REFUSED|HEADER|OTHER|FAULTY|No |[0-9]+ .*refused|[A-Za-z]*Error)' out/four-$k.txt | cut -c1-200 | head -4; done; done
;;
esac
