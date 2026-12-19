STATUS: READY

# PR 392 · Investment interest · round 5

## Result

All four review findings and both option 88 audit items are fixed in the tested scope. The 2025 charitable limit was a one-line change. The casualty floor needs a separate replacement inside potential deductions and remains #463. The default NY ratios stay continuous. Exact-mode differences from the printed tax schedules include the inherited #440 behavior.

In the default seed 392359 component checks I found **21 adverse IDs on the previous PR, 20 on the specified pin and 17 on the initial merge**. Option 88 adds 24336 on both revised builds. The independent NY sample had 15 default deductions a cent farther from the printed formula and zero in exact mode. A separate alternative interpretation of positive otherprop produced 137 adverse IDs. All these counts have different denominators, detailed below.

The **unexplained** list is empty for the components independently checked. The sample does not independently establish every liability.

## Scope and baselines

The assigned checkout was clean at 26cd5490. I used the opening instruction to commit each step. The checkout’s shared Git directory denied the FETCH_HEAD write, so a private Git index and object store inside the workspace hold the merge and commits. The working files also remain available to Subfleet. The verified `PR392-r5.bundle` contains the workspace-local `fix/investment-interest-limit` history from 26cd5490. The last code commit is `824c73dc`, followed by the report commit. The shared checkout pointer remains unchanged. No pull request, issue or remote branch was changed. The requested R/results destination is outside the write boundary, so this report is in the assigned workspace.

The initial fetch returned **6fd7a324**, later than the specified **dece0afb**. I merged live main first. I also merged the requested pin in a separate worktree and used both baseline pairs. I built the archived previous head because the listed PR binaries were absent from R/bin. Git shows that fcbc479 and 26cd5490 have identical source, with just the workflow line changed.

| Pair | Main | PR | Purpose |
|---|---|---|---|
| Single precision | R/bin/taxsim-main-f81a9d6c | 26cd5490 | Reproduce review and audit |
| Double precision, pinned | R/bin/taxsim-main-dece0afb | Changes on dece0afb | Isolate this review from later main |
| Double precision, current | Local 6fd7a324 | Delivered tree | Verify the actual merge |

All comparison builds used `-finit-local-zero`. The two double-precision builds use the merged tools/build.sh with `-fdefault-real-8 -fdefault-double-8`. Rates below are percentages. F means frate and S means srate.

## Fixed findings and tests

| Review IDs and field | Main | Previous PR | Delivered default | Delivered 88 | Law |
|---|---:|---:|---:|---:|---:|
| 901 S | −8 | −16 | −8 | −8 | −8 |
| 902 S | −8 | −8 | −8 | −8 | −8 |
| 903, 904, 905 S | −8 | −8 | 0 | 0 | 0 |
| 501 v35 | 34,999.50 | 35,000 | 34,999.50 | 34,999 | 34,999 |
| 502 v35 | 34,999.50 | 34,999 | 34,999.50 | 34,999 | 34,999 |
| 501 S | 8.34 | 607.14 | 8.34 | 7.14 | 6 |
| 502 S | 8.34 | 7.14 | 8.34 | 7.14 | 6 |
| 501 F | 20.17 | −99 | 20.17 | 20.43 | 0 |
| 551 v35 | 20,000 | 23,277.89 | 20,000 | 20,000 | 20,000 |
| 552, 553 v35 | 20,000 | 22,971.56 | 20,000 | 20,000 | 20,000 |
| 554, 556–558 v35 | 20,000 | 20,000 | 20,000 | 20,000 | 20,000 |
| 401, 402 S | 0 | −0.76 | 0 | 0 | 0 |
| 401 F | 0 | +0.17 | 0 | 0 | 0 |
| 404, 405 S | 0 | 0 | 0 | 0 | 0 |
| 403 S | −0.75 | −0.75 | −0.75 | −0.75 | 0 |
| 555 S | 0 | −1.24 | −4.33 | −4.33 | −4.326 |

