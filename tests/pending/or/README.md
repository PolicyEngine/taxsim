# Oregon

The [active cases](../../cases/or-dependent-preferences.md) cover the
dependent deduction, credit 811 and the option 88 column S tables in
[#288](https://github.com/PolicyEngine/taxsim/issues/288).

## Prior-year kicker (part 2 of #454)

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
