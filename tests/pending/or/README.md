# Oregon

These focused expectations keep the errors still open after the dependent
deduction and tax multiplier fixes in #288. Dollar amounts use TAXSIM's
continuous rates except where the test specifically checks column S.

## Single tax table

The [2024 OR-40 instructions, line 20](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=17)
say “Use the tax tables to find your tax” below $50,000. On
`or-dependent-divisor` 1 and `or-dependent-deduction` 6, $2,764 less
$2,745 is $19. [Column S](https://www.oregon.gov/dor/programs/individuals/Documents/2024%20tax%20tables.pdf#page=1)
gives $0 from $0 to under $20. Applying 4.75% continuously gives $0.90.
The remaining wage pairs in `or-dependent-deduction` cover $2,746–$2,763
with and without option 88. IDs 7–9 enter the next three bands at $20,
$50 and $100, so column S gives $2, $4 and $7. The active snapshots
also track continuous-rate results. These table differences are #288.

## Earnings and AGI

* `or-dependent-divisor` 2–5 and `or-dependent-earnings` 1 and 4 need
  the single business loss limit (#353, PR #384). Form 461 line 15
  says “Enter $270,000 (or $540,000 if married filing jointly)” in
  [2022](https://www.irs.gov/pub/irs-prior/f461--2022.pdf). Single limits
  rise to [$289,000](https://www.irs.gov/pub/irs-prior/f461--2023.pdf),
  [$305,000](https://www.irs.gov/pub/irs-prior/f461--2024.pdf) and
  [$313,000](https://www.irs.gov/pub/irs-prior/f461--2025.pdf). A $1,000
  loss is allowable. With $1,000 net wages and business income, the
  [2022](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=15)
  and [2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=15)
  deductions are $1,400. In [2024](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=16)
  and [2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=16)
  they are $1,450. These cover AGI exactly on the divisor rows.
  The $1,050 gains in the earnings file leave $650 taxable in Oregon.
  [2022 p. 23](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=23)
  and [2023 p. 28](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=28)
  give $31 in the $600–$700 band ($30.88 at continuous rates).
* On earnings ID 16 the [2021 single limit](https://www.irs.gov/pub/irs-prior/f461--2021.pdf)
  allows the $1,000 loss. [2021 OR-40 pp. 15 and 27](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2021.pdf#page=15)
  give a $2,350 cap and $36 tax on $757.89.

## Retirement credit 811

The full-year worksheets in [2022](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2022.pdf#page=109),
[2023](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2023.pdf#page=109),
[2024](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
and [2025](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2025.pdf#page=107)
give a single taxpayer age 62 or older a $7,500 base. Line 12 says
“Multiply line 11 by 9% (0.09).” The single limit still applies when
someone else can claim the taxpayer.

* On `or-dependent-retirement` 2 and 4 the $675 credit covers tax.
  With zero prior liability the kicker is zero. The
  [2023 instructions p. 19](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=19)
  use 44.28% of 2022 liability and the
  [2025 instructions p. 18](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=18)
  use 9.863% of 2024 liability. TAXSIM estimates both from current
  precredit tax. The active versions use option 27 to omit the kicker.
* ID 5 has $6,500 Social Security, so the credit is $90. The
  [2024 table](https://www.oregon.gov/dor/programs/individuals/Documents/2024%20tax%20tables.pdf#page=1)
  gives $135 before the credit and $45 after it ($46.80 by rates).
* [2024 OR-17 p. 107](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
  says “Any net loss from the source is limited to $1,000.” On
  `or-dependent-divisor` 10 this leaves $15,933 of household income.
  The $591.03 credit plus the [$249 exemption credit](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=17)
  cover the $840 column S tax. Continuous rates give $840.66 (#288).
