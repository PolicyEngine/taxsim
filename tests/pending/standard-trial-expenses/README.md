# Federal standard election

Blank expected fields are unchecked. Combined tax is the sum of
`fiitax` and `siitax`. All rows use synthetic wages.

* **318 waits for #272 and the Arizona medical reconciliation.**
  [Arizona 2018 Schedule A](https://azdor.gov/sites/default/files/2023-05/FORMS_INDIVIDUAL_2018_140SchedA_i.pdf#page=1)
  allows state itemization even with a federal standard deduction.
  Add only the difference between medical expenses and the amount
  already included on the hypothetical federal Schedule A. The
  $9,000 increase is deductible once at
  [4.24%](https://azdor.gov/sites/default/files/2023-05/FORMS_INDIVIDUAL_2018_TaxTablesXY.pdf).
  The federal items remain below
  [$12,000](https://www.irs.gov/pub/irs-prior/f1040--2018.pdf#page=3).
* **9200 waits for #232.** The [2017 Schedule A worksheet, line 10](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14)
  limits only itemized deductions. The standard return has zero v16.
  The ordinary build agrees, but a checked build indexes the 2019–23
  D.C. property credit table with 2017 in `09dc.for`.
* **9201 waits for #232.** The [2025 D-40, line 17](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2025_D40_Book_082026_v1.pdf#page=20)
  requires the same type of deduction on both returns. Option 49
  targeting input 4 must leave both choices available. The automatic
  election should give $44,023 federal plus $16,250 District tax.
* **9203 waits for #232.** Under the same D-40 rule the compulsory
  itemized pair must use the District itemized deduction even if the
  standard pair would be cheaper. The total should be $60,980.

## Cases where a second error affects the result

`standard-trial-offsets.csv` retains each synthetic input where the
reference calculation agreed with main on income taxes and rates
and the new election exposed another error. Expected fields are the
two base income taxes and the signed rates on the specified increase.
The state and `mtr` identify the following groups.

* **Arizona, 47, 2013–23 (278 rows), #272 review.** The
  [2013 adjustment](https://azdor.gov/sites/default/files/2023-03/Forms-Individual-2013-140Booklet.pdf#page=31)
  and [2023 Schedule A](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140SchedAi.pdf)
  account for the “Medical expenses allowed to be taken as a federal
  itemized deduction”. The state gets the full cost once. The
  hypothetical federal total already includes some medical costs.
  Subtracting zero instead of that component counts it twice.
* **Hawaii, 47, 2021–23 (48 rows), #272.** N-11 Worksheet A-1
  allows the part that “exceeds 7.5% of your Hawaii adjusted gross
  income”. See [2021](https://files.hawaii.gov/tax/forms/2021/n11ins.pdf#page=15),
  [2022](https://files.hawaii.gov/tax/forms/2022/n11ins.pdf#page=15)
  and [2023](https://files.hawaii.gov/tax/forms/2023/n11ins.pdf#page=15).
  The forced standard zeroes the medical component that triggered
  Hawaii's adjustment of the old 10% federal floor.
* **Hawaii, 58, 2024–25 (48 rows).** [2024 N-11 p.15](https://files.hawaii.gov/tax/forms/2024/n11ins.pdf#page=15)
  and [2025 N-11](https://files.hawaii.gov/tax/forms/2025/n11ins.pdf)
  direct standard filers to “go to line 23 and enter your standard deduction”.
  The special [2021 cash allowance](https://files.hawaii.gov/tax/forms/2021/n11ins.pdf#page=20)
  was for gifts made in 2021. The later state routine still takes it.
  Reproduce with 25601.
* **Minnesota, 58, 2024 (8 rows), #149.** [Section 290.0122,
  subdivisions 3–5](https://www.revisor.mn.gov/statutes/2024/cite/290.0122)
  allows “state and local real and personal property taxes”, qualifying
  contributions and interest. State income tax must be excluded from
  the comparison. These items remain below the state standard.
* **North Carolina, 47, 2018 (8 rows).** [D-401 line 21c](https://www.ncdor.gov/documents/files/2018-d-401-individual-income-tax-instructions/open#page=19)
  says “Multiply Line 21b by 7.5% (0.075).” Line 21d allows costs
  above that amount. The state needs the pro forma medical amount even
  when the federal election clears the selected amount. Reproduce
  with 36907.
