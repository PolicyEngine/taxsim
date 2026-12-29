
      block data blkfica
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      common/ himaxc/himax(1960:last)
      common/ tratec/trate(1960:last)
      common/ hratec/hrate(1960:last)
      common/stratec/strate(1960:last)
      common/shratec/shrate(1960:last)
      double precision ndcredit
      logical ndtrial,nduse
      common/ndse/ndcredit,ndtrial,nduse

      data ndtrial,nduse/2*.false./
c Medicare had its own ceiling in 1991-93. Zero means no limit.
      data himax/
     6   4800d0,  4800d0,  4800d0,  4800d0,  4800d0,
     6   4800d0,  6600d0,  6600d0,  7800d0,  7800d0,
     7   7800d0,  7800d0,  9000d0, 10800d0, 13200d0,
     7  14100d0, 15300d0, 16500d0, 17700d0, 22900d0,
     8  25900d0, 29700d0, 32400d0, 35700d0, 37800d0,
     8  39600d0, 42000d0, 43800d0, 45000d0, 48000d0,
     9  51300d0,125000d0,130200d0,135000d0,33*0d0/

c trate includes employee OASDI and HI, net of the 1984 credit
c and the 2011-12 holiday. hrate is the HI component.
c SSA historical rates, notes a and c (employee and SE credits)
c https://www.ssa.gov/oact/progdata/taxRates.html
      data trate/
     6  .03000d0, .03000d0, .03125d0, .03625d0, .03625d0,
     6  .03625d0, .04200d0, .04400d0, .04400d0, .04800d0,
     7  .04800d0, .05200d0, .05200d0, .05850d0, .05850d0,
     7  .05850d0, .05850d0, .05850d0, .06050d0, .06130d0,
     8  .06130d0, .06650d0, .06700d0, .06700d0, .06700d0,
     8  .07050d0, .07150d0, .07150d0, .07510d0, .07510d0,
     9 21*.07650d0,2*.05650d0,14*.07650d0/

      data hrate/
     6  .00000d0, .00000d0, .00000d0, .00000d0, .00000d0,
     6  .00000d0, .00350d0, .00500d0, .00600d0, .00600d0,
     7  .00600d0, .00600d0, .00600d0, .01000d0, .00900d0,
     7  .00900d0, .00900d0, .00900d0, .01000d0, .01050d0,
     8  .01050d0, .01300d0, .01300d0, .01300d0, .01300d0,
     8  .01350d0, .01450d0, .01450d0, .01450d0, .01450d0,
     9 37*.01450d0/

c strate includes self-employment OASDI and HI, net of credits
c of 2.7% in 1984, 2.3% in 1985 and 2% in 1986-89, and the
c 2011-12 holiday. shrate is the HI component.
      data strate/
     6 .04500d0, .04500d0, .04700d0, .05400d0, .05400d0,
     6 .05400d0, .06150d0, .06400d0, .06400d0, .06900d0,
     7 .06900d0, .07500d0, .07500d0, .08000d0, .07900d0,
     7 .07900d0, .07900d0, .07900d0, .08100d0, .08100d0,
     8 .08100d0, .09300d0, .09350d0, .09350d0, .11300d0,
     8 .11800d0, .12300d0, .12300d0, .13020d0, .13020d0,
     9 21*.15300d0,2*.13300d0,14*.15300d0/
                                                         
      data shrate/
     6  .00000d0, .00000d0, .00000d0, .00000d0, .00000d0,
     6  .00000d0, .00350d0, .00500d0, .00600d0, .00600d0,
     7  .00600d0, .00600d0, .00600d0, .01000d0, .00900d0,
     7  .00900d0, .00900d0, .00900d0, .01000d0, .01050d0,
     8  .01050d0, .01300d0, .01300d0, .01300d0, .02600d0,
     8  .02700d0, .02900d0, .02900d0, .02900d0, .02900d0,
     9 37*.02900d0/

      end 
