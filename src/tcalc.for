

      subroutine tcalc(d,lawyr)
      implicit double precision(a-h,o-z)
      dimension d(255),ds(255)
      dimension cstd(255),citm(255),ststd(25),stitm(25)
      common/utitemc/utitem,utgross
      common/calc/st(25)
      common/state/baseout(25)
      common/newshr/c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/specitemc/specitem
      common/data51/d51
      common/idearly/earlyitems
      logical specitem,preferstd,in,ndgift,ndlong,nofix
      logical, save :: mestd=.false.
      logical mebase
      common/memintrial/mebase
      logical, save :: stdwon=.false.,trybase=.false.
      logical trynow,small
      logical, save :: ndstd=.false.,ndnaive=.false.,ndown=.false.
      double precision, save :: nddata(255),ndfed,ndstate
      logical nogift
      common/ndgiftc/nogift
      common/scgapc/scgap
      common/gayear/owncap
      common/saltfix/nofix
      common/mtrstep/fdiff,mtr
      common/idround/resid(0:4,0:1)
      logical idyears,idchoice
      common/idworksheet/depearn,idyears
      namelist/tcalcnml/tax,taxstd,specitem
c nlaw has refreshed c even when no state calculation runs.
      st=0
      nogift=.false.
c The note in the detailed report is about the return itself, not
c about a marginal step.
      if(fdiff.eq.0d0) specitem=.false.
      if(d(2).eq.0.) return

c A probe can enter a trial skipped by this return's base pass.
      if(fdiff.eq.0d0) mebase=.false.
      if(fdiff.eq.0d0) resid=0d0
      i51=int(extnd(51))
      d51=d(51)
c Use the same qualifying return for both itemization trials.
      lawst=lawyr+int(extnd(79))
c Idaho uses the year passed to statax, even with option 21.
      idyears=abs(d(6)).eq.13.and.(
     &   (lawst.eq.1977.and.in(lawyr,1977,1978)).or.
     &   (lawst.eq.1979.and.in(lawyr,1979,1986)).or.
     &   (lawst.eq.1987.and.lawyr.le.1987).or.
     &   (lawst.eq.1988.and.lawyr.le.1990))
      call stateyears(lawst,int(extnd(21)),law,iybase)
c Idaho Code 63-3022. Keep this election separate from the
c years that also need the Idaho AGI and exemption worksheets.
      idchoice=abs(d(6)).eq.13.and.in(law,1987,1992).and.
     &   lawyr.ne.law
c Minnesota and Arkansas use the requested year even for projections.
      if(.not.any(abs(d(6)).eq.[4d0,24d0])) lawst=iybase
      call priorrebate(d,lawst,paid)

c Law60 clears Schedule A on a standard trial. Compute it once
c without state income tax for Idaho's independent election.
c Option 51 at 4 doesn't compute the federal tax again after this.
      earlyitems=0d0
      if(idchoice.and.lawyr.le.1976.and.i51.ne.4) then
         ds=d
         ds(4)=-1d0
         ds(50)=0d0
         call nlaw(ds,lawyr)
         earlyitems=c(30)
      endif
c For Utah under option 79, see utown in 45ut.for.
      utitem=0d0
      utgross=0d0
c Optimal choice, default
c Take each unrounded total after tcalc2 settles or runs out of passes.
      if(i51.eq.0) then 
c try compulsory itemize
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr,paid)
         citm=c
         stitm=st
         taxitm=citm(1)+citm(74)
c South Carolina's printed tax, option 88: see scgap in 41sc.for.
         if(int(abs(d(6))).eq.41.and.lawst.ge.1991
     &      .and.int(extnd(88)).gt.0)
     &      taxitm=taxitm+scgap
c No state tax agrees with its own deduction there (tcalc2), so the
c standard deduction holds.
         if(nofix) taxitm=1d99
