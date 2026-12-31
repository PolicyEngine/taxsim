# Ohio and Pennsylvania, second draw

Seed 20270215. Fix 500 synthetic full-year residents per state per year,
2021–25. Independently shuffle 333 separate returns, 625 net share or
business losses, 625 pairs of income sources and 1,667 large itemized
expense bundles. Assign disjoint groups of 500 below $15,000 in wages
and 500 above $250,000. Ages run from 18 to 90. Up to six dependents
include children through 24 (newborns coded 0.5) and parents 60 or older.
Use only option 88 set to 1 and idtl=2.

## One new discrepancy

Pennsylvania Schedule SP loses qualifying adult children. In
[patax, lines 24–36](../src/39pa.for#L24) explicit ages must be below
19. Lines 109–110 and 145 then give $9,500 per counted child. The
[2021 PA-40 instructions](https://github.com/PolicyEngine/taxsim/blob/830015173fed10653ceb155c520e713f625122fd/PA/2021/2021_pa-40in.txt#L2482)
on pp.38–39 and [Schedule SP](https://github.com/PolicyEngine/taxsim/blob/830015173fed10653ceb155c520e713f625122fd/PA/2023/2023_pa-40sp.txt#L299)
pp.3–4, II line 2 and IV lines 15–16, count a claimant's federally
dependent children, explicitly including a qualifying 30-year-old.
For the stated family relationships TAXSIM charges too much in nine
cases, one in 2021, two in 2022, one in 2023, four in 2024 and one in
2025. The largest difference is $1,247.49. On joint return 990,
PA-40 line 12 is $40,635 × 3.07% = $1,247.4945, or $1,247.
Table 2 allows $51,000 for four children, so all tax is forgiven
and the correct balance is $0. TAXSIM counts two, starts the phaseout
at $32,000 and charges $1,247.49.

```csv
taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,age4,age5,age6,pwages,swages,psemp,intrec,dividends,ltcg,stcg,pensions,gssi,ui,rentpaid,proptax,mortgage,charcash,childcare,opt1,opt1v,idtl
990,2021,39,2,49,54,4,13,14,19,23,0,0,40635,0,0,0,0,0,0,0,0,0,13081,0,0,625,0,88,1,2
```

The other IDs are 1565, 1591, 2962, 3629, 3676, 3771, 3835 and
4948. On 4948 the lost forgiveness is $711 at whole dollars.
The separate, unverified 2025 working credit changes the comparison
balance from $0 to −$433. TAXSIM gives $278.49.

## Within $5 of siitax plus srebate

Each state-year has 500 rows. The first pass uses the first draw's
corrected calculator extended to six ages. The corrected pass excludes
parents from PA Schedule SP. Owners changes the pension allocation.
Aligned also substitutes the two unverified 2025 rules. The last two
columns measure sensitivity to assumptions.

| Year | State | First | Corrected | Owners | Aligned |
|---|---|---:|---:|---:|---:|
| 2021 | OH | 489 | 489 | 500 | 500 |
| 2021 | PA | 495 | 497 | 498 | 498 |
| 2022 | OH | 492 | 492 | 500 | 500 |
| 2022 | PA | 493 | 495 | 496 | 496 |
| 2023 | OH | 483 | 483 | 500 | 500 |
| 2023 | PA | 496 | 497 | 498 | 498 |
| 2024 | OH | 480 | 480 | 500 | 500 |
| 2024 | PA | 488 | 494 | 495 | 495 |
| 2025 | OH | 89 | 89 | 89 | 500 |
| 2025 | PA | 438 | 438 | 440 | 498 |
| Total | Both | 4,443 | 4,454 | 4,516 | 4,985 |

All 557 rows outside tolerance in any pass appear in differences.csv.
Positive residuals mean higher TAXSIM tax. The final model_sp column
also imposes the age cap and one-filer allowance for separate returns
to check attribution. The largest remaining absolute residual in the
file is $0.86. No row had a nonzero srebate.

The calculator wrongly counted parents on 11 returns. For example,
623 has a child aged 13 and a parent aged 70. Schedule SP Table 1
gives $16,000 for one child, versus $25,500 for two. At $20,974 the
correct forgiveness is zero and tax is $644, against TAXSIM's $643.90.

### Known differences

| Factor | Count | Largest absolute difference |
|---|---:|---:|
| OH joint pension | 72 | $650.11 |
| PA pension | 6 | $804.94 |
| PA separate spouse | 6 | $885.47 |

Pension maxima compare corrected tax with TAXSIM on single-factor
rows, including rounding. The Ohio credit itself tops out at $650.
Sixteen Ohio pension cases also have the 2025 rate difference.

### Unverified 2025 provisions

* OH line 8a affects 411 rows. The largest change from owners to
  aligned is $1,626. On 4001, $80,862 less $3,800 exemptions and
  $7,491 business profit leaves $69,571. The 2024 schedule gives
  $360.69 + 2.75% × ($69,571 − $26,050), rounded to $1,558.
  Less $50 gives $1,508. The diagnostic gives $1,489.
* PA working credit affects 59 rows, up to $805 at whole dollars.
  On 4501, $7,616 yields $234 tax and 50% forgiveness, leaving $117.
  Subtracting 10% of $526 rounded to $53 leaves $64.

## What the input cannot tell

* Kinship, study, support and custody. Assume all dependents qualify
  federally, with no income, competing claims or other support issues.
  Ages through 24 are children, including students and qualifying
  relatives. Ages 60 and above are parents.
* Pension owner, basis and retirement conditions. Assume a qualified
  primary pension. Owners splits it equally when both are at least 55
  and treats the share below age 60 as taxable in PA.
* The other separate filer's income and separation circumstances.
  Assume married treatment with zero other income.
* State wage adjustments, business classification and care eligibility.
  Assume federal wages, primary Schedule C, ordinary portfolio shares,
  primary unemployment and qualifying current-year care expenses.

## What the supplied texts lack

* Ohio's 2025 line 8a rates. The comparison carries 2024 forward.
* Pennsylvania's 2025 working credit. The comparison omits it.
* Earlier PA Schedule DC forms. The percentages follow
  [the repository summary](../doc/state-medical-rules.md#L35).

## Reproduction

Adapted from sample2125ohpa at 437b10cbf33559eb59590bd218408c8fb4d3e4e6.
The forms tree is 830015173fed10653ceb155c520e713f625122fd.
This checks state calculations conditional on federal AGI, taxable
Social Security, care credit and EIC (v10, v12, v24, v25). Federal
2441 line 9a is reconstructed for the later care credits. Large expense
bundles describe inputs. TAXSIM reported positive v17 on 1,473 of
those 1,667 rows and 42 others. Frequencies describe this draw only.

From the repository root with Python 3.12 and gfortran, run in order

```sh
tools/build.sh
python3 draw2ohpa/check.py | cmp - draw2ohpa/returns.csv
python3 draw2ohpa/check.py draw2ohpa/returns.csv | cmp - draw2ohpa/differences.csv
```
