# Dependent filers in Arizona, Arkansas and Colorado

The [regression cases](../tests/cases/dep-filers-az-ar-co.csv) assume timely, full-year resident returns. For `mstat=8`, TAXSIM sets `d(2)=1`, `d(7)=0` and `d(105)=1`. The state calculations count one filer where eligible and retain the dependent flag for exclusions. The historical checks use laws covering each interval, state legislative histories and annual tables where individual return booklets were unavailable.

## Arizona · #401

| Years | Single filer |
|---|---|
| 1977–89 | The [standard deduction](https://azmemory.azlibrary.gov/assets/displaypdf/203587) under former R15-2-123.29-1 started at 10% up to $500. The personal exemption started at $1,000. [State table 29](https://azmemory.azlibrary.gov/assets/displaypdf/268622#page=48) gives annual indexed amounts from 1978. TAXSIM keeps cents in the indexed limit. |
| 1990–2016 | The [1990 changes, §§29–33](https://apps.azsos.gov/election/files/hist/pubpam90.pdf#page=102) set a $3,500 deduction and $2,000 exemption. The [legislative history](https://azjlbc.gov/09taxbook/iit.pdf) records the $2,100 exemption from 1992, $3,600 deduction from 1995 and $4,050 from 2001, indexed from 2005. |
| 2017–18 | [2017 Form 140](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2017_140-i.pdf#page=17) gives $5,183 plus $2,150. [2018 lines 44–45](https://azdor.gov/sites/default/files/2023-05/FORMS_INDIVIDUAL_2018_140_i_0.pdf#page=17) give a single filer $5,312 plus $2,200 even if claimed elsewhere, leaving $22,488 on $30,000. [Line 50, Worksheet II](https://azdor.gov/sites/default/files/2023-05/FORMS_INDIVIDUAL_2018_140_i_0.pdf#page=19) gives $40 at $9,500. |
| 2019–25 | [HB 2757](https://www.azleg.gov/legtext/54leg/1r/laws/0273.htm) repealed the personal exemption. [§43-1041](https://www.azleg.gov/ars/43/01041.htm) gives the basic single amounts of $12,200, $12,400, $12,550, $12,950, $13,850, $14,600 and $15,750. |

The [1998 amendment, §9](https://www.azleg.gov/legtext/43leg/4s/laws/0003.htm) changed the 1995–97 family credit from $30 on Arizona gross income to $40 on adjusted income before exemptions. [§43-1073](https://www.azleg.gov/ars/43/01073.htm) includes a single filer through $10,000. [Form 140EZ](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2025_140EZi.pdf#page=5) confirms dependent eligibility. `v40` records the worksheet amount even when the nonrefundable credit cannot reduce tax. In 2021–23 the legacy $9 offset on long-term gains would lower a dependent's income by $2.25 even without gains, so the dependent calculation omits it.

The separate [age-65 exemption](https://www.azleg.gov/ars/43/01023.htm) excludes claimed filers under [1992 ch. 290](https://azmemory.azlibrary.gov/nodes/view/20973). The 1991 control follows the 1990 text and the [1991 legislative summary](https://azmemory.azlibrary.gov/assets/displaypdf/193282#page=98). The [excise credit](https://www.azleg.gov/ars/43/01072-01.htm) also excludes them from its start in 2001.

## Arkansas · #402 and #403

The [legislative tax handbook](https://webftp.blr.arkansas.gov/Home/FTPDocument?path=BLR+Publications%2FFiscal+Service+Division%2FA.++Tax+Information+-+Annual+Revenue+Reports+++AND++Tax+Handbook-Summary+of+Taxes%2F2024+Tax+Handbook.pdf#page=50), [Act 382 §24](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1987/Public/382.pdf#page=7) and [AR1000F instructions](https://www.dfa.arkansas.gov/office/taxes/income-tax-administration/individual-income-tax/forms/forms-archive/) give the credit history. Line 7A in [2020](https://www.dfa.arkansas.gov/wp-content/uploads/2020_AR1000F_and_AR1000NR_Instructions.pdf#page=11) and [2024](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000F_and_AR1000NR_Instructions.pdf#page=12) gives each taxpayer $29. A separate credit on line 7B goes to the person claiming a dependent.

| Years | 1977–86 | 1987–2004 | 2005 | 2006 | 2007–12 | 2013–19 | 2020–25 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Personal credit | $17.50 | $20 | $21 | $22 | $23 | $26 | $29 |

The single deduction was 10% up to $1,000 through 1997. [Act 328](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1997/Public/328.pdf#page=2) set $2,000 from 1998, rising to $2,200 in 2015. The [65 Special credit](https://arkleg.state.ar.us/Home/FTPDocument?path=/Acts/1989S3/Public/27.pdf) starts in 1989. For 2021–25 both [AR1000D](https://www.dfa.arkansas.gov/wp-content/uploads/2024_AR1000D_CapitalGains.pdf) gain paths already apply the $10 million single cap before the 50% inclusion.

The $60 additional credit applies through net income of [$24,300 in 2022](https://www.dfa.arkansas.gov/wp-content/uploads/2022_AR1000F_and_AR1000NR_Instructions.pdf#page=26), [$25,000 in 2023](https://www.dfa.arkansas.gov/wp-content/uploads/2023_AR1000F_and_AR1000NR_Instructions.pdf#page=26), [$25,800 in 2024](https://www.dfa.arkansas.gov/wp-content/uploads/2024_Final_AdditionalTaxCreditforQualifiedIndividuals_FI.pdf) and [$26,500 in 2025](https://www.dfa.arkansas.gov/wp-content/uploads/2025_AR1000F_and_AR1000NR_Instructions.pdf#page=25).

Inflation relief starts at $1 net and pays $150 through [$87,000 in 2022](https://www.arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/2022S3/Public/ACT1.pdf#page=17) and [$89,600 in 2023](https://www.arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/2023S1/Public/ACT6.pdf#page=5). At $92,000 in 2023, case 413 uses option 88 for the $120 worksheet credit. Case 414 keeps TAXSIM's continuous default of $126.

### Existing snapshots

All twelve changes reduce Arkansas tax by the increase in `v40`. Only ID 85 also changes `sptcr`, which reports $150 of inflation relief.

| File and IDs | Net income | Credit increase per return |
|---|---:|---:|
| ar-2022-2023-inflation-relief 85 | $37,660 | $29 + $150 |
| ar-tax-table-edges 86 | $19,999.50 | $29 + $60 |
| fed-dependent-review-v3 5, 6 and v4 1, 8 | $15,030–15,030.01 | $29 + $60 |
| fed-dependent-review 8 and v2 7, 8, 12041 | $30,000–147,530 | $29 |
| fed-dependent-spillovers 43634, 43650 | $118,348 and $92,144 | $29 |

## Colorado · #405

* For 1992–2020 itemizers, the [pension subtraction](https://content.leg.colorado.gov/sites/default/files/2021_te20_pension_or_annuity_deduction.pdf#page=4) covers ordinary qualifying pensions from age 55 up to $20,000. [HB 99-1151](https://content.leg.colorado.gov/sites/default/files/images/olls/1999a_sl_314.pdf) raised the age-65 cap to $24,000 from 2000. The input has no separate indicator for a survivor's pension.
* [HB 20-1420](https://leg.colorado.gov/bills/hb20-1420) introduced the QBI addition in 2021. [§39-22-104(3)(o)](https://content.leg.colorado.gov/sites/default/files/2025b_1001_signed.pdf#page=2) continues it through the last year tested, 2025. The cases use nonfarm businesses without a pass-through tax election. Federal AGI must exceed $500,000 or $1 million jointly. The 2022–25 path already used those limits.
* [SB 22-233 §2](https://leg.colorado.gov/bill_files/101940/download#page=2) and [DR 1702](https://tax.colorado.gov/sites/default/files/documents/DR%201702_2022.pdf) require age 18 by December 31, 2021. Eligible dependents get [$750](https://content.leg.colorado.gov/sites/default/files/images/dor_annual_report.pdf#page=28). Option 27 set to 1 uses age 18 in 2021. The existing 2022 payment calculation uses age 19 for dependents.
