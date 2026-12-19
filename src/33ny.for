      subroutine nytax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),statec(255)
      if(law.le.2021) then 
c IT-558 requires federal amounts recomputed under the Code
c as of March 1, 2020 for tax years beginning before 2022.
         statec=c
         if(law.ge.2018) then
            statec(226)=old461(d,law,1d0)
            statec(2)=c(2)+(statec(226)-c(226))
         endif
         call nytax77(d,statec,statax,law)
      else
         call nytax22(d,c,statax,law)
      endif
      c(74)=statax
      return 
      end

      double precision function hhsepny(law,agi,ih,hhca)
      implicit double precision(a-h,o-z)
c NY Tax Law 606(b), IT-201 Table 3. Each separate return gets
c half the Table 2 credit. The combined count includes both spouses.
c Assume no income or additional dependents on the other return.
      dimension hhca(2,9,2),extra(8)
      data extra/4*15d0,2*10d0,2*5d0/
      hagi=anint(100d0*agi)/100d0
      if(law.ge.2012) hagi=anint(agi)
      hhsepny=0d0
      do i=1,8
         if(hagi.le.hhca(1,i,2)) then
            base=(hhca(2,i,2)+(min(ih,7)-1)*extra(i))/2
            add=extra(i)/2
c From 2012 Table 3 rounds the column and the increment for
c each person over seven separately (notes 3 and 5).
            if(law.ge.2012) then
               base=anint(base)
               add=anint(add)
            endif
            hhsepny=base+max(ih-7,0)*add
            return
         endif
      enddo
      end

      subroutine nyctc18(d,c,law,ctc)
      implicit double precision(a-h,o-z)

      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)    
      dimension a3a(7),d(255),c(255)
      data a3a/75000d0,110000d0,55000d0,75000d0,110000d0,
     & 55000d0,75000d0/
      
      namelist /nyctcnml/a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,
     & wc1,wc2,wc3,wc4,wc5,wc6,wc7,wc8,wc9,
     & f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16,
     & ctc
c Mark skipped worksheet lines on every call for option 30 diagnostics.
      wc3=-9
      wc4=-9
      wc5=-9
      wc6=-9
      wc7=-9
      wc8=-9
      f9=-9
      f10=-9
      f11=-9
      f12=-9
      numfed=numlt(17,d)
      if(law.le.2022) then 
          numkid=numfed-numlt(4,d)
      else
          numkid=numlt(17,d)
      endif
c Worksheet A line 1: IT-213 line 4 (all federal qualifying children) x $1,000
      a1=numfed*1000
c IT-213 uses whole-dollar AGI; c(2) can carry a fraction of a cent
      a2=anint(c(2))
c IT-213 Worksheet A uses $75,000 for single filers and $55,000
c for married taxpayers filing separately.
      a3=a3a(int(d(2)))
c      if(c(2).ge.a3) then 
c          ctc=0
c          return
c      endif
c IT-213 Worksheet A line 4: increase the excess to the next multiple of $1,000
      a4=max(0d0,dble(ceiling((a2-a3)/1000d0)))*1000d0
      a5=.05*a4
      a6=max(0d0,a1-a5)
      a7=c(52)+c(70)
      a8=0 ! error if fagi.ne.agi and chcr>0
      a9=a7-a8
      a10=min(a6,a9)                         ! limitation to fiitax
      f6=a10
      if(.true.) then 
         wc9=0   ! always do wkst c, even if unnecessary
         wc1=a6
         wc2=f6
         if(wc2.ge.wc1) then 
             f7=0 
             goto 99    
         endif
         wc3=wc1-wc2
         wc4=c(37)
         wc5=wc4-3000
         wc6=.15*max(0d0,wc5)
         if(numkid.ge.3) then 
             if(wc6.ge.wc3) then 
                 f7=wc3
                 goto 99
             else
                 wc7=c(175)-c(59)
             endif 
         else
             wc7=min(wc3,wc6)
         endif
         wc8=max(wc6,wc7)
         wc9=min(wc3,wc8)
         f7=wc9
      endif

99    continue  
      f8=f6+f7
      if(f8.gt.0) then 
          f9=numfed
          f10=f8/f9
          f11=numkid
          f12=f10*f11
          f13=.33*f12
      else
          f13=0
      endif
      f14=numkid
      f15=100*f14
c IT-213: if line 3 is No (FAGI above the limit), skip lines 14 and 15
      if(a2.gt.a3) f15=0
      f16=max(f13,f15)
      ctc=f16
      if(int(extnd(30)).eq.1331)  write(*,nyctcnml)
      return
      end
      

