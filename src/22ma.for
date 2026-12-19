      subroutine matax77(d,c,statax,law) 
c 2024 guessed at xmps,xhpd,xmpo,sec,xmplim,surtax,gnx,sslim,eicr,tab89,add,txph                                 
c nts,hymax*,
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/ma22/bded,excxmp,excxmpd,excxmps,taxinc,xlin2
     & xlin3,xlin4,xlin5,xlin6,binc1,
     & xl19,xl21,xl22,xl23,xl24,xl25,xl26,xl27,xl28,
     & xl29,xl30,xl31,dxl13,dxl14,dxl15,xl32,xl33,xl35,wxl1,
     & wxl2,wxl3,wxl4,wxl5,dxl16,dxl17,dxl18,dxl19,dxl20,
     & dxl21,wdxl1,wdxl2,wdxl3,wdxl4,wdxl5,wdxl6,xl34,
     & xl36,xl37,xl38,xl39,cinc,cinc1,statax,ainc,ainc1,
     & tbinc1,tbinc2,tbinc3,exemp,b1inc,b2inc,binc,
     & statxa,statxb,statxc,taxbin,rnt
      dimension d(255), c(255)                                          
      integer s, sep                                                            
      logical in,netbiz
      double precision blind, bus, ch, fica, rnt, scred, ntscr                  
      double precision ntsr, licrr,loss1,loss2                                  
      dimension xmps(1977:last),xmplim(1977:last),surtax(1977:last)             
      dimension sec(1977:last),xmpd(1977:last), xmpo(1977:last)                 
      dimension gnx(1977:last),sslim(1977:last),eicr(1997:last)                 
      dimension tab89(1977:last),add(1995:last),txph(1994:last)                 
      double precision nts(1977:last,2),                                        
     &licrh(1995:last),licrm(1995:last)                                         
c federal poverty level, unemployment ded                                       
      dimension povert(2020:2024),uithrs(2020:2024)                             
c 2001+ Curcuit Breaker Credit d9>0, sep=1                                      
c cbmax,hymaxs,hymaxh,,hymaxm will have actual amounts for 2021-2023            
      dimension cbmax(2001:last),                                               
     & hymaxs(2001:last),hymaxh(2001:last),hymaxm(2001:last)                    
      dimension ctca(2021:last)
      dimension stthres(2023:last)

      data stthres/1000000d0,1053750d0,1083150d0/
      data ctca/240,240,310d0,440d0,las*440d0/
      data cbmax/385.d0, 790.d0, 810.d0, 820.d0, 850.d0, 870.d0, 900.d0,        
     &           930.d0, 960.d0, 970.d0, 980.d0,1000.d0,1030.d0,1050.d0,        
     &         2*1070.d0,1080.d0,1100.d0,1130.d0,1150.d0,1170.d0,               
     2         1200.d0,2590d0,2729d0,2820d0/                                                       
c do not forget to change cbmax,hymax(s),(m),(h) for years 2022 and 23          
      data povert/12760.d0,4*12880.d0/                                          
      data uithrs/5*10200.d0/                                                   
c hymax[shm] from Schedule CB                                                                               
      data hymaxs/41000.d0,42000.d0,43000.d0,44000.d0,45000.d0,                 
     &   46000.d0,48000.d0,49000.d0,2*51000.d0,52000.d0,                        
     &   53000.d0,55000.d0,56000.d0,3*57000.d0,                                 
     8   58000.d0,60000.d0,61000.d0,62000.d0,64000d0,69000d0,
     4   72000d0,75000d0/                                 
      data hymaxh/51000.d0,53000.d0,54000.d0,55000.d0,56000.d0,                 
     &   58000.d0,60000.d0,62000.d0,2*64000.d0,65000.d0,                        
     &   67000.d0,69000.d0,70000.d0,2*71000.d0,72000.d0,                        
     8   73000.d0,75000.d0,76000.d0,78000.d0,80000d0,86000d0,
     4   91000d0,las*94000d0/                                 
      data hymaxm/61000.d0,63000.d0,64000.d0,66000.d0,68000.d0,                 
     &   70000.d0,72000.d0,74000.d0,2*77000.d0,78000.d0,                        
     &   80000.d0,82000.d0,84000.d0,85000.d0,2*86000.d0,                        
     8   88000.d0,90000.d0,92000.d0,93000.d0,96000d0,103000d0,
     4  109000d0,112000d0/
c                                                                               
      data eicr/4*.1d0,15*.15d0,3*.23d0,4*.3d0,2*.4d0,las*.4d0/                                 
      data txph/2*3400.0d0,4520.0d0,4065.0d0,7385.0d0,3*6800.0d0,               
     & 3*5100.0d0,5525.0d0,5950.0d0,6375.0d0,17*6800.0d0,
     5 las*6800d0/                       
      data licrh/19250.0d0,21210.0d0,20414.0d0,26224.0d0,                       
     & 3*25200.0d0,3*22225.0d0,22969.0d0,23713.0d0,24456.0d0,                   
     & 17*25200.0d0,las*25200d0/                                                            
      data add/1000.0d0,1330.0d0,1195.0d0,2175.0d0,3*2000.0d0,                  
     & 1750.0d0,2*1500.0d0,1635.0d0,1750.0d0,1875.0d0,17*2000.0d0,
     5 las*2000d0/              
      data licrm/21000.0d0,23536.0d0,22505.0d0,30030.0d0,                       
     & 3*28700.0d0,3*24850.0d0,25813.0d0,26775.0d0,27738.0d0,                   
     & 17*28700.0d0,las*287000d0/                                                            
      data xmps/5*2000.d0,14*2200.d0,2925.d0,2630.d0,4780.d0,                   
     & 3*4400.d0,3*3300.d0,3575.d0,3850.d0,4185.d0,17*4400.d0,
     5 las*4400d0/                  
      data xmpd/600.0d0, 9*700.0d0,38*1000.0d0,las*1000d0/                                 
      data xmpo/600.0d0, 47*700.0d0,las*700d0/                                            
      data sec/600.0d0,700.0d0,3*800.0d0,5*1000.0d0,38*0.0d0,
     & las*0d0/                   
      data xmplim/4400.0d0, 4500.0d0, 3*4600.0d0, 4800.0d0,                     
     & 13*4400.0d0,5850.0d0,5260.0d0,                                           
     &            9560.0d0,3*8800.0d0,3*6600.0d0,7150.0d0,                      
     & 7700.0d0,8250.0d0,17*8800.0d0,las*8800d0/                                           
      data surtax/9*1.0750d0,39*1.0d0,las*1d0/                                          
      data gnx/3*0.0d0, .20d0, .40d0, .60d0, 14*.50d0,28*0.0d0,
     & las*0d0/                 
      data sslim/5*1.e20, 2170.80d0, 42*2000.0d0,las*2000d0/                               
      data nts/                                                                 
     s  7*3000.0d0, 3600.0d0, 4400.0d0,  6000.0d0, 38*8000.0d0,
     5  8000d0,                 
     m  7*5000.0d0, 6100.0d0, 7200.0d0, 10000.0d0, 8*12000.0d0,
     m 11000.0d0,12120.0d0,11665.0d0,14965.0d0,3*14400.0d0,                     
     m 3*12700.0d0,13125.0d0,13550.0d0,13975.0d0,17*14400.0d0,
     5 14400d0/                  
      data tab89/ 12*.05d0, .05375d0,.0595d0,.0625d0,8*.0595d0,                 
     & .0585d0,0.056d0,10*.053d0,2*.0525d0,.052d0, .0515d0,3*.051d0,            
     & .0505d0,5*.05d0,.05d0/                                                         
