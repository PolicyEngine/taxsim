# Changelog fragments

A pull request that changes `src/` or `tools/build.sh` adds one fragment
here, `changelog.d/<name>.<type>.md`, with one line saying what changed.
Use the branch name for `<name>`, with `-` in place of `/`. CI fails
the pull request without one. Other pull requests may add one.

| Type | When | Version change |
|---|---|---|
| `breaking` | An input or output column, or an option, is removed or means something new | major |
| `added` | A new optional input column, option, year or state; old input files still run | minor |
| `fixed` | A calculation is corrected | patch |

`tools/version.py` computes the next version from the fragments added
since the last release tag and writes the Release notes. Leave released
fragments in place: it reads only the ones added since that tag.
