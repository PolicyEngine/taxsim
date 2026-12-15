# Changelog fragments

When you change `src/` or `tools/build.sh` in a pull request, or change
or remove a file in `tests/expected`, add one fragment here,
`changelog.d/<name>.<type>.md`, with one line of UTF-8 text saying what
changed. The Release notes give the line as written, less the spaces
around it, so leave out tabs and other control, invisible formatting and
line-separator characters; CI rejects them. Python's Unicode tables
decide which characters are invisible formatting, so a newly assigned
one can pass on an older Python and fail in CI; the version job prints
its Python and Unicode versions. CI fails a pull request into
main without a fragment; a pull request into another branch needs one
by the time that branch merges into main. You may add one to any other
pull request.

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
fragment here on each pull request, and fails it if you change, remove
or rename a released fragment; on a pull request into main, it also
fails if you remove or rename one not yet released. To correct a
fragment not yet released, edit it.
