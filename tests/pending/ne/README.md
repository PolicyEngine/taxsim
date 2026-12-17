# Nebraska, 1977–82

- `ne-1977-federal`, `ne-1977-amt-credits` and `ne-1977-amt-ties` use snapshots from
  the scratch merge with [#256](https://github.com/PolicyEngine/taxsim/pull/256)
  at `f8cc88b`.
  Move the cases and expected results into the active suite when the
  federal maximum tax, gains and minimum tax changes land. Cases 16
  and 37 also appear as 31 and 37 in `ne-1977-1986`. Cases 300–302
  vary the allowable care credit against 1980 AMT. Nebraska uses
  the same tax before credits in all three cases. Cases 303–305
  keep the 1981 gains ceiling distinct on either side of a tie
  even though all three incomes print as $260,000.
- `ne-1977-business` checks only the affected fields until
  [#239](https://github.com/PolicyEngine/taxsim/issues/239) removes
  the duplicated business income. The expected values follow
  [1977 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1977.pdf)
  and [Nebraska LB30 §1](https://nebraskalegislature.gov/FloorDocs/85/PDF/Slip/LB30.pdf).
