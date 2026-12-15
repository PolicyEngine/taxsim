#!/bin/sh
# Check what a TAXSIM executable says about itself.
# Usage: tools/check_build.sh <executable> <release> <commit>
# The version probe must exit 0, print the release and commit
# tools/build.sh wrote, and print the build number in src/cdates.for. The
# executable must hold exactly one build stamp, found the way
# policyengine-taxsim finds it, and that stamp must be the one in
# src/cdates.for.
set -e
exe=$1 release=$2 commit=$3
root=$(dirname "$0")/..
status=0
if ! probe=$(printf 'version\n' | "$exe"); then
  echo "$exe: the version probe failed" >&2
  status=1
fi
probe=$(printf '%s\n' "$probe" | tr -d '\r')
for want in " TAXSIM: Release: $release" " TAXSIM: Commit: $commit"; do
  if ! printf '%s\n' "$probe" | grep -qxF "$want"; then
    echo "$exe: the version probe does not print \"$want\"" >&2
    status=1
  fi
done
# policyengine-taxsim (_EMBEDDED_STAMP in core/taxsim_binaries.py) reads
# a stamp as a double quote, then cd and ten digits or cdate- and letters
# and digits, then a double quote or a NUL. Turning each double quote
# into a line break and each NUL into SOH puts every stamp at the start
# of a line, ending at the line's end (a quote) or at SOH (a NUL). The x
# in front keeps a stamp at the very start, with no quote before it, off
# the start of a line; the space at the end keeps one at the very end,
# with nothing after it, from ending a line.
soh=$(printf '\001')
stamps=$({ printf x; cat "$exe"; printf ' '; } |
  LC_ALL=C tr '\n\000"\001' ' \001\n ' |
  LC_ALL=C grep -aoE "^(cdate-[0-9A-Za-z]+|cd[0-9]{10})($soh|\$)" |
  LC_ALL=C tr -d "$soh" | sort -u) || true
# The active assignment in src/cdates.for; a line starting in column 1
# is a comment.
want=$(sed -n 's/^ \{1,\}cdatev="\([0-9]\{10\}\)".*/cd\1/p' "$root/src/cdates.for" |
  sort -u)
# src/begin.for prints the number apart from src/cdates.for; keep them
# together.
if ! printf '%s\n' "$probe" | grep -qxF " TAXSIM: Version of  ${want#cd}"; then
  echo "$exe: the version probe does not print \" TAXSIM: Version of  ${want#cd}\"" >&2
  status=1
fi
if [ "$(printf '%s\n' "$stamps" | grep -c .)" != 1 ]; then
  echo "$exe: expected one build stamp, found: $stamps" >&2
  status=1
# policyengine-taxsim reads "cdate-2025Dec24" as 2025Dec24.
elif [ "${stamps#cdate-}" != "$want" ]; then
  echo "$exe: holds build stamp ${stamps#cdate-}, but src/cdates.for gives ${want:-none}" >&2
  status=1
fi
if [ $status = 0 ]; then
  echo "$exe: release $release, commit $commit, stamp ${stamps#cdate-}"
else
  printf '%s\n' "$probe" >&2
fi
exit $status
