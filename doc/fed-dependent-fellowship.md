# Dependent standard deduction checks for [#498](https://github.com/PolicyEngine/taxsim/issues/498)

[TAXSIM](https://taxsim.nber.org/taxsimtest/) puts taxable nonwage
fellowships, alimony and tax refunds in the same input. For this federal
worksheet, [law87](../src/law87.for) treats positive `nonprop` as a
fellowship, like the 2024–25 calculation. This assumption overstates
earnings if the amount was alimony or a refund.

## Federal worksheet

[IRC 63(c)(5)](https://www.law.cornell.edu/uscode/text/26/63#c_5)
limits the basic deduction. Add wages, signed Schedule C income and
taxable fellowships, then subtract deductible self-employment tax
starting in 1990. Floor the result at zero. See the
[1987](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=16),
[1990](https://www.irs.gov/pub/irs-prior/i1040--1990.pdf#page=20) and
[2023](https://www.irs.gov/pub/irs-prior/i1040gi--2023.pdf#page=34)
worksheets and [Pub. 501, examples 3–4](https://www.irs.gov/pub/irs-prior/p501--2023.pdf#page=23).
[Schedule 1](https://www.irs.gov/pub/irs-prior/f1040s1--2023.pdf)
lines 17 and 20 for self-employed health insurance and IRA deductions
affect AGI separately.

Add $0 through 1997, [$250 in 1998–2005](https://www.irs.gov/pub/irs-prior/i1040--1998.pdf#page=29),
[$300 in 2006–12](https://www.irs.gov/pub/irs-prior/i1040--2006.pdf#page=35),
[$350 in 2013–21](https://www.irs.gov/pub/irs-prior/i1040gi--2013.pdf#page=40)
or [$400 in 2022–23](https://www.irs.gov/pub/irs-prior/i1040gi--2022.pdf#page=34).
Apply the annual minimum and regular basic ceiling before age, blindness,
[real estate tax](https://www.irs.gov/pub/irs-prior/i1040gi--2008.pdf#page=35)
and [vehicle tax](https://www.irs.gov/pub/irs-prior/f1040sl--2009.pdf).
[2021 line 12b](https://www.irs.gov/pub/irs-prior/f1040--2021.pdf#page=1)
deducts up to $300 of cash gifts separately for a single standard filer.

Negative `nonprop` contributes zero to the basic worksheet. For compatibility
with #384, the second cap still uses signed earnings for taxable income in
2008–09 and 2021–23. In review-v3 IDs 1021 and 1053–1056, $5,000 AGI less
the respective caps of $1,050, $1,100, $1,350, $1,400 and $1,500 leaves
$3,950, $3,900, $3,650, $3,600 and $3,500. This is a TAXSIM convention.
An identifiable IRA deduction would leave wage earnings intact.

## Existing snapshot changes

Amounts are dollars. All 14 changes are federal. For rows with a tax
change, `v19` and `v28` follow `fiitax`. The first five wage marginal
rates fall from 10% to zero, and the two Maine fellowship rates fall
from 15% to 10%.

| Case and taxsimid | New deduction (`v13`) | Taxable (`v18`) | Federal tax |
|---|---|---:|---:|
| fed-dependent-review-v3 1023, 1024 | 5,000 + 300 = 5,300 | 0 | 0 |
| fed-dependent-review-v3 1025 | 5,000 + 350 = 5,350 | 0 | 0 |
| fed-dependent-review-v3 1026, 1027 | 5,000 + 400 = 5,400 | 0 | 0 |
| fed-dependent-review-v3 18 | 794 − 149 + 300 + 400 = 1,345 | 0 | 0 |
| fed-dependent-review-v3 1049 | 1,345 + 1,850 = 3,195 | 0 | 0 |
| me-dependent-fellowships 6 | min(12,350, [6,300](https://www.irs.gov/pub/irs-prior/i1040gi--2015.pdf#page=39)) | 5,700 | 570 |
| me-dependent-fellowships 8 | min(12,300, [5,950](https://www.irs.gov/pub/irs-prior/i1040gi--2012.pdf#page=39)) | 6,050 | 605 |
| me-standard-deduction 223 | 2,050 + 750 = 2,800 | 19,250 | 2,974.36 |
| me-standard-deduction 224 | 2,050 − 141.2955 + 800 = 2,708.70 | 19,200 | 2,880 |
| me-standard-deduction 225 | 2,050 − 141.265948 + 300 + 1,450 = 3,658.73 | 18,250 | 2,312.50 |
| me-standard-deduction 226 | Same as 225 | 18,250 | 2,302.50 |
| or-dependent-nonprop 2 | 1,000 + 100 + 350 = 1,450 | 660 | 0 |

For 223, the $50 deduction increase saves $14 at 28%. TAXSIM indexes
the 1988 first bracket to $17,850 × 1.041 = $18,581.85. The
[1989 Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1989.pdf#page=51)
breakpoint of $18,550 gives $2,978.50 using continuous rates. The
pre-existing $4.14 difference is unchanged.

For 224–226, self-employment earnings subject to tax are $2,000 × 92.35%
= $1,847. The [1990 deduction](https://www.irs.gov/pub/irs-prior/f1040sse--1990.pdf)
is $1,847 × 15.3% ÷ 2. Line 13 of the [2011](https://www.irs.gov/pub/irs-prior/f1040sse--2011.pdf#page=2)
and [2012](https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf#page=2)
long schedules gives $1,847 × (10.4% × 59.6% + 2.9% ÷ 2). Each $50
increase saves $7.50 at 15%.

Oregon case 2 models alimony for state purposes. Federally, the $100
is treated as a fellowship. Regular tax (`v19`) falls from $76 to $66.
The $1,010 long-term gain covers all $660 taxable at the
[0% rate](https://www.irs.gov/pub/irs-prior/i1040gi--2018.pdf#page=40).

## Regression checks

The [26 cases](../tests/cases/fed-dependent-fellowship.csv) include all eight issue rows,
both deduction elections and state calculations. Rows 22–24 step `nonprop`
with `mtr=21`. The rates are 10% at the minimum, 0% as the deduction
rises with income and 10% at the ceiling. The build, full snapshots,
initialization and row-order checks, bounds input checks and all 13
dependent CSVs under bounds checking passed.
