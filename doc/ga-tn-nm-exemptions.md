# Georgia filer exemptions and Tennessee and New Mexico income limits

## Georgia · #408

On a claimed person's own return, `mstat=8` gives single status, `d(7)=0` and
`d(105)=1`. [Georgia DOR](https://dor.georgia.gov/general-individual-income-tax-questions-faq)
directs that person to claim one exemption for years with a filer exemption.
The parent's deduction for a dependent is separate. The [annual test](../tests/run.py)
checks the following amounts in `v33` on $30,000 of wages, with no dependents.

| Tax years | Claimed or ordinary single | Joint | Authority |
|---|---:|---:|---|
| 1977–79 | $1,500 | $3,000 | [1976 Act 819 §§1–2](https://dlg.usg.edu/record/dlg_zlgl_363741001), former §92-3106(a), and [1978 laws, pp. 542, 1471](https://dlg.usg.edu/record/dlg_zlgl_384245475) |
| 1980–86 | $1,500 | $3,000 | [1979 Act 2 §§66–67, 116](https://dlg.usg.edu/record/dlg_zlgl_396303239), former §91A-3606 |
| 1987–93 | $1,500 | $3,000 | [1987 Act 165 §§1–2, 10](https://dlg.usg.edu/record/dlg_ggpd_l407-1987-v-1) |
| 1994–97 | $1,500 | $3,000 | [1994 Act 846 §1](https://dlg.usg.edu/record/dlg_zlgl_552861174) changed amounts for dependents claimed |
| 1998–2012 | $2,700 | $5,400 | [1998 Act 499 §§1, 4](https://dlg.usg.edu/record/dlg_zlgl_588975830) |
| 2013–23 | $2,700 | $7,400 | [2012 HB 386 §2-1](https://www.legis.ga.gov/Legislation/20112012/126282.pdf#page=18) and [2023 Form 500-ES](https://dor.georgia.gov/document/document/2023-500-es-estimated-tax-individuals-and-fiduciaries/download#page=2) |
| 2024–25 | $0 | $0 | [2023 SB 56 §2-3](https://gov.georgia.gov/document/2023-signed-legislation/sb-56/download#page=8) removed the filer exemption from 2024. [O.C.G.A. §48-7-26, pp. 60–62](https://www.legis.ga.gov/api/document/docs/default-source/joint-features-document-library/t48-ch7-8-%28v37%29-2024-pdf.pdf#page=74) and [2025 Form 500-ES](https://dor.georgia.gov/document/document/2025-500-es-estimated-tax-individuals-and-fiduciaries/download#page=2) retain $4,000 per dependent claimed. |

## Georgia itemized deductions · #244

[HB 1437 §§2-4 and 5-1](https://gov.georgia.gov/document/2022-signed-legislation/hb-1437/download#page=9)
established Georgia's SALT limit from 2024. Under
[O.C.G.A. §48-7-27(b)(3)](https://www.legis.ga.gov/api/document/docs/default-source/joint-features-document-library/t48-ch7-8-%28v37%29-pdf.pdf#page=19),
Georgia adds back the federal deduction above $10,000 for single, head of
household and joint returns or $5,000 for separate returns. The federal
limit already did this in 2024. For 2025 use the amount allowed on federal
Schedule A line 5e (`c(215)`). Georgia income tax and property tax share
the cap. [Form 500 line 12b](https://dor.georgia.gov/document/document/2025-it-511-individual-income-tax-booklet/download#page=17)
separately removes income tax paid to other states.

In [deduction-convergence.csv](../tests/cases/deduction-convergence.csv)
row 12, the $10,000 limit leaves $305,468.20 taxable in Georgia.
At 5.19%, tax is $15,853.80 before the $300 itemizer credit and $250
surplus refund. Net tax is $15,303.80. The [separate refund](salt-rebates.md)
leaves $15,553.80 deductible federally, giving $299,914.40 taxable and
[$74,517.29 of federal tax](https://www.irs.gov/irb/2024-45_IRB).
The state rate is 5.19% and the federal rate is 35% × (1 − 0.0519) = 33.18%.

## Senior income limits · #386

The [cases](../tests/cases/tn-nm-senior-alimony.csv) treat positive `nonprop`
as alimony received. Negative `nonprop` does not reduce this income. Option
49 set to 21 omits it. Both states exclude the CSV reader's $0.001 dividend
increment when comparing income with inclusive ceilings.

### Tennessee

At age 65 for either filer, the Hall exemption tests income from all sources.
Tennessee adds alimony to shared household income only for this test.
The tax base and shared `v30` output exclude it.

| Tax years | Single | Joint | Authority |
|---|---:|---:|---|
| 1977 | $4,800 | $6,000 | [1976 House Journal p. 2386](https://capitol.tn.gov/Archives/House/89GA/Publications/web%20journ%201976/03011976rd70.pdf#page=64), §67-2605(b) |
| 1978–85 | $6,000 | $10,000 | [1978 SB 625 amendment](https://capitol.tn.gov/Archives/House/90GA/Publications/web%20journ%201978/03221978rd79.pdf#page=13), [passage](https://capitol.tn.gov/Archives/House/90GA/Publications/web%20journ%201978/03281978rd81.pdf#page=17) and [UT summary of ch. 849](https://www.mtas.tennessee.edu/system/files/mrln/books/main/acts1978.pdf#page=39) |
| 1986–98 | $9,000 | $15,000 | [UT summary of 1985 ch. 395](https://www.mtas.tennessee.edu/system/files/mrln/books/main/acts1985.pdf#page=35) and [legislature's account of prior §67-2-104(b)](https://wapp.capitol.tn.gov/apps/BillInfo/Default?BillNumber=HB2910&GA=100) |
| 1999 | $14,000 | $23,000 | [1998 ch. 1032 §1](https://capitol.tn.gov/Bills/100/Chapter/PC1032.pdf) |
| 2000–11 | $16,200 | $27,000 | [1998 ch. 1032 §1](https://capitol.tn.gov/Bills/100/Chapter/PC1032.pdf) |
| 2012 | $26,200 | $37,000 | [Department of Revenue, HIT-12](https://revenue.support.tn.gov/hc/en-us/articles/360057846791-HIT-12-Affidavit-for-Hall-Income-Tax-Exemption) |
| 2013–14 | $33,000 | $59,000 | [2013 ch. 322](https://www.tn.gov/revenue/tax-resources/legal-resources/legislative-summaries/2013-legislative-summaries.html) |
| 2015–20 | $37,000 | $68,000 | [Department of Revenue](https://www.tn.gov/revenue/taxes/hall-income-tax/exemptions-and-deductions.html) also exempts either filer aged 100 from 2018 regardless of income. |

The [repeal](https://revenue.support.tn.gov/hc/en-us/articles/360057355792-HIT-4-Hall-Income-Tax-Rate)
applies from 2021.

### New Mexico

The [Bureau of Revenue, February 1976, p. 2](https://ecommons.cornell.edu/server/api/core/bitstreams/e767ce2e-2413-4c78-8073-8e4bf91db1a7/content#page=2)
describes modified gross income from all sources before losses.
[A contemporary analysis, p. 576](https://www.nmlegis.gov/handouts/RSTP%20101923%20Item%207%20Boyle%20-%20A%20Comprehensive%20Tax%20Credit.._.pdf#page=8)
specifically includes alimony. The [legislative committee history, p. 14](https://www.nmlegis.gov/handouts/RSTP%20092619%20Item%203%20O%27Neill%20Prop%20Tax%20Summary%20History.pdf#page=14)
dates the property rebate to 1977. The [1978–79](https://library.unt.edu/gpo/acir/SFFF/SFFF-1978-1979.pdf#page=80)
and [1980–81 ACIR tables](https://library.unt.edu/gpo/acir/SFFF/SFFF-1980-1981.pdf#page=171)
confirm the $16,000 ceiling and $250 cap. The early-year interpretation
relies on these records. The original 1978–81 returns and
[session laws](https://libguides.law.unm.edu/c.php?g=244202&p=2316822)
for 1977 ch. 196 §1 and 1981 ch. 37 §28 could not be verified directly.

[New Mexico's regulation history](https://www.srca.nm.gov/wp-content/uploads/attachments/03.003.0001.pdf#page=10)
records the 1982 rule under former §7-2-2(Q).
[2003 ch. 275 §§1, 5](https://www.nmlegis.gov/sessions/03%20Regular/FinalVersions/house/HB0282.html)
reproduces §§7-2-2(L)(8) and 7-2-18. The [1998](https://taxsim.nber.org/historical_state_tax_forms/NM/1998/1998pit-rc-ins.pdf#page=3),
[2021](https://realfile.tax.newmexico.gov/2021pit-rc-ins.pdf#page=4) and
[2025](https://realfile.tax.newmexico.gov/2025pit-rc-ins.pdf#page=4)
instructions include alimony. TAXSIM uses the statewide ceiling and has no
county input. The same income feeds the low-income rebate and the
[day care credit](https://www.tax.newmexico.gov/wp-content/uploads/sites/6/2020/10/2019pit-rc-ins.pdf#page=1).

The other taxable CSV income fields already enter both states' sums.
Tennessee includes `transfers`. New Mexico's sum omits that mixed field,
which does not distinguish qualifying benefits from excluded payments.
The separate 1990 food credit still uses `d(159)`.

### Existing snapshot audit

Only four 2021 New Mexico rows changed in
[payments-2020-returns-eic.csv](../tests/expected/payments-2020-returns-eic.csv).
Each change is in the low-income rebate (`sptcr`), total credits (`v40`),
state tax and the wage marginal rate. All federal amounts are unchanged.

| ID | Income before → after | Rebate before → after | State tax before → after | Rate before → after |
|---|---:|---:|---:|---:|
| 1824 | $33,000.51 → $39,000.50 | $43.33 → $0 | $294.69 → $338.03 | 8.17% → 8.84% |
| 1835 | $0 → $10,000 | $195 → $184.99 | −$195 → −$184.99 | −3.06% → −4.56% |
| 1836 | $49 → $10,000 | $195 → $184.99 | −$196.50 → −$186.48 | −3.06% → −4.56% |
| 1837 | $50 → $10,000 | $195 → $184.99 | −$796.53 → −$786.52 | −3.06% → −4.56% |

ID 1824 exceeds the [$36,000 limit](https://realfile.tax.newmexico.gov/2021pit-rc-ins.pdf#page=5).
For the other three, TAXSIM's default interpolation between the $9,001 and
$10,001 cutoffs gave $184.985015 before rounding, and $170.015 since #649. Case 46 checks the
printed $170 amount with option 88. ID 1837 keeps its $600 payment.
