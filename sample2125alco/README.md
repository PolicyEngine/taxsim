# Alabama and Colorado form check, 2021–25

From the repository root with Python 3.12, run each command to completion.

```sh
tools/build.sh
python -B sample2125alco/returns.py
python -B sample2125alco/run.py --first
python -B sample2125alco/run.py --first --encoded
python -B sample2125alco/run.py --raw
python -B sample2125alco/run.py
python -B sample2125alco/run.py --no-prior
```

The 800 made-up returns are stored as a deterministic draw in
`returns.py`. Its stdout is the complete input CSV with LF line endings,
SHA-256 `2ef5c240d0b4b5378cc2410095c8738cac75000709b9f7af8e67bff056b555e1`.
The runner uses the same rows in memory. Pass a CSV path to run other
full-year households with the same integer columns and assumptions.
Use positive child ages, including 1 for infants, and zero for unused slots.
Use `--all` to see every calculation. Each invocation calls the executable once.
The program checks row identity and length before reporting totals.

Each 80-row block has 44 unmarried filers, 32 joint filers and four separate
filers. Twenty primary filers are seniors. Sixteen couples have two wages.
The seed is 20270100. Frequencies are illustrative and unweighted.

## Reading the comparison

Signed differences are TAXSIM less form, in dollars. A blank in
`differences.csv` means agreement within $5. Each ID appears once if any
of the three comparisons exceeded $5. The original calculator and original
zero-age encoding are retained under `--first`. Adding `--encoded` changes
only the age encoding. The corrected raw comparison uses siitax as reported.
The comparable column adds back separate payments to siitax, leaving
Colorado's on-return sales tax refund in both calculations.

| Year | First | First with infant encoding | Corrected raw | Comparable | Comparable with no prior SE paid |
|---|---:|---:|---:|---:|---:|
| 2021 | 111 | 112 | 160 | 160 | 150 |
| 2022 | 76 | 76 | 80 | 160 | 156 |
| 2023 | 71 | 73 | 80 | 160 | 146 |
| 2024 | 123 | 126 | 159 | 159 | 149 |
| 2025 | 144 | 144 | 160 | 160 | 154 |
| All | 525 | 531 | 639 | 799 | 755 |

The work column for Alabama gives AGI, standard and itemized deductions,
federal deduction before final rounding, personal and dependent exemptions
and taxable income. For Colorado it gives taxable income, gross tax, EITC,
care credit, child and family credits, senior housing, sales tax refund,
income tax addback, retirement subtraction and gift subtraction.

Notes mark the relevant inputs and worksheet changes. Several can occur
on one return. A tag need not by itself move tax by more than $5.

| Tag | Explanation |
|---|---|
| F | Federal deduction. The 2021 stimulus reduced fiitax but is absent from AL worksheet Part I. Restore it and refundable care, then compare Part II. Infant encoding can also change federal credits. |
| I | An infant entered as zero was treated as an empty age slot. This affects both federal and state credits. |
| S | AL Schedule A line 6 asks for prior years' SE tax paid this year. Use current Schedule SE as a proxy. The first pass assumed zero. |
| W | Include Additional Medicare actually withheld by each employer. Only 557 still differs. |
| P | Split retirement income and taxable Social Security equally when both spouses are 55 or older. Otherwise assign to the older spouse. The first pass used the primary alone. |
| H | CO senior housing. Home ownership alone does not establish the separate homestead exemption. Assume no exemption or grant override. |
| A | CO DR 0104 line 2 is limited by itemized deductions above the available federal standard deduction. |
| T | Exclude general sales tax on line 2. Federal v17 does not identify the election. Infer sales tax when the residual exceeds modeled net tax even with the addback, allowing a dollar for rounding. |
| C | Colorado Cash Back, $750 per eligible filer, paid separately in 2022. |
| B | Alabama grocery rebate, $150 per eligible filer, paid separately in 2023. |

See `doc/salt-rebates.md`, `src/06co.for` lines 1310–16 and `src/01al.for`
lines 389–97 for the payment conventions. Eligibility on earlier returns is
unknown. The first calculator also extended the CO table beyond $50,000
and used the bracket intercept instead of AL's printed worksheet above
$100,000. These small rounding differences are included in the amounts.

## Return 557

Alabama 2024, Form 40 booklet pp. 7, 9–10, 19, 30–31. One employer paid
$225,007. Schedule A line 6 takes withholding. Social Security is
$168,600 × 6.2% = $10,453.20. Medicare is $225,007 × 1.45% = $3,262.60
plus $25,007 × 0.9% = $225.06 (2024 Form 8959 instructions p. 1).
The rounded $13,941 beats $5,000. Unemployment is exempt. Line 16 is
$225,007 − $13,941 − $29,794 − $3,000 − $600 = $177,672.
Line 17 is $4,918 + 5% × $77,672 = $8,801.60, rounded to $8,802.

TAXSIM gives $8,814.85. In `src/sstax.for` lines 134–42 and 195–201,
the joint $250,000 threshold gives zero additional liability. In
`src/01al.for` lines 177–89, altax only reduces this amount for
unwithheld liability. It cannot restore the $225.06 withheld above the
individual threshold. It uses $13,715.80 and taxable income $177,896.94.
The smooth rate calculation at lines 374–78 accounts for the rest.
Multiple employers could change the withholding.

## Evidence and scope

Read the form texts at b7bc33d34f71515604d7526d4bf89cab8ceff85c
with git show. Use AL Form 40 booklets for 2021, 2024 and 2025,
40A booklets and Schedule A for 2022–23, CO 104 books, DR 0104CN,
DR 0347 and US 1040 instructions, Schedule SE and Form 8959.
The 2023 AL RS exclusion is inferred from later schedules. The full
2022–23 AL 40 booklets, 2020 federal recomputation tables and the
later standalone CO addback publication were unavailable in these texts.

This is a sample calculator. It uses TAXSIM federal amounts, including
v10, v12, v17, v18, v24, v25, v28, niit and cares. The AL 2021 Part II
approximation uses the current EIC where the old calculation would be
needed and assumes the child credit is usable up to tax. The low-income
families with EIC have zero federal deduction here. Other households may
need a full 2020 recomputation. Other limits include no independent state
AMT, special income, carryovers, part-year adjustments, disability,
grant, student or dependency exceptions, or high-income CO addbacks.
No sampled Colorado AGI reaches $300,000. Cash gifts are assumed eligible,
pensions are taxable defined contribution distributions, spouses filing
separately live together and both itemize if one does. The comparison
cannot determine actual prior payments, ownership, employer count or
eligibility for earlier-year rebates from these columns.
