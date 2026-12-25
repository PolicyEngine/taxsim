# Build: Massachusetts 1977-82: the no-tax limit, unused exemptions, the exemption of separate filers and the gain deduction

Repository: PolicyEngine/taxsim (public), a Fortran program that computes US federal and state income tax from a CSV file. Start from commit `6283a4005f43532f491f1251a65d415f36e35005`, which is on `main`.

You may use helper agents. If you or a helper was stopped, refused or left a part out, say so in the first lines of the report, with the part's name.

The only files you may change are `src/22ma.for`, `changelog.d/fix-massachusetts-1977-82.fixed.md`, `tests/cases/` and `tests/expected/`.

Line numbers are from an earlier `main` and may be off. "Now" was measured there too. "Should be" was worked out by hand from the law. If your result differs from it by more than a cent, find out why and put it in the report. Don't change the code to fit a number.

**The bar:** no return may end further from the law than at the base commit, apart from the default mode's smoothing. Correcting one of two faults that offset each other makes some returns worse: look for the second one, and repair it if it is on the same lines and the law here settles it. Otherwise keep the base's result for those returns, or name the kind with its count, its largest amount and one example. Where the law is unsettled, keep the base's result exactly.

**Rounding, settled for the whole program:** an income is rounded once, from the unrounded amount: to cents by default, to whole dollars with option 88 where the form does. An exact half goes up. Limits are tested in whole cents, without the $.001 dividend that TAXSIM adds to every return. Use the shared functions in `src/misc.for`: `rndup`, `wcent`, `wdollar`, `bandtop`, `overcent`. `cleanfagi(d,c)` gives federal income without that dividend. With option 79, federal amounts belong to the federal year `int(d(101))`. With option 49, the amount in the named slot is out of federal income, so nothing may subtract it a second time.

## The fault: PolicyEngine/taxsim#1158, Massachusetts 1980-1982: the long-term gain deduction ignores a short-term loss, so too little gain is taxed

From 1980 to 1982 Massachusetts took 20%, 40% and then 60% off a net long-term gain, after subtracting any net short-term loss. TAXSIM takes the percentage off the whole long-term gain and subtracts the loss afterwards. The deduction is then too large, and it can even turn a net gain into a loss that comes off dividends.

A single person in 1982 with wages of $20,100, a long-term gain of $10,000 and a short-term loss of $6,000 has a net gain of $4,000, and $1,600 of it is taxable. TAXSIM taxes none of it: $881.74 instead of $1,053.74.

