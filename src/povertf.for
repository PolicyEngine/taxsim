      double precision function povertf(law,isize)
c HHS guidelines for the 48 contiguous states and DC.
c isize counts additional persons after the first.
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension pov16(0:7),povert(2,1998:last)
c HHS poverty guidelines available July 1 (unchanged in 2010).
      data povert(:,1998:2011)/
     8  8050d0,2800d0,
     9  8240d0,2820d0,
     &  8350d0,2900d0,
     1  8590d0,3020d0,
     2  8860d0,3080d0,
     3  8980d0,3140d0,
     4  9310d0,3180d0,
     5  9570d0,3260d0,
     6  9800d0,3400d0,
     7 10210d0,3480d0,
     8 10400d0,3600d0,
     9 10830d0,3740d0,
     & 10830d0,3740d0,
     1 10890d0,3820d0/
c 81 FR 4036: increments vary in 2016 through eight persons.
      data pov16/11880,16020,20160,24300,28440,32580,36730,40890/
      data povert(:,2012:2015)/
     2 11170.d0,3960.d0,
     3 11490.d0,4020.d0,
     4 11670.d0,4060.d0,
     5 11770.d0,4160.d0/
      data povert(:,2017:last)/
     7 12060.d0,4180.d0,
     8 12140.d0,4320.d0,
     9 12490.d0,4420.d0,
     & 12760.d0,4480.d0,
     1 12880.d0,4540.d0,
     2 13590.d0,4720.d0,
     3 14580.d0,5140.d0,
     4 15060d0,5380d0,
     5 15650d0,5500d0,
     6 15960d0,5680d0/
      if(law.lt.1998) stop 5140
      if(law.eq.2016) then
         povertf=pov16(max(0,min(isize,7)))+4160d0*max(0,isize-7)
      else
         iy=min(law,last)
         povertf=povert(1,iy)+isize*povert(2,iy)
         if(law.gt.last) povertf=povertf*xndxa(law)/xndxa(last)
      endif
      return
      end
