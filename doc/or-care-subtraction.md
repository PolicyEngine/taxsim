# Oregon care percentage and federal tax subtraction

From 2018 the Working Family credit's percentage depends on the youngest
child's age "on January 1 of tax year" ([ORS 315.264(2)](https://www.oregonlegislature.gov/bills_laws/ors/ors315.html);
Oregon Laws 2017, ch. 638, secs. 2–3). For 2016 and 2017 it depends on
the age at the close of the year. Input ages are year-end ages, so from
2018 a child under 3 on January 1 is taken as under 4 in the file. That
is one year off for a child born on January 1. Files that give counts by
age (`dep6`, `dep13`) keep the year-end estimate, because a count can't
show a child's age on January 1.
The 260–280% row pays 6%, 6% and 4%.

The federal tax subtraction falls with AGI. That rule is older than 2022,
but this fix applies from 2022. From then a separate filer
uses the same AGI bands as a single filer and half the cap
([2024 OR-40 instructions, Table 4](https://www.oregon.gov/dor/forms/FormsPubs/form-or-40-inst_101-040-1_2024.pdf#page=15)).

Cases: [or-care-subtraction](../tests/cases/or-care-subtraction.csv),
[or-care-child-age](../tests/cases/or-care-child-age.csv) and
[or-care-age-counts](../tests/cases/or-care-age-counts.csv).