c   condition for receiving extra exemptions                                    
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      blind=0.                                                                  
      bus=0.                                                                    
      ch=0.                                                                     
      ctc=0
      fica=0.                                                                   
      ntscr=0.                                                                  
      rnt=0.                                                                    
      scred=0.                                                                  
      s=0                                                                       
      txcr=0.                                                                   
      rt=0.                                                                     
c  'x' is  marital status binary variable                                       
      x=0.                                                                      
      hy=c(2)+d(91)-c(79)+d(41)+xa(22)                
      if(law.le.1984.and.mst.eq.2)x=1.                                          
      if(law.ge.1985.and.(mst.ne.3.or.mst.ne.6))x=1.                            
c Exemptions                                                                    
      txp=xmps(law) 
      if(mst.eq.2) then                                                         
        if(law.le.1986) then                                                    
          spy=min(d(85),d(86))                                            
          txp=txp+(spy+sec(law))                                                
          txp=min(txp,xmplim(law))                                              
        else                                                                    
          txp=min(d(7)*xmps(law),xmplim(law))                                
        endif                                                                   
      endif       
      if(law.ge.1994) then                                                      
         if(mst.eq.4.or.mst.eq.7) txp=txph(law)                                 
      endif     
      edical=c(20)                                                         
      edxmp = edical*x                                                          
c Blind and Dependent Exemptions                                                
      blind=d(10)*2200.                                                      
      ageex = d(9)*xmpo(law)                                                 
      depex = d(8)*xmpd(law)                                                 
      exemp=(d(8)*xmpd(law))+(d(9)*xmpo(law))+txp+edxmp+blind             

c Income part MA Form 1                                                         
c  calculate B INCOME; taxed at approximately 5%                                
c  uses federal agi definitions (w/adjustments) from previous years             
      d17 = d(17)
c+d(211)+d(213)+d(214)+d(212)+d(215) 
      d17=max(d17,-250000*d(7))                   
      b1inc=d(11)+d17+d(21)                                               
c Part B includes net Schedule C income (DOR Directive 86-28).
c With option 89, Schedule E in c(8) already includes the
c primary filer's business and professional income.
      netbiz=law.eq.1977.or.in(law,1979,1986)
      if(netbiz) then
        b1inc=d(11)+d(17)+d(21)+d(214)+d(215)
        if(extnd(89).le.0) b1inc=b1inc+d(211)+d(212)
      endif
      b2inc=d(72)+d(24)+d(23)+d(20)+d(19)                       
      if(law.eq.1977) then                                                      
        b1inc=b1inc+c(8)                                                   
        binc=b1inc+b2inc                                                        
      else if(law.ge.1978.and.law.le.1982) then                                 
        b1inc=b1inc+c(8)                                                   
        if(law.eq.1982)b2inc=b2inc+c(78)                                   
        binc=b1inc+b2inc                                                        
      else if(law.ge.1983.and.law.le.1985) then                                 
        b1inc=b1inc+c(8)                                                   
        b2inc=b2inc+c(78)                                                  
        binc=b1inc+b2inc                                                        
      else if(law.eq.1986.or.law.eq.1987) then                                  
        b1inc=b1inc+(c(8)-d(72))                                        
        b2inc=b2inc+c(78)                                                  
        binc=b1inc+b2inc                                                        
      else if(law.ge.1988.and.law.le.1989) then                                 
        b1inc=b1inc+c(8)                                                   
        b2inc=b2inc+c(78)                                                  
        binc=b1inc+b2inc                                                        
      else if(law.ge.1990) then                                                 
        binc = b1inc+b2inc+ c(8)+ c(78)
        if(law.eq.2009) binc = binc - c(78) + d(82)                     
        if(in(law,2020,2021).and.d(82).gt.0) then         
c 2020+ CARES has $10200 unemployment exemption for a taxpayer(and spouse)      
c if modified AGI<2*poverty level*household sizelmtax                           
           nsize = 1                                                            
           if(mst.eq.2) nsize = 2                                               
           nsize = nsize + int(d(8))                                         
           ulevel = 2*povert(law)*nsize                                         
           hyun = c(2)+d(91)-c(79)+d(82)-c(78)             
           unded = 0.d0                                                         
           if(hyun.le.ulevel) then                                              
             unded = min(d(82)-d(180),uithrs(law))+                       
     &               min(d(180),uithrs(law))                                 
           endif                            
           binc = binc + d(82) - c(78) - unded                          
        endif                                                                   
        if(law.ge.1999) binc = binc + max(0.0d0,d(14)-100*d(7))
      endif
c Deductions part MA Form 1                                                    
c Amount paid to Soc. Sec , Medicare
      call sstax(d,c,law)
      fica=min(2000d0,c(183))+min(2000d0,c(184))
c dependents are less than 12 y.o. or over 65 y.o.                              
      ch = 0.d0                                                                 
      ch1 = 0.d0                                                                
      chcred = 0.d0                                                             
      depcrd = 0.d0                                                             
c d(209) -- number of dependents not eligible for EIC                        
c d(203) -- number of children eligible for the EIC                          
c d(8)   -- number of dependents                                             
c The care and Part B deduction limits use the same earnings.
      if(law.eq.1978) then
         earned=max(0.d0,d(11)+d(17)+d(21))
      else
         earned=c(37)
      endif
      ndep13 = min(2,nfedcare(d))
      d209 = max(d(209),d(8) - d(203))                                 
      ndep = int(min(d209+ndep13,2.d0))
      ndep1165=numlt(12,d)+(numlt(100,d)-numlt(66,d))
      if(ndep1165.gt.0.d0.and.sep.eq.1) then
          if(law.le.1996) ch=600.                                               
          if(law.ge.1997.and.law.le.2000) ch=1200.                              
          if(law.eq.2001) ch=2400.*ndep13                                       
          if(law.ge.2002.and.law.le.2020) ch=3600.*ndep13                       
c 2021 ch deduction is 0, but there is chcred                                   
          if(law.eq.2021) ch = 0.d0                                             
          if(law.eq.1982) ch=min(ch,2000.d0*ndep13)
c dependent care expenses up to $4800 (2010+) for one child                     
          if(law.lt.2010) then                                                  
            ch1 = min(d(64),2400.d0*ndep13)                                  
          else if(law.eq.2010.and.law.le.2020) then                             
            ch1 = min(d(64),4800.d0*ndep13)                                  
          else if(in(law,2021,2022)) then                                             
            chcred =  min(d(64),240.d0*ndep1165)                               
          endif          

c Limitation on chcred to earned income
          if(mst.ne.2) then                                                     
             ch1 = max(0.0d0,min(ch1,earned))                                   
             chcred = max(0.0d0,min(chcred,earned))                             
          else if(mst.eq.2) then                                                
            earnww = max(0.d0,earned - d(85) - d(86))                     
            earnh = d(85) + earnww/2                                         
            earnw = d(86) + earnww/2                                         
