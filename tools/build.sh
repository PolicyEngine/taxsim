#!/bin/sh
# Join src/*.for into build/taxsim.f and compile it.
# Usage: tools/build.sh [output-name]   (default build/taxsim)
# The default flags link the Fortran runtime statically, as the release
# builds do, so the executable runs on machines without gfortran. On
# Linux, -static needs the static C library (glibc-static on Fedora);
# set FFLAGS="-O0 -w" to link dynamically instead.
#
# The version probe (printf 'version\n' | build/taxsim) prints the
# release and commit written here. CI sets TAXSIM_RELEASE to the version
# of the tag it builds (1.0.0 for v1.0.0); other builds print release
# none. Local changes to src/ or this script add -dirty to the commit
# and set the release to none.
set -e
cd "$(dirname "$0")/.."
mkdir -p build
cat src/*.for > build/taxsim.f
release=${TAXSIM_RELEASE:-none}
case "$release" in
  *[!0-9A-Za-z.-]*)
    echo "TAXSIM_RELEASE must be a version such as 1.0.0, not $release" >&2
    exit 1 ;;
esac
if [ ${#release} -gt 32 ]; then
  echo "TAXSIM_RELEASE is longer than 32 characters: $release" >&2
  exit 1
fi
commit=$(git rev-parse --verify -q HEAD 2>/dev/null) || commit=unknown
if [ "$commit" != unknown ] &&
   [ -n "$(git status --porcelain -- src tools/build.sh)" ]; then
  commit="$commit-dirty"
  release=none
fi
for line in "      ver='unknown'" "      cmt='unknown'"; do
  if [ "$(grep -cxF "$line" build/taxsim.f)" != 1 ]; then
    echo "build/taxsim.f needs exactly one line \"$line\" (src/bldver.for)" >&2
    exit 1
  fi
done
sed -e "s/^      ver='unknown'\$/      ver='$release'/" \
    -e "s/^      cmt='unknown'\$/      cmt='$commit'/" \
    build/taxsim.f > build/taxsim.f.new
mv build/taxsim.f.new build/taxsim.f
FC=${FC:-gfortran}
case "$(uname -s)" in
  Darwin) static="-static-libgfortran -static-libgcc -static-libquadmath" ;;
  *) static="-static" ;;
esac
$FC ${FFLAGS:--O0 -w $static} build/taxsim.f -o "${1:-build/taxsim}"
echo "built ${1:-build/taxsim} (release $release, commit $commit)"
