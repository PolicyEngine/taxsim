# Wisconsin after the Schedule I adjustment

Run each [synthetic case](wi-business-loss.csv) separately. Amounts in
dollars use TAXSIM's continuous tax rates and other modeled deductions.
Assume a deductible current Schedule C loss and no carryovers.

| ID | Federal AGI (v10) | Wisconsin income (v32) | State EIC (v39) | State tax (siitax) |
|---:|---:|---:|---:|---:|
| 504 | 120,000 | 20,000 | 173.12 | −131.77 |
| 20 | 40,000 | −10,000 | 0 | 0 |
| 3101 | 64,000 | 10,000 | 0 | 0 |

[Schedule I instructions, 2025 §6](https://www.revenue.wi.gov/TaxForms2025/2025-ScheduleI-Inst.pdf#page=6)
and [2023 §7](https://www.revenue.wi.gov/TaxForms2023/2023-ScheduleI-Inst.pdf#page=6)
say “The excess business loss limitation does not apply for Wisconsin.”
Remove the federal adjustments of $100,000, $50,000 and $50,000,
respectively, on the state return.

* **504**. [2025 Form 1 instructions, line 30](https://www.revenue.wi.gov/TaxForms2025/2025-Form1-Inst.pdf#page=26)
  require taxpayers to “complete Part III of Schedule I to show your
  recomputed federal earned income credit for Wisconsin purposes.”
  [IRS Worksheet B](https://www.irs.gov/pub/irs-prior/i1040gi--2025.pdf#page=47)
  includes the loss. Earned income and Wisconsin-adjusted AGI are both
  $20,000. With one qualifying child, 4% of
  [the $4,328 credit](https://www.irs.gov/pub/irs-prior/p596--2025.pdf#page=32)
  reduces $41.35 of tax to −$131.77. The actual federal EIC stays zero.
* **20**. [2025 Form 1, line 7](https://www.revenue.wi.gov/TaxForms2025/2025-Form1.pdf#page=1)
  says “Subtract line 6 from line 5. This is your Wisconsin income.”
  Line 9 says “If line 8 is larger than line 7, fill in 0”.
  Report the signed loss on line 7. Taxable income, tax and credits are zero.
* **3101**. Assume the private pension qualifies.
  [2023 Schedule SB instructions, line 16](https://www.revenue.wi.gov/TaxForms2023/2023-ScheduleSB-Inst.pdf#page=7)
  specify “65 years of age or older” and “less than $15,000 ($30,000
  if married filing a joint return)”. Subtract the full $4,000 from
  $14,000. Each eligible spouse has a separate $5,000 cap.
