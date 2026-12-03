#!/bin/sh
# Join src/*.for into build/taxsim.f and compile it.
# Usage: tools/build.sh [output-name]   (default build/taxsim)
set -e
cd "$(dirname "$0")/.."
mkdir -p build
cat src/*.for > build/taxsim.f
FC=${FC:-gfortran}
$FC ${FFLAGS:--O0 -w} build/taxsim.f -o "${1:-build/taxsim}"
echo "built ${1:-build/taxsim}"
