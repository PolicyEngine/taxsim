# State child and care credits and separate returns

Issues #161, #165, #166, #209 and #212. The [136 cases](../tests/cases/state-child-mfs-co-id-md-mo-ne-nm.csv)
ran first on a fresh build of `e63e952b`. [Results](../tests/expected/state-child-mfs-co-id-md-mo-ne-nm.csv)
include state care (`v38`), earned income (`v39`), child (`sctc`) and
poverty (`sptcr`) credits. Option 88 selects worksheet steps, including
when enabled by option 30. The default interpolates between table entries.
Option 79 shifts state law while retaining the federal return year.

## Findings

**Colorado.** DR 0347 [2018](https://tax.colorado.gov/sites/default/files/DR0347_2018.pdf#page=3),
[2020](https://tax.colorado.gov/sites/default/files/DR0347_2020.pdf#page=3)
and [2021](https://tax.colorado.gov/sites/default/files/documents/DR0347_2021_V2.pdf#page=3)
transfer one credit to [DR 0104CR](https://tax.colorado.gov/sites/default/files/DR0104CR_2020_V2.pdf).
The two state routines now share the calculation from 2011, when the old
code started taking the tentative amount. [§39-22-119](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2018-title-39.pdf#page=319)
applies the rate to the allowed federal credit, including the refundable
2021 amount. Case 62020 falls from $290 to zero. Cases 61812–13 get half
of $500 and $310. With zero federal liability and AGI through $25,000,
[§39-22-119.5](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=413)
allows an alternative in 2014–16 and 2018–25. Use 25% of costs limited
by each spouse's earnings, capped at $500 for one child under 13 or
$1,000 for two or more. Cases at $18,000 and $21,900 check zero liability
with the artificial dividend and with dividends omitted by option 49.

DR 0104CN [2024](https://tax.colorado.gov/sites/tax/files/documents/DR_0104CN_2024.pdf#page=2)
and [2025](https://tax.colorado.gov/sites/default/files/documents/DR_0104CN_2025.pdf#page=2),
lines 3, 6 and 9, include each upper endpoint. The declining tables now
use `tablk3`. At $30,000 an older child gets $1,905 or $1,949 by year.
At $30,001 in 2024 the default gives $1,904.97 and option 88 gives $1,740.
For the deduction add-back, the [booklet](https://tax.colorado.gov/sites/default/files/documents/Book104_2025.pdf#page=9)
says “exceeds” but [§39-22-104(3)(p.5)](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=389)
and [the implementing rule](https://www.coloradosos.gov/CCR/GenerateRulePdf.do?ruleVersionId=12424#page=13)
include equality. The existing code already removes the $0.001 marker.
Cases 62511–14 retain $265,299.99 taxable just below $300,000 and
$284,000 at equality, with or without the marker.

**Idaho.** The [2021 corrections](https://tax.idaho.gov/taxes/income-tax/individual-income/instruction-2021/)
cover Form 40 line 25 and Form 39R Part B line 6. The $8,000/$16,000
caps already allow $6,000 in 132191. A 17-year-old now yields $205 with
explicit ages as with the 2021 `dep17` count. The broader `dep18` includes
18-year-olds. The [2018](https://tax.idaho.gov/wp-content/uploads/forms/EIN00046/EIN00046_02-25-2019.pdf#page=3)
and [2024 filing charts](https://tax.idaho.gov/wp-content/uploads/forms/EIN00046/EIN00046_10-23-2024.pdf#page=4)
require separate filers of any age to file from $5 gross income.
[Line 32](https://tax.idaho.gov/wp-content/uploads/forms/EIN00046/EIN00046_10-23-2024.pdf#page=10)
adds $10 in 132404, leaving −$230. The existing gross-income estimate
uses positive profits where receipts are unavailable.

**Maryland.** Both paths already work. [2021 worksheet 21B](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2021.pdf#page=24)
refunds only the excess, once, giving −$160 in 211.
[2024 worksheet 18B](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=22)
allows separate returns and has no EIC investment test. [§10-709](https://mgaleg.maryland.gov/mgawebsite/Laws/StatuteText?article=gtg&section=10-709)
allows both earnings and modified AGI up to the guideline, including
equality despite the worksheet wording. The credit is limited to 5% of
earnings or tax remaining after EIC. Case 212 has $14,101 gross, below the
[$14,600 filing threshold](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=9).
[§10-809](https://mgaleg.maryland.gov/mgawebsite/Laws/StatuteText?article=gtg&section=10-809)
leaves no tax to offset. With the same wages and $12,100 dividends,
214 gets $125. Cases 215–16 cross the $15,060 guideline by one cent.

**Missouri.** [MO-1040 line 44](https://dor.mo.gov/forms/MO-1040%20Instructions_2024.pdf#page=10)
and [MO-WFTC line 2](https://dor.mo.gov/forms/MO-WFTC_2024.pdf) exclude
separate filers. Case 261 already got zero, while head of household
262 gets $263.42. Option 49 can hide federal status and leave a positive
federal EIC. Missouri now checks restored status independently.
[2023](https://dor.mo.gov/forms/MO-WFTC_2023.pdf) excludes separate
filers. The 2024 and [2025](https://dor.mo.gov/forms/MO-WFTC_2025.pdf)
forms also exclude taxpayers claimed as dependents.

**Nebraska.** [2021 Form 2441N](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2021/f_2441n.pdf)
already limits case 282105 to $500 × 50% = $250. The [2024](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/f_2441N.pdf)
and [2025](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/f_2441N.pdf)
calculations now use the same [earnings after losses](https://www.irs.gov/pub/irs-prior/i2441--2024.pdf#page=4).
They already count children under 13 separately from the under-six
parent credit. At $22,000 the default gives 31.5% × $3,000 = $945
and option 88 gives $930. At $21,000 both give $960. The [2024](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/2024_Tax_Calculation_Schedule.pdf)
and [2025 schedules](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/2025_Tax_Calculation_Schedule.pdf)
give separate filers the single brackets. The default uses unrounded
cumulative tax. Option 88 uses the printed bases, so the marginal rate
can jump at a bracket boundary when the base rounds up.

**New Mexico.** [2021 PIT-RC lines 21–22](https://realfile.tax.newmexico.gov/2021pit-rc.pdf#page=2)
specify [Schedule 3 line 2](https://www.irs.gov/pub/irs-prior/f1040s3--2021.pdf),
correcting the [RC-9 prose reference](https://realfile.tax.newmexico.gov/2021pit-rc-ins.pdf#page=9)
to line 1. [Form 2441 line 10](https://www.irs.gov/pub/irs-prior/f2441--2021.pdf)
goes to line 13g, leaving no offset in 3201–03. For separate returns,
halve the [net day care credit](https://www.nmlegis.gov/Sessions/15%20Regular/final/SB0299.pdf#page=5)
and [child income credit](https://www.nmlegis.gov/Sessions/23%20Regular/final/HB0547.pdf#page=29).
[2024 PIT-RC pp. 8–11](https://klvg4oyd4j.execute-api.us-west-2.amazonaws.com/prod/PublicFiles/34821a9573ca43e7b06dfad20f5183fd/39fea718-6ed3-4972-9c82-e857368954c9/2024pit-rc-ins.pdf#page=8)
gives $240 and $311 in 3205, carried to [PIT-1 line 24](https://klvg4oyd4j.execute-api.us-west-2.amazonaws.com/prod/PublicFiles/34821a9573ca43e7b06dfad20f5183fd/eb517a58-1703-4772-97b9-0e7c54c6d4bb/2024pit-1-ins.pdf#page=32).
Assume the reported income and children cover the household. Case 37
already receives [two $250 payments](https://www.nmlegis.gov/Sessions/22%20Special/final/HB0002.pdf#page=2)
and [the $250 income-tested rebate](https://www.nmlegis.gov/sessions/22%20Regular/final/HB0163.PDF#page=13).

## Audit of all 77 changed existing rows

Each row below for `numlt` applies to **both** `numlt-age-route.csv` and
`numlt-count-route.csv`. Append each two-digit suffix to its prefix.
Colorado's changes flow through total credits and tax, including the
marginal rate where the slope or next band changes. No federal fields changed.

| Fixture and IDs | Credit before → after, in dollars |
|---|---|
| `numlt` 614, 615, 616 each with 05, 06, 12 | Care of 965 for 05 or 465 for 06/12 → half the allowed federal amount, respectively 300, 287.50, 280 by year |
| `numlt` 61491, 61591, 61691 | Care 465 → 102.50, 87.50, 77.50 after the lower federal liability with two dependents |
| `numlt` 618 with 05, 06, 12, 91 | Care 500 for 05 or zero for the others → 250 each |
| `numlt` 624 and 625 with 05 | Regular plus younger credit 3,480 → 3,620 and 3,519 → 3,702 |
| `numlt` 624 and 625 with 06, 12, 13, 16, 92, 91 | Older credit 2,070 → 1,905 and 2,117 → 1,949 per child. Suffix 91 has two qualifying children, the others one |
| `numlt` 62494, 62594 | One in each band, 5,550 → 5,525 and 5,636 → 5,651 |
| `child-age-inherited` 10, 11 and 20, 24 | At 51,000, stepped 1,673 → 2,073 and interpolated 1,718 → 2,253 |
| `child-age-state-credits` 30338, 30416, 32798, 33284 | Interpolated at AGIs 73,366, 46,241, 26,711, 34,723 respectively. 531.08 → 473.92, 1,285.95 → 1,369.05, 8,590.61 → 9,917.39, 5,334.52 → 5,165.48 |
| `mfs-with-dependents` and `mfs-with-dependents-counts` 54 | NE precredit tax and credits used 192.52 → 192.47. 95.94 + 3.51% × (6,650 − 3,900) = 192.465. Net tax stays zero |
| `ne-1987-ceiling-stded` 93 | NE precredit tax 350.41 → 350.42 at the 350.415 tie, matching 92 without option 49. Liability ceiling leaves net tax unchanged |
| `state-249-nj-wi-nm-ny` 3213 | NM child credit 1,656 → 828 for four children at 414 each, divided by two. Tax −853.40 → −25.40 |
| `state-dependent-care-393` 3208 | NM care zero → 480 when the 600 federal refund is excluded. Tax −1,051 → −1,531 |
