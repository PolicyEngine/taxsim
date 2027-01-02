# Virginia deduction election · TAXSIM [#328](https://github.com/PolicyEngine/taxsim/issues/328)

Virginia requires federal itemizers to itemize even if their Virginia deduction is zero. In the 2005 and 2017 $250,000 wage examples, the fix raises Virginia tax by $172.50 each. The $50,000 nonitemizer keeps the standard deduction.

## Law by tax year

| Years | Rule and primary sources |
|---|---|
| 1972–76 | [Tax Commissioner 89-225](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/89-225) traces the matching requirement to the 1971 conformity act and reports that attempts to allow independent elections failed. [House Document 35, pp. 4–8](https://rga.lis.virginia.gov/Published/1984/HD35/PDF#page=4) dates conformity to 1972. [1976 ch. 528](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/76-182) froze the standard deduction amount. |
| 1977 | The rule still applied. The [prior § 58-151.013(d) reproduced in HD 19, p. 31](https://rga.lis.virginia.gov/Published/1975/HD19/PDF#page=31) tied both methods to the federal election. [Federal § 63(g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=11) retained the election to itemize when the zero bracket replaced the federal standard deduction. [Virginia's amendments, chs. 297 and 612](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/77-151) concerned deemed dividends and care expenses. I relied on the Commissioner's account and statutory history. I could not locate a 1977 Form 760. |
| 1978–86 | [SB 317, ch. 158](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/78-120) updated former § 58-151.013(d)–(e) for the federal zero bracket from January 1978. [82-92](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/82-92) rules out a fallback standard deduction. [87-182](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/87-182) confirms the converse. [HD 35, pp. 6–7](https://rga.lis.virginia.gov/Published/1984/HD35/PDF#page=6) gives 15% of AGI with a $1,300 floor and $2,000 cap. |
| 1987–88 | [Bulletin 87-3](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/87-3) lists $2,000 then $2,700 for singles and joint filers, half for separate filers. [Heads of household](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/82-3) file as single in Virginia. |
| 1989–2004 | [Former § 58.1-322(D)(1)](https://lis.virginia.gov/bill-details/20061/HB786/text/CHAP0599) allowed nonitemizers $3,000 single, $5,000 joint and $2,500 separate. No 1999 election exception. |
| 2005–18 | [Same section](https://lis.virginia.gov/bill-details/20061/HB786/text/CHAP0599), then [§ 58.1-322.03(1)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/). The corresponding amounts were $3,000, $6,000 and $3,000. |
| 2019–21 | $4,500, $9,000 and $4,500. [Virginia Schedule A instructions](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2021-schedule-a-instructions.pdf#page=2) direct an income-tax-only itemizer to enter zero. |
| 2022–25 | Same election under [§ 58.1-322.03(1)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/). Single and separate amounts were $8,000 in 2022–23, $8,500 in 2024 and $8,750 in 2025. Joint amounts were double. The later routine already follows the election. |

**Separate spouses.** If either itemizes, both must. For separate Virginia returns after a joint federal return, allocate deductions that cannot be attributed separately by shares of combined federal AGI. See [Form 760, lines 10–11](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2021-760-instructions.pdf#page=19) and [§ 58.1-324](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/). TAXSIM receives one separate return at a time. Rows 5 and 6 model the two spouses, requesting itemization on row 6.

On a separate return, option 51 mode 2 represents an itemizing spouse.
[Former IRC § 63(e) and (g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=10)
required itemization even below the zero bracket. The federal calculation
retains that election in 1977–86. Virginia removes state and local income
tax from the itemized amount. [IRC § 63(c)(6)(A)](https://uscode.house.gov/us/usc/t26/s63/)
likewise bars the standard deduction from 1987. Mode 0 tries both
elections and leaves the standard deduction available.

From 1987, [former § 58.1-322(D)(1)(b)](https://dls.virginia.gov/GROUPS/HR5004TaxCode/Meetings/061604/4VATaxIncRes.pdf#page=5)
and [§ 58.1-322.03(1)(b)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/)
limit a dependent's standard deduction to earned income. The
[regression cases](../tests/cases/va-mfs-itemizing-1987-88-stded.csv)
include wages above and below the single amount and interest alone.
Earned income is measured as on the federal worksheet: wages plus
business profit or loss, less the deduction for self-employment tax
(from 1990), without `nonprop`. The
[claimed-filer cases](../tests/cases/va-claimed-exemption.csv) show it.

## How the deduction is calculated

[Virginia](../src/47va.for) checks the federal itemization flag
`c(26)` and the spouse's election on each trial. Only the elected
deduction appears in `v34` or
`v35`, in every year. TAXSIM omits the [1989 tax reform credit, former
§ 58.1-335](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/89-211),
which was [repealed from 1990](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/90-233)
(#433). Main's 1989 fallback to the larger deduction offset it on some
returns. On review 107 the wages-only return has $10,700 of taxable
income and $405 of tax before the missing $105 credit. Replacing $1,000
of wages with private pension income at age 40 or unemployment lowers
the modeled precredit tax to $355. Both returns should still show $405.
[#450](https://github.com/PolicyEngine/taxsim/pull/450) addresses these
1989 subtractions and the credit.

The zero floor prevents a negative residual from increasing taxable
income. Care is a separate deduction on either eligible path. Applying the
election alone exposed errors in the amounts behind it. For example, the
first version of this change charged review row 1 an extra $232.15 and
left row 4 $345 above the legal tax.

### State and local taxes

[Virginia § 58.1-322.03(1) and (16)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/)
removes deducted income tax and, from 2019, restores real and personal
property taxes excluded by the federal cap.

* **Through 2017** start with federal itemized deductions after the
  overall limitation (`c(24)`). Subtract the income tax still included.
  In 1991–2009 and 2013–17 use the actual federal reduction (`c(34)`)
  and the pre-limit base (`c(30)` less excluded items) to allocate that
  reduction proportionally. This includes the 2006–09 phase-down.
  Under option 88, round the ratio to three places for the worksheets in
  1995–2009 and 2013–17, before multiplying by income tax. See
  [1995 instructions, p. 20](https://web.archive.org/web/20000903041521id_/http://www.tax.state.va.us/pdfs/taxforms/1995/i76095.pdf#page=23)
  and [2017 instructions, Part B](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2017-form-760-instructions.pdf#page=19).
  Use a private federal calculation without the artificial $0.001
  dividend for the numerator and denominator at the current payment.
  The payment in slot 50 can still reflect the dividend from an earlier
  pass. For example, on [row 1051](../tests/cases/va-itemizer-ties.csv)
  this moves the 2017 ratio below .0015.
  The 1991–94 worksheet precision is unverified, so the fraction remains
  continuous. The income tax exclusion cannot create a deduction.
  [IRC § 68(f)–(g), 2011 edition](https://www.govinfo.gov/content/pkg/USCODE-2011-title26/html/USCODE-2011-title26-subtitleA-chap1-subchapB-partI-sec68.htm)
  suspended it in 2010–12. [IRC § 68, 2024 edition](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/html/USCODE-2024-title26-subtitleA-chap1-subchapB-partI-sec68.htm)
  documents its return and the suspension from 2018. A 2012 itemizer
  deducting only income tax has no Virginia itemized amount. At a 28%
  federal rate the federal margin is 28% × (1 − 5.75%) = 26.39%.
* **2018** uses the [Virginia Schedule A allocation, p. 2](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2018/schedule-2018.pdf#page=2).
  Fill the $10,000 federal cap ($5,000 married filing separately) with
  property taxes first. Of federal line 5e (`c(215)`), subtract only the
  income tax left after lines 5b and 5c, floored at zero. With $14,000
  of property tax and $4,000 of interest, Virginia allows $14,000.
* **2019–21** replace capped federal SALT with full property taxes.
  [2021 Schedule A instructions, p. 2](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2021-schedule-a-instructions.pdf#page=2)
  offset the same income tax on lines 5a and 18. Ordinary income-tax-only
  itemizers have zero left. With the preceding property and interest
  amounts, Virginia now allows $18,000 before any state limitation.
  Under [§ 58.1-301 B 5](https://law.lis.virginia.gov/vacode/title58.1/section58.1-301/)
  and [Bulletin 19-9](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/19-9),
  Virginia has its own high-income limitation. The
  [worksheet, parts A and B](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2021/schedule-2021.pdf#page=2)
  includes income tax up to $10,000/$5,000 separately from property,
  then subtracts the reduced income-tax share. Subtract line 9 in
  full. Under option 88, round line 11 to three decimals before
  multiplying by line 13 for the income tax adjustment. Row 1111 has a $900
  reduction on a $32,750 base. The rounded fraction is 0.027, so the
  net deduction is $22,750 − $900 + $270 = $22,120. With $40,000 of
  other deductions, $10,000 of income tax and $50,000 of excess AGI,
  the net deduction is $40,000 − $1,500 × 40/50 = $38,800.

In default mode, both worksheets use the unrounded fraction for the
base return and every marginal trial. For example, on row 111 the
deduction is $22,750 − $900 + $10,000 × ($900 / $32,750) = $22,124.81.
The [paired rate tests](../tests/cases/va-worksheet-rounding.csv)
cover one-cent and one-dollar wage changes across a rounding boundary.

Under option 88 both worksheets round half up. Compare the reduction
with the midpoint times the eligible base, in dollars. For example,
$787.71 divided by $15,004 is exactly .0525. The adjustment uses .053 and
the allowed amount is $5,004 − $787.71 + $530 = $4,746.29. The
unrounded reduction still appears in the calculation. On
[row 1985](../tests/cases/va-itemizer-boundaries.csv) the
fraction $29.85 / $19,900.01 is just below .0015 and rounds to .001.

### Combined returns, age and filing

Under [§ 58.1-324(C)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/)
and [23VAC10-110-170 B4–6](https://law.lis.virginia.gov/admincode/title23/agency10/chapter110/section170/),
each spouse keeps their own personal and age exemptions. In the combined
calculation through 1999, TAXSIM allocates shared deductions in proportion
to income and assigns dependents to the primary filer. The CSV supplies
no allocation agreement. Floor each income separately and use the cheaper
of joint tax and the two separate taxes. Review 3 leaves $5,100 − $800
= $4,300 for the spouse, in the 3% bracket. In review 17 an agreed
proportional split of $5,000 of interest gives $5,261.55. Allocating all
interest to the higher earner gives the review's lower bound of $5,255.
The combined calculation still assigns half of nonwage income to each
spouse, even for separately attributable business income. This can move
tax farther from the law, as on review 101 and 102.

[Former § 58.1-322(B)(8)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?991+ful+CHAP0518+pdf=#page=15)
requires adding back the federal IRC § 164(f) deduction in 1990–93.
Use the federal self-employment tax in `c(175)` before testing the filing
threshold. [1993 Form 760 line 34](https://rga.lis.virginia.gov/Published/1994/HD23/PDF#page=28)
shows the addition. The later recovery requires prior-year data.

[Former § 58.1-322(D)(5)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?991+ful+CHAP0518+pdf=#page=17)
applies to each eligible spouse. Through 1994 gross benefits (`c(84)`)
reduce the age deduction to a minimum of zero. Taxable Social Security
(`c(79)`) is already removed from federal AGI. TAXSIM supplies household
benefits only. For 1990–94, assign half to each spouse on a joint
return and floor each remaining age deduction separately, as in
[1993 Form 760 Part I](https://rga.lis.virginia.gov/Published/1994/HD23/PDF#page=28).
When both spouses are 63 on row 903, each has $6,472 less $4,500.
If one spouse actually received all $9,000, the other could deduct
the full $6,472. The distinction changes tax from $4,598.72 under
the equal split to $4,453.36 with one recipient.
See also [the combined-return guidance](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/92-32).

| Tax years | Age 62–64 | Age 65+ | Authority |
|---|---:|---:|---|
| 1990–91 | $6,000 | $12,000 | [Bulletin 91-1](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/91-1) |
| 1992 | $6,236 | $12,472 | [Bulletin 92-3](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/92-3) |
| 1993–94 | $6,472 | $12,944 | [Bulletin 93-2](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/93-2) and [94-11](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/94-11) |
| 1995 | $5,000 | $10,000 | [Bulletin 94-11](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/94-11) ends the offset |
| 1996–2003 | $6,000 | $12,000 | [2004 ch. 3, former § 58.1-322(D)(5)(a)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+HB5018ER+pdf=#page=7) |

[Former § 58.1-322(D)(5)(c)–(d)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+HB5018ER+pdf=#page=7)
extends the $6,000 amount to ages 63–64 in
[2004](https://web.archive.org/web/20060511195521id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2004/760instweb.pdf#page=12)
and age 64 in
[2005](https://web.archive.org/web/20070421214709id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2005/760instweb.pdf#page=11).
Each spouse qualifies independently. TAXSIM assumes midyear birthdays
because its age inputs cannot identify a January 1 birthday.
[Virginia Code § 58.1-322.03(5)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/)
uses the $75,000 combined income threshold even on separate returns.
TAXSIM has only the filing spouse’s income in that case, so it can
overstate the deduction when the other spouse also earns income.

[§ 58.1-321(A)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-321/)
exempts filers strictly below the threshold. Apply it before credits
and rebates. The bracket on taxable income (`v41`) remains distinct
from the effective marginal rate (`srate`). The threshold test uses income
after the age deduction as on [2017 Form 760 line 9](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2017/760-2017.pdf).
The single test includes heads of household and dependents, in every year
after the age deduction. From 2004 the section adds the modification of
subdivision 5, the age deduction, to Virginia adjusted gross income.
Through 2003 its definition of that income took the age deduction off
([2004 ch. 3](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+HB5018ER+pdf=#page=3)).
It has no rule of its own for dependents. In 2019 va-dependents-rebates
row 55 has line 9 income of $8,000 and owes nothing.

| Years | Single | Joint | Separate | Authority |
|---|---:|---:|---:|---|
| 1977–78 | — | — | — | [1978 ch. 796](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/78-120) took effect in 1979 |
| 1979–86 | $3,000 | $3,000 | $3,000 combined | Same act and [1984 instructions](https://register.dls.virginia.gov/vol01/iss09/v01i09.pdf#page=144). The other spouse’s income is unavailable, so omit this test for separate filers. |
| 1987–2004 | $5,000 | $8,000 | $4,000 | [1987 ch. 9](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/87-3) |
| 2005–07 | $7,000 | $14,000 | $7,000 | [2004 ch. 3](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+HB5018ER+pdf=#page=3) |
| 2008–09 | $11,250 | $22,500 | $11,250 | [2007 ch. 527](https://legacylis.virginia.gov/cgi-bin/legp604.exe?071+ful+CHAP0527+pdf=) |
| 2010–11 | $11,650 | $23,300 | $11,650 | [§ 58.1-321(A)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-321/) |
| 2012–21 | $11,950 | $23,900 | $11,950 | Same section |

Income exactly at the threshold is taxable. The 1984 separate filer
on row 909 owes $25 if both spouses earn $2,500. The input cannot
distinguish a spouse with no income. For the filing comparison remove
only the taxable portion of the extra $0.001 dividend, including its
effect on income-tested age relief. If taxable unemployment or Social
Security would be subtracted again, use the federal components before
both additions to avoid losing precision.

Compare income with the filing threshold, and from 2000 with the poverty
guideline of the low-income credit, as the return shows it: in whole cents,
or with option 88 in whole dollars from 2006 (`vaform`). The
[2006 Form 760](https://www.tax.virginia.gov/sites/default/files/taxforms/individual-income-tax/2006/760-2006.pdf)
is the earliest one read that has whole dollars. The separate 1989
calculation (`va89tax`) still compares unrounded income with the threshold.

With option 88 a filer who gives up the age deduction for the earned income
credit gets Virginia's share of the federal credit for income in whole dollars
(`vaeic`). TAXSIM's federal credit reads the $50 table on income in cents, and
Virginia's credit for other filers follows it. So does this one with
earnings under one dollar.

Schedule A midpoints and zero-bracket elections use
64 times double precision epsilon times the sum of absolute amounts
entering the comparison. Count each spouse’s wages and business income
before they offset. When the federal loss limit binds, count only
the capital loss in slot 6 or the business loss allowed after Form 461.
Apply the same rule to each marginal trial.

### Child and dependent care

[1977 ch. 612](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/77-151)
allowed itemizers five times the federal credit. [1979 ch. 596](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/79-181)
extended this to standard filers. Through 1981 use five times the allowed
credit, bounded by qualifying expenses to avoid floating-point
overshoot. In 1977–78 limit `c(176)` to the tax left after the general
credit (`c(52)` less `c(51)`) under [former IRC § 44A(b)](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=44). From [1982 ch. 633, Bulletin 83-1](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/83-1)
use federal qualifying expenses (`c(204)`) under
[former § 58.1-322(D)(3)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?991+ful+CHAP0518+pdf=#page=17)
and [§ 58.1-322.03(3)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/).

The [federal rules and amendment history](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/html/USCODE-2024-title26-subtitleA-chap1-subchapA-partIV-subpartA-sec21.htm)
cover children under 15 through 1988 and under 13 afterward. For up to two
qualifying children the per-child limits were $2,000 through 1981, $2,400
in 1982–2002, $3,000 in 2003–20, $8,000 in 2021 and $3,000 again from
2022. [Form 760 Schedule ADJ code 101](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2023-760-instructions.pdf#page=28)
uses the expense amount before applying the federal credit rate.

[Form 2441 lines 4–6](https://www.irs.gov/pub/irs-prior/i2441--2023.pdf#page=4)
limit expenses to the lower earner's income on joint returns. Each
filer combines wages with their own business profits and losses and
subtracts the deductible part of self-employment tax
[starting in 1990](https://www.irs.gov/pub/irs-soi/90inar.pdf#page=66).
The federal calculation already excludes `nonprop` from care earnings.
Applying a second limit using `c(37)` would deduct SE tax too early in
1987–89.
Rows 904–905 both have $47,000 AGI and $3,000 qualifying wages under the
[2017 Form 2441 instructions](https://www.irs.gov/pub/irs-prior/i2441--2017.pdf#page=3).
Count inputs use TAXSIM's existing under-13 estimate when exact ages
are absent.

### Federal election

`nlaw` resets the federal results on each pass. Slot `c(26)` is the
federal election. In 1977–86 [law79](../src/law79.for) requires deductions
above the zero bracket for a voluntary election under
[former IRC § 63(g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=11).
The [federal calculation](fed-1982-86-itemization.md) also accounts for
compulsory itemization by separate filers and dependents. In 1982–86
Virginia tests whether the payment on an itemized trial can raise the
federal total above the bracket on the next pass. On review 6 the
request fails. Federal taxable income is $16,700 and federal tax is
$3,442. Virginia uses its standard deduction and charges $780.50.

[Option 51](../src/tcalc.for) compares two trials by default. Mode 1
requests the standard deduction with `d(4)=-2`. Mode 2 requests
itemization and mode 3 uses the ordinary federal comparison.
[law87](../src/law87.for) can clear the itemization flag when there is
no benefit. [law24 in 19la](../src/19la.for) honors both overrides and
otherwise compares deductions. In the first round, a temporary diagnostic
verified the flag against Virginia output on 765 runs, including forced
standard trials and 2024–25 federal law paired with Virginia 2021.

## Checks by return

[Inputs](../tests/cases/va-itemizer-standard.csv) and [expected outputs](../tests/expected/va-itemizer-standard.csv). Dollar columns show **main bf7140c → fixed = law**. A single value means unchanged. The fixed values match the independent law calculation in all 22 rows, conditional on the federal election actually made. The deduction pair is standard / itemized (`v34` / `v35`). Tax is shown to cents using TAXSIM's rate convention.

| ID | Year and case | Deduction pair | Taxable income (v36) | Virginia tax (siitax) |
|---:|---|---:|---:|---:|
| 1 | 1977 income tax only | 2,000 / 0 → 0 / 0 | 57,400 → 59,400 | 3,080.50 → 3,195.50 |
| 2 | 1978 income tax only | 2,000 / 0 → 0 / 0 | 57,400 → 59,400 | 3,080.50 → 3,195.50 |
| 3 | 1978 below zero bracket, 51=2 | 2,000 / 0 | 17,400 | 780.50 |
| 4 | 1985 joint, mortgage | 2,000 / 800 → 0 / 800 | 96,800 → 98,000 | 5,126.00 → 5,195.00 |
| 5 | 1995 separate, other deductions | 2,500 / 1,500 → 0 / 1,500 | 51,700 → 52,700 | 2,715.25 → 2,772.75 |
| 6 | 1995 other spouse, 51=2 | 2,500 / 0 → 0 / 0 | 26,700 → 29,200 | 1,277.75 → 1,421.50 |
| 7 | 1999 standard, 51=1 | 3,000 / 0 | 46,200 | 2,399.00 |
| 8 | 1999 itemized, 51=2 | 3,000 / 0 → 0 / 0 | 46,200 → 49,200 | 2,399.00 → 2,571.50 |
| 9 | 2005 income tax only | 3,000 / 0 → 0 / 0 | 246,100 → 249,100 | 13,893.25 → 14,065.75 |
| 10 | 2017 income tax only | 3,000 / 0 → 0 / 0 | 246,070 → 249,070 | 13,891.53 → 14,064.03 |
| 11 | 2017 standard | 3,000 / 0 | 46,070 | 2,391.53 |
| 12 | 2017 age 68, property tax, 51=3 | 3,000 / 1,000 → 0 / 1,000 | 155,270 → 157,270 | 8,670.53 → 8,785.53 |
| 13 | 2017 itemized plus care | 3,000 / 2,100 → 0 / 2,100 | 153,340 → 154,240 | 8,559.55 → 8,611.30 |
| 14 | 2017 standard plus care | 3,000 / 0 | 43,340 | 2,234.55 |
| 15 | 2017 joint, large deductions | 6,000 / 17,000 → 0 / 17,000 | 81,140 | 4,408.05 |
| 16 | 2017 itemizes despite 51=1 | 3,000 / 0 → 0 / 0 | 246,070 → 249,070 | 13,891.53 → 14,064.03 |
| 17 | 2017 income tax only, #254 | 3,000 / 0 → 0 / 0 | 116,070 → 119,070 | 6,416.53 → 6,589.03 |
| 18 | 2017 switches to standard | 3,000 / 1,200 → 3,000 / 0 | 96,070 | 5,266.53 |
| 19 | 2018 mortgage | 3,000 / 2,800 → 0 / 2,800 | 166,070 → 166,270 | 9,291.53 → 9,303.03 |
| 20 | 2021 mortgage | 4,500 / 4,000 → 0 / 4,000 | 164,570 → 165,070 | 9,205.28 → 9,234.03 |
| 21 | 2021 income tax only, 51=2 | 4,500 / −3,805.28 → 0 / 0 | 244,570 → 249,070 | 13,805.28 → 14,064.03 |
| 22 | 2022 mortgage, rebates off | 0 / 5,000 | 164,070 | 9,176.53 |

### Hand calculations

[Virginia § 58.1-320](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-320/) gives $60 on the first $3,000 and $60 on the next $2,000. Taxing the next bracket at 5% gives $470 at $12,000 through 1986 or $720 at $17,000 from 1990. The excess is taxed at 5.75%.

- Rows 1–2. $60,000 − $600 = $59,400. Tax is $470 + 5.75% × $47,400 = $3,195.50.
- Row 4. [Separate computations on a combined return](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/87-152) give each spouse $50,000 − $600 − $400 = $49,000. Tax is 2 × ($470 + 5.75% × $37,000) = $5,195.
- Row 5. $55,000 − $800 − $1,500 = $52,700. Tax is $720 + 5.75% × $35,700 = $2,772.75.
- Row 9. $250,000 − $900 = $249,100. Tax is $720 + 5.75% × $232,100 = $14,065.75.
- Row 10. $250,000 − $930 = $249,070. Tax is $720 + 5.75% × $232,070 = $14,064.03.
- Row 12. The income-tested age deduction has phased out. $160,000 − $930 − $800 − $1,000 = $157,270. Tax is $720 + 5.75% × $140,270 = $8,785.53.
- Row 13. $160,000 − 2 × $930 − $2,100 − $1,800 = $154,240. Tax is $720 + 5.75% × $137,240 = $8,611.30.
- Row 14. $50,000 − 2 × $930 − $3,000 − $1,800 = $43,340. Tax is $720 + 5.75% × $26,340 = $2,234.55.

### Round 2 checks

The [review cases](../tests/cases/va-itemizer-review.csv) keep the review
IDs and inputs. The [boundary cases](../tests/cases/va-itemizer-limits.csv)
exercise mixed SALT, separate caps, the Virginia worksheet, § 68, spouse
allocations, care transitions, the filing thresholds and every year of
the 1990–2003 age branch. See their [review](../tests/expected/va-itemizer-review.csv)
and [boundary](../tests/expected/va-itemizer-limits.csv) snapshots.

### Round 3 checks

[Review and boundary inputs](../tests/cases/va-itemizer-round3.csv)
and their [expected results](../tests/expected/va-itemizer-round3.csv)
cover the items above. Each threshold is tested both one dollar below
and exactly at the threshold for joint and separate filers.
The tests also cover the age adjustment to the threshold on nine
single returns, and the 1982–86 zero bracket when a standard trial
has no Virginia tax.

### Zero-bracket ties and election cycles

The standard trial clears expenses, but Virginia income tax alone can
exceed the federal zero bracket. In 1977–78, itemizing can then unlock
enough care expenses to push Virginia tax back below that bracket.
[Former IRC § 63(g)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=10)
allows the standard election even above the bracket. Voluntary
itemization requires deductions strictly above it.

When itemizing lowers Virginia tax, the state routine tries the new tax
in the federal calculation. If this switches to standard and Virginia
tax returns exactly to its previous value, both calculations keep the
standard election. Option 91 still shows the requested fixed passes.
Run `python3 tests/va_itemizer_ties.py` for all 601 ties in both years.
The [regression cases](../tests/cases/va-itemizer-cycle.csv) cover the
two 1978 returns where the other trial wins, the 1977 cycle on row 70
in the round 2 comparison below, and the $3,200 boundary. On row 71,
$3,194 of tax plus $6 of interest is exactly $3,200. One cent more in
wages on row 72 makes the itemized election valid.

The replay treats an excess within the tolerance as equality. It tests
the candidate without the extra dividend when the exclusion is exhausted.
If necessary it requests a complete federal standard calculation on the
original inputs. On 971, $3,193.77 plus $6.23 ties the $3,200 bracket.
The standard calculation gives $3,309.13 of Virginia tax.

The 1982–86 check also applies the tolerance when testing an increase
or replaying a decrease in the payment. At $44,390.19 of wages in
1982, $2,297.81 of Virginia itemized tax plus $2.19 of interest equals
the $2,300 bracket. Virginia uses the standard deduction even on the
forced federal trial. The same test script checks 7,952 ties per year
in 1982–84 and verifies that federal itemized deductions are zero.

On 992–993 in 1982, $2,060 of interest plus $237 of itemized tax falls
below $2,300. Substituting $265 of standard tax moves the total back
above the bracket. For a forced trial that repeats exactly, keep the
same federal calculation at $237 and the Virginia standard result of
$265 that the old iteration returned on its last odd pass. Explicit
fixed passes continue to show each side of the cycle.

### Existing snapshots

Both `numlt-age-route.csv` and `numlt-count-route.csv` have the same
45 affected IDs. Read `47YYSS` as Virginia, two-digit year and suffix.
All have $50,000 wages. Amounts below run from main through the first
version of the PR to the revised result.

| Years | Suffix | Revised care | Taxable income, main → revised | Virginia tax, main → first PR → revised |
|---|---|---:|---:|---:|
| 1979–85 | 13, 16, 17, 18 | 0 | 46,800 → 48,800 | 2,471 → 2,586 → 2,586 |
| 1979–85 | 92 | 0 | 45,600 → 47,600 | 2,402 → 2,517 → 2,517 |
| 1979–81 | 12 | 2,000 | 44,800 → 46,800 | 2,356 → 2,471 → 2,471 |
| 1982 | 12 | 2,400 | 44,800 → 46,400 | 2,356 → 2,471 → 2,448 |
| 1983–84 | 12 | 2,400 | 44,400 → 46,400 | 2,333 → 2,448 → 2,448 |
| 1979–81 | 97 | 2,000 | 44,200 → 46,200 | 2,321.50 → 2,436.50 → 2,436.50 |
| 1982 | 97 | 2,400 | 44,200 → 43,800 | 2,321.50 → 2,436.50 → 2,298.50 |

Of these 90 rows, 86 owe $115 more, two owe $92 more and two owe $23
less than main. For 478297, $50,000 − $1,800 − $2,400 − $2,000 leaves
$43,800 taxable. Virginia tax of $2,298.50 stays below the $2,300 federal
zero bracket. The standard trial costs $13,145 federal plus $2,298.50
state. Forced itemization (boundary case 20) costs $13,089.39 plus
$2,413.50. The default saves $59.39. With one fewer exemption, 478212
still itemizes and owes $2,448. These four 1982 rows are the only changes
to the starting PR's expected results.

The three other snapshots only lose the unused $4,500 standard amount.
In 2021, `salt-rebates.csv` IDs 35 and 36 still deduct $25,000 and
`va-dependents-rebates.csv` ID 10 still deducts $18,000.

### Round 2 comparison with main

With `-finit-local-zero` on both builds, 18,886 of 22,500 Virginia
returns for 1977–2021 changed in at least one of 54 columns. A seeded
sample used 500 returns per year, 125 each for option 51 modes 1–3 and
the default. It included 3,439 joint returns through 1999 eligible for
combined computation. Rebates were off. Virginia tax rose on 8,034
and fell on 5,376. The largest increase was $1,008.78 on a separate
return in 2018 with property taxes above the cap. The largest decrease
was $1,552.50 for a 2003 couple with $24,000 of age deductions and
$3,000 of care. No changes appeared on 2,000 Virginia 2022–25 returns
or 12,250 returns in the other 50 jurisdictions.

One additional 1977 return cycled. A couple aged 40 and 31, wages
$63,085 and $5,002, two nine-year-olds, $16,000 of care and mode 1
paid $3,294.99 on the standard pass. That exceeds the $3,200 federal
zero bracket. Itemizing permits $4,000 of care, bringing state tax down
to $3,184.03 and switching the election back. The last pass is standard.
No change was made to the federal iteration. Among converged returns,
the largest combined increase was $803.39 and decrease was $1,549.20.

The normal and bounds suites matched the snapshots. Split (15 tests)
and exchange (four tests) passed. The uninitialized-local check passed,
and the normal and zero-initialized builds agreed on all 22,500 inputs.

### Scope

[#367](https://github.com/PolicyEngine/taxsim/issues/367) covers separate
filers with an itemizing spouse and the 1987–88 single standard amounts.
Later Virginia years and remaining issues in [#197](https://github.com/PolicyEngine/taxsim/issues/197)
and [#236](https://github.com/PolicyEngine/taxsim/issues/236) are unchanged.
The election trials in [tcalc](../src/tcalc.for) remain outside this fix
([#254](https://github.com/PolicyEngine/taxsim/issues/254)). For original
row 17 the chosen taxes total $30,191.85. The one-pass standard comparison
gives $30,086.28, a difference of $105.57.

TAXSIM can use a sales-tax estimate for federal line 5a. The state sees
the resulting amount in `d(50)` before [tcalc2](../src/tcalc2.for) sets
the sales-tax indicator. This change does not infer a split when the
federal result lacks one. The federal limit on joint self-employment
earnings also remains upstream of Virginia’s care calculation.

The larger-deduction fallback sometimes masked this sales-tax error.
For example, a single 2005 itemizer with $9,505 wages, no other
deductions and $164.41 of general sales tax owes zero after the $300
low-income credit. Dropping the sales tax leaves $0.25 due. See the
[2005 Form 760 instructions](https://web.archive.org/web/20070421214709id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2005/760instweb.pdf#page=14).

The retirement income credit through 1989 still uses household Virginia
income and counts filers aged 65 or older. [Former § 58.1-330 and
23VAC10-110-200](https://register.dls.virginia.gov/vol23/iss08/v23i08.pdf#page=83)
instead use each eligible person's federal income and tax, starting at
age 62. On published row 6170 the 65-year-old spouse earns $8,054 and
has no retirement benefits. That spouse's $192.70 of tax is fully offset.
The model gives $10,448.35 instead of $10,255.65. The separate 1989
reform credit is zero at the couple's $192,361 income.

Two other limitations affect the 1977–78 examples. The federal maximum
tax calculation on row 70 uses income after subtracting the zero bracket
([1977 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1977.pdf)).
On the itemized path, [law79](../src/law79.for#L437) also counts
wages as preference income. On row 72 federal tax is $23,125.18
instead of $22,783.00. On row 971 the standard path uses a base
$3,200 too low and displays $21,181.11 instead of $22,781.12.
