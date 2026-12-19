# Pending tax calculations

The CSVs in this directory are synthetic TAXSIM inputs. Run each row
with its header. Files in `targets/` hold results keyed by taxsimid.
Keep these targets here until the calculations implement them.

## State business loss adjustments

State amounts are dollars under TAXSIM's continuous rates and assumed
surplus payments. Assume the losses are otherwise deductible.

## Wage cases, issue #283

In [state-form-461-wages.csv](state-form-461-wages.csv), wages exceed
the business or professional loss by $60,000. The federal adjustment
is $50,000. **Every row expects v10 of $110,000 and v32 of $60,000.**
The two loss fields give the same result in each year.

| State | Issue | 2024 IDs | 2025 IDs | Reason for excluding the federal adjustment |
|---|---|---|---|---|
| Alabama | #283 | 1, 101 | 201, 301 | Form 40 uses the Schedule C loss. |
| Mississippi | #283 | 25, 125 | 225, 325 | Current business losses remain deductible. |
| Wisconsin | #283 | 50, 150 | 250, 350 | Schedule I reverses the federal excess. |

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
