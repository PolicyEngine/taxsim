# Minnesota and North Carolina, 2021–25

Run from the repository root with Python 3.12 and a Fortran compiler.
The forms branch is read via git show at b7bc33d34f71515604d7526d4bf89cab8ceff85c.
The comparison uses the program at df0e67e665281126979d16b5a15d7067c16d7f90.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 -B sample2125mnnc/verify.py

The seed 20270103 and sample.py encode the complete draw. returns.csv is
the index and SHA-256 digest of each group of 80 CSV rows with LF endings.
Print the 800 inputs or the 800 calculations with these commands.

    python3 -B sample2125mnnc/sample.py
    python3 -B sample2125mnnc/sample.py | build/taxsim | python3 -B sample2125mnnc/check.py

For another input file with the same columns, replace cases.csv in both
places below. The included cases.csv contains the 34 final exceptions.

    build/taxsim < sample2125mnnc/cases.csv | python3 -B sample2125mnnc/check.py sample2125mnnc/cases.csv

The draw uses independent synthetic households, 80 per year and state.
Frequencies are illustrative. The model covers full-year residents,
eligible dependent children through age 18, taxable private pensions,
cash gifts, ordinary mortgage interest and property taxes, eligible
rent or owner occupancy, and no advance payments or carryovers.
Separate spouses live together and the other spouse does not itemize.
Where a newborn has siblings eligible for care, paid care goes to those siblings.
Federal AGI and taxable Social Security are v10 and v12. State itemization
uses the components because the federal total can include state tax.
The calculator covers this sample's circumstances, including no state AMT.

## Reading differences.csv

Each row exceeded $5 before or after correction on at least one basis
using the final input encoding. Delta equals siitax plus outside_m1 minus
the printed return. Positive means more tax in the program.

* In 2023 outside_m1 is the direct rebate in srebate (rebatef.for 90–120).
  In 2024–25 it is the separate M1PR homeowner refund in v37 for owners
  (24mn.for 3376–3392, 3433–3447). The renter credit stays in the comparison.
  No separate refund or prior-year eligibility was audited.
* Before assigns retirement income to the primary spouse, estimates the
  missing 2022 M1M thresholds and allows unmarried newborn claims in 2021–22.
  The final calculation splits pensions and taxable benefits evenly, uses
  tests/cases/mn-worksheets.md for 2022 M1M and applies the joint restriction.
  Ownership and newborn label resolved gaps. An earlier input trial used
  zero for infants, meaning unknown. Using 0.5 resolves NC 82, 140, 145,
  609 and 612. The seed and all draws stay fixed.
* Marriage uses the printed M1MA line 8 table. Marriage_split depends
  on the assumed retirement split. Investment is the 2021 M1WFC eligibility
  limit. Working and rent compare printed M1WFC and M1RENT tables with
  continuous calculations. The M1 tax table also contributes a few dollars.

The full output gives the federal starting amounts, Minnesota taxable
income and gross tax, then marriage, working family including child,
care and renter credits. Subtract marriage down to zero before subtracting
the refundable credits. NC reports the D-400 taxable base and final tax.
The comparison retains cents in program output and uses a strict absolute
difference greater than $5.
