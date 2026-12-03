      subroutine aztax77(d,c,statax,law)
c 2024 from https://azdor.gov/sites/default/files/2024-01/ind_updates-2401.pdf                                  
      implicit double precision (A-H,O-Z)                 
      parameter(last=2026,las=2)                      
      integer sep                                                              
      logical in
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,famcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),tab(2,7),proptb(2,22),pr90tb(2,22)        
      dimension t9093s(2,5) , t9093h(2,5)                                       
      dimension tab94s(2,5) , tab94h(2,5)                                       
      dimension tab95s(2,5) , tab95h(2,5)                                       
      dimension tab97s(2,5) , tab97h(2,5)                                       
      dimension tab98s(2,5) , tab98h(2,5)                                       
      dimension tab99s(2,5) , tab99h(2,5)                                       
      dimension tab06s(2,5) , tab06h(2,5)                                       
      dimension tab07s(2,5) , tab07h(2,5)                                       
      dimension tab19s(2,4)  ,tab19m(2,4)
      dimension tab22s(2,2) , tab22m(2,2)
      dimension ex(1995:last),fag98m(4),fag98h(5)                               
      dimension aif(1977:last),rtab(1977:1994),rfrac(1977:1994)                 
      dimension brkif(1977:1994), ptab(2,22),std(1990:last),                    
     & xmps(1997:2019),xmph(1997:2019)                                          
      dimension aif92(1992:2012),aif13(2013:2017),aif15(2015:2018),             
     &aif19(2019:2021)                                                          
      data xmps/20*2100.d0,2150.d0,2200.d0,0.d0/                              
      data xmph/20*3150.d0,3225.d0,3300.d0,0.d0/                              
      data aif19/1.0d0,1.029132d0,1.04935849d0/                                 
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data aif15/1.0163d0,1.01785d0,1.0346d0,1.0602d0/                          
      data aif92/                                                               
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,  1.212d0,             
     &  1.245d0 , 1.266d0 , 1.2895d0, 1.3295d0, 1.373d0 ,  1.395d0,             
     &  1.427d0 , 1.4595d0, 1.505d0 , 1.564d0 , 1.5995d0,  1.668d0,             
     &2*1.6955d0, 1.7365d0/                                                     
      data proptb /  1750.0d0, 225.0d0, 1850.0d0, 215.0d0, 1950.0d0,            
     &      206.0d0, 2050.0d0, 250.0d0, 2150.0d0, 185.0d0, 2250.0d0,            
     &      175.0d0, 2350.0d0, 165.0d0, 2450.0d0, 155.0d0, 2550.0d0,            
     &      145.0d0, 2650.0d0, 135.0d0, 2750.0d0, 125.0d0, 2850.0d0,            
     &      115.0d0, 2950.0d0, 105.0d0, 3050.0d0,  95.0d0, 3150.0d0,            
     &       86.0d0, 3250.0d0,  75.0d0, 3350.0d0,  65.0d0, 3450.0d0,            
     &       55.0d0, 3550.0d0,  45.0d0, 3650.0d0,  35.0d0, 3750.0d0,            
     &       25.0d0, 1.e20,   0.0d0/                                            
      data pr90tb /                                                             
     &0.d0,502.d0,0.d0,479.d0,0.d0,457.d0,0.d0,435.d0,0.d0,412.d0,              
     &0.d0,390.d0,0.d0,368.d0,0.d0,345.d0,0.d0,323.d0,0.d0,301.d0,              
     &0.d0,279.d0,0.d0,256.d0,0.d0,234.d0,0.d0,212.d0,0.d0,189.d0,              
     &0.d0,167.d0,0.d0,145.d0,0.d0,123.d0,0.d0,100.d0,0.d0, 78.d0,              
     &0.d0, 56.d0,0.d0,  0.d0/                                                  
      data ptab/                                                                
     &1750.d0,0.d0,1850.d0,0.d0,1950.d0,0.d0,2050.d0,0.d0,2150.d0,0.d0,         
     &2250.d0,0.d0,2350.d0,0.d0,2450.d0,0.d0,2550.d0,0.d0,2650.d0,0.d0,         
     &2750.d0,0.d0,2850.d0,0.d0,2950.d0,0.d0,3050.d0,0.d0,3150.d0,0.d0,         
     &3250.d0,0.d0,3350.d0,0.d0,3450.d0,0.d0,3550.d0,0.d0,3650.d0,0.d0,         
     &3750.d0,0.d0,  1.d20,0.d0/                                                
      data tab/ 1000.0d0,  2.0d0, 2000.0d0,  3.0d0, 3000.0d0, 4.0d0,            
     &          4000.0d0,  5.0d0, 5000.0d0,  6.0d0, 6000.0d0, 7.0d0,            
     &          1.e20,  8.0d0/                                                  
      data t9093s/      10000.0d0,   3.8d0, 25000.0d0,   4.40d0,                
     &                  50000.0d0, 5.250d0,150000.0d0,   6.50d0,                
     &                  1.e20,    7.0d0/                                        
      data t9093h/      20000.0d0,   3.80d0, 50000.0d0,   4.40d0,               
     & 100000.0d0,   5.250d0, 300000.0d0,  6.50d0,  1.e20,7.0d0/                
      data tab94s/      10000.0d0,  3.250d0, 25000.0d0,   4.0d0,                
     & 50000.0d0, 5.050d0,150000.0d0, 6.40d0, 1.e20, 6.90d0/                    
      data tab94h/      20000.0d0,  3.250d0, 50000.0d0,   4.0d0,                
     & 100000.0d0, 5.050d0, 300000.0d0, 6.40d0, 1.e20, 6.90d0/                  
      data tab95s/      10000.0d0,  3.0d0, 25000.0d0,  3.50d0,                  
     & 50000.0d0, 4.20d0, 150000.0d0, 5.20d0, 1.e20, 5.60d0/                    
      data tab95h/      20000.0d0,  3.0d0, 50000.0d0,  3.50d0,                  
     & 100000.0d0, 4.20d0, 300000.0d0, 5.20d0, 1.e20, 5.60d0/                   
      data tab97s/         10000.0d0,  2.90d0, 25000.0d0,  3.30d0,              
     & 50000.0d0, 3.90d0, 150000.0d0,  4.80d0, 1.e20, 5.170d0/                  
      data tab97h/      20000.0d0,  2.90d0, 50000.0d0,  3.30d0,                 
     & 100000.0d0, 3.90d0,300000.0d0, 4.80d0, 1.e20, 5.170d0/                   
      data tab98s/      10000.0d0,  2.880d0, 25000.0d0,  3.240d0,               
     & 50000.0d0, 3.820d0,150000.0d0, 4.740d0, 1.e20, 5.10d0/                   
      data tab98h/      20000.0d0,  2.880d0, 50000.0d0,  3.240d0,               
     & 100000.0d0, 3.820d0,300000.0d0, 4.740d0, 1.e20, 5.10d0/                  
      data tab99s/      10000.0d0,  2.870d0, 25000.0d0,  3.20d0,                
     & 50000.0d0, 3.740d0,150000.0d0, 4.720d0, 1.e20, 5.040d0/                  
      data tab99h/      20000.0d0,  2.870d0, 50000.0d0,  3.20d0,                
     & 100000.0d0, 3.740d0, 300000.0d0, 4.720d0, 1.e20, 5.040d0/                
      data tab06s/      10000.0d0,  2.730d0, 25000.0d0, 3.040d0,                
     & 50000.0d0, 3.550d0,150000.0d0, 4.480d0, 1.e20, 4.790d0/                  
      data tab06h/      20000.0d0,  2.730d0, 50000.0d0, 3.040d0,                
     & 100000.0d0, 3.550d0, 300000.0d0, 4.480d0, 1.e20, 4.790d0/                
      data tab07s/      10000.0d0,  2.590d0, 25000.0d0, 2.880d0,                
     & 50000.0d0, 3.360d0, 150000.0d0, 4.240d0, 1.e20, 4.540d0/                 
      data tab07h/      20000.0d0,  2.590d0, 50000.0d0, 2.880d0,                
     & 100000.0d0, 3.360d0,300000.0d0, 4.240d0, 1.e20, 4.540d0/                 
