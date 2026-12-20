# Virginia retirement income and age credit

[Issue 480](https://github.com/PolicyEngine/taxsim/issues/480) and
[issue 469](https://github.com/PolicyEngine/taxsim/issues/469) are covered by
[64 cases](../tests/cases/va-1989-retirement-age-credit.csv) and their
[expected outputs](../tests/expected/va-1989-retirement-age-credit.csv).
Rows 1–7 reproduce the issues in order. Virginia tax is $0, $0, $345.03,
$345.06, $390, $280 and $420.

## Retirement income in 1989

[Virginia Tax 89-211](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/89-211)
identifies SB 1, 1989 Special Session II, chapter 3.
[Ruling 89-208](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/89-208)
applies the limits to each taxpayer age 55 or older. For retirement income
`R`, the subtraction is

| Income | Subtraction |
|---|---|
| $0 through $16,000 | `R` |
| Over $16,000 through $40,000 | `(16,000 − (R − 16,000)/3)/2 = (64,000 − R)/6` |
| Over $40,000 | $0 |

The 50% phase-in applies only in the middle band. The official schedule
gives $4,000 at $40,000. TAXSIM keeps fractional dollars. At $2,000 or
less, each eligible person can elect the age credit instead. The model
evaluates each combination of elections, recomputing the filing exclusion,
tax and reform credit for each. It favors subtraction on a tie.

[§ 58.1-324(B)–(C)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/)
assigns income to the earner or owner. TAXSIM has household totals.
For 1989, `penalloc` assigns the taxable pension (`d(20) + d(72)` after
option 49) to the sole spouse age 55+ and otherwise splits it equally.
Each subtraction stays with its owner. Gross and federally taxable Social
Security use the same assumption at age 62 in the credit years.

## Individual age credit

[1976 Acts ch. 781](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/76-182)
introduced the credit effective January 1976.
[VR 630-2-330](https://law.lis.virginia.gov/admincode/title23/agency10/chapter110/section200/)
was revised effective January 1985. The [statutory repeal](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-330/)
took effect in 1990. All modeled years 1977–89 therefore use age 62.

[Former VR 630-2-330 A–C](https://register.dls.virginia.gov/vol23/iss08/v23i08.pdf#page=83)
and [1984 Form 760, Part VI](https://register.dls.virginia.gov/vol01/iss09/v01i09.pdf#page=148)
use each person's federal AGI, gross benefits and tax, including on joint
returns. [House Document 18, Appendix III](https://rga.lis.virginia.gov/Published/1984/HD18/PDF#page=20)
also shows the federal AGI test in former § 58-151.014:1.
The credit before the tax limit is
`5% × max(0, age maximum − gross benefits − 2 × max(0, federal AGI − 12,000))`.
Recompute each spouse's liability separately. If only one spouse has
Virginia taxable income, that spouse gets the entire joint liability.

The 1989 Form 760 and complete annual Virginia tables were unavailable.
The model retains TAXSIM's age 65+ series. The younger ages use
[Virginia's examples](https://townhall.virginia.gov/L/GetFile.cfm?File=75%5C2130%5C3766%5CText_TAX_3766_v1.pdf#page=52)
for 1983 and the 1984 instructions above. Example 3 mentions 1982 in the
text and 1983 in the footnote. The $6,312 base agrees with 1983.

Other younger-age amounts are estimates from January maximum benefits.
Age 62 uses [SSA Table 2.A27](https://www.ssa.gov/policy/docs/statcomps/supplement/2018/2a20-2a28.html#table2.a27).
For ages 63–64 use [SSA's historical methods](https://www.ssa.gov/OACT/NOTES/note1980s/note100.html)
with [maximum earnings](https://www.ssa.gov/oact/cola/cbb.html),
[wage indexing](https://www.ssa.gov/oact/cola/awiseries.html),
[bend points](https://www.ssa.gov/oact/cola/bendpoints.html),
[COLAs](https://www.ssa.gov/oact/cola/colaseries.html) and the
[early retirement reduction](https://www.ssa.gov/OP_Home/cfr20/404/404-0410.htm).
Round twelve monthly amounts to the nearest dollar through 1982. From
1983 onward, multiply the whole-dollar monthly benefit by twelve.
For 1989 the bases at ages 62, 63, 64 and 65+ are $8,808, $9,384, $10,284
and $10,788. Thus $17,000 of federal AGI exhausts the age 62 credit.

## Filing comparison and changed snapshots

The [$35 reform credit](va-1989-tax-reform-credit.md) uses ordinary
exemptions and combined Virginia AGI. [Proposed VR 630-2-335 §§ 3–4](https://register.dls.virginia.gov/vol06/iss06/v06i06.pdf#page=63)
supplies the ordering and allocation assumptions. The proposal was
[withdrawn](https://register.dls.virginia.gov/vol07/iss14/v07i14.pdf#page=56).
Apply reform first and limit each age credit to remaining individual tax.
Compare the joint and combined balances, favoring joint on a tie.
Option 88 counts started thousands. The default interpolates.

Four existing rows change under the [Virginia rates](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-320/).

* `va-1989-review-v5` IDs 541, 542 and 543 each have $1,800 taxable
  per spouse. The $36 tax leaves $1 each after reform. Joint tax of $78
  less $70 and two $1 age credits leaves $6. Combined tax of $72 less
  $72 leaves zero. Reported tax before credits and credits both fall
  from $78 to $72. IDs 542 and 543 also lose a negative sign on zero.
* `va-itemizer-round3` ID 7627 (1983) has federal AGI $14,359 and
  Virginia AGI $13,959. The credit is `5% × (8,508 − 2 × 2,359)`,
  or $189.50. Tax on $7,159 is $227.95, leaving $38.45. The forced
  federal itemized calculation now deducts $788.45 including Virginia
  tax. Federal tax falls from $745.02 to $737.71. Virginia's marginal
  rate is 15% and the federal rate is 19% × 85% + 1.2% = 17.35%.

## Verification

The build, 72-column check, snapshots, 64 unit tests, 722 table checks,
221 NIIT checks, 28,174 isolated cases and uninitialized-variable check
passed. A bounds-checked executable reproduced all 678 Virginia cases.
A separate decimal calculation using TAXSIM's federal itemization choice
matched Virginia AGI, taxable income, tax before credits, credits and net
tax within half a cent for the 64 new cases and 6,500 additional 1989
returns. Another 36 checks covered offsets around the three pension limits.
