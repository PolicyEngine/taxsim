# Virginia deduction election · TAXSIM [#328](https://github.com/PolicyEngine/taxsim/issues/328)

Federal itemizers must itemize in Virginia even if their Virginia deduction is zero. In the two $250,000 wage examples, the fix raises Virginia tax by $172.50 each. The $50,000 nonitemizer keeps the standard deduction.

## Law by tax year

| Years | Rule and primary sources |
|---|---|
| 1972–76 | [Tax Commissioner 89-225](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/89-225) traces the matching requirement to the 1971 conformity act and reports that attempts to allow independent elections failed. [House Document 35, pp. 4–8](https://rga.lis.virginia.gov/Published/1984/HD35/PDF#page=4) dates conformity to 1972. [1976 ch. 528](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/76-182) froze the standard deduction amount. |
| 1977 | The rule still applied. The [prior § 58-151.013(d) reproduced in HD 19, p. 31](https://rga.lis.virginia.gov/Published/1975/HD19/PDF#page=31) tied both methods to the federal election. [Federal § 63(g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=11) retained the election to itemize when the zero bracket replaced the federal standard deduction. [Virginia's amendments, chs. 297 and 612](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/77-151) concerned deemed dividends and care expenses. I relied on the Commissioner's account and statutory history. I could not locate a 1977 Form 760. |
| 1978–86 | [SB 317, ch. 158](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/78-120) updated former § 58-151.013(d)–(e) for the federal zero bracket from January 1978. [82-92](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/82-92) rules out a fallback standard deduction. [87-182](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/87-182) confirms the converse. [HD 35, pp. 6–7](https://rga.lis.virginia.gov/Published/1984/HD35/PDF#page=6) gives 15% of AGI with a $1,300 floor and $2,000 cap. |
| 1987–88 | Same election. [Bulletin 87-3](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/87-3) lists $2,000 then $2,700 for singles and joint filers, half for separate filers. The routine's lower single amounts are unchanged. |
| 1989–2004 | [Former § 58.1-322(D)(1)](https://lis.virginia.gov/bill-details/20061/HB786/text/CHAP0599) allowed nonitemizers $3,000 single, $5,000 joint and $2,500 separate. No 1999 election exception. |
| 2005–18 | [Same section](https://lis.virginia.gov/bill-details/20061/HB786/text/CHAP0599), then [§ 58.1-322.03(1)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/). The corresponding amounts were $3,000, $6,000 and $3,000. |
| 2019–21 | $4,500, $9,000 and $4,500. [Virginia Schedule A instructions](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2021-schedule-a-instructions.pdf#page=2) direct an income-tax-only itemizer to enter zero. |
| 2022–25 | Same election under [§ 58.1-322.03(1)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/). Single and separate amounts were $8,000 in 2022–23, $8,500 in 2024 and $8,750 in 2025. Joint amounts were double. The later routine already follows the election. |

**Separate spouses.** If either itemizes, both must. For separate Virginia returns after a joint federal return, allocate deductions that cannot be attributed separately by shares of combined federal AGI. See [Form 760, lines 10–11](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2021-760-instructions.pdf#page=19) and [§ 58.1-324](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/). TAXSIM receives one separate return at a time. Rows 5 and 6 model the two spouses, requesting itemization on row 6.

**Care.** `child` is the work-related child and dependent care deduction. [1977 ch. 612](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/77-151) allowed five times the federal credit only for itemizers in 1977–78. [1979 ch. 596](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/79-181) extended it to both methods. [Bulletin 82-15](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/82-15) and [§ 58.1-322.03(3)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/) use the expenses underlying the federal credit. TAXSIM adds `child` separately after the election. Its existing zero amounts for 1977–78 and omitted 2003 branch remain outside this fix.

## Implementation

[The pre-2022 routine](../src/47va.for) zeros the unused deduction before computing taxable income and before allocating deductions on combined returns. It retains a zero floor so a negative residual cannot increase income. It leaves the subtraction of income tax ([#197](https://github.com/PolicyEngine/taxsim/issues/197), [#236](https://github.com/PolicyEngine/taxsim/issues/236)) and federal optimization ([#254](https://github.com/PolicyEngine/taxsim/issues/254)) alone.

`nlaw` resets the federal results on each pass. Slot `c(26)` is `cded` in all three routines. [law79](../src/law79.for) requires deductions above the zero bracket through 1981, even on an itemization request. From 1982 it recognizes forced itemization. Both it and [law87](../src/law87.for) can clear the flag when itemization provides no benefit. [law24 in 19la](../src/19la.for) honors both overrides and otherwise compares deductions. The 1999 guard zeroed itemized deductions on a forced-standard pass. The CSV path never sets `d(4)=-2`, and law87 already clears `cded` for that override. The reason for singling out 1999 is undocumented.

[Option 51](../src/tcalc.for) compares two trials by default. Mode 1 clears expenses but state tax can still induce itemization. Mode 2 requests itemization and mode 3 uses the ordinary federal comparison. A temporary diagnostic verified the flag against Virginia output on 765 runs, including true forced-standard trials and 2024–25 federal law paired with Virginia 2021.

## Checks by return

[Inputs](../tests/cases/va-itemizer-standard.csv) and [expected outputs](../tests/expected/va-itemizer-standard.csv). Dollar columns show **main 9bb9f60 → fixed = law**. A single value means unchanged. The fixed values match the independent law calculation in all 22 rows, conditional on the federal election actually made. The deduction pair is standard / itemized (`v34` / `v35`). Tax is shown to cents using TAXSIM's rate convention.

| ID | Year and case | Deduction pair | Taxable income (v36) | Virginia tax (siitax) |
|---:|---|---:|---:|---:|
| 1 | 1977 income tax only | 2,000 / 0 → 0 / 0 | 57,400 → 59,400 | 3,080.50 → 3,195.50 |
| 2 | 1978 income tax only | 2,000 / 0 → 0 / 0 | 57,400 → 59,400 | 3,080.50 → 3,195.50 |
| 3 | 1978 below zero bracket, 51=2 | 2,000 / 0 | 17,400 | 780.50 |
| 4 | 1985 joint, mortgage | 2,000 / 800 → 0 / 800 | 96,800 → 98,000 | 5,126.00 → 5,195.00 |
| 5 | 1995 separate, other deductions | 2,500 / 1,500 → 0 / 1,500 | 51,700 → 52,700 | 2,715.25 → 2,772.75 |
| 6 | 1995 other spouse, 51=2 | 2,500 / 0 → 0 / 0 | 26,700 → 29,200 | 1,277.75 → 1,421.50 |
| 7 | 1999 standard, 51=1 | 3,000 / 0 | 46,200 | 2,399.00 |
| 8 | 1999 itemized, 51=2 | 3,000 / 0 → 0 / 0 | 46,200 → 49,200 | 2,399.00 → 2,571.50 |
| 9 | 2005 income tax only | 3,000 / 0 → 0 / 0 | 246,100 → 249,100 | 13,893.25 → 14,065.75 |
| 10 | 2017 income tax only | 3,000 / 0 → 0 / 0 | 246,070 → 249,070 | 13,891.53 → 14,064.03 |
| 11 | 2017 standard | 3,000 / 0 | 46,070 | 2,391.53 |
| 12 | 2017 age 68, property tax, 51=3 | 3,000 / 1,000 → 0 / 1,000 | 155,270 → 157,270 | 8,670.53 → 8,785.53 |
| 13 | 2017 itemized plus care | 3,000 / 2,100 → 0 / 2,100 | 153,340 → 154,240 | 8,559.55 → 8,611.30 |
| 14 | 2017 standard plus care | 3,000 / 0 | 43,340 | 2,234.55 |
| 15 | 2017 joint, large deductions | 6,000 / 17,000 → 0 / 17,000 | 81,140 | 4,408.05 |
| 16 | 2017 itemizes despite 51=1 | 3,000 / 0 → 0 / 0 | 246,070 → 249,070 | 13,891.53 → 14,064.03 |
| 17 | 2017 income tax only, #254 | 3,000 / 0 → 0 / 0 | 116,070 → 119,070 | 6,416.53 → 6,589.03 |
| 18 | 2017 switches to standard | 3,000 / 1,200 → 3,000 / 0 | 96,070 | 5,266.53 |
| 19 | 2018 mortgage | 3,000 / 2,800 → 0 / 2,800 | 166,070 → 166,270 | 9,291.53 → 9,303.03 |
| 20 | 2021 mortgage | 4,500 / 4,000 → 0 / 4,000 | 164,570 → 165,070 | 9,205.28 → 9,234.03 |
| 21 | 2021 income tax only, 51=2 | 4,500 / −3,805.28 → 0 / 0 | 244,570 → 249,070 | 13,805.28 → 14,064.03 |
| 22 | 2022 mortgage, rebates off | 0 / 5,000 | 164,070 | 9,176.53 |

### Hand calculations

[Virginia § 58.1-320](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-320/) gives $60 on the first $3,000 and $60 on the next $2,000. Taxing the next bracket at 5% gives $470 at $12,000 through 1986 or $720 at $17,000 from 1990. The excess is taxed at 5.75%.

- Rows 1–2. $60,000 − $600 = $59,400. Tax is $470 + 5.75% × $47,400 = $3,195.50.
- Row 4. [Separate computations on a combined return](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/87-152) give each spouse $50,000 − $600 − $400 = $49,000. Tax is 2 × ($470 + 5.75% × $37,000) = $5,195.
- Row 5. $55,000 − $800 − $1,500 = $52,700. Tax is $720 + 5.75% × $35,700 = $2,772.75.
- Row 9. $250,000 − $900 = $249,100. Tax is $720 + 5.75% × $232,100 = $14,065.75.
- Row 10. $250,000 − $930 = $249,070. Tax is $720 + 5.75% × $232,070 = $14,064.03.
- Row 12. The income-tested age deduction has phased out. $160,000 − $930 − $800 − $1,000 = $157,270. Tax is $720 + 5.75% × $140,270 = $8,785.53.
- Row 13. $160,000 − 2 × $930 − $2,100 − $1,800 = $154,240. Tax is $720 + 5.75% × $137,240 = $8,611.30.
- Row 14. $50,000 − 2 × $930 − $3,000 − $1,800 = $43,340. Tax is $720 + 5.75% × $26,340 = $2,234.55.

### Existing snapshots

Both `numlt-age-route.csv` and `numlt-count-route.csv` have the same 45 affected IDs. Read `47YYSS` as Virginia, two-digit year and suffix. Every affected return has $50,000 wages, itemizes solely on state income tax and loses $2,000 of standard deduction. Each pays $115 more Virginia tax. The extra $115 feeds back to federal deductions and reduces federal taxable income by $115. The remaining differences are downstream federal taxes and, through 1982, alternative minimum taxable income.

| Years | Suffix | Care | v36 | siitax |
|---|---|---:|---:|---:|
| 1979–85 | 13, 16, 17, 18 | 0 | 46,800 → 48,800 | 2,471 → 2,586 |
| 1979–85 | 92 | 0 | 45,600 → 47,600 | 2,402 → 2,517 |
| 1979–82 | 12 | 2,000 | 44,800 → 46,800 | 2,356 → 2,471 |
| 1983–84 | 12 | 2,400 | 44,400 → 46,400 | 2,333 → 2,448 |
| 1979–82 | 97 | 2,000 | 44,200 → 46,200 | 2,321.50 → 2,436.50 |

The other three rows only lose an unused $4,500 in `v34`. In 2021, `salt-rebates.csv` IDs 35 and 36 still deduct $25,000 and `va-dependents-rebates.csv` ID 10 still deducts $18,000. Neither tax nor rebates change.

## Main versus fixed build

Python `Random(328)` generated 500 returns per Virginia year and 40 for each of the other 50 SOI jurisdictions. Wages ranged from $12,000 to $320,000, ages from 25 to 75, with single, head of household, joint and separate returns. Four equally likely groups used no, small, medium or large expenses. Property tax, mortgage interest and other deductions varied independently within each group, with maxima of $16,000, $32,000 and $12,000. The random comparison used `idtl=2` and the default election.

- **16,953 of 24,500 Virginia rows** changed. Only `v34` changed on 8,695. Virginia tax rose on 8,130 and never fell. On 128 more, the existing optimizer switched to the federal standard deduction and federal tax rose while state tax stayed flat.
- **Largest increase** was $345 in Virginia tax. For example, ID 14127, a 2005 couple earning $240,418 and $67,318, lost $6,000 of deductions. Taxable income rose from $299,936 to $305,936 and Virginia tax from $16,731.32 to $17,076.32. The largest combined increase was also $345, on a different return.
- **No changes** in any column on 2,000 Virginia 2022–25 returns or 2,000 other-state returns. Both builds gave the same five convergence warnings outside Virginia. All Virginia returns converged and matched a zero-initialized build.
- **1,020 of 17,194 federal itemizers** would pay less combined tax under a forced standard deduction. Of those, **433 would benefit from switching for the first time**, including 75 separate filers whose spouses' elections are unknown. In all, 1,017 of the 1,020 had a changed output and 790 had a change in Virginia tax. Of the 587 pre-existing cases, 579 were in 1977–78, five in 2008–09 and three in 2025. The early concentration reflects `law79` including wages in preference income for 1977–78 itemizers, affecting its maximum tax calculation. These are model comparisons, conditional on eligibility.
- For this comparison a temporary build set `ds(4)=-2` before `tcalc2`, preserving inputs and checking that `c(26)=0`. The same diagnostic build with default elections matched the fixed build on every Virginia row. I compared unrounded federal plus state income taxes on the fixed build and compared main's output to cents. I excluded 138 already-standard 2008–09 filers who benefited from retaining property tax inputs. For new row 17, the default taxes sum to $30,191.85 versus $30,086.28 forced standard, a $105.57 difference for #254.

Each year has 500 returns. **Any** counts all output changes, **VA** counts changes to `siitax`, **Combined** counts changes to the sum of `fiitax` and `siitax`, **Standard saves** counts itemizers who would pay less with the federal standard deduction, and **New** counts those who would have tied or paid more with that deduction on main.

| Year | Any | VA | Combined | Standard saves | New |
|---|---:|---:|---:|---:|---:|
| 1977 | 472 | 224 | 226 | 291 | 0 |
| 1978 | 465 | 215 | 215 | 288 | 0 |
| 1979 | 467 | 240 | 240 | 0 | 0 |
| 1980 | 478 | 241 | 241 | 1 | 1 |
| 1981 | 466 | 217 | 220 | 1 | 1 |
| 1982 | 467 | 223 | 224 | 1 | 1 |
| 1983 | 461 | 216 | 216 | 1 | 1 |
| 1984 | 469 | 227 | 229 | 1 | 1 |
| 1985 | 469 | 250 | 251 | 1 | 1 |
| 1986 | 481 | 249 | 250 | 1 | 1 |
| 1987 | 464 | 206 | 206 | 0 | 0 |
| 1988 | 440 | 206 | 206 | 2 | 2 |
| 1989 | 441 | 241 | 245 | 3 | 3 |
| 1990 | 442 | 239 | 239 | 1 | 1 |
| 1991 | 427 | 266 | 273 | 7 | 7 |
| 1992 | 411 | 246 | 250 | 12 | 12 |
| 1993 | 431 | 248 | 251 | 7 | 7 |
| 1994 | 420 | 241 | 245 | 3 | 3 |
| 1995 | 415 | 230 | 233 | 7 | 7 |
| 1996 | 422 | 246 | 250 | 6 | 6 |
| 1997 | 413 | 216 | 222 | 6 | 6 |
| 1998 | 394 | 216 | 220 | 7 | 7 |
| 1999 | 406 | 215 | 217 | 9 | 9 |
| 2000 | 384 | 211 | 213 | 9 | 9 |
| 2001 | 388 | 203 | 210 | 6 | 6 |
| 2002 | 403 | 204 | 209 | 6 | 6 |
| 2003 | 356 | 185 | 188 | 11 | 11 |
| 2004 | 362 | 190 | 195 | 8 | 8 |
| 2005 | 360 | 162 | 167 | 19 | 19 |
| 2006 | 341 | 158 | 160 | 24 | 24 |
| 2007 | 342 | 147 | 153 | 28 | 28 |
| 2008 | 353 | 134 | 139 | 25 | 23 |
| 2009 | 336 | 123 | 128 | 48 | 45 |
| 2010 | 334 | 101 | 102 | 18 | 18 |
| 2011 | 354 | 103 | 107 | 17 | 17 |
| 2012 | 346 | 115 | 118 | 17 | 17 |
| 2013 | 328 | 148 | 150 | 32 | 32 |
| 2014 | 343 | 157 | 160 | 23 | 23 |
| 2015 | 348 | 151 | 156 | 22 | 22 |
| 2016 | 312 | 144 | 149 | 27 | 27 |
| 2017 | 328 | 156 | 158 | 21 | 21 |
| 2018 | 102 | 1 | 2 | 0 | 0 |
| 2019 | 116 | 9 | 11 | 0 | 0 |
| 2020 | 100 | 4 | 7 | 0 | 0 |
| 2021 | 96 | 6 | 7 | 0 | 0 |
| 2022 | 0 | 0 | 0 | 0 | 0 |
| 2023 | 0 | 0 | 0 | 0 | 0 |
| 2024 | 0 | 0 | 0 | 0 | 0 |
| 2025 | 0 | 0 | 0 | 3 | 0 |
| **Total** | **16,953** | **8,130** | **8,258** | **1,020** | **433** |

## Verification

| Command | Output |
|---|---|
| `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh` | `built build/taxsim` |
| `python3 tests/run.py` | `TOTAL: 374/460 rows agree with PolicyEngine` then `Output matches tests/expected.` |
| `python3 tests/test_split.py` | `Ran 15 tests` · `OK` |
| `python3 tests/test_exchange.py` | `Ran 4 tests` · `OK` |
| `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh` | `No test case depends on an unset local variable.` Both variants warned about convergence in states 11, 20 and 37. |

One separate issue surfaced during testing. An experimental simplification of the combined-return calculation changed an unrelated spouse credit. The older routine passes unset `exclt` and `excls` to `splitagi`. I removed that simplification and kept the single-earner joint control in row 15. The final build matches main's credit and the zero-initialized results.

## Suggested pull request

**Apply Virginia's federal deduction election through 2021**

Fixes #328. Use the federal itemization flag for 1977–2021, report only the deduction used, and keep the dependent care deduction separate. Remove the redundant 1999 forced-standard override. Leave the income tax subtraction and federal optimization to #197, #236 and #254.

Add 22 regression cases. Of 93 updated snapshot rows, 90 owe $115 more in Virginia tax and three only correct the displayed standard deduction. All requested checks pass. Random comparisons found no changes after 2021 or outside Virginia.
