# Connecticut

Each expected CSV gives the statutory state tax in dollars for the matching
`taxsimid`. For paired default and option 88 cases the same legal amount
applies to both. The default calculation interpolates between steps.

## Separate exemptions and the federal election, 2021–23

Use Tables A–E in the [2021 CT-1040 booklet, pp. 47–51](https://portal.ct.gov/-/media/drs/forms/2021/income/ct-1040-online-booklet_1221.pdf#page=47),
[2022 instructions, pp. 19–23](https://portal.ct.gov/-/media/drs/forms/2022/income/2022-ct-1040-instructions_1222.pdf#page=19)
and [2023 instructions, pp. 19–23](https://portal.ct.gov/-/media/drs/forms/2023/income/2023-ct-1040-instructions_1223.pdf#page=19).
The property credit schedules are on p. 26 of the
[2022](https://portal.ct.gov/-/media/drs/forms/2022/income/2022-ct-1040-instructions_1222.pdf#page=26)
and [2023](https://portal.ct.gov/-/media/drs/forms/2023/income/2023-ct-1040-instructions_1223.pdf#page=26)
instructions. Rates are one-cent wage differences before rounding to cents.

* `ct-exemption-rates` 1–3 file separately. Above $35,000 the exemption
  is zero. At $40,000 the 10% personal credit leaves $1,620 of $1,800
  and a 4.50% wage rate. In `src/07ct77.for:310–315` the dependent test
  gives the head-of-household exemption instead.
* `ct-separate-exemption` 1–2 owe $2,630. The $60 Table C add-back
  cancels the credit of 25% of $240. The same dependent test gives a
  $1,000 exemption and bypasses the separate add-back at
  `src/07ct77.for:432–436`. Lines 610–612 still deny the credit
  after 2021 (PR #296). IDs 3–114 complete the $38,000–56,000
  sweep at $1,000 intervals with $0 or $240 paid. The separate
  exemption is zero throughout. Add $20 for every $2,500 or fraction
  above $50,250 before the personal credit. Its 10% rate drops by
  one point for each $500 over $48,000 until zero. In 2022–23 reduce
  the property credit by 15 points per $5,000 or fraction over
  $35,250. [2021 Schedule 3](https://portal.ct.gov/-/media/drs/forms/2021/income/ct-1040_1221.pdf#page=4)
  disallows it for these under-65 filers without dependents.
  ISSUE: #524
* `ct-exemption-rates` 4 retains $1,000 of joint exemption at $71,000.
  Tax is 90% of $3,100 less 85% of $300, or $2,535. One more cent
  removes the exemption, driving the reported rate to the 999% cap.
  The federal standard trial at `src/tcalc.for:38–45` clears the
  qualifying payment read at `src/07ct77.for:592`. See
  [#254](https://github.com/PolicyEngine/taxsim/issues/254).

## Personal exemption, credit and recapture

* `ct-dependent-schedule` 3–13 and 25–35 pair the same incomes.
  [PA 91-3 §§53–54](https://www.cga.ct.gov/ps91/Act/pa/1991PA-00003-R00SB-02010-PA.htm)
  and [1992 Tables A and B](https://portal.ct.gov/-/media/DRS/Forms/1992forms/1992PackageXpdf.pdf#page=103)
  start the single exemption at $12,000. Each $1,000 or fraction above
  $24,000 removes $1,000. The credit drops from 75% to 35%, 15%, 10%
  and zero at successive boundaries. The last band reads
  “Over $25,000 but not over $48,000 10%”. At $48,000.01, IDs 13 and 35
  owe $2,160. Main missed the credit entirely due to an infinite lookup.
  The finite lookup still grants a credit up to the model's $48,001 cutoff.
* IDs 23, 24, 38 and 39 cover adult endpoints. At $24,500 the exemption
  is $11,000. At $30,000 jointly it is $24,000 with a 75% credit.
  For ID 21, [2018 Table D](https://portal.ct.gov/-/media/drs/forms/1-2018/income/ct-1040-tcs_1218.pdf#page=4)
  includes $300,000 in the $1,800 band. The model's added $0.001
  dividend triggers another $90 of recapture.
* IDs 14 and 36 include $2,500 of [1992 taxable benefits](https://www.irs.gov/pub/irs-prior/i1040--1992.pdf#page=18)
  in $26,500 AGI. IDs 15, 37, 40 and 41 use
  [1994 CT-1040 line 36](https://portal.ct.gov/-/media/drs/forms/pkgx/1994pkgxpdf.pdf#page=29),
  “Subtract Line K from Line L.” Leave $6,000 and $7,500 of benefits,
  respectively. In `ct-dependent-controls` 3–4 the
  [1993 federal worksheet](https://www.irs.gov/pub/irs-prior/i1040--1993.pdf#page=20)
  already limits inclusion to $6,000. Tax is 4.5% of $56,000.

## 1991 Schedule 394

[Schedule 394, lines 1–25](https://portal.ct.gov/-/media/DRS/Forms/1991Forms/CT1040pdf.pdf#page=10)
excludes taxable Social Security on line 3 and allows $100 per filer and
age or blindness box on line 20. Tax the excess gain at 4.75%, capped at
3.4% of line 1. Line 25 says “IF AMOUNT IS LESS THAN $10, NO TAX IS DUE”.

* `ct-394-waivers` 1 and `ct-schedule-394` 1 qualify for the age exception
  below $10,000 excluding gains. Round the two components before testing
  $10. On waivers 4–6 they sum to $9.99, $10 and $10.01. ID 32 repeats
  4. ID 24 has $350 of excess gain, or $16.625 rounded to cents.
* Waivers 7–9, 11, 14, 17, 20, 23, 26 and 33 and
  `ct-dependent-controls` 5 fall under the filing exception. See
  [1991 Form 1040 Charts A–C](https://www.irs.gov/pub/irs-prior/i1040--1991.pdf#page=8).
  A single dependent with only unearned income must exceed $550.
* On `ct-dependent-schedule` 16–19 apply the filer exemption, senior
  exception and $10 test. On `ct-schedule-394` 3 the cap is 3.4% of
  $66,000, or $2,244, on top of $990 ordinary tax. IDs 4–7 reach the
  0.75% interest band at $54,000 on line 3, adding $30.

Tracked in [PolicyEngine/taxsim#285](https://github.com/PolicyEngine/taxsim/issues/285).

## Property credit, 2022–23

[PA 22-118 §408](https://www.cga.ct.gov/2022/ACT/PA/pdf/2022PA-00118-R00HB-05506-PA.pdf#page=539)
ends the age or dependent requirement after 2021 and raises the cap to
$300 in 2022. Use the [2022 CT-1040 instructions](https://portal.ct.gov/-/media/drs/forms/2022/income/2022-ct-1040-instructions_1222.pdf#page=26)
and [2023 instructions](https://portal.ct.gov/-/media/drs/forms/2023/income/2023-ct-1040-instructions_1223.pdf#page=26),
Tables A–E on pp. 19–23 and the property table on p. 26. All payments
qualify. Rates use one-cent wage differences before rounding tax.

* `ct-separate-property` 1–2 owe $2,630. Table C adds $60 and the
  75% reduction leaves a credit of $60 on $240. The dependent test at
  `src/07ct77.for:430–434` skips the separate add-back. Lines 596–604
  use $10,000 intervals after $35,250, twice the separate interval.
  For 3–48 the reduction is 100% above $65,250. Tax is $2,300 plus
  5.5% of wages above $50,000 and the full $200 add-back.
  ISSUE: #524
* `ct-single-property` 1–2 get $300 through $49,500. Tax is $1,747.50
  to cents on each. The $45 reduction starts at $49,500.01, so the
  capped rate belongs at $49,500. The extra $0.001 of dividends in AGI
  and strict lookup at `src/07ct77.for:598–604` and
  `src/00util.for:253,270` advance the step.
  ISSUE: #525
* `ct-single-property` 3 owes $2,070 less $255. `ct-property-election`
  1–4 owe $6,250 plus $240 less $30. The [2022 federal standard deduction](https://www.irs.gov/pub/irs-prior/f1040--2022.pdf)
  of $25,900 leaves $104,100 taxable jointly. The
  [IRS worksheet, section B](https://www.irs.gov/pub/irs-prior/i1040tt--2022.pdf#page=15)
  gives $14,136. The standard trial at `src/tcalc.for:38–45` clears the
  payment read at `src/07ct77.for:590`. See
  [#254](https://github.com/PolicyEngine/taxsim/issues/254).

* `ct-separate-property-controls` extends the same 100% reduction to
  other payments, federal deductions and options at $79,999–80,001
  and $95,249. The separate credit interval in
  `src/07ct77.for:596–604` leaves relief after the last band, even
  when the default calculation interpolates between steps.
  ISSUE: #524
