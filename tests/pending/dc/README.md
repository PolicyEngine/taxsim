# District of Columbia

## Early learning credit

[Issue #393, item 104](https://github.com/PolicyEngine/taxsim/issues/393)
tracks the 2022 per-child cap. [D.C. Code §47-1806.15(b)–(c)](https://code.dccouncil.gov/us/dc/council/code/sections/47-1806.15)
and [2022 Schedule ELC, line 11 and instructions](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2022_Sch_ELC.pdf)
allow $1,045 at $157,200 of taxable income. Eligible care precedes September.
Row 7 in child-age-conformity.csv currently gives $10,742 with a $1,020 cap.
When the cap changes, update the active row and its below-limit control.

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