c qbi for primary taxpayer and spouse separate                                  
            if(d17.gt.0.d0) then                                                
              setax = c(175)                                               
              setaxh = setax*(d(211) + d(212))/d17                        
              setaxw = setax*(d(214) + d(215))/d17                        
              seleft = setax - setaxh - setaxw                                  
              earnww = max(0.0d0,d(17)+d(21)-.5*seleft)                   
              earnh = max(0.0d0,d(85)+d(211)+d(212)-.5*setaxh)         
     &        +earnww/2                                                         
              earnw = max(0.0d0,d(86)+d(214)+d(215)-.5*setaxw)         
     &        +earnww/2                                                         
            endif                                                               
            ch1 = max(0.0d0,min(ch1,earnh,earnw))                               
            chcred = max(0.0d0,min(chcred,earnh,earnw))                         
          endif                                                                 
          ch = max(ch,ch1)                                                      
      endif                                                                     
c  50% rental deduction                                                         
      if(law.eq.1981) then 
         rnt = d(160)*.5                                        
      elseif(in(law,1982,1996)) then
         rnt = min(d(160)*.5,2500.0d0)                          
      elseif(in(law,1997,2001)) then
         rnt = min(d(160)*.5,2500.0d0)                          
         if(mst.eq.3.or.mst.eq.6) then                
            rnt=min(d(160)*.5,1250.0d0)                                           
         endif
      elseif(in(law,2002,2022))  then 
         rnt=min(d(160)*.5,3000.d0/sep)                       
      elseif(law.ge.2023) then 
         rnt=min(d(160)*.5,4000.d0/sep) 
      endif
c provision actually starts earlier;TAXSIM var does not until 1982              
      if(law.ge.1982)bus=d(27)                                               
      bded=fica+ch+rnt+bus+d(26)+d(30)+d(62)
c deductions are allowed against 5% income only
      bdedlim=earned+d(14)+d(20)+d(72)
      if(netbiz) bdedlim=bdedlim+max(0.d0,d(21))
      bded=min(bded,bdedlim)
c Income after deductions                                                       
      tbinc1 = max(0.d0,binc - bded)
c Income after exemptions                                                       
      tbinc2 = max(0.d0,tbinc1 - exemp)
c   calculate A INCOME; taxed at 10%; after 1990 taxed at 12%                   
      if(law.le.1996) then                                                      
        cg = 0.                                                                 
c   calculc cap gain using massachusetts exclusion,limit loss carryforward      
        cfd = 0.                                                                
        ccg = d(67)+d(69)                                                 
c   carryovers already included in gains figures                                
        if(law.le.1982)cg = d(70)-max(d(70)*gnx(law),0.0d0)               
     &   +d(68)+ccg                                                          
        if(law.ge.1983)cg = d(70)+d(68)                                   
     &    -max((d(70)+d(68))*gnx(law),0.0d0)+ccg                          
        if(ccg.le.cg) then                                                      
          cg = cg-ccg                                                           
          cfd = 0.                                                              
        else                                                                    
          cfd = min(1000.0d0,ccg-cg)                                            
          cg = max(0.0d0,cg-ccg)                                                
        endif                                                                   
        ainc = cg + max(0.0d0,d(14)+d(12)-cfd) 
      else if(law.eq.1997.or.law.eq.1998) then                                  
        ainc = d(12) + d(14)                                              
      else                                                                      
        ainc = 0.                                                               
        if(d(68).gt.0.d0) ainc = d(68)                                    
      endif
      ainc1 = ainc
      exded = 0.                                                                
      exdedc = 0.                                                               
      bagi=0.                            
      exded=-1                                              
c Specific order in which deductions/exemptions must be taken                   
      if(law.le.1989) then                                                      
       loss1=0.                                                                 
       loss2=0.                                                                 
       if(b1inc.lt.0.)loss1=b1inc                                               
       if(b2inc.lt.0.)loss2=b2inc                                               
       if(law.le.1988) then                                                     
c Part B AGI precedes section 3B deductions and exemptions
c (DOR Directive 86-27). A net loss leaves zero Part B AGI.
         if(netbiz) bagi=max(0.d0,binc)
         binc=max(0.0d0,binc-bded)                                              
         xtra=max(0.0d0,exemp-binc)                                             
         binc=max(0.0d0,binc-exemp)                                             
         ainc=max(0.0d0,ainc-(x*xtra))                                          
       else if(law.eq.1989) then                                                
c  calculate 5.375% taxable income                                              
         b1inc=max(0.0d0,b1inc+loss2)                                           
         xded=max(0.0d0,min(bded,bded-b1inc))                                   
         b1inc=max(0.0d0,b1inc-bded)                                            
         xex=max(0.0d0,exemp-b1inc)                                             
         b1inc=max(0.0d0,b1inc-exemp)                                           
c  calculate 5% taxable income                                                  
         b2inc=max(0.0d0,b2inc+loss1)                                           
         b2inc=max(0.0d0,b2inc-xded)                                            
         xex2=max(0.0d0,xex-b2inc)                                              
         b2inc=max(0.0d0,b2inc-xex)                                             
c  'x' is  marital status binary variable                                       
         ainc=max(0.0d0,ainc-(x*xex2))                                          
       endif                                                                    
      else if(law.ge.1990.and.law.le.1998) then                                 
        bagi = binc - bded                                                      
        if(bagi.lt.exemp.and.sep.eq.1) then                                     
           exded = exemp - bagi                                                 
           ainc=max(0.0d0,ainc-exded)                                           
        endif                                                                   
      endif
c Interest(other than MA State) and Dividend income (MA Sch B)                  
c Applicable to tax years beginning on or after January 1,1999,                 
c the tax rate on dividends and interst (other than interst from                
c Massachusetts banks) is LOWERED from 12% to 5.95%                             
      binc1 = 0.d0                                                              
      tbinc3 = 0.d0                                                             
      divrec = max(d(12),d(176)+d(177))                                
        excxmp =0.d0                                                             
        excxmpd=0.d0
        excxmps=0.d0
        excxmpl=0.d0
      if(law.ge.1999) then                                                      
        if(c(6).ge.0) then                                                 
          binc1 = divrec                                                        
        else                                                                    
c Taxpayer has dividends&capital loss                                           
          xlin2 = min(divrec,2000.0d0)                                          
          xlin3 = abs(min(d(68),0.0d0))                                      
          xlin4 = max(0.0d0,xlin2 - xlin3)                                      
          xlin5 = abs(c(6))                                                
          xlin6 = min(xlin4,xlin5)                                              
          binc1 = divrec-xlin6                                                  
        endif                                                                   
c Excess exemptions from Basic Income from Part 1 MA Form 1                     
        if(binc-bded.lt.exemp.and.sep.eq.1)                                     
     &  excxmp = exemp - max(0.0d0,binc-bded)                                   
        if(excxmp.gt.0.d0) then 
           excxmpd=min(excxmp,d(12))
           excxmp=max(0.d0,excxmp-excxmpd)
        endif
