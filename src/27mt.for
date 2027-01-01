c MCA 15-30-2337(9), formerly 15-30-171(9). Count income
c without letting one loss offset a profit.
c Positive nonprop represents alimony. Social Security enters in
c 1983 (Laws of Montana 1981, ch. 584, sec. 1 excludes it).
c This is income before the adjustments that federal AGI is after.
c "Without regard to loss" holds for a negative wage and any other
c entry below zero as well.
      double precision function hhmont(d,law)
      implicit double precision(a-h,o-z)
      dimension d(255)
      hhmont=max(0d0,d(11)-min(0d0,d(85))-min(0d0,d(86)))
     &      +sum(max(0d0,d([12,14,19,20,23,41,82])))
     &      +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &      +max(0d0,d(211))+max(0d0,d(212))
     &      +max(0d0,d(214))+max(0d0,d(215))
     &      +max(0d0,d(213))+max(0d0,d(79))+max(0d0,d(21))
     &      +max(0d0,d(68))+max(0d0,d(70))
      if(law.ge.1983) hhmont=hhmont+d(91)
      end

c Replace the AGI deduction only for choosing a band.
c Schedule SE lines 4a, 9-13 are in nominal cents for each spouse.
c sstax saves net earnings before the $400 test in c(219:220).
c Through federal 2023 option 87 replaces the deduction of federal
c income, but not in 2011 and 2012. Keep the replaced one.
      double precision function mtseadj(d,c,iyr)
      implicit none
      integer iyr,k
      double precision d(255),c(255),himax,ssmax,ny215round
      double precision stflate,scale,net,pay,room,ss,hi,ded
      double precision dummy,extnd
      logical holiday
      common/himaxc/himax(1960:2026)
      common /psubr/ dummy(13),extnd(0:100)
      mtseadj=0d0
      holiday=iyr.eq.2011.or.iyr.eq.2012
      if(extnd(87).gt.0d0.and.iyr.le.2023.and..not.holiday) return
      scale=100d0*stflate(d)
      mtseadj=.5d0*c(175)
      if(holiday) mtseadj=c(214)
      ded=0d0
      do k=1,2
         net=scale*c(218+k)
         net=ny215round(net,net)
         if(net.lt.40000d0) cycle
         pay=max(0d0,scale*d(84+k))
         room=max(0d0,100d0*ssmax(iyr)-pay)
         ss=merge(104d0,124d0,holiday)*min(net,room)/1000d0
         ss=ny215round(ss,max(ss,pay))
c Medicare had a wage base through 1993.
         if(iyr.le.1993)
     &      net=min(net,max(0d0,100d0*himax(iyr)-pay))
         hi=29d0*net/1000d0
         hi=ny215round(hi,max(hi,pay))
         if(holiday) then
            ded=ded+anint((596d0*ss+500d0*hi)/1000d0)
         else
            ded=ded+anint((ss+hi)/2d0)
         endif
      enddo
      mtseadj=mtseadj-ded/scale
      end

c Household income in whole dollars for option 88. Rounding once and
c rounding after cents can give two dollars. That matters only if a
c limit lies between them, so compare what the tables say (s1, s2).
c Then rounding once counts, unless the older income is in the band
c that a form with the deduction in cents gives.
      double precision function hypick(once,cents,s1,s2,sold)
      implicit double precision(a-h,o-z)
      hypick=once
      if(abs(s1-s2).gt.1d-9.and.abs(sold-s2).le.1d-9) hypick=cents
      end

c Nonprop without the cent that the marginal pass adds, so that a
c return and its marginal pass follow the same rule at zero.
      double precision function xnonpr(d)
      implicit double precision(a-h,o-z)
      common/mtrstep/fdiff,mtr
      dimension d(255)
      xnonpr=d(21)
      if(mtr.eq.21) xnonpr=xnonpr-fdiff/stflate(d)
      if(abs(xnonpr).lt.1d-6) xnonpr=0d0
      end

c The first spouse's share of a couple's Social Security. A sole
c spouse of 65 or older has all of it. So has a sole spouse of 62 or
c older when both ages are given, because nobody younger can draw a
c retirement benefit. A spouse's 40 doesn't count as given: TAXSIM
c puts it in when neither age is there. Otherwise half each.
      double precision function ssolder(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      ssolder=.5d0
      if(d(9).eq.1d0) then
         ssolder=merge(1d0,0d0,d(205).ge.65d0)
      elseif(d(9).eq.0d0.and.min(d(205),d(206)).gt.0d0.and.
     &       d(205).ne.40d0.and.d(206).ne.40d0.and.
     &       ((d(205).ge.62d0).neqv.(d(206).ge.62d0))) then
         ssolder=merge(1d0,0d0,d(205).ge.62d0)
      endif
      end

      subroutine mttax77(d,cin,statax,law)
c guessed at 2024 values for tabt1,retlim,minst,xmp,pmax
c 
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024,las=1)
      namelist/mt27/fitaxu,fitaxc,xitded
     &,exemph,exempw,yh,yw,exempd,exempdh,exempdw,taxyhs,taxyws,stdedh,
     & stdedw,taxhs,taxws,taxyhi,taxyhwi,taxh,taxw,items,
     & age65ded,crdnon

      common/oneage/lone
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mrhc/mrh
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      dimension d(255),c(255),ptab(2,7),vui(255)
      dimension aif(1977:2004),xmp(1977:last),surtax(1977:last),ccr(3)          
      dimension tab(2,10),tbase(2,10),st(1977:2023)
      dimension tabs(9,1990:2004)                                               
      dimension tabt1(6,2005:last),tabt(2,7)                                    
     &,eicr(2019:last)                                        
      dimension aif92(1991:2012),tabred(2,12),aif13(2013:2017)                  
      dimension tab81(2,12)
      double precision ebllim(2021:2023)
      dimension cin(255),exact(2,6)
      double precision mtseadj
      dimension pmax(1983:last)
      double precision benefits(2),excess(2),taxable(2)
      dimension retlim(2,2009:last)
      double precision minst(1996:last)                                         
      common/uisplitc/uisplit
      logical cmbsep,uisplit,uiopen,keephy,isold,paid21
      logical holdmt,useitems
      integer, save :: basechild(0:1)=-1,baseitems(0:1)=0
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/mtrstep/fdiff,mtr
      double precision, save :: hyup=0d0,hy1up=0d0
      integer sep  
      dimension pcrdmaxa(1994:last)
c Montana Form NOL, single filing thresholds on Form 461.
      data ebllim/262000,270000,289000/
c pcrdmaxa comes from Elderly Homeowner/Renter Credit Schedule
      data pcrdmaxa/28*1000d0,2*1150d0,las*1150d0/
c Form 2 pension cap and federal AGI threshold. 2014 Worksheet IV:
c https://taxsim.nber.org/historical_state_tax_forms/MT/2014/
c Form_2_booklet_2014.pdf#page=49
      data retlim/
     9 3600.d0,30000.d0,3640.d0,30320.d0,3760.d0,31370.d0,
     2 3830.d0,31920.d0,3900.d0,32480.d0,3980.d0,33200.d0,
     5 3980.d0,33190.d0,4070.d0,33910.d0,4110.d0,34260.d0,
     8 4180.d0,34820.d0,4300.d0,35800.d0,4370.d0,36420.d0,
     1 4400.d0,36700.d0,4640d0,38660.d0,5060d0,42140d0,
     4 5333d0,44415d0/
c eicr in 2022 from  from form 2 page 1 line 23b
c eicr in 2024 from str 17jan2024page9                                              
      data eicr/5*.03d0,las*.10d0/
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/
c pmax is "standard exclusion" form 2 Elderly Homeowner/Renter Schedule                       
      data pmax/14*4000.d0,25*6300.d0,12600.d0,2*12600d0/
      data tabred /                                                             
     &      1999.d0, 0.d0  ,  2999.d0,  .006d0, 3999.d0, .016d0,                
     &      4999.d0, .024d0,  5999.d0,  .028d0, 6999.d0, .032d0,                
     &      7999.d0, .035d0,  8999.d0,  .039d0, 9999.d0, .042d0,                
     &     10999.d0, .045d0, 11999.d0,  .048d0,    1.e20, .05d0/                
