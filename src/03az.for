      subroutine aztax77(d,c,statax,law,cgded,bump)
c 2024 from https://azdor.gov/sites/default/files/2024-01/ind_updates-2401.pdf                                  
      implicit double precision (A-H,O-Z)                 
      parameter(last=2025,las=1)                      
      integer sep,trial
      logical in,wide,filed,isexe,agevars,depvars,ispuf,overcent
      double precision items
      common/comexe/isexe,agevars,depvars,ispuf
      logical has6,has13,has17,has18
      common/depcols/has6,has13,has17,has18
      common/data51/d51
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
      dimension ex(1995:last),fag98m(4),fag98h(5)                               
      dimension aif(1977:last),rtab(1977:1994),rfrac(1977:1994)                 
      dimension brkif(1977:1994), ptab(2,22),std(1990:last),                    
     & xmps(1997:2019),xmph(1997:2019)                                          
      dimension aif92(1992:2012),aif15(2015:2018)
      data xmps/20*2100.d0,2150.d0,2200.d0,0.d0/                              
      data xmph/20*3150.d0,3225.d0,3300.d0,0.d0/                              
      data aif15/1.0163d0,1.01785d0,1.0346d0,1.0602d0/                          
      data aif92/                                                               
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,  1.212d0,             
     &  1.245d0 , 1.266d0 , 1.2895d0, 1.3295d0, 1.373d0 ,  1.395d0,             
     &  1.427d0 , 1.4595d0, 1.505d0 , 1.564d0 , 1.5995d0,  1.668d0,             
     &2*1.6955d0, 1.7365d0/                                                     
      data proptb /  1750.0d0, 225.0d0, 1850.0d0, 215.0d0, 1950.0d0,            
     &      205.0d0, 2050.0d0, 195.0d0, 2150.0d0, 185.0d0, 2250.0d0,
     &      175.0d0, 2350.0d0, 165.0d0, 2450.0d0, 155.0d0, 2550.0d0,            
     &      145.0d0, 2650.0d0, 135.0d0, 2750.0d0, 125.0d0, 2850.0d0,            
     &      115.0d0, 2950.0d0, 105.0d0, 3050.0d0,  95.0d0, 3150.0d0,            
     &       85.0d0, 3250.0d0,  75.0d0, 3350.0d0,  65.0d0, 3450.0d0,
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
     & 12400.d0,12550.d0,12950.d0,13850d0,14600d0,15750d0/           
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
c AGI                                                                           
      agi=c(2)-d(22)                                                
c The exclusion to add back is the federal year's.
      iexyr=int(d(101))
      if(law.le.1980)agi=agi+divexc(d,c,iexyr)
      if(law.ge.1982.and.law.le.1986) agi=agi+c(32)  
c     federal tax deduction is only for withholding and estimated               
c     tax payments; don't include credits for this reason                       
c     fedtax=max(0.,c(1)-c(64)+c(59)+c(58))                 
      fedtax=max(0.0d0,c(1)+c(59)+c(58))                         
      if(law.le.1989)agi=agi-fedtax
c EXEMP                       
c A dependent files as one single taxpayer for the deduction and
c personal exemption (2018 Form 140, lines 44-45). Only the latter
c ended in 2019. The extra HOH unit does not count on Worksheet II.
      filers=max(1d0,d(7))
      txp=filers
c A.R.S. 43-1023 (1992 ch. 290) excludes claimed taxpayers
c from the separate age exemption. Keep d(9) for property tax.
      senior=d(9)
      if(law.ge.1992.and.d(105).gt.0d0) senior=0d0
      if(mst.eq.4.or.mst.eq.7)txp = txp+1                                       
      nchild = int(d(8))
      if(d(105).gt.0d0.and.d(101).ge.2005d0) nchild=0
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
         exemp=(txp+nchild)*2100.+senior*1750.+d(10)*1500
      else if(law.ge.1993.and.law.le.1996) then                                 
         exemp=(txp+senior)*2100+nchild*2300.d0+d(10)*1500
      else if(law.ge.1997.and.law.le.2019) then                                 
c 2019+ repeal of dependent exemptions                                          
        exemp = txp*xmps(law)                                                   
        if((mst.eq.2.or.sep.eq.2).and.nchild.gt.0)                              
     &          exemp = txp*xmph(law)                                           
        exemp = exemp+senior*2100+d(10)*1500+nchild*2300.d0
      else if(law.ge.2020) then                                                 
