# Making Work Pay credit, 2009–10

The credit is 6.2% of earned income, up to $400 a person, less 2% of AGI
above $75,000 ($150,000 joint). [Section 36A(c)](https://www.congress.gov/111/plaws/publ5/PLAW-111publ5.htm)
of the Code, added by Pub. L. 111-5 §1001, reduces it by any $250 recovery
payment received "during such taxable year".

TAXSIM has no input for that payment, so it assumes one from Social Security:

* **2009.** `gssi` cuts the credit by the smaller of `gssi` and $250, or $500
  on a joint return. A couple with one recipient got $250, so their credit can
  come out $250 too low.
* **2010.** `gssi` doesn't cut the credit. The [2010 instructions](https://www.irs.gov/pub/irs-prior/i1040sm--2010.pdf)
  say "most economic recovery payments were issued in 2009" and tell filers to
  enter only a payment received in 2010. For the few people first paid in 2010,
  the credit comes out up to $250 too high, or $500 for a couple both paid then.

[Cases](../tests/cases/fed-making-work-pay-2010.csv) cover both years. Before
[#653](https://github.com/PolicyEngine/taxsim/issues/653), 2010 used the 2009
cut.