c Laws of Montana 1981, ch. 584, sec. 6(3). Each band runs through
c its last dollar ($11,000-11,999), so the next starts at $12,000.
      data tab81/2d3,0d0,3d3,.006d0,4d3,.016d0,5d3,.024d0,
     &     6d3,.028d0,7d3,.032d0,8d3,.035d0,9d3,.039d0,
     &     1d4,.042d0,11d3,.045d0,12d3,.048d0,1d20,.05d0/
c MCA 15-30-2340(5). Each band starts at a whole dollar ($37,501).
c Form 2EC has no cents.
      data exact/35000d0,1d0,37501d0,.4d0,40001d0,.3d0,
     &           42501d0,.2d0,45000d0,.1d0,1d20,0d0/
                                                                                
      data tabt/0.d0,1.d0,0.d0,2.d0,0.d0,3.d0,0.d0,4.d0,0.d0,5.d0,              
     & 0.d0,6.d0,1.e20,6.9d0/
c thresholds from form 2 tax liability section page 8 in 2022                                                   
      data tabt1 /                                                              
     5 2300.d0,4100.d0,6200.d0, 8400.d0,10800.d0,13900.d0,                      
c MT DOR 2006-08 Biennial Report, p. 42.
     6 2400.d0,4300.d0,6500.d0, 8800.d0,11300.d0,14500.d0,
     7 2500.d0,4400.d0,6600.d0, 9000.d0,11600.d0,14900.d0,                      
     8 2600.d0,4600.d0,7000.d0, 9500.d0,12200.d0,15600.d0,                      
     9 2600.d0,4500.d0,6900.d0, 9300.d0,12000.d0,15400.d0,                      
     & 2600.d0,4600.d0,6900.d0, 9400.d0,12100.d0,15600.d0,                      
     1 2700.d0,4700.d0,7200.d0, 9700.d0,12500.d0,16000.d0,                      
     2 2700.d0,4800.d0,7300.d0, 9900.d0,12700.d0,16400.d0,                      
     3 2800.d0,4900.d0,7400.d0,10100.d0,13000.d0,16700.d0,                      
     4 2800.d0,5000.d0,7600.d0,10300.d0,13300.d0,17100.d0,                      
     5 2800.d0,5000.d0,7600.d0,10300.d0,13300.d0,17100.d0,                      
     6 2900.d0,5100.d0,7800.d0,10500.d0,13500.d0,17400.d0,                      
     7 2900.d0,5200.d0,7900.d0,10600.d0,13600.d0,17600.d0,                      
     8 3000.d0,5200.d0,8000.d0,10800.d0,13900.d0,17900.d0,                      
     9 3100.d0,5400.d0,8200.d0,11100.d0,14300.d0,18400.d0,                      
     & 3100.d0,5500.d0,8400.d0,11300.d0,14500.d0,18700.d0,                      
     1 3100.d0,5500.d0,8400.d0,11400.d0,14600.d0,18800.d0,
     2 3300.d0,5800.d0,8900.d0,12000.d0,15400.d0,19800.d0,                      
     3 3600d0 ,6300d0 ,9700d0, 13000d0, 16800d0, 21600d0,
     4 3800d0 ,6600d0 ,10200d0,13700d0, 17700d0, 23000d0/
      data aif92/                                                               
     &       1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,          
     &     1.212d0,  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,          
     &     1.395d0,  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0,          
     &     1.668d0,2*1.6955d0, 1.7365d0/                                        
      data tbase /                                                              
     &      1000.0d0,  2.0d0,  2000.0d0,  3.0d0, 4000.0d0,  4.0d0,              
     &      6000.0d0,  5.0d0,  8000.0d0,  6.0d0,10000.0d0,  7.0d0,              
     &     14000.0d0,  8.0d0, 20000.0d0,  9.0d0,35000.0d0, 10.0d0,              
     &         1.e20, 11.0d0/                                                   
      data tabs/                                                                
     &  1600.d0, 3100.d0,6300.d0, 9400.d0,12600.d0,15700.d0,22000.d0,           
     & 31400.d0,55000.d0,                                                       
     &  1600.d0, 3300.d0,6600.d0, 9900.d0,13200.d0,16400.d0,23000.d0,           
     & 32900.d0,57600.d0,                                                       
     &  1700.d0, 3400.d0,6800.d0,10200.d0,13600.d0,17000.d0,23700.d0,           
     & 33900.d0,59400.d0,                                                       
     &  1700.d0, 3500.d0,7000.d0,10500.d0,14000.d0,17500.d0,24400.d0,           
     & 34900.d0,61100.d0,                                                       
     &      1800.0d0,  3600.0d0,  7200.0d0, 10700.0d0, 14300.0d0,               
     &     17900.0d0, 25100.0d0, 35800.0d0, 62700.0d0,                          
     &      1800.0d0,  3700.0d0,  7400.0d0, 11100.0d0, 14800.0d0,               
     &     18400.0d0, 25800.0d0, 36900.0d0, 64600.0d0,                          
     &      1900.0d0,  3800.0d0,  7600.0d0, 11400.0d0, 15200.0d0,               
     &     19000.0d0, 26500.0d0, 37900.0d0, 66400.0d0,                          
     &      1900.0d0,  3900.0d0,  7800.0d0, 11600.0d0, 15500.0d0,               
     &     19400.0d0, 27200.0d0, 38800.0d0, 67900.0d0,                          
     &      2000.0d0,  3900.0d0,  7900.0d0, 11800.0d0, 15800.0d0,               
     &     19700.0d0, 27600.0d0, 39400.0d0, 69000.0d0,                          
     &      2000.0d0,  4000.0d0,  8000.0d0, 12100.0d0, 16100.0d0,               
     &     20100.0d0, 28200.0d0, 40200.0d0, 70400.0d0,                          
     &      2100.0d0,  4200.0d0,  8300.0d0, 12500.0d0, 16700.0d0,               
     &     20800.0d0, 29200.0d0, 41700.0d0, 73000.0d0,                          
     &      2200.0d0,  4300.0d0,  8600.0d0, 12900.0d0, 17200.0d0,               
     &     21500.0d0, 30200.0d0, 43100.0d0, 75400.0d0,                          
     &      2200.0d0,  4400.0d0,  8700.0d0, 13100.0d0, 17400.0d0,               
     &     21800.0d0, 30500.0d0, 43500.0d0, 76200.0d0,                          
     &      2200.0d0,  4400.0d0,  8900.0d0, 13300.0d0, 17800.0d0,               
     &     22200.0d0, 31100.0d0, 44500.0d0, 77800.0d0,                          
     &      2300.0d0,  4600.0d0,  9200.0d0, 13800.0d0, 18400.0d0,               
     &     22900.0d0, 32100.0d0, 45900.0d0, 80300.0d0/                          
c form 2 taxable income section page 1 in 2022
      data xmp/                                                                 
     &         2*650.0d0,  1050.0d0, 1250.0d0,  880.0d0,  940.0d0,
     &           960.0d0,  1000.0d0, 1040.0d0, 1060.0d0, 1100.0d0,              
     &          1140.0d0,  1200.0d0, 1260.0d0, 1320.0d0, 1360.0d0,              
     &          1400.0d0,  1430.0d0, 1480.0d0, 1520.0d0, 1550.0d0,              
     &          1580.0d0,  1610.0d0, 1670.0d0, 1720.0d0, 1740.0d0,              
     &          1780.0d0,  1840.0d0, 1900.0d0, 1980.0d0, 2040.0d0,              
     &          2140.0d0,  2110.0d0, 2130.0d0, 2190.0d0, 2240.0d0,              
     &          2280.0d0,2*2330.0d0, 2380.0d0, 2400.0d0, 2440.0d0,              
     &          2510.0d0,  2560.0d0, 2580.0d0, 2710.d0, 2960d0 ,
     4          3120d0/
