# Care, child credits and Nebraska dependent returns

[Cases](../tests/cases/care-ne-dep-251-120.csv) and [expected results](../tests/expected/care-ne-dep-251-120.csv) for [#251](https://github.com/PolicyEngine/taxsim/issues/251) and [#120](https://github.com/PolicyEngine/taxsim/issues/120). The baseline is `origin/main` at `4481cb40`. TAXSIM treats a single filer with a child as head of household.

## Care and child credits

| Cases | Baseline | Verified result |
|---|---|---|
| MA 101–112 | Already capped | In 1982, $2,000 and $2,400 of care both leave $23,100 taxable (`v36`). |
| NE 201–215 | $1,425 in both modes | At $22,500 in 2021, $3,000 × 50% × 90% gives $1,350 with option 88. Default interpolation uses 95% and gives $1,425 (`v38`). |
| NE 220–235 | $837 stepped at $22,500 in 2022–25 | The stepped rate there is 31% × 90%. At exactly $29,000, 2021–23 also applied the nonrefundable credit. Only the refundable credit applies there. |
| NC 301–330 | $0 at age 18 in 1998–2002 | $60 in each year. Case 308 reduces 2001 tax from $1,272 to $1,212. Counts 0/0/0/1 give the same result. |
| NC 401–425 | $100 at $32,000 in 2014–15, already $125 in 2016–17 | $125 at $32,000 and $100 one cent above. The second band includes $80,000. |
| WI 501–517 | $260 at $31,000 in 2024–25 | $270 at $31,000 and $260 one cent above. Case 508 uses federal AGI of $31,250 even though Wisconsin AGI is $30,875. |

**Massachusetts.** Under [1977 c.599 §§6 and 11](https://archives.lib.state.ma.us/server/api/core/bitstreams/8cdec2b8-a5aa-4960-bcb0-fda2a81e2bc0/content), [G.L. c.62 §3(B)(a)(7)](https://www.mass.gov/letter-ruling/letter-ruling-83-76-child-care-deduction-for-non-residents) allowed five times the [20% federal credit](https://www.govinfo.gov/content/pkg/STATUTE-90/pdf/STATUTE-90-Pg1520.pdf#page=44) before the tax limit. The one-child and multiple-child caps were $2,000/$4,000 for 1977–82. [1983 c.233 §§11, 19 and 101](https://archives.lib.state.ma.us/server/api/core/bitstreams/ecae5c31-ac29-40d6-8eb8-e65b5988e64f/content) adopted [eligible expenses capped at $2,400/$4,800](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=27) for 1983–86. The verification uses the acts and DOR ruling. Annual Form 1 scans were unavailable.

**Nebraska.** [§77-2715.07(2)](https://nebraskalegislature.gov/laws/statutes.php?statute=77-2715.07) reduces the percentage by ten points per started $1,000 above $22,000. Form 2441N lines 3–11 set the expense limits and rates for [2021](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2021/f_2441n.pdf), [2022](https://revenue.nebraska.gov/sites/default/files/doc/Form_2441N_Ne_Child_and_Dependent_Care_Expenses_8-618-2022.pdf), [2023](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2023/incometax/f_2441N_2023_Final.pdf), [2024](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/f_2441N.pdf) and [2025](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/f_2441N.pdf). Cases 214–215 use the option 79 state year for this form.

**North Carolina.** [S.L. 1995-42 §§3–4](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1995-1996/SL1995-42.html) used IRC §151(c)(1)(B) from 1995. [The legislature explains](https://webservices.ncleg.gov/ViewDocSiteFile/70113#page=36) that children under 19 and students under 24 qualified. TAXSIM lacks student status and uses under 19. [S.L. 2003-284 §§39B.2–3](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2003-2004/SL2003-284.html) adopted federal child credit eligibility in 2003. The [credit amounts](https://www.ncdor.gov/documents/reports/statistical-abstract-north-carolina-taxes-2024/open#page=47) were $60 through 2002, $75 in 2003 and $100 from 2004. Through 2013, federal AGI had to be below $60,000 single, $100,000 joint, $80,000 head of household or $50,000 separate. [S.L. 2013-316 §1.1(e)–(f)](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2013-2014/SL2013-316.html) introduced inclusive bands. [D-401 p. 17](https://www.ncdor.gov/documents/files/2017-d-401-individual-income-tax-instructions/open#page=17) groups qualifying widows with joint filers.

**Wisconsin.** [2024](https://www.revenue.wi.gov/TaxForms2024/2024-ScheduleWI-2441.pdf#page=2) and [2025 WI-2441](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleWI-2441.pdf#page=2) lines 10–11 use federal AGI in both modes. The credit tests remove TAXSIM's synthetic $0.001 only when present. Real dividend cents survive, and PUF and option 49=12 receive no extra subtraction.

## Nebraska dependent standard deduction

[§77-2716.01(3)–(4)](https://nebraskalegislature.gov/laws/statutes.php?statute=77-2716.01) governs 2018 onward. Subsection (2) ends in 2017. Each linked 1040N line 6 instruction takes the smaller of the full federal dependent deduction and Nebraska chart amount, including age and blindness additions.

| 1040N instructions | Federal 1040 line | Single | Per age or blindness box |
|---|---|---:|---:|
| [2018](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2018/f_1040n_booklet.pdf#page=7) | 8 | $6,750 | $1,600 |
| [2019](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2019/f_1040n_booklet.pdf#page=7) | 9 | $6,900 | $1,600 |
| [2020](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2020/f_1040n_booklet.pdf#page=7) | 12 | $7,000 | $1,650 |
| [2021](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2021/f_1040n_booklet.pdf#page=7) | 12a | $7,100 | $1,650 |
| [2022](https://revenue.nebraska.gov/sites/default/files/doc/2022_Ne_Individual_Income_Tax_Booklet_8-307-2022_final_8.pdf#page=9) | 12 | $7,350 | $1,700 |
| [2023](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2023/incometax/f_1040n_booklet_2023_Final.pdf#page=9) | 12 | $7,900 | $1,850 |
| [2024](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2024/f_Individual_Income_Tax_Booklet.pdf#page=9) | 12 | $8,350 | $1,950 |
| [2025](https://revenue.nebraska.gov/sites/default/files/doc/tax-forms/2025/f_Individual_Income_Tax_Booklet.pdf#page=13) | 12e | $8,600 | $2,000 |

Cases 601–659 cover both routines. In case 622, $3,000 of wages plus $400 gives `v34` of $3,400, down from $7,350. The $2,000 interest leaves $1,600 taxable and $39.36 tax. Option 79 shifts the state chart while `c(3)` follows the federal year. Federal itemizers retain the pre-election amount in `c(177)` for comparison with Nebraska items. The [2025 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--2025.pdf#page=2) reports Schedule 1-A separately on line 13b.

## Controls and snapshot audit

All #120 controls already passed on the baseline. NJ 705–706 finish without STOP 229. OR 701–702 retain $215 federal tax and 707–709 stay finite, with [2022's $2,420 cap](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=15) leaving $980 taxable. [VA](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2024-760-instructions.pdf#page=17) 703–704 deduct $8,500 and 713 stops at $3,000 of earnings. [IA](https://revenue.iowa.gov/sites/default/files/2024-04/2023%20Expanded%20Instructions_032924.pdf#page=8) 710 gets $40 and owes $397.52. [ID](https://tax.idaho.gov/wp-content/uploads/forms/EFO00089/EFO00089_12-30-2022.pdf#page=4) 711–712 deduct $3,400 and $12,950.

**Zero existing snapshot rows changed.** Both builds produced identical output and diagnostics for all 34,097 rows in the 910 existing fixtures. Of the 185 new cases, 52 Nebraska rows, 20 North Carolina rows and 7 Wisconsin rows differ from the baseline. The other 106 are unchanged controls.
