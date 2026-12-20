# North Dakota ND-1 tax table · [#515](https://github.com/PolicyEngine/taxsim/issues/515)

[NDCC § 57-38-30.3(10)](https://ndlegis.gov/cencode/t57c38.pdf#page=37)
requires using the prescribed tables. [ND-1 line 20](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2023-iit/2023-individual-income-tax-booklet.pdf#page=16)
directs residents to the tax table. The [rate schedules](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/2025-individual-income-tax-booklet.pdf#page=29)
start at $100,000. Option 88, also set by option 30, applies the table
to state taxable income below that limit. Default mode keeps smooth rates.

[NDCC § 57-38-75](https://ndlegis.gov/cencode/t57c38.pdf#page=69)
permits rounding and specifies half-up. [Form ND-1](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/28702-form-nd-1-2025.pdf#page=2)
accepts cents on lines 18–20. Use the row containing the actual line 19
amount, including the lower bound and excluding the upper bound. Thus
$99,999.99 still uses the last row. Remove TAXSIM's synthetic dividend
once and allow only scaled floating-point error at the boundaries.
The reported bracket rate (`v41`) and the [marriage penalty credit
worksheet](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/2025-individual-income-tax-booklet.pdf#page=16)
lines 7, 9 and 10 use the schedules. The measured `srate` reflects changes
in actual tax, including steps.

## 2023–25

All four columns equal 1.95% of the positive excess of the $50 midpoint
over the year's zero-rate limit, rounded to whole dollars. The tables
combine or omit the earliest zero bands. All 14,716 printed cells below
$100,000 matched, including 184 exact half-dollar ties. The limits in
`br23` already reflect the annual indexing discussed in #212.

| ND-1 table | First $50 row | Printed cells | Last zero band for separate filers | [Separate test](../tests/cases/nd-separate-table.csv) IDs |
|---|---:|---:|---:|---:|
| [2023](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2023-iit/form-nd-1-tables-2023.pdf#page=1) | $36,950 | 5,048 | $37,350–37,399.99 | 1–48 |
| [2024](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-form-nd-1-tax-tables-and-rates.pdf#page=1) | $38,950 | 4,888 | $39,350–39,399.99 | 49–54 |
| [2025](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/2025-individual-income-tax-booklet.pdf#page=22) | $40,250 | 4,780 | $40,450–40,499.99 | 55–60 |

Odd IDs keep the continuous tax. The next even ID uses the $0 cell.
ID 103 and `nd-separate-schedule` 103 use option 30. At $65,400 the
[2024 separate column](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-form-nd-1-tax-tables-and-rates.pdf#page=4)
gives $508, versus $507.49 by schedule. In `dividend-nd-brackets` the
[2024](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-individual-income-tax-booklet.pdf#page=26)
and [2025](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2025-iit/2025-individual-income-tax-booklet.pdf#page=26)
joint cells rise from $0 to $1 for IDs 101–102, giving 2.38% on $42.
ID 103 and heads of household 104–105 remain in $0 cells.

## Earlier tables

The [2001](https://eformrs.com/Forms01/States01/ND/ND1.pdf#page=20),
[2009](https://taxsim.nber.org/historical_state_tax_forms/ND/2009/nd1instruct.pdf#page=22),
[2015](https://taxsim.nber.org/historical_state_tax_forms/ND/2015/Individual%20Income%20Tax%20Booklet%20-%20Instructions%20and%20Tax%20Tables%20only_2.pdf#page=22)
and [2022](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2022-iit/2022-individual-income-tax-booklet.pdf#page=22)
booklets illustrate the 2001–22 bands. The first three start at $0, $5
and $15. The $25 bands start at $25 and the $50 bands start at $3,000.
The first band always prints zero. Use the annual schedule's cent-rounded
base tax plus the marginal rate applied to the midpoint excess. Tables
print cents in 2001–02. [2003](https://eformrs.com/Forms03/States03/ND/ND1.pdf#page=4)
rounds to cents and then dollars. From 2004 round directly to dollars.
The archived 2003 PDF obscures 14 rows, so those use the same formula
as the other 2,048 rows.

The [regressions](../tests/cases/nd-tax-table.csv) include the five
exceptions found across 181,400 readable historical cells. Income below
is the inclusive lower bound of the $50 row.

| Booklet | Filing status | Income | Printed tax |
|---|---|---:|---:|
| [2002 p. 24](https://eformrs.com/Forms02/States02/ND/ND1.pdf#page=26) | Head | $58,300 | $1,604.57 |
| [2002 p. 25](https://eformrs.com/Forms02/States02/ND/ND1.pdf#page=27) | Head | $66,750 | $1,935.09 |
| [2005 p. 21](https://eformrs.com/Forms05/States05/ND/ND1.pdf#page=23) | Separate | $29,000 | $866 |
| [2014 p. 27](https://taxsim.nber.org/historical_state_tax_forms/ND/2014/nd1instruct.pdf#page=29) | Single | $59,850 | $971 |
| [2017 p. 26](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2017-iit/individual-income-tax-booklet-2.pdf#page=28) | Head | $50,750 | $558 |
