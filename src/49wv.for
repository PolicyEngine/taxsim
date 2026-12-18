      subroutine wvtax77(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp* pbase,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in,ssqual
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
c      dimension altmin(1977:1998)                                              
      dimension tab77(2,24),tab83h(2,24),tab83(2,24)                            
      dimension tab84(2,17),tab84h(2,18)                                        
      dimension tab87(2,5),tab23(2,5,2023:2024),tab25(2,5,2025:last)                                                      
      dimension xmp(1977:last),surtax(1983:1985),sspctlo(2020:last)              
     &,sspcthi(2020:last),pbase(2008:last),pdep(2008:last)                                         
      dimension fcp1(2007:last)                                                 
      dimension fcp2(2007:last)                                                 
      dimension fcp3(2007:last)                                                 
      dimension fcp4(2007:last)                                                 
      dimension fcp5(2007:last)                                                 
      dimension fcp6(2007:last)                                                 
      dimension fcp7(2007:last)                                                 
      dimension fcp8(2007:last)                                                 
c Social Security Benefits (IT140 line32 in 2022)
      data sspctlo/ .35d0,.65d0,3*1.d0,las* 1d0/
      data sspcthi/ .00d0,.00d0,3*0.d0,las*.65d0/
c Homestead Excess Property Tax Credit 1 person
c "determine if your income falls" in instructions
      data pbase /                                                              
     &    15600.d0, 2*16245.d0, 16335.d0,33510.d0,34470.d0,35010.d0,            
     &    35310.d0,  35640.d0,  36180.d0,36420.d0,37470.d0,38280.d0,            
     &    38649.d0,  40770.d0,  43740d0,46102d0,46950/                                                             
c Homestead Excess Property Tax Credit each additional person                                                 
      data pdep /                                                               
     &    5400.d0, 2*5610.d0, 5730.d0,11880.d0,12060.d0,12180.d0,               
     &    12480.d0,  12420.d0, 12540.d0,12960.d0,13260.d0,13440.d0,             
     &    13620.d0,  14160.d0, 15420d0, 16253d0,16500/                                                           
c family tax credit tables (start of phaseout) from form it140
      data fcp1/10210.0d0,10400.0d0,2*10830.0d0,10890.0d0,11170.0d0,            
     &          11490.0d0,11670.0d0,  11770.0d0,11880.0d0,12060.0d0,            
     &          12140.0d0,12490.0d0,  12760.0d0, 12880.d0,13590.d0,
     3          14580d0, 15060d0,15650 /
      data fcp2/13690.0d0,14000.0d0,2*14570.0d0,14710.0d0,15130.0d0,            
     &          15510.0d0,15730.0d0,  15930.0d0,16020.0d0,16240.0d0,            
     &          16460.0d0,16910.0d0,17240d0,17420d0,18310d0,19720d0,
     4          20440d0, 21150/ 
      data fcp3/17170.0d0,17600.0d0,2*18310.0d0,18530.0d0,19090.0d0,            
     &          19530.0d0,19790.0d0,  20090.0d0,20160.0d0,20420.0d0,            
     &          20780.0d0,21330.0d0,  21720.0d0,21960.0d0,23030.d0,
     3          24860d0,25820d0,26650/                      
      data fcp4/20650.0d0,21200.0d0,2*22050.0d0,22350.0d0,23050.0d0,            
     &          23550.0d0,23850.0d0,  24250.0d0,24300.0d0,24600.0d0,            
     &          25100.0d0,25750.0d0,  26200.0d0,26500.0d0,27750.d0,
     3          30000d0,31200d0,32150/                      
      data fcp5/24130.0d0,24800.0d0,2*25790.0d0,28170.0d0,27010.0d0,            
     &          27570.0d0,27910.0d0,  28410.0d0,28440.0d0,28780.0d0,            
     &          29420.0d0,36580.0d0,  30680.0d0,31040.0d0,32470.d0,
     3          35140d0,36580d0,37650/   
      data fcp6/27610.0d0,28400.0d0,2*29530.0d0,29990.0d0,30970.0d0,            
     &          31590.0d0,31970.0d0,  32570.0d0,32580.0d0,32960.0d0,            
     &          33740.0d0,34590.0d0,  35160.0d0,35580.0d0,37190.d0,
     3          40280d0,41960d0,43150/                      
      data fcp7/31090.0d0,32000.0d0,2*33270.0d0,33810.0d0,34930.0d0,            
     &          35610.0d0,36030.0d0,2*36730.0d0,37140.0d0,38060.0d0,            
     &          39010.0d0,39640.0d0,            40120.0d0,41910.d0,
     3          45420d0,47340d0,48650/                                
      data fcp8/34570.0d0,35600.0d0,2*37010.0d0,37630.0d0,38890.0d0,            
     &          39630.0d0,40090.0d0,2*40890.0d0,41320.0d0,42380.0d0,            
     &          43430.0d0,44120.0d0,            44660.0d0,46630.d0,
     3          50560d0,52720d0,54150/                                
      data tab77/                                                               
     &      2000.0d0,  2.10d0,   4000.0d0,  2.3d0,  6000.0d0,  2.8d0,           
     2      8000.0d0,  3.20d0,  10000.0d0,  3.5d0, 12000.0d0,  4.0d0,           
     3     14000.0d0,  4.60d0,  16000.0d0,  4.9d0, 18000.0d0,  5.3d0,           
     4     20000.0d0,  5.40d0,  22000.0d0,  6.0d0, 26000.0d0,  6.1d0,           
     5     32000.0d0,  6.50d0,  38000.0d0,  6.8d0, 44000.0d0,  7.2d0,           
     6     50000.0d0,  7.50d0,  60000.0d0,  7.9d0, 70000.0d0,  8.2d0,           
     7     80000.0d0,  8.60d0,  90000.0d0,  8.8d0,100000.0d0,  9.1d0,           
     8    150000.0d0,  9.30d0, 200000.0d0,  9.5d0,     1.e20,  9.6d0 /          
      data tab83/                                                               
     &      2000.0d0,  2.10d0 ,  4000.0d0,  2.3d0  ,  6000.0d0, 2.80d0,         
     &      8000.0d0,  3.20d0 , 10000.0d0,  3.5d0  , 12000.0d0, 4.00d0,         
     &     14000.0d0,  5.12d0 , 16000.0d0,  5.65d0 , 18000.0d0, 6.42d0,         
     &     20000.0d0,  6.90d0 , 22000.0d0,  7.65d0 , 26000.0d0, 8.42d0,         
     &     32000.0d0,  9.50d0 , 38000.0d0, 10.40d0 , 44000.0d0,11.25d0,         
     &     50000.0d0, 11.55d0 , 60000.0d0, 11.65d0 , 70000.0d0,11.80d0,         
     &     80000.0d0, 11.90d0 , 90000.0d0, 11.95d0 ,100000.0d0,12.02d0,         
     &    150000.0d0, 12.025d0,200000.0d0, 12.125d0,     1.e20,12.15d0/         
      data tab83h/                                                              
     7      2000.0d0, 2.10d0 ,   4000.0d0,  2.30d0 ,  6000.0d0, 2.80d0,         
     &      8000.0d0, 3.20d0 ,  10000.0d0,  3.50d0 , 12000.0d0, 3.85d0,         
     &     14000.0d0, 4.67d0 ,  16000.0d0,  5.20d0 , 18000.0d0, 5.90d0,         
     &     20000.0d0, 6.30d0 ,  22000.0d0,  7.05d0 , 26000.0d0, 7.67d0,         
     &     32000.0d0, 8.75d0 ,  38000.0d0,  9.50d0 , 44000.0d0,10.35d0,         
     &     50000.0d0,10.57d0 ,  60000.0d0, 10.67d0 , 70000.0d0,10.82d0,         
     &     80000.0d0,11.90d0 ,  90000.0d0, 11.95d0 ,100000.0d0,12.02d0,         
     &    150000.0d0,12.025d0, 200000.0d0, 12.125d0,     1.e20,12.15d0/         
      data tab84/                                                               
     &      2000.0d0, 2.10d0 ,   4000.0d0,  2.30d0 ,  6000.0d0, 2.8d0,          
     &      8000.0d0, 3.20d0 ,  10000.0d0,  3.50d0 , 12000.0d0, 4.0d0,          
     &     14000.0d0, 5.30d0 ,  16000.0d0,  5.90d0 , 18000.0d0, 6.8d0,          
     &     20000.0d0, 7.40d0 ,  22000.0d0,  8.20d0 , 26000.0d0, 9.2d0,          
     &     32000.0d0,10.50d0 ,  38000.0d0, 11.60d0 , 44000.0d0,12.6d0,          
     &     60000.0d0,12.90d0 ,      1.e20, 13.0d0/                              
      data tab84h/                                                              
     &      2000.0d0, 2.10d0 ,   4000.0d0,  2.30d0 , 6000.0d0, 2.8d0,           
     &      8000.0d0, 3.20d0 ,  10000.0d0,  3.50d0 ,12000.0d0, 3.8d0,           
     &     14000.0d0, 4.70d0 ,  16000.0d0,  5.30d0 ,18000.0d0, 6.1d0,           
     &     20000.0d0, 6.60d0 ,  22000.0d0,  7.40d0 ,26000.0d0, 8.2d0,           
     &     32000.0d0, 9.50d0 ,  38000.0d0, 10.40d0 ,44000.0d0,11.4d0,           
     &     60000.0d0,11.60d0 ,  70000.0d0, 11.70d0 ,    1.e20,13.0d0/           

      data tab87/                                                               
     7     10000.0d0,  3.0d0 ,  25000.0d0, 4.00d0  ,40000.0d0,4.50d0,          
     &     60000.0d0,  6.0d0 ,      1.e20, 6.50d0/
      data tab23/                              
     3     10000.0d0,2.36d0,  25000.0d0,3.15d0,  40000d0,3.540d0,          
     &     60000.0d0,4.72d0,      1.e20,5.12d0,     
     4       10000d0,2.36d0,    25000d0,3.15d0,  40000d0,3.540d0,
     &       60000d0,4.72d0,       1d20,5.12d0/
      data tab25/
     5 10000,2.22d0,25000,2.96d0,40000,3.33d0,60000,4.44d0,1d20,4.82d0/
c "exemption allowance is" in instructions
      data xmp/6*600.0d0,700.0d0,3*800.0d0,38*2000.0d0,las*2000.d0/                      
      data surtax/ 1.090d0, 1.120d0, 1.060d0/                                   
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
      fagi= c(2)
      agi = fagi

c 2earner deduc                                                                 
      if(law.ge.1982.and.law.le.1986)agi = agi+c(32)
c Schedule M and FTC-1 test income before the refund subtraction.
      ssqual=.false.
      if(law.ge.2020) call wvbenefits(d,c,flate,agi,ss,err,ssqual)
      ftcagi=agi
c State Income Tax Refund                                                       
      if(law.ge.1984) agi = agi-d(22) 
      if(law.ge.1984.and.law.le.1986) agi = agi-c(79)                       
c Schedule M applies the annual share before the senior offset.
      ssexmp=0d0
      if(ssqual) ssexmp=sspctlo(law)*ss
c Senior citizen or disability deduction                                        
      pen=d(20)+d(72)
      olded = 0.         
      oldedt=0d0
      oldeds=0d0           
      pent=0d0
      pens=0d0
      ssbent=0
      ssbens=0                   
      if(d(9).gt.0d0) then
         if(d(205).ge.65.and.d(206).ge.65) then
           pent=pen/2
           pens=pen/2
           ssbent=c(79)/2
           ssbens=c(79)/2
         else
            if(d(205).gt.65) then 
               pent=pen
               ssbent=c(79)
            endif
            if(d(206).gt.65) then 
               pens=pen
               ssbens=c(79)
            endif
         endif
c         agi=agi-ssexmp
         call splitagi(agi,pent,pens,d,c,agit,agis)
         if(d(205).ge.65d0) then 
            oldedt=max(0d0,min(8000d0,agit)-ssbent)
         endif
         if(d(206).ge.65d0) then 
            oldeds=max(0d0,min(8000d0,agis)-ssbens)
         endif
         olded=oldedt+oldeds
      endif

       if(d(205).ge.65.or.d(206).ge.65.or.d(9).gt.0) then
         if(law.ge.2020) then
            call wvbenalloc(d,c,agi,ss,65,agit,agis,ssbent,ssbens)
         else
            call splitagi(agi,0d0,0d0,d,c,agit,agis)
         endif
         ssdedt=0d0
         ssdeds=0d0
         if(ssqual) then
            ssdedt=sspctlo(law)*ssbent
            ssdeds=sspctlo(law)*ssbens
         endif
         ssded=ssdedt+ssdeds
         sendedt=max(twn(agit,0d0,8000d0)-ssdedt,0d0)
         sendeds=max(twn(agis,0d0,8000d0)-ssdeds,0d0)
         sended=sendedt+sendeds
         subtr=ssded+sended
      else
         subtr=ssexmp
      endif
      agi=agi-subtr
       

c The standard deduction as well as all itemized deductions have                
c been eliminated since 1987                                                    
c --  Standard Deduction                                                        
      if(law.le.1986) then                                                      
        stded = min(.1*max(0.0d0,agi), 1000.0d0)                                
      else if(law.ge.1987) then                                                 
        stded=0.                                                                
      endif 
                                                                    
c -- Itemized Deductions                                                        
      if(law.le.1986) then                                                      
c     deduc,other stat&loc tax ,flad for itmzd deduc                            
         xitded=(c(24)-d(55))*c(26)                                 
      else if(law.ge.1987) then                                                 
         xitded=0.                                                               
      endif                                                                     
      deduc =max(stded,xitded)                                                  
c --                                                                            
c      schedm=olded
c      agi=agi-schedm

c Exemptions                                                                    
      exemp = c(68)*xmp(law)                                               
      if(law.ge.1987.and.mst.eq.5) exemp = exemp + xmp(law)                     
      if(law.ge.1987.and.d(105).gt.0.0d0)exemp=500.                          

c Taxable Income                                                                
      taxinc = max(0.0d0,agi-exemp-deduc) 

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c For dependents, round away the $0.001 added to dividends in taxsim.
      exclagi = fagi
      if(d(105).gt.0d0) exclagi = dnint(100d0*fagi)/100d0
      if(law.ge.1997.and.exclagi.le.10000.d0/sep)
     &  taxinc = max(0.0d0,taxinc - min(10000.d0/sep,c(37)))               
c State Tax Calculation                                                         
      taxy = taxinc                                                             
      if(mst.eq.2.or.mst.eq.5)taxy=taxinc/2.                                    
      if(law.le.1982) then                                                      
        call look(tab77,taxy,24,n,statax,1.0d00,0.0d0,rt,d)                  
        if(mst.eq.2.or.mst.eq.5)statax=statax*2.                                
      else if(law.eq.1983) then                                                 
        if(mst.ne.4.and.mst.ne.7) then                                          
          call look(tab83,taxy,24,n,statax,1.0d00,0.0d0,rt,d)                
          if(mst.eq.2.or.mst.eq.5)statax=statax*2.                              
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab83h,taxy,24,n,statax,1.0d00,0.0d0,rt,d)               
        endif                                                                   
      else if(law.ge.1984.and.law.le.1986) then                                 
        if(mst.ne.4.and.mst.ne.7) then                                          
          call look(tab84,taxy,17,n,statax,1.0d00,0.0d0,rt,d)                
          if(mst.eq.2.or.mst.eq.5)statax=statax*2.                              
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab84h,taxy,18,n,statax,1.0d00,0.0d0,rt,d)               
        endif                                                                   
      elseif(in(law,1987,2022)) then                                                 
        taxy=taxinc*sep                                                         
        call look(tab87,taxy,5,n,stat,1.0d00,0.0d0,rt,d)                     
        statax = stat/sep                                                       
      elseif(in(law,2022,2024)) then 
        taxy=taxinc*sep
        call look(tab23(1,1,law),taxy,5,n,stat,1d0,0d0,rt,d)
        statax=stat/sep
      elseif(law.ge.2025) then
        taxy=taxinc*sep
        call look(tab25,taxy,5,n,stat,1d0,0d0,rt,d)
        statax=stat/sep
      endif       
                                                                     
