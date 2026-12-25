# Federal Schedule R and Maine’s elderly credit, 1978–2015

[PL 1977 c. 686 §11](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c686.pdf#page=7)
established two limits. Maine takes 20% of the federal credit received
after the federal tax limit, then caps the credit at Maine tax.
[PL 1985 c. 691 §33](https://lldc.mainelegislature.org/Open/Laws/1985/1985_PL_c691.pdf#page=23)
and [PL 1987 c. 504 §32](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=7)
retained those limits. The earlier provision was 36 M.R.S. §5130.
The 1987 law moved it to §5219-A.

## Federal rules

[IRC §22(c)–(d)](https://www.law.cornell.edu/uscode/text/26/22) and
Schedule R lines 10 and 15 for [1998](https://www.irs.gov/pub/irs-prior/f1040sr--1998.pdf#page=2),
[2015](https://www.irs.gov/pub/irs-prior/f1040sr--2015.pdf#page=2),
[2024](https://www.irs.gov/pub/irs-prior/f1040sr--2024.pdf#page=2) and
[2025](https://www.irs.gov/pub/irs-prior/f1040sr--2025.pdf#page=2)
use $10,000 for joint returns. The initial amount is $5,000 for one
qualifying spouse and $7,500 for two. With $16,500 wages and one senior,
15% × ($5,000 − $3,250) gives $262.50. Maine takes $52.50 of the
$75 tax on the 1998 return. This already worked on the branch for
[#394](https://github.com/PolicyEngine/taxsim/issues/394).

[TRA 1986 §102](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=16)
and the [1987 Form 1040 instructions, p. 16](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=16)
give the following amounts for taxpayers eligible for a standard deduction.

| Filing status | No boxes | Basic with any age or blindness box | Per box |
|---|---:|---:|---:|
| Single | $2,540 | $3,000 | $750 |
| Joint or qualifying surviving spouse | $3,760 | $5,000 | $600 |
| Head of household | $2,540 | $4,400 | $750 |
| Married filing separately | $1,880 | $2,500 | $600 |

A dependent limits the basic amount to the greater of $500 and earned
income, then adds the age and blindness amounts. Separate filers cannot
take the standard deduction if their spouse itemizes. CSV has no fields
for blindness or a separate spouse’s election. Maine also allows the
additional exemptions on a separate return for a spouse with no gross
income who is nobody else’s dependent. The CSV interface cannot establish
those facts or supply a separate spouse’s age.

## Maine in 1987 and 1988

- In 1987, [c. 504 §§8, 11–12, 15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=5)
  and [c. 772 §37](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c772.pdf#page=10)
  allow $1,000 and a $9 credit for each federal exemption and each age or
  blindness box. Taxable income is zero when Maine AGI does not exceed
  allowable federal deductions and exemptions, adjusting itemized expenses
  under §5125. At $9,200, taxable income is $5,500 and Maine tax is $100.
  The $18 credit plus 20% of the $460.50 allowed federally covers the tax.
- In 1988, [c. 819 §§2, 4, 6–9](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c819.pdf#page=5)
  replaces the standard deduction with a credit even for itemizers. The
  amounts are $60 single, $50 separate, $88 head and $100 joint or
  surviving spouse. With zero federal exemptions, cap it at the greater
  of $10 and 2% of earnings.
- [Chapter 892 §2](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c892.pdf#page=4)
  replaces the original flat personal credit. Count at least one federal
  exemption, then add age and blindness boxes. The amount per exemption
  starts at $55, rises to $65 at the first Maine AGI cutoff and falls to
  $30 at the second. The cutoffs are $20,000 and $25,000 single or separate,
  $30,000 and $37,500 head, and $40,000 and $50,000 joint or surviving spouse.
  These credits and the [care credit under §5218](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c772.pdf#page=10)
  are nonrefundable. See the [state rates](me-rates.md).

## Implementation and tests

The federal routines store the allowed credit from `eldschr` in
`c(240)`. The function applies the federal tax limit after earlier credits
and any applicable minimum tax. It follows TAXSIM’s assumption that
separate filers lived together, so they get no credit under §22(e).
For federal years from 1987, `tcalc2` removes the CSV dividend increment
of $0.001 for Maine’s calculation and restores the original federal
results afterward. Earlier routines already remove the increment.

[fed-elderly-1987-me-1986-88.csv](../../tests/cases/fed-elderly-1987-me-1986-88.csv)
covers #394. Electing itemization leaves enough tax to observe the full
Schedule R credit in recent years. The tests for [#380](https://github.com/PolicyEngine/taxsim/issues/380)
in `me-elderly-allowed.csv`, `me-schedule-r.csv` and
`me-elderly-review-v2.csv` cover tax limits, AMT, child care, separate
filers and the dividend adjustment.

## Existing snapshot review for #394

The 87 changed rows use TAXSIM’s continuous schedules. The federal checks
use [1987 rates, p. 47](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=47),
[Form 2441](https://www.irs.gov/pub/irs-prior/f2441--1987.pdf),
[Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1987.pdf) and
[Form 6251](https://www.irs.gov/pub/irs-prior/f6251--1987.pdf).

| Case and taxsimids | Check |
|---|---|
| me-1978-nonprop 1–3, me-household-income-1978 1–6, 13–30, 37 | The $75 refund disappears. Credits applied to income tax stop at $3–$22. The separate [property relief program](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c721.pdf#page=4) is unchanged. |
| me-standard-deduction 190–193, 229 | Maine tax before credits is $958.40, $866.40, $866.40, $784 and $1,004.40. Subtract $0, $9, $9, $18 and $0. |
| me-legacy-brackets 10 | $4,700 is below $3,750 + $1,900. Maine taxable income and tax are zero. |
| me-legacy-brackets 3–9 | In 1988 the first two get credits capped at $120. The rest get $115, leaving $5, $165 and three rows at $540. |
| me-allowed-losses 9–12, me-mode-pairs 29–30, me-income-controls 1–2 | $60 + $55 against $120. Option 89 suppresses state tax on the last two rows, which still report $115 in credits. |
| pre-1998-credits 87, 8705, 8707–08, 8770 | Regular tax is $460.50, $807.50, $807.50, $705 and $0. Care uses $648 and $324 on 8705 and 8707. The standard deduction wins ties on 8705 and 8770, changing AMT income without adding AMT. |
| pre-1998-credits 8730–32, 8740–42, 8750–52, 8760–62 | Deductions are $3,750, $5,150, $5,600 and $6,200 by group. Schedule R covers all remaining regular tax. |
| dividend-ct-review 13, hi-renter-credit-tolerance 17, mfs-with-dependents-variants 51, va-1989-retirement-age-credit 61, wi-homestead-marginals 27–28 | Regular tax is $13,738.83, $5,345.30, $8,480, $1,330.50 and twice $0. The Virginia case gets $187.50 on Schedule R. No state outputs change. |
| state-property-credits-il-mo-wi-in-ks-me-ca 26543–54, 26657, 26793 | Missouri uses the [federal standard amount](https://mdh.contentdm.oclc.org/digital/collection/p16795coll26/id/71101/) and [federal tax after Schedule R](https://mdh.contentdm.oclc.org/digital/collection/p16795coll26/id/71102/). Only 26546–48 deduct federal tax, about $580.50. For each successive triple and the last two IDs, Missouri tax before property credits is $0, $208.63, $43.75, $88.50, $46.25 and $0. |
| state-property-credits-standard-pass 4601 | [Vermont’s 25.8% rate](https://ljfo.vermont.gov/assets/Publications/2026-Fiscal-Facts-Booklet/REVENUE-HISTORY.pdf#page=2) on $2,080.50 gives $536.77 before the unchanged $110 property credit. |
