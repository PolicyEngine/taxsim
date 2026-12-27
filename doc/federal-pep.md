# Personal exemption phase-out under option 88

For [issue 448](https://github.com/PolicyEngine/taxsim/issues/448),
[`law87`](../src/law87.for) applies [IRC §151(d)(3)](https://www.govinfo.gov/content/pkg/USCODE-2011-title26/html/USCODE-2011-title26-subtitleA-chap1-subchapB-partV-sec151.htm)
to AGI without the synthetic dividend. Each started $2,500 of excess
($1,250 for separate returns) costs 2% of exemptions, up to 50 steps.
Step 49 ends at exactly $122,500 of excess ($61,250 separate).
The [1991 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=24)
and [1997 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1997.pdf#page=19)
give the early thresholds. Qualifying surviving spouses use the joint threshold.

The federal exemption surtax (`v20`) applies only in 1988–90.
[Public Law 101-508, §11101(b) and (e)](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=405)
repealed it after 1990. [Section 11104](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=408)
introduced the phase-out instead. In [row 2](../tests/cases/fed-exemption-surtax-1991-96.csv),
26 steps reduce the 1991 joint exemptions from $4,300 to $2,064.
[Schedule Y-1](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=37)
gives $57,358.66 on $207,236 of taxable income.

* Line 42 worksheet, lines 6–10, divides the loss by 1.5 in
  [2006](https://www.irs.gov/pub/irs-prior/i1040--2006.pdf#page=36) and
  [2007](https://www.irs.gov/pub/irs-prior/i1040--2007.pdf#page=33), and by 3 in
  [2008](https://www.irs.gov/pub/irs-prior/i1040--2008.pdf#page=36) and
  [2009](https://www.irs.gov/pub/irs-prior/i1040--2009.pdf#page=37).
  Starting at step 50, line 6 instead allows $1,100, $1,133, $2,333 and
  $2,433 per exemption respectively. The 2009 separate threshold is $125,100.
* Line 42 allows full exemptions in
  [2010](https://www.irs.gov/pub/irs-prior/f1040--2010.pdf#page=2),
  [2011](https://www.irs.gov/pub/irs-prior/f1040--2011.pdf#page=2) and
  [2012](https://www.irs.gov/pub/irs-prior/f1040--2012.pdf#page=2).
  [ATRA §101(b)(2)(B) and (3)](https://www.govinfo.gov/content/pkg/PLAW-112publ240/pdf/PLAW-112publ240.pdf#page=5)
  restored the full phase-out in 2013. See also the
  [2016 worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2016.pdf#page=41).

In [case 4](../tests/cases/fed-pep-option88-steps.csv), $309,901 of joint
wages exceeds the [2015 threshold](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=41)
by $1. Both federal and Maine exemptions fall by $160 to $7,840. After the
$12,600 standard deduction, [Maine schedule 3](https://www.maine.gov/REVENUE/forms/1040/2015/1040_rate_sched_2015.pdf#page=1)
gives $2,041 + 7.95% × ($289,461 − $41,850) = **$21,726.07**.
[Maine](../src/20me.for#L233) takes the federal amount from `c(83)`.
[New York](../src/33ny.for#L951) uses the dependent count.

## Existing snapshots changed from d999cb9

All 54 rows use option 88. The table gives the annual IRS worksheet,
CSV name under `tests/expected`, record IDs and resulting exemptions (`v14`).

| Worksheet | CSV and taxsimid | Steps | Exemptions |
| --- | --- | ---: | ---: |
| [1992](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=23) | ca-offset-ties 16 | 30 | $1,840 |
| 1992 | ca-survivor-worksheet 2 | 20 | $2,760 |
| [1994](https://www.irs.gov/pub/irs-prior/i1040--1994.pdf#page=24) | ca-offset-ties 18 | 29 | $2,058 |
| 1994 | ca-survivor-worksheet 16, 18 | 19 | $3,038 |
| [1999](https://www.irs.gov/pub/irs-prior/i1040--1999.pdf#page=31) | dividend-amt-first-dollar 111–115 | 5 | $14,850 |
| [2003](https://www.irs.gov/pub/irs-prior/i1040--2003.pdf#page=35) | state-property-credits-nj 13192–13194 | 25 | $1,525 |
| 2009 | ny-itemized-adj-rounding 41, 43 | 50 | $2,433 and $4,866 |
| 2009 | state-property-credits-nj 14009–14011, 14021–14023, 14033–14035 | 34 | $2,822.67 |
| 2009 | state-property-credits-nj 14081–14083, 14093–14095, 14105–14107, 14183–14185 | 50 | $2,433 |
| 2009 | state-property-credits-nj 14117–14119, 14129–14131, 14141–14143 | 17 | $6,472.67 |
| 2009 | state-property-credits-nj 14151–14153 | 14 | $3,309.33 |
| [2013](https://www.irs.gov/pub/irs-prior/i1040gi--2013.pdf#page=41) | va-worksheet-rounding 2, 6 | 10 | $3,120 |
| 2015 | me-schedule-2-feedback 11 | 20 | $2,400 |
| [2017](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=41) | mn-itemized-addback 7 | 16 | $2,754 |
| 2017 | va-itemizer-ties 1051, 1052 | 1 | $3,969 |

Maine ID 11 changes only `srate`. Raising AGI from $308,250 to $308,250.01
starts step 21, reducing the exemption to $2,320. The measured rate hits
TAXSIM's 999% cap. The existing convergence warning remains unchanged.

## Verification

The [110 regression cases](../tests/cases/fed-pep-option88-steps.csv)
and [expected results](../tests/expected/fed-pep-option88-steps.csv) cover
1991–2017. All 54 changed rows matched the original build with independently
calculated worksheet amounts substituted, including the marginal probes.
An additional 48,960 checks covered each step boundary across five filing
statuses with and without option 49 set to 12. All 3,240 smooth-mode
comparisons were byte-identical to the original output, including 240 in
2001–02.

The build, 72-column check, 28,583 snapshot rows, 64 unit tests, 722 table
lookups, 221 NIIT checks and initialization and row-order checks passed.
Both the standard and bounds-checked builds completed all 28,583 individual
returns without failures.
