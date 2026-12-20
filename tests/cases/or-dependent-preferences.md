# Oregon dependent filers and tax preferences

## OR-40 lines 17 and 20

For [#288](https://github.com/PolicyEngine/taxsim/issues/288), a dependent
files as single with no personal exemption. The [2024 worksheet, p. 16](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=16)
limits the basic deduction to $2,745. In [or-dependent-nonprop](or-dependent-nonprop.csv)
ID 1, the $1,000 IRA adjustment reduces AGI but leaves $2,200 of earnings,
so the deduction is $2,200 + $450 = $2,650.

Option 88 applies column S to single and separate filers below $50,000
of Oregon taxable income. TAXSIM selects the band before rounding
`v36` for display. The first bands start at $0, $20, $50 and $100,
then repeat every $100. Rounding each bracket's tax to dollars at
the band midpoint reproduces all 502 rows in each year's OR-40 tables
([2022](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2022.pdf#page=23),
[2023](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2023.pdf#page=28),
[2024](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=26),
[2025](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2025.pdf#page=30)).
For example, $8,000 of wages leaves $5,255 taxable in 2024. At the $5,250
midpoint, 4.75% of $4,300 rounds to $204 and 6.75% of $950 rounds to
$64. [or-dependent-deduction](or-dependent-deduction.csv) IDs 1 and 101
compare the default $268.71 with the table's $268.

[or-column-s](or-column-s.csv) checks the $50,000 cutoff and
[#454 part 1](https://github.com/PolicyEngine/taxsim/issues/454) under
option 88. Compare [or-personal-credit-cliff](or-personal-credit-cliff.csv)
for default rates. The [exemption worksheet](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=18)
includes federal AGI of exactly $100,000 single or $200,000 joint.
Removing the dividend marker with option 49 = 12 leaves the credit
unchanged. An actual cent over the limit eliminates it in either mode.

## Retirement income credit

[ORS 316.157(1), (2)(a), (b) and (d)](https://www.oregonlegislature.gov/bills_laws/ors/ors316.html)
allows an eligible pension recipient to claim credit 811 even when someone
else claims the recipient as a dependent. Only joint returns double the
limits. The separate returns here assume no other household income.

In [or-dependent-retirement.csv](or-dependent-retirement.csv), IDs 3804–3805
use the worksheets in [2021 OR-17, pp. 107–108](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2021.pdf#page=107)
and [2024 OR-17, pp. 106–107](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=106).
At age 62, lines 4–12 give 9% × ($7,500 − ($20,000 − $15,000)) = $225.
Subtract `srebate` and `sptcr` from `v40` to isolate this credit in these
cases. IDs 8–11 get $0, IDs 12–13 get $225 and IDs 14–15 get $450.
IDs 1–4 already cover 2022–25 with a $675 credit before the tax limit
and zero net tax. The [pending cases](../pending/or/README.md) separately
test prior-year kicker assumptions.

The [OR-17 household income rules, p. 107](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-17_101-431_2024.pdf#page=107)
limit each net loss to $1,000. In [or-dependent-divisor](or-dependent-divisor.csv)
IDs 10–11, household income is $16,933 − $1,000 = $15,933. The $591.03
credit plus the $249 exemption cover the $840 table tax. Continuous
rates leave $0.63 due. ID 12 allows $1,000 each for business and capital
losses. ID 13 nets business income and loss before applying the limit.

## Existing rows affected by column S

The reported bracket rate (`v41`) stays on the schedule. The measured
`srate` includes changes in credits even when the tax stays in one band.

| Case and ID | Precredit tax by rates → table | Effect |
|---|---:|---|
| or-dependent-care 2 | $69.11 → $69 | $1,455 taxable. Credits stay $2,331.20. The state EIC grows by 9% × 40% of extra wages, leaving a −3.60% rate. |
| or-dependent-divisor 1 | $0.90 → $0 | $19 falls in the first band. Tax and rate both fall to zero. |
| or-dependent-divisor 2, 3 | $0 → $0 | The $1,400 deduction covers AGI in both years. Only the printed sign of the zero rate changes. |
| or-dependent-retirement 7 | $1,236.20 → $1,234 | $17,568 taxable. The $3,000 business loss leaves $23,000 of household income after the limit, so no credit applies. |
| or-dependent-retirement 9 | $1,159.20 → $1,155 | $16,688 taxable. Age 61 precludes the credit. |
| or-dependent-retirement 11 | $1,352.25 → $1,348 | Household income reaches $22,500. The federal deduction follows the table tax as shown below. |
| or-dependent-retirement 13 | $1,161.56 → $1,164 | $16,715 taxable. This separate filer keeps $474 of credits, leaving $690 due. The retirement credit falls by 9% of extra income. |

On ID 11 the $1,348 federal itemized deduction exceeds $1,300. That
leaves $21,152 federally taxable and $2,306.24 of federal tax, up $0.51.
Oregon taxable income falls by the same $0.51 to $18,893.76, still in
the $18,800 band. IDs 7, 9 and 11 stay in their bands on the marginal
trial, giving a zero state rate and, on ID 11, a 12% federal rate.

## Interest and dividend exclusion

In 1982 Oregon used the version of the federal code enacted by December
31, 1980, under [Oregon Laws 1981, ch. 613 §2, note to ORS 316.012, p. 273](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1981-Chapter-316.pdf#page=5).
[Public Law 96-223 §404(a), (c), 94 Stat. 305, 308](https://www.govinfo.gov/content/pkg/STATUTE-94/pdf/STATUTE-94-Pg229.pdf#page=77)
provided a $200 exclusion ($400 joint) through 1982. Congress reduced
the federal exclusion to $100 of dividends ($200 joint) starting in 1982
in [Public Law 97-34 §302(b), (d)(2), 95 Stat. 272, 274](https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=101).

From 1983, ORS 316.695(6) continued the Oregon limits. See the
[1983 edition, p. 301, including the effective-date notes](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1983-Chapter-316.pdf#page=41)
and [1985 edition, p. 314](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1985-Chapter-316.pdf#page=50).
In [or-dependent-dividends.csv](or-dependent-dividends.csv) the extra
subtraction from $500 of dividends is $100 for dependent, single and
separate filers, and $200 for joint filers. The $150 case has only
$50 left to subtract after the federal exclusion.

## Working family credits

The 1997–2015 Working Family Child Care Credit used federal exemptions,
subject to household and custody rules. See [ORS 315.262(1), (3), (5)(d), 1999 edition, pp. 18–20](https://www.oregonlegislature.gov/bills_laws/Archive/1999ors315.pdf#page=18),
[2015 Publication 17½, pp. 122–123](https://cms.oregon.gov/dor/forms/FormsPubs/publication-17-5_101-431_2015.pdf#page=122)
and [Oregon Laws 2015, ch. 480 §7, p. 3](https://www.oregonlegislature.gov/bills_laws/lawsstatutes/2015orLaw0480.pdf#page=3).
IDs 9–10 in [or-dependent-care.csv](or-dependent-care.csv) preserve
that calculation. Their `v38` includes the old dependent care credit.

The Working Family Household and Dependent Care Credit began in 2016
under [Oregon Laws 2015, ch. 701 §§3 and 5, pp. 1–2](https://www.oregonlegislature.gov/bills_laws/lawsstatutes/2015orLaw0701.pdf).
Schedule OR-WFHDC adds back a filer's forgone exemption on
[2018 line 17, p. 3](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc_101-195_2018.pdf#page=3),
[2021 line 12, p. 4](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc_101-195_2021.pdf#page=4)
and [2024 line 12, p. 4](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc_101-195_2024.pdf#page=4).
The [2016 form, p. 3, line 17](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc_101-195_2016.pdf#page=3)
uses narrower disability wording. For 2016–17 the model assumes the
supplied household members qualify and live together, consistent with
the [2016 instructions, p. 5, lines 16–20](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc_101-195_2016.pdf#page=8)
and [OAR 150-315-0121(2)(f), (8)(a)(C) and rule history, pp. 459–460](https://secure.sos.state.or.us/oard/viewCompDocument.action?compDocRsn=578#page=459).
TAXSIM lacks disability, custody, separation and mixed-residency inputs.
Ordinary separate returns receive no credit. Joint expenses are limited
by the lower earner. See [2024 instructions, pp. 4, 6](https://www.oregon.gov/dor/forms/FormsPubs/schedule-or-wfhdc-inst_101-195-1_2024.pdf#page=4)
and [ORS 315.264(1)(c), (2)–(3)](https://www.oregonlegislature.gov/bills_laws/ors/ors315.html).

In the [2021 tables](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-wfhdc-tb_101-458_2021.pdf#page=2)
and [2024 tables](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-wfhdc-tb_101-458_2024.pdf#page=2),
part A, p. 2 places $4,200 in row B for three people and row C for two.
Part B, p. 6 gives 18% and 28% at age four, or $180 and $280 on $1,000.
ID 11 falls in the same 10–20% poverty band for three people
($3,700 divided by [the 2016 guideline of $20,160](https://aspe.hhs.gov/2016-poverty-guidelines)).
ID 12 uses [2025 tables, pp. 2 and 6, row B](https://www.oregon.gov/dor/forms/FormsPubs/publication-or-wfhdc-tb_101-458_2025.pdf#page=2).

## Tax on federal preferences

ORS 316.037(2)(a)–(b), (3)(a)–(b), (4)(a) and (5) give the same cutoffs in
[1977, pp. 1564–1565](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1977-Chapter-316.pdf#page=4),
[1979, pp. 277–278](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1979-Chapter-316.pdf#page=7),
[1981, pp. 274–275](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1981-Chapter-316.pdf#page=6),
[1983, pp. 266–267](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1983-Chapter-316.pdf#page=6)
and [1985, pp. 271–272](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1985-Chapter-316.pdf#page=7).
The tax ended in 1987 under [ORS 316.023(2) and 316.037, pp. 279, 281](https://www.oregonlegislature.gov/bills_laws/ORS_Archives/1987-Chapter-316.pdf#page=7).

| Filing status | Income threshold | Preferences required at or above threshold | Preferences required below threshold |
| --- | ---: | ---: | ---: |
| Separate | $10,000 | Over $1,500 | Over $5,000 |
| Other | $20,000 | Over $3,000 | Over $10,000 |

The income test starts with federal AGI. The statutory additions for
IRC §57(a)(2)–(3) are absent from these cases. In
[or-preference-boundary.csv](or-preference-boundary.csv), option 91
isolates the tax from federal deduction feedback. At $20,000 in 1980,
$4,000 of preferences adds 1% × ($4,000 − $3,000) = $10. At $10,000 on
a separate return the addition is $5. The one-cent forward rate reaches
TAXSIM's 999% cap just below each cutoff and returns to 5.14% and 3.70%
respectively at equality. From 1983 the cases use a $6,000 gain
preference, adding $20 + 1.5% × $1,000 = $35 ($17.50 separate).
