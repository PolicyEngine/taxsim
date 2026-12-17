# New York

## IT-214 rates and limits

`ny-it214-tables` assumes twelve months of adjusted rent and no Medicare
withholding. The expected CSV gives the credit (`v37`) and net state tax
(`siitax`). The filer is at least 65. Lines 16–18 use household gross
income, and line 33 limits half the excess of quarter-rent over line 18
to the chart amount on line 32. IDs 110–115 and 118 also include the
$200 inflation payment under [2025 Laws ch. 59 Part A](https://legislation.nysenate.gov/pdf/bills/2025/a3009c#page=4).
Option 30 attributes it to the 2023 eligibility year.

| Year | Form | Table 1 and line 32 chart |
|---|---|---|
| 2022 | [IT-214](https://www.tax.ny.gov/pdf/2022/inc/it214_2022_fill_in.pdf#page=2) | [IT-214-I](https://www.tax.ny.gov/pdf/2022/inc/it214i_2022.pdf#page=2) |
| 2023 | [IT-214](https://www.tax.ny.gov/pdf/2023/inc/it214_2023_fill_in.pdf#page=2) | [IT-214-I](https://www.tax.ny.gov/pdf/2023/inc/it214i_2023.pdf#page=2) |
| 2024 | [IT-214](https://www.tax.ny.gov/pdf/2024/inc/it214_2024_fill_in.pdf#page=2) | [IT-214-I](https://www.tax.ny.gov/pdf/2024/inc/it214i_2024.pdf#page=2) |

* With option 30 the first six bands include their upper endpoints.
  For example, Table 1 reads “$11,001 to $14,000 .060”. ID 2 gives
  ($1,000 − $840) / 2 = $80. In `src/33ny.for:272–276,415` the table
  stores inclusive endpoints, while `src/00util.for:253,270` selects
  the first strictly greater threshold, giving $45 here.
  ISSUE: to be filed (ny-it214-rate-endpoints). Related PR #269.
* In default mode the $16,000 rows (including IDs 4 and 5) have $142.50
  before the cap. The line 32 chart reads “15,001 to 16,000 120 45”.
  Line 33 takes “whichever is less”. The limit stays $120 on a penny
  increase. `src/33ny.for:408` reaches `src/00util.for:261–265`, where
  the interpolated cap rises toward $137 within the band. Tracked in
  #49 as **tablki falling-band interpolation (src/00util.for, #140)**.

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
deduction. Tracked in #254.