c Excess exemptions for STCG income
        if(excxmp.gt.0.d0) then 
           excxmps=min(excxmp,max(0.d0,ainc))
           excxmp=excxmp-excxmps
        endif                                                                   
c Excess exemptions for LTCG income                                             
        if(excxmp.gt.0.d0) then
           excxmpl=excxmp
        endif
c Part 1 of MA Schedule B                                                       
        xl9 = max(d(12),d(176) + d(177))                               
c Schedule B through line 31                                                    
        xl19 = d(68)                                                         
        xl20 = 0.d0                                                             
        xl21 = 0.d0                                                             
        xl22 = 0.d0                                                             
        xl23 = 0.d0                                                             
c guess
        wdxl5=0d0
        if(d(68).lt.0.d0) then                                               
c Taxpayer has dividends&capital loss                                           
          xl20 = min(2000.d0,min(divrec,abs(d(68))))                         
          xl21 = d(68) + xl20                                                
          if(xl21.lt.0.d0.and.d(70).gt.0.d0)                                 
     &    xl22 = min(abs(xl21),d(70))                                        
          xl23 = xl21 + xl22                                                    
        endif                                                                   
        xl24 = max(0.d0,xl19)                                                   
        xl25 = 0.d0                                                             
        if(d(68).gt.0.0d0.and.d(70).lt.0.d0)                              
     &  xl25 = min(d(68),abs(d(70)))                                      
        xl26 = xl24 - xl25                                                      
        xl27 = 0.d0                                                             
        xl28 = xl26                                                             
        xl29 = xl9                                                              
        xl30 = xl20                                                             
        xl31 = xl29 - xl30                                                      
c Schedule D through line 15                                                    
        dxl13 = d(70)                                                        
        dxl14 = xl22                                                            
        if(dxl13.ge.0.0d0) then                                                 
            dxl15 = dxl13 - dxl14                                               
        else                                                                    
            dxl15 = dxl13 + dxl14                                               
        endif                                                                   
        xl32 = 0.d0                                                             
        xl33 = xl31 - xl32                                                      
        xl34 = xl28                                                             
        xl35  = xl33 + xl34                                                     
        if(xl31.gt.0.d0.and.dxl15.lt.0) then                                    
c Worksheet for xl32 and dxl16                                                  
          wxl1 = xl29                                                           
          wxl2 = min(2000.d0,wxl1)                                              
          wxl3 = xl30                                                           
          wxl4 = max(0.d0,wxl2 - wxl3)                                          
          wxl5 = abs(min(0.d0,d(70) - xl22))                                 
          if(wxl4.le.wxl5) then                                                 
            xl32 = wxl4                                                         
          else                                                                  
            xl32 = wxl5                                                         
          endif                                                                 
        else
c This is a guess
          wdxl5=0d0
        endif                                                                   
        dxl16 = xl32                                                            
        dxl17 = dxl16 + dxl15                                                   
        dxl18 = 0.d0                                                            
        dxl19 = max(dxl17 - dxl18,0.d0)                                         
        wdxl1 = max(0.d0, xl35 )                                                
        wdxl2 = exemp                                                           
        wdxl3 = tbinc1                                                          
        wdxl4 = wdxl2 - wdxl3                                                   
        if(wdxl4.le.0.d0) then                                                  
           dxl20 = 0.d0                                                         
        else                  
           wdxl5=wdxl4                                                  
           if(wdxl1.gt.wdxl4) then 
              wdxl5 = wdxl4
           endif                                     
           if(wdxl4.ge.wdxl1) then
              wdxl5 = wdxl1 
           endif
           wdxl6 = wdxl4 - wdxl5                                                
           if(wdxl6.le.0.d0) then                                               
             dxl20 = 0.d0                                                       
           else                                                                 
             wdxl7 = max(0.d0,dxl19)                                            
             if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
             if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
           endif                                                                
        endif                                                                   
        xl33 = xl31 - xl32                                                      
        xl34 = xl28                                                             
c Part 4 of MA Schedule B (changes done 10/8/2020)                              
        xl35 = xl33 + xl34                                                      
        xl36 = wdxl5                                                                   
        xl37 = max(0.d0,xl35 - excxmp)                                          
        if(xl37.ge.d(12)) then                                               
         xl38 = divrec                                                          
        else                                                                    
         xl38 = xl37                                                            
        endif                                                                   
        xl39 = xl37 - xl38                                                      
        tbinc3 = xl38                                                           
        ainc = xl39                                                             
      endif        
c Total taxable B income                                                        
      taxbin = tbinc2 + tbinc3
      if(law.eq.2001) taxbin= max(0.0d0,taxbin-d(58)-d(59))               
c State Tax on B income (5%)                                                    
      if(law.ne.1989) then                                                      
        statxb=tab89(law)*max(0.d0,taxbin-excxmpd)  
      else                                                                      
        statxb=.05*b2inc+tab89(law)*max(0.0d0,b1inc)                           
      endif       
      rt=tab89(law)                                   
c State Tax on  A income (12%)                                                  
      if(in(law,1977,1989)) then 
         statxa=.10*ainc                                            
      elseif(in(law,1990,2022)) then 
         statxa=.12*max(0.d0,ainc-excxmps)
      elseif(law.ge.2023) then
         statxa=.085*max(0.d0,ainc-excxmps)
      endif
c Calculate C INCOME - long term capital gain income since 1997                 
      cinc = 0.                                                                 
c      if(law.ge.1997.and.d(70).ge.0) then                                   
      if(law.ge.1997.and.law.le.1998) cinc = c(15)                         
      if(law.ge.1999) then                                                      
         dxl13 = d(70)                                                       
         dxl14 = xl22                                                           
         if(dxl13.ge.0.0d0) then                                                
            dxl15 = dxl13 - dxl14                                               
         else                                                                   
            dxl15 = dxl13 + dxl14                                               
         endif                                                                  
         dxl16 = 0.d0                                                           
         if(dxl15.lt.0.d0) then                                                 
           wdxl1 = d(12)                                                     
           wdxl2 = min(wdxl1, 2000.d0)                                          
           wdxl3 = abs(min(d(68),0.d0))                                      
           wdxl4 = max(0.d0,wdxl2 - wdxl3)                                      
           wdxl5 = abs(min(d(70),0.d0))                                      
           wdxl6 = min(wdxl4,wdxl5)                                             
           dxl16 = wdxl6                                                        
         endif                                                                  
         dxl17 = dxl16 + dxl15                                                  
         dxl18 = 0.d0                                                           
         dxl19 = max(dxl17 - dxl18,0.d0)                                        
         wdxl1 = max(0.d0,xl35)                                                 
         wdxl2 = exemp                                                          
         wdxl3 = tbinc1                                                         
         wdxl4 = wdxl2 - wdxl3                                                  
         if(wdxl4.le.0.d0) then                                                 
           dxl20 = 0.d0                                                         
         else                                                                   
           if(wdxl1.gt.wdxl4) wdxl5 = wdxl4                                     
           if(wdxl4.ge.wdxl1) wdxl5 = wdxl1                                     
           wdxl6 = wdxl4 - wdxl5                                                
           if(wdxl6.le.0.d0) then                                               
             dxl20 = 0.d0                                                       
           else                                                                 
             wdxl7 = max(0.d0,dxl19)                                            
             if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
             if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
           endif                                                                
                                                                                
         endif                                                                  
         dxl21 = max(0.d0,dxl19 - dxl20)                                        
         cinc = dxl21                                                           
         cinc1 = dxl13                                                          
      endif                                                                     
                                                                                
