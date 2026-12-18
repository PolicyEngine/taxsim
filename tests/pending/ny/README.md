# New York

Expected CSVs give the fields checked for each input ID, from the law
applied to the inputs as entered.

## Worksheet 1 at a half cent, 2009–2011

`ny-worksheet1-dividend` 1–3 are single filers with $108,655 of wages
and $20,000 of mortgage interest in 2009, 2010 and 2011.

* The itemized deduction adjustment (Worksheet 3 for line m of the
  itemized deduction worksheet) takes $8,655 ÷ $50,000 = 0.1731 of 25%
  of $20,000, or $865.50. Itemized deductions are $19,134.50 and New
  York taxable income is $89,520.50. See the
  [2009](https://www.tax.ny.gov/pdf/2009/inc/it150_201i_2009.pdf#page=75)
  and [2010 IT-150/201-I, p. 75](https://www.tax.ny.gov/pdf/2010/inc/it150_201i_2010.pdf#page=75)
  and the [2011 IT-201-I, p. 27](https://www.tax.ny.gov/pdf/2011/inc/it201i_2011.pdf#page=27).
* Tax computation worksheet 1 says “Multiply line 2 by 6.85% (.0685)”
  and to round the fraction “to the fourth decimal place”
  ([2009, p. 50](https://www.tax.ny.gov/pdf/2009/inc/it150_201i_2009.pdf#page=50),
  [2010, p. 50](https://www.tax.ny.gov/pdf/2010/inc/it150_201i_2010.pdf#page=50),
  [2011, p. 60](https://www.tax.ny.gov/pdf/2011/inc/it201i_2011.pdf#page=60)).
  Schedule tax is $973 + 6.85% × $69,520.50 = $5,735.15425. The
  fraction is $8,655 ÷ $50,000 = 0.1731, and $397 × 0.1731 = $68.7207.
  Tax is $5,803.87495, or **$5,803.87**.

TAXSIM gives $5,803.88 because `src/taxsim.for` adds $0.001 to
dividends (`data(12) = x(13) + .001d0`). That raises taxable income by
a tenth of a cent and the tax by $0.0000685, just over the half cent.
Issue #161 item 2 reports the same addition at the EITC limit. Main
gives $5,803.87 only because its single-precision 6.85% rate is low by
more than that. With the dividend counted, worksheet 1 gives $5,803.88.
