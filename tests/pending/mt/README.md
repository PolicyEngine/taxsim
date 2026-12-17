# Montana

These separate filers have a short-term or long-term capital loss below
the $1,500 federal limit. `mt-loss-agi` records state AGI (`v32`) for
2007–22. Its IDs prefix the four `mt-loss-2023` IDs with the tax year.
The 2023 cases also give state tax (`siitax`) in dollars.

## Interest exemption at age 65

ISSUE: to be filed (mt-interest-age-65)

IDs 2 and 3 report the filer's own $800 of interest. Federal AGI is
$50,000 + $800 − $800 = $50,000. The
[2023 Form 2 instructions, Subtractions line 3](https://revenuefiles.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2023_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=28)
allow up to $800 for separate filers “age 65 or older”. Montana AGI is
$49,200. Two $2,960 exemptions and the $5,540 standard deduction leave
$37,740 taxable. The [2023 rate schedule](https://revenuefiles.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2023_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=8)
gives 6.75% × $37,740 − $656 = $1,891.45.

`src/27mt.for:199` tests for age strictly above 65. On main a second
loss deduction offset the missing interest exemption. Counting the
loss once exposes the missed $800 subtraction.

## Negative AGI without pension income

ISSUE: to be filed (mt-negative-agi-retirement)

IDs 1 and 4 have a $1,000 loss and no other income or adjustments.
[2023 Form 2, lines 7, 11 and 14](https://revenuefiles.mt.gov/files/Forms/Montana-Individual-Income-Tax-Return-Form-2/2023_Montana_Individual_Income_Tax_Return_Form_2.pdf#page=1)
carries the loss through to Montana AGI of −$1,000. Line 17 floors
taxable income at zero, so tax is zero.

`src/27mt.for:173` starts with federal AGI. Line 232 floors AGI at zero
even when the retirement exemption is zero. On main a second loss
deduction restored the signed amount after that calculation.

## Sources by tax year

[2007 SB 281 §1(1) and (2)(b)](https://leg.mt.gov/bills/2007/BillPdf/SB0281.pdf#page=1)
starts with federal AGI and excludes up to $800 of a separate filer's
interest at 65. [Section 5](https://leg.mt.gov/bills/2007/BillPdf/SB0281.pdf#page=8)
applies the act to tax years beginning after December 31, 2006.
The table links the applicable editions of MCA §15-30-111 (2007–08)
and §15-30-2110 (2009–20), then Form 2 instructions for capital losses
and interest. Federal Schedule D, page 2, limits the loss to $1,500.
[The 2024 instructions](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2024_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=5)
describe the change to federal taxable income and repeal of the interest
deduction beginning in 2024.

| Montana AGI and interest | Federal Schedule D |
|---|---|
| [2007–08](https://archive.legmt.gov/bills/2007/mca/15/30/15-30-111.htm) | [2007](https://www.irs.gov/pub/irs-prior/f1040sd--2007.pdf#page=2), [2008](https://www.irs.gov/pub/irs-prior/f1040sd--2008.pdf#page=2) |
| [2009–10](https://mca.legmt.gov/bills/2009/mca/15/30/15-30-2110.htm) | [2009](https://www.irs.gov/pub/irs-prior/f1040sd--2009.pdf#page=2), [2010](https://www.irs.gov/pub/irs-prior/f1040sd--2010.pdf#page=2) |
| [2011–12](https://mca.legmt.gov/bills/2011/mca/15/30/15-30-2110.htm) | [2011](https://www.irs.gov/pub/irs-prior/f1040sd--2011.pdf#page=2), [2012](https://www.irs.gov/pub/irs-prior/f1040sd--2012.pdf#page=2) |
| [2013–14](https://mca.legmt.gov/bills/2013/mca/15/30/15-30-2110.htm) | [2013](https://www.irs.gov/pub/irs-prior/f1040sd--2013.pdf#page=2), [2014](https://www.irs.gov/pub/irs-prior/f1040sd--2014.pdf#page=2) |
| [2015–16](https://mca.legmt.gov/bills/2015/mca/15/30/15-30-2110.htm) | [2015](https://www.irs.gov/pub/irs-prior/f1040sd--2015.pdf#page=2), [2016](https://www.irs.gov/pub/irs-prior/f1040sd--2016.pdf#page=2) |
| [2017–18](https://archive.legmt.gov/bills/2017/mca/title_0150/chapter_0300/part_0210/section_0100/0150-0300-0210-0100.html) | [2017](https://www.irs.gov/pub/irs-prior/f1040sd--2017.pdf#page=2), [2018](https://www.irs.gov/pub/irs-prior/f1040sd--2018.pdf#page=2) |
| [2019–20](https://archive.legmt.gov/bills/2019/mca/title_0150/chapter_0300/part_0210/section_0100/0150-0300-0210-0100.html) | [2019](https://www.irs.gov/pub/irs-prior/f1040sd--2019.pdf#page=2), [2020](https://www.irs.gov/pub/irs-prior/f1040sd--2020.pdf#page=2) |
| [2021 Form 2, pp. 14, 24](https://revenuefiles.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2021_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=14) | [2021](https://www.irs.gov/pub/irs-prior/f1040sd--2021.pdf#page=2) |
| [2022 Form 2, pp. 15, 25](https://revenue.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2022_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=15) | [2022](https://www.irs.gov/pub/irs-prior/f1040sd--2022.pdf#page=2) |
| [2023 Form 2, pp. 17, 28](https://revenuefiles.mt.gov/files/forms/Montana-Individual-Income-Tax-Return-Form-2-Instructions/2023_Montana_Individual_Income_Tax_Return_Form_2_Instructions.pdf#page=17) | [2023](https://www.irs.gov/pub/irs-prior/f1040sd--2023.pdf#page=2) |