c Sum of magnitudes entering AGI, before pension exclusions.
c Keep offsetting earnings separate, but count only allowed losses
c and computed adjustments. Option 49 runs after payroll.
      subroutine nyagibasis(d,c,law,agi,recomp,
     &                       divoff,fagi,nyagi,fscale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/raw(55)
      dimension d(255),c(255),x(55)
      double precision nyagi,interest
      i49=int(extnd(49))
c statax deflates c and d(11:99), but not the CSV amounts
c or the later business slots. Work in the same state dollars.
      flate=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.law) then
         if(int(extnd(21)).gt.1) iyear=int(extnd(21))
         flate=xndxa(iyear)/xndxa(law)
         d(211:215)=d(211:215)/flate
         d(224)=d(224)/flate
      endif
      x=raw/flate
c Law79 can exclude part or all of the dividend mill.
      divoff=.001d0/flate
      if(i49.eq.12) divoff=0d0
      if(d(101).lt.1987) divoff=min(.001d0/flate,c(4))
c IT-196 (2020) lines 2, 26 and line 40 worksheet line 5
c all refer to IT-201 line 19a, before NY pension exclusions.
      fagi=c(2)-divoff
      if(law.eq.2020) fagi=recomp-divoff
      nyagi=agi-divoff
c Option 49 on 85 or 86 does not clear combined wages d(11).
c Count the two shares of a joint marginal increment separately.
      wages=abs(x(11))+abs(x(12))+abs(d(85)-x(11))
     &     +abs(d(86)-x(12))
      if(i49.eq.11) wages=0d0
      ui=abs(c(78))
      if(law.eq.2020) ui=abs(d(82))
      business=abs(d(211))+abs(d(212))+abs(d(214))+abs(d(215))
      if(i49.ne.17) business=business+abs(x(53))+abs(x(54))
     &                    +abs(d(17)-(x(53)+x(54)))
c Schedule E. Use the rental loss after its own passive loss limit.
      prop=abs(d(79))
      if(extnd(89).gt.0d0.and.i49.ne.79)
     &    prop=abs(x(17))+abs(x(3))+abs(x(23))
     &        +abs(d(79)-(x(17)+x(3)+x(23)))
      rent=c(151)
      if(d(101).lt.1987) rent=d(73)
      sched=abs(rent)+abs(d(74))+abs(d(75))+abs(d(76))
     &     +abs(d(77))+abs(d(78))+prop+abs(d(213))
      if(extnd(86).gt.0d0.and.d(101).ge.1987) sched=abs(d(142))
      business=business+sched
c Form 461. In law24 the gross loss and its disallowed part
c are added on opposite sides of other income. A large loss can
c erase a real fraction of a cent from c(2). Only in this case
c regroup those terms before testing IT-196 rounding points.
      if(c(226).gt.0d0) then
         payui=d(11)+c(78)
c State law through 2021 includes pay and UI in the loss limit.
         if(law.le.2021) then
            allowed=d(17)+d(211)+d(214)+d(212)+d(215)+c(8)
            if(d(101).lt.1987) allowed=allowed+d(213)
            allowed=allowed+d(11)+d(82)+c(226)
            payui=0d0
            wages=0d0
            ui=0d0
         else
c Passive rental losses are applied after Form 461.
            allowed=eblf(int(d(101)),d)/flate+min(0d0,c(151))
         endif
         business=abs(allowed)
c Keep the supplied AGI for older, mismatched federal formulas.
         if(d(101).eq.law.or.law.ge.2022) then
            fagi=payui+allowed+(c(4)-divoff)+c(6)+d(14)
     &           +d(19)+d(20)+d(21)+d(22)+d(23)+d(24)+d(72)
     &           +d(224)-c(17)+c(79)
            nyagi=fagi+(agi-recomp)
            if(law.eq.2021) nyagi=nyagi+(recomp-c(2))
         endif
      endif
      gains=abs(d(68))+abs(d(70))
      if(d(101).ge.1997) gains=gains+abs(d(18))
      if(c(5).lt.c(6)) gains=abs(c(6))
      if(d(101).lt.1987) gains=gains+abs(d(18))
c In 1981 interest is included in c(4).
      interest=abs(d(14))
      if(d(101).eq.1981) interest=0d0
      fscale=wages+ui+business+gains+abs(c(4)-divoff)
     &    +interest+abs(d(19))+abs(d(20))+abs(d(21))
     &    +abs(d(22))+abs(d(23))+abs(d(24))+abs(d(72))
     &    +abs(d(224))+abs(c(17))+abs(c(79))
      end

