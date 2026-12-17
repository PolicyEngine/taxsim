# Missouri itemized deductions

## State income tax after the federal SALT phaseout

ISSUE: to be filed (mo-2025-salt-phaseout)

In `mo-itemized-salt`, IDs 3063 and 3064 are the same single filer
with defaults and option 88. The [2025 MO-1040 instructions, p. 16](https://dor.mo.gov/forms/MO-1040%20Instructions_2025.pdf#page=16)
require the worksheet above $500,000. The [MO-A worksheet, line 6](https://dor.mo.gov/forms/MO-A_2025.pdf#page=2)
uses federal Schedule A line 5e. The [2025 federal worksheet](https://www.irs.gov/pub/irs-prior/i1040sca--2025.pdf#page=7)
allows $40,000 less 30% of $65,000, or $20,500. All of it is state
income tax. Add $10,918.20 Social Security, $8,192.50 Medicare and
$3,285 additional Medicare to $53,297 and subtract $20,500.
Expected `v35` is $55,192.70. The [2025 tax chart](https://dor.mo.gov/forms/MO-1040%20Instructions_2025.pdf#page=21)
gives $23,785 on $509,807 taxable.

At `src/26mo.for:603–611,616` the full cap lets the worksheet subtract
the entire state bill. Before correcting the duplicate reported in #246, the
duplicate $3,285 offset the excess $23,785 − $20,500 exactly.

## Missouri business income

ISSUE: to be filed (mo-business-income-deduction)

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
