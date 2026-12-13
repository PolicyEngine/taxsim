# Local variables that may be read before they are set

From `gfortran-14 -O1 -Wuninitialized -Wmaybe-uninitialized` on the 2026120313 source.
"is" = the compiler is sure; "may be" = on some paths. Each one can make results depend on
memory left over from earlier records or routines. `tools/uninit_check.sh` (run in CI) fails
when a test case changes with zero-initialized locals.

Already found to affect results: `watax` (`statax`, WA stale WFTC, PR #8), `law87` `busallow`
(pre-2021 business income, PR #11), `ortax22` `extnd27` (PR #3), `mitax21` `ibyr`/`penpct`.

| File | Routine | Variable | Compiler |
|---|---|---|---|
| 00util.for | tablk | `num` | may be |
| 00util.for | tablk2 | `__result_tablk2` | may be |
| 00util.for | tablk2 | `num` | may be |
| 00util.for | tablk3 | `__result_tablk3` | may be |
| 00util.for | tablk3 | `num` | may be |
| 00util.for | tablki | `__result_tablki` | may be |
| 01al.for | altax | `law2` | may be |
| 03az.for | aztax77 | `deduc` | may be |
| 04ar77.for | artax77 | `statxj` | may be |
| 04ar77.for | artax77 | `statxs` | may be |
| 05ca.for | catax21 | `excl` | may be |
| 05ca.for | catax21 | `phaded` | may be |
| 05ca.for | catax21 | `phase` | may be |
| 05ca.for | catax77 | `disqy` | may be |
| 05ca.for | catax77 | `excl` | may be |
| 05ca.for | catax77 | `excrd` | may be |
| 05ca.for | catax77 | `phaded` | may be |
| 06co.for | cotax22 | `agix` | may be |
| 06co.for | cotax22 | `fat5pc` | may be |
| 06co.for | cotax22 | `fatregpc` | may be |
| 06co.for | cotax77 | `chcare` | may be |
| 06co.for | cotax77 | `mrh` | may be |
| 06co.for | cotax77 | `shcred` | may be |
| 06co.for | cotax77 | `ssat` | may be |
| 07ct77.for | cttab | `rt` | may be |
| 08de77.for | detax77 | `pcrd` | may be |
| 08de77.for | detax77 | `stdaddh` | may be |
| 08de77.for | detax77 | `stdx` | may be |
| 09dc.for | dctax24 | `xbrmindep` | may be |
| 09dc.for | dctax77 | `dedexh` | may be |
| 09dc.for | dctax77 | `dedexw` | may be |
| 09dc.for | dctax77 | `hloss` | may be |
| 09dc.for | dctax77 | `wloss` | may be |
| 09dc.for | dctax77 | `xbrmindep` | may be |
| 11ga.for | gatax77 | `rtmaxs` | may be |
| 11ga.for | gatax77 | `rtmaxt` | may be |
| 12hi.for | hitax77 | `credno` | is |
| 13id.for | idtax22 | `chcrded` | may be |
| 16ia.for | iatax77 | `dedh` | may be |
| 16ia.for | iatax77 | `dedw` | may be |
| 16ia.for | iatax77 | `fedded` | may be |
| 17ks.for | kstax77 | `exemps` | may be |
| 18ky.for | kytax77 | `taxcmb` | may be |
| 19la.for | latax21 | `chcrnoref` | may be |
| 19la.for | law24 | `cgrate` | may be |
| 19la.for | law24 | `law` | may be |
| 19la.for | law24 | `xmp` | may be |
| 21md.for | mdtax77 | `fagim` | may be |
| 22ma.for | matax22 | `dxl20` | may be |
| 22ma.for | matax22 | `licrr` | may be |
| 22ma.for | matax22 | `ntsr` | may be |
| 22ma.for | matax77 | `licrr` | may be |
| 22ma.for | matax77 | `ntsr` | may be |
| 23mi.for | mitax21 | `ibyr` | is |
| 23mi.for | mitax21 | `penpct` | may be |
| 23mi.for | mitax21 | `proptax` | may be |
| 24mn.for | mntax77 | `ph13` | may be |
| 28ne.for | netax24 | `ssbded` | may be |
| 28ne.for | netax77 | `agdiff` | may be |
| 33ny.for | nytax22 | `chcrlim` | may be |
| 33ny.for | nytax22 | `hcred` | may be |
| 33ny77.for | nytax22x | `topup` | may be |
| 33ny77.for | nytax23 | `topup` | may be |
| 33ny77.for | nytax77 | `chr` | may be |
| 34nc.for | nctax77 | `fedphl` | may be |
| 34nc.for | nctax77 | `yh` | may be |
| 34nc.for | nctax77 | `yw` | may be |
| 38or.for | ortax22 | `extnd27` | is |
| 40ri.for | ritax22 | `adf` | may be |
| 40ri.for | ritax77 | `subs` | may be |
| 40ri.for | ritax77 | `subt` | may be |
| 40ri.for | ritax77 | `tax25` | may be |
| 40ri.for | ritax77 | `tax50` | may be |
| 45ut.for | uttax77 | `xl14` | may be |
| 47va.for | vatax77 | `x14` | may be |
| 49wv.for | wvtax77 | `fcp` | may be |
| 50wi77.for | witab | `num` | may be |
| eitcr.for | eitcr | `ymaxa` | may be |
| itablt.for | itablt | `__result_itablt` | may be |
| law79.for | law79 | `cgtx2` | may be |
| law79.for | law79 | `regtx1` | may be |
| law87.for | law87 | `almspr` | may be |
| law87.for | law87 | `amtsp` | may be |
| law87.for | law87 | `busallow` | may be |
| law87.for | law87 | `cgrat1` | may be |
| law87.for | law87 | `cgrate` | may be |
| law87.for | law87 | `chcmax` | may be |
| law87.for | law87 | `cphase` | may be |
| law87.for | law87 | `exds` | may be |
| law87.for | law87 | `ideps` | may be |
| law87.for | law87 | `phasa` | may be |
| law87.for | law87 | `r` | may be |
| law87.for | law87 | `ssmtax` | may be |
| law87.for | law87 | `topbrk` | may be |
| law87.for | law87 | `xlin10` | may be |
| misc.for | eblf | `law` | may be |
| tax01.for | tax01 | `bpng` | may be |
| tax01.for | tax01 | `topbrk` | may be |
| tminus.for | tminus | `ii` | may be |
