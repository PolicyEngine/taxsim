# Federal returns for 1960–86

The four regression files preserve the issue IDs in `taxsimid`. Additional
rows test changes of law, filing status, age, income and deduction limits.

## Exemptions, credits and the ceiling (#370)

[Cases](../tests/cases/fed-early-exemptions.csv) cover the filer's own
[§151 exemption](https://www.govinfo.gov/content/pkg/STATUTE-68/pdf/STATUTE-68A-Pg1.pdf#page=42)
through 1986 and the [1987 change](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=19).
The dependent flag remains available for the [1972 earnings limit](https://www.govinfo.gov/content/pkg/STATUTE-85/pdf/STATUTE-85-Pg497.pdf#page=24)
and the [1977–86 unused zero bracket amount](fed-1982-86-itemization.md).
The 1964 dividend example leaves $6,600 taxable and $1,372 less $132 of
credit. ID 2 retains the existing display of $9,925.505 as $9,925.50.
IDs 3–4 guard the rate precision changes in #457.

[1954 Code §§33–34](https://www.govinfo.gov/content/pkg/STATUTE-68/pdf/STATUTE-68A-Pg1.pdf#page=13)
give the foreign credit priority over the dividend credit.
[Reg. §1.1-2](https://www.law.cornell.edu/cfr/text/26/1.1-2)
limits both regular tax and the partial tax on ordinary income before
credits. The 87% ceiling binds on $998,400 in 1960–63. Schedules from
1964 have a top rate of 77% or less.

## Care expenses (#390)

[Cases](../tests/cases/fed-care-deduction.csv) subtract the income reduction
from capped qualifying expenses and floor the result at zero.

| Calendar years and authority | Child age | Expense ceiling | AGI reduction |
| --- | --- | --- | --- |
| [1960–63](https://www.irs.gov/pub/irs-prior/i1040--1963.pdf#page=8) | Under 12 | $600 total | Joint only, excess over $4,500 |
| [1964](https://www.irs.gov/pub/irs-prior/f2441--1964.pdf)–[71](https://www.irs.gov/pub/irs-prior/f2441--1971.pdf) | Under 13 | $600 for one, $900 for two or more | Joint only, excess over $6,000 |
| [1972](https://www.irs.gov/pub/irs-prior/f2441--1972.pdf)–[75](https://www.irs.gov/pub/irs-prior/f2441--1975.pdf) | Under 15 | $400 per month | Half the excess over $18,000 |

[1975 Form 2441, instruction F](https://www.irs.gov/pub/irs-prior/f2441--1975.pdf)
reserves $35,000 for fiscal years starting after March 29, 1975.
Separate returns receive no deduction. TAXSIM assumes qualifying work
expenses spread evenly across the year. It lacks disability, living-apart
and care-location details. For 1972–75 the caller must apply the
[monthly outside-home limits](https://www.govinfo.gov/content/pkg/STATUTE-85/pdf/STATUTE-85-Pg497.pdf#page=22)
of $200, $300 or $400 for one, two or at least three qualifying children.

## Schedule A (#398)

[Cases](../tests/cases/fed-early-itemizing.csv) force actual items with
option 51 mode 2, including [separate spouses](https://www.irs.gov/pub/irs-prior/i1040--1964.pdf#page=3).
The existing 1977–81 calculation adds the unused zero bracket amount
once for a compulsory separate filer, as [former §63(e), (g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=11)
requires.

* [Reg. §1.213-1(a)–(c)](https://www.law.cornell.edu/cfr/text/26/1.213-1)
  governs the medical limits. Assign pooled costs to the spouses or filer.
  If either is 65 or older, waive the 3% floor through 1966 and the 1%
  drug floor in 1964–66. Through 1961 allow up to $2,500 per exemption,
  doubling in 1962–66. Exclude age and blindness and count at most two
  exemptions for single and separate filers, four otherwise. From 1967
  deduct half the premium up to $150 and put the balance under the 3% floor.
* Treat a [casualty](https://www.law.cornell.edu/cfr/text/26/1.165-7)
  as one event with a $100 floor from 1964. Assume [public charity](charitable-gifts.md)
  gifts qualifying for the extra 10% above 20% before the
  [50% limit in 1970](https://www.irs.gov/pub/irs-prior/i1040--1970.pdf#page=8).
* The political gift deduction allowed [$50 or $100 joint in 1972–74](https://www.irs.gov/pub/irs-prior/i1040--1972.pdf#page=13)
  and [$100 or $200 joint from 1975](https://www.irs.gov/pub/irs-prior/i1040--1975.pdf#page=13)
  through [1978](https://www.irs.gov/pub/irs-prior/i1040--1978.pdf#page=17).

## Forms 4726, 4625 and 6251 (#462)

[Cases](../tests/cases/fed-historical-max-min.csv) exercise
[Table B for 1971 and Table A from 1972](https://www.law.cornell.edu/cfr/text/26/1.1348-2).
The 1971 rate is 60% above $50,000 single, $70,000 head of household or
$100,000 joint. [Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1973.pdf)
limits earned taxable income to ordinary taxable income in the alternative
calculation. IDs 3–5 give $26,540 on ordinary income plus $10,000 on
gains, less $30 in 1975. TAXSIM uses current preferences because the
input has no prior-year preference history.

[Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1971.pdf) includes
deducted excess investment interest in 1970–71. ID 2 adds 10% of
$36,000 − $30,000 − $690, or $531. The excess itemized deduction
preference begins in [1976](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=31).
For gains from 1970, [Reg. §1.1201-1](https://www.law.cornell.edu/cfr/text/26/1.1201-1)
limits the 25% rate to $50,000 ($25,000 separate), assuming no
grandfathered sales. The excess uses the difference in schedule taxes
with transitional ceilings of 29.5% in 1970 and 32.5% in 1971.
ID 7 gives $45,680 + $12,500 + $17,500 − $180 + $1,837.50 = $77,337.50.

[Form 6251, line 2(e)](https://www.irs.gov/pub/irs-prior/f6251--1984.pdf)
allows the smaller of deductible investment interest and
[qualified net investment income](https://www.govinfo.gov/content/pkg/STATUTE-96/pdf/STATUTE-96-Pg324.pdf#page=92).
In 1983–86 the $10,000 covered step reduces AMT by $2,000.

## Audit of existing results

All 474 changes in 43 files fall into the groups below. The four new
files add 136 cases. No existing row changed for the care deduction.

* **469 dependent returns.** All have status 8 and unchanged federal AGI.
  Each gains one exemption in `v14`. There are 69 at $750, 239 at $1,000,
  75 at $1,040 and 86 at $1,080. A control build using the earlier federal
  routines and restoring one filer only during the federal calculation
  reproduced every output field. Indiana and West Virginia already counted
  the filer separately, so the state adjustments preserve their exemption
  amounts, including mixed federal and state years.
* Taxable income falls by that exemption down to zero, with eight
  adjustments for lower deductible state tax. Delaware IDs 801 and 811
  lose $59.40 and $72 of deductions. Utah IDs 4515, 4521 and 4523 lose
  $38.27, $32.63 and $32.64. Maine loses $60 in `me-dependent-pension`
  ID 1 and $46 and $44.50 in `me-elderly-credit` IDs 5 and 6.
* **Five other rows** have the following independent checks.

| Existing file and ID | Check |
| --- | --- |
| `fed-dividend-credit` 6 | $18 of foreign credit leaves $2 for the dividend credit. The $16 tax saving gives −88.89%. |
| `charitable-gifts-2021-1970-ma` 24 | The $30,000 limit leaves $69,400 taxable. $34,806 × 1.10 = $38,286.60. |
| `charitable-gifts-2021-1970-ma` 26 | $20,190 + 60% × $19,325 = $31,785. |
| `investment-interest` and `investment-interest-review` 23 | $20,190 + 60% × $41,325 = $44,985. The $40,000 step leaves $51,325 taxable and $41,325 of earned taxable income after preferences. Schedule tax is $21,011.50, giving −59.93%. |