c North Dakota, 1987 to 1999: only the itemized trial gets the credit
c for gifts to schools, and few gifts are that. So a gift must not
c decide the election. Take the trial without the credit for it.
         ndgift=abs(d(6)).eq.35d0.and.in(lawst,1987,1999).and.
     &      d(58)+d(59)+d(60).gt.0d0
c Another year in option 21 has no effect: 35nd.for, older.
         i21=int(extnd(21))
         if(i21.gt.1.and.i21.ne.1987.and.i21.ne.lawyr) ndgift=.false.
         ndlong=abs(d(6)).eq.35d0.and.in(lawst,1987,2000).and.
     &      (i21.le.1.or.i21.eq.1987.or.i21.eq.lawyr)
         if(ndgift) then
            ds=d
            ds(4)=-1
            nogift=.true.
            call tcalc2(ds,lawyr,paid)
            nogift=.false.
            taxitm=c(1)+c(74)
            freefed=c(1)
            freest=c(74)
         endif
c Try the federal standard deduction.
         call standardtrial
         cstd=c
         ststd=st
         taxstd=cstd(1)+cstd(74)
c Louisiana 2003-08 denies claimed filers the federal care credit, so
c it must not decide the election.
         if(int(abs(d(6))).eq.19.and.in(lawst,2003,2008)) then
            taxitm=taxitm+careoff_la(d,citm,lawyr)
            taxstd=taxstd+careoff_la(d,cstd,lawyr)
         endif
c Montana's rebate of 2021 tax came in 2023, after the returns were
c filed. It can't decide the election either.
         if(int(abs(d(6))).eq.27) then
            taxitm=taxitm+stitm(14)
            taxstd=taxstd+ststd(14)
         endif
