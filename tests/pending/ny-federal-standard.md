# Federal standard deduction with New York itemization (#254)

[These synthetic cases](ny-federal-standard.csv) need a trial that preserves
the New York expenses when taking the federal standard deduction.
[2019 IT-196-I, page 1](https://www.tax.ny.gov/pdf/2019/inc/it196i_2019.pdf#page=1)
and [2025 IT-196-I, page 1](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=1)
allow state itemization “whether or not you itemized your deductions on
your federal income tax return.” Add the property tax and mortgage interest
on [IT-196, lines 6 and 10](https://www.tax.ny.gov/pdf/2025/inc/it196_2025_fill_in.pdf#page=1).

| ID | Federal standard | Federal itemized (v17) | NY itemized (v35) | NY taxable (v36) | Federal tax | NY tax | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| 44165 | 15,750 | 0 | 10,800 | 79,200 | 11,249.00 | 4,041.00 | 15,290.00 |
| 40459 | 31,500 | 0 | 20,000 | 180,000 | 26,898.00 | 10,313.33 | 37,211.33 |
| 16416 | 24,400 | 0 | 22,000 | 103,002 | 13,849.44 | 6,019.41 | 19,868.85 |

The [2025 Form 1040 instructions](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=6)
and [2019 instructions](https://www.irs.gov/pub/irs-prior/i1040gi--2019.pdf#page=9)
give the federal amounts. The table uses TAXSIM's continuous rates and
separately paid refunds. Row 40459 tests base liability before the medical
probe. Row 16416 uses a single pass. Compare the federal tax with option
51=1 and the state tax with 51=2, retaining the single pass on 16416.

## Exact offsets in 2025

For 830000–830017, the last two digits give k. Property is $10,583 −
$263 × k and mortgage interest is $85 + $315 × k. The federal standard deduction
is [$15,750](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=35),
giving v17 of zero and federal tax of $11,249. With the independent
election above, v35 is $10,668 + $52 × k. On the model’s continuous
[NY single schedule](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=33),
tax is 5.5% of v36 less $165, then the model subtracts the
[$150 payment under §606(qqq)](https://www.nysenate.gov/legislation/laws/TAX/606).
On main the NY tax saving exactly offsets the excess federal tax.
Check the components as well as the total.

| ID | NY itemized (v35) | NY taxable (v36) | NY tax | Total |
|---|---:|---:|---:|---:|
| 830000 | 10,668 | 79,332 | 4,048.26 | 15,297.26 |
| 830001 | 10,720 | 79,280 | 4,045.40 | 15,294.40 |
| 830002 | 10,772 | 79,228 | 4,042.54 | 15,291.54 |
| 830003 | 10,824 | 79,176 | 4,039.68 | 15,288.68 |
| 830004 | 10,876 | 79,124 | 4,036.82 | 15,285.82 |
| 830005 | 10,928 | 79,072 | 4,033.96 | 15,282.96 |
| 830006 | 10,980 | 79,020 | 4,031.10 | 15,280.10 |
| 830007 | 11,032 | 78,968 | 4,028.24 | 15,277.24 |
| 830008 | 11,084 | 78,916 | 4,025.38 | 15,274.38 |
| 830009 | 11,136 | 78,864 | 4,022.52 | 15,271.52 |
| 830010 | 11,188 | 78,812 | 4,019.66 | 15,268.66 |
| 830011 | 11,240 | 78,760 | 4,016.80 | 15,265.80 |
| 830012 | 11,292 | 78,708 | 4,013.94 | 15,262.94 |
| 830013 | 11,344 | 78,656 | 4,011.08 | 15,260.08 |
| 830014 | 11,396 | 78,604 | 4,008.22 | 15,257.22 |
| 830015 | 11,448 | 78,552 | 4,005.36 | 15,254.36 |
| 830016 | 11,500 | 78,500 | 4,002.50 | 15,251.50 |
| 830017 | 11,552 | 78,448 | 3,999.64 | 15,248.64 |
