# Second Kentucky and Massachusetts draw, 2021–25

Fixed before comparison. Python Random(20270213), 500 per state-year in
year order, Kentucky first. Shuffle quotas independently across 5,000:
2,000 joint, 333 separate (nearest to one in fifteen), remainder unmarried.
500 low and 500 high total wages, 625 losses (business or shares),
625 with two benefit/business sources and 1,667 homeowners with mortgage
interest alone above the ordinary federal standard deduction. Other owners
can itemize too. No threshold search or survey weights.

Adults 18–90, up to six dependents including infants (0.5), students
through 23, other relatives at 24 and older parents. Assume support and
residence tests met, separate spouses apart all year, no disability,
private pensions, local bank interest, deductible home loans, cash gifts,
no subsidies or carryovers. Option 88 = 1, idtl = 2.

## Result

**No new kind of TAXSIM error identified.** The 88 remaining gaps all fit
the first draw's Massachusetts bank-interest and gift treatment. Under
the local-bank assumption the form gives lower tax. Bank location is
unobserved. As a separate check, applying only the known gift restriction
to these cases leaves a maximum absolute residual of $1.25.

Agreements within $5, out of 500 in each cell:

| Year | KY before | KY after | MA before | MA after |
|---|---:|---:|---:|---:|
| 2021 | 493 | 500 | 458 | 500 |
| 2022 | 497 | 500 | 469 | 500 |
| 2023 | 497 | 500 | 370 | 414 |
| 2024 | 496 | 500 | 447 | 500 |
| 2025 | 499 | 500 | 439 | 498 |
| Total | 2,482 | 2,500 | 2,183 | 2,412 |

Overall 4,665 before and 4,912 after. Of the 335 initial misses, 247
resolve. The known interest/gift gaps reach $30.65 in 2023 (86 cases)
and $53.20 in 2025 (two cases). See matax22, src/22ma.for 1391–1438.
The 2022 refund estimate appears on 458 returns and is added back in
both passes.

## Reproduction

From the root, run sequentially:

    tools/build.sh
    python3 -B draw2kyma/check.py
    python3 -B draw2kyma/check.py --all
    python3 -B draw2kyma/verify.py

The middle commands print returns.csv and differences.csv respectively.
Join by taxsimid. Both files are complete. Filter absolute form_gap > 5
for the final exceptions or absolute initial_gap > 5 for the first list.
Each gap is siitax + rebate (srebate) less the corresponding whole-dollar
form estimate. No sampling weights. The state calculations share TAXSIM's
federal AGI, taxable benefits, care credit, EITC and, for the 2021 Kentucky
care ceiling, pre-credit tax (v10, v12, v24, v25 and v28).

The starting calculation adapts the corrected sample2125kyma/check.py
at 4b58fdc804e6b468b0df35b0560ee7d9e80179cb. It reads the new rows but
still checks four ages for care and child credits, counts all dependents
for Kentucky family size and assumes positive gains. Both passes retain
the first study's joint versus combined comparison and pension split.
Forms below refer to the [archived texts](https://github.com/PolicyEngine/taxsim/tree/830015173fed10653ceb155c520e713f625122fd)
under KY or MA and the indicated year. No program tax routines changed.

## Checks by hand

The following corrections are to the comparison calculator. TAXSIM agrees
within $5 in each worked case. Dollar amounts here use form rounding.

* KY 206, 2021. The infant qualifies and the 76-year-old parent does
  not count toward family size (740 instructions, Family Size). Schedule
  ITC C gives 30% at $22,010 for two. Tax is 5% of $22,010 less $18,885,
  rounded to $156, less $47 credit = $109.
* KY 354, 2021. US Schedule D line 21 limits the $14,383 loss to $3,000.
  On 740 status 2 the second share is ($1,503 + $2,300 − $3,000)/2 =
  $401.50, fully sheltered. The first column pays 5% of $113,829.21
  less $401.50 and $2,690 = $5,537 (lines 10–12).
* KY 15, 2021. Under the pre-expansion estimate for 740 line 24, the
  $440.80 federal tax caps the credit base. At 20% that gives $88.
  Tax of $1,041 less 80% family credit ($833) and $88 leaves $120.
  For 495 the lower earner limits care to $1,828, giving $1,828 × 20%
  × 20% = $73 rounded, leaving $4,297. See 740 instructions on 2441-K.
* MA 631, 2021. Line 27 worksheet step 2 includes Schedule Y 9c.
  Removing $5,645 unemployment leaves $16,610 including interest,
  below the $17,400 no-tax ceiling. Lines 43 and 45–46 give $953
  earned income credit and the larger of $240 care or twice $180
  (age 1 and 75). Result −$1,313.
* MA 2547, 2023. Lines 11, 14 and 19 leave $113,797 − $2,000 − $4,000
  − $9,800 = $97,997. Line 46 includes ages 12, 7 and 89. Tax $4,900
  less 3 × $310 = $3,970. In 2024 case 3576 the fifth child also counts.
  $232,016 × 5% rounded less 5 × $440 = $9,401.
* MA 552, 2021. Schedule B lines 30–33 allow $2,000 of long loss
  against $2,715 dividends. ($217,755 − $2,000 payroll − $5,100
  exemptions + $715) × 5% gives $10,569.
* MA 5000, 2025. Short losses likewise reduce $4,006 dividends to
  $2,006 (Schedule B 20, 30). The [CB worksheet](https://taxsim.nber.org/historical_state_tax_forms/MA/2025/ma-dor-2025-inc-sch-cb.pdf#page=2)
  lines 7–11 and 20 retain the full $4,006. Rent $18,455/4 rounded
  less 10% of ($11,332 + $7,402 + $4,006 − $700) gives $2,410.
  Line 22 table tax $539 less $2,410 = −$1,871.

For the remaining known treatment, 2023 case 2523 has $102,259 wages
plus $1,748 local interest less $200 exempt, $2,000 payroll, $9,223
gift and $10,800 exemptions ($8,800 joint plus two dependents).
Adding $3,332 dividends gives $85,116. At 5% less two $310 credits
this gives $3,636. Reducing the gift by $200 gives TAXSIM's $3,645.80
before rounding. See [Form 1](https://taxsim.nber.org/historical_state_tax_forms/MA/2023/dor-2023-inc-form-1.pdf#page=2)
lines 5, 11, 15, 19–22 and 46 and Schedule Y 9c. In 2025 case 4846,
the separate filer's $8,363 less $559 payroll, $2,879 gifts and $5,100
exemptions leaves zero. The $8,026 long gain gives $401. Protecting
$1,058 interest from the deduction adds $52.90 before rounding.

## What the input cannot tell

* Bank location, split ownership of investments, unemployment and pensions,
  pension basis or public service. Assume shared investments and UI,
  equal pensions if both spouses are at least 55, otherwise primary.
* Actual student status, support, disability, custody, household costs,
  marital living arrangements, spouse's separate deductions and care eligibility.
* Mortgage use, actual gift eligibility, rental assistance, assessed home
  value and water charges. Assume eligible property below the CB ceiling
  and no additional charges. Loss rows assume no offsetting gross gains.

## What was missing from the texts

* Kentucky 2021 Form 2441-K itself. The instructions describe nonconformity.
  The pre-expansion calculation remains an estimate.
* Numeric Massachusetts line 22 tables for 2021–24. Use the 2025 5% bands.
* Massachusetts Schedule CB for 2021–23. Use annual limits and the later
  worksheet layout. These comparisons cannot independently validate every
  federal input or every line within the tolerance.
