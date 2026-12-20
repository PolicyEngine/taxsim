# Virginia age deductions and self-employment income on Form 2441

Both examples in [issue 379](https://github.com/PolicyEngine/taxsim/issues/379)
already passed at `b8c2fee`. The Virginia age rule landed in `2867681a`,
federal earned income in `dafb66fb`, and Virginia's use of federal care
expenses in `4f4aed7d`. The two federal routines now share
[`carejoint`](../src/earnmin.for) and use the payroll calculation's own
2011–12 deductions. The [cases](../tests/cases/va-2004-cdcc-se.csv)
and [results](../tests/expected/va-2004-cdcc-se.csv) include the original
CSV rows with `mtr=85`.

| ID | Output | Reported in #379 | Branch before and after |
|---|---|---:|---:|
| 25 | Virginia taxable income, v36 | $46,200.00 | $40,200.00 |
| 25 | Virginia tax, siitax | $2,399.00 | $2,054.00 |
| 26 | Federal care credit, v24 | $369.40 | $371.74 |
| 26 | Virginia taxable income, v36 | $71,221.71 | $71,210.00 |

## Virginia

[Enrolled HB 5018, former §58.1-322(D)(5)(a)–(e)](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+HB5018ER+pdf=)
and Form 760 line 4, Part I for
[2004](https://web.archive.org/web/20060511195521id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2004/760instweb.pdf#page=12)
and [2005](https://web.archive.org/web/20070421214709id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2005/760instweb.pdf#page=11)
give each eligible filer a flat $6,000. The transition applies separately
to each spouse. TAXSIM assumes midyear birthdays because ages cannot
identify January 1 birthdays.

| Year | Eligibility for $6,000 | TAXSIM ages | Cases |
|---|---|---|---|
| 2003 | Subdivision (a) | 62–64 | 14–15 |
| 2004 | (c), Jan 2, 1940 through Jan 1, 1942 | 63–64 | 1–13, 25 |
| 2005 | (d), Jan 2, 1941 through Jan 1, 1942 | 64 | 16–17 |
| 2006 | Transition expired | None | 18 |

[Virginia's existing calculation](../src/47va.for) adds the transition
after the 65+ worksheet. In 2004 a 65-year-old's $12,000 phases out
dollar for dollar above $50,000 of adjusted federal AGI for single filers
or $75,000 combined for married filers. A spouse aged 64 keeps $6,000
throughout. Cases 9–10 get $18,000 in either order. Case 11 keeps only
$6,000. Case 13 also gets the unconditional $12,000 for someone born by
Jan 1, 1939. Separate filers report only their own age. Their spouse's
income is unavailable to the 65+ worksheet.

For ID 25, $50,000 − $6,000 − $3,000 standard deduction − $800 exemption
gives $40,200. The [2004 rate schedule](https://web.archive.org/web/20060511195521id_/http://www.tax.virginia.gov/Web_PDFs/indForms/2004/760instweb.pdf#page=33)
gives $720 + 5.75% × ($40,200 − $17,000) = $2,054.

## Federal care expenses

[IRC §21(d)](https://www.law.cornell.edu/uscode/text/26/21#d) limits expenses
to the lower earner's income on joint returns.
[Treas. Reg. §1.21-2(b)(3)](https://www.law.cornell.edu/cfr/text/26/1.21-2#b_3)
uses [§32(c)(2)(A)(ii)](https://www.law.cornell.edu/uscode/text/26/32#c_2_A_ii).
Each filer adds signed business profit or loss to wages and subtracts
their own [§164(f) deduction](https://www.law.cornell.edu/uscode/text/26/164#f).
Expenses have a zero floor.

* [1987](https://www.irs.gov/pub/irs-prior/f2441--1987.pdf#page=2) and
  [1988](https://www.irs.gov/pub/irs-prior/f2441--1988.pdf#page=2)
  Form 2441 instructions include net self-employment income. I could
  not locate separate 1989 instructions in the IRS archive. The
  [1989 form, lines 7–10](https://www.irs.gov/pub/irs-prior/f2441--1989.pdf),
  [1989 Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--1989.pdf)
  and [P.L. 98-21 §124(c), (d)(2)](https://www.govinfo.gov/content/pkg/STATUTE-97/pdf/STATUTE-97-Pg65.pdf#page=26)
  confirm the timing. Both the SE tax base adjustment and the deduction
  start in 1990. [Law79](../src/law79.for) uses `careearn` through 1986.
  Cases 27–30 allow $2,000, yielding $400.
* [1990 instructions, p. 2](https://www.irs.gov/pub/irs-prior/i2441--1990.pdf#page=2)
  subtract Form 1040 line 25 from Schedule SE line 3. The
  [2010 instructions, p. 3](https://www.irs.gov/pub/irs-prior/i2441--2010.pdf#page=3)
  add back health insurance deducted on Schedule SE. The HIRE exemption
  applied to [employers' wage tax](https://www.irs.gov/pub/irs-prior/i941--2011.pdf#page=1).
  Cases 31–32 use the usual half deduction.
* [2011](https://www.irs.gov/pub/irs-prior/f1040sse--2011.pdf#page=2)
  and [2012](https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf#page=2)
  Schedule SE line 13 takes 59.6% of the capped 10.4% Social Security
  tax plus half of 2.9% Medicare. On $1,847 this gives $141.265948
  and a $371.75 credit. Cases 33–35 test both spouses and the return
  to the usual rates.
* [2017 Form 2441, p. 4](https://www.irs.gov/pub/irs-prior/i2441--2017.pdf#page=4)
  uses Form 1040 line 27. [2021](https://www.irs.gov/pub/irs-prior/i2441--2021.pdf#page=5),
  [2024](https://www.irs.gov/pub/irs-prior/i2441--2024.pdf#page=4) and
  [2025](https://www.irs.gov/pub/irs-prior/i2441--2025.pdf#page=4) use
  Schedule 1 line 15. Cases 36–42 include both filing patterns, the
  50% refundable credit in 2021, [law87](../src/law87.for) through
  2023 and [law24](../src/19la.for) from 2024.

For ID 26, [Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2017.pdf#page=2)
taxes $2,000 × 0.9235 = $1,847 at 15.3%, giving $282.591. The deduction
is $141.2955. The spouse limits expenses to $2,000 − $141.2955 =
$1,858.7045. At 20% the credit is $371.74.
[Virginia Schedule ADJ code 101](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2017-form-760-instructions.pdf#page=30)
deducts the expense base. Virginia taxable income is $81,858.7045 −
$1,858.7045 − $6,000 − 3 × $930 = $71,210. TAXSIM's $0.001 dividend
increment makes displayed AGI $81,858.71 and leaves v36 at $71,210.00.

## Payroll, options and state effects

[`sstax`](../src/sstax.for) saves total regular SE tax in `c(175)`,
the two shares in `c(209:210)` and Additional Medicare Tax separately
in `c(180)`. Section 164(f) excludes that additional tax. For 2011–12
the deductible amounts are in `c(251:252)` and their sum in `c(214)`.
Nonjoint returns use the federal deduction directly.

* Cases 43–46 test $200 profit and the $400 net threshold. At $433.13
  profit the unrounded net is $399.995555. At $433.14 SE tax applies.
  Cases 47–49 reduce wages by a loss, including a loss exceeding wages.
* [Option 49](../src/nlaw.for) masks one federal input after payroll
  and restores it before state tax. Case 50 is the control. Cases 51–52
  mask the wage (86 or 85) that exhausted the Social Security base. This makes
  the earnings limit observable. Only $1,847 × 1.45% is deductible,
  giving $394.64 of credit despite $286.62 of Additional Medicare Tax.
  Cases 53–54 leave $1,000 of Social Security base and give $382.25.
* Cases 55–57 mask combined SE (17), spouse SE (216) or combined
  wages (11). Slot 17 is `psemp + ssemp`. Masking 216 leaves 17 intact,
  just as masking 85 or 86 preserves 11. Payroll deductions remain in
  place. Cases 55–56 each give 20% × ($1,000 − $141.2955) = $171.74.

The following state routines read these federal values in at least one
year. The payroll earnings slots retain their separate definition.
Louisiana's state routine shares a file with the federal `law24` routine.

| Federal value | State readers across years |
|---|---|
| `c(204)` limited expenses | CA, CO, KY, LA, MA, MD, MN, NE, NJ, VA, WI |
| `c(205:206)` payroll earnings | AL, AR, CO, DE, GA (205 only), HI, LA, MI (indexed), ND, NE, NM, NY, SC (via `earnmin`), UT, WI |
| `c(54)` elderly credit, which can share the liability limit | CA, IN, LA, MI, MN, NE, NY, OR, RI, VT |
| `c(53)` federal care credit, v24 | AL, AR, CA, CO, DE, GA, KS, KY, LA, MD, ME, MN, MS, NE, NJ, NM, NY, OK, OR, RI, VT, WV |
| `c(176)` credit before the tax limit | CA, DC, IA, KY, ME, NY, OH, VA, WI |
| `c(197)` credit before option adjustments | AR, CO, NE, PA, WI |
| `c(245:246)` older child definitions | CA, IA, KY (245), AR (246) |

## Snapshot audit

**Zero existing rows changed.** The original and rebuilt executables
matched all 32,251 prior rows before any snapshot was written. The next
comparison reported only the 51 additions above. All 32,302 rows passed
after adding the new expected file.

An independent earnings calculation matched v24 for 1,050 cases across
1976–2025, covering a nonjoint filer and each spouse as lower earner.
Five profiles per year across all 51 jurisdictions in 1977–2025 produced
12,495 identical before-and-after rows. Both builds issued the same
three convergence warnings for Maryland in 1986 in this extra sweep.

The bounds build passed the input checks and reproduced all 51 new
rows. All 15 source splitter tests and `tools/uninit_check.sh` passed.
The 19,998-row grid matched the original executable in all three orders,
including the same eight convergence warnings in each order.
