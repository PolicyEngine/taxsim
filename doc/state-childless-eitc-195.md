# State earned income credits without qualifying children

[Issue #195](https://github.com/PolicyEngine/taxsim/issues/195) uses an adult
dependent to distinguish the number of dependents from the number of EIC qualifying children. In the [95 regression cases](../tests/cases/state-childless-eitc-195.csv),
the latter comes from the individual ages. TAXSIM lacks relationship,
student and disability information. A dependent aged 35 or 45 contributes
zero to the EIC count. A dependent aged five contributes one here.

## Reproduction

The assigned base `3cb03e31` and a separate build of
[upstream main at 09c3c7c](https://github.com/PolicyEngine/taxsim/commit/09c3c7c62f81d13da8f8d4c5fc2cbb8581d1f9d7)
gave identical results on all 95 cases. The table shows state EIC
(`v39`) in dollars except for Maryland, where negative `siitax` is a refund.
The [expected file](../tests/expected/state-childless-eitc-195.csv) also
checks federal EIC, state tax before credits and marginal rates.

| Cases | Return | Main | Revised |
|---|---|---:|---:|
| 101 | Maine 2020, joint ages 65 and 24, $9,000 | 64.56 | 134.50 |
| 205, 216 | California 2017 age 22 and 2025 age 17 | 0 | 0 |
| 303 | D.C. 2021, age 22 | 1,224 | 1,224 |
| 401, 402 | Indiana 2021 and 2022, age 22 | 0 | 0 |
| 501, 502 | New York 2020 and 2021, age 22 | 161.40 / 0 | 0 / 0 |
| 601 | Oklahoma 2024, age 22 | 0 | 0 |
| 701 | Wisconsin 2021, age 22 | 0 | 0 |
| 801 / 815 | Maryland 2024, joint ages 65 and 24, $19,000 (default / opt 88) | -224.16 / -224.16 | -224.16 / -223.20 |

### Maine · 101–111

[36 M.R.S. §5219-S(1), (1-A)](https://legislature.maine.gov/statutes/36/title36sec5219-S.html)
and the [2020 worksheet, lines 2–3](https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/20_earned_income_cred_ff.pdf)
give 25% without qualifying children and 12% with children. The 2020
calculation selects the rate separately from the federal base. For 101
and 103 the younger filer qualifies for Maine's age exception, so the
base is the federal credit before the age test (`c(188)`). For 102 the
ordinary federal amount (`c(59)`) applies. All three yield $538 × 25% =
$134.50. A 17-year-old without children gets zero. With one child the
credit in 105 is $2,720 × 12% = $326.40.

[Maine Revenue Services](https://www.maine.gov/revenue/taxes/tax-relief-credits-programs/income-tax-credits/earned-income-credit)
confirms the 2021 exception of 20% for everyone and the 2022–25 rates
of 50% without a qualifying child and 25% with one. The separate
2022-onward routine already applies those rates.

### California · 201–222

FTB 3514 Step 4 requires a childless filer or either joint filer to be
25–64 in [2015](https://www.ftb.ca.gov/forms/2015/15_3514ins.pdf#page=3),
[2016](https://www.ftb.ca.gov/forms/2016/16_3514ins.pdf#page=3) and
[2017](https://www.ftb.ca.gov/forms/2017/17-3514-instructions.html).
The minimum becomes 18 and the maximum disappears in
[2018](https://www.ftb.ca.gov/forms/2018/18-3514-instructions.html).
The [2024](https://www.ftb.ca.gov/forms/2024/2024-3514-booklet.pdf#page=6)
and [2025](https://www.ftb.ca.gov/forms/2025/2025-3514-booklet.html)
booklets also exclude dependent filers from this path. The existing
eligibility check covers the whole-age cases, including the two $2,000
returns from [#252](https://github.com/PolicyEngine/taxsim/issues/252)
in 213–214. Case 222 follows Step 3 with a younger qualifying child.
The dollar calculation retains TAXSIM's continuous rates.

Step 4(b) gives inclusive birth dates. For 2017, January 1, 1953 through
January 1, 1993 qualify. For 2025 the latest qualifying birthday is
January 1, 2008. The state test now uses TAXSIM's one-day allowance at
the minimum only. In 207 an elapsed age of 64.99726 still qualifies
($72.34). In 220 age 17.99726 qualifies ($228.30). Ages 65 in 208 and
17.99 in 219 fail. No federal age logic changed.

### District of Columbia · 301–309

[D.C. Code §47-1806.04(f)(1), (4)](https://code.dccouncil.gov/us/dc/council/code/sections/47-1806.04)
and the [annual D-40 worksheets](older-dependents.md#district-of-columbia)
distinguish qualifying children from other dependents starting in 2015.
Both routines already use `numlt(19,d)` on the federal child ages.
With children the shares of federal EIC are 40% in 2015–21, 70% in
2022–24 and 100% in 2025. Without children the District uses its own
phaseout and a 7.65% phase-in except in 2021. The
[2021 D-40, p. 24](https://otr.cfo.dc.gov/sites/default/files/dc/sites/otr/publication/attachments/52926_D-40_12.21.21_Final_Rev011122.pdf#page=24)
gives $8,000 × 15.3% = $1,224 in 303 and 304. With a child, 305
gets 40% of $2,720. Case 308 retains the D.C. credit above the federal
income limit.

### Indiana · 401–412

[Bulletin 119, p. 12](https://secure.in.gov/dor/files/reference/ib119.pdf#page=12)
excludes the ARPA expansion. Without children, either spouse must be
25–64. [2021 Publication EIC](https://forms.in.gov/Download.aspx?id=15174#page=4)
and [2022 Publication EIC](https://forms.in.gov/Download.aspx?id=15432#page=4)
require a federal EIC and earnings, AGI and modified AGI each strictly
below $15,900 and $16,400 respectively. Cases 409–410 reach those limits.
The existing continuous schedules use 7.65% in both directions and the
single schedule even for joint filers. The
[2021 pre-ARPA amounts](https://www.irs.gov/pub/irs-drop/rp-20-45.pdf#page=10)
give 9% of $543 less the phaseout starting at $8,880. The
[2022 amounts](https://www.irs.gov/pub/irs-drop/rp-21-45.pdf#page=10)
give 10% of the credit with a $560 peak and $9,160 start. At $10,000,
405–406 get $41.16 and $49.57. With one child, 411–412 get $244.80
and $272 despite the filer's age.

### New York · 501–513

[Tax Law §606(d)](https://www.nysenate.gov/legislation/laws/TAX/606)
applies 30% to the eligible federal credit, reduced by the household
credit used. [§607(a)](https://www.nysenate.gov/legislation/laws/TAX/607)
freezes post-March 1, 2020 federal amendments through tax year 2021.
See IT-215-I line 1 for
[2020](https://www.tax.ny.gov/pdf/2020/inc/it215i_2020.pdf) and
[2021](https://www.tax.ny.gov/pdf/2021/inc/it215i_2021.pdf).
The 2021 instructions say “over age 65”, but
[IRC §32(c)(1)(A)(ii)(II) as of 2020](https://www.govinfo.gov/content/pkg/USCODE-2020-title26/html/USCODE-2020-title26-subtitleA-chap1-subchapA-partIV-subpartC-sec32.htm)
requires an age below 65. Either spouse can satisfy the 25–64 test.

The recomputation in `eiccount` returns an amount before the filer age
test. New York now applies `eicage(2020,...)` to that amount for both
years. The 2021 childless calculation already used this test and retains
its $543 cap, lower investment ceiling and separate option 88 worksheet.
Cases 508–509 check both spouses. Cases 510–511 pay $816 with a child.
The alternative noncustodial parent credit in §606(d-1) and
[IT-209-I](https://www.tax.ny.gov/pdf/2021/inc/it209i_2021.pdf) requires
a qualifying support order for a minor child living elsewhere and full
payment through the support collection unit. An adult dependent supplies
none of that evidence. TAXSIM has no fields for the order or payment.

### Oklahoma · 601–603

[2024 Form 511, p. 25](https://oklahoma.gov/content/dam/ok/en/tax/documents/forms/individuals/past-year/2024/511-Pkt-2024.pdf#page=25)
and [OAC 710:50-15-90](https://oklahoma.gov/content/dam/ok/en/tax/documents/resources/rules-and-policies/agency-rules/Chapter50-2022.pdf#page=74)
use the 2020 federal rules. [IRS Publication 596, rule 11](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=16)
requires age 25–64 without qualifying children.
[#617](https://github.com/PolicyEngine/taxsim/pull/617) already checks
this. Case 602 gets 5% of $538, or $26.90, and 603 gets 5% of $2,720.

### Wisconsin · 701–704

[Form 1 for 2021, line 26](https://www.revenue.wi.gov/TaxForms2021/2021-Form1-inst.pdf#page=26)
and [2025, line 30](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-Inst.pdf#page=26)
require at least one qualifying child. Both routines use the federal
child count. One child gives 4% × $2,720 = $108.80. The
[historical rules](older-dependents.md#wisconsin) include a child-based
federal credit in 1984–85, resident dependent children in 1989–91,
[the federal child definition from 1992](https://www.revenue.wi.gov/WisconsinTaxBulletin/77-05-92-WTB.pdf#page=6)
and [a separate 1994 calculation](https://www.revenue.wi.gov/WisconsinTaxBulletin/083law.pdf#page=5).
No Wisconsin source changes were necessary.

### Maryland · 801–821

[Tax-General §10-809](https://mgaleg.maryland.gov/2026RS/Statute_Web/gtg/10-809.pdf)
preserves refundable credits below the filing threshold. The
[2024 resident booklet, pp. 9–10](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=9)
sets the joint threshold with one spouse aged 65 at $30,750. The
refund-only return skips both state and county taxes.
[#263](https://github.com/PolicyEngine/taxsim/pull/263) already zeros
`staxbc` before computing credits. In 807–808 tax before credits moves
from zero at $30,749 to $637.08 at equality. Other credits can still
reduce net tax. [§10-704(c)–(d)](https://mgaleg.maryland.gov/2026RS/Statute_Web/gtg/10-704.pdf)
caps the ordinary county credit at county liability. TAXSIM has no
county input and excludes county tax and optional county refunds.

The remaining $0.96 in 801 came from using a continuous estimate of
$498.125 before the 45% refund. Maryland waives the federal minimum
age for the 24-year-old spouse. There is no federal credit to copy.
[Instruction 18, p. 22](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=22)
calls for a federal calculation ignoring that minimum. The
[2024 IRS table, p. 31](https://www.irs.gov/pub/irs-prior/p596--2024.pdf#page=31)
gives $496 in the joint zero-child column from $19,000 up to $19,050.
[Worksheet 21A, pp. 26–27](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=26)
gives $496 × 45% − $0 = **$223.20**. In 805 the 25-year-old qualifies
federally, so the ordinary continuous federal amount still passes
through. In 806 both spouses exceed the maximum age.

For the 2018–25 age waiver under **Option 88 (`extnd(88) == 1`)**, `eicmd19` implements the
[annual Publication 596 tables](md-worksheets.md#sources-by-year)
using the [federal parameters](federal-eitc.md#20092025). It looks up
earnings, then limits the amount using the higher of earnings and AGI.
A $50 band overlapping the plateau gets the peak. The last band stops
at the eligibility cutoff. To reproduce the printed columns, phase out
the unrounded peak through 2023 and the rounded peak from 2024, then
round the credit to dollars. Default mode (`extnd(88) == 0`) retains
TAXSIM's continuous rates so marginal rates stay smooth (`srate = 3.44%`
on case 801, vs the Option 88 table step in cases 815–821 where case 815
yields -$223.20 and case 821 crosses a $50 band). Regular federal and
non-waiver Maryland calculations retain their previous treatment.

## Verification

The normal build and full suite passed on the assigned branch (33,982
rows). All 88 new rows also matched under bounds checking, and the
bounds input checks passed. The uninitialized-variable and row-order
checks passed. The grid's eight convergence warnings matched the base
byte for byte. All 15 split tests passed. No new program units were
needed. The longest changed fixed-form line is 68 columns.

Additional comparisons on upstream and revised builds varied the
dependent among none, age 35 and age five. Wisconsin paid zero in every
childless case across 1977–2025 (294 cases including controls).
D.C. matched the schedules for ages 22 and 30 at $4,000 in every year
2015–25 (66 cases). California matched the eligibility rules at $3,000
for ages 17, 18, 22, 24, 25, 64 and 65 in 2015–25 (231 cases).

For the Maryland waiver, both ends of all 6,606 single and joint IRS
bands matched after applying the state rates, caps and tax before
credits. These checks used wages at each lower bound and one cent
below each upper bound, age 24 (18 in 2021) and an adult dependent.
All 16 exact cutoffs and 1,577 separate AGI checks also passed.

## Existing snapshot audit

All 91 changed records were checked against upstream main (`09c3c7c6`).
Only `v39`, total credits `v40`, net tax `siitax` and the state marginal
rate `srate` changed. Zero existing Maryland snapshot rows changed
because the Pub. 596 `$50`-band table for Maryland's age waiver is gated
on Option 88 (`extnd(88) == 1`).

**Maine, one row.** In
[fed-eitc-childless-age-dependents.csv](../tests/expected/fed-eitc-childless-age-dependents.csv)
ID 73 repeats 101. The 25% rate raises `v39` from 64.56 to 134.50 and
`v40` from 269.56 to 339.50. Net tax falls from -269.56 to -339.50.
The credit stays on its plateau and the marginal rate is unchanged.

### New York · 90 rows

All are in [state-property-credits-ny-ct-co.csv](../tests/expected/state-property-credits-ny-ct-co.csv).
IDs 30687–30698 are age 65 and 30819–30896 are age 70. Each is a 2020
single return without children. Every new `v39` is zero. Only the EIC
disappears from total credits. The property and household credit
calculations are unchanged. The marginal rates lose the EIC phase-in,
phaseout or household-credit offset. The property credit's own steps
and option 88 rounding still apply.

| IDs | v39 removed | v40 | siitax | srate |
|---|---:|---:|---:|---:|
| 30687, 30689, 30691, 30693 | 160.65 | 433.65 → 273.00 | -433.65 → -273.00 | -0.60 → 1.70 |
| 30688, 30690, 30692, 30694 | 160.65 | 433.65 → 273.00 | -433.65 → -273.00 | -2.30 → 0 |
| 30695, 30696, 30697, 30698 | 160.65 | 160.65 → 0 | -160.65 → 0 | -2.29 → 0 |
| 30819, 30823 | 22.96 | 397.95 → 374.99 | -397.95 → -374.99 | -0.59 → 1.70 |
| 30820 | 22.96 | 397.96 → 375.00 | -397.96 → -375.00 | — |
| 30821 | 22.96 | 397.95 → 374.99 | -397.95 → -374.99 | -0.60 → 1.70 |
| 30822, 30824 | 22.96 | 380.96 → 358.00 | -380.96 → -358.00 | -2.29 → 0 |
| 30825 | 45.91 | 403.90 → 357.99 | -403.90 → -357.99 | -0.59 → 1.70 |
| 30826 | 45.91 | 403.91 → 358.00 | -403.91 → -358.00 | — |
| 30827, 30829 | 45.91 | 403.90 → 357.99 | -403.90 → -357.99 | -0.60 → 1.70 |
| 30828, 30830 | 45.91 | 386.91 → 341.00 | -386.91 → -341.00 | -2.29 → 0 |
| 30831, 30835 | 68.86 | 409.85 → 340.99 | -409.85 → -340.99 | -0.59 → 1.70 |
| 30832 | 68.86 | 409.86 → 341.00 | -409.86 → -341.00 | — |
| 30833 | 68.86 | 409.85 → 340.99 | -409.85 → -340.99 | -0.60 → 1.70 |
| 30834 | 68.86 | 392.86 → 324.00 | -392.86 → -324.00 | -2.29 → 0 |
| 30836 | 68.86 | 392.86 → 324.00 | -392.86 → -324.00 | -2.30 → 0 |
| 30837, 30841 | 91.81 | 415.80 → 323.99 | -415.80 → -323.99 | -0.59 → 1.70 |
| 30838 | 91.81 | 415.81 → 324.00 | -415.81 → -324.00 | — |
| 30839 | 91.81 | 415.80 → 323.99 | -415.80 → -323.99 | -0.60 → 1.70 |
| 30840 | 91.81 | 398.81 → 307.00 | -398.81 → -307.00 | -2.30 → 0 |
| 30842 | 91.81 | 398.81 → 307.00 | -398.81 → -307.00 | -2.29 → 0 |
| 30843, 30845 | 114.76 | 421.75 → 306.99 | -421.75 → -306.99 | -0.60 → 1.70 |
| 30844 | 114.76 | 421.76 → 307.00 | -421.76 → -307.00 | — |
| 30846, 30848 | 114.76 | 404.76 → 290.00 | -404.76 → -290.00 | -2.29 → 0 |
| 30847 | 114.76 | 421.75 → 306.99 | -421.75 → -306.99 | -0.59 → 1.70 |
| 30849, 30853 | 137.71 | 427.70 → 289.99 | -427.70 → -289.99 | -0.59 → 1.70 |
| 30850 | 137.71 | 427.71 → 290.00 | -427.71 → -290.00 | — |
| 30851 | 137.71 | 427.70 → 289.99 | -427.70 → -289.99 | -0.60 → 1.70 |
| 30852, 30854 | 137.71 | 410.71 → 273.00 | -410.71 → -273.00 | -2.29 → 0 |
| 30855, 30857, 30859 | 160.66 | 433.65 → 272.99 | -433.65 → -272.99 | -0.60 → 1.70 |
| 30856 | 160.66 | 433.66 → 273.00 | -433.66 → -273.00 | — |
| 30858 | 160.66 | 416.66 → 256.00 | -416.66 → -256.00 | -2.30 → 0 |
| 30860 | 160.66 | 416.66 → 256.00 | -416.66 → -256.00 | -2.29 → 0 |
| 30861, 30863, 30865 | 161.38 | 417.39 → 256.01 | -417.37 → -255.99 | 5.70 → 1.70 |
| 30862 | 161.38 | 417.40 → 256.02 | -417.38 → -256.00 | — |
| 30864, 30866 | 161.38 | 400.40 → 239.02 | -400.38 → -239.00 | 4.00 → 0 |
| 30867, 30871 | 116.55 | 395.56 → 279.01 | -355.54 → -238.99 | 8.00 → 1.70 |
| 30868 | 116.55 | 395.57 → 279.02 | -355.55 → -239.00 | — |
| 30869 | 116.55 | 395.56 → 279.01 | -355.54 → -238.99 | 7.99 → 1.70 |
| 30870, 30872 | 116.55 | 378.57 → 262.02 | -338.55 → -222.00 | 6.30 → 0 |
| 30873 | 87.47 | 355.61 → 268.15 | -275.59 → -188.13 | 8.00 → 5.66 |
| 30874 | 88.62 | 355.62 → 267.00 | -275.60 → -186.98 | — |
| 30875 | 87.46 | 355.61 → 268.15 | -275.59 → -188.13 | 8.00 → 5.66 |
| 30876, 30878 | 88.62 | 338.62 → 250.00 | -258.60 → -169.98 | 6.30 → 4.00 |
| 30877 | 87.46 | 355.61 → 268.15 | -275.59 → -188.12 | 7.99 → 5.66 |
| 30879, 30881 | 64.13 | 315.66 → 251.53 | -195.64 → -131.51 | 8.00 → 5.66 |
| 30880 | 65.67 | 315.67 → 250.00 | -195.65 → -129.98 | — |
| 30882, 30884 | 65.67 | 298.67 → 233.00 | -178.65 → -112.98 | 6.30 → 4.00 |
| 30883 | 64.13 | 315.66 → 251.53 | -195.64 → -131.51 | 7.99 → 5.66 |
| 30885 | 40.80 | 275.71 → 234.91 | -115.69 → -74.90 | 7.99 → 5.66 |
| 30886 | 42.72 | 275.72 → 233.00 | -115.70 → -72.98 | — |
| 30887 | 40.80 | 275.71 → 234.91 | -115.69 → -74.89 | 7.99 → 5.66 |
| 30888, 30890 | 42.72 | 258.72 → 216.00 | -98.70 → -55.98 | 6.30 → 4.00 |
| 30889 | 40.80 | 275.71 → 234.91 | -115.69 → -74.89 | 8.00 → 5.66 |
| 30891 | 17.46 | 235.76 → 218.30 | -35.74 → -18.28 | 8.00 → 5.66 |
| 30892 | 19.77 | 235.77 → 216.00 | -35.75 → -15.98 | — |
| 30893, 30895 | 17.46 | 235.76 → 218.30 | -35.74 → -18.28 | 7.99 → 5.66 |
| 30894 | 19.77 | 218.77 → 199.00 | -18.75 → 1.02 | 6.29 → 4.00 |
| 30896 | 19.77 | 218.77 → 199.00 | -18.75 → 1.02 | 6.30 → 4.00 |
