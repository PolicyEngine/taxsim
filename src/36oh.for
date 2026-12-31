      subroutine ohtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),statec(255),dd(255)
      common /psubr/ dummy(13),extnd(0:100)
c IT 1040 medical care worksheet (1999 onward). Both the tax
c and joint filing credit use Ohio income after this deduction.
      statec=c
c The retirement and business deductions and the joint credit
c use only income left in federal AGI. Keep Schedule SE intact.
      dd=d
      i49=int(extnd(49))
      if(any(i49.eq.[17,20,72,211,212,214,215])) dd(i49)=0d0
      if(i49.eq.17.or.i49.eq.216) dd(216)=0d0
      if(i49.eq.11) dd(85:86)=0d0
      if(law.ge.1999.and.maxval(d(47:49)).gt.0d0) then
         fagi=max(0d0,cleanfagi(d,c))
         premium=max(0d0,d(47))
         care=max(0d0,d(48)+d(49))
         if(int(extnd(88)).eq.1) then
            fagi=anint(fagi)
            premium=anint(premium)
            care=anint(care)
         endif
c ORC 5747.01(A)(11), now (A)(10). Eligibility is unreported.
c Assume either spouse's wages imply an employer subsidy and
c age 65 implies Medicare. Only then do net premiums share the
c 7.5% floor with other costs. Otherwise deduct them in full.
         if(max(dd(85),dd(86)).gt.0d0.or.d(9).gt.0d0) then
            care=care+premium
            premium=0d0
         endif
         flooramt=.075d0*fagi
         if(int(extnd(88)).eq.1) flooramt=anint(flooramt)
         statec(2)=c(2)-premium-max(0d0,care-flooramt)
      endif
      if(law.le.2020) then
         call ohtax77(dd,statec,statax,law,c(2))
      else
         call ohtax21(dd,statec,statax,law)
      endif
      return
      end

      subroutine ohtax77(d,c,statax,law,fedagi)
c rates from 
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in,eligible,omitted
      common /psubr/ dummy(13),extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/z,p,txrate,h                                                 
      common/mrhc/mrh
      dimension d(255),c(255),tab(2,8),tab77(2,6)                       
      dimension tab83(8,8),sentab(2,6),tab93(2,9),tab96(2,9),tab97(2,9)         
     &,tab98(2,9),tab99(2,9),tab00(2,9),tab01(2,9),tab05(2,9),tab06(2,9)        
     &,tab07(2,9),tab08(2,9),tab11(2,9),tab13(2,9),tab16(2,9)                   
     &,rt13(9),rt14(9),rt15(9),bus15(2,6),crtab(2,3),crt83(2,6)                                       
     &,crt84(2,4),pc13(2013:last),ph13(2013:last),eicr(2013:last)                          
     &,aif(2008:2012),xmp(1977:last),exmp(2014:last,2)                          
     &,tab17(3,8),tab18(3,8),tab19(3,6),tab20(3,6),tab21(3,5),tab22(3,5)
      dimension tab23(3,4),tab24(3,3,2024:2025)
      data crtab/ 10000.,.2,20000.,.12,1.e20,.05/
      data crt83/ 10000.,.2,20000.,.16,25000.,.12,50000.,.1,
     &            75000.,.07,1.e20,.06/
      data crt84/ 25000.,.2,50000.,.15,75000.,.1,1.e20,.05/
c eicr from line 13 instructions                                                
      data eicr/.05d0,5*.1d0,6*.3d0,las*.3d0/                                            
c business income deduction 
      data pc13/.5d0,2*.75d0, 9*1.d0,las*1.d0/                                                  
c Largest deduction: 50% of the first $250,000 in 2013, 75% in
c 2014-15 (IT 1040 instructions 2013 p. 25, 2014 p. 26), then 100%.
      data ph13/125000d0,2*187500d0,9*250000d0,las*250000d0/                                          
c "personal and dependent exemptions" it1040 instructions
      data exmp/                                                                
     1    2*2200.0d0, 2250.0d0,2300.d0,2*2350.0d0,5*2400.d0,
     2    las*2400,                    
     4    2*1950.0d0, 2000.0d0,2050.d0,2*2100.0d0,5*2150.d0,
     2    las*2150/                    
c xmp line 4 Ohio IT 1040                                                       
      data xmp /                                                                
     & 19* 650.0d0, 750.d0, 850.0d0, 950.0d0, 1050.0d0,  1100.0d0,              
     &    1150.0d0,1200.d0,1250.0d0,1300.0d0, 1350.0d0,  1400.0d0,              
     &    1450.0d0,1500.d0,1550.0d0,1600.0d0, 1650.0d0,4*1700.0d0,              
     &    1750.0d0,1800.d0,2*1850.0d0,5*1900.d0,las*1900.d0/                                
      data aif /2*1.0d0,1.010d0,1.0d0,1.02d0/                                   
      data bus15/5200.0d0, .495d0, 10400.0d0, .990d0, 15650.0d0,1.98d0,         
     &          20900.0d0,2.476d0, 41700.0d0,2.969d0,     1.e20,3.0d0/          
      data tab77 /                                                              
     &     5000.0d0, .5d0,  10000.0d0,  1.0d0, 15000.0d0,  2.0d0,               
     &    20000.0d0,2.50d0, 40000.0d0,  3.0d0,     1.e20,  3.5d0/               
