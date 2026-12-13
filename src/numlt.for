      function numlt(iage,d)
c returns number of dependents with ageN.lt.iage
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/xcom/t(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf,iend,exist
      common/comexe/isexe,agevars,depvars,ispuf
      numlt=0
c age variables available
      if(agevars) then 
         do i=43,52
            if(t(i).gt.0.and.t(i).lt.iage) numlt=numlt+1
         enddo
c Treat dep6, dep13 and dep17 as counts below those ages.
c Missing columns read as zero, including dep6. Counts based on
c a different eligibility age (e.g. the 2021 CTC) cannot be split.
c For intervening cutoffs keep using the next available count,
c e.g. dep6 for under 3 or 4, and dep13 for under 7 or 12.
      elseif(depvars) then
         if(iage.le.6) then
            numlt=int(d(210))
         elseif(iage.le.13) then
            numlt=int(d(207))
         elseif(iage.le.17) then
            numlt=int(d(208))
c dep18 is the EIC count through age 18. It cannot separate
c ages 17 and 18, so keep using it for both cutoffs.
         elseif(iage.le.19) then
            numlt=int(d(203))
         else
c No finer breakdown of older dependents is available.
            numlt=d(8)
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
