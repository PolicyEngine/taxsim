      double precision function twn(a,amin,amax)
      implicit double precision(A-H,O-Z)
      common /dindiv/ data(255)
      if (amin.gt.amax) then
        write(6,100) a,amin,amax,data(100),data(6)
        call backtrace
      continue
      endif
100   format(' Error in TWN',5G12.5)
      twn = max(amin,min(amax,a))
      return
      end
      double precision function trunc(value,modder)
      implicit double precision(A-H,O-Z)
      double precision value,modder
      trunc = value-mod(value,modder)
      return
      end
