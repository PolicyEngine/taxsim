# Pending tax calculations

The CSVs in this directory are synthetic TAXSIM inputs. Run each row
with its header. Files in `targets/` hold results keyed by taxsimid.
Keep these targets here until the calculations implement them.

## Federal net investment income tax, issue #315

[Inputs](federal-niit-9b.csv) and [NIIT targets](targets/federal-niit-9b.csv)
cover 163 returns where counting the discarded Schedule E components
masked a second error on Form 8960 line 9b (#315). Option 86 supplies a
zero total here. On each row, zeroing both components and turning off 86
reproduces the line 9b error on main. The targets grade only `niit`.

* **Sales tax, 154 rows.** The [2024 instructions, page 14](https://www.irs.gov/pub/irs-prior/i8960--2024.pdf#page=14)
  say “Sales taxes aren’t deductible in computing net investment income.”
  See also [2025, pages 17–18](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=17).
  Income tax paid is zero. Wages equal the $200,000 single threshold,
  so all the interest is taxable. Home taxes on 144 are personal.
* **2025 income tax limit, 9 rows.** The [2025 instructions, page 17](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=17)
  say “Include state, local, and foreign income taxes you paid for the tax
  year that are attributable to NII.” [Schedule A, line 5e](https://www.irs.gov/pub/irs-prior/f1040sa--2025.pdf)
  says “Enter the smaller of line 5d or $40,000”. These Illinois filers
  have AGI below $500,000 and pay the full [4.95%](https://tax.illinois.gov/content/dam/soi/en/web/tax/forms/incometax/documents/currentyear/individual/il-1040.pdf)
  this year. Allocate the allowed tax in proportion to interest over AGI.

[Form 8960, lines 12–17](https://www.irs.gov/pub/irs-prior/f8960--2025.pdf)
applies 3.8% to the smaller of net investment income and excess MAGI.
Round once to cents. The review examples and largest changes are below.

| ID | State | Year | Interest | Allowed line 9b | Expected NIIT |
|---:|---|---:|---:|---:|---:|
| 144 | FL | 2024 | 50,000 | 0 | 1,900.00 |
| 164746 | TN | 2025 | 200,000 | 0 | 7,600.00 |
| 1432 | IL | 2025 | 78,000 | 3,861 | 2,817.28 |
| 161393 | IL | 2025 | 288,000 | 14,256 | 10,402.27 |

## State business loss adjustments

State amounts are dollars under TAXSIM's continuous rates and assumed
surplus payments. Assume the losses are otherwise deductible.

## Georgia, issue #282

[IT-511, page 5](https://dor.georgia.gov/document/document/2024-it-511-individual-income-tax-booklet/download#page=5)
requires the adjustment “in the same manner as was required before the CARES Act.”
[Original Form 461 instructions, lines 1 and 7](https://www.irs.gov/pub/irs-prior/i461--2019.pdf)
include wages and unemployment compensation. Replace the federal excess in
Georgia income with the state excess and allocate that amount on the
[retirement worksheet](https://dor.georgia.gov/document/document/2025-it-511-individual-income-tax-booklet/download#page=48).
The low-income credit still tests federal AGI.

Expected results for [ga-business-loss-limit.csv](ga-business-loss-limit.csv) follow.

| ID | Georgia AGI (v32) | Net tax (siitax) |
|---:|---:|---:|
| 3 | -19,000 | 0 |
| 4 | -20,000 | 0 |
| 5 | -174,500 | 0 |
| 8 | 6,000 | 0 |
| 10 | 165,000 | 9,272.00 |
| 11 | 160,000 | 8,607.75 |
| 12 | 156,000 | 8,377.75 |
| 19 | -10,000 | 0 |
| 22 | 16,000 | 0 |
| 23 | 95,000 | 4,473.70 |
| 102 | 15,000 | 161.70 |
| 105 | 153,000 | 8,205.25 |
| 106 | 175,000 | 8,493.75 |
| 110 | 102,000 | 4,421.00 |
| 112 | 215,333.33 | 9,430.20 |
| 150 | 126,000 | 6,356.75 |

On 5, wages of $535,500 leave the $800,000 loss below the $578,000
joint limit. On 22 use the 2025 state limit of $313,000 and the modeled
payment capped at the $207.60 tax. On 23 the $3,000 unemployment benefit
reduces the state loss to $305,000. Federal AGI is $47,500, $24,000 and
$98,000 respectively. For 112 treat nonprop as lottery income.

### Georgia mixed losses

[These 660 joint returns](ga-mixed-loss-limit.csv) have
[individual targets](targets/ga-mixed-loss-limit.csv) for v32 and siitax.
Main got at least one of the two fields right by cancellation. Georgia
needs its own limit even if the correct net tax is zero. See
[2023 IT-511, p. 4](https://dor.georgia.gov/document/document/2023-it-511-individual-income-tax-booklet/download#page=4)
and [2025 IT-511, p. 30](https://dor.georgia.gov/document/document/2025-it-511-individual-income-tax-booklet/download#page=30).

Offset the two losses by $305,000 of wages before applying the joint
limit of $578,000, $610,000 or $626,000 in 2023, 2024 or 2025. Allocate
the state excess in proportion to the losses. Assign earnings by owner,
split joint investments equally and divide pensions among eligible
spouses. Floor earned and unearned income separately. The earned cap is
[$4,000 in 2023](https://dor.georgia.gov/document/document/2023-it-511-individual-income-tax-booklet/download#page=39)
and [$5,000 from 2024](https://dor.georgia.gov/document/document/2024-it-511-individual-income-tax-booklet/download#page=48).
For example, on 132930 the remaining $405,000 loss is below the limit.
Only $5,000 of earnings qualifies, so v32 is $678,000 less $710,000
and $5,000, or −$37,000.

## Wage cases, issues #282 and #283

In [state-form-461-wages.csv](state-form-461-wages.csv), wages exceed
the business or professional loss by $60,000. The federal adjustment
is $50,000. **Every row expects v10 of $110,000 and v32 of $60,000.**
The two loss fields give the same result in each year.

| State | Issue | 2024 IDs | 2025 IDs | Reason for excluding the federal adjustment |
|---|---|---|---|---|
| Alabama | #283 | 1, 101 | 201, 301 | Form 40 uses the Schedule C loss. |
| Georgia | #282 | 11, 111 | 211, 311 | Wages eliminate the pre-CARES excess. |
| Hawaii | #283 | 12, 112 | 212, 312 | Wages eliminate the 2019-law excess. |
| Mississippi | #283 | 25, 125 | 225, 325 | Current business losses remain deductible. |
| Wisconsin | #283 | 50, 150 | 250, 350 | Schedule I reverses the federal excess. |

[Hawaii §235-2.4(cc)](https://data.capitol.hawaii.gov/hrscurrent/Vol04_Ch0201-0257/HRS0235/HRS_0235-0002_0004.htm)
adopts §461 “in the form that it existed as of December 31, 2019.”
[Form 461 line 1](https://www.irs.gov/pub/irs-prior/i461--2019.pdf)
said “Enter any wages, salaries, and tips”. With $54,456 taxable,
Hawaii net tax under continuous rates is
[$3,746.22 in 2024](https://files.hawaii.gov/tax/forms/2024/n11ins.pdf#page=48)
and [$3,029.86 in 2025](https://files.hawaii.gov/tax/forms/2025/n11ins.pdf#page=50).
Georgia has $48,000 taxable and net tax of
[$2,587.20 in 2024](https://dor.georgia.gov/document/document/2024-it-511-individual-income-tax-booklet/download#page=43)
and [$2,241.20 in 2025](https://dor.georgia.gov/document/document/2025-it-511-individual-income-tax-booklet/download#page=43)
after the modeled $250 payment in 2025.

For Mississippi, apply the [state rates](https://www.dor.ms.gov/general-information)
to $41,700 after deductions, the exemption and the zero-rate band. This
gives $1,959.90 in 2024 and $1,834.80 in 2025. With TAXSIM's deductions,
Wisconsin gives
[$2,315.39 in 2024](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-ES-inst.pdf)
and [$2,095.04 in 2025](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-ES-inst.pdf).
Alabama's target is AGI only. Retain the corrected federal tax in its
deduction even when reversing the excess in state income.

## Alabama, Mississippi and Wisconsin, issue #283

For every row of [state-form-461.csv](state-form-461.csv) the expected
state AGI is interest plus the signed Schedule C amount. Each example has
exactly one business loss. The federal excess is absent from the state
base. Check v32 separately from the tax after credits and deductions,
especially Alabama's deduction for federal income tax.

| Filing status | Loss above federal limit | Federal AGI (v10) | State AGI (v32) |
|---|---:|---:|---:|
| Joint | 0.01 | 220,000 | 219,999.99 |
| Joint | 50,000 | 220,000 | 170,000 |
| All others | 0.01 | 110,000 | 109,999.99 |
| All others | 50,000 | 110,000 | 60,000 |

The same rules apply to the wage and interest cases.

* Alabama [Form 40, Part I, line 2](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f40bk.pdf#page=13)
  uses the “net profit or (loss) from business” on federal Schedule C
  after state adjustments. See also [2024 instructions](https://www.revenue.alabama.gov/wp-content/uploads/2025/01/24f40bk.pdf#page=13)
  and [the department's §461(l) conformity table](https://www.revenue.alabama.gov/wp-content/uploads/2025/11/OBBBA-Executive-Summary_FinalwAppendixA_10.31.25.pdf#page=22).
* Mississippi [Notice 80-19-001, page 2](https://www.dor.ms.gov/sites/default/files/notices-technical-bulletins/Tax%2520Cut%2520and%2520Jobs%2520Act%2520Notice.pdf#page=2)
  says “Mississippi has no statutory provision to follow this.” Deduct
  ordinary and necessary expenses in the loss year.
* Wisconsin [2024 Schedule I §7(b)](https://www.revenue.wi.gov/TaxForms2024/2024-ScheduleI-Inst.pdf#page=7)
  and [2025 §6(b)](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleI-Inst.pdf#page=6)
  state “The excess business loss limitation does not apply for Wisconsin.”
