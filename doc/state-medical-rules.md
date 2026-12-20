# State medical expenses in issue 356

[The 203 regression cases](../tests/cases/state-medical-rules.csv) include
all nine examples, adjacent years, threshold cases, and controls for
federal omissions (49), state year shifts (79) and rounding (88).
The rates below are percentage points from the marginal pass.

## Federal inputs

`blocvars.for` lists CSV fields. The medical inputs are internal slots,
exercised with `mtr` and option 52. The separate insurance and drug limits
in [law60](../src/law60.for#L182) and [law79](../src/law79.for#L252)
identify `d(47)` as premiums, `d(48)` as drugs and `d(49)` as other care.
The state calculations assume unreimbursed, post-tax amounts.

[Law87](../src/law87.for#L554) pools all three. Its regular floor is 7.5%
of AGI, rising to 10% in 2013–16 if neither spouse is 65. AMT uses 10%
through 2016 and the regular floor thereafter. Under #272, `c(230)` is the
medical part of gross items `c(30)` even on a standard return. The Pease
base `c(35)` excludes it. Federal itemizers have `c(26) > 0` and report the
medical deduction in `c(20)`. Option 49 restores the input before the
state calculation. A state with its own deduction can still allow it.

## Rules and observed rates

| Issue row | State rule | New srate |
|---|---|---|
| 301 | [Arizona Schedule A](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2017_140SchedA-i.pdf#page=1) lines 1–6 and 17. For 2013–17, apply [Pease](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14) to exposed items and add back medical costs below the federal floor. | −4.54 |
| 401 | [Arkansas AR3](https://www.dfa.arkansas.gov/wp-content/uploads/AR1000FandAR1000NRInstructions.pdf#page=23) lines 1–4 use Arkansas AGI after each pension election. [1987 Act 382](https://arkleg.state.ar.us/Home/FTPDocument?path=%2FACTS%2F1987%2FPublic%2F382.pdf#page=4) adopted IRC §213. The floor is 7.5% through 2012, 10% in 2013–16 except 7.5% with either spouse 65+, then 10% through 2025. | 0.00 |
| 402 | [Arkansas AR1000F](https://www.dfa.arkansas.gov/wp-content/uploads/AR1000FandAR1000NRInstructions_2018.pdf#page=12) line 19 already includes S corporation profit in Schedule E. Counting it once gives $150,000 of AGI, a $15,000 medical floor and a $3,000 miscellaneous floor. The duplicate affected the older routine through 2020. | −0.43 in 2018–19, −0.41 in 2020 |
| 72017 | [Connecticut §12-701(a)](https://www.cga.ct.gov/2021/pub/chap_229.htm#sec_12-701) and [CT-6251 for 2017](https://portal.ct.gov/-/media/DRS/Forms/1-2017/Income/CT-6251_1217.pdf/1000#page=1) and [2025](https://portal.ct.gov/-/media/drs/forms/2025/income/ct-6251_1225.pdf#page=1). For federal AMT payers, take the excess over regular CT tax of the lesser of 19% of adjusted tentative minimum tax and 5.5% of CT AMTI. Federal AMTI and tentative tax already include the medical deduction. | −2.81 in 2017, −2.25 in 2018–25 |
| 1801 | [Kentucky Schedule M](https://revenue.ky.gov/Forms/Schedule%20M%20Fill-in.pdf#page=1) line 14 allows premiums even on standard returns, [70% in 1999 and 100% from 2000](https://revenue.ky.gov/DOR%20Training%20Materials/1997_annualreport9798.pdf#page=33). [Schedule A](https://revenue.ky.gov/Forms/740%202017%20Kentucky%20Individual%20Income%20Tax%20Form%20Packet%20for%20Full%20Year%20Resident.pdf#page=41) applies 7.5% of KY AGI to remaining costs through 2013, 10% except for seniors in 2014–16, then 10% for all in 2017. [Both ended in 2018](https://revenue.ky.gov/Forms/2018%20740%20Packet.pdf#page=3). | −5.80 for premiums, 0.00 for other costs |
| 232017 | [Michigan Treasury](https://www.michigan.gov/taxes/property/homestead-property-tax-credit-claim-mi-1040cr-adjustment-or-denial-homeowners-checklist/health-insurance-premiums-and-total-household-resources) and [RAB 1988-46](https://www.michigan.gov/treasury/reference/rab/content/1988/revenue-administrative-bulletin-1988-46). Subtract post-tax insurance alone when figuring household resources for homestead and heating credits from 1977. | −2.10 in 2017, −1.92 in 2018–25 |
| 361 | [Ohio §5747.01(A)(11)](https://codes.ohio.gov/assets/laws/revised-code/authenticated/57/5747/5747.01/10-12-2016/5747.01-10-12-2016.pdf#page=3) and the [1999](https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/forms/ohio_individual/individual/1999/1999_it1040_instructions.pdf#page=18) and [2025](https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/forms/ohio_individual/individual/2025/it1040-booklet.pdf#page=41) worksheets. Deduct care over 7.5% of federal AGI regardless of itemization. See the coverage assumption below. | −0.83 in 2017 to −0.58 in 2025 |
| 392022 | [Pennsylvania Schedule DC](https://www.pa.gov/content/dam/copapwp-pagov/en/revenue/documents/formsandpublications/formsforindividuals/pit/documents/2022/2022_pa-40dc.pdf) requires a federal credit and uses 30% of Form 2441 line 9a in 2022, [100% from 2023](https://www.pa.gov/content/dam/copapwp-pagov/en/revenue/documents/formsandpublications/formsforindividuals/pit/documents/2025/2025_pa-40dc.pdf). | +2.77 in 2022, +9.23 in 2023–25 |
| 461 | [Vermont Act 71 §2](https://legislature.vermont.gov/Documents/2020/Docs/ACTS/ACT071/ACT071%20As%20Enacted.pdf#page=4) and [IN-112 guidance](https://tax.vermont.gov/medical-deduction). From 2019 federal itemizers subtract the positive excess of federal Schedule A line 4 over IN-111 line 6 (standard deduction plus exemptions). | −1.74 in 2019 to −1.15 in 2025 |

**Connecticut trace.** With positive federal AMT in `c(70)`, CT-6251
starts from AMTI in `c(69)` and tentative tax in `c(88) + c(89)`.
The state adjusts for taxable Social Security where applicable and
subtracts the AMT foreign tax credit before applying 19%. Slots 139–140
are capital gains worksheet amounts and 143 is a child credit indicator.
The issue row lowers AMTI by $5,000. In 2017 that also restores $1,250
of AMT exemption. The credit for property taxes follows state AMT.

**Pennsylvania trace.** On both `main` and `origin/main`, the $6,500 medical
increase raised `c(230)` from $0 to $3,125. Federal tax before credits
and the allowed care credit (`c(52)`, `c(53)`, `c(246)`) each fell from
$247.00, $245.46, $244.25 and $243.55 respectively in 2022–25 to zero.
Net federal tax stayed constant. The tentative amount (`c(176)`, `c(197)`)
stayed at $600. [Section 1603-W](https://www.palegis.us/statutes/consolidated/view-statute%26txtType%3DPDF%26SessYr%3D2023%26SessInd%3D0%26ActNum%3D0034.%26chpt%3D000.%26subchpt%3D000.%26sctn%3D008.%26subsctn%3D000.#page=5)
and [Revenue guidance](https://www.pa.gov/agencies/revenue/resources/tax-types-and-information/personal-income-tax/child-and-dependent-care-credit)
condition eligibility on an allowed federal credit. Schedule DC section III
uses [Form 2441](https://www.irs.gov/pub/irs-prior/f2441--2022.pdf) line 9a
for the amount even when line 11 is only partially allowed. Losing $180
or $600 on the second pass explains the positive state rates.

**Input limits.** Ohio allows premiums in full when the taxpayer qualifies
for neither subsidized coverage nor Medicare Part A. TAXSIM lacks
eligibility flags. The model treats wages of either spouse or age 65+
as evidence of eligibility and pools those premiums with other costs.
Vermont has no input for continuing care retirement community fees.
The calculation assumes none are present.

## Audit of all 72 changed existing rows

The regular Vermont calculation and the medical threshold share IN-111
lines 4–6. Use the amounts printed for each filing status and year in
[2019](https://tax.vermont.gov/sites/tax/files/documents/IN-111-2019.pdf),
[2020](https://tax.vermont.gov/sites/tax/files/documents/Income-Booklet-2020.pdf#page=10),
[2021](https://tax.vermont.gov/sites/tax/files/documents/IN-111-2021.pdf),
[2022](https://tax.vermont.gov/sites/tax/files/documents/IN-111-2022.pdf),
[2023](https://tax.vermont.gov/sites/tax/files/documents/IN-111-2023.pdf),
[2024](https://tax.vermont.gov/sites/tax/files/documents/IN-111-Instr-2024.pdf#page=7)
and [2025](https://tax.vermont.gov/sites/tax/files/documents/IN-111-Instr-2025.pdf#page=7).

In the first four rows of this table, **both routes** means
`numlt-age-route.csv` and `numlt-count-route.csv`. Each asterisk matches
suffixes 05, 06, 12, 13, 16, 17, 18, 91 and 92. IDs are taxsimid.

| Snapshot and IDs | Rows | Explanation in dollars |
|---|---:|---|
| Both routes, 4622* | 18 | Head of household standard deduction 9,750 → 9,800. Taxable income falls 50. |
| Both routes, 4623* | 18 | Head of household 10,500 → 10,550. Taxable income falls 50. |
| Both routes, 4624* | 18 | Head of household 11,067 → 11,100 and each exemption 5,112 → 5,100. Taxable income falls 9 for two exemptions, rises 3 for suffix 91 (three) and rises 15 for 92 (four). |
| Both routes, 462506 and 462513 | 4 | Head of household 11,475 → 11,450. Taxable income rises 25. |
| `numlt-complete.csv` 462405 and 462412, `numlt-no-dep6.csv` and `numlt-no-dep17.csv` 462405 each | 4 | Same 2024 head of household correction with two exemptions. Taxable income falls 9. |
| `state-eic-relative-age.csv` 13 and 14 | 2 | Same 2025 head of household correction. Taxable income stays zero. |
| `vt-2020-renter-rebate.csv` 6 | 1 | 2019 single 6,200 → 6,150. Taxable income rises 50. |
| `vt-2020-renter-rebate.csv` 19, 21 and 22 | 3 | 2020 age allowance 1,000 → 1,050. Taxable income falls 50 for 19 and stays zero for 21 and 22. |
| `vt-child-care-contribution.csv` 2 and `vt-child-care-contribution-floor.csv` 4 | 2 | 2024 single 7,378 → 7,400 less 12 for one exemption. Taxable income falls 10 for 2 and stays zero for 4. |
| `vt-child-care-contribution-default.csv` 3 and `vt-child-care-contribution-floor.csv` 7 | 2 | 2024 joint 14,756 → 14,850 less 24 for two exemptions. Taxable income stays zero for 3 and falls 70 for 7. |

Only exemptions (`v33`), standard deductions (`v34`), taxable income
(`v36`), `staxbc` and `siitax` changed. The 66 taxable changes flow through
the 3.35% bracket, with tax before and after credits rounded separately
for output. Six returns still have zero taxable income. All existing
federal results, credits and marginal rates are unchanged.
