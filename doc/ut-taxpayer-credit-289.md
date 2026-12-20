# Utah taxpayer tax credit · [#289](https://github.com/PolicyEngine/taxsim/issues/289)

Both Utah calculators now use the same [TC-40 calculation](../src/45ut.for).
Line 15 subtracts the income tax on line 14 from exemptions plus the
federal deduction. The credit is 6% of line 15 less 1.3% of **Utah taxable
income** above the filing threshold, with a floor of zero. Using Utah
taxable income for line 18 keeps a state refund removed on the return
out of the phaseout.

## Published phaseout amounts

All 54 amounts in `utphase` match the Utah State Tax Commission's TC-40
line 17 (line 16 in 2009). [The annual cases](../tests/cases/ut-taxpayer-threshold.csv)
already exercise the table. Dependents use the single amount. The links
through 2015 use archived copies of Utah's forms or instructions where
the commission no longer serves the original PDFs.

| TC-40 | Single or separate | Head of household | Joint or qualifying surviving spouse |
|---|---:|---:|---:|
| [2008](https://eformrs.com/Forms08/States08/UT/UTTC40.pdf#page=8) | 12,000 | 18,000 | 24,000 |
| [2009](https://taxsim.nber.org/historical_state_tax_forms/UT/2009/tc-40.pdf#page=1) | 12,511 | 18,767 | 25,022 |
| [2010](https://eformrs.com/Forms10/States10/UT/UTTC40.pdf#page=10) | 12,535 | 18,802 | 25,070 |
| [2011](https://taxsim.nber.org/historical_state_tax_forms/UT/2011/tc-40.pdf#page=1) | 12,720 | 19,080 | 25,440 |
| [2012](https://taxsim.nber.org/historical_state_tax_forms/UT/2012/tc-40.pdf#page=1) | 13,029 | 19,543 | 26,058 |
| [2013](https://eformrs.com/Forms13/States13/UT/UTTC40.pdf#page=10) | 13,363 | 20,045 | 26,726 |
| [2014](https://taxsim.nber.org/historical_state_tax_forms/UT/2014/tc-40.pdf#page=1) | 13,590 | 20,385 | 27,180 |
| [2015](https://taxsim.nber.org/historical_state_tax_forms/UT/2015/tc-40-1.pdf#page=1) | 13,805 | 20,707 | 27,610 |
| [2016](https://files.tax.utah.gov/tax/forms/2016/tc-40.pdf#page=1) | 13,867 | 20,801 | 27,734 |
| [2017](https://files.tax.utah.gov/tax/forms/2017/tc-40.pdf#page=1) | 13,978 | 20,968 | 27,956 |
| [2018](https://files.tax.utah.gov/tax/forms/2018/tc-40.pdf#page=1) | 14,256 | 21,384 | 28,512 |
| [2019](https://files.tax.utah.gov/tax/forms/2019/tc-40.pdf#page=1) | 14,601 | 21,902 | 29,202 |
| [2020](https://files.tax.utah.gov/tax/forms/2020/tc-40.pdf#page=1) | 14,879 | 22,318 | 29,758 |
| [2021](https://files.tax.utah.gov/tax/forms/2021/tc-40.pdf#page=1) | 15,095 | 22,643 | 30,190 |
| [2022](https://files.tax.utah.gov/tax/forms/2022/tc-40.pdf#page=1) | 15,548 | 23,322 | 31,096 |
| [2023](https://files.tax.utah.gov/tax/forms/2023/tc-40.pdf#page=1) | 16,742 | 25,114 | 33,484 |
| [2024](https://files.tax.utah.gov/tax/forms/2024/tc-40.pdf#page=1) | 17,652 | 26,478 | 35,304 |
| [2025](https://files.tax.utah.gov/tax/forms/2025/tc-40.pdf#page=1) | 18,213 | 27,320 | 36,426 |

In the [2022 control](../tests/cases/ut-dependent-interest.csv),
1.3% of $5,308 ($20,856 less $15,548) exhausts the $69 credit. Tax stays
at $1,011.52. For $18,000 interest and $500 mortgage interest the $30
credit also phases out, leaving $900 in 2017 and $891 in 2018.

## Which tax goes on line 14?

The federal year determines what Schedule A contains. The Utah year
determines how much of it to subtract. Standard deductions and sales
tax elections leave line 14 blank.

* **2008–17.** [HB 359 §53](https://le.utah.gov/~2008/bills/hbillenr/HB0359.pdf#page=105)
  and [TC-40 lines 13–15](https://files.tax.utah.gov/tax/forms/2017/tc-40.pdf#page=1)
  exclude the income tax deducted. Before 2018, Schedule A line 5 already
  excludes property taxes. The [line 14 worksheet](https://files.tax.utah.gov/tax/forms/2017/tc-40inst.pdf#page=11)
  prorates the overall itemized deduction reduction over affected expenses.
  The 2009 return uses lines 13 and 14 for the subtraction.
* **2018–24.** [HB 293](https://le.utah.gov/~2018/bills/hbillenr/HB0293.pdf#page=90)
  and [Utah Code §59-10-1018(1)(e)–(f)](https://le.utah.gov/xcode/Title59/Chapter10/C59-10-S1018_2023050320230503.pdf#page=1)
  use income tax paid and reported up to $10,000 for every filing status,
  even if part is disallowed federally. The [2018](https://files.tax.utah.gov/tax/forms/2018/tc-40inst.pdf#page=9)
  and [2024 instructions](https://files.tax.utah.gov/tax/forms/2024/tc-40inst.pdf#page=10)
  point to line 5a. The $5,000 separate limit and competing property
  taxes affect [federal line 5e](https://www.irs.gov/pub/irs-prior/f1040sa--2024.pdf#page=1).
* **2025.** Follow the [2025 TC-40 instructions](https://files.tax.utah.gov/tax/forms/2025/tc-40inst.pdf#page=10)
  and subtract real and personal property taxes (5b and 5c) from the
  allowed total (5e), floored at zero. This incorporates the [federal
  phase-down](https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf).
  The corresponding [statutory amendment](https://le.utah.gov/Session/2026/bills/enrolled/HB0077.pdf#page=55)
  applies from 2026. The 2025 calculation follows the commission's explicit
  filing instructions for that year.

[New line 14 cases](../tests/cases/ut-line14.csv) cover those limits and
option 49 omissions. IDs 5 and 11 both retain $64,000 on line 15.
The 2025 Schedule A leaves $1,000 of room after property tax, while the
2017 Schedule A shifted to 2025 shows income and property tax separately.
IDs 13–15 check the federal sales or income tax election across years.
TAXSIM uses the election from the current pass and verifies the federal
total before the cap, since the federal sales tax estimate can exceed the
payment carried from the state calculation.

## Baseline and option 79

[PR #351](https://github.com/PolicyEngine/taxsim/pull/351) had already
promoted all six [dependent cases](../tests/cases/ut-dependent-credit.csv).
I ran the original pending CSV from `9d484f1^` on `origin/main` at
`f9c87b2`. IDs 1, 2, 5 and 6 matched the historical snapshots. IDs 3 and
4 gave $40 and $10 in place of the obsolete $37.74 and $9.43. Both equal
$400 less 6% of mortgage interest alone ($6,000 and $6,500). All six
complete rows match today's active snapshots.

The [shifted loss case](../tests/cases/ut-dependent-loss.csv) reproduced
$19,417.36 of federal AGI at `233db89` and immediately before
[PR #143](https://github.com/PolicyEngine/taxsim/pull/143). The old
dependent loss limit was zero and Utah reran federal tax on the projected
state copy. The reported AGI was the pension scaled by
`3.01137 / 3.10173`. At `a4c996c`, all four elections already gave
$17,000. [tcalc2](../src/tcalc2.for) saves the federal results while
[statax](../src/statax.for) projects the state copy. PR #351 removed
Utah's federal recalculations. [law24](../src/19la.for) includes the
$3,000 [Schedule E loss](https://www.irs.gov/pub/irs-prior/f1040s1--2025.pdf#page=1)
once, below the [$313,000 single limit](https://www.irs.gov/pub/irs-prior/i461--2025.pdf#page=1).
No federal code needed changing.

## Existing snapshot audit

The full run before updating snapshots identified only these two
[ut-itemized-credit.csv](../tests/expected/ut-itemized-credit.csv) rows.
All federal fields and all other state fields stayed unchanged.

| Row and ID | Year | siitax | srate (%) | v40 | sptcr |
|---|---:|---:|---:|---:|---:|
| 13 | 2020 | 6,806.57 → 6,921.89 | 6.25 → 6.65 | 1,113.43 → 998.11 | unchanged |
| 14 | 2024 | 6,130.52 → 6,202.69 | 5.85 → 6.22 | 1,149.48 → 1,077.31 | 1,149.48 → 1,077.31 |

Each separate filer has $160,000 of wages and $55,000 of federal items
($50,000 mortgage interest plus $5,000 allowed SALT). The income tax
payment T falls between $5,000 and $10,000, so Utah line 15 is $55,000
less T. Solving for the payment gives
`T = (tax before credit − 0.06 × 55,000 + 0.013 × (160,000 − threshold)) / 0.94`.
The marginal rate is `(tax rate + 0.013) / 0.94`. The 2021 and later
calculator also reports the credit in `sptcr`.

The build, snapshot suite, uninitialized-variable check, bounds-checked
input and snapshot suites, and source round trip passed. A separate
bounds-checked run exercised 36,288 Utah calculations across all 18
federal and Utah years, seven internal filing statuses, and option 49
settings 0, 50, 51 and 54, including state refunds and personal property.
