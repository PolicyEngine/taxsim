
      logical function mecared(d,lawyr)
c Maine families with care costs, federal years 1977-86. Leave out
c what mtr adds, so that a return and its marginal pass agree.
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/mtrstep/fdiff,mtr
      care=d(64)
      if(mtr.eq.64) care=care-fdiff
      mecared=abs(d(6)).eq.20d0.and.care.gt.0d0.and.
     &   lawyr.ge.1977.and.lawyr.le.1986
      end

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
      logical mncyc,again
      logical mecare,lastitem,mecared,meitem,mehold
      common/meelect/meitem
      common/mtrstep/fdiff,mtr
      integer, save :: keptel(3)=0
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
c Minnesota 1978-84: losing Schedule A raises the state tax, which
c brings Schedule A back. Keep the cheaper side of that cycle.
      mncyc=.not.fixed.and.int(abs(d(6))).eq.24.and.
     &   lawst.ge.1978.and.lawst.le.1984
      if(mncyc) iters=22
      settled=.false.
      mecare=.not.fixed.and.mecared(d,lawyr)
      election=d(4)
      lastitem=.false.
      mehold=.false.
c The marginal pass keeps the deduction of the return itself in the
c same trial if that was itemized (keptel 2) and the step isn't down,
c or held at the standard one because the two took turns (1). Otherwise, and for a step in
c dollars (option 52), it chooses again.
      ktrial=min(3,max(1,1-int(d(4))))
      meitem=.false.
      if(mecare.and.fdiff.ne.0d0.and.abs(fdiff).le..011d0) then
         if(keptel(ktrial).eq.1) d(4)=-2d0
         meitem=keptel(ktrial).eq.2.and.fdiff.gt.0d0
      endif
      stdded=-1d30
      twoago=0d0
c The CSV driver adds .001 to dividends. Run the Maine Schedule R
c worksheet with the original amount so the increment cannot cross
c a credit or AMT threshold. Restore federal results afterward.
      schr=meschedr(d,lawst)
      do 10 i=1,iters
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
        if(mecare) then
c Maine tax can lift Schedule A over the zero bracket, then
c fall below the amount needed to itemize. If the standard
c deduction comes back with the same state tax, hold that
c election for the remaining passes.
           if(c(26).eq.0d0) then
              if(lastitem.and.d(50).eq.stdded) then
                 d(4)=-2d0
                 mehold=.true.
              endif
              stdded=d(50)
           endif
           lastitem=c(26).gt.0d0
        endif
        if(mncyc.and.i.gt.1) then
           again=i.gt.2.and.abs(c(1)+c(74)-twoago).lt.warntol
           twoago=prevfed+prevstate
           if(i.eq.21.and.change.lt.warntol) settled=.true.
           if(again.and.(i.eq.22.or.
     &        (i.eq.21.and.c(1)+c(74).le.twoago))) settled=.true.
           if(i.eq.21.and..not.again) exit
        endif
        if(settled) exit
        prevfed=c(1)
        prevstate=c(74)
        prevded=d(50)
        prevsales=sales
10    continue
      if(mecare) then
         d(4)=election
         if(fdiff.eq.0d0) then
            keptel(ktrial)=0
            if(mehold) keptel(ktrial)=1
            if(c(26).gt.0d0) keptel(ktrial)=2
         endif
      endif
      meitem=.false.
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
