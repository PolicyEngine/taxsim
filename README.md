# TAXSIM history: files from ishapiro.zip

This branch holds 165 dated source files from Inna Shapiro's directory at NBER, May 11, 1999 to February 2, 2023: 97 federal files and 68 state files and helpers. 57 of them are also in `history/parts`. There are no web calculator files and no separate sales tax files here.

`stat/stat98e.for`, dated December 14, 1999, holds the federal calculator and part of the state one. Two state routines, `statax` and `witab`, aren't in it. `stat/statest98.for` and `stat/statest99.for` are small programs that test the state calculator. `fed/fedtest.for` runs the federal calculator on a data file that isn't here.

Three files together hold every routine they call: `stat/statest99.for` dated November 1, 2000, `stat/stat99b.for` dated April 20, 2001 and `fed/fed01a.for` dated September 10, 2001. We don't know that NBER ran them together, and we haven't compiled any file here.

`stat/stat15a.for`, dated February 10, 2016, has a block of 65,536 empty bytes. It came to us that way.

Files here drop the date from their names, so each file's changes show as a history. `manifest.tsv` gives the original names.

We removed a random number routine, `ran2`, from three files: `stat/stat98e.for` dated December 14, 1999, `stat/stat98f.for` dated February 17, 2000, and `fed/fed00d.for` dated January 10, 2001. It appears to come from the book *Numerical Recipes*, which has its own copyright. A comment marks the place, and a program built from those files needs a replacement if it calls the routine. For them, `manifest.tsv` gives the SHA-256 of the original file and of the file here.

We left out `stat98karl.for`, a small test program that names a person.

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
