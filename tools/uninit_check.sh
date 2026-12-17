#!/bin/sh
# Fail if any test case gives a different result when every local variable
# starts at zero. A difference means the code reads a local variable before
# setting it, so results can change with unrelated edits or compilers.
# Usage: tools/uninit_check.sh   (after tools/build.sh)
set -e
cd "$(dirname "$0")/.."
FC=${FC:-gfortran}
# Same constants as tools/build.sh: double precision.
real8="-fdefault-real-8 -fdefault-double-8"
$FC $real8 ${FFLAGS:--O0 -w} -finit-local-zero build/taxsim.f -o build/taxsim-zero
status=0
for f in tests/cases/*.csv; do
  build/taxsim < "$f" > build/out-default.csv
  build/taxsim-zero < "$f" > build/out-zero.csv
  if ! cmp -s build/out-default.csv build/out-zero.csv; then
    echo "UNINITIALIZED: $(basename "$f") depends on an unset local variable"
    diff build/out-default.csv build/out-zero.csv | head -6
    status=1
  fi
done
[ $status = 0 ] && echo "No test case depends on an unset local variable."
exit $status