```csv
taxsimid,year,state,mstat,page,sage,pwages,dividends,stcg,ltcg,idtl
4201,1982,22,1,40,0,20100,0,-6000,10000,2
4202,1981,22,1,40,0,20100,0,-6000,10000,2
4203,1980,22,1,40,0,20100,0,-6000,10000,2
4204,1982,22,1,40,0,20100,3000,-6000,10000,2
4205,1982,22,2,40,40,30000,0,-15000,40000,2
4206,1982,22,1,40,0,20100,3000,-10000,10000,2
4207,1982,22,1,40,0,20100,3000,-10500,10000,2
4208,1982,22,1,40,0,20100,0,0,10000,2
4209,1982,22,1,40,0,20100,0,6000,10000,2
4210,1982,22,1,40,0,20100,0,10000,-6000,2
4211,1979,22,1,40,0,20100,0,-6000,10000,2
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 4201 | 1982, single, wages $20,100, long-term gain $10,000, short-term loss $6,000 | 881.74 | 1,053.74 |
| 4202 | The same in 1981 | 893.03 | 1,151.03 |
| 4203 | The same in 1980 | 1,113.65 | 1,242.65 |
| 4204 | Row 4201 with dividends of $3,000 | 1,096.74 | 1,376.24 |
| 4205 | 1982, joint, wages $30,000, long-term gain $40,000, short-term loss $15,000 | 1,424.50 | 2,392.00 |
| 4206 | Edge: 1982, dividends $3,000, gain and loss both $10,000. There is no net loss to take off dividends | 1,096.74 | 1,204.24 |
| 4207 | 1982, dividends $3,000, loss $500 larger than the gain | 1,096.74 | 1,150.49 |
| 4208 | Control: 1982, long-term gain $10,000 alone | 1,311.74 | 1,311.74 |
| 4209 | Control: 1982, long-term gain $10,000 and short-term gain $6,000 | 1,956.74 | 1,956.74 |
| 4210 | Control: 1982, short-term gain $10,000, long-term loss $6,000 | 1,311.74 | 1,311.74 |
| 4211 | Control: 1979, before the deduction, gain $10,000, loss $6,000 | 1,328.65 | 1,328.65 |

Measured on main at `66eba7be`. The right figures are worked by hand.

Row 4204: the net gain is 10,000 less 6,000, or 4,000, and 60% off leaves 1,600. With 3,000 of dividends that is 4,600, taxed at 10%: 460. Wages of 20,100 less 1,346.70 of Social Security tax and the 2,200 exemption leave 16,553.30, taxed at 5%: 827.665. The 7.5% surtax on 1,287.665 makes 1,384.24, and TAXSIM's $8 credit leaves 1,376.24. TAXSIM works out 10,000 less 6,000 less 6,000, a loss of 2,000, and takes 1,000 of it off the dividends.

**Law**
- [Letter Ruling 80-84](https://www.mass.gov/letter-ruling/letter-ruling-80-84-amendments-under-chapter-409-of-the-acts-of-1979) works out the deduction on "the excess of net long-term capital gain over net short-term capital loss". The same ruling is the source for years from 1980 in #1031, which covers 1983 to 1998.
- The percentages are 20% for 1980, 40% for 1981 and 60% for 1982. TAXSIM already has them in `gnx`.
- Up to $1,000 of a net capital loss comes off dividends and interest, as #1055 explains. That part of the code is right, but the net loss must be the real one.

**Code, `src/22ma.for`**
- Lines 335 and 336 take `d(70)*gnx(law)` off the long-term gain and then add `d(68)`, the short-term result.
- For 1980 to 1982 the deduction should be `gnx(law)*max(0d0,min(d(70),d(68)+d(70)))`, taken off `d(68)+d(70)`. That is zero when there is no net gain. When there is no short-term loss it gives the same result as now.
- `gnx` is zero from 1977 to 1979, so one line can serve 1977 to 1982. #1125 already uses this form, with one half, from 1983.

**Not settled**
- This rests on the ruling. It was not read directly here, because mass.gov refuses automated requests. The words are the ones #1031 quotes.
- Chapter 409 of the Acts of 1979, which the ruling explains, wasn't read for the deduction. The three percentages weren't checked against it.
- The 7.5% surtax and the $8 credit for each filer are TAXSIM's own.

## The fault: PolicyEngine/taxsim#1159, Massachusetts 1977-1982: low earners are taxed, and single filers lose exemptions their wages don't use

TAXSIM taxes two groups too much in these years.
- **Low incomes.** A single person with total income of $3,000 or less, or a couple with $5,000 or less, owed no Massachusetts tax. TAXSIM has these amounts in its table but doesn't use the table before 1984. A couple with wages of $5,000 in 1982 pays $62.74 and owes nothing.
- **Unused exemptions.** Exemptions that exceed wages and business income come off dividends, interest and gains. TAXSIM allows this only for couples, not for single people or heads of household. A single person whose only income is $4,000 of dividends in 1982 pays $422.00 and owes $185.50.

The low-income limit looks at total income, and TAXSIM's figure for that, `v32`, is also wrong. It leaves out dividends, and all but $100 of interest a person. It counts all of a long-term gain, although part comes off in 1980 to 1982. In 1978 it is income after deductions and exemptions, which #1034 covers.

```csv
taxsimid,year,state,mstat,page,sage,depx,age1,pwages,dividends,ltcg,idtl
4101,1981,22,1,68,0,0,0,0,3000,0,2
4102,1982,22,1,40,0,0,0,0,4000,0,2
4103,1980,22,1,40,0,1,15,0,6000,0,2
4104,1982,22,1,40,0,0,0,1500,3000,0,2
4105,1982,22,1,40,0,0,0,2900,0,0,2
4106,1982,22,2,40,40,0,0,5000,0,0,2
4107,1978,22,2,40,40,0,0,5000,0,0,2
4108,1977,22,1,40,0,0,0,3000,0,0,2
4109,1982,22,1,40,0,0,0,3100,0,0,2
4110,1982,22,2,40,40,0,0,0,8000,0,2
4111,1979,22,1,40,0,0,0,20100,3000,0,2
4112,1982,22,1,40,0,0,0,20100,0,10000,2
4113,1982,22,1,40,0,0,0,20100,0,0,2
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 4101 | 1981, single, 68, dividends $3,000, exactly at the limit | 314.50 | 0.00 |
| 4102 | 1982, single, dividends $4,000 | 422.00 | 185.50 |
| 4103 | 1980, head of household, one child of 15, dividends $6,000 | 633.00 | 342.75 |
| 4104 | 1982, single, wages $1,500, dividends $3,000 | 314.50 | 228.45 |
| 4105 | 1982, single, wages $2,900 | 19.18 | 0.00 |
| 4106 | 1982, joint, wages $5,000, exactly at the limit | 62.74 | 0.00 |
| 4107 | 1978, joint, wages $5,000, at the limit if it was the same in 1978 | 91.37 | 0.00 |
| 4108 | 1977, single, wages $3,000, at the limit if it was the same in 1977 | 36.32 | 0.00 |
| 4109 | Edge: 1982, single, wages $3,100 | 29.21 | 29.21 |
| 4110 | Control: 1982, joint, dividends $8,000. Couples already use the exemption | 500.00 | 500.00 |
| 4113 | Control: 1982, single, wages $20,100 | 881.74 | 881.74 |

