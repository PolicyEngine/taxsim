# New York

## IT-201 line 39 and taxable Social Security

`ny-social-security-table` covers single full-year residents with no city
tax. Line 27 subtracts the taxable benefits included on line 15. With
the $8,000 standard deduction all these returns have taxable income of
$32,000 to under $32,050. The single column gives $1,660 in 2022 and
$1,597 in 2023–25. The expected CSV reports both line 39 (`staxbc`)
and net tax. Option 30 attributes a separate $200 inflation payment to
2023 under [2025 Laws ch. 59 Part A](https://legislation.nysenate.gov/pdf/bills/2025/a3009c#page=4).

| IT-201 lines 15 and 27 | Instructions, line 39 | State tax table |
|---|---|---|
| [2022](https://www.tax.ny.gov/pdf/2022/inc/it201_2022_fill_in.pdf#page=2) | [IT-201-I](https://www.tax.ny.gov/forms/html-instructions/2022/it/it201i-2022.htm) | [Single](https://www.tax.ny.gov/pit/file/tax-tables/it201i-2022.htm) |
| [2023](https://www.tax.ny.gov/pdf/2023/inc/it201_2023_fill_in.pdf#page=2) | [IT-201-I](https://www.tax.ny.gov/forms/html-instructions/2023/it/it201i-2023.htm) | [Single](https://www.tax.ny.gov/pit/file/tax-tables/it201i-2023.htm) |
| [2024](https://www.tax.ny.gov/pdf/2024/inc/it201_2024_fill_in.pdf#page=2) | [IT-201-I](https://www.tax.ny.gov/forms/html-instructions/2024/it/it201i-2024.htm) | [Single](https://www.tax.ny.gov/pit/file/tax-tables/it201i-2024.htm) |
| [2025](https://www.tax.ny.gov/pdf/2025/inc/it201_2025_fill_in.pdf#page=2) | [IT-201-I](https://www.tax.ny.gov/forms/html-instructions/2025/it/it201i-2025.htm) | [Single](https://www.tax.ny.gov/pit/file/tax-tables/it201i-2025.htm) |

For ID 7 the 2024 instructions direct the filer to “find your New York
State tax using the 2024 New York State Tax Table”. Both $32,036.35
before the subtraction and $32,010 after it fall in the same row.
`nyminus` in `src/33ny.for:619–625,648–652` uses a continuous schedule.
It gives $1,595.55 after the subtraction. Counting the $26.35 in taxable
benefits happened to give $1,597.00.

ISSUE: to be filed (ny-it201-tax-table)