c 2020+                                                                         
        exemp = senior*2100+d(10)*1500+nchild*2300.d0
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
      wide=mst.eq.2.or.mst.eq.4.or.mst.eq.7
      if(law.le.1989) then                                                      
         stded=twn(.1d0*fctr*agi,0.0d0,txp*500.d0*aif(law))                     
      else if(law.eq.2018.and.wide) then
c 2018 Form 140 line 44, joint and head of household.
         stded=10613d0
      else if(law.ge.1990.and.law.le.2018) then                                 
         stded = txp * std(law)                                                 
      else                                                                      
c Form 140 uses the federal basic HOH amount (A.R.S. 43-1041).
         stded = std(law)
         if(mst.eq.2) stded = 2.d0*std(law)
         if(mst.eq.4.or.mst.eq.7) stded = zbrack(3,law)
      endif                                                                     

      ag=max(0.0d0,c(2))                                                   
c what is the difference here between this & medical expenses--see 1992?        
      health = d(47)+d(48)+d(49)                                       
c A.R.S. 43-102(B): don't deduct Form 1040 line 10b twice.
c Option 79 can pair federal 2020 with another Arizona year.
      fedchr=0d0
      if(int(d(101)).eq.2020) fedchr=c(235)
      gift20=max(0d0,c(23)-fedchr)
      azitems=c(30)-min(c(23),fedchr)
      if(law.le.1990) then                                                      
        xitded = azitems+health-d(50)-c(20)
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
        xitded=azitems
c Under option 79 a pre-1977 federal return has no c(230).
c Its c(30) contains medical expenses only if it itemizes.
        fedmed=c(230)
        if(d(101).lt.1977d0.and.xitded.gt.0d0) fedmed=c(20)
c 2013-17 Form 140 Schedule A line 17 starts after the federal
c limit. Use federal AGI and only the items subject to Pease.
c Lines 1-6 restore the remaining medical costs below.
        if(in(law,2013,2017)) then
          subject=c(35)
c Option 79 can pair Arizona with a year missing the worksheet.
          if(.not.in(int(d(101)),1991,2017))
     &       subject=max(0d0,xitded-fedmed-c(236))
          call peaselimit(law,mstsurv(mst),c(2),subject,reduce,cap)
          xitded=max(0d0,xitded-reduce)
        else if(agi.gt.phas92.and.in(law,1991,2012)) then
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
c Schedule A lines 1-3 allow the costs missing from federal
c gross items, even on a federal standard deduction return.
        if(law.ge.2000) then
          xitded = xitded+max(0d0,health-fedmed)
        else if(law.ge.1994) then
          xitded = xitded+max(0d0,health-c(20))
        endif
      endif                                                                     
c state income tax is an allowable deduction after 1980                         
      aiflk=1.                                                                  
      if(law.ge.2015.and.law.le.2018) aiflk = aif15(law)                        
      if(law.le.2018) then                                                      
        deduc=max(stded,xitded)                                                 
      else
        charity=gift20
        deduc=max(stded+azgiftrate(law)*charity,xitded)
      endif
      taxinc=max(agi-deduc,0d0)
      filed=int(extnd(88)).eq.1.and.law.ge.2018
      tol=childtol(d,c,law,.false.,cgded)
      if(law.ge.2019) then
         taxinc=azti(agi-bump,deduc)
c Keep the default tax continuous when it feeds its own deduction.
c Otherwise two adjacent cents can alternate on successive passes.
         basis=taxinc
         if(.not.filed.and.deduc.eq.xitded.and.d(50).gt.0d0)
     &      basis=max(0d0,agi-bump-deduc)
      else if(filed) then
         taxinc=anint(max(0d0,taxinc-bump)+tol)
      endif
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
      else if(law.le.2022) then
        call azrates(law,wide,filed,basis,statax,rt)
      else
        rt=.025d0
        statax=rt*basis
      endif
