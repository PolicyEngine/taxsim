
      subroutine tcalc2(d,lawyr,paid)
      implicit double precision(a-h,o-z)
      common/calc/st(25)
      dimension d(255),fed(255),clean(255)
      common/newshr/c(255)
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/ssa/ficavars(31)
      common/nrecc/nrec
      common/artrials/arpaid(4),arcols(25,4),mode,itry,ntry
      integer, save :: lastwarn=-1
c A one-cent wage bump magnifies tax differences by 10,000.
      double precision, parameter :: warntol=1.d-8
      logical twoway,again,wicyc,cuthold,tried,cutfree,wifix
      common/wicut/cutedge,cuthold,cutfree
      common/mtrstep/fdiff,mtr
c Whether each trial of the base run kept the cut (1), let it go (-1)
c or never tried it (0), or let it go and took it back (-2, option
c 91). The marginal runs follow it.
      integer, save :: kept(3)=0
      logical fixed,settled,schr,meschedr,isexe,agevars,depvars,ispuf,
     &        waspuf
      d(50)=0.
      if(mode.gt.0) itry=itry+1
      sales=0d0
      lawst = lawyr + int(extnd(79))
c100   format(17(10f8.2/)/18(10f8.2/)////)
      fixed=extnd(91).gt.0.d0
c Keep the same side of a two-pass cycle as the original three passes.
      iters=21
      if(fixed) iters=int(extnd(91))
c Two rules can switch on and off in turn. Keep the cheaper side.
c Minnesota 1978-84: losing Schedule A raises the state tax, which
c brings Schedule A back.
c Wisconsin 2013-17: owing federal AMT raises the state credit. The
c lower state tax then ends the AMT, and with it the higher credit.
c At the edge of the AMT one result without it can agree with
c itself while the passes step over it. So hold the federal cut
c once, and keep that result if no AMT is due. The .001 of
c dividends can leave a trace of it, so test to half a cent.
      wicyc=.not.fixed.and.int(abs(d(6))).eq.50.and.
     &   lawst.ge.2013.and.lawst.le.2017
      twoway=wicyc.or.(.not.fixed.and.int(abs(d(6))).eq.24.and.
     &   lawst.ge.1978.and.lawst.le.1984)
      if(twoway) iters=22
      if(wicyc) iters=42
c Option 91 fixes the number of passes. For 2013-15 hold the cut
c through all of them. If the AMT is then owed by more than the
c higher credit could take away, go through them again without it.
c If the last of those passes owes no AMT, its reason is gone. Then
c go through them once more with the cut.
      wifix=fixed.and.int(abs(d(6))).eq.50.and.
     &   lawst.ge.2013.and.lawst.le.2015
      nrun=iters
      if(wifix) nrun=3*iters
      cuthold=wifix
      cutfree=.false.
      cutedge=0d0
      tried=.false.
      itrial=1
      if(d(4).eq.-1d0) itrial=2
      if(d(254).gt.0d0) itrial=3
      if(fdiff.eq.0d0) kept(itrial)=0
      keep=kept(itrial)
      settled=.false.
      twoago=0d0
c The CSV driver adds .001 to dividends. Run the Maine Schedule R
c worksheet with the original amount so the increment cannot cross
c a credit or AMT threshold. Restore federal results afterward.
      schr=meschedr(d,lawst)
      do 10 i=1,nrun
        if(d(100).le.-1) write(*,*) "iteration",i,int(d(50))
c The election belongs to the pass that supplied d(50).
        if(schr) then
           clean=d
           waspuf=ispuf
           if(.not.ispuf.and.lawyr.ge.1987) then
              clean(12)=d(12)-.001d0
              if(extnd(86).le.0d0.or.d(176).eq.d(12))
     &           clean(176)=clean(12)
              ispuf=.true.
           endif
           call nlaw_salt(clean,lawyr,sales)
           ispuf=waspuf
        else
           call nlaw_salt(d,lawyr,sales)
        endif
        if(i.gt.1.and.d(105).gt.0.and.d(6).eq.21.and.
     &     lawst.ge.2007.and.lawst.le.2009) c(208)=sales
        c(74) = 0.
        do 20 ii=1,25
        st(ii) = 0.
20      continue
        if(d(6).ne.0) then
c A state can call nlaw for its own worksheet. Keep the elected
c federal deduction and NIIT together across those calls.
          fed=c
          call statax(d,lawst,fed)
          if(schr) then
             sttax=fed(74)
             eldallow=fed(240)
             call nlaw_salt(d,lawyr,sales)
             c(74)=sttax
             c(240)=eldallow
          else
             c=fed
          endif
c Sales tax is a deduction if greater than state income tax
          if(iters.gt.1) then 
             c(208)=saletx(d,lawst)
c Schedule A line 5a: separate rebate payments (Georgia's surplus
c refunds, Minnesota's direct rebate, Alabama's 2023 rebate and the
c rest in doc/salt-rebates.md) reduce net tax c(74), not income tax
c paid. Oregon's kicker from 2014 tax on is a credit on the next
c return (now ORS 291.349(5)(e)-(f)), which does reduce the tax
c paid. Its earlier refunds aren't in c(74) yet. tcalc subtracts
c them after the last pass.
             d(50)=c(74)
             if(int(abs(d(6))).ne.38) d(50)=d(50)+max(0d0,st(14))
             if(c(208).gt.d(50)) then
                d(50)=c(208)
             else
                c(208)=0d0
             endif
             sales=c(208)
          endif
        endif
c Federal tax uses the preceding pass's state deduction. Require an
c exact repeat to exit early, since even small changes can affect
c rate rounding. At the limit, allow for floating-point roundoff.
        if(.not.fixed.and.i.gt.1) then
          change=max(abs(c(1)-prevfed),abs(c(74)-prevstate),
     &               abs(d(50)-prevded),abs(sales-prevsales))
          settled=change.eq.0.d0.or.(i.eq.iters.and.change.lt.warntol)
        endif
        if(d(100).eq.-2.and.(i.eq.iters.or.settled)) then
          write(90,*) ' data and c after iter i=',i
          write(90,1)(d(j),j=1,210),(c(j),j=1,180)
          write(90,'(12f10.2)') st
        endif
        if(wifix) then
           if(i.eq.iters) then
              if(fdiff.eq.0d0) kept(itrial)=1
              if(fdiff.eq.0d0.and.c(70).gt.cutedge) kept(itrial)=-1
              if(kept(itrial).eq.1) exit
              cuthold=.false.
              cutfree=.true.
              d(50)=0d0
              sales=0d0
           elseif(i.eq.2*iters) then
              if(fdiff.eq.0d0.and.c(70).le.0d0) kept(itrial)=-2
              if(kept(itrial).eq.-1) exit
              cuthold=.true.
              cutfree=.false.
              d(50)=0d0
              sales=0d0
           endif
        elseif(cuthold) then
           if(change.lt.warntol.and.
     &        (c(70).lt..005d0.or.keep.eq.1)) then
              settled=.true.
              if(fdiff.eq.0d0) kept(itrial)=1
           elseif(i.ge.28.or.change.lt.warntol) then
              cuthold=.false.
              settled=.false.
              if(fdiff.eq.0d0) kept(itrial)=-1
           endif
        elseif(wicyc.and..not.tried.and..not.settled.and.i.ge.12
     &     .and.keep.ge.0) then
           cuthold=abs(c(1)+c(74)-twoago).lt.warntol
           tried=cuthold
        endif
        if(twoway.and.i.gt.1) then
           again=i.gt.2.and.abs(c(1)+c(74)-twoago).lt.warntol
           twoago=prevfed+prevstate
           if(i.eq.iters-1.and.change.lt.warntol) settled=.true.
           if(again.and.(i.eq.iters.or.
     &        (i.eq.iters-1.and.c(1)+c(74).le.twoago))) settled=.true.
           if(i.eq.iters-1.and..not.again) exit
        endif
        if(settled) exit
        prevfed=c(1)
        prevstate=c(74)
        prevded=d(50)
        prevsales=sales
10    continue
      cuthold=.false.
      cutfree=.false.
c Both candidates and the marginal rate runs share a record number.
      if(.not.fixed.and..not.settled.and.nrec.ne.lastwarn) then
        write(0,100) iters,nrec,d(100),lawyr,int(d(6))
100     format('TAXSIM warning: no convergence after ',i0,
     &         ' passes for record ',i0,' taxsimid=',f0.0,
     &         ' year=',i0,' state=',i0)
        lastwarn=nrec
      endif
c11    continue
c Schedule A excludes prior-year refunds from the current state
c tax deduction. Apply these payments only after the SALT iteration.
      if(paid.gt.0d0) then
         if(abs(d(6)).eq.24d0) st(11)=st(11)+paid
         st(14)=st(14)+paid
         c(74)=c(74)-paid
      endif
c Keep each trial of arcalc's own Arkansas return.
      if(mode.eq.1) then
         arpaid(itry)=c(74)
         arcols(:,itry)=st
      endif
      do 112 i=1,31
        ficavars(i)=0.
112   continue
      call sstax(d,c,lawyr)
      if(d(100).le.-3)write(*,1)(d(i),i=1,210),(c(i),i=
     & 1,180)
1     format(21(10f10.2/)///18(10f10.2/)///)
      return
      end