c-- Surtax  --                                                                  
      if(law.ge.1983.and.law.le.1985) then                                      
        if(taxinc.gt.10000.*d(7)) statax=surtax(law)*statax                  
      endif                                                                     
      
c Credits
      taxbc=statax
      credit=0.                                                                 
      pcred =0.                                                                 
      famcrd =0.                                                                
      nsteps=0
      perc=0d0

c Child Care Credit
      if(law.le.2023) then 
         chcr=0d0
      else
         chcr=.5d0*c(53)
      endif

c Family Tax Credit is a new credit in 2007                                     
      nexemp = int(c(68))                                                  
      if(statax.gt.0.and.law.ge.2007.and.nexemp.gt.0) then                      
         if(nexemp.eq.1) fcp = fcp1(law)/sep                                     
         if(nexemp.eq.2) fcp = fcp2(law)/sep                                     
         if(nexemp.eq.3) fcp = fcp3(law)/sep                                     
         if(nexemp.eq.4) fcp = fcp4(law)/sep                                     
         if(nexemp.eq.5) fcp = fcp5(law)/sep                                     
         if(nexemp.eq.6) fcp = fcp6(law)/sep                                     
         if(nexemp.eq.7) fcp = fcp7(law)/sep                                     
         if(nexemp.ge.8) fcp = fcp8(law)/sep
