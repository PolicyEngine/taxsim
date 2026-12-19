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
$50 and $100, so column S gives $2, $4 and $7. On `or-dependent-earnings`
IDs 1 and 4, $650 taxable gives $31 in the $600–$700 band ([2022 p. 23](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=23),
[2023 p. 28](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=28))
versus $30.88 at continuous rates. The active snapshots
also track continuous-rate results. These table differences are tracked
in [PolicyEngine/taxsim#288](https://github.com/PolicyEngine/taxsim/issues/288).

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

## Property tax under the federal standard deduction

`or-standard-trial` and `or-standard-trial-rate` cover #254.
`src/tcalc.for` lines 38–49 clear property tax in the federal standard
trial. This leaves `src/38or.for` lines 960–974 with no property tax to
deduct. [2025 OR-40, lines 16–18](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=16)
allows the larger Oregon deduction. [Schedule OR-A, line 9](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-a-inst_101-007-1_2025.pdf#page=2)
applies the [federal Schedule A limit](https://www.irs.gov/pub/irs-pdf/i1040sca.pdf#page=7)
even when the filer takes the [$15,750 federal standard deduction](https://www.irs.gov/pub/irs-pdf/i1040gi.pdf#page=6).

* ID 6 can deduct $40,000 − 30% × $90,000 = $13,000 of the $14,000
  paid. This leaves $577,000 taxable.
  [Chart S](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=32)
  gives $10,627 + 9.9% × $452,000 = $55,375. The CSV uses TAXSIM's
  unrounded brackets ($55,375.50) and its estimate of the kicker
  ($55,375.50 × 9.863%), giving $49,913.81 net. The
  [actual credit](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=18)
  depends on 2024 liability, absent here.
* IDs 4 and 5 disable the kicker and use a $1 forward step. The cap
  falls from $12,902.50 to $12,902.20, so taxable income rises by $1.30.
  The continuous tax rises from $55,417.3275 to $55,417.4562. The rate
  is 9.9% × 1.30 = 12.87%. Losing the deduction at ID 5 instead makes
  the rate at ID 4 hit the 999% cap in `src/taxsim.for` line 396.
