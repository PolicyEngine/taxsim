# Wisconsin cases that wait on a federal fix

`wi-eic-age-18-half.csv` has a joint couple with $60,000 of wages and one dependent aged 18½, in 2023–25. They earn more than the federal earned income credit allows with one qualifying child: $53,120 in [2023](https://www.irs.gov/pub/irs-prior/p596--2023.pdf#page=2), $56,004 in [2024](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=2) and $57,554 in [2025](https://www.irs.gov/pub/irs-prior/p596--2025.pdf#page=2). Both the federal and the Wisconsin credit should be zero.

TAXSIM pays a federal credit because it counts this dependent as a child for the credit's maximum but not for its rates (`eiccr` in `src/misc.for`). Wisconsin takes 4% of that credit. Wisconsin used to pay nothing only because it ignored dependents between 18 and 19, so two errors cancelled.

PR #275 makes the federal counts agree. Move this case to `tests/cases` once it lands.
