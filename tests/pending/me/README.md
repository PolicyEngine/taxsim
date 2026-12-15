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
