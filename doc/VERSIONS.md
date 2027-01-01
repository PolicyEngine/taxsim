# Versions and releases

TAXSIM's versions follow [semantic versioning](https://github.com/semver/semver/blob/f99d5485190a47c0863949e7da810a5553e0ed4d/semver.md)
on two files: the file of returns people send, now a CSV, and the results file
they get back ([#257](https://github.com/PolicyEngine/taxsim/issues/257)).

Version 1.0.0 is Daniel Feenberg's program of June 9, 2009, the first of the
[complete programs NBER archived on its ftp server](https://taxsim.nber.org/old/).
Older source survives as separate files, and we don't know for certain which
ones ran together. If we build a program from them, its number will start with
0, so the numbers from 1.0.0 on stay the same whatever older files turn up.

By the rules below, the version of December 3, 2026 is 74.0.1, and
[Version numbers of past TAXSIM programs](PAST-VERSIONS.md) lists every version
in between. Main's source comes from another program of December 3 that takes
the same inputs and options and gives the same results columns, so its versions
follow 74.0.1. Main has breaking changes since then, so the next release will be
75.0.0. The two earlier releases have date tags, `v2026.12.06` and
`v2026.12.08`, and no version number.

## What raises each number

| Part | We raise it when we |
|---|---|
| Major | remove or redefine a column or an option, refuse an input that gave results, or change the layout of the results file |
| Minor | add an optional column, option, year or state |
| Patch | correct a calculation, or change only a message, the detailed printout, the build stamp or the expiry date |

A version raises only the highest part that any of its changes calls for.

These count as major:

- TAXSIM stops on a value it used to accept, even if only some states or years
  refuse it, or if the value was probably a mistake.
- An option goes away, gets a new number, or has no effect in some states or
  years where it had one.
- A filing status code or a number of dependents puts the same people in a
  different filing status or age group.
- A results column is renamed or moved, or fixed-width results change width.
- We undo any of these.

These don't:

- A results column adds up different amounts for some states or years, or one
  credit's age limit changes. These are calculations, so they raise the patch.
- An option reaches the same result by another calculation, or Congress enacts
  the law it simulated, so everyone gets that result.
- Option 30, the comparison with TaxAct, changes what it calculates. Turning it
  on in another way, or having it override another option, is major.
- We add or remove something the code shows to be an accident, such as a
  debugging line or a stray comma.
- The build stamp or release that names the last column changes its text, its
  format or its place at the end of the results.
- An option value that the instructions never gave changes its effect.
- Only the detailed printout, a message or the expiry date changes.

## How the next version is worked out

Each change adds a [changelog fragment](../changelog.d/README.md) that says
which part it raises. `tools/version.py` reads the fragments added since
the last release and gives the next version; with none added, it gives
none. The count starts at the last release's number, or at 74.0.1 if that's
higher. The last release is the highest `vX.Y.Z` tag on an earlier commit in
the history. A tag on the commit itself doesn't count, so a commit just
tagged still gives that tag's version. A release's fragments stay as they
were.

We release from one line and tag main after merging. To bring in a fix from
a release on another branch, cherry-pick it with a fragment of its own. The
script fails on a commit whose history holds a release that the last
release doesn't. The check on a pull request into main also fails if the
change brings in a release that main lacks.

## What CI does

The `version` job tests the scripts, then writes the next version to the
run summary and to the `version` artifact: `version.json`,
`release-notes.md` and `moved-rows.csv`. It writes none of them if a
fragment, a tag or a case file breaks the rules. A case file must be
rectangular CSV with a `taxsimid` column, no empty lines, and quotes only
in quoted fields, or hold one SHA-256 checksum. The job runs beside the
builds and keeps the notes even if a build fails, so they say what the
source holds and nothing about executables.

GitHub limits the text of a Release to 125,000 characters. If the notes
would pass 120,000, the script cuts the longest entries to their first
sentence, marks each with […] and says where the whole text is. If that
isn't enough, it cuts the longest ones further, after a word in the plain
text before their first Markdown mark. A dollar sign before a digit is an
amount, not a mark. Such a cut leaves at least 60
characters, […] included. The script never cuts a breaking change. If the
notes still don't fit, the job fails. It counts characters in UTF-16 units,
as GitHub does.

On a pull request into main, the job then checks for a new fragment. A
pull request that needs one, or that removes or renames an unreleased one,
gets the artifact and then fails. A pull request into another branch skips
the check; that branch needs its fragments when it merges into main. CI
runs again when a pull request's base changes, so one retargeted to main
gets the check. An earlier green run doesn't include it, so wait for the
new run before you merge.

## The results that moved

The notes compare `tests/expected` with the last release. Before the first
release, or when the last release holds no `tests/expected`, they compare
with the latest date tag that has one and no changelog fragment, now
`v2026.12.08`. With neither, the script still checks the case files.

For some cases, `tests/expected` holds one checksum of all the results, in a
`.csv.sha256` file, because we don't publish their rows. The notes list these
cases apart from the rest. They say whether the checksum changed, or whether the
case switched between rows and a checksum, but can't say which rows moved, or
whether any did when a case switches. `moved-rows.csv` gives the checksums, with
the taxsimid blank.

`moved-rows.csv` gives the old and new value of each result that moved, and
names each row we added or removed. Rows that share a taxsimid, as in a run
over all states, pair first with identical rows, then with rows of the same
year and state in file order, then in file order. The `occurrence` column
says which of those rows a line means, counting from 1 in the old file for
a removed row and in the new file otherwise. It is blank for a taxsimid on
one row. The notes escape unusual characters in case file names, so two
such names can read alike there; `moved-rows.csv` keeps the exact names.

## Making a release

1. Read the next version in the latest `version` run on main.
2. Tag that commit with a lower-case `v` and the version, such as `v75.0.0`,
   or a lower-case pre-release of it, such as `v75.0.0-rc.1`, with no other
   hyphen. Use at most 32 characters after the `v`.
3. After the run finishes, check the Releases page.
4. Unless the tag is a pre-release, update the branch of each open pull request
   that edits a fragment already on main: merge main into it, or press "Update
   branch". The tag has just released that fragment, so the edit now breaks the
   rules, but the pull request keeps its earlier pass until a new run.
   Re-running the old job isn't enough, since GitHub runs it on the old merge
   commit, which may not hold the tag.

CI rejects any other `v` tag, including one with a slash, and publishes no
Release for it. Major versions stay below 1000, since `tools/version.py`
reads `v1000` and up as date tags.

CI publishes only after the three builds, the Linux tests, the bounds check
and the tag check pass. Just before it publishes, it checks that the tag
still names the commit it built. It marks the Release as Latest only if no
stable tag is higher, so rerunning an older release leaves Latest alone.
Release jobs run one at a time across tags, in the order they start waiting.
The repository's Release tags ruleset blocks moving or deleting a `v` tag
without a slash, which covers every tag CI accepts, so a tag can't move
between that check and publication. If publication fails partway, a Release
may be live without all its files.

**Use executables from the Releases page.** The builds don't wait for the
tag check, so a run that rejects a tag can still hold executables that
print its version.

These checks cover a tag push that runs this workflow. GitHub starts no
workflow for tags when one push carries more than three. A tag on a commit
from before versioning runs that commit's own workflow, which can publish a
Release without the tag check. After tagging an older commit, check the
Releases page.

### If CI rejects a tag

Delete the tag before you push another. A `v` tag with a slash falls outside
the ruleset and deletes as usual. To delete any other, a ruleset admin adds
just that tag to the ruleset's exclusions, deletes it, then removes the
exclusion, so the other tags stay protected.

Until it's gone, a rejected `vX.Y.Z` tag still counts. `tools/version.py`
takes the highest one in the branch's history as the last release and stops
when the branch holds a lower one outside that release's history. The
release job ranks Latest among all stable tags.

## The version probe

The probe's first three lines give Dan's build number, then the release and
commit:

```text
$ printf 'version\n' | build/taxsim
 TAXSIM: Version of  2026120313
 TAXSIM: Release: none
 TAXSIM: Commit: <the full commit SHA>
```

`tools/build.sh` writes the last two. It takes the release from
`TAXSIM_RELEASE`, which CI sets when it builds a `v` tag, and writes `none`
otherwise. It takes the commit from the checkout's HEAD, whatever `GIT_DIR`
or `GIT_WORK_TREE` say.

It compares the joined `src/*.for` files it compiles, and itself, with
HEAD's copies byte for byte, ignoring carriage returns (a Windows
checkout's line endings). When they differ, or a source isn't HEAD's, it
adds `-dirty` and writes release `none`. Outside the top of a git checkout,
as in a copy extracted from an archive, or in a checkout with SHA-256
commits, it writes commit `unknown`. An executable compiled without
`tools/build.sh` prints `unknown` for both.

The label tells builds apart. It trusts the checkout's git repository and
isn't a signature. Run one build at a time in a checkout: two at once share
`build/taxsim.f`, so one can compile or label the other's source.

The executable also holds one build stamp, the one in `src/cdates.for`,
since policyengine-taxsim rejects an executable that holds none or several.
On every platform, CI runs `tools/check_build.sh`, which checks the probe's
three lines and the stamp.

A results file says which version made it. In a release, the last column is
named after the version, with `_` for each `.` and `-`: `taxsim_75_0_0` for
75.0.0 and `taxsim_75_0_0_rc_1` for 75.0.0-rc.1. In any other build it has the
build stamp's name, such as `cd2026120313`. A pre-release holds no other
hyphen, so no two releases share a name. When parameters are given, their first
80 characters follow the name. [tests/last_column.py](../tests/last_column.py) checks this.

[tests/test_version.py](../tests/test_version.py) and
[tests/test_build_tools.py](../tests/test_build_tools.py) hold the cases for
these scripts.
