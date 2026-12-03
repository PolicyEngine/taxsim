c property tax/renters credit needs examination.does it do renters right?
      subroutine motax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
c motax77 runs only through law 2021 (see motax); its 2026 entries
c repeat 2025 so the arrays fill.
      parameter(last=2026,las=2)
      namelist/mo26/seit,agit,seis,agis,seitot,aldt,alds,
     & agirest,dedtot,xitded,dedt,deds,taxinc,taxyt,taxys,fedtax,
     & rtf,stded,fsded,ficaded,taxt,taxs,
     & phase,ssb62,excess,ssaxmp,pctpen,ratio,cap,xnet

      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyt,taxys,taxt,taxs
      common/times/zitem,ptax,txrate,h                                          
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255), c(255)                                          
      dimension aif92(1991:2012),aif13(2013:2017),aift(2017:2021)               
      dimension ymax(1977:last),pmax(1977:last),                  
     & addm (1977:last),perc(2007:last),ssmax(2007:last)                        
      double precision  motab19(2,9),motab(2,10),motab21(2,9),magi,                          
     & motab22(2,10),motab23(2,8,2023:last)
      integer sep                                                               
      logical in
      dimension top19(2019:2023),ztax(2017:2022)
      dimension stdeda(4,2021:last)
      data stdeda/
     1  12550,18800,1350,1350,  12950,19400,1750,1400,  
     3  13850,20800,1850,1570,  14600,21900,2000,1600,
     5  15750,23625,2000,1600,  15750,23625,2000,1600/
      

      data top19/3*5.4d0,5.3d0,4.95d0/
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data perc/.2d0,.35d0,.5d0,.65d0,.8d0,13*1.0d0,las*1.d0/                            
c ssmax from MO-A part3 section A line 7
c maximum social security benefit amount                                        
      data ssmax/ 32500.d0,3*33703.d0,34141.d0,35234.d0,                        
     &            35939.d0,36442.d0,2*36976.d0,37089.d0,                        
     &            37720.d0,38437.d0,39014.d0,39365.d0,
     2            41373d0,44683d0,46381d0,47633d0,47633d0/
      data aif92/                                                               
     &         1.0d0, 1.0525d0, 1.0845d0, 1.118d0,  1.147d0 ,                   
     &     1.17950d0, 1.2120d0, 1.2450d0, 1.266d0,  1.2895d0,                   
     &     1.32950d0, 1.3730d0, 1.3950d0, 1.427d0,  1.4595d0,                   
     &     1.5050d0 , 1.5640d0, 1.5995d0, 1.668d0,2*1.6955d0,                   
     &     1.7365d0/                                                            
      data motab /  1000.d0, 1.5d0,  2000.d0, 2.d0 ,  3000.d0,                  
     & 2.5d0,  4000.d0, 3.d0, 5000.d0, 3.5d0, 6000.d0, 4.d0,                    
     & 7000.d0, 4.5d0,  8000.d0, 5.d0,   9000.d0, 5.5d0,                        
     &  1.e20, 6.00/                                                            
      data motab19 /  1000.d0, 1.5d0,  2000.d0, 2.d0 ,  3000.d0,                
     & 2.5d0,  4000.d0, 3.d0, 5000.d0, 3.5d0, 6000.d0, 4.d0,                    
     & 7000.d0, 4.5d0,  8000.d0, 5.d0,   1.e20, 5.3d0/                          
      data motab21 /  1088.d0, 1.5d0,  2176.d0, 2.d0 ,  3264.d0,
     & 2.5d0,  4352.d0, 3.d0, 5440.d0, 3.5d0, 6528.d0, 4.d0,
     & 7616.d0, 4.5d0,  8704.d0, 5.d0,   1.e20, 5.4d0/

      data motab22/   111d0,0d0, 1121d0,1.5d0, 2242d0,2d0, 
     & 3363d0,2.5d0, 4484d0,3d0, 5605d0,3.5d0, 6726d0,4d0,
     & 7847d0,4.5d0, 8968d0,5d0,   1d20,5.3d0/
     
      data motab23/
     3 1207d0,    0d0,2414d0,2d0,3621d0,2.5d0,4828d0,    3d0,
     & 6035d0,  3.5d0,7242d0,4d0,8449d0,4.5d0,  1d20, 4.95d0,
     4 1273d0,    0d0,2546d0,2d0,3819d0,2.5d0,5092d0,    3d0,
     & 6365d0,  3.5d0,7638d0,4d0,8911d0,4.5d0,  1d20, 4.80d0,
     5 1313d0,    0d0,2626d0,2d0,3939d0,2.5d0,5252d0, 3.00d0,
     & 6565d0,  3.5d0,7878d0,4d0,9191d0,4.5d0,  1d20, 4.70d0,
     6 1313d0,    0d0,2626d0,2d0,3939d0,2.5d0,5252d0, 3.00d0,
     & 6565d0,  3.5d0,7878d0,4d0,9191d0,4.5d0,  1d20, 4.70d0/

      data ztax/ 100.d0, 102.d0, 104.d0, 106.d0, 108.d0, 111.d0/

