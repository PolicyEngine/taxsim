# Oregon care percentage and federal tax subtraction

The Working Family credit's percentage depends on the youngest child's
age "on January 1 of tax year" ([ORS 315.264(2)](https://www.oregonlegislature.gov/bills_laws/ors/ors315.html)).
Input ages are year-end ages, so a child under 3 on January 1 is under 4
in the file. Files that give counts by age (`dep6`, `dep13`) keep the
old estimate, because a count can't show a child's age on January 1.
The 260–280% row pays 6%, 6% and 4%.

From 2022 the federal tax subtraction falls with AGI. A separate filer
uses the same AGI bands as a single filer and half the cap
([2024 OR-40 instructions, Table 4](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=15)).

Cases: [or-care-subtraction](../tests/cases/or-care-subtraction.csv).
