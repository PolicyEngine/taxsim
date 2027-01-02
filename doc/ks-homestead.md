# Kansas homestead refund (K-40H)

[K.S.A. 79-4504](https://kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_045_0000_article/079_045_0004_section/079_045_0004_k/)
pays the claim from the income tax refund fund. In [17ks.for](../src/17ks.for),
`kstax` subtracts the full payment after other credits. Following
[Missouri](../src/26mo.for) and [Oklahoma](../src/37ok.for), `v37` reports
the property claim. On returns with a payment, total credits (`v40`) equal
tax before credits (`staxbc`) less final tax (`siitax`), before output
rounding. Kansas's 1986–97 food refund remains in `sptcr`. The state
earned income credit and the 1998–2012 food refund are also paid above
the tax, and count in `v40`. From 2013 through 2024,
only the food credit used against tax counts in `v40`.

For the food credit, a dependent whose age is given as zero cannot
qualify the household alone. If someone else qualifies, the dependent
still counts as an exemption. A child must be claimed on
the federal return to qualify the household. With only `depx`, the food
credit and the homestead calculation assume that the dependents are children.

A filer claimed by someone else has no federal exemption of their own
from 1987, and none for dependents from 2005 (IRC 152(b)(1)). Through 2023
the Kansas exemptions count the federal ones (K.S.A. 79-32,121). From 2024
the filer has $9,160 even if claimed, and only the $2,320 for each
dependent needs a federal exemption. So does the food
credit (K.S.A. 79-32,271(d) from 2015, and line E of the 2013-14 K-40).
The food refund of 1998-2012 also counts the filer, because K.S.A.
79-3633, as amended in 1998, defines a household as "a claimant and all
other persons for whom a personal exemption is claimed who together
occupy a common residence". TAXSIM assumes that they live together and
that nobody else's refund counts the filer.

For these filers the K-40 booklets say something else. In who counts and
which exemptions they get, TAXSIM follows the statutes.
The booklets for 2002-2023 give such a filer 0 Kansas exemptions, so
nothing for dependents in 2002-2004 and no food refund through 2012. The
one for 2024 gives a filer who is 55 all year one food credit of $125.

## Food sales tax refund, 1998-2012

Both limits are included. [1998 chapter 130 §33](https://kslegislature.gov/historical_data/sessionlaws/1998/1998_O_SessionLaws_Chapter130.html)
prints the first row, and [2000 chapter 140 §12](https://kslegislature.gov/historical_data/sessionlaws/2000/2000_O_SessionLaws_Chapter140.html)
repeats it. [2002 chapter 185 §8](https://kslegislature.gov/historical_data/sessionlaws/2002/2002_O_SessionLaws_Chapter185.html)
raised the payments and indexed the limits from 2002.
[2006 chapter 202 §4](https://kslegislature.gov/historical_data/sessionlaws/2006/2006_O_SessionLaws_Chapter202.pdf)
indexed the payments too. [2010 chapter 160 §7](https://kslegislature.gov/historical_data/sessionlaws/2010/2010_O_SessionLaws_Chapter160.pdf)
set new amounts. The booklets print each year's result, in the text of
the refund line. The larger payment isn't always twice the smaller one.

| Tax year | Income up to | Pays for each exemption | Income up to | Pays |
|---|---:|---:|---:|---:|
| 1998-2001 | $12,500 | $60 | $25,000 | $30 |
| [2002](https://www.ksrevenue.gov/pdf/ip02.pdf#page=14) | $12,900 | $72 | $25,800 | $36 |
| [2003](https://www.ksrevenue.gov/pdf/ip03.pdf#page=8) | $13,150 | $72 | $26,300 | $36 |
| [2004](https://www.ksrevenue.gov/pdf/ip04.pdf#page=18) | $13,450 | $72 | $26,900 | $36 |
| [2005](https://www.ksrevenue.gov/pdf/ip05.pdf#page=19) | $13,800 | $72 | $27,600 | $36 |
| [2006](https://www.ksrevenue.gov/pdf/ip06.pdf#page=13) | $14,300 | $75 | $28,600 | $37 |
| [2007](https://www.ksrevenue.gov/pdf/ip07.pdf#page=13) | $14,850 | $78 | $29,700 | $38 |
| [2008](https://www.ksrevenue.gov/pdf/ip08.pdf#page=13) | $15,150 | $80 | $30,300 | $39 |
| [2009](https://www.ksrevenue.gov/pdf/ip09.pdf#page=16) | $15,950 | $84 | $31,900 | $41 |
| [2010](https://www.ksrevenue.gov/pdf/ip10.pdf#page=9) | $17,500 | $90 | $35,000 | $45 |
| [2011](https://www.ksrevenue.gov/pdf/ip11.pdf#page=6) | $17,700 | $91 | $35,400 | $46 |
| [2012](https://www.ksrevenue.gov/pdf/ip12.pdf#page=6) | $18,350 | $94 | $36,700 | $47 |

## Annual limits

Each link opens the K-40H line 14 table. The upper limit on line 10 is
inclusive. [K.S.A. 79-4508(d)](https://www.kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_045_0000_article/079_045_0008_section/079_045_0008_k/)
indexes the ceiling starting in 2005. Use the published amount each year,
including the decrease in 2010.

| Tax year | Household income | Tax year | Household income |
|---|---:|---|---:|
| [2007](https://kslegislature.gov/historical_data/minutes/2008/2008_S_Min_ATX_0319.pdf#page=20) | $29,100 | [2017](https://www.ksrevenue.gov/pdf/k-40hbook17.pdf#page=3) | $34,450 |
| [2008](https://www.ksrevenue.gov/pdf/k-40hbook08.pdf#page=6) | $29,700 | [2018](https://www.ksrevenue.gov/pdf/k-40hbook18.pdf#page=3) | $35,000 |
| [2009](https://www.ksrevenue.gov/pdf/k-40hbook09.pdf#page=19) | $31,300 | [2019](https://www.ksrevenue.gov/pdf/k-40hbook19.pdf#page=3) | $35,700 |
| [2010](https://www.ksrevenue.gov/pdf/k-40hbook10.pdf#page=8) | $30,800 | [2020](https://www.ksrevenue.gov/pdf/k-40hbook20.pdf#page=3) | $36,300 |
| [2011](https://www.ksrevenue.gov/pdf/k-40hbook11.pdf#page=8) | $31,200 | [2021](https://www.ksrevenue.gov/pdf/k-40hbook21.pdf#page=3) | $36,600 |
| [2012](https://www.ksrevenue.gov/pdf/k-40hbook12.pdf#page=8) | $32,400 | [2022](https://www.ksrevenue.gov/pdf/k-40hbook22.pdf#page=3) | $37,750 |
| [2013](https://www.ksrevenue.gov/pdf/k-40hbook13.pdf#page=3) | $32,900 | [2023](https://www.ksrevenue.gov/pdf/k-40hbook23.pdf#page=3) | $40,500 |
| [2014](https://www.ksrevenue.gov/pdf/k-40hbook14.pdf#page=3) | $33,400 | [2024](https://www.ksrevenue.gov/pdf/k-40hbook24.pdf#page=3) | $42,600 |
| [2015](https://www.ksrevenue.gov/pdf/k-40hbook15.pdf#page=3) | $34,000 | [2025](https://www.ksrevenue.gov/pdf/k-40hbook25.pdf#page=3) | $43,389 |
| [2016](https://www.ksrevenue.gov/pdf/k-40hbook16.pdf#page=3) | $34,100 | | |

The Legislature archived the [2007 claim](https://kslegislature.gov/historical_data/minutes/2008/2008_S_Min_ATX_0319.pdf#page=18)
with the table. [KDOR's 2007 instructions](https://www.ksrevenue.gov/pdf/geninst07.pdf#page=3)
give $29,700 for food sales tax and $29,100 for homestead.

## Rules and input assumptions

* **Claimant.** [K.S.A. 79-4502](https://www.kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_045_0000_article/079_045_0002_section/079_045_0002_k/)
  and [K-40H lines 1–3](https://www.ksrevenue.gov/pdf/k-40h25.pdf)
  require 55 throughout the year, equivalent to 56 at year-end. Either
  spouse may qualify. A resident dependent child must have been born
  before the claim year and be under 18 throughout it. Use ages 1–17
  when supplied. Counts alone cannot distinguish infants or reliably
  separate 17 from 18. Assume one full-year resident household per return
  regardless of filing status. The CSV lacks disability and survivor
  information. The existing blindness indicator still qualifies.
* **Income.** [Lines 4–10](https://www.ksrevenue.gov/homesteadbook25.html)
  count pensions, business income even during the 2013–16 Kansas
  exclusion, unemployment, and cash assistance. Add back a net capital
  loss. From 2008 add back each business, rental and partnership loss by
  itself. In 2005–07 add back only their net loss, after the profits of
  other businesses, rentals and partnerships. From 2008 line 4 is
  Kansas adjusted gross income for whoever files a K-40, needed or not
  ("If you filed a 2010 Kansas Income Tax Return",
  [2010 booklet, line 4](https://www.ksrevenue.gov/pdf/k-40hbook10.pdf)).
  A household that files none enters wages, pensions and other income on
  separate lines, without federal adjustments. K.S.A. 79-4502(a) itself
  starts from adjusted gross income for everybody. TAXSIM assumes that a
  household that needs no return files one for the refundable earned
  income credit, and otherwise when that gives it the lower income. Apart
  from rounding, Kansas adjusted gross income is never the higher one. So
  the separate lines count only with option 88, for a household without
  the credit, when they round to less. It adds back the losses in either
  mode. Replace federally taxable
  Social Security with the countable share of gross benefits. Assume
  ordinary benefits, count transfers as cash aid, and assume no additional
  household income outside the return.
  The federal EIC on line 4 is the one received during the year, generally
  the one on the return for the year before
  ([2008](https://www.ksrevenue.gov/pdf/k-40hbook08.pdf) to
  [2025](https://www.ksrevenue.gov/pdf/k-40hbook25.pdf)). `priorrebate`
  estimates it by that year's law and ages from this return's income, for
  all years from 2005. A worker who was 65 or older in 2020, without a child
  or a younger spouse who qualified, generally received none in 2021 but
  could receive the larger credit for 2021 in 2022. Dependents born since
  don't count. With counts instead of ages the dependents stay. Marginal
  rates leave the credit received as it is. Whether a household files a
  K-40 for the Kansas credit still depends on this year's EIC.
* **Property.** [2007 chapter 157 §§1, 3–5](https://kslegislature.gov/historical_data/sessionlaws/2008/2007_O_SessionLaws_Chapter157.pdf)
  changed the tax cap from $600 to $700, the rent share from 20% to
  15%, and ordinary Social Security inclusion from 100% to 50%.
  Assume the home meets the [$350,000 appraisal limit](https://kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_045_0000_article/079_045_0022_section/079_045_0022_k/)
  because TAXSIM has no home value input. Use the saved `proptax` on
  both deduction trials. Treat `rentpaid` as documented occupancy rent
  for taxable property. [KDOR Notice 12-14](https://www.ksrevenue.gov/taxnotices/notice12-14.pdf)
  identifies 2012 as the last rental year. From 2013 use only owner tax.
* **Payment.** [K.S.A. 79-4509](https://kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_045_0000_article/079_045_0009_section/079_045_0009_k/)
  caps the combined tax and rent equivalent **before** multiplication.
  Every 2007–25 table pays 100% through $6,000, then drops four points
  per $1,000 through $16,000, then five points per $1,000, reaching
  5% for $26,001 through the limit. Option 88 rounds entries and the
  refund to whole dollars and counts started thousands. The default
  interpolates between upper endpoints, reaching 5% at $27,000.
  The model withholds payments below $5 in either mode.
* **Other programs.** [K.S.A. 79-32,263](https://kslegislature.gov/b2025_26/laws/079_000_0000_chapter/079_032_0000_article/079_032_0263_section/079_032_0263_k/)
  makes SAFESR refundable and bars a second claim for the same home.
  For 2008–25, pay the larger of the K-40PT calculation and
  K-40H once, following [Kansas WebFile](https://www.ksrevenue.gov/faqs-taxhomestead.html).
  The separate K-40SVR program remains unmodeled.

## Regression checks

The [first five cases](../tests/cases/ks-homestead.csv) reproduce
[#327](https://github.com/PolicyEngine/taxsim/issues/327). The first
three keep the branch baseline of $315, $287 and $236.25. The two older
filers have matching controls without rent in rows 6 and 7.

* **2005.** [Chapter 85 §1](https://kslegislature.gov/historical_data/sessionlaws/2006/2005_O_SessionLaws_Chapter85.pdf)
  and [2006 chapter 205 §13](https://kslegislature.gov/historical_data/sessionlaws/2006/2006_O_SessionLaws_Chapter205.pdf#page=9)
  date the new schedule to 2006. At $12,000, the old reduction is
  12 points plus eight times four points. The [2005 maximum](https://www.ksrevenue.gov/pdf/ip05.pdf#page=13)
  of $600 times 56% gives $336. After the $72 food credit, $164.25
  less $336 gives **−$171.75**. The 2005 formula follows the statute
  with a zero floor. The original 2005 K-40H table was unavailable.
* **2007.** The $5,000 rent contributes $750, capped at $700. Including
  the federal EIC of 2006, $9.61, gives $12,009.61 of income. The default pays
  $531.73 and leaves **−$381.22** using unrounded amounts. Option 88
  pays 72% of $700, or $504.

[The annual tests](../tests/run.py) check all 22 percentages, smooth
midpoints, annual ceilings and renter and owner payments in both modes.
For the 81 changed existing rows, comparing against the original build
with rent and property tax zeroed confirmed the full payment and unchanged
`staxbc` and `sptcr`. Only `siitax`, `v37`, `v40` and `srate` changed.

| Existing fixture and taxsimids | Verified payment |
|---|---|
| [Multi-state](../tests/cases/state-property-credits-il-mo-wi-in-ks-me-ca.csv) 17002–03, 17006–08 | $227.50 in full |
| 17010–12, 17014–16, 17018–20, 17022–24 | $235 in full |
| 17029–32, 17033, 17045–47 | 2006 rates give $150 each, $118.77, $131.37, $87.58 and $218.96 respectively |
| 17048–50, 17052–54, 17060–62, 17064–66, 17072–74, 17076–78 | $450 SAFESR through its ceiling. At the ceiling the marginal trial switches to K-40H |
| 17051, 17055, 17059 | The federal EIC of 2022 leaves 5.69% of $600, or $34.12 |
| 17063, 17067, 17071, 17075, 17079, 17083 | Federal EIC puts the household in the 5% band, giving $30 |
| 17056–58, 17068–70, 17080–82 | Above SAFESR limits, K-40H pays $129, $105 and $78.60 by year |
| 8204, 17084–87 | $99, then $240 single or $230.33 joint |
| 17088–92, 17094–95, 17097–98, 17100–01, 17103 | $450 SAFESR, including mixed housing cases |
| [Standard trial](../tests/cases/state-property-credits-standard-pass.csv) 1701–02 | $300 K-40H and $450 SAFESR |
| [Projection](../tests/cases/state-property-credits-projected.csv) 13 | $510.99 K-40H after indexing, 2.33% marginal rate |
