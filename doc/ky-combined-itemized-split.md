# Kentucky combined returns, [#434](https://github.com/PolicyEngine/taxsim/issues/434)

## Form 740 calculation

[103 KAR 17:020 §§2–3](https://apps.legislature.ky.gov/law/kar/titles/103/017/020/)
distinguishes one joint calculation from two separate columns on a combined
return. [KRS 141.081(3)–(4)](https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=29067)
requires spouses living together to use the same deduction method.
The [2013 instructions, p. 22](https://taxsim.nber.org/historical_state_tax_forms/KY/2013/740P2013_FINALfromTP_52324_forwebsitePDF.pdf#page=60)
allow Kentucky itemization with a federal standard deduction. Spouses
can document actual expenses separately or divide one Schedule A. TAXSIM
has household expenses, so it uses one schedule.

* [2013 Schedule A, page 2](https://taxsim.nber.org/historical_state_tax_forms/KY/2013/740P2013_FINALfromTP_52324_forwebsitePDF.pdf#page=36)
  allocates gross items and protected expenses by each Form 740 line 9
  amount divided by the total. For positive total AGI, TAXSIM bounds
  each share to 0–100% so a loss cannot create extra deductions. This
  is a modeling convention. The forms do not specify a clamp. AGIs
  remain signed, and a nonpositive total needs only the joint calculation.
* Part II reduces each column by the applicable fraction of the smaller
  of 3% of its excess AGI and 80% of its unprotected items. Each column
  uses half the joint threshold. Medical and dental expenses, investment
  interest, casualty and theft losses, and gambling losses are protected
  to the extent identified by the federal worksheet. The CSV cannot
  separate these from generic `otheritem`. The [2013 filing checks, p. 3](https://revenue.ky.gov/Software-Developer/Documents/TY2013Form740BusinessRulespostedtoweb2272014.pdf#page=3)
  test the $89,075 threshold in **either** column.
* [ky740](../src/18ky.for) compares joint standard or itemized with
  both columns standard or both itemized after personal credits.
  [103 KAR 17:070 §4](https://apps.legislature.ky.gov/law/kar/titles/103/017/070/)
  permits assigning dependents. Joint wins numerical ties. `v34` remains
  the standard per filer. When the two columns win, `v41` reports the
  higher of their two schedule rates.
  `v35` reports the winning status's available items, `v36` its taxable
  income and `staxbc` its gross tax. The marginal pass repeats the election.
* The columns exclude each recipient's nontaxable pension and taxable
  Social Security removed by Schedule M. TAXSIM uses its existing age-55
  convention to estimate pension ownership. See [1998 Acts, pp. 2–3](https://apps.legislature.ky.gov/law/acts/98RS/actsmas.pdf#page=2),
  [2014 Schedule M](https://revenue.ky.gov/Forms/2014PackageK_web_123014.pdf#page=33)
  and [2022 Schedule M](https://revenue.ky.gov/Forms/Schedule%20M%202022.pdf#page=3).

## Annual evidence

The [1976 regulation, §2](https://apps.legislature.ky.gov/law/kar/registers/03KyR_1976-77/01_Aug.pdf#page=150)
establishes separate computations. [1994 Kentucky tax guidance](https://web.archive.org/web/20240709195848id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=1072&context=uky_cle#page=102)
describes the AGI ratio. Annual state forms before 1996 could not be
confirmed. Applying the ratio back to 1977 and retaining TAXSIM's 1991
start are historical assumptions. [1992 HB 401](https://apps.legislature.ky.gov/Record/92RS/bills/hb401.htm)
adopted the December 1991 Code retroactively, but its synopsis gives
no first tax year. The 1991–95 thresholds match the [federal 1991](https://www.irs.gov/pub/irs-prior/f1040sab--1991.pdf),
[1992](https://www.irs.gov/pub/irs-prior/f1040sab--1992.pdf),
[1993](https://www.irs.gov/pub/irs-prior/f1040sab--1993.pdf),
[1994](https://www.irs.gov/pub/irs-prior/f1040sab--1994.pdf) and
[1995](https://www.irs.gov/pub/irs-prior/f1040sab--1995.pdf) schedules.
The [NBER archive](https://taxsim.nber.org/historical_state_tax_forms/KY/)
also hosts Kentucky packets for 2009–25.

| Years with Kentucky instructions or schedules | Fraction of reduction |
| --- | --- |
| [1996](https://web.archive.org/web/20000817221641id_/http://www.state.ky.us/agencies/revenue/taxforms-1996/42a740%28i%29.pdf#page=11), [1997](https://web.archive.org/web/20030528100814id_/http://revenue.ky.gov/taxforms-1997/42a740%28i%29.pdf#page=11), [1998](https://web.archive.org/web/20041215123556id_/http://revenue.ky.gov/taxforms-1998/1998inst.pdf#page=17), [1999](https://web.archive.org/web/20041215052232id_/http://revenue.ky.gov/taxforms-1999/1999inst.pdf#page=17), [2000](https://web.archive.org/web/20030811184902id_/http://revenue.ky.gov/taxforms-2000/individual/42a740-a.pdf#page=2) | Full |
| [2001](https://revenue.ky.gov/Forms/2001_2001inst.pdf#page=18), [2002](https://revenue.ky.gov/Forms/2002_42A740A.pdf#page=2), [2003](https://revenue.ky.gov/Forms/2003_42a740i.pdf#page=15), [2004](https://revenue.ky.gov/Forms/2004_740instructions.pdf#page=15), [2005](https://revenue.ky.gov/Forms/2005_2005740inst.pdf#page=18) | Full |
| [2006](https://revenue.ky.gov/Forms/2006_42A740S11.pdf#page=18) with [DOR correction](https://revenue.ky.gov/News/Publications/Tax%20Alerts/KYTaxAlertFeb07.pdf#page=1) and [EGTRRA §103](https://www.govinfo.gov/content/pkg/PLAW-107publ16/html/PLAW-107publ16.htm), [2007](https://revenue.ky.gov/Forms/2007_42A740A.pdf#page=2) | 2/3 |
| [2008](https://revenue.ky.gov/Forms/2008_740P2008FINAL_SAMPLE_12309.pdf#page=32), [2009](https://revenue.ky.gov/Forms/ScheduleAFillin09_Final.pdf#page=2) | 1/3 |
| [2010](https://revenue.ky.gov/Forms/10_42A740A_0002_FINAL.pdf#page=2), [2011](https://revenue.ky.gov/Forms/11_42A740A20110002_FINAL.pdf#page=2), [2012](https://revenue.ky.gov/Forms/12_42A740A_0003.pdf#page=2) | Suspended, confirmed by the [July 2013 Tax Alert](https://revenue.ky.gov/News/Publications/Tax%20Alerts/KYTaxAlertJuly2013.pdf#page=1) |
| [2013](https://revenue.ky.gov/Forms/PackageKforTY2013.pdf#page=126), [2014](https://revenue.ky.gov/Forms/14_42A740A0003.pdf#page=2), [2015](https://revenue.ky.gov/Forms/2015_740pfinal.pdf#page=38), [2016](https://revenue.ky.gov/Forms/16_42A740-A%20%280003%29.pdf#page=2), [2017](https://revenue.ky.gov/Forms/Schedule%20A%20%28Form%20740%29%20Kentucky%20Itemized%20Deductions.pdf#page=2) | Full |
| [2018](https://revenue.ky.gov/Forms/Updated%20Schedule%20A%202018%20fill%20in.pdf), [2019](https://revenue.ky.gov/Forms/2019%20PKG%20K_FINAL%20revised%201-28-2020.pdf#page=53), [2020](https://revenue.ky.gov/Forms/740.pdf#page=35), [2021](https://revenue.ky.gov/Forms/Form%20740%20Schedule%20A-2021.pdf), [2022](https://revenue.ky.gov/Forms/Form%20740%20Schedule%20A%202022.pdf), [2023](https://revenue.ky.gov/Forms/Form%20740%20Schedule%20A%202023.pdf), [2024](https://revenue.ky.gov/Forms/740%20instructions%20packet%20%282024%29.pdf#page=31), [2025](https://revenue.ky.gov/Forms/740%20Schedule%20A%20%282025%29.pdf) | No limit. Income shares continue under flat rates. |

## Regression results

[89 inputs](../tests/cases/ky-combined-itemized-split.csv) and
[outputs](../tests/expected/ky-combined-itemized-split.csv) include all five
2013 returns with spouses in both orders. Row 21 splits $16,000 into
$12,000 and $4,000, then loses $1,227 in the first column. Row 22 keeps
the $14,600 federal standard and $11,317 of Kentucky items.

| ID | KY AGI | Allowed items | Taxable | Before credits | Net tax |
| --- | ---: | ---: | ---: | ---: | ---: |
| 21 | 173,300 | 14,773 | 158,527 | 8,914.97 | 8,874.97 |
| 22 | 28,182 | 11,317 | 16,865 | 658.82 | 518.82 |
| 67 | 100,510 | 37,000 | 63,510 | 3,315.58 | 3,255.58 |
| 183 | 77,241 | 47,000 | 30,241 | 1,385.98 | 1,285.98 |
| 185 | 82,373 | 62,000 | 20,373 | 827.10 | 727.10 |

All eight requested checks passed, including 28,631 snapshot and bounds
rows, 64 unit tests, 722 table checks and 221 Form 8960 checks. Independent
decimal calculations matched net tax, allowed items, taxable income and
gross tax on all 89 cases, plus the 85 primary wage rates from 1990 on.
Direct worksheet tests covered fully and partly protected items.

### Existing rows compared with bdc4854

* [ky-ui-stress-2009](../tests/cases/ky-ui-stress-2009.csv) has the six
  Kentucky tax changes. Option 79 selects 2006 for 3919/23919 and 2008
  for the other pairs. The high-column reductions are $1,653.89,
  $485.09 and $517.58. Taxes rise from $9,492.53 to $9,529.46,
  $10,656.11 to $10,663.35 (11347/31347) and $10,888.08 to $10,892.03
  (11520/31520). The federal deduction changes in the first and last pairs.
* Only `v36` changes on 96 combined returns. Each now subtracts two
  [standard deductions](https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=29067).
  These are all 87 married couples in ky-dividend-exclusion,
  ky-federal-deduction-1990 IDs 902/912, ky-option79-dividends 12–14,
  and old461-ky 201808, 201908, 202008 and 202108.
* ky-dividend-credit 4/5/9 keep $2,300 of Kentucky deductions under
  the federal standard, leaving $2,700/$2,699/$2,700 taxable. The full
  low-income credit covers the tax. Only federal `v13` changes on
  ky-credit-benefits 16, ky-dividend-limits 8 and ky-nc-review-v9 924.
  Those three federal itemizers already report `v17` above $4,850.
