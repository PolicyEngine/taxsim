# Federal earned income credit, 1975–2025

TAXSIM uses a continuous credit. Under [IRC §32(a)](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/pdf/USCODE-2024-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf), the phaseout applies to “adjusted gross income (or, if greater, the earned income)” above the applicable start. For wages alone the credit is

```
min(wages × phase-in rate,
    max(0, maximum − phase-out rate × max(0, wages − start)))
```

The annual tables give the source amounts. S means single or head of household, J means joint and 3 means three or more qualifying children. Dollars are nominal. Each year’s investment limit applies to both statuses and every child count.

* Through 1986, `law60.for` and `law79.for` set the parameters directly. From 1987, `eiccr` in `misc.for` uses `rtbase`, `rtless`, `crmax`, `ymaxf` and `dy`. It reads the published completed phaseout (`amax`) for diagnostics. Some state calculations use it directly. For example, the 2020 New Mexico qualifying-year calculation can now read $50,954 from the shared table.
* The earned income amount is the statutory base for calculating the maximum. The federal formula has no independent earned income amount parameter. It stops increasing at the published maximum, which can include rounding. A rounded maximum also means that the continuous credit can reach zero a few dollars away from the published end. The 2019 and 2020 earned income amounts stored separately in `priorrebate` agree with the procedures.
* I extracted the cited government PDFs with `pdftotext -layout`, checking scans where the text layer was missing or garbled. I compared the indexed arrays by year, status and child count, including repeated entries in the higher child tiers. The rate columns come from the applicable statutes where the procedures give only dollar amounts. Quoted table entries retain the source order with whitespace collapsed.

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

### Corrections through 1994

