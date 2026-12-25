# TAXSIM history: federal, state, web and sales tax files

This branch holds 654 dated source files (424 different) from TAXSIM's home directory at NBER, June 25, 1999 to February 28, 2026. A working program needs one federal, one state, one web calculator and one sales tax file. We don't know for certain which files ran together, and NBER may never have offered some of them to users.

Most files here drop the date from their names, so each file's changes show as a history. `manifest.tsv` gives the original names. `stat/stat15a.for`, dated April 12, 2016, has a block of 65,536 empty bytes. It came to us that way.

We removed a random number routine, `ran2`, from four files: `fed/fed00c.for` dated May 12, 2000, and `fed/fed00d.for` dated January 24, 2001, January 30, 2001 and July 17, 2007. It appears to come from the book *Numerical Recipes*, which has its own copyright. A comment marks the place, and a program built from those files needs a replacement. For them, `manifest.tsv` gives the SHA-256 of the original file and of the file here.

Commit dates are the dates of the files, and commits name Daniel Feenberg as author. PolicyEngine imported them in December 2026 from files Daniel Feenberg sent us. `manifest.tsv` lists each file with its original name, date and SHA-256.

## Copyright and license

Daniel Feenberg wrote the TAXSIM code with Andy Mitrusi, Inna Shapiro and others, and the National Bureau of Economic Research (NBER) and Daniel Feenberg hold copyright on it. PolicyEngine publishes these files with Daniel Feenberg's permission.

**No open-source license applies yet (all rights reserved).** You may read the code here, but you may not copy, modify or redistribute it until NBER and Daniel Feenberg add a license. NBER and Daniel Feenberg keep every right they had before.

## Related branches

- [`main`](https://github.com/PolicyEngine/taxsim/tree/main): current code.
- [`history/taxsimtest`](https://github.com/PolicyEngine/taxsim/tree/history/taxsimtest): complete programs, January 2023 to December 2026. The current code on `main` starts from a copy compiled the same day as the last one.
- [`history/ftp`](https://github.com/PolicyEngine/taxsim/tree/history/ftp): complete programs from NBER's ftp server, June 2009 to September 2021.
- [`history/parts`](https://github.com/PolicyEngine/taxsim/tree/history/parts): federal, state, web calculator and sales tax files, June 1999 to February 2026.
- [`history/web`](https://github.com/PolicyEngine/taxsim/tree/history/web): the same kinds of files from NBER's web server, January 2009 to February 2026.
