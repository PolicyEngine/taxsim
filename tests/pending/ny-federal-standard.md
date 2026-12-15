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
