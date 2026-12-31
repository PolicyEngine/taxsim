# Virginia and West Virginia, second draw

**No new TAXSIM error established.** Of 5,000 synthetic returns, 4,890
agreed within $5 initially and 4,976 after correcting the calculator
against the archived print editions. The 24 remaining differences break
down into 12 affected by the edition of Virginia's instructions, 11 by
ownership of unemployment pay and one by a sales tax election.

The pinned first draw, `79d394ac9915a6cd5810dd8ea8d170b2b8042fd4`,
contains a calculator and two CSVs but no folder README. Its results
already label Schedule M ownership and sales tax. The repository also
documents the unemployment convention in [version 74](../doc/PAST-VERSIONS.md)
and the Virginia revision in [the SALT comparison](../doc/co-mt-va-salt-cap.md).
Novelty relative to a separate narrative cannot be verified.

## Returns within $5 out of 500

| Year | VA initial | VA print | WV initial | WV print |
|---|---:|---:|---:|---:|
| 2021 | 484 | 500 | 498 | 498 |
| 2022 | 478 | 499 | 494 | 497 |
| 2023 | 477 | 500 | 498 | 499 |
| 2024 | 485 | 500 | 497 | 498 |
| 2025 | 482 | 488 | 497 | 497 |
| Total | 2,406 | 2,487 | 2,484 | 2,489 |

The initial column uses the first draw's corrected method extended to
six ages and fractional ages. The print column limits joint capital
losses before allocating them and applies Virginia's limited deduction
worksheet. With the revised Virginia cap and an equal split of UI,
4,999 agree. The sales election below explains the last return.

| Remaining print difference | Count | Largest absolute gap | ID |
|---|---:|---:|---:|
| VA 2025 Schedule A edition | 12 | $59.62 | 4256 |
| WV Schedule M ownership | 11 | $237.96 | 3870 |
| VA sales tax | 1 | $6.00 | 1424 |

## Hand checks