* **Option 49.** `src/nlaw.for:81–96` restores the omitted input only for actcamtrate, clears it immediately afterward and restores it for the caller after saving c(236–238). `investment-interest-option49.csv` adds 22 rows. Under [2017 California Form 3526](https://www.ftb.ca.gov/forms/2017/17_3526.pdf) and [Schedule Y](https://www.ftb.ca.gov/forms/2017/17-540-booklet.html), 901 and 902 allow $1,000 once, reducing taxable income from $105,000 to $104,000. Omitting interest, property income or short gain leaves no allowance in 903–905. IDs 9060–65 cover 57, 70, 71, 142, 211 and 212. The CA rates are 0, −8, 0, −8, −8 and −8. Option 89 reports c(181) instead of the CA tax, so the last two printed rates are zero. IDs +10000 repeat without children. Item 71 does not enter 2017 federal gains. Item 18 is the third gain input.
* **IT-196.** `src/33ny.for:148–251,256–341,505`, `src/33ny77.for:606–629,681` and `tools/units.tsv` share the income basis and four-place ratio calculation across both callers. Only int(extnd(88))=1 rounds. Option 30 sets that gate. The $1 million and $10 million limits still apply in both modes. `ny-it196-ratios.csv` adds 30 rows. The 16 audit rows include the original four pairs and $1 twins. Rows 501, 502, 1501 and 1502 compare the six-input return with the one-input control. The exact twins use automatic itemization because the two CSV option pairs are occupied. Both select the mortgage. The [2024 federal table](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=73) does not change for the cent in 501. The separate TAXSIM schedule and state-tax feedback leave positive F. IDs 601–604 repeat the same $34,999 target with offsetting Schedule C and S corporation amounts. IDs 611–616 start one cent under the tie, with $35,000 under the printed worksheet.
* **Option 79.** `src/33ny.for:289–303` uses d(101), the federal year. For 2018 onward, remove capped c(215), restore uncapped c(217), then separate property. Through 2017 property is already separate. Use only the income tax in c(217) and replace any federal miscellaneous deduction once. Earlier law routines include the tax payment and item 63 directly. The 1986 → 2021 controls in `ny-eitc-2021-limits` 23–24 consequently return to main's zero from the provisional merge's $0.62.
* **Recomputed AGI and charity.** `ny-investment-interest.csv` adds 25 rows, including both directions of option 79. The earlier NY caller passes the pre-pension amount already adjusted for unemployment and cash gifts. Lines 2, 26 and 40 now use that amount in 2020. The casualty loss inside c(30) comes from `src/law87.for:507–508,569–572`. Changing the separate protected amount in `33ny.for:304–306` cannot correct that federal component. I left 403 as the requested #463 control. The federal rate on 402 returns to the initial main value of −2.75% on the full step. The separate 7.5% federal floor change in #272 landed later. At `33ny.for:338` a single line uses c(23) for the 2025 high-income restrictions, preserving the prior worksheets for 2018–24.

### Audit 392A and 392B

Each cell gives **state tax / S at +$0.01 / S at +$1**. Both modes were identical on the old builds. The two main binaries also agreed on these fields. IDs 11–18 repeat the $1 steps.

| Audit IDs | Main | 26cd5490 | Default | Option 88 |
|---|---|---|---|---|
| 1–2 | 20,738.28 / 6.66 / 6.66 | 21,289.95 / −99 / −3.93 | 21,289.90 / 6.95 / 6.95 | 21,289.95 / −99 / −3.93 |
| 3–4 | 4,462.32 / 8.34 / 8.34 | 4,462.29 / 607.14 / 13.14 | 4,462.32 / 8.34 / 8.34 | 4,462.29 / 607.14 / 13.14 |
| 5–6 | 31,380.70 / 8.55 / 8.55 | 32,240.61 / 646.26 / 13.36 | 32,240.68 / 8.19 / 8.19 | 32,240.61 / 646.26 / 13.36 |
| 7–8 | 4,993.55 / 8.73 / 8.73 | 4,993.52 / 648.45 / 13.86 | 4,993.55 / 8.73 / 8.73 | 4,993.52 / 648.45 / 13.86 |

For 501–502 both step sizes give 8.34 default and 7.14 under 88. The printed result is 6.00. The figures below isolate what belongs to the IT-201 tax schedules and recapture, #440.

### New York law and independent checks

[NY Tax Law §615(a), (c)(1), (f), (g)](https://www.nysenate.gov/legislation/laws/TAX/615) permits separate state itemization, removes the surviving income or sales tax and applies the NYAGI limits. The annual IT-196-I instructions give the federal-income thresholds, exclusions and four-place rounding. The line 41 ratio is **Worksheet 2, line 3**. Worksheet 1 addresses long-term care. Worksheets 3 line 5 and 4 line 2 give the two NYAGI fractions. The Decimal reference uses the following Line 40 thresholds in single / joint or surviving spouse / separate / head order.

|IT-196-I|Single|Joint|Separate|Head|
|---|---:|---:|---:|---:|
|[2018 pp. 20–22](https://www.tax.ny.gov/pdf/2018/inc/it196i_2018.pdf#page=20)|266700|320000|160000|293350|
|[2019 pp. 18–20](https://www.tax.ny.gov/pdf/2019/inc/it196i_2019.pdf#page=18)|273150|327750|163850|300450|
|[2020 pp. 18–20](https://www.tax.ny.gov/pdf/2020/inc/it196i_2020.pdf#page=18)|278300|334000|167000|306150|
|[2021 pp. 18–20](https://www.tax.ny.gov/pdf/2021/inc/it196i_2021.pdf#page=18)|282400|338850|169400|310600|
|[2022 pp. 18–20](https://www.tax.ny.gov/pdf/2022/inc/it196i_2022.pdf#page=18)|290850|349000|174500|319950|
|[2023 lines 40–46](https://www.tax.ny.gov/forms/html-instructions/2023/it/it196i-2023.htm)|313200|375850|187900|344500|
|[2024 pp. 19–21](https://www.tax.ny.gov/pdf/2024/inc/it196i_2024.pdf#page=19)|330200|396250|198100|363250|
|[2025 pp. 19–21](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=19)|340700|408850|204400|374800|

- **401–405.** [NY Laws 2020 ch. 58 Part WWW §§2, 7](https://www.nysenate.gov/legislation/bills/2019/S7508/amendment/B), effective April 3, 2020, fixed federal conformity at March 1, 2020 for taxable years beginning before 2022. [IT-558 A-003](https://www.tax.ny.gov/pdf/2020/inc/it558i_2020.pdf#page=2) and [the A-011 update](https://www.tax.ny.gov/forms/income_up_to_date_info_2020.htm) reverse the federal cash contribution deduction and unemployment exclusion. [IT-201 line 19a](https://www.tax.ny.gov/pdf/2020/inc/it201_2020.pdf#page=2) supplies the recomputed amount to [IT-196 lines 2 and 26](https://www.tax.ny.gov/pdf/2020/inc/it196_2020.pdf), [Line 40 worksheet row 5](https://www.tax.ny.gov/pdf/2020/inc/it196i_2020.pdf#page=18) and [casualty worksheet row 17](https://www.tax.ny.gov/pdf/2020/inc/it196i_2020.pdf#page=4). At $80,000 the $1,600 miscellaneous and $8,000 medical steps fall entirely below or at their floors, as does the $8,100 casualty step after the separate $100 exclusion on row 11. Each law rate is 0%.
- **551–554.** IT-196 lines 5–7 and line 41 adjustment A leave $15,000 of mortgage plus $5,000 of property tax. Reversing the federal/state years leaves the same amount at this income under [2017 IT-201-D line 9 adjustment A](https://www.tax.ny.gov/pdf/2017/inc/it201i_2017.pdf#page=39).
- **555.** [NY Laws 2024 ch. 59 Part A §§1, 3](https://www.nysenate.gov/legislation/bills/2023/S8309/amendment/B), effective April 20, 2024, extends the 25% treatment through 2029. [2025 line 47](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=21) takes 50% of line 19 above $1 million through $10 million and 25% above $10 million. A $100,000 gift at $8 million replaces the $8,000 standard with $50,000. [IT-201-I worksheet 10](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=36) gives a $4,326 saving or −4.326%.
- **ny-itemized-adjustment 3.** At $500,000, option 30 fixes income tax paid to zero. $60,000 mortgage + $20,000 property − 3% × ($500,000 − $340,700) = $75,221. Worksheet 4 keeps 62.5%, giving $47,013.125. Duplicating $10,000 property overstates the deduction by $6,250.

### Audit law values and #440 substitution

Apply [Tax Law §601](https://www.nysenate.gov/legislation/laws/TAX/601) with the single schedules and recapture worksheets in [2020 IT-201-I pp. 57, 59](https://www.tax.ny.gov/pdf/2020/inc/it201i_2020.pdf#page=57), [2024 pp. 33, 36](https://www.tax.ny.gov/pdf/2024/inc/it201i_2024.pdf#page=33) and [2025 pp. 33, 36](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=33). Use exact dollars except for required fraction rounding. Solve for state income tax paid equal to liability before refund. For 3–4 assume the same 2023 status and income for the $150 [§606(qqq)](https://www.nysenate.gov/legislation/laws/TAX/606) refund. Rates below precede the simulator’s −99 / 999 output caps.

|IDs|Law deduction|Law net tax|Law +$0.01 / +$1 (%)|#440 substitution, exact IT-196 +$0.01 / +$1 (%)|
|---|---:|---:|---:|---:|
|1–2|29,997.70185|21,290.20|7.004125 / −3.933697|−1086.761683 / −3.933569|
|3–4|36,000|4,462.45|1174 / 17.68|607.1365 / 13.1365|
|5–6|24,334.41700|32,240.86|646.257482 / 13.356634|646.257209 / 13.356631|
|7–8|36,000|4,993.25|1167.075 / 18.01665|648.44868 / 13.85868|
|501–502|34,999|5,029.36|6 / 6|7.1365 / 7.1365|

The tax schedules and recapture fraction have no independent CSV inputs. Substitute main’s integrated single schedule and unrounded IT-201 recapture at unchanged AGI, retaining TAXSIM’s $0.001 offset only in its independent income-tax computation. For 1–2 the printed 2025 $12,356 schedule base at $215,400 exceeds the simulator's $12,355.75 by $0.25. At $340,802.15 the line 40 reduction is $3.0645. The .00005 tie requires a $61,290 denominator. The printed tax keeps it above that value. The simulator’s tax puts it below and advances the notch. For 3–4 and 7–8 both the line 46 and the IT-201 recapture fractions step on the same cent. The simulator smooths the latter. The printed $80,650 bases are $4,271 and $4,650, respectively, against integrated $4,270.75 and $4,650.325. In 501–502 the initial ratio .50005 rounds to .5001. The next cent and dollar both stay there.

### Further controls

* **561–562.** The [1986 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1986.pdf) dividend exclusion removes the full artificial mill. With NY law 2018 and $125,002.50 of wages, Worksheet 3 yields $34,999 under 88 or $34,999.50 with the continuous ratio.
* **563–566.** [IRC §461(l)](https://www.law.cornell.edu/uscode/text/26/461) and [2025 Form 461 line 15](https://www.irs.gov/pub/irs-prior/f461--2025.pdf) limit the single loss to $313,000. For the option 79 projection, $442,000 wages less that loss leaves $129,000. TAXSIM applies 2025 NY law to $129,000 × 3.01137 / 3.10173 = $125,241.9553. Worksheet 3 gives .5048 and a nominal deduction of $34,952, against $34,951.61 with the continuous fraction. The $1 million loss and allowed-loss twin agree. This checks the projection convention, without assuming a 2026 NY statute.
* **611–616.** Transfers, a long loss capped at $3,000 under [IRC §1211(b)](https://www.law.cornell.edu/uscode/text/26/1211) and a business loss limited to $305,000 on [2024 Form 461 line 15](https://www.irs.gov/pub/irs-prior/f461--2024.pdf) each leave $125,002.49. The cent trial moves exact v35 from $35,000 to $34,999. Before regrouping the loss, 616 missed the trial tie and S was 7.14. After regrouping, all three exact controls give 607.14, including #440's schedule and recapture differences.
* **406–411.** Suppressing $10,000 of UI gives $70,000 recomputed AGI, a $7,000 medical floor and $1,000 deductible on the $8,000 step. The [2020 schedule](https://www.tax.ny.gov/pdf/2020/inc/it201i_2020.pdf#page=57) gives −$60.90, or −0.76%. For the cash cases option 51=3 retains expenses when the federal return takes the standard deduction. IDs 408 and 409 omit the gift, leaving $8,500 of mortgage. In 410 the $300 gift is added back to federal AGI of $69,700 under IT-558 A-003. In 411 the mortgage rises by $300 instead. Both leave $70,000 NYAGI, a $1,400 miscellaneous floor and $8,800 of itemized deductions. Automatic federal selection can instead clear the mortgage in 408–409, leaving v35 at zero (the #432 class).
* **2020 floors.** Both NY callers receive the same federal amount in the base and marginal trials. In `src/33ny77.for:606–613` the UI and gift addbacks now skip an item omitted by option 49. This prevents an omitted input from reentering the recomputation.

### Tolerance and input reach

The amount on each side of a ratio tie is in dollars. For Worksheet 2 compare the AGI excess with the half point times the subject deduction divided by .03. At the 80% cap the fraction is already exact. Worksheets 3 and 4 compare against the half point times $50,000. The code uses **64 × epsilon(1d0) × scale** solely to decide which side applies. It never adds that amount to a tax or AGI. It clamps negative excess to zero and keeps the $1 million and $10 million eligibility tests in both modes. The same code runs on the base and stepped passes.

| Amount | Inclusion in the scale and path |
|---|---|
| Wages | `src/taxsim.for:151–155,356–377` combines x(11) and x(12) in d(11). Count both and the absolute change at each of d(85) and d(86) in a joint trial. Suppressing 11 removes wages. Suppressing 85 or 86 after combination does not. |
| Dividends and interest | `taxsim.for:163–170` supplies d(12) with the artificial mill. Use federal c(4) less the surviving mill and d(14). Before 1987 the exclusion can leave no mill. In 1981 c(4) includes interest. Option 49=12 clears the modern offset. |
| Gains | Count d(68), d(70) and, when included, d(18), before offset. When the loss cap binds count only c(6). See `law87.for:225–230` and `19la.for:431–438`. |
| Self-employment | x(53) and x(54) become d(17), with the trial increment counted separately. Add d(211), d(214), d(212), d(215) for each spouse's business and professional income. See `taxsim.for:156–157,228–232`. |
| Schedule E | d(74–79) individually, d(213) S corporation and passive rent c(151) after its limit. Option 86 substitutes d(142) for Schedule E in 1987 onward. Option 89 puts x(3) and x(23) in d(211–212) and also adds them to x(17) in d(79), so count the actual additions at both destinations. See `taxsim.for:257–262` and `19la.for:460–472,521–544`. |
| Capped losses | Use the allowed business sum only. NY through 2021 includes wages and UI in the original limit at `misc.for:512–543`. Later law uses Form 461 and any separately allowed rental loss. For a binding limit, putting the disallowed amount back last in `19la.for:473–475` can lose part of a cent even though the gross loss no longer belongs in the scale. The NY calculation groups the limited amount before adding other income and keeps the federal adjustments. For mismatched older formulas it retains the supplied AGI. |
| Remaining income | c(78) for taxable unemployment, replaced by d(82) in NY 2020. Count d(19–24), d(72), d(224) where supplied, including pensions d(20) and nonprop d(21). Count computed c(17) adjustments including IRA and SE deductions, c(79) taxable Social Security and the cash and state exclusion adjustments where used. Raw Social Security d(91) does not go in again. |
| Worksheet 2 denominator | In addition to the federal scale, use elected tax, property d(51,54), mortgage d(56), allowed gifts c(23), d(53,66) and miscellaneous after its floor. Older federal paths include the moving expense, applicable tax d(55) or political contribution only in the years that use them. Exclude medical, casualty and c(236) from this denominator. |
| Omitted inputs | `src/nlaw.for:59–96` clears option 49 after payroll. A local NY copy clears that slot again, preserving the combined wage rule and the federal year. No blanket sum of the input array. Transfers d(41), rent paid d(160) and child care d(64) have no independent AGI term. A changed sales tax estimate or option 89 can transmit a value through a different line. |
| State-law dollars | `tcalc2.for:17,36` selects the shifted year. `statax.for:27–49` deflates c and the original dollar fields for a projection. Convert the later business slots, original CSV components and dividend offset to the same units. |

The 44 diagnostic California passes set 14, 18, 56, 57, 68, 70, 71, 79, 142, 211 and 212 individually to zero and then $1,000 under option 49. For every pair all of c(236–238) agreed and the caller received the original input. The ten-child pairs all had c(70) positive and c(143)=1. None of the childless pairs did. Option 86 selects 142 and option 89 exercises both parts of the subtraction in `invint.for:5–15`.

### New York worksheet and high-income boundary checks

The final source passed **102,480 direct checks, 11,648 CSV checks and 2,784 additional capped-loss CSV checks**. There were no scale mismatches, warnings or TWN errors. The two zero-tolerance controls failed 1,241 of 5,520 direct exact ties and 144 of 896 full CSV exact ties.

|Decision|Direct checks including sidesteps|Direct misses with zero allowance (1,104 exact ties each)|Full CSV checks|Additional capped-loss CSV checks|
|---|---:|---:|---:|---:|
|Worksheet 2|20,496|243|—|—|
|Worksheet 3|20,496|278|2,912|768|
|Worksheet 4|20,496|246|2,912|768|
|$1 million|20,496|242|2,912|768|
|$10 million|20,496|232|2,912|480|

I called `nyitemized` directly with a known payment. The annual matrix covered 2018–25, all internal statuses 1–7, both modes, and three mixtures of six incomes including review row 501. Each mixture ran with small amounts, then with $200,000,000.18 / −$500,000,000.45 / $300,000,000.27 and −$500,000,000.45 / $300,000,000.27 / $200,000,000.18 in pbusinc / pprofinc / scorp. Joint cases also included +$500,000,000.45 in psemp and −$500,000,000.45 in ssemp and the reverse. Equal and opposite pbusinc and sbusinc kept each spouse's net self-employment earnings and tax at zero. Those joint controls account for 10,080 direct checks, including 3,840 sidesteps, and 1,664 CSV checks.

I used the annual line 40 threshold + $100 with a $60,000 unprotected deduction ($3 / $60,000 = .00005), the first line 46 start + $25,002.50, $500,002.50, $1 million and $10 million. Each had ±$0.01 and ±0.5, 0.9, 1, 1.1 and 2 times the allowance as neighbors. The high-income tests used a $40,000 gift, $40,000 mortgage and $20,000 payment. The $1 million tests also hit Worksheet 2 at .24765 for 2022 separate filers and .19665 for 2023 heads. I added the $100,000 subject amount only to the Worksheet 2 scale.

The direct checks used two printed input scales, independent sums of magnitudes and a separate Decimal implementation of IT-196 using the annual sources above. The $0.00001 comparison margin on the deduction was used only for checking the final result. Both statutory and tie decisions were accepted within 48–80 epsilon times scale. Five cases at −1.1 allowances made the tie decision. All fell inside that permitted interval. The 71,760 direct boundary checks include exact ties and neighbors. The other 30,720 are sidesteps for every large-offset ±0.5, 0.9, 1 and 1.1 case, removing only the offsetting amounts while preserving exact AGI and the tested decision. The smaller magnitudes put every sidestep outside the interval and all gave the statutory result.

The CSV tests covered all four reachable statuses. Option 30 fixed income and sales tax paid to zero in exact mode. For default 91=1, sales tax could still apply. When needed I recovered payment from the displayed federal deductions less mortgage and gift, allowing $0.006 for printed precision. Full-path zero-allowance failures comprised 80 on Worksheet 3 and 64 on Worksheet 4. An arbitrary fixed state payment for a Worksheet 2 half is unavailable in CSV.

For capped-loss controls I varied pbusinc and scorp separately at losses of $10 million and $999,999,999,999 and adjusted interest to hold the decision at its threshold or one cent either side. The reference assumed TAXSIM's existing annual Form 461 limits, including wages inside New York's 2018–21 loss calculation. These check IT-196 under the supplied limits. The $10 million cliff controls use 2021–25 because the earlier federal loss treatment in these cases leaves no charitable deduction to distinguish the sides.

Both builds used double precision and zero initialization. The full CSV source SHA-256 starts `89ffe77e48e99b25`. I verified the direct routine against the live source apart from the print statement and linked `xndxa` and `eblf` from `src/misc.for`.

### Options, marginal steps and unused inputs

I varied options 49 (35 omitted slots), 86, 89, 30, 51=3 and 27, with steps of $0.001, $0.005, $0.01 and $1 on items 11, 12, 14, 17–24, 26, 47–61, 63, 65, 66, 68, 70–79, 82, 85 and 86. The matrix starts with the review rows, audit pairs and additional controls. It includes the earlier automatic-election versions of 408–411. Their final option 51=3 versions were tested separately. The 28,595 inputs per executable produced 28,595 outputs with zero TWN errors and no convergence warnings. The first two comparisons include explicit modes in the CSV. The last one overrides option 88 after reading the row. Counts compare printed numeric fields, combining signed zeros.

| Comparison | Any | F | S | Federal tax | State tax | v35 |
|---|---:|---:|---:|---:|---:|---:|
|live → candidate|6732|4776|3538|4253|4133|3973|
|initial merge before fixes → candidate|6861|4388|4548|4065|6480|6350|
|candidate → forced 88|7188|5067|3624|3454|5407|5458|

Round-5 changes by state and federal year were NY 1986 (354), NY 2017 (711), NY 2020 (1041), NY 2024 (2335), NY 2025 (2366), CA 2017 (54). All 54 California changes are option 49 cases. NY changes concern the AGI basis and omitted items, the tax-year split, the line 41 and 46 fractions or the 2025 charity rule. Federal amounts can follow the changed state payment. I compared numeric fields across all these options to check scope. The separate worksheets and fixed-AGI controls establish the legal comparisons.

The rate appendix covers 1,660 diagnostic passes, retaining the original option pairs. Its 0 mtr entries mean the default item 85. The 44 direct-suppression passes, v2 reproductions, mixed-year pairs, audit steps, and rate diagnostics produced no TWN messages.


**Consecutive cents.** All 224,000 v35 comparisons agreed to the printed cent with a separate IT-196 calculation. Each annual sweep (2018–25) used 100 consecutive wage cents and 100 consecutive business cents at 14 centers for single, joint, separate, head and dependent cases in both modes. The centers include the start and end of both $50,000 bands, near-endpoint and midpoint ties, the annual line 40 threshold and $100 above it, and both high-income cutoffs. I varied business around $100, below the SE tax floor. I first used zero payment for option 91=1 and got 83,338 differences. One pass still allows the elective sales deduction. Computing the payment independently from the NY row of the 2015 sales table with the annual price index in src/saletx.for:211,221–237 resolved all 83,338. The code under test was unchanged. Every batch returned the full input count, zero warnings and zero TWN errors.

**Unused inputs.** I ran probe_unused.py on 65 files in 13 groups with compatible headers, including every active CA and NY case file and all investment-interest cases. The extra $10 million and $1 trillion trials cover the excluded slots. I repeated the first four groups on the final build and separately reran the 55 new NY cases (7,095 records). Neither pair flagged any TIE-ABSORB, REACH, MIXED, OTHER or AT-TIE example. In both pairs, all output rows were present and TWN was zero.

| Main / candidate pair | Cases | Rows per build | Twins skipped because they already move the main base |
|---|---:|---:|---:|
| dece0afb | 3,961 | 519,849 | 179,765 |
| 6fd7a324 | 3,961 | 519,849 | 179,774 |

## Class-explained review rows

I reran each row with the original step. Columns f81, dece and live refer to the three main baselines. The last two TAXSIM columns show the current candidate in default and exact mode. For inputs that use both CSV option pairs I set option 88 in an otherwise identical diagnostic build. Law is at the precision shown.

| ID | Field | f81 | Prior PR | dece | PR on dece | Live | Delivered | 88 | Law | Issue or control |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
|25272|frate|-49.29|-48.22|-49.29|-48.22|-49.29|-48.22|-48.22|−49.04|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 2, maximum and alternative tax|
|25273|frate|-49.29|-48.22|-49.29|-48.22|-49.29|-48.22|-48.22|−49.04|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 2, maximum and alternative tax|
|25275|frate|-49.29|-48.22|-49.29|-48.22|-49.29|-48.22|-48.22|−49.04|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 2, maximum and alternative tax|
|25372|frate|-60.40|-59.25|-60.40|-59.25|-60.40|-59.25|-59.25|−59.25|Alimony controls|
|25276|frate|-60.40|-59.25|-60.40|-59.25|-60.40|-59.25|-59.25|−59.25|Alimony controls|
|25375|frate|-60.40|-59.25|-60.40|-59.25|-60.40|-59.25|-59.25|−59.25|Alimony controls|
|9917|frate|-37.68|-24.29|-37.68|-24.29|-37.68|-24.29|-24.29|−37.50|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 3, excess deductions|
|9918|frate|-69.34|-47.50|-69.34|-47.50|-69.34|-47.50|-47.50|−47.50|Alimony control|
|9913|fiitax|77226.00|72726.00|77226.00|72726.00|72712.50|72712.50|72712.50|77337.50|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 4, gain ceiling|
|9914|fiitax|77994.62|75385.00|77994.62|75385.00|75385.00|75385.00|75385.00|75385|Gain control|
|711|frate|-30.00|-31.00|-30.00|-31.00|-30.00|-31.00|-31.00|−30|Surcharge, draft below|
|712|frate|-30.00|-31.00|-30.00|-31.00|-30.00|-31.00|-31.00|−30|Surcharge, draft below|
|713|frate|-30.00|-30.00|-30.00|-30.00|-30.00|-30.00|-30.00|−30|Property tax controls|
|714|frate|-30.00|-30.00|-30.00|-30.00|-30.00|-30.00|-30.00|−30|Property tax controls|
|920|frate|-33.29|-33.40|-33.29|-33.40|-33.28|-33.29|-33.29|−33.29|[#315](https://github.com/PolicyEngine/taxsim/issues/315), repaired upstream|
|921|frate|-35.00|-35.14|-35.00|-35.14|-35.00|-35.14|-35.14|−35.14|No state payment|
|701|frate|-32.00|-35.80|-32.00|-35.80|-32.00|-35.80|-35.80|−24|[#371](https://github.com/PolicyEngine/taxsim/issues/371), surviving spouse|
|702|frate|-24.00|-24.00|-24.00|-24.00|-24.00|-24.00|-24.00|−24|Joint control|
|703|v35|33999.50|33999.00|33999.50|33999.50|33999.50|33999.50|33999.00|40000|[#371](https://github.com/PolicyEngine/taxsim/issues/371), surviving spouse|
|705|v35|40000.00|40000.00|40000.00|40000.00|40000.00|40000.00|40000.00|40000|Joint control|
|906|srate|-1.94|.94|-1.94|.94|-1.94|.94|.94|−1.49|[#463](https://github.com/PolicyEngine/taxsim/issues/463), IA|
|907|srate|-5.54|-1.49|-5.54|-1.49|-5.54|-1.49|-1.49|−1.49|Higher mortgage|
|908|srate|-8.75|-7.74|-8.75|-7.74|-8.75|-7.74|-7.74|−8.76|[#212](https://github.com/PolicyEngine/taxsim/issues/212), OR|
|911|srate|-9.90|-8.76|-9.90|-8.76|-9.90|-8.76|-8.76|−8.76|Single control|
|916|srate|-5.15|-4.58|-5.15|-4.58|-5.15|-4.58|-4.58|−5.16|[#463](https://github.com/PolicyEngine/taxsim/issues/463), VA|
|912|frate|-35.00|-38.80|-35.00|-38.80|-35.00|-38.80|-38.80|0|Passive rent|
|913|frate|-35.00|.00|-35.00|.00|-35.00|.00|.00|0|Wages control|

* **1972, 1973 and 1975.** The $70,000 wage-to-alimony transfer retains the $130,000 → $130,500 AGI path and avoids the earned-income ceiling. See the adjacent-years calculation below. For 1974, switching $400,000 to alimony in 9918 keeps $425,000 → $437,500. On 9917 the proper tax path is $71,415 → $52,665. Prematurely adding a $57,500 preference produces $59,271 at the second endpoint. See [1976 Act §301](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=31), [1974 Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1974.pdf) and [Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1974.pdf).
* **1976.** At $150,000 AGI the correct total is $75,680 − $180 + $1,837.50. The old code subtracted the credit twice in the minimum-tax offset. Main #241 repairs that part and leaves the alternative-tax ceiling wrong. Row 9914 retains $150,000 AGI by replacing $50,000 of long gain with $25,000 of taxable alimony. See [Reg. §1.1201-1](https://www.law.cornell.edu/cfr/text/26/1.1201-1), [Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1976.pdf#page=31) and [Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1976.pdf).
* **NIIT.** The old $10,000 line 9b cap gave $368.31 in place of $355.77. At $325,000 AGI with a $10,000 allowance and $11,043 step, the $3,320.19 regular saving plus correct NIIT gives −33.29%. The sidestep keeps the same AGI, allowance and step, removing the state payment. Live main already changed this limit. See [2025 Schedule A](https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf#page=7) and [Form 8960](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=17).
* **Surviving spouses.** `src/taxsim.for:223–227` converts this dependent case to head of household. At $245,000 AGI, a qualifying surviving spouse owes no NIIT under [IRC §1411(b)](https://www.law.cornell.edu/uscode/text/26/1411). At $180,002.50 NYAGI the first IT-196 reduction starts at $200,000. Joint returns 702 and 705 preserve the incomes and both applicable thresholds. See [2024 federal schedules](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=109) and [IT-196-I](https://www.tax.ny.gov/pdf/2024/inc/it196i_2024.pdf#page=20).
* **Iowa.** [2019 §422.9](https://www.legis.iowa.gov/docs/code/2019/422.9.pdf), [Schedule A](https://revenue.iowa.gov/media/2492/download?inline=#page=45) and [the table](https://revenue.iowa.gov/media/2444/download?inline=#page=5) yield $3,000 → $4,000 of deductions and $19,646 → $19,594 tax. Applying the inherited high-income cut leaves $600 → $1,600 below the $2,080 standard. A larger mortgage in 907 preserves $350,000 AGI, $1,000 allowable expense and $3,500 step while making itemization win.
* **Oregon.** At $146,000 the $145,000 cutoff bars the $4,125 subtraction. The lawful $128,000 → $127,000 taxable income saves $99 on $1,130. The single return holds AGI and the cutoff constant. See [2024 Table 4 and Chart S](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=15) and [OR-A line 16](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-a-inst_101-007-1_2024.pdf#page=4).
* **Virginia.** At $600,000 AGI the [2017 Virginia worksheet](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2017-form-760-instructions.pdf#page=19) and [Schedule A](https://www.irs.gov/pub/irs-prior/f1040sa--2017.pdf) protect investment interest. Ratios .191 and .193 give deductions $16,197 → $25,164 and tax $33,258 → $32,742. TAXSIM has no direct field for this proration. With main's unrounded gross-interest fraction at unchanged AGI and $10,000 step the reference gives $33,258.30 → $32,800.46, or −4.58%.
* **Input meaning.** Positive `otherprop` is treated as eligible royalties or nonqualified dividends for the limit. With $10,000 of passive rent and a separate portfolio loan in 912 the law allows zero. Main saves $3,500, this PR saves $3,880 and the wage replacement in 913 saves zero at unchanged $300,000 AGI. See [IRC §163(d)](https://www.law.cornell.edu/uscode/text/26/163), [Form 4952](https://www.irs.gov/pub/irs-prior/f4952--2024.pdf#page=3) and [Form 8960](https://www.irs.gov/pub/irs-prior/i8960--2024.pdf#page=14). For the historical controls `nonprop` is taxable alimony. Fellowships and refunds are ordinarily noninvestment income, and negative amounts can be IRA or other adjustments. The 2021 `dep17` interpretation is children under 18.


## Inherited, not changed

| ID | Field | f81 | Prior PR | dece | PR on dece | Live | Delivered | 88 | Law | Issue or control |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
|9901|v10|180000.00|180000.00|180000.00|180000.00|180000.00|180000.00|180000.00|170000|[#461](https://github.com/PolicyEngine/taxsim/issues/461), 1985 dividend alias|
|9901|frate|-50.00|-50.00|-50.00|-50.00|-50.00|-50.00|-50.00|−25|[#461](https://github.com/PolicyEngine/taxsim/issues/461)|
|9902|frate|-50.00|-25.00|-50.00|-25.00|-50.00|-25.00|-25.00|−25|Dividends removed|
|23|frate|-60.68|-60.68|-60.68|-60.68|-60.68|-60.68|-60.68|−59.93|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 1, 1971|
|227|frate|-38.06|-38.06|-38.06|-38.06|-38.06|-38.06|-38.06|−36.58|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 1|
|25273|fiitax|35530.00|35530.00|35530.00|35530.00|35530.00|35530.00|35530.00|36540|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 2|
|9920|fiitax|59271.00|59271.00|59271.00|59271.00|59271.00|59271.00|59271.00|52665|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 3|
|267|fiitax|77185.00|77185.00|77185.00|77185.00|77275.00|77275.00|77275.00|77275|[#212](https://github.com/PolicyEngine/taxsim/issues/212), fixed upstream [#241](https://github.com/PolicyEngine/taxsim/issues/241)|
|9915|fiitax|72726.00|72726.00|72726.00|72726.00|72712.50|72712.50|72712.50|77337.50|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 4|
|206|frate|.00|.00|.00|.00|.00|.00|.00|−20|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 5, AMT|
|207|frate|.00|.00|.00|.00|.00|.00|.00|−20|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 5, AMT|
|201|frate|.00|.00|.00|.00|.00|.00|.00|−20|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 5, AMT|
|208|frate|.00|.00|.00|.00|.00|.00|.00|−20|[#462](https://github.com/PolicyEngine/taxsim/issues/462) item 5, AMT|
|225|srate|-5.00|-5.00|-5.00|-5.00|-5.00|-5.00|-5.00|0|[#391](https://github.com/PolicyEngine/taxsim/issues/391), WI gross credit|
|226|srate|.00|.00|.00|.00|.00|.00|.00|−7.05|[#149](https://github.com/PolicyEngine/taxsim/issues/149) and [#391](https://github.com/PolicyEngine/taxsim/issues/391), MN omission|
|232|srate|-6.42|-6.42|-6.42|-6.42|-6.42|-6.42|-6.42|−9.30|[#266](https://github.com/PolicyEngine/taxsim/issues/266), CA|
|231|siitax|22643.02|22643.02|22643.02|22643.02|22643.02|22643.02|22643.02|24275|[#439](https://github.com/PolicyEngine/taxsim/issues/439), DC|
|228|siitax|22643.02|22643.02|22643.02|22643.02|22643.02|22643.02|22643.02|24275|[#439](https://github.com/PolicyEngine/taxsim/issues/439), DC|
|914|srate|-6.60|-6.60|-6.60|-6.60|-6.60|-6.60|-6.60|0|[#391](https://github.com/PolicyEngine/taxsim/issues/391), DE gross deduction|
|917|srate|-5.14|-5.14|-5.14|-5.14|-5.14|-5.14|-5.14|−5.73|[#463](https://github.com/PolicyEngine/taxsim/issues/463), VA|
|908|v36|123875.00|123875.00|123875.00|123875.00|123875.00|123875.00|123875.00|128000|[#212](https://github.com/PolicyEngine/taxsim/issues/212), OR|
|906|v35|600.00|600.00|600.00|600.00|600.00|600.00|600.00|3000|[#463](https://github.com/PolicyEngine/taxsim/issues/463), IA|
|403|srate|-.75|-.75|-.75|-.75|-.75|-.75|-.75|0|[#463](https://github.com/PolicyEngine/taxsim/issues/463), NY|

The 1985 option 49 omission leaves the alternate dividend copy intact. Entering zero directly in 9902 tests the same intended income. In 1983–86 the lawful AMT falls from $12,000 to $10,000. For California 220 and 232 the correct deduction starts at $10,000 and ends at $20,000. The 1976 credit error in 267 is included to distinguish the previous review from current main.

Additional annual sources for these controls follow.

[1976 Act §209](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=23) [1985 Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=43)

[1971 Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1971.pdf) [1971 maximum-tax rule](https://www.law.cornell.edu/cfr/text/26/1.1348-2) [1974 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1974.pdf) [1976 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1976.pdf)

[1983](https://www.irs.gov/pub/irs-prior/f6251--1983.pdf) [1984](https://www.irs.gov/pub/irs-prior/f6251--1984.pdf) [1985](https://www.irs.gov/pub/irs-prior/f6251--1985.pdf) [1986](https://www.irs.gov/pub/irs-prior/f6251--1986.pdf)

[2017 Wisconsin Schedule 1](https://www.revenue.wi.gov/taxforms2017through2019/2017-form1.pdf#page=5) [2017 Minnesota §290.01](https://www.revisor.mn.gov/statutes/2017/cite/290.01) [2024 Schedule CA](https://www.ftb.ca.gov/forms/2024/2024-540-ca-instructions.html) [2024 D-40](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2024_D40_Booklet_062325.pdf#page=17)


<details>
<summary>Runnable inherited rows, adverse examples and sidesteps</summary>

```csv
taxsimid,year,state,mstat,page,pwages,nonprop,mortgage,stcg,ltcg,idtl,mtr,opt1,opt1v,opt2,opt2v,intrec,proptax,otherprop,dividends,ui
25272,1972,0,1,40,110000,0,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
25273,1973,0,1,40,110000,0,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
25275,1975,0,1,40,110000,0,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
25276,1973,0,1,40,40000,70000,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
9917,1974,0,1,40,400000,0,270000,0,50000,2,57,51,2,52,50000,0,0,0,0,0
9918,1974,0,1,40,0,400000,270000,0,50000,2,57,51,2,52,50000,0,0,0,0,0
9913,1976,0,1,40,0,70000,10000,30000,100000,2,57,51,2,52,35000,0,0,0,0,0
9914,1976,0,1,40,0,95000,10000,30000,50000,2,57,51,2,52,35000,0,0,0,0,0
711,1991,0,1,40,147000,0,0,0,0,2,57,51,2,52,3000,3000,37000,0,0,0
712,1992,0,1,40,152250,0,0,0,0,2,57,51,2,52,3000,3000,36500,0,0,0
713,1991,0,1,40,147000,0,0,0,0,2,57,51,2,52,3000,3000,38500,0,0,0
714,1992,0,1,40,152250,0,0,0,0,2,57,51,2,52,3000,3000,38000,0,0,0
920,2025,33,1,40,315000,0,30000,0,0,2,57,51,2,52,11043,10000,0,0,0,0
921,2025,0,1,40,315000,0,30000,0,0,2,57,51,2,52,11043,10000,0,0,0,0
906,2019,16,1,40,349000,0,3000,0,0,2,57,51,2,52,3500,1000,0,0,0,0
907,2019,16,1,40,349000,0,10000,0,0,2,57,51,2,52,3500,1000,0,0,0,0
908,2024,38,6,40,145000,0,18000,0,0,2,57,51,2,52,1130,1000,0,0,0,0
911,2024,38,1,40,145000,0,18000,0,0,2,57,51,2,52,1130,1000,0,0,0,0
916,2017,47,1,40,591000,0,20000,0,0,2,57,51,2,52,10000,9000,0,0,0,0
555,2025,33,1,40,8000000,0,0,0,0,2,58,91,1,52,100000,0,0,0,0,0
912,2024,0,1,40,290000,0,25000,0,0,2,57,51,2,52,10000,0,0,10000,0,0
913,2024,0,1,40,300000,0,25000,0,0,2,57,51,2,52,10000,0,0,0,0,0
9901,1985,0,1,40,170000,0,10000,0,0,2,57,49,12,52,20000,0,0,0,10100,0
23,1971,0,1,40,100000,0,8000,0,0,2,57,51,2,52,40000,0,0,0,0,0
227,1971,0,1,40,47675,0,7000,0,0,2,57,51,2,52,36000,0,0,0,0,0
9920,1974,0,1,40,400000,25000,320000,0,25000,2,57,51,2,52,50000,0,0,0,0,0
267,1976,0,6,40,140000,0,8000,0,0,2,57,51,2,52,5000,0,0,0,0,0
9915,1976,0,1,40,0,100000,10000,0,100000,2,57,51,2,52,35000,0,0,0,0,0
206,1983,0,1,40,80000,0,0,0,0,2,57,51,2,52,10000,10000,60000,0,0,0
207,1984,0,1,40,80000,0,0,0,0,2,57,51,2,52,10000,10000,60000,0,0,0
201,1985,0,1,40,80000,0,0,0,0,2,57,51,2,52,10000,10000,60000,0,0,0
208,1986,0,1,40,80000,0,0,0,0,2,57,51,2,52,10000,10000,60000,0,0,0
225,2017,50,1,40,90000,0,20000,0,0,2,57,51,2,52,10000,0,3000,0,0,0
226,2017,24,1,40,90000,0,20000,0,0,2,57,51,2,52,10000,10000,0,0,0,0
232,2024,5,1,40,230000,0,10000,0,0,2,57,51,2,52,10000,10000,0,0,0,0
231,2024,9,1,40,300000,0,0,0,0,2,57,51,2,52,10000,0,0,0,0,0
228,2024,9,1,60,298000,0,0,0,0,2,57,51,2,52,10000,2000,0,0,0,0
914,2024,8,1,40,300000,0,20000,0,0,2,57,51,2,52,10000,0,0,0,0,0
917,2017,47,1,40,591000,0,20000,0,0,2,57,51,2,52,9000,9000,0,0,0,0
403,2020,33,1,40,70000,0,20000,0,0,2,61,51,2,52,8100,0,0,0,0,10000
25372,1972,0,1,40,40000,70000,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
25375,1975,0,1,40,40000,70000,44750,0,40000,2,57,51,2,52,26000,0,0,0,0,0
9902,1985,0,1,40,170000,0,10000,0,0,2,57,49,12,52,20000,0,0,0,0,0
```

```csv
taxsimid,year,state,mstat,page,depx,age1,pwages,intrec,mortgage,idtl,mtr,opt1,opt1v,opt2,opt2v
701,2024,0,5,40,1,10,235000,10000,30000,2,57,51,2,52,10000
702,2024,0,2,40,1,10,235000,10000,30000,2,57,51,2,52,10000
703,2024,33,5,40,1,9,180002.50,0,40000,2,57,51,2,52,10000
705,2024,33,2,40,1,9,180002.50,0,40000,2,57,51,2,52,10000
```

</details>

## Paired sample and legal checks

I regenerated seed 392359 using the Python generator and annual worksheets in the round-3 report at `443ba318f`. The only change to the early worksheet was to apply the earned-income overlap rule in 1972 as well, under Regulation §1.1348-2(a). Each year from 1960 to 2025 contributes 408 pairs. Starting in 1977, there are eight pairs per state code 1–51. One record steps item 57 and the other steps one of 85, 14, 12, 56, 68 or 70. Steps are $1,000, $5,000, $10,000, $20,000 or $50,000. All numeric output columns were compared at printed precision, treating signed zeros alike. F and S are federal and state rates. Field counts refer only to item 57 and can overlap.

| Pair of builds | Item 57 changed / 26,928 | Controls changed / 26,928 | F | S | Federal base | State base |
|---|---:|---:|---:|---:|---:|---:|
| f81a9d6c → 26cd5490, same code as fcbc479 | 13,456 | 650 | 13,156 | **6,805** | 74 | 23 |
| f81a9d6c → dece0afb, #457 alone | 1,799 | 1,929 | 81 | 3 | 364 | 28 |
| dece0afb → proposed changes on that base | 13,453 | 649 | 13,156 | **6,805** | 77 | 20 |
| 6fd7a324 → actual merged build | 13,441 | 620 | 13,145 | **6,802** | 65 | 20 |
| dece0afb → proposed changes on that base, option 88 | 13,456 | 658 | 13,156 | **6,805** | 78 | 23 |
| 6fd7a324 → actual merged build, option 88 | 13,444 | 629 | 13,145 | **6,802** | 66 | 23 |

The 6,806 figure does not reproduce. Moving the comparison from the requested pin to the live merge removes four Utah state-rate changes (19944, 20350, 22793 and 23201, #143) and adds Delaware 26169 (#299). Each main logged 10 convergence warnings and each candidate logged 8. All sample batches had zero `Error in TWN` lines.

The sample uses both option fields. I compiled diagnostic copies with the run default for option 88 set to one so the deduction election and variable dollar step stayed unchanged. The two-option CSV format can exercise the same combination directly on the 21,500 records with automatic selection by replacing option 51=0 with 88=1. All 21,500 matched the diagnostic output byte for byte on both mains and both corrected builds. On that subset, option 88 changed 5,315 item records and 218 controls between the pinned builds, 5,313 and 208 on live. Both pairs changed 2,724 state rates. The displayed rates in all 28 class records and 24 sidestep records below were identical in both modes. With option 88 the same component and class checks give **21 adverse IDs on the requested pin and 18 on live**. Both add only 24336. Its printed deduction exposes a two-cent state tax increase through #440. The full 2013–25 federal rate and base comparison in this mode again found the same eight rates and one base tax. The separate stepped-tax check on 26392 still fails only on the pin.

The adverse count is the union of unique seed IDs with at least one tested field farther from the law than that build’s own main, excluding differences within half a displayed cent or half a rate unit in the last place. It includes the trial check and the separate Iowa, Alabama and Florida reconstructions. It excludes the extra fixtures, small steps, option changes and passive-rent sensitivity. These are component references. They do not reconstruct every tax, credit or payment on all 53,856 records.

* The checks identified **21 IDs** on the earlier pair, **20** on the requested pin and **17** on the live pair. The default smoothing change removes 24336. The additional main commits resolve 6568 and 6623 (#241) and 26392 (#143). All remaining examples have a class and a sidestep below. **No adverse ID remains unexplained in the tested fields.**
* The 1972–76 tax calculation on 2,040 pairs and 2018–25 California and New York calculations on 128 pairs found 14 adverse fields in nine IDs on the earlier pair, ten fields in eight IDs on the pinned pair and seven fields in six IDs on live. I reused the independent Form 4625, Form 4726, Schedule D, Schedule CA, FTB 3526, IT-196 and IT-201 calculations. The 2013–25 federal check compares standard and itemized trials, with the payment from forced itemization. Eight adverse rates and one base tax remain in this screen on live. Florida uses a separate optional-sales-table calculation.
* Instrumented copies of the builds recorded the chosen federal trial, actual itemization, AGI, deductible interest, paid taxes, AMTI, NIIT and federal liabilities before and after the step. On the live candidate, the §163(d) worksheet matched all 26,333 observable item-57 steps. The selected standard trial cleared the expense on 595 more, including 443 with a positive limit. All 1,632 AMTI endpoints in 1991–92 agree to half a cent using the observed AGI less the mill and the chosen deductions. In 2013–25, 10,552 of 10,608 NIIT endpoints agree given traced income and payments. The 56 misses reconcile with the premature loss floor. The pinned candidate has 52 additional misses on 29 dependent returns in 2021–25. Replacing only the $1,000 Schedule E loss with zero in the NIIT reference reproduces all 52. The live comparison includes the #143 corrections. Forms [4952](https://www.irs.gov/pub/irs-prior/f4952--2025.pdf), [6251 for 1991](https://www.irs.gov/pub/irs-prior/i6251--1991.pdf#page=6), [6251 for 1992](https://www.irs.gov/pub/irs-prior/i6251--1992.pdf#page=6) and [8960](https://www.irs.gov/pub/irs-prior/f8960--2025.pdf) give the relevant lines.
* Of 6,802 changed S rates on live, 2,724 used automatic federal selection. The candidate itemized twice on 2,494, took standard twice on 118 and switched to itemization on 112. Federal itemization status changed between builds on 119, all with a different stepped federal tax. The selected trial changed on 130 because the “standard” trial can itself itemize. Three separate automatic cases changed federal base tax (13012, 13414 and 26782), all itemizing twice. The 2013–25 trial reference found no remaining adverse stepped liability among the changed choices. On the pinned pair, only 26392 worsened.
* I assumed qualified dividends in the dividend field, qualifying royalties or nonqualified dividends for positive `otherprop`, otherwise deductible expenses, no investment election and liability as payment when no external amount is available. In a separate sensitivity run, 7,577 item-57 rows had positive `otherprop`. I changed only the contribution to portfolio income to zero, as for passive rents, holding AGI fixed. **137 IDs** are farther from that scenario than live main (126 federal rates and 13 state, two overlaps). This includes all 138 fields in round 4 and adds 6734 F. The final table lists each field. This is a conditional sensitivity, without an independent valuation of the rest of the return.

### Independent New York sample

Separate PRNG seeds targeted the new rules. I checked the annual [NY Tax Law §615](https://www.nysenate.gov/legislation/laws/TAX/615) computation against IT-196-I for [2018](https://www.tax.ny.gov/pdf/2018/inc/it196i_2018.pdf), [2019](https://www.tax.ny.gov/pdf/2019/inc/it196i_2019.pdf), [2020](https://www.tax.ny.gov/pdf/2020/inc/it196i_2020.pdf), [2021](https://www.tax.ny.gov/pdf/2021/inc/it196i_2021.pdf), [2022](https://www.tax.ny.gov/pdf/2022/inc/it196i_2022.pdf), [2023](https://www.tax.ny.gov/forms/html-instructions/2023/it/it196i-2023.htm), [2024](https://www.tax.ny.gov/pdf/2024/inc/it196i_2024.pdf) and [2025](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf). There were 3,584 records across both modes and 1,536 distinct returns. Against its own main, the earlier head had 159 adverse IDs in each mode. Each corrected candidate has **15 adverse IDs in default mode and zero under option 88**.

* Seed 392005 covered 1,024 single, dependent, separate and joint returns between the line 46 threshold and the top of the first $50,000 phase-out, half constructed at exact half points. The reference is mortgage plus real-estate tax multiplied by one minus 25% of the worksheet fraction. In option 88 that fraction is half-up to four places. The earlier head applied the printed calculation in both modes, matching printed law for all 1,024. On each corrected pair, all 1,024 option 88 values still match to half a cent. Default values match the continuous reference on all 1,024 and differ from the printed form on 1,020. Of 120 changed default deductions, **15 move one cent farther from printed law**. Main’s $0.001 extra AGI happened to bring its continuous result one displayed cent closer. Switching on option 88 at identical income and expenses resolves each one.
* Seed 392079 combined federal 2017 with all eight state years on 256 returns below the adjustment threshold. Mortgage plus property tax is the lawful state deduction. The earlier head missed all 256 in each mode, moving 159 farther in each mode. Both corrected candidates give the lawful amount on all 512 records, fixing 158 in each mode.
* Seed 392057 tested 256 single and separate returns with $157,700–$159,899 of AGI and positive or zero eligible interest. Both +$0.01 and +$1 on item 57, in both modes, gave the intended deduction and rate on all 1,024 records. The cap allows the whole increment or zero. With full recapture and a 25% adjustment the lawful S is zero or −75% of the applicable bracket. The percentages by year are −4.9275, −4.8675, −4.8075, −4.7475, −4.6875, −4.50, −4.50 and −4.50. Both the pinned and live comparisons change 344 rates with zero adverse results. See IT-201-I line 39 worksheets for [2018](https://www.tax.ny.gov/pdf/2018/inc/it201i_2018.pdf#page=59), [2019](https://www.tax.ny.gov/pdf/2019/inc/it201i_2019.pdf#page=59), [2020](https://www.tax.ny.gov/pdf/2020/inc/it201i_2020.pdf#page=59), [2021](https://www.tax.ny.gov/pdf/2021/inc/it201i_2021.pdf#page=54), [2022](https://www.tax.ny.gov/forms/html-instructions/2022/it/it201i-2022.htm), [2023](https://www.tax.ny.gov/forms/html-instructions/2023/it/it201i-2023.htm), [2024](https://www.tax.ny.gov/forms/html-instructions/2024/it/it201i-2024.htm) and [2025](https://www.tax.ny.gov/pdf/2025/inc/it201i_2025.pdf#page=36).

<details>
<summary>Six seeded base-tax examples due to #457 and the existing dividend offset</summary>

For these six returns the earlier main and candidate agree. Both subsequent pairs also agree with each other. Changing only precision exposes the artificial dividend in `src/law60.for`. Including the extra $0.001 in the worksheet as a substitution reproduces each later printed cent. The tax worksheet should exclude that dividend. This is related to #456 and distinct from the qualified-dividend treatment there.

| ID | Earlier pair | Both later pairs | Annual worksheet | With internal mill |
|---|---:|---:|---:|---:|
|5224|85,300.89|85,300.90|85,300.894462|85,300.895134|
|5414|25,551.19|25,551.20|25,551.194411|25,551.195009|
|5453|44,590.17|44,590.18|44,590.174400|44,590.175076|
|6512|60,071.85|60,071.86|60,071.854511|60,071.855143|
|6635|31,643.40|31,643.41|31,643.404434|31,643.405011|
|6857|40,178.65|40,178.66|40,178.654413|40,178.655088|

```csv
taxsimid,year,state,mstat,page,pwages,swages,intrec,dividends,stcg,ltcg,otherprop,mortgage,proptax,otheritem,idtl,mtr,opt1,opt1v,opt2,opt2v
5224,1972,0,2,40,143436,17050,15000,4000,7500,0,2000,10000,0,0,2,57,51,0,52,50000
5414,1973,0,1,26,64400,0,15000,4000,-2000,0,0,10000,12000,0,2,57,51,0,52,50000
5453,1973,0,1,58,84180,0,0,12000,7500,8000,0,0,12000,0,2,57,51,0,52,20000
6512,1975,0,2,40,94886,25375,2000,12000,7500,2000,0,10000,0,0,2,57,51,0,52,1000
6635,1976,0,2,58,60910,11496,1000,500,-2000,2000,9000,0,0,0,2,57,51,0,52,20000
6857,1976,0,1,26,80682,0,0,12000,0,0,-1000,0,0,2000,2,57,51,3,52,10000
```

</details>

<details>
<summary>Default deductions one cent farther from printed law in seed 392005</summary>

The first three result columns use the historical, pinned and live pairs above. In each candidate, column `v35` is within half a cent of the applicable formula. The sidestep changes only option 88, holding every dollar input and the exact AGI fixed.

| ID | Earlier pair | Requested pin | Live pair | Smooth formula | Printed formula | Live candidate at 88 |
|---|---:|---:|---:|---:|---:|---:|
|50005 | 36811.88 → 36811.45 | 36811.88 → 36811.89 | 36811.88 → 36811.89 | 36811.8850578 | 36811.4464 | 36811.45|
|50082 | 36803.67 → 36803.17 | 36803.67 → 36803.68 | 36803.67 → 36803.68 | 36803.6750625 | 36803.174625 | 36803.17|
|50104 | 54884.52 → 54883.83 | 54884.52 → 54884.53 | 54884.52 → 54884.53 | 54884.5250625 | 54883.828125 | 54883.83|
|50221 | 34825.97 → 34825.49 | 34825.97 → 34825.98 | 34825.97 → 34825.98 | 34825.97520005 | 34825.48885 | 34825.49|
|50244 | 58914.72 → 58913.98 | 58914.72 → 58914.73 | 58914.72 → 58914.73 | 58914.7251000 | 58913.978200 | 58913.98|
|50248 | 35264.59 → 35264.11 | 35264.59 → 35264.60 | 35264.59 → 35264.60 | 35264.5950500 | 35264.11020 | 35264.11|
|50367 | 33351.82 → 33351.55 | 33351.82 → 33351.83 | 33351.82 → 33351.83 | 33351.8250564 | 33351.5484 | 33351.55|
|50382 | 51000.03 → 50999.34 | 51000.03 → 51000.04 | 51000.03 → 51000.04 | 51000.0350250 | 50999.3448 | 50999.34|
|50472 | 46886.01 → 46885.37 | 46886.01 → 46886.02 | 46886.01 → 46886.02 | 46886.0151375 | 46885.367925 | 46885.37|
|50614 | 33641.09 → 33640.62 | 33641.09 → 33641.10 | 33641.09 → 33641.10 | 33641.0951500 | 33640.6200 | 33640.62|
|50639 | 45433.95 → 45433.70 | 45433.95 → 45433.96 | 45433.95 → 45433.96 | 45433.9551554 | 45433.703525 | 45433.70|
|50775 | 58130.58 → 58129.96 | 58130.58 → 58130.59 | 58130.58 → 58130.59 | 58130.585100 | 58129.960500 | 58129.96|
|50834 | 47309.74 → 47308.98 | 47309.74 → 47309.75 | 47309.74 → 47309.75 | 47309.7452125 | 47308.9791 | 47308.98|
|50874 | 31393.90 → 31393.39 | 31393.90 → 31393.91 | 31393.90 → 31393.91 | 31393.9050375 | 31393.385675 | 31393.39|
|50925 | 28901.89 → 28901.45 | 28901.89 → 28901.90 | 28901.89 → 28901.90 | 28901.8951125 | 28901.44675 | 28901.45|

```csv
taxsimid,year,state,mstat,page,pwages,intrec,proptax,mortgage,idtl,mtr,opt1,opt1v,opt2,opt2v
50005,2018,33,1,40,131322.04,4196,6572,38189,2,57,51,2,88,0
50005,2018,33,1,40,131322.04,4196,6572,38189,2,57,51,2,88,1
50082,2018,33,6,40,112738.50,3404,957,39078,2,57,51,2,88,0
50082,2018,33,6,40,112738.50,3404,957,39078,2,57,51,2,88,1
50104,2018,33,8,19,102009.50,1113,13641,42114,2,57,51,2,88,0
50104,2018,33,8,19,102009.50,1113,13641,42114,2,57,51,2,88,1
50221,2019,33,6,40,124491.59,2936,8418,31943,2,57,51,2,88,0
50221,2019,33,6,40,124491.59,2936,8418,31943,2,57,51,2,88,1
50244,2019,33,8,19,100631.50,2171,12494,47258,2,57,51,2,88,0
50244,2019,33,8,19,100631.50,2171,12494,47258,2,57,51,2,88,1
50248,2019,33,8,19,116624.50,1543,1146,37642,2,57,51,2,88,0
50248,2019,33,8,19,116624.50,1543,1146,37642,2,57,51,2,88,1
50367,2020,33,8,19,138230.66,228,7956,33336,2,57,51,2,88,0
50367,2020,33,8,19,138230.66,228,7956,33336,2,57,51,2,88,1
50382,2020,33,8,19,112881.50,2396,5849,49369,2,57,51,2,88,0
50382,2020,33,8,19,112881.50,2396,5849,49369,2,57,51,2,88,1
50472,2021,33,6,40,115866.50,3026,7778,43999,2,57,51,2,88,0
50472,2021,33,6,40,115866.50,3026,7778,43999,2,57,51,2,88,1
50614,2022,33,8,19,122224.50,773,8380,29632,2,57,51,2,88,0
50614,2022,33,8,19,122224.50,773,8380,29632,2,57,51,2,88,1
50639,2022,33,8,19,123869.04,2795,12971,39452,2,57,51,2,88,0
50639,2022,33,8,19,123869.04,2795,12971,39452,2,57,51,2,88,1
50775,2024,33,1,40,113104,759,14964,47496,2,57,51,2,88,0
50775,2024,33,1,40,113104,759,14964,47496,2,57,51,2,88,1
50834,2024,33,6,40,141435.50,4182,12150,49139,2,57,51,2,88,0
50834,2024,33,6,40,141435.50,4182,12150,49139,2,57,51,2,88,1
50874,2024,33,8,19,147274.50,1608,5660,35889,2,57,51,2,88,0
50874,2024,33,8,19,147274.50,1608,5660,35889,2,57,51,2,88,1
50925,2025,33,1,40,138149.5,698,1107,34762,2,57,51,2,88,0
50925,2025,33,1,40,138149.5,698,1107,34762,2,57,51,2,88,1
```

</details>


### Classification of sample and round-4 exceptions

Each column compares a parent with a descendant built with the same precision. F and S are percentage rates. The control shares the base tax when two items appear. A test with a different CSV value keeps the indicated decision amount fixed. A substitution replaces only an internal quantity that has no input field. The last column gives the resulting rate or amount on the live candidate and on the independent sidestep calculation. Single numbers in that column mean the two agree at output precision. Numerals in parentheses after “side” are row numbers in the sidestep block.

| ID, item, field | f81a9d6c → fcbc479 source | dece0afb → corrected on dece0afb | 6fd7a324 → merged candidate | Law | Class and fixed-amount check |
|---|---|---|---|---|---|
|5003, 57 F|−33.26 → −33.10|−33.26 → −33.10|−33.26 → −33.10|−33.32170|Half the residual long loss. At lawful AGI $55,813, side 1 gives −33.32. At simulated $55,563, side 2 gives −33.10.|
|5733, 70 F|25.35 → 26.25|25.35 → 26.25|25.35 → 26.25|25|Same loss rule. Side 3 preserves $205,346 → $210,346 and gives 25. Side 4 preserves $205,096 → $210,346 and gives 26.25.|
|6568, 56 F|−55.59 → −55.89|−55.59 → −55.89|−52.77 → −52.77|−52.77818|#241 resolved the missing 1976 excess-deduction preference. At $76,833, substituting the continuous table gives −52.77. Also omitting $1,560.03 minimum tax gives −55.89 on the pinned build.|
|6623, 57 and 70 fiitax|21,945.13 → 21,845|21,945.13 → 21,845|21,935 → 21,935|21,935|#212 separate credit, fixed by #241. At $76,225, $22,025 less $90 gives $21,935. Substitute $180 for the pinned build to get $21,845.|
|23319, 57 F|−35 → −38.80|−35 → −38.80|−35 → −38.80|−36.79|NIIT loss floor. Side 15 at $326,039 gives −38.80.|
|23875, 57 F|−32 → −32.13|−32 → −32.13|−32 → −32.13|−31.58|Same. Side 16 at $196,646 gives −32.13.|
|24109, 57 S|−6.20 → −1.32|−6.20 → −1.32|−6.20 → −1.32|−4.4175|#266. At $369,698 substitute the inflated California base $18,163.60. 9.3% on $21,000 less that base over $20,000 gives −1.32.|
|24288, 57 F|−32 → −35.80|−32 → −35.80|−32 → −35.80|−30.67206|Montana deduction trial, #432 and #236 excess tax subtraction. Side 19 at $179,237 gives −30.67.|
|24336, 57 and 85 siitax and staxbc|7,720.54 → 7,720.56|7,720.54 → 7,720.54|7,720.54 → 7,720.54|7,720.43491|#440 and IT-196 rounding. At $140,743 substitute continuous recapture and base. With default deduction $19,110.84 this gives $7,720.54. With printed $19,110.60 it gives $7,720.56.|
|24604, 57 S|−8.95 → −14.34|−8.95 → −14.34|−8.95 → −14.34|−4.68|Iowa trial (#432), mixed deductions, allocation and tax table. Side 6 preserves $204,698 and the $6,000 limit. $9,626 → $9,162 gives −4.64.|
|24739, 12 S|7 → 6.93|7 → 6.93|7 → 6.93|9.771874|#440. At $345,048 → $365,048 substitute full NY recapture and continuous IT-196 fractions. $22,360.40 → $23,745.95 gives 6.93.|
|25555, 57 S|−0.19 → 0|−0.19 → 0|−0.19 → 0|−3.080289|#330, #351 dependent standard. Side 20 at $352,125 substitutes a single nondependent and gives −0.98.|
|25861, 57 F|−32 → −32.14|−32 → −32.14|−32 → −32.14|−31.95|NIIT loss floor. Side 17 at $418,354 gives −32.14.|
|26159, 57 F|−51.08 → −54.88|−51.08 → −54.88|−51.08 → −54.88|−38.80|Colorado overlapping addbacks, #431 mechanism. Side 23 at $365,908 gives −38.80.|
|26184, 57 F|−35 → −38.80|−35 → −38.80|−35 → −38.80|0|#439, D.C. subtracts its own tax. Side 24 at $342,501 gives 0.|
|26392, 57 stepped federal tax|41,383.70 → 41,979.62|41,383.70 → 41,979.62|41,069.82 → 41,659.62|41,659.62|#353 loss limit, fixed by #143. Sides 12 and 13 at legal AGI $214,516 give $41,659.62. Side 14 preserves the pinned build’s $215,516 and gives $41,979.62.|
|26522, 57 F and S|−1.04 → 1.39 and −5.95 → −6.07|−1.04 → 1.39 and −5.95 → −6.07|−1.04 → 1.39 and −5.95 → −6.07|0 and −5|Alabama trial (#432) and table feedback. Side 8 at $125,508 gives 0 and −5.|
|26597, 57 F|−27.05 → −30.85|−27.05 → −30.85|−26.69 → −30.49|−11.92|#441 Florida optional sales estimate. Side 9 at age 60 preserves $334,961 and gives −38.80. #143 removed the NIIT sales allocation in the live builds.|
|26777, 57 F|−20.85 → −20.79|−20.85 → −20.79|−20.85 → −20.79|−20.90|Printed tables. At $84,260 substitute continuous tax, saving 22% of $945 over $1,000 for −20.79.|
|26780, 57 and 56 v35|3,351.68 → 0|3,351.68 → 0|3,351.68 → 0|3,750|#432 standard trial. Sides 21 and 22 at $165,815 retain $5,000 mortgage and give $3,750.|
|26784, 57 and 56 fiitax and v28|232.49 → 230.59|232.49 → 230.59|232.49 → 230.59|833|#369 senior deduction and both tax tables. At $40,747 substitute $441.115 NY tax, $6,000 senior deduction and continuous tax. This gives $230.59. Sides 10 and 11 at age 60 give $830.59 with the same table substitution.|
|26784, 57 and 56 v18 and v19|4,324.88 → 4,305.89 and 432.49 → 430.59|same|same|10,307 and 1,033|Same substitutions. $40,747 less $30,000, $441.115 and $6,000 gives $4,305.885. 10% gives $430.59.|
|220, fixture 57 S|−7.31 → −4.94|−7.31 → −4.94|−7.31 → −4.94|−7.15|#266. At $240,000 substitute missing SALT restoration. Tax moves $18,198.14 → $17,556.08, giving −4.94 on $13,000.|
|218, fixture 57 F|−22 → −0.44|−22 → −0.44|−22 → −0.44|−22|Federal tax table. At $95,000 with a $1 allowance, substituting the schedule saves 22 cents on a $50 step for −0.44.|

For the extra small steps ($0.001, $0.005, $0.01, $1) the NY table keeps 26779 at $1,525 and 26784 at $440 before rebate, hence S = 0. Their default main → candidate S rates are −5.21 → −5.50 and −4.31 → −4.50. Substitution of NY’s continuous brackets at unchanged AGIs $52,707 and $40,747 gives −5.50 and −4.50. The $1 step on 26777 crosses the federal $68,450 band, saving $11 or −1,100% before display clipping. Substitution of the federal schedule and NY integrated base gives −20.79% in default mode. The extra probes are separate from the original sample count.

The live candidate gives the same percentages for +$0.01 and +$1 in default and option 88, also at +$0.001 and +$0.005. The table uses the exact amount to identify a band. Filing whole dollars can put the sub-dollar step in another band.

| ID | F / S at all four steps in both modes | Federal / state base tax at 88 | Law F / S +$0.01 | Law F / S +$1 |
|---|---:|---:|---:|---:|
|218|−22 / 0|11,553.00 / 0|−110,000 / 0|−1,100 / 0|
|26777|−20.79 / −5.50|9,973.15 / 3,659.30|0 / −5.50|−1,100 / −5.50|
|26779|−11.34 / −5.50|3,263.47 / 1,323.89|0 / 0|0 / 0|
|26784|−9.55 / −4.50|230.59 / 241.12|0 / 0|0 / 0|

#### How to reproduce the reference values

* **Early returns.** [1969 Act §§221, 513 and 804](https://www.govinfo.gov/content/pkg/STATUTE-83/pdf/STATUTE-83-Pg487.pdf), [Reg. §1.1348-2](https://www.law.cornell.edu/cfr/text/26/1.1348-2), [1972 Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1972.pdf#page=26) and [1974 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1974.pdf) give a $250 loss in 5003 and $750 in 5733. Tax falls $16,777.80 → $116.95 in the first and rises $82,983 → $85,483 in the second. Apply half of residual long-term losses before the annual limit. [1976 Act §§209, 301, 401 and 501](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf), [1976 Form 4625](https://www.irs.gov/pub/irs-prior/f4625--1976.pdf) and [1976 table and Schedule Y](https://www.irs.gov/pub/irs-prior/i1040--1976.pdf#page=29) give $31,633.12 → $5,244.03 for 6568. The schedule instead of the table adds $3.37 at the step.
* **NIIT.** Under [IRC §1411 and Reg. §1.1411-4(f)](https://www.law.cornell.edu/cfr/text/26/1.1411-4), net the deductible Schedule D loss against Schedule E before flooring gross investment income. See Forms 8960 for [2017](https://www.irs.gov/pub/irs-prior/f8960--2017.pdf), [2018](https://www.irs.gov/pub/irs-prior/f8960--2018.pdf) and [2023](https://www.irs.gov/pub/irs-prior/f8960--2023.pdf). The three gross sums should be $500, $7,500 and $8,500. The premature floor produces $2,000, $9,000 and $9,000. The probes move $2,000, $1,500 and $500 from wages to the gain fields to eliminate the loss, preserving AGI and the deductible-interest limits. In 26597 the [2025 Schedule A optional table](https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf#page=13) gives $1,582 at family size one with no local or special purchases. Itemizing over the $17,350 standard saves $232 × 35% plus $38 NIIT. Substitute main’s $2,112.53 estimate to obtain −30.49%. Also deducting sales tax from gross investment income gives −30.85% on the older builds. [2025 Form 8960 instructions, line 9b](https://www.irs.gov/pub/irs-prior/i8960--2025.pdf#page=17) apply.
* **Trial and allocation differences.** [2020 Iowa Code §422.9](https://www.legis.iowa.gov/docs/code/2020/422.9.pdf) and the [2020 Iowa table](https://revenue.iowa.gov/media/2533/download?inline=#page=4) require a common deduction election, prescribed shares and table tax. In 24604 use $15,000 → $21,000 itemized at shares 91.3% and 8.7%, giving $10,725 → $10,257. Reallocating wages gives 59.1% and 40.9%, keeping each share above the standard deduction. Under [Alabama Code §40-18-15](https://alison.legislature.state.al.us/code-of-alabama?section=40-18-15), [2025 Form 40](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f40bk.pdf#page=29) and [Form 4952A](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f4952ablk.pdf), allow $10,000 of the step in Alabama and $9,000 federally. Keeping expenses through the federal standard trial gives $18,963.92 federal twice, $4,678 → $4,178 state. In both states preserve state expenses when testing the federal standard deduction (#432). Alabama should feed table tax into the federal deduction. In [2019 Montana §15-30-2131](https://mca.legmt.gov/bills/2019/mca/title_0150/chapter_0300/part_0210/section_0310/0150-0300-0210-0310.html) and [§2132](https://mca.legmt.gov/bills/2019/mca/title_0150/chapter_0300/part_0210/section_0320/0150-0300-0210-0320.html) remove only tax deducted federally. This keeps $12,000 → $13,000 available and yields federal $34,799.34 → $34,492.62. In [2024 Colorado §39-22-104(3)](https://content.leg.colorado.gov/sites/default/files/images/olls/crs2024-title-39.pdf#page=387) property tax already fills the cap. The extra $10,000 addback reverses the correct federal choice. The [2024 D.C. D-40](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2024_D40_Booklet_062325.pdf#page=17) requires the federal method. D.C.’s own income tax should be removed. For 26392 [2024 Form 461, line 15](https://www.irs.gov/pub/irs-prior/f461--2024.pdf) allows the $1,000 nonpassive loss.
* **California.** Under R&TC §§17077 and 17220, [2019 Schedule CA](https://www.ftb.ca.gov/forms/2019/2019-540-ca-instructions.html) and [2024 Schedule CA](https://www.ftb.ca.gov/forms/2024/2024-540-ca-instructions.html), restore uncapped expenses and remove the income tax before flooring the subtotal. Deductions are $11,500 → $21,000 in 24109 and $10,000 → $20,000 in 220. The 9.3% bracket applies at both endpoints.
* **New York and federal tables.** [NY Tax Law §§601](https://www.nysenate.gov/legislation/laws/TAX/601) and [615](https://www.nysenate.gov/legislation/laws/TAX/615), [2019 worksheet 5](https://www.tax.ny.gov/pdf/2019/inc/it201i_2019.pdf#page=59), [2020 worksheet 3](https://www.tax.ny.gov/pdf/2020/inc/it201i_2020.pdf#page=58), [2022 line 34 and worksheet 8](https://www.tax.ny.gov/forms/html-instructions/2022/it/it201i-2022.htm) and the [2025 NY table](https://www.tax.ny.gov/pit/file/tax-tables/it201i-2025.htm) apply. In 24739 the printed fractions .4370 and .8370 give $21,559.88 → $23,514.25. In 25555 use the $3,100 dependent standard. In 26784 [2025 Schedule 1-A Part V](https://www.irs.gov/pub/irs-prior/f1040s1a--2025.pdf#page=2) bars the separate filer’s senior amount. At $10,307 taxable, $8,307 is ordinary. Under IRC §3 the mandatory tables in [2024](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf#page=72) and [2025](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=69) yield $11,559 → $11,548 for 218, $9,979 → $9,770 for 26777 and $833 → $738 for 26784.

#### Issue drafts for the sample

I searched open issues. #236 covers Montana’s SALT subtraction, #320 covers missing Iowa expense categories and #432 covers the standard trial. #449 concerns the NIIT interest deduction. The following additional cases need separate coverage. Input IDs refer to the CSV below.

* **1972 and 1974 residual long losses.** In `src/law60.for:107–108`, apply §513 of Pub. L. 91-172 after 1969. Net short gains first, halve the remaining long loss, then cap it. In 5003 the simulated AGI is $55,563 against $55,813, and in 5733 it is $205,096 against $205,346.
* **Schedule D losses on Form 8960.** In `src/law87.for:2084–2087`, include eligible Schedule E amounts before applying the zero floor. Keep the §1211 loss limit. In 23319, 23875 and 25861 the current gross sums exceed the amounts on lines 4–8 by $1,500, $1,500 and $500. This also affects the allocated tax on line 9b.
* **Iowa spouses in 2020.** In `src/16ia.for:296–301`, require a common deduction choice and use the Schedule A allocation to tenths of a percent. For 24604 the lower earner gets $1,305 → $1,827 instead of $2,110 twice. Keep state expenses through the federal standard trial. Live main and the candidate both start at $11,680.05 against $10,725. Option 51=3 keeps expenses but gives −4.46%, still short of −4.68%. Side 6 restores the rate by changing the wage split only after that option. Its live base is $9,624.59 against $9,626 because of the allocation and tax table. The live build includes the corrected bracket index of 1.666.
* **State tax tables for Iowa and Alabama.** In option 88, use the 2020 IA table where required in `src/16ia.for:343–347` and the 2025 AL table in `src/01al.for:259–267`. Feed the tax found there back into the federal deduction. For 26522 original state tax is $4,776.12 on both builds against $4,678. Keeping expenses in side 8 yields $4,676.12 against $4,678, and the $500 state saving is correct.
* **Federal and New York tax tables.** In option 88 use IRC §3 tables for eligible taxable incomes, including the ordinary portion of capital-gain calculations, and the New York table where NY Tax Law §601 directs. See 6568, 218, 26777, 26779 and 26784. For example, in 26777 a $1 investment-interest step crosses the $68,450 band, saving $11. In 26779 the same step remains in one NY band and should save zero. Both currently use bracket slopes even at option 88.


<details>
<summary>Original rows including the two additional fixtures</summary>

```csv
taxsimid,year,state,mstat,page,pwages,swages,intrec,dividends,stcg,ltcg,otherprop,mortgage,proptax,otheritem,idtl,mtr,opt1,opt1v,opt2,opt2v
5003,1972,0,1,65,45063,0,2000,0,1000,-1500,9000,10000,0,0,2,57,51,3,52,50000
5733,1974,0,2,26,152135,53961,0,0,0,-1500,0,10000,12000,0,2,70,51,0,52,10000
6568,1976,0,6,58,68833,0,0,0,7500,-1500,2000,10000,1500,0,2,56,51,2,52,50000
6623,1976,0,6,65,50825,0,2000,12000,7500,8000,0,25000,0,0,2,57,51,0,52,20000
6623,1976,0,6,65,50825,0,2000,12000,7500,8000,0,25000,0,0,2,70,51,0,52,20000
24604,2020,16,2,40,177935,8763,6000,12000,0,0,0,10000,5000,0,2,57,51,0,52,10000
26522,2025,1,1,58,114008,0,0,500,0,2000,9000,0,0,2000,2,57,51,0,52,10000
26597,2025,10,6,65,319961,0,1000,12000,0,2000,0,10000,5000,0,2,57,51,0,52,1000
26784,2025,33,6,65,36747,0,2000,0,0,2000,0,25000,5000,0,2,57,51,2,52,1000
26784,2025,33,6,65,36747,0,2000,0,0,2000,0,25000,5000,0,2,56,51,2,52,1000
26392,2024,35,8,19,218516,0,0,0,-2000,-1500,-1000,0,1500,2000,2,57,51,0,52,10000
23319,2017,8,1,58,325539,0,0,500,-2000,0,2000,25000,1500,0,2,57,51,2,52,1000
23875,2018,27,6,65,189146,0,0,0,-2000,-1500,9000,5000,12000,2000,2,57,51,2,52,10000
25861,2023,20,2,65,349870,59984,0,0,1000,-1500,9000,0,5000,0,2,57,51,2,52,10000
24739,2020,33,2,58,314671,28877,1000,500,0,0,0,25000,0,0,2,12,51,0,52,20000
24336,2019,33,1,58,142243,0,1000,500,-2000,0,-1000,10000,12000,2000,2,57,51,0,52,10000
24336,2019,33,1,58,142243,0,1000,500,-2000,0,-1000,10000,12000,2000,2,85,51,0,52,10000
220,2024,5,1,40,230000,0,10000,0,0,0,0,10000,0,0,2,57,51,2,52,13000
24109,2019,5,2,65,336185,16013,0,0,7500,8000,2000,10000,1500,0,2,57,51,2,52,20000
24288,2019,27,6,58,167237,0,0,500,7500,2000,2000,5000,0,2000,2,57,51,0,52,1000
25555,2022,33,8,19,334125,0,6000,12000,0,0,0,0,5000,2000,2,57,51,3,52,10000
26780,2025,33,6,40,161315,0,6000,0,-2000,0,0,5000,0,0,2,57,51,0,52,20000
26780,2025,33,6,40,161315,0,6000,0,-2000,0,0,5000,0,0,2,56,51,0,52,20000
26159,2024,6,1,40,345908,0,6000,12000,0,0,2000,5000,12000,0,2,57,51,0,52,1000
26184,2024,9,8,19,327501,0,0,0,7500,-1500,9000,0,12000,2000,2,57,51,0,52,1000
26777,2025,33,6,58,61760,0,15000,0,-2000,-1500,9000,5000,5000,2000,2,57,51,2,52,1000
26779,2025,33,1,40,31707,0,15000,0,7500,-1500,0,10000,12000,0,2,57,51,2,52,10000
218,2024,0,1,40,94999,0,1,0,0,0,0,20000,0,0,2,57,51,2,52,50
```

</details>

<details>
<summary>Sidesteps and supplemental probes</summary>

```csv
taxsimid,year,state,mstat,page,pwages,swages,intrec,dividends,stcg,ltcg,otherprop,mortgage,proptax,otheritem,idtl,mtr,opt1,opt1v,opt2,opt2v
5003,1972,0,1,65,43813,0,2000,0,1000,0,9000,10000,0,0,2,57,51,3,52,50000
5003,1972,0,1,65,43563,0,2000,0,1000,0,9000,10000,0,0,2,57,51,3,52,50000
5733,1974,0,2,26,151385,53961,0,0,0,0,0,10000,12000,0,2,70,51,0,52,10000
5733,1974,0,2,26,151635,53961,0,0,-500,0,0,10000,12000,0,2,70,51,0,52,10000
24604,2020,16,2,40,177935,8763,6000,12000,0,0,0,10000,5000,0,2,57,51,3,52,10000
24604,2020,16,2,40,112000,74698,6000,12000,0,0,0,10000,5000,0,2,57,51,3,52,10000
24604,2020,16,2,40,177935,8763,6000,12000,0,0,0,21000,5000,0,2,57,51,0,52,10000
26522,2025,1,1,58,114008,0,0,500,0,2000,9000,0,0,2000,2,57,51,3,52,10000
26597,2025,10,6,60,319961,0,1000,12000,0,2000,0,10000,5000,0,2,57,51,0,52,1000
26784,2025,33,6,60,36747,0,2000,0,0,2000,0,25000,5000,0,2,57,51,2,52,1000
26784,2025,33,6,60,36747,0,2000,0,0,2000,0,25000,5000,0,2,56,51,2,52,1000
26392,2024,35,1,19,218516,0,0,0,-2000,-1500,-1000,0,1500,2000,2,57,51,0,52,10000
26392,2024,35,8,19,217516,0,0,0,-2000,-1500,0,0,1500,2000,2,57,51,0,52,10000
26392,2024,35,8,19,218516,0,0,0,-2000,-1500,0,0,1500,2000,2,57,51,0,52,10000
23319,2017,8,1,58,323539,0,0,500,0,0,2000,25000,1500,0,2,57,51,2,52,1000
23875,2018,27,6,65,187646,0,0,0,0,0,9000,5000,12000,2000,2,57,51,2,52,10000
25861,2023,20,2,65,349370,59984,0,0,0,0,9000,0,5000,0,2,57,51,2,52,10000
24739,2020,33,2,58,314671,28877,1000,500,0,0,0,25000,0,0,2,57,51,0,52,20000
24288,2019,27,6,58,167237,0,0,500,7500,2000,2000,5000,0,2000,2,57,51,3,52,1000
25555,2022,33,1,19,334125,0,6000,12000,0,0,0,0,5000,2000,2,57,51,3,52,10000
26780,2025,33,6,40,161315,0,6000,0,-2000,0,0,5000,0,0,2,57,51,3,52,20000
26780,2025,33,6,40,161315,0,6000,0,-2000,0,0,5000,0,0,2,56,51,3,52,20000
26159,2024,6,1,40,345908,0,6000,12000,0,0,2000,5000,12000,0,2,57,51,2,52,1000
26184,2024,9,8,19,327501,0,0,0,7500,-1500,9000,0,12000,2000,2,57,51,1,52,1000
```

</details>

<details>
<summary>Live main, candidate and passive-rent sensitivity by sample ID and field</summary>

| ID | Year | State | Rate | Live main | Candidate | Passive scenario |
|---:|---:|---:|---|---:|---:|---:|
|6734|1976|0|F|-13.03|-13.35|-12.94|
|13765|1993|38|S|-8.57|-8.96|0|
|14582|1995|38|S|-8.08|-8.97|0|
|14584|1995|38|S|-6.64|-7.38|-2.88|
|16620|2000|38|S|-8.15|-8.96|-2.24|
|17027|2001|38|S|-8.12|-8.97|-8.52|
|17028|2001|38|S|-8.87|-8.99|0|
|18253|2004|38|S|-5.7|-6.22|-3.52|
|18256|2004|38|S|-8.16|-8.96|-6.72|
|21256|2012|5|S|-6.68|-8.88|-4.93|
|21678|2013|7|F|-35|-38.8|-23.28|
|21803|2013|23|F|-33|-36.8|0|
|21832|2013|26|F|-35|-35.7|-18.43|
|21850|2013|29|F|-33|-36.8|0|
|21877|2013|32|F|-32.83|-36.56|-27.49|
|21982|2013|45|F|-35|-38.8|0|
|22015|2013|49|F|-35|-38.8|-23.28|
|22028|2013|51|F|-33|-36.8|-29.44|
|22132|2014|13|F|-30.55|-34.35|0|
|22157|2014|16|F|-34.99|-38.79|0|
|22164|2014|17|F|-31.97|-35.77|0|
|22175|2014|18|F|-35|-38.8|0|
|22287|2014|32|F|-31.44|-35.24|-26.43|
|22338|2014|39|F|-35|-38.8|-3.88|
|22419|2014|49|F|-35|-38.8|-26.19|
|22423|2014|49|F|-33.06|-36.86|-21.34|
|22436|2014|51|F|-33|-36.8|0|
|22442|2015|1|F|-34.99|-38.79|-29.1|
|22452|2015|2|F|-39.6|-43.4|0|
|22458|2015|3|F|-31.56|-35.36|-21.21|
|22482|2015|6|F|-32.5|-32.62|-3.25|
|22548|2015|14|F|-34.01|-34.18|0|
|22572|2015|17|F|-34.7|-38.5|-28.8|
|22587|2015|19|F|-34.99|-38.79|0|
|22640|2015|25|F|-34.99|-38.79|-11.64|
|22659|2015|28|F|-34.98|-38.78|-31.02|
|22700|2015|33|F|-34.99|-38.79|-31.04|
|22719|2015|35|F|-32.15|-35.95|0|
|22762|2015|41|F|-35|-38.8|0|
|22811|2015|47|F|-34.99|-38.79|-0|
|22873|2016|4|F|-35.89|-39.69|-8.66|
|22912|2016|8|F|-34.98|-38.78|-7.76|
|22962|2016|15|F|-35|-38.8|-23.28|
|22993|2016|19|F|-34.99|-38.79|-29.1|
|23028|2016|23|F|-35|-38.8|-3.88|
|23033|2016|24|F|-35|-38.8|-23.28|
|23063|2016|27|F|-34.98|-36.84|-29.09|
|23072|2016|28|F|-34.98|-38.78|0|
|23095|2016|31|F|-35|-36.86|-29.1|
|23127|2016|35|F|-32.15|-35.95|-7.19|
|23155|2016|39|F|-33|-36.8|-7.36|
|23159|2016|39|F|-33|-36.8|0|
|23202|2016|45|F|-35|-38.8|0|
|23275|2017|3|F|-37.87|-41.67|-4.17|
|23287|2017|4|F|-34.47|-34.64|-31|
|23319|2017|8|F|-35|-38.8|0|
|23363|2017|14|F|-39.6|-43.4|-34.72|
|23370|2017|15|F|-28|-31.8|0|
|23377|2017|16|F|-34.99|-38.79|-27.15|
|23413|2017|20|F|-29.98|-33.78|-19.08|
|23421|2017|21|F|-28.58|-32.38|-22.55|
|23460|2017|26|F|-35|-38.8|-7.76|
|23481|2017|29|F|-22.06|-25.86|-13.9|
|23497|2017|31|F|-28|-28.62|0|
|23571|2017|40|F|-35|-38.8|-23.28|
|23669|2018|1|S|-4.43|-4.49|-1.01|
|23683|2018|3|F|-32|-35.8|-28.64|
|23789|2018|16|F|-32|-35.8|0|
|23859|2018|25|F|-24|-25.02|-19.46|
|23875|2018|27|F|-32|-32.13|0|
|23984|2018|40|F|-35|-38.8|-36.86|
|24069|2018|51|F|-35|-38.8|-32.98|
|24090|2019|3|F|-30.62|-34.34|-3.37|
|24108|2019|5|F|-11.65|-15.32|0|
|24129|2019|8|F|-35|-38.8|-29.1|
|24141|2019|9|F|-33.24|-33.46|-29.88|
|24172|2019|13|F|-28.87|-32.67|0|
|24232|2019|20|F|-32|-35.8|0|
|24246|2019|22|F|-32|-33.53|-24.58|
|24280|2019|26|F|-32|-35.8|0|
|24384|2019|39|F|-32.86|-33.08|0|
|24495|2020|2|F|-35|-38.8|0|
|24514|2020|5|F|-24|-27.8|-23.63|
|24549|2020|9|F|-35|-38.3|-3.88|
|24595|2020|15|F|-32|-35.8|0|
|24665|2020|24|F|-26.81|-30.61|0|
|24686|2020|26|F|-35|-38.31|-3.88|
|24704|2020|28|F|-23.93|-27.73|0|
|24751|2020|34|F|-35|-38.8|-23.28|
|24773|2020|37|F|-35|-38.8|-27.16|
|24774|2020|37|F|-24|-27.8|0|
|24777|2020|38|F|-32|-35.8|0|
|24805|2020|41|F|-35|-38.8|-29.1|
|24823|2020|43|F|-32.02|-35.82|-26.12|
|24842|2020|46|F|-34.66|-38.46|-29.1|
|24878|2020|50|F|-35|-38.8|-11.64|
|24921|2021|5|F|-14.28|-17.69|-10.74|
|24946|2021|8|F|-35|-38.8|-29.1|
|25024|2021|17|F|-35|-38.8|0|
|25046|2021|20|F|-16.41|-20.21|-11.17|
|25050|2021|21|F|-35|-38.8|-27.16|
|25053|2021|21|F|-35|-38.8|-3.88|
|25068|2021|23|F|-35|-38.8|-11.64|
|25146|2021|33|F|-24|-27.8|-5.56|
|25246|2021|45|F|-35|-38.8|-29.1|
|25303|2022|1|S|-3.9|-4.01|-3|
|25310|2022|2|F|-25.71|-29.51|-19.45|
|25359|2022|8|F|-27.68|-31.48|-4.35|
|25375|2022|10|F|-35|-38.8|-29.1|
|25382|2022|11|F|-35|-38.8|-31.04|
|25477|2022|23|F|-32|-32.22|0|
|25520|2022|28|F|-35|-38.8|-29.1|
|25567|2022|34|F|-32|-33.12|-17|
|25651|2022|45|F|-35|-38.8|0|
|25684|2022|49|F|-35|-38.8|-23.28|
|25691|2022|50|F|-35|-38.8|-36.86|
|25745|2023|6|F|-35|-38.8|-29.1|
|25861|2023|20|F|-32|-32.14|0|
|25902|2023|25|F|-32|-35.8|-26.85|
|25911|2023|26|F|-35|-38.75|-3.88|
|25913|2023|27|F|-35|-36.73|-29.1|
|25986|2023|36|F|-32|-35.8|-3.58|
|25995|2023|37|F|-35|-38.8|-23.28|
|26047|2023|43|F|-29.34|-33.14|-24.19|
|26088|2023|48|F|-30.67|-34.47|-26.85|
|26152|2024|5|F|-26.02|-29.82|-20.87|
|26152|2024|5|S|-1.26|-1.92|0|
|26253|2024|18|F|-35|-38.8|0|
|26474|2024|46|F|-32|-35.8|-24.16|
|26522|2025|1|F|-1.04|1.39|0|
|26522|2025|1|S|-5.95|-6.07|0|
|26531|2025|2|F|-32|-35.8|-10.74|
|26540|2025|3|F|-33.83|-36.79|-3.88|
|26606|2025|11|F|-30.38|-34.18|-10.26|
|26663|2025|18|F|-32.3|-36.1|-3.88|
|26692|2025|22|F|-32|-32.22|0|
|26712|2025|24|F|-32|-32.22|0|
|26751|2025|29|F|-32|-35.8|-24.16|
|26873|2025|45|F|-32.83|-36.63|-25.89|

</details>

## Description checks

**Displayed federal rates.** The PR shows 22 of the 29 original IDs. Here are the federal rates in percent under the stated filing and allocation assumptions. Compare the field being quoted. For example, [D.C. #439](https://github.com/PolicyEngine/taxsim/issues/439) still affects the state field in 2.

- Exact as printed are 1 (0), 5–6 (−24 each), 7 (−11), 9 (−8.40), 11 (−4.20), 12 (−2.80), 13 (−30), 14 (−36.40), 17 (−11.20), 18 (0), 19 (−16.20), 20 (0), 26 (−12.50), 32–33 (−4.20 each). As checks, federal table savings are $560 for [1991](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=35), $1,120 for [1992](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=40), and $1,620 for [2002](https://www.irs.gov/pub/irs-prior/i1040--2002.pdf#page=69). The separate-return $6,000 deduction in 14 spans $2,000 at 64% and $4,000 at 59% on [1980 Schedule Y](https://www.irs.gov/pub/irs-prior/i1040--1980.pdf#page=44).
- More digits matter in 2, 4, 8, 24 and 25. ID 2 saves $700 plus 3.8% × $2,000 × (1 − $10,000/$300,000) under the proportional [8960 lines 9a–b](https://www.irs.gov/pub/irs-prior/i8960--2024.pdf#page=14) assumption, giving −7.734666… before rounding. ID 4 saves $999 × 24%, giving −23.976. For 8 the [TRA 1986 §511](https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=160) allowance is $8,500. The [1987 tax table, pp. 44–45](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=44) gives $9,198 → $6,223, or −14.875. Under [1969 Act §§221 and 804](https://www.govinfo.gov/content/pkg/STATUTE-83/pdf/STATUTE-83-Pg487.pdf#page=88), [1972 Form 4726](https://www.irs.gov/pub/irs-prior/f4726--1972.pdf) and [1975 Schedule D instructions](https://www.irs.gov/pub/irs-prior/i1040--1975.pdf#page=15), 24 saves $16,250/$40,000 (−40.625) and 25 saves $14,842.50/$30,000 (−49.475). Use the full rates at these ties.
- The substantive exception among the displayed IDs is 10. The [1989 separate-return tax table](https://www.irs.gov/pub/irs-prior/i1040--1989.pdf#page=49) gives $8,665 at $38,000 and $7,795 at $35,000, a $870 saving on a $20,000 step. The resulting −4.35 differs from −4.34. The other known misses, 23 (−60.68 vs −59.93, #462) and 27 (−40.88 vs −39.45, #445), are outside the displayed set.

**Provenance.** I compared input values by column name with absent values treated as zero. Thirty of the original 37 active review cases match the first review. They are 2, 10, 23, 27, 202–204, 212–219, 221–224, 228, 233–234, 237–238, 251–253, 264 and 271–272. The seven below are the item 57 members of the seed 392359 sample. Every column matches. These seven comments changed in `tests/cases/investment-interest-review.csv`, introduced in `f53fbb38`. No numeric inputs changed.

| ID | Statutory component after the step | State rate reference (%) |
|---|---|---:|
| 11008 | 1986 Wisconsin ordinary debt, $1,200 × 5% = $60 credit | −0.12 |
| 13591 | 1993 IA Form 41-104 protects $6,000 of $20,000 | ≈−0.73 on a joint Iowa schedule |
| 17672 | 2003 IA Form 41-104 protects $1,000 of $20,000 | −0.29 |
| 23786 | 2018 IA Schedule A line 12, $0 of $50,000 | 0 |
| 24197 | 2019 IA line 12, $2,000 of $10,000, giving $10,500 itemized | −1.04 |
| 24601 | 2020 IA line 12, $10,000 allowed, giving $16,500 itemized | −5.38 |
| 25015 | 2021 IA line 12, $10,000 allowed, giving $21,500 itemized | −5.22 |

Wis. Stat. §71.09(6r) as explained in [1986 Tax Bulletin 47 pp. 23–24](https://www.revenue.wi.gov/WisconsinTaxBulletin/047tr.pdf#page=3) caps other interest at $1,200 or $600 per separate filer. This assumes ordinary investment debt. A qualifying residence refinance used to buy stock can qualify separately, subject to the federal investment-interest limit. TAXSIM lacks the loan-purpose detail. Wisconsin still uses gross interest in the 2017 credit. [Delaware 2024 PIT-RSA line 9](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT-RSA_2024-01_PaperInteractive.pdf) calls for Form 4952. With no investment income 914 should get no saving. Add it as a verified example to [#391](https://github.com/PolicyEngine/taxsim/issues/391). Minnesota 2013–17 omits the expense in the reconstructed deduction (#149).

Iowa assumptions include payments equal to liabilities, no preferential-income election, allowable rental losses and otherwise deductible expenses. For 13591 and 17672 use [Iowa Code §422.9](https://www.legis.iowa.gov/docs/iacode/2003/422/9.html), [IAC 701–41.11(1)–(2), 2003, pp. 11–12](https://www.legis.iowa.gov/docs/ACO/GNAC/iacpdf%281-7-04%29/iac/701iac/70141/70141.pdf#page=11) and Forms 4952 for [1993](https://www.irs.gov/pub/irs-prior/f4952--1993.pdf) and [2003](https://www.irs.gov/pub/irs-prior/f4952--2003.pdf). Subrule (2) expressly permits the corrected 41-104 for 1993. Exclude protected interest from both sides of the ratio. For 13591 the $6,845.91 reduction on $336,647 AGI leaves interest plus $1,500 × (1 − $6,845.91 / ($1,500 + Iowa tax)). A consistent joint return switches from the [$3,270 standard](https://www.legis.iowa.gov/docs/publications/IACS/802521.pdf#page=193) to about $7,050 itemized. At [9.98%](https://www.legis.iowa.gov/docs/publications/FCT/13904.pdf#page=146) with [39.6% federal feedback](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=49), the state saving solves approximately S = .0998 × (3,780 − .396 × (6,000 − S)), or $146. This conditional rate does not validate TAXSIM's −1.70% spouse split. In 17672 [2003 Form 6251](https://www.irs.gov/pub/irs-prior/f6251--2003.pdf) saves $350. After the prorated tax adjustment the state deduction rises by about $995, so [8.98%](https://www.legis.iowa.gov/docs/iacode/2003/422/5.html) saves about $58.

Iowa Schedule A line 12 for [2018](https://revenue.iowa.gov/media/2228/download?inline=#page=53), [2019](https://revenue.iowa.gov/media/2492/download?inline=#page=47), [2020](https://revenue.iowa.gov/media/2575/download?inline=#page=48) and [2021](https://revenue.iowa.gov/media/2650/download?inline=#page=49) uses the federal allowance. The 2018 long gain is excluded and 2019 counts interest plus positive short gain. Federal payments fall by [$776 in 2019](https://www.irs.gov/pub/irs-prior/i1040gi--2019.pdf#page=74), [$3,697.69 in 2020](https://www.irs.gov/pub/irs-prior/i1040gi--2020.pdf#page=78) and [$3,880 in 2021](https://www.irs.gov/pub/irs-prior/i1040gi--2021.pdf#page=77), including NIIT. Filed high-income table tax falls $104, $538 and $522 under the [2019](https://revenue.iowa.gov/media/2444/download?inline=#page=5), [2020](https://revenue.iowa.gov/media/2533/download?inline=#page=5) and [2021](https://revenue.iowa.gov/media/2635/download?inline=#page=5) formulas. For 24197 the inherited #463 reduction affects the level even though the rate agrees.

**New York row 3.** In `ny-itemized-adjustment` 3, option 30 leaves income-tax payment at zero. Mortgage $60,000 plus property tax $20,000 gives $80,000. The [2025 IT-196 limitation](https://www.tax.ny.gov/pdf/2025/inc/it196i_2025.pdf#page=20) takes 3% of ($500,000 − $340,700), or $4,779. Then 62.5% of $75,221 gives $47,013.125. Main duplicated $10,000 of property tax, worth $6,250 after the adjustment.

## Suggested issue body for 711 and 712

**Federal 1991–92 regular tax still includes the repealed personal exemption surcharge**

[Pub. L. 101-508 §11101(b)(1)](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=405) removed former IRC §1(g) after 1990. [Section 11104](https://www.govinfo.gov/content/pkg/STATUTE-104/pdf/STATUTE-104-Pg1388.pdf#page=408) phased down the personal exemption itself under §151(d). In `src/law87.for`, TAXSIM reduces the exemption and also computes `tax3` for 1988–96 and adds it to regular tax. This makes regular tax bind on these 1991 and 1992 returns once #392 corrects the AMT deduction addback. [#448](https://github.com/PolicyEngine/taxsim/issues/448) and [#212](https://github.com/PolicyEngine/taxsim/issues/212) address phaseout steps or thresholds. Neither covers this extra charge.

```csv
taxsimid,year,state,mstat,page,pwages,intrec,proptax,idtl,mtr,opt1,opt1v,opt2,opt2v
711,1991,0,1,40,147000,3000,37000,2,57,51,2,52,3000
712,1992,0,1,40,152250,3000,36500,2,57,51,2,52,3000
713,1991,0,1,40,147000,3000,38500,2,57,51,2,52,3000
714,1992,0,1,40,152250,3000,38000,2,57,51,2,52,3000
```

| ID | Correct regular tax | Correct tentative minimum tax | Main / #392 / law frate (%) |
|---|---|---|---|
| 711 | $30,970.60 → $30,040.60 | $31,050 → $30,150 | −30 / −31 / −30 |
| 712 | $32,504.20 → $31,574.20 | $32,625 → $31,725 | −30 / −31 / −30 |

AGI is $150,000 and $155,250. Each return loses $1,500 to the Schedule A limitation and 40% of its exemption. The $3,000 step is fully deductible. Raising property tax by $1,500 in 713 and 714 leaves AGI, AMTI and the interest limit unchanged. Regular tax falls another $465 at both endpoints, and #392 then gives the correct −30% both years. Keep the previous regime in 1988–90 and test the end of the `tax3` period separately. See Schedule X for [1991](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=37) and [1992](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=47), and Form 6251 line 3 for [1991](https://www.irs.gov/pub/irs-prior/i6251--1991.pdf#page=2) and [1992](https://www.irs.gov/pub/irs-prior/i6251--1992.pdf#page=2).

## Adjacent maximum-tax years

For [#462 item 2](https://github.com/PolicyEngine/taxsim/issues/462), widening the `lawyr.eq.1974` guard in `src/law60.for` to 1972–75 inclusive while retaining `capded.gt.0d0` would route these three examples through the existing calculation. The alternative gain calculation already shares that span. [Treas. Reg. §1.1348-2(a),(d)](https://www.law.cornell.edu/cfr/text/26/1.1348-2) applies after 1971. The single-filer $13,290 + 50% over $38,000 applied to $64,500 and $39,500, plus 25% of $40,000 and $39,000 respectively, gives $36,540 → $23,790 before credits. The 1975 $30 credit cancels. Add tests for [1972](https://www.irs.gov/pub/irs-prior/f4726--1972.pdf), [1973](https://www.irs.gov/pub/irs-prior/f4726--1973.pdf) and [1975](https://www.irs.gov/pub/irs-prior/f4726--1975.pdf) when changing the guard. The earlier preference error in item 3 is independent.

## Marginal diagnostics

<details>
<summary>Both modes at +$0.01 and +$1, including exact-mode tax</summary>

All pairs below are **federal / state**. Rates are percentages. The diagnostic sets the two run options after reading the row to keep any other two option pairs intact. These are small steps on the row's stated mtr item. They complement the full-step legal checks above. A small unrounded slope need not equal a filed table change. Neither option guarantees the IT-201 and federal printed tables. For option 89 the second number is the substitute output. For option 30 the program suppresses marginal passes.

Results in these tables compare arithmetic and modes. They are not independent legal determinations of all federal and state fields. For the audit rows see the form-based rate and tax tables above.

### Round 5, controls and inherited examples

| ID | mtr | Default cent | Default dollar | 88 cent | 88 dollar | 88 base tax |
|---|---:|---|---|---|---|---|
|901|57|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-1820.00 / 758.27|
|902|57|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-1820.00 / 758.27|
|903|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|-1820.00 / 758.27|
|904|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|-1820.00 / 758.27|
|905|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|-1770.00 / 838.27|
|501|85|20.17 / 8.34|20.17 / 8.34|20.43 / 7.14|20.43 / 7.14|12577.40 / 5029.17|
|502|85|20.17 / 8.34|20.17 / 8.34|20.43 / 7.14|20.43 / 7.14|12647.13 / 5029.17|
|551|85|23.42 / 6.33|23.42 / 6.33|23.42 / 6.33|23.42 / 6.33|8854.91 / 3485.38|
|552|85|23.62 / 5.50|23.62 / 5.50|23.62 / 5.50|23.62 / 5.50|8942.50 / 3135.00|
|553|85|23.62 / 5.50|23.62 / 5.50|23.62 / 5.50|23.62 / 5.50|8942.50 / 2985.00|
|554|85|20.61 / 6.33|20.61 / 6.33|20.61 / 6.33|20.61 / 6.33|8372.72 / 3485.38|
|401|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4243.60 / 3392.74|
|402|47|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4243.60 / 3392.74|
|404|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6943.60 / 3392.74|
|405|47|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6943.60 / 3392.74|
|25272|57|-50.46 / .00|-50.46 / .00|-50.46 / .00|-50.46 / .00|35530.00 / .00|
|25273|57|-50.46 / .00|-50.46 / .00|-50.46 / .00|-50.46 / .00|35530.00 / .00|
|25275|57|-50.46 / .00|-50.46 / .00|-50.46 / .00|-50.46 / .00|35500.00 / .00|
|25276|57|-64.00 / .00|-64.00 / .00|-64.00 / .00|-64.00 / .00|39270.00 / .00|
|9917|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|71415.00 / .00|
|9918|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|86065.00 / .00|
|9913|57|-62.90 / .00|-62.90 / .00|-62.90 / .00|-62.90 / .00|72712.50 / .00|
|9914|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|75385.00 / .00|
|711|57|-31.00 / .00|-31.00 / .00|-31.00 / .00|-31.00 / .00|31331.76 / .00|
|712|57|-31.00 / .00|-31.00 / .00|-31.00 / .00|-31.00 / .00|32895.23 / .00|
|713|57|-30.00 / .00|-30.00 / .00|-30.00 / .00|-30.00 / .00|31050.00 / .00|
|714|57|-30.00 / .00|-30.00 / .00|-30.00 / .00|-30.00 / .00|32625.00 / .00|
|920|57|-37.00 / -5.14|-37.00 / -5.14|-37.00 / -5.14|-37.00 / -5.14|65900.64 / 20721.10|
|921|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|73177.25 / .00|
|906|57|-38.80 / 3.31|-38.80 / 3.31|-38.80 / 3.31|-38.80 / 3.31|93180.41 / 19724.18|
|907|57|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|90730.41 / 19513.49|
|908|57|-27.80 / -8.75|-27.80 / -8.75|-27.80 / -8.75|-27.80 / -8.75|22599.20 / 10538.06|
|911|57|-24.00 / -9.90|-24.00 / -9.90|-24.00 / -9.90|-24.00 / -9.90|21362.50 / 10933.50|
|916|57|-41.40 / -5.04|-41.40 / -5.04|-41.40 / -5.04|-41.40 / -5.04|176672.99 / 33258.30|
|555|58|.00 / .00|.00 / .00|.00 / .00|.00 / .00|2911192.75 / 823176.45|
|912|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|67004.75 / .00|
|913|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|66624.75 / .00|
|9901|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|73128.40 / .00|
|23|57|-60.00 / .00|-60.00 / .00|-60.00 / .00|-60.00 / .00|45285.00 / .00|
|227|57|-55.00 / .00|-55.00 / .00|-55.00 / .00|-55.00 / .00|14390.00 / .00|
|9920|57|-43.20 / .00|-43.20 / .00|-43.20 / .00|-43.20 / .00|59271.00 / .00|
|267|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|77275.00 / .00|
|9915|57|-62.90 / .00|-62.90 / .00|-62.90 / .00|-62.90 / .00|72712.50 / .00|
|206|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|12000.00 / .00|
|207|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|12000.00 / .00|
|201|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|12000.00 / .00|
|208|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|12000.00 / .00|
|225|57|.00 / .00|1.25 / -5.00|.00 / .00|1.25 / -5.00|10481.66 / 3978.35|
|226|57|-25.00 / .00|-25.00 / .00|-25.00 / .00|-25.00 / .00|13401.89 / 5297.44|
|232|57|-35.80 / .00|-35.80 / .00|-35.80 / .00|-35.80 / .00|48450.67 / 18198.14|
|231|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|71874.75 / 22643.02|
|228|57|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|71948.22 / 22643.02|
|914|57|.00 / -6.60|.00 / -6.60|.00 / -6.60|.00 / -6.60|64874.75 / 17353.50|
|917|57|-41.40 / -5.04|-41.40 / -5.04|-41.40 / -5.04|-41.40 / -5.04|176672.99 / 33258.30|
|403|61|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4243.60 / 3392.74|
|25372|57|-64.00 / .00|-64.00 / .00|-64.00 / .00|-64.00 / .00|39270.00 / .00|
|25375|57|-64.00 / .00|-64.00 / .00|-64.00 / .00|-64.00 / .00|39240.00 / .00|
|9902|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|68128.40 / .00|
|556|85|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|8363.07 / 3529.23|
|557|85|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|7476.57 / 3529.23|
|558|85|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|20.58 / 6.45|7337.57 / 3529.23|
|561|85|43.73 / 8.90|43.73 / 8.90|44.36 / 7.58|44.36 / 7.58|27532.09 / 5582.72|
|563|85|20.17 / 8.30|20.17 / 8.30|20.43 / 7.14|19.11 / 13.14|13335.63 / 5110.81|
|565|85|20.17 / 8.30|20.17 / 8.30|20.43 / 7.14|19.11 / 13.14|13335.63 / 5110.81|
|406|47|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4377.58 / 2783.74|
|407|47|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4377.58 / 2783.74|
|408|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6662.00 / 3484.09|
|409|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6662.00 / 3484.09|
|410|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6596.00 / 3465.82|
|411|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|6662.00 / 3465.82|
|9060|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|-1820.00 / 758.27|
|9061|57|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-1820.00 / 758.27|
|9062|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|-1820.00 / 758.27|
|9063|57|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-26.00 / -8.00|-1820.00 / 758.27|
|9064|57|-26.00 / .00|-26.00 / .00|-26.00 / .00|-26.00 / .00|-1768.70 / .00|
|9065|57|-26.00 / .00|-26.00 / .00|-26.00 / .00|-26.00 / .00|-1767.40 / .00|
|10901|57|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|14630.43 / 4288.27|
|10902|57|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|14630.43 / 4288.27|
|10903|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14630.43 / 4288.27|
|10904|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14630.43 / 4288.27|
|10905|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14760.43 / 4368.27|
|19060|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14630.43 / 4288.27|
|19061|57|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|14630.43 / 4288.27|
|19062|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14630.43 / 4288.27|
|19063|57|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|-23.00 / -8.00|14630.43 / 4288.27|
|19064|57|-23.00 / .00|-23.00 / .00|-23.00 / .00|-23.00 / .00|14631.58 / .00|
|19065|57|-23.00 / .00|-23.00 / .00|-23.00 / .00|-23.00 / .00|14632.73 / .00|
|1|0|32.57 / 6.95|32.57 / 6.95|415.37 / -99.00|36.38 / -3.93|67376.52 / 21289.95|
|3|0|20.17 / 8.34|20.17 / 8.34|-99.00 / 607.14|19.11 / 13.14|11499.85 / 4462.29|
|5|0|32.13 / 8.19|32.13 / 8.19|-99.00 / 646.26|30.33 / 13.36|117513.91 / 32240.61|
|7|0|20.08 / 8.73|20.08 / 8.73|-99.00 / 648.45|18.95 / 13.86|12291.97 / 4993.52|
|601|85|20.08 / 8.73|20.08 / 8.73|20.36 / 7.45|20.36 / 7.45|13226.19 / 5430.12|
|603|85|20.17 / 8.34|20.17 / 8.34|20.43 / 7.14|20.43 / 7.14|12577.40 / 5029.17|
|611|85|22.00 / 8.34|22.00 / 8.34|22.00 / 607.14|22.00 / 13.14|11553.55 / 5029.11|
|613|85|20.17 / 8.34|20.17 / 8.34|-99.00 / 607.14|19.11 / 13.14|12647.14 / 5029.11|
|615|85|20.19 / 8.34|20.17 / 8.34|-99.00 / 607.14|19.11 / 13.14|12647.14 / 5029.11|
|701|57|-35.80 / .00|-35.80 / .00|-35.80 / .00|-35.80 / .00|45173.00 / .00|
|702|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|35685.00 / .00|
|703|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|20861.55 / 8700.21|
|705|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|17224.62 / 7645.14|

### investment-interest

| ID | mtr | Default cent | Default dollar | 88 cent | 88 dollar | 88 base tax |
|---|---:|---|---|---|---|---|
|1|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|71874.75 / 22643.02|
|2|57|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|71948.22 / 22643.02|
|3|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|75253.00 / 24275.00|
|4|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|29042.50 / .00|
|5|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|29042.50 / .00|
|6|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|29042.50 / .00|
|7|57|-22.00 / .00|-22.00 / .00|-22.00 / .00|-22.00 / .00|30928.00 / .00|
|8|57|-35.00 / .00|-35.00 / .00|-35.00 / .00|-35.00 / .00|9189.00 / .00|
|9|57|-28.00 / .00|-28.00 / .00|-28.00 / .00|-28.00 / .00|8333.50 / .00|
|10|57|-33.00 / .00|-33.00 / .00|-33.00 / .00|-33.00 / .00|8655.77 / .00|
|11|57|-28.00 / .00|-28.00 / .00|-28.00 / .00|-28.00 / .00|8094.33 / .00|
|12|57|-28.00 / .00|-28.00 / .00|-28.00 / .00|-28.00 / .00|7952.50 / .00|
|13|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|54128.40 / .00|
|14|57|-64.00 / .00|-64.00 / .00|-64.00 / .00|-64.00 / .00|25052.00 / .00|
|17|57|-28.00 / .00|-28.00 / .00|-28.00 / .00|-28.00 / .00|9451.75 / .00|
|18|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|9349.00 / .00|
|19|57|-27.00 / .00|-27.00 / .00|-27.00 / .00|-27.00 / .00|14436.00 / .00|
|20|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|12947.50 / .00|
|21|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|28950.00 / .00|
|22|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|26402.50 / .00|
|23|57|-60.00 / .00|-60.00 / .00|-60.00 / .00|-60.00 / .00|45285.00 / .00|
|24|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|39915.00 / .00|
|25|57|-69.00 / .00|-69.00 / .00|-69.00 / .00|-69.00 / .00|52147.50 / .00|
|26|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|39735.00 / .00|
|27|57|-51.37 / .00|-51.37 / .00|-51.37 / .00|-51.37 / .00|25607.00 / .00|
|28|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|153422.85 / .00|
|30|57|-28.00 / .00|-28.00 / .00|-28.00 / .00|-28.00 / .00|8094.33 / .00|
|32|57|-21.00 / .00|-21.00 / .00|-21.00 / .00|-21.00 / .00|10500.00 / .00|
|33|57|-21.00 / .00|-21.00 / .00|-21.00 / .00|-21.00 / .00|10500.00 / .00|

### investment-interest-review

| ID | mtr | Default cent | Default dollar | 88 cent | 88 dollar | 88 base tax |
|---|---:|---|---|---|---|---|
|2|57|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|71948.22 / 22643.02|
|10|57|-33.00 / .00|-33.00 / .00|-33.00 / .00|-33.00 / .00|8655.77 / .00|
|23|57|-60.00 / .00|-60.00 / .00|-60.00 / .00|-60.00 / .00|45285.00 / .00|
|27|57|-51.37 / .00|-51.37 / .00|-51.37 / .00|-51.37 / .00|25607.00 / .00|
|202|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|59865.00 / .00|
|203|57|-31.00 / .00|-31.00 / .00|-31.00 / .00|-31.00 / .00|31486.76 / .00|
|204|57|-31.00 / .00|-31.00 / .00|-31.00 / .00|-31.00 / .00|33050.23 / .00|
|212|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|140365.00 / .00|
|213|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|91365.00 / .00|
|214|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|68128.40 / .00|
|215|57|-24.00 / .00|-24.00 / .00|-24.00 / .00|-24.00 / .00|26642.50 / .00|
|216|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|66966.75 / .00|
|217|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|67004.75 / .00|
|218|57|-22.00 / .00|-22.00 / .00|-22.00 / .00|-22.00 / .00|11553.00 / .00|
|219|57|2.23 / -9.30|2.23 / -9.30|2.23 / -9.30|2.23 / -9.30|19129.69 / 7553.36|
|221|57|-38.80 / -9.25|-38.80 / -9.25|-38.80 / -9.25|-38.80 / -9.25|68472.86 / 22425.00|
|222|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|125187.87 / 30290.55|
|223|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|4480.04 / 2733.00|
|224|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|10889.68 / 2346.27|
|228|57|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|-38.80 / -8.47|71948.22 / 22643.02|
|233|57|-38.80 / -9.25|-38.80 / -9.25|-38.80 / -9.25|-38.80 / -9.25|68472.86 / 22425.00|
|234|57|-38.80 / .00|-38.80 / .00|-38.80 / .00|-38.80 / .00|125187.87 / 30290.55|
|237|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|31050.00 / .00|
|238|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|32625.00 / .00|
|251|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|52415.00 / .00|
|252|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|36540.00 / .00|
|253|57|-56.70 / .00|-56.70 / .00|-56.70 / .00|-56.70 / .00|144601.25 / .00|
|264|57|-70.00 / .00|-70.00 / .00|-70.00 / .00|-70.00 / .00|112275.00 / .00|
|271|63|.00 / .00|.00 / .00|.00 / .00|.00 / .00|14726.25 / .00|
|272|57|-50.00 / .00|-50.00 / .00|-50.00 / .00|-50.00 / .00|54128.40 / .00|
|11008|57|-45.60 / -5.00|-45.60 / -5.00|-45.60 / -5.00|-45.60 / -5.00|23597.05 / 6625.23|
|13591|57|-41.21 / 4.06|-41.21 / 4.06|-41.21 / 4.06|-41.21 / 4.06|103501.63 / 21353.70|
|17672|57|-35.00 / -5.79|-35.00 / -5.79|-35.00 / -5.79|-35.00 / -5.79|84614.00 / 16346.01|
|23786|57|.00 / .00|.00 / .00|.00 / .00|.00 / .00|72472.66 / 22837.27|
|24197|57|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|64735.83 / 15552.87|
|24601|57|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|49212.72 / 12510.09|
|25015|57|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|-38.80 / -5.22|88103.36 / 19148.16|

</details>

## Tests and snapshot accounting

I added 77 active cases this round, alongside the prior 29 investment-interest and 37 first-review cases. The three new files cover 22 option-49 rows, 30 IT-196 ratio rows and 25 recomputation, omitted-input and mixed-year rows. The comments on seven older cases changed. No pending cases were promoted.

Relative to `6fd7a324`, eight already-existing expected rows differ. The table accounts for the PR as a whole, including changes made before this round.

| Suite, ID | Main → PR | Reason |
|---|---|---|
| deduction-convergence 3852 | v26 244400 → 239900 | Remove duplicate $4,500 Pease addback under [1991 Form 6251](https://www.irs.gov/pub/irs-prior/i6251--1991.pdf#page=2). |
| ri-1991-1993-rates 4 | v26 151342.50 → 150000 | Same AMT calculation with $1,342.50 added twice. |
| issue-1417 1 | fiitax 191482.05 → 191482.04 | Remove the investment-income mill. At $593,919.04 taxable, [2023 Schedule X](https://www.irs.gov/pub/irs-prior/i1040gi--2023.pdf) gives $180,082.0448, plus $11,400 NIIT under [§1411](https://www.law.cornell.edu/uscode/text/26/1411). |
| ny-inflation-refund-paid 517, 518, 521, 525 | v35 5277.56, 5277.61, 951, 2574.79 → 0 each | IT-196 line 41 removes the remaining income tax. |
| ny-itemized-adjustment 3 | v35 53263.12 → 47013.12, v36 446736.88 → 452986.88, siitax and staxbc 30601.33 → 31029.45 | Property tax counted twice. See the calculation above. |

In the merged PR's own existing fixtures, 264 now gets $90 of separate credit in v21 instead of $180, increasing fiitax from $112,185 to $112,275 under [1976 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1976.pdf) and upstream #241. The rate stays −66.38%. Iowa 24601 moves from $12,543.68 to $12,510.09 and staxbc from $12,583.68 to $12,550.09 with the upstream index correction in #143. The legal interest amount is in the provenance table. NY `salt-rebates` 27–28 return from F 20.79 and S 5.50 to F 20.64 and S 6.19 with continuous fractions, matching main. The two `ny-eitc-2021-limits` controls also agree with main.

**Separate #457 accounting.** The first appendix lists the 152 existing snapshot rows affected by #457 on main, including differences larger than one cent. The second lists all 154 changes through the same merge into the previous head. Its additional PR rows are `investment-interest` 25 (−49.47 → −49.48 on a law value of −49.475) and `investment-interest-review` 13591 (fica and v29 $11,384.05 → $11,384.06). These are compiler effects. The other later-main and round-5 changes are described above.

### Verification


* Built the ordinary and zero-initialized binaries with gfortran, MACOSX_DEPLOYMENT_TARGET=15.0 and the merged tools/build.sh. Comparison builds add -finit-local-zero. Rebuilt the three conflict snapshots with tests/run.py --update, then updated the described rows after each change.
* Both python3 tests/run.py and python3 tests/run.py build/bounds with -O0 -w -fcheck=bounds ended with “Output matches tests/expected.” The totals were 467/570 agreeing with PolicyEngine, 103 disagreeing and 8,508 unscored, 9,078 records in all. Agreement with the snapshots is the regression check.
* tests/test_split.py ran 15 tests, tests/test_exchange.py 4 and tests/test_runner.py 41. All passed. tests/test_bounds.py ran 3 and tests/test_uninit_check.py 1, also passing.
* tools/uninit_check.sh used -O0 -w -static-libgfortran -static-libgcc -static-libquadmath. It reported “No test case or grid row depends on an unset local variable or on earlier rows.” This includes the 19,998-row grid and its reverse and shuffled orders. The convergence stress cases emit warnings, with zero TWN messages.
* The extra tests/bounds.py per-record check on the 9,066 cases before the twelve controls gave 0 known failures, 0 unexpected results and 0 missing rows. I ran all 77 new cases again individually in fresh bounds processes, including the twelve controls. Each matched the final snapshot with zero warnings and zero TWN messages. The standalone 1960–64 dividend run with the updated CI link produced an empty diff.
* No changed fixed-form code past column 72 and no git diff --check findings relative to the merged main. The source diff has two tolerance sites, both 64 times double-precision epsilon. There is no new fixed absolute tolerance.

## Merge check

The initial fetch and merge brought in `6fd7a324`. Workflow `.github/workflows/build.yml:63` keeps main’s `$REAL8` flags and appends `invint` to the law60 dividend link because law60 now calls pre87income. I rebuilt and regenerated the three conflict snapshots `deduction-convergence`, `issue-1417` and `mn-niit-cents`. The last agrees with main. The later federal conflicts required keeping main's 1976 changes in `law60.for` and the 1972–75 adjustment in this PR, Utah's excess deduction with allowed investment interest in `law87.for`, and the option 86, Schedule E and Form 8960 election and cap changes in `law87.for` and `19la.for`. Line 9a uses the eligible expense and excludes the dividend mill. I did not extend the 1974-only guard at `src/law60.for:526`.

**Main moved during the checks.** The interim tip `468b0307` had seven more commits. At the final merge check `edded75f` had eleven more. The report and candidate remain on the fetched merge so the comparison samples have fixed parents. A separate merge-tree check found five paths at 468b0307 and a sixth at edded75f. Combine #487's `cadepstd` with `ca3526` in California and register both in `tools/units.tsv`. For #272 keep the Iowa medical term plus c(236) in `src/16ia.for`, Wisconsin's 2019–20 floor and the 1986 interest cap in `src/50wi77.for`, and both `amedadd` and `amtadj` in the pre-2018 AMT and pre-1990 preference calculations in `src/law87.for`. The sixth path is `src/33ny.for` after #269. Preserve statec(226), the NY worksheet helpers and both new propcr arguments, including the extended nytax22 signature. #311 changes the IT-214 calculation separately. Recheck Minnesota 226 with the newly landed #149. These later integrations were inspected only.

**Open branches.** For the 31 overlapping or specifically requested branches in the 39-PR list I ran `git merge-tree --write-tree --name-only` against the candidate and main. The first three conflict columns compare with edded75f. The last column separately shows conflicts unique to #392 relative to 6fd7a324. Shared files can contain additional conflict hunks. “Main only” means that the other PR conflicts with main but applies cleanly to the candidate.

* **#256** at `382071c9` changes the non-PUF dividend offset in 1978–81. Coordinate `law79.for`, `invint.for` and the offset used in NY mixed-year tests so it is removed once. Refresh both copies of 27 and check the remaining maximum-tax cases.
* **#266** at `d887cb9c` needs the Schedule CA ordering change alongside the state Form 3526 limit. Retain both helper registrations and check 220 and 232 with $10,000 then $20,000.
* **#278** at `ee7a4b4e` updates both dividend copies on marginal passes. Preserve the option 49 omission through c(236–238) in `nlaw.for` and restore d(176) after those slots and recheck the 1985 alias case.
* **#344** at `ba1a0e8e` shares the older federal routine conflict with main. Use the corrected federal amount for Nebraska and check both the federal and state marginal passes.
* **#351** at `5408c909` changes dependent deductions. Keep NY's new standard and the independent potential itemized amount on both trials. Recheck 25555.
* **#384** at `130dd1ad` touches California and NY. Keep the annual filing thresholds, both NY callers, status handling and denominator logic together. Recheck both modes at each half point.
* **#453** at `15dd9642` requires combining its gift limits in Alabama and California with the allowed investment expense. The NY high-income line uses the allowable gift.
* **#527** is relevant to #440. Recheck the four audit pairs and 501–502 with its IT-201 table changes.

| PR and head | Only with #392 | Both #392 and later main | Later main only | Only with #392 vs the initial merge parent |
|---|---|---|---|---|
|#527 `e1406155`|`src/05ca.for`, `src/16ia.for`, `src/33ny.for`, `src/50wi77.for`, `src/law87.for`, `tools/units.tsv`|—|—|`src/05ca.for`, `src/16ia.for`, `src/33ny.for`, `src/50wi77.for`, `src/law87.for`, `tools/units.tsv`|
|#453 `15dd9642`|`src/01al.for`, `src/05ca.for`|—|—|`src/01al.for`, `src/05ca.for`|
|#445 `e0dee05e`|—|`src/law79.for`, `tests/run.py`|—|—|
|#432 `93297fd8`|`src/05ca.for`, `src/33ny77.for`|`src/08de.for`, `tests/expected/mn-niit-cents.csv`|`src/03az.for`, `src/12hi.for`, `src/19la.for`, `src/24mn.for`, `src/law87.for`, `src/tcalc.for`, `tests/expected/mfs-with-dependents.csv`, `tests/expected/mn-exemptions-marriage-credit.csv`|`src/05ca.for`, `src/33ny77.for`|
|#430 `fd8b36f8`|`src/05ca.for`, `tools/units.tsv`|—|—|`src/05ca.for`, `tools/units.tsv`|
|#395 `4d878117`|—|`src/law87.for`, `src/tcalc2.for`, `tests/expected/dependent-filer-divisor.csv`, `tests/expected/me-dependent-credit-2025.csv`, `tests/expected/me-dependent-pension.csv`|`src/19la.for`, `src/law79.for`|—|
|#384 `130dd1ad`|—|`src/05ca.for`, `src/19la.for`, `src/33ny.for`, `src/law87.for`, `src/tcalc2.for`, `tests/expected/or-dependent-divisor.csv`|`src/24mn.for`, `src/33ny77.for`, `src/tcalc.for`|`src/05ca.for`, `src/33ny.for`|
|#376 `83d64f7b`|`src/09dc.for`, `tools/units.tsv`|`src/22ma.for`, `src/law87.for`|—|`src/09dc.for`, `tools/units.tsv`|
|#374 `fc3473e6`|—|—|—|—|
|#372 `5a9189bc`|—|—|—|—|
|#360 `151abb58`|—|`src/19la.for`|—|—|
|#351 `5408c909`|—|`src/38or.for`, `src/45ut.for`, `tests/cases/or-dependent-divisor.csv`, `tests/expected/or-dependent-divisor.csv`, `tests/pending/or/README.md`|`tests/pending/ny/README.md`|—|
|#345 `dc5e3541`|—|`tests/expected/numlt-age-route.csv`, `tests/expected/numlt-count-route.csv`|—|—|
|#344 `ba1a0e8e`|—|`src/law79.for`|—|—|
|#331 `1e0de711`|—|`tests/pending/wi/README.md`|`src/50wi77.for`|—|
|#314 `455d671a`|—|`src/05ca.for`, `src/07ct77.for`, `src/08de.for`, `src/11ga.for`, `src/13id.for`, `src/20me.for`, `src/33ny.for`, `src/47va.for`, `src/misc.for`|—|`src/05ca.for`|
|#312 `6de9b3d6`|—|—|`tests/pending/ny/README.md`|—|
|#292 `5352fb53`|—|`src/05ca.for`, `src/13id.for`, `src/33ny.for`|—|`src/05ca.for`|
|#284 `8f382327`|—|`src/22ma.for`, `tests/expected/census-niit-461l.csv`, `tests/expected/mt-pension-columns.csv`|—|—|
|#281 `1fa89fc4`|—|`src/05ca.for`, `src/33ny.for`|—|`src/05ca.for`|
|#278 `ee7a4b4e`|`src/nlaw.for`|`src/law87.for`|`tests/run.py`|`src/law87.for`, `src/nlaw.for`|
|#275 `4cc8a070`|—|`src/20me.for`, `tests/pending/README.md`|`src/05ca.for`, `tests/expected/mfs-with-dependents.csv`, `tests/expected/mn-cwfc-older-child-age.csv`, `tools/units.tsv`|—|
|#273 `9049bfd0`|—|`.github/workflows/build.yml`, `README.md`, `tools/build.sh`|—|—|
|#268 `3bb93aca`|`tools/units.tsv`|—|—|`tools/units.tsv`|
|#266 `d887cb9c`|`src/05ca.for`|`tools/units.tsv`|`tests/expected/payments-2020-returns.csv`|`src/05ca.for`, `tools/units.tsv`|
|#263 `e8be889d`|—|—|—|—|
|#256 `382071c9`|—|`src/law79.for`, `tests/run.py`|—|—|
|#240 `fc542966`|`src/33ny77.for`, `tools/units.tsv`|`src/33ny.for`, `tests/run.py`|—|`src/33ny.for`, `src/33ny77.for`, `tools/units.tsv`|
|#234 `e41502b0`|—|`src/taxsim.for`, `tests/expected/va-dependents-rebates.csv`, `tests/run.py`|`src/24mn.for`, `src/law87.for`|—|
|#232 `b041ab1d`|`src/09dc.for`, `tools/units.tsv`|`tests/run.py`|`README.md`, `src/law79.for`, `src/tcalc.for`|`src/09dc.for`, `tools/units.tsv`|
|#186 `2a89a8cb`|—|—|`src/24mn.for`, `tests/expected/mfs-with-dependents.csv`, `tests/expected/mn-cwfc-older-child-age.csv`, `tools/units.tsv`|—|

<details>
<summary>Every existing snapshot changed by #457 on main</summary>

These are the changes from f81a9d6c to dece0afb, before #392. The compiler now reads unsuffixed constants as double precision. This excludes newly introduced tests.

| File | Data row | ID | Fields before → after |
|---|---:|---:|---|
|ar-2023-zero-bracket|2|2|tfica 5170.63 → 5170.64|
|az-hoh-standard-review|1|1|fica 7673.41 → 7673.42, v29 7673.41 → 7673.42|
|az-hoh-standard-review|6|6|fica 3380.53 → 3380.54, v29 3380.53 → 3380.54|
|census-niit-461l|1|1|fiitax 993697.20 → 993697.18, fica 110597.62 → 110597.63, v28 940353.95 → 940353.93, v29 110597.62 → 110597.63, v40 30557.90 → 30557.91|
|census-niit-461l|2|2|fiitax 1172839.66 → 1172839.63, v28 1048035.69 → 1048035.66, staxbc 207100.26 → 207100.25|
|census-niit-461l|3|4|fica 322328.13 → 322328.14, tfica 205160.23 → 205160.24, v28 2898693.12 → 2898693.11, v29 322328.13 → 322328.14|
|census-niit-461l|4|5|fiitax 946657.89 → 946657.87, fica 113796.82 → 113796.83, v28 896471.95 → 896471.93, v29 113796.82 → 113796.83, v40 29683.16 → 29683.17|
|census-niit-461l|5|6|fiitax 1143229.49 → 1143229.46, v28 1005530.28 → 1005530.25, staxbc 242750.76 → 242750.75|
|census-niit-461l|6|8|fica 325527.33 → 325527.34, tfica 206759.83 → 206759.84, v28 2854959.12 → 2854959.11, v29 325527.33 → 325527.34|
|co-dependent-food|2|2|srate 4.45 → 4.46|
|co-housing-tabor|8|8|tfica 4800.37 → 4800.38|
|co-housing-tabor|16|16|tfica 4800.37 → 4800.38|
|co-housing-tabor|51|51|srate -3.82 → -3.83|
|co-tabor|7|7|srate -3.82 → -3.83|
|co-tabor|10|10|srate -3.82 → -3.83|
|co-tabor|11|11|srate -3.82 → -3.83|
|co-tabor|12|12|srate -3.82 → -3.83|
|ct-dependent-schedule|2|2|srate .37 → .38|
|deduction-convergence|17|3852|v17 27187.15 → 27187.14|
|dependent-filer-divisor|5|8|srate .37 → .38|
|fed-dividend-credit|5|5|fiitax 294605.04 → 294605.05, v19 294605.04 → 294605.05, v28 294605.04 → 294605.05|
|fed-eitc-childless-age-md-earnings|19|19|tfica 1951.51 → 1951.52|
|fed-eitc-childless-age-nj-income|16|16|tfica 1660.81 → 1660.82|
|fed-qbi-sstb-loss|1|1|fica 20394.41 → 20394.42, v29 20394.41 → 20394.42|
|fed-qbi-sstb-loss|7|7|tfica 11296.41 → 11296.42|
|fed-qbi-sstb-loss|13|13|fica 26249.21 → 26249.22, tfica 13258.51 → 13258.52, v29 26249.21 → 26249.22|
|fed-qbi-sstb-loss|15|15|addmed 623.11 → 623.12|
|fed-qbi-sstb-loss|40|40|tfica 17305.52 → 17305.53|
|federal-2025-amt-exemption|2|2|fiitax 354791.51 → 354791.50, v28 316492.01 → 316492.00|
|federal-8812-se-half|1|1|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|2|2|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|3|3|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|4|4|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|ficar|6|6|addmed 277.87 → 277.88|
|ficar|16|16|tfica 12894.07 → 12894.08|
|ga-retirement-exclusion|9|9|tfica 3707.95 → 3707.96|
|hi-wage-base|8|8|fica 17722.57 → 17722.58, v29 17722.57 → 17722.58|
|id-dependent-se|1|1|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|2|2|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|3|3|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|4|4|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|5|5|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|6|6|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependents|33|33|tfica 1204.87 → 1204.88|
|id-dependents|34|34|tfica 1204.87 → 1204.88|
|id-filing|24|24|tfica 1204.87 → 1204.88|
|issue-1283|1|1|siitax 3118.92 → 3118.93, staxbc 3778.92 → 3778.93|
|issue-1302|6|6|siitax 101582.52 → 101582.53, staxbc 101582.52 → 101582.53|
|issue-1417|1|1|fiitax 191482.04 → 191482.05, v28 180082.05 → 180082.04|
|ky-family-size-2025|1|1|tfica 1292.08 → 1292.09|
|ky-family-size-2025|2|2|tfica 1293.61 → 1293.62|
|la-dependents|15|15|tfica 960.07 → 960.08|
|la-dependents|16|16|srate 4.37 → 4.36, tfica 960.07 → 960.08|
|la-dependents|22|22|srate -.77 → -.76|
|la-dependents|33|33|tfica 1059.52 → 1059.53|
|la-dependents|34|34|tfica 1059.52 → 1059.53|
|la-dependents|53|53|tfica 1204.87 → 1204.88|
|la-dependents|54|54|tfica 1204.87 → 1204.88|
|me-dependent-credit-2025|5|5|tfica 11475.76 → 11475.77|
|mi-senergy-home-heating|10|10|srate 1.59 → 1.58|
|mn-exemptions-marriage-credit|5|5|fica 34168.02 → 34168.03, tfica 23716.82 → 23716.83, v29 34168.02 → 34168.03|
|mn-niit-cents|1|1|v28 178104.81 → 178104.80, niit 32301.43 → 32301.44|
|mn-niit-cents|2|2|fiitax 219381.26 → 219381.25, v28 178097.26 → 178097.25|
|mn-niit-cents|3|3|fiitax 250942.64 → 250942.63, v28 211042.62 → 211042.61|
|mt-pension-columns|2|2|tfica 12045.75 → 12045.76|
|mt-single-bracket-2025|4|4|tfica 1969.87 → 1969.88|
|ne-nj-top-rates|4|4|v17 24756.49 → 24756.48|
|ne-nj-top-rates|5|5|v17 24756.49 → 24756.48|
|ne-nj-top-rates|7|7|siitax 540766.26 → 540766.25, fica 242121.59 → 242121.60, v29 242121.59 → 242121.60, staxbc 540766.26 → 540766.25|
|ne-nj-top-rates|8|8|siitax 538742.51 → 538742.50, fica 257593.19 → 257593.20, v29 257593.19 → 257593.20, staxbc 538742.51 → 538742.50|
|ne-nj-top-rates|9|9|siitax 343584.06 → 343584.05, fica 166121.59 → 166121.60, v29 166121.59 → 166121.60, staxbc 343584.06 → 343584.05|
|ne-nj-top-rates|10|10|fiitax 2192890.54 → 2192890.55, siitax 522984.06 → 522984.05, fica 241972.79 → 241972.80, v17 350829.07 → 350829.05, v18 5649170.93 → 5649170.95, v19 2192890.54 → 2192890.55, v28 2192890.54 → 2192890.55, v29 241972.79 → 241972.80, staxbc 522984.06 → 522984.05|
|numlt-age-route|822|478412|frate 39.58 → 39.59|
|numlt-age-route|823|478413|frate 39.58 → 39.59|
|numlt-age-route|824|478416|frate 39.58 → 39.59|
|numlt-age-route|825|478417|frate 39.58 → 39.59|
|numlt-age-route|826|478418|frate 39.58 → 39.59|
|numlt-age-route|827|478492|frate 39.58 → 39.59|
|numlt-age-route|830|478513|frate 39.58 → 39.59|
|numlt-age-route|831|478516|frate 39.58 → 39.59|
|numlt-age-route|832|478517|frate 39.58 → 39.59|
|numlt-age-route|833|478518|frate 39.58 → 39.59|
|numlt-count-route|822|478412|frate 39.58 → 39.59|
|numlt-count-route|823|478413|frate 39.58 → 39.59|
|numlt-count-route|824|478416|frate 39.58 → 39.59|
|numlt-count-route|825|478417|frate 39.58 → 39.59|
|numlt-count-route|826|478418|frate 39.58 → 39.59|
|numlt-count-route|827|478492|frate 39.58 → 39.59|
|numlt-count-route|830|478513|frate 39.58 → 39.59|
|numlt-count-route|831|478516|frate 39.58 → 39.59|
|numlt-count-route|832|478517|frate 39.58 → 39.59|
|numlt-count-route|833|478518|frate 39.58 → 39.59|
|ny-escc-separate|1|1|frate 29.20 → 29.50, srate 7.34 → 7.39|
|ny-escc-separate|2|2|srate 7.28 → 7.27|
|ny-escc-separate|5|5|srate 7.28 → 7.27|
|ny-hoh-bracket|3|3|tfica 2285.05 → 2285.06|
|ny-hoh-bracket|5|5|tfica 2291.17 → 2291.18|
|ny-hoh-worksheet13|1|1|siitax 133139.84 → 133139.85, staxbc 133139.84 → 133139.85|
|ny-hoh-worksheet13|2|2|siitax 123122.89 → 123122.90, staxbc 123122.89 → 123122.90|
|ny-hoh-worksheet13|3|3|siitax 133140.09 → 133140.10, staxbc 133140.09 → 133140.10|
|ny-hoh-worksheet13|4|4|siitax 153174.49 → 153174.50, staxbc 153174.49 → 153174.50|
|ny-separate-schedule|5|5|siitax 115028.44 → 115028.45, staxbc 115028.44 → 115028.45|
|ny-unearned-1987|5|5|srate 8.97 → 8.98|
|payments-2020-returns-eic|4|1804|tfica 4280.17 → 4280.18|
|payments-2020-returns-eic|8|1808|tfica 3193.87 → 3193.88|
|payments-2020-returns-eic|10|1810|tfica 3897.67 → 3897.68|
|payments-2020-returns-eic|28|1837|tfica 3.82 → 3.83|
|payments-2020-returns-limits|8|1708|tfica 1660.81 → 1660.82|
|payments-2020-returns-limits|28|1728|tfica 3.82 → 3.83|
|payments-2020-returns-limits|54|1762|tfica 1191.10 → 1191.11|
|payments-2020-returns-limits|56|1764|tfica 1634.80 → 1634.81|
|payments-2020-returns-limits|79|1793|fica 22577.98 → 22577.99, v29 22577.98 → 22577.99|
|payments-2020-returns|40|702|srate 5.53 → 5.52|
|payments-2020-returns|63|925|srate 7.89 → 7.93|
|payments-2020-returns|84|959|srate 4.61 → 4.60|
|payments-2020-returns|89|967|srate 7.89 → 7.93|
|payments-2020-returns|91|970|srate 5.53 → 5.52|
|payments-2020-returns|92|971|srate 5.53 → 5.52|
|payments-2020-returns|106|1025|srate 1.50 → 1.54|
|payments-2020-returns|175|1320|srate 5.53 → 5.52|
|payments-2020-returns|202|1511|srate 8.01 → 8.08|
|payments-2020-returns|203|1512|srate 1.52 → 1.54|
|payroll-holiday-2011-2012|1|110|fica 17260.42 → 17260.43, tfica 17260.42 → 17260.43, v29 17260.42 → 17260.43|
|payroll-holiday-2011-2012|4|113|fica 18116.02 → 18116.03, tfica 18116.02 → 18116.03, v29 18116.02 → 18116.03|
|payroll-holiday-2011-2012|9|310|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-2011-2012|10|311|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-2011-2012|12|313|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|payroll-holiday-2011-2012|17|510|tfica 12985.32 → 12985.33|
|payroll-holiday-2011-2012|18|511|fica 19971.52 → 19971.53, v29 19971.52 → 19971.53|
|payroll-holiday-2011-2012|19|512|fica 20314.72 → 20314.73, v29 20314.72 → 20314.73|
|payroll-holiday-2011-2012|37|1010|tfica 1795.45 → 1795.46|
|payroll-holiday-2011-2012|40|1013|tfica 1795.45 → 1795.46|
|payroll-holiday-2011-2012|41|1110|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-2011-2012|42|1111|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-2011-2012|44|1113|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|payroll-holiday-options|1|1310|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-options|2|1311|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-options|4|1313|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|ptc-magi-transfers|1|1|tfica 878.98 → 878.99|
|ptc-magi-transfers|2|2|tfica 878.98 → 878.99|
|ptc-magi-transfers|3|3|tfica 878.98 → 878.99|
|ptc-magi-transfers|4|4|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|5|5|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|6|6|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|7|7|tfica 1393.06 → 1393.07|
|ptc-magi-transfers|8|8|tfica 1393.06 → 1393.07|
|ptc-magi-transfers|9|9|tfica 1393.06 → 1393.07|
|se-loss-netting|16|16|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|vt-child-care-contribution-floor|7|7|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|vt-child-care-contribution|4|4|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|wi-standard-deduction|8|8|tfica 8242.87 → 8242.88|
|wv-homestead|6|6|v17 14228.14 → 14228.13|

152 existing rows changed.

</details>

<details>
<summary>Changes on merging through #457 into the previous head</summary>

| File | Data row | ID | Fields before → after |
|---|---:|---:|---|
|ar-2023-zero-bracket|2|2|tfica 5170.63 → 5170.64|
|az-hoh-standard-review|1|1|fica 7673.41 → 7673.42, v29 7673.41 → 7673.42|
|az-hoh-standard-review|6|6|fica 3380.53 → 3380.54, v29 3380.53 → 3380.54|
|census-niit-461l|1|1|fiitax 993697.20 → 993697.18, fica 110597.62 → 110597.63, v28 940353.95 → 940353.93, v29 110597.62 → 110597.63, v40 30557.90 → 30557.91|
|census-niit-461l|2|2|fiitax 1172839.66 → 1172839.63, v28 1048035.69 → 1048035.66, staxbc 207100.26 → 207100.25|
|census-niit-461l|3|4|fica 322328.13 → 322328.14, tfica 205160.23 → 205160.24, v28 2898693.12 → 2898693.11, v29 322328.13 → 322328.14|
|census-niit-461l|4|5|fiitax 946657.89 → 946657.87, fica 113796.82 → 113796.83, v28 896471.95 → 896471.93, v29 113796.82 → 113796.83, v40 29683.16 → 29683.17|
|census-niit-461l|5|6|fiitax 1143229.49 → 1143229.46, v28 1005530.28 → 1005530.25, staxbc 242750.76 → 242750.75|
|census-niit-461l|6|8|fica 325527.33 → 325527.34, tfica 206759.83 → 206759.84, v28 2854959.12 → 2854959.11, v29 325527.33 → 325527.34|
|co-dependent-food|2|2|srate 4.45 → 4.46|
|co-housing-tabor|8|8|tfica 4800.37 → 4800.38|
|co-housing-tabor|16|16|tfica 4800.37 → 4800.38|
|co-housing-tabor|51|51|srate -3.82 → -3.83|
|co-tabor|7|7|srate -3.82 → -3.83|
|co-tabor|10|10|srate -3.82 → -3.83|
|co-tabor|11|11|srate -3.82 → -3.83|
|co-tabor|12|12|srate -3.82 → -3.83|
|ct-dependent-schedule|2|2|srate .37 → .38|
|deduction-convergence|17|3852|v17 27187.15 → 27187.14|
|dependent-filer-divisor|5|8|srate .37 → .38|
|fed-dividend-credit|5|5|fiitax 294605.04 → 294605.05, v19 294605.04 → 294605.05, v28 294605.04 → 294605.05|
|fed-eitc-childless-age-md-earnings|19|19|tfica 1951.51 → 1951.52|
|fed-eitc-childless-age-nj-income|16|16|tfica 1660.81 → 1660.82|
|fed-qbi-sstb-loss|1|1|fica 20394.41 → 20394.42, v29 20394.41 → 20394.42|
|fed-qbi-sstb-loss|7|7|tfica 11296.41 → 11296.42|
|fed-qbi-sstb-loss|13|13|fica 26249.21 → 26249.22, tfica 13258.51 → 13258.52, v29 26249.21 → 26249.22|
|fed-qbi-sstb-loss|15|15|addmed 623.11 → 623.12|
|fed-qbi-sstb-loss|40|40|tfica 17305.52 → 17305.53|
|federal-2025-amt-exemption|2|2|fiitax 354791.51 → 354791.50, v28 316492.01 → 316492.00|
|federal-8812-se-half|1|1|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|2|2|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|3|3|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|federal-8812-se-half|4|4|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|ficar|6|6|addmed 277.87 → 277.88|
|ficar|16|16|tfica 12894.07 → 12894.08|
|ga-retirement-exclusion|9|9|tfica 3707.95 → 3707.96|
|hi-wage-base|8|8|fica 17722.57 → 17722.58, v29 17722.57 → 17722.58|
|id-dependent-se|1|1|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|2|2|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|3|3|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|4|4|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|5|5|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependent-se|6|6|fica 1412.95 → 1412.96, tfica 1412.95 → 1412.96, v29 1412.95 → 1412.96|
|id-dependents|33|33|tfica 1204.87 → 1204.88|
|id-dependents|34|34|tfica 1204.87 → 1204.88|
|id-filing|24|24|tfica 1204.87 → 1204.88|
|investment-interest-review|32|13591|fica 11384.05 → 11384.06, v29 11384.05 → 11384.06|
|investment-interest|23|25|frate -49.47 → -49.48|
|issue-1283|1|1|siitax 3118.92 → 3118.93, staxbc 3778.92 → 3778.93|
|issue-1302|6|6|siitax 101582.52 → 101582.53, staxbc 101582.52 → 101582.53|
|issue-1417|1|1|fiitax 191482.05 → 191482.04, v28 180082.05 → 180082.04|
|ky-family-size-2025|1|1|tfica 1292.08 → 1292.09|
|ky-family-size-2025|2|2|tfica 1293.61 → 1293.62|
|la-dependents|15|15|tfica 960.07 → 960.08|
|la-dependents|16|16|srate 4.37 → 4.36, tfica 960.07 → 960.08|
|la-dependents|22|22|srate -.77 → -.76|
|la-dependents|33|33|tfica 1059.52 → 1059.53|
|la-dependents|34|34|tfica 1059.52 → 1059.53|
|la-dependents|53|53|tfica 1204.87 → 1204.88|
|la-dependents|54|54|tfica 1204.87 → 1204.88|
|me-dependent-credit-2025|5|5|tfica 11475.76 → 11475.77|
|mi-senergy-home-heating|10|10|srate 1.59 → 1.58|
|mn-exemptions-marriage-credit|5|5|fica 34168.02 → 34168.03, tfica 23716.82 → 23716.83, v29 34168.02 → 34168.03|
|mn-niit-cents|1|1|fiitax 219390.25 → 219390.24, v28 178104.81 → 178104.80|
|mn-niit-cents|2|2|fiitax 219381.26 → 219381.25, v28 178097.26 → 178097.25|
|mn-niit-cents|3|3|fiitax 250942.64 → 250942.63, v28 211042.62 → 211042.61|
|mt-pension-columns|2|2|tfica 12045.75 → 12045.76|
|mt-single-bracket-2025|4|4|tfica 1969.87 → 1969.88|
|ne-nj-top-rates|4|4|v17 24756.49 → 24756.48|
|ne-nj-top-rates|5|5|v17 24756.49 → 24756.48|
|ne-nj-top-rates|7|7|siitax 540766.26 → 540766.25, fica 242121.59 → 242121.60, v29 242121.59 → 242121.60, staxbc 540766.26 → 540766.25|
|ne-nj-top-rates|8|8|siitax 538742.51 → 538742.50, fica 257593.19 → 257593.20, v29 257593.19 → 257593.20, staxbc 538742.51 → 538742.50|
|ne-nj-top-rates|9|9|siitax 343584.06 → 343584.05, fica 166121.59 → 166121.60, v29 166121.59 → 166121.60, staxbc 343584.06 → 343584.05|
|ne-nj-top-rates|10|10|fiitax 2192890.54 → 2192890.55, siitax 522984.06 → 522984.05, fica 241972.79 → 241972.80, v17 350829.07 → 350829.05, v18 5649170.93 → 5649170.95, v19 2192890.54 → 2192890.55, v28 2192890.54 → 2192890.55, v29 241972.79 → 241972.80, staxbc 522984.06 → 522984.05|
|numlt-age-route|822|478412|frate 39.58 → 39.59|
|numlt-age-route|823|478413|frate 39.58 → 39.59|
|numlt-age-route|824|478416|frate 39.58 → 39.59|
|numlt-age-route|825|478417|frate 39.58 → 39.59|
|numlt-age-route|826|478418|frate 39.58 → 39.59|
|numlt-age-route|827|478492|frate 39.58 → 39.59|
|numlt-age-route|830|478513|frate 39.58 → 39.59|
|numlt-age-route|831|478516|frate 39.58 → 39.59|
|numlt-age-route|832|478517|frate 39.58 → 39.59|
|numlt-age-route|833|478518|frate 39.58 → 39.59|
|numlt-count-route|822|478412|frate 39.58 → 39.59|
|numlt-count-route|823|478413|frate 39.58 → 39.59|
|numlt-count-route|824|478416|frate 39.58 → 39.59|
|numlt-count-route|825|478417|frate 39.58 → 39.59|
|numlt-count-route|826|478418|frate 39.58 → 39.59|
|numlt-count-route|827|478492|frate 39.58 → 39.59|
|numlt-count-route|830|478513|frate 39.58 → 39.59|
|numlt-count-route|831|478516|frate 39.58 → 39.59|
|numlt-count-route|832|478517|frate 39.58 → 39.59|
|numlt-count-route|833|478518|frate 39.58 → 39.59|
|ny-escc-separate|1|1|frate 29.20 → 29.50, srate 7.34 → 7.39|
|ny-escc-separate|2|2|srate 7.28 → 7.27|
|ny-escc-separate|5|5|srate 7.28 → 7.27|
|ny-hoh-bracket|3|3|tfica 2285.05 → 2285.06|
|ny-hoh-bracket|5|5|tfica 2291.17 → 2291.18|
|ny-hoh-worksheet13|1|1|siitax 133139.84 → 133139.85, staxbc 133139.84 → 133139.85|
|ny-hoh-worksheet13|2|2|siitax 123122.89 → 123122.90, staxbc 123122.89 → 123122.90|
|ny-hoh-worksheet13|3|3|siitax 133140.09 → 133140.10, staxbc 133140.09 → 133140.10|
|ny-hoh-worksheet13|4|4|siitax 153174.49 → 153174.50, staxbc 153174.49 → 153174.50|
|ny-separate-schedule|5|5|siitax 115028.44 → 115028.45, staxbc 115028.44 → 115028.45|
|ny-unearned-1987|5|5|srate 8.97 → 8.98|
|payments-2020-returns-eic|4|1804|tfica 4280.17 → 4280.18|
|payments-2020-returns-eic|8|1808|tfica 3193.87 → 3193.88|
|payments-2020-returns-eic|10|1810|tfica 3897.67 → 3897.68|
|payments-2020-returns-eic|28|1837|tfica 3.82 → 3.83|
|payments-2020-returns-limits|8|1708|tfica 1660.81 → 1660.82|
|payments-2020-returns-limits|28|1728|tfica 3.82 → 3.83|
|payments-2020-returns-limits|54|1762|tfica 1191.10 → 1191.11|
|payments-2020-returns-limits|56|1764|tfica 1634.80 → 1634.81|
|payments-2020-returns-limits|79|1793|fica 22577.98 → 22577.99, v29 22577.98 → 22577.99|
|payments-2020-returns|40|702|srate 5.53 → 5.52|
|payments-2020-returns|63|925|srate 7.89 → 7.93|
|payments-2020-returns|84|959|srate 4.61 → 4.60|
|payments-2020-returns|89|967|srate 7.89 → 7.93|
|payments-2020-returns|91|970|srate 5.53 → 5.52|
|payments-2020-returns|92|971|srate 5.53 → 5.52|
|payments-2020-returns|106|1025|srate 1.50 → 1.54|
|payments-2020-returns|175|1320|srate 5.53 → 5.52|
|payments-2020-returns|202|1511|srate 8.01 → 8.08|
|payments-2020-returns|203|1512|srate 1.52 → 1.54|
|payroll-holiday-2011-2012|1|110|fica 17260.42 → 17260.43, tfica 17260.42 → 17260.43, v29 17260.42 → 17260.43|
|payroll-holiday-2011-2012|4|113|fica 18116.02 → 18116.03, tfica 18116.02 → 18116.03, v29 18116.02 → 18116.03|
|payroll-holiday-2011-2012|9|310|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-2011-2012|10|311|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-2011-2012|12|313|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|payroll-holiday-2011-2012|17|510|tfica 12985.32 → 12985.33|
|payroll-holiday-2011-2012|18|511|fica 19971.52 → 19971.53, v29 19971.52 → 19971.53|
|payroll-holiday-2011-2012|19|512|fica 20314.72 → 20314.73, v29 20314.72 → 20314.73|
|payroll-holiday-2011-2012|37|1010|tfica 1795.45 → 1795.46|
|payroll-holiday-2011-2012|40|1013|tfica 1795.45 → 1795.46|
|payroll-holiday-2011-2012|41|1110|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-2011-2012|42|1111|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-2011-2012|44|1113|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|payroll-holiday-options|1|1310|fica 17482.27 → 17482.28, tfica 9832.27 → 9832.28, v29 17482.27 → 17482.28|
|payroll-holiday-options|2|1311|fica 15346.27 → 15346.28, v29 15346.27 → 15346.28|
|payroll-holiday-options|4|1313|fica 18337.87 → 18337.88, tfica 10687.87 → 10687.88, v29 18337.87 → 18337.88|
|ptc-magi-transfers|1|1|tfica 878.98 → 878.99|
|ptc-magi-transfers|2|2|tfica 878.98 → 878.99|
|ptc-magi-transfers|3|3|tfica 878.98 → 878.99|
|ptc-magi-transfers|4|4|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|5|5|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|6|6|tfica 4739.17 → 4739.18|
|ptc-magi-transfers|7|7|tfica 1393.06 → 1393.07|
|ptc-magi-transfers|8|8|tfica 1393.06 → 1393.07|
|ptc-magi-transfers|9|9|tfica 1393.06 → 1393.07|
|se-loss-netting|16|16|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|vt-child-care-contribution-floor|7|7|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|vt-child-care-contribution|4|4|fica 7064.77 → 7064.78, tfica 7064.77 → 7064.78, v29 7064.77 → 7064.78|
|wi-standard-deduction|8|8|tfica 8242.87 → 8242.88|
|wv-homestead|6|6|v17 14228.14 → 14228.13|

154 existing rows changed.

</details>
