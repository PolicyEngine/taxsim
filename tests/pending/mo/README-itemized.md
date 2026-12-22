# Missouri itemized deductions

## Missouri business income

ISSUE: #523

In `mo-business-income`, assume all $150,000 of `psemp` is qualifying
Missouri Schedule C profit. The CSV cannot specify source. Option 30
keeps the state payment out of federal deductions. The worksheets for
[2023, p. 16](https://dor.mo.gov/forms/MO-1040%20Instructions_2023.pdf#page=16)
and [2021, p. 16](https://dor.mo.gov/forms/MO-1040%20Instructions_2021.pdf#page=16)
subtract 20% and 10%, respectively. Starting from $139,403, that leaves
$109,403 and $124,403. In both cases subtract $40,597 of itemized
deductions and 5% of the federal tax.

| ID | IRS tax table | Missouri taxable | Missouri chart |
| --- | ---: | ---: | ---: |
| 6 | [2023 $14,563](https://www.irs.gov/pub/irs-prior/i1040tt--2023.pdf#page=13) | $68,078 | [2023 $3,186](https://dor.mo.gov/forms/MO-1040%20Instructions_2023.pdf#page=26) |
| 7 | [2021 $15,027](https://www.irs.gov/pub/irs-prior/i1040tt--2021.pdf#page=13) | $83,055 | [2021 $4,298](https://dor.mo.gov/forms/MO-1040%20Instructions_2021.pdf#page=26) |

`src/26mo.for:531–536,110–113` omit the business deduction. The higher
AGI also drops the federal tax percentage to zero at lines 637–649 and
315–326. The payroll calculation at lines 615 and 265 deducts half of
regular self-employment tax as required.
