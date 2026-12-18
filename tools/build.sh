#!/bin/sh
# Join src/*.for into build/taxsim.f and compile it.
# Usage: tools/build.sh [output-name]   (default build/taxsim)
# The default flags link the Fortran runtime statically, as the release
# builds do, so the executable runs on machines without gfortran. On
# Linux, -static needs the static C library (glibc-static on Fedora);
# set FFLAGS="-O0 -w" to link dynamically instead.
# The source writes constants such as .153 without d0. gfortran stores those
# in single precision (15.2999997%) unless told otherwise, so every build
# must use $real8. FFLAGS doesn't replace it.
set -e
cd "$(dirname "$0")/.."
mkdir -p build
cat src/*.for > build/taxsim.f
FC=${FC:-gfortran}
case "$(uname -s)" in
  Darwin) static="-static-libgfortran -static-libgcc -static-libquadmath" ;;
  *) static="-static" ;;
esac
real8="-fdefault-real-8 -fdefault-double-8"
$FC ${FFLAGS:--O0 -w $static} $real8 build/taxsim.f -o "${1:-build/taxsim}"
echo "built ${1:-build/taxsim}"
