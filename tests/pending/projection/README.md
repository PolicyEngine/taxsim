# Projected exemptions (#233, item 2)

These synthetic returns isolate the count in `c(68)`. Dividing a person
count by the inflation factor understates the projected exemption. In
some cases a property payment in the wrong year's dollars used to
offset that error. Keep the payment in law-year dollars.

The expected files give the targeted field in projected dollars, with
TAXSIM's continuous rates and $0.001 dividend. From `xndxa` in
[`misc.for`](../../../src/misc.for), F is 3.10173 / 3.01137 for
option 79 = 1 and that ratio times 1.03 for 2. Use the double-precision
constants from the standard build. For example, the $4,000 exemption
on Indiana row 30076 leaves $68,756.375142 before rounding.
Keep the number of people unchanged when applying the 2025 rules.
IDs 12 and 28 correspond to the active projected cases. IDs 23000–30999
come from the projection sweep and higher IDs from the branch comparison.

## Illinois

The [2025 IL-1040 instructions](https://tax.illinois.gov/forms/incometax/currentyear/individual/il-1040-instr/what-is-new.html)
say “The personal exemption amount for tax year 2025 is $2,850.”
[Step 4](https://tax.illinois.gov/forms/incometax/currentyear/individual/il-1040-instr/step-4---exemptions.html)
adds $1,000 for each filer age 65 or older.
[Schedule ICR, line 5](https://tax.illinois.gov/content/dam/soi/en/web/tax/forms/incometax/documents/currentyear/individual/il-1040-schedule-icr.pdf#page=1)
says “Compare Lines 3 and 4g, and enter the lesser amount here.”

Compute v37 as the smaller of 5% of property tax and 4.95% of
nonnegative wages plus the dividend less F times the exemptions.
For 24408 and 25112, $3,000.001 is below $2,850 × F, so no tax can
be offset. Main reported zero credit by dropping the payment. With
$12,000 paid on 23432 the correct ceiling is instead
4.95% × ($15,000.001 − $2,850 × F) = $597.19. A credit that wipes
out an overstated liability can still leave the right net tax.

## Indiana

[Income Tax Information Bulletin 117](https://secure.in.gov/dor/files/reference/ib117.pdf#page=2)
says “Any individual filing an Indiana tax return may claim a $1,000
exemption for themselves.” Count the spouse on joint returns and each
dependent, add $1,500 for a qualifying child and $1,000 per senior plus
$500 per senior below $40,000 in law-year income. Assume a separate
filer has no spousal exemption. The [homeowner deduction](https://www.in.gov/dor/i-am-a/individual/deductions/)
is limited to taxes paid, up to $2,500 or $1,250 if separate.

For v36 subtract F times the exemptions and the smaller of tax paid
and F times the deduction limit from wages plus the dividend. Floor
at zero. In row 12 the $1,000 payment exactly offset the missing
indexation of one $1,000 exemption before the payment was corrected.
The target is $30,000.001 − $1,000 × F − $1,000 = $27,969.99.
Row 28 has no payment and gives $28,969.99.
