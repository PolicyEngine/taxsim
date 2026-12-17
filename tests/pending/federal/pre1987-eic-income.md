# Earned income credit income tests

* IDs 1–4 need signed net business income once in AGI and once in
  earnings. In `src/law79.for` lines 131 and 152–156, business income
  enters AGI twice and earnings omit it. IDs 5–6 treat `nonprop` as
  taxable alimony. Line 156 counts that in earnings despite the
  [1985 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1985.pdf)
  separating alimony from line 7 wages. In both cases net earnings are
  zero. The [1985 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=16)
  includes self-employment “even if a loss”. The
  [1986 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=16)
  says “If line 3 is zero or less, stop here”. Subtracting the phase-out
  directly from partial earnings previously hid these errors.
* ID 7 needs the [1978 Act §104(b)](https://www.govinfo.gov/content/pkg/STATUTE-92/pdf/STATUTE-92-Pg2763.pdf#page=10)
  ceiling for 1979–84. The credit “shall not exceed the excess” of
  $500 over the reduction. At $7,000 AGI this gives a $375 limit,
  leaving 10% of $1,500.05 intact. The expected CSV uses the continuous
  convention of the other 1984 tests, with $150.005 displayed as $150.00.
