# Build: Mississippi: child care credit at exactly $50,000, and self-employed people with a federal year before 1990

Repository: PolicyEngine/taxsim (public), a Fortran program that computes US federal and state income tax from a CSV file. Start from commit `6283a4005f43532f491f1251a65d415f36e35005`, which is on `main`.

You may use helper agents. If you or a helper was stopped, refused or left a part out, say so in the first lines of the report, with the part's name.

The only files you may change are `src/25ms.for`, `changelog.d/fix-mississippi-care-limit-and-self-employment.fixed.md`, `tests/cases/` and `tests/expected/`.

Line numbers are from an earlier `main` and may be off. "Now" was measured there too. "Should be" was worked out by hand from the law. If your result differs from it by more than a cent, find out why and put it in the report. Don't change the code to fit a number.

**The bar:** no return may end further from the law than at the base commit, apart from the default mode's smoothing. Correcting one of two faults that offset each other makes some returns worse: look for the second one, and repair it if it is on the same lines and the law here settles it. Otherwise keep the base's result for those returns, or name the kind with its count, its largest amount and one example. Where the law is unsettled, keep the base's result exactly.

**Rounding, settled for the whole program:** an income is rounded once, from the unrounded amount: to cents by default, to whole dollars with option 88 where the form does. An exact half goes up. Limits are tested in whole cents, without the $.001 dividend that TAXSIM adds to every return. Use the shared functions in `src/misc.for`: `rndup`, `wcent`, `wdollar`, `bandtop`, `overcent`. `cleanfagi(d,c)` gives federal income without that dividend. With option 79, federal amounts belong to the federal year `int(d(101))`. With option 49, the amount in the named slot is out of federal income, so nothing may subtract it a second time.

## The fault: PolicyEngine/taxsim#1172, Mississippi from 2023: income of exactly $50,000 loses the child care credit

Mississippi's child care credit, 25% of the federal one, goes to people whose federal adjusted gross income isn't more than $50,000. TAXSIM adds a tenth of a cent of dividends to every return, so an income of exactly $50,000 counts as more. A parent with one child and $3,000 of care costs pays $150 too much. This happens with option 88 too.

```csv
taxsimid,year,state,mstat,page,depx,age1,pwages,childcare,idtl,opt1,opt1v
3701,2023,25,1,35,1,5,50000,3000,2,0,0
3702,2023,25,1,35,1,5,50000,3000,2,88,1
3703,2025,25,1,35,1,5,50000,3000,2,0,0
3704,2023,25,1,35,1,5,49999.99,3000,2,0,0
3705,2023,25,1,35,1,5,50000.01,3000,2,0,0
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 3701 | 2023, one child, wages $50,000, care $3,000 | 1,355.00 | 1,205.00 |
| 3702 | The same with option 88 | 1,355.00 | 1,205.00 |
| 3703 | 2025, as row 3701 | 1,192.40 | 1,042.40 |
| 3704 | Edge: row 3701 less a cent | 1,205.00 | 1,205.00 |
| 3705 | Edge: row 3701 plus a cent | 1,355.00 | 1,355.00 |

Measured on main at `66eba7be`. The right figures are worked by hand.

Row 3701: 50,000 less the 3,400 deduction, the 8,000 head of family exemption and 1,500 for the child is 37,100. The tax is 5% of the 27,100 over 10,000, or 1,355. The federal credit is 20% of 3,000 = 600, and Mississippi's is 25% of that, 150.

**Law.** [House Bill 1671 of 2023](https://billstatus.ls.state.ms.us/documents/2023/html/HB/1600-1699/HB1671SG.htm): the taxpayer must "have an adjusted gross income for such return of not more than Fifty Thousand Dollars". The act is in force from January 1, 2023. I didn't look for later changes.

**Code, `src/25ms.for`, line 342.** `c(2).le.50000d0` tests federal income with the $.001 in it. Compare whole cents without it. Line 213 has the same test, in a routine that never runs for these years.

## The fault: PolicyEngine/taxsim#1173, Mississippi with a federal year before 1990: half of the self-employment tax is counted as income

Since 1990 the federal return deducts half of the self-employment tax. Mississippi didn't allow that deduction until 2017, so TAXSIM adds it back. It also adds it back for 1977 to 1989, when the federal return had no such deduction. Self-employed people in those years are taxed on income they never had. In row 3601 someone with $20,000 of business income in 1985 is taxed on $21,180 and pays $59 too much.

With option 79, state law from 2022 and a federal year before 1990 have the opposite fault: Mississippi's own deduction for half of the tax is missing (row 3605).

```csv
taxsimid,year,state,mstat,page,sage,pwages,swages,psemp,idtl,opt1,opt1v
3601,1985,25,1,40,0,0,0,20000,2,0,0
3602,1980,25,1,40,0,0,0,20000,2,0,0
3603,1989,25,1,40,0,0,0,20000,2,0,0
3604,1985,25,2,40,40,0,20000,20000,2,0,0
3605,1986,25,1,40,0,0,0,20000,2,79,39
3606,1990,25,1,40,0,0,0,20000,2,0,0
3607,1985,25,1,40,0,20000,0,0,2,0,0
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 3601 | 1985, single, business income $20,000 | 494.00 | 435.00 |
| 3602 | 1980, the same | 480.40 | 448.00 |
| 3603 | 1989, the same | 500.10 | 435.00 |
| 3604 | 1985, joint, business income $20,000 and wages $20,000 | 1,114.00 | 1,055.00 |
| 3605 | 1986 return with the law of 2025 | 74.80 | 20.68 |
| 3606 | Control: 1990 | 435.00 | 435.00 |
| 3607 | Control: 1985, wages $20,000 | 435.00 | 435.00 |

