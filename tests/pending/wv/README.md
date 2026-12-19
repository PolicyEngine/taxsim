# West Virginia

Each expected CSV gives state income tax in dollars for the matching
`taxsimid`. Apply the year's rate schedule and credits, then round to
cents for comparison with TAXSIM. Each case file names its accompanying
`README-*.md` with calculations, code locations and issue references.

## Family Tax Credit

ISSUE: to be filed (wv-ftc-inclusive-endpoints)

FTC-1 includes each upper limit (“Equal To or Less Than”). Option 30=1
enables the stepped credit, as does option 88=1. The $0.001 dividend at
`src/taxsim.for:163` puts income in the next band in both implementations
of the credit in `src/49wv.for`. That costs ten percentage points of credit
even when the rate schedule and exemptions are right.

* For a joint return with two exemptions,
  [2021 FTC-1 Table 1](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=28)
  gives 100% at $17,420. See `src/49wv.for:324–338` on #302.
* For a separate return with one exemption, Table 2 gives 10% at
  [$8,145 in 2022](https://tax.wv.gov/Documents/PIT/2022/PersonalIncomeTaxFormsAndInstructions.2022.pdf#page=42),
  [$8,640 in 2023](https://tax.wv.gov/Documents/PIT/2023/it140.PersonalIncomeTaxFormsAndInstructions.2023.pdf#page=14),
  [$8,880 in 2024](https://tax.wv.gov/Documents/PIT/2024/it140.PersonalIncomeTaxFormsAndInstructions.2024.pdf#page=14)
  and [$9,175 in 2025](https://tax.wv.gov/Documents/PIT/2025/it140.PersonalIncomeTaxFormsAndInstructions.2025.pdf#page=14).
  See `src/49wv.for:527–539` on #301.
