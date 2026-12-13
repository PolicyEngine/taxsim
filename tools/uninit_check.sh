#!/bin/sh
# Fail if any test case, or any row of a grid over every state and year,
# gives a different result when local variables start at zero, at plus
# infinity or at minus infinity. A difference means the code reads a
# local variable before setting it, so results can change with the order
# of rows, unrelated edits or the compiler.
# Usage: tools/uninit_check.sh   (after tools/build.sh)
set -e
cd "$(dirname "$0")/.."
FC=${FC:-gfortran}
FLAGS=${FFLAGS:--O0 -w}
$FC $FLAGS -finit-local-zero build/taxsim.f -o build/taxsim-zero
$FC $FLAGS -finit-real=inf -finit-integer=77777 -finit-logical=true \
  build/taxsim.f -o build/taxsim-inf
$FC $FLAGS -finit-real=-inf -finit-integer=-77777 -finit-logical=false \
  build/taxsim.f -o build/taxsim-neg
python3 tools/uninit_grid.py > build/uninit-grid.csv
status=0
for f in tests/cases/*.csv build/uninit-grid.csv; do
  build/taxsim < "$f" > build/out-default.csv
  for v in zero inf neg; do
    build/taxsim-$v < "$f" > build/out-$v.csv
    if ! cmp -s build/out-default.csv build/out-$v.csv; then
      echo "UNINITIALIZED: $(basename "$f") changes when locals start at $v"
      diff build/out-default.csv build/out-$v.csv | head -6
      status=1
    fi
  done
done
[ $status = 0 ] && echo "No test case or grid row depends on an unset local variable."
exit $status
