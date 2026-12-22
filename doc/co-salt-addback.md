# Colorado state income tax add-back · #326

[C.R.S. § 39-22-104(3)(d)](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=387)
and the [1992 Department of Revenue report, HB 1344](https://spl.cde.state.co.us/artemis/revserials/rev11internet/rev111992internet.pdf#page=25)
date this addition to 1992. The [2010 worksheet, p. 6](https://tax.colorado.gov/sites/tax/files/DR0104Book_2010.pdf#page=6)
limits it to the lesser of the state income tax actually deducted and
the positive excess of federal itemized deductions over the available
standard deduction. Nonitemizers and sales tax elections add nothing.

## Which standard deduction applies?

* `law87.for` saves `c(177)` after the dependent limit, age and blindness
  amounts, and applicable Schedule L additions. The itemized trial in
  `tcalc.for` sets `d(4) = -1`, which zeros `c(3)` even for a single filer.
  The former 2021 table missed dependent limits and blindness. The
  2022 and later Colorado routine already uses `c(177)`.
* For separate returns, `d(4) = 1` also zeros `c(3)`. Use zero when
  either spouse itemizes, consistent with [IRS Publication 501](https://www.irs.gov/pub/irs-prior/p501--2017.pdf#page=25)
  and [Colorado's guidance](https://tax.colorado.gov/income-tax-topics-state-income-tax-addback).
  Historical [FYI Income 4, p. 2](https://www.zillionforms.com/2009/P5501280.PDF#page=2)
  allowed an exception if both spouses benefited. TAXSIM has only one return.
* The ordinary federal joint amount applied through 1999, when it was
  [$7,200](https://hermes.cde.state.co.us/islandora/object/co%3A27742/datastream/OBJ/download/State_income_tax_deduction_addback.pdf#page=2).
  [HB 01-1364 § 2](https://content.leg.colorado.gov/sites/default/files/images/olls/2001a_sl_133.pdf#page=2)
  clarifies the rule from 2000. Double the single basic amount and retain
  joint age and blindness amounts. The basic comparison was $8,800, $9,100
  and $9,400 in 2000–02. From 2003 the federal joint amount matches.
  The [marriage penalty subtraction](https://web.archive.org/web/20020606160709id_/http://www.revenue.state.co.us:80/fyi/html/income38.html)
  covers the gap for standard filers and for itemizers strictly between
  the ordinary and enhanced joint amounts.

## Which taxes count?

* The [2015](https://tax.colorado.gov/sites/default/files/DR0104Book_2015.pdf#page=9)
  and [2017](https://tax.colorado.gov/sites/default/files/DR0104Book_2017.pdf#page=4)
  worksheets use Schedule A line 29 after Pease, `c(24)`.
  [FYI Income 3](https://www.zillionforms.com/2008/P4128373.PDF#page=2)
  and [FYI Income 4, C1–C10](https://web.archive.org/web/20161221082652id_/https://www.colorado.gov/pacific/sites/default/files/Income4.pdf#page=2)
  also reduce line 5 income tax proportionally by the federal reduction
  divided by deductions subject to it, `c(34) / c(35)`. This affects
  1992–2009 and 2013–17. There was no reduction in 2010–12.
* From [2018](https://tax.colorado.gov/sites/default/files/DR0104Book_2018.pdf#page=4),
  deduct real and personal property taxes first from Schedule A line 5e,
  `c(215)`. The [federal cap](https://www.irs.gov/pub/irs-prior/f1040sa--2018.pdf)
  was $10,000 or $5,000 separately. Apply the standard deduction limit
  to the remaining income tax, as in the [2020](https://tax.colorado.gov/sites/default/files/documents/DR_104_Book_2020.pdf#page=4)
  and [2021](https://tax.colorado.gov/sites/default/files/documents/DR_104_Book_2021.pdf#page=5) worksheets.

## Effect of iterating the state tax

In [case 1](../tests/cases/co-1992-2020-salt-addback.csv), TAXSIM feeds
the new 2010 state tax back into Schedule A. The initial $1,076.01
add-back falls to $812.10 when the deduction settles at $6,512.10.
Both calculations give $140,650 of Colorado taxable income.

Near the 2000 joint threshold, a trial can cross the eligibility boundary
on each pass. With two 40-year-olds, $100,000 wages and $4,000 mortgage
interest, the itemized totals alternate between $7,322.16 and $7,390.58,
straddling $7,350. TAXSIM warns after 21 passes. The automatic election
selects the stable standard deduction and returns $3,322.16.
