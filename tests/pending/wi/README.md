# Wisconsin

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
