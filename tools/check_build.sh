#!/bin/sh
# Check what a TAXSIM executable says about itself.
# Usage: tools/check_build.sh <executable> <release> <commit>
# The version probe must print the release and commit tools/build.sh
# wrote. The executable must hold exactly one build stamp ("cd and ten
# digits, or the older "cdate- form): policyengine-taxsim reads that
# stamp from the file and rejects an executable with none or several.
set -e
exe=$1 release=$2 commit=$3
probe=$(printf 'version\n' | "$exe" | tr -d '\r')
status=0
for want in " TAXSIM: Release: $release" " TAXSIM: Commit: $commit"; do
  if ! printf '%s\n' "$probe" | grep -qxF "$want"; then
    echo "$exe: the version probe does not print \"$want\"" >&2
    status=1
  fi
done
stamps=$(LC_ALL=C grep -aoE '"(cdate-[0-9A-Za-z]+|cd[0-9]{10})' "$exe" |
  sort -u)
if [ "$(printf '%s\n' "$stamps" | grep -c .)" != 1 ]; then
  echo "$exe: expected one build stamp, found: $stamps" >&2
  status=1
fi
if [ $status = 0 ]; then
  echo "$exe: release $release, commit $commit, stamp ${stamps#\"}"
else
  printf '%s\n' "$probe" >&2
fi
exit $status
