# Second Alabama and Colorado draw, 2021–25

Fixed before comparison with seed 20270211. The 5,000 synthetic inputs
have SHA-256 49785c1c813fbe17d41079cf31675523d81515a9309428c00fd034c90e5c9573.
Each state-year has 500 households including 200 joint (100 dual wage),
125 primary filers 65 or older, 50 with wages below $15,000 and 50 above
$250,000. Across blocks there are 333 separate returns, 625 with losses,
625 with two of the four extra sources and 1,667 with large deductions.
Groups can overlap. Ages run from 18 to 90. Up to six dependents include
infants coded 0.5, students and older relatives. Assume qualifying support,
residence and student status where required. Only option 88=1 and idtl=2.

## Result

Of 5,000 returns, 4,731 agreed within $5 initially and 4,897 after
worksheet corrections. No new TAXSIM error was confirmed. Two returns
show a new disagreement with the printed Colorado instructions.

| Year | AL before | AL after | CO before | CO after |
|---|---:|---:|---:|---:|
| 2021 | 470 | 481 | 497 | 500 |
| 2022 | 481 | 484 | 495 | 498 |
| 2023 | 462 | 471 | 464 | 500 |
| 2024 | 483 | 490 | 458 | 500 |
| 2025 | 468 | 473 | 453 | 500 |
| Total | 2,364 | 2,399 | 2,367 | 2,498 |

Known Alabama employer withholding difference — 101 joint returns,
largest $24.96 (1083). Subtracting 5% of the excess of employer
withholding over joint wage liability leaves at most $2.4725 on all 101.

### Colorado 2022, overlap between lines 2 and 4

