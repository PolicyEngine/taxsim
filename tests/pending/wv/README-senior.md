# West Virginia joint returns with one senior

[2021 Schedule M](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=20)
requires division by ownership on line 45. “ONLY THE INCOME OF THE
SPOUSE WHO MEETS THE ELIGIBILITY REQUIREMENTS QUALIFIES FOR THE
MODIFICATION.” [2021 Schedule I](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=34)
gives $945 on $26,000, or $900 plus 4.5% of $1,000.

## Primary unemployment

ISSUE: #518

`wv-senior-primary-ui` deliberately omits `sui`. The primary received
all benefits. [2021 federal Schedule 1, lines 3 and 7](https://www.irs.gov/pub/irs-prior/f1040s1--2021.pdf#page=1)
give $16,000 less an $8,000 business loss for ID 1 and $8,000
unemployment alone for ID 2. Both leave $38,000 − $8,000 − $4,000
taxable. At `src/begin.for:114` the split flag depends on the `sui`
header (which #334 also relies on in `tests/cases/ky-primary-ui.csv`).
Without `sui`, `src/splitagi.for:18–26` gives half the benefits to the
younger spouse, leaving the senior $0 and $4,000 respectively.