| Year and applicable returns | Main | Corrected and expected | Text of authority |
|---|---:|---:|---|
| 1975–84 phase-in and 1975–78 phase-out, 1+, both | 10.000000149% | 10% | [Pub. L. 94-12 §204](https://www.govinfo.gov/content/pkg/STATUTE-89/pdf/STATUTE-89-Pg26.pdf#page=5) applies “10 percent of so much of” to both amounts. [Pub. L. 95-600 §104](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10) retains that phase-in rate. The double-precision literal avoids rounding the rate to single precision first. |
| 1985–86 phase-in, 1+, both | 10.999999940% | 11% | [Pub. L. 98-369 §1042(a)](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=550) specifies “11 percent”. The double-precision literal avoids rounding the rate to single precision first. |
| 1985–86, 1+, both, phase-out | 12.22% | 12²⁄₉% | [Pub. L. 98-369 §1042](https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=550), 98 Stat. 1043, “12²⁄₉ percent of so much of the adjusted gross income”. The rate equals 11/90 and eliminates exactly $550 over $4,500. |
| 1987, 1+, both, maximum | $851 | $851.20 | [IRS Doc. 6209, code 292](https://www.irs.gov/pub/irs-utl/6209_Section8B_2015.pdf#page=27), p. 8B-27, “$851.20 for 198712-198811”. 14% × $6,080 gives $851.20. |
| 1990, 1+, both, maximum | $953 | $953.40 | [Rev. Proc. 90-7 §6.02](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-1.pdf#page=446), 1990-1 C.B. 434, “The maximum credit allowable will be $953.40”. 14% × $6,810 gives $953.40. |
| 1991, 2+, both, phase-in | 17.03% | 17.3% | [Rev. Proc. 90-64 §5](https://www.govinfo.gov/content/pkg/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43/pdf/GOVPUB-T22-cd76c958c56200689d4a52922f58eb43-2.pdf#page=686), “17.3 percent for a taxpayer with two or more qualifying children”. [Pub. L. 101-508 §11111(a)](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=410), 104 Stat. 1388-409, “2 or more qualifying children 17.3 12.36”. |
| 1994, one child, both, phase-in | 26% | 26.3% | [Pub. L. 103-66 §13131(a)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=123), 107 Stat. 434, “1 qualifying child 26.3 15.98”. |

### Sources and interpretation

* The early credit was in IRC §43, subsequently redesignated §32. The unindexed amounts use the statutes. The 1975–78 maximum and endpoints follow from their rates and amounts. The 1977 extension covers 1978. The 1985 PDF text layer garbles the fraction, so the scan controls.
* For 1987 and 1988 no annual revenue procedure was located in the historical IRS Cumulative Bulletins. [Pub. L. 99-514 §111](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=23) sets both rates and indexing. [JCT, table A-2](https://www.govinfo.gov/content/pkg/GOVPUB-Y4_T19_4-PURL-LPS75162/pdf/GOVPUB-Y4_T19_4-PURL-LPS75162.pdf#page=38) gives the indexed earned amounts, starts and ends. The [1987 Form 1040 instructions, p. 2](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=2) print the $15,432 cutoff and round the maximum to $851. The [preliminary IRS statistics for 1987](https://www.irs.gov/pub/irs-soi/89rpsprbul.pdf#page=16) give $6,075 as the base. I used the JCT’s $6,080 because it reproduces both the exact $851.20 in IRS Doc. 6209 and the published end of $6,920 + $851.20 / 0.10 = $15,432. For 1988, [IRS Circular E, p. 12](https://www.irs.gov/pub/irs-prior/p15--1988.pdf#page=12) says “For 1988 the EIC can be as much as $874.” IRS Doc. 6209 also gives $874. The unrounded product $873.60 explains the published $18,576 endpoint. For 1990 the annual procedure specifies cents even though Doc. 6209 lists $953.
* The 1991 endpoint reflects [Rev. Proc. 91-46 §2](https://www.govinfo.gov/content/pkg/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b/pdf/GOVPUB-T22-230e9ab8cec1063f9dc7bb07bfd4740b-2.pdf#page=767), which replaced the initial schedule with a $21,250 cutoff. The 1991–93 rows cover the basic EIC. Those procedures also give conditional supplemental credits for young children and health insurance. They have separate eligibility rules and no corresponding parameters in the federal basic-credit tables.
* [Rev. Proc. 93-49 §2.04](https://www.govinfo.gov/content/pkg/GOVPUB-T22-ead415109da2009feda00f43f5903456/pdf/GOVPUB-T22-ead415109da2009feda00f43f5903456-2.pdf#page=595) says “the earned income credit amounts will not be adjusted for inflation until 1995.” The enacted 1994 transition schedule fixes the amounts and rates. [1994 IRS Pub. 596, p. 1](https://www.irs.gov/pub/irs-prior/p596--1994.pdf#page=1) gives all three maxima and cutoffs.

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

[IRC §32(b)(1)(A)–(B)](https://www.govinfo.gov/content/pkg/USCODE-1997-title26/pdf/USCODE-1997-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf#page=2) sets the rates, including the 1995 transition for two or more qualifying children. The annual tables through 2001 have one phaseout schedule for all eligible filers. [EGTRRA §303(a)(1), (i), Pub. L. 107-16](https://www.govinfo.gov/content/pkg/PLAW-107publ16/pdf/PLAW-107publ16.pdf#page=19) adds a joint increase of “$1,000 in the case of taxable years beginning in 2002, 2003, and 2004” and $2,000 for 2005–07, then $3,000 for 2008. The joint threshold with children is $14,370 + $2,000 = $16,370 for 2005 and $14,810 + $2,000 = $16,810 for 2006.

[Pub. L. 104-193 §909(a), (c)](https://www.irs.gov/pub/irs-irbs/irb96-46.pdf#page=5) sets the ordinary 1996 investment limit at $2,200. Its narrow exception defers the reduction from $2,350 until 1997 for certain advance-payment certificate holders. TAXSIM has no separate parameter for this exception. [Notice 2001-12](https://www.irs.gov/pub/irs-drop/n-01-12.pdf#page=2) specifies Part I of Rev. Proc. 2001-13 for 2001. The IRS maximums, rates and annual investment limits match main for the ordinary cases.

The table quotes the relevant IRS cells in printed order, collapsing whitespace and line breaks. Through 1997, the phaseout rows show rate, start, end. From 1998 through 2001 they show maximum, earned income amount, start, end. From 2002 they list one child, two or more, then none. The two-or-more schedule covers both TAXSIM columns 2 and 3.

| Tax year | Revenue procedure and section | IRS table excerpts for corrected entries |
|---|---|---|
| 1995 | [94-72 §3.03, reproduced in the notes to 26 USC §1](https://www.govinfo.gov/content/pkg/USCODE-1994-title26/pdf/USCODE-1994-title26.pdf#page=28) | “1 child 15.98 $11,290 $24,396” • “2 or more children 20.22 $11,290 $26,673” • “no children 7.65 $ 5,130 $ 9,230” |
| 1996 | [95-53 §3.03](https://www.irs.gov/pub/irs-irbs/cb95-02.pdf#page=456) | “1 child 15.98 $11,610 $25,078” • “2 or more children 21.06 $11,610 $28,495” • “no children 7.65 $ 5,280 $ 9,500” |
| 1997 | [96-59 §3.03](https://www.irs.gov/pub/irs-irbs/irb96-53.pdf#page=20) | “1 child 15.98 $11,930 $25,760” • “2 or more children 21.06 $11,930 $29,290” • “No children 7.65 $ 5,430 $ 9,770” |
| 1998 | [97-57 §3.03](https://www.irs.gov/pub/irs-drop/rp97-57.pdf#page=6) | “1 $2,271 $6,680 $12,260 $26,473” • “2 or more $3,756 $9,390 $12,260 $30,095” • “None $ 341 $4,460 $ 5,570 $10,030” |
| 1999 | [98-61 §3.03](https://www.irs.gov/pub/irs-drop/rp-98-61.pdf#page=12) | “1 $2,312 $6,800 $12,460 $26,928” • “2 or more $3,816 $9,540 $12,460 $30,580” • “None $ 347 $4,530 $ 5,670 $10,200” |
| 2000 | [99-42 §3.03](https://www.irs.gov/pub/irs-drop/rp-99-42.pdf#page=7) | “1 $2,353 $6,920 $12,690 $27,413” • “2 or more $3,888 $9,720 $12,690 $31,152” • “None $ 353 $4,610 $ 5,770 $10,380” |
| 2001 | [2001-13 §3.03, Part I](https://www.irs.gov/pub/irs-drop/rp-01-13.pdf#page=8) | No differences |
| 2002 | [2001-59 §3.05](https://www.irs.gov/pub/irs-drop/rp-01-59.pdf#page=7) | “Threshold Phaseout Amount $13,520 $13,520 $ 6,150” • “Threshold Phaseout Amount $14,520 $14,520 $ 7,150 (Married Filing Jointly)” |
| 2003 | [2002-70 §3.06](https://www.irs.gov/pub/irs-drop/rp-02-70.pdf#page=9) | “Completed Phaseout Amount $29,666 $33,692 $11,230” • “Completed Phaseout Amount $30,666 $34,692 $12,230 (Married Filing Jointly)” |
| 2004 | [2003-85 §3.06](https://www.irs.gov/pub/irs-drop/rp-03-85.pdf#page=7) | No differences |
| 2005 | [2004-71 §3.06](https://www.irs.gov/pub/irs-drop/rp-04-71.pdf#page=7) | “Threshold Phaseout Amount $14,370 $14,370 $ 6,530” • “Threshold Phaseout Amount $16,370 $16,370 $ 8,530 (Married Filing Jointly)” |
| 2006 | [2005-70 §3.06](https://www.irs.gov/pub/irs-drop/rp-05-70.pdf#page=8) | “Threshold Phaseout Amount $16,810 $16,810 $ 8,740 (Married Filing Jointly)” |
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

I extracted the “Number of Qualifying Children” table and the “Excessive Investment Income” paragraph from each IRS PDF with `pdftotext -layout`. The IRS prints children in the order 1, 2, 3+, 0. In 2024 and 2025 the joint rows precede the other filing statuses. The [2009 statute, §32(b)(1), (3)](https://www.govinfo.gov/content/pkg/USCODE-2009-title26/pdf/USCODE-2009-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) introduced the 45% third tier. The [2012 Code](https://www.govinfo.gov/content/pkg/USCODE-2012-title26/pdf/USCODE-2012-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) continues that rule and the [2015 Code, §32(b)(1)](https://www.govinfo.gov/content/pkg/USCODE-2015-title26/pdf/USCODE-2015-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) includes it in the regular rates. For 2021 only, [§32(n)(3)](https://www.govinfo.gov/content/pkg/USCODE-2021-title26/pdf/USCODE-2021-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) directs “substituting ‘‘15.3’’ for ‘‘7.65’’ each place it appears therein.”

All 136 maximum credits and 17 investment limits for these years match the IRS. All 68 earned income amounts multiplied by the statutory phase-in rates give the published maxima after rounding to nearest dollar, half up.

| Year | IRS Rev. Proc. and section used |
|---|---|
| 2009 | [2009-21 §4](https://www.irs.gov/pub/irs-drop/rp-09-21.pdf#page=5) revises [2008-66 §3.06(1)](https://www.irs.gov/pub/irs-drop/rp-08-66.pdf#page=9), leaving §3.06(2) for the investment limit |
| 2010 | [2009-50 §3.06](https://www.irs.gov/pub/irs-drop/rp-09-50.pdf#page=11) |
| 2011 | [2011-12 §2.04](https://www.irs.gov/pub/irs-drop/rp-11-12.pdf#page=5) |
| 2012 | [2011-52 §3.06](https://www.irs.gov/pub/irs-drop/rp-11-52.pdf#page=10) |
| 2013 | [2013-15 §2.05](https://www.irs.gov/pub/irs-drop/rp-13-15.pdf#page=6) |
| 2014 | [2013-35 §3.06](https://www.irs.gov/pub/irs-drop/rp-13-35.pdf#page=9) |
| 2015 | [2014-61 §3.06](https://www.irs.gov/pub/irs-drop/rp-14-61.pdf#page=9) |
| 2016 | [2015-53 §3.06](https://www.irs.gov/pub/irs-drop/rp-15-53.pdf#page=9) |
| 2017 | [2016-55 §3.05](https://www.irs.gov/pub/irs-drop/rp-16-55.pdf#page=10) |
| 2018 | [2018-18 §3.05, 2018-10 I.R.B. 395](https://www.irs.gov/pub/irs-irbs/irb18-10.pdf#page=12) |
| 2019 | [2018-57 §3.07](https://www.irs.gov/pub/irs-drop/rp-18-57.pdf#page=12) |
| 2020 | [2019-44 §3.07](https://www.irs.gov/pub/irs-drop/rp-19-44.pdf#page=9) |
| 2021 | [2021-23 §4.01](https://www.irs.gov/pub/irs-drop/rp-21-23.pdf#page=3) supersedes [2020-45 §3.07](https://www.irs.gov/pub/irs-drop/rp-20-45.pdf#page=9) |
| 2022 | [2021-45 §3.06](https://www.irs.gov/pub/irs-drop/rp-21-45.pdf#page=9) |
| 2023 | [2022-38 §3.06](https://www.irs.gov/pub/irs-drop/rp-22-38.pdf#page=9) |
| 2024 | [2023-34 §3.06](https://www.irs.gov/pub/irs-drop/rp-23-34.pdf#page=8) |
| 2025 | [2024-40 §2.06](https://www.irs.gov/pub/irs-drop/rp-24-40.pdf#page=8) |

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

The last row concerns the precision of the Fortran constant. `4*.0765` first rounds the four rates to single precision. `4*.0765d0` assigns the statutory rate in double precision, matching the phase-out rate.

## Checking the corrected cells

The 147 returns in `tests/cases/fed-eitc-parameters.csv` use wages alone. Their expected `v25` amounts use the rates, maxima and thresholds above. For example, for a joint return with one child in 2005, wages of $17,370 give $2,662 − 15.98% × ($17,370 − $16,370) = $2,502.20.

* The early rows exercise half-cent rounding, the midpoint and end of the 1985–86 phaseout, and the 1987 and 1990 plateaus. The 1991 and 1994 phase-in rows use $5,000. The 2022–25 childless rows use $5,030.
* Each corrected start has a row $1,000 above it. Each corrected end has a row $101 below it. The end itself is checked through the `AM` diagnostic in `tests/run.py`. A test of the credit alone would miss a mistyped end.
* For households with three children before 2009 the federal credit uses the highest tier available that year. Through 1990 it also groups two children with one. The repeated higher-tier cells were checked directly in the arrays.
