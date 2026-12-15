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
# commit gains -dirty and the release is none. Each build joins, labels
# and compiles the sources in a folder of its own, then leaves the
# labelled source at build/taxsim.f, so builds running at once in one
# checkout can't swap sources.
#
# same_as_head JOINED FILE... succeeds if the FILEs are $commit's
# src/*.for, each a regular file there, JOINED (the FILEs as the build
# joined them) matches $commit's copies joined, and this script matches
# its copy, all ignoring carriage returns (a Windows checkout's line
# endings). It compares bytes, so git filters, attributes and replacement
# objects don't change the answer, and it reads the joined file the
# compiler reads, so a source restored after joining can't hide an edit.
same_as_head() {
  joined=$1
  shift
  # One line per entry of the commit's src/, a line break in a name made a ?.
  listing=$(git ls-tree -z "$commit:src" | LC_ALL=C tr '\n\000' '?\n') || return 1
  names=$(printf '%s\n' "$listing" | LC_ALL=C grep -c "$tab[^.].*\\.for\$") || :
  regular=$(printf '%s\n' "$listing" |
    LC_ALL=C grep -c "^100[67][45][45] blob [0-9a-f]*$tab[^.].*\\.for\$") || :
  [ "$names" = "$regular" ] && [ "$names" = $# ] || return 1
  case $(git ls-tree "$commit" -- tools/build.sh) in
    100644\ blob\ *|100755\ blob\ *) ;;
    *) return 1 ;;
  esac
  # Each name is in the commit; a line break in one splits it, so it isn't.
  missing=$(for name do printf '%s:%s\n' "$commit" "$name"; done |
    git cat-file --batch-check='%(objecttype)') || return 1
  case $missing in *missing*) return 1 ;; esac
  have=$(LC_ALL=C tr -d '\r' < "$joined" | git hash-object --no-filters --stdin) ||
    return 1
  for name do
    set -- "$@" "$commit:$name"
    shift
  done
  want=$(git show --no-textconv "$@" | LC_ALL=C tr -d '\r' |
    git hash-object --no-filters --stdin) || return 1
  [ "$have" = "$want" ] || return 1
  have=$(LC_ALL=C tr -d '\r' < tools/build.sh | git hash-object --no-filters --stdin) ||
    return 1
  want=$(git show --no-textconv "$commit:tools/build.sh" | LC_ALL=C tr -d '\r' |
    git hash-object --no-filters --stdin) || return 1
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
work=$(mktemp -d build/taxsim.XXXXXX)
# Remove the folder however the build ends; dash runs no EXIT trap on a
# signal unless the signal's own trap exits.
trap 'rm -rf "$work"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
source=$work/taxsim.f
# The sources, listed once: the build compiles them joined, and the label
# reads the same joined bytes.
set -- src/*.for
cat -- "$@" > "$source"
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
# The joined sources, and this script, against HEAD's copies; git status
# can miss a change (assume-unchanged, say).
if [ "$commit" != unknown ] && ! same_as_head "$source" "$@"; then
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
  if [ "$(grep -c "^      $name='unknown'$cr\{0,1\}\$" "$source")" != 1 ]; then
    echo "src/*.for needs exactly one line \"      $name='unknown'\" (src/bldver.for)" >&2
    exit 1
  fi
done
sed -e "s/^      ver='unknown'\($cr\{0,1\}\)\$/      ver='$release'\1/" \
    -e "s/^      cmt='unknown'\($cr\{0,1\}\)\$/      cmt='$commit'\1/" \
    "$source" > "$work/labelled.f"
mv "$work/labelled.f" "$source"
# Leave the labelled source for later steps (the bounds build,
# tools/uninit_check.sh); a rename within build/ replaces it whole.
cp "$source" "$work/published.f"
mv -f "$work/published.f" build/taxsim.f
FC=${FC:-gfortran}
case "$(uname -s)" in
  Darwin) static="-static-libgfortran -static-libgcc -static-libquadmath" ;;
  *) static="-static" ;;
esac
# Compile in the folder, so the executable names its source taxsim.f
# rather than the folder's random name.
case $out in
  /*) target=$out ;;
  *) target=$PWD/$out ;;
esac
(cd "$work" && $FC ${FFLAGS:--O0 -w $static} taxsim.f -o "$target")
echo "built $out (release $release, commit $commit)"
