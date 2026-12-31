# California and New York resident returns, 2021–2025

The comparison uses d0a677e42671ce24b071de5f6e52bf3c9f7a076d.
Run from the repository root with Python 3.11 or newer and gfortran.
The forms are read directly from the pinned Git object. Leave that
branch unmerged.

```sh
git fetch --depth 1 origin data/forms-text-2021-2025
tools/build.sh
python3 -B sample2125cany/verify.py
python3 sample2125cany/compare.py sample2125cany/returns.csv
```

The last command prints CSV. Substitute another input with the same
columns to check similar households. Use a unique integer taxsimid,
whole dollars, age 0.5 for newborns, and up to four dependent children.
The program calls TAXSIM once. The federal inputs are v10, v12, v24,
v25 and v28. State itemization is rebuilt from property tax, mortgage
interest and cash gifts because v17 alone cannot separate these.

## Reading the files

* sample.py prints returns.csv with seed 20270115. The frequencies are
  illustrative. No population weights or survey records are used.
* first.csv records all 80 initial discrepancies over $5. Join on id
  to recover the initial difference as adjusted minus initial_form.
  The review column identifies the main reason for each discrepancy.
* differences.csv contains all 800 final calculations. Gross is state
  tax before credits. Exemption_or_household is the California exemption
  credit or New York household credit used. Housing is the California
  renter credit before the tax limit or New York IT-214. Child is the
  California young child or Empire State child credit. Form includes
  the applicable nonrefundable credit limits. Adjusted equals siitax
  plus srebate. Positive delta means TAXSIM charges more.

## Result

| Year | Within $5 initially | Within $5 after review |
| --- | ---: | ---: |
| 2021 | 142 | 160 |
| 2022 | 142 | 159 |
| 2023 | 141 | 160 |
| 2024 | 151 | 160 |
| 2025 | 144 | 159 |

Two differences exceed $5. Both come from the $200 steps in IT-216-I
page 7, line 13. The archived [2022](https://taxsim.nber.org/historical_state_tax_forms/NY/2022/it216i_2022.pdf#page=7)
and [2025](https://taxsim.nber.org/historical_state_tax_forms/NY/2025/it216i.pdf#page=7)
tables give a single factor throughout each interval. In src/33ny.for
nytax22 uses pnycdc at lines 1155–1183. Lines 1532–1561 interpolate.

* 254 has $61,327 of NY income. IT-216 lines 5–14 give $6,000 ×
  20% × 0.922 = $1,106.40, rounded to $1,106. IT-201 tax is
  $1,950 − $330 − $1,106 = $514. TAXSIM gives $525.18.
* 791 has $53,848 of NY income. $7,500 × 20% × 0.925 = $1,387.50,
  rounded to $1,388. Tax is $1,580 − $2,330 − $938 − $1,388 =
  −$3,076. TAXSIM gives −$3,085.93 after restoring the $400 rebate.

## Scope

Assume full-year residents outside New York City and Yonkers, eligible
children and care, private pensions allocated to qualifying spouses up
to their individual exclusions, and homeowners satisfying IT-214's
property value test. No STAR eligibility or IT-229 relief is assumed.
Withholding, ownership, prior returns and eligibility cannot be inferred
from these columns. The rows are independent across years.

The calculator covers the sample's income range and facts. It omits
AMT, special deductions, carryovers and uncommon credit alternatives.
Some comparisons use estimates. The 2022 and 2025 California rate
schedules are indexed from adjacent years. The 2023 and 2025 CalEITC
tables are scaled from 2024. The 2022 CalEITC parameters, some California
thresholds, FTB 3506 rules and missing IT-196 limits use repository
material as marked in compare.py. New York ordinary tax tables after
2021 use schedule bases and band midpoints. These checks cannot
independently establish every dollar of liability.

Not checked against the source: [2022 California booklet](https://www.ftb.ca.gov/forms/2022/2022-540-booklet.html)
and [2025 California booklet](https://www.ftb.ca.gov/forms/2025/2025-540-booklet.html)
for rate schedules, renter limits and exemption thresholds.
