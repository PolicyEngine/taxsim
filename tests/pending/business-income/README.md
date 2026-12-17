# Pre-1987 business income

The expected files list the fields to check when integrating the named
branches. Run the Delaware couples separately and in both orders.

* **Delaware, #143 (`unset-locals`).** The first couple has $20,000 +
  $15,000 − $4,000 of AGI. The next couple takes its own deductions.
  [57 Del. Laws ch. 737, §§1107–1109](https://legis.delaware.gov/SessionLaws/Chapter?id=28246)
  bases the standard deduction on “his or their adjusted gross income”.
  [59 Del. Laws ch. 19](https://legis.delaware.gov/SessionLaws/Chapter?id=25994)
  refers to itemized deductions on the filer's federal return. State tax
  flows to [1985 Schedule A, line 6](https://www.irs.gov/pub/irs-prior/f1040sab--1985.pdf).
  The 1985 couple deducts $3,000 on [Schedule W](https://www.irs.gov/pub/irs-prior/f1040--1985.pdf)
  from $100,000 of wages. With fresh deductions they pay $7,647.60 state
  and $27,759.78 federal, regardless of the first return. The
  [1987 law](https://legis.delaware.gov/SessionLaws/Chapter?id=23193)
  and [1987 Schedule A, line 5](https://www.irs.gov/pub/irs-prior/f1040sab--1987.pdf)
  give a separate control of $6,543.20 and $24,469.88. The dollar targets
  are standalone TAXSIM values. The legal test is independence of order.
* **Professional fees, #256 (`fix/max-tax-preferences`).** With no
  preferences, [1977](https://www.irs.gov/pub/irs-prior/f4726--1977.pdf)
  and [1978](https://www.irs.gov/pub/irs-prior/f4726--1978.pdf) Forms 4726,
  lines 4–14, use taxable income including the zero bracket. All earnings
  are from services. In row 5, $13,290 + 50% × ($43,200 + $1,000 − $750
  − $40,200) = $14,915. Subtracting the zero bracket again costs $1,100.
* **Elderly credit, #241 (`fix/elderly-credit-age`).** Neither 40-year-old
  qualifies under [1985 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--1985.pdf).
  Both lack qualifying disability income. On $10,000 from fees alone or
  wages and fees, [Schedule X](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=43)
  gives $870 + 16% × ($8,960 − $8,850) = $887.60.
* **Dependent care, #228 (`fix/law79-child-care-credit`).** With option
  88, [1984 Form 2441, lines 5–7](https://www.irs.gov/pub/irs-prior/f2441--1984.pdf)
  sets the rate at 22% for AGI over $24,000 through $26,000. The loss
  leaves $25,000. Applying that step to $2,400 gives $528. Interpolation
  gives $516 and happens to give $528 if the loss is deducted twice.
