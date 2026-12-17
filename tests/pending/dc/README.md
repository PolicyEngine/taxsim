# D.C. deduction elections pending #254

Only the filled fields are expectations. Combined tax is fiitax plus
siitax. The shared deduction trials in #254 must keep the selected
deduction separate from expenses used in the other trial.

* On row 1, [2017 Form 1040, line 40](https://www.irs.gov/pub/irs-prior/f1040--2017.pdf#page=2)
  says “Itemized deductions (from Schedule A) or your standard deduction”.
  The [Schedule A worksheet, line 10](https://www.irs.gov/pub/irs-prior/i1040sca--2017.pdf#page=14)
  reduces “Total itemized deductions”. Taking the $6,350 standard
  deduction leaves no phaseout to report in v16.
* On rows 2–4, [2025 D-40, line 17](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/2025_D40_Book_082026_v1.pdf#page=20)
  says “You must take the same type of deduction on your DC return as
  you took on your federal return.” With the standard deductions,
  [federal tax](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=80)
  is 32% of $209,250 less $22,937. D.C. charges $3,500 plus 8.5% of
  $150,000. The automatic and forced standard pairs therefore both cost
  $60,273. Forced itemization costs $60,980. Option 49 masks the federal
  input in slot 4 and should leave the trial selection intact.
