# Form 8960 before 2024

For 2013–23, [Form 8960, line 8](https://www.irs.gov/pub/irs-prior/f8960--2023.pdf)
combines Schedule E income and the loss allowed by
[Schedule D, line 21](https://www.irs.gov/pub/irs-prior/f1040sd--2023.pdf#page=2).
The loss can offset up to $3,000 of income ($1,500 if filing separately).
Option 31 continues to exclude Schedule E and its business loss adjustment.
Line 12 cannot fall below zero after expenses.

For 2013–17, the Form 8960 instructions on page 16, Part III, lines 4–8,
limit the state income tax allocated to line 9b. Start with federal
itemized deductions after the section 68 reduction. Subtract investment
interest, casualty losses, medical expenses and gambling losses. Use the
smaller of the remainder and the allocated tax. Deduct investment interest
separately on line 9a. The worksheet uses the same calculation in
[2013](https://www.irs.gov/pub/irs-prior/i8960--2013.pdf#page=16),
[2014](https://www.irs.gov/pub/irs-prior/i8960--2014.pdf#page=16),
[2015](https://www.irs.gov/pub/irs-prior/i8960--2015.pdf#page=16),
[2016](https://www.irs.gov/pub/irs-prior/i8960--2016.pdf#page=16) and
[2017](https://www.irs.gov/pub/irs-prior/i8960--2017.pdf#page=16).
[Public Law 115–97, §11046](https://www.govinfo.gov/content/pkg/PLAW-115publ97/pdf/PLAW-115publ97.pdf#page=36)
suspended the limit starting in 2018.

In [case 5](../tests/cases/federal-niit-657.csv), TAXSIM allocates 85% of
$241,586.81, or $205,348.79. The [2016 Schedule A worksheet, p. A-13](https://www.irs.gov/pub/irs-prior/i1040sca--2016.pdf#page=13)
reduces itemized deductions by 3% of ($2,000,000 − $259,400), or $52,218.
That leaves $189,368.81 for line 9b. The tax is 3.8% of
($1,700,000 − $189,368.81), or $57,403.99. Option 30 runs one pass
with no state tax payment, so the tax in case 29 is $64,600.