c 2022 value from The Taxbook, can't find in forms
c This value is not used in code.
      dimension ss(1977:2024)
      data ss/    965.d0, 1071.d0,  1404.d0, 1588.d0, 1975.d0,                  
     2           2170.d0, 2391.d0,  2533.d0, 2791.d0, 3003.d0,                  
     7           3132.d0, 3380.d0,  3605.d0, 3925.d0, 5123.d0,                  
     2           3411.d0, 3571.d0,  3757.d0, 3794.d0, 3887.d0,                  
     7           4055.d0, 4241.d0,  4501.d0, 4724.d0, 4985.d0,                  
     2           5264.d0, 5394.d0,  5450.d0, 5580.d0, 5840.d0,                  
     7           6000.d0, 6324.d0,2*6621.6d0, 4486.d0,4624.d0,                  
     3           7049.d0, 7254.d0, 2*7347.d0, 7886.d0,7961.d0,                  
     9           8240.d0, 8537.d0,   8614.d0, 9114.d0,9933d0,
     4          10469d0 /                                   
      data addm/ 12*500.d0,   36*2000.d0,las*2000.d0/
c ymax,pmax from form MO-PTS                                       
      data ymax/   5*8500.d0, 2*10000.d0,  11000.d0,   11500.d0,                
     &              12000.d0,   12500.d0,  13000.d0,   13500.d0,                
     &              14000.d0,   14500.d0,6*15000.d0,10*25000.d0,                
     &           11*27500.d0,   20000.d0,2*27200.d0,   27200.d0,
     3         2* 30000d0,las*30000d0/                           
      data pmax/  8*500.d0,  40*750.d0,las*750.d0/                                         
c aift from dividing top threshold by 8000.
      data aift /1.008d0,1.028d0,1.053d0,1.073d0,1.088d0/
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      phas92=100000.d0/sep                                                      
      ssaxmp=0d0
      if(law.ge.1992.and.law.le.2012)                                           
     &  phas92=100000.*aif92(law)/sep                                           
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c AGI                                                                           
c almost exactly federal definition of agi                                      
      agi=c(2)-d(22)           
      if(law.ge.2025) then 
         agi=agi-c(6)
      endif
c Exemptions                                                                    
      ns=1                                                                      
      if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)ns=2                                  
      if(mst.eq.5.and.d(8).ge.1)ns=3                                         
      if(mst.eq.4.or.mst.eq.7)ns=4                                              
      exemp=0.                                                                  
      if(ns.eq.1.or.ns.eq.2) then                                               
       if(law.le.1997) then
          exemp=d(7)*1200.d0 + d(8)*400.d0                                
       else if(law.eq.1998) then                                                
          exemp=d(7)*1200.d0 + d(8)*1200.d0                               
       else if(law.ge.1999.and.law.le.2017) then                                
          exemp=d(7)*2100.d0 + d(8)*1200.d0                               
       endif                                                                    
      elseif(ns.eq.3.or.ns.eq.4) then                                           
       if(law.le.1997) then                                                     
          exemp=2000.d0 + (d(8)*400.d0)                                      
       else if(law.eq.1998) then                                                
          exemp=2000.d0 + d(8)*1200.d0                                       
       else if(law.ge.1999.and.law.le.2017) then                                
          exemp=3500.d0 + d(8)*1200.d0                                       
       endif                                                                    
      endif                    
c Additonal Exemption for Head of Household                                        
      if(law.ge.2022.and.ns.eq.4) exemp=exemp+1400.d0
           
c 2017 you qualify for an addit pers exemp of $500(for each qual spouse)        
      if(law.eq.2017.and.d(105).lt.1.d0) then                                
       if(mst.eq.2) then                                                        
c for separate returns, filed combined                                          
          call splitagi(agi,0d0,0d0,d,c,agit,agis)
          if(agit.lt.20000.d0) exemp = exemp + 500.                             
          if(agis.lt.20000.d0) exemp = exemp + 500.                             
        else                                                                    
          if(agi.lt.20000.d0) exemp = exemp + 500.                              
        endif                                                                   
      endif
