# State income tax refunds under `mtr=22`, 2021–25

The marginal trial adds a federally taxable refund in `d(22)`. No CSV field
supplies one on the base return. Each state below subtracts the refund once
from the income it taxes. Option 49 set to 22 omits the refund federally,
so there is then nothing to subtract. Michigan and Oregon still tax the
refund before 2021.

TAXSIM has no payer field. For Delaware, Michigan and Oregon, assume a
refund from the filer's own state. Delaware removes it before splitting
income between spouses. See also the [PIT-RES instructions, p. 6](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=6).

Colorado's DR 0104AD takes the federal Schedule 1 amount.
[C.R.S. §39-22-104(4)(e), p. 391](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=391)
requires that the tax was “not previously allowed as a deduction for
Colorado income tax purposes”. Assume the refunded tax met that condition.
TAXSIM has no prior Colorado deduction history. Federal alternative minimum
taxable income already excludes the refund on [Form 6251, line 2b](https://www.irs.gov/pub/irs-prior/f6251--2024.pdf#page=1).

## Annual subtraction lines

| State and form | Tax year | Subtraction line or relevant words |
|---|---|---|
| CO DR 0104AD p. 1, line 1 | [2021](https://tax.colorado.gov/sites/default/files/documents/DR0104AD_2021.pdf#page=1), [2022](https://tax.colorado.gov/sites/default/files/documents/DR0104AD_2022.pdf#page=1) | “State Income Tax Refund from federal income tax form 1040, 1040 SR, or 1040 SP, Schedule 1 line 1.” |
| CO DR 0104AD p. 1, line 1 | [2023](https://tax.colorado.gov/sites/default/files/documents/DR0104AD_2023.pdf#page=1) | “Taxable refunds, credits, and offsets of state and local taxes from Federal Form 1040, Schedule 1.” |
| CO DR 0104AD p. 1, line 1 | [2024](https://tax.colorado.gov/sites/default/files/documents/DR_0104AD_2024.pdf#page=1) | “Taxable refunds, credits, and offsets of state and local taxes from Federal Form 1040, Schedule 1, line 1.” |
| CO DR 0104AD p. 1, line 1 | [2025](https://tax.colorado.gov/sites/default/files/documents/DR0104AD_2025.pdf#page=1) | “Taxable refunds, credits, and offsets of state taxes from Federal Form 1040, Schedule 1, line 1” |
| CT-1040 Schedule 1 p. 3, line 42 | [2021](https://portal.ct.gov/-/media/DRS/Forms/2021/Income/CT-1040_1221.pdf#page=3), [2022](https://portal.ct.gov/-/media/DRS/Forms/2022/Income/CT-1040_1222.pdf#page=3), [2023](https://portal.ct.gov/-/media/DRS/Forms/2023/Income/CT-1040_1223.pdf#page=3), [2024](https://portal.ct.gov/-/media/DRS/Forms/2024/Income/CT-1040_1224.pdf#page=3), [2025](https://portal.ct.gov/-/media/DRS/Forms/2025/Income/CT-1040_1225.pdf#page=3) | “Refunds of state and local income taxes” |
| DE PIT-RES p. 1, line 7, both columns | [2021](https://revenuefiles.delaware.gov/2021/PIT-RES_TY21_2021-01_PaperBase.pdf#page=1), [2022](https://revenuefiles.delaware.gov/2022/PIT-RES_TY22_2022-01_PaperInteractive.pdf#page=1), [2023](https://revenuefiles.delaware.gov/2023/PIT-RES_2023-01_PaperInteractive.pdf#page=1), [2024](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT-RES_2024-01_PaperInteractive.pdf#page=1), [2025](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/PIT-RES_2025-01_PaperInteractiveIPM.pdf#page=1) | “DELAWARE STATE TAX REFUND” |
| MI Schedule 1 p. 1, line 16 | [2021](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2021/Schedule-1.pdf?hash=C44A4A0D6A265DCFC0F828A1B69CB526&rev=23076dda7d1748b18f174715875e58af#page=1) | “Michigan state and local income tax refunds received in 2021 and included on MI-1040, line 10” |
| MI Schedule 1 p. 1, line 16 | [2022](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2022/Schedule-1.pdf?hash=9CACC5F7A0DE45528A09F5A0CE99C002&rev=41e5d1a7c87a40a6a2870ca75f7f33c1#page=1) | “Michigan state and local income tax refunds received in 2022 and included on MI-1040, line 10” |
| MI Schedule 1 p. 1, line 16 | [2023](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2023/Schedule-1.pdf?hash=5EBE763851CAAFA04C39F3C00F4CB4CE&rev=700b6da33ff34ef8ae1ef14703914732#page=1) | “Michigan state and local income tax refunds received in 2023 and included on MI-1040, line 10” |
| MI Schedule 1 p. 1, line 16 | [2024](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2024/Schedule-1.pdf#page=1) | “Michigan state and local income tax refunds received in 2024 and included on MI-1040, line 10” |
| MI Schedule 1 p. 1, line 16 | [2025](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2025/Schedule-1.pdf#page=1) | “Michigan state and local income tax refunds received in 2025 and included on MI-1040, line 10” |
| MT Form 2 Subtractions Schedule p. 5, line 1 | [2021](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2021_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=5), [2022](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2022_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=5), [2023](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2023_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=5) | “State income tax refunds included on Schedule 1, line 1 (See page 3)” |
| MT Form 2 Schedule I, Part I p. 3, line 10 | [2024](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2024_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=3) | “State income tax refunds included on Form 1040, Schedule 1, line 1” |
| MT Form 2 Schedule I, Part I p. 3, line 8 | [2025](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2025_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=3) | “State income tax refunds included in federal taxable income (See instructions)” |
| OR-40 p. 3, line 12 | [2021](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40_101-040_2021.pdf#page=3), [2022](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40_101-040_2022.pdf#page=3), [2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40_101-040_2023.pdf#page=3), [2024](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40_101-040_2024.pdf#page=3), [2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40_101-040_2025.pdf#page=3) | “Oregon income tax refund included in federal income” |
| WI Schedule SB p. 1, line 1 | [2021](https://www.revenue.wi.gov/TaxForms2021/2021-ScheduleSB.pdf#page=1), [2022](https://www.revenue.wi.gov/TaxForms2022/2022-ScheduleSB.pdf#page=1), [2023](https://www.revenue.wi.gov/TaxForms2023/2023-ScheduleSB.pdf#page=1), [2024](https://www.revenue.wi.gov/TaxForms2024/2024-ScheduleSB.pdf#page=1), [2025](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleSB.pdf#page=1) | “Taxable refund of state income tax (from line 1 of federal Schedule 1)” |

## Why the net marginal rate can still change

Federal AGI retains the refund. For example, the [2024 Colorado TABOR table,
p. 6](https://tax.colorado.gov/sites/default/files/documents/DR_0104_2024.pdf#page=6)
raises the sales tax refund from $177 to $240 as income crosses $53,000.
Oregon's [exemption credit, p. 18](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=18) also uses federal AGI.
The [Oregon Kids Credit, p. 20](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=20) uses income after Oregon
subtractions. For the retirement credit, [OR-17, p. 107](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
explicitly excludes “Your state tax refund.”

OR-40 line 10 separately deducts federal tax liability. At $63,000 of wages,
a $1,000 refund raises that deduction by $220 in 2021–24 and $120 in 2025.
The 2021 worksheet also subtracts the $1,400 stimulus, keeping both amounts
below the cap. See the line 10 worksheets in [2021](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2021.pdf#page=14), [2022](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=14), [2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=14), [2024](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=15), [2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=15).
At [8.75%](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=28), the 2024 tax falls by $19.25.
Once the federal tax deduction is capped, this effect disappears.

The regression cases retain TAXSIM's unrounded rate calculation and
[existing kicker estimate](salt-rebates.md). The forms base the kicker on
prior-year tax. TAXSIM estimates it from current tax before credits, so it
also scales the change by one minus the kicker percentage in
[2021](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2021.pdf#page=18) (17.341%),
[2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=19) (44.28%) and
[2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=18) (9.863%).
That gives net state rates of −1.59%, −1.93%, −1.07%, −1.93% and −0.95%
in year order, with zero direct tax on the refund in every year.
