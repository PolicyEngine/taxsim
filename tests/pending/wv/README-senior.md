# West Virginia joint returns with one senior

[2020 Schedule M](https://tax.wv.gov/Documents/TaxForms/2020/it140.pdf#page=20)
and [2021 Schedule M](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=20)
require division by ownership on line 45. “ONLY THE INCOME OF THE
SPOUSE WHO MEETS THE ELIGIBILITY REQUIREMENTS QUALIFIES FOR THE
MODIFICATION.” Both years allow $2,000 per exemption.
[2020 Schedule I](https://tax.wv.gov/Documents/TaxForms/2020/it140.pdf#page=34)
and [2021 Schedule I](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=34)
give $945 on $26,000, or $900 plus 4.5% of $1,000.

## Primary unemployment

ISSUE: to be filed (wv-primary-ui-allocation)

`wv-senior-primary-ui` deliberately omits `sui`. The primary received
all benefits. [2021 federal Schedule 1, lines 3 and 7](https://www.irs.gov/pub/irs-prior/f1040s1--2021.pdf#page=1)
give $16,000 less an $8,000 business loss for ID 1 and $8,000
unemployment alone for ID 2. Both leave $38,000 − $8,000 − $4,000
taxable. At `src/begin.for:114` the split flag depends on the `sui`
header. Without it, `src/splitagi.for:18–26` gives half the benefits
to the younger spouse, leaving the senior $0 and $4,000 respectively.

## Excluded unemployment

ISSUE: to be filed (wv-ui-exclusion-allocation)

In `wv-senior-ui-exclusion`, the younger spouse received all $10,200.
[ARPA §9042](https://www.govinfo.gov/content/pkg/PLAW-117publ2/pdf/PLAW-117publ2.pdf#page=120)
excluded those benefits for 2020, as adopted retroactively by
[WV SB 693 §11-21-9](https://code.wvlegislature.gov/signed_bills/2021/2021-RS-SB693-ENR_signed.pdf#page=3)
effective April 2, 2021. [Revised 2020 federal worksheet, lines 8–9](https://www.irs.gov/pub/irs-prior/i1040gi--2020.pdf#page=88)
applies the exclusion by recipient. The senior has $8,000 in wages.
Taxable income is $38,000 − $8,000 − $4,000. `src/law87.for:487–495`
excludes the benefits, but the call at `src/49wv.for:192` passes zero
exclusions. `src/splitagi.for:18–26,39–44` assigns gross benefits
and splits the exclusion, leaving $2,900 for the senior.

## Stepped Family Tax Credit

ISSUE: to be filed (wv-ftc-inclusive-endpoints)

`wv-senior-ftc` has $17,420 − $8,000 − $4,000 = $5,420 taxable.
[FTC-1 Table 1](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=28)
covers all $162.60 of the 3% tax. The extra $0.001 from
`src/taxsim.for:163` reduces the credit to 90% at
`src/49wv.for:324–338`. See [Family Tax Credit](README.md#family-tax-credit).

## Pension before 1980

ISSUE: to be filed (wv-pension-base-1977-79)

For `wv-senior-pension`, the senior received the entire taxable private
pension. [1976 HB 904 §11-21-12(c)(6)](https://code.wvlegislature.gov/signed_bills/1976/1976-RS-HB904-SUB%20ENR_signed.pdf#page=4)
covers pensions after December 31, 1975 “to the extent includible in
gross income for federal tax purposes” up to $8,000 per person.
[1980 HB 1384](https://code.wvlegislature.gov/signed_bills/1980/1980-RS-HB1384-ENR_signed.pdf#page=4)
broadens the rule to other income after December 31, 1979.
In [1977](https://www.irs.gov/pub/irs-prior/f1040--1977.pdf#page=1),
[1978](https://www.irs.gov/pub/irs-prior/f1040--1978.pdf#page=1) and
[1979](https://www.irs.gov/pub/irs-prior/f1040--1979.pdf#page=1),
Form 1040 lines 6–7 give three exemptions. The business loss on
line 13 leaves the pension on line 17 intact.

[WV §§11-21-14 and 16](https://code.wvlegislature.gov/signed_bills/1961/1961-RS-SB106-ENR_signed.pdf#page=20)
give $22,000 − $1,000 − 3 × $600 = $19,200 taxable.
[§11-21-4c(b)–(c)](https://code.wvlegislature.gov/signed_bills/1983/1983-RS-SB310-SUB1%20ENR_signed.pdf#page=13)
covers January 1971 through March 1983 and gives $416 + 3.5% × $3,200.
`src/splitagi.for:13,27–44` nets the business loss against the
pension. `src/49wv.for:192,212–215` uses this net amount, zero, even
in these years when the pension itself qualifies.

## Social Security phase-in

ISSUE: #375

For `wv-senior-ss`, the senior received all benefits. IRS Publication
915, Worksheet 1 for [2020](https://www.irs.gov/pub/irs-prior/p915--2020.pdf#page=8)
and [2021](https://www.irs.gov/pub/irs-prior/p915--2021.pdf#page=8)
includes $17,000, giving federal AGI of $67,000.
[2020 Schedule M, lines 33 and 45](https://tax.wv.gov/Documents/TaxForms/2020/it140.pdf#page=3)
allows 35% ($5,950) plus $2,050 for the senior.
[2021 Schedule M, lines 32 and 45](https://tax.wv.gov/Documents/TaxForms/2021/it140.pdf#page=3)
allows 65% ($11,050), leaving no senior deduction. After two exemptions
Schedule I gives $1,575 plus 6% of the excess over $40,000 on $55,000
and $51,950 respectively. `src/49wv.for:193–201,207–217` uses the
full $17,000 in both years.