c 2007+  Social Security Exemption                                              
      if(law.le.2006) then 
         ssaxmp=0
      elseif(in(law,2007,2023)) then 
         phase = 85000.                                                            
         if(mst.eq.2) phase = 100000.                                              
         excess = max(0.0d0,agi - phase)
         ssb62=0
         if(d(205).ge.62d0) ssb62=.5
         if(d(206).ge.62d0) ssb62=ssb62+.5
         pctpen=perc(law)
         ssaxmp = ssb62*max(0.0d0,perc(law)*c(79) - excess)                      
         exemp = exemp+ssaxmp
      elseif(law.ge.2024) then
         if(d(205).ge.62.or.d(9).ge.1) then
            ssaxmp=c(79)/d(7)
         endif 
         if(d(206).ge.62.and.d(206).gt.0.or.d(9).ge.2) then 
            ssaxmp=ssaxmp+c(79)/d(7)
         endif
      endif      
              
      slim = 25000.            
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.3.or.mst.eq.6)                          
     & slim = 32000.d0/sep            
                                          
c pension exemp if gov not private pension:assume it is public                  
      scred = 0.                                                                
      magi=agi
c      if(law.ge.1990.and.d(20)+(1-mrh)*d(72).gt.0)then                                      
c        magi=agi-c(79)
cc MO AGI less federal taxable SSB and less a phaseout
c        exc = max(0.0d0,magi-phase)                                             
c non-taxable ssb                                                               
c        ssbnt = d(91)-c(79)                                             
cc Taxable pensions from public sources                                          
cc This code is unused as we have no d
c        pension = d(20)+d(72)                                             
c        if(law.le.1998) then                                                    
c we don't know the proportion for splitting pension income b/w h.& w.          
c         if(magi.le.slim)scred=min(1000.*d(7),pension)                      
c          if(magi.le.slim)scred=min(1000.d0,pension)                            
c        else if(law.ge.1999.and.law.le.2006) then                               
c          if(magi - slim.le.6000.*d(7)) scred=min(6000.d0,pension)           
c        else if(law.ge.2007) then                                               
c          if(law.le.2008) then                                                  
cc years 2007 - 2008                                                             
c            xlin9 = min(perc(law)*pension,ssmax(law))                           
c            xlin10 = max(0.0d0,xlin9 - ssbnt)                                   
c            xlin11 = min(6000.0d0,pension)                                      
c            xlin12 = max(xlin10,xlin11)                                         
c            scred = max(0.0d0,xlin12 - exc)                                     
c          else if (law.ge.2009.and.law.le.2013) then                            
cc years 2009-2013                                                               
c            xlin8 = min(ssmax(law),perc(law)*pension)                           
c            xlin9 = min(6000.d0,pension)                                        
c            xlin10 = max(xlin8,xlin9)                                           
c            xlin12 = max(0.d0,xlin10 - ssaxmp)                                  
c            scred = max(0.d0,xlin12 - exc)                                      
c          else                                                                  
cc years 2014 +                                                                  
c            xlin3 = max(0.d0, magi - ssaxmp)
c            xlin5 = max(0.d0, xlin3 - slim)
c            if(mst.eq.2) then
c               xlin8 = 2.d0 * min(6000.d0, pension * 0.5d0)
c            else
c               xlin8 = min(6000.d0, pension)
c            endif
c            scred = max(0.d0, xlin8 - xlin5)
c          endif                                                                 
c        endif                                                                   
c        exemp=exemp+scred    
c      endif      
c Private Pensions from schedule MO-A 
c https://dor.mo.gov/pdf/pension.pdf suggests min age should be 62
      if(law.ge.1999.and.max(d(205),d(206)).ge.0) then 
        pencon=filing(mst,25000.,32000.,25000.,15000.)
        pension=min(6000.d0*d(7),d(20)+d(72))
        pended=pension-max(0.d0,agi-c(79)-pencon)
        pended=max(0.d0,pended)
      else
        pended=0.d0
      endif
c      exemp=exemp+pended
      if(d(105).gt.0.d0) exemp = 0.d0                                        

c Standard Deduction                                                            
c      if(law.le.2020) then 
c         stded=c(3)                                                           
c      else
c         if(mst.eq.4) then 
c            stded=stdeda(2,law)     +(d(9)+d(10))*stdeda(3,law)
c         else
c            stded=stdeda(1,law)*d(7)+(d(9)+d(10))*stdeda(4,law)
c         endif
c      endif
       stded=c(3)
c Itemized Deductions                                                           
      if(c(26).gt.0.) then                                                 
c         ided = int(d(4))+2
         if(law.ge.2018) then
            asalt = d(50) + d(51)
            cap = saltlimf(law) / sep
            if(asalt.gt.cap) then
