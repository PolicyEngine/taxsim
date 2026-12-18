# State results that depend on federal Form 461

Run [these synthetic inputs](state-loss-federal-inputs.csv) individually.
PR #384 covers the dependent limit on 5 and 17. Issue #167 and
PR #143 cover the federal loss inputs on 31 and 19.
Use the following targets once the federal computation is available.

| ID | Federal AGI (v10) | State AGI (v32) | State tax |
|---:|---:|---:|---:|
| 5 | 590,000 | 590,000 | 29,180.00 |
| 31 | 287,000 | 287,000 | 14,020.40 |
| 17 | 110,000 | 60,000 | 2,132.14 |
| 19 | 423,000 | 423,000 | 24,122.19 |

* [Form 461, line 15 in 2021](https://www.irs.gov/pub/irs-prior/f461--2021.pdf)
  says “Enter $262,000 (or $524,000 if married filing jointly)”.
  A dependent keeps the single limit. [Massachusetts TIR 23-5](https://www.mass.gov/technical-information-release/tir-23-5-chapter-62-conformity-to-select-provisions-of-the-2022-internal-revenue-code)
  adopts the limit “for tax years beginning on or after January 1, 2022.”
  Both bases take the full $10,000 loss on 5.
* [Form 461, lines 2, 5 and 15 in 2025](https://www.irs.gov/pub/irs-prior/f461--2025.pdf)
  includes Schedule 1, lines 3 and 5, and prescribes “Enter $313,000
  (or $626,000 if married filing jointly)”. On 31 the federal adjustment
  is $187,000. [Massachusetts Schedule X, line 6](https://www.mass.gov/doc/2025-form-1-instructions/download#page=21)
  takes the “Excess Business Loss Adjustment”. The projected tax should
  match the self-employment control in ma-projected-business.csv, row 32.
* On 17 the federal adjustment is $50,000. With the single limit
  from PR #384, a dependent with no living parent and no other
  deductions itemizes the Wisconsin tax. The [2025 tax computation
  worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=80)
  gives 24% of ($110,000 − $2,132.14) less $7,153, or $18,735.29.
  [Wisconsin Schedule I, section 6](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleI-Inst.pdf#page=6)
  says “The excess business loss limitation does not apply for Wisconsin.”
  The tax column holds TAXSIM's deductions and continuous rates fixed.
* On 19, option 86 replaces Schedule E with zero. The state result is
  already correct. PR #143 also uses that total for federal investment
  income. [Form 8960 instructions, p. 8, line 4a](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=8)
  take “Schedule 1 (Form 1040), line 5.” [Form 8960, lines 16–17](https://www.irs.gov/pub/irs-prior/f8960--2025.pdf)
  say “Multiply line 16 by 3.8%”. The $223,000 excess over the single
  threshold gives $8,474 of NIIT, $117,628.48 of federal tax and a
  36.12% modeled marginal rate. Row 21 in state-excess-business-loss.csv
  checks the same Schedule E replacement below the NIIT threshold.
