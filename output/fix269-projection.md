Pushed the projected property tax fix to `fix/state-property-credits`. CI passed on `b8fb731` for Linux, macOS, Windows and bounds (push run 49772594620).

`c82866a` contains the dispatcher, West Virginia and active regressions. `b8fb731` preserves the #233 examples under `tests/pending/projection/`. This last commit adds the report and reproduction CSV.

## Diff

Base `7079087` includes main `bf7140c` and the three state branches. The only executable changes are in two fixed-form files.

* `src/statax.for` saves the exact COMMON value and divides it by the same factor as the trial array only when the effective state year exceeds 2025. The invalid-state return and pre-1977 stop precede the save. Every case, including the default, joins at the restore before the results are scaled. Compared with `c5e3013`, both the save and restore are conditional. No reverse multiplication or rounding can accumulate over passes.
* `src/49wv.for` uses the already deflated payment. Its federal AMT test and $10 refund test still use reported cents.
* `tests/{cases,expected}/state-property-credits-projected.csv` covers the election, other states, repeated calls and a following ordinary record. Only rows 8310 and 8389 change in the existing `state-property-credits-il-mo-wi-in-ks-me-ca.csv` snapshot. Main had no `changelog.d/`.

### Saved payment inventory

All matches of `grep -lE '\bd51\b' src/*.for` on the result are below. Paths are relative to `src/`. Projection calls the 2025 routine.

| File | Projected-year behavior |
|---|---|
| tcalc.for | Writes the current unscaled payment before the deduction trials and again on each marginal run. The historical qualifying-return call has no projected payment year. |
| statax.for | Supplies law-year dollars to the selected routine, then restores the original. |
| 00util.for | The function returns the common payment to Michigan. The renter test for California (05ca.for) checks positive rent and payment below one law-year dollar. |
| 03az.for | Caps relief by the larger of the scaled payment and rent equivalent. |
| 06co.for | Only historical property relief reads it. No projected use. |
| 07ct.for | Caps the scaled payment at $300 before the phaseout. |
| 07ct77.for | Legacy schedule only. |
| 14il.for | Uses 5% of the scaled payment, limited by tax. The old rebate is inactive. |
| 15in.for | Limits the scaled owner deduction to $2,500 ($1,250 separate). |
| 17ks.for | Eligible seniors get 75% in the credit fields. Liability treatment remains under #327. |
| 20me.for | Combines it with the rent equivalent before the base and income tests. |
| 22ma.for | Compares the greater of payment and rent equivalent with the senior income floor. |
| 23mi.for | Calls d51() for the homestead base, including on a trial with itemized deductions cleared. |
| 26mo.for | Adds the payment to capped rent relief, then uses owner or part-year limits. |
| 27mt.for | Historical use through 2023. The optional current calculation uses the intact deflated trial slot. |
| 31nj.for | Adds 18% of rent and compares the deduction saving with the credit. |
| 31nj77.for | Historical deductions and rebates only. |
| 32nm.for | Subtracts the senior table amount from tax plus rent equivalent. |
| 33ny.for | Tests tax plus rent equivalent against the income floor. A positive excess qualifies for the table amount. |
| 37ok.for | Uses the scaled payment for relief above 1% of household income. See the separate income issue below. |
| 40ri.for | Uses tax plus rent equivalent less the income share. |
| 46vt.for | Historical homeowner code only. In the modern routine a rent-only assignment supersedes the trial payment. |
| 49wv.for | One division in total. The homestead excess and both reported-dollar tests keep the same inputs. |
| 50wi.for | Uses the scaled payment in both the school credit and Schedule H. |
| 50wi77.for | Legacy schedule only. |

## Projected cases

All inputs are synthetic. Assume qualifying principal homes, full-year residence, no disqualifying facts and only the income shown in the [projected case file](../tests/cases/state-property-credits-projected.csv). The federal year stays at 2025. Option 79 adds one or two years to the state year. `xndxa` in `src/misc.for` stores single-precision literals in a double-precision array, giving F = float32(3.10173) / float32(3.01137) = 1.0300063314485193 for 2026. For 2027 use 1.03F = 1.0609065213919748. Divide payments and income by the applicable factor, apply 2025 rules, then multiply the result by the factor. Calculations use the continuous model and round the final output to cents.

### New Jersey