c 2020 and 2021 FTC-1, WV 11-21-22b. Each upper endpoint
c belongs to the higher credit band. Keep AGI unrounded.
         if(law.ge.2020) then
            excess=max(0d0,ftcagi-fcp-err)
            nsteps=ceiling(min(10d0,excess*sep/300d0))
            famcrd=statax*(10-nsteps)/10d0
         else if(fagi.le.fcp) then
            if(law.eq.2007)famcrd = .5*statax
            if(law.ge.2008)famcrd = statax
         else if(law.eq.2007) then
            perc = .01*max(0.0d0,50-5*(fagi-fcp)/(300.d0/sep))                     
            famcrd = perc * statax
         else
            if(extnd(88).eq.1) then 
               nsteps=int(ceiling((fagi-fcp)/(300d0/sep)))
               perc=max(0d0,1d0-.1d0*nsteps)
            else   
               perc=.01*max(0d0,100-10*(fagi-fcp)/(300d0/sep))
            endif
            famcrd = perc * statax  
         endif                     
         if(d(105).gt.0.d0) famcrd = 0.d0                                     
         statax = max(0.d0,statax - famcrd-chcr)
      endif

c Homestead excess property tax credit income limit
      if(law.ge.2008) then
         pagi = pbase(law)+d(8)*pdep(law)                                     
         if(mst.eq.2) pagi = pagi + pdep(law)                                    
         if(c(2).lt.pagi) pcred=wvhomestead(d,c,statax,law,flate)
