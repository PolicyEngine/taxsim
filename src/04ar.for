     
      subroutine artax(d,c,statax,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255),dd(255)
      common/oneage/iowner
      logical arfree,exempt
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/first(12),taxbc,rest(12)
      common/mtrstep/fdiff,mtr
c Tax by the printed tables, and whether a low income table is used.
      logical lowrow,rows
      common/arprint/printed,lowrow,rows
      logical, save :: baserow(2)=.false.
      double precision, save :: basetax(2)=0d0,basepr(2)=0d0
c Gross income, for the low income table of 2003-06 in artax77.
      common/arincc/arinc
c .true.   forage65 special credit
c .false.  for deduction
c giveup leaves the pension exemption unused, without the credit,
c to open the low income table (Act 95 of 1991, sec. 2).
c lone is the only spouse who claims the exemption, 1 or 2. The
c other may take the credit: "Any taxpayer age 65 or over not
c claiming a retirement income exemption" (booklets, and Act 27 of
c 1989, 3rd Ex., sec. 1(d), from 1989). These trials come first,
c and must beat the others by more than lost digits.
      one=1d20
      two=1d20
      lone=1
      dd=d
      arinc=argross(dd,c,law)
      exempt=arfree(dd,arinc,law)
      if(law.le.2020) then
c AR1000F line 19 (2018). Federal Schedule E already includes
c S corporation income from 1987 on. Option 86 supplies the total.
         if(d(101).ge.1987) dd(213)=0d0
         pension=dd(20)+dd(72)
         if(law.le.2017) pension=pension+c(82)
         call penalloc(dd,pension,55,pent,pens)
         if(law.ge.1989.and.iowner.gt.0.and.dd(9).gt.0d0
     &      .and.pension.gt.0d0) then
c Try the other spouse's 65 Special credit with the exemption.
            lone=iowner
            call artrial(dd,c,one,law,.false.,.false.,lone)
         elseif(law.ge.1989.and.min(pent,pens).gt.0d0) then
            call artrial(dd,c,one,law,.false.,.false.,1)
            call artrial(dd,c,two,law,.false.,.false.,2)
            if(two.lt.one) lone=2
         endif
         statup=1d20
         call artrial(dd,c,statcrd,law,.true.,.false.,0)
         if(law.ge.1991.and.pension.gt.0d0)
     &      call artrial(dd,c,statup,law,.false.,.true.,0)
         call artrial(dd,c,statax,law,.false.,.false.,0)
         if(min(one,two).lt.min(statcrd,statup,statax)-1d-7) then
            call artrial(dd,c,statax,law,.false.,.false.,lone)
         elseif(statup.lt.min(statcrd,statax)) then
            call artrial(dd,c,statax,law,.false.,.true.,0)
         elseif(statcrd.lt.statax) then
            call artrial(dd,c,statax,law,.true.,.false.,0)
         endif
      elseif(law.ge.2021) then
c No giveup trial is needed here. The spec65 one has no age test.
c It gives up the exemption, and under 65 its credit is zero.
         call penalloc(dd,dd(20)+dd(72),55,pent,pens)
         prtax=1d20
         if(iowner.gt.0.and.dd(9).gt.0d0.and.max(pent,pens)
     &      .gt.0d0) then
            lone=iowner
            call artax21(dd,c,one,law,.false.,lone)
            prtax=min(prtax,printed)
         elseif(min(pent,pens).gt.0d0) then
            call artax21(dd,c,one,law,.false.,1)
            prtax=min(prtax,printed)
            call artax21(dd,c,two,law,.false.,2)
            prtax=min(prtax,printed)
            if(two.lt.one) lone=2
         endif
       if(extnd(30).eq.104) write(*,*)'spec65 false'
         call artax21(dd,c,statax,law,.false.,0)
         prtax=min(prtax,printed)
       if(extnd(30).eq.104) write(*,*)'spec65 true'
         call artax21(dd,c,statcrd,law,.true.,0)
         prtax=min(prtax,printed)
         if(min(one,two).lt.min(statcrd,statax)-1d-7) then
            call artax21(dd,c,statax,law,.false.,lone)
         elseif(statax.lt.statcrd) then
            call artax21(dd,c,statax,law,.false.,0)
         else 
            call artax21(dd,c,statax,law,.true.,0)
         endif
c The default smooths the regular tax, but not the low income
c tables. If the marginal pass goes from one to the other, take the
c change from the printed amounts of both. rows is false where no
c printed row applies. Keep each trial and run separate.
         if(rows) then
            k=1
            if(d(4).eq.-1d0) k=2
            if(fdiff.eq.0d0) then
               baserow(k)=lowrow
               basetax(k)=statax
               basepr(k)=prtax
            elseif(lowrow.neqv.baserow(k)) then
               statax=basetax(k)+prtax-basepr(k)
            endif
         endif
      endif
      if(exempt) then
         statax=0d0
         taxbc=0d0
      endif
      return
      end

c Clear what aidends keeps of the last return before each new one.
      subroutine arcalc(d,lawyr)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      common/mtrstep/fdiff,mtr
      common/arheld/iheld(0:4)
      common/arelect/ielect(0:3,2)
      logical uisplit,in
      common/uisplitc/uisplit
      logical haspui,webui,savedui
      common/puicol/haspui,webui
      common/xcom/x(55)
      common/arui/uishare
      dimension d(255)
      if(fdiff.eq.0d0) iheld=9
      if(fdiff.eq.0d0) ielect=0
c Treat headerless GET as having both columns only for this rule.
      savedui=uisplit
      if(webui.and.d(6).eq.4.and.d(2).eq.2.and.
     &   in(lawyr+int(extnd(79)),2022,2025)) uisplit=.true.
c With only the spouse's pay named the primary owns ui less sui,
c also where pui is blank, which reads as 0. Else share the excess,
c including the marginal ui increase.
      uishare=0d0
      if(d(6).eq.4.and.d(2).eq.2.and.uisplit.and.haspui.and.
     &   in(lawyr+int(extnd(79)),2022,2025).and.
     &   x(21).gt.x(35)+x(36)+.005d0.and.
     &   .not.(x(35).le.0d0.and.x(36).gt.0d0)) then
         uishare=.5d0*(d(82)-x(35)-x(36))
      endif
      call tcalc(d,lawyr)
      uisplit=savedui
      end

c AR2441 uses the ordinary limits even with a 2021 federal return.
      double precision function arcare(d,c,form)
      implicit double precision(a-h,o-z)
      logical form
      dimension d(255),c(255),profit(6)
      arcare=0d0
      if(d(2).eq.6.or.d(105).gt.0d0) return
      cost=min(2,numlt(13,d))*3000d0
      if(cost.le.0d0.or.d(64).le.0d0) return
c Lines 4-5 include losses and deduct Schedule SE line 13.
      iyr=int(d(101))
      if(form) then
         cost=min(cost,wdollar(d(64),d))
         call cprofits(d,profit)
         f=stflate(d)
         do k=1,int(d(7))
            j=3*k-2
            wage=f*d(84+k)
            tax=f*c(208+k)
            half=0d0
            if(iyr.ge.1990) half=anint(.5d0*tax)
            if(iyr.eq.2011.or.iyr.eq.2012)
     &         half=anint(f*c(250+k))
            if(iyr.ge.2013) half=.5d0*tax+
     &         seline(iyr,tax,wage,profit(j),profit(j+1),profit(j+2))
            earn=anint(rndup(wage))-half
            do i=j,j+2
               earn=earn+anint(rndup(profit(i)))
            enddo
            cost=min(cost,earn/f)
         enddo
         agi=vtline1(d,c,ssline)
         rate=cdccrate(2020,agi,0d0)
      else
         call carejoint(d,iyr,primary,spouse)
         cost=min(cost,d(64),primary)
         if(d(7).eq.2) cost=min(cost,spouse)
         steps=max(0d0,(cleanfagi(d,c)-15000d0)/2000d0)
         rate=.01d0*max(20d0,35d0-steps)
      endif
      arcare=max(0d0,cost)*rate
      end

