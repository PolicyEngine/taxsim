# Kentucky dividends, TAXSIM [#319](https://github.com/PolicyEngine/taxsim/issues/319)

**Historical comparison.** The tables below describe the first version of
the dividend change. Later revisions of [#342](https://github.com/PolicyEngine/taxsim/pull/342)
also apply the personal credits for 1977–89 and 2004 and remove the taxable
part of the dividend offset through 2004, including on a marginal pass from
zero. The current
[personal credit examples](../tests/cases/ky-dividend-personal.csv) give
$1,089.68 in 1980, $1,210.63 in 1986 and $1,257.88 in 1988 for the
$90 example. See the [credit limits](../tests/cases/ky-dividend-credit.csv)
and [pending deduction elections](../tests/pending/ky/README.md) for
the continuous calculations and the federal effects of changing trials.

For 1990, [KRS 141.010(10)(f)–(g)][cle] limited the federal income tax
deduction to payments for earlier years. TAXSIM has no input for those
payments or refunds and assumes zero for both. In the
[1990 cases](../tests/cases/ky-federal-deduction-1990.csv), a single filer
with $30,000 of wages owes $1,541.00, or $1,546.40 with $90 of dividends.

## Original analysis

For an individual receiving ordinary eligible dividends, Kentucky applied **one federal exclusion** under the federal code it adopted. I found no independent Kentucky dollar allowance in 1977–97. Federal AGI in TAXSIM already accounts for the exclusion through 1986. Kentucky still used the pre-repeal code in **1987–89**. In **1990** it adopted the repeal.

For the issue's single 40-year-old earning $30,000 with $90 of dividends, Kentucky tax changes from $1,104.28 to $1,109.68 in 1980, $1,225.23 to $1,230.63 in 1986 and $1,541.00 to $1,546.40 in 1995. It stays $1,277.88 in 1988 and $1,513.40 in 1998. In 1988 the dividend increases deductible federal tax by $25.20, so Kentucky tax still falls by $1.51 relative to no dividends.

**1981 remains unverified.** The best evidence points to a dividend-only limit of $100 per recipient. I removed the demonstrable second subtraction and left the federal combined calculation in place pending primary confirmation. The 1981 tests cover both thresholds and quantify the remaining difference below. The precise 1977–79 code dates are also unverified, but the applicable federal dividend limit was unchanged.

## Law by calendar tax year

The [KRS 141.010 history, pp. 5–6][history] identifies the amending acts. The table gives the code date for individual income, which can differ from dates for depreciation or corporate taxpayers. Unqualified chapters are from the year in the first column. Legislative Record links give the synopsis and action history. They do not supply complete enacted text.

For **1977–80** I could not verify the precise annual text in a contemporaneous statute or return. The dividend-only treatment follows the 1974 amendment as described in the legal surveys and the federal rule in those years. The 1980 reference date comes from the later opinion digest. For **1982–85** the legislature identified the prior code explicitly in 1986. The start of that period relies on the opinion digest and contemporary survey. None of those uncertainties supports a second exclusion.

| Year | IRC reference at Dec 31 | Eligible amount excluded | Evidence and Kentucky Acts affecting §141.010 |
|---|---|---|---|
| 1977 | Unverified | $100 per recipient | 1976 ch. 155 §7. [1974 change][wh74], [1976 survey][wh76], [Brown, notes 1–3 and 6][brown]. |
| 1978–79 | Unverified | $100 per recipient | 1978 ch. 233 §10. [1978 survey, §I][wh78], [1978 IRS instructions p. 8][irs78]. |
| 1980 | 1979, from the OAG digest | $100 per recipient | Ch. 176 §§1, 4 (HB 299). [Compiler's notes and OAG 82-398][oag], [ACIR table 81][acir80]. |
| 1981 | Apparently 1979 plus certain 1981 changes | Likely $100 per recipient, **unverified** | [OAG digest][oag], [1980 federal act §404][pl80], [1981 federal act §302][pl81]. |
| 1982–83 | 1981 | $100, $200 joint | 1982 ch. 105 §1 and ch. 166 §15. [OAG digest][oag], [1982 survey pp. 10–13 of PDF][wh82], [1986 HB 894][hb894] identifying prior code. |
| 1984 | 1981 | $100, $200 joint | Ch. 378 §1. [LRC bulletin 160 pp. 33–34][ib160] confirms the skipped code update. |
| 1985 | 1981 | $100, $200 joint | First extra session ch. 6, V §14. [HB 894][hb894] and [ACIR table 60][acir85]. |
| 1986 | 1985 | $100, $200 joint | Ch. 459 §3. [HB 894][hb894] applies after 1985. |
| 1987 | 1985 | $100, $200 joint | [HB 894][hb894], [LRC bulletin 160][ib160]. The [federal repeal][pl86] was still a pending state policy choice. |
| 1988 | 1985 | $100, $200 joint | Ch. 174 §1. The general updates in [HB 790][hb790], [926][hb926] and [949][hb949] did not pass. [ACIR's 1988 table][acir88] confirms the allowance. |
| 1989 | 1985 | $100, $200 joint | No intervening §141.010 amendment. [ACIR 1989][acir89], [1990 change reviewed by Bakija p. 153][bakija]. |
| 1990 | 1989 | $0 | Ch. 476, VII D §630 ([HB 940][hb940]), also ch. 163 §8, ch. 242 §2 and ch. 303 §1. [Revenue Cabinet p. 4][cabinet], [statute reprint pp. 125–26][cle]. |
| 1991 | 1989, inferred | $0 | [Revenue Cabinet rule §1(2)][kar92] uses both the 1989 and 1991 codes over 1991–93. |
| 1992–93 | 1991 | $0 | 1992 ch. 165 §1, [HB 401][hb401]. The exact first year is inferred from [the rule][kar92] and [1993 instructions, PDF p. 165][cle93]. Either date is post-repeal. |
| 1994 | 1993 | $0 | Ch. 45 §§1, 3. [HB 107 as amended][hb107], [compiler's notes][oag]. |
| 1995 | 1993 | $0 | Second extra session ch. 1 §1 changed [pensions][hb1]. See prior text in [1996 ch. 69][acts96]. |
| 1996 | 1995 | $0 | [Ch. 69 §§1–2][acts96], [Revenue Cabinet bulletin][alert], [740][f96] and [instructions pp. 4–7][i96]. |
| 1997 | 1997 | $0 | [1998 ch. 1 §§1–3][acts98] applied to years beginning after 1996. [740][f97] and [instructions pp. 4–7][i97]. |
| 1998 control | 1997 | $0 | [740][f98] and [instructions pp. 9, 11–13][i98]. |

### What the allowance covered

* **Tax base.** KRS 141.010(9)–(11) used IRC §61 gross income and §62 deductions with Kentucky changes and prohibited deducting an item twice. [KRS 141.050(1)][conform] directs conformity where Kentucky law agrees. [Brown][brown] reproduces an earlier version for tax year 1970. Kentucky's older forms recomputed income, including a separate Schedule B, before the switch to a direct federal AGI entry. See [the LRC's 1984 discussion, pp. 19–20][ib144] and [1982 survey][wh82]. TAXSIM uses federal AGI as a shortcut in both periods.
* **Recipients.** [Whiteside, pp. 372–73][wh74] reports that 1974 ch. 163 §2 ended both the denial of the federal exclusion and a Kentucky bank-stock exception. The broad dividend provision in [§141.010(12)(b)][acts96] applies to corporate recipients. [Refiners Oil][oil] explains Kentucky's use of the federal dividend definition. For individuals, §116 generally covered eligible domestic corporation dividends, subject to the statutory exceptions and fund distribution rules. Capital gains, return of capital and foreign dividends do not qualify. Kentucky treatment of exempt interest passed through a mutual fund is a separate matter, see [1997 instructions, line 38][i97]. TAXSIM has one dividend input. These cases assume eligible ordinary cash dividends.
* **Limits.** Through 1980 each spouse needed their own dividends to use their $100, even on a joint return ([Joint Committee, p. 11][jct]). For 1981 [PL 96-223 §404][pl80] combined eligible interest and dividends up to $200 or $400 joint. [PL 97-34 §302(b),(d)][pl81] shortened that rule to one year, then gave $100 or a pooled $200 joint. [PL 99-514 §612][pl86] ended §116 for years beginning after 1986. A separate filer and a dependent filing their own return are each one individual. The tests assume equal ownership for couples, since TAXSIM cannot specify ownership. [103 KAR 17:020 §2][kar76] distinguishes joint from separate computations on a combined form.
* **1981 gap.** The [annotation to KRS 141.010 summarizing OAG 82-398][oag] indicates that Kentucky gave the 1981 Economic Recovery Tax Act its own effective dates but adopted other post-1979 changes only after 1981. The combined exclusion originated in the 1980 act. The 1981 act shortened its sunset and restored dividends alone from 1982. That points to **no** combined Kentucky exclusion in 1981. I could not confirm the application clause from ch. 105, the 1981 Schedule B, or the full opinion. The [Attorney General's site][ag] directs pre-1992 opinion requests to the office. No request was made.
* **Conflicting evidence.** [ACIR's 1990][acir90] and [1993][acir93] tables still list the old allowance. The [1989-code version of §141.010][cle] has no individual dividend adjustment, the [1992][hb401] and [1994][hb107] changes did not create one, and the [1996 Act][acts96] prints the same result. The statute and Revenue Cabinet evidence outweigh the repeated table entry.
* **Form coverage.** The [archived Revenue Cabinet directory][directory] covers 1996 and 1997. Form 740 lines 6–10 use additions and subtractions on page 2, Parts II–III, lines 38–50. No separate Schedule M was needed. I found no earlier 740 or corresponding schedules in the accessible [Revenue][dor], [state archive][kdla], [Internet Archive][ia], [HathiTrust][hathi] or [GovInfo][govinfo] holdings. [HeinOnline][hein] lists the older session laws but I could not inspect those volumes. I have identified unsupported dates separately from the evidence against a second allowance.

## Change and checks

In [18ky.for](../src/18ky.for) the state adjustment now applies to actual dividends only in 1987–89. The old `divexc` call was zero then. `mstat=6` has `d(7)=1`, a joint return has 2, and `mstat=8` has 0 for exemption purposes but still gets a $100 dividend limit. In earlier years federal routines already use filing status. No federal code or other Kentucky rule changed.

[The CSV reader](../src/taxsim.for) adds $0.001 even at zero. Removing the old treatment outright changed printed amounts on 236 zero-dividend cases. The zero-input branch uses the original value in `d(176)` and preserves the old rounding even on a marginal dividend pass. Case 198109 exposes a one-cent AGI difference without this guard. Case 199513 checks `mtr=12`.

### 1985 interest, left unchanged

**Yes, on the adopted-code evidence.** [ERTA §302(a),(d)][interest] allowed 15% of qualifying net interest up to a base of $3,000 ($6,000 joint) starting in 1985. [PL 98-369 §16][repeal] repealed it federally in 1984. [Kentucky's 1981 reference][hb894] omitted that repeal until 1986. I could not verify this on a 1985 return.

Case **198510** is single with $30,000 wages, $3,000 qualifying interest and no dividends. The exclusion would be $450. `excli` caps the **base** at $450, giving $67.50. Both builds show $33,000 − $6,615.92 − $67.50 = $26,316.58 Kentucky AGI and $1,339.99 tax. Using $450 gives $25,934.08 and $1,317.04 with other model choices fixed, a $22.95 difference.

### Six independent Form 740 calculations

On [1996][i96] and [1997][i97] Forms 740, line 6 includes all dividends, lines 7 and 9 are zero, and line 10 equals line 6. Subtract the [line 11 deduction][std] for line 12. Use the optional line 13 rate schedule and one $20 credit. These singles have no low-income or care credit, so line 18 equals line 13.

| ID | Lines 6 and 10 | Line 12 | Lines 13 and 18 |
|---|---:|---:|---|
| 199601 | 30,000 + 99 = 30,099 | 30,099 − 650 = 29,449 | 280 + 0.06 × 21,449 − 20 = **1,546.94** |
| 199602 | 30,000 + 100 = 30,100 | 30,100 − 650 = 29,450 | 280 + 0.06 × 21,450 − 20 = **1,547.00** |
| 199603 | 30,000 + 101 = 30,101 | 30,101 − 650 = 29,451 | 280 + 0.06 × 21,451 − 20 = **1,547.06** |
| 199701 | 30,000 + 99 = 30,099 | 30,099 − 900 = 29,199 | 280 + 0.06 × 21,199 − 20 = **1,531.94** |
| 199702 | 30,000 + 100 = 30,100 | 30,100 − 900 = 29,200 | 280 + 0.06 × 21,200 − 20 = **1,532.00** |
| 199703 | 30,000 + 101 = 30,101 | 30,101 − 900 = 29,201 | 280 + 0.06 × 21,201 − 20 = **1,532.06** |

For **199705**, the federal joint couple can use the two Kentucky columns. Each has $30,100 income and a $900 deduction. Two times $1,532 gives $3,064. One Kentucky joint computation would use one $900 deduction and two credits, giving $3,318. TAXSIM takes the lower liability.

### All [237 inputs](../tests/cases/ky-dividend-exclusion.csv) and [expected outputs](../tests/expected/ky-dividend-exclusion.csv)

IDs are the year followed by the suffix. In each cell the figures follow suffix order. Years with identical results share a line. Suffixes 01–03 are single with $99/$100/$101, 04–06 joint with $199/$200/$201, 07 separate and 08 a dependent's return, each with $101. Each spouse earns $30,000. Suffix 09 is single with zero dividends ($30,002 wages in 1981). For 1990 onward, where the legal exclusion is zero, 10 tests $1 and 11–12 test $0/$1 joint. Negative dividends do not define a lower threshold. 199513 repeats 09 for a dividend marginal rate.

For 1981, 11–18 repeat 01–08 around $200/$400. 198119 has $150 dividends and $60 interest. 198120 has $200 interest alone. 198510 is the interest example above.

**Main and patch** are dollar amounts of `siitax`. **Taxable** is the legal portion of dividends plus any interest in these cases, before the federal tax deduction. **Tax at law** applies just that treatment to TAXSIM's other assumptions. An equals sign means the exact patch figures in that row. The 1981 estimates assume the unverified dividend-only rule. Every extra dollar of these receipts is in the 6% bracket, so the estimates add 6% of the difference in taxable receipts. For 198119 the model taxes $10 and the likely Kentucky rule taxes $110, giving a $6 difference.

These comparisons isolate the issue. They do not certify unrelated parts of historical returns. In particular, the code omits the ordinary $20 [personal credit][kar76] through 1989, uses current federal liability for 1990 where [§141.010(10)(f)–(g)][cle] addresses earlier-year payments and refunds, and omits the dependent's own $20 credit allowed in the [1997 instructions p. 4][i97]. For example, the full 1997 form gives $1,532.06 for 199708. Both builds give $1,552.06 because of the credit. None of these other calculations changed.

| Year(s) | Suffix | Main | Patch | Taxable | Tax at law |
|---|---|---:|---:|---:|---:|
| 1977–78 | 01–03 | 1082.11 / 1082.05 / 1082.08 | 1088.05 / 1088.05 / 1088.08 | 0 / 0 / 1 | = |
| 1977–78 | 04–06 | 2034.26 / 2034.20 / 2034.23 | 2046.20 / 2046.20 / 2046.23 | 0 / 0 / 1 | = |
| 1977–78 | 07–09 | 971.56 / 1067.83 / 1088.05 | 977.56 / 1067.83 / 1088.05 | 1 / 1 / 0 | = |
| 1979–80 | 01–03 | 1103.74 / 1103.68 / 1103.71 | 1109.68 / 1109.68 / 1109.71 | 0 / 0 / 1 | = |
| 1979–80 | 04–06 | 1988.18 / 1988.12 / 1988.15 | 2000.12 / 2000.12 / 2000.15 | 0 / 0 / 1 | = |
| 1979–80 | 07–09 | 994.09 / 1083.31 / 1109.68 | 1000.09 / 1083.31 / 1109.68 | 1 / 1 / 0 | = |
| 1981 | 01–03 | 1109.38 / 1109.32 / 1109.32 | 1115.32 / 1115.32 / 1115.32 | 0 / 0 / 1 | 1115.32 / 1115.32 / 1115.38 |
| 1981 | 04–06 | 2002.20 / 2002.14 / 2002.14 | 2014.14 / 2014.14 / 2014.14 | 0 / 0 / 1 | 2014.14 / 2014.14 / 2014.20 |
| 1981 | 07–09 | 1001.07 / 1089.25 / 1115.39 | 1007.07 / 1089.25 / 1115.39 | 1 / 1 / 0 | 1007.13 / 1089.31 / 1115.39 |
| 1981 | 11–13 | 1109.32 / 1109.32 / 1109.36 | 1115.32 / 1115.32 / 1115.36 | 99 / 100 / 101 | 1121.26 / 1121.32 / 1121.36 |
| 1981 | 14–16 | 2002.14 / 2002.14 / 2002.17 | 2014.14 / 2014.14 / 2014.17 | 199 / 200 / 201 | 2026.08 / 2026.14 / 2026.17 |
| 1981 | 17–18 | 1001.10 / 1089.29 | 1007.10 / 1089.29 | 101 / 101 | 1013.10 / 1095.29 |
| 1981 | 19–20 | 1109.66 / 1115.32 | 1115.66 / 1115.32 | 110 / 200 | 1121.66 / 1127.32 |
| 1982 | 01–03 | 1148.74 / 1148.68 / 1148.72 | 1154.68 / 1154.68 / 1154.72 | 0 / 0 / 1 | = |
| 1982 | 04–06 | 2140.16 / 2140.10 / 2140.13 | 2152.10 / 2152.10 / 2152.13 | 0 / 0 / 1 | = |
| 1982 | 07–09 | 1050.28 / 1130.72 / 1154.68 | 1056.28 / 1130.72 / 1154.68 | 1 / 1 / 0 | = |
| 1983 | 01–03 | 1188.04 / 1187.98 / 1188.02 | 1193.98 / 1193.98 / 1194.02 | 0 / 0 / 1 | = |
| 1983 | 04–06 | 2269.22 / 2269.16 / 2269.20 | 2281.16 / 2281.16 / 2281.20 | 0 / 0 / 1 | = |
| 1983 | 07–09 | 1098.62 / 1172.42 / 1193.98 | 1104.62 / 1172.42 / 1193.98 | 1 / 1 / 0 | = |
| 1984 | 01–03 | 1208.68 / 1208.62 / 1208.66 | 1214.62 / 1214.62 / 1214.66 | 0 / 0 / 1 | = |
| 1984 | 04–06 | 2313.98 / 2313.92 / 2313.96 | 2325.92 / 2325.92 / 2325.96 | 0 / 0 / 1 | = |
| 1984 | 07–09 | 1122.80 / 1194.26 / 1214.62 | 1128.80 / 1194.26 / 1214.62 | 1 / 1 / 0 | = |
| 1985 | 01–03 | 1216.92 / 1216.86 / 1216.91 | 1222.86 / 1222.86 / 1222.91 | 0 / 0 / 1 | = |
| 1985 | 04–06 | 2334.12 / 2334.06 / 2334.10 | 2346.06 / 2346.06 / 2346.10 | 0 / 0 / 1 | = |
| 1985 | 07–09 | 1132.87 / 1204.07 / 1222.86 | 1138.87 / 1204.07 / 1222.86 | 1 / 1 / 0 | = |
| 1985 | 10 | 1339.99 | 1339.99 | 2550 | 1317.04 |
| 1986 | 01–03 | 1224.69 / 1224.63 / 1224.67 | 1230.63 / 1230.63 / 1230.67 | 0 / 0 / 1 | = |
| 1986 | 04–06 | 2354.26 / 2354.20 / 2354.24 | 2366.20 / 2366.20 / 2366.24 | 0 / 0 / 1 | = |
| 1986 | 07–09 | 1142.94 / 1211.23 / 1230.63 | 1148.94 / 1211.23 / 1230.63 | 1 / 1 / 0 | = |
| 1987 | 01–03 | 1265.29 / 1265.27 / 1265.32 | 1265.29 / 1265.27 / 1265.32 | 0 / 0 / 1 | = |
| 1987 | 04–06 | 2431.18 / 2431.16 / 2431.20 | 2431.18 / 2431.16 / 2431.20 | 0 / 0 / 1 | = |
| 1987 | 07–09 | 1215.62 / 1237.04 / 1266.95 | 1215.62 / 1231.04 / 1266.95 | 1 / 1 / 0 | = |
| 1988 | 01–03 | 1277.73 / 1277.71 / 1277.75 | 1277.73 / 1277.71 / 1277.75 | 0 / 0 / 1 | = |
| 1988 | 04–06 | 2492.23 / 2492.21 / 2492.25 | 2492.23 / 2492.21 / 2492.25 | 0 / 0 / 1 | = |
| 1988 | 07–09 | 1246.15 / 1250.99 / 1279.39 | 1246.15 / 1244.99 / 1279.39 | 1 / 1 / 0 | = |
| 1989 | 01–03 | 1285.96 / 1285.94 / 1285.98 | 1285.96 / 1285.94 / 1285.98 | 0 / 0 / 1 | = |
| 1989 | 04–06 | 2506.78 / 2506.76 / 2506.81 | 2506.78 / 2506.76 / 2506.81 | 0 / 0 / 1 | = |
| 1989 | 07–09 | 1253.43 / 1258.38 / 1287.62 | 1253.43 / 1252.38 / 1287.62 | 1 / 1 / 0 | = |
| 1990 | 01–03 | 1276.28 / 1276.26 / 1276.30 | 1282.22 / 1282.26 / 1282.30 | 99 / 100 / 101 | = |
| 1990 | 04–06 | 2484.26 / 2484.25 / 2484.29 | 2496.20 / 2496.25 / 2496.29 | 199 / 200 / 201 | = |
| 1990 | 07–09 | 1242.17 / 1267.86 / 1277.94 | 1248.17 / 1267.86 / 1277.94 | 101 / 101 / 0 | = |
| 1990 | 10–12 | 1277.92 / 2487.61 / 2487.59 | 1277.98 / 2487.61 / 2487.65 | 1 / 0 / 1 | = |
| 1991–96 | 01–03 | 1541.00 / 1541.00 / 1541.06 | 1546.94 / 1547.00 / 1547.06 | 99 / 100 / 101 | = |
| 1991–96 | 04–06 | 3082.00 / 3082.00 / 3082.06 | 3093.94 / 3094.00 / 3094.06 | 199 / 200 / 201 | = |
| 1991–96 | 07–09 | 1541.06 / 1567.06 / 1541.00 | 1547.06 / 1567.06 / 1541.00 | 101 / 101 / 0 | = |
| 1991–96 | 10–12 | 1541.00 / 3082.00 / 3082.00 | 1541.06 / 3082.00 / 3082.06 | 1 / 0 / 1 | = |
| 1995 | 13 | 1541.00 | 1541.00 | 0 | = |
| 1997 | 01–03 | 1526.00 / 1526.00 / 1526.06 | 1531.94 / 1532.00 / 1532.06 | 99 / 100 / 101 | = |
| 1997 | 04–06 | 3052.00 / 3052.00 / 3052.06 | 3063.94 / 3064.00 / 3064.06 | 199 / 200 / 201 | = |
| 1997 | 07–09 | 1526.06 / 1552.06 / 1526.00 | 1532.06 / 1552.06 / 1526.00 | 101 / 101 / 0 | = |
| 1997 | 10–12 | 1526.00 / 3052.00 / 3052.00 | 1526.06 / 3052.00 / 3052.06 | 1 / 0 / 1 | = |
| 1998 | 01–03 | 1513.94 / 1514.00 / 1514.06 | 1513.94 / 1514.00 / 1514.06 | 99 / 100 / 101 | = |
| 1998 | 04–06 | 3027.94 / 3028.00 / 3028.06 | 3027.94 / 3028.00 / 3028.06 | 199 / 200 / 201 | = |
| 1998 | 07–09 | 1514.06 / 1534.06 / 1508.00 | 1514.06 / 1534.06 / 1508.00 | 101 / 101 / 0 | = |
| 1998 | 10–12 | 1508.06 / 3016.00 / 3016.06 | 1508.06 / 3016.00 / 3016.06 | 1 / 0 / 1 | = |

### Comparison with 9bb9f6060bba

Both executables ran serially with `idtl=2`. The seeded comparison used Python `Random(319)`, 1,000 returns per year, 1977–2025. It mixed single, joint, separate and dependent returns, ages, dependents, wages, interest, gains/losses, pensions, property tax and mortgage interest. Every fifth return had zero dividends. Other dividends included the thresholds, neighboring values and random amounts through $8,000.

| Year | Any field | KY tax | Year | Any field | KY tax |
|---|---:|---:|---|---:|---:|
| 1977 | 670 | 665 | 1988 | 117 | 117 |
| 1978 | 692 | 681 | 1989 | 123 | 122 |
| 1979 | 674 | 664 | 1990 | 670 | 656 |
| 1980 | 662 | 654 | 1991 | 660 | 643 |
| 1981 | 684 | 673 | 1992 | 671 | 654 |
| 1982 | 688 | 675 | 1993 | 669 | 654 |
| 1983 | 674 | 663 | 1994 | 656 | 642 |
| 1984 | 673 | 663 | 1995 | 668 | 641 |
| 1985 | 671 | 664 | 1996 | 681 | 659 |
| 1986 | 664 | 659 | 1997 | 682 | 664 |
| 1987 | 133 | 131 | 1998–2025, each | 0 | 0 |

* **12,482 of 49,000** changed, all with a Kentucky AGI change. 12,244 changed `siitax`. The 1987–89 changes are dependents. All 9,800 zero-dividend and all 28,000 post-1997 rows matched exactly. A further 176 zero-dividend rows across the four statuses matched at both wage and dividend marginal rates.
* **Largest absolute change, −$304.73.** Row 707, 1977, joint ages 53/56, wages $50,190/$58,252 and $90 dividends, moved from $3,494.06 to $3,189.33. Both builds warned at 21 passes. Tracing the state tax deduction showed a two-pass cycle on main and a three-pass cycle here. On the last pass federal itemized deductions went from $0 to $3,200.46 and federal tax from $42,151 to $47,319.76. The Kentucky change is 6% × ($90 − $5,168.76). This is an unstable result. Main warned on 70 returns, the patch on 66, all in 1977–78 and all 66 also on main.
* **Largest change without a warning, +$95.65.** Row 17582 in 1994 had $100 dividends. Kentucky AGI crossed $20,000 from $19,976 to $20,076. The $6 tax increase plus an $89.65 reduction in credits took tax from $764.63 to $860.28.
* Federal liability moved on 8,880 returns. Federal AGI and payroll taxes always matched. Rerunning all 21,000 through 1997 with option 91 set to 1 (one pass, no state deduction carried forward) left **every federal liability and rate identical**. Holding the filing calculation fixed as well, separately for option 51 values 1, 2 and 3, left every federal column identical.

**Four exceptions to the federal detail check.** Even with the Kentucky tax deduction disabled, four returns changed federal detail fields under automatic itemization. [TAXSIM selects the lower combined tax](../src/tcalc.for), taking the standard deduction on a tie. On main the Kentucky low-income credit eliminated tax in both calculations. Corrected Kentucky AGI exceeded $5,000, reducing the credit to 50%. Itemizing now saves Kentucky tax while leaving federal tax unchanged. Both builds report zero final state tax on these four. Keeping the old federal fields would require changing the filing choice or the state tax calculation beyond this dividend fix.

| Random ID | Year | KY AGI, main → patch | Patched KY tax if standard | Federal detail changes, main → patch |
|---|---|---:|---:|---|
| 14374 | 1991 | 4,946 → 5,046 | 42.92 | `v13` 3,400 → 0, `v17` 0 → 11,660, `v26` 5,046 → 0 |
| 15218 | 1992 | 4,972 → 5,072 | 13.44 | `v13` 5,250 → 0 |
| 17569 | 1994 | 4,936 → 5,036 | 32.72 | `v13` 5,600 → 0, `v17` 0 → 17,583, `v26` 5,036 → 0 |
| 20347 | 1997 | 4,947 → 5,046 | 17.92 | `v13` 6,050 → 0 |

`v13` reports the zero bracket amount, `v17` itemized deductions and `v26` alternative minimum income. The same four changes occur with normal iteration. The two extrema and four exceptions can be replayed with these inputs.

```csv
taxsimid,year,state,mstat,page,sage,depx,pwages,swages,dividends,intrec,ltcg,pensions,proptax,mortgage,idtl
707,1977,18,2,53,56,0,50190,58252,90,0,0,0,0,0,2
17582,1994,18,1,61,0,2,13798,0,100,0,-1845,8023,0,0,2
14374,1991,18,1,62,0,0,1428,0,399,0,0,3219,4549,7111,2
15218,1992,18,1,51,0,3,2566,0,399,2107,0,0,2244,1528,2
17569,1994,18,1,24,0,1,4936,0,100,0,0,0,5536,12047,2
20347,1997,18,1,32,0,2,4947,0,99,0,0,0,3426,10676,2
```

### Regression checks

No existing expected row moved. 153 of the 237 new cases differ from main. For each build I independently checked the AGI adjustment and rate schedule against all 237 rows using the returned federal tax. 1977 is TAXSIM's first state year. A 1976 Kentucky control cannot run. The first-year zero-dividend controls, unchanged single and joint 1987–89 rows and all of 1998 check the boundaries.

| Command | Final output |
|---|---|
| `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 tools/build.sh` | `built build/taxsim` |
| `python3 tests/run.py` | `TOTAL: 374/460 rows agree with PolicyEngine` · `Output matches tests/expected.` |
| `python3 tests/test_split.py` | `Ran 15 tests in 43.544s` · `OK` |
| `python3 tests/test_exchange.py` | `Ran 4 tests in 6.683s` · `OK` |
| `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0 FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh` | `No test case depends on an unset local variable.` |

The uninitialized-variable check also emitted iteration warnings on existing non-Kentucky cases.

### Suggested pull request

**Count Kentucky's dividend exclusion once and end it in 1990 (#319)**

Use the dividend treatment already in federal AGI through 1986. Apply Kentucky's frozen 1985 code in 1987–89, including one allowance for a dependent filing their own return. Remove the subtraction after Kentucky adopted the 1989 code. Preserve zero-dividend results. The 1981 combined federal rule remains provisional pending direct Kentucky evidence. Leave 1985 interest unchanged.

Adds 237 cases covering 1977–98. All regression checks pass. Across 49,000 random returns, zero dividends and years after 1997 have no changes. See the report for iterations that failed to converge in 1977–78 and four low-income returns where the filing choice changed federal detail fields without changing federal tax.

[history]: https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=57913#page=6
[wh74]: https://web.archive.org/web/20240818043254id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=2415&context=klj#page=4
[wh76]: https://web.archive.org/web/20240724161415id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=2372&context=klj#page=8
[wh78]: https://web.archive.org/web/20240818072034id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=2293&context=klj#page=2
[wh82]: https://web.archive.org/web/20240818010942id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=2125&context=klj#page=10
[brown]: https://static.case.law/sw2d/558/cases/0635-01.json
[oil]: https://static.case.law/sw2d/612/cases/0337-01.json
[conform]: https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=47384
[irs78]: https://www.irs.gov/pub/irs-prior/i1040a--1978.pdf#page=8
[oag]: https://unicourt.github.io/cic-code-ky/transforms/ky/ocky/r82/gov.ky.krs.title.11.html#tXIc141s141.010
[ag]: https://www.ag.ky.gov/Opinions/Pages/default.aspx
[jct]: https://www.govinfo.gov/content/pkg/CPRT-96JPRT59852O/pdf/CPRT-96JPRT59852O.pdf#page=15
[pl80]: https://www.govinfo.gov/content/pkg/STATUTE-94/pdf/STATUTE-94-Pg229.pdf#page=77
[pl81]: https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=101
[interest]: https://www.govinfo.gov/content/pkg/STATUTE-95/pdf/STATUTE-95-Pg172.pdf#page=99
[repeal]: https://www.govinfo.gov/content/pkg/STATUTE-98/pdf/STATUTE-98-Pg494.pdf#page=12
[pl86]: https://www.govinfo.gov/content/pkg/STATUTE-100/pdf/STATUTE-100-Pg2085.pdf#page=166
[ib144]: https://web.archive.org/web/20210616195907id_/https://legislature.ky.gov/LRC/Publications/Informational%20Bulletins/IB144.PDF#page=27
[ib160]: https://web.archive.org/web/20210616195811id_/https://legislature.ky.gov/LRC/Publications/Informational%20Bulletins/IB160.PDF#page=43
[kar76]: https://apps.legislature.ky.gov/law/kar/registers/03KyR_1976-77/01_Aug.pdf#page=150
[hb894]: https://apps.legislature.ky.gov/Record/86RS/bills/hb894.htm
[hb790]: https://apps.legislature.ky.gov/Record/88RS/bills/hb790.htm
[hb926]: https://apps.legislature.ky.gov/Record/88RS/bills/hb926.htm
[hb949]: https://apps.legislature.ky.gov/Record/88RS/bills/hb949.htm
[hb940]: https://apps.legislature.ky.gov/Record/90RS/bills/hb940.htm
[hb401]: https://apps.legislature.ky.gov/Record/92RS/bills/hb401.htm
[hb107]: https://apps.legislature.ky.gov/Record/94RS/bills/hb107.htm
[hb1]: https://apps.legislature.ky.gov/Record/95S2/bills/hb001.htm
[kar92]: https://apps.legislature.ky.gov/law/kar/registers/21KyR_1994-95/10_Apr.pdf#page=103
[cle]: https://web.archive.org/web/20240709195848id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=1072&context=uky_cle#page=143
[cle93]: https://web.archive.org/web/20240709195848id_/https://uknowledge.uky.edu/cgi/viewcontent.cgi?article=1072&context=uky_cle#page=165
[bakija]: https://web.williams.edu/Economics/papers/bakijaDocumentation_IncTaxCalc.pdf#page=153
[cabinet]: https://revenue.ky.gov/DOR%20Training%20Materials/1999_annualreport9900.pdf#page=10
[acts96]: https://apps.legislature.ky.gov/law/acts/96RS/actsmas.pdf#page=295
[acts98]: https://apps.legislature.ky.gov/law/acts/98RS/actsmas.pdf#page=1
[alert]: https://web.archive.org/web/19990219200141id_/http://www.state.ky.us/agencies/revenue/newsletters/taxalert-9605.pdf
[std]: https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=29067
[f96]: https://web.archive.org/web/20000817221628id_/http://www.state.ky.us/agencies/revenue/taxforms-1996/42a740.pdf
[i96]: https://web.archive.org/web/20000817221641id_/http://www.state.ky.us/agencies/revenue/taxforms-1996/42a740%28i%29.pdf
[f97]: https://web.archive.org/web/20030528010736id_/http://revenue.ky.gov/taxforms-1997/42a740.pdf
[i97]: https://web.archive.org/web/20030528100814id_/http://revenue.ky.gov/taxforms-1997/42a740%28i%29.pdf
[f98]: https://web.archive.org/web/20030811173428id_/http://revenue.ky.gov/taxforms-1998/42a740.pdf
[i98]: https://web.archive.org/web/20041215123556id_/http://revenue.ky.gov/taxforms-1998/1998inst.pdf
[directory]: https://web.archive.org/web/19980610055651id_/http://www.state.ky.us/agencies/revenue/taxforms.htm
[acir80]: https://library.unt.edu/gpo/acir/sfff/SFFF-1979-1980.pdf#page=125
[acir85]: https://library.unt.edu/gpo/acir/sfff/SFFF-1985-1986.pdf#page=108
[acir88]: https://library.unt.edu/gpo/acir/sfff/SFFF-1989-Vol-1.pdf#page=48
[acir89]: https://library.unt.edu/gpo/acir/sfff/SFFF-1990-Vol-1.pdf#page=55
[acir90]: https://library.unt.edu/gpo/acir/sfff/SFFF-1991-Vol-1.pdf#page=65
[acir93]: https://library.unt.edu/gpo/acir/sfff/SFFF-1994-Vol-1.pdf#page=69
[dor]: https://revenue.ky.gov/Get-Help/Pages/Forms.aspx
[kdla]: https://kdla.ky.gov/employees/Collections/Pages/State-Publications.aspx
[ia]: https://archive.org/
[hathi]: https://www.hathitrust.org/
[govinfo]: https://www.govinfo.gov/
[hein]: https://access.heinonline.com/HOL/homeHolTitles?c=Session-Laws-Library&t=Kentucky
