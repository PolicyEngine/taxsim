# New York itemized deduction worksheets

[These synthetic returns](ny-itemized-worksheets.csv) use continuous
rates and separate payments. See [expected output](../expected/ny-itemized-worksheets.csv).

## Medical expenses outside the federal limitation

[2017 IT-201-I, Worksheet 2](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=40)
uses “federal itemized deduction worksheet, line 3”. The
[Schedule A instructions, A-14](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14)
remove “lines 4, 14, and 20” before line 3. Only income tax is subject
to the limit on these returns. Subtracting the surviving tax leaves
the full medical amount above the [7.5% floor](https://www.irs.gov/pub/irs-prior/f1040sa--2017.pdf).

For 830106 and 860054 federal AGI includes a $20,000 qualifying pension
and $25,500 taxable Social Security. Both are excluded in New York.
Assume the separate filers are eligible to itemize with their spouses.
Apply [Worksheet 4](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=41)
and divide the tax change at [6.85%](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=59)
relative to [$8,000 standard](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=20)
by the medical increment.

| ID | Increment | Medical after floor | NY AGI | NY rate |
|---|---:|---:|---:|---:|
| 830106 | 50,730 | 11,692.425 | 475,001 | −0.10% |
| 830107 | 60,000 | 22,500.000 | 500,000 | −0.69% |
| 860041 | 48,000 | 12,374.925 | 475,001 | −0.18% |
| 860054 | 54,000 | 14,962.425 | 475,001 | −0.41% |
