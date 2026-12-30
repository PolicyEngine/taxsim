# Arizona Form 140 · issue 364

All six issue CSVs ran on `origin/main` at `09c3c7c6`. Item 9 already passed after #576. Items 3, 16 and 18 still reproduced. The [age cases](../tests/cases/az-fixes-364.csv) use issue IDs and add option 88 for filed amounts. TAXSIM requires [counts](../tests/cases/az-fixes-364-counts.csv) in a separate file. Items 2 and 10 stay with #340. Item 17 stays with the federal election review.

## Tax and deductions

- From 2018, option 88 rounds taxable income and tax before credits to [whole dollars](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2025_140i.pdf). For full-year residents below $50,000, [§43-1012(A)](https://www.azleg.gov/ars/43/01012.htm) uses $50 bands. The executable matched both columns of the [2019](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2019OptionalTables.pdf), [2020](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2020_OptionalTables.pdf), [2021](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2021_OptionalTables.pdf) and [2022](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2022_OptionalTables.pdf) tables across 8,008 checks, including zero below $20 and $689 at $26,550–$26,599 for 2020–21 single/separate filers.
- [Tables X and Y](https://azdor.gov/forms/individual/form-140-x-y-tables) subtract fixed amounts in 2019–20 and add bases in 2021–22. [2022 Y](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2022_TablesXY.pdf) adds $1,461 above $57,305. Continuous mode integrates the rates across the same cutoffs, including [2020 Y's $327,263](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2020_Tables%2520XY.pdf). From 2023, `v41` reports the [2.5% rate](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140i.pdf#page=21).
- [2018 line 44](https://azdor.gov/sites/default/files/2023-05/FORMS_INDIVIDUAL_2018_140_i_0.pdf#page=17) gives joint filers and heads of household $10,613. [§43-1022(22)](https://www.azleg.gov/ars/43/01022.htm) subtracts 10% of eligible net long-term gains in 2013, 20% in 2014 and 25% thereafter. CSV lacks acquisition dates, so assume post-2011 purchases. The [worksheet](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140i.pdf#page=32) excludes short-term results and gives zero for losses.
- **Item 12**. With option 88, rows 35 and 48 have $5,035 of state tax, $34,524 of federal tax and zero rates. Row 8 pays $1,192, bringing Schedule A to $19,400. One more dollar of interest leaves state tax unchanged but cuts federal tax from $3,785.12 to $3,785.00. That leaves `frate` at −12% with the federal calculation unchanged.

## Credits and projections

- Exclude the synthetic dividend from the [excise](https://www.azleg.gov/ars/43/01072-02.htm) and [dependent](https://www.azleg.gov/ars/43/01073-01.htm) credit tests. Option 88 takes 5% per started $1,000 above $200,000 ($400,000 joint). At $200,200 the credit is $95, or $99 continuously. The [family test](https://www.azleg.gov/ars/43/01073.htm) adds back [exemptions](https://www.azleg.gov/ars/43/01023.htm), including $2,100 for eligible seniors. Rows 6–7 owe −$45 and −$43 with option 88, a 5% rate over $40.
- [2019 ch. 273 §27](https://www.azleg.gov/legtext/54leg/1r/laws/0273.htm) uses ages under 17 for $100 and 17+ for $25. In 2021 `dep17` includes age 17. When both counts are supplied, use `dep13` for the younger group and treat the ambiguous 13–17 band as 17. Supply ages for 13–16. Row 62 gets $50 of credit and $200 of rebate. [2023 ch. 147 §3(D)–(E)](https://www.azleg.gov/legtext/56leg/1r/laws/0147.htm) pays for up to three, younger first. Assume the same dependents in 2021, excluding known later births. Ages 17–18 in 2023 were under 17 in 2021. The rebate needs $1 of tax after credits in 2021, 2020 or 2019, worked out on this return's income ([cases](../tests/cases/arizona-families-rebate.csv)). Row 68 gets nothing, because credits use up its tax in all three years. Row 134 verifies ages with positive tax.
- For each rebate year, apply the $2,100 exemption only to filers who had reached 65 that year when ages are known. For 2020, federal 2021 `dep17` counts exactly those under 17 a year earlier. Gifts count under the limits of that year: 60% of income for cash in 2019, and all of it in 2020 and 2021 with the qualified contribution election. For 2020, take off income what federal law did: up to $300 of cash gifts on a standard return (Form 1040 line 10b, $150 for a separate filer), which then doesn't raise the standard deduction and also lowers taxable social security (line 6 of the 2020 worksheet), and up to $10,200 of each spouse's unemployment, before the gift limits. Option 51 decides whether the federal return of 2020 itemizes. Each year also has its own sales tax estimate, Social Security base for self-employment tax, limit on business losses (Form 461, from 2021) and $10,000 limit on state and local taxes, and its own income for the dependent credit ([cases](../tests/cases/arizona-families-rebate-gifts.csv)). Option 79 shifts only the state year.
- Use taxable income in cents for each rebate test, or whole dollars directly from the original amount with option 88. Exclude the synthetic dividend before either calculation. When state tax enters its own itemized deduction, keep the current default tax continuous so that successive passes converge.
- Under option 79, calculate thresholds and rounding in the requested year's dollars. [§43-1041(H)](https://www.azleg.gov/ars/43/01041.htm) and [2026 Form 140A line 18](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2026_140A_f.pdf) give $16,100 single, $24,150 head and $32,200 joint. [2026 ch. 140 §§15, 18](https://www.azleg.gov/legtext/57leg/2R/laws/0140.htm) raises the younger credit to $125 and adds [subtraction X](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2026_140_f.pdf#page=6). Use eligible care after the earnings test, before the federal cap, less the federal credit received. Row 89 subtracts $3,000 − $600 = $2,400. Rows 19/46 and 158/89 give $771.25/$771 and $1,961.25/$1,961.

## Existing snapshot audit

All 140 changed rows in 17 files are Arizona returns. In the table, **G** removes the phantom $2.25 subtraction in 2021–23 (77 rows), **R** sets `v41` to 2.50 (87 rows), and **W** applies whole dollars. The resulting tax changes also affect rates and state tax paid in `v35`. IDs are `taxsimid`.

| Existing CSV | Changed IDs and cause |
|---|---|
| az-hoh-standard-review | G 2, 3, 5–10, 15, 21, 26, 27, 31, 35. R 2, 3, 11, 20, 21, 27. W 11, 20, 35. Excise +$50 on 5, family −$80 on 6, dependent +$5 on 20 and 35. Gain subtraction $2,500 on 30. |
| az-hoh-standard | G 3–5. R 5, 6, 8, 12. W 12. Deduction −$11 on 7. |
| az-medical-mortgage | G 321–323. R 3–6, 323, 3241, 3251. |
| dep-filers-az-ar-co | R 323–325, 332–334, 339. |
| double-precision-constants | R 10. |
| numlt-age-route and numlt-count-route | Each has 35 IDs. Prefixes 321–323 get G and 323–325 get R. Suffixes are 12, 13, 16, 17, 18, 91, 92 (98 replaces 92 for 321). Rebate +$150 on 32317 and 32318, +$300 on 32392. Only counts lose $75 of credit on 32113, 32116, 32191 and 32198. |
| numlt-complete, numlt-no-dep17 and numlt-no-dep6 | G 32112 in each. |
| salt-rebates | G 1, 2. |
| standard-trial-expenses | G 321–323, 4003. R 323, 3241, 3251, 4003. |
| standard-trial-r2 | G and R 4360. |
| state-dependent-ages | G 4. R 4, 5. |
| state-medical-floor | G 2021–2023, 12000. R 307–309, 324–326, 2023, 3010, 3791, 12000. Projected deduction $16,100 on 3791. |
| state-property-credits-projected | R 10. Projected deduction $16,100, exemption $2,100, family $40 and excise $25. Property credit remains $200. |
| state-property-credits-standard-pass | R 301, 302. |

The state deduction changes federal tax by −$0.01 on az-hoh-standard-review 9 and 31, salt-rebates 1 and 2, and standard-trial-expenses 4003. On az-hoh-standard-review 35 the federal standard deduction wins and federal tax rises $0.12.
