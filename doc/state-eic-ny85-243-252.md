# State earned income credits and New York’s 1985–86 joint tax

Replayed [#243](https://github.com/PolicyEngine/taxsim/issues/243) and
[#252](https://github.com/PolicyEngine/taxsim/issues/252) on a clean build
of `origin/main` at `22224056`. The [183 cases](../tests/cases/state-eic-ny85-243-252.csv)
include Options 49 (omit a federal input), 79 (shift state law) and
88 (use published tables). [Expected results](../tests/expected/state-eic-ny85-243-252.csv)
include both tax liabilities and marginal rates.

## California

The two childless exclusions already worked after #195. In 2024 both
the 17-year-old and the dependent aged 30 receive zero. [FTB 3514,
Steps 2–4 and the worksheet](https://www.ftb.ca.gov/forms/2024/2024-3514-booklet.html)
apply the dependent test in Step 4. With a qualifying child, Step 3
asks whether the filer is someone else's qualifying child. The 2024
investment limit includes $4,674. The calculation compares cents
and honors Option 49. Option 88 looks up whole-dollar earnings and, when
required, AGI, taking the smaller credit. The $1,951–$2,000 row pays
$128, $571, $672 or $756. At $2,000 the default retains $130 and $578
in the first two columns.

The [§17052](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=RTC&sectionNum=17052.)
calculation was checked against both ends of the annual table bands
(46,660 earnings and cutoff checks, 45,712 AGI checks). See
[2015](https://www.ftb.ca.gov/forms/2015/15_3514ins.pdf),
[2016](https://www.ftb.ca.gov/forms/2016/16_3514ins.pdf),
[2017](https://www.ftb.ca.gov/forms/2017/17-3514-instructions.html),
[2018](https://www.ftb.ca.gov/forms/2018/18-3514-instructions.html)
(including four rows with repeated cells),
[2019](https://www.ftb.ca.gov/forms/2019/2019-540-2ez-booklet.pdf#page=31),
[2020](https://www.ftb.ca.gov/forms/2020/2020-540-booklet.pdf#page=82)
(using the PDF where the HTML differs),
[2021](https://www.ftb.ca.gov/forms/2021/2021-3514-instructions.html),
[2022](https://www.ftb.ca.gov/forms/2022/2022-3514-instructions.html),
[2023](https://www.ftb.ca.gov/forms/2023/2023-3514-booklet.html) and
[2025](https://www.ftb.ca.gov/forms/2025/2025-3514-booklet.html).

## Illinois and federal results

[35 ILCS 5/212](https://ilga.gov/legislation/ilcs/fulltext?DocName=003500050K212)
sets the Illinois percentage and age exceptions. Under Option 88,
Illinois now calculates its federal base from the [§32(f) tables](https://uscode.house.gov/us/usc/119-118/t26/s32/)
for federal years 2000–25. At $8,000, the 17-year-old with a younger
sibling uses [$2,729](https://www.irs.gov/pub/irs-prior/p596--2023.pdf#page=28)
× 20% = $545.80. Default mode retains $544. The two lookups use
[annual IRS parameters](federal-eitc.md), $50 bands and a shortened last
band. The phaseout uses the rounded maximum starting in 2024. Both
endpoints of 187,234 numeric IRS table cells matched.

**Federal limitation.** The federal calculator still reports continuous
`v25` ($2,720 in both modes). Illinois receives a copy of the federal
return. The state lookup leaves federal liability and rates intact.
In #185 fixtures 1033 and 1035, the inclusive federal investment test
already passed, with continuous credits of $166.21 and $150.32. Illinois
cases 1440 and 1439 verify the corresponding table bases of
[$164](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=33) and
[$149](https://www.irs.gov/pub/irs-prior/p596--2019.pdf#page=33).

## Separate filers and New Jersey

After #208, `mstat=6` retains separate status with dependents. The CO
and IL adult-dependent examples and fixtures 1078, 1514 and 1751
already paid zero for the disputed credits. Legacy code 66 can still
produce head of household federally. The state routines use the retained
`d(3)` flag. [Pub. 596 for 2020](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=2)
bars separate claims. From 2021, the [separated-spouse exception](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=14)
requires a qualifying child and evidence of separation absent from TAXSIM.
[Colorado’s age waiver](https://tax.colorado.gov/income-tax-topics-earned-income-tax-credit)
and [New Mexico HB 291 §2](https://www.nmlegis.gov/Sessions/21%20Regular/final/HB0291.pdf#page=5)
preserve that test. New Jersey also requires separation facts for
[child care](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2021/1040i.pdf#page=44)
and [later EIC exceptions](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2024/1040i.pdf#page=44).

[2020 NJ-1040 line 58](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2020/1040i.pdf#page=43)
and [2021 line 57](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2021/1040i.pdf#page=42)
give fixed credits when age alone prevents a federal claim. At $21,429,
the [2021 final band](https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=36)
pays $2 before the age test. The 18-year-old receives $601 from NJ
in both modes and zero at $21,430. #636 already excluded [alimony](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=8)
from federal earnings in `c(255)`, so the 2020 case already paid $215.
In 1505, #269 already preserved `d51` via `/data51/` on the standard
trial. [Worksheet H](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2020/1040i.pdf#page=30)
deducts $4,000, leaving $23,500 taxable.

## Maryland

[Chapter 39, pp. 7–8](https://mgaleg.maryland.gov/2021RS/Chapters_noln/CH_39_sb0496e.pdf#page=8)
caps the 100% credit for an individual without a qualifying child.
[Chapter 40, pp. 1–3](https://mgaleg.maryland.gov/2021RS/Chapters_noln/CH_40_sb0218t.pdf)
distinguishes individuals from couples filing jointly. The [2021 resident
booklet, pp. 19 and 23](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2021.pdf#page=19)
directs couples to 18A and 21A. No change was needed. With zero tax
before credits, 1410 refunds 45% × $1,502 plus a $500 payment, or
$1,175.90. The individual control on 18A.1 receives the $530 maximum.

## New York

[1985](https://www.tax.ny.gov/pdf/1985/inc/it201i_1985.pdf#page=15)
and [1986 IT-201, pp. 15–16](https://www.tax.ny.gov/pdf/1986/inc/it201i_1986.pdf#page=15)
include the upper endpoints of the joint adjustment bands.
[1985](https://www.tax.ny.gov/pdf/1985/inc/it250_1985.pdf) and
[1986 IT-250](https://www.tax.ny.gov/pdf/1986/inc/it250_1986.pdf)
use pensions after exclusions and apply the personal-service percentage
to line 50 after the adjustment. At $21,000, line 50 is $13,550 or
$12,300. Adding the line 52 tax gives `staxbc` of $729.50 + $80 =
$809.50 or $624 + $120 = $744.

[1985 line 54](https://www.tax.ny.gov/pdf/1985/inc/it201i_1985.pdf#page=16)
already returned $40 ÷ 2 = $20 for a separate return under Option 88.
Default interpolation gives $21.94. The lookup now uses New York income
and stops at $25,000. The existing omission of [IT-220 line 25](https://www.tax.ny.gov/pdf/1985/inc/it220_1985.pdf)
from 1985 household income can still affect filers with tax preferences.

## Audit of all 16 changed existing rows

* `ca-young-child-income.csv` 11 changes only `srate` from 0 to −28.90%.
  At exactly $4,674 interest the first wage cent earns the one-child rate.
* `payments-2020-returns-limits.csv` 1752 loses $617.50 care and $393.80
  EIC, and 1755 loses $368.05 EIC. Both legacy separate returns now have
  zero credits and $516.25 tax less a $500 rebate. Net tax rises from
  −$995.05 and −$351.80 to $16.25, and rates fall from 7.64% and 8.14%
  to 1.75%.
* `ne-ny-followups.csv` 1 loses $5 at the $25,000 cutoff in `v40` and
  `sptcr`, raising net tax from $1,406 to $1,411.
* In `ny-household-credit-table.csv` the 12 joint returns below have
  equal increases in `staxbc` and `siitax`. Credits stay fixed. Each
  middle ID retains the 999 rate at a credit boundary. ID 68 keeps a
  $3,500 adjustment at $32,000, reducing `v36` from $24,300 to $23,800.

| IDs in order | Tax increases ($) | First and last `srate` |
|---|---|---|
| 38, 41, 44 | 6.49, 6.50, 6.50 | 7.50 → 8.00 |
| 47, 50, 53 | 37.99, 38.00, 38.01 | 8.50 → 9.50 |
| 56, 59, 62 | 82.99, 83.00, 83.01 | 8.50 → 9.50 |
| 65, 68, 71 | 128.99, 84.00, 111.51 | 9.00 → 9.50 |

## Verification

The full snapshot suite and fresh-process bounds checks passed on
34,925 rows. All 77 unit tests passed. The initialization and row-order
checks passed with the same eight grid convergence warnings as the base.
All changed fixed-form lines fit within 72 columns.