c Form 2 single/separate maximum. MCA 15-30-122, then 15-30-2132.
c ACIR, Significant Features of Fiscal Federalism 1995, table 15
c gives $2,690 in 1994 ($1,500 times 443.3/247.6, nearest $10).
c MT DOR 2010-12 Biennial Report p. 58 confirms 2008-12 limits.
      data st/
     &  500d0, 500d0,1000d0,
c 1980-89
     & 1000d0,1640d0,1760d0,1810d0,1880d0,
     & 1950d0,1990d0,2060d0,2140d0,2250d0,
c 1990-99
     & 2360d0,2470d0,2540d0,2620d0,2690d0,
     & 2770d0,2840d0,2910d0,2960d0,3020d0,
c 2000-09
     & 3130d0,3230d0,3260d0,3330d0,3440d0,
     & 3560d0,3710d0,3810d0,4010d0,3950d0,
c 2010-19
     & 3990d0,4110d0,4200d0,4270d0,4370d0,
     & 4370d0,4460d0,4510d0,4580d0,4710d0,
c 2020-23
     & 4790d0,4830d0,5090d0,5540d0/
c minimum standard deduction form 2 page 7 in 2022                                
      data minst/                                                               
     &        2*1260.0d0,  1310.0d0, 1340.0d0, 1390.0d0, 1430.0d0,              
     &          1450.0d0,  1480.0d0, 1530.0d0, 1580.0d0, 1650.0d0,              
     &          1690.0d0,  1780.0d0, 1750.0d0, 1770.0d0, 1820.0d0,              
     &          1860.0d0,  1900.0d0,2*1940.0d0,1980.0d0, 2000.0d0,              
     &          2030.0d0,  2090.0d0,  2130.0d0,2140d0,   2260.d0,                                 
     3          2460d0, 2590d0/
      data ptab/0d0,1d0,35000.d0,.4d0,37500.d0,.3d0,40000.d0,.2d0,               
     &          42500.d0, .1d0, 44999.d0,  0d0,     1.e20,0.d0/                
      data aif/ 4*1.0d0, 1.1d0 , 1.17d0, 1.2d0, 1.25d0, 2*1.3d0,                
     &          1.37d0, 1.43d0, 1.50d0, 15*1.0d0/                               
      data surtax/4*1.1d0, 6*1.0d0  , 2*1.1d0, 1.0d0,1.05d0,1.0d0,              
     &          1.023d0,   1.047d0,30*1.0d0,las*1.d0/                                    
      data ccr/2400.0d0,3600.0d0,4800.0d0/                                      
c indexing covers brackets,exemptions and standard deduction.                   
      rt = 0.                                                                   
      c=cin
c Household income starts from federal AGI (HB 227 of 1983, p. 3).
c Take off the adjustments in it: half of self-employment tax from
c 1990, the two-earner deduction of 1982-86 and, in 2020, the gift
c on Form 1040 line 10b. mttax24 does the same from 2024.
      hyadj=c(17)
      iyr=int(d(101))
c Keep identifiable deductions even if nonprop is ambiguous or
c the other spouse's income is missing.
      keephy=d(2).eq.3d0.or.d(2).eq.6d0
      if(law.ge.1983.and.xnonpr(d).lt.0d0) keephy=.true.
      if(keephy) hyadj=0d0
c Schedule SE line 13 replaces half the tax in 2011 and 2012.
      if(keephy.and.law.ge.1983.and.iyr.ge.1990) then
         hyadj=.5d0*cin(175)
         if(iyr.eq.2011.or.iyr.eq.2012) hyadj=cin(214)
      endif
c Schedule W takes the deduction of 1982 to 1986.
      if(keephy.and.iyr.ge.1982.and.iyr.le.1986) hyadj=c(32)
      if(iyr.eq.2020) hyadj=hyadj+c(235)
c Leave out TAXSIM's $.001 dividend. The marginal pass keeps
c the base run's rounding adjustment for the credit amount.
      hynew=hhmont(d,law)-hyadj
c 2021 Form 2EC, line 7: include the Economic Impact Payment.
c Include it before rounding household income.
      isold=d(9).gt.0.or.max(d(205),d(206)).ge.62
      paid21=isold.and.iyr.eq.2021.and.law.eq.2021.and.c(186).gt.0
      if(paid21) hynew=hynew+c(186)
      if(.not.ispuf) hynew=hynew-.001d0/stflate(d)
      if(fdiff.eq.0d0) hyup=wcent(hynew,d)-hynew
      if(law.ge.1983) hy=hynew+hyup
c The dividend can change both income and deductible federal
c tax. Use the same clean return for both spouses and credits.
      if(law.ge.2015) then
         if(agimill(int(d(101))).gt.0d0) call mtfed(d,c)
      endif
      mst = int(d(2))                                                        
      sep = 1                                                                   
      cmbsep=.false.
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     &  phas92=100000.*aif92(law)/sep                                           
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c AGI                                                                           
      agi = c(2)                                                           

c subtr - Montana subtractions                                                  
      subtr = 0.d0                                                              
c Reductions of Income                                                          
c Form 2 subtractions line 1 also enters the benefits worksheet.
      refund=d(22)
      agi=agi-refund
      subtr=subtr+refund
c Reduction of Income : 40% of capital gains(an installment sale(s) only)       
      if(law.ge.1987.and.law.le.2002) then                                      
         agi = agi-.4*max(.0d0,c(6))                                       
         subtr = subtr + .4*max(.0d0,c(6))                                 
      endif
c Adjustments decreasing income                                                 
c each taxpayer can deduct up to r360 of annuity, pension and so on.            
      if(law.ge.1981.and.law.le.1986) then                                      
         agi=agi-min(360.0d0,d(72))                                          
         subtr = subtr + min(360.0d0,d(72))                                  
      endif
c ARM 42.15.113 and 2023 Form 2 instructions pp. 5, 21.
c One spouse age 65 qualifies a joint return for the full limit.
      excint=0d0
      coladd=0d0
      if(law.ge.1981.and.d(9).gt.0d0) then
         excint=max(0d0,d(14))
c 1981 Form 1040 line 8e, c(4), combines taxable interest and
c dividends. Use the federal exclusion against dividends first.
         if(d(101).eq.1981) excint=min(excint,c(4))
         if(mst.eq.2) then
            excint=min(excint,1600d0)
            if(d(9).eq.1d0) coladd=excint/2d0
         else
            excint=min(excint,800d0)
         endif
      endif
      agi = agi - excint
      subtr = subtr + excint
c Exempt Retirement Income                                                      
c The 1991 legislature changed the taxability of all retirement income          
c Form 2 worksheet, 2021 p. 6. The first retcap of each spouse's
c pension is exempt, less $2 per $1 of federal AGI over retagi.
c Both amounts are indexed separately. retagi is the same for
c every filing status.
c 1987 ch. 657 applies the cap per recipient without phaseout.
      retexc=0d0
      if(law.ge.1987) then
         retcap=3600d0
         retagi=30000d0
         if(law.ge.2009) then
            retcap=retlim(1,law)
            retagi=retlim(2,law)
         endif
c ARM 42.15.118 limits each spouse to their own pension.
c Use the same age split as the separate columns.
         retinc=d(20)+d(72)
         pensp=0d0
         if(mst.eq.2) then
            pensp=.5d0*retinc
            if(d(205).ge.55.and.d(206).lt.55) pensp=0d0
            if(d(205).lt.55.and.d(206).ge.55) pensp=0d0
            if(lone.gt.0) pensp=0d0
         endif
         retexc=min(retcap,retinc-pensp)+min(retcap,pensp)
         if(law.ge.1991)
     &      retexc=max(0d0,retexc-2d0*max(0d0,c(2)-retagi))
      endif
c Form 2 lines 7, 11 and 14 carry signed AGI. Floor taxable income.
      agi = agi - retexc
      subtr = subtr + retexc

