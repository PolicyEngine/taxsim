# North Dakota

## Separate returns below $100,000

ISSUE: #515

In `nd-separate-table`, odd IDs 1–59 use the default calculation and
the next even ID repeats that return with option 88. Each expected
`siitax` is the whole-dollar amount in the married filing separately
column. Line 20 directs full-year residents below $100,000 of taxable
income to the table. These pairs all lie in its last zero cell.

| IDs | Federal standard deduction | ND taxable income | ND-1 table, separate |
| --- | ---: | ---: | --- |
| 1–48 | [2023 $13,850](https://www.irs.gov/pub/irs-prior/f1040--2023.pdf#page=1) | $37,376–37,399 | [2023 p. 20](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2023-iit/2023-individual-income-tax-booklet.pdf#page=22) |
| 49–54 | [2024 $14,600](https://www.irs.gov/pub/irs-prior/f1040--2024.pdf#page=1) | $39,397–39,399 | [2024 p. 20](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-individual-income-tax-booklet.pdf#page=22) |
| 55–60 | [2025 $15,750](https://www.irs.gov/pub/irs-prior/f1040--2025.pdf#page=2) | $40,497–40,499 | [2025 p. 20](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/2025-individual-income-tax-booklet.pdf#page=22) |

At `src/35nd.for:364–366` status 6 selects the separate column, but
`src/look.for:78–92` computes a continuous tax even with option 88.
For example, $37,399 gives 1.95% of $24, or $0.47, in 2023. The
[2023 instructions for line 20](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2023-iit/2023-individual-income-tax-booklet.pdf#page=16)
require the table here. The $0.47 rounds to zero.

ID 103 repeats the option 30 case at $65,400 taxable. The
[2024 table, p. 23](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-individual-income-tax-booklet.pdf#page=25)
gives $508. The continuous result is $507.49 using the
[2024 separate schedule, p. 8](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-form-nd-1-tax-tables-and-rates.pdf#page=8)
and its $39,375 lower limit.