c         write(*,100) (int(cstd(i)),i=1,200)
c         write(*,100) (int(citm(i)),i=1,200)
100      format(20(10i8/))
c Keep the itemized trial on a tie when the nominal standard trial
c itself ended up itemizing on a later pass with fewer expenses (#472).
         preferstd=taxstd.le.taxitm
         if(cstd(26).gt.0d0.and.citm(24).gt.cstd(24).and.
     &      abs(taxstd-taxitm).le.1d-9) preferstd=.false.
c At a tie the federal cost can jump by the Maine saving.
c Keep the standard deduction on a tie despite roundoff, then
c measure small steps on the side elected by the return.
         if(mebase) then
            if(fdiff.eq.0d0) then
               preferstd=taxstd.le.taxitm+1d-9
               mestd=preferstd
            elseif(abs(fdiff).le.2d0) then
               preferstd=mestd
            endif
         endif
c The two are equal where the election changes. If their federal and
c state parts aren't, a small marginal step keeps the election, so
c that they don't jump. If they are, it chooses again as before.
c Every return sets it, also without gifts: the step can be one.
c Where the standard trial itemizes for its state tax alone, it has
c no room for the step, so compare the two as before.
         if(fdiff.eq.0d0) ndstd=preferstd
         if(fdiff.eq.0d0) ndown=ndstd.and.cstd(26).gt.0d0
c In 2023 the qualifying return is also a refund year. Keep its
c smooth credit, but don't shift tax between governments on a
c small probe across a tie where only one trial uses it in full.
         if(abs(d(6)).eq.11.and.lawst.eq.2023.and.
     &      int(extnd(27)).eq.0.and.int(extnd(88)).le.0.and.
     &      d(105).eq.0.and.cstd(2).ge.6000d0.and.
     &      cstd(2).lt.20000d0.and.fdiff.ne.0d0.and.
     &      abs(fdiff).le.1d0.and.abs(taxstd-taxitm).lt.abs(fdiff)
     &      .and.stitm(13).lt.stitm(11).and.ststd(13).gt.ststd(11)
     &      .and.abs(cstd(1)-citm(1)).ge.abs(fdiff))
     &      preferstd=ndstd
         if(ndlong.and.fdiff.ne.0d0.and.abs(fdiff).le.2d0.and.
     &      .not.(ndown.or.(ndstd.and.cstd(26).gt.0d0))) then
c Allow smooth federal rates above 50% with earlier federal law.
            if(abs(cstd(1)-citm(1)).gt..99d0*abs(fdiff).or.
     &         abs(cstd(74)-citm(74)).gt..5d0*abs(fdiff)) then
c If only the credit jumps, use the trial that won without it.
               if(ndgift.and.ndstd.and..not.preferstd) then
                  citm(1)=freefed
                  citm(74)=freest
               endif
               if(abs(cstd(1)-citm(1)).gt..99d0*abs(fdiff).or.
     &            abs(cstd(74)-citm(74)).gt..5d0*abs(fdiff))
     &            preferstd=ndstd
            endif
         endif
c State tax alone could itemize the standard trial (trynow). If the
c return takes the standard deduction there, a small marginal step
c keeps it, or the two taxes would swap amounts at the income where
c the choice changes. If it itemizes, the step can count an expense.
         if(fdiff.eq.0d0) then
            stdwon=preferstd.and.cstd(26).le.0d0
            trybase=trynow
         elseif(small.and.stdwon.and.(trynow.or.trybase)) then
            preferstd=.true.
         endif
         if(preferstd) then
           c=cstd
           st=ststd
c The note names savings, so compare the cents that the report shows.
           if(fdiff.eq.0d0.and.cstd(26).le.0d0.and.
     &        taxitm.lt.1d98) then
              fedless=centshown(cstd(1),cstd(54))
     &               -centshown(citm(1),citm(54))
              stmore=centshown(citm(74),citm(54))
     &              -centshown(cstd(74),cstd(54))
c Without Montana's rebate, which doesn't count in the election.
              if(int(abs(d(6))).eq.27) stmore=
     &           centshown(citm(74)+stitm(14),citm(54))
     &          -centshown(cstd(74)+ststd(14),cstd(54))
              specitem=fedless.ge.1d0.and.stmore.gt.fedless
           endif
         else
           c=citm
           st=stitm
c Option 30 reports the available standard deduction in v13
c even when automatic itemization wins the comparison.
           if(lawyr.eq.2020.and.int(extnd(30)).ge.1)
     &        c(3)=cstd(3)
         endif
      endif

c Compulsory standard
      if(i51.eq.1) then
         call standardtrial
         cstd=c
         ststd=st
         if(int(extnd(30)).eq.100) write(*,tcalcnml)
      endif
c Compulsory itemization
      if(i51.eq.2) then
         ds=d
         ds(4)=-1
         call tcalc2(ds,lawyr,paid)
      endif

c Naive itemization
      if(i51.eq.3) then
         call tcalc2(d,lawyr,paid)
c Compare the two sides only when the small step changes election.
         i21=int(extnd(21))
         if(abs(d(6)).eq.35d0.and.in(lawst,1987,2000).and.
     &      (i21.le.1.or.i21.eq.1987.or.i21.eq.lawyr)) then
            if(fdiff.eq.0d0) then
               ndnaive=c(26).gt.0d0
               nddata=d
               ndfed=c(1)
               ndstate=c(74)
            else if(abs(fdiff).le.2d0.and.
     &              (ndnaive.neqv.c(26).gt.0d0)) then
               ds=d
               ds(4)=merge(-1d0,-2d0,ndnaive)
               citm=c
               stitm=st
               call tcalc2(ds,lawyr,paid)
               cstd=c
               c=citm
               if(abs(cstd(74)-c(74)).gt..5d0*abs(fdiff)) then
c Keep a gift credit jump off the state step when the federal
c rate is smooth. If federal tax jumps too, measure both changes
c with the new election at both ends of the step.
                  if(lawst.le.1999.and.lawyr.le.1999.and.
     &               d(58)+d(59)+d(60).gt.0d0.and.
     &               abs(c(1)-ndfed).le..99d0*abs(fdiff)) then
                     c(74)=cstd(74)
                  else
                     ds=nddata
                     ds(4)=merge(-2d0,-1d0,ndnaive)
                     call tcalc2(ds,lawyr,paid)
                     cstd=c
                     c=citm
c That pass had the starting return's wages. Payroll rates come
c from the stepped ones.
                     call sstax(d,c,lawyr)
                     c(1)=ndfed+(c(1)-cstd(1))
                     c(74)=ndstate+(c(74)-cstd(74))
                  endif
               endif
               st=stitm
            endif
         endif
c The 2020 unemployment income test subtracts a standard filer's
c cash gift, c(235). Calculate again with that election marked -4.
c Unlike -2, it leaves the expenses for the state's own election.
         if(lawyr.eq.2020.and.d(4).eq.0d0.and.d(82).gt.0d0.and.
     &      c(235).gt.0d0) then
            ds=d
            ds(4)=-4
            call tcalc2(ds,lawyr,paid)
         endif
         tax=c(1)+c(74)
      endif

c Option 4 keeps the preliminary income tax. Recompute payroll
c on each pass so the wage or SE increment reaches the FICA rate.
      if(i51.eq.4) call sstax(d,c,lawyr)
c Report Alabama Schedule A for these gifts even on the first
c pass. Leave federal results alone and state tax off in mode 4.
      if(i51.eq.4.and.abs(d(6)).eq.1d0.and.in(lawyr,1982,1986)
     &   .and.in(lawst,1982,1986).and.any(d(58:60).gt.0d0)) then
         citm=c
         call statax(d,lawst,citm)
         stitm=st
         st=0d0
         st(6)=stitm(6)
      endif

c Montana HB 192 pays back 2021 tax. Compare each deduction
c with its own rebate. Only after the election, hold the 2023
c payment fixed for the marginal rate. In 2021 mode the rebate
c follows the tax on this return.
      if(abs(d(6)).eq.27.and.lawst.eq.2023.and.
     &   int(extnd(27)).eq.0.and.fdiff.ne.0d0) then
         c(74)=c(74)+st(14)-baseout(14)
      endif
c Oregon paid its refunds of 1978-2006 tax apart from the return.
c Take them off after every election and pass, so they change
c neither the choice of deductions nor the state tax deducted.
      if(int(abs(d(6))).eq.38.and.lawyr+int(extnd(79)).lt.2014)
     &   c(74)=c(74)-st(14)
c The same for Georgia's surplus refund of this return's own tax
c (option 27=1), up to line 16. That is in whole dollars on the
c form. A claimed dependent needs earned income.
      if(owncap.gt.0d0.and.(d(105).le.0d0.or.c(205).gt.0d0)) then
         tax16=st(13)
         if(int(extnd(88)).gt.0) tax16=wdollar(tax16,d)
         tax16=min(owncap,max(0d0,tax16))
         st(14)=st(14)+tax16
         c(74)=c(74)-tax16
      endif

c Schedule A limits apply only to the itemized deduction taken.
      if(c(26).eq.0) c(34)=0d0
c Minnesota reconstructed the same Schedule A without the
c dividend marker. Report that amount on both lines.
      if(abs(d(6)).eq.24.and.in(i51,0,3).and.c(26).gt.0d0.and.
     &   in(lawyr+int(extnd(79)),1999,2012).and.in(lawyr,1987,2017))
     &   c(24)=st(6)
      return

      contains

      subroutine standardtrial
      logical items,gifts,current,independent,overcent,mintrial
c A return below leaves before the test that sets these two.
      trynow=.false.
      small=.false.
      items=.false.
      independent=.false.
c A gain can make the federal standard deduction cheaper even
c with expenses above the zero bracket on the state return.
      mintrial=in(lawyr,1977,1982).and.d(70).gt.0d0
      gifts=.false.
      current=.false.
c State law can allow expenses without a federal Schedule A.
      select case(int(abs(d(6))))
      case(1)
c Alabama Form 40 allows the larger of standard or itemized deductions.
         items=in(lawst,2008,2009)
         independent=lawst.ge.1977
      case(3)
c Arizona Form 140 Schedule A permits a separate election.
         items=lawst.ge.2000
      case(4)
c Arkansas AR1000F/AR1000 allows the larger of standard or AR3 items.
         items=lawst.ge.2021.or.in(lawst,2008,2009)
c Keep Arkansas items when a later federal return takes standard.
         independent=in(lawst,1987,2020).or.
     &      (in(lawst,1983,1986).and.lawyr.ge.1998)
      case(5)
c California Schedule CA Part II permits a separate election.
         items=lawst.ge.2003
      case(6)
c Colorado 39-22-104(4)(m) allows gifts over $500.
         gifts=lawst.ge.2011
      case(8)
c Delaware 30 Del. C. 1109 allows a separate election.
         independent=mintrial.and.in(lawst,1977,1984)
c The 2010-12 resident booklets allow it on line 2 too. Before
c that keep shared expenses for both separate columns even on
c the federal standard trial. Delaware excludes its own tax.
         items=lawst.ge.2010.or.(d(2).eq.2d0.and.
     &      (any(d(51:61).ne.0d0).or.d(63).ne.0d0.or.
     &      d(66).ne.0d0))
      case(9)
c D.C. uses actual expenses for Schedule H and for its own
c deduction election through 1988.
         items=.true.
      case(12)
c Hawaii N-11 compares state items with the state standard. HRS
c 235-2.3 and 235-2.4 give the election Hawaii's own amounts, and
c through 1981 Hawaii had its own (Rule 18-235-2.3(d)).
c Keep the old federal tie choice if no expenses would be lost.
         items=.not.in(lawst,2008,2012)
         if(in(lawyr+int(extnd(79)),2008,2012)) items=items.or.
     &      any(d(51:61).ne.0d0).or.d(63).ne.0d0.or.
     &      d(66).ne.0d0.or.(lawyr.le.1975.and.d(64).ne.0d0)
      case(13)
c Compare Idaho expenses even on the federal standard trial.
         independent=idyears.or.idchoice
         items=independent.and.i51.eq.1
      case(16)
c Iowa Code 422.9 allows the larger Iowa deduction.
         items=in(lawst,1992,2022)
      case(17)
c Kansas SB 50 section 10 allows a separate election.
         items=lawst.ge.2021
      case(18)
c KRS 141.081 and Form 740 Schedule A allow Kentucky itemizing
c even when the federal return takes the standard deduction.
         items=.true.
      case(21)
c Maryland Article 81 sec. 281(a-1) allows Schedule A up to
c the zero bracket amount on the federal standard trial.
         independent=in(lawst,1977,1986).and.in(lawyr,1977,1986)
      case(22)
c Massachusetts 830 CMR 62.3.2 allows current gifts. From 2023 the
c year is the one that statax uses, which option 21 doesn't change.
c The law of 2001 keeps the older test.
         malaw=lawyr+int(extnd(79))
         current=lawst.eq.2001.or.(malaw.ge.2023.and.
     &      lawyr.ge.2023.and.any(d(58:60).ne.0d0))
      case(24)
c Minnesota M1M allows half of current gifts above $500.
         current=in(lawst,1999,2017)
c Gifts up to $500 subtract nothing. Through 2012 leave that
c standard trial as it was.
         if(lawst.le.2012.and..not.overcent(d(58)+d(59),500d0))
     &      current=.false.
c Minnesota M1SA allows a separate election from 2018.
         items=lawst.ge.2018
      case(25)
c Mississippi Form 80-108 uses Schedule A as a worksheet.
         independent=lawst.ge.1996
      case(27)
c Montana 15-30-2131 allows independent state itemized deductions.
         items=in(lawst,2008,2009).or.in(lawst,2018,2023)
c MCA 15-30-121 and 122. Keep gifts and the other expenses
c together when comparing the federal standard deduction.
         if(in(lawyr,1977,1986).and.
     &      in(lawyr+int(extnd(79)),1977,1986).and.
     &      (any(d(58:60).gt.0d0).or.in(mtr,58,60))) items=.true.
c The first trial already keeps pre-1987 zero bracket expenses, and
c federal tax, which is Montana's own itemized deduction.
         independent=lawst.le.2017.and.(lawyr.ge.1987.or.
     &      i51.eq.1).and.(any(d(47:61).ne.0d0).or.
     &      d(63).ne.0d0.or.d(66).ne.0d0)
      case(33)
c New York IT-196 permits a separate election from 2018.
         items=lawst.ge.2018
      case(34)
c S.L. 1957-1340 sec. 4(at) and 1979-801 sec. 44.
         independent=in(lawst,1977,1988)
c North Carolina 105-151.26 credits current gifts.
         current=in(lawst,1997,2013)
c North Carolina D-400 Schedule A allows a separate election.
         items=lawst.ge.2018
      case(38)
c Oregon ORS 316.695 allows the larger of standard or itemized.
         items=in(lawst,2008,2009)
         independent=lawst.ge.1978
      case(40)
c Rhode Island RI-1040 allows the larger of standard or Schedule A.
         items=in(lawst,2003,2010).and.any(int(d(2)).eq.[2,3,6])
      case(41)
c S.C. Code 12-7-710 allows a separate election from 1982.
         independent=mintrial.and.in(lawst,1982,1984)
      case(46)
c VT IN-111 allows Schedule A gifts even without itemizing.
         current=lawst.ge.2018.and.any(d(58:60).ne.0d0)
      case(50)
c Wis. Stats. 71.05(3)(a), then 71.09(6r) and 71.07(5).
         items=in(lawst,2008,2009)
         independent=lawst.ge.1977
      end select
c No extra comparison where the standard trial already keeps
c expenses for the state. A dependent may also need them below
c for the federal zero bracket alone.
      independent=independent.and..not.items

c Former IRC 63(e)(2) uses the dependent's actual expenses to
c compute any unused zero bracket even on the standard trial.
c In mode 0 the first trial already established earned income.
      if(in(lawyr,1977,1986).and.d(105).gt.0d0) then
         if(i51.eq.1.or.c(37).lt.c(3)) items=.true.
      endif
      ds=d
      if(i51.eq.0.and..not.items.and.d(105).gt.0d0.and.
     &   lawyr.ge.2021) then
         if(citm(239).lt.0d0.and.in(lawst,2021,2025).and.
     &      any(int(abs(d(6))).eq.(/1,33,38/))) then
            ds(4)=0
            call tcalc2(ds,lawyr,paid)
            return
         endif
      endif

      if(.not.items) then
c Keep qualifying alimony paid (62). It adjusts AGI from 1977.
         ds(50:61)=0
c Save mortgage interest for Form 6251 line 2d only. Restoring
c slot 56 here would also change regular and state deductions.
         if(in(lawyr,1983,1986)) ds(253)=d(56)
         ds(63)=0
c Form 6251 line 2(e) also uses the Schedule A investment
c interest limit on a nonitemizer's return. Preserve both
c inputs for section 163(d) without electing Schedule A.
         if(in(lawyr,1983,1986).and.d(57).gt.0d0) then
            ds(57)=d(57)
            ds(63)=d(63)
            ds(4)=-2
         endif
         ds(66)=0
         if(lawyr.le.1975) ds(64)=0
c Political contributions can earn a credit without Schedule A.
         if(.not.in(lawyr,1972,1986)) ds(65)=0
c Schedule L allows qualified vehicle taxes without itemizing.
         if(in(lawyr,2009,2010)) ds(55)=d(55)
c ERTA section 121 allows cash and property gifts on Form 1040.
         if(gifts.or.current.or.in(lawyr,1982,1986))
     &      ds(58:60)=d(58:60)
c Federal Form 1040 lines 10b (2020) and 12b (2021) allow
c current cash gifts regardless of state law.
         if(in(lawyr,2020,2021)) ds(58)=d(58)
      endif
c Retained expenses must not trigger federal itemization.
      if(i51.eq.1.or.items.or.gifts.or.current.or.
     &   any(ds(58:60).ne.0d0).or.
     &   (lawyr.le.1976.and.ds(62).ne.0d0).or.
     &   (lawyr.le.1978.and.ds(65).ne.0d0)) ds(4)=-2
c In Missouri, itemizing unlocks the MO-A payroll deduction.
c Before the SALT cap this can move state tax back below the
c federal standard deduction. Keep the two elections separate.
      if(abs(d(6)).eq.26.and.in(lawst,1977,2017)) ds(4)=-2
c The same for West Virginia's minimum tax, which the state tax
c deducted on a federal return can bring back. Through 2025 statax
c takes the law year from option 79 and ignores option 21.
      if(abs(d(6)).eq.49.and.
     &   in(lawyr+int(extnd(79)),1984,2009)) ds(4)=-2
c The same for South Carolina's separate filers, whose itemized
c state tax is added back in full.
      if(abs(d(6)).eq.41.and.d(2).eq.6d0.and.
     &   in(lawyr+int(extnd(79)),1991,1994)) ds(4)=-2
c The same for New Mexico in 2010, whose form adds back all of the
c state tax, with no floor at the standard deduction.
      if(abs(d(6)).eq.32.and.lawyr+int(extnd(79)).eq.2010) ds(4)=-2
      call tcalc2(ds,lawyr,paid)
c State tax alone can be more than the standard deduction. Then this
c trial itemizes too. Try the standard deduction itself, and keep it
c if the two taxes together are lower.
c Option 52 can set a larger marginal step than a cent.
      small=fdiff.ne.0d0.and.abs(fdiff).le.1d2
      trynow=i51.eq.0.and.lawyr.ge.1977.and.ds(4).ne.-2d0.and.
     &   c(26).gt.0d0
      if(trynow) then
         cstd=c
         ststd=st
         ds(4)=-2
         call tcalc2(ds,lawyr,paid)
         if((small.and..not.stdwon).or.(.not.small.and.
     &      c(1)+c(74).ge.cstd(1)+cstd(74)-1d-9)) then
            c=cstd
            st=ststd
         endif
      endif

c Keep the original choice on a tie, including unused deductions
c and any switch to federal itemization caused by state tax.
c Slot 254 marks the additional state Schedule A only. Federal
c law still sees the standard election throughout the feedback.
      if(.not.independent) return
      best=c(1)+c(74)
c A step that keeps the standard deduction keeps the state's own
c deductions with it, though itemizing would now cost no more.
      if(i51.eq.0.and..not.(small.and.stdwon.and.
     &   (trynow.or.trybase))) best=min(best,taxitm)
      cstd=c
      ststd=st
      ds=d
      ds(4)=-2
      ds(254)=1
      call tcalc2(ds,lawyr,paid)
      floorst=st(5)
c From 2023 Wisconsin reports the excess over standard in st(6).
      if(abs(d(6)).eq.50.and.lawst.ge.2023) floorst=0d0
c Arkansas items of 1983-97 may help below the standard deduction
c that st(5) reports. In two columns that can be less than st(5).
      if(abs(d(6)).eq.4.and.in(lawst,1983,1997)) floorst=0d0
      if(c(26).ne.0d0.or.st(6).le.floorst.or.
     &   c(1)+c(74).ge.best) then
c Alabama Rule 810-3-15-.17. The standard trial kept gifts
c but dropped other expenses. When both state taxes are zero,
c report the full Schedule A without changing either election.
         if(abs(d(6)).eq.1d0.and.in(lawst,1982,1986).and.
     &      in(lawyr,1982,1986).and.cstd(74).eq.0d0.and.
     &      c(74).eq.0d0.and.cstd(26).eq.0d0) then
            call stategifts(d,cash,asset)
            if(cash+asset.gt.0d0) ststd(6)=max(ststd(6),st(6))
         endif
         c=cstd
         st=ststd
      endif
      end subroutine standardtrial
      end