c Montana takes out the unemployment benefits that federal income
c includes. Federal law left some out in 1984-86, 2009 and 2020.
      if(law.ge.1984) agi = agi-c(78)
      subtr = subtr + c(78)
c Additions to Income                                                           
c Filing separately returns can't claim the marriage deduction.                 
c So this federal deduction becomes an addition to the Montana AGI              
      if(law.ge.1983.and.law.le.1986.and.sep.eq.2) agi = agi+c(32)         
c Capital Loss for filing separately: federal AGI c(2) already
c includes the IRC 1211(b) separate loss limit (-$1,500 since 1978),
c and MCA 15-30-111(1) starts from federal AGI with no extra state
c capital-loss subtraction.
c  social security benefits are taxed on a different agi base                   
      ssagi=0.                                                                  
      ssb = d(91)                                                            
      if(law.ge.1984.and.ssb.gt.0) then                                         
c Form 2 p. 6, line 3 is total income, before the adjustments that
c line 7 takes off. Transfers aren't in it.
        xl6 = .5*ssb+c(2)+c(17)-c(79)
        xl8 = subtr + c(17) - d(156)                                    
c Form 2 p. 6, line 8 includes the interest subtraction.
c Only 1984 still uses joint taxable benefits in the columns.
c Recompute them if the younger spouse loses interest relief.
        do i=1,2
          xl9 = xl6 - xl8                                                       
          if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                             
              ssexem=25000.                                                     
              xl12 = 9000.                                                      
          else                                                                  
              ssexem = 32000.d0/sep                                             
              xl12 = 12000.d0/sep                                               
          endif                                                                 
          xl11 = max(0d0,xl9 - ssexem)                                                  
          xl13 = max(0.0d0,xl11 - xl12)                                         
          xl14 = min(xl11,xl12)                                                 
          xl15 = .5*xl14                                                        
          xl16 = min(.5*ssb,xl15)                                               
          xl17 = .85*xl13                                                       
          xl18 = xl16+xl17
c The 85% tier began in 1994 (P.L. 103-66, section 13215).
          if(law.le.1993) xl18 = min(.5d0*xl11,.5d0*ssb)
          if(i.eq.1) then
             ssagi=min(xl18,.85d0*ssb)
             if(coladd.eq.0d0.or.law.ge.1985) exit
             xl8=xl8-coladd
          else
             coladd=coladd+(min(xl18,.85d0*ssb)-ssagi)
          endif
        enddo
      endif

      agi = agi - c(79) + ssagi
      subtr = subtr + c(79) - ssagi
c Standard Deduction                                                            
c indexed to inflation, but not in the same way as the brackets                 
c Form 2 pp. 1 and 7. Even a dependent gets a self exemption
c and single deduction limits (2021 instructions, PDF p. 14).
c See also ARM 42.15.402 and 42.15.421, pp. 1596 and 1598.
c https://courts.mt.gov/external/mars/1981/1981%20Issue%20No.%2022.pdf
      filers=max(1d0,d(7))
      txp=filers
c 1983 HB 631 and 1985 HB 34 apply from 1985. Earlier, heads of
c household used the single limit, and joint limits were rounded
c separately (House Taxation, Jan. 23, 1985, exhibit, pp. 21-22).
      if(law.ge.1985.and.(mst.eq.4.or.mst.eq.7)) txp=2d0
      stdcap=st(law)*txp
      if(mst.eq.2.and.law.eq.1981) stdcap=3290d0
      if(mst.eq.2.and.law.eq.1983) stdcap=3610d0
      stpct=.2d0
      if(law.le.1980) stpct=.15d0
      if(law.le.1978) stpct=.1d0
      stded=min(stdcap,stpct*max(0d0,agi))
      if(law.ge.1996) stded = max(minst(law)*txp,stded)
c Itemized Deduction                                                            
c Form 2, Itemized Deductions Schedule, line 5 (2018-23).
c Replace Schedule A line 5e with Montana's own capped taxes.
c Montana has no general sales tax. Use any actual sales tax
c in slot 52 instead of the federal estimate.
      salt=0d0
      if(law.ge.2018.or.d(101).ge.2018d0) then
         xitemp=c(30)-c(215)
c 2020 Form 2 itemized line 11 excludes Form 1040 line 10b.
         if(c(235).gt.0d0) xitemp=max(0d0,xitemp-c(235))
c Option 79 can pair this schedule with an older federal return.
c Before 2018 property was separate. Before 1987 slot 215
c omits d(52) and is zero for federal nonitemizers. Remove
c only amounts included in slot 30.
         if(d(101).lt.2018d0) then
            if(d(101).lt.1987d0) xitemp=c(30)-d(50)-d(52)
            xitemp=xitemp-d(51)-d(54)
         endif
         salt=d(51)+d(52)+d(54)
         if(law.ge.2018) salt=min(salt,10000d0/sep)
         xitemp=xitemp+salt
      else
         xitemp=c(30)-d(50)
      endif
      xitded=max(0d0,xitemp)
c MCA 15-30-2131(1)(b), 2020 Form 2 itemized deductions, line 4.
c Use federal tax after nonrefundable credits (taxaft in law87)
c before EITC, refundable child credits and recovery rebates.
c Option 79 shifts Montana's law year. The federal year is d(101).
c In law79 only the EITC is subtracted from that liability.
      fitaxu=c(154)
      if(d(101).lt.1987) fitaxu=max(0d0,c(1)+c(59))
c 2009 Form 2, Worksheet II, lines 1-2. TAXSIM has no advance
c input, so assume the 2008 advance equals the computed rebate
c (t08crd) and subtract it once from federal tax paid.
      if(law.eq.2008) fitaxu=max(0d0,fitaxu-c(202))
      fitaxc=min(5000d0*filers,fitaxu)
      if(law.le.2004) then
         xitded=xitded+fitaxu
      else
         xitded=xitded+fitaxc
      endif
      if(agi.gt.phas92.and.(law.ge.1991.and.law.le.2017)) then                  
          reduce = max(0d0,min(.8*xitemp,.03*(agi-phas92)))                              
          if(law.eq.2006.or.law.eq.2007) reduce = 2*reduce/3                    
          if(law.eq.2008.or.law.eq.2009) reduce = reduce/3                      
          if(law.eq.2010.and.law.le.2012) reduce = 0.d0                         
          xitded = xitded-reduce 
      endif                                           
c child care expense goes under itemized deduction                              
      ich=0                                                                     
      chexp=0.                                                                  
      if(d(8).gt.0) then                                                     
        ich=int(twn(d(8),1.0d0,3.0d0))                                       
        chexp=min(d(64),ccr(ich))                                            
        chexp=max(0.0d0,chexp-.5*max(0.0d0,agi-18000.))                         
      endif                                                                     
      xitded=xitded+chexp       
      ided = int(d(4))                                                       
      deduc=max(stded,xitded)                                                   
c Tax Calculation                                                               
c blindness and age exemptions apply to all years                               
      exemp=(filers+d(8)+d(9)+d(10))*xmp(law)
      taxinc=max(0.0d0,agi-deduc-exemp)
      if(law.le.2004) then                                                      
        do 999 i = 1,10                                                         
        do 998 j = 1,2                                                          
          tab(j,i) = tbase(j,i)                                                 
998     continue                                                                
999     continue                                                                
      endif                                                                     
      if(law.ge.1990.and.law.le.2004) then                                      
       do 1000 i=1,9                                                            
       tab(1,i)=tabs(i,law)                                                     
1000   continue                                                                 
      else if(law.ge.2005) then                                                 
       do 1001 i=1,6                                                            
       tabt(1,i) = tabt1(i,law)                                                 
1001   continue                                                                 
      endif
      if(law.ge.2022) then 
        tabt(2,7) = 6.75d0
      else
        tabt(2,7) = 6.9d0
      endif                                                                     
      if(law.le.2004) then                                                      
        call look(tab,taxinc,10,n,statax,aif(law),0.0d0,rt,d)                
      else      
        call look(tabt,taxinc,7,n,statax,1.0d0,0.0d0,rt,d) 
        call mtform(law,tabt,taxinc,statax)
      endif  