c Arizona Tax Tables X and Y
      data tab19s/
     & 26500.d0,2.59d0,53000.d0,3.34d0,159000.d0,4.17d0,1.d20,4.5d0/
      data tab19m/
     & 53000.d0,2.59d0,106000.d0,3.34d0,318000.d0,4.17d0,1.d20,4.5d0/
      data tab22s/28653.d0,2.55d0,1.d20,2.98d0/
      data tab22m/57305.d0,2.55d0,1.d20,2.98d0/
      data fag98m/     20000.0d0,  23600.0d0, 27300.0d0, 31000.0d0/             
      data fag98h/     20000.0d0,  20135.0d0, 23800.0d0, 25200.0d0,             
     & 26575.0d0/                                                               
      data rtab/50.0d0,83.0d0,92.0d0,107.0d0,120.0d0,130.0d0,132.0d0,           
     & 4*100.0d0,85.0d0,6*70.0d0/                                               
      data aif/1.00d0, 1.1010d0, 1.2260d0, 1.4220d0, 1.5890d0,                  
     & 1.7290d0, 1.7590d0, 1.8340d0,1.9410d0, 1.9960d0, 2.0450d0,               
     &2.1250d0, 2.2290d0, 35*1.0d0,las*1.d0/                                             
      data rfrac/7*.10d0,11*.050d0/                                             
      data brkif/6*1.0d0, 1.10170d0, 1.0610d0, 1.1230d0, 1.1550d0,              
     & 1.1830d0, 1.2290d0, 1.290d0, 5*1.0d0/                                    
