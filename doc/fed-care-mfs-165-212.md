# Federal and state care credits and separate returns

Refs #165, #212 and #238. The [238 cases](../tests/cases/fed-care-mfs-165-212.csv)
use a fresh build of `91994e2d` as the baseline. Option 30 enables option 88.
Option 49 can omit dividends, and option 79 moves only the state year.

## Federal checks

* **Form 2441.** Under [§21(a), (d), (g)](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/html/USCODE-2023-title26-subtitleA-chap1-subchapA-partIV-subpartA-sec21.htm),
  option 88 takes one point per started $2,000. The rate on $2,100 drops
  from 21% to 20% just above $28,000 in [1987](https://www.irs.gov/pub/irs-prior/f2441--1987.pdf)–[2002](https://www.irs.gov/pub/irs-prior/f2441--2002.pdf)
  and $43,000 from [2003](https://www.irs.gov/pub/irs-prior/f2441--2003.pdf)
  through [2025](https://www.irs.gov/pub/irs-prior/f2441--2025.pdf) except
  [2021](https://www.irs.gov/pub/irs-prior/i2441--2021.pdf#page=7), when
  $125,001 gives 49% of $2,000. These steps already worked. Clean AGI
  removes the synthetic $0.001 via `agimill` and `eicdiv` once, including
  zero adjustment in 2001–02 or with option 49 set to 12. The default now
  follows both 2021 slopes to their floors at $185,000 and $440,000, while
  preserving `law24`'s stepped 2024–25 default (`tests/run.py`).
* **Earnings.** [Form 2441 lines 4–5](https://www.irs.gov/pub/irs-prior/i2441--2024.pdf#page=4)
  and [Pub. 503 p. 11](https://www.irs.gov/pub/irs-prior/p503--2024.pdf#page=11)
  use each spouse’s wages plus signed [Schedule SE](https://www.irs.gov/pub/irs-prior/f1040sse--2024.pdf)
  line 3 less the [§164(f) deduction](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/html/USCODE-2023-title26-subtitleA-chap1-subchapB-partVI-sec164.htm).
  The 92.35% factor belongs on line 4a. Below [$400 on line 4c](https://www.govinfo.gov/content/pkg/USCODE-2023-title26/html/USCODE-2023-title26-subtitleA-chap2-sec1402.htm)
  ordinary SE tax is zero. The existing calculation gives $420 with $100 profit.
* **Separate deductions.** [1970 instructions p. 4](https://www.irs.gov/pub/irs-prior/i1040--1970.pdf#page=4)
  exclude the extra allowance. At $2,000 with one dependent the basic $300
  beats 10% of wages. [1975 Form 2441 p. 2](https://www.irs.gov/pub/irs-prior/f2441--1975.pdf#page=2)
  already gives no deduction for ordinary separate returns ($1,300 standard).
  The separate zero brackets match Rev. Proc. [84-79](https://tile.loc.gov/storage-services/service/ll/uscode/uscode1982-02902/uscode1982-029026001/uscode1982-029026001.pdf#page=3)
  and [85-55](https://tile.loc.gov/storage-services/service/ll/uscode/uscode1982-03402/uscode1982-034026001/uscode1982-034026001.pdf#page=3)
  §4.02 and the line 34a worksheets for [1985](https://www.irs.gov/pub/irs-prior/i1040--1985.pdf#page=13)
  ($1,770) and [1986](https://www.irs.gov/pub/irs-prior/i1040--1986.pdf#page=13) ($1,835).
* **General credit.** [1976 Form 1040 lines 6d–e and 17](https://www.irs.gov/pub/irs-prior/f1040--1976.pdf)
  already cap the separate 2% alternative at $90. The $35 calculation excludes
  age and blindness ($36 single and $70 joint in cases 311–312).
  [1977](https://www.irs.gov/pub/irs-soi/77inar.pdf#page=277) and
  [1978](https://www.irs.gov/pub/irs-soi/78inar.pdf#page=252) Schedule TC
  line 5 counts all line 7 exemptions. Separate filers skip lines 6–9.
* **Phaseouts.** Both modes now use the [1997 worksheet](https://www.irs.gov/pub/irs-prior/i1040--1997.pdf#page=19).
  At $93,400, two $1,250 intervals above $90,900 leave $5,088. Option 88
  rounds up partial intervals ($2,500 for other statuses). At $156,901
  [2017](https://www.irs.gov/pub/irs-prior/i1040gi--2017.pdf#page=41) already
  gives $7,938 stepped and $8,099.87 smooth. [2021 Schedule 8812](https://www.irs.gov/pub/irs-prior/i1040s8--2021.pdf#page=4)
  already gives $2,850 at $77,500 with one 16-year-old under option 88
  ($50 × 3 reduction), versus $2,875 by default.

## State checks

| State | Result |
| --- | --- |
| AL | [Schedule OC](https://www.revenue.alabama.gov/wp-content/uploads/2025/01/24f40schocblk.pdf#page=6) has no individual care credit. Cleared `v38` without changing tax. |
| IA | Count [exemptions](https://www.legis.iowa.gov/docs/code/2024/422.12.pdf) and [care](https://www.legis.iowa.gov/docs/code/2024/422.12C.pdf) once (`v40` = $120 + 30% × $400 = $240; tax is unchanged). |
| VT | [Through 2000](https://ljfo.vermont.gov/assets/docs/publications/242b256e18/2003-Fiscal-Facts.pdf#page=33) federal liability already reflects care. In [2001–02](https://legislature.vermont.gov/Documents/2024/WorkGroups/Senate%20Finance/Reports%20and%20Resources/W~Vermont%20Legislative%20Joint%20Fiscal%20Office~2023%20Vermont%20Tax%20Expenditure%20Reviews~1-17-2023.pdf#page=39) apply 24% once ($72). The 50% alternative began in [2003](https://tax.vermont.gov/sites/tax/files/documents/2003leghighlights.pdf#page=4). These official histories substitute for unavailable 2002 IN-111/119 instructions. |
| CT | Already correct. A $12,000 exemption and 55% credit leave [$67.50 in 2023](https://portal.ct.gov/-/media/drs/forms/2023/income/ct-1040-tcs_1223.pdf#page=5) and [$45 in 2024](https://portal.ct.gov/-/media/drs/forms/2024/income/2024-ct-1040-instructions_1224.pdf#page=23). [Schedule 3](https://portal.ct.gov/-/media/drs/forms/2024/income/2024-ct-1040-instructions_1224.pdf#page=26) reduces $300 by 30% to $210. |
| KY | Already applies [2018 conformity](https://revenue.ky.gov/Forms/Form%20740%20Packet%20Instructions-2021.pdf#page=4) and [2441-K lines 3–12](https://revenue.ky.gov/Forms/2441-K-2021.pdf). 20% × 20% × $2,000 = $80. |
| ME | [§5124-C(1-A)](https://legislature.maine.gov/statutes/36/title36sec5124-C.html) already follows [Pub. 501 table 7](https://www.irs.gov/pub/irs-prior/p501--2024.pdf#page=25). $14,600 + $1,550 = $16,150. |
| ND | Already uses [ND-1 p. 8](https://www.tax.nd.gov/sites/www/files/documents/forms/individual/2024-iit/2024-form-nd-1-tax-tables-and-rates.pdf#page=8). 1.95% × ($105,400 − $39,375) = $1,287.49. |
| WI | [2021 Schedule SB line 12](https://www.revenue.wi.gov/TaxForms2021/2021-ScheduleSB-inst.pdf#page=7) already subtracts $500 after losses, leaving $49,500. [2025 Form 1 lines 16a–b](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-Inst.pdf#page=20) already cap combined credits at $150 on separate returns. |

## Existing snapshot audit

All 5 changed rows are listed by file stem and ID.

| Snapshot | IDs | Change |
| --- | --- | --- |
| `issue-1477` | 2, 3, 6, 7 | Only [Alabama](https://www.revenue.alabama.gov/wp-content/uploads/2022/06/21f40schocblk.pdf#page=6) `v38` falls from $4,000 to zero. |
| `fed-pep-option88-steps` | 107 | Joint AGI $181,801 now phases out $0.0424 using the published 1997 threshold. Tax rises $0.02 and `frate` becomes 37.53%. |

## Local verification

All 8 gates plus the `-finit-real=snan -ffpe-trap=invalid` check pass after
rebasing onto `91994e2d`: `build.sh`, `tests/run.py` (all 924 snapshot suites
and verbose/unit/property checks), `uninit_check.sh`, `-fcheck=bounds`,
`unittest`, `over_72 = 0`, `chmod 644`, and `rm -rf build`.
