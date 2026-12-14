# Changelog fragments

When your pull request changes `src/` or `tools/build.sh`, or changes or
removes a file in `tests/expected`, add one fragment here,
`changelog.d/<name>.<type>.md`, with one line saying what changed. Use
the branch name for `<name>`, with `-` in place of `/`. CI fails the
pull request without one. Any other pull request may add one.

| Type | When we | Version change |
|---|---|---|
| `breaking` | remove an input or output column or an option, or change what one means | major |
| `added` | add an optional input column, option, year or state, and old input files still run | minor |
| `fixed` | correct a calculation | patch |

`tools/version.py` computes the next version from the fragments added
since the last release tag and writes the Release notes. Leave released
fragments in place: it reads only the ones added since that tag.
