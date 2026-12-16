# Maine pension subtraction, exemptions and credits

These checks use full-year residents. A dependent filer (`mstat=8`)
is a single filer with no personal exemption in `d(7)` and a positive
dependent flag in `d(105)`. The line numbers below refer to `src/20me.for`
at `9bb9f60`. The IDs refer to `me-standard-deduction.csv`.

## When the taxpayer count matters

| Year and original lines | Rule and check |
|---|---|
| 1981, 145 | [PL 1981 c. 463, C §2](https://lldc.mainelegislature.org/Open/Laws/1981/1981_PL_c463.pdf#page=30) adds back the federal interest and dividend exclusion but preserves up to $100 of dividends per individual. IDs 188–189 each have $20,000 wages + $500 dividends − $100 = $20,400 Maine AGI. |
| 1987, 559 | [PL 1987 c. 504 §§11–12, 15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=5) grants $9 per allowable exemption, limited to tax due. A dependent cannot check [federal Form 1040 box 6a](https://www.irs.gov/pub/irs-prior/f1040--1987.pdf). Maine allows separate age and blindness exemptions. Keep $0/$9 at age 40 and $9/$18 at age 66 for dependent/single (IDs 190–193). |
| 1997–2012, 383 | Maine's modeled low-income credit for taxable income up to $2,000 excludes people claimed as dependents under [PL 1997 c. 557, E §1(2)](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c557.pdf#page=9). Thus $1,900 taxable on `me-dependent-pension` ID 3 incurs $38. See the [credit window and exceptions](me-round-2.md#low-income-credit). |
| 2018–25, 418, 842 | [36 M.R.S. §5219-SS](https://legislature.maine.gov/statutes/36/title36sec5219-SS.html) requires federal child or other dependent credit eligibility. [IRC §152(b)(1)](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/pdf/USCODE-2024-title26-subtitleA-chap1-subchapB-partV-sec152.pdf) leaves an actual dependent with no dependents of their own. The credit is zero before phaseout, even if the input supplies a child. IDs 194–199 pair each such input with an adult whom TAXSIM classifies as head of household. The adult amounts are $300 in 2021 and 2024 and [$610 for a five-year-old in 2025][instructions]. |
| 2021–22, 607, 610, 947 | [PL 2021 c. 635, L §3](https://lldc.mainelegislature.org/Open/Laws/2021/2021_PL_c635.pdf#page=91) excludes anyone claimable as a dependent for 2021 from the $850 payment in 2022. IDs 200–203 cover both timing options. Keep the existing eligibility check. |
| 2025, 959 | [PL 2025 c. 650, T §1](https://lldc.mainelegislature.org/Open/Laws/2025/2025_PL_c650.pdf#page=84) applies the same restriction to the $300 payment in 2026 based on 2025 returns. IDs 204–205 use option 27 to report it in 2025. Joint payments remain with [#237](https://github.com/PolicyEngine/taxsim/issues/237). |

The 1987 comparison isolates the credit. [PL 1987 c. 772 §37](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c772.pdf#page=10)
also allows an additional age exemption when computing taxable income.
The model still uses the federal count for `v33`, omitting this $1,000
on IDs 192–193. The pre-1989 exemption calculation is unchanged.

## Pension worksheet

The fixtures assume eligible periodic nonmilitary pensions. For each
recipient, subtract the smaller of taxable pension payments and the annual
limit less total Social Security and railroad retirement benefits, with a
floor of zero. Dependency does not disqualify a recipient. The model
estimates the allocation between spouses from aggregate inputs.

| Years | Limit per recipient | Authority |
|---|---:|---|
| Through 1999 | $0 | [PL 1999 c. 731, S §§3–4](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c731.pdf#page=71) starts the subtraction in 2000. |
| 2000–13 | $6,000 | [§5122(2)(M)][law] covers eligible employer plans. |
| 2014–21 | $10,000 | [§5122(2)(M-1), (M-2)][law] also cover eligible IRAs. |
| 2022, 2023 | $25,000, $30,000 | [§5122(2)(M-2)(2)(d)][law] |
| 2024, 2025 | $45,864, $48,216 | The maximum annual Social Security benefit at full retirement age under [§5122(2)(M-2)][law]. See line P2 of [2024 Schedule 1S](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form%201040ME_Sch%201S_ff.pdf#page=2) and [2025 Schedule 1S][worksheet]. |

The base revision already includes [#225](https://github.com/PolicyEngine/taxsim/pull/225),
which guards the pension table before 2000 and counts one person on a
dependent's return when allocating Social Security. In 2018, for example,
$6,000 of Social Security leaves $4,000 of pension relief on $9,000.
The [dependent deduction](me-deductions.md) of $2,650 leaves $2,350
taxable, giving $136.30 at 5.8%.

### 2025 phaseout, lines 745–747

[§5122(2)(M-3)][law] phases out the nonmilitary amount computed under
M-2. [§5403(11)](https://legislature.maine.gov/statutes/36/title36sec5403.html)
uses the chained CPI for the 12 months ending in June of the preceding
year divided by the same series ending in June 2024. For 2025 both
periods end in June 2024, so the factor is 1.

[Schedule 1S, page 2][worksheet] starts the reduction at $125,000 of
federal AGI for single and separate filers, $187,500 for heads of
household and $250,000 for joint filers and qualifying surviving spouses.
Divide the excess by $50,000 for married separate returns or $100,000 for
everyone else, keeping the fraction between zero and one.

IDs 206 and 207 both have $60,000 − $48,216 = $11,784 of Maine AGI
(`v32`). Main used $40,713.60 on the dependent. Both get $15,000 +
$2,000 for age (`v34`), leaving zero taxable. ID 208, single at $160,000,
keeps 65% of the subtraction, leaving $128,659.60. ID 211, separate at
the same income, keeps 30%, leaving $145,535.20.

For separate filers aged 66, [Form 1040ME lines 17–18][instructions]
give $15,000 + $1,600 = $16,600 before phaseout (`v34`), down from
$17,000 on main. Reduce it by the share of the $75,000 interval above
$100,000 of Maine AGI, capped at 100%. Subtract the resulting deduction
and the $5,150 exemption to get `v36`. In the table, each pair gives
**main → patched**, followed by an independent check using Maine's
[printed schedule, page 12](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_gen_instr_w_cover_pg.pdf#page=12).
Calculations retain cents and round only the displayed results.

| ID | Pension | Phaseout | v32 (patched agrees with law) | v36 | Law v36 | siitax | Law tax |
|---|---:|---:|---:|---:|---:|---:|---:|
| 209 | 125,000 | 0% | 76,784 → 76,784 | 54,634 → 55,034 | 55,034 | 3,433.20 → 3,459.80 | 3,459.80 |
| 210 | 150,000 | 50% | 113,838 → 125,892 | 94,824.73 → 109,872.87 | 109,872.76 | 6,271.38 → 7,347.24 | 7,347.23 |
| 211 | 160,000 | 70% | 128,659.60 → 145,535.20 | 113,005.89 → 133,863.77 | 133,863.66 | 7,571.33 → 9,062.58 | 9,062.58 |
| 212 | 175,000 | 100% | 150,892 → 175,000 | 140,277.63 → 169,850 | 169,850 | 9,521.26 → 11,635.60 | 11,635.60 |
| 213 | 200,000 | 100% | 187,946 → 200,000 | 182,796 → 194,850 | 194,850 | 12,561.33 → 13,423.10 | 13,423.10 |

The schedule gives $1,554 + 6.75% of the excess over $26,800 on ID 209
and $4,028 + 7.15% of the excess over $63,450 on IDs 210–213. The
remaining difference of one cent in tax on ID 210 comes from the
modeled deduction threshold of $83,850 × 1.1926 = $99,999.51 on
IDs 210–211. The rate calculation now uses the printed bases and bounds.

## Elderly or disabled credit

[PL 1977 c. 686 §11](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c686.pdf#page=7)
established a nonrefundable credit equal to 20% of the federal credit
starting in 1978. [PL 1987 c. 504 §32](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=7)
and [PL 1999 c. 521, B §7](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
kept that limit. For historical compatibility this patch corrects
refundability only in 1989–2015. Earlier returns retain the existing
calculation. [PL 2015 c. 267, DD §§25, 34](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
repealed the credit starting in 2016.

Maine uses TAXSIM's federal `c(54)` as the credit base. In `law87` this
is the tentative amount. The separate federal liability limit on
[Schedule R, lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2015.pdf#page=2)
can make the allowed federal amount smaller. This patch applies the
Maine liability limit without changing the federal calculation.

In `me-elderly-credit` ID 7, $8,000 − $1,050 − $1,550 = $5,400,
so 6.5% of $200 leaves just $13 of tax available for the credit.
In IDs 216–217 of `me-standard-deduction`, the 2016 refund comes from
[Schedule PTFC/STFC](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=14).
The property credit is ($978 − 6% × $15,100) × 50% = $36, and the
[single-filer sales credit](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=16)
is $100. For 2016 only, the credit uses the saved home tax directly on
both trials and adds back losses included in AGI. [#269](https://github.com/PolicyEngine/taxsim/pull/269)
covers the general treatment of property tax on the federal standard trial.

[law]: https://legislature.maine.gov/statutes/36/title36sec5122.html
[worksheet]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_1s_fillable.pdf#page=2
[instructions]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_gen_instr_w_cover_pg.pdf#page=5