c previous cinc lines do not work good                                          
c if(law.ge.1997.and.d(70).ge.0)cinc=max(0.d0,c(6)-exdedc)              
                                                                                
c State Tax on C income - long term capital gains income                        
      statxc = 0.                                                               
      if(law.ge.1997.and.law.le.2002) then                                      
        statxc = .05*max(0.0d0,cinc)                                            
      elseif(law.ge.2003.and.law.le.2011) then                                  
        statxc = .053*max(0.0d0,cinc)                                           
      elseif(law.ge.2012.and.law.le.2013) then                                  
        statxc = .0525*max(0.0d0,cinc)                                          
      elseif(law.eq.2014) then                                                  
        statxc = .052*max(0.0d0,cinc)                                           
      elseif(law.eq.2015) then                                                  
        statxc = .0515*max(0.0d0,cinc)                                          
      elseif(law.ge.2016.and.law.le.2018) then                                  
        statxc = .051*max(0.0d0,cinc)                                           
      elseif(in(law,2019,2020)) then                                                  
        statxc = .0505*max(0.0d0,cinc)                                          
      elseif(law.ge.2021) then
        statxc = .05*max(0d0,cinc)
      endif                                                                     
      if(law.ne.1984) then                                                      
        pretax=(statxa+statxb+statxc) * surtax(law)                             
      else                                                                      
        if(binc.gt.60000.) statxb = surtax(law)*statxb                          
        if(ainc.gt.60000.) statxa = surtax(law)*statxa                          
        pretax = statxa + statxb                                                
      endif
c only single and joint filers can receive credits                              
c for 1995 and on only single, joint and head of household                      
c can receive credits: No Tax Status or Limited Income Credit                   
      if (law.le.1994.and.law.ge.1984) then                                     
        if(mst.eq.1.or.mst.eq.7.or.mst.eq.4) then                               
          s=1                                                                   
        else if(mst.eq.2) then                                                  
          s=2                                                                   
        endif                                                                   
      elseif(law.ge.1995) then                                                  
        if(mst.eq.1) then                                                       
          s=1                                                                   
        elseif(mst.eq.2.or.mst.eq.7.or.mst.eq.4) then                           
          s=2                                                                   
        endif                                                                   
      endif                                                                     

c Massachusetts AGI                                                             
c 2021 Form 1 Line 27 AGI worksheet line 5 takes Schedule B line 35:
c interest and dividends after the capital loss offsets (xl33)
      if(netbiz) then
        agi = bagi+max(0d0,d(68)+d(70))+min(d(14),100*d(7))
      else if(law.ge.2021) then
        agi = binc+max(0d0,xl33)+max(0d0,d(68)+d(70))
     &      +min(d(14),100*d(7))
      else
        agi = binc+binc1+max(0d0,d(68)+d(70))+min(d(14),100*d(7))
      endif
c no tax status determination and sales tax credit                              
      agi = max(0.d0,agi)        
      if(law.ge.1984.and.law.le.1994) then                                      
       if(s.eq.1) then                                                          
        if(agi.le.nts(law,1)) then                                              
          ntscr=pretax                                                          
        else if((agi.le.14000..and.agi.gt.nts(law,1)).and.                      
     &    (pretax.ge..1*(agi-nts(law,1))))  then                                
          txcr=max(pretax-((agi-nts(law,1))*.1),0.0d0)                          
        endif                                                                   
       else if(s.eq.2) then                                                     
        if(agi.le.nts(law,2)) then                                              
          ntscr=pretax                                                          
        else if(agi.le.21000..and.agi.gt.nts(law,2)) then                       
           txcr=max(pretax-((agi-nts(law,2))*.1),0.0d0)                         
        endif                                                                   
       endif                                                                    
      else if(law.ge.1995) then                                                 
       if(s.eq.1) then                                                          
          if(agi.le.nts(law,1))then                                             
             ntscr=pretax                                                       
          else if(agi.gt.nts(law,1).and.agi.le.14000.) then                     
             txcr=max(0.0d0,pretax - .1*(agi - nts(law,1)))                     
          endif                                                                 
       else if(s.eq.2) then                                                     
          numdep = int(d(8))                                                 
          if(mst.eq.7.or.mst.eq.4) then                                         
            ntsr  = nts  (law,2)                                                
            licrr = licrh(law)                                                  
          elseif (mst.eq.2) then                                                
            ntsr  = nts  (law,2) + add(law)                                     
            licrr = licrm(law)
          endif             
          if (agi.le.ntsr + numdep * 1000.) then 
             ntscr = pretax     
          else if(agi.gt.ntsr+numdep*1000.and.                                  
     &    agi.le.licrr+numdep*1750.)then                                        
             txcr=max(0.0d0,pretax-0.1*(agi - ntsr - numdep*1000.))
          endif                                                                 
       endif
      else                                                                      
         scred=(8.*d(7))+(4.*d(8))                                        
      endif                                                                     
      taxbc=pretax
c   tax can not reduce income below a certain point                             
c     Credits                                                                   
      credit=ntscr + txcr + scred + min(d(38),1000.0d0)
c 4% Surtax on Taxable Income over $1,000,000
      if(law.le.2022) then 
         surt04=0d0
      elseif(law.ge.2023) then 
         stinc=max(ainc,0d0)+max(taxbin,0d0)+max(cinc,0d0)
         stinc=max(0d0,stinc-excxmpd)
         excess=max(0d0,stinc-stthres(law))
         surt04=.04*excess
      endif
      statax=max(0.0d0,pretax-credit+surt04)
c 1997-2000 State Earned Income Credit 10% of federal                          
c 2001-2015 State Earned Income Credit 15% of federal                           
c 2016+ State Earned Income Credit 23% of federal                               
      earncr = 0.d0                                                             
      if(law.ge.1997) then                                                      
        earncr = eicr(law)*c(59)                                           
        statax=statax-earncr
        credit=credit+earncr
      endif

c Child and Family Credit (CFTC) (Replaces dependent care credit)
      chcr=0
      ctc=0
      if(law.ge.2021.and.sep.eq.1) then
        num=min(2,numlt(13,d))
        chcr=min(c(204),num*ctca(law))
c Form 1 line 46: $180 per dependent under age 12, not to exceed two
        ctc=min(2,numlt(12,d))*180
        if(chcr.gt.ctc) then 
           ctc=0
        else
           chcr=0
        endif
      endif      

      credit=credit+ctc+chcr
      statax=statax-ctc-chcr

c Circuit Breaker Credit for property tax of seniors
      cbcred = 0.d0                                                             
      if(law.ge.2001.and.sep.eq.1.and.d(9).gt.0.d0) then                     
         hymax = 0.d0                                                           
         if(mst.eq.1) then                                                      
           hymax = hymaxs(law)                                                  
         else if(mst.eq.2.or.mst.eq.5) then                                     
           hymax = hymaxm(law)                                                  
         else if(mst.eq.4.or.mst.eq.7) then                                     
           hymax = hymaxh(law)                                                  
         endif                                                                  
