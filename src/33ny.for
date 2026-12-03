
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
      data a2,a3,a4,a5,a6,a7,a8,a9,a10,
     & wc1,wc2,wc3,wc4,wc5,wc6,wc7,wc8,wc9,
     & f6,f7,f8,f9,f10,f11,f12,f13,f14,f14,f15,f16
     & /30*-9/ 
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
      a3=a3a(int(d(7)))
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
      

      subroutine nytax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then 
         call nytax77(d,c,statax,law)
      else
         call nytax22(d,c,statax,law)
      endif
      c(74)=statax
      return 
      end

      subroutine nytax22(d,c,statax,law)
      implicit double precision(a-h,o-z)

      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/xcom/x(55)
      dimension d(255),c(255)
      dimension tab22(3,9,3),tab24(3,9,3),tab26(3,9,3)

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
     h    12800,  4.00,     0.00,     17700, 4.50,    64.00,
     h    20900,  5.25,   196.38,    107650, 5.50,   248.63,
     h   269300,  6.00,   786.88,   1616450, 6.85,  3075.93,
     h  5000000,  9.65, 48336.53,  25000000,10.30, 80836.53,
     h     1d20, 10.90,230836.53/

c 2026: IT-2105-I (2026) p.10, "New York State tax rates": 3.90%,
c 4.40%, 5.15%, 5.40%, 5.90%, 6.85%, 9.65%, 10.3%, 10.9% at the 2024
c bracket limits (third column: rate x limit - tax, as tab24)
      data tab26/
     s     8500,  3.90,        0,     11700, 4.40,    42.50, 
     s    13900,  5.15,   130.25,     80650, 5.40,   165.00, 
     s   215400,  5.90,   568.25,   1077550, 6.85,  2614.55,
     s  5000000,  9.65, 32785.95,  25000000,10.30, 65285.95,
     s     1d20, 10.90,215285.95,
     j    17150., 3.90,     0.00,    23600.,4.40,     85.75,
     j    27900., 5.15,   262.75,   161550.,5.40,   332.50,
     j   323200., 5.90,  1140.25,  2155350.,6.85,  4210.65,
     j  5000000., 9.65, 64560.45, 25000000.,10.30,97060.45,
     j  1d20    ,10.90,247060.45,
     h    12800,  3.90,     0.00,     17650, 4.40,    64.00,
     h    20900,  5.15,  196.375,    107650, 5.40,  248.625,
     h   269300,  5.90,  786.875,   1616450, 6.85, 3345.225,
     h  5000000,  9.65,48605.825,  25000000,10.30,81105.825,
     h     1d20, 10.90,231105.825/

      dimension wkst22(5,7,3),wkst24(5,7,3),wkst26(5,7,3)
c 2026: IT-2105-I (2026) tax computation worksheets 1-16: worksheet 1
c "Multiply line 2 by 5.40%", 2 base 333 / benefit 807, 3 1,140 /
c 3,071, 4 4,211 / 60,350, 5 64,561 / 32,500; 7 "by 5.90%", 8 567 /
c 2,047, 9 2,614 / 30,172, 10 32,786 / 32,500; 12 "by 5.90%", 13 787 /
c 2,559 (taxable income over $269,300 but not more than $1,616,450),
c 14 3,346 / 45,260, 15 48,606 / 32,500
      data wkst26/
     s       7,  215400,     0,      0,  5.9,
     8       8, 1077550,   567,   2047,    0,
     9       9,     5d6,  2614,  30172,    0,
     O      10,    1d20, 32786,  32500,    0,
     1      11,    1d20,     0,      0, 10.9,
     &    10*0,
     j       1,  161550,     0,      0,  5.4,
     2       2,  323200,   333,    807,    0,
     3       3, 2155350,  1140,   3071,    0,
     4       4,     5d6,  4211,  60350,    0,
     5       5,    1d20, 64561,  32500,    0,
     6       6,    1d20,     0,      0, 10.9,
     &     5*0,
     h      12,  269300,     0,      0,  5.9,
     3      13, 1616450,   787,   2559,    0,
     4      14,     5d6,  3346,  45260,    0,
     5      15,    1d20, 48606,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/
c columns are worksheet#,rec-base-amt,incr-ben-amt,mult-by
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
     3      13, 1641450,   787,   2289,    0,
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
     3      13, 1641450,   752,   1616,    0,
     4      14,     5d6,  2368,  45261,    0,
     5      15,    1d20, 47629,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/

      dimension stda(4)
      data stda/8000,16050,11200,8000/

c Itemized deduction limitation (s,j,h)
      dimension dedsopa(3,2021:2026)
c 2026: not yet published. The amounts are the pre-TCJA IRC 68(b)
c thresholds ($250,000 / $300,000 / $275,000 for 2013, indexed by
c CPI-U from 2012 and rounded down to $50; this reproduces 2025).
c CPI-U Sep 2024-Aug 2025 average 319.205 / Sep 2011-Aug 2012 average
c 228.149 = 1.39911
      data dedsopa/
     1 282400,228850,310600,  290850,349000,319950,
     3 313200,375850,344500,  330200,396250,363250,
     5 340700,408850,374800,  349750,419700,384750/ 
      dimension dedadjsopa(3)
      data dedadjsopa/100000,200000,150000/

      dimension dedtab(2,4)
      data dedtab/100000,0, 475000,.25, 525000,.25, 1d20,.5/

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
      mdedsopa=m
      if(m.eq.4)mdedsopa=1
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
      agix=max(0d0,agi)