c Family Income Tax Credit from Arizona Form 140 instructions worksheet II.
      data ex/ 3*30.0d0,27*40.0d0,las*40.d0/                                              
c Arizona Standard Deduction Amounts from Form 140 instructions
      data std/ 5*3500.d0,6*3600.d0,4*4050.d0,4125.d0,4247.d0,                   
     & 4373.d0,4521.d0,2*4677.d0,4703.d0,4833.d0,4945.d0,5009.d0,               
     & 5091.d0,5099.d0,  5183.d0,5312.d0, 12200.d0,
     & 12400.d0,12550.d0,12950.d0,13850d0,14600d0,15750d0,
c 2026 is not used here (aztax23 computes 2024+)
     & 15750d0/
c Tax Law is the same for 1995 and 1996                                         
c indexing covers everything.                                                   
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      credit = 0.d0                                                             
      phas92=100000.d0/sep                                                      
      reduce = 0.d0                                                             
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/sep              
      if(law.ge.2013.and.law.le.2017)                                           
     &phas92 = filing(mst,250000.,300000.,275000.,150000.)*aif13(law)           
c AGI                                                                           
      agi=c(2)-d(22)                                                
      if(law.le.1980)agi=agi+divexc(d,c,law)                            
      if(law.ge.1982.and.law.le.1986) agi=agi+c(32)  
      stcloss=-9
      cgded=0d0
      if(law.ge.2021) then
c         stcloss = max(0.d0,-d(68))
         cgded=0.25d0*max(0.d0,d(70)-stcloss)
      endif
c     federal tax deduction is only for withholding and estimated               
c     tax payments; don't include credits for this reason                       
c     fedtax=max(0.,c(1)-c(64)+c(59)+c(58))                 
      fedtax=max(0.0d0,c(1)+c(59)+c(58))                         
      if(law.le.1989)agi=agi-fedtax
c EXEMP                       
      txp = d(7)                                                             
      if(mst.eq.4.or.mst.eq.7)txp = txp+1                                       
      nchild = int(d(8))                                                     
c 2019+ repeal of dependent exemptions                                          
      if(law.ge.2019) nchild = 0                                                
      exemp = 0.d0                                                              
      if(law.le.1989)then                                                       
         exemp=((txp+d(9))*1000+nchild*600.d0+d(10)*500)*aif(law)         
         if(law.le.1978)exemp = exemp - xif(mst.eq.4.or.mst.eq.7,               
     &   min(d(8),1.0d0)*600.*aif(law))                                      
      else if(law.eq.1990.or.law.eq.1991) then                                  
         exemp=(txp+nchild)*2000.d0+(d(9)+d(10))*1500                     
      else if(law.eq.1992) then                                                 
         exemp=(txp+nchild)*2100.+d(9)*1750.+d(10)*1500                   
      else if(law.ge.1993.and.law.le.1996) then                                 
         exemp=(txp+d(9))*2100+nchild*2300.d0+d(10)*1500                  
      else if(law.ge.1997.and.law.le.2019) then                                 
c 2019+ repeal of dependent exemptions                                          
        exemp = txp*xmps(law)                                                   
        if((mst.eq.2.or.sep.eq.2).and.nchild.gt.0)                              
     &          exemp = txp*xmph(law)                                           
        exemp = exemp+d(9)*2100+d(10)*1500+nchild*2300.d0                 
      else if(law.ge.2020) then                                                 
