      subroutine fslaw(data,lawyr)
      implicit double precision(a-h,o-z)
      parameter(lastat=2016)
      parameter (LASTYR=2015)
      dimension data(255),ds(255),coms(255)
      common/newshr/comnew(255)
      common /xndxac/ xndxa(1981:2023)
c DO NOT FORGET TO UPDATE parameter(lastat=2016) EVERY YEAR
c DO NOT FORGET TO UPDATE parameter(LASTYR=2015) EVERY YEAR

      if(data(6).lt.1.or.lawyr.lt.1977) then
         call nlaw(data,lawyr)
	 return
      endif

c Sales Tax amount for lawyr (get LASTYR from saletx function)
      if(lawyr.gt.LASTYR) then
	   saleyr = saletx(data,LASTYR)*xndxa(lawyr)/xndxa(LASTYR)
      else
	   saleyr = saletx(data,lawyr)
      endif
c Sales Tax amount for lastat (get lastat from stat16c.for)
      saleat = saletx(data,LASTYR)*xndxa(lastat)/xndxa(LASTYR)

      do 1 i=1,255
      ds(i) = 0.
1     coms(i)=0.

      if(lawyr.le.lastat) then
        call nlaw(data,lawyr)
        call statax(data,lawyr,comnew)
	data(50) = max(comnew(74),saleyr)
	call nlaw(data,lawyr)
	call statax(data,lawyr,comnew)
      else
        call nlaw(data,lawyr)
        flate = xndxa(lawyr)/xndxa(lastat)
        do 30 i=1,98
            if(i.ne.26.and.i.ne.65.and.i.ne.72.and.i.ne.73)
     &      coms(i) = comnew(i)/flate
30      continue
        do 10 i=1,10
          ds(i) = data(i)
          ds(i+100) = data(i+100)
          ds(i+200) = data(i+200)
10      continue
        do 20 i=11,99
          ds(i) = data(i)/flate
          ds(i+100) = data(i+100)/flate
20      continue
        ds(100) = data(100)
        call statax(ds,lastat,coms)
        data(50) = max(coms(74)*flate,saleyr)
        call nlaw(data,lawyr)
        do 31 i=1,98
            if(i.ne.26.and.i.ne.65.and.i.ne.72.and.i.ne.73)
     &      coms(i) = comnew(i)/flate
31      continue
        ds(50) = max(coms(74),saleat)
        call statax(ds,lastat,coms)
	comnew(74) = coms(74)*flate
      endif
      return
      end