[2025 NJ-1040, Worksheets G and H, pp. 28–29](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2025/1040i.pdf#page=31) include 18% of rent and compare tax saved with $50. Each single filer has $32,000 wages and one $1,000 exemption. Taxable income before the election is 32,000/F − 1,000 = 30,067.77. The [single schedule](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2025/1040i.pdf#page=65) gives B = 280 + 1.75% × (30,067.77 − 20,000) ≈ 456.18598. Projected before relief, FB ≈ 469.87445. TAXSIM's $0.001 dividend has no effect at displayed cents here. All deductions are below $15,000 and remain in the same bracket.

| Row and cost in projected dollars | Cost / F | Saving at 1.75% | Main | 7079087 | Head | Expected state tax |
|---|---:|---:|---:|---:|---:|---|
| 1 owner 2,900 | 2,815.52 | 49.27154 | 417.60 | 417.60 | 418.37 | F(B − 50) = 418.37 |
| 2 owner 2,857.15 | 2,773.91 | 48.54351 | 418.37 | 418.37 | 418.37 | F(B − 50) = 418.37 |
| 3 successive homes 2,000 + .18 × 5,000 | 2,815.52 | 49.27154 | 418.07 | 418.07 | 418.37 | F(B − 50) = 418.37 |
| 4 owner 6,000 | 5,825.21 | 101.94112 | 361.72 | 361.72 | 364.87 | FB − .0175 × 6,000 = 364.87 |
| 5 same, 30,000 interest | 5,825.21 | 101.94112 | 364.87 | 361.72 | 364.87 | Same deduction = 364.87 |
| 6 tenant .18 × 16,349.30 | 2,857.14166 | 49.999979 | 315.37 | 418.37 | 418.37 | F(B − 50) = 418.37 |

Row 2 keeps main's coincidentally correct rounded liability but now elects the credit. Row 5 keeps main's correct itemized result. The NJ branch had already removed the $150 tenant award on row 6. Its saving is just below $50 before rounding.

### Other jurisdictions

The row number refers to the new CSV. The table shows the component under test. v36 is state taxable income, v37 reports property relief and v40 reports credits. F here denotes the factor for each row’s state year. P and W are the input payment and wages in projected dollars. For example, F × (P/F − .04 × W/F) = P − .04W.

| Row, state and field | Main | 7079087 | Head | Expected and basis |
|---|---:|---:|---:|---|
| 7 / 9 IL v37 | 0 | 106.09 | 100 | [5%](https://tax.illinois.gov/research/publications/pubs/illinois-property-tax-credit.html) × 2,000 = 100, srate −5% with seven passes or automatic convergence |
| 8 IL v37, unshifted | 0 | 30 | 30 | Same 5% × 600 = 30, srate −5% |
| 10 AZ v37 | 200 | 206 | 200 | [§43-1072](https://www.azleg.gov/ars/43/01072.htm) limits the low-income senior amount to P = 200 |
| 11 CT v37 | 0 | 206 | 200 | [Schedule 3](https://portal.ct.gov/-/media/drs/forms/2025/income/2025-ct-1040-instructions_1225.pdf#page=27) gives min(200, 300F) = 200 below 49,500F |
| 12 IN v36 | 29,000 | 27,969.99 | 28,000 | [Schedule 2](https://www.in.gov/dor/i-am-a/individual/deductions/) removes min(1,000, 2,500F) = 1,000 from row 28, saving 30 at 3%. With a full exemption expect 27,969.99 (#233) |
| 13 KS v37 | 0 | 463.50 | 450 | [K-40PT 10–12](https://www.ksrevenue.gov/pdf/k-40pt25.pdf) gives 75% × 600 = 450 below 25,380F |
| 14 ME v37 | 0 | 654.01 | 600 | [PTFC 8–13](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_ptfc_fillable.pdf#page=2) gives 1,800 − .04 × 30,000 = 600 below the cap |
| 15 MA v40 | 0 | 1,222.13 | 1,072.10 | [Schedule CB](https://www.mass.gov/doc/2025-schedule-cb-circuit-breaker-credit/download) gives 5,000 − .10 × (40,000 − [700](https://www.mass.gov/doc/2025-form-1-instructions/download#page=10)F) = 1,072.10 |
| 16 MI v37 | 0 | 468.01 | 432 | [MI-1040CR 34–41](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2025/MI-1040CR.pdf#page=2) gives .60 × (2,000 − .032 × 40,000) = 432, srate −60% |
| 17 MO v37 | 593.75 | 618 | 600 | [MO-PTC](https://dor.mo.gov/forms/Property%20Tax%20Claim%20Chart_2025.pdf#page=1) gives min(600, 1,100F) = 600 below 14,300F |
| 18 NM v37 | 179.40 | 185.40 | 179.40 | [PIT-RC Table 2](https://realfile.tax.newmexico.gov/2025pit-rc-ins.pdf#page=6) gives min(250F, 200 − 20F) = 179.40 |
| 19 NY v37 | 0 | 77.25 | 0 | [IT-214 18–20](https://www.tax.ny.gov/pdf/2025/inc/it214_2025_fill_in.pdf#page=3) gives 0 since 103 < .035 × 3,000 = 105 |
| 20 NY v37 | 0 | 77.25 | 77.25 | Same Table B gives 75F = 77.25 since 107 > 105 |
| 21 OK v37 | 150 | 154.50 | 150 | [538-H 15–17](https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/current/538-H.pdf#page=2) gives min(200F, 150 − .01 × 0) = 150 |
| 22 RI v37 | 350 | 365 | 350 | [RI-1040H](https://tax.ri.gov/sites/g/files/xkgbur541/files/2026-01/2025%201040H_w.pdf) gives min(700F, 500 − .03 × 5,000) = 350 |
| 23 WV v37 | 320 | 320 | 320 | [§11-21-23](https://code.wvlegislature.gov/pdf/11-21-23/) gives min(1,000F, 1,600 − .04 × 32,000) = 320 |
| 24 WI v37 | 0 | 123.07 | 119.48 | [Form 1 school credit](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-inst.pdf#page=20) gives .12 × 995.67 = 119.48, also 116F at 966.66 |
| 25 WI v40 | 819.89 | 844.49 | 819.89 | [Schedule H](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleH-inst.pdf#page=26) gives .80 × 1,024.86 = 819.89 with zero reduction, also 796F at 995 |
| 26 MT v37 | 600 | 600 | 600 | [Schedule 2EC](https://revenue.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2025_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=10) gives min(600, 1,150F) = 600 with no income reduction, option 30 = 1 |
| 27 CA v40 | 219.39 | 157.59 | 219.39 | [Form 540](https://www.ftb.ca.gov/forms/2025/2025-540-booklet.html) gives (153 + 60)F = 219.39 assuming an eligible tenant who paid possessory-interest tax. At 1/F < 1 the proxy admits this claim. |
| 28 IN v36 | 29,000 | 29,000 | 29,000 | No owner payment. With one [exemption](https://secure.in.gov/dor/files/reference/ib117.pdf#page=2) expect 30,000 − 1,000F = 28,969.99 (#233). |

### Snapshot changes and repeatability

Both 8310 and 8389 now get 5% × 2,000 = 100 instead of 103.00 in v37 and v40. Their property marginal rate is −5% instead of −5.15% and state tax rises from 1,735.92 to 1,738.93. The difference includes cent rounding of unrounded tax and credit. On the itemized trial 8310, v17 rises from 3,735.92 to 3,738.93, v18 falls from 36,264.08 to 36,261.08, and fiitax, v19 and v28 fall from 4,113.19 to 4,112.83. The deductible increment is 95 cents per dollar, so frate goes from −11.38% to −11.40% at 12%. No other existing snapshot changes.

Rows 7 and 9 match in every output except ID across seven forced passes and normal convergence, including mtr 51. Between them, 8 reads $600 and gives $30. All three also matched in isolation. The Indiana pair measures the $1,000 deduction independently of #233. The West Virginia checks include the unchanged projected standard and itemized rows 9–10 in `wv-homestead.csv` (1,500 − .04 × 32,000 = 220). New row 23 hits TAXSIM's −99% display floor for a dollar-for-dollar credit.

## Review reproductions

[The 55 synthetic inputs](fix269-review.csv) include every CSV row in the review, the two adjacent Illinois EIC years, New York's 2024 analogy, two printed-table controls and both trials for DC and Minnesota. Main is `bf7140c`. I built and ran each revision separately. Amounts are dollars except srate in percent. Each finding links to the official basis for the expected value. Only 8310 and 8389 differ from `7079087` or from their respective state branch among the branch-specific reproductions.

| Finding and field | Row | Main | 276b6e6 | Head | Expected |
|---|---:|---:|---:|---:|---:|
| [IL 2001 EIC cap](https://taxarchive.illinois.gov/content/dam/soi/en/web/taxarchive/forms/income-tax/2001/ind/il-1040-instr.pdf#page=17) siitax | 8401 | 0 | 50 | 0 | 0 |
| [IL 2000 EIC cap](https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K212) siitax | 14002 | 0 | 50 | 0 | 0 |
| [IL 2002 EIC cap](https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K212) siitax | 14003 | 0 | 50 | 0 | 0 |
| [IL projection, itemized](https://tax.illinois.gov/research/publications/pubs/illinois-property-tax-credit.html) v37 / srate | 8310 | 100 / -5 | 103 / -5.15 | 100 / -5 | 100 / −5 |
| [IL projection, standard](https://tax.illinois.gov/research/publications/pubs/illinois-property-tax-credit.html) v37 / srate | 8389 | 0 / 0 | 103 / -5.15 | 100 / -5 | 100 / −5 |
| [NY 2020 mixed payments](https://www.tax.ny.gov/pdf/2020/inc/it214i_2020.pdf#page=3) v37 | 8393 | 20 | 8 | 32 | 32 |
| [NY 2020 owner fraction](https://www.tax.ny.gov/pdf/2020/inc/it214i_2020.pdf#page=3) v37 | 8364 | 0 | 16 | 32 | 32 |
| [NY 2024 household income](https://www.tax.ny.gov/pdf/2024/inc/it214_2024_fill_in.pdf#page=2) v37 | 8501 | 0 | 103 | 0 | 0 |
| [NY 2025 rent limit](https://www.tax.ny.gov/pdf/2025/inc/it214i_2025.pdf#page=2) v37 | 8326 | 0 | 50 | 0 | 0 |
| [NY 2024 rent limit](https://www.tax.ny.gov/pdf/2024/inc/it214_2024_fill_in.pdf#page=2) v37 | 8327 | 0 | 45 | 0 | 0 |
| [MO owner ceiling](https://revisor.mo.gov/main/OneSection.aspx?section=135.030) v37 / siitax | 8206 | 0 / 946.11 | 575 / 371.11 | 0 / 946.11 | 0 / 946.11 |
| [MO owner chart](https://dor.mo.gov/forms/MO-PTC%20Claim%20Chart_2024.pdf) v37 | 8357 | 0 | 740.94 | 1,093.96 | 1,078 printed |
| [MO owner chart, option 88](https://dor.mo.gov/forms/MO-PTC%20Claim%20Chart_2024.pdf) v37 | 9357 | 0 | 740.94 | 1,078 | 1078 |
| [CT separate, 70k](https://portal.ct.gov/-/media/drs/forms/2024/income/2024-ct-1040-instructions_1224.pdf#page=26) v37 | 8342 | 0 | 165 | 0 | 0 |
| [CT separate, 40k](https://portal.ct.gov/-/media/drs/forms/2024/income/2024-ct-1040-instructions_1224.pdf#page=26) v37 | 8344 | 0 | 300 | 257.25 | 255 printed |
| [CT separate, 40k, option 88](https://portal.ct.gov/-/media/drs/forms/2024/income/2024-ct-1040-instructions_1224.pdf#page=26) v37 | 9344 | 0 | 300 | 255 | 255 |
| [WI separate cap](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-inst.pdf#page=20) v37 / siitax | 8207 | 0 / 1,257.07 | 300 / 957.07 | 150 / 1,107.07 | 150 / 1107.07 |
| [IN separate cap](https://forms.in.gov/Download.aspx?id=16353#page=1) v36 / siitax | 8201 | 29,000 / 884.50 | 28,500 / 869.25 | 28,000 / 854 | 28000 / 854 |
| [KS claimant eligibility](https://www.ksrevenue.gov/pdf/ip06.pdf#page=7) v37 / siitax | 8203 | 0 / 446.25 | 165 / 281.25 | 0 / 446.25 | 0 / 446.25 |
| [KS senior income limit](https://www.ksrevenue.gov/pdf/k-40pt24.pdf#page=1) v37 / v40 | 8204 | 0 / 125 | 450 / 575 | 0 / 125 | 0 / 125 |
| [ME 2024 senior base](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_Form%201040ME_Sch%20PTFC_ff_0.pdf#page=2) v37 / siitax | 8373 | 0 / 5,160.19 | 100 / 5,060.19 | 0 / 5,160.19 | 0 / 5160.19 |
| [NJ 2024 filing threshold](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2024/1040i.pdf#page=27) v37 / staxbc | 8106 | 0 / 126 | 50 / 126 | 0 / 0 | 0 / 0 |
| [NJ 2019 filing threshold](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2019/1040i.pdf#page=25) v37 / staxbc | 8107 | 0 / 126 | 50 / 126 | 0 / 0 | 0 / 0 |
| [NJ 1985 mixed homes](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=6) v36 / staxbc | 8101 | 14,000 / 280 | 10,750 / 215 | 12,100 / 242 | 12100 / 242 |
| [NJ 1985 minimum](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=4) v36 | 8110 | 35,000 | 32,075 | 32,400 | 32400 |
| [NJ 1985 minimum, option 88](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=4) v36 | 8111 | 35,000 | 32,400 | 32,400 | 32400 |
| [NJ 1990 rebate](https://repo.njstatelib.org/server/api/core/bitstreams/69f48cd4-0393-4678-8522-48dd5d3b89be/content#page=4) v37 | 8377 | 0 | 90 | 500 | 500 |
| [NJ 1997 dual benefits](https://pub.njleg.state.nj.us/Bills/9697/PL96/60_.PDF#page=4) v37 / siitax | 8378 | 0 / 437.50 | 37.50 / 400 | 127.50 / 310 | 127.50 / 310 |
| [NJ 2002 election](https://www.nj.gov/treasury/taxation/pdf/pubs/soi_tables2002.pdf#page=92) v36 / siitax | 8108 | 41,000 / 772.75 | 41,000 / 722.75 | 39,000 / 682.50 | 39000 / 682.50 |
| [NJ 2009 at 300k](https://pub.njleg.state.nj.us/Bills/2008/PL09/69_.HTM) v36 / v37 | 8321 | 299,000 / 0 | 295,000 / 0 | 299,000 / 50 | 299000 / 50 |
| [NJ 2009 at 200k](https://www.nj.gov/treasury/taxation/pdf/pubs/soi_tables2009.pdf#page=181) v36 / v37 | 8322 | 199,000 / 0 | 189,000 / 0 | 194,000 / 0 | 194000 / 0 |
| [CO 1977 supplement limit](https://content.leg.colorado.gov/sites/default/files/digest1977.pdf#page=193) v40 | 8345 | 7 | 62 | 57 | 57 |
| [CO 1977 control](https://content.leg.colorado.gov/sites/default/files/digest1977.pdf#page=193) v40 | 8346 | 7 | 7 | 7 | 7 |
| [NY 1978 senior fraction](https://www.tax.ny.gov/pdf/memos/income/m78_5i.pdf#page=4) v37 | 8363 | 0 | 200 | 132.50 | 132.50 |
| [NJ 1977 proxy](https://dspace.njstatelib.org/server/api/core/bitstreams/81719bb2-4a7b-4133-8a4b-5dd24cadc0f3/content#page=38) v37 | 9101 | 35 | 65 | 65 | 65 proxy |
| [CA exempt owner proxy](https://www.ftb.ca.gov/forms/2024/2024-540-booklet.html) v40 | 501 | 209 | 149 | 149 | 149 proxy |
| [CA tenant](https://www.ftb.ca.gov/forms/2024/2024-540-booklet.html) v40 | 502 | 209 | 209 | 209 | 209 |
| [NY 1979 deduction](https://www.tax.ny.gov/pdf/memos/income/m78_5i.pdf#page=5) v36 | 9204 | 4,400 | 4,400 | 4,400 | 3950 |
| [WI interest, default](https://www.revenue.wi.gov/TaxForms2024/2024-Form1.pdf#page=4) siitax | 8211 | 8,056.26 | 8,056.26 | 8,056.26 | 7856.26 |
| [WI interest control](https://www.revenue.wi.gov/TaxForms2024/2024-Form1.pdf#page=4) siitax | 8212 | 8,056.26 | 8,056.26 | 8,056.26 | 8056.26 |
| [WI interest, option 51=3](https://www.revenue.wi.gov/TaxForms2024/2024-Form1.pdf#page=4) siitax | 8213 | 7,856.26 | 7,856.26 | 7,856.26 | 7856.26 |
| [WI gift](https://www.revenue.wi.gov/TaxForms2024/2024-Form1.pdf#page=4) srate | 8348 | 0 | 0 | 0 | −5 |
| [VT gift](https://tax.vermont.gov/press-release/new-charitable-contribution-tax-credit) srate | 8349 | 0 | 0 | 0 | −5 |
| [CO gift](https://tax.colorado.gov/income-tax-topics-charitable-contributions) srate | 8350 | 0 | 0 | 0 | −2.125 |
| [MN gift](https://www.revenue.state.mn.us/sites/default/files/2025-11/m1m-24.pdf#page=3) srate | 8351 | 0 | 0 | 0 | −1.70 |
| [AZ gift](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2024_140_f.pdf#page=3) srate | 8352 | 0 | 0 | 0 | −0.825 |
| [NC gift](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1997-1998/SL1998-183.html) srate | 8353 | 0 | 0 | 0 | −2.80 |
| [MA 2001 gift](https://www.mass.gov/regulations/830-CMR-6232-reg-fact-sheet) srate | 8354 | 0 | 0 | 0 | −5.60 |
| [MA 2024 gift](https://www.mass.gov/regulations/830-CMR-6232-charitable-contribution-deduction) srate | 8355 | 0 | 0 | 0 | −5 |
| [NJ 1990 mixed lookup](https://repo.njstatelib.org/server/api/core/bitstreams/69f48cd4-0393-4678-8522-48dd5d3b89be/content#page=4) v37 | 9001 | 75,000 | 50 | 53.75 | 53.75 |
| [NJ 1990 tenant lookup](https://repo.njstatelib.org/server/api/core/bitstreams/69f48cd4-0393-4678-8522-48dd5d3b89be/content#page=4) v37 | 9002 | 75,000 | 75,000 | 32.50 | 32.50 |
| [DC standard](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2024_Schedule%20_H_121824.pdf#page=3) v37 | 9601 | 0 | 0 | 0 | 1375 |
| [DC itemized](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2024_Schedule%20_H_121824.pdf#page=3) v37 | 9602 | 1,375 | 1,375 | 1,375 | 1375 |
| [MN standard](https://www.revenue.state.mn.us/sites/default/files/2026-03/m1pr-inst-24.pdf#page=18) v37 | 9603 | 0 | 0 | 0 | 1497 |
| [MN itemized](https://www.revenue.state.mn.us/sites/default/files/2026-03/m1pr-inst-24.pdf#page=18) v37 | 9604 | 1,480.99 | 1,480.99 | 1,480.99 | 1497 |

### Interpretation and remaining review findings

* The review quotes printed amounts for two default calculations. Missouri 8357 uses 1,100 − 14,500 × (200/300) / 1,600 = 1,093.96 since `9bef3b9`, which followed the original state report. With option 88, 9357 rounds 1,087.50 − 14,450 / 1,600 to 1,078. Connecticut 8344 takes 15% × 4,750/5,000 off 300. The full step in 9344 gives 255. Both defaults still differ from the forms and both match their merged parents.
* For 9101 the model lacks equalized value and the municipal rate. At $30,000 and 2% the example would pay $175. For 501, a qualifying California tenant paying possessory-interest tax could receive $209. The $149 result assumes a homeowner exemption. Both proxies are documented in the source. The old $75,000 readings on 9001/9002 were out-of-range lookups. The separate filer's split-year rebate is (150 + 65)/4, and the tenant-only amount is 65/2.
* New York 9204 still misses the historical $450 deduction election. Wisconsin 8211 still loses $200. Gift probes 8348–55 still give zero on the ordinary trial (#254). With option 51 = 3, the respective rates are −5, −5, −2.12, 0, −0.63, −2.80, −5.60 and 0. Minnesota's unused subtraction, Arizona's 25% in place of 33% and the missing modern Massachusetts deduction survive that trial.
* DC 9601 and Minnesota 9603 still lose the payment on a cleared trial. DC 9602 reaches the cap. Minnesota 9604 also differs from the printed table. [M1PR line 8](https://www.revenue.state.mn.us/sites/default/files/2026-03/m1pr-24.pdf#page=1) reduces $20,000 by $5,050, giving $14,950, versus the model's $5,500 subtraction and interpolation. These paths do not consume the saved payment.
* The 58 additional probes cover the review's Illinois, Michigan, Indiana and California trial and omission checks and the eight naive gift trials. In 2024 Illinois gave 100 / −5% (zero payment 0 / −5%), Michigan 624 / −60% and Indiana 28,000 / −3.05%, including the property omission. Shifting Indiana to 2025 gave −3%. Option 30 suppressed rates. California retained 149 / 209 on all three explicit trials with federal omission.
* All 46 original `state-property-credits-standard-pass` cases matched `7079087`. Against `276b6e6` only MO 2601 moved. The default now gives 587 − 14,400 × (100/300) / 1,600 = 584, srate 3.02%. Option 88 reproduces [the $578 chart result](https://dor.mo.gov/forms/MO-PTC%20Claim%20Chart_2024.pdf). The 2008–09 federal standard add-on (#234) remains outside this work. Michigan heating row 10 still has v13 / v17 of 27,700 / 0 versus main's 0 / 2,000.06 with the same −1,625.60 state tax. [2020 NJ Worksheet H](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2020/1040i.pdf#page=30) saves 4,000 × 1.75% on payments rows 1505/1506. Main's −681.57 / −664.32 become −751.57 / −734.32 on both `276b6e6` and this head.

### Original standard deduction cases

These 46 rows come from [the existing fixture](../tests/cases/state-property-credits-standard-pass.csv). Values in each cell follow the order of the row IDs. For WI 5003 the offset is staxbc less siitax. For VT 4601 the $100 uses the modeled 1987 income bracket. The cited history establishes the removal of the cap but does not resolve that breakpoint.

| Finding and field | Row | Main | 276b6e6 | Head | Expected |
|---|---:|---:|---:|---:|---:|
| [AZ payment v37](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2024_140PTC_f.pdf#page=2) | 301 / 302 | 100 / 0 | 100 / 100 | 100 / 100 | 100 / 100 |
| [CA exemption proxy v40](https://www.ftb.ca.gov/forms/2024/2024-540-booklet.html) | 501 / 502 | 209 / 209 | 149 / 209 | 149 / 209 | 149 / 209 |
| [CO payment v40](https://content.leg.colorado.gov/sites/default/files/digest1980.pdf#page=76) | 601 / 602 | 50 / 0 | 50 / 50 | 50 / 50 | 50 / 50 |
| [CT payment v37](https://portal.ct.gov/-/media/DRS/Forms/2009Forms/Incometax/CT1040pdf.pdf#page=4) | 8 / 701 | 500 / 0 | 500 / 500 | 500 / 500 | 500 / 500 |
| [CT cap v37](https://portal.ct.gov/-/media/drs/forms/2024/income/ct-1040_1224.pdf#page=4) | 702 | 0 | 300 | 300 | 300 |
| [IL subtraction v36](https://taxarchive.illinois.gov/content/dam/soi/en/web/taxarchive/research/statistics/prior-year-annual-reports/annual-report-2003.pdf#page=13) | 1404 | 17000 | 16500 | 16500 | 16500 |
| [IL credit v37](https://taxarchive.illinois.gov/content/dam/soi/en/web/taxarchive/research/statistics/prior-year-annual-reports/annual-report-2003.pdf#page=13) | 7 / 1401 | 125 / 0 | 125 / 100 | 125 / 100 | 125 / 100 |
| [IL credit v37](https://www.ilga.gov/Legislation/PublicActs/PrinterFriendly/102-0700) | 1402 / 1403 | 0 / 0 | 100 / 30.94 | 100 / 30.94 | 100 / 30.94 |
| [IN payment v36](https://forms.in.gov/Download.aspx?id=2969#page=18) | 6 / 1501 | 28000 / 29000 | 28000 / 28000 | 28000 / 28000 | 28000 / 28000 |
| [IN cap v36](https://forms.in.gov/Download.aspx?id=16353) | 1502 | 29000 | 26500 | 26500 | 26500 |
| [IN payment v36](https://forms.in.gov/download.aspx?id=10879#page=10) | 1503 | 1400 | 400 | 400 | 400 |
| [KS homestead v37](https://kslegislature.gov/b2023_24/laws/079_000_0000_chapter/079_045_0000_article/079_045_0008_section/079_045_0008_k/) | 1701 | 0 | 300 | 300 | 300 |
| [KS senior v37](https://www.ksrevenue.gov/pdf/k-40pt24.pdf#page=2) | 1702 | 0 | 450 | 450 | 450 |
| [ME relief v37](https://legislature.maine.gov/legis/statutes/36/title36sec5219-KK.html) | 2001 | 0 | 600 | 600 | 600 |
| [ME relief v37](https://www.legislature.maine.gov/legis/statutes/36/title36sec5219-II.html) | 2002 | 0 | 200 | 200 | 200 |
| [MA senior v40](https://www.mass.gov/doc/2024-schedule-cb-circuit-breaker-credit/download) | 2201 | 0 | 1070 | 1070 | 1070 |
| [MI homestead v37](https://www.michigan.gov/treasury/-/media/Project/Websites/treasury/MISC_6/IIT_2009.pdf#page=31) | 9 / 2302 | 450 / 0 | 450 / 270 | 450 / 270 | 450 / 270 |
| [MI homestead v37](https://www.michigan.gov/taxes/-/media/Project/Websites/taxes/Forms/IIT/TY2024/MI-1040CR-Instructions.pdf#page=9) | 2301 | 0 | 624 | 624 | 624 |
| [MO chart v37](https://dor.mo.gov/forms/MO-PTC%20Claim%20Chart_2024.pdf#page=2) | 2601 | 0 | 578 | 584 | 578 |
| [MT credit v40](https://archive.legmt.gov/bills/2011/Minutes/Senate/Exhibits/tas54a05.pdf#page=6) | 2701 | 0 | 140 | 140 | 140 |
| [MT credit v37](https://leg.mt.gov/content/Committees/Interim/2019-2020/Revenue/Meetings/July-2020/Tax-Credit-Review/2EC-evaluation.pdf#page=3) | 2702 | 0 | 115 | 115 | 115 |
| [NJ election v37](https://nj.gov/njbonds/treasury/taxation/pdf/pubs/soi_tables2009.pdf#page=182) | 10 / 3101 | 50 / 0 | 50 / 50 | 50 / 50 | 50 / 50 |
| [NJ minimum v37](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=4) | 3102 | 0 | 32.5 | 32.5 | 32.50 |
| [NJ deduction v36](https://repo.njstatelib.org/server/api/core/bitstreams/bf51306e-3d30-4f1d-8303-beed749ef46c/content#page=4) | 3104 | 14000 | 10750 | 10750 | 10750 |
| [NJ rebate v37](https://www.nj.gov/treasury/taxation/pdf/annual/1997.pdf#page=26) | 3105 | 0 | 90 | 90 | 90 |
| [NJ election v37](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2024/1040i.pdf#page=31) | 3103 / 3106 / 3107 | 0 / 0 / 90 | 50 / 0 / 50 | 50 / 0 / 50 | 50 / 0 / 50 |
| [NM senior v37](https://realfile.tax.newmexico.gov/2022pit-rc-ins.pdf#page=6) | 3201 | 0 | 250 | 250 | 250 |
| [NY claim v37](https://www.tax.ny.gov/pdf/2025/inc/it214_2025_fill_in.pdf#page=3) | 3301 | 0 | 50 | 50 | 50 |
| [NY claim v37](https://www.tax.ny.gov/pdf/2020/inc/it214i_2020.pdf#page=3) | 3302 | 0 | 43 | 43 | 43 |
| [OK senior v37](https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2023/538-H-2023.pdf#page=3) | 3701 | 0 | 200 | 200 | 200 |
| [RI senior v37](https://tax.ri.gov/sites/g/files/xkgbur541/files/2024-12/2024%201040H_w.pdf) | 4001 | 0 | 675 | 675 | 675 |
| [VT modeled bracket v37](https://legislature.vermont.gov/Documents/2026/Workgroups/House%20Energy%20and%20Digital/Reports%20and%20Resources/W~Joint%20Fiscal%20Office~Fiscal%20Facts%202025~3-19-2025.pdf#page=81) | 4601 | 0 | 100 | 100 | 100 |
| [WI school v37](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-inst.pdf#page=20) | 5001 | 0 | 300 | 300 | 300 |
| [WI homestead v40](https://www.revenue.wi.gov/TaxForms2024/2024-ScheduleH-inst.pdf#page=26) | 5002 | 0 | 1168 | 1168 | 1168 |
| [WI school tax offset](https://www.revenue.wi.gov/TaxForms2020/2020-Form1-inst.pdf#page=21) | 5003 | 0 | 300 | 300 | 300 |

In 1402 and 1403 the [Illinois rebate](https://www.ilga.gov/Legislation/PublicActs/PrinterFriendly/102-0700) also goes from $50 on main to $150 on both subsequent revisions ($50 plus $100). The [2020 filing threshold](https://www.nj.gov/treasury/taxation/pdf/other_forms/tgi-ee/2020/1040i.pdf#page=28) excludes NJ 3106 at $7,000. The Wisconsin school amount for 5002 is $175.20 under the continuous calculation and $176 by table. Neither offsets tax on this row.

## Merged branches

No review fix was lost in the merge. The comparison used the actual merged tips, including Missouri smoothing and the source map on `9b1013d`. Each row with any output difference was replayed at successive stages. First compare the branch with the three-way result `dd9ce2a`, then that result with just the four #227 source files from `fe24658`, then `5e795e7`, `7079087`, and this head. No change first appeared at the three-way merge. Each changed row differed at exactly one later stage.

| Branch and state | Rows | Changed | #227 | #225 | #324 | Projection |
|---|---:|---:|---:|---:|---:|---:|
| 9b1013d IL | 6,385 | 386 | 0 | 0 | 0 | 386 |
| IN | 6,406 | 296 | 0 | 0 | 0 | 296 |
| WI | 6,479 | 543 | 154 | 0 | 69 | 320 |
| KS | 6,465 | 728 | 584 | 0 | 0 | 144 |
| ME | 6,416 | 182 | 4 | 6 | 0 | 172 |
| CA | 6,377 | 5 | 5 | 0 | 0 | 0 |
| MO | 7,158 | 819 | 751 | 0 | 0 | 68 |
| **Seven states** | **45,686** | **2,959** | **1,498** | **6** | **69** | **1,386** |
| 7d2d7e9 CT | 6,604 | 124 | 0 | 44 | 0 | 80 |
| CO | 6,481 | 371 | 371 | 0 | 0 | 0 |
| NY | 7,360 | 24 | 24 | 0 | 0 | 0 |
| **Three states** | **20,445** | **519** | **395** | **44** | **0** | **80** |
| a639fec NJ | 7,859 | 92 | 0 | 0 | 0 | 92 |
| **All** | **73,990** | **3,570** | **1,893** | **50** | **69** | **1,558** |

* **#227** replaces the fixed three passes. The final state deduction can move federal itemized deductions, income, tax, related credits and rates. State itemization, federal deductions and tax calculations can then move together. The largest combined change was $91.98 in WI. No #227 difference included v37. On MO 26510/26511/26530, v17 rises one cent to 818.44 / 818.44 / 882.97, exactly 750 plus final state tax. v18 falls one cent to 6,681.55 / 6,681.56 / 6,957.04.
* **#225** gives a dependent a divisor of one. Only CT and ME moved at the stage that also includes #274 and #290. The CT personal credit and recapture calculations and ME pension subtraction explain all 50. For example, CT dependent schedule row 1 changes tax from 15 to 2.50, and ME dependent pension row 8 changes v32 from 9,000 to 5,000. The federal age and capital-gain changes did not affect those examples. CO's zero-exemption food calculation ceased dividing by zero without changing the output.
* **#324** changes Wisconsin's head-of-household and separate deductions. For 50037–40 v34 goes from 4,465.24 to 4,760.96. Tax falls 15.67 on each. The MO and WI changes above were already in the starting snapshots. None of the 1,951 WI comparisons in 1979–90 or 1999–2002 differed. Their homestead formulas remain with #331.
* **Projection** changes the benefit or marginal payment, sometimes with federal effects after the deduction settles. Kansas changes only v37/v40. NY's branch grid missed the narrow floor crossing, which the new fixtures and broader sweep cover.

I included the three branches' full fixtures, applicable dependent controls and 6,360 generated returns per state. Each year 1977–2025 used six profiles (dependent, single, separate, head with one child, older joint and older single), four wages from 8,500 to 95,000 and five tenure cases. Mortgage interest, option 51, table mode and mtr varied. Another 480 per state crossed two projection years, six owner payments, five wages, two ages and all four trials with mtr 51. These are unweighted test counts. Nine limit warnings occurred on the combined head grids under #227. The original branches had no convergence warning mechanism.

## Sweep of 7079087 against head

**101,760 comparisons, 6,704 changed, all projected.** No field changed on 30,720 returns without option 79 or on 28,800 with an in-range shift. All 5,088 WV returns matched. Among the 42,240 projected returns, 5,054 state liabilities and 618 federal liabilities changed. Of the changed returns, combined liability rose on 5,011, fell on 39 and was unchanged on 1,654. In 407 cases with zero payment only the property tax marginal rate calculation changed (339 state rate, 63 both, five federal rate). No base liability changed on those controls.

The input checker accepts federal years through 2025. Each state has 5,088 cases, including 1,056 each for state years 2026 and 2027 via 2025 + option 79. Earlier federal years 2010–25 ran without a shift and 2010–24 also ran with a one-year shift. I compared every output column. Maxima are absolute changes at displayed cents. The maximum combined federal and state change equals the maximum state change in each state. The final column includes taxable income and other dollar fields, excluding rates.

| State | Changed | 2026 | 2027 | State tax changed | Federal tax changed | Max state $ | Max any $ and example field |
|---|---:|---:|---:|---:|---:|---:|---|
| AZ | 38 | 19 | 19 | 38 | 0 | 12.18 | 12.18 siitax |
| CA | 31 | 17 | 14 | 31 | 1 | 127.31 | 127.31 siitax |
| CO | 0 | 0 | 0 | 0 | 0 | 0.00 | 0.00 |
| CT | 606 | 303 | 303 | 217 | 29 | 12.18 | 12.18 v37 |
| IL | 1246 | 623 | 623 | 1108 | 212 | 36.55 | 36.55 siitax |
| IN | 1078 | 539 | 539 | 870 | 163 | 3.66 | 121.82 v36 |
| KS | 336 | 168 | 168 | 0 | 0 | 0.00 | 548.16 v37 |
| ME | 365 | 180 | 185 | 365 | 5 | 176.63 | 176.63 siitax |
| MA | 147 | 71 | 76 | 147 | 2 | 365.44 | 365.44 v40 |
| MI | 724 | 352 | 372 | 650 | 20 | 122.07 | 122.07 siitax |
| MO | 171 | 85 | 86 | 171 | 0 | 60.91 | 60.91 siitax |
| MT | 0 | 0 | 0 | 0 | 0 | 0.00 | 0.00 |
| NJ | 489 | 248 | 241 | 446 | 74 | 60.74 | 3076.63 v36 |
| NM | 72 | 36 | 36 | 72 | 0 | 12.19 | 12.19 siitax |
| NY | 15 | 5 | 10 | 15 | 0 | 397.84 | 397.84 siitax |
| OK | 60 | 30 | 30 | 60 | 0 | 12.19 | 12.19 siitax |
| RI | 96 | 47 | 49 | 96 | 0 | 176.63 | 176.63 siitax |
| VT | 0 | 0 | 0 | 0 | 0 | 0.00 | 0.00 |
| WV | 0 | 0 | 0 | 0 | 0 | 0.00 | 0.00 |
| WI | 1230 | 591 | 639 | 768 | 112 | 51.39 | 51.39 siitax |
| **All** | **6,704** | **3,314** | **3,390** | **5,054** | **618** | **397.84** | **3,076.63 v36** |

The six profiles were single age 40 or 72, single 40 with a five-year-old, joint 70/70, separate 40 and dependent 19. The 16 housing pairs included zero, rent only, owners from $100 to $12,000 and mixed claims including a $1 payment. I varied $0/$30,000 interest, all four option 51 modes and the default or property marginal probe. Projected cases crossed all eleven wages from $1,000 to $160,000. Other years rotated those wages. Seven Maine and three Oklahoma convergence warnings occurred on exactly the same unprojected records on both builds.

### Examples at the largest state changes

All use year 2025, idtl 2 and option 79 = 2. The profile is mstat / age / dependents. Spouses have the same age and the child is five. Housing is property tax / rent / mortgage. Options are 51 / mtr with zero for default. Amounts are state tax except KS, which shows v37 because tax is unchanged.

| State | Profile | Wages | Housing | Options | Main | 7079087 | Head |
|---|---|---:|---|---|---:|---:|---:|
| AZ | 1 / 72 / 0 | 1000 | 200 / 0 / 30000 | 1 / 51 | -26.52 | -238.70 | -226.52 |
| CA | 2 / 70 / 0 | 75000 | 1 / 12000 / 0 | 0 / 51 | 389.51 | 516.82 | 389.51 |
| CT | 1 / 40 / 0 | 30000 | 200 / 0 / 0 | 2 / 51 | 133.65 | 121.47 | 133.65 |
| IL | 1 / 40 / 0 | 20000 | 12000 / 0 / 0 | 3 / 51 | 248.93 | 212.38 | 248.93 |
| IN | 1 / 40 / 0 | 15000 | 2000 / 0 / 0 | 3 / 0 | 328.61 | 324.95 | 328.61 |
| KS | 1 / 72 / 0 | 1000 | 12000 / 0 / 30000 | 3 / 51 | 9,000 | 9,548.16 | 9,000 |
| ME | 1 / 72 / 0 | 30000 | 2900 / 0 / 0 | 3 / 51 | -1,427.39 | -1,604.02 | -1,427.39 |
| MA | 2 / 70 / 0 | 40000 | 6000 / 0 / 0 | 0 / 0 | -795.68 | -1,161.12 | -795.68 |
| MI | 1 / 72 / 0 | 30000 | 2900 / 0 / 0 | 3 / 51 | -967.44 | -1,089.51 | -967.44 |
| MO | 1 / 72 / 0 | 1000 | 1000 / 0 / 0 | 3 / 51 | -795.05 | -1,060.91 | -1,000 |
| NJ | 1 / 40 / 1 | 40000 | 2900 / 0 / 0 | 2 / 51 | -1,142.23 | -1,039.05 | -1,099.79 |
| NM | 1 / 72 / 0 | 15000 | 200 / 0 / 30000 | 1 / 51 | -281.85 | -348.60 | -336.41 |
| NY | 1 / 72 / 0 | 3000 | 100 / 0 / 0 | 1 / 0 | -212.18 | -610.02 | -212.18 |
| OK | 1 / 72 / 0 | 3000 | 200 / 0 / 30000 | 2 / 51 | -222.08 | -234.27 | -222.08 |
| RI | 1 / 72 / 0 | 40000 | 2900 / 0 / 0 | 1 / 51 | 875.10 | 153.25 | 329.88 |
| WI | 1 / 40 / 0 | 20000 | 1000 / 0 / 0 | 3 / 51 | 51.99 | 0.60 | 51.99 |

The largest jump is NY. A $100 payment falls below 3.5% × 3,000 = 105. The senior loses 375 × 1.06090652 = 397.84. On the 31 California decreases, $1 falls below the proxy threshold with positive rent. All 31 match main across every field. Seven NJ decreases involve the election and child credit. The single IN decrease (sweep row 29779, age 72, wages 75,000, $1 tax, 12,000 rent, forced itemization) is a one-cent federal rounding change after state feedback. State tax remains 2,092.66.

## Cancellations and open items

**Issue #233, item 2.** `statax` divides the count in c(68) along with the dollar amounts. This can raise Illinois’s nonrefundable credit ceiling by overstating the tax base and leaves the Indiana exemption too small. I checked the affected projected paths with a disposable diagnostic build that kept c(68) as a count. The same build supplied deflated household income only in Oklahoma. Neither diagnostic change is in the PR. I independently calculated the Illinois v37 and Indiana v36 targets and checked all 204 [pending examples and government text](../tests/pending/projection/README.md) against that build.

Among the IL and IN cases checked for #233, no change displaced a correct main **state liability**. Main did sometimes report the right Illinois **credit** of zero by clearing the payment even though it showed tax before credits on income below the projected exemption. The counts below distinguish main from the merged starting point. The [Illinois](../tests/pending/projection/cases/il-exemptions.csv) and [Indiana](../tests/pending/projection/cases/in-exemptions.csv) files give each corresponding input. The grids overlap and should not be added together.

| Second error and comparison | Returns | Largest absolute change |
|---|---:|---:|
| #233, main correct IL v37, sweep | 14 | $7.43 credit |
| #233, main correct IL v37, branch grid | 10 | $7.43 credit |
| #233, 7079087 correct IL net state tax, sweep | 8 | $5.88 tax |
| #233, 7079087 correct IN net state tax, sweep | 90 | $3.66 tax, $121.82 taxable income |
| #233, 7079087 correct IL net state tax, branch grid | 8 | $2.94 tax |
| #233, 7079087 correct IN net state tax, branch grid | 72 | $1.83 tax, $60.91 taxable income |
| #233, 7079087 correct IN net state tax, active row 12 | 1 | $0.90 tax, $30.01 taxable income |

Of the 14 main credit coincidences, only 24408, 24507, 25112 and 25211 change any output in this step. The largest main-to-head v37 difference among those four is $5. Of those four, only 24408 and 25112 move v37 relative to 7079087. For example, on 24408 the $3,000 wage is below 2,850 × 1.06090652. The correct ceiling is zero. Main's cleared trial shows zero credit and −38.47 state tax. Head gives 5 and −43.47 versus 0 and −45.90 with the count restored. The remaining ten sweep and ten branch credit differences were already present at 7079087.

On IL 23961, 7079087's excessive $605.88 credit exactly covers excessive tax. Head credits 600 and leaves state tax −89.19 versus −95.07 with the correct count. Main also gives −89.19. On IN 12, treating $1,000 as a law-year payment had exactly offset the missing indexation of one $1,000 exemption. Main gives 870 and head 840 versus [3%](https://www.in.gov/dor/files/tax-year-2024-changes.pdf#page=1) × 27,969.99 = 839.10. No override was added.

### Other observations

* **Oklahoma projected Form 538-H uses nominal household income.** Reproduce with 2025, state 37, mstat 1, age 70, wages 5,000, tax 150, idtl 2, option 79 = 1. In [lines 15–17](https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/current/538-H.pdf#page=2), 150 − 1% × 5,000 = 100. Main gives 98.50, 7079087 gives 103 and head 98.50. The 37ok.for calculation reads hy initialized from d(159) before deflation. Scaling that income in isolation gives 100. This is separate from the saved payment.
* **NJ child credit interpolation increases within a declining band.** In the NJ example above (sweep row 65526), sctc goes from 897.60 to 959.14 as taxable income rises. The [2025 table](https://nj.gov/treasury/taxation/individuals/childtaxcredit.shtml) gives 800 in law-year dollars throughout that band, or 848.73 projected. Option 88 gives 848.73 on both builds. Main also gives 959.14 by default. The existing interpolation in tablki explains the direction of the seven decreases. I did not change it.
* I left #331, Kansas refund payment and later coverage (#327), Indiana separate rent (#329), and mortgage interest and gifts (#254) alone. The comparison checks integration and output identity. It does not certify every unrelated tax component.

## Verification

The prescribed load wait returned zero. All disk checks before local runs cleared 60 GB. I used one test process at a time and streamed the comparisons under the specified 2 GB / 1,800 second wrapper. No packages were installed. Git metadata for the detached checkout was outside the writable workspace, so commits and pushes used a workspace-local clone of the assigned branch with the original refs fetched locally.

* `tools/build.sh` and `python3 tests/run.py build/taxsim` passed. All snapshots matched and the informational comparison was 374/460. The isolated `--update` covered only the new case file and the seven-state fixture.
* `tools/uninit_check.sh` passed. The same convergence warnings appeared with and without zero initialization.
* `FFLAGS="-O0 -w -fcheck=bounds" tools/build.sh build/bounds` passed. Each of the 28 new active cases, both changed rows, 55 review cases and 204 pending cases ran separately and matched the regular build. Pending expected files hold the independent targets.
* Fixed-form additions fit column 72 and `git diff --check` passed. The push workflow at `b8fb731` passed Linux, macOS, Windows and bounds. The report commit changes only this document and the reproduction CSV.