c                       1982,    1983, 1984,  1985,  1986,  1987,  1988         
      data tab83/                                                               
     & 5000.0d0, .625d0, .9165d0, .95d0, .903d0, .855d0, .751d0, .743d0,        
     &10000.0d0,1.25d0 ,1.833d0 ,1.9d0 ,1.805d0,1.71d0 ,1.502d0,1.486d0,        
     &15000.0d0,2.5d0  ,3.666d0 ,3.8d0 ,3.61d0 ,3.42d0 ,3.004d0,2.972d0,        
     &20000.0d0,3.125d0,4.5825d0,4.75d0,4.513d0,4.275d0,3.755d0,3.715d0,        
     &40000.0d0,3.75d0 ,5.499d0 ,5.7d0 ,5.415d0,5.13d0 ,4.506d0,4.457d0,        
     &80000.0d0,4.375d0,6.4155d0,6.65d0,6.318d0,5.985d0,5.257d0,5.201d0,        
     &100000.0d0, 5.0d0,7.332d0 ,7.6d0 ,7.22d0 ,6.84d0 ,6.008d0,5.943d0,        
     &1.e20,    6.25d0 ,9.165d0 ,9.5d0 ,9.025d0,8.55d0 ,6.9d0  ,6.9d0/          
      data tab/                                                                 
     &  5000.0d0,  0.0d0,  10000.0d0, 0.0d0,  15000.0d0, 0.0d0,                 
     &  20000.0d0, 0.0d0,  40000.0d0, 0.0d0,  80000.0d0, 0.0d0,                 
     & 100000.0d0, 0.0d0,  1.e20, 0.0d0/                                        
      data tab93/                                                               
     &     5000.0d0, .0d0  ,  10000.0d0,  .0d0  , 15000.0d0,  .0d0,             
     &    20000.0d0, .0d0  ,  40000.0d0,  .0d0  , 80000.0d0,  .0d0,             
     &   100000.0d0, .0d0  , 200000.0d0,  .0d0  ,     1.e20, 7.5d0/             
      data tab96/                                                               
     &     5000.0d0, .693d0,  10000.0d0, 1.387d0, 15000.0d0, 2.775d0,           
     &    20000.0d0,3.469d0,  40000.0d0, 4.162d0, 80000.0d0, 4.857d0,           
     &   100000.0d0,5.55d0 , 200000.0d0, 6.444d0,     1.e20, 7.004d0/           
      data tab97/                                                               
     &     5000.0d0, .713d0,  10000.0d0, 1.426d0, 15000.0d0, 2.853d0,           
     &    20000.0d0,3.566d0,  40000.0d0, 4.279d0, 80000.0d0, 4.993d0,           
     &   100000.0d0,5.706d0, 200000.0d0, 6.624d0,     1.e20, 7.201d0/           
      data tab98/                                                               
     &     5000.0d0, .673d0,  10000.0d0, 1.347d0, 15000.0d0, 2.694d0,           
     &    20000.0d0,3.368d0,  40000.0d0, 4.040d0, 80000.0d0, 4.715d0,           
     &   100000.0d0,5.388d0, 200000.0d0, 6.255d0,     1.e20, 6.799d0/           
      data tab99/                                                               
     &     5000.0d0, .716d0,  10000.0d0, 1.432d0, 15000.0d0, 2.864d0,           
     &    20000.0d0,3.58d0 ,  40000.0d0, 4.295d0, 80000.0d0, 5.012d0,           
     &   100000.0d0,5.727d0, 200000.0d0, 6.65d0 ,     1.e20, 7.228d0/           
      data tab00/                                                               
     &     5000.0d0, .691d0,  10000.0d0, 1.383d0, 15000.0d0, 2.766d0,           
     &    20000.0d0,3.458d0,  40000.0d0, 4.148d0, 80000.0d0, 4.841d0,           
     &   100000.0d0,5.531d0, 200000.0d0, 6.422d0,     1.e20, 6.980d0/           
      data tab01/                                                               
     &     5000.0d0, .743d0,  10000.0d0, 1.486d0, 15000.0d0, 2.972d0,           
     &    20000.0d0,3.715d0,  40000.0d0, 4.457d0, 80000.0d0, 5.201d0,           
     &   100000.0d0,5.943d0, 200000.0d0, 6.9d0  ,     1.e20, 7.50d0/            
      data tab05/                                                               
     &     5000.0d0, .712d0,  10000.0d0, 1.424d0, 15000.0d0, 2.847d0,           
     &    20000.0d0,3.559d0,  40000.0d0, 4.270d0, 80000.0d0, 4.983d0,           
     &   100000.0d0,5.693d0, 200000.0d0, 6.610d0,     1.e20, 7.185d0/           
      data tab06/                                                               
     &     5000.0d0, .681d0,  10000.0d0, 1.361d0, 15000.0d0, 2.722d0,           
     &    20000.0d0,3.403d0,  40000.0d0, 4.083d0, 80000.0d0, 4.764d0,           
     &   100000.0d0,5.444d0, 200000.0d0, 6.32d0 ,     1.e20, 6.870d0/           
      data tab07/                                                               
     &     5000.0d0, .649d0,  10000.0d0, 1.299d0, 15000.0d0, 2.598d0,           
     &    20000.0d0,3.247d0,  40000.0d0, 3.895d0, 80000.0d0, 4.546d0,           
     &   100000.0d0,5.194d0, 200000.0d0, 6.031d0,     1.e20, 6.555d0/           
      data tab08/                                                               
     &     5000.0d0, .618d0,  10000.0d0, 1.236d0, 15000.0d0, 2.473d0,           
     &    20000.0d0,3.091d0,  40000.0d0, 3.708d0, 80000.0d0, 4.327d0,           
     &   100000.0d0,4.945d0, 200000.0d0, 5.741d0,     1.e20, 6.24d0/            
      data tab11/                                                               
     &     5100.0d0, .587d0,  10200.0d0,  1.174d0, 15350.0d0, 2.348d0,          
     &    20450.0d0,2.935d0,  40850.0d0,  3.521d0, 81650.0d0, 4.109d0,          
     &   102100.0d0,4.695d0, 204200.0d0,  5.451d0,     1.e20, 5.925d0/          
      data tab13/                                                               
     &     5200.0d0, .0d0,  10400.0d0,  .0d0, 15650.0d0, .0d0,                  
     &    20900.0d0, .0d0,  41700.0d0,  .0d0, 83350.0d0, .0d0,                  
     &   104250.0d0, .0d0, 208500.0d0,  .0d0,     1.e20, .0d0/                  
      data tab16/                                                               
     &     5200.0d0, .0d0,  10500.0d0,  .0d0, 15800.0d0, .0d0,                  
     &    21100.0d0, .0d0,  42100.0d0,  .0d0, 84200.0d0, .0d0,                  
     &   105300.0d0, .0d0, 210600.0d0,  .0d0,     1.e20, .0d0/                  
                                                                                
      data rt13/ .537d0, 1.074d0, 2.148d0,2.686d0, 3.222d0, 3.760d0,            
     &          4.296d0, 4.988d0, 5.421d0/                                      
      data rt14/ .528d0, 1.057d0, 2.113d0,2.642d0, 3.169d0, 3.698d0,            
     &          4.226d0, 4.906d0, 5.333d0/                                      
      data rt15/ .495d0,  .990d0, 1.98d0,2.476d0, 2.969d0, 3.465d0,             
     &          3.960d0, 4.597d0, 4.997d0/                                      
      data tab17/                                                               
     1   10650.d0,    0.d0,     0.d0,  16000.d0, 1.980d0,   79.08d0, 
     7   21350.d0, 2.476d0, 185.01d0,  42650.d0, 2.969d0,  317.48d0, 
     &   85300.d0, 3.465d0, 949.88d0, 106650.d0, 3.960d0, 2427.70d0,              
     &  213350.d0, 4.597d0,3273.16d0,     1.e20, 4.997d0, 8178.16d0/                                 
      data tab18/                                                               
     1    10850.d0,    0.d0,     0.d0,  16300.d0, 1.980d0,   80.56d0, 
     8    21750.d0, 2.476d0, 188.47d0,  43450.d0, 2.969d0,  323.41d0,
     &    86900.d0, 3.465d0, 967.68d0, 108700.d0, 3.960d0, 2473.22d0,              
     &   217400.d0, 4.597d0,3336.50d0,     1.e20, 4.997d0, 8333.44d0/                                 
      data tab19/                                                               
     1    21750.d0,    0.d0,     0.d0,  43450.d0, 2.850d0,  310.47d0,
     9    86900.d0, 3.326d0, 928.92d0, 108700.d0, 3.802d0, 2374.07d0,
     &   217400.d0, 4.413d0,3202.91d0,     1.e20, 4.797d0, 7999.84d0/               
      data tab20/                                                               
     2   22150.d0,    0.d0,     0.d0,  44250.d0, 2.850d0,  316.18d0,
     &   88450.d0, 3.326d0, 946.03d0, 110650.d0, 3.802d0, 2416.12d0,
     &  221300.d0, 4.413d0,3260.16d0,     1.e20, 4.797d0, 8143.14d0/               
      data tab21/                                                               
     2    25000.d0,    0.d0,      0.d0,  44250.d0, 2.765d0,  346.16d0,
     1    88450.d0, 3.226d0,  878.42d0, 110650.d0, 3.668d0, 2304.31d0,  
     &       1.e20, 3.990d0, 3123.05d0/                                  
       data tab22/
     2  26050.d0,     0.d0,      0.d0, 46100.d0, 2.765d0,  360.69d0,
     2  92150.d0,  3.226d0,  915.07d0,115300.d0, 3.688d0, 2400.64d0,
     &     1.d20,  3.990d0, 3254.41d0/

      data tab23/
     2  26050.d0,    0.d0,       0.d0,  100000.d0, 2.750d0,  355.68d0, 
     2 115300.d0, 3.688d0,  1293.68d0,      1.d20, 3.750d0, 1365.17d0/

      data tab24/
     4  26050,0d0,0d0,  1d5,2.75d0,355.68d0,  1d20, 3.500d0, 1105.68d0,
     5  26050,0d0,0d0,  1d5,2.75d0,374.37d0,  1d20, 3.125d0,  730.68d0/
   
