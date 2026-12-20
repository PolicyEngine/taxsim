# Delaware

Seven cases still need the additional age exclusion in
[issue #202](https://github.com/PolicyEngine/taxsim/issues/202).
Compare state AGI (`v32`) against the expected CSVs.

[PIT-RES line 11](https://revenuefiles.delaware.gov/2024/PIT_2024_Forms/PIT_Instructions/PIT-RES_TY24_2024-01_Instructions.pdf#page=7)
and [30 Del. C. §1106(b)(2)](https://delcode.delaware.gov/title30/c011/sc02/#1106)
allow $2,000 at age 60 or older when earned income is less than $2,500
and line 10 does not exceed $10,000. Double the thresholds and exclusion
for a qualifying couple.

* In `de-retirement-income` 4, 5 and 7, subtract $2,000 from $0, $2,499
  and $10,000. In 10, subtract $4,000 from $4,999.
* In `dependent-filer-divisor` 3, $0 less $2,000 leaves −$2,000.
* In `de-age-earnings` 1 and 4, earnings fall one cent below the
  respective limits. Apply the age exclusion after the adjustment
  for self-employment tax.

[The #286 audit](../../../doc/de-table-pension-286.md) covers the
cases promoted to the active suite, including the continuous-rate
controls for the business loss.