c           MO-A worksheet logic
               ratio = d(50) / asalt
               xnet = ratio * cap
         else
c           MO-A line 9 logic
               xnet = d(50)
         endif
         ficaded=c(190)+c(180)
         xitded=max(0.d0,c(30)+ficaded-xnet)
      endif

c Fica is a deduction for MO                                                    
c State Tax Declaration Phaseout                                                
       stax= d(50)                                                           
       if(law.ge.1993.and.law.le.2017) then                                     
        xlin4=max(0.0d0,d(49)-.075*c(2))                                
        xlin8=d(50)+d(51)+d(46)                                        
        xlin11=d(53)                                                         
        xlin12=d(56)+d(53)+d(57)                                       
        xlin16=d(58)+d(59)+d(60)                                       
        ag = max(0.0d0,c(2))                                               
        xlin17=max(0.0d0,d(61)-.1*ag)                                        
        xlin18=d(26)                                                         
        xlin24=max(d(27)+d(63)-.02*ag,0.0d0)                              
        xlin25=d(66)                                                         
        xtot=xlin4+xlin8+xlin12+xlin16+xlin17+xlin18+xlin24+                    
     &   xlin25                                                                 
        xdiff=xtot-xlin4-xlin11-xlin17                                          
        if(xdiff.gt.0.) then                                                    
          xdiff2=c(2)-phas92                                               
          if(xdiff2.gt.0.) then                                                 
            xconst=min(.8*xdiff,.03*xdiff2)                                     
            xlin26=xtot-xconst                                                  
            xprop=(xdiff-(xtot-xlin26))/xdiff                                   
            stax=xprop*stax                                                     
          endif                                                                 
        endif                                                                   
       endif       
       xitded=max(0.d0,xitded - c(34) + (d(50)-stax))                   
       ided = int(d(4))                                                      
       if(law.eq.1999.and.ided.eq.-2) xitded=0                                  
       deduc=max(stded,xitded)                                                  
      else                                                                      
        deduc = stded                                                           
      endif
c  extra federal tax deductions for non- and itemezers                          
c  subtract other taxes because they are included in c(1);                 
c  don't want to double count for itemizers                                     
      fedtax=0.d0
      rtf=0.d0
c should look at this again c(1) version is from mrh
      fedtax=max(0.0d0,c(52)+c(70))
c 2019+ tax year, the federal tax deduction is multiplied by a percentage, based
      if(law.ge.2019) then      
        if(extnd(88).eq.1.or.extnd(30).eq.1.or.extnd(30).eq.126) then
           if(agi.le.25000.d0) then                                                
             rtf = .35d0                                                           
           else if(agi.le.50000.d0) then                                           
             rtf = .25d0                                                           
           else if(agi.le.100000.d0) then                                          
             rtf = .15d0     
           else if(agi.le.125000.d0) then                                          
             rtf = .05d0                                                           
           else                                                                    
             rtf = 0.d0                                                            
           endif               
        else                                                  
           excess=max(0.d0,agi-50000.d0)
           rtf=max(0.d0,min(.35d0,.35d0-excess/250000.d0))
        endif
        fedtax = max(0d0,rtf*fedtax)
        if(law.ge.1994)fedtax=min(fedtax,5000*d(7))
      endif                                                                     
      fedtax=min(fedtax,d(7)*5000d0)
      deduc=max(xitded,deduc)+max(0d0,fedtax)

      taxinc=max(0.0d0,agi-deduc-exemp-pended-ssaxmp)
      if(in(law,2017,2021)) then 
         aif = aift(law)
      else
         aif=1
      endif
      if(law.le.2017) then
         motab(2,10)=6.0d0
      elseif(law.ge.2018) then
         motab(2,10)=5.9d0
      endif
      if(in(law,2019,2022)) then
         motab19(2,9)=top19(law)
      else
         motab19(2,9)=5.3d0
      endif 
      if(law.le.2018) then                                                           
        call look(motab,  taxinc,10,n,statax,aif,0.0d0,rt,d)                    
      else if(in(law,2019,2021)) then                                                          
        call look(motab19,taxinc, 9,n,statax,aif,0.0d0,rt,d)
      else if(law.eq.2022) then                                                          
        call look(motab22,taxinc,10,n,statax,1.d0,0.0d0,rt,d)
      else if(law.ge.2023) then
        call look(motab23(1,1,law),taxinc,8,n,statax,1d0,0d0,rt,d)
      endif
      if(in(law,2017,2022)) then 
        if(taxinc.le.ztax(law)) statax = 0.d0
      endif                   
      if(mst.eq.2.and.agi.gt.0.d0) then                                                         
         call splitagi(agi,0d0,0d0,d,c,agit,agis)
