# Rhode Island pension subtraction, 2017–21

Schedule M allows up to $15,000 per eligible recipient. The RI-1040
resident instructions give these dates for reaching full retirement age.

| Tax year | Schedule M instructions | Born on or before |
|---|---|---|
| 2017 | [Line 1v, p. I-7][17] | January 1, 1952 |
| 2018 | [Line 1v, p. I-8][18] | January 1, 1953 |
| 2019 | [Line 1v, pp. I-8–9][19] | January 1, 1954 |
| 2020 | [Line 1u, p. I-9][20] | January 1, 1955 |
| 2021 | [Line 1u, pp. I-8–9][21] | November 1, 1955 |

TAXSIM checks each year-end age separately. A missing age cannot qualify.
The cutoff is 66 through 2020 and 66 years 2 months in 2021. A whole age
of 66 in 2021 supplies no extra months by default or under option 88.
Option 30 assumes an early birthday and accepts 66. Without birth dates,
these conventions can miss qualifying birthdays or include late ones.

The [2021 pension guide, p. 12][guide] says the age test “applies to each
spouse.” TAXSIM receives one pension total. As in 2022–25, it assigns the
total to the sole eligible spouse or splits it equally if both qualify.
This can overstate the subtraction when actual payments differ.

For 2021, the [guide, p. 14][limits] gives a federal AGI limit of $87,225
for separate filers and $87,200 for single filers. The [statute, § 16,
44-30-12(c)(9)(i)][law] says “less than” and the guide says “below.”
Equality fails even though the resident instructions include it.

In [case 31](../tests/cases/ri-pension-age-2017-21.csv), $87,224 clears
the separate limit by $1. The [2021 rate schedule and worksheets, p. 1][rate]
give ($87,224 − $15,000 − $9,050 − $4,250) × 3.75% = $2,209.65.

[17]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2017/Income/2017-Resident-Instructions_v3.pdf#page=7
[18]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2018/Income/2018-Resident-Instructions_12072018.pdf#page=8
[19]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2019/Income/2019-Resident-Instructions_12052019.pdf#page=8
[20]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2020/Income/2020-Resident-Instructions_03282021.pdf#page=9
[21]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2021-12/2021-1040r-instructions.pdf#page=8
[guide]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-04/PUB_2022-01_pension_income_guide.pdf#page=12
[limits]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-04/PUB_2022-01_pension_income_guide.pdf#page=14
[law]: https://webserver.rilegislature.gov/PublicLaws/law16/law16142-13.htm
[rate]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2021-11/2021-tax-rate-and-worksheets.pdf
