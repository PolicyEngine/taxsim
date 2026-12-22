# Schedule E, federal deductions and child credit rates

I ran [#247 and its comments](https://github.com/PolicyEngine/taxsim/issues/247)
on a fresh build of `origin/main` at `c45a6340`, including #633 and #636
(#229). IDs refer to the [regression cases](../tests/cases/la-or-actc-ia-247.csv).
Option 30 enables Option 88 and skips the marginal trial. [The runner](../tests/run.py)
also checks verbose deductions and internal rates. I checked Oregon and
Iowa for every state year from 1977 through 2025.

## State worksheets

* **Louisiana 1–16.** [1999 Schedule E, 4J](https://dam.ldr.la.gov/taxforms/540sADE%281_99%29.pdf#page=2)
  takes the lower allocation. Under Option 88, truncate 16,439 / 120,000 to
  13.69% before multiplying by 300. The result falls from 41.10 to 41.07.
  Remove the synthetic dividend and its effect on taxable benefits for this
  ratio. At an exact 13.60% tie the next cent can lower the ratio to 13.59%.
  IDs 15–16 give a continuous default rate of 1.65% and a stepped rate of −2.76%.
  [2000](https://dam.ldr.la.gov/taxforms/540DE%281_00%29.pdf#page=2),
  [2002](https://dam.ldr.la.gov/taxforms/540%281_02%29F.pdf#page=4),
  [2008](https://dam.ldr.la.gov/taxforms/IT540i%28WEB%2908.pdf#page=6),
  [2020](https://dam.ldr.la.gov/taxforms/IT540i%282020%29.pdf#page=8)
  and [2021, 4I](https://dam.ldr.la.gov/taxforms/IT540i%282021%29%20Instructions.pdf#page=9)
  use the same precision. The [2001 instructions](https://dam.ldr.la.gov/taxforms/540i%281_01%29.pdf#page=2)
  refer to Schedule E. I inferred its precision from 2000 and 2002.
  I found no 1998 schedule and left earlier years unchanged. In 2021
  Option 88 now also honors the lower allocation, 359.75 in ID 13.
* **Oregon 20–31.** The [1999 DOR glossary](https://www.oregon.gov/dor/programs/gov-research/Documents/PIT99%20Report.pdf#page=189)
  and [ORS 316.680, .685 and .695](https://www.oregonlegislature.gov/bills_laws/archive/1999ors316.pdf#page=64)
  give 1,800 regular tax + 800 AMT − 1,500 credits = 1,100, previously 300.
  Taxable income falls from 28,200 to 27,400. Both routines include AMT
  before existing adjustments and caps, including the [1997](https://www.oregon.gov/dor/programs/gov-research/Documents/PIT97%20Report.pdf#page=180)
  standard deduction trial. [Oregon's 1979 subtraction](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1979-Chapter-316.pdf#page=11)
  includes the [new AMT](https://www.irs.gov/pub/irs-prior/f6251--1979.pdf).
  The separate 1977–78 minimum tax is unchanged. For years before the
  [forms archive](https://www.oregon.gov/dor/forms/pages/forms-and-publications-archive.aspx)
  I used historical statutes and DOR reports. Form 40 starts with federal
  tax after nonrefundable credits on Form 1040 line [13 in 2018](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-40-fy_101-043_2018.pdf#page=14),
  [14 in 2019](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-40-fy_101-043_2019.pdf#page=13)
  and 22 from [2020](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2020.pdf#page=13)
  through [2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=14).
  [OR-17 p. 71](https://www.oregon.gov/obtp/Documents/2025%20OR%2017.pdf#page=71) explicitly includes AMT.
* **Iowa 100–106.** Report the deduction already used through 2022.
  In 1999 the display changes from 0 to 1,950, leaving
  120,000 − 111,750 − 1,950 = 6,300 taxable. Option 79 follows state law.
  Compare §422.9 in [1999](https://www.legis.iowa.gov/DOCS/IACODE/1999/422/9.html),
  [2022](https://www.legis.iowa.gov/docs/code/2022/422.9.pdf) and
  [2023](https://www.legis.iowa.gov/docs/code/2023/422.9.pdf).

## Federal worksheets

* **ACTC under AMT 40–58.** CSV and the primary wage report already gave
  26%, 26% and −7.65%. Internal ACTC and total rates gave 14%, 14% and
  −7.65% in both years. Reuse #148's one-cent wage trial with the federal
  year’s routine, payroll before Option 49 and the state deduction fixed.
  [2024](https://www.irs.gov/pub/irs-prior/f6251--2024.pdf) and
  [2025](https://www.irs.gov/pub/irs-prior/f6251--2025.pdf) Form 6251 give
  26% × 22,100 = 5,746. Schedule 8812 lines 12–27 leave 254 or 204 in
  [2024](https://www.irs.gov/pub/irs-prior/f1040s8--2024.pdf) and 854 or
  804 in [2025](https://www.irs.gov/pub/irs-prior/f1040s8--2025.pdf).
  The continuous phaseout adds five points. At 2,500 wages payroll limits
  the refund to 191.25. ID 58 distinguishes the first cent (15%) from the
  dollar (25.89%).
* **Early ACTC 60–79.** #341 already fixed line 8 of Form 8812
  ([1998](https://www.irs.gov/pub/irs-prior/f8812--1998.pdf),
  [1999](https://www.irs.gov/pub/irs-prior/f8812--1999.pdf),
  [2000](https://www.irs.gov/pub/irs-prior/f8812--2000.pdf)).
  Subtract the allowed credit from the phased-down amount on the
  [1998 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1998.pdf#page=32)
  or Pub. 972 line 8 in [1999](https://www.irs.gov/pub/irs-prior/p972--1999.pdf#page=2)
  and [2000](https://www.irs.gov/pub/irs-prior/p972--2000.pdf#page=3).
  At 90,000 wages all 450/750/750 is used. For [#164 item 2](https://github.com/PolicyEngine/taxsim/issues/164),
  [modified AGI](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=27)
  is 22,000 + 75% × 4,000 = 25,000. Line 5 binds. Option 88 now uses
  Pub. 596's two-or-more-child column for both EIC and Form 8812.
  Subtract AMT after the lookup ([1998](https://www.irs.gov/pub/irs-prior/p596--1998.pdf#page=15),
  [1999](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=33),
  [2000](https://www.irs.gov/pub/irs-prior/p596--2000.pdf#page=32)).
  Payroll of 1,989 less EIC of
  [1,068](https://www.irs.gov/pub/irs-prior/p596--1998.pdf#page=24),
  [1,170](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=51) or
  [1,290](https://www.irs.gov/pub/irs-prior/p596--2000.pdf#page=49)
  gives 921/819/699. The continuous defaults remain 916.04/813.92/693.49.
* **Medicare 80–82.** #615 already counted half of [Form 8959 line 13](https://www.irs.gov/pub/irs-prior/f8959--2023.pdf).
  Schedule 8812 worksheet line 7 in [2023](https://www.irs.gov/pub/irs-prior/i1040s8--2023.pdf#page=9),
  [2024](https://www.irs.gov/pub/irs-prior/i1040s8--2024.pdf#page=9)
  and [2025](https://www.irs.gov/pub/irs-prior/i1040s8--2025.pdf#page=9)
  adds 0.45% × (923.50 − 1). With each year's [wage base](https://www.ssa.gov/oact/cola/cbb.html)
  the refunds are 13,632.18, 14,152.98 and 14,617.98.
* **EIC 90–97.** #636 already applied [§32(a)–(b)](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/pdf/USCODE-2023-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf)
  and [Pub. 915 Worksheet 1](https://www.irs.gov/pub/irs-prior/p915--2023.pdf#page=8).
  The declining AGI limit gives 21.06% × 1.85 = 38.96% or
  21.06% × 1.50 = 31.59%. The earnings phase-in stays at −45%.

## Existing snapshot audit

All 12 changes use Option 30. The printed EIC updates `v25` and
`fiitax` equals its negative because CTC covers regular tax. All other
fields are unchanged. The IDs below are `taxsimid` values.

| Fixture and IDs | Modified AGI | Continuous EIC → table |
|---|---:|---:|
| fed-eitc-magi 3, 10 and fed-eitc-magi-years 7 | 21,000 | [1,915.36 → 1,910](https://www.irs.gov/pub/irs-prior/p596--1998.pdf#page=24) |
| fed-eitc-magi 4, 11 | 21,000 | [2,017.48 → 2,012](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=50) |
| fed-eitc-magi 5, 12 | 21,000 | [2,137.91 → 2,133](https://www.irs.gov/pub/irs-prior/p596--2000.pdf#page=48) |
| fed-eitc-magi 15 | 21,858.70 | [1,836.63 → 1,833](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=50) |
| fed-eitc-magi-scorp 3, 4 | 24,000 | [1,385.68 → 1,380](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=51) |
| fed-eitc-magi-scorp 5, 6 | 23,750 | [1,558.76 → 1,553](https://www.irs.gov/pub/irs-prior/p596--2000.pdf#page=49) |
