# State investment interest [#391](https://github.com/PolicyEngine/taxsim/issues/391)

The [regression cases](../tests/cases/state-investment-interest-391.csv)
step gross interest (`mtr=57`) by the amount in option 52. The first three
steps are $10,000 with no investment income.

| ID | Return | Original `srate` | Revised `srate` |
|---|---|---:|---:|
| 1 | Alabama 2017 | 0.00% | 0.00% |
| 2 | Wisconsin 2017 | −5.00% | 0.00% |
| 3 | Delaware 2024 | −6.60% | 0.00% |

Alabama already denied the deduction on this branch. Without a state
tax change the federal deduction for state tax also stays fixed, so
`frate` is zero and there is no −0.06% feedback. With $10,000 of long-term
gain (101), Alabama allows the full step. At 5% state and 25% federal,
the two deductions give −5% / (1 − 0.05 × 0.25) = −5.06%.

## Federal amounts

[Form 4952 lines 4–8](https://www.irs.gov/pub/irs-prior/f4952--2024.pdf)
limit interest to net investment income. TAXSIM assumes no election to
include preferential gains or dividends. [Section 163(d) and effective dates](https://www.govinfo.gov/content/pkg/USCODE-2011-title26/html/USCODE-2011-title26-subtitleA-chap1-subchapB-partVI-sec163.htm)
put the first limit in 1972, the $10,000 allowance in 1976 and the transition
in 1987–90. For a single filer without investment income, cases 813–815
apply 2024 Delaware law to a $40,000 step. The 1971, 1972 and 1976 federal
deductions are $40,000, $32,500 and $10,000.

[NLaw](../src/nlaw.for) saves the allowed amount in `c(236)` for every
federal year, after removing mortgage interest and before restoring the
option 49 input. Option 79 changes the state law year. Federal totals
`c(30)` and `c(24)` already include the allowance. [IRC §68(c)(2)](https://www.govinfo.gov/content/pkg/USCODE-2017-title26/pdf/USCODE-2017-title26-subtitleA-chap1-subchapB-partI-sec68.pdf#page=2)
protects only the deductible amount from the overall limitation.

## State audit

* **Alabama** — [Rule 810-3-15-.03](https://admincode.legislature.state.al.us/api/rule/810-3-15-.03#page=1)
  allows all interest through 1987 and adopts §163 in 1988. Option 49 now
  suppresses item 57 in every period. Preserve the federal amount through
  2005. [2006](https://www.revenue.alabama.gov/wp-content/uploads/2021/10/06f40nr.pdf#page=6)
  is the earliest Form 4952A verified here. Like [2017](https://www.revenue.alabama.gov/wp-content/uploads/2021/10/17f4952ablk.pdf)
  and [2025](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f4952ablk.pdf),
  lines 4 and 6 include net capital gain and exclude qualified dividends.
  Case 102 allows $4,000 after netting a $2,000 short-term loss.
* **Delaware** — [§1109](https://delcode.delaware.gov/title30/c011/sc02/index.html#1109)
  and [Form 200-01 line 43](https://revenuefiles.delaware.gov/docs/TY16_booklet_res.pdf)
  use federal items. Through 2018 they flow through `c(30)`. Protect
  allowed interest from the 1991–2017 80% limit (818). Both reconstructed
  schedules use federal Form 4952 on [2019](https://revenuefiles.delaware.gov/2019/TY19_PIT-RSAe.pdf)
  and [2024 PIT-RSA line 9](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT-RSA_2024-01_PaperInteractive.pdf).
  In 808, $4,000 × 6.6% saves $264, or −2.64%.
* **Wisconsin** — Use deductible interest for the [1981–85 minimum tax preference](https://www.revenue.wi.gov/WisconsinTaxBulletin/40-01-85-WTB.pdf#page=13).
  Ordinary portfolio debt also faces a [$1,200 ceiling](https://www.revenue.wi.gov/WisconsinTaxBulletin/047tr.pdf#page=3)
  ($600 separate) in [1986–92](https://www.revenue.wi.gov/WisconsinTaxBulletin/52-08-87-WTB.pdf#page=9),
  [repealed in 1993](https://www.revenue.wi.gov/WisconsinTaxBulletin/073lawa.pdf#page=10).
  Under §71.07(5), [2017 instructions p. 31](https://www.revenue.wi.gov/TaxForms2017through2019/2017-Form1-Inst.pdf#page=31)
  and [2024 Schedule 1 line 2](https://www.revenue.wi.gov/TaxForms2024/2024-Form1.pdf#page=4)
  use federal Schedule A interest. Both routines now credit $200 on $4,000
  of additional eligible interest above standard (5007, 5011).
* **Iowa** — Already limited through federal items and [rule 701–41](https://www.legis.iowa.gov/docs/iac/chapter/10-25-2017.701.41.pdf#page=5),
  then [2018](https://revenue.iowa.gov/media/2228/download?inline=#page=53)
  and [2022 Schedule A line 12](https://revenue.iowa.gov/media/2679/download?inline=).
  [From 2023](https://revenue.iowa.gov/sites/default/files/2024-04/2023%20Expanded%20Instructions_032924.pdf#page=3)
  Iowa starts with federal taxable income.
* **Kentucky** — The [1985 exclusion](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=100)
  under [Kentucky's 1981 Code reference](https://apps.legislature.ky.gov/Record/86RS/bills/hb894.htm)
  separately nets deductible interest. [Schedule A line 14](https://revenue.ky.gov/Forms/740%202017%20Kentucky%20Individual%20Income%20Tax%20Form%20Packet%20for%20Full%20Year%20Resident.pdf#page=64)
  used Form 4952 through 2017. Kentucky [removed the deduction for 2018 alone](https://apps.legislature.ky.gov/AgencyReports/IJC/AR/OSBD/TEA/2020%20to%202022.pdf#page=104).
  Restore it in both routines from [2019 line 4](https://revenue.ky.gov/Forms/2019%20PKG%20K_FINAL%20revised%201-28-2020.pdf#page=53).
* **Minnesota** — [#149](https://github.com/PolicyEngine/taxsim/pull/149)
  landed on `origin/main` at `abb362bc`. The 2013–17 reconstruction already
  carries `c(30)`. Use only allowed interest in the [2011–12](https://www.revisor.mn.gov/statutes/2012/cite/290.01#stat.290.01.19a),
  [2013–17](https://www.revisor.mn.gov/statutes/2017/cite/290.0131#stat.290.0131.12)
  and [later](https://www.revisor.mn.gov/statutes/cite/290.0122) limits.
  Include it in [minimum tax from 2001](https://www.revisor.mn.gov/statutes/2001/cite/290.091).
  [M1MT line 10](https://www.revenue.state.mn.us/sites/default/files/2025-07/m1mt-24.pdf)
  takes [M1SA line 13](https://www.revenue.state.mn.us/sites/default/files/2024-12/m1sa-24.pdf).
* **Missouri** — [MO-A Part 2](https://dor.mo.gov/forms/MO-A_2009.pdf)
  starts with allowed federal items. [12 CSR 10-2.160](https://www.sos.mo.gov/CMSImages/AdRules/csr/previous/12csr/12csr0524/12c10-2.pdf#page=44)
  excludes investment interest from the state-tax proration denominator.
  The pre-2013 branch lacks the general federal itemized base, so carry
  `c(236)` separately after the reduction. Other missing items remain outside
  this fix. The [later branch](https://dor.mo.gov/forms/MO-1040%20Instructions_2024.pdf#page=28)
  already includes interest once in `c(30)`.
* **North Carolina** — [Former §105-147(5)](https://www.ncleg.gov/EnactedLegislation/SessionLaws/PDF/1977-1978/SL1977-657.pdf#page=3)
  allows gross interest on taxable property through 1988. Apply option 49
  there too. [1989–2011](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1989-1990/SL1989-728.html)
  and [2012–13](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2011-2012/SL2012-79.html)
  include federal items. [From 2014](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2013-2014/SL2013-316.html)
  the [state list](https://www.ncdor.gov/documents/files/2018-d-401-individual-income-tax-instructions/open#page=18)
  excludes investment interest.
* **Oregon** — Already correct. [Through 2017](https://www.oregon.gov/obtp/Documents/Oregon%20Pub%2017%20-%202017%20Tax%20Year.pdf#page=88)
  federal items include the allowance outside proration. From 2018
  [OR-A line 16](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-a-inst_101-007-1_2024.pdf#page=4)
  uses Form 4952 directly.
* **Utah** — [TC-40 line 8](https://files.tax.utah.gov/tax/esu/income-state/state2005/tc-40.pdf)
  and the [taxpayer credit base](https://files.tax.utah.gov/tax/forms/2024/tc-40.pdf)
  already use federal deductions. Remove interest from the 1993–2007
  proration denominator, consistent with the [line 14 worksheet](https://files.tax.utah.gov/tax/forms/2017/tc-40inst.pdf#page=11).
* **Virginia** — Earlier returns use federal totals. [2019–21](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2021/schedule-2021.pdf#page=2)
  must protect only the allowed interest. Include it from 2022 on
  [Schedule A line 9 and worksheet line 2](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2024/schedule-2024.pdf)
  under the [federal definitions](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2024-schedule-a-instructions.pdf).

## Snapshot audit

Compared with `3061aa6c`, all 918 existing CSV batches (34,827 rows)
produced byte-identical output and diagnostics. No existing snapshot
changed. Of 101 new rows, 48 differ from the original binary, only in
`srate` and/or `frate`. The latter can change when the federal return
deducts a different state tax payment.

The build, snapshot suite, uninitialized-variable check, bounds input
checks and 77 Python tests passed. The bounds build also matched the new
snapshot. Additional probes across all 11 states gave zero marginal rates
with option 49 set to 57 in 1977–2025 and with no investment income in
1991–2025. With $4,000 of net gain as the only investment income, Alabama
allowed $4,000 on both a $4,000 step and a $10,000 step in 2006–25.
