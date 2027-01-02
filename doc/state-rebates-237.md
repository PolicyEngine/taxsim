# State rebate checks for #237

The [98 cases](../tests/cases/state-rebates-237.csv) use a fresh build of
`origin/main` (`3cc45dac`) as the baseline. Arrows show eligibility → payment.
Option 27 selects payment (0), eligibility (1) or suppression (2).
Option 30 selects eligibility and Option 88's statutory steps. Prior returns assume timely filing and reuse the
supplied household and income.

## Changes

| State and years | Finding |
|---|---|
| MT 2021 → 2023 | [HB 192 §2](https://leg.mt.gov/bills/2023/billpdf/HB0192.pdf#page=1), amended by [HB 816 §4](https://leg.mt.gov/bills/2023/billpdf/HB0816.pdf#page=4), limits the rebate to the lesser of Form 2 line 20 and $1,250 per filer. Flooring line 20 before year selection prevents negative rebates even under suppression. In 2023 the tax is that of the 2021 return, [worked out](salt-rebates.md) for the supplied household. |
| ME 2021 → 2022 | [PL 2021 ch. 635, Part L](https://legislature.maine.gov/legis/bills/getPDF.asp?item=3&paper=HP1482&snum=130#page=175) pays $850 per eligible resident below $100,000 AGI ($150,000 for heads, $200,000 joint or surviving spouse). Two eligible spouses get $1,700 in either mode, a survivor $850. |
| SC 2021 → 2022 | [Act 228 §6](https://www.scstatehouse.gov/sess124_2021-2022/bills/1087) covers each individual return, including a dependent's. Apply [SC1040 line 10 less credits, IL 22-18](https://dor.sc.gov/sites/dor/files/policies/IL22-18%28revised%29.pdf#page=3) and the [final $800 cap](https://cg.sc.gov/sites/cg/files/Documents/Publications%20and%20Reports/Comprehensive%20Annual%20Financial%20Reports%20%28CAFR%29/FY2023/023-035-CAFR-FY2023-MDandA.pdf#page=6). At $27,103.33 wages the 2021 calculation supplies the missing $500 base. The refund leaves the 2022 SALT deduction unchanged. |
| CT 2021 → 2022 | [DRS TSSB 2022-5, Q11–14](https://portal.ct.gov/-/media/drs/publications/tssb/2022/tssb-2022-5.pdf) includes age 18 ($250, maximum three), already correct. Federal AGI and filing status now govern the [10% phaseout per $1,000](https://www.cga.ct.gov/2022/rpt/pdf/2022-R-0110.pdf). Removing the dividend marker restores $250 at $160,000 for heads under Option 88. Default interpolation gives $237.50 at $160,500. |
| MD 2019 → 2021 and NM 2020 → 2021 | #185 already paid $300 to the $9,500 Maryland filer ($500 joint, surviving spouse or head) under the [RELIEF Act §6](https://mgaleg.maryland.gov/2021rs/Chapters_noln/CH_39_sb0496e.pdf#page=22) and [$600 to eligible working families](https://www.tax.newmexico.gov/wp-content/uploads/2021/03/Working-Families-Rebate_SSC.pdf) under [NM SB 1 §2](https://www.nmlegis.gov/Sessions/21%20Regular/final/SB0001.pdf#page=3). The EITC tests now respect Option 49, compare $3,600/$3,650 investment limits in cents and include January 1 birthdays at both boundaries. See IRS Pub. 596, rules 6 and 11 ([2019](https://www.irs.gov/pub/irs-prior/p596--2019.pdf), [2020](https://www.irs.gov/pub/irs-prior/p596--2020.pdf)) and [Maryland's minimum-age waiver](https://mgaleg.maryland.gov/mgawebsite/Legislation/Details/SB0647?search=True&ys=2018RS). |

## Confirmed on main

* **NM** — [Special HB 2 §1](https://www.nmlegis.gov/Sessions/22%20Special/final/HB0002.pdf) paid [June and August installments](https://www.tax.newmexico.gov/wp-content/uploads/2022/07/Second-round-of-rebates.pdf). [HB 163 §4](https://www.nmlegis.gov/sessions/22%20Regular/final/HB0163.PDF#page=13) adds July's payment strictly below $75,000/$150,000. Both #237 and #212 give $750 in 2022 ($1,500 joint). [HB 547 §11](https://www.nmlegis.gov/Sessions/23%20Regular/final/HB0547.pdf#page=31) paid [$500/$1,000 in 2023](https://www.tax.newmexico.gov/wp-content/uploads/2023/04/Rebate-release-April.pdf). Eligibility mode combines these on the 2021 return.
* **ID** — [§63-3024B(3)–(4)](https://legislature.idaho.gov/statutesrules/idstat/Title63/T63CH30/SECT63-3024B/) gives $75 per person or 12% of 2020 tax, plus $300 per return ($600 joint) or 10%, taking each larger amount. One filer and child get $450. #622 aligned timing. The [current-tax approximation](../README.md#csv-options) gives $596.08 in the $55,000 mortgage example, versus $641.76 if 2020 tax was $2,848.
* **IL** — [PA 102-0700 §§208.5 and 212.1](https://www.ilga.gov/ftp/Public%20Acts/102/102-0700.htm) gives $50/$100 below $200,000/$400,000 plus $100 per dependent up to three. The [property rebate](https://taxarchive.illinois.gov/content/dam/soi/en/web/taxarchive/forms/income-tax/2022/individual/il-1040-ptr-instr.pdf) allows [5%](https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K208) up to $300 through $250,000/$500,000. The $4,000 example gives $50 + $200 even at zero liability.
* **MA** — [Chapter 62F](https://www.mass.gov/audit/audit-of-the-determination-of-whether-net-state-tax-revenues-exceeded-allowable-state-tax-revenues-0) gives $4,680 × 14.0312% = $656.66 in either mode.
* **AZ and RI** — [Arizona §3(E)](https://www.azleg.gov/legtext/56leg/1r/laws/0147.htm) caps four children aged eight at $750 (#638). [RI §44-30-103](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-VI/44-30-103.htm) and the [FAQ](https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-08/Child%20Tax%20Rebate%20FAQs_08012022.pdf) include $100,000/$200,000 exactly. `cleanfagi` already removes the dividend marker, so one child gets $250.
* **NY** — [Supplemental payments](https://www.tax.ny.gov/legal/2022/pit-corp-changes.htm) give $82.50 on `salt-rebates` ID 25 (#624) and **$40.73** on `ny-2021-rebate-v40` ID 1. [#605's cents convention](ny-eitc-supplemental.md) rounds 25% of $162.90 half up. The issue's $40.75 requires rounding the state EIC to $163 first.

## Existing snapshot audit

The 22 rows below use taxsimid. Each SC group marked `numlt` changed in
both `numlt-age-route.csv` and `numlt-count-route.csv`. Amounts are dollars
except `srate` (percent).

| File and IDs | Changes and basis |
|---|---|
| `mt-salt-rebate-floor.csv` 1 | $136.60 tax less $600 credit leaves zero. `srebate` −463.40 → 0, `siitax` 463.40 → 0, `srate` −3 → 0. Sales tax replaces the overstated income tax deduction. `v17` 70,463.40 → 70,001.19, `v18` 9,536.60 → 9,998.82, `v19` 953.66 → 1,000.86. |
| `me-standard-deduction.csv` 150, 151 | Second spouse raises `srebate` and `v40` from 850 to 1,700. `siitax` 321.60 → −528.40 and 159.20 → −690.80 respectively. |
| Both `numlt` files, 412205, 412291 | 2021 tax 1,053.20. `srebate` 0 → 800, `siitax` 755.10 → −44.90. |
| Both `numlt` files, 412206, 412212, 412213, 412216, 412217, 412218 | 2021 tax 1,354.20. `srebate` 0 → 800, `siitax` 1,043.05 → 243.05. |
| Both `numlt` files, 412292 | 752.20 less 257.42 EITC. `srebate` 0 → 494.78, `siitax` 0 → −494.78, `srate` 0 → −24.55 as the estimated prior liability rises with wages and EITC phaseout. |
| `state-care-earnings-335.csv` 31 | 2,824.20 less 70 credit exceeds the cap. `srebate` 0 → 800, `siitax` 2,338.05 → 1,538.05. |
