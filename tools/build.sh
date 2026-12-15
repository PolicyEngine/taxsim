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
set -e
out=${1:-build/taxsim}
cd "$(dirname "$0")/.."
# Git reads this checkout, whatever the caller's environment points it at.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR GIT_NAMESPACE \
  GIT_CEILING_DIRECTORIES GIT_DISCOVERY_ACROSS_FILESYSTEM GIT_REPLACE_REF_BASE \
  GIT_NO_REPLACE_OBJECTS GIT_LITERAL_PATHSPECS GIT_GLOB_PATHSPECS \
  GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS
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
if [ "$commit" != unknown ]; then
  # Compare each file cat joined, and this script, with HEAD's copy, by
  # content: git status can miss a change (assume-unchanged, say). A file
  # HEAD lacks, a HEAD file missing here, or a failed git call counts as
  # a change.
  set -- src/*.for tools/build.sh
  have=$(git hash-object -- "$@" | sed 's/$/ blob/') || have=failed
  want=$(for name do printf 'HEAD:%s\n' "$name"; done |
    git cat-file --batch-check='%(objectname) %(objecttype)') || want=failed
  tracked=$(git ls-tree -z HEAD:src | tr '\0' '\n' |
    grep -c "^100[67][45][45] blob [0-9a-f]*$tab.*\\.for\$") || tracked=0
  if [ "$have" = failed ] || [ "$have" != "$want" ] ||
     [ "$tracked" != $(($# - 1)) ]; then
    release=none
    dirty=-dirty
  fi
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
