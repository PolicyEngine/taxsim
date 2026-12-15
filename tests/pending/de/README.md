# Delaware

Expected CSVs identify the fields checked for each input ID. `v32` is
state AGI and `siitax` is final state tax. Use eligible pension income
and equal ownership of the investments on joint returns.

* [PIT-RES line 6](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=6)
  lists “Amount of pension” separately from capital gains.
  `de-retirement-income` 1 and 2 each have $19,000 AGI after the
  $1,000 loss. The loss cannot create a negative exclusion or consume
  the $4,000 pension subtraction. See also the
  [2025 worksheet](https://revenuefiles.delaware.gov/2025/PITForms_Instructions/Instructions/PIT-RES_Instructions_2025-01.pdf#page=7).
* [Line 11](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
  and [30 Del. C. §1106(b)(2)](https://delcode.delaware.gov/title30/c011/sc02/#1106)
  allow $2,000 at age 60 or older when earned income is less than
  $2,500 and line 10 does not exceed $10,000. Double the limits and
  exclusion for qualifying spouses. In `de-retirement-income` 4, 5,
  7 and 10, subtract $2,000 from $0, $2,499 and $10,000, and $4,000
  from $4,999. `dependent-filer-divisor` 3 also gives −$2,000.
  In `de-age-earnings` 1 and 4, earnings fall one cent below the
  respective limits. Subtract the exclusion after the SE adjustment.
* In `de-retirement-controls` 3, reverse the wages of active ID 2.
  [Line 13](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
  uses “the ratio of each spouse’s separate income to the total joint income”.
  With no specific allocation, the [joint tax](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/TY24_taxtable.pdf#page=2)
  of $1,166 less $440 of credits gives $726 in either order.
