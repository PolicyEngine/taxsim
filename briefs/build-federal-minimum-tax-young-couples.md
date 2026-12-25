# Build: Federal 2006-2017: a joint return never gets the minimum tax exemption for children

Repository: PolicyEngine/taxsim (public), a Fortran program that computes US federal and state income tax from a CSV file. Start from commit `6283a4005f43532f491f1251a65d415f36e35005`, which is on `main`.

You may use helper agents. If you or a helper was stopped, refused or left a part out, say so in the first lines of the report, with the part's name.

The only files you may change are `src/law87.for`, `changelog.d/fix-federal-minimum-tax-young-couples.fixed.md`, `tests/cases/` and `tests/expected/`.

Line numbers are from an earlier `main` and may be off. "Now" was measured there too. "Should be" was worked out by hand from the law. If your result differs from it by more than a cent, find out why and put it in the report. Don't change the code to fit a number.

**The bar:** no return may end further from the law than at the base commit, apart from the default mode's smoothing. Correcting one of two faults that offset each other makes some returns worse: look for the second one, and repair it if it is on the same lines and the law here settles it. Otherwise keep the base's result for those returns, or name the kind with its count, its largest amount and one example. Where the law is unsettled, keep the base's result exactly.

**Rounding, settled for the whole program:** an income is rounded once, from the unrounded amount: to cents by default, to whole dollars with option 88 where the form does. An exact half goes up. Limits are tested in whole cents, without the $.001 dividend that TAXSIM adds to every return. Use the shared functions in `src/misc.for`: `rndup`, `wcent`, `wdollar`, `bandtop`, `overcent`. `cleanfagi(d,c)` gives federal income without that dividend. With option 79, federal amounts belong to the federal year `int(d(101))`. With option 49, the amount in the named slot is out of federal income, so nothing may subtract it a second time.

## The fault: PolicyEngine/taxsim#1164, Federal 2006-2017: young couples are charged the minimum tax under a rule for children that skips joint returns

The federal minimum tax has a smaller exemption for children with unearned income: their earnings plus a few thousand dollars. The rule doesn't apply to a child who files a joint return. TAXSIM applies it to every joint return whose first spouse is under 24 (2008 to 2017) or under 18 (2006 and 2007). A couple of 22 with $10,000 of wages and $20,000 of unemployment benefits in 2012 is charged $3,393.00, and owes $1,050.00.

The false minimum tax also reaches West Virginia. From 2009 the state's homestead credit isn't for people who owe the federal minimum tax, so the couple in row 104 loses its $200 credit.

```csv
taxsimid,year,state,mstat,page,sage,depx,age1,pwages,swages,intrec,ui,proptax,idtl
101,2012,0,2,22,22,0,0,10000,0,0,20000,0,2
102,2017,0,2,22,22,1,1,15000,0,0,12000,0,2
103,2010,0,2,23,30,0,0,0,20000,0,15000,0,2
104,2012,49,2,22,22,0,0,10000,0,0,10000,1000,2
105,2012,0,2,22,22,0,0,20000,0,0,6950,0,2
106,2012,0,2,24,22,0,0,10000,0,0,20000,0,2
107,2018,0,2,22,22,0,0,10000,0,0,20000,0,2
108,2012,0,8,17,0,0,0,0,0,20000,0,0,2
```

| Row | Return | Column | Now | Should be |
|---|---|---|---:|---:|
| 101 | 2012 couple, both 22, wages $10,000, unemployment benefits $20,000 | `fiitax` | 3,393.00 | 1,050.00 |
| 102 | 2017 couple, both 22, one child, wages $15,000, benefits $12,000 | `fiitax` | -2,739.41 | -3,694.41 |
| 103 | 2010 couple, 23 and 30, wages $20,000, benefits $15,000 | `fiitax` | 1,358.00 | 830.00 |
| 104 | 2012 West Virginia couple, both 22, wages $10,000, benefits $10,000, property tax $1,000 | `fiitax` | 793.00 | 50.00 |
| 104 | The same return | `siitax` | 540.00 | 340.00 |
| 105 | Edge: 2012, benefits of $6,950, just what the smaller exemption covers | `fiitax` | 745.00 | 745.00 |
| 106 | Control: row 101 with the first spouse 24 | `fiitax` | 1,050.00 | 1,050.00 |
| 107 | Control: row 101 in 2018, when the rule was suspended | `fiitax` | 600.00 | 600.00 |
| 108 | Control: 2012, aged 17, claimed by a parent, files alone, interest $20,000. The rule applies, so nothing should change | `fiitax` | 3,393.00 | 3,393.00 |

Measured on main at `66eba7be`. The right figures are worked by hand. Row 108 leaves out the tax at the parents' rate, which TAXSIM has no input for.

Row 101, step by step:
- Income is $30,000. Less the $11,900 standard deduction and two exemptions of $3,800, taxable income is $10,500. The tax at 10% is $1,050.
- The minimum tax exemption for a couple is $78,750, which is more than their income. They owe no minimum tax.
- TAXSIM cuts the exemption to 6,950 + 10,000 = $16,950. The minimum tax is 26% of 13,050, or $3,393. That is $2,343 over the regular tax.

Row 104: taxable income for West Virginia is 20,000 less 4,000, or 16,000. The tax is 3% of 10,000 and 4% of 6,000, or $540. The homestead credit is the property tax above 4% of income: 1,000 - 800 = $200.