c Retirement income Credit
      data sentab/500.0d0, 0.0d0, 1500.0d0, 25.0d0, 3000.0d0,                   
     & 50.0d0, 5000.0d0, 80.0d0, 8000.0d0, 130.0d0, 1.e20, 200.0d0/             

c Only replace a marker that federal AGI would have included.
      iyr=int(d(101))
      omitted=int(extnd(49)).eq.12.and.iyr.ge.1987.and.
     &        iyr.ne.2001.and.iyr.ne.2002
      rt=0.
      mst = int(d(2))                                                        
      sep = 1      
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi = c(2)                                                           
c state y tx refunds and disability are always subtracted from agi              
      agi = agi - d(22)-c(82)
      if(law.le.1982.and.d(9).gt.0) then                                     
        agi=agi-min(d(20)+d(72),4000.0d0)                                 
      endif                  
      if(law.ge.1980) agi = agi-xjobs(d,law)                                 
      if(law.ge.1984) agi = agi-c(79)
c From 2019 exemption and credit limits use Ohio income
c before the business income deduction (IT 1040 instructions, page 5).
      baseagi=agi
      busded = 0d0
      businc = 0.                                                               
      statb = 0.                                                                
      if(law.ge.2013) then                                                      
c Form IT SBD (2013-14) and Schedule IT BUS net losses against
c income and leave out nonbusiness income (nonprop). The net stops
c at federal AGI. c(2) here is already less medical costs.
         businc=d(17)+c(8)+d(211)+d(212)+d(214)+d(215)
         businc=max(0d0,min(businc,fedagi))
         busded = max(0d0,pc13(law)*businc)             
         busded = min(busded,ph13(law)/sep)
         agi = max(0d0,agi - busded)
         if(law.lt.2019) baseagi=agi
         businc = max(0.0d0,businc-busded)              
      endif             
