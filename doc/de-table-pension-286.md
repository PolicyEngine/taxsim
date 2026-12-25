# Delaware tax table, retirement income and credits

## Reproducing [#286](https://github.com/PolicyEngine/taxsim/issues/286)

The assigned branch and `origin/main` both started at `0bb0b40`.
The unmodified build matched the active snapshots. Four of the five
examples still failed. Both nonrefundable credit controls already
returned zero, but depended on inflated taxable income.

| Check | Active fixture and ID | Before | After |
|---|---|---:|---:|
| $9,390 wages, tax before credits / final | de-exclusion-table 1 | 110.46 / 0.46 | 110 / 0 |
| Social Security, original / swapped | de-joint-allocation 1–2 | 757 / 921.75 | 757 / 757 |
| Interest, original / swapped | de-retirement-controls 2–3 | 726 / 892.50 | 726 / 726 |
| 2025 pension less capital loss, AGI | de-retirement-income 2 | 20,000 | 19,000 |
| $2,500 business loss, taxable / final | de-exclusion-table 8 | 2,250 / 0 | 2,250 / 0 |
| $1,230 and $420 care expenses, final | de-retirement-controls 4 and 1 | 0 / 0 | 0 / 0 |

## Tax table

[30 Del. C. §1102(a)(10)–(14), (d)](https://delcode.delaware.gov/title30/c011/sc01/#1102)
sets the rates and delegates the tables to the Director of Revenue.
[2024 PIT-RES pp. 4 and 8](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=4)
require nearest-dollar entries, with 50 cents rounded up, and the
table below $60,000. Under option 88, also enabled by option 30,
line 23 is rounded for the tax without changing reported taxable
income. `delook` applies the schedule at the midpoint of the containing
$50 band, then rounds the tax to dollars. The two broader zero bands
below $2,000 produce the same zero. At $60,000 the schedule takes
over, starting at $2,943.50, which rounds to $2,944. The child care
and earned income credits are in whole dollars too. Default mode keeps
continuous rates and cents.

With option 88, an extra cent of wages usually leaves the tax unchanged
and `srate` is zero. An upward tax step can print 999. A downward step
can print -99. For example, equal whole-dollar incomes let either spouse
use the care credit. Reaching a tie can increase the usable credit.

This midpoint rule reproduces all 1,160 positive-tax rows in each
checked table, including [2009](https://taxsim.nber.org/historical_state_tax_forms/DE/2009/TY09_TaxTable.pdf),
[2010](https://revenuefiles.delaware.gov/docs/TY10_TaxTable.pdf),
[2013](https://revenuefiles.delaware.gov/docs/TY13_taxtable.pdf),
[2015](https://revenuefiles.delaware.gov/docs/TY15_taxtable.pdf),
[2023](https://revenuefiles.delaware.gov/2023/TY23_taxtable.pdf),
[2024](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf)
and [2025](https://revenuefiles.delaware.gov/2025/TY25_taxtable.pdf).
Applying the method back to 2000 relies on the unchanged rates below
$60,000. The earliest table checked was 2009. Earlier rate structures
through 1999 retain their schedules. The 2026 projection uses continuous
2025 rates in 2025 dollars, preserving the $2.03 estimate on
`de-exclusion-table` 20.

At $6,140, the midpoint is $6,125. Tax is $66 + 3.9% × $1,125, rounded
to $110. The continuous calculation gives $110.46. In `de-tax-table`
4–5, $6,149.49 and $6,149.50 select $110 and $112 respectively.
IDs 7–10 cover the switch to the schedule. A one-cent marginal trial
that crosses a step can yield the model's reported maximum of 999%.

## Exclusions, allocation and credit limits

* [Line 6](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/Instructions/PIT-RES_Instructions_2025-01.pdf#page=6)
  lists pension and eligible retirement income separately.
  [§1106(b)(3)](https://delcode.delaware.gov/title30/c011/sc02/#1106)
  splits jointly held investments equally. Count only positive net gains
  toward the exclusion, leaving capital losses in AGI. For the modeled
  nonmilitary pensions the cap is $2,000 under 60 and $12,500 from age
  60, including eligible investments at that age. Thus $23,000 federal
  AGI less the $4,000 pension gives $19,000.
* [Line 13](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
  prorates expenses when specific ownership is unavailable. Use each
  spouse's Delaware income after exclusions over the sum of both on
  the same basis. For allocation only, give a spouse with a loss zero
  weight. In the two issue pairs, joint taxable income is $28,500
  and $27,973. The table gives $1,197 and $1,166 before $440 of credits.
  In `de-joint-allocation` 3–6, splitting $30,000 in proportion to
  $54,500 and $23,500 gives table taxes of $1,474 and $476. Combined
  separate wins at $1,510 after credits.
* [Instructions pp. 8–10](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=9)
  and [PIT-RES lines 32–34](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT-RES_2024-01_PaperInteractive.pdf#page=2)
  limit nonrefundable credits before EITC. `desep` tries each whole
  dependent allocation at the year's credit amount. Only the lower
  taxable income column can use care credit, up to its remaining tax.
  On equal incomes the model uses the column with more tax left.
  In `de-joint-allocation` 7–10, $213 less $110 leaves $103 for care.
  In 11–12 the age credit exhausts this balance. In
  `de-retirement-controls` 1 and 4, $252 and $310 of personal credits
  cover all tax. In 5, the $166 refund comes entirely from EITC.
  The EITC is chosen as before, after line 33.

## Pending case audit

The original seven CSVs contained 55 rows. On the baseline, 17 already
matched all requested fields, including both federal standard deduction
trials. The $2,500 business loss already reduced federal AGI to $8,500.
Removing $3,000 of interest leaves $5,500 of Delaware AGI. There was
no need to change Form 461.

| Batch | IDs already passing | IDs promoted after the fix | Deferred in #286 |
|---|---|---|---|
| de-exclusion-table | 3–4, 6–7, 9–10, 12–13, 15–16, 18–22 | 1, 8, 11, 14, 17 plus corrected controls 2 and 5 | — |
| de-salt-standard-trial | 1–2 | — | — |
| de-salt-table | — | 1–21 | — |
| de-retirement-controls | — | 3 | — |
| de-retirement-income | — | 1–2 | 4, 5, 7, 10 |
| de-age-earnings | — | — | 1, 4 |
| dependent-filer-divisor | — | — | 3 |

Of the 48 promoted inputs, 46 match the original targets exactly.
`de-exclusion-table` 2 and 5 had table targets with option 88 off.
Their active expectations retain the smooth $5.50 on $2,250. IDs 8 and
11 check $6 with the option on. All four owe zero. In 3,000 swapped
pairs for 2023–25, final tax agreed throughout. Two 2023 pairs
differed in AGI under the line 11 calculation at the time of #286.

## Age exclusion and dependent deductions in [#202](https://github.com/PolicyEngine/taxsim/issues/202)

All seven deferred cases are now active with their original IDs and
line 12 AGI targets. The dependent divisor guard from #225 was already
in place after #610. On `de-age-exclusion` 1 the baseline and updated
builds both exclude $11,541.67 and return $235 of tax.

The [1972 act](https://www.legis.delaware.gov/SessionLaws/Chapter?id=27344)
and [§1106(b)(2)](https://delcode.delaware.gov/title30/c011/sc02/#1106)
apply throughout the modeled period. The [PIT-RES line 11 worksheet](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/Instructions/PIT-RES_Instructions_2025-01.pdf#page=7)
allows $2,000 at age 60 with earnings below $2,500 and line 10 at most
$10,000. Joint returns double all three amounts and require both spouses
to qualify by age. Combined separate returns test each column independently
before allocating itemized deductions. TAXSIM has no disability input.

Earnings include wages and signed business profits. The federal deduction
for self-employment tax already reduces line 10. In `de-age-earnings` 4,
earnings of $4,999.99 qualify and $4,943.50 on line 10 becomes $943.50.
In 5, earnings of exactly $5,000 disqualify the couple. The exclusion
can leave negative AGI even when the pension has been fully excluded.

The [1998 act](https://legis.delaware.gov/SessionLaws/Chapter?id=20188)
raised the single deduction from $1,300 to $3,250 in 1999.
[HB 411 §§2–3](https://legis.delaware.gov/SessionLaws/Chapter?id=19626)
retained it from 2000, including for a dependent filing a single return.
For 2000–08 the [historical deduction tables](https://taxsim.nber.org/historical_state_tax_forms/other/state_individualincome_rates-2000-2011-20110302.pdf)
corroborate the statute. The available Form 200-01 instructions agree
from [2009](https://taxsim.nber.org/historical_state_tax_forms/DE/2009/TY09_booklet_res.pdf#page=6)
through [2017](https://revenuefiles.delaware.gov/docs/TY17_instructions_res.pdf#page=5).

### Credit fields

[out.for](../src/out.for#L204) reports property tax credits in `v37`
(`pcred`, `t(8)`). The general credit field `sptcr` (`gcred`, `t(17)`)
includes personal exemption credits in Delaware, California and Iowa.
On `de-dependents` 39, `sptcr` is $110 and `v37` is zero.
The separate `v40` total (`credit`, slot 11) remains inconsistent.
Through 2023 it records only the computed EITC, which can exceed the amount
used. From 2024 it stays zero. Neither routine includes the personal
credit in `v40`. This reporting difference is unchanged.

### Six existing rows changed by #202

| Batch and ID | Verified change |
|---|---|
| de-business-loss-rate 924 | The $4,000 joint exclusion reduces AGI to $4,300. The $430 deduction plus $4,000 of exemptions eliminates $68.45 of tax. The marginal rate falls to zero and the first bracket applies. |
| state-threshold-controls 7 | At $10,000 the exclusion leaves $8,000. Deduct $800 and $900 of exemptions. Tax on $6,300 falls from $385.40 to $250.35 at a 7.45% bracket rate. The one-cent trial loses the exclusion and hits the 999% rate cap. |
| de-combined-separate-pension-exclusion 2 and 4 | One and two age additions respectively raise only `v34` from $6,500 to $9,000 and $11,500. |
| de-retirement-income 14 and standard-trial-r2 9915 | One age addition raises only `v34` from $3,250 to $5,750. |

## Audit of all 29 changed existing snapshots

The full run before updating snapshots identified the following changes.
Numbers are dollars except for rates, which are percentages. IDs are
`taxsimid` in the named CSVs. No existing federal liability changed.

### Table effects under option 30

Only `staxbc` and `siitax` changed on these 16 rows. A sum in the
third column gives the two separate table entries. The difference
between gross and final tax is unchanged, including EITC on the
$16,750 row and care on `issue-1478` 3.

| Batch | ID | Taxable income or table entries | staxbc before → after | siitax before → after |
|---|---:|---:|---:|---:|
| de-555-bracket-subtraction | 1 | 36,750 | 1,653.13 → 1,655 | 1,543.13 → 1,545 |
| de-555-bracket-subtraction | 2 | 56,750 | 2,763.13 → 2,765 | 2,653.13 → 2,655 |
| de-555-bracket-subtraction | 3 | 1,655 + 1,932 | 3,583.75 → 3,587 | 3,363.75 → 3,367 |
| de-555-bracket-subtraction | 4 | 16,750 | 585 → 586 | 431.33 → 432.33 |
| de-combined-separate-pension-exclusion | 1 | 2,265 + 1,710 | 3,972.25 → 3,975 | 3,752.25 → 3,755 |
| de-combined-separate-pension-exclusion | 2 | 2,765 + 2,071 | 4,832.50 → 4,836 | 4,392.50 → 4,396 |
| de-combined-separate-pension-exclusion | 3 | 2,210 + 1,655 | 3,861.25 → 3,865 | 3,421.25 → 3,425 |
| de-combined-separate-pension-exclusion | 4 | 346 + 346 | 690 → 692 | 250 → 252 |
| de-combined-separate-pension-exclusion | 5 | 2,210 + 1,655 | 3,861.25 → 3,865 | 3,641.25 → 3,645 |
| de-under60-pension-exclusion | 1 | 49,750 | 2,374.63 → 2,376 | 2,264.63 → 2,266 |
| de-under60-pension-exclusion | 2 | 51,750 | 2,485.63 → 2,487 | 2,375.63 → 2,377 |
| de-under60-pension-exclusion | 3 | 48,250 | 2,291.38 → 2,293 | 2,181.38 → 2,183 |
| de-under60-pension-exclusion | 4 | 50,750 | 2,430.13 → 2,432 | 2,320.13 → 2,322 |
| de-under60-pension-exclusion | 6 | 50,750 | 2,430.13 → 2,432 | 2,320.13 → 2,322 |
| issue-1478 | 2 | 2,712 + 2,529 | 5,241.60 → 5,241 | 4,691.60 → 4,691 |
| issue-1478 | 3 | 2,712 + 2,529 | 5,241.60 → 5,241 | 4,091.60 → 4,091 |

The first 14 rows move outside the runner's $1 comparison tolerance
against PolicyEngine's continuous values. Agreement falls from 446/579
to 432/579. The reference files in `tests/pe` are unchanged.

### Retirement controls under option 88

Both rows retain their original final tax.

* `de-retirement-controls` 1 excludes the full interest amount.
  `v32` 16,000 → 13,000, `v36` 12,750 → 9,750, `staxbc` 393 → 252,
  `sptcr` 330 → 252, `v38` 63 → 0, `v41` 4.80 → 3.90 and
  `srate` 4.80 → 0. No care credit is needed.
* `de-retirement-controls` 2 excludes all $25,000 of interest. The
  joint calculation wins. `v32` 60,973 → 57,973, `v36` 30,973 → 27,973,
  `staxbc` 726 → 1,166 and `v41` 3.90 → 5.55. The table is flat over
  the wage increment, so `srate` 5.53 → 0 and `frate` 11.34 → 12
  as the federal itemized deduction no longer increases with state tax.

### Reporting only

The older routine now reports only personal credits used in the existing
`sptcr` field. From 2000, `v41` reports the elected joint bracket or
the higher of the two elected separate brackets. Previously the last
trial could supply the rate even when joint filing won.

| Batch | ID | Field | Before → after | Reason |
|---|---:|---|---:|---|
| de-dependents | 2 | sptcr | 110 → 0 | No tax |
| de-dependents | 4 | sptcr | 110 → 0 | No tax |
| de-dependents | 6 | sptcr | 110 → 16.50 | Limited to tax |
| de-dependents | 14 | sptcr | 110 → 16.50 | Limited to tax |
| de-2024-salt-limit | 60 | v41 | 0 → 6.60 | Joint taxable 165,000 |
| de-2024-salt-limit | 61 | v41 | 0 → 6.60 | Joint taxable 165,000 |
| de-2024-salt-limit | 62 | v41 | 0 → 6.60 | Joint taxable 160,000 |
| de-2024-salt-limit | 63 | v41 | 0 → 6.60 | Joint taxable 665,000 |
| de-separate-salt-cap | 11 | v41 | 0 → 6.60 | Joint taxable 65,000 |
| issue-1478 | 1 | v41 | 5.55 → 6.60 | Joint taxable 108,371.24 |
| standard-trial-r2 | 21060 | v41 | 0 → 6.60 | Joint taxable 97,500 |

## Verification

* The standard build matched all 32,403 active rows. The unset-variable
  and row-order grid passed, as did the bounds build's input checks
  and all 15 source-splitting tests.
* Both builds returned the published tax at the first and last whole
  dollar of every one of the 1,162 bands in the 2024 PDF. The bounds
  build also reproduced 312 rows across 21 batches containing Delaware.
* An independent rate calculation matched 23,532 table and rounding
  probes. In 468 default single-filer comparisons across 2000–25, tax
  and rates were unchanged. Only the reported personal credit changed
  where the previous value exceeded tax.