c Senior citizens refundable credit can't be modeled without more info.
      endif                                                                     
      statax = statax - pcred                         
      credit = credit + famcrd + pcred                                          
      return                                                                    
      end                                                                       
      
      subroutine wvtax(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call wvtax77(d,c,statax,law,flate)
      else
         call wvtax22(d,c,statax,law,flate)
      endif
      return
      end

c W. Va. Code 11-21-12(c)(8), Schedule M. The dividend added by
c taxsim affects both AGI and the section 86 benefits worksheet.
      subroutine wvbenefits(d,c,flate,fagi,taxable,err,ssqual)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255),dd(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical ssqual
c nlaw restores the input it cleared. Match its federal pass,
c including the actual marginal trial, without changing d.
      dd=d
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) dd(i49)=0d0
      offset=.001d0/flate
c Option 49 can suppress the entire dividend in the federal pass.
      if(i49.eq.12) offset=0d0
      fagi=c(2)-offset
      taxable=c(79)
      ui=c(78)
c The dividend cannot affect benefits supplied under option 86.
c law87 flags that override in c(227) on the federal pass.
      if(taxable.gt.0d0.and.c(227).eq.0d0) then
c tax01 reuses c(152). Recover provisional income from AGI,
c taxable and gross benefits. Pub. 915 Worksheet 1 includes UI
c before the 2020 exclusion. Use the federal base in c(203).
         provisional=fagi-c(79)+.5d0*c(84)
         if(int(d(101)).eq.2020) then
            ui=dd(82)
            provisional=provisional+ui-c(78)
         endif
         excess=max(0d0,provisional-c(203))
         band=filing(int(d(2)),9000.,12000.,9000.,0.)/flate
         taxable=min(.85d0*c(84),.5d0*min(excess,band,c(84))
     &           +.85d0*max(0d0,excess-band))
         fagi=fagi-c(79)+taxable
      endif
