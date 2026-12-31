# Ohio and Pennsylvania, 2021–25

From the repository root, using Python 3.12 and a Fortran compiler, run

```sh
tools/build.sh
python3 sample2125ohpa/check.py | cmp - sample2125ohpa/returns.csv
python3 sample2125ohpa/check.py sample | cmp - sample2125ohpa/differences.csv
python3 sample2125ohpa/check.py sample2125ohpa/returns.csv
```

The last command accepts another CSV with the same header, numeric fields
and assumptions. It runs the supplied rows unchanged in both passes. Only
`sample` reproduces the initial encoding of infants as zero instead of 0.5.
The two TAXSIM runs are sequential. A row appears if any comparison with
the corresponding TAXSIM result differs by more than $5 in either direction.

These are synthetic examples, equally weighted across states and years.
The seed is 20270105. The frequencies are illustrative. The sample includes
200 senior primary filers, 40 separate returns, 92 unmarried parents and
400 couples filing jointly. Half the joint draws split wages when positive,
giving 160 two-wage returns among 329 joint returns with wages.

## Reading differences.csv

| Within $5 out of 160 | Initial | Baseline | Owners only | Aligned |
|---|---:|---:|---:|---:|
| 2021 | 154 | 154 | 160 | 160 |
| 2022 | 149 | 156 | 160 | 160 |
| 2023 | 156 | 156 | 160 | 160 |
| 2024 | 151 | 152 | 159 | 159 |
| 2025 | 94 | 94 | 94 | 160 |
| Total | 704 | 712 | 733 | 799 |

Compare initial_sim with initial_form. Compare sim with baseline, owners_only
and aligned. The final seven columns detail the aligned credits before
any nonrefundable limit. The tax and credits columns show gross and used
amounts. Positive sim_minus_aligned means TAXSIM charged more.

* Baseline corrects infant ages, the federal credit eligibility test and
  the 2022 percentage for PA Schedule DC. It excludes ordinary unemployment
  from Schedule SP. Row 770 has $10,613 of PA income and $7,581 of ordinary
  unemployment. Only the former enters the married forgiveness table.
* Owners only tests splitting joint pensions equally when both spouses are
  at least 55, as in src/misc.for lines 1470–1496. The baseline puts all
  pension income on the primary filer and assumes qualified retirement.
  Sharing can qualify both spouses for Ohio's $500 test or place half
  with a younger spouse whose distribution PA treats as taxable in this
  scenario. See src/36oh.for lines 685–706 and src/39pa.for lines 70–76.
* Aligned also substitutes two **unverified** 2025 TAXSIM rules. The Ohio
  bundle lacks the IT 1040 line 8a brackets, so baseline carries 2024
  forward. PA-40IN lacks the working credit, so baseline omits it.
  Reproducing src/36oh.for line 542 and src/39pa.for lines 213–219
  accounts for 55 and 11 differences respectively. This cannot validate
  those provisions. Four Ohio cases also involve a shared pension.
* Row 621 remains. PA-40IN 2024 pp.37–39, Schedule SP Table 2 includes
  separate filers. With a zero-income spouse, $12,094 is below $13,000,
  so $371 of tax is fully forgiven. With $4,000 of spouse income there
  is no forgiveness. The input lacks the other return. The one-filer
  allowance in src/39pa.for lines 108–110 and 144–145 yields $371.29.

## Scope and sources

Full-year residents, independent filers, no school district or local taxes,
no prior-year care expenses, all children qualifying, PA wages equal to
federal wages, one primary Schedule C below the Ohio deduction cap, ordinary
investment income and no special adjustments. The other separate filer
has no income in the baseline. Keep new samples within these assumptions.
The federal fields are v10, v12, v24 and v25. Form 2441 line 9a before
the federal limit is reconstructed from costs, earnings and federal AGI.
For Ohio use the permitted rate schedules (2021–22 p.31, 2023 p.46,
2024 p.18). Whole-dollar results can differ slightly from siitax.

The text reference is Git commit b7bc33d34f71515604d7526d4bf89cab8ceff85c
on data/forms-text-2021-2025. See OH annual IT 1040 booklets and 2025
bundle, PA annual PA-40IN, 2023 PA-40SP, 2025 PA-40DC and US Form 2441.
The PA/2025 preparation guide is for 2024. Earlier Schedule DC percentages
come from doc/state-medical-rules.md line 35. The missing Ohio and PA
2025 provisions prevent an independent five-year error rate.
