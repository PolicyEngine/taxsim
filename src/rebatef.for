      double precision function rebatef(rebate,law,ielig,ipaid)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      i27=extnd(27)
      if(i27.eq.0.and.law.eq.ipaid) then
         rebatef=rebate
      elseif(i27.eq.1.and.law.eq.ielig) then
         rebatef=rebate
      elseif(i27.eq.2) then
         rebatef=0d0
      else
         rebatef=0d0
      endif
      return
      end
