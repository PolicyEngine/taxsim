# Build: New Mexico 1997-2009: itemizers keep the deduction for state income tax

Repository: PolicyEngine/taxsim (public), a Fortran program that computes US federal and state income tax from a CSV file. Start from commit `6283a4005f43532f491f1251a65d415f36e35005`, which is on `main`.

You may use helper agents. If you or a helper was stopped, refused or left a part out, say so in the first lines of the report, with the part's name.

The only files you may change are `src/32nm.for`, `changelog.d/fix-new-mexico-itemized-state-tax-1997-2009.fixed.md`, `tests/cases/` and `tests/expected/`.

Line numbers are from an earlier `main` and may be off. "Now" was measured there too. "Should be" was worked out by hand from the law. If your result differs from it by more than a cent, find out why and put it in the report. Don't change the code to fit a number.

**The bar:** no return may end further from the law than at the base commit, apart from the default mode's smoothing. Correcting one of two faults that offset each other makes some returns worse: look for the second one, and repair it if it is on the same lines and the law here settles it. Otherwise keep the base's result for those returns, or name the kind with its count, its largest amount and one example. Where the law is unsettled, keep the base's result exactly.

**Rounding, settled for the whole program:** an income is rounded once, from the unrounded amount: to cents by default, to whole dollars with option 88 where the form does. An exact half goes up. Limits are tested in whole cents, without the $.001 dividend that TAXSIM adds to every return. Use the shared functions in `src/misc.for`: `rndup`, `wcent`, `wdollar`, `bandtop`, `overcent`. `cleanfagi(d,c)` gives federal income without that dividend. With option 79, federal amounts belong to the federal year `int(d(101))`. With option 49, the amount in the named slot is out of federal income, so nothing may subtract it a second time.

## The fault: PolicyEngine/taxsim#1151, New Mexico 1997-2009: itemizers lose the deduction for state income tax, which the law first took away in 2010

Through 2009 New Mexico let itemizers deduct the full federal amount, including state income tax. The rule that takes state income tax out starts in 2010. TAXSIM applies it in every year, so itemizers pay too much: $430.66 for a couple with $125,000 of wages in 2002, and $93.95 for a single person with $60,000 in 2006.

