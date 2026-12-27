# State tax corrections for [issue #249](https://github.com/PolicyEngine/taxsim/issues/249)

The [regression inputs](../tests/cases/state-249-nj-wi-nm-ny.csv) and
[expected results](../tests/expected/state-249-nj-wi-nm-ny.csv) cover the
reported returns, filing thresholds, adjacent years and calculation modes.
IDs in the snapshot audits refer to the existing fixtures. Ranges are inclusive.

The assigned branch started at `origin/main` (`3c6d3ad2`). On that build,
`wi-2020-ui-eitc` ID 1984 gave **$0 tentative elderly credit** and
**$297.50 federal tax** with verbose output. At age 40 the filer has wages
and no qualifying disability income under [1984 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1984.pdf).
The existing `check_elderly_thresholds` checks both values. Case 1984
retains the original return. No change to the federal calculator was needed.

## New Jersey

### The two tenant benefits, 1985–89

[P.L. 1985 c.304 §§3–6, 8, 11, 13 and 15–16](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=5)
treats the residential deduction or refund separately from the refundable
tenant credit. Section 15 allows $65 per home, increased to $100 for
qualifying tenants. See the [1989 Division of Taxation report, p. 66](https://dspace.njstatelib.org/server/api/core/bitstreams/f366e6aa-9580-46da-ac07-b696b4c842de/content#page=80).
The increase covers tenants aged 65 or older, permanently and totally
disabled tenants and certain surviving spouses widowed at age 55 or older.
The CSV supplies ages but cannot establish disability or a deceased
spouse's eligibility. The calculator uses the existing senior indicator.
A positive rent payment represents full-year occupancy unless property
tax is also reported. Without dates, mixed claims use equal periods
renting and owning. Spouses filing separately share the home equally.

* At or below the filing threshold, the residential refund is $35 for a
  tenant or $65 for an owner. For variant 49 (3101) the two tenant
  components are $17.50 + $32.50, giving **−$50**. Single and joint filers
  receive $100, or $135 if eligible for the increase (3106–3109).
* Above the threshold, full-year owners deduct the greater of actual
  property taxes and $3,250, $2,600 or $1,857. Tenants use 18% of rent
  and floors of $1,750, $1,400 or $1,000. The taxable income bands end at
  $20,000 and $50,000. Mixed claims use only actual taxes plus 18% of rent.
  Apply the deduction before taxing any remaining income. Refund only
  2% of the excess below zero. Add the tenant credit in either case.
* For variant 47 with $500 home tax (3102), the separate floor is
  $3,250 ÷ 2 = $1,625. It absorbs $501 of taxable income. The remaining
  $1,124 yields **$22.48** and regular tax is zero. The baseline already
  did this after [#269](https://github.com/PolicyEngine/taxsim/pull/269).
  Cases 3103–3105 check the tenant, no housing payments and positive
  income left after the owner's deduction.
* [P.L. 1990 c.61 §§4, 19–20](https://dspace.njstatelib.org/server/api/core/bitstreams/382d8689-cd75-4cc8-b642-9c20440a13c0/content#page=677)
  repealed both provisions for claims from January 1991. The [Division's
  1990 report](https://dspace.njstatelib.org/server/api/core/bitstreams/3ff8703e-ac25-4e32-99d7-4cedd8887cfc/content#page=9)
  identifies 1990 as the first affected income year. Cases 3110–3114
  run through the transition. In 1990 the rebate alone is
  (18% × $2,400 − 5% × $1,500) ÷ 2 = $178.50.

### Filing threshold and the later property credit

[N.J.S.A. 54A:2-4 and 54A:8-3.1](https://pub.njleg.state.nj.us/Bills/9899/AL99/260_.HTM)
exclude income through these limits. The earlier homestead rebate is a
separate payment.

| Years | Single | Joint or head of household | Married filing separately |
|---|---:|---:|---:|
| 1985–93 | $3,000 | $3,000 | $1,500 |
| 1994–98 | $7,500 | $7,500 | $3,750 |
| 1999 | $10,000 | $10,000 | $5,000 |
| 2000 | $10,000 | $15,000 | $7,500 |
| 2001 onward | $10,000 | $20,000 | $10,000 |

[P.L. 1996 c.60 §6](https://repo.njstatelib.org/server/api/core/bitstreams/e8b4f279-30fa-4539-965f-752a611f5804/content#page=7)
allows the refundable credit to nonfilers aged 65 or older or qualifying
as blind or disabled. The full credit rose from $25 in 1996 to $37.50 in
1997 and $50 from 1998. Cases 3115–3117 include half of each amount
plus half the $65 tenant rebate.

Both calculators already honor the exemption. See [2020 NJ-1040, printed
pp. 23, 28 and 47](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2020/1040i.pdf#page=25) and [2024 NJ-1040, printed
pp. 25, 30 and 49](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2024/1040i.pdf#page=51), including Worksheet H
and Form NJ-1040-HW. The threshold uses line 29 after pension exclusions.
At $9,000 the age-40 filer cannot claim the credit. At age 65, $59,000
less the $50,000 separate exclusion also gives $9,000. Regular tax is
zero either way, so the deduction saves nothing and the shared-home
credit is **$25**. Above the threshold take the deduction if its tax
saving reaches the credit. At $60,000.01 of pension in 2024, 18% of
$12,000 rent saves $30.24, while 18% of $1,200 saves only $3.02.

Cases 3118–3129 distinguish the statuses, ages 64 and 65, and both sides
of the threshold. [TAXSIM's CSV convention](../README.md#filing-status-mstat)
is `mstat=6` for separate returns. The [input conversion](../src/taxsim.for)
maps `3` to single for a childless filer. Cases 3119 and 3124 retain the
literal `3`, yielding $0 and −$50. The intended separate cases 3118 and
3123 yield $0 and −$25. The public input mapping is unchanged.

### New Jersey snapshot audit

For all 161 rows, `v37` and `v40` increase by the stated amount and
`siitax` falls by exactly that amount. All other columns are unchanged.
The first row is from `mfs-with-dependents-variants.csv`. The remaining
rows are from `state-property-credits-nj.csv`.

| Claim | IDs | Count | Added credit |
|---|---|---:|---:|
| Separate tenant, variant | 49 | 1 | $32.50 |
| Full-year tenant | 10014–10019, 10032–10037, 10068–10073, 11012–11023, 11048–11059, 11120–11131, 11175, 11178, 11181, 11184 | 58 | $65 |
| Separate tenant | 10050–10055, 11084–11095 | 18 | $32.50 |
| Mixed | 8101, 10002, 10020–10025, 10038–10043, 10074–10079, 11024–11035, 11060–11071, 11132–11143, 11168–11173, 11176, 11179, 11182, 11185 | 66 | $32.50 |
| Separate mixed | 10056–10061, 11096–11107 | 18 | $16.25 |

## Wisconsin separate returns

Both Wisconsin calculators call `wimfsd` for the separate standard deduction. The default subtracts the phaseout rate times Wisconsin income above the base from the maximum, with a floor of zero. Wisconsin rounds the **indexed parameters** to $10 independently. Scaling a prior year's deduction by a common factor missed those amounts. In 2023 and 2024 the code used the last dollar before the formula range, one dollar below the base. The statutory rate is 19.778% from 1988.

| Form 1-ES instructions | Maximum | Subtract on income above | First whole dollar giving zero | First reduced Form 1 band |
|---|---:|---:|---:|---|
| [2020 p. 3](https://www.revenue.wi.gov/TaxForms2020/2020-1-ES-inst.pdf#page=3) | $9,720 | $10,920 | $60,066 | [10,919–10,999 → 9,712](https://taxsim.nber.org/historical_state_tax_forms/WI/2020/2020-Form1-inst.pdf#page=36) |
| [2021 p. 2](https://www.revenue.wi.gov/TaxForms2021/2021-1-ES-inst.pdf#page=2) | $9,850 | $11,060 | $60,863 | [11,059–11,499 → 9,807](https://taxsim.nber.org/historical_state_tax_forms/WI/2021/2021-Form1-Inst.pdf#page=34) |
| [2022 p. 2](https://www.revenue.wi.gov/TaxForms2022/2022-Form1-ES-inst.pdf#page=2) | $10,370 | $11,640 | $64,072 | [11,500–11,999 → 10,348](https://taxsim.nber.org/historical_state_tax_forms/WI/2022/2022-Form1-Inst.pdf#page=35) |
| [2023 p. 2](https://www.revenue.wi.gov/TaxForms2023/2023-Form1-ES-inst.pdf#page=2) | $11,220 | $12,600 | $69,330 | [12,599–12,999 → 11,181](https://taxsim.nber.org/historical_state_tax_forms/WI/2023/2023-Form1-Inst.pdf#page=36) |
| [2024 p. 2](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-ES-inst.pdf#page=2) | $11,630 | $13,060 | $71,863 | [13,000–13,499 → 11,592](https://taxsim.nber.org/historical_state_tax_forms/WI/2024/2024-Form1-Inst.pdf#page=35) |
| [2025 PDF p. 3](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-ES-inst.pdf#page=3) | $11,930 | $13,390 | $73,710 | [13,390–13,499 → 11,919](https://taxsim.nber.org/historical_state_tax_forms/WI/2025/2025-Form1-Inst.pdf#page=35) |

The 2024 and 2025 worksheets print $71,862 and $73,709 on both the
formula row and the zero row. At those amounts the continuous formula
still gives $0.14 and $0.11, respectively. The table above reports the
first whole dollar at which the formula reaches zero. Option 88 follows
Form 1's bands, including near the cutoff.

Cases 5001–5004 reproduce the four reports in order. Wisconsin AGIs of $10,000 and $4,000 receive the 2020 and 2022 maxima. The other two reductions are 19.778% of $2,400 and $1,440, giving deductions of $10,745.33 and $11,345.20. Cases 5005–5014 exercise earlier schedules, 5015–5025 test the modern bands and endpoints, and 5026–5028 hold single, joint and head-of-household treatment fixed.

[1985–86 Wis. Stat. §71.02(2)(km)2m](https://docs.legis.wisconsin.gov/1985/statutes/statutes/71.pdf#page=10) sets $3,420 less 10.667% above $4,750 in 1986. Option 88 also enforces the express cutoff above $36,810, where the continuous formula has a few cents left. [§71.05(22)(c)–(dt)](https://docs.legis.wisconsin.gov/2023/statutes/statutes/71.pdf#page=26) sets $3,590 at 12.5% in 1987, then $4,230 in 1988–98, with the same $4,750 base. The statute specifies a single slope and [August CPI-U indexing](https://www.bls.gov/regions/northeast/data/consumerpriceindex_us_table.htm). The 1998/1997 ratio gives $4,300 and $4,830 in 1999. From 2000 use $6,160 and $6,920 indexed from August 1999, then $9,030 and $10,140 from 2016 indexed from August 2015.

Option 88 (also enabled by option 30) uses Form 1's printed deduction from 2002, the first separate table verified. Earlier years retain the formula. For each table, round Wisconsin AGI to [whole dollars](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-Inst.pdf#page=13), evaluate the formula at the midpoint of the printed band and round the deduction to the nearest dollar. Only the first reduced band can be shorter than $500. Regular tax still uses TAXSIM's rate schedule. Verified the first reduced bands for [2002](https://www.revenue.wi.gov/DORForms/2002i-111d.pdf), [2003](https://www.revenue.wi.gov/DORForms/2003i-111d.pdf), [2004](https://www.revenue.wi.gov/DORForms/2004i-111d.pdf), [2005](https://www.revenue.wi.gov/DORForms/2005i-111d.pdf), [2006](https://www.revenue.wi.gov/DORForms/2006i-111d.pdf), [2007](https://www.revenue.wi.gov/DORforms/2007i-111.pdf#page=41) and [2008](https://www.revenue.wi.gov/DORforms/2008i-111d.pdf). A separate bounds build matched the first and last income dollars of all 1,661 bands through the first zero in the [archived 2009–25 Form 1 instructions](https://taxsim.nber.org/historical_state_tax_forms/WI/).

Cases 5029–5030 check Wisconsin income of $12,850 with and without the
CSV dividend marker. Subtracting the dividend marker directly (`eicdiv()`)
preserves exact sub-cent marginal steps in default continuous mode while
retaining the $11,170.555 result before display rounding. Under option 88
income rounds to whole dollars for the Form 1 table.

### Wisconsin snapshot audit

All 94 changed rows are separate returns, including legacy input 66 in
`wi-capital-loss` 932. I checked `v34` against the indexed formula or
the published table and `v36` against Wisconsin income less exemptions
and the deduction. Zero tax changes affect only `v34`. In particular,
`wi-2020-ui-eitc` 1989 and 1994 both have $6,000 of income. Their new
deduction is $4,230 − 19.778% × $1,250 = $3,982.775. Only 1994 previously
used the wrong slope.

For the other rows `v36` changes in the opposite direction to `v34`,
and tax before credits (`staxbc`) and final tax (`siitax`) move together.
The table reports the change in `siitax`. In 50070 the unrounded rent
credit is 2.4% × $6,249.99 = $149.99976. Rounding before and after that
credit gives a one-cent decline in `staxbc` and a two-cent decline in
`siitax`. No federal, rate or credit fields change.

| Fixture | IDs | Year | Deduction ($) | Change in tax ($) |
|---|---|---:|---:|---:|
| mfs-with-dependents | 43 | 2023 | 8767.33 → 8767.53 | -0.01 |
|  | 27 | 2024 | 5312.71 → 5312.91 | -0.01 |
| mfs-with-dependents-counts | 27 | 2024 | 5312.71 → 5312.91 | -0.01 |
| state-property-credits-il-mo-wi-in-ks-me-ca | 50033–50036, 50063–50069 | 2020 | 3974.02 → 3968.56 | +0.34 |
|  | 50041–50044 | 2023 | 5800.63 → 5800.83 | -0.01 |
|  | 8207, 50045–50048, 50071–50076 | 2024 | 6301.61 → 6301.81 | -0.01 |
|  | 50070 | 2024 | 6301.61 → 6301.81 | -0.02 |
|  | 50113–50115 | 2024 | 4323.81 → 4324.01 | -0.01 |
| wi-2020-ui-eitc | 1989 | 1989 | 3982.77 → 3982.78 | 0 |
|  | 1994 | 1994 | 4032.00 → 3982.78 | +2.41 |
|  | 2019 | 2019 | 8708.85 → 8705.48 | +0.13 |
|  | 10 | 2020 | 8918.52 → 8913.06 | +0.20 |
|  | 363, 401, 403 | 2020 | 9725.31 → 9720.00 | 0 |
|  | 408 | 2020 | 6940.72 → 6935.26 | +0.34 |
|  | 999 | 2020 | 5951.82 → 5946.36 | +0.34 |
|  | 2023 | 2023 | 10745.13 → 10745.33 | -0.01 |
| wi-capital-loss | 902, 922, 932 | 2020 | 5754.04 → 5748.58 | +0.35 |
|  | 222 | 2022 | 10369.37 → 10370.00 | 0 |
|  | 226 | 2024 | 11345.00 → 11345.20 | -0.01 |
| wi-homestead-edges | 6, 12, 18, 24, 30, 36 | 2014 | 8624.00 → 8620.00 | 0 |
| wi-homestead-ordinary | 24–27 | 2002 | 6541.92 → 6540.00 | 0 |
|  | 22–23, 28–29 | 2003 | 6665.12 → 6660.00 | 0 |
|  | 4–5 | 2009 | 8075.76 → 8080.00 | 0 |
|  | 6–7 | 2010 | 7958.72 → 7960.00 | 0 |
|  | 8–9 | 2011 | 8051.12 → 8050.00 | 0 |
|  | 10–11 | 2012 | 8346.80 → 8350.00 | 0 |
|  | 12–13 | 2013 | 8439.20 → 8490.00 | 0 |
|  | 1–3, 20–21 | 2014 | 8624.00 → 8620.00 | 0 |
|  | 14–15 | 2015 | 8769.38 → 8770.00 | 0 |
|  | 18–19 | 2017 | 9120.30 → 9130.00 | 0 |
| wi-homestead-tables | 12–14 | 2014 | 8624.00 → 8620.00 | 0 |
| wi-retirement-age | 10 | 2024 | 9268.51 → 9268.70 | -0.01 |
|  | 11 | 2024 | 8279.41 → 8279.61 | -0.01 |
| wi-separate-2023 | 8 | 2022 | 6738.76 → 6689.00 | +2.64 |
|  | 1, 5 | 2023 | 7778.43 → 7729.00 | +2.62 |
|  | 2 | 2023 | 10745.13 → 10696.00 | +1.72 |
|  | 7 | 2023 | 1845.03 → 1796.00 | +2.60 |
|  | 9 | 2023 | 8965.11 → 8916.00 | +2.16 |
|  | 3 | 2024 | 8279.41 → 8230.00 | +2.62 |
|  | 4 | 2025 | 8644.87 → 8595.00 | +2.19 |

The advisory `wi-separate-2023` comparison goes from 5/8 to 3/8 within
$1 of PolicyEngine. Option 30 selects printed deductions. IDs 3–4 now
match. IDs 1, 2, 7 and 8 move outside $1 because the saved comparisons
use formula deductions. The PolicyEngine files are unchanged.

## New Mexico

ID 950 in `payments-2020-returns` is a **2022** return.
[HB 291 §§1, 4](https://www.nmlegis.gov/Sessions/21%20Regular/final/HB0291.pdf#page=3)
raises the ceiling from $22,000 to $36,000 for 2021 onward. The same
$30,000 income in 2020 earns zero (ID 1078 and new case 3215). The [1998 PIT-1-RC,
lines 12e–13](https://taxsim.nber.org/historical_state_tax_forms/NM/1998/1998pit-rc-fr.pdf)
and [2020 instructions, RC-4–5](https://realfile.tax.newmexico.gov/2020pit-rc-ins.pdf#page=4)
confirm the earlier rule. The change covers the schedules from 1998.
At $22,000 in 2020, three exemptions give $25 ÷ 2 = $12.50. One cent
more disqualifies the household (3203–3204).

Under §7-2-14(A), each spouse gets half the joint rebate. Assume an
eligible resident spouse with no additional income or dependents.
[2022 PIT-RC lines 2h, 3 and 14](https://realfile.tax.newmexico.gov/2022pit-rc.pdf)
combine exemptions, then halve the table amount. Keep the two extra
exemptions per reported senior and cap the joint count at six. The
[2025 form](https://realfile.tax.newmexico.gov/2025pit-rc.pdf) instead
subtracts line 2h. We follow the statute's joint amount, consistent with the
[state's 2025 history, p. 160](https://www.nmlegis.gov/handouts/RSTP%20121525%20Item%202%20B%20Tax%20Expenditure%20Report.pdf#page=160).

In default continuous mode (`opt 88 = 0`), separate filers receive half
of TAXSIM's continuous joint interpolation (`ncol = min(6, ncred + 1)`,
divided by 2) so band boundaries do not introduce 999% marginal-rate
cliffs: at $30,000 with one child, case 3206 gives $46.67 (half of joint
case 3208's $93.35). Under option 88 (`extnd(88) > 0`), exact lookups
follow the published table: [2022 Table 1](https://realfile.tax.newmexico.gov/2022pit-rc-ins.pdf#page=5)
gives $80 ÷ 2 = $40 (case 3207, half of joint case 3209's $80). Exact
lookups include each band's top and exclude the CSV dividend marker.

Checked all 138 cells each year for 2020–25, including
[2021](https://realfile.tax.newmexico.gov/2021pit-rc-ins.pdf#page=5),
[2023](https://klvg4oyd4j.execute-api.us-west-2.amazonaws.com/prod/PublicFiles/34821a9573ca43e7b06dfad20f5183fd/ff8d336c-1b2c-4809-81e9-38a4afafa9ec/2023pit-rc-ins.pdf#page=5),
[2024](https://taxsim.nber.org/historical_state_tax_forms/NM/2024/2024pit-rc-ins.pdf#page=5)
and [2025](https://realfile.tax.newmexico.gov/2025pit-rc-ins.pdf#page=5).
The printed 2023 amounts use nearest-dollar rounding of the 2021 amounts
times 1.082, despite §7-2-14(F)'s round-down language. Exact lookups
follow the form. The final 2024 six-person cell is $84, correcting $34.

### New Mexico snapshot audit

In `payments-2020-returns.csv` only `sptcr`, `v40`, `siitax` and `srate`
change. The table rebate is constant for the next cent at $30,000,
leaving the 4.90% marginal tax rate. Relief payments are unchanged.

| IDs | Year | Rebate and total credits | State tax | Rate | Relief |
|---|---|---:|---:|---:|---:|
| 949 | 2022 | 43.33 → 30.83 | −161.88 → −149.38 | 4.23 → 4.23 | 750 |
| 950 | 2022 | 61.65 → 43.33 | −180.20 → −161.88 | 3.57 → 4.23 | 750 |
| 951, 2115 | 2021 | 43.33 → 30.83 | −642.28 → −629.78 | 4.23 → 4.23 | 1,250 |
| 955, 2105 | 2023 | 46.88 → 33.35 | 40.47 → 54.00 | 4.18 → 4.18 | 500 |

In `tn-nm-senior-alimony.csv` ID 46, only `srate` changes (−3.06% →
999%). [2021 Table 1](https://realfile.tax.newmexico.gov/2021pit-rc-ins.pdf#page=5)
still pays $170 at $10,000 under option 88. The extra cent of wages
crosses into the $145 band. The $25 loss hits TAXSIM's rate cap.

## New York minimum income tax

The separate-return household worksheet already computed minimum taxable
income. The final tax calculation instead used preference fields that
omitted both the dividend exclusion and the capital gain deduction. [1986 IT-220 lines 1–2 and 21–28](https://www.tax.ny.gov/pdf/1986/inc/it220_1986.pdf)
include the dividend exclusion and the capital gain deduction from
[Form 6251 lines 4a–b](https://www.irs.gov/pub/irs-prior/f6251--1986.pdf).
[IT-220-I p. 2](https://www.tax.ny.gov/pdf/1986/inc/it220i_1986.pdf#page=2)
allows $5,000 ($2,500 separately) plus IT-201 line 53 tax reduced by specified
credits, including child care and real property. The household credit comes
later. [IT-201-I pp. 16–17](https://www.tax.ny.gov/pdf/1986/inc/it201i_1986.pdf#page=17)
adds IT-220 line 27 to NY income for both household worksheets. Line 28
charges 6% of that same minimum taxable income. The CSV has no carryover
input for IT-220 line 26.

Cases 3301–3304 cover separate, single, joint and dependent filers.
3305–3308 check $2,500 exactly, one more dollar of gain, omitted dividends
and netting a short-term loss. In 3309–3310 the $45 household credit does
not reduce the $353 offset. A $53 [IT-214](https://www.tax.ny.gov/pdf/1986/inc/it214_1986.pdf)
credit reduces it to $300, raising minimum tax from $218.82 to $222.
An independent check of 6,480 combinations matched line 28 using each
return's regular tax and property credit.

The change covers 1986. [1987 IT-220](https://www.tax.ny.gov/pdf/1987/inc/it220_1987.pdf)
removed these two preferences. The form [ended after 2013](https://www.tax.ny.gov/forms/prvforms/income_tax_2014.htm).
Cases 3311–3314 check neighboring years and the repeal boundary.
[Existing cases 1–2](../tests/cases/ny-minimum-tax.csv) also show a positive
minimum tax in 2013 and zero in 2014.
[1985 IT-220](https://www.tax.ny.gov/pdf/1985/inc/it220_1985.pdf) also lists
both preferences. The analogous omission in 1985 is outside the 1986 change.

### New York snapshot audit

Each row adds the indicated minimum tax to `siitax`. Because the line 24
offset rises with regular tax, `srate` falls to 94% of the original rate.

| Fixture and ID | Line 28 | State tax and rate | Federal effects |
|---|---|---|---|
| mfs-credits 2 | 6% × ($31,500 − $2,500 − $1,015) = $1,679.10 | $1,015 → $2,694.10, 10% → 9.40% | State tax now exceeds the $1,835 zero bracket. Itemizing lowers regular tax to $3,101.70. Federal AMT rises to $3,398.30 and total federal tax stays $6,500. |
| ny-mfs-family-adjustment 7 | 6% × ($14,340 − $2,500 − $1,015) = $649.50 | $1,000 → $1,649.50, 10% → 9.40% | State tax stays below $1,835. No federal change. |
| ny-mfs-family-adjustment 8 | 6% × ($6,480 − $2,500 − $2,056) = $115.44 | $2,041 → $2,156.44, 13% → 12.22% | The increased deduction reduces federal taxable income to $25,683.56 and tax to $6,339.10. |
| ny-mfs-family-adjustment 9 | 6% × ($6,480 + $100 − $2,500 − $2,056) = $121.44 | $2,056 → $2,177.44, 13% → 12.22% | Including the dividend exclusion brings federal taxable income to $25,662.56 and tax to $6,331.12. |

In rows 2, 8 and 9, `v17` tracks the new state tax deduction, `v18` is
reduced taxable income and `v19` and `v28` show lower regular tax. In row 2,
`v18` falls from $17,005 to $16,145.90 and `v27` offsets the reduction.
In the last two rows TAXSIM’s continuous [38% federal bracket](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=43) makes `frate` rise from
33.06% to 33.36% as the extra state tax deducted on the marginal dollar falls.

## Verification

The build and full regression suite passed on 33,680 returns including
89 new cases. The audit above covers all 266 changed existing rows in
16 fixtures. The advisory PolicyEngine comparison was 430/579.
The initialization and row-order check passed, with the existing
nonconvergence warnings. The bounds build passed the input checks and
matched the new expected CSV byte for byte. Additional bounds checks
covered 4,680 New Jersey cases, 10,640 New Mexico table comparisons,
6,480 New York computations, 320 Wisconsin formula checks and 3,322
Wisconsin table endpoints. All 491 program units round-tripped through
the splitter. No added or modified Fortran line exceeds column 72.
