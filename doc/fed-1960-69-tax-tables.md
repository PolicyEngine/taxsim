# Federal optional tax tables, 1960–69 (#382)

Option 88 set to 1 (also enabled by option 30) uses the table for a
standard-deduction return with AGI below $5,000. Itemizers and returns at
$5,000 or above use the rate schedule. The default stays continuous.
See line 10 of the [1963](https://www.irs.gov/pub/irs-prior/f1040--1963.pdf)
and [1964](https://www.irs.gov/pub/irs-prior/f1040--1964.pdf) returns and
[Reg. §1.4-2](https://www.law.cornell.edu/cfr/text/26/1.4-2).

At $4,950 AGI with one exemption, the [first two cases](../tests/cases/fed-1963-64-tax-tables.csv)
use the last row of the single table.

| Year | Table tax | Dividend credit | Option 88 `fiitax` | Default `fiitax` |
| --- | ---: | ---: | ---: | ---: |
| 1963 | $813 | 4% of $122.50 | $808.10 | $803.20 |
| 1964 | $716 | $0 | $716.00 | $711.00 |

## Reproducing the printed amounts

[IRC §3](https://www.govinfo.gov/content/pkg/STATUTE-78/pdf/STATUTE-78-Pg19.pdf#page=111)
specified tables. The following calculation reproduces the checked cells.

1. Use AGI after removing the CSV dividend offset once. Include the
   lower endpoint and exclude the upper endpoint. The positive rows
   span $25 below $3,000 and $50 starting at $3,000.
2. At the midpoint subtract $600 per exemption and 10% of the midpoint.
   From 1964 use the larger of that percentage and the
   [minimum deduction](https://www.govinfo.gov/content/pkg/STATUTE-78/pdf/STATUTE-78-Pg19.pdf#page=5)
   of $200 plus $100 per exemption, capped at $1,000. For married filing
   separately (MFS), replace $200 with $100 and the cap with $500.
3. Floor the result at zero, apply the filing status schedule and round
   the tax to the nearest dollar, with halves up. In 1960–63 the common
   column for four or more exemptions follows the joint schedule.
   At $4,950 with four exemptions the table gives $416 even for MFS,
   where the single schedule would give $417.

In 1964 the IRS labels joint, single, MFS percentage, MFS minimum and
head of household as A, B, C, D and E respectively. These correspond to
§3(a) Tables III, I, IV, V and II. Section 3(b) covers 1965–69.
[Separate spouses](https://www.law.cornell.edu/cfr/text/26/1.4-3) must
coordinate. TAXSIM has no second return, so it assumes both can use the
method giving the lower tax. Force itemization with option 51 set to 2
when the other spouse itemizes.

Only regular tax (`v19`) uses the midpoint. The
[alternative capital gains tax](https://www.law.cornell.edu/cfr/text/26/1.1201-1)
cannot replace §3. Tax before credits (`v28`) includes any surcharge.
The foreign credit reduces the tax available for the dividend credit.
The dividend limit uses actual taxable income (`v18`) at 4% in 1963
and 2% in 1964. The retirement credit also applies after table tax.
See [1963 Schedule B, Parts VII–VIII](https://www.irs.gov/pub/irs-prior/f1040sb--1963.pdf#page=2)
and [1964 Part V](https://www.irs.gov/pub/irs-prior/i1040--1964.pdf#page=9).
The table's within-band rate (`regrat`) is zero. The CSV `frate` measures
the change in final liability, including credits and any step crossed
by the trial increase. Option 30 skips that trial.

In default mode the issue rows have wage `frate` values of 19.80% and
18.00%. The existing 1963 verbose decomposition shows 22% because its
analytical total omits the 10% deduction slope. The measured CSV rate
includes that slope.

## Coverage and checks

Compared all 20,121 printed tax cells, counting shared columns once per
year and including zeros. The checks used transcribed values and digit
matching against IRS scans with visual review of flagged cells.

| Form 1040 instructions | Regular tax cells per year | Columns |
| --- | ---: | --- |
| [1960](https://www.irs.gov/pub/irs-prior/i1040--1960.pdf#page=16), [1961](https://www.irs.gov/pub/irs-prior/i1040--1961.pdf#page=10), [1962](https://www.irs.gov/pub/irs-prior/i1040--1962.pdf#page=10), [1963](https://www.irs.gov/pub/irs-prior/i1040--1963.pdf#page=10) | 1,005 | One table, first positive row at $675 |
| [1964](https://www.irs.gov/pub/irs-prior/i1040--1964.pdf#page=11) | 2,773 | A–E, including both MFS elections |
| [1965](https://www.irs.gov/pub/irs-prior/i1040--1965.pdf#page=12), [1966](https://www.irs.gov/pub/irs-prior/i1040--1966.pdf#page=12), [1967](https://www.irs.gov/pub/irs-prior/i1040--1967.pdf#page=12), [1968](https://www.irs.gov/pub/irs-prior/i1040--1968.pdf#page=12) | 2,710 | A single, B joint and head, C both MFS elections |
| [1969](https://www.irs.gov/pub/irs-prior/i1040--1969.pdf#page=9) | 2,488 | A–C with fewer printed zero cells |

For these table returns, checked all 390 surcharge cells in
[1968](https://www.irs.gov/pub/irs-prior/i1040--1968.pdf#page=10) and
[1969](https://www.irs.gov/pub/irs-prior/i1040--1969.pdf#page=8).
The [adjusted tax](https://www.govinfo.gov/content/pkg/STATUTE-82/pdf/STATUTE-82-Pg251.pdf#page=5)
subtracts the retirement credit available before surcharge. The 1968
single and MFS $23 surcharge starts at $298. Other returns retain the
existing surcharge calculation.

Later instructions were reviewed for eligibility only. TAXSIM keeps its
existing schedules for those years because the individual cells have
not been verified. Nonitemizers used AGI below $10,000 in
[1970](https://www.irs.gov/pub/irs-prior/i1040--1970.pdf#page=16),
[1971](https://www.irs.gov/pub/irs-prior/i1040--1971.pdf#page=18),
[1972](https://www.irs.gov/pub/irs-prior/i1040--1972.pdf#page=20),
[1973](https://www.irs.gov/pub/irs-prior/i1040--1973.pdf#page=21) and
[1974](https://www.irs.gov/pub/irs-prior/i1040--1974.pdf#page=21), then
below $15,000 in [1975](https://www.irs.gov/pub/irs-prior/i1040--1975.pdf#page=23).
Special rules applied to dependents with unearned income from 1972.
The [1976 table](https://www.irs.gov/pub/irs-prior/i1040--1976.pdf#page=28)
uses taxable income up to and including $20,000, includes itemizers and
puts the upper endpoint in each row.

The 60 new regression cases leave all existing snapshots unchanged.
A bounds-checked comparison also covered the lower edge, midpoint and
last cent of each $25 or $50 band for 1960–69, including both internal
MFS codes, surviving spouses and up to nine exemptions.
