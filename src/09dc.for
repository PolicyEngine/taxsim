                                                      
      subroutine dctax77(d,c, statax,law)
c guessed bbrack,crmaxd,prlim,xmp,crmaxd,amaxd,prop,pagi,prlim
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026,las=2)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in
      common/mrhc/mrh
      common/xcom/xa(55)
      common/times/zitem,ptax,txrate,h                                          
      dimension prop1(2,7), prop2(2,5), xmp(1977:last)                          
c  ylowj,ylows,ylowh through 2017(2018+ Low Income tax crd eliminated)          
      dimension ylowj(0:4,1987:2017),xtra(1987:2017)                            
      dimension ylows(0:2,1987:2017), ylowh(0:2,1987:2017)                      
      dimension d(255),c(255),aif92(1992:2012)                          
      dimension tab77(2,10), tab87(2,3), tab88(2,3)                             
     &,tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab12(2,4)        
     &,tab15(2,5),tab16(2,6),tab22(2,7)                                                    
      dimension crmaxd(2015:last),amaxd(2015:last),ymaxd(2015:last), 
     & dyd(2015:last)                                                           
      dimension prop(2014:last),pagi(2014:last),prlim(2014:last)                
      dimension bbrack(3,2018:last),zbrmin(2018:last)                           
      integer dx2,sep                                                           
      dimension reic(2000:last)
      dimension zbrmindep(2018:last)
      dimension pcreda(5,2019:last)
      data pcreda/
     9 24999,51999,55000,75000,1200,
     & 24999,51999,55000,75000,1200,
     1 24999,51999,56200,76700,1225,
     2 24999,51999,57600,78500,1250,
     3 24999,51999,61300,83700,1325,
     4 24999,51999,63900,87100,1375,
     5 24999,51999,66000,90000,1425,
     6 24999,51999,66000,90000,1425/
c dctax77 runs only for law<=2023; its 2026 entries repeat 2025
      data zbrmindep/7*350d0,2*450d0/
c      dimension astd(2018:2025)
c      data astd/65,70,64,64,64,62,65,64/

      dimension chcrklim(2,2018:last)
      data chcrklim/
     8  1000,750000, 1000,150000,
     &  1010,151900, 1020,153400,
     2  1020,157200, 1115,167400, 
     4  1160,174300, 1200,180100, 1200,180100/

                      
      data reic/
     & .1d0,4*.25d0,3*.35d0,7*.4d0,7*.4d0,2*.7d0,.85d0,
     5 2*1.00d0/
      data crmaxd 
     & /503.d0,506.d0,510.d0,519.d0,529.d0,538.d0,1502.d0,560.d0,
     3 600,632d0,2*649d0/         
c amaxd,ymaxd guessed for 2025
      data amaxd/24040.d0,24254.d0, 24630.d0,24982.d0,25477.d0,25833.d0,        
     & 37455.d0,27136.d0,28963,3*30019d0/                                                                
      data ymaxd/18111.d0,18292.d0, 18622.d0,18862.d0,19239.d0,19489.d0,        
     & 19743.d0,20532.d0,21888,3*22566d0/                                                                
      data dyd /
     & 2*3400.d0,3450.d0,3500.d0,3600.d0,3650.d0,10000.d0,10300.d0,
     3 11000d0,11600d0,2*11950d0/             
      data bbrack/1600.d0,1300.d0,1600.d0, 1650.d0,1300.d0,1650.d0,             
     &            1650.d0,1300.d0,1650.d0, 1700.d0,1350.d0,1700.d0,
     2            1750.d0,1400.d0,1750.d0, 1850.d0,1500.d0,1850.d0,
     4            1950.d0,1550.d0,1950.d0, 2000.d0,1600.d0,2000.d0,
     6            2000.d0,1600.d0,2000.d0/
      data zbrmin/1050.d0,3*1100.d0,1150.d0,1250d0,1270d0,2*1350d0/
c prop, and pagi need correcting for 2022+                                            
c Schedule H Homeowner and Renter Property Tax Credit          
c 2025 values guessed                         
      data prop/2*40000.d0,50000.d0,50500.d0,51000.d0,55000.d0,55700.d0,        
     1            56200d0,57600d0,57600d0,3*63900d0/                                                     
      data pagi  /3*60000.d0,61900.d0,62600.d0,75000.d0,75900.d0,               
     1            76700.d0,78600.d0,78600,3*87100d0/                             
      data prlim  
     4 /3*1000.d0,2*1025.d0,2*1200.d0,1225.d0,1250.d0,1325d0,3*1375d0/
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     & 4000.0d0,  5.0d0,                                                        
     &  5000.0d0, 6.0d0, 10000.0d0, 7.0d0, 13000.0d0, 8.0d0, 17000.0d0,         
     & 9.0d0, 25000.0d0, 10.0d0,                                                
     &  1.e20, 11.0d0/                                                          
  

      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 9.50d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20, 9.50d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.30d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.00d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20, 8.70d0/           
      data tab07/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20, 8.50d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        
      data aif92/                                                               
     &   1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.212d0,             
     &   1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.395d0,             
     &   1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.668d0,             
     & 2*1.6955d0, 1.7365d0/                                                    
