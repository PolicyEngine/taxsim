# Second Connecticut and Illinois draw, 2021–25

## Design fixed before comparison

Seed 20270212. Draw 500 full-year residents in each state and year.
Shuffle quotas independently within cells, alternating the extra cases
for fractional quotas. Across 5,000 households use 333 separate returns,
500 below $15,000 in wages, 500 above $250,000, 625 with losses, 625
with multiple other income sources and 1,667 with large deductions.
These are overlapping groups. Large deductions mean mortgage interest
alone above the joint standard deduction plus gifts and home taxes.
This describes expenses, regardless of the eventual federal election.
No population weights or draws targeted to tax boundaries.

Use ages 18–90 and zero to six dependents in ascending age order.
Treat under-19s as qualifying children, older dependents as qualifying
relatives without a student or disability exception. Assume separate
filers lived apart and claim no EIC. Assume eligible home taxes, qualified
pensions, no exempt interest, special occupations or state adjustments.
Use option 88 at 1 and detail 2. As in the first sample, take rounded
federal AGI, taxable Social Security and EIC from v10, v12 and v25.
Count differences only when |siitax + srebate − form| exceeds $5.

## Findings

No new kind of state tax error surfaced. All 5,000 passed on the first
comparison and on review. There were no calculator corrections between
runs. The initial comparison already included the higher brackets,
six ages, losses and Illinois age expansion. Each cell below has 500
returns. The last two columns give the largest absolute adjusted gaps.

| Year | CT first | CT final | IL first | IL final | CT max | IL max |
|---|---:|---:|---:|---:|---:|---:|
| 2021 | 500 | 500 | 500 | 500 | $0.91 | $1.12 |
| 2022 | 500 | 500 | 500 | 500 | $0.94 | $0.97 |
| 2023 | 500 | 500 | 500 | 500 | $1.15 | $1.07 |
| 2024 | 500 | 500 | 500 | 500 | $1.01 | $1.35 |
| 2025 | 500 | 500 | 500 | 500 | $0.96 | $1.42 |

Only 2022 one-time payments produced raw gaps over $5.

| Known payment | Count | Largest payment | Largest absolute raw gap |
|---|---:|---:|---:|
| CT child rebate | 108 | $750 | $750.65 |
| IL income and property rebates combined | 455 | $700 | $700.34 |

The 5,000 distinct inputs exclude all 800 earlier households after
dropping IDs and padding missing ages with zero. There are 158 returns
with six dependents, 280 with newborns, 523 with ages 17–24, 416 with
dependents aged 60 or older and 42 with negative federal AGI.

## Form checks

* CT 38, single, 2021. At $630,143 the pension subtraction is zero.
  CT-1040 TCS lines 4–7 give $31,550 + 6.99% of $130,143, rounded
  to $40,647, plus $200 and $3,150. Both results are $43,997.
* IL 2544, single, 2023. Age 69 qualifies under IL-1040 What's New,
  expanded EITC. Lines 10–12 give ($12,068 − $2,425 − $1,000) ×
  4.95% = $428 rounded. Subtract $267 on $5,342 of property tax and
  $85 on the federal EIC table's $426 (no children, $12,050–12,099).
  The form gives $76 against $75.53. The age expansion yielded a
  credit on 13, 4 and 14 returns in 2023, 2024 and 2025 respectively.
* IL 4873, joint, 2025, the largest adjusted gap. Lines 10–12 give
  ($52,130 − 3 × $2,850) × 4.95% = $2,157 rounded. Property tax
  gives $103 on $2,055. The assumed 20% share of $868 gives $174,
  then 40% for the five-year-old gives $70. The form gives $1,810
  against $1,811.42. Whole-dollar rounding at several lines matters.

## What the inputs cannot establish

* Residency, identification, support, relationships, school or disability
  status, living arrangements and eligibility to claim each dependent.
* Pension type, qualifying home expenses and debt, tax payments on a
  particular residence, loss carryovers and special state adjustments.
* Actual prior-year facts and rebate applications. Adding back payments
  isolates the return calculation without testing entitlement.

## What the supplied texts lack

* Illinois Schedule ICR. The 5% property rate follows
  [the rebate notes](../doc/state-rebates-237.md) and the first draw.
* Illinois Schedule IL-E/EIC for 2022–25, including the expanded
  worksheet. Carry forward 2021 line 6's 18% for 2022 and assume 20%
  from 2023. Apply the federal zero-child table without its age test
  under the 2023 instructions. The IL instructions give the child
  percentages for 2024 and 2025.

This comparison shares federal inputs with TAXSIM. It cannot detect
errors common to those inputs and both state calculations.

## Reproduction

The starting point is sample2125ctil at 398a3fbe1933c37eca61a4a5d05ce339df9b8649.
Use the CT and IL resident instructions and US Form 1040 instructions
at 830015173fed10653ceb155c520e713f625122fd. The calculator cites
lines in check.py. Run from the repository root with Python 3 and
the federal tables available to git show.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 -B draw2ctil/returns.py | cmp - draw2ctil/returns.csv
    python3 -B draw2ctil/compare.py < draw2ctil/returns.csv | cmp - draw2ctil/differences.csv

The comparison checks output identities before matching. Its taxsim
column is siitax, difference is siitax less whole-dollar form tax,
and adjusted adds srebate. No adjusted gap exceeded $5, so the complete
differences.csv contains just its header. Import compare(data) from
compare.py for all rows, passing the input CSV as a string.
