# Did the wider draw find a new federal error?

No new kind of TAXSIM error emerged above $5. Of 5,000 synthetic returns,
4,785 agree within $5 after one worksheet correction. The draw has no
population weights. It tests net federal liability, so offsetting errors
or differences in intermediate displays can escape this comparison.

| Year | Within $5 first | Within $5 corrected | Printed table | Business inputs |
| --- | ---: | ---: | ---: | ---: |
| 2021 | 958 | 958 | 20 | 22 |
| 2022 | 944 | 944 | 25 | 31 |
| 2023 | 955 | 956 | 19 | 25 |
| 2024 | 958 | 958 | 18 | 24 |
| 2025 | 969 | 969 | 15 | 16 |
| All | 4,784 | 4,785 | 97 | 118 |

## Known differences

* Printed tax table versus continuous rates — 97, largest $6.40.
* Business wages and property basis unknown — 118, largest $2,381.18.

## Hand checks

**3323, 2024.** Head of household, AGI $122,059. Schedule A lines 5e,
8 and 11 give $10,000 + $34,667 + $4,978 = $49,645. Of $72,414 taxable,
$5,664 is qualified dividends. The [1040 instructions](https://www.irs.gov/pub/irs-prior/i1040gi--2024.pdf)
Tax Table row $66,750–66,800 gives $8,050 on $66,750. The Qualified
Dividends and Capital Gain Tax Worksheet lines 18–25 add $850 at 15%.
Subtract $4,000 for two children to get $4,900. TAXSIM gives $4,893.60
using continuous rates (tax01, src/tax01.for:356,566,644–647).
The worksheet matches the printed method. Each of the 97 has ordinary
income below $100,000 and taxable income within $1 of TAXSIM.

**1433, 2022.** $279,268 wages + $34,480 profit + $6,554 pension
less $462 half SE tax gives $319,840. Subtract the $14,700 senior
standard deduction. The resulting $305,140 exceeds the $170,050
[8995 heading](https://www.irs.gov/pub/irs-prior/f8995--2022.pdf)
and the $220,050 upper end in the 8995 instructions. With zero business
wages and basis, use no deduction. Section A of the 1040 Tax Computation
Worksheet gives 35% × $305,140 − $26,247 = $80,552. With sufficient
wages, 20% × ($34,480 − $462) gives $6,804 and tax becomes $78,171.
TAXSIM gives $78,170.82 (law87, src/law87.for:829–850). Neither business
assumption can be established from this row. All 118 come within $1.24
under the sufficient-wages assumption.

**2868, 2023.** The calculator missed [Schedule 3, line 6d](https://www.irs.gov/pub/irs-prior/f1040s3--2023.pdf).
Single, age 77. Schedule SE lines 4a and 10–13 give $14,851 × 92.35%
= $13,715, then $1,701 + $398 and a $1,050 deduction. AGI is $1,759
+ $14,851 + $1,148 − $1,050 = $16,708. Subtract $15,700 and the
Form 8995 line 14 limit of $202 to get $806. The 1040 table row
$800–825 gives $81. Schedule R page 2, lines 10–22, gives 15% ×
($5,000 − ($16,708 − $7,500)/2) = $59 rounded. That leaves $22.
TAXSIM correctly includes the credit and retains cents ($21.37,
law87, src/law87.for:1618–1627,1986–1990). Only this return used it.
The reconstruction uses the Schedule R boundaries in
tests/cases/pre-1998-credits.md and doc/maine/me-elderly-allowed.md.

Not checked against the source: [2023 Schedule R](https://www.irs.gov/pub/irs-prior/f1040sr--2023.pdf)
for the $5,000 base, $7,500 threshold, half-excess reduction, 15% rate
and resulting $59 credit and $22 liability. The PDF request was refused.

## What the inputs cannot tell

* Business wages, qualified property basis and service classification.
* Student status, disability, support, residence, relationship, SSNs,
  spouse's deduction election, advance payments and prior-year elections.
* Whether interest, gifts and care costs qualify, dividend character,
  exempt benefits and prior losses. See README.md for assumptions.

## What was missing from the texts

* Form 8995-A for the business limit. The zero-wage phase-in is an
  estimate using the 8995 instruction ranges.
* Schedule R itself. Schedule 3 and the 8812 instructions identify the
  credit and its place in the calculation.

## Reproduction

Use the pinned main checkout and Python 3.12. Read the IRS texts under
US/year at 830015173fed10653ceb155c520e713f625122fd. Each text names
the original PDF. Run from the repository root in order.

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 -B draw2fed/draw.py | cmp - draw2fed/returns.csv
    python3 -B draw2fed/compare.py < draw2fed/returns.csv | cmp - draw2fed/differences.csv

Join on taxsimid. differences.csv includes every row over $5 on either
pass. first_delta and delta subtract initial and corrected worksheet tax
from fiitax respectively. over5 marks the final exceptions. The state
check siitax + srebate is zero throughout. Federal tax includes NIIT and
the 2021 recovery rebate, excludes payroll tax and reflects SE tax via
its deductible half. The first pass already includes the earlier draw's
rebate and EIC corrections, the expanded age tests, loss limits, 2025
SALT worksheet and preferential AMT calculation. Only Schedule R changes
between passes. No sample row reaches the 2021 second care phaseout.