c  Exemptions; no deductions                                                    
      if(law.le.1995) then                                                      
       exemp = xmp(law)*(d(7)+d(8))                                       
      else if(law.eq.1996) then                                                 
       exemp = xmp(law)*d(7) + 850.*d(8)                                  
      else if(law.eq.1997) then                                                 
       exemp = xmp(law)*d(7) + 1050.*d(8)                                 
      else if(law.eq.1998) then                                                 
       exemp = xmp(law)*d(7) + 1050.*d(8)                                 
      else                                                                      
       exema = xmp(law)                                                         
       if(law.ge.2014) then                                                     
         clean=baseagi-agimill(int(d(101)))/stflate(d)
         if(bandtop(baseagi,clean,40000d0,1d0,d).lt.40000d0) then
            exema=exmp(law,1)
         else if(bandtop(baseagi,clean,80000d0,1d0,d)
     &           .lt.80000d0) then
            exema=exmp(law,2)
         endif
       endif
       if(law.ge.2025.and.agi.ge.750000) exema=0d0
       exemp = exema*(d(7) + d(8))                                        
      endif                       
      if(d(105).gt.0.d0) exemp = 0.d0                                        
c Until 2014 the balance stays in the ordinary tax base. From 2015
c Schedule IT BUS taxes it, up to IT 1040 line 5.
      if(law.le.2014) then
         businc=0d0
      else
         businc=min(businc,max(0d0,agi-exemp))
         if(law.eq.2015) then
            call look(bus15,businc,6,n,statb,1d0,0d0,rt,d)
         else
            statb=.03d0*businc
         endif
      endif
c Taxable Income                                                                
      taxinc = max(0.0d0,agi - businc - exemp)                                  
c Low Income Tax Credit 2005-2016 : taxpayers                                   
c whose Ohio taxable income is less than or equal  $10000 owe no tax
c The 2013-2016 forms test income before business income comes off.
      cents=wcent(agi-exemp-agimill(int(d(101)))/stflate(d),d)
      if(in(law,2005,2016).and.cents.le.10000d0) then
         statax=0d0
         return    
      endif         
      cents=wcent(taxinc-agimill(int(d(101)))/stflate(d),d)
      credit = 0.                                                               
c Credits from Schedule B                                                       
      regcr=0.                                                                  
c energy credit                                                                 
      ecred=0.                                                                  
      if(law.le.1985)ecred=min(1000.0d0,d(38))                               
c child care credit  
      chcr=0.                                                                   
      if(law.ge.1989.and.law.le.1992.and.agi.lt.30000.) then                    
        chcr = min(c(176)*.25,360.0d0)                                     
      else if(law.ge.1993.and.law.le.1996.and.agi.lt.40000) then                
        if(agi.lt.20000.) then                                                  
          chcr=c(176)*.35                                                  
        else                                                                    
          chcr=c(176)*.25                                                  
        endif                                                                   
      else if(law.ge.1997.and.baseagi.lt.40000) then
        if(baseagi.lt.20000) then
          chcr = c(176)                                                    
        else                                                                    
          chcr = c(176)*.25                                                
        endif                                                                   
      endif                                                                     
