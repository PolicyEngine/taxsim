# Child age cases awaiting separate fixes

[child-ages.csv](child-ages.csv) contains synthetic inputs. Run the columns through `idtl` as a TAXSIM CSV. Compare the named output with `expected`. The last five columns describe the check and are omitted from the input. `observed` records the branch result. Each check isolates one rule and retains the model's continuous rates and other assumptions. A return can have two independent checks. These cases are separate from the passing snapshots in `tests/expected`.

For the sibling cases, assume a 17-year-old supports the 18½-year-old sibling, who has no income. They share a home. The filer neither raises that sibling as their own child nor has legal guardianship. Younger children satisfy the applicable relationship and residence tests. No one qualifies through student status or disability. TAXSIM lacks these relationship details. For separate returns assume no qualifying separation.

## MA and MA-MIX · #268

[Massachusetts Form 1, lines 12–13](https://www.mass.gov/files/form-1_0.pdf#page=2) distinguishes “Child under age 13” for expenses from “under age 12, or dependents age 65 or over” for the flat deduction. [TIR 99-19, items 6–7](https://www.mass.gov/technical-information-release/tir-99-19-tax-changes-in-the-fiscal-year-2000-budget-other-than-the-capital-gains-and-the-repeal-of-the-pay-to-play-provisions) sets the one-dependent deduction at $2,400 in 2001 and $3,600 from 2002 through the end of the deduction.

Every row has one child under 12 and another aged 12½. The last column gives the correct flat amount before comparison with allowable expenses. Expected state tax holds other TAXSIM rules fixed and uses #268's Massachusetts count split. In MA the result returns to main. In MA-MIX the larger care limit also matters, so the corrected amount differs from both versions. These figures isolate the count error. Other limits, eligibility and rounding can still affect final tax. For 9012 the tax is 5.1% of $45,600, or $2,325.60.

## IN · Indiana grants its additional child exemption to a sibling without guardianship

[Indiana Bulletin 117, page 4](https://secure.in.gov/dor/files/ib117.pdf#page=4) says “Absent a guardianship or meeting the criteria for a foster child above, siblings, stepsiblings, nephews, nieces, etc., do not qualify for this exemption”. The [1998 instructions](https://forms.in.gov/download.aspx?id=2959#page=13) list “a son, stepson, daughter, stepdaughter, and/or foster child”. See the [state exemption history](https://www.in.gov/sba/files/Individual_Income_Tax_Deductions_and_Exemptions_-_June_2010.pdf#page=5). Keep $1,000 per exemption, plus $500 in 1997–98 or $1,500 thereafter for each qualifying younger child. ID 2 comes from the Indiana regression fixture. ID 2062000 isolates the sibling.

## PA · Pennsylvania tax forgiveness counts an ordinary dependent sibling as a child

[Act 7 of 1997, former §301(e.1)](https://www.palegis.us/statutes/unconsolidated/law-information/view-statute?ActNum=0007.&SessInd=0&SessYr=1997&txtType=PDF#page=13) says “spouse or child” and treats federal dependency as “prima facie” evidence. These cases stipulate the contrary relationship. The [tax compendium](https://www.pa.gov/content/dam/copapwp-pagov/en/revenue/documents/news-and-statistics/reportsstats/taxcompendium/documents/2021_tax_compendium.pdf#page=25) gives historical limits. In 1987, $5,000 is $500 above $4,500, leaving half the $105 tax. In 1988–93, $10,025 is more than $1,000 above $6,300 + $1,500 + $1,000 for the two qualifying children. No forgiveness remains.

## SIBLING · Federal EIC omits the pre-2005 test for raising a sibling as one's own child

The [1987 instructions](https://www.irs.gov/pub/irs-prior/i1040eza--1987.pdf#page=27) require a child “whom you cared for as your own child for the whole year” for the foster route. The [1993 instructions](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=72) say “A foster child is any child you cared for as your own child.” See also [1994](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=5) and [2001 Pub. 596](https://www.irs.gov/pub/irs-prior/p596--2001.pdf#page=14). The [2004 relationship test](https://www.irs.gov/pub/irs-prior/p596--2004.pdf#page=15) still requires “whom you cared for as you would your own child”. [2005 Pub. 596](https://www.irs.gov/pub/irs-prior/p596--2005.pdf#page=5) removes this condition.

Exclude only the 18½-year-old from the EIC calculation. Under these assumptions a 17-year-old with no remaining child gets zero. With a younger qualifying child use the one-child rate. Expected amounts were checked against a control with the sibling outside the age range, leaving other inputs fixed. No such control enters production.

## FILING · #166

These dependent returns retain single status. The [1987 instructions](https://www.irs.gov/pub/irs-prior/i1040eza--1987.pdf#page=27) require “married filing joint or head of household”. The [1990 IRS report](https://www.irs.gov/pub/irs-soi/90inar.pdf#page=66) says “Taxpayers could not take the credit if their filing status was single or married filing separately”. Federal EIC is zero.

## SEPARATE and SEPARATE21 · #145, legacy status 66

The separate flag survives the head-of-household recode of 66. [1991 Schedule EIC](https://www.irs.gov/pub/irs-prior/f1040sei--1991.pdf) excludes “married filing a separate return”. The [modern exception](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=14) requires separation facts. [Maryland §10-704](https://mgaleg.maryland.gov/mgawebsite/Laws/StatuteText?article=gtg&enactments=false&section=10-704) uses the federal credit, subject to state adjustments. With neither a joint return nor qualifying separation, expected federal EIC (SEPARATE) and Maryland refundable EIC (SEPARATE21) are zero. These probes use the legacy parser path, distinct from ordinary input 6.

## WI · #211 and #268

[2022 Wisconsin Form 1, step 1](https://www.revenue.wi.gov/TaxForms2022/2022-Form1-Inst.pdf#page=26) counts children meeting “the requirements of a ‘qualifying child’ for purposes of the federal earned income credit”. Two qualifying children give 11% of $4,010, or $441.10. Both versions use 34% in the older Wisconsin routine. This is a control for the pending integration.
