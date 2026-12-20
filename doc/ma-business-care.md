# Massachusetts business income and dependent care

[Issue #322](https://github.com/PolicyEngine/taxsim/issues/322) described
an earlier revision. At `ab599d6`, #239 already covered 1977 and 1979–86,
and #284 addressed 2021 for #283. The remaining Schedule C omissions were
1978 and 1987–2020. The two 2021 credit examples already passed after
the federal Form 2441 correction in #275.

## Form 1 income

[Form 1 instructions for 2021, p. 10][ma21] and [2022, pp. 10–11][ma22]
put business and professional profit or loss on line 6a and Schedule E
income on line 7. Both state routines now use `mabiz`. The input names
come from [blocvars.for](../src/blocvars.for) and the assignments from
[taxsim.for](../src/taxsim.for).

| Input | Input position | Internal slot | Treatment |
|---|---|---|---|
| `psemp`, `ssemp` | 53, 54 | `d(17)` combined, `d(216)` spouse | Schedule C |
| `pbusinc`, `pprofinc` | 29, 30 | `d(211)`, `d(212)` | Primary Schedule C |
| `scorp` | 28 | `d(213)` | Schedule E pass-through |
| `sbusinc`, `sprofinc` | 31, 32 | `d(214)`, `d(215)` | Spouse Schedule C |
| `otherprop` | 17 | `d(79)` | Included in Schedule E |
| `nonprop` | 18 | `d(21)` | Taxable alimony in these cases, excluded from care earnings |

**S corporations.** Massachusetts began recognizing pass-through income
in 1986. The model assumes the corporation did not elect the transitional
prior-law treatment. See [830 CMR 62.17A.2][scorp] and
[Directive 86-40][transition]. Through 1986, `law79` includes `d(73:79)`
in `c(8)` and handles `d(213)` separately. From 1987, `law87` and then
`law24` include `d(213)` in `c(8)`. The Massachusetts adjustment uses the
two law years so that option 79 can shift the state year independently.
Rows 45–48 show the transition. In 1986 and 1987, adding $20,000 to
$40,000 of wages gives $55,800 taxable and $2,790 tax in both years.

Option 86 supplies a replacement Schedule E from 1987. Option 89 copies
primary business and professional income into `otherprop`. Remove that
copy once if it survives options 49 and 86. For option 89 compare
`staxbc` and `v32` because `siitax` reports QBI. The separate federal
[option 89 issue #191](https://github.com/PolicyEngine/taxsim/issues/191)
can still affect the federal Form 461 amount when the loss limit binds.

**Losses.** [Directive 86-28][partb] permits trade losses against other
Part B income. [TIR 23-5][tir23] dates Massachusetts conformity to
IRC §461(l) to January 1, 2022. The old flat $250,000 per exemption
floor therefore does not apply through 2021. From 2022, Schedule X
line 6 takes the federal Schedule 1 line 8p addback, `c(226)`, once.
Rows 60–66 show $400,000 of wages less a $300,000 net loss giving
$100,000 through 2021 and $130,000 in 2022. The corresponding joint
limit is $540,000 in 2022.

For No Tax Status, the AGI worksheet floors Part B income after adding
back exempt bank interest, before unrelated Schedule B and D amounts.
See [1999 p. 18][ma99], [2016 p. 13][agi16], [2020 p. 13][agi20],
[2021 p. 13][agi21], [2022 p. 13][agi22] and [2024 p. 12][agi24].
The 2021 calculation already did this. Rows 96–101 preserve $50,000 of
portfolio income when a business loss exceeds wages.

## Earned income and care

The early joint exemption includes the lower earner's net self-employment
income under [G.L. c. 62, §3B(b)(2)(A), quoted in Elwood, note 8][elwood].
It now uses `careearn` through 1986. For the care deduction and credit,
`macare` keeps the earnings test separate from the Massachusetts age and
dollar limits.

* [TIR 22-5, II.A][tir22] replaces the deduction with a refundable credit
  for 2021–22. The [2021][care21] and [2022][care22] Form 1 line 45
  worksheets take the least of qualifying costs, $240 for one person
  or $480 for two or more, and the earnings on Form 2441 lines 4 and 5.
  Line 46 is an alternative. A 12-year-old isolates line 45 here.
* Under [IRC §21(d)][irc21], [Publication 503 for 2021][pub21] and
  [2022][pub22], and the [2021][f21] and [2022][f22] Form 2441
  instructions, each filer counts wages plus signed Schedule SE line 3
  profit or loss less the deduction on Schedule 1 line 15. Use the
  lower amount on joint returns. Schedule X line 1 and Schedule Y line 3
  address alimony received and paid ([2021 pp. 19–20][x21],
  [2022 pp. 20–21][x22]). Alimony is unearned
  ([IRS Publication 596 for 2021][a21] and [2022][a22]).
* [sstax.for](../src/sstax.for) nets each filer's businesses separately.
  The 92.35% factor belongs to [2021][se21] and [2022][se22] Schedule SE
  line 4a. Line 4c below $400 generally means zero SE tax. Thus $200
  counts in full. For $450, earnings are
  `450 − 450 × 0.9235 × 0.153 / 2 = 418.21` rounded to cents.
  With two children the $480 cap exposes this difference. At TAXSIM's
  unrounded threshold, $433.13 counts in full and $433.14 gives $402.54.
* In [law87.for](../src/law87.for), `c(204)` is the expense after the
  Form 2441 earnings test. Its federal expense caps exceed the state
  credit caps. Reuse it for 2021–22 when eligibility agrees. In 2021
  the Massachusetts age rule can still accept a child excluded federally
  by the younger-than-filer test (#376). That case and the pre-2021
  deduction use each spouse's own wages and business income, subtracting
  half of `c(209:210)` from 1990 or the special `c(251:252)` deductions
  in 2011–12. This preserves #268 without recomputing payroll tax.
  `c(205:206)` use the scaled SE base, `c(37)` can include `nonprop`,
  and [00util.for](../src/00util.for) computes household income and AGI
  allocations. None supplies the required signed Form 2441 earnings.
* [Chapter 50 of the Acts of 2023][ch50] and [TIR 24-4, II.A][tir24]
  replace both credits with the Child and Family Tax Credit.
  Rows 93–95 show $310 per qualifying child in 2023 and $440 in 2024
  without an earnings or care expense limit.

## Results and snapshot audit

[Case IDs 1–8](../tests/cases/ma-business-care.csv) reproduce the issue.
For a single 40-year-old, each of the three $20,000 inputs produces the
same Massachusetts tax. The 2022 figures include TAXSIM's existing rebate.

| Year | $40,000 wages only | Plus any one of `psemp`, `pbusinc`, `pprofinc` |
|---|---:|---:|
| 1980 | $1,949.16 | $3,024.16 |
| 2000 | $1,965.60 | $3,135.60 |
| 2016 | $1,713.60 | $2,733.60 |
| 2021 | $1,680.00 | $2,680.00 |
| 2022 | $1,444.28 | $2,303.96 |
| 2023 | $1,680.00 | $2,680.00 |

For #268, [2016 Form 1 lines 11a–12][ma16] allow up to $2,000 per
filer for payroll contributions and $4,800 of care for one child,
subject to earnings. The spouse's $4,000 profit gives $565.182 SE tax
and $3,717.409 of earnings. Rows 39–42 give
`(64,000 − 9,800 − 2,000 − 565.182 − 3,717.409) × 5.1% = $2,443.79`.

| Household with $4,800 care | 2021 `v38` | 2021 `siitax` | 2022 `v38` | 2022 `siitax` |
|---|---:|---:|---:|---:|
| Joint, $60,000 wages and $200 spouse profit | $200 | $2,220.00 | $200 | $1,908.51 |
| Single, $30,000 taxable alimony only | $0 | $1,110.00 | $0 | $954.25 |

**Zero existing expected rows changed.** The build and snapshot suite
passed on all 32,066 existing rows before and after the code change.
With the new input installed, the pre-update comparison reported only
104 additions to [ma-business-care.csv](../tests/expected/ma-business-care.csv).
Of those, 32 differ from running the same new inputs on `ab599d6`.

| New case IDs differing from baseline | Cause |
|---|---|
| 2–3, 15–16, 29–30, 33–35, 40–44, 49, 53, 55–56 | Include the omitted Schedule C profit or loss once, including when the Schedule E copy is absent. |
| 36–38 | The lower earner's $1,000 increases the joint exemption to $3,800. |
| 46, 57, 59 | Recognize S corporation income from the 1986 state year. |
| 60–62 | Apply the full net loss against wages before 2022. |
| 96–98, 100–101 | Keep $50,000 of unrelated income in AGI. Row 100 changes AGI only. |

In IDs 33, 46, 57, 59–61 the changed state deduction also affects
federal itemization and tax through the existing SALT calculation.
A separate 1977–2025 comparison matched state results across all 735
groups of equivalent self-employment, business and professional inputs.
All 588 wage-only controls matched the original build.

[ma99]: https://taxsim.nber.org/historical_state_tax_forms/MA/1999/form1-in.pdf#page=18
[ma16]: https://www.mass.gov/files/form-1-instructions_0.pdf#page=11
[ma21]: https://taxsim.nber.org/historical_state_tax_forms/MA/2021/dor-2021-inc-form-1-inst.pdf#page=10
[ma22]: https://taxsim.nber.org/historical_state_tax_forms/MA/2022/dor-2022-inc_form-1_instructions.pdf#page=10
[scorp]: https://www.mass.gov/regulations/830-CMR-6217a2-restatement-of-massachusetts-taxation-of-s-corporations-and-their-shareholders
[transition]: https://www.mass.gov/directive/directive-86-40-non-resident-taxpayers-massachusetts-and-us-total-income-differences-for-tax-year-1986
[partb]: https://www.mass.gov/directive/directive-86-28-excess-part-b-adjusted-gross-income-deductions-trade-or-business-deductions
[tir23]: https://www.mass.gov/technical-information-release/tir-23-5-chapter-62-conformity-to-select-provisions-of-the-2022-internal-revenue-code
[agi16]: https://www.mass.gov/files/form-1-instructions_0.pdf#page=13
[agi20]: https://taxsim.nber.org/historical_state_tax_forms/MA/2020/dor-2020-inc-form-1-inst.pdf#page=13
[agi21]: https://taxsim.nber.org/historical_state_tax_forms/MA/2021/dor-2021-inc-form-1-inst.pdf#page=13
[agi22]: https://taxsim.nber.org/historical_state_tax_forms/MA/2022/dor-2022-inc_form-1_instructions.pdf#page=13
[agi24]: https://www.mass.gov/doc/2024-form-1-instructions/download#page=12
[elwood]: https://law.justia.com/cases/massachusetts/supreme-court/volumes/369/369mass193.html
[tir22]: https://www.mass.gov/technical-information-release/tir-22-5-tax-provisions-in-recent-massachusetts-legislation
[care21]: https://taxsim.nber.org/historical_state_tax_forms/MA/2021/dor-2021-inc-form-1-inst.pdf#page=17
[care22]: https://taxsim.nber.org/historical_state_tax_forms/MA/2022/dor-2022-inc_form-1_instructions.pdf#page=17
[irc21]: https://uscode.house.gov/us/usc/119-124/t26/s21/
[pub21]: https://www.irs.gov/pub/irs-prior/p503--2021.pdf#page=12
[pub22]: https://www.irs.gov/pub/irs-prior/p503--2022.pdf#page=12
[f21]: https://www.irs.gov/pub/irs-prior/i2441--2021.pdf#page=5
[f22]: https://www.irs.gov/pub/irs-prior/i2441--2022.pdf#page=5
[x21]: https://taxsim.nber.org/historical_state_tax_forms/MA/2021/dor-2021-inc-form-1-inst.pdf#page=19
[x22]: https://taxsim.nber.org/historical_state_tax_forms/MA/2022/dor-2022-inc_form-1_instructions.pdf#page=20
[a21]: https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=9
[a22]: https://www.irs.gov/pub/irs-prior/p596--2022.pdf#page=8
[se21]: https://www.irs.gov/pub/irs-prior/f1040sse--2021.pdf
[se22]: https://www.irs.gov/pub/irs-prior/f1040sse--2022.pdf
[ch50]: https://malegislature.gov/Laws/SessionLaws/Acts/2023/Chapter50
[tir24]: https://www.mass.gov/technical-information-release/tir-24-4-provisions-in-the-2023-tax-relief-legislation
