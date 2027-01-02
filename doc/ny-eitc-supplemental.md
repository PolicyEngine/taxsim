# New York’s 2021 earned income credit and supplemental payment

[Issue #262](https://github.com/PolicyEngine/taxsim/issues/262) changes the 2021 investment test and the earned income portion of the supplemental payment. On the $8,000 single return, the allowed state credit is $162.90. Its supplement is **$40.73**.

## Investment limit

[Tax Law §607(a)](https://www.nysenate.gov/legislation/laws/TAX/607) freezes federal amendments after March 1, 2020 for taxable years beginning before 2022. [IT-215-I, line 2](https://www.tax.ny.gov/pdf/2021/inc/it215i_2021.pdf#page=1) retains the [pre-ARP $3,650 limit](https://www.irs.gov/pub/irs-drop/rp-20-45.pdf#page=10). [ARP §9624](https://www.irs.gov/pub/irs-drop/rp-21-23.pdf#page=2) raised the 2021 federal limit to $10,000. Both tests allow equality.

Only 2021 needs a separate NY ceiling. [nytax77](../src/33ny77.for) uses the federal EIC through 2019 and the federal test in [2020](https://www.tax.ny.gov/pdf/2020/inc/it215i_2020.pdf#page=1) ($3,650). From [2022](https://www.tax.ny.gov/forms/html-instructions/2022/it/it215i-2022.htm) ($10,300), [nytax22](../src/33ny.for) uses the federal EIC again. See the [federal limits](federal-eitc.md).

[IRC §32(i)(1)–(2)](https://www.govinfo.gov/content/pkg/USCODE-2021-title26/html/USCODE-2021-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.htm) and [IRS Publication 596, Worksheet 1](https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=7) cover taxable and exempt interest, dividends, net capital gain, net nonbusiness rents and royalties, and net passive income without duplication.

* [taxsim.for](../src/taxsim.for) maps dividends to `d(12)` and interest to `d(14)`. [eicdiv](../src/misc.for) removes the CSV reader’s $0.001 marker unless the input is PUF. CSV has no separate field for exempt interest or IT-558 A-014 adjustments.
* [law87](../src/law87.for) includes both `otherprop` (79) and `scorp` (213) in Schedule E, `c(8)`. NBER’s [test page](https://taxsim.nber.org/taxsimtest/) calls `scorp` passive. This fix follows [TAXSIM35 inputs 19 and 31](https://taxsim.nber.org/taxsim35/) and the repo’s [Indiana worksheet](older-dependents.md). Passive S-corp profits enter through `otherprop`. Active `scorp` gains and losses affect AGI but neither increase nor offset investment income. The four active business and professional slots (211, 212, 214, 215) also stay out.
* NY combines the available passive property inputs (74–79 and allowed rent in `c(151)`). CSV pools rents, royalties and passive income in `otherprop`, so separate category losses cannot be identified within it. Option 89 leaves active businesses outside this total. Option 86 supplies a replacement Schedule E total. Net property and capital gain each have a zero floor. For offsetting gains, `ny215sum` preserves input precision before the strict comparison with tolerance `64d0*spacing(3650d0)`.
* Federal `eiccount` stores `c(179)` with positive net Schedule E, including active `scorp` once ([#161](https://github.com/PolicyEngine/taxsim/issues/161)). `c(237)` measures portfolio income before dividends and gains for investment interest. NY uses its own test for both the continuous credit and [#506’s](https://github.com/PolicyEngine/taxsim/issues/506) Option 88 childless worksheet. Only the NY 2021 call skips the federal investment check, which could otherwise reject large active profits. Federal calculations are unchanged.

## Payment

[Tax Law §606(d)(1), (8)](https://www.nysenate.gov/legislation/laws/TAX/606) and [S.8009-C / A.9009-C, Part NN §2, p. 88](https://legislation.nysenate.gov/pdf/bills/2021/s8009c#page=88) give timely resident filers, including valid extensions, 25% of the allowed state EIC. TAXSIM assumes timely filing and residence. [IT-215 lines 12–16](https://www.tax.ny.gov/pdf/2021/inc/it215_2021_fill_in.pdf#page=1) reduce the tentative credit by the household credit used. Residents carry line 16 to [IT-201 line 65](https://www.tax.ny.gov/pdf/2021/inc/it215i_2021.pdf#page=3). The city credit is separate. Part NN §3 pays the same 25% on the enhanced credit for noncustodial parents (§606(d-1)). TAXSIM has neither that credit nor its payment, because the input has no support orders.

[DTF’s summary](https://www.tax.ny.gov/legal/2022/pit-corp-changes.htm) confirms the $100 state EIC threshold. TAXSIM uses the allowed `earncr` (`v39`) in cents, then tests the $25 payment minimum independently of the Empire State child payment. A $99.99 EIC pays zero. A $100 EIC pays $25. Round the quarter-credit to cents, half up. This keeps the $40.725 tie intact even when the dividend marker produces a subcent household offset. The underlying EIC remains unrounded.

[DTF mailed checks in October 2022](https://www.tax.ny.gov/press/rel/2022/addchildcredit101122.htm). By default (Option 27 = 0) both supplements count in 2022, when they were paid. `priorrebate` works out the 2021 return of the same household, a year younger, with this return's income. Where the input only counts dependents, their number stays the same. Option 27 = 1 [books them](salt-rebates.md) on the 2021 return instead. Mode 2 suppresses payments. Option 30 retains its comparison-mode suppression. Option 87 supplies self-employment tax and Option 88 selects worksheet rules. Neither selects the payment year.

## Snapshot audit

The table records the earlier EIC change. See the [child payment audit](ga-ny-248-193.md#existing-snapshot-changes) for the revised totals on IDs 2 and 3.

The full run against the existing snapshots at `06bdb6e` changed only the following three rows in [ny-2021-rebate-v40.csv](../tests/expected/ny-2021-rebate-v40.csv) ([inputs](../tests/cases/ny-2021-rebate-v40.csv)). All amounts are dollars except `srate` (percent). The state EIC itself was unchanged. The total rebate includes the existing child payment, whose percentage calculation is tracked separately in [#193](https://github.com/PolicyEngine/taxsim/issues/193).

| ID | State EIC × 25% | Child payment | srebate before → after | v40 before → after | siitax before → after | srate before → after |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 162.90 × 25% = 40.73 | 0 | 306.00 → 40.73 | 468.90 → 203.63 | −468.90 → −203.63 | 0.18 → 4.00 |
| 2 | 1,673.67 × 25% = 418.42 | 660 | 2,129.73 → 1,078.42 | 4,553.40 → 3,502.09 | −4,281.40 → −3,230.09 | 15.58 → −99.00 |
| 3 | 1,100.39 × 25% = 275.10 | 990 | 1,907.00 → 1,265.10 | 3,997.39 → 3,355.49 | −3,140.39 → −2,498.49 | 16.08 → 10.82 |

1. At $8,000 the NY childless credit has reached its maximum. The cent trial leaves the check unchanged and incurs 4% state tax.
2. At $20,000 the household offset is $90. One more cent reduces it to $80. The state EIC rises by about $10 and the payment rises by $2.50. The resulting rate hits TAXSIM’s −99% display floor.
3. At $40,000 there is no household offset. The payment stays at $275.10 on the cent trial. The rate reflects 4.5% tax plus 30% of the 21.06% EIC phaseout.

All 36 rows in [payments-2020-returns-eic.csv](../tests/expected/payments-2020-returns-eic.csv) were byte-identical. They cover California, Maryland and New Mexico. The existing Option 88 worksheet snapshots were unchanged.

## New regression cases

[Inputs](../tests/cases/ny-eitc-supplemental.csv) · [Expected outputs](../tests/expected/ny-eitc-supplemental.csv)

| IDs | Checks |
|---|---|
| 1–11, 65–68 | Exact $3,650, one cent over, mixed income, separate loss floors and offsetting gains of $524,288.04 and −$520,638.04 |
| 12–22 | Both spouses’ business and professional profits, active S-corp gains and losses, passive profits and a $12,000 active profit above the federal ceiling |
| 29–31 | Options 86 and 89 |
| 32–47 | Zero to three children, both calculation modes, with and without a household offset. Children under four isolate the earned income payment |
| 48–53 | Payment minimum with and without a child payment, NY investment and age disqualifications |
| 54–64 | Options 27, 30 and 87 and adjacent-year controls |
| 69–70 | Option 88 recomputes $8,000 NY income under #506. Federal EIC is zero and the NY supplement is $40.73 |

## Local verification

The build, all 32,197 snapshot rows, unset-variable and row-order checks, and bounds-checked input suite passed. A separate 4,200-row mixed-income check compared eligibility and payments against decimal calculations and federal fields against the original executable. Another 48 boundary cases passed in each of the CSV build and a temporary build simulating PUF inputs with `ispuf` set and no dividend marker.
