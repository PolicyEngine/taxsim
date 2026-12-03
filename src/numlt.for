      function numlt(iage,d)
c returns number of dependents with ageN.lt.iage
c if all ages are zero, return number eligible
c for EIC, recalling that that may be depx if
c dep18 is unspecified in input file.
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
c depNN variables available
      elseif(depvars) then 
         if(iage.lt.6) then 
            numlt=int(d(210))
         elseif(iage.lt.13) then 
            numlt=int(d(207))
         elseif(iage.lt.17) then 
            numlt=int(d(208))
         elseif(iage.lt.18) then 
            numlt=int(d(8)-d(209)) 
         elseif(iage.le.19) then 
            numlt=int(d(203))
         else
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
