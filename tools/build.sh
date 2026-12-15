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
# say). If src/*.for or this script differs from HEAD's copy, the
# commit gains -dirty and the release is none.
#
# same_as_head FILE... succeeds if the FILEs other than this script are
# HEAD's src/*.for, each a regular file there, and each FILE matches
# HEAD's copy: byte for byte, or through git's line-ending conversion
# alone (a Windows checkout). A failed git call, a line break in a name
# (which --batch-check can't read), or any other conversion git would
# apply to them, fails it.
same_as_head() {
  # One line per entry of HEAD's src/, a line break in a name made a ?.
  listing=$(git ls-tree -z HEAD:src | LC_ALL=C tr '\n\000' '?\n') || return 1
  names=$(printf '%s\n' "$listing" | LC_ALL=C grep -c "$tab[^.].*\\.for\$") || :
  regular=$(printf '%s\n' "$listing" |
    LC_ALL=C grep -c "^100[67][45][45] blob [0-9a-f]*$tab[^.].*\\.for\$") || :
  [ "$names" = "$regular" ] && [ "$names" = $(($# - 1)) ] || return 1
  case $(git ls-tree HEAD -- tools/build.sh) in
    100644\ blob\ *|100755\ blob\ *) ;;
    *) return 1 ;;
  esac
  want=$(for name do printf 'HEAD:%s\n' "$name"; done |
    git cat-file --batch-check='%(objectname)') || return 1
  case $want in *missing*) return 1 ;; esac
  have=$(git hash-object --no-filters -- "$@") || return 1
  [ "$have" = "$want" ] && return 0
  attributes=$(git check-attr ident filter working-tree-encoding -- "$@") ||
    return 1
  if printf '%s\n' "$attributes" |
    LC_ALL=C grep -v -e ': unspecified$' -e ': unset$' >/dev/null; then
    return 1
  fi
  have=$(git hash-object -- "$@") || return 1
  [ "$have" = "$want" ]
}

set -e
out=${1:-build/taxsim}
cd "$(dirname "$0")/.."
# Git reads this checkout, whatever the caller's environment points it at.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR GIT_NAMESPACE \
  GIT_CEILING_DIRECTORIES GIT_DISCOVERY_ACROSS_FILESYSTEM GIT_REPLACE_REF_BASE \
  GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS \
  GIT_CONFIG_PARAMETERS GIT_CONFIG_COUNT
# Read HEAD's own objects, not replacements, and paths as written.
GIT_NO_REPLACE_OBJECTS=1 GIT_LITERAL_PATHSPECS=1
export GIT_NO_REPLACE_OBJECTS GIT_LITERAL_PATHSPECS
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
commit=unknown dirty=
tab=$(printf '\t')
if prefix=$(git rev-parse --show-prefix 2>/dev/null) && [ -z "$prefix" ]; then
  commit=$(git rev-parse --verify -q HEAD) || commit=unknown
fi
# Each file cat joined, and this script, against HEAD's copy; git status
# can miss a change (assume-unchanged, say).
if [ "$commit" != unknown ] && ! same_as_head src/*.for tools/build.sh; then
  release=none
  dirty=-dirty
fi
# src/bldver.for has room for a SHA-1 commit and -dirty.
if [ "$commit" != unknown ] && [ ${#commit} != 40 ]; then
  echo "tools/build.sh records 40-character SHA-1 commits; writing commit unknown" >&2
  commit=unknown
elif [ "$commit" != unknown ]; then
  commit="$commit$dirty"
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
$FC ${FFLAGS:--O0 -w $static} build/taxsim.f -o "$out"
echo "built $out (release $release, commit $commit)"
