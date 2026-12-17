# Federal status zero

Run each case alone. The expected files use TAXSIM's continuous single
rate schedules. Status zero suppresses the reported wage rate on row 10.
Option 49 clears status only during the federal calculation on row 2.
Main reads outside the threshold arrays, so its observed amounts can
vary by build.

| Row | Output | Main (1c9c611) | #341 | Expected |
| --- | --- | ---: | ---: | ---: |
| 10 | Taxable unemployment | $2,125 | $0 | $0 |
| 10 | Regular tax | $629 | $254 | $254 |
| 10 | Federal income tax | $254 | $0 | $254 |
| 2 | Federal income tax | $855.50 | $1,120.50 | $1,233 |
| 2 | Marginal rate | 26.50% | 39.75% | 28.50% |
| 20 | Taxable unemployment | $0 | $1,000 | $0 |
| 20 | AGI | $10,000 | $11,000 | $8,000 |
| 20 | Regular tax | $1,043 | $1,233 | $693 |
| 20 | Federal income tax | $855.50 | $1,120.50 | $693 |
| 22 | Taxable unemployment | $0 | $750 | $500 |
| 22 | AGI | $12,500 | $13,250 | $12,500 |
| 22 | Federal income tax | $1,539 | $1,704 | $1,539 |

## Rows 10 and 2 await #241

The [1980](https://www.irs.gov/pub/irs-prior/f1040sr--1980.pdf#page=1)
and [1982](https://www.irs.gov/pub/irs-prior/f1040sr--1982.pdf#page=1)
Schedules R and RP cover a single filer “65 or over” or “under 65 and
had income from a public retirement system”. Both filers are 40 with
no such income.

* **10.** $5,025 + $2,125 is below the
  [1980 unemployment base of $20,000](https://www.irs.gov/pub/irs-prior/i1040--1980.pdf#page=10).
  [Tax Table A](https://www.irs.gov/pub/irs-prior/i1040--1980.pdf#page=32)
  gives $254 with one exemption. On main the extra $375 of regular tax
  exactly offsets a spurious $375 credit. Excluding the benefits leaves
  the credit to wipe out the $254.
* **2.** The [1982 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1982.pdf#page=10)
  includes half the excess over $12,000, or $1,000.
  [Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1982.pdf#page=40)
  gives $948 + 19% × ($10,000 − $8,500) = $1,233 after one exemption.
  Each wage dollar raises AGI by $1.50, so the rate is 1.5 × 19%.
  The ineligible $112.50 credit phases out at 7.5% of additional AGI,
  pushing the wage rate to 1.5 × (19% + 7.5%).

## Rows 20 and 22 await #239

[1982 Form 1040](https://www.irs.gov/pub/irs-prior/f1040--1982.pdf#page=1)
lists “Business income or (loss)” once on line 12. Line 22 says “Add
amounts in column for lines 7 through 21”. The [line 20 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1982.pdf#page=10)
says “Single—enter $12,000 on line 8 below.”

* **20.** $6,000 + $2,000 + $4,000 equals the base. Counting profit
  twice creates a $2,000 excess. Counting it once leaves AGI of $8,000
  and regular tax of $608 + 17% × $500 = $693. Net tax also needs
  #241 to remove the $337.50 credit at that AGI.
* **22.** $11,500 + $500 + $1,000 exceeds the base by $1,000.
  Main's duplicate $500 of profit offsets $500 of omitted taxable
  benefits. Counting each once gives AGI of $12,500 and tax of
  $1,385 + 22% × $700 = $1,539.
