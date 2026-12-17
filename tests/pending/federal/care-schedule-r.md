# Care credit and Schedule R · #241

All three taxpayers are 35, with wages only. The ordinary CSV path
in `src/law79.for` (main lines 609–626) grants the full elderly credit
without checking age. PR #241 (`fix/elderly-credit-age`) supplies that
test. The [1984 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1984.pdf)
requires an under-65 filer to have “retired on permanent and total
disability” and “received taxable disability income”. The
[1982 Schedules R and RP](https://www.irs.gov/pub/irs-prior/f1040sr--1982.pdf)
cover a younger filer who “had income from a public retirement system”.
None qualify.

Expected amounts use TAXSIM’s continuous schedules. Apply
[Form 2441](https://www.irs.gov/pub/irs-prior/f2441--1984.pdf) to the
expense limit, starting at 30% and reducing by one point per $2,000
over $10,000 under [Pub. L. 97-34 §124](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=26).
The default model interpolates within each step.

* ID 1 has [1984 Schedule Z](https://www.irs.gov/pub/irs-prior/i1040--1984.pdf#page=42)
  tax of $1,318 + 18% × $1,200. Subtract 27% of $4,800.
* ID 2 has $1,962.832 less 26.32792% of $1,168.80. Main understates
  care by $11.688, exactly offsetting the erroneous age credit.
  The [printed table](https://www.irs.gov/pub/irs-prior/i1040--1984.pdf#page=38)
  also gives $1,655.11 after subtracting 26% of $1,168.80 from $1,959.
* ID 3 has [1982 Schedule Z](https://www.irs.gov/pub/irs-prior/i1040--1982.pdf#page=40)
  tax of $898 + 20% × $1,300. Subtract 29% of $2,400.

## Exposed

The sweep compares continuous federal tax with the same deduction
election and no Schedule R credit. It counts returns where correcting
care widened the absolute error. The second row above is a separate
exact cancellation outside the grid.

| Second error | Returns | Previously exact | Largest tax change |
|---|---:|---:|---:|
| #241, sweep | 2,173 | 0 | $48.00 |
| #241, additional reproduction (ID 2) | 1 | 1 | $11.69 |