c 2018+ personal exemptions eliminated                                          
      data xmp/                                                                 
     &   10*750.0d0,  885.0d0, 1025.0d0, 1160.0d0, 1270.0d0,15*1370.0d0,        
     &   2*1500.0d0,6*1675.d0, 1725.0d0, 3*1775.0d0,7*0.d0,las*0.d0/                     
      data prop1 /                                                              
     &    3000.0d0, .015d0, 5000.0d0, .02d0 ,  7000.0d0, .025d0,                
     &   10000.0d0, .030d0,15000.0d0, .035d0, 20000.0d0, .040d0,                
     &       1.e20,1.0d0/                                                       
      data prop2 /                                                              
     &    5000.0d0, .010d0, 10000.0d0, .015d0, 15000.0d0,.020d0,                
     &   20000.0d0, .025d0,     1.e20,1.0d0/                                    
c     starting points for low income credit                                     
c low income credit numbers for 1998 are only guessed                           
c 2018+ low income credit is eliminated                                         
      data ylowj/                                                               
     & 227.4d0,284.7d0,267.6d0,250.5d0,233.40d0,293.0d0,266.0d0,                
     & 242.0d0,215.0d0,191.0d0,293.0d0,260.0d0,227.0d0,194.0d0,                 
     & 158.0d0,302.0d0,263.0d0,227.0d0,191.0d0,152.0d0,                         
     & 317.0d0,272.0d0,230.0d0,188.0d0,143.0d0,353.0d0,311.0d0,                 
     & 272.0d0,233.0d0,191.0d0,371.0d0,329.0d0,290.0d0,251.0d0,                 
     & 209.0d0,392.0d0,353.0d0,317.0d0,281.0d0,242.0d0,410.0d0,                 
     & 371.0d0,335.0d0,299.0d0,260.0d0,425.0d0,389.0d0,356.0d0,                 
     & 323.0d0,287.0d0,449.0d0,413.0d0,380.0d0,347.0d0,311.0d0,                 
     &           455.0d0,  430.0d0,   397.0d0,  366.0d0,  332.0d0,              
     &           479.0d0,  446.0d0,   415.0d0,  386.0d0,  353.0d0,              
     &           411.0d0,  384.0d0,   359.0d0,  334.0d0,  306.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           626.0d0,  596.0d0,   569.0d0,  543.0d0,  513.0d0,              
     &           550.0d0,  515.0d0,   480.0d0,  447.0d0,  424.0d0,              
     &           520.0d0,  493.0d0,   466.0d0,  439.0d0,  412.0d0,              
     &           435.0d0,  397.0d0,   373.0d0,  347.0d0,  323.0d0,              
     &           481.0d0,  447.0d0,   412.0d0,  386.0d0,  363.0d0,              
     &           483.0d0,  447.0d0,   414.0d0,  385.0d0,  363.0d0,              
     &           495.0d0,  459.0d0,   426.0d0,  393.0d0,  371.0d0,              
     &           531.0d0,  498.0d0,   468.0d0,  435.0d0,  405.0d0,              
     &           555.0d0,  525.0d0,   498.0d0,  468.0d0,  441.0d0,              
     &           355.0d0,  321.0d0,   301.0d0,  279.0d0,  258.0d0,              
     &           349.0d0,  327.0d0,   307.0d0,  285.0d0,  265.0d0,              
     &           353.0d0,  331.0d0,   311.0d0,  289.0d0,  269.0d0,              
     &           279.0d0,  259.0d0,   237.0d0,  217.0d0,  195.0d0/              
                                                                                
      data ylows/93.30d0,112.8d0,104.70d0,116.0d0,101.0d0, 83.0d0,              
     & 116.0d0, 92.00d0,  68.0d0,  122.0d0,  95.0d0,  65.0d0,                   
     & 131.0d0, 101.0d0,  68.0d0,  152.0d0, 125.0d0,  95.0d0,                   
     & 161.0d0, 134.0d0, 104.0d0,  173.0d0, 149.0d0, 122.0d0,                   
     & 182.0d0, 158.0d0, 131.0d0,  191.0d0, 170.0d0, 146.0d0,                   
     & 206.0d0, 185.0d0, 161.0d0,  211.0d0, 181.0d0, 164.0d0,                   
     & 221.0d0, 203.0d0, 182.0d0,  191.0d0, 179.0d0, 164.0d0,                   
     & 204.0d0, 191.0d0, 176.0d0,  204.0d0, 191.0d0, 176.0d0,                   
     & 221.0d0, 211.0d0, 199.0d0,  221.0d0, 211.0d0, 199.0d0,                   
     & 241.0d0, 236.0d0, 229.0d0,  201.0d0, 190.0d0, 179.0d0,                   
     & 183.0d0, 182.0d0, 174.0d0,  131.0d0, 119.0d0, 105.0d0,                   
     & 148.0d0, 137.0d0, 126.0d0,  147.0d0, 137.0d0, 125.0d0,                   
     & 151.0d0, 141.0d0, 129.0d0,  163.0d0, 155.0d0, 145.0d0,                   
     & 169.0d0, 163.0d0, 155.0d0,  171.0d0, 165.0d0, 157.00d0,                  
     & 133.0d0, 125.0d0, 115.0d0,  133.0d0, 127.0d0, 117.0d0,                   
     & 119.0d0, 111.0d0, 101.0d0/                                               
      data ylowh/40.2d0,143.7d0,135.6d0,140.0d0,122.0d0,107.0d0,                
     & 134.0d0, 110.0d0, 86.0d0,  137.0d0, 107.0d0,  80.0d0,                    
     & 146.0d0, 113.0d0, 83.0d0,  170.0d0, 140.0d0, 113.0d0,                    
     & 185.0d0, 155.0d0,128.0d0,  200.0d0, 173.0d0, 149.0d0,                    
     & 212.0d0, 185.0d0,161.0d0,  224.0d0, 200.0d0, 179.0d0,                    
     & 239.0d0, 215.0d0,194.0d0,  248.0d0, 218.0d0, 200.0d0,                    
     & 263.0d0, 242.0d0,224.0d0,  226.0d0, 211.0d0, 199.0d0,                    
     & 241.0d0, 226.0d0,214.0d0,  241.0d0, 226.0d0, 214.0d0,                    
     & 266.0d0, 254.0d0,244.0d0,  266.0d0, 254.0d0, 244.0d0,                    
     & 289.0d0, 281.0d0,276.0d0,  242.0d0, 231.0d0, 219.0d0,                    
     & 230.0d0, 222.0d0,214.0d0,  167.0d0, 153.0d0, 141.0d0,                    
     & 187.0d0, 176.0d0,165.0d0,  189.0d0, 177.0d0, 167.0d0,                    
     & 195.0d0, 183.0d0,173.0d0,  207.0d0, 197.0d0, 189.0d0,                    
     & 217.0d0, 209.0d0,203.0d0,  219.0d0, 211.0d0, 205.0d0,                    
     & 129.0d0, 119.0d0,111.0d0,  133.0d0, 123.0d0, 115.0d0,                    
     &  83.0d0,  73.0d0, 65.0d0/                                                