c Keep an exact half cent on the high side for printed tax.
      if(law.ge.2019.and..not.filed.and.statax.gt.0d0)
     &   statax=rndup(100d0*statax)/100d0
      if(filed) statax=anint(statax)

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
c As on Form 140PTC from 2024, assume a sole filer with no
c dependents lives alone. The input has no co-residence field.
      if(d(7).eq.2.or.d(8).gt.0) more=1
      if(d(9).gt.0d0) then                                       
          do 20 i=1,21                                                          
             ptab(1,i)=proptb(1,i)
             if(more.eq.1) ptab(1,i)=2500d0+150d0*(i-1)
             if(law.le.1989) then                                               
                ptab(2,i)=proptb(2,i)*aif(law)                                  
             else                                                               
                ptab(2,i)=pr90tb(2,i)                                           
             endif                                                              
20        continue
c A.R.S. 43-1072 limits the credit to property tax paid.
          prtax=max(d51,.15*d(160))
c Alimony is in AGI, where household income starts (A.R.S.
c 43-1072(H)(6)(a)). azptc counts it from 2021.
          if(law.ge.2021) then
             hy=azptc(d,law)
          else
             other=max(0d0,d(21))
c A.R.S. 43-1072(I) excludes Arizona unemployment benefits.
c Assume Arizona paid all UI (82 includes spouse UI, 180).
             hy=max(0d0,d(159)-d(91)-d(82)+other)
          endif
          band=hy
          if(law.ge.1990) band=azband(hy,ptab(1,21),d)
          pcred=min(prtax,tablki(ptab,22,band,d))
      endif                                                                     
c renters credit; changes after 1989                                            
      if(law.le.1989)rcred=twn(rfrac(law)*d(160),0.0d0,rtab(law))            
c Arizona gross income precedes exemptions and the SS exclusion.
      fedagi=cleanfagi(d,c)
      if(law.ge.1990.and.law.le.1991) then
         if(.not.overcent(fedagi,25000d0))
     &      rcred=min(twn(rfrac(law)*d(160),0d0,rtab(law)),55d0)
      endif
      credit=max(pcred,rcred)                                                   

c Family income Credit since 1995 --  non-refundable                            
      nchild=d(8)
      if(d(105).gt.0d0.and.d(101).ge.2005d0) nchild=0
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
c A.R.S. 43-1073 tests gross income through 1997, then adjusted
c income before exemptions. Clean the dividend marker for all
c three credit thresholds, including PUF records.
      famagi=fedagi
      if(law.ge.1998) famagi=agi+exemp-bump
      if(law.ge.2019) then
         famagi=wcent(famagi,d)
         fedagi=wcent(fedagi,d)
         tol=0d0
      endif
      if(law.ge.1995.and.famagi.le.fagi+tol)
     &   famcr=min(famlim,(nchild+filers)*ex(law))
      ctc=0d0
      if(law.ge.2019) call azctc(d,law,fedagi,tol,ctc,nyoung,share)
      statax = max(0.0d0,statax-famcr-ctc)
c Credit For Increased Excise Taxes  2001+  refunadable                         
      excise = 0.                                                               
      if(law.ge.2001.and.d(105).lt.1.d0) then                                
        numb = int(d(7))                                                     
        if(mst.eq.4.or.mst.eq.7) numb = 2                                       
        if(fedagi.le.12500*numb+tol)
     &  excise = min(25.0d0*(d(7)+d(8)),100.0d0)
      endif                   
      credit = pcred+rcred+excise
         
      statax = statax-credit
c 2023 Laws ch. 147 sec. 3(A), (D), (E) and (N)(4). The rebate asks
c for a 2021 dependent credit, and $1 of tax after all credits in
c 2021, 2020 or 2019. This return's income and filing status stand
c in for those of each year, under that year's law.
      if((law.eq.2021.or.law.eq.2023).and.d(105).le.0) then
         due=0d0
         payout=0d0
         do iy=2021,2019,-1
c Use ages in year iy. Exclude later births where known. Otherwise
c assume the same dependents in every year.
            lag=law-iy
            newborn=0
            if(agevars) newborn=ndeplt(lag,d)
            nchild=int(d(8))-newborn
            if(lag.gt.0) nyoung=ndeplt(17+lag,d)-newborn
c Federal 2021 dep17 includes age 17, exactly under 17 in 2020.
            if(lag.eq.1.and.int(d(101)).eq.2021.and.depvars
     &         .and.has17) nyoung=numlt(17,d)
