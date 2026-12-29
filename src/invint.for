c Marker added to gross CSV dividends, before any federal
c suppression by option 49. Replays retain the row's option 30.
      double precision function divmk()
      implicit none
      double precision dummy,extnd
      common /psubr/ dummy(13),extnd(0:100)
      divmk=.001d0
      if(extnd(30).ge.1d0) divmk=0d0
      end

c Upper bound for both section 163(d) limits. Assume positive
c otherprop is portfolio income (e.g. royalties or nonqualified
c dividends). Passive rents may get too much, but never more
c interest than the previous uncapped deduction.
      double precision function portprop(d,lawyr)
      implicit double precision (a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      prop=d(79)
c Option 89 folds business income into otherprop. Option 86
c replaces Schedule E in law87 and law24.
      if(extnd(89).gt.0.and.int(extnd(49)).ne.79)
     &   prop=prop-d(211)-d(212)
      if(lawyr.ge.1987.and.extnd(86).gt.0) prop=d(142)
      portprop=max(0d0,prop)
      end

c Form 4952 investment income before expenses, 1987 onward.
c No election to tax net capital gain (1993+) or qualified
c dividends (2003+) at ordinary rates. No prior-year input
c for interest carried forward under section 163(d)(2).
      double precision function form4952income(d,lawyr,divo,fullcg)
      implicit none
      double precision divmk
      integer lawyr
      double precision d(255),divo,fullcg,divs,gain,portprop
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
c Remove taxsim's dividend offset before testing the limit.
      divs=max(0d0,d(12)-merge(0d0,divmk(),ispuf))
      if(lawyr.ge.2003) divs=divo
c Lines 4d-f. Long-term losses can absorb short-term gains,
c but a net loss cannot offset interest or dividends.
      gain=max(0d0,fullcg)
      if(lawyr.ge.1993) gain=max(0d0,min(d(68),fullcg))
      form4952income=max(0d0,d(14)+divs+gain+portprop(d,lawyr))
      end

c Pre-1987 section 163(d). Use taxable dividends and interest
c after the exclusion (combined in 1981), and net short-term
c gain. Assume portfolio debt with no grandfathered terms.
      double precision function pre87income(d,divall,ints,lawyr)
      implicit none
      integer lawyr
      double precision d(255),divall,ints,portprop
c law60 and law79 already stripped the CLI dividend offset.
      pre87income=max(0d0,ints+max(0d0,divall)
     &               +max(0d0,d(68))+portprop(d,lawyr)-d(63))
      end
