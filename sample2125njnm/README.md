# New Jersey and New Mexico, 2021–25

This is a synthetic comparison with the resident forms. The sample is balanced
by year and state. Its percentages do not estimate population error rates.
No survey data enter the draw. The seed is 20270104.

## Reproduction

Run these commands one at a time at the repository root with Python 3.10+
and a Fortran compiler. The forms are read with git show at
b7bc33d34f71515604d7526d4bf89cab8ceff85c.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 sample2125njnm/check.py draw | cmp - sample2125njnm/returns.csv
    python3 sample2125njnm/check.py sample2125njnm/returns.csv --audit | cmp - sample2125njnm/differences.csv

For another set of households, use the same header and supply its path
without --audit. Use positive ages below one for infants. Zero denotes
an unused slot. The first pass used 0 for the 54 infants, leaving them
out of age tests. The corrected draw records 0.5 for those same children.
The --initial switch reproduces the first pass. The --audit switch runs
both in sequence. Its cause labels describe this sample only.

## Reading differences.csv

All amounts are dollars. Join id to taxsimid. Negative tax means a refund.
The forms column is gross tax less the four following credit columns.
The federal inputs are v10 (AGI), v12 (taxable Social Security), v17
(itemized deductions), v24 (care credit) and v25 (EIC). The standard
deduction comes from the annual federal chart, including when v13 is
zero because the taxpayer itemized. For these itemizers, Schedule A line
5e is v17 less mortgage interest and cash gifts. When capped, line 5a is
estimated using tax before the separate payment, as in tcalc2.for 210–225.
The CSV does not give the uncapped Schedule A amounts individually.

* delta = siitax minus forms.
* prior_payment = srebate, an estimate using an earlier qualifying return.
  See src/rebatef.for, priorrebate lines 355–391. It is outside the current
  NJ-1040 or PIT-1. Its eligibility cannot be checked from current inputs.
* form_gap = delta plus prior_payment. Compare its absolute value to $5.
  The initial columns repeat both comparisons before corrections.
* changes lists affected inputs or calculator steps. remaining distinguishes
  off-return payments, conditional results and state calculation differences.

| Year | Raw within $5 before | Raw after | Current form before | Current form after |
| --- | ---: | ---: | ---: | ---: |
| 2021 | 129 | 134 | 153 | 160 |
| 2022 | 73 | 80 | 144 | 157 |
| 2023 | 73 | 80 | 135 | 157 |
| 2024 | 150 | 160 | 150 | 160 |
| 2025 | 143 | 157 | 143 | 157 |
| Total | 568 | 611 | 725 | 791 |

## Reconciliation

The nine remaining current-form differences are all in New Mexico. The
following calculations hold the same row's federal results fixed. The
last column is siitax plus srebate, before rounding. PIT-TRT uses the
printed table and its upper schedule, including its published base amounts.

For the first five itemizers, worksheet steps 7–10 cap the add-back at
itemized less standard. Subtracting this capped add-back from itemized
leaves the full standard deduction. See PITbook2022 PIT-1-23 and
PITbook2023 PIT-1-23–24. In src/32nm.for, nmtax22 lines 1222–1245 use
zero for step 7 and the federal standard amount is zero when itemizing.

| ID | AGI | Itemized | Maximum add-back | PIT-1 line 17 | Gross less credits | TAXSIM current |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 254 | 136686 | 16907 | 3957 | 123736 | 5781 | 5877.68 |
| 285 | 111883 | 22620 | 3220 | 92483 | 4122 | 4170.22 |
| 448 | 114771 | 15577 | 1727 | 100921 | 4663 | 4817.04 |
| 451 | 104534 | 21610 | 810 | 83734 | 3696 − 75 = 3621 | 3764.76 |
| 478 | 175255 | 18339 | 4489 | 161405 | 7627 | 7789.57 |

For 2025 the PIT-1-24 worksheet step 4 uses Schedule A line 5e.
The two single filers were below the federal phaseout. The federal limit
was $40,000. Line 1228 of nmtax22 still limits the base to $10,000.

* 724. Schedule A taxes 10,944 times 0.8535 round to 9,341.
  226,721 + 9,341 − 33,554 = 202,508. Tax 9,379 versus 9,341.39.
* 800. Schedule A taxes 16,591 times 0.7379 round to 12,242.
  273,771 + 12,242 − 28,871 = 257,142. Tax 12,527 versus 12,242.43.

For separate filers, PIT-ADJ permits half the joint capital gain deduction.
The calculations assume no spouse income and ordinary portfolio gains.

* 294. PITbook2022 ADJ-6 line 15. Half of the rounded 40% of 23,787
  is 4,758 rounded. 136,552 − 12,950 − 4,758 = 118,844.
  Tax 5,617 versus 5,386.27. Line 1210 halves only the $1,000 limit.
  A spouse with an equal gain could justify the program's deduction.
* 741. 2025 PIT-ADJ ADJ-5 line 16. Half of the $2,500 joint cap
  is $1,250. 45,038 − 15,750 − 1,250 = 28,038. PIT-TRT gives
  1,013. PIT-RC line 25 gives 4 × 424 / 2 = 848. Tax 165 versus
  105.54. Line 1212 uses the full $2,500. The business-sale exception
  is outside this sample.

## Scope and limitations

* Assume full-year residents, no disability, no carryovers, taxable pensions
  owned by the primary, qualifying children, private homes and no special
  county rebate. Separate filers report their own half of shared home costs.
  Their spouses are resident, under 65 and have no other income or children.
  The original calculation halved the housing entries again and assumed a
  higher-income spouse for the low-income rebate.
* Care expenses are shared equally among children under 15 for 150 days
  in New Mexico. On 149 the four children reach the $1,200 family cap.
  The federal refundable credit appears on Schedule 3 line 13g in 2021,
  leaving line 2 zero for PIT-RC line 21. Follow the printed form here.
  The first calculation used one child and subtracted the refundable credit.
* State EIC age waivers were missing initially. The New Mexico expansion
  calculation covers wage-only eligible young adults in this sample.
  The initial Schedule A split used net state tax after prior payments.
* The supplied texts lack separate New Mexico 2021 and 2024 PIT-TRT
  tables. Use the 2021–24 rates on page 2 of PIT_rates_2005_2025 and
  check every result against the 2023 table under the same schedule.
  The 2024 PIT-ADJ instructions are also missing. The adjacent years
  support the assumptions about Social Security and gains. No complete
  calculation of the earlier payment entitlements is available here.
* The model covers the sampled combinations, including positive gains,
  ordinary cash gifts and one business. Additional income types, partial
  residence, special sales and other elections need their own worksheets.
