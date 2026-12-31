# Do 5,000 new households reveal a new error?

No new TAXSIM error was established. On the requested basis, 4,589
returns agree within $5 after correction. All 411 exceptions have a
Minnesota homeowner refund outside M1. Adding back that reported refund
for a second comparison brings all 5,000 within $5 (largest gap $4).
This checks income tax. It does not validate the separate refund.

## Agreements out of 500 in each cell

| Year | MN before | MN after | NC before | NC after |
|---|---:|---:|---:|---:|
| 2021 | 489 | 500 | 500 | 500 |
| 2022 | 481 | 500 | 500 | 500 |
| 2023 | 488 | 500 | 500 | 500 |
| 2024 | 287 | 292 | 500 | 500 |
| 2025 | 293 | 297 | 500 | 500 |
| Total | 2,038 | 2,089 | 2,500 | 2,500 |

Both columns compare siitax + srebate on the same inputs. In the
first pass, 462 exceeded $5. Of these, 411 remained, 44 arose from
assuming full-time study and seven from estimated AMT exemptions.
The [CSV guide](README.md) describes the other overlapping diagnostics.

## Known differences

| Basis | Count | Largest absolute tax gap |
|---|---:|---:|
| Homeowner refund included, nearer credit method | 411 | $3,412.04 |
| M1 only, marriage table | 121 | $121.33 |
| M1 only, renter table | 27 | $23.93 |
| M1 only, working family table (2021) | 1 | $5.10 |
| M1 only, working family table (2022) | 0 | — |
| Revised 2021 investment limit, retirement split or newborn rule left unexplained | 0 | — |

## Hand checks

* **3355, owner.** M1SA allows $10,000 + $20,562 + $14,751 =
  $45,313. AGI $45,929 leaves $616. The [2024 M1 table, p. 30][m24]
  gives $35. TAXSIM's −$3,377.04 plus $3,410 in v37 gives $32.96,
  also $616 × 5.35% to cents. The refund accounts for the gap apart
  from the tax table (src/24mn.for, mntax24 lines 3376–3392, 3433–3447).
* **1477, marriage.** Lesser earnings $44,493 and taxable income
  $60,514 give $100 on [M1MA p. 2][ma]. For lines 9–19 at actual
  incomes, $44,493 − $12,900 = $31,593, leaving $28,921. The
  [2022 schedules, p. 35][m22] give $3,520 joint less $1,741 and
  $1,559 single, or $220. Subtracting from table tax $3,522 gives
  $3,302 against $3,300.67. The printed return uses $100.
* **4254, rent.** M1RENT lines 7–13 give $51,626 − $7,280 =
  $44,346 and 17% of $6,906 = $1,174 rounded. The [2025 table and
  worksheet, pp. 27–31][m25] give $178 in the cell and 70% of
  ($1,174 − $887) = $201 rounded at actual income. Tax $1,281 less
  $201 gives $1,080 against $1,079.07.
* **229, working family.** [2021 computation steps, two children][w]
  give $2,213 − 10.5% × ($51,100 − $33,720) = $388.10.
  M1WFC line 5 gives $383 by table. With zero gross tax, TAXSIM
  gives −$388.10. All three table checks pass the dual comparison.
* **2192, student assumption.** [2023 M1CWFC lines 3–15][cw]
  give $350 + 2 × $1,750 − round(12% × ($63,876 − $35,000)) =
  $385. Tax is $655 − $385 = $270 against −$1,030.79 + $1,300 =
  $269.21. If ages 20, 22 and 23 are full-time students, line 5
  adds $2,500 and tax is −$2,230. [M1DQC steps 5–8][dq] require
  student status at these ages absent disability. The age-only routine
  counts 18 for the older credit (mnolder, src/24mn.for 1158–1179).
  Either result can be correct given the missing fact. The student
  scenario changes the M1 comparison by over $5 on 66 returns
  (12, 12, 12, 13, 17 by year), largest gap $2,499.21. Of these,
  21 also have owner refunds. One more, 90, was masked initially.
* **90, calculator.** With two qualifying children in the student
  scenario, $13,402 × 11% gives $1,474 rounded. The phaseout gives
  $2,213 − 10.5% × ($45,832 − $27,720) = $311 rounded. M1WFC
  lines 2–5 take the lesser amount. Subtracting the reduction from
  the phase-in produced zero incorrectly. With only the 17-year-old
  qualifying, the credit is zero either way. The final calculator also
  uses the first M1 cell from $20 and caps M1MA at line 19.
* **1123, missing 2022 schedule.** Using [M1MT lines 11, 20–29][mt]
  as the template, $159,405 − $10,393 = $149,012. The initial
  $61,540 estimate less 25% of ($149,012 − $112,500) leaves
  $52,412 and tax rounds to $6,521. Indexing the 2021 exemption by
  the joint top bracket ratio $284,810 / $276,200 gives $61,610
  to tens. Now $96,530 × 6.75% rounds to $6,516 against $6,515.78.
  The seven initial gaps were $5.12–$5.22. Fourteen returns have
  positive 2022 AMT. Agreement using this proxy is provisional.

## Facts unavailable from these inputs

* Student status, disability, relationship, residence, support and
  dependent earnings. The base case assumes no students or disability.
* Pension and benefit ownership, separate spouse income and residence,
  who paid care costs and whether another person claimed a credit.
* Mortgage eligibility, gift substantiation, rent certificates,
  homestead qualification, prior payments and carryovers.

## Missing from the supplied texts

* The 2022 M1MT exemption schedule and M1M worksheet. The latter
  is quoted in tests/cases/mn-worksheets.md. The 2024 M1MT amounts
  come from the inflation bulletin, section 290.091 subdivision 3.
* The January 2023 reissue of 2021 M1WFC. The supplied correction
  sets the investment limit at $10,000.
* A standalone 2022 WFC continuous worksheet. The calculation uses
  the 2021 rates, [2022 table plateaus, pp. 23–27][m22] and
  [M1WFC line 4][w22]. Federal AGI and taxable benefits come from
  v10 and v12 throughout. Federal calculations were outside this check.

[m24]: https://taxsim.nber.org/historical_state_tax_forms/MN/2024/m1-inst-24_0.pdf
[ma]: https://taxsim.nber.org/historical_state_tax_forms/MN/2022/m1ma_22.pdf
[m22]: https://taxsim.nber.org/historical_state_tax_forms/MN/2022/m1_inst_22.pdf
[m25]: https://taxsim.nber.org/historical_state_tax_forms/MN/2025/m1-inst-25_0.pdf
[w]: https://taxsim.nber.org/historical_state_tax_forms/MN/2021/WFC%20Computation%20Steps%20TY%202021.pdf
[cw]: https://taxsim.nber.org/historical_state_tax_forms/MN/2023/m1cwfc-23_1%20%281%29.pdf
[dq]: https://taxsim.nber.org/historical_state_tax_forms/MN/2024/m1dqc-24.pdf
[mt]: https://taxsim.nber.org/historical_state_tax_forms/MN/2021/m1mt_21_0.pdf
[w22]: https://taxsim.nber.org/historical_state_tax_forms/MN/2022/2023-minnesota-form-m1wfc%20%282%29.pdf