**Law**
- [Section 59(j)](https://www.govinfo.gov/content/pkg/USCODE-2012-title26/html/USCODE-2012-title26-subtitleA-chap1-subchapA-partVI-sec59.htm): for a child under section 1(g), "the exemption amount for purposes of section 55 shall not exceed the sum of" the child's earned income and $5,000, indexed.
- [Section 1(g)(2)](https://www.govinfo.gov/content/pkg/USCODE-2012-title26/html/USCODE-2012-title26-subtitleA-chap1-subchapA-partI-sec1.htm) says who that is. Subparagraph (C) requires that "such child does not file a joint return for the taxable year". The notes on the same page say that Public Law 109-222, section 510, added it for years beginning after 2005.
- The [2012 instructions for Form 6251](https://www.irs.gov/pub/irs-prior/i6251--2012.pdf), page 9, tell people who "filed a joint return for 2012" not to complete lines 7 through 10 of the exemption worksheet. Those lines hold the smaller exemption. The instructions for [2006](https://www.irs.gov/pub/irs-prior/i6251--2006.pdf), [2007](https://www.irs.gov/pub/irs-prior/i6251--2007.pdf), [2008](https://www.irs.gov/pub/irs-prior/i6251--2008.pdf), [2010](https://www.irs.gov/pub/irs-prior/i6251--2010.pdf) and [2017](https://www.irs.gov/pub/irs-prior/i6251--2017.pdf) have the same exception.
- The [2012 instructions for Form 8615](https://www.irs.gov/pub/irs-prior/i8615--2012.pdf) list the same condition: "The child does not file a joint return for 2012."
- West Virginia: [W. Va. Code 11-21-23(e)](https://code.wvlegislature.gov/11-21-23/) bars from the homestead credit "any person who is required to pay the federal alternative minimum income tax in the current tax year".

**Code, `src/law87.for`**
- Lines 1184-1188 cut the exemption when `d(205)`, the first spouse's age, is under `amtage`. They don't look at the filing status. From 2006, the test on line 1187 also needs `mstat.ne.2`. Before 2006 the law had no exception for joint returns.
- `amtage` (line 142) is 14 through 2005, 18 in 2006 and 2007, 24 from 2008 to 2017 and 0 after that.
- West Virginia needs no change of its own. `src/49wv.for:869` reads the federal minimum tax, `c(70)`.

**Not settled**

For people of 18 to 23 who don't file jointly, the rule covers only those whose earnings are at most half of their support, and from 19 only full-time students. TAXSIM has no input for either, and applies the rule to all of them. This issue leaves that alone.

## More for this build

Look at the other places in `src/law87.for` and `src/misc.for` that use the same age test: the tax on children's unearned income, and the other end of 2006 to 2017 with option 79. A child who is claimed as a dependent (`mstat` 8) keeps the smaller exemption.

## Tests

- New file `tests/cases/federal-minimum-tax-young-couples.csv` with every row above, controls included, renumbered from 1, under one header with all the columns used and no blank last column. Add each row that has no option again with option 88 (`opt1` 88, `opt1v` 1), rows a cent to each side of each limit named here, and rows with losses, a spouse, dependents and options 49 and 79 where they reach the changed lines. Put the arithmetic in comments, worked out before you run the program.
- `changelog.d/fix-federal-minimum-tax-young-couples.fixed.md`: one or two plain sentences for users, true for every return.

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
- **Sweep.** 20,000 more random returns across 1977-2025, all states and all filing statuses. Only joint federal returns for 2006 to 2017 whose first spouse is under 24, with what follows from their minimum tax, state amounts included, may change.

If a check already fails on the base commit, say so and leave it.

## The pull request

A new branch `claude/federal-minimum-tax-young-couples`, base `main`, a draft. Title: Federal 2006-2017: a joint return never gets the minimum tax exemption for children

You write the body. Its first line is `**Agent-written for Max**, by Claude Code for Max Ghenis.` Then, in short plain sentences: what was wrong and for whom; the CSV rows in a code block and a table with the amounts now and right; the law with the links from this brief; your counts; what gets worse, with count, largest amount and an example, or that nothing does; every row of an existing expected file that moves, with the reason; what stays open. Then `Fixes #1164`. Its last line is `🤖 Generated with [Claude Code](https://claude.com/claude-code)`. US spelling, sentence case, no em dashes, and nothing about prompts, sessions or reviews.

## Hand back

- One commit with the fix, its case file and its expected files, every expected file that moves included. Remove `build/` and `tools/__pycache__` first.
- A report: each row before and after; what you changed and why; the arithmetic; the counts of both comparisons; every command with its result, failures included; what you didn't run; and other defects, one line each with a row.
- If part of the fix turns out to be wrong or impossible as described, leave that part out and say why. Don't build something else instead.

Make no full repository copy: read single files with `git show`, add a worktree to an existing clone, or clone with `--depth 1 --single-branch`.

## Working alone in the cloud

- A new function or subroutine needs its own line in `tools/units.tsv` (its name, a tab, its file). For that you may change that file too.
- Nobody can answer questions. Push `claude/federal-minimum-tax-young-couples` after each finished step, so that nothing is lost, and open the draft pull request as soon as the fix passes its own rows. Correct its description at the end.
- Push to no other branch, merge nothing, mark nothing ready and write no comments.
- **Your last message holds at most 1,800 characters:** the pull request's number and head commit, whether every check passed, the counts of returns that end further from the law with the largest amount, and what you left out. Everything else belongs in the description, which doesn't mention reviews, prompts or sessions.
- Print only the lines you need: no whole files, long lists or full logs.
