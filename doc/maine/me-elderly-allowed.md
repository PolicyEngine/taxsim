# Federal elderly credit allowed and Maine (1989–2015) · [#380](https://github.com/PolicyEngine/taxsim/issues/380)

## Summary

Under 36 M.R.S. § 5219-A, Maine's elderly credit for 1989–2015 is 20% of the federal Credit for the Elderly or the Disabled **allowed** under IRC §§ 22 and 26 (not the tentative Schedule R amount before tax-liability and AMT limits).

### Implementation

- **Shared slot `c(240)` (`eldallow`):** Added `eldallow` at `common /newshr/` slot `240` across `src/law60.for`, `src/law79.for`, `src/law87.for`, and `src/19la.for` (aligned with `c(239)` `busraw`, `c(241)` unused, and `c(242:244)` `propsd/autosd/baseage`).
- **`eldschr(d, lawyr, agi, ssagi, room)` (`src/law60.for`):** Computes the allowed federal Schedule R credit capped by the tax-year credit limit worksheet (`room`) after prior nonrefundable credits and applicable IRC § 26 / AMT rules. Consistent with TAXSIM's federal `c(54)` lived-together MFS convention (IRC § 22(e)(1)), married-filing-separately returns (`d(2) = 3` or `6`) receive `$0`.
- **Maine clean federal pass (`src/tcalc2.for`, `meschedr` in `src/20me.for`):** When Maine 1989–2015 elderly returns (`meschedr(d, lawst)`) run the federal pass, `tcalc2` strips TAXSIM's `$0.001` CLI dividend increment from `clean(12)` (and `clean(176)` when equal or `opt 86 <= 0`) and sets `ispuf = .true.` for that `nlaw_salt` call (restored immediately before `statax`), preventing the artificial mill from crossing credit/AMT cutoffs or being double-subtracted by `law87`/`invint`/`20me`.
- **Maine credit (`src/20me.for`):** Uses `0.20 * fed(240)` in 1989–2015 (`meschedr` skips duplicate `.001` removal in `meagi`).

### Regression Coverage

- `tests/cases/me-elderly-allowed.csv` (22 rows)
- `tests/cases/me-schedule-r.csv` (45 rows)
- `tests/cases/me-elderly-review-v2.csv` (22 rows: cancellation ties, 2012 AMT gain cutoff, 2001–02 AMT 10% gain cap, 1997 Form 2441 `careagi` no double-mill, `opt 86=1` `clean(176)`, and MFS lived-together `$0` convention)
