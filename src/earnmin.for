      subroutine savecare(paid,earned)
c Form 2441 lines 4-5 can support higher state expense limits.
c Save the cost after the earnings test, before federal caps and
c age tests (c(204) includes both). Capture option 49 omissions
c here so states need not reconstruct the federal earnings.
      implicit none
      double precision paid,earned,c(255)
      common/newshr/c
      c(254)=max(0d0,min(paid,earned))
      end

      double precision function careearn(d)
c IRC 44A(e) (1976), later section 21(d). Through 1986 use wages
c plus net self-employment before the SE tax deduction. On a
c joint return each spouse's own earnings limit the expense.
      implicit none
      double precision d(255),primary,spouse
      if(d(2).eq.2) then
         primary=d(85)+d(17)-d(216)+d(211)+d(212)
         spouse=d(86)+d(216)+d(214)+d(215)
         careearn=max(0d0,min(primary,spouse))
      else
         careearn=max(0d0,d(11)+d(17)+d(211)+d(212))
      endif
      end