c Ark. Code 26-51-301(b): "exempt from state individual income tax"
c below a gross income set by filing status. (g) and (h) bar people
c with other income, with the $6,000 exemption and with itemized
c deductions only from the low income table. The statute names no
c separate filers. Through 2006 the table itself gives this zero.
      logical function arfree(d,gross,law)
      implicit double precision(a-h,o-z)
      parameter(last=2025)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),limit(5,2007:last)
      double precision limit
c Single, head with 0 or 1 dependents and with 2 or more, joint with
c 0 or 1 and with 2 or more. Income has to be "less than" the limit
c from 2010. Before, it "does not exceed" a whole dollar (Act 195
c of 2007).
      data limit/
     7 10200.01d0,14500.01d0,14500.01d0,17200.01d0,20700.01d0,
     8 10506.01d0,14935.01d0,14935.01d0,17716.01d0,21321.01d0,
     9 10526.01d0,14963.01d0,14963.01d0,17749.01d0,21361.01d0,
     & 10682d0,15185d0,15185d0,18012d0,21677d0,
     1 10941d0,15553d0,18540d0,18449d0,22203d0,
     2 11222d0,15953d0,19017d0,18923d0,22774d0,
     3 11412d0,16224d0,19339d0,19244d0,23160d0,
     4 11592d0,16480d0,19645d0,19548d0,23526d0,
     5 11644d0,16554d0,19734d0,19636d0,23632d0,
     6 11737d0,16687d0,19892d0,19794d0,23822d0,
     7 11970d0,17019d0,20287d0,20187d0,24295d0,
     8 12260d0,17431d0,20778d0,20675d0,24883d0,
     9 12493d0,17762d0,21173d0,21068d0,25356d0,
     & 12675d0,18021d0,21482d0,21375d0,25726d0,
     1 13055d0,18561d0,22126d0,22016d0,26497d0,
     2 13447d0,19118d0,22790d0,22676d0,27292d0,
     3 13850d0,19692d0,23473d0,23357d0,28111d0,
     4 14266d0,20283d0,24177d0,24058d0,28954d0,
c The 2025 booklet prints 28,723 in its filing table, but its low
c income table is tax free through 29,722.
     5 14644d0,20821d0,24819d0,24696d0,29723d0/
      arfree=.false.
      mst=int(d(2))
      if(law.lt.2007.or.mst.eq.3.or.mst.eq.6) return
      i=1
      if(mst.ge.4) i=2
      if(mst.eq.2) i=4
      if(i.gt.1.and.d(8).ge.2) i=i+1
      if(extnd(88).ge.1d0) then
         arfree=wdollar(gross,d).lt.wcent(limit(i,law),d)
      else
         arfree=wcent(gross,d).lt.wcent(limit(i,law),d)
      endif
      end

c Gross income is "all income (before deductions)" but what the
c booklets list as exempt: Social Security, and unemployment pay
c through 2017 and in 2020 and 2021. The $6,000 exemption counts, and
c so does all of a gain. A loss or an adjustment is a deduction. Reg.
c 3.26-51-404(a)(1) says so for businesses that make, sell or mine
c goods. Treat all losses alike. TAXSIM has only net amounts, so take
c the positive part of each input, and of each spouse's wages.
      double precision function argross(d,c,law)
      implicit double precision(a-h,o-z)
      logical in
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255)
      integer list(10)
      double precision lines(17)
      data list/68,70,73,74,75,76,77,78,79,213/
c Use whole-dollar receipts for the filing and low-table limits.
      if(extnd(88).ge.1d0.and.law.ge.2021.and.
     &   int(d(101))+int(extnd(79)).le.2025) then
         lines=[d(12)-.001d0,max(0d0,d(85))+max(0d0,d(86)),
     &      d([14,19,20,21,23,24,72]),d(17)-d(216),d(216),
     &      d(211:212),d(214:215),d(68),d(70)]
         argross=sum([(wdollar(max(0d0,lines(k)),d),k=1,17)])
         if(law.ne.2021) argross=argross+wdollar(d(82),d)
         if(extnd(86).gt.0d0) then
            argross=argross+wdollar(max(0d0,c(8)),d)
         else
            do k=3,10
               argross=argross+wdollar(max(0d0,d(list(k))),d)
            enddo
         endif
         return
      endif
      gross=max(0d0,d(12)-.001d0/stflate(d))
     &     +max(0d0,d(11)-min(0d0,d(85))-min(0d0,d(86)))
     &     +sum(max(0d0,d([14,19,20,21,23,24,72])))
     &     +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &     +max(0d0,d(211))+max(0d0,d(212))
     &     +max(0d0,d(214))+max(0d0,d(215))
      if(in(law,2018,2019).or.law.ge.2022) gross=gross+d(82)
c Gains, then Schedule E. Option 86 supplies all of Schedule E.
      do k=1,10
         if(k.gt.2.and.extnd(86).gt.0d0) exit
         gross=gross+max(0d0,d(list(k)))
      enddo
      if(extnd(86).gt.0d0) gross=gross+max(0d0,c(8))
      argross=gross
      end

c What losses take off Arkansas adjusted income in 1987-97: each
c spouse's own, and those that the input gives for both. TAXSIM has
c only net amounts, as in argross. Schedule E and capital losses
c count as far as c(8) and capgn hold them.
      subroutine arloss(d,c,capgn,own,spouse,both)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      common/xcom/x(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255)
      double precision net
      integer list(7)
      data list/73,74,75,76,77,78,79/
      own=max(0d0,-d(85))+max(0d0,d(216)-d(17))
     &   +max(0d0,-d(211))+max(0d0,-d(212))
      spouse=max(0d0,-d(86))+max(0d0,-d(216))
      if(d(2).eq.2d0) spouse=spouse
     &   +max(0d0,-d(214))+max(0d0,-d(215))
      both=sum(max(0d0,-d([14,19,20,23,24,72])))
c Before 1987 capgn can hold only the taxed part of a net gain. The
c rest isn't a loss.
      net=d(68)+d(70)
      if(net.le.0d0) net=capgn
      if(min(d(68),d(70)).lt.0d0) both=both
     &   +max(0d0,max(0d0,d(68))+max(0d0,d(70))-net)
c From 1987 c(8) holds S corporation income, which artax has cleared.
c In earlier federal years it stands by itself.
      scorp=0d0
      if(d(101).lt.1987d0) then
         both=both+max(0d0,-d(213))
      elseif(isexe) then
         scorp=x(28)/stflate(d)
      endif
      gains=max(0d0,scorp)+sum(max(0d0,d(list)))
      if(extnd(86).gt.0d0) then
         both=both+max(0d0,-c(8))
      elseif(min(scorp,minval(d(list))).lt.0d0) then
         both=both+max(0d0,gains-c(8))
      endif
      end

      subroutine artrial(d,c,statax,law,spec65,giveup,lone)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),cc(255)
      logical spec65,giveup
      common/calc/hy,rent,agi,other(22)