c Schedule CB uses real estate tax paid on the principal home.
         ptax = max(d51,.25d0*d(160))
         hycb = max(0.d0,hy-blind-ageex-depex)
         if(hycb.le.hymax) then                                                 
            cbcred = max(0.d0,ptax - .1*hycb)                                   
         endif  
         cbcmax = cbmax(law)                                                    
         cbcred = min(cbcmax,cbcred)
         statax=statax-cbcred
         credit=credit+cbcred 
         rcred=cbcred
      endif                      

      taxinc = taxbin + ainc + cinc
c rebate https://www.mass.gov/info-details/chapter-62f-taxpayer-refunds#:~:text=In%20general%2C%20eligible%20taxpayers%20will,deadline%20of%20October%2017%2C%202022.
c rebate should be based on prior year tax
      rebate=0d0
      if(law.ge.2021.and.d(105).eq.0d0)rebate=max(0d0,.14031*statax)
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.122) write(*,ma22)
      return                                                                    
      end                                                                       
      subroutine matax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call matax77(d,c,statax,law)
      else
         call matax22(d,c,statax,law)
      endif
      return
      end

      subroutine matax22(d,c,statax,law) 
c 2024 guessed at xmps,xhpd,xmpo,xmplim,eicr                                 
c nts,hymax*,
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/times/zitem,ptax,txrate,h                                          
      common/xcom/xa(55)
      namelist/nml/excxmp,excxmpd,excxmps,taxinc,xlin2,
     & xlin3,xlin4,xlin5,xlin6,binc1,taxsimid,
     & statxa,statxb,statxc,
     & tbinc1,tbinc2,tbinc3,exemp,b1inc,b2inc,binc,bded
c     & xl36,xl37,xl38,xl39,cinc,cinc1,statax,ainc
      namelist/macg/xl20,xl21,xl22,xl23,xl24,xl25,xl26,xl27,xl28,xl29,
     & xl30,xl31,xl32,xl33,xl35,wdxl1,wdxl2,wdxl3,wdxl4,wdxl5,wdxl6                                                               
     & ,dxl13,dxl14,dxl15                                                

      dimension d(255), c(255)                                          
      integer s, sep                                                            
      logical in
      double precision blind, bus, ch, fica, rnt, scred, ntscr                  
      double precision ntsr, licrr,loss1,loss2                                  
      dimension xmps(2022:last),xmplim(2022:last)             
      dimension xmpd(2022:last), xmpo(2022:last)                 
      dimension eicr(2022:last)                 
c 2001+ Curcuit Breaker Credit d9>0, sep=1                                      
c cbmax,hymaxs,hymaxh,,hymaxm will have actual amounts for 2021-2023            
      dimension cbmax(2022:last),                                               
     & hymaxs(2022:last),hymaxh(2022:last),hymaxm(2022:last)                    
      dimension ctca(2022:last)
      dimension stthres(2023:last)
      data stthres/1000000d0,1053750d0,1083150d0/
      data ctca/240,310d0,440d0,las*440d0/
      data cbmax/1200.d0,2590d0,2730d0,2820d0/                                                       
c do not forget to change cbmax,hymax(s),(m),(h) for years 2022 and 23          
c hymax[shm] from Schedule CB                                                                               
      data hymaxs/64000d0, 69000d0, 72000d0,las* 75000d0/                                 
      data hymaxh/80000d0, 86000d0, 91000d0,las* 94000d0/                                 
      data hymaxm/96000d0,103000d0,109000d0,las*112000d0/
c                                                                               
      data eicr/.3d0,2*.4d0,las*.4d0/                                 
      data xmps  /3*4400.0d0,las*4400d0/                  
      data xmpd  /3*1000.0d0,las*1000d0/                                 
      data xmpo  /3* 700.0d0,las* 700d0/                                            
      data xmplim/3*8800.0d0,las*8800d0/                                           

c   condition for receiving extra exemptions                                    

      taxsimid=d(100)
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      blind=0.                                                                  
      bus=0.                                                                    
      ch=0.                                                                     
      fica=0.                                                                   
      ntscr=0.                                                                  
      rnt=0.                                                                    
      scred=0.                                                                  
      s=0                                                                       
      txcr=0.                                                                   
      rt=0.                                                                     
c  'x' is  marital status binary variable                                       
      x=0.                                                                      
      hy=c(2)+d(91)-c(79)+d(41)+xa(22)                
      if(mst.ne.3.or.mst.ne.6) x=1.                            

c Exemptions                      
      if(mst.eq.2) then                                                         
         txp=min(d(7)*xmps(law),xmplim(law))                                
      elseif(mst.eq.4.or.mst.eq.7) then 
         txp=6800                                
      else
         txp=xmps(law) 
      endif       

      edical=c(20)                                                         
      edxmp = edical*x                                                          
c Blind and Dependent Exemptions                                                
      blind=d(10)*2200.                                                      
      ageex = d(9)*xmpo(law)                                                 
      depex = d(8)*xmpd(law)                                                 
      exemp=(d(8)*xmpd(law))+(d(9)*xmpo(law))+txp+edxmp+blind             

      if(d(68).gt.0.d0) then 
         ainc = d(68)
      else
         ainc = 0.
      endif

c Income part MA Form 1                                                         
c  calculate B INCOME; taxed at approximately 5%                                
c  uses federal agi definitions (w/adjustments) from previous years             
c Form 1 line 7 uses Schedule E, including otherprop and scorp.
c Option 89 folds pbusinc and pprofinc into otherprop (taxsim.for),
c and they are counted here already, so take them out of Schedule E.
      sche=c(8)
      if(extnd(89).gt.0.and.extnd(86).eq.0) sche=sche-d(211)-d(212)
      d17 = d(17)+d(211)+sche+d(214)+d(212)+d(215)
      d17=d17+c(226)
      b1inc=d(11)+d17+d(21)
      b2inc=d(72)+d(24)+d(23)+d(20)+d(19)
      if(law.le.2023) then    
        bnkintded=100d0*d(7)                   
      else
        bnkintded=0
      endif
      binc = b1inc+b2inc+c(78)+max(0d0,d(14)-bnkintded)

c Deductions part MA Form 1                                                    
c Amount paid to Soc. Sec , Medicare
      call sstax(d,c,law)
      fica=min(2000d0,c(183))+min(2000d0,c(184))
c dependents are less than 12 y.o. or over 65 y.o.                              
      chcred = 0.d0                                                             
      depcrd = 0.d0                                                             
c d(207) -- number of children eligible for the Child Care Credit            
c d(209) -- number of dependents not eligible for EIC                        
c d(203) -- number of children eligible for the EIC                          
c d(8)   -- number of dependents                                             
      ndep13 = int(min(d(207),2.0d0))                                        
      d209 = max(d(209),d(8) - d(203))                                 

c  50% rental deduction                                                         
      if(law.ge.2023) then
         rnt=min(d(160)*.5,4000.d0/sep) 
      else
         rnt=min(d(160)*.5,3000.d0/sep) 
      endif
