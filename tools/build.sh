#!/bin/sh
# Join src/*.for into build/taxsim.f and compile it.
# Usage: tools/build.sh [output-name]   (default build/taxsim)
# The default flags link the Fortran runtime statically, as the release
# builds do, so the executable runs on machines without gfortran. On
# Linux, -static needs the static C library (glibc-static on Fedora);
# set FFLAGS="-O0 -w" to link dynamically instead.
set -e
cd "$(dirname "$0")/.."
mkdir -p build
cat src/*.for > build/taxsim.f
FC=${FC:-gfortran}
case "$(uname -s)" in
  Darwin) static="-static-libgfortran -static-libgcc -static-libquadmath" ;;
  *) static="-static" ;;
esac
$FC ${FFLAGS:--O0 -w $static} build/taxsim.f -o "${1:-build/taxsim}"
echo "built ${1:-build/taxsim}"
