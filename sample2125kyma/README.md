# Kentucky and Massachusetts, 2021–25

From the repository root, use Python 3.10 or later and run one command at a time.

    tools/build.sh
    python -B sample2125kyma/check.py
    python -B sample2125kyma/check.py build/taxsim
    python -B sample2125kyma/check.py build/taxsim --detail
    python -B sample2125kyma/verify.py

The second command prints the exact input CSV. The next two print the summary
and every difference over $5 in any pass. Use `--all` for every comparison.
Add `--stdin` after the executable to supply another CSV with the same integer
fields and assumptions. Join by taxsimid. All output goes to standard output.
The sample is stored as a deterministic recipe in check.py with ten block
checksums in returns.csv. Each checksum includes the header and LF endings.

Seed 20270102 gives 80 independent households per state and year, with 32
joint, four separate and 44 unmarried filers. A quarter of primary filers
are seniors. The second wage quota is half of all couples across the sample.
The initial draw applied half to working couples, so a further 40 one-earner
couples drawn from the same random stream receive a second wage. Both passes
use the completed draw. Frequencies are illustrative, without survey weights.

## Reading differences.csv

The first comparison uses joint filing and one pension owner in Kentucky,
and omits the Massachusetts bank exemption. The raw comparison corrects
the calculator but keeps siitax unchanged. The form comparison adds back
the separately reported srebate because the 2022 Massachusetts estimate
of the 2021 refund is outside Form 1. Gaps are TAXSIM less form tax in
dollars. Maxima are absolute and counts use a strict $5 cutoff.

Of 800, 621 agree initially, 722 after corrections and 787 after separating
the refund. Kentucky has no remaining differences over $5. Form 740 filing
status 2 permits two columns and a standard deduction in each. Both spouses
must have income. Compare with joint filing after individual age credits.
Assume equal ownership of investments and UI, and equal pensions when both
are 55 or older. Of 73 initial Kentucky differences, 19 involve a pension
above one exclusion. See src/18ky.for ky740 lines 798–866 and kytax22
lines 1115–1135, src/misc.for penalloc and src/splitagi.for.

All 65 Massachusetts 2022 differences fall within $1.50 after removing the
refund estimate (src/22ma.for ma62f lines 1196–1204). For the other 13
differences, assume all interest is from Massachusetts banks. The
[2023 Form 1](https://taxsim.nber.org/historical_state_tax_forms/MA/2023/dor-2023-inc-form-1.pdf#page=2)
line 5 exempts $100 or $200 jointly. Schedule Y line 9c allows gifts against
Part B income including local bank interest, as explained on page 21 in
[2023](https://taxsim.nber.org/historical_state_tax_forms/MA/2023/dor-2023-inc-form1-instructions.pdf#page=21)
and [2024](https://taxsim.nber.org/historical_state_tax_forms/MA/2024/dor-2024-inc-form-1-inst_1.pdf#page=21).
In matax22, src/22ma.for lines 1391–1438, TAXSIM protects interest from
the gift deduction, reserves exemptions for separate filers and reduces
the gift by the bank exemption in 2023. Twelve 2023 gaps reach $15.48.
The single 2024 gap is $7.45. Switching all interest to Schedule B brings
12 of 13 within $5. The separate filer could have a mix of both kinds.
The sensitivity check in verify.py reproduces the restriction independently
of the main comparison. No gap establishes an error independent of ownership
or bank location.

## Scope

Forms text comes from b7bc33d34f71515604d7526d4bf89cab8ceff85c.
Federal v10, v12, v24 and v25 supply AGI, taxable benefits, care credit
and EITC. State deductions use individual cash gifts and eligible mortgage
interest because v17 combines items and can be zero on standard returns.
Assume private pensions, qualifying children, separate filers living apart,
no rental subsidies, qualifying homes below the assessment ceiling and
no additional water charges. Only positive capital gains are modeled.
The sample does not exercise the Massachusetts surtax. Other households
outside these assumptions need additional worksheets.

The 2021 Kentucky 2441-K worksheet is absent. The six care cases use the
pre-expansion estimate described in src/18ky.for lines 639–653. Each has
AGI above $43,000 and sufficient earnings and federal tax. The numeric
Massachusetts line 22 tables for 2021–24 were missing from the text, so
the 2025 5% table supplies the bands. Schedule CB is missing for 2021–23.
Use the annual limits in the instructions and the later worksheet layout.
These estimates limit what the sample can establish.
