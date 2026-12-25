#!/bin/sh
# tools/is_latest.sh TAG: print true if no stable vX.Y.Z tag in
# $GITHUB_REPOSITORY is above TAG, and false otherwise, including for a
# pre-release; fail if gh fails. Majors of 1000 and up are the date tags
# from before versioning and don't count. The release job marks TAG's
# Release as Latest only on true, so rerunning an older release, or two
# releases finishing out of order, leaves the highest one Latest.
set -e
tag=$1
refs=$(gh api "repos/$GITHUB_REPOSITORY/git/matching-refs/tags/v" --paginate \
  --jq '.[].ref')
# "major minor patch" for each stable tag below the date tags.
stable() {
  awk '/^refs\/tags\/v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$/ {
    sub(/^refs\/tags\/v/, ""); split($0, part, ".")
    if (length(part[1]) < 4) print part[1], part[2], part[3] }'
}
own=$(printf 'refs/tags/%s\n' "$tag" | stable)
top=$(printf '%s\nrefs/tags/%s\n' "$refs" "$tag" | stable |
  sort -n -k1,1 -k2,2 -k3,3 | tail -n 1)
if [ -n "$own" ] && [ "$own" = "$top" ]; then
  echo true
else
  echo false
fi
