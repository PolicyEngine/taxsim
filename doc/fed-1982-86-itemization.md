# Federal itemization and state income tax through 1986

The [regression inputs](../tests/cases/fed-1982-86-itemization.csv)
and [results](../tests/expected/fed-1982-86-itemization.csv) cover
[#378](https://github.com/PolicyEngine/taxsim/issues/378) and
[#358](https://github.com/PolicyEngine/taxsim/issues/358).

## Who can itemize in 1977–86

[P.L. 95-30 §102(a), 91 Stat. 135](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=10)
defines the zero bracket amount (ZBA), the excess over it and the
filers subject to the unused amount calculation.
[Page 136, former IRC §63(e)(2) and (g)(2)–(3)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=11)
requires Schedule A deductions strictly above the ZBA for a voluntary
election. A positive unused amount makes the election automatic.
TAXSIM represents two of the four §63(e)(1) categories. It has no
corresponding inputs for nonresident aliens or former §931 status.

* For separate spouses, option 51 mode 2 represents an itemizing
  spouse. Both must itemize, even at equality. The unused amount is
  `max(0, ZBA − items)`. [tcalc](../src/tcalc.for) also tries
  `d(4) = −1` in default mode, which supplies no such evidence.
  [CSV status 6](../src/taxsim.for) means separate. CSV 3 follows the
  single or head-of-household route. The [direct test](../tests/fed-pre87-inputs.f90)
  exercises both internal separate statuses 3 and 6 for every year.
* For a claimable dependent (CSV 8, `d(105) = 1`), the unused amount is
  `max(0, ZBA − max(earned income, items))`. Preserve actual expenses
  on the standard trial when earnings can fall short. In row 59 the
  [1986 worksheet example](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=13)
  has $1,500 of earnings and $500 of items. Add $980 once to $4,000
  of AGI before exemptions. Rows 60–63 reverse which amount is larger.

**Dependent exemption limitation.** The statute has no fixed $1,000
unearned-income cutoff. The IRS filing instructions use amounts that
vary with the personal exemption, e.g. [$750 in 1977](https://www.irs.gov/pub/irs-prior/i1040--1977.pdf#page=11)
and [$1,080 in 1986](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=13).
This change applies the statutory calculation, as in West Virginia's
existing election test. It leaves the CSV driver's separate convention
of zero self exemptions for status 8 unchanged. The [historical denial
of that exemption](https://www.irs.gov/pub/irs-prior/f1040x--1989.pdf#page=2)
began after 1986. Consequently dependent tax can be overstated, including
the Connecticut examples below. The snapshots test the ZBA adjustment
under the existing exemption count.

The [amendment and effective-date notes for §63](https://uscode.house.gov/us/usc/119-124/t26/s63/)
show that the 1978 Act changed the amounts from 1979. ERTA 1981
§104(b) tied them to the rate schedules from 1985.
[ERTA §111(b)(4)](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=23)
updated the earned-income reference in §63(e)(2) from §911(b) to
§911(d)(2). Neither TEFRA 1982 nor DEFRA 1984 changed the §63(e)/(g)
test. [TRA 1986 §102(a)](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=15)
replaced it for [tax years starting after December 31, 1986](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=37).
Row 7 still itemizes in 1987 and pays $2,812.

[ERTA §121, 95 Stat. 196–197](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=25)
added the direct charitable deduction under §§63 and 170(i).
Test the full Schedule A first. A rejected request keeps 25% of
the first $100 in 1982–83 or $300 in 1984 (half those limits if
separate), 50% in 1985 and 100% in 1986. Row 29 has exactly $2,300
of items despite floating-point roundoff and keeps 25% of $51.78.

[law79](../src/law79.for) stores the net reduction in slot 80, positive
for excess items and negative only for unused ZBA. The rate schedules
already contain the zero bracket. TAXSIM's `v18` removes it for reporting.
Rows 1–2 and 9–10 have $16,700 in `v18` and $3,442 of federal tax.
Virginia uses its $2,000 standard deduction and charges $780.50.
An iterated Virginia trial tests the prospective payment against gross
items in slot 30. A single pass has no subsequent payment to deduct.
Arkansas likewise avoids the itemizer rate table when the federal request
fails and the state uses its standard deduction.

Rows 5–6 give $16,440 and $2,788.20. The issue predates [the schedule
correction](https://github.com/PolicyEngine/taxsim/pull/591).
[1986 Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=43)
uses $2,480 for the ZBA and $2,160.30 + 23% × ($18,920 − $16,190)
for the tax. This branch's original forced result was $3,411.40.

## Option 79 and Schedule A

[1975 Schedule A](https://www.irs.gov/pub/irs-prior/f1040sab--1975.pdf)
and [1986 Schedule A, line 6](https://www.irs.gov/pub/irs-prior/f1040sab--1986.pdf)
list income tax separately from property and sales taxes.
The four `/newshr/` declarations in [law60](../src/law60.for),
[law79](../src/law79.for), [law87](../src/law87.for) and
[law24](../src/19la.for) each span 255 positions. After `child` at 204
come ten positions through 214, `sttax` at 215, slot 216 and `salt` at
217. The older routines retain `eldallow` at 240 and law79 retains
medical expenses and gifts at 230–231.

Through 2017 law87 keeps property taxes separate. It starts both
slots at `d(50)` and takes the larger of that and `d(52)` in slot 215
in 2004–13. From 2018 the routines put combined SALT after the cap in
215 and before the cap in 217. These later routines compute the amounts
before the election and can retain them for state worksheets.

In law60 and law79 both slots hold the uncapped payment in `d(50)`
on the final itemized return and zero on a standard return.
[nlaw](../src/nlaw.for) masks option 49 inputs before dispatch.
Separate amounts in 51, 52 and 54 stay out of both slots.
The [runner](../tests/run.py) checks the slots directly, including
masked income tax with $4,000 of property tax and nonitemizers.

* [Colorado](../src/06co.for) uses the pre-2018 federal branch even
  after [#294](https://github.com/PolicyEngine/taxsim/pull/294).
  Row 112 gives $400,000 − $1,080 − $25,000 = $373,920 of Colorado
  taxable income. At 4.4%, $16,452.48 less $486 gives the $15,966.48
  deducted federally. The separate $750 refund leaves $15,216.48.
  Row 125 keeps the [sales tax exclusion](https://tax.colorado.gov/income-tax-topics-state-income-tax-addback)
  when the projected estimate occupies slot 50 and slot 208 identifies it.
* [Montana](../src/27mt.for) in 2021 already reconstructs the older
  taxes from inputs, so row 113 retains $367,420 of taxable income
  and $24,752.78 of tax. The 2024 worksheet reads slot 215 directly.
  Row 115 gives $375,000 of taxable income and $21,879 of tax.
* The CSV and Python checks now enforce the 1977 lower bound on the
  state year after option 79. Row 114 pairs 1975 with 2022 Colorado
  and gives $374,250 of taxable income and $15,231 of tax. Row 118
  retains the former Maine rejection input as a success case.
  Requests that still project before 1977 fail with code 16.

## Existing snapshot audit

The clean baseline at `59d424c4` matched all snapshots. Before updating,
I compared each changed output with its input and the old snapshot.
The tables below cover all 117 changed rows in 20 files. They omit
unchanged fields and group identical changes. No federal year after
1986 changed. Both Virginia itemizer-standard CSVs are unchanged.

Field names follow the CSV header. A slash groups fields that changed
by the same amount from the same starting value. Rates are percentages.

### [co-2022-addback-offset.csv](../tests/expected/co-2022-addback-offset.csv)

Colorado adds back the payment from slot 215. Higher Colorado tax increases
the federal deduction on the next pass, reducing federal taxable income.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 112 | 1986 | fiitax/v19/v28 167534.22 → 167197.76 · siitax 14543.56 → 15216.48 · frate 47.89 → 47.80 · srate 4.21 → 4.40 · v17 40293.56 → 40966.48 · v18 358626.44 → 357953.52 · v36 358626.44 → 373920.00 · staxbc 15779.56 → 16452.48 |

### [ct-1977-90-div-exemptions-ss.csv](../tests/expected/ct-1977-90-div-exemptions-ss.csv)

For 140–143 the $500 of wages exceeds the state payment. The unearned
portion remains taxable under the driver's exemption count discussed above.
On 145 the $23.24 state payment offsets the taxable share of a long-term
gain. Connecticut tax is unchanged.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 140 | 1985 | fiitax/v19/v28 0.00 → 114.40 · frate 0.00 → 11.00 · v18 0.00 → 1039.99 |
| 141 | 1985 | fiitax/v19/v28 0.00 → 114.40 · frate 0.00 → 11.00 · v17 0.00 → 65.80 · v18 0.00 → 1040.00 |
| 142 | 1986 | fiitax/v19/v28 0.00 → 118.80 · frate 0.00 → 11.00 · v18 0.00 → 1079.99 |
| 143 | 1986 | fiitax/v19/v28 0.00 → 118.80 · frate 0.00 → 11.00 · v17 0.00 → 63.00 · v18 0.00 → 1080.00 |
| 145 | 1986 | fiitax/v19/v28 0.00 → 44.96 · frate 0.00 → 11.00 · v17 0.00 → 23.24 · v18 0.00 → 408.76 |

### [dc-deduction-elections.csv](../tests/expected/dc-deduction-elections.csv)

The $1,450 of property taxes and $24 of income tax fall below the ZBA. D.C.
makes its own election.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 25 | 1985 | fiitax/v19/v28 1935.80 → 1752.60 · frate -18.40 → -10.00 · v17 1474.00 → 0.00 · v18 12486.00 → 11570.00 |

### [dc-schedule-h-deductions.csv](../tests/expected/dc-schedule-h-deductions.csv)

Rows 58, 61 and 64 have $1,474 of items. Row 77 has $400 of interest and
$437.50 of tax. All four fall below their respective ZBAs. Schedule H is
unchanged.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 58 | 1982 | fiitax/v19/v28 2289.98 → 2100.00 · frate 21.16 → 23.00 · v17 1474.00 → 0.00 · v18/v26 12526.00 → 11700.00 |
| 61 | 1985 | fiitax/v19/v28 1935.80 → 1752.60 · frate 18.40 → 20.00 · v17 1474.00 → 0.00 · v18 12486.00 → 11570.00 |
| 64 | 1986 | fiitax/v19/v28 1907.50 → 1706.30 · frate 18.40 → 20.00 · v17 1474.00 → 0.00 · v18 12446.00 → 11440.00 |
| 77 | 1985 | fiitax/v19/v28 2063.10 → 1752.60 · frate 17.70 → 20.00 · v17 837.50 → 0.00 · v18 13122.50 → 11570.00 |

### [dep-filers-al-ma-mn-mo-mt-nh.csv](../tests/expected/dep-filers-al-ma-mn-mo-mt-nh.csv)

These dependents have $3,000 of interest and no earnings. New Hampshire tax
supplies the deduction. The 1981 return also excludes $200 of interest.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 3010 | 1977 | fiitax 99.00 → 419.60 · frate 13.00 → 17.00 · v17 0.00 → 120.00 · v18 800.00 → 2880.00 · v19/v28 115.00 → 477.20 · v21 16.00 → 57.60 |
| 3011 | 1980 | fiitax/v19/v28 98.00 → 454.40 · frate 14.00 → 18.00 · v17 0.00 → 120.00 · v18/v26 700.00 → 2880.00 |
| 3012 | 1981 | fiitax/v19/v28 69.12 → 418.50 · frate 13.83 → 17.78 · v17 0.00 → 90.00 · v18/v26 500.00 → 2710.00 |

### [dep-filers-ct-de-hi-id.csv](../tests/expected/dep-filers-ct-de-hi-id.csv)

The dependent's wages exceed the Delaware payment but fall short of the ZBA.
The deemed election reports the payment without changing tax.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 807 | 1986 | v17 0.00 → 24.80 |

### [dep-filers-nm-nc-nd-ok.csv](../tests/expected/dep-filers-nm-nc-nd-ok.csv)

The dependent has a $17,000 pension and no earnings. The $274 state payment
reduces the unused amount. The age exemption remains.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 3213 | 1986 | fiitax 2068.80 → 2568.08 · frate 27.50 → 29.53 · v17 0.00 → 274.00 · v18 13440.00 → 15646.00 · v19/v28 2106.30 → 2605.58 |

### [dep-filers-sc-ut-va-wi-wv.csv](../tests/expected/dep-filers-sc-ut-va-wi-wv.csv)

The four South Carolina pension returns use one pass and have no federal
deduction for state payments. South Carolina also follows the higher federal
base in 1985–86. On the three Utah returns, higher federal tax increases the
Utah deduction and the resulting Utah payment reduces the unused ZBA.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 4137 | 1983 | fiitax/v19/v28 4509.00 → 5245.00 · frate 32.00 → 0.00 · v18 21700.00 → 24000.00 |
| 4138 | 1984 | fiitax/v19/v28 4265.00 → 4955.00 · frate 30.00 → 0.00 · v18 21700.00 → 24000.00 |
| 4139 | 1985 | fiitax/v19/v28 4153.70 → 4850.70 · siitax/staxbc 890.90 → 1058.20 · frate 26.00 → 0.00 · srate 7.00 → 0.00 · v18 21570.00 → 23960.00 · v32 19470.00 → 21860.00 · v36 17070.00 → 19460.00 |
| 4140 | 1986 | fiitax/v19/v28 4066.60 → 4753.00 · siitax/staxbc 808.30 → 981.90 · frate 26.00 → 0.00 · srate 7.00 → 0.00 · v18 21440.00 → 23920.00 · v32 18440.00 → 20920.00 · v36 15890.00 → 18370.00 |
| 4515 | 1977 | fiitax 4262.00 → 4866.08 · siitax/staxbc 557.69 → 510.88 · frate 34.00 → 34.16 · srate 5.11 → 5.10 · v17 0.00 → 510.88 · v18 17800.00 → 19489.12 · v19/v28 4442.00 → 5046.08 · v36 8938.00 → 8333.92 |
| 4521 | 1979 | fiitax/v19/v28 3837.00 → 4454.21 · siitax/staxbc 532.51 → 484.67 · frate 34.00 → 32.21 · srate 5.11 → 5.25 · v17 0.00 → 484.67 · v18/v26 16700.00 → 18515.33 · v36 8613.00 → 7995.79 |
| 4523 | 1980 | fiitax/v19/v28 3837.00 → 4486.69 · siitax/staxbc 439.51 → 389.16 · frate 34.00 → 32.21 · srate 5.11 → 5.25 · v17 0.00 → 389.16 · v18/v26 16700.00 → 18610.84 · v36 7413.00 → 6763.31 |

### [fed-cdcc-marginal.csv](../tests/expected/fed-cdcc-marginal.csv)

Each dependent has $25,000 of interest. The trials vary wages near zero,
$1,000 and $2,000. While earnings stay below the ZBA, another cent of wages
reduces the unused amount by a cent. The care credits are unchanged.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 21 | 1977 | fiitax 6130.00 → 7010.00 · v18 22800.00 → 25000.00 · v19/v28 6310.00 → 7190.00 |
| 22 | 1977 | fiitax 6130.00 → 7010.00 · frate 40.00 → 0.00 · v18 22800.00 → 25000.00 · v19/v28 6310.00 → 7190.00 |
| 23 | 1977 | fiitax 6130.00 → 7010.00 · frate 40.00 → 0.00 · v18 22800.01 → 25000.00 · v19/v28 6310.00 → 7190.00 |
| 36 | 1977 | fiitax 6530.00 → 7010.00 · frate 40.00 → 0.00 · v18 23799.99 → 25000.00 · v19/v28 6710.00 → 7190.00 |
| 37 | 1977 | fiitax 6530.00 → 7010.00 · frate 40.00 → 0.00 · v18 23800.00 → 25000.00 · v19/v28 6710.00 → 7190.00 |
| 38 | 1977 | fiitax 6530.00 → 7010.00 · frate 40.00 → 0.00 · v18 23800.01 → 25000.00 · v19/v28 6710.00 → 7190.00 |
| 51 | 1977 | fiitax 6930.00 → 7010.00 · frate 40.00 → 0.00 · v18 24799.99 → 25000.00 · v19/v28 7110.00 → 7190.00 |
| 52 | 1977 | fiitax 6930.00 → 7010.00 · frate 40.00 → 0.00 · v18 24800.00 → 25000.00 · v19/v28 7110.00 → 7190.00 |
| 53 | 1977 | fiitax 6930.00 → 7010.00 · frate 40.00 → 0.00 · v18 24800.01 → 25000.00 · v19/v28 7110.00 → 7190.00 |
| 81 | 1984 | fiitax/v19/v28 4565.00 → 5255.00 · v18 22700.00 → 25000.00 |
| 82 | 1984 | fiitax/v19/v28 4565.00 → 5255.00 · frate 30.00 → 0.00 · v18 22700.00 → 25000.00 |
| 83 | 1984 | fiitax/v19/v28 4565.00 → 5255.00 · frate 30.00 → 0.00 · v18 22700.01 → 25000.00 |
| 96 | 1984 | fiitax/v19/v28 4865.00 → 5255.00 · frate 30.00 → 0.00 · v18 23699.99 → 25000.00 |
| 97 | 1984 | fiitax/v19/v28 4865.00 → 5255.00 · frate 30.00 → 0.00 · v18 23700.00 → 25000.00 |
| 98 | 1984 | fiitax/v19/v28 4865.00 → 5255.00 · frate 30.00 → 0.00 · v18 23700.01 → 25000.00 |

### [fed-pre87-amt-eic-opt49.csv](../tests/expected/fed-pre87-amt-eic-opt49.csv)

The $1,000 mortgage expense falls below the ZBA. The increase in alternative
minimum tax exactly offsets the reduction in regular tax.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 9 | 1986 | v17 1000.00 → 0.00 · v18 37920.00 → 36440.00 · v19/v28 9469.80 → 8907.40 · v27 4330.20 → 4892.60 |

### [me-dependent-pension.csv](../tests/expected/me-dependent-pension.csv)

The $9,000 pension supplies no earnings. The dependent deducts the $198
Maine tax.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 1 | 1980 | fiitax/v19/v28 1177.00 → 1627.48 · frate 21.00 → 22.56 · v17 0.00 → 198.00 · v18/v26 6700.00 → 8802.00 |

### [me-elderly-credit.csv](../tests/expected/me-elderly-credit.csv)

With no earned income, these dependents deduct the Maine payment. The
general tax credit changes with federal taxable income.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 5 | 1977 | fiitax 738.50 → 1188.66 · frate 29.50 → 29.12 · v17 0.00 → 158.00 · v18 6050.00 → 8092.00 · v19/v28 1122.00 → 1613.00 · v21 121.00 → 161.84 |
| 6 | 1978 | fiitax 738.50 → 1205.80 · frate 29.50 → 28.77 · v17 0.00 → 83.50 · v18 6050.00 → 8166.50 · v19/v28 1122.00 → 1631.62 · v21 121.00 → 163.33 |

### [state-property-credits-il-mo-wi-in-ks-me-ca.csv](../tests/expected/state-property-credits-il-mo-wi-in-ks-me-ca.csv)

These Missouri returns test property credit thresholds to the cent. The
default comparison previously admitted an invalid itemized trial with $750
of property tax plus any income tax payment. The lower regular federal tax
reduces Missouri's federal tax deduction, increasing state taxable income.
The property credit itself is unchanged.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 26501 | 1984 | siitax -307.65 → -302.23 · v17 750.00 → 0.00 · v18 3849.99 → 2299.99 · v19/v28 486.00 → 269.00 · v36 2613.99 → 2830.99 · staxbc 50.35 → 55.77 |
| 26502 | 1984 | siitax -307.65 → -302.23 · v17 750.00 → 0.00 · v18 3850.00 → 2300.00 · v19/v28 486.00 → 269.00 · v36 2614.00 → 2831.00 · staxbc 50.35 → 55.78 |
| 26503 | 1984 | siitax -286.65 → -281.22 · v17 750.00 → 0.00 · v18 3850.01 → 2300.01 · v19/v28 486.00 → 269.00 · v36 2614.01 → 2831.01 · staxbc 50.35 → 55.78 |
| 26510 | 1984 | siitax 68.44 → 82.16 · srate 3.02 → 3.52 · v17 818.44 → 0.00 · v18 6681.55 → 4099.99 · v19/v28 830.42 → 471.00 · v36 4869.57 → 5228.99 · staxbc 120.44 → 134.16 |
| 26511 | 1984 | siitax 68.44 → 82.16 · v17 818.44 → 0.00 · v18 6681.56 → 4100.00 · v19/v28 830.42 → 471.00 · v36 4869.58 → 5229.00 · staxbc 120.44 → 134.16 |
| 26512 | 1984 | siitax/staxbc 120.69 → 134.16 · srate 3.02 → 3.52 · v17 870.69 → 0.00 · v18 6629.32 → 4100.01 · v19/v28 823.10 → 471.00 · v36 4876.91 → 5229.01 |
| 26513 | 1985 | siitax -749.79 → -748.35 · srate 1.34 → 1.50 · v17 750.00 → 0.00 · v18 869.99 → 0.00 · v19/v28 95.70 → 0.00 · v36 14.29 → 109.99 · staxbc 0.21 → 1.65 |
| 26514 | 1985 | siitax -749.79 → -748.35 · v17 750.00 → 0.00 · v18 870.00 → 0.00 · v19/v28 95.70 → 0.00 · v36 14.30 → 110.00 · staxbc 0.21 → 1.65 |
| 26515 | 1985 | siitax -732.79 → -731.35 · srate 1.34 → 1.50 · v17 750.00 → 0.00 · v18 870.01 → 0.00 · v19/v28 95.70 → 0.00 · v36 14.31 → 110.01 · staxbc 0.21 → 1.65 |
| 26519 | 1985 | siitax -547.11 → -541.25 · srate 2.15 → 2.58 · v17 750.00 → 0.00 · v18 4069.99 → 2429.99 · v19/v28 514.50 → 284.90 · v36 2795.49 → 3025.09 · v41 2.50 → 3.00 · staxbc 54.89 → 60.75 |
| 26520 | 1985 | siitax -547.11 → -541.25 · v17 750.00 → 0.00 · v18 4070.00 → 2430.00 · v19/v28 514.50 → 284.90 · v36 2795.50 → 3025.10 · v41 2.50 → 3.00 · staxbc 54.89 → 60.75 |
| 26521 | 1985 | siitax -525.11 → -519.25 · srate 2.15 → 2.58 · v17 750.00 → 0.00 · v18 4070.01 → 2430.01 · v19/v28 514.50 → 284.90 · v36 2795.51 → 3025.11 · v41 2.50 → 3.00 · staxbc 54.89 → 60.75 |
| 26528 | 1985 | siitax -149.94 → -134.37 · srate 3.44 → 3.52 · v17 750.00 → 0.00 · v18 7089.99 → 4299.99 · v19/v28 883.40 → 494.20 · v36 5176.59 → 5565.79 · staxbc 132.06 → 147.63 |
| 26529 | 1985 | siitax -149.94 → -134.37 · v17 750.00 → 0.00 · v18 7090.00 → 4300.00 · v19/v28 883.40 → 494.20 · v36 5176.60 → 5565.80 · staxbc 132.06 → 147.63 |
| 26530 | 1985 | siitax/staxbc 132.81 → 147.63 · srate 3.46 → 3.52 · v17 882.81 → 0.00 · v18 6957.20 → 4300.01 · v19/v28 864.81 → 494.20 · v36 5195.20 → 5565.81 |
| 26531 | 1986 | siitax -748.33 → -746.70 · srate 1.34 → 1.50 · v17 750.00 → 0.00 · v18 989.99 → 0.00 · v19/v28 108.90 → 0.00 · v36 111.09 → 219.99 · staxbc 1.67 → 3.30 |
| 26532 | 1986 | siitax -748.33 → -746.70 · v17 750.00 → 0.00 · v18 990.00 → 0.00 · v19/v28 108.90 → 0.00 · v36 111.10 → 220.00 · staxbc 1.67 → 3.30 |
| 26533 | 1986 | siitax -731.33 → -729.70 · srate 1.34 → 1.50 · v17 750.00 → 0.00 · v18 990.01 → 0.00 · v19/v28 108.90 → 0.00 · v36 111.11 → 220.01 · staxbc 1.67 → 3.30 |
| 26537 | 1986 | siitax -540.73 → -534.01 · srate 2.15 → 2.58 · v17 750.00 → 0.00 · v18 4189.99 → 2459.99 · v19/v28 529.30 → 287.10 · v36 2890.69 → 3132.89 · v41 2.50 → 3.00 · staxbc 57.27 → 63.99 |
| 26538 | 1986 | siitax -540.73 → -534.01 · v17 750.00 → 0.00 · v18 4190.00 → 2460.00 · v19/v28 529.30 → 287.10 · v36 2890.70 → 3132.90 · v41 2.50 → 3.00 · staxbc 57.27 → 63.99 |
| 26539 | 1986 | siitax -518.73 → -512.01 · srate 2.15 → 2.58 · v17 750.00 → 0.00 · v18 4190.01 → 2460.01 · v19/v28 529.30 → 287.10 · v36 2890.71 → 3132.91 · v41 2.50 → 3.00 · staxbc 57.27 → 63.99 |

### [va-itemizer-boundaries.csv](../tests/expected/va-itemizer-boundaries.csv)

At the lower payment in the cycle, $2,060 plus $237 falls below $2,300. The
federal return now takes the zero bracket. Virginia still charges $265.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 993 | 1982 | fiitax/v19/v28 1043.57 → 1043.00 · frate 18.05 → 19.00 · v17 2297.00 → 0.00 · v18/v26 6703.00 → 6700.00 |

### [va-itemizer-round3.csv](../tests/expected/va-itemizer-round3.csv)

Row 6 reproduces the 1982 Virginia example. Rows 142–143 have itemizing
spouses in 1979. On 7303 and 7627 the head of household falls below the ZBA.
The care credit already eliminates net tax on 7303.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 6 | 1982 | fiitax/v19/v28 3913.05 → 3442.00 · frate 29.22 → 31.00 · v17 780.50 → 0.00 · v18/v26 18219.50 → 16700.00 |
| 142 | 1979 | fiitax/v19/v28 41.86 → 291.16 · frate 14.00 → 15.68 · v17 0.00 → 47.98 · v18/v26 299.00 → 1951.02 |
| 143 | 1979 | fiitax/v19/v28 42.00 → 291.32 · frate 14.00 → 15.68 · v17 0.00 → 48.00 · v18/v26 300.00 → 1952.00 |
| 7303 | 1983 | v17 250.00 → 0.00 · v18 910.00 → 0.00 · v19/v28 100.10 → 0.00 |
| 7627 | 1983 | fiitax 737.71 → 464.93 · frate 17.35 → 19.20 · v17 788.45 → 0.00 · v18 9570.55 → 8059.00 · v19/v28 1405.40 → 1132.62 |

### [va-itemizer-ties.csv](../tests/expected/va-itemizer-ties.csv)

On 21–24 the single pass never deducts the next payment, so the state
marginal rate stays at 5.75%. On 31–34, 42, 44 and 46 the iterated trial
fails the strict test. A cent more in wages can still allow itemization on
the marginal return.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 21 | 1982 | fiitax/v19/v28 14162.00 → 13013.10 · srate 999.00 → 5.75 · v17 2.19 → 0.00 · v18/v26 43388.00 → 41090.19 |
| 22 | 1982 | fiitax/v19/v28 14162.00 → 13013.09 · srate 999.00 → 5.75 · v17 2.19 → 0.00 · v18/v26 43388.00 → 41090.19 |
| 23, 24 | 1982 | fiitax/v19/v28 14164.00 → 13014.98 · srate 999.00 → 5.75 · v17 1.96 → 0.00 · v18/v26 43392.00 → 41093.96 |
| 31 | 1982 | fiitax/v19/v28 13070.53 → 13013.10 · frate -99.00 → 47.13 · v17 2185.13 → 0.00 · v18/v26 41205.06 → 41090.19 |
| 32 | 1982 | fiitax/v19/v28 13070.53 → 13013.09 · frate -99.00 → 47.13 · v17 2185.13 → 0.00 · v18/v26 41205.06 → 41090.19 |
| 33, 34 | 1982 | fiitax/v19/v28 13072.42 → 13014.98 · frate -99.00 → 47.13 · v17 2185.11 → 0.00 · v18/v26 41208.85 → 41093.96 |
| 42 | 1982 | fiitax/v19/v28 1970.29 → 1968.33 · frate -99.00 → 21.85 · v17 2291.51 → 0.00 · v18/v26 11136.02 → 11127.53 |
| 44 | 1983 | fiitax/v19/v28 1768.56 → 1766.78 · frate -99.00 → 19.95 · v17 2291.51 → 0.00 · v18 11136.02 → 11127.53 |
| 46 | 1984 | fiitax/v19/v28 1688.20 → 1686.51 · frate -99.00 → 19.00 · v17 2291.51 → 0.00 · v18 11136.02 → 11127.53 |

### [va-mfs-itemizing-1987-88-stded.csv](../tests/expected/va-mfs-itemizing-1987-88-stded.csv)

Rows 12, 1977, 1979–1981 and 77 have itemizing spouses. Rows 51977–51979 and
51981 also deduct $100 of interest. Rows 61978, 61982 and 61986 retain
compulsory items even at zero tax. Rows 81 and 82 fall just below and
exactly on the separate ZBA. Singles 21982 and 21986 take the standard
treatment.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 12 | 1978 | fiitax 4988.00 → 5294.52 · frate 42.00 → 42.41 · v17 0.00 → 895.50 · v18 17650.00 → 18354.50 · v19/v28 5023.00 → 5329.52 |
| 1977 | 1977 | fiitax 4988.00 → 5294.52 · frate 42.00 → 42.41 · v17 0.00 → 895.50 · v18 17650.00 → 18354.50 · v19/v28 5023.00 → 5329.52 |
| 1979 | 1979 | fiitax/v19/v28 4683.00 → 5028.93 · frate 43.00 → 40.53 · v17 0.00 → 895.50 · v18/v26 17300.00 → 18104.50 |
| 1980 | 1980 | fiitax/v19/v28 4683.00 → 5028.93 · frate 43.00 → 40.53 · v17 0.00 → 895.50 · v18/v26 17300.00 → 18104.50 |
| 1981 | 1981 | fiitax/v19/v28 4624.46 → 4966.07 · frate 42.46 → 40.02 · v17 0.00 → 895.50 · v18/v26 17300.00 → 18104.50 |
| 21982 | 1982 | fiitax/v19/v28 3913.05 → 3442.00 · frate 29.22 → 31.00 · v17 780.50 → 0.00 · v18/v26 18219.50 → 16700.00 |
| 21986 | 1986 | fiitax/v19/v28 3208.47 → 2788.20 · frate 24.50 → 23.00 · v17 780.50 → 0.00 · v18 18139.50 → 16440.00 |
| 51977 | 1977 | fiitax 4988.00 → 5252.11 · frate 42.00 → 42.41 · v17 0.00 → 989.75 · v18 17650.00 → 18260.25 · v19/v28 5023.00 → 5287.11 |
| 51978 | 1978 | fiitax 4988.00 → 5252.11 · frate 42.00 → 42.41 · v17 0.00 → 989.75 · v18 17650.00 → 18260.25 · v19/v28 5023.00 → 5287.11 |
| 51979 | 1979 | fiitax/v19/v28 4683.00 → 4988.41 · frate 43.00 → 40.53 · v17 0.00 → 989.75 · v18/v26 17300.00 → 18010.25 |
| 51981 | 1981 | fiitax/v19/v28 4624.46 → 4926.05 · frate 42.46 → 40.02 · v17 0.00 → 989.75 · v18/v26 17300.00 → 18010.25 |
| 61978 | 1978 | v17 0.00 → 500.00 |
| 61982 | 1982 | v17 0.00 → 500.00 · v26 -2200.00 → -800.00 |
| 61986 | 1986 | v17 0.00 → 500.00 |
| 77 | 1978 | fiitax 4638.00 → 4948.38 · frate 42.00 → 39.59 · v17 0.00 → 861.00 · v18 16900.00 → 17639.00 · v19/v28 4708.00 → 5018.38 |
| 81 | 1978 | fiitax 5548.55 → 5548.58 · frate 45.00 → 42.41 · v17 0.00 → 1599.94 · v18 18919.00 → 18919.06 · v19/v28 5583.55 → 5583.58 |
| 82 | 1978 | v17 0.00 → 1600.00 |

### [wv-election-1983-86.csv](../tests/expected/wv-election-1983-86.csv)

These dependents have $1,800 each in self-employment income and property
taxes. Including the West Virginia payment makes items larger than earnings.
Both default trials preserve the actual expenses. Rows 1–3 now match the
state election on 101–103.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 1 | 1984 | fiitax/v19/v28 44.00 → 98.77 · siitax/staxbc 34.23 → 2.10 · frate 11.00 → 10.77 · srate 1.89 → 2.10 · v17 0.00 → 1802.10 · v18 400.00 → 897.90 · v35 0.00 → 1800.00 · v36 1630.00 → 100.00 |
| 2 | 1984 | fiitax/v19/v28 55.00 → 109.54 · siitax/staxbc 36.12 → 4.20 · frate 11.00 → 10.77 · srate 1.89 → 2.10 · v17 0.00 → 1804.20 · v18 499.99 → 995.79 · v35 0.00 → 1800.00 · v36 1719.99 → 199.99 |
| 3 | 1984 | fiitax/v19/v28 55.00 → 109.54 · siitax/staxbc 36.12 → 4.20 · frate 11.00 → 10.77 · srate 1.89 → 2.10 · v17 0.00 → 1804.20 · v18 500.00 → 995.80 · v35 0.00 → 1800.00 · v36 1720.00 → 200.00 |
| 101 | 1984 | fiitax/v19/v28 44.00 → 98.77 · frate 11.00 → 10.77 · v17 0.00 → 1802.10 · v18 400.00 → 897.90 |
| 102 | 1984 | fiitax/v19/v28 55.00 → 109.54 · frate 11.00 → 10.77 · v17 0.00 → 1804.20 · v18 499.99 → 995.79 |
| 103 | 1984 | fiitax/v19/v28 55.00 → 109.54 · frate 11.00 → 10.77 · v17 0.00 → 1804.20 · v18 500.00 → 995.80 |

### [wv-itemized-1983-86.csv](../tests/expected/wv-itemized-1983-86.csv)

Earnings exceed items for 1400016–1400019 and 1380030. A wage increase
offsets unused ZBA but can still affect taxable benefits. Earnings fall a
cent short on 1400020–1400023. On 8107, 8114 and 8122 items fall a cent
short with option 49 masking state tax.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 1400016, 1400017 | 1983 | fiitax/v19/v28 55.00 → 110.00 · frate 16.50 → 5.50 · v17 0.00 → 1267.85 · v18 500.00 → 1000.00 |
| 1400018, 1400019 | 1986 | fiitax/v19/v28 44.00 → 118.80 · frate 16.50 → 5.50 · v17 0.00 → 1250.00 · v18 400.00 → 1080.00 |
| 1400020 | 1983 | frate 15.00 → 0.00 · v17 0.00 → 1405.20 · v18 5999.99 → 6000.00 |
| 1400021 | 1984 | frate 15.00 → 0.00 · v17 0.00 → 1402.00 · v18 5999.99 → 6000.00 |
| 1400022 | 1985 | frate 15.00 → 0.00 · v17 0.00 → 1404.88 · v18 5999.99 → 6000.00 |
| 1400023 | 1986 | frate 15.00 → 0.00 · v17 0.00 → 1407.76 · v18 5999.99 → 6000.00 |
| 1380030 | 1984 | fiitax/v19/v28 55.01 → 110.00 · frate 24.75 → 13.75 · v17 0.00 → 1257.35 · v18 500.05 → 1000.00 |
| 8107 | 1983 | v17 0.00 → 2299.99 · v18 9500.01 → 9500.02 |
| 8114 | 1984 | v17 0.00 → 2299.99 · v18 9500.01 → 9500.02 |
| 8122 | 1985 | v17 0.00 → 2389.99 · v18 9410.01 → 9410.02 |

### [wv-review-v4.csv](../tests/expected/wv-review-v4.csv)

Earnings fall a cent below the ZBA even with large offsetting income
components. The extra cent in the marginal run exhausts the unused amount.
The exact tie on 9012 stays unchanged.

| ID | Year | Changed fields (before → after) |
|---|---|---|
| 9010 | 1984 | frate 16.00 → 0.00 · v17 0.00 → 1998.40 · v18 7999.99 → 8000.00 |
| 9011 | 1984 | frate 16.02 → 0.02 · v17 0.00 → 1998.40 · v18 7999.99 → 8000.00 |

## Verification

* The regular build and the bounds-checked build matched all 32,263
  snapshot rows, including the 74 new cases. The separate PolicyEngine
  comparison still reports 446 agreements and 133 disagreements.
* The bounds-checked input suite and the direct Fortran tests for
  pre-1987 inputs and law60 passed. The uninitialized-variable and
  ordering checks passed. The same eight records in the standard grid
  reported convergence warnings before and after the change.
* The Virginia boundary and tie checks, runner tests and source
  splitting tests passed. Supplemental checks of option 79 found
  convergence warnings on some 1960 returns projected into Rhode Island
  and Vermont. The requested 1975 and 1986 projections converged.
