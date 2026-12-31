# Maryland and Wisconsin resident returns, 2021–25

This is an unweighted synthetic check of state income tax at
`d0a677e42671ce24b071de5f6e52bf3c9f7a076d`. Each state and year has
80 returns. The seed is 20270116. The frequencies in draw.py are sampling
choices. They cannot estimate the prevalence of errors among taxpayers.

## Reproduce

Run from the checkout root with Python 3.10 or newer and gfortran.
The forms commit must be available locally. The fetch is unnecessary
if `git cat-file -e 04ecfa7927a16d8c7933039122abfa3b685c6cde` succeeds.

```sh
git fetch --depth 1 origin data/forms-text-2021-2025
tools/build.sh
python3 -B sample2125mdwi/verify.py
```

The verifier checks the seeded draw, table coverage, five hand calculations
and byte-for-byte reproduction of both CSVs. To check other returns, keep
the same header and use unique integer IDs. For example, run
`python3 -B sample2125mdwi/check.py < sample2125mdwi/returns.csv`.
The calculator runs one TAXSIM batch. Its output includes only rows where
the absolute difference exceeds $5. A positive difference means TAXSIM
charges more. The calculation is `siitax + srebate - form`. A negative
form amount represents refundable credits in excess of tax.

## Scope

Use full-year residents with the income sources in the header, no carryovers,
no disability, no outside support or other household income, and no special
occupations. The children qualify as dependents. Age 0.5 denotes a newborn.
Separate filers live together and the other spouse has no additional income.
All rent includes heat. Housing costs cover a full year. Pensions qualify for
the ordinary retirement exclusions. Maryland excludes county tax here.

The comparison uses federal AGI, taxable Social Security, itemization,
dependent care credit and earned income credit from the same output row
(`v10`, `v12`, `v17`, `v24`, `v25`). The federal itemized total does
not identify the Schedule A line 5a election. The calculator reconstructs
the Maryland sales tax estimate, gives property tax priority within the
federal cap and tests the election when the cap binds. It assigns Maryland
pensions and benefits to the sole eligible spouse or splits them equally
between two eligible spouses. Investment income and expenses are shared.
With no separate spouse unemployment column the unemployment amount is
shared too. These assumptions matter when interpreting individual gaps.

Wisconsin's standard deduction and tax bands come from the annual Form 1
instruction texts. The calculation uses the printed Schedule H band widths
and checks selected amounts against Tables A and B. The calculator covers
the sampled facts only. For example, it does not calculate prior-year
eligibility for payments, special pension categories or additional Maryland
tax above $350,000 of federal AGI.

## Rows outside $5

| IDs | Form calculation | Related draft |
| --- | --- | --- |
| 43, 57, 69 | Maryland 502 line 17b excludes only income tax. Sales tax stays in line 17. | #1684 |
| 44, 66 | Separate federal Schedule A line 5e caps the combined taxes at $5,000. Line 17b removes only the income tax left in that amount. | |
| 77, 227, 509 | Maryland worksheet 13A uses each spouse's pension and Social Security separately. | #1570 |
| 474, 752, 761 | Wisconsin Schedule H lines 17–19 use both printed tables. | #1632 |

The form totals and differences are in differences.csv. Join to returns.csv
on taxsimid for all input fields.
