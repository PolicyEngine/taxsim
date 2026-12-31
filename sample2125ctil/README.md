# Connecticut and Illinois resident returns, 2021–25

Run from the repository root with Python 3 and the standard library.

    tools/build.sh
    python3 -B sample2125ctil/returns.py | cmp - sample2125ctil/returns.csv
    python3 -B sample2125ctil/compare.py < sample2125ctil/returns.csv | diff -u sample2125ctil/differences.csv -

Use the same header and input conventions for another draw. The comparison
prints rows exceeding $5 in either comparison. Import compare(data) with
the input CSV string for all rows. Each row uses federal v10, v12 and v25
from the same TAXSIM run. State results enter only at comparison time.

Seed 20270101 gives 80 households per state and year. Income frequencies
are illustrative, with age-dependent retirement and housing assumptions.
The sample has no population weights. Children are qualifying dependents,
the youngest first. Assume full-year residency, eligible home taxes,
ordinary qualified pensions, no special military or teacher income,
no other state adjustments or preference income, and no separate filer
claiming EIC. The Illinois age waiver needs a separate federal calculation
for some childless filers. The calculator flags potential cases.

## Reading differences.csv

The form column uses whole dollars. The difference is siitax less the
form result. The estimate column uses the current household as a proxy
for 2021 eligibility for separate payments. The srebate column comes
from TAXSIM. Adjusted equals difference plus srebate.

Only 2022 has gaps over $5, with 22 Connecticut and 79 Illinois rows.
All 101 estimated payments match srebate. The largest absolute adjusted
gap among all 800 is $1.22. The raw agreement count is 59 of 160 in
2022 and 160 of 160 each other year. No form amounts changed on review.

## Sources and limits

Use git show with commit b7bc33d34f71515604d7526d4bf89cab8ceff85c
on data/forms-text-2021-2025. The CT and IL year folders hold the
resident 1040 instructions. See check.py for line references. Connecticut
uses the Tax Calculation Schedule throughout. CT/2021/2022-R-0110.txt
pp. 1–2 explains the separate child rebate. For Illinois see
doc/state-rebates-237.md and doc/salt-rebates.md for the separate
payments and property percentage. The supplied IL texts lack Schedule
ICR and the 2022–25 EIC schedules. The EIC percentages for those years
are assumptions. Not checked against the source:
https://tax.illinois.gov/content/dam/soi/en/web/tax/forms/incometax/documents/2025/individual/il-1040-schedule-il-e-eic.pdf
(2025 EITC share of 20%).