c Without a dependent this parent had another filing status.
            if(wide.and.mst.ne.2.and.nchild.le.0) exit
            stdiy=std(iy)
            if(mst.eq.2) stdiy=2d0*stdiy
            if(mst.eq.4.or.mst.eq.7) stdiy=zbrack(3,iy)
c Undo only known seniors who had not turned 65 yet.
            newer=count(d(205:206).ge.65d0.and.
     &                  d(205:206).lt.65d0+lag)
c Only line 10b can change Arizona's result between elections.
            trial=0
c Each earlier year has its own federal law (A.R.S. 43-105), below.
c The return itself stands for its own state year.
   30       shift=0d0
            ssmore=0d0
            gifts=c(23)
            items=xitded
            off10b=fedchr
            if(iy.ne.law) call lookback(iy)
            agiiy=agi-bump+shift+2100d0*min(senior,dble(newer))
            dediy=max(stdiy+.25d0*max(0d0,gifts-off10b),items)
c The dependent credit phases out on that year's federal AGI.
            fediy=wcent(fedagi+shift+ssmore,d)
            call azctc(d,iy,fediy,tol,x,k,share)
            ctciy=(100d0*nyoung+25d0*(nchild-nyoung))*share
            if(filed) ctciy=anint(ctciy)
c Count up to three dependents of 2021, youngest group first.
            if(iy.eq.2021.and.ctciy.gt.0d0)
     &         payout=100*min(3,nchild)+150*min(3,nchild,nyoung)
            tiiy=azti(agiiy,dediy)
            call azrates(iy,wide,filed,tiiy,taxiy,rtiy)
            if(filed) taxiy=anint(taxiy)

            if(mst.eq.2) fagi=fag98m(itwn(nchild,1,4))
            if(mst.eq.4.or.mst.eq.7) fagi=fag98h(itwn(nchild,1,5))
            famiy=0d0
            if(wcent(famagi+shift,d).le.fagi)
     &         famiy=min(famlim,(nchild+filers)*40d0)
            exciy=0d0
            if(fediy.le.12500*numb)
     &         exciy=min(25d0*(d(7)+nchild),100d0)
c A.R.S. 43-1072 also covers SSI recipients. TAXSIM has no
c SSI column, so it goes by age.
            pciy=merge(pcred,0d0,newer.lt.d(9))
            aziy=max(0d0,taxiy-solcrd-famiy-ctciy)
     &           -pciy-rcred-exciy
            if(trial.eq.1) then
               azstd=aziy
               totalstd=federal20()+azstd
               trial=2
               go to 30
            else if(trial.eq.2) then
               if(totalstd.le.federal20()+aziy) aziy=azstd
            endif
            due=max(due,aziy)
         enddo
         if(wcent(due,d).ge.1d0) rebate=rebatef(payout,law,2021,2023)
      endif
      statax=statax-rebate
      credit = credit + famcr + ctc+rebate
c Report clean Arizona AGI after using full precision for income.
      if(law.ge.2019) agi=wcent(agi-bump,d)
  
      contains

c Round taxable income once, including for the prior-year test.
      double precision function azti(income,deduction)
      implicit none
      double precision income,deduction,x,wdollar,wcent
      x=max(0d0,income-deduction)
      if(filed) then
         azti=wdollar(x,d)
      else
         azti=wcent(x,d)
      endif
      end function azti

c Price both elections with refundable credits. Use the sales
c tax estimate as in yearitems. Restore the caller's worksheets.
      double precision function federal20()
      implicit none
      double precision q(255),fed(255),saved(255),old(12)
      double precision fica(2),amt(3),cg(2),ct,earn,add,od
      logical idyears
      common/newshr/fed
      common/cficachg/fica
      common/alm/amt
      common/cgrt/cg
      common/fedctc/ct
      common/idworksheet/earn,idyears
      common/amtsepa/add
      common/alodc/od
      saved=fed
      old=[xndx,fica,amt,cg,ct,earn,add,od]
      q=d
      q(101)=2020
      q(4)=merge(-2d0,-1d0,trial.eq.1)
      q(50)=0d0
      q(9)=max(0d0,senior-newer)
      q(8)=nchild
      q(208)=nyoung