c Form 2 page 9 line 1. Like splitagi, share the gain equally.
      cgcred=0d0
      if(law.ge.2005) cgcred=.01d0*max(0d0,c(6))
      if(law.ge.2007) cgcred=.02d0*max(0d0,c(6))
      halfcr=cgcred/2d0
      bestnet=max(0d0,statax-cgcred)
      if(mst.eq.2.and.law.le.2023) then                                                         
c for separate returns , filed combined - code due to MRH
         yh = d(85)+d(211)+d(212)                        
         yw = d(86)+d(214)+d(215)
         un=agi-yh-yw        
         agih=yh+un/2d0
         agiw=yw+un/2d0
         if(extnd(30).ge.1d0.and.d(9).eq.1) then 
             agih=agih+c(79)/2d0
             agiw=agiw-c(79)/2d0
         endif         
c In 1984 keep the joint worksheet split from splitagi.
         penshare=.5d0
         if(d(205).ge.55.and.d(206).lt.55) penshare=1d0
         if(d(205).lt.55.and.d(206).ge.55) penshare=0d0
c Keep the age split for benefits even with a known pension owner.
         ssdiff=0d0
         if(law.le.1984) ssdiff=c(79)-ssagi
c The input has one benefit amount for a couple. Use the same owner
c here and in the worksheet for taxable benefits below.
         sshare=ssolder(d)
         if(law.ge.1987) then
c MCA 15-30-2110(2)(c)(ii)(A): on separate returns (the columns) each
c spouse's exclusion is the first retcap of own pension, less $2 for
c every $1 of the federal AGI "shown on the taxpayer's return"; (B)
c (joint FAGI, retexc above) is for the joint return only. Pension
c and federal AGI by column as in splitagi.
            call penalloc(d,d(20)+d(72),55,penh,penw)
c Each spouse has the federal exclusion for 2009 or 2020.
            exh=0d0
            exw=0d0
c When receipts are unassigned, uiowned keeps gross pay.
c Keep the exclusion adjustment for those columns too.
            if(uisplit.and.d(82)-c(78).ge..005d0.and.
     &         (d(101).ge.1990.or.uiopen(d))) then
               uimax=merge(2400d0,10200d0,int(d(101)).eq.2009)
               exh=min(uimax,d(82)-d(180))
               exw=min(uimax,d(180))
            endif
            if(law.ge.1991) then
               call uiowned(d,c,vui)
               call splitagi(c(2),exh,exw,vui,c,fagih,fagiw)
c Form 2 pension worksheet line 1 includes the recipient
c column's federal taxable benefits.
               shift=(sshare-penshare)*c(79)
c The deduction for two earners of federal years 1982-86 is only on
c a joint return.
               pair=0d0
               if(d(101).ge.1982.and.d(101).le.1986) pair=c(32)/2
               fagih=fagih+shift+pair
               fagiw=fagiw-shift+pair
               exh=max(0d0,min(retcap,penh)-2d0*max(0d0,fagih-retagi))
               exw=max(0d0,min(retcap,penw)-2d0*max(0d0,fagiw-retagi))
            else
               exh=min(retcap,penh)
               exw=min(retcap,penw)
            endif
c Form 2 subtractions line 7 follows the recipient of the
c unemployment income. The pension test above uses federal AGI.
            colagi=agi+retexc-exh-exw
            if(uisplit) then
               exh=exh+(d(82)-d(180))
               exw=exw+d(180)
            endif
            exh=exh+penshare*ssdiff
            exw=exw+(1d0-penshare)*ssdiff
            call splitagi(colagi,exh,exw,d,c,agih,agiw)
         else
            exh=penshare*ssdiff
            exw=(1d0-penshare)*ssdiff
            if(law.ge.1984.and.uisplit) then
               exh=exh+d(82)-d(180)
               exw=exw+d(180)
            endif
c Montana took no unemployment pay off before 1984. Leave out only
c what federal income leaves out.
            vui=d
            if(law.lt.1984) call uiowned(d,c,vui)
            call splitagi(agi,exh,exw,vui,c,agih,agiw)
         endif
c splitagi shared the joint exclusion equally, at most $800
c each. Restore the younger spouse's share to that column only.
         ssadd=coladd-excint/2
         if(law.le.1984.and.coladd.gt.0d0) then
c The benefits that the lost exclusion makes taxable stay with the
c spouse whose column has the rest.
            agih=agih+penshare*ssadd
            agiw=agiw+(1d0-penshare)*ssadd
            ssadd=0d0
         endif
         if(coladd.gt.0d0.and.d(205).lt.65) agih=agih+excint/2+ssadd
         if(coladd.gt.0d0.and.d(206).lt.65) agiw=agiw+excint/2+ssadd
c Form 2 subtractions line 22 and additions line 14. Separate
c columns replace the joint Form 461 adjustment with each spouse's
c excess at the single threshold. As in splitagi, split unassigned
c Schedule E income equally, including S corporations.
         if(law.ge.2021) then
            bush=d(17)-d(216)+d(211)+d(212)+c(8)/2
            busw=d(216)+d(214)+d(215)+c(8)/2
            eblh=max(0d0,-bush-ebllim(law))-c(226)/2
            eblw=max(0d0,-busw-ebllim(law))-c(226)/2
            agih=agih+eblh
            agiw=agiw+eblw
         endif
c Federal income of 1982-86 is after the deduction for two earners
c (former IRC 221), which only a joint return has. Give it back.
c Ask the federal year, which option 79 can part from the state's.
         if(d(101).ge.1982.and.d(101).le.1986) then
            agih=agih+c(32)/2
            agiw=agiw+c(32)/2
         endif
         if(law.ge.1985.and.ssb.gt.0d0) then
c Remove joint taxable benefits. splitagi assigned c(79) like
c pension income and shared the state difference equally.
            shared=(ssagi-c(79))/2
            agih=agih-shared-penshare*c(79)
            agiw=agiw-shared-(1d0-penshare)*c(79)
c SB 72 (1985) splits the base equally. Form 2 page 6 uses
c each spouse's benefits and Montana income separately.
            ssh=sshare*ssb
            benefits=(/ssh,ssb-ssh/)
            excess=max(0d0,(/agih,agiw/)+benefits/2-16000d0)
            if(law.le.1993) then
               taxable=min(benefits,excess)/2
            else
               taxable=min(benefits,excess,6000d0)/2
     &                 +.85d0*max(0d0,excess-6000d0)
               taxable=min(taxable,.85d0*benefits)
            endif
            agih=agih+taxable(1)
            agiw=agiw+taxable(2)
         endif
         stdedh=min(st(law),stpct*max(0d0,agih))
         stdedw=min(st(law),stpct*max(0d0,agiw))
         if(law.ge.1996) then
            stdedh=max(minst(law),stdedh)
            stdedw=max(minst(law),stdedw)
         endif
         xitdh=0.                                                                 
         xitdw=0.                                                                 
c        allocate itemized deductions among spouses
c        : allocate fitaxu in proportion to agih and agiw
         pagih = max(0.d0,agih)
         pagiw = max(0.d0,agiw)
         pagic = pagih+pagiw
         zih = 0.d0
         ziw = 0.d0
         if(pagic.gt.0.d0) then
c           each spouse's share of the federal tax paid, before the
c           $5,000 per-spouse limit (not the $10,000 joint cap)
            zih = min(5.d3,fitaxu*pagih/pagic)
            ziw = min(5.d3,fitaxu*pagiw/pagic)
         endif
c        : allocate remaining itemized deductions in optimal way
         vic = max(0.d0,xitded-fitaxc)
         vih = 0.d0
         viw = 0.d0
c drf ???
         if(mrh.eq.1) then