c retirement income credit & senior citizen' credit                             
      snrcr=0.                                                                  
      retcr=0.                                                                  
c Ohio introduced the income limit for both credits in 2015.
      eligible=law.lt.2015.or.baseagi-exemp.lt.100000d0
      if(d(9).gt.0d0.and.eligible) then
        if(law.le.1982) snrcr=25d0
        if(law.ge.1983) snrcr=50d0
      endif                                                    
      if(law.ge.1983.and.eligible) then
          peninc=d(20)+d(72)                            
          retcr=tablki(sentab,6,peninc-.01d0,d)
          if(law.ge.1990) retcr=min(200.0d0,retcr)
      endif                  
      regcr=ecred+chcr+snrcr+retcr
      credit = regcr
      stath=regcr                                                            
c exemption credit - nonrefundable                                              
      excred = 0.                                                               
      if((law.ge.1983.and.law.le.2012).or.                                      
     &   (law.ge.2013.and.baseagi-exemp.lt.30000.0d0))
     &    excred = 20.*(d(7) + d(8))                                      
      credit = credit+excred
      if(law.ge.1982.and.law.le.1995) then                                      
        do 20 i=1,8                                                             
          if(law.eq.1982)tab(2,i)=tab83(2,i)                                    
          if(law.eq.1983)tab(2,i)=tab83(3,i)                                    
          if(law.eq.1984)tab(2,i)=tab83(4,i)                                    
          if(law.eq.1985)tab(2,i)=tab83(5,i)                                    
          if(law.eq.1986)tab(2,i)=tab83(6,i)                                    
          if(law.eq.1987)tab(2,i)=tab83(7,i)                                    
          if(law.ge.1988.and.law.le.1992)tab(2,i)=tab83(8,i)                    
          if(law.ge.1993.and.law.le.1995)tab93(2,i)=tab83(8,i)                  
20      continue                                                                
      endif                                                                     
      dedy=0.                                                                   
      dedtx=0.                                                                  
      y=taxinc                                                                  
      if(law.le.1981) then                                                      
c years before 1982                                                             
        call look(tab77,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)                 
        if(omitted.and.statax.gt.0d0) statax=rndup(statax)
        taxbc=statax
        statax = max(0.0d0,statax-regcr)
        call ohjoin(d,c,statax,law,busded)