c 2020+                                                                         
        exemp = d(9)*2100+d(10)*1500+nchild*2300.d0                       
      endif                              
      if(law.ge.1984)agi=agi-c(79)
      agi=agi-exemp-cgded
c DEDUCTIONS                                                                    
      if(law.le.1983) then                                                      
        fctr=nint(aif(law)*10.)/10.                                             
      else if(law.eq.1984.or.law.eq.1985) then                                  
        fctr=nint(aif(law)*100.)/100.                                           
      else if(law.ge.1986) then                                                 
        fctr=aif(law)                                                           
      endif                                                                     

c Standard Deduction
      if(law.le.1989) then                                                      
         stded=twn(.1d0*fctr*agi,0.0d0,txp*500.d0*aif(law))                     
      else if(law.ge.1990.and.law.le.2018) then                                 
         stded = txp * std(law)                                                 
      else                                                                      
         coef = 1.d0                                                            
         if(mst.eq.4.or.mst.eq.7) coef = 1.5d0                                  
         if(mst.eq.2) coef=2d0
         stded=coef*std(law)
       if(int(extnd(88)).eq.1) stded=ceiling(stded/50d0)*50d0
      endif                                                                     

      ag=max(0.0d0,c(2))                                                   
c what is the difference here between this & medical expenses--see 1992?        
      health = d(47)+d(48)+d(49)                                       
      if(law.le.1990) then                                                      
        xitded = c(30)+health-d(50)-c(20)                          
     &    +min(d(63),.02*ag)+d(54)+d(55)                               
        if(law.ge.1980)xitded = xitded+min(100.*d(7),d(65))               
c Child Care Deduction--                                                        
        chcr=min(d(64),1200.0d0)
        if(d(159).lt.6000.d0/sep)                                            
     &           xitded = xitded+chcr                        
c ----------------------                                                        
        if(law.le.1979)xitded = xitded-d(60)                                 
        charity = d(58)+d(59)+d(60)                                       
        if(law.le.1981)xitded = xitded-max(charity-(.2*ag),0.0d0)                  
c itemized deduction=federal itemized deduct                                    
      else                                                                      
        xitded=c(30)                                                       
        if(agi.gt.phas92.and.law.ge.1991.and.law.le.2017) then                  
          reduce = min(.8*xitded,.03*(agi-phas92))                              
          if(law.eq.2006.or.law.eq.2007) reduce = 2*reduce/3                    
          if(law.eq.2008.or.law.eq.2009) reduce = reduce/3                      
          if(law.ge.2010.and.law.le.2012) reduce = 0.d0                         
          xitded = xitded-reduce                                                
        endif                                                                   
        if(law.eq.1992)xitded = xitded+                                         
     &   max(0.0d0,health -.06*c(2)-c(20))                            
        if(law.eq.1993)xitded = xitded+                                         
     &   max(0.0d0,health -.04*c(2)-c(20))                            
        if(law.eq.1994)xitded = xitded+                                         
     &   max(0.0d0,health -.02*c(2)-c(20))                            
        if(law.ge.1994)xitded = xitded+max(0.0d0,-c(20)+health)            
      endif                                                                     
