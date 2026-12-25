# TAXSIM history: June 2009 to September 2021

This branch holds 160 complete copies of `taxsim.for` from NBER's ftp server, June 9, 2009 to September 20, 2021, one commit each. 19 repeat the copy before, so 141 are different.

From January 16, 2019 the tax code here stops changing. The two later edits only move the date after which the program says a newer version should be available. The federal and state files kept changing in those years: see `history/parts`.

Commit dates are the dates of the files, and commits name Daniel Feenberg as author. PolicyEngine imported them in December 2026 from files Daniel Feenberg sent us. `manifest.tsv` lists each file with its original name, date and SHA-256.

## Copyright and license

Daniel Feenberg wrote the TAXSIM code, and the National Bureau of Economic Research (NBER) and Daniel Feenberg hold copyright on it. PolicyEngine publishes these files with Daniel Feenberg's permission.

**No open-source license applies yet (all rights reserved).** You may read the code here, but you may not copy, modify or redistribute it until NBER and Daniel Feenberg add a license. NBER and Daniel Feenberg keep every right they had before.

## Related branches

- [`main`](https://github.com/PolicyEngine/taxsim/tree/main): current code.
- [`history/taxsimtest`](https://github.com/PolicyEngine/taxsim/tree/history/taxsimtest): complete programs, January 2023 to December 2026. The current code on `main` starts from a copy compiled the same day as the last one.
- [`history/ftp`](https://github.com/PolicyEngine/taxsim/tree/history/ftp): complete programs from NBER's ftp server, June 2009 to September 2021.
- [`history/parts`](https://github.com/PolicyEngine/taxsim/tree/history/parts): federal, state, web calculator and sales tax files, June 1999 to February 2026.
- [`history/web`](https://github.com/PolicyEngine/taxsim/tree/history/web): the same kinds of files from NBER's web server, January 2009 to February 2026.
