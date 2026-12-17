# Utah

## Itemized deductions (active cases)

TC-40 subtracts state income tax from federal itemized deductions (#289). The [2008 statute, lines
2916–24](https://le.utah.gov/~2008/bills/hbillenr/HB0359.pdf#page=105)
excludes “any amount of state or local income taxes the claimant deducts”.
[2017 TC-40, line 15](https://files.tax.utah.gov/tax/forms/2017/tc-40.pdf#page=1)
says “Subtract line 14 from line 13”. [2018 TC-40, line 14](https://files.tax.utah.gov/tax/forms/2018/tc-40.pdf#page=1)
specifies “State income tax deducted on federal Schedule A, line 5a (if any)”.

* In `ut-dependent-credit` IDs 3 and 4, $8,000 of wages is below the
  single threshold. Subtract 6% of mortgage interest alone from $400.
  The 2008 return owes $40 and the 2017 return owes $10.
* In `ut-itemized-credit` IDs 9 and 10, 6% of $500 is $30. In 2017 the
  phase-out is 1.3% × ($18,000 − $13,978) = $52.286. This exhausts
  the credit, leaving $900 with or without option 88. The two 2018
  controls are active in `ut-itemized-credit` (IDs 7 and 8).
  A zero phase-out threshold previously hid the extra Schedule A credit.

## Projected returns with a business loss

The pending `ut-dependent-loss` cases check federal AGI with option 79
set to 1 (#353, PR #384). [Schedule 1 line 5](https://www.irs.gov/pub/irs-prior/f1040s1--2025.pdf)
includes “Rental real estate, royalties, partnerships, S corporations, trusts, etc.”
The $3,000 partnership loss is within the [$313,000 single limit](https://www.irs.gov/pub/irs-prior/f461--2025.pdf).
Federal AGI should remain $17,000 regardless of Utah's tax calculation.