c On two separate returns each column can take at most $5,000
c of line 5. Reserve any excess for the other spouse first.
           reserve=0d0
           if(law.ge.2018) reserve=max(0d0,salt-5000d0)
           call mtalloc(vic-2d0*reserve,pagih,pagiw,vih,viw)
           vih=vih+reserve
           viw=viw+reserve
           xitdh = zih+vih
           xitdw = ziw+viw
         else if(law.ge.2018) then
c The 2018-2023 instructions (line 4a) assign federal tax withheld
c to the spouse who earned the income.
c Keep the equal split for the other deductions.
           xitdh=zih+vic/2d0
           xitdw=ziw+vic/2d0
         else
           xitdh=xitded/2d0
           xitdw=xitdh
         endif
c HB 192 rebates each column separately. A small step must use
c the return's columns, dependents and deduction or a switch can
c move the rebate by dollars. Save each federal trial separately.
c A negative allocation means the joint return won.
         itrial=merge(1,0,ided.eq.-1)
         holdmt=law.eq.2021.and.int(extnd(27)).eq.1.and.
     &      int(extnd(88)).le.0.and.fdiff.ne.0d0.and.
     &      abs(fdiff).le.2d0
         if(fdiff.eq.0d0) basechild(itrial)=-1
c Try every whole dependent allocation under both deductions.
         exempd=d(8)*xmp(law)
         do nh=0,int(d(8))
            if(holdmt.and.nh.ne.basechild(itrial)) cycle
            exemph = xmp(law)
            exempw = xmp(law)
            if(d(9).gt.0.d0) then
               if(d(205).ge.65) exemph = exemph+xmp(law)
               if(d(206).ge.65) exempw = exempw+xmp(law)
            endif
            exempdh=nh*xmp(law)
            exempdw=exempd-exempdh
            exemph = exemph+exempdh
            exempw = exempw+exempdw
c        compute separate taxes assuming standard deduction
            taxyhs = max(0.d0,agih-stdedh-exemph)
            taxyws = max(0.d0,agiw-stdedw-exempw)
            taxhs = 0.d0
            taxws = 0.d0
            if(law.le.2004) then
               call look2(tab,taxyhs,10,n,taxhs,aif(law),0.d0,rths,d)
               call look2(tab,taxyws,10,n,taxws,aif(law),0.d0,rtws,d)
            else
               call look2(tabt,taxyhs,7,n,taxhs,1.d0,0.d0,rths,d)
               call mtform(law,tabt,taxyhs,taxhs)
               call look2(tabt,taxyws,7,n,taxws,1.d0,0.d0,rtws,d)
               call mtform(law,tabt,taxyws,taxws)
            endif
c        compute separate taxes assuming itemized deductions
            taxyhi = max(0.d0,agih-xitdh-exemph)
            taxywi = max(0.d0,agiw-xitdw-exempw)
            taxhi = 0.d0
            taxwi = 0.d0
            if(law.le.2004) then
               call look2(tab,taxyhi,10,n,taxhi,aif(law),0.d0,rthi,d)
               call look2(tab,taxywi,10,n,taxwi,aif(law),0.d0,rtwi,d)
            else
               call look2(tabt,taxyhi,7,n,taxhi,1.d0,0.d0,rthi,d)
               call mtform(law,tabt,taxyhi,taxhi)
               call look2(tabt,taxywi,7,n,taxwi,1.d0,0.d0,rtwi,d)
               call mtform(law,tabt,taxywi,taxwi)
               if(law.eq.2021) then
c               call look(tab21,taxyhi,7,n,taxhi,1.d0,0.d0,rt,d)
c               call look(tab21,taxywi,7,n,taxwi,1.d0,0.d0,rt,d)
               endif
            endif
c Form 2 lines 18-20 cap the credit in each column. Compare
c deductions and filing elections after applying those caps.
            sepnet=max(0d0,taxhs-halfcr)+max(0d0,taxws-halfcr)
            altNet=max(0d0,taxhi-halfcr)+max(0d0,taxwi-halfcr)
            items = 0
            taxh = taxhs
            taxw = taxws
            useitems=altNet.lt.sepnet
            if(holdmt) useitems=baseitems(itrial).eq.1
            if(useitems) then
               sepnet=altNet
               items = 1
               taxh = taxhi
               taxw = taxwi
            endif
c On a tie prefer the more even split to preserve the largest
c combined rebate under the per-column cap.
            if(cmbsep.and.abs(sepnet-bestnet).lt.1d-9) then
               if(max(taxh,taxw).ge.max(besth,bestw)) cycle
            else if(.not.holdmt.and.sepnet.ge.bestnet) then
               cycle
            endif
            if(fdiff.eq.0d0) then
               basechild(itrial)=nh
               baseitems(itrial)=items
            endif
            bestnet=sepnet
            rt=max(merge(rthi,rths,items.eq.1),
     &          merge(rtwi,rtws,items.eq.1))
c Report both columns after their own subtractions.
            agi=agih+agiw
            stded = stdedh+stdedw
            xitded = xitdh+xitdw
            if(items.eq.1) then
               deduc = xitded
               taxinc = taxyhi+taxywi
            else
               deduc = stded
               taxinc = taxyhs+taxyws
            endif
            statax = taxh+taxw
            besth=taxh
            bestw=taxw
            cmbsep=.true.
         enddo
         if(cmbsep) then
            taxh=besth
            taxw=bestw
         endif
      endif

      statax=statax*surtax(law)                                             
      taxbc=statax

c Credits                                                                       
c Elderly Homeowner/Renter Credit                                               
c Form 2/2EC uses tax billed on the homestead or rent equivalent.
      if(law.eq.1981) then                                                      
          ptax=max(d51,.15*d(160))
      else                                                                      
          ptax=d51+.15*d(160)
      endif                                                                     
      pcred=0.                                                                  
      hy1 = 0.                                                                  
      if(isold) then
        if(law.ge.1981.and.law.lt.1983) then                                    
c Laws of Montana 1981, ch. 584, secs. 1(5), 6(3) and 6(4).
           hyold=d(11)+d(12)+d(14)+d(19)+d(20)+d(23)
     &         +d(41)+d(82)
     &         +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &         +max(0d0,d(211))+max(0d0,d(212))
     &         +max(0d0,d(214))+max(0d0,d(215))
     &         +max(0d0,d(213))+max(0d0,d(79))+max(0d0,d(21))
     &         +max(0d0,d(68)+d(70))
           hy81=hynew+hyup
           if(sep.eq.2) hy81=hyold
c Option 88 picks the band by whole dollars, as from 1983.
           hyform=hy81
           if(int(extnd(88)).gt.0.and.sep.ne.2) then
              hyform=wdollar(hynew,d)
           endif
           prc1=tablki(tab81,12,hyform,d)
           pcred=min(max(ptax-hy81*prc1,0d0),150d0)
        elseif(law.ge.1983) then                                                
c Form 2EC uses whole dollars at the eligibility and 40% steps.
c Keep cents for the reduction and the sloping part of the table.
           hyform=hynew
           if(law.ge.1998.or.int(extnd(88)).gt.0) then
              if(iyr.ge.1990) hyform=hyform+mtseadj(d,cin,iyr)
              hyform=wdollar(hyform,d)
           endif
c Half of retirement benefits, if more, comes off from 1989 (HB 280
c of 1989) through 1996. HB 591 of 1997 made it a flat $6,300.
           disregard=pmax(law)
           if(law.ge.1989.and.law.le.1996) disregard=max(disregard,
     &        .5d0*(d(20)+d(72)+d(91)))
           hy1=max(0d0,hy-disregard)
c prc1 -- Household Income Reduction Table
           if(int(extnd(88)).gt.0) then
              bandinc=hyform-disregard
c Half the benefits can include half a cent. Round the net income
c once for the band, before the credit's adjustment to cents.
              if(disregard.gt.pmax(law)) then
                 bandinc=hynew-disregard
                 if(iyr.ge.1990) bandinc=bandinc+mtseadj(d,cin,iyr)
                 bandinc=wdollar(bandinc,d)
              endif
              prc1=tablki(tab81,12,bandinc,d)
