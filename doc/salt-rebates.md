# State rebates and Schedule A

[IRC §164(a)(3)](https://uscode.house.gov/us/usc/119-120/t26/s164/) and
[Schedule A line 5a](https://www.irs.gov/instructions/i1040sca) measure tax
paid. A prior-year refund received this year does not reduce that amount.
[Notice 2023-56](https://www.irs.gov/pub/irs-drop/n-23-56.pdf) addresses
the separate question of income recognition.

TAXSIM estimates payments from liability. The state routines subtract
`srebate` (`st(14)`) in arriving at net state tax (`c(74)`).
`tcalc2.for` adds back only positive separate payments before comparing
income and sales tax. Current-return credits remain in net tax. This
distinction applies in both eligibility and payment mode. Changing when
TAXSIM books a payment does not turn it into a return credit.

Oregon's separate payments, for 1978 to 2006 tax, were on no return, and
each one rested on the tax of the year before. They don't enter the choice
between itemizing and the standard deduction: `tcalc.for` subtracts them
from net tax once, after that choice. A payment that `priorrebate` works
out from the earlier return (CA, GA, MD, MN, NJ, NM, NY, SC) is the same with
either deduction, so it can't change the choice. Every other state's payment
still counts in the combined tax that TAXSIM compares.

## Separate payments (class A)

Years show the eligibility record (option 27=1) and the payment year
(option 27=0). Some state routines reach only one of them. The table
identifies the programs without validating TAXSIM's estimates of
prior-year liability.

| State | Years | Basis for adding back the payment |
|---|---|---|
| AL | 2021 → 2023 | Under Act 2023-511 §2, Alabama sent a separate [grocery tax rebate](https://www.revenue.alabama.gov/individuals/2023-rebate/) to eligible 2021 filers. TAXSIM books it in both modes. |
| AZ | 2021 → 2023 | The [Families Tax Rebate, §3](https://www.azleg.gov/legtext/56leg/1r/laws/0147.htm) uses the [2021 Form 140 dependent credit](https://azdor.gov/sites/default/files/2023-08/FORMS_INDIVIDUAL_2021_140f.pdf#page=2) to qualify for a separate payment. |
| CA | 2020 → 2021, 2020 → 2022 | The [Golden State Stimulus I and II](https://www.ftb.ca.gov/about-ftb/data-reports-plans/Golden-State-Stimulus-II-Report-2022.pdf) of 2021 and the [Middle Class Tax Refund](https://www.ftb.ca.gov/tax-pros/law/legislation/2021-2022/AB192-061322-062622.pdf) of 2022 both go by the income, filing status and dependents of the 2020 return. `priorrebate` works that return out with the ages and dependents of 2020. |
| CO | 2021 → 2022 | [SB 22-233 §2](https://leg.colorado.gov/bill_files/101940/download#page=3) authorized separate Colorado Cash Back warrants. [DR 1702](https://tax.colorado.gov/sites/tax/files/documents/DR%201702_2022.pdf) distinguishes this payment from the regular sales tax refund on [DR 0104](https://tax.colorado.gov/sites/default/files/documents/DR_0104_2022.pdf). |
| CT | 2021 → 2022 | The [Child Tax Rebate, PA 22-118 §411](https://www.cga.ct.gov/2022/act/Pa/pdf/2022PA-00118-R00HB-05506-PA.pdf#page=548) required a [separate application](https://portal.ct.gov/-/media/drs/publications/tssb/2022/tssb-2022-5.pdf). It counts children of 18 or under on December 31, 2021. With ages TAXSIM counts dependents of 1 to 19 at the end of 2022; an unknown age (0) doesn't count. With counts alone it takes `dep18`, or `depx` without `dep18`. It assumes that income and dependents were the same in 2021, apart from births. |
| DE | 2020 → 2022 | [HB 360 §1](https://www.legis.delaware.gov/SessionLaws/Chapter/GetPdfDocument?fileAttachmentId=510752#page=2) calls the relief rebate a retroactive credit but directs a separate payment independent of [PIT-RES liability](https://revenuefiles.delaware.gov/2022/PIT-RES_TY22_2022-01_PaperInteractive.pdf#page=2). |
| GA | 2021 → 2022, 2022 → 2023, 2024 → 2025, 2025 → 2026 | The state automatically refunds earlier [Form 500](https://dor.georgia.gov/2025-hb-1000-surplus-tax-refund-faqs) liability under [HB 1302](https://gov.georgia.gov/document/2022-signed-legislation/hb-1302/download), [HB 162](https://gov.georgia.gov/document/2023-signed-legislation/hb-162/download), [HB 112](https://gov.georgia.gov/document/2025-signed-legislation/hb-112/download) and [HB 1000](https://gov.georgia.gov/document/2026-signed-legislation/hb-1000/download). Each act caps the refund at line 16 of the return for the year before (2020, 2021, 2023 and 2024). `priorrebate` works that line out from the supplied household under that year's law, with the ages of that year. For a couple whose exclusion depends on which spouse owns the pensions, investments and other income it gives each spouse half, and a pension to the only spouse of 62 or older. |
| HI | 2021 → 2022 | [Act 115 §3](https://data.capitol.hawaii.gov/sessions/sessionlaws/Years/SLH2022/SLH2022_Act115.pdf#page=2) bars applying this [general refund](https://tax.hawaii.gov/act-115-ref/) against tax liability. |
| ID | 2020 → 2021, 2021 → 2022 | [§63-3024B(2)–(4)](https://legislature.idaho.gov/statutesrules/idstat/Title63/T63CH30/SECT63-3024B/) requires 2019 and 2020 returns for the 2021 payment. Both 2022 payments require 2020 and 2021 returns, including the [special session rebate](https://legislature.idaho.gov/wp-content/uploads/sessioninfo/2022extra1/legislation/H0001.pdf#page=3). Eligibility mode uses the later return. TAXSIM approximates line 20 of the earlier Form 40 with current income tax before credits. |
| IL | 2021 → 2022 | [PA 102-0700 §§208.5, 212.1](https://www.ilga.gov/ftp/Public%20Acts/102/102-0700.htm) pays individual and [residential property rebates](https://taxarchive.illinois.gov/content/dam/soi/en/web/taxarchive/forms/income-tax/2022/individual/il-1040-ptr-instr.pdf) separately. The regular Schedule ICR credit still reduces tax. |
| IN | 2020 → 2022 | [DOR Bulletin 110, IC 4-10-22](https://www.in.gov/dor/files/ib110.pdf) distinguishes both automatic payments ($125 and $200) from the [IT-40 Schedule 5 line 11](https://forms.in.gov/Download.aspx?id=15430#page=31) credit for other filers. Only the automatic payments enter `srebate`. |
| ME | 2021 → 2022, 2025 → 2026 | The [relief checks, Part L](https://legislature.maine.gov/legis/bills/getPDF.asp?item=3&paper=HP1482&snum=130#page=175) use [2021 Form 1040ME](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_dwnldff.pdf). The [affordability payments, Part T](https://legislature.maine.gov/legis/bills/getPDF.asp?item=37&paper=HP1491&snum=132#page=157) are [separate checks](https://www.maine.gov/revenue/affordability). State law year currently stops at 2025 for ME. |
| MD | 2019 → 2021 | [RELIEF Act §6](https://mgaleg.maryland.gov/2021RS/Chapters_noln/CH_39_sb0496e.pdf#page=21) makes separate economic impact payments based on the 2019 EITC. `priorrebate` estimates eligibility under 2019 law, with the ages and dependents of 2019. |
| MA | 2021 → 2022 | Although Chapter 62F calls this a credit, [TIR 22-11 §IV(a)](https://www.mass.gov/technical-information-release/tir-22-11-credit-allowed-when-net-state-tax-revenues-exceed-allowable-state-tax-revenues) directs the state to refund the reduction in prior-year liability. The [auditor confirms separate refunds](https://www.mass.gov/doc/audit-report-determination-of-whether-net-state-tax-revenues-exceeded-allowable-state-tax-revenues-fy-2024/download#page=5). |
| MN | 2021 → 2023 | [2023 Laws ch. 64, art. 1 §49](https://www.revisor.mn.gov/laws/2023/0/64/) provides for an automatic [direct rebate](https://www.revenue.state.mn.us/direct-tax-rebate-2021) based on 2021 returns. TAXSIM books it in both modes. |
| MT | 2021 → 2023 | [HB 192 §2 as amended](https://leg.mt.gov/bills/2023/billpdf/HB0816.pdf#page=4) refunds [2021 Form 2 line 20](https://mtrevenue.gov/wp-content/uploads/dlm_uploads/2024/12/2021_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=1) tax. |
| NM | 2020 → 2021 | [SB 1 §2](https://www.nmlegis.gov/Sessions/21%20Regular/final/SB0001.pdf#page=3) pays a [separate $600 rebate](https://www.tax.newmexico.gov/wp-content/uploads/2021/03/Working-Families-Rebate_SSC.pdf) to eligible working families credit recipients. `priorrebate` goes by the ages and dependents of 2020. |
| NM | 2021 → 2022 and 2023 | [HB 163 §4](https://www.nmlegis.gov/Sessions/22%20Regular/final/HB0163.pdf#page=13) is [off the return](https://www.tax.newmexico.gov/wp-content/uploads/2022/03/Rebate-release.pdf). [Special HB 2 §1](https://www.nmlegis.gov/Sessions/22%20Special/final/HB0002.pdf) paid [two installments in 2022](https://www.tax.newmexico.gov/wp-content/uploads/2022/08/Final-rebate-release.pdf). [HB 547 §11](https://www.nmlegis.gov/Sessions/23%20Regular/final/HB0547.pdf#page=31) paid [another in 2023](https://www.tax.newmexico.gov/wp-content/uploads/2023/04/Rebate-release-April.pdf). `priorrebate` groups these on the 2021 eligibility record or separates them by payment year, with the filing status of 2021. |
| NY | 2021 → 2022 | The [child and earned income supplements](https://www.tax.ny.gov/legal/2022/pit-corp-changes.htm) under [Tax Law §606(c-1)(4) and (d)(8)](https://www.nysenate.gov/legislation/laws/TAX/606) were paid in October 2022. `priorrebate` works the 2021 return out with the ages and dependents of 2021. Where the input only counts dependents, their number stays, so a child who was under 4 or not yet born in 2021 can count. |
| NY | 2023 → 2024 | The supplement to the child credit under §606(c-1)(5). `priorrebate` works the 2023 return out with the ages and dependents of 2023. |
| NY | 2023 → 2025 | [Tax Law §606(qqq)](https://www.nysenate.gov/legislation/laws/TAX/606) advances the entire inflation credit as an overpayment. TAXSIM books the refund in 2023 eligibility mode or 2025 payment mode, by the New York income of the 2023 return, with the ages of 2023. A filer under 59½ at the end of 2023 gets no pension exclusion. One who turned 59½ during 2023 gets it for the whole year, though the [2023 IT-201 instructions, line 29](https://www.tax.ny.gov/forms/html-instructions/2023/it/it201i-2023.htm) allow it only for what was received after that day. The input has no birthdays or payment dates. [2025 IT-201 line 25](https://www.tax.ny.gov/forms/html-instructions/2025/it/it201i-2025.htm) addresses possible income inclusion. |
| OR | 1978 → 1979, 1994 → 1995, 1996 → 1997, 1998 → 1999, 2000 → 2001, 2006 → 2007 | Surplus refunds paid apart from the return. [Oregon Laws 1979, chapter 239](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1979-Chapter-316.pdf#page=46): "Payment shall be made ... as soon after the filing of the return as is administratively practicable". For the later ones see the state's [1999 statistics](https://www.oregon.gov/dor/programs/gov-research/Documents/PIT99%20Report.pdf#page=23) and [2006 statistics](https://www.oregon.gov/dor/programs/gov-research/Documents/101-406-08.pdf#page=39). The 2006 base is tax before credits. The others use tax after credits. |
| RI | 2021 → 2022 | [§44-30-103](https://webserver.rilegislature.gov/Statutes/TITLE44/44-30/44-VI/44-30-103.htm) bases the [mailed child rebate](https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-08/Child%20Tax%20Rebate%20FAQs_08012022.pdf) on RI-1040 Schedule E. It counts children of 18 or under on December 31, 2021. With ages TAXSIM counts dependents of 1 to 19 at the end of 2022, and those of unknown age (0). With counts alone it takes `dep18`, or `depx` without `dep18`. It assumes that income and dependents were the same in 2021, apart from births. |
| SC | 2021 → 2022 | [Act 228 §6 and DOR IL 22-18](https://dor.sc.gov/sites/dor/files/policies/IL22-18%28revised%29.pdf#page=2) authorize a separate refund based on 2021 SC1040 tax. [Payment mode](state-rebates-237.md) estimates that tax with the supplied household's 2021 calculation. |
| VA | 2021 → 2022, 2024 → 2025 | [2022 item 3-5.22](https://budget.lis.virginia.gov/item/2022/2/HB30/Chapter/3/3-5.22/) and [2025 item 258 GG](https://budget.lis.virginia.gov/item/2025/1/HB1600/Chapter/1/258/) provide additional refunds after calculating [Form 760](https://www.tax.virginia.gov/forms/search?search=760+instructions) liability net of credits. |

## Current-return credit (class B)

From the 2014 base, on the 2015 return, Oregon's entire `srebate` is its
kicker. The table above lists the earlier refunds, which were separate
payments. The [2014 law changes](https://www.oregon.gov/dor/programs/gov-research/Documents/14_tax_law_changes.pdf)
describe a "refundable tax credit on their 2015 personal income tax return".
[ORS 291.349(5)(c)–(f)](https://www.oregonlegislature.gov/bills_laws/ors/ors291.html)
uses prior-year tax to size the credit, applies it against current tax and
refunds any excess. The 2016, 2018, 2020, 2022 and 2024 bases correspond to
the [2017](https://www.oregon.gov/obtp/Documents/Oregon%20Pub%2017%20-%202017%20Tax%20Year.pdf#page=7),
[2019](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-40-fy_101-043_2019.pdf#page=17),
[2021](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2021.pdf#page=18),
[2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=19)
and [2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=18)
returns. If Oregon adds a separate payment in this field, split the
amounts for the federal calculation.

## Regression cases

In `ga-surplus-salt.csv` rows 3–4 the separate $750 Colorado payment
leaves the deduction at $28,324.35 and federal tax at $11,517.14.
In `salt-rebates.csv` each odd row is active and each following row
suppresses the rebate. Rows 1–38 use eligibility mode. Rows 39–44 use
payment mode, including Idaho at the SALT cap. Oregon pairs 29–30 and
41–42 must differ in both federal tax and itemized deductions. All
other pairs should match on those two outputs.

In `mt-salt-rebate-floor.csv`, federal SALT equals `v17` less mortgage
interest. Row 1 exhausts Montana tax with the capital gains credit.
The [zero floor](state-rebates-237.md) leaves no rebate or add-back.
TAXSIM uses its $1.19 sales tax estimate, giving $70,001.19 itemized.
Row 2's $1,250 rebate gives $2,417.78 of SALT and $22,417.78 itemized
with or without the floor.
