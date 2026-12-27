# Rhode Island's Social Security subtraction

Each year links to the Rhode Island Division of Taxation's **Taxable Social
Security Income Worksheet**, PDF p. 1. Line 5 asks whether either filer was
“born on or before” the date shown. Lines 6–7 require federal AGI **before**
state modifications to be “less than” the filing status amount. Equality
disqualifies the return in both modes. The last column gives line 13 for
eligible returns. Otherwise the subtraction is zero.

| Year | Born by | TAXSIM age at Dec 31 | Federal AGI | Single or head of household | Married separately | Joint or qualifying widow(er) | Subtraction |
|---|---|---|---|---:|---:|---:|---|
| [2016][16] | Jan 1, 1951 | 66 | < | $80,000 | $80,000 | $100,000 | 1040 line 20b × share |
| [2017][17] | Jan 1, 1952 | 66 | < | $81,575 | $81,575 | $101,950 | 1040 line 20b × share |
| [2018][18] | Jan 1, 1953 | 66 | < | $83,550 | $83,550 | $104,450 | 1040 line 5b × share |
| [2019][19] | Jan 1, 1954 | 66 | < | $85,150 | $85,150 | $106,400 | 1040 line 5b × share |
| [2020][20] | Jan 1, 1955 | 66 | < | $86,350 | $86,375 | $107,950 | 1040 line 6b × share |
| [2021][21] | Nov 1, 1955 | 66 yr 2 mo | < | $88,950 | $88,975 | $111,200 | 1040 line 6b × share |
| [2022][22] | Sep 1, 1956 | 66 yr 4 mo | < | $95,800 | $95,800 | $119,750 | 1040 line 6b × share |
| [2023][23] | Jul 1, 1957 | 66 yr 6 mo | < | $101,000 | $101,025 | $126,250 | 1040 line 6b × share |
| [2024][24] | May 1, 1958 | 66 yr 8 mo | < | $104,200 | $104,225 | $130,250 | 1040 line 6b × share |
| [2025][25] | Mar 1, 1959 | 66 yr 10 mo | < | $107,000 | $107,000 | $133,750 | 1040 line 6b × share |

**Ages.** TAXSIM compares each year-end age (`page`, and `sage` on a joint
return) with the age in the table, counting fractional years. It assumes
no extra months beyond the age supplied. This can miss eligible birthdays
in the cutoff year, including January 1. A whole age of 65 fails in every
year, and 67 qualifies. A whole age of 66 qualifies in 2016–21. In 2021 the
law takes people born by November 1, 1955, ten of the twelve birth months. In
2022–25 a whole 66 fails by default, though people born early in the year
qualify: eight months in 2022, six in 2023, four in 2024 and two in 2025.
Option 30 passes ages of 66 and over in every year. A missing age cannot
establish eligibility.

**Share.** Lines 8–13 apply the eligible share to federally taxable Social
Security. An eligible individual or a couple who both qualify use 1.0000.
For one qualifying spouse, line 10 says “Divide line 9 by line 8” to get
that spouse's gross benefits as a fraction of the couple's gross benefits.
The CSV has only their combined `gssi`. TAXSIM assigns it all to the
qualifying spouse in either order, so the share is 1.0000. This overstates
the subtraction if the other spouse also receives benefits.

For example, [case 8](../tests/cases/ri-social-security.csv) has federal AGI
of $104,210 in 2024. That clears the separate-filer test by $15. Subtract
$17,000 of taxable benefits, the $10,575 separate standard deduction and one
$4,950 exemption. The [2024 rate schedule and worksheets, p. 1][rate24]
give $71,685 × 3.75% = $2,688.19. The printed table, which option 88 uses, gives $2,688.

[rate24]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2024-12/2024%20Tax%20Rate%20and%20Worksheets.pdf
[16]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2016/Income/Social-Security-Worksheet_11142016_b.pdf
[17]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2017/Income/Social-Security-Worksheet_b.pdf
[18]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2018/Income/SocialSecurityWorksheet_022019_b.pdf
[19]: https://tax.ri.gov/sites/g/files/xkgbur541/files/forms/2019/Income/Social-Security-Worksheet_b.pdf
[20]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-01/social-security-worksheet_b_3.pdf
[21]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-01/social-security-worksheet_b_0.pdf
[22]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2022-12/Social%20Security%20Worksheet_w.pdf
[23]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2023-12/Social%20Security%20Worksheet_w.pdf
[24]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2024-12/Social%20Security%20Worksheet_w.pdf
[25]: https://tax.ri.gov/sites/g/files/xkgbur541/files/2026-01/Social%20Security%20Worksheet_b.pdf
