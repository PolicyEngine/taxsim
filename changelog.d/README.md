# Changelog fragments

A pull request that changes `src/` or `tools/build.sh`, or changes or
removes a file in `tests/expected`, adds one file here:
`changelog.d/<name>.<type>.md`, with one line saying what changed.

```bash
echo "New York: 2026 tax rates." > changelog.d/fix-ny-2026-rates.fixed.md
```

| Type | When we | Version change |
|---|---|---|
| `breaking` | remove an input or output column or an option, change what one means, refuse an input that gave results, or change the layout of the results | major |
| `added` | add an optional input column, option, year or state, and old input files still run | minor |
| `fixed` | correct a calculation, or change only a message, the detailed printout, the build stamp or the expiry date | patch |

[What raises each number](../doc/VERSIONS.md#what-raises-each-number) settles the
closer cases.

For `<name>`, use your branch name, with `-` in place of `/` and of any
character other than an ASCII letter, a digit, `.`, `_` or `-`. Start it
with an ASCII letter or a digit, and pick a name not already here.

Put the main point in the first sentence. The Release notes give the
line as written, less the spaces around it, unless they get [too long
for GitHub](../doc/VERSIONS.md#what-ci-does); then they shorten the
longest lines. Write it in UTF-8, without tabs or other control,
invisible formatting or line-separator characters; CI rejects them.
Python's Unicode tables decide which characters are invisible
formatting, so a newly assigned one can pass on an older Python and fail
in CI. The version job prints its Python and Unicode versions.

CI fails a pull request into main without a fragment it needs. A pull
request into another branch needs one by the time that branch merges into
main. You may add one to any other pull request.

CI checks every fragment here on each pull request, and fails it if you
change, remove or rename a released one. On a pull request into main, it
also fails if you remove or rename one not yet released. To correct one not
yet released, edit it. [doc/VERSIONS.md](../doc/VERSIONS.md) explains how
`tools/version.py` turns fragments into a version and Release notes.
