# Rhode Island

## First bracket of the 2025 rate schedule

`ri-retirement-rate` compares a joint pension return with a wage-only
control. Assume neither spouse has reached full retirement age.
[2025 RI-1040 instructions, I-4 and I-9](https://tax.ri.gov/sites/g/files/xkgbur541/files/2025-12/2025%201040R%20Instructions%20122025.pdf#page=9)
limit the pension modification to qualifying recipients. Both returns
have $124,001 of income. Subtract the $21,800 standard deduction and
two $5,100 exemptions to get $92,001.

The [2025 rate schedule](https://tax.ri.gov/sites/g/files/xkgbur541/files/2026-01/2025%20Tax%20Rate%20and%20Worksheets.pdf#page=1)
gives “$79,900” as the top of the 3.75% bracket and a subtraction
amount of $799 at 4.75%. At simulator precision the scheduled tax is
$92,001 × 4.75% − $799 = $3,571.05. The CSV uses the continuous
schedule, before any filed-return table rounding.

In `src/40ri.for:574–575,582,653`, the factor 1.4532 scales $55,000
to $79,926. This gives $3,570.79 on both rows. The pension exclusion
previously reduced the first row's tax to zero, masking the discrepancy.

ISSUE: to be filed (ri-2025-rate-threshold)
