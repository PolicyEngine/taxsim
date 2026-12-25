# Maine cases awaiting other changes

Run each CSV under `cases/` on stdin. Compare the columns named in
the matching `expected/` file. The [round 4 report](../../../doc/maine/me-round-4.md)
has the sources, calculations and scratch-merge results.

## Property and sales credits, #269

[me-property-credit](cases/me-property-credit.csv) checks home tax
on both deduction trials, loss add-backs and the 2015 senior ceiling.
[#269](https://github.com/PolicyEngine/taxsim/pull/269) at `5edbd96`
restores the property input on the standard trial. IDs 2–4 and 10–12
still need corrections to credit income or the age ceiling.

## Investment interest and NIIT, #392

[me-niit](cases/me-niit.csv) assumes deductible investment interest
equal to interest income. [#392](https://github.com/PolicyEngine/taxsim/pull/392)
at `f53fbb3` uses the allowed interest from `d(57)`. The CSV has only
`otheritem`, which enters `d(66)`. Both tests still require an input
that distinguishes this expense. Both Maine tax amounts already pass.

## Pension losses and the federal calculation, #384

The 24 remaining rows of `me-pension-losses` use 2021 federal and Maine
law. [Issue #189](https://github.com/PolicyEngine/taxsim/issues/189)
tracks the federal business loss limit. TAXSIM multiplies it by zero
personal exemptions on a dependent's return and adds back the entire
$3,000 loss. The [2021 Form 461 instructions](https://www.irs.gov/pub/irs-prior/i461--2021.pdf#page=1)
set the single threshold at $262,000. Maine starts with federal AGI.
A state-only correction would subtract the same loss twice once #189 lands.
All 24 match with [#384](https://github.com/PolicyEngine/taxsim/pull/384)
at `e96914a`, which fixes [#353](https://github.com/PolicyEngine/taxsim/issues/353).

IDs 3–14 use default options. IDs 17–28 repeat them with option 88.
Allow the full loss and the [$10,000 pension subtraction](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_1S_dwnldff.pdf#page=2).
The [2021 dependent worksheet](https://www.irs.gov/pub/irs-prior/p501--2021.pdf#page=26)
allows $1,100 plus $1,700 at 65. The [2021 Maine schedule](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_tax_tables.pdf#page=5)
applies 5.8% to these taxable amounts.

| IDs | State AGI | Deduction | Taxable | Tax |
|---|---:|---:|---:|---:|
| 3–4, 11–12, 17–18, 25–26 | 7,000 | 1,100 | 5,900 | 342.20 |
| 5–6, 13–14, 19–20, 27–28 | 7,000 | 2,800 | 4,200 | 243.60 |
| 7–8, 21–22 | 11,000 | 1,100 | 9,900 | 574.20 |
| 9–10, 23–24 | 11,000 | 2,800 | 8,200 | 475.60 |

The other 44 [#287](https://github.com/PolicyEngine/taxsim/issues/287)
rows now run in the [regular suite](../../cases/). See the
[checks and sources](../../../doc/maine/me-287.md).

## Federal controls, #384 and #395

[me-federal-controls](cases/me-federal-controls.csv) ID 1 needs #384
for the $2,000 loss. ID 2 needs [#395](https://github.com/PolicyEngine/taxsim/pull/395)
for the allowed Schedule R credit. Each matched its own scratch merge.