c 1982                                                                          
      else if(law.eq.1982) then                                                 
        call look(tab,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                   
        if(omitted.and.statax.gt.0d0) statax=rndup(statax)
        taxbc=statax
        statax = max(0.0d0,statax-regcr)                                        
        call ohjoin(d,c,statax,law,busded)
c          two extra deduction yield different results; must calculate          
c           both ways                                                           
      else if(law.ge.1983.and.law.le.1988) then
c 1983 - 1988                                                                   
c   method 1                                                                    
        dedy=350*(d(7)+d(8))                                              
        y=max(0.0d0,y-dedy)                                                     
        call look(tab,y,8,n,stax1,1.0d00,0.0d0,rt,d)  
        if(omitted.and.stax1.gt.0d0) stax1=rndup(stax1)
        taxbc=stax1
        if(law.eq.1983)stax1 = stax1-regcr                                      
        if(law.ne.1983)stax1 = max(0.0d0,stax1-regcr)                           
c         this is calculated after credits are subtracted                       
        call ohjoin(d,c,stax1,law,busded)
        gcred1=gcred
c         method 2                                                              
        dedtx=20.*(d(7)+d(8))                                             
        call look(tab,taxinc,8,n,stax2,1.0d00,0.0d0,rt2,d)
        if(omitted.and.stax2.gt.0d0) stax2=rndup(stax2)
        gross2=stax2
        if(law.eq.1983)stax2 = stax2-regcr-dedtx                                
        if(law.ne.1983)stax2 = max(0.0d0,stax2-regcr-dedtx)                     
        call ohjoin(d,c,stax2,law,busded)
c ohjoin overwrites gcred. Keep the winning gross tax and rate
c with its joint credit for the final credit calculation.
        statax=stax1
        if(stax2.lt.stax1) then
           statax=stax2
           taxbc=gross2
           rt=rt2
        else
           gcred=gcred1
        endif
      else                                                                      
        if(law.ge.1989.and.law.le.1992) then                                    
          call look(tab,taxinc,8,n,statax,1.d0,0.d0,rt,d)                    
        else if(law.ge.1993.and.law.le.1995) then                               
          call look(tab93,taxinc,9,n,statax,1.d0,0.0d0,rt,d)                 
        else if(law.eq.1996) then                                               
          call look(tab96,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.1997) then                                               
          call look(tab97,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.1998) then                                               
          call look(tab98,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.1999) then                                               
          call look(tab99,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.2000) then                                               
          call look(tab00,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.ge.2001.and.law.le.2004) then                               
          call look(tab01,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.2005) then                                               
          call look(tab05,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.2006) then                                               
          call look(tab06,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.2007) then                                               
          call look(tab07,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.ge.2008.and.law.le.2010) then                               
          call look(tab08,taxinc,9,n,statax,aif(law),0.d0,rt,d)              
        else if(law.ge.2011.and.law.le.2012) then                               
          call look(tab11,taxinc,9,n,statax,aif(law),0.d0,rt,d)              
        else if(law.ge.2013.and.law.le.2015) then                               
          do 2013 i=1,9                                                         
            if(law.eq.2013) tab13(2,i) = rt13(i)                                
            if(law.eq.2014) tab13(2,i) = rt14(i)                                
            if(law.eq.2015) tab13(2,i) = rt15(i)                                
2013      continue                                                              
          call look(tab13,taxinc,9,n,statax,1.d0,0.d0,rt,d)
        else if(law.eq.2016) then                                               
          do 2016 i=1,9                                                         
            if(law.eq.2016) tab16(2,i) = rt15(i)                                
2016      continue                                                              
          call look(tab16,taxinc,9,n,statax,1.d0,0.d0,rt,d)                  
        else if(law.eq.2017) then                                               
          call tplus(tab17,taxinc,8,n,statax,1.d0,0.d0,rt,d)                  
          if(cents.le.tab17(1,1)) statax=0d0
        else if(law.eq.2018) then                                               
          call tplus(tab18,taxinc,8,n,statax,1.d0,0.d0,rt,d)                  
          if(cents.le.tab18(1,1)) statax=0d0
        else if(law.eq.2019) then                                               
          call tplus(tab19,taxinc,6,n,statax,1.d0,0.d0,rt,d)                  
          if(cents.le.tab19(1,1)) statax=0d0
        else if(law.eq.2020) then                                               
          call tplus(tab20,taxinc,6,n,statax,1.d0,0.d0,rt,d)                  
          if(cents.le.tab20(1,1)) statax=0d0
        else if(law.eq.2021) then                                               
          call tplus(tab21,taxinc,5,n,statax,1.d0,0.d0,rt,d)                  
          if(cents.le.tab21(1,1)) statax=0d0
        else if(law.eq.2022) then
          call tplus(tab22,taxinc,5,n,statax,1.d0,0.d0,rt,d)
          if(cents.le.tab22(1,1)) statax=0d0
        else if(law.eq.2023) then 
          if(cents.le.tab23(1,1)) then
             statax=0d0
          else
             call tminus(tab23,4,taxinc,statax,rt)
          endif
        elseif(law.ge.2024) then
c tminus excludes band tops. Keep the unrounded tax base.
          if(cents.le.wcent(tab24(1,1,law),d)) then
             statax=0d0
          else if(cents.eq.wcent(tab24(1,2,law),d)) then
             rt=tab24(2,2,law)/100d0
             statax=taxinc*rt-tab24(3,2,law)
          else
             call tminus(tab24(1,1,law),3,taxinc,statax,rt)
          endif
        endif
        statax = statax + statb
        if(omitted.and.statax.gt.0d0) statax=rndup(statax)
        taxbc=statax           
c nonrefundable joint filing credit
        statax = max(0.0d0,statax - regcr)
        statax = max(0.0d0,statax - excred)
c Starting 2013 nonrefundable EITC             
        earncr = 0.                                                             
        if(in(law,2013,2018)) then 
           earncr = eicr(law)*c(59)
           earncr=min(earncr,statax)
c RC 5747.71: half the tax if income less exemptions "exceeds
c twenty thousand dollars". The form rounds to whole dollars.
           testinc=taxinc+businc
           clean=testinc-agimill(int(d(101)))
           if(bandtop(testinc,clean,20000d0,1d0,d).ge.20000d0) then
              earncr=min(earncr,.5*statax)
           endif
        elseif(law.ge.2019) then 
           earncr = eicr(law)*c(59)
           earncr=min(earncr,statax)
        else
           earncr=0
        endif     
        credit = credit+ earncr 
c OH Joint credit                                                               
c it is important to subtract 'earncr' after 'ohjoin' calculations              
c (based on TaxACT test in 2015)              
        if(mst.eq.2) call ohjoin(d,c,statax,law,busded)
        statax = max(0.0d0,statax - earncr)
      endif                                                                     
      credit=taxbc-statax
      return                                                                    
      end                                                                       
      subroutine ohtax21(d,c,statax,law) 
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/z,p,txrate,h                                                 
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/oh36/exema,exemp,businc,busded,mrh,
     &sncr,retcr,dedy,dedtx,y,regcr,earncr1,earncr,statax
     &,x10,x11,x12,x13,x14,x15,statb,x3,x4,x5,x6,x7
      dimension d(255),c(255)
      dimension bus15(2,6),sentab(2,6)                          
      dimension tab21(3,5),tab22(3,5),tab23(3,4),tab24(3,3,2024:2025)

      dimension xmp(2,5,2021:last)
c The 80000 row repeats so that the default holds 1900 above it.
c The 750000 limit starts in 2025, RC 5747.025(A).
      data xmp/
     1 40000,2400, 80000,2150, 80000,1900,   1d20,1900, 1d20,1900,
     2 40000,2400, 80000,2150, 80000,1900,   1d20,1900, 1d20,1900,
     3 40000,2400, 80000,2150, 80000,1900,   1d20,1900, 1d20,1900,
     4 40000,2400, 80000,2150, 80000,1900,   1d20,1900, 1d20,1900,
     5 40000,2400, 80000,2150, 80000,1900, 750000,1900, 1d20,   0/

c eicr from line 13 instructions                                                
c business income deduction 

c xmp line 4 Ohio IT 1040                                                       
      data bus15/5200.0d0, .495d0, 10400.0d0, .990d0, 15650.0d0,1.98d0,         
     &          20900.0d0,2.476d0, 41700.0d0,2.969d0,     1.e20,3.0d0/          

      data tab21/                                                               
     2    25000.d0,    0.d0,      0.d0,  44250.d0, 2.765d0,  346.16d0,
     1    88450.d0, 3.226d0,  878.42d0, 110650.d0, 3.688d0, 2304.31d0,  
     &       1.e20, 3.990d0, 3123.05d0/                                  

       data tab22/
     2  26050.d0,     0.d0,      0.d0, 46100.d0, 2.765d0,  360.69d0,
     2  92150.d0,  3.226d0,  915.07d0,115300.d0, 3.688d0, 2400.64d0,
     &     1.d20,  3.990d0, 3254.41d0/

      data tab23/
     2  26050.d0,    0.d0,       0.d0,  100000.d0, 2.750d0,  355.68d0, 
     2 115300.d0, 3.688d0,  1293.68d0,      1.d20, 3.750d0, 1365.17d0/

      data tab24/
     4  26050,0d0,0d0,  1d5,2.75d0,355.68d0,  1d20, 3.500d0, 1105.68d0,
     5  26050,0d0,0d0,  1d5,2.75d0,374.37d0,  1d20, 3.125d0,  730.68d0/
   
c Retirement income Credit
      data sentab/500.0d0, 0.0d0, 1500.0d0, 25.0d0, 3000.0d0,                   
     & 50.0d0, 5000.0d0, 80.0d0, 8000.0d0, 130.0d0, 1.e20, 200.0d0/             

      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1      
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi = c(2)                                                           
c state y tx refunds and disability are always subtracted from agi              
      agi = agi-d(22)-c(82)-xjobs(d,law)-c(79)
c  Exemptions; no deductions 
c The form rounds to the nearest dollar. The first two limits are
c inclusive; in 2025 the last is "less than" $750,000.
      band=bandtop(agi,agi-agimill(int(d(101)))/stflate(d),1d20,1d0,d)
      if(int(extnd(88)).gt.0.and.agi.gt.80001d0)
     &   band=band+.5001d0/stflate(d)
      exema=tablki(xmp(1,1,law),5,band,d)
      exemp = exema*(d(7) + d(8))                                        
      if(d(105).gt.0.d0) exemp = 0.d0                                        

c For tax year 2015, the business income deduction at 75%, continuing           
c For IT-BUS 2025
c      x10=d(12)+d(14)+d(17)+c(6)+c(8)+d(21)
      x10=d(17)+c(8)+d(211)+d(212)+d(214)+d(215)
      x11=max(0d0,min(x10,agi))
      x12=250000/sep
      x13=min(x11,x12)
      x14=x11-x13

c Taxable Income (IT-1040 2025)
      x3=c(2)-x13
      x3=agi-x13
      x5=x3-exemp
c IT BUS line 15 (2021: line 13) taxable business income is the lesser
c of line 14 (line 12) and IT 1040 line 5, taxed at 3% on line 16
      x15=max(0d0,min(x14,x5))
      statb=.03d0*x15
      x6=x15
      taxinc=x5-x6
      cents=wcent(taxinc-agimill(int(d(101)))/stflate(d),d)

c Credits
      credit = 0.                                                               
c Credits from Schedule B                                                       
      regcr=0.                                                                  
c energy credit                                                                 
      ecred=0.                                                                  

c child care credit  
      if(agi.lt.20000) then                                                   
          chcr = c(176)                                                    
      elseif(agi.lt.40000) then                                
          chcr = c(176)*.25                                                
      else
          chcr=0
      endif                                                                     

c retirement income credit & senior citizen' credit                             
      snrcr=0.                                                                  
      retcr=0.                                                                  
      if(d(9).gt.0d0.and.(agi-exemp).lt.100000d0) then
         snrcr=50d0
      endif                                                    
      if(agi-exemp.lt.100000.d0) then
         peninc=d(20)+d(72)                            
         retcr=tablki(sentab,6,peninc-.01d0,d)
         retcr=min(200.0d0,retcr)
      endif                  
      regcr=ecred+chcr+snrcr+retcr
      credit = regcr
      stath=regcr                                                            

c exemption credit - nonrefundable                                              
      excred = 0.                                                               
      if(agi-exemp.lt.30000.0d0) excred = 20.*(d(7) + d(8))                                      
      credit = credit+excred
      dedy=0.                                                                   
      dedtx=0.
      if(law.eq.2021) then                                               
         call tplus(tab21,taxinc,5,n,statax,1.d0,0.d0,rt,d)
         if(cents.le.tab21(1,1)) statax=0d0
      else if(law.eq.2022) then
         call tplus(tab22,taxinc,5,n,statax,1.d0,0.d0,rt,d)
         if(cents.le.tab22(1,1)) statax=0d0
      else if(law.eq.2023) then 
         if(cents.le.tab23(1,1)) then
            statax=0d0
         else
            call tminus(tab23,4,taxinc,statax,rt)
         endif
      elseif(law.ge.2024) then
c tminus excludes band tops. Keep the unrounded tax base.
         if(cents.le.wcent(tab24(1,1,law),d)) then
            statax=0d0
         else if(cents.eq.wcent(tab24(1,2,law),d)) then
            rt=tab24(2,2,law)/100d0
            statax=taxinc*rt-tab24(3,2,law)
         else
            call tminus(tab24(1,1,law),3,taxinc,statax,rt)
         endif
      endif
      statax = statax + statb
c Removing the dividend marker exposes exact half-cent ties.
      if(int(extnd(49)).eq.12.and.statax.gt.0d0) statax=rndup(statax)
      taxbc=statax
         
c nonrefundable joint filing credit
      statax = max(0.0d0,statax - regcr)
      statax = max(0.0d0,statax - excred)

c Starting 2013 nonrefundable EITC             
      earncr1 = .3d0*c(59)                           
      earncr=min(earncr1,statax)
      credit = credit+ earncr 
      if(int(extnd(30)).eq.136) write(*,oh36)
c OH Joint credit                                                               
c it is important to subtract 'earncr' after 'ohjoin' calculations              
c (based on TaxACT test in 2015)              
      if(mst.eq.2) call ohjoin(d,c,statax,law,x13)
      statax = max(0.0d0,statax - earncr)
      credit=taxbc-statax
      return                                                                    
      end                                                                       
      subroutine ohjoin(d,c,statax,law,busded)
      implicit double precision (A-H,O-Z)                                       
      double precision jcred                                                    
      dimension d(255),c(255)
      dimension crtab(2,3),crt83(2,6),crt84(2,4)
      common/mrhc/mrh          
      common/xcom/x(55)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data crtab/ 10000.,.2,20000.,.12,1.e20,.05/                               
      data crt83/ 10000.,.2,20000.,.16,25000.,.12,50000.,.1,                    
     &            75000.,.07,1.e20,.06/                                         
      data crt84/ 25000.,.2,50000.,.15,75000.,.1,1.e20,.05/

      namelist/join36/agih,agiw,agiex,exemp,gcred,jcred,frac,statax
c in order to receive two-earner joint deduction, each spouse                   
c must have earned income of at least $500.
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens)
c UI shares come from the CSV, outside the state input array.
      pui=merge(0d0,x(35),int(extnd(49)).eq.82)
      sui=merge(0d0,x(36),int(extnd(49)).eq.82)
      agih=d(85)+pent+d(211)+d(212)+pui+d(17)-d(216)
      agiw=d(86)+pens+d(214)+d(215)+sui+d(216)
