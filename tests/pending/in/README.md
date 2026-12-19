# Indiana earned income credit

`in-eic-federal.csv` records the filed Indiana EIC (`v39`) under
[IC §6-3.1-21-6](https://www.in.gov/sba/files/ap_2011_HEA_1001-2011.pdf#page=161).
See the [2020](https://forms.in.gov/Download.aspx?id=14818#page=35) and
[2021](https://forms.in.gov/Download.aspx?id=15122#page=30) IT-40 instructions.
The case comments identify the original rows and the issue affecting
each federal input. After a federal fix, compare the continuous credit
with the printed award before moving a row to the active suite.

* [#161](https://github.com/PolicyEngine/taxsim/issues/161) affects the
  investment test. An active S corporation loss cannot offset passive
  rent. See [2020 Publication 596, Worksheet 1](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=6).
* [#191](https://github.com/PolicyEngine/taxsim/issues/191) duplicates
  professional income under option 89. The SOI state number and
  `rentpaid` become professional income. Count those amounts once.
  Compute taxable benefits and the [Worksheet 3 loss addback](https://forms.in.gov/Download.aspx?id=15174#page=12)
  at the correct AGI.
* [#267](https://github.com/PolicyEngine/taxsim/issues/267) treats taxable
  alimony as earnings. Use wages alone on these rows, keeping alimony
  in AGI. In row 208, including alimony happens to give the printed
  $96 credit. Check the rate too. The table gives 0% within the band.
  See [2020 Publication 596](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=8)
  and [2021 Publication 596](https://www.irs.gov/pub/irs-prior/p596--2021.pdf#page=9).
