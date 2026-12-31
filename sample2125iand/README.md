# Iowa and North Dakota, 2021–25

Run from the repository root with Python 3.10 or newer and gfortran.
The data commit supplies the printed North Dakota tables. No checkout or
merge of that branch is needed.

```sh
git fetch --depth 1 origin data/forms-text-2021-2025
git rev-parse FETCH_HEAD
tools/build.sh
python3 sample2125iand/check.py --verify
```

The forms commit is 830015173fed10653ceb155c520e713f625122fd.
The program under study is 672745cd276d7e7b2ffd29bd73db9c3eebea5ef1.
Without arguments, check.py prints the seeded CSV. With a CSV path it
runs build/taxsim once and prints the comparison. Use the same columns,
years and income types for other synthetic full-year residents. The
verification run also repeats three cases with explicit zero spouse
unemployment. The calculator ignores that extra column in the probe.

Seed 20270113 gives 80 returns per state and year, including 20 older
primary filers, four separate returns and 36 joint returns, 18 with
spouse wages. Income frequencies are illustrative. This sample cannot
estimate population prevalence. A child aged zero is coded as 0.5.

## Reading differences.csv

Join id to taxsimid. The file retains all 800 rows. sim includes srebate,
which is zero throughout. first and form give the initial and revised
worksheet results. original and delta subtract those results from sim.
Blank comparisons mark the missing North Dakota 2024 schedule. The 2025
booklet did not give its brackets. The $5 threshold applies to absolute
differences. The counts below include the Iowa estimates described below.

| Year | Scored | Within $5 initially | Within $5 after review |
|---|---:|---:|---:|
| 2021 | 160 | 103 | 157 |
| 2022 | 160 | 128 | 160 |
| 2023 | 160 | 158 | 160 |
| 2024 | 80 | 76 | 80 |
| 2025 | 160 | 159 | 160 |
| Total | 720 | 624 | 717 |

reason records worksheet changes on discrepancies. simbase and simgross
are diagnostic TAXSIM outputs v36 and staxbc. The latter can already
include exemptions. base and gross show the ordinary schedule before
credits and elections. For Iowa status 3, left and right are the two
taxable incomes. paid is estimated federal payments, sales is inferred
general sales tax, and oldcare and care are Iowa credits. For North
Dakota, lower is the lower qualified income, marriage and relief are
credit amounts before the zero floor, and step is table tax less rounded
schedule tax. The 2021–22 $350 per filer relief belongs on ND-1 line 20
in those years. No comparison over $5 arose from North Dakota table steps.

## Unemployment in one column

Iowa's January 11, 2022 issue of the [2021 instructions](https://taxsim.nber.org/historical_state_tax_forms/IA/2021/2021%20Expanded%20Instructions_0.pdf)
pp. 20–21, line 12, assigns benefits by recipient. The sample puts all
benefits in pui. src/taxsim.for lines 206–207 retain the amounts, but
src/begin.for line 140 sets uisplit only for a sui header. In iatax77
(src/16ia.for line 353), splitagi (src/splitagi.for lines 32–40) then
halves unemployment across the two columns. Adding only sui=0 gives the
last column below. These amounts isolate the allocation effect even
though actual withholding and the printed Iowa tax table are unavailable.

| ID | Original TAXSIM | Column taxes | Exemptions | Care | EITC | Worksheet | With sui=0 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 29 | 4379.10 | 3607 + 1003 | 200 | 0 | 0 | 4410 | 4410.62 |
| 52 | 3967.59 | 1541 + 2499 | 120 | 0 | 0 | 3920 | 3919.37 |
| 54 | 120.89 | 1477 + 188 | 240 | 1041 | 199 | 185 | 185.04 |

## Scope and limitations

* The 2021 Iowa income tax report, p. 6, Table 1 supplies the continuous
  rates. The line 39 lookup tables for 2021–22 and a separately verified
  2022 schedule are missing. The provisional 2022 scale matches the
  program. The worksheet filed in IA/2022 is printed for 2023. For 2024
  the later April 28 instructions take precedence.
* IA 6251 is missing. ID 193 uses a minimum tax proxy based on the
  program's parameters. Adding back property tax gives 17888 + 8484,
  less 17500, times 6.4%, or 568 rounded. The sales-tax amount hidden
  by the federal cap cancels on addback. This is a reconciliation only.
* Iowa lines 27–31 need actual payments and prior refunds. Use current
  federal liability before refundable credits and allocate by net income.
  Assume joint ownership of investments, primary business ownership and
  equal pension shares if both are eligible. Federal Schedule A totals
  can obscure the sales-tax election. No district surtax or special
  credits are assumed. Separate returns lack spouse income for elections.
* Iowa line 24 uses Form 2441 line 9c from 2022. Reconstruct the amount
  before the liability limit using federal AGI and earned income when
  v24 only gives the allowed credit. For North Dakota line 22, subtract
  excluded Social Security and assign pensions to the qualified recipients.
  Neither pension ownership nor individual benefit amounts are supplied.
* Rates and form lines are cited alongside the calculations. The PDF
  links identify the archived texts. No live PDF comparison was made.
