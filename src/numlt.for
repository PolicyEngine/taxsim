      function numlt(iage,d)
c returns number of dependents with ageN.lt.iage
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/xcom/t(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf,iend,exist
      common/comexe/isexe,agevars,depvars,ispuf
      logical has6,has13,has17,has18
      common/depcols/has6,has13,has17,has18
      numlt=0
c age variables available
      if(agevars) then 
         do i=43,52
            if(t(i).gt.0.and.t(i).lt.iage) numlt=numlt+1
         enddo
      elseif(depvars) then
c A narrower count sets a lower bound. Missing fields in d are zero.
         n6  = int(d(210))
         n13 = max(n6,int(d(207)))
         n17 = max(n13,int(d(208)))
c Use the first supplied count covering the cutoff. Below age 6
c keep the old dep6 estimate (zero if absent), e.g. NY under 4.
         if(iage.lt.6.or.(iage.eq.6.and.has6)) then
            numlt=n6
         elseif(iage.le.13.and.has13) then
            numlt=n13
         elseif(iage.le.17.and.has17) then
            numlt=n17
c dep18 is the EIC count through age 18. Fall back to depx.
         elseif(iage.le.19) then
            n18=merge(d(203),d(8),has18)
            numlt=max(n17,n18)
         else
            numlt=int(d(8))
         endif
c no age information
      else
         if(iage.lt.10) then
            numlt=0
         else
            numlt=d(8)
         endif
      endif
      return
      end

      integer function nfedctc(d)
c Keep the supplied dep17 (including zero) or the age-based count
c (which includes 17-year-olds in 2021). Only estimate a missing
c column for the federal credit, leaving raw state inputs intact.
      implicit none
      double precision d(255)
      integer numlt
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      logical has6,has13,has17,has18
      common/depcols/has6,has13,has17,has18
      nfedctc=int(d(208))
      if(depvars.and..not.has17) nfedctc=numlt(17,d)
      end

      integer function nfedcare(d)
c The age table in taxsim.for includes ages 13 and 14 through 1988.
c For count inputs use the same under-13 estimate as in later years.
      implicit none
      double precision d(255)
      integer numlt
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars) then
         nfedcare=int(d(207))
      else
         nfedcare=numlt(13,d)
      endif
      end
