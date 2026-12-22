# Child credits, EIC and dependent returns

I ran the examples from [#229](https://github.com/PolicyEngine/taxsim/issues/229),
[#166](https://github.com/PolicyEngine/taxsim/issues/166) and
[#189 and its comments](https://github.com/PolicyEngine/taxsim/issues/189)
against unmodified `origin/main` at `4481cb40` before editing. IDs below refer to
[the regression cases](../tests/cases/child-eitc-dep-229-189.csv).
[The runner](../tests/run.py) checks both dollar amounts and the components
of the next dollar of wages in `idtl=5`. Amounts are in dollars.

## Child credits and marginal rates

| IDs | Baseline and worksheet check |
|---|---|
| 1–4 | Alabama deducted 380 in each year. Form 40 p. 31 starts with federal tax net of nonrefundable credits and subtracts ACTC on line 4b. Subtract 361, 390, 414 and 1,027, flooring at zero. Tax rises from 2,167.75 to 2,185.80 in [2022](https://www.revenue.alabama.gov/wp-content/uploads/2023/01/22f40bk.pdf#page=31) and 2,186.75 in [2023](https://www.revenue.alabama.gov/wp-content/uploads/2024/01/23f40bk.pdf#page=31), [2024](https://www.revenue.alabama.gov/wp-content/uploads/2025/01/24f40bk.pdf#page=31) and [2025](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f40bk.pdf#page=31). |
| 5 | [Alabama 2021 p. 31](https://www.revenue.alabama.gov/wp-content/uploads/2022/06/21f40bk.pdf#page=31) takes the larger of Parts I and II. The baseline already included the 500 ODC in both, leaving 8,090. |
| 6–10, 47–58 | Louisiana omitted the allowance through 1982 and deducted it twice for joint filers in 1983–2020. The [historical budget, item 5](https://dam.ldr.la.gov/publications/te%2800_99%29.pdf#page=109) gives 400 per dependent through 1979 and 1,000 thereafter. Apply the 2% bottom rate once, worth 8 or 20. [R.S. 47:79(B) and 47:294(B)](https://dam.ldr.la.gov/publications/TEB%282020%29%28V1%29.pdf#page=193) and [IT-540 lines 6C–D](https://dam.ldr.la.gov/taxforms/IT540i%282020%29.pdf#page=2) distinguish this allowance from the [4,500 single or 9,000 joint base](https://dam.ldr.la.gov/publications/TEB%282020%29%28V1%29.pdf#page=182). ID 58 checks the separate 2021 routine. |
| 11–12, 43–46 | [Pub. 915 Worksheet 1 (2000)](https://www.irs.gov/pub/irs-prior/p915--2000.pdf#page=6) and [2025](https://www.irs.gov/pub/irs-prior/p915--2025.pdf#page=16) give the slope directly. The first tier adds 50% up to half the benefits. The second adds 85% up to the overall cap. The slope is zero on flats and for fixed option 86 amounts. Both RI returns are in the 85% tier. The component rises from 7.50% to 12.75%, total to 27.75% and [RI](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-I/44-30-2.htm) `v41` to 26% × 27.75% = 7.215%, printed 7.22%. |
| 13–17 | [1998](https://www.irs.gov/pub/irs-prior/f8812--1998.pdf), [1999](https://www.irs.gov/pub/irs-prior/f8812--1999.pdf) and [2000](https://www.irs.gov/pub/irs-prior/f8812--2000.pdf) Form 8812 lines 5, 8 and 9 limit the refund to unused credit or payroll less EIC. The amount was already 76.50. The displayed rate changes from zero to −7.65%. [2011](https://www.irs.gov/pub/irs-prior/f8812--2011.pdf) and [2012](https://www.irs.gov/pub/irs-prior/f1040s8--2012.pdf) already give 2,500 × [5.65%](https://www.ssa.gov/oact/ProgData/taxRates.html) = 141.25. |
| 18 | The full 2021 credit of 3,600 is below both phaseout thresholds at 100,000 joint AGI. Remove the spurious 0.05 percentage point to get 12%. The [line 5 worksheet](https://www.irs.gov/pub/irs-prior/i1040s8--2021.pdf#page=4) and [Schedule 8812](https://www.irs.gov/pub/irs-prior/f1040s8--2021.pdf) have separate 5% phaseouts. |
| 19–22, 59–62 | [2024](https://www.irs.gov/pub/irs-prior/f1040s8--2024.pdf) and [2025](https://www.irs.gov/pub/irs-prior/f1040s8--2025.pdf) Schedule 8812 lines 10–17 and 27. The baseline report already showed +12% joint under option 88. The 50-per-started-1,000 step stays fixed while line 14 rises 12 cents, reducing refunds of 414 and 1,027. Default continuous phaseout adds 5 points for +17% on 439 and 1,052. The single filer's 1,700 cap gives 0% in both modes. The internal rate now follows the same limits. |
| 23, 63–68 | Under [§32(a)](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/pdf/USCODE-2023-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.pdf) and [Rev. Proc. 2022-38](https://www.irs.gov/pub/irs-drop/rp-22-38.pdf#page=10), 340 is below the declining limit at 31,000 AGI. The baseline already gave 340.34 after a dollar and −34%. With taxable benefits it incorrectly scaled the rising rate to −62.90%. Only a binding AGI phaseout uses 15.98% × 1.85 = 29.56%. Both EIC routines now select the binding limit. |

## Dependent returns

* **24–26, age 65.** All passed on the baseline. Add age after limiting the basic deduction in [2022](https://www.irs.gov/pub/irs-prior/p501--2022.pdf#page=26), [2024](https://www.irs.gov/pub/irs-prior/p501--2024.pdf#page=26) and [2025](https://www.irs.gov/pub/irs-prior/p501--2025.pdf#page=26) to get 4,150, 4,400 and 17,450. Assuming a qualifying SSN, [Schedule 1-A](https://www.irs.gov/pub/irs-prior/f1040s1a--2025.pdf#page=2) separately gives 6,000, leaving 4,050 taxable and 405 tax.
* **27–31, 80–81, business income.** The baseline already subtracted [deductible SE tax](https://www.irs.gov/pub/irs-prior/f1040sse--2022.pdf). In 2022, 1,000 − 70.65 + 400 = 1,329.35. After [QBI](https://www.irs.gov/pub/irs-prior/f8995--2022.pdf) tax is 48 with or without option 88. The 450 addition gives 1,379.35 in 2024–25. Losses also passed. Pub. 501 example 4 leaves 100 taxable, the [Form 461](https://www.irs.gov/pub/irs-prior/f461--2024.pdf) Hawaii case leaves 1,000 federal AGI and [Massachusetts Form 1](https://www.mass.gov/doc/2024-form-1-massachusetts-resident-income-tax-return/download) gives 1,680 tax.
* **32–33, 69–72, exemptions.** The baseline denied all exemptions and counted the denial as phaseout. [1990 instructions](https://www.irs.gov/pub/irs-prior/i1040--1990.pdf#page=10), [1998 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1998.pdf) and [2000 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--2000.pdf) separate lines 6a and 6c. Assume the reported children qualify. [P.L. 108-311 §§201, 208](https://www.govinfo.gov/content/pkg/PLAW-108publ311/html/PLAW-108publ311.htm) bars claiming them starting in 2005. Compare [2004](https://www.irs.gov/pub/irs-prior/p501--2004.pdf#page=9) and [2005](https://www.irs.gov/pub/irs-prior/p501--2005.pdf#page=11). The [child credit](https://www.irs.gov/pub/irs-prior/p972--2004.pdf#page=2) follows the child's exemption. Only eligible amounts enter phaseout. ID 71 loses 2% × 2,800 = 56, retaining 2,744.
* **34, 40–42, 73, nonprop.** The [dependent worksheet](https://www.irs.gov/pub/irs-prior/i1040gi--2022.pdf#page=34) includes taxable fellowships and omits refunds and alimony. See [Schedule 1](https://www.irs.gov/pub/irs-prior/f1040s1--2022.pdf) lines 1, 2a, 8r, 15 and 19a. Keep the [positive fellowship assumption](fed-dependent-fellowship.md) because CSV combines these sources. Negative adjustments reduce AGI only. Remove the second signed cap in 2008–09 and 2021–23 and fix the basic cap in 2024–25. ID 34's 50 fellowship leaves 480 taxable. ID 73 uses `mtr=22` and option 52 to add a genuine 50 refund instead. After QBI, taxable income rises from 480 to 520 and tax from 48 to 52.
* **35–39, 74–79, states.** [West Virginia §11-21-10(c)](https://code.wvlegislature.gov/11-21-10/) excludes compensation and net SE earnings. Nonwage income alone leaves 9,500 taxable and 210.90 tax. In [Kansas Worksheet II](https://www.ksrevenue.gov/pdf/ip19.pdf#page=7) taxable alimony triggers the 500 minimum, leaving 3,500 × 3.1% = 108.50. Both taxes were zero. These worksheets use earnings before EIC eligibility (`c(255)`). The shared state input `c(37)` retains its legacy signed convention for other state routines. [Federal](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=8) and [California](https://www.ftb.ca.gov/forms/2020/2020-3514-instructions.html) EIC earnings exclude nonwage `nonprop`. The MD, NM and CA examples already had zero EIC and zero EIC-based rebate.

## Audit of existing snapshots

Compared all changed fields against `4481cb40`. Of 889 rows in 89 files, 44 have changes beyond `v15`. The table covers all 44 by fixture and `taxsimid`, with amounts in ID order. In the exemption cases below `v15` also goes to zero. Regular federal tax changes flow through `v19` and `v28`.

| Case and IDs | Calculation |
|---|---|
| actc-phaseout-states and actc-phaseout-states-counts, each 4–6, 8, 10 | Add back three duplicate 20 allowances to both state tax columns. New taxes are 842.69, 858.69 and 874.69 for the last three. ID 6 gives 320 + 4% × (31,367.30 − 16,000) − 60. |
| la-allowances-filing 34 | Two age allowances counted once raise tax from 206 to 246. |
| la-ctc-phaseout and la-ctc-phaseout-counts, each 1–2 | 2% × (10,120.80 or 7,025.12) − 80 gives 122.42 and 60.50 before the existing 100 credit, leaving 22.42 and zero. |
| fed-eic-dependent-filer 29–30 | Restore 2,050 and 2,800. ID 29 leaves 16,700 taxable, giving 2,505 at TAXSIM's continuous 15%. The [1990 tax table](https://www.irs.gov/pub/irs-prior/i1040--1990.pdf#page=53) uses a 50-dollar band and gives 2,509. ID 30 stays below the deduction. |
| fed-dep-ctc 3–9 | Taxable income falls by 2,700, 2,750, 2,800, 2,900, 3,000, 3,050 and 3,100. Save 15% of each plus CTC of 400, 500, 500, 600, 600, 1,000 and 1,000. |
| fed-dep-ctc 29–32 | Three exemptions total 8,100, 8,400, 8,700 and 9,150. Taxable income is zero except 100 for ID 32, whose 10 tax is covered by CTC. Payroll at 7.65% gives ACTC of 612 on 8,000 or 1,071 on 14,000 and a −7.65% rate. |
| state-dependent-care-393 1203, 1205 | Restore 2,000 and 2,050. Taxable income falls to 4,900 and 4,700, saving 300 and 307.50. |
| or-dependent-care 9 | Two 2,650 exemptions save 795 federal tax, reducing Oregon's subtraction by 795. State tax before credits rises 71.55 at 9%. [Oregon's 1997 credits](https://www.oregon.gov/dor/programs/gov-research/Documents/PIT97%20Report.pdf#page=28) include 2 × 128, [care and working family](https://www.oregonlegislature.gov/bills_laws/archive/1999ors316.pdf#page=16) of 256.50 + 358.095 under existing interpolation, and EIC of 118.88. Tax is 1,318.98 − 989.48 = 329.50, rate 1.85%. |
| fed-dependent-review-v3 1021, 1053–1056 | From AGI of 5,000 subtract wages of 3,000 plus 300, 300, 350, 400 and 400. Tax is 170, 170, 165, 160 and 160. The deduction grows with wages, so the marginal rate is zero. |
| ca-dependent-earnings 605 | 4,000 − 2,450 leaves 1,550 taxable, 155 tax and zero marginal rate. |
| hi-dependent-earned-income 10, 13, 16, 19, 22 | Deductions of 2,550, 2,600, 2,600, 4,850 and 4,850 exceed AGI. Federal taxes of 65, 60, 60, 55 and 55 fall to zero. |
| or-dependent-nonprop 1, 3 | Deductions of 2,650 and 1,950 leave zero and 550 taxable. ID 3's federal tax drops from 120 to 55. [Oregon's subtraction](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=15) falls by 65, raising taxable income from 430 to 495 and tax from 20.43 to 23.51 at 4.75%. Both marginal rates are zero. |

<details>
<summary>845 rows with only the exemption phaseout corrected, by fixture and taxsimid</summary>

Every row below has `mstat=8` in 1987–2017 and no allowable exemptions. Before 2005 these rows have no dependents of their own. The old `v15` equaled the annual exemption times one plus `depx`. Both `v14` and `v15` are now zero. All taxes, rates and other fields are unchanged.

| Fixture | IDs |
|---|---|
| ca-business-loss | 20–21, 23 |
| ca-dependent-grid | 20150–20179 |
| ca-schedule-p | 73–75, 78 |
| co-1992-2020-salt-addback | 23–24 |
| co-tabor | 27–30, 33, 35, 39–40 |
| ct-1977-90-div-exemptions-ss | 146–153, 155–159 |
| ct-394-waivers | 4–10, 32–33, 35 |
| ct-dependent-controls | 4, 8 |
| ct-dependent-schedule | 1–19, 25–37, 40–41 |
| ct-schedule-394 | 3–7 |
| dc-schedule-h-deductions | 8–9, 1336–1344, 1386–1394 |
| de-age-exclusion | 4–7 |
| dep-filers-al-ma-mn-mo-mt-nh | 1006–1008, 1011, 1015, 2207–2208, 2613, 2615, 2620, 2629, 2714–2717, 3013–3014 |
| dep-filers-az-ar-co | 310–316, 335–336, 422–429, 618–620 |
| dep-filers-ct-de-hi-id | 702, 704, 706–708, 711, 713, 814, 816, 1201–1202, 1210–1212, 1214–1216, 1218–1220, 1222–1224, 1226–1228, 1230, 1237, 1302, 1304, 1310–1312, 1314–1316, 1318–1320, 1322–1324, 1326–1328, 1330–1332, 1334–1336, 1338–1347 |
| dep-filers-il-in-ia-ks-ky | 1410–1411, 1417–1419, 1501–1503, 1511, 1513, 1522, 1601, 1605–1606, 1613–1614, 1616, 1621–1622, 1624, 1628, 1705–1713, 1720–1721, 1801–1805, 1807, 17022–17023 |
| dep-filers-nm-nc-nd-ok | 3209, 3214, 3401–3402, 3405–3411, 3706, 3708–3709, 3712–3719 |
| dep-filers-sc-ut-va-wi-wv | 4107–4108, 4113–4116, 4501–4503, 4511–4513, 4516–4520, 4709, 4713 |
| dependent-filer-divisor | 1, 5, 8 |
| fed-2001-rrc-1985-86-brackets | 3, 38 |
| fed-2008-property-std-review | 97–104, 108–109, 915–920 |
| fed-dep-ctc | 10–22, 33–34, 58 |
| fed-dependent-fellowship | 1–4, 9–19 |
| fed-dependent-review-v2 | 11, 14, 31, 2008–2009, 12040 |
| fed-dependent-review-v3 | 10, 110, 1023–1024, 1032–1033 |
| fed-dependent-review-v6b | 8017 |
| fed-dependent-review | 3, 7, 12–42 |
| fed-dependent-spillovers | 2313, 3117, 3133, 4223, 4495 |
| fed-dependent-thresholds | 22–23 |
| fed-early-exemptions | 25 |
| fed-elderly-1987-me-1986-88 | 8712–8715, 8813–8815, 8822 |
| fed-real-property-standard-deduction | 6–7, 11 |
| federal-amt-child-exemption | 1 |
| ga-retirement-exclusion | 16 |
| ga-retirement-income | 6 |
| ga-surplus | 100–102 |
| id-aged-filing | 11–14 |
| ks-dependents | 1 |
| ky-dividend-exclusion | 198708, 198808, 198908, 199008, 199108, 199208, 199308, 199408, 199508, 199608, 199708, 199808 |
| ky-dividend-personal | 11 |
| ky-dividend-phaseout | 199111, 199115, 199211, 199215, 199311, 199315, 199411, 199415, 199511, 199515, 199611, 199615, 199711, 199715 |
| ky-fixes-347-368-373-377-381 | 16 |
| md-itemized-care-dep-339-317-416 | 2005–2013 |
| md-worksheets | 17019–17020 |
| me-2014-pension-offset | 1–5 |
| me-dependent-fellowships | 6–9 |
| me-dependent-pension | 2–8 |
| me-elderly-credit | 1–4, 7 |
| me-fractional-income | 1 |
| me-income-controls | 7–10 |
| me-low-income | 9 |
| me-pension-controls | 1 |
| me-rate-schedules | 1–6, 10 |
| me-standard-deduction | 16–17, 26–27, 36–37, 46–47, 56–57, 66–67, 76–77, 86–87, 96–97, 106–107, 116–117, 126–127, 190, 192, 214, 223–226, 229 |
| mi-dependent-filer | 2357–2359, 2372–2375, 2377–2380 |
| mi-dependent-offsets | 9401, 9403–9409, 9411–9421 |
| mi-dependent-political | 2391–2395 |
| mi-dependent-review-v3 | 6001, 9811 |
| mi-dependent-review-v4 | 3–5, 8 |
| mi-dependent-review | 2411–2420, 2431–2435, 2449, 2451–2452 |
| mi-pension-schedr-dep-exemptions | 2373, 2377–2379, 2416–2417, 2420, 2432–2433, 2435, 2451–2455, 2461–2465, 2489, 2492–2493, 2495–2496, 2498–2499, 2501–2515, 2518, 2531–2532, 2538, 2540–2545, 2548–2549, 9001, 117989, 119924, 121204 |
| ne-1987-ceiling-stded | 28–30, 32 |
| nj-dependent-return | 7–8 |
| ny-2009-tax-worksheets | 4499 |
| ny-household-credit-table | 515 |
| ok-fixes-192 | 30–41, 44–49 |
| or-dependent-care | 10–11 |
| or-dependent-years | 20021–20025, 20031–20035, 20041–20045, 20051–20055, 20061–20065, 20071–20075, 20081–20085, 20091–20095, 20101–20105, 20111–20115, 20121–20125, 20131–20135, 20141–20145, 20151–20155, 20161–20165, 20171–20175 |
| state-dependent-ages | 9759, 13527 |
| state-standard-additions | 3–4, 8, 12 |
| ut-dependent-credit | 1–4 |
| ut-itemized-credit | 9–11 |
| ut-taxpayer-threshold | 20081, 20083, 20091, 20093, 20101, 20103, 20111, 20113, 20121, 20123, 20131, 20133, 20141, 20143, 20151, 20153, 20161, 20163, 20171, 20173 |
| va-1989-tax-reform-credit | 28 |
| va-mfs-itemizing-1987-88-stded | 19878, 19888, 19898, 20048, 20058, 20178, 31987–31989, 32004–32005, 32017, 41987–41989, 42004–42005, 42017 |
| wi-homestead-ages | 5, 9 |
| wi-homestead-claims | 12, 15, 17 |
| wi-homestead-eligibility | 6, 12 |
| wv-option79-mixed-years | 502–503, 5502, 6502, 8603–8610, 8616 |

</details>