c ylowrt for 1989 should be 51                                                  
      data xtra/ 60.9d0,   54.0d0,   51.0d0,  45.0d0, 48.0d0, 57.0d0,           
     &           57.0d0,   63.0d0,   69.0d0,  72.0d0, 78.0d0, 85.0d0,           
     &           86.0d0,   84.0d0, 2*77.0d0,2*85.0d0, 93.0d0, 81.0d0,           
     &         114.0d0,2*119.0d0,2*120.0d0,126.0d0,3*109.0d0,2*92.0d0/          
c disqualified income limit for the eitc                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      

C  AGI                                  
      addit=0
      subtra=0                                        
      if(law.le.1981) then                                                      
        addit=divexc(d,c,law)+c(12)+c(14)+d(30)            
        subtra=c(78)+d(22)+d(26)                                     
        agi=c(2)+addit-subtra                                              
      else                                                                      
        agi=c(2)-d(22)                                                  
        if(law.ge.1982.and.law.le.1986) agi = agi + c(32)                  
        if(law.ge.1984)agi=agi-c(79)  
c  government employee pension exclusion                                        
c (TaxSim does not use this exclusion if a pension is                           
c  specifically from government)                                                
c     if(law.ge.1986) agi = agi - min(3000.*d(9),d(72)+d(20))          
      endif                                                                     
c For 2021+ unemployment provided by the federal government/DC/any other state, 
c are excluded in the computation of District gross income.                     
      if(law.ge.2021) agi = agi - c(78)
c  Standard Deduction                                                           
      if(law.le.1981) then                                                      
        stded = twn(.1d0*agi,0.0d0,1000.d0/sep)                                 
      else if(law.ge.1982.and.law.le.1986) then                                 
        stded = 1000.d0/sep                                                     
      else if(law.ge.1987.and.law.le.2005) then                                 
        stded = 2000.d0/sep                                                     
      else if(law.eq.2006.or.law.eq.2007) then                                  
        stded = 2500.d0/sep                                                     
      else if(law.eq.2008.or.law.eq.2009) then                                  
        stded = 4000.d0/sep + min(d(51),d(7)*500.)                        
      else if(law.ge.2010.and.law.le.2012) then                                 
        stded = 4000.d0/sep                                                     
      else if(law.eq.2013) then                                                 
        stded = 4100.d0/sep                                                     
      else if(law.eq.2014) then                                                 
        stded = 4150.d0/sep                                                     
      else if(law.ge.2015.and.law.le.2016) then                                 
        if(mst.eq.2.or.mst.eq.5) then                                           
          stded = 8350.                                                         
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 6500.                                                         
        else                                                                    
          stded = 5200.                                                         
        endif                                                                   
      else if(law.eq.2017) then                                                 
        if(mst.eq.2.or.mst.eq.5) then                                           
          stded = 10275.                                                        
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 7800.                                                         
        else                                                                    
          stded = 5650.                                                         
        endif                                                                   
      else if(law.ge.2018) then
        blind=0
        if(d(205).ge.65)blind=blind+1
        if(d(206).ge.65)blind=blind+1                                                 
        stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
        if(d(105).gt.0) then                                                 
c   stded calculations for dependent returns                                    
           earnkd = d(11)+max(0.0d0,d(17)-d(124))
           earnkd = earnkd + xbrmindep                                             
           stded = min(stded,max(zbrmin(law),earnkd))                           
        endif                                                                   
      endif                                                                     
      deduc = stded                                                             
