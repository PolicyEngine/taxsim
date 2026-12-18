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
      

      subroutine nytax22(d,c,statax,law)
      implicit double precision(a-h,o-z)

      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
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

c Itemized deduction limitation (s,j,h,separate): IT-196-I Table 1
c and line 40 worksheet line 6. Married filing separately has its own
c amount (2022: $174,500), not half the single amount.
      dimension dedsopa(4,2021:2025)
      data dedsopa/
     1 282400,338850,310600,169400,  290850,349000,319950,174500,
     3 313200,375850,344500,187900,  330200,396250,363250,198100,
     5 340700,408850,374800,204400/ 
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


      logical oldt,olds,in,exact
      dimension ptaba(2,8)
      data ptaba/
     & 3000,.035d0,  5000,.04d0,  7000,.045,  9000,.05d0,
     &11000,.055d0, 14000,.06d0, 18000,.065, 1.e20,  0d0/

c nlaw restores the input that option 49 omitted federally.
      fed(i)=merge(0d0,d(i),i.eq.int(extnd(49)))
      fedabs(i)=abs(fed(i))

c IT-196. Round only in exact mode. Allow for binary error on
c input lines. Subsequent fractions use whole-dollar operands.
      whole(v,s)=merge(sign(aint(abs(v))+merge(1d0,0d0,
     &   .5d0-mod(abs(v),1d0).le.64d0*epsilon(1d0)*s),v),v,exact)
      rounded(v)=merge(anint(v),v,exact)

      exact=int(extnd(88)).gt.0
      mst=d(2)
      m=int(filing(mst,1.,2.,3.,4.))
      sep=d(3)
      hy = max(0d0,c(2)+d(91)-c(79)+d(41))
c Pension Exclusion
      oldt=d(205).gt.59
      olds=d(206).gt.59
      pension=d(20)+d(72)
      pensub=0d0
      if(oldt.and.olds) then
         pensub=min(pension,40000d0)
      elseif(oldt.or.olds) then
         pensub=min(pension,20000d0)
      endif
      penex=0d0
      if(oldt.or.olds) penex=pensub+c(79)

c AGI
      agi=c(2)-penex
      if(d(105).gt.0) then
         i49=int(extnd(49))
         if(d(101).ge.2021) then
c Form 461 net plus its disallowed loss, then allowed negative
c rent (added after Form 461). Do not mix in excluded benefits.
            allowed=c(227)+c(226)+min(0d0,c(151))
            divs=c(4)
            if(i49.ne.12) divs=divs-.001d0
            other=fed(21)
c Without the dependent flag, law24 groups 21 instead of the
c four additional business slots with 17 on Form 461.
            if(i49.eq.105.and.d(101).ge.2024)
     &         other=fed(211)+fed(214)+fed(212)+fed(215)
            agi=fed(11)+divs+fed(14)+fed(20)+fed(23)+fed(72)
     &         +c(6)+other+fed(24)+fed(19)+fed(224)
     &         +allowed-c(17)
            agi=agi+fed(22)+c(78)
            depagi=agi+c(79)
            if(oldt.or.olds) then
               agi=agi-pensub
            else
               agi=depagi
            endif
         else
c Option 79 can pair the state return with earlier federal law.
            depagi=c(2)
            if(i49.ne.12) depagi=depagi-.001d0
            agi=depagi-penex
         endif
c Federal wages and SE use totals formed before option 49.
         wages=0d0
         if(i49.ne.11) wages=abs(d(85))+abs(d(86))
         schedc=fedabs(211)+fedabs(212)+fedabs(214)+fedabs(215)
         if(i49.ne.17) schedc=schedc+abs(d(17)-d(216))+abs(d(216))
c Schedule E uses the allowed rental amount. Option 86
c supplies the total instead. Under 89, the two amounts folded
c into 79 survive there even if 49 clears one on Schedule C.
         business=schedc+abs(c(8))
         if(extnd(86).le.0) then
            business=schedc+abs(c(151))+fedabs(74)+fedabs(75)
     &              +fedabs(76)+fedabs(77)+fedabs(78)+fedabs(213)
            if(i49.ne.79) then
               other=d(79)
               if(extnd(89).gt.0) then
                  other=other-d(211)-d(212)
                  if(i49.eq.211.or.i49.eq.212)
     &               business=business+abs(d(i49))
               endif
               business=business+abs(other)
            endif
         endif
c Only the allowed loss and subsequent rent reach this sum.
         separate=fedabs(21)
         if(c(226).gt.0) then
            business=abs(c(227)+c(226))+max(0d0,-c(151))
            if(i49.eq.105.and.d(101).ge.2024)
     &         separate=fedabs(211)+fedabs(212)
     &                 +fedabs(214)+fedabs(215)
         endif
         gains=fedabs(68)+fedabs(70)+fedabs(18)
         if(c(5).lt.c(6)) gains=abs(c(6))
         scale=wages+business+gains+fedabs(14)+fedabs(19)
     &        +fedabs(20)+separate+fedabs(23)+fedabs(24)
     &        +fedabs(72)+fedabs(224)+abs(c(17))
         if(i49.ne.12) scale=scale+abs(c(4)-.001d0)
c IT-201 filing depends on federal AGI before NY subtractions.
         scale=scale+fedabs(22)+abs(c(78))
         stscale=scale+abs(c(79))
