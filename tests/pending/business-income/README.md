# Pre-1987 business income

The expected files list the fields to check when integrating the named
branches. (The Delaware `#143`, elderly-credit `#241`, and dependent-care
`#228` cases were promoted to `tests/cases/` and `tests/expected/` once
those PRs landed.)

* **Professional fees, #256 (`fix/max-tax-preferences`).** With no
  preferences, [1977](https://www.irs.gov/pub/irs-prior/f4726--1977.pdf)
  and [1978](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf) Forms 4726,
  lines 4–14, use taxable income including the zero bracket. All earnings
  are from services. In row 5, $13,290 + 50% × ($43,200 + $1,000 − $750
  − $40,200) = $14,915. Subtracting the zero bracket again costs $1,100.

## Additional range checks

* **Maximum tax, #256.** Vary the fees in row 5 from $1 to $1,000
  by $1. Each additional dollar adds $0.50 to $14,415. For a filer
  aged 70, subtract $375 for the second exemption. The
  [1978 form](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf)
  has the same thresholds as 1977.
