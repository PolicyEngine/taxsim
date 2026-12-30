# Tax forms and instructions as text, 2021 to 2025

The text of printed federal and state income tax forms, instructions and published tables, one folder for each state and year (`US` is the federal return). The first line of each file names the address of the PDF, the second its SHA-256. `pdftotext -layout` made the text, so the columns of tables stay in place and boxes and lines are missing.

Some state folders hold a form of a neighboring year under its own name, as the archive at https://taxsim.nber.org/historical_state_tax_forms/ does. Look at the year printed on the form before you use an amount.
