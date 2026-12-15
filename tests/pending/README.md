# State business loss adjustments

These synthetic CSVs are TAXSIM inputs. Run each row with its header.
Keep the state targets here until the state calculations implement them.
All amounts are dollars under TAXSIM's continuous rates and assumed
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

## Alabama, Mississippi and Wisconsin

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
