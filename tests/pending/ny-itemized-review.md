# New York itemized deduction targets

Run [the synthetic inputs](ny-itemized-review.csv) with idtl=2. Dollar
targets use continuous tax schedules. A probe rate is the change in NY
tax divided by the option 52 increment, expressed as a percentage.

## Round Worksheet 4 when requested

810001 expects v35 of $62,500, v36 of $437,502 and siitax of $29,968.89.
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
Both option slots are used. This projection is separate from the
[18 same-year offsets](ny-federal-standard.md).

## Additional worksheet controls

- 810002 explicitly enables option 88 and omits federal income tax.
  It has the same $62,500 deduction and $29,968.89 NY tax targets as 810001.
- 810003 expects v35 of $105,668.52 and NY tax of $31,053.60 under
  the model's historical rate calculation. [1989 IT-201-I, pp. 13–14](https://www.tax.ny.gov/pdf/1989/inc/it201i_1989.pdf#page=13)
  subtracts income taxes “included on line 33”. None was included.
  Worksheet B leaves 62.5% of $169,069.63. Main's two successive
  reductions of 12.5% masked the excess subtraction.
- 830107 expects srate of −0.69%. [2017 NY Worksheet 2](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=40)
  uses the [federal worksheet, line 3](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14).
  Medical expense above the [7.5% floor](https://www.irs.gov/pub/irs-prior/f1040sa--2017.pdf)
  is protected. After both NY reductions $22,500 × 0.625 leaves
  $14,062.50. Apply 6.85% to the gain over $8,000 on a $60,000 probe.

## Include both pre-2018 phase reductions

[2012 IT-201-I, Worksheet 4](https://www.tax.ny.gov/pdf/2012/inc/it201i_2012.pdf#page=40)
and [2017 IT-201-I, Worksheet 4](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=41)
require “Add lines 3 and 4”. At $500,000 NY AGI the reductions total
37.5% of the deduction after subtractions. On 500006, New York law is
2017 and the federal year is 2018. Apply the reductions to the full
$70,000 including property, even though the federal deduction is capped.
The old $50,000 base times 87.5% yielded the same $43,750 by coincidence.

| ID | v35 | v36 | v17 | Federal tax | NY tax | Total |
|---|---:|---:|---:|---:|---:|---:|
| 500005 | 62,500.00 | 437,500.00 | 100,000.00 | 125,300.00 | 29,968.75 | 155,268.75 |
| 500006 | 43,750.00 | 456,250.00 | 50,000.00 | 133,189.50 | 31,253.13 | 164,442.63 |
| 500018 | 75,000.00 | 400,000.00 | 100,000.00 | 118,300.00 | 27,400.00 | 145,700.00 |

## Include mortgage interest and reduce property tax by the credit

[2025 IT-196](https://www.tax.ny.gov/pdf/2025/inc/it196_2025_fill_in.pdf#page=1)
and [2018 IT-196](https://www.tax.ny.gov/pdf/2018/inc/it196_2018_fill_in.pdf#page=1)
include “Home mortgage interest and points” on line 10 separately from
line 6 property tax. All three rows include $20,000 of qualifying interest
omitted federally under 49=56. On 500003 the duplicate $20,000 of property
on main concealed that omission. On 500004 NY also pays a $150 refund.
500011 projects 2017 federal inputs into NY 2018.

Check 830102 alongside these cases. [2025 IT-196-I, p. 2](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=2)
requires reducing line 6 “by the total amount of credit claimed”.
The [IT-214 credit](https://www.tax.ny.gov/pdf/2025/inc/it214_2025_fill_in.pdf#page=3)
for this eligible homeowner is $150, exactly the omitted mortgage amount.

| ID | v35 | v36 | v17 | Federal tax | NY tax | Total |
|---|---:|---:|---:|---:|---:|---:|
| 500003 | 50,000.00 | 40,000.00 | 30,000.00 | 8,114.00 | 2,035.00 | 10,149.00 |
| 500004 | 50,000.00 | 40,000.00 | 32,035.00 | 7,666.30 | 1,885.00 | 9,551.30 |
| 500011 | 45,000.00 | 45,000.00 | 27,535.88 | 10,342.28 | 2,535.88 | 12,878.16 |