c law87 and law24 total income. Count only the taxable benefit
c and the UI used above. Slots 19,22,23,24,72 are trial inputs.
      scale=abs(c(4)-offset)+abs(dd(14))+abs(dd(19))+abs(dd(20))
     &     +abs(dd(21))+abs(dd(22))+abs(dd(23))+abs(dd(24))
     &     +abs(dd(72))+abs(ui)+abs(taxable)
c Wages and SE are combined before option 49. Clearing a spouse
c slot leaves that income in the total. Keep both magnitudes
c when the total survives, even if they cancel.
      if(i49.ne.11) scale=scale+abs(d(85))+abs(d(86))
c Schedule D: a binding loss limit replaces the whole sum.
      if(c(5).lt.c(6)) then
         scale=scale+abs(c(6))
      else
         scale=scale+abs(dd(68))+abs(dd(70))+abs(dd(18))
      endif
c law87 adds only the allowed business loss. Recover it from
c Schedule C, Schedule E and the Form 461 disallowance. law24
c instead adds the gross terms and the add-back to total income.
      if(int(d(101)).le.2023.and.c(226).gt.0d0) then
         schedc=dd(17)+dd(211)+dd(214)+dd(212)+dd(215)
         scale=scale+abs(schedc+c(8)+c(226))
      else
         if(i49.ne.17) scale=scale+abs(d(17)-d(216))+abs(d(216))
         if(extnd(86).gt.0d0) then