c        allocate MO deductions among spouses
         dedtot = max(0.d0, agi - taxinc)
         dedt = dedtot * agit / (agit + agis)
         deds = dedtot * agis / (agit + agis)
c        calculate taxinc for each spouse
         taxyt = max(0.d0, agit - dedt)
         taxys = max(0.d0, agis - deds)
c        calculate MO income tax for each spouse
         if(law.le.2018) then
            call look2(motab,taxyt,10,n,taxt,aif,0.0d0,rt,d)
            call look2(motab,taxys,10,n,taxs,aif,0.0d0,rt,d)
         else if(law.eq.2019) then
            call look2(motab19,taxyt,9,n,taxt,aif,0.d0,rt,d)
            call look2(motab19,taxys,9,n,taxs,aif,0.d0,rt,d)
         else if(law.eq.2020) then
            call look2(motab19,taxyt,9,n,taxt,aif,0.d0,rt,d)
            call look2(motab19,taxys,9,n,taxs,aif,0.d0,rt,d)
         else if(law.eq.2021) then
            call look2(motab21,taxyt,9,n,taxt,1.d0,0.d0,rt,d)
            call look2(motab21,taxys,9,n,taxs,1.d0,0.d0,rt,d)
         else if(law.eq.2022) then
            call look2(motab22,taxyt,10,n,taxt,1.d0,0.d0,rt,d)
            call look2(motab22,taxys,10,n,taxs,1.d0,0.d0,rt,d)
         else if(law.ge.2023) then
            call look2(motab23(1,1,law),taxyt,8,n,taxt,1d0,0d0,rt,d)
            call look2(motab23(1,1,law),taxys,8,n,taxs,1d0,0d0,rt,d)
         endif
         if(in(law,2017,2022)) then
            if(taxyt.le.ztax(law)) taxt = 0.d0
            if(taxys.le.ztax(law)) taxs = 0.d0
         endif
         if(taxt+taxs.lt.statax) statax = taxt + taxs
      endif      
      taxbc=statax
c Property tax credit                                                           
      pcred=0.                                                                  
      ded = 0.                                                                  
      hy1=d(159)-.0015d0                                                             
c married people have preferences                                               
      if(mst.eq.2) then                                                         
       if(law.le.2007) hy1 = max(0.0d0,hy1-addm(law))                           
       if(law.ge.2008.and.d(51).gt.0.) hy1 = max(0.0d0,hy1-4000.)            
       if(law.ge.2008.and.d(160).gt.0.)hy1 = max(0.0d0,hy1-addm(law))        
      endif                                                                     
      if(law.le.1997) then                                                      
        base = 4300.                                                            
      elseif(law.ge.1998.and.law.le.2007) then                                  
        base = 13000.                                                           
      else if(law.ge.2008) then                                                 
        base = 14300.                                                           
      endif                                                                     
      ymax1 = ymax(law)                                                         
      pmax1 = pmax(law)                                                         
      if(law.ge.2008.and.d(51).gt.0.) then                                   
c owners have preferences since 2008                                            
        ymax1 = 30000.                                                          
        pmax1 = 1100.                                                           
        number = 54                                                             
      endif                                                                     
c                                                                               
      ptcmax=min(d(51)+.2*d(160),pmax(law))                                

      if(law.eq.2021) then
         cap = 1100.d0
         ptcmaxo = min(cap, d(51))
         ptcmaxr = min(0.2d0*d(160), pmax(law))
         ptcmax = min(cap, ptcmaxo+ptcmaxr)
      endif

      if(d(9).gt.0.d0.and.ptcmax.gt.0.d0) then
         excessy = max(0.d0, hy1 - base)
         step = 200.d0
         if(law.ge.1998) step = 300.d0
         if(extnd(88).eq.1.) then 
            steps = ceiling(excessy / step)
            poamt = 0.0625d-2 * steps * hy1
         else
            poamt=.0625d-2*hy1
         endif
         pcred = max(0.d0, ptcmax - poamt)
      endif
      if(law.le.1978) pcred=min(pcred,statax)

      if(law.ge.2024) then 
         earncr=min(statax,.2*c(59))
      else
         earncr=0d0
      endif
       
      credit = pcred+earncr                         