c state income tax is an allowable deduction after 1980                         
      aiflk=1.                                                                  
      if(law.ge.2015.and.law.le.2018) aiflk = aif15(law)                        
      if(law.ge.2019.and.law.le.2021) aiflk = aif19(law)                                        
      if(law.le.2018) then                                                      
        deduc=max(stded,xitded)                                                 
      else if(law.eq.2020) then                                                 
        fedchr = min(300.d0/sep,d(58))                                       
        charity = max(0.d0,.25*(c(23)-fedchr))*(1-c(26))                 
        deduc = max(stded+charity,xitded)                                          
      else if(law.ge.2021.or.law.eq.2019) then                                  
        deduc = max(stded+.25*c(23),xitded)                                
      endif      
      taxinc=max(agi - deduc,0.0d0)
      if(law.le.1989) then                                                      
       call look(tab,taxinc,7,n,statax,brkif(law),0.d0,rt,d)                 
      else if(law.ge.1990.and.law.le.1993)then                                  
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(t9093h,taxinc,5,n,statax,brkif(law),0.d0,rt,d)             
       else                                                                     
        call look(t9093s,taxinc,5,n,statax,brkif(law),0.d0,rt,d)             
       endif                                                                    
      else if(law.eq.1994) then                                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab94h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab94s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.eq.1995.or.law.eq.1996) then                                  
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab95h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab95s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.eq.1997) then                                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab97h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab97s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.eq.1998) then                                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab98h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab98s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.ge.1999.and.law.le.2005) then                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab99h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab99s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.eq.2006) then                                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab06h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab06s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.ge.2007.and.law.le.2018) then                                 
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then                                
        call look(tab07h,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       else                                                                     
        call look(tab07s,taxinc,5,n,statax,aiflk,0.d0,rt,d)                  
       endif                                                                    
      else if(law.ge.2019.and.law.le.2021) then
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then 
           call look(tab19m,taxinc,4,n,statax,aiflk,0.d0,rt,d)
        else
           call look(tab19s,taxinc,4,n,statax,aiflk,0.d0,rt,d)
        endif                       
      else if(in(law,2021,2022)) then                                                 
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then 
           call look(tab22m,taxinc,2,n,statax,aiflk,0.d0,rt,d)
        else
           call look(tab22s,taxinc,2,n,statax,aiflk,0.d0,rt,d)
        endif   
       else if(law.ge.2023) then 
           statax=.025*taxinc              
      endif

c Credits
      taxbc  = statax                
c res energy credit; non-refundable;  appears to follow approx fed %            
      solcrd=min(d(38),1000.0d0)
      statax=max(0.0d0,statax-solcrd)                                           
c refundable property tax credit                                                
c after 1989 no longer indexes                                                  
      pcred=0.                                                                  
      rcred=0.                                                                  
      more=0                                                                    
      pens=d(72)+d(20)+d(91)                                           
      if(mst.ne.1.or.d(8).gt.0.)more=1                                       
      if(d(9).gt.0d0) then                                       
          do 20 i=1,21                                                          
             ptab(1,i)=proptb(1,i) + (750.*more)                                
             if(law.le.1989) then                                               
                ptab(2,i)=proptb(2,i)*aif(law)                                  
             else                                                               
                ptab(2,i)=pr90tb(2,i)                                           
             endif                                                              
20        continue
          prtax=max(d(51),.15*d(160))      
          hy=max(0d0,d(159)-d(91))                                                        
          pcred=min(prtax,tablki(ptab,22,hy,d))
      endif                                                                     
c renters credit; changes after 1989                                            
      if(law.le.1989)rcred=twn(rfrac(law)*d(160),0.0d0,rtab(law))            
      if(law.ge.1990.and.law.le.1991.and.agi.le.25000.)                         
     &       rcred=min(twn(rfrac(law)*d(160),0.0d0,rtab(law)),55.0d0)        
      credit=max(pcred,rcred)                                                   

c Family income Credit since 1995 --  non-refundable                            
      nchild=d(8)
      famcr=0.
      famlim=0.d0
      fagi=0.d0                                                                  
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                                 
        fagi   = 10000.                                                         
        famlim = 60.                                                            
        if(law.ge.1998) famlim = 120.                                           
      else                                                                      
        fagi   = 20000.                                                         
        famlim = 120.                                                           
        if(law.ge.1998) famlim = 240.                                           
      endif                                                                     
      if(mst.eq.2.and.law.ge.1998) then                                         
        fagi = fag98m(itwn(nchild,1,4))                                         
      else if((mst.eq.4.or.mst.eq.7).and.law.ge.1998) then                      
        fagi = fag98h(itwn(nchild,1,5))
      endif
      if(law.ge.1995.and.agi.le.fagi)                                           
     &   famcr=min(famlim,(d(8)+d(7))*ex(law))                            
c 2019+ Dependent Tax Credit --  non-refundable                                 
c Form 140 Instructions table 1.
      ctc   = 0d0                                                                
      pofrac=0d0   
      if(law.ge.2019) then     
        ctc=25*d(8)                                                 
        ctc=ctc+75*numlt(17,d)                           
        cphase = 200000.d0*d(7)
        if(c(2).gt.cphase) then                                            
          excess = c(2)-cphase
          pofrac=twn(rup((excess/1000d0)*.05d0,.05d0),0d0,1d0)
        endif                                                                   
        ctc = max(0.d0,ctc*(1d0-pofrac))                                           
      endif
      statax = max(0.0d0,statax-famcr-ctc)
c Credit For Increased Excise Taxes  2001+  refunadable                         
      excise = 0.                                                               
      if(law.ge.2001.and.d(105).lt.1.d0) then                                
        numb = int(d(7))                                                     
        if(mst.eq.4.or.mst.eq.7) numb = 2                                       
        if(c(2).le.12500*numb)                                             
     &  excise = min(25.0d0*(d(7)+d(8)),100.0d0)
      endif                   
      credit = pcred+rcred+excise
         
      statax = statax-credit
      if(law.ge.2021.and.d(105).le.0.and.statax.gt.0) then 
         rebate=numlt(17,d)*250+100*(d(8)-numlt(17,d))
         rebate=rebatef(rebate,law,2021,2023)
      endif
      statax=statax-rebate
      credit = credit + famcr + ctc+rebate
  
      return                                                                    
      end                                                                       
      subroutine aztax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call aztax77(d,c,statax,law)
      else
         call aztax23(d,c,statax,law)
      endif
      return
      end

      subroutine aztax23(d,c,statax,law)
c 2024 from https://azdor.gov/sites/default/files/2024-01/ind_updates-2401.pdf                                  
      implicit double precision (A-H,O-Z)                 
      parameter(last=2026,las=2)                      
      integer sep                                                              
      logical in
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,famcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),tab(2,7)        
      dimension ptabs(2,22),ptabm(2,22),std(2023:last)                   

      data ptabm /                                                             
     & 2500,502, 2650,479, 2800,457, 2950,435, 3100,412,
     & 3250,390, 3400,368, 3550,345, 3700,323, 3850,301, 4000,279,
     & 4150,256, 4300,234, 4450,212, 4600,189, 4750,167,
     & 4900,145, 5050,123, 5200,100, 5350, 78, 5500, 56, 1e20,0/

      data ptabs/
     & 1750,502, 1850,479, 1950,457, 2050,435, 2150,412,
     & 2250,390, 2350,368, 2450,345, 2550,323, 2650,301, 2750,279,
     & 2850,256, 2950,234, 3050,212, 3150,189, 3250,167,
     & 3350,145, 3450,123, 3550,100, 3650, 78, 3750, 56, 1e20,0/