c Schedule E total replaces all of its components.
            scale=scale+abs(c(8))
         else
c Option 89 also folded 211 and 212 into 79 before the clear.
c Count each once if it survives by either route.
            other=dd(79)
            if(extnd(89).gt.0d0.and.i49.ne.79) then
               other=other-d(211)-d(212)
               dd(211)=d(211)
               dd(212)=d(212)
            endif
            scale=scale+abs(c(151))+abs(dd(74))+abs(dd(75))
     &           +abs(dd(76))+abs(dd(77))+abs(dd(78))
     &           +abs(other)+abs(dd(213))
         endif
         scale=scale+abs(dd(211))+abs(dd(212))
     &        +abs(dd(214))+abs(dd(215))
      endif
c Adjustments: allowed disability, Keogh, IRA, two-earner and
c half SE tax (payroll precedes option 49), plus direct trials.
      scale=scale+abs(c(82))+abs(c(14))+abs(c(12))+abs(c(32))
     &     +.5d0*abs(c(175))+abs(dd(26))+abs(dd(27))
     &     +abs(dd(30))+abs(dd(62))
c In 2020 law87 subtracts a limited cash gift after adjustments.
c Only the gap between total income less adjustments and AGI
c reaches the test. The gross gift can be much larger.
      if(int(d(101)).eq.2020.and.dd(58).gt.0d0.and.c(26).eq.0d0)
     &   scale=scale+abs(c(65)-c(17)-c(2))
      err=64d0*epsilon(fagi)*scale
