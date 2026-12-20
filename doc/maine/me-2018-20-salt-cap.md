# Maine Schedule 2 and the federal SALT cap

For [#399](https://github.com/PolicyEngine/taxsim/issues/399),
[`metax77`](../../src/20me.for) now uses `meitem` for all 2018–20
itemizers. Dependents in those years and all itemizers in 2021–25
already used it.

Under [36 M.R.S. §5125(3)(A) and (A-1)](https://legislature.maine.gov/statutes/36/title36sec5125.html),
Schedule 2 line 2a removes federal Schedule A line 5e. Lines 3b and 3c
restore real estate and personal property taxes in full. With $10,000
on line 5e, Maine subtracts a net $4,000 for $6,000 of property tax
or adds a net $2,000 for $12,000 of property tax.

For federal years from 2018, [`law87`](../../src/law87.for) and
[`law24`](../../src/19la.for) store the combined taxes before the
cap in `c(217)` and the allowed amount in `c(215)`. Maine removes
`c(215)` from `c(24)` regardless of the income or sales tax election.
Even on the first pass, before `d(50)` and the sales tax election
in `c(208)` are populated, line 5e can include estimated sales tax.
Option 49 excludes omitted property lines from the addback. Option 79
shifts the Maine year while the federal year determines which taxes
are included in `c(215)`.

| Schedule 2 | Line 5 cap | Phaseout starts for single or separate / joint / head |
|---|---:|---:|
| [2018](https://www.maine.gov/REVENUE/forms/1040/2018/18_1040me_book_noncon.pdf#page=19) | $29,050 | $80,000 / $160,000 / $120,000 |
| [2019](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/19_1040me_2_dwnldff.pdf) | $29,550 | $81,450 / $162,950 / $122,200 |
| [2020](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_1040me_2_dwnldff.pdf) | $30,050 | $82,900 / $165,800 / $124,350 |
| [2021](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_2_dwnldff.pdf) | $30,400 | $83,850 / $167,700 / $125,750 |
| [2022](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/22_1040me_sched_2_ff.pdf) | $31,150 | $85,850 / $171,700 / $128,750 |
| [2023](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/23_1040me_sched_2_ff_0.pdf) | $33,200 | $91,500 / $183,050 / $137,300 |
| [2024](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/24_1040me_sched_2%20_ff.pdf) | $35,250 | $97,150 / $194,300 / $145,750 |
| [2025](https://www1.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/25_1040me_sch_2_fillable.pdf) | $36,300 | $100,000 / $200,050 / $150,000 |

Line 7 adds deductible medical and dental expenses after the cap.
The [line 17 worksheets](me-round-3.md#annual-worksheets) phase out
the larger of the standard and itemized deductions over $75,000 for
single or separate filers, $150,000 for joint filers and $112,500
for heads of household. `v35` reports itemization before this reduction.

In [cases 1–4](../../tests/cases/me-2018-20-salt-cap.csv), both returns
have $80,000 − $20,000 − $4,200 = $55,800 taxable and a 7.15% marginal
rate on wages. With option 88 set to 1, the [printed 2019 schedule](https://www.maine.gov/REVENUE/forms/1040/2019/RateSched_2019.pdf#page=1)
gives $3,282 + 7.15% × $4,100 = $3,575.15. The default continuous
schedule accumulates $3,282.175 in the lower brackets and gives $3,575.33.

Only [phaseout case 4](../../tests/cases/me-deduction-phaseout.csv)
changes among existing snapshots. The separate return has $25,000
of federal deductions including $5,000 of SALT and no property tax.
Its `v35` rises from $14,274.67 to $20,000. At $160,000 of income the
deduction has fully phased out above $156,450, leaving $155,800 taxable.