c AR3 lines 1-4. The pension exclusion and the 65 Special
c credit give different AGIs. Use the AGI from this trial,
c skipping ineligible trials. From 2018 artax77 uses AR AGI
c directly for both the medical and miscellaneous floors.
      call artax77(d,c,statax,law,spec65,giveup,lone)
      if(law.lt.1987.or.law.ge.2018.or.statax.eq.1e20) return
c Act 382 of 1987 adopted IRC 213. AR3 lines 3A and 3B
c retain the 7.5% floor for either spouse 65+ through 2016.
      pct=.075d0
      if(law.eq.2017.or.(law.ge.2013.and.d(9).lt.1)) pct=.1d0
      edical=max(0d0,sum(d(47:49))-pct*max(0d0,agi))
c Replace only the medical amount in gross federal items.
c Option 79 can select a federal year before slot 230.
      fedmed=c(230)
      if(d(101).lt.1977.and.c(30).gt.0d0) fedmed=c(20)
      if(edical.eq.fedmed) return
      cc=c
      cc(30)=c(30)-fedmed+edical
      call artax77(d,cc,statax,law,spec65,giveup,lone)
      end

      subroutine testar
      implicit double precision(a-h,o-z)
      dimension d(255)
      do i=1,2
         do j=0,2
            d(7)=i
            d(8)=j
            do k=15000,30000,5000
               agi=k
               call taxlow(agi,d,2024,tax,0d0,0d0)
            enddo
         enddo
      enddo
      stop
      end
      subroutine taxlow(agi,d,law,tlitt,tol,bump)
      implicit double precision(a-h,o-z)
      parameter(last=2025)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255)
      integer low(7,5,2021:last),t(7),to,first,artlow

c Low Income Tax Tables of the AR1000F booklets: a row for each $100
c of AGI (line 25). A line for each table: the last income without
c tax, the end of the table, the tax of the first row after the zero,
c and what each row adds. Then, if the steps change, the end of the
c row where they do, its tax and what each later row adds. Taxes are
c in tenths of a dollar. Rounded, half up, they give every printed
c amount.
c Single, head of household or surviving spouse with 0 or 1
c dependents and with 2 or more, joint with 0 or 1 and 2 or more.
      data low/
     1 13054,15700, 270, 70,     0,   0,  0,
     1 18560,22600, 618, 94,     0,   0,  0,
     1 22125,26000, 862,124, 25900,7320,140,
     1 22015,26100, 700,104,     0,   0,  0,
     1 26496,32200, 996,104, 28100,4530,120,
     2 13446,16000, 260, 70,     0,   0,  0,
     2 19117,23300, 622, 94,     0,   0,  0,
     2 22789,26600, 856,124,     0,   0,  0,
     2 22675,26700, 714,104,     0,   0,  0,
     2 27291,33100,1018,104, 28900,2688,119,
     3 13849,16500, 270, 70,     0,   0,  0,
     3 19691,23900, 636, 94,     0,   0,  0,
     3 23472,27400, 894,124, 27400,5740,124,
     3 23356,27500, 724,104,     0,   0,  0,
     3 28110,34100,1050,104, 29800,2720,117,
     4 14265,17000, 270, 70,     0,   0,  0,
     4 20282,24600, 652, 94,     0,   0,  0,
     4 24176,28200, 916,124,     0,   0,  0,
     4 24057,28300, 746,104,     0,   0,  0,
     4 28953,35100,1080,104, 30600,2746,109,
     5 14643,17500, 290, 70, 14800, 330, 70,
     5 20820,25300, 672, 94,     0,   0,  0,
     5 24818,29000, 944,124,     0,   0,  0,
     5 24695,29000, 768,104,     0,   0,  0,
     5 29722,36100,1114,104, 31500,2889,109/

      if(int(d(101))+int(extnd(79)).gt.last) then
         call taxlow26(agi,d,tlitt,tol,bump)
         return
      endif
      i=1
      if(int(d(2)).eq.4) i=2
      if(int(d(2)).eq.2) i=4
      if(i.gt.1.and.d(8).ge.2) i=i+1
      t=low(:,i,law)
c The default takes the printed rows too: a line between them would
c put some returns further from the booklet. The rows hold whole
c dollars, so $25,800.49 is in the row that ends at $25,800.
      dollar=wdollar(agi-bump,d)
      tlitt=0d0
      if(dollar.gt.t(2)) then
         tlitt=1d20
      elseif(dollar.gt.t(1)) then
         first=100*((t(1)+100)/100)
         to=100*ceiling(dollar/100d0)
         to=min(t(2),max(first,to))
         tlitt=artlow(t,to)
      endif
      if(int(extnd(30)).eq.104) write(*,*) 'taxlow',i,agi,tlitt
      end

c The printed tax of the row that ends at to, from a line of low.
      integer function artlow(t,to)
      implicit none
      integer t(7),to
      if(t(5).gt.0.and.to.ge.t(5)) then
         artlow=(t(6)+t(7)*((to-t(5))/100)+5)/10
      else
         artlow=(t(3)+t(4)*(to/100-(t(1)+100)/100)+5)/10
      endif
      end

c Years after 2025 have no printed table yet. They keep the older
c estimate from the 2025 amounts: by default a line from zero income
c to the end of the table.
      subroutine taxlow26(agi,d,tlitt,tol,bump)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),tab(4,5)
c Start, end, first and last tax, in the order of taxlow
      data tab/
     5 14701,17500,33,222, 20820,25300,67,481, 24818,29000,94,603,
     j 24695,29000,77,524, 29722,36100,111,790/
      i=1+int(min(2d0,d(8)))
      if(int(d(7)).eq.2) i=max(4,i+2)
      start=tab(1,i)
      finish=tab(2,i)
      stax=tab(3,i)
      ftax=tab(4,i)
      whole=wcent(agi-bump,d)
      if(whole.gt.wcent(finish,d)) then
         tlitt=1d20
      elseif(int(extnd(88)).eq.0) then
         tlitt=agi*(ftax/finish)
      elseif(whole.lt.wcent(start,d)) then
         tlitt=0d0
      else
         rate=(ftax-stax)/(finish-start)
         tlitt=min(ftax,stax+rate*max(0d0,agi-start)+50d0*rate)
      endif
      if(int(extnd(88)).ne.0.and.int(d(2)).eq.1.and.
     &   agi.le.14701d0+tol) tlitt=29d0
      end

c      subroutine arlook(table,taxinc,m,n,statax,law,rt,d)
c      implicit double precision(a-h,o-z)
c      parameter(last=2024)
c      dimension table(2,m),tabtop(3,2021:last),d(255)
c      data tabtop/84500d0,5.9d0,687.5d0,  87001d0,4.7d0,627.2d0, 
c     &            89601d0,4.7d0,583.7d0,  92301d0,4.9d0,397.4d0/  
c      
c      if(taxinc.lt.tabtop(1,law)) then
c         call look(table,taxinc,m,n,statax,1d0,0d0,rt,d)
c      else
c         rt=tabtop(2,law)/100d0
c         exc=taxinc-tabtop(1,law)
c         offset=.01d0*exc
c         statax=rt*taxinc-max(0d0,offset)
c     & int(exc),int(offset),int(statax)
c      endif
c      return
c      end

      double precision function atcqif(taxinc,base,law,rows)