c  Itemized Deductions                                                          
      xitded = 0.                                                               
      if(c(26).gt.0..and.c(30).gt.0) then                             
       if(law.le.1981) then                                                     
        xitded=c(24)-max(c(23)-.15*max(agi,0.0d0),0.0d0)              
     &   -d(60)-d(65)                                                     
       else if (law.ge.1982.and.law.le.2017) then                               
        xitded=max(0.0d0,c(24)-d(50)*c(24)/c(30))             
       else if (law.ge.2018) then                                               
        sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                    
        xitded = c(30) - min(d(50),sttax - (d(51)+d(54)))         
       endif                                                                    
c allowable itemized deductions for agi>200k/sep                                
       if(agi.gt.200000.d0/sep) then                                            
          excess = agi-200000.d0/sep                                            
          casu = max(0.0d0,d(61)-100.)                                       
          casu = max(0.0d0,casu-.1*agi)                                         
          xitded = c(20)+casu+                                             
     &    max(0.d0,xitded-c(20)-casu-.05*excess)                           
       endif                                                                    
       deduc = xitded                                                           
      endif                                                                     
c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
c  Exemptions                                                                   
c  exemptions equal to exemptions of irs code with modifications                
      amnt=xmp(law)                                                             
      exemp=(d(7)+d(8)+d(9)+d(10))*amnt 
      if(mst.eq.4.or.mst.eq.7)exemp= exemp+ amnt                                
      if(d(105).gt.0) exemp = 0.d0                                           
c 2015-2017 Exemption phaseout                                                  
      if(law.ge.2015.and.law.le.2017) then                                      
         exmphl = 150000.                                                       
         ratio = 0.                                                             
         if(agi.gt.275000.d0) ratio = 1.                                        
         if(agi.gt.exmphl.and.agi.le.275000.d0)                                 
     &      ratio = min(1.0d0,.02*max(0.0d0,agi-exmphl)/(2500.d0/sep))          
         amphs =  ratio * exemp                                                 
         exemp = exemp - amphs                                                  
      endif                    
c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
      if(law.le.1986) then                                                      
        call look(tab77,taxinc,10,n,statax,1.0d0,0.0d0,rt,d)                 
      else if(law.eq.1987) then                                                 
        call look(tab87,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1988.and.law.le.1999) then                                 
        call look(tab88,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2000) then                                                 
        call look(tab00,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2001.and.law.le.2004) then                                 
        call look(tab01,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2005) then                                                 
        call look(tab05,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2006) then                                                 
        call look(tab06,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2007.and.law.le.2011) then                                 
        call look(tab07,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2012.and.law.le.2014) then                                 
        call look(tab12,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2015) then                                                 
        call look(tab15,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2016.and.law.le.2021) then                                                 
        call look(tab16,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
      else if(law.ge.2022) then
        call look(tab22,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)
      endif      
      if(mst.eq.2.and.agi.gt.0) then
         if(law.ge.2021) then 
            pui=d(82)-d(180)
            sui=d(180)                                            
         else
            pui=0
            sui=0
         endif
         call splitagi(agi+d(82)-c(78),pui,sui,d,c,agih,agiw)
c         agih=agih-xa(35)
c         agiw=agiw-xa(36)
         dedex=deduc+exemp
c         dedexh=min(agih,.5*dedex)
c         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih,agiw,dedex,taxinh,taxinw)
c         wloss=min(0d0,agiw-dedexw)
c         hloss=min(0d0,agih-dedexh)
c         taxinh=agih-dedexh+hloss-xa(34)
c         taxinw=agiw-dedexw+wloss-xa(35)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call dcstax(law,taxinh,taxinw,taxbc,d)
         statax = min(statax,taxbc)
      if(int(extnd(30)).eq.109) then 
         write(*,*)'xd0',int(agih),int(agiw)
         write(*,*)'xd1',int(dedexh),int(dedexw)
         write(*,*)'xd2',int(wloss),int(hloss)
         write(*,*)'xd3',int(taxinh),int(taxinw)
         write(*,*)'xd4',int(taxbc),int(statax)
      endif
      else
         dedex=0d0
         hloss=0d0
         wloss=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      taxbc=statax
     
c  Credits                                                                      
      credit = 0.                                                               
c  Credit for D.C. campaign contributions through 1988                          
      polcr=0.                                                                  
      if(law.le.1982) then                                                      
        polcr=twn(.5d0*c(25),0.0d0,25.d0*d(7))                          
      elseif(law.ge.1983.and.law.le.1988) then                                  
        polcr=twn(.5d0*c(25),0.0d0,50.d0*d(7))                          
      endif                                                                     
c  Credit for child care expenses 6% of employment related expenses             
c  for years ..-1980,                                                           
c  30% of the credit allowed on the Federal form for 1981-1988                  
c  32% of the credit allowed on the Federal form for 1989-1999                  
      chcr = 0.                                                                 
c  if(law.le.1981) chcr = .06*c(76)                                        
      if(law.ge.1982.and.law.le.1988) then                                      
         chcr = c(176)*.3                                                  
      else                                                                      
         chcr = c(176)*.32                                                 
      endif

c  Credit for Keep Child Care Affordable
      if(law.ge.2018) then
         if(taxinc.lt.chcrklim(2,law)) then
            chcrkca=min(chcrklim(1,law)*numlt(4,d),d(64))
         else
            chcrkca=0d0
         endif
         chcr=min(taxbc,chcr)+chcrkca
      endif
                        
