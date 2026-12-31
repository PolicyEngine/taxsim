# Version numbers of past TAXSIM programs

Daniel Feenberg's TAXSIM programs from June 9, 2009 to December 3, 2026 have the
version numbers below, counted by
[the rules we use for new versions](VERSIONS.md#what-raises-each-number).
Version 1.0.0 is the first complete program NBER archived on its ftp server.
Anything older has a number that starts with 0.

Each date is the date of the saved file and links to its code. To find the
version of a program you saved, compare its code with the linked commit. The
date it prints is sometimes a day or two earlier, and in some older programs
it's off by weeks or years. Some programs print `compdate` instead of a date.
The [past versions](../README.md#past-versions) include 19 more copies, which
calculate the same as the version before them.

The first number rose 73 times. The tables say what changed each time and who
had to change something: anyone sending or reading **files** like the ones
described, or only people who set the **option**. In the other versions, we
found only additions, which raise the second number, and changes to what TAXSIM
calculates or prints for checking, which raise the third.
[What changed in past TAXSIM versions](history/README.md) describes the changes
in every version after 1.0.0 except 44.0.0, which starts the second set of
programs.

## 2026

| Version | Date | Affects | What changed |
|---|---|---|---|
| 74.0.1 | [December 3](https://github.com/PolicyEngine/taxsim/commit/b24d2c505a75) |  |  |
| 74.0.0 | [November 22](https://github.com/PolicyEngine/taxsim/commit/107c469c55e4) | Files | TAXSIM's shared routine for dividing a couple's income uses each spouse's unemployment pay only if the file has a `sui` column. Otherwise it gives each half, even if the file has `pui`. |
| 73.0.1 | [October 28](https://github.com/PolicyEngine/taxsim/commit/dedbf10199fe) |  |  |
| 73.0.0 | [October 22](https://github.com/PolicyEngine/taxsim/commit/15a5dc1a1e19) | Options | Option 7 no longer limits the child credit to $800 from 2024. |
| 72.0.0 | [October 1](https://github.com/PolicyEngine/taxsim/commit/792eb25866ed) | Files | When a file gives only `depx`, dependents count for the child care credit as if aged 10, with or without child care expenses. |
| 71.0.0 | [August 7](https://github.com/PolicyEngine/taxsim/commit/942f155db657) | Files | `pbusinc` and `sbusinc` are no longer subject to self-employment tax by default; they count for the net investment income tax. |
| 70.0.1 | [June 27](https://github.com/PolicyEngine/taxsim/commit/0e8c14dcbeaf) |  |  |
| 70.0.0 | [June 20](https://github.com/PolicyEngine/taxsim/commit/b54c7d14f141) | Options | Options 13 and 25 no longer change the federal EITC from 2024, and option 89 changes it only through income. |
| 69.0.2 | [May 15](https://github.com/PolicyEngine/taxsim/commit/fa3380b1ce28) |  |  |
| 69.0.1 | [April 29](https://github.com/PolicyEngine/taxsim/commit/530f3012001b) |  |  |
| 69.0.0 | [April 8](https://github.com/PolicyEngine/taxsim/commit/a5198f32d3ce) | Files | On a joint return, `page` is the taxpayer's age and `sage` the spouse's; the older of the two used to count as the taxpayer's. |
| 68.0.2 | [February 26](https://github.com/PolicyEngine/taxsim/commit/faa53152b107) |  |  |
| 68.0.1 | [February 20](https://github.com/PolicyEngine/taxsim/commit/1e651ee4b7bb) |  |  |
| 68.0.0 | [February 3](https://github.com/PolicyEngine/taxsim/commit/20b61c9ae3e5) | Files | When a file gives only `depx`, dependents count for the child care credit only if there are child care expenses. |

## 2025

| Version | Date | Affects | What changed |
|---|---|---|---|
| 67.0.1 | [October 19](https://github.com/PolicyEngine/taxsim/commit/febb16dc7555) |  |  |
| 67.0.0 | [October 15](https://github.com/PolicyEngine/taxsim/commit/81bc6388ee73) | Files | TAXSIM taxes a single filer with dependents as head of household again, even if all of them are 19 or older. |
| 66.0.0 | [October 10](https://github.com/PolicyEngine/taxsim/commit/1b39751ac1f9) | Files | A blank field is zero; it used to keep the value from the row before it. |
| 65.0.0 | [September 1](https://github.com/PolicyEngine/taxsim/commit/9496b4eba8c6) | Options | Option 51 value 3 no longer resets the choice of deduction, so a row can keep the choice of the row before it. |
| 64.0.0 | [August 27](https://github.com/PolicyEngine/taxsim/commit/edc90834e380) | Files | When every age of a dependent is zero, all dependents can count as children. |
| 63.0.0 | [July 26](https://github.com/PolicyEngine/taxsim/commit/434dc074259b) | Files | TAXSIM takes a missing or zero age as 40. On a joint return with only one age, that age is the taxpayer's and the spouse's is 40. |
| 62.0.3 | [June 26](https://github.com/PolicyEngine/taxsim/commit/e6d473ae8fbb) |  |  |
| 62.0.2 | [June 22](https://github.com/PolicyEngine/taxsim/commit/6e18bf6772aa) |  |  |
| 62.0.1 | [June 19](https://github.com/PolicyEngine/taxsim/commit/501c3c1b17d5) |  |  |
| 62.0.0 | [June 14](https://github.com/PolicyEngine/taxsim/commit/882fefb4276e) | Files | Column `v23` of the full results is named `rsv`. |
| 61.0.0 | [June 7](https://github.com/PolicyEngine/taxsim/commit/f76b82c16fd8) | Files | TAXSIM stops on `idtl` values 3, 4 and 6 to 12. |
| 60.0.0 | [May 8](https://github.com/PolicyEngine/taxsim/commit/8e6a070fef36) | Options | TAXSIM stops when it figures a Colorado or Montana rebate with option 90 above 0 or option 27 at 3 or more. |
| 59.0.0 | [May 1](https://github.com/PolicyEngine/taxsim/commit/e257fe3a0f4d) | Files | TAXSIM skips a line that starts with two dashes; such a line used to end the input. |
| 58.0.0 | [March 21](https://github.com/PolicyEngine/taxsim/commit/e202c11a390e) | Files | `statefip=56`, Wyoming, selects no state. |
| 57.0.0 | [January 31](https://github.com/PolicyEngine/taxsim/commit/9ccb8c7be171) | Files | TAXSIM stops on a file with both `age1` and `dep13`. |
| 56.0.3 | [January 22](https://github.com/PolicyEngine/taxsim/commit/0a3451921780) |  |  |
| 56.0.2 | [January 14](https://github.com/PolicyEngine/taxsim/commit/b9dc75736b85) |  |  |
| 56.0.1 | [January 7](https://github.com/PolicyEngine/taxsim/commit/3e72ec3f903e) |  |  |

## 2024

| Version | Date | Affects | What changed |
|---|---|---|---|
| 56.0.0 | [December 29](https://github.com/PolicyEngine/taxsim/commit/1980f0d78d78) | Options | Option 30 no longer turns off the rebates that state routines subtract, such as Montana's and South Carolina's. |
| 55.0.0 | [December 18](https://github.com/PolicyEngine/taxsim/commit/41163bcbdb90) | Files | TAXSIM stops on a state return for a year before 1977; it used to give a warning and results. |
| 54.1.2 | [November 6](https://github.com/PolicyEngine/taxsim/commit/d422e4b973c7) |  |  |
| 54.1.1 | [November 2](https://github.com/PolicyEngine/taxsim/commit/2c07d5514051) |  |  |
| 54.1.0 | [October 20](https://github.com/PolicyEngine/taxsim/commit/a4a18f927929) |  |  |
| 54.0.2 | [October 15](https://github.com/PolicyEngine/taxsim/commit/a3b9ec56060b) |  |  |
| 54.0.1 | [October 12](https://github.com/PolicyEngine/taxsim/commit/bf75d9b277eb) |  |  |
| 54.0.0 | [October 9](https://github.com/PolicyEngine/taxsim/commit/a8eb62005f4d) | Options | Option 88 no longer turns on the state calculations that go with `mrh`. |
| 53.2.1 | [October 6](https://github.com/PolicyEngine/taxsim/commit/1733213e36a3) |  |  |
| 53.2.0 | [September 30](https://github.com/PolicyEngine/taxsim/commit/d41b2e4dd483) |  |  |
| 53.1.0 | [September 10](https://github.com/PolicyEngine/taxsim/commit/45d4a1cbc8ed) |  |  |
| 53.0.0 | [September 7](https://github.com/PolicyEngine/taxsim/commit/ab6ea11aeeb6) | Files | A block of tax parameters starts with `&params`; it used to start with `$params`. |
| 52.0.0 | [August 31](https://github.com/PolicyEngine/taxsim/commit/d137305e9546) | Files | A state's FIPS code goes in `statefip`; `age6` used to work as a second state column. |
| 51.0.2 | [August 3](https://github.com/PolicyEngine/taxsim/commit/2d0492444a07) |  |  |
| 51.0.1 | [July 30](https://github.com/PolicyEngine/taxsim/commit/b922f83aa9f2) |  |  |
| 51.0.0 | [July 25](https://github.com/PolicyEngine/taxsim/commit/d615c32942ee) | Options | Option 88 no longer selects tax table amounts in one of its three lookups when its value is 2 or more. |
| 50.1.0 | [July 2](https://github.com/PolicyEngine/taxsim/commit/482e6b8b6d7c) |  |  |
| 50.0.2 | [June 30](https://github.com/PolicyEngine/taxsim/commit/bc38c99576db) |  |  |
| 50.0.1 | [June 27](https://github.com/PolicyEngine/taxsim/commit/830617fbe083) |  |  |
| 50.0.0 | [June 21](https://github.com/PolicyEngine/taxsim/commit/e0dfc924a89b) | Files | Columns 46 to 52 are ages of dependents, and self-employment income moves from 46 and 47 to 53 and 54. TAXSIM still also reads column 48 as the state's FIPS code. |
| 49.0.0 | [March 30](https://github.com/PolicyEngine/taxsim/commit/43430d37d0a2) | Files | Column 25, `otheritem`, is the motor vehicle tax that 2009 and 2010 returns deduct; it was personal property tax. |
| 48.0.1 | [January 27](https://github.com/PolicyEngine/taxsim/commit/31e27f367b3f) |  |  |
| 48.0.0 | [January 23](https://github.com/PolicyEngine/taxsim/commit/6e6142cbf365) | Files | TAXSIM stops on `idtl` values such as 1 and 3. |
| 47.0.0 | [January 18](https://github.com/PolicyEngine/taxsim/commit/6df958973f0b) | Files | Columns `v44` and `v45` of the full results are named `niit` and `addmed`. |

## 2023

| Version | Date | Affects | What changed |
|---|---|---|---|
| 46.0.2 | [December 1](https://github.com/PolicyEngine/taxsim/commit/16b317719450) |  |  |
| 46.0.1 | [November 29](https://github.com/PolicyEngine/taxsim/commit/6fd896024c06) |  |  |
| 46.0.0 | [November 27](https://github.com/PolicyEngine/taxsim/commit/7ecbebc19be5) | Files | The full results lose a credits column that repeated the FICA amount. |
| 45.0.0 | [October 26](https://github.com/PolicyEngine/taxsim/commit/6c78a21f9d74) | Files | When a file gives both ages and `dep13`, `dep17` or `dep18`, TAXSIM uses the ages. |
| 44.0.0 | [January 9](https://github.com/PolicyEngine/taxsim/commit/c6f1ee95bcb7) | Files | TAXSIM stops on a file without column names. |

## 2021

| Version | Date | Affects | What changed |
|---|---|---|---|
| 43.0.3 | [September 20](https://github.com/PolicyEngine/taxsim/commit/9c5fb7df5e6e) |  |  |

## 2020

| Version | Date | Affects | What changed |
|---|---|---|---|
| 43.0.2 | [August 7](https://github.com/PolicyEngine/taxsim/commit/b4b0d4b55c44) |  |  |

## 2019

| Version | Date | Affects | What changed |
|---|---|---|---|
| 43.0.1 | [January 16](https://github.com/PolicyEngine/taxsim/commit/9a0c5a84c655) |  |  |

## 2018

| Version | Date | Affects | What changed |
|---|---|---|---|
| 43.0.0 | [December 19](https://github.com/PolicyEngine/taxsim/commit/417d70d9cf04) | Files | TAXSIM taxes marital status 1 with dependents as head of household again. |
| 42.0.0 | [September 18](https://github.com/PolicyEngine/taxsim/commit/a4aa609264da) | Files | From 1987, a value below 99 in column 19 is the number of children for the federal EITC, up to the credit's limit; all dependents used to count. |
| 41.0.1 | [September 17](https://github.com/PolicyEngine/taxsim/commit/fd48ef9b560f) |  |  |
| 41.0.0 | [September 5](https://github.com/PolicyEngine/taxsim/commit/31bc629590ba) | Files | TAXSIM taxes marital statuses 1 and 3 with dependents as married filing separately; it used head of household. |
| 40.0.2 | [June 29](https://github.com/PolicyEngine/taxsim/commit/95a190d04109) |  |  |
| 40.0.1 | [June 28](https://github.com/PolicyEngine/taxsim/commit/8d5738d0f341) |  |  |
| 40.0.0 | [April 6](https://github.com/PolicyEngine/taxsim/commit/739942391ae6) | Options | Option 18 no longer changes the top rates for 1997–2000. |
| 39.1.1 | [March 26](https://github.com/PolicyEngine/taxsim/commit/893f6dfa987c) |  |  |
| 39.1.0 | [March 8](https://github.com/PolicyEngine/taxsim/commit/20a63ef8f391) |  |  |
| 39.0.0 | [February 27](https://github.com/PolicyEngine/taxsim/commit/c9a6263878ff) | Files | At `idtl` 0 and 2, results have fixed widths, with no space needed between the ID, year and state; spaces used to separate every field. |

## 2017

| Version | Date | Affects | What changed |
|---|---|---|---|
| 38.1.3 | [October 23](https://github.com/PolicyEngine/taxsim/commit/e1b7f71616a0) |  |  |
| 38.1.2 | [October 10](https://github.com/PolicyEngine/taxsim/commit/0479cf48e2fd) |  |  |
| 38.1.1 | [October 8](https://github.com/PolicyEngine/taxsim/commit/62199ee794ce) |  |  |
| 38.1.0 | [September 2](https://github.com/PolicyEngine/taxsim/commit/53b74ab7c672) |  |  |
| 38.0.1 | [August 23](https://github.com/PolicyEngine/taxsim/commit/d075cf046f24) |  |  |
| 38.0.0 | [July 8](https://github.com/PolicyEngine/taxsim/commit/29bba52f76bb) | Files | Column 30 of the full results, household income, includes other property income. |
| 37.0.2 | [June 14](https://github.com/PolicyEngine/taxsim/commit/62731f6db4db) |  |  |
| 37.0.1 | [June 13](https://github.com/PolicyEngine/taxsim/commit/d16ec8150fe3) |  |  |
| 37.0.0 | [June 3](https://github.com/PolicyEngine/taxsim/commit/2fb244d2a8c3) | Files | TAXSIM stops on a request for the detailed printout (`idtl=5`) with `mtr=0`. |
| 36.3.2 | [May 25](https://github.com/PolicyEngine/taxsim/commit/ab94b48d6266) |  |  |
| 36.3.1 | [May 23](https://github.com/PolicyEngine/taxsim/commit/0a000ae6ff0b) |  |  |
| 36.3.0 | [May 22](https://github.com/PolicyEngine/taxsim/commit/18b5e234e624) |  |  |
| 36.2.0 | [March 28](https://github.com/PolicyEngine/taxsim/commit/cc3b0d79fb50) |  |  |
| 36.1.0 | [March 18](https://github.com/PolicyEngine/taxsim/commit/674e2534a963) |  |  |
| 36.0.3 | [March 2](https://github.com/PolicyEngine/taxsim/commit/65806571ff87) |  |  |
| 36.0.2 | [February 24](https://github.com/PolicyEngine/taxsim/commit/2f6dd1bbc002) |  |  |
| 36.0.1 | [January 26](https://github.com/PolicyEngine/taxsim/commit/ab87445da06f) |  |  |
| 36.0.0 | [January 25](https://github.com/PolicyEngine/taxsim/commit/1ccdab1fdcc9) | Files | TAXSIM taxes marital status 1 with dependents as head of household; it used single. |

## 2016

| Version | Date | Affects | What changed |
|---|---|---|---|
| 35.0.0 | [October 21](https://github.com/PolicyEngine/taxsim/commit/164f11057e34) | Files | The digits of column 19 above its last four give the number of children under 13, and the tenths digit is ignored. |
| 34.0.0 | [September 14](https://github.com/PolicyEngine/taxsim/commit/5b157b2a4f5a) | Options | TAXSIM stops if the input file sets an option. |
| 33.2.0 | [September 8](https://github.com/PolicyEngine/taxsim/commit/14ce5739dd80) |  |  |
| 33.1.8 | [September 7](https://github.com/PolicyEngine/taxsim/commit/d9d6da5d4ce6) |  |  |
| 33.1.7 | [September 6](https://github.com/PolicyEngine/taxsim/commit/43de16e44b92) |  |  |
| 33.1.6 | [August 31](https://github.com/PolicyEngine/taxsim/commit/0555ef309930) |  |  |
| 33.1.5 | [August 29](https://github.com/PolicyEngine/taxsim/commit/e32a1770dd65) |  |  |
| 33.1.4 | [August 25](https://github.com/PolicyEngine/taxsim/commit/594c77b3dbdd) |  |  |
| 33.1.3 | [August 24](https://github.com/PolicyEngine/taxsim/commit/5b262feb46fa) |  |  |
| 33.1.2 | [August 9](https://github.com/PolicyEngine/taxsim/commit/c7809eee8d9c) |  |  |
| 33.1.1 | [August 3](https://github.com/PolicyEngine/taxsim/commit/d9e7e51c3480) |  |  |
| 33.1.0 | [July 18](https://github.com/PolicyEngine/taxsim/commit/2e4f5bbfc72d) |  |  |
| 33.0.0 | [May 27](https://github.com/PolicyEngine/taxsim/commit/53fcac291b7c) | Files | Column 10 counts as Schedule E income and leaves household income. |
| 32.0.6 | [March 8](https://github.com/PolicyEngine/taxsim/commit/57465adb726c) |  |  |
| 32.0.5 | [March 7](https://github.com/PolicyEngine/taxsim/commit/0ef1b5a60bb0) |  |  |
| 32.0.4 | [February 25](https://github.com/PolicyEngine/taxsim/commit/4fa57e6c8f13) |  |  |
| 32.0.3 | [February 24](https://github.com/PolicyEngine/taxsim/commit/092764ce7dee) |  |  |
| 32.0.2 | [February 17](https://github.com/PolicyEngine/taxsim/commit/f9406200dc29) |  |  |
| 32.0.1 | [February 16](https://github.com/PolicyEngine/taxsim/commit/76be7eed4480) |  |  |
| 32.0.0 | [February 11](https://github.com/PolicyEngine/taxsim/commit/abc7dcc07342) | Files | TAXSIM taxes a head of household with no dependents as single. |

## 2015

| Version | Date | Affects | What changed |
|---|---|---|---|
| 31.1.3 | [December 23](https://github.com/PolicyEngine/taxsim/commit/23a222060995) |  |  |
| 31.1.2 | [December 10](https://github.com/PolicyEngine/taxsim/commit/0f71cf0eb6dd) |  |  |
| 31.1.1 | [December 7](https://github.com/PolicyEngine/taxsim/commit/5cfa049967ed) |  |  |
| 31.1.0 | [November 6](https://github.com/PolicyEngine/taxsim/commit/cf06155f08a1) |  |  |
| 31.0.1 | [September 1](https://github.com/PolicyEngine/taxsim/commit/b5c3e8d987cd) |  |  |
| 31.0.0 | [August 13](https://github.com/PolicyEngine/taxsim/commit/8b42ffb9c574) | Files | TAXSIM stops on a North Carolina return for 1976; it used to give zero state tax. |
| 30.2.1 | [July 17](https://github.com/PolicyEngine/taxsim/commit/3f9e105c503d) |  |  |
| 30.2.0 | [July 16](https://github.com/PolicyEngine/taxsim/commit/ea11bebf1c7a) |  |  |
| 30.1.0 | [April 20](https://github.com/PolicyEngine/taxsim/commit/dbaef5aeeed4) |  |  |
| 30.0.0 | [March 24](https://github.com/PolicyEngine/taxsim/commit/d9c6b5963fa8) | Options | Option 44 no longer switches the income limits of the American Opportunity Credit; it still switches the refundable part. The input file has no column for tuition. |
| 29.0.0 | [March 20](https://github.com/PolicyEngine/taxsim/commit/35ed5315010c) | Files | The ID in the results goes back to its shortest width, which moves the fields after it. |
| 28.0.2 | [March 12](https://github.com/PolicyEngine/taxsim/commit/45db4dce0d90) |  |  |
| 28.0.1 | [March 10](https://github.com/PolicyEngine/taxsim/commit/590f32198bee) |  |  |
| 28.0.0 | [March 5](https://github.com/PolicyEngine/taxsim/commit/406187441d44) | Options | Option 4 no longer changes a couple's standard deduction from 2014. |
| 27.0.0 | [January 18](https://github.com/PolicyEngine/taxsim/commit/df4f74d0efbc) | Files | At `idtl` 0 and 2, the ID is 14 characters wide, which moves the fields after it. |

## 2014

| Version | Date | Affects | What changed |
|---|---|---|---|
| 26.1.4 | [November 19](https://github.com/PolicyEngine/taxsim/commit/3ff3c7096572) |  |  |
| 26.1.3 | [November 12](https://github.com/PolicyEngine/taxsim/commit/015a8d7350ea) |  |  |
| 26.1.2 | [November 2](https://github.com/PolicyEngine/taxsim/commit/a7f47aa01b35) |  |  |
| 26.1.1 | [October 23](https://github.com/PolicyEngine/taxsim/commit/f42645b712f9) |  |  |
| 26.1.0 | [October 22](https://github.com/PolicyEngine/taxsim/commit/afd690e05c8c) |  |  |
| 26.0.0 | [September 10](https://github.com/PolicyEngine/taxsim/commit/842279a7f8fb) | Files | TAXSIM stops on a head of household with no dependents. |
| 25.0.0 | [August 19](https://github.com/PolicyEngine/taxsim/commit/ca08a28a6f8d) | Options | Option 9 no longer selects the 2012 brackets for 2013 on. |
| 24.0.3 | [May 31](https://github.com/PolicyEngine/taxsim/commit/996bacf74f43) |  |  |

## 2013

| Version | Date | Affects | What changed |
|---|---|---|---|
| 24.0.2 | [November 19](https://github.com/PolicyEngine/taxsim/commit/55d83ecc6495) |  |  |
| 24.0.1 | [November 5](https://github.com/PolicyEngine/taxsim/commit/516cc8dd23b2) |  |  |
| 24.0.0 | [October 25](https://github.com/PolicyEngine/taxsim/commit/e157528d9840) | Options | Option 15 set to 0.5 halves the nonrefundable child credit, and from 2001 halves the refundable credit figured from what's left; any value but 0 used to remove the nonrefundable credit. |
| 23.2.0 | [September 19](https://github.com/PolicyEngine/taxsim/commit/6058384f34e7) |  |  |
| 23.1.1 | [July 29](https://github.com/PolicyEngine/taxsim/commit/5b10e0da4f48) |  |  |
| 23.1.0 | [April 22](https://github.com/PolicyEngine/taxsim/commit/f4e3414f4af2) |  |  |
| 23.0.1 | [April 9](https://github.com/PolicyEngine/taxsim/commit/ed55fb69b2bb) |  |  |
| 23.0.0 | [April 2](https://github.com/PolicyEngine/taxsim/commit/457191d953cb) | Options | Option 1 no longer decides whether dividends get capital gains rates in 2013. |

## 2012

| Version | Date | Affects | What changed |
|---|---|---|---|
| 22.0.0 | [December 15](https://github.com/PolicyEngine/taxsim/commit/55fdf662eee5) | Options | Option 14 set to 2 keeps personal exemptions and turns off their phaseout from 1997; any value but 0 used to remove the exemptions. |
| 21.2.1 | [December 14](https://github.com/PolicyEngine/taxsim/commit/ff2dfce1f2f6) |  |  |
| 21.2.0 | [November 13](https://github.com/PolicyEngine/taxsim/commit/11aa70eb68b0) |  |  |
| 21.1.1 | [October 8](https://github.com/PolicyEngine/taxsim/commit/66c43b88ac08) |  |  |
| 21.1.0 | [October 4](https://github.com/PolicyEngine/taxsim/commit/7243a8e093f1) |  |  |
| 21.0.0 | [July 31](https://github.com/PolicyEngine/taxsim/commit/c791958a8c7b) | Files | TAXSIM stops on marital status codes 0, 5 and 6. |
| 20.0.3 | [June 6](https://github.com/PolicyEngine/taxsim/commit/b450c8d3e5cf) |  |  |
| 20.0.2 | [June 4](https://github.com/PolicyEngine/taxsim/commit/0af3f41f146f) |  |  |
| 20.0.1 | [June 1](https://github.com/PolicyEngine/taxsim/commit/29b64588106f) |  |  |
| 20.0.0 | [May 30](https://github.com/PolicyEngine/taxsim/commit/7f2cf9aa151e) | Options | Option 3 no longer turns off the 2013 limit on itemized deductions; option 8 does. |
| 19.0.4 | [April 24](https://github.com/PolicyEngine/taxsim/commit/80349bd8fef5) |  |  |
| 19.0.3 | [April 20](https://github.com/PolicyEngine/taxsim/commit/88d74fa8f41f) |  |  |
| 19.0.2 | [April 6](https://github.com/PolicyEngine/taxsim/commit/fa7262b0c789) |  |  |
| 19.0.1 | [April 2](https://github.com/PolicyEngine/taxsim/commit/948bc8a8115b) |  |  |
| 19.0.0 | [March 30](https://github.com/PolicyEngine/taxsim/commit/d1449259bb12) | Files | Column 13 counts as tax-exempt interest again, including for taxable Social Security from 1987. |
| 18.1.5 | [March 6](https://github.com/PolicyEngine/taxsim/commit/de56b1fb9306) |  |  |
| 18.1.4 | [February 22](https://github.com/PolicyEngine/taxsim/commit/5ee7cad3b260) |  |  |
| 18.1.3 | [February 16](https://github.com/PolicyEngine/taxsim/commit/da2fd20daffa) |  |  |
| 18.1.2 | [January 31](https://github.com/PolicyEngine/taxsim/commit/d9108bfc97d0) |  |  |
| 18.1.1 | [January 29](https://github.com/PolicyEngine/taxsim/commit/3d4f34094c5c) |  |  |
| 18.1.0 | [January 25](https://github.com/PolicyEngine/taxsim/commit/cbfec957d050) |  |  |
| 18.0.0 | [January 22](https://github.com/PolicyEngine/taxsim/commit/570138366b0e) | Files | At `idtl` 0 and 2, results are separated by spaces, with no fixed widths. |

## 2011

| Version | Date | Affects | What changed |
|---|---|---|---|
| 17.0.1 | [December 24](https://github.com/PolicyEngine/taxsim/commit/e9fe1e78cf75) |  |  |
| 17.0.0 | [November 4](https://github.com/PolicyEngine/taxsim/commit/a5d4ec1a131c) | Files | When a return for 1987–2013 itemizes, deductions in column 16 are added back for the AMT; they weren't before. |
| 16.0.0 | [November 2](https://github.com/PolicyEngine/taxsim/commit/3eee3db4a5c7) | Files | The number of children under 13 in column 19 limits child care expenses again, unless it's zero. |
| 15.0.0 | [November 1](https://github.com/PolicyEngine/taxsim/commit/9061d3f7374c) | Files | The number of children under 13 in column 19 no longer limits child care expenses. |
| 14.0.0 | [October 21](https://github.com/PolicyEngine/taxsim/commit/a9156c4b60c8) | Options | Option 45 caps federal bracket rates for 2005 and 2009–13, all but the last three rates when option 9 sets the 2013 brackets; it replaced the rates of some upper brackets. |
| 13.0.0 | [September 29](https://github.com/PolicyEngine/taxsim/commit/c4daf7ebc678) | Files | With child care expenses, one decimal digit in column 19 gives the number of children under 13. If it's zero, the number of dependents limits the expenses. |
| 12.1.2 | [August 25](https://github.com/PolicyEngine/taxsim/commit/f9c3fbca2290) |  |  |
| 12.1.1 | [August 17](https://github.com/PolicyEngine/taxsim/commit/667759c82615) |  |  |
| 12.1.0 | [July 1](https://github.com/PolicyEngine/taxsim/commit/636c3352f8bf) |  |  |
| 12.0.1 | [April 15](https://github.com/PolicyEngine/taxsim/commit/cf3edaf0a591) |  |  |
| 12.0.0 | [April 14](https://github.com/PolicyEngine/taxsim/commit/41f3c97cb983) | Options | Option 1 no longer decides whether dividends get capital gains rates in 2011 and 2012. |
| 11.0.1 | [March 10](https://github.com/PolicyEngine/taxsim/commit/d69a4acb173e) |  |  |
| 11.0.0 | [March 9](https://github.com/PolicyEngine/taxsim/commit/9fe837a010cf) | Files | Column 13 counts only in household income; it also counted as tax-exempt interest. |
| 10.0.0 | [February 3](https://github.com/PolicyEngine/taxsim/commit/c15ba4543c43) | Options | Option 6 no longer switches the refundable child credit's earnings formula in 2011 and 2012. |

## 2010

| Version | Date | Affects | What changed |
|---|---|---|---|
| 9.0.0 | [December 2](https://github.com/PolicyEngine/taxsim/commit/113db620f6c1) | Files | TAXSIM stops when the number of dependents isn't whole. |
| 8.0.3 | [November 30](https://github.com/PolicyEngine/taxsim/commit/f84a7accb362) |  |  |
| 8.0.2 | [November 29](https://github.com/PolicyEngine/taxsim/commit/8c3ce606ca0f) |  |  |
| 8.0.1 | [November 27](https://github.com/PolicyEngine/taxsim/commit/c65a73dab0b8) |  |  |
| 8.0.0 | [November 23](https://github.com/PolicyEngine/taxsim/commit/96dfbfa50a44) | Options | Option 1 no longer decides whether dividends get capital gains rates in 2009 and 2010. |
| 7.2.0 | [November 15](https://github.com/PolicyEngine/taxsim/commit/1e44b1d27c97) |  |  |
| 7.1.0 | [November 9](https://github.com/PolicyEngine/taxsim/commit/cf856a3c467f) |  |  |
| 7.0.1 | [October 19](https://github.com/PolicyEngine/taxsim/commit/13f50727f9ad) |  |  |
| 7.0.0 | [September 16](https://github.com/PolicyEngine/taxsim/commit/9b4ef47b51bf) | Options | Option 51 values 1 and 2 also change the 2011 brackets. |
| 6.0.0 | [June 2](https://github.com/PolicyEngine/taxsim/commit/a26ff589572c) | Options | Option 51 no longer forces the federal choice of deduction for 1960–78. |
| 5.0.0 | [May 25](https://github.com/PolicyEngine/taxsim/commit/071dfc0b03f8) | Files | Column 28 of the full results is income tax before credits; it was after credits. |
| 4.0.0 | [March 18](https://github.com/PolicyEngine/taxsim/commit/61459d09cd6c) | Options | Option 46 raises the top two or three federal rates, depending on the year and option 9; it raised only one. |
| 3.1.0 | [February 18](https://github.com/PolicyEngine/taxsim/commit/c8b569a2c6e6) |  |  |
| 3.0.1 | [February 2](https://github.com/PolicyEngine/taxsim/commit/ebda9d348cdb) |  |  |
| 3.0.0 | [January 26](https://github.com/PolicyEngine/taxsim/commit/260052b3b4ac) | Options | Option 44 no longer turns off the higher 2009 AMT exemption. |

## 2009

| Version | Date | Affects | What changed |
|---|---|---|---|
| 2.2.1 | [December 23](https://github.com/PolicyEngine/taxsim/commit/777db9b85ded) |  |  |
| 2.2.0 | [December 3](https://github.com/PolicyEngine/taxsim/commit/0a62ec606211) |  |  |
| 2.1.1 | [December 1](https://github.com/PolicyEngine/taxsim/commit/c16b54445e1b) |  |  |
| 2.1.0 | [November 24](https://github.com/PolicyEngine/taxsim/commit/e7ca4e96b006) |  |  |
| 2.0.2 | [September 3](https://github.com/PolicyEngine/taxsim/commit/b29ac7c4a2a0) |  |  |
| 2.0.1 | [August 31](https://github.com/PolicyEngine/taxsim/commit/24b2da5a3482) |  |  |
| 2.0.0 | [July 16](https://github.com/PolicyEngine/taxsim/commit/ea3dab601ed7) | Files | TAXSIM stops on a state return for 1976 or 2009; it used to give a warning and results. |
| 1.0.0 | [June 9](https://github.com/PolicyEngine/taxsim/commit/57ff9f59ee63) |  |  |