c Additional credit for timely filers (AR1000F worksheets). It
c falls $5 for each $100, or part of it, over the limit. With
c option 88 use those steps on whole-dollar income (base, which
c leaves out the added dividend). The default is smooth, except
c beside a printed row of the low income tables (rows).
      implicit double precision(a-h,o-z)
      logical rows
      common /psubr/ dummy(13),extnd(0:100)
      parameter(last=2025)
      dimension atca(2,2022:last)
      data atca/
     2 24300d0,60d0, 25000d0,60d0, 25800d0,60d0, 26500,60/
      excess=0d0
      if(law.ge.2022) then
         excess=max(0d0,taxinc-atca(1,law))
         if(rows.or.extnd(88).ge.1d0) excess=100d0*
     &      ceiling(min(1d2,max(0d0,anint(rndup(base))-atca(1,law))
     &      /100d0))
         atcqif=max(0d0,atca(2,law)-(5d0/100d0)*excess)
      else
         atcqif=0d0
      endif
      return
      end

c AR1000F lines 27-28. Split the standard deduction equally
c and itemized deductions in proportion to each spouse's AGI.
c mill is the CSV dividend increment still inside agi.
      subroutine arnet21(d,form,items,law,mill,agi,agih,agiw,stded,
     &                   xitded,taxinc,taxinh,taxinw,columns)
      implicit double precision(a-h,o-z)
      double precision mill,columns(2),items(2)
      logical itemize,form
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255)
      agix=max(0d0,agi)
      edical=max(0d0,d(47)+d(48)+d(49)-.1d0*agix)
      tmisc=max(0d0,d(63)-.02d0*agix)
      xitded=edical+d(51)+d(54)+d(56)+argift(d,agi-mill,law)+tmisc
     &      +d(66)
c Test line 27 without the dividend in either AGI floor.
      clean=max(0d0,agi-mill)
      amount=xitded-edical-tmisc
     &   +max(0d0,d(47)+d(48)+d(49)-.1d0*clean)
     &   +max(0d0,d(63)-.02d0*clean)
c Use AR3 line 30 for the election, keeping actual items for output.
c The joint return keeps the larger deduction.
      if(form) then
         itemize=items(1).gt.stded
      elseif(extnd(88).ge.1d0) then
         itemize=wdollar(amount,d).gt.wdollar(stded,d)
      else
         itemize=wcent(amount,d).gt.wcent(stded,d)
      endif
      deduc=stded
      if(itemize) deduc=xitded
      taxinc=max(0d0,agi-deduc)
      taxinh=0d0
      taxinw=0d0
      if(d(7).ne.2) return
c Return the itemized columns for comparison with two standards.
      deduc=xitded
c AR3 lines 30-35, 2021-25. Use the two whole-dollar AGIs,
c without the dividend marker. Round the percentage first,
c then the primary deduction. The spouse takes the balance.
      if(form) then
         primary=columns(1)
         spouse=columns(2)
         total=primary+spouse
         if(total.ne.0d0) then
            pct=anint(100d0*primary/total)
            deduc=items(2)
            part=anint(deduc*pct/100d0)
            taxinh=max(0d0,primary-part)
            taxinw=max(0d0,spouse-(deduc-part))
            return
         endif
      endif
      share=.5d0
      if(agih+agiw.ne.0d0)
     &   share=agih/(agih+agiw)
      taxinh=max(0d0,agih-deduc*share)
      taxinw=max(0d0,agiw-deduc*(1d0-share))
      end

c Inflation relief, Act 1 of 2022 (3rd Ex.), sec. 6 and
c Act 6 of 2023 (1st Ex.), sec. 4. Column 2 is joint only.
      double precision function arrelief(taxinc,m,law,tol)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      double precision icrda(4,2,2022:2023)
c Maximum credit, reduction per step, step width, threshold.
      data icrda/
     2 150,10,1000,87000, 300,20,2000,174000,
     3 150,10,1000,89600, 300,20,2000,179200/

c Resolve roundoff at whole-dollar boundaries, including $1.
c Large offsetting inputs must not hide a real $0.001 increase.
      base=taxinc
      if(abs(base-anint(base)).le.min(tol,.0005d0)) base=anint(base)
      arrelief=0d0
c AR1000F: "Round all amounts to the nearest dollar".
      if(int(extnd(88)).eq.1) base=anint(rndup(base))
c The credit needs $1 of net income, in cents or whole dollars.
      if(anint(100*rndup(base))/100.lt.1d0) return
      excess=max(0d0,base-icrda(4,m,law))
c TAXSIM's ceil leaves fractional steps intact unless option 88=1.
      steps=excess/icrda(3,m,law)
      if(steps.ge.icrda(1,m,law)/icrda(2,m,law)) return
      arrelief=icrda(1,m,law)-icrda(2,m,law)*ceil(steps)
      end

c AR1000F lines 28-29. See doc/ar-tax-table.md for the printed
c rows, including the shift above $75,000 and the tie rules.
      double precision function artable(tab,n,law,net,tol)
      implicit double precision(a-h,o-z)
      double precision tab(3,n),net,mid
      dimension top(2020:2025),base(2020:2025)
      data top/88000,91000,94000,3*100000/
      data base/4989,5119,4436,4544,3811,3809/

c Round line 28 half up. Allow arithmetic noise at the half
c dollar without losing a real mill to large offsetting inputs.
      y=anint(net+min(tol,.0005d0))
      if(y.gt.top(law)) then
c The booklet's excess formula starts at the last printed tax.
c Multiply by the rate in mills before dividing to preserve ties.
         rate=anint(tab(2,n)*10d0)
         artable=base(law)+anint((y-top(law))*rate/1000d0)
         return
      endif
c $74,900 through $75,000 share a row. Subsequent rows start
c at $75,001, $75,101, ... and use the lower bound plus $50.
      if(y.lt.75000d0) then
         mid=100d0*aint(y/100d0)+50d0
      elseif(y.eq.75000d0) then
         mid=74950d0
      else
         mid=100d0*aint((y-1d0)/100d0)+51d0
      endif
      call tminus(tab,n,mid,tax,rate)
c The 2022 and 2023 tables round exact half-dollar ties down.
      mills=nint(tax*1000d0)
      if(law.eq.2022.or.law.eq.2023) then
         artable=(mills+499)/1000
      else
         artable=(mills+500)/1000
      endif
      end

c Compare marker-free cents but apply the rate to actual income.
c A projected year's limit is rounded to a cent as well.
      subroutine arbracket(tab,n,y,base,d,tax,rt)
      implicit double precision(a-h,o-z)
      dimension tab(3,n),d(255)
      cents=wcent(base,d)
      do i=1,n-1
         if(cents.le.wcent(tab(1,i),d)+1d-6) exit
      enddo
      rt=tab(2,i)/100
      tax=y*rt-tab(3,i)
      end

      subroutine artax21(d,c,statax,law,spec65,lone)
c lowa is wrong - why defined for 2022+ but not used
c https://www.arkansasonline.com/news/2021/jun/22/arkansas-individual-income-tax-rates-explained/
      implicit double precision(a-h,o-z)
      parameter(last=2025)
      logical spec65,in,relief,isexe,agevars,depvars,ispuf,usetab
      logical uisplit,halves,uiopen,later,lowrow,rows,needtol,form
      common/mtrstep/fdiff,mtr
      common/arelect/ielect(0:3,2)
      double precision net(2,2),clean(2,2),due(2),rates(2,2)
      double precision timely(2,2),infl(2,2),before(2)
      common/arui/uishare
      common/arprint/printed,lowrow,rows
      common/arincc/arinc
      common/uisplitc/uisplit
      common/xcom/x(55)
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255)
      dimension stda(2021:last)
      double precision shared(8),adjust(5),columns(2),items(2)
      dimension pcra(2021:last)
      dimension tab(3,52,2021:last)
      integer, parameter :: nrows(2021:last)=[12,52,50,37,37]
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxint,taxins,statt,stats
      namelist/ar04/atcqi,penexc,tlitt,taxinh,taxinw,pecrd,
     & spec65crd,pent,pens,taxinc,taxreg,taxcmb1,
     & agih,agiw,fcrdj,fcrdh,fcrdw

      data stda/2200d0,2270d0,2340d0,2410d0,2470d0/
     
