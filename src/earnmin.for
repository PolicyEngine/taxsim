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

      double precision function careearn(d,primarybinds)
c IRC 44A(e) (1976), later section 21(d). Through 1986 use wages
c plus net self-employment before the SE tax deduction. On a
c joint return each spouse's own earnings limit the expense.
      implicit none
      double precision d(255),primary,spouse
      logical primarybinds
      if(d(2).eq.2) then
         primary=d(85)+d(17)-d(216)+d(211)+d(212)
         spouse=d(86)+d(216)+d(214)+d(215)
         careearn=max(0d0,min(primary,spouse))
c At equal earnings raising primary wages leaves the limit fixed.
         primarybinds=primary.ge.0d0.and.primary.lt.spouse
      else
         primary=d(11)+d(17)+d(211)+d(212)
         careearn=max(0d0,primary)
         primarybinds=primary.ge.0d0
      endif
      end
