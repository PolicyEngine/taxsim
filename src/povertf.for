      double precision function povertf(law,isize)
c federal poverty level with i additional persons
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension povert(2,2016:last)
      logical in
      data povert/
     6 11800.d0,4160.d0,
     7 12060.d0,4180.d0,
     8 12140.d0,4320.d0,
     9 12490.d0,4420.d0,
     & 12760.d0,4480.d0,
     1 12880.d0,4540.d0,
     2 13590.d0,4720.d0,
     3 14580.d0,5140.d0,
     4 15060d0,5380d0,
     5 15650d0,5500d0,
     6 15650d0,5500d0/
       i=max(isize-1,1)
       if(in(law,2016,last)) then 
          povertf=povert(1,law)+isize*povert(2,law)
       elseif(law.gt.last) then
          povertf=(povert(1,law)+isize*povert(2,law))*
     &        xndxa(law)/xndxa(last)
       else
          stop 5140
       endif
       return
       end
