STATUS: READY

# Maine deductions, schedules and credits · PR 346, round 5

I reproduced every v4 P1 group before editing the implementation on
both the reviewed revision (`b78ab68`) and main (`43d41f7`) with
`-finit-local-zero`. I applied and checked the clean
merge tree `b9fc713` before making the Maine changes. After main added
#451, I applied its clean update and verified the merged files against
`f42c42b` (HEAD with `ab65f64`). A second clean refresh for #140
gave `a12af68` (HEAD with `f81a9d6`). Git metadata is read-only, so the
merge contents and the work are uncommitted, without a pending merge.
The first reproduction and the diagnostic worksheets used the
earlier main baseline. I repeated the targeted and sample comparisons
on the refreshed binaries. Tax means Maine tax after credits.

All five P1 calculation groups pass. The other two findings concern
property controls and option 49. Both are documented below. Seventeen of the eighteen prior checks keep
their results. The exception is qualifying investment interest in
`otheritem`. The [input limitation](#schedule-2-investment-interest-input-limitation)
costs $42.43 on the 2015 example if the expense is investment interest.
The [seeded comparisons](#comparison-with-main) show 13,889 and
10,980 changed Maine taxes for 287 and 346. The 34 and 29 farther
taxes under the primary interpretation fall in #269, #399 and #448.
All 2,500 non-Maine controls agree. The [independent reconstruction](me-round-5-independent.md)
has 91 farther taxes with matching controls, including the review's
82 IDs. The original generator was unavailable.

[Tests and changed rows](#cases-and-snapshots) · [Checks](#checks) ·
[Inherited findings](#inherited-not-changed)

| Review check | Main | Reviewed | Reference |
|---|---:|---:|---:|
| 2000 first wage, taxable / tax / rate at a cent | 2,000.01 / 40 / 2 | 2,000.00 / 0 / 999 | 2,000.01 / 40 / 2 |
| 1990 ID 1, tax | 3,408.29 | 3,408.30 | 3,408.29 |
| 2015 otheritem / property tax, net tax | 22,140.62 / 22,140.62 | 22,084.52 / 22,141.12 | 22,141.12 both |
| 2018 / 2024 / 2025 exact thresholds, credit with option 88 | 300 / 300 / 285 | 292.50 / 292.50 / 285 | 300 / 300 / 305 |
| 2017 shifted exemption, rates | 7.15 all | 999 / 7.15 / 7.38 / 7.15 | 7.15 all |

## Results on this build

All four implementation decisions give the reference amounts above.
The two 2000 returns have $2,000.01 and $2,000.02 taxable respectively.
Both owe $40.00 at 2% with `mtr=11,12`. The higher wage is a control.
For the following table the increment order is $0.001, $0.005, $0.01,
$1. Each row ran with option 88 off and on. The two settings agreed
on these rates.

| Review IDs and mtr | Main, % | Reviewed, % | Build = law, % |
|---|---:|---|---|
| 2000 first wage, 11 and 12 | 2 | 0 / 999 / 999 / 999 | 2 |
| 2000 second wage, 11 and 12 | 2 | 2 | 2 |
| 1990 ID 1, 17 | 8.50 | 9.10 / 9.10 / 0.60 / 8.42 | 8.50 |
| 1990 ID 2, 17 | 8.50 | 9.10 / −7.90 / 0.60 / 8.42 | 8.50 |
| 2000 ID 3, 17 | 7.90 | 8.50 / 8.50 / 8.50 / 7.91 | 7.90 |
| 2015 ID 4, 17 | 7.39 | 7.95 / 7.95 / 0 / 7.31 | 7.39 |
| 2015 ID 5, 17 | 7.39 | −71.55 / −7.95 / 0 / 7.31 | 7.39 |
| 2018 threshold ID 1, 11, 12 and 17 | 9.04 | 8.29 | 999 / 999 / 999 / 758.29 |
| 2024 threshold ID 3, 11, 12 and 17 | 8.47 | 7.72 | 999 / 999 / 999 / 757.72 |

| Case | Main | Reviewed | Build | Law |
|---|---:|---:|---:|---:|
| Threshold IDs 1 / 2, tax | 12,721.49 | 12,729.25 / 12,721.75 | 12,721.75 | 12,721.75 |
| IDs 3 / 4 | 26,661.12 | 26,670.05 / 26,662.55 | 26,662.55 | 26,662.55 |
| IDs 5 / 6, option 88=1 | 6,610.57 | 6,610.75 / 6,590.75 | 6,590.75 | 6,590.75 |
| Schedule 2 IDs 1 / 2, deduction | 19,288.10 | 20,000 / 19,288.10 | 19,288.10 | 19,288.10 |
| Same, taxable | 286,561.90 | 285,850 / 286,561.90 | 286,561.90 | 286,561.90 |
| Shifted exemption IDs 1 / 2 | 0 | 4,050 / 3,969 | 3,969 | 3,969 |
| Shifted exemption IDs 3 / 4 | 0 | 4,049.97 / 3,969 | 3,969 | 3,969 |

All six thresholds give the stated credits and taxes in both modes.
For IDs 5–6 the **default** 2025 marginal rate is still smoothed at
10.75% as on main. Option 88=1 gives the statutory step and 999%.

### Implementation

All new logic is in [20me.for](../../src/20me.for).
The [routine map](../../tools/units.tsv) removes `meseround` and
`mecents` and registers `meunits`.

1. Lines 158–161, 246–247, 517–518, 709 and 868–929 keep the actual
   federal SE deduction in AGI and dependent earnings. Federal
   [law87 lines 349–360](../../src/law87.for#L349) use half of
   `c(175)` or the separately saved `c(214)` in 2011–12. The normal
   path already has those amounts in `c(2)` and `c(37)`. The signed
   earnings fallback uses the same unrounded deductions. There is
   no hypothetical payroll run. The $2,000 comparison uses unrounded
   taxable income.
2. Lines 543–586 remove the part of the dividend mill included in
   federal AGI once per trial. The absolute dollar input scale counts
   both wages, the two separate SE amounts, trades and S corporation
   income, other income, deductions, housing expenses and benefits.
   The comparison allowance is 64 × double epsilon × this sum. The
   allowance is never added to income or tax. Lines 846–865 recognize
   equality at the start and each later step. Lines 1094 and 1104
   compare brackets in dollars and half-cent ties in hundredths.
   With the universal cent adjustment gone, the existing income tests
   at 412, 468, 530, 791, 822 and 830–832 also use the allowance.
   Their formulas and option behavior are unchanged.
3. Lines 180–199 use saved charity `c(23)`, state or sales tax
   `c(215)`, miscellaneous expenses `c(97)` and the remaining subject
   expenses. Option 49 omissions apply before the four-decimal
   Schedule 2 allocation. The federal return has no saved line for
   this denominator.
4. Lines 214–236 use the mill-free federal amount in shifted years.
   `ceiling` counts started steps even when option 88 is off. The
   same-year federal exemption remains subject to #448.

### Previous controls

I reran [the v3 examples](me-round-4.md#review-rows-fixed).
Both pension increments give 6.75%. The two 2018 dependent returns
give $78,103.53 taxable, $5,177.78 tax and first rate zero. Omitted
state tax gives $4,804.25 and both 2025 pension omission cases give
$2,782.50. The joint dependent credits remain $292.50 and $305.
The investment-interest assumption is the one exception, discussed
below. The [eight earlier corrections](me-round-3.md#deductions-and-rates)
cover 2019 separate and dependent returns, 2024 expense caps, 2025
separate pensions and three phase-out thresholds.

Review v3 line 24 was the 2018 dependent switch on $588 of profit,
`me-agi-thresholds` IDs 3–4. In `git show b78ab68 -- src/20me.for`,
the `meseround` call at 142–144 ran only in 1989–2015. Round 4
[documented its purpose](me-round-4.md#implementation) as keeping
the 2006 cutoff while preserving wage-cap effects. The 2018 fix
uses the same unrounded federal deduction in both AGI and earnings.

The separate 2006 cent-cutoff check from round 2 was outside those
eight. It changes under the required unrounded comparison. Main and
the reviewed build gave $937, 8.5% bracket and 8.5% rate. This build
gives the schedule amount $936.50, 7% bracket and 999% rate. See
the exact computation below. Both option 88 settings agree.

[Independent sample reconstruction](me-round-5-independent.md)

| Eight earlier checks | Main tax | Build = law | Additional result on build |
|---|---:|---:|---|
| 2019 separate | 10,718.43 | 10,725.15 | 7.15% |
| 2019 dependent, 49=51 | 2,691.69 | 2,694.69 | 2,000 itemized |
| 2024 dependent, ID 6 | 1,160.00 | 275.50 | 35,250 itemized |
| 2024 single, ID 7 | 1,777.43 | 1,760.75 | 35,250 itemized |
| 2025 separate pension | 4,679.14 | 4,587.64 | 96,427.20 Maine AGI |
| 2024 head | 7,457.60 | 7,457.60 | 118,850 taxable |
| 2025 joint at 200,050 | 10,405.68 | 10,405.78 | 159,750 taxable |
| 2025 joint at 400,100 | 26,854.12 | 26,854.35 | 10,300 exemption |

## Year-specific calculations

These references use the income, expenses and dependents in the review.
Dollar amounts retain sub-cent precision until display. Rates use the
[§5111](https://legislature.maine.gov/statutes/36/title36sec5111.html)
[printed schedules, bases and sources by year](me-rates.md).

### Self-employment income

- [PL 1997 c.557 E §§1–2](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c557.pdf#page=9)
  created the §5219-N credit from 1997 through its [2013 repeal](https://legislature.maine.gov/legis/bills/bills_126th/chapters/PUBLIC331.asp).
  On [2000 Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2000.pdf#page=2)
  wages exhaust the $76,200 Social Security ceiling. Half the remaining Medicare
  tax is 1,000.11 × 0.9235 × 0.029 ÷ 2 = 13.3922229825. Deducting this,
  76,136.71 of acquisition mortgage interest and 2,850 of exemption gives
  2,000.0077770175 and 2,000.0177770175. Both exceed 2,000. Both owe 40.00
  and face 2% on wages and dividends.
- The [1990 payroll ceilings](https://www.ssa.gov/oact/cola/cbb.html)
  were both $51,300. Neither $60,000 wage case owes SE tax. ID 1 owes
  830 + 8.5% × (46,532.88 − 16,200) = 3,408.2948. IDs 3–5 are below
  their respective 2000 and [2015](https://www.irs.gov/pub/irs-prior/f1040sse--2015.pdf#page=2)
  ceilings. Multiply 8.50% or 7.95% by (1 − 0.9235 × 0.153 ÷ 2) to get
  7.90% or 7.39% on an extra dollar of profit.
- Review v3 line 24 concerns `me-agi-thresholds` IDs 3–4. Under
  [PL 2017 c.474 B §§2,26](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC474.asp)
  the 2018 single phase-out begins above 80,000. Half of
  [Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2018.pdf)
  tax on 588 is 41.540877. Subtract it from both AGI and earnings.
  AGI is 79,999.989123 or 79,999.999123. The [dependent deduction](https://www.irs.gov/pub/irs-prior/p501--2018.pdf#page=25)
  equals net earnings plus 350. Both have 78,103.53 taxable and owe
  3,222 + 7.15% × (78,103.53 − 50,750) = 5,177.78. The first cent changes
  neither amount.
- On the [2006](https://www.irs.gov/pub/irs-prior/f1040sse--2006.pdf#page=2)
  separate return in `me-pension-controls` ID 4 and `me-fractional-income`
  ID 3, 24,465.07 + 1,006 − 71.0716365 − 4,300 − 2,850 = 18,249.9983635.
  The [2006 schedule](https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2006COMPEND.pdf#page=11)
  gives 296 + 7% × (18,249.9983635 − 9,100) = 936.499885445.
  A cent crosses the 18,250 boundary and its printed base of 937.
  The bracket is 7% and the finite difference exceeds the 999% output cap.

### Dependent credit

[§5219-SS(4)](https://legislature.maine.gov/statutes/36/title36sec5219-SS.html)
counts started steps on **excess** Maine AGI. At equality no reduction
applies. Each whole-dollar twin has the same income and deductions.
See the [annual line 17 and 18 worksheets](me-round-3.md#annual-worksheets)
and [annual credit worksheets](me-round-4.md#annual-authority).

| IDs | Maine AGI and assumptions | Tax after credit |
|---|---|---:|
| 1–2, 2018 head | 200,000 after deductible alimony. 18,000 × (1 − 80,000/112,500) leaves a 5,200 deduction and the exemption is 4,150. | 4,835 + 7.15% × (190,650 − 76,150) − 300 = 12,721.75 |
| 3–4, 2024 joint | 445,864 after an allowable active S corporation loss, less 45,864 of pension for the older spouse. Exemptions are 10,000 × (1 − 11,350/125,000) = 9,092. | 7,825 + 7.15% × (390,908 − 123,250) − 300 = 26,662.55 |
| 5–6, 2025 joint | 150,000 after an allowable active S corporation loss. Deduct 30,000 and exempt 10,300. | 3,109 + 6.75% × (109,700 − 53,600) − 305 = 6,590.75 |

For the first two pairs an increment of h dollars loses $7.50. The rates
in percent are 8.294 + 750/h and 7.722 + 750/h respectively because
the deduction declines by 16% or the exemption declines by 8% of h.
Wages, dividends and business trials all increase income by h. These
business trials fall below the SE minimum. At $0.001, $0.005 or $0.01
both rates display as 999%. At $1 they display as 758.29% and 757.72%.

### Schedule 2 allocation and shifted-year personal exemptions

[§5125(3)(A)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
removes the allowed income or sales tax. Federal [IRC §68(c)](https://www.govinfo.gov/content/pkg/USCODE-2015-title26/html/USCODE-2015-title26-subtitleA-chap1-subchapB-partI-sec68.htm)
excludes investment interest from the limit. Each Maine line 2a worksheet
uses Schedule A line 5 divided by the federal worksheet's line 3, to four
decimals. Line 27 miscellaneous deductions count in that denominator.
[§5126](https://legislature.maine.gov/statutes/36/title36sec5126.html)
uses IRC §151 for the same years. Each line 42 worksheet removes 2%
for each started $2,500 of excess, $1,250 if separate.

| Year | Maine allocation | Federal limit | Exemption |
|---|---|---|---|
| 2013 | [Schedule 2](https://taxsim.nber.org/historical_state_tax_forms/ME/2013/13_1040me%20book_downloadable.pdf#page=15) | [A-14](https://www.irs.gov/pub/irs-prior/i1040sca--2013.pdf#page=14) | [Line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2013.pdf#page=41) |
| 2014 | [Schedule 2](https://www.maine.gov/REVENUE/forms/1040/2014/sched_nr_guide_14.pdf#page=8) | [A-13](https://www.irs.gov/pub/irs-prior/i1040sca--2014.pdf#page=13) | [Line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2014.pdf#page=40) |
| 2015 | [Schedule 2](https://www.maine.gov/REVENUE/forms/1040/2015/15_1040me_book_download_jan2016.pdf#page=15) | [A-13](https://www.irs.gov/pub/irs-prior/i1040sca--2015.pdf#page=13) | [Line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=41) |
| 2016 | [Schedule 2](https://www.maine.gov/REVENUE/forms/1040/2016/16_1040%20sched%202_download.pdf) | [A-13](https://www.irs.gov/pub/irs-prior/i1040sca--2016.pdf#page=13) | [Line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2016.pdf#page=41) |
| 2017 | [Schedule 2](https://www.maine.gov/REVENUE/forms/1040/2017/17_1040me_sch2_d_sept18.pdf) | [A-14](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14) | [Line 42](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=41) |

[Internet TAXSIM 35](https://taxsim.nber.org/taxsim35/) field 28,
`otheritem`, explicitly lists “Miscellaneous (line 27)”. For 2013–17
`src/law87.for:565–570` uses `sttax = d(50)`, with
`sttax = max(sttax,d(52))` in 2013, then

```fortran
         deduc1 = char+sttax+d(51)+d(54)+d(56)+
     &   misc+busint+persin+d(66)+xmov
```

Moving expenses are zero here (562). Lines 598 and 601 say
`deduc2 = casu+edical+d(53)` and `deducp = deduc1+deduc2`.
Line 623 uses `dlim2 = .8*max(0.0d0,deduc1-d(57)-d(168))`.
Thus `d(66)` stays in the subject amount. The separate 2018+
formula at 592 also contains `d(66)`, but line 607 ends this
limitation after 2017.

On the 2015 pair, 26,165 of expenses less the 2% floor leaves 20,000
on [Schedule A line 27](https://www.irs.gov/pub/irs-prior/f1040sa--2015.pdf).
Property tax gives the same amount. Both reduce the 4,000 exemption to
2,400. The federal reduction is 3% × 50,000 = 1,500. At 22,141.12 state
tax the share is 22,141.12/42,141.12 → 0.5254. The deduction is
20,000 − 1,500 × 0.4746 = 19,288.10. The tax checks back to
1,021 + 7.95% × (286,561.90 − 20,900) = 22,141.12.

For the 2018 federal returns shifted to 2017 state law, the first two
AGIs are 261,500.001633 and 261,500.011633 after 5.838367 of deductible
SE tax. The wage-only pair has 261,501. All four exceed 261,500 by
less than a step, leaving 4,050 × 98% = 3,969 in both trials. The
deduction is fully phased out and each wage rate is 7.15%.

### References for inherited cases

- **2015 investment interest.** The CSV has no separate input for
  [Schedule A line 14](https://www.irs.gov/pub/irs-prior/f1040sa--2015.pdf).
  With 12,550 of true investment interest and 308,250 of taxable interest,
  all 1,500 of reduction belongs to the income tax. Taxable income is
  293,300 and tax is 22,676.80. Substitute only main's classification
  of the expense as subject to the limit. Keep ordinary state-tax
  feedback. At 22,719.23 the share is 22,719.23/35,269.23 → 0.6442.
  The deduction is 12,550 − 1,500 × 0.3558 = 12,016.30 and the
  reference tax is 1,021 + 7.95% × (293,833.70 − 20,900) = 22,719.23.
  Main's 12,550 standard deduction masked the effect on taxable income.
- **Option 49.** [PL 1981 c.463 C §2](https://lldc.mainelegislature.org/Open/Laws/1981/1981_PL_c463.pdf#page=30)
  adds back an IRC §116 exclusion. Interest omitted from the return
  supplies no such exclusion. Both 1981 Maine AGIs should be 40,000.
  [§5122(2)(M-2)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
  and [2025 Schedule 1S P3](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_1s_fillable.pdf#page=2)
  count gross Social Security received. If received but excluded from
  federal income, 20,000 still reduces 48,216 to 28,216. Maine AGI is
  85,000 − 28,216 = 56,784. If option 49 simulates **no receipt**,
  all 45,000 of the pension is deductible, leaving 40,000 as on ID 4.
- **2020 unemployment.** [§5122(2)(WW)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
  and [Maine's revised instructions](https://www.maine.gov/revenue/tax)
  reflect the 2020 exemption. [ARPA §9042](https://www.govinfo.gov/content/pkg/PLAW-117publ2/pdf/PLAW-117publ2.pdf)
  and [IRS guidance](https://www.irs.gov/newsroom/2020-unemployment-compensation-exclusion-faqs-topic-a-eligibility)
  exclude unemployment from the eligibility test. [Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2020.pdf)
  leaves 149,013.39 + 1,000 − 13.39075 = 149,999.99925. The full 10,200
  is excluded once. A phased deduction of 1,306.133457 and exemption
  of 4,300 leave 144,393.865793 taxable. Tax is 3,340 + 7.15% ×
  (144,393.865793 − 52,600) = 9,903.26.

## Inherited, not changed

### Schedule 2 investment-interest input limitation

**Issue draft · Identify investment interest separately for §68 and Form 8960.**
The CSV maps `otheritem` to `d(66)` and mortgage to `d(56)` at
`src/taxsim.for:181–184`. The federal limit includes both. No CSV
column supplies the excluded `d(57)`. A separate field is needed to
allocate the reduction to income tax alone when the other cost is
true investment interest. See also [the federal NIIT examples](me-round-4.md#6-federal-net-investment-income-tax)
and #449. This change does not alter federal calculations.

```csv
taxsimid,year,state,mstat,page,intrec,otheritem,idtl,opt1,opt1v
1,2015,20,1,40,308250,12550,2,0,0
2,2015,20,1,40,308250,12550,2,91,1
3,2015,20,1,40,308250,12550,2,49,50
```

| ID / amount | Main | Reviewed | Build | Investment-interest law | Substituted reference |
|---|---:|---:|---:|---:|---:|
| 1 itemized | 12,015.60 | 12,550 | 12,016.30 | 12,550 | 12,016.30 |
| 1 taxable | 293,300 | 293,300 | 293,833.70 | 293,300 | 293,833.70 |
| 1 tax | 22,676.30 | 22,676.80 | 22,719.23 | 22,676.80 | 22,719.23 |
| 2 tax, option 91=1 | 22,676.30 | 22,796.05 | 22,796.05 | 22,676.80 | 22,796.05 |
| 3 tax, option 49=50 | 22,676.30 | 22,796.05 | 22,796.05 | 22,676.80 | 22,796.05 |

This is a **substituted reference**. Substituting main's classification
in the annual worksheet gives the full build result as shown above.
The same treatment of the expense does not mean equal tax on the two
builds. Main limited the effect by taking its excessive standard
deduction. With zero state-tax feedback or omitted state tax the
combined category bears the full $1,500 limit, leaving $11,050.
Qualified investment interest would remain deductible in full.

The same hypothetical interpretation would move four more existing
[Schedule 2 tests](../../tests/cases/me-schedule-2-limit.csv) farther
on net tax. These controls assume all $12,550 is qualifying investment
interest, with the other expenses still subject to the limit. They
use the same substituted reference. The share is 1 for IDs 2–3,
0.7096 for ID 6 and 0.9185 for ID 8. The [2013–15 printed schedules](me-rates.md)
apply 7.95% above $20,900 plus $1,021. ID 2 is a half cent before
rounding with an exact $2,340 exemption.

| Test ID | Main | Build | Investment-interest law | Substitute main classification |
|---|---:|---:|---:|---:|
| 2 | 22,025.20 | 22,068.92 | 22,025.70 | 22,068.92 |
| 3 | 22,356.71 | 22,400.03 | 22,357.21 | 22,400.03 |
| 6 | 22,019.78 | 22,020.28 | 21,995.93 | 22,020.28 |
| 8 | 22,564.05 | 22,564.55 | 22,527.52 | 22,564.55 |

IDs 4–5 change only the reported deduction from round 4 because it
fully phases out. ID 7 omits the combined expense.

### Restored interest and gross benefits

```csv
taxsimid,year,state,mstat,page,pwages,intrec,pensions,gssi,idtl,opt1,opt1v
1,1981,20,1,40,40000,3000,0,0,2,49,14
2,1981,20,1,40,40000,0,0,0,2,49,14
3,2025,20,1,66,40000,0,45000,20000,2,49,91
4,2025,20,1,66,40000,0,45000,0,2,49,91
```

| ID | Federal AGI | Main Maine AGI / tax | Build Maine AGI / tax | Law Maine AGI / tax |
|---|---:|---:|---:|---:|
| 1 | 40,000 | 43,000 / 3,160 | 43,000 / 3,160 | 40,000 / 2,860 |
| 2 | 40,000 | 40,000 / 2,860 | 40,000 / 2,860 | 40,000 / 2,860 |
| 3 | 85,000 | 56,784 / 2,083.20 | 56,784 / 2,082.80 | 56,784 / 2,082.80 if received |
| 4 | 85,000 | 40,000 / 1,035.30 | 40,000 / 1,035.30 | 40,000 / 1,035.30 |

**Issue draft · Track actual exclusions under option 49.**
On main, `src/00util.for:391` reads restored interest in the 1981
exclusion reversal. Reversing just the actual exclusion should give
ID 2's result. The 2025 pension worksheet uses restored gross benefits
at `src/20me.for:677–684` on this build. If the option means zero
receipts, the ID 3 reference becomes ID 4's. These controls hold
federal AGI fixed. Round 4's option 49 correction covers only slots
20, 50, 56, 66 and 72.

### Taxable Social Security at the separate pension threshold

**Federal issue draft · Use double precision for the Social Security percentage.**
In [IRC §86](https://www.law.cornell.edu/uscode/text/26/86) and
[2025 IRS Publication 915](https://www.irs.gov/pub/irs-pdf/p915.pdf#page=6),
the taxable share here is 85% of $43,500, or $36,975. Main
`src/law87.for:455` uses a single-precision literal. The first
federal AGI including the dividend mill is $124,999.992037121
instead of $124,999.991. The discrepancy survives Maine's removal
of the mill and reaches the next cent's pension test.

Under [§5122(2)(M-3)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
and the [2025 worksheet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/sched_nr_guide_TY2025.pdf#page=10),
the first return subtracts $4,716 and the second $41,691 of pension.
Removing gross benefits and changing pension and wages preserves
**both** exact AGIs, federal $124,999.99 and Maine $83,308.99.
At $125,000 there is still no reduction. Both spouses use standard deductions.

```csv
taxsimid,year,state,mstat,page,pwages,pensions,gssi,idtl
1,2025,20,6,66,8024.99,80000,43500,2
2,2025,20,6,66,83308.99,41691,0,2
```

| ID | Main tax / rate | Build tax / rate | Law tax / rate |
|---|---:|---:|---:|
| 1 | 3,873.64 / 6.81% | 3,900.23 / 6.82% | 3,900.23 / 6.75% |
| 2 | 3,873.64 / 7.03% | 3,900.23 / 6.75% | 3,900.23 / 6.75% |

### Federal exemption precision in 2016 and 2017

For [Schedule 2 IDs 4–5](../../tests/cases/me-schedule-2-limit.csv),
the annual worksheets above remove 20 steps, leaving $2,430.
Main's federal computation at `src/law87.for:771` prorates the excess
including the mill and uses single-precision 0.02 (#448). The stored
exemption is $2,430.000003810 on both returns. Substituting this
exemption gives $21,598.104999728 and $21,698.504999728. The Maine
schedules give exact half cents with the statutory exemption.

| Year | Main | Reviewed and build | Law, half up |
|---|---:|---:|---:|
| 2016 | 21,598.38 | 21,598.10 | 21,598.11 |
| 2017 | 21,698.06 | 21,698.50 | 21,698.51 |

### 2020 unemployment below the threshold

**Federal issue draft · Remove the artificial dividend from unemployment eligibility.**
Main `src/taxsim.for:167` adds the mill before
`src/law87.for:486–495` tests eligibility. At $149,999.99925 of
modified AGI, the mill pushes the return above $150,000. Omit dividends
with option 49=12. There are no actual dividends, so exact modified
income remains $149,999.99925. The control recovers the full exclusion.

```csv
taxsimid,year,state,mstat,page,pwages,psemp,ui,idtl,opt1,opt1v
1,2020,20,1,40,149013.39,1000,10200,2,0,0
2,2020,20,1,40,149013.39,1000,10200,2,49,12
```

| ID | Main | Reviewed and build | Law |
|---|---:|---:|---:|
| 1 | 10,725.58 | 10,725.95 | 9,903.26 |
| 2 | 9,902.89 | 9,903.26 | 9,903.26 |

### Property credit controls

[§5219-KK](https://legislature.maine.gov/statutes/36/title36sec5219-KK.html)
and the [annual worksheets](me-round-3.md#property-and-sales-credits-left-to-269)
require the income adjustment. These three cases have capital losses.
The reference column retains round 4's convention of adding separately
displayed components. The mortgage control moves the home tax to
deductible mortgage interest at fixed AGI and taxable income. Dropping
the home tax alone changes the deduction on the last two.

| Seed / ID | Main | Build | Reference tax | Tax + credit | Drop home tax | Move to mortgage | Taxable, original → drop → move |
|---|---:|---:|---:|---:|---:|---:|---|
| 287 / 23020 | −483.14 | −483.15 | −379.63 | −260.11 | −260.10 | −260.10 | 0 → 0 → 0 |
| 287 / 23052 | 1,844.45 | 1,844.42 | 1,885.14 | 2,047.26 | 2,054.08 | 2,047.27 | 33,778 → 33,879 → 33,778 |
| 346 / 15870 | −174.04 | −174.05 | −156.35 | 48.68 | 207.42 | 48.69 | 5,949 → 8,391 → 5,949 |

The remaining cent in each mortgage comparison comes from separate
rounding. The [sample appendix](me-round-5-samples.md) includes
all original and mortgage rows. The corresponding removal rows follow.

```csv
taxsimid,year,state,mstat,page,pwages,dividends,intrec,stcg,ltcg,psemp,mortgage,proptax,idtl
23020,2023,20,1,64,3140,6972,0,-2588,0,0,0,0,2
23052,2023,20,1,19,53209,0,0,-1018,0,238,9431,0,2
15870,2014,20,8,36,5187,8129,13183,0,-590,0,17518,0,2
```

The [round 4 inherited cases](me-round-4.md#inherited-not-changed)
retain the federal issue drafts for #448 and #449 and the examples
for #447, separate spouses, business losses (#353, #384) and the
elderly credit (#380, #395). The standing merge order is #384,
then #346, then #395. Property and sales credits remain with #269.

## Precision checks

The first [ten exact ties](../../tests/cases/me-income-ties.csv) each failed
on a diagnostic copy with the comparison allowance set to zero.
A 600-case run used seven income amounts per return, then repeated
the design with offsetting Schedule C losses and S corporation
income. All 600 passed here. The zero-allowance build failed 234.

IDs 11 and 12 cover a defect found after the lane's report. Selecting
the 2013–15 bracket within the allowance could leave income a hair
below $5,200, so tax came out near −1e-12 and `twn` printed
`Error in TWN` into the CSV. `meschedule` now counts income within
the allowance as at the bound. The 1977–2025 sweep uses 720 rate
transitions on a $50 grid on main and four wage and S corporation
splits per transition. Only 160 of the 1,600 returns for 1989–2025
show taxable income at a printed cutoff. Across all 2,880 returns,
22 printed the error before this fix and none do now.
Tax before credits matches a return with the same interest and total
income on all but 40, the 2021–25 returns whose loss exceeds the
[§461(l)](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title26-section461) limit.

| Income in dollars | Cases | Failures without tolerance, ordinary / offset | Failures on build |
|---|---:|---:|---:|
| 2000 single, 9,250 | 120 | 14 / 31 | 0 |
| 2018 head, 200,000 | 120 | 27 / 26 | 0 |
| 2018 head, 201,000 | 120 | 23 / 29 | 0 |
| 2024 joint, 400,000 | 120 | 17 / 19 | 0 |
| 2025 joint, 150,000 | 120 | 25 / 23 | 0 |

These tests treat positive `nonprop` as fellowship income and
`otherprop` as rent. The threshold examples use negative `nonprop`
as deductible alimony. A taxable state refund has no separate field
and would require the different subtraction described in #447.
Neither random generator has those inputs or uses a dependent count
in place of the supplied child age.

### Alternate interpretation of nonprop

[§5122(2)(F)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
as amended by [PL 1989 c.880 §G-3](https://lldc.mainelegislature.org/Open/Laws/1989/1989_PL_c880.pdf#page=14)
excludes taxable state income tax refunds. See [2018 Schedule 1](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=17)
and [2024 Schedule 1S](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form%201040ME_Sch%201S_ff.pdf#page=1).
Applying that meaning to the first [ten exact ties](../../tests/cases/me-income-ties.csv)
makes IDs 3–8 farther because main omits the subtraction (#447).
Removing the refund from `nonprop` in the control leaves the same
lawful Maine AGI. For 2018 the tax falls by 8.294% of the refund,
for 2024 by 7.722%. The 2000 tax stays zero and the two 2025
examples move closer. The [full sensitivity and runnable controls](me-round-5-samples.md#refund-sensitivity-in-the-precision-checks)
list all 335 farther diagnostics under the refund interpretation.
All 600 same-Maine-AGI controls match. These are outside the two seeds.

| ID | Maine AGI after refund | Main | Build | Refund law = build control |
|---|---:|---:|---:|---:|
| 3 | 199,975.06 | 12,721.49 | 12,721.75 | 12,719.68 |
| 4 | 199,982.96 | 12,721.49 | 12,721.75 | 12,720.34 |
| 5 | 200,992.12 | 12,811.93 | 12,812.19 | 12,811.54 |
| 6 | 200,962.78 | 12,811.93 | 12,812.19 | 12,809.10 |
| 7 | 399,960.87 | 26,661.12 | 26,662.55 | 26,659.53 |
| 8 | 399,982.65 | 26,661.12 | 26,662.55 | 26,661.21 |

## Comparison with main

The [annual tables and all affected inputs](me-round-5-samples.md)
separate build differences from checks against the annual worksheets.
Equal tax does not imply that every line is correct. The 1977–88
counts compare binaries only. For later years the checks hold other
modeled lines and elections fixed.

| Seed | Maine returns | Maine tax changed | Higher | Lower | Rate changed | Any federal field | Federal tax | Federal tax with feedback off |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 287 | 24,500 | 13,889 | 12,030 | 1,859 | 3,999 | 7,187 | 6,467 | 20 |
| 346 | 20,000 | 10,980 | 9,298 | 1,682 | 3,086 | 6,546 | 5,969 | 25 |

Disabling state-tax feedback with option 91 leaves 20 and 25 federal
tax differences. With the same fixed federal election on each build,
all disappear for every option 51 mode tested (1, 2 and 3).
For all 96 positive-limit Schedule 2 trials I also recomputed the
allocation at the observed federal amounts. Of the 37 selecting the
standard trial, ten have expenses that would change this allocation.
The standard trial clears expenses before feedback. Using the
selected expenses matches all 96 displayed deductions. The 96
forced-itemization controls also match.

The 2,500 non-Maine records all matched in their original sequence,
including 24863, 24866, 24878, 24879, 25256 and 26404. The Arizona
control 24647 changed between the pre-merge revision and the merged
build, as expected from #343 on main. There was no difference from
main. The base Maine runs changed neither federal AGI nor payroll tax.
The 287 / 346 runs had 17 / 10 nonconvergence warnings on main and
1 / 1 on this build. The latter concern 26280 in state 37 and 3436
in Maine in 1978. Both also warned on the reviewed build.

### Class-explained

| Checked amount | Cause on main | Seed 287 | Seed 346 |
|---|---|---:|---:|
| Net Maine tax | Property tax fairness credit #269 | 17 | 13 |
| Net Maine tax | Nondependent 2018–20 SALT #399 | 8 | 12 |
| Net Maine tax | Federal personal exemption #448 | 9 | 4 |
| **Net Maine tax, primary interpretation** | **All classes** | **34** | **29** |
| Additional property credit only | #269 | 1 | 0 |
| Additional deduction only | #399 | 15 | 27 |
| Conditional net Maine tax | Investment-interest input limitation | 0 | 4 |
| Conditional deduction only | Investment-interest input limitation | 0 | 1 |
| Conditional NIIT | Investment interest #449 | 0 | 3 |

The original 106 Maine IDs in the first five categories are unchanged.
The [appendix](me-round-5-samples.md) gives main, build, reference
and control results, including source lines. Property comparisons use
the displayed-component convention with the three rounding qualifications
above. For 287 IDs 23020 and 23052, replacing just the property credit
before display gives −$379.62 and $1,885.15. The same rows remain
farther. The SALT controls hold income and expenses fixed. Federal
exemption controls use the corresponding shifted state year for
the same AGI with whole steps. Nine-decimal controls verified income
equality. See the [inherited issue drafts](me-round-4.md#inherited-not-changed).

### Sensitivity to investment interest

Four extra seed 346 taxes end farther if qualifying expenses in
`otheritem` are instead treated as investment interest. As in the
[round 4 sensitivity](me-round-4-samples.md#conditional-investment-interest-seed-346),
assume any necessary election to include eligible gains in investment
income. The primary comparison follows TAXSIM's federal choice.
The appendix isolates allocation at the observed federal limit, exemption
and state-tax input. Here I also recomputed the four-decimal share
with state-tax feedback and applied whole federal exemption steps.

| ID | Assumed interest | Main | Build | Law with interest | With only classification replaced | With all listed inherited inputs replaced | Classes |
|---|---:|---:|---:|---:|---:|---:|---|
| 11218 | 8,639 | 14,210.98 | 14,211.48 | 14,193.11 | 14,214.45 | 14,211.48 | Input, #448 |
| 11700 | 4,871 | 17,617.94 | 17,618.44 | 17,617.66 | 17,618.44 | 17,618.44 | Input |
| 17828 | 6,274 | 17,737.64 | 17,738.14 | 17,700.10 | 17,738.14 | 17,738.14 | Input |
| 18808 | 8,222 | 13,752.52 | 13,753.02 | 13,723.59 | 13,757.39 | 13,753.02 | Input, #448 |

The substituted references use main's expense classification. For
11218 and 18808 they also take the federal exemptions $917.504005
and $1,556.047190 in place of $880 and $1,501. Neither substitution
changes AGI. For these same four returns, the head now matches main
on NIIT. The three remaining conditional NIIT increases have their
own same-AGI controls in the appendix.

### Independent sample

The [reconstruction](me-round-5-independent.md) has all eight review
group sizes. The original generator was unavailable. The reconstructed
inputs reproduce all 82 reported farther IDs and nine additional
2019 joint returns, 3418–3442 in increments of three. All 91 pass
the corresponding controls at the same Maine AGI. There are 85
nondependent SALT cases (#399), four omitted-dividend cases and
two default 2025 smoothing cases. All nine additional cases also
exhibit the SALT effect with one and two children. This is a
reconstruction, so no count of identical inputs is inferred.

### Unexplained

No unexplained farther return was found in the seeded line checks,
the reconstruction or the named review rows. This conclusion is
limited to the amounts, elections and reference assumptions above.
The 1977–88 build comparison has no new legal reference.

## Cases and snapshots

The final comparison is **6,450 snapshot rows in 257 files**
against **5,935 rows in 237 files** on `f81a9d6`. Both sides include
the 22 new charity and 34 New York rows added to main during the run.

Each case has a matching CSV in [tests/expected](../../tests/expected/).
The 142 additions below cover each requested input, its applicable
marginal trials and the extra precision checks. Case comments give
main, build and statutory results.

| New cases | IDs | What the rows check |
|---|---|---|
| [me-se-marginals](../../tests/cases/me-se-marginals.csv) | 1–16, 17–56, 57–58 | Both low-income returns, five SE rates in both modes, two genuine sub-cent residuals on opposite sides of $2,000. |
| [me-credit-thresholds](../../tests/cases/me-credit-thresholds.csv) | 1–12, 13–60 | Six exact sums in both modes, then wages, dividends and profit at four increments on the two requested boundaries. |
| [me-income-ties](../../tests/cases/me-income-ties.csv) | 1–12 | Seven inputs, repeated with offsetting trades and active S corporation income. Then two at the 6.5% bracket's start. |
| [me-schedule-2-expenses](../../tests/cases/me-schedule-2-expenses.csv) | 1–2 | Line 27 and property tax have the same $19,288.10 deduction. |
| [me-schedule-2-limit](../../tests/cases/me-schedule-2-limit.csv) | 9–10 | No state tax in the allocation under 91=1 or 49=50. |
| [me-exemption-steps](../../tests/cases/me-exemption-steps.csv) | 1–4, 5–7, 8–10 | The review's shifted-year cases, exact thresholds in 2015–17 and one full separate step. |

These are all existing expected rows that change from the clean
merge of the reviewed revision with main. Only the named rows were
replaced. Four groups also have updated comments in the input files,
as does `me-agi-thresholds`.

| Case | IDs | Reason and change from reviewed results |
|---|---|---|
| me-agi-thresholds | 3 | With the unrounded deduction, the zero wage rate prints as −0.00. |
| me-fractional-income | 1 | Removing the zero-wage residue changes taxable income $59,399.94 → $59,399.93. The 10.50% rate holds. |
| me-fractional-income / me-pension-controls | 3 / 4 | Same 2006 return. Tax and pre-credit tax $937 → $936.50, bracket 8.50% → 7%, rate 8.50% → 999%. |
| me-printed-brackets | 14–15 | The next cent now costs $81 of exemption at each step, moving 7.38% → 999%. |
| me-schedule-2-limit | 1–5, 6, 8 | Expenses now count in line 2a. New deductions in ID order are $12,016.30, $12,006.25, $12,011.35, $11,998.75, $12,000.40, $20,808.10 and $13,962.00. IDs 4–5 change this field only. Other rows change taxable income, tax, rates and federal deductions through feedback. ID 7 omits the expense and stays unchanged. |
| me-standard-deduction | 225–226 | Removing the rounding adjustment in 2011–12 leaves a signed zero rate (−0.00). |
| numlt-age-route and numlt-count-route | 202592, 202594 in each | The 13.065% display tie returns to main's 13.07% from 13.06%. |

### Existing rows compared with main

Comparing numeric output by file, ID, year, state and occurrence
gives **14** changed existing rows. The four rate-only differences
in the [round 4 breakdown](me-round-4.md#description-checks-for-the-pr-owner)
are gone and the 2006 control is new. The earlier removal of
`me-dependent-pension.stderr` stands.

| IDs | Main → build |
|---|---|
| me-dependent-credit-2025 3–5 | Schedule and net taxes rise $0.66, $0.18, $0.19 with printed bases. |
| me-dependent-credit-count 5 | $2,805.31 → $2,804.88 with the printed base. |
| me-pension-controls 3 | Standard amount $18,800 → $8,350, taxable $7,583 → $7,593 and bracket and marginal rate 4.50% → 2%. |
| me-pension-controls 4 | $937 → $936.50, as above. |
| me-pension-under-55 1–2 | Taxable $210,753.99 → $210,743.08. Credit $129.98 → $127.50, net $14,197.98 → $14,200.46. |
| me-pension-under-55 3–4 | Schedule and net tax $1,760.28 → $1,759.88. |
| salt-rebates 15–16 | Printed tax −$0.35. Feedback increases federal tax by $0.08. |
| salt-rebates 17–18 | Only the 2025 basic deduction changes, $12,550 → $15,000. |

## Checks

All executables were built with `FC=gfortran` and
`MACOSX_DEPLOYMENT_TARGET=15.0`. Build comparisons use
`-O0 -w -static-libgfortran -static-libgcc -static-libquadmath -finit-local-zero`.
Main was built in a separate temporary worktree. The normal build
and the bounds build use their own flags, with no zero initialization.

| Command on both refreshed merges | Result |
|---|---|
| `tools/build.sh` | built build/taxsim |
| `python3 tests/test_split.py` | Ran 15 tests, OK |
| `python3 tests/test_exchange.py` | Ran 4 tests, OK |
| `python3 tests/test_runner.py` | Ran 41 tests, OK |
| `python3 tests/run.py` | Output matches tests/expected. |
| `FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds` | built build/bounds |
| `python3 tests/run.py build/bounds` | Output matches tests/expected. |
| `FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh` | No test case depends on an unset local variable. |
| `git diff --check` | No whitespace errors. |

On the #451 merge both snapshot runs reported 5,954 unscored rows.
After #140 both builds again ended with `Output matches tests/expected.`
and `TOTAL: 376/460 rows agree with PolicyEngine, 84 disagree, 5988 unscored`.
The new lookup check, `python3 tests/tablki_check.py`, also passed on the final build.
`tablki: 722 tables pass (361 with option 88)`
I removed the two temporary baseline worktrees after comparison.
The external comparisons are separate from snapshot agreement.
The unset-variable runs both printed the same convergence warnings
in states 11 and 37. The first attempt during the upstream update
saw `charcash` with the older binary. The results above are from complete
reruns after rebuilding at each refresh.
The added Fortran lines fit within column 72. The unit map uses tabs.

### Options and increments

The new main maps `charcash`, `charprop` and `charother` to
`d(58:60)` at `src/taxsim.for:182`. All three are in the comparison
scale. The federal amount `c(23)` supplies allowed gifts to Schedule 2.
I repeated the 2015 $20,000 case with each gift, a mix and three
option 49 omissions. All seven gift variants and both expense
controls give $19,288.10 itemized, $286,561.90 taxable and $22,141.12
tax. All 285 targeted outputs from the pre-update build were identical
on the refreshed build.

After #140 I rebuilt main and the uncommitted result in separate
directories. The shared table change at `src/00util.for:258` affects
the open-ended band. Maine's 1988 tables already have this band
in the last slot. On **each side**, all numeric fields agreed with
the earlier binaries on both full samples, all 2,500 controls,
the 5,944 reconstructed inputs and 285 targeted inputs. This also
checks that the comparison details in the two appendices still
apply to the refreshed builds.

The three-build option comparison ran 1,294 trials on 46 cases.
It covered 49 (12, 50, 51, 56 and 66), 86, 89, 30, 51=3, 27=1/2,
88 and 52 with $0.001, $0.005, $0.01 and $1. Marginal inputs were
11, 12, 17 and, on expense cases, 51, 56 and 66. These are
sensitivity checks. Options that change the tax base do not have
the same reference as the unmodified return. The primary rate
tables above use the law for the stated inputs. The shifted cases
retain 7.15% on wages and dividends at all four increments.
The build also keeps the 2015 payroll-cap pair at 7.95% and 8.44%. A profit increment
in the 2000 low-income pair gives 1.97% after Medicare tax. The
analogous 2017 shifted returns give 7.05% on profit with existing
SE income and 7.15% on the wage-only pair, below the SE minimum.

### One-cent sweeps

For each pivot I varied wages by 100 consecutive cents from −$0.50
to +$0.49 and repeated with business income. For the ordinary grids
$100 of profit avoids a payroll-tax change. The review-specific
grids retain the actual profit and the corresponding SE calculation.
The reference uses the [annual schedules](me-rates.md),
[deductions](me-deductions.md) and [annual phase-out worksheets](me-round-3.md#annual-worksheets).
The 396,400 original comparisons on the #451 merge break down as follows.

| Decision | Rows | Result |
|---|---:|---|
| 1997–2012 low-income cutoff | 3,200 | All match at the observed earned income credit. |
| 2018–25 dependent phase-out | 125,000 | All match. Includes each started step through exhaustion on a ten-year-old. |
| 2013–17 shifted personal exemptions | 204,000 | All match. Four filing statuses at the start and each of 50 steps. |
| 1989–2025 printed brackets | 60,000 | All match on taxable income and pre-credit tax, holding the reported minimum tax fixed. |
| 2013–17 federal limit starts | 2,000 | All match after accounting for the selected federal deduction. |
| Five SE rates and the review's low-income, shifted and three exact-income thresholds | 2,000 | All match. |
| 2002 half-cent tie | 200 | All match. |

On the 2,000 allocation trials I first assumed the entered cost
survived federal itemization. In 392 property-tax cases, 196 each
in 2016 and 2017, the standard trial won and cleared that input.
As in the seeded trial check, this leaves only income tax and the
Maine itemized amount is zero. All 2,000 deductions agree using the
selected trial, as do all 2,000 forced-itemization controls.

The first low-income comparison omitted the nonrefundable earned
income credit on the 40-year-olds. It accounts for all 1,274
differences above the limit, 98 per year in 2000–12. Holding that line
at its observed unrounded amount reproduces each result. A further
3,200 trials at age 20 have no earned credit and all match directly.
The 19,200 additional 2025 cases for a five-year-old match through
the doubled credit's last step.

For thresholds where only the numerical comparison changed I also
compared with the reviewed build. Total credits at 102,000 sales
credit trials, 1,800 relief payments and 600 property credits were
unchanged. These are arithmetic consistency checks. The inherited
formulas remain with their existing issues.
