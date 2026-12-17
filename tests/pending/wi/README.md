# Wisconsin homestead credit

The expected files list the columns to check after integrating each fix.
The current active tests cover the credit independently of federal AGI.

* [#269](https://github.com/PolicyEngine/taxsim/pull/269) preserves property tax in the standard deduction trial. The federal rate schedules then give the amounts in `wi-homestead-itemizing.csv`. See [1983 §71.09(7)](https://docs.legis.wisconsin.gov/1983/statutes/statutes/71.pdf#page=47), [1989–90 §71.54](https://docs.legis.wisconsin.gov/1989/statutes/statutes/71.pdf#page=65) and [2003 §§71.52, 71.54](https://docs.legis.wisconsin.gov/2003/statutes/statutes/71.pdf).
* [#239](https://github.com/PolicyEngine/taxsim/pull/239) counts a business amount once in federal AGI. In `wi-homestead-business.csv` the two credits already match [1983 §71.09(7)](https://docs.legis.wisconsin.gov/1983/statutes/statutes/71.pdf#page=47) and [1985 §71.09(7)](https://docs.legis.wisconsin.gov/1985/statutes/statutes/71.pdf#page=36). Check federal AGI and tax too. The second return has $6,000 before the [1985 Schedule D](https://www.irs.gov/pub/irs-prior/f1040sd--1985.pdf#page=2) loss.
