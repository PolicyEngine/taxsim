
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

c Can a payment of state tax in whole cents lift Schedule A over
c what it has to pass, and also be the tax that it leads to? That
c tax rises by less than two cents with each dollar paid, so the
c smallest payment that lifts it decides. melect 1 itemizes, 2 takes
c the standard deduction, and 0 leaves it to the test in law79.
      subroutine mechoice(d,lawyr,lawst)
      implicit double precision(a-h,o-z)
      dimension d(255),fed(255)
      common/calc/st(25)
      common/newshr/c(255)
      common/meelect/xfull,xneed,melect,forced
      logical forced
      melect=0
      sales=0d0
      d(50)=0d0
      call nlaw_salt(d,lawyr,sales)
c Who has to itemize without any state tax stays with that test.
      if(forced) return
      own=xfull
      room=xneed-anint(1d2*own+1d-6)/1d2
      if(room.lt.-1d-6) return
      pay=(aint(1d2*room+1d-6)+1d0)/1d2
      melect=1
      d(50)=pay
      call nlaw_salt(d,lawyr,sales)
      up=xfull-own
      c(74)=0d0
      st=0d0
      fed=c
      call statax(d,lawst,fed)
      tax=max(fed(74)+max(0d0,st(14)),saletx(d,lawst))
      d(50)=0d0
c The state tax may not add to Schedule A.
      if(up.lt..5d0*pay.or.
     &   anint(1d2*tax+1d-6).lt.anint(1d2*pay)) melect=2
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
      integer, save :: lastwarn=-1
c A one-cent wage bump magnifies tax differences by 10,000.
      double precision, parameter :: warntol=1.d-8
      logical nyboth,nytry
      common/nychoice/nyboth,nytry
      double precision nyfed(255),nyst(25),nyded
      logical mncyc,again,mnjump,nofix
      logical in
      common/saltfix/nofix
      logical mecare,lastitem,mecared,forced,mepref
      common/mtrstep/fdiff,mtr
      logical mebase,price,recheck
      logical claimedqc,qcheld,qcans,splitqc
      common/qcheldc/qcheld,qcans
      double precision mestate(25)
      common/memintrial/mebase
      common/meelect/xfull,xneed,melect,forced
      logical fixed,settled,schr,meschedr,isexe,agevars,depvars,ispuf,
     &        waspuf
      nytry=.false.
      nyboth=.false.
      d(50)=0.
      sales=0d0
      lawst = lawyr + int(extnd(79))
      splitqc=d(105).gt.0d0.and.lawst.ne.lawyr.and.
     &   ((abs(d(6)).eq.5.and.lawst.ge.2015).or.
     &    (abs(d(6)).eq.21.and.lawst.ge.2017))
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
c Minnesota 1999-2000: with less state tax deducted, taxable income
c can reach the marriage credit's second column. The credit falls,
c the state tax rises and taxable income drops back. After 21 passes
c halve the gap between a deduction that is too low and one that is
c too high (passes 22-81). That finds the state tax that agrees with
c its own deduction, or shows that none does (nofix). Then pass 82
c repeats the cheaper of passes 20 and 21.
      mnjump=.not.fixed.and.int(abs(d(6))).eq.24.and.
     &   (lawst.eq.1999.or.lawst.eq.2000)
      if(mnjump) iters=82
      nofix=.false.
      dedlo=-1d99
      dedhi=1d99
      ded20=0d0
      tot20=1d99
   15 settled=.false.
      mecare=.not.fixed.and.mecared(d,lawyr)
      election=d(4)
      lastitem=.false.
      melect=0
      if(mecare.and.d(4).ge.-1d0) 
     &   call mechoice(d,lawyr,lawst)
      if(melect.eq.2) d(4)=-2d0
      stdded=-1d30
      twoago=0d0
