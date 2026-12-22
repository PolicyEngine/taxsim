# Vermont renter rebate in 2020

[32 V.S.A. § 6066(b) as in force for 2020](https://legislature.vermont.gov/Documents/2020/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=4)
limits the rebate to households whose income “does not exceed $47,000.00.”
Both modes test eligibility before rounding. Option 88 rounds to the nearest
dollar only to choose the rate. Default mode interpolates the middle band
and applies 5% starting at $25,000.

In [the first case](../tests/cases/vt-rebate-limit.csv), wages of $15,420
and pension income of $32,759.63 total $48,179.63. Subtracting $1,179.63
in [employee payroll taxes](https://legislature.vermont.gov/Documents/2010/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=17)
leaves exactly $47,000 in household income.
The rebate is 21% of $26,000 less 5% of $47,000, or $3,110 before the
[$3,000 cap](https://legislature.vermont.gov/Documents/2020/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=10).
One cent more income eliminates the rebate. Act 160 § 9 makes the replacement
credit effective for tax years starting in 2021.
