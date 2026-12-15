# Changelog fragments

When you change `src/` or `tools/build.sh` in a pull request, or change
or remove a file in `tests/expected`, add one fragment here,
`changelog.d/<name>.<type>.md`, with one line saying what changed. CI
fails the pull request without one. You may add one to any other pull
request.

For `<name>`, use your branch name, with `-` in place of `/` and of any
character other than an ASCII letter, a digit, `.`, `_` or `-`. Start it
with an ASCII letter or a digit, and pick a name not already here.

| Type | When we | Version change |
|---|---|---|
| `breaking` | remove an input or output column or an option, or change what one means | major |
| `added` | add an optional input column, option, year or state, and old input files still run | minor |
| `fixed` | correct a calculation | patch |

`tools/version.py` computes the next version from the fragments added
since the last release tag and writes the Release notes. CI checks every
fragment here on each pull request, and fails the pull request if you
remove or rename a fragment or change one already released. To correct
a fragment not yet released, edit it. If a merge brings two releases'
fragments to one name, keep one text there and the other, unchanged, at
a new name of the same type.