c deductions for fica, emp bus and moving, oth adj, and alimony
      bded=fica+rnt+d(27)+d(26)+d(30)+d(62)
      
c deductions are allowed against earned and interest income
      bded=min(bded,c(37)+d(14)+d(20)+d(72)+d(82))
c Income after deductions                                                       
      tbinc1 = max(0.d0,binc - bded)

c Income after exemptions                                                       
      tbinc2 = max(0.d0,tbinc1 - exemp)
c A INCOME; taxed at 10%; after 1990 taxed at 12%                   
      stcg = max(0d0,d(68))                                    
      exded = 0.                                                                
      exdedc = 0.                                                               
      bagi=0.                            
      exded=-1                                              
c Specific order in which deductions/exemptions must be taken                   

c Interest(other than MA State) and Dividend income (MA Sch B)
c Applicable to tax years beginning on or after January 1,1999,
c the tax rate on dividends and interst (other than interst from
c Massachusetts banks) is LOWERED from 12% to 5.95%
      binc1 = 0.d0
      tbinc3 = 0.d0
      divrec = max(d(12),d(176)+d(177))
      excxmp =0.d0 
      excxmpd=0.d0
      excxmps=0.d0
      excxmpl=0.d0
      if(c(6).ge.0) then
         binc1 = divrec
c Taxpayer has dividends&capital loss                                           
         xlin2 = min(divrec,2000.0d0)                                          
         xlin3 = abs(min(d(68),0.0d0))                                      
         xlin4 = max(0.0d0,xlin2 - xlin3)                                      
         xlin5 = abs(c(6))                                                
         xlin6 = min(xlin4,xlin5)                                              
         binc1 = divrec-xlin6                                                  
      endif                                                                   

c Excess exemptions from Basic Income from Part 1 MA Form 1                     
      if(binc-bded.lt.exemp.and.sep.eq.1)                                     
     &  excxmp = exemp - max(0.0d0,binc-bded)   
      if(excxmp.gt.0.d0) then 
         excxmpd=min(excxmp,d(12))
         excxmp=max(0.d0,excxmp-excxmpd)
      endif
c Excess exemptions for STCG income
      if(excxmp.gt.0.d0) then 
         excxmps=min(excxmp,max(0.d0,ainc))
         excxmp=excxmp-excxmps
      endif                                                                   
c Excess exemptions for LTCG income                                             
      if(excxmp.gt.0.d0) then
         excxmpl=excxmp
      endif
c Part 1 of MA Schedule B                                                       
      xl9 = max(d(12),d(176) + d(177))                               
c Schedule B through line 31                                                    
      xl19 = d(68)                                                         
      xl20 = 0.d0                                                             
      xl21 = 0.d0                                                             
      xl22 = 0.d0                                                             
      xl23 = 0.d0                                                             
c guess
      wdxl5=0d0
      if(d(68).lt.0.d0) then                                               
c Taxpayer has dividends&capital loss                                           
         xl20 = min(2000.d0,min(divrec,abs(d(68))))
         xl21 = d(68) + xl20                                                
         if(xl21.lt.0.d0.and.d(70).gt.0.d0)                                 
     &    xl22 = min(abs(xl21),d(70))                                        
        xl23 = xl21 + xl22                                                    
      endif                                                                   
      xl24 = max(0.d0,xl19)                                                   
      xl25 = 0.d0                                                             
      if(d(68).gt.0.0d0.and.d(70).lt.0.d0)                              
     &   xl25 = min(d(68),abs(d(70)))                                      
      xl26 = xl24 - xl25                                                      
      xl27 = 0.d0                                                             
      xl28 = xl26                                                             
      xl29 = xl9                                                              
      xl30 = xl20                                                             
      xl31 = xl29 - xl30 
c Schedule D through line 15                                                    
      dxl13 = d(70)                                                        
      if(dxl13.lt.0.and.xl24.gt.0) then 
         dxl14=min(-dxl13,xl25)
      elseif(dxl13.gt.0.and.xl21.lt.0) then                     
         dxl14=min(dxl13,-xl21)
      else
         dxl14=0
      endif                    
                      
      if(dxl13.ge.0.0d0) then                                                 
         dxl15 = dxl13 - dxl14                                               
      else                                                                    
         dxl15 = dxl13 + dxl14                                               
      endif                                                                   
      xl32 = 0.d0                                                             
      xl33 = xl31 - xl32                                                      
      xl34 = xl28                                                             
      xl35  = xl33 + xl34                                                     
       if(extnd(30).eq.122)write(*,macg)
      if(xl31.gt.0.d0.and.dxl15.lt.0) then                                    
c Worksheet for xl32 and dxl16                                                  
         wxl1 = xl29                                                           
         wxl2 = min(2000.d0,wxl1)                                              
         wxl3 = xl30                                                           
         wxl4 = max(0.d0,wxl2 - wxl3)                                          
         wxl5 = abs(min(0.d0,d(70) - xl22))                                 
         if(wxl4.le.wxl5) then                                                 
            xl32 = wxl4                                                         
         else                                                                  
            xl32 = wxl5                                                         
         endif                                                                 
      else
c This is a guess
        wdxl5=0d0
      endif                                                                   
      dxl16 = xl32                                                            
      dxl17 = dxl16 + dxl15                                                   
      dxl18 = 0.d0                                                            
      dxl19 = max(dxl17 - dxl18,0.d0)                                         
      wdxl1 = max(0.d0, xl35 )                                                
      wdxl2 = exemp                                                           
      wdxl3 = tbinc1                                                          
      wdxl4 = wdxl2 - wdxl3                                                   
      if(wdxl4.le.0.d0) then                                                  
         dxl20 = 0.d0                                                         
      else                  
         wdxl5=wdxl4                                                  
         if(wdxl1.gt.wdxl4) then 
            wdxl5 = wdxl4
         endif                                     
         if(wdxl4.ge.wdxl1) then
            wdxl5 = wdxl1 
         endif
         wdxl6 = wdxl4 - wdxl5                                                
         if(wdxl6.le.0.d0) then                                               
            dxl20 = 0.d0                                                       
         else                                                                 
            wdxl7 = max(0.d0,dxl19)                                            
            if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
            if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
         endif                                                                
      endif    
      xl33 = xl31 - xl32                                                      
      xl34 = xl28                                                             
c Part 4 of MA Schedule B (changes done 10/8/2020)                              
      xl35 = xl33 + xl34                                                      
      xl36 = wdxl5                                                                   
      xl37 = max(0.d0,xl35 - excxmp)                                          
      if(xl37.ge.d(12)) then                                               
         xl38 = divrec                                                          
      else                                                                    
         xl38 = xl37                                                            
      endif                                                                   
      xl39 = xl37 - xl38                                                      
      tbinc3 = xl38                                                           
      ainc = xl39                                                             

c Total taxable B income                                                        
      taxbin = tbinc2 + tbinc3

c State Tax on B income (5%)                                                    
      rt=.05d0                                  
      statxb=rt*max(0.d0,taxbin-excxmpd)

c State Tax on  A income (12%)
      if(law.eq.2022) then                                                   
         statxa=.120*max(0.d0,ainc-excxmps)
      else
         statxa=.085*max(0.d0,ainc-excxmps)
      endif
