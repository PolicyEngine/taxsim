# Charitable gifts in [issue 467](https://github.com/PolicyEngine/taxsim/issues/467)

The first eight [regression cases](../tests/cases/charitable-gifts-2021-1970-ma.csv)
reproduce the issue. The remaining cases cover deduction elections, gift
limits and marginal rates.

## Federal checks

[2021 Form 1040 instructions, line 12b](https://www.irs.gov/pub/irs-prior/i1040gi--2021.pdf#page=32)
allow standard filers up to $300 in cash gifts, or $600 jointly. The
itemizers in rows 1–2 already had the right taxable incomes of $60,000
and $90,000 on this branch. The private `d(4)=-3` election now clears
unused itemized deductions like the automatic election.
[Form 6251, lines 1–2a](https://www.irs.gov/pub/irs-prior/f6251--2021.pdf)
adds back only line 12a for standard filers, preserving line 12b.

Under [Treas. Reg. §1.170A-8(d)](https://www.law.cornell.edu/cfr/text/26/1.170A-8#d),
the two appreciated property inputs share a 30% AGI cap from 1970.
Cash counts first toward the overall 50% limit. Another wage dollar
can increase the deduction by 30 cents, 50 cents or zero. The 20% AMT
then costs 14, 10 or 20 cents respectively.
[1986 Form 6251, line 2b](https://www.irs.gov/pub/irs-prior/f6251--1986.pdf)
also includes the nonitemizer allowance.

Row 5 uses the existing 1.08 multiplier in TAXSIM's 1986 schedule.
After the $1,080 exemption and $30,000 gift, the schedule gives
1.08 × $16,115 + 48% × ($68,920 − 1.08 × $55,300) = **$21,818.28**.
[Issue 528](https://github.com/PolicyEngine/taxsim/issues/528) covers the brackets.

Row 24 applies the [pre-1970 limit for gifts to public charities](https://www.irs.gov/pub/irs-prior/i1040--1964.pdf#page=8).
The recipient is unknown. Assume gifts qualify for the extra 10% of AGI
on top of the 20% general allowance. The deduction is $30,000.
Row 26 checks the 1971 gift and 60% maximum rate.
[Table B](https://www.law.cornell.edu/cfr/text/26/1.1348-2#b) gives
$20,190 + 60% × ($69,325 − $50,000) = **$31,785**.

## Existing snapshots reviewed

| Case and taxsimid | Verified change |
|---|---|
| fed-dependent-fellowship 20 | Form 6251 income (`v26`) falls from $6,000 to $5,700. |
| mn-review-r7 2021, 9650–9651 | `v26` falls from $30,000 to $29,700 or $60,000 to $59,700. |
| wv-option79-mixed-years 526–529, 8901–8906, 8909–8910, 8915–8916 | `v26` falls from $14,000 to $13,700. All 18 standard filers above still owe zero AMT. |
| mn-itemized-limits 606–607 | The $60,000 property increase changes `frate` to −36.13% and `srate` to −5.23%. |
| charitable-columns 22 | The return now matches row 21 in every field except the ID. |

Minnesota rows 606–607 pair 1986 federal law with
[2018 M1SA, page 5](https://www.revenue.state.mn.us/sites/default/files/2021-11/m1sa_18.pdf#page=5).
It directs filers to the [federal property limit](https://www.irs.gov/pub/irs-prior/p526--2017.pdf#page=14).
Both returns allow $46,500 on $155,000 AGI. Replacing the $6,500 state
standard deduction saves $3,140 at 7.85%. The net federal deduction
rises $43,360, saving $21,680 at 50%. Divide each saving by $60,000.

[Massachusetts Acts 2001, c. 136](https://malegislature.gov/Laws/SessionLaws/Acts/2001/Chapter136)
and [DOR Directive 01-10](https://www.mass.gov/directive/directive-01-10-deduction-of-charitable-contributions-for-taxpayers-whose-charitable-contributions-exceed-federal-deduction-limits)
apply federal limits under either election. TAXSIM preserves this amount
in `c(23)`. Row 22's $20,000 gift reduces taxable Part B income to $73,600.
At [5.6%](https://www.mass.gov/technical-information-release/tir-01-18-personal-income-tax-rates),
tax falls $1,120 to $4,121.60. Federal Schedule A falls by the same
amount, raising federal tax by $341.60 at [30.5%](https://www.irs.gov/pub/irs-prior/i1040tt--2001.pdf#page=13)
to $16,610.66.
