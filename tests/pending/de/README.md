# Delaware

Expected CSVs identify the fields checked for each input ID. `v32` is
state AGI and `siitax` is final state tax. Use eligible pension income
and equal ownership of the investments on joint returns.

* [PIT-RES line 6](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=6)
  lists “Amount of pension” separately from capital gains.
  `de-retirement-income` 1 and 2 each have $19,000 AGI after the
  $1,000 loss. The loss cannot create a negative exclusion or consume
  the $4,000 pension subtraction. See also the
  [2025 worksheet](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/Instructions/PIT-RES_Instructions_2025-01.pdf#page=6).
* [Line 11](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
  and [30 Del. C. §1106(b)(2)](https://delcode.delaware.gov/title30/c011/sc02/#1106)
  allow $2,000 at age 60 or older when earned income is less than
  $2,500 and line 10 does not exceed $10,000. Double the limits and
  exclusion for qualifying spouses. In `de-retirement-income` 4, 5,
  7 and 10, subtract $2,000 from $0, $2,499 and $10,000, and $4,000
  from $4,999. `dependent-filer-divisor` 3 also gives −$2,000.
  In `de-age-earnings` 1 and 4, earnings fall one cent below the
  respective limits. Subtract the exclusion after the SE adjustment.
* In `de-retirement-controls` 3, reverse the wages of active ID 2.
  [Line 13](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
  uses “the ratio of each spouse’s separate income to the total joint income”.
  With no specific allocation, the [joint tax](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf#page=2)
  of $1,166 less $440 of credits gives $726 in either order.

## Exclusions and the tax table

`de-exclusion-table` records taxable income (`v36`), tax before credits
(`staxbc`) and final tax in addition to AGI.

* ID 1 needs the table under option 88. The [PIT-RES instructions, p. 8](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=8)
  say “If Line 23 is less than $60,000, use the tax table to compute your tax liability.”
  Wages of $9,390 less $3,250 leave $6,140. The
  [2024 table](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf#page=1)
  says “6,100 6,150 110”. The $110 [line 27b age credit](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=9)
  covers the full amount. Continuous rates leave $0.46.
* IDs 2–22 need the single loss limit (#189). The Form 461 thresholds
  for [2023](https://www.irs.gov/pub/irs-prior/i461--2023.pdf#page=1),
  [2024](https://www.irs.gov/pub/irs-prior/f461--2024.pdf#page=1) and
  [2025](https://www.irs.gov/pub/irs-prior/f461--2025.pdf#page=1)
  all allow a $2,500 loss. Subtract it from $11,000, then remove
  $3,000 interest on PIT-RES line 6. At 64, $2,250 is taxable.
  Both the 2024 and [2025](https://revenuefiles.delaware.gov/2025/TY25_taxtable.pdf#page=1)
  tables give $6 ($5.50 by rate). Ages 66 and 75 get an extra
  $2,500 deduction and owe zero before credits.
* IDs 20–22 apply the model's 2026 projection to 2025 law. At age 64,
  scale the deduction and brackets by 3.10173 / 3.01137. The rate
  estimate is $2.03 on $2,152.48. These are projected amounts.
  The credit used equals precredit tax on all 22 rows.

Tracked in [PolicyEngine/taxsim#286](https://github.com/PolicyEngine/taxsim/issues/286).

## SALT limit and the tax table (#286)

In `de-salt-table`, [2024 PIT-RSA, line 5f](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT-RSA_2024-01_PaperInteractive.pdf)
limits deductible property tax to $10,000. All 21 rows owe zero. The
[2024 table, p. 1](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf#page=1)
gives $110 throughout the $6,100 to under $6,150 band. The
[PIT-RES instructions, p. 8](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=8)
require the table on line 24 below $60,000 and allow the $110 personal
credit on line 27a. In `src/08de.for:107–110,122`, the continuous
calculation exceeds the credit from $6,129 taxable. At $6,140 (ID 12)
it leaves $0.46 due. Option 30 uses the same calculation as option 88.

## State itemization with a federal standard deduction (#254)

For `de-salt-standard-trial`, `src/tcalc.for:38–45,49–56` zeroes
property tax and mortgage interest on the winning federal standard
trial. This prevents `src/08de.for:100–104` from counting either expense.
The 2024 instructions above say “you may still elect to itemize your
deductions on the Delaware return”. See also the
[2025 instructions, pp. 8 and 12](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/Instructions/PIT-RES_Instructions_2025-01.pdf#page=8).

* ID 1 deducts $10,000 plus $2,100 of interest on PIT-RSA, lines 5f and 8.
  The [2024 rate schedule](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf#page=3)
  gives $2,943.50 + 6.6% × $47,900 − $110. A cent of extra interest
  reduces state tax at 6.6%. The [2024 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--2024.pdf)
  allows $14,600 standard. The [IRS worksheet, section A](https://www.irs.gov/pub/irs-prior/i1040tt--2024.pdf#page=15)
  gives 24% × $105,400 − $6,957.50.
* ID 2 assumes both spouses itemize in Delaware and take federal
  standard deductions. The [2025 PIT-RSA](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/PIT-RSA_2025-01_PaperInteractiveIPM.pdf)
  and [PIT-RSW, lines 5–10](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/PIT-RSW_2025-01_PaperInteractive.pdf)
  limit property tax to ($40,000 − 30% × $50,000) ÷ 2 = $12,500.
  Deduct another $1,250 of interest. The [2025 rate schedule](https://revenuefiles.delaware.gov/2025/TY25_taxtable.pdf#page=3)
  gives $2,943.50 + 6.6% × $226,250 − $110. The wage rate is
  6.6% × 1.15 while the limit falls. The [2025 Form 1040, p. 2](https://www.irs.gov/pub/irs-prior/f1040--2025.pdf#page=2)
  allows $15,750 standard. [IRS Rev. Proc. 2024-40, p. 6](https://www.irs.gov/pub/irs-drop/rp-24-40.pdf#page=6)
  gives $57,231 + 35% × $33,725.
