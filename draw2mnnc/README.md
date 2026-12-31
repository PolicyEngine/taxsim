# Minnesota and North Carolina, 2021–25, second draw

Run from the repository root with Python 3.10 or later and a Fortran compiler.
The forms branch is read via git show at 830015173fed10653ceb155c520e713f625122fd.
The comparison uses the program at 672745cd276d7e7b2ffd29bd73db9c3eebea5ef1.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 -B draw2mnnc/verify.py

The seed 20270214 and sample.py encode the complete draw. returns.csv
contains the inputs. Run these in order to reproduce the three CSVs.

    python3 -B draw2mnnc/sample.py > draw2mnnc/returns.csv
    build/taxsim < draw2mnnc/returns.csv | python3 -B draw2mnnc/check.py --differences > draw2mnnc/differences.csv
    python3 -B draw2mnnc/sample.py --cases < draw2mnnc/differences.csv > draw2mnnc/cases.csv

For another input file with the same columns, replace cases.csv in both
places below. The included cases.csv contains the 411 final exceptions.

    build/taxsim < draw2mnnc/cases.csv | python3 -B draw2mnnc/check.py draw2mnnc/cases.csv

The draw uses 500 synthetic households per year and state. Each group
has 50 wage totals below $15,000 and 50 above $250,000. Across groups
333 file separately, 625 have losses, 625 combine at least two of the
four specified sources and 1,667 draw large itemizable expenses.
Limits and the filing status can affect whether itemizing saves tax.
Frequencies are illustrative. The model covers full-year residents,
up to six dependents, taxable private pensions,
cash gifts, ordinary mortgage interest and property taxes, eligible
rent or owner occupancy, and no advance payments or carryovers.
Separate spouses live together and the other spouse has no income and
does not itemize. Assume equal ownership of joint retirement income.
Older relatives qualify for dependency and household support tests.
Where a newborn has siblings eligible for care, paid care goes to those siblings.
Federal AGI and taxable Social Security are v10 and v12. State itemization
uses the components because the federal total can include state tax.
The calculator covers this sample's circumstances, including Minnesota AMT.

## Reading differences.csv

The 594 rows are the union of the flags below. Join id to taxsimid.
Actual equals siitax + srebate. Delta subtracts whichever of form (table)
and exact (continuous credits) is nearer. Positive means more tax in
the program. Only absolute deltas above $5 count as a final difference.
Before uses the same selection with the initial calculator. The flags
before and difference mark these failures. See [the report](REPORT.md).

* In 2023 rebate is the direct payment in srebate (rebatef.for 90–120).
  In 2024–25 home is the separate M1PR homeowner refund in v37 for owners
  (24mn.for 3376–3392, 3433–3447). The renter credit stays in the comparison.
  No separate refund or prior-year eligibility was audited.
  The diagnostic m1gap adds home back before selecting the nearer tax.
* Students marks a gap above $5 on that diagnostic if everyone 19–23
  were a full-time student. The final case assumes none are students.
* Marriage, work and rent mark printed-only gaps above $5 on M1
  where that credit changes under the continuous calculation.

The full output gives the federal starting amounts, Minnesota taxable
income and gross tax, then marriage, working family including child,
care and renter credits. Add AMT and subtract marriage down to zero before subtracting
the refundable credits. NC reports the D-400 taxable base and final tax.
The comparison retains cents in program output and uses a strict absolute
difference greater than $5.