c  changed for new accounting of prop tax                                       
      statax = statax-credit   
      if(int(extnd(30)).eq.126) write(*,mo26)
      return                                                                    
      end                                                                       
      subroutine motax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call motax77(d,c,statax,law)
      else
         call motax22(d,c,statax,law)
      endif
      return
      end

      subroutine motax22(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026,las=2)
      namelist/mo/seit,agit,seis,agis,seitot,aldt,alds,
     & agirest,dedtot,xitded,dedt,deds,taxinc,taxyt,taxys,fedtax,
     & fedded,rtf,stded,fsded,ficaded,taxt,taxs,
     & phase,ssb62,excess,ssaxmp,ratio,cap,xnet
       namelist/mo26/pent,pens,
     & xc1,xc2,xc3,xc7,xb1,xb2,xb3,xb4,xb5,xb6t,xb6s,xb7t,xb7s,xb8,
     & pended
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyt,taxys,taxt,taxs
      common/times/zitem,ptax,txrate,h                                          
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255), c(255)                                          
      dimension ymax(2022:last),perc(2022:last),ssmax(2022:last)                        
      double precision motab22(2,10),motab23(2,8,2023:last)
      integer sep                                                               
      logical in
      dimension stdeda(4,2022:last)

      dimension disqa(2023:last)
c investment income limit on form MO-WFTC; RSMo 143.177 uses the
c federal EITC as of 1/1/2021: 26 USC 32(i)(1) 2200 indexed from 1995
c under 32(j). 2026 from the Rev. Proc. 2025-32 one-child earned
c income amount 13020=6330*cola: 2200*cola=4524, down to 4500.
      data disqa/4050,4300,4400,4500/

      data stdeda/
     2  12950,19400,1750,1400,  13850,20800,1850,1500,  
     4  14600,21900,2000,1600,  15750,23625,2000,1600,
c 2026 (not used: stded=c(3)) from Rev. Proc. 2025-32 sec. 4.14
     6  16100,24150,2050,1650/
      
c ssmax from MO-A part3 section A line 7
c maximum social security benefit amount                                        
c ssmax is not used in motax22; 2026 repeats 2025 (no 2026 MO-A yet)
      data ssmax/41373d0,44683d0,46381d0,47633d0,47633d0/                          

      data motab22/   111d0,0d0, 1121d0,1.5d0, 2242d0,2d0, 
     & 3363d0,2.5d0, 4484d0,3d0, 5605d0,3.5d0, 6726d0,4d0,
     & 7847d0,4.5d0, 8968d0,5d0,   1d20,5.3d0/
     
      data motab23/
     3 1207d0,    0d0,2414d0,2d0,3621d0,2.5d0,4828d0,    3d0,
     & 6035d0,  3.5d0,7242d0,4d0,8449d0,4.5d0,  1d20, 4.95d0,
     4 1273d0,    0d0,2546d0,2d0,3819d0,2.5d0,5092d0,    3d0,
     & 6365d0,  3.5d0,7638d0,4d0,8911d0,4.5d0,  1d20, 4.80d0,
     5 1313d0,    0d0,2626d0,2d0,3939d0,2.5d0,5252d0, 3.00d0,
     & 6565d0,  3.5d0,7878d0,4d0,9191d0,4.5d0,  1d20, 4.70d0,
c 2026 from Form 4282 (2026 withholding formula) p.12; RSMo 143.011.4
c top rate stays 4.7 percent
     6 1348d0,    0d0,2696d0,2d0,4044d0,2.5d0,5392d0, 3.00d0,
     & 6740d0,  3.5d0,8088d0,4d0,9436d0,4.5d0,  1d20, 4.70d0/

c ymax,pmax from form MO-PTS                                       
c 2026: RSMo 135.030.1(1) as amended by HB 594 & 508 (2025), single
c renter limit; the other 2026 limits are set below.
      data ymax/27200.d0,3*30000d0,38200d0/
                           
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      ssaxmp=0d0

c AGI                                                                           
c almost exactly federal definition of agi                                      
      agi=c(2)-d(22)           
      if(law.ge.2025) then 
         agi=agi-max(0d0,c(6))
      endif

c 2017 you qualify for an addit pers exemp of $500(for each qual spouse)        
       if(law.ge.2021.and.d(2).eq.4) then 
          exemp=1400 
       else
          exemp=0
       endif

      if(mst.eq.2) then                                                        
c for separate returns, filed combined                                          
          call splitagi(agi,0d0,0d0,d,c,agit,agis)
      endif
c 2007+  Social Security Exemption                                              
      if(law.le.2023) then 
         xc1=agi
         if(d(7).eq.2) then 
            xc2=100000
         else 
            xc2=85000
         endif
         xc3=max(0d0,xc1-xc2)
         xc7=c(79)
         ssaxmp=max(0d0,xc7-xc3)
      elseif(law.ge.2024) then
