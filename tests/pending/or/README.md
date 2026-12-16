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

## Earnings and AGI

* `or-dependent-divisor` 2–5 and `or-dependent-earnings` 1 and 4 need
  the single business loss limit (#189, related #167). Form 461 line 15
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
* On `or-dependent-nonprop` 1, the 2024 worksheet counts “pay for work
  you actually performed”. The [federal worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=34)
  excludes the [Schedule 1 line 20 IRA adjustment](https://www.irs.gov/pub/irs-prior/f1040s1--2024.pdf#page=2)
  from earned income. Wages plus $450 give $2,650, covering $2,200 AGI.
  The federal earnings field includes the adjustment (#189).

## Retirement credit 811

The full-year worksheets in [2022](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2022.pdf#page=109),
[2023](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2023.pdf#page=109),
[2024](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
and [2025](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2025.pdf#page=107)
give a single taxpayer age 62 or older a $7,500 base. Line 12 says
“Multiply line 11 by 9% (0.09).” The single limit still applies when
someone else can claim the taxpayer. The code uses zero adults.

* `or-dependent-retirement` 1–4 have $9,000 of eligible pension income
  and no Social Security. The $675 available credit covers tax in each
  year. Assume no prior-year liability for the kicker.
* `or-dependent-deduction` 4 has $6,000 Social Security. The credit is
  9% × ($7,500 − $6,000) = $135.
* [OR-17 p. 107](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
  says “Any net loss from the source is limited to $1,000.” On
  `or-dependent-earnings` 14 and 15, household income is $19,000.
  The credit is 9% × ($7,500 − $4,000) = $315. AGI retains the actual
  capital loss. The same credit plus the [$249 exemption credit](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=17)
  gives $564 on `or-dependent-divisor` 7, as on active ID 8.
