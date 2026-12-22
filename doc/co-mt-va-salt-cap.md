# State income tax under the federal SALT cap · [#236](https://github.com/PolicyEngine/taxsim/issues/236)

[Cases 1–4](../tests/cases/co-mt-va-salt-cap.csv) have $25,000 of mortgage
interest and $10,000 of property tax. Property fills the federal cap.
Colorado already had $65,000 taxable income and Virginia already allowed
$35,000 in both years. Montana's 2021 deduction rises from $36,387.99
to $40,000. In cases 8–10 only $6,000 of the $8,000 income tax fits
alongside $4,000 of property tax.

## Federal inputs

From 2018, `c(217)` and `c(215)` hold Schedule A lines 5d and 5e.
Real and personal property are `d(51)` and `d(54)`. [TAXSIM](../src/tcalc2.for)
iterates the payment in `d(50)` using state tax `c(74)` plus positive
separate rebates. A positive `c(208)` identifies a sales tax election.
The [2025 worksheet](https://www.irs.gov/instructions/i1040sca) raises
the $10,000 limit to $40,000, phased down by 30% of income over $500,000
to a $10,000 floor. Separate returns halve the threshold and the resulting
limit. The CSV driver accepts years through 2025 and uses status 6 for
separate returns. Status 3 with dependents gives head of household.

## State worksheets

* **Colorado.** [DR 0104 line 2](https://tax.colorado.gov/income-tax-topics-state-income-tax-addback)
  already limits income tax to the room after property and the excess of
  federal items over the available standard deduction. Forced itemization
  can clear `c(3)`, so Colorado uses `c(177)` or zero for separate itemizers.
  The AGI threshold checks omit the CSV dividend adjustment in PUF mode.
  [Rules (3)(p) and (p.5)](https://www.coloradosos.gov/CCR/GenerateRulePdf.do?ruleVersionId=12424#page=12)
  reduce the high-income addition by line 2. [HB 21-1311](https://leg.colorado.gov/bills/hb21-1311)
  capped 2022 itemized deductions at $30,000 ($60,000 joint) starting at
  $400,000 AGI. The [2023–25 limits](https://tax.colorado.gov/individual-income-tax-guide)
  were $12,000 ($16,000 joint) for either deduction starting at $300,000.
  In 2022–25 both modes compare federal AGI rounded to cents for these
  limits and the [QBI add-back](../tests/cases/co-agi-limits.csv).
  Filers at exactly $500,000 ($1 million joint) keep the QBI deduction.
  The comparison leaves the AGI used for credits unchanged.
  [SB 22-238](https://leg.colorado.gov/bills/sb22-238) concerns property assessments.
* **Montana.** [2018](https://taxsim.nber.org/historical_state_tax_forms/MT/2018/Form%202%202018.pdf#page=6)
  through [2023](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2023_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=37),
  [Form 2 lines 4–5](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2021_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=7)
  replace federal SALT in gross expenses with eligible taxes up to
  $10,000 ($5,000 per separate column). Actual sales taxes use `d(52)`.
  Federal income tax adds up to $5,000 per filer. Montana can itemize
  even on the federal standard trial. [2024 Worksheet A](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2024_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=15)
  floors adjusted items at the available federal standard deduction, zero
  for separate itemizers. [2025 Worksheet B](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2025_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=22)
  limits the addition instead. Check `v36` for both years.
* **Virginia.** [2018 Schedule A](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2018/schedule-2018.pdf#page=2)
  assigns federal line 5e to property first. From 2019,
  [§ 58.1-322.03(1), (16)](https://law.lis.virginia.gov/vacode/title58.1/section58.1-322.03/)
  retains full property taxes and follows the federal election.
  [Revised 2025 instructions](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2025-sch-a-instructions.pdf)
  apply the phased cap to line 5a for sales tax and the high-income
  worksheet. Cases 52–53 reduce $35,000 by $6,519 less the income tax
  share of that reduction. Option 88 rounds the share's ratio from
  $6,519 / $60,000 to 0.109, giving $31,206 instead of $31,197.25.

## Existing snapshot audit

Only [state-property-credits-standard-pass.csv](../tests/cases/state-property-credits-standard-pass.csv)
row 30 (ID 2702, Montana 2020) changed. Retaining [line 5c](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2020_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=30)
property tax on the federal standard trial raises `v35` from $595 to
$1,395 ($595 federal tax + $800 property). The $4,000 state standard
deduction still wins. All other fields, including the $115 homeowner
credit, are unchanged.

The snapshot suite, bounds checks and uninitialized-variable checks
passed. A separate bounds-checked Fortran run tested 11,040 PUF cases
with both property slots, internal separate statuses 3 and 6, and both
option 88 settings.
