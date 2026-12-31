# Second federal draw, 2021–25

See REPORT.md for results. Fixed before comparison, seed 20270217,
1,000 per year, IDs in year order. Each year randomly assign 400 joint
(200 with split wages), 66–67 separate and the balance unmarried.
Sample 250 primary ages 65–90 and 750 ages 18–64. Up to six dependents
include infants (0.5), children through 24 and dependent parents 60+.
Assume no students, so ages 19+ are qualifying relatives with no income.
Assume all dependents live with the filer and qualify for household status.
Separate spouses live together and may take the standard deduction.

Randomly assign 100 wage totals below $15,000, 100 above $250,000
through $330,000 and the rest between. Independently select 125 with
multiple nonwage sources among business, UI, pension and Social Security,
125 losses (business if present, otherwise shares), and 333–334 large
itemizers with acquisition interest, property tax and cash gifts. Other
assumptions follow the first draw below. No selection by tax outcome.

## Archived first draw

The following describes the original 800 only (commit 1ae1f95).
Its commands and results apply to that checkout.

From the repository root, fetch the independent text branch once. The
calculator reads the pinned commit with git show. No merge is needed.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 -B sample2125fed/draw.py | cmp - sample2125fed/returns.csv
    python3 -B sample2125fed/forms.py < sample2125fed/returns.csv
    python3 -B sample2125fed/compare.py < sample2125fed/returns.csv | cmp - sample2125fed/comparison.csv

Use Python 3.12 to reproduce the draw. For another sample, feed a CSV
with the same header and whole-dollar inputs into compare.py and omit
the pipe to cmp. Each invocation runs the worksheets first and then one
TAXSIM process. The scripts write only to standard output.

## Reading the comparison

Join on taxsimid. Initial is the first worksheet result, with no recovery
rebate and one EIC lookup at the larger income. First_delta and delta
subtract the respective worksheet result from TAXSIM. Over5 flags an
absolute final difference strictly above $5. Investigation is a triage
label for follow-up on new samples. The review below covers this draw only.

Unprefixed fields are worksheet amounts. Sim_ fields use the detailed
output. Tax is Form 1040 line 16 before credits, including the preferential
rate calculation. Child includes used nonrefundable other-dependent credit.
Refundable is the refundable child credit. For 2021 the other-dependent
amount is inferred from the balance because v22 repeats the refundable
amount. Fiitax includes NIIT, excludes wage payroll taxes and includes SE
tax only via the half-tax deduction and its effects. No premiums or
withholding. Negative tax means net refundable credits.

## Scope

Seed 20270199. Frequencies are illustrative choices for synthetic returns.
No population weighting or inference. U.S. residents with valid SSNs,
independent filers, no students, disability, blindness or special elections.
Children qualify by residence, support and relationship. Unmarried parents
qualify as heads of household. Separate filers lived together and can use
the standard deduction. Assume no advance child payments, third stimulus
payment, prior-year EIC election, carryovers or business assets producing
special gains. Pensions are taxable, dividends qualified, gifts eligible
cash and mortgage interest deductible acquisition interest. No state or
sales taxes claimed. Reported care costs are work-related to the extent
allowed by earnings. No exempt interest, tips or overtime deductions.

One active non-service business per primary filer. Form 8995-A is absent
from the text collection. For estimated=1 the zero business wage and basis
case interpolates the reduction across the phase-in range. The alternative
sufficient_wages_tax assumes enough business wages to avoid the limit.
These are sensitivity calculations. No conclusion about an incorrect
deduction follows from the three affected inputs. The calculator assumes
income below the AMT exemption phaseout, 2025 SALT phaseout and second
2021 care phaseout. It stops if preferential AMT needs a separate worksheet.
The ordinary AMT upper bound suffices on every sampled return.

## Reconciliation

The first pass missed 2021 Form 1040 line 30 (125 positive rebates) and
Worksheet B lines 7–11 (28 changed EIC amounts across all years). The EIC
lookup starts with earnings. At the AGI threshold the smaller credit wins.
The first and final amounts and both credits are retained for every row.

| Year | Initial within $5 | Final within $5 | Draw |
|---|---:|---:|---:|
| 2021 | 34 | 156 | 160 |
| 2022 | 155 | 158 | 160 |
| 2023 | 151 | 157 | 160 |
| 2024 | 152 | 158 | 160 |
| 2025 | 152 | 158 | 160 |
| Total | 644 | 787 | 800 |

For each table discrepancy, the first amount below is ordinary taxable
income. Look up its $50 band for the filing status on the indicated page
of that year's Form 1040 instructions. The addition is the rounded 15%
amount from the Qualified Dividends and Capital Gain Tax Worksheet.
The last column subtracts credits including any 2021 rebate.

| ID | Page | Ordinary income | Line 16 calculation | Final tax |
|---:|---:|---:|---:|---:|
| 48 | 76 | 99002 | 16335 | 16335 − 2700 − 810 = 12825 |
| 61 | 76 | 99104 | 17811 + 384 | 18195 |
| 101 | 71 | 55748 | 8008 | 8008 − 1400 = 6608 |
| 113 | 70 | 43050 | 5225 + 881 | 6106 − 1400 = 4706 |
| 217 | 73 | 91452 | 11359 + 434 | 11793 − 2000 = 9793 |
| 258 | 74 | 99795 | 16282 | 16282 − 4000 − 396 = 11886 |
| 344 | 72 | 62004 | 8953 + 722 | 9675 |
| 354 | 76 | 98747 | 17094 + 2757 | 19851 |
| 414 | 76 | 99749 | 17334 | 17334 |
| 560 | 69 | 47954 | 5608 + 726 | 6334 |

The continuous bracket calculations in src/tax01.for lines 356, 566
and 644–647 explain the near misses. ID 258 also retains 395.60 of care
credit. For 125 and 738 the larger itemized deduction reduces taxable
income but both elections yield zero line 16 tax.

For IDs 620, 641 and 745, income before QBI is 228375, 207543 and
200802. The excess over the Form 8995 threshold is 36425, 10243 and
3502. The respective 20% components of 1401, 3589 and 4096 fall to
380, 2854 and 3809 under the zero wage and basis assumption. With
sufficient wages, each tax agrees within $1. See src/law87.for lines
829–860 for the different treatment of service and other businesses.