* **VA limitation, 2.** [2021 Schedule A](https://taxsim.nber.org/historical_state_tax_forms/VA/2021/schedule-2021.pdf),
  page 2, lines 1–15. Expenses of $45,009 plus $10,000 income tax give
  $55,009. Three percent of $301,173 less $278,450 gives $682 rounded,
  below the 80% ceiling. Line 11 is 0.012. Restore $120 of the reduction
  attributable to income tax. Deduct $44,447 and $930 exemption to get
  $255,796. Form 760 line 16 gives $720 + 5.75% of $238,796 or $14,451.
  TAXSIM gives $14,450.74. The initial calculation omitted the limit.
* **VA loss, 1335.** Federal Schedule D line 21 allows $3,000 of $6,580.
  [2022 Form 760 instructions](https://taxsim.nber.org/historical_state_tax_forms/VA/2022/2022-760-instructions.pdf),
  line 17 worksheet, separate FAGI step 1 lines 5 and 11. The lower
  earner has $3,697 less $1,500 and $930 exemption, leaving $1,267.
  Split $16,097 into $1,267 and $14,830. The table gives $25 + $611,
  reducing $675 by $39. TAXSIM gives $136.84 + $500 rebate = $636.84.
* **WV loss, 1524.** [2022 IT-140](https://taxsim.nber.org/historical_state_tax_forms/WV/2022/PersonalIncomeTaxFormsAndInstructions.2022.pdf),
  Schedule M line 46. The spouse has ($898 + $10,653 − $3,000) / 2,
  rounded to $4,276. Subtract this, $8,000 and $4,000 exemptions from
  $247,677. Schedule I on $231,401 gives $2,775 + 6.5% of $171,401
  or $13,916 versus $13,916.10. Both loss examples initially allocated
  losses excluded from joint FAGI. TAXSIM used the deductible loss.
* **VA edition, 4164.** [2025 printed instructions](https://taxsim.nber.org/historical_state_tax_forms/VA/2025/2025-sch-a-instructions.pdf),
  page 1, line 5a, expressly qualify the cap as current at printing.
  [Schedule A](https://taxsim.nber.org/historical_state_tax_forms/VA/2025/schedule-2025.pdf),
  page 2, lines 6–15. The reduction is 3% of ($503,438 − $332,700)
  or $5,122. With $55,258 expenses plus the printed $10,000, the ratio
  rounds to 0.078. Deduct $50,916. After $12,000 age deduction and
  $1,730 exemptions, tax on $438,792 is $24,973. With the documented
  revision, estimated payment $24,926 fits under the phased cap.
  The ratio becomes 0.064, restoring $1,595 instead of $780.
  Tax falls to $24,926 versus $24,726.17 + $200. This matches
  [vatax22 lines 1431–1463](../src/47va.for#L1431).
  Not checked against the source: [revised 2025 instructions](https://www.tax.virginia.gov/sites/default/files/vatax-pdf/2025-sch-a-instructions.pdf)
  for the $40,000 limit, 30% phaseout above $500,000, $10,000 floor
  and separate-return halves. The state PDF returned 403.
* **WV ownership, 3870.** [2024 IT-140 instructions](https://taxsim.nber.org/historical_state_tax_forms/WV/2024/it140.PersonalIncomeTaxFormsAndInstructions.2024.pdf),
  page 27, Schedule M line 49, box c, require actual ownership. With
  primary UI the spouse has ($82 + $3,909 + $1,959) / 2 = $2,975.
  Subtract $8,000, $2,975 and $6,000 from $76,736. The $59,750–59,800
  band gives $2,173. Without a sui column, [begin line 140](../src/begin.for#L140)
  and [splitagi lines 32–40](../src/splitagi.for#L32) split $10,960 in
  half. [wvbenalloc line 938](../src/49wv.for#L938) and
  [wvtax22 lines 1041–1049](../src/49wv.for#L1041) then give both
  seniors $8,000. Tax on $54,736 is $1,935 versus $1,935.04.
  The primary-only form result holds for the intended facts. Repeating
  all 11 with explicit sui=0 brings every gap within $1.27.

      3870,2024,49,2,89,90,1,19,0,0,0,0,0,59826,0,0,82,3909,0,1959,0,0,10960,23202,0,0,0,0,88,1,2

* **VA election, 1424.** [2022 Schedule A](https://taxsim.nber.org/historical_state_tax_forms/VA/2022/schedule-2022.pdf),
  lines 5a, 5b and 18. Property tax alone exhausts the federal $5,000
  separate cap. Form 760 lines 4–16 give $75,659 − $11,341 − $61,349
  − $2,660 = $309, in the $275–325 band for $6. Electing sales tax
  leaves it deductible. [saletx lines 232–237](../src/saletx.for#L232)
  estimates exp(0.592 + 0.496 ln(75,659 / k) + 0.1813 ln(2)) × k
  with k = 2.59048 / 2.120, or $596.30. That brings taxable income
  to zero, consistent with TAXSIM. The input cannot settle the election.

## Draw and reproduction

Seed 20270216 was fixed before comparison. Ten blocks of 500 cover
2021–25, VA then WV. Independent selections overlap except where
incompatible. There are 333 separate returns, 500 below $15,000 wages,
500 above $250,000, 625 losses and 625 with at least two of UI,
business, pension and Social Security. All 1,667 assigned large
expenses itemized federally, as did 39 others. Ages span 18–90.
There are up to six dependents, including infants, students and older
relatives. Only option 88=1 and idtl=2 were set. No limits were targeted.

From the root with the forms commit available, run in order

    git fetch --depth 1 origin data/forms-text-2021-2025
    tools/build.sh
    python3 draw2vawv/check.py returns | cmp - draw2vawv/returns.csv
    python3 draw2vawv/check.py draw2vawv/returns.csv | cmp - draw2vawv/differences.csv

Both files retain every ID. Filter differences.csv on absolute
first_form_delta or form_delta above 5. These subtract the initial or
printed tax from siitax + srebate. The raw columns omit the rebate
add-back. alternative_delta tests revised VA payment limits or shared
WV UI. The comparison takes federal AGI, taxable benefits, itemization,
EIC, care credit and AMT from TAXSIM. It checks state calculations only.

## What the input cannot establish

* Actual joint ownership, pension type, exact birthdays, absent spouse
  income and senior eligibility. Assume equal investments, private
  pensions shared between similarly eligible spouses, midyear births
  and no unreported income.
* Dependency, student status, residence, other household resources,
  prior losses and special credits. Assume eligible dependents, full-year
  residence, no carryovers and owner occupation for property tax.
* Sales tax paid, election and actual income tax payment. The printed
  limitation assumes the line 5a ceiling binds. The alternative iterates
  payment from estimated tax. Federal items can conceal the election.

## What the archived texts lack

* Virginia's revised 2025 Schedule A instructions.
* A standalone Virginia Schedule A for 2024 and separate Schedule A
  instructions for 2022. The 2024 instructions supply the thresholds
  and the 2022 form supplies the worksheet.