```csv
taxsimid,year,state,mstat,page,sage,depx,age1,pwages,swages,mortgage,proptax,idtl
401,1999,32,1,40,0,1,10,80000,0,12000,2000,2
402,2002,32,2,40,40,0,0,70000,55000,24000,0,2
403,2006,32,1,40,0,0,0,60000,0,15000,0,2
404,2006,32,1,40,0,0,0,60000,0,4000,0,2
405,2009,32,2,40,40,0,0,80000,70000,20000,4000,2
406,2010,32,1,40,0,0,0,60000,0,15000,0,2
407,2006,32,1,40,0,0,0,60000,0,0,0,2
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 401 | 1999 head of household, child of 10, wages $80,000, mortgage interest $12,000, property tax $2,000 | 3,392.50 | 3,144.11 |
| 402 | 2002 joint, wages $70,000 and $55,000, mortgage interest $24,000 | 5,882.00 | 5,451.34 |
| 403 | 2006 single, wages $60,000, mortgage interest $15,000 | 1,866.60 | 1,772.65 |
| 404 | 2006 single, wages $60,000, mortgage interest $4,000 | 2,449.60 | 2,326.31 |
| 405 | 2009 joint, wages $80,000 and $70,000, mortgage interest $20,000, property tax $4,000 | 5,408.30 | 5,155.67 |
| 406 | Control: 2010 single, wages $60,000, mortgage interest $15,000 | 1,746.65 | 1,746.65 |
| 407 | Control: 2006 single, wages $60,000, standard deduction | 2,388.65 | 2,388.65 |

Measured on main at `66eba7be`. The right figures are worked by hand.

Row 403, step by step:
- TAXSIM's taxable income is 60,000 - 15,000 - 3,300 = 41,700. Tax is 504.50 on the first 16,000 and 5.3% of the other 25,700, or 1,866.60.
- By the form, the state tax T is part of the itemized deductions, so taxable income is 41,700 - T.
- T = 1,866.60 - 5.3% x T, so T = 1,866.60 / 1.053 = 1,772.65.

In row 404 the mortgage interest alone is less than the federal standard deduction of $5,150. State income tax brings the total above it, so the return itemizes.

**Law**
- [Senate Bill 10 of the 2010 special session](https://www.nmlegis.gov/Sessions/10%20Special/final/SB0010.pdf), section 7, amends section 7-2-2. Itemized deductions are now counted "less the amount of state and local income and sales taxes included in the taxpayer's itemized deductions". Section 14 applies it to taxable years beginning on or after January 1, 2010.
- [2006 PIT-1 instructions](https://realfile.tax.newmexico.gov/2006pit-1-ins.pdf), line 8: "Enter your allowable federal itemized deductions from Form 1040 line 40". The instructions for [1997](https://realfile.tax.newmexico.gov/1997pit-1-ins.pdf), [1998](https://realfile.tax.newmexico.gov/1998pit-1-ins.pdf), [1999](https://realfile.tax.newmexico.gov/1999pit-1-ins.pdf), [2001](https://realfile.tax.newmexico.gov/2001pit-1-ins.pdf), [2002](https://realfile.tax.newmexico.gov/2002pit-1-ins.pdf) and each year to [2009](https://realfile.tax.newmexico.gov/2009pit-1-ins.pdf) ask for the federal amount in the same way.
- [2010 PIT-1 instructions](https://realfile.tax.newmexico.gov/2010pit-1-ins.pdf): line 8 asks for the "state and local income or general sales tax deduction claimed on line 5, federal Form 1040, Schedule A".

**Code**
- `src/32nm.for`, lines 460 to 494 (`nmtax77`), work out the 2010 rule's reduction for every itemizer, whatever the year. Line 494 is `xitded = c(24)-xline10`.
- Through 2009 it should be `xitded = c(24)`.

**Not settled**
- I haven't read the law or forms for years before 1997. The code does the same there.
- The 2000 instructions aren't at the department's usual address. 1999 and 2001 agree.
- I used TAXSIM's own rate schedules.

## More for this build

#1124 merged since the issue was written and changed `src/32nm.for`. Read its lines first. Look hard at option 79 with a federal year from 2010 or before 1997, at federal returns that deduct sales tax, and at the $10,000 federal limit from 2018.

## Tests

- New file `tests/cases/new-mexico-itemized-state-tax-1997-2009.csv` with every row above, controls included, renumbered from 1, under one header with all the columns used and no blank last column. Add each row that has no option again with option 88 (`opt1` 88, `opt1v` 1), rows a cent to each side of each limit named here, and rows with losses, a spouse, dependents and options 49 and 79 where they reach the changed lines. Put the arithmetic in comments, worked out before you run the program.
- `changelog.d/fix-new-mexico-itemized-state-tax-1997-2009.fixed.md`: one or two plain sentences for users, true for every return.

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
- **Sweep.** 20,000 more random returns across 1977-2025, all states and all filing statuses. Only New Mexico returns for 1997 to 2009 state law that itemize, with what follows from that on the return, may change.

If a check already fails on the base commit, say so and leave it.

## The pull request

A new branch `claude/new-mexico-itemized-state-tax-1997-2009`, base `main`, a draft. Title: New Mexico 1997-2009: itemizers keep the deduction for state income tax

You write the body. Its first line is `**Agent-written for Max**, by Claude Code for Max Ghenis.` Then, in short plain sentences: what was wrong and for whom; the CSV rows in a code block and a table with the amounts now and right; the law with the links from this brief; your counts; what gets worse, with count, largest amount and an example, or that nothing does; every row of an existing expected file that moves, with the reason; what stays open. Then `Fixes #1151`. Its last line is `🤖 Generated with [Claude Code](https://claude.com/claude-code)`. US spelling, sentence case, no em dashes, and nothing about prompts, sessions or reviews.

## Hand back

- One commit with the fix, its case file and its expected files, every expected file that moves included. Remove `build/` and `tools/__pycache__` first.
- A report: each row before and after; what you changed and why; the arithmetic; the counts of both comparisons; every command with its result, failures included; what you didn't run; and other defects, one line each with a row.
- If part of the fix turns out to be wrong or impossible as described, leave that part out and say why. Don't build something else instead.

Make no full repository copy: read single files with `git show`, add a worktree to an existing clone, or clone with `--depth 1 --single-branch`.

## Working alone in the cloud

- A new function or subroutine needs its own line in `tools/units.tsv` (its name, a tab, its file). For that you may change that file too.
- Nobody can answer questions. Push `claude/new-mexico-itemized-state-tax-1997-2009` after each finished step, so that nothing is lost, and open the draft pull request as soon as the fix passes its own rows. Correct its description at the end.
- Push to no other branch, merge nothing, mark nothing ready and write no comments.
- **Your last message holds at most 1,800 characters:** the pull request's number and head commit, whether every check passed, the counts of returns that end further from the law with the largest amount, and what you left out. Everything else belongs in the description, which doesn't mention reviews, prompts or sessions.
- Print only the lines you need: no whole files, long lists or full logs.