c The CSV driver adds .001 to dividends. Run the Maine Schedule R
c worksheet with the original amount so the increment cannot cross
c a credit or AMT threshold. Restore federal results afterward.
      do 10 i=1,iters
        recheck=.false.
        schr=meschedr(d,lawst)
        if(d(100).le.-1) write(*,*) "iteration",i,int(d(50))
c The election belongs to the pass that supplied d(50).
   16   if(schr) then
           clean=d
           waspuf=ispuf
           if(.not.ispuf.and.lawyr.ge.1987) then
              clean(12)=d(12)-.001d0
              if(extnd(86).le.0d0.or.d(176).eq.d(12))
     &           clean(176)=clean(12)
              ispuf=.true.
           endif
           call nlaw_salt(clean,lawyr,sales)
           if(.not.recheck) ispuf=waspuf
        else
           call nlaw_salt(d,lawyr,sales)
        endif
c Law79 drops voluntary items when both regular taxes are zero.
c If either deduction can bring minimum tax, price Schedule A
c in full. Tcalc compares both federal and Maine liabilities.
c As in metax, use only the payments the filer supplied.
        if(i.eq.1.and.abs(d(6)).eq.20d0.and.
     &     (d(4).eq.-1d0.or.(int(extnd(51)).eq.3.and.
     &      d(4).ge.0d0)).and.lawyr.ge.1977.and.lawyr.le.1982
     &     .and.lawst.ge.1977.and.lawst.le.1986) then
c A small step keeps the base return's treatment of state tax
c and the zero bracket, as for elect0 in metax.
           price=mebase
           if(fdiff.eq.0d0.or.abs(fdiff).gt.2d0) then
              price=.false.
              if(c(7).gt.0d0.and.c(26).eq.0d0.and.
     &           (d(4).eq.-1d0.or.xfull.gt.xneed).and.
     &           c(29).eq.0d0.and.wcent(c(30),d).gt.
     &           wcent(c(3),d)+1d-6) price=c(63)+c(70).gt.0d0
     &           .or.mepref(d,c,lawyr,1d0)
              if(fdiff.eq.0d0) mebase=price
           endif
           if(price) then
              melect=3
              call nlaw_salt(d,lawyr,sales)
           endif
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
          nyboth=.false.
c Keep the federal year's claim test for the payment deducted
c on Schedule A. The state return uses its own year's test.
          if(splitqc.and.iters.gt.1) then
             qcans=claimedqc(d,c,1d0,lawyr)
             qcheld=.true.
             call statax(d,lawst,fed)
             qcheld=.false.
             fedpaid=fed(74)
             fed=c
          endif
          call statax(d,lawst,fed)
c Near a low-income credit tie, repeat without the dividend
c marker. Its tax depends on the gain rate. Keep ispuf set
c through statax so Maine does not remove the marker twice.
          if(.not.schr.and..not.ispuf.and.abs(d(6)).eq.20d0
     &       .and.in(lawst,1997,2011).and.lawyr.ge.1987
     &       .and.d(105).eq.0d0.and.st(18).gt.0d0
     &       .and.st(18).lt..001d0.and.st(7).lt.2001d0) then
             mestate=st
             original=fed(74)
             recheck=.true.
             schr=.true.
             goto 16
          endif
          if(schr) then
             ispuf=waspuf
c Use the clean pass only to award the credit. Keep both ends
c of a taxable marginal step on the same federal inputs.
c Refundable care can leave negative tax after the credit.
c Keep the clean pass if it saves more than half a cent.
             if(recheck) then
                if(original-fed(74).le..005d0) then
                   st=mestate
                   fed(74)=original
                endif
             endif
             sttax=fed(74)
             eldallow=fed(240)
             call nlaw_salt(d,lawyr,sales)
             c(74)=sttax
             c(240)=eldallow
          else
             c=fed
          endif
