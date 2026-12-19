# Oregon

`or-dependent-divisor` has focused expectations by ID for standard
deduction (`v34`) and credits (`v40`). The older full snapshots in
`or-dependent-deduction` and `or-dependent-earnings` record rate
calculations pending the single table and federal loss work (#189, #167).

* ID 6 has no earnings. Use the $1,250 dependent minimum on the
  [2023 OR-40 worksheet, line 17](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=15)
  and the single table before calculating any kicker. The old zero
  multiplier still suppresses tax on the finite rate lookup.
* ID 7 and active ID 8 have the same $19,000 household income.
  [2024 OR-17, credit 811](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
  says “Any net loss from the source is limited to $1,000.”
  Apply that limit to household income while keeping the full capital
  loss in AGI. Credit 811 is 9% of $3,500, or $315. With the
  [$249 exemption credit](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=17)
  the total is $564.

Tracked in [PolicyEngine/taxsim#288](https://github.com/PolicyEngine/taxsim/issues/288).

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
