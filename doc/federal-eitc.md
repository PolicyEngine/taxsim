# Federal earned income credit, 1975–2025

TAXSIM uses a continuous credit by default. Under [IRC §32(a)](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/pdf/USCODE-2024-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf), the phase-out uses the greater of adjusted gross income and earned income, counting only the excess over the start. For an eligible filer with wages alone, the basic credit is

```
min(wages × phase-in rate,
    max(0, maximum − phase-out rate × max(0, wages − start)))
```

The annual tables give the source amounts. S means single or head of household, J means joint and 3 means three or more qualifying children. Dollars are nominal. Each year’s investment limit applies to both statuses and every child count.

* Through 1986, `law60.for` and `law79.for` set the parameters directly. Through 1978 the phase-out reduces the earned credit. From 1979 it limits the maximum. For 1985–86 the continuous calculation uses the exact rate of 11/90.
* From 1987, [misc.for](../src/misc.for) reads the rates from `rtbase` and `rtless`, the phase-out start from `ymaxf` and the investment limit from `dy`. The maximum (`crmax`) caps the continuous phase-in and is the starting credit for the continuous phase-out.
* For 1998–2000, Option 88 retains the [two-or-more-child AMT subtraction](la-or-actc-ia-247.md#federal-worksheets) before Form 8812.
* The published end (`amax`) appears in federal diagnostics. Rounding the maximum can shift the continuous formula’s zero by a few dollars from this end. Some state calculations use the end directly, including the New Mexico rebate for qualifying year 2020.
* The correction tables compare the federal parameters with main at `e220dcd`. The rates come from the statutes where the procedures give only dollar amounts. Quoted table entries preserve the source order with whitespace collapsed.

## Option 88 and the printed credit

Options 88 and 30 use the IRS $50 tables for 1979–86 and 1991–2025. The [1978 worksheet, p. 2](https://www.irs.gov/pub/irs-prior/i1040--1978.pdf#page=2) still calculates a percentage. The [1987](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=48), [1988](https://www.irs.gov/pub/irs-prior/i1040--1988.pdf#page=52), [1989](https://www.irs.gov/pub/irs-prior/i1040--1989.pdf#page=52) and [1990](https://www.irs.gov/pub/irs-prior/i1040--1990.pdf#page=58) tables instead use $25 bands, paying $2 and $5 in the first two. These four years retain the formula.

* Through 1986 the headings are “Over” and “But not over”. From 1991 the lower endpoint belongs to the band, starting at $1. Use the smaller of the earnings entry and the applicable AGI entry (modified AGI in 1996–2001). Only an AGI in the phase-out can reduce the first lookup. Exclude TAXSIM’s $0.001 dividend. See [1984 instructions, p. 16](https://www.irs.gov/pub/irs-prior/i1040--1984.pdf#page=16) and [2023 Publication 596, example 2, p. 22](https://www.irs.gov/pub/irs-prior/p596--2023.pdf#page=22).
* Round the midpoint credit to whole dollars. A band straddling either end of the plateau pays the maximum. Use the unrounded rate times the earned income amount for phase-out through 2023 and the rounded maximum thereafter. Shorten the final declining band at the cutoff, with a $1 minimum through 2002. The [2018 dagger, p. 34](https://www.irs.gov/pub/irs-prior/p596--2018.pdf#page=34) gives joint filers with children $3,461, $5,716 or $6,431 at exactly $24,350.
* State calculations that work the federal credit out again use the same tables. New York's 2020 IT-215 and, with qualifying children, its 2021 IT-215 copy the federal line. Oklahoma's Form 511-EIC attaches the 2020 table from 2022 on. Alabama's 2021 Part II names the 2020 tables. Maryland's worksheets copy the federal line. Iowa's 2009 alternative credit keeps the formula.
* [Regression cases](../tests/cases/fed-eitc-table.csv) include both slopes each year. The annual check covered the first bands, both plateau edges and the last band in every column. All 147,884 returns matched the Form 1040 instructions through 1997 (Table A in 1991–93) and Publication 596 thereafter. This covers 35 entries a year through 1986 and every eligible $50 band from 1991, expanding combined rows. Final amounts are dollars in ascending child count, starting at one before 1994 and zero thereafter. “Same” denotes one shared filing-status schedule.

| Year and IRS PDF pages | Returns checked | Final credits, S | Final credits, J |
|---|---:|---|---|
| [1979, 45](https://www.irs.gov/pub/irs-prior/i1040--1979.pdf#page=45) | 35 | 3 | same |
| [1980, 45](https://www.irs.gov/pub/irs-prior/i1040--1980.pdf#page=45) | 35 | 3 | same |
| [1981, 41](https://www.irs.gov/pub/irs-prior/i1040--1981.pdf#page=41) | 35 | 3 | same |
| [1982, 41](https://www.irs.gov/pub/irs-prior/i1040--1982.pdf#page=41) | 35 | 3 | same |
| [1983, 44](https://www.irs.gov/pub/irs-prior/i1040--1983.pdf#page=44) | 35 | 3 | same |
| [1984, 43](https://www.irs.gov/pub/irs-prior/i1040--1984.pdf#page=43) | 35 | 3 | same |
| [1985, 48](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=48) | 35 | 3 | same |
| [1986, 48](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=48) | 35 | 3 | same |
| [1991, 49–50](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=49) | 850 | 2, 2 | same |
| [1992, 70–71](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=70) | 896 | 1, 1 | same |
| [1993, 75–76](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=75) | 922 | 4, 3 | same |
| [1994, 30–31](https://www.irs.gov/pub/irs-prior/i1040--1994.pdf#page=30) | 1,162 | 2, 1, 4 | same |
| [1995, 30–31](https://www.irs.gov/pub/irs-prior/i1040--1995.pdf#page=30) | 1,207 | 1, 4, 2 | same |
| [1996, 28–29](https://www.irs.gov/pub/irs-prior/i1040--1996.pdf#page=28) | 1,262 | 2, 2, 5 | same |
| [1997, 25–26](https://www.irs.gov/pub/irs-prior/i1040--1997.pdf#page=25) | 1,298 | 1, 1, 4 | same |
| [1998, 22–24](https://www.irs.gov/pub/irs-prior/p596--1998.pdf#page=22) | 1,333 | 1, 2, 5 | same |
| [1999, 49–51](https://www.irs.gov/pub/irs-prior/p596--1999.pdf#page=49) | 1,355 | 2, 2, 3 | same |
| [2000, 47–49](https://www.irs.gov/pub/irs-prior/p596--2000.pdf#page=47) | 1,381 | 1, 1, 1 | same |
| [2001, 48–50](https://www.irs.gov/pub/irs-prior/p596--2001.pdf#page=48) | 1,424 | 1, 3, 2 | same |
| [2002, 44–49](https://www.irs.gov/pub/irs-prior/p596--2002.pdf#page=44) | 3,002 | 1, 1, 3 | 1, 1, 3 |
| [2003, 42–46](https://www.irs.gov/pub/irs-prior/p596--2003.pdf#page=42) | 3,046 | 1, 1, 4 | 1, 1, 4 |
| [2004, 44–49](https://www.irs.gov/pub/irs-prior/p596--2004.pdf#page=44) | 3,114 | 2, 3, 1 | 2, 3, 1 |
| [2005, 46–52](https://www.irs.gov/pub/irs-prior/p596--2005.pdf#page=46) | 3,244 | 2, 2, 1 | 2, 2, 1 |
| [2006, 46–52](https://www.irs.gov/pub/irs-prior/p596--2006.pdf#page=46) | 3,342 | 1, 0, 5 | 1, 0, 5 |
| [2007, 44–50](https://www.irs.gov/pub/irs-prior/p596--2007.pdf#page=44) | 3,466 | 2, 3, 4 | 2, 3, 4 |
| [2008, 44–51](https://www.irs.gov/pub/irs-prior/p596--2008.pdf#page=44) | 3,602 | 1, 4, 5 | 1, 4, 5 |
| [2009, 46–61](https://www.irs.gov/pub/irs-prior/p596--2009.pdf#page=46) | 5,702 | 2, 1, 5, 3 | 2, 1, 5, 3 |
| [2010, 43–58](https://www.irs.gov/pub/irs-prior/p596--2010.pdf#page=43) | 5,714 | 0, 3, 1, 0 | 1, 4, 2, 1 |
| [2011, 45–61](https://www.irs.gov/pub/irs-prior/p596--2011.pdf#page=45) | 5,797 | 0, 0, 1, 5 | 2, 3, 5, 3 |
| [2012, 39–55](https://www.irs.gov/pub/irs-prior/p596--2012.pdf#page=39) | 5,938 | 1, 2, 0, 1 | 2, 2, 1, 2 |
| [2013, 26–34](https://www.irs.gov/pub/irs-prior/p596--2013.pdf#page=26) | 6,090 | 2, 2, 4, 3 | 1, 1, 3, 2 |
| [2014, 29–35](https://www.irs.gov/pub/irs-prior/p596--2014.pdf#page=29) | 6,192 | 2, 1, 1, 5 | 1, 3, 4, 3 |
| [2015, 29–35](https://www.irs.gov/pub/irs-prior/p596--2015.pdf#page=29) | 6,292 | 1, 3, 0, 5 | 1, 0, 2, 2 |
| [2016, 30–36](https://www.irs.gov/pub/irs-prior/p596--2016.pdf#page=30) | 6,318 | 1, 4, 5, 1 | 1, 4, 5, 1 |
| [2017, 31–39](https://www.irs.gov/pub/irs-prior/p596--2017.pdf#page=31) | 6,370 | 0, 1, 1, 4 | 2, 0, 5, 3 |
| [2018, 31–39](https://www.irs.gov/pub/irs-prior/p596--2018.pdf#page=31) | 6,482 | 1, 2, 0, 5 | 2, 1, 4, 4 |
| [2019, 31–39](https://www.irs.gov/pub/irs-prior/p596--2019.pdf#page=31) | 6,609 | 1, 3, 0, 1 | 1, 3, 5, 0 |
| [2020, 31–39](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=31) | 6,714 | 1, 0, 4, 0 | 0, 4, 3, 5 |
| [2021, 33–42](https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=33) | 7,000 | 2, 1, 2, 2 | 2, 1, 2, 2 |
| [2022, 27–36](https://www.irs.gov/pub/irs-prior/p596--2022.pdf#page=27) | 6,991 | 1, 3, 5, 1 | 0, 2, 3, 4 |
| [2023, 27–37](https://www.irs.gov/pub/irs-prior/p596--2023.pdf#page=27) | 7,487 | 2, 1, 2, 4 | 0, 2, 3, 5 |
| [2024, 28–38](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=28) | 7,891 | 2, 3, 2, 5 | 0, 0, 4, 2 |
| [2025, 29–40](https://www.irs.gov/pub/irs-prior/p596--2025.pdf#page=29) | 8,111 | 0, 3, 1, 1 | 1, 0, 3, 3 |

## 1975–1994

Amounts in dollars. A single range applies to single, head-of-household and joint returns. No investment income limit applied. Filers without qualifying children first qualified in 1994. In this table 1+ covers counts one through three and 2+ covers counts two and three. The end column gives the published cutoff. A continuous credit can reach zero at a slightly different point when the IRS rounds the maximum.

| Year | Children | Earned income amount | Maximum | In % | Out % | Start | End | Authority |
|---|---|---:|---:|---:|---:|---:|---:|---|
| 1975 | 1+ | 4,000 | 400 | 10 | 10 | 4,000 | 8,000 | [Pub. L. 94-12 §204](https://www.govinfo.gov/content/pkg/STATUTE-89/pdf/STATUTE-89-Pg26.pdf#page=5) |
| 1976 | 1+ | 4,000 | 400 | 10 | 10 | 4,000 | 8,000 | [Pub. L. 94-455 §401(c)](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=38) |
| 1977 | 1+ | 4,000 | 400 | 10 | 10 | 4,000 | 8,000 | [Pub. L. 94-455 §401(c)](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=38) |
| 1978 | 1+ | 4,000 | 400 | 10 | 10 | 4,000 | 8,000 | [Pub. L. 95-30 §103(b)](https://www.govinfo.gov/content/pkg/STATUTE-91/pdf/STATUTE-91-Pg126.pdf#page=14) |
| 1979 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1980 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1981 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1982 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1983 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1984 | 1+ | 5,000 | 500 | 10 | 12.5 | 6,000 | 10,000 | [Pub. L. 95-600 §§103–104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) |
| 1985 | 1+ | 5,000 | 550 | 11 | 12²⁄₉ | 6,500 | 11,000 | [Pub. L. 98-369 §1042](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=550) |
| 1986 | 1+ | 5,000 | 550 | 11 | 12²⁄₉ | 6,500 | 11,000 | [Pub. L. 98-369 §1042](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=550) |
| 1987 | 1+ | 6,080 | 851.20 | 14 | 10 | 6,920 | 15,432 | [Pub. L. 99-514 §111](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=23), [IRS Doc. 6209, code 292](https://www.irs.gov/pub/irs-utl/6209_Section8B_2015.pdf#page=27) |
| 1988 | 1+ | 6,240 | 874 | 14 | 10 | 9,840 | 18,576 | [Pub. L. 99-514 §111](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=23), [IRS Circular E, p. 12](https://www.irs.gov/pub/irs-prior/p15--1988.pdf#page=12) |
| 1989 | 1+ | 6,500 | 910 | 14 | 10 | 10,240 | 19,340 | [Rev. Proc. 88-56 §6](https://www.govinfo.gov/content/pkg/GOVPUB-T22-620cc5a588d849c91ff319f0315765f9/pdf/GOVPUB-T22-620cc5a588d849c91ff319f0315765f9-2.pdf#page=737) |
| 1990 | 1+ | 6,810 | 953.40 | 14 | 10 | 10,730 | 20,264 | [Rev. Proc. 90-7 §6.02](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-1.pdf#page=446) |
| 1991 | 1 | 7,140 | 1,192 | 16.7 | 11.93 | 11,250 | 21,250 | [Rev. Proc. 90-64 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-2.pdf#page=686), [Rev. Proc. 91-46 §2](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=767) |
| 1991 | 2+ | 7,140 | 1,235 | 17.3 | 12.36 | 11,250 | 21,250 | [Rev. Proc. 90-64 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-2.pdf#page=686), [Rev. Proc. 91-46 §2](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=767) |
| 1992 | 1 | 7,520 | 1,324 | 17.6 | 12.57 | 11,840 | 22,370 | [Rev. Proc. 91-65 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=879) |
| 1992 | 2+ | 7,520 | 1,384 | 18.4 | 13.14 | 11,840 | 22,370 | [Rev. Proc. 91-65 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=879) |
| 1993 | 1 | 7,750 | 1,434 | 18.5 | 13.21 | 12,200 | 23,050 | [Rev. Proc. 92-102 §5](https://www.irs.gov/pub/irs-tege/rp92_102.pdf#page=3) |
| 1993 | 2+ | 7,750 | 1,511 | 19.5 | 13.93 | 12,200 | 23,050 | [Rev. Proc. 92-102 §5](https://www.irs.gov/pub/irs-tege/rp92_102.pdf#page=3) |
| 1994 | 0 | 4,000 | 306 | 7.65 | 7.65 | 5,000 | 9,000 | [Pub. L. 103-66 §13131(a)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=123), [1994 IRS Pub. 596, p. 1](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=1) |
| 1994 | 1 | 7,750 | 2,038 | 26.3 | 15.98 | 11,000 | 23,755 | [Pub. L. 103-66 §13131(a)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=123), [1994 IRS Pub. 596, p. 1](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=1) |
| 1994 | 2+ | 8,425 | 2,528 | 30 | 17.68 | 11,000 | 25,296 | [Pub. L. 103-66 §13131(a)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=123), [1994 IRS Pub. 596, p. 1](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=1) |

### Which dependents count in 1975–1986?

A dependent parent could establish head of household status. Both heads of household and joint filers still needed a child for the EIC.

* **1975–78.** The taxpayer had to pay more than half the cost of a shared U.S. home. In [1975](https://www.irs.gov/pub/irs-prior/i1040--1975.pdf#page=8), the child had to qualify as a dependent and be under 19 or a student. [P.L. 94-455 §401(c)(2)](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=38) broadened the rule. From [1976](https://www.irs.gov/pub/irs-prior/i1040--1976.pdf#page=2) through [1978](https://www.irs.gov/pub/irs-prior/i1040--1978.pdf#page=2), a child under 19, a full-time student, or a disabled dependent child could qualify.
* **1979–86.** [P.L. 95-600 §104(e)](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) expressly excluded parent-based head of household status from the EIC test. Joint filers and qualifying surviving spouses generally had to claim a resident child as a dependent. For heads of household, an unmarried child or descendant could qualify at any age. A married child generally had to be a dependent. See the [1979](https://www.irs.gov/pub/irs-prior/i1040--1979.pdf#page=2) and [1983](https://www.irs.gov/pub/irs-prior/i1040--1983.pdf#page=16) instructions. In [1985](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=16) and [1986](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=16), the shared U.S. residence requirement fell from a full year to more than half the year, except for surviving spouses.

TAXSIM lacks relationship, residence, student and disability inputs. For [1975–86](../tests/cases/fed-eic-1975-86-child.csv) it uses the same estimate as in `law87`. With individual ages, any positive age below 19 counts. From 1979 to 1986 a dependent of 19 or older also counts if at least 15 years younger than the filer, or than the older of two joint filers. Zero leaves a slot unused. The estimate can miss eligible adult children, and it can count an adult relative who isn't a child. With [counts](../tests/cases/fed-eic-1975-86-child-counts.csv), `numlt(19,d)` uses `dep18` (including an explicit zero) subject to the [lower bounds from narrower counts](../README.md#csv-options). If the header omits both individual ages and `dep18`, the estimate falls back to [all dependents](../tests/cases/fed-eic-1975-86-child-legacy.csv).

### Corrections for 1987–1994

| Year and applicable returns | Main | Corrected and expected | Authority |
|---|---:|---:|---|
| 1987, 1+, both, maximum | $851 | $851.20 | [IRS Doc. 6209, code 292](https://www.irs.gov/pub/irs-utl/6209_Section8B_2015.pdf#page=27), p. 8B-27, “$851.20 for 198712-198811”. 14% × $6,080 gives $851.20. |
| 1990, 1+, both, maximum | $953 | $953.40 | [Rev. Proc. 90-7 §6.02](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-1.pdf#page=446), 1990-1 C.B. 434, “maximum credit allowable will be $953.40”. 14% × $6,810 gives $953.40. |
| 1991, 2+, both, phase-in | 17.03% | 17.3% | [Rev. Proc. 90-64 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-2.pdf#page=686), “17.3 percent”. [Pub. L. 101-508 §11111(a)](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=410), 104 Stat. 1388-409, “2 or more qualifying children 17.3 12.36”. |
| 1994, one child, both, phase-in | 26% | 26.3% | [Pub. L. 103-66 §13131(a)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=123), 107 Stat. 434, “1 qualifying child 26.3 15.98”. |

### Sources and interpretation

* The early credit was in IRC §43, subsequently redesignated §32. [Pub. L. 98-369 §1042](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=550) specifies the 1985–86 phase-out rate of 12²⁄₉% (11/90).
* [Pub. L. 99-514 §111](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=23) sets the 1987–88 rates and indexing. The [1987 Form 1040 instructions, p. 2](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=2) give a $15,432 limit and round the maximum to $851. The exact maximum in IRS Doc. 6209 implies an earned income amount of $851.20 / 14% = $6,080 and a start of $15,432 − $851.20 / 10% = $6,920. These agree with [JCT table A-2](https://www.govinfo.gov/content/pkg/GOVPUB-Y4_T19_4-PURL-LPS75162/pdf/GOVPUB-Y4_T19_4-PURL-LPS75162.pdf#page=38). The $6,075 base in [preliminary IRS statistics](https://www.irs.gov/pub/irs-soi/89rpsprbul.pdf#page=16) would give only $850.50.
* [IRS Circular E, p. 12](https://www.irs.gov/pub/irs-prior/p15--1988.pdf#page=12) gives a 1988 maximum of “$874”. The $6,240 earned income amount and $9,840 start come from the JCT table and remain unverified against an annual revenue procedure. The unrounded product of $873.60 explains the $18,576 cutoff in the [1988 Form 1040 instructions, p. 2](https://www.irs.gov/pub/irs-prior/i1040--1988.pdf#page=2). For 1990, Rev. Proc. 90-7 specifies cents even though Doc. 6209 lists $953.
* [Rev. Proc. 90-64 §5.03](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-2.pdf#page=686) originally gave $21,242. [Rev. Proc. 91-46 §2](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=767), 1991-2 C.B. 757, replaced §§5.03–5.05 and added §5.06. The tables “phase out the credits completely at $21,250”, matching the [1991 Form 1040 instructions, pp. 49–50](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=49). The continuous basic credit is already zero at $21,242 for both child tiers. The 1991–93 schedules here exclude the separate young-child and health insurance supplements.
* [Rev. Proc. 93-49 §2.04](https://www.govinfo.gov/content/pkg/GOVPUB-T22-ead415109da2009feda00f43f5903456/pdf/GOVPUB-T22-ead415109da2009feda00f43f5903456-2.pdf#page=595) defers inflation adjustments “until 1995”. The 1994 transition schedule sets the amounts and rates. [1994 IRS Pub. 596, p. 1](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=1) gives all three maxima and cutoffs.

## 1995–2008

| Year | Children | Earned income amount | Maximum | In % | Out % | S start | S end | J start | J end | Investment limit |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1995 | 0 | 4,100 | 314 | 7.65 | 7.65 | 5,130 | 9,230 | 5,130 | 9,230 | — |
| 1995 | 1 | 6,160 | 2,094 | 34 | 15.98 | 11,290 | 24,396 | 11,290 | 24,396 | — |
| 1995 | 2+ | 8,640 | 3,110 | 36 | 20.22 | 11,290 | 26,673 | 11,290 | 26,673 | — |
| 1996 | 0 | 4,220 | 323 | 7.65 | 7.65 | 5,280 | 9,500 | 5,280 | 9,500 | 2,200 |
| 1996 | 1 | 6,330 | 2,152 | 34 | 15.98 | 11,610 | 25,078 | 11,610 | 25,078 | 2,200 |
| 1996 | 2+ | 8,890 | 3,556 | 40 | 21.06 | 11,610 | 28,495 | 11,610 | 28,495 | 2,200 |
| 1997 | 0 | 4,340 | 332 | 7.65 | 7.65 | 5,430 | 9,770 | 5,430 | 9,770 | 2,250 |
| 1997 | 1 | 6,500 | 2,210 | 34 | 15.98 | 11,930 | 25,760 | 11,930 | 25,760 | 2,250 |
| 1997 | 2+ | 9,140 | 3,656 | 40 | 21.06 | 11,930 | 29,290 | 11,930 | 29,290 | 2,250 |
| 1998 | 0 | 4,460 | 341 | 7.65 | 7.65 | 5,570 | 10,030 | 5,570 | 10,030 | 2,300 |
| 1998 | 1 | 6,680 | 2,271 | 34 | 15.98 | 12,260 | 26,473 | 12,260 | 26,473 | 2,300 |
| 1998 | 2+ | 9,390 | 3,756 | 40 | 21.06 | 12,260 | 30,095 | 12,260 | 30,095 | 2,300 |
| 1999 | 0 | 4,530 | 347 | 7.65 | 7.65 | 5,670 | 10,200 | 5,670 | 10,200 | 2,350 |
| 1999 | 1 | 6,800 | 2,312 | 34 | 15.98 | 12,460 | 26,928 | 12,460 | 26,928 | 2,350 |
| 1999 | 2+ | 9,540 | 3,816 | 40 | 21.06 | 12,460 | 30,580 | 12,460 | 30,580 | 2,350 |
| 2000 | 0 | 4,610 | 353 | 7.65 | 7.65 | 5,770 | 10,380 | 5,770 | 10,380 | 2,400 |
| 2000 | 1 | 6,920 | 2,353 | 34 | 15.98 | 12,690 | 27,413 | 12,690 | 27,413 | 2,400 |
| 2000 | 2+ | 9,720 | 3,888 | 40 | 21.06 | 12,690 | 31,152 | 12,690 | 31,152 | 2,400 |
| 2001 | 0 | 4,760 | 364 | 7.65 | 7.65 | 5,950 | 10,710 | 5,950 | 10,710 | 2,450 |
| 2001 | 1 | 7,140 | 2,428 | 34 | 15.98 | 13,090 | 28,281 | 13,090 | 28,281 | 2,450 |
| 2001 | 2+ | 10,020 | 4,008 | 40 | 21.06 | 13,090 | 32,121 | 13,090 | 32,121 | 2,450 |
| 2002 | 0 | 4,910 | 376 | 7.65 | 7.65 | 6,150 | 11,060 | 7,150 | 12,060 | 2,550 |
| 2002 | 1 | 7,370 | 2,506 | 34 | 15.98 | 13,520 | 29,201 | 14,520 | 30,201 | 2,550 |
| 2002 | 2+ | 10,350 | 4,140 | 40 | 21.06 | 13,520 | 33,178 | 14,520 | 34,178 | 2,550 |
| 2003 | 0 | 4,990 | 382 | 7.65 | 7.65 | 6,240 | 11,230 | 7,240 | 12,230 | 2,600 |
| 2003 | 1 | 7,490 | 2,547 | 34 | 15.98 | 13,730 | 29,666 | 14,730 | 30,666 | 2,600 |
| 2003 | 2+ | 10,510 | 4,204 | 40 | 21.06 | 13,730 | 33,692 | 14,730 | 34,692 | 2,600 |
| 2004 | 0 | 5,100 | 390 | 7.65 | 7.65 | 6,390 | 11,490 | 7,390 | 12,490 | 2,650 |
| 2004 | 1 | 7,660 | 2,604 | 34 | 15.98 | 14,040 | 30,338 | 15,040 | 31,338 | 2,650 |
| 2004 | 2+ | 10,750 | 4,300 | 40 | 21.06 | 14,040 | 34,458 | 15,040 | 35,458 | 2,650 |
| 2005 | 0 | 5,220 | 399 | 7.65 | 7.65 | 6,530 | 11,750 | 8,530 | 13,750 | 2,700 |
| 2005 | 1 | 7,830 | 2,662 | 34 | 15.98 | 14,370 | 31,030 | 16,370 | 33,030 | 2,700 |
| 2005 | 2+ | 11,000 | 4,400 | 40 | 21.06 | 14,370 | 35,263 | 16,370 | 37,263 | 2,700 |
| 2006 | 0 | 5,380 | 412 | 7.65 | 7.65 | 6,740 | 12,120 | 8,740 | 14,120 | 2,800 |
| 2006 | 1 | 8,080 | 2,747 | 34 | 15.98 | 14,810 | 32,001 | 16,810 | 34,001 | 2,800 |
| 2006 | 2+ | 11,340 | 4,536 | 40 | 21.06 | 14,810 | 36,348 | 16,810 | 38,348 | 2,800 |
| 2007 | 0 | 5,590 | 428 | 7.65 | 7.65 | 7,000 | 12,590 | 9,000 | 14,590 | 2,900 |
| 2007 | 1 | 8,390 | 2,853 | 34 | 15.98 | 15,390 | 33,241 | 17,390 | 35,241 | 2,900 |
| 2007 | 2+ | 11,790 | 4,716 | 40 | 21.06 | 15,390 | 37,783 | 17,390 | 39,783 | 2,900 |
| 2008 | 0 | 5,720 | 438 | 7.65 | 7.65 | 7,160 | 12,880 | 10,160 | 15,880 | 2,950 |
| 2008 | 1 | 8,580 | 2,917 | 34 | 15.98 | 15,740 | 33,995 | 18,740 | 36,995 | 2,950 |
| 2008 | 2+ | 12,060 | 4,824 | 40 | 21.06 | 15,740 | 38,646 | 18,740 | 41,646 | 2,950 |

### Corrections for 1995–2008

| Year | Filers and children | Parameter | Main | Corrected and expected |
|---|---|---|---:|---:|
| 1995 | Both 0 | End | 9,234 | 9,230 |
| 1995 | J 1, 2, 3 | Start | 11,300 | 11,290 |
| 1995 | Both 0 | Start | 5,150 | 5,130 |
| 1996 | Both 0 | End | 9,677 | 9,500 |
| 1996 | J 1, 2, 3 | Start | 11,650 | 11,610 |
| 1996 | Both 0 | Start | 5,300 | 5,280 |
| 1997 | S 1 | End | 25,750 | 25,760 |
| 1997 | J 1, 2, 3 | Start | 11,950 | 11,930 |
| 1997 | Both 0 | Start | 5,450 | 5,430 |
| 1998 | J 1, 2, 3 | Start | 12,300 | 12,260 |
| 1998 | Both 0 | Start | 5,600 | 5,570 |
| 1999 | Both 0 | End | 10,195 | 10,200 |
| 1999 | J 1 | End | 26,910 | 26,928 |
| 1999 | Both 2, 3 | End | 30,590 | 30,580 |
| 1999 | J 1, 2, 3 | Start | 12,500 | 12,460 |
| 1999 | Both 0 | Start | 5,700 | 5,670 |
| 2000 | Both 0 | End | 10,300 | 10,380 |
| 2000 | J 1 | End | 27,450 | 27,413 |
| 2000 | J 1, 2, 3 | Start | 12,700 | 12,690 |
| 2000 | Both 0 | Start | 5,800 | 5,770 |
| 2002 | S 0 | Start | 6,050 | 6,150 |
| 2002 | J 0 | Start | 7,050 | 7,150 |
| 2003 | S 0 | End | 11,233 | 11,230 |
| 2003 | J 0 | End | 12,233 | 12,230 |
| 2005 | J 1 | Start | 16,400 | 16,370 |
| 2005 | S 0 | Start | 6,550 | 6,530 |
| 2005 | J 0 | Start | 8,550 | 8,530 |
| 2006 | J 1 | Start | 16,850 | 16,810 |
| 2006 | J 0 | Start | 8,750 | 8,740 |

### Sources for 1995–2008

[IRC §32(b)(1)(A)–(B)](https://www.govinfo.gov/content/pkg/USCODE-1997-title26/pdf/USCODE-1997-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf#page=2) sets the rates, including the 1995 transition for two or more qualifying children. The annual tables through 2001 have one phaseout schedule for all eligible filers. [EGTRRA §303(a)(1), (i), Pub. L. 107-16](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=19) adds a joint increase of “$1,000” for 2002–04 and $2,000 for 2005–07, then $3,000 for 2008. The joint threshold with children is $14,370 + $2,000 = $16,370 for 2005 and $14,810 + $2,000 = $16,810 for 2006.

[Pub. L. 104-193 §909(a), (c)](https://www.irs.gov/pub/irs-irbs/irb96-46.pdf#page=5) sets the ordinary 1996 investment limit at $2,200. Its narrow exception defers the reduction from $2,350 until 1997 for certain advance-payment certificate holders. TAXSIM has no separate parameter for this exception. [Notice 2001-12](https://www.irs.gov/pub/irs-drop/n-01-12.pdf#page=2) specifies Part I of Rev. Proc. 2001-13 for 2001. The IRS maximums, rates and annual investment limits match main for the ordinary cases.

The excerpts give the corrected IRS amounts. Through 2000 the three groups, in order, are one child, two or more children, and no children. A pair within a group gives the start and end. TAXSIM columns 2 and 3 both use the two-or-more schedule.

| Tax year | Revenue procedure and section | IRS table excerpts for corrected entries |
|---|---|---|
| 1995 | [94-72 §3.03, reproduced in the notes to 26 USC §1](https://www.govinfo.gov/content/pkg/USCODE-1994-title26/pdf/USCODE-1994-title26.pdf#page=28) | “$11,290” • “$11,290” • “$ 5,130 $ 9,230” |
| 1996 | [95-53 §3.03](https://www.irs.gov/pub/irs-irbs/cb95-02.pdf#page=456) | “$11,610” • “$11,610” • “$ 5,280 $ 9,500” |
| 1997 | [96-59 §3.03](https://www.irs.gov/pub/irs-irbs/irb96-53.pdf#page=20) | “$11,930 $25,760” • “$11,930” • “$ 5,430” |
| 1998 | [97-57 §3.03](https://www.irs.gov/pub/irs-drop/rp97-57.pdf#page=6), [continued on p. 7](https://www.irs.gov/pub/irs-drop/rp97-57.pdf#page=7) | “$12,260” • “$12,260” • “$ 5,570” |
| 1999 | [98-61 §3.03](https://www.irs.gov/pub/irs-drop/rp-98-61.pdf#page=12) | “$12,460 $26,928” • “$12,460 $30,580” • “$ 5,670 $10,200” |
| 2000 | [99-42 §3.03](https://www.irs.gov/pub/irs-drop/rp-99-42.pdf#page=7) | “$12,690 $27,413” • “$12,690” • “$ 5,770 $10,380” |
| 2001 | [2001-13 §3.03, Part I](https://www.irs.gov/pub/irs-drop/rp-01-13.pdf#page=8) | No differences |
| 2002 | [2001-59 §3.05](https://www.irs.gov/pub/irs-drop/rp-01-59.pdf#page=7) | Childless starts, S “$ 6,150” and J “$ 7,150” |
| 2003 | [2002-70 §3.06](https://www.irs.gov/pub/irs-drop/rp-02-70.pdf#page=9) | Childless ends, S “$11,230” and J “$12,230” |
| 2004 | [2003-85 §3.06](https://www.irs.gov/pub/irs-drop/rp-03-85.pdf#page=7) | No differences |
| 2005 | [2004-71 §3.06](https://www.irs.gov/pub/irs-drop/rp-04-71.pdf#page=7) | S 0 “$ 6,530” • J 1 “$16,370” • J 0 “$ 8,530” |
| 2006 | [2005-70 §3.06](https://www.irs.gov/pub/irs-drop/rp-05-70.pdf#page=8) | J 1 “$16,810” • J 0 “$ 8,740” |
| 2007 | [2006-53 §3.07](https://www.irs.gov/pub/irs-drop/rp-06-53.pdf#page=10) | No differences |
| 2008 | [2007-66 §3.07](https://www.irs.gov/pub/irs-drop/rp-07-66.pdf#page=9) | No differences |

## 2009–2025

| Year | Children | Earned income amount | Maximum | In % | Out % | S start | S end | J start | J end | Investment limit |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2009 | 0 | 5,970 | 457 | 7.65 | 7.65 | 7,470 | 13,440 | 12,470 | 18,440 | 3,100 |
| 2009 | 1 | 8,950 | 3,043 | 34 | 15.98 | 16,420 | 35,463 | 21,420 | 40,463 | 3,100 |
| 2009 | 2 | 12,570 | 5,028 | 40 | 21.06 | 16,420 | 40,295 | 21,420 | 45,295 | 3,100 |
| 2009 | 3 | 12,570 | 5,657 | 45 | 21.06 | 16,420 | 43,279 | 21,420 | 48,279 | 3,100 |
| 2010 | 0 | 5,980 | 457 | 7.65 | 7.65 | 7,480 | 13,460 | 12,490 | 18,470 | 3,100 |
| 2010 | 1 | 8,970 | 3,050 | 34 | 15.98 | 16,450 | 35,535 | 21,460 | 40,545 | 3,100 |
| 2010 | 2 | 12,590 | 5,036 | 40 | 21.06 | 16,450 | 40,363 | 21,460 | 45,373 | 3,100 |
| 2010 | 3 | 12,590 | 5,666 | 45 | 21.06 | 16,450 | 43,352 | 21,460 | 48,362 | 3,100 |
| 2011 | 0 | 6,070 | 464 | 7.65 | 7.65 | 7,590 | 13,660 | 12,670 | 18,740 | 3,150 |
| 2011 | 1 | 9,100 | 3,094 | 34 | 15.98 | 16,690 | 36,052 | 21,770 | 41,132 | 3,150 |
| 2011 | 2 | 12,780 | 5,112 | 40 | 21.06 | 16,690 | 40,964 | 21,770 | 46,044 | 3,150 |
| 2011 | 3 | 12,780 | 5,751 | 45 | 21.06 | 16,690 | 43,998 | 21,770 | 49,078 | 3,150 |
| 2012 | 0 | 6,210 | 475 | 7.65 | 7.65 | 7,770 | 13,980 | 12,980 | 19,190 | 3,200 |
| 2012 | 1 | 9,320 | 3,169 | 34 | 15.98 | 17,090 | 36,920 | 22,300 | 42,130 | 3,200 |
| 2012 | 2 | 13,090 | 5,236 | 40 | 21.06 | 17,090 | 41,952 | 22,300 | 47,162 | 3,200 |
| 2012 | 3 | 13,090 | 5,891 | 45 | 21.06 | 17,090 | 45,060 | 22,300 | 50,270 | 3,200 |
| 2013 | 0 | 6,370 | 487 | 7.65 | 7.65 | 7,970 | 14,340 | 13,310 | 19,680 | 3,300 |
| 2013 | 1 | 9,560 | 3,250 | 34 | 15.98 | 17,530 | 37,870 | 22,870 | 43,210 | 3,300 |
| 2013 | 2 | 13,430 | 5,372 | 40 | 21.06 | 17,530 | 43,038 | 22,870 | 48,378 | 3,300 |
| 2013 | 3 | 13,430 | 6,044 | 45 | 21.06 | 17,530 | 46,227 | 22,870 | 51,567 | 3,300 |
| 2014 | 0 | 6,480 | 496 | 7.65 | 7.65 | 8,110 | 14,590 | 13,540 | 20,020 | 3,350 |
| 2014 | 1 | 9,720 | 3,305 | 34 | 15.98 | 17,830 | 38,511 | 23,260 | 43,941 | 3,350 |
| 2014 | 2 | 13,650 | 5,460 | 40 | 21.06 | 17,830 | 43,756 | 23,260 | 49,186 | 3,350 |
| 2014 | 3 | 13,650 | 6,143 | 45 | 21.06 | 17,830 | 46,997 | 23,260 | 52,427 | 3,350 |
| 2015 | 0 | 6,580 | 503 | 7.65 | 7.65 | 8,240 | 14,820 | 13,750 | 20,330 | 3,400 |
| 2015 | 1 | 9,880 | 3,359 | 34 | 15.98 | 18,110 | 39,131 | 23,630 | 44,651 | 3,400 |
| 2015 | 2 | 13,870 | 5,548 | 40 | 21.06 | 18,110 | 44,454 | 23,630 | 49,974 | 3,400 |
| 2015 | 3 | 13,870 | 6,242 | 45 | 21.06 | 18,110 | 47,747 | 23,630 | 53,267 | 3,400 |
| 2016 | 0 | 6,610 | 506 | 7.65 | 7.65 | 8,270 | 14,880 | 13,820 | 20,430 | 3,400 |
| 2016 | 1 | 9,920 | 3,373 | 34 | 15.98 | 18,190 | 39,296 | 23,740 | 44,846 | 3,400 |
| 2016 | 2 | 13,930 | 5,572 | 40 | 21.06 | 18,190 | 44,648 | 23,740 | 50,198 | 3,400 |
| 2016 | 3 | 13,930 | 6,269 | 45 | 21.06 | 18,190 | 47,955 | 23,740 | 53,505 | 3,400 |
| 2017 | 0 | 6,670 | 510 | 7.65 | 7.65 | 8,340 | 15,010 | 13,930 | 20,600 | 3,450 |
| 2017 | 1 | 10,000 | 3,400 | 34 | 15.98 | 18,340 | 39,617 | 23,930 | 45,207 | 3,450 |
| 2017 | 2 | 14,040 | 5,616 | 40 | 21.06 | 18,340 | 45,007 | 23,930 | 50,597 | 3,450 |
| 2017 | 3 | 14,040 | 6,318 | 45 | 21.06 | 18,340 | 48,340 | 23,930 | 53,930 | 3,450 |
| 2018 | 0 | 6,780 | 519 | 7.65 | 7.65 | 8,490 | 15,270 | 14,170 | 20,950 | 3,500 |
| 2018 | 1 | 10,180 | 3,461 | 34 | 15.98 | 18,660 | 40,320 | 24,350 | 46,010 | 3,500 |
| 2018 | 2 | 14,290 | 5,716 | 40 | 21.06 | 18,660 | 45,802 | 24,350 | 51,492 | 3,500 |
| 2018 | 3 | 14,290 | 6,431 | 45 | 21.06 | 18,660 | 49,194 | 24,350 | 54,884 | 3,500 |
| 2019 | 0 | 6,920 | 529 | 7.65 | 7.65 | 8,650 | 15,570 | 14,450 | 21,370 | 3,600 |
| 2019 | 1 | 10,370 | 3,526 | 34 | 15.98 | 19,030 | 41,094 | 24,820 | 46,884 | 3,600 |
| 2019 | 2 | 14,570 | 5,828 | 40 | 21.06 | 19,030 | 46,703 | 24,820 | 52,493 | 3,600 |
| 2019 | 3 | 14,570 | 6,557 | 45 | 21.06 | 19,030 | 50,162 | 24,820 | 55,952 | 3,600 |
| 2020 | 0 | 7,030 | 538 | 7.65 | 7.65 | 8,790 | 15,820 | 14,680 | 21,710 | 3,650 |
| 2020 | 1 | 10,540 | 3,584 | 34 | 15.98 | 19,330 | 41,756 | 25,220 | 47,646 | 3,650 |
| 2020 | 2 | 14,800 | 5,920 | 40 | 21.06 | 19,330 | 47,440 | 25,220 | 53,330 | 3,650 |
| 2020 | 3 | 14,800 | 6,660 | 45 | 21.06 | 19,330 | 50,954 | 25,220 | 56,844 | 3,650 |
| 2021 | 0 | 9,820 | 1,502 | 15.3 | 15.3 | 11,610 | 21,430 | 17,560 | 27,380 | 10,000 |
| 2021 | 1 | 10,640 | 3,618 | 34 | 15.98 | 19,520 | 42,158 | 25,470 | 48,108 | 10,000 |
| 2021 | 2 | 14,950 | 5,980 | 40 | 21.06 | 19,520 | 47,915 | 25,470 | 53,865 | 10,000 |
| 2021 | 3 | 14,950 | 6,728 | 45 | 21.06 | 19,520 | 51,464 | 25,470 | 57,414 | 10,000 |
| 2022 | 0 | 7,320 | 560 | 7.65 | 7.65 | 9,160 | 16,480 | 15,290 | 22,610 | 10,300 |
| 2022 | 1 | 10,980 | 3,733 | 34 | 15.98 | 20,130 | 43,492 | 26,260 | 49,622 | 10,300 |
| 2022 | 2 | 15,410 | 6,164 | 40 | 21.06 | 20,130 | 49,399 | 26,260 | 55,529 | 10,300 |
| 2022 | 3 | 15,410 | 6,935 | 45 | 21.06 | 20,130 | 53,057 | 26,260 | 59,187 | 10,300 |
| 2023 | 0 | 7,840 | 600 | 7.65 | 7.65 | 9,800 | 17,640 | 16,370 | 24,210 | 11,000 |
| 2023 | 1 | 11,750 | 3,995 | 34 | 15.98 | 21,560 | 46,560 | 28,120 | 53,120 | 11,000 |
| 2023 | 2 | 16,510 | 6,604 | 40 | 21.06 | 21,560 | 52,918 | 28,120 | 59,478 | 11,000 |
| 2023 | 3 | 16,510 | 7,430 | 45 | 21.06 | 21,560 | 56,838 | 28,120 | 63,398 | 11,000 |
| 2024 | 0 | 8,260 | 632 | 7.65 | 7.65 | 10,330 | 18,591 | 17,250 | 25,511 | 11,600 |
| 2024 | 1 | 12,390 | 4,213 | 34 | 15.98 | 22,720 | 49,084 | 29,640 | 56,004 | 11,600 |
| 2024 | 2 | 17,400 | 6,960 | 40 | 21.06 | 22,720 | 55,768 | 29,640 | 62,688 | 11,600 |
| 2024 | 3 | 17,400 | 7,830 | 45 | 21.06 | 22,720 | 59,899 | 29,640 | 66,819 | 11,600 |
| 2025 | 0 | 8,490 | 649 | 7.65 | 7.65 | 10,620 | 19,104 | 17,730 | 26,214 | 11,950 |
| 2025 | 1 | 12,730 | 4,328 | 34 | 15.98 | 23,350 | 50,434 | 30,470 | 57,554 | 11,950 |
| 2025 | 2 | 17,880 | 7,152 | 40 | 21.06 | 23,350 | 57,310 | 30,470 | 64,430 | 11,950 |
| 2025 | 3 | 17,880 | 8,046 | 45 | 21.06 | 23,350 | 61,555 | 30,470 | 68,675 | 11,950 |

### Sources and corrections for 2009–2025

The IRS prints children in the order 1, 2, 3+, 0. In 2024 and 2025 the joint rows precede the other filing statuses. The [2009 statute, §32(b)(1), (3)](https://www.govinfo.gov/content/pkg/USCODE-2009-title26/pdf/USCODE-2009-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) introduced the 45% third tier. The [2012 Code](https://www.govinfo.gov/content/pkg/USCODE-2012-title26/pdf/USCODE-2012-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) continues that rule and the [2015 Code, §32(b)(1)](https://www.govinfo.gov/content/pkg/USCODE-2015-title26/pdf/USCODE-2015-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) includes it in the regular rates. For 2021 only, [§32(n)(3)](https://www.govinfo.gov/content/pkg/USCODE-2021-title26/pdf/USCODE-2021-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) substitutes “15.3” for “7.65” in both childless rates.

All 136 maximum credits and 17 investment limits for these years match the IRS. All 68 earned income amounts multiplied by the statutory phase-in rates give the published maxima after rounding to nearest dollar, half up.

| Year | IRS Rev. Proc. and section used |
|---|---|
| 2009 | [2009-21 §4](https://www.irs.gov/pub/irs-drop/rp-09-21.pdf#page=5) revises [2008-66 §3.06(1)](https://www.irs.gov/pub/irs-drop/rp-08-66.pdf#page=9), leaving §3.06(2) for the investment limit |
| 2010 | [2009-50 §3.06](https://www.irs.gov/pub/irs-drop/rp-09-50.pdf#page=11), [continued on p. 12](https://www.irs.gov/pub/irs-drop/rp-09-50.pdf#page=12) |
| 2011 | [2011-12 §2.04](https://www.irs.gov/pub/irs-drop/rp-11-12.pdf#page=6) |
| 2012 | [2011-52 §3.06](https://www.irs.gov/pub/irs-drop/rp-11-52.pdf#page=11) |
| 2013 | [2013-15 §2.05](https://www.irs.gov/pub/irs-drop/rp-13-15.pdf#page=7) |
| 2014 | [2013-35 §3.06](https://www.irs.gov/pub/irs-drop/rp-13-35.pdf#page=10) |
| 2015 | [2014-61 §3.06](https://www.irs.gov/pub/irs-drop/rp-14-61.pdf#page=10) |
| 2016 | [2015-53 §3.06](https://www.irs.gov/pub/irs-drop/rp-15-53.pdf#page=10) |
| 2017 | [2016-55 §3.05](https://www.irs.gov/pub/irs-drop/rp-16-55.pdf#page=11) |
| 2018 | [2018-18 §3.05, 2018-10 I.R.B. 395](https://www.irs.gov/pub/irs-irbs/irb18-10.pdf#page=12) |
| 2019 | [2018-57 §3.07](https://www.irs.gov/pub/irs-drop/rp-18-57.pdf#page=12) |
| 2020 | [2019-44 §3.07](https://www.irs.gov/pub/irs-drop/rp-19-44.pdf#page=10) |
| 2021 | [2021-23 §4.01](https://www.irs.gov/pub/irs-drop/rp-21-23.pdf#page=4) supersedes [2020-45 §3.07](https://www.irs.gov/pub/irs-drop/rp-20-45.pdf#page=9) |
| 2022 | [2021-45 §3.06](https://www.irs.gov/pub/irs-drop/rp-21-45.pdf#page=10) |
| 2023 | [2022-38 §3.06](https://www.irs.gov/pub/irs-drop/rp-22-38.pdf#page=10) |
| 2024 | [2023-34 §3.06](https://www.irs.gov/pub/irs-drop/rp-23-34.pdf#page=9) |
| 2025 | [2024-40 §2.06](https://www.irs.gov/pub/irs-drop/rp-24-40.pdf#page=9) |

The IRS excerpts below give the exact changed cells from those rows, with table spacing collapsed. “Threshold Phaseout” is the start and “Completed Phaseout” is the end. S includes heads of household and J means joint.

| Year | Status and children | Parameter | Main | Corrected and expected | Quoted IRS cells |
|---|---|---|---:|---:|---|
| 2010 | S 1, 2, 3+ | Start | 16,460 | 16,450 | “$16,450 $16,450 $16,450” |
| 2010 | J 3+ | End | 48,352 | 48,362 | “$48,362” |
| 2011 | J 0 | Start | 12,590 | 12,670 | “$12,670” |
| 2011 | J 1, 2, 3+ | Start | 21,690 / 21,690 / 21,790 | 21,770 | “$21,770 $21,770 $21,770” |
| 2011 | S 0 | End | 13,740 | 13,660 | “$13,660” |
| 2011 | S 1, 2 | End | 36,132 / 41,044 | 36,052 / 40,964 | “$36,052 $40,964” |
| 2011 | J 3+, 0 | End | 48,998 / 18,470 | 49,078 / 18,740 | “$49,078 $18,740” |
| 2012 | S 1, 2, 3+, 0 | Start | 17,100 for 1+, 7,750 for 0 | 17,090 for 1+, 7,770 for 0 | “$17,090 $17,090 $17,090 $7,770” |
| 2012 | J 0 | Start | 13,000 | 12,980 | “$12,980” |
| 2015 | S 1, 2, 3+, 0 | Start | 18,150 for 1+, 8,250 for 0 | 18,110 for 1+, 8,240 for 0 | “$18,110 $18,110 $18,110 $ 8,240” |
| 2015 | J 1, 2, 3+ | Start | 23,650 | 23,630 | “$23,630 $23,630 $23,630” |
| 2020 | S 3+ | End | 50,594 | 50,954 | “$50,954” |
| 2022 | S 3+ | End | 53,059 | 53,057 | “$53,057” |
| 2022–25 | Both 0 | Phase-in | 7.64999985694885% | 7.65% | [§32(b)(1)](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/pdf/USCODE-2024-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) “No qualifying children 7.65 .............. 7.65” |

The last row concerns the precision of the Fortran constant in builds before #457, where `4*.0765` first rounded the four rates to single precision. `4*.0765d0` assigns the statutory rate in double precision, matching the phase-out rate. Since #457 the build also compiles unsuffixed literals in double precision.

## Checking the corrected cells

The 107 wage-only returns in [fed-eitc-parameters.csv](../tests/cases/fed-eitc-parameters.csv) cover 100 corrected cells. They retain IDs 41–147 from [the federal audit](https://github.com/PolicyEngine/taxsim/pull/276). There are 12 maximum credits, 56 starts, 25 ends and seven phase-in rates. Each rate has one case per filing status. The expected `v25` amounts use the formula above. For a joint return with one child in 2005, wages of $17,370 give $2,662 − 15.98% × ($17,370 − $16,370) = $2,502.20.

* IDs 41–46 use $6,180 of wages in 1987 and IDs 47–52 use $6,910 in 1990. These plateau cases show the full $0.20 and $0.40 increases. The increases also carry into the phase-out until the credit approaches zero.
* The 1991 and 1994 phase-in rows use $5,000. The 2022–25 childless rows use $5,030.
* Each corrected start has a row $1,000 above it. Each corrected end has a row $101 below it. [tests/run.py](../tests/run.py) uses [fed-eitc-thresholds.csv](../tests/cases/fed-eitc-thresholds.csv) to check the end itself through the `AM` diagnostic. That check also verifies the 1991 cutoff at $21,250 while keeping the zero-credit cases at $21,242 and $21,243.
* For households with three children before 2009 the federal credit uses the highest tier available that year. Through 1990 it also groups two children with one. The test runner compares the repeated higher-tier starts, ends and maxima directly in the arrays.
