# New York

## Federal standard deduction and state itemization

`ny-standard-trial` ID 1 has $19,000 of household income, over the
2022 IT-214 limit. The [2022 federal chart](https://www.irs.gov/pub/irs-prior/i1040gi--2022.pdf#page=34)
gives a $14,700 standard deduction (`v17` is zero).
[IT-201-I line 34](https://www.tax.ny.gov/forms/html-instructions/2022/it/it201i-2022.htm)
allows state itemization even with the federal standard deduction.
[IT-196 lines 6 and 16](https://www.tax.ny.gov/pdf/2022/inc/it196_2022_fill_in.pdf)
give $5,000 of real estate tax plus $7,500 of cash gifts, so `v35`
should be $12,500. The standard trial clears both expenses at
`src/tcalc.for:38–42,61–66` and leaves only the $8,000 state standard
deduction. Tracked in #254 (fixed by open PR #432,
`fix/standard-trial-keeps-state-expenses`).
