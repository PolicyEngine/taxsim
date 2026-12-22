# Maine deductions and credits, round 4

Main is `1c9c611`, before is the reviewed `8c49d7d`, and now is this
uncommitted revision of #346. All dollar figures use full-year residents.
Tax means `siitax` unless otherwise indicated. Rates are percentages.
[Annual counts and controls](me-round-4-samples.md) · [Printed schedules](me-rates.md) ·
[Previous review](me-round-3.md)

All ten review rows assigned for correction match the specified
amounts. In the two [seeded comparisons](#seeded-comparisons),
63 Maine taxes move farther from a checked reference. Thirty
involve property credits, 20 involve nondependent SALT and 13
involve the federal personal exemption. The [disclosures](#inherited-not-changed)
include the federal draft issues and input limitations. The
[description counts](#description-checks-for-the-pr-owner) distinguish
the reviewed commit from this revision.

## Review rows fixed

| Case and field | Main | Before | Now | Law |
|---|---:|---:|---:|---:|
| 2025 separate pension, $0.01 increment · srate | 7.08 | 7.40 | 6.75 | 6.75 |
| Same, $1 increment · srate | 6.75 | 6.76 | 6.75 | 6.75 |
| 2018 dependent, first wage · v34 / srate | 1938 / 0 | 1896.46 / 0.63 | 1896.46 / 0 | 1896.46 / 0 |
| Same, next cent · v34 | 1938.01 | 1896.47 | 1896.47 | 1896.47 |
| Both · v36 / tax | 78061.99 / 5174.78 | 78103.53 / 5177.78 | 78103.53 / 5177.78 | 78103.53 / 5177.78 |
| 2018 joint · sctc / tax | 296.25 / 27314.92 | 296.25 / 27314.41 | 292.50 / 27318.16 | 292.50 / 27318.16 |
| 2025 joint · sctc / tax | 285 / 6610.57 | 285 / 6610.75 | 305 / 6590.75 | 305 / 6590.75 |
| 2012 option 49=50 · v35 / v36 | 7747.50 / 64600 | 7299.45 / 69850.55 | 12550 / 64600 | 12550 / 64600 |
| Same · tax | 4802.50 | 5250.55 | 4804.25 | 4804.25 |
| 2025 option 49=20 · v32 / v36 | 52000 / 39450 | 40000 / 25000 | 60000 / 45000 | 60000 / 45000 |
| Same · tax | 2408.28 | 1450 | 2782.50 | 2782.50 |
| Zero pension control · v32 / v36 / tax | 60000 / 47450 / 2948.28 | 60000 / 45000 / 2782.50 | 60000 / 45000 / 2782.50 | 60000 / 45000 / 2782.50 |
| 2015 Schedule 2 · v35 / v36 | 12015.60 / 293300 | 12016.25 / 293833.75 | 12550 / 293300 | 12550 / 293300 |
| Same · tax | 22676.30 | 22719.23 | 22676.80 | 22676.80 |

## Annual authority

[36 M.R.S. §5122(2)(M-2)–(M-3)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
limits the subtraction to pensions in federal AGI. The [2025 Schedule 1S](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_1s_fillable.pdf#page=2)
preserves the full $48,216 at $125,000 separate. Both increments end at
$55,034 taxable. [PL 2017 c.474 B §§2,26](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC474.asp)
sets the single 2018 deduction threshold at $80,000. Half the
[2018 SE tax](https://www.irs.gov/pub/irs-prior/f1040sse--2018.pdf)
is $41.540877. It reduces AGI and [dependent earnings](https://www.irs.gov/pub/irs-prior/i1040gi--2018.pdf#page=35)
equally. Both returns remain below the threshold.

[§5219-SS(1),(4)–(5)](https://legislature.maine.gov/statutes/36/title36sec5219-SS.html)
and [PL 2017 c.474 B §§17,26](https://legislature.maine.gov/legis/bills/bills_128th/chapters/PUBLIC474.asp)
govern the credit. The Maine Schedule A worksheets for
[2018](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=22),
[2019](https://www.maine.gov/REVENUE/forms/1040/2019/19_1040me_a_dwnldff.pdf#page=2),
[2020](https://www11.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_sched_a_dwnloadff.pdf#page=2),
[2021](https://www11.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_sched_a_dwnldff.pdf#page=2),
[2022](https://www11.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/22_1040me_sched_a_ff.pdf#page=2),
[2023](https://www11.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/23_1040me_sched_a_ff.pdf#page=2)
and [2024](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form1040me_Sch%20A_ff.pdf#page=2)
start with $300 per dependent. Each started $1,000 above $400,000 joint
or $200,000 otherwise costs $7.50. The [2025 worksheet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_dependent_exemption_tx_cr_fillable.pdf)
gives $305, doubled under six, with a $20 reduction per started $500.
The joint threshold is $150,000 of Maine AGI.

[§5125(3)(A)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
removes income or sales tax included on federal Schedule A. The
[2012 federal form](https://www.irs.gov/pub/irs-prior/f1040sa--2012.pdf)
leaves only mortgage interest in the review's option 49 case.
[IRC §68(c)(2),(f)](https://www.govinfo.gov/content/pkg/USCODE-2024-title26/html/USCODE-2024-title26-subtitleA-chap1-subchapB-partI-sec68.htm)
excludes investment interest from the overall limit. Each Maine line
2a worksheet allocates the federal reduction by the ratio of Schedule A
line 5 to the federal limitation worksheet's line 3, rounded to four
decimals. In 2015 the ratio is 1.0000, so all $1,500 is allocated to tax.

| Year | Maine Schedule 2 | Federal Schedule A instructions |
|---|---|---|
| 2013 | [Line 2a](https://taxsim.nber.org/historical_state_tax_forms/ME/2013/13_1040me%20book_downloadable.pdf#page=15) | [Worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2013.pdf#page=14) |
| 2014 | [Line 2a](https://www.maine.gov/REVENUE/forms/1040/2014/sched_nr_guide_14.pdf#page=8) | [Worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2014.pdf#page=13) |
| 2015 | [Line 2a](https://www.maine.gov/REVENUE/forms/1040/2015/15_1040me_book_download_jan2016.pdf#page=15) | [Worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2015.pdf#page=13) |
| 2016 | [Line 2a](https://www.maine.gov/REVENUE/forms/1040/2016/16_1040%20sched%202_download.pdf) | [Worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2016.pdf#page=13) |
| 2017 | [Line 2a](https://www.maine.gov/REVENUE/forms/1040/2017/17_1040me_sch2_d_sept18.pdf) | [Worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14) |

[2018–20 Schedule 2](me-round-3.md#nondependent-salt) uses the federal
SALT line directly. No §68 reduction applies then. No year was missing
a worksheet for either requested annual check.

## Implementation

These line numbers refer to the revised `src/20me.for`. The first
table's runnable rows are in [AGI thresholds](../../tests/cases/me-agi-thresholds.csv),
[credit steps](../../tests/cases/me-dependent-credit-steps.csv),
[federal exclusions](../../tests/cases/me-federal-exclusions.csv)
and [Schedule 2](../../tests/cases/me-schedule-2-limit.csv).

1. **AGI and precision.** Lines 542–565 take the part of the $0.001
   dividend increment (`src/taxsim.for:163`) that survived in federal
   dividends `c(4)` out of Maine's copy of `c(2)`. The copies come
   from `src/statax.for:40–41,92`. The 1981 exclusion also uses
   dividends before and after the federal exclusion, so both inputs
   there need the adjustment. No change to federal AGI on the CSV.
   This handles the earlier percentage deductions (105–158), shifted
   exemptions (230), credit and relief thresholds (427, 442, 527,
   740–755, 811–821), the 2025 pension fraction (660–684) and both
   dependent-credit calculations. The property and sales credit
   formulas themselves are unchanged.

   The deduction and exemption fractions (242–244, 696–697, 953–991)
   use the same precision across the threshold. The shared SE
   adjustment cancels before the net amount is used. `mecents` snaps
   to a cent only within four floating-point spacings. This matters
   after subtracting taxable Social Security from AGI, including
   the 2018 $200,000 control. It preserves the actual fractions of
   a cent in the review's $588 business income example.

   In 1989–2015, rounding the entire net amount on each trial can
   turn a $0.01062 increase into $0.02. Switching precision at the
   payroll cap also creates a jump. Lines 142–144, 243, 854–873
   and 929 use the same cent adjustment in both trials. For the
   fixed part of the SE deduction, a local zero-wage call to
   `sstax` supplies the rounding remainder only. Actual AGI and
   earnings still use federal `c(2)` and `c(37)`. The adjustment
   applies to both sides of the dependent calculation. This is a
   numerical convention to preserve the 2006 cent cutoff and the
   fractional effects of federal limits. Separately displayed
   components can differ from the net by a cent. See
   [the five controls](../../tests/cases/me-fractional-income.csv)
   and the [1992](https://www.irs.gov/pub/irs-prior/f1040sse--1992.pdf#page=2),
   [2006](https://www.irs.gov/pub/irs-prior/f1040sse--2006.pdf)
   and [2015](https://www.irs.gov/pub/irs-prior/f1040sse--2015.pdf#page=2)
   Schedules SE. In 2015, $117,576.50 plus $923.50 reaches the
   $118,500 cap. The next cent displaces SE earnings. The rate
   is 7.95% × 1.062 = 8.44%.

2. **Dependent credit.** Lines 332, 714 and 835–853 use a shared
   calculation. For 2018–24 the ceiling applies even with default
   options. The 2025 worksheet retains TAXSIM's existing option
   handling and now sees exactly $150,000 on ID 2. A taxpayer
   claimed by someone else still cannot claim the credit.

3. **Option 49.** Lines 173–181 use federal `c(215)` before the
   2018 cap, where available. Maine no longer subtracts the restored
   state income tax when it was omitted. There is no separate saved
   included-pension line. The federal routines add the two actual
   components (`src/law87.for:306–307`, `src/19la.for:506–507`).
   On Maine's private copy, lines 566–571 repeat the exact omission
   in `src/nlaw.for:50–79` for those components and the relevant
   itemized inputs. This works on both sides of 2022, without
   inferring pension income from the balance of AGI. Both option
   rows now give the legal amounts. No option 49 exception remains
   on the review rows.

4. **Schedule 2 allocation.** Lines 184–199 use the actual pre-limit
   itemization `c(30)` and federal reduction `c(34)`. Remove medical
   expenses `c(20)` and investment interest from the denominator.
   Separate interest in `c(31)` is net of mortgage interest for
   this purpose. The CSV has no field specifically for investment
   interest. As in [me-itemized](../../tests/cases/me-itemized.csv),
   the 2013–17 allocation treats `otheritem` as deductible investment
   interest. A different kind of expense subject to the limit cannot
   be distinguished in this input. The federal calculation of the
   limit itself is unchanged. The 2018–20 nondependent SALT calculation
   stays on the prior path.

The three new functions are registered in `tools/units.tsv`.

## Inherited, not changed

The file and line references identifying causes below are on **main**
at `1c9c611`. Each CSV block runs separately on stdin. Where another
PR supplies a correction, the control uses the original row on a
temporary combination with this revision. No issues were filed.

### 5. Federal personal exemptions

**Draft issue · Apply whole federal personal exemption phase-out steps**

[36 M.R.S. §5126](https://legislature.maine.gov/statutes/36/title36sec5126.html)
incorporates [IRC §151(d)(3)](https://www.law.cornell.edu/uscode/text/26/151).
For 2015 the [line 42 worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=41)
reduces two $4,000 exemptions by 2% for even one dollar over $309,900.
On main, `src/law87.for:761–771` prorates the first step even with
option 88. Maine uses the federal amount at `src/20me.for:296`
(now line 211). The default run gives the same error. The
[2015 joint schedule](https://legislature.maine.gov/doc/951#page=12)
makes the shortfall larger when the schedule is corrected.

```csv
taxsimid,year,state,mstat,page,sage,pwages,idtl,opt1,opt1v
1,2015,20,2,40,40,309901,2,88,1
```

| Field | Main | Before | Now | Should be | Control |
|---|---:|---:|---:|---:|---:|
| Federal and Maine exemptions | 7999.94 | 7999.94 | 7999.94 | 7840 | 7840 |
| Maine taxable | 289301.07 | 289301.06 | 289301.06 | 289461 | 289461 |
| Maine tax | 21717.33 | 21713.36 | 21713.36 | 21726.07 | 21726.07 |

Option 14 set to 2 turns off the federal phase-out. Option 74 removes
4% of one $4,000 exemption, exactly $160. This accounts for the full
$12.71 Maine tax gap.

```csv
taxsimid,year,state,mstat,page,sage,pwages,idtl,opt1,opt1v,opt2,opt2v
1,2015,20,2,40,40,309901,2,14,2,74,.04
```

Check the exact threshold, the next dollar and both sides of a $2,500
step, using $1,250 for separate filers. The [sample cases](me-round-4-samples.md#federal-exemptions)
also use the [2013](https://www.irs.gov/pub/irs-prior/i1040gi--2013.pdf#page=41)
and [2016](https://www.irs.gov/pub/irs-prior/i1040gi--2016.pdf#page=41)
worksheets. I searched the 39 open issues in #400–440 before drafting.
I found no report of this phase-out. #430 and #432 are PRs.

### 6. Federal net investment income tax

**Draft issue · Carry deductible investment interest from CSV through Form 8960**

[IRC §1411(c)](https://www.law.cornell.edu/uscode/text/26/1411)
allows attributable deductions. The [2024](https://www.irs.gov/pub/irs-prior/i8960--2024.pdf#page=14)
and [2025](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=17)
Form 8960 instructions put deductible investment interest on line 9a.
Assume qualified employer pensions, spouses who both itemize and
investment interest equal to taxable interest. Neither return has
net investment income. Federal totals use TAXSIM's assumed state
tax paid and, for ID 1, the [2024 rate worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=76).

```csv
taxsimid,year,state,mstat,page,pensions,intrec,otheritem,mortgage,idtl
1,2024,20,6,66,125000,16000,16000,17000,2
2,2025,20,6,66,115000,20000,20000,0,2
```

| ID and field | Main | Before and now | With #392 | Should be |
|---|---:|---:|---:|---:|
| 1 · Maine tax | 4735.25 | 3609.31 | 3609.31 | 3609.31 |
| 1 · NIIT | 587.58 | 592.44 | 592.44 | 0 |
| 1 · federal tax | 18413.62 | 18688.70 | 18688.70 | 18096.27 |
| 2 · Maine tax | 4679.14 | 4587.64 | 4587.64 | 4587.64 |
| 2 · NIIT | 380 | 380 | 380 | 0 |
| 2 · federal tax, correcting NIIT alone | 19128.01 | 19149.97 | 19149.97 | 18769.97 |

Main `src/19la.for:1484–1491` and `src/law87.for:2071–2089` deduct
attributable state taxes but omit interest. Lower Maine tax reduces
the recognized expense on ID 1. [#392](https://github.com/PolicyEngine/taxsim/pull/392)
at `f53fbb3` changes the calculation for investment interest in
`d(57)`. The CSV routes `otheritem` to `d(66)` at
`src/taxsim.for:177`. No CSV value supplies `d(57)`. The scratch
merge therefore leaves both rows unchanged. Provide an explicit
way to identify qualifying interest and test the same allowed
expense on Schedule A and Form 8960. Generic expenses can have other
meanings. See the [pending tests](../../tests/pending/me/cases/me-niit.csv).

Removing each expense and its matching interest income gives zero
NIIT on both controls. Federal / Maine taxes are 18096.27 / 3609.31
and 15605 / 2784.80 respectively. ID 2 no longer phases out any
pension subtraction.

```csv
taxsimid,year,state,mstat,page,pensions,intrec,otheritem,mortgage,idtl
1,2024,20,6,66,125000,0,0,17000,2
2,2025,20,6,66,115000,0,0,0,2
```

### 7. Taxable state income tax refunds

[§5122(2)(F)](https://legislature.maine.gov/statutes/36/title36sec5122.html)
and [2024 Schedule 1S line 2](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form%201040ME_Sch%201S_ff.pdf#page=1)
remove the federally taxable refund. The CSV has only generic
`nonprop` here (`src/taxsim.for:169`). Main `src/20me.for:753`
keeps it in Maine AGI. The [dependent worksheet](https://www.irs.gov/pub/irs-prior/p501--2024.pdf#page=26)
correction removes main's offsetting $50 excess deduction. No refund
imputed. The comments on IDs 223–228 of `me-standard-deduction`
and their [notes](me-checks.md) now describe Maine-taxable income.

```csv
taxsimid,year,state,mstat,page,pwages,intrec,nonprop,idtl
1,2024,20,8,18,14100,20000,50,2
2,2024,20,8,18,14100,20000,0,2
```

| AGI / deduction / taxable / tax | Result |
|---|---:|
| ID 1 main | 34150 / 14600 / 19550 / 1133.90 |
| ID 1 before and now | 34150 / 14550 / 19600 / 1136.80 |
| ID 1 if refund | 34100 / 14550 / 19550 / 1133.90 |
| ID 2 control, omit the refund | 34100 / 14550 / 19550 / 1133.90 |

### 8. Spouses filing separately

[§5125(2)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
requires a common election when both spouses must file. See the
[2024 instructions](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040me_book_gen_instr.pdf#page=4)
and [schedule](https://legislature.maine.gov/doc/12603#page=10).
Main `src/20me.for:787` compares deductions for one return at a time.
The other spouse's election is unavailable. Both itemize federally.
The revised $14,600 standard amount wins on ID 1 alone.

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,idtl
1,2024,20,6,40,70000,13000,2
2,2024,20,6,40,70000,30000,2
```

| Field | Main | Before and now | Should be, both itemize |
|---|---:|---:|---:|
| ID 1 taxable / tax | 52000 / 3262.43 | 50400 / 3154.63 | 52000 / 3262.63 |
| ID 2 taxable / tax | 35000 / 2114.93 | 35000 / 2115.13 | 35000 / 2115.13 |
| Combined tax | 5377.36 | 5269.76 | 5377.76 |

Remove the second mortgage and hold federal itemization fixed. Both
now choose the Maine standard amount, giving $50,400 taxable and
$3,154.63 tax each. Their lawful combined $6,309.26 is higher than
the original pair's joint cost of itemizing by $931.50.

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,idtl,opt1,opt1v
1,2024,20,6,40,70000,13000,2,51,2
2,2024,20,6,40,70000,0,2,51,2
```

### Earlier property and sales credit findings

[§5219-KK](https://legislature.maine.gov/statutes/36/title36sec5219-KK.html),
[§5213-A](https://legislature.maine.gov/statutes/36/title36sec5213-A.html)
and the [annual forms and credit-income calculation](me-round-3.md#property-credit)
give the references. Main clears home tax in the standard trials at
`src/tcalc.for:39,63`. Maine sees zero at `src/20me.for:502,870`.
Lines 514 and 880 omit loss add-backs. Line 43 reverses 2015's
age ceilings. The [pending rows](../../tests/pending/me/cases/me-property-credit.csv)
name #269. Columns below show **property credit / Maine tax**.
The last column drops property tax only. It tests the property
credit, which should then be zero, independently of sales credit.

```csv
taxsimid,year,state,mstat,page,intrec,nonprop,otherprop,proptax,pwages,stcg,mortgage,idtl,opt1,opt1v
1,2015,20,1,40,19500,0,0,1690,0,0,0,2,0,0
2,2016,20,1,40,18000,-3000,0,1000,0,0,0,2,0,0
3,2016,20,1,40,26000,0,-11000,1760,0,0,0,2,0,0
4,2024,20,1,40,0,0,0,2000,50050,-3000,10900,2,0,0
5,2015,20,1,40,15000,0,0,1500,0,0,0,2,0,0
6,2016,20,1,66,15100,0,0,978,0,0,0,2,0,0
7,2016,20,1,66,15100,0,0,978,0,0,0,2,88,1
8,2016,20,1,66,15100,0,0,978,0,0,0,2,51,1
9,2016,20,1,66,15100,0,0,978,0,0,0,2,51,2
10,2016,20,1,40,18000,0,0,1000,0,-3000,0,2,51,2
11,2016,20,1,40,18000,0,0,1200,0,-8000,0,2,0,0
12,2015,20,1,65,0,0,0,2131,10848,0,24000,2,0,0
```

| ID | Main | Before and now | Should be | With #269 | Drop home tax |
|---:|---:|---:|---:|---:|---:|
| 1 | 0.00 / 0.00 | 0.00 / 260.00 | 260.00 / 0.00 | 260.00 / 0.00 | 0.00 / 260.00 |
| 2 | 0.00 / -100.00 | 0.00 / -100.00 | 0.00 / -100.00 | 50.00 / -150.00 | 0.00 / -100.00 |
| 3 | 0.00 / -100.00 | 0.00 / -100.00 | 100.00 / -100.00 | 430.00 / -530.00 | 0.00 / -100.00 |
| 4 | 0.00 / 1605.31 | 118.00 / 1487.50 | 0.00 / 1605.50 | 118.00 / 1487.50 | 0.00 / 1605.50 |
| 5 | 0.00 / 0.00 | 0.00 / 0.00 | 300.00 / -300.00 | 300.00 / -300.00 | 0.00 / 0.00 |
| 6 | 0.00 / -136.00 | 0.00 / -100.00 | 36.00 / -136.00 | 36.00 / -136.00 | 0.00 / -100.00 |
| 7 | 0.00 / -136.00 | 0.00 / -100.00 | 36.00 / -136.00 | 36.00 / -136.00 | 0.00 / -100.00 |
| 8 | 0.00 / -136.00 | 0.00 / -100.00 | 36.00 / -136.00 | 36.00 / -136.00 | 0.00 / -100.00 |
| 9 | 36.00 / -172.00 | 36.00 / -136.00 | 36.00 / -136.00 | 36.00 / -136.00 | 0.00 / -100.00 |
| 10 | 50.00 / -150.00 | 50.00 / -150.00 | 0.00 / -100.00 | 50.00 / -150.00 | 0.00 / -100.00 |
| 11 | 0.00 / -100.00 | 0.00 / -100.00 | 60.00 / -160.00 | 150.00 / -250.00 | 0.00 / -100.00 |
| 12 | 600.00 / -699.78 | 600.00 / -600.00 | 674.56 / -674.56 | 600.00 / -600.00 | 0.00 / 0.00 |

IDs 1, 4, 6–8 and 12 end farther on net tax.

* ID 1 now owes $260 before credits. Main's excessive standard
  deduction hid the entire missing refund. Both builds miss $300 on ID 5.
* IDs 2 and 3 have the correct total. On ID 3 the model gives $100
  of sales credit instead of property credit. The $11,000 rental
  loss must be added back. The $3,000 of alimony paid on ID 2 is
  added back as well.
* ID 4's new standard amount makes federal itemization attractive
  because of the erroneous $118 credit. Adding back $3,000 makes
  4% of income $2,002, above the $2,000 property tax. Dropping the
  home tax also restores the 6.75% rate, from 10.75%.
* On IDs 6–8 the [2016 repeal](https://lldc.mainelegislature.org/Open/Laws/2015/2015_PL_c267.pdf#page=324)
  of the elderly credit removes main's offsetting $36. The original
  rows with #269 have the right $36 credit and 3% rate. Forced
  itemization on ID 9 already gives both on this revision.
* IDs 10–11 have $18,000 of credit income. On ID 12 a $900 senior
  ceiling allows the full $674.56. The repealed or limited elderly
  credit no longer masks the shortfall. The tested #269 tip
  restores the home tax but still misses the add-backs and 2015
  senior ceiling.

Controls for the last column

```csv
taxsimid,year,state,mstat,page,intrec,nonprop,otherprop,proptax,pwages,stcg,mortgage,idtl,opt1,opt1v
1,2015,20,1,40,19500,0,0,0,0,0,0,2,0,0
2,2016,20,1,40,18000,-3000,0,0,0,0,0,2,0,0
3,2016,20,1,40,26000,0,-11000,0,0,0,0,2,0,0
4,2024,20,1,40,0,0,0,0,50050,-3000,10900,2,0,0
5,2015,20,1,40,15000,0,0,0,0,0,0,2,0,0
6,2016,20,1,66,15100,0,0,0,0,0,0,2,0,0
7,2016,20,1,66,15100,0,0,0,0,0,0,2,88,1
8,2016,20,1,66,15100,0,0,0,0,0,0,2,51,1
9,2016,20,1,66,15100,0,0,0,0,0,0,2,51,2
10,2016,20,1,40,18000,0,0,0,0,-3000,0,2,51,2
11,2016,20,1,40,18000,0,0,0,0,-8000,0,2,0,0
12,2015,20,1,65,0,0,0,0,10848,0,24000,2,0,0
```

### Nondependent SALT in 2018–20

[§5125(3)](https://legislature.maine.gov/statutes/36/title36sec5125.html)
and the [annual Schedule 2 forms](me-round-3.md#nondependent-salt)
retain qualifying property tax. Main `src/20me.for:233–238` subtracts
full income tax after the federal SALT cap has already limited it.
The revised schedule feeds a higher tax back into that subtraction
on IDs 1–2, increasing the error. ID 3 moves closer. Assume the
separate filer's spouse also itemizes.

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,proptax,idtl
1,2019,20,1,40,80000,10000,10000,2
2,2019,20,6,40,80000,15000,5000,2
3,2019,20,6,40,80000,10000,10000,2
```

| ID · v35 / taxable / tax | Main | Before and now | Should be and control |
|---|---:|---:|---:|
| 1–2 | 16156.78 / 59643.22 / 3843.22 | 16149.54 / 59650.46 / 3850.46 | 20000 / 55800 / 3575.15 |
| 3 | 10771.75 / 65028.25 / 4228.25 | 10867.15 / 63600 / 4132.85 | 20000 / 55800 / 3575.15 |

Hold the federal itemized election fixed and raise the federal cap
so Maine can subtract exactly what Schedule A included.

```csv
taxsimid,year,state,mstat,page,pwages,mortgage,proptax,idtl,opt1,opt1v,opt2,opt2v
1,2019,20,1,40,80000,10000,10000,2,51,2,8,1000000
2,2019,20,6,40,80000,15000,5000,2,51,2,8,1000000
3,2019,20,6,40,80000,10000,10000,2,51,2,8,1000000
```

### Federal loss and elderly credit dependencies

```csv
taxsimid,year,state,mstat,page,pwages,intrec,pbusinc,ltcg,idtl
1,2021,20,8,19,10000,22000,-2000,0,2
2,2012,20,1,66,0,0,0,13500,2
```

| ID and field | Main | Before and now | Should be | Same row with federal fix |
|---|---:|---:|---:|---:|
| 1 · federal AGI / v34 / tax | 32000 / 10350 / 1255.70 | 32000 / 8350 / 1383 | 30000 / 8350 / 1255.70 | #384 · 30000 / 8350 / 1255.70 |
| 2 · staxbc / tax / srate | 0 / −60 / 1.5 | 65 / 5 / 3.5 | 65 / 65 / 2 | #395 · 65 / 65 / 2 |

**Issue body for #353 / #189 · Use the federal business loss threshold
on dependent returns**

[IRC §461(l)](https://www.law.cornell.edu/uscode/text/26/461) and
[2021 Form 461](https://www.irs.gov/pub/irs-prior/i461--2021.pdf)
allow the $2,000 loss on ID 1. Main `src/law87.for:278` multiplies
the limit by zero on a dependent's return. Its $2,000 excess Maine
deduction masks this. Test federal AGI of $30,000 and $1,255.70 of
Maine tax. A scratch combination with #384 (`e96914a`, fixes issue
#353) passes. It also matches the [four expected amounts](../../tests/pending/me/expected/me-pension-losses.csv)
on all [24 pending rows](../../tests/pending/me/cases/me-pension-losses.csv).
The correction removes $3,000 from AGI and $174 from Maine tax on
each, including the IDs where the tax now ends farther from law.

| Pending IDs | Main tax | Now | Should be and #384 |
|---|---:|---:|---:|
| 3–4, 11–12, 17–18, 25–26 | 516.20 | 516.20 | 342.20 |
| 5–6, 13–14, 19–20, 27–28 | 516.20 | 417.60 | 243.60 |
| 7–8, 21–22 | 84.10 | 748.20 | 574.20 |
| 9–10, 23–24 | 748.20 | 649.60 | 475.60 |

**Issue body for #380 · Save the allowed Schedule R credit**

[§5219-A, PL 1999 c.521 B §7](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
uses the allowed credit. [2012 Schedule R lines 20–22](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2)
limit it to zero on ID 2. Main `src/law87.for:1542–1552,1798–1802`
retains the tentative amount and `src/20me.for:425` uses that amount.
Maine tax improves but the rate moves farther away. Retain the
allowed amount separately and check for $65 and 2%. The same row
with #395 (`1b9be24`) gives both.

The [1987 age and 2018 mixed-age controls](me-round-3.md#age-homestead-and-allocation)
also reproduced. Both main and this build give a $1,000 instead of
$2,000 age-inclusive exemption on the 1987 row. Both give $2,000
Maine AGI on the 2018 row, versus $5,000 if the older spouse received
both the pension and all Social Security. The CSV does not distinguish
the recipients. The linked section has the inputs and annual sources.

## Seeded comparisons

The [annual table and all affected inputs](me-round-4-samples.md)
use the original [287 generator](me-comparison.md#reproducing-the-sample)
and [346 variant](me-round-2.md#random-comparisons). Each number is a
count of **returns**, compared numerically against main. The before
runs reproduced the review. All 2,500 non-Maine controls were identical.
Federal AGI and payroll tax never changed.

| Seed | Build | Any field | Maine tax | Higher | Lower | Maine rate | Any federal | Federal tax |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 287 | Before | 15769 | 13872 | 12022 | 1850 | 4078 | 7160 | 6463 |
| 287 | Now | 15866 | 13890 | 12030 | 1860 | 4091 | 7187 | 6467 |
| 346 | Before | 12921 | 10973 | 9292 | 1681 | 3206 | 6535 | 5966 |
| 346 | Now | 12978 | 10984 | 9296 | 1688 | 3152 | 6549 | 5972 |

| Measure | Seed 287 | Seed 346 |
|---|---:|---:|
| Total / Maine | 27000 / 24500 | 20000 / 20000 |
| Only standard deduction changed vs main | 1446 | 1477 |
| Largest absolute Maine change vs main (ID) | 3626.16 (24447) | 3807.21 (8820) |
| Maine / federal tax changed vs reviewed build | 122 / 14 | 91 / 14 |
| Largest absolute Maine change vs reviewed build (ID) | 7.27 (23883) | 38.06 (11218) |
| Nonconvergence warnings, main / now | 17 / 1 | 10 / 1 |

Option 91 set to 1 stops state income tax feedback. The remaining
federal differences reflect changes to the combined deduction choice.
The cells give any federal field / federal tax, compared to main with
the same options.

| Feedback | Option 51 | Seed 287 | Seed 346 |
|---|---|---:|---:|
| On | Default | 7187 / 6467 | 6549 / 5972 |
| Off | Default | 78 / 20 | 90 / 25 |
| Off | 1 standard | 0 / 0 | 0 / 0 |
| Off | 2 itemized | 0 / 0 | 0 / 0 |
| Off | 3 federal election | 0 / 0 | 0 / 0 |

### Checks against annual amounts

I used the [printed schedules](me-rates.md), [standard amounts](me-deductions.md)
and [deduction and exemption worksheets](me-round-3.md#annual-worksheets).
A diagnostic copy printed nine decimals to distinguish a real
schedule difference from rounding the CSV components. I recalculated
tax from taxable income plus any minimum tax, checked the bracket to
0.005 percentage point and compared the cents to the normal build.
These checks passed.

| Check | Seed 287 | Seed 346 |
|---|---:|---:|
| 1989–2025 schedule and bracket | 18500 | 15080 |
| Standard amounts without a dependent earnings test | 15100 | 12307 |
| 1997–2012 nondependents at or below $2,000, no minimum tax, no positive tax | 1078 | 1038 |
| 2016–25 deduction phase-out and taxable income | 5000 | 4050 |
| 2018–25 exemption after phase-out | 4000 | 3240 |
| 2018–24 dependent credit steps | 3500 | 2835 |
| Itemization and cap for 2018–20 dependents and all 2021–25 filers selecting federal itemization | 703 | 766 |

These are checks of the named lines, conditional on the other modeled
inputs and selected trial. They do not establish the legal liability
of every generated household. The comparison includes 1977–88, for
which I did not independently validate the old rate tables. Their
formulas stay as on main. Removing the dividend increment changed
nine and eight pre-1989 taxes by one cent against the reviewed build.
No new historical rates or snapshots rely on those comparisons.

### Farther from a checked amount

| Class | Seed 287 | Seed 346 |
|---|---:|---:|
| Property credit, net tax | 17 | 13 |
| Nondependent SALT, net tax | 8 | 12 |
| Federal exemption steps, Maine net tax | 9 | 4 |
| **Total Maine net tax** | **34** | **29** |
| Additional property credit only | 1 | 0 |
| Additional SALT deduction only | 15 | 27 |
| Conditional federal NIIT increases with generic other expenses | 0 | 7 |
| Unexplained among the checked amounts | 0 | 0 |

The [appendix](me-round-4-samples.md#returns-farther-from-a-checked-amount)
lists every ID, original input, main / now / reference amounts,
main source lines, control inputs and results. The property check
covers 2,022 / 1,620 returns and the nondependent SALT check covers
257 / 289 selected itemizers. I isolated each effect with the other
lines fixed. Property uses the displayed credit difference, as in
round 3. Two more rows enter that group by a cent, 287 ID 23020
and 346 ID 15870. Both have capital losses omitted from credit income.
The additional credit-only case is 287 ID 24406. The federal exemption
check found 39 / 17 different partial exemptions in 2013–17, of which
9 / 4 have larger tax errors after the Maine schedule correction.
The conditional NIIT comparison concerns the expense line only.
None of the seven CSVs identifies the nature of `otheritem`.

## Tests and snapshots

There are 6,002 rows in 246 regular case files, 32 new rows this
round and 371 more than main's 5,631. The earlier 44 promotions from
pending remain in the regular suite. I inspected the differences
before using `--update`. The only changed snapshots against the
reviewed commit were the five additions and four updates below.

| New case and matching expected CSV | IDs | Checks |
|---|---|---|
| [me-agi-thresholds](../../tests/cases/me-agi-thresholds.csv) | 1–2, 3–4 | Both 2025 pension increments and both 2018 wage levels. ID 3 stays below the threshold on the next cent. ID 4 starts $0.000877 below it, so its own next cent crosses it and gives 0.16%. |
| [me-dependent-credit-steps](../../tests/cases/me-dependent-credit-steps.csv) | 1–2, 3–8, 9–10, 11 | Review rows, 2019–24 alternating whole and just-over steps, 2025 $500 and one cent more, then 2018 subtraction at the exact threshold. IDs 1–2 also returned 292.50 and 305 under option 30. |
| [me-federal-exclusions](../../tests/cases/me-federal-exclusions.csv) | 1, 2–3, 4 | 2012 omitted tax, both 2025 pension rows, [2021](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_1S_dwnldff.pdf#page=2) older routine with $60,000 Maine AGI. |
| [me-fractional-income](../../tests/cases/me-fractional-income.csv) | 1, 2, 3, 4–5 | 1992 SE cap at 10.50%, 2002 half-cent tax $161.15, 2006 default $937 and 8.50%, 2015 on both sides of the wage cap. |
| [me-schedule-2-limit](../../tests/cases/me-schedule-2-limit.csv) | 1, 2–5, 6–8 | Review row and every other 2013–17 worksheet retain $12,550. The 2015 mixed cases allocate 0.7096, 0.7187 and 0.9185 of $1,500 to tax. IDs 7–8 omit interest and mortgage respectively. |

| Existing CSV | IDs | Every changed field, before → now |
|---|---|---|
| me-pension-under-55 | 1, 2 | `sctc`, `v40` 129.98 → 127.50 and `siitax` 14197.98 → 14200.46. At $222,669.43 there are 23 started steps. Added a case comment. |
| me-standard-deduction | 224, 227, 228 | `v32` 21908.71 → 21908.70 after removing $0.001 before display. |
| me-standard-deduction | 225, 226 | `v32` 21908.74 → 21908.73 for the same reason with the 2011–12 SE calculation. Comment clarified for 223–228. ID 223 output is unchanged. |
| numlt-age-route and numlt-count-route | 202505, 202506, 202512, 202513, 202516, 202517, 202518 in each | Only `srate` 11.79 → 11.80. Removing the dividend increment changes the last bits of the one-cent tax difference at 11.795%. |
| numlt-age-route and numlt-count-route | 202592, 202594 in each | Only `srate` 13.07 → 13.06. Same subtraction effect at 13.065% (diagnostic value 13.064999998%). |

The [pending directory](../../tests/pending/me/README.md) adds
`me-property-credit` 1–12 for #269, `me-niit` 1–2 for #392 and
`me-federal-controls` 1–2 for #384 and #395. The comment on the 24
existing loss cases now identifies #384. No expected amounts for those
24 changed. All pending comparisons use only the named output columns.

### Description checks for the PR owner

I compared saved rows by file, ID, year and state against main.
**Six / two / fourteen is correct at the reviewed commit.** It is
no longer the breakdown after this round.

| Group among the original 22 | Count | IDs and finding |
|---|---:|---|
| Schedule tax changed | 6 | me-dependent-credit-2025 3–5, me-dependent-credit-count 5, me-pension-under-55 3–4. All six still change `staxbc` and `siitax`. |
| Only taxable income changed | 2 | me-pension-under-55 1–2. `v36` 210753.99 → 210743.08 with `staxbc` unchanged at 14327.96. This round they also change credit and net tax. |
| Only marginal rate changed | 14 | Seven IDs per numlt file at the 11.795% tie above. All fourteen now match main. |

The [2024 worksheet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040me_book_gen_instr.pdf#page=4)
and [printed schedule](https://legislature.maine.gov/doc/12603#page=10)
explain the two unchanged schedule taxes. Four **different** rows
now move on rate alone at 13.065%. The five other earlier changes
still stand. `salt-rebates` 15–16 change Maine tax by −$0.35 and
federal tax by +$0.08, 17–18 change only `v34`, and
`me-pension-controls` 3 changes deduction, taxable income and rates
with tax unchanged. In total, 17 rows already on main differ now,
down from 27. Main's `me-dependent-pension.stderr` warning is still absent.

The [low-income credit](me-round-2.md#low-income-credit) can produce
zero, an intermediate rate or the 999% ceiling. The ceiling applies
only if the net increase reaches that size. The 2009 head controls
remain at 0% and `me-low-income` 3–4 reach 999%. The review's 2012
example has an eligible pension and a remaining elderly credit under
[§5219-A](https://lldc.mainelegislature.org/Open/Laws/1999/1999_PL_c521.pdf#page=6)
and [Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--2012.pdf#page=2).

```csv
taxsimid,year,state,mstat,page,intrec,pensions,idtl
1,2012,20,1,66,12250,2586,2
2,2012,20,1,66,12250.01,2586,2
```

| Field | Main | Before and now | Law |
|---|---:|---:|---:|
| Tax, IDs 1 / 2 | −39.96 / −39.96 | 0 / 0.04 | 0 / 0.04 |
| ID 1 rate | 1.50% | 403.63% | 403.50% unrounded |

The diagnostic increase is $0.040363412. The federal Schedule R
calculation still uses the federal dividend increment and a
single-precision 15% coefficient (`src/law87.for:1552`). The federal
credit limit does not bind. #395 also prints 403.63%.

## Verification

* `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh` printed
  `built build/taxsim`.
* `python3 tests/run.py` ended with `Output matches tests/expected.`
  Its separate external comparison reported
  `TOTAL: 376/460 rows agree with PolicyEngine, 84 disagree, 5542 unscored`.
* `python3 tests/test_split.py` printed `Ran 15 tests in 4.707s` and
  `OK`. `python3 tests/test_exchange.py` printed
  `Ran 4 tests in 2.502s` and `OK`.
* With the same compiler and deployment target,
  `FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh`
  ended with `No test case depends on an unset local variable.`
  Both runs warned about nonconvergence on the same seven non-Maine
  records in states 11 and 37.
* `FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds`
  printed `built build/bounds`. `python3 tests/run.py build/bounds`
  ended with `Output matches tests/expected.` The same compiler and
  deployment target applied.
* For comparisons I added `-finit-local-zero` to the static flags.
  Main used a temporary detached worktree of a private clone under
  `build/tmp`. The four combinations used temporary merge trees plus
  the uncommitted Maine changes. No federal source in this checkout
  changed. New fixed-form lines fit in 72 columns. `git diff --check`
  passed.
* A merge survey checked all 69 open branches against HEAD and
  main. Ten branches conflicted with HEAD, nine already conflicted
  with main. Only #263 newly conflicts as a PR. #241 adds one Maine block. #275 has the same block on both.
  #384 (issue #353), #395, #269 and #392 merged cleanly in the survey.
