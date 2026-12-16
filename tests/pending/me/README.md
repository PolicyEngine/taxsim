# Maine pension losses awaiting the federal calculation

The 24 remaining rows of `me-pension-losses` use 2021 federal and Maine
law. [Issue #189](https://github.com/PolicyEngine/taxsim/issues/189)
tracks the federal business loss limit. TAXSIM multiplies it by zero
personal exemptions on a dependent's return and adds back the entire
$3,000 loss. The [2021 Form 461 instructions](https://www.irs.gov/pub/irs-prior/i461--2021.pdf#page=1)
set the single threshold at $262,000. Maine starts with federal AGI.
A state-only correction would subtract the same loss twice once #189 lands.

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
