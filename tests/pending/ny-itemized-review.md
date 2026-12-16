# New York itemized deduction targets

Run [the synthetic inputs](ny-itemized-review.csv) with idtl=2. Main is
`bf7140c`. Head includes both Worksheet 4 reductions and the option 49
mortgage add-back. Amounts use TAXSIM's continuous schedules and separate
payments. The rate is the change in NY tax divided by the option 52
increment, expressed as a percentage.

| ID | Measure | Main | Head | Expected |
|---|---|---:|---:|---:|
| 810003 | NY tax, model rate | 31,053.60 | 32,661.15 | 31,053.60 |
| 810009 | NY tax | 29,913.27 | 31,205.88 | 29,913.27 |
| 810010 | NY tax | 34,086.02 | 35,667.26 | 34,086.02 |
| 830106 | NY medical rate | −0.10% | 0.00% | −0.10% |
| 830102 | NY tax | 125.00 | 119.00 | 125.00 |
| 830104 | Federal + NY tax (#254) | 46,908.50 | 46,913.99 | 46,908.50 |
| 810001 | NY tax | 28,256.46 | 29,968.96 | 29,968.89 |
| 810002 | NY tax | 30,058.04 | 29,968.96 | 29,968.89 |
| 830107 | NY medical rate | −1.04% | −0.49% | −0.69% |
| 830108 | NY investment interest rate | 0.00% | −0.49% | −3.42% |
| 830110 | NY gift rate | 0.00% | −3.96% | −4.76% |

## Subtract only income taxes included federally through 2009

Option 49=50 removes state income tax from Schedule A. The state
calculation still subtracts the restored input 50. At $500,000 AGI the
correct deduction is 62.5% of the federal amount after limitation.

- **810003**. [1989 IT-201-I, pp. 13–14](https://www.tax.ny.gov/pdf/1989/inc/it201i_1989.pdf#page=13)
  limits the subtraction to taxes “included on line 33”. Worksheet B says
  “Add lines 3 and 4”. On main two successive 12.5% reductions of the
  understated base happen to give the right $105,668.52, or 62.5% of
  $169,069.63. Head gives $85,255.30. The NY tax target assumes the
  model's historical rate calculation.
- **810009**. [2008 IT-150/201-I, pp. 79–80](https://www.tax.ny.gov/pdf/2008/inc/it150_201i_2008.pdf#page=79)
  takes “State, local, and foreign income taxes from federal Schedule A,
  lines 5 and 8”. The [federal limitation](https://www.irs.gov/pub/irs-prior/i1040sa--2008.pdf#page=10)
  takes $3,400.50 from $104,696.44. Retaining 62.5% gives $63,309.96.
  Head gives $44,439.76.
- **810010**. [1992 IT-201-I, pp. 14–16](https://www.tax.ny.gov/pdf/1992/inc/it201i_1992.pdf#page=14)
  limits the subtraction to taxes “included on line 32”.
  [Federal Schedule A instructions, A-5](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=52)
  take 3% of the excess over $105,250. The deduction is
  ($119,301.08 − $11,842.50) × 62.5% = $67,161.61. Head gives $47,082.41.

In 1992 and 2008 main retained 87.5% of the understated base. The missing
quarter canceled the excess subtraction. Adding 30=1 to stop the feedback
gives the expected deduction and tax on head in all three years.

## Keep protected medical expenses out of the 2017 Worksheet 2 denominator

[2017 IT-201-I, Worksheet 2](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=40)
uses “federal itemized deduction worksheet, line 3”.
[Schedule A instructions, A-14](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14)
remove “lines 4, 14, and 20” before line 3. Only income tax is subject
to limitation here. The model includes medical expenses in the denominator
and reduces them along with income tax.

On **830106** the $50,730 probe leaves $11,692.42 above the
[7.5% floor](https://www.irs.gov/pub/irs-prior/f1040sa--2017.pdf)
on $520,501 federal AGI. NY AGI is $475,001. After
[Worksheet 4](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=41)
about $8,769 should remain. Main missed the first quarter, offsetting
the proration error at the displayed rate. Head leaves $6,579.45, so
the $8,000 standard deduction wins. Base tax stays $31,989.57.

On **830107** the correct deduction is $22,500 × 0.625 = $14,062.50.
Apply 6.85% to the gain over $8,000 on the $60,000 probe.

## Net the IT-214 credit against property tax under option 49

For **830102**, assume an eligible 70-year-old homeowner.
[IT-214, Table A](https://www.tax.ny.gov/pdf/2025/inc/it214_2025_fill_in.pdf#page=3)
gives $150 at $17,000 household income. [IT-196-I, p. 2](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=2)
requires reducing real estate tax on line 6 “by the total amount of credit
claimed and rebate received”. Include the $150 mortgage interest on
[IT-196, line 10](https://www.tax.ny.gov/pdf/2025/inc/it196_2025_fill_in.pdf#page=1)
even under 49=56. Main omitted both the reduction and the interest.
Head restores the interest but still claims $9,150. The correct
deduction is $9,000 − $150 + $150 = $9,000. At [4%](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=33)
of $8,000, less the [$45 household credit](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=12)
and $150 property credit, NY tax is $125.

## Round Worksheet 4 when requested

810001 (option 30) and 810002 (88=1 and 49=50) expect v35 of $62,500,
v36 of $437,502 and siitax of $29,968.89.
[2012 IT-201-I, Worksheet 4](https://www.tax.ny.gov/pdf/2012/inc/it201i_2012.pdf#page=40)
says “Divide line 1 by $50,000 and round to the fourth decimal place”
and “Add lines 3 and 4”. Option 30 enables option 88. With the model's
$0.001 dividend, 0.50004002 becomes 0.5000. The two reductions leave
62.5% of $100,000. Apply the
[6.85% rate](https://www.tax.ny.gov/pdf/2012/inc/it201i_2012.pdf#page=58).

## Apply the 60% limit before the New York gift reduction

830110 expects srate of −4.76%. Assume a single cash contribution to a
qualifying first-category public charity. [2025 IRS Publication 526,
page 23](https://www.irs.gov/pub/irs-prior/p526--2025.pdf#page=23)
allows “60% of your AGI”. [IT-196-I, line 16](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=3)
takes federal Schedule A line 11. [Line 47](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=21)
allows “50% of line 19” here. That leaves $600,000, so the rate is
[−9.65%](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=33)
× ($600,000 − $8,000) / $1,200,000.

## Preserve the NY election when projecting 2017 into 2018 (#254)

830104 expects v17 of zero, v35 of $39,000, v36 of $160,000, federal
tax of $36,780.50, NY tax of $10,128 and a total of $46,908.50.
[2017 Form 1040 instructions](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=39)
give a $12,700 joint standard deduction. [2018 IT-196-I, page 1](https://www.tax.ny.gov/pdf/2018/inc/it196i_2018.pdf#page=1)
directs federal nonitemizers to compute deductions “as if you did”.
[IT-196, lines 6 and 10](https://www.tax.ny.gov/pdf/2018/inc/it196_2018_fill_in.pdf#page=1)
retain the property and mortgage amounts. Apply the
[6.33% rate](https://www.tax.ny.gov/pdf/2018/inc/it201i_2018.pdf#page=58).
Main's $7.62 excess federal tax exactly offsets $7.62 too little NY tax.
Head corrects NY but still lacks the independent election. Both option slots
are used. This projection is separate from the
[18 same-year offsets](ny-federal-standard.md).

## Retain deductible investment interest omitted under option 49

For **830108**, $40,000 taxable interest covers the $30,000 probe.
[Form 4952, line 8](https://www.irs.gov/pub/irs-prior/f4952--2025.pdf)
takes the smaller of expense and net investment income.
[IT-196-I, line 14](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=3)
requires calculation “as if you had” claimed the deduction. With 49=57
the model omits it but removes it from the limitation base. The correct
NY tax change is $60,508.56 to $59,483.42, or −3.42%.
