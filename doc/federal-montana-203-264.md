# Federal and Montana verification for #203 and #264

## Federal results

- **1977–86 elderly credit.** [1978 Schedules R and RP](https://www.irs.gov/pub/irs-prior/f1040sr--1978.pdf),
  [1984 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1984.pdf) and
  [1986 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1986.pdf)
  distinguish age eligibility from qualifying public retirement or disability income.
  The CSV uses the count aged 65 or older. Under [IRC §22, formerly §37](https://www.law.cornell.edu/uscode/text/26/22),
  one qualifying filer starts at $2,500 and two at $3,750, doubled in 1984.
  Separate filers are assumed to have lived together. PUF records can supply
  a senior count without ages and retain their reported credit cap. Surviving
  spouses use the single $7,500 AGI threshold. In Montana case 1 the
  tentative credit is zero at age 40 and $525 at 65.
- **1978 minimum tax.** The $35 general credit is fully used against $149
  of regular tax. Restoring preferences cannot free more credit than was
  unused on the return ([Treasury, 57 FR 19254](https://www.govinfo.gov/content/pkg/FR-1992-05-05/pdf/FR-1992-05-05.pdf#page=14)).
  [Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1978.pdf) adds
  15% of ($15,000 excluded gain + $2,225 excess deductions − $10,000).
  With zero elderly credit, total tax is $114 + $1,083.75 = **$1,197.75**.
- **1977–78 business income.** [1977 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1977.pdf#page=2)
  and [1978 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf#page=2)
  limit reasonable compensation to 30% of net profit when capital and
  services are both material. The [CSV fields](../src/blocvars.for) cannot
  distinguish these businesses. TAXSIM retains the service assumption.
  The $30,000 wages plus $30,000 profit example gives $18,735. With only
  $9,000 of profit treated as services, the control gives $19,560.
- **1979–82 AMT.** Each extra wage dollar reduces the adjusted deduction
  preference by $0.60 in the test cases. The existing verbose calculation
  matches the measured rate, 40% of [25% through 1981](https://www.irs.gov/pub/irs-prior/f6251--1979.pdf)
  and [20% in 1982](https://www.irs.gov/pub/irs-prior/f6251--1982.pdf), yielding 10% and 8%.
- **1981 combined tax.** Under [ERTA §102](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=15),
  TAXSIM assumes gains and losses occurred after June 9 because sale dates
  are unavailable. [Form 4726 lines 21–33](https://www.irs.gov/pub/irs-prior/f4726--1981.pdf)
  cap $119,200 of service income at $119,000 of ordinary taxable income.
  Only the schedule tax gets the 1.25% reduction. The result is
  $13,392 × 0.9875 + $38,750 + $15,000 = **$66,974.60** at a 50% wage rate.
- **1984 example.** [Issue #249's Wisconsin input](../tests/cases/wi-2020-ui-eitc.csv)
  is a separate return with one dependent. Under the continuous
  [1984 schedules](https://www.irs.gov/pub/irs-prior/i1040--1984.pdf#page=42)
  it owes **$297.50** on Schedule Y. A single filer without dependents
  owes **$353** on Schedule X. Both receive zero elderly credit.
- **1996 and 2008.** Both fixes were already in `law87.for`.
  [Form 2441](https://www.irs.gov/pub/irs-prior/f2441--1996.pdf) gives
  $2,400 × 23% = $552. Montana deducts $6,000 + $1,860 − $552 = **$7,308**.
  [IRC §6428](https://www.govinfo.gov/content/pkg/PLAW-110publ185/pdf/PLAW-110publ185.pdf#page=2)
  and the [2008 worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2008.pdf#page=62)
  use tax including AMT after other nonrefundable credits and before the CTC.
  The minimum and child supplement require $3,000 of qualifying income or
  positive net tax with gross income above the filing threshold. Phaseout
  is 5% above $75,000 ($150,000 joint). With no advance payment the two
  rebates are **$300** and **$900** ($600 plus $300 for one child under 17).

## Montana standard deduction

Checked all 47 years from 1977 through 2023 for single, separate, joint
and head-of-household filers. The 2024 tax system uses a separate routine.

| Years | Basis for the limits |
| --- | --- |
| 1977–80 | [HB 925 §11](https://courts.mt.gov/external/leg/bills/1979/house/HB925.pdf#page=21) raised the single ceiling from $500 to $1,000 in 1979. |
| 1981–84 | [House Taxation exhibit](https://courts.mt.gov/external/leg/1985/house/01-23-htax.pdf#page=21) shows independently rounded joint limits, including $3,290 in 1981 and $3,610 in 1983. Heads of household used the single ceiling. |
| 1985–2004 | [HB 631](https://courts.mt.gov/external/leg/bills/1983/house/HB631.pdf#page=8) and [HB 34](https://courts.mt.gov/external/leg/bills/1985/house/HB034.pdf#page=7) give joint and head-of-household filers twice the rounded single ceiling. [ACIR table 15](https://library.unt.edu/gpo/acir/SFFF/sfff-1995-vol-1.pdf#page=57) confirms the missing $2,690 entry for 1994 that shifted the table through 2010. |
| 2005–23 | [2005 MCA §15-30-122](https://mca.legmt.gov/bills/2005/mca/15/30/15-30-122.htm), [DOR biennial report p. 58](https://archive.legmt.gov/content/Committees/Interim/2013-2014/Revenue-and-Transportation/Meetings/June-27-2013/DOR%20Biennial-Report-2010-2012.pdf#page=58) and [archived Montana forms and rate tables](https://taxsim.nber.org/historical_state_tax_forms/MT/). The [legislative study p. 18](https://www.leg.mt.gov/content/Committees/Interim/2011-2012/Revenue-and-Transportation/Minutes/September%202011/sept-26/Exhibit013.pdf#page=18) confirms $4,010 in 2008 and $3,950 in 2009, yielding **$8,020** and **$7,900** on #183 rows 2 and 3. |

Where annual forms were unavailable, the check used [statutory indexing](https://mca.legmt.gov/bills/1999/mca/15/30/15-30-122.htm)
and [June CPI-U](https://data.bls.gov/timeseries/CUUR0000AA0), rounded to
the nearest $10. The bases were $1,500 in June 1980 and $3,560 in June 2005.

## Verification and snapshot audit

The build, full snapshot suite, unset-variable and row-order check,
bounds-checked input suite, and direct PUF tests passed. Existing
convergence warnings were unchanged. Independent checks covered 10,000
1981 returns, 110,000 pre-1998 credit calculations and 188 Montana year
and filing-status combinations.

All 29 changes to existing expected rows were checked.

| Rows | Result |
| --- | --- |
| 23 Montana itemizers | Only `v34` changed. Itemized deductions exceed both ceilings. |
| `state-property-credits-standard-pass` 2701 | The 2007 ceiling fell $200. Tax rose $13.80 at 6.9% with the $140 credit unchanged. |
| `preference-disclosures` 9 and 11 | Combined tax is $18,974.60 and $66,974.60, both at 50%. |
| `investment-interest` and `investment-interest-review` 27 | Tax is $25,216.20. The $20,000 trial allows $15,000 more interest, lowering tax to $17,325.73 for a −39.45% rate. |
| `ne-1977-review-v4` 563 | Federal tax is $78,962.19. Nebraska uses $79,640 before the rate reduction, giving $11,946 at 15% and $11,918 after the $28 credit. |