c Counts use the next wider band. They cannot identify later
c births or split a band at the earlier year's age cutoff.
      if(agevars.or.depvars) then
         q(207)=ndeplt(13+lag,d)-newborn
         q(225)=ndeplt(19+lag,d)-newborn
         q(203)=q(225)
         q(209)=q(8)-q(203)
      endif
      call nlaw(q,2020)
      federal20=fed(1)
      fed=saved
      xndx=old(1)
      fica=old(2:3)
      amt=old(4:6)
      cg=old(7:8)
      ct=old(9)
      earn=old(10)
      add=old(11)
      od=old(12)
      end function federal20

c An earlier year of the rebate test: what that year's federal law
c changes in AGI (shift, and ssmore for taxable social security,
c which Arizona leaves out), gifts, Schedule A (items) and line 10b.
      subroutine lookback(iy)
      implicit none
      integer iy,k
      logical itemize
      double precision q(255),v(255),old(2),ui,sui,uiex,exc,excstd,
     &base,cash,asset,fedstd,fedit,eblf,zbrack,rest,ssless
      double precision foasdi,femtx
      logical taxedss
      common/cficachg/foasdi,femtx
c Undo what federal 2020 left out: line 10b and unemployment.
      ui=c(78)
      if(int(d(101)).eq.2020) ui=d(82)
      sui=min(d(180),ui)
      shift=fedchr+ui-c(78)
c The Social Security base limits the self-employment tax.
      if(c(175).gt.0d0.and.extnd(87).le.0d0) then
         q=d
         old=[foasdi,femtx]
         call sstax(q,v,iy)
         foasdi=old(1)
         femtx=old(2)
         shift=shift+.5d0*(c(175)-v(175))
      endif
c Form 461 limits business losses from 2021. c(239) is the net.
      shift=shift+max(0d0,eblf(iy,d)-c(239))-c(226)
c The taxable part of social security moves with other income.
      taxedss=d(91).gt.0d0
      rest=c(2)-bump-c(79)+shift
      if(taxedss.and.abs(shift-(fedchr+ui-c(78))).gt.1d-9)
     &   ssmore=sstaxed(iy,rest)-c(79)
      base=c(2)-bump+shift+ssmore
c Undo the benefit reduction too when rebuilding from a
c federal standard return of 2020. Use marker-free AGI.
      if(taxedss.and.fedchr.gt.0d0) then
         base=rest+sstaxed(iy,rest)
         ssmore=base-cleanfagi(d,c)-shift
      endif

c 2020 excluded up to $10,200 of each spouse's unemployment if the
c rest of AGI, less line 10b, was below $150,000.
      exc=0d0
      excstd=0d0
      off10b=0d0
      ssless=0d0
      if(iy.eq.2020) then
         call stategifts(d,cash,asset)
         off10b=min(300d0/sep,max(0d0,cash))
c Line 10b also lowers taxable social security (line 6 of the 2020
c worksheet, section 86(b)(2)).
         if(taxedss) ssless=sstaxed(iy,rest)-sstaxed(iy,rest-off10b)
         uiex=min(sui,10200d0)+min(ui-sui,10200d0)
         if(base-ui.lt.150000d0-1d-6) exc=uiex
         if(base-ui-off10b-ssless.lt.150000d0-1d-6) excstd=uiex
      endif

      call yearitems(iy,base-exc)
      if(iy.ne.2020) return

c Line 10b is for a federal standard return. A federal return of
c 2020 has made its choice. For others option 51 can choose: 1 is
c standard, 2 is itemized, 3 and 4 take the larger deduction.
      k=merge(3,1,wide)
      if(mst.eq.2.or.mstsurv(mst).eq.5) k=2
      fedstd=zbrack(k,iy)+(senior-newer)*
     &   merge(1650d0,1300d0,k.ne.2.and.sep.eq.1)
      fedit=c(30)+items-xitded
      select case(int(extnd(51)))
      case(1)
         itemize=.false.
      case(2)
         itemize=.true.
      case(3:4)
         itemize=fedit.gt.fedstd
      case default
         if(off10b.gt.0d0.and.int(d(101)).ne.2020.and.
     &      payout.gt.0d0.and.wcent(due,d).lt.1d0) then
            if(trial.eq.0) trial=1
         endif
         itemize=trial.eq.2
      end select
      if(int(d(101)).eq.2020) itemize=c(26).gt.0d0
      if(itemize) then
         off10b=0d0
         shift=shift-exc
      else
