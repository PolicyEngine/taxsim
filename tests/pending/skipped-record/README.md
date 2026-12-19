# Federal status zero

The four earlier pending rows (`10`, `2`, `20`, `22`) now pass after
#239 and #241 landed and have been promoted to
`tests/cases/skipped-record-rev341.csv`.

## Rows 86 and 87 await #528

`src/law79.for` and `src/tax84.for` scale 1984 Schedule X brackets by
`1.04` in 1985 (giving an `$18,928` breakpoint and `$2,846.48` base tax)
instead of the published `$10`-rounded
[1985 Schedule X, p. 43](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=43)
(`$18,940` breakpoint and `$2,848.50` base tax).

* **86.** `$18,935` taxable income lies inside the 23% bracket on 1985
  Schedule X, not the 26% bracket.
* **87.** `$20,976.54` taxable income gives `$3,378.00` on the
  [1985 Tax Table, p. 39](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=39).

Tracking issue: #528
