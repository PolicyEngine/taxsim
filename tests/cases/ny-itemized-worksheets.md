# New York itemized deduction worksheets

[These synthetic returns](ny-itemized-worksheets.csv) use continuous
rates and separate payments. See [expected output](../expected/ny-itemized-worksheets.csv).

## Income tax excluded federally

Option 49=50 leaves no income tax to subtract in New York. At $500,000
the two state reductions together remove 37.5% of the federal deduction.

| ID | Federal after limitation | NY itemized | NY tax |
|---|---:|---:|---:|
| 810003 | 169,069.63 | 105,668.52 | 31,053.60 |
| 810009 | 101,295.94 | 63,309.96 | 29,913.27 |
| 810010 | 107,458.58 | 67,161.61 | 34,086.02 |
| 860014 | 108,157.50 | 67,598.44 | 34,051.62 |

- [1989 IT-201-I, pp. 13–14](https://www.tax.ny.gov/pdf/1989/inc/it201i_1989.pdf#page=13)
  limits the subtraction to taxes “included on line 33”. Worksheet B
  adds the two reductions. The 1989 tax uses TAXSIM’s historical rate.
- [2008 IT-150/201-I, pp. 79–80](https://www.tax.ny.gov/pdf/2008/inc/it150_201i_2008.pdf#page=79)
  takes income taxes from Schedule A lines 5 and 8. The
  [federal worksheet](https://www.irs.gov/pub/irs-prior/i1040sa--2008.pdf#page=10)
  removes one third of 3% of the excess over $159,950, or $3,400.50.
- [1992 IT-201-I, pp. 14–16](https://www.tax.ny.gov/pdf/1992/inc/it201i_1992.pdf#page=14)
  limits the subtraction to taxes “included on line 32”. The
  [federal worksheet](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=52)
  removes 3% of the excess over $105,250, or $11,842.50.
  Apply 7.875% to taxable income after Worksheet B.

## Net property tax

Assume an eligible homeowner aged 70, no property rebate, qualifying
mortgage interest and necessary attendant care at work. At $17,000
household income the tax on the home exceeds 6.5% of income.
[2025 IT-214, Tables 1 and A](https://www.tax.ny.gov/pdf/2025/inc/it214_2025_fill_in.pdf#page=3)
gives $150. [IT-196-I, pp. 2 and 18](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=2)
reduces line 6 “by the total amount of credit claimed and rebate received”
and allows impairment-related work expenses on line 36. Include mortgage
interest on [line 10](https://www.tax.ny.gov/pdf/2025/inc/it196_2025_fill_in.pdf).
Option 30 preserves the expenses when taking federal standard.

On 830102 the deduction is $9,000 − $150 + $150 = $9,000. On 860021
and 860027 it is $8,975 − $150 + $100 = $8,925. On 860022 and 860028
it is $8,975. Take [4%](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=33)
of taxable income less the [$45 household credit](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=12)
and $150 IT-214. The respective liabilities are $126 (with the NY Tax
Table on 830102 via option 30), $128 and $126.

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