c The limit on gifts keeps the income of an itemizer.
         shift=shift-excstd-off10b
         call yearitems(iy,base-excstd)
         items=items-min(gifts,off10b)
         ssmore=ssmore-ssless
      endif
      end subroutine lookback

c Taxable social security of year iy when the rest of AGI is rest.
      double precision function sstaxed(iy,rest)
      implicit none
      integer iy,jstat
      double precision rest,ssa,over,rate,filing
      ssa=max(0d0,d(91))
      call ssbenefits(iy,mst,ssa,rest+.5d0*ssa,
     &   filing(jstat(mst),25000.,32000.,25000.,0.),over,
     &   sstaxed,rate)
      end function sstaxed

c Gifts and Schedule A of an earlier year on that year's AGI, with
c its sales tax estimate. Real estate and sales tax stop at $10,000,
c the limit of 2018 to 2024.
      subroutine yearitems(iy,base)
      implicit none
      integer iy
      double precision base,cash,asset,salt,pc1,pc2,q(255),saletx
      double precision cnew,agi2
      common/newshr/cnew(255)
      call stategifts(d,cash,asset)
      if(iy.eq.2019) then
         call giftlimit(max(0d0,base),cash,asset,pc1,pc2)
      else
         call giftelect(max(0d0,base),cash,asset)
      endif
      gifts=cash+asset
      salt=c(215)
      if(in(int(d(101)),2018,2025).and.extnd(8).eq.0d0) then
         q=d
         q(8)=nchild
         agi2=cnew(2)
         cnew(2)=base+bump-ssmore
         salt=saletx(q,iy)
         cnew(2)=agi2
         salt=salt+d(51)
         salt=min(10000d0/sep,salt)
      endif
c Replace only gifts still in the current Arizona deduction.
      items=xitded-gift20-c(215)+gifts+salt
      end subroutine yearitems
      end subroutine aztax77

c Form 140 Tables X and Y. Use published cutoffs in both modes.
      subroutine azrates(law,wide,filed,income,tax,rt)
      implicit none
      integer law,j,k,n,rate(4),edge(3,2,2019:2022)
      integer adj(3,2,2019:2022)
      logical wide,filed
      double precision income,tax,rt,x
c Single/separate, then joint/head of household, for each year.
      data edge/26500,53000,159000, 53000,106000,318000,
     &          27272,54544,163632, 54544,109088,327263,
     &          27808,55615,166843, 55615,111229,333684,
     &          28653,0,0,          57305,0,0/
c 2019-20 subtract a constant from tax on the full amount.
c 2021-22 add the printed base to tax on the excess.
      data adj/-199,-639,-1163, -398,-1277,-2327,
     &         -205,-657,-1197, -409,-1315,-2394,
     &          720,1649,6287,   1440,3298,12574,
     &          731,0,0,         1461,0,0/
      j=merge(2,1,wide)
      n=3
      rate=[259,334,417,450]
      if(law.eq.2022) then
         n=1
         rate(1:2)=[255,298]
      endif
c Report the rate at actual income even when using a band.
      k=count(income.ge.edge(:n,j,law))
      rt=rate(k+1)/10000d0
      if(.not.filed) then
c Continuous marginal rates without rounded base amounts.
         tax=income*rate(1)
         do k=1,n
            tax=tax+max(0d0,income-edge(k,j,law))*
     &          (rate(k+1)-rate(k))
         enddo
         tax=tax/10000d0
         return
      endif
c Optional tables below $50,000. The first band starts at $20.
      x=income
      if(x.lt.50000d0) then
         x=50*int(x/50d0)+25
         if(income.lt.20d0) x=0d0
      endif
      k=count(x.gt.edge(:n,j,law))
      if(k.eq.0) then
         tax=x*rate(1)/10000d0
c The printed single columns depart from the midpoint here.
         if(.not.wide.and.(law.eq.2020.or.law.eq.2021)
     &      .and.x.eq.26575d0) tax=689d0
      else
         if(law.ge.2021) x=x-edge(k,j,law)
         tax=adj(k,j,law)+x*rate(k+1)/10000d0
      endif
      end

