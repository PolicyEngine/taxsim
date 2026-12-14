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
| `tests/cases/` | Input CSVs, one file per open `PolicyEngine/policyengine-taxsim` issue |
| `tests/expected/` | Snapshot of this build's output for each case |
| `tests/pe/` | PolicyEngine output for each case (for comparison only) |
| `tests/run.py` | Runs the cases, fails on any change from the snapshot, and counts rows that agree with PolicyEngine |

## Build and test

```bash
tools/build.sh          # needs gfortran (on macOS 27 with Homebrew: FC=gfortran-14 MACOSX_DEPLOYMENT_TARGET=15.0)
python3 tests/run.py
```

`cat src/*.for` rebuilds a program that gives the same output as Dan's
`taxsim.f` on all 255 batches (15,000 records) of the PolicyEngine CPS census.

## CSV options

The header names the columns for the run. Each row starts with the run's
defaults and applies `opt1`/`opt1v`, then `opt2`/`opt2v`. A zero option
number leaves that pair unused. To use an option on several rows, repeat it
on each one. Settings selected by option 30 also apply only to that row.
An omitted or zero `mtr` selects the default of 85 (taxpayer wages).

## Exchanging a single taxsim.f

Follow the [export and import steps](doc/GITHUB.md#working-in-one-taxsimf)
to join the files from a named commit such as `origin/main`. Keep the full
commit ID and the SHA-256 of the exported `taxsim.f` with the file.

Start the import from that commit. Run
`python3 tools/split.py returned.f build/candidate` with a new destination.
The splitter requires each unit in `tools/units.tsv` exactly once and rejects
unknown units. Rejoin the candidate files and compare the bytes with the
returned file. Split again, compare the two directories and review the changes
state by state before replacing `src/`. Then build and run the tests.

A file from Dan's own source can hold routines that the published `taxsim.f`
never contained and `src/` doesn't have. The splitter stops on each one. Add a
row for it by hand, or remove the routine if TAXSIM doesn't call it.

## Changing the code

1. Change the files in `src/`. A new subroutine or function needs a row in
   `tools/units.tsv`: its name, a tab and the file it is in. CI fails without it.
2. Run `tools/build.sh && python3 tests/run.py`. The run fails and lists every changed value.
3. If every change is intended, run `python3 tests/run.py --update` and commit the source change with the new `tests/expected` files.

CI builds Linux, macOS and Windows on every push and uploads the executables as
run artifacts. A version tag also attaches them to a GitHub Release.