c  refund credit  property tax credit                                           
      pcred = 0.                                                                
      ptax = 0.                                                                 
      nqu = 0                                                                   
      if(d(9)+d(10).gt.0.d0) nqu = 1                                      
      if(law.le.2013.and.hy.le.20000) then                                      
           ptax=max(.15*d(160),d(51))                                     
           if(nqu.gt.0) then                                                    
c          pcred=max(0.0d0,                                                     
c     &     (ptax-tablki(prop2,5,hy,d)*hy))                                  
c to avoid notches we interpolate % of household income                         
             pcred = max(0.0d0,ptax - hy*(1 + hy/20000)/100)                    
           else if(nqu.eq.0) then                                               
             pcred = max(0.0d0,ptax - hy*(1.5 + hy/8000)/100)                   
             if(hy.lt.3000.d0) then                                             
               pcred=.95*pcred                                                  
             else                                                               
               pcred=.75*pcred                                                  
             endif                                                              
           endif                                                                
           pcred = min(750.0d0,pcred)                                           
      else if(law.ge.2014) then                                                 
           nqu = 0
           if(max(d(205),d(206)).ge.70) nqu = 1
           ptax=d(51)+0.2*d(160)
           agix = max(0.0d0,c(2)) - 0.0015d0
           pagix = pagi(law)
           if((nqu.eq.1.and.agix.le.pagix).or.
     &        (nqu.eq.0.and.agix.le.25000.0d0))
     &          pcred = max(0.0d0,ptax - .03*agix)
           if(nqu.eq.0) then
              if(law.le.2018) then
                 if(agix.le.prop(law))pcred = max(0.0d0,ptax - .04*agix)
                 pcred = min(prlim(law),pcred)
              else
                 if(max(d(205),d(206)).ge.70) then 
                    if(agi.le.pcreda(4,law)) pcred=ptax-.03*agix
                 else
                    if(agi.le.pcreda(1,law)) then 
                       pcred=ptax-.03*agix
                    elseif(agi.le.pcreda(2,law)) then 
                       pcred=ptax-.04*agix
                    elseif(agi.le.pcreda(3,law)) then
                       pcred=ptax-.05*agix
                    else
                       pcred=0
                    endif
                 endif
              endif
           endif                                         
           pcred=max(0d0,min(pcred,pcreda(5,law)))
      endif
c if you are under 65 and not climed as a dependent on another return,          
c you are eligible for pcred                                                    
      if(d(9).lt.1.d0.and.d(105).gt.0.d0) pcred = 0.d0                    
c  low income tax credit in DC 1987-2017                                        
      ycr = 0.                                                                  
c tapenade - can eq be le?                                                      
c      if(c(52).eq.0.and.(law.ge.1987.and.law.le.2017)                     
c     &                             .and.d(105).lt.1) then                   
      if(c(52).le.0.and.(law.ge.1987.and.law.le.2017)                      
     &                             .and.d(105).lt.1) then                    
        allow = d(8)+d(10)+d(9)                                        
        dx2 = int(d(9)+d(10))                                             
        if(mst.ne.2) dx2 = int(min(d(9)+d(10),2.0d0))                     
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then                               
          ycr = ylowj(dx2,law)/sep                                              
          ycr = ycr + xtra(law)*allow                                           
        else if(mst.eq.1) then                                                  
c  Low Income Credit for Single Taxpayers                                       
          ycr = ylows(dx2,law) + xtra(law)*allow                                
        else                                                                    
          ycr = ylowh(dx2,law) + xtra(law)*allow                                
        endif                                                                   
