# Federal elderly credit and Maine · [#380](https://github.com/PolicyEngine/taxsim/issues/380)

The issue's return now gives $65 of Maine tax and a 2% rate. Two
consequences follow.

- On 17 Maine returns the [deduction election](#why-some-federal-columns-change)
  switches: itemizing now gives the lower combined federal and Maine
  tax. Seven of them pay more federal tax, by up to $32.48, and less
  Maine tax.
- In [1987–97](#federal-omission-198797) the federal calculation leaves
  this credit out of net federal tax (#203). The new slot records the
  amount that fits the federal tax limit, which is what Maine's law
  takes 20% of, rather than the zero the federal code subtracts.

## Review return

The 2012 gain is in the federal 0% bracket. The tentative $300 cannot
reduce federal tax. [36 M.R.S. §5219-A](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
gives Maine 20% of the allowed amount, so no credit. The
[2012 Maine schedule](me-rates.md#19932012) taxes $3,250 at 2%.

```csv
taxsimid,year,state,mstat,page,ltcg,idtl
1,2012,20,1,66,13500,2
```

| Output | Main 1c9c611 | Start f78210c | Revised | Law |
|---|---:|---:|---:|---:|
| Federal tax before credits and net tax | 0 | 0 | 0 | 0 |
| Maine taxable income v36 | 0 | 3,250 | 3,250 | 3,250 |
| Maine tax before credits staxbc | 0 | 65 | 65 | 65 |
| Maine credits v40 | 60 | 60 | 0 | 0 |
| Maine tax siitax | −60 | 5 | 65 | 65 |
| Maine srate | 1.5% | 3.5% | 2% | 2% |

## Federal storage

[IRC §22](https://www.law.cornell.edu/uscode/text/26/22) sets the
tentative amount. [IRC §26(a)](https://www.law.cornell.edu/uscode/text/26/26)
limits the combined credits. [2012 Schedule R lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
takes the smaller amount.

- `src/law87.for:50,1540–1553,1796–1811` keeps `elder` in position 54
  and stores the part that fits the existing limit as `eldallow` in 227.
  The limit includes AMT from 2000. It deducts foreign tax credit
  and nonrefundable care, skipping refundable care in 2021.
  The existing education and child credit calculations and federal
  totals are untouched. See the federal omission before 1998 below.
- `src/nlaw.for:28,34–36,61–77` zeros all 255 positions on each call.
  Position 227 is unused padding `comadd2(23)` in `law60.for:36–37`
  and `comnadd1(23)` in `law79.for:39–40`. In `19la.for:309` it is
  unused `c227` in law24. Those routines leave zero, including when
  option 79 shifts the state year. The named blocks, array references
  and payroll writes had no other use of 227. No layout moved.
  `c150` is unchanged. TAXSIM calls law87 for 1987–2023 and
  law24 for later years.
- `src/20me.for:370–374,555–564` uses 20% of 227 in 1989–2015
  with the existing nonrefundable Maine limit. [PL 2015 c.267
  §§DD-25, DD-34](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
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

I left 1978–86 unchanged because law79 has no allowed slot. In 1987–88
repointing the credit alone would make both examples below worse.

## Other readers of the tentative credit

Slot 227 is available only in 1987–2023. A zero floor in a federal
liability calculation may already absorb a tentative excess. No changes
were made to any of these routines.

| File and lines | Federal amount called for |
|---|---|
| `05ca:647,649` | **Tentative analogue** for 1978–91. Former R&TC §17052.9 initially computed a state amount, later half the §22 computation, with a public-pension alternative. [1982 c.195 p.600](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1982/82Vol1_Chapters.pdf#page=602), [1985 c.1461 §8](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1985/85Vol3.PDF#page=1113), [1987 c.1138 §21](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1987/87Vol3.PDF#page=14). |
| `15in:159–160` | **Tentative**, 2/15 through 1979 and 12.67% in 1980. [Former IC 6-3-3-4.1](https://law.justia.com/codes/indiana/2024/title-6/article-3/chapter-3/section-6-3-3-4-1/), [45 IAC 3.1-1-78](https://www.law.cornell.edu/regulations/indiana/45-IAC-3.1-1-78), [Bulletin 7](https://secure.in.gov/dor/files/ib07.pdf#page=4). |
| `19la77:211,213` | **Allowed** under [La. R.S. 47:297(B)](https://law.justia.com/codes/louisiana/2015/code-revisedstatutes/title-47/rs-47-297/). Lines 217–222 overwrite both reads. |
| `23mi:194,548,610` | **Schedule R base** for the subtraction and investment deduction cap. Keep `c(54)/.15`. [MCL 206.30(1)(f)(v), (p)](https://www.legislature.mi.gov/documents/mcl/pdf/mcl-206-30.pdf#page=2). |
| `24mn:1897` | **Probably tentative**, 1987 only. [Minn. Stat. §290.06 subd.20, art.1 §33](https://www.revisor.mn.gov/laws/1987/0/268/) uses 40% of the amount qualifying under §22. Neither the text nor the [DOR history](https://www.lrl.mn.gov/docs/pre2003/mandated/890340.pdf#page=59) settles §26 explicitly. Verify the 1987 M1 before switching. |
| `28ne:105` | **Allowed**, 100% in 2024–25 under [Neb. Rev. Stat. §77-2715.07(1)(a)](https://nebraskalegislature.gov/laws/statutes.php?statute=77-2715.07). Requires a law24 slot. |
| `28ne77:862,864` | **Allowed**, half in 1981–88, full in 1989–2023. [1981 LB197 §§1–2](https://nebraskalegislature.gov/FloorDocs/87/PDF/Slip/LB197.pdf#page=3), [1987 LB773 §6](https://nebraskalegislature.gov/FloorDocs/90/PDF/Slip/LB773.pdf#page=5), [1989 LB739 §§2,4](https://nebraskalegislature.gov/FloorDocs/91/PDF/Slip/LB739.pdf). |
| `33ny:591` | **Allowed** in the child credit limit under [Tax Law §606(c-1)](https://www.nysenate.gov/legislation/laws/TAX/606) and [IT-213-I A10f](https://www.tax.ny.gov/pdf/2024/inc/it213i_2024.pdf#page=2). This read is bypassed by the current year dispatch. |
| `33ny77:1567` | **Allowed**, 2018–21, recompute with NY federal AGI if required. [Tax Law §606(c-1)](https://www.nysenate.gov/legislation/laws/TAX/606), [2018 A8g](https://www.tax.ny.gov/pdf/2018/inc/it213i_2018.pdf#page=2), [2021 A8h](https://www.tax.ny.gov/pdf/2021/inc/it213i_2021.pdf#page=2). |
| `38or:593` | **Tentative**, 40% in 1987–2015. [ORS 316.087(1)](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1987-Chapter-316.pdf) expressly disregards §26. [Sunset](https://www.oregonlegislature.gov/bills_laws/ors/ors316.html). |
| `40ri:242,245,488` | **Allowed** in recomputed federal liability through 2000. [R.I. Gen. Laws §44-30-2(a)–(b)](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-I/44-30-2.htm). |
| `46vt:198` | **Allowed** in federal liability through 2000 under former 32 V.S.A. §§5811(4), 5822. [Tarrant, Vermont Supreme Court](https://law.justia.com/cases/vermont/supreme-court/1999/96-608op.html), [JFO p.25](https://ljfo.vermont.gov/assets/Publications/Other-Fiscal-Facts-Booklets/f03afd0147/2000_Fiscal_Facts.pdf#page=25). |

## Comparisons

**Federal outputs change on 17 Maine returns, all through the deduction election.**
All 17 changes come from a different deduction election. No other
state or federal-only return changed. No Maine state result moved
farther from the credit calculation.

| Default run | Returns | Changed Maine tax | Changed Maine rate | Changed federal fields | Changed federal liability |
|---|---:|---:|---:|---:|---:|
| Maine, 1977–2025 | 32,928 | 981 | 771 | 17 | 7 |
| All 50 other jurisdictions, 1977–2025 | 7,350 | 0 | 0 | 0 | 0 |
| Federal only, 1960–2025 | 6,600 | 0 | 0 | 0 | 0 |

The two control batches matched byte for byte, including stderr. Six
unchanged convergence warnings occurred in Colorado and Maryland.
Maine and federal-only batches had empty stderr. Rates count numeric
changes, ignoring signed zero.

### Maine by year

Each year had 672 returns. Unlisted years (1977–90, 1999–2000, 2016–25)
had zero changes. The federal column counts changes in any federal field.

| Year | Tax changes | Rate changes | Sum of tax increases | Largest increase | Federal |
|---|---:|---:|---:|---:|---:|
| 1991 | 6 | 6 | 5.20 | 1.28 | 0 |
| 1992 | 26 | 26 | 84.68 | 8.09 | 0 |
| 1993 | 29 | 29 | 110.49 | 9.97 | 0 |
| 1994 | 34 | 34 | 215.09 | 13.66 | 0 |
| 1995 | 46 | 46 | 285.52 | 14.35 | 0 |
| 1996 | 46 | 46 | 356.76 | 16.54 | 0 |
| 1997 | 41 | 13 | 541.39 | 20.00 | 0 |
| 1998 | 32 | 5 | 257.82 | 12.00 | 0 |
| 2001 | 38 | 4 | 53.70 | 2.00 | 0 |
| 2002 | 34 | 0 | 147.00 | 6.00 | 0 |
| 2003 | 45 | 11 | 828.48 | 39.00 | 0 |
| 2004 | 53 | 44 | 1,477.06 | 58.20 | 4 |
| 2005 | 57 | 48 | 1,665.16 | 61.92 | 4 |
| 2006 | 53 | 45 | 1,599.13 | 60.92 | 3 |
| 2007 | 50 | 44 | 1,574.01 | 64.23 | 2 |
| 2008 | 84 | 79 | 2,978.39 | 67.26 | 2 |
| 2009 | 78 | 74 | 2,648.10 | 65.08 | 1 |
| 2010 | 78 | 74 | 2,639.10 | 64.08 | 1 |
| 2011 | 76 | 73 | 2,548.88 | 62.56 | 0 |
| 2012 | 62 | 57 | 1,775.10 | 61.58 | 0 |
| 2013 | 5 | 5 | 23.35 | 6.23 | 0 |
| 2014 | 4 | 4 | 15.52 | 6.23 | 0 |
| 2015 | 4 | 4 | 7.62 | 2.28 | 0 |
| Total | 981 | 771 | 21,837.55 | 67.26 | 17 |

On all 981 changed state returns the credit in v40 fell and Maine tax rose.
ID 21219 had the largest tax increase ($67.26). ID 24722 tied for
the largest rate change (6.5 percentage points). Both are in the new cases.

### Why some federal columns change

`src/tcalc.for:26–57` chooses the smaller unrounded sum of federal
and state tax. On 17 returns the former tie or standard advantage
disappears. Each of the 17 has exactly the same federal outputs on all
three builds when each election is held fixed. All 17 move from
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

The full Maine sample was also run separately with option 51 set to 1
and 2. Forced standard changed 998 Maine taxes and no federal fields.
Forced itemization changed 158 Maine taxes. On four returns v17, v18
and v19 changed through [IRC §164](https://www.law.cornell.edu/uscode/text/26/164)
and the state deduction loop in `src/tcalc2.for:25–49`. None changed
federal tax or rate. All four are age 69, single, gains only, $16,772,
$17,085 or $17,398 in 2008 or $17,398 in 2009.

### Reproduction and law check

The starting build was f78210c. I built origin/main (1c9c611) in a
temporary detached worktree of a local bare copy and removed that
worktree. The comparison builds use the normal macOS flags plus
`-finit-local-zero`. CSV batches used idtl 2 and ran sequentially.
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

For the 981 changed state returns I checked the base and one-cent wage
increase independently under TAXSIM's continuous rate convention.
I used reported deductions and exemptions, the §22 initial amounts,
the $7,500 single or $10,000 joint threshold, half the excess AGI
and nontaxable benefits. In this income range the regular rate is 15%
through 2000 and 10% later. The gains rates used are 15% through
1996, 10% in 1997–2003 (pre-May sale in 2003), 5% in 2004–07 and
0% thereafter. None of these rows has care, EITC or AMT.
I checked the lesser of tentative credit and federal tax, applied 20%,
the [Maine rates](me-rates.md) and Maine tax cap, and allowed the
[low-income credit](me-credits.md#when-the-taxpayer-count-matters)
where applicable. No discrepancy exceeded half a cent or 0.005
percentage points for tax before credits, v40, net Maine tax or srate.
This checks the affected amounts conditional on the deductions.
It does not validate every unrelated line of either return.

## New cases and snapshots

[me-elderly-allowed.csv](../../tests/cases/me-elderly-allowed.csv) adds
22 rows and [one new expected file](../../tests/expected/me-elderly-allowed.csv).
Each row has a law comment. No existing expected row changed. The
table shows Maine tax / srate in percent. Main is included to distinguish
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

No existing snapshot was rewritten. I verified the 22 new tax amounts
before saving stdout for this one new file. No `--update` was needed.
There are no new program units. All added Fortran lines fit column 72.

```text
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh
built build/taxsim
python3 tests/run.py
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5509 unscored
Output matches tests/expected.
python3 tests/test_split.py
Ran 15 tests in 116.999s
OK
python3 tests/test_exchange.py
Ran 4 tests in 23.151s
OK
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh
No test case depends on an unset local variable.
FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds
built build/bounds
python3 tests/run.py build/bounds
TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5509 unscored
Output matches tests/expected.
```

The uninitialized check reproduced the existing Georgia and Oklahoma
convergence warnings on both builds. Expanding the four named common
blocks gave 255 elements apiece. An option 79 probe alternated federal
years 2012, 1986, 2021, 2024, 2012 with Maine years 2012, 1989, 2012,
2012, 2012. The two 2012 results matched and both the 1986 and 2024
passes returned zero Maine elderly credit.

## Inherited, not changed

### Federal omission, 1987–97

At `src/law87.for:1592,1782–1795,1821,2105–2116`, only 1998 and later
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

| ID | fiitax now, all three builds | Should be | Missing credit |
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
| 98 | Maine elderly credit / siitax | 15 / 60 | 52.50 / 22.50 |

Federal figures and Maine credit amounts match main and the starting
head. Maine net tax here compares the starting head and revision.
Main's earlier standard deduction instead gives $12 and −$15.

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
also applies the single $7,500 threshold when just one spouse qualifies.

### Federal worksheet priorities

I found no CSV return demonstrating a discrepancy from education
or saver's credits. Neither is an input in `src/blocvars.for:5–17`.
The [1998](https://www.irs.gov/pub/irs-prior/i1040sr--1998.pdf#page=3)
and [1999](https://www.irs.gov/pub/irs-prior/i1040sr--1999.pdf#page=3)
worksheets subtract care. The
[2004 form](https://www.irs.gov/pub/irs-prior/f1040sr--2004.pdf#page=2),
[2012 worksheet](https://www.irs.gov/pub/irs-prior/i1040sr--2012.pdf#page=3)
and [2015 worksheet](https://www.irs.gov/pub/irs-prior/i1040sr--2015.pdf#page=4)
subtract foreign tax and care. Education and retirement savings follow
those lines on [Form 1040](https://www.irs.gov/pub/irs-prior/f1040--2012.pdf#page=2)
and do not enter the worksheet. The
[2023 worksheet](https://www.irs.gov/pub/irs-prior/i1040sr--2023.pdf#page=3)
adds [Schedule 3 line 6l](https://www.irs.gov/pub/irs-prior/f1040s3--2023.pdf),
a Form 8978 amount. There is no CSV field for this or for foreign tax.
No ordering change was made.

### Sales tax estimate on the 2004 itemized trial

```csv
taxsimid,year,state,mstat,page,ltcg,idtl,opt1,opt1v
13,2004,20,1,69,12077,2,51,2
```

| Output | Now, all three builds | With IRS optional table |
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

| Year | Maine tax / srate now (all three builds) | Tax with only the new base | Tax / srate should be |
|---|---:|---:|---:|
| 1986 | −150 / 0 | unavailable | 0 / 0 |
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

| 1987 federal field | Now, all three builds | Should be |
|---|---:|---:|
| Standard deduction v13 | 3,290 | 3,750 |
| Taxable income v18 | 4,010 | 3,550 |
| Tax before credits v28 | 529.50 | 460.50 |
| fiitax | 529.50 | 0 |

In 1988 the code omits two credits at `20me.for:516–535,555`.
[PL 1987 c.819 §§2,6](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c819.pdf#page=5)
and [c.892 §2](https://lldc.mainelegislature.org/Open/Laws/1987/1987_PL_c892.pdf#page=4)
give $120 less $60 standard and two $55 exemption credits, floored at
zero. The model would allow only $9 against its full $120.
