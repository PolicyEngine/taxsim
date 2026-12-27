c Form 1040 rate schedules, 1988-90. Separate filers halve both
c joint thresholds but repay the full joint rate benefit.
      subroutine brackets88(lawyr,nfile,sepret,top,phase,saving)
      implicit double precision (a-h,o-z)
      integer sepret
      common /tab88/ toptab(9),tmrtab(9),acctab(10),ibeg(3)
      dimension band(3,1989:1990),start(3,1988:1990)
c Single, joint (including surviving spouse), head of household.
      data band /18550,30950,24850,
     &           19450,32450,26050/
      data start /43150,71900,61650,
     &            44900,74850,64200,
     &            47050,78400,67200/
      if(lawyr.eq.1988) then
         top=toptab(ibeg(nfile)+1)
      else
         top=band(nfile,lawyr)
      endif
      saving=.13d0*top
      top=top/sepret
      phase=start(nfile,lawyr)/sepret
      end

      subroutine tax88(taxinc,top,rate,tax)
      implicit double precision (a-h,o-z)
      rate=.15d0
      tax=rate*taxinc
      if(taxinc.gt.top) then
         rate=.28d0
         tax=.15d0*top+rate*(taxinc-top)
      endif
      if(tax.le.0d0) rate=0d0
      end
