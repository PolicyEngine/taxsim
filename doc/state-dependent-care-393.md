# State dependent and care credits · issue 393

The first eight [age cases](../tests/cases/state-dependent-care-393.csv) reproduce [the issue](https://github.com/PolicyEngine/taxsim/issues/393) with default options. [Count cases](../tests/cases/state-dependent-care-393-counts.csv) use a separate header because TAXSIM accepts ages or aggregate counts per batch. The baseline is `d9bc1db`.

| ID | State | Output | Baseline | Verified result |
|---:|---|---|---:|---:|
| 102 | KY | `siitax` | $0 | $235.68 (opt 88=1; $221.19 default `tablki`) |
| 104 | DC | `siitax` | $1,142.20 | $1,117.20 |
| 107 | RI | `srebate` | $0 | $250 |
| 108 | NM | `siitax` | −$1,117 | $0 |
| 109 | HI | `siitax` | −$221.60 | $78.40 |
| 110 | MA | `siitax` | $2,280 | $2,280 |
| 111 | MD | `sctc` | $500 | $500 |
| 115 | NE | `siitax` | −$340 | −$690 |

## Kentucky · 102

[KRS 141.066(1)–(3)](https://apps.legislature.ky.gov/law/Statutes/statute.aspx?id=49188) replaced the income-only credit in 2005. Family size includes the filer(s) and IRC §152(c) qualifying children, capped at four. The same size determines the 2019–20 income gap credit. [IRC §152(c)(3)(A) and the 2008 amendment notes](https://uscode.house.gov/us/usc/t26/s152/) date the younger-child test to federal tax year 2009. [IRS Publication 501, p. 12](https://www.irs.gov/pub/irs-prior/p501--2009.pdf#page=12) allows a child younger than either joint filer.

Kentucky's adoption dates under KRS 141.010 determine the first affected calendar year.

| Kentucky years | Federal Code as of December 31 | Relative age |
|---|---|---|
| [2005–06, ch. 168 §§3, 9, 165](https://apps.legislature.ky.gov/law/acts/05RS/documents/0168.pdf) | 2004 | No |
| [2007–13, ch. 52 §§2–3](https://apps.legislature.ky.gov/law/acts/07RS/documents/0052.pdf) | 2006, including in 2009–13 | No |
| [2014–16, ch. 102 §§2, 40](https://apps.legislature.ky.gov/law/acts/14RS/documents/0102.pdf) and [2017, ch. 138 §§3, 12](https://apps.legislature.ky.gov/law/acts/16RS/documents/0138.pdf#page=4) | 2013 and 2015 respectively | Yes |
| [2018 and 2019–21, ch. 31 §1](https://apps.legislature.ky.gov/law/acts/21RS/documents/0031.pdf#page=3) | 2017 and 2018 respectively | Yes |
| [2022](https://apps.legislature.ky.gov/law/acts/22RS/documents/0212.pdf#page=62), [2023](https://apps.legislature.ky.gov/law/acts/23RS/documents/0092.pdf#page=33), [2024](https://apps.legislature.ky.gov/law/acts/24RS/documents/0166.pdf#page=24), [2025](https://apps.legislature.ky.gov/law/acts/25RS/documents/0098.pdf#page=56) | Previous year | Yes |

Both Kentucky routines use `kyfsize`. The federal EIC count `d(225)` stops at 18, and `numlt(24,d)` still counts children whose federal ages were raised to 19. Using the original ages preserves the estimate that ages 19–23 are students. TAXSIM lacks student and disability flags. It skips the relative-age test when either required filer age is missing and keeps the previous estimate with counts alone.

For 102, family size one at $18,000 gives a [60% credit](https://revenue.ky.gov/Documents/FSTC%20Table_TY2025.pdf#page=1) under Option 88 (`extnd(88) == 1`, ID 1853). With [Form 740 lines 10–12](https://revenue.ky.gov/Forms/740%20%282025%29.pdf#page=1), ($18,000 − $3,270) × 4% × 40% = $235.68.

In default mode (`extnd(88) == 0`, ID 102), `kytax22` preserves TAXSIM's `tablki` interpolation ($221.19 for family size one, matching `kytax77` and avoiding default-mode 999% marginal-rate spikes at table edges; see `#492`). Under Option 88 (`extnd(88) == 1`), both `kytax77` and `kytax22` use the inclusive published statutory bands for every family size.

## District of Columbia · 104

[D.C. Code § 47-1806.15(b)](https://code.dccouncil.gov/us/dc/council/code/sections/47-1806.15) limits the refundable credit to the smaller of eligible expenses and the per-child cap times eligible children. The cap started at $1,000 in 2018 and 2019. Annual indexing began in 2020, rounding down to $5 multiples. The links below point to line 11 of each OTR Schedule ELC.

| Tax year | Maximum per eligible child |
| --- | ---: |
| [2018](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2018%20Package%20X%20Individual_02142019_Web.pdf#page=59) | $1,000 |
| [2019](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2019%20Schedule%20ELC.pdf#page=1) | $1,000 |
| [2020](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2020_Schedule_ELC.pdf#page=1) | $1,010 |
| [2021](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/52926_D-40_12.21.21_Final_Rev011122.pdf#page=67) | $1,020 |
| [2022](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2022_Sch_ELC.pdf#page=1) | $1,045 |
| [2023](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2023_SCH_ELC_0002_01224.pdf#page=1) | $1,115 |
| [2024](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2024_Schedule%20_ELC_0002_121824.pdf#page=1) | $1,160 |
| [2025](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2025_Schedule_ELC_0002_021226.pdf#page=1) | $1,200 |

Only the 2022 entry needed correction in `dctax77`. The $25 increase reduces ID 104's tax to $1,117.20. The separate `dctax24` table already matched the 2024 and 2025 forms.

## Rhode Island · 107

[R.I. Gen. Laws §44-30-103(a)–(b)](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-VI/44-30-103.htm) bases the one-time rebate on 2021 federal AGI. The limit is $100,000 for single, head of household, married filing separately and qualifying widow(er), or $200,000 for joint returns. Equality qualifies. Each claimed child through age 18 earns $250, up to three children.

Both `ritax77` and `ritax22` now compare `cleanfagi` before state subtractions with the limit plus 64 floating-point spacings, well below one cent. Only joint returns have `d(7)=2`. TAXSIM converts single filers with dependents to head of household. Option 27 selects the eligibility year (1), payment year (0, default) or neither (2). Each calculation uses the supplied household and income.

## New Mexico · 108

The [2025 PIT-RC instructions, pp. 2, 8 and 10](https://realfile.tax.newmexico.gov/2025pit-rc-ins.pdf#page=8)
exclude filers eligible to be claimed by someone else, even if unclaimed.

* **Day care, 1981–2025.** [NMSA §7-2-18.1(B)](https://www.nmlegis.gov/Sessions/15%20Regular/final/SB0299.pdf#page=3)
  applies in both routines. The shared `nmcare` returns zero for `d(105)>0`
  before choosing between ages and aggregate counts. The
  [state's legislative history, p. 80](https://www.nmlegis.gov/handouts/RSTP%20121525%20Item%202%20B%20Tax%20Expenditure%20Report.pdf#page=80)
  traces the credit to 1981 ch. 170 §1. For early years, the
  [New Mexico Compilation Commission’s annotated statute and history, pp. 503–504](https://archive.org/details/newmexicostatute03unse/page/503/mode/1up)
  place the 1990 and 1995 changes in A and E. The
  [1999 reenactment, §4](https://www.nmlegis.gov/Sessions/99%20Regular/FinalVersions/HB0349.html)
  and 2015 amendment retain the restriction in B.
* **Child income tax credit, 2023–25.** [2022 HB 163 §5](https://www.nmlegis.gov/sessions/22%20Regular/final/HB0163.PDF#page=14)
  and [2023 HB 547 §9](https://www.nmlegis.gov/Sessions/23%20Regular/final/HB0547.pdf#page=27)
  retain the same filer test in §7-2-18.34(A). Both credit blocks require
  `d(105)=0`. Only `nmtax22` runs in these years. See the [TRD forms archive](https://www.tax.newmexico.gov/forms-publications/) and PIT-RC line 25 in
  [2023](https://klvg4oyd4j.execute-api.us-west-2.amazonaws.com/prod/PublicFiles/34821a9573ca43e7b06dfad20f5183fd/ff8d336c-1b2c-4809-81e9-38a4afafa9ec/2023pit-rc-ins.pdf#page=10),
  [2024](https://klvg4oyd4j.execute-api.us-west-2.amazonaws.com/prod/PublicFiles/34821a9573ca43e7b06dfad20f5183fd/39fea718-6ed3-4972-9c82-e857368954c9/2024pit-rc-ins.pdf#page=10)
  and [2025](https://realfile.tax.newmexico.gov/2025pit-rc-ins.pdf#page=10).

ID 108 loses $480 of day care and $637 of child income credit. Both amounts are zero even if the other taxpayer does not claim the filer.

## Hawaii · 109

[1977 Act 196 §§2, 5](https://data.capitol.hawaii.gov/sessions/sessionlaws/Years/SLH1977/SLH1977_Act196.pdf)
excluded filers claimable for federal or Hawaii income tax from 1977.
[1989 Act 321 §4](https://data.capitol.hawaii.gov/sessions/sessionlaws/Years/SLH1989/SLH1989_Act321.pdf)
made the credit refundable and [2023 Act 163 §1](https://data.capitol.hawaii.gov/sessions/sessionlaws/Years/SLH2023/SLH2023_Act163.pdf)
raised the expense caps. Both retained the exclusion. Under
[HRS §235-55.6(a)(1)](https://data.capitol.hawaii.gov/hrscurrent/Vol04_Ch0201-0257/HRS0235/HRS_0235-0055_0006.htm)
and [2025 N-11 line 30](https://files.hawaii.gov/tax/forms/2025/n11ins.pdf#page=21),
`hitax77` (1977–2022) and `hitax23` (2023–25) zero the care credit
when `d(105)>0`. At $1,200 of expenses, this removes $300 for ID 109.

## Massachusetts · 110

The starting branch already handles this case in `nmadep`. The [earlier household deduction](older-dependents.md#massachusetts) was $600 in 1977–96 and $1,200 in 1997–2000 when any child was under 12. Under [former G.L. c. 62 §3(B)(a)(8), DOR TIR 99-19 §I.C.7](https://www.mass.gov/technical-information-release/tir-99-19-tax-changes-in-the-fiscal-year-2000-budget-other-than-the-capital-gains-and-the-repeal-of-the-pay-to-play-provisions), each of up to two qualifying dependents generated $2,400 in 2001 and $3,600 in 2002–20. [2020 Form 1 instructions, p. 11, line 13 (archived)](https://taxsim.nber.org/historical_state_tax_forms/MA/2020/dor-2020-inc-form-1-inst.pdf#page=11) count dependents under 12, age 65 or older, or disabled. In 110, ages 11 and 12 give one $3,600 deduction and $2,280 tax.

[2021 ch. 24 §§24, 29, 141, 146](https://malegislature.gov/Laws/SessionLaws/Acts/2021/Chapter24) converted this to a $180 credit per qualifying dependent in 2021–22, still capped at two and an alternative to the care benefit. [2023 ch. 50 §§21–22, 45–46](https://malegislature.gov/Laws/SessionLaws/Acts/2023/Chapter50) raised the child cutoff to under 13 and removed the count cap for the combined credit ($310 in 2023, $440 in 2024–25). Both routines count known seniors separately from 2001 and use the existing `ndeplt` estimate with counts alone. Dependents' disabilities are unavailable.

## Maryland · 111

[2023 Chapter 3, pp. 4–5](https://mgaleg.maryland.gov/2023RS/Chapters_noln/CH_3_sb0552t.pdf#page=4) expanded eligibility to dependents under six and removed the federal credit offset. Worksheet 21C in the [2023](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/forms/2023/502CR.pdf#page=11) and [2024](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/forms/2024/502CR.pdf#page=12) Form 502CR instructions allows $500 per qualifying child through $15,000 federal AGI and zero above it. [2025 Chapter 604, pp. 168–169](https://mgaleg.maryland.gov/2025RS/chapters_noln/Ch_604_hb0352E.pdf#page=168) introduced a phaseout [effective for 2025](https://mgaleg.maryland.gov/2025RS/chapters_noln/Ch_604_hb0352E.pdf#page=200). Although [Tax–General § 10-751(b)](https://mgaleg.maryland.gov/mgawebsite/Laws/StatuteText?article=gtg&section=10-751&enactments=false) says “lower than,” [2025 Worksheet 21C, lines 1–7](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/forms/2025/502cr.pdf#page=12) includes exactly $15,000 in the $500 band, consistent with subsection (c) reducing the credit only on positive excess. Each started $1,000 above the limit reduces each child's credit by $50 to a minimum of zero.

The baseline already gives ID 111 $500 at zero AGI. In `mdtax22`, `stepmd` calls `rup` to clamp negative excess to zero in both modes. [Option 88](md-worksheets.md) applies the printed steps and the default uses a continuous 5% phaseout above the threshold. No Maryland source change was needed.

## Nebraska · 115

[Neb. Rev. Stat. §77-2715.07(2)(a)–(b)](https://nebraskalegislature.gov/laws/statutes.php?statute=77-2715.07) and Form 2441N for [2024](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/f_2441N.pdf) and [2025](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/f_2441N.pdf) use federal qualifying persons. The [2024](https://www.irs.gov/pub/irs-prior/i2441--2024.pdf) and [2025](https://www.irs.gov/pub/irs-prior/i2441--2025.pdf) IRS instructions cover children under 13 at the time of care. TAXSIM uses supplied ages and cannot identify partial-year care or disability. `netax24` now uses `nfedcare` for the $3,000/$6,000 expense ceilings. `netax77` runs only through 2023, using the under-13 count in 2021 and federal expense and rate amounts in 2022–23.

Line 7 uses federal AGI through $29,000. Removing the synthetic dividend also keeps the exact $15,000 and $22,000 endpoints in their correct bands. Option 88 applies the rates on lines 8–9 in steps. Default rates remain continuous. ID 115 earns $1,000 × 35% × 100% = $350 on top of $340 of Nebraska EIC.

[LB 754 §§2–3](https://nebraskalegislature.gov/FloorDocs/108/PDF/Slip/LB754.pdf) created the separate parent or guardian credit in 2024. [§77-7202](https://nebraskalegislature.gov/laws/statutes.php?statute=77-7202) and [§77-7203](https://nebraskalegislature.gov/laws/statutes.php?statute=77-7203) retain age five or younger. Form 1040N separates the care expense and parent credits on [2024 lines 40 and 46](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/f_1040N.pdf#page=2) and [2025 lines 42 and 48](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/f_1040N.pdf#page=2). The existing option 30 treatment of the parent credit is unchanged.

## Audit of existing snapshots

Before refreshing snapshots, the baseline matched and the modified executable changed 19 rows across five existing CSVs. All changes are below. Amounts are dollars, `srate` is a percentage and arrows run from baseline to revised output. No federal fields changed.

### D.C. and Nebraska care credits

The four D.C. cases reach the 2022 cap with no regular care credit. Nebraska ID 5001 has one eligible six-year-old and one ineligible 18-year-old.

| File | ID | `siitax` | `v38` | `v40` |
|---|---:|---:|---:|---:|
| child-age-conformity.csv | 7 | 10742 → 10717 | 1020 → 1045 | 1020 → 1045 |
| child-age-conformity.csv | 9 | 10741.92 → 10716.92 | 1020 → 1045 | 1020 → 1045 |
| child-age-conformity.csv | 27 | 10742 → 10717 | 1020 → 1045 | 1020 → 1045 |
| state-dependent-ages.csv | 7 | 1219 → 1194 | 1020 → 1045 | 1020 → 1045 |
| child-age-inherited.csv | 5001 | −340 → −690 | 0 → 350 | 340 → 690 |

Each row below changed identically in **both** `numlt-age-route.csv` and `numlt-count-route.csv` (14 rows). At $22,000, ages 6, 12 and the pair 12/13 each give one qualifying child. The default continuous calculation gives $3,000 × 31.5% × 100% = $945. Both rates start falling on the next dollar, producing a 10.95% marginal rate. For age five in 2025, removing the $0.001 marker changes only the rounding of total credits.

| Year | ID in each file | Ages | `siitax` | `srate` | `v38` | `v40` |
|---|---:|---|---:|---:|---:|---:|
| 2024 | 282406 | 6 | −421.30 → −1366.30 | 0 → 10.95 | 0 → 945 | 687.19 → 1632.19 |
| 2024 | 282412 | 12 | −421.30 → −1366.30 | 0 → 10.95 | 0 → 945 | 687.19 → 1632.19 |
| 2024 | 282491 | 12, 13 | −696 → −1641 | 0 → 10.95 | 0 → 945 | 961.89 → 1906.89 |
| 2025 | 282505 | 5 | unchanged | unchanged | unchanged | 1628.88 → 1628.89 |
| 2025 | 282506 | 6 | −432.80 → −1377.80 | 0 → 10.95 | 0 → 945 | 683.89 → 1628.89 |
| 2025 | 282512 | 12 | −432.80 → −1377.80 | 0 → 10.95 | 0 → 945 | 683.89 → 1628.89 |
| 2025 | 282591 | 12, 13 | −715.20 → −1660.20 | 0 → 10.95 | 0 → 945 | 966.29 → 1911.29 |

## Verification

* The build, complete snapshot suite, uninitialized-variable and row-order checks, bounds-checked input suite and source round trip passed. The 163 new cases also matched under bounds checking.
* Separate checks exercised all eight original rows, the 160 published 2022–25 Kentucky cutoffs at equality and ±$0.01, Kentucky relative ages in 2005–25, New Mexico and Hawaii dependent filers from 1981 and 1977 respectively, Massachusetts age boundaries in 1977–2025 and Nebraska ages 1–15 in 2024–25.
