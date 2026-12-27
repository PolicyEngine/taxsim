# Vermont renter rebate in 2020

[32 V.S.A. § 6066(b) as in force for 2020](https://legislature.vermont.gov/Documents/2020/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=4)
limits the rebate to households whose income “does not exceed $47,000.00.”

* **By default** TAXSIM tests the limit, and the start of the 5% band at
  $25,000, on income to the cent. Household income subtracts payroll tax
  [withheld](https://legislature.vermont.gov/Documents/2010/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=17),
  which is in whole cents. TAXSIM's payroll tax isn't rounded, so for this
  test it rounds each earner's Social Security and Medicare tax to the cent,
  as a W-2 shows them. That treats the year as one paycheck: rounding every
  paycheck can move the total by a few cents, and TAXSIM has no input for it.
  The 4.5% band is interpolated.
* **Option 88** rounds income to whole dollars first, as the 2019
  [Schedule HI-144 and Form PR-141](https://legislature.vermont.gov/Documents/2020/WorkGroups/Senate%20Finance/Bills/H.934/H.934~Jake%20Feldman~PR-141,%20HI-144%20Current%20Law~9-9-2020.pdf)
  do. The law was the same for 2020, whose forms we haven't read. So income
  of $47,000.49 still qualifies.

In [the first case](../tests/cases/vt-rebate-limit.csv), wages of $15,420
and pension income of $32,759.63 total $48,179.63. Subtracting $1,179.63
of payroll tax leaves exactly $47,000. The rebate is 21% of $26,000 less 5%
of $47,000, or $3,110 before the
[$3,000 cap](https://legislature.vermont.gov/Documents/2020/Docs/ACTS/ACT160/ACT160%20As%20Enacted.pdf#page=10).
Act 160 § 9 makes the replacement credit effective for tax years starting in
2021.
