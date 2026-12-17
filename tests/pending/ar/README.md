# Arkansas

## Regular table for separate returns

ISSUE: to be filed (ar-regular-table-midpoints)

The AR1000F low-income table requires married couples to file jointly.
These timely full-year resident returns use Arkansas filing status 5
(TAXSIM `mstat=6`), without dependents. The
[2021 DFA calculation rule](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2021.pdf)
says “The calculations in the table are made at the midpoint of each
income level.” The same rule appears on p. 2 for
[2022](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2022.pdf#page=2),
[2023](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2023.pdf#page=2),
[2024](https://www.dfa.arkansas.gov/wp-content/uploads/2024_TaxBrackets.pdf#page=2) and
[2025](https://www.dfa.arkansas.gov/wp-content/uploads/2025_TaxBrackets.pdf#page=2).
At `src/04ar.for:320–334`, the calls to `src/tminus.for:15–20` use
actual taxable income and leave fractional dollars in the tax.

| AR1000F instructions (PDF pages) | Standard deduction | Available credits | Low-income table | Regular table |
|---|---:|---:|---:|---:|
| [2021 pp. 11, 13](https://www.dfa.arkansas.gov/wp-content/uploads/2021_AR1000F_and_AR1000NR_Instructions.pdf#page=28) | $2,200 | $29 | 26 | 28 |
| [2022 pp. 12, 14, 25–26](https://www.dfa.arkansas.gov/wp-content/uploads/2022_AR1000F_and_AR1000NR_Instructions.pdf#page=31) | $2,270 | $29 + $60 + $150 | 29 | 31 |
| [2023 pp. 12, 14, 25–26](https://www.dfa.arkansas.gov/wp-content/uploads/2023_AR1000F_and_AR1000NR_Instructions.pdf#page=31) | $2,340 | $29 + $60 + $150 | 29 | 31 |
| [2024 pp. 12, 14, 25](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000F_and_AR1000NR_Instructions.pdf#page=30) | $2,410 | $29 + $60 | 28 | 30 |
| [2025 pp. 12, 14, 25](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=30) | $2,470 | $29 + $60 | 28 | 30 |

* `ar-zero-tax-bands` records each newly positive bill. ID 1 uses default
  mode. Under option 88, IDs 2–51, 52–101 and 102–151 cover the upper
  half of the 2021, 2024 and 2025 bands. Taxable income of $6,200–6,299,
  $9,900–9,999 and $10,000–10,099 gives $29, $89 and $89 respectively.
  Credits cover the full table tax, including after a one-cent wage
  increase. IDs 152–154 give the wage just below the first positive
  bill in each year. There the formula changes only the wage rate.
  IDs 155–158 repeat points in those bands with age omitted.
  ID 159 is 65 with no retirement exclusion. [2021 line 7A](https://www.dfa.arkansas.gov/wp-content/uploads/2021_AR1000F_and_AR1000NR_Instructions.pdf#page=11)
  allows the personal, age and 65 Special credits, or $87. The
  $9,100–9,199 band gives $87 on $9,199 of taxable income.
  Final tax (`siitax`) and the wage rate (`srate`) are zero.
* `ar-regular-table` keeps the IDs of the separate returns in
  `ar-separate-low-income-table`. The expected file records the printed
  tax (`staxbc`) and tax after nonrefundable credits. For example, ID 1
  has $9,800 taxable, $105 of table tax and $76 due. In IDs 2–4, 12
  and 13 the credits absorb the difference in tax before credits.
