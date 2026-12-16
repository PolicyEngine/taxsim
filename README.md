# TAXSIM source

Fortran source of NBER TAXSIM-35 (`taxsimtest`), by Daniel Feenberg, split into
one file per state for review and testing.

## Copyright and license

Daniel Feenberg wrote the TAXSIM code, and the National Bureau of Economic
Research (NBER) provided it to PolicyEngine under the
[April 2025 MOU](https://www.policyengine.org/us/research/policyengine-nber-mou-taxsim).
NBER and Daniel Feenberg hold copyright on the code, and PolicyEngine published
this repository with Daniel Feenberg's permission.

**No open-source license applies yet (all rights reserved).** You may read the
code here, but you may not copy, modify or redistribute it until NBER and Daniel
Feenberg add a license. PolicyEngine and NBER are discussing a license, and NBER
and Daniel Feenberg keep every right they had before.

NBER hosts the official TAXSIM service and documentation at
[taxsim.nber.org](https://taxsim.nber.org). PolicyEngine maintains this
repository in cooperation with Daniel Feenberg to review and test changes with
pull requests and automated tests.

## Snapshot

`src/` comes from `http://taxsim.nber.org/out2psl/taxsim.f`, compiled by Dan as
2026120313 (downloaded 2026-12-03). Dan replaces that file on every test compile,
so a later download can contain unfinished work or debug output.

## Layout

| Path | Contents |
|---|---|
| `src/` | One file per state (`01al.for` ... `51wy.for`), shared routines (`00util.for`, `misc.for`, ...) and the main program (`taxsim.for`) |
| `tools/split.py` | Splits a single-file `taxsim.f` into a new directory |
| `tools/units.tsv` | Maps each program unit to its `.for` file |
| `tests/test_split.py` | Checks two join-and-split passes byte for byte and tests import errors |
| `tools/build.sh` | Joins `src/*.for` into `build/taxsim.f` and compiles it |
| `tools/version.py` | Computes the next version and the Release notes from `changelog.d/` |
| `tools/check_build.sh` | Checks an executable's version probe and build stamp |
| `tools/tag_names_commit.sh` | Checks, for the release job, that a tag still names the commit CI built |
| `tools/is_latest.sh` | Says, for the release job, whether a tag's Release becomes Latest |
| `tests/test_version.py`, `tests/test_build_tools.py` | Test `tools/version.py`, `tools/build.sh`, `tools/check_build.sh`, `tools/tag_names_commit.sh` and `tools/is_latest.sh` on small git repositories and fixtures |
| `changelog.d/` | Changelog fragments, which `tools/version.py` reads; a pull request that changes the source or a result adds one |
| `tests/cases/` | Input CSVs, one file per open `PolicyEngine/policyengine-taxsim` issue |
| `tests/expected/` | Snapshot of this build's output for each case |
| `tests/pe/` | PolicyEngine output for each case (for comparison only) |
| `tests/run.py` | Runs the cases, fails on any change from the snapshot, and counts rows that agree with PolicyEngine |

## Build and test

```bash
tools/build.sh          # needs gfortran (on macOS 27 with Homebrew: FC=gfortran-14 MACOSX_DEPLOYMENT_TARGET=15.0)
python3 tests/run.py
```

To check array bounds, run each case row in a fresh process so a failure
on one return leaves the remaining rows testable.

```bash
python3 tests/test_bounds.py
FFLAGS="-O0 -w -fcheck=bounds" tools/build.sh build/bounds
python3 tests/bounds.py build/bounds
```

`tests/bounds-known.json` lists temporary exceptions by issue or PR, exact
runtime error, case file and `taxsimid`. List each file and `taxsimid` pair
only once. The runner accepts a listed row only if it exits with code 2
and prints exactly one runtime error matching the entry. Remove an entry
when its row passes or leaves the suite. Both cases fail the check.

`cat src/*.for` rebuilds a program that gives the same output as Dan's
`taxsim.f` on all 255 batches (15,000 records) of the PolicyEngine CPS census.

## CSV options

The header names the columns for the run. Each row starts with the run's
defaults and applies `opt1`/`opt1v`, then `opt2`/`opt2v`. A zero option
number leaves that pair unused. To use an option on several rows, repeat it
on each one. Settings selected by option 30 also apply only to that row.
An omitted or zero `mtr` selects the default of 85 (taxpayer wages).

Alongside `depx`, give either individual ages (`age1`, `age2`, ...) or
counts by age. Use `dep6` for children under 6 and `dep13` for children
under 13. For `dep17`, count children under 17 except in tax year 2021,
when the federal child tax credit covered children under 18.

For each count omitted from the header, `numlt` uses
the next wider count available, up to `dep18` (through age 18) and then
`depx`. A zero in a named column is supplied. Narrower counts set a
minimum for wider ones. TAXSIM rejects any of these four counts above
`depx` and names the column in the error.

For example, a header with `dep13` but no `dep6` can count a 12-year-old
as under 6. Supply `dep6=0` to distinguish that child from a 5-year-old.
For cutoffs below 6, the estimate remains `dep6` or zero if absent.
With only `depx`, `numlt` returns zero for cutoffs below 10 and `depx`
for cutoffs of 10 or more.

When a count header omits `dep17`, the federal child tax credit uses
the `numlt` estimate. Only the remaining dependents can count toward
the credit for other dependents. The estimate leaves the raw counts
unchanged for formulas that read them directly.

Supply `dep17` to distinguish qualifying children from older dependents
included in `dep18`. For example, if your only dependent was a qualifying
17-year-old in 2021, enter `dep17=1` and `dep18=1`.

Use individual ages when a state cutoff falls inside a count band.
Alabama's 2021 federal deduction uses 2020 credit rules, but the 2021
`dep17` count cannot distinguish age 17 from age 16. New Mexico's
under-15 care credit uses the children identified by `dep13` or `dep6`
on count headers. Give ages to include 13- and 14-year-olds there.
For 2024 federal and Minnesota care credits TAXSIM uses children under
13. The input has no dates for care before a child's 13th birthday.

`state` uses SOI codes and `statefip` uses state FIPS codes. Both must be
integers and default to zero. A `state` outside −1 to 51 stops the run.
Output uses SOI codes.

- With `state=0`, an assigned FIPS code from 1 to 56 selects the state.
  Wyoming (`statefip=56`) appears as `state=51`. Zero, unassigned codes
  within 1–56 and IPUMS codes 57–86 (including Puerto Rico, 72) give no
  state. Values below 0 or above 86 stop the run.
- With `state` from 1 to 51, any `statefip` from 1 to 56 must map to that
  state. All agreeing pairs work, including California (5/6), Michigan
  (23/26) and Wyoming (51/56). A mismatch or an unassigned code in that
  range stops the run. TAXSIM ignores other FIPS values, so `state=5`
  with `statefip=87` still selects California.
- `state=-1` requests all 51 jurisdictions. Any FIPS code from 1 to 56
  conflicts with that request and stops the run. Other FIPS values are
  ignored.

Before 1977, only `state=0` with `statefip=0` or 57–86 is allowed.

`fica` includes employee and employer payroll taxes, self-employment tax
and Additional Medicare Tax. Its marginal rate, `ficar`, equals 100 times
the change in unrounded `fica` divided by the increase in the item selected
by `mtr`. The increase defaults to $0.01. A nonzero option 52 sets it in
dollars. CSV uses this increase for all three rates. The verbose report
(`idtl=5`) uses it for `ficar` and uses $1 for `frate`, `srate` and the
side-by-side calculations. Option 30 skips the increase and leaves all
three rates at zero.

For example, `mtr=86` selects the spouse's wages, `17` selects the taxpayer's
self-employment income and `70` selects long-term capital gains. With `mtr=11`,
the entire increase goes to the primary taxpayer unless the return is joint
(`mstat=2`). On joint returns, TAXSIM splits the increase in proportion to
each spouse's wages, or equally if total wages are zero. For example, a
$100 increase changes joint wages of −$1,000 and $1,000 to −$950 and $1,050.

By default, TAXSIM compares two calculations and keeps the lower
combined federal and state income tax. One requests itemization. The
other starts with the standard deduction and can switch to itemization
as state tax feeds back into federal deductions. Each calculation runs
at least two passes and stops early only when federal income tax, state
income tax and the state tax deduction all match the previous pass
exactly. The default marginal rates use a one-cent wage increase, so a
$0.000001 tax error can shift a rate by 0.01 percentage points.

At 21 passes TAXSIM keeps the last result. The odd limit preserves the
same side of a two-pass cycle as the original three passes. To allow for
floating-point roundoff, TAXSIM warns on stderr (Fortran unit 0) if any
of the three amounts changes by $0.00000001 or more between passes 20
and 21. The warning identifies the record number, `taxsimid`, year and
state. It appears once per record and can come from either calculation
or a marginal rate calculation. CSV output stays on stdout.

Set option 91 to a positive integer for a fixed number of passes without
early stopping or the 21-pass limit. For example, `opt1=91` and `opt1v=3`
run exactly three passes per choice. Option 30 still forces one pass
when set to 1 or higher.

## Filing status (`mstat`)

Use `mstat=6` for married filing separately, with or without dependents.
TAXSIM has no input for spouses living apart, so a separate return with
dependents does not claim the earned income or dependent care credit.
A married person who qualifies as head of household under 26 U.S.C.
§ 7703(b) should use `mstat=1` and report the dependents in `depx`.

## Exchanging a single taxsim.f

Follow the [export and import steps](doc/GITHUB.md#working-in-one-taxsimf)
to join the files from a named commit such as `origin/main`. Keep the full
commit ID and the SHA-256 of the exported `taxsim.f` with the file.

Keep the current splitter checked out. Set `work` to the printed exchange
directory and save the edit there as `returned.f`. The first split in the
guide runs `python3 tools/split.py "$work/returned.f" "$work/candidate"`.
Each split needs a new destination.
The splitter requires one row per top-level program unit in `tools/units.tsv`.
Internal procedures after `contains` stay with their host. It reads fixed-form
statements through column 72 and rejects unsupported constructs such as
interfaces, include statements and semicolons in the statement field.

Rejoin the candidate files and compare the bytes with the returned file.
Split again, compare the two directories and review the changes state by
state before replacing `src/`. Then build and run the tests.

CI checks that `tools/units.tsv` matches the `src/` it builds. For every
file to round-trip byte for byte, end each file but the last with a newline,
and put blank lines and comments between two units at the top of the second
unit's file.

A file from Dan's own source can hold routines that the published `taxsim.f`
never contained and `src/` doesn't have. The splitter stops on each one. Add a
row for it by hand, or remove the routine if TAXSIM doesn't call it.

## Changing the code

1. Change the files in `src/`. A new external routine needs a row in
   `tools/units.tsv` with its name, a tab and its filename. CI fails without it.
2. Run `tools/build.sh && python3 tests/run.py`. The run fails and lists every changed value.
3. If every change is intended, run `python3 tests/run.py --update` and commit the source change with the new `tests/expected` files.
4. Add a changelog fragment, such as `changelog.d/<branch>.fixed.md`, with one line saying what changed ([changelog.d/README.md](changelog.d/README.md)). CI fails a pull request into main that changes `src/` or `tools/build.sh`, or changes or removes a `tests/expected` file, without one.

CI builds Linux, macOS and Windows executables for branch pushes, pull requests
and `v` tags. It uploads each binary as a workflow artifact. On a `v` tag push,
one job attaches all three to a GitHub Release after the three builds, the Linux
tests and the bounds check pass, and after the tag matches the version the
fragments give.

## Versions

We give TAXSIM [semantic versions](https://github.com/semver/semver/blob/f99d5485190a47c0863949e7da810a5553e0ed4d/semver.md)
on its CSV interface, starting at 1.0.0 ([#257](https://github.com/PolicyEngine/taxsim/issues/257)).
We raise the major version when we remove or redefine a column or an
option, the minor when we add an optional column, option, year or state,
and the patch when we correct a calculation. The two date tags,
`v2026.12.06` and `v2026.12.08`, predate versioning.

`tools/version.py` reads the fragments added since the last release, the
highest `vX.Y.Z` tag on an earlier commit in the history, and gives the
next version; with none added since, it gives none. A tag on the commit
itself doesn't count, so on a commit just tagged it gives that tag's
version again. A release's fragments stay at HEAD as they were. We release from one line
and tag releases on main after merging. To bring in a fix from a release
on another branch, cherry-pick it with a fragment of its own: the script
fails on a commit whose history holds a release that the last release
doesn't, and the check on a pull request into main fails on a change
that brings in a release its base lacks.

The `version` CI job runs the script's tests, then writes that version
to the run summary and to the `version` artifact: `version.json`,
`release-notes.md` and `moved-rows.csv`. It writes none of them if a
fragment, a tag or a case file breaks the rules here or in
[changelog.d/README.md](changelog.d/README.md). A case file must be
rectangular CSV with a `taxsimid` column, no empty lines, and quotes
only in quoted fields. On a pull request into main, the job then checks
for a new fragment, so a pull request that needs one, or that removes or
renames an unreleased fragment, gets the artifact and then fails. A pull
request into another branch skips that check; the branch needs its
fragments when it merges into main. CI also runs when a pull request's
base changes, so one retargeted to main gets the check. [tests/test_version.py](tests/test_version.py) holds the
cases.

For the notes, `tools/version.py` compares `tests/expected` with the last
release. Before the first release, or when the last release holds no
`tests/expected`, it compares with the date tag with the latest date that
does, now `v2026.12.08`; with neither, it still checks HEAD's case files.
`moved-rows.csv` gives the old and new value of each result that moved,
and names each row we added or removed. Rows that share a taxsimid, as in
a run over all states, pair first with identical rows, then with rows of
the same year and state in file order, then in file order. Its
`occurrence` column says which of those rows a line means, counting from
1 in the old file for a removed row and in the new file otherwise; it is
blank for a taxsimid on one row. The notes escape unusual characters in
case file names, so two such names can read alike there;
`moved-rows.csv` keeps the exact names.

We tag a release with a lower-case `v` and the version the fragments give, or a
pre-release of it in lower case such as `v1.0.0-rc.1`, in at most 32
characters after the `v`. Major versions stay below 1000, since
`tools/version.py` reads `v1000` and up as date tags. CI rejects any
other `v` tag, including one with a slash, and publishes no Release for
it. Just before it publishes, the release job checks that the tag still
names the commit CI built, and marks the Release as Latest only if no
stable tag is higher, so rerunning an older release leaves Latest alone.
Release jobs run one at a time across tags, in the order they start
waiting.
The repository's Release tags ruleset blocks moving or deleting a `v`
tag without a slash, which covers every tag CI accepts, so a tag can't
move between that check and publication.
If publication fails partway, check the Releases page, since a Release
may be live without all its files.

These checks cover a tag push that runs this workflow. GitHub starts no
workflow for tags when one push carries more than three, and a tag on a
commit from before versioning runs that commit's own workflow, which can
publish a Release after the builds and the bounds check alone. After
tagging an older commit, as for
[#257](https://github.com/PolicyEngine/taxsim/issues/257), check the
Releases page.

Check the version before you tag, since a rejected tag stays until it's
deleted. A rejected `v` tag with a slash falls outside the Release tags
ruleset and deletes as usual. To delete any other, a ruleset admin adds
just that tag to the ruleset's exclusions, deletes it, then removes the
exclusion, so the other tags stay protected. Delete it before you push
another: `tools/version.py` takes the highest earlier `vX.Y.Z` tag in
the branch's history as the last release and stops when the branch holds
a lower one outside that release's history, and the release job ranks
Latest among all stable tags, whether or not CI accepted them.

The version probe's first lines give Dan's stamp, then the build's release and commit:

```text
$ printf 'version\n' | build/taxsim
 TAXSIM: Version of  2026120313
 TAXSIM: Release: none
 TAXSIM: Commit: <the full commit SHA>
```

`tools/build.sh` writes both. It takes the release from
`TAXSIM_RELEASE`, which CI sets to the tag's version when it builds the
Linux, macOS and Windows executables from a `v` tag, and writes `none`
otherwise. It takes the commit from the checkout's HEAD, whatever
`GIT_DIR` or `GIT_WORK_TREE` say. It compares the joined `src/*.for`
files it compiles, and itself, with HEAD's copies byte for byte,
ignoring carriage returns (a Windows checkout's line endings). When they
differ, or a source isn't HEAD's, it adds `-dirty` and writes release
`none`. Run one build at a time in a checkout: two at once share
`build/taxsim.f`, so one can compile or label the other's source. The label tells builds apart; it trusts the checkout's git
repository and isn't a signature.
[tests/test_build_tools.py](tests/test_build_tools.py) holds the cases.
When it runs outside the top of a git checkout, as in a copy extracted
from an archive, or in a checkout with SHA-256 commits, it writes commit
`unknown`. An executable compiled without `tools/build.sh` prints
`unknown` for both.

The executable holds one build stamp, the one in `src/cdates.for`, since
policyengine-taxsim rejects an executable that holds none or several. On
every platform, CI runs `tools/check_build.sh`, which checks the probe's
three lines and the stamp.