c Standard Deduction
      stded=stda(m)
      if(d(105).gt.0) stded=stded+3100

c Itemized Deductions 
      stmisc=max(0.0d0,d(63)-.02*agix)
      edical=max(0.0d0,d(47)+d(48)+d(49)-.1*agix)
      stat=  d(51)+d(54)
      sttax= min(10000.d0/sep,d(51)+d(50)+d(54))
      dedsop= dedsopa(mdedsopa,law)/sep
      excess=max(0d0,c(2)-dedsop)
      dedphs=min(.8d0*c(24),.03d0*excess)
      xitded=c(30)-c(20)+edical+stat+stmisc-sttax-dedphs
      phasit=0
      procen=0

c Itemized deduction adjustment
      if(agi.gt.100000.and.agi.le.475000) then
         phasit=filing(m,100000.,200000.,150000.,100000.)
         procen=max(0.0d0,min(50000.0d0,agi-phasit)/50000.)
         adjust = .25*xitded*procen
      else if(agi.gt.475000.and.agi.le.525000) then
         procen = (agi-475000.)/50000.
         adjust = .25*xitded*procen
      else if(agi.gt.525000.and.agi.le.1000000) then
         adjust = .5*xitded
      elseif(agi.gt.1000000) then 
         adjust=xitded
      else
         adjust = 0
      endif
      xitded = max(0.d0,xitded-adjust)
      deduc=max(stded,xitded)

c College Tuition Deduction not implemented
      tuit=sum(d(143:144))
      edded=min(10000d0,tuit)

c Personal Exemptions for dependents only
      exemp=(c(68)-d(7))*1000

c Taxable Income
      deduc=max(stded,xitded)
      taxinc=max(0d0,agi-deduc-exemp)
c Tax Before Credits with Worksheets 1-16.
      write(8,*)
      write(8,*)' taxsimid=',d(100)
      if(law.le.2022) then 
         call nyminus(tab22(1,1,m),9,wkst22(1,1,m),7,agi,taxinc,taxbc) 
      elseif(law.le.2025) then
         call nyminus(tab24(1,1,m),9,wkst24(1,1,m),7,agi,taxinc,taxbc) 
      else
c 2026: married filing separately (m=4) uses the single schedule and
c worksheets 7-11 (IT-2105-I "Single and married filing separately")
         mtab=m
         if(m.eq.4) mtab=1
         call nyminus(tab26(1,1,mtab),9,wkst26(1,1,mtab),7,agi,taxinc,
     &      taxbc) 
      endif
c Filing Requirement
      if(d(105).eq.1) then
         if(agi.le.4000) taxbc=0
      else
         if(agi.le.3000) taxbc=0
      endif

C Credits, Non-Refundable

C Household Credit
      if(d(105).eq.0) then
         if(m.eq.1) then 
            hcred=tablki(hhca(1,1,1),9,c(2),d)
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
      else
         hcred=0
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
      if(law.ge.2026) then
c 2026+: Tax Law 606(c-2) (L.2026 S.9009-C/A.10009-C, Part A, sec. 2)
c replaces the federal-based credit: qualifying expenses up to $3,000
c / 6,000 / 7,500 / 8,500 / 9,000 for 1/2/3/4/5+ qualifying
c individuals and up to earned income (lesser spouse if joint) times
c the applicable percentage, "fifty-five percent ... of fifteen
c thousand dollars or less", "reduced by twenty-five hundred
c thousandths of a percentage point for each dollar" of NYAGI over
c $15,000, not below four percent; "reduced by twenty dollars for each
c one thousand dollars" of NYAGI over $750,000. A married individual
c filing separately is not an eligible taxpayer (2)(A)(ii).
         if(mst.eq.2) then 
            expense=max(0d0,min(chcrlim,c(205),c(206),d(64)))
         else
            expense=max(0d0,min(chcrlim,c(205),d(64)))
         endif
         pct26=max(.04d0,.55d0-.0000025d0*max(0d0,agi-15000d0))
         chcr=expense*pct26
         chcr=max(0d0,chcr-20d0*aint(max(0d0,agi-750000d0)/1000d0))
         if(sep.eq.2) chcr=0d0
      endif

c Empire State Child Tax Credit
      if(law.le.2024) then 
          call nyctc18(d,c,law,ctc)
      else
c 2025 IT-213 lines 1-9: $1,000 per child under 4, $330 per child
c 4-16, less 1.65% of FAGI (rounded down to $1,000) over the limit
          call nyctc(ctc,d,c,law,int(d(7)),agi)
      endif

c Inflation Refund 
c https://cnycentral.com/news/local/ny-inflation-refund-checks-how-much-you-could-get
      if(law.eq.2023) then
         if(m.eq.2) then
            if(agi.le.150000) then 
               rebate=400
            elseif(agi.le.300000) then 
               rebate=300
            else
               rebate=0
            endif
         else
            if(agi.le.75000) then 
               rebate=200
            elseif(agi.le.150000) then 
               rebate=150
            else
               rebate=0
            endif
         endif
      else
         rebate=0
      endif
      rebate=rebatef(rebate,law,2023,2025)
      
      refno=gcred+edcred
      refcrd=pcred+ctc+earncr+chcr+rebate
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
      write(8,nml)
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
