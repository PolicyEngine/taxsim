# Arkansas AR1000F regular income tax table · [#513](https://github.com/PolicyEngine/taxsim/issues/513)

[Ark. Code § 26-51-201(d)(1)](https://law.justia.com/codes/arkansas/title-26/subtitle-5/chapter-51/subchapter-2/section-26-51-201/)
directs DFA to prescribe annual indexed tables. [AR1000F lines 27–30](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=14)
use net taxable income after deductions. For Arkansas status 4, look up
each spouse's column separately, then add the taxes. Married filers must
file jointly to use the [low-income tables](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=28).

In [`artax21`](../src/04ar.for), option 88 ≥ 1 (also set by option 30)
applies the regular table. The default calculation stays continuous.
`v41` uses the schedule rate on actual income. The measured `srate`
reflects changes in liability, including credit changes. The regular tax
calculation rounds line 28 for this lookup, and with option 88 so does the
inflation relief for 2022 and 2023.

## Reproducing the printed rows

The [rounding instructions](https://www.dfa.arkansas.gov/wp-content/uploads/2021_AR1000F_and_AR1000NR_Instructions.pdf#page=11)
give $10,897.49 → $10,897 and $10,897.50 → $10,898.
Remove TAXSIM's synthetic dividend once before allocating deductions.
Allow for floating-point error at half dollars, capped at $0.0005.

Use the printed lower bound plus $50 with the indexed rate and minus
adjustment. The first row starts at $0. In 2023–25 the tables combine
the zero rows below $5,100. The [$74,900 row](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000F_and_AR1000NR_Instructions.pdf#page=33)
includes $75,000. Subsequent $100 rows start at $75,001, $75,101, etc.
For example, the 2024 row starting at $75,601 prints $2,541, reproduced
at $75,651. Using $75,650 would give $2,540.

All 4,700 printed rows matched. Round the tax to the nearest dollar,
resolving exact ties as printed. The 35 ties in 2021 round up, including
$1,577.50 at $40,250. The 51 ties in 2022 and 50 in 2023 round down,
including $584.50 at $24,750 and $603.50 at $25,550. There are no ties
in the 2024–25 rows. Above the last income in each booklet, add the
indicated percentage of the excess to the base and round half up.

| DFA indexed brackets | AR1000F PDF pages | Rows | Last income | Base | Excess rate |
|---|---|---:|---:|---:|---:|
| [2021](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2021.pdf) | [28–32](https://www.dfa.arkansas.gov/wp-content/uploads/2021_AR1000F_and_AR1000NR_Instructions.pdf#page=28) | 910 | $91,000 | $5,119 | 5.9% |
| [2022](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2022.pdf#page=2) | [31–35](https://www.dfa.arkansas.gov/wp-content/uploads/2022_AR1000F_and_AR1000NR_Instructions.pdf#page=31) | 940 | $94,000 | $4,436 | 4.9% |
| [2023](https://www.dfa.arkansas.gov/wp-content/uploads/TaxBrackets_2023.pdf#page=2) | [31–35](https://www.dfa.arkansas.gov/wp-content/uploads/2023_AR1000F_and_AR1000NR_Instructions.pdf#page=31) | 950 | $100,000 | $4,544 | 4.7% |
| [2024](https://www.dfa.arkansas.gov/wp-content/uploads/2024_TaxBrackets.pdf#page=2) | [30–34](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000F_and_AR1000NR_Instructions.pdf#page=30) | 950 | $100,000 | $3,811 | 3.9% |
| [2025](https://www.dfa.arkansas.gov/wp-content/uploads/2025_TaxBrackets.pdf#page=2) | [30–34](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=30) | 950 | $100,000 | $3,809 | 3.9% |

With option 88, [`artax77`](../src/04ar77.for) uses midpoints through
$49,999 in [2015](https://www.dfa.arkansas.gov/wp-content/uploads/TaxTables_2015.pdf#page=6),
$86,000 in 2016–18, $87,000 in 2019 and $88,000 in
[2020](https://www.dfa.arkansas.gov/wp-content/uploads/2020_AR1000F_and_AR1000NR_Instructions.pdf#page=32).
Above those limits, add 7% of the excess to $2,547 in 2015, 6.9% to
$5,021, $4,990, $4,968 and $5,018 respectively in 2016–19, and 6.6%
to $4,989 in 2020.

## Regression checks

* [Regular table](../tests/cases/ar-regular-table.csv) uses separate
  returns with deductions of $2,200, $2,270, $2,340, $2,410 and $2,470
  in 2021–25. At $9,800 in 2021, $105 less $29 leaves $76. The
  [2022](https://www.dfa.arkansas.gov/wp-content/uploads/2022_AR1000F_and_AR1000NR_Instructions.pdf#page=25)
  and [2023](https://www.dfa.arkansas.gov/wp-content/uploads/2023_AR1000F_and_AR1000NR_Instructions.pdf#page=25)
  worksheets on PDF pages 25–26 allow these filers $150 of inflation
  relief and a $60 additional credit. Both years have zero tax due.
* [Zero-tax bands](../tests/cases/ar-zero-tax-bands.csv) ID 1 is a
  default-mode control. At $6,299 it reports $30 before credits, $1
  due and 2%. ID 51 uses the same wages with option 88 and reports
  $29, $0 and 0%. The 2024 $9,900 and 2025 $10,000 rows each give $89,
  covered by $29 plus the $60 credit in
  [2024](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000F_and_AR1000NR_Instructions.pdf#page=25)
  and [2025](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=25).
  ID 159 has $9,199 taxable and $87 of personal, age and 65 Special
  credits covering $87 of tax.
* [Boundary cases](../tests/cases/ar-tax-table-edges.csv) cover filing
  statuses, ties, dividend adjustments, bracket changes and the excess
  formulas. The [2022–23 relief cases](../tests/cases/ar-2022-2023-inflation-relief.csv)
  retain the existing credit steps. ID 62 adds $3,632 on $87,000 to
  $3,837 on $88,500 before applying $338 of credits.