c IT-196-I worksheets 2-4. In exact mode compare the unrounded
c numerator with the half point in dollars, then round ties up.
      double precision function nyratio(amount,base,scale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      nyratio=amount/base
      if(int(extnd(88)).ne.1.or.amount.le.0d0) return
      units=aint(1d4*nyratio)
      half=(units+.5d0)*base/1d4
      if(half-amount.le.64d0*epsilon(1d0)*scale) units=units+1d0
      nyratio=min(1d0,units/1d4)
      end

c NY Tax Law 615(a),(c),(f),(g). IT-196 for residents, 2018+.
c NY can itemize even when the federal return takes the standard
c deduction. Use potential deductions c(30), not claimed c(24).
      double precision function nyitemized(input,c,law,agi,recomp)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision input(255)
      dimension d(255),c(255),threshold(4,2018:2025)
      double precision nyagi,medical,nyratio,nytol
c IT-196-I Table 1 in each year, single, joint, head, separate.
      data threshold/
     8 266700,320000,293350,160000,  273150,327750,300450,163850,
     & 278300,334000,306150,167000,  282400,338850,310600,169400,
     2 290850,349000,319950,174500,  313200,375850,344500,187900,
     4 330200,396250,363250,198100,  340700,408850,374800,204400/

      d=input
      mst=int(d(2))
      m=int(filing(mst,1.,2.,3.,4.))
c Federal deductions omit the suppressed input. Keep the wage
c components when combined wages have already reached AGI.
      i49=int(extnd(49))
      if(i49.gt.0.and.i49.le.255.and.i49.ne.85.and.i49.ne.86
     &   .and.i49.ne.101) d(i49)=0d0
      call nyagibasis(d,c,law,agi,recomp,
     &                divoff,fagi,nyagi,fscale)
      if(law.eq.2020) fscale=fscale+
     &    abs(recomp-c(2)-(d(82)-c(78)))
      agiscale=fscale+abs(recomp-agi)
      if(law.eq.2021) agiscale=agiscale+abs(recomp-c(2))
      nytol=64d0*epsilon(1d0)*agiscale
      agix=max(0d0,fagi)
      medical=max(0d0,d(47)+d(48)+d(49)-.1d0*agix)
      stmisc=max(0d0,d(63)-.02d0*agix)
      total=c(30)-c(20)+medical+stmisc
c Option 79 shifts only the state year. Before 2018 property
c tax is already in c(30) separately from the income tax.
      if(d(101).ge.2018) then
         prop=d(51)+d(54)
         tax5=max(0d0,c(217)-prop)
         total=total-c(215)+c(217)
      else if(d(101).ge.1987) then
         tax5=c(217)
         if(d(101).ge.2004.and.d(101).le.2013) tax5=c(215)
         total=total-c(97)
      else
c Law60 and law79 include taxes and item 63 directly.
         tax5=d(50)+d(52)
         total=total-d(63)
      endif
c Protect the federal casualty amount already included in c(30).
      casu=max(0d0,d(61)-100d0-.1d0*max(0d0,c(2)-divoff))
      subject=max(0d0,total-medical-casu-c(236))
      excess=max(0d0,fagi-threshold(m,law))
      disallow=min(.8d0*subject,.03d0*excess)
c Line 41 worksheet 2, lines 1-8. Remove only the part of line 5
c that survived line 40. The form rounds the ratio to four places.
      ratio=0d0
      if(subject.gt.0d0) then
c Compare in AGI dollars at the 3% limit. Only deductions
c subject to the limit can move the denominator.
         scale=fscale+abs(tax5)+abs(d(51))+abs(d(54))+abs(d(56))
     &        +abs(c(23))+abs(d(53))+abs(d(66))+stmisc
         if(d(101).ge.1987.and.d(101).lt.1994)
     &      scale=scale+abs(d(26))
         if(d(101).lt.1987.or.d(101).eq.2009.or.d(101).eq.2010)
     &      scale=scale+abs(d(55))
         if(d(101).le.1978) scale=scale+abs(c(25))
         ratio=disallow/subject
         if(int(extnd(88)).eq.1.and.disallow.lt..8d0*subject)
     &      ratio=nyratio(excess,subject/.03d0,scale)
      endif
      subtotal=max(0d0,total-disallow-tax5*(1d0-ratio))
c Line 46 worksheets 3 and 4. The separate adjustment applies to
c all of line 45, including investment interest.
      start=filing(mst,100000.,200000.,150000.,100000.)
      first=min(5d4,max(0d0,nyagi-start))
      second=min(5d4,max(0d0,nyagi-475000d0))
c Round each excess / $50,000 to four places before taking 25%.
      adj=.25d0*(nyratio(first,5d4,agiscale)
     &          +nyratio(second,5d4,agiscale))
      nyitemized=subtotal*(1d0-adj)
c Above $1 million only the charitable amount survives (worksheets
c 5-6 through 2024, line 47 in 2025).
      if(law.eq.2025) subtotal=c(23)
      if(nyagi-1d6.gt.nytol) nyitemized=min(subtotal,.5d0*c(23))
      if(nyagi-1d7.gt.nytol) nyitemized=min(subtotal,.25d0*c(23))
      end

      subroutine nytax22(d,c,statax,law)
      implicit double precision(a-h,o-z)

      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/xcom/x(55)
      dimension d(255),c(255)
      dimension tab22(3,9,3),tab24(3,9,3)

      data tab22/
     s     8500., 4.00,     0.00,     11700.,  4.5,   42.50,
     s    13900., 5.25,   130.25,     80650., 5.85,   213.65,
     s   215400., 6.25,   536.25,   1077550., 6.85,  1828.65,
     s  5000000., 9.65, 32000.05,  25000000.,10.30, 64500.05,
     s  1d20    ,10.90, 214500.05,
     j    17150., 4.,       0.00,     23600.,  4.5,     85.75,
     j    27900., 5.25,   262.75,    161550., 5.85,   430.15,
     j   323200., 6.25,  1076.35,   2155350., 6.85,  3015.55,
     j  5000000., 9.65, 63365.35,  25000000.,10.30,95865.35,
     j  1d20    ,10.90,245865.35,
     h    12800., 4.00,     0.00,     17650.,  4.5,    64.00,
     h    20900., 5.25,   196.38,    107650., 5.85,   321.78,
     h   269300., 6.25,   752.38,   1616450., 6.85,  2368.18,
     h  5000000., 9.65, 47628.78,  25000000.,10.30, 80128.78,
     h  1d20    ,10.90, 230128.78/

c Head of household 4.5% bracket ends at $17,650 (IT-201-I 2023
c p. 46, 2024 and 2025 p. 33, HOH tax rate schedule).
      data tab24/
     s     8500,  4.00,        0,     11700, 4.50,    42.50, 
     s    13900,  5.25,   130.25,     80650, 5.50,   165.00, 
     s   215400,  6.00,   568.25,   1077550, 6.85,  2399.15,
     s  5000000,  9.65, 32570.55,  25000000,10.30, 65070.55,
     s     1d20, 10.90,215070.55,
     j    17150., 4.00,     0.00,    23600.,4.5,     85.75,
     j    27900., 5.25,   262.75,   161550.,5.50,   332.50,
     j   323200., 6.00,  1140.25,  2155350.,6.85,  3887.45,
     j  5000000., 9.65, 64237.25, 25000000.,10.30,96737.25,
     j  1d20    ,10.90,248737.25,
     h    12800,  4.00,     0.00,     17650, 4.50,    64.00,
     h    20900,  5.25,   196.38,    107650, 5.50,   248.63,
     h   269300,  6.00,   786.88,   1616450, 6.85,  3075.93,
     h  5000000,  9.65, 48336.53,  25000000,10.30, 80836.53,
     h     1d20, 10.90,230836.53/

      dimension wkst22(5,7,3),wkst24(5,7,3)
c columns are worksheet#,rec-base-amt,incr-ben-amt,mult-by
c Head of household worksheet 13 covers taxable income up to and
c worksheet 14 line 6 starts at $1,616,450 (IT-201-I 2022-2025).
      data wkst24/
     s       7,  215400,     0,      0,  6.0,
     8       8, 1077550,   568,   1831,    0,
     9       9,     5d6,  2399,  30172,    0,
     O      10,    1d20, 32571,  32500,    0,
     1      11,    1d20,     0,      0, 10.9,
     &    10*0,
     j       1,  161550,     0,      0,  5.5,
     2       2,  323200,   333,    807,    0,
     3       3, 2155350,  1140,   2747,    0,
     4       4,     5d6,  3887,  60350,    0,
     5       5,    1d20, 64237,  32500,    0,
     6       6,    1d20,     0,      0, 10.9,
     &     5*0,
     h      12,  269300,     0,      0,  6.0,
     3      13, 1616450,   787,   2289,    0,
     4      14,     5d6,  3076,  45261,    0,
     5      15,    1d20, 48337,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/

      data wkst22/
     s       7,  215400,     0,      0, 6.25,
     8       8, 1077550,   536,   1293,    0,
     9       9,     5d6,  1829,  30172,    0,
     O      10,    1d20, 32000,  32500,    0,
     1      11,    1d20,     0,      0, 10.9,
     &    10*0,
     j       1,  161550,     0,      0, 5.85,
     2       2,  323200,   430,    646,    0,
     3       3, 2155350,  1076,   1940,    0,
     4       4,     5d6,  3016,  60350,    0,
     5       5,    1d20, 63365,  32500,    0,
     6       6,    1d20,     0,      0, 10.9,
     &     5*0,
     h      12,  269300,     0,      0, 6.25,
     3      13, 1616450,   752,   1616,    0,
     4      14,     5d6,  2368,  45261,    0,
     5      15,    1d20, 47629,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/

      dimension stda(4)
      data stda/8000,16050,11200,8000/

      double precision nyitemized

c Household Credit
      dimension hhca(2,9,2)
      data hhca/
     s  5000d0,75d0,   6000d0,60d0,   7000d0,50d0,
     s 20000d0,45d0,  25000d0,40d0,  28000d0,20d0,
     s    1d20, 0d0,     1d20, 0d0,     1d20, 0d0,
     j  5000d0,90d0,   6000d0,75d0,   7000d0,65d0,
     j 20000d0,60d0,  22000d0,60d0,  25000d0,50d0,
     j 28000d0,40d0,  32000d0,20d0,     1d20, 0d0/

      dimension ptaxa(2,19,2)
      data ptaxa/ 
     y  1001, 75,  2001, 73,  3001, 71,  4001, 69,  5001, 67, 
     6  6001, 65,  7001, 63,  8001, 61,  9001, 59, 10001, 57, 
     1 11001, 55, 12001, 53, 13001, 51, 14001, 49, 15001, 47,
     6 16001, 45, 17001, 43, 18001, 41,  1d20,  0,
     e  1001,375,  2001,358,  3001,341,  4001,324,  5001,307, 
     6  6001,290,  7001,273,  8001,256,  9001,239, 10001,222,
     1 11001,205, 12001,188, 13001,171, 14001,154, 15001,137,
     6 16001,120, 17001,103, 18001, 86,  1d20,0/

c 2025 propterty tax credit - Table 1, table A, table B
      dimension pratea(2,8),pmaxeld(2,8),pmaxyng(2,5)
      data pratea/3000,.035, 5000,.04, 7000,.045, 9000,.05,
     & 11000,.055, 14000,.06, 18000,.065, 1d20,1d20/
      data pmaxeld/3000,375, 5000,330, 7000,300, 9000,260,
     & 11000,230, 14000,200, 18000,150, 1d20,1d20/
      data pmaxyng/5000,75, 9000,70, 14000,60, 18000,50,
     & 1d20,1d20/   


      logical oldt,olds,in
      dimension ptaba(2,8)
      data ptaba/
     & 3000,.035d0,  5000,.04d0,  7000,.045,  9000,.05d0,
     &11000,.055d0, 14000,.06d0, 18000,.065, 1.e20,  0d0/

      mst=d(2)
      m=int(filing(mst,1.,2.,3.,4.))
      sep=d(3)
      hy = max(0d0,c(2)+d(91)-c(79)+d(41))
c Pension Exclusion
      numpen=0
      if(x(5).ge.59.5) numpen=1
      if(x(6).ge.59.5) numpen=numpen+1
      penex=min(d(20)+d(72),numpen*20000d0)+c(79)
      oldt=d(205).gt.59
      olds=d(206).gt.59
      pension=d(20)+d(72)
      if(oldt.and.olds) then 
         penex=min(pension,40000d0)+c(79)
      elseif(oldt.or.olds) then
         penex=min(pension,20000d0)+c(79)
      else
         penex=0d0
      endif

c AGI
      agi=c(2)-penex

c Standard Deduction
      stded=stda(m)
      if(d(105).gt.0) stded=stded+3100

c Itemized Deductions 
      xitded=nyitemized(d,c,law,agi,c(2))

c College Tuition Deduction not implemented
      tuit=sum(d(143:144))
      edded=min(10000d0,tuit)

c Personal Exemptions for dependents only
      exemp=(c(68)-d(7))*1000

c Taxable Income
      deduc=max(stded,xitded)
      taxinc=max(0d0,agi-deduc-exemp)
c Tax Before Credits with Worksheets 1-16.
c Married filing separately uses the single rate schedule and tax
c computation worksheets 7-11 (IT-201-I 2022-2025, "Single and
c married filing separately - filing status 1 and 3").
      mtab=m
      if(m.eq.4) mtab=1
      if(law.le.2022) then 
         call nyminus(tab22(1,1,mtab),9,wkst22(1,1,mtab),7,agi,taxinc,
     &        taxbc)
      else
         call nyminus(tab24(1,1,mtab),9,wkst24(1,1,mtab),7,agi,taxinc,
     &        taxbc)
      endif
c Filing Requirement
      if(d(105).eq.1) then
         if(agi.le.4000) taxbc=0
      else
         if(agi.le.3000) taxbc=0
      endif

C Credits, Non-Refundable

C Household Credit
      hcred=0d0
      if(d(105).eq.0) then
         if(m.eq.1) then 
            hcred=tablki(hhca(1,1,1),9,c(2),d)
         elseif(m.eq.4.and.x(4).eq.6) then
c Status 66 retains its existing treatment.
            hcred=hhsepny(law,c(2),2+int(d(8)),hhca)
         elseif(m.eq.2.or.m.eq.3) then
            hcred=tablki(hhca(1,1,2),9,c(2),d)/sep
            ih=d(7)+d(8)-1
            if(c(2).le.20000) then 
               hcred=hcred+15*ih
            elseif(c(2).le.25000) then 
               hcred=hcred+10*ih
            elseif(c(2).le.32000) then 
               hcred=hcred+5*ih
            else
               hcred=0
            endif
         endif
      endif
      gcred=min(hcred,taxbc)      

c Real Property Tax Credit IT-214
      fagi=c(2)
      pcred=0
      if(law.le.2024) then 
         if(fagi.le.18000.d0) then
            loc=1+min(1,int(d(9)))
            hy=max(0d0,c(2)+d(91)-c(79)+d(41))
            pmax=tablki(ptaxa(1,1,loc),19,fagi,d)
            if(law.ge.2022.and.d(160).lt.12*450) then 
               ptaxrnt=.25*d(160)
            else
               ptaxrnt=0
            endif
            ptax=d(51)+ptaxrnt
            x29=max(0d0,hy*tablki(ptaba,8,fagi,d)) 
            pcred = .5*max(0.0d0,ptax-x29)
            pcred=min(pcred,pmax)
         else
            pcred=0
         endif
      elseif(law.ge.2025) then 
c 2025 IT-214 line 8: "If line 8 is more than $18,000, stop"
         if(fagi.le.18000) then 
            prate=tablki(pratea,8,fagi,d)
            po=prate*max(0d0,fagi)
c Line 13: "If line 13 [average monthly adjusted rent] is more
c than $450, stop; you do not qualify for this credit."
            if(d(160).le.12*450) then 
               ptax=d(51)+.25*d(160)
            else
               ptax=d(51)
            endif
            if(d(9).gt.0) then 
               pmax=tablki(pmaxeld,8,fagi,d)
            else
               pmax=tablki(pmaxyng,5,fagi,d)
            endif
c Line 19: "If line 19 is equal to or more than line 18, stop";
c otherwise line 20 is the whole amount from table A or B
            if(ptax.gt.po) pcred=pmax
         endif
      endif

c College Tuition Credit
      ctuit = d(143)+d(144)
      if(tuit.ge.5000.) then 
         edcred=.04*ctuit
      else
         edcred=min(200d0,ctuit)
      endif

C Refundable Credits

c Earned Income Credit 
      earny = c(37)
       eitc=c(59)
c 2021 NYS eic for individuals with No Qualifying Children
      earncr = max(0.0d0,.3d0*eitc-min(hcred,max(0d0,taxbc)))

c Child and Dependent Care Credit
c IT-216 line 13: decimal from the NYS child and dependent care
c credit limitation table (the table includes the 606(c)(1-b)
c factors, so no further multiplier is applied)
      percen=pnycdc(agi)
      num=numlt(13,d)
      if(num.eq.0) then 
         chcrlim=0
      elseif(num.eq.1) then 
         chcrlim=3000
      elseif(num.eq.2) then
         chcrlim=6000
      elseif(num.eq.3) then
         chcrlim=7500
      elseif(num.eq.4) then 
         chcrlim=8500
      elseif(num.gt.4) then 
         chcrlim=9000
      endif
      if(mst.eq.2) then 
         expense=min(chcrlim,c(205),c(206),d(64))
      else
         expense=min(chcrlim,c(205),d(64))
      endif
      chcr = c(73)*expense*percen
      if(mst.eq.6) chcr=0

c Empire State Child Tax Credit
      if(law.le.2024) then 
          call nyctc18(d,c,law,ctc)
      else
c 2025 IT-213 lines 1-9: $1,000 per child under 4, $330 per child
c 4-16, less 1.65% of FAGI (rounded down to $1,000) over the limit
          call nyctc(ctc,d,c,law,mst,agi)
      endif

c Tax Law 606(qqq): 2025 inflation refund based on the 2023 IT-201.
c In payment year mode this record stands in for the 2023 return.
      rebate=0d0
      if((law.eq.2023.or.law.eq.2025).and.d(105).eq.0d0) then
         rbagi=anint(agi)
c x(4) retains surviving spouse status after conversion to HOH.
         if(m.eq.2.or.x(4).eq.5d0) then
            if(rbagi.le.150000d0) then
               rebate=400
            elseif(rbagi.le.300000d0) then
               rebate=300
            endif
         else
            if(rbagi.le.75000d0) then
               rebate=200
            elseif(rbagi.le.150000d0) then
               rebate=150
            endif
         endif
      endif
      rebate=rebatef(rebate,law,2023,2025)
      
      refno=gcred+edcred
      refcrd=pcred+ctc+earncr+chcr+rebate
      credit=refno+refcrd
      statax=max(0d0,taxbc-refno)-refcrd
      return
      end

      subroutine nyctc(ctc,d,c,law,mst,agi)
c Empire State Child Credit, Tax Law 606(c-1), Form IT-213. Refundable.
c 2018-2024: the greater of 33% of the federal child credit computed
c   under pre-TCJA rules (IT-213 worksheets A and C) attributable to
c   NY qualifying children, or $100 per NY qualifying child. The $100
c   minimum is not available if FAGI exceeds the threshold.
c   NY qualifying children are ages 4-16 through 2022, 0-16 2023-2024.
c 2025+: $1000 per child under 4 plus $330 (2025) or $500 (2026+) per
c   child 4-16, reduced by $16.50 for each $1000 by which FAGI (rounded
c   down to $1000) exceeds the threshold.
c   https://www.tax.ny.gov/pit/credits/empire_state_child_credit.htm
c Thresholds: $110,000 joint, $55,000 separate, $75,000 otherwise.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/nyctca/law,mst,nfed,nny,nlt4,n4to16,thresh,fagi,excess,
     &   wa1,wa6,wa8,wa11,wanon,wc3,wc6,wc9,wcadd,fedcr,x33,x100,ctc

      ctc=0d0
      nny=0
      excess=0d0
      wa1=0d0
      wa6=0d0
      wa8=0d0
      wa11=0d0
      wanon=0d0
      wc3=0d0
      wc6=0d0
      wc9=0d0
      wcadd=0d0
      fedcr=0d0
      x33=0d0
      x100=0d0
      fagi=c(2)
      if(mst.eq.2.or.mst.eq.5) then
         thresh=110000d0
      elseif(mst.eq.3.or.mst.eq.6) then
         thresh=55000d0
      else
         thresh=75000d0
      endif
      nfed=numlt(17,d)
      nlt4=numlt(4,d)
      n4to16=max(0,nfed-nlt4)

      if(law.ge.2025) then
         if(law.eq.2025) then
            amt416=330d0
         else
            amt416=500d0
         endif
c IT-213 line 6: FAGI rounded down to the nearest $1000
         if(int(extnd(88)).eq.1) then
            excess=max(0d0,1000d0*aint(max(0d0,fagi)/1000d0)-thresh)
         else
            excess=max(0d0,fagi-thresh)
         endif
         ctc=1000d0*nlt4+amt416*n4to16
         ctc=max(0d0,ctc-16.5d0*excess/1000d0)
      else
         if(law.le.2022) then
            nny=n4to16
         else
            nny=nfed
         endif
         if(nny.gt.0) then
c Worksheet A: pre-TCJA federal child credit, limited by tax liability
            wa1=1000d0*nfed
            wa6=rup(max(0d0,fagi-thresh),1000d0)
            wa8=max(0d0,wa1-.05d0*wa6)
            wa11=max(0d0,c(52)+c(70)-(c(51)+c(53)+c(54)+c(56)))
            wanon=min(wa8,wa11)
c Worksheet C: pre-TCJA additional child tax credit
            wc3=wa8-wanon
            wc6=.15d0*max(0d0,c(37)-3000d0)
            wc9=0d0
            if(nfed.ge.3) wc9=max(0d0,.5d0*c(75)-c(59))
            wcadd=min(wc3,max(wc6,wc9))
            fedcr=wanon+wcadd
c IT-213 lines 9-16: share attributable to NY qualifying children
            x33=.33d0*fedcr*nny/nfed
            x100=100d0*nny
            if(fagi.gt.thresh) x100=0d0
            ctc=max(x33,x100)
         endif
      endif
c      if(int(extnd(30)).eq.133) write(*,nyctca)
      return
      end
 
      subroutine nyminus(tab,ntab,wkst,nwkst,agi,taxinc,statax)
      implicit double precision (A-H,O-Z)
      dimension tab(3,ntab),wkst(5,nwkst)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/nml/agi,jj,thres,excagi,taxinc,progtax3,
     & flattax,rt,ii,rba4,bai5,x8,x9,statax
      do i=1,ntab
         ii=i
         if(taxinc.lt.tab(1,i)) exit
      enddo
      rt=tab(2,ii)/100d0
      flattax=taxinc*rt
      progtax3=flattax-tab(3,ii)

      if(agi.gt.25d6) then 
         statax=flattax
         return
      endif

      do j=1,7
         jj=j
         if(taxinc.lt.wkst(2,jj)) exit
      enddo

      if(jj.ge.2) then 
         thres=wkst(2,jj-1)
      else
         thres=107650
      endif
      rba4=wkst(3,jj)
      bai5=wkst(4,jj)
c Worksheets 1, 7 and 12, line 3: taxable income times the
c worksheet rate (wkst(5,1), e.g. 6% for head of household), not
c the rate of the bracket that holds taxable income
      if(jj.eq.1.and.wkst(5,1).gt.0) flattax=taxinc*wkst(5,1)/100d0
      excagi=max(0d0,agi-thres)
      x8=min(excagi,50000d0)/50000d0
      if(int(bai5).eq.0) bai5=(flattax-progtax3)
      x9=bai5*x8
      statax=progtax3+rba4+x9
      if(int(extnd(30)).eq.133) write(8,nml)
      return
      end


      subroutine nytaxp(agi,y,mri,taxbc)
      implicit double precision(a-h,o-z)
      dimension tab(2,10,3),ws(9,3)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data tab/
     s      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,
     2     21400.d0,   5.9d0 ,  80650.d0, 5.97d0,215400.d0,  6.33d0,
     1   1077550.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1d20,10.9d0,
     h     12800.0d0,   4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,
     &     32200.0d0,   5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,
     &   1616450.0d0,  6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     m     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,
     &     43000.d0,   5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,
     &   2155350.d0,   6.85d0, 5.e6,9.65d0, 25d6,10.3d0, 1d20,10.9d0/
      data ws/
     s 5*0d0,526d0,1646d0,3187d0,64317d0,
     h 5*0d0,742d0,2143d0,47403d0,79905d0,
     j 5*0d0,474d0,1056d0,2736d0,63086d0/
      tb=min(y,tab(1,1,mri))*tab(2,1,mri)/100.d0
      do i=2,9
         ii=i
         rate=tab(2,i,mri)/100.d0
         if(y.gt.tab(1,i,mri)) then 
            tb=tb+(tab(1,i,mri)-tab(1,i-1,mri))*rate
         else
            exit
         endif
      enddo
      if(agi.gt.tab(1,ii-1,mri)+50000) then 
         taxbc=y*tab(2,ii,mri)/100
      else
         topup=max(0d0,(y-tab(1,ii,mri))*tab(2,ii+1,mri)/100.d0)
         tb=tb+topup
         e3=y*tab(2,ii+1,mri)/100d0
         e5=e3-tb
         e7=e5-ws(ii,mri)
         e8=max(0d0,agi-max(107650d0,tab(1,ii,mri)))
         e9=min(1d0,max(0d0,e8)/50000d0)
         e10=e7*e9
         taxbc=tb+ws(ii,mri)+e10
      endif
      return 
      end
      subroutine nymakewks
      dimension tab(2,10,3)
      data tab/
     &      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,
     &     21400.d0,   5.9d0 ,  80650.d0, 5.97d0,215400.d0,  6.33d0,   
     &   1077550.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     &     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,
     &     43000.d0,   5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,   
     &   2155350.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     &     12800.0d0,   4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,
     &     32200.0d0,   5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,
     &   1616450.0d0,  6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0/
          j=1
          i=1
          rated=tab(2,1,i)/100
          save=0
c          write(*,*)1,rated*100,brkd,save
          write(*,1)int(tab(1,1,i)),tab(2,1,i),int(save)

          j=2
          rated=(tab(2,2,i)-tab(2,1,i))/100
          brkd=tab(1,1,i)-0
          save=rated*brkd
c          write(*,*)2,rated*100,brkd,save
          write(*,1)int(tab(1,2,i)),tab(2,2,i),int(save)

c          j=3
c          rated=(tab(2,3,i)-tab(2,2,i))/100
c          brkd=tab(1,2,i)-tab(1,1,i)
c          save=save+rated*brkd
c          write(*,*)3,rated*100,brkd,save
c          write(*,1)int(tab(1,3,i)),tab(2,3,i),int(save)
       do j=3,10
          rated=(tab(2,j,i)-tab(2,j-1,i))/100
          brkd=tab(1,j-1,i)-tab(1,j-2,i)
          save=save+rated*brkd
c          write(*,*)3,rated*100,brkd,save
          write(*,1)int(tab(1,j,i)),tab(2,j,i),int(save),
     & rated*100,brkd
       enddo
1      format(i8,',',f5.2,',',i7,',',f5.2,f8.0)
2      format(e8.1,',',f5.2,',',i7,',')
       stop
       end

      double precision function pnycdc(agi)
c IT-216 (2018-2025) line 13, "New York State child and dependent
c care credit limitation table" in the instructions: $25,000 or
c less 1.100; 25,000-40,000 falls to 1.001; 40,000-50,000 1.000;
c 50,000-55,000 1.162 to 0.863; 55,000-60,000 0.927 to 0.601;
c 60,000-65,000 1.070 to 0.476; 65,000-150,000 0.600; over
c 150,000 0.200. Linear between the nodes (the table uses $200
c steps).
      implicit double precision(a-h,o-z)
      dimension chcra(3,10)
      data chcra/
     & 25000,1.100,1.067,  30000,1.099,1.067,  35000,1.066,1.034,
     & 40000,1.033,1.000,  50000,1.000,1.000,
     & 55000,1.162,0.863,  60000,0.927,0.601,
     & 65000,1.070,0.476, 150000,0.600,0.600,   1d20,0.200,0.200/
      do index=1,10
         ii=index
         if(agi.lt.chcra(1,index)) exit
      enddo
      if(ii.eq.1) then
         pnycdc=1.1
      elseif(ii.eq.10) then
         pnycdc=.2
      else
         range=chcra(1,ii)-chcra(1,ii-1)
         delta=chcra(2,ii)-chcra(3,ii)
         excess=agi-chcra(1,ii-1)
         pnycdc=chcra(2,ii)-excess*delta/range
      endif
      return
      end
