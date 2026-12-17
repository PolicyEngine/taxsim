# Federal elderly credit and Maine · [#380](https://github.com/PolicyEngine/taxsim/issues/380)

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

| Output | Main bf7140c | #346 8c49d7d | Revised | Law |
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
`bf7140c` (main), `8c49d7d` (#346), `90c2a25` (before this round)
and this revision. Dollar values use continuous rates. A zero in the
law column is a calculated zero.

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
- `src/tcalc2.for:23–53` runs a separate pass for Maine 1989–2015
  when either filer is at least 65. It removes the driver's $0.001
  dividend from total and qualified dividends before applying federal
  thresholds, including on marginal runs. After Maine computes the
  cap and its other lines, the usual federal pass restores the ordinary
  federal results. Only Maine tax and the allowed amount carry over.
  The federal deduction for state tax can still feed back on later passes.
  `src/20me.for:223–233,508–510` keeps continuous income for the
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
- `src/20me.for:330–332,505` takes 20% of 227 in 1989–2015, subject to Maine tax.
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

In the default grid, all 2,127 returns with a numeric difference from
#346 matched the independent calculation of Maine tax before credits,
credits, net tax and rate, conditional on reported deductions. That
includes 495 joint returns with one qualifying spouse. The separate
targeted comparisons [below](#four-interactions-with-the-credit-limit)
show where other parts of the return still cause errors.

| Revised versus | Returns | Any output | State tax | State rate | Any federal field | Federal tax |
|---|---:|---:|---:|---:|---:|---:|
| Maine vs main | 32,928 | 17,260 | 15,887 | 12,654 | 17 | 7 |
| Maine vs #346 | 32,928 | 2,127 | 1,597 | 1,178 | 17 | 7 |
| Maine vs 90c2a25 | 32,928 | 1,158 | 645 | 411 | 0 | 0 |
| Other states and DC vs each | 7,350 | 0 | 0 | 0 | 0 | 0 |
| Federal only vs each | 6,600 | 0 | 0 | 0 | 0 | 0 |

The two control batches matched byte for byte, including stderr. Six
unchanged convergence warnings occurred in the other-state batch.
Maine and federal-only batches had empty stderr. Numeric comparisons
ignore signed zero. The comparison with main includes the
effects of #346. The Maine floor is #346. The federal floor is main.

### Maine by year

There are 672 returns per year. Each tax / rate pair counts changes
in net Maine tax and marginal rate. The other columns compare with
#346. The federal counts also match the comparison with main. The
federal pair counts any federal field / federal liability. Net is
the sum of signed changes in Maine tax in dollars. Years omitted
have zero changes on all three comparisons.

| Year | Main tax / rate | Any vs #346 | #346 tax / rate | v40 | Pay less Maine | Net | Federal | 90c2a25 tax / rate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1989 | 650 / 552 | 79 | 45 / 16 | 76 | 45 | -893.55 | 0 / 0 | 45 / 16 |
| 1990 | 647 / 549 | 71 | 40 / 16 | 71 | 40 | -846.84 | 0 / 0 | 40 / 16 |
| 1991 | 646 / 552 | 131 | 36 / 90 | 77 | 30 | -827.20 | 0 / 0 | 30 / 84 |
| 1992 | 644 / 554 | 143 | 56 / 105 | 96 | 30 | -713.13 | 0 / 0 | 33 / 79 |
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
| Total | 15,887 / 12,654 | 2,127 | 1,597 / 1,178 | 2,003 | 629 | 11,940.53 | 17 / 7 | 645 / 411 |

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
standard to itemized. Their Maine tax and rate stay zero. The federal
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
#346, standard (51=1) changed 1,614 Maine taxes and 1,195 rates, with
zero federal changes. Itemizing (51=2) changed 867 Maine taxes and
587 rates. Through [IRC §164](https://www.law.cornell.edu/uscode/text/26/164)
and `src/tcalc2.for:44–69`, 672 itemized returns changed at least one
federal field. Counts were 561 for v17, 387 for v18, 378 for v19,
375 for v28, 414 for frate and 374 for fiitax. The 374 federal tax
changes were all joint returns with one qualifying spouse, 260 in
1989–97 and 114 in 1998–2003. For example, forcing ID 98 to itemize
changes the deduction for state income tax from $60 to $22.50,
increasing federal tax from $1,581 to $1,586.63. Main gives $1,590.
Federal net tax continues to use the wrong $75 tentative amount.
These are build comparisons, separate from the default grid and the
conditional reference calculation.

### Reproduction and law check

I used the supplied main bf7140c (same Fortran as 1c9c611), #346
8c49d7d and PR 90c2a25 binaries. I built the revision with the
normal macOS flags plus `-finit-local-zero`. CSV batches used
`idtl=2` and ran sequentially.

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

Before the Fortran edits I wrote a separate form calculation for
the low-income profiles. I added the upper Maine brackets needed by
the extended comparison when checking the results. It uses the
[annual schedules](me-rates.md), the annual federal worksheets above
and TAXSIM's continuous tax convention. It evaluates the base and
one-cent wage increase for each default change from #346, with the
reported deductions and exemptions. These cases have no care, taxable
benefits, earned income credit or AMT. Ordinary rates are 15% through
**2001** and 10% thereafter where the federal tax limit can bind.
Gain rates are 15% through 1996, 10% for ordinary long gains in
1997–2003 (pre-May sale in 2003), 5% in 2004–07 and zero thereafter.
The [low-income credit](me-credits.md#when-the-taxpayer-count-matters)
can absorb the rest of Maine tax. Tolerance is half a cent or 0.005
percentage points for two-decimal output. This checks the affected
lines conditional on the chosen deductions. It does not independently
price the federal election, every federal field, or the control batches.

A second pass checked all 672 default 2001 returns against the same
reference. On 90c2a25, 13 tax results were farther away than #346,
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

### Marginal rates and options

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

## New cases and snapshots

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

Only three existing expected fields changed. In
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

## Checks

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

## Inherited, not changed

### Four interactions with the credit limit

The counts cover three sets of returns separately. These are the
default grid, the 12 review inputs and the eight examples below.
The examples overlap the review and grid. The floors are #346 for
state tax and rate and main for federal liability. I classify the
homeowner election change with property tax, so it is counted once.

| Class | Defaults out of 32,928 | Review inputs | Eight examples | Farther from floor by output |
|---|---:|---:|---:|---|
| #203 with state deduction feedback | 0 | 1 | 2 | Maine net tax, 1 review / 2 examples. Federal error shrinks. |
| 2015 property tax lost | 0 | 2 | 2 | Maine tax for 15, federal tax for 16. Both combined totals worsen. |
| Smoothed care | 0 | 1 | 2 | Maine rate, 1 review / 2 examples. Tax moves closer. |
| Combined election | 17 | 1 | 2 | Seven higher federal liabilities in the grid, one in review, two in examples. Zero worse under the combined election rule. |
| Unexplained | 0 | 0 | 0 | None |

The #203 count here requires a changed federal result from the
deduction loop. The missing credit itself occurs more widely.
The grid includes no property tax or care. All revised default
state outputs tested against the independent reference met the
display tolerance. A higher federal payment on the winning trial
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

[36 M.R.S. §5122(2)(F), PL 1989 c.880 §G-3](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c880.pdf#page=14),
[effective April 20, 1990](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c880.pdf#page=17),
removes a taxable state income tax refund from Maine income. The
following five option probes are the affected rate variants if the
$500 represents a refund. The unmodified input gives the same
results (ID 20040). For alimony and ordinary taxable fellowship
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
suppresses the marginal rate. The primary comparison assumes
ordinary income. None of these outputs changed
relative to 90c2a25. The calculation cannot identify a refund
from the amount alone. The 1990, 2011 and 2012 snapshots above use
`nonprop=50` for a refund. Their v32 amounts describe the income
TAXSIM passes to Maine. The separate $50 subtraction remains
unavailable through that field.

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
