# California Schedule P (540)

Both California routines use `catmt` with the **California law year**,
filing status and alternative minimum taxable income (AMTI) before the
separate-return adjustment. This matters when option 79 shifts state law.
The function returns tentative minimum tax (TMT) before credits.

1. For a separate return, add 25% of AMTI above the line 21 threshold,
   capped at the separate exemption. A dash means no adjustment.
2. Reduce the exemption by 25% of adjusted AMTI above the phase-out start,
   stopping at zero. Multiply positive AMTI in excess of the remaining
   exemption by the annual rate.
3. Payable AMT is the positive excess of TMT over regular tax before
   credits. Use that same TMT for the credit limits below, including on
   returns with zero payable AMT.

See [R&TC §17062](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=RTC&sectionNum=17062)
and [Schedule P, lines 17–26 and Part III](https://www.ftb.ca.gov/forms/2025/2025-540-p.pdf).

## Annual parameters

Dollar amounts in each triple are **single or head of household / joint
or qualifying surviving spouse / married filing separately**. The
separate exemption also caps the line 21 increase. The 2008 worksheet
prints $310,060, one dollar above the sum of the phase-out start and
four exemptions. Use the printed amount.

The early years use the legislation identified below. P links point to
FTB Schedule P or its instructions. Where an FTB or NBER copy was
unavailable, the link goes to a mirror of the original FTB document.
The worksheet links for 1998–2017 include the separate-return calculation.
Section 17062(b)(3)(A) supplies the rates from 1991. No amounts are
interpolated.

| Year | Exemptions | Phase-out starts | Line 21 | Rate | Source |
|---|---:|---:|---:|---:|---|
| 1987 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | — | 7% | [1987 ch. 1138][a] |
| 1988 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 7% | [1988 ch. 628](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1988/88Vol2.PDF#page=454), [1989 §162][b] |
| 1989 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 7% | [1989 ch. 1352][c] |
| 1990 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 7% | [1990 ch. 1349](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1990/90Vol4.PDF#page=157) |
| 1991 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 8.5% | [§17062][e], [IRC §55][g] |
| 1992 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 8.5% | [540, Step 6][d] |
| 1993 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 8.5% | [§17062][e], [IRC §55][g] |
| 1994 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 8.5% | [§17062][e], [IRC §55][g] |
| 1995 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 8.5% | [§17062][e], [IRC §55][g] |
| 1996 | 30,000 / 40,000 / 20,000 | 112,500 / 150,000 / 75,000 | 155,000 | 7% | [1996 ch. 954][e] |
| 1997 | 33,750 / 45,000 / 22,500 | 112,500 / 150,000 / 75,000 | 165,000 | 7% | [1997 ch. 611][f] |
| 1998 | 42,945 / 57,260 / 28,630 | 161,044 / 214,725 / 107,362 | 221,882 | 7% | [P instructions](https://eformrs.com/Forms98/States98/CA/CA540P.PDF#page=4), [ch. 322][h] |
| 1999 | 44,062 / 58,749 / 29,374 | 165,231 / 220,308 / 110,153 | 227,649 | 7% | [P instructions](https://eformrs.com/Forms99/States99/CA/CA540P.PDF#page=5) |
| 2000 | 45,692 / 60,923 / 30,461 | 171,345 / 228,459 / 114,229 | 236,073 | 7% | [P instructions](https://eformrs.com/Forms00/States00/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2000/00_540P.pdf) |
| 2001 | 48,114 / 64,152 / 32,075 | 180,426 / 240,567 / 120,283 | 248,583 | 7% | [P instructions](https://eformrs.com/Forms01/States01/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2001/01_540p.pdf) |
| 2002 | 48,836 / 65,114 / 32,556 | 183,132 / 244,176 / 122,087 | 252,311 | 7% | [P instructions](https://eformrs.com/Forms02/States02/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2002/02_540p.pdf) |
| 2003 | 49,910 / 66,547 / 33,272 | 187,161 / 249,548 / 124,773 | 257,861 | 7% | [P instructions](https://eformrs.com/Forms03/States03/CA/CA540P.PDF#page=5) |
| 2004 | 51,457 / 68,610 / 34,303 | 192,963 / 257,284 / 128,641 | 265,853 | 7% | [P instructions](https://eformrs.com/Forms04/States04/CA/CA540P.PDF#page=5) |
| 2005 | 52,898 / 70,531 / 35,263 | 198,366 / 264,488 / 132,243 | 273,295 | 7% | [P instructions](https://eformrs.com/Forms05/States05/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2005/05_540p.pdf) |
| 2006 | 55,437 / 73,916 / 36,956 | 207,888 / 277,183 / 138,591 | 286,415 | 7% | [P instructions](https://eformrs.com/Forms06/States06/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2006/06_540p.pdf) |
| 2007 | 57,156 / 76,207 / 38,102 | 214,333 / 285,776 / 142,887 | 295,295 | 7% | [P instructions](https://eformrs.com/Forms07/States07/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2007/07_540p.pdf) |
| 2008 | 60,014 / 80,017 / 40,007 | 225,050 / 300,065 / 150,031 | 310,060 | 7% | [P instructions](https://eformrs.com/Forms08/States08/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2008/08_540p.pdf) |
| 2009 | 59,114 / 78,817 / 39,407 | 221,674 / 295,564 / 147,781 | 305,409 | 7.25% | [P instructions](https://eformrs.com/Forms09/States09/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2009/ftb540p.pdf) |
| 2010 | 59,646 / 79,526 / 39,762 | 223,669 / 298,224 / 149,111 | 308,159 | 7.25% | [P instructions](https://eformrs.com/Forms10/States10/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2010/10_540p.pdf) |
| 2011 | 61,256 / 81,673 / 40,836 | 229,708 / 306,276 / 153,137 | 316,481 | 7% | [P instructions](https://eformrs.com/Forms11/States11/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2011/ftb540p.pdf) |
| 2012 | 62,420 / 83,225 / 41,612 | 234,072 / 312,095 / 156,047 | 322,495 | 7% | [P instructions](https://eformrs.com/Forms12/States12/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2012/ftb540p-3.pdf) |
| 2013 | 63,481 / 84,640 / 42,319 | 238,051 / 317,401 / 158,700 | 327,976 | 7% | [P instructions](https://eformrs.com/Forms13/States13/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2013/13_540p.pdf) |
| 2014 | 64,878 / 86,502 / 43,250 | 243,288 / 324,384 / 162,191 | 335,191 | 7% | [P instructions](https://eformrs.com/Forms14/States14/CA/CA540P.PDF#page=5), [P](https://taxsim.nber.org/historical_state_tax_forms/CA/2014/14_540p.pdf) |
| 2015 | 65,721 / 87,627 / 43,812 | 246,451 / 328,601 / 164,299 | 339,547 | 7% | [P instructions](https://eformrs.com/Forms15/States15/CA/CA540P.PDF#page=5), [P](https://www.ftb.ca.gov/forms/2015/15_540p.pdf) |
| 2016 | 67,101 / 89,467 / 44,732 | 251,626 / 335,502 / 167,749 | 346,677 | 7% | [P instructions](https://eformrs.com/Forms16/States16/CA/CA540P.PDF#page=5), [P](https://www.ftb.ca.gov/forms/2016/16_540p.pdf) |
| 2017 | 68,846 / 91,793 / 45,895 | 258,168 / 344,225 / 172,110 | 355,690 | 7% | [P instructions](https://eformrs.com/Forms17/States17/CA/CA540P.PDF#page=5), [P](https://www.ftb.ca.gov/forms/2017/17_540p.pdf) |
| 2018 | 71,531 / 95,373 / 47,685 | 268,237 / 357,650 / 178,822 | 369,562 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2018/18-540P-instructions.html) |
| 2019 | 73,748 / 98,330 / 49,163 | 276,552 / 368,737 / 184,365 | 381,017 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2019/2019-540p-instructions.html) |
| 2020 | 74,780 / 99,707 / 49,851 | 280,424 / 373,899 / 186,946 | 386,350 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2020/2020-540p-instructions.html) |
| 2021 | 78,070 / 104,094 / 52,044 | 292,763 / 390,351 / 195,172 | 403,348 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2021/2021-540-p-instructions.html) |
| 2022 | 84,550 / 112,734 / 56,364 | 317,062 / 422,750 / 211,371 | 436,827 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2022/2022-540-p-instructions.html) |
| 2023 | 87,171 / 116,229 / 58,111 | 326,891 / 435,855 / 217,924 | 450,368 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2023/2023-540-p-instructions.html) |
| 2024 | 90,048 / 120,065 / 60,029 | 337,678 / 450,238 / 225,115 | 465,231 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2024/2024-540-p-instructions.html) |
| 2025 | 92,749 / 123,667 / 61,830 | 347,808 / 463,745 / 231,868 | 479,188 | 7% | [FTB P instructions](https://www.ftb.ca.gov/forms/2025/2025-540-p-instructions.html) |

### Enacted amounts and effective dates

- [1987 chapter 1138 §41][a] incorporated IRC §§55–59 at 7%.
  [1988 chapter 11 §9](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1988/88Vol1_Chapters.pdf#page=54)
  revised regular tax retroactively. [1991 chapter 117 §16](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1991/91Vol1.PDF#page=726)
  and [1996 chapter 954 §14][e] specify 8.5% through 1995 and 7% from
  1996. The [retrospective FTB 3834 table](https://www.ftb.ca.gov/forms/2025/2025-3834-instructions.html)
  conflicts with the statute for 1996. The later temporary 7.25% rate
  covers only 2009 and 2010.
- [IRC §55(d) and amendment notes][g] give the original amounts and the
  25% phase-out. [Public Law 100-647 §1007(a)(3)](https://www.govinfo.gov/content/pkg/STATUTE-102/pdf/STATUTE-102-Pg3342.pdf#page=87)
  applies the separate-return adjustment to years ending after
  November 10, 1988. [1989 chapter 1352 §162][b] applies those technical
  corrections on the federal schedule, including calendar 1988.
- [R&TC §17024.5(a)](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=RTC&sectionNum=17024.5.)
  kept the January 1, 1993 IRC through 1996. The exemption increase in
  [Public Law 103-66 §13203(b)–(c)](https://www.govinfo.gov/content/pkg/STATUTE-107/pdf/STATUTE-107-Pg312.pdf#page=151)
  came in August 1993. [1997 chapter 611 §2][f] advanced conformity to
  January 1, 1997. [1998 chapter 322 §14][h] gives the California
  amounts, including the separate exemption and phase-out start.

[a]: https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1987/87Vol3.PDF#page=35
[b]: https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1989/89Vol3.PDF#page=1473
[c]: https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1989/89Vol3.PDF#page=1389
[d]: https://taxsim.nber.org/historical_state_tax_forms/CA/1992/1992CA.pdf#page=27
[e]: https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1996/vol%204.pdf#page=304
[f]: https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1997/Vol_4.pdf#page=548
[g]: https://www.govinfo.gov/content/pkg/USCODE-1994-title26/pdf/USCODE-1994-title26-chap1-subchapA-partVI.pdf#page=2
[h]: https://www.leginfo.ca.gov/pub/97-98/bill/asm/ab_2751-2800/ab_2797_bill_19980820_chaptered.pdf#page=35

## Business income on line 17

[1996 chapter 954 §14][e] added R&TC §17062(b)(4).
[FTB 6839, questions 1–4](https://www.zillionforms.com/2003/P53986.PDF)
(FTB publication on a mirror) confirms the 1996 start and explains the
deductions. [Schedule P, General Information G and line 17](https://www.ftb.ca.gov/forms/2025/2025-540-p-instructions.html)
covers business income including pass-through shares. TAXSIM has no
gross receipts. Assume aggregate receipts after returns and allowances,
including proportionate shares, are below $1 million for the whole return.

Combine business profits and losses across both spouses. Subtract the
deductible half of self-employment tax (`c(175) / 2`) and the Keogh
deduction (`c(14)`, no direct CSV input). Exclude the positive balance.
A net loss gives a zero exclusion and stays in income to the extent
allowed. The pre-1996 loss adjustments are unchanged. California's
[2012 Schedule CA instructions, line 27](https://taxsim.nber.org/historical_state_tax_forms/CA/2012/2012%20Instructions%20for%20Schedule%20CA%20%28540%29%20--%20California%20Adjustments%20%E2%80%94%20Residents%20-%2012_540cains.pdf#page=5)
retain the half deduction during the federal payroll tax holiday. The
existing 2011–12 California AGI adjustment is approximate.

| CSV inputs | Slots used once | Treatment |
|---|---|---|
| `psemp`, `ssemp` | `d(17)` | Combined Schedule C. `d(216)` repeats the spouse share. |
| `pbusinc`, `sbusinc` | `d(211)`, `d(214)` | Active business profits or losses. |
| `pprofinc`, `sprofinc` | `d(212)`, `d(215)` | Professional businesses also qualify. |
| `scorp`, `otherprop` | `d(213)`, `d(79)` already in `c(8)` | Use the Schedule E total as a proxy for business income. |
| `nonprop` | `d(21)` | No business designation. Keep the separate legacy adjustment. |

See the [NBER inputs](https://taxsim.nber.org/taxsimtest/),
[`blocvars.for`](../src/blocvars.for), [CSV mapping](../src/taxsim.for),
[`law87`](../src/law87.for) and [`law24`](../src/19la.for).
Option 89 also includes the primary business and professional amounts
in `otherprop`. Remove that duplication unless option 86 replaces
Schedule E. Only trade or business items qualify under the form.
The proxy may overstate the exclusion for unrelated property or trust
income. TAXSIM cannot identify business sales in general capital gains.

For example, fixture 23 has $30,000 of profit and a $2,119.43 deduction.
Line 17 is $27,880.57. Removing that amount from $97,980.57 of AGI and
allowing $10,000 mortgage and $100 investment interest leaves $60,000
AMTI. There is no TMT and all $204 of care fits.

## Credit limits

[1988 chapter 31 §1](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1988/88Vol1_Chapters.pdf#page=218)
applies the floor from 1987, with an exception for exemption credits.
[1989 chapter 1352 §§6–6.5](https://clerk.assembly.ca.gov/sites/clerk.assembly.ca.gov/files/archive/Statutes/1989/89Vol3.PDF#page=1368)
removed that exception. [AB 1637](https://leginfo.legislature.ca.gov/faces/billNavClient.xhtml?bill_id=199920000AB1637)
restored it for 1999. Thus in 1989–98 limit exemptions first to regular tax
above TMT. In the other years exemptions can use all regular tax.

[1992 Form 540 Step 6, lines 21 and 26][d] puts nonrefundable care after
exemptions. For 1987–92 and from 2011, allow at most the positive balance
of regular tax after exemptions less TMT. Care lapsed in 1993–99 and was
refundable in 2000–10. See [FTB 540X, page 4](https://www.ftb.ca.gov/forms/2016/16_540xins.pdf#page=4),
[SB 86](https://www.leginfo.ca.gov/pub/11-12/bill/sen/sb_0051-0100/sb_86_bill_20110324_chaptered.html),
[R&TC §17039](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=RTC&sectionNum=17039.)
and Schedule P Part III, section A1, code 232. Report allowed care in
`v38` and include it in `v40`. Refundable rent through 1992 remains
outside the reporting cap.

TAXSIM integrates marginal rates across indexed brackets. This can
differ from the published tax tables even when final tax equals TMT.
With a partial care credit, each dollar of difference in regular tax
also changes allowed care and total credits by a dollar.

| Fixture | Year | Table tax | Continuous tax | TMT | Table care | Continuous care | Table / continuous total credits |
|---|---|---:|---:|---:|---:|---:|---:|
| 15 | [2018](https://www.ftb.ca.gov/forms/2018/18-540-taxtable.html) | 1,394 | 1,394.11 | 837.83 | 71.17 | 71.28 | 556.17 / 556.28 |
| 16 | [2025](https://www.ftb.ca.gov/forms/2025/2025-540-taxtable.pdf) | 1,168 | 1,167.67 | 494.27 | 45.73 | 45.40 | 673.73 / 673.40 |
| 17 | [2011](https://eformrs.com/Forms11/States11/CA/CA540.PDF#page=59) | 1,445 | 1,445.65 | 962.08 | 65.92 | 66.57 | 482.92 / 483.57 |
| 18 | [2020](https://www.ftb.ca.gov/forms/2020/2020-540-taxtable.pdf) | 1,182 | 1,182.37 | 575.40 | 99.60 | 99.97 | 606.60 / 606.97 |

### Historical renter fixtures

Cases 8–13 check the $60 refundable credit. They pair $80,000 of wages
with an $80,000 self-employment loss. Assume an ordinary, fully
deductible active loss, no AMT preference and an eligible renter.
Regular tax and AMT would both be zero, leaving a $60 refund. A loss
alone does not establish an adjustment under [IRC §§56–58][g].
See the contemporaneous Forms 6251 for
[1987](https://www.irs.gov/pub/irs-prior/f6251--1987.pdf),
[1988](https://www.irs.gov/pub/irs-prior/f6251--1988.pdf),
[1989](https://www.irs.gov/pub/irs-prior/f6251--1989.pdf) and
[1990](https://www.irs.gov/pub/irs-prior/f6251--1990.pdf), and
[California's historical renter credit table](https://www.ftb.ca.gov/forms/2016/16_540xins.pdf#page=4).

The pre-1996 calculation still adds the loss and the standard deduction
to taxable income floored at zero. Applying 7% in place of 8.5% changes
only the following existing rows of `tests/expected/ca-schedule-p.csv`
relative to `352209a`. Values are **AMT / net state tax**. The model
continues to report $60 in `v40` on all six returns. The amounts below
test the rate change under the legacy loss treatment.

| ID | Year | Main (`9bb9f60`) and `352209a` | Revised | Form under the assumptions above |
|---|---|---:|---:|---:|
| 8 | 1987 | 4,409.80 / 4,349.80 | 3,631.60 / 3,571.60 | 0 / −60 |
| 9 | 1988 | 4,419.66 / 4,359.66 | 3,639.72 / 3,579.72 | 0 / −60 |
| 10 | 1989 | 4,425.95 / 4,365.95 | 3,644.90 / 3,584.90 | 0 / −60 |
| 11 | 1990 | 4,434.37 / 4,374.37 | 3,651.83 / 3,591.83 | 0 / −60 |
