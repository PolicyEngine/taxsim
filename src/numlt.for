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

      integer function ndeplt(iage,d)
c State age tests independent of federal qualifying-child status.
c The original ages are in d. /xcom/ holds the federal ages.
      implicit none
      integer iage,numlt
      double precision d(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars) then
         ndeplt=count(d(243:252).gt.0d0.and.d(243:252).lt.iage)
      else
         ndeplt=numlt(iage,d)
      endif
      end

      integer function ndep18(d)
c Preserve the inclusive age-18 cutoff and the handling of any
c dependents without an age in the old depx minus over-18 count.
c From dep6 to dep18 numlt takes the next wider count in the header.
      implicit none
      integer numlt
      external numlt
      double precision d(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars) then
         ndep18=int(d(8))-count(d(243:252).ge.19d0)
      else
         ndep18=numlt(19,d)
      endif
      end

      double precision function depage5(d)
c Preserve d(210)'s under-6 cutoff (including fractional ages) and raw input.
      implicit none
      double precision d(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars) then
         depage5=count(d(243:252).gt.0d0.and.d(243:252).lt.6d0)
      else
         depage5=d(210)
      endif
      end

      integer function ndepcare(d)
c The original care age table includes ages 13 and 14 through
c 1988. Only the 2009 and later counts test relative age.
      implicit none
      integer nfedcare
      double precision d(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars.and.d(101).ge.2009d0) then
         ndepcare=count(d(243:252).gt.0d0.and.d(243:252).lt.13d0)
      else
         ndepcare=nfedcare(d)
      endif
      end

      subroutine oldcounts(d,c,lawyr)
c Federal credits under the earlier Code need the same three
c age tests as taxsim.for and numlt, before the relative-age
c restriction. For counts alone both credits already agree.
      implicit none
      double precision d(255),c(255)
      integer lawyr,ndepcare,ndeplt
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(.not.agevars) return
      c(248)=ndepcare(d)
      if(lawyr.eq.2009) then
         c(249)=ndeplt(19,d)
         c(250)=c(249)
      endif
      end