c 
      data pcra/5*29d0/

c The 2021 sheet prints whole dollars too: up to 49 cents over the
c last dollar of a bracket keep its rate.
      data tab(:,1:nrows(2021),2021)/
     & 4799.49d0,0.0,0.00, 9499.49d0,2.0,95.98,
     & 14299.49d0,3.0,190.97, 23599.49d0,3.4,248.17,
     & 39699.49d0,5.0,439.96, 84500.49d0,5.9,797.25,
     & 85500.49d0,5.9,687.50, 86500.49d0,5.9,587.50,
     & 87900.49d0,5.9,487.50, 89000.49d0,5.9,387.50,
     & 90100.49d0,5.9,287.50,
     & 1d20,5.9,247.50/

      data tab(:,1:nrows(2022),2022)/
     &  5099,0.00,  0.00, 10299,2.00,101.98, 14699,3.00,204.97, 
     & 24299,3.40,263.77, 87000,4.90,628.25, 87100,4.90,627.20, 
     & 87200,4.90,617.20, 87300,4.90,607.20, 87400,4.90,597.20, 
     & 87600,4.90,587.20, 87700,4.90,577.20, 87800,4.90,567.20, 
     & 87900,4.90,557.20, 88000,4.90,547.20, 88100,4.90,537.20, 
     & 88200,4.90,527.20, 88300,4.90,517.20, 88400,4.90,507.20, 
     & 88500,4.90,497.20, 88600,4.90,487.20, 88700,4.90,477.20, 
     & 88800,4.90,467.20, 88900,4.90,457.20, 89000,4.90,447.20, 
     & 89100,4.90,437.20, 89200,4.90,427.20, 89300,4.90,417.20, 
     & 89400,4.90,407.20, 89500,4.90,397.20, 89600,4.90,387.20, 
     & 89700,4.90,377.20, 89800,4.90,367.20, 89900,4.90,357.20, 
     & 90000,4.90,347.20, 90100,4.90,337.20, 90200,4.90,327.20, 
     & 90300,4.90,317.20, 90400,4.90,307.20, 90500,4.90,297.20, 
     & 90600,4.90,287.20, 90700,4.90,277.20, 90800,4.90,267.20, 
     & 90900,4.90,257.20, 91100,4.90,247.20, 91200,4.90,237.20, 
     & 91300,4.90,227.20, 91400,4.90,217.20, 91500,4.90,207.20, 
     & 91600,4.90,197.20, 91700,4.90,187.20, 91800,4.90,177.20, 
     & 1d20,4.90,167.20/

c DFA 2023 Indexed Tax Brackets: 0% bracket is $0 to $5,299
      data tab(:,1:nrows(2023),2023)/
     &  5299,0.00,  0.00,  10599,2.00,105.98,  15099,3.00,211.97, 
     & 24999,3.40,272.37,  89600,4.70,597.35,  89700,4.70,583.70, 
     & 89800,4.70,573.70,  89900,4.70,563.70,  90000,4.70,553.70, 
     & 90200,4.70,543.70,  90300,4.70,533.70,  90400,4.70,523.70, 
     & 90500,4.70,513.70,  90600,4.70,503.70,  90700,4.70,493.70, 
     & 90800,4.70,483.70,  90900,4.70,473.70,  91100,4.70,463.70, 
     & 91200,4.70,453.70,  91300,4.70,443.70,  91400,4.70,433.70, 
     & 91500,4.70,423.70,  91600,4.70,413.70,  91700,4.70,403.70, 
     & 91800,4.70,393.70,  91900,4.70,383.70,  92000,4.70,373.70, 
     & 92100,4.70,363.70,  92200,4.70,353.70,  92300,4.70,343.70, 
     & 92400,4.70,333.70,  92500,4.70,323.70,  92600,4.70,313.70, 
     & 92700,4.70,303.70,  92800,4.70,293.70,  92900,4.70,283.70, 
     & 93000,4.70,273.70,  93100,4.70,263.70,  93200,4.70,253.70, 
     & 93300,4.70,243.70,  93400,4.70,233.70,  93500,4.70,223.70, 
     & 93600,4.70,213.70,  93800,4.70,203.70,  93900,4.70,193.70, 
     & 94000,4.70,183.70,  94100,4.70,173.70,  94200,4.70,163.70, 
     &100000,4.70,153.70,   1d20,4.70,153.70/

      data tab(:,1:nrows(2024),2024)/
     &  5499,0.00,  0.00, 10899,2.00,109.98, 15599,3.00,218.97,
     & 25699,3.40,281.37, 92300,3.90,409.86, 92400,3.90,397.40,
     & 92500,3.90,387.40, 92600,3.90,377.40, 92700,3.90,367.40,
     & 92800,3.90,357.40, 92900,3.90,347.40, 93000,3.90,337.40,
     & 93100,3.90,327.40, 93200,3.90,317.40, 93300,3.90,307.40,
     & 93400,3.90,297.40, 93500,3.90,287.40, 93600,3.90,277.40,
     & 93700,3.90,267.40, 93800,3.90,257.40, 93900,3.90,247.40,
     & 94000,3.90,237.40, 94100,3.90,227.40, 94200,3.90,217.40,
     & 94300,3.90,207.40, 94500,3.90,197.40, 94600,3.90,187.40,
     & 94700,3.90,177.40, 94800,3.90,167.40, 94900,3.90,157.40,
     & 95000,3.90,147.40, 95100,3.90,137.40, 95200,3.90,127.40,
     & 95300,3.90,117.40, 95400,3.90,107.40, 95500,3.90,97.40,
     &  1d20,3.90, 87.40/

c From 2025_TaxBrackets.pdf (TI<=,rate,minus adjustment)
      data tab(:,1:nrows(2025),2025)/
     &  5599,0.00,  0.00,  11199,2.00,111.98,  15999,3.00,223.97,
     & 26399,3.40,287.97,  94700,3.90,419.96,  94800,3.90,399.30,
     & 94900,3.90,389.30,  95000,3.90,379.30,  95100,3.90,369.30,
     & 95200,3.90,359.30,  95300,3.90,349.30,  95400,3.90,339.30,
     & 95500,3.90,329.30,  95600,3.90,319.30,  95700,3.90,309.30,
     & 95800,3.90,299.30,  95900,3.90,289.30,  96000,3.90,279.30,
     & 96100,3.90,269.30,  96200,3.90,259.30,  96300,3.90,249.30,
     & 96400,3.90,239.30,  96500,3.90,229.30,  96600,3.90,219.30,
     & 96700,3.90,209.30,  96800,3.90,199.30,  96900,3.90,189.30,
     & 97000,3.90,179.30,  97100,3.90,169.30,  97200,3.90,159.30,  
     & 97300,3.90,149.30,  97400,3.90,139.30,  97500,3.90,129.30, 
     & 97600,3.90,119.30,  97700,3.90,109.30,  97800,3.90, 99.30,
     & 1d20, 3.90, 89.30/      

      statax=1e20
      atcqi=0d0
      m=max(1,int(d(7)))
      mst=m
      if(int(d(2)).eq.4) mst=3
      agih=0
      agiw=0
      relief=in(law,2022,2023)
      usetab=extnd(88).ge.1d0
      later=int(d(101))+int(extnd(79)).gt.last
      form=usetab.and..not.later
