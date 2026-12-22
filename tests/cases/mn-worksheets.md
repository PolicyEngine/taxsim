# Minnesota worksheet checks for #213 and #214

## Social Security

[Section 290.0132, subd. 26](https://www.revisor.mn.gov/statutes/2023/cite/290.0132#stat.290.0132.26)
has no minimum age. [Section 290.091, subd. 2](https://www.revisor.mn.gov/statutes/2025/cite/290.091#stat.290.091.2)
uses the same subtraction for AMT. The table gives the provisional income
threshold and maximum subtraction in dollars. From 2023 these are the
alternate method. The simplified method starts at the AGI amounts in the
last column, in the same filing order.

| DOR worksheet | Single or head | Joint or survivor | Separate | Simplified AGI |
|---|---:|---:|---:|---:|
| [2017 line 40](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m_17.pdf#page=9) | 60,200 / 3,500 | 77,000 / 4,500 | 38,500 / 2,250 | |
| [2018 line 37](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m_18.pdf#page=8) | 61,400 / 3,500 | 78,530 / 4,500 | 39,270 / 2,250 | |
| [2019 line 39](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m_19.pdf#page=8) | 61,080 / 4,020 | 78,180 / 5,150 | 39,090 / 2,575 | |
| [2020 line 39](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m_20.pdf#page=8) | 62,090 / 4,090 | 79,480 / 5,240 | 39,740 / 2,620 | |
| [2021 line 12](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m-21.pdf#page=4) | 62,710 / 4,130 | 80,270 / 5,290 | 40,135 / 2,645 | |
| [2022 line 12](https://www.revenue.state.mn.us/sites/default/files/2024-01/m1m-22.pdf#page=4) | 64,670 / 4,260 | 82,770 / 5,450 | 41,385 / 2,725 | |
| [2023 line 12](https://www.revenue.state.mn.us/sites/default/files/2024-04/m1m-23_0.pdf#page=4) | 69,250 / 4,560 | 88,630 / 5,840 | 44,315 / 2,920 | 78,000 / 100,000 / 50,000 |
| [2024 line 12](https://www.revenue.state.mn.us/sites/default/files/2025-11/m1m-24.pdf#page=4) | 69,250 / 4,560 | 88,630 / 5,840 | 44,315 / 2,920 | 82,190 / 105,380 / 52,690 |
| [2025 line 12](https://www.revenue.state.mn.us/sites/default/files/2026-07/m1m-25.pdf#page=4) | 69,250 / 4,560 | 88,630 / 5,840 | 44,315 / 2,920 | 84,490 / 108,320 / 54,160 |

In [row 4](mn-social-security.csv), federal AGI already reflects the
$2,543.32 self-employment adjustment. Provisional income is $50,456.68
− $17,000 + $10,000 = $43,456.68. The subtraction is $2,725 − 20% of
$2,071.68 = $2,310.66, leaving $33,896.02 taxable. TAXSIM has no separate
tax-exempt interest input. Rows 7–8 check that transfers have no effect.
Rows 22 and 28 have positive AMT below age 62. Row 30 gets $783 from
the alternate method after the simplified subtraction reaches zero.

## Separate schedules and deductions

- [1985 § 290.06, subd. 2c(c)–(d)](https://www.revisor.mn.gov/statutes/1985/cite/290/pdf#page=9)
  gives [row 11](mn-separate-schedules.csv) $389.20 after the $70 credit
  on $9,000. [Section 290.088](https://www.revisor.mn.gov/statutes/1985/cite/290/pdf#page=20)
  also allows deducting the current $1,020 federal tax. That election wins
  at $378.64 on $7,980. Row 14's gift lowers federal tax enough for the
  $389.20 election to win.
- [1986 § 290.089, subd. 3](https://www.revisor.mn.gov/statutes/1986/cite/290/pdf#page=34)
  rounds the separate cap from $1,244.40 to $1,200. The
  [1986 rates](https://www.lrl.mn.gov/docs/pre2003/other/870403.pdf#page=5)
  give row 12 $1,189.34 on $15,435.35 after the $73 credit.
- [1991 § 290.06, subds. 2c–2d](https://www.revisor.mn.gov/statutes/1991/cite/290/pdf#page=7)
  halves $19,910 to $9,955 and starts indexing in 1992. The
  [handbook supplement](https://www.lrl.mn.gov/docs/pre2003/other/900544.pdf#page=47)
  prints $9,960. Row 13 follows the statute, giving $1,000.90.
  Rows 19–26 exercise both breaks. The [DOR handbooks](https://www.revenue.state.mn.us/minnesota-tax-handbooks)
  publish separate brackets for [1992](https://www.lrl.mn.gov/docs/pre2003/other/930200.pdf#page=5),
  [1993](https://www.lrl.mn.gov/docs/pre2003/other/930200.pdf#page=58),
  [1994–95](https://www.lrl.mn.gov/docs/pre2003/other/950400.pdf#page=4),
  [1996–97](https://www.lrl.mn.gov/docs/pre2003/other/970513.pdf#page=4)
  and [1998](https://www.lrl.mn.gov/docs/pre2003/other/990321.pdf#page=4).

## Additions and credits

[2005 § 290.01, subd. 19a(2),(10)](https://www.revisor.mn.gov/statutes/2005/cite/290.01)
uses the [Minnesota standard deduction](https://www.revenue.state.mn.us/sites/default/files/2011-11/revenue_analysis_2005_2006_house_files_hf1789_2.pdf#page=1).
[Row 9](mn-m1m-additions.csv) retains $4,350 plus the $3,200 exemption.

The [2011](https://www.revisor.mn.gov/statutes/2011/cite/290.01#stat.290.01.19a)
and [2012](https://www.revisor.mn.gov/statutes/2012/cite/290.01#stat.290.01.19a)
statutes cap the combined additions at itemized deductions less the full
standard deduction. The 2011 M1M worksheet omits age and blindness boxes.
Both years follow the statute. Row 6 retains $4,950 + $1,150 + $3,800.

The M1M line 3 thresholds below come from indexed copies of the DOR
worksheets. The original PDF links now return 404.

| Year | Single | Joint or survivor | Head | Separate |
|---|---:|---:|---:|---:|
| [2011](https://www.revenue.state.mn.us/sites/default/files/2018-04/m1m_11.pdf#page=4) | 169,550 | 254,350 | 211,950 | 127,175 |
| [2012](https://www.revenue.state.mn.us/sites/default/files/2012-12/m1m_12.pdf#page=4) | 173,650 | 260,500 | 217,100 | 130,250 |

Row 7 adds back 2% of $3,800, or $76, under option 88. Row 8 uses the
continuous fraction, $0.06. [The test runner](../run.py) checks 120
exemption cases and 120 Social Security cases against the worksheets.
[Direct tests](../mn-worksheets.f90) cover blindness and the
[education credit joint filing rule](https://www.revisor.mn.gov/statutes/2023/cite/290.0674#stat.290.0674.2).

## Existing snapshot changes

| Case and taxsimid | Change |
|---|---|
| mn-care-credit-wfc-age 1, 78 | 1.3% on the $300 band lowers tax before credits from $259 to $258.10. Final taxes fall to −$121.90 and −$671.90. |
| mfs-with-dependents 69 | 1993 first break falls from $10,850 to $10,800. Tax before and after credits rises $1 to $2,760. |
| mn-m1r-1988-2016 26, mn-separate-elderly 1, mn-separate-historical 6 | 1995 first break falls from $11,471 to $11,420. Tax before and after credits rises $1.02 to $2,249.60, $689.60 and $2,509.60 respectively. |
| mn-itemized-addback 1 | A forced 2012 joint itemizer reports zero standard deduction in v34 instead of −$2,000. Tax is unchanged. |
