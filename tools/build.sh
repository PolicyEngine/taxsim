#!/bin/sh
# Join src/*.for into build/taxsim.f and compile it.
# Usage: tools/build.sh [output-name]   (default build/taxsim)
# The default flags link the Fortran runtime statically, as the release
# builds do, so the executable runs on machines without gfortran. On
# Linux, -static needs the static C library (glibc-static on Fedora);
# set FFLAGS="-O0 -w" to link dynamically instead.
#
# The version probe (printf 'version\n' | build/taxsim) prints the
# release and commit written here. The release is TAXSIM_RELEASE, which
# CI sets to the version of the tag it builds (1.0.0 for v1.0.0), or
# none. The commit is this checkout's HEAD, or unknown when this tree
# is not the top of a git checkout (a copy extracted from an archive,
# say). Local changes to src/ or this script add -dirty to the commit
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
commit=unknown
if prefix=$(git rev-parse --show-prefix 2>/dev/null) && [ -z "$prefix" ]; then
  commit=$(git rev-parse --verify -q HEAD) || commit=unknown
fi
# src/bldver.for has room for a SHA-1 commit and -dirty.
if [ "$commit" != unknown ] && [ ${#commit} != 40 ]; then
  echo "tools/build.sh records 40-character SHA-1 commits; writing commit unknown" >&2
  commit=unknown
fi
if [ "$commit" != unknown ]; then
  # Every file cat joins counts, tracked or not, whatever git's settings
  # say to show; a failed status counts as a change.
  changes=$(git status --porcelain --untracked-files=all --ignored \
    -- 'src/*.for' tools/build.sh) || changes=failed
  if [ -n "$changes" ]; then
    commit="$commit-dirty"
    release=none
  fi
fi
# A checkout with CRLF line endings keeps them; match either ending.
cr=$(printf '\r')
for name in ver cmt; do
  if [ "$(grep -c "^      $name='unknown'$cr\{0,1\}\$" build/taxsim.f)" != 1 ]; then
    echo "build/taxsim.f needs exactly one line \"      $name='unknown'\" (src/bldver.for)" >&2
    exit 1
  fi
done
sed -e "s/^      ver='unknown'\($cr\{0,1\}\)\$/      ver='$release'\1/" \
    -e "s/^      cmt='unknown'\($cr\{0,1\}\)\$/      cmt='$commit'\1/" \
    build/taxsim.f > build/taxsim.f.new
mv build/taxsim.f.new build/taxsim.f
FC=${FC:-gfortran}
case "$(uname -s)" in
  Darwin) static="-static-libgfortran -static-libgcc -static-libquadmath" ;;
  *) static="-static" ;;
esac
$FC ${FFLAGS:--O0 -w $static} build/taxsim.f -o "${1:-build/taxsim}"
echo "built ${1:-build/taxsim} (release $release, commit $commit)"