c Without a sui column splitagi halves taxed unemployment pay, and
c whether it is the primary's is open (#518), as it is for the
c household's ui above pui plus sui when both columns exist.
c For 2022-25 arcalc shares only that unnamed remainder.
c Keep the older columns and low income table treatment for
c projections beyond 2025.
c The CSV's own amount leaves out the cent that mtr=82 adds.
      unemp=d(82)
      if(isexe) unemp=max(x(21),x(35)+x(36))
      halves=later.and.mst.eq.2.and.unemp.gt.0d0.and.
     &   (.not.uisplit.or.x(21).gt.x(35)+x(36)+.005d0)
c No printed tax here, and none left from the call before.
      if(lone.gt.0.and.halves) then
         printed=1d20
         return
      endif
      
c Pension exclusion can't be taken with pension credit
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens)
      penexc=0d0
      penexh=0d0
      penexs=0d0
      refcrd=0d0
      if(pension.gt.0d0.and..not.spec65) then
         penexh=min(pent,6000d0)
         if(d(7).gt.1)penexs=min(pens,6000d0)
         if(lone.eq.1) penexs=0d0
         if(lone.eq.2) penexh=0d0
         penexc=penexh+penexs
      endif
      if(spec65) penexc=0d0

c AR1000D lines 7-12. The net gain ceiling also applies
c to a dependent filing a single return (Act 1173 of 2015).
      if(c(6).gt.0) then
         if(d(68).lt.0) then
            capgn=.5d0*min(m*10d6,d(70)+d(68))
         else
c Half of a gain is exempt, and no part of a loss (AR1000D line 8).
            capgn=min(d(70),.5d0*min(m*10d6,d(70)))+d(68)
         endif
      else
         capgn = c(6)
c Before 1987 c(6) holds only half of a long-term loss. The booklets
c allow up to $3,000 of a net loss.
         if(int(d(101)).lt.1987) capgn=max(d(68)+d(70),
     &      -3000d0/merge(2,1,int(d(2)).eq.3.or.int(d(2)).eq.6))
      endif

c Leave taxsim.for's added dividend out of the dependent's
c taxable income before choosing a rate or recapture bracket.
      div=d(12)
      if(d(105).gt.0) div=div-.001d0
      agi=d(11)+div+d(14)+d(23)+d(17)+d(19)+
     &d(21)-d(26)-d(124)-d(62)+d(24)
     &+pension-penexc+capgn+c(8)-c(14)
     &+d(211)+d(212)+d(214)+d(215)
c Federal Schedule E includes S corporation income from 1987 on. Add
c it when option 79 pairs an earlier federal year, except for the
c couples who keep the older result.
      scorp=0d0
      if(d(101).lt.1987.and..not.halves) scorp=d(213)
      agi=agi+scorp
      if(law.ge.2018) then 
         if(law.ne.2021) agi=agi+d(82)
      endif

c Taxable Income
c AR1000F line 27. The standard deduction is per taxpayer,
c including the dependent whether or not there is a Keogh.
      stded = stda(law)*m
c Line 18B: each spouse's pension, less his or her own $6,000
c exemption, goes in that spouse's column (status 4)
      if(mst.eq.2) call splitagi(agi,penexh,penexs,d,c,agih,agiw)
c splitagi takes half of each spouse's self-employment tax out of
c that column. Arkansas has no such deduction (booklets, list of
c adjustments) and agi doesn't take it, so put it back.
      if(mst.eq.2.and..not.halves) then
         back=0d0
         if(d(101).ge.1990.or.uiopen(d)) back=.25d0*(c(209)-c(210))
         if(any(int(d(101)).eq.[2011,2012])) back=.5d0*(c(251)-c(252))
         agih=agih+back
         agiw=agiw-back
c splitagi puts federally taxable Social Security in a column too.
c Arkansas doesn't tax it and agi leaves it out, so take that back.
         call benalloc(d,c(79),55,sst,sss)
         agih=agih-.5d0*(sst-sss)
         agiw=agiw+.5d0*(sst-sss)
c The same for unemployment pay, exempt in 2021 (Act 154 of 2021).
         if(law.eq.2021.and.uisplit) then
            agih=agih-.5d0*(d(82)-2d0*d(180))
            agiw=agiw+.5d0*(d(82)-2d0*d(180))
         elseif(law.ge.2022.and.uisplit) then
c splitagi assigned the entire remainder to the primary.
            agih=agih-uishare
            agiw=agiw+uishare
         endif
      endif
c Tax
c The low table uses AGI. Only the regular table uses the
c selected deduction.
      tol=0d0
      taxtol=0d0
      needtol=usetab.or.relief.or..not.later.or.
     &   (d(105).gt.0.and.law.ge.2022)
      if(needtol) then
         scale=abs(d(85))+abs(d(86))+abs(div)+abs(d(14))
     &        +abs(d(23))+abs(d(17)-d(216))+abs(d(216))
     &        +abs(d(19))+abs(d(21))+abs(d(26))+abs(d(124))
     &        +abs(d(62))+abs(d(24))+abs(d(20))+abs(d(72))
     &        +abs(penexc)+abs(c(14))+abs(d(211))+abs(d(212))
     &        +abs(d(214))+abs(d(215))+abs(d(82))+abs(scorp)
         if(extnd(86).gt.0) then
            scale=scale+abs(c(8))
         else
            scale=scale+abs(c(151))+abs(d(74))+abs(d(75))
     &           +abs(d(76))+abs(d(77))+abs(d(78))+abs(d(213))
            other=d(79)
            if(extnd(89).gt.0) other=other-d(211)-d(212)
            scale=scale+abs(other)
         endif
c Keep offsetting gains separate unless a ceiling or floor binds.
         gains=abs(capgn)
         if(c(6).gt.0) then
            if(d(70)+min(0d0,d(68)).le.m*10d6)
     &         gains=abs(d(68))+abs(d(70))
         elseif(c(5).ge.c(6)) then
            gains=abs(d(68))+abs(d(70))+abs(d(18))
         endif
         if(d(105).gt.0) tol=64d0*epsilon(1d0)*(scale+gains)
      endif
c Remove the CSV dividend marker before allocating deductions.
c splitagi shares it equally. The dependent already removed $.001.
      bump=0d0
      if(.not.ispuf) then
         bump=.001d0
         lawst=int(d(101))+int(extnd(79))
         if(lawst.gt.last) then
            lawf=lawst
            if(int(extnd(21)).gt.1) lawf=int(extnd(21))
            bump=bump/(xndxa(lawf)/xndxa(last))
         endif
      endif
      if(d(105).gt.0) bump=bump-.001d0
c AR1000F, 2021-25: round each line before adding it. A joint
c return has one wage line and one share of each common amount.
c Keep the original income for reporting and the schedule rate.
      columns=0d0
      items=0d0
      formagi=agi-bump
      if(form) then
         shared=[div-bump,d(14),d(19),max(0d0,d(21)),
     &      d(23),d(24),argain(1),c(8)+scorp]
         adjust=[d(26),d(124),d(62),c(14),max(0d0,-d(21))]
         off=sum([(wdollar(adjust(k),d),k=1,5)])
         formagi=sum([(wdollar(shared(k),d),k=1,8)])-off
     &      +wdollar(d(11),d)+wdollar(d(17)-d(216),d)
     &      +wdollar(d(216),d)+wdollar(pension,d)
     &      -wdollar(penexc,d)
     &      +wdollar(d(211),d)+wdollar(d(212),d)
     &      +wdollar(d(214),d)+wdollar(d(215),d)
         if(law.ne.2021) formagi=formagi+wdollar(d(82),d)
         items(1)=aritems(formagi)
