      double precision function povertf(law,isize)
c HHS guidelines for the 48 contiguous states and DC.
c isize counts additional persons after the first.
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension pov16(0:7),povert(2,2012:last)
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
      if(law.lt.2012) stop 5140
      if(law.eq.2016) then
         povertf=pov16(max(0,min(isize,7)))+4160d0*max(0,isize-7)
      else
         iy=min(law,last)
         povertf=povert(1,iy)+isize*povert(2,iy)
         if(law.gt.last) povertf=povertf*xndxa(law)/xndxa(last)
      endif
      return
      end