c         if(d(205).ge.62.or.d(9).ge.1) then
c            ssaxmp=c(79)/d(7)
c         endif
c         if(d(206).ge.62.and.d(206).gt.0.or.d(9).ge.2) then
c            ssaxmp=ssaxmp+c(79)/d(7)
c         endif
         call penalloc(d,c(79),0,pent,pens)
         if(d(205).ge.62) ssaxmp=ssaxmp+pent
         if(d(206).ge.62) ssaxmp=ssaxmp+pens
      endif      
              
      slim = 25000.            
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.3.or.mst.eq.6)                          
     & slim = 32000.d0/sep            
                                          
c pension exemp if gov not private pension:assume it is public                  
      scred = 0.                                                                

c https://dor.mo.gov/pdf/pension.pdf suggests min age should be 62
      pension=d(20)+d(72)
      call penalloc(d,pension,0,pent,pens)
      xb1=agi
      xb2=c(79)
      xb3=xb1-xb2
      xb4=filing(mst,25000.,32000.,25000.,15000.)
      xb5=max(0d0,xb3-xb4)        
      xb6t=pent
      xb6s=pens
      xb7t=min(xb6t,6000d0)
      xb7s=min(xb6s,6000d0)
      xb8=xb7t+xb7s
      pended=max(0d0,xb8-xb5)

c Standard Deduction                                                            
c      if(mst.eq.4) then 
c         stded=stdeda(2,law)+(d(9)+d(10))*stdeda(3,law)
c      else
c         stded=stdeda(1,law)*d(7)+(d(9)+d(10))*stdeda(4,law)
c      endif
      stded=c(3)
c Itemized Deductions                                                           
      if(c(26).gt.0.) then                                                 
         asalt = d(50) + d(51)
         cap = saltlimf(law) / sep
         if(asalt.gt.cap) then
c           MO-A worksheet logic
            ratio = d(50) / asalt
            xnet = ratio * cap
         else
            xnet=d(50)
         endif
         ficaded=c(190)+c(180)
         xitded=max(0.d0,c(30)+ficaded-xnet)

c Fica is a deduction for MO                                                    
c State Tax Declaration Phaseout                                                
         stax= d(50)                                                           
         xitded=max(0.d0,xitded - c(34) + (d(50)-stax))                   
         ided = int(d(4))                                                      
         deduc=max(stded,xitded)                                                  
      else                                                                      
        deduc = stded                                                           
      endif
c  extra federal tax deductions for non- and itemezers                          
c  subtract other taxes because they are included in c(1);                 
c  don't want to double count for itemizers                                     
      rtf=0.d0
c should look at this again c(1) version is from mrh
      fedtax = max(0.d0,c(52)+c(70))

c 2019+ tax year, the federal tax deduction is multiplied by a percentage, based
      if(extnd(88).eq.1.or.extnd(30).eq.1) then
         if(agi.le.25000.d0) then                                                
            rtf = .35d0                                                           
          else if(agi.le.50000.d0) then                                           
             rtf = .25d0                                                           
          else if(agi.le.100000.d0) then                                          
             rtf = .15d0     
          else if(agi.le.125000.d0) then                                          
             rtf = .05d0                                                           
          else                                                                    
             rtf = 0.d0                                                            
          endif               
      endif
      fedded = max(0d0,rtf*fedtax)
      fedded=min(fedded,5000*d(7))
      deduc=max(xitded,deduc)+max(0d0,fedded)

      dedtot=deduc+exemp+pended+ssaxmp
      taxinc=max(0.0d0,agi-dedtot)
      if(law.eq.2022) then                                                          
        call look(motab22,taxinc,10,n,statax,1.d0,0.0d0,rt,d)
      else if(law.ge.2023) then
        call look(motab23(1,1,law),taxinc,8,n,statax,1d0,0d0,rt,d)
      endif
      if(law.eq.2022) then 
        if(taxinc.le.111) statax = 0.d0
      endif        
      if(mst.eq.2.and.agi.gt.0.d0) then                                                         
         call splitagi(agi,0d0,0d0,d,c,agit,agis)
c        allocate MO deductions among spouses
         dedtot = max(0.d0, agi - taxinc)
         dedt = dedtot * agit / (agit + agis)
         deds = dedtot * agis / (agit + agis)