c AR1000F status 4. Split shared lines before rounding. Test
c total income before exemptions and adjustments, then use
c those same lines for AR3. Keep unassigned UI as in splitagi.
         if(mst.eq.2) then
            columns=[wdollar(agih-bump/2,d),wdollar(agiw-bump/2,d)]
            shared(7)=2*argain(2)
            both=sum([(wdollar(shared(k)/2,d),k=1,8)])
            own=wdollar(d(85),d)+wdollar(d(17)-d(216),d)
     &         +wdollar(d(211),d)+wdollar(d(212),d)
     &         +wdollar(pent,d)
            spouse=wdollar(d(86),d)+wdollar(d(216),d)
     &         +wdollar(d(214),d)+wdollar(d(215),d)
     &         +wdollar(pens,d)
c Act 154 exempts unemployment pay in 2021.
            if(law.ne.2021) then
c Half each without a sui column, and for what nobody is named for.
               uisp=d(180)+uishare
               if(.not.uisplit) uisp=.5d0*d(82)
               own=own+wdollar(d(82)-uisp,d)
               spouse=spouse+wdollar(uisp,d)
            endif
            smaller=both+min(own,spouse)
c Preserve whole-dollar returns when only the assumed split
c creates cents (e.g. a $1 adjustment). Use the CSV amounts
c so the marginal pass makes the same choice.
            if(.not.isexe.or.any(x(11:21).ne.anint(x(11:21))).or.
     &         any(x(28:32).ne.anint(x(28:32))).or.
     &         any(x(35:36).ne.anint(x(35:36))).or.
     &         any(x(53:54).ne.anint(x(53:54)))) then
               half=sum([(wdollar(adjust(k)/2,d),k=1,5)])
               columns=both-half+[own-wdollar(penexh,d),
     &                            spouse-wdollar(penexs,d)]
            endif
            items(2)=aritems(sum(columns))
         endif
      endif
      call arnet21(d,form,items,law,armill(d),agi,agih,agiw,
     &             stded,xitded,taxinc,taxinh,taxinw,columns)
      if(needtol)
     &   taxtol=64d0*epsilon(1d0)*(scale+gains+max(stded,xitded))
      call arnet21(d,form,items,law,0d0,formagi,agih-bump/2,
     &             agiw-bump/2,stded,critems,basej,baseh,basew,columns)
      if(form) basej=max(0d0,formagi-max(stded,items(1)))
      atcqi=atcqif(taxinc,basej,law,.false.)*m

c Keep the schedule rate on actual income for v41.
      n=nrows(law)
      call regular(taxinc,basej,taxreg,rt)
      if(d(2).eq.6) then
c The low-income tables have no separate-return column: "Married
c couples must file a joint return (Filing Status 2) to qualify".
         tlitt=taxreg
      elseif(penexc.gt.0d0.and..not.(halves.and.later)) then
c The low income table is closed to users of the $6,000 exemption.
         tlitt=1d20
      else
c Income from all sources must fall within the table, taxed or
c not (Ark. Code 26-51-301(g)). That includes transfers, such as
c workers' compensation, but not in projected years, which keep the
c older estimate. Look it up to find the end.
         total=agi+d(91)+d(26)+d(124)+d(62)+c(14)
         if(.not.later) total=total+max(0d0,d(41))
         if(law.eq.2021) total=total+d(82)
         if(c(6).gt.0) total=total+max(0d0,d(68)+d(70)-capgn)
c The act goes by gross income (Act 195 of 2007), so a loss doesn't
c lower it. Exempt income comes on top.
         if(form) then
            total=arinc+wdollar(d(91),d)+wdollar(max(0d0,d(41)),d)
            if(law.eq.2021) total=total+wdollar(d(82),d)
         elseif(.not.later) then
            untaxed=d(91)+max(0d0,d(41))
            if(law.eq.2021) untaxed=untaxed+d(82)
c arinc is without the dividend marker, and taxlow takes off bump.
c A dependent's dividends lack the marker, so give it back there.
            gross=arinc+untaxed+bump
            if(d(105).gt.0) gross=gross+min(.001d0,max(0d0,d(12)))
            total=max(total,gross)
         endif
         call taxlow(total,d,law,tltop,tol,merge(0d0,bump,form))
         call taxlow(merge(formagi,agi,form),d,law,tlitt,tol,
     &               merge(0d0,bump,form))
         if(tltop.gt.1d10.and..not.(halves.and.later)) tlitt=1d20
      endif
      if(tlitt.lt.taxreg) then
           taxbc=tlitt
      else
          taxbc=taxreg
      endif
c Separate filing allowed
      taxcmb=1d20
      if(mst.eq.2) then
c Act 328 of 1997, section 1. Compare both spouses' tax after
c income credits. AR3 shares items by income, not equally.
c Both elections start with the same whole-dollar AR1000F lines.
          if(form) then
             net(:,1)=max(0d0,columns-stded/2)
             clean(:,1)=net(:,1)
          else
             net(:,1)=max(0d0,[agih,agiw]-stded/2)
             clean(:,1)=max(0d0,[agih,agiw]-bump/2-stded/2)
          endif
          net(:,2)=[taxinh,taxinw]
          clean(:,2)=[baseh,basew]
          infl=0d0
          before=0d0
          do j=1,2
             do i=1,2
                y=net(i,j)
                base=clean(i,j)
                call regular(y,base,t,rates(i,j))
                before(j)=before(j)+t
                timely(i,j)=atcqif(y,base,law,.false.)
                if(relief) infl(i,j)=arrelief(base,1,law,taxtol)
             enddo
             due(j)=before(j)-sum(timely(:,j))-sum(infl(:,j))
          enddo
c Keep each pension and federal trial's election on the probe.
          k=merge(3,lone,spec65)
          l=merge(2,1,d(4).eq.-1d0)
c Option 51 speaks to the federal choice only.
          j=ielect(k,l)
          if(fdiff.eq.0d0.or.j.eq.0) then
             j=merge(2,1,due(2).lt.due(1))
             if(fdiff.eq.0d0) ielect(k,l)=j
          endif
          taxinh=net(1,j)
          taxinw=net(2,j)
          baseh=clean(1,j)
          basew=clean(2,j)
          rth=rates(1,j)
          rtw=rates(2,j)
          taxcmb=before(j)
          atcqih=timely(1,j)
          atcqiw=timely(2,j)
          fcrdh=infl(1,j)
          fcrdw=infl(2,j)
c A couple must file a joint return if one spouse's total income is
c negative (booklets, status 4). That is before the exemption and
c the adjustments, which splitagi halves. A negative nonprop may be
c a loss or an adjustment, so it closes no columns.
          if(.not.form) then
             back=.5d0*(d(26)+d(124)+d(62)+c(14)
     &            +max(0d0,-d(21)))-bump/2
             smaller=min(agih+back+penexh,agiw+back+penexs)
             smaller=wcent(smaller,d)
          endif
          if(.not.halves.and.smaller.lt.0d0) taxcmb=1d20
      else
          atcqih=0
          atcqiw=0
          fcrdh=0
          fcrdw=0
      endif

c Credits (all are non-refundable)

