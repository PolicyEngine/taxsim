# California deductions and credits, issue 270

The [regression cases](../tests/cases/ca-270-credits-thresholds.csv) use
`taxsimid` for the references below. On `origin/main` at `78d7680d`,
two [reported examples](https://github.com/PolicyEngine/taxsim/issues/270)
already matched the forms. In case 10 the 1992 care credit stopped at
zero tax. In case 60 the 2024 joint itemized deduction was $39,383.14.
Both remain controls. Case 1 had twice the expected marginal rate and
case 11 reported $60 in `v40` without paying the refund.

## Employee expenses

TAXSIM treats `d(27)` as an adjustment to income. The 1977–86
California calculation includes it once in `adj` (see
[1985 Form 540, line 30][85]). From 1987 California starts from
federal AGI, which already deducts it in `law87.for` or `19la.for`.
The [2024 federal Schedule 1, line 12](https://www.irs.gov/pub/irs-prior/f1040s1--2024.pdf#page=2)
adjustment is distinct from expenses subject to the 2% floor on
[Schedule CA, Part II, lines 19–22][ca24]. Keep it out of both the
regular and whole-dollar itemized calculations. There is no CSV
amount column. In case 1 a $100 step on `mtr=27` saves $9.30 of
California tax, fixing `srate` from −18.60% to −9.30%.

## CSV limitation on investment interest

**California treats all of `otheritem` as subject to the limitation.**
The CSV maps the entire amount to `d(66)`. It cannot identify investment
interest or any other protected portion. [Investment interest](../README.md#investment-interest)
has a separate internal slot, `d(57)`, accessible as a marginal change
with `mtr=57` and option 52. This changes the second calculation only.

The worksheet subtracts protected deductions before computing its
80% cap. In 1991–2002 use allowed federal investment interest
(`c(236)`, interest less mortgage in `nlaw.for`). From 2003 FTB 3526
also counts qualified dividends. Use the California amount in the
deduction and protect it through [2016, worksheet line 2](https://www.ftb.ca.gov/forms/2016/16_540cains.pdf).
From [2017](https://www.ftb.ca.gov/forms/2017/17-540ca-instructions.html)
line 2 specifies federal Schedule A, initially line 14 and then
line 9 from 2018. In all periods only allowed interest is protected.

At $600,000 AGI, case 40 retains $5,000 of $25,000 in `otheritem`
and owes $57,774.66. In case 41 a separate $25,000 interest step
against $25,000 of interest income preserves the full deduction under
[2020 Schedule CA, line 29](https://www.ftb.ca.gov/forms/2020/2020-540-ca-instructions.html).
The step starts at the standard deduction and ends at $575,000 taxable
income. [Schedule X](https://www.ftb.ca.gov/forms/2020/2020-540-booklet.html#2020-California-Tax-Rate-Schedules)
gives $31,152.48 + 11.3% × ($575,000 − $359,407) = $55,514.49.
TAXSIM's indexed brackets give $55,514.66. Cases 42–48 keep both
endpoints itemized and isolate the full marginal rate.

## Credit order

| Years | Child and dependent care | Rent |
|---|---|---|
| 1977–92 | Nonrefundable | Refundable |
| 1993–97 | Unavailable | Suspended |
| 1998–99 | Unavailable | Nonrefundable |
| 2000–10 | Refundable | Nonrefundable |
| 2011 onward | Nonrefundable | Nonrefundable |

[FTB Form 540X, page 4](https://www.ftb.ca.gov/forms/2016/16_540xins.pdf#page=4)
dates refundable rent to 1973–92 and explains the later changes.
The [Legislative Analyst's history of the credit](https://lao.ca.gov/1999/tax_expenditure_299/tep_299_incometax4.html)
also records the $37 amount in cases 20 and 39, the increase to
$60 single and $137 joint or head of household in 1979 and the
later reduction from $137 to $120.
[1993 Form 540](https://web.archive.org/web/20101124011747/http://www.ftb.ca.gov/forms/93_forms/93_540.pdf#page=2)
omits both credits. [1998 Form 540, line 31](https://eformrs.com/Forms98/States98/CA/CA540.PDF)
places rent among the nonrefundable credits.

* In 1977–84, care is 3% of eligible expenses up to $2,000 for one
  qualifying person or $4,000 for two or more, limited by earnings.
  Reduce the credit by 2% per $100 of California AGI over $15,000.
  TAXSIM interpolates by default and counts full $100 amounts under
  option 88. Apply care after exemptions and, in 1977–78, solar
  credit. See [1977 ch. 1079 §14](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1977/77Vol2.PDF#page=994),
  [1979 ch. 1168 §6](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1979/79Vol3.PDF#page=1089),
  [1981 ch. 1130 §1](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1981/81Vol3.PDF#page=1165)
  and [1983 ch. 488 §11](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1983/83Vol2.pdf#page=267).
* In [1985][85] and [1986][86], lines 51–54 apply exemptions and
  care before the zero floor. Lines 70–73 apply the low-income
  credit before preference tax. Rent is a payment on line 79.
  [1985 ch. 1461 §§5.5, 7](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1985/85Vol3.PDF#page=1112)
  allows 10% of the federal credit through $20,000 of California AGI
  and 5% above. Case 23 removes the CSV dividend marker at the boundary.
* In [1987](https://web.archive.org/web/20101124014442/http://www.ftb.ca.gov/forms/87_forms/87_540.pdf)
  line 20, [1988](https://web.archive.org/web/20101124014042/http://www.ftb.ca.gov/forms/88_forms/88_540.pdf)
  line 21, [1989](https://web.archive.org/web/20101124013603/http://www.ftb.ca.gov/forms/89_forms/89_540.pdf)
  line 23 and [1990](https://web.archive.org/web/20101124013037/http://www.ftb.ca.gov/forms/90_forms/90_540.pdf)
  line 26, use [30% of the federal credit before the federal tax cap](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1987/87Vol3.PDF#page=14).
  In [1991](https://web.archive.org/web/20101124012602/http://www.ftb.ca.gov/forms/91_forms/91_540.pdf#page=2)
  and [1992, line 26](https://taxsim.nber.org/historical_state_tax_forms/CA/1992/1992CA.pdf#page=27)
  use 30%, 25%, 20% and 15%, changing above $40,000, $70,000 and
  $100,000 of federal AGI. See [1990 ch. 1349 §§4–5](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1990/90Vol4.PDF#page=145)
  and [1992 Form 2441, line 16](https://www.irs.gov/pub/irs-prior/f2441--1992.pdf).

From 1987 the [tentative minimum tax](ca-schedule-p.md#credit-limits)
limits nonrefundable care even when no additional AMT is due. In
1985–91 the [low-income percentage](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1990/90Vol3.PDF#page=134)
applies to the remaining tax after care. The existing indexed
low-income bands are approximate. In case 38, [1985 lines 7 and 9][85]
give $84 joint plus $13 for a dependent. The previous index gave $82
joint. From $220.34 subtract $97 of exemptions and $26 of care to
leave $97.34. The 20% credit rounds to $19 under option 88.
Report allowed care in `v38` and total credits in `v40`. Refundable
credits reduce liability after other taxes.

On [1992 Form 540, lines 21–43](https://taxsim.nber.org/historical_state_tax_forms/CA/1992/1992CA.pdf#page=23)
case 10 has $73.14 of regular tax and $124 of exemptions. No care
credit fits. In case 13 only $51.23 fits and the renter still gets
$120. [Schedule H, lines 8–9](https://taxsim.nber.org/historical_state_tax_forms/CA/1992/1992CA.pdf#page=6)
allows $60 through $20,720 of California AGI for single or separate
filers, then $30 through $21,238. The other statuses double both
amounts and thresholds. Line 40 pays the $60 in case 11 despite
zero income. See also [former §17053.5(a), (j) and (k)](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1991/91Vol1.PDF#page=713).

From 1998 the nonrefundable credit is $60 for single and separate
filers and $120 for the others, with twice the income limit. A filer
whom somebody else can claim (`mstat=8`) files as single, so the $60
and the single limit apply with a child, too. The
[2024 record, questions 4 and 5](https://www.ftb.ca.gov/forms/2024/2024-540-booklet.html#Nonrefundable-Renter-s-Credit-Qualification-Record)
bars such a filer only after more than half the year in the home of the
person who can claim them. The input doesn't say where they lived.
TAXSIM takes rent in `rentpaid` to mean a home of their own.

## Annual thresholds

The [1991–2025 table with annual FTB sources](ca-schedule-p.md#regular-tax-and-itemized-deductions)
gives the three separate federal AGI starts used by both calculations.
Form 540 uses line 21 through 2008 and line 32 thereafter. Schedule
CA uses line 29 in 1991–92, 38 in 1993–96, 39 in 1997, 40 in 1998–2001,
41 in 2002, 40 in 2003, 42 in 2004, 43 in 2005–17 and 29 from 2018.
The archived 1991 and 1993 Forms 540 lack the line 21 worksheets.
Their Schedule CA amounts agree with [1991 ch. 117 §13](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1991/91Vol1.PDF#page=717)
and [§17](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1991/91Vol1.PDF#page=727).
Index each 1991 start separately by 3.6% then 2.5% for 1993
([June California CPI](https://www.dir.ca.gov/oprl/cpi/entireccpi.pdf)).

* Schedule CA subtracts the smaller of 80% of affected deductions and
  6% of excess AGI. [2024 Schedule CA][ca24] and [Form 540, line 32](https://www.ftb.ca.gov/forms/2024/2024-540-booklet.html)
  both give $244,857 single/separate, $367,291 head of household and
  $489,719 joint/qualifying surviving spouse. Case 60 retains
  $40,000 − 6% × ($500,000 − $489,719) = $39,383.14.
* Each exemption loses $6 per started $2,500 ($1,250 separate).
  Option 88 uses whole-dollar AGI, rounding half up. Default mode
  prorates the steps. In 1991–97 apply the reduction to all exemptions
  through the last positive band. In 1992 this is $25,000 of excess
  ($12,500 separate). From 1998 use separate zero floors for personal
  and dependent credits. Status 5 uses Schedule Y and two personal
  exemptions throughout the limitation years.
* On the baseline, itemization already used the published amounts from
  1998 onward. Exemptions still used multiples for most filers, starting
  $1 early even for singles in 2010 and [2025](https://www.ftb.ca.gov/forms/2025/2025-540-booklet.html).
  The correct single starts are $162,186 and $252,203.

## Existing snapshot audit

These are all 14 changed rows under `tests/expected`. IDs are
`taxsimid`. All fields outside the changes listed stayed identical.

| Snapshot | IDs | Changes and check |
|---|---|---|
| ca-deduction-order | 14 | 2010 `v40` and `sptcr` 80.24 → 80.25. $99 − $6 × (170,000 − 162,186) / 2,500 = $80.2464. |
| ca-historical-amt | 288, 2881 | 1987 `sptcr` 171.48 → 102.00. In both returns $102 of exemptions exhausts $69.48 of tax. No balance remains for the low-income percentage. |
| ca-schedule-p | 8, 9, 10, 11, 12, 13 | 1987–92 respectively, `siitax` 0 → −60 each. Both regular tax and AMT are zero. Each $60 already in `v40` is refundable. |
| ca-schedule-p | 67 | 1996 `staxbc` 101.83 → 101.84 and `samt` 4,098.17 → 4,098.16. [Schedule Y](https://web.archive.org/web/20101124002559/http://www.ftb.ca.gov/forms/96_forms/96_resbk.pdf#page=46) gives 1% × $9,816 + 2% × $184. Total remains $4,200. |
| deduction-convergence | 4 | 2024 `v40` and `sptcr` 248.63 → 248.65, `siitax` 34,743.46 → 34,743.44. Two credits give $298 − $12 × 10,281 / 2,500. |
| payments-2020-returns | 1606 | 2022 `v40` and `sptcr` 423.68 → 423.71, `siitax` 38,015.70 → 38,015.67. $713 − $18 × (500,000 − 459,821) / 2,500. The $600 payment is unchanged. |
| payments-2020-returns | 1607 | 2022 `v40` and `sptcr` 423.67 → 423.70, `siitax` 38,615.80 → 38,615.77. Same calculation with $500,001 AGI and no payment. |
| state-care-earnings-335 | 34 | 1984 `srate` 3.00 → 3.60. At $15,000 AGI, $1,000 of lower-spouse earnings supports $30 of care. Losing 2% of $30 per $100 adds 0.60 percentage points. |

## Verification

The build, snapshot suite, uninitialized-variable check and bounds
input check passed. The bounds build also reproduced all 78 new
cases. Additional checks compared each of five filing statuses at
and $1 above the published start in every year from 1991 to 2025.
The itemized deduction fell by $0.06 and the exemption credit fell
by $6 per exemption in all 175 pairs under option 88. A $100 step in
`d(27)` matched the tax effect of reducing wages by $100 in all 49
years from 1977 through 2025 on the case 1 inputs.

[85]: https://web.archive.org/web/20101124015320/http://www.ftb.ca.gov/forms/85_forms/85_540.pdf
[86]: https://web.archive.org/web/20101124014839/http://www.ftb.ca.gov/forms/86_forms/86_540.pdf
[ca24]: https://www.ftb.ca.gov/forms/2024/2024-540-ca-instructions.html