c        calculate taxinc for each spouse
         taxyt = max(0.d0, agit - dedt)
         taxys = max(0.d0, agis - deds)
         if(int(extnd(30)).eq.126) then 
         write(*,*)'xd1',int(agis),int(agit)
         write(*,*)'xd6',int(agis+agit)
         write(*,*)'xd7',sngl(agis/(agit+agis)),sngl(agit/(agit+agis))
         write(*,*)'xd8',int(ssaxmp)
         write(*,*)'xd9',int(c(1))
         write(*,*)'xd13',int(fedded)
         write(*,*)'xd14',int(stded)
         write(*,*)'xd25',int(dedtot)
         write(*,*)'xd26',int(taxinc)
         write(*,*)'xd27',int(deds),int(dedt)
         write(*,*)'xd29',int(taxys),int(taxyt)
         endif
c        calculate MO income tax for each spouse
         if(law.eq.2022) then
            call look2(motab22,taxyt,10,n,taxt,1.d0,0.d0,rt,d)
            call look2(motab22,taxys,10,n,taxs,1.d0,0.d0,rt,d)
         else if(law.ge.2023) then
            call look2(motab23(1,1,law),taxyt,8,n,taxt,1d0,0d0,rt,d)
            call look2(motab23(1,1,law),taxys,8,n,taxs,1d0,0d0,rt,d)
         endif
         if(law.eq.2022) then
            if(taxyt.le.111) taxt = 0.d0
            if(taxys.le.111) taxs = 0.d0
         endif
         if(taxt+taxs.lt.statax) statax = taxt + taxs
      endif      
      taxbc=statax
c Property tax credit                                                           
      pcred=0.                                                                  
      ded = 0.                                                                  
      hy1=d(159)-.0015d0                                                             
c married people have preferences                                               
      if(mst.eq.2) then                                                         
         if(d( 51).gt.0.) hy1 = max(0.0d0,hy1-4000.)            
         if(d(160).gt.0.) hy1 = max(0.0d0,hy1-2000)        
      endif                                                                     
      base = 14300.                                                           
      ymax1 = ymax(law)                                                         
      pmax1 = 750                                                         
      if(d(51).gt.0.) then                                   
c owners have preferences since 2008                                            
         ymax1 = 30000.                                                          
         pmax1 = 1100.                                                           
         number = 54                                                             
      endif                                                                     
c                                                                               
      ptcmax=min(d(51)+.2*d(160),750d0)                                
      if(law.ge.2026) then
c 2026+ HB 594 & 508 (2025). RSMo 135.010(5): spouse exemption 5800
c if the homestead was owned and occupied all year, else 2800.
c RSMo 135.030.1(1): upper limits 38200/42200 single, 41000/48000
c combined (renter/owner). 135.030.3(1): rent equivalent up to 1055,
c total up to 1550, 1/16 percent per 495 from 0 to 2 percent.
         hy1=d(159)-.0015d0
         ymax1=ymax(law)
         if(d(51).gt.0.and.d(160).eq.0) ymax1=42200d0
         if(mst.eq.2) then
            ymax1=41000d0
            if(d(51).gt.0.and.d(160).eq.0) ymax1=48000d0
            if(d(51).gt.0.and.d(160).eq.0) then
               hy1=max(0d0,hy1-5800d0)
            else
               hy1=max(0d0,hy1-2800d0)
            endif
         endif
         ptcmax=min(d(51)+min(.2d0*d(160),1055d0),1550d0)
         if(hy1.gt.ymax1) ptcmax=0d0
         if(d(9).gt.0.d0.and.ptcmax.gt.0.d0) then
            excessy=max(0.d0,hy1-base)
            if(extnd(88).eq.1.) then
               steps=ceiling(excessy/495d0)
            else
               steps=excessy/495d0
            endif
            poamt=min(.02d0,.0625d-2*steps)*hy1
            pcred=max(0.d0,ptcmax-poamt)
         endif
      elseif(d(9).gt.0.d0.and.ptcmax.gt.0.d0) then
         excessy = max(0.d0, hy1 - base)
         step = 300.d0
         if(extnd(88).eq.1.) then 
            steps = ceiling(excessy / step)
            poamt = 0.0625d-2 * steps * hy1
         else
            poamt=.0625d-2*hy1
         endif
         pcred = max(0.d0, ptcmax - poamt)
      endif
      earncr=0

c disqa starts in 2023: test law first (no short circuit in Fortran)
      if(law.ge.2023) then
       if(c(179).lt.disqa(law)) then 
         if(law.eq.2023) then  
            earncr=min(statax,.1*c(59))
         elseif(law.ge.2024) then
            earncr=min(statax,.2*c(59))
         endif
       endif
      endif
      credit = pcred+earncr                         
c  changed for new accounting of prop tax                                       
      statax = statax-credit   
      if(int(extnd(30)).eq.126) write(*,mo26)
      return                                                                    
      end                                                                       