Two single itemizers, 1557 and 1658, differ by −$97.12 and −$176.36.
The [printed booklet](https://taxsim.nber.org/historical_state_tax_forms/CO/2022/DR_0104_Book_2022.pdf#page=5)
pp. 5–6 asks for deducted income tax on line 2, itemized deductions
above $30,000 on line 4 for singles over $400,000 AGI, and their sum
on line 7. It gives no explicit line 2 reduction on line 4. For 1658,
AGI is $425,565.23. Of the $10,000 SALT deduction, $5,997 is property
tax, leaving $4,003 on line 2. Line 4 is $57,012 − $30,000 = $27,012.
With $362,957 on line 1, line 7 is $393,972. Line 10 at 4.4% gives
$17,335. Less $486 on line 33 gives **$16,849**. TAXSIM reports
$15,922.64 plus $750 off-return, or **$16,672.64**. In
`src/06co.for`, cotax22 lines 948–959 and 1011 subtract line 2
when computing line 4, counting the $4,003 once. This matches the
offset described in the source comment citing 1 CCR 201-2 Rule
39-22-104(3)(p)(2)–(3). The 2023 booklet explicitly calls for the
offset. The 2022 booklet alone cannot settle the legal result.

Not checked against the source: [Colorado statute §39-22-104(3)(p)](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=389)
for the 2022 $400,000 threshold, $30,000/$60,000 limits and offset.
The figures above follow the archived 2022 booklet literally.

Example in returns.csv column order

```csv
1658,2022,6,1,60,0,0,0,0,0,0,0,0,394523,0,28361,0,0,0,0,0,0,3061,0,5997,34139,12873,0,88,1,2
```

## Reproduction

From the repository root, run in order with Python 3.10 or newer.

```sh
tools/build.sh
python3 -B draw2alco/returns.py | cmp - draw2alco/returns.csv
python3 -B draw2alco/run.py draw2alco/returns.csv | cmp - draw2alco/differences.csv
```

Both passes use the same federal results. The baseline is the first
draw's corrected calculator. Deltas equal siitax + srebate less form,
in dollars. The 269 rows exceeding $5 in either pass include the
corrected work columns described below, with CO addbacks combined.
Use `--all` to include agreements. Source texts are at
`830015173fed10653ceb155c520e713f625122fd`, accessed with git show.
No survey inputs or changes to TAXSIM. No state-year weights.

## Worksheet checks

* AL 7, 2021 Form 40 p.31 Part II lines 8b and 15. At $18,614 AGI the
  2020 single childless EIC is zero (cutoff $15,820). The $239.50
  federal deduction rounds to $240. $18,614 − $3,985 − $240 − $1,500
  gives $12,889, table tax $603 against $604.47.
* AL 46, Schedule A line 6, 2021 booklet p.19 and Form 8959 line 13.
  $25,294 × 92.35% × 0.9% adds $210 to the estimated prior SE tax
  since wages alone exceed $200,000. Items rise to $15,524 and
  $253,826 − $15,524 − $59,870 − $1,500 gives $176,932.
  Page 30 gives $4,958 + $3,847 = $8,805 against $8,806.61.
* CO 634, 2021 DR 0104 p.8 line 32. Both spouses turned 18 that year.
  With $18,718 below $25,100 and no assumed filing requirement, omit
  $74. Only 10% of $6,728 EIC remains, giving −$673 against −$672.80.
* CO 664, 2021 line 2. Uncapped residual $314.43 exceeds the
  no-addback net of $306.89 and falls short of the with-addback
  payment. Infer sales tax. The $7,909 table row gives $358 less
  $49 = $309 against $306.89. This inference depends on the election.
* CO 1934, 2022 DR 0347 lines 2–3 and 10–12. The smaller of $3,450
  expenses and earnings of $6,436 and $653 is $653. Its quarter is
  $163 rounded. With $637 EIC, $413 child credit and $306 sales refund,
  net is −$1,519 against −$1,519.06.
* CO 2503, 2023 DR 0104 p.6 line 4. Joint standard deduction $27,700
  less $16,000 adds $11,700 to $295,106. At 4.4% less $1,600 this
  gives $11,899 against $11,899.46. Separate filer 3501 in 2024 uses
  $14,600 less $12,000, giving $365,054 × 4.25% less $565 = $14,950.
* CO 4621, 2025 DR 0104CR line 9. For a qualifying 23-year-old,
  the US 1040 EIC table row $13,450–13,499 gives $431. Half rounds to
  $216. With $19 sales refund this is −$235 against −$234.50.
* Losses enter AL Form 40 Part I lines 2–3 and CO federal line 1.
  Share losses are below $1,500. Count all six slots for AL exemptions
  and apply CO 0104CN per-child bands (2024 lines 2, 5 and 8).

## What inputs cannot establish

* Employer count, actual withholding, filing obligations and prior SE
  payments. Assume one employer per worker and current SE as proxy.
* Age during the year, student, disability, support and care facts,
  earlier rebate eligibility, homestead exemptions and grants.
* Pension ownership and type, gift qualification, sales-tax election,
  spousal itemization and special business elections.

## What the texts did not supply

* The 2022 Colorado offset rule itself, standalone later line 2 guidance
  and the detailed under-25 worksheet. Use federal EIC bands as a proxy.
* Full AL 2022–23 Form 40 booklets, 2023 RS and 2020 EIC worksheets.
  Use the repository EIC parameters. The inherited 2021 calculation
  for families still approximates prior credits. Federal outputs and
  AMT were not independently audited.

<details>
<summary>Historical reference only — first draw at 7f2b5057</summary>

From the repository root with Python 3.12, run each command to completion.

```sh
tools/build.sh
python -B sample2125alco/returns.py
python -B sample2125alco/run.py --first
python -B sample2125alco/run.py --first --encoded
python -B sample2125alco/run.py --raw
python -B sample2125alco/run.py
python -B sample2125alco/run.py --no-prior
```

The 800 made-up returns are stored as a deterministic draw in
`returns.py`. Its stdout is the complete input CSV with LF line endings,
SHA-256 `2ef5c240d0b4b5378cc2410095c8738cac75000709b9f7af8e67bff056b555e1`.
The runner uses the same rows in memory. Pass a CSV path to run other
full-year households with the same integer columns and assumptions.
Use positive child ages, including 1 for infants, and zero for unused slots.
Use `--all` to see every calculation. Each invocation calls the executable once.
The program checks row identity and length before reporting totals.

Each 80-row block has 44 unmarried filers, 32 joint filers and four separate
filers. Twenty primary filers are seniors. Sixteen couples have two wages.
The seed is 20270100. Frequencies are illustrative and unweighted.

## Reading the comparison

Signed differences are TAXSIM less form, in dollars. A blank in
`differences.csv` means agreement within $5. Each ID appears once if any
of the three comparisons exceeded $5. The original calculator and original
zero-age encoding are retained under `--first`. Adding `--encoded` changes
only the age encoding. The corrected raw comparison uses siitax as reported.
The comparable column adds back separate payments to siitax, leaving
Colorado's on-return sales tax refund in both calculations.

| Year | First | First with infant encoding | Corrected raw | Comparable | Comparable with no prior SE paid |
|---|---:|---:|---:|---:|---:|
| 2021 | 111 | 112 | 160 | 160 | 150 |
| 2022 | 76 | 76 | 80 | 160 | 156 |
| 2023 | 71 | 73 | 80 | 160 | 146 |
| 2024 | 123 | 126 | 159 | 159 | 149 |
| 2025 | 144 | 144 | 160 | 160 | 154 |
| All | 525 | 531 | 639 | 799 | 755 |

The work column for Alabama gives AGI, standard and itemized deductions,
federal deduction before final rounding, personal and dependent exemptions
and taxable income. For Colorado it gives taxable income, gross tax, EITC,
care credit, child and family credits, senior housing, sales tax refund,
income tax addback, retirement subtraction and gift subtraction.

Notes mark the relevant inputs and worksheet changes. Several can occur
on one return. A tag need not by itself move tax by more than $5.

| Tag | Explanation |
|---|---|
| F | Federal deduction. The 2021 stimulus reduced fiitax but is absent from AL worksheet Part I. Restore it and refundable care, then compare Part II. Infant encoding can also change federal credits. |
| I | An infant entered as zero was treated as an empty age slot. This affects both federal and state credits. |
| S | AL Schedule A line 6 asks for prior years' SE tax paid this year. Use current Schedule SE as a proxy. The first pass assumed zero. |
| W | Include Additional Medicare actually withheld by each employer. Only 557 still differs. |
| P | Split retirement income and taxable Social Security equally when both spouses are 55 or older. Otherwise assign to the older spouse. The first pass used the primary alone. |
| H | CO senior housing. Home ownership alone does not establish the separate homestead exemption. Assume no exemption or grant override. |
| A | CO DR 0104 line 2 is limited by itemized deductions above the available federal standard deduction. |
| T | Exclude general sales tax on line 2. Federal v17 does not identify the election. Infer sales tax when the residual exceeds modeled net tax even with the addback, allowing a dollar for rounding. |
| C | Colorado Cash Back, $750 per eligible filer, paid separately in 2022. |
| B | Alabama grocery rebate, $150 per eligible filer, paid separately in 2023. |

See `doc/salt-rebates.md`, `src/06co.for` lines 1310–16 and `src/01al.for`
lines 389–97 for the payment conventions. Eligibility on earlier returns is
unknown. The first calculator also extended the CO table beyond $50,000
and used the bracket intercept instead of AL's printed worksheet above
$100,000. These small rounding differences are included in the amounts.

## Return 557

Alabama 2024, Form 40 booklet pp. 7, 9–10, 19, 30–31. One employer paid
$225,007. Schedule A line 6 takes withholding. Social Security is
$168,600 × 6.2% = $10,453.20. Medicare is $225,007 × 1.45% = $3,262.60
plus $25,007 × 0.9% = $225.06 (2024 Form 8959 instructions p. 1).
The rounded $13,941 beats $5,000. Unemployment is exempt. Line 16 is
$225,007 − $13,941 − $29,794 − $3,000 − $600 = $177,672.
Line 17 is $4,918 + 5% × $77,672 = $8,801.60, rounded to $8,802.

TAXSIM gives $8,814.85. In `src/sstax.for` lines 134–42 and 195–201,
the joint $250,000 threshold gives zero additional liability. In
`src/01al.for` lines 177–89, altax only reduces this amount for
unwithheld liability. It cannot restore the $225.06 withheld above the
individual threshold. It uses $13,715.80 and taxable income $177,896.94.
The smooth rate calculation at lines 374–78 accounts for the rest.
Multiple employers could change the withholding.

## Evidence and scope

Read the form texts at b7bc33d34f71515604d7526d4bf89cab8ceff85c
with git show. Use AL Form 40 booklets for 2021, 2024 and 2025,
40A booklets and Schedule A for 2022–23, CO 104 books, DR 0104CN,
DR 0347 and US 1040 instructions, Schedule SE and Form 8959.
The 2023 AL RS exclusion is inferred from later schedules. The full
2022–23 AL 40 booklets, 2020 federal recomputation tables and the
later standalone CO addback publication were unavailable in these texts.

This is a sample calculator. It uses TAXSIM federal amounts, including
v10, v12, v17, v18, v24, v25, v28, niit and cares. The AL 2021 Part II
approximation uses the current EIC where the old calculation would be
needed and assumes the child credit is usable up to tax. The low-income
families with EIC have zero federal deduction here. Other households may
need a full 2020 recomputation. Other limits include no independent state
AMT, special income, carryovers, part-year adjustments, disability,
grant, student or dependency exceptions, or high-income CO addbacks.
No sampled Colorado AGI reaches $300,000. Cash gifts are assumed eligible,
pensions are taxable defined contribution distributions, spouses filing
separately live together and both itemize if one does. The comparison
cannot determine actual prior payments, ownership, employer count or
eligibility for earlier-year rebates from these columns.

</details>
