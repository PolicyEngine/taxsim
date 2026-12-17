# Maine review, PR #346, round 2

This historical report describes the second revision. [Round 3](me-round-3.md)
supersedes its property-credit treatment, phase-outs and comparison counts.

**The 2012 elderly-credit rate remains a blocker.** TAXSIM does not
save the federal credit allowed after the tax limit. Decision 6 rules
out reconstruction in Maine. The 2021 business-loss example also
requires #353. Its temporary build matched the review and all 24
pending state results. The federal file is restored.

Main means `origin/main` at `bf7140c`. Head means the submitted
`caf99f5`. Revised means this uncommitted workspace. Values are dollars
unless marked as rates, which are percentages. Negative tax is a refund.
Line references are to [src/20me.for](../../src/20me.for) unless indicated.

During the run, `origin/main` advanced to `1c9c611` (#218). Its
`src/` and `tools/build.sh` are byte-identical to `bf7140c`. I also
ran the new runner with its warning fixture against these snapshots
in a temporary directory. No upstream changes were applied here.

Both [samples](#random-comparisons) matched the printed tax schedules
on all 33,580 returns from 1989 onward when checked at full precision.
The [test inventory](#tests-and-snapshots) covers 44 added rows and
109 revised snapshots. All [requested checks](#verification) passed.
The [inherited cases](#inherited-not-changed) have separate examples.

## Review rows and decisions

### Low-income credit

[§5219-N, PL 1997 c.557 E-1 and E-2](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c557.pdf#page=9)
starts in 1997. [PL 2003 c.390 §48](https://legislature.maine.gov/ros/LOM/LOM121st/8Pub351-400/Pub351-400-39.htm)
retains a single $2,000 inclusive limit even on joint returns.
[PL 2003 c.673 JJ-5 and JJ-6](https://lldc.mainelegislature.org/Open/Laws/2003/2003_PL_c673.pdf#page=78)
updates the minimum-tax reference. [PL 2013 c.331 C-35 and C-40](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC331.asp)
repeals the credit from 2013. Lines 557–561 apply it against tax due,
exclude dependents and Maine minimum-tax filers, and test taxable income
in cents. `staxbc` and `v40` each show the canceled amount. At exactly
$2,000 the next cent loses the entire credit and TAXSIM caps `srate`
at 999% (`src/taxsim.for:396`) if losing the credit increases net
tax enough. Other credits can leave the rate at zero.

| me-low-income ID, interest | Taxable | Field | Main | Head | Revised | Law |
|---|---:|---|---:|---:|---:|---:|
| 1 · 2009 single 10,450 | 1,900 | tax / rate | 0 / 0 | 38 / 2 | 0 / 0 | 0 / 0 |
| 2 · 2012 single 10,000 | 1,200 | tax / rate | 0 / 0 | 24 / 2 | 0 / 0 | 0 / 0 |
| 3 · 2000 single 9,250 | 2,000 | tax | 0 | 40 | 0 | 0 |
| 4 · 2002 single 9,550 | 2,000 | tax | 0 | 40 | 0 | 0 |
| 5 · 2009 joint 17,100 | 1,900 | tax / rate | 38 / 2 | 38 / 2 | 0 / 0 | 0 / 0 |

### Printed schedules and personal exemptions

[§5111](https://legislature.maine.gov/statutes/36/title36sec5111.html)
and [§5403](https://legislature.maine.gov/statutes/36/title36sec5403.html)
govern the [printed schedules](me-rates.md). Lines 197–199, 274, 333,
695–719, 741–744 and 984–1089 use one taxable amount for lookup and
excess. Net the full deductions before cent rounding so the shared SE
tax adjustment cancels. Retain fractions from Maine phaseouts and from
the tax calculation for marginal rates. Exact half-cent tax ties round
up on output. Whole-dollar bases can introduce real jumps, including
the 1999 $8,250 cutoff. The 2005 $4,450 cutoff is continuous.

The first sample check allowed one cent for fractional phaseouts.
A stricter check exposed binary rounding just below half-cent ties.
For example, seed 287 ID 6444 has $18,697 taxable. The 1989 schedule
gives $820 + 8.5% × $2,697 = $1,049.245, which should display as
$1,049.25. Seed 346 ID 1621 has $8,709 taxable, giving $273.155
or $273.16 in 2007. The revised calculation recovers half-cent ties
within two floating-point spacings. It retains the unrounded tax for
the marginal calculation.

[PL 1989 c.495 §§3, 7](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c495.pdf#page=5)
indexes the exemption. Lines 93–97 use $2,100 in [1991 and 1992](https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1992a.pdf#page=22).
The same newly exposed error affects [1990](https://lldc.mainelegislature.org/Open/Rpts/hj470_c6_1992.pdf#page=23),
so I included its $2,050 exemption. A single filer with $5,275 interest
has no taxable income after $3,250 and $2,050.

[§5126 as amended by PL 2017 c.474 B-6](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC474.asp)
uses IRC §151 for 2013–17. Lines 239–262 keep `c(83)` for unshifted
returns. With option 79, they use `exem(law)` (`src/misc.for:664`),
the federal count `c(68)` and AGI `c(2)`, with the Maine year's
phaseout thresholds and TAXSIM's option 88 treatment of steps.
See [2015 Form 1040 line 42 worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=41).

| me-printed-brackets ID or control | Field | Main | Head | Revised | Law |
|---|---|---:|---:|---:|---:|
| 1 · 2005 separate wages 11,449.99 | bracket / rate | 2 / 2 | 2 / 2.25 | 2 / 2 | 2 / 2 |
| 2 · same at 11,450 | bracket / rate | 2 / 2 | 4.5 / 4.5 | 4.5 / 4.5 | 4.5 / 4.5 |
| 3 · 1990 single interest 5,275 | taxable / tax / rate | 0 / 0 / 0 | 25 / 0.50 / 2 | 0 / 0 / 0 | 0 / 0 / 0 |
| 4 · 1991 single interest 5,460 | taxable / tax / rate | 0 / 0 / 0 | 60 / 1.26 / 2.1 | 0 / 0 / 0 | 0 / 0 / 0 |
| 5 · 1992 single interest 5,660 | taxable / tax / rate | 0 / 0 / 0 | 60 / 1.26 / 2.1 | 0 / 0 / 0 | 0 / 0 / 0 |
| 7 · 2018 federal, 2015 Maine, wages 30,000 | exemption / taxable | 0 / 17,450 | 0 / 23,700 | 4,000 / 19,700 | 4,000 / 19,700 |
| 7 | tax / bracket and rate | 796.25 / 6.5 | 1,243.10 / 7.95 | 942.50 / 6.5 | 942.50 / 6.5 |
| 8 · 2015 head, interest 25,090 | taxable / tax / both rates | 0 / 0 / 0 | 7,840 / 2.60 / 6.5 | 7,840 / 0 / 0 | 7,840 / 0 / 0 |
| 9 · 2024 wages 45,655, mortgage 14,000 | taxable / tax | 26,655 / 1,551.64 | 26,055 / 1,511.19 | 26,055 / 1,511.34 | 26,055 / 1,511.34 |
| 9 | bracket / state rate / federal rate | 6.75 / 6.75 / 11.19 | 5.8 / 5.8 / 11.30 | 6.75 / 6.75 / 11.19 | 6.75 / 6.75 / 11.19 |
| 10 · 2025 wages 83,620, mortgage 13,500 | taxable / tax | 64,970 / 4,136.77 | 63,470 / 4,029.63 | 63,470 / 4,029.43 | 63,470 / 4,029.43 |
| 10 | bracket / state rate / federal rate | 7.15 / 7.15 / 20.43 | 6.75 / 6.75 / 20.52 | 7.15 / 7.15 / 20.43 | 7.15 / 7.15 / 20.43 |
| me-standard-deduction 6 · 2024 wages 60,000 | staxbc | 2,479.43 | 2,479.43 | 2,479.63 | 2,479.63 |

### Dependent itemization and earnings

[§5125(1), (3), (4)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
lets a federal itemizer elect the better Maine amount. Lines 182–189,
712–719 and 974–980 use the federal deduction `c(24)`, including
`otheritem`, less federal state and local taxes `c(215)`. Restore full
property taxes when those are part of federal SALT, and keep medical
expenses `c(20)` outside Maine's cap. This addresses the dependent
comparison in both Maine routines. The nondependent comparison stays
as on head.

| 2024 dependent, interest 30,000, gift 12,550 | Main | Head | Revised | Law |
|---|---:|---:|---:|---:|
| Standard / itemized | 12,550 / 0 | 1,300 / 0 | 1,300 / 12,550 | 1,300 / 12,550 |
| Taxable / tax | 17,450 / 1,012.10 | 28,700 / 1,689.68 | 17,450 / 1,012.10 | 17,450 / 1,012.10 |
| Bracket / state rate | 5.8 / 5.8 | 6.75 / 6.75 | 5.8 / 5.8 | 5.8 / 5.8 |

Lines 933–969 start with federal earnings `c(37)`, which already reflect
losses and the SE deduction. Remove unrelated `nonprop` unless option
49 already did. Federal `earny` has a zero floor and TAXSIM does not
save its signed precursor. Where negative `nonprop` hits that floor,
the existing Maine dependent worksheet still needs wages and signed
trade inputs. The shared trade term excludes S corporations and any
input removed by option 49. No new federal calculation or slot was added.

### Homestead and elderly credits

[§5219-KK(1)(D), (2)](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp)
adds back losses when measuring property-credit income. Lines 585–594
remove the dispatcher mutation. Dropping home tax entirely cuts the
age-66 refund to $100. [The repeal of §5219-A](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
removes the $36 credit that masked the missing property credit on main.
Lines 11, 451–454 and 467–472 therefore read the saved tax only for the
2016 property credit. This overlaps #269. The state uses `c(2)`, `c(17)`,
`c(79)`, the capped capital loss `c(6)`, net Schedule E `c(8)` and the
Maine trade-loss term. The 2016 federal routine includes trade losses
without a Form 461 limit. Federal `d17` is local to `law87`.

| 2016 default trial | v37 / tax / rate on main | Head | Drop alone | Revised | Law |
|---|---:|---:|---:|---:|---:|
| Age 40, 18,000 interest, −3,000 short gain, 1,000 home tax | 0 / −100 / 0 | 50 / −150 / 3 | 0 / −100 / 0 | 0 / −100 / 0 | 0 / −100 / 0 |
| Age 66, 15,100 interest, 978 home tax | 0 / −136 / 1.5 | 36 / −136 / 3 | 0 / −100 / 0 | 36 / −136 / 3 | 36 / −136 / 3 |

Both forced trials now give the revised values in the table. The loss
return's threshold is $1,080. On the older filer's return, half of
$978 − $906 is $36, in addition to $100 of sales credit.

[§5219-A(1)](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
uses the allowed federal elderly credit. In `src/law87.for:1540–1553,
1782–1833,2098–2109`, `c(54)` is tentative. The federal limit applies
to the combined credits, with no separately stored allowed elderly
credit. I stopped this item at that finding. Lines 372–374 and 555–556
still use the tentative amount. The federal tax on this gain is zero,
so [Schedule R lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
allow zero. The revised marginal rate is farther from law than main.

```csv
taxsimid,year,state,mstat,page,ltcg,idtl
1,2012,20,1,66,13500,2
```

| Field | Main | Head | Revised | Law |
|---|---:|---:|---:|---:|
| Taxable / tax before credits | 0 / 0 | 3,250 / 65 | 3,250 / 65 | 3,250 / 65 |
| Tax / rate | −60 / 1.5 | 5 / 3.5 | 5 / 3.5 | 65 / 2 |

### Federal business loss dependency

[IRC §461(l)](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title26-section461)
and [2021 Form 461 instructions](https://www.irs.gov/pub/irs-prior/i461--2021.pdf)
allow the loss. I temporarily used `max(1d0,d(7))` at
`src/law87.for:278` and restored the file byte for byte. No Maine AGI
adjustment. #353 must precede this PR.

```csv
taxsimid,year,state,mstat,page,pwages,intrec,pbusinc,idtl
1,2021,20,8,19,10000,22000,-2000,2
```

| Field | Main | Head | Revised | With #353 | Law |
|---|---:|---:|---:|---:|---:|
| Federal AGI | 32,000 | 32,000 | 32,000 | 30,000 | 30,000 |
| Standard / taxable | 10,350 / 21,650 | 8,350 / 23,650 | 8,350 / 23,650 | 8,350 / 21,650 | 8,350 / 21,650 |
| Tax / bracket | 1,255.70 / 5.8 | 1,383.20 / 6.75 | 1,383 / 6.75 | 1,255.70 / 5.8 | 1,255.70 / 5.8 |

### Description checks

[PL 1981 c.463 C](https://lldc.mainelegislature.org/Open/Laws/1981/1981_PL_c463.pdf#page=30)
explains the dependent dividend exclusion. Only 1981 changes it. The
1987 cases concern an exemption credit. The 2009 and 2016 control
liabilities stay constant while their rates improve. The 2018 dependent
control still has $3,350 deduction and $58 due. The 2006 separate
control still has $937 tax and both rates at 8.5%.

| Control | Field | Main | Head | Revised | Law |
|---|---|---:|---:|---:|---:|
| 1981 dependent wages 20,000, dividends 500 | v32 | 20,500 | 20,400 | 20,400 | 20,400 |
| 1987 same | v32 | 20,500 | 20,500 | 20,500 | 20,500 |
| 2009 head, interest 32,083, mortgage 18,790, option 88 | tax / both rates | 151.86 / 4.5 | 151.86 / 2 | 151.86 / 2 | 151.86 / 2 |
| 2012 forced itemization, wages 120,000, mortgage 6,000 | Maine tax | 8,202.50 | 8,761 | 8,761 | 8,761 |
| Same | federal itemized / federal tax | 14,202.50 / 22,019.80 | 14,761 / 21,863.42 | 14,761 / 21,863.42 | 14,761 / 21,863.42 |

[IRC §164](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title26-section164)
permits the state income-tax deduction. Even on the same forced trial,
the Maine result feeds back into federal tax. Disabling feedback with
option 91 set to 1 gives $6,000 itemized and $24,316.50 federal tax on
the revised return.

The [first seven worksheet rows](me-checks.md#standard-deduction-and-itemization)
include the six examples in the description and the 2024 return without
a mortgage. The 2024 tax is now $2,479.63 in both cases. The five
other examples keep their submitted deductions and schedule taxes.

## Random comparisons

I built each version with gfortran and `-finit-local-zero` for #153.
Main was a temporary detached worktree of `origin/main`. All three
binaries read the same CSV in sequence, with `idtl=2`. Seed 287 uses
the [original generator](me-comparison.md#reproducing-the-sample).
All 2,500 non-Maine controls matched. The second run uses the same
generator with `Random(346)`, adds `otheritem` between `proptax` and
`idtl` using `r.choice((0, 0, r.randint(1, 20000)))` immediately after
the home tax draw, and replaces both outer sampling loops with

```python
for i in range(4000):
    for status in statuses:
        sample(1977 + i % 49, 20, status)
```

The default tables count numeric changes, so a change only in the sign
of displayed zero drops out. Raw counts include those signs. Federal
fields cover `fiitax`, `fica`, `frate`, `ficar`, `tfica`, `v10`–`v29`,
`qbid`, `niit`, `addmed`, `cares` and `actc`. Neither AGI nor payroll
outputs changed in any comparison. The largest changes are absolute
differences in state tax, with IDs from the corresponding generator.

| Seed | Comparison | Raw any | Any | ME tax | Up | Down | Fed fields | Fed tax | Fed rate | Only v34 | Maximum (ID) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 287 | Revised vs Main | 15818 | 15803 | 13893 | 12039 | 1854 | 7186 | 6470 | 1788 | 1470 | $3,626.16 (24447) |
| 287 | Revised vs Head | 6136 | 6015 | 4490 | 1766 | 2724 | 3252 | 1852 | 941 | 0 | $80.91 (19949) |
| 346 | Revised vs Main | 12931 | 12923 | 10951 | 9308 | 1643 | 6547 | 5960 | 1610 | 1574 | $3,807.21 (8820) |
| 346 | Revised vs Head | 5136 | 5070 | 3564 | 1404 | 2160 | 3059 | 1741 | 984 | 0 | $934.49 (18125) |

Head vs Main reproduced the seed-287 raw counts of 13,660 changes,
11,270 Maine taxes, 6,163 federal outputs and 5,644 federal taxes.
Seed 346 gave 11,362, 8,796, 5,516 and 5,075 respectively. The raw
federal count for Revised vs Head on seed 346 is 3,061, including two
signed zero differences.

### Federal feedback and deduction choice

Each entry counts **any federal field / federal income tax**. The first
two columns of results cover the full sample. The last two restrict
each comparison to its own default set of changed federal returns
with feedback on. For 287 the sets have 7,186 and 3,252 returns, and
for 346 they have 6,547 and 3,059. Option 91 set to 1 disables feedback.
The fixed trials are option 51 set to 1 and 2. Option 51 set to 3 lets
federal law choose. Combined optimization remains active on default.

| Seed | Feedback | Election | vs Main | vs Head | Main subset | Head subset |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| 287 | On | Default | 7186 / 6470 | 3252 / 1852 | 7186 / 6470 | 3252 / 1852 |
| 287 | On | Standard | 3454 / 2948 | 1334 / 788 | 3408 / 2903 | 1277 / 786 |
| 287 | On | Itemized | 13194 / 12468 | 5515 / 3670 | 7096 / 6451 | 3226 / 1851 |
| 287 | On | Federal | 7048 / 6409 | 3246 / 1845 | 7043 / 6406 | 3210 / 1844 |
| 287 | Off | Default | 105 / 29 | 18 / 1 | 104 / 28 | 18 / 1 |
| 287 | Off | Standard | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 287 | Off | Itemized | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 287 | Off | Federal | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 346 | On | Default | 6547 / 5960 | 3059 / 1741 | 6547 / 5960 | 3059 / 1741 |
| 346 | On | Standard | 2761 / 2384 | 1026 / 597 | 2698 / 2323 | 968 / 593 |
| 346 | On | Itemized | 10283 / 9724 | 4518 / 2930 | 6450 / 5939 | 3036 / 1741 |
| 346 | On | Federal | 6420 / 5912 | 3052 / 1741 | 6413 / 5912 | 3020 / 1741 |
| 346 | Off | Default | 116 / 34 | 22 / 0 | 116 / 34 | 22 / 0 |
| 346 | Off | Standard | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 346 | Off | Itemized | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| 346 | Off | Federal | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |

An optimizer switch can change federal tax even with feedback off.
The broader count below includes default federal tax pairs that neither
fixed trial reproduces. The narrower count requires unchanged federal
tax within **both** fixed trials and a change on default. For example,
the revised seed-287 counts against main are 264 and 19, respectively.
Feedback alone can change federal liability on a fixed trial. With
feedback off and the election fixed, every federal output matched.

| Seed | Feedback | Neither, Main | Both unchanged, Main | Neither, Head | Both unchanged, Head |
| --- | --- | ---: | ---: | ---: | ---: |
| 287 | On | 264 | 19 | 1 | 1 |
| 287 | Off | 29 | 29 | 1 | 1 |
| 346 | On | 190 | 21 | 0 | 0 |
| 346 | Off | 34 | 34 | 0 | 0 |

### Default changes by Maine year

N excludes non-Maine controls. The five columns after N compare the
revision to Main, and the last five compare it to Head. ME rate is
`srate`. Fed means any federal field. Columns overlap.

#### Seed 287

| Year | N | Main any | ME tax | ME rate | Fed | Fed tax | Head any | ME tax | ME rate | Fed | Fed tax |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1977 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1978 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1979 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1980 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1981 | 500 | 38 | 35 | 0 | 30 | 28 | 0 | 0 | 0 | 0 | 0 |
| 1982 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1983 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1984 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1985 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1986 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1987 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1988 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1989 | 500 | 500 | 396 | 153 | 269 | 260 | 49 | 0 | 0 | 49 | 0 |
| 1990 | 500 | 500 | 469 | 149 | 321 | 321 | 490 | 451 | 11 | 322 | 321 |
| 1991 | 500 | 500 | 463 | 246 | 328 | 328 | 494 | 446 | 131 | 329 | 327 |
| 1992 | 500 | 500 | 469 | 245 | 313 | 312 | 489 | 445 | 124 | 313 | 311 |
| 1993 | 500 | 500 | 457 | 178 | 279 | 278 | 80 | 0 | 39 | 79 | 0 |
| 1994 | 500 | 500 | 463 | 193 | 265 | 263 | 79 | 0 | 50 | 79 | 0 |
| 1995 | 500 | 500 | 462 | 172 | 300 | 293 | 77 | 4 | 38 | 75 | 0 |
| 1996 | 500 | 500 | 448 | 156 | 287 | 285 | 93 | 1 | 44 | 91 | 1 |
| 1997 | 500 | 500 | 449 | 162 | 260 | 259 | 91 | 2 | 35 | 76 | 0 |
| 1998 | 500 | 500 | 454 | 165 | 271 | 267 | 87 | 3 | 43 | 69 | 4 |
| 1999 | 500 | 500 | 454 | 165 | 273 | 272 | 76 | 5 | 31 | 65 | 0 |
| 2000 | 500 | 500 | 447 | 170 | 264 | 264 | 91 | 3 | 40 | 79 | 0 |
| 2001 | 500 | 500 | 440 | 179 | 250 | 247 | 81 | 6 | 34 | 58 | 1 |
| 2002 | 500 | 500 | 421 | 143 | 249 | 237 | 83 | 1 | 32 | 66 | 1 |
| 2003 | 500 | 477 | 414 | 111 | 228 | 197 | 82 | 17 | 41 | 68 | 8 |
| 2004 | 500 | 480 | 429 | 117 | 212 | 162 | 67 | 16 | 36 | 39 | 1 |
| 2005 | 500 | 471 | 436 | 117 | 217 | 168 | 79 | 12 | 39 | 55 | 1 |
| 2006 | 500 | 416 | 348 | 107 | 193 | 148 | 64 | 8 | 26 | 50 | 0 |
| 2007 | 500 | 467 | 420 | 110 | 207 | 157 | 73 | 9 | 33 | 53 | 0 |
| 2008 | 500 | 466 | 425 | 107 | 204 | 150 | 59 | 14 | 36 | 37 | 1 |
| 2009 | 500 | 444 | 412 | 130 | 194 | 145 | 62 | 8 | 32 | 44 | 1 |
| 2010 | 500 | 446 | 407 | 98 | 197 | 141 | 46 | 14 | 16 | 31 | 0 |
| 2011 | 500 | 452 | 404 | 90 | 200 | 154 | 24 | 4 | 3 | 21 | 1 |
| 2012 | 500 | 500 | 421 | 149 | 190 | 149 | 38 | 11 | 11 | 28 | 1 |
| 2013 | 500 | 449 | 390 | 64 | 193 | 162 | 331 | 324 | 3 | 186 | 147 |
| 2014 | 500 | 438 | 351 | 55 | 163 | 131 | 295 | 288 | 9 | 161 | 122 |
| 2015 | 500 | 439 | 359 | 61 | 156 | 131 | 301 | 297 | 7 | 147 | 117 |
| 2016 | 500 | 289 | 271 | 41 | 164 | 115 | 232 | 230 | 6 | 138 | 108 |
| 2017 | 500 | 225 | 221 | 3 | 136 | 99 | 225 | 221 | 3 | 136 | 99 |
| 2018 | 500 | 303 | 249 | 26 | 48 | 43 | 230 | 229 | 3 | 41 | 34 |
| 2019 | 500 | 308 | 250 | 38 | 44 | 41 | 227 | 221 | 11 | 39 | 35 |
| 2020 | 500 | 297 | 239 | 29 | 46 | 45 | 221 | 219 | 5 | 37 | 36 |
| 2021 | 500 | 252 | 246 | 17 | 53 | 53 | 226 | 226 | 0 | 45 | 45 |
| 2022 | 500 | 269 | 210 | 29 | 48 | 43 | 188 | 180 | 2 | 36 | 30 |
| 2023 | 500 | 292 | 215 | 20 | 31 | 25 | 193 | 189 | 3 | 21 | 14 |
| 2024 | 500 | 278 | 202 | 34 | 31 | 26 | 173 | 170 | 2 | 24 | 21 |
| 2025 | 500 | 307 | 247 | 79 | 72 | 71 | 219 | 216 | 2 | 65 | 64 |
| All | 24500 | 15803 | 13893 | 4108 | 7186 | 6470 | 6015 | 4490 | 981 | 3252 | 1852 |

#### Seed 346

| Year | N | Main any | ME tax | ME rate | Fed | Fed tax | Head any | ME tax | ME rate | Fed | Fed tax |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1977 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1978 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1979 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1980 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1981 | 410 | 29 | 27 | 0 | 23 | 23 | 0 | 0 | 0 | 0 | 0 |
| 1982 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1983 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1984 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1985 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1986 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1987 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1988 | 410 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1989 | 410 | 410 | 281 | 94 | 207 | 192 | 48 | 0 | 0 | 48 | 0 |
| 1990 | 410 | 410 | 363 | 101 | 265 | 265 | 395 | 345 | 2 | 265 | 265 |
| 1991 | 410 | 410 | 369 | 205 | 263 | 263 | 397 | 347 | 116 | 264 | 260 |
| 1992 | 410 | 410 | 368 | 194 | 271 | 270 | 396 | 346 | 111 | 269 | 268 |
| 1993 | 410 | 410 | 370 | 134 | 269 | 266 | 84 | 0 | 57 | 84 | 0 |
| 1994 | 410 | 410 | 356 | 140 | 251 | 250 | 92 | 0 | 54 | 92 | 1 |
| 1995 | 410 | 410 | 351 | 116 | 250 | 249 | 78 | 0 | 48 | 78 | 1 |
| 1996 | 410 | 410 | 354 | 138 | 252 | 251 | 88 | 1 | 47 | 87 | 1 |
| 1997 | 410 | 410 | 361 | 156 | 237 | 236 | 82 | 2 | 43 | 66 | 1 |
| 1998 | 410 | 410 | 369 | 125 | 249 | 249 | 77 | 2 | 31 | 63 | 1 |
| 1999 | 410 | 410 | 348 | 127 | 228 | 226 | 79 | 1 | 30 | 67 | 4 |
| 2000 | 410 | 410 | 342 | 133 | 233 | 229 | 97 | 3 | 49 | 82 | 0 |
| 2001 | 410 | 410 | 347 | 122 | 222 | 216 | 69 | 1 | 46 | 61 | 0 |
| 2002 | 410 | 410 | 344 | 120 | 221 | 212 | 70 | 1 | 29 | 62 | 1 |
| 2003 | 410 | 390 | 334 | 87 | 222 | 187 | 75 | 16 | 52 | 55 | 4 |
| 2004 | 410 | 389 | 345 | 99 | 212 | 170 | 72 | 14 | 40 | 52 | 0 |
| 2005 | 410 | 386 | 350 | 107 | 202 | 176 | 56 | 1 | 30 | 46 | 0 |
| 2006 | 410 | 350 | 275 | 99 | 157 | 124 | 46 | 5 | 29 | 28 | 0 |
| 2007 | 410 | 364 | 329 | 97 | 187 | 148 | 52 | 7 | 32 | 34 | 1 |
| 2008 | 405 | 375 | 329 | 77 | 197 | 153 | 63 | 6 | 30 | 45 | 1 |
| 2009 | 405 | 358 | 312 | 85 | 192 | 148 | 68 | 12 | 30 | 48 | 1 |
| 2010 | 405 | 360 | 306 | 61 | 177 | 133 | 37 | 10 | 11 | 26 | 2 |
| 2011 | 405 | 361 | 317 | 65 | 190 | 148 | 38 | 7 | 7 | 31 | 1 |
| 2012 | 405 | 405 | 333 | 103 | 187 | 149 | 39 | 9 | 10 | 30 | 1 |
| 2013 | 405 | 354 | 288 | 45 | 167 | 147 | 251 | 247 | 4 | 159 | 139 |
| 2014 | 405 | 358 | 283 | 45 | 151 | 134 | 235 | 232 | 4 | 146 | 125 |
| 2015 | 405 | 349 | 277 | 40 | 146 | 122 | 230 | 227 | 6 | 142 | 114 |
| 2016 | 405 | 229 | 200 | 20 | 161 | 119 | 185 | 178 | 5 | 132 | 110 |
| 2017 | 405 | 183 | 180 | 2 | 124 | 100 | 183 | 180 | 2 | 124 | 100 |
| 2018 | 405 | 249 | 206 | 35 | 58 | 51 | 191 | 190 | 10 | 51 | 41 |
| 2019 | 405 | 261 | 201 | 31 | 58 | 55 | 180 | 178 | 8 | 49 | 47 |
| 2020 | 405 | 249 | 188 | 27 | 40 | 39 | 171 | 170 | 7 | 37 | 36 |
| 2021 | 405 | 211 | 196 | 13 | 44 | 41 | 186 | 182 | 6 | 41 | 38 |
| 2022 | 405 | 251 | 198 | 28 | 57 | 53 | 177 | 173 | 11 | 47 | 42 |
| 2023 | 405 | 224 | 179 | 32 | 49 | 41 | 159 | 154 | 9 | 37 | 30 |
| 2024 | 405 | 246 | 179 | 32 | 42 | 41 | 152 | 151 | 8 | 36 | 32 |
| 2025 | 405 | 252 | 196 | 63 | 86 | 84 | 172 | 166 | 2 | 75 | 73 |
| All | 20000 | 12923 | 10951 | 3198 | 6547 | 5960 | 5070 | 3564 | 1016 | 3059 | 1741 |

### Independent checks on the samples

I applied the printed schedules in decimal arithmetic to the 18,500
and 15,080 Maine returns from 1989–2025. Bracket rates agreed within
0.005 percentage points. Recomputing tax from the two-decimal CSV
left 12 and 13 differences of one cent. Main was no closer on any of
those rows. A temporary diagnostic build printed `v36` and `samt`
to ten decimal places. At that precision, schedule tax plus minimum
tax rounded to the reported `staxbc` on **all 33,580 returns**. For
example, seed 287 ID 19530 has $91,300.4881546667 taxable, giving
$6,177.734903... before rounding. Using $91,300.49 instead would put
the tax just above the half-cent. The diagnostic format is absent
from the patch.

All ordinary standard deductions and 1990–92 exemption checks passed.
The 239 and 247 dependent itemizers checked from 2018 onward matched
mortgage interest, property tax and other expenses up to the cap.
No positive tax remained on the 1,078 and 1,038 nondependent returns
with no minimum tax and at most $2,000 taxable during 1997–2012. The
default runs printed 17, 1 and 1 warning lines on Main, Head and
Revised for seed 287 and 10, 1 and 1 for seed 346. The revised warnings
were ID 26280 (1982, state 37) and ID 3436 (1978, Maine).

These checks cover the named lines. They cannot certify every credit
or every federal calculation. The 2012 elderly-credit rate still fails
the requirement that no result be farther from law than Main.

## Tests and snapshots

Added 44 rows to [cases](../../tests/cases/) and [expected](../../tests/expected/).
The new cases describe their targets in comments. The two outstanding
federal dependencies above have runnable examples here. I did not freeze
their erroneous results in the suite.

| File | IDs | Coverage |
|---|---|---|
| me-low-income | 1–5 | Two later years, equality in 2000 and 2002, joint eligibility in 2009 |
| me-low-income | 6–9 | 1996 vs 1997, $2,000.01 joint and dependent exclusion |
| me-printed-brackets | 1–2 | 2005 separate one cent below and exactly at $4,450 |
| me-printed-brackets | 3–6 | 1990–92 exemptions and the $5,524 joint base |
| me-printed-brackets | 7–10 | Shift from 2018 to 2015, 2015 head zero bracket, modern marginal rates with mortgages |
| me-printed-brackets | 11–12 | 2012 itemization with and without feedback |
| me-printed-brackets | 13–15 | 2014 joint shift, 2017 phaseout threshold and $2,500 above it |
| me-printed-brackets | 16–17 | Reduced half-cent cases from both samples, $1,049.245 and $273.155, each rounds up |
| me-dependent-itemized | 1–2 | Other itemized expenses in the 2024 and 2021 routines |
| me-dependent-itemized | 3–7 | Property above the SALT cap, standard winning, option 49, Maine cap and pre-2021 property |
| me-dependent-itemized | 8–9 | Negative nonprop and option 49 removing wages |
| me-2016-property | 1–5 | Review rows across default and forced trials, with the existing default age-66 control in me-standard-deduction 217 |
| me-2016-property | 6–8 | Capped capital loss, Schedule E loss and trade loss |
| me-standard-deduction | 229 | 1987 dividend control paired with 1981 ID 188 |

Added comments to existing me-standard-deduction 5–6, 188, 216–217
and me-pension-controls 3. Those inputs remain unchanged. The pending
README now links to [the index](me-287.md) using
`../../../doc/maine/me-287.md`. Registered `meitem`, `meschedule` and
`metrade` in `tools/units.tsv`.

### Existing expected rows changed against Head

The 109 existing rows below are the complete list. I restricted the
refresh to these IDs and the 44 new rows. I checked the tax and
bracket on every revised row against the schedules. All 229 rows in
[the worksheet tables](me-checks.md) agree with the corresponding
snapshot fields.

| File | IDs | Reason |
|---|---|---|
| me-standard-deduction | 5–6, 98–119, 122–123, 128–129, 132–134, 136–139, 142–143, 146–149, 152–153, 156–159, 162–163, 166–169, 172–173 | Printed 2013–25 cutoffs and bases change schedule tax. Federal itemizers also see the SALT change. |
| me-standard-deduction | 178–187 | Same correction on the mortgage pairs. Federal deduction and tax fields reflect the state tax, including rounding of `frate` on 178–180. |
| me-standard-deduction | 208–213, 220–221 | Printed 2025 and 2014 bases for pension and exemption controls. |
| me-standard-deduction | 224 | 1990 indexed schedule on net SE earnings. Tax before credits drops from $1,096.25 to $1,089.25. |
| me-standard-deduction | 37, 47, 57, 67, 77, 87, 97, 223, 227–228 | Only the sign of a zero `srate` changes when the same fractions cancel. Also occurs alongside the tax changes on 107, 117, 137, 147, 157, 167 and 224. |
| me-standard-deduction | 22 | Removing the sub-cent residue moves the displayed federal marginal rate from 28.36% to 28.37%. Tax amounts stay fixed. |
| me-dependent-credit-2025 | 3–5 | 2025 schedule tax changes by +$0.66, +$0.18 and +$0.19. Credit amounts stay fixed. |
| me-dependent-credit-count | 5 | Printed 2023 schedule lowers tax by $0.43. Credit unchanged. |
| me-pension-under-55 | 1–4 | Printed bases raise both 2024 taxes by $0.78 and lower both 2025 taxes by $0.40. Pension treatment stays fixed. |
| salt-rebates | 15–16 | 2021 schedule tax falls $0.35 with each rebate setting. The federal deduction follows the tax. |
| numlt-age-route and numlt-count-route | 202505, 202506, 202512, 202513, 202516, 202517, 202518 in each | Marginal rate only. Floating-point subtraction at the 11.795% tie prints 11.79% in place of 11.80%. Neither liability changes. |

The [first-round snapshot changes](me-287.md#existing-snapshots) were
me-pension-controls 3 and salt-rebates 17–18. Those three results
remain as submitted. No pending rows were promoted this round.

## Verification

I used gfortran with `MACOSX_DEPLOYMENT_TARGET=15.0`. All commands
below exited successfully. The uninitialized-variable check also
printed convergence warnings in states 11 and 37. The PolicyEngine
agreement count is unchanged.

```text
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh
built build/taxsim

python3 tests/run.py
TOTAL: 374/460 rows agree with PolicyEngine
Output matches tests/expected.

python3 tests/test_split.py
Ran 15 tests in 165.591s
OK

python3 tests/test_exchange.py
Ran 4 tests in 90.672s
OK

FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh
No test case depends on an unset local variable.

FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds
built build/bounds

python3 tests/run.py build/bounds
TOTAL: 374/460 rows agree with PolicyEngine
Output matches tests/expected.

python3 build/runner218/tests/run.py "$PWD/build/taxsim"
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5487 unscored
Output matches tests/expected.
```

I also checked the following against the annual tables with a separate
decimal calculation.

| Check | Result |
|---|---|
| Printed bases and cutoffs, 1993–2012 | 108 distinct pairs matched |
| Equalities and neighbors, 1993–2012 | 240 equalities and 480 adjacent cents matched taxable income, tax before credits and bracket |
| One cent below a continuous cutoff, 1993–2012 | 133 of 133 marginal rates matched the lower rate. All 720 rates including discontinuities matched the forward difference with TAXSIM’s −99% and 999% limits. |
| Expanded boundaries, 1989–2025 | 400 equalities and 800 adjacent cents including the 720 above, zero mismatches |
| Annual deduction by age and status | 777 each on default, standard and itemized trials, all matched |
| Option 79 exemptions | 400 combinations of 2013–17 state law, eight federal years, five statuses and two incomes matched |
| Temporary #353 build | Business-loss review row and 24 of 24 pending returns matched. Source identical to Head after restoration. |
| Source layout | Three new entries in the 351-unit map. No added Fortran line past column 72. `git diff --check` clean. |

## Inherited, not changed

### Federal loss limit, #189 and #353

The [24 pending CSV rows](../../tests/pending/me/cases/me-pension-losses.csv)
run directly with `build/taxsim < tests/pending/me/cases/me-pension-losses.csv`.
IDs 17–28 repeat 3–14 with option 88. The federal limit error is common
to all 24. The earlier PR also changed some deductions, so the table
distinguishes those changes. The [pension subtraction under §5122(2)(M-2)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
is $10,000. Main and head give federal AGI of $20,000 or $24,000.
Law gives $17,000 or $21,000. The temporary #353 build matched the
pending state AGI, deduction, taxable income and tax on all 24.

```csv
taxsimid,year,state,mstat,page,pensions,otherprop,idtl
1,2021,20,8,19,20000,-3000,2
```

| Pending IDs | Main tax | Now and head, state AGI / deduction / taxable / tax | Should be |
|---|---:|---:|---:|
| 3–4, 11–12, 17–18, 25–26 | 516.20 | 10,000 / 1,100 / 8,900 / 516.20 | 7,000 / 1,100 / 5,900 / 342.20 |
| 5–6, 13–14, 19–20, 27–28 | 516.20 | 10,000 / 2,800 / 7,200 / 417.60 | 7,000 / 2,800 / 4,200 / 243.60 |
| 7–8, 21–22 | 84.10 | 14,000 / 1,100 / 12,900 / 748.20 | 11,000 / 1,100 / 9,900 / 574.20 |
| 9–10, 23–24 | 748.20 | 14,000 / 2,800 / 11,200 / 649.60 | 11,000 / 2,800 / 8,200 / 475.60 |

### Age exemption, property credit and mixed-age allocation

```csv
taxsimid,year,state,mstat,page,sage,pwages,intrec,proptax,pensions,gssi,idtl
1,1987,20,1,66,0,20000,0,0,0,0,2
2,2015,20,1,40,0,0,15000,1500,0,0,2
3,2018,20,2,66,40,0,0,0,9000,6000,2
```

| ID and field | Main, head and now | Should be | Explanation |
|---|---:|---:|---|
| 1 · v33 / v36 / exemption credit | 1,000 / 16,500 / 18 | 2,000 / 15,500 / 18 | [PL 1987 c.504 §§12, 15](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c504.pdf#page=5) provides an age exemption. Only the credit counts it. |
| 2 · v37 / siitax | 0 / 0 | 300 / −300 | [§5219-KK](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC551.asp) gives half of $1,500 − $900. The federal standard trial clears home tax. Overlaps #269. |
| 3 · v32 | 2,000 | 5,000 | [§5122(2)(M-2)](https://legislature.maine.gov/statutes/36/title36sec5122.html) leaves a $4,000 subtraction if both payments go to the older spouse. The model splits Social Security equally but allocates all pension to the older spouse. The CSV cannot identify each recipient. |
