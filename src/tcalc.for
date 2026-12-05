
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
      if(d(2).eq.0.) return
      specitem=.false.

         
      i51=int(extnd(51))
      d51=d(51)

c Optimal choice, default
      if(i51.eq.0) then 
c try compulsory itemize
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr)
         citm=c
         stitm=st
c try compulsory std
         ds=d
         ds(50:63)=0
         ds(65:66)=0
         if(lawyr.le.1975) ds(64)=0
         call tcalc2(ds,lawyr)
         cstd=c
         ststd=st
         taxstd=cstd(1)+cstd(74)
         taxitm=citm(1)+citm(74)
c         write(*,100) (int(cstd(i)),i=1,200)
c         write(*,100) (int(citm(i)),i=1,200)
100      format(20(10i8/))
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

c Compulsory standard (options page: "set to 2 for compulsory standard
c deduction for all taxpayers")
      if(i51.eq.2) then
         ds=d
         ds(50:63)=0
         ds(65:66)=0
         if(lawyr.le.1975) ds(64)=0
         call tcalc2(ds,lawyr)
         cstd=c
         ststd=st
      endif

c Compulsory itemization (options page: "51 Set to 1 for compulsory
c itemization for all taxpayers")
      if(i51.eq.1) then 
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr)
         return
      endif

c Naive itemization
      if(i51.eq.3) then 
         call tcalc2(d,lawyr)
         tax=c(1)+c(74)
         return
      endif


      if(int(extnd(30)).eq.100) write(*,tcalcnml)
      return
      end