c Calculate C INCOME - long term capital gain income since 1997                 
      cinc = 0.                                                                 
      dxl13 = d(70)                                                       
      dxl14 = xl22                                                           
      if(dxl13.ge.0.0d0) then                                                
         dxl15 = dxl13 - dxl14                                               
      else                                                                   
         dxl15 = dxl13 + dxl14                                               
      endif                                                                  
      dxl16 = 0.d0                                                           
      if(dxl15.lt.0.d0) then                                                 
         wdxl1 = d(12)                                                     
         wdxl2 = min(wdxl1, 2000.d0)                                          
         wdxl3 = abs(min(d(68),0.d0))                                      
         wdxl4 = max(0.d0,wdxl2 - wdxl3)                                      
         wdxl5 = abs(min(d(70),0.d0))                                      
         wdxl6 = min(wdxl4,wdxl5)                                             
         dxl16 = wdxl6                                                        
      endif                                                                  
      dxl17 = dxl16 + dxl15                                                  
      dxl18 = 0.d0                                                           
      dxl19 = max(dxl17 - dxl18,0.d0)                                        
      wdxl1 = max(0.d0,xl35)                                                 
      wdxl2 = exemp                                                          
      wdxl3 = tbinc1                                                         
      wdxl4 = wdxl2 - wdxl3                                                  
      if(wdxl4.le.0.d0) then                                                 
         dxl20 = 0.d0                                                         
      else                                                                   
         if(wdxl1.gt.wdxl4) wdxl5 = wdxl4                                     
         if(wdxl4.ge.wdxl1) wdxl5 = wdxl1                                     
         wdxl6 = wdxl4 - wdxl5                                                
         if(wdxl6.le.0.d0) then                                               
            dxl20 = 0.d0                                                       
         else                                                                 
            wdxl7 = max(0.d0,dxl19)                                            
            if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
            if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
         endif                                                                
                                                                                
      endif                                                                  
      dxl21 = max(0.d0,dxl19 - dxl20)                                        
      cinc = dxl21                                                           
      cinc1 = dxl13                                                          

c State Tax on C income - long term capital gains income                        
      statxc = .05*max(0d0,cinc)
      pretax=statxa+statxb+statxc               
c only single and joint filers can receive credits                              
c for 1995 and on only single, joint and head of household                      
c can receive credits: No Tax Status or Limited Income Credit                   
      if(mst.eq.1) then                                                       
         s=1                                                                   
      elseif(mst.eq.2.or.mst.eq.7.or.mst.eq.4) then                           
         s=2                                                                   
      endif                                                                   

c Massachusetts AGI                                                             
c add back the Mass. bank interest deduction (AGI worksheet line 4);
c the deduction is repealed from 2024, and line 4 is reserved.
c AGI worksheet line 5 takes Schedule B interest and dividends after
c the capital loss offsets (xl33), with or without a loss
      agi = binc+max(0d0,xl33)+max(0d0,d(68)+d(70))
     &    +min(d(14),bnkintded)

c no tax status determination and sales tax credit                              
      agi = max(0.d0,agi)        
      if(s.eq.1) then                                                          
         if(agi.le.8000d0)then                                             
            ntscr=pretax                                                       
         else if(agi.gt.8000d0.and.agi.le.14000.) then                     
            txcr=max(0.0d0,pretax - .1*(agi -8000d0))                     
         endif                                                                 
      else if(s.eq.2) then                                                     
         numdep = int(d(8))                                                 
         if(mst.eq.7.or.mst.eq.4) then                                         
            ntsr  = 14400                                                
            licrr = 25200                                                 
         elseif (mst.eq.2) then                                                
            ntsr  = 14400+2000                                     
            licrr = 28700
         endif             
         if(agi.le.ntsr + numdep * 1000.) then 
            ntscr = pretax     
         else if(agi.gt.ntsr+numdep*1000.and.                                  
     &        agi.le.licrr+numdep*1750.)then                                        
             txcr=max(0.0d0,pretax-0.1*(agi - ntsr - numdep*1000.))
         endif                                                                 
      endif                                                                     
      taxbc=pretax
c   tax can not reduce income below a certain point                             
c     Credits                                                                   
      credit=ntscr + txcr + min(d(38),1000.0d0)
c 4% Surtax on Taxable Income over $1,000,000
      if(law.le.2022) then 
         surt04=0d0
      elseif(law.ge.2023) then 
         stinc=max(ainc,0d0)+max(taxbin,0d0)+max(cinc,0d0)
         stinc=max(0d0,stinc-excxmpd)
         excess=max(0d0,stinc-stthres(law))
         surt04=.04*excess
      endif
      statax=max(0.0d0,pretax-credit+surt04)
c 1997-2000 State Earned Income Credit 10% of federal                          
c 2001-2015 State Earned Income Credit 15% of federal                           
c 2016+ State Earned Income Credit 23% of federal                               
      earncr = eicr(law)*c(59)                                           
      statax=statax-earncr
      credit=credit+earncr
      chcr=0d0
c line 45 in 2022 credit for child care and other dependent expenses
c children under age13,or disapbled... Line 46 in 2022.
      numctc=numlt(13,d)
      if(sep.eq.2) then
         ctc=0d0
      elseif(in(law,2021,2022)) then
         chcr=min(min(2,numctc)*ctca(law),c(204))
c Form 1 line 46: $180 per dependent under age 12, not to exceed two
         ctc = min(2,numlt(12,d))*180.d0
         if(ctc.gt.chcr) then
            chcr=0
         else
            ctc=0
         endif
      else
         ctc=numctc*ctca(law)
      endif
      credit=credit+chcr+ctc
      statax=statax-chcr-ctc

c Circuit Breaker Credit for property tax of seniors
      cbcred = 0.d0                                                             
      if(sep.eq.1.and.d(9).gt.0.d0) then                     
         hymax = 0.d0                                                           
         if(mst.eq.1) then                                                      
           hymax = hymaxs(law)                                                  
         else if(mst.eq.2.or.mst.eq.5) then                                     
           hymax = hymaxm(law)                                                  
         else if(mst.eq.4.or.mst.eq.7) then                                     
           hymax = hymaxh(law)                                                  
         endif                                                                  
c Schedule CB uses real estate tax paid on the principal home.
         ptax = max(d51,.25d0*d(160))
         hycb = max(0.d0,hy-blind-ageex-depex)
         if(hycb.le.hymax) then                                                 
            cbcred = max(0.d0,ptax - .1*hycb)                                   
         endif  
         cbcmax = cbmax(law)                                                    
         cbcred = min(cbcmax,cbcred)
         statax=statax-cbcred
         credit=credit+cbcred 
         rcred=cbcred
      endif                      

      taxinc = taxbin + ainc + cinc
c rebate https://www.mass.gov/info-details/chapter-62f-taxpayer-refunds#:~:text=In%20general%2C%20eligible%20taxpayers%20will,deadline%20of%20October%2017%2C%202022.
c rebate should be based on prior year tax
      rebate=0d0
      if(law.ge.2021.and.d(105).eq.0d0)rebate=max(0d0,.140312*statax)
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.-10) write(8,nml)
      return                                                                    
      end                                                                       
