# Maryland worksheet comparison

The first five fixture tables give **all 119 existing rows that changed** relative to 5c435e1. Of those, 52 change net tax at the printed cent. The [last fixture](#md-worksheets) covers **all 656 new cases**, including 529 with changed output and 127 with unchanged output. IDs are local to each file. [Sources, page numbers, annual thresholds and assumptions](md-worksheets.md) apply to every row by year. [Inputs](../tests/cases/md-worksheets.csv) and [full output](../tests/expected/md-worksheets.csv) include the other fields.

## How to read the tables

Dollar cells show **main → revised**. A single number means the two agree. The statutory result using the published tables equals the revised value unless a **third amount in parentheses** gives a different result. For example, ID 217 shows `0 → 154.91 (155)` for the EIC. That means $0 on main, $154.91 here and $155 with the tax-year tables. Negative net tax is a refund. Rate changes are percentages from TAXSIM’s one-cent probe. TAXSIM caps the displayed rate at 999% when the probe crosses a large credit cliff. The forms have no equivalent continuous marginal rate.

* The five dollar columns correspond to `staxbc`, `v39`, `sptcr`, `v40` and `siitax`. The comparison applies the filing tables to reported positive income, uses the IRS EIC table including its partial final bands, and applies the Maryland tax table to TAXSIM’s state taxable income. It takes federal AGI, deductions and any separate RELIEF payment as given. This isolates the worksheets. The [2017 and 2018 Maryland tables](md-worksheets.md#sources-by-year) are available through NBER. Dollar columns are rounded separately after the full calculation.
* “Exempt” means liability vanishes before any credits. “Reporting” means net tax was already right under continuous rates and the displayed EIC or total credits changed. Payment amounts remain outside total credits. A change in the sign of printed zero counts as the same dollar amount. In payments-2020-returns-limits ID 1723 the $1 earnings floor also changes the marginal rate. “18B equality” marks an eligible income level. Case 21022 has no tax left after EIC, and case 25022 is already exempt.
* The 2017–18 dependent cases also correct the standard deduction and taxable income. In 17019 and 17020 the deductions move from $0 to $1,559.85 and $1,560, leaving $8,839.15 and $8,840 taxable. In 18019 and 18020 they move from $0 to $1,799.85 and $1,800, leaving $10,199.15 and $10,200 taxable. The exemption still controls final liability below each threshold.
* The public inputs have no blindness flag. ID 209 is the unmodified control. Setting the internal blindness count to one in temporary builds gives $272.88 before credits on both builds, against $274 from the [2019 table, p. 28](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2019.pdf#page=28). Gross income stays $13,000 and the personal exemption increases by $1,000.

## Reconciliation with the earlier reviews

* **2020 and 2021 joint returns.** The [2020 booklet, pp. 20 and 24](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2020.pdf#page=20) suggests $530 for IDs 122, 243 and 1411. We follow [Chapter 40, pp. 1–3 and 5](https://mgaleg.maryland.gov/2021RS/Chapters_noln/CH_40_sb0218t.pdf#page=1) and apply the ordinary 45% to joint filers in 2020, giving $242.10. The [2021 booklet, pp. 19 and 23](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2021.pdf#page=19) explicitly assigns married filers to 18A and 21A. ID 1410 gets 45% of $1,502 plus a separate $500 payment, with zero tax before credits. Applying the $530 cap suggested in issues 205 and 243 after the filing correction would instead give a $1,030 refund.
* **Filing comes first.** The actual payments ID 918 has no dependents. Its $10,000 is below the [2021 separate threshold of $12,550, p. 7](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2021.pdf#page=7). Case 222 adds the dependent described in the handoff. Case 223 raises wages to $12,600, exposing the independent 18B credit. Similarly, ID 220 is below the 2024 head threshold. Case 303 adds offsetting gains and losses to force filing and test 18B directly. Issue 205’s ID 1314 also falls below the [2019 threshold of $12,200, p. 7](https://interactive.marylandtaxes.gov/Individuals/iFile_ChooseForm/PriorYearForms/Resident_Booklet_2019.pdf#page=7). With payments suppressed, its net tax moves from $143.64 to −$76.36. The [2019 IRS table, p. 32](https://www.irs.gov/pub/irs-prior/p596--2019.pdf#page=32) gives $271 × 28% = $75.88 refunded. The −$43.87 to −$148.12 change belongs to the $8,000 cases 134 and 142. IDs 113, 117 and 917 continue to exclude separate filers from the EIC under the repository’s assumption about separation.
* **Reported amounts.** The earlier 2019 Worksheet 21A subtraction already works on this base for ID 120. ID 118 needs the subtraction for 2018. Cases 206–208 remove the three erroneous pretax amounts without claiming poverty credits. In case 215 the 2023 reported credits add the $278.70 EIC and $82.05 of poverty credit. The continuous schedule yields $360.75 and the [tax table, p. 31](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2023/Resident-Booklet.pdf#page=31) yields $362.

## Changes from 84fd7bb

Of the 615 original Maryland cases, 32 changed relative to 84fd7bb, including 29 net changes. Two more snapshots changed, ID 122 in `fed-eitc-childless-age-dependents` and ID 1411 in `payments-2020-returns`. Those two rows have the same results as their namesakes here. This gives **34 moved rows and 31 net changes**. The table below covers all 34, including the 22 cases where statutory earnings or equality change the poverty credit. ID 227 changes only the marginal rate. Its $6,000 business loss still exceeds wages after a one-cent increase, so the 5% credit no longer reduces the 4% marginal rate.

Net columns compare main (5c435e1), the first PR (84fd7bb), the revision and the law using published tables. The component column shows **84fd7bb → revised (table)**. Each change in EIC or poverty credit also changes total credits by the same amount. The rate column compares those same two builds. For these 34 rows the revised dollars also give the statutory result using continuous rates. For 2020 joint filers, the table comparison uses the [IRS EIC table, pp. 32–34](https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=32), including the zero-credit band at $21,709 and the $538 band containing $14,679–$14,681.

| ID | Main net | 84fd7bb net | Revised net | Law net | Component | Rate change | Reason |
|---:|---:|---:|---:|---:|---|---|---|
| 122 | -242.10 | -530 | -242.10 | -242.10 | EIC 530 → 242.10 |  | joint 45% EIC |
| 204 | 280 | 280 | 0 | 0 | 18B 0 → 280 (281) | 4.04 → 0 | SE loss reduces earnings to $8,000 |
| 227 | 51 | 51 | 51 | 51 | 18B 0 | -1 → 4 | loss still exceeds wages after probe |
| 238 | 294.48 | 194.48 | 201.55 | 202.06 | 18B 100 → 92.94 |  | deduct half of SE tax |
| 239 | 367.16 | 267.16 | 274.22 | 274.06 | 18B 100 → 92.94 |  | deduct half of SE tax |
| 240 | 356.47 | 231.47 | 286.77 | 287.30 | 18B 125 → 69.70 |  | net profits and losses, deduct half of SE tax |
| 243 | -242.10 | -530 | -242.10 | -242.10 | EIC 530 → 242.10 |  | joint 45% EIC |
| 300 | 267.56 | 17.56 | 28.15 | 27.60 | 18B 250 → 239.40 |  | deduct half the spouse’s SE tax |
| 301 | 191.84 | 16.84 | 72.14 | 71.30 | 18B 175 → 119.70 |  | net both spouses’ SE income, deduct half of SE tax |
| 1411 | -232.10 | -530 | -242.10 | -242.10 | EIC 530 → 242.10 |  | joint 45% EIC |
| 17022 | 108.85 | 169.71 | 0 | 0 | 18B 0 → 169.71 (171.50) | 7.86 → 999 | earnings and AGI at guideline |
| 17025 | 319.90 | 319.90 | 219.90 | 219 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 18015 | 279.96 | 0 | 0 | 0 | tax and 18B 0 → 279.96 (279) |  | separate, $5 filing test, 18B offsets tax |
| 18017 | 232.46 | 0 | 0 | 0 | tax and 18B 0 → 232.46 (231) |  | separate, $5 filing test, 18B offsets tax |
| 18022 | 98.63 | 165.77 | 0 | 0 | 18B 0 → 165.77 (165.50) | 7.86 → 999 | earnings and AGI at guideline |
| 18025 | 318.48 | 318.48 | 218.48 | 219 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 19022 | 182.16 | 182.16 | 0 | 0 | 18B 0 → 182.16 (181.50) | 7.86 → 999 | earnings and AGI at guideline |
| 19025 | 339.85 | 339.85 | 239.85 | 241 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 20022 | 76.39 | 76.39 | 0 | 0 | 18B 0 → 76.39 (77) | 11.69 → 999 | earnings and AGI at guideline |
| 20025 | 353.15 | 353.15 | 253.15 | 252 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 20030 | 519.86 | -0.28 | -0.13 | 0 | EIC 0.28 → 0.13 (0) | 7.65 → 3.44 | joint 45% EIC at final band |
| 20039 | -48.60 | -530 | -242.10 | -242.10 | EIC 530 → 242.10 |  | joint 45% EIC |
| 20040 | -48.55 | -530 | -242.10 | -242.10 | EIC 530 → 242.10 | 0 → 3.44 | joint 45% EIC |
| 20041 | -48.47 | -530 | -242.07 | -242.10 | EIC 530 → 242.07 (242.10) | 0 → 3.44 | joint 45% EIC |
| 21025 | 359.33 | 359.33 | 259.33 | 260 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 22022 | 123.09 | 123.09 | 0 | 0 | 18B 0 → 123.09 (123) | 11.69 → 999 | earnings and AGI at guideline |
| 22025 | 399.23 | 399.23 | 299.23 | 300 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 23022 | 149.84 | 149.84 | 0 | 0 | 18B 0 → 149.84 (149) | 11.69 → 999 | earnings and AGI at guideline |
| 23025 | 459.08 | 459.08 | 359.08 | 359 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 24022 | 133.39 | 133.39 | 0 | 0 | 18B 0 → 133.39 (136) | 11.69 → 999 | earnings and AGI at guideline |
| 24025 | 486.15 | 486.15 | 386.15 | 385 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |
| 25025 | 489 | 489 | 389 | 390 | 18B 0 → 100 | 4.75 → 999 | AGI at guideline |

### Additional cases

Of 41 added cases, the following 18 differ from running the same inputs through 84fd7bb. The other 23 reproduce 84fd7bb in all fields. The [full fixture](#md-worksheets) includes both groups. The [2025 IRS table, pp. 30–33](https://www.irs.gov/pub/irs-prior/p596--2025.pdf#page=30) and [Maryland table, p. 34](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2025/resident-booklet.pdf#page=34) apply to the 2025 comparisons. IDs 338 and 339 retain the continuous child-credit phaseout. Their $499.95 and $0.05 credits compare with $450 and $0 on Worksheet 21C. IDs 342–350 test the printed steps with option 88.

| ID | Main net | 84fd7bb net | Revised net | Law net | Component | Rate change | Reason |
|---:|---:|---:|---:|---:|---|---|---|
| 317 | 397.05 | 297.05 | 397.05 | 398 | 18B 100 → 0 | -0.96 → 4.04 | 18B, signed SE loss |
| 318 | 397.09 | 297.09 | 397.09 | 398 | 18B 100 → 0 |  | 18B, signed SE loss |
| 319 | 397.13 | 297.13 | 397.08 | 397.95 | 18B 100 → 0.05 |  | 18B, signed SE loss |
| 320 | 301.81 | 298.27 | 301.81 | 301.53 | 18B 100 → 96.47 |  | 18B, deduct half of SE tax |
| 321 | 0 | 0 | 0 | 0 | 18B 383.36 (383) | 999 → 0 | 18B, earnings below guideline |
| 322 | 383.36 | 383.36 | 0 | 0 | 18B 0 → 383.36 (383) | 4.04 → 999 | 18B, earnings at guideline |
| 324 | 403.55 | 303.55 | 303.55 | 305 | 18B 100 | 999 → -0.96 | 18B, AGI below guideline |
| 325 | 403.55 | 403.55 | 303.55 | 305 | 18B 0 → 100 | 4.04 → 999 | 18B, AGI at guideline |
| 330 | -2105.63 | -2297.75 | -2297.75 | -2297.75 | 21C 500 | 999 → 0 | exempt, 21C below $15,000 |
| 331 | -1605.62 | -1797.75 | -2297.75 | -2297.75 | 21C 0 → 500 | 0 → 999 | exempt, 21C at $15,000 |
| 333 | -2213.23 | -2395.85 | -2395.85 | -2395.85 | 21C 500 | 999 → 0 | exempt, 21C below $15,000 |
| 334 | -1713.22 | -1895.85 | -2395.85 | -2395.85 | 21C 0 → 500 | 0 → 999 | exempt, 21C at $15,000 |
| 336 | -2280 | -2280 | -2030 | -2034.05 | 21C 750 → 500 | -10.30 → -15.30 | exempt, 21C maximum |
| 337 | -2400.68 | -2447.65 | -2447.60 | -2447.60 | 21C 500.05 → 500 | 5 → 0 | exempt, 21C maximum |
| 343 | -2350.60 | -2397.60 | -2447.60 | -2447.60 | 21C 450 → 500 | 0 → 999 | exempt, 21C, option 88 |
| 346 | -2261.60 | -2347.60 | -2397.60 | -2397.60 | 21C 400 → 450 | 0 → 999 | exempt, 21C, option 88 |
| 349 | -1435.61 | -1435.61 | -1485.61 | -1483 | 21C 0 → 50 | 11.94 → 999 | 21C, option 88 |
| 18054 | 199.25 | 0 | 199.25 | 200 | tax 0 → 199.25 (200) | 0 → -0.96 | separate, $5 filing test, interest only |

### Hand calculations

* **2018 separate filing.** ID 18054 has $10,000 interest, above $5. Deduct $1,500 and $3,200 to get $5,300 taxable. Tax is $90 + 4.75% × $2,300 = $199.25, or $200 in the [2018 table, p. 29](https://taxsim.nber.org/historical_state_tax_forms/MD/2018/Resident_Booklet.pdf#page=29). No earnings means no poverty credit. In 18015 and 18017, $11,999 of wages less 15% and the $3,200 exemption leaves $6,999.15, or $5,999.15 with the senior exemption. The $599.95 credit limit covers the respective $279.96 and $232.46 liabilities ($279 and $231 by table).
* **2020 joint EIC.** IDs 122, 243 and 1411 have zero tax after the filing test. Refund 45% × $538 = $242.10 under [Chapter 40](md-worksheets.md#credits-and-ordering). Only the individual control 328 gets the $530 cap in this comparison.
* **2024 earned income.** ID 318 has $2,000 wages − $2,000 SE loss = $0 earnings. The $14,900 interest leaves $9,465 taxable and $397.09 due. In ID 320, half of SE tax is $1,000 × 92.35% × 15.3% ÷ 2 = $70.64775. The credit is 5% × ($2,000 − $70.64775) = $96.4676125. TAXSIM retains the dividend increment in its general tax base, so $398.272637 less that credit rounds to $301.81. The [2024 table, p. 34](https://www.marylandcomptroller.gov/content/dam/mdcomp/tax/instructions/2024/Resident-Booklet.pdf#page=34) gives $398 before credits for both cases.
* **Poverty guideline.** At $12,060 in 17022 both incomes equal the guideline. The smaller of 5% × $12,060 = $603 and $282.42 − $112.71 = $169.71 cancels the balance. In 18022 the $607 ceiling likewise covers the $165.77 balance. In 2024, 322 isolates earnings at $15,060 with AGI $500 lower, and 325 isolates AGI at $15,060 with $2,000 of earnings. An extra cent disqualifies each.
* **2023–24 child credit.** In 331 and 334, one five-year-old qualifies for $500 at $15,000 AGI. With no tax, refunds are $3,995 × 45% + $500 = $2,297.75 and $4,213 × 45% + $500 = $2,395.85. An extra cent removes $500.
* **2025 child credit.** In 336, $10,000 AGI leaves zero excess over $15,000, so the credit is $500. Adding $3,400 × 45% yields a $2,030 refund, or $2,034.05 with the $3,409 IRS table amount. In 346, $16,000 gives one $50 step and a $450 credit. In 349, $24,000 gives nine steps and $50.

## Cross-state comparison

The original review recorded the coverage and counts but supplied neither its input generator nor its seed. This replication uses 70 records for each of 51 jurisdictions in each year 2010–25. It includes 13,582 records with negative self-employment income, zero to three dependents aged 1–80, wages and SE income up to $80,000, interest and Social Security. All three executables ran sequentially with the same 57,120 records. Across all 54 output fields, **no federal or other-state output changed**. All changes were in Maryland from 2017 onward.

| Year | Records differing from 5c435e1 | Net state tax changes |
|---|---:|---:|
| 2010–16 | 0 | 0 |
| 2017 | 24 | 15 |
| 2018 | 24 | 15 |
| 2019 | 19 | 12 |
| 2020 | 21 | 17 |
| 2021 | 28 | 20 |
| 2022 | 33 | 17 |
| 2023 | 32 | 13 |
| 2024 | 39 | 14 |
| 2025 | 33 | 12 |
| **Total** | **253** | **135** |

On this sample, 84fd7bb differed from main on 252 rows and 132 net amounts. The revision differed from 84fd7bb on 10 rows and eight net amounts. The original review reported 260 and 130 for 84fd7bb on its own sample. Reverse and shuffled runs of all 656 Maryland cases matched the revised snapshot by ID.

<details>
<summary>Reproduce the comparison inputs with Python 3</summary>

The SHA-256 of the CSV stream with LF endings is `80989d00160e8c755e8dc5dc1782a9f6a2c6857b6beb429b9d157385c5b9cdfa`.

```python
import random

rng = random.Random(263)
losses = set(rng.sample(range(57120), 13582))
print("taxsimid,year,state,mstat,page,sage,depx,age1,age2,age3,"
      "pwages,swages,intrec,gssi,psemp,ssemp,idtl")
for i in range(57120):
    year, state = 2010 + i // 3570, 1 + i // 70 % 51
    j = i % 70
    m = (1, 2, 3, 6, 8, 33, 66)[j % 7] if j < 68 else (0, 5)[j - 68]
    age = rng.randint(18, 80)
    spouse = rng.randint(18, 80) if m == 2 else 0
    n = 0 if m in (0, 8) else rng.randint(int(m == 5), 3)
    deps = [rng.randint(1, 80) for _ in range(n)] + [0] * (3 - n)
    wages = rng.choice([0, 8000, 10000, 12000, 15000, 80000,
                        rng.randint(0, 80000), rng.randint(0, 25000)])
    swages = rng.randint(0, 20000) if m == 2 else 0
    interest = rng.choice([0, 0, 1000, 5000, rng.randint(0, 16000)])
    ss = rng.choice([0, 0, 0, 12000, rng.randint(0, 30000)])
    if i in losses:
        se = -rng.randint(1, 10000)
    else:
        se = rng.choice([0, 0, 0, 0, 2000, 80000, rng.randint(1, 80000)])
    sse = rng.choice([0, 0, 1000, 5000]) if m == 2 and se >= 0 else 0
    print(i + 1, year, state, m, age, spouse, n, *deps, wages, swages,
          interest, ss, se, sse, 2, sep=",")
```

</details>

## fed-eitc-childless-age-dependents

[Input](../tests/cases/fed-eitc-childless-age-dependents.csv) · [Snapshot](../tests/expected/fed-eitc-childless-age-dependents.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 84 | 2018 | 0 | 0 → 145.32 | 0 | 145.32 | -145.32 |  | exempt, 18A/21A, adult dependent, reporting |
| 85 | 2018 | 0 | 0 → 145.32 | 0 | 145.32 | -145.32 |  | exempt, 18A/21A, adult dependent, reporting |
| 87 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -148.12 |  | exempt, 18A/21A, adult dependent, reporting |
| 88 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -148.12 |  | exempt, 18A/21A, adult dependent, reporting |
| 90 | 2020 | 0 | 0 → 530 | 0 | 530 | -530 |  | exempt, 18A.1, adult dependent, reporting |
| 91 | 2020 | 0 | 0 → 530 | 0 | 242.10 → 530 | -242.10 → -530 |  | exempt, 18A.1, adult dependent |
| 93 | 2021 | 0 | 0 → 530 | 0 | 530 | -1030 |  | exempt, 18A.1, adult dependent, payment 500, reporting |
| 94 | 2021 | 0 | 0 → 530 | 0 | 516.38 → 530 | -516.38 → -530 | -6.89 → 0 | exempt, 18A.1, adult dependent |
| 95 | 2022 | 0 | 530 | 0 | 0 → 530 | -530 |  | exempt, 18A.1, adult dependent, reporting |
| 96 | 2024 | 0 | 573.75 (576) | 0 | 0 → 573.75 (576) | -573.75 (-576) |  | exempt, 18A.1, adult dependent, reporting |
| 97 | 2024 | 0 | 0 → 573.75 (576) | 0 | 0 → 573.75 (576) | 0 → -573.75 (-576) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 98 | 2024 | 0 | 0 → 573.75 (576) | 0 | 0 → 573.75 (576) | 0 → -573.75 (-576) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 100 | 2024 | 0 | 258.19 (259.20) | 0 | 0 → 258.19 (259.20) | -258.19 (-259.20) |  | exempt, 18A/21A, adult dependent, reporting |
| 101 | 2024 | 0 | 258.19 (259.20) | 0 | 0 → 258.19 (259.20) | -258.19 (-259.20) |  | exempt, 18A/21A, adult dependent, reporting |
| 103 | 2024 | 116.13 → 0 | 224.16 (223.20) | 0 | 0 → 224.16 (223.20) | -108.03 → -224.16 (-223.20) | 8.19 → 3.44 | exempt, 18A/21A, adult dependent |
| 104 | 2024 | 116.13 → 0 | 224.16 (223.20) | 0 | 0 → 224.16 (223.20) | -108.03 → -224.16 (-223.20) | 8.19 → 3.44 | exempt, 18A/21A, adult dependent |
| 112 | 2024 | 0 | 612 (614) | 0 | 0 → 612 (614) | -612 (-614) |  | exempt, 18A.1, adult dependent, reporting |
| 114 | 2024 | 0 | 0 → 612 (614) | 0 | 0 → 612 (614) | 0 → -612 (-614) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 116 | 2021 | 401.13 (402) | 0 → 530 | 0 | 530 | -428.87 (-428) |  | 18A.1, payment 300, reporting |
| 117 | 2021 | 249.13 (250) | 0 | 0 → 249.13 (250) | 0 → 249.13 (250) | 249.13 → 0 | 4.04 → 0 | separate, 18B |
| 118 | 2018 | 385.98 (386) | 0 → 24.84 (24.50) | 0 | 38.74 → 24.84 (24.50) | 347.24 → 361.15 (361.50) | 10 → 7.86 | 18A/21A |
| 119 | 2018 | 0 | 0 → 99.07 (99.12) | 0 | 99.07 (99.12) | -99.07 (-99.12) |  | exempt, 18A/21A, reporting |
| 120 | 2019 | 385.98 (386) | 0 → 35.96 (36) | 0 | 35.96 (36) | 350.03 (350) |  | 18A/21A, reporting |
| 121 | 2019 | 0 | 0 → 99.07 (99.12) | 0 | 99.07 (99.12) | -99.07 (-99.12) |  | exempt, 18A/21A, reporting |
| 122 | 2020 | 0 | 0 → 242.10 | 0 | 242.10 | -242.10 |  | exempt, 18A/21A, reporting |
| 123 | 2021 | 0 | 0 → 550.80 (552.60) | 0 | 550.80 (552.60) | -1050.80 (-1052.60) |  | exempt, 18A/21A, payment 500, reporting |
| 124 | 2020 | 0 | 0 → 1147.50 (1151.55) | 0 | 1147.50 (1151.55) | -1147.50 (-1151.55) |  | exempt, 18A/21A, reporting |
| 125 | 2021 | 0 | 0 → 1147.50 (1151.55) | 0 | 1147.50 (1151.55) | -1647.50 (-1651.55) |  | exempt, 18A/21A, payment 500, reporting |
| 131 | 2018 | 104.25 → 0 | 0 → 145.32 | 0 | 249.57 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 134 | 2019 | 104.25 → 0 | 0 → 148.12 | 0 | 148.12 | -43.87 → -148.12 | 4.75 → 0 | exempt, 18A/21A |
| 141 | 2018 | 104.25 → 0 | 0 → 145.32 | 0 | 249.57 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 142 | 2019 | 104.25 → 0 | 0 → 148.12 | 0 | 148.12 | -43.87 → -148.12 | 4.75 → 0 | exempt, 18A/21A |

## fed-eitc-childless-age-md-earnings

[Input](../tests/cases/fed-eitc-childless-age-md-earnings.csv) · [Snapshot](../tests/expected/fed-eitc-childless-age-md-earnings.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 3 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, adult dependent, reporting |
| 6 | 2024 | 353.20 → 0 | 0 | 0 | 0 | 353.20 → 0 | 4.75 → 0 | exempt, income limit |
| 7 | 2018 | 0 | 0 → 42.84 (43.40) | 0 | 42.84 (43.40) | -42.84 (-43.40) |  | exempt, 18A/21A, reporting |
| 8 | 2024 | 0 | 573.75 (576) | 0 | 0 → 573.75 (576) | -573.75 (-576) |  | exempt, 18A.1, adult dependent, reporting |
| 9 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, adult dependent, reporting |
| 10 | 2018 | 0 | 0 → 0.02 (0.56) | 0 | 0.02 (0.56) | -0.02 (-0.56) |  | exempt, 18A/21A, reporting |
| 11 | 2018 | 413.90 (414) | 0 → 0.20 (0.50) | 0 | 0.32 → 0.20 (0.50) | 413.59 → 413.70 (413.50) | 10.72 → 8.57 | 18A/21A |
| 12 | 2024 | 353.15 → 0 | 0.11 (2) | 0 | 0 → 0.11 (2) | 353.04 → -0.11 (-2) | 12.40 → 7.65 | exempt, 18A.1, adult dependent |
| 13 | 2024 | 305.70 → 0 | 0 | 0 | 0 | 305.70 → 0 | 4.75 → 0 | exempt, income limit |
| 14 | 2024 | 353.20 → 0 | 0 | 0 | 0 | 353.20 → 0 | 4.75 → 0 | exempt, income limit |
| 15 | 2024 | 231.31 → 0 | 196.33 (196) | 0 | 0 → 196.33 (196) | 34.98 → -196.33 (-196) | 12.40 → 7.65 | exempt, 18A.1, exclude alimony, adult dependent |
| 16 | 2024 | 231.31 → 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | 76.40 → -154.91 (-155) | -2.90 → -7.65 | exempt, 18A.1, exclude alimony, adult dependent |
| 17 | 2024 | 0 | 71.10 (71) | 0 | 0 → 71.10 (71) | -71.10 (-71) |  | exempt, 18A.1, exclude alimony, adult dependent, SE income or loss, reporting |
| 19 | 2024 | 472.85 → 0 | 0.05 (0) | 472.80 → 0 | 0 → 0.05 (0) | 0 → -0.05 (0) | 0 → 3.44 | exempt, 18A/21A, adult dependent |
| 20 | 2024 | 472.90 → 0 | 0 | 472.90 → 0 | 0 | 0 |  | exempt, income limit |
| 22 | 2021 | 0 | 0 → 306 (310) | 0 | 306 (310) | -606 (-610) |  | exempt, 18A.1, payment 300, reporting |
| 24 | 2020 | 0 | 0 → 154.91 (155) | 0 | 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, adult dependent, reporting |
| 25 | 2019 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, exclude alimony, reporting |
| 26 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, reporting |
| 27 | 2018 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, exclude alimony, reporting |
| 28 | 2024 | 0 | 632 | 0 | 0 → 632 | -632 |  | exempt, 18A.1, adult dependent, reporting |
| 29 | 2021 | 330.35 → 0 | 0 → 675.90 | 0 | 675.90 | -845.55 → -1175.90 | 11.63 → 6.89 | exempt, 18A/21A, payment 500 |
| 30 | 2021 | 330.35 → 0 | 0 → 675.90 | 0 | 675.90 | -845.55 → -1175.90 | 11.63 → 6.89 | exempt, 18A/21A, payment 500 |
| 31 | 2021 | 446.25 → 0 | 0 → 507.91 (506.25) | 0 | 507.91 (506.25) | -561.66 → -1007.91 (-1006.25) | 11.63 → 6.88 | exempt, 18A/21A, payment 500 |
| 32 | 2021 | 446.25 → 0 | 0 → 507.91 (506.25) | 0 | 507.91 (506.25) | -561.66 → -1007.91 (-1006.25) | 11.63 → 6.88 | exempt, 18A/21A, payment 500 |

## payments-2020-returns

[Input](../tests/cases/payments-2020-returns.csv) · [Snapshot](../tests/expected/payments-2020-returns.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 201 | 2019 | 199.25 → 0 | 0 → 119.20 (118.72) | 0 | 199.25 → 119.20 (118.72) | 0 → -119.20 (-118.72) | 0 → 2.14 | exempt, 18A/21A |
| 202 | 2020 | 196.88 → 0 | 0 → 445.43 (443) | 0 | 445.43 (443) | -248.56 → -445.43 (-443) | 12.40 → 7.65 | exempt, 18A.1 |
| 203 | 2021 | 196.88 → 0 | 0 → 530 | 0 | 530 | -633.12 → -830 | 4.75 → 0 | exempt, 18A.1, payment 300 |
| 204 | 2021 | 348.88 → 0 | 0 → 2691 | 0 | 2691 | -2842.12 → -3191 | 4.04 → 0 | exempt, 18A/21A, payment 500 |
| 205 | 2021 | 446.25 (447) | 0 → 1593.58 (1591.65) | 0 | 1593.58 (1591.65) | -1647.33 (-1644.65) |  | 18A/21A, payment 500, reporting |
| 211 | 2019 | 199.25 → 0 | 0 → 119.20 (118.72) | 0 | 199.25 → 119.20 (118.72) | -300 → -419.20 (-418.72) | 0 → 2.14 | exempt, 18A/21A, payment 300 |
| 212 | 2021 | 196.88 → 0 | 0 → 530 | 0 | 530 | -333.12 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 213 | 2019 | 448.63 (450) | 0 → 943.88 (942.76) | 0 | 943.88 (942.76) | -995.25 (-992.76) |  | 18A/21A, payment 500, reporting |
| 214 | 2020 | 196.88 → 0 | 0 → 445.43 (443) | 0 | 445.43 (443) | -248.56 → -445.43 (-443) | 12.40 → 7.65 | exempt, 18A.1 |
| 215 | 2019 | 348.88 (350) | 0 → 1621.23 (1619.80) | 0 | 1621.23 (1619.80) | -1772.35 (-1769.80) |  | 18A/21A, payment 500, reporting |
| 912 | 2019 | 199.25 → 0 | 0 → 119.20 (118.72) | 0 | 199.25 → 119.20 (118.72) | -300 → -419.20 (-418.72) | 0 → 2.14 | exempt, 18A/21A, payment 300 |
| 913 | 2021 | 196.88 → 0 | 0 → 530 | 0 | 530 | -633.12 → -830 | 4.75 → 0 | exempt, 18A.1, payment 300 |
| 914 | 2021 | 149.38 → 0 | 0 → 530 | 0 | 530 | -380.62 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 915 | 2021 | 538.88 (540) | 0 → 524.33 (521) | 0 | 524.33 (521) | 14.55 (19) |  | 18A.1, reporting |
| 918 | 2021 | 196.88 → 0 | 0 | 0 | 0 | 196.88 → 0 | 4.75 → 0 | exempt, separate |
| 977 | 2021 | 360.75 (362) | 0 → 530 | 0 | 530 | -169.25 (-168) |  | 18A.1, reporting |
| 1003 | 2019 | 280 → 0 | 0 → 76.36 (75.88) | 0 | 136.36 → 76.36 (75.88) | -156.36 → -376.36 (-375.88) | 7.86 → 2.14 | exempt, 18A/21A, payment 300 |
| 1005 | 2020 | 196.88 → 0 | 0 → 445.43 (443) | 500 → 0 | 445.43 (443) | -248.56 → -445.43 (-443) | 12.40 → 7.65 | exempt, 18A.1 |
| 1035 | 2019 | 344.60 (345) | 0 → 75.16 (74.50) | 0 | 75.16 (74.50) | -30.56 (-29.50) |  | 18A/21A, payment 300, reporting |
| 1097 | 2019 | 344.60 (345) | 0 → 75.16 (74.50) | 0 | 75.16 (74.50) | -30.56 (-29.50) |  | 18A/21A, payment 300, reporting |
| 1304 | 2021 | 196.88 → 0 | 0 → 530 | 0 | 530 | -333.12 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 1305 | 2019 | 199.25 → 0 | 0 → 119.20 (118.72) | 0 | 199.25 → 119.20 (118.72) | 0 → -119.20 (-118.72) | 0 → 2.14 | exempt, 18A/21A |
| 1306 | 2019 | 448.63 (450) | 0 → 943.88 (942.76) | 0 | 943.88 (942.76) | -495.25 (-492.76) |  | 18A/21A, reporting |
| 1314 | 2019 | 280 → 0 | 0 → 76.36 (75.88) | 0 | 136.36 → 76.36 (75.88) | 143.64 → -76.36 (-75.88) | 7.86 → 2.14 | exempt, 18A/21A |
| 1409 | 2019 | 11 → 0 | 0 → 148.12 | 0 | 148.12 | -637.12 → -648.12 | 2 → 0 | exempt, 18A/21A, payment 500 |
| 1410 | 2021 | 10 → 0 | 0 → 675.90 | 0 | 675.90 | -1165.90 → -1175.90 | 2 → 0 | exempt, 18A/21A, payment 500 |
| 1411 | 2020 | 10 → 0 | 0 → 242.10 | 0 | 242.10 | -232.10 → -242.10 | 2 → 0 | exempt, 18A/21A |
| 1413 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -648.12 |  | exempt, 18A/21A, payment 500, reporting |
| 1414 | 2020 | 149.38 → 0 | 0 | 500 → 0 | 0 | 149.38 → 0 | 4.75 → 0 | exempt, age |

## payments-2020-returns-limits

[Input](../tests/cases/payments-2020-returns-limits.csv) · [Snapshot](../tests/expected/payments-2020-returns-limits.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 1701 | 2021 | 1372.17 (1371) | 0 → 85.32 (86.50) | 0 | 85.32 (86.50) | 786.85 (784.50) |  | 18A/21A, payment 500, reporting |
| 1702 | 2021 | 1372.22 (1371) | 0 → 85.24 (86.50) | 0 | 85.24 (86.50) | 1286.98 (1284.50) |  | 18A/21A, reporting |
| 1703 | 2021 | 1495.19 (1495) | 0 → 98.10 (98.50) | 0 | 98.10 (98.50) | 897.09 (896.50) |  | 18A/21A, payment 500, reporting |
| 1704 | 2021 | 1495.24 (1495) | 0 → 98.02 (98.50) | 0 | 98.02 (98.50) | 1397.22 (1396.50) |  | 18A/21A, reporting |
| 1713 | 2021 | 1372.17 (1371) | 0 → 85.32 (86.50) | 0 | 85.32 (86.50) | 786.85 (784.50) |  | 18A/21A, payment 500, reporting |
| 1714 | 2021 | 1372.22 (1371) | 0 → 85.24 (86.50) | 0 | 85.24 (86.50) | 1286.98 (1284.50) |  | 18A/21A, reporting |
| 1717 | 2021 | 1324.67 (1324) | 0 → 85.32 (86.50) | 0 | 85.32 (86.50) | 739.35 (737.50) |  | 18A/21A, payment 500, reporting |
| 1718 | 2021 | 1324.72 (1324) | 0 → 85.24 (86.50) | 0 | 85.24 (86.50) | 1239.48 (1237.50) |  | 18A/21A, reporting |
| 1723 | 2021 | 0 | 0 | 0 | 0 | 0 | -15.30 → 0 | exempt, earnings below $1 |
| 1724 | 2021 | 0 | 0 → 0.15 (4) | 0 | 0.15 (4) | -300.15 (-304) |  | exempt, 18A.1, payment 300, reporting |
| 1741 | 2021 | 0 | 0 → 530 | 0 | 675.90 → 530 | -675.90 → -530 |  | exempt, 18A.1, adult dependent |
| 1742 | 2021 | 0 | 0 → 530 | 0 | 675.90 → 530 | -1175.90 → -1030 |  | exempt, 18A.1, adult dependent, payment 500 |
| 1743 | 2021 | 10 → 0 | 0 → 530 | 0 | 675.90 → 530 | -1165.90 → -1030 | 2 → 0 | exempt, 18A.1, adult dependent, payment 500 |
| 1761 | 2021 | 424.10 (424) | 0 → 530 | 0 | 530 | -405.90 (-406) |  | 18A.1, payment 300, reporting |
| 1762 | 2021 | 424.14 (424) | 0 → 530 | 0 | 530 | -105.86 (-106) |  | 18A.1, reporting |
| 1763 | 2021 | 506.27 → 0 | 0 → 413.65 (413.55) | 0 | 459.61 → 413.65 (413.55) | -453.34 → -913.65 (-913.55) | 11.69 → 6.88 | exempt, 18A/21A, payment 500 |
| 1764 | 2021 | 506.31 → 0 | 0 → 413.58 (413.55) | 0 | 459.53 → 413.58 (413.55) | 46.78 → -413.58 (-413.55) | 11.69 → 6.88 | exempt, 18A/21A |
| 1765 | 2021 | 1486.60 (1488) | 0 → 127.74 (125.50) | 0 | 127.74 (125.50) | 1358.86 (1362.50) |  | 18A/21A, reporting |
| 1766 | 2021 | 1486.64 (1488) | 0 → 127.63 (125.50) | 0 | 127.63 (125.50) | 1359.01 (1362.50) |  | 18A/21A, reporting |
| 1767 | 2021 | 1609.62 (1609) | 0 → 144.58 (146.50) | 0 | 144.58 (146.50) | 965.04 (962.50) |  | 18A/21A, payment 500, reporting |
| 1768 | 2021 | 1609.67 (1609) | 0 → 144.48 (146.50) | 0 | 144.48 (146.50) | 1465.19 (1462.50) |  | 18A/21A, reporting |
| 1769 | 2021 | 1498.90 (1500) | 0 → 137.50 (136) | 0 | 137.50 (136) | 861.39 (864) |  | 18A/21A, payment 500, reporting |
| 1770 | 2021 | 1498.95 (1500) | 0 → 137.40 (136) | 0 | 137.40 (136) | 1361.55 (1364) |  | 18A/21A, reporting |
| 1771 | 2021 | 1621.92 (1623) | 0 → 154.35 (151.50) | 0 | 154.35 (151.50) | 1467.57 (1471.50) |  | 18A/21A, reporting |
| 1772 | 2021 | 1621.97 (1623) | 0 → 154.25 (151.50) | 0 | 154.25 (151.50) | 1467.72 (1471.50) |  | 18A/21A, reporting |

## payments-2020-returns-eic

[Input](../tests/cases/payments-2020-returns-eic.csv) · [Snapshot](../tests/expected/payments-2020-returns-eic.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 1801 | 2021 | 1486.45 (1485) | 0 → 128.05 (130.50) | 0 | 128.05 (130.50) | 858.40 (854.50) |  | 18A/21A, payment 500, reporting |
| 1802 | 2021 | 1486.50 (1488) | 0 → 127.95 (125.50) | 0 | 127.95 (125.50) | 1358.55 (1362.50) |  | 18A/21A, reporting |
| 1803 | 2021 | 1621.83 (1621) | 0 → 154.56 (157) | 0 | 154.56 (157) | 967.27 (964) |  | 18A/21A, payment 500, reporting |
| 1804 | 2021 | 1621.88 (1623) | 0 → 154.46 (151.50) | 0 | 154.46 (151.50) | 1467.42 (1471.50) |  | 18A/21A, reporting |
| 1833 | 2021 | 196.88 → 0 | 0 | 0 | 530 → 0 | -333.12 → 0 | 4.75 → 0 | exempt, earnings below $1 |
| 1834 | 2021 | 196.88 → 0 | 0 → 0.15 (4) | 0 | 530 → 0.15 (4) | -633.12 → -300.15 (-304) | 4.75 → -15.30 | exempt, 18A.1, exclude alimony, payment 300 |
| 1838 | 2021 | 424.10 (424) | 0 | 0 | 530 → 0 | -105.90 → 424.10 (424) |  | earnings below $1 |
| 1839 | 2021 | 424.10 (424) | 0 → 0.15 (4) | 0 | 530 → 0.15 (4) | -405.90 → 123.95 (120) | 4.04 → -11.26 | 18A.1, exclude alimony, payment 300 |

## md-worksheets

[Input](../tests/cases/md-worksheets.csv) · [Snapshot](../tests/expected/md-worksheets.csv)

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 1 | 2018 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1 |
| 2 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1 |
| 3 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, adult dependent, reporting |
| 4 | 2018 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1 |
| 5 | 2018 | 413.95 (414) | 0 | 0 | 0 | 413.95 (414) |  | income limit |
| 6 | 2024 | 353.20 → 0 | 0 | 0 | 0 | 353.20 → 0 | 4.75 → 0 | exempt, income limit |
| 7 | 2018 | 0 | 0 → 42.84 (43.40) | 0 | 42.84 (43.40) | -42.84 (-43.40) |  | exempt, 18A/21A, reporting |
| 8 | 2024 | 0 | 573.75 (576) | 0 | 0 → 573.75 (576) | -573.75 (-576) |  | exempt, 18A.1, adult dependent, reporting |
| 9 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, adult dependent, reporting |
| 10 | 2018 | 0 | 0 → 0.02 (0.56) | 0 | 0.02 (0.56) | -0.02 (-0.56) |  | exempt, 18A/21A, reporting |
| 11 | 2018 | 413.90 (414) | 0 → 0.20 (0.50) | 0 | 0.32 → 0.20 (0.50) | 413.59 → 413.70 (413.50) | 10.72 → 8.57 | 18A/21A |
| 12 | 2024 | 353.15 → 0 | 0.11 (2) | 0 | 0 → 0.11 (2) | 353.04 → -0.11 (-2) | 12.40 → 7.65 | exempt, 18A.1, adult dependent |
| 13 | 2024 | 305.70 → 0 | 0 | 0 | 0 | 305.70 → 0 | 4.75 → 0 | exempt, income limit |
| 14 | 2024 | 353.20 → 0 | 0 | 0 | 0 | 353.20 → 0 | 4.75 → 0 | exempt, income limit |
| 15 | 2024 | 231.31 → 0 | 196.33 (196) | 0 | 0 → 196.33 (196) | 34.98 → -196.33 (-196) | 12.40 → 7.65 | exempt, 18A.1, exclude alimony, adult dependent |
| 16 | 2024 | 231.31 → 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | 76.40 → -154.91 (-155) | -2.90 → -7.65 | exempt, 18A.1, exclude alimony, adult dependent |
| 17 | 2024 | 0 | 71.10 (71) | 0 | 0 → 71.10 (71) | -71.10 (-71) |  | exempt, 18A.1, exclude alimony, adult dependent, SE income or loss, reporting |
| 18 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1, SE income or loss |
| 19 | 2024 | 472.85 → 0 | 0.05 (0) | 472.80 → 0 | 0 → 0.05 (0) | 0 → -0.05 (0) | 0 → 3.44 | exempt, 18A/21A, adult dependent |
| 20 | 2024 | 472.90 → 0 | 0 | 472.90 → 0 | 0 | 0 |  | exempt, income limit |
| 21 | 2021 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1 |
| 22 | 2021 | 0 | 0 → 306 (310) | 0 | 306 (310) | -606 (-610) |  | exempt, 18A.1, payment 300, reporting |
| 23 | 2019 | 0 | 0 | 0 | 0 | 0 |  | exempt, earnings below $1 |
| 24 | 2020 | 0 | 0 → 154.91 (155) | 0 | 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, adult dependent, reporting |
| 25 | 2019 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, exclude alimony, reporting |
| 26 | 2024 | 0 | 154.91 (155) | 0 | 0 → 154.91 (155) | -154.91 (-155) |  | exempt, 18A.1, exclude alimony, reporting |
| 27 | 2018 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, exclude alimony, reporting |
| 28 | 2024 | 0 | 632 | 0 | 0 → 632 | -632 |  | exempt, 18A.1, adult dependent, reporting |
| 29 | 2021 | 330.35 → 0 | 0 → 675.90 | 0 | 675.90 | -845.55 → -1175.90 | 11.63 → 6.89 | exempt, 18A/21A, payment 500 |
| 30 | 2021 | 330.35 → 0 | 0 → 675.90 | 0 | 675.90 | -845.55 → -1175.90 | 11.63 → 6.89 | exempt, 18A/21A, payment 500 |
| 31 | 2021 | 446.25 → 0 | 0 → 507.91 (506.25) | 0 | 507.91 (506.25) | -561.66 → -1007.91 (-1006.25) | 11.63 → 6.88 | exempt, 18A/21A, payment 500 |
| 32 | 2021 | 446.25 → 0 | 0 → 507.91 (506.25) | 0 | 507.91 (506.25) | -561.66 → -1007.91 (-1006.25) | 11.63 → 6.88 | exempt, 18A/21A, payment 500 |
| 83 | 2017 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 84 | 2018 | 0 | 0 → 145.32 | 0 | 145.32 | -145.32 |  | exempt, 18A/21A, adult dependent, reporting |
| 85 | 2018 | 0 | 0 → 145.32 | 0 | 145.32 | -145.32 |  | exempt, 18A/21A, adult dependent, reporting |
| 86 | 2018 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 87 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -148.12 |  | exempt, 18A/21A, adult dependent, reporting |
| 88 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -148.12 |  | exempt, 18A/21A, adult dependent, reporting |
| 89 | 2019 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 90 | 2020 | 0 | 0 → 530 | 0 | 530 | -530 |  | exempt, 18A.1, adult dependent, reporting |
| 91 | 2020 | 0 | 0 → 530 | 0 | 242.10 → 530 | -242.10 → -530 |  | exempt, 18A.1, adult dependent |
| 92 | 2020 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 93 | 2021 | 0 | 0 → 530 | 0 | 530 | -1030 |  | exempt, 18A.1, adult dependent, payment 500, reporting |
| 94 | 2021 | 0 | 0 → 530 | 0 | 516.38 → 530 | -516.38 → -530 | -6.89 → 0 | exempt, 18A.1, adult dependent |
| 95 | 2022 | 0 | 530 | 0 | 0 → 530 | -530 |  | exempt, 18A.1, adult dependent, reporting |
| 96 | 2024 | 0 | 573.75 (576) | 0 | 0 → 573.75 (576) | -573.75 (-576) |  | exempt, 18A.1, adult dependent, reporting |
| 97 | 2024 | 0 | 0 → 573.75 (576) | 0 | 0 → 573.75 (576) | 0 → -573.75 (-576) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 98 | 2024 | 0 | 0 → 573.75 (576) | 0 | 0 → 573.75 (576) | 0 → -573.75 (-576) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 99 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 100 | 2024 | 0 | 258.19 (259.20) | 0 | 0 → 258.19 (259.20) | -258.19 (-259.20) |  | exempt, 18A/21A, adult dependent, reporting |
| 101 | 2024 | 0 | 258.19 (259.20) | 0 | 0 → 258.19 (259.20) | -258.19 (-259.20) |  | exempt, 18A/21A, adult dependent, reporting |
| 102 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 103 | 2024 | 116.13 → 0 | 224.16 (223.20) | 0 | 0 → 224.16 (223.20) | -108.03 → -224.16 (-223.20) | 8.19 → 3.44 | exempt, 18A/21A, adult dependent |
| 104 | 2024 | 116.13 → 0 | 224.16 (223.20) | 0 | 0 → 224.16 (223.20) | -108.03 → -224.16 (-223.20) | 8.19 → 3.44 | exempt, 18A/21A, adult dependent |
| 111 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 112 | 2024 | 0 | 612 (614) | 0 | 0 → 612 (614) | -612 (-614) |  | exempt, 18A.1, adult dependent, reporting |
| 113 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 114 | 2024 | 0 | 0 → 612 (614) | 0 | 0 → 612 (614) | 0 → -612 (-614) | 0 → -7.65 | exempt, 18A.1, adult dependent |
| 115 | 2021 | 401.13 (402) | 0 | 0 | 0 | 401.13 (402) |  | separate |
| 116 | 2021 | 401.13 (402) | 0 → 530 | 0 | 530 | -428.87 (-428) |  | 18A.1, payment 300, reporting |
| 117 | 2021 | 249.13 (250) | 0 | 0 → 249.13 (250) | 0 → 249.13 (250) | 249.13 → 0 | 4.04 → 0 | separate, 18B |
| 118 | 2018 | 385.98 (386) | 0 → 24.84 (24.50) | 0 | 38.74 → 24.84 (24.50) | 347.24 → 361.15 (361.50) | 10 → 7.86 | 18A/21A |
| 119 | 2018 | 0 | 0 → 99.07 (99.12) | 0 | 99.07 (99.12) | -99.07 (-99.12) |  | exempt, 18A/21A, reporting |
| 120 | 2019 | 385.98 (386) | 0 → 35.96 (36) | 0 | 35.96 (36) | 350.03 (350) |  | 18A/21A, reporting |
| 121 | 2019 | 0 | 0 → 99.07 (99.12) | 0 | 99.07 (99.12) | -99.07 (-99.12) |  | exempt, 18A/21A, reporting |
| 122 | 2020 | 0 | 0 → 242.10 | 0 | 242.10 | -242.10 |  | exempt, 18A/21A, reporting |
| 123 | 2021 | 0 | 0 → 550.80 (552.60) | 0 | 550.80 (552.60) | -1050.80 (-1052.60) |  | exempt, 18A/21A, payment 500, reporting |
| 124 | 2020 | 0 | 0 → 1147.50 (1151.55) | 0 | 1147.50 (1151.55) | -1147.50 (-1151.55) |  | exempt, 18A/21A, reporting |
| 125 | 2021 | 0 | 0 → 1147.50 (1151.55) | 0 | 1147.50 (1151.55) | -1647.50 (-1651.55) |  | exempt, 18A/21A, payment 500, reporting |
| 131 | 2018 | 104.25 → 0 | 0 → 145.32 | 0 | 249.57 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 132 | 2018 | 279.96 → 0 | 0 → 70.16 (70.56) | 0 | 195.44 → 70.16 (70.56) | 84.52 → -70.16 (-70.56) | 10 → 2.14 | exempt, 18A/21A |
| 133 | 2018 | 280 (281) | 0 → 125.24 (124) | 0 → 154.76 (157) | 195.38 → 280 (281) | 84.62 → 0 | 10 → 0 | 18A/21A, 18B |
| 134 | 2019 | 104.25 → 0 | 0 → 148.12 | 0 | 148.12 | -43.87 → -148.12 | 4.75 → 0 | exempt, 18A/21A |
| 135 | 2019 | 288.03 → 0 | 0 → 72.10 (72.80) | 0 | 128.75 → 72.10 (72.80) | 159.28 → -72.10 (-72.80) | 7.86 → 2.14 | exempt, 18A/21A |
| 136 | 2019 | 288.08 (288) | 0 → 128.71 (128) | 0 → 159.36 (160) | 128.71 → 288.08 (288) | 159.36 → 0 | 7.86 → 0 | 18A/21A, 18B |
| 137 | 2020 | 119.69 → 0 | 0 → 206.37 (206) | 0 | 103.19 → 206.37 (206) | 16.50 → -206.37 (-206) | 8.58 → 7.65 | exempt, 18A.1, adult dependent |
| 138 | 2020 | 309.27 (310) | 0 → 236.97 (237) | 636.25 → 72.30 (73) | 236.97 → 309.27 (310) | 72.30 → 0 | 11.69 → 0 | 18A.1, 18B |
| 139 | 2019 | 289.08 (288) | 0 → 127.76 (128) | 0 → 161.33 (160) | 127.76 → 289.08 (288) | 161.33 → 0 | 7.86 → 0 | 18A/21A, 18B |
| 140 | 2019 | 300.19 (300) | 0 → 117.24 (116.50) | 0 | 117.24 (116.50) | 182.95 (183.50) |  | 18A/21A, reporting |
| 141 | 2018 | 104.25 → 0 | 0 → 145.32 | 0 | 249.57 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 142 | 2019 | 104.25 → 0 | 0 → 148.12 | 0 | 148.12 | -43.87 → -148.12 | 4.75 → 0 | exempt, 18A/21A |
| 201 | 2019 | 351.25 → 0 | 0 → 987.28 | 0 | 987.28 | -636.03 → -987.28 | 4.75 → 0 | exempt, 18A/21A, exclude benefits |
| 202 | 2019 | 51 | 0 | 0 | 0 | 51 | 4 → -1 | earnings below $1, gross gains |
| 203 | 2019 | 295 | 0 | 0 | 0 | 295 | 4.04 → -0.96 | earnings below $1 |
| 204 | 2019 | 280 (281) | 0 | 0 → 280 (281) | 0 → 280 (281) | 280 → 0 | 4.04 → 0 | investment limit, 18B, SE loss reduces earnings to $8,000 |
| 205 | 2023 | 415.15 (414) | 0 | 0 | 0 | 415.15 (414) |  | income limit, SE income or loss |
| 206 | 2019 | 104.25 → 0 | 0 | 0 | 0 | 104.25 → 0 | 4.75 → 0 | exempt, separate |
| 207 | 2020 | 161.25 → 0 | 0 | 0 | 0 | 161.25 → 0 | 4.75 → 0 | exempt, age |
| 208 | 2020 | 303.75 → 0 | 0 | 0 | 0 | 303.75 → 0 | 4.75 → 0 | exempt, investment limit |
| 209 | 2019 | 320.38 (322) | 0 | 0 | 0 | 320.38 (322) |  | earnings below $1 |
| 210 | 2019 | 295 | 0 | 0 → 100 | 0 → 100 | 295 → 195 | 4.04 → -0.96 | investment limit, 18B |
| 211 | 2019 | 195.69 → 0 | 0 | 0 | 0 | 195.69 → 0 | 4.75 → 0 | exempt, dependent |
| 212 | 2019 | 51 → 0 | 0 | 0 | 0 | 51 → 0 | 4 → 0 | exempt, separate |
| 213 | 2017 | 239.63 (241) | 0 | 0 → 100 | 0 → 100 | 239.63 → 139.63 (141) | 4.04 → -0.96 | investment limit, 18B |
| 214 | 2023 | 360.75 (362) | 0 | 0 → 100 | 0 → 100 | 360.75 → 260.75 (262) | 4.04 → -0.96 | investment limit, 18B |
| 215 | 2023 | 360.75 (362) | 278.70 (277) | 82.05 (85) | 0 → 360.75 (362) | 0 |  | 18A.1, 18B, reporting |
| 216 | 2024 | 50 → 0 | 612 → 0 | 0 | 0 | -562 → 0 | -3.65 → 0 | exempt, age |
| 217 | 2024 | 117.31 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 117.31 → -154.91 (-155) | 4.75 → -7.65 | exempt, 18A.1, adult dependent |
| 218 | 2024 | 117.31 → 0 | 0 | 0 | 0 | 117.31 → 0 | 4.75 → 0 | exempt, investment limit |
| 219 | 2020 | 247.83 → 0 | 0 | 0 | 0 | 247.83 → 0 | 4.75 → 0 | exempt, income limit |
| 220 | 2024 | 353.22 → 0 | 0 | 0 | 0 | 353.22 → 0 | 4.75 → 0 | exempt, income limit |
| 221 | 2024 | 550.32 (550) | 0.03 → 0 | 0 | 0 | 550.29 → 550.32 (550) | 12.40 → 4.75 | income limit |
| 222 | 2021 | 52 → 0 | 0 | 0 | 0 | 52 → 0 | 4 → 0 | exempt, separate |
| 223 | 2021 | 304.23 (305) | 0 | 0 → 304.23 (305) | 0 → 304.23 (305) | 304.23 → 0 | 4.04 → 0 | separate, 18B |
| 224 | 2021 | 363.13 (364) | 0 | 0 | 0 | 363.13 (364) |  | separate |
| 225 | 2019 | 51 | 0 | 0 | 0 | 51 | 4 → -1 | earnings below $1, gross gains |
| 226 | 2019 | 51 | 0 | 0 | 0 | 51 | 4 → -1 | earnings below $1 |
| 227 | 2019 | 51 | 0 | 0 | 0 | 51 |  | loss still exceeds wages after probe |
| 228 | 2020 | 432 → 0 | 0 | 0 | 0 | 432 → 0 | 4.04 → 0 | exempt, dependent, unemployment |
| 229 | 2021 | 432 → 0 | 0 | 0 | 0 | 432 → 0 | 4.04 → 0 | exempt, dependent, unemployment |
| 230 | 2021 | 280 (281) | 0 → 530 | 0 | 530 | -550 (-549) |  | 18A.1, unemployment, payment 300, reporting |
| 231 | 2024 | 345.61 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 345.61 → -154.91 (-155) | 4.04 → -7.65 | exempt, 18A.1 |
| 232 | 2024 | 345.61 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 345.61 → -154.91 (-155) | 4.04 → -7.65 | exempt, 18A.1 |
| 233 | 2024 | 345.61 → 0 | 0 | 0 | 0 | 345.61 → 0 | 4.04 → 0 | exempt, investment limit |
| 234 | 2024 | 0 | 1147.50 (1151.55) | 0 | 500 → 1647.50 (1651.55) | -1647.50 (-1651.55) |  | exempt, 18A/21A, CTC, reporting |
| 235 | 2024 | 401.13 (402) | 0 | 0 → 100 | 0 → 100 | 401.13 → 301.13 (302) | 4.04 → -0.96 | investment limit, 18B |
| 236 | 2022 | 472.38 (474) | 0 | 0 | 0 | 472.38 (474) |  | dependent |
| 237 | 2024 | 394 (395) | 0 | 0 → 394 (395) | 0 → 394 (395) | 394 → 0 | 4.75 → 0 | separate, 18B |
| 238 | 2019 | 294.48 (295) | 0 | 0 → 92.94 | 0 → 92.94 | 294.48 → 201.55 (202.06) | 4.04 → -0.96 | investment limit, 18B, deduct half of SE tax |
| 239 | 2023 | 367.16 (367) | 0 | 0 → 92.94 | 0 → 92.94 | 367.16 → 274.22 (274.06) | 4.04 → -0.96 | investment limit, 18B, deduct half of SE tax |
| 240 | 2024 | 356.47 (357) | 0 | 0 → 69.70 | 0 → 69.70 | 356.47 → 286.77 (287.30) | 4.04 → -0.96 | investment limit, 18B, net profits and losses, deduct half of SE tax |
| 241 | 2025 | 47 → 0 | 1947.60 | 0 | 500 → 2447.60 | -2400.60 → -2447.60 | 8 → 5 | exempt, 18A/21A, CTC |
| 242 | 2021 | 208.75 → 0 | 0 → 1628.10 | 0 | 1628.10 | -1919.35 → -2128.10 | 4.75 → 0 | exempt, 18A/21A, payment 500 |
| 243 | 2020 | 0 | 0 → 242.10 | 0 | 242.10 | -242.10 |  | exempt, 18A/21A, reporting |
| 244 | 2022 | 0 | 252 | 0 | 0 → 252 | -252 |  | exempt, 18A/21A, reporting |
| 245 | 2023 | 0 | 270 | 0 | 0 → 270 | -270 |  | exempt, 18A/21A, reporting |
| 246 | 2024 | 0 | 275.40 (276.30) | 0 | 0 → 275.40 (276.30) | -275.40 (-276.30) |  | exempt, 18A/21A, reporting |
| 247 | 2025 | 0 | 275.40 (276.30) | 0 | 0 → 275.40 (276.30) | -275.40 (-276.30) |  | exempt, 18A/21A, reporting |
| 248 | 2024 | 0 | 306 → 153 (155) | 0 | 0 → 153 (155) | -306 → -153 (-155) |  | exempt, 18A.1, exclude alimony |
| 249 | 2024 | 0 | 306 → 0 | 0 | 500 | -806 → -500 | -15.30 → 0 | exempt, earnings below $1, CTC |
| 250 | 2019 | 0 | 0 | 0 | 42.84 → 0 | -42.84 → 0 | -2.14 → 0 | exempt, earnings below $1 |
| 251 | 2019 | 0 | 0 | 0 | 0.01 → 0 | -0.01 → 0 | -2.14 → 0 | exempt, earnings below $1 |
| 252 | 2020 | 0 | 0 | 0 | 153 → 0 | -153 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 253 | 2020 | 0 | 0 | 0 | 0.04 → 0 | -0.04 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 254 | 2021 | 0 | 0 | 0 | 306 → 0 | -306 → 0 | -15.30 → 0 | exempt, earnings below $1 |
| 255 | 2021 | 0 | 0 | 0 | 0.07 → 0 | -0.07 → 0 |  | exempt, earnings below $1 |
| 256 | 2022 | 0 | 153 → 0 | 0 | 0 | -153 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 257 | 2022 | 0 | 0.04 → 0 | 0 | 0 | -0.04 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 258 | 2023 | 0 | 153 → 0 | 0 | 0 | -153 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 259 | 2023 | 0 | 0.04 → 0 | 0 | 0 | -0.04 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 260 | 2024 | 0 | 153 → 0 | 0 | 0 | -153 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 261 | 2024 | 0 | 0.04 → 0 | 0 | 0 | -0.04 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 262 | 2025 | 0 | 153 → 0 | 0 | 0 | -153 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 263 | 2025 | 0 | 0.04 → 0 | 0 | 0 | -0.04 → 0 | -7.65 → 0 | exempt, earnings below $1 |
| 270 | 2022 | 58 → 0 | 530 → 0 | 0 | 0 | -472 → 0 | 4 → 0 | exempt, age |
| 271 | 2023 | 54 → 0 | 600 → 0 | 0 | 0 | -546 → 0 | 4 → 0 | exempt, age |
| 272 | 2024 | 50 → 0 | 612 → 0 | 0 | 0 | -562 → 0 | -3.65 → 0 | exempt, age |
| 273 | 2025 | 9 → 0 | 612 → 0 | 0 | 0 | -603 → 0 | -5.65 → 0 | exempt, age |
| 280 | 2022 | 99.50 → 0 | 530 | 0 | 0 → 530 | -430.50 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 281 | 2023 | 94.75 → 0 | 600 | 0 | 0 → 600 | -505.25 → -600 | 4.75 → 0 | exempt, 18A.1 |
| 282 | 2024 | 90 → 0 | 612 (614) | 0 | 0 → 612 (614) | -522 → -612 (-614) | -2.90 → -7.65 | exempt, 18A.1 |
| 283 | 2025 | 33.50 → 0 | 612 (614) | 0 | 0 → 612 (614) | -578.50 → -612 (-614) | -4.65 → -7.65 | exempt, 18A.1 |
| 290 | 2022 | 0 | 0 | 0 | 0 | 0 | 2 → 0 | exempt, separate |
| 291 | 2023 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 292 | 2024 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 293 | 2025 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 300 | 2023 | 267.56 (267) | 0 | 0 → 239.40 | 0 → 239.40 | 267.56 → 28.15 (27.60) | 4.75 → -0.25 | investment limit, gross gains, 18B, deduct half the spouse’s SE tax |
| 301 | 2024 | 191.84 (191) | 0 | 0 → 119.70 | 0 → 119.70 | 191.84 → 72.14 (71.30) | 4.75 → -0.25 | investment limit, gross gains, 18B, net both spouses’ SE income, deduct half of SE tax |
| 302 | 2021 | 113.75 → 0 | 0 → 1628.10 | 0 | 2154.35 → 1948.10 | -2540.60 → -2448.10 | 9.50 → 0 | exempt, 18A/21A, 21B, payment 500 |
| 303 | 2024 | 353.22 (352) | 0 | 0 → 353.22 (352) | 0 → 353.22 (352) | 353.22 → 0 | 4.75 → 0 | income limit, gross gains, 18B |
| 304 | 2019 | 258.63 (260) | 0 | 0 → 100 | 0 → 100 | 258.63 → 158.63 (160) | 4.75 → -0.25 | investment limit, gross gains, 18B |
| 305 | 2023 | 339.38 (341) | 0 | 0 → 100 | 0 → 100 | 339.38 → 239.38 (241) | 4.75 → -0.25 | investment limit, gross gains, 18B |
| 306 | 2021 | 208.75 (210) | 0 | 0 → 100 | 0 → 100 | 208.75 → 108.75 (110) | 4.75 → -0.25 | investment limit, gross gains, 18B |
| 307 | 2024 | 360.75 (362) | 0 | 0 → 100 | 0 → 100 | 360.75 → 260.75 (262) | 4.04 → -0.96 | investment limit, gross gains, 18B |
| 308 | 2021 | 249.13 (250) | 0 | 0 → 100 | 0 → 100 | 249.13 → 149.13 (150) | 4.04 → -0.96 | separate, 18B |
| 309 | 2021 | 0 | 0 | 0 | 0 | 0 |  | separate, unemployment |
| 310 | 2024 | 182.63 (184) | 274.74 (273) | 0 | 0 → 274.74 (273) | -92.12 (-89) |  | 18A.1, adult dependent, gross gains, reporting |
| 311 | 2020 | 1538.89 (1540) | 0 → 0.10 (0) | 0 | 0.10 (0) | 1538.79 (1540) |  | 18A/21A, reporting |
| 312 | 2020 | 1538.94 (1540) | 0 | 0 | 0 | 1538.94 (1540) |  | income limit |
| 313 | 2020 | 1538.99 (1540) | 0 | 0 | 0 | 1538.99 (1540) |  | income limit |
| 314 | 2022 | 1629.29 (1630) | 0.39 (0.50) | 0 | 0 → 0.39 (0.50) | 1628.89 (1629.50) |  | 18A/21A, reporting |
| 315 | 2022 | 1629.33 (1630) | 0.29 → 0 | 0 | 0 | 1629.05 → 1629.33 (1630) | 15.28 → 4.75 | income limit |
| 316 | 2022 | 1629.38 (1630) | 0.18 → 0 | 0 | 0 | 1629.20 → 1629.38 (1630) | 15.28 → 4.75 | income limit |
| 317 | 2024 | 397.05 (398) | 0 | 0 | 0 | 397.05 (398) |  | 18B, signed SE loss |
| 318 | 2024 | 397.09 (398) | 0 | 0 | 0 | 397.09 (398) | 4.04 → -0.96 | 18B, signed SE loss |
| 319 | 2024 | 397.13 (398) | 0 | 0 → 0.05 | 0 → 0.05 | 397.13 → 397.08 (397.95) | 4.04 → -0.96 | 18B, signed SE loss |
| 320 | 2024 | 398.27 (398) | 0 | 96.47 | 0 → 96.47 | 301.81 (301.53) |  | 18B, deduct half of SE tax |
| 321 | 2024 | 383.36 (383) | 0 | 383.36 (383) | 0 → 383.36 (383) | 0 | 999 → 0 | 18B, earnings below guideline |
| 322 | 2024 | 383.36 (383) | 0 | 0 → 383.36 (383) | 0 → 383.36 (383) | 383.36 → 0 | 4.04 → 999 | 18B, earnings at guideline |
| 323 | 2024 | 383.36 (383) | 0 | 0 | 0 | 383.36 (383) |  | 18B, earnings above guideline |
| 324 | 2024 | 403.55 (405) | 0 | 0 → 100 | 0 → 100 | 403.55 → 303.55 (305) | 4.04 → -0.96 | 18B, AGI below guideline |
| 325 | 2024 | 403.55 (405) | 0 | 0 → 100 | 0 → 100 | 403.55 → 303.55 (305) | 4.04 → 999 | 18B, AGI at guideline |
| 326 | 2024 | 403.55 (405) | 0 | 0 | 0 | 403.55 (405) |  | 18B, AGI above guideline |
| 327 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -148.12 |  | exempt, joint 28% EIC |
| 328 | 2020 | 101.88 → 0 | 0 → 530 | 0 | 530 | -428.12 → -530 | 4.75 → 0 | exempt, individual 18A.1 cap |
| 329 | 2021 | 0 | 0 → 550.80 (552.60) | 0 | 550.80 (552.60) | -550.80 (-552.60) |  | exempt, joint 45% EIC |
| 330 | 2023 | 192.12 → 0 | 1797.75 | 0 | 500 → 2297.75 | -2105.63 → -2297.75 | 999 → 0 | exempt, 21C below $15,000 |
| 331 | 2023 | 192.13 → 0 | 1797.75 | 0 | 0 → 2297.75 | -1605.62 → -2297.75 | 4.75 → 999 | exempt, 21C at $15,000 |
| 332 | 2023 | 192.13 → 0 | 1797.75 | 0 | 0 → 1797.75 | -1605.62 → -1797.75 | 4.75 → 0 | exempt, 21C above $15,000 |
| 333 | 2024 | 182.62 → 0 | 1895.85 | 0 | 500 → 2395.85 | -2213.23 → -2395.85 | 999 → 0 | exempt, 21C below $15,000 |
| 334 | 2024 | 182.63 → 0 | 1895.85 | 0 | 0 → 2395.85 | -1713.22 → -2395.85 | 4.75 → 999 | exempt, 21C at $15,000 |
| 335 | 2024 | 182.63 → 0 | 1895.85 | 0 | 0 → 1895.85 | -1713.22 → -1895.85 | 4.75 → 0 | exempt, 21C above $15,000 |
| 336 | 2025 | 0 | 1530 (1534.05) | 0 | 750 → 2030 (2034.05) | -2280 → -2030 (-2034.05) | -10.30 → -15.30 | exempt, 21C maximum |
| 337 | 2025 | 46.97 → 0 | 1947.60 | 0 | 500.05 → 2447.60 | -2400.68 → -2447.60 | 8 → 0 | exempt, 21C maximum |
| 338 | 2025 | 47.03 → 0 | 1947.60 | 0 | 499.95 → 2447.55 (2397.60) | -2400.52 → -2447.55 (-2397.60) | 8 → 5 | exempt, 21C continuous phaseout |
| 339 | 2025 | 512.70 (512) | 1829.02 (1830.60) | 0 | 0.05 → 1829.07 (1830.60) | -1316.37 (-1318.60) |  | 21C continuous phaseout |
| 340 | 2025 | 512.75 (514) | 1828.95 (1827) | 0 | 0 → 1828.95 (1827) | -1316.20 (-1313) |  | 21C continuous phaseout |
| 341 | 2025 | 512.80 (514) | 1828.88 (1827) | 0 | 0 → 1828.88 (1827) | -1316.08 (-1313) |  | 21C continuous phaseout |
| 342 | 2025 | 46.97 → 0 | 1947.60 | 0 | 500 → 2447.60 | -2400.63 → -2447.60 | 3 → 0 | exempt, 21C, option 88 |
| 343 | 2025 | 47 → 0 | 1947.60 | 0 | 450 → 2447.60 | -2350.60 → -2447.60 | 3 → 999 | exempt, 21C, option 88 |
| 344 | 2025 | 47.03 → 0 | 1947.60 | 0 | 450 → 2397.60 | -2350.57 → -2397.60 | 3 → 0 | exempt, 21C, option 88 |
| 345 | 2025 | 85.96 → 0 | 1947.60 | 0 | 450 → 2397.60 | -2311.64 → -2397.60 | 4 → 0 | exempt, 21C, option 88 |
| 346 | 2025 | 86 → 0 | 1947.60 | 0 | 400 → 2397.60 | -2261.60 → -2397.60 | 4 → 999 | exempt, 21C, option 88 |
| 347 | 2025 | 86.04 → 0 | 1947.60 | 0 | 400 → 2347.60 | -2261.56 → -2347.60 | 4 → 0 | exempt, 21C, option 88 |
| 348 | 2025 | 465.20 (464) | 1900.93 (1902.60) | 0 | 50 → 1950.93 (1952.60) | -1485.73 (-1488.60) |  | 21C, option 88 |
| 349 | 2025 | 465.25 (466) | 1900.86 (1899) | 0 | 0 → 1950.86 (1949) | -1435.61 → -1485.61 (-1483) | 11.94 → 999 | 21C, option 88 |
| 350 | 2025 | 465.30 (466) | 1900.79 (1899) | 0 | 0 → 1900.79 (1899) | -1435.49 (-1433) |  | 21C, option 88 |
| 917 | 2021 | 481.88 (483) | 0 | 0 | 0 | 481.88 (483) |  | separate |
| 918 | 2021 | 196.88 → 0 | 0 | 0 | 0 | 196.88 → 0 | 4.75 → 0 | exempt, separate |
| 1005 | 2020 | 196.88 → 0 | 0 → 445.43 (443) | 500 → 0 | 445.43 (443) | -248.56 → -445.43 (-443) | 12.40 → 7.65 | exempt, 18A.1 |
| 1083 | 2020 | 1586.25 (1587) | 0 | 0 | 0 | 1586.25 (1587) |  | income limit, unemployment |
| 1085 | 2021 | 3008.88 (3010) | 0 | 0 | 0 | 3008.88 (3010) |  | income limit, unemployment |
| 1086 | 2021 | 3246.42 (3248) | 0 | 0 | 0 | 3246.42 (3248) |  | income limit, unemployment |
| 1314 | 2019 | 280 → 0 | 0 → 76.36 (75.88) | 0 | 136.36 → 76.36 (75.88) | 143.64 → -76.36 (-75.88) | 7.86 → 2.14 | exempt, 18A/21A |
| 1404 | 2020 | 1322.63 (1324) | 0 | 0 | 0 | 1322.63 (1324) |  | income limit, unemployment |
| 1409 | 2019 | 11 → 0 | 0 → 148.12 | 0 | 148.12 | -637.12 → -648.12 | 2 → 0 | exempt, 18A/21A, payment 500 |
| 1410 | 2021 | 10 → 0 | 0 → 675.90 | 0 | 675.90 | -1165.90 → -1175.90 | 2 → 0 | exempt, 18A/21A, payment 500 |
| 1411 | 2020 | 10 → 0 | 0 → 242.10 | 0 | 242.10 | -232.10 → -242.10 | 2 → 0 | exempt, 18A/21A |
| 1412 | 2019 | 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 1413 | 2019 | 0 | 0 → 148.12 | 0 | 148.12 | -648.12 |  | exempt, 18A/21A, payment 500, reporting |
| 1414 | 2020 | 149.38 → 0 | 0 | 500 → 0 | 0 | 149.38 → 0 | 4.75 → 0 | exempt, age |
| 1415 | 2021 | 3094.42 (3096) | 0 | 0 | 0 | 3094.42 (3096) |  | separate, unemployment |
| 1833 | 2021 | 196.88 → 0 | 0 | 0 | 530 → 0 | -333.12 → 0 | 4.75 → 0 | exempt, earnings below $1 |
| 1834 | 2021 | 196.88 → 0 | 0 → 0.15 (4) | 0 | 530 → 0.15 (4) | -633.12 → -300.15 (-304) | 4.75 → -15.30 | exempt, 18A.1, exclude alimony, payment 300 |
| 1838 | 2021 | 424.10 (424) | 0 | 0 | 530 → 0 | -105.90 → 424.10 (424) |  | earnings below $1 |
| 1839 | 2021 | 424.10 (424) | 0 → 0.15 (4) | 0 | 530 → 0.15 (4) | -405.90 → 123.95 (120) | 4.04 → -11.26 | 18A.1, exclude alimony, payment 300 |

### 2017 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 17001 | 2017 | 215.36 → 0 | 0 → 95.17 (95.85) | 0 | 271.41 → 95.17 (95.85) | -56.05 → -95.17 (-95.85) | 9.93 → 2.07 | exempt, 18A/21A |
| 17002 | 2017 | 215.40 (215) | 0 → 176.20 (175.50) | 0 → 39.20 (39.50) | 271.36 → 215.40 (215) | -55.96 → 0 | 9.93 → 0 | 18A/21A, 18B |
| 17003 | 2017 | 230.44 → 0 | 0 | 0 | 0 | 230.44 → 0 | 4.04 → 0 | exempt, age |
| 17004 | 2017 | 230.48 (231) | 0 | 0 → 230.48 (231) | 0 → 230.48 (231) | 230.48 → 0 | 4.04 → 0 | age, 18B |
| 17005 | 2017 | 483.26 → 0 | 0 | 0 | 0 | 483.26 → 0 | 4.04 → 0 | exempt, income limit |
| 17006 | 2017 | 483.30 (483) | 0 | 0 | 0 | 483.30 (483) |  | income limit |
| 17007 | 2017 | 486.23 → 0 | 0 | 0 | 0 | 486.23 → 0 | 4.04 → 0 | exempt, income limit |
| 17008 | 2017 | 486.27 (485) | 0 | 0 | 0 | 486.27 (485) |  | income limit |
| 17009 | 2017 | 489.20 → 0 | 0 | 0 | 0 | 489.20 → 0 | 4.04 → 0 | exempt, age |
| 17010 | 2017 | 489.24 (490) | 0 | 0 | 0 | 489.24 (490) |  | age |
| 17011 | 2017 | 137.45 → 0 | 0 → 33.21 (33.75) | 0 | 94.70 → 33.21 (33.75) | 42.75 → -33.21 (-33.75) | 10.64 → 2.07 | exempt, 18A/21A, adult dependent |
| 17012 | 2017 | 137.50 (139) | 0 → 61.45 (60.50) | 0 → 76.05 (78.50) | 94.64 → 137.50 (139) | 42.86 → 0 | 10.64 → 0 | 18A/21A, adult dependent, 18B |
| 17013 | 2017 | 163.58 → 0 | 0 | 0 | 0 | 163.58 → 0 | 4.75 → 0 | exempt, age |
| 17014 | 2017 | 163.63 (165) | 0 | 0 → 163.63 (165) | 0 → 163.63 (165) | 163.63 → 0 | 4.75 → 0 | age, 18B |
| 17015 | 2017 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 17016 | 2017 | 0 | 0 | 0 | 0 | 0 |  | separate |
| 17017 | 2017 | 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 17018 | 2017 | 0 | 0 | 0 | 0 | 0 |  | separate |
| 17019 | 2017 | 441.45 → 0 | 0 | 0 | 0 | 441.45 → 0 | 4.75 → 0 | exempt, dependent |
| 17020 | 2017 | 441.50 → 367.40 (367) | 0 | 0 | 0 | 441.50 → 367.40 (367) | 4.75 → 4.04 | dependent |
| 17021 | 2017 | 282.38 (284) | 0 → 112.75 (112.50) | 0 → 169.63 (171.50) | 173.63 → 282.38 (284) | 108.75 → 0 | 9.93 → 0 | 18A/21A, 18B |
| 17022 | 2017 | 282.42 (284) | 0 → 112.71 (112.50) | 0 → 169.71 (171.50) | 173.57 → 282.42 (284) | 108.85 → 0 | 9.93 → 999 | 18A/21A, 18B, earnings and AGI at guideline |
| 17023 | 2017 | 282.46 (284) | 0 → 112.67 (112.50) | 0 | 173.51 → 112.67 (112.50) | 108.95 → 169.79 (171.50) | 9.93 → 7.86 | 18A/21A |
| 17024 | 2017 | 319.85 (319) | 0 | 0 → 100 | 0 → 100 | 319.85 → 219.85 (219) | 4.75 → -0.25 | separate, 18B |
| 17025 | 2017 | 319.90 (319) | 0 | 0 → 100 | 0 → 100 | 319.90 → 219.90 (219) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 17026 | 2017 | 319.95 (319) | 0 | 0 | 0 | 319.95 (319) |  | separate |
| 17027 | 2017 | 413.43 (414) | 0 | 0 | 0 | 413.43 (414) |  | 18A/21A |
| 17028 | 2017 | 413.48 (414) | 0 | 0 | 0 | 413.48 (414) |  | income limit |
| 17029 | 2017 | 413.52 (414) | 0 | 0 | 0 | 413.52 (414) |  | income limit |
| 17030 | 2017 | 475.18 → 0 | 0 (0.54) | 0 | 0 (0.54) | 475.18 → 0 (-0.54) | 4.04 → 0 | exempt, 18A/21A |
| 17031 | 2017 | 475.23 → 0 | 0 | 0 | 0 | 475.23 → 0 | 4.04 → 0 | exempt, income limit |
| 17032 | 2017 | 475.27 → 0 | 0 | 0 | 0 | 475.27 → 0 | 4.04 → 0 | exempt, income limit |
| 17033 | 2017 | 0 | 0 → 41.83 (41.85) | 0 | 41.83 (41.85) | -41.83 (-41.85) |  | exempt, 18A/21A, adult dependent, reporting |
| 17034 | 2017 | 0 | 0 → 41.83 (41.85) | 0 | 41.83 (41.85) | -41.83 (-41.85) |  | exempt, 18A/21A, adult dependent, reporting |
| 17035 | 2017 | 0 | 0 | 0 | 0 | 0 |  | exempt, investment limit |
| 17036 | 2017 | 120.35 → 0 | 0 → 137.70 | 0 | 258.05 → 137.70 | -137.70 |  | exempt, 18A/21A |
| 17037 | 2017 | 120.40 → 0 | 0 → 137.70 | 0 | 258.10 → 137.70 | -137.70 |  | exempt, 18A/21A |
| 17038 | 2017 | 120.45 → 0 | 0 → 137.68 (137.70) | 0 | 258.13 → 137.68 (137.70) | -137.68 (-137.70) |  | exempt, 18A/21A |
| 17039 | 2017 | 162.63 → 0 | 0 → 137.70 | 0 | 300.33 → 137.70 | -137.70 |  | exempt, 18A/21A |
| 17040 | 2017 | 162.68 → 0 | 0 → 137.70 | 0 | 300.38 → 137.70 | -137.70 |  | exempt, 18A/21A |
| 17041 | 2017 | 162.72 → 0 | 0 → 137.68 (137.70) | 0 | 300.40 → 137.68 (137.70) | -137.68 (-137.70) |  | exempt, 18A/21A |
| 17042 | 2017 | 372.10 (371) | 0 → 918 | 0 | 1290.10 → 918 | -918 → -545.90 (-547.00) | 0 → 4.75 | 18A/21A |
| 17043 | 2017 | 372.15 (371) | 0 → 918 | 0 | 1290.15 → 918 | -918 → -545.85 (-547.00) | 4.31 → 9.06 | 18A/21A |
| 17044 | 2017 | 372.20 (371) | 0 → 917.96 (918.00) | 0 | 1290.15 → 917.96 (918.00) | -917.96 → -545.76 (-547.00) | 4.31 → 9.06 | 18A/21A |
| 17045 | 2017 | 1335.26 (1336) | 0 → 0.05 (0.50) | 0 | 0.07 → 0.05 (0.50) | 1335.19 → 1335.21 (1335.50) | 17.05 → 12.74 | 18A/21A |
| 17046 | 2017 | 1335.31 (1336) | 0 | 0 | 0 | 1335.31 (1336) |  | income limit |
| 17047 | 2017 | 1335.36 (1336) | 0 | 0 | 0 | 1335.36 (1336) |  | income limit |

### 2018 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 18001 | 2018 | 279.96 → 0 | 0 → 70.16 (70.56) | 0 | 195.44 → 70.16 (70.56) | 84.52 → -70.16 (-70.56) | 10 → 2.14 | exempt, 18A/21A |
| 18002 | 2018 | 280 (281) | 0 → 125.24 (124) | 0 → 154.76 (157) | 195.38 → 280 (281) | 84.62 → 0 | 10 → 0 | 18A/21A, 18B |
| 18003 | 2018 | 297.06 → 0 | 0 | 0 | 0 | 297.06 → 0 | 4.04 → 0 | exempt, age |
| 18004 | 2018 | 297.10 (298) | 0 | 0 | 0 | 297.10 (298) |  | age |
| 18005 | 2018 | 612.46 → 0 | 0 | 0 | 0 | 612.46 → 0 | 4.04 → 0 | exempt, income limit |
| 18006 | 2018 | 612.50 (614) | 0 | 0 | 0 | 612.50 (614) |  | income limit |
| 18007 | 2018 | 617.45 → 0 | 0 | 0 | 0 | 617.45 → 0 | 4.04 → 0 | exempt, income limit |
| 18008 | 2018 | 617.49 (618) | 0 | 0 | 0 | 617.49 (618) |  | income limit |
| 18009 | 2018 | 622.43 → 0 | 0 | 0 | 0 | 622.43 → 0 | 4.04 → 0 | exempt, age |
| 18010 | 2018 | 622.48 (623) | 0 | 0 | 0 | 622.48 (623) |  | age |
| 18011 | 2018 | 355.95 → 0 | 0 | 0 | 0 | 355.95 → 0 | 4.75 → 0 | exempt, income limit |
| 18012 | 2018 | 356 (357) | 0 | 0 | 0 | 356 (357) |  | income limit |
| 18013 | 2018 | 384.45 → 0 | 0 | 0 | 0 | 384.45 → 0 | 4.75 → 0 | exempt, age |
| 18014 | 2018 | 384.50 (386) | 0 | 0 | 0 | 384.50 (386) |  | age |
| 18015 | 2018 | 279.96 (279) | 0 | 0 → 279.96 (279) | 0 → 279.96 (279) | 279.96 → 0 | 4.04 → 0 | separate, $5 filing test, 18B offsets tax |
| 18016 | 2018 | 280 (281) | 0 | 0 → 280 (281) | 0 → 280 (281) | 280 → 0 | 4.04 → 0 | separate, 18B |
| 18017 | 2018 | 232.46 (231) | 0 | 0 → 232.46 (231) | 0 → 232.46 (231) | 232.46 → 0 | 4.04 → 0 | separate, $5 filing test, 18B offsets tax |
| 18018 | 2018 | 232.50 (234) | 0 | 0 → 232.50 (234) | 0 → 232.50 (234) | 232.50 → 0 | 4.04 → 0 | separate, 18B |
| 18019 | 2018 | 517.45 → 0 | 0 | 0 | 0 | 517.45 → 0 | 4.75 → 0 | exempt, dependent |
| 18020 | 2018 | 517.50 → 432 (433) | 0 | 0 | 0 | 517.50 → 432 (433) | 4.75 → 4.04 | dependent |
| 18021 | 2018 | 285.61 (286) | 0 → 119.93 (120.50) | 0 → 165.69 (165.50) | 187.08 → 285.61 (286) | 98.53 → 0 | 10 → 0 | 18A/21A, 18B |
| 18022 | 2018 | 285.65 (286) | 0 → 119.89 (120.50) | 0 → 165.77 (165.50) | 187.02 → 285.65 (286) | 98.63 → 0 | 10 → 999 | 18A/21A, 18B, earnings and AGI at guideline |
| 18023 | 2018 | 285.69 (286) | 0 → 119.85 (120.50) | 0 | 186.96 → 119.85 (120.50) | 98.73 → 165.84 (165.50) | 10 → 7.86 | 18A/21A |
| 18024 | 2018 | 318.43 (319) | 0 | 0 → 100 | 0 → 100 | 318.43 → 218.43 (219) | 4.75 → -0.25 | separate, 18B |
| 18025 | 2018 | 318.48 (319) | 0 | 0 → 100 | 0 → 100 | 318.48 → 218.48 (219) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 18026 | 2018 | 318.52 (319) | 0 | 0 | 0 | 318.52 (319) |  | separate |
| 18027 | 2018 | 413.90 (414) | 0 → 0.20 (0.50) | 0 | 0.32 → 0.20 (0.50) | 413.59 → 413.70 (413.50) | 10.72 → 8.57 | 18A/21A |
| 18028 | 2018 | 413.95 (414) | 0 | 0 | 0.26 → 0 | 413.69 → 413.95 (414) | 10.72 → 4.75 | income limit |
| 18029 | 2018 | 414 | 0 | 0 | 0.20 → 0 | 413.80 → 414 | 10.72 → 4.75 | income limit |
| 18030 | 2018 | 489.32 → 0 | 0 → 0.11 (0.56) | 0 | 0.32 → 0.11 (0.56) | 489 → -0.11 (-0.56) | 10 → 2.14 | exempt, 18A/21A |
| 18031 | 2018 | 489.36 → 0 | 0 | 0 | 0.26 → 0 | 489.10 → 0 | 10 → 0 | exempt, income limit |
| 18032 | 2018 | 489.40 → 0 | 0 | 0 | 0.20 → 0 | 489.20 → 0 | 10 → 0 | exempt, income limit |
| 18033 | 2018 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, adult dependent, reporting |
| 18034 | 2018 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, adult dependent, reporting |
| 18035 | 2018 | 0 | 0 | 0 | 0 | 0 |  | exempt, investment limit |
| 18036 | 2018 | 127.48 → 0 | 0 → 145.32 | 0 | 272.80 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 18037 | 2018 | 127.53 → 0 | 0 → 145.32 | 0 | 272.85 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 18038 | 2018 | 127.57 → 0 | 0 → 145.30 (145.32) | 0 | 272.87 → 145.30 (145.32) | -145.30 (-145.32) |  | exempt, 18A/21A |
| 18039 | 2018 | 174.03 → 0 | 0 → 145.32 | 0 | 319.35 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 18040 | 2018 | 174.08 → 0 | 0 → 145.32 | 0 | 319.40 → 145.32 | -145.32 |  | exempt, 18A/21A |
| 18041 | 2018 | 174.12 → 0 | 0 → 145.30 (145.32) | 0 | 319.42 → 145.30 (145.32) | -145.30 (-145.32) |  | exempt, 18A/21A |
| 18042 | 2018 | 387.30 (388) | 0 → 969.08 | 0 | 1356.38 → 969.08 | -969.08 → -581.78 (-581.08) | 0 → 4.75 | 18A/21A |
| 18043 | 2018 | 387.35 (388) | 0 → 969.08 | 0 | 1356.43 → 969.08 | -969.08 → -581.73 (-581.08) | 4.47 → 9.22 | 18A/21A |
| 18044 | 2018 | 387.40 (388) | 0 → 969.04 (969.08) | 0 | 1356.43 → 969.04 (969.08) | -969.04 → -581.64 (-581.08) | 4.47 → 9.22 | 18A/21A |
| 18045 | 2018 | 1344.90 (1345) | 0 (1) | 0 | 0 (1) | 1344.90 (1344) |  | 18A/21A |
| 18046 | 2018 | 1344.95 (1345) | 0 | 0 | 0 | 1344.95 (1345) |  | income limit |
| 18047 | 2018 | 1345 | 0 | 0 | 0 | 1345 |  | income limit |
| 18048 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, exempt below $5 |
| 18049 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, filing required, zero taxable income |
| 18050 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, filing required, zero taxable income |
| 18051 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, exempt below $5 |
| 18052 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, filing required, zero taxable income |
| 18053 | 2018 | 0 | 0 | 0 | 0 | 0 |  | separate, filing required, zero taxable income |
| 18054 | 2018 | 199.25 (200) | 0 | 0 | 0 | 199.25 (200) | 4.04 → -0.96 | separate, $5 filing test, interest only |

### 2019 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 19001 | 2019 | 288.03 → 0 | 0 → 72.10 (72.80) | 0 | 128.75 → 72.10 (72.80) | 159.28 → -72.10 (-72.80) | 7.86 → 2.14 | exempt, 18A/21A |
| 19002 | 2019 | 288.08 (288) | 0 → 128.71 (128) | 0 → 159.36 (160) | 128.71 → 288.08 (288) | 159.36 → 0 | 7.86 → 0 | 18A/21A, 18B |
| 19003 | 2019 | 307.15 → 0 | 0 | 0 | 0 | 307.15 → 0 | 4.04 → 0 | exempt, age |
| 19004 | 2019 | 307.19 (307) | 0 | 0 | 0 | 307.19 (307) |  | age |
| 19005 | 2019 | 628.61 → 0 | 0 | 0 | 0 | 628.61 → 0 | 4.04 → 0 | exempt, income limit |
| 19006 | 2019 | 628.65 (628) | 0 | 0 | 0 | 628.65 (628) |  | income limit |
| 19007 | 2019 | 633.60 → 0 | 0 | 0 | 0 | 633.60 → 0 | 4.04 → 0 | exempt, income limit |
| 19008 | 2019 | 633.64 (633) | 0 | 0 | 0 | 633.64 (633) |  | income limit |
| 19009 | 2019 | 638.58 → 0 | 0 | 0 | 0 | 638.58 → 0 | 4.04 → 0 | exempt, age |
| 19010 | 2019 | 638.63 (640) | 0 | 0 | 0 | 638.63 (640) |  | age |
| 19011 | 2019 | 370.20 → 0 | 0 | 0 | 0 | 370.20 → 0 | 4.75 → 0 | exempt, income limit |
| 19012 | 2019 | 370.25 (371) | 0 | 0 | 0 | 370.25 (371) |  | income limit |
| 19013 | 2019 | 401.08 → 0 | 0 | 0 | 0 | 401.08 → 0 | 4.75 → 0 | exempt, age |
| 19014 | 2019 | 401.13 (402) | 0 | 0 | 0 | 401.13 (402) |  | age |
| 19015 | 2019 | 288.03 → 0 | 0 | 0 | 0 | 288.03 → 0 | 4.04 → 0 | exempt, separate |
| 19016 | 2019 | 288.08 (288) | 0 | 0 → 288.08 (288) | 0 → 288.08 (288) | 288.08 → 0 | 4.04 → 0 | separate, 18B |
| 19017 | 2019 | 240.53 → 0 | 0 | 0 | 0 | 240.53 → 0 | 4.04 → 0 | exempt, separate |
| 19018 | 2019 | 240.58 (241) | 0 | 0 → 240.58 (241) | 0 → 240.58 (241) | 240.58 → 0 | 4.04 → 0 | separate, 18B |
| 19019 | 2019 | 440.03 → 0 | 0 | 0 | 0 | 440.03 → 0 | 4.04 → 0 | exempt, dependent |
| 19020 | 2019 | 440.08 (440) | 0 | 0 | 0 | 440.08 (440) |  | dependent |
| 19021 | 2019 | 299.74 (300) | 0 → 117.66 (118.50) | 0 → 182.09 (181.50) | 117.66 → 299.74 (300) | 182.09 → 0 | 7.86 → 0 | 18A/21A, 18B |
| 19022 | 2019 | 299.78 (300) | 0 → 117.62 (118.50) | 0 → 182.16 (181.50) | 117.62 → 299.78 (300) | 182.16 → 0 | 7.86 → 999 | 18A/21A, 18B, earnings and AGI at guideline |
| 19023 | 2019 | 299.82 (300) | 0 → 117.58 (118.50) | 0 | 117.58 (118.50) | 182.24 (181.50) |  | 18A/21A, reporting |
| 19024 | 2019 | 339.80 (341) | 0 | 0 → 100 | 0 → 100 | 339.80 → 239.80 (241) | 4.75 → -0.25 | separate, 18B |
| 19025 | 2019 | 339.85 (341) | 0 | 0 → 100 | 0 → 100 | 339.85 → 239.85 (241) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 19026 | 2019 | 339.90 (341) | 0 | 0 | 0 | 339.90 (341) |  | separate |
| 19027 | 2019 | 428.15 (428) | 0 (0.50) | 0 | 0 (0.50) | 428.15 (427.50) |  | 18A/21A |
| 19028 | 2019 | 428.20 (428) | 0 | 0 | 0 | 428.20 (428) |  | income limit |
| 19029 | 2019 | 428.25 (428) | 0 | 0 | 0 | 428.25 (428) |  | income limit |
| 19030 | 2019 | 506.27 → 0 | 0 (0.28) | 0 | 0 (0.28) | 506.27 → 0 (-0.28) | 4.04 → 0 | exempt, 18A/21A |
| 19031 | 2019 | 506.31 → 0 | 0 | 0 | 0 | 506.31 → 0 | 4.04 → 0 | exempt, income limit |
| 19032 | 2019 | 506.35 → 0 | 0 | 0 | 0 | 506.35 → 0 | 4.04 → 0 | exempt, income limit |
| 19033 | 2019 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, adult dependent, reporting |
| 19034 | 2019 | 0 | 0 → 43.38 (43.40) | 0 | 43.38 (43.40) | -43.38 (-43.40) |  | exempt, 18A/21A, adult dependent, reporting |
| 19035 | 2019 | 0 | 0 | 0 | 0 | 0 |  | exempt, investment limit |
| 19036 | 2019 | 135.08 → 0 | 0 → 148.12 | 0 | 148.12 | -13.04 → -148.12 | 4.75 → 0 | exempt, 18A/21A |
| 19037 | 2019 | 135.13 → 0 | 0 → 148.12 (147.56) | 0 | 148.12 (147.56) | -12.99 → -148.12 (-147.56) | 6.89 → 2.14 | exempt, 18A/21A |
| 19038 | 2019 | 135.17 → 0 | 0 → 148.10 (147.56) | 0 | 148.10 (147.56) | -12.93 → -148.10 (-147.56) | 6.89 → 2.14 | exempt, 18A/21A |
| 19039 | 2019 | 184.95 → 0 | 0 → 148.12 | 0 | 184.95 → 148.12 | 0 → -148.12 |  | exempt, 18A/21A |
| 19040 | 2019 | 185 → 0 | 0 → 148.12 (147.56) | 0 | 185 → 148.12 (147.56) | 0 → -148.12 (-147.56) | 0 → 2.14 | exempt, 18A/21A |
| 19041 | 2019 | 185.05 → 0 | 0 → 148.10 (147.56) | 0 | 185.05 → 148.10 (147.56) | 0 → -148.10 (-147.56) | 0 → 2.14 | exempt, 18A/21A |
| 19042 | 2019 | 402.50 (402) | 0 → 987.28 | 0 | 987.28 | -584.78 (-585.28) |  | 18A/21A, reporting |
| 19043 | 2019 | 402.55 (402) | 0 → 987.28 | 0 | 987.28 | -584.73 (-585.28) |  | 18A/21A, reporting |
| 19044 | 2019 | 402.60 (402) | 0 → 987.24 (987.28) | 0 | 987.24 (987.28) | -584.64 (-585.28) |  | 18A/21A, reporting |
| 19045 | 2019 | 1379.29 (1378) | 0 → 0.17 (1.50) | 0 | 0.17 (1.50) | 1379.13 (1376.50) |  | 18A/21A, reporting |
| 19046 | 2019 | 1379.34 (1378) | 0 | 0 | 0.09 → 0 | 1379.25 → 1379.34 (1378) | 12.74 → 4.75 | income limit |
| 19047 | 2019 | 1379.39 (1378) | 0 | 0 | 0.01 → 0 | 1379.38 → 1379.39 (1378) | 12.74 → 4.75 | income limit |

### 2020 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 20001 | 2020 | 296.11 → 0 | 0 → 261.91 (264) | 619.95 → 0 | 261.91 (264) | 34.20 → -261.91 (-264) | 11.69 → 7.65 | exempt, 18A.1 |
| 20002 | 2020 | 296.15 (295) | 0 → 261.83 (260) | 620 → 34.32 (35) | 261.83 → 296.15 (295) | 34.32 → 0 | 11.69 → 0 | 18A.1, 18B |
| 20003 | 2020 | 315.23 → 0 | 0 | 0 | 0 | 315.23 → 0 | 4.04 → 0 | exempt, age |
| 20004 | 2020 | 315.27 (314) | 0 | 0 | 0 | 315.27 (314) |  | age |
| 20005 | 2020 | 644.76 → 0 | 0 | 0 | 0 | 644.76 → 0 | 4.04 → 0 | exempt, income limit |
| 20006 | 2020 | 644.80 (645) | 0 | 0 | 0 | 644.80 (645) |  | income limit |
| 20007 | 2020 | 649.75 → 0 | 0 | 0 | 0 | 649.75 → 0 | 4.04 → 0 | exempt, income limit |
| 20008 | 2020 | 649.79 (649) | 0 | 0 | 0 | 649.79 (649) |  | income limit |
| 20009 | 2020 | 654.73 → 0 | 0 | 0 | 0 | 654.73 → 0 | 4.04 → 0 | exempt, age |
| 20010 | 2020 | 654.78 (654) | 0 | 0 | 0 | 654.78 (654) |  | age |
| 20011 | 2020 | 382.08 → 0 | 0 | 0 | 0 | 382.08 → 0 | 4.75 → 0 | exempt, income limit |
| 20012 | 2020 | 382.13 (383) | 0 | 0 | 0 | 382.13 (383) |  | income limit |
| 20013 | 2020 | 412.95 → 0 | 0 | 0 | 0 | 412.95 → 0 | 4.75 → 0 | exempt, age |
| 20014 | 2020 | 413 (414) | 0 | 0 | 0 | 413 (414) |  | age |
| 20015 | 2020 | 296.11 → 0 | 0 | 0 | 0 | 296.11 → 0 | 4.04 → 0 | exempt, separate |
| 20016 | 2020 | 296.15 (295) | 0 | 0 → 296.15 (295) | 0 → 296.15 (295) | 296.15 → 0 | 4.04 → 0 | separate, 18B |
| 20017 | 2020 | 248.61 → 0 | 0 | 0 | 0 | 248.61 → 0 | 4.04 → 0 | exempt, separate |
| 20018 | 2020 | 248.65 (248) | 0 | 0 → 248.65 (248) | 0 → 248.65 (248) | 248.65 → 0 | 4.04 → 0 | separate, 18B |
| 20019 | 2020 | 448.11 → 0 | 0 | 0 | 0 | 448.11 → 0 | 4.04 → 0 | exempt, dependent |
| 20020 | 2020 | 448.15 (447) | 0 | 0 | 0 | 448.15 (447) |  | dependent |
| 20021 | 2020 | 310.64 (310) | 0 → 234.37 (233) | 637.95 → 76.27 (77) | 234.37 → 310.64 (310) | 76.27 → 0 | 11.69 → 0 | 18A.1, 18B |
| 20022 | 2020 | 310.69 (310) | 0 → 234.29 (233) | 0 → 76.39 (77) | 234.29 → 310.69 (310) | 76.39 → 0 | 11.69 → 999 | 18A.1, 18B, earnings and AGI at guideline |
| 20023 | 2020 | 310.73 (310) | 0 → 234.22 (233) | 0 | 234.22 (233) | 76.51 (77) |  | 18A.1, reporting |
| 20024 | 2020 | 353.10 (352) | 0 | 0 → 100 | 0 → 100 | 353.10 → 253.10 (252) | 4.75 → -0.25 | separate, 18B |
| 20025 | 2020 | 353.15 (352) | 0 | 0 → 100 | 0 → 100 | 353.15 → 253.15 (252) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 20026 | 2020 | 353.20 (352) | 0 | 0 | 0 | 353.20 (352) |  | separate |
| 20027 | 2020 | 437.65 (438) | 0 → 0.28 (1) | 0 | 0.28 (1) | 437.37 (437) |  | 18A.1, reporting |
| 20028 | 2020 | 437.70 (438) | 0 | 0 | 0.20 → 0 | 437.50 → 437.70 (438) | 12.40 → 4.75 | income limit |
| 20029 | 2020 | 437.75 (438) | 0 | 0 | 0.13 → 0 | 437.62 → 437.75 (438) | 12.40 → 4.75 | income limit |
| 20030 | 2020 | 520 → 0 | 0 → 0.13 (0) | 0 | 0.14 → 0.13 (0) | 519.86 → -0.13 (0) | 7.86 → 3.44 | exempt, 18A/21A |
| 20031 | 2020 | 520.04 → 0 | 0 | 0 | 0.10 → 0 | 519.94 → 0 | 7.86 → 0 | exempt, income limit |
| 20032 | 2020 | 520.08 → 0 | 0 | 0 | 0.06 → 0 | 520.02 → 0 | 7.86 → 0 | exempt, income limit |
| 20033 | 2020 | 0 | 0 → 154.91 (155) | 0 | 69.71 → 154.91 (155) | -69.71 → -154.91 (-155) | -3.44 → -7.65 | exempt, 18A.1, adult dependent |
| 20034 | 2020 | 0 | 0 → 154.91 (155) | 0 | 69.71 → 154.91 (155) | -69.71 → -154.91 (-155) | -3.44 → -7.65 | exempt, 18A.1, adult dependent |
| 20035 | 2020 | 0 | 0 | 0 | 0 | 0 |  | exempt, investment limit |
| 20036 | 2020 | 139.35 → 0 | 0 → 530 | 0 | 530 | -390.65 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 20037 | 2020 | 139.40 → 0 | 0 → 530 | 0 | 530 | -390.60 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 20038 | 2020 | 139.45 → 0 | 0 → 530 | 0 | 530 | -390.55 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 20039 | 2020 | 193.50 → 0 | 0 → 242.10 | 0 | 242.10 | -48.60 → -242.10 | 4.75 → 0 | exempt, 18A/21A |
| 20040 | 2020 | 193.55 → 0 | 0 → 242.10 | 0 | 242.10 | -48.55 → -242.10 | 8.19 → 3.44 | exempt, 18A/21A |
| 20041 | 2020 | 193.60 → 0 | 0 → 242.07 (242.10) | 0 | 242.07 (242.10) | -48.47 → -242.07 (-242.10) | 8.19 → 3.44 | exempt, 18A/21A |
| 20042 | 2020 | 414.38 (414) | 0 → 1612.80 | 0 | 1612.80 | -1198.42 (-1198.80) |  | 18A/21A, reporting |
| 20043 | 2020 | 414.43 (414) | 0 → 1612.80 | 0 | 1612.80 | -1198.37 (-1198.80) |  | 18A/21A, reporting |
| 20044 | 2020 | 414.47 (414) | 0 → 1612.73 (1612.80) | 0 | 1612.73 (1612.80) | -1198.26 (-1198.80) |  | 18A/21A, reporting |
| 20045 | 2020 | 1405.99 (1407) | 0 → 0.24 (0) | 0 | 0.24 (0) | 1405.75 (1407) |  | 18A/21A, reporting |
| 20046 | 2020 | 1406.04 (1407) | 0 | 0 | 0.16 → 0 | 1405.87 → 1406.04 (1407) | 12.74 → 4.75 | income limit |
| 20047 | 2020 | 1406.08 (1407) | 0 | 0 | 0.08 → 0 | 1406 → 1406.08 (1407) | 12.74 → 4.75 | income limit |

### 2021 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 21001 | 2021 | 302.17 → 0 | 0 → 530 | 0 | 530 | -227.83 → -530 | 4.04 → 0 | exempt, 18A.1 |
| 21002 | 2021 | 302.21 (303) | 0 → 530 | 0 | 530 | -227.79 (-227) |  | 18A.1, reporting |
| 21003 | 2021 | 323.30 → 0 | 0 → 530 | 0 | 530 | -206.70 → -530 | 4.04 → 0 | exempt, 18A.1 |
| 21004 | 2021 | 323.34 (324) | 0 → 530 | 0 | 530 | -206.66 (-206) |  | 18A.1, reporting |
| 21005 | 2021 | 656.87 → 0 | 0 → 156.84 (158.85) | 0 | 174.27 → 156.84 (158.85) | 482.61 → -156.84 (-158.85) | 11.69 → 6.88 | exempt, 18A/21A |
| 21006 | 2021 | 656.91 (656) | 0 → 174.19 (172.50) | 0 | 174.19 (172.50) | 482.72 (483.50) |  | 18A/21A, reporting |
| 21007 | 2021 | 663.88 → 0 | 0 → 63.89 (65.70) | 0 | 70.99 → 63.89 (65.70) | 592.89 → -63.89 (-65.70) | 11.69 → 6.88 | exempt, 18A/21A |
| 21008 | 2021 | 663.92 (664) | 0 → 70.91 (69) | 0 | 70.91 (69) | 593 (595) |  | 18A/21A, reporting |
| 21009 | 2021 | 670.88 → 0 | 0 | 0 | 0 | 670.88 → 0 | 4.04 → 0 | exempt, income limit |
| 21010 | 2021 | 670.93 (671) | 0 | 0 | 0 | 670.93 (671) |  | income limit |
| 21011 | 2021 | 389.20 → 0 | 0 → 402.08 (406) | 0 | 201.04 → 402.08 (406) | 188.16 → -402.08 (-406) | 12.40 → 15.30 | exempt, 18A.1, adult dependent |
| 21012 | 2021 | 389.25 (390) | 0 → 401.93 (399) | 0 | 200.96 → 401.93 (399) | 188.29 → -12.68 (-9) | 12.40 → 20.05 | 18A.1, adult dependent |
| 21013 | 2021 | 422.45 → 0 | 0 → 141.98 (146) | 0 | 70.99 → 141.98 (146) | 351.46 → -141.98 (-146) | 12.40 → 15.30 | exempt, 18A.1, adult dependent |
| 21014 | 2021 | 422.50 (424) | 0 → 141.83 (138) | 0 | 70.91 → 141.83 (138) | 351.59 → 280.67 (286) | 12.40 → 20.05 | 18A.1, adult dependent |
| 21015 | 2021 | 302.17 → 0 | 0 | 0 | 0 | 302.17 → 0 | 4.04 → 0 | exempt, separate |
| 21016 | 2021 | 302.21 (303) | 0 | 0 → 302.21 (303) | 0 → 302.21 (303) | 302.21 → 0 | 4.04 → 0 | separate, 18B |
| 21017 | 2021 | 254.67 → 0 | 0 | 0 | 0 | 254.67 → 0 | 4.04 → 0 | exempt, separate |
| 21018 | 2021 | 254.71 (255) | 0 | 0 → 254.71 (255) | 0 → 254.71 (255) | 254.71 → 0 | 4.04 → 0 | separate, 18B |
| 21019 | 2021 | 454.17 → 0 | 0 | 0 | 0 | 454.17 → 0 | 4.04 → 0 | exempt, dependent |
| 21020 | 2021 | 454.21 (455) | 0 | 0 | 0 | 454.21 (455) |  | dependent |
| 21021 | 2021 | 315.49 (314) | 0 → 530 | 0 | 530 | -214.51 (-216) |  | 18A.1, reporting |
| 21022 | 2021 | 315.53 (314) | 0 → 530 | 0 | 530 | -214.47 (-216) |  | 18A.1, 18B equality, reporting |
| 21023 | 2021 | 315.57 (314) | 0 → 530 | 0 | 530 | -214.43 (-216) |  | 18A.1, reporting |
| 21024 | 2021 | 359.28 (360) | 0 | 0 → 100 | 0 → 100 | 359.28 → 259.28 (260) | 4.75 → -0.25 | separate, 18B |
| 21025 | 2021 | 359.33 (360) | 0 | 0 → 100 | 0 → 100 | 359.33 → 259.33 (260) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 21026 | 2021 | 359.37 (360) | 0 | 0 | 0 | 359.37 (360) |  | separate |
| 21027 | 2021 | 701.75 (702) | 0 (2) | 0 | 0 (2) | 701.75 (700) |  | 18A.1 |
| 21028 | 2021 | 701.80 (702) | 0 | 0 | 0 | 701.80 (702) |  | income limit |
| 21029 | 2021 | 701.85 (702) | 0 | 0 | 0 | 701.85 (702) |  | income limit |
| 21030 | 2021 | 748.93 (749) | 0 (1) | 0 | 0 (1) | 748.93 (748) |  | 18A/21A |
| 21031 | 2021 | 748.97 (749) | 0 | 0 | 0 | 748.97 (749) |  | income limit |
| 21032 | 2021 | 749.01 (749) | 0 | 0 | 0 | 749.01 (749) |  | income limit |
| 21033 | 2021 | 70.96 → 0 | 0 → 309.82 (310) | 0 | 139.42 → 309.82 (310) | -68.46 → -309.82 (-310) | -2.89 → -15.30 | exempt, 18A.1, adult dependent |
| 21034 | 2021 | 71 → 0 | 0 → 309.82 (310) | 0 | 139.42 → 309.82 (310) | -68.42 → -309.82 (-310) | -2.89 → -15.30 | exempt, 18A.1, adult dependent |
| 21035 | 2021 | 71.04 → 0 | 0 | 0 | 0 | 71.04 → 0 | 4 → 0 | exempt, investment limit |
| 21036 | 2021 | 264.21 → 0 | 0 → 530 | 0 | 530 | -265.79 → -530 | 4.04 → 0 | exempt, 18A.1 |
| 21037 | 2021 | 264.25 → 0 | 0 → 530 | 0 | 530 | -265.75 → -530 | 4.04 → 0 | exempt, 18A.1 |
| 21038 | 2021 | 264.29 → 0 | 0 → 530 | 0 | 530 | -265.71 → -530 | 4.04 → 0 | exempt, 18A.1 |
| 21039 | 2021 | 330.30 → 0 | 0 → 675.90 | 0 | 675.90 | -345.60 → -675.90 | 4.75 → 0 | exempt, 18A/21A |
| 21040 | 2021 | 330.35 → 0 | 0 → 675.90 | 0 | 675.90 | -345.55 → -675.90 | 11.63 → 6.88 | exempt, 18A/21A |
| 21041 | 2021 | 330.40 → 0 | 0 → 675.83 (675.90) | 0 | 675.83 (675.90) | -345.43 → -675.83 (-675.90) | 11.63 → 6.88 | exempt, 18A/21A |
| 21042 | 2021 | 423.40 (424) | 0 → 1628.10 | 0 | 1628.10 | -1204.70 (-1204.10) |  | 18A/21A, reporting |
| 21043 | 2021 | 423.45 (424) | 0 → 1628.10 | 0 | 1628.10 | -1204.65 (-1204.10) |  | 18A/21A, reporting |
| 21044 | 2021 | 423.50 (424) | 0 → 1628.03 (1628.10) | 0 | 1628.03 (1628.10) | -1204.53 (-1204.10) |  | 18A/21A, reporting |
| 21045 | 2021 | 1422.71 (1424) | 0 → 0.30 (0.50) | 0 | 0.30 (0.50) | 1422.40 (1423.50) |  | 18A/21A, reporting |
| 21046 | 2021 | 1422.76 (1424) | 0 | 0 | 0.22 → 0 | 1422.53 → 1422.76 (1424) | 12.74 → 4.75 | income limit |
| 21047 | 2021 | 1422.80 (1424) | 0 | 0 | 0.14 → 0 | 1422.66 → 1422.80 (1424) | 12.74 → 4.75 | income limit |

### 2022 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 22001 | 2022 | 318.32 → 0 | 270.14 (272) | 48.17 → 0 | 0 → 270.14 (272) | 0 → -270.14 (-272) | 0 → 7.65 | exempt, 18A.1 |
| 22002 | 2022 | 318.36 (319) | 270.06 (268) | 48.29 (51) | 0 → 318.36 (319) | 0 |  | 18A.1, 18B, reporting |
| 22003 | 2022 | 341.47 → 0 | 136.27 → 0 | 0 | 0 | 0 |  | exempt, age |
| 22004 | 2022 | 341.51 (341) | 136.19 → 0 | 0 | 0 → 341.51 (341) | 0 |  | age, senior, reporting |
| 22005 | 2022 | 689.17 → 0 | 0 | 0 | 0 | 689.17 → 0 | 4.04 → 0 | exempt, income limit |
| 22006 | 2022 | 689.21 (690) | 0 | 0 | 0 | 689.21 (690) |  | income limit |
| 22007 | 2022 | 698.20 → 0 | 0 | 0 | 0 | 0 |  | exempt, income limit |
| 22008 | 2022 | 698.24 (699) | 0 | 0 | 0 → 698.24 (699) | 0 |  | income limit, senior, reporting |
| 22009 | 2022 | 707.22 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 22010 | 2022 | 707.26 (706) | 0 | 0 | 0 → 707.26 (706) | 0 |  | age, senior, reporting |
| 22011 | 2022 | 412.95 → 0 | 0 | 0 | 0 | 412.95 → 0 | 4.75 → 0 | exempt, income limit |
| 22012 | 2022 | 413 (414) | 0 | 0 | 0 | 413 (414) |  | income limit |
| 22013 | 2022 | 448.58 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 22014 | 2022 | 448.63 (450) | 0 | 0 | 0 → 448.63 (450) | 0 |  | age, senior, reporting |
| 22015 | 2022 | 318.32 → 0 | 0 | 318.32 → 0 | 0 | 0 |  | exempt, separate |
| 22016 | 2022 | 318.36 (319) | 0 | 318.36 (319) | 0 → 318.36 (319) | 0 |  | separate, 18B, reporting |
| 22017 | 2022 | 270.82 → 0 | 0 | 270.82 → 0 | 0 | 0 |  | exempt, separate |
| 22018 | 2022 | 270.86 (272) | 0 | 270.86 (272) | 0 → 270.86 (272) | 0 |  | separate, 18B, senior, reporting |
| 22019 | 2022 | 470.32 → 0 | 0 | 0 | 0 | 470.32 → 0 | 4.04 → 0 | exempt, dependent |
| 22020 | 2022 | 470.36 (471) | 0 | 0 | 0 | 470.36 (471) |  | dependent |
| 22021 | 2022 | 344.16 (345) | 221.18 (222) | 122.97 (123) | 0 → 344.16 (345) | 0 |  | 18A.1, 18B, reporting |
| 22022 | 2022 | 344.20 (345) | 221.10 (222) | 0 → 123.09 (123) | 0 → 344.20 (345) | 123.09 → 0 | 11.69 → 999 | 18A.1, 18B, earnings and AGI at guideline |
| 22023 | 2022 | 344.24 (345) | 221.03 (222) | 0 | 0 → 221.03 (222) | 123.21 (123) |  | 18A.1, reporting |
| 22024 | 2022 | 399.18 (400) | 0 | 0 → 100 | 0 → 100 | 399.18 → 299.18 (300) | 4.75 → -0.25 | separate, 18B |
| 22025 | 2022 | 399.23 (400) | 0 | 0 → 100 | 0 → 100 | 399.23 → 299.23 (300) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 22026 | 2022 | 399.27 (400) | 0 | 0 | 0 | 399.27 (400) |  | separate |
| 22027 | 2022 | 464.25 (464) | 0.10 (1) | 0 | 0 → 0.10 (1) | 464.16 (463) |  | 18A.1, reporting |
| 22028 | 2022 | 464.30 (464) | 0.02 → 0 | 0 | 0 | 464.28 → 464.30 (464) | 12.40 → 4.75 | income limit |
| 22029 | 2022 | 464.35 (464) | 0 | 0 | 0 | 464.35 (464) |  | income limit |
| 22030 | 2022 | 556.34 → 0 | 0.05 → 0.04 (0) | 0 | 0 → 0.04 (0) | 556.29 → -0.04 (0) | 7.86 → 3.44 | exempt, 18A/21A |
| 22031 | 2022 | 556.38 → 0 | 0.01 → 0 | 0 | 0 | 556.37 → 0 | 7.86 → 0 | exempt, income limit |
| 22032 | 2022 | 556.42 → 0 | 0 | 0 | 0 | 556.42 → 0 | 4.04 → 0 | exempt, income limit |
| 22033 | 2022 | 78.96 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 78.96 → -154.91 (-155) | 4 → -7.65 | exempt, 18A.1, adult dependent |
| 22034 | 2022 | 79 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 79 → -154.91 (-155) | 4 → -7.65 | exempt, 18A.1, adult dependent |
| 22035 | 2022 | 79.04 → 0 | 0 | 0 | 0 | 79.04 → 0 | 4 → 0 | exempt, investment limit |
| 22036 | 2022 | 154.55 → 0 | 530 | 0 | 0 → 530 | -375.45 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 22037 | 2022 | 154.60 → 0 | 530 | 0 | 0 → 530 | -375.40 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 22038 | 2022 | 154.65 → 0 | 530 | 0 | 0 → 530 | -375.35 → -530 | 4.75 → 0 | exempt, 18A.1 |
| 22039 | 2022 | 217.73 → 0 | 252 | 0 | 0 → 252 | -34.27 → -252 | 4.75 → 0 | exempt, 18A/21A |
| 22040 | 2022 | 217.78 → 0 | 252 | 0 | 0 → 252 | -34.22 → -252 | 8.19 → 3.44 | exempt, 18A/21A |
| 22041 | 2022 | 217.82 → 0 | 251.97 (252) | 0 | 0 → 251.97 (252) | -34.14 → -251.97 (-252) | 8.19 → 3.44 | exempt, 18A/21A |
| 22042 | 2022 | 447.63 (447) | 1679.85 | 0 | 0 → 1679.85 | -1232.22 (-1232.85) |  | 18A/21A, reporting |
| 22043 | 2022 | 447.68 (447) | 1679.85 | 0 | 0 → 1679.85 | -1232.17 (-1232.85) |  | 18A/21A, reporting |
| 22044 | 2022 | 447.72 (447) | 1679.78 (1679.85) | 0 | 0 → 1679.78 (1679.85) | -1232.06 (-1232.85) |  | 18A/21A, reporting |
| 22045 | 2022 | 1478.95 (1478) | 0 (1.50) | 0 | 0 (1.50) | 1478.95 (1476.50) |  | 18A/21A |
| 22046 | 2022 | 1479 (1478) | 0 | 0 | 0 | 1479 (1478) |  | income limit |
| 22047 | 2022 | 1479.04 (1478) | 0 | 0 | 0 | 1479.04 (1478) |  | income limit |

### 2023 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 23001 | 2023 | 354.65 → 0 | 290.25 (292) | 64.40 → 0 | 0 → 290.25 (292) | 0 → -290.25 (-292) | 0 → 7.65 | exempt, 18A.1 |
| 23002 | 2023 | 354.69 (355) | 290.17 (288) | 64.52 (67) | 0 → 354.69 (355) | 0 |  | 18A.1, 18B, reporting |
| 23003 | 2023 | 381.85 → 0 | 148.73 → 0 | 0 | 0 | 0 |  | exempt, age |
| 23004 | 2023 | 381.89 (381) | 148.65 → 0 | 0 | 0 → 381.89 (381) | 0 |  | age, senior, reporting |
| 23005 | 2023 | 761.85 → 0 | 0 | 0 | 0 | 761.85 → 0 | 4.04 → 0 | exempt, income limit |
| 23006 | 2023 | 761.89 (761) | 0 | 0 | 0 | 761.89 (761) |  | income limit |
| 23007 | 2023 | 774.91 → 0 | 0 | 0 | 0 | 0 |  | exempt, income limit |
| 23008 | 2023 | 774.95 (775) | 0 | 0 | 0 → 774.95 (775) | 0 |  | income limit, senior, reporting |
| 23009 | 2023 | 787.97 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 23010 | 2023 | 788.01 (787) | 0 | 0 | 0 → 788.01 (787) | 0 |  | age, senior, reporting |
| 23011 | 2023 | 467.58 → 0 | 0 | 0 | 0 | 467.58 → 0 | 4.75 → 0 | exempt, income limit |
| 23012 | 2023 | 467.63 (469) | 0 | 0 | 0 | 467.63 (469) |  | income limit |
| 23013 | 2023 | 507.95 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 23014 | 2023 | 508 (509) | 0 | 0 | 0 → 508 (509) | 0 |  | age, senior, reporting |
| 23015 | 2023 | 354.65 → 0 | 0 | 354.65 → 0 | 0 | 0 |  | exempt, separate |
| 23016 | 2023 | 354.69 (355) | 0 | 354.69 (355) | 0 → 354.69 (355) | 0 |  | separate, 18B, reporting |
| 23017 | 2023 | 307.15 → 0 | 0 | 307.15 → 0 | 0 | 0 |  | exempt, separate |
| 23018 | 2023 | 307.19 (307) | 0 | 307.19 (307) | 0 → 307.19 (307) | 0 |  | separate, 18B, senior, reporting |
| 23019 | 2023 | 506.65 → 0 | 0 | 0 | 0 | 506.65 → 0 | 4.04 → 0 | exempt, dependent |
| 23020 | 2023 | 506.69 (507) | 0 | 0 | 0 | 506.69 (507) |  | dependent |
| 23021 | 2023 | 384.13 (383) | 234.41 (234) | 149.72 (149) | 0 → 384.13 (383) | 0 |  | 18A.1, 18B, reporting |
| 23022 | 2023 | 384.17 (383) | 234.33 (234) | 0 → 149.84 (149) | 0 → 384.17 (383) | 149.84 → 0 | 11.69 → 999 | 18A.1, 18B, earnings and AGI at guideline |
| 23023 | 2023 | 384.21 (383) | 234.25 (234) | 0 | 0 → 234.25 (234) | 149.95 (149) |  | 18A.1, reporting |
| 23024 | 2023 | 459.03 (459) | 0 | 0 → 100 | 0 → 100 | 459.03 → 359.03 (359) | 4.75 → -0.25 | separate, 18B |
| 23025 | 2023 | 459.08 (459) | 0 | 0 → 100 | 0 → 100 | 459.08 → 359.08 (359) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 23026 | 2023 | 459.12 (459) | 0 | 0 | 0 | 459.12 (459) |  | separate |
| 23027 | 2023 | 512.23 (512) | 0.32 (2) | 0 | 0 → 0.32 (2) | 511.91 (510) |  | 18A.1, reporting |
| 23028 | 2023 | 512.28 (512) | 0.24 → 0 | 0 | 0 | 512.04 → 512.28 (512) | 12.40 → 4.75 | income limit |
| 23029 | 2023 | 512.32 (512) | 0.16 → 0 | 0 | 0 | 512.16 → 512.32 (512) | 12.40 → 4.75 | income limit |
| 23030 | 2023 | 620.94 → 0 | 0.16 → 0.14 (0) | 0 | 0 → 0.14 (0) | 620.78 → -0.14 (0) | 7.86 → 3.44 | exempt, 18A/21A |
| 23031 | 2023 | 620.98 → 0 | 0.12 → 0 | 0 | 0 | 620.86 → 0 | 7.86 → 0 | exempt, income limit |
| 23032 | 2023 | 621.02 → 0 | 0.08 → 0 | 0 | 0 | 620.94 → 0 | 7.86 → 0 | exempt, income limit |
| 23033 | 2023 | 98.27 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 98.27 → -154.91 (-155) | 4.75 → -7.65 | exempt, 18A.1, adult dependent |
| 23034 | 2023 | 98.31 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 98.31 → -154.91 (-155) | 4.75 → -7.65 | exempt, 18A.1, adult dependent |
| 23035 | 2023 | 98.36 → 0 | 0 | 0 | 0 | 98.36 → 0 | 4.75 → 0 | exempt, investment limit |
| 23036 | 2023 | 180.20 → 0 | 600 | 0 | 0 → 600 | -419.80 → -600 | 4.75 → 0 | exempt, 18A.1 |
| 23037 | 2023 | 180.25 → 0 | 600 (598) | 0 | 0 → 600 (598) | -419.75 → -600 (-598) | 12.40 → 7.65 | exempt, 18A.1 |
| 23038 | 2023 | 180.30 → 0 | 599.92 (598) | 0 | 0 → 599.92 (598) | -419.63 → -599.92 (-598) | 12.40 → 7.65 | exempt, 18A.1 |
| 23039 | 2023 | 257.15 → 0 | 270 | 0 | 0 → 270 | -12.85 → -270 | 4.75 → 0 | exempt, 18A/21A |
| 23040 | 2023 | 257.20 → 0 | 270 | 0 | 0 → 270 | -12.80 → -270 | 8.19 → 3.44 | exempt, 18A/21A |
| 23041 | 2023 | 257.25 → 0 | 269.97 (270) | 0 | 0 → 269.97 (270) | -12.72 → -269.97 (-270) | 8.19 → 3.44 | exempt, 18A/21A |
| 23042 | 2023 | 503.68 (504) | 1797.75 | 0 | 0 → 1797.75 | -1294.07 (-1293.75) |  | 18A/21A, reporting |
| 23043 | 2023 | 503.73 (504) | 1797.75 | 0 | 0 → 1797.75 | -1294.02 (-1293.75) |  | 18A/21A, reporting |
| 23044 | 2023 | 503.77 (504) | 1797.68 (1797.75) | 0 | 0 → 1797.68 (1797.75) | -1293.91 (-1293.75) |  | 18A/21A, reporting |
| 23045 | 2023 | 1610.43 (1611) | 0.08 (0.50) | 0 | 0 → 0.08 (0.50) | 1610.35 (1610.50) |  | 18A/21A, reporting |
| 23046 | 2023 | 1610.48 (1611) | 0 | 0 | 0 | 1610.48 (1611) |  | income limit |
| 23047 | 2023 | 1610.52 (1611) | 0 | 0 | 0 | 1610.52 (1611) |  | income limit |

### 2024 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 24001 | 2024 | 384.93 → 0 | 305.42 (307) | 79.51 → 0 | 0 → 305.42 (307) | 0 → -305.42 (-307) | 0 → 7.65 | exempt, 18A.1 |
| 24002 | 2024 | 384.98 (386) | 305.34 (303) | 79.63 (83) | 0 → 384.98 (386) | 0 |  | 18A.1, 18B, reporting |
| 24003 | 2024 | 416.17 → 0 | 156.25 → 0 | 0 | 0 | 0 |  | exempt, age |
| 24004 | 2024 | 416.21 (417) | 156.17 → 0 | 0 | 0 → 416.21 (417) | 0 |  | age, senior, reporting |
| 24005 | 2024 | 822.41 → 0 | 0 | 0 | 0 | 822.41 → 0 | 4.04 → 0 | exempt, income limit |
| 24006 | 2024 | 822.45 (823) | 0 | 0 | 0 | 822.45 (823) |  | income limit |
| 24007 | 2024 | 837.49 → 0 | 0 | 0 | 0 | 0 |  | exempt, income limit |
| 24008 | 2024 | 837.53 (837) | 0 | 0 | 0 → 837.53 (837) | 0 |  | income limit, senior, reporting |
| 24009 | 2024 | 852.57 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 24010 | 2024 | 852.61 (854) | 0 | 0 | 0 → 852.61 (854) | 0 |  | age, senior, reporting |
| 24011 | 2024 | 510.33 → 0 | 0 | 0 | 0 | 510.33 → 0 | 4.75 → 0 | exempt, income limit |
| 24012 | 2024 | 510.38 (512) | 0 | 0 | 0 | 510.38 (512) |  | income limit |
| 24013 | 2024 | 555.45 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 24014 | 2024 | 555.50 (557) | 0 | 0 | 0 → 555.50 (557) | 0 |  | age, senior, reporting |
| 24015 | 2024 | 384.93 → 0 | 0 | 384.93 → 0 | 0 | 0 |  | exempt, separate |
| 24016 | 2024 | 384.98 (386) | 0 | 384.98 (386) | 0 → 384.98 (386) | 0 |  | separate, 18B, reporting |
| 24017 | 2024 | 337.43 → 0 | 0 | 337.43 → 0 | 0 | 0 |  | exempt, separate |
| 24018 | 2024 | 337.48 (338) | 0 | 337.48 (338) | 0 → 337.48 (338) | 0 |  | separate, 18B, senior, reporting |
| 24019 | 2024 | 536.93 → 0 | 0 | 0 | 0 | 536.93 → 0 | 4.04 → 0 | exempt, dependent |
| 24020 | 2024 | 536.98 (538) | 0 | 0 | 0 | 536.98 (538) |  | dependent |
| 24021 | 2024 | 403.51 (405) | 270.23 (269) | 133.28 (136) | 0 → 403.51 (405) | 0 |  | 18A.1, 18B, reporting |
| 24022 | 2024 | 403.55 (405) | 270.15 (269) | 0 → 133.39 (136) | 0 → 403.55 (405) | 133.39 → 0 | 11.69 → 999 | 18A.1, 18B, earnings and AGI at guideline |
| 24023 | 2024 | 403.59 (405) | 270.08 (269) | 0 | 0 → 270.08 (269) | 133.51 (136) |  | 18A.1, reporting |
| 24024 | 2024 | 486.10 (485) | 0 | 0 → 100 | 0 → 100 | 486.10 → 386.10 (385) | 4.75 → -0.25 | separate, 18B |
| 24025 | 2024 | 486.15 (485) | 0 | 0 → 100 | 0 → 100 | 486.15 → 386.15 (385) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 24026 | 2024 | 486.20 (485) | 0 | 0 | 0 | 486.20 (485) |  | separate |
| 24027 | 2024 | 550.28 (550) | 0.11 (2) | 0 | 0 → 0.11 (2) | 550.17 (548) |  | 18A.1, reporting |
| 24028 | 2024 | 550.32 (550) | 0.03 → 0 | 0 | 0 | 550.29 → 550.32 (550) | 12.40 → 4.75 | income limit |
| 24029 | 2024 | 550.37 (550) | 0 | 0 | 0 | 550.37 (550) |  | income limit |
| 24030 | 2024 | 673.47 → 0 | 0.05 (0) | 0 | 0 → 0.05 (0) | 673.41 → -0.05 (0) | 7.86 → 3.44 | exempt, 18A/21A |
| 24031 | 2024 | 673.51 → 0 | 0.02 → 0 | 0 | 0 | 673.49 → 0 | 7.86 → 0 | exempt, income limit |
| 24032 | 2024 | 673.55 → 0 | 0 | 0 | 0 | 673.55 → 0 | 4.04 → 0 | exempt, income limit |
| 24033 | 2024 | 117.27 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 117.27 → -154.91 (-155) | 4.75 → -7.65 | exempt, 18A.1, adult dependent |
| 24034 | 2024 | 117.31 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 117.31 → -154.91 (-155) | 4.75 → -7.65 | exempt, 18A.1, adult dependent |
| 24035 | 2024 | 117.36 → 0 | 0 | 0 | 0 | 117.36 → 0 | 4.75 → 0 | exempt, investment limit |
| 24036 | 2024 | 200.63 → 0 | 632 | 0 | 0 → 632 | -431.37 → -632 | 4.75 → 0 | exempt, 18A.1 |
| 24037 | 2024 | 200.68 → 0 | 632 | 0 | 0 → 632 | -431.32 → -632 | 12.40 → 7.65 | exempt, 18A.1 |
| 24038 | 2024 | 200.72 → 0 | 631.92 (632) | 0 | 0 → 631.92 (632) | -431.20 → -631.92 (-632) | 12.40 → 7.65 | exempt, 18A.1 |
| 24039 | 2024 | 289.45 → 0 | 289.45 → 284.40 | 0 | 0 → 284.40 | 0 → -284.40 |  | exempt, 18A/21A |
| 24040 | 2024 | 289.50 → 0 | 289.50 → 284.40 (283.50) | 0 | 0 → 284.40 (283.50) | 0 → -284.40 (-283.50) | 0 → 3.44 | exempt, 18A/21A |
| 24041 | 2024 | 289.55 → 0 | 289.55 → 284.37 (283.50) | 0 | 0 → 284.37 (283.50) | 0 → -284.37 (-283.50) | 0 → 3.44 | exempt, 18A/21A |
| 24042 | 2024 | 549.28 (550) | 1895.85 | 0 | 0 → 1895.85 | -1346.57 (-1345.85) |  | 18A/21A, reporting |
| 24043 | 2024 | 549.33 (550) | 1895.85 | 0 | 0 → 1895.85 | -1346.52 (-1345.85) |  | 18A/21A, reporting |
| 24044 | 2024 | 549.37 (550) | 1895.78 (1895.85) | 0 | 0 → 1895.78 (1895.85) | -1346.41 (-1345.85) |  | 18A/21A, reporting |
| 24045 | 2024 | 1716.07 (1716) | 0.10 (1.50) | 0 | 0 → 0.10 (1.50) | 1715.97 (1714.50) |  | 18A/21A, reporting |
| 24046 | 2024 | 1716.12 (1716) | 0.02 → 0 | 0 | 0 | 1716.10 → 1716.12 (1716) | 12.74 → 4.75 | income limit |
| 24047 | 2024 | 1716.16 (1716) | 0 | 0 | 0 | 1716.16 (1716) |  | income limit |

### 2025 boundaries

| ID | Year | Tax before credits | EIC | Poverty | Total credits | Net tax | Rate change | Reason |
|---:|---:|---:|---:|---:|---:|---:|---|---|
| 25001 | 2025 | 384.45 → 0 | 256.63 (258) | 0 | 0 → 256.63 (258) | 127.82 → -256.63 (-258) | 12.40 → 7.65 | exempt, 18A.1 |
| 25002 | 2025 | 384.50 (386) | 256.55 (255) | 0 | 0 → 256.55 (255) | 127.95 (131) |  | 18A.1, reporting |
| 25003 | 2025 | 431.95 → 0 | 103.63 → 0 | 0 | 0 | 0 |  | exempt, age |
| 25004 | 2025 | 432 (433) | 103.55 → 0 | 0 | 0 → 432 (433) | 0 |  | age, senior, reporting |
| 25005 | 2025 | 821.45 → 0 | 0 | 0 | 0 | 821.45 → 0 | 4.75 → 0 | exempt, income limit |
| 25006 | 2025 | 821.50 (823) | 0 | 0 | 0 | 821.50 (823) |  | income limit |
| 25007 | 2025 | 849.95 → 0 | 0 | 0 | 0 | 0 |  | exempt, income limit |
| 25008 | 2025 | 850 (851) | 0 | 0 | 0 → 850 (851) | 0 |  | income limit, senior, reporting |
| 25009 | 2025 | 878.45 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 25010 | 2025 | 878.50 (880) | 0 | 0 | 0 → 878.50 (880) | 0 |  | age, senior, reporting |
| 25011 | 2025 | 447.39 → 0 | 0 | 0 | 0 | 447.39 → 0 | 4.75 → 0 | exempt, income limit |
| 25012 | 2025 | 447.44 (447) | 0 | 0 | 0 | 447.44 (447) |  | income limit |
| 25013 | 2025 | 494.89 → 0 | 0 | 0 | 0 | 0 |  | exempt, age |
| 25014 | 2025 | 494.94 (495) | 0 | 0 | 0 → 494.94 (495) | 0 |  | age, senior, reporting |
| 25015 | 2025 | 384.45 → 0 | 0 | 0 | 0 | 384.45 → 0 | 4.75 → 0 | exempt, separate |
| 25016 | 2025 | 384.50 (386) | 0 | 0 | 0 | 384.50 (386) |  | separate |
| 25017 | 2025 | 336.95 → 0 | 0 | 0 | 0 | 0 |  | exempt, separate |
| 25018 | 2025 | 337 (338) | 0 | 0 | 0 → 337 (338) | 0 |  | separate, senior, reporting |
| 25019 | 2025 | 536.45 → 0 | 0 | 0 | 0 | 536.45 → 0 | 4.75 → 0 | exempt, dependent |
| 25020 | 2025 | 536.50 (538) | 0 | 0 | 0 | 536.50 (538) |  | dependent |
| 25021 | 2025 | 379.70 → 0 | 264.28 (266) | 115.42 → 0 | 0 → 264.28 (266) | 0 → -264.28 (-266) | 0 → 7.65 | exempt, 18A.1 |
| 25022 | 2025 | 379.75 → 0 | 264.20 (262) | 0 | 0 → 264.20 (262) | 115.55 → -264.20 (-262) | 12.40 → 7.65 | exempt, 18A.1, 18B equality |
| 25023 | 2025 | 379.80 → 0 | 264.13 (262) | 0 | 0 → 264.13 (262) | 115.67 → -264.13 (-262) | 12.40 → 7.65 | exempt, 18A.1 |
| 25024 | 2025 | 488.95 (488) | 0 | 0 → 100 | 0 → 100 | 488.95 → 388.95 (388) | 4.75 → -0.25 | separate, 18B |
| 25025 | 2025 | 489 (490) | 0 | 0 → 100 | 0 → 100 | 489 → 389 (390) | 4.75 → 999 | separate, 18B, AGI at guideline |
| 25026 | 2025 | 489.05 (490) | 0 | 0 | 0 | 489.05 (490) |  | separate |
| 25027 | 2025 | 543.77 (545) | 0.05 (0) | 0 | 0 → 0.05 (0) | 543.72 (545) |  | 18A.1, reporting |
| 25028 | 2025 | 543.82 (545) | 0 | 0 | 0 | 543.82 (545) |  | income limit |
| 25029 | 2025 | 543.86 (545) | 0 | 0 | 0 | 543.86 (545) |  | income limit |
| 25030 | 2025 | 570.37 → 0 | 0.03 → 0.02 (0.45) | 0 | 0 → 0.02 (0.45) | 570.34 → -0.02 (-0.45) | 8.57 → 3.44 | exempt, 18A/21A |
| 25031 | 2025 | 570.42 → 0 | 0 | 0 | 0 | 570.42 → 0 | 4.75 → 0 | exempt, income limit |
| 25032 | 2025 | 570.46 → 0 | 0 | 0 | 0 | 570.46 → 0 | 4.75 → 0 | exempt, income limit |
| 25033 | 2025 | 17.48 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 17.48 → -154.91 (-155) | 2 → -7.65 | exempt, 18A.1, adult dependent |
| 25034 | 2025 | 17.50 → 0 | 0 → 154.91 (155) | 0 | 0 → 154.91 (155) | 17.50 → -154.91 (-155) | 2 → -7.65 | exempt, 18A.1, adult dependent |
| 25035 | 2025 | 17.52 → 0 | 0 | 0 | 0 | 17.52 → 0 | 2 → 0 | exempt, investment limit |
| 25036 | 2025 | 140.78 → 0 | 649 | 0 | 0 → 649 | -508.22 → -649 | 4.75 → 0 | exempt, 18A.1 |
| 25037 | 2025 | 140.83 → 0 | 649 | 0 | 0 → 649 | -508.17 → -649 | 12.40 → 7.65 | exempt, 18A.1 |
| 25038 | 2025 | 140.87 → 0 | 648.92 (649) | 0 | 0 → 648.92 (649) | -508.05 → -648.92 (-649) | 12.40 → 7.65 | exempt, 18A.1 |
| 25039 | 2025 | 167.38 → 0 | 292.05 | 0 | 0 → 292.05 | -124.67 → -292.05 | 4.75 → 0 | exempt, 18A/21A |
| 25040 | 2025 | 167.43 → 0 | 292.05 | 0 | 0 → 292.05 | -124.62 → -292.05 | 8.19 → 3.44 | exempt, 18A/21A |
| 25041 | 2025 | 167.47 → 0 | 292.02 (292.05) | 0 | 0 → 292.02 (292.05) | -124.54 → -292.02 (-292.05) | 8.19 → 3.44 | exempt, 18A/21A |
| 25042 | 2025 | 434.33 → 0 | 1947.60 | 0 | 0 → 1947.60 | -1513.27 → -1947.60 | 4.75 → 0 | exempt, 18A/21A |
| 25043 | 2025 | 434.38 → 0 | 1947.60 (1945.80) | 0 | 0 → 1947.60 (1945.80) | -1513.22 → -1947.60 (-1945.80) | 11.94 → 7.19 | exempt, 18A/21A |
| 25044 | 2025 | 434.42 → 0 | 1947.53 (1945.80) | 0 | 0 → 1947.53 (1945.80) | -1513.11 → -1947.53 (-1945.80) | 11.94 → 7.19 | exempt, 18A/21A |
| 25045 | 2025 | 1720.82 (1720) | 0.07 (1.50) | 0 | 0 → 0.07 (1.50) | 1720.75 (1718.50) |  | 18A/21A, reporting |
| 25046 | 2025 | 1720.87 (1720) | 0 | 0 | 0 | 1720.87 (1720) |  | income limit |
| 25047 | 2025 | 1720.91 (1720) | 0 | 0 | 0 | 1720.91 (1720) |  | income limit |
