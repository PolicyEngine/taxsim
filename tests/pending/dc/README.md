# District of Columbia

`dc-homeowner-credit-limit` has two homeowners aged 72 whose Schedule H
credit is above the $1,025 limit. The expected CSV lists the fields
checked: federal tax, D.C. tax and the credit (`v37`). Amounts use the
rate schedules, before any tax-table rounding.

Two errors hid each other here:

1. The 2014-18 limit read a table that starts in 2019, so these rows got
   $1,200 in 2017 and $1,375 in 2018. #268 fixes that.
2. TAXSIM clears property tax on the standard deduction pass, and D.C.
   reads the cleared amount, so the homeowner loses the whole credit.
   [#232](https://github.com/PolicyEngine/taxsim/pull/232) fixes that.
   Until it lands, both rows give a credit of zero, with D.C. tax of
   $557.50 and $256. Once it does, move them to `tests/cases`.

| | ID 1, 2017 joint | ID 2, 2018 single |
|---|---:|---:|
| Wages | $30,000 | $20,000 |
| Federal standard deduction | $15,200 | $13,600 |
| Federal exemptions | $8,100 | none |
| Federal tax, 10% | $670 | $640 |
| D.C. standard deduction | $10,275 | $13,600 |
| D.C. exemptions | 4 × $1,775 = $7,100 | none |
| D.C. tax before credits | $400 + 6% × $2,625 = $557.50 | 4% × $6,400 = $256 |
| Schedule H: $6,000 less 3% of income | $5,100 | $5,400 |
| Limit | $1,025 | $1,025 |
| D.C. tax | −$467.50 | −$769.00 |

Sources: the [2017 D-40 booklet](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2017%20FINAL%20D-40%20D-40EZ_BOOK%2010.31.17.pdf)
(PDF pages 10, 27 and 43) and the
[2018 booklet](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2018%20D-40%20D-40EZ%20Booklet_Optimized.pdf)
(PDF pages 13, 29 and 45). Neither makes the credit depend on itemizing.

Cross-check: the same households renting at $30,000 a year also have
$6,000 of tax under the 20% rule, and TAXSIM gives them these amounts.

## Federal inputs to the childless EIC

`dc-eic-federal.csv` gives the credit (`v39`) under
[D.C. Code §47-1806.04(f)(1)(C)](https://code.dccouncil.gov/us/dc/council/code/sections/47-1806.04).
The expected file keeps the unrounded maximum on row 2.
The [annual parameters](../../../doc/older-dependents.md#district-of-columbia)
and the original case names in the comments identify the calculations.

* [#161](https://github.com/PolicyEngine/taxsim/issues/161) affects rows 1,
  2 and 2423. Only passive income belongs in the Schedule E part of
  [IRC §32(i)](https://www.govinfo.gov/content/pkg/USCODE-2021-title26/html/USCODE-2021-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.htm).
  Treat `scorp` as active and `otherprop` as passive rent. See the
  [2024 investment worksheet](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=6).
* [#267](https://github.com/PolicyEngine/taxsim/issues/267) affects rows 3
  and 103. Taxable alimony in `nonprop` increases AGI but contributes
  [no earnings](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=8).
* [#191](https://github.com/PolicyEngine/taxsim/issues/191) affects row 701.
  Option 89 duplicates professional income in Schedule E. The ordinary
  income control is row 702 in `older-dependents-review-v7.csv`.
