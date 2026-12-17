# New York

## Business losses (#353, PR #384)

[2024 Form 461 line 15](https://www.irs.gov/pub/irs-prior/f461--2024.pdf)
says “Enter $305,000 (or $610,000 if married filing jointly)”.
The losses in `ny-dependent-loss` are allowable on
[IT-201 line 6](https://www.tax.ny.gov/pdf/2024/inc/it201_2024_fill_in_2d.pdf#page=2).
Subtract $3,100 for a single dependent. On IDs 1 and 2,
[IT-201-I worksheet 7](https://www.tax.ny.gov/pdf/2024/inc/it201i_2024.pdf#page=36)
says “Multiply line 2 by 6% (.06)”. On ID 4, the deduction covers AGI.

## Itemizing in New York with the federal standard deduction (#240)

The two synthetic `ny-dependent-itemized` cases check the same return
with and without a marginal-rate calculation. Both should itemize in
New York. Under [2022 IT-196-I pp. 18–20](https://www.tax.ny.gov/pdf/2022/inc/it196i_2022.pdf#page=18),
the line 40 limitation applies even when the federal return does not
itemize. Worksheet 2 apportions the reduction to income taxes before
subtracting them on line 41.

Use whole dollars and assume state tax paid equals liability. Property
tax of $7,000 plus $23,636 state income tax less 3% of the excess over
$290,850 ($1,775) gives $28,861. Worksheet 2 uses 0.0579, leaving
$22,267 to subtract. Line 45 is $6,594. Subtract $1,649 on line 46.
The $4,945 remaining exceeds the $3,100 standard deduction.
[2022 IT-201-I, steps 5 and 6, worksheet 8](https://www.tax.ny.gov/forms/html-instructions/2022/it/it201i-2022.htm)
gives $23,636 on $345,055, consistent with the tax paid.
