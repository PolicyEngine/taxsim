# Kentucky deduction elections

These seven cases track [#254](https://github.com/PolicyEngine/taxsim/issues/254).
The federal standard trial in [tcalc.for](../../../src/tcalc.for#L29-L55)
clears property tax and mortgage interest before Kentucky computes tax. The other trial
itemizes on both returns. The expected CSVs use independent elections and
assume deductible real estate tax and home mortgage interest.

Main is `43d41f7`. The head column applies to both `d10d4e7` of #342
and its round 4 revision. Rates use unrounded tax
changes and TAXSIM's display limits. Option 91 set to 1 disables subsequent
passes for the state tax deduction. The other rows use normal iteration.

## 1992 Kentucky real estate tax deduction

Seed 342, ID 7827 has $11,462 of AGI. Under
[KRS 141.081](https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=29067)
and [1992 Schedule A, line 6](https://www.irs.gov/pub/irs-prior/f1040sab--1992.pdf),
deducting $2,058 leaves $9,404 of taxable income. The $364.24 gross tax
less $60 of personal credits and a 25% low-income credit gives $228.18.
Main gives $287.04 and head gives $291.54. Adding `opt2,opt2v` set to
`51,3` preserves the property tax and gives $228.18 at the same AGI.

## 2003 Kentucky tax at $10,000

| ID | Output | Main | Head | Law |
|---|---|---:|---:|---:|
| 300, 307 | siitax | $117.00 | $135.10 | $78.00 |
| 300, 307 | v36 | $5,920 | $8,170 | $5,920 |
| 300, 307 | v41 | 5% | 6% | 5% |
| 300, 307 | srate | 3.75% | −99% | 999% |

[KRS 141.081](https://apps.legislature.ky.gov/LAW/STATUTES/statute.aspx?id=29067)
allows a Kentucky deduction election. The
[2003 Schedule A instructions, p. 15](https://revenue.ky.gov/Forms/2003_42a740i.pdf#page=15)
confirm that a federal standard filer may itemize in Kentucky. Deducting
$4,080 leaves $5,920 taxable. Under
[KRS 141.020(2)–(3)](https://apps.legislature.ky.gov/law/acts/05RS/documents/0168.pdf#page=8)
and [KRS 141.066(2)(c)](https://apps.legislature.ky.gov/law/Statutes/statute.aspx?id=49188#page=2),
tax is ($176 − $20) × 50% = $78. With $1 more wages the credit falls to
25%, giving ($176.05 − $20) × 75% = $117.0375. The rate exceeds 999%.

## 1997 federal tax at $5,000

| ID | Output | Main | Head | Law |
|---|---|---:|---:|---:|
| 4, 9 | fiitax / siitax | $0 / $0 | $0 / $0 | $0 / $0 |
| 4, 9 | frate / srate | 0% / 0% | 999% / 999% | 0% / 999% |
| 34 | fiitax / siitax | $0 / $0 | $7.50 / $17 | $0 / $17 |
| 39 | fiitax / siitax | $0 / $0 | $4.95 / $17 | $0 / $17 |
| 34 | frate / srate | 0% / 0% | 15% / 1% | 0% / 1% |
| 39 | frate / srate | 0% / 0% | 14.85% / 1% | 0% / 1% |

Under [IRC §63(b)](https://www.govinfo.gov/content/pkg/USCODE-1997-title26/pdf/USCODE-1997-title26-subtitleA-chap1-subchapB-partI-sec63.pdf)
and §151, the $4,150 standard deduction and $2,650 exemption leave zero
taxable income throughout ([1997 Form 1040, lines 35–38](https://www.irs.gov/pub/irs-prior/f1040--1997.pdf#page=2)).
Kentucky allows its own election under
[1998 Kentucky Acts ch. 1, §§1–3, applicable to 1997](https://apps.legislature.ky.gov/law/acts/98RS/actsmas.pdf#page=2)
and KRS 141.081. At $5,000 the low-income credit covers all tax. At
$5,000.01 the $2,300 mortgage deduction leaves $2,700.01 taxable, so
Kentucky tax is ($2,700.01 × 2% − $20) × 50% = $17.0001. The first
cent crosses the credit boundary. The following cent faces a 1% rate.
