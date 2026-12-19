# First-round random comparison against 9bb9f6060bba

These historical results describe the first round. See
[round 3](me-round-3.md#seeded-comparisons) for the current counts and
[round 2](me-round-2.md#random-comparisons) for the earlier baselines.

**11,270 of 24,500 Maine returns changed state income tax** under
TAXSIM's default settings. Tax increased on 10,703 and decreased on 567.
In all, 13,660 had a change in at least one output field, including 2,167
where only the standard deduction (`v34`) changed. All fields matched
on all 2,500 returns outside Maine. Before 1989, only 38 Maine dependents
with dividends in 1981 changed, including 35 tax changes. There were no
changes to federal AGI or payroll tax.

The **largest absolute state tax change** was a decrease of $3,626.07 on
ID 24447, a 64-year-old dependent in 2025. Income included $19,484 wages,
$12,500 interest, $1,376 short-term gain, $90,361 pension and $10,917
self-employment income. Mortgage interest was $6,109. Maine AGI fell
from $133,866.74 to $89,925.93 as the pension threshold rose from zero
to $125,000. The standard deduction was no longer phased down. Taxable
income went from $125,640.19 to $74,925.93 and tax from $8,474.69 to
$4,848.62. The same return had the largest change in both runs.

## Federal amounts

**The default results include a second effect beyond deducting the Maine
tax itself.** [TAXSIM's optimizer](../../src/tcalc.for) compares combined
federal and state liability under two deduction choices. A change in
Maine tax can switch the winner even when federal tax under each choice
is unchanged. The optimizer and federal routines were left intact.

- With default settings 6,163 returns had some federal output change,
  5,644 changed federal tax, and 503 switched between zero and positive
  federal itemized deductions. No federal liability changed when both
  returns reported zero itemized deductions.
- Replaying the two trials separately (option 51 set to 1 and 2) showed
  270 of the 5,644 changed liabilities required a different winning trial.
  On 18 of those, both trials' federal tax amounts individually matched
  main to the cent. These were in 2016 (7), 2018 (4), 2019 (2), 2020 (3),
  2022 (1) and 2025 (1).
- For example, on ID 19519 (2016 single, age 36), the standard trial
  gives $313.30 federal tax on both builds and the itemized trial gives
  $430.23 on both. Maine's standard-trial refund rises from $84.28 to
  $317.70 when the property credit includes the home tax. That matches
  the itemized-trial refund. The optimizer therefore switches to the
  standard deduction, lowering federal tax by $116.93.
- Setting option 91 to 1 [removes state tax feedback](../../src/tcalc2.for).
  On that replay of the 6,163, leaving both choices open still produced
  102 federal output differences, including 27 tax differences. Holding
  each trial fixed produced **zero** federal differences.
- A second comparison of all 27,000 returns used option 51 set to 3,
  which lets federal law choose deductions without combined optimization.
  With normal feedback, 6,001 returns changed federal fields and 5,559
  changed federal tax. With option 91 also set to 1, **every federal
  field matched on all 27,000**. This isolates the changes through the
  deduction for Maine tax.

## Counts by year, filing status and cause

Each Maine year has 100 inputs per status. The five status columns
count any changed `idtl=2` output. **Any** sums the five. **ME tax** and
**Fed. tax** count changes to `siitax` and `fiitax`, respectively.
The cause columns overlap. For changed records, compare main with a
build containing only the deduction changes, then add the printed
schedules, then the remaining changes. Each comparison counts a row
once if any field changed at that step.

| Column | Cause |
|---|---|
| D | Standard deduction, age, dependent limits or itemized comparison |
| R | 1993–2012 bracket cutoffs and bases |
| V | 1981 dividend exclusion |
| E | Elderly credit, 1997–2002 low-income credit or 2016 property credit |
| C | Dependent exemption credit in 2018–24 |
| P | 2025 pension phaseout |

The last four causes are distinguished by year. Only the 2018–24
random dependent inputs can have a child. The 2025 dependent credit
has its own [regression pair](me-checks.md#exclusions-credits-pensions-and-other-controls).

### Default combined optimization

Maine convergence warnings fell from 16 (2021–23) to zero. Two
warnings outside Maine were unchanged, for Delaware in 1977 and
Oklahoma in 1982.

|Year|Single|Joint|Separate|Head|Dependent|Any|ME tax|D|R|V|E|C|P|Fed. tax|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|1977|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1978|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1979|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1980|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1981|0|0|0|0|38|38|35|0|0|38|0|0|0|28|
|1982|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1983|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1984|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1985|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1986|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1987|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1988|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1989|100|100|100|100|100|500|396|500|0|0|16|0|0|260|
|1990|100|100|100|100|100|500|396|500|0|0|17|0|0|247|
|1991|100|100|100|100|100|500|401|500|0|0|14|0|0|266|
|1992|100|100|100|100|100|500|402|500|0|0|22|0|0|247|
|1993|100|100|100|100|100|500|457|500|397|0|23|0|0|278|
|1994|100|100|100|100|100|500|463|500|397|0|22|0|0|263|
|1995|100|100|100|100|100|500|462|500|410|0|16|0|0|293|
|1996|100|100|100|100|100|500|448|500|395|0|20|0|0|285|
|1997|100|100|100|100|100|500|449|500|388|0|33|0|0|259|
|1998|100|100|100|100|100|500|454|500|392|0|28|0|0|267|
|1999|100|100|100|100|100|500|454|500|409|0|20|0|0|272|
|2000|100|100|100|100|100|500|447|500|393|0|21|0|0|264|
|2001|100|100|100|100|100|500|440|500|378|0|27|0|0|247|
|2002|100|100|100|100|100|500|421|500|366|0|24|0|0|237|
|2003|100|88|82|100|100|470|412|411|357|0|23|0|0|194|
|2004|100|95|84|100|100|479|426|414|369|0|23|0|0|162|
|2005|100|78|88|100|100|466|434|300|403|0|18|0|0|167|
|2006|100|85|14|100|100|399|346|300|199|0|19|0|0|148|
|2007|100|80|81|100|100|461|417|300|359|0|25|0|0|157|
|2008|100|87|73|100|100|460|424|300|372|0|19|0|0|150|
|2009|100|61|77|100|100|438|407|300|346|0|36|0|0|145|
|2010|100|68|73|100|100|441|408|300|345|0|26|0|0|141|
|2011|100|75|70|100|100|445|401|300|346|0|17|0|0|153|
|2012|100|100|100|100|100|500|421|500|341|0|22|0|0|149|
|2013|100|9|4|100|100|313|231|300|0|0|34|0|0|78|
|2014|100|8|1|100|100|309|195|300|0|0|29|0|0|69|
|2015|100|4|4|100|100|308|194|300|0|0|23|0|0|57|
|2016|13|10|7|18|13|61|43|0|0|0|61|0|0|7|
|2017|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|2018|26|11|28|16|55|136|36|134|0|0|0|10|0|16|
|2019|37|8|26|23|53|147|45|142|0|0|0|9|0|17|
|2020|32|7|28|16|51|134|37|129|0|0|0|13|0|22|
|2021|0|0|0|0|32|32|23|26|0|0|0|10|0|10|
|2022|31|10|21|19|57|138|49|135|0|0|0|10|0|23|
|2023|26|11|23|25|52|137|39|133|0|0|0|9|0|13|
|2024|24|8|47|19|58|156|56|155|0|0|0|6|0|14|
|2025|29|10|57|21|75|192|101|153|0|0|0|0|67|39|
|All|2918|2313|2388|2857|3184|13660|11270|12332|7362|38|678|67|67|5644|

### Federal deduction choice alone (option 51 set to 3)

State tax increased on 10,694 and decreased on 480 returns. On 1,881
only `v34` changed. Maine had two convergence warnings on main (2008
and 2021), one after the patch (the same 2008 return). Warnings outside
Maine were unchanged. All non-Maine outputs again matched.

|Year|Single|Joint|Separate|Head|Dependent|Any|ME tax|D|R|V|E|C|P|Fed. tax|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|1977|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1978|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1979|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1980|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1981|0|0|0|0|38|38|35|0|0|38|0|0|0|28|
|1982|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1983|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1984|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1985|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1986|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1987|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1988|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|1989|100|100|100|100|100|500|396|500|0|0|16|0|0|260|
|1990|100|100|100|100|100|500|396|500|0|0|17|0|0|247|
|1991|100|100|100|100|100|500|402|500|0|0|14|0|0|266|
|1992|100|100|100|100|100|500|402|500|0|0|22|0|0|247|
|1993|100|100|100|100|100|500|457|500|397|0|23|0|0|278|
|1994|100|100|100|100|100|500|463|500|397|0|22|0|0|263|
|1995|100|100|100|100|100|500|462|500|410|0|16|0|0|293|
|1996|100|100|100|100|100|500|449|500|395|0|20|0|0|285|
|1997|100|100|100|100|100|500|449|500|388|0|33|0|0|259|
|1998|100|100|100|100|100|500|454|500|392|0|28|0|0|267|
|1999|100|100|100|100|100|500|454|500|409|0|20|0|0|272|
|2000|100|100|100|100|100|500|447|500|393|0|21|0|0|264|
|2001|100|100|100|100|100|500|440|500|378|0|27|0|0|247|
|2002|100|100|100|100|100|500|421|500|366|0|24|0|0|237|
|2003|100|88|82|100|100|470|413|411|357|0|23|0|0|193|
|2004|100|95|84|100|100|479|427|414|369|0|23|0|0|162|
|2005|100|78|88|100|100|466|434|300|403|0|18|0|0|167|
|2006|100|85|14|100|100|399|346|300|199|0|19|0|0|148|
|2007|100|79|81|100|100|460|416|300|359|0|24|0|0|156|
|2008|100|87|73|100|100|460|424|300|372|0|19|0|0|146|
|2009|100|61|77|100|100|438|408|300|346|0|36|0|0|142|
|2010|100|68|73|100|100|441|409|300|345|0|26|0|0|140|
|2011|100|75|70|100|100|445|402|300|346|0|17|0|0|153|
|2012|100|100|100|100|100|500|421|500|341|0|22|0|0|149|
|2013|100|9|4|100|100|313|231|300|0|0|34|0|0|77|
|2014|100|8|1|100|100|309|195|300|0|0|29|0|0|68|
|2015|100|4|4|100|100|308|194|300|0|0|23|0|0|57|
|2016|7|7|3|7|7|31|31|0|0|0|31|0|0|0|
|2017|0|0|0|0|0|0|0|0|0|0|0|0|0|0|
|2018|0|0|0|0|25|25|17|20|0|0|0|10|0|4|
|2019|0|0|0|0|26|26|19|19|0|0|0|9|0|1|
|2020|0|0|0|0|23|23|16|15|0|0|0|13|0|2|
|2021|0|0|0|0|30|30|21|23|0|0|0|10|0|5|
|2022|28|2|21|13|49|113|43|108|0|0|0|10|0|16|
|2023|25|3|23|8|49|108|35|104|0|0|0|9|0|8|
|2024|23|2|49|12|58|144|52|143|0|0|0|6|0|13|
|2025|24|4|58|15|71|172|93|132|0|0|0|0|67|39|
|All|2807|2255|2305|2755|3076|13198|11174|11889|7362|38|647|67|67|5559|

## Reproducing the sample

The following Python generator specifies the inputs in order. Run each
binary separately on the same in-memory CSV, compare every column by ID
and keep stderr separate. The second run replaces the final four entries
with `51,3,0,0`. The one-pass check replaces the last two with `91,1`.

```python
import csv
import random
import sys

r = random.Random(287)
statuses = (1, 2, 6, 3, 8)
out = csv.writer(sys.stdout, lineterminator="\n")
out.writerow(("taxsimid year state mstat page sage depx age1 pwages swages "
              "dividends intrec stcg ltcg pensions gssi psemp mortgage proptax "
              "idtl opt1 opt1v opt2 opt2v").split())
ids = iter(range(1, 27001))


def sample(year, state, status):
    age = r.choice((19, 36, 50, 64, 65, 66, 75))
    spouse = r.choice((36, 55, 65, 71)) if status == 2 else 0
    kids = int(status == 3 or (status == 2 and r.randrange(2)) or
               (state == 20 and status == 8 and 2018 <= year <= 2024
                and r.randrange(5) == 0))
    child = r.randint(1, 18) if kids else 0
    wage = r.randint(0, r.choice((8000, 22000, 60000, 110000, 250000)))
    second = r.randint(0, 60000) if status == 2 and r.randrange(2) else 0
    dividends = r.choice((0, 0, r.randint(1, 9000)))
    interest = r.choice((0, r.randint(0, 18000)))
    short = r.choice((0, 0, r.randint(-3000, 3000)))
    long = r.choice((0, 0, r.randint(-3000, 12000)))
    pension = r.choice((0, 0, r.randint(0, 20000),
                        r.randint(0, 200000 if year == 2025 else 50000)))
    ss = r.randint(0, 30000) if age >= 65 and r.randrange(3) == 0 else 0
    business = r.choice((0, 0, 0, r.randint(0, 12000)))
    mortgage = r.choice((0, 0, r.randint(0, 18000), r.randint(0, 30000)))
    home = r.choice((0, 0, r.randint(0, 5000)))
    out.writerow([next(ids), year, state, status, age, spouse, kids, child,
                  wage, second, dividends, interest, short, long, pension, ss,
                  business, mortgage, home, 2, 0, 0, 0, 0])


for year in range(1977, 2026):
    for status in statuses:
        for _ in range(100):
            sample(year, 20, status)
for state in range(1, 52):
    if state != 20:
        for _ in range(50):
            sample(r.randint(1977, 2025), state, r.choice(statuses))
```