c Child and Dependent Care Credit
      if(law.eq.2021.or.d(101).eq.2021) then
         carebase=arcare(d,c,form)
      else
         carebase=c(197)
      endif
c Round the qualifying credit before taking the state's 20%.
      if(form) carebase=wdollar(carebase,d)
      chcr=.2d0*carebase
      if(form) chcr=wdollar(chcr,d)
c Apply option 57 to the separate 2021 calculation too.
      if(d(101).ge.1987) chcr=chcr*max(0d0,1d0-extnd(57))

c AR1000F line 7A grants each filer a personal credit, including
c a dependent filing their own return (sec. 26-51-501(a)(1)).
      pecrd=pcra(law)*(m+d(8)+d(9))
      if(mst.eq.3) pecrd=pecrd+pcra(law)

c AR1000F line 28. The status 4 relief worksheet adds the two
c column credits. Line 38 floors the combined tax at zero.
      fcrdj=0
      if(relief) then
         fcrdj=arrelief(basej,m,law,taxtol)
      endif

c 65 Special Credit
c Additional Tax Credit for Qualified Individuals
c TA and PE get this wrong, spouse is entitled to atcqiw
      if(spec65) then 
         spec65crd=pcra(law)*d(9)
         pecrd=pecrd+spec65crd
      elseif(lone.gt.0.and.d(207-lone).ge.65) then
c d(205) and d(206) are the ages. The credit is the other spouse's.
         spec65crd=pcra(law)
         pecrd=pecrd+spec65crd
      else
         spec65crd=0d0
      endif 
      credit=chcr+pecrd
c With a low income table line 27 is zero, so net income (line 28) is
c AGI, and both income credits go by that. Compare the two ways after
c these credits. The other credits are the same for both.
      lowrow=.false.
      rows=.not.usetab.and..not.later
      printed=1d20
      if(rows) then
c The smallest tax by the printed tables, before the other credits.
         printed=artable(tab(:,:,law),n,law,basej,taxtol)-fcrdj
     &      -m*atcqif(taxinc,basej,law,.true.)
         if(taxcmb.lt.1d10) printed=min(printed,
     &      artable(tab(:,:,law),n,law,baseh,taxtol)-fcrdh
     &      +artable(tab(:,:,law),n,law,basew,taxtol)-fcrdw
     &      -atcqif(taxinh,baseh,law,.true.)
     &      -atcqif(taxinw,basew,law,.true.))
      endif
      if(tlitt.lt.1d10.and..not.later.and.d(2).ne.6) then
         flow=0d0
         if(relief) flow=arrelief(formagi,m,law,taxtol)
         alow=m*atcqif(agi,formagi,law,.true.)
         printed=min(printed,tlitt-flow-alow)
      endif
      printed=max(0d0,printed-credit)
      if(taxbc.lt.taxreg.and..not.later) then
         lowrow=.true.
         flow=0d0
         if(relief) flow=arrelief(formagi,m,law,taxtol)
         alow=m*atcqif(agi,formagi,law,.true.)
         if(taxbc-flow-alow.lt.taxreg-fcrdj-atcqi) then
            fcrdj=flow
            atcqi=alow
         else
            taxbc=taxreg
            lowrow=.false.
         endif
      endif
      taxbc1=taxbc-credit-atcqi-fcrdj
      taxcmb1=taxcmb-credit-atcqih-atcqiw-fcrdh-fcrdw
      statax=max(0d0,min(taxbc1,taxcmb1))
c Print the columns the couple uses, also when credits cover them,
c with the higher column's bracket rate, as pickrt does.
      if(taxcmb1.le.taxbc1) then
         lowrow=.false.
         rt=max(rth,rtw)
         taxbc=taxcmb
         credit=credit+atcqih+atcqiw+fcrdh+fcrdw
         gcred=pecrd+fcrdh+fcrdw
      else
         credit=credit+atcqi+fcrdj
         gcred=fcrdj
      endif
      if(int(extnd(30)).eq.104) write(*,ar04)
      return

      contains

c AR1000D in whole dollars. A joint return has one share of the
c gains, like its other common amounts. Each status 4 column has
c half of them (n=2). Cap line 7b, halve only a gain, add line 11.
      double precision function argain(n)
      integer n
      double precision short
      short=wdollar(d(68)/n,d)
      argain=min(m*10d6/n,wdollar(d(70)/n,d)+min(0d0,short))
      if(argain.gt.0d0) argain=wdollar(argain/2,d)
      argain=argain+max(0d0,short)
      argain=max(merge(-1500d0,-3000d0,n.eq.2.or.d(2).eq.6),argain)
      end function argain

c AR3 lines 1-4 and 20-25 round the expenses and floors separately.
c Limit gifts before entering cash and property on lines 13 and 15.
      double precision function aritems(income)
      double precision income,medical,misc,base,cash,asset,pc1,pc2
      base=max(0d0,income)
      medical=max(0d0,wdollar(sum(d(47:49)),d)-wdollar(base/10,d))
      misc=max(0d0,wdollar(d(63),d)-wdollar(base/50,d))
      call stategifts(d,cash,asset)
      call giftlimit(base,cash,asset,pc1,pc2)
      aritems=medical+wdollar(d(51),d)+wdollar(d(54),d)
     &   +wdollar(d(56),d)+wdollar(cash,d)+wdollar(asset,d)
     &   +misc+wdollar(d(66),d)
      end function aritems

c AR1000F line 29 applies separately to each status 4 column.
      subroutine regular(income,amount,tax,rate)
      double precision income,amount,tax,rate
      if(.not.usetab.and.law.eq.2025.and.
     &   wcent(amount,d).gt.wcent(100000d0,d)+1d-6) then
         tax=.039d0*(income-100000)+3809
         rate=.039d0
      else
         call arbracket(tab(:,:,law),n,income,amount,d,tax,rate)
         if(usetab) tax=artable(tab(:,:,law),n,law,amount,taxtol)
      endif
      end subroutine regular
      end

c AR3 limits gifts before prorating deductions between spouses.
c Act 155 of 2017 kept 50%. Act 870 of 2019 adopted the 60%
c cash limit from 2019, without the federal 2020-21 election.
      double precision function argift(d,agi,law)
      implicit none
      integer law
      double precision d(255),agi,base,cash,asset,pc1,pc2
      base=max(0d0,agi)
      call stategifts(d,cash,asset)
      if(law.le.2018) cash=min(cash,.5d0*base)
      call giftlimit(base,cash,asset,pc1,pc2)
      argift=cash+asset
      end

c The dividend increment, unless no dividend reached the state or
c a dependent's income already leaves it out.
      double precision function armill(d)
      implicit none
      double precision d(255)
      armill=0d0
      if(d(12).ne.0d0.and.d(105).le.0d0) armill=.001d0
      end

c Arkansas 1987-97, a couple with pensions over $6,000, and both or
c neither spouse is 55 or older. The input doesn't say whether one
c spouse or both get them, so whether one exemption applies or two.
c These couples keep the older calculation, federal choice included.
c Leave out what mtr adds to a pension, so that a return and its
c marginal pass agree.
      logical function arkeep(d,c,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      logical in
      common/mtrstep/fdiff,mtr
      p=c(82)
      if(mtr.eq.20.or.mtr.eq.72) p=p-fdiff
      p=p+d(20)
      p=p+d(72)
      arkeep=in(law,1987,1997).and.d(2).eq.2d0.and.wcent(p,d).gt.6000d0
     &   .and.((d(205).ge.55d0).eqv.(d(206).ge.55d0))
      end
