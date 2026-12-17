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