c Deducted business income does not qualify. Allocate the
c return's deduction in proportion to positive business income.
      if(law.ge.2013) then
         bush=d(17)-d(216)+d(211)+d(212)
         busw=d(216)+d(214)+d(215)
         buspos=max(0d0,bush)+max(0d0,busw)+max(0d0,c(8))
         if(buspos.gt.0d0) then
            agih=agih-busded*max(0d0,bush)/buspos
            agiw=agiw-busded*max(0d0,busw)/buspos
         endif
      endif
      agiex=c(2)-exemp-c(79)
      if(law.ge.2013.and.law.le.2018) agiex=agi-exemp
      gcred=0d0  

c Joint Filing Credit
      jcred=0d0
      if(law.ge.2013.and.law.le.2020) then
         agih=wcent(agih,d)
         agiw=wcent(agiw,d)
      endif
      if(agih.ge.500d0.and.agiw.ge.500d0) then
         if(law.lt.1983) then
            jcred=max(0.0d0,tablki(crtab,3,taxinc,d)*statax)                           
         elseif(law.eq.1983) then
            jcred=max(0.0d0,tablki(crt83,6,taxinc,d)*statax)                           
         else
c The first three bands include their tops. From 2025 the
c credit requires income strictly below $750,000.
            cents=wcent(agiex-agimill(int(d(101)))/stflate(d),d)
            do i=1,3
               if(cents.le.wcent(crt84(1,i),d)) exit
            enddo
            frac=crt84(2,i)
            if(law.ge.2025.and.cents.ge.wcent(750000d0,d))
     &         frac=0d0
            jcred=max(0.0d0,frac*statax)
         endif 
      endif 
      if(law.ge.1989) then 
         jcred=min(jcred,650.d0)         
      endif 
      gcred=gcred+jcred     
      statax=max(0.0d0,statax-jcred) 
      if(int(extnd(30)).eq.136) write(*,join36)
      return                                                                    
      end                                                                       
