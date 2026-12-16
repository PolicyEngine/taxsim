

      subroutine tcalc(d,lawyr)
      implicit double precision(a-h,o-z)
      dimension d(255),ds(255)
      dimension cstd(255),citm(255),ststd(25),stitm(25)
      common/calc/st(25)
      common/newshr/c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/specitemc/specitem
      common/data51/d51
      logical xitem,specitem
      namelist/tcalcnml/tax,taxstd,specitem
c nlaw has refreshed c even when no state calculation runs.
      st=0
      specitem=.false.
      if(d(2).eq.0.) return

      i51=int(extnd(51))
      d51=d(51)
c Use the same qualifying return for all itemization trials.
c The standard-deduction trial clears property tax and interest.
      call priorrebate(d,lawyr+int(extnd(79)),paid)

c Optimal choice, default
c Take each unrounded total after tcalc2 settles or runs out of passes.
      if(i51.eq.0) then 
c try compulsory itemize
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr,paid)
         citm=c
         stitm=st
         taxitm=citm(1)+citm(74)
c Start with the standard deduction. State tax can make federal
c itemization worthwhile on a later pass.
         ds=d
         ds(50:63)=0
         ds(65:66)=0
         if(lawyr.le.1975) ds(64)=0
         call tcalc2(ds,lawyr,paid)
         cstd=c
         ststd=st
         taxstd=cstd(1)+cstd(74)
c         write(*,100) (int(cstd(i)),i=1,200)
c         write(*,100) (int(citm(i)),i=1,200)
100      format(20(10i8/))
c M1M needs current gifts over $500 on federal standard returns.
c From 2018 M1SA also allows an independent state election.
c Let federal choose with expenses intact. Keep ties below.
         mnyear = lawyr+int(extnd(79))
         if(int(abs(d(6))).eq.24.and.(mnyear.ge.2018.or.
     &      (mnyear.ge.2013.and.d(58)+d(59).gt.500d0))) then
            ds=d
            call tcalc2(ds,lawyr,paid)
            if(c(1)+c(74).lt.min(taxstd,taxitm)) then
               specitem=.false.
               return
            endif
         endif
         if(taxstd.le.taxitm) then
           c=cstd
           st=ststd
           if(cstd(1).gt.citm(1)) specitem=.true.
         else
           c=citm
           st=stitm
         endif
         return
      endif

c Compulsory standard
      if(i51.eq.1) then
         ds=d
         ds(50:63)=0
         ds(65:66)=0
         if(lawyr.le.1975) ds(64)=0
         call tcalc2(ds,lawyr,paid)
         cstd=c
         ststd=st
      endif

c Compulsory itemization
      if(i51.eq.2) then 
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr,paid)
         return
      endif

c Naive itemization
      if(i51.eq.3) then 
         call tcalc2(d,lawyr,paid)
         tax=c(1)+c(74)
         return
      endif


      if(int(extnd(30)).eq.100) write(*,tcalcnml)
      return
      end
