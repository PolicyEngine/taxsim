# What changed in past TAXSIM versions

These pages say what changed in the results, inputs, options and output of
200 versions of TAXSIM that Daniel Feenberg saved from July 16, 2009 to
December 3, 2026. Each heading gives the version's number, which
[Versions and releases](../VERSIONS.md) explains, and the date of its file.

| Year | Versions | Entries |
|---|---:|---:|
| [2026](2026.md) | 14 | 1,049 |
| [2025](2025.md) | 18 | 511 |
| [2024](2024.md) | 24 | 685 |
| [2023](2023.md) | 4 | 294 |
| [2021](2021.md) | 1 | 1 |
| [2020](2020.md) | 1 | 1 |
| [2019](2019.md) | 1 | 1 |
| [2018](2018.md) | 10 | 83 |
| [2017](2017.md) | 18 | 212 |
| [2016](2016.md) | 20 | 160 |
| [2015](2015.md) | 15 | 144 |
| [2014](2014.md) | 8 | 123 |
| [2013](2013.md) | 8 | 201 |
| [2012](2012.md) | 22 | 264 |
| [2011](2011.md) | 14 | 288 |
| [2010](2010.md) | 15 | 234 |
| [2009](2009.md) | 7 | 167 |

## Reading an entry

- The years in bold are the tax years the change covers.
- **[interface]** marks a change to which inputs or options TAXSIM accepts, what
  they mean, or the output's columns or layout.
- An entry describes what TAXSIM calculates, which can differ from the law.
- A "projected" amount, rate or schedule is what a version's rules give for a year
  after the last one it covers. Most carry the last year's rules forward and raise
  dollar amounts by an inflation index. When an entry replaces a projected amount, that
  amount comes from the version before. The code can already hold figures for a
  later year that it didn't use yet.
- In "from A to B", A is the amount the version before had for that year. If it had
  none, A is its amount for the latest year it had.
- Some versions hold rules for tax years they don't accept yet. Their first entry
  says so and names the version that first accepts those years.

The link above the entries shows the code changes and leaves out changes in
spacing. GitHub can't show the 6 largest comparisons, so those versions give a
`git diff` command instead.

## Accuracy

We wrote the entries by comparing the code of each version with the one before
it. We then checked a sample of 168 entries against the code, and at least 4
described their change wrongly, for example by giving a rule the version before
already had as new. We corrected those, but expect a few wrong entries in every
hundred. If your work depends on an entry, read the code changes linked above it.

## Where the versions come from

| Dates | Branch | Copies |
|---|---|---|
| June 2009 to September 2021 | [`history/ftp`](https://github.com/PolicyEngine/taxsim/tree/history/ftp) | Complete programs from NBER's ftp server |
| January 2023 to December 2026 | [`history/taxsimtest`](https://github.com/PolicyEngine/taxsim/tree/history/taxsimtest) | One TAXSIM-35, then Daniel Feenberg's test version |

We have no complete program from between those two sets. The first comparison for
2023 runs from the January 9 copy to the October 26 one.
