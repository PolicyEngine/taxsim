      subroutine carejoint(d,lawyr,primary,spouse)
c Form 2441 lines 4 and 5. Use each spouse's signed Schedule SE
c line 3 profit, before the 92.35% adjustment for payroll tax.
      implicit none
      integer lawyr
      double precision d(255),c(255),primary,spouse,seh,sew
      common/newshr/c
c d(17) combines psemp and ssemp.
      seh=d(17)-d(216)+d(211)+d(212)
      sew=d(216)+d(214)+d(215)
      primary=d(85)+seh
      spouse=d(86)+sew
c IRC 164(f) starts in 1990. During the payroll tax holiday
c sstax saves the two Schedule SE line 13 deductions directly.
      if(lawyr.eq.2011.or.lawyr.eq.2012) then
         primary=primary-c(251)
         spouse=spouse-c(252)
      elseif(lawyr.ge.1990) then
         primary=primary-.5d0*c(209)
         spouse=spouse-.5d0*c(210)
      endif
      end