c Family Income Tax Credit from Arizona Form 140 instructions worksheet II.
c Arizona Standard Deduction Amounts from Form 140 instructions
      data std/                   
     3  13850d0,14600d0,15750d0,
c 2026: A.R.S. 43-1041(H) indexes the $15,750 "in the same manner in
c which the federal basic standard deduction is adjusted"; the 2026
c federal amount is $16,100 (Rev. Proc. 2025-32 sec. 4.14(1)).
     6  16100d0/
      dimension fagm(4),fagh(5)
      data fagm/     20000.0d0,  23600.0d0, 27300.0d0, 31000.0d0/
      data fagh/     20000.0d0,  20135.0d0, 23800.0d0, 25200.0d0,
     & 26575.0d0/
           
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      credit = 0.d0                                                             
      reduce = 0.d0                                                             

c Capital Gains Deduction
      cgded=.25*max(0d0,d(70))
      
      


c Exemptions
      txp = d(7)                                                             
      if(mst.eq.4.or.mst.eq.7)txp = txp+1                                       
      nchild = int(d(8))                                                
      exemp = 2100*d(9)+1500*d(1)                                                              

c AGI (includes exemptions in Arizona)                                                                          
      agi=c(2)-d(22)-c(79)-cgded-exemp
c 2026+: A.R.S. 43-1022(34) (Laws 2026, ch. 140) subtracts the section
c 21 child and dependent care expenses "that exceeds the amount of the
c federal credit": c(204) expenses after the section 21 limits, c(53)
c the federal credit
      if(law.ge.2026) agi=agi-max(0d0,c(204)-c(53))

c Standard Deduction
      coef = 1.d0                                                            
      if(mst.eq.4.or.mst.eq.7) coef = 1.5d0                                  
      if(mst.eq.2) coef=2d0
      stded=coef*std(law)
      if(int(extnd(88)).eq.1) stded=ceiling(stded/50d0)*50d0

      ag=max(0.0d0,c(2))                                                   