c The marginal pass adds what the base run rounded here, too.
              if(fdiff.eq.0d0) hy1up=wcent(hy1,d)-hy1
              hy1=hy1+hy1up
           else
              prc1=tablki(tabred,12,hy1,d)
           endif
           hynet = prc1*hy1
           if(law.le.1994) then                                                   
              pcred = min(400.d0,max(0.d0,ptax - hynet))                          
           else            
              pcred = min(pcrdmaxa(law),max(0.d0,ptax - hynet))
c if hy>=35000,a person doesn't qualify for elderly/renter credit in 1998       
              if(law.eq.1998.and.hyform.ge.35000d0) pcred=0d0
c prc2 -- Credit Multiplier Table 1999+                                        
              prc2=1d0
              if(int(extnd(88)).gt.0) then
                 prc2=tablki(exact,6,hyform,d)
              else if(hyform.ge.45000d0) then
                 prc2=0d0
              else if(hyform.ge.35000d0) then
                 prc2=tablk2(ptab,7,max(35000d0,hy),d)
              endif
c if hy>=45000,a person doesn't qualify for elderly/renter credit in 1999+      
             if(law.ge.1999) pcred = prc2*pcred
           endif                                                                  
        endif                                                                   
      endif                                                                     
c investment credit recapture                                                   
      if(law.le.1982)crinv=.2*d(33)                                          
      if(law.ge.1983)crinv=.05*d(33)                                         
c energy credit                                                                 
      ecred=d(38)                                                            
c 2005+ - Capital Gains Credit non-refundable                                   
      if(cmbsep) cgcred=min(taxh,halfcr)+min(taxw,halfcr)
c total non refundable credits                                                  
      crdnon=crinv+ecred+cgcred
      credit=crdnon
c Total tax after credits                        
      statax=max(0.0d0,statax-credit)
c 2007 Homeowner Income Tax credit for Property Taxes (refundable)              
c 2007 special session HB 9 requires tax on a primary residence.
      howcrd = 0.                                                               
      if(law.eq.2007.and.d51.gt.0) howcrd = 140.
c 2019+ Montana EITC 3% of the federal EIC (refundable)                         
      earncr = 0.d0                                                             
      if(law.ge.2019) earncr = eicr(law)*c(59)                             
c total credit                 
      credit = credit + pcred + howcrd + earncr
c changed for new accounting of property tax credit                             
c property tax credit is refundable                                             
      statax = statax - pcred - howcrd - earncr
c https://mtrevenue.gov/montana-department-of-revenue-to-start-issuing-individual-income-tax-rebates-in-july/
      rebate=0d0
      if(law.ge.2021) then
c 2023 HB 192 sec. 2: the lesser of the 2021 Form 2 line 20 tax
c (tax after nonrefundable credits, before the line 23b EITC) and
c $1,250 for a married taxpayer filing a separate return. Spouses
c filing separately on the same form are separate taxpayers: use
c each column's tax as filed (taxh, taxw: standard or itemized as
c chosen above).
         if(cmbsep) then
c Half of each credit belongs to each spouse, like the gains in
c splitagi. Each line 20 stops at zero. Neither spouse can use the
c other's excess credit, even when the rebate hits the cap.
            share=halfcr+(crinv+ecred)/2d0
            afterh=max(0d0,taxh-share)
            afterw=max(0d0,taxw-share)
            if(rebatef(1d0,law,2021,2023).gt.0d0) then
               statax=afterh+afterw-pcred-howcrd-earncr
               rebate=min(1250d0,afterh)+min(1250d0,afterw)
            endif
         else
c Form 2 line 20 cannot go below zero (HB 816 sec. 4).
            rebate=min(1250d0*d(7),max(0d0,taxbc-crdnon))
            rebate=rebatef(rebate,law,2021,2023)
         endif
         statax=statax-rebate
      endif
      if(int(extnd(30)).eq.127) write(*,mt27)
      return                                                                    
      end                                                                       

      subroutine mtalloc(x,yh,ys,xh,xs)
c     allocate x between xh and xs so as to reduce the larger of yh and ys
c     taken from mrh_taxsimA.f
      implicit double precision (A-H,O-Z)
      xh = 0.d0
      xs = 0.d0
      if(x.le.0.d0) return
      ydiff = abs(yh-ys)
      if(ydiff.le.0.d0) then
         xh = 0.5d0*x
         xs = 0.5d0*x
         return
      endif
      if(ydiff.ge.x) then
         if(yh.gt.ys) then
            xh = x
         else
            xs = x
         endif
      else
c        ydiff < x
         if(yh.gt.ys) then
            xh = ydiff
         else
            xs = ydiff
         endif
         xx = x - ydiff
         xh = xh+0.5d0*xx
         xs = xs+0.5d0*xx
      endif
      return
      end
c Repeat this pass with the original dividends and SALT choice.
c As in tcalc2, suppress a second removal by federal worksheets.
      subroutine mtfed(raw,c)
      implicit double precision(a-h,o-z)
      dimension raw(255),c(255),fd(255),saved(255)
      common/newshr/fed(255)
      common/cficachg/foasdi,femtx
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      fd=raw
      fd(12)=raw(12)-eicdiv()
      if(raw(176).eq.raw(12)) fd(176)=fd(12)
      saved=fed
      soasdi=foasdi
      semtx=femtx
      ispuf=.true.
      iyear=int(raw(101))
      call nlaw_salt(fd,iyear,c(208))
c With real dividends the federal gift worksheet still takes
c off a mill. Restore any lost deduction before computing tax.
      if(iyear.ge.2018.and.iyear.le.2025.and.fd(12).ne.0d0) then
         call stategifts(raw,cash,asset)
         base=max(0d0,fed(2))
         if(iyear.eq.2020) base=base+fed(235)
         if(iyear.eq.2020.or.iyear.eq.2021) then
            call giftelect(base,cash,asset)
         else
            call giftlimit(base,cash,asset,pc1,pc2)
         endif
         extra=cash+asset-fed(23)
         if(extra.gt.0d0) then
c Carry the difference as an uncapped Schedule A deduction.
            fd(66)=raw(66)+extra
            call nlaw_salt(fd,iyear,c(208))
         endif
      endif
      ispuf=.false.
      c=fed
      fed=saved
      foasdi=soasdi
      femtx=semtx
      end

c Option 88: Form 2 multiplies taxable income above the top
c threshold by the rate and subtracts whole dollars, such as $596 in
c 2020. In 2015-23 that is the exact amount to the nearest dollar.
c The lower bands' exact amounts are whole dollars already.
      subroutine mtform(law,tab,taxinc,tax)
      implicit double precision(a-h,o-z)
      logical overcent
      dimension tab(2,7)
      common /psubr/ dummy(13),extnd(0:100)
      if(int(extnd(88)).le.0.or.law.lt.2015) return
      if(.not.overcent(taxinc,tab(1,6))) return
      sub=sum(tab(1,1:6)*(tab(2,2:7)-tab(2,1:6)))/100d0
c 2022's exact amount is $602.50, and the form prints $603.
      tax=taxinc*tab(2,7)/100d0-anint(sub+1d-6)
      end

      subroutine mttax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)

      if(law.le.2023) then
        call mttax77(d,c,statax,law)
      elseif(law.ge.2024) then
        call mttax24(d,c,statax,law)
      endif
      return
      end

      subroutine mttax24(d,c,statax,law)
      parameter(last=2025)
      implicit double precision(a-h,o-z)
      logical in,isold,isexe,agevars,depvars,ispuf
      double precision line5,line6,line7,line9
      dimension d(255),c(255)
      dimension tab(3,2,3,2024:last),cgthres(3,2024:last)
      dimension hirt(2,12),exact(2,6)
      double precision mtseadj,hhline(13),profits(6)
      dimension xmp(2024:last)
      double precision, save :: hyup24=0d0
      common/mtrstep/fdiff,mtr
      common/data51/d51
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/mt27/wks5,wks8
      namelist/mtcg/
     & line1,gaina,gainb,ordinc,brk1,cg3,cgtax3,cg4,cgtax4,cgtax
      data xmp/5500,5660/
