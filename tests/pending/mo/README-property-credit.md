# Missouri property tax credit

The `mo-property-credit` cases use full-year owners when rent is zero.
When both amounts are positive, assume the claimant rented, then bought,
and entered only tax for the owned period. Count 20% of qualifying rent,
up to $750. Cap property tax and the combined amount at $1,100.

| Year | MO-PTS lines 9–13 | MO-PTC credit chart |
| --- | --- | --- |
| 2022 | [Schedule](https://dor.mo.gov/forms/MO-PTS_2022.pdf#page=2) | [p. 17](https://dor.mo.gov/forms/MO-PTC%20Instructions_2022.pdf#page=17) |
| 2023 | [Schedule](https://dor.mo.gov/forms/MO-PTS_2023.pdf#page=2) | [p. 14](https://dor.mo.gov/forms/MO-PTC%20Instructions_2023.pdf#page=14) |
| 2024 | [Schedule](https://dor.mo.gov/forms/MO-PTS_2024.pdf#page=2) | [p. 14](https://dor.mo.gov/forms/MO-PTC%20Instructions_2024.pdf#page=14) |
| 2025 | [Schedule](https://dor.mo.gov/forms/MO-PTS_2025.pdf#page=2) | [p. 14](https://dor.mo.gov/forms/MO-PTC%20Instructions_2025.pdf#page=14) |

## Net income, joint allowance and chart

ISSUE: to be filed (mo-property-credit-chart-and-eligibility)

PR #269 also addresses these calculations. References below use the
owner-cap branch of `src/26mo.for`. IDs 2201–2508 start with the
two-digit tax year. Option 30 keeps the housing inputs in the trial.

* Suffixes 01, 03, 04 and 07 have $30,001 net after any $4,000 joint
  allowance. Suffixes 02 and 08 have $28,000 as part-year owners.
  Lines 705–712 and 718–727 never enforce the $30,000 full-year and
  $27,200 part-year form limits. A tax payment alone cannot establish
  full-year ownership. IDs 1–4 repeat 2301 with defaults or option 88,
  with and without forced itemization. Line 725 removes only one step
  by default. The income limits still preclude any payment.
* ID 6 has $20,000 gross and $800 of allowable tax. The
  [2023 claim, line 7](https://dor.mo.gov/forms/MO-PTC%20Print%20Only_2023.pdf#page=2)
  allows $2,000 for this couple. Lines 700–703 subtract both $4,000 and
  $2,000. At the correct $18,000 net, the $776–800 column gives $641.
* The [2023 claim, line 12](https://dor.mo.gov/forms/MO-PTC%20Print%20Only_2023.pdf#page=3)
  requires the chart. At $30,000 net the $976–1,000 column is blank
  (suffixes 05 and 06). At $15,000 it pays $959 (ID 5).
  Lines 718–727 use the exact income and tax instead of chart bands
  even with option 88.

## Federal deduction election

Issue #254 covers the standard trial clearing property tax at
`src/tcalc.for:38–42,62–66`. The itemized trial retains the expense.

* `mo-property-standard` IDs 88 and 89 use the default and forced
  standard elections. At $14,299 the 2024 chart above refunds all
  $1,100. The [2024 federal standard deduction](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=34)
  is $16,550 at age 65, so federal income tax is zero.
* `mo-property-election` ID 305 exceeds the 2023 $30,000 owner limit.
  The itemized trial pays a credit anyway. With no credit the
  [2023 standard deduction](https://www.irs.gov/pub/irs-prior/i1040gi--2023.pdf#page=34)
  of $15,700 wins, so itemized deductions (`v17`) are zero.
