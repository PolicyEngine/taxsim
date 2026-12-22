# Oklahoma Form 511 · [#192](https://github.com/PolicyEngine/taxsim/issues/192)

I ran the five examples on the assigned base `62dd060` and upstream
`main` at `661d00a` and `76e6c50`. All three builds gave the same results.
[PR #272](https://github.com/PolicyEngine/taxsim/pull/272) had already
fixed the 2024 interest-only example in `d14d125`. The other four defects
reproduced. The [100 cases](../tests/cases/ok-fixes-192.csv) and
[expected results](../tests/expected/ok-fixes-192.csv) use TAXSIM's
continuous rates. Dollar amounts below are displayed to cents.

| New ID | Example | Main | Updated |
|---|---|---|---|
| 7 | 2024 dependent, age 25, $120,000 interest | `v35` 0, tax 5,511.50 | Same |
| 41 | 2017 dependent, age 20, $6,000 wages | `v34` 0, tax 123.50 | `v34` 6,350, tax 0 |
| 51 | 2021 single, age 20, $14,000 wages | EIC 6.97, tax 102.53 | EIC 56.82, tax 52.68 |
| 60 | 2024 single, age 20, $6,000 wages | EIC 22.95, tax −62.95 | EIC 0, tax −40.00 |
| 80, 84 | 2022 and 2023 dependent, $14,000 wages | Tax 174.87 | Tax 174.88 |

## Deductions

**IDs 1–29.** Schedule 511-D has the same line 2 rule throughout
[2018][d18]–[2025][d25]. Remove the sales or income tax on Schedule A
line 5a included in line 5e. The [2024 worksheet][d24] does not prescribe
an allocation order. As in [Utah](../src/45ut.for) for 2025,
[Virginia](../src/47va.for) for 2018 and [Colorado](../src/06co.for),
apply property taxes first. Subtract lines 5b and 5c from the allowed
total `c(215)`, with a zero floor. Respect any federal omission under
option 49. Before 2018 federal line 5 already excludes property (ID 28).

Both [Oklahoma routines](../src/37ok.for) now use the elected federal
amount. Reconstructing it from the state payment in 2018–21 missed
elected sales tax in ID 26. The [2025 federal worksheet][salt] raises
the $10,000 cap to $40,000, phases it down above $500,000 and halves
the threshold and limit for separate returns. In IDs 14–17, federal
limits of $40,000, $25,000, $10,000 and $15,500 yield Oklahoma items
of $17,000, $11,000, $16,000 and $15,500. Lines 3–11 cap ordinary items
at $17,000 and preserve deductible medical expenses and gifts. Both
`v35` and taxable income use that final deduction. In IDs 20–21 the
medical expense probe adds $6,050 above the cap.

**IDs 30–49.** Form 511 from [2007][f07] through [2017][f17] allows
dependent nonitemizers the full single deduction with no regular
exemption. Earlier formulas already work independently of the number of
personal exemptions. The 2007–17 amounts are $2,750, $3,250, [$4,250][f09],
$5,700, $5,800, $5,950, $6,100, $6,200, [$6,300][f15], [$6,300][f16]
and $6,350. A dependent who itemizes federally uses the Oklahoma items
even when they are smaller or zero.

## Earned income credit and rates

**IDs 50–76.** [2020][e20] and [2021][e21] line 16 use 5% of that year's
allowed federal EIC, prorated on Schedule 511-G when Oklahoma AGI is
lower. The credit is nonrefundable in both years. The [2021 childless
expansion](https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=17)
generally covers ages 19 and up. ID 51 owes $149.50 less 5% of $1,136.33
and $40 sales tax relief, or $52.68.

HB 2962 §2 amended [68 O.S. §2357.43][law] effective January 1, 2022.
[HB 2963 concerned corporate tax][bills].
[OAC 710:50-15-90][rule] makes the credit refundable from 2022 and
uses 2020 federal rules. Under [IRS Publication 596, rule 11][age],
the filer or either spouse on a joint return must be 25–64 if there is
no qualifying child. The shared
[age test](../src/eicage.for) checks each spouse separately and preserves
TAXSIM's convention when ages are missing. IDs 70–72 distinguish an
EIC child from an older dependent. IDs 74–76 check the frozen investment
limit and credit maximum.

**IDs 77–100.** The [Oklahoma Tax Commission schedules][rates] put the
single and separate breakpoints at $1,000, $2,500, $3,750, $4,900 and
$7,200 throughout 2022–25. Moving $1 from 2.75% to 3.75% adds one cent
above $4,900 for whole-dollar taxable incomes. The joint and head of
household thresholds are $2,000, $5,000, $7,500, $9,800 and $12,200,
with the last rising to $14,400 in 2024. All 240 checks of taxable
income, tax before credits and bracket rate passed at each threshold
and $1 on either side across four years and four statuses.

## Existing snapshot audit

All 29 changed rows are Oklahoma returns. Tables show old → new.
Row numbers count data records. No other fields changed.

### [ok-dependent-standard-deduction.csv](../tests/expected/ok-dependent-standard-deduction.csv) · 17 rows

IDs equal row numbers. IDs 26, 30 and 32 use the 2021 federal EIC.
For 26 and 30, zero tax before credits prevents the larger nonrefundable
credit from changing net tax. IDs 39 and 47 are dependents affected
only by the breakpoint. The remaining 12 are the age-20 controls from
[#172](https://github.com/PolicyEngine/taxsim/pull/172). They retain
$40 sales tax relief. IDs 40 and 48 also gain one cent of gross tax.

| IDs | EIC `v39` | Credits `v40` | `staxbc` | `siitax` | `srate` (%) |
|---|---|---|---|---|---|
| 26 | 22.95 → 45.90 | 62.95 → 85.90 | — | — | — |
| 30 | 11.48 → 22.95 | 51.48 → 62.95 | — | — | — |
| 32 | 6.97 → 56.82 | 46.97 → 96.82 | — | 102.53 → 52.68 | 4.38 → 4.77 |
| 39, 47 | — | — | 174.87 → 174.88 | 174.87 → 174.88 | — |
| 34, 42, 50, 58 | 22.95 → 0 | 62.95 → 40 | — | −62.95 → −40 | −0.38 → 0 |
| 38, 46, 54, 62 | 11.48 → 0 | 51.48 → 40 | — | −51.48 → −40 | −0.38 → 0 |
| 40, 48 | 6.97 → 0 | 46.97 → 40 | 132.87 → 132.88 | 85.89 → 92.88 | 4.13 → 3.75 |
| 56, 64 | 6.97 → 0 | 46.97 → 40 | — | 85.90 → 92.88 | 4.13 → 3.75 |

### [dep-filers-nm-nc-nd-ok.csv](../tests/expected/dep-filers-nm-nc-nd-ok.csv) · 6 rows

The 2022 row crosses $4,900. The other five gain their year's single
deduction. The pension exclusions are unchanged.

| Row / ID | Year | `v34` | `v36` | `staxbc` and `siitax` |
|---|---|---|---|---|
| 58 / 3707 | 2022 | — | — | 222.37 → 222.38 |
| 66 / 3708 | 2007 | 0 → 2,750 | 40,000 → 37,250 | 2,202.75 → 2,030.88 |
| 67 / 3709 | 2007 | 0 → 2,750 | 50,001 → 47,251 | 2,827.81 → 2,655.94 |
| 70 / 3712 | 2008 | 0 → 3,250 | 52,500 → 49,250 | 2,721.20 → 2,537.58 |
| 71 / 3713 | 2009 | 0 → 4,250 | 95,007.58 → 95,751 | 4,993.42 → 5,034.31 |
| 72 / 3714 | 2010 | 0 → 5,700 | 90,001 → 84,301 | 4,718.06 → 4,404.56 |

For 3713, forcing both elections confirmed the standard deduction wins
on combined tax ($25,158.59 versus $25,315.54 itemized). Federal `v13`
rises 0 → 5,700, `v17` and `v35` fall 4,993.42 → 0, and `v18` falls
95,007.58 → 94,301. Federal `fiitax`, `v19` and `v28` fall 20,322.12 →
20,124.28. The rates `frate` and `srate` change from 26.54% and 5.21%
to 28% and 5.50% as the state deduction stops feeding into federal items.

### Other snapshots · 6 rows

| File | Row / ID | Changed fields and cause |
|---|---|---|
| [fed-dep-ctc](../tests/expected/fed-dep-ctc.csv) | 61 / 61 | 5% of the unrounded 2021 one-child federal credit. `v39` and `v40` 14.05 → 17.26, `siitax` 1,479.95 → 1,476.74. |
| [ok-dependent-itemize](../tests/expected/ok-dependent-itemize.csv) | 7 / 7 | 2022 breakpoint. `staxbc`, `siitax` and federal `v17` 108.49 → 108.50, `v18` 5,891.51 → 5,891.50. |
| [state-medical-floor](../tests/expected/state-medical-floor.csv) | 33 / 3723 | 2023 breakpoint. `staxbc` and `siitax` 4,898.74 → 4,898.75. |
| [state-medical-floor](../tests/expected/state-medical-floor.csv) | 34 / 3724 | `v35` 21,000 → 17,000. Tax already used the capped sum of $16,000 mortgage interest and $5,000 property tax. |
| [state-property-credits-projected](../tests/expected/state-property-credits-projected.csv) | 21 / 21 | Age 70, zero wages. Removing the EIC from the marginal wage calculation changes only `srate` 0.65% → 1.03%. |
| [state-property-credits-standard-pass](../tests/expected/state-property-credits-standard-pass.csv) | 41 / 3701 | Age 72. `v39` 22.27 → 0, `v40` 262.27 → 240, `siitax` −254.90 → −232.62, `srate` 1.13% → 0.75%. Property and sales relief stay at $200 and $40. |

## Verification and scope

The normal build and snapshot suite, uninitialized-variable and row-order
checks, bounds build with input checks, and 15 split tests passed. The
eight convergence warnings on the uninitialized-variable grid matched
the base build exactly. No added Fortran line exceeds 72 columns.

Two separate 2022–25 EIC issues remain outside the age change. The
existing calculation uses `c(37)`, which includes `nonprop`, and omits
[Schedule 511-G][prorate] proration for lower Oklahoma AGI. Both builds
give a 25-year-old single filer in 2024 a $22.95 credit with either
$6,000 of `nonprop` alone or $6,000 wages plus a $1,000 excluded pension.

[d18]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2018/511-Pkt-2018.pdf#page=36
[d24]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2024/511-Pkt-2024.pdf#page=46
[d25]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2025/511-Pkt-2025.pdf#page=46
[salt]: https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf#page=7
[f07]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2007/511-Pkt-2007.pdf#page=8
[f09]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2009/511-Pkt-2009.pdf#page=8
[f15]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2015/511-Pkt-2015.pdf#page=8
[f16]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2016/511-Pkt-2016.pdf#page=8
[f17]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2017/511-Pkt-2017.pdf#page=7
[e20]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2020/511-Pkt-2020.pdf#page=11
[e21]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2021/511-Pkt-2021.pdf#page=11
[law]: https://www.oscn.net/applications/oscn/DeliverDocument.asp?CiteID=407197
[bills]: https://oklahoma.gov/governor/newsroom/newsroom/2021/may/governor-stitt-signs-legislation-cutting-income-taxes-and-increa.html
[rule]: https://oklahoma.gov/content/dam/ok/en/tax/documents/resources/rules-and-policies/agency-rules/Chapter50-2022.pdf#page=74
[age]: https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=16
[rates]: https://oklahoma.gov/tax/individuals/pay-taxes.html
[prorate]: https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2024/511-Pkt-2024.pdf#page=48
