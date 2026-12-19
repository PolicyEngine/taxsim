# Maine deductions and credits · PR #346, round 3

Main is `origin/main` at `1c9c611`. Before is `f78210c`. Revised
is the uncommitted checkout. References are to [20me.for](../../src/20me.for)
unless stated otherwise. Dollar amounts below zero are refunds.

**All eight deduction and rate examples marked for correction now
match the review's legal amounts.** The 2019 separate return gives
7.15% and option 49 leaves a $2,000 itemized deduction.
The 2016 alimony and rental-loss examples again give the right total
refund. The rental-loss credit split is still wrong. The disclosures
below cover the property and SALT cases, the 2021 federal loss limit
and the 2012 federal elderly-credit limit. No federal source changed.

Against main, Maine tax changed on 13,872 returns in seed 287 and
10,973 in seed 346. Federal tax changed on 6,463 and 5,966. All
33,580 schedule checks passed on the modeled taxable income.
Holding other lines and the federal election fixed, **48 sample net
taxes were farther from the reference**. The [property credit](#property-credit)
accounts for 28 and [nondependent SALT](#nondependent-salt) for 20.
Another 43 returns moved farther on the credit or deduction alone.
The [federal dependencies](#prior-federal-dependencies) still prevent
a clean result on the review's 2021 tax and 2012 rate.

## Changes

The property and sales credits stay with [#269](https://github.com/PolicyEngine/taxsim/pull/269).
The 2016 property credit no longer reads the saved home tax or applies
a separate loss adjustment. The 2018–20 nondependent SALT calculation
also stays on main's formula.

[36 M.R.S. §5125(1)–(4)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
and [PL 2017 c.474, B §§3 and 26](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC474.asp)
govern itemization. Schedule 2 starts with federal Schedule A line 17,
removes line 5e and includes lines 5b and 5c before the SALT cap.
TAXSIM stores federal itemization in `c(24)` and deductible SALT in
`c(215)`. The property lines are inputs. [nlaw.for](../../src/nlaw.for#L50)
restores the omitted input before the state runs, so `meitem` excludes
the option 49 line. The federal total already reflects exclusions
such as mortgage interest or `otheritem`. Medical expenses in `c(20)`
remain outside the itemized cap.

All years of the branch that dropped other expenses start from federal
itemization. See Schedule 2 lines 1–7 for
[2021](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_2_dwnldff.pdf),
[2022](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/22_1040me_sched_2_ff.pdf),
[2023](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/23_1040me_sched_2_ff_0.pdf),
[2024](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040me_sched_2%20_ff.pdf)
and [2025](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_2_fillable.pdf).
The examples assume expenses deductible against taxable income and
consistent elections by separate spouses. The input cannot distinguish
expenses attributable to Maine-exempt income.

## Annual worksheets

[§5124-B](https://legislature.maine.gov/statutes/36/title36sec5124-B.html),
[§5124-C](https://legislature.maine.gov/statutes/36/title36sec5124-C.html),
[§5125(4),(6)–(7)](https://legislature.maine.gov/statutes/36/title36sec5125.html),
[§5126](https://legislature.maine.gov/statutes/36/title36sec5126.html),
[§5126-A](https://legislature.maine.gov/statutes/36/title36sec5126-A.html)
and [§5403](https://legislature.maine.gov/statutes/36/title36sec5403.html)
set the formulas and indexing. The table gives starts from each
year's line 17 and 18 worksheets in single / joint / head / separate
order. Separate filers use the single deduction threshold. Deduction
widths are 75,000 / 150,000 / 112,500 / 75,000. From 2018 the exemption
width is 125,000 or 62,500 if separate. No missing worksheets. Through
2015 there was no such Maine deduction phase-out. The 2013–17 exemption
continues to follow IRC §151 and the [round 2 shifted-year rules](me-round-2.md#printed-schedules-and-personal-exemptions).

| Year | Deduction start, single or separate / joint / head | Exemption start, single / joint / head / separate | Itemized cap |
|---|---|---|---:|
| [2016](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=4) | 70000 / 140000 / 105000 | [Federal line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2016.pdf#page=41) | 28450 |
| [2017](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/17_1040me_book_dwnld_sept18.pdf#page=4) | 70000 / 140000 / 105000 | [Federal line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=41) | 28600 |
| [2018](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=4) | 80000 / 160000 / 120000 | 266700 / 320000 / 293350 / 160000 | 29050 |
| [2019](https://www.maine.gov/REVENUE/forms/1040/2019/19_1040me_instr_noncon_jul.pdf#page=4) | 81450 / 162950 / 122200 | 271650 / 325950 / 298800 / 162975 | 29550 |
| [2020](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_gen_instr.pdf#page=6) | 82900 / 165800 / 124350 | 276350 / 331600 / 304000 / 165800 | 30050 |
| [2021](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_book_gen_instr_revMay2022.pdf#page=4) | 83850 / 167700 / 125750 | 279500 / 335400 / 307450 / 167700 | 30400 |
| [2022](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/22_1040me_book_gen_instruc_revisedFeb23.pdf#page=4) | 85850 / 171700 / 128750 | 286200 / 343400 / 314800 / 171700 | 31150 |
| [2023](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/23_1040me_book_gen_instr.pdf#page=4) | 91500 / 183050 / 137300 | 305150 / 366100 / 335650 / 183050 | 33200 |
| [2024](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040me_book_gen_instr.pdf#page=4) | 97150 / 194300 / 145750 | 323900 / 388650 / 356300 / 194325 | [35250](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040es_wkst_ff.pdf#page=2) |
| [2025](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_gen_instr_w_cover_pg.pdf#page=5) | 100000 / 200050 / 150000 | 333450 / 400100 / 366750 / 200050 | [36300](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040es_dwnld_ff.pdf#page=2) |

## Review rows

[§5111](https://legislature.maine.gov/statutes/36/title36sec5111.html)
and the [printed schedules by year](me-rates.md) give the taxes below.
`v33` is exemption, `v34` and `v35` show deductions before phase-out,
`v36` is taxable income and `v37` is the property credit. Tax is
`siitax` unless stated otherwise. Rates are percentages.

### Deductions and rates

Lines 174–179 and 652–654 use `meitem` (940–953) for dependents
from 2018 and all federal itemizers from 2021. The cap at 608 changes
only for 2024. For the 2025 separate return,
[§5122(2)(M-3)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
and [Schedule 1S](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_1s_fillable.pdf#page=2)
leave 80% of $48,216, or $38,572.80, deductible against $135,000.
[Schedule A line 9](https://www.irs.gov/pub/irs-prior/f1040sa--2025.pdf)
allows the $20,000 investment interest assumed here.

Lines 222–229 and 655–663 call `mephase` (890–938). It computes
the allowed deduction before netting it against income. Once fully
phased out, no fraction of the trial deduction survives rounding.
Rounding the income base to cents before computing the fraction keeps
the internal dividend increment out of the worksheet. The reduction
itself retains fractional cents for the one-cent wage increment. The
2019 separate return loses its entire deduction at $156,450 and keeps
the exemption through $162,975.

| Input and field | Main | Before | Revised | Law |
|---|---:|---:|---:|---:|
| 2019 separate 160,000 · v36 / staxbc / srate | 155800 / 10718.43 / 7.15 | 155800 / 10725.15 / 6.67 | 155800 / 10725.15 / 7.15 | 155800 / 10725.15 / 7.15 |
| 2019 dependent 45,001 option 49=51 · v35 / v36 / tax | 2000 / 43001 / 2691.69 | 7000 / 38001 / 2357.19 | 2000 / 43001 / 2694.69 | 2000 / 43001 / 2694.69 |
| 2024 ID 6 · v35 / v36 / tax | 20000 / 20000 / 1160 | 35000 / 5000 / 290 | 35250 / 4750 / 275.50 | 35250 / 4750 / 275.50 |
| 2024 ID 7 · v35 / v36 / tax | 35000 / 30000 / 1777.43 | 35000 / 30000 / 1777.63 | 35250 / 29750 / 1760.75 | 35250 / 29750 / 1760.75 |
| 2025 separate pension 115,000 · v32 / v35 | 91605.60 / 0 | 96427.20 / 0 | 96427.20 / 20000 | 96427.20 / 20000 |
| Same · v36 / tax | 72555.60 / 4679.14 | 74677.20 / 4830.74 | 71277.20 / 4587.64 | 71277.20 / 4587.64 |
| 2024 head 145,750 · v36 / tax | 118860.91 / 7457.60 | 118860.91 / 7458.38 | 118850 / 7457.60 | 118850 / 7457.60 |
| 2025 joint 200,050 · v36 / tax | 159760.20 / 10405.68 | 159760.20 / 10406.50 | 159750 / 10405.78 | 159750 / 10405.78 |
| 2025 joint 400,100 · v33 / v36 / tax | 10291.76 / 389808.24 / 26854.12 | 10291.76 / 389808.24 / 26854.94 | 10300 / 389800 / 26854.35 | 10300 / 389800 / 26854.35 |

### Property and sales credits left to #269

[§5219-KK(1)(D) and (2), PL 2013 c.551 §3](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp)
starts in 2014. In 2015 and 2016 the single homeowner examples receive
half the excess over 6% of credit income. [§5213-A](https://legislature.maine.gov/statutes/36/title36sec5213-A.html)
and the [2016 credit worksheet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=13)
require the alimony and rental loss add-backs. In 2024
[§5219-KK(1)(D),(2-D)](https://legislature.maine.gov/statutes/36/title36sec5219-KK.html)
uses 4%. Lines 389–461 and 706–778 retain main's calculations.
[The standard trial](../../src/tcalc.for#L38) clears home tax.

```csv
taxsimid,year,state,mstat,page,intrec,nonprop,otherprop,proptax,pwages,stcg,mortgage,idtl
1,2015,20,1,40,19500,0,0,1690,0,0,0,2
2,2016,20,1,40,18000,-3000,0,1000,0,0,0,2
3,2016,20,1,40,26000,0,-11000,1760,0,0,0,2
4,2024,20,1,40,0,0,0,2000,50050,-3000,10900,2
5,2015,20,1,40,15000,0,0,1500,0,0,0,2
```

| ID and field | Main | Before | Revised | Law |
|---|---:|---:|---:|---:|
| 1 · v36 / staxbc / v37 / tax | 2950 / 0 / 0 / 0 | 9200 / 260 / 0 / 260 | 9200 / 260 / 0 / 260 | 9200 / 260 / 260 / 0 |
| 2 · v37 / tax / srate | 0 / −100 / 0 | 50 / −150 / 3 | 0 / −100 / 0 | 0 / −100 / 0 |
| 3 · property / sales / tax | 0 / 100 / −100 | 100 / 100 / −200 | 0 / 100 / −100 | 100 / 0 / −100 |
| 4 · v37 / tax / srate / frate | 0 / 1605.31 / 6.75 / 12 | 118 / 1487.50 / 10.75 / 10.71 | 118 / 1487.50 / 10.75 / 10.71 | 0 / 1605.50 / 6.75 / 12 |
| 5 · v36 / v37 / tax | 0 / 0 / 0 | 4700 / 0 / 0 | 4700 / 0 / 0 | 4700 / 300 / −300 |

**IDs 1 and 4 end farther from law than main.** On 1 the $6,300
deduction replaces $12,550. The [2015 schedule](https://legislature.maine.gov/doc/951#page=12)
now gives $260 due before credits, exposing a missing $260 refund.
On 4 the correct $14,600 state standard amount beats $12,900 even on
the itemized trial. Main used $12,550 there. The combined optimizer
now selects federal itemization of $14,387.50 to capture the erroneous
$118 property credit. The calculation omits the capital loss add-back.
Four percent of $50,050 is $2,002, above the $2,000 tax. On 2, alimony
paid leaves $18,000 of credit income and a $1,080 threshold. On 3,
the allowable rental loss leaves $26,000 of credit income. The $100
property credit and zero sales credit are reversed. On 5, the correct
taxable amount remains in the zero bracket and both builds miss $300.

The [2016 repeal of the elderly credit](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
at lines 327–329 also exposes missing property credit on the earlier
age-66 control. Main's repealed $36 offset exactly masked the loss.
The $978 tax less $906 yields $36 in addition to the $100 sales credit.
This is another **farther result** on the standard trial.

```csv
taxsimid,year,state,mstat,page,intrec,proptax,idtl,opt1,opt1v
1,2016,20,1,66,15100,978,2,0,0
2,2016,20,1,66,15100,978,2,88,1
3,2016,20,1,66,15100,978,2,51,1
4,2016,20,1,66,15100,978,2,51,2
```

| IDs · v37 / tax / srate | Main | Before | Revised | Law |
|---|---:|---:|---:|---:|
| 1–3 | 0 / −136 / 1.5 | 36 / −136 / 3 | 0 / −100 / 0 | 36 / −136 / 3 |
| 4 | 36 / −172 / 4.5 | 36 / −136 / 3 | 36 / −136 / 3 | 36 / −136 / 3 |

### Nondependent SALT disclosure

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,proptax,idtl
1,2019,20,1,40,80000,10000,10000,2
2,2019,20,6,40,80000,15000,5000,2
3,2019,20,6,40,80000,10000,10000,2
```

| IDs and field | Main | Before | Revised | Law |
|---|---:|---:|---:|---:|
| 1–2 · v35 | 16156.78 | 16149.54 | 16149.54 | 20000 |
| 1–2 · v36 | 59643.22 | 59650.46 | 59650.46 | 55800 |
| 1–2 · tax | 3843.22 | 3850.46 | 3850.46 | 3575.15 |
| 3 · v35 | 10771.75 | 10867.15 | 10867.15 | 20000 |
| 3 · v36 | 65028.25 | 63600 | 63600 | 55800 |
| 3 · tax | 4228.25 | 4132.85 | 4132.85 | 3575.15 |

**Both review rows (1–2) end farther from law.** Under [§5125(3)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
and [2019 Schedule 2](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/19_1040me_2_dwnldff.pdf),
the property tax remains deductible after replacing federal SALT.
Both federal totals are $20,000. Lines 177–179 still subtract state
tax even though property alone fills the cap. The [printed schedule](https://www.maine.gov/REVENUE/forms/1040/2019/RateSched_2019.pdf)
increases tax, reducing the modeled deduction another $7.24. The
separate filer's spouse also itemizes.

ID 3 uses the brief's equal split for the separate filer. Under
IRC §164(b)(6) and [2019 Schedule A line 5e](https://www.irs.gov/pub/irs-prior/f1040sa--2019.pdf),
federal itemization falls to $15,000 with the $5,000 separate SALT cap. The
revised Maine standard deduction of $12,200 now beats the understated
itemized amount. This moves tax $95.40 closer but still leaves a
$557.70 overstatement.

## Description checks and existing snapshots

[§5219-N, PL 1997 c.557 E](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c557.pdf#page=9)
ends eligibility above $2,000 (lines 503–507). What matters for
`srate` is the change in **net** tax. The 2000 and 2002 interest
examples in `me-low-income` 3–4 still show the 999% ceiling. On these
2009 head-of-household returns the [4% Maine credit](https://lldc.mainelegislature.org/Open/Laws/2009/2009_PL_c213.pdf#page=381)
on the [federal EITC](https://www.irs.gov/pub/irs-prior/p596--2009.pdf#page=51)
already covers the $40 tax.

```csv
taxsimid,year,state,mstat,page,depx,age1,pwages,idtl
1,2009,20,3,40,1,10,16050,2
2,2009,20,3,40,1,10,16050.01,2
```

| ID · v36 / tax / srate | Main | Before | Revised | Law |
|---|---:|---:|---:|---:|
| 1 | 0 / 0 / 0 | 2000 / 0 / 0 | 2000 / 0 / 0 | 2000 / 0 / 0 |
| 2 | 0 / 0 / 0 | 2000.01 / 0 / 0 | 2000.01 / 0 / 0 | 2000.01 / 0 / 0 |

The 27 changes to rows already on main break down as follows.

| File | IDs | Reason |
|---|---|---|
| me-dependent-credit-2025 | 3, 4, 5 | Printed schedule increases tax by $0.66, $0.18, $0.19 |
| me-dependent-credit-count | 5 | 2023 schedule reduces tax by $0.43 |
| me-pension-under-55 | 1, 2, 3, 4 | 2024 schedule adds $0.78 on 1–2 before the corrected threshold offsets it, 2025 subtracts $0.40 on 3–4 |
| numlt-age-route and numlt-count-route | 202505, 202506, 202512, 202513, 202516, 202517, 202518 in each | Only `srate` moves from 11.80% to 11.79% at the 11.795% subtraction tie |
| salt-rebates | 15, 16 | 2021 printed schedule reduces tax by $0.35 and feeds back to federal itemization |
| salt-rebates | 17, 18 | 2025 `v34` rises from 12550 to 15000, mortgage still wins |
| me-pension-controls | 3 | 2009 deduction comparison and bracket change, 4.5% to 2%, tax stays $151.86 |

At `f78210c`, **eight** of the 22 grouped rows changed schedule tax
and **fourteen** only moved at the tie. In the revision, six of the
eight change tax and two change only taxable income relative to main. The two
`salt-rebates` tax changes are additional.
On `numlt-age-route` 202505, taxable income remains $12,350, the
bracket 5.8%, tax before credits $716.30 and final tax −$489.53.
The saved `me-dependent-pension.stderr` warning on main is absent.

## Seeded comparisons

Replayed the [287 generator](me-comparison.md#reproducing-the-sample)
and [346 variant](me-round-2.md#random-comparisons) in memory with
`-finit-local-zero`, one process at a time. Main was built in a
temporary detached worktree of a shared local clone inside `build/`.
The original comparisons at `f78210c` reproduced the review counts.
All 2,500 non-Maine controls matched. Numeric counts ignore signed zero.
Federal fields use the [round 2 definition](me-round-2.md#random-comparisons).
Federal AGI and payroll tax never changed.

| Seed | Total / Maine | Version vs main | Any | Maine tax | Higher / lower | Federal fields | Federal tax | Only v34 | Largest absolute Maine change (ID) |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|
| 287 | 27000 / 24500 | Before | 15803 | 13893 | 12039 / 1854 | 7186 | 6470 | 1470 | 3626.16 (24447) |
| 287 | 27000 / 24500 | Revised | 15769 | 13872 | 12022 / 1850 | 7160 | 6463 | 1470 | 3626.16 (24447) |
| 346 | 20000 / 20000 | Before | 12923 | 10951 | 9308 / 1643 | 6547 | 5960 | 1574 | 3807.21 (8820) |
| 346 | 20000 / 20000 | Revised | 12921 | 10973 | 9292 / 1681 | 6535 | 5966 | 1512 | 3807.21 (8820) |

### Annual changes against main

Each seed has five columns. Rate means `srate`, Fed means any federal
field. Each year has 500 Maine rows in seed 287 and 410 through 2007,
405 thereafter in seed 346. All omitted years from 1977 through 1988
have zero changes.

| Year | 287 any | ME tax | Rate | Fed | Fed tax | 346 any | ME tax | Rate | Fed | Fed tax |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1981 | 38 | 35 | 0 | 30 | 28 | 29 | 27 | 0 | 23 | 23 |
| 1989 | 500 | 396 | 153 | 269 | 260 | 410 | 281 | 94 | 207 | 192 |
| 1990 | 500 | 469 | 149 | 321 | 321 | 410 | 363 | 101 | 265 | 265 |
| 1991 | 500 | 463 | 246 | 328 | 328 | 410 | 369 | 205 | 263 | 263 |
| 1992 | 500 | 469 | 245 | 313 | 312 | 410 | 368 | 194 | 271 | 270 |
| 1993 | 500 | 457 | 178 | 279 | 278 | 410 | 370 | 134 | 269 | 266 |
| 1994 | 500 | 463 | 193 | 265 | 263 | 410 | 356 | 140 | 251 | 250 |
| 1995 | 500 | 462 | 172 | 300 | 293 | 410 | 351 | 116 | 250 | 249 |
| 1996 | 500 | 448 | 156 | 287 | 285 | 410 | 354 | 138 | 252 | 251 |
| 1997 | 500 | 449 | 162 | 260 | 259 | 410 | 361 | 156 | 237 | 236 |
| 1998 | 500 | 454 | 165 | 271 | 267 | 410 | 369 | 125 | 249 | 249 |
| 1999 | 500 | 454 | 165 | 273 | 272 | 410 | 348 | 127 | 228 | 226 |
| 2000 | 500 | 447 | 170 | 264 | 264 | 410 | 342 | 133 | 233 | 229 |
| 2001 | 500 | 440 | 179 | 250 | 247 | 410 | 347 | 122 | 222 | 216 |
| 2002 | 500 | 421 | 143 | 249 | 237 | 410 | 344 | 120 | 221 | 212 |
| 2003 | 477 | 414 | 111 | 228 | 197 | 390 | 334 | 87 | 222 | 187 |
| 2004 | 480 | 429 | 117 | 212 | 162 | 389 | 345 | 99 | 212 | 170 |
| 2005 | 471 | 436 | 117 | 217 | 168 | 386 | 350 | 107 | 202 | 176 |
| 2006 | 416 | 348 | 107 | 193 | 148 | 350 | 275 | 99 | 157 | 124 |
| 2007 | 467 | 420 | 110 | 207 | 157 | 364 | 329 | 97 | 187 | 148 |
| 2008 | 466 | 425 | 107 | 204 | 150 | 375 | 329 | 77 | 197 | 153 |
| 2009 | 444 | 412 | 130 | 194 | 145 | 358 | 312 | 85 | 192 | 148 |
| 2010 | 446 | 407 | 98 | 197 | 141 | 360 | 306 | 61 | 177 | 133 |
| 2011 | 452 | 404 | 90 | 200 | 154 | 361 | 317 | 65 | 190 | 148 |
| 2012 | 500 | 421 | 149 | 190 | 149 | 405 | 333 | 103 | 187 | 149 |
| 2013 | 449 | 390 | 64 | 193 | 162 | 354 | 288 | 45 | 167 | 147 |
| 2014 | 438 | 351 | 55 | 163 | 131 | 358 | 283 | 45 | 151 | 134 |
| 2015 | 439 | 359 | 61 | 156 | 131 | 349 | 277 | 40 | 146 | 122 |
| 2016 | 255 | 253 | 25 | 138 | 108 | 201 | 194 | 10 | 131 | 109 |
| 2017 | 225 | 221 | 0 | 136 | 99 | 183 | 180 | 1 | 124 | 100 |
| 2018 | 303 | 249 | 23 | 48 | 43 | 249 | 206 | 29 | 58 | 51 |
| 2019 | 308 | 250 | 33 | 44 | 41 | 261 | 201 | 23 | 58 | 55 |
| 2020 | 297 | 239 | 26 | 46 | 45 | 249 | 188 | 20 | 40 | 39 |
| 2021 | 252 | 246 | 17 | 53 | 53 | 234 | 214 | 26 | 55 | 53 |
| 2022 | 269 | 210 | 29 | 48 | 43 | 251 | 198 | 37 | 57 | 53 |
| 2023 | 292 | 215 | 20 | 31 | 25 | 226 | 182 | 37 | 52 | 42 |
| 2024 | 278 | 199 | 34 | 31 | 26 | 247 | 184 | 39 | 46 | 44 |
| 2025 | 307 | 247 | 79 | 72 | 71 | 252 | 198 | 69 | 86 | 84 |
| All | 15769 | 13872 | 4078 | 7160 | 6463 | 12921 | 10973 | 3206 | 6535 | 5966 |

### Federal feedback

Counts are any federal field / federal tax. Option 91=1 disables
state tax feedback. Option 51 fixes the deduction choice. With
feedback off only the combined optimizer changes federal results.

| Feedback | Option 51 | Seed 287 | Seed 346 |
|---|---|---:|---:|
| On | Default | 7160 / 6463 | 6535 / 5966 |
| Off | Default | 78 / 20 | 90 / 25 |
| Off | 1 standard | 0 / 0 | 0 / 0 |
| Off | 2 itemized | 0 / 0 | 0 / 0 |
| Off | 3 federal election | 0 / 0 | 0 / 0 |

### Sample checks

Independent decimal calculations used the annual tables, including
the printed bases in [me-rates.md](me-rates.md). The diagnostic build
only increased the number of decimals in the output format. It let
me compare the regular binary's `staxbc` to schedule tax on `v36`
plus `samt` before CSV rounding. For the phase-out check I rounded the
income base to cents and kept any 2025 pension reduction at full
precision. These checks all passed.

| Check | Seed 287 | Seed 346 |
|---|---:|---:|
| 1989–2025 schedule tax to cents and bracket within 0.005 percentage point | 18500 | 15080 |
| Standard amounts by status and age, excluding dependent earnings tests | 15100 | 12307 |
| 1997–2012 nondependent, no minimum tax, taxable ≤ $2,000, no positive tax | 1078 | 1038 |
| From 2016, deduction phase-out and taxable income using the reported components, within half a cent | 5000 | 4050 |
| From 2018, personal exemptions including phase-out | 4000 | 3240 |
| Itemization on the changed branches, including the annual cap | 703 | 766 |

The following checks isolate the two disclosed problems. I held the
other lines and the selected federal trial fixed and changed the
indicated line, then compared absolute errors to the cent. The
resulting reference taxes are conditional on those other lines.
They do not independently validate every federal input, election or
unrelated state credit. IDs refer to the linked generators.

#### Property credit

I checked 2,022 and 1,620 returns with positive property tax from
2014 onward. For these inputs the credit-income measure includes wages,
gross Social Security, interest, dividends, pensions, business income
before the half-SE-tax deduction and positive net gains. It adds back
capital losses. **16 and 12 net taxes end farther from the credit-adjusted
amount.** Seed 287 ID 24406 is an additional case where `v37` gets
worse, but the corrected pension calculation moves net tax closer.
Main shows $915.20 property credit on that return. On the other 28
the reported credit itself is identical on main and this revision.

Missing credits on the standard trial interact with the new deductions
and schedules. Four itemizers (287 IDs 20954, 21916, 23052 and 346 ID
12941) have excess credits from missing loss add-backs. The 2015 older
filers with $600 in the table face a different inherited problem.
Main's 2015 age limits in `ptfca` (lines 35–36) are reversed. Removing
the refundable elderly credit exposes the shortfall against the $900
limit. These credit calculations were left to #269.

| Seed | ID | Year | v37 revised / correct | Tax main / revised / with corrected credit |
|---:|---:|---:|---:|---:|
| 287 | 18531 | 2014 | 0 / 220.87 | 233.16 / 645.91 / 425.04 |
| 287 | 18965 | 2014 | 0 / 269.71 | 349.02 / 661.02 / 391.31 |
| 287 | 19036 | 2015 | 0 / 240.40 | 152.88 / 559.13 / 318.73 |
| 287 | 19042 | 2015 | 600 / 674.56 | −699.78 / −600 / −674.56 |
| 287 | 19052 | 2015 | 0 / 310.81 | 0 / 297.31 / −13.50 |
| 287 | 19418 | 2015 | 0 / 229.21 | 469.27 / 875.52 / 646.31 |
| 287 | 20954 | 2018 | 1099.90 / 1011.88 | −745.19 / −914.53 / −826.51 |
| 287 | 21916 | 2020 | 472.55 / 368.40 | 701.02 / 696.09 / 800.24 |
| 287 | 21953 | 2020 | 0 / 126.85 | 1491.22 / 1491.59 / 1364.74 |
| 287 | 21973 | 2020 | 0 / 224.30 | 1346.67 / 1347.04 / 1122.74 |
| 287 | 23052 | 2023 | 202.84 / 162.12 | 1844.45 / 1844.42 / 1885.15 |
| 287 | 23523 | 2024 | 0 / 1391.08 | 1538.82 / 1539.01 / 147.93 |
| 287 | 23854 | 2024 | 0 / 351.52 | 2738.43 / 2738.91 / 2387.39 |
| 287 | 23933 | 2024 | 0 / 406.96 | 610.62 / 904.39 / 497.43 |
| 287 | 23969 | 2024 | 0 / 332.68 | 2339.91 / 2340.10 / 2007.42 |
| 287 | 24321 | 2025 | 0 / 151.12 | 3913.97 / 3914.35 / 3763.23 |
| 287 | 24406 | 2025 | 0 / 915.20 | 2149.52 / 835.43 / −79.77 |
| 346 | 239 | 2024 | 0 / 1270.48 | 1987.34 / 1987.82 / 717.34 |
| 346 | 930 | 2015 | 600 / 827.77 | −750 / −600 / −827.77 |
| 346 | 4356 | 2015 | 600 / 900 | −750 / −600 / −900 |
| 346 | 10484 | 2015 | 600 / 900 | −750 / −600 / −900 |
| 346 | 11461 | 2015 | 0 / 99.08 | 0 / 166.66 / 67.58 |
| 346 | 12941 | 2017 | 119.56 / 36.82 | 627.43 / 627.42 / 710.16 |
| 346 | 13179 | 2015 | 600 / 852.46 | −638.73 / −600 / −852.46 |
| 346 | 14446 | 2024 | 0 / 389.76 | 1836.37 / 1836.56 / 1446.80 |
| 346 | 16161 | 2024 | 0 / 779.20 | 3732.91 / 3733.10 / 2953.90 |
| 346 | 17141 | 2024 | 0 / 510 | 4200.93 / 4201.50 / 3691.50 |
| 346 | 17584 | 2014 | 0 / 358.36 | 0 / 424.97 / 66.61 |
| 346 | 19549 | 2015 | 600 / 900 | −744.87 / −600 / −900 |

For the property comparison, I assumed the home tax was on a qualifying
Maine homestead and the filers were full-year residents without the
disabled-veteran supplement. Separate filers before 2017 were assumed
to have two combined exemptions and no competing claim. See
[§5219-KK(1)–(2-D)](https://legislature.maine.gov/statutes/36/title36sec5219-KK.html)
and [PL 2017 c.211 D §§6–7, 14](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC211.asp).
The annual benefit bases come from the property worksheets for
[2014](https://www.maine.gov/REVENUE/forms/1040/2014/14_1040_sched%20ptfc_download.pdf#page=2),
[2015](https://www.maine.gov/REVENUE/forms/1040/2015/15_1040me_book_download_jan2016.pdf#page=10),
[2016](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=14),
[2017](https://www.maine.gov/REVENUE/forms/1040/2017/17_1040me_book_dwnld_sept18.pdf#page=14),
[2018](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=14),
[2019](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/19_1040me_ptfc_sftc_dwnldff.pdf#page=2),
[2020](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_sched_pstfc_dwnldff.pdf#page=2),
[2021](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_sched_pstfc_dwnldff.pdf#page=2),
[2022](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/22_1040me_sched_pstfc_ff.pdf#page=2),
[2023](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/23_1040me_sched_pstfc_ff.pdf#page=2),
[2024](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form%201040ME_Sch%20PTFC_ff_0.pdf#page=2)
and [2025](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_ptfc_fillable.pdf#page=2).

#### Nondependent SALT

For 2018–20 I compared federal itemizers to mortgage, qualifying
property tax and other deductible expenses up to each year's cap.
I applied the worksheet phase-out to the larger of this amount and
the standard deduction. See [§5125(3)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
and Schedule 2 for [2018](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=19),
[2019](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/19_1040me_2_dwnldff.pdf)
and [2020](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_2_dwnldff.pdf).
**8 and 12 taxes end farther** on the two seeds. Both pre-credit and
net comparisons flag the same IDs. As on the $80,000 examples, the
old calculation subtracts income tax after federal SALT has been capped.
The higher schedule tax can further depress the deduction.

| Seed | ID | Year | v35 main / revised / correct | Tax before credits, main / revised / with corrected deduction |
|---:|---:|---:|---:|---:|
| 287 | 20719 | 2018 | 21543.08 / 21543.05 / 23555 | 4032.92 / 4032.95 / 3900.70 |
| 287 | 20759 | 2018 | 14933.12 / 14933.09 / 17369 | 7435.88 / 7435.91 / 7356.19 |
| 287 | 20771 | 2018 | 15489.42 / 15489.38 / 15628 | 4096.58 / 4096.62 / 4086.99 |
| 287 | 21230 | 2019 | 20780.36 / 20773.66 / 23832 | 8051.64 / 8058.34 / 7981.28 |
| 287 | 21253 | 2019 | 26133.87 / 26127.16 / 29550 | 6902.13 / 6908.84 / 6788.26 |
| 287 | 21275 | 2019 | 22098.85 / 22092.02 / 22964 | 5865.15 / 5871.98 / 5830.68 |
| 287 | 21543 | 2020 | 15867.17 / 15866.77 / 15926 | 5327.83 / 5328.23 / 5324.82 |
| 287 | 21720 | 2020 | 23439.30 / 23438.91 / 27358 | 6739.70 / 6740.09 / 6587.95 |
| 346 | 5598 | 2018 | 23126.27 / 23126.24 / 24581 | 6454.73 / 6454.76 / 6396.58 |
| 346 | 9274 | 2018 | 27754.09 / 27753.82 / 29050 | 11503.91 / 11504.18 / 11465.24 |
| 346 | 10988 | 2018 | 18028.91 / 18028.88 / 19751 | 6722.09 / 6722.12 / 6654.42 |
| 346 | 13938 | 2020 | 24068.97 / 24068.59 / 26384 | 7315.03 / 7315.41 / 7239.55 |
| 346 | 14666 | 2019 | 23651.91 / 23645.24 / 26094 | 7926.09 / 7932.76 / 7869.74 |
| 346 | 15648 | 2019 | 18894.82 / 18888.02 / 25267 | 6953.18 / 6959.98 / 6721.41 |
| 346 | 16873 | 2019 | 15093.47 / 15086.81 / 19442 | 9348.53 / 9355.19 / 9301.23 |
| 346 | 17363 | 2019 | 17509.57 / 17502.66 / 18275 | 5765.43 / 5772.34 / 5733.11 |
| 346 | 18593 | 2020 | 16471.51 / 16471.12 / 20638 | 6071.49 / 6071.88 / 5867.36 |
| 346 | 19077 | 2019 | 28929.46 / 28915.67 / 29550 | 16859.54 / 16873.33 / 16858.89 |
| 346 | 19078 | 2019 | 17916.24 / 17909.34 / 18610 | 5693.76 / 5700.66 / 5664.69 |
| 346 | 19808 | 2018 | 15517.83 / 15517.80 / 17913 | 7395.17 / 7395.20 / 7316.24 |

Additional IDs where `v35` alone moves farther among the deduction,
taxable income and tax amounts checked follow. A larger standard
deduction or a full phase-out can eliminate the tax effect.

* 287 (15) — 20506, 20705, 20711, 20721, 20781, 21003, 21009, 21058,
  21248, 21262, 21322, 21534, 21563, 21581, 21761.
* 346 (27) — 2178, 2418, 2913, 6336, 6578, 7311, 8054, 9033, 9278,
  9283, 10011, 10251, 10254, 10508, 10993, 11723, 12956, 14419,
  14661, 14909, 15651, 16629, 16868, 17116, 18836, 19568, 19571.

## Round 3 tests

Relative to `f78210c`, 23 additions and 12 changed rows. I compared
the outputs before refreshing just these cases. Relative to main the
suite adds 339 rows including 44 previously pending, changes 27
existing rows, and drops one convergence warning.

| File | New IDs | Coverage |
|---|---|---|
| [me-deduction-phaseout](../../tests/cases/me-deduction-phaseout.csv) | 1–3, 4 | 2024 head deduction, 2025 joint deduction and exemption starts, then the 2019 separate marginal rate after full reduction |
| me-deduction-phaseout | 5–8 | 2019 joint deduction and separate exemption, 2020 head deduction, 2021 separate exemption |
| me-deduction-phaseout | 9–11 | 2022 half deduction, 2023 joint start, 2024 separate half exemption |
| me-deduction-phaseout | 12 | 2023 head $1 above the deduction start. The reduction is 20800 / 112500. Taxable income is 111801.18, tax 6997.13. Main and the previous revision had 111809.30. |
| [me-itemized](../../tests/cases/me-itemized.csv) | 1, 2–5 | 2025 separate pension with investment interest, 2021–24 federal investment interest on single returns |
| me-itemized | 6–8 | Option 49 removes other expenses, 2024 mortgage exactly at the cap, 2025 mortgage above the cap |
| [me-dependent-itemized](../../tests/cases/me-dependent-itemized.csv) | 10 | Option 49 removes property but leaves the $2,000 mortgage |
| [me-2016-property](../../tests/cases/me-2016-property.csv) | 9, 10 | Alimony and rental loss examples above. ID 10 checks the total with the inherited credit split documented. Existing inputs gained a zero nonprop column. |

| File | Existing ID | Before → revised and reason |
|---|---|---|
| me-dependent-itemized | 6 | Corrected cap and comment. Deduction 35000 → 35250, taxable 5000 → 4750, tax 290 → 275.50. Federal feedback changes tax 171 → 172.45. |
| me-2016-property | 3 | On forced itemization, main omits the capital loss add-back. Restoring that code gives a $50 excess property credit. Tax −100 → −150, rate 0 → 3. |
| me-2016-property | 4 | Standard trial loses $36 property credit. Tax −136 → −100, rate 3 → 0. |
| me-2016-property | 6 | Default trial loses $60 property credit. Tax −160 → −100, rate 3 → 0. IDs 3 and 6 now match main. |
| [me-standard-deduction](../../tests/cases/me-standard-deduction.csv) | 216, 217 | Same $36 shortfall as ID 4. The comment gives the correct refund and flags #269. |
| me-standard-deduction | 208, 210, 211 | Exact 2025 $100,000 start reduces taxable income by $0.11 each. Tax drops one cent to 7571.24 and 7347.23 on 208 and 210. Tax remains 9062.58 on 211. |
| me-standard-deduction | 213 | $200,000 is below $200,050. Exemption no longer falls on the marginal pass, rate 7.74 → 7.15. |
| [me-pension-under-55](../../tests/cases/me-pension-under-55.csv) | 1, 2 | 2024 head threshold raises allowed deduction by $10.91. Taxable 210753.99 → 210743.08, tax 14198.76 → 14197.98. |

## Verification

An additional 1,704 cases on the final comparison build passed. They
covered 400 printed bracket equalities with both neighboring cents
(1,200 returns, including the 240 equalities in 1993–2012), 280
deduction cases for 2016–25 and 224 exemption cases for 2018–25.
For each annual worksheet and filing status I checked taxable income
at the start, midpoint and end, plus $1 either side of both endpoints.

All comparison builds used `-finit-local-zero`. Both the regular and
bounds builds matched 5,970 rows across 241 files. The regular test
suite used the default flags. `mephase` is registered in
[tools/units.tsv](../../tools/units.tsv). No source added beyond
column 72. The uninitialized check repeated convergence warnings
for states 11 and 37 in both builds. The property and sales credit
calculations in both state routines match main byte for byte.

```text
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh
built build/taxsim

python3 tests/run.py
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5510 unscored
Output matches tests/expected.

python3 tests/test_split.py
Ran 15 tests in 181.347s
OK

python3 tests/test_exchange.py
Ran 4 tests in 68.442s
OK

FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh
No test case depends on an unset local variable.

FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds
built build/bounds

python3 tests/run.py build/bounds
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5510 unscored
Output matches tests/expected.
```

## Inherited, not changed

### Age, homestead and allocation

```csv
taxsimid,year,state,mstat,page,sage,pwages,intrec,proptax,pensions,gssi,idtl
1,1987,20,1,66,0,20000,0,0,0,0,2
2,2015,20,1,40,0,0,15000,1500,0,0,2
3,2018,20,2,66,40,0,0,0,9000,6000,2
```

| ID and field | Main | Now | Should be |
|---|---:|---:|---:|
| 1 · v33 / v36 / exemption credit | 1000 / 16500 / 18 | 1000 / 16500 / 18 | 2000 / 15500 / 18 |
| 2 · v36 / v37 / tax | 0 / 0 / 0 | 4700 / 0 / 0 | 4700 / 300 / −300 |
| 3 · pension subtraction / v32 | 7000 / 2000 | 7000 / 2000 | 4000 / 5000 if older spouse received both |

1. [PL 1987 c.504 §§11–12, 15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=5)
   gives the age exemption. Line 188 misses it, while the exemption
   credit counts both. See also the [1987 schedule](https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1987.pdf#page=27).
2. [§5219-KK, PL 2013 c.551 §3](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp)
   gives half of $1,500 less $900. Line 406 sees no tax on the
   standard trial. This is the $15,000 example for #269.
3. [§5122(2)(M-2)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
   applies the offset per recipient. Lines 121–139 put the pension
   with the older spouse and split Social Security equally. An equal
   split would justify $2,000. The aggregate CSV cannot identify
   recipients.

### Earlier 2016 credit tests

The [2016 property cases](../../tests/cases/me-2016-property.csv) also
reproduce two unchanged failures on main and this revision. Under
[§5219-KK(1)(D)](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp)
add back the $3,000 capital loss included in AGI on each return.
Credit income is $18,000. The itemized trial omits that add-back
and the default trial on ID 6 drops the tax entirely.

```csv
taxsimid,year,state,mstat,page,intrec,stcg,proptax,idtl,opt1,opt1v
3,2016,20,1,40,18000,-3000,1000,2,51,2
6,2016,20,1,40,18000,-8000,1200,2,0,0
```

| ID · v37 / tax / srate | Main and now | Should be |
|---|---:|---:|
| 3 | 50 / −150 / 3 | 0 / −100 / 0 |
| 6 | 0 / −100 / 0 | 60 / −160 / 3 |

### Reversed 2015 credit limits

For example, the seed 287 ID 19042 facts reduce to the following case.
[§5219-KK(2), PL 2013 c.551 §3](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp)
sets the age-65 credit ceiling at $900 in 2015. The $2,000 benefit
base less 6% of $10,848 leaves $1,349.12, half of which is $674.56.

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,proptax,idtl
19042,2015,20,1,65,10848,24000,2131,2
```

| Field | Main | Now | Should be |
|---|---:|---:|---:|
| v37 | 600 | 600 | 674.56 |
| Tax | −699.78 | −600 | −674.56 |

### Prior federal dependencies

```csv
taxsimid,year,state,mstat,page,pwages,intrec,pbusinc,ltcg,idtl
1,2021,20,8,19,10000,22000,-2000,0,2
2,2012,20,1,66,0,0,0,13500,2
```

| ID and field | Main | Before and now | Should be |
|---|---:|---:|---:|
| 1 · federal AGI / v34 / tax | 32000 / 10350 / 1255.70 | 32000 / 8350 / 1383 | 30000 / 8350 / 1255.70 |
| 2 · tax before credits / tax / srate | 0 / −60 / 1.5 | 65 / 5 / 3.5 | 65 / 65 / 2 |

**ID 1 ends farther on tax until #353.** [IRC §461(l)](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title26-section461)
and [2021 Form 461](https://www.irs.gov/pub/irs-prior/i461--2021.pdf)
allow the loss. Main's extra $2,000 deduction offsets the federal
error. In a temporary build only, using `max(1d0,d(7))` for the
federal limit at [law87.for:278](../../src/law87.for#L278) gave
30000 / 8350 / 1255.70. That was the only line changed from the
final build. The working federal sources never changed.

The [24 pending #189 inputs](../../tests/pending/me/cases/me-pension-losses.csv)
are runnable on stdin. All have $3,000 excess AGI and $174 excess tax
on this revision. The temporary build matched the [four checked
fields](../../tests/pending/me/expected/me-pension-losses.csv) on all 24.

| Pending IDs | Main tax | Now v32 / v34 / v36 / tax | Should be |
|---|---:|---:|---:|
| 3–4, 11–12, 17–18, 25–26 | 516.20 | 10000 / 1100 / 8900 / 516.20 | 7000 / 1100 / 5900 / 342.20 |
| 5–6, 13–14, 19–20, 27–28 | 516.20 | 10000 / 2800 / 7200 / 417.60 | 7000 / 2800 / 4200 / 243.60 |
| 7–8, 21–22 | 84.10 | 14000 / 1100 / 12900 / 748.20 | 11000 / 1100 / 9900 / 574.20 |
| 9–10, 23–24 | 748.20 | 14000 / 2800 / 11200 / 649.60 | 11000 / 2800 / 8200 / 475.60 |

**ID 2 ends closer on tax and farther on rate.**
[§5219-A, PL 1999 c.521 B §7](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
uses the allowed credit. [2012 Schedule R lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
limit it to zero. Line 329 uses the tentative federal `c(54)`.
TAXSIM does not save the separately allowed amount after the federal
tax limit. No reconstruction in Maine. See [#380](https://github.com/PolicyEngine/taxsim/issues/380).
