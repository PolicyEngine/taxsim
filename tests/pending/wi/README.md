# Wisconsin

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

ISSUE: to be filed (wi-retirement-age)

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