c Option 30 deliberately omits state tax. With 91 alone, probe
c once if state tax could qualify a smaller Schedule A. Keep
c the requested single pass unless both NY elections exist.
          if(fixed.and.int(extnd(30)).eq.0) then
             if(nyboth) then
                fixed=.false.
                iters=21
                goto 15
             elseif(iters.eq.1.and.abs(d(6)).eq.33.and.
     &          lawst.ge.1979.and.lawst.le.1981.and.
     &          (d(2).eq.4.or.d(2).eq.5).and.d(3).ne.2.and.
     &          c(30).gt.0d0.and.c(30).lt.st(5)) then
                nyfed=c
                nyst=st
                iters=2
                goto 15
             elseif(i.eq.2.and.int(extnd(91)).eq.1) then
                c=nyfed
                st=nyst
                d(50)=0d0
                exit
             endif
          endif
c Sales tax is a deduction if greater than state income tax
          if(iters.gt.1) then 
c Preserve the pre-1987 treatment before the federal election.
             if(lawyr.lt.1987) then
                c(208)=saletx(d,lawst)
             else
                c(208)=saletx(d,lawyr)
             endif
c Schedule A line 5a: separate rebate payments (Georgia's surplus
c refunds, Minnesota's direct rebate, Alabama's 2023 rebate and the
c rest in doc/salt-rebates.md) reduce net tax c(74), not income tax
c paid. Oregon's kicker from 2014 tax on is a credit on the next
c return (now ORS 291.349(5)(e)-(f)), which does reduce the tax
c paid. Its earlier refunds aren't in c(74) yet. tcalc subtracts
c them after the last pass.
             d(50)=c(74)
             if(splitqc) d(50)=fedpaid
c Do not assume the new Maine minimum was paid in the year.
             if(abs(d(6)).eq.20d0.and.in(lawst,1977,1978).and.
     &          in(lawyr,1977,1978)) d(50)=max(0d0,d(50)-st(18))
             if(int(abs(d(6))).ne.38) d(50)=d(50)+max(0d0,st(14))
             if(c(208).gt.d(50)) then
c From 2018 the federal routines find the sales tax themselves.
c State law before 2004 takes d(50) for income tax. A refund
c isn't a deduction.
                if(lawst.ge.2004.or.lawyr.lt.2018) then
                   d(50)=c(208)
                else
                   d(50)=max(0d0,d(50))
                endif
             else
                c(208)=0d0
             endif
             if(melect.eq.3) then
                d(50)=0d0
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
        if(mnjump.and..not.settled) then
c used is the deduction of this pass, d(50) the one that it implies.
           used=0d0
           if(i.gt.1) used=prevded
           if(i.ge.21.and.abs(d(50)-used).lt.warntol) settled=.true.
           if(i.gt.1.and.d(50).gt.used) dedlo=max(dedlo,used)
           if(i.gt.1.and.d(50).lt.used) dedhi=min(dedhi,used)
           if(in(i,20,21).and.c(1)+c(74).lt.tot20) then
              tot20=c(1)+c(74)
              ded20=used
           endif
           if(i.ge.21.and.i.lt.81) d(50)=.5d0*(dedlo+dedhi)
           if(i.eq.81) d(50)=ded20
           if(i.eq.82) then
              nofix=.true.
              settled=.true.
           endif
        endif
c Losing federal itemization invalidates the NY itemized pair.
        if(nytry.and..not.nyboth) exit
        if(settled) exit
        prevfed=c(1)
        prevstate=c(74)
        prevded=d(50)
        prevsales=sales
10    continue
      if(nytry) then
         if(.not.settled.or.c(1)+c(74).ge.nyfed(1)+nyfed(74)) then
            c=nyfed
            st=nyst
            d(50)=nyded
            settled=.true.
         endif
         nytry=.false.
      elseif(nyboth.and.settled) then
c Start with the state tax that qualified for Schedule A.
         nyfed=c
         nyst=st
         nyded=d(50)
         nytry=.true.
         goto 15
      endif
      if(mecare) then
         d(4)=election
      endif
      melect=0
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
         if(any(abs(d(6)).eq.[24d0,33d0])) st(11)=st(11)+paid
         st(14)=st(14)+paid
         c(74)=c(74)-paid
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
