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

      subroutine carejoint(d,lawyr,primary,spouse)
c Form 2441 lines 4 and 5. Use each spouse's signed Schedule SE
c line 3 profit, before the 92.35% adjustment for payroll tax.
      implicit none
      integer lawyr,i49
      double precision d(255),c(255),primary,spouse,seh,sew
      double precision left(255),pay(255),boasdi,bemtx
      double precision foasdi,femtx,psub,extnd
      common/newshr/c
      common/cficachg/foasdi,femtx
      common/psubr/psub(13),extnd(0:100)
c d(17) combines psemp and ssemp. Option 49 masks an input
c after sstax has computed each person's tax and wage limits.
      seh=d(17)-d(216)+d(211)+d(212)
      sew=d(216)+d(214)+d(215)
      primary=d(85)+seh
      spouse=d(86)+sew
c Option 49 leaves the payroll tax whole. The care limit loses
c only the deduction for the business income that is left.
      pay=c
      i49=int(extnd(49))
      if(i49.eq.11.or.i49.eq.17) then
         boasdi=foasdi
         bemtx=femtx
         left=d
         call sstax(left,pay,lawyr)
         foasdi=boasdi
         femtx=bemtx
      endif
c IRC 164(f) starts in 1990. During the payroll tax holiday
c sstax saves the two Schedule SE line 13 deductions directly.
      if(lawyr.eq.2011.or.lawyr.eq.2012) then
         primary=primary-pay(251)
         spouse=spouse-pay(252)
      elseif(lawyr.ge.1990) then
         primary=primary-.5d0*pay(209)
         spouse=spouse-.5d0*pay(210)
      endif
      end