| Row | Return | `v32` now | Should be |
|---|---|---:|---:|
| 4102 | 1982, single, dividends $4,000 | 0.00 | 4,000.00 |
| 4111 | 1979, single, wages $20,100, dividends $3,000. The tax stays 1,221.15 | 20,100.00 | 23,100.00 |
| 4112 | 1982, single, wages $20,100, long-term gain $10,000. The tax stays 1,311.74 | 30,100.00 | 24,100.00 |
| 4113 | Control: 1982, single, wages $20,100 | 20,100.00 | 20,100.00 |

Measured on main at `66eba7be`. The right figures are worked by hand.

Row 4104: wages of 1,500 less 100.50 of Social Security tax leave 1,399.50. The exemption is 2,200, so 800.50 is unused. Dividends fall to 2,199.50. The tax is 10% of that, 219.95, or 236.45 with the 7.5% surtax. TAXSIM's $8 credit leaves 228.45.

**Law**
- No tax on low incomes: [Letter Ruling 81-3](https://www.mass.gov/letter-ruling/letter-ruling-81-3-elder-service-corps-stipends) says that a person with total income of $3,000 or less, or a couple with $5,000 or less, "is not subject to taxation". [Letter Ruling 81-5](https://www.mass.gov/letter-ruling/letter-ruling-81-5-married-persons-filing-jointly-exemptions-deductions-and-credits) of January 5, 1981 has the same $5,000 for couples.
- Unused exemptions: [Letter Ruling 80-50](https://www.mass.gov/letter-ruling/letter-ruling-80-50-losses-on-section-1244-stock-deduction-of-part-b-losses-against-part-a-income), about a 1977 return, lets a taxpayer use the exemptions that exceed Part B income against Part A income, under section 3(A)(b). Part A holds dividends, interest and gains. Part B holds wages and business income.
- [Section 3(A)(b)](https://malegislature.gov/Laws/GeneralLaws/PartI/TitleIX/Chapter62/Section3) today has the same rule. It refuses the exemption to "any married person", other than a head of household, "unless a joint return is filed". [Directive 86-27](https://www.mass.gov/directive/directive-86-27-excess-exemptions) says so for 1986. So a single person and a head of household can use it.

**Code, `src/22ma.for`**
- Line 198 sets `x` to 1 only for couples through 1984, and line 372 multiplies the unused exemption by `x`. Set `x` to 1 for every filer. Line 372 already leaves out separate filers. `x` also scales the medical exemption on line 217, but no input reaches that one.
- Line 634 sets `s`, who can have the no-tax amount, from 1984. Line 677 gives earlier years only the $8 and $4 credits. Start `s` in 1977 and do both steps. `nts` on line 170 already has 3,000 and 5,000 for 1977 to 1983.
- Line 661 (line 673 in 1978) leaves dividends out of the income. For 1977 to 1982 it should be `bagi+ainc1`: income before deductions, plus dividends, interest and gains after losses and the gain deduction. Line 367 must then also set `bagi` in 1978, as #1126 does.
- #1125 makes these changes for 1983, and #1055 for 1984. This is about the years before.

**Not settled**
- This rests on the rulings and the directive. They were not read directly here, because mass.gov refuses automated requests. #1055 relies on ruling 80-50 and the directive for 1984.
- The text of chapter 62 for 1977 to 1982 wasn't read. The two rulings on the $3,000 and $5,000 limits are from 1981. That the limits were the same in the other years, 1977 to 1979 above all, is inferred from TAXSIM's own table. Rows 4107 and 4108 depend on it.
- What total income holds in these years is inferred from the [act of 1983](https://archives.lib.state.ma.us/handle/2452/39339), section 21, whose total income includes the adjusted gross income of Part A, as #965 quotes it.
- #1125 also stops the 1983 tax from reducing income below the no-tax amount. The same may hold in 1977 to 1982, but no source for those years was read. It matters only just above the limits, and no row depends on it.
- The $8 credit for each filer and $4 for each dependent are TAXSIM's own. The right figures above $3,000 and $5,000 keep them.
- Dividends are taxed in full, as TAXSIM does. Whether Massachusetts allowed the federal $100 exclusion wasn't checked.

## The fault: PolicyEngine/taxsim#1050, Massachusetts 1979-1986: married people filing separately get the single exemption, twice what the law gives

From 1982 to 1986 a married person who files separately has a $1,100 personal exemption in Massachusetts. TAXSIM gives $2,200, the amount for a single person. From 1979 to 1981 the law gives $1,000 and TAXSIM gives $2,000. The tax is up to $55.00 too low on wages, or $59.13 with the 7.5% surtax. In 1984 wages of $20,200 are taxed $832.33 and should be taxed $887.33.

```csv
taxsimid,year,state,mstat,page,sage,pwages,dividends,idtl
2601,1979,22,6,40,0,20000,0,2
2602,1982,22,6,40,0,20200,0,2
2603,1984,22,6,40,0,20200,0,2
2604,1985,22,6,40,0,20200,0,2
2605,1986,22,6,40,0,20000,0,2
2606,1984,22,6,40,0,2000,0,2
2607,1984,22,6,40,0,1150,0,2
2608,1987,22,6,40,0,20000,0,2
2609,1984,22,1,40,0,20200,0,2
```

| Row | Return | `siitax` now | Should be |
|---|---|---:|---:|
| 2601 | 1979, separate, wages $20,000 | 893.60 | 947.35 |
| 2602 | 1982, separate, wages $20,200 | 886.75 | 945.88 |
| 2603 | 1984, separate, wages $20,200 | 832.33 | 887.33 |
| 2604 | 1985, separate, wages $20,200 | 890.95 | 950.08 |
| 2605 | 1986, separate, wages $20,000 | 818.50 | 873.50 |
| 2606 | 1984, separate, wages $2,000 | 0.00 | 38.30 |
| 2607 | Edge: 1984, separate, wages $1,150. Less Social Security tax they are under $1,100 | 0.00 | 0.00 |
| 2608 | Control: 1987, separate, wages $20,000, when the exemption is $2,200 | 818.50 | 818.50 |
| 2609 | Control: 1984, single, wages $20,200 | 832.33 | 832.33 |

Measured on main at `0525b8bf`. The right figures are worked by hand.

Row 2603: wages of 20,200 less 1,353.40 of Social Security tax and the 1,100 exemption leave 17,746.60. At 5% that is 887.33. TAXSIM takes 2,200 off and taxes 16,646.60.

**Law**
- 1982 to 1986: [chapter 377 of the Acts of 1982](https://archives.lib.state.ma.us/entities/archivalmaterial/ab589297-9830-4f8d-961c-fecbe2180b66), section 1: "In the case of a married person filing a separate return, (A) a personal exemption of one thousand one hundred dollars". A single person has "two thousand two hundred dollars". Section 2 starts it on January 1, 1982.
- [Chapter 233 of the Acts of 1983](https://archives.lib.state.ma.us/handle/2452/39339), section 20, changes only the amount for couples.
- 1979 to 1981: [chapter 409 of the Acts of 1979](https://archives.lib.state.ma.us/entities/archivalmaterial/48fa842f-0206-4ec9-a2e3-06c5a7041331), section 3, has the same paragraph with "one thousand dollars", and "two thousand dollars" for a single person. Section 7 starts it on January 1, 1979.
- From 1987: [chapter 488 of the Acts of 1986](https://archives.lib.state.ma.us/handle/2452/7925), section 31: "In the case of a single person or a married person filing a separate return, (A) a personal exemption of two thousand two hundred dollars". Section 74 starts it on January 1, 1987.
- [Chapter 593 of the Acts of 1985](https://archives.lib.state.ma.us/handle/2452/40048), section 6, has other amounts, but section 50 starts them in 1987, and the act of 1986 replaced them before that. So 1986 keeps $1,100.

**Code, `src/22ma.for`**
- Line 155, `xmps`, has 2,000 for 1977 to 1981 and 2,200 for 1982 to 1995.
- Line 201, `txp=xmps(law)`, uses it for every status. Only couples and heads of household get another amount below it.
- Add after line 201: `if(sep.eq.2.and.law.le.1986) txp=.5d0*txp`. `sep` is 2 for separate filers. Half gives $1,000 through 1981 and $1,100 from 1982.

**Not settled**
- 1977 and 1978: chapter 723 of the Acts of 1973 also lists $1,000 after its amounts for single people and couples, and Letter Ruling 81-5 speaks of "the $1,000 allowed to each if filing separately". I didn't read the acts between 1973 and 1977. The change above covers those two years too.
- The rows assume that the 7.5% surtax applies in 1979, 1982 and 1985 and not in 1984, as TAXSIM has it.
- The $8 credit in rows 2601 and 2602 is the program's own.

## More for this build

The three faults meet on the same lines, so they go in together. For #1050, `main` has the repair for 1983 to 1986 already (#1125), so only 1979 to 1982 are left, and 1977 and 1978 if the issue gives the law. An open pull request, #1116 at commit `56a3cb64261787bef3602dd2e65efc228e10e513`, has an older version of that repair for the early years: read it, take what is right, and leave that pull request alone. This build takes its place.

#1126, also open, corrects what `v32` shows for 1978. Leave `v32` of 1978 to it, and work out the total income that the no-tax limit tests apart from that column. The 7.5% surtax and the short-term gain rules of 1983 and later stay exactly as they are on `main`.

## Tests

- New file `tests/cases/massachusetts-1977-82.csv` with every row above, controls included, renumbered from 1, under one header with all the columns used and no blank last column. Add each row that has no option again with option 88 (`opt1` 88, `opt1v` 1), rows a cent to each side of each limit named here, and rows with losses, a spouse, dependents and options 49 and 79 where they reach the changed lines. Put the arithmetic in comments, worked out before you run the program.
- `changelog.d/fix-massachusetts-1977-82.fixed.md`: one or two plain sentences for users, true for every return.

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
- **Sweep.** 20,000 more random returns across 1977-2025, all states and all filing statuses. Only Massachusetts returns for 1977 to 1982 state law, with what follows from them on the return, may change.

If a check already fails on the base commit, say so and leave it.

## The pull request

A new branch `claude/massachusetts-1977-82`, base `main`, a draft. Title: Massachusetts 1977-82: the no-tax limit, unused exemptions, the exemption of separate filers and the gain deduction

You write the body. Its first line is `**Agent-written for Max**, by Claude Code for Max Ghenis.` Then, in short plain sentences: what was wrong and for whom; the CSV rows in a code block and a table with the amounts now and right; the law with the links from this brief; your counts; what gets worse, with count, largest amount and an example, or that nothing does; every row of an existing expected file that moves, with the reason; what stays open. Then `Fixes #1158, Fixes #1159, Fixes #1050`. Its last line is `🤖 Generated with [Claude Code](https://claude.com/claude-code)`. US spelling, sentence case, no em dashes, and nothing about prompts, sessions or reviews.

## Hand back

- One commit with the fix, its case file and its expected files, every expected file that moves included. Remove `build/` and `tools/__pycache__` first.
- A report: each row before and after; what you changed and why; the arithmetic; the counts of both comparisons; every command with its result, failures included; what you didn't run; and other defects, one line each with a row.
- If part of the fix turns out to be wrong or impossible as described, leave that part out and say why. Don't build something else instead.

Make no full repository copy: read single files with `git show`, add a worktree to an existing clone, or clone with `--depth 1 --single-branch`.

## Working alone in the cloud

- A new function or subroutine needs its own line in `tools/units.tsv` (its name, a tab, its file). For that you may change that file too.
- Nobody can answer questions. Push `claude/massachusetts-1977-82` after each finished step, so that nothing is lost, and open the draft pull request as soon as the fix passes its own rows. Correct its description at the end.
- Push to no other branch, merge nothing, mark nothing ready and write no comments.
- **Your last message holds at most 1,800 characters:** the pull request's number and head commit, whether every check passed, the counts of returns that end further from the law with the largest amount, and what you left out. Everything else belongs in the description, which doesn't mention reviews, prompts or sessions.
- Print only the lines you need: no whole files, long lists or full logs.
