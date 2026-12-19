# New York itemized deduction targets

Run [the synthetic inputs](ny-itemized-review.csv) with idtl=2. Main is
`bf7140c`. Head includes both Worksheet 4 reductions and the option 49
mortgage add-back. Amounts use TAXSIM's continuous schedules and separate
payments. The rate is the change in NY tax divided by the option 52
increment, expressed as a percentage.

| ID | Measure | Main | Head | Expected |
|---|---|---:|---:|---:|
| 810001 | NY tax | 28,256.46 | 29,968.96 | 29,968.89 |
| 810002 | NY tax | 30,058.04 | 29,968.96 | 29,968.89 |
| 830108 | NY investment interest rate | 0.00% | 0.00% | −3.42% |
| 830110 | NY gift rate | 0.00% | −3.96% | −4.76% |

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

## Retain deductible investment interest omitted under option 49

For **830108**, $40,000 taxable interest covers the $30,000 probe.
[Form 4952, line 8](https://www.irs.gov/pub/irs-prior/f4952--2025.pdf)
takes the smaller of expense and net investment income.
[IT-196-I, line 14](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=3)
requires calculation “as if you had” claimed the deduction. With 49=57
the model omits it from federal deductions and does not restore it for
New York. The correct NY tax change is $60,508.56 to $59,483.42, or −3.42%.
