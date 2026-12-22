# Connecticut’s 3% rate add-back, 2011–2020

CT-1040 Tax Calculation Schedule line 5 uses Table C and “your Connecticut
AGI (Tax Calculation Schedule, Line 1)”. Each band includes its upper limit.
Option 88 (also enabled by option 30) charges a full increment for each
band started above the threshold. Without either option, TAXSIM raises the
add-back smoothly between steps, so tax can be up to one increment ($20,
$40 or $32) below the form.

| Filing status | CT AGI threshold | Increment | Maximum |
| --- | ---: | ---: | ---: |
| Single | $56,500 | $20 per $5,000 | $200 |
| Joint or qualifying widow(er) | $100,500 | $40 per $5,000 | $400 |
| Separate | $50,250 | $20 per $2,500 | $200 |
| Head of household | $78,500 | $32 per $4,000 | $320 |

TAXSIM treats `mstat=5` with dependents as head of household, so those
returns get the last row, not the joint row the law gives them (#371).

For example, at $120,000 on a joint return, Table B gives $4,600 plus
5.5% of $20,000, or $5,700. Table C adds four increments of $40 under
option 88 and 3.9 increments by default. With no other adjustments, tax is
$5,860 and $5,856 respectively. The [test cases](../tests/cases/ct-3pct-addback-2011-20.csv)
isolate the add-back in `samt`.

The Connecticut Department of Revenue Services printed the same Table C
in each CT-1040 booklet. Table B is on the preceding page.

[2011 p. 48](https://portal.ct.gov/-/media/drs/forms/2011forms/incometax/ct1040bookletpdf.pdf#page=48),
[2012 p. 48](https://portal.ct.gov/-/media/drs/forms/2012forms/incometax/ct1040bookletpdf.pdf#page=48),
[2013 p. 49](https://portal.ct.gov/-/media/drs/forms/2013forms/incometax/2013ct1040bookletpdf.pdf#page=49),
[2014 p. 49](https://portal.ct.gov/-/media/drs/forms/2014forms/incometax/ct1040bookletpdf.pdf#page=49),
[2015 p. 51](https://portal.ct.gov/-/media/drs/forms/1-2015/incometax/ct1040booklet321correctedversionpdf.pdf#page=51),
[2016 p. 51](https://portal.ct.gov/-/media/drs/forms/1-2016/incometax/booklets/ct1040bookletpdf.pdf#page=51),
[2017 p. 50](https://portal.ct.gov/-/media/drs/forms/1-2017/income/booklets/ct1040onlineinstructionbooklet1217pdf.pdf#page=50),
[2018 p. 50](https://portal.ct.gov/-/media/drs/forms/1-2018/income/ct-1040-online-booklet_1218.pdf#page=50),
[2019 p. 51](https://portal.ct.gov/-/media/drs/forms/2019/income/ct-1040-online-booklet_1219.pdf#page=51),
[2020 p. 49](https://portal.ct.gov/-/media/drs/forms/2020/income/ct-1040-online-booklet_0221.pdf#page=49).
