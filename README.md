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

## Past versions

Past TAXSIM source is on five branches, one commit for each file date, so
`git log` and `git diff` show what changed. The notice above covers them too.

| Branch | Contents |
|---|---|
| [`history/taxsimtest`](https://github.com/PolicyEngine/taxsim/tree/history/taxsimtest) | 61 complete programs, January 2023 to December 2026, from the same first commit as `main` |
| [`history/ftp`](https://github.com/PolicyEngine/taxsim/tree/history/ftp) | 160 complete programs from NBER's ftp server, June 2009 to September 2021; the tax code doesn't change after January 2019 |
| [`history/parts`](https://github.com/PolicyEngine/taxsim/tree/history/parts) | Federal, state, web calculator and sales tax files, June 1999 to February 2026 |
| [`history/web`](https://github.com/PolicyEngine/taxsim/tree/history/web) | The same kinds of files from NBER's web server, January 2009 to February 2026 |
| [`history/ishapiro`](https://github.com/PolicyEngine/taxsim/tree/history/ishapiro) | Federal and state files from Inna Shapiro's directory at NBER, May 1999 to February 2023 |

[What changed in past TAXSIM versions](doc/history/README.md) describes the changes
in 200 of the complete programs, one page a year.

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
| `tests/test_version.py`, `tests/test_build_tools.py` | Test the version, build and release scripts on small git repositories and fixtures |
| `tests/last_column.py` | Checks that a release names the results' last column after its version |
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

Build with `tools/build.sh`, not `gfortran` alone. It adds
`-fdefault-real-8 -fdefault-double-8`, which store constants such as `.153`
in double precision. Without them, 15.3% is 15.2999997% and some results
are off by a cent or more.

An ordinary case fails on any stderr. For expected deduction convergence
warnings in `tests/cases/<name>.csv`, add `tests/expected/<name>.stderr`.
The runner requires an exact match, including whitespace. Only the
`TAXSIM warning: no convergence after 21 passes` lines from `src/tcalc2.for`
can be saved. An expected rejection must exit with status 1 and print only
`STOP 1` on stderr. Any stop diagnostic on a successful case or any gfortran
floating-point note fails, even with a snapshot or during `--update`.

To see a single case's stderr, rerun it with stdout discarded.

```bash
build/taxsim < tests/cases/de-dependents.csv >/dev/null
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

## Inputs and options

We correct TAXSIM's calculations, but we don't add input columns, options or
option values. A pull request can fix what an existing option does, including
in years and states where it does nothing yet.

Some tax rules depend on facts that TAXSIM has no column for. For example,
[federal law](https://www.govinfo.gov/content/pkg/PLAW-119publ21/pdf/PLAW-119publ21.pdf)
allows deductions for tips and overtime pay in tax years 2025–2028. TAXSIM has
no column for either, so it leaves both deductions out.
[PolicyEngine](https://policyengine.org/us) calculates both. Issues labeled
[`needs new input`](https://github.com/PolicyEngine/taxsim/issues?q=is%3Aissue+label%3A%22needs+new+input%22)
describe other facts like these.

## CSV options

The header names the columns for the run. Each row starts with the run's
defaults and applies `opt1`/`opt1v`, then `opt2`/`opt2v`. A zero option
number leaves that pair unused. To use an option on several rows, repeat it
on each one. Option numbers must be integers from 0 through 100. Option
values can be fractional. Settings selected by option 30 also apply only
to that row.
An omitted or zero `mtr` selects the default of 85 (taxpayer wages).

Massachusetts paid its [Chapter 62F refund](https://www.mass.gov/audit/audit-of-the-determination-of-whether-net-state-tax-revenues-exceeded-allowable-state-tax-revenues-0)
in 2022 at 14.0312% of 2021 liability. TAXSIM uses one return at a time.
By default (option 27 = 0), it estimates the refund from 2022 liability
on the 2022 return. Use option 27 = 1 to calculate and report the refund
on the 2021 return, or 2 to omit it. Option 30 selects mode 1.

From 1999 Massachusetts taxes interest from its own banks with wages and
other interest with dividends. The input doesn't say which it is. TAXSIM
taxes `intrec` as interest from a Massachusetts bank. In 2001 gifts to charity
could reduce that interest. Since the deduction for gifts returned in 2023,
TAXSIM keeps it from reducing `intrec`, because the interest could come from
another bank.

For Idaho's [two 2022 rebates](https://legislature.idaho.gov/statutesrules/idstat/Title63/T63CH30/SECT63-3024B/),
TAXSIM uses income tax before credits on the supplied return as an estimate
of 2020 Form 40 line 20. The CSV has no prior-year tax field. Changes to
current deductions can therefore change the estimate. Both rebates appear
in 2022 by default or in 2021 with option 27 = 1.

For 2022 Michigan paid [another 24%](https://www.legislature.mi.gov/documents/2023-2024/publicact/pdf/2023-PA-0004.pdf)
of the federal earned income credit, by [check in 2024](https://www.michigan.gov/taxes/2022eitc).
TAXSIM adds it to the 2024 return by default, worked out by 2022 law from
that return's income with everybody two years younger, or to the 2022
return with option 27 = 1. When only dependent counts are supplied, TAXSIM
retains those counts.

With option 89 positive, enter primary professional income in `rentpaid`
in place of `pprofinc`. The return then has zero rent expense. Keep
primary business income in `pbusinc` and property income in `otherprop`.
Option 89 reports the federal qualified business income deduction in
`siitax` and its marginal change in `srate`. Use `v32` and `staxbc` to
compare state AGI and tax before credits with a regular return.

Use `charcash` for gifts to public charities. TAXSIM assumes eligible
cash gifts and the 2020–21 qualified contribution election. Use
`charprop` for gifts of appreciated property. For federal tax, TAXSIM
applies a [30% AGI limit](https://www.law.cornell.edu/cfr/text/26/1.170A-8#d)
starting in 1970. In 1970–86, cash gifts count first toward the 50%
overall limit. [Massachusetts in 2001](https://malegislature.gov/Laws/SessionLaws/Acts/2001/Chapter136)
and from 2023 uses federally allowable gifts even when the federal return takes the
standard deduction.

Enter nonnegative amounts for the current year. TAXSIM does not track
carryovers between returns. Exclude those same gifts from `otheritem`,
which bypasses the percentage limits.

`page` is the taxpayer's age and `sage` the spouse's; 0 means that no age is
given. If a joint return gives only one of the two, TAXSIM takes the same age
for the other spouse, and counts the couple's pension as that of the spouse
whose age is given. Give both ages when you know them.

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

An age of 0 means that no age was given, so that dependent brings no federal
child tax credit, earned income credit or child care credit. For a child born
during the tax year, enter an age between 0 and 1, such as 0.5. Some states,
such as Indiana, Kansas and Utah, have rules for children born in the year.

Utah's at-home parent credit, $100 for a baby from 2000, needs such an age too.
TAXSIM assumes that a parent with at most $3,000 of wages and business profit
cares for the child at home full time, as the credit requires, even if there is
`childcare`. The law counts a business's gross income, which the input doesn't
have, so TAXSIM takes the profit and counts a loss as zero. Both can give the
credit to a family that the law leaves out, never the reverse.

From 1997, if you give ages, Pennsylvania's tax forgiveness counts every
dependent younger than the filer as a child, or on a joint return younger than
the older spouse. If neither filer's age is given, it counts only dependents
under 19. The form doesn't count a younger brother or sister, for example, but
the input can't show who the dependents are.

Use individual ages when a state cutoff falls inside a count band.
Alabama's 2021 federal deduction uses 2020 credit rules, but the 2021
`dep17` count cannot distinguish age 17 from age 16. Arizona's 2021
dependent credit counts everyone in `dep17` as under 17, so give ages
for a child of 17 there. New Mexico's
under-15 care credit uses the children identified by `dep13` or `dep6`
on count headers. Give ages to include 13- and 14-year-olds there.
Montana's child care deduction through 2023 is for dependents under 15 too.
On count headers it takes `dep17` or the next wider count, so give ages for
a child of 15 or 16 there. An age of 0 doesn't count, and TAXSIM can't know
that a dependent is disabled.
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

State tax needs a `year` of 1977 or later. For an earlier year, only
`state=0` with `statefip=0` or 57–86 is allowed.

`fica` includes employee and employer payroll taxes, self-employment tax
and Additional Medicare Tax. Its marginal rate, `ficar`, equals 100 times
the change in unrounded `fica` divided by the increase in the item selected
by `mtr`. The increase defaults to $0.01. A nonzero option 52 sets it in
dollars. CSV uses this increase for all three rates. The verbose report
(`idtl=5`) uses it for `ficar` and uses $1 for `frate`, `srate` and the
side-by-side calculations. Option 30 skips the increase and leaves all
three rates at zero. If a large increase changes which deduction is better,
the rates include the effect of that switch on both taxes.

For example, `mtr=86` selects the spouse's wages, `17` selects the taxpayer's
self-employment income and `70` selects long-term capital gains. With `mtr=11`,
the entire increase goes to the primary taxpayer unless the return is joint
(`mstat=2`). On joint returns, TAXSIM splits the increase in proportion to
each spouse's wages, or equally if total wages are zero. For example, a
$100 increase changes joint wages of −$1,000 and $1,000 to −$950 and $1,050.

State property and rent credits use the same [household income formula](src/00util.for)
before and after a marginal increase. Child care and other itemized expenses
do not increase income. Only positive net capital gains enter the shared
amount. Michigan applies its loss limit separately.

[`nonprop`](https://taxsim.nber.org/taxsim35/) combines several types of
income and adjustments, so the shared amount excludes it on both passes.
States account for it separately. [Wisconsin Schedule H, line 9i](https://www.revenue.wi.gov/TaxForms2021/2021-ScheduleH-inst.pdf#page=14)
and [D.C. Schedule H, line g](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/otr_2005_schedule_h.pdf#page=2)
count maintenance received. For 2021–25 Michigan credits, TAXSIM treats
positive `nonprop` as taxable alimony and leaves negative values out.
[MI-1040CR, pp. 27 and 32](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2021/MI1040CR-Instructions.pdf?hash=EDEF68E62473B152C7ED3198F9D026EE&rev=6b79251ae121408d957e78b5a43086a8#page=7)
includes taxable alimony on line 20 and allows specified adjustments on
line 30. The [Montana elderly credit](src/27mt.for) does the same from 1981,
because its household income counts alimony "without regard to loss" (now
[MCA 15-30-2337(9)](https://mca.legmt.gov/bills/mca/TITLE_0150/CHAPTER_0300/part_0230/section_0370/0150-0300-0230-0370.html)). From 1989, Georgia's
[retirement income exclusion](https://dor.georgia.gov/document/document/2023-it-511-individual-income-tax-booklet/download#page=39)
counts positive `nonprop` too, since its worksheet has lines for alimony and
other income. The input doesn't say which spouse owns it, so each
spouse of a couple counts half. From 2011, `scorp`
counts there as earned income, half of a couple's for each spouse, because the
worksheet puts S corporation income on line 2 if the filer or spouse takes a
material part in the business. The input cannot distinguish state tax refunds from alimony or deductible IRA
contributions from excluded net operating losses.

Pennsylvania doesn't tax positive `nonprop`, because its
[PA-40 instructions](https://www.pa.gov/content/dam/copapwp-pagov/en/revenue/documents/formsandpublications/formsforindividuals/pit/documents/2024/2024_pa-40in.pdf#page=8)
list alimony as not taxable. It counts only in the income that decides tax
forgiveness (Schedule SP, line 3). A state tax refund in `nonprop` counts there
too, which is an assumption: the schedule has no line for it.

TAXSIM leaves out Minnesota's property tax refund (Form M1PR) through 2023,
because it isn't on Form M1, and counts the homeowner's refund from 2024.
A negative `nonprop` lowers its household income and isn't added back: the form
adds back a loss carried forward or a retirement deduction, but not alimony
paid, and the input doesn't say which it is. All of `transfers` counts as cash
assistance.

`gssi` holds a couple's Social Security in one amount. For Montana couples who
file in two columns, TAXSIM assumes that it belongs to the only spouse of 65 or
older, or to the only spouse of 62 or older if both ages are given, and to each
spouse by half otherwise. An age of 40 counts as not given.

For Missouri couples, TAXSIM assumes from 2007 that Social Security belongs to
the only spouse of 62 or older, and by half to each if both are. If neither is,
and in earlier years, it goes to the only spouse of 55 or older, or by half to
each. Pensions belong to the only spouse of 55 or older, or by half to each
otherwise. If a joint return gives only one of the two ages, the pension is
that spouse's. Each spouse's exemptions and income follow this.

`pensions` also holds a couple's pensions in one amount. Where a state treats
each spouse's pension separately, TAXSIM usually gives all of it to the only
spouse of 55 or older, and half to each spouse otherwise. In Maryland, if only
one spouse is 65 or older, the pension is that spouse's. If it is really the
other spouse's, Maryland's tax usually comes out too low. If a joint return
gives only one of the two ages, the pension is that spouse's. If one spouse
in fact has the whole pension, an even split can give the state return two
exclusions where the law allows one.

West Virginia's deduction of up to $8,000 for a person of 65 or older counts
only that person's income. From 1987, TAXSIM assumes there that a couple's
Social Security belongs to the only spouse of 62 or older, and to each by half
otherwise. If it is the other spouse's, the deduction can be up to $8,000 too
large or too small.

For the [federal dependent standard deduction](doc/child-eitc-dep-229-189.md)
from 1987, TAXSIM treats positive `nonprop` as taxable nonwage fellowship
income. Negative values are adjustments to AGI and leave earnings intact.
Federal EIC earnings exclude both signs. A taxable state refund or alimony
received can therefore overstate the dependent deduction if entered as
positive `nonprop`. The CSV has no separate refund amount. Use `mtr=22`
to measure the effect of a taxable refund on a return without it.
Kansas's dependent worksheet and West Virginia's earned income exclusion
treat positive `nonprop` as unearned.

Use `mtr=62` for **deductible alimony paid**. This was an itemized
deduction through 1976 and has reduced AGI since
[1977](https://www.irs.gov/pub/irs-prior/i1040--1977.pdf#page=3).
TAXSIM has no agreement date. After 2018 this probe assumes an
[agreement that still qualifies](https://www.irs.gov/taxtopics/tc452).

For 1982–86, `mtr=58` increases `charcash` and `mtr=59` increases
`charprop`. `mtr=60` increases a second property amount, which has no
input column. All three count toward the
[nonitemizer deduction](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=25).
For 1972–78, `mtr=65` tests a political contribution as a credit on
standard returns and a deduction on itemized returns. From
[1979](https://www.irs.gov/pub/irs-prior/i1040--1979.pdf#page=3)
through 1986 both returns use the credit.

By default, TAXSIM compares two calculations and keeps the lower
combined federal and state income tax. A state credit alone can decide. In
2006–2020 and 2022–2024, and most often from 2018, itemizing a small sales tax
can raise New York's child credit for low-wage families while federal tax stays
the same. Option 51
set to 1 keeps the standard deduction. One calculation requests itemization. The
other starts with the standard deduction and can switch to itemization
as state tax feeds back into federal deductions. The refunds Oregon paid
apart from the return, in 1979 to 2007, don't count in the comparison
([details](doc/salt-rebates.md)). For Arizona from 2017
and Minnesota from 2018, the federal standard trial retains expenses for
the state's independent deduction election and keeps the federal return
on the standard deduction through every pass. For Minnesota in 1999–2017,
the federal standard trial retains current charitable gifts and stays
standard so nonitemizers can claim the Minnesota charitable subtraction.
Through 2012 Minnesota's rule applies only when current gifts exceed $500.
Federal rules can independently retain gifts. For example, a 2020 federal
return keeps cash gifts even with Minnesota law set to 2009.
For Missouri in 1977–2017 it also stays standard, so Missouri's payroll tax
deduction can't switch the federal return.
In D.C. the standard trial keeps the federal standard deduction through
every pass and retains actual expenses for Schedule H and for D.C.'s
independent deduction election through 1988.

In Alabama, Arkansas, Mississippi, Oregon and Wisconsin a third
calculation pairs the federal standard deduction with state itemized
deductions. TAXSIM keeps it only if it lowers the combined tax. See
[the years and sources](doc/state-election-699.md).

Option 51 set to 1 keeps the federal standard election through every
pass, including when medical bills or state tax exceed that deduction.
States with an independent election can still use those expenses.
The [1977–86 dependent calculation](doc/fed-1982-86-itemization.md)
still uses actual expenses to determine the unused zero bracket amount.

Option 51 set to 3 takes the larger deduction on the first run. In 2020 a
standard filer's cash gift can then add the unemployment exclusion, so TAXSIM
repeats the run and keeps that election, even if state tax rises enough to make
itemizing larger. Option 51 set to 4 keeps the first federal pass, which tests
AGI before the gift.

Option 30 sets option 51 itself, whatever the row says: to 3, or, for 2020
returns with a cash gift, to 0, so that TAXSIM compares both taxes.

Each calculation runs at least two passes and stops early only when
federal income tax, state income tax and the state tax deduction all
match the previous pass exactly. The default marginal rates use a
one-cent wage increase, so a $0.000001 tax error can shift a rate by
0.01 percentage points.

For D.C. Schedule H, TAXSIM assumes a filer reporting both rent and
property tax was renting on December 31. Only the rent share counts
toward the credit. The input has no year-end housing status.

At 21 passes TAXSIM keeps the last result. The odd limit preserves the
same side of a two-pass cycle as the original three passes. To allow for
floating-point roundoff, TAXSIM warns on stderr (Fortran unit 0) if any
of the three amounts changes by $0.00000001 or more between passes 20
and 21. The warning identifies the record number, `taxsimid`, year and
state. It appears once per record and can come from any of these calculations
or a marginal rate calculation. CSV output stays on stdout.

Set option 91 to a positive integer for a fixed number of passes without
early stopping or the 21-pass limit. For example, `opt1=91` and `opt1v=3`
run exactly three passes per choice. Option 30 still forces one pass
when set to 1 or higher.

Option 88 follows some printed steps where TAXSIM otherwise draws a line, such
as New York's tax table. It doesn't read every table. Federal tax, for example,
is still worked out at each income, and so is Idaho's. South Carolina's tables
are read only for 2009–2021.

## Investment interest

Use `mtr=57` with option 52 to measure the effect of an increase in gross
investment interest expense. Option 51 set to 2 requests itemization.
There is no CSV column for the expense itself, for expenses of earning
investment income, or for unused interest carried forward from another
year. You can step investment expenses separately with `mtr=63`.

The regular federal deduction is unrestricted through 1971.
In 1970–71 [Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1971.pdf)
counts deducted interest above net investment income as a preference.
In 1983–86 [Form 6251, line 2(e)](https://www.irs.gov/pub/irs-prior/f6251--1984.pdf)
allows Schedule A investment interest up to qualified net investment
income even when the regular return takes the zero bracket amount.

From 1972 through 1990, allowances or transition rules can permit a
deduction above investment income. From 1991, the deduction is limited
to net investment income. Beginning in 1993 only short-term gain remaining after long-term
losses counts. From 2003 TAXSIM treats dividends in the `dividends` column
as qualified and excludes them. It assumes no election to include net
capital gain or qualified dividends on Form 4952.

TAXSIM counts positive `otherprop` as portfolio income, such as royalties
or nonqualified dividends. This gives an upper bound because the column
can also contain passive rents or partnership income that does not qualify.
For itemizers, the allowed interest also reduces net investment income
on Form 8960 from 2013.

From 2012, New Jersey's deduction for business losses (Schedule NJ-BUS-2) reads
a loss in `otherprop` as a rental loss, so enter a capital loss on a sale in
`ltcg` or `stcg`. A loss from a trust or an ordinary loss on a sale gets a
deduction there that New Jersey doesn't give.

## Filing status (`mstat`)

Use `mstat=6` for married filing separately, with or without dependents.
TAXSIM has no input for spouses living apart, so a separate return with
dependents does not claim the earned income or dependent care credit.
A married person who qualifies as head of household under 26 U.S.C.
§ 7703(b) should use `mstat=1` and report the dependents in `depx`.
For New Mexico's capital gains deduction from 2003, TAXSIM assumes that a
separate filer's spouse has the same gain, because each spouse reports half
of community property income there. If the gain belongs entirely to the
filer and the spouse has none, the law allows half of the deduction that a
joint return with that gain would get.

Use `mstat=5` with at least one dependent for a qualifying surviving
spouse. Federal tax uses the joint rates and standard deduction
([26 U.S.C. §§ 1(a)(2), 2(a) and 63(c)(2)(A)](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/html/USCODE-2023-title26-subtitleA-chap1-subchapA-partI-sec2.htm))
with one personal exemption for the filer. Limits the law raises only for
a joint return stay at the unmarried amount, such as the child credit
threshold. A state calculation uses the joint amount where the state's law
or form gives it to a surviving spouse, and otherwise treats the return as
head of household, or as single where the state's law says so. Some
earlier years haven't been checked against the state's own form
([#820](https://github.com/PolicyEngine/taxsim/issues/820)).
`mstat=5` without a dependent stops the run.

For [Hawaii's renter and food credits](doc/hi-mn-ca-194-254.md#hawaii),
the CSV has no field for a separately filing spouse's income. TAXSIM
assumes the spouse files separately with zero income. A spouse's income
can change the credit or make the household ineligible.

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
3. If every change is intended, run `python3 tests/run.py --update`. This
   refreshes CSV snapshots and existing `.stderr` snapshots. Unexpected stderr
   still blocks the whole update.
4. Write one line saying what changed in a
   [changelog fragment](changelog.d/README.md), such as
   `changelog.d/fix-ny-2026-rates.fixed.md`. CI fails a pull request into main
   without one if it changes `src/` or `tools/build.sh`, or changes or removes
   a `tests/expected` file.
5. Commit the source change, the new `tests/expected` files and the fragment
   together.

Test income limits in whole cents. Where the law compares income with a limit
or a step, round income to the nearest cent before the comparison, in the
default mode and with option 88. One cent over the limit is over. Double
precision arithmetic can put income a tiny fraction of a cent off, and no
return shows less than a cent. Leave out the $.001 of dividends that TAXSIM
adds to every return. Where a form rounds to whole dollars first, option 88
follows the form. This rule covers the comparison only, not how to work out the
tax or credit. In default mode the
[1997–2023 Connecticut property tax credit](src/07ct77.for) is an example. So
is the [2020 Vermont renter rebate](src/46vt.for). One exception is
[Montana's credit for people of 62 or older](src/27mt.for): at $35,000 from 1998
and $45,000 from 2024 it compares whole dollars in default mode too.

Comparisons can run together. An update needs exclusive access to the snapshot
set, so a conflicting run exits immediately. `--update` refuses symbolic links
at `tests/expected` or anywhere inside it and hard-linked files in that tree.
Updating existing snapshots requires an atomic directory swap on Linux
(`renameat2`) or macOS (`renamex_np`) and a filesystem that supports it.
Windows builds can run comparisons, but
`--update` is unavailable on Windows.

CI builds Linux, macOS and Windows executables for branch pushes, pull requests
and `v` tags. It uploads each binary as a workflow artifact. On a `v` tag push,
one job attaches all three to a GitHub Release after the three builds, the Linux
tests and the bounds check pass, and after the tag matches the version the
fragments give.

## Versions

TAXSIM uses semantic versions on its input and results files. Version 1.0.0 is
the program of June 9, 2009, the first complete one NBER archived on its ftp
server. The version of December 3, 2026, the date of the program that main's
source comes from, is 74.0.1, and the next release will be 75.0.0.
[doc/PAST-VERSIONS.md](doc/PAST-VERSIONS.md) gives every past version's number.
The two releases from before versioning, `v2026.12.06` and `v2026.12.08`, carry
date tags, and CI now rejects a new date tag. To see which build you have, send
`version` to the executable:

```bash
printf 'version\n' | build/taxsim
```

The first three lines give Dan's build number, the release and the commit. The
two date releases, and any other build from before versioning, give the build
number but no release or commit.
[doc/VERSIONS.md](doc/VERSIONS.md) explains how we choose a version, make a
release and list the results that moved.
