# Pending tax calculations

The CSVs in this directory are synthetic TAXSIM inputs. Run each row
with its header. Files in `targets/` hold results keyed by taxsimid.
Keep these targets here until the calculations implement them.

The seven Delaware [#202](https://github.com/PolicyEngine/taxsim/issues/202)
line 11 cases are now active in [de-age-earnings](../cases/de-age-earnings.csv),
[de-retirement-income](../cases/de-retirement-income.csv) and
[dependent-filer-divisor](../cases/dependent-filer-divisor.csv).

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

## Child age cases awaiting separate fixes

[child-ages.csv](child-ages.csv) contains synthetic inputs. Run the columns through `idtl` as a TAXSIM CSV. Compare the named output with `expected`. The last five columns describe the check and are omitted from the input. `observed` records the branch result. Each check isolates one rule and retains the model's continuous rates and other assumptions. A return can have two independent checks. These cases are separate from the passing snapshots in `tests/expected`.

For the sibling cases, assume a 17-year-old supports the 18½-year-old sibling, who has no income. They share a home. The filer neither raises that sibling as their own child nor has legal guardianship. Younger children satisfy the applicable relationship and residence tests. No one qualifies through student status or disability. TAXSIM lacks these relationship details. For separate returns assume no qualifying separation.

### IN · Indiana grants its additional child exemption to a sibling without guardianship

[Indiana Bulletin 117, page 4](https://secure.in.gov/dor/files/ib117.pdf#page=4) says “Absent a guardianship or meeting the criteria for a foster child above, siblings, stepsiblings, nephews, nieces, etc., do not qualify for this exemption”. The [1998 instructions](https://forms.in.gov/download.aspx?id=2959#page=13) list “a son, stepson, daughter, stepdaughter, and/or foster child”. See the [state exemption history](https://www.in.gov/sba/files/Individual_Income_Tax_Deductions_and_Exemptions_-_June_2010.pdf#page=5). Keep $1,000 per exemption, plus $500 in 1997–98 or $1,500 thereafter for each qualifying younger child. ID 2 comes from the Indiana regression fixture. ID 2062000 isolates the sibling.

### SIBLING · Federal EIC omits the pre-2005 test for raising a sibling as one's own child

The [1987 instructions](https://www.irs.gov/pub/irs-prior/i1040eza--1987.pdf#page=27) require a child “whom you cared for as your own child for the whole year” for the foster route. The [1993 instructions](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=72) say “A foster child is any child you cared for as your own child.” See also [1994](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=5) and [2001 Pub. 596](https://www.irs.gov/pub/irs-prior/p596--2001.pdf#page=14). The [2004 relationship test](https://www.irs.gov/pub/irs-prior/p596--2004.pdf#page=15) still requires “whom you cared for as you would your own child”. [2005 Pub. 596](https://www.irs.gov/pub/irs-prior/p596--2005.pdf#page=5) removes this condition.

Exclude only the 18½-year-old from the EIC calculation. Under these assumptions a 17-year-old with no remaining child gets zero. With a younger qualifying child use the one-child rate. Expected amounts were checked against a control with the sibling outside the age range, leaving other inputs fixed. No such control enters production.

### FILING · #166

These dependent returns retain single status. The [1987 instructions](https://www.irs.gov/pub/irs-prior/i1040eza--1987.pdf#page=27) require “married filing joint or head of household”. The [1990 IRS report](https://www.irs.gov/pub/irs-soi/90inar.pdf#page=66) says “Taxpayers could not take the credit if their filing status was single or married filing separately”. Federal EIC is zero.

### SEPARATE and SEPARATE21 · #145, legacy status 66

The separate flag survives the head-of-household recode of 66. [1991 Schedule EIC](https://www.irs.gov/pub/irs-prior/f1040sei--1991.pdf) excludes “married filing a separate return”. The [modern exception](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=14) requires separation facts. [Maryland §10-704](https://mgaleg.maryland.gov/mgawebsite/Laws/StatuteText?article=gtg&enactments=false&section=10-704) uses the federal credit, subject to state adjustments. With neither a joint return nor qualifying separation, expected federal EIC (SEPARATE) and Maryland refundable EIC (SEPARATE21) are zero. These probes use the legacy parser path, distinct from ordinary input 6.