c For older filers penex removes taxable Social Security.
         if(oldt.or.olds) stscale=scale+abs(pensub)
         scale=scale+abs(c(79))
         tol=64d0*epsilon(1d0)*scale
      endif
      agix=max(0d0,agi)

c Standard Deduction
      stded=stda(m)
      if(d(105).gt.0) then
         stded=stded+3100
c IT-201 line 34, single, item C Yes. For a dependent
c deducting a Form 461 loss, $3,100 is the entire amount.
         if(c(227).lt.0) stded=3100d0
      endif

c Itemized Deductions 
      stmisc=max(0.0d0,d(63)-.02*agix)
      edical=max(0.0d0,d(47)+d(48)+d(49)-.1*agix)
      stat=  d(51)+d(54)
      dedsop= dedsopa(m,law)
      if(law.eq.2025.and.d(105).gt.0) then
         fedagi=whole(depagi,scale)
         stateagi=whole(agi,stscale)
c Line 40 worksheet. Replace capped Schedule A taxes (c(215))
c with property tax and full income or sales tax (line 5).
c Medical, investment interest and casualty losses are exempt
c from the limitation.
c Each rounded worksheet line has its own operands.
         tax5=max(0d0,d(50),c(217)-stat)
         taxes=abs(d(51))+abs(d(54))
         taxscale=tax5
         if(tax5.gt.max(0d0,d(50))) taxscale=abs(c(217))+taxes
         tax5=whole(tax5,taxscale)
         other=c(30)-c(215)-c(20)-c(31)-c(23)
         residual=abs(c(30))+abs(c(215))+abs(c(20))
     &           +abs(c(31))+abs(c(23))
         total=tax5+whole(stat,taxes)+whole(c(31),abs(c(31)))
     &        +whole(c(23),abs(c(23)))+whole(other,residual)
     &        +whole(stmisc,abs(d(63))+.02d0*agix)
         exempt=max(0d0,d(61)-100d0-.1d0*max(0d0,fedagi))
         casualty=whole(exempt,abs(d(61))+.1d0*max(0d0,fedagi))
         base40=max(0d0,total-casualty-whole(d(57),abs(d(57))))
         excess=max(0d0,fedagi-dedsop)
         dedphs=rounded(min(.8d0*base40,.03d0*excess))
c Worksheet 2 lines 3-8. Only subtract the portion of line 5
c remaining after the overall limitation.
         ratio=0d0
         if(base40.gt.0) ratio=rounded(10000d0*dedphs/base40)
         sub41=tax5-rounded(tax5*ratio/10000d0)
         edscale=abs(d(47))+abs(d(48))+abs(d(49))+.1d0*agix
         xitded=total+whole(edical,edscale)-dedphs-sub41
c IT-196 lines 46-47, worksheets 3 and 4, single filer.
c Section 615(g) still applies to unrounded income by default.
         sttol=64d0*epsilon(1d0)*stscale
         if(exact) sttol=0d0
         if(stateagi-1000000d0.gt.sttol) then
c Retain the existing omission of line 47 charity above $1m.
            xitded=0d0
         elseif(stateagi.gt.525000) then
            xitded=xitded-rounded(xitded/2)
         elseif(stateagi.gt.100000) then
            quarter=rounded(xitded/4)
            ramp=min(50000d0,stateagi-100000d0)
            if(stateagi.gt.475000) then
               xitded=xitded-quarter
               ramp=stateagi-475000d0
            endif
            xitded=xitded-rounded(quarter*rounded(ramp/5)/10000d0)
         endif
         xitded=max(0d0,xitded)
      else
         sttax= min(10000.d0/sep,d(51)+d(50)+d(54))
         excess=max(0d0,c(2)-dedsop)
         dedphs=min(.8d0*c(24),.03d0*excess)
         xitded=c(30)-c(20)+edical+stat+stmisc-sttax-dedphs
         phasit=0
         procen=0

c Itemized deduction adjustment
         if(agi.gt.100000.and.agi.le.475000) then
c IT-196-I worksheet 3 line 2: status 1 or 3 $100,000, status 4
c $150,000, status 2 or 5 $200,000 (Tax Law 615(f)(1)). filing()
c takes the mstat code, not the column index m.
            phasit=filing(mst,100000.,200000.,150000.,100000.)
            procen=max(0.0d0,min(50000.0d0,agi-phasit)/50000.)
            adjust = .25*xitded*procen
         else if(agi.gt.475000.and.agi.le.525000) then
c IT-196-I worksheet 4: line 5 = 25% of line 45 (line 3) plus the
c phased 25% (line 4) (Tax Law 615(f)(1) plus (f)(2)).
            procen = (agi-475000.)/50000.
            adjust = .25*xitded + .25*xitded*procen
         else if(agi.gt.525000.and.agi.le.1000000) then
            adjust = .5*xitded
         elseif(agi.gt.1000000) then
            adjust=xitded
         else
            adjust = 0
         endif
         xitded = max(0.d0,xitded-adjust)
      endif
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
c IT-201, Who must file, Tax Law 651(a)(1)(B). No NY additions.
         if(depagi-3100d0.le.tol) taxbc=0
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

c IT-214 line 4 excludes anyone claimable as a dependent.
      if(d(105).gt.0) pcred=0d0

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