c tapenade eq should be le??                                                    
c      else if(c(52).eq.0.and.(law.ge.1987.and.law.le.2017)                
c     &.and.c(3)-stded.gt.0.and.d(105).gt.0) then                       
      else if(c(52).le.0.and.(law.ge.1987.and.law.le.2017)                 
     &.and.c(3)-stded.gt.0.and.d(105).gt.0) then                        
       if(law.eq.1987) then                                                     
        call look(tab87,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.1988.and.law.le.1999) then                                
        call look(tab88,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.2000) then                                                
        call look(tab00,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.2001.and.law.le.2004) then                                
        call look(tab01,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2005) then                                                
        call look(tab05,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2006) then                                                
        call look(tab06,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2007.and.law.le.2011) then                                
        call look(tab07,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2012.and.law.le.2014) then                                
        call look(tab12,c(3)-stded,4,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2015) then                                                
        call look(tab15,c(3)-stded,5,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2016.and.law.le.2021) then                                
        call look(tab16,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       else if(law.ge.2022) then
        call look(tab22,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       endif                                                                    
c Calculation of eligibility of the low income credit:                          
c the credit is not allowable if federal agi exceeds                            
c the federal minimum income requirements                                       
       if(c(2).gt.c(3) + exem(law)*d(7)) ycr = 0.                  
      endif 
      credit = credit + chcr + polcr                                            
      statax=max(0.0d0,statax-credit)
      stat1 =max(0.0d0,statax-ycr)
c New in 2000 + earned income credit                                            
      earncr = 0                                                                
      earned = c(37)
      agimax = max(earned,c(2))                                            

      if(in(law,2000,2014)) then
         earncr=reic(law)*c(59)
      elseif(law.ge.2015) then
         if(d(8).gt.0d0) earncr=reic(law)*c(59)
      endif 
c 2015+ special rule for childless people 
      if(law.ge.2015.and.d(8).eq.0.d0) then                                  
         am = amaxd(law)                                                        
         cr = crmaxd(law)                                                       
         ym = ymaxd(law)
         if(agimax.le.am) then 
            if(in(law,2015,2020)) then
               earncr=min(cr,.0765*earned)-.0848*max(0.0d0,agimax-ym)         
            else if(law.eq.2021) then                                               
               earncr=min(cr,.1530*earned)-.0848*max(0.0d0,agimax-ym)          
            elseif(law.ge.2022) then 
               earncr=min(cr,.0765*earned)-.0848*max(0.0d0,agimax-ym)        
            endif
         endif

c disqy is c(179) from fed18c.for but dc is different according to TA                                          
         dylim = dyd(law)                                                       
         disqy=c(179)-d(20)-d(72)
         if(disqy.ge.dylim) earncr = 0.
         if(d(105).gt.0) earncr = 0.
         if(sep.eq.2) earncr = 0.   
c         if(law.ne.2021.and.d(9).ge.d(7)) earncr = 0.                     
c Childless people younger than 25 y.o. are not eligible for the EITC           
c n205 -- the age of the older taxpayer                                         
c n206 -- the age of the younger taxpayer                                       
         n205 = int(d(205))                                                  
         n206 = int(d(206))                                                  
        if(law.ne.2021) then 
           if(n205.lt.25.and.n205.gt.0) earncr=0
           if(n205.ge.65.and.n206.lt.25.and.n206.gt.0) earncr = 0 
           if(int(d(7)).eq.1.and.n205.ge.65) earncr=0
           if(int(d(7)).eq.2.and.n206.ge.65) earncr=0
        else
           if(n205.lt.19.and.n205.gt.0) earncr=0
           if(n206.lt.19.and.n206.gt.0) earncr=0
        endif
      endif     
      stat2 = statax - earncr
c Taxpayer may not claim both the Low Income Credit and the EITC.               
      if(stat1.le.stat2) then                                                  
         statax=stat1 
         credit=credit+ycr+pcred            
      else           
         statax=stat2 
         credit=credit+earncr+pcred
      endif                        
c  Property tax credit is a refund
      statax = statax - pcred   
      return                                                                    
      end                                                                       
      subroutine dcstax(law,taxyh,taxyw,tax,d)         
      implicit double precision (A-H,O-Z)
      logical in
      dimension tab77(2,10),tab87(2,3),tab88(2,3),tab08(2,3),tab12(2,4),        
     &tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab15(2,5),        
     &d(255),tab16(2,6),tab22(2,7)                                                      
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     &              4000.0d0, 5.0d0,  5000.0d0, 6.0d0, 10000.0d0, 7.0d0,        
     &             13000.0d0, 8.0d0, 17000.0d0, 9.0d0, 25000.0d0,10.0d0,        
     &                 1.e20,11.0d0/                                            
      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20,  9.5d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20,  9.5d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.3d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.0d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20,  8.7d0/           
      data tab07/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20,  8.5d0/           
      data tab08/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20,  8.5d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/        
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      if(law.le.1986) then                                                      
            call look2(tab77,taxyh,10,n,taxh,1.0d0,0.0d0,rt,d)               
            call look2(tab77,taxyw,10,n,taxw,1.0d0,0.0d0,rt,d)               
      else if(law.eq.1987) then                                                 
            call look2(tab87,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab87,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.ge.1988.and.law.le.1999) then                                 
            call look2(tab88,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab88,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.eq.2000) then                                                 
            call look2(tab00,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab00,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2001.and.law.le.2004) then                                 
            call look2(tab01,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab01,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.eq.2005) then                                                 
            call look2(tab05,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab05,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.eq.2006) then                                                 
            call look2(tab06,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab06,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.eq.2007) then                                                 
            call look2(tab07,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab07,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2008.and.law.le.2011) then                                 
            call look2(tab08,taxyh,3,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab08,taxyw,3,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2012.and.law.le.2014) then                                 
            call look2(tab12,taxyh,4,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab12,taxyw,4,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.eq.2015) then                                                 
            call look2(tab15,taxyh,5,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab15,taxyw,5,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(in(law,2016,2021)) then                                                 
            call look2(tab16,taxyh,6,n,taxh,1.0d0,0.0d0,rt,d)
            call look2(tab16,taxyw,6,n,taxw,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2022) then
            call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rt,d)                
            call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rt,d)
      endif
      tax=taxh+taxw
      return                                                                    
      end                                                                       
      subroutine dctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call dctax77(d,c,statax,law)
      elseif(law.ge.2024) then
         call dctax24(d,c,statax,law)
      endif
      return
      end
      subroutine testdedalloc
      implicit double precision(a-h,o-z)
      do i=1,3
         agit=i*1000-1000
         do j=1,3
            agis=j*1000-1000
            do k=1,3
               dedex=k*500
      call dedalloc(agit,agis,dedex,dedext,dedexs)
            enddo
         enddo
      enddo
      stop
      end
      
      subroutine dedalloc(agit,agis,dedex,taxint,taxins)
      implicit double precision(a-h,o-z)
      namelist/dc09/mst,dedex,agit,dedt,taxint,agis,deds,taxins,
     & pcredu,agix
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(.false.) then 
         if(agit.ge.agis) then 
            taxint=agit-dedex
            taxins=agis
         else
            taxint=agit
            taxins=agis-dedex
         endif
      else
         diff=abs(agit-agis)
         addsub=min(dedex,.5d0*diff)
         if(agit.ge.agis) then
            diff=agit-agis
            dedt=max(0d0,min(dedex,diff))
            rest=dedex-dedt
            dedt=dedt+.5*rest
            deds=max(0d0,dedex-dedt)
            taxint=agit-dedt
            taxins=agis-deds
         else
            diff=agis-agit
            deds=min(dedex,diff)
            rest=dedex-deds
            deds=deds+.5*rest
            dedt=dedex-deds
            taxint=agit-dedt
            taxins=agis-deds
         endif
      endif
      if(int(extnd(30)).eq.109) write(*,dc09)
      return 
      end
      subroutine dctax24(d,c, statax,law)
c guessed bbrack,crmaxd,prlim,xmp,crmaxd,amaxd
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026,las=2)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in
      common/mrhc/mrh
      common/xcom/xa(55)
      common/times/zitem,ptax,txrate,h                                          
      dimension prop1(2,7), prop2(2,5), xmp(2024:last)                          
      dimension d(255),c(255),tab22(2,7)                                                    
      dimension crmaxd(2024:last),amaxd(2024:last),ymaxd(2024:last), 
     & dyd(2024:last)                                                           
      dimension prop(5,2024:last),pagi(2024:last),prlim(2024:last)                
      dimension bbrack(3,2024:last),zbrmin(2024:last)                           
      integer dx2,sep                                                           
      dimension reic(2024:last)
      dimension zbrmindep(2024:last)

      dimension chcrklim(2,2024:last)
      namelist/dc09/ptax,maxage,nqu,agix,pcredu,pcred
      data chcrklim/
     4  1160,174300,1200,180100,