c A.R.S. 43-1073.01. Option 88 counts each started $1,000 once.
      subroutine azctc(d,law,fedagi,tol,ctc,nyoung,share)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c In 2021 dep17 includes age 17. Estimate the whole band as
c under 17 for the credit and rebate. Supply ages for age 17.
      nyoung=ndeplt(17,d)
      young=merge(125d0,100d0,law.ge.2026)
      amount=young*nyoung+25d0*(d(8)-nyoung)
      if(d(105).gt.0d0.and.d(101).ge.2005d0) amount=0d0
      excess=fedagi-200000d0*max(1d0,d(7))
      cents=anint(100d0*rndup(excess))
      if(int(extnd(88)).eq.1) excess=excess-tol
      steps=ceil(max(0d0,excess)/1000d0)
c A.R.S. 43-1073.01(C) ends even the smooth credit after $19,000,
c counted in whole cents.
      steps=min(steps,19d0)
      if(cents.gt.1.9d6) steps=20d0
      pct=max(0d0,100d0-5d0*steps)
      share=pct/100d0
      ctc=amount*pct/100d0
      if(int(extnd(88)).eq.1) ctc=anint(ctc)
      end

c Form 140PTC, 2021-25. ITR 12-1 counts current business losses
c in full. Include rents and S corporations once, with their signs.
c Only line D limits losses. Split the combined gain or loss equally
c on joint returns since the input does not identify the owner.
      double precision function azptc(d,law)
      implicit double precision(a-h,o-z)
      dimension d(255)
      cap=1500d0*max(1d0,d(7))
      sales=max(-cap,d(68)+d(70))
      business=d(17)+d(79)+sum(d(211:215))
c Keep other receipts as before, with alimony received (21).
c Exclude Social Security (91) and presumed Arizona UI (82).
      other=d(72)
c Form 140PTC excludes government relief, including transfers (41).
      if(law.le.2023) other=d(19)+d(23)
      azptc=max(0d0,d(11)+d(12)+d(14)+d(20)+other
     &          +max(0d0,d(21))
     &          +business+sales)
      end

c Household income for the property credit lookups. A.R.S. 43-1072
c gives the last band to income of "less than" $3,751 or $5,501, and
c the others start at a whole dollar too. Form 140PTC has no cents.
      double precision function azband(hy,top,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      azband=bandtop(hy,hy-eicdiv()/stflate(d),top,0d0,d)
      end

c Share of the gifts added to the standard deduction: Form 140,
c page 3, line 7C of each year. A.R.S. 43-1041(I) has another rule
c from 2026, not done here: option 79 keeps the 25% there.
      double precision function azgiftrate(law)
      implicit double precision(a-h,o-z)
      azgiftrate=.25d0
      if(law.eq.2022) azgiftrate=.27d0
      if(law.eq.2023) azgiftrate=.31d0
      if(law.eq.2024) azgiftrate=.33d0
      if(law.eq.2025) azgiftrate=.34d0
      end

      subroutine aztax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c A.R.S. 43-1022(22). Assume assets acquired after 2011.
c Form 140 excludes short-term gains and losses from the worksheet.
      cgfrac=0d0
      if(law.eq.2013) cgfrac=.10d0
      if(law.eq.2014) cgfrac=.20d0
      if(law.ge.2015) cgfrac=.25d0
      cgded=cgfrac*max(0d0,d(70))
c Remove the CSV mill before rounding. Under option 79 the federal
c year can predate the marker or already exclude it from AGI.
      bump=agimill(int(d(101)))
      if(law.le.2023) then
         call aztax77(d,c,statax,law,cgded,bump)
      else
         call aztax23(d,c,statax,law,cgded,bump)
      endif
      return
      end

      subroutine aztax23(d,c,statax,law,cgded,bump)
c 2024 from https://azdor.gov/sites/default/files/2024-01/ind_updates-2401.pdf                                  
      implicit double precision (A-H,O-Z)                 
      parameter(last=2025,las=1)                      
      integer sep                                                              
      logical in
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,famcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),tab(2,7)        
      dimension ptabs(2,22),ptabm(2,22)
      double precision azgiftrate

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

c statax projects in 2025 dollars and scales all outputs, including
c rt. Use actual state-year dollars for Form 140 amounts and steps.
      lawst=int(d(101))+int(extnd(79))
      flate=1d0
      if(lawst.gt.law) then
         lawf=lawst
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         flate=xndxa(lawf)/xndxa(law)
      endif
      fedagi=cleanfagi(d,c)
