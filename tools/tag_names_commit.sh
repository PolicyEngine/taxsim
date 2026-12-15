#!/bin/sh
# tools/tag_names_commit.sh TAG COMMIT: succeed if tag TAG in
# $GITHUB_REPOSITORY names COMMIT, through any annotated tags; otherwise
# say what it names and fail. The release job runs it with gh.
set -e
tag=$1 commit=$2
object=$(gh api "repos/$GITHUB_REPOSITORY/git/ref/tags/$tag" \
  --jq '.object.type + " " + .object.sha')
depth=0
while [ "${object%% *}" = tag ] && [ $depth -lt 10 ]; do
  object=$(gh api "repos/$GITHUB_REPOSITORY/git/tags/${object#* }" \
    --jq '.object.type + " " + .object.sha')
  depth=$((depth + 1))
done
if [ "$object" != "commit $commit" ]; then
  echo "$tag now names $object, not commit $commit" >&2
  exit 1
fi