c 2026: OTR Notice of Oct. 1, 2026, Tax Changes (47-1806.15)
     6  1225,184300/

c 2026 dependent minimum and earned-income add-on, IRC 63(c)(5),
c Rev. Proc. 2025-32 sec. 4.14(2)
      data zbrmindep/350d0,2*450d0/                      
c 2026: 47-1806.04(f)(1)(B-2)(ii), 85% for 2026-2028 (D.C. Law
c 26-189, sec. 7112(i))
      data reic/ .7d0,1.00d0,.85d0/
c 2026 childless: .0765 x federal earned income amount $8,680 and
c 32(i) limit $12,200 (Rev. Proc. 2025-32 sec. 4.06); phase-out
c start 23,288 x DC CPI-U Aug-Jul 2025/2024 (319.533/312.142), an
c estimate until OTR publishes the 2026 D-40 figure
      data crmaxd/ 632d0,649d0,664d0/         
c amaxd,ymaxd guessed for 2025
      data amaxd/30019d0,30941,31669d0/                                                                
      data ymaxd/22566,23288d0,23839d0/                                                                
      data dyd /11600d0,11950d0,12200d0/             
      data bbrack/
     4            1950.d0,1550.d0,1950.d0, 2000.d0,2000.d0,2000.d0,
     6            2050.d0,1650.d0,2050.d0/
      data zbrmin/1270d0,2*1350d0/

c Schedule H Homeowner and Renter Property Tax Credit          

c Schedule H
      data prop/ 
     4 25000,52000,63900,87100,1375,
     5 25000,52000,66000,90000,1425,
c 2026: OTR Notice of Oct. 1, 2026 (max $1,475; $67,600, seniors
c $92,100); 25,000 and 52,000 are fixed in 47-1806.06(a)(2)(D)
     6 25000,52000,67600,92100,1475/
                                                     
      data prlim/2*1375d0,1475d0/
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      data prop1 /                                                              
     &    3000.0d0, .015d0, 5000.0d0, .02d0 ,  7000.0d0, .025d0,                
     &   10000.0d0, .030d0,15000.0d0, .035d0, 20000.0d0, .040d0,                
     &       1.e20,1.0d0/                                                       
      data prop2 /                                                              
     &    5000.0d0, .010d0, 10000.0d0, .015d0, 15000.0d0,.020d0,                
     &   20000.0d0, .025d0,     1.e20,1.0d0/                                    

      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      blind = d(09)+d(10)                                                 
C  AGI                                  
      if(d(17).lt.-12000d0) then 
         sedis= (-d(17)-12000d0)
      else
         sedis=0d0
      endif
      agi=c(2)-d(22)-c(79)-c(78)+sedis                                                  

c  Standard Deduction                                                           
      if(law.le.2024) then 
         stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
      elseif(law.eq.2025) then
         if(mst.eq.2) then 
            stded=30000+d(9)*1600
         elseif(mst.eq.4) then 
            stded=22500+d(9)*2000
         else
            stded=15000+d(9)*1600
            if(mst.eq.1) stded=stded+d(9)*400
         endif
      else
c 2026: 47-1801.04(3A)(A)(ii) basic amounts (OTR: $15,000, $22,500,
c $30,000 for 2026) plus IRC 63(c)(3) ($1,650; $2,050 unmarried)
         if(mst.eq.2) then 
            stded=30000+d(9)*1650
         elseif(mst.eq.4) then 
            stded=22500+d(9)*2050
         else
            stded=15000+d(9)*1650
            if(mst.eq.1) stded=stded+d(9)*400
         endif
      endif
      if(d(105).gt.0) then                                                 
