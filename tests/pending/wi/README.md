# Wisconsin

## Homestead credit pending checks

The expected files below list the columns to check after integrating each fix:

* [#269](https://github.com/PolicyEngine/taxsim/pull/269) (merged) preserves property tax in the standard deduction trial. The federal rate schedules then give the amounts in `wi-homestead-itemizing.csv`. See [1983 §71.09(7)](https://docs.legis.wisconsin.gov/1983/statutes/statutes/71.pdf#page=47), [1989–90 §71.54](https://docs.legis.wisconsin.gov/1989/statutes/statutes/71.pdf#page=65) and [2003 §§71.52, 71.54](https://docs.legis.wisconsin.gov/2003/statutes/statutes/71.pdf).
* [#239](https://github.com/PolicyEngine/taxsim/pull/239) (merged) counts a business amount once in federal AGI. In `wi-homestead-business.csv` the two credits already match [1983 §71.09(7)](https://docs.legis.wisconsin.gov/1983/statutes/statutes/71.pdf#page=47) and [1985 §71.09(7)](https://docs.legis.wisconsin.gov/1985/statutes/statutes/71.pdf#page=36). Check federal AGI and tax too. The second return has $6,000 before the [1985 Schedule D](https://www.irs.gov/pub/irs-prior/f1040sd--1985.pdf#page=2) loss.

## Retirement income at 65

`wi-retirement-age` ID 1 assumes the entire private pension qualifies and
the other spouse has no income. [2024 Schedule SB, line 16](https://www.revenue.wi.gov/TaxForms2024/2024-ScheduleSB-Inst.pdf#page=7)
allows a subtraction of up to $5,000 at age 65. The spouses' combined
federal AGI of $14,000 is below the $30,000 limit for separate returns.
That leaves $9,000 of Wisconsin income, less than the
[$11,630 separate deduction](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-Inst.pdf#page=35).
State tax is zero.

`src/50wi.for` lines 155–172 require age 67 for both retirement
subtractions. [2025 Schedule SB, lines 16–17](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleSB-Inst.pdf#page=7)
uses 67 for the new election and retains 65 for the income-restricted one.

ISSUE: #514

## Mortgage interest under the federal standard deduction

`wi-standard-trial` ID 1 assumes the spouse also takes the standard
deduction. [2023 Form 1, line 13](https://www.revenue.wi.gov/TaxForms2023/2023-Form1-Inst.pdf#page=17)
allows qualifying expenses even if the taxpayer takes the federal
standard deduction. [Schedule 1, lines 5–9](https://www.revenue.wi.gov/TaxForms2023/2023-Form1f.pdf#page=4)
credits 5% of the excess over the Wisconsin deduction.

`src/tcalc.for` lines 38–49 clear the $12,000 of mortgage interest in
the federal standard trial. The credit at `src/50wi.for` lines 254–256
then disappears, making federal itemization look cheaper. Keep the
[$13,850 federal standard deduction](https://www.irs.gov/pub/irs-prior/i1040gi--2023.pdf#page=6)
and zero itemized deductions. On $16,150 taxable income, the
[2023 separate rates](https://www.irs.gov/pub/irs-drop/rp-22-38.pdf#page=7)
give $1,100 + 12% × $5,150 = $1,718 under TAXSIM's continuous convention.
The [printed table](https://www.irs.gov/pub/irs-prior/i1040gi--2023.pdf#page=67)
gives $1,721.

Tracked in #254.

## Fractional dependent ages

`wi-eic-age-18-half.csv` has a joint couple with $60,000 of wages and one dependent aged 18½, in 2023–25. They earn more than the federal earned income credit allows with one qualifying child: $53,120 in [2023](https://www.irs.gov/pub/irs-prior/p596--2023.pdf#page=2), $56,004 in [2024](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=2) and $57,554 in [2025](https://www.irs.gov/pub/irs-prior/p596--2025.pdf#page=2). Both the federal and the Wisconsin credit should be zero.

TAXSIM pays a federal credit because it counts this dependent as a child for the credit's maximum but not for its rates (`eiccr` in `src/misc.for`). Wisconsin takes 4% of that credit. Wisconsin used to pay nothing only because it ignored dependents between 18 and 19, so two errors cancelled.

PR #275 makes the federal counts agree. Move this case to `tests/cases` once it lands.
