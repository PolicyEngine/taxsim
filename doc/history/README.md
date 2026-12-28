# What changed in past TAXSIM versions

These pages say what changed in the results, inputs, options and output of
200 versions of TAXSIM that Daniel Feenberg saved from July 16, 2009 to
December 3, 2026.

| Year | Versions | Entries |
|---|---:|---:|
| [2026](2026.md) | 14 | 1,061 |
| [2025](2025.md) | 18 | 524 |
| [2024](2024.md) | 24 | 687 |
| [2023](2023.md) | 4 | 295 |
| [2021](2021.md) | 1 | 1 |
| [2020](2020.md) | 1 | 1 |
| [2019](2019.md) | 1 | 1 |
| [2018](2018.md) | 10 | 90 |
| [2017](2017.md) | 18 | 204 |
| [2016](2016.md) | 20 | 158 |
| [2015](2015.md) | 15 | 141 |
| [2014](2014.md) | 8 | 122 |
| [2013](2013.md) | 8 | 202 |
| [2012](2012.md) | 22 | 267 |
| [2011](2011.md) | 14 | 286 |
| [2010](2010.md) | 15 | 232 |
| [2009](2009.md) | 7 | 167 |

## Reading an entry

- The years in bold are the tax years the change covers. The date above the
  entries is the date of the file.
- **[interface]** marks a change to which inputs or options TAXSIM accepts, what
  they mean, or the output's columns or layout.
- An entry describes what TAXSIM calculates, which can differ from the law.

We compared the code of each version with the one before it, and we haven't run
the old versions. The link above the entries shows the code changes and leaves
out changes in spacing. GitHub can't show the 6 largest comparisons, so those
versions give a `git diff` command instead.

## Where the versions come from

| Dates | Branch | Copies |
|---|---|---|
| June 2009 to September 2021 | [`history/ftp`](https://github.com/PolicyEngine/taxsim/tree/history/ftp) | Complete programs from NBER's ftp server |
| January 2023 to December 2026 | [`history/taxsimtest`](https://github.com/PolicyEngine/taxsim/tree/history/taxsimtest) | One TAXSIM-35, then Daniel Feenberg's test version |

We have no complete program from between those two sets. The first comparison for
2023 runs from the January 9 copy to the October 26 one.
