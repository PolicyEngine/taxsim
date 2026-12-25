#!/bin/sh
# Fail if any test case, or any row of a grid over every state and year,
# gives a different result when local variables start at zero, at plus
# or minus infinity, or (integers) at 1, or when the grid runs in another
# order. A difference means the code reads a variable before setting it
# or keeps one from an earlier row, so results can change with the order
# of rows, unrelated edits or the compiler.
# Usage: tools/uninit_check.sh   (after tools/build.sh)
set -e
cd "$(dirname "$0")/.."
FC=${FC:-gfortran}
# Same constants as tools/build.sh: double precision.
FLAGS="${FFLAGS:--O0 -w} -fdefault-real-8 -fdefault-double-8"
$FC $FLAGS -finit-local-zero build/taxsim.f -o build/taxsim-zero
$FC $FLAGS -finit-real=inf -finit-integer=77777 -finit-logical=true \
  build/taxsim.f -o build/taxsim-inf
$FC $FLAGS -finit-real=-inf -finit-integer=-77777 -finit-logical=false \
  build/taxsim.f -o build/taxsim-neg
# Integer flags such as mrh are tested against 1
$FC $FLAGS -finit-real=zero -finit-integer=1 -finit-logical=true \
  build/taxsim.f -o build/taxsim-one
python3 tools/uninit_grid.py > build/uninit-grid.csv

# TAXSIM writes integer IDs with a trailing decimal point. Check the
# sequence before sorting so diagnostics or repeated rows cannot mask
# a missing result. The other builds must match this output byte for byte.
check_ids() {
  awk -F, '
    function fail(msg) {
      print "RECORDS: " ARGV[1] ": " msg
      failed = 1
      exit 1
    }
    /^[[:space:]]*(#|$)/ { next }
    FILENAME == ARGV[1] && !incol {
      for (i = 1; i <= NF; i++) if ($i == "taxsimid") incol = i
      if (!incol) fail("missing input taxsimid header")
      next
    }
    FILENAME == ARGV[2] && !width {
      if ($1 != "taxsimid") fail("missing output taxsimid header")
      width = NF
      next
    }
    {
      input = FILENAME == ARGV[1]
      id = input ? $incol : $1
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", id)
      if (id !~ /^-?[0-9]+([.]0*)?$/) fail("invalid taxsimid " id)
      sub(/[.]0*$/, "", id)
      if (input) {
        if (seen[id]++) fail("duplicate input taxsimid " id)
        ids[++n] = id
      } else {
        if (NF != width) fail("malformed output for taxsimid " id)
        if (++m > n) fail("extra output taxsimid " id)
        if (("id" id) != ("id" ids[m]))
          fail("expected taxsimid " ids[m] ", got " id)
      }
    }
    END {
      if (!failed && !width) fail("missing output header")
      if (!failed && m < n) fail("missing output taxsimid " ids[m+1])
    }
  ' "$1" "$2"
}

status=0
for f in tests/cases/*.csv build/uninit-grid.csv; do
  build/taxsim < "$f" > build/out-default.csv
  check_ids "$f" build/out-default.csv
  for v in zero inf neg one; do
    build/taxsim-$v < "$f" > build/out-$v.csv
    if ! cmp -s build/out-default.csv build/out-$v.csv; then
      echo "UNINITIALIZED: $(basename "$f") changes when locals start at $v"
      diff build/out-default.csv build/out-$v.csv | head -6
      status=1
    fi
  done
done
# The same rows in reverse and shuffled order: a row's result must not
# depend on the rows before it
python3 tools/uninit_grid.py --order reverse > build/uninit-grid-reverse.csv
python3 tools/uninit_grid.py --order shuffle > build/uninit-grid-shuffle.csv
# The grid was the last input above. Keep TAXSIM outside pipelines so
# set -e sees a nonzero exit even if every row was written.
sort build/out-default.csv > build/out-forward.csv
for o in reverse shuffle; do
  build/taxsim < build/uninit-grid-$o.csv > build/out-raw.csv
  check_ids build/uninit-grid-$o.csv build/out-raw.csv
  sort build/out-raw.csv > build/out-$o.csv
  if ! cmp -s build/out-forward.csv build/out-$o.csv; then
    echo "ROW ORDER: grid rows change when run in $o order"
    diff build/out-forward.csv build/out-$o.csv | head -6
    status=1
  fi
done
[ $status = 0 ] && echo "No test case or grid row depends on an unset local variable or on earlier rows."
exit $status
