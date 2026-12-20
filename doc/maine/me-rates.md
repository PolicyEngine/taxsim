# Maine individual income tax schedules, 1986–2025

## 1986–88

[PL 1985 c. 535 §§14–15](https://lldc.mainelegislature.org/Open/Laws/1985/1985_PL_c535.pdf#page=8)
and [PL 1987 c. 430](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c430.pdf#page=4)
give three schedules with indexed cutoffs. Use the printed amounts for
[1986](https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1986.pdf#page=25)
and [1987](https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1987.pdf#page=27).
The rates are 1%, 2%, 3%, 6%, 7%, 8%, 9.2% and 10%. A separate return
uses the single schedule. A qualifying surviving spouse uses the joint
schedule. The joint standard deduction can reach $3,100.

[PL 1987 c. 819 §§2, 4, 6–7, 15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c819.pdf#page=5)
sets 1988 rates of 2%, 4%, 6% and 8%. Single and separate brackets start
at $6,000, $10,000 and $16,250, head of household at $10,000, $15,000
and $22,000, and joint at $13,000, $20,000 and $30,000. Apply these to
Maine AGI less any adjusted itemized deductions above the federal
standard amount. Then apply the [1988 credits](me-elderly-allowed.md).

## 1993–2012

Each pair gives the **lower bound / tax at that bound**, in dollars. Below
the first bound, Maine takes 2% of taxable income. In the three higher
brackets, add 4.5%, 7% or 8.5% of the excess, respectively, to the base.
Use the new bracket at equality. Separate filers and single dependents use
the single schedule. Joint filers and qualifying surviving spouses use
schedule 3.

| Year and source | Single or separate | Head of household | Joint |
|---|---|---|---|
| [1993–97][97], [1998][98], [1999][99], [2000][00], [2001][01] | 4150/83, 8250/268, 16500/846 | 6200/124, 12400/403, 24750/1268 | 8250/165, 16500/536, 33000/1691 |
| [2002][02] | 4200/84, 8350/271, 16700/856 | 6300/126, 12500/405, 25050/1284 | 8400/168, 16700/542, 33400/1711 |
| [2003][03] | 4250/85, 8450/274, 16950/869 | 6400/128, 12700/412, 25450/1305 | 8500/170, 16950/550, 33950/1740 |
| [2004][04] | 4350/87, 8650/281, 17350/890 | 6550/131, 13000/421, 26050/1335 | 8700/174, 17350/563, 34700/1778 |
| [2005][05] | 4450/89, 8850/287, 17700/907 | 6650/133, 13250/430, 26600/1365 | 8900/178, 17700/574, 35450/1817 |
| [2006][06] | 4550/91, 9100/296, 18250/937 | 6850/137, 13650/443, 27400/1406 | 9150/183, 18250/593, 36550/1874 |
| [2007][07] | 4750/95, 9450/307, 18950/972 | 7150/143, 14200/460, 28450/1458 | 9500/190, 18950/615, 37950/1945 |
| [2008][08] | 4850/97, 9700/315, 19450/998 | 7300/146, 14550/472, 29200/1498 | 9750/195, 19450/632, 38900/1994 |
| [2009][09] | 5050/101, 10050/326, 20150/1033 | 7600/152, 15100/490, 30250/1551 | 10150/203, 20150/653, 40350/2067 |
| [2010][10] | 4950/99, 9850/320, 19750/1013 | 7450/149, 14800/480, 29650/1520 | 9950/199, 19750/640, 39550/2026 |
| [2011][11] | 5000/100, 9950/323, 19950/1023 | 7500/150, 14900/483, 29900/1533 | 10000/200, 19950/648, 39900/2045 |
| [2012][12] | 5100/102, 10150/329, 20350/1043 | 7650/153, 15200/493, 30500/1564 | 10200/204, 20350/661, 40700/2086 |

The [1991 law, parts YY, ZZ and CCC](https://lldc.mainelegislature.org/Open/Laws/1991/1991_PL_c591.pdf#page=176)
ends the temporary surcharge after 1992 and carries forward the indexed
brackets. The [1997 Compendium, pp. 13–14][97] records no bracket
adjustments for 1992–97 and prints all three schedules. The [1996 Tax
Alert](https://www.maine.gov/future/sites/maine.gov.revenue/files/inline-files/1996sep.pdf#page=1)
also confirms these amounts. [PL 1999, c. 731, part T](https://web.legislature.maine.gov/ros/LOM/LOM119th/5Pub701-750/5Pub701-750-50.htm)
sets the 2000–02 schedules and indexes each cutoff from 2003.

Two Compendium figures conflict with the rest of their respective rows.
[36 M.R.S. §5111(1-B)](https://legislature.maine.gov/statutes/36/title36sec5111.html)
confirms the 2002 single 7% bracket starts at $8,350 and uses $8,350
for the excess calculation. The [October 2004 Tax Alert, p. 2](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/2004oct.pdf#page=2)
confirms $8,900 as the 2005 joint 4.5% threshold.

All 108 base taxes in the table match the sum of whole-dollar taxes on
completed brackets, rounding half dollars up in each bracket. For example,
the 1999 single base at $8,250 is $83 + round($184.50) = $268 and
the next base is $268 + round($577.50) = $846.

## Hand checks

Amounts in dollars. The first ten rows are `me-rate-schedules`. The
remaining five come from [the issue's seven examples](https://github.com/PolicyEngine/taxsim/issues/287).
The middle column subtracts the standard deduction and any exemptions.

| Row | Year | Taxable income | Tax calculation | Tax to cents |
|---|---|---|---|---:|
| 1 | 1999 | 8949.99 − 700 = 8249.99 | 83 + 4099.99 × 4.5% | 267.50 |
| 2 | 1999 | 8950 − 700 = 8250 | 268 + 0 × 7% | 268.00 |
| 3 | 1999 | 8950.01 − 700 = 8250.01 | 268 + 0.01 × 7% | 268.00 |
| 4 | 1999 | 9000 − 700 = 8300 | 268 + 50 × 7% | 271.50 |
| 5 | 1999 | 17200 − 700 = 16500 | 846 + 0 × 8.5% | 846.00 |
| 6 | 2002 | 10000 − 750 = 9250 | 271 + 900 × 7% | 334.00 |
| 7 | 2005 | 60000 − 8300 − 5700 = 46000 | 1817 + 10550 × 8.5% | 2713.75 |
| 8 | 2009 | 50000 − 8350 − 5700 = 35950 | 1551 + 5700 × 8.5% | 2035.50 |
| 9 | 2010 | 35000 − 4775 − 2850 = 27375 | 1013 + 7625 × 8.5% | 1661.13 |
| 10 | 2012 | 30000 − 950 = 29050 | 1043 + 8700 × 8.5% | 1782.50 |
| Issue 1 | 2000 | 60000 − 4400 − 2850 = 52750 | 846 + 36250 × 8.5% | 3927.25 |
| Issue 2 | 2006 | 60000 − 7550 − 5700 = 46750 | 1406 + 19350 × 8.5% | 3050.75 |
| Issue 3 | 2010 | 60000 − 5700 − 2850 = 51450 | 1013 + 31700 × 8.5% | 3707.50 |
| Issue 4 | 2012 | 60000 − 11900 − 5700 = 42400 | 2086 + 1700 × 8.5% | 2230.50 |
| Issue 7 | 2006 | 60000 − 8600 − 5700 = 45700 | 1874 + 9150 × 8.5% | 2651.75 |

In row 1 the one-cent marginal rate calculation crosses the $8,250
boundary. The printed base adds a half-dollar jump. The bracket rate
is 4.5% and [TAXSIM caps the reported marginal rate](../../src/taxsim.for#L396)
at 999%.

The original pending snapshot for row 8 still took $18,800 and showed
$1,218. The [2009 schedule and deduction][09] give $8,350 for a head
of household, which shifts this return into the top bracket.

## Other schedules used for comparison

[§5111](https://legislature.maine.gov/statutes/36/title36sec5111.html)
sets the rates and [§5403](https://legislature.maine.gov/statutes/36/title36sec5403.html)
governs indexing. [PL 1989 c.495 §§1, 3, 7][89] introduced the indexed
schedules and exemption. The 1989–90 rates are 2%, 4.5%, 7% and 8.5%.
With the temporary surcharge, the 1991–92 rates are 2.1%, 4.725%,
7.35%, 8.925% and 9.89%. The printed joint base at $75,000 is $5,524.
Rounding each completed bracket separately would give $5,525.
In 2013–15 the rates are 0%, 6.5% and 7.95%. Maine suspended indexing for 2014 and 2015, keeping
the 2013 cutoffs and bases. From 2016 the rates are 5.8%, 6.75% and
7.15%. Each pair again shows the lower bound and base tax.

| Year and source | Single or separate | Head of household | Joint | Per exemption |
|---|---|---|---|---:|
| [1989][89] | 4000/80, 8000/260, 16000/820 | 6000/120, 12000/390, 24000/1230 | 8000/160, 16000/520, 32000/1640 | 2000 |
| [1990][90] | 4050/81, 8100/263, 16200/830 | 6100/122, 12150/394, 24300/1245 | 8100/162, 16200/527, 32400/1661 | 2050 |
| [1991–92][91] | 4150/87, 8250/281, 16500/887, 37500/2761 | 6200/130, 12400/423, 24750/1331, 56250/4142 | 8250/173, 16500/563, 33000/1776, 75000/5524 | 2100 |
| [2013][13], [2014][14], [2015][15] | 5200/0, 20900/1021 | 7850/0, 31350/1528 | 10450/0, 41850/2041 | 3900, 3950, 4000 |
| [2016][16] | 21050/1221, 37500/2331 | 31550/1830, 56250/3497 | 42100/2442, 75000/4663 | 4050 |
| [2017][17] | 21100/1224, 50000/3175 | 31650/1836, 75000/4762 | 42250/2451, 100000/6349 | 4050 |
| [2018][18] | 21450/1244, 50750/3222 | 32150/1865, 76150/4835 | 42900/2488, 101550/6447 | 4150 |
| [2019][19] | 21850/1267, 51700/3282 | 32750/1900, 77550/4924 | 43700/2535, 103400/6565 | 4200 |
| [2020][20] | 22200/1288, 52600/3340 | 33300/1931, 78900/5009 | 44450/2578, 105200/6679 | 4300 |
| [2021][21] | 22450/1302, 53150/3374 | 33650/1952, 79750/5064 | 44950/2607, 106350/6752 | 4300 |
| [2022][22] | 23000/1334, 54450/3457 | 34500/2001, 81700/5187 | 46000/2668, 108900/6914 | 4450 |
| [2023][23] | 24500/1421, 58050/3686 | 36750/2132, 87100/5531 | 49050/2845, 116100/7371 | 4700 |
| [2024][24] | 26050/1511, 61600/3911 | 39050/2265, 92450/5870 | 52100/3022, 123250/7825 | 5000 |
| [2025][25] | 26800/1554, 63450/4028 | 40200/2332, 95150/6041 | 53600/3109, 126900/8057 | 5150 |

For the comparison returns, [§5126](https://legislature.maine.gov/statutes/36/title36sec5126.html)
counts federal exemptions through 2017. Despite the 2014 Compendium's
$3,900, [2014 federal Form 1040, line 42](https://www.irs.gov/pub/irs-prior/f1040--2014.pdf#page=2)
and the [Maine Treasurer, p. A-49](https://www.maine.gov/treasurer/sites/maine.gov.treasurer/files/inline-files/bond_os_june15.pdf#page=68)
both confirm $3,950. From 2018 [§5126-A](https://legislature.maine.gov/statutes/36/title36sec5126-A.html)
counts only the taxpayer and eligible spouse. The dependent filer has no
personal exemption in either period. The table gives amounts before any
high-income phase-out.

[89]: https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c495.pdf#page=5
[90]: https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1992.pdf#page=23
[91]: https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1992a.pdf#page=22
[97]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/1997COMPEND.pdf#page=17
[98]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/1998COMPEND.pdf#page=30
[99]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/1999COMPEND.pdf#page=28
[00]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2000COMPEND.pdf#page=28
[01]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2001COMPEND.pdf#page=28
[02]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2002COMPEND.pdf#page=10
[03]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2003COMPEND.pdf#page=10
[04]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2004COMPEND.pdf#page=10
[05]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2005COMPEND.pdf#page=10
[06]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2006COMPEND.pdf#page=11
[07]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2007COMPEND.pdf#page=11
[08]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2008COMPEND.pdf#page=11
[09]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2009COMPEND.pdf#page=12
[10]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2010COMPEND.pdf#page=11
[11]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2011COMPEND.pdf#page=11
[12]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2012COMPEND.pdf#page=11
[13]: https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2013COMPEND.pdf#page=11
[14]: https://legislature.maine.gov/doc/143#page=11
[15]: https://www.maine.gov/REVENUE/forms/1040/2015/1040_rate_sched_2015.pdf#page=1
[16]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ta_november2015_vol25_iss11.pdf#page=3
[17]: https://legislature.maine.gov/doc/2036#page=11
[18]: https://legislature.maine.gov/doc/2482#page=11
[19]: https://www.maine.gov/REVENUE/forms/1040/2019/RateSched_2019.pdf#page=1
[20]: https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_gen_instr.pdf#page=14
[21]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2021.pdf#page=1
[22]: https://legislature.maine.gov/doc/10017#page=10
[23]: https://legislature.maine.gov/doc/11167#page=10
[24]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf#page=1
[25]: https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2025.pdf#page=1
