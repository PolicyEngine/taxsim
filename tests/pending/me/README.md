# Maine

For pension and elderly credit fixtures, the expected CSVs give the
checked fields by input ID. `v34` is the state standard deduction,
`v40` the credits and `siitax` final tax. Assume eligible periodic
pension payments. Keep the state-year dependent deduction independent
of federal itemization and add age once (#189, PR #234).

## Pension, deductions and credits

* [36 MRS §5122(2)(M)–(M-2)](https://legislature.maine.gov/statutes/36/title36sec5122.pdf#page=5)
  prescribes “Six thousand dollars reduced by the total amount of the
  individual's social security benefits” from 2000. The limit increases
  to $10,000 in 2014. On `me-dependent-pension` 2 there is no subtraction.
  The [1999 schedule](https://www11.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/1999sep.pdf#page=2)
  gives “$268 plus 7.0% of excess over $8,250” on $8,300.
* On IDs 3–5 and `dependent-filer-divisor` 5, the
  [2000 schedule and worksheet](https://legislature.maine.gov/legis/ofpr/compendium/previous_compendiums/2000COMPEND.pdf#page=28)
  use “the greater of $700 or earned income plus $250” up to $4,400,
  plus $1,100 for age. Apply 2% through $4,150, then 4.5% of the
  excess. [§5219-N](https://lldc.mainelegislature.org/Open/Laws/1997/1997_PL_c557.pdf#page=9)
  excludes dependents from the low-income credit. On ID 5 subtract
  a $7.50 elderly credit from $143.75. Adult `me-pension-controls` 5
  has $2,650 taxable after its exemption, giving $53 less $7.50.
* IDs 6–7 have $3,000 and $0 state AGI, with a $1,000 dependent
  minimum under [2013](https://www.irs.gov/pub/irs-prior/p501--2013.pdf)
  and [2014 Pub. 501](https://www.irs.gov/pub/irs-prior/p501--2014.pdf#page=27).
  For `me-pension-controls` 1 the $1,550 age addition gives $2,550.
  The [2014 Maine schedule](https://legislature.maine.gov/doc/143#page=11)
  gives “6.5% of excess over $5,200”. Tax on $8,450 is $211.25.
  Main's $12,550 deduction masked its omitted $10,000 subtraction.
* On ID 10 and `dependent-filer-divisor` 7, Social Security leaves
  $4,000 of pension relief. The [2018 worksheet](https://www.irs.gov/pub/irs-prior/p501--2018.pdf#page=25)
  gives $1,050 plus $1,600, leaving $2,350 taxable at 5.8%.
  On ID 14 the [2021 amount](https://www.irs.gov/pub/irs-prior/p501--2021.pdf#page=26)
  of $2,800 exceeds the $2,000 itemized deduction.
* For `me-elderly-credit` 1, 3 and 7 the [2015 schedule](https://www.maine.gov/REVENUE/forms/1040/2015/15_1040me_book_download_jan2016.pdf#page=17)
  and [PL 1977 c. 686 §11](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c686.pdf#page=7)
  allow a “credit against state taxes due equal to 20%” of the federal
  amount. Tax limits the credit to zero on 1 and $13 on 7.
  The [2016 booklet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/16_1040me_book_download.pdf#page=2)
  lists “Credit for the elderly or disabled” among repealed credits.
  For IDs 2 and 4 the $13,150 deduction leaves $0 and $1,850 taxable.

The older `me-rate-schedules` full snapshots record the withdrawn schedule
experiment. They depend on getting the base right. In particular ID 8
needs the [$8,350 head-of-household deduction](https://www.maine.gov/REVENUE/publications/alerts/2008/TAOct2008_Vol18_Iss7.pdf#page=9)
and $2,035.50 tax.

## Pension subtractions that expose other errors

`me-2014-pension-offset` and `me-pension-controls` ID 1 cover the six
2014 comparisons above. The pension less loss is $21,000. The $10,000
pension subtraction leaves $11,000 of state AGI (`v32`). Add age to the
dependent minimum to obtain $2,550 and $8,450 taxable (`v36`).

`me-pension-losses` covers 36 comparisons under 2021 law. Each $3,000
current loss is allowable. [Schedule D line 21](https://www.irs.gov/pub/irs-prior/f1040sd--2021.pdf#page=2)
allows the capital loss. The [2021 Form 461 instructions](https://www.irs.gov/pub/irs-prior/i461--2021.pdf#page=1)
give a $262,000 single threshold. #189 covers the zero threshold in
24 unshifted business-loss cases. The six shifted business losses and
six capital losses avoid that add-back.

* The [state pension worksheet](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_1S_dwnldff.pdf#page=2)
  says taxpayers “may each deduct up to $10,000 of other eligible pension income”.
  That leaves $7,000 or $11,000 state AGI.
* The [Maine Compendium](https://legislature.maine.gov/doc/8031#page=10)
  follows the federal standard deduction. [Pub. 501 Table 8](https://www.irs.gov/pub/irs-prior/p501--2021.pdf#page=26)
  gives a $1,100 minimum and says “multiply $1,700” for age. Use $2,800
  at age 65 or above even on 2020 inputs shifted to 2021 state law.
  The model can lose age (#189, PR #234) or substitute the adult deduction
  when the federal election changes.
* [1040ME line 20](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_dwnldff.pdf#page=2)
  permits the [rate schedule](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/21_1040me_tax_tables.pdf#page=5).
  Apply “5.8% of Maine taxable income” to $4,200, $5,900, $8,200 or
  $9,900, giving $243.60, $342.20, $475.60 or $574.20.

Tracked in [PolicyEngine/taxsim#287](https://github.com/PolicyEngine/taxsim/issues/287).

## 1978 household income

In `me-1978-nonprop`, a single homeowner has $5,000 of wages and $100
of taxable alimony. [PL 1971 ch. 503 §6103(5)](https://lldc.mainelegislature.org/Open/Laws/1971/1971_PL_c503.pdf#page=5)
includes “the sum of Maine adjusted gross income” in household income.
[PL 1977 ch. 686 §16](https://lldc.mainelegislature.org/Open/Laws/1977/1977_PL_c686.pdf#page=9)
excludes single-member households with income “in excess of” $5,000.
The $5,100 household cannot claim the $400 property tax. In
`src/taxsim.for` lines 169 and 262–268, slot 159 omits slot 21. The
reader’s extra mill previously put this return just over the limit.
