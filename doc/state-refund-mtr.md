# Taxable state refunds in New York, South Carolina and Iowa

`mtr=22` adds a state income tax refund that is taxable on the federal return ([#650](https://github.com/PolicyEngine/taxsim/issues/650)). No CSV column supplies one, so this affects only marginal rates.

| State | Years | Treatment | Source |
|---|---|---|---|
| New York | 2022–25 | Subtract the refund once | [Tax Law §612(c)(7)](https://www.nysenate.gov/legislation/laws/TAX/612), [IT-201 line 25](https://www.tax.ny.gov/pdf/2024/inc/it201_2024_fill_in.pdf) |
| South Carolina | 2022–25 | Subtract the refund once | [Code §12-6-1120(2)](https://www.scstatehouse.gov/code/t12c006.php), [SC1040 line f](https://dor.sc.gov/forms-site/Forms/SC1040_2024.pdf) |
| Iowa | 2023–25 | Tax the refund once | [Code §422.7](https://www.legis.iowa.gov/docs/code/2024/422.7.pdf), [2023 instructions, p. 69, item k](https://revenue.iowa.gov/media/2811/download?inline) |

From 2023 Iowa starts with federal taxable income, which already includes the refund. Section 422.7 lists no subtraction for one. The 2023 instructions add only refunds "not already included on IA 1040, line 2". The [2024](https://revenue.iowa.gov/media/4152/download?inline) and [2025](https://revenue.iowa.gov/media/4435/download?inline) instructions drop that item.

[Iowa rule 701-303.13](https://www.legis.iowa.gov/docs/iac/rule/701.303.13.pdf) still lets a filer subtract an Iowa refund if an earlier Iowa return disallowed the itemized deduction for that tax. That can apply to a 2023 refund of 2022 tax. TAXSIM can't tell which year or state a refund came from, so it taxes the refund.

The refund still raises federal AGI, so it can reduce credits that use it. In New York these include the household credit and the Empire State child credit.

Option 49 set to 22 leaves the refund out of federal income. These three routines then make no adjustment for it. In South Carolina that holds for 1977–2021 too, because the older years share a routine with the 2022 rebate.