c what is the difference here between this & medical expenses--see 1992?        
      health = d(47)+d(48)+d(49)                                       
      xitded=c(30)                                                       
      xitded = xitded+max(0.0d0,-c(20)+health)            

c 2026+: A.R.S. 43-1042(D) (Laws 2026, ch. 140): "In lieu of the
c amount of the federal itemized deduction for state and local taxes
c allowed under section 164(b)(7) ... may deduct up to $10,000"
      if(law.ge.2026) xitded=xitded-c(215)+min(10000d0,c(215))
c state income tax is an allowable deduction after 1980                         
      if(law.le.2025) then
         deduc = max(stded+.25*c(23),xitded) 
      else
c 2026+: A.R.S. 43-1041(I)(2): increase by "the total amount of a
c taxpayer's charitable contributions", not more than $1,000 ($2,000
c for a married couple filing a joint return)
         chrinc=min(c(23),1000d0)
         if(mst.eq.2) chrinc=min(c(23),2000d0)
         deduc = max(stded+chrinc,xitded) 
      endif
      if(in(law,2025,2028)) then 
         addsen=c(221)
      else
         addsen=0
      endif                               
      taxinc=max(agi-deduc-addsen,0.0d0)
      statax=.025*taxinc              
      taxbc  = statax                

c Credits

c res energy credit; non-refundable;  appears to follow approx fed %            
      solcrd=min(d(38),1000.0d0)
      statax=max(0.0d0,statax-solcrd)                                           

c refundable property tax credit                                                
      pcred=0.                                                                  
      rcred=0.                                                                  
      more=0                                                                    
      pens=d(72)+d(20)+d(91)                                           
      if(d(9).gt.0d0) then                                       
          prtax=max(d(51),.15*d(160))     
          hy=d(11)+d(12)+d(14)+max(-c(8),0d0)+d(17)+
     &       d(211)+d(212)+d(20)+d(72)+d(82)
          if(d(7).eq.2.or.d(8).gt.0) then 
             pcred=min(prtax,tablki(ptabm,22,hy,d))                                  
          else
             pcred=min(prtax,tablki(ptabs,22,hy,d))                                  
          endif
      endif            

c Family income Credit since 1995 --  non-refundable                            
      famcr=0.
      famlim=0.d0
      fagi=0.d0                                                                  
      if(mst.eq.1.or.sep.eq.2) then                                 
        fagi   = 10000.                                                         
        famlim = 120.                                           
      endif                                                                     
      if(mst.eq.2) then                                         
        fagi = fagm(itwn(nchild,1,4))                                         
        famlim=240
      else if(mst.eq.4.or.mst.eq.7) then                      
        fagi = fagh(itwn(nchild,1,5))
        famlim=240                                         
      endif                                                                     
      if(agi.lt.fagi) famcr=min(famlim,(nchild+d(7))*40)  

c 2019+ Dependent Tax Credit --  non-refundable                                 
c Form 140 Instructions table 1.
      pofrac=0d0                                              
      ctc=25*d(8)                                                 
      ctc=ctc+75*numlt(17,d)                         
c 2026+: A.R.S. 43-1073.01(B)(1) (Laws 2026, ch. 140): "$125 for each
c dependent who is under seventeen years of age"
      if(law.ge.2026) ctc=ctc+25*numlt(17,d)
      cphase = 200000.d0*d(7)
      if(c(2).gt.cphase) then                                            
         excess = c(2)-cphase
         pofrac=twn(rup((excess/1000d0)*.05d0,.05d0),0d0,1d0)
      endif
      ctc = max(0.d0,ctc*(1d0-pofrac))                                           
      statax = max(0.0d0,statax-famcr-ctc)

c Credit For Increased Excise Taxes  2001+  refunadable                         
      excise = 0.
      numb = int(d(7))                                                     
      if(mst.eq.4.or.mst.eq.7) numb = 2                                       
      if(d(105).lt.1d0.and.c(2).le.12500*numb) then                                                                
         excise = min(25.0d0*(d(7)+d(8)),100.0d0)
      endif
      credit = pcred+rcred+excise
      statax = statax-credit

      if(d(105).gt.0.and.statax.ge.1) then
         rebate=numlt(17,d)*250+100*(d(8)-numlt(17,d))
         rebate=rebatef(rebate,law,2021,2023)
      endif
      statax=statax-rebate
      credit = credit + famcr + ctc+rebate
      return                                                                    
      end                                                                       