c 2025: Form 2 instructions rate tables, single top $21,100 less $253
      data tab/
     4 20500d0,4.7d0,0d0,  1d20,5.9d0,246d0,
     j 41000d0,4.7d0,0d0,  1d20,5.9d0,492d0,
     h 30750d0,4.7d0,0d0,  1d20,5.9d0,369d0,
     5 21100d0,4.7d0,0d0,  1d20,5.9d0,253d0,
     j 42200d0,4.7d0,0d0,  1d20,5.9d0,506d0,
     h 31700d0,4.7d0,0d0,  1d20,5.9d0,380d0/
       data cgthres/
     4  20500d0,41000d0,30750d0,
     5  21100d0,42200d0,31700d0/
c Household Income Reduction Table (Form 2 instructions)
       data hirt/
     &  2000d0,   0d0,  3000d0,.006d0, 4000d0,.016d0,
     &  5000d0,.024d0,  6000d0,.028d0, 7000d0,.032d0,
     &  8000d0,.035d0,  9000d0,.039d0, 10000d0,.042d0,
     & 11000d0,.045d0, 12000d0,.048d0,  1.d20,.050d0/
        
c MCA 15-30-2340(5). Each band starts at a whole dollar ($37,501).
c Form 2EC has no cents.
      data exact/35000d0,1d0,37501d0,.4d0,40001d0,.3d0,
     &           42501d0,.2d0,45000d0,.1d0,1d20,0d0/

      agi=cleanfagi(d,c)
      
 
c Form 2 Worksheet A (2024), Worksheet B (2025). An itemizing
c separate filer has no allowable federal standard deduction.
      stded=c(177)
c Use the Form 1040 worksheet for Montana's year. Keep the
c federal amount for projections past the last Montana form.
      if(int(extnd(79)).ne.0.and.
     &   int(d(101))+int(extnd(79)).le.last) then
         isep=merge(2,1,d(2).eq.3d0.or.d(2).eq.6d0)
         stded=stdmo(d,c,law,isep)
      endif
      if(c(26).gt.0d0.and.(d(2).eq.3d0.or.d(2).eq.6d0))
     &   stded=0d0
c Subtract only property included on Schedule A. A sales tax
c election leaves no addition.
      wks5=c(215)
      if(d(101).ge.2018d0) wks5=wks5-d(51)-d(54)
      wks5=max(0d0,min(d(50),wks5))
      if(c(208).gt.0d0) wks5=0d0
      wks8=max(0d0,c(24)-stded)
      sitadd=min(wks5,wks8)
      xitded=c(24)
      deduc=max(stded,xitded)
c From 2025 line 2 reports the deduction actually claimed.
c Worksheet B limits the addition separately on Schedule I.
      if(law.ge.2025.and.c(26).gt.0d0) deduc=xitded

c Exemptions
      exemp=d(9)*xmp(law)
c Form 2 Schedule I, Part I, line 10 (2024) or 8 (2025).
      refund=d(22)
      taxinc=max(0d0,agi-deduc-exemp-c(221)+sitadd-refund)
      mst=im1(d(7))
      if(int(d(2)).eq.4) mst=3
      if(int(d(2)).eq.4.and.mstsurv(4).eq.5) mst=2
        
c Form 2 uses the smaller of Schedule D lines 15 and 16.
      gaina=d(70)+min(0d0,d(68))
      gainb=min(taxinc,max(0d0,gaina))
      ordinc=taxinc-gainb
c Use cents for the bracket, but keep the tax continuous within
c it for the federal and state deduction iteration.
      cents=wcent(ordinc,d)
      call tminus(tab(1,1,mst,law),2,cents,taxord,rt)
      taxord=taxord+rt*(ordinc-cents)
      cgtax=0d0
      if(gaina.gt.0d0) then
         line1=taxinc
         brk1=cgthres(mst,law)
         cg3=min(gainb,max(0d0,brk1-cents))
         cg4=gainb-cg3
         cgtax3=cg3*.03d0
         cgtax4=cg4*.041d0
         cgtax=cgtax3+cgtax4
         if(int(extnd(30)).eq.127) write(*,mtcg)
      endif
      taxbc=taxord+cgtax
      if(taxbc.gt.0d0) taxbc=rndup(taxbc)
c Show half cents up without rounding the inputs to the schedule.
      agi=wcent(agi,d)
      taxinc=wcent(taxinc,d)
c Property/Rent Credit (Schedule 2EC)
c In projected years statax already converted income and rent
c to 2025 dollars, like the limits and d51.
c As before 2024, take off the adjustments that federal AGI is after
c (MCA 15-30-2337(9)). The schedule has no line for them.
      iyr=int(d(101))
      hyadj=c(17)
c A separate return doesn't show the other spouse's income, which
c counts too. Still take off the known Schedule SE deduction.
      if(xnonpr(d).lt.0d0.or.d(2).eq.3d0.or.d(2).eq.6d0) then
         hyadj=0d0
         if(iyr.ge.1982.and.iyr.le.1986) hyadj=c(32)
         if(iyr.ge.1990) hyadj=.5d0*c(175)
         if(iyr.eq.2011.or.iyr.eq.2012) hyadj=c(214)
      endif
      if(iyr.eq.2020) hyadj=hyadj+c(235)
      hy=hhmont(d,law)-hyadj
      rent=d(160)
      isold=d(205).ge.62.or.d(206).ge.62.or.d(9).gt.0
c Leave out TAXSIM's $.001 dividend.
      hyc=hy
      if(.not.ispuf) hyc=hy-.001d0/stflate(d)
c The marginal pass adds to it what the base run rounded.
      if(fdiff.eq.0d0) hyup24=wcent(hyc,d)-hyc
c Schedule 2EC adds whole-dollar lines. As in hhmont, exclude
c losses before combining spouses, gains and Schedule E income.
c Use gross Social Security. Take the SE adjustment off business
c income before rounding since it has no separate line.
      call cprofits(d,profits)
      scale=stflate(d)
      hhline(1)=max(0d0,d(11)-min(0d0,d(85))-min(0d0,d(86)))
      hhline(2)=d(12)
      if(.not.ispuf) hhline(2)=hhline(2)-.001d0/scale
      hhline(2)=max(0d0,hhline(2))
      hhline(3:8)=max(0d0,d([14,19,20,23,41,82]))
      hhline(9)=d(91)
      hhline(10)=max(0d0,d(21))
      hhline(11)=max(0d0,d(68))+max(0d0,d(70))
      hhline(12)=max(0d0,d(79))+max(0d0,d(213))
      hhline(13)=sum(max(0d0,profits))/scale-hyadj
      if(iyr.ge.1990) hhline(13)=hhline(13)+mtseadj(d,c,iyr)
c In projections add nominal dollars before scaling back once.
      hylimit=sum([(anint(rndup(hhline(k)*scale)),k=1,13)])/scale
c Keep the income reduction table in cents unless option 88 is set.
      hyform=wcent(hyc,d)
      if(int(extnd(88)).gt.0) hyform=hylimit
      pcred=0d0
      if(isold.and.hylimit.lt.45000d0) then
         hirate=tablk(hirt,12,hyform-12600d0,d)
         hinet=hirate*max(0d0,hyc+hyup24-12600d0)
c The federal standard deduction trial clears d(51).
         ptax=d51+.15*rent
         precrd=max(0d0,min(ptax-hinet,1150d0))
         cm=tablk(exact,6,max(35000d0,hylimit),d)
         if(hylimit.lt.35000d0) cm=1d0
         pcred=precrd*cm
      endif

c EIC
      earncr=.1*c(59)

      credit=pcred+earncr
      if(taxbc.gt.0) then
         rebate=rebatef(1250d0*d(7),law,2021,2023)
      else
         rebate=0
      endif
      statax=taxbc-credit-rebate
      if(d(100).eq.5128627) then
      if(int(extnd(30)).eq.127) write(8,mt27)
      endif
      return
      end
