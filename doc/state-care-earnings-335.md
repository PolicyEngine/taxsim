# State child care expenses and self-employment income

[Issue 335](https://github.com/PolicyEngine/taxsim/issues/335) gives one spouse
$5,000 of wages and a $6,000 business loss. The $1,000 net loss leaves no
eligible expenses. All nine [examples](../tests/cases/state-care-earnings-335.csv)
now match the tax on the same return with no care expenses. CA, MD, MN and VA
already matched on the original branch at `8f8745b2`.

[Form 2441 lines 4–5](https://www.irs.gov/pub/irs-prior/i2441--2024.pdf#page=4)
and [IRC §21(d)–(e)](https://www.law.cornell.edu/uscode/text/26/21#d) use
the lower earner on joint returns and the filer's own earnings otherwise.
TAXSIM excludes separate returns because it lacks facts to establish the
living-apart exception. It also lacks student and disability data for
imputing earnings.

[`savecare`](../src/earnmin.for) stores expenses limited by nonnegative
earnings in `c(254)`. It uses the federal calculation before option 49
restores omitted inputs. This preserves the federal year under option 79
and lets the state projection scale expenses and earnings together.
`careearn` supplies the limit through 1986. From 1987 `carejoint` uses
each spouse's signed business income and the federal nonjoint calculation
uses the filer's net income. The [deductible SE tax](va-2004-cdcc-se.md)
starts in 1990 and uses `c(251:252)` in 2011–12. Payroll earnings in
`c(205:206)` are unchanged. States that take Form 2441 line 6 can use
`c(204)`, which also includes federal eligibility and dollar caps.

## State rules

| State | How the earnings limit applies |
|---|---|
| CA | [Former §17052.6](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1977/77Vol2.PDF#page=995) limits the 1977–84 expense to both spouses' earnings. The [later credit](https://lao.ca.gov/Publications/Report/3417) uses the federal calculation in 1985–92 and from 2000. [FTB 3506](https://www.ftb.ca.gov/forms/2025/2025-3506-instructions.html) retains state dollar limits. |
| HI | [Act 196 of 1977](https://data.capitol.hawaii.gov/sessions/sessionlaws/Years/SLH1977/SLH1977_Act196.pdf#page=2) and [Schedule X lines 23–24](https://files.hawaii.gov/tax/forms/current/n11ins-2025.pdf#page=28) limit expenses by each spouse's earnings. Hawaii applies its own age tests and caps, including $10,000/$20,000 from 2023. |
| ID | [1977 chapter 83](https://legislature.idaho.gov/wp-content/uploads/sessionlaws/sessionlaws_1977.pdf#page=169) incorporated the federal limits retroactively to January 1, 1977. The [2021 correction](https://tax.idaho.gov/taxes/income-tax/individual-income/instruction-2021/) raises the caps to $8,000/$16,000 for that year. From 2023 [§63-3022D](https://legislature.idaho.gov/statutesrules/idstat/Title63/T63CH30/SECT63-3022D/) and [Form 39R](https://tax.idaho.gov/wp-content/uploads/forms/EIN00046/EIN00046_03-02-2026.pdf#page=44) require a qualifying person and apply a single $12,000 cap. |
| MD | The [subtraction since 1978](md-worksheets.md) uses the federal expense. [Form 502 line 9](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2025/resident-booklet.pdf#page=15) applies Maryland caps and [502CR Part B](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/forms/2025/502cr.pdf#page=2) uses the federal credit. |
| NY | The [credit dates to 1977](https://www.tax.ny.gov/pdf/stats/stat_pit/cdcc/child_and_dependent_care_credit_2010.pdf#page=7). TAXSIM uses the federal credit through 2005. [IT-216 in 2006](https://www.tax.ny.gov/pdf/2006/inc/it216i_2006.pdf#page=2) and [2025](https://www.tax.ny.gov/pdf/2025/inc/it216i_2025.pdf#page=2) expressly subtract losses. The separate calculation allows higher caps for three or more qualifying people from 2018. |
| SC | [1985 Act 101 §9](https://www.scstatehouse.gov/sess106_1985-1986/bills/351.htm) adopted §21 with a 7% rate. [SC1040 line 11](https://dor.sc.gov/sites/dor/files/forms/IITPacket_2024.pdf#page=34) starts with federal expenses. The earlier itemized deduction is separate and unchanged. |
| VA | [Virginia's deduction](va-itemizer-standard.md) follows the allowed federal credit through 1981 and the underlying expenses from 1982. [Schedule ADJ code 101](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2025-760-instructions.pdf#page=28) uses the Form 2441 expense base. |
| WI | [1984](https://www.revenue.wi.gov/WisconsinTaxBulletin/033lawa.pdf#page=4) and [1985](https://www.revenue.wi.gov/WisconsinTaxBulletin/043lawb.pdf#page=3) take 30% of the tentative federal credit, held in `c(53)` in law79. [2011 Form 1](https://www.revenue.wi.gov/dorforms/2011i-111.pdf#page=20) through [2021 Schedule SB](https://www.revenue.wi.gov/TaxForms2021/2021-ScheduleSB-inst.pdf#page=7) cap line 6. [2022–23](https://www.revenue.wi.gov/TaxForms2022/2022-Form1-Inst.pdf#page=17) use half the federal credit. From 2024 [WI-2441 lines 7–9](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleWI-2441-Inst.pdf#page=3) apply federal earnings to $10,000/$20,000 limits. |

## Existing snapshot changes

* Both `numlt-age-route` and `numlt-count-route` have the same 17 Idaho
  changes. In 2021 IDs 132112 and 132191 can deduct all $6,000 for one
  qualifying child. Tax before credits falls $195. ID 132112's rebate
  falls $17.55, while ID 132191 stays at the per-person minimum.
* In both files the 2023–25 IDs ending in 13, 16, 17, 18 or 92 have
  no qualifying child. Removing $6,000 of expenses adds $348, $341.70
  and $318 respectively. All 30 outputs match the original executable
  with expenses set to zero, including the 2024 marginal rate displayed
  as 5.69 after rounding the 5.695% rate.
* `wi-homestead-earnings` IDs 6–9 now subtract $3,000, $1,858.7045,
  $1,858.7045 and $1,000. In ID 6 the lower AGI restores the $20,730
  standard deduction, bringing taxable income and precredit tax to zero.
  Net tax and homestead credits stay unchanged on all four returns.
