STATUS: READY

# Federal elderly credit and Maine · [#380](https://github.com/PolicyEngine/taxsim/issues/380)

The merge removed a real dividend step and rounded part of the
self-employment deduction. The corrected rates are 2.00% on 20121
and 2.93% on 9973. The SE fix also applies to #346 alone.
All 36 original Schedule R expectations stand. All 15 review checks
and the 32,928 default Maine returns reproduce the merge results.
Every case farther from a baseline in the comparisons below has
an inherited explanation.

[Review](#independent-review) · [Annual limits](#federal-limit-by-tax-year) ·
[Comparisons](#comparisons) · [Class explanations](#class-explained) ·
[Checks](#round-3-checks) · [Merge check](#merge-check)

## Round 3 · the two marginal rates

Both original expectations are correct. Rates below use TAXSIM's
continuous schedules and the change in unrounded tax divided by the
step. The columns compare main `43d41f7`, #346 `b78ab68`, the merge
`954605b` and this revision. The [case file](../../tests/cases/me-schedule-r.csv)
contains the full inputs. No federal formula changed in round 3.

| ID | Step | Main % | #346 % | Merge % | Revised % | Law % | Net Maine after step, dollars |
|---|---:|---:|---:|---:|---:|---:|---:|
| 20121 | .001 | 1.50 | 0 | 0 | 2 | 2 | 19.00002 |
| | .005 | 1.50 | 0 | 1.60 | 2 | 2 | 19.00010 |
| | .01 | 1.50 | 0 | 1.80 | 2 | 2 | 19.00020 |
| | 1 | 1.50 | 0 | 2 | 2 | 2 | 19.02 |
| 9973 | .001 | 1.39 | 0 | 4.04 | 3.90 | 3.90327945 | 74.9090277347995 |
| | .005 | 1.39 | 0 | 3.07 | 2.93 | 2.9294454 | 74.909135174275 |
| | .01 | 1.39 | 0 | 2.54 | 2.39 | 2.39407495 | 74.9092281095 |
| | 1 | 1.39 | 0 | 1.87 | 1.86 | 1.8640582045 | 74.92762928405 |

[36 M.R.S. §5219-A, PL 1999 c.521 §§B-7, B-11](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
applies from January 1, 1996. Maine takes 20% of the amount allowed
under IRC §§22 and 26, limited to Maine liability. I calculated both
endpoints independently with decimal arithmetic before editing the
Fortran. The marginal calculation follows the schedules even when a
filed tax table would give the same whole dollars at both endpoints.

**20121, qualified dividend.** [IRC §1(h)(11), PL 108-27 §§301–303](https://www.govinfo.gov/content/pkg/PLAW-108publ27/pdf/PLAW-108publ27.pdf#page=8)
and the extensions in [PL 109-222 §102](https://www.govinfo.gov/content/pkg/PLAW-109publ222/pdf/PLAW-109publ222.pdf#page=2)
and [PL 111-312 §102](https://www.govinfo.gov/content/pkg/PLAW-111publ312/pdf/PLAW-111publ312.pdf#page=4)
give a zero rate here through 2012. The [2012 Form 1040, lines 38–46, 53](https://www.irs.gov/pub/irs-prior/f1040--2012.pdf#page=2)
and [qualified dividend worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2012.pdf#page=41)
leave $13,000 + h − $7,400 − $3,800 taxable. The $1,800 of ordinary
income costs $180 at every step. [Schedule R, lines 10–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
gives $337.50 − 0.075h before the [$180 limit](https://www.irs.gov/pub/irs-prior/i1040sr--2012.pdf#page=3).
The [2013 act](https://www.govinfo.gov/content/pkg/PLAW-112publ240/pdf/PLAW-112publ240.pdf#page=9)
applies the AMT rule retroactively from 2012. There is no AMT, foreign
tax or care here. Under [Maine §5111, 2012 Table II-1](https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2012COMPEND.pdf#page=11)
and [Schedule A, line 4](https://www.maine.gov/future/sites/maine.gov.revenue/files/inline-files/12_1040MEBook_downloadable.pdf#page=13),
tax is 2% × ($13,000 + h − $7,400 − $2,850) − $36 = $19 + 0.02h.

`src/tcalc2.for:23–37` already removes the driver increment from both
total and qualified dividends before the Maine federal pass. The merge
subtracted min(h, $0.001) again from Maine AGI. The shared `meschedr`
test in `src/20me.for:548–575` identifies this pass by state, state
law year and age count. It works even when the credit is zero. Other
passes still remove exactly the part of the increment in federal
dividends. This change is specific to the interaction with #395.

The option checks exposed another problem on the merge. With 49=12,
`fedpass` omits total dividends, but the qualified dividend in
`d(176)` still reduces ordinary taxable income on the [2012 worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2012.pdf#page=41).
At $13,000 wages this reduced the credit by 10% of an omitted step
and raised the Maine rate to 2%. In `src/tcalc2.for:31–37` the
Maine copy now omits the qualified amount too. A $10 dividend in
this example gave $19.20 on the merge. The worksheet with neither
dividend amount gives $19, unchanged by a further omitted dividend.

**9973, Schedule C profit.** [IRC §§1401 and 164(f), 1997 Schedule SE,
lines 4–6](https://www.irs.gov/pub/irs-prior/f1040sse--1997.pdf)
and [Form 1040, lines 26, 33–41](https://www.irs.gov/pub/irs-prior/f1040--1997.pdf#page=2)
give AGI A = $1,000 + (1 − .9235 × .153 / 2) × ($10,809.09 + h).
At zero step A = $11,045.4521119525. Assume a qualifying long gain
after May 6 held over 18 months and $25,000 of Maine-exempt private
activity bond interest. [PL 105-34 §311](https://www.govinfo.gov/content/pkg/PLAW-105publ34/pdf/PLAW-105publ34.pdf#page=49)
and [PL 105-206 §§6005(d), 6024](https://www.govinfo.gov/content/pkg/PLAW-105publ206/pdf/PLAW-105publ206.pdf#page=116)
leave the gain at 10% in both calculations. [Schedule D, Part IV](https://www.irs.gov/pub/irs-prior/f1040sd--1997.pdf#page=2)
gives 15% × (A − $5,150 − $2,650 − $1,000) + $100 = $436.817816792875.
[Form 6251, Part IV and line 24](https://www.irs.gov/pub/irs-prior/f6251--1997.pdf)
gives 26% × (A + $25,000 − $33,750 − $1,000) + $100 = $436.817549107650.
[Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1997.pdf#page=2)
limits $484.0910916035625 to [the positive difference](https://www.irs.gov/pub/irs-prior/i1040sr--1997.pdf#page=2),
max(0, $0.000267685225 − .11 × .92935225h). The 1998 relief
[starts in 1998](https://www.govinfo.gov/content/pkg/PLAW-105publ277/pdf/PLAW-105publ277.pdf#page=902).
[Maine PL 1997 c.746 §§13, 24](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c746.pdf#page=5)
excludes the corresponding preference for state minimum tax from 1997.
The [1997 schedule](https://www.maine.gov/future/sites/maine.gov.revenue/files/inline-files/1997sep.pdf#page=3)
gives 2% × (A − $5,150 − $2,150) less one fifth of that difference.
Net tax starts at $74.908988702005.

**Also affects #346.** The merge's `meseround` added back the difference
between a zero-wage SE deduction and its cent value. At a half-cent
step it made the state base grow by $0.005 while the federal worksheet
used $0.00464676125. At age 40 without Schedule R, #346 itself gives
4.50%, 4.50%, 4.50%, 4.19%. The correct slope is 4.5% × .92935225 =
4.182085125% at all four steps. The revision gives 4.18% throughout.
Removing that adjustment from both AGI and dependent earnings in
`src/20me.for:141–162,239–244,867–924` keeps the federal SE deduction
in both amounts. This part can move to #346. The age-40 dividend
control stays at 2.38%.

### Round 3 tests and expected rows

The original 36 [Schedule R rows](../../tests/cases/me-schedule-r.csv)
retain every expected field. The initial merge failed only on the
two rates above. On all 45 rows, the only differences from the merge
are ten Maine rates. No change to federal liability or deduction
selection on any of them. The new cases and their matching snapshots
are as follows.

| File and ID | Purpose and expected result |
|---|---|
| me-schedule-r 20122, 20123, 20124 | Complete the half-cent, cent and dollar dividend steps. All give 2%. |
| me-schedule-r 20125 | [§5219-N](me-round-2.md#low-income-credit) cancels $40 at exactly $2,000 taxable. A mill of qualified dividends above that point loses the credit. No Schedule R room on either pass. The rate goes from 0 on the merge to the 999% output cap. |
| me-schedule-r 20126 | Option 49=12 on 20121 omits both dividend amounts. Maine tax stays $19. Law, main and #346 give 0%, the merge gives 2%. |
| me-schedule-r 9974, 9975, 9976 | Complete the mill, cent and dollar profit steps. Rates 3.90%, 2.39%, 1.86%. |
| me-schedule-r 9977 | Same half-cent step at age 40. $109.80 at 4.18%. |
| me-fractional-income 6 | At $24,465.08 wages in 2006, taxable income is above the jump at both endpoints. Tax $937 at 8.50%. |

Three existing expected rows change because the federal SE deduction
is no longer rounded separately. I changed only the fields listed
and appended new rows without using `--update`.

| File and ID | Changes from the merge and reason |
|---|---|
| [me-fractional-income 1](../../tests/cases/me-fractional-income.csv) | 1992 v36 $59,399.94 → $59,399.93. Under [Schedule SE, section B](https://www.irs.gov/pub/irs-prior/f1040sse--1992.pdf#page=2), half of 12.4% of $1,731 plus 2.9% of $8,740.9275 is $234.06544875. Subtract this and the [dependent deduction](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=22) of $3,600 from $63,234. No rate or tax changes. |
| [me-fractional-income 3](../../tests/cases/me-fractional-income.csv) | 2006 siitax and staxbc $937 → $936.50, v41 8.50 → 7.00, srate 8.50 → 999.00. Exact income is just below the printed bracket. |
| [me-pension-controls 4](../../tests/cases/me-pension-controls.csv) | Same 2006 return with 88=1. Same four changes. The option does not alter the Schedule SE deduction. |

For the last two rows, [§5111, 2006 single and separate schedule](https://www.maine.gov/REVENUE/publications/alerts/2005/2005oct.htm)
and [2006 Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2006.pdf)
give $24,465.07 + $1,006 − $71.0716365 − $4,300 − $2,850 =
$18,249.9983635. This displays as $18,250.00. The unrounded amount
gives $296 + 7% × ($18,249.9983635 − $9,100) = $936.499885445.
One more cent gives $937.0007108975 in the 8.5% bracket. The printed
base jumps by 50 cents. This supersedes the cent convention in
[the earlier control](me-287.md#controls-and-outstanding-credit-discrepancy).

## Scope of the credit

The issue's return gives $65 of Maine tax and a 2% rate. The
[review table](#independent-review) covers all 15 checks. The
[annual worksheets](#federal-limit-by-tax-year) identify when to
subtract tentative minimum tax, foreign tax and care. The Maine
calculation also uses the joint threshold when one spouse qualifies.
Two federal interactions matter for interpreting the results.

- On 17 Maine returns the [deduction election](#why-some-federal-columns-change)
  switches. Itemizing now gives the lower combined federal and Maine
  tax. Seven pay more federal tax, by up to $32.48. All 17 pay
  zero Maine tax on both #346 and this branch. With itemized
  deductions, Maine tax can also affect federal tax without a switch.
- In [1987–97](#federal-omission-198797) the federal calculation leaves
  this credit out of net federal tax (#203). The new slot records the
  amount that fits the federal tax limit, which is what Maine's law
  takes 20% of. The federal code subtracts zero in those years.

## Review return

The 2012 gain is in the federal 0% bracket. The tentative $300 cannot
reduce federal tax. [36 M.R.S. §5219-A](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
gives Maine 20% of the allowed amount, so no credit. The
[2012 Maine schedule](me-rates.md#19932012) taxes $3,250 at 2%.

```csv
taxsimid,year,state,mstat,page,ltcg,idtl
1,2012,20,1,66,13500,2
```

| Output | Main 43d41f7 | #346 b78ab68 | Revised | Law |
|---|---:|---:|---:|---:|
| Federal tax before credits and net tax | 0 | 0 | 0 | 0 |
| Maine taxable income v36 | 0 | 3,250 | 3,250 | 3,250 |
| Maine tax before credits staxbc | 0 | 65 | 65 | 65 |
| Maine credits v40 | 60 | 60 | 0 | 0 |
| Maine tax siitax | −60 | 5 | 65 | 65 |
| Maine srate | 1.5% | 3.5% | 2% | 2% |

## Independent review

The [regression file](../../tests/cases/me-schedule-r.csv) contains the
12 distinct CSV inputs behind all 15 checks. The comparison uses
`43d41f7` (main), `b78ab68` (#346), the original review at `90c2a25`
and this revision. The merge and revision agree on all 15 checks.
Nine equal the legal reference. Of the six differences, four are
farther from at least one baseline, as [explained below](#class-explained).
Dollar values use continuous rates. A zero in the law column is a
calculated zero.

| ID | Output | Main | #346 | 90c2a25 | Revised | Law |
|---|---|---:|---:|---:|---:|---:|
| 16429 | Maine tax | −100.12 | 0 | 1 | 0 | 0 |
| 16445 | Maine tax | −116.91 | 0 | 2 | 0 | 0 |
| 96 | Maine tax | −142.50 | 0 | 4.50 | 9.70 | 9.70 |
| 96 | Maine rate | 1.5% | 0% | −1% | 4.2% | 4.2% |
| 97 | Federal tax | 67.50 | 67.50 | 66.80 | 66.80 | 0 |
| 97 | Maine tax | −127.50 | 0 | 4.64 | 4.64 | 0 |
| 99 | Maine rate | 0% | 0% | 13% | 0% | 0% |
| 15 | Maine tax | −3 | 13.25 | 16.25 | 16.25 | 13.25 |
| 16 | Federal tax | 0 | 0 | 62.92 | 62.92 | 0 |
| 16 | Maine tax | −4.50 | 5.25 | −53.75 | −53.75 | −49.25 |
| 79 | Maine tax | 31.50 | 180.75 | 185.25 | 180.75 | 180.75 |
| 4 | Maine rate | 1.51% | 3.51% | 1% | 1% | 3.5% |
| 14 | Maine tax | −81.34 | 0 | 0 | 0 | 0 |
| 98 | Maine tax | −15 | 60 | 60 | 22.50 | 22.50 |
| 1 | Maine tax | −60 | 5 | 65 | 65 | 65 |

- **16429 and 16445** use the unreduced 2001 tax below. Using the
  federal result after rate reduction would understate both limits.
- **96** assumes qualifying Maine private-activity bonds and a
  short-term gain requiring Schedule D. Form 6251 gives 26% of
  ($8,000 + $25,850 − $33,750), or $26. Of $67.50 regular tax,
  $41.50 remains for Schedule R. Maine takes $8.30 off $18.
  Each extra dollar increases the ceiling's TMT component by 26¢
  and regular tax by 15¢, so Maine's rate is 2% + 20% × 11% = 4.2%.
- **99** uses `mtr=34` and a $200 step to model a qualifying foreign
  credit under the [1998 direct-claim instructions](https://www.irs.gov/pub/irs-prior/i1040--1998.pdf#page=34).
  Schedule R still has $300 of room, enough to cover Maine's $46 tax.
- **79** combines [2024 federal law](https://www.irs.gov/pub/irs-prior/p501--2024.pdf#page=25)
  with [Maine 2012 Schedule A, line 4](https://www.maine.gov/future/sites/maine.gov.revenue/files/inline-files/12_1040MEBook_downloadable.pdf#page=13).
  Tax on $650 covers the $22.50 tentative amount. Maine takes $4.50
  off $185.25.
- **97, 15–16, 4 and 14** illustrate the inherited effects below.
  The federal formulas are unchanged, but a different state deduction
  can move federal results even with the election fixed.
- **98** agrees across builds on federal figures only. Maine now uses
  the [1998 joint threshold](https://www.irs.gov/pub/irs-prior/f1040sr--1998.pdf#page=2)
  with one eligible spouse. On $16,500 of AGI, the initial $5,000
  falls by $3,250. The resulting $262.50 fits. Subtracting $52.50
  from $75 leaves $22.50. See the [1998 exemption law](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c643.pdf#page=80).

## Federal limit by tax year

[36 M.R.S. §5219-A](https://legislature.maine.gov/statutes/36/title36sec5219-A.html)
uses the credit allowed under IRC §22. The annual Schedule R limit
implements [IRC §26(a)](https://www.law.cornell.edu/uscode/text/26/26).
Take the lesser of the tentative credit and the nonnegative balance
in the table. Dates below refer to the year in which the tax year begins.

- **1987–97.** [PL 99-514 §701(c)(1), (f)(1)](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=256)
  limits personal credits to regular tax less tentative minimum tax
  (TMT) **before** the AMT foreign tax credit. Effective after 1986.
  The regular foreign credit comes later. Subtract TMT even when the
  additional tax payable under §55(a) is zero.
- **1998–99.** [PL 105-277 div. J §2001](https://www.govinfo.gov/content/pkg/PLAW-105publ277/pdf/PLAW-105publ277.pdf#page=902)
  sets TMT to zero for this purpose for 1998. [PL 106-170 §501](https://www.govinfo.gov/content/pkg/PLAW-106publ170/pdf/PLAW-106publ170.pdf#page=60)
  does the same for 1999, effective after 1998.
- **2000–11.** That same §501 makes regular tax less the foreign credit
  plus AMT available in 2000–01. Congress extended this to
  [2002–03, PL 107-147 §601](https://www.govinfo.gov/content/pkg/PLAW-107publ147/pdf/PLAW-107publ147.pdf#page=39),
  [2004–05, PL 108-311 §312](https://www.govinfo.gov/content/pkg/PLAW-108publ311/pdf/PLAW-108publ311.pdf#page=17),
  [2006, PL 109-222 §302](https://www.govinfo.gov/content/pkg/PLAW-109publ222/pdf/PLAW-109publ222.pdf#page=9),
  [2007, PL 110-166 §3](https://www.govinfo.gov/content/pkg/PLAW-110publ166/pdf/PLAW-110publ166.pdf),
  [2008, PL 110-343 div. C §101](https://www.govinfo.gov/content/pkg/PLAW-110publ343/pdf/PLAW-110publ343.pdf#page=99),
  [2009, PL 111-5 div. B §1011](https://www.govinfo.gov/content/pkg/PLAW-111publ5/pdf/PLAW-111publ5.pdf#page=205)
  and [2010–11, PL 111-312 §202](https://www.govinfo.gov/content/pkg/PLAW-111publ312/pdf/PLAW-111publ312.pdf#page=5).
  In **2001** [PL 107-16 §101(b), IRC §6428](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=6)
  put the rate reduction *after* the personal credits. Its gross amount
  was 5% of the first $6,000 ($10,000 head, $12,000 joint), subject to
  remaining liability and advance payments.
- **2012 onward.** [PL 112-240 §104(c)–(d)](https://www.govinfo.gov/content/pkg/PLAW-112publ240/pdf/PLAW-112publ240.pdf#page=9)
  made the AMT rule permanent, enacted January 2, 2013, retroactive
  to years beginning after 2011.

Line numbers refer to Form 1040 unless another form is named. Page
references count PDF pages, including any cover sheets. The last column
identifies the Schedule R calculation and the destination of the credit.

| Year | 1040 tax start | AMT | Subtract in order | Schedule R and 1040 sources |
|---|---|---|---|---|
| 1989 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1989.pdf#page=1) line 15 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1989.pdf#page=2) line 21, [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1989.pdf#page=2) line 42, [1040 instr. p.18](https://www.irs.gov/pub/irs-prior/i1040--1989.pdf#page=18) |
| 1990 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1990.pdf#page=1) line 15 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1990.pdf#page=2) line 21, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1990.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1990.pdf#page=2) line 42, [1040 instr. p.21](https://www.irs.gov/pub/irs-prior/i1040--1990.pdf#page=21) |
| 1991 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1991.pdf#page=1) line 18 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1991.pdf#page=2) line 21, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1991.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1991.pdf#page=2) line 42, [1040 instr. p.25](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=25) |
| 1992 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1992.pdf#page=1) line 18 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1992.pdf#page=2) line 21, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1992.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1992.pdf#page=2) line 42, [1040 instr. p.24](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=24) |
| 1993 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1993.pdf#page=1) line 24 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1993.pdf#page=2) line 21, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1993.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1993.pdf#page=2) line 42, [1040 instr. p.25](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=25) |
| 1994 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1994.pdf#page=1) line 24 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1994.pdf#page=2) line 21, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1994.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1994.pdf#page=2) line 42, [1040 instr. p.25](https://www.irs.gov/pub/irs-prior/i1040--1994.pdf#page=25) |
| 1995 | 40 | No | Care 41, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1995.pdf#page=1) line 24 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1995.pdf#page=2) line 20, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1995.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1995.pdf#page=2) line 42, [1040 instr. p.24](https://www.irs.gov/pub/irs-prior/i1040--1995.pdf#page=24) |
| 1996 | 38 | No | Care 39, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1996.pdf#page=1) line 24 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1996.pdf#page=2) line 20, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1996.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1996.pdf#page=2) line 40, [1040 instr. p.22](https://www.irs.gov/pub/irs-prior/i1040--1996.pdf#page=22) |
| 1997 | 39 | No | Care 40, then [6251 p.1](https://www.irs.gov/pub/irs-prior/f6251--1997.pdf#page=1) line 24 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1997.pdf#page=2) line 20, [R instr. p.2](https://www.irs.gov/pub/irs-prior/i1040sr--1997.pdf#page=2), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1997.pdf#page=2) line 41, [1040 instr. p.19](https://www.irs.gov/pub/irs-prior/i1040--1997.pdf#page=19) |
| 1998 | 40 | No | Care 41 only | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1998.pdf#page=2) line 20, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--1998.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1998.pdf#page=2) line 42, [1040 instr. p.31](https://www.irs.gov/pub/irs-prior/i1040--1998.pdf#page=31) |
| 1999 | 40 | No | Care 41 only | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--1999.pdf#page=2) line 20, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--1999.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--1999.pdf#page=2) line 42, [1040 instr. p.32](https://www.irs.gov/pub/irs-prior/i1040--1999.pdf#page=32) |
| 2000 | 42 (40 + 41) | Includes 41 | Foreign 43, then care 44 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2000.pdf#page=2) line 20, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2000.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2000.pdf#page=2) line 45, [1040 instr. p.35](https://www.irs.gov/pub/irs-prior/i1040--2000.pdf#page=35) |
| 2001 | 42 (40 + 41) | Includes 41 | Foreign 43 + care 44 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2001.pdf#page=2) line 20, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2001.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2001.pdf#page=2) line 45, [1040 instr. p.36](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=36) |
| 2002 | 44 (42 + 43) | Includes 43 | Foreign 45 + care 46 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2002.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2002.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2002.pdf#page=2) line 47, [1040 instr. p.38](https://www.irs.gov/pub/irs-prior/i1040--2002.pdf#page=38) |
| 2003 | 43 (41 + 42) | Includes 42 | Foreign 44 + care 45 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2003.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2003.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2003.pdf#page=2) line 46, [1040 instr. p.39](https://www.irs.gov/pub/irs-prior/i1040--2003.pdf#page=39) |
| 2004 | 45 (43 + 44) | Includes 44 | Foreign 46 + care 47 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2004.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2004.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2004.pdf#page=2) line 48, [1040 instr. p.36](https://www.irs.gov/pub/irs-prior/i1040--2004.pdf#page=36) |
| 2005 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2005.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2005.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2005.pdf#page=2) line 49, [1040 instr. p.40](https://www.irs.gov/pub/irs-prior/i1040--2005.pdf#page=40) |
| 2006 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2006.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2006.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2006.pdf#page=2) line 49, [1040 instr. p.40](https://www.irs.gov/pub/irs-prior/i1040--2006.pdf#page=40) |
| 2007 | 46 (44 + 45) | Includes 45 | Care 47 + foreign 51 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2007.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2007.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2007.pdf#page=2) line 48, [1040 instr. p.37](https://www.irs.gov/pub/irs-prior/i1040--2007.pdf#page=37) |
| 2008 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2008.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2008.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2008.pdf#page=2) line 49, [1040 instr. p.40](https://www.irs.gov/pub/irs-prior/i1040--2008.pdf#page=40) |
| 2009 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2009.pdf#page=2) lines 21–24, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2009.pdf#page=3), [1040 p.3](https://www.irs.gov/pub/irs-prior/f1040--2009.pdf#page=3) line 53, [1040 instr. p.45](https://www.irs.gov/pub/irs-prior/i1040--2009.pdf#page=45) |
| 2010 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2010.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2010.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2010.pdf#page=2) line 53, [1040 instr. p.42](https://www.irs.gov/pub/irs-prior/i1040--2010.pdf#page=42) |
| 2011 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2011.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2011.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2011.pdf#page=2) line 53, [1040 instr. p.42](https://www.irs.gov/pub/irs-prior/i1040--2011.pdf#page=42) |
| 2012 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2012.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2012.pdf#page=2) line 53, [1040 instr. p.45](https://www.irs.gov/pub/irs-prior/i1040--2012.pdf#page=45) |
| 2013 | 46 (44 + 45) | Includes 45 | Foreign 47 + care 48 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2013.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2013.pdf#page=3), [1040 p.3](https://www.irs.gov/pub/irs-prior/f1040--2013.pdf#page=3) line 53, [1040 instr. p.48](https://www.irs.gov/pub/irs-prior/i1040--2013.pdf#page=48) |
| 2014 | 47 (44 + 45 + 46) | Includes 45 | Foreign 48 + care 49 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2014.pdf#page=2) lines 21–22, [R instr. p.4](https://www.irs.gov/pub/irs-prior/i1040sr--2014.pdf#page=4), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2014.pdf#page=2) line 54, [1040 instr. p.49](https://www.irs.gov/pub/irs-prior/i1040gi--2014.pdf#page=49) |
| 2015 | 47 (44 + 45 + 46) | Includes 45 | Foreign 48 + care 49 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2015.pdf#page=2) lines 21–22, [R instr. p.4](https://www.irs.gov/pub/irs-prior/i1040sr--2015.pdf#page=4), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2015.pdf#page=2) line 54, [1040 instr. p.50](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=50) |

The earlier limits concern the amount usable against tax. Before 1998,
Schedule R can send the full tentative amount to Form 1040 even though
the nonrefundable credits stop at zero tax. In 1990–97 its instructions
direct filers with Schedule C (also C-EZ from 1992), D, E or F to the
minimum tax worksheet if total income (1040 line 23 through 1993, then
22), plus qualifying private-activity bond interest and net operating
loss deductions, exceeds the AMT exemption. The minimum tax line is the
amount **before** the AMT foreign tax credit. The regular foreign tax
credit also comes after Schedule R on Form 1040 throughout 1989–99.

The IRS archive returns 404 for the separate 1989 Schedule R
instructions. The [1989 SOI reprint](https://www.irs.gov/pub/irs-soi/89inar.pdf#page=120)
also includes the form alone. For that year the table uses [§26(a), PL 99-514 §701(c)(1)](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=256),
effective [after 1986 under §701(f)(1)](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=259),
Schedule R's
line 21 instruction (C, D, E or F), the ordering on Form 1040,
its instructions for lines 42 and 49, and Form 6251 lines 14–17.
The 1989 worksheet itself could not be checked.

Form 6251 applies 21% in 1989–90 and 24% in 1991–92 to the excess
over the exemption ($30,000 single or head, $40,000 joint or qualifying
widow(er), $20,000 separate). In 1993–97 the amounts rise to $33,750,
$45,000 and $22,500. Tax is 26% through $175,000 ($87,500 separate),
28% above. In 1997, [Form 6251 Part IV](https://www.irs.gov/pub/irs-prior/f6251--1997.pdf#page=2)
also limits tax on preferential gains, using [Schedule D lines 22,
25, 27 and 36](https://www.irs.gov/pub/irs-prior/f1040sd--1997.pdf#page=2).

In 2000–01 the calculation is in the instructions for Schedule R line 20.
In 2002–09 the form itself carries the limit, then from 2010 the
worksheet feeds line 21. In 2007 Form 1040 puts the foreign credit
after Schedule R, but Schedule R line 22 expressly counts it. [Form
2441 p.1](https://www.irs.gov/pub/irs-prior/f2441--2007.pdf#page=1)
also gives it priority over care. Education and retirement savings
credits do not enter these limits.

**2001**

[PL 107-16 §101(a)–(b)](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=5)
and [§101(d)](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=8)
gave eligible filers the initial bracket reduction as a separate
§6428 credit for 2001. [PL 107-147 §411(a)](https://www.govinfo.gov/content/pkg/PLAW-107publ147/pdf/PLAW-107publ147.pdf#page=24)
[retroactively](https://www.govinfo.gov/content/pkg/PLAW-107publ147/pdf/PLAW-107publ147.pdf#page=33)
classified it as a nonrefundable personal credit. The [1040 line 47
worksheet](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=36)
starts with 5% of the first $6,000 ($10,000 head, $12,000 joint),
caps it at tax left after lines 43–46, then subtracts advances. Thus
neither the credit nor any advance reduces the room for Schedule R.

In the eligible income range the [tax rate schedule on p.71](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=71)
gives 15% on ordinary taxable income. [Schedule D lines 20–40](https://www.irs.gov/pub/irs-prior/f1040sd--2001.pdf#page=2)
give 10% on taxable net long-term gains, assuming no special classes or
qualified five-year gains. Claimable dependents without advances have a
[separate line 40 worksheet](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=33).
[Form 6251 lines 26–28](https://www.irs.gov/pub/irs-prior/f6251--2001.pdf#page=1)
also uses the unreduced regular tax to determine AMT. For review IDs 16429 and 16445, [deductions and exemptions](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=32)
leave $2,275 and $2,006 taxable. The [printed tax table](https://www.irs.gov/pub/irs-prior/i1040--2001.pdf#page=59)
gives $343 and $302. Continuous rates give $341.25
and $300.90. Both conventions cover Maine's tax in both cases.

**2014 onward**

In 2014–17 Form 1040 line 46 adds repayment of excess
advance premium tax credit to the limit. From 2018 that amount moves
to Schedule 2.
[PL 117-2 §9662](https://www.govinfo.gov/content/pkg/PLAW-117publ2/pdf/PLAW-117publ2.pdf#page=181)
waives repayment for 2020 retroactively. The CSV has no advance payment
field. It also omits the Form 8978 adjustment on Schedule 3 line
6l from 2021. Under [PL 117-2 §9631](https://www.govinfo.gov/content/pkg/PLAW-117publ2/pdf/PLAW-117publ2.pdf#page=157),
care for a qualifying U.S. resident in 2021 is refundable. [Form 2441
lines 10–11](https://www.irs.gov/pub/irs-prior/f2441--2021.pdf#page=1)
sends that credit to Schedule 3 line 13g, outside Schedule R’s limit.
Only nonrefundable care goes on line 2.

### Option 79 with a later federal year

The worksheet follows the federal year even when Maine still applies
§5219-A. In 2024–25 Schedule 2 line 1z aggregates the repayment and
other additions before adding AMT. The [2026 worksheet](https://www.irs.gov/pub/irs-pdf/i1040sr.pdf#page=4)
also uses [1040 line 18](https://www.irs.gov/pub/irs-pdf/f1040.pdf#page=2)
less [Schedule 3 lines 1, 2 and 6l](https://www.irs.gov/pub/irs-pdf/f1040s3.pdf).

| Year | 1040 tax start | AMT | Subtract in order | Schedule R & 1040 sources |
|---|---|---|---|---|
| 2016 | 47 (44 + 45 + 46) | Includes 45 | Foreign 48 + care 49 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2016.pdf#page=2) lines 21–22, [R instr. p.4](https://www.irs.gov/pub/irs-prior/i1040sr--2016.pdf#page=4), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2016.pdf#page=2) line 54, [1040 instr. p.50](https://www.irs.gov/pub/irs-prior/i1040gi--2016.pdf#page=50) |
| 2017 | 47 (44 + 45 + 46) | Includes 45 | Foreign 48 + care 49 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2017.pdf#page=2) lines 21–22, [R instr. p.4](https://www.irs.gov/pub/irs-prior/i1040sr--2017.pdf#page=4), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2017.pdf#page=2) line 54, [1040 instr. p.50](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=50) |
| 2018 | 11 (11a + Schedule 2) | Schedule 2, 45 | Schedule 3, foreign 48 + care 49 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2018.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2018.pdf#page=3), [1040 p.3](https://www.irs.gov/pub/irs-prior/f1040--2018.pdf#page=3), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2018.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2018.pdf#page=1) line 54 |
| 2019 | 12b (12a + Schedule 2, 3) | Schedule 2, 1 | Schedule 3, foreign 1 + care 2 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2019.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2019.pdf#page=3), [1040 p.3](https://www.irs.gov/pub/irs-prior/f1040--2019.pdf#page=3), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2019.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2019.pdf#page=1) line 6 |
| 2020 | 18 (16 + 17) | Schedule 2, 1 | Schedule 3, foreign 1 + care 2 | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2020.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2020.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2020.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2020.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2020.pdf#page=1) line 6 |
| 2021 | 18 (16 + 17) | Schedule 2, 1 | Schedule 3, foreign 1 + care 2 + 6l | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2021.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2021.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2021.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2021.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2021.pdf#page=1) line 6d |
| 2022 | 18 (16 + 17) | Schedule 2, 1 | Schedule 3, foreign 1 + care 2 + 6l | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2022.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2022.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2022.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2022.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2022.pdf#page=1) line 6d |
| 2023 | 18 (16 + 17) | Schedule 2, 1 | Schedule 3, foreign 1 + care 2 + 6l | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2023.pdf#page=2) lines 21–22, [R instr. p.3](https://www.irs.gov/pub/irs-prior/i1040sr--2023.pdf#page=3), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2023.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2023.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2023.pdf#page=1) line 6d |
| 2024 | 18 (16 + 17) | Schedule 2, 2 | Schedule 3, foreign 1 + care 2 + 6l | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2024.pdf#page=2) lines 21–22, [R instr. p.5](https://www.irs.gov/pub/irs-prior/i1040sr--2024.pdf#page=5), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2024.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2024.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2024.pdf#page=1) line 6d |
| 2025 | 18 (16 + 17) | Schedule 2, 2 | Schedule 3, foreign 1 + care 2 + 6l | [R p.2](https://www.irs.gov/pub/irs-prior/f1040sr--2025.pdf#page=2) lines 21–22, [R instr. p.4](https://www.irs.gov/pub/irs-prior/i1040sr--2025.pdf#page=4), [1040 p.2](https://www.irs.gov/pub/irs-prior/f1040--2025.pdf#page=2), [Sch. 2 p.1](https://www.irs.gov/pub/irs-prior/f1040s2--2025.pdf#page=1), [Sch. 3 p.1](https://www.irs.gov/pub/irs-prior/f1040s3--2025.pdf#page=1) line 6d |

### Earlier federal years under option 79

Option 79 shifts the state year only. `src/check.for:209–212` rejects
a state request with a federal year before 1977, even if the shift would
put Maine in 1989–2015. In `law60`, former §37 concerned retirement
income through 1975. [PL 94-455 §§503, 508](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=40)
introduced the age credit for years beginning after 1975.
[1976 Schedule R lines 5–7](https://www.irs.gov/pub/irs-prior/f1040sr--1976.pdf)
limit it to [Form 1040 line 18](https://www.irs.gov/pub/irs-prior/f1040--1976.pdf),
after the general credit. For 1976 the federal calculation takes
the claim in `d(32)`, zero on ordinary CSV rows. Slot 227 computes
lines 1–7 from age, AGI and benefits, and respects a positive claim. The alternative 1976 election
of the old retirement credit under [PL 95-30 §403](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=30)
is outside the CSV model.

The following limits use the federal year. All entries exclude AMT
and foreign tax credits from the calculation. [PL 95-30 §§101(c), 103, 106](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=7)
revised the general credit after 1976 and extended it through 1978.
It is built into the tax reported on Form 1040, which TAXSIM
represents as `taxbc-gencr`. See the [1977](https://www.irs.gov/pub/irs-prior/i1040--1977.pdf#page=12)
and [1978](https://www.irs.gov/pub/irs-prior/i1040--1978.pdf#page=11)
instructions for line 35. Through 1983, Schedule R lines 6–7 use
the full tax on the indicated line, even in years where the political
contributions credit precedes the elderly credit on Form 1040.

[PL 98-21 §122(a), (d)](https://www.govinfo.gov/content/pkg/STATUTE-97/pdf/STATUTE-97-Pg65.pdf#page=21)
doubled the initial amounts and extended eligibility to qualifying
disabled filers for years beginning after 1983.
[PL 98-369 §§471–472, 475(a), 612(a)](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=332)
moved the elderly credit to §22 and capped the aggregate personal
credits in §26 for years beginning after 1983. In 1984–86, Schedule R
ends at line 21. Form 1040 applies the limit to personal credits as a
group. Allocate the available tax in line order, with care first.
From 1987 [PL 99-514 §701(c)(1), (f)(1)](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=256)
also subtracts tentative minimum tax (TMT) under §26. This
changes the amount available to a shifted Maine year only. Maine's
own 1987–88 calls still use the tentative amount.

| Federal year | Limit in Form 1040 lines | Sources |
|---|---|---|
| 1977 | 37 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1977.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1977.pdf#page=2) |
| 1978 | 37 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1978.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1978.pdf#page=2) |
| 1979 | 37 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1979.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1979.pdf#page=2) |
| 1980 | 37 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1980.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1980.pdf#page=2) |
| 1981 | 37 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1981.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1981.pdf#page=2) |
| 1982 | 40 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1982.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1982.pdf#page=2) |
| 1983 | 40 | [R p. 1](https://www.irs.gov/pub/irs-prior/f1040sr--1983.pdf#page=1), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1983.pdf#page=2) |
| 1984 | 40 − 41 | [R p. 2](https://www.irs.gov/pub/irs-prior/f1040sr--1984.pdf#page=2), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1984.pdf#page=2) |
| 1985 | 40 − 41 | [R p. 2](https://www.irs.gov/pub/irs-prior/f1040sr--1985.pdf#page=2), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1985.pdf#page=2) |
| 1986 | 40 − 41 | [R p. 2](https://www.irs.gov/pub/irs-prior/f1040sr--1986.pdf#page=2), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1986.pdf#page=2) |
| 1987 | 39 − 40 − TMT | [R p. 2](https://www.irs.gov/pub/irs-prior/f1040sr--1987.pdf#page=2), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1987.pdf#page=2) |
| 1988 | 40 − 41 − TMT | [R p. 2](https://www.irs.gov/pub/irs-prior/f1040sr--1988.pdf#page=2), [1040 p. 2](https://www.irs.gov/pub/irs-prior/f1040--1988.pdf#page=2) |

## Federal storage

[IRC §22](https://www.law.cornell.edu/uscode/text/26/22) sets the
tentative amount. [IRC §26(a)](https://www.law.cornell.edu/uscode/text/26/26)
limits the combined credits. [2012 Schedule R lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
takes the smaller amount.

- `src/nlaw.for:89–111` computes the age-based Schedule R amount
  for Maine with the appropriate single, joint or separate threshold.
  The tentative federal credit in 54 stays unchanged. When only one
  spouse qualifies, the threshold affects the rate as well as the tax.
  In 1991–92, changing the precision of Maine taxable income alone could move
  4.73% to 4.72% on ten joint returns. The correct unrounded rate there
  is 6.225%, including 1.5 points of phaseout.
- `src/law87.for:1797–1835` uses the annual worksheet above.
  The federal routine already computes `tamt` before subtracting
  AMT foreign credit and regular tax.
  In 1997 the routine uses Form 6251 Part IV even on gains of $1 or
  less. It reuses tax on ordinary income and takes 10% of the taxable
  gain in double precision for Schedule D. Otherwise a half-cent step
  crossing the zero-credit boundary can miss by 0.01 percentage point.
  `taxbca` includes AMT from 2000. The uncapped care amount is needed
  because the federal calculation can clip care to the reduced 2001 tax.
  The limit for that year uses taxable income and net eligible gains
  from the federal calculation. It uses the larger of pre-reduction
  regular tax less foreign credit and the AMT floor, so the increase
  in regular tax cannot also be counted as AMT.
- `src/nlaw.for` clears all 255 positions on each call. The dispatch is
  law60 through 1976, law79 in 1977–86, law87 in 1987–2023 and law24
  in `src/19la.for` thereafter. All four now supply `eldallow` in
  position 227 without moving any other slot. The other limits are in
  `src/law60.for:660–669`, `src/law79.for:628–634` and
  `src/19la.for:1270–1273`.
- `src/tcalc2.for:23–55` runs a separate pass for Maine 1989–2015
  when either filer is at least 65. It removes the driver's $0.001
  dividend from total and qualified dividends before applying federal
  thresholds, including on marginal runs. After Maine computes the
  cap and its other lines, the usual federal pass restores the ordinary
  federal results. Only Maine tax and the allowed amount carry over.
  The federal deduction for state tax can still feed back on later passes.
  `src/20me.for:239–243,512–515` keeps continuous income for the
  cap and the $2,000 cutoff on these returns.
- `src/nlaw.for:25–47` and `src/sstax.for:1–17,103–134` use exact
  Schedule SE rates on the Maine pass. The single-precision constants
  otherwise shift the income at a bracket change on a $1 step (ID
  9617). The ordinary federal and payroll calculations keep their
  original rates. [IRC §§1401 and 164(f), PL 111-312 §601](https://www.govinfo.gov/content/pkg/PLAW-111publ312/pdf/PLAW-111publ312.pdf#page=15)
  and [PL 112-96 §1001](https://www.govinfo.gov/content/pkg/PLAW-112publ96/pdf/PLAW-112publ96.pdf#page=4)
  make 2011–12 the payroll tax holiday. For the rows below the cap,
  use 92.35% of profit and deduct half of 15.3% in
  [1990](https://www.irs.gov/pub/irs-prior/f1040sse--1990.pdf#page=2)
  and [1996](https://www.irs.gov/pub/irs-prior/f1040sse--1996.pdf#page=2).
  In [2011](https://www.irs.gov/pub/irs-prior/f1040sse--2011.pdf#page=2)
  and [2012](https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf#page=2),
  Schedule SE line 13 uses 59.6% of 10.4% plus half of 2.9%.
- `src/20me.for:334–337,511` takes 20% of 227 in 1989–2015, subject to Maine tax.
  [PL 2015 c.267 §§DD-25, DD-34](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
  ends the credit in 2016.

## Historical scope

Maine used the credit received, with a state liability cap, from
the beginning. [Former §5130](https://web.legislature.maine.gov/statutes/36/title36sec5130.html)
was enacted by [PL 1977 c.686 §11](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c686.pdf#page=7)
for 1978 under former IRC §37. [PL 1985 c.691 §33](https://lldc.mainelegislature.org/Open/Laws/1985/1985_PL_c691.pdf#page=23)
updated the reference to §22 and excluded under-65 entitlement in 1986.
[PL 1987 c.504 §§14,32,39](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=7)
replaced it with [§5219-A](https://legislature.maine.gov/statutes/36/title36sec5219-A.html)
for 1987, dropping that exclusion. [PL 1999 c.521 §B-7](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
and [PL 2003 c.390 §§46–47](https://lldc.mainelegislature.org/Open/Laws/2003/2003_PL_c390.pdf#page=9)
preserved the full-year resident rule.

The Maine-year change starts in 1989. For compatibility, 1978–86
(law79) and 1987–88 (law87) still read 54. Repointing 1987–88
alone would make both examples below worse.

## Other readers of the tentative credit

A zero floor in a federal
liability calculation may already absorb a tentative excess. No changes
were made to any of these routines.

| File and lines | Federal amount called for |
|---|---|
| `05ca:647,649` | **Tentative analogue** for 1978–91. Former R&TC §17052.9 initially computed a state amount, later half the §22 computation, with a public-pension alternative. [1982 c.195 p.600](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1982/82Vol1_Chapters.pdf#page=602), [1985 c.1461 §8](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1985/85Vol3.PDF#page=1113), [1987 c.1138 §21](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1987/87Vol3.PDF#page=14). |
| `15in:159–160` | **Tentative**, 2/15 through 1979 and 12.67% in 1980. [Former IC 6-3-3-4.1](https://law.justia.com/codes/indiana/2024/title-6/article-3/chapter-3/section-6-3-3-4-1/), [45 IAC 3.1-1-78](https://www.law.cornell.edu/regulations/indiana/45-IAC-3.1-1-78), [Bulletin 7](https://secure.in.gov/dor/files/ib07.pdf#page=4). |
| `19la77:211,213` | **Allowed** under [La. R.S. 47:297(B)](https://law.justia.com/codes/louisiana/2015/code-revisedstatutes/title-47/rs-47-297/). Lines 217–222 overwrite both reads. |
| `23mi:194,548,610` | **Schedule R base** for the subtraction and investment deduction cap. Keep `c(54)/.15`. [MCL 206.30(1)(f)(v), (p)](https://www.legislature.mi.gov/documents/mcl/pdf/mcl-206-30.pdf#page=2). |
| `24mn:1897` | **Probably tentative**, 1987 only. [Minn. Stat. §290.06 subd.20, art.1 §33](https://www.revisor.mn.gov/laws/1987/0/268/) uses 40% of the amount qualifying under §22. Neither the text nor the [DOR history](https://www.lrl.mn.gov/docs/pre2003/mandated/890340.pdf#page=59) settles §26 explicitly. Verify the 1987 M1 before switching. |
| `28ne:105` | **Allowed**, 100% in 2024–25 under [Neb. Rev. Stat. §77-2715.07(1)(a)](https://nebraskalegislature.gov/laws/statutes.php?statute=77-2715.07). |
| `28ne77:862,864` | **Allowed**, half in 1981–88, full in 1989–2023. [1981 LB197 §§1–2](https://nebraskalegislature.gov/FloorDocs/87/PDF/Slip/LB197.pdf#page=3), [1987 LB773 §6](https://nebraskalegislature.gov/FloorDocs/90/PDF/Slip/LB773.pdf#page=5), [1989 LB739 §§2,4](https://nebraskalegislature.gov/FloorDocs/91/PDF/Slip/LB739.pdf). |
| `33ny:591` | **Allowed** in the child credit limit under [Tax Law §606(c-1)](https://www.nysenate.gov/legislation/laws/TAX/606) and [IT-213-I A10f](https://www.tax.ny.gov/pdf/2024/inc/it213i_2024.pdf#page=2). This read is bypassed by the current year dispatch. |
| `33ny77:1567` | **Allowed**, 2018–21, recompute with NY federal AGI if required. [Tax Law §606(c-1)](https://www.nysenate.gov/legislation/laws/TAX/606), [2018 A8g](https://www.tax.ny.gov/pdf/2018/inc/it213i_2018.pdf#page=2), [2021 A8h](https://www.tax.ny.gov/pdf/2021/inc/it213i_2021.pdf#page=2). |
| `38or:593` | **Tentative**, 40% in 1987–2015. [ORS 316.087(1)](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1987-Chapter-316.pdf) expressly disregards §26. [Sunset](https://www.oregonlegislature.gov/bills_laws/ors/ors316.html). |
| `40ri:242,245,488` | **Allowed** in recomputed federal liability through 2000. [R.I. Gen. Laws §44-30-2(a)–(b)](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-I/44-30-2.htm). |
| `46vt:198` | **Allowed** in federal liability through 2000 under former 32 V.S.A. §§5811(4), 5822. [Tarrant, Vermont Supreme Court](https://law.justia.com/cases/vermont/supreme-court/1999/96-608op.html), [JFO p.25](https://ljfo.vermont.gov/assets/Publications/Other-Fiscal-Facts-Booklets/f03afd0147/2000_Fiscal_Facts.pdf#page=25). |

## Comparisons

In the default grid, all 2,100 returns with a numeric difference from
#346 matched the independent calculation of Maine tax before credits,
credits, net tax and rate, conditional on reported deductions. The
default sample has no dividends or Schedule C profit, so this
round changes no results in it. The separate
targeted comparisons [below](#four-interactions-with-the-credit-limit)
show where other parts of the return still cause errors.

| Revised versus | Returns | Any output | State tax | State rate | Any federal field | Federal tax |
|---|---:|---:|---:|---:|---:|---:|
| Maine vs main | 32,928 | 17,260 | 15,887 | 12,654 | 17 | 7 |
| Maine vs #346 | 32,928 | 2,100 | 1,597 | 1,149 | 17 | 7 |
| Maine vs 954605b | 32,928 | 0 | 0 | 0 | 0 | 0 |
| Other states and DC vs each | 7,350 | 0 | 0 | 0 | 0 | 0 |
| Federal only vs each | 6,600 | 0 | 0 | 0 | 0 | 0 |

The two control batches matched byte for byte, including stderr. Six
unchanged convergence warnings occurred in the other-state batch.
Maine and federal-only batches had empty stderr. Numeric comparisons
ignore signed zero. The comparison with main includes the
effects of #346. Both baselines enter the class comparison below.
I repeated all three Maine elections and both control batches on
the final binary. Stdout and stderr matched the binary immediately
before the 49=12 correction byte for byte.

### Maine by year

There are 672 returns per year. Each tax / rate pair counts changes
in net Maine tax and marginal rate. The other columns compare with
#346. The federal counts also match the comparison with main. The
federal pair counts any federal field / federal liability. Net is
the sum of signed changes in Maine tax in dollars. Years omitted
have zero changes. The final column preserves the historical
round 2 comparison with the first review.

| Year | Main tax / rate | Any vs #346 | #346 tax / rate | v40 | Pay less Maine | Net | Federal | 90c2a25 tax / rate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1989 | 650 / 552 | 79 | 45 / 16 | 76 | 45 | -893.55 | 0 / 0 | 45 / 16 |
| 1990 | 647 / 549 | 71 | 40 / 16 | 71 | 40 | -846.84 | 0 / 0 | 40 / 16 |
| 1991 | 646 / 552 | 116 | 36 / 75 | 77 | 30 | -827.20 | 0 / 0 | 30 / 84 |
| 1992 | 644 / 554 | 131 | 56 / 91 | 96 | 30 | -713.13 | 0 / 0 | 33 / 79 |
| 1993 | 643 / 557 | 97 | 75 / 45 | 97 | 46 | -649.77 | 0 / 0 | 46 / 16 |
| 1994 | 641 / 551 | 102 | 80 / 50 | 102 | 46 | -529.19 | 0 / 0 | 46 / 16 |
| 1995 | 640 / 550 | 111 | 86 / 64 | 111 | 40 | -436.26 | 0 / 0 | 40 / 18 |
| 1996 | 640 / 546 | 109 | 82 / 62 | 109 | 36 | -340.76 | 0 / 0 | 36 / 16 |
| 1997 | 621 / 522 | 98 | 75 / 30 | 98 | 34 | -77.93 | 0 / 0 | 36 / 17 |
| 1998 | 615 / 517 | 87 | 68 / 21 | 86 | 36 | -309.71 | 0 / 0 | 36 / 16 |
| 1999 | 611 / 513 | 51 | 39 / 14 | 50 | 39 | -503.51 | 0 / 0 | 39 / 14 |
| 2000 | 611 / 513 | 51 | 38 / 16 | 50 | 38 | -477.58 | 0 / 0 | 38 / 16 |
| 2001 | 608 / 510 | 72 | 57 / 16 | 72 | 32 | -395.64 | 0 / 0 | 43 / 16 |
| 2002 | 607 / 509 | 77 | 65 / 14 | 77 | 31 | -218.77 | 0 / 0 | 31 / 14 |
| 2003 | 577 / 373 | 83 | 68 / 25 | 83 | 23 | 607.01 | 0 / 0 | 23 / 14 |
| 2004 | 576 / 378 | 88 | 73 / 57 | 84 | 20 | 1,317.63 | 4 / 1 | 20 / 13 |
| 2005 | 562 / 380 | 90 | 76 / 60 | 86 | 19 | 1,548.22 | 4 / 1 | 19 / 12 |
| 2006 | 550 / 374 | 83 | 70 / 55 | 80 | 17 | 1,524.30 | 3 / 1 | 17 / 10 |
| 2007 | 477 / 374 | 73 | 62 / 50 | 71 | 12 | 1,538.62 | 2 / 1 | 12 / 6 |
| 2008 | 538 / 382 | 95 | 89 / 81 | 93 | 5 | 2,967.02 | 2 / 1 | 5 / 2 |
| 2009 | 523 / 378 | 86 | 81 / 74 | 85 | 3 | 2,648.07 | 1 / 1 | 3 / 0 |
| 2010 | 526 / 381 | 86 | 81 / 74 | 85 | 3 | 2,639.07 | 1 / 1 | 3 / 0 |
| 2011 | 481 / 382 | 82 | 78 / 73 | 82 | 2 | 2,548.86 | 0 / 0 | 2 / 0 |
| 2012 | 574 / 476 | 67 | 64 / 57 | 67 | 2 | 1,775.08 | 0 / 0 | 2 / 0 |
| 2013 | 444 / 340 | 6 | 5 / 5 | 6 | 0 | 23.35 | 0 / 0 | 0 / 0 |
| 2014 | 435 / 337 | 5 | 4 / 4 | 5 | 0 | 15.52 | 0 / 0 | 0 / 0 |
| 2015 | 435 / 337 | 4 | 4 / 4 | 4 | 0 | 7.62 | 0 / 0 | 0 / 0 |
| 2016 | 365 / 267 | 0 | 0 / 0 | 0 | 0 | 0.00 | 0 / 0 | 0 / 0 |
| Total | 15,887 / 12,654 | 2,100 | 1,597 / 1,149 | 2,003 | 629 | 11,940.53 | 17 / 7 | 645 / 411 |

The largest increase was $67.26. Of the 1,597 tax changes, 470
involved one eligible spouse on a joint return. The remaining changes
include corrections to the federal limit and cent differences from
removing the extra dividend and using full precision. The seven
federal increases all concern returns with zero state tax before and after.

### Why some federal columns change

`src/tcalc.for:26–57` chooses the smaller unrounded sum of federal
and state tax. On 17 returns the former tie or standard advantage
disappears. Each of the 17 has exactly the same federal outputs on all
four builds when each election is held fixed. All 17 move from
standard on #346 to itemized on this revision. Maine tax and rate
are zero on both of those builds for all 17. The federal
fields affected are v13, v17, v18, v19 and v28, plus fiitax and frate
on seven. The largest liability increase is $32.48.

[IRC §63(e)](https://www.govinfo.gov/content/pkg/USCODE-2010-title26/pdf/USCODE-2010-title26-subtitleA-chap1-subchapB-partI-sec63.pdf#page=2)
permits electing smaller federal itemized deductions.
[36 M.R.S. §5125(1)–(2), PL 2003 c.390 §34](https://lldc.mainelegislature.org/Open/Laws/2003/2003_PL_c390.pdf#page=7)
allows retaining the Maine [standard deduction](me-deductions.md).
Thus the revised credit can make federal itemization preferable even
when the taxpayer's only deduction is sales tax.

```csv
taxsimid,year,state,mstat,page,pwages,ltcg,idtl,opt1,opt1v
12,2004,20,1,69,0,12077,2,51,1
13,2004,20,1,69,0,12077,2,51,2
14,2004,20,1,69,0,12077,2,0,0
```

| Election | Federal before → after | Maine before → after | Revised sum |
|---|---:|---:|---:|
| Standard | 0 → 0 | 0 → 34.27 | 34.27 |
| Itemized | 29.65 → 29.65 | 0 → 0 | 29.65 |
| Default | 0 → 29.65 | 0 → 0 | 29.65 |

The standard trial allows $146.35 federally and $29.27 in Maine.
The itemized trial has $436.38 before credits and can use the full
$406.73, enough to eliminate Maine's $63.54 tax. The federal result
uses the existing sales tax estimate detailed below. Making the old
election win would require changing the optimizer or feeding it a
different Maine liability. Neither was done.

| Year | Income in the 17 switched returns | Count | Federal tax before → after where changed |
|---|---|---:|---|
| 2004 | Gains only, 11,138 / 11,451 / 11,764 / 12,077 | 4 | 0 → 29.65 |
| 2005 | Same | 4 | 0 → 29.80 |
| 2006 | Gains only, 11,451 / 11,764 / 12,077 | 3 | −30 → −5.99 |
| 2007 | Gains only, 11,764 / 12,077 | 2 | 0 → 19.16 |
| 2008 | Wages + gains, 7,842 + 3,922 or 8,051 + 4,026 | 2 | −300 → −267.52 |
| 2009 | Wages + gains, 8,051 + 4,026 | 1 | −400 → −382.31 |
| 2010 | Same | 1 | −400 → −384.49 |

Only the last income in each row changes net federal tax. All are single,
age 69 for gains only and 71 for wages plus gains.

The same 32,928 returns were run with each election fixed. Relative to
#346, standard (51=1) changed 1,614 Maine taxes and 1,166 rates, with
zero federal changes. Itemizing (51=2) changed 867 Maine taxes and
558 rates. Through [IRC §164](https://www.law.cornell.edu/uscode/text/26/164)
and `src/tcalc2.for:46–71`, 672 itemized returns changed at least one
federal field. Counts were 561 for v17, 387 for v18, 378 for v19,
375 for v28, 414 for frate and 374 for fiitax. The 374 federal tax
changes were all joint returns with one qualifying spouse, 260 in
1989–97 and 114 in 1998–2003. For example, forcing ID 98 to itemize
changes the deduction for state income tax from $60 to $22.50,
increasing federal tax from $1,581 to $1,586.63. Main gives $1,590.
Federal net tax continues to use the wrong $75 tentative amount.
These are build comparisons, separate from the default grid and the
conditional reference calculation.

| Forced trial | Versus | Any | Maine tax | Rate | Any federal | Federal tax |
|---|---|---:|---:|---:|---:|---:|
| Standard | Main | 17,260 | 15,887 | 12,654 | 0 | 0 |
| Standard | #346 | 2,100 | 1,614 | 1,166 | 0 | 0 |
| Itemized | Main | 21,958 | 17,807 | 14,258 | 7,983 | 7,553 |
| Itemized | #346 | 1,484 | 867 | 558 | 672 | 374 |
| Either | 954605b | 0 | 0 | 0 | 0 | 0 |

### Reproduction and law check

I built `origin/main` at `43d41f7`, #346 at `b78ab68`, the initial
merge `954605b` and the revision with the macOS release flags plus
`-finit-local-zero`. The first two builds used temporary detached
worktrees in the job workspace. All comparisons ran sequentially
with `idtl=2`. Build counts compare numeric outputs. I wrote separate
calculations for the two disputed returns, the 1989–2015 grid and
the bracket controls before changing the implementation.

For each year and k from 0 through 55, set S = 3,000 + 313k and
J = 6,000 + 431k. The following are the Maine profiles in ID order.
Each pair of ages is joint. The gain is the difference between the
total and wages. All divisions in the wages column round down.

| Ages | Total | Wages | Additional gross Social Security |
|---|---:|---:|---:|
| 66 | S | S | 0 |
| 69 | S | 0 | 0 |
| 71 | S | 2S/3 | 0 |
| 74 | S | S/2 | 1,800 |
| 68, 65 | J | J | 0 |
| 70, 71 | J | 0 | 0 |
| 66, 69 | J | 4J/5 | 0 |
| 72, 60 | J | J | 0 |
| 66, 55 | J | 0 | 0 |
| 62 | S | S | 0 |
| 64 | S | S/2 | 0 |
| 60, 61 | J | J | 0 |

The last three profiles are taxable disability payments reported as
primary wages. They are controls for the missing disability input.
The other jurisdictions use three profiles per year and state.
With i = 0, 1, 2 and q = (399 × state + 199 × year + 103i) modulo
12,000, use single age 65 + (state modulo 18) with q wages and
13,500 − q gains, joint ages 69 and 68 with 10,000 + q wages, 1,000
gains and 800 Social Security, then single age 62 with 40,000 + q
wages and q gains. The federal batch uses i = 0…99, alternating
single and joint, cycling primary ages 62, 65, 75, spouse 67, wages
253i, gains 987i modulo 8,500 and Social Security 300 × (i modulo 5).

The separate form calculation below covers the low-income profiles.
The extended comparison also used the higher joint brackets from
the [printed rate tables](me-rates.md). It uses the
[annual schedules](me-rates.md), the annual federal worksheets above
and TAXSIM's continuous tax convention. It evaluates the base and
one-cent wage increase for all 18,144 default profiles in 1989–2015, using reported
deductions and exemptions. These cases have no care, taxable
benefits or AMT. For childless workers I held the federal EIC input
to Maine fixed at the reported amount, with its phaseout slope
where it can reduce positive Maine tax. I also priced the three
under-65 profiles with the disability interpretation below, including
a separate check of [childless EIC thresholds](#childless-eic).
Ordinary rates are 15% through
**2001** and 10% thereafter where the federal tax limit can bind.
Gain rates are 15% through 1996, 10% for ordinary long gains in
1997–2003 (pre-May sale in 2003), 5% in 2004–07 and zero thereafter.
The [low-income credit](me-credits.md#when-the-taxpayer-count-matters)
can absorb the rest of Maine tax. Tolerance is half a cent or 0.005
percentage points for two-decimal output. This checks the affected
lines conditional on the chosen deductions. It does not independently
price the federal election, every federal field, or the control batches.

The calculation includes all 672 default 2001 returns. On 90c2a25, 13 tax results were farther away than #346,
including two rate results. The revision has zero such cases.

| Grid IDs | Maine tax on #346 | 90c2a25 | Revised | Continuous law |
|---|---:|---:|---:|---:|
| 16417, 16429, 16441, 16453, 16465, 16477 | 0 | 1 | 0 | 0 |
| 16445, 16457, 16469, 16481, 16493 | 0 | 2 | 0 | 0 |
| 16505, 16507 | 0.64 | 2 | 0.63 | 0.635 |
| Last two, wage rate | 3.5% | 0% | 3.5% | 3.5% |

<details>
<summary>Independent Python reference for affected grid rows</summary>

These functions cover the income ranges and filing statuses above.
Pass federal deductions plus exemptions as `f_ded` and Maine
deductions plus exemptions as `m_ded`. Use the original income,
excluding the driver's increment. Compare the first result at
`delta=0` and `delta=.01`, multiplying the difference by 10,000.
The other results are credits, Maine tax before credits, the amount
allowed federally and regular tax before credits. This code has no
dependency on TAXSIM. Later-year AMT and care examples use the
separate calculations in the test descriptions.

```python
def tentative(y, joint, count, agi, benefits):
    # IRC 22 and 37, Schedule R, net benefits are exempt
    if not count: return 0
    base = (7500 if joint and count==2 else 5000) / (2 if y<1984 else 1)
    return .15*max(0,base-benefits-.5*max(0,agi-(10000 if joint else 7500)))

def tax(y, taxable, long):
    # 1040 first bracket and Sch D, ordinary >18 month gain after May 6
    # in 1997, no five-year gain in 2001–03, before May 6 in 2003
    gains = min(taxable, max(0,long))
    ordinary = taxable - gains
    rate = .15 if y<=1996 else .10 if y<=2003 else .05 if y<=2007 else 0.
    return (.15 if y<=2001 else .10)*ordinary + rate*gains

def minimum(y, joint, amti, taxable, long):
    # 6251 before AMT foreign credit. At Schedule R incomes here the
    # amount of gain taxed in the 15% bracket = min(taxable, long).
    exemption = (40000 if joint else 30000) if y<1993 else (45000 if joint else 33750)
    if y in (2001,2002): exemption = 49000 if joint else 35750
    excess = max(0,amti-exemption)
    if y<1991: return .21*excess
    if y<1993: return .24*excess
    g = min(excess,long) if y>=1997 else 0
    return .26*(excess-g)+.1*min(g,taxable)+.2*max(0,g-taxable)

def schedule_r(y, proposed, regular, tmt=0, care=0, foreign=0, amt=0, general=0):
    if y<=1975: return 0
    if y<1984: room=regular-general
    elif y<1987: room=regular-care
    elif y<1998: room=regular-care-tmt
    elif y<2000: room=regular-care
    else: room=regular+amt-foreign-(0 if y==2021 else care)
    return min(proposed,max(0,room))

# 36 MRSA 5111 annual printed base tax, low brackets only (me-rates.md)
def me(y,j,x):
    if 2013<=y<=2015: return .065*max(0,x-(10450 if j else 5200))
    single=[4000,4050]+[4150]*11+[4200,4250,4350,4450,4550,4750,4850,5050,4950,5000,5100]
    joint=[8000,8100]+[8250]*11+[8400,8500,8700,8900,9150,9500,9750,10150,9950,10000,10200]
    first=(joint if j else single)[y-1989]
    if y in (1991,1992):
        if x>=(16500 if j else 8250):return (563 if j else 281)+.0735*(x-(16500 if j else 8250))
        return .021*x if x<first else (173 if j else 87)+.04725*(x-first)
    if x<first: return .02*x
    second=([8250]*9+[8350,8450,8650,8850,9100,9450,9700,10050,9850,9950,10150])[y-1993] if y>=1993 else 2*first
    if not j and x>=second:
        if y<=1990:return (260 if y==1989 else 263)+.07*(x-second)
        base=([268]*9+[271,274,281,287,296,307,315,326,320,323,329])[y-1993]
        return base+.07*(x-second)
    return .02*first+.045*(x-first)

def check(y, joint, count, agi, gains, ss, f_ded, m_ded, delta=0, bond=0, foreign=0,
          care=0, other=0, amtded=0):
    # No taxable benefits in the affected set, no other adjustments.
    agi+=delta
    ft=max(0,agi-f_ded)
    reg=tax(y,ft,gains)
    tmt=minimum(y,joint,agi+bond-amtded,ft,gains) if y<=2002 else 0
    t=tentative(y,joint,count,agi,ss)
    r=schedule_r(y,t,reg,tmt,care,foreign,max(0,tmt-max(0,reg-foreign)))
    x=max(0,agi-m_ded)
    mt=me(y,joint,x)
    cr=min(mt,.2*r)
    if 1997<=y<=2012 and x<=2000+1e-10: cr=mt
    return mt-cr-other,cr,mt,r,reg
```

</details>

## Round 3 checks

### Build and regression tests

The initial normal run failed only on 20121 and 9973. The final
builds include all ten additional tests. The PolicyEngine agreement
line counts the scored subset of the repository. The snapshot check
covers the entire suite. The splitter map now lists `meschedr` and
drops `meseround`. All added fixed-form lines fit column 72.

```text
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh
built build/taxsim
python3 tests/run.py
TOTAL: 376/460 rows agree with PolicyEngine, 84 disagree, 5610 unscored
Output matches tests/expected.
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds
built build/bounds
python3 tests/run.py build/bounds
TOTAL: 376/460 rows agree with PolicyEngine, 84 disagree, 5610 unscored
Output matches tests/expected.
python3 tests/test_split.py
Ran 15 tests in 69.335s
OK
python3 tests/test_exchange.py
Ran 4 tests in 94.968s
OK
python3 tests/test_runner.py
Ran 41 tests in 45.097s
OK
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh
No test case depends on an unset local variable.
git diff --check
```

An earlier repeat of the runner tests hit the 60-second subprocess
timeout on the truncated verbose report. The entire suite passed
on retry with unchanged code. The unset-variable check reproduced
the same seven convergence warnings on each binary, in Georgia
(10, 11, 12, 14, 15, 35086) and Oklahoma (5546).

### Slopes, precision and options

I checked both endpoints before display rounding. The independent
comparisons allow $0.005 or 0.005 percentage point for two-decimal
output and apply the rate reporting limits. A discrepancy of one
display unit at an exact half tie can therefore be within tolerance.
The [annual deductions](me-deductions.md), [brackets](me-rates.md)
and [credit limits](#federal-limit-by-tax-year) are the sources.

| Standalone calculation | Rows | Checks | Outside tolerance here |
|---|---:|---|---:|
| 1997 and 2012 | 27,600 | staxbc, v40, siitax, srate | 0 |
| Other years in 1989–2015 | 134,400 | staxbc, v40, siitax, srate | 0 |
| 1992 and 2006 controls | 3,200 | v36, staxbc, siitax, srate | 0 |
| Dependent deduction limits | 43,200 | v34, v36, staxbc, siitax, srate | [8 v36 and 14 rates](#dependent-deduction-and-federal-payroll-precision) |

For each center I used 100 consecutive cents from −50 through +49
relative to the closest cent of wages or business profit, then
stepped wages (85), dividends (12, same starting wages) and profit
(17) by .001, .005, .01 and 1. I used single age 66 and 51=1 except
where option 68 adds the bond. I converted the target AGI less any
gain to gross profit using [Schedule SE](#federal-storage).
The 23 centers in 1997 and 2012 include the state and federal taxable
income starts, the $2,000 Maine cutoff, the regular tax / tentative
credit crossover and $17,500. Additional centers were $7,500, $9,300,
$11,450, $15,550 and $23,800 in 1997, and $7,500, $13,000, $15,350,
$20,400 and $12,250 in 2012. The final three 1997 centers used
$1,000 gain and $25,000 qualifying bond interest at $9,750,
$11,045.45454545 and ID 9973's AGI. Counts include overlapping
windows. The 1997 $23,800 center needs the third printed jump to
$846. The low-income Python example above ends one bracket earlier.

The other 112 centers use the same taxable starts, crossover and
$17,500 endpoint, plus the $2,000 Maine cutoff where applicable,
the $5,200 zero bracket in 2013–15 and ID 96's $8,000 with $25,850
of preferences. Identical centers in the annual list count once.
This batch compares only the revision to the reference. In 2003
[PL 108-27 §302](https://www.govinfo.gov/content/pkg/PLAW-108publ27/pdf/PLAW-108publ27.pdf#page=8)
puts qualified dividends at 5% for this group. See [Form 1040,
line 9b](https://www.irs.gov/pub/irs-prior/f1040--2003.pdf)
and the [2003 worksheet](https://www.irs.gov/pub/irs-prior/i1040--2003.pdf#page=37).
The first comparison used the grid's pre-May gain rate for dividends
and omitted the upper 1997 bracket. I corrected the independent
reference and reran both batches without further Fortran changes.

| 27,600 endpoint pairs vs | Different Maine tax | Different rate | Different v40 | Different staxbc | Farther on any of these |
|---|---:|---:|---:|---:|---:|
| Main | 27,600 | 25,057 | 19,496 | 24,576 | 0 |
| #346 | 6,472 | 7,623 | 6,320 | 132 | 0 |
| Merge | 56 | 7,915 | 56 | 112 | 0 |

The control sweep used the 1992 and 2006 rows of
[me-fractional-income](../../tests/cases/me-fractional-income.csv)
and two more 1992 centers where wages first displace taxable SE
earnings and reach the cap. I swept each income separately and
stepped that item at all four sizes. #346 and the merge missed
953 of the 1992 rates and 386 of the 2006 rates. None moved farther
from the calculation here. The $1 business step in 9617 still
crosses the 1996 printed $8,250 boundary at 57.15%.

The extra dependent comparison applies the published [deduction
floors and caps](me-deductions.md) in each year from 1989 to 2015.
For each of the 54 limits use a single dependent, age 40, with
$3,000 interest through 2012 and $6,000 thereafter. Subtract the
annual earned-income addition from the limit to get target net
earnings. Sweep 100 cents of wages with $440 of profit, then
100 cents of profit with no wages, at all four sizes. Elect the
standard deduction. All revised tax amounts matched. Among rates,
11,930 were outside tolerance on #346 and on the merge. Of the
14 remaining here, two are farther than #346, none farther than
main. All 22 discrepancies match the annual calculation with
main's payroll constants. The same-income wage checks are below.

No new fixed tolerance is used. The existing `mecents` test uses
four double-precision spacings. In the annual sweeps the largest
binary error measured in the gross-profit conversion against decimal
arithmetic was $5.09 × 10⁻¹². The smallest nonzero distance from a
cent was $8.025 × 10⁻⁸. Four spacings are $1.46 × 10⁻¹¹ at $23,801
and $2.91 × 10⁻¹¹ at $65,000 in the cap controls. At $11,045.45
the tolerance is $7.28 × 10⁻¹². The code never treats an entire
mill, a half cent or the remaining $0.000267685225 as a tie.

I also used Python `Fraction` on 2,400 pairs of endpoints. For each
disputed return I varied the main income from −50 to +49 cents at
all four step sizes. I added interest and an equal negative
`nonprop` adjustment of $0, $1,000,000.37 or $10,000,000.25. AGI is
unchanged by each pair. The largest simulated double-precision
AGI errors were $2.10 × 10⁻¹² without offsets and $9.09 × 10⁻¹⁰ with
offsets. Measured in units of machine epsilon times the sum of the
absolute inputs, including the SE deduction, the maxima were 0.750
and 0.205. Thus k = 1 covered the measured errors for this check.
No comparison or tolerance was added to the Fortran. The existing
four-spacing cent recovery uses the result's magnitude and alone
cannot absorb every cancellation error. All 2,400 revised taxes and
rates agreed with the rational calculation at output precision.
The merge missed at least one field on 1,842 pairs. Neither main
nor #346 matched both fields on any pair.

**Dividends with and without omission.** I checked 432 Maine taxes
and rates with wages of $13,000, $13,900 and $15,000, original
dividends of $0, $.001, $.005, $.01, $1 and $10, all four steps
and six settings. These were default, 49=12, 49=176, 86=1, 51=3
and 27=1. With 49=12 both amounts are absent. For 49=176 I used
TAXSIM's fallback of 33% ordinary dividends (`src/law87.for:237–245`).
The reference takes 20% of the lesser of 10% of ordinary taxable
income and 7.5% of the gap below $17,500. Main missed 360 rates,
#346 missed 120, the merge missed 93 and the revision missed none.
Of the 93, 48 had 49=12 and 45 lost part of a real step. On 16
of the 48, the merge also overstated tax at display precision.
The revision matched all 432 taxes.

**Build comparisons.** I ran the 45 case rows plus 2004 variants
with $500 of positive or negative nonprop or $500 of otherprop.
One probe per option uses 49 with items 9, 11, 12, 17, 20, 21,
34, 51, 64, 68, 70, 79, 85, 91, 176 and 211, each of 86, 89,
30, 27 and 88 set to 1, and 51 set to 1, 2 and 3. When both option
fields were occupied I kept the law or bond option in preference to
the step. The separate four-step sweep used items 11, 12, 14, 17,
18, 20, 21, 32, 34, 46, 51, 64, 66, 68, 70, 79, 81, 85, 86 and 91.
These probes count differences. They do not independently verify
every option's federal result.

| Probes | Versus | Any | Maine tax | Maine rate | Federal tax |
|---|---|---:|---:|---:|---:|
| 1,152 options | Main | 1,104 | 1,056 | 895 | 59 |
| | #346 | 763 | 631 | 648 | 55 |
| | Merge | 220 | 0 | 220 | 0 |
| 3,840 steps | Main | 3,680 | 3,680 | 2,503 | 240 |
| | #346 | 2,707 | 2,560 | 1,588 | 240 |
| | Merge | 151 | 0 | 151 | 0 |

The 55 federal tax changes against #346 were 20 probes of 97,
18 of 14, 15 of 16, and forced itemization on 98 and 9776.
All are covered by the [class checks](#class-explained).
On the initial merge versus revised, federal rates also change
through the itemized state deduction. For 97 the first three
dividend steps give 15.46%, 15.22% and 15.19% before, 15.15%
after. Main and #346 give 15%. With the #203 substitution the
slope is 15% × (1 + .01/.97) = 15.15464%. With the full credit
and the winning standard trial it is zero. For 9977 with 51=2
and the default cent step, main gives 13.94%, #346 and the merge
13.27%, revised 13.31%. With no age credit the federal slope
is 15% × .92935225 × (1 − .045) = 13.313%.
Forcing 51=1 on all 45 cases gives no federal liability differences
among builds. The original 22 cases agree with the merge throughout.

**Additional controls.** I applied the same 24 options to the six
fractional-income rows, the five pension controls and the age-40
dividend return. Of 288 probes, 67 differed from the merge and #346
on at least one output. Maine tax changed in 42, the Maine rate in
40 and federal tax in two. The 42 are the two 2006 versions of the
bracket jump, with 30=1 suppressing both rates. Only forced
itemization on those two changes federal tax, $2,766.95 to $2,767.02.
The [2006 rate schedule](https://www.irs.gov/pub/irs-prior/i1040--2006.pdf#page=84)
gives $755 + 15% × ($25,399.9983635 − $936.499885445 − $3,300 − $7,550)
less the modeled [$30 telephone credit](https://www.irs.gov/pub/irs-prior/i1040--2006.pdf#page=60).
Deducting the state tax jump on the wage step pushes the reported
federal rate to its −99% floor. Above the jump, the 13.725% slope
is 15% × (1 − .085). The displayed 13.72% and 13.73% are equidistant.
That accounts for 43 changed probes. The other 24 affect only
v36, 23 variants of the 1992 control and 2015 ID 5 with option 89.
For the latter, the alternate inputs add $20 to both business
and other income. [Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2015.pdf#page=2)
caps the 12.4% base at $923.50 while the 2.9% base is $941.97.
Subtracting $70.915565 and $10,300 from $118,616.50 gives
$108,245.584435, displayed as $108,245.58 instead of $108,245.59.

I treated positive nonprop as taxable alimony or fellowship income,
negative nonprop as a deductible adjustment and otherprop as ordinary
passive rent, royalties or nonqualified dividends. The alternative
[taxable refund](#alternative-meaning-of-nonprop) needs a distinct
state subtraction. The 2021 care row uses an age-five child, inside
that year's under-18 definition. Option 30 suppresses the marginal
calculation. Option 89 reports the alternate output.

### Merge check

`gh pr list --repo PolicyEngine/taxsim --state open` returned
72 PRs. I matched all 21 overlapping branches to their listed
head hashes. I ran `git merge-tree --write-tree --name-only HEAD
origin/<branch>`, repeating against `origin/main` and `b78ab68`.
Merge-tree tests the committed merge. I also checked the edited
files with three-way content merges. No additional conflict file
appeared. The merge with main itself was clean.

| PR | Conflict with 954605b | Already with main | Already with #346 |
|---|---|---|---|
| #446 | tests/pending/me/README.md | None | Same |
| #392 | None | src/law60.for | None |
| #376 | src/20me.for, src/law87.for | None | src/20me.for |
| #314 | src/07ct77.for, src/08de.for, src/11ga.for, src/13id.for, src/20me.for, src/33ny.for, src/47va.for, src/misc.for | Same | Same |
| #275 | src/20me.for | Same | Same |
| #273 | .github/workflows/build.yml, README.md | Same | Same |
| #263 | tools/units.tsv | None | Same |
| #149 | src/19la.for, src/law79.for, src/law87.for | None | None |
| #143 | src/tcalc2.for | src/47va.for | None |

#395's remote head is still 1b9be24. It is clean with the local
merge and main, and conflicts with bare #346 in doc/maine/me-287.md.
The other overlapping PRs were clean on all three comparisons,
including #346, #351, #331, #269, #268, #266, #261, #256, #240,
#232 and #186.

### Round 2 marginal rates and options (historical)

The first sweep used 52 income and profile combinations, each with
100 consecutive cents of wages and 100 of Schedule C profit. For
each starting value I used option 52 with $0.001, $0.005, $0.01
and $1 and the corresponding income item (85 or 17). This makes
41,600 results. A second sweep of 46 points added 36,800 results.
For profit, apply the Schedule SE adjustment above after 1989.
The checks price both endpoints, including any printed bracket
jump, and apply the output limits of −99% and 999%. In both sweeps
the independent calculation agreed within the display tolerance
on tax before credits, v40, Maine net tax and srate. No difference
from #346 moved those amounts farther from the reference.

| Sweep | Tax changes vs #346 | Rate changes | v40 changes | Tax before credits changes |
|---|---:|---:|---:|---:|
| First | 14,928 | 19,931 | 15,016 | 248 |
| Second | 12,928 | 18,948 | 12,916 | 176 |

The first set included the 1989, 1991 and 1996 AMT exemptions, the
1997 preferential-gain calculation, the 1998–2001 changes, the 2001
gain and ordinary income split, the 2012 crossover and the 2015
zero bracket. The second covered 1977 and 1986 paired with Maine
1989, joint returns in 1991, 1992, 1998, 2001 and 2012, the 2011
payroll rates and 2024 paired with Maine 2012. It includes the
$7,500 and $10,000 phaseout starts, $12,500, $17,500, $20,000 and
$25,000 endpoints and the nearby Maine and federal cutoffs. The
2024 business case uses the [Form 8995 lines 10–15](https://www.irs.gov/pub/irs-prior/f8995--2024.pdf#page=1)
taxable income limit.

I also compared all four builds on 540 steps, crossing nine profiles
with items 11, 12, 14, 17, 20, 21, 34, 64, 68, 70, 79, 81, 85, 86
and 91 and the four step sizes. Each revised rate was stable across
the steps except when $1 crossed Maine's printed $8,250 bracket at
ID 9617. ID 96 was 1.5% on main, zero on #346, −3%, 1%, −1%, −1%
on 90c2a25 and 4.2% at every step here. The first dollar of gain
in 1997 and qualified dividends in 2012 now both give 2%.

A further 1,520 step comparisons used the 12 review inputs and
seven additional profiles, including shifted 1987 and 1988 federal
years. In addition to the 15 items above, I included 18, 32, 46,
51 and 66. Of 380 profile / item pairs, 171 changed from #346.
Apart from signed zeros, step-dependent rates occurred only on
IDs 4 and 16. At 88=1 on ID 4, foreign tax above $0.06 starts to
crowd out Schedule R. A $1 increase gives 18.8% on foreign tax.
An extra dollar of care expense gives −1.71% instead of the
−7.31% before the crossover. The default smooths this boundary.
On ID 16 a $1 increase in item 46 switches the election, hitting
the 999% rate cap on both PR builds. With 51=3 the $1 of extra
tax gives 20 cents of Maine credit and a −20% rate.

The option comparison used 711 variations of the review cases and
other examples. It covered 49 (omissions including 9, 11, 12, 21,
34, 51, 64, 70, 79 and 211), 86, 89, 30, 51=1/2/3, 27 and 88.
Against #346, 324 changed numerically, including 267 Maine taxes,
243 rates and 34 federal liabilities. Against 90c2a25, 263 changed.
These counts compare builds. The 34 federal changes were 13 variants
of 97, eight of 16, eleven of 14 and forced itemization on 98 and
9776. The last two changed the state tax deduction. The respective
federal figures on main / #346 / revised were $1,590 / $1,581 /
$1,586.63 and $2,194.50 / $2,167.63 / $2,170.04. Option 30 skips
the rate calculation. Option 89 changes the meaning of the state
output. Neither mode is a test of the usual Maine wage slope.

The worksheet takes federal AGI as calculated. In the option probes
I treated positive `nonprop` as taxable alimony or fellowship income,
negative values as deductible adjustments, and `otherprop` as ordinary
passive income. The same ordinary rate applies to nonqualified
dividends and nonbusiness royalties on these profiles. For a taxable
state refund the federal AGI effect is the same, but Maine's separate
refund subtraction depends on classification. The CSV does not
separate that amount from other `nonprop` payments. One alternative
interpretation makes the rate farther from
law than main on the [2004 example below](#alternative-meaning-of-nonprop).
The five variants all improve on the #346 rate even under that reading.
In the 2021 example the five-year-old qualifies
under the under-18 definition of `dep17`. These tests do not infer
disability or a pension source from a wage field.

## Round 2 cases and snapshots

[me-schedule-r.csv](../../tests/cases/me-schedule-r.csv) adds 36
rows and [their expected output](../../tests/expected/me-schedule-r.csv).
The first 12 cover the 15 review checks above. Each row gives the
law amount and source in a comment. The remaining rows follow.

| IDs | Purpose and expected result |
|---|---|
| 76, 761 | 1976 Schedule R, $0 and $112.50 available. Federal CSV has no claim field. |
| 77, 86 | Pre-1984 and later law79 with Maine 1989, credits $22.50 and $75. |
| 89, 91 | 21% and 24% TMT. Maine tax $1.90 and $0.45. |
| 961, 962 | ID 96 at $0.001 and $0.005. Maine $9.70 at 4.2%. |
| 997, 9971 | 1997 Form 6251 Part IV, Maine $31. Rate on the first gain is 2% in 9971. |
| 9972, 9973 | Exhaust the remaining 1997 limit on a half-cent step. Rates 4% and 2.93%. |
| 999, 2000 | Same qualifying interest and $200 foreign tax. Rate zero in 1999, 8.5% in 2000. |
| 2001 | Mixed wages and gains. $247.50 allowed. Maine $0.50. |
| 2004 | Stepped care on ID 4. Maine $29.18 at 3.5%. |
| 2007 | Foreign credit precedes Schedule R in the worksheet. 20% rate. |
| 2012 | Form 6251 gain preference leaves $130 AMT. Maine $39. |
| 2013, 20121 | 2012 crossover at 3.5% and first qualified dividend at 2%. |
| 2021 | Refundable care permits $37.50 of Schedule R. Maine 1989 share $7.50. |
| 2024 | $25 federal cap. Maine 2012 share $5. |
| 9617 | Schedule SE income at a printed rate change, 57.15% on a dollar step. |
| 9776 | Joint phaseout, one spouse qualifies. Maine tax $163.09 at 6.225% before display. |

On ID 2000, [Form 1040 line 43](https://www.irs.gov/pub/irs-prior/i1040--2000.pdf#page=34)
and Schedule R give $330 available before and $130 after the
foreign tax step. Maine tax rises from zero to $43 − $26 = $17.

`tests/run.py:535–540` also checks error 16 on a 1976 state request
with option 79. I checked the internal slot separately by printing
it in a temporary diagnostic build. A single 66-year-old with $11,000
wages gave $0 in 1975 and $112.50 in 1976. In 1976 $13,000 gave zero
and $5,000 gave $206, capped by $276 tax less $70 general credit.
All four common blocks have 255 entries with `eldallow` at 227.

In round 2 only three existing expected fields changed. In
[me-standard-deduction.csv](../../tests/expected/me-standard-deduction.csv)
224 (1990) changed v32 from $21,908.71 to $21,908.70. Rows 225
(2011) and 226 (2012) changed v32 from $21,908.74 to $21,908.73.
Excluding the synthetic $0.001, $22,050 less the Schedule SE
deduction gives $21,908.7045 or $21,908.734052, respectively.
No tax, rate or federal field on those rows changed. I edited only
these three cells and saved the new file separately, without
`--update`.

### Original PR cases

The 22 cases in [me-elderly-allowed.csv](../../tests/cases/me-elderly-allowed.csv)
and [their expected output](../../tests/expected/me-elderly-allowed.csv)
are unchanged in this round. The table shows Maine tax / srate in
percent. Main is included to distinguish
the earlier deduction and refundability changes.

| ID | Purpose | Main | Start | Revised |
|---|---|---:|---:|---:|
| 1 | Issue gain, no federal tax | −60 / 1.5 | 5 / 3.5 | 65 / 2 |
| 2 | $269.80 federal limit below $270.15 tentative | −54.03 / 1.5 | 18.93 / 3.5 | 19 / 0 |
| 3 | $270.20 limit above $269.85 | −53.97 / 1.5 | 19.07 / 3.5 | 19.07 / 3.5 |
| 4 | Joint, wages, $120 of $150 fits | −30 / 1.5 | 32 / 3.5 | 38 / 0 |
| 5 | Same joint AGI in gains, none fits | −30 / 1.5 | 32 / 3.5 | 62 / 2 |
| 6 | Under-65 disability input limitation | 12 / 2 | 196.50 / 4.5 | 196.50 / 4.5 |
| 7 | 1989, state cap binds | −150 / 0 | 0 / 0 | 0 / 0 |
| 8 | 2015, zero-rate gains | −4.50 / 1.5 | 5.25 / 8 | 9.75 / 6.5 |
| 9 | 2016, repealed, sales credit retained | −89.90 / 7.3 | −88.40 / 5.8 | −88.40 / 5.8 |
| 10 | 1989, full $75 Maine share | −75 / 1.5 | 124.25 / 6 | 124.25 / 6 |
| 11 | Care consumes $34 of $97.50 first | −22.31 / 1.5 | 26.69 / 3.5 | 28.99 / 1 |
| 12 | Forced federal standard | −81.34 / 1.5 | 0 / 0 | 34.27 / 1 |
| 13 | Forced federal itemization | −81.34 / 1.5 | 0 / 0 | 0 / 0 |
| 14 | Automatic election, see federal change above | −81.34 / 1.5 | 0 / 0 | 0 / 0 |
| 15 | 1996, $67.50 federal limit | −142.50 / 1.5 | 0 / 0 | 4.50 / −1 |
| 16 | 2008, Maine income tax replaces sales tax for itemization | 16.52 / 3.5 | 188.32 / 6 | 199.24 / 4.5 |
| 17 | 2008, forced itemization, no credit on $17,085 gain | 27.48 / 3.5 | 207.10 / 6 | 213.33 / 4.5 |
| 18 | 2008, same election, gain near income cutoff | 38.43 / 3.5 | 225.88 / 6 | 227.41 / 4.5 |
| 19 | 2009, same gain as 18 | 38.43 / 3.5 | 207.38 / 6 | 208.91 / 4.5 |
| 21183 | Largest federal election effect, −300 → −267.52 | −81.34 / 1.5 | 0 / 0 | 0 / 0 |
| 21219 | Largest state tax change | −67.26 / 1.5 | 0.06 / 3.5 | 67.32 / 2 |
| 24722 | Largest state rate change | −10.92 / 1.5 | 0 / 0 | 4.68 / 6.5 |

ID 11 uses option 88 to take the stepped care percentage and option
51 to isolate the standard trial. [IRC §21, PL 107-16 §204](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=13),
[Form 2441](https://www.irs.gov/pub/irs-prior/f2441--2004.pdf)
and [2004 Schedule R lines 21–24](https://www.irs.gov/pub/irs-prior/f1040sr--2004.pdf#page=2)
leave $63.50. Maine gives $12.70 plus $7.31 under
[§5218(1)](https://legislature.maine.gov/statutes/36/title36sec5218.html).

## Round 2 checks (historical)

New routines `eldschr`, `fedpass` and `payroll` are in `tools/units.tsv`.
All added Fortran lines fit column 72. `git diff --check` was clean.

The normal build exposed a read of unset pension amounts on
24 Rhode Island rows (one federal EIC test, 12 rate tests and 11
separate-deduction tests). The zero-initialized build already matched
all 24 snapshots. At `src/40ri.for:213–224` I moved the subtraction of
`subt` and `subs` inside the existing 2017-and-later condition, where
both are assigned. [R.I. Gen. Laws §44-30-12(c)(9), 2017 Division of
Taxation guide p.21](https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-01/pub_2017-01_guide-to-tax-break-on-pension-income-10-03-17.pdf#page=21)
gives the January 1, 2017 start date. This addresses two entries in
[the unset-local list](../uninitialized-locals.md) without changing
any Rhode Island expected output. Repeating the comparison on the
final zero-initialized binary gave identical stdout and stderr to
the earlier comparison binary for all 46,878 returns and all 711
option probes.

```text
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh
built build/taxsim
python3 tests/run.py
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5568 unscored
Output matches tests/expected.
python3 tests/test_split.py
Ran 15 tests in 13.898s
OK
python3 tests/test_exchange.py
Ran 4 tests in 2.872s
OK
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh
No test case depends on an unset local variable.
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds
built build/bounds
python3 tests/run.py build/bounds
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5568 unscored
Output matches tests/expected.
```

The uninitialized check reproduced the existing Georgia and Oklahoma
convergence warnings on both builds. The seven warnings per build
were state 11 IDs 10, 11, 12, 14, 15, 35086 and state 37 ID 5546.
No difference in output was associated with them.

## Class-explained

**Default Maine sample.** No Maine tax or rate is farther from the
1989–2015 reference than #346. The three under-65 profiles are the
only ones with results farther than main. The legal interpretation
matters. If the wages are qualifying disability payments, the
following counts apply. For ordinary wages there are no cases farther
from main on these checks. The separate [childless EIC
errors](#childless-eic) still affect some amounts.
Both readings keep AGI and the deduction trial fixed.

| Election | Farther from main on tax | On rate | On both | Distinct returns | Farther than #346 |
|---|---:|---:|---:|---:|---:|
| Default | 681 | 481 | 472 | 690 | 0 |
| Standard | 681 | 481 | 472 | 690 | 0 |
| Itemized | 811 | 575 | 575 | 811 | 0 |

The [return list](#disability-returns) gives each CSV row and the
amounts on main, #346, this revision, the form and the substitution.
These are inherited from the stack. All 811 also agree with the
unmodified merge. Main's oversized standard deduction in
`src/20me.for:191–195` can conceal the missing credit.

**Issue body — disabled filers under age 65.** TAXSIM derives
`d(9)` solely from age at `src/taxsim.for:131–133`. There is no
indicator for permanent total disability before mandatory retirement
age and no separate amount of taxable disability benefits. For a
qualifying primary filer use [IRC §22(b)–(d)](https://www.law.cornell.edu/uscode/text/26/22)
and the [year's Schedule R](#federal-limit-by-tax-year). Start with
the lesser of eligible primary pay and $5,000. Reduce it by half
of AGI above $7,500 single or $10,000 joint, floor at zero, take
15% and apply the federal tax limit. For example, 8158 has $5,191
of AGI. [1989 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1989.pdf#page=2)
allows the federal tax on $91, enough to absorb $1.82 of Maine tax.
Substitute main's zero federal eligibility for the unavailable input.
This yields the revised $1.82 and 2% at exactly $5,191. The same
substitution, including on the one-cent endpoint, explains all
listed tax and rate differences. The credit should accept qualifying
benefits independently of age. See also [the 2012 example](#under-65-and-joint-with-one-qualified-spouse).

**Review and targeted returns.** The [15 checks](#independent-review)
contain four results farther than at least one baseline. IDs 97
and 15 have higher Maine tax error than #346. ID 16 has higher
federal tax error than both. ID 4 has a larger Maine rate error
than both. The eight examples below give the CSV rows and values.
Additional effects include the rate on 97 (−1.03% versus 0% on
#346 and by law) and the 2015 credit phaseout on 15 and 16 (9.5%
by law, 8% on #346, 6.5% and 11% here). All reproduced on the merge.

| Inherited cause | Sidestep or substitution and fixed amount | Revised / reference on that test |
|---|---|---|
| [#203](https://github.com/PolicyEngine/taxsim/issues/203), federal tax omits the credit | No override exists. Keep wages W and $6,000 mortgage interest on 97 and 971. Substitute only zero credit against federal net tax. With W = $9,000 or $9,050 the itemized Maine tax S solves S = .02(W − 8,100) − .03(W − 8,550 − S). The substituted standard trial costs $217.50 or $225. | The itemized trial wins in both. S = $4.50/.97 or $4/.97 gives $4.64 or $4.12 at −1.03%. Federal .15(W − 8,550 − S) gives $66.80 or $74.38, matching both revised returns. |
| [#287](https://github.com/PolicyEngine/taxsim/issues/287), property tax lost on the standard trial, addressed by [#269](https://github.com/PolicyEngine/taxsim/pull/269) | Add `opt1,opt1v` = `51,3` to 15 and 16. AGI stays $17,300 or $17,200 and the home tax stays $1,044 or $1,150. | Both give federal $0 and Maine $13.25 or −$49.25 at 9.5%. |
| [#165](https://github.com/PolicyEngine/taxsim/issues/165), federal care interpolation | Add `88,1` to 4 and 41. Both have $16,500 AGI before and after. | Both revised and form give $29.18 or $29.19 at 3.5%. |
| [#41](https://github.com/PolicyEngine/taxsim/issues/41), combined election | Fix 51=1 then 51=2 on 14 and 141 at the same $12,077 gain. The 17 grid switches are listed [above](#why-some-federal-columns-change). | Standard totals $34.27 and $33.27. Itemized totals $29.65 and $29.80 at the modeled sales tax. The winning election agrees with the combined comparison. |
| [#394](https://github.com/PolicyEngine/taxsim/issues/394), one eligible spouse | Force 51=2 on joint 98. AGI $16,500. No net-credit override. Substitute main's $75 federal credit for $262.50. | Federal main / #346 / revised / law $1,590 / $1,581 / $1,586.63 / $1,399.125. The substitution gives .15 × ($16,500 − $5,400 − $22.50) − $75 = $1,586.625. |
| #203 on joint 9776 | Force 51=2 at $18,930 AGI. Substitute zero for the $80.25 credit in net federal tax only. | Federal main / #346 / revised / law $2,194.50 / $2,167.63 / $2,170.04 / $2,089.79. The substitution gives .15 × ($18,930 − $4,300 − $163.0925) = $2,170.036125. |

**Federal itemization experiment.** For the 374 changed federal
payments against #346 with 51=2, all 374 are farther than #346 and
16 (2003) are also farther than main under the conditional credit
calculation. [Every input and comparison](#itemized-federal-returns)
is below. All 374 are the same as on the merge. Use the same exact
joint AGI, partner ages and itemized trial. Hold gross tax after
deducting the revised Maine tax and any federal EIC fixed. The
reference nets the lawful one-spouse amount against that gross tax.
The 2001 rate reduction is already reflected in gross tax for this
net comparison. Both credits together are capped by available tax.
There is no field for an override. Substituting zero through 1997
(260 rows, #203) or main's amount using the $7,500 threshold
(114 rows, #394) reproduces the revised federal net tax within
display precision. The Maine calculation uses $10,000 in both groups.
These are effects of forcing the election. There is no such
federal gap in the default comparison.

### Dependent deduction and federal payroll precision

**Issue body.** The ordinary federal payroll pass reads rates
initialized as single-precision constants at `src/blkfica.for:56–77`.
At `src/sstax.for:99–110` the exact rates are used only on the
private Maine Schedule R pass. The age-40 dependent has no such
pass. Main's slight error in the SE deduction can move the displayed
rate or taxable income across a rounding boundary. For example
the 2012 rate on 38176 is 1.73500574% with the statutory rates
and 1.73499606% with main's constants. Fixing those constants for
all filers would change the ordinary federal calculation.

Two results in bold are farther than #346. The table also lists
every other residual difference from the 43,200 checks. Main gives
zero on every field listed. The merge gives the #346 value.
Each year links to its Schedule SE. The 2011–12 reference follows
[PL 111-312 §601(b)](https://www.govinfo.gov/content/pkg/PLAW-111publ312/pdf/PLAW-111publ312.pdf#page=15)
as [extended](https://www.govinfo.gov/content/pkg/PLAW-112publ96/pdf/PLAW-112publ96.pdf#page=13).
It applies 59.6% to the OASDI part and 50% to Medicare. The printed
57.51% combined factor is approximate.

```csv
taxsimid,year,state,mstat,page,pwages,psemp,intrec,idtl,mtr,opt1,opt1v,opt2,opt2v
11002,1995,20,8,40,0,4196.47,3000,2,17,52,0.005,51,1
12602,1996,20,8,40,0,4304.07,3000,2,17,52,0.005,51,1
15802,1998,20,8,40,0,4304.07,3000,2,17,52,0.005,51,1
17402,1999,20,8,40,0,4357.87,3000,2,17,52,0.005,51,1
25280,2004,20,8,40,0,4949.37,3000,2,17,52,1,51,1
33493,2009,20,8,40,0,5810.73,3000,2,17,52,0.001,51,1
35093,2010,20,8,40,0,5810.73,3000,2,17,52,0.001,51,1
35801,2011,20,8,40,0,699.4,3000,2,17,52,0.001,51,1
37401,2012,20,8,40,0,699.4,3000,2,17,52,0.001,51,1
38176,2012,20,8,40,0,6079.34,3000,2,17,52,1,51,1
39002,2013,20,8,40,0,699.41,6000,2,17,52,0.005,51,1
39748,2013,20,8,40,0,6186.97,6000,2,17,52,1,51,1
40602,2014,20,8,40,0,699.41,6000,2,17,52,0.005,51,1
41260,2014,20,8,40,0,6294.35,6000,2,17,52,1,51,1
42124,2015,20,8,40,0,753.01,6000,2,17,52,1,51,1
42999,2015,20,8,40,0,6402.3,6000,2,17,52,0.01,51,1
```

For 33493 and 35093 the next three IDs repeat each at .005, .01
and 1. For every sidestep replace profit P with wages fP, set
`psemp=0`, `mtr=85` and multiply the step by f. Net earnings and
AGI (net earnings plus interest) are identical at both endpoints.
Here f = .929367026 in 2011–12 and .92935225 otherwise. The wage
reference divides the original tax change by the wage step. The
two farther cases run as follows.

```csv
taxsimid,year,state,mstat,page,pwages,psemp,intrec,idtl,mtr,opt1,opt1v,opt2,opt2v
38176,2012,20,8,40,5649.93813584284,0,3000,2,85,52,0.929367026,51,1
42124,2015,20,8,40,699.8115377725,0,6000,2,85,52,0.92935225,51,1
```

| ID | Year | #346 | Revised | Law | Wage sidestep revised / law |
|---|---|---:|---:|---:|---:|
| 11002 | [1995](https://www.irs.gov/pub/irs-prior/f1040sse--1995.pdf) | 2 | 1.40 | 1.3933275 | 1.50 / 1.499246 |
| 12602 | [1996](https://www.irs.gov/pub/irs-prior/f1040sse--1996.pdf) | 2 | .72 | .7141675 | .77 / .768457 |
| 15802 | [1998](https://www.irs.gov/pub/irs-prior/f1040sse--1998.pdf) | 2 | .72 | .7141675 | .77 / .768457 |
| 17402 | [1999](https://www.irs.gov/pub/irs-prior/f1040sse--1999.pdf) | 2 | .38 | .3745875 | .40 / .403063 |
| 25280 | [2004](https://www.irs.gov/pub/irs-prior/f1040sse--2004.pdf) | 1.28 | 1.28 | 1.274995665 | 1.37 / 1.371919 |
| 33493–96 v36 | [2009](https://www.irs.gov/pub/irs-prior/f1040sse--2009.pdf) | 2700.22 | 2700.22 | 2700.2149996425 | 2700.21 / 2700.2149996425 |
| 35093–96 v36 | [2010](https://www.irs.gov/pub/irs-prior/f1040sse--2010.pdf) | 2700.22 | 2700.22 | 2700.2149996425 | 2700.21 / 2700.2149996425 |
| 35801 | [2011](https://www.irs.gov/pub/irs-prior/f1040sse--2011.pdf) | 0 | 1.41 | 1.4040312 | 1.51 / 1.510739 |
| 37401 | [2012](https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf) | 0 | 1.41 | 1.4040312 | 1.51 / 1.510739 |
| **38176** | [2012](https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf) | 1.74 | 1.73 | 1.73500574 | 1.87 / 1.866868 |
| 39002 | [2013](https://www.irs.gov/pub/irs-prior/f1040sse--2013.pdf) | 0 | 2.26 | 2.265676 | 2.44 / 2.437909 |
| 39748 | [2013](https://www.irs.gov/pub/irs-prior/f1040sse--2013.pdf) | 5.20 | 5.23 | 5.224976 | 5.62 / 5.622169 |
| 40602 | [2014](https://www.irs.gov/pub/irs-prior/f1040sse--2014.pdf) | 0 | 2.26 | 2.265676 | 2.44 / 2.437909 |
| 41260 | [2014](https://www.irs.gov/pub/irs-prior/f1040sse--2014.pdf) | 3.90 | 3.89 | 3.884966 | 4.18 / 4.180294 |
| **42124** | [2015](https://www.irs.gov/pub/irs-prior/f1040sse--2015.pdf) | 1.23 | 1.22 | 1.22500448 | 1.32 / 1.318127 |
| 42999 | [2015](https://www.irs.gov/pub/irs-prior/f1040sse--2015.pdf) | 0 | .79 | .782403 | .84 / .841880 |

## Unexplained

None in the review, disputed steps, option probes or sample comparisons.

## Inherited, not changed

### Federal qualified dividends under option 49

The [2012 Form 1040 qualified-dividend worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2012.pdf#page=41)
has zero qualified dividends when the entire dividend is omitted.
The ordinary federal pass zeros `d(12)` but still uses `d(176)`
at `src/tax01.for:520–530`. This reduces regular tax by $1 on the
$10 below. The Maine worksheet now uses both omitted inputs.
The ordinary federal calculation is unchanged.

```csv
taxsimid,year,state,mstat,page,pwages,dividends,mtr,idtl,opt1,opt1v,opt2,opt2v
20127,2012,20,1,66,13000,10,12,2,52,0.001,49,12
20128,2012,20,1,66,13900,10,12,2,52,0.001,49,12
20129,2012,20,1,66,15000,10,12,2,52,0.001,49,12
```

| ID | All builds v28 / fiitax | Should be | Maine merge tax / rate | Revised and law |
|---|---:|---:|---:|---:|
| 20127 | 179 / 0 | 180 / 0 | 19.20 / 2% | 19 / 0% |
| 20128 | 269 / 0 | 270 / 0 | 19.20 / 2% | 19 / 0% |
| 20129 | 379 / 191.50 | 380 / 192.50 | 57.50 / 0% | 57.50 / 0% |

### Childless EIC

[IRC §32, PL 103-66 §13131](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=122)
sets the childless phaseout slope at 7.65% from 1994. The annual
threshold errors in [#255](https://github.com/PolicyEngine/taxsim/issues/255)
also matter for the disability substitution. The table gives the
affected primary-wage IDs, spaced 12 apart. All are age 62. The
other affected under-65 profiles have no state tax left to reduce
at these incomes or no federal EIC.

| Year and source | IDs | Main start | Legal start | Effect on the disability comparison |
|---|---|---:|---:|---|
| [2000](https://www.irs.gov/pub/irs-drop/rp-99-42.pdf#page=7) | 15706–15742 | 5,800 | 5,770 | Maine caps the combined credits. |
| [2002](https://www.irs.gov/pub/irs-drop/rp-01-59.pdf#page=7) | 17062–17110 | 6,050 | 6,150 | Three default or standard amounts change. |
| [2005](https://www.irs.gov/pub/irs-drop/rp-04-71.pdf#page=7) | 19090–19162 | 6,550 | 6,530 | Six default or standard amounts change. |
| [2012](https://www.irs.gov/pub/irs-drop/rp-11-52.pdf#page=11) | 23830–23950 | 7,750 | 7,770 | Eleven default or standard and five forced itemized amounts change. |

The [return list](#disability-returns) marks the 20 default and five
itemized calculations whose form amount changes with an asterisk.
For all 27 IDs above substitute both main's ineligibility for Schedule R
and its childless EIC, with AGI unchanged. Neither amount is an
independent input. Substituting both matters even when the corrected
Schedule R amount alone could exhaust Maine tax. This does not change
which IDs are farther from the form. With disability pay, ID 17086
now has a zero reference tax and rate. Using main's EIC alone would
give $0.07 at 0.3825%.

The dividend control isolates [2012 Maine Schedule A, line 6](https://www.maine.gov/future/sites/maine.gov.revenue/files/inline-files/12_1040MEBook_downloadable.pdf#page=13).
At age 40 the $475 maximum is reduced by 7.65% of $13,000 − $7,770.
Maine takes 5% of that federal EIC. Both thresholds leave the same
rate of 2% + 0.05 × 7.65%.

```csv
taxsimid,year,state,mstat,page,pwages,idtl,mtr,opt1,opt1v
20121,2012,20,1,40,13000,2,12,52,0.001
```

| Measure | Now | Continuous law |
|---|---:|---:|
| Federal EIC, also on main | 73.37 | 74.905 |
| Maine tax on #346, merge and revised | 80.33 | 80.25475 |
| Maine rate on #346, merge and revised | 2.38% | 2.3825% |

### 2016 sales tax fairness credit

Under [§5213-A, 2016 credit table](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=16),
the credit drops by $10 per started $500 above $20,000 for a single
filer. The default interpolates at `src/00util.for:50–60`. The 12
affected returns have identical Maine results on all builds. Option
88=1 gives the table value on all four at the same income. The
following is one example. In the grid, the other IDs are 26812,
26824, 26836, 26848, 26860, 26869–26872, 26878 and 26879.

```csv
taxsimid,year,state,mstat,page,pwages,ltcg,gssi,idtl,opt1,opt1v
26800,2016,20,1,74,9168,9169,1800,2,0,0
26800,2016,20,1,74,9168,9169,1800,2,88,1
```

| Credit income | Credit now / law | Maine tax now / law | Rate now / law |
|---:|---:|---:|---:|
| $20,137 | 97.26 / 90 | −31.31 / −24.05 | 7.8% / 5.8% |

### Four interactions with the credit limit

This table counts interactions with #395 alone. The broader
main comparison also includes the disability profiles. The examples
overlap the review and grid. Count the homeowner election change once,
under property tax.

| Class | Defaults out of 32,928 | Review inputs | Eight examples | Farther from floor by output |
|---|---:|---:|---:|---|
| #203 with state deduction feedback | 0 | 1 | 2 | Maine net tax, 1 review / 2 examples. Federal error shrinks. |
| 2015 property tax lost | 0 | 2 | 2 | Maine tax for 15, federal tax for 16. Both combined totals worsen. |
| Smoothed care | 0 | 1 | 2 | Maine rate, 1 review / 2 examples. Tax moves closer. |
| Combined election | 17 | 1 | 2 | Seven higher federal liabilities in the grid, one in review, two in examples. Zero worse under the combined election rule. |
| Unexplained | 0 | 0 | 0 | None |

The #203 count here requires a changed federal result from the
deduction loop. The missing credit itself occurs more widely.
The grid includes no property tax or care. All 1989–2015 default
Maine taxes, credits, taxes before credits and rates met the display
tolerance with disability eligibility held at zero and the reported
federal EIC used as the input. A higher federal payment on the winning trial
can coexist with lower combined tax than on the revised standard
trial.

The examples below include the review inputs and one additional example
each for #203, care and the election. Amounts in each cell are
**federal / Maine** except the two care rows, which show **Maine tax /
Maine wage rate**. The election rows assume the sales tax amounts used
by the calculator. The [optional table](#sales-tax-estimate-on-the-2004-itemized-trial)
would give a slightly different federal figure.

```csv
taxsimid,year,state,mstat,page,pwages,ltcg,mortgage,proptax,depx,age1,childcare,idtl
97,1996,20,1,66,9000,0,6000,0,0,0,0,2
971,1996,20,1,66,9050,0,6000,0,0,0,0,2
15,2015,20,1,66,10000,7300,0,1044,0,0,0,2
16,2015,20,1,66,6200,11000,0,1150,0,0,0,2
4,2004,20,1,66,13500,3000,0,0,1,5,66,2
41,2004,20,1,66,13500,3000,0,0,1,5,65.80,2
14,2004,20,1,69,0,12077,0,0,0,0,0,2
141,2005,20,1,69,0,12077,0,0,0,0,0,2
```

| ID | Main | #346 | Revised | Law |
|---|---:|---:|---:|---:|
| 97 | 67.50 / −127.50 | 67.50 / 0 | 66.80 / 4.64 | 0 / 0 |
| 971 | 75 / −126.75 | 75 / 0 | 74.38 / 4.12 | 0 / 0 |
| 15 | 0 / −3 | 0 / 13.25 | 0 / 16.25 | 0 / 13.25 |
| 16 | 0 / −4.50 | 0 / 5.25 | 62.92 / −53.75 | 0 / −49.25 |
| 4 | −19.86 / 1.51% | 29.14 / 3.51% | 29.16 / 1% | 29.18 / 3.5% |
| 41 | −19.85 / 1.51% | 29.15 / 3.51% | 29.16 / 1% | 29.19 / 3.5% |
| 14 | 0 / −81.34 | 0 / 0 | 29.65 / 0 | 29.65 / 0 |
| 141 | 0 / −81.34 | 0 / 0 | 29.80 / 0 | 29.80 / 0 |

**#203 and feedback.** IDs 97 and 971 itemize throughout. The Maine
deduction added to $6,000 is $4.64 or $4.12, cutting federal liability
by $0.70 or $0.62. The [1996 standard deduction](https://www.irs.gov/pub/irs-prior/i1040--1996.pdf#page=21)
leaves $217.50 or $225 tax, fully covered under Schedule R. The Maine
share covers $38 or $39. Option 51=1 restores Maine tax of zero on both
and eliminates the federal difference between builds. It cannot correct
the omitted federal credit. The combined result therefore remains wrong.

**Homeowners.** The standard trial clears property tax at
`src/tcalc.for:39`. In this checkout `src/20me.for` takes the property
base from `d(51)` and rent. There is no restoration for 2016 in this
routine either. For full-year residents paying tax on their principal
home, [2015 Schedule PTFC](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/15_1040_sched%20ptfc_download.pdf#page=2)
gives half the excess over 6% of income. The missing refunds are $3
and $59. With zero taxable ordinary income, the gains generate no
federal tax on the standard trial. The [2015 Maine schedule](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/1040_rate_sched_2015.pdf)
gives $16.25 and $9.75 before credits. ID 16 instead elects federal
itemization. Option **51=3** retains property tax and produces the
correct $13.25 and −$49.25, both with federal tax zero. Simply changing
the year does not reliably isolate this problem.

**Care.** [IRC §21, PL 107-16 §204](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=13)
and [2004 Form 2441](https://www.irs.gov/pub/irs-prior/f2441--2004.pdf)
give 34% of expenses. Each return has $97.50 before credits. Deduct
$22.44 or $22.372, leaving enough for $75 of elderly credit. The
[Maine care credit](https://legislature.maine.gov/statutes/36/title36sec5218.html)
is 21.5% of care. The smoothed 34.25% at `src/law87.for:1497–1519`
makes the limit bind. Option **88=1** produces both law amounts and rates.

**Election.** The standard trials for 14 and 141 give $0 federal
and $34.27 or $33.27 Maine tax. Both itemized trials cost less in total.
Forcing either election removes the federal difference between these
builds. Relative to #346 the default Maine tax stays at zero on both.

### Federal omission, 1987–97

At `src/law87.for:1780–1796,1836–1846,2133–2145`, only 1998 and later
populate `oldcr`. In earlier years the limit calculation subtracts
`elder` from available tax, but net federal tax omits the reduction.
Updating the credit total after computing `taxaft` cannot change that.
I preserved the federal calculation. In those years 227 records
the amount **available under the limit**, which
differs from the zero actually deducted. Storing zero here would
incorrectly remove the $75 Maine credit in the first example.

```csv
taxsimid,year,state,mstat,page,pwages,idtl
10,1989,20,1,66,12500,2
15,1996,20,1,66,8000,2
```

| ID | fiitax now, all four builds | Should be | Missing credit |
|---|---:|---:|---:|
| 10 | 997.50 | 622.50 | 375 |
| 15 | 67.50 | 0 | 67.50 |

These follow [IRC §§22](https://www.law.cornell.edu/uscode/text/26/22)
and [26](https://www.law.cornell.edu/uscode/text/26/26) and the
[1989](https://www.irs.gov/pub/irs-prior/f1040sr--1989.pdf#page=2)
and [1996](https://www.irs.gov/pub/irs-prior/f1040sr--1996.pdf#page=2)
Schedules R, using continuous rates throughout.

### Under 65 and joint with one qualified spouse

```csv
taxsimid,year,state,mstat,page,sage,pwages,idtl
6,2012,20,1,62,0,16000,2
98,1998,20,2,67,60,16500,2
```

| ID | Quantity | Now | Should be |
|---|---|---:|---:|
| 6 | Federal credit / fiitax | 0 / 625 | 112.50 / 512.50 |
| 6 | Maine elderly credit / siitax | 0 / 196.50 | 22.50 / 174 |
| 98 | Federal credit / fiitax | 75 / 397.50 | 262.50 / 210 |
| 98 | Maine elderly credit / siitax | 52.50 / 22.50 | 52.50 / 22.50 |

Federal figures agree on all four builds. Main gives $12 and −$15
of Maine tax, respectively. For ID 98, #346 and 90c2a25 both give
$15 of Maine credit and $60 of tax. The revision fixes Maine alone.

For ID 6 assume permanent total disability and taxable employer disability
payments before mandatory retirement age, reported as wages under
[IRC §22(b),(c)](https://www.law.cornell.edu/uscode/text/26/22) and the
[2012 instructions](https://www.irs.gov/pub/irs-prior/i1040sr--2012.pdf).
The $5,000 initial amount falls by half of $8,500. No CSV field supplies
the disability test. `src/taxsim.for:131–133` counts only ages 65 and up
in `d(9)`, the gate at `law87.for:1545`. Ordinary wages alone do not
establish entitlement.

For ID 98, [IRC §22(d)](https://www.law.cornell.edu/uscode/text/26/22)
and [Schedule R, box 7 and line 15](https://www.irs.gov/pub/irs-prior/f1040sr--1998.pdf#page=2)
use a $10,000 threshold for any joint return. `law87.for:1548–1550`
uses the single $7,500 threshold when just one spouse qualifies.
The Maine calculation in `eldschr` uses the joint threshold.

### Alternative meaning of nonprop

**Issue body — Maine taxable state refund.** The CSV combines
several types of income in `nonprop`. Supply a separate field for
a federally taxable state refund so Maine can exclude just that
amount. The refund comparisons below are class-explained.
For the sidestep on each row rename `nonprop` to `pensions` and
assume a qualifying taxable retirement plan payment. [PL 2003
c.391 §5](https://www.legislature.maine.gov/ros/LOM/LOM121st/8Pub351-400/Pub351-400-40.htm)
permits the full $500 subtraction in 2004. Federal AGI stays $13,700.
Legal Maine AGI stays $13,200. The default sidestep gives the law's
$40.50 and 1% on the revised build. The primary interpretation is
ordinary taxable income.

[36 M.R.S. §5122(2)(F), PL 1989 c.880 §G-3](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c880.pdf#page=14),
[effective April 20, 1990](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c880.pdf#page=17),
removes a taxable state income tax refund from Maine income. The
following five option probes and the unmodified input (ID 20040)
give the same results. For alimony and ordinary taxable fellowship
income the [2004 schedule](me-rates.md#19932012) taxes $4,800 at
$107.25. [Schedule D](https://www.irs.gov/pub/irs-prior/f1040sd--2004.pdf#page=2)
gives $227.50 tax on $4,550 taxable gain. The $45.50 Maine credit
grows by one cent per dollar. If the $500 is a refund, Maine taxable
income should be $4,300, below the $4,350 threshold, so tax before
credits would be $86. TAXSIM reads `nonprop` as `d(21)`. Maine's
subtraction at `src/20me.for:106` uses `d(22)`.

```csv
taxsimid,year,state,mstat,page,pwages,ltcg,nonprop,idtl,opt1,opt1v
20040,2004,20,1,66,8000,5200,500,2,0,0
499,2004,20,1,66,8000,5200,500,2,49,79
531,2004,20,1,66,8000,5200,500,2,49,211
563,2004,20,1,66,8000,5200,500,2,86,1
659,2004,20,1,66,8000,5200,500,2,51,3
691,2004,20,1,66,8000,5200,500,2,27,1
```

| All six | Main | #346 | 90c2a25 | Revised | Ordinary income law | Refund law |
|---|---:|---:|---:|---:|---:|---:|
| Maine tax | −57 | 50.25 | 61.75 | 61.75 | 61.75 | 40.50 |
| Maine rate | 1.5% | 6% | 3.5% | 3.5% | 3.5% | 1% |

The alternate refund reading puts the revised rate farther from
law than main. The liability is closer than main but farther than
#346 under that reading. The same dollar comparison applies with
30=1 (replace the last two fields by 30,1 for ID 627), which
suppresses the marginal rate. None of these seven outputs changed
relative to 90c2a25.

Round 3 tested 20040 with each of the 24 options above. Replace
the last two fields by the indicated pair. These are all other
variants farther on either output under the refund interpretation.
The last column is the revised pension sidestep, which matches
the refund calculation in each case.

| Option | Main tax / rate | #346 | Revised | Refund law and sidestep |
|---|---:|---:|---:|---:|
| 49 with 12, 17, 34, 51, 64, 68, 85, 91 or 176, plus 88=1 or 51=1 | −57 / 1.5% | 50.25 / 6% | 61.75 / 3.5% | 40.50 / 1% |
| 49=20 | −57 / 1.5% | 50.25 / 6% | 61.75 / 3.5% | 40.50 / 1% |
| 49=9 | 0 / 0% | 107.25 / 4.5% | 107.25 / 4.5% | 86 / 2% |
| 51=2 | −57 / 1.5% | 50.25 / 6% | 50.25 / 6% | 29 / 3.5% |

For 49=20 remove that option too, since it would omit the pension
and change AGI. For 49=9 hold the zero age count for the credit
fixed. For 51=2 the tentative $285 fits, so Maine takes $57 from
$86 and its phaseout adds 1.5 points to the 2% rate. In those
last two cases only the rate is farther than main. Options 49=11,
21 or 70 and 89=1 add no case farther from either baseline.
The calculation cannot identify a refund from the amount alone.
The 1990, 2011 and 2012 snapshots use
`nonprop=50` as unearned income taxable in Maine. The CSV field
cannot express a separate $50 refund subtraction.

### Sales tax estimate on the 2004 itemized trial

```csv
taxsimid,year,state,mstat,page,ltcg,idtl,opt1,opt1v
13,2004,20,1,69,12077,2,51,2
```

| Output | Now, all four builds | With IRS optional table |
|---|---:|---:|
| Itemized deduction v17 | 249.41 | 264 |
| fiitax | 29.65 | 28.93 |

[IRC §164(b)(5), PL 108-357 §501](https://www.govinfo.gov/content/pkg/PLAW-108publ357/pdf/PLAW-108publ357.pdf#page=104)
permits actual sales tax or the optional table. `src/saletx.for:230–235`
estimates sales tax. The [2004 IRS table](https://www.irs.gov/pub/irs-prior/p600--2004.pdf#page=4)
gives $264 for one exemption in Maine below $20,000. Using that amount
with TAXSIM's continuous rates still favors itemization.

### Early Maine returns

```csv
taxsimid,year,state,mstat,page,pwages,idtl
86,1986,20,1,66,0,2
87,1987,20,1,66,9200,2
88,1988,20,1,66,6000,2
```

| Year | Maine tax / srate now (all four builds) | Tax with only the new base | Tax / srate should be |
|---|---:|---:|---:|
| 1986 | −150 / 0 | 0 | 0 / 0 |
| 1987 | 0 / 6.8 | 18.60 | 0 / 0 |
| 1988 | −30 / 4 | 111 | 0 / 0 |

The pre-1989 code refunds the credit even with no tax.
In 1987 the [extra age exemption, PL 1987 c.504 §§11–12,15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=5)
is missing. Maine computes $142.50 before the $18 exemption credit
and $124.50 tentative-based credit. Taking 20% of the model's $529.50
federal tax gives $105.90. With both $1,000 exemptions and the
[$1,700 deduction](https://lldc.mainelegislature.org/Open/Laws/1985/1985_PL_c535.pdf#page=8)
the Maine base is $5,500, leaving at most $84 after exemption credits
under the [1987 brackets](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c430.pdf#page=4).

The same 1987 row exposes a separate federal issue. Under
[PL 99-514 §§101–103](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=16)
the special 1987 reduction of the basic standard deduction excluded
taxpayers eligible for the age addition. The $3,750 deduction and
$1,900 exemption leave $3,550 taxable and $460.50 in schedule tax.
The $92.10 Maine share covers the remaining $84.

| 1987 federal field | Now, all four builds | Should be |
|---|---:|---:|
| Standard deduction v13 | 3,290 | 3,750 |
| Taxable income v18 | 4,010 | 3,550 |
| Tax before credits v28 | 529.50 | 460.50 |
| fiitax | 529.50 | 0 |

In 1988 the code omits two credits at `20me.for:473–504,511–515`.
[PL 1987 c.819 §§2,6](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c819.pdf#page=5)
and [c.892 §2](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c892.pdf#page=4)
give $120 less $60 standard and two $55 exemption credits, floored at
zero. The model would allow only $9 against its full $120.

## Disability returns

<details>
<summary>Disability comparisons by return, with runnable CSV</summary>

Each comment gives the election (D for default and standard, I for
forced itemization), fields farther from main (T for tax, R for rate),
then three tax/rate pairs in dollars and percent. The first is main.
The second is #346, this revision **and** the reference substituting
the unavailable credit with zero. The third is the reference with
qualifying disability pay. An omitted election has no such gap.
The CSV runs the default. Set the last two fields to `51,1` or `51,2`
to run the standard or itemized trial. The substituted reference uses
the same row at exactly pwages + ltcg of AGI for both incomes and
adds one cent of wages for the second endpoint.

```csv
taxsimid,year,state,mstat,page,sage,pwages,ltcg,idtl,opt1,opt1v
# D TR 0/0 1.82/2 0/0 | I TR 0/0 1.82/2 0/0
8158,1989,20,1,62,0,5191,0,2,0,0
# D TR 0/0 1.82/2 0/0 | I TR 0/0 1.82/2 0/0
8159,1989,20,1,64,0,2595,2596,2,0,0
# D TR 0/0 8.08/2 0/0 | I TR 0/0 8.08/2 0/0
8170,1989,20,1,62,0,5504,0,2,0,0
# D TR 0/0 8.08/2 0/0 | I TR 0/0 8.08/2 0/0
8171,1989,20,1,64,0,2752,2752,2,0,0
# D TR 0/0 4.96/2 0/0 | I TR 0/0 4.96/2 0/0
8172,1989,20,2,60,61,9448,0,2,0,0
# D TR 0/0 14.34/2 0/0 | I TR 0/0 14.34/2 0/0
8182,1989,20,1,62,0,5817,0,2,0,0
# D TR 0/0 14.34/2 0/0 | I TR 0/0 14.34/2 0/0
8183,1989,20,1,64,0,2908,2909,2,0,0
# D TR 0/0 13.58/2 0/0 | I TR 0/0 13.58/2 0/0
8184,1989,20,2,60,61,9879,0,2,0,0
# D TR 0/0 20.6/2 0/0 | I TR 0/0 20.6/2 0/0
8194,1989,20,1,62,0,6130,0,2,0,0
# D TR 0/0 20.6/2 0/0 | I TR 0/0 20.6/2 0/0
8195,1989,20,1,64,0,3065,3065,2,0,0
# D TR 0/0 22.2/2 0/0 | I TR 0/0 22.2/2 0/0
8196,1989,20,2,60,61,10310,0,2,0,0
# D TR 0/0 26.86/2 0/0 | I TR 0/0 26.86/2 0/0
8206,1989,20,1,62,0,6443,0,2,0,0
# D TR 0/0 26.86/2 0/0 | I TR 0/0 26.86/2 0/0
8207,1989,20,1,64,0,3221,3222,2,0,0
# D TR 0/0 30.82/2 0/0 | I TR 0/0 30.82/2 0/0
8208,1989,20,2,60,61,10741,0,2,0,0
# D TR 0/0 33.12/2 0/0 | I TR 0/0 33.12/2 0/0
8218,1989,20,1,62,0,6756,0,2,0,0
# D TR 0/0 33.12/2 0/0 | I TR 0/0 33.12/2 0/0
8219,1989,20,1,64,0,3378,3378,2,0,0
# D TR 0/0 39.44/2 0/0 | I TR 0/0 39.44/2 0/0
8220,1989,20,2,60,61,11172,0,2,0,0
# D TR 0/0 39.38/2 0/0 | I TR 0/0 39.38/2 0/0
8230,1989,20,1,62,0,7069,0,2,0,0
# D TR 0/0 39.38/2 0/0 | I TR 0/0 39.38/2 0/0
8231,1989,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 48.06/2 0/0 | I TR 0/0 48.06/2 0/0
8232,1989,20,2,60,61,11603,0,2,0,0
# D TR 0/0 45.64/2 0/0 | I TR 0/0 45.64/2 0/0
8242,1989,20,1,62,0,7382,0,2,0,0
# D TR 0/0 45.64/2 0/0 | I TR 0/0 45.64/2 0/0
8243,1989,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 56.68/2 0/0 | I TR 0/0 56.68/2 0/0
8244,1989,20,2,60,61,12034,0,2,0,0
# D TR 0/0 51.9/2 0/0 | I TR 0/0 51.9/2 0/0
8254,1989,20,1,62,0,7695,0,2,0,0
# D TR 0/0 51.9/2 0/0 | I TR 0/0 51.9/2 0/0
8255,1989,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 65.3/2 0/0 | I TR 0/0 65.3/2 0/0
8256,1989,20,2,60,61,12465,0,2,0,0
# D TR 0/0 58.16/2 0/0 | I TR 0/0 58.16/2 0/0
8266,1989,20,1,62,0,8008,0,2,0,0
# D TR 0/0 58.16/2 0/0 | I TR 0/0 58.16/2 0/0
8267,1989,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 73.92/2 0/0 | I TR 0/0 73.92/2 0/0
8268,1989,20,2,60,61,12896,0,2,0,0
# D TR 0/0 64.42/2 0/0 | I TR 0/0 64.42/2 0/0
8278,1989,20,1,62,0,8321,0,2,0,0
# D TR 0/0 64.42/2 0/0 | I TR 0/0 64.42/2 0/0
8279,1989,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 82.54/2 0/0 | I TR 0/0 82.54/2 0/0
8280,1989,20,2,60,61,13327,0,2,0,0
# D TR 0/0 70.68/2 0/0 | I TR 0/0 70.68/2 0/0
8290,1989,20,1,62,0,8634,0,2,0,0
# D TR 0/0 70.68/2 0/0 | I TR 0/0 70.68/2 0/0
8291,1989,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 91.16/2 0/0 | I TR 0/0 91.16/2 0/0
8292,1989,20,2,60,61,13758,0,2,0,0
# D TR 0/0 76.94/2 0/0 | I TR 0/0 76.94/2 0/0
8302,1989,20,1,62,0,8947,0,2,0,0
# D TR 0/0 76.94/2 0/0 | I TR 0/0 76.94/2 0/0
8303,1989,20,1,64,0,4473,4474,2,0,0
# D T 0/0 99.78/2 12.615/3.5 | I T 0/0 99.78/2 12.615/3.5
8304,1989,20,2,60,61,14189,0,2,0,0
# D TR 0/0 87.2/4.5 0/0 | I TR 0/0 87.2/4.5 0/0
8314,1989,20,1,62,0,9260,0,2,0,0
# D TR 0/0 87.2/4.5 0/0 | I TR 0/0 87.2/4.5 0/0
8315,1989,20,1,64,0,4630,4630,2,0,0
# D T 0/0 108.4/2 27.7/3.5 | I T 0/0 108.4/2 27.7/3.5
8316,1989,20,2,60,61,14620,0,2,0,0
# D TR 0/0 101.29/4.5 0/0 | I TR 0/0 101.29/4.5 0/0
8326,1989,20,1,62,0,9573,0,2,0,0
# D TR 0/0 101.29/4.5 0/0 | I TR 0/0 101.29/4.5 0/0
8327,1989,20,1,64,0,4786,4787,2,0,0
# D T 0/0 117.02/2 42.785/3.5 | I T 0/0 117.02/2 42.785/3.5
8328,1989,20,2,60,61,15051,0,2,0,0
# D T 0/0 115.37/4.5 1.16/6 | I T 0/0 115.37/4.5 1.16/6
8338,1989,20,1,62,0,9886,0,2,0,0
# D T 0/0 115.37/4.5 2.87/3 | I T 0/0 115.37/4.5 2.87/3
8339,1989,20,1,64,0,4943,4943,2,0,0
# D T 0/0 125.64/2 57.87/3.5 | I T 0/0 125.64/2 57.87/3.5
8340,1989,20,2,60,61,15482,0,2,0,0
# D T 0/0 129.46/4.5 19.94/6 | I T 0/0 129.46/4.5 19.94/6
8350,1989,20,1,62,0,10199,0,2,0,0
# D T 0/0 129.46/4.5 19.94/6 | I T 0/0 129.46/4.5 19.94/6
8351,1989,20,1,64,0,5099,5100,2,0,0
# D T 0/0 143.54/4.5 38.72/6 | I T 0/0 143.54/4.5 38.72/6
8362,1989,20,1,62,0,10512,0,2,0,0
# D T 0/0 143.54/4.5 38.72/6 | I T 0/0 143.54/4.5 38.72/6
8363,1989,20,1,64,0,5256,5256,2,0,0
# D T 0/0 157.63/4.5 57.5/6 | I T 0/0 157.63/4.5 57.5/6
8374,1989,20,1,62,0,10825,0,2,0,0
# D T 0/0 157.63/4.5 57.5/6 | I T 0/0 157.63/4.5 57.5/6
8375,1989,20,1,64,0,5412,5413,2,0,0
# D T 0/0 171.71/4.5 76.28/6 | I T 0/0 171.71/4.5 76.28/6
8386,1989,20,1,62,0,11138,0,2,0,0
# D T 0/0 171.71/4.5 76.28/6 | I T 0/0 171.71/4.5 76.28/6
8387,1989,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 4.08/2 0/0 | I TR 0/0 4.08/2 0/0
8842,1990,20,1,62,0,5504,0,2,0,0
# D TR 0/0 4.08/2 0/0 | I TR 0/0 4.08/2 0/0
8843,1990,20,1,64,0,2752,2752,2,0,0
# D TR 0/0 10.34/2 0/0 | I TR 0/0 10.34/2 0/0
8854,1990,20,1,62,0,5817,0,2,0,0
# D TR 0/0 10.34/2 0/0 | I TR 0/0 10.34/2 0/0
8855,1990,20,1,64,0,2908,2909,2,0,0
# D TR 0/0 6.58/2 0/0 | I TR 0/0 6.58/2 0/0
8856,1990,20,2,60,61,9879,0,2,0,0
# D TR 0/0 16.6/2 0/0 | I TR 0/0 16.6/2 0/0
8866,1990,20,1,62,0,6130,0,2,0,0
# D TR 0/0 16.6/2 0/0 | I TR 0/0 16.6/2 0/0
8867,1990,20,1,64,0,3065,3065,2,0,0
# D TR 0/0 15.2/2 0/0 | I TR 0/0 15.2/2 0/0
8868,1990,20,2,60,61,10310,0,2,0,0
# D TR 0/0 22.86/2 0/0 | I TR 0/0 22.86/2 0/0
8878,1990,20,1,62,0,6443,0,2,0,0
# D TR 0/0 22.86/2 0/0 | I TR 0/0 22.86/2 0/0
8879,1990,20,1,64,0,3221,3222,2,0,0
# D TR 0/0 23.82/2 0/0 | I TR 0/0 23.82/2 0/0
8880,1990,20,2,60,61,10741,0,2,0,0
# D TR 0/0 29.12/2 0/0 | I TR 0/0 29.12/2 0/0
8890,1990,20,1,62,0,6756,0,2,0,0
# D TR 0/0 29.12/2 0/0 | I TR 0/0 29.12/2 0/0
8891,1990,20,1,64,0,3378,3378,2,0,0
# D TR 0/0 32.44/2 0/0 | I TR 0/0 32.44/2 0/0
8892,1990,20,2,60,61,11172,0,2,0,0
# D TR 0/0 35.38/2 0/0 | I TR 0/0 35.38/2 0/0
8902,1990,20,1,62,0,7069,0,2,0,0
# D TR 0/0 35.38/2 0/0 | I TR 0/0 35.38/2 0/0
8903,1990,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 41.06/2 0/0 | I TR 0/0 41.06/2 0/0
8904,1990,20,2,60,61,11603,0,2,0,0
# D TR 0/0 41.64/2 0/0 | I TR 0/0 41.64/2 0/0
8914,1990,20,1,62,0,7382,0,2,0,0
# D TR 0/0 41.64/2 0/0 | I TR 0/0 41.64/2 0/0
8915,1990,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 49.68/2 0/0 | I TR 0/0 49.68/2 0/0
8916,1990,20,2,60,61,12034,0,2,0,0
# D TR 0/0 47.9/2 0/0 | I TR 0/0 47.9/2 0/0
8926,1990,20,1,62,0,7695,0,2,0,0
# D TR 0/0 47.9/2 0/0 | I TR 0/0 47.9/2 0/0
8927,1990,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 58.3/2 0/0 | I TR 0/0 58.3/2 0/0
8928,1990,20,2,60,61,12465,0,2,0,0
# D TR 0/0 54.16/2 0/0 | I TR 0/0 54.16/2 0/0
8938,1990,20,1,62,0,8008,0,2,0,0
# D TR 0/0 54.16/2 0/0 | I TR 0/0 54.16/2 0/0
8939,1990,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 66.92/2 0/0 | I TR 0/0 66.92/2 0/0
8940,1990,20,2,60,61,12896,0,2,0,0
# D TR 0/0 60.42/2 0/0 | I TR 0/0 60.42/2 0/0
8950,1990,20,1,62,0,8321,0,2,0,0
# D TR 0/0 60.42/2 0/0 | I TR 0/0 60.42/2 0/0
8951,1990,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 75.54/2 0/0 | I TR 0/0 75.54/2 0/0
8952,1990,20,2,60,61,13327,0,2,0,0
# D TR 0/0 66.68/2 0/0 | I TR 0/0 66.68/2 0/0
8962,1990,20,1,62,0,8634,0,2,0,0
# D TR 0/0 66.68/2 0/0 | I TR 0/0 66.68/2 0/0
8963,1990,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 84.16/2 0/0 | I TR 0/0 84.16/2 0/0
8964,1990,20,2,60,61,13758,0,2,0,0
# D TR 0/0 72.94/2 0/0 | I TR 0/0 72.94/2 0/0
8974,1990,20,1,62,0,8947,0,2,0,0
# D TR 0/0 72.94/2 0/0 | I TR 0/0 72.94/2 0/0
8975,1990,20,1,64,0,4473,4474,2,0,0
# D T 0/0 92.78/2 5.615/3.5 | I T 0/0 92.78/2 5.615/3.5
8976,1990,20,2,60,61,14189,0,2,0,0
# D TR 0/0 79.2/2 0/0 | I TR 0/0 79.2/2 0/0
8986,1990,20,1,62,0,9260,0,2,0,0
# D TR 0/0 79.2/2 0/0 | I TR 0/0 79.2/2 0/0
8987,1990,20,1,64,0,4630,4630,2,0,0
# D T 0/0 101.4/2 20.7/3.5 | I T 0/0 101.4/2 20.7/3.5
8988,1990,20,2,60,61,14620,0,2,0,0
# D TR 0/0 91.04/4.5 0/0 | I TR 0/0 91.04/4.5 0/0
8998,1990,20,1,62,0,9573,0,2,0,0
# D TR 0/0 91.04/4.5 0/0 | I TR 0/0 91.04/4.5 0/0
8999,1990,20,1,64,0,4786,4787,2,0,0
# D T 0/0 110.02/2 35.785/3.5 | I T 0/0 110.02/2 35.785/3.5
9000,1990,20,2,60,61,15051,0,2,0,0
# D TR 0/0 105.12/4.5 0/0 | I TR 0/0 105.12/4.5 0/0
9010,1990,20,1,62,0,9886,0,2,0,0
# D TR 0/0 105.12/4.5 0/0 | I TR 0/0 105.12/4.5 0/0
9011,1990,20,1,64,0,4943,4943,2,0,0
# D T 0/0 118.64/2 50.87/3.5 | I T 0/0 118.64/2 50.87/3.5
9012,1990,20,2,60,61,15482,0,2,0,0
# D T 0/0 119.21/4.5 9.69/6 | I T 0/0 119.21/4.5 9.69/6
9022,1990,20,1,62,0,10199,0,2,0,0
# D T 0/0 119.21/4.5 9.69/6 | I T 0/0 119.21/4.5 9.69/6
9023,1990,20,1,64,0,5099,5100,2,0,0
# D T 0/0 133.29/4.5 28.47/6 | I T 0/0 133.29/4.5 28.47/6
9034,1990,20,1,62,0,10512,0,2,0,0
# D T 0/0 133.29/4.5 28.47/6 | I T 0/0 133.29/4.5 28.47/6
9035,1990,20,1,64,0,5256,5256,2,0,0
# D T 0/0 147.38/4.5 47.25/6 | I T 0/0 147.38/4.5 47.25/6
9046,1990,20,1,62,0,10825,0,2,0,0
# D T 0/0 147.38/4.5 47.25/6 | I T 0/0 147.38/4.5 47.25/6
9047,1990,20,1,64,0,5412,5413,2,0,0
# D T 0/0 161.46/4.5 66.03/6 | I T 0/0 161.46/4.5 66.03/6
9058,1990,20,1,62,0,11138,0,2,0,0
# D T 0/0 161.46/4.5 66.03/6 | I T 0/0 161.46/4.5 66.03/6
9059,1990,20,1,64,0,5569,5569,2,0,0
# D T 0/0 175.55/4.5 84.81/6 | I T 0/0 175.55/4.5 84.81/6
9070,1990,20,1,62,0,11451,0,2,0,0
# D T 0/0 175.55/4.5 84.81/6 | I T 0/0 175.55/4.5 84.81/6
9071,1990,20,1,64,0,5725,5726,2,0,0
# I TR 0/0 0.08/2.1 0/0
9514,1991,20,1,62,0,5504,0,2,0,0
# I TR 0/0 0.08/2.1 0/0
9515,1991,20,1,64,0,2752,2752,2,0,0
# D TR 0/0 6.66/2.1 0/0 | I TR 0/0 6.66/2.1 0/0
9526,1991,20,1,62,0,5817,0,2,0,0
# D TR 0/0 6.66/2.1 0/0 | I TR 0/0 6.66/2.1 0/0
9527,1991,20,1,64,0,2908,2909,2,0,0
# D TR 0/0 13.23/2.1 0/0 | I TR 0/0 13.23/2.1 0/0
9538,1991,20,1,62,0,6130,0,2,0,0
# D TR 0/0 13.23/2.1 0/0 | I TR 0/0 13.23/2.1 0/0
9539,1991,20,1,64,0,3065,3065,2,0,0
# D TR 0/0 8.61/2.1 0/0 | I TR 0/0 8.61/2.1 0/0
9540,1991,20,2,60,61,10310,0,2,0,0
# D TR 0/0 19.8/2.1 0/0 | I TR 0/0 19.8/2.1 0/0
9550,1991,20,1,62,0,6443,0,2,0,0
# D TR 0/0 19.8/2.1 0/0 | I TR 0/0 19.8/2.1 0/0
9551,1991,20,1,64,0,3221,3222,2,0,0
# D TR 0/0 17.66/2.1 0/0 | I TR 0/0 17.66/2.1 0/0
9552,1991,20,2,60,61,10741,0,2,0,0
# D TR 0/0 26.38/2.1 0/0 | I TR 0/0 26.38/2.1 0/0
9562,1991,20,1,62,0,6756,0,2,0,0
# D TR 0/0 26.38/2.1 0/0 | I TR 0/0 26.38/2.1 0/0
9563,1991,20,1,64,0,3378,3378,2,0,0
# D TR 0/0 26.71/2.1 0/0 | I TR 0/0 26.71/2.1 0/0
9564,1991,20,2,60,61,11172,0,2,0,0
# D TR 0/0 32.95/2.1 0/0 | I TR 0/0 32.95/2.1 0/0
9574,1991,20,1,62,0,7069,0,2,0,0
# D TR 0/0 32.95/2.1 0/0 | I TR 0/0 32.95/2.1 0/0
9575,1991,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 35.76/2.1 0/0 | I TR 0/0 35.76/2.1 0/0
9576,1991,20,2,60,61,11603,0,2,0,0
# D TR 0/0 39.52/2.1 0/0 | I TR 0/0 39.52/2.1 0/0
9586,1991,20,1,62,0,7382,0,2,0,0
# D TR 0/0 39.52/2.1 0/0 | I TR 0/0 39.52/2.1 0/0
9587,1991,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 44.81/2.1 0/0 | I TR 0/0 44.81/2.1 0/0
9588,1991,20,2,60,61,12034,0,2,0,0
# D TR 0/0 46.1/2.1 0/0 | I TR 0/0 46.1/2.1 0/0
9598,1991,20,1,62,0,7695,0,2,0,0
# D TR 0/0 46.1/2.1 0/0 | I TR 0/0 46.1/2.1 0/0
9599,1991,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 53.87/2.1 0/0 | I TR 0/0 53.87/2.1 0/0
9600,1991,20,2,60,61,12465,0,2,0,0
# D TR 0/0 52.67/2.1 0/0 | I TR 0/0 52.67/2.1 0/0
9610,1991,20,1,62,0,8008,0,2,0,0
# D TR 0/0 52.67/2.1 0/0 | I TR 0/0 52.67/2.1 0/0
9611,1991,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 62.92/2.1 0/0 | I TR 0/0 62.92/2.1 0/0
9612,1991,20,2,60,61,12896,0,2,0,0
# D TR 0/0 59.24/2.1 0/0 | I TR 0/0 59.24/2.1 0/0
9622,1991,20,1,62,0,8321,0,2,0,0
# D TR 0/0 59.24/2.1 0/0 | I TR 0/0 59.24/2.1 0/0
9623,1991,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 71.97/2.1 0/0 | I TR 0/0 71.97/2.1 0/0
9624,1991,20,2,60,61,13327,0,2,0,0
# D TR 0/0 65.81/2.1 0/0 | I TR 0/0 65.81/2.1 0/0
9634,1991,20,1,62,0,8634,0,2,0,0
# D TR 0/0 65.81/2.1 0/0 | I TR 0/0 65.81/2.1 0/0
9635,1991,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 81.02/2.1 0/0 | I TR 0/0 81.02/2.1 0/0
9636,1991,20,2,60,61,13758,0,2,0,0
# D TR 0/0 72.39/2.1 0/0 | I TR 0/0 72.39/2.1 0/0
9646,1991,20,1,62,0,8947,0,2,0,0
# D TR 0/0 72.39/2.1 0/0 | I TR 0/0 72.39/2.1 0/0
9647,1991,20,1,64,0,4473,4474,2,0,0
# D T 0/0 90.07/2.1 2.904/3.6 | I T 0/0 90.07/2.1 2.904/3.6
9648,1991,20,2,60,61,14189,0,2,0,0
# D TR 0/0 78.96/2.1 0/0 | I TR 0/0 78.96/2.1 0/0
9658,1991,20,1,62,0,9260,0,2,0,0
# D TR 0/0 78.96/2.1 0/0 | I TR 0/0 78.96/2.1 0/0
9659,1991,20,1,64,0,4630,4630,2,0,0
# D T 0/0 99.12/2.1 18.42/3.6 | I T 0/0 99.12/2.1 18.42/3.6
9660,1991,20,2,60,61,14620,0,2,0,0
# D TR 0/0 85.53/2.1 0/0 | I TR 0/0 85.53/2.1 0/0
9670,1991,20,1,62,0,9573,0,2,0,0
# D TR 0/0 85.53/2.1 0/0 | I TR 0/0 85.53/2.1 0/0
9671,1991,20,1,64,0,4786,4787,2,0,0
# D T 0/0 108.17/2.1 33.936/3.6 | I T 0/0 108.17/2.1 33.936/3.6
9672,1991,20,2,60,61,15051,0,2,0,0
# D TR 0/0 98.15/4.73 0/0 | I TR 0/0 98.15/4.73 0/0
9682,1991,20,1,62,0,9886,0,2,0,0
# D TR 0/0 98.15/4.73 0/0 | I TR 0/0 98.15/4.73 0/0
9683,1991,20,1,64,0,4943,4943,2,0,0
# D T 0/0 117.22/2.1 49.452/3.6 | I T 0/0 117.22/2.1 49.452/3.6
9684,1991,20,2,60,61,15482,0,2,0,0
# D T 0/0 112.94/4.73 3.42525/6.225 | I T 0/0 112.94/4.73 3.42525/6.225
9694,1991,20,1,62,0,10199,0,2,0,0
# D T 0/0 112.94/4.73 3.42525/6.225 | I T 0/0 112.94/4.73 3.42525/6.225
9695,1991,20,1,64,0,5099,5100,2,0,0
# D T 0/0 127.73/4.73 22.9095/6.225 | I T 0/0 127.73/4.73 22.9095/6.225
9706,1991,20,1,62,0,10512,0,2,0,0
# D T 0/0 127.73/4.73 22.9095/6.225 | I T 0/0 127.73/4.73 22.9095/6.225
9707,1991,20,1,64,0,5256,5256,2,0,0
# D T 0/0 142.52/4.73 42.39375/6.225 | I T 0/0 142.52/4.73 42.39375/6.225
9718,1991,20,1,62,0,10825,0,2,0,0
# D T 0/0 142.52/4.73 42.39375/6.225 | I T 0/0 142.52/4.73 42.39375/6.225
9719,1991,20,1,64,0,5412,5413,2,0,0
# D T 0/0 157.31/4.73 61.878/6.225 | I T 0/0 157.31/4.73 61.878/6.225
9730,1991,20,1,62,0,11138,0,2,0,0
# D T 0/0 157.31/4.73 61.878/6.225 | I T 0/0 157.31/4.73 61.878/6.225
9731,1991,20,1,64,0,5569,5569,2,0,0
# D T 0/0 172.1/4.73 81.36225/6.225 | I T 0/0 172.1/4.73 81.36225/6.225
9742,1991,20,1,62,0,11451,0,2,0,0
# D T 0/0 172.1/4.73 81.36225/6.225 | I T 0/0 172.1/4.73 81.36225/6.225
9743,1991,20,1,64,0,5725,5726,2,0,0
# I TR 0/0 2.46/2.1 0/0
10198,1992,20,1,62,0,5817,0,2,0,0
# I TR 0/0 2.46/2.1 0/0
10199,1992,20,1,64,0,2908,2909,2,0,0
# D TR 0/0 9.03/2.1 2.13/-0.9 | I TR 0/0 9.03/2.1 0/0
10210,1992,20,1,62,0,6130,0,2,0,0
# D TR 0/0 9.03/2.1 2.13/-0.9 | I TR 0/0 9.03/2.1 0/0
10211,1992,20,1,64,0,3065,3065,2,0,0
# I TR 0/0 2.31/2.1 0/0
10212,1992,20,2,60,61,10310,0,2,0,0
# D TR 0/0 15.6/2.1 0/0 | I TR 0/0 15.6/2.1 0/0
10222,1992,20,1,62,0,6443,0,2,0,0
# D TR 0/0 15.6/2.1 0/0 | I TR 0/0 15.6/2.1 0/0
10223,1992,20,1,64,0,3221,3222,2,0,0
# D R 0/0 11.36/2.1 7.131/-0.9 | I TR 0/0 11.36/2.1 0/0
10224,1992,20,2,60,61,10741,0,2,0,0
# D TR 0/0 22.18/2.1 0/0 | I TR 0/0 22.18/2.1 0/0
10234,1992,20,1,62,0,6756,0,2,0,0
# D TR 0/0 22.18/2.1 0/0 | I TR 0/0 22.18/2.1 0/0
10235,1992,20,1,64,0,3378,3378,2,0,0
# D TR 0/0 20.41/2.1 3.252/-0.9 | I TR 0/0 20.41/2.1 0/0
10236,1992,20,2,60,61,11172,0,2,0,0
# D TR 0/0 28.75/2.1 0/0 | I TR 0/0 28.75/2.1 0/0
10246,1992,20,1,62,0,7069,0,2,0,0
# D TR 0/0 28.75/2.1 0/0 | I TR 0/0 28.75/2.1 0/0
10247,1992,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 29.46/2.1 0/0 | I TR 0/0 29.46/2.1 0/0
10248,1992,20,2,60,61,11603,0,2,0,0
# D TR 0/0 35.32/2.1 0/0 | I TR 0/0 35.32/2.1 0/0
10258,1992,20,1,62,0,7382,0,2,0,0
# D TR 0/0 35.32/2.1 0/0 | I TR 0/0 35.32/2.1 0/0
10259,1992,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 38.51/2.1 0/0 | I TR 0/0 38.51/2.1 0/0
10260,1992,20,2,60,61,12034,0,2,0,0
# D TR 0/0 41.9/2.1 0/0 | I TR 0/0 41.9/2.1 0/0
10270,1992,20,1,62,0,7695,0,2,0,0
# D TR 0/0 41.9/2.1 0/0 | I TR 0/0 41.9/2.1 0/0
10271,1992,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 47.57/2.1 0/0 | I TR 0/0 47.57/2.1 0/0
10272,1992,20,2,60,61,12465,0,2,0,0
# D TR 0/0 48.47/2.1 0/0 | I TR 0/0 48.47/2.1 0/0
10282,1992,20,1,62,0,8008,0,2,0,0
# D TR 0/0 48.47/2.1 0/0 | I TR 0/0 48.47/2.1 0/0
10283,1992,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 56.62/2.1 0/0 | I TR 0/0 56.62/2.1 0/0
10284,1992,20,2,60,61,12896,0,2,0,0
# D TR 0/0 55.04/2.1 0/0 | I TR 0/0 55.04/2.1 0/0
10294,1992,20,1,62,0,8321,0,2,0,0
# D TR 0/0 55.04/2.1 0/0 | I TR 0/0 55.04/2.1 0/0
10295,1992,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 65.67/2.1 0/0 | I TR 0/0 65.67/2.1 0/0
10296,1992,20,2,60,61,13327,0,2,0,0
# D TR 0/0 61.61/2.1 0/0 | I TR 0/0 61.61/2.1 0/0
10306,1992,20,1,62,0,8634,0,2,0,0
# D TR 0/0 61.61/2.1 0/0 | I TR 0/0 61.61/2.1 0/0
10307,1992,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 74.72/2.1 0/0 | I TR 0/0 74.72/2.1 0/0
10308,1992,20,2,60,61,13758,0,2,0,0
# D TR 0/0 68.19/2.1 0/0 | I TR 0/0 68.19/2.1 0/0
10318,1992,20,1,62,0,8947,0,2,0,0
# D TR 0/0 68.19/2.1 0/0 | I TR 0/0 68.19/2.1 0/0
10319,1992,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 83.77/2.1 0/0 | I TR 0/0 83.77/2.1 0/0
10320,1992,20,2,60,61,14189,0,2,0,0
# D TR 0/0 74.76/2.1 0/0 | I TR 0/0 74.76/2.1 0/0
10330,1992,20,1,62,0,9260,0,2,0,0
# D TR 0/0 74.76/2.1 0/0 | I TR 0/0 74.76/2.1 0/0
10331,1992,20,1,64,0,4630,4630,2,0,0
# D T 0/0 92.82/2.1 12.12/3.6 | I T 0/0 92.82/2.1 12.12/3.6
10332,1992,20,2,60,61,14620,0,2,0,0
# D TR 0/0 81.33/2.1 0/0 | I TR 0/0 81.33/2.1 0/0
10342,1992,20,1,62,0,9573,0,2,0,0
# D TR 0/0 81.33/2.1 0/0 | I TR 0/0 81.33/2.1 0/0
10343,1992,20,1,64,0,4786,4787,2,0,0
# D T 0/0 101.87/2.1 27.636/3.6 | I T 0/0 101.87/2.1 27.636/3.6
10344,1992,20,2,60,61,15051,0,2,0,0
# D TR 0/0 88.7/4.73 0/0 | I TR 0/0 88.7/4.73 0/0
10354,1992,20,1,62,0,9886,0,2,0,0
# D TR 0/0 88.7/4.73 0/0 | I TR 0/0 88.7/4.73 0/0
10355,1992,20,1,64,0,4943,4943,2,0,0
# D T 0/0 110.92/2.1 43.152/3.6 | I T 0/0 110.92/2.1 43.152/3.6
10356,1992,20,2,60,61,15482,0,2,0,0
# D TR 0/0 103.49/4.73 0/0 | I TR 0/0 103.49/4.73 0/0
10366,1992,20,1,62,0,10199,0,2,0,0
# D TR 0/0 103.49/4.73 0/0 | I TR 0/0 103.49/4.73 0/0
10367,1992,20,1,64,0,5099,5100,2,0,0
# D T 0/0 119.97/2.1 58.668/3.6 | I T 0/0 119.97/2.1 58.668/3.6
10368,1992,20,2,60,61,15913,0,2,0,0
# D T 0/0 118.28/4.73 13.4595/6.225 | I T 0/0 118.28/4.73 13.4595/6.225
10378,1992,20,1,62,0,10512,0,2,0,0
# D T 0/0 118.28/4.73 13.4595/6.225 | I T 0/0 118.28/4.73 13.4595/6.225
10379,1992,20,1,64,0,5256,5256,2,0,0
# D T 0/0 133.07/4.73 32.94375/6.225 | I T 0/0 133.07/4.73 32.94375/6.225
10390,1992,20,1,62,0,10825,0,2,0,0
# D T 0/0 133.07/4.73 32.94375/6.225 | I T 0/0 133.07/4.73 32.94375/6.225
10391,1992,20,1,64,0,5412,5413,2,0,0
# D T 0/0 147.86/4.73 52.428/6.225 | I T 0/0 147.86/4.73 52.428/6.225
10402,1992,20,1,62,0,11138,0,2,0,0
# D T 0/0 147.86/4.73 52.428/6.225 | I T 0/0 147.86/4.73 52.428/6.225
10403,1992,20,1,64,0,5569,5569,2,0,0
# D T 0/0 162.65/4.73 71.91225/6.225 | I T 0/0 162.65/4.73 71.91225/6.225
10414,1992,20,1,62,0,11451,0,2,0,0
# D T 0/0 162.65/4.73 71.91225/6.225 | I T 0/0 162.65/4.73 71.91225/6.225
10415,1992,20,1,64,0,5725,5726,2,0,0
# I TR 0/0 0.34/2 0/0
10870,1993,20,1,62,0,5817,0,2,0,0
# I TR 0/0 0.34/2 0/0
10871,1993,20,1,64,0,2908,2909,2,0,0
# D R 0/0 6.6/2 4.2/-1 | I TR 0/0 6.6/2 0/0
10882,1993,20,1,62,0,6130,0,2,0,0
# D R 0/0 6.6/2 4.2/-1 | I TR 0/0 6.6/2 0/0
10883,1993,20,1,64,0,3065,3065,2,0,0
# D TR 0/0 12.86/2 1.07/-1 | I TR 0/0 12.86/2 0/0
10894,1993,20,1,62,0,6443,0,2,0,0
# D TR 0/0 12.86/2 1.07/-1 | I TR 0/0 12.86/2 0/0
10895,1993,20,1,64,0,3221,3222,2,0,0
# I TR 0/0 6.82/2 0/0
10896,1993,20,2,60,61,10741,0,2,0,0
# D TR 0/0 19.12/2 0/0 | I TR 0/0 19.12/2 0/0
10906,1993,20,1,62,0,6756,0,2,0,0
# D TR 0/0 19.12/2 0/0 | I TR 0/0 19.12/2 0/0
10907,1993,20,1,64,0,3378,3378,2,0,0
# D TR 0/0 15.44/2 7.28/-1 | I TR 0/0 15.44/2 0/0
10908,1993,20,2,60,61,11172,0,2,0,0
# D TR 0/0 25.38/2 0/0 | I TR 0/0 25.38/2 0/0
10918,1993,20,1,62,0,7069,0,2,0,0
# D TR 0/0 25.38/2 0/0 | I TR 0/0 25.38/2 0/0
10919,1993,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 24.06/2 2.97/-1 | I TR 0/0 24.06/2 0/0
10920,1993,20,2,60,61,11603,0,2,0,0
# D TR 0/0 31.64/2 0/0 | I TR 0/0 31.64/2 0/0
10930,1993,20,1,62,0,7382,0,2,0,0
# D TR 0/0 31.64/2 0/0 | I TR 0/0 31.64/2 0/0
10931,1993,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 32.68/2 0/0 | I TR 0/0 32.68/2 0/0
10932,1993,20,2,60,61,12034,0,2,0,0
# D TR 0/0 37.9/2 0/0 | I TR 0/0 37.9/2 0/0
10942,1993,20,1,62,0,7695,0,2,0,0
# D TR 0/0 37.9/2 0/0 | I TR 0/0 37.9/2 0/0
10943,1993,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 41.3/2 0/0 | I TR 0/0 41.3/2 0/0
10944,1993,20,2,60,61,12465,0,2,0,0
# D TR 0/0 44.16/2 0/0 | I TR 0/0 44.16/2 0/0
10954,1993,20,1,62,0,8008,0,2,0,0
# D TR 0/0 44.16/2 0/0 | I TR 0/0 44.16/2 0/0
10955,1993,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 49.92/2 0/0 | I TR 0/0 49.92/2 0/0
10956,1993,20,2,60,61,12896,0,2,0,0
# D TR 0/0 50.42/2 0/0 | I TR 0/0 50.42/2 0/0
10966,1993,20,1,62,0,8321,0,2,0,0
# D TR 0/0 50.42/2 0/0 | I TR 0/0 50.42/2 0/0
10967,1993,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 58.54/2 0/0 | I TR 0/0 58.54/2 0/0
10968,1993,20,2,60,61,13327,0,2,0,0
# D TR 0/0 56.68/2 0/0 | I TR 0/0 56.68/2 0/0
10978,1993,20,1,62,0,8634,0,2,0,0
# D TR 0/0 56.68/2 0/0 | I TR 0/0 56.68/2 0/0
10979,1993,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 67.16/2 0/0 | I TR 0/0 67.16/2 0/0
10980,1993,20,2,60,61,13758,0,2,0,0
# D TR 0/0 62.94/2 0/0 | I TR 0/0 62.94/2 0/0
10990,1993,20,1,62,0,8947,0,2,0,0
# D TR 0/0 62.94/2 0/0 | I TR 0/0 62.94/2 0/0
10991,1993,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 75.78/2 0/0 | I TR 0/0 75.78/2 0/0
10992,1993,20,2,60,61,14189,0,2,0,0
# D TR 0/0 69.2/2 0/0 | I TR 0/0 69.2/2 0/0
11002,1993,20,1,62,0,9260,0,2,0,0
# D TR 0/0 69.2/2 0/0 | I TR 0/0 69.2/2 0/0
11003,1993,20,1,64,0,4630,4630,2,0,0
# D T 0/0 84.4/2 3.7/3.5 | I T 0/0 84.4/2 3.7/3.5
11004,1993,20,2,60,61,14620,0,2,0,0
# D TR 0/0 75.46/2 0/0 | I TR 0/0 75.46/2 0/0
11014,1993,20,1,62,0,9573,0,2,0,0
# D TR 0/0 75.46/2 0/0 | I TR 0/0 75.46/2 0/0
11015,1993,20,1,64,0,4786,4787,2,0,0
# D T 0/0 93.02/2 18.785/3.5 | I T 0/0 93.02/2 18.785/3.5
11016,1993,20,2,60,61,15051,0,2,0,0
# D TR 0/0 81.72/2 0/0 | I TR 0/0 81.72/2 0/0
11026,1993,20,1,62,0,9886,0,2,0,0
# D TR 0/0 81.72/2 0/0 | I TR 0/0 81.72/2 0/0
11027,1993,20,1,64,0,4943,4943,2,0,0
# D T 0/0 101.64/2 33.87/3.5 | I T 0/0 101.64/2 33.87/3.5
11028,1993,20,2,60,61,15482,0,2,0,0
# D TR 0/0 94.21/4.5 0/0 | I TR 0/0 94.21/4.5 0/0
11038,1993,20,1,62,0,10199,0,2,0,0
# D TR 0/0 94.21/4.5 0/0 | I TR 0/0 94.21/4.5 0/0
11039,1993,20,1,64,0,5099,5100,2,0,0
# D T 0/0 110.26/2 48.955/3.5 | I T 0/0 110.26/2 48.955/3.5
11040,1993,20,2,60,61,15913,0,2,0,0
# D T 0/0 108.29/4.5 3.47/6 | I T 0/0 108.29/4.5 3.47/6
11050,1993,20,1,62,0,10512,0,2,0,0
# D T 0/0 108.29/4.5 3.47/6 | I T 0/0 108.29/4.5 3.47/6
11051,1993,20,1,64,0,5256,5256,2,0,0
# D T 0/0 122.38/4.5 22.25/6 | I T 0/0 122.38/4.5 22.25/6
11062,1993,20,1,62,0,10825,0,2,0,0
# D T 0/0 122.38/4.5 22.25/6 | I T 0/0 122.38/4.5 22.25/6
11063,1993,20,1,64,0,5412,5413,2,0,0
# D T 0/0 136.46/4.5 41.03/6 | I T 0/0 136.46/4.5 41.03/6
11074,1993,20,1,62,0,11138,0,2,0,0
# D T 0/0 136.46/4.5 41.03/6 | I T 0/0 136.46/4.5 41.03/6
11075,1993,20,1,64,0,5569,5569,2,0,0
# D T 0/0 150.55/4.5 59.81/6 | I T 0/0 150.55/4.5 59.81/6
11086,1993,20,1,62,0,11451,0,2,0,0
# D T 0/0 150.55/4.5 59.81/6 | I T 0/0 150.55/4.5 59.81/6
11087,1993,20,1,64,0,5725,5726,2,0,0
# D T 0/0 164.63/4.5 78.59/6 | I T 0/0 164.63/4.5 78.59/6
11098,1993,20,1,62,0,11764,0,2,0,0
# D T 0/0 164.63/4.5 78.59/6 | I T 0/0 164.63/4.5 78.59/6
11099,1993,20,1,64,0,5882,5882,2,0,0
# I TR 0/0 4.6/2 0/0
11554,1994,20,1,62,0,6130,0,2,0,0
# I TR 0/0 4.6/2 0/0
11555,1994,20,1,64,0,3065,3065,2,0,0
# D TR 0/0 10.86/2 5.07/-1 | I TR 0/0 10.86/2 0/0
11566,1994,20,1,62,0,6443,0,2,0,0
# D TR 0/0 10.86/2 5.07/-1 | I TR 0/0 10.86/2 0/0
11567,1994,20,1,64,0,3221,3222,2,0,0
# I TR 0/0 3.82/2 0/0
11568,1994,20,2,60,61,10741,0,2,0,0
# D TR 0/0 17.12/2 1.94/-1 | I TR 0/0 17.12/2 0/0
11578,1994,20,1,62,0,6756,0,2,0,0
# D TR 0/0 17.12/2 1.94/-1 | I TR 0/0 17.12/2 0/0
11579,1994,20,1,64,0,3378,3378,2,0,0
# I TR 0/0 12.44/2 0/0
11580,1994,20,2,60,61,11172,0,2,0,0
# D TR 0/0 23.38/2 0/0 | I TR 0/0 23.38/2 0/0
11590,1994,20,1,62,0,7069,0,2,0,0
# D TR 0/0 23.38/2 0/0 | I TR 0/0 23.38/2 0/0
11591,1994,20,1,64,0,3534,3535,2,0,0
# D TR 0/0 21.06/2 10.47/-1 | I TR 0/0 21.06/2 0/0
11592,1994,20,2,60,61,11603,0,2,0,0
# D TR 0/0 29.64/2 0/0 | I TR 0/0 29.64/2 0/0
11602,1994,20,1,62,0,7382,0,2,0,0
# D TR 0/0 29.64/2 0/0 | I TR 0/0 29.64/2 0/0
11603,1994,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 29.68/2 6.16/-1 | I TR 0/0 29.68/2 0/0
11604,1994,20,2,60,61,12034,0,2,0,0
# D TR 0/0 35.9/2 0/0 | I TR 0/0 35.9/2 0/0
11614,1994,20,1,62,0,7695,0,2,0,0
# D TR 0/0 35.9/2 0/0 | I TR 0/0 35.9/2 0/0
11615,1994,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 38.3/2 1.85/-1 | I TR 0/0 38.3/2 0/0
11616,1994,20,2,60,61,12465,0,2,0,0
# D TR 0/0 42.16/2 0/0 | I TR 0/0 42.16/2 0/0
11626,1994,20,1,62,0,8008,0,2,0,0
# D TR 0/0 42.16/2 0/0 | I TR 0/0 42.16/2 0/0
11627,1994,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 46.92/2 0/0 | I TR 0/0 46.92/2 0/0
11628,1994,20,2,60,61,12896,0,2,0,0
# D TR 0/0 48.42/2 0/0 | I TR 0/0 48.42/2 0/0
11638,1994,20,1,62,0,8321,0,2,0,0
# D TR 0/0 48.42/2 0/0 | I TR 0/0 48.42/2 0/0
11639,1994,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 55.54/2 0/0 | I TR 0/0 55.54/2 0/0
11640,1994,20,2,60,61,13327,0,2,0,0
# D TR 0/0 54.68/2 0/0 | I TR 0/0 54.68/2 0/0
11650,1994,20,1,62,0,8634,0,2,0,0
# D TR 0/0 54.68/2 0/0 | I TR 0/0 54.68/2 0/0
11651,1994,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 64.16/2 0/0 | I TR 0/0 64.16/2 0/0
11652,1994,20,2,60,61,13758,0,2,0,0
# D TR 0/0 60.94/2 0/0 | I TR 0/0 60.94/2 0/0
11662,1994,20,1,62,0,8947,0,2,0,0
# D TR 0/0 60.94/2 0/0 | I TR 0/0 60.94/2 0/0
11663,1994,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 72.78/2 0/0 | I TR 0/0 72.78/2 0/0
11664,1994,20,2,60,61,14189,0,2,0,0
# D TR 0/0 67.2/2 0/0 | I TR 0/0 67.2/2 0/0
11674,1994,20,1,62,0,9260,0,2,0,0
# D TR 0/0 67.2/2 0/0 | I TR 0/0 67.2/2 0/0
11675,1994,20,1,64,0,4630,4630,2,0,0
# D T 0/0 81.4/2 0.7/3.5 | I T 0/0 81.4/2 0.7/3.5
11676,1994,20,2,60,61,14620,0,2,0,0
# D TR 0/0 73.46/2 0/0 | I TR 0/0 73.46/2 0/0
11686,1994,20,1,62,0,9573,0,2,0,0
# D TR 0/0 73.46/2 0/0 | I TR 0/0 73.46/2 0/0
11687,1994,20,1,64,0,4786,4787,2,0,0
# D T 0/0 90.02/2 15.785/3.5 | I T 0/0 90.02/2 15.785/3.5
11688,1994,20,2,60,61,15051,0,2,0,0
# D TR 0/0 79.72/2 0/0 | I TR 0/0 79.72/2 0/0
11698,1994,20,1,62,0,9886,0,2,0,0
# D TR 0/0 79.72/2 0/0 | I TR 0/0 79.72/2 0/0
11699,1994,20,1,64,0,4943,4943,2,0,0
# D T 0/0 98.64/2 30.87/3.5 | I T 0/0 98.64/2 30.87/3.5
11700,1994,20,2,60,61,15482,0,2,0,0
# D TR 0/0 89.71/4.5 0/0 | I TR 0/0 89.71/4.5 0/0
11710,1994,20,1,62,0,10199,0,2,0,0
# D TR 0/0 89.71/4.5 0/0 | I TR 0/0 89.71/4.5 0/0
11711,1994,20,1,64,0,5099,5100,2,0,0
# D T 0/0 107.26/2 45.955/3.5 | I T 0/0 107.26/2 45.955/3.5
11712,1994,20,2,60,61,15913,0,2,0,0
# D TR 0/0 103.79/4.5 0/0 | I TR 0/0 103.79/4.5 0/0
11722,1994,20,1,62,0,10512,0,2,0,0
# D TR 0/0 103.79/4.5 0/0 | I TR 0/0 103.79/4.5 0/0
11723,1994,20,1,64,0,5256,5256,2,0,0
# D T 0/0 117.88/4.5 17.75/6 | I T 0/0 117.88/4.5 17.75/6
11734,1994,20,1,62,0,10825,0,2,0,0
# D T 0/0 117.88/4.5 17.75/6 | I T 0/0 117.88/4.5 17.75/6
11735,1994,20,1,64,0,5412,5413,2,0,0
# D T 0/0 131.96/4.5 36.53/6 | I T 0/0 131.96/4.5 36.53/6
11746,1994,20,1,62,0,11138,0,2,0,0
# D T 0/0 131.96/4.5 36.53/6 | I T 0/0 131.96/4.5 36.53/6
11747,1994,20,1,64,0,5569,5569,2,0,0
# D T 0/0 146.05/4.5 55.31/6 | I T 0/0 146.05/4.5 55.31/6
11758,1994,20,1,62,0,11451,0,2,0,0
# D T 0/0 146.05/4.5 55.31/6 | I T 0/0 146.05/4.5 55.31/6
11759,1994,20,1,64,0,5725,5726,2,0,0
# D T 0/0 160.13/4.5 74.09/6 | I T 0/0 160.13/4.5 74.09/6
11770,1994,20,1,62,0,11764,0,2,0,0
# D T 0/0 160.13/4.5 74.09/6 | I T 0/0 160.13/4.5 74.09/6
11771,1994,20,1,64,0,5882,5882,2,0,0
# I TR 0/0 2.6/2 0/0
12226,1995,20,1,62,0,6130,0,2,0,0
# I TR 0/0 2.6/2 0/0
12227,1995,20,1,64,0,3065,3065,2,0,0
# D R 0/0 8.86/2 7.57/-1 | I TR 0/0 8.86/2 0/0
12238,1995,20,1,62,0,6443,0,2,0,0
# D R 0/0 8.86/2 7.57/-1 | I TR 0/0 8.86/2 0/0
12239,1995,20,1,64,0,3221,3222,2,0,0
# D TR 0/0 15.12/2 4.44/-1 | I TR 0/0 15.12/2 0/0
12250,1995,20,1,62,0,6756,0,2,0,0
# D TR 0/0 15.12/2 4.44/-1 | I TR 0/0 15.12/2 0/0
12251,1995,20,1,64,0,3378,3378,2,0,0
# I TR 0/0 8.44/2 0/0
12252,1995,20,2,60,61,11172,0,2,0,0
# D TR 0/0 21.38/2 1.31/-1 | I TR 0/0 21.38/2 0/0
12262,1995,20,1,62,0,7069,0,2,0,0
# D TR 0/0 21.38/2 1.31/-1 | I TR 0/0 21.38/2 0/0
12263,1995,20,1,64,0,3534,3535,2,0,0
# D R 0/0 17.06/2 15.47/-1 | I TR 0/0 17.06/2 0/0
12264,1995,20,2,60,61,11603,0,2,0,0
# D TR 0/0 27.64/2 0/0 | I TR 0/0 27.64/2 0/0
12274,1995,20,1,62,0,7382,0,2,0,0
# D TR 0/0 27.64/2 0/0 | I TR 0/0 27.64/2 0/0
12275,1995,20,1,64,0,3691,3691,2,0,0
# D TR 0/0 25.68/2 11.16/-1 | I TR 0/0 25.68/2 0/0
12276,1995,20,2,60,61,12034,0,2,0,0
# D TR 0/0 33.9/2 0/0 | I TR 0/0 33.9/2 0/0
12286,1995,20,1,62,0,7695,0,2,0,0
# D TR 0/0 33.9/2 0/0 | I TR 0/0 33.9/2 0/0
12287,1995,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 34.3/2 6.85/-1 | I TR 0/0 34.3/2 0/0
12288,1995,20,2,60,61,12465,0,2,0,0
# D TR 0/0 40.16/2 0/0 | I TR 0/0 40.16/2 0/0
12298,1995,20,1,62,0,8008,0,2,0,0
# D TR 0/0 40.16/2 0/0 | I TR 0/0 40.16/2 0/0
12299,1995,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 42.92/2 2.54/-1 | I TR 0/0 42.92/2 0/0
12300,1995,20,2,60,61,12896,0,2,0,0
# D TR 0/0 46.42/2 0/0 | I TR 0/0 46.42/2 0/0
12310,1995,20,1,62,0,8321,0,2,0,0
# D TR 0/0 46.42/2 0/0 | I TR 0/0 46.42/2 0/0
12311,1995,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 51.54/2 0/0 | I TR 0/0 51.54/2 0/0
12312,1995,20,2,60,61,13327,0,2,0,0
# D TR 0/0 52.68/2 0/0 | I TR 0/0 52.68/2 0/0
12322,1995,20,1,62,0,8634,0,2,0,0
# D TR 0/0 52.68/2 0/0 | I TR 0/0 52.68/2 0/0
12323,1995,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 60.16/2 0/0 | I TR 0/0 60.16/2 0/0
12324,1995,20,2,60,61,13758,0,2,0,0
# D TR 0/0 58.94/2 0/0 | I TR 0/0 58.94/2 0/0
12334,1995,20,1,62,0,8947,0,2,0,0
# D TR 0/0 58.94/2 0/0 | I TR 0/0 58.94/2 0/0
12335,1995,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 68.78/2 0/0 | I TR 0/0 68.78/2 0/0
12336,1995,20,2,60,61,14189,0,2,0,0
# D TR 0/0 65.2/2 0/0 | I TR 0/0 65.2/2 0/0
12346,1995,20,1,62,0,9260,0,2,0,0
# D TR 0/0 65.2/2 0/0 | I TR 0/0 65.2/2 0/0
12347,1995,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 77.4/2 0/0 | I TR 0/0 77.4/2 0/0
12348,1995,20,2,60,61,14620,0,2,0,0
# D TR 0/0 71.46/2 0/0 | I TR 0/0 71.46/2 0/0
12358,1995,20,1,62,0,9573,0,2,0,0
# D TR 0/0 71.46/2 0/0 | I TR 0/0 71.46/2 0/0
12359,1995,20,1,64,0,4786,4787,2,0,0
# D T 0/0 86.02/2 11.785/3.5 | I T 0/0 86.02/2 11.785/3.5
12360,1995,20,2,60,61,15051,0,2,0,0
# D TR 0/0 77.72/2 0/0 | I TR 0/0 77.72/2 0/0
12370,1995,20,1,62,0,9886,0,2,0,0
# D TR 0/0 77.72/2 0/0 | I TR 0/0 77.72/2 0/0
12371,1995,20,1,64,0,4943,4943,2,0,0
# D T 0/0 94.64/2 26.87/3.5 | I T 0/0 94.64/2 26.87/3.5
12372,1995,20,2,60,61,15482,0,2,0,0
# D TR 0/0 85.21/4.5 0/0 | I TR 0/0 85.21/4.5 0/0
12382,1995,20,1,62,0,10199,0,2,0,0
# D TR 0/0 85.21/4.5 0/0 | I TR 0/0 85.21/4.5 0/0
12383,1995,20,1,64,0,5099,5100,2,0,0
# D T 0/0 103.26/2 41.955/3.5 | I T 0/0 103.26/2 41.955/3.5
12384,1995,20,2,60,61,15913,0,2,0,0
# D TR 0/0 99.29/4.5 0/0 | I TR 0/0 99.29/4.5 0/0
12394,1995,20,1,62,0,10512,0,2,0,0
# D TR 0/0 99.29/4.5 0/0 | I TR 0/0 99.29/4.5 0/0
12395,1995,20,1,64,0,5256,5256,2,0,0
# D T 0/0 113.38/4.5 13.25/6 | I T 0/0 113.38/4.5 13.25/6
12406,1995,20,1,62,0,10825,0,2,0,0
# D T 0/0 113.38/4.5 13.25/6 | I T 0/0 113.38/4.5 13.25/6
12407,1995,20,1,64,0,5412,5413,2,0,0
# D T 0/0 127.46/4.5 32.03/6 | I T 0/0 127.46/4.5 32.03/6
12418,1995,20,1,62,0,11138,0,2,0,0
# D T 0/0 127.46/4.5 32.03/6 | I T 0/0 127.46/4.5 32.03/6
12419,1995,20,1,64,0,5569,5569,2,0,0
# D T 0/0 141.55/4.5 50.81/6 | I T 0/0 141.55/4.5 50.81/6
12430,1995,20,1,62,0,11451,0,2,0,0
# D T 0/0 141.55/4.5 50.81/6 | I T 0/0 141.55/4.5 50.81/6
12431,1995,20,1,64,0,5725,5726,2,0,0
# D T 0/0 155.63/4.5 69.59/6 | I T 0/0 155.63/4.5 69.59/6
12442,1995,20,1,62,0,11764,0,2,0,0
# D T 0/0 155.63/4.5 69.59/6 | I T 0/0 155.63/4.5 69.59/6
12443,1995,20,1,64,0,5882,5882,2,0,0
# I TR 0/0 0.6/2 0/0
12898,1996,20,1,62,0,6130,0,2,0,0
# I TR 0/0 0.6/2 0/0
12899,1996,20,1,64,0,3065,3065,2,0,0
# I TR 0/0 6.86/2 0/0
12910,1996,20,1,62,0,6443,0,2,0,0
# I TR 0/0 6.86/2 0/0
12911,1996,20,1,64,0,3221,3222,2,0,0
# D R 0/0 13.12/2 6.94/-1 | I TR 0/0 13.12/2 0/0
12922,1996,20,1,62,0,6756,0,2,0,0
# D R 0/0 13.12/2 6.94/-1 | I TR 0/0 13.12/2 0/0
12923,1996,20,1,64,0,3378,3378,2,0,0
# I TR 0/0 5.44/2 0/0
12924,1996,20,2,60,61,11172,0,2,0,0
# D TR 0/0 19.38/2 3.81/-1 | I TR 0/0 19.38/2 0/0
12934,1996,20,1,62,0,7069,0,2,0,0
# D TR 0/0 19.38/2 3.81/-1 | I TR 0/0 19.38/2 0/0
12935,1996,20,1,64,0,3534,3535,2,0,0
# I TR 0/0 14.06/2 0/0
12936,1996,20,2,60,61,11603,0,2,0,0
# D TR 0/0 25.64/2 0.68/-1 | I TR 0/0 25.64/2 0/0
12946,1996,20,1,62,0,7382,0,2,0,0
# D TR 0/0 25.64/2 0.68/-1 | I TR 0/0 25.64/2 0/0
12947,1996,20,1,64,0,3691,3691,2,0,0
# D R 0/0 22.68/2 15.66/-1 | I TR 0/0 22.68/2 0/0
12948,1996,20,2,60,61,12034,0,2,0,0
# D TR 0/0 31.9/2 0/0 | I TR 0/0 31.9/2 0/0
12958,1996,20,1,62,0,7695,0,2,0,0
# D TR 0/0 31.9/2 0/0 | I TR 0/0 31.9/2 0/0
12959,1996,20,1,64,0,3847,3848,2,0,0
# D TR 0/0 31.3/2 11.35/-1 | I TR 0/0 31.3/2 0/0
12960,1996,20,2,60,61,12465,0,2,0,0
# D TR 0/0 38.16/2 0/0 | I TR 0/0 38.16/2 0/0
12970,1996,20,1,62,0,8008,0,2,0,0
# D TR 0/0 38.16/2 0/0 | I TR 0/0 38.16/2 0/0
12971,1996,20,1,64,0,4004,4004,2,0,0
# D TR 0/0 39.92/2 7.04/-1 | I TR 0/0 39.92/2 0/0
12972,1996,20,2,60,61,12896,0,2,0,0
# D TR 0/0 44.42/2 0/0 | I TR 0/0 44.42/2 0/0
12982,1996,20,1,62,0,8321,0,2,0,0
# D TR 0/0 44.42/2 0/0 | I TR 0/0 44.42/2 0/0
12983,1996,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 48.54/2 2.73/-1 | I TR 0/0 48.54/2 0/0
12984,1996,20,2,60,61,13327,0,2,0,0
# D TR 0/0 50.68/2 0/0 | I TR 0/0 50.68/2 0/0
12994,1996,20,1,62,0,8634,0,2,0,0
# D TR 0/0 50.68/2 0/0 | I TR 0/0 50.68/2 0/0
12995,1996,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 57.16/2 0/0 | I TR 0/0 57.16/2 0/0
12996,1996,20,2,60,61,13758,0,2,0,0
# D TR 0/0 56.94/2 0/0 | I TR 0/0 56.94/2 0/0
13006,1996,20,1,62,0,8947,0,2,0,0
# D TR 0/0 56.94/2 0/0 | I TR 0/0 56.94/2 0/0
13007,1996,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 65.78/2 0/0 | I TR 0/0 65.78/2 0/0
13008,1996,20,2,60,61,14189,0,2,0,0
# D TR 0/0 63.2/2 0/0 | I TR 0/0 63.2/2 0/0
13018,1996,20,1,62,0,9260,0,2,0,0
# D TR 0/0 63.2/2 0/0 | I TR 0/0 63.2/2 0/0
13019,1996,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 74.4/2 0/0 | I TR 0/0 74.4/2 0/0
13020,1996,20,2,60,61,14620,0,2,0,0
# D TR 0/0 69.46/2 0/0 | I TR 0/0 69.46/2 0/0
13030,1996,20,1,62,0,9573,0,2,0,0
# D TR 0/0 69.46/2 0/0 | I TR 0/0 69.46/2 0/0
13031,1996,20,1,64,0,4786,4787,2,0,0
# D T 0/0 83.02/2 8.785/3.5 | I T 0/0 83.02/2 8.785/3.5
13032,1996,20,2,60,61,15051,0,2,0,0
# D TR 0/0 75.72/2 0/0 | I TR 0/0 75.72/2 0/0
13042,1996,20,1,62,0,9886,0,2,0,0
# D TR 0/0 75.72/2 0/0 | I TR 0/0 75.72/2 0/0
13043,1996,20,1,64,0,4943,4943,2,0,0
# D T 0/0 91.64/2 23.87/3.5 | I T 0/0 91.64/2 23.87/3.5
13044,1996,20,2,60,61,15482,0,2,0,0
# D TR 0/0 81.98/2 0/0 | I TR 0/0 81.98/2 0/0
13054,1996,20,1,62,0,10199,0,2,0,0
# D TR 0/0 81.98/2 0/0 | I TR 0/0 81.98/2 0/0
13055,1996,20,1,64,0,5099,5100,2,0,0
# D T 0/0 100.26/2 38.955/3.5 | I T 0/0 100.26/2 38.955/3.5
13056,1996,20,2,60,61,15913,0,2,0,0
# D TR 0/0 94.79/4.5 0/0 | I TR 0/0 94.79/4.5 0/0
13066,1996,20,1,62,0,10512,0,2,0,0
# D TR 0/0 94.79/4.5 0/0 | I TR 0/0 94.79/4.5 0/0
13067,1996,20,1,64,0,5256,5256,2,0,0
# D T 0/0 108.88/2 54.04/3.5 | I T 0/0 108.88/2 54.04/3.5
13068,1996,20,2,60,61,16344,0,2,0,0
# D T 0/0 108.88/4.5 8.75/6 | I T 0/0 108.88/4.5 8.75/6
13078,1996,20,1,62,0,10825,0,2,0,0
# D T 0/0 108.88/4.5 8.75/6 | I T 0/0 108.88/4.5 8.75/6
13079,1996,20,1,64,0,5412,5413,2,0,0
# D T 0/0 122.96/4.5 27.53/6 | I T 0/0 122.96/4.5 27.53/6
13090,1996,20,1,62,0,11138,0,2,0,0
# D T 0/0 122.96/4.5 27.53/6 | I T 0/0 122.96/4.5 27.53/6
13091,1996,20,1,64,0,5569,5569,2,0,0
# D T 0/0 137.05/4.5 46.31/6 | I T 0/0 137.05/4.5 46.31/6
13102,1996,20,1,62,0,11451,0,2,0,0
# D T 0/0 137.05/4.5 46.31/6 | I T 0/0 137.05/4.5 46.31/6
13103,1996,20,1,64,0,5725,5726,2,0,0
# D T 0/0 151.13/4.5 65.09/6 | I T 0/0 151.13/4.5 65.09/6
13114,1996,20,1,62,0,11764,0,2,0,0
# D T 0/0 151.13/4.5 65.09/6 | I T 0/0 151.13/4.5 65.09/6
13115,1996,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 40.42/2 0/0 | I TR 0/0 40.42/2 0/0
13654,1997,20,1,62,0,8321,0,2,0,0
# D TR 0/0 40.42/2 10/0 | I TR 0/0 40.42/2 0/0
13655,1997,20,1,64,0,4160,4161,2,0,0
# D TR 0/0 42.54/2 8.73/-1 | I TR 0/0 42.54/2 0/0
13656,1997,20,2,60,61,13327,0,2,0,0
# D TR 0/0 46.68/2 0/0 | I TR 0/0 46.68/2 0/0
13666,1997,20,1,62,0,8634,0,2,0,0
# D TR 0/0 46.68/2 10/0 | I TR 0/0 46.68/2 0/0
13667,1997,20,1,64,0,4317,4317,2,0,0
# D TR 0/0 51.16/2 4.42/-1 | I TR 0/0 51.16/2 0/0
13668,1997,20,2,60,61,13758,0,2,0,0
# D TR 0/0 52.94/2 0/0 | I TR 0/0 52.94/2 0/0
13678,1997,20,1,62,0,8947,0,2,0,0
# D TR 0/0 52.94/2 10/0 | I TR 0/0 52.94/2 0/0
13679,1997,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 59.78/2 0.11/-1 | I TR 0/0 59.78/2 0/0
13680,1997,20,2,60,61,14189,0,2,0,0
# D TR 0/0 59.2/2 0/0 | I TR 0/0 59.2/2 0/0
13690,1997,20,1,62,0,9260,0,2,0,0
# D TR 0/0 59.2/2 10/0 | I TR 0/0 59.2/2 0/0
13691,1997,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 68.4/2 0/0 | I TR 0/0 68.4/2 0/0
13692,1997,20,2,60,61,14620,0,2,0,0
# D TR 0/0 65.46/2 0/0 | I TR 0/0 65.46/2 0/0
13702,1997,20,1,62,0,9573,0,2,0,0
# D TR 0/0 65.46/2 10/0 | I TR 0/0 65.46/2 0/0
13703,1997,20,1,64,0,4786,4787,2,0,0
# D T 0/0 77.02/2 2.785/3.5 | I T 0/0 77.02/2 2.785/3.5
13704,1997,20,2,60,61,15051,0,2,0,0
# D TR 0/0 71.72/2 0/0 | I TR 0/0 71.72/2 0/0
13714,1997,20,1,62,0,9886,0,2,0,0
# D TR 0/0 71.72/2 10/0 | I TR 0/0 71.72/2 0/0
13715,1997,20,1,64,0,4943,4943,2,0,0
# D T 0/0 85.64/2 17.87/3.5 | I T 0/0 85.64/2 17.87/3.5
13716,1997,20,2,60,61,15482,0,2,0,0
# D TR 0/0 77.98/2 0/0 | I TR 0/0 77.98/2 0/0
13726,1997,20,1,62,0,10199,0,2,0,0
# D TR 0/0 77.98/2 10/0 | I TR 0/0 77.98/2 0/0
13727,1997,20,1,64,0,5099,5100,2,0,0
# D T 0/0 94.26/2 32.955/3.5 | I T 0/0 94.26/2 32.955/3.5
13728,1997,20,2,60,61,15913,0,2,0,0
# D TR 0/0 85.79/4.5 0/0 | I TR 0/0 85.79/4.5 0/0
13738,1997,20,1,62,0,10512,0,2,0,0
# D T 0/0 85.79/4.5 11.55/2.5 | I TR 0/0 85.79/4.5 0/0
13739,1997,20,1,64,0,5256,5256,2,0,0
# D T 0/0 102.88/2 48.04/3.5 | I T 0/0 102.88/2 48.04/3.5
13740,1997,20,2,60,61,16344,0,2,0,0
# D TR 0/0 99.88/4.5 0/0 | I TR 0/0 99.88/4.5 0/0
13750,1997,20,1,62,0,10825,0,2,0,0
# D T 0/0 99.88/4.5 19.375/2.5 | I TR 0/0 99.88/4.5 0/0
13751,1997,20,1,64,0,5412,5413,2,0,0
# D T 0/0 113.96/4.5 18.53/6 | I T 0/0 113.96/4.5 18.53/6
13762,1997,20,1,62,0,11138,0,2,0,0
# D T 0/0 113.96/4.5 27.2/2.5 | I T 0/0 113.96/4.5 18.53/6
13763,1997,20,1,64,0,5569,5569,2,0,0
# D T 0/0 128.05/4.5 37.31/6 | I T 0/0 128.05/4.5 37.31/6
13774,1997,20,1,62,0,11451,0,2,0,0
# D T 0/0 128.05/4.5 37.31/6 | I T 0/0 128.05/4.5 37.31/6
13775,1997,20,1,64,0,5725,5726,2,0,0
# D T 0/0 142.13/4.5 56.09/6 | I T 0/0 142.13/4.5 56.09/6
13786,1997,20,1,62,0,11764,0,2,0,0
# D T 0/0 142.13/4.5 56.09/6 | I T 0/0 142.13/4.5 56.09/6
13787,1997,20,1,64,0,5882,5882,2,0,0
# D T 0/0 156.22/4.5 74.87/6 | I T 0/0 156.22/4.5 74.87/6
13798,1997,20,1,62,0,12077,0,2,0,0
# D T 0/0 156.22/4.5 74.87/6 | I T 0/0 156.22/4.5 74.87/6
13799,1997,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 45.94/2 0/0 | I TR 0/0 45.94/2 0/0
14350,1998,20,1,62,0,8947,0,2,0,0
# D TR 0/0 45.94/2 6/0 | I TR 0/0 45.94/2 0/0
14351,1998,20,1,64,0,4473,4474,2,0,0
# D TR 0/0 45.78/2 0/0 | I TR 0/0 45.78/2 0/0
14352,1998,20,2,60,61,14189,0,2,0,0
# D TR 0/0 52.2/2 0/0 | I TR 0/0 52.2/2 0/0
14362,1998,20,1,62,0,9260,0,2,0,0
# D TR 0/0 52.2/2 6/0 | I TR 0/0 52.2/2 0/0
14363,1998,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 54.4/2 0/0 | I TR 0/0 54.4/2 0/0
14364,1998,20,2,60,61,14620,0,2,0,0
# D TR 0/0 58.46/2 0/0 | I TR 0/0 58.46/2 0/0
14374,1998,20,1,62,0,9573,0,2,0,0
# D TR 0/0 58.46/2 6/0 | I TR 0/0 58.46/2 0/0
14375,1998,20,1,64,0,4786,4787,2,0,0
# D TR 0/0 63.02/2 0/0 | I TR 0/0 63.02/2 0/0
14376,1998,20,2,60,61,15051,0,2,0,0
# D TR 0/0 64.72/2 0/0 | I TR 0/0 64.72/2 0/0
14386,1998,20,1,62,0,9886,0,2,0,0
# D TR 0/0 64.72/2 6/0 | I TR 0/0 64.72/2 0/0
14387,1998,20,1,64,0,4943,4943,2,0,0
# D T 0/0 71.64/2 3.87/3.5 | I T 0/0 71.64/2 3.87/3.5
14388,1998,20,2,60,61,15482,0,2,0,0
# D TR 0/0 70.98/2 0/0 | I TR 0/0 70.98/2 0/0
14398,1998,20,1,62,0,10199,0,2,0,0
# D TR 0/0 70.98/2 6/0 | I TR 0/0 70.98/2 0/0
14399,1998,20,1,64,0,5099,5100,2,0,0
# D T 0/0 80.26/2 18.955/3.5 | I T 0/0 80.26/2 18.955/3.5
14400,1998,20,2,60,61,15913,0,2,0,0
# D TR 0/0 77.24/2 0/0 | I TR 0/0 77.24/2 0/0
14410,1998,20,1,62,0,10512,0,2,0,0
# D TR 0/0 77.24/2 6/0 | I TR 0/0 77.24/2 0/0
14411,1998,20,1,64,0,5256,5256,2,0,0
# D T 0/0 88.88/2 34.04/3.5 | I T 0/0 88.88/2 34.04/3.5
14412,1998,20,2,60,61,16344,0,2,0,0
# D TR 0/0 84.13/4.5 0/0 | I TR 0/0 84.13/4.5 0/0
14422,1998,20,1,62,0,10825,0,2,0,0
# D T 0/0 84.13/4.5 6.625/2.5 | I TR 0/0 84.13/4.5 0/0
14423,1998,20,1,64,0,5412,5413,2,0,0
# D T 0/0 98.21/4.5 2.78/6 | I T 0/0 98.21/4.5 2.78/6
14434,1998,20,1,62,0,11138,0,2,0,0
# D T 0/0 98.21/4.5 14.45/2.5 | I T 0/0 98.21/4.5 2.78/6
14435,1998,20,1,64,0,5569,5569,2,0,0
# D T 0/0 112.3/4.5 21.56/6 | I T 0/0 112.3/4.5 21.56/6
14446,1998,20,1,62,0,11451,0,2,0,0
# D T 0/0 112.3/4.5 22.275/2.5 | I T 0/0 112.3/4.5 21.56/6
14447,1998,20,1,64,0,5725,5726,2,0,0
# D T 0/0 126.38/4.5 40.34/6 | I T 0/0 126.38/4.5 40.34/6
14458,1998,20,1,62,0,11764,0,2,0,0
# D T 0/0 126.38/4.5 40.34/6 | I T 0/0 126.38/4.5 40.34/6
14459,1998,20,1,64,0,5882,5882,2,0,0
# D T 0/0 140.47/4.5 59.12/6 | I T 0/0 140.47/4.5 59.12/6
14470,1998,20,1,62,0,12077,0,2,0,0
# D T 0/0 140.47/4.5 59.12/6 | I T 0/0 140.47/4.5 59.12/6
14471,1998,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 44.2/2 0/0 | I TR 0/0 44.2/2 0/0
15034,1999,20,1,62,0,9260,0,2,0,0
# D TR 0/0 44.2/2 0/0 | I TR 0/0 44.2/2 0/0
15035,1999,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 50.46/2 0/0 | I TR 0/0 50.46/2 0/0
15046,1999,20,1,62,0,9573,0,2,0,0
# D TR 0/0 50.46/2 0/0 | I TR 0/0 50.46/2 0/0
15047,1999,20,1,64,0,4786,4787,2,0,0
# D TR 0/0 47.02/2 0/0 | I TR 0/0 47.02/2 0/0
15048,1999,20,2,60,61,15051,0,2,0,0
# D TR 0/0 56.72/2 0/0 | I TR 0/0 56.72/2 0/0
15058,1999,20,1,62,0,9886,0,2,0,0
# D TR 0/0 56.72/2 0/0 | I TR 0/0 56.72/2 0/0
15059,1999,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 55.64/2 0/0 | I TR 0/0 55.64/2 0/0
15060,1999,20,2,60,61,15482,0,2,0,0
# D TR 0/0 62.98/2 0/0 | I TR 0/0 62.98/2 0/0
15070,1999,20,1,62,0,10199,0,2,0,0
# D TR 0/0 62.98/2 0/0 | I TR 0/0 62.98/2 0/0
15071,1999,20,1,64,0,5099,5100,2,0,0
# D T 0/0 64.26/2 2.955/3.5 | I T 0/0 64.26/2 2.955/3.5
15072,1999,20,2,60,61,15913,0,2,0,0
# D TR 0/0 69.24/2 0/0 | I TR 0/0 69.24/2 0/0
15082,1999,20,1,62,0,10512,0,2,0,0
# D TR 0/0 69.24/2 0/0 | I TR 0/0 69.24/2 0/0
15083,1999,20,1,64,0,5256,5256,2,0,0
# D T 0/0 72.88/2 18.04/3.5 | I T 0/0 72.88/2 18.04/3.5
15084,1999,20,2,60,61,16344,0,2,0,0
# D TR 0/0 75.5/2 0/0 | I TR 0/0 75.5/2 0/0
15094,1999,20,1,62,0,10825,0,2,0,0
# D TR 0/0 75.5/2 0/0 | I TR 0/0 75.5/2 0/0
15095,1999,20,1,64,0,5412,5413,2,0,0
# D T 0/0 81.5/2 33.125/3.5 | I T 0/0 81.5/2 33.125/3.5
15096,1999,20,2,60,61,16775,0,2,0,0
# D TR 0/0 81.76/2 0/0 | I TR 0/0 81.76/2 0/0
15106,1999,20,1,62,0,11138,0,2,0,0
# D TR 0/0 81.76/2 0/0 | I TR 0/0 81.76/2 0/0
15107,1999,20,1,64,0,5569,5569,2,0,0
# D T 0/0 94.3/4.5 3.56/6 | I T 0/0 94.3/4.5 3.56/6
15118,1999,20,1,62,0,11451,0,2,0,0
# D T 0/0 94.3/4.5 6.275/2.5 | I T 0/0 94.3/4.5 3.56/6
15119,1999,20,1,64,0,5725,5726,2,0,0
# D T 0/0 108.38/4.5 22.34/6 | I T 0/0 108.38/4.5 22.34/6
15130,1999,20,1,62,0,11764,0,2,0,0
# D T 0/0 108.38/4.5 22.34/6 | I T 0/0 108.38/4.5 22.34/6
15131,1999,20,1,64,0,5882,5882,2,0,0
# D T 0/0 122.47/4.5 41.12/6 | I T 0/0 122.47/4.5 41.12/6
15142,1999,20,1,62,0,12077,0,2,0,0
# D T 0/0 122.47/4.5 41.12/6 | I T 0/0 122.47/4.5 41.12/6
15143,1999,20,1,64,0,6038,6039,2,0,0
# D T 0/0 136.55/4.5 59.9/6 | I T 0/0 136.55/4.5 59.9/6
15154,1999,20,1,62,0,12390,0,2,0,0
# D T 0/0 136.55/4.5 59.9/6 | I T 0/0 136.55/4.5 59.9/6
15155,1999,20,1,64,0,6195,6195,2,0,0
# D TR 0/0 35.78/2.38 0/0 | I TR 0/0 35.78/2.38 0/0
15706,2000,20,1,62,0,9260,0,2,0,0
# D TR 0/0 40.2/2 0/0 | I TR 0/0 40.2/2 0/0
15707,2000,20,1,64,0,4630,4630,2,0,0
# D TR 0/0 43.24/2.38 0/0 | I TR 0/0 43.24/2.38 0/0
15718,2000,20,1,62,0,9573,0,2,0,0
# D TR 0/0 46.46/2 0/0 | I TR 0/0 46.46/2 0/0
15719,2000,20,1,64,0,4786,4787,2,0,0
# D TR 0/0 40.02/2 0/0 | I TR 0/0 40.02/2 0/0
15720,2000,20,2,60,61,15051,0,2,0,0
# D TR 0/0 50.7/2.38 0/0 | I TR 0/0 50.7/2.38 0/0
15730,2000,20,1,62,0,9886,0,2,0,0
# D TR 0/0 52.72/2 0/0 | I TR 0/0 52.72/2 0/0
15731,2000,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 48.64/2 0/0 | I TR 0/0 48.64/2 0/0
15732,2000,20,2,60,61,15482,0,2,0,0
# D TR 0/0 58.16/2.38 0/0 | I TR 0/0 58.16/2.38 0/0
15742,2000,20,1,62,0,10199,0,2,0,0
# D TR 0/0 58.98/2 0/0 | I TR 0/0 58.98/2 0/0
15743,2000,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 57.26/2 0/0 | I TR 0/0 57.26/2 0/0
15744,2000,20,2,60,61,15913,0,2,0,0
# D TR 0/0 65.24/2 0/0 | I TR 0/0 65.24/2 0/0
15754,2000,20,1,62,0,10512,0,2,0,0
# D TR 0/0 65.24/2 0/0 | I TR 0/0 65.24/2 0/0
15755,2000,20,1,64,0,5256,5256,2,0,0
# D T 0/0 65.88/2 11.04/3.5 | I T 0/0 65.88/2 11.04/3.5
15756,2000,20,2,60,61,16344,0,2,0,0
# D TR 0/0 71.5/2 0/0 | I TR 0/0 71.5/2 0/0
15766,2000,20,1,62,0,10825,0,2,0,0
# D TR 0/0 71.5/2 0/0 | I TR 0/0 71.5/2 0/0
15767,2000,20,1,64,0,5412,5413,2,0,0
# D T 0/0 74.5/2 26.125/3.5 | I T 0/0 74.5/2 26.125/3.5
15768,2000,20,2,60,61,16775,0,2,0,0
# D TR 0/0 77.76/2 0/0 | I TR 0/0 77.76/2 0/0
15778,2000,20,1,62,0,11138,0,2,0,0
# D TR 0/0 77.76/2 0/0 | I TR 0/0 77.76/2 0/0
15779,2000,20,1,64,0,5569,5569,2,0,0
# D T 0/0 83.12/2 41.21/3.5 | I T 0/0 83.12/2 41.21/3.5
15780,2000,20,2,60,61,17206,0,2,0,0
# D TR 0/0 85.3/4.5 0/0 | I TR 0/0 85.3/4.5 0/0
15790,2000,20,1,62,0,11451,0,2,0,0
# D T 0/0 85.3/4.5 0.275/2.5 | I TR 0/0 85.3/4.5 0/0
15791,2000,20,1,64,0,5725,5726,2,0,0
# D T 0/0 99.38/4.5 13.34/6 | I T 0/0 99.38/4.5 13.34/6
15802,2000,20,1,62,0,11764,0,2,0,0
# D T 0/0 99.38/4.5 13.34/6 | I T 0/0 99.38/4.5 13.34/6
15803,2000,20,1,64,0,5882,5882,2,0,0
# D T 0/0 113.47/4.5 32.12/6 | I T 0/0 113.47/4.5 32.12/6
15814,2000,20,1,62,0,12077,0,2,0,0
# D T 0/0 113.47/4.5 32.12/6 | I T 0/0 113.47/4.5 32.12/6
15815,2000,20,1,64,0,6038,6039,2,0,0
# D T 0/0 127.55/4.5 50.9/6 | I T 0/0 127.55/4.5 50.9/6
15826,2000,20,1,62,0,12390,0,2,0,0
# D T 0/0 127.55/4.5 50.9/6 | I T 0/0 127.55/4.5 50.9/6
15827,2000,20,1,64,0,6195,6195,2,0,0
# D T 0/0 141.64/4.5 69.68/6 | I T 0/0 141.64/4.5 69.68/6
15838,2000,20,1,62,0,12703,0,2,0,0
# D T 0/0 141.64/4.5 69.68/6 | I T 0/0 141.64/4.5 69.68/6
15839,2000,20,1,64,0,6351,6352,2,0,0
# D TR 0/0 39.12/2.38 0/0 | I TR 0/0 39.12/2.38 0/0
16390,2001,20,1,62,0,9573,0,2,0,0
# D TR 0/0 43.46/2 1/0 | I TR 0/0 43.46/2 0/0
16391,2001,20,1,64,0,4786,4787,2,0,0
# D TR 0/0 46.58/2.38 0/0 | I TR 0/0 46.58/2.38 0/0
16402,2001,20,1,62,0,9886,0,2,0,0
# D TR 0/0 49.72/2 1/0 | I TR 0/0 49.72/2 0/0
16403,2001,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 43.64/2 0/0 | I TR 0/0 43.64/2 0/0
16404,2001,20,2,60,61,15482,0,2,0,0
# D TR 0/0 54.03/2.38 0/0 | I TR 0/0 54.03/2.38 0/0
16414,2001,20,1,62,0,10199,0,2,0,0
# D TR 0/0 55.98/2 1/0 | I TR 0/0 55.98/2 0/0
16415,2001,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 52.26/2 0/0 | I TR 0/0 52.26/2 0/0
16416,2001,20,2,60,61,15913,0,2,0,0
# D TR 0/0 61.49/2.38 0/0 | I TR 0/0 61.49/2.38 0/0
16426,2001,20,1,62,0,10512,0,2,0,0
# D TR 0/0 62.24/2 1/0 | I TR 0/0 62.24/2 0/0
16427,2001,20,1,64,0,5256,5256,2,0,0
# D T 0/0 60.88/2 6.04/3.5 | I T 0/0 60.88/2 6.04/3.5
16428,2001,20,2,60,61,16344,0,2,0,0
# D TR 0/0 68.5/2 0/0 | I TR 0/0 68.5/2 0/0
16438,2001,20,1,62,0,10825,0,2,0,0
# D TR 0/0 68.5/2 1/0 | I TR 0/0 68.5/2 0/0
16439,2001,20,1,64,0,5412,5413,2,0,0
# D T 0/0 69.5/2 21.125/3.5 | I T 0/0 69.5/2 21.125/3.5
16440,2001,20,2,60,61,16775,0,2,0,0
# D TR 0/0 74.76/2 0/0 | I TR 0/0 74.76/2 0/0
16450,2001,20,1,62,0,11138,0,2,0,0
# D TR 0/0 74.76/2 1/0 | I TR 0/0 74.76/2 0/0
16451,2001,20,1,64,0,5569,5569,2,0,0
# D T 0/0 78.12/2 36.21/3.5 | I T 0/0 78.12/2 36.21/3.5
16452,2001,20,2,60,61,17206,0,2,0,0
# D TR 0/0 81.02/2 0/0 | I TR 0/0 81.02/2 0/0
16462,2001,20,1,62,0,11451,0,2,0,0
# D TR 0/0 81.02/2 1/0 | I TR 0/0 81.02/2 0/0
16463,2001,20,1,64,0,5725,5726,2,0,0
# D T 0/0 92.63/4.5 6.59/6 | I T 0/0 92.63/4.5 6.59/6
16474,2001,20,1,62,0,11764,0,2,0,0
# D T 0/0 92.63/4.5 6.59/6 | I T 0/0 92.63/4.5 6.59/6
16475,2001,20,1,64,0,5882,5882,2,0,0
# D T 0/0 106.72/4.5 25.37/6 | I T 0/0 106.72/4.5 25.37/6
16486,2001,20,1,62,0,12077,0,2,0,0
# D T 0/0 106.72/4.5 25.37/6 | I T 0/0 106.72/4.5 25.37/6
16487,2001,20,1,64,0,6038,6039,2,0,0
# D T 0/0 120.8/4.5 44.15/6 | I T 0/0 120.8/4.5 44.15/6
16498,2001,20,1,62,0,12390,0,2,0,0
# D T 0/0 120.8/4.5 44.15/6 | I T 0/0 120.8/4.5 44.15/6
16499,2001,20,1,64,0,6195,6195,2,0,0
# D T 0/0 134.89/4.5 62.93/6 | I T 0/0 134.89/4.5 62.93/6
16510,2001,20,1,62,0,12703,0,2,0,0
# D T 0/0 134.89/4.5 62.93/6 | I T 0/0 134.89/4.5 62.93/6
16511,2001,20,1,64,0,6351,6352,2,0,0
# D TR 0/0 35.14/2.38 0/0 | I TR 0/0 35.14/2.38 0/0
17062,2002,20,1,62,0,9573,0,2,0,0
# D TR 0/0 40.46/2 3/0 | I TR 0/0 40.46/2 0/0
17063,2002,20,1,64,0,4786,4787,2,0,0
# D TR 0/0 42.59/2.38 0/0 | I TR 0/0 42.59/2.38 0/0
17074,2002,20,1,62,0,9886,0,2,0,0
# D TR 0/0 46.72/2 3/0 | I TR 0/0 46.72/2 0/0
17075,2002,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 50.05/2.38 0/0* | I TR 0/0 50.05/2.38 0/0
17086,2002,20,1,62,0,10199,0,2,0,0
# D TR 0/0 52.98/2 3/0 | I TR 0/0 52.98/2 0/0
17087,2002,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 47.26/2 6/0 | I TR 0/0 47.26/2 0/0
17088,2002,20,2,60,61,15913,0,2,0,0
# D TR 0/0 57.51/2.38 0.88465/0.3825* | I TR 0/0 57.51/2.38 0/0
17098,2002,20,1,62,0,10512,0,2,0,0
# D TR 0/0 59.24/2 3/0 | I TR 0/0 59.24/2 0/0
17099,2002,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 55.88/2 6/0 | I T 0/0 55.88/2 1.04/3.5
17100,2002,20,2,60,61,16344,0,2,0,0
# D TR 0/0 64.96/2.38 2.08187/0.3825* | I TR 0/0 64.96/2.38 0/0
17110,2002,20,1,62,0,10825,0,2,0,0
# D TR 0/0 65.5/2 3/0 | I TR 0/0 65.5/2 0/0
17111,2002,20,1,64,0,5412,5413,2,0,0
# D T 0/0 64.5/2 16.125/3.5 | I T 0/0 64.5/2 16.125/3.5
17112,2002,20,2,60,61,16775,0,2,0,0
# D TR 0/0 71.76/2 3/0 | I TR 0/0 71.76/2 0/0
17122,2002,20,1,62,0,11138,0,2,0,0
# D TR 0/0 71.76/2 3/0 | I TR 0/0 71.76/2 0/0
17123,2002,20,1,64,0,5569,5569,2,0,0
# D T 0/0 73.12/2 31.21/3.5 | I T 0/0 73.12/2 31.21/3.5
17124,2002,20,2,60,61,17206,0,2,0,0
# D TR 0/0 78.02/2 3/0 | I TR 0/0 78.02/2 0/0
17134,2002,20,1,62,0,11451,0,2,0,0
# D TR 0/0 78.02/2 3/0 | I TR 0/0 78.02/2 0/0
17135,2002,20,1,64,0,5725,5726,2,0,0
# D T 0/0 84.63/4.5 3.35/2.5 | I TR 0/0 84.63/4.5 0/0
17146,2002,20,1,62,0,11764,0,2,0,0
# D T 0/0 84.63/4.5 3.35/2.5 | I TR 0/0 84.63/4.5 0/0
17147,2002,20,1,64,0,5882,5882,2,0,0
# D T 0/0 98.72/4.5 17.37/6 | I T 0/0 98.72/4.5 17.37/6
17158,2002,20,1,62,0,12077,0,2,0,0
# D T 0/0 98.72/4.5 17.37/6 | I T 0/0 98.72/4.5 17.37/6
17159,2002,20,1,64,0,6038,6039,2,0,0
# D T 0/0 112.8/4.5 36.15/6 | I T 0/0 112.8/4.5 36.15/6
17170,2002,20,1,62,0,12390,0,2,0,0
# D T 0/0 112.8/4.5 36.15/6 | I T 0/0 112.8/4.5 36.15/6
17171,2002,20,1,64,0,6195,6195,2,0,0
# D T 0/0 126.89/4.5 54.93/6 | I T 0/0 126.89/4.5 54.93/6
17182,2002,20,1,62,0,12703,0,2,0,0
# D T 0/0 126.89/4.5 54.93/6 | I T 0/0 126.89/4.5 54.93/6
17183,2002,20,1,64,0,6351,6352,2,0,0
# D TR 0/0 40.65/2.38 0/0 | I TR 0/0 40.65/2.38 0/0
17746,2003,20,1,62,0,9886,0,2,0,0
# D TR 0/0 45.72/2 4/0 | I TR 0/0 45.72/2 0/0
17747,2003,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 48.09/2.38 0.10631/0.37638 | I TR 0/0 48.09/2.38 0/0
17758,2003,20,1,62,0,10199,0,2,0,0
# D TR 0/0 51.98/2 4/0 | I TR 0/0 51.98/2 0/0
17759,2003,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 55.52/2.38 1.28465/0.37638 | I TR 0/0 55.52/2.38 0/0
17770,2003,20,1,62,0,10512,0,2,0,0
# D TR 0/0 58.24/2 4/0 | I TR 0/0 58.24/2 0/0
17771,2003,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 62.96/2.38 2.4625/0.37638 | I TR 0/0 62.96/2.38 0/0
17782,2003,20,1,62,0,10825,0,2,0,0
# D TR 0/0 64.5/2 4/0 | I TR 0/0 64.5/2 0/0
17783,2003,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 70.4/2.38 3.64084/0.37638 | I TR 0/0 70.4/2.38 0/0
17794,2003,20,1,62,0,11138,0,2,0,0
# D TR 0/0 70.76/2 4/0 | I TR 0/0 70.76/2 0/0
17795,2003,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 77.02/2 4/0 | I TR 0/0 77.02/2 0/0
17806,2003,20,1,62,0,11451,0,2,0,0
# D TR 0/0 77.02/2 4/0 | I TR 0/0 77.02/2 0/0
17807,2003,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 83.28/2 4/0 | I TR 0/0 83.28/2 0/0
17818,2003,20,1,62,0,11764,0,2,0,0
# D TR 0/0 83.28/2 4/0 | I TR 0/0 83.28/2 0/0
17819,2003,20,1,64,0,5882,5882,2,0,0
# D T 0/0 95.22/4.5 13.87/6 | I T 0/0 95.22/4.5 13.87/6
17830,2003,20,1,62,0,12077,0,2,0,0
# D T 0/0 95.22/4.5 13.87/6 | I T 0/0 95.22/4.5 13.87/6
17831,2003,20,1,64,0,6038,6039,2,0,0
# D T 0/0 109.3/4.5 32.65/6 | I T 0/0 109.3/4.5 32.65/6
17842,2003,20,1,62,0,12390,0,2,0,0
# D T 0/0 109.3/4.5 32.65/6 | I T 0/0 109.3/4.5 32.65/6
17843,2003,20,1,64,0,6195,6195,2,0,0
# D T 0/0 123.39/4.5 51.43/6 | I T 0/0 123.39/4.5 51.43/6
17854,2003,20,1,62,0,12703,0,2,0,0
# D T 0/0 123.39/4.5 51.43/6 | I T 0/0 123.39/4.5 51.43/6
17855,2003,20,1,64,0,6351,6352,2,0,0
# D TR 0/0 37.69/2.38 0/0 | I TR 0/0 37.69/2.38 0/0
18418,2004,20,1,62,0,9886,0,2,0,0
# I TR 0/0 43.72/2 0/0
18419,2004,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 45.13/2.38 0.14839/0.37638 | I TR 0/0 45.13/2.38 0/0
18430,2004,20,1,62,0,10199,0,2,0,0
# I TR 0/0 49.98/2 0/0
18431,2004,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 52.57/2.38 1.32624/0.37638 | I TR 0/0 52.57/2.38 0/0
18442,2004,20,1,62,0,10512,0,2,0,0
# I TR 0/0 56.24/2 0/0
18443,2004,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 60/2.38 2.50458/0.37638 | I TR 0/0 60/2.38 0/0
18454,2004,20,1,62,0,10825,0,2,0,0
# I TR 0/0 62.5/2 0/0
18455,2004,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 67.44/2.38 3.68242/0.37638 | I TR 0/0 67.44/2.38 0/0
18466,2004,20,1,62,0,11138,0,2,0,0
# I TR 0/0 68.76/2 0/0
18467,2004,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 74.88/2.38 4.86076/0.37638 | I TR 0/0 74.88/2.38 0/0
18478,2004,20,1,62,0,11451,0,2,0,0
# I TR 0/0 75.02/2 0/0
18479,2004,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 81.28/2 5/0 | I TR 0/0 81.28/2 0/0
18490,2004,20,1,62,0,11764,0,2,0,0
# I TR 0/0 81.28/2 0/0
18491,2004,20,1,64,0,5882,5882,2,0,0
# D T 0/0 88.22/4.5 6.87/6 | I T 0/0 88.22/4.5 6.87/6
18502,2004,20,1,62,0,12077,0,2,0,0
# I T 0/0 88.22/4.5 6.87/6
18503,2004,20,1,64,0,6038,6039,2,0,0
# D T 0/0 102.3/4.5 25.65/6 | I T 0/0 102.3/4.5 25.65/6
18514,2004,20,1,62,0,12390,0,2,0,0
# I T 0/0 102.3/4.5 25.65/6
18515,2004,20,1,64,0,6195,6195,2,0,0
# D T 0/0 116.39/4.5 44.43/6 | I T 0/0 116.39/4.5 44.43/6
18526,2004,20,1,62,0,12703,0,2,0,0
# I T 0/0 116.39/4.5 44.43/6
18527,2004,20,1,64,0,6351,6352,2,0,0
# D T 0/0 130.47/4.5 63.21/6 | I T 0/0 130.47/4.5 63.21/6
18538,2004,20,1,62,0,13016,0,2,0,0
# I T 0/0 130.47/4.5 63.21/6
18539,2004,20,1,64,0,6508,6508,2,0,0
# D TR 0/0 33.65/2.38 0/0 | I TR 0/0 33.65/2.38 0/0
19090,2005,20,1,62,0,9886,0,2,0,0
# I TR 0/0 40.72/2 0/0
19091,2005,20,1,64,0,4943,4943,2,0,0
# D TR 0/0 41.08/2.38 1.17858/0.37638* | I TR 0/0 41.08/2.38 0/0
19102,2005,20,1,62,0,10199,0,2,0,0
# I TR 0/0 46.98/2 0/0
19103,2005,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 48.52/2.38 2.35665/0.37638* | I TR 0/0 48.52/2.38 0/0
19114,2005,20,1,62,0,10512,0,2,0,0
# I TR 0/0 53.24/2 0/0
19115,2005,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 55.96/2.38 3.53472/0.37638* | I TR 0/0 55.96/2.38 0/0
19126,2005,20,1,62,0,10825,0,2,0,0
# I TR 0/0 59.5/2 0/0
19127,2005,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 63.4/2.38 4.71279/0.37638* | I TR 0/0 63.4/2.38 0/0
19138,2005,20,1,62,0,11138,0,2,0,0
# I TR 0/0 65.76/2 0/0
19139,2005,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 70.84/2.38 5.89086/0.37638* | I TR 0/0 70.84/2.38 0/0
19150,2005,20,1,62,0,11451,0,2,0,0
# I TR 0/0 72.02/2 0/0
19151,2005,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 78.27/2.38 7/0* | I TR 0/0 78.27/2.38 0/0
19162,2005,20,1,62,0,11764,0,2,0,0
# I TR 0/0 78.28/2 0/0
19163,2005,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 84.54/2 7/0 | I T 0/0 84.54/2 3.195/3.5
19174,2005,20,1,62,0,12077,0,2,0,0
# I T 0/0 84.54/2 3.195/3.5
19175,2005,20,1,64,0,6038,6039,2,0,0
# D T 0/0 93.05/4.5 16.4/6 | I T 0/0 93.05/4.5 16.4/6
19186,2005,20,1,62,0,12390,0,2,0,0
# I T 0/0 93.05/4.5 16.4/6
19187,2005,20,1,64,0,6195,6195,2,0,0
# D T 0/0 107.14/4.5 35.18/6 | I T 0/0 107.14/4.5 35.18/6
19198,2005,20,1,62,0,12703,0,2,0,0
# I T 0/0 107.14/4.5 35.18/6
19199,2005,20,1,64,0,6351,6352,2,0,0
# D T 0/0 121.22/4.5 53.96/6 | I T 0/0 121.22/4.5 53.96/6
19210,2005,20,1,62,0,13016,0,2,0,0
# I T 0/0 121.22/4.5 53.96/6
19211,2005,20,1,64,0,6508,6508,2,0,0
# D TR 0/0 36.61/2.38 1.6305/0.3825 | I TR 0/0 36.61/2.38 0/0
19774,2006,20,1,62,0,10199,0,2,0,0
# I TR 0/0 43.98/2 0/0
19775,2006,20,1,64,0,5099,5100,2,0,0
# D TR 0/0 44.07/2.38 2.828/0.3825 | I TR 0/0 44.07/2.38 0/0
19786,2006,20,1,62,0,10512,0,2,0,0
# I TR 0/0 50.24/2 0/0
19787,2006,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 51.53/2.38 4.025/0.3825 | I TR 0/0 51.53/2.38 0/0
19798,2006,20,1,62,0,10825,0,2,0,0
# I TR 0/0 56.5/2 0/0
19799,2006,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 58.98/2.38 5.2225/0.3825 | I TR 0/0 58.98/2.38 0/0
19810,2006,20,1,62,0,11138,0,2,0,0
# I TR 0/0 62.76/2 0/0
19811,2006,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 66.44/2.38 6.4195/0.3825 | I TR 0/0 66.44/2.38 0/0
19822,2006,20,1,62,0,11451,0,2,0,0
# I TR 0/0 69.02/2 0/0
19823,2006,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 73.9/2.38 7.617/0.3825 | I TR 0/0 73.9/2.38 0/0
19834,2006,20,1,62,0,11764,0,2,0,0
# I TR 0/0 75.28/2 0/0
19835,2006,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 81.35/2.38 8.814/0.3825 | I T 0/0 81.35/2.38 0.009/3.8825
19846,2006,20,1,62,0,12077,0,2,0,0
# I T 0/0 81.54/2 0.195/3.5
19847,2006,20,1,64,0,6038,6039,2,0,0
# D T 0/0 87.8/2 11.15/3.5 | I T 0/0 87.8/2 11.15/3.5
19858,2006,20,1,62,0,12390,0,2,0,0
# I T 0/0 87.8/2 11.15/3.5
19859,2006,20,1,64,0,6195,6195,2,0,0
# D T 0/0 97.89/4.5 25.93/6 | I T 0/0 97.89/4.5 25.93/6
19870,2006,20,1,62,0,12703,0,2,0,0
# I T 0/0 97.89/4.5 25.93/6
19871,2006,20,1,64,0,6351,6352,2,0,0
# D T 0/0 111.97/4.5 44.71/6 | I T 0/0 111.97/4.5 44.71/6
19882,2006,20,1,62,0,13016,0,2,0,0
# I T 0/0 111.97/4.5 44.71/6
19883,2006,20,1,64,0,6508,6508,2,0,0
# D TR 0/0 38.27/2.38 3.0335/0.3825 | I TR 0/0 38.27/2.38 0/0
20458,2007,20,1,62,0,10512,0,2,0,0
# I TR 0/0 46.24/2 0/0
20459,2007,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 45.73/2.38 4.2305/0.3825 | I TR 0/0 45.73/2.38 0/0
20470,2007,20,1,62,0,10825,0,2,0,0
# I TR 0/0 52.5/2 0/0
20471,2007,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 53.19/2.38 5.428/0.3825 | I TR 0/0 53.19/2.38 0/0
20482,2007,20,1,62,0,11138,0,2,0,0
# I TR 0/0 58.76/2 0/0
20483,2007,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 60.65/2.38 6.625/0.3825 | I TR 0/0 60.65/2.38 0/0
20494,2007,20,1,62,0,11451,0,2,0,0
# I TR 0/0 65.02/2 0/0
20495,2007,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 68.1/2.38 7.8225/0.3825 | I TR 0/0 68.1/2.38 0/0
20506,2007,20,1,62,0,11764,0,2,0,0
# I TR 0/0 71.28/2 0/0
20507,2007,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 75.56/2.38 9.0195/0.3825 | I TR 0/0 75.56/2.38 0/0
20518,2007,20,1,62,0,12077,0,2,0,0
# I TR 0/0 77.54/2 0/0
20519,2007,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 83.02/2.38 10.217/0.3825 | I T 0/0 83.02/2.38 6.367/3.8825
20530,2007,20,1,62,0,12390,0,2,0,0
# I T 0/0 83.8/2 7.15/3.5
20531,2007,20,1,64,0,6195,6195,2,0,0
# D T 0/0 90.06/2 18.105/3.5 | I T 0/0 90.06/2 18.105/3.5
20542,2007,20,1,62,0,12703,0,2,0,0
# I T 0/0 90.06/2 18.105/3.5
20543,2007,20,1,64,0,6351,6352,2,0,0
# D T 0/0 97.97/4.5 30.71/6 | I T 0/0 97.97/4.5 30.71/6
20554,2007,20,1,62,0,13016,0,2,0,0
# I T 0/0 97.97/4.5 30.71/6
20555,2007,20,1,64,0,6508,6508,2,0,0
# D T 0/0 112.06/4.5 49.49/6 | I T 0/0 112.06/4.5 49.49/6
20566,2007,20,1,62,0,13329,0,2,0,0
# I T 0/0 112.06/4.5 49.49/6
20567,2007,20,1,64,0,6664,6665,2,0,0
# D TR 0/0 35.16/2.38 3.9215/0.3825 | I TR 0/0 35.16/2.38 0/0
21130,2008,20,1,62,0,10512,0,2,0,0
# I TR 0/0 44.24/2 12.0486/0
21131,2008,20,1,64,0,5256,5256,2,0,0
# D TR 0/0 42.62/2.38 5.1185/0.3825 | I TR 0/0 42.62/2.38 0/0
21142,2008,20,1,62,0,10825,0,2,0,0
# I TR 0/0 50.5/2 15.2398/0
21143,2008,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 50.08/2.38 6.316/0.3825 | I TR 0/0 50.08/2.38 0/0
21154,2008,20,1,62,0,11138,0,2,0,0
# I TR 0/0 56.76/2 18.4104/0
21155,2008,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 57.53/2.38 7.513/0.3825 | I TR 0/0 57.53/2.38 0/0
21166,2008,20,1,62,0,11451,0,2,0,0
# I TR 0/0 63.02/2 21.6002/0
21167,2008,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 64.99/2.38 8.7105/0.3825 | I TR 0/0 64.99/2.38 0/0
21178,2008,20,1,62,0,11764,0,2,0,0
# I TR 0/0 69.28/2 24.7696/0
21179,2008,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 72.45/2.38 9.9075/0.3825 | I TR 0/0 72.45/2.38 0/0
21190,2008,20,1,62,0,12077,0,2,0,0
# I TR 0/0 75.54/2 27.9586/0
21191,2008,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 79.9/2.38 11.105/0.3825 | I T 0/0 79.9/2.38 3.255/3.8825
21202,2008,20,1,62,0,12390,0,2,0,0
# I TR 0/0 81.8/2 31.1268/0
21203,2008,20,1,64,0,6195,6195,2,0,0
# D T 0/0 87.36/2.38 15.407/3.8825 | I T 0/0 87.36/2.38 15.407/3.8825
21214,2008,20,1,62,0,12703,0,2,0,0
# I TR 0/0 88.06/2 34.3148/0
21215,2008,20,1,64,0,6351,6352,2,0,0
# D T 0/0 94.32/2 27.06/3.5 | I T 0/0 94.32/2 27.06/3.5
21226,2008,20,1,62,0,13016,0,2,0,0
# I TR 0/0 94.32/2 37.4822/0
21227,2008,20,1,64,0,6508,6508,2,0,0
# D T 0/0 105.06/4.5 42.49/6 | I T 0/0 105.06/4.5 42.49/6
21238,2008,20,1,62,0,13329,0,2,0,0
# I T 0/0 105.06/4.5 45.144/2.5
21239,2008,20,1,64,0,6664,6665,2,0,0
# D TR 0/0 37.49/2.31 7.9864/0.306 | I TR 0/0 37.49/2.31 0/0
21814,2009,20,1,62,0,10825,0,2,0,0
# I TR 0/0 45.5/2 13.1848/0
21815,2009,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 44.7/2.31 8.944/0.306 | I TR 0/0 44.7/2.31 0/0
21826,2009,20,1,62,0,11138,0,2,0,0
# I TR 0/0 51.76/2 16.3588/0
21827,2009,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 51.92/2.31 9.902/0.306 | I TR 0/0 51.92/2.31 0/0
21838,2009,20,1,62,0,11451,0,2,0,0
# I TR 0/0 58.02/2 19.5524/0
21839,2009,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 59.14/2.31 10.8596/0.306 | I TR 0/0 59.14/2.31 0/0
21850,2009,20,1,62,0,11764,0,2,0,0
# I TR 0/0 64.28/2 22.7254/0
21851,2009,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 66.36/2.31 11.8176/0.306 | I TR 0/0 66.36/2.31 0/0
21862,2009,20,1,62,0,12077,0,2,0,0
# I TR 0/0 70.54/2 25.918/0
21863,2009,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 73.58/2.31 12.7752/0.306 | I TR 0/0 73.58/2.31 0/0
21874,2009,20,1,62,0,12390,0,2,0,0
# I TR 0/0 76.8/2 29.09/0
21875,2009,20,1,64,0,6195,6195,2,0,0
# D TR 0/0 80.79/2.31 13.7328/0.306 | I T 0/0 80.79/2.31 8.8378/3.806
21886,2009,20,1,62,0,12703,0,2,0,0
# I TR 0/0 83.06/2 32.2816/0
21887,2009,20,1,64,0,6351,6352,2,0,0
# D T 0/0 88.01/2.31 20.7508/3.806 | I T 0/0 88.01/2.31 20.7508/3.806
21898,2009,20,1,62,0,13016,0,2,0,0
# I TR 0/0 89.32/2 35.4528/0
21899,2009,20,1,64,0,6508,6508,2,0,0
# D T 0/0 95.23/2.31 32.6634/3.806 | I T 0/0 95.23/2.31 32.6634/3.806
21910,2009,20,1,62,0,13329,0,2,0,0
# I TR 0/0 95.58/2 38.6434/0
21911,2009,20,1,64,0,6664,6665,2,0,0
# D T 0/0 102.89/4.5 45.02/6 | I T 0/0 102.89/4.5 45.02/6
21922,2009,20,1,62,0,13642,0,2,0,0
# I T 0/0 102.89/4.5 45.02/6
21923,2009,20,1,64,0,6821,6821,2,0,0
# D TR 0/0 37.46/2.31 7.9556/0.306 | I TR 0/0 37.46/2.31 0/0
22486,2010,20,1,62,0,10825,0,2,0,0
# I TR 0/0 45.5/2 13.633/0
22487,2010,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 44.67/2.31 8.9136/0.306 | I TR 0/0 44.67/2.31 0/0
22498,2010,20,1,62,0,11138,0,2,0,0
# I TR 0/0 51.76/2 16.804/0
22499,2010,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 51.89/2.31 9.8712/0.306 | I TR 0/0 51.89/2.31 0/0
22510,2010,20,1,62,0,11451,0,2,0,0
# I TR 0/0 58.02/2 19.9942/0
22511,2010,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 59.11/2.31 10.8292/0.306 | I TR 0/0 59.11/2.31 0/0
22522,2010,20,1,62,0,11764,0,2,0,0
# I TR 0/0 64.28/2 23.1636/0
22523,2010,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 66.33/2.31 11.7868/0.306 | I TR 0/0 66.33/2.31 0/0
22534,2010,20,1,62,0,12077,0,2,0,0
# I TR 0/0 70.54/2 26.3526/0
22535,2010,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 73.54/2.31 12.7448/0.306 | I TR 0/0 73.54/2.31 0/0
22546,2010,20,1,62,0,12390,0,2,0,0
# I TR 0/0 76.8/2 29.521/0
22547,2010,20,1,64,0,6195,6195,2,0,0
# D TR 0/0 80.76/2.31 13.7024/0.306 | I T 0/0 80.76/2.31 8.8074/3.806
22558,2010,20,1,62,0,12703,0,2,0,0
# I TR 0/0 83.06/2 32.7088/0
22559,2010,20,1,64,0,6351,6352,2,0,0
# D T 0/0 87.98/2.31 20.72/3.806 | I T 0/0 87.98/2.31 20.72/3.806
22570,2010,20,1,62,0,13016,0,2,0,0
# I TR 0/0 89.32/2 35.876/0
22571,2010,20,1,64,0,6508,6508,2,0,0
# D T 0/0 95.2/2.31 32.633/3.806 | I T 0/0 95.2/2.31 32.633/3.806
22582,2010,20,1,62,0,13329,0,2,0,0
# I TR 0/0 95.58/2 39.0626/0
22583,2010,20,1,64,0,6664,6665,2,0,0
# D T 0/0 105.39/4.5 47.52/6 | I T 0/0 105.39/4.5 47.52/6
22594,2010,20,1,62,0,13642,0,2,0,0
# I T 0/0 105.39/4.5 47.52/6
22595,2010,20,1,64,0,6821,6821,2,0,0
# D TR 0/0 32.67/2.38 6.174/0.3825 | I TR 0/0 32.67/2.38 0/0
23158,2011,20,1,62,0,10825,0,2,0,0
# I TR 0/0 43.5/2 12.6196/0
23159,2011,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 40.13/2.38 7.371/0.3825 | I TR 0/0 40.13/2.38 0/0
23170,2011,20,1,62,0,11138,0,2,0,0
# I TR 0/0 49.76/2 15.7908/0
23171,2011,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 47.59/2.38 8.5685/0.3825 | I TR 0/0 47.59/2.38 0/0
23182,2011,20,1,62,0,11451,0,2,0,0
# I TR 0/0 56.02/2 18.9814/0
23183,2011,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 55.05/2.38 9.7655/0.3825 | I TR 0/0 55.05/2.38 0/0
23194,2011,20,1,62,0,11764,0,2,0,0
# I TR 0/0 62.28/2 22.1514/0
23195,2011,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 62.5/2.38 10.963/0.3825 | I TR 0/0 62.5/2.38 0/0
23206,2011,20,1,62,0,12077,0,2,0,0
# I TR 0/0 68.54/2 25.3406/0
23207,2011,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 69.96/2.38 12.16/0.3825 | I TR 0/0 69.96/2.38 0/0
23218,2011,20,1,62,0,12390,0,2,0,0
# I TR 0/0 74.8/2 28.5094/0
23219,2011,20,1,64,0,6195,6195,2,0,0
# D TR 0/0 77.42/2.38 13.357/0.3825 | I T 0/0 77.42/2.38 5.462/3.8825
23230,2011,20,1,62,0,12703,0,2,0,0
# I TR 0/0 81.06/2 31.6974/0
23231,2011,20,1,64,0,6351,6352,2,0,0
# D T 0/0 84.87/2.38 17.6145/3.8825 | I T 0/0 84.87/2.38 17.6145/3.8825
23242,2011,20,1,62,0,13016,0,2,0,0
# I TR 0/0 87.32/2 34.865/0
23243,2011,20,1,64,0,6508,6508,2,0,0
# D T 0/0 92.33/2.38 29.7665/3.8825 | I T 0/0 92.33/2.38 29.7665/3.8825
23254,2011,20,1,62,0,13329,0,2,0,0
# I TR 0/0 93.58/2 38.052/0
23255,2011,20,1,64,0,6664,6665,2,0,0
# D T 0/0 99.79/2.38 41.919/3.8825 | I T 0/0 99.79/2.38 41.919/3.8825
23266,2011,20,1,62,0,13642,0,2,0,0
# I T 0/0 99.84/2 41.97/3.5
23267,2011,20,1,64,0,6821,6821,2,0,0
# D TR 0/0 28.51/2.38 6.93537/0.3825* | I TR 0/0 28.51/2.38 0/0
23830,2012,20,1,62,0,10825,0,2,0,0
# I TR 0/0 40.5/2 11.8922/0
23831,2012,20,1,64,0,5412,5413,2,0,0
# D TR 0/0 35.97/2.38 8.1326/0.3825* | I TR 0/0 35.97/2.38 0/0
23842,2012,20,1,62,0,11138,0,2,0,0
# I TR 0/0 46.76/2 15.066/0
23843,2012,20,1,64,0,5569,5569,2,0,0
# D TR 0/0 43.43/2.38 9.32982/0.3825* | I TR 0/0 43.43/2.38 0/0
23854,2012,20,1,62,0,11451,0,2,0,0
# I TR 0/0 53.02/2 18.259/0
23855,2012,20,1,64,0,5725,5726,2,0,0
# D TR 0/0 50.88/2.38 10.52705/0.3825* | I TR 0/0 50.88/2.38 0/0
23866,2012,20,1,62,0,11764,0,2,0,0
# I TR 0/0 59.28/2 21.4314/0
23867,2012,20,1,64,0,5882,5882,2,0,0
# D TR 0/0 58.34/2.38 11.72427/0.3825* | I TR 0/0 58.34/2.38 0/0
23878,2012,20,1,62,0,12077,0,2,0,0
# I TR 0/0 65.54/2 24.623/0
23879,2012,20,1,64,0,6038,6039,2,0,0
# D TR 0/0 65.8/2.38 12.9215/0.3825* | I TR 0/0 65.8/2.38 0/0
23890,2012,20,1,62,0,12390,0,2,0,0
# I TR 0/0 71.8/2 27.794/0
23891,2012,20,1,64,0,6195,6195,2,0,0
# D TR 0/0 73.26/2.38 14.11873/0.3825* | I T 0/0 73.26/2.38 1.22373/3.8825*
23902,2012,20,1,62,0,12703,0,2,0,0
# I TR 0/0 78.06/2 30.9844/0
23903,2012,20,1,64,0,6351,6352,2,0,0
# D TR 0/0 80.71/2.38 15.31595/0.3825* | I T 0/0 80.71/2.38 13.37595/3.8825*
23914,2012,20,1,62,0,13016,0,2,0,0
# I TR 0/0 84.32/2 34.1542/0
23915,2012,20,1,64,0,6508,6508,2,0,0
# D T 0/0 88.17/2.38 25.52817/3.8825* | I T 0/0 88.17/2.38 25.52817/3.8825*
23926,2012,20,1,62,0,13329,0,2,0,0
# I TR 0/0 90.58/2 37.3434/0
23927,2012,20,1,64,0,6664,6665,2,0,0
# D T 0/0 95.63/2.38 37.6804/3.8825* | I T 0/0 95.63/2.38 37.6804/3.8825*
23938,2012,20,1,62,0,13642,0,2,0,0
# I TR 0/0 96.84/2 40.512/0
23939,2012,20,1,64,0,6821,6821,2,0,0
# D T 0/0 104.46/4.88 51.20762/6.3825* | I T 0/0 104.46/4.88 51.20762/6.3825*
23950,2012,20,1,62,0,13955,0,2,0,0
# I T 0/0 104.48/4.5 51.3/6
23951,2012,20,1,64,0,6977,6978,2,0,0
# D TR 0/0 0.46/6.5 0/0 | I TR 0/0 0.46/6.5 0/0
24670,2013,20,1,62,0,15207,0,2,0,0
# I TR 0/0 0.46/6.5 0/0
24671,2013,20,1,64,0,7603,7604,2,0,0
# D TR 0/0 20.8/6.5 0/0 | I TR 0/0 20.8/6.5 0/0
24682,2013,20,1,62,0,15520,0,2,0,0
# I TR 0/0 20.8/6.5 0/0
24683,2013,20,1,64,0,7760,7760,2,0,0
# D T 0/0 41.15/6.5 16.14/8 | I T 0/0 41.15/6.5 16.14/8
24694,2013,20,1,62,0,15833,0,2,0,0
# I T 0/0 41.15/6.5 16.14/8
24695,2013,20,1,64,0,7916,7917,2,0,0
# D TR 0/0 11.05/6.5 0/0 | I TR 0/0 11.05/6.5 0/0
25354,2014,20,1,62,0,15520,0,2,0,0
# I TR 0/0 11.05/6.5 0/0
25355,2014,20,1,64,0,7760,7760,2,0,0
# D T 0/0 31.4/6.5 6.39/8 | I T 0/0 31.4/6.5 6.39/8
25366,2014,20,1,62,0,15833,0,2,0,0
# I T 0/0 31.4/6.5 6.39/8
25367,2014,20,1,64,0,7916,7917,2,0,0
# D TR 0/0 1.3/6.5 0/0 | I TR 0/0 1.3/6.5 0/0
26026,2015,20,1,62,0,15520,0,2,0,0
# I TR 0/0 1.3/6.5 0/0
26027,2015,20,1,64,0,7760,7760,2,0,0
# D TR 0/0 21.65/6.5 0/0 | I TR 0/0 21.65/6.5 0/0
26038,2015,20,1,62,0,15833,0,2,0,0
# I TR 0/0 21.65/6.5 0/0
26039,2015,20,1,64,0,7916,7917,2,0,0
```

</details>

## Itemized federal returns

<details>
<summary>Federal itemization comparisons by return</summary>

In the 374 changes from #346 with 51=2, these federal liabilities
are farther from the conditional reference than main (M) or #346 (B).
Each comment gives main / #346 / revised and substituted / reference.
The first substitution is #203 through 1997, then #394. The reference
uses displayed gross tax and EIC, so allow a cent on the net.

```csv
taxsimid,year,state,mstat,page,sage,pwages,ltcg,idtl,opt1,opt1v
# B 1399.05 / 1397.86 / 1399.05 / 898.575
8276,1989,20,2,72,60,13327,0,2,51,2
# B 1399.05 / 1397.86 / 1399.05 / 898.575
8277,1989,20,2,66,55,0,13327,2,51,2
# B 1463.7 / 1460.25 / 1463.7 / 995.550
8288,1989,20,2,72,60,13758,0,2,51,2
# B 1463.7 / 1460.25 / 1463.7 / 995.550
8289,1989,20,2,66,55,0,13758,2,51,2
# B 1528.35 / 1522.63 / 1528.26 / 1092.435
8300,1989,20,2,72,60,14189,0,2,51,2
# B 1528.35 / 1522.63 / 1528.26 / 1092.435
8301,1989,20,2,66,55,0,14189,2,51,2
# B 1593 / 1585.02 / 1590.65 / 1187.150
8312,1989,20,2,72,60,14620,0,2,51,2
# B 1593 / 1585.02 / 1590.65 / 1187.150
8313,1989,20,2,66,55,0,14620,2,51,2
# B 1657.65 / 1647.41 / 1653.03 / 1281.855
8324,1989,20,2,72,60,15051,0,2,51,2
# B 1657.65 / 1647.41 / 1653.03 / 1281.855
8325,1989,20,2,66,55,0,15051,2,51,2
# B 1722.3 / 1709.79 / 1715.42 / 1376.570
8336,1989,20,2,72,60,15482,0,2,51,2
# B 1722.3 / 1709.79 / 1715.42 / 1376.570
8337,1989,20,2,66,55,0,15482,2,51,2
# B 1786.95 / 1772.18 / 1777.81 / 1471.285
8348,1989,20,2,72,60,15913,0,2,51,2
# B 1786.95 / 1772.18 / 1777.81 / 1471.285
8349,1989,20,2,66,55,0,15913,2,51,2
# B 1851.6 / 1834.57 / 1840.19 / 1565.990
8360,1989,20,2,72,60,16344,0,2,51,2
# B 1851.6 / 1834.57 / 1840.19 / 1565.990
8361,1989,20,2,66,55,0,16344,2,51,2
# B 1916.25 / 1896.96 / 1902.58 / 1660.705
8372,1989,20,2,72,60,16775,0,2,51,2
# B 1916.25 / 1896.96 / 1902.58 / 1660.705
8373,1989,20,2,66,55,0,16775,2,51,2
# B 1980.9 / 1959.34 / 1964.97 / 1755.420
8384,1989,20,2,72,60,17206,0,2,51,2
# B 1980.9 / 1959.34 / 1964.97 / 1755.420
8385,1989,20,2,66,55,0,17206,2,51,2
# B 2045.55 / 2022.04 / 2027.36 / 1850.135
8396,1989,20,2,72,60,17637,0,2,51,2
# B 2045.55 / 2022.04 / 2027.36 / 1850.135
8397,1989,20,2,66,55,0,17637,2,51,2
# B 2110.2 / 2084.39 / 2088.74 / 1943.840
8408,1989,20,2,72,60,18068,0,2,51,2
# B 2110.2 / 2084.39 / 2088.74 / 1943.840
8409,1989,20,2,66,55,0,18068,2,51,2
# B 2174.85 / 2146.13 / 2149.51 / 2036.935
8420,1989,20,2,72,60,18499,0,2,51,2
# B 2174.85 / 2146.13 / 2149.51 / 2036.935
8421,1989,20,2,66,55,0,18499,2,51,2
# B 2239.5 / 2207.87 / 2210.28 / 2130.030
8432,1989,20,2,72,60,18930,0,2,51,2
# B 2239.5 / 2207.87 / 2210.28 / 2130.030
8433,1989,20,2,66,55,0,18930,2,51,2
# B 2304.15 / 2269.61 / 2271.05 / 2223.125
8444,1989,20,2,72,60,19361,0,2,51,2
# B 2304.15 / 2269.61 / 2271.05 / 2223.125
8445,1989,20,2,66,55,0,19361,2,51,2
# B 2368.8 / 2331.35 / 2331.82 / 2316.220
8456,1989,20,2,72,60,19792,0,2,51,2
# B 2368.8 / 2331.35 / 2331.82 / 2316.220
8457,1989,20,2,66,55,0,19792,2,51,2
# B 1448.7 / 1446.45 / 1448.7 / 980.550
8960,1990,20,2,72,60,13758,0,2,51,2
# B 1448.7 / 1446.45 / 1448.7 / 980.550
8961,1990,20,2,66,55,0,13758,2,51,2
# B 1513.35 / 1508.83 / 1513.35 / 1077.525
8972,1990,20,2,72,60,14189,0,2,51,2
# B 1513.35 / 1508.83 / 1513.35 / 1077.525
8973,1990,20,2,66,55,0,14189,2,51,2
# B 1578 / 1571.22 / 1576.85 / 1173.350
8984,1990,20,2,72,60,14620,0,2,51,2
# B 1578 / 1571.22 / 1576.85 / 1173.350
8985,1990,20,2,66,55,0,14620,2,51,2
# B 1642.65 / 1633.61 / 1639.23 / 1268.055
8996,1990,20,2,72,60,15051,0,2,51,2
# B 1642.65 / 1633.61 / 1639.23 / 1268.055
8997,1990,20,2,66,55,0,15051,2,51,2
# B 1707.3 / 1695.99 / 1701.62 / 1362.770
9008,1990,20,2,72,60,15482,0,2,51,2
# B 1707.3 / 1695.99 / 1701.62 / 1362.770
9009,1990,20,2,66,55,0,15482,2,51,2
# B 1771.95 / 1758.38 / 1764.01 / 1457.485
9020,1990,20,2,72,60,15913,0,2,51,2
# B 1771.95 / 1758.38 / 1764.01 / 1457.485
9021,1990,20,2,66,55,0,15913,2,51,2
# B 1836.6 / 1820.77 / 1826.39 / 1552.190
9032,1990,20,2,72,60,16344,0,2,51,2
# B 1836.6 / 1820.77 / 1826.39 / 1552.190
9033,1990,20,2,66,55,0,16344,2,51,2
# B 1901.25 / 1883.16 / 1888.78 / 1646.905
9044,1990,20,2,72,60,16775,0,2,51,2
# B 1901.25 / 1883.16 / 1888.78 / 1646.905
9045,1990,20,2,66,55,0,16775,2,51,2
# B 1965.9 / 1945.54 / 1951.17 / 1741.620
9056,1990,20,2,72,60,17206,0,2,51,2
# B 1965.9 / 1945.54 / 1951.17 / 1741.620
9057,1990,20,2,66,55,0,17206,2,51,2
# B 2030.55 / 2008.24 / 2013.56 / 1836.335
9068,1990,20,2,72,60,17637,0,2,51,2
# B 2030.55 / 2008.24 / 2013.56 / 1836.335
9069,1990,20,2,66,55,0,17637,2,51,2
# B 2095.2 / 2071.6 / 2075.94 / 1931.040
9080,1990,20,2,72,60,18068,0,2,51,2
# B 2095.2 / 2071.6 / 2075.94 / 1931.040
9081,1990,20,2,66,55,0,18068,2,51,2
# B 2159.85 / 2134.21 / 2137.58 / 2025.005
9092,1990,20,2,72,60,18499,0,2,51,2
# B 2159.85 / 2134.21 / 2137.58 / 2025.005
9093,1990,20,2,66,55,0,18499,2,51,2
# B 2224.5 / 2195.95 / 2198.36 / 2118.110
9104,1990,20,2,72,60,18930,0,2,51,2
# B 2224.5 / 2195.95 / 2198.36 / 2118.110
9105,1990,20,2,66,55,0,18930,2,51,2
# B 2289.15 / 2257.69 / 2259.13 / 2211.205
9116,1990,20,2,72,60,19361,0,2,51,2
# B 2289.15 / 2257.69 / 2259.13 / 2211.205
9117,1990,20,2,66,55,0,19361,2,51,2
# B 2353.8 / 2319.43 / 2319.9 / 2304.300
9128,1990,20,2,72,60,19792,0,2,51,2
# B 2353.8 / 2319.43 / 2319.9 / 2304.300
9129,1990,20,2,66,55,0,19792,2,51,2
# B 1418.7 / 1417.01 / 1418.7 / 950.550
9632,1991,20,2,72,60,13758,0,2,51,2
# B 1418.7 / 1417.01 / 1418.7 / 950.550
9633,1991,20,2,66,55,0,13758,2,51,2
# B 1483.35 / 1479.34 / 1483.35 / 1047.525
9644,1991,20,2,72,60,14189,0,2,51,2
# B 1483.35 / 1479.34 / 1483.35 / 1047.525
9645,1991,20,2,66,55,0,14189,2,51,2
# B 1548 / 1541.66 / 1547.28 / 1143.780
9656,1991,20,2,72,60,14620,0,2,51,2
# B 1548 / 1541.66 / 1547.28 / 1143.780
9657,1991,20,2,66,55,0,14620,2,51,2
# B 1612.65 / 1603.98 / 1609.61 / 1238.435
9668,1991,20,2,72,60,15051,0,2,51,2
# B 1612.65 / 1603.98 / 1609.61 / 1238.435
9669,1991,20,2,66,55,0,15051,2,51,2
# B 1677.3 / 1666.3 / 1671.93 / 1333.080
9680,1991,20,2,72,60,15482,0,2,51,2
# B 1677.3 / 1666.3 / 1671.93 / 1333.080
9681,1991,20,2,66,55,0,15482,2,51,2
# B 1741.95 / 1728.63 / 1734.25 / 1427.725
9692,1991,20,2,72,60,15913,0,2,51,2
# B 1741.95 / 1728.63 / 1734.25 / 1427.725
9693,1991,20,2,66,55,0,15913,2,51,2
# B 1806.6 / 1790.95 / 1796.58 / 1522.380
9704,1991,20,2,72,60,16344,0,2,51,2
# B 1806.6 / 1790.95 / 1796.58 / 1522.380
9705,1991,20,2,66,55,0,16344,2,51,2
# B 1871.25 / 1853.27 / 1858.9 / 1617.025
9716,1991,20,2,72,60,16775,0,2,51,2
# B 1871.25 / 1853.27 / 1858.9 / 1617.025
9717,1991,20,2,66,55,0,16775,2,51,2
# B 1935.9 / 1915.6 / 1921.22 / 1711.670
9728,1991,20,2,72,60,17206,0,2,51,2
# B 1935.9 / 1915.6 / 1921.22 / 1711.670
9729,1991,20,2,66,55,0,17206,2,51,2
# B 2000.55 / 1978.23 / 1983.54 / 1806.315
9740,1991,20,2,72,60,17637,0,2,51,2
# B 2000.55 / 1978.23 / 1983.54 / 1806.315
9741,1991,20,2,66,55,0,17637,2,51,2
# B 2065.2 / 2041.52 / 2045.87 / 1900.970
9752,1991,20,2,72,60,18068,0,2,51,2
# B 2065.2 / 2041.52 / 2045.87 / 1900.970
9753,1991,20,2,66,55,0,18068,2,51,2
# B 2129.85 / 2104.81 / 2108.19 / 1995.615
9764,1991,20,2,72,60,18499,0,2,51,2
# B 2129.85 / 2104.81 / 2108.19 / 1995.615
9765,1991,20,2,66,55,0,18499,2,51,2
# B 2194.5 / 2167.63 / 2170.04 / 2089.790
9776,1991,20,2,72,60,18930,0,2,51,2
# B 2194.5 / 2167.63 / 2170.04 / 2089.790
9777,1991,20,2,66,55,0,18930,2,51,2
# B 2259.15 / 2229.22 / 2230.66 / 2182.735
9788,1991,20,2,72,60,19361,0,2,51,2
# B 2259.15 / 2229.22 / 2230.66 / 2182.735
9789,1991,20,2,66,55,0,19361,2,51,2
# B 2323.8 / 2290.82 / 2291.29 / 2275.690
9800,1991,20,2,72,60,19792,0,2,51,2
# B 2323.8 / 2290.82 / 2291.29 / 2275.690
9801,1991,20,2,66,55,0,19792,2,51,2
# B 1373.7 / 1373.12 / 1373.7 / 905.550
10304,1992,20,2,72,60,13758,0,2,51,2
# B 1373.7 / 1373.12 / 1373.7 / 905.550
10305,1992,20,2,66,55,0,13758,2,51,2
# B 1438.35 / 1435.44 / 1438.35 / 1002.525
10316,1992,20,2,72,60,14189,0,2,51,2
# B 1438.35 / 1435.44 / 1438.35 / 1002.525
10317,1992,20,2,66,55,0,14189,2,51,2
# B 1503 / 1497.76 / 1503 / 1099.500
10328,1992,20,2,72,60,14620,0,2,51,2
# B 1503 / 1497.76 / 1503 / 1099.500
10329,1992,20,2,66,55,0,14620,2,51,2
# B 1567.65 / 1560.08 / 1565.71 / 1194.535
10340,1992,20,2,72,60,15051,0,2,51,2
# B 1567.65 / 1560.08 / 1565.71 / 1194.535
10341,1992,20,2,66,55,0,15051,2,51,2
# B 1632.3 / 1622.41 / 1628.03 / 1289.180
10352,1992,20,2,72,60,15482,0,2,51,2
# B 1632.3 / 1622.41 / 1628.03 / 1289.180
10353,1992,20,2,66,55,0,15482,2,51,2
# B 1696.95 / 1684.73 / 1690.35 / 1383.825
10364,1992,20,2,72,60,15913,0,2,51,2
# B 1696.95 / 1684.73 / 1690.35 / 1383.825
10365,1992,20,2,66,55,0,15913,2,51,2
# B 1761.6 / 1747.05 / 1752.68 / 1478.480
10376,1992,20,2,72,60,16344,0,2,51,2
# B 1761.6 / 1747.05 / 1752.68 / 1478.480
10377,1992,20,2,66,55,0,16344,2,51,2
# B 1826.25 / 1809.38 / 1815 / 1573.125
10388,1992,20,2,72,60,16775,0,2,51,2
# B 1826.25 / 1809.38 / 1815 / 1573.125
10389,1992,20,2,66,55,0,16775,2,51,2
# B 1890.9 / 1871.7 / 1877.32 / 1667.770
10400,1992,20,2,72,60,17206,0,2,51,2
# B 1890.9 / 1871.7 / 1877.32 / 1667.770
10401,1992,20,2,66,55,0,17206,2,51,2
# B 1955.55 / 1934.33 / 1939.65 / 1762.425
10412,1992,20,2,72,60,17637,0,2,51,2
# B 1955.55 / 1934.33 / 1939.65 / 1762.425
10413,1992,20,2,66,55,0,17637,2,51,2
# B 2020.2 / 1997.62 / 2001.97 / 1857.070
10424,1992,20,2,72,60,18068,0,2,51,2
# B 2020.2 / 1997.62 / 2001.97 / 1857.070
10425,1992,20,2,66,55,0,18068,2,51,2
# B 2084.85 / 2060.91 / 2064.29 / 1951.715
10436,1992,20,2,72,60,18499,0,2,51,2
# B 2084.85 / 2060.91 / 2064.29 / 1951.715
10437,1992,20,2,66,55,0,18499,2,51,2
# B 2149.5 / 2124.21 / 2126.61 / 2046.360
10448,1992,20,2,72,60,18930,0,2,51,2
# B 2149.5 / 2124.21 / 2126.61 / 2046.360
10449,1992,20,2,66,55,0,18930,2,51,2
# B 2214.15 / 2186.7 / 2188.14 / 2140.215
10460,1992,20,2,72,60,19361,0,2,51,2
# B 2214.15 / 2186.7 / 2188.14 / 2140.215
10461,1992,20,2,66,55,0,19361,2,51,2
# B 2278.8 / 2248.3 / 2248.77 / 2233.170
10472,1992,20,2,72,60,19792,0,2,51,2
# B 2278.8 / 2248.3 / 2248.77 / 2233.170
10473,1992,20,2,66,55,0,19792,2,51,2
# B 1423.35 / 1421.53 / 1423.35 / 987.525
10988,1993,20,2,72,60,14189,0,2,51,2
# B 1423.35 / 1421.53 / 1423.35 / 987.525
10989,1993,20,2,66,55,0,14189,2,51,2
# B 1488 / 1483.92 / 1488 / 1084.500
11000,1993,20,2,72,60,14620,0,2,51,2
# B 1488 / 1483.92 / 1488 / 1084.500
11001,1993,20,2,66,55,0,14620,2,51,2
# B 1552.65 / 1546.31 / 1551.93 / 1180.755
11012,1993,20,2,72,60,15051,0,2,51,2
# B 1552.65 / 1546.31 / 1551.93 / 1180.755
11013,1993,20,2,66,55,0,15051,2,51,2
# B 1617.3 / 1608.69 / 1614.32 / 1275.470
11024,1993,20,2,72,60,15482,0,2,51,2
# B 1617.3 / 1608.69 / 1614.32 / 1275.470
11025,1993,20,2,66,55,0,15482,2,51,2
# B 1681.95 / 1671.08 / 1676.71 / 1370.185
11036,1993,20,2,72,60,15913,0,2,51,2
# B 1681.95 / 1671.08 / 1676.71 / 1370.185
11037,1993,20,2,66,55,0,15913,2,51,2
# B 1746.6 / 1733.47 / 1739.09 / 1464.890
11048,1993,20,2,72,60,16344,0,2,51,2
# B 1746.6 / 1733.47 / 1739.09 / 1464.890
11049,1993,20,2,66,55,0,16344,2,51,2
# B 1811.25 / 1795.86 / 1801.48 / 1559.605
11060,1993,20,2,72,60,16775,0,2,51,2
# B 1811.25 / 1795.86 / 1801.48 / 1559.605
11061,1993,20,2,66,55,0,16775,2,51,2
# B 1875.9 / 1858.24 / 1863.87 / 1654.320
11072,1993,20,2,72,60,17206,0,2,51,2
# B 1875.9 / 1858.24 / 1863.87 / 1654.320
11073,1993,20,2,66,55,0,17206,2,51,2
# B 1940.55 / 1920.94 / 1926.26 / 1749.035
11084,1993,20,2,72,60,17637,0,2,51,2
# B 1940.55 / 1920.94 / 1926.26 / 1749.035
11085,1993,20,2,66,55,0,17637,2,51,2
# B 2005.2 / 1984.3 / 1988.64 / 1843.740
11096,1993,20,2,72,60,18068,0,2,51,2
# B 2005.2 / 1984.3 / 1988.64 / 1843.740
11097,1993,20,2,66,55,0,18068,2,51,2
# B 2069.85 / 2047.65 / 2051.03 / 1938.455
11108,1993,20,2,72,60,18499,0,2,51,2
# B 2069.85 / 2047.65 / 2051.03 / 1938.455
11109,1993,20,2,66,55,0,18499,2,51,2
# B 2134.5 / 2111.01 / 2113.42 / 2033.170
11120,1993,20,2,72,60,18930,0,2,51,2
# B 2134.5 / 2111.01 / 2113.42 / 2033.170
11121,1993,20,2,66,55,0,18930,2,51,2
# B 2199.15 / 2174.33 / 2175.76 / 2127.835
11132,1993,20,2,72,60,19361,0,2,51,2
# B 2199.15 / 2174.33 / 2175.76 / 2127.835
11133,1993,20,2,66,55,0,19361,2,51,2
# B 2263.8 / 2236.07 / 2236.53 / 2220.930
11144,1993,20,2,72,60,19792,0,2,51,2
# B 2263.8 / 2236.07 / 2236.53 / 2220.930
11145,1993,20,2,66,55,0,19792,2,51,2
# B 1393.35 / 1392.13 / 1393.35 / 957.525
11660,1994,20,2,72,60,14189,0,2,51,2
# B 1393.35 / 1392.13 / 1393.35 / 957.525
11661,1994,20,2,66,55,0,14189,2,51,2
# B 1458 / 1454.52 / 1458 / 1054.500
11672,1994,20,2,72,60,14620,0,2,51,2
# B 1458 / 1454.52 / 1458 / 1054.500
11673,1994,20,2,66,55,0,14620,2,51,2
# B 1522.65 / 1516.91 / 1522.53 / 1151.355
11684,1994,20,2,72,60,15051,0,2,51,2
# B 1522.65 / 1516.91 / 1522.53 / 1151.355
11685,1994,20,2,66,55,0,15051,2,51,2
# B 1587.3 / 1579.29 / 1584.92 / 1246.070
11696,1994,20,2,72,60,15482,0,2,51,2
# B 1587.3 / 1579.29 / 1584.92 / 1246.070
11697,1994,20,2,66,55,0,15482,2,51,2
# B 1651.95 / 1641.68 / 1647.31 / 1340.785
11708,1994,20,2,72,60,15913,0,2,51,2
# B 1651.95 / 1641.68 / 1647.31 / 1340.785
11709,1994,20,2,66,55,0,15913,2,51,2
# B 1716.6 / 1704.07 / 1709.69 / 1435.490
11720,1994,20,2,72,60,16344,0,2,51,2
# B 1716.6 / 1704.07 / 1709.69 / 1435.490
11721,1994,20,2,66,55,0,16344,2,51,2
# B 1781.25 / 1766.46 / 1772.08 / 1530.205
11732,1994,20,2,72,60,16775,0,2,51,2
# B 1781.25 / 1766.46 / 1772.08 / 1530.205
11733,1994,20,2,66,55,0,16775,2,51,2
# B 1845.9 / 1828.84 / 1834.47 / 1624.920
11744,1994,20,2,72,60,17206,0,2,51,2
# B 1845.9 / 1828.84 / 1834.47 / 1624.920
11745,1994,20,2,66,55,0,17206,2,51,2
# B 1910.55 / 1891.54 / 1896.86 / 1719.635
11756,1994,20,2,72,60,17637,0,2,51,2
# B 1910.55 / 1891.54 / 1896.86 / 1719.635
11757,1994,20,2,66,55,0,17637,2,51,2
# B 1975.2 / 1954.9 / 1959.24 / 1814.340
11768,1994,20,2,72,60,18068,0,2,51,2
# B 1975.2 / 1954.9 / 1959.24 / 1814.340
11769,1994,20,2,66,55,0,18068,2,51,2
# B 2039.85 / 2018.25 / 2021.63 / 1909.055
11780,1994,20,2,72,60,18499,0,2,51,2
# B 2039.85 / 2018.25 / 2021.63 / 1909.055
11781,1994,20,2,66,55,0,18499,2,51,2
# B 2104.5 / 2081.61 / 2084.02 / 2003.770
11792,1994,20,2,72,60,18930,0,2,51,2
# B 2104.5 / 2081.61 / 2084.02 / 2003.770
11793,1994,20,2,66,55,0,18930,2,51,2
# B 2169.15 / 2144.97 / 2146.4 / 2098.475
11804,1994,20,2,72,60,19361,0,2,51,2
# B 2169.15 / 2144.97 / 2146.4 / 2098.475
11805,1994,20,2,66,55,0,19361,2,51,2
# B 2233.8 / 2207.42 / 2207.88 / 2192.280
11816,1994,20,2,72,60,19792,0,2,51,2
# B 2233.8 / 2207.42 / 2207.88 / 2192.280
11817,1994,20,2,66,55,0,19792,2,51,2
# B 1378.35 / 1377.73 / 1378.35 / 942.525
12332,1995,20,2,72,60,14189,0,2,51,2
# B 1378.35 / 1377.73 / 1378.35 / 942.525
12333,1995,20,2,66,55,0,14189,2,51,2
# B 1443 / 1440.12 / 1443 / 1039.500
12344,1995,20,2,72,60,14620,0,2,51,2
# B 1443 / 1440.12 / 1443 / 1039.500
12345,1995,20,2,66,55,0,14620,2,51,2
# B 1507.65 / 1502.51 / 1507.65 / 1136.475
12356,1995,20,2,72,60,15051,0,2,51,2
# B 1507.65 / 1502.51 / 1507.65 / 1136.475
12357,1995,20,2,66,55,0,15051,2,51,2
# B 1572.3 / 1564.89 / 1570.52 / 1231.670
12368,1995,20,2,72,60,15482,0,2,51,2
# B 1572.3 / 1564.89 / 1570.52 / 1231.670
12369,1995,20,2,66,55,0,15482,2,51,2
# B 1636.95 / 1627.28 / 1632.91 / 1326.385
12380,1995,20,2,72,60,15913,0,2,51,2
# B 1636.95 / 1627.28 / 1632.91 / 1326.385
12381,1995,20,2,66,55,0,15913,2,51,2
# B 1701.6 / 1689.67 / 1695.29 / 1421.090
12392,1995,20,2,72,60,16344,0,2,51,2
# B 1701.6 / 1689.67 / 1695.29 / 1421.090
12393,1995,20,2,66,55,0,16344,2,51,2
# B 1766.25 / 1752.06 / 1757.68 / 1515.805
12404,1995,20,2,72,60,16775,0,2,51,2
# B 1766.25 / 1752.06 / 1757.68 / 1515.805
12405,1995,20,2,66,55,0,16775,2,51,2
# B 1830.9 / 1814.44 / 1820.07 / 1610.520
12416,1995,20,2,72,60,17206,0,2,51,2
# B 1830.9 / 1814.44 / 1820.07 / 1610.520
12417,1995,20,2,66,55,0,17206,2,51,2
# B 1895.55 / 1877.14 / 1882.46 / 1705.235
12428,1995,20,2,72,60,17637,0,2,51,2
# B 1895.55 / 1877.14 / 1882.46 / 1705.235
12429,1995,20,2,66,55,0,17637,2,51,2
# B 1960.2 / 1940.5 / 1944.84 / 1799.940
12440,1995,20,2,72,60,18068,0,2,51,2
# B 1960.2 / 1940.5 / 1944.84 / 1799.940
12441,1995,20,2,66,55,0,18068,2,51,2
# B 2024.85 / 2003.85 / 2007.23 / 1894.655
12452,1995,20,2,72,60,18499,0,2,51,2
# B 2024.85 / 2003.85 / 2007.23 / 1894.655
12453,1995,20,2,66,55,0,18499,2,51,2
# B 2089.5 / 2067.21 / 2069.62 / 1989.370
12464,1995,20,2,72,60,18930,0,2,51,2
# B 2089.5 / 2067.21 / 2069.62 / 1989.370
12465,1995,20,2,66,55,0,18930,2,51,2
# B 2154.15 / 2130.57 / 2132 / 2084.075
12476,1995,20,2,72,60,19361,0,2,51,2
# B 2154.15 / 2130.57 / 2132 / 2084.075
12477,1995,20,2,66,55,0,19361,2,51,2
# B 2218.8 / 2193.77 / 2194.23 / 2178.630
12488,1995,20,2,72,60,19792,0,2,51,2
# B 2218.8 / 2193.77 / 2194.23 / 2178.630
12489,1995,20,2,66,55,0,19792,2,51,2
# B 1363.35 / 1363.33 / 1363.35 / 927.525
13004,1996,20,2,72,60,14189,0,2,51,2
# B 1363.35 / 1363.33 / 1363.35 / 927.525
13005,1996,20,2,66,55,0,14189,2,51,2
# B 1428 / 1425.72 / 1428 / 1024.500
13016,1996,20,2,72,60,14620,0,2,51,2
# B 1428 / 1425.72 / 1428 / 1024.500
13017,1996,20,2,66,55,0,14620,2,51,2
# B 1492.65 / 1488.11 / 1492.65 / 1121.475
13028,1996,20,2,72,60,15051,0,2,51,2
# B 1492.65 / 1488.11 / 1492.65 / 1121.475
13029,1996,20,2,66,55,0,15051,2,51,2
# B 1557.3 / 1550.49 / 1556.12 / 1217.270
13040,1996,20,2,72,60,15482,0,2,51,2
# B 1557.3 / 1550.49 / 1556.12 / 1217.270
13041,1996,20,2,66,55,0,15482,2,51,2
# B 1621.95 / 1612.88 / 1618.51 / 1311.985
13052,1996,20,2,72,60,15913,0,2,51,2
# B 1621.95 / 1612.88 / 1618.51 / 1311.985
13053,1996,20,2,66,55,0,15913,2,51,2
# B 1686.6 / 1675.27 / 1680.89 / 1406.690
13064,1996,20,2,72,60,16344,0,2,51,2
# B 1686.6 / 1675.27 / 1680.89 / 1406.690
13065,1996,20,2,66,55,0,16344,2,51,2
# B 1751.25 / 1737.66 / 1743.28 / 1501.405
13076,1996,20,2,72,60,16775,0,2,51,2
# B 1751.25 / 1737.66 / 1743.28 / 1501.405
13077,1996,20,2,66,55,0,16775,2,51,2
# B 1815.9 / 1800.04 / 1805.67 / 1596.120
13088,1996,20,2,72,60,17206,0,2,51,2
# B 1815.9 / 1800.04 / 1805.67 / 1596.120
13089,1996,20,2,66,55,0,17206,2,51,2
# B 1880.55 / 1862.74 / 1868.06 / 1690.835
13100,1996,20,2,72,60,17637,0,2,51,2
# B 1880.55 / 1862.74 / 1868.06 / 1690.835
13101,1996,20,2,66,55,0,17637,2,51,2
# B 1945.2 / 1926.1 / 1930.44 / 1785.540
13112,1996,20,2,72,60,18068,0,2,51,2
# B 1945.2 / 1926.1 / 1930.44 / 1785.540
13113,1996,20,2,66,55,0,18068,2,51,2
# B 2009.85 / 1989.45 / 1992.83 / 1880.255
13124,1996,20,2,72,60,18499,0,2,51,2
# B 2009.85 / 1989.45 / 1992.83 / 1880.255
13125,1996,20,2,66,55,0,18499,2,51,2
# B 2074.5 / 2052.81 / 2055.22 / 1974.970
13136,1996,20,2,72,60,18930,0,2,51,2
# B 2074.5 / 2052.81 / 2055.22 / 1974.970
13137,1996,20,2,66,55,0,18930,2,51,2
# B 2139.15 / 2116.17 / 2117.6 / 2069.675
13148,1996,20,2,72,60,19361,0,2,51,2
# B 2139.15 / 2116.17 / 2117.6 / 2069.675
13149,1996,20,2,66,55,0,19361,2,51,2
# B 2203.8 / 2179.52 / 2179.99 / 2164.390
13160,1996,20,2,72,60,19792,0,2,51,2
# B 2203.8 / 2179.52 / 2179.99 / 2164.390
13161,1996,20,2,66,55,0,19792,2,51,2
# B 1398 / 1396.62 / 1398 / 994.500
13688,1997,20,2,72,60,14620,0,2,51,2
# B 932 / 931.08 / 932 / 528.500
13689,1997,20,2,66,55,0,14620,2,51,2
# B 1462.65 / 1459.01 / 1462.65 / 1091.475
13700,1997,20,2,72,60,15051,0,2,51,2
# B 975.1 / 972.67 / 975.1 / 603.925
13701,1997,20,2,66,55,0,15051,2,51,2
# B 1527.3 / 1521.39 / 1527.02 / 1188.170
13712,1997,20,2,72,60,15482,0,2,51,2
# B 1018.2 / 1014.26 / 1018.01 / 679.160
13713,1997,20,2,66,55,0,15482,2,51,2
# B 1591.95 / 1583.78 / 1589.41 / 1282.885
13724,1997,20,2,72,60,15913,0,2,51,2
# B 1061.3 / 1055.85 / 1059.6 / 753.075
13725,1997,20,2,66,55,0,15913,2,51,2
# B 1656.6 / 1646.17 / 1651.79 / 1377.590
13736,1997,20,2,72,60,16344,0,2,51,2
# B 1104.4 / 1097.45 / 1101.2 / 827.000
13737,1997,20,2,66,55,0,16344,2,51,2
# B 1721.25 / 1708.56 / 1714.18 / 1472.305
13748,1997,20,2,72,60,16775,0,2,51,2
# B 1147.5 / 1139.04 / 1142.79 / 900.915
13749,1997,20,2,66,55,0,16775,2,51,2
# B 1785.9 / 1770.94 / 1776.57 / 1567.020
13760,1997,20,2,72,60,17206,0,2,51,2
# B 1190.6 / 1180.63 / 1184.38 / 974.830
13761,1997,20,2,66,55,0,17206,2,51,2
# B 1850.55 / 1833.64 / 1838.96 / 1661.735
13772,1997,20,2,72,60,17637,0,2,51,2
# B 1233.7 / 1222.43 / 1225.97 / 1048.745
13773,1997,20,2,66,55,0,17637,2,51,2
# B 1915.2 / 1897 / 1901.34 / 1756.440
13784,1997,20,2,72,60,18068,0,2,51,2
# B 1276.8 / 1264.66 / 1267.56 / 1122.660
13785,1997,20,2,66,55,0,18068,2,51,2
# B 1979.85 / 1960.35 / 1963.73 / 1851.155
13796,1997,20,2,72,60,18499,0,2,51,2
# B 1319.9 / 1306.9 / 1309.15 / 1196.575
13797,1997,20,2,66,55,0,18499,2,51,2
# B 2044.5 / 2023.71 / 2026.12 / 1945.870
13808,1997,20,2,72,60,18930,0,2,51,2
# B 1363 / 1349.14 / 1350.75 / 1270.500
13809,1997,20,2,66,55,0,18930,2,51,2
# B 2109.15 / 2087.07 / 2088.5 / 2040.575
13820,1997,20,2,72,60,19361,0,2,51,2
# B 1406.1 / 1391.38 / 1392.34 / 1344.415
13821,1997,20,2,66,55,0,19361,2,51,2
# B 2173.8 / 2150.42 / 2150.89 / 2135.290
13832,1997,20,2,72,60,19792,0,2,51,2
# B 1449.2 / 1433.62 / 1433.93 / 1418.330
13833,1997,20,2,66,55,0,19792,2,51,2
# B 1263.98 / 1262.58 / 1263.98 / 1076.475
14372,1998,20,2,72,60,15051,0,2,51,2
# B 781.43 / 780.5 / 781.43 / 593.925
14373,1998,20,2,66,55,0,15051,2,51,2
# B 1360.95 / 1357.29 / 1360.95 / 1173.450
14384,1998,20,2,72,60,15482,0,2,51,2
# B 856.85 / 854.41 / 856.85 / 669.350
14385,1998,20,2,66,55,0,15482,2,51,2
# B 1457.93 / 1452.01 / 1457.63 / 1270.135
14396,1998,20,2,72,60,15913,0,2,51,2
# B 932.28 / 928.33 / 932.08 / 744.575
14397,1998,20,2,66,55,0,15913,2,51,2
# B 1554.9 / 1546.72 / 1552.34 / 1364.840
14408,1998,20,2,72,60,16344,0,2,51,2
# B 1007.7 / 1002.25 / 1006 / 818.500
14409,1998,20,2,66,55,0,16344,2,51,2
# B 1651.88 / 1641.43 / 1647.06 / 1459.555
14420,1998,20,2,72,60,16775,0,2,51,2
# B 1083.13 / 1076.16 / 1079.91 / 892.415
14421,1998,20,2,66,55,0,16775,2,51,2
# B 1748.85 / 1736.14 / 1741.77 / 1554.270
14432,1998,20,2,72,60,17206,0,2,51,2
# B 1158.55 / 1150.08 / 1153.83 / 966.330
14433,1998,20,2,66,55,0,17206,2,51,2
# B 1835.55 / 1820.89 / 1826.21 / 1648.985
14444,1998,20,2,72,60,17637,0,2,51,2
# B 1223.7 / 1213.93 / 1217.47 / 1040.245
14445,1998,20,2,66,55,0,17637,2,51,2
# B 1900.2 / 1884.25 / 1888.59 / 1743.690
14456,1998,20,2,72,60,18068,0,2,51,2
# B 1266.8 / 1256.16 / 1259.06 / 1114.160
14457,1998,20,2,66,55,0,18068,2,51,2
# B 1964.85 / 1947.6 / 1950.98 / 1838.405
14468,1998,20,2,72,60,18499,0,2,51,2
# B 1309.9 / 1298.4 / 1300.65 / 1188.075
14469,1998,20,2,66,55,0,18499,2,51,2
# B 2029.5 / 2010.96 / 2013.37 / 1933.120
14480,1998,20,2,72,60,18930,0,2,51,2
# B 1353 / 1340.64 / 1342.25 / 1262.000
14481,1998,20,2,66,55,0,18930,2,51,2
# B 2094.15 / 2074.32 / 2075.75 / 2027.825
14492,1998,20,2,72,60,19361,0,2,51,2
# B 1396.1 / 1382.88 / 1383.84 / 1335.915
14493,1998,20,2,66,55,0,19361,2,51,2
# B 2158.8 / 2137.67 / 2138.14 / 2122.540
14504,1998,20,2,72,60,19792,0,2,51,2
# B 1439.2 / 1425.12 / 1425.43 / 1409.830
14505,1998,20,2,66,55,0,19792,2,51,2
# B 1442.93 / 1439.41 / 1442.93 / 1255.425
15068,1999,20,2,72,60,15913,0,2,51,2
# B 922.28 / 919.93 / 922.28 / 734.775
15069,1999,20,2,66,55,0,15913,2,51,2
# B 1539.9 / 1534.12 / 1539.74 / 1352.240
15080,1999,20,2,72,60,16344,0,2,51,2
# B 997.7 / 993.85 / 997.6 / 810.100
15081,1999,20,2,66,55,0,16344,2,51,2
# B 1636.88 / 1628.83 / 1634.46 / 1446.955
15092,1999,20,2,72,60,16775,0,2,51,2
# B 1073.13 / 1067.76 / 1071.51 / 884.015
15093,1999,20,2,66,55,0,16775,2,51,2
# B 1733.85 / 1723.54 / 1729.17 / 1541.670
15104,1999,20,2,72,60,17206,0,2,51,2
# B 1148.55 / 1141.68 / 1145.43 / 957.930
15105,1999,20,2,66,55,0,17206,2,51,2
# B 1820.55 / 1808.29 / 1813.61 / 1636.385
15116,1999,20,2,72,60,17637,0,2,51,2
# B 1213.7 / 1205.53 / 1209.07 / 1031.845
15117,1999,20,2,66,55,0,17637,2,51,2
# B 1885.2 / 1871.65 / 1875.99 / 1731.090
15128,1999,20,2,72,60,18068,0,2,51,2
# B 1256.8 / 1247.76 / 1250.66 / 1105.760
15129,1999,20,2,66,55,0,18068,2,51,2
# B 1949.85 / 1935 / 1938.38 / 1825.805
15140,1999,20,2,72,60,18499,0,2,51,2
# B 1299.9 / 1290 / 1292.25 / 1179.675
15141,1999,20,2,66,55,0,18499,2,51,2
# B 2014.5 / 1998.36 / 2000.77 / 1920.520
15152,1999,20,2,72,60,18930,0,2,51,2
# B 1343 / 1332.24 / 1333.85 / 1253.600
15153,1999,20,2,66,55,0,18930,2,51,2
# B 2079.15 / 2061.72 / 2063.15 / 2015.225
15164,1999,20,2,72,60,19361,0,2,51,2
# B 1386.1 / 1374.48 / 1375.44 / 1327.515
15165,1999,20,2,66,55,0,19361,2,51,2
# B 2143.8 / 2125.07 / 2125.54 / 2109.940
15176,1999,20,2,72,60,19792,0,2,51,2
# B 1429.2 / 1416.72 / 1417.03 / 1401.430
15177,1999,20,2,66,55,0,19792,2,51,2
# B 1427.93 / 1425.46 / 1427.93 / 1240.425
15740,2000,20,2,72,60,15913,0,2,51,2
# B 912.28 / 910.63 / 912.28 / 724.775
15741,2000,20,2,66,55,0,15913,2,51,2
# B 1524.9 / 1520.17 / 1524.9 / 1337.400
15752,2000,20,2,72,60,16344,0,2,51,2
# B 987.7 / 984.55 / 987.7 / 800.200
15753,2000,20,2,66,55,0,16344,2,51,2
# B 1621.88 / 1614.88 / 1620.51 / 1433.005
15764,2000,20,2,72,60,16775,0,2,51,2
# B 1063.13 / 1058.46 / 1062.21 / 874.715
15765,2000,20,2,66,55,0,16775,2,51,2
# B 1718.85 / 1709.59 / 1715.22 / 1527.720
15776,2000,20,2,72,60,17206,0,2,51,2
# B 1138.55 / 1132.38 / 1136.13 / 948.630
15777,2000,20,2,66,55,0,17206,2,51,2
# B 1805.55 / 1794.34 / 1799.66 / 1622.435
15788,2000,20,2,72,60,17637,0,2,51,2
# B 1203.7 / 1196.23 / 1199.77 / 1022.545
15789,2000,20,2,66,55,0,17637,2,51,2
# B 1870.2 / 1857.7 / 1862.04 / 1717.140
15800,2000,20,2,72,60,18068,0,2,51,2
# B 1246.8 / 1238.46 / 1241.36 / 1096.460
15801,2000,20,2,66,55,0,18068,2,51,2
# B 1934.85 / 1921.05 / 1924.43 / 1811.855
15812,2000,20,2,72,60,18499,0,2,51,2
# B 1289.9 / 1280.7 / 1282.95 / 1170.375
15813,2000,20,2,66,55,0,18499,2,51,2
# B 1999.5 / 1984.41 / 1986.82 / 1906.570
15824,2000,20,2,72,60,18930,0,2,51,2
# B 1333 / 1322.94 / 1324.55 / 1244.300
15825,2000,20,2,66,55,0,18930,2,51,2
# B 2064.15 / 2047.77 / 2049.2 / 2001.275
15836,2000,20,2,72,60,19361,0,2,51,2
# B 1376.1 / 1365.18 / 1366.14 / 1318.215
15837,2000,20,2,66,55,0,19361,2,51,2
# B 2128.8 / 2111.12 / 2111.59 / 2095.990
15848,2000,20,2,72,60,19792,0,2,51,2
# B 1419.2 / 1407.42 / 1407.73 / 1392.130
15849,2000,20,2,66,55,0,19792,2,51,2
# B 967.7 / 965.15 / 967.7 / 780.200
16424,2001,20,2,72,60,16344,0,2,51,2
# B 967.7 / 965.15 / 967.7 / 780.200
16425,2001,20,2,66,55,0,16344,2,51,2
# B 1043.13 / 1039.06 / 1042.81 / 855.315
16436,2001,20,2,72,60,16775,0,2,51,2
# B 1043.13 / 1039.06 / 1042.81 / 855.315
16437,2001,20,2,66,55,0,16775,2,51,2
# B 1118.55 / 1112.98 / 1116.73 / 929.230
16448,2001,20,2,72,60,17206,0,2,51,2
# B 1118.55 / 1112.98 / 1116.73 / 929.230
16449,2001,20,2,66,55,0,17206,2,51,2
# B 1183.7 / 1176.83 / 1180.37 / 1003.145
16460,2001,20,2,72,60,17637,0,2,51,2
# B 1183.7 / 1176.83 / 1180.37 / 1003.145
16461,2001,20,2,66,55,0,17637,2,51,2
# B 1240.2 / 1228.6 / 1232.94 / 1088.040
16472,2001,20,2,72,60,18068,0,2,51,2
# B 1240.2 / 1228.6 / 1232.94 / 1088.040
16473,2001,20,2,66,55,0,18068,2,51,2
# B 1304.85 / 1291.95 / 1295.33 / 1182.755
16484,2001,20,2,72,60,18499,0,2,51,2
# B 1304.85 / 1291.95 / 1295.33 / 1182.755
16485,2001,20,2,66,55,0,18499,2,51,2
# B 1369.5 / 1355.31 / 1357.72 / 1277.470
16496,2001,20,2,72,60,18930,0,2,51,2
# B 1369.5 / 1355.31 / 1357.72 / 1277.470
16497,2001,20,2,66,55,0,18930,2,51,2
# B 1434.15 / 1418.67 / 1420.1 / 1372.175
16508,2001,20,2,72,60,19361,0,2,51,2
# B 1434.15 / 1418.67 / 1420.1 / 1372.175
16509,2001,20,2,66,55,0,19361,2,51,2
# B 1498.8 / 1482.02 / 1482.49 / 1466.890
16520,2001,20,2,72,60,19792,0,2,51,2
# B 1498.8 / 1482.02 / 1482.49 / 1466.890
16521,2001,20,2,66,55,0,19792,2,51,2
# B 1023.13 / 1019.56 / 1023.13 / 835.625
17108,2002,20,2,72,60,16775,0,2,51,2
# B 1023.13 / 1019.56 / 1023.13 / 835.625
17109,2002,20,2,66,55,0,16775,2,51,2
# B 1098.55 / 1093.48 / 1097.23 / 909.730
17120,2002,20,2,72,60,17206,0,2,51,2
# B 1098.55 / 1093.48 / 1097.23 / 909.730
17121,2002,20,2,66,55,0,17206,2,51,2
# B 1163.7 / 1157.33 / 1160.87 / 983.645
17132,2002,20,2,72,60,17637,0,2,51,2
# B 1163.7 / 1157.33 / 1160.87 / 983.645
17133,2002,20,2,66,55,0,17637,2,51,2
# B 1210.2 / 1199.56 / 1203.69 / 1058.790
17144,2002,20,2,72,60,18068,0,2,51,2
# B 1210.2 / 1199.56 / 1203.69 / 1058.790
17145,2002,20,2,66,55,0,18068,2,51,2
# B 1274.85 / 1262.7 / 1266.08 / 1153.505
17156,2002,20,2,72,60,18499,0,2,51,2
# B 1274.85 / 1262.7 / 1266.08 / 1153.505
17157,2002,20,2,66,55,0,18499,2,51,2
# B 1339.5 / 1326.06 / 1328.47 / 1248.220
17168,2002,20,2,72,60,18930,0,2,51,2
# B 1339.5 / 1326.06 / 1328.47 / 1248.220
17169,2002,20,2,66,55,0,18930,2,51,2
# B 1404.15 / 1389.42 / 1390.85 / 1342.925
17180,2002,20,2,72,60,19361,0,2,51,2
# B 1404.15 / 1389.42 / 1390.85 / 1342.925
17181,2002,20,2,66,55,0,19361,2,51,2
# B 1468.8 / 1452.77 / 1453.24 / 1437.640
17192,2002,20,2,72,60,19792,0,2,51,2
# B 1468.8 / 1452.77 / 1453.24 / 1437.640
17193,2002,20,2,66,55,0,19792,2,51,2
# MB 1009.96 / 1009.86 / 1013.13 / 825.625
17780,2003,20,2,72,60,16775,0,2,51,2
# MB 1009.96 / 1009.86 / 1013.13 / 825.625
17781,2003,20,2,66,55,0,16775,2,51,2
# MB 1083.88 / 1083.78 / 1087.53 / 900.030
17792,2003,20,2,72,60,17206,0,2,51,2
# MB 1083.88 / 1083.78 / 1087.53 / 900.030
17793,2003,20,2,66,55,0,17206,2,51,2
# MB 1147.73 / 1147.63 / 1151.17 / 973.945
17804,2003,20,2,72,60,17637,0,2,51,2
# MB 1147.73 / 1147.63 / 1151.17 / 973.945
17805,2003,20,2,66,55,0,17637,2,51,2
# MB 1189.96 / 1189.86 / 1192.76 / 1047.860
17816,2003,20,2,72,60,18068,0,2,51,2
# MB 1189.96 / 1189.86 / 1192.76 / 1047.860
17817,2003,20,2,66,55,0,18068,2,51,2
# MB 1232.2 / 1232.1 / 1234.35 / 1121.775
17828,2003,20,2,72,60,18499,0,2,51,2
# MB 1232.2 / 1232.1 / 1234.35 / 1121.775
17829,2003,20,2,66,55,0,18499,2,51,2
# MB 1274.44 / 1274.34 / 1275.95 / 1195.700
17840,2003,20,2,72,60,18930,0,2,51,2
# MB 1274.44 / 1274.34 / 1275.95 / 1195.700
17841,2003,20,2,66,55,0,18930,2,51,2
# MB 1316.68 / 1316.58 / 1317.54 / 1269.615
17852,2003,20,2,72,60,19361,0,2,51,2
# MB 1316.68 / 1316.58 / 1317.54 / 1269.615
17853,2003,20,2,66,55,0,19361,2,51,2
# MB 1358.92 / 1358.82 / 1359.13 / 1343.530
17864,2003,20,2,72,60,19792,0,2,51,2
# MB 1358.92 / 1358.82 / 1359.13 / 1343.530
17865,2003,20,2,66,55,0,19792,2,51,2
```

</details>