Measured on main at `66eba7be`. The right figures are worked by hand.

Row 3601: 20,000 less the 2,300 standard deduction and the 6,000 exemption is 11,700. The tax is 150 + 200 + 5% of 1,700 = 435. TAXSIM adds half of the 11.8% self-employment tax, 1,180, and 5% of that is 59. In row 3605 half of the 12.3% tax, 1,230, comes off. That leaves 10,470, and the tax is 4.4% of the 470 over 10,000.

**Law.** [26 U.S.C. 164(f)](https://www.law.cornell.edu/uscode/text/26/164) allows the deduction of "one-half of the taxes imposed by section 1401". It came with Public Law 98-21, "applicable to taxable years beginning after Dec. 31, 1989". A return for an earlier year has nothing to add back. The years of Mississippi's own deduction (from 2017, in full from 2019) are those already in TAXSIM. I didn't read a new source for them.

**Code, `src/25ms.for`**
- Lines 62 to 65 (`mstax77`): set `halfse` to zero when the federal year, `d(101)`, is before 1990. The deductions for 2017 to 2021 below are then right too.
- `mstax22`, where `agi` is first set: take off `.5*c(175)` when `d(101)` is before 1990.
- `splitagi` also takes half of the tax off each spouse in those years. That moves income between spouses, but not their total.
- Pull request #1065 allows for this fault in some 1977 and 1978 returns, with its `seover`. If it merges first, take that allowance out with this change.

## More for this build

#1065 merged since the issues were written and changed the first rate bracket of 1977 to 1981 and what itemizers deduct before 1996. Work the "should be" amounts out again under the code as it is now, and say in the report which ones changed.

## Tests

- New file `tests/cases/mississippi-care-limit-and-self-employment.csv` with every row above, controls included, renumbered from 1, under one header with all the columns used and no blank last column. Add each row that has no option again with option 88 (`opt1` 88, `opt1v` 1), rows a cent to each side of each limit named here, and rows with losses, a spouse, dependents and options 49 and 79 where they reach the changed lines. Put the arithmetic in comments, worked out before you run the program.
- `changelog.d/fix-mississippi-care-limit-and-self-employment.fixed.md`: one or two plain sentences for users, true for every return.

## How to work

1. **Compiler.** Install gfortran (`apt-get install -y gfortran`), then build with `./tools/build.sh`.
2. **Before you change anything,** build the base commit and keep that program outside the repository, for example as `/tmp/base-taxsim`. Run every row in this brief on it. If a "now" value differs from the brief, say so in the report before you go on.
3. **Smallest change.** Fix the rows in this brief and nothing else. If you find another defect, leave it and give it one line in the report: file and line, input row, the value now, the value you think is right.
4. **The law is in this brief.** You may read official government sites to check it, but no archive copies. Don't rely on memory for a rate, a limit or a rule. If something you need isn't here or in the repository, leave that part out and say so.
5. **Two modes.** Option 88 (`opt1=88,opt1v=1`; option 30 sets it too) follows the form's steps exactly. The default mode smooths some steps on purpose.
6. **Style.** Fixed-form Fortran as in the file around it: added lines at most 72 columns, no tabs, no trailing spaces, no semicolons, no Unicode. Comments are short and say why.
7. **Tests.** The first line of a case file must be the header; comment lines (`#`) come after it. An expected file has the same name under `tests/expected/`; copy the format of an existing one. Work out each expected value from the law in this brief, show the arithmetic for one row of each kind in the report, and only then compare it with the program. Don't change an existing expected value unless this brief's rule changes it; list each one you change, with the old value, the new value and the reason.

## Checks

Run these one after the other, with at most four test processes:

- Four builds: `FFLAGS="-O0 -w"`, `FFLAGS="-O2 -ffp-contract=off -w"`, `FFLAGS="-O0 -w -ftrapv"` and `FFLAGS="-O0 -w -fcheck=bounds"`, each with `./tools/build.sh <output>`, and `python3 tests/run.py <output>` on each.
- `python3 tests/bounds.py` on the `-fcheck=bounds` build.
- `python3 -m unittest discover -s tests -p 'test_*.py'` and `python3 tests/tablki_check.py`.
- `./tools/uninit_check.sh`, with the `-O0` program at `build/taxsim`.
- **The law, apart from the program.** Write this state's rules from this brief in Python and compare them with the base program and with yours on 20,000 made-up returns of the years concerned, with a fixed seed: incomes at each limit and a cent to each side, losses, spouses, ages at each limit, dependents, and options 49, 79 and 88. Count the returns that end further from the law than at the base, by kind, with the largest amount.
- **Sweep.** 20,000 more random returns across 1977-2025, all states and all filing statuses. Only Mississippi returns with child care expenses from 2023, and with self-employment income where the federal year is before 1990, may change.

If a check already fails on the base commit, say so and leave it.

## The pull request

A new branch `claude/mississippi-care-limit-and-self-employment`, base `main`, a draft. Title: Mississippi: child care credit at exactly $50,000, and self-employed people with a federal year before 1990

You write the body. Its first line is `**Agent-written for Max**, by Claude Code for Max Ghenis.` Then, in short plain sentences: what was wrong and for whom; the CSV rows in a code block and a table with the amounts now and right; the law with the links from this brief; your counts; what gets worse, with count, largest amount and an example, or that nothing does; every row of an existing expected file that moves, with the reason; what stays open. Then `Fixes #1172, Fixes #1173`. Its last line is `🤖 Generated with [Claude Code](https://claude.com/claude-code)`. US spelling, sentence case, no em dashes, and nothing about prompts, sessions or reviews.

## Hand back

- One commit with the fix, its case file and its expected files, every expected file that moves included. Remove `build/` and `tools/__pycache__` first.
- A report: each row before and after; what you changed and why; the arithmetic; the counts of both comparisons; every command with its result, failures included; what you didn't run; and other defects, one line each with a row.
- If part of the fix turns out to be wrong or impossible as described, leave that part out and say why. Don't build something else instead.

Make no full repository copy: read single files with `git show`, add a worktree to an existing clone, or clone with `--depth 1 --single-branch`.

## Working alone in the cloud

- A new function or subroutine needs its own line in `tools/units.tsv` (its name, a tab, its file). For that you may change that file too.
- Nobody can answer questions. Push `claude/mississippi-care-limit-and-self-employment` after each finished step, so that nothing is lost, and open the draft pull request as soon as the fix passes its own rows. Correct its description at the end.
- Push to no other branch, merge nothing, mark nothing ready and write no comments.
- **Your last message holds at most 1,800 characters:** the pull request's number and head commit, whether every check passed, the counts of returns that end further from the law with the largest amount, and what you left out. Everything else belongs in the description, which doesn't mention reviews, prompts or sessions.
- Print only the lines you need: no whole files, long lists or full logs.
