# State itemizing with the federal standard deduction

For the [issue 699 cases](../tests/cases/state-election-699.csv), TAXSIM
compares the existing result with a federal standard return that keeps
state expenses. A lower combined tax wins. Ties retain the existing
result, including unused deductions. Option 51 set to 1 holds the
federal election fixed. Option 51 set to 3 and option 30 already pass
expenses to the states and skip this comparison.

## Years covered

* **Alabama from 1982.** [Rule 810-3-15-.19(1), (3), (5), p. 3](https://file.admincode.legislature.state.al.us/JCARR/JCARR-JUN-22/REV%20810-3-15-.19.pdf#page=3)
  allows the standard deduction “instead of itemizing” and separately
  allows federal income tax. Form 40 instructions, p. 8, say to “figure
  your deduction both ways” ([2007](https://www.revenue.alabama.gov/wp-content/uploads/2021/10/07f40bk.pdf#page=8)) or “compute
  your deduction both ways” ([2020](https://www.revenue.alabama.gov/wp-content/uploads/2021/10/20f40bk.pdf#page=8), [2021](https://www.revenue.alabama.gov/wp-content/uploads/2022/06/21f40bk.pdf#page=8), [2022](https://www.revenue.alabama.gov/wp-content/uploads/2023/01/22f40bk.pdf#page=8), [2023](https://www.revenue.alabama.gov/wp-content/uploads/2024/01/23f40bk.pdf#page=8), [2024](https://www.revenue.alabama.gov/wp-content/uploads/2025/01/24f40bk.pdf#page=8), [2025](https://www.revenue.alabama.gov/wp-content/uploads/2026/01/25f40bk.pdf#page=8)).
* **Arkansas from 1977.** For 1977–86 the source is Act 124 of 1951, which
  gave the standard deduction “in lieu of itemizing deductions” (Tax
  Handbook, below). A federal commission's rates for 1977 ([table 86](https://www.library.unt.edu/gpo/acir/SFFF/SFFF-1979-1980.pdf))
  fit Arkansas items beside the federal zero bracket amount. We found no
  Arkansas form of these years. From 1987 [Act 382 of 1987](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1987/Public/382.pdf)
  makes net income “adjusted gross income of a taxpayer less the
  deductions allowed by this Act” (§6). Sections 14–16, 22 and 28 allow
  medical costs, interest, taxes, gifts and other items from 1987 (§33)
  and don't ask what the federal return took. [Act 95 of 1991 §4](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1991/Public/95.pdf)
  limits them as IRC §68 does, and [Act 785 of 1993 §6](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1993/Public/785.pdf)
  closes the low income tables “if the taxpayer itemizes deductions.”
  The legislature's [2024 Tax Handbook, p. 43 (page 50 of the PDF)](https://webftp.blr.arkansas.gov/Home/FTPDocument?path=BLR+Publications%2FFiscal+Service+Division%2FA.++Tax+Information+-+Annual+Revenue+Reports+++AND++Tax+Handbook-Summary+of+Taxes%2F2024+Tax+Handbook.pdf#page=50)
  says Act 124 of 1951 gave the standard deduction “in lieu of itemizing
  deductions”: 10% of income up to $1,000, or $500 on a married
  individual's separate return. For 1987–97 TAXSIM works out the standard
  deduction, items of any amount and the low income table, and takes the
  lowest tax, whatever the federal return took. A couple with pensions over
  $6,000 keeps an older calculation if both spouses or neither are 55 or
  older, because the input doesn't say who gets the pension. A couple may take two
  columns, with up to $500 of standard deduction in each. As from 1998, each
  spouse is taxed on their own wages and business income, and a pension goes
  to the spouse who is 55 or older, or half to each if both or neither are.
  The 6% ceiling of
  [Act 882 of 1991](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1991/Public/882.pdf)
  covers a long-term gain less a short-term loss, on every choice. From 1998 [Act 328 of 1997 §1, p. 2](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1997/Public/328.pdf#page=2)
  says “In lieu of itemizing deductions, each taxpayer may elect to use
  the standard deduction” ([§11, p. 11](https://arkleg.state.ar.us/Home/FTPDocument?path=/ACTS/1997/Public/328.pdf#page=11)).
  AR1000F instructions, p. 13, line 27, say to “enter the larger”
  ([2018](https://www.dfa.arkansas.gov/wp-content/uploads/AR1000FandAR1000NRInstructions_2018.pdf#page=13), [2019](https://www.dfa.arkansas.gov/wp-content/uploads/2019_AR1000F_and_AR1000NR_Instructions.pdf#page=13), [2020](https://www.dfa.arkansas.gov/wp-content/uploads/2020_AR1000F_and_AR1000NR_Instructions.pdf#page=13)).
  From 2021 couples in two columns take the kind of deduction that gives the
  lower tax for both together.
* **Mississippi from 1996.** [1997 Laws ch. 304 §§1, 4](https://billstatus.ls.state.ms.us/documents/1997/SB/2100-2199/SB2165SG.htm)
  and [2000 Laws ch. 473 §17, p. 38](https://billstatus.ls.state.ms.us/documents/2000/pdf/SB/2200-2299/SB2298SG.pdf#page=38) require that the filer
  be “eligible to elect” federal itemizing. The 1997 act underlines its
  new words. That clause isn't one of them, so it was already law in
  1996. No earlier text was found. Federal Schedule A, line 5e,
  limits deductible taxes ([2018 p. 1](https://www.irs.gov/pub/irs-prior/f1040sa--2018.pdf#page=1),
  [2019 p. 1](https://www.irs.gov/pub/irs-prior/f1040sa--2019.pdf#page=1)).
  [2020 Form 80-100, p. 15](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80100201.pdf#page=15)
  excludes state income tax and taxes taken in its place before the
  $10,000 limit ($5,000 filing separately). Form 80-108, Part I, tells
  federal standard filers to “use Federal Form 1040 Schedule A as a worksheet”
  ([2020 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108208.pdf#page=1), [2021 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108218.pdf#page=1), [2022 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108228.pdf#page=1), [2023 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108238.pdf#page=1), [2024 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108248.pdf#page=1), [2025 p. 1](https://www.dor.ms.gov/sites/default/files/tax-forms/individual/80108258%201.pdf#page=1)).
* **Oregon from 1978.** [1977 ORS 316.068, p. 9](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1977-Chapter-316.pdf#page=9) tied
  the deduction to the federal choice (“has not elected to itemize
  his deductions on his federal return”). [1979 ORS 316.068(1), pp. 12–13](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1979-Chapter-316.pdf#page=12)
  gives the larger deduction below the federal zero bracket. The note on
  p. 283 dates the change to 1978 (ch. 9 §4). ORS 316.695(1)(c) continues the larger deduction,
  excluding Oregon income tax ([1983 p. 40](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1983-Chapter-316.pdf#page=40), [1987 p. 57](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1987-Chapter-316.pdf#page=57),
  [1993 p. 51](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1993-Chapter-316.pdf#page=51), [1999 p. 65](https://www.oregonlegislature.gov/bills_laws/archive/1999ors316.pdf#page=65), [2017 p. 55](https://www.oregonlegislature.gov/bills_laws/archive/2017ors316.pdf#page=55)).
  See OR-40 instructions, “whichever is larger”
  ([2020 p. 14](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2020.pdf#page=14), [2021 p. 15](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2021.pdf#page=15), [2022 p. 15](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=15), [2023 p. 15](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=15), [2024 p. 16](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=16), [2025 p. 16](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=16)).
* **Wisconsin from 1977.** Section 71.05(3)(a) says federal standard
  filers “may elect to take itemized deductions”
  ([1977 p. 29](https://docs.legis.wisconsin.gov/1977/statutes/statutes/71.pdf#page=29), [1983 p. 37](https://docs.legis.wisconsin.gov/1983/statutes/statutes/71.pdf#page=37)).
  [1985 Act 29, pp. 270 and 508](https://docs.legis.wisconsin.gov/1985/related/acts/29.pdf#page=270) repealed that provision
  [from 1986](https://docs.legis.wisconsin.gov/1985/related/acts/29.pdf#page=508).
  [1985 §71.09(6r), p. 34](https://docs.legis.wisconsin.gov/1985/statutes/statutes/71.pdf#page=34), then
  [1987 §71.07(5), p. 21](https://docs.legis.wisconsin.gov/1987/statutes/statutes/71.pdf#page=21), allows a 5% credit on eligible
  expenses above the Wisconsin standard deduction. Form 1 instructions
  say to “use the amounts which would be deductible”
  ([2020 p. 15](https://www.revenue.wi.gov/TaxForms2020/2020-Form1-Inst.pdf#page=17), [2021 p. 15](https://www.revenue.wi.gov/TaxForms2021/2021-Form1-Inst.pdf#page=16), [2022 p. 16](https://www.revenue.wi.gov/TaxForms2022/2022-Form1-Inst.pdf#page=16), [2023 p. 16](https://www.revenue.wi.gov/TaxForms2023/2023-Form1-Inst.pdf#page=17), [2024 p. 16](https://www.revenue.wi.gov/TaxForms2024/2024-Form1-Inst.pdf#page=16), [2025 p. 16](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-Inst.pdf#page=16)).

The 2008–09 elections in Alabama, Arkansas, Oregon and Wisconsin already
retained expenses. Earlier years outside the ranges above are unchanged.

## Cash gifts in 2020

Federal [Form 1040 line 10b](https://www.irs.gov/pub/irs-prior/f1040--2020.pdf#page=1)
reduces AGI by up to $300 ([instructions, p. 30](https://www.irs.gov/pub/irs-prior/i1040gi--2020.pdf#page=30),
“$150 if married filing separately”). Alabama and Mississippi reverse
that reduction and Arkansas computes its own income. [Oregon OR-40, p. 4](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2020.pdf#page=4) and
[Wisconsin Form 1, p. 15](https://www.revenue.wi.gov/TaxForms2020/2020-Form1-Inst.pdf#page=17) exclude the amount taken on
line 10b. Wisconsin says “you may not use that amount” for the credit.
For a $500 gift and $5,000 mortgage, this leaves $5,200 in eligible
expenses in Oregon and Wisconsin. On the separate Oregon return in
case 12 the federal amount is $150.
