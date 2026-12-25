# Connecticut

Each expected CSV gives the statutory state tax in dollars for the matching
`taxsimid`. For paired default and option 88 cases the same legal amount
applies to both. The default calculation interpolates between steps.

## Property credit, 2022–23

[PA 22-118 §408](https://www.cga.ct.gov/2022/ACT/PA/pdf/2022PA-00118-R00HB-05506-PA.pdf#page=539)
ends the age or dependent requirement after 2021 and raises the cap to
$300 in 2022. Use the [2022 CT-1040 instructions](https://portal.ct.gov/-/media/drs/forms/2022/income/2022-ct-1040-instructions_1222.pdf#page=26)
and [2023 instructions](https://portal.ct.gov/-/media/drs/forms/2023/income/2023-ct-1040-instructions_1223.pdf#page=26),
Tables A–E on pp. 19–23 and the property table on p. 26. All payments
qualify. Rates use one-cent wage differences before rounding tax.

* `ct-property-election` 1–4 owe $6,250 plus $240 less $30 in stepped
  mode (`opt88=1`; rows 3–4 interpolate between steps in default mode).
  The [2022 federal standard deduction](https://www.irs.gov/pub/irs-prior/f1040--2022.pdf)
  of $25,900 leaves $104,100 taxable jointly. The
  [IRS worksheet, section B](https://www.irs.gov/pub/irs-prior/i1040tt--2022.pdf#page=15)
  gives $14,136. The standard trial at `src/tcalc.for:38–45` clears the
  payment read at `src/07ct77.for:590`. See
  [#254](https://github.com/PolicyEngine/taxsim/issues/254).