c Compare unrounded AGI. A dependent gets the single limit.
      limit=50000*max(1,int(d(7)))
      ssqual=fagi-limit.le.err
      end

c Split AGI using the same benefit allocation as Schedule M.
c splitagi includes c(79) with pensions at age 55. Replace only
c that component with TAXSIM's WV allocation (to the senior
c through 2021, equally from 2022). Otherwise a spouse can
c subtract benefits that were assigned to the other spouse.
      subroutine wvbenalloc(d,c,agi,ss,iage,agit,agis,sst,sss)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      call penalloc(d,c(79),55,fedt,feds)
      call penalloc(d,ss,iage,sst,sss)
      call splitagi(agi,fedt-sst,feds-sss,d,c,agit,agis)
      end

      double precision function wvhomestead(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/data51/d51
c W. Va. Code 11-21-23(e) bars federal AMT payers starting in 2009.
c Test in reported cents after undoing statax's deflation. The
c $0.001 added to dividends can otherwise create sub-cent AMT.
      wvhomestead=0d0
      if(law.ge.2009.and.dnint(c(70)*flate*100d0).gt.0d0) return
c Use the payment saved before tcalc clears itemized deductions.
      xlin4=max(0d0,c(2)+d(91)-c(79))
      wvhomestead=min(1000d0,max(0d0,d51/flate-.04d0*xlin4))
c Section 11-21-23(b) bars refunds below $10. Keep the part
c offsetting tax after other credits, even if it is under $10.
      refund=(wvhomestead-statax)*flate
      if(dnint(refund*100d0).lt.1000d0)
     &   wvhomestead=min(wvhomestead,statax)
      end

      subroutine wvtax22(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp* pbase,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in,aged,ssqual
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
      dimension tab(2,5,2022:last)                                                      
      dimension xmp(2022:last)            
     &,sspcthi(2022:last),pbase(2022:last),pdep(2022:last)                                         
      dimension fcpa(8,2022:last)                                                 
      namelist/wv49/ssbent,ssbens,agit,agis,ssdedt,ssdeds,ssexmp
     &, ssded,sendedt,sendeds,sended,subtr,x49t,x49s,ssagit,ssagis
     & ,x46t,x46s,ssfrac
      data ssdeds,ssexmp,ssdedt,ssdeds,ssexmp,ssded,sendedt,
     & sendeds,sended,subtr/10*0d0/
c Social Security Benefits (IT140 line32 in 2022)
c Homestead Excess Property Tax Credit 1 person
c "determine if your income falls" in instructions
      data pbase/40770, 43740,46102,46950/                                                             
c Homestead Excess Property Tax Credit each additional person                                                 
      data pdep/14160, 15420, 16253,16500/                                                           
c family tax credit tables (start of phaseout) from form it140
      data fcpa/
     2 13590,18310,23030,27750,32470,37190,41910,46630,
     3 14580,19720,24860,30000,35140,40280,45420,50560,
     4 15060,20440,25820,31200,36580,41960,47340,52720,
     5 15650,21150,26650,32150,37650,43150,48650,54150/

      data tab/
     2      5000,3.00d0,  12500,4.00d0,  20000,4.5d0,
     &     30000,6.00d0,  1.e20,6.5d0,
     3      5000,2.36d0,  12500,3.15d0,  20000,3.54d0,
     &     30000,4.72d0,  1.e20,5.12d0,
     4      5000,2.36d0,  12500,3.15d0,  20000,3.54d0,
     &     30000,4.72d0,   1d20,5.12d0,
     5      5000,2.22d0,  12500,2.96d0,  20000,3.33d0,
     &     30000,4.44d0,   1d20,4.82d0/
    
      dimension ssfraca(2,2021:last)
      data ssfraca/.65d0,0, 1,0, 1,0, 1,.35d0, 1,.65d0/

c "exemption allowance is" in instructions
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
c Schedule M tests federal AGI before subtracting state refunds.
      fagi=c(2)
      call wvbenefits(d,c,flate,agi,ss,err,ssqual)
      agi=agi-d(22)
      if(ssqual) then
         ssfrac=ssfraca(1,law)
      else
         ssfrac=ssfraca(2,law)
      endif
      ssexmp=ssfrac*ss
      x46t=0
      x46s=0
      ssagit=0
      ssagis=0
      if(d(205).ge.65.or.d(206).ge.65.or.d(9).gt.0) then
         call wvbenalloc(d,c,agi,ss,0,agit,agis,ssbent,ssbens)
         ssagit=ssfrac*ssbent
         ssagis=ssfrac*ssbens
         if(d(205).ge.65)x46t=max(0d0,min(agit,8000d0)-ssagit)   
         if(d(206).ge.65)x46s=max(0d0,min(agis,8000d0)-ssagis)
         x49t=x46t+ssagit
         x49s=x46s+ssagis
         subtr=x49t+x49s
      else
         subtr=ssexmp
      endif
      agi=agi-subtr
c The standard deduction as well as all itemized deductions gone
      stded=0.                                                                
      xitded=0                                                                    

c Exemptions                                                                    
      exemp = c(68)*2000                                               
      if(mst.eq.5) exemp = exemp + 2000                    
      if(d(105).gt.0.0d0)exemp=500.                          

c Taxable Income         
      taxinc = max(0.0d0,agi-exemp) 

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c For dependents, round away the $0.001 added to dividends in taxsim.
      exclagi = fagi
      if(d(105).gt.0d0) exclagi = dnint(100d0*fagi)/100d0
      if(exclagi.le.10000.d0/sep) then
         taxinc = max(0.0d0,taxinc - min(10000.d0/sep,c(37)))               
      endif

c State Tax Calculation (tab() is for married-separate)
      kfac=2
      if(mst.eq.3.or.(mst.eq.6.and.d(8).gt.0)) kfac=1
      taxy=taxinc/kfac
      call look(tab(1,1,law),taxy,5,n,stat,1d0,1d0,rt,d)
      statax=stat*kfac
                                                                     
c Credits
      taxbc=statax
      credit=0.                                                                 
      pcred =0.                                                                 
      famcrd =0.                                                                
      nsteps=0
      perc=0d0

c Child Care Credit
      if(law.le.2023) then 
         chcr=0d0
      else
         chcr=.5d0*c(53)
      endif

c Family Tax Credit is a new credit in 2007                                     
      nexemp = min(8,int(c(68)))                                                  
      if(statax.gt.0..and.nexemp.gt.0.and.d(105).lt.1) then                      
         fcp = fcpa(nexemp,law)/sep                                     
         if(fagi.le.fcp) then                                                     
            famcrd = statax                                       
         endif                                           
         if(fagi.gt.fcp) then
            if(extnd(88).eq.1) then 
               nsteps=int(ceiling((fagi-fcp)/(300d0/sep)))
               perc=max(0d0,1d0-.1d0*nsteps)
            else   
               perc=.01*max(0d0,100-10*(fagi-fcp)/(300d0/sep))
            endif
            famcrd = perc * statax  
         endif                     
      endif
      statax = max(0.d0,statax - famcrd-chcr)
         
c Homestead excess property tax credit income limit
      pagi = pbase(law)+d(8)*pdep(law)                                     
      if(mst.eq.2) pagi = pagi + pdep(law)                                    
      if(c(2).lt.pagi) pcred=wvhomestead(d,c,statax,law,flate)

c Senior citizens refundable credit can't be modeled without more info      
      if(.false..and.d(9).gt.0d0.and.pcred.gt.0) then 
         agilim=1.5*povertf(law,int(c(68)-1))
         if(agi.le.agilim) then
            pcred=pcred+min(pcred,300d0)
         endif
      endif
      statax = statax - pcred                
      credit = credit + famcrd + pcred                                          
      if(int(extnd(30)).eq.149) write(*,wv49)
      return                                                                    
      end                                                                       
