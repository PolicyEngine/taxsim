# Pre-1987 business income

The expected files list the fields to check when integrating the named
branches. (The Delaware `#143` cases were promoted to `tests/cases/` and
`tests/expected/` once `#143` merged to `main`.)

* **Professional fees, #256 (`fix/max-tax-preferences`).** With no
  preferences, [1977](https://www.irs.gov/pub/irs-prior/f4726--1977.pdf)
  and [1978](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf) Forms 4726,
  lines 4–14, use taxable income including the zero bracket. All earnings
  are from services. In row 5, $13,290 + 50% × ($43,200 + $1,000 − $750
  − $40,200) = $14,915. Subtracting the zero bracket again costs $1,100.
* **Elderly credit, #241 (`fix/elderly-credit-age`).** Neither 40-year-old
  qualifies under [1985 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1985.pdf).
  Both lack qualifying disability income. On $10,000 from fees alone or
  wages and fees, [Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=43)
  gives $870 + 16% × ($8,960 − $8,850) = $887.60.
* **Dependent care, #228 (`fix/law79-child-care-credit`).** With option
  88, [1984 Form 2441, lines 5–7](https://www.irs.gov/pub/irs-prior/f2441--1984.pdf)
  sets the rate at 22% for AGI over $24,000 through $26,000. The loss
  leaves $25,000. Applying that step to $2,400 gives $528. Interpolation
  gives $516 and happens to give $528 if the loss is deducted twice.

## Additional range checks

* **Maximum tax, #256.** Vary the fees in row 5 from $1 to $1,000
  by $1. Each additional dollar adds $0.50 to $14,415. For a filer
  aged 70, subtract $375 for the second exemption. The
  [1978 form](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf)
  has the same thresholds as 1977.
* **Care, #228.** Vary the 1984 loss from $0 to $1,000 by $1.
  All 1,001 AGIs are over $24,000 and at most $26,000. The exact
  credit stays $528 throughout. A zero loss still needs the rate
  step, even though correcting the business input has no effect.

The following related profiles are pending under the same rules.
All unspecified amounts are zero. Use detailed output.

* **#241.** For 1977–86, test $9,000 wages and $1,000 fees at age 35
  for single, joint (spouse 35) and separate filers. Also test the
  single filer with $6,200 wages, a $1,000 professional loss and a
  five-year-old. With no public retirement or disability income,
  Schedule R is zero. Federal tax is regular tax less the allowed
  general and earned income credits. See [1977 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1977.pdf),
  [P.L. 98-21 §122](https://www.govinfo.gov/content/pkg/STATUTE-97/pdf/STATUTE-97-Pg65.pdf#page=20)
  and [1986 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1986.pdf).
* **#228.** Repeat the care row at ages 35 and 70 in each year from
  [1982](https://www.irs.gov/pub/irs-prior/f2441--1982.pdf) through
  [1986](https://www.irs.gov/pub/irs-prior/f2441--1986.pdf). The exact
  $25,000 step gives $528. Without option 88, the continuous mode
  on the care branch gives $540.
