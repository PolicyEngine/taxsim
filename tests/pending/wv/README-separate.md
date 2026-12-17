# West Virginia separate returns

## Stepped Family Tax Credit

ISSUE: to be filed (wv-ftc-inclusive-endpoints)

`wv-separate-ftc` covers the affected upper limits in each year's
[FTC-1 Table 2](README.md#family-tax-credit). Subtract one $2,000
exemption from wages and apply Schedule II. At the first endpoint
the credit covers all tax. Every $150 after that reduces the credit
by ten percentage points.

| Schedule II | First endpoint | First $5,000 | Next $7,500 | Tax at last endpoint after credit |
|---|---:|---:|---:|---:|
| [2022](https://tax.wv.gov/Documents/PIT/2022/PersonalIncomeTaxFormsAndInstructions.2022.pdf#page=36) | $6,795 | 3% | 4% | $176.22 |
| [2023](https://tax.wv.gov/Documents/PIT/2023/it140.PersonalIncomeTaxFormsAndInstructions.2023.pdf#page=37) | $7,290 | 2.36% | 3.15% | $152.69 |
| [2024](https://tax.wv.gov/Documents/PIT/2024/it140.PersonalIncomeTaxFormsAndInstructions.2024.pdf#page=37) | $7,530 | 2.36% | 3.15% | $159.50 |
| [2025](https://tax.wv.gov/Documents/PIT/2025/it140.PersonalIncomeTaxFormsAndInstructions.2025.pdf#page=37) | $7,825 | 2.22% | 2.96% | $157.84 |

IDs 2 and 3 use the same $8,640 endpoint with options 30 and 88.
The tax is 90% of ($118 + 3.15% × $1,640). The extra $0.001 at
`src/taxsim.for:163` makes `src/49wv.for:527–539` count ten steps
instead of nine. The first two 2022 endpoints remain outside this set. Both
schedules tax the first $5,000 at 3%.

## Social Security subtraction

ISSUE: to be filed (wv-social-security-agi-cutoff)

For `wv-separate-ss` assume the spouses lived together.
[2023 IRS Publication 915, Worksheet 1](https://www.irs.gov/pub/irs-prior/p915--2023.pdf#page=8)
caps taxable benefits at 85%, giving $7,739.25 and $17,000.
Federal AGI is exactly $50,000 on each return.
[2023 Schedule M, line 32](https://tax.wv.gov/Documents/PIT/2023/it140.PersonalIncomeTaxFormsAndInstructions.2023.pdf#page=5)
disallows the subtraction only if AGI “exceeds” $50,000. The full benefit
subtraction also exhausts ID 2's $8,000 senior allowance on
[line 47](https://tax.wv.gov/Documents/PIT/2023/it140.PersonalIncomeTaxFormsAndInstructions.2023.pdf#page=6).
After the $2,000 exemption, taxable amounts are $40,260.75 and $31,000.
[Schedule II](https://tax.wv.gov/Documents/PIT/2023/it140.PersonalIncomeTaxFormsAndInstructions.2023.pdf#page=37)
gives $1,091.75 plus 5.12% of the excess over $30,000.

The extra $0.001 at `src/taxsim.for:163` puts AGI over the limit at
`src/49wv.for:451–455,464–482`. ID 1 loses the subtraction. ID 2
retains only the senior allowance.
