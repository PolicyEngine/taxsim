      function earnmin(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      mst=d(2)
      if(mst.eq.2) then 
         earnmin=min(c(205),c(206))
      else
         earnmin=c(205)
      endif
      return
      end
