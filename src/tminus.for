
      subroutine tminus(tab,n,y,statax,rt)
c xyz table with subtraction of benefit over flat rate. used for oh,vt
c tab(1,i) is top of bracket, tab(2,i) is rate, subtract tab(3,i)
      implicit double precision (A-H,O-Z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension tab(3,n)
      if(tab(1,n).lt.1d9) then 
        write(*,*)'TAXSIM: bad n in call to tminus:',n
        write(*,*)'TAXSIM:',sngl(tab)
        call backtrace
        stop 302
      endif
      do i=1,n
         ii=i
         if(y.lt.tab(1,i)) exit
      enddo
      rt=tab(2,ii)/100d0
      statax=y*rt-tab(3,ii)
      return
      end
