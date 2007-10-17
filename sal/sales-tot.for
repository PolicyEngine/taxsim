       implicit double precision(a-h,o-z)
       dimension data(255),comnew(255)
       common/newshr/comnew
c sum sales tax deductions over all taxpayers
       total = 0.
       rets=0.
1      continue
       call getrec(data,nfile,*99)
       lawyr = data(103)
       do 10 i=1,1
       call nlaw(data,lawyr)
       if(comnew(2).lt.200000) goto 1
       call statax(data,lawyr,comnew)
       st = saletx(data,lawyr)*comnew(26)
       if(st.gt.comnew(74)) then
         data(50) = st
       else
         data(50) = comnew(74)
       endif
10     continue       
       if(st.gt.comnew(74)) then
          rets = rets + data(1) 
          total = total + st*data(1)
       endif
       goto 1
99     continue
       write(*,*) 'total=',total/1.e6,rets/1.e3
       stop 
       end 