c   stded calculations for dependent returns                                    
          earnkd = d(11)+max(0.0d0,d(17)-d(124))
          earnkd = earnkd + xbrmindep                                             
          stded = min(stded,max(zbrmin(law),earnkd))                           
      endif                                                                   
      deduc = stded                                                             

c  Itemized Deductions                                                          
      xitded = 0.                                                               
      if(c(26).gt.0..and.c(30).gt.0) then                             
         xitded = c(24)+c(201)
c allowable itemized deductions for agi>200k/sep                                
         if(agi.gt.200000.d0/sep) then                                            
            exc = agi-200000.d0/sep                                            
            casu = max(0.0d0,d(61)-100.)                                       
            casu = max(0.0d0,casu-.1*agi)                                         
            xitded = c(20)+casu+max(0.d0,xitded-c(20)-casu-.05*exc)
         endif                                                                    
         deduc = xitded                                                           
      endif                                                                     
c 2026+: 47-1803.04(e)(6) allows the IRC 151(d)(5)(C) senior deduction
      if(law.ge.2026) deduc=deduc+c(221)

c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      exemp=0

c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)
      call look(tab22,taxinc,7,n,taxbcreg,1.0d0,0.0d0,rt,d)
      taxbcmb=1d20
      if(mst.eq.2.and.agi.gt.0) then                                            
         pui=d(82)-d(180)
         sui=d(180)
         call splitagi(c(2),0d0,0d0,d,c,agih,agiw)
         agih=agih-xa(35)
         agiw=agiw-xa(36)
         if(d(205).ge.62.and.d(206).lt.62) agih=agih-c(79)
         if(d(206).ge.62.and.d(205).lt.62) agiw=agiw-c(79)
         if(d(205).ge.62.and.d(206).ge.62) then 
             agih=agih-c(79)/2
             agiw=agiw-c(79)/2
         endif
         dedex=deduc+exemp
         dedexh=min(agih,.5*dedex)
         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih,agiw,dedex,taxyh,taxyw)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rt,d)                
         call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rt,d)
         if(int(extnd(30)).eq.109) then 
            write(*,*)"d1",int(agih),int(agiw)
            write(*,*)"d2",int(dedexh),int(dedexw)
            write(*,*)"d3",int(taxyh),int(taxyw)
            write(*,*)"d4",int(taxh),int(taxw)
         endif
         taxbcmb=taxh+taxw
      else
         dedex=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      
      taxbc=min(taxbcreg,taxbcmb)
 
c  Credit for child care expenses and Keep Child Care Affordable             
      chcrreg=c(176)*.32
      if(taxinc.lt.chcrklim(2,law)) then
         chcrkca=min(chcrklim(1,law)*numlt(4,d),d(64))
      else
         chcrkca=0d0
      endif
      chcr=min(taxbc,chcrreg)+chcrkca

c  refund credit property tax credit                                           
      pcred = 0.                                                                
      nqu = 0              
      ptax=d(51)+0.2*d(160)
      maxage=max(d(205),d(206))                                                     
      if(maxage.ge.70) nqu = 1
      agix=max(0d0,c(2))
      if(nqu.eq.1.and.agix.le.prop(4,law)) then
         pcredu = max(0.0d0,ptax - .03*agix)
      else
         if(agix.le.prop(1,law)+.02) then 
            pcredu=max(0d0,ptax-.03*agix)
         elseif(agix.le.prop(2,law)+.02) then
            pcredu = max(0.0d0,ptax - .04*agix)
         elseif(agix.le.prop(3,law)+.02) then
            pcredu = max(0.0d0,ptax - .05*agix)
         else
            pcredu = 0.d0
         endif
      endif
      pcred = min(prop(5,law),pcredu)
c if you are under 65 and not claimed as a dependent on another return,          
c you are eligible for pcred
                          
      if(d(9).lt.1.d0.and.d(105).gt.0.d0) pcred = 0.d0                    
      earned = c(37)
      agimax = max(earned,c(2))                                            

      if(d(8).gt.0d0) earncr=reic(law)*c(59)
c 2015+ special rule for childless people 
      if(d(8).eq.0.d0) then                                  
         am = amaxd(law)                                                        
         cr = crmaxd(law)                                                       
         ym = ymaxd(law)
         if(agimax.le.am) then
           earnpo=.0848*max(0.0d0,agimax-ym) 
           earncr=max(0d0,min(cr,.0765*earned)-earnpo)   
         endif
c disqy is c(179) from fed18c.for                                          
         dylim = dyd(law)                                                       
         disqy=c(179)
         if(disqy.ge.dylim) earncr = 0.
         if(d(105).gt.0) earncr = 0.
         if(sep.eq.2) earncr = 0.   
         n205 = int(d(205))                                                  
         n206 = int(d(206))                                                  
         if(int(d(7)).eq.1) then
            if(n205.ge.65) earncr=0
            if(n205.lt.25) earncr=0
         else
            if(n206.ge.65.and.n205.ge.65) earncr=0
            if(n206.lt.25.and.n205.lt.25) earncr=0
         endif
      endif     
      credno=chcrreg
      credref = chcrkca+earncr+pcred                                      
      statax = max(0d0,taxbc-credno)-credref
      if(int(extnd(30)).eq.109) write(*,dc09)     
      return                                                                    
      end                                                                       
