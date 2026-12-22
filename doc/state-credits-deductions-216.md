# Historical state credits and deductions

[Issue 216](https://github.com/PolicyEngine/taxsim/issues/216) has 107
regression cases. The comparisons below use 66879473 as the baseline.

## North Carolina care credit

[1981-899](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1981-1982/SL1981-899.html)
replaced the deduction with a 7% credit. Through 1984 TAXSIM assumes
outside care, limited to $2,000 per child and $4,000 total.
[1985-656 §10](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1985-1986/SL1985-656.html)
set limits of $2,400 for one qualifying person and $4,800 for two or
more. [1989-728 §1.16](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1989-1990/SL1989-728.html)
adopted federal care eligibility and raised the rate for children under
seven to 10%. The general child age limit fell from under 15 to under 13.

[1993-432](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/1993-1994/SL1993-432.html)
sets the following federal AGI bands starting in 1994. Each upper end
is inclusive. The rates are 13%, 11.5% and 10% under seven and 9%, 8%
and 7% at older ages.

| Filing status | First band ends | Second band ends |
|---|---:|---:|
| Single | $15,000 | $24,000 |
| Head of household | $20,000 | $32,000 |
| Joint or surviving spouse | $25,000 | $40,000 |
| Married separate | $12,500 | $20,000 |

[2006-18 §§9–10](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2005-2006/SL2006-18.html)
raised the two limits to $3,000 and $6,000 for 2006–13.
[2013-316 §1.1](https://www.ncleg.gov/EnactedLegislation/SessionLaws/HTML/2013-2014/SL2013-316.html)
repealed the credit starting in 2014.

[Form D-400TC, Part 2](https://www.taxformfinder.org/forms/2013/2013-north-carolina-form-d-400tc.pdf#page=5)
splits Form 2441 line 3 expenses by age. TAXSIM assumes equal spending
per eligible child after the household cap. It has no payment dates or
disability input. With counts, only `dep6` identifies younger children.
Use individual ages to include six-year-olds at the higher rate.
The model assumes married separate filers live together and do not
qualify under IRC §21. See [ages](../tests/cases/nc-216-care.csv)
and [counts](../tests/cases/nc-216-counts.csv).

Option 88 selects the statutory steps. The default retains the existing
`childnc` and `tablki` interpolation. At $29,000 an eight-year-old's
$2,000 gives $160 under option 88 and $175 by default. At $60,000 a
five-year-old's $3,000 gives $300 in either mode.

## Iowa exemption credits

[701 IAC 42.2](https://www.legis.iowa.gov/docs/publications/IACS/802424.pdf#page=189)
and [§422.12 before the 1995 change](https://www.legis.iowa.gov/DOCS/IACODE/1995/422/12.html)
give the early amounts. [1997 Code §422.12(1) and its footnote](https://www.legis.iowa.gov/DOCS/IACODE/1997/422/12.html)
date the increase to $40 per dependent to 1995. Each head of household
or joint return gets twice the single personal amount. Age and blindness
each add one personal amount. [Case 1](../tests/cases/ia-216-dependent-credit.csv)
gets $40 plus $40, reducing $3,262.40 to $3,182.40.

| Year | Single or separate | Each dependent |
|---|---:|---:|
| 1977–78 | $15 | $10 |
| 1979–82 | $16, $17, $18, $19 | $11, $12, $13, $14 |
| 1983–94 | $20 | $15 |
| 1995–97 | $20 | $40 |

## Virginia age deduction

The baseline already applied the [1990–2003 schedule](va-itemizer-standard.md#combined-returns-age-and-filing).
[Bulletin 94-11](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/94-11)
confirms the 1994 benefit offset and the distinct 1995 and 1996 amounts.
The 2003 single return remains at $33,400 taxable and $1,663 tax.

Through 1999 the [combined calculation](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/)
keeps each deduction in its own column. From 2000 the
[Form 760 spouse worksheet](https://www.tax.virginia.gov/sites/default/files/2016-12/760Instr-2012.pdf#page=20)
stops when either spouse has no income after separate subtractions
and personal exemptions. In [2012 case 1](../tests/cases/va-216-age.csv)
$12,000 of wages less $12,000 leaves zero. The $147.43 adjustment
disappears and tax is $1,832.05.

[§58.1-322.03(5)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-322.03/)
protects the full $12,000 for those born by January 1, 1939. Assume
midyear birthdays. For later births at age 65+, reduce the total
income-tested allowance dollar for dollar above $50,000 single or
$75,000 married. Divide it only between two income-tested claimants.
Separate returns lack the other spouse's income.

## Delaware standard deductions

[Former §1108](https://www.legis.delaware.gov/SessionLaws/Chapter?id=28246)
used 10% of modified AGI up to $1,000 jointly or $500 per separate
spouse. [1988 legislation](https://legis.delaware.gov/SessionLaws/Chapter?id=22339)
and [§1108(a)](https://delcode.delaware.gov/title30/c011/sc02/#1108)
give each spouse $800 in 1988–98, $2,000 in 1999 and $3,250 from 2000.
[Case 1](../tests/cases/de-216-standard.csv) taxes $28,000 each. The rates
in [§1102(a)(8)–(9)](https://delcode.delaware.gov/title30/c011/sc01/) and the
[$100 personal credit](https://legis.delaware.gov/SessionLaws/Chapter?id=19634)
give 2 × ($78 + $215 + $520 + $280 + $178.50 − $100) = $2,343.

## Delaware rates, 1985–99

[§1102(a)(2)–(9)](https://delcode.delaware.gov/title30/c011/sc01/) lists each
year's schedule. From 1988 the first $2,000 of taxable income is free. Before
[#651](https://github.com/PolicyEngine/taxsim/issues/651), the 1997–98 and
1999 tables started every bracket $2,000 too low and taxed that first $2,000.
Several rates from 1985 to 1998 were off by up to 0.1 point.
[These cases](../tests/cases/de-statutory-rates.csv) test each 1998 and 1999
bracket limit. The code applies the schedule, not Delaware's printed tax
table for those years, which we didn't check. The online statute doesn't give
separate 1977–79 rates.

## Audit of all 15 changed rows in existing snapshots

No existing Iowa or North Carolina row changed. The 1977 Delaware
bracket comes from the [historical schedule](https://legis.delaware.gov/SessionLaws/Chapter?id=24282).
The other Delaware marginal changes use §1102 above. Virginia uses
[§58.1-320](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-320/).
`v41` reports the elected bracket and `srate` measures the wage change.

| Snapshot and IDs | Change and check |
|---|---|
| de-business-loss-1985 and de-business-loss-order, 1 in each | The joint limit falls from $2,000 to $1,000. Taxable rises to $27,400. At 7.7% tax rises $77 to $1,655.80. The joint bracket replaces 1.2%. |
| de-business-loss-1985, 2 | Two $500 deductions reduce separate tax by $107 at 10.7%, to $7,540.60. Federal tax rises $48.15 at [45%](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=43). |
| de-business-loss-order, 2 | The same deductions save $88 at 8.8%, to $6,455.20. Federal tax rises $30.80 at [35%](https://www.irs.gov/pub/irs-prior/i1040--1987.pdf#page=47). |
| de-business-loss-rate, 926 | A $100 smaller deduction adds $5.10 to tax. Unrounded taxable income is $5,999.999. The next cent spans 5.1% and 5.9%, giving 5.82% in place of 4.59%. |
| de-business-loss-rate, 925 | A $1,000 smaller deduction raises taxable income to $18,400. At 6.9% tax rises $69 to $1,000.60. |
| de-business-loss-rate, 924 | Joint taxable income is zero. Only the bracket changes, from 1.6% to 1.2%. |
| dep-filers-ct-de-hi-id, 812 | At $10,000 the joint limit binds. The next cent is fully taxable, so 6.93% becomes 7.7% and the bracket is 7.7%. |
| va-itemizer-boundaries, 903, 910, 911, 912 | Only the bracket changes from 2% to 5.75%. Joint taxable incomes are $84,456, $86,428, $82,156 and $82,156. |
| va-itemizer-limits, 11 and 12 | The older spouse earns $7,000. Joint tax on $92,600 wins in both orders, rising from $4,910.09 to $5,067. The larger federal deduction crosses the [$96,900 boundary](https://www.irs.gov/pub/irs-prior/i1040--1996.pdf#page=53) and cuts federal tax $46.63. State and federal marginal rates become 5.75% and 26.39%. |
| va-itemizer-round3, 128 | The spouse worksheet stops. Only the bracket changes from 5.75% to 5% on $11,340 taxable. The filing threshold still eliminates tax. |

The two high-income Delaware rows now report the elected combined
taxable amounts of $93,800 and $96,400. Previously they showed the
joint trial even when the separate calculation won. In all four rows
with federal changes, the state tax flows through the itemized deduction,
federal taxable income and the corresponding tax fields.