c A.R.S. 43-1022(34). Form 2441 expenses after the earnings
c test, before the federal dollar cap, less credit received.
      care=0d0
      if(lawst.ge.2026.and.sep.eq.1.and.nfedcare(d).gt.0) then
         allowed=c(53)
         if(extnd(73).gt.0d0)
     &      allowed=c(197)*max(0d0,1d0-extnd(57))
         care=max(0d0,c(254)-allowed)
      endif

c Exemptions
c Form 140 Worksheet II counts the filer even if claimed elsewhere.
      filers=max(1d0,d(7))
      nchild = int(d(8))
      if(d(105).gt.0d0.and.d(101).ge.2005d0) nchild=0
c Form 140 box 8 excludes seniors claimed on another return.
      senior=d(9)
      if(d(105).gt.0d0) senior=0d0
      exemp=(2100*senior+1500*d(1))/flate

c Worksheet II tests Arizona income before exemptions.
      famagi=c(2)-d(22)-c(79)-cgded-care-bump/flate
      agi=famagi-exemp
      tol=childtol(d,c,law,.false.,cgded+care)*flate

c A.R.S. 43-1041(H) follows the federal basic deduction.
      istat=1
      if(mst.eq.2) istat=2
      if(mst.eq.4.or.mst.eq.7) istat=3
      stded=zbrack(istat,lawst)/flate

c Arizona Schedule A, lines 1-3, uses federal Schedule A line 4
c even when the federal standard deduction is taken.
      health = d(47)+d(48)+d(49)                                       
      xitded = c(30)+max(0d0,health-c(230))
      fedchr=0d0
      if(int(d(101)).eq.2020) fedchr=min(c(23),c(235))
      xitded=xitded-fedchr

c Exclude federal line 10b from the standard increase too.
      gift20=c(23)-fedchr
      deduc=max(stded+azgiftrate(lawst)*gift20,xitded)
      if(in(law,2025,2028)) then 
         addsen=c(221)
      else
         addsen=0
      endif                               
      taxinc=max(agi-deduc-addsen,0.0d0)
      rt=.025d0/flate
      statax=.025d0*taxinc
      if(int(extnd(88)).eq.1) then
         taxable=anint(taxinc*flate+tol)
         taxinc=taxable/flate
         statax=anint(taxable/40d0)/flate
      endif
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
c A.R.S. 43-1072 limits the credit to property tax paid.
          prtax=max(d51,.15*d(160))
          if(lawst.le.2025) then
             hy=azptc(d,law)
          else
c Project lines F and G with signed rents and S corporation income.
             hy=d(11)+d(12)+d(14)+d(79)+d(213)+d(17)+
     &          d(211)+d(212)+d(20)+d(72)
          endif
          if(d(7).eq.2.or.d(8).gt.0) then 
             band=azband(hy,ptabm(1,21),d)
             pcred=min(prtax,tablki(ptabm,22,band,d))
          else
             band=azband(hy,ptabs(1,21),d)
             pcred=min(prtax,tablki(ptabs,22,band,d))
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
      if(famagi*flate.le.fagi+tol)
     &   famcr=min(famlim,(nchild+filers)*40)/flate

      call azctc(d,lawst,fedagi*flate,tol,ctc,nyoung,share)
      ctc=ctc/flate
      statax = max(0.0d0,statax-famcr-ctc)

c Credit For Increased Excise Taxes  2001+  refunadable                         
      excise = 0.
      numb = int(d(7))                                                     
      if(mst.eq.4.or.mst.eq.7) numb = 2                                       
      if(d(105).lt.1d0.and.fedagi*flate.le.12500*numb+tol) then
         excise=min(25d0*(d(7)+d(8)),100d0)/flate
      endif
      credit = pcred+rcred+excise
      statax = statax-credit

      if(d(105).gt.0.and.statax.ge.1) then
         rebate=ndeplt(17,d)*250+100*(d(8)-ndeplt(17,d))
         rebate=rebatef(rebate,law,2021,2023)
      endif
      statax=statax-rebate
      credit = credit + famcr + ctc+rebate
      return                                                                    
      end                                                                       
