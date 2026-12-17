# Arizona itemization with the federal standard deduction

These seven synthetic cases await #254. The federal standard deduction
trial in `src/tcalc.for` clears mortgage interest before Arizona chooses
its deduction. The expected CSV gives signed percentage responses to a
$9,000 premium increase with one pass (option 91).

Arizona Form 140 Schedule A instructions, page 1, for 2019 say “You may
itemize on your Arizona return, even if you do not itemize on your federal
return.” The 2020–25 instructions say “You may itemize your deductions on
your Arizona return even if you do not itemize on your federal return.”
The federal forms allow the “Standard deduction or itemized deductions
(from Schedule A)”.

Each year the single standard deduction is the same for both returns.
Interest plus modeled sales tax starts below it. Federal Schedule A adds
only $1,500 ($9,000 less 7.5% of $100,000), leaving federal items below
the standard deduction. Arizona adds the full $9,000. Multiply the excess
over the standard deduction by the Arizona rate and divide by −$9,000 to
obtain the state response as a fraction.

| Year | IRS Form 1040 | AZ standard | AZ rate | AZ election | IRS Schedule A | Model sales tax |
|---|---:|---|---:|---|---|---:|
| 2019 | [$12,200](https://www.irs.gov/pub/irs-prior/f1040--2019.pdf#page=2) | [Form 140](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2019_140i.pdf#page=17) | [4.17%](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2019TablesXY.pdf#page=1) | [Schedule A](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2019_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2019.pdf#page=1) | $895.28 |
| 2020 | [$12,400](https://www.irs.gov/pub/irs-prior/f1040--2020.pdf#page=1) | [Form 140](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2020_140-i.pdf#page=17) | [4.17%](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2020_Tables%2520XY.pdf#page=1) | [Schedule A](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2020_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2020.pdf#page=1) | $903.78 |
| 2021 | [$12,550](https://www.irs.gov/pub/irs-prior/f1040--2021.pdf#page=1) | [Form 140](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2021_140i.pdf#page=19) | [4.17%](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2021_TablesXY.pdf#page=1) | [Schedule A](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2021_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2021.pdf#page=1) | $912.36 |
| 2022 | [$12,950](https://www.irs.gov/pub/irs-prior/f1040--2022.pdf#page=1) | [Form 140](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2022_140i.pdf#page=20) | [2.98%](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2022_TablesXY.pdf#page=1) | [Schedule A](https://azdor.gov/sites/default/files/2023-03/FORMS_INDIVIDUAL_2022_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2022.pdf#page=1) | $923.12 |
| 2023 | [$13,850](https://www.irs.gov/pub/irs-prior/f1040--2023.pdf#page=1) | [Form 140](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140i.pdf#page=21) | [2.50%](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140i.pdf#page=21) | [Schedule A](https://azdor.gov/sites/default/files/2023-12/FORMS_INDIVIDUAL_2023_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2023.pdf#page=1) | $947.60 |
| 2024 | [$14,600](https://www.irs.gov/pub/irs-prior/f1040--2024.pdf#page=1) | [Form 140](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2024_140i.pdf#page=21) | [2.50%](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2024_140i.pdf#page=21) | [Schedule A](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2024_140SchedAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2024.pdf#page=1) | $966.86 |
| 2025 | [$15,750](https://www.irs.gov/pub/irs-prior/f1040--2025.pdf#page=2) | [Form 140](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2025_140i.pdf#page=21) | [2.50%](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2025_140i.pdf#page=21) | [Schedule A](https://azdor.gov/sites/default/files/document/FORMS_INDIVIDUAL_2025_140SCHAi.pdf#page=1) | [Lines 1–4](https://www.irs.gov/pub/irs-prior/f1040sa--2025.pdf#page=1) | $977.86 |

For 2025, [Arizona Laws 2026, ch. 140, §§16 and 35](https://www.azleg.gov/legtext/57leg/2R/laws/0140.pdf#page=29)
confirms the $15,750 single amount for tax years beginning after December 31, 2024.
