
       

      subroutine cotax77(d,c,statax,law)                                  
c shouldn't use d210 for ctc since age of eligibility is different.
c rate(2024) is temporary, returns to 4.4% in 2025
c for 2022 changed child care,added 2014-2020 low income childcare
c itemized deduction limitation,new rate,need to work on property tax credit
c and senior property tax credit but maybe not important because of low
c income limit. Why is pmax(2,*) not used?
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/xcom/t(55)
      common /psubr/ dummy(13),extnd(0:100)
      common/mrhc/mrh
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      double precision foodcr,foody,fuelcr,minex,itc                            
      integer ym,dm,sep                                                         
      dimension fd(255),saved(255)
      common/newshr/fed(255)
      common/cficachg/foasdi,femtx
      logical in,eldt55,eldt65,elds55,elds65
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision mill
      dimension regctca(2,4)
      data
     & regctca/25000d0,1200d0,50000d0,600d0,75000d0,200d0,1d20,0d0/
      dimension d(255), c(255), crtab(2,3),coctc(2022:2023)                              
      dimension pmax(1977:1997,4),ylim(1977:1997,2),fmax(1977:1997,4),          
     & pnsion(1977:last),rate(1977:last),reic(1999:last)                                                        
      dimension tab77(2,11),aif(1977:1986),tab79(2,11),tab84(2,11)              
      dimension surtax(1977:1986)
c child care credit                                                             
      dimension ch96(2,4),ch99(2,2),ch00(2,2)                                   
c sales tax refund                                                              
      dimension ref97(2,3),ref98(2,4),ref99(2,6),ref00(2,6),ref01(2,6),         
     &ref15(2,6),ref21(2,6),ref22(2,6)             
      dimension ctca(2,4,2,2024:last)      
      dimension tabor(2,6,2021:last)
      dimension age5fatct(2,16,2024:last),age5fatcj(2024:last)
c Age 5 and under family affordability tax credit table from 
c DR 0104CN_2024
      data age5fatct/
     4   15000,3200,  20000,2980,  25000,2760,  30000,2540,  
     &   35000,2320,  40000,2100,  45000,1880,  50000,1660,  
     &   55000,1440,  60000,1220,  65000,1000,  70000, 780,  
     &   75000, 560,  80000, 340,  85000, 120,  1d20 ,   0,
     5   15000,3273,  20000,3048,  25000,2823,  30000,2598, 
     &   35000,2373,  40000,2148,  45000,1923,  50000,1698, 
     &   55000,1473,  60000,1248,  65000,1023,  70000, 798, 
     &   75000, 573,  80000, 348,  85000, 123,  1d20 ,   0/
      data age5fatcj/10000d0,11000d0/
 
      data ctca/
     4 25000d0,1200d0, 50000d0,600d0, 75000d0,200d0, 1d20,0d0,
     j 35000d0,1200d0, 60000d0,600d0, 85000d0,200d0, 1d20,0d0,
     5 26000d0,1200d0, 51000d0,600d0, 77000d0,200d0, 1d20,0d0,
     j 36000d0,1200d0, 61000d0,600d0, 87000d0,200d0, 1d20,0d0/
      data coctc/1500d0,1600d0/
c single amount only - joint is just double
      data tabor/
     1  44000.d0, 37.d0,  88000.d0, 49.d0, 139000.d0, 56.d0,
     & 193000.d0, 68.d0, 246000.d0, 74.d0,     1.d20,117.d0,
     2  48000.d0,153.d0,  95000.d0,208.d0, 151000.d0,234.d0,
     & 209000.d0,285.d0, 268000.d0,300.d0,     1.d20,486.d0,
     3 10*0d0, 1d20,800d0,
     4  53000d0,177d0,  105000d0,240d0, 166000d0,277d0,
     & 233000d0,323d0,  302000d0,350d0,     1d20,565d0,
     5  54000d0, 20d0,  110000d0, 26d0, 176000d0, 30d0,
     & 250000d0, 36d0,  329000d0, 38d0,     1d20, 62d0/  

      data rate/22*.05,.0475,19*.0463,.045,.0455,.045,
     2  2*.044d0,.0425d0,.044d0/
c source for 2023-4 reic is str 6dec2023page4 and 29may2024                                       
      data reic/.085d0,2*.1d0,13*0.d0,7*.1d0,.2d0,2*.5d0,las*.5d0/
      data ch96/25000.d0,.5d0,35000.d0,.3d0,60000.d0,.1d0,1.e20,0.d0/           
      data ch99/60000.d0,.5d0, 1.e20,0.d0/                                      
      data ch00/64000.d0,.7d0, 1.e20,0.d0/                                      
      data ref97/15000.d0, 37.d0,100000.d0, 60.d0,   1.e20, 80.d0/              
      data ref98/20000.d0,142.d0, 50000.d0,195.d0,95000.d0,276.d0,              
     & 1.e20,384.d0/                                                            
      data ref99/25000.d0,159.d0, 50000.d0,212.d0,75000.d0,244.d0,              
     &          100000.d0,290.d0,125000.d0,312.d0,   1.e20,502.d0/              
      data ref00/26000.d0,182.d0, 53000.d0,245.d0,78000.d0,288.d0,              
     &          103000.d0,325.d0,126000.d0,363.d0,   1.e20,574.d0/              
      data ref01/27000.d0,144.d0, 56000.d0,187.d0,83000.d0,220.d0,              
     &          110000.d0,252.d0,135000.d0,283.d0,   1.e20,451.d0/              
      data ref15/36000.d0, 13.d0, 77000.d0, 18.d0,120000.d0,21.d0,              
     &          163000.d0, 23.d0,204000.d0, 24.d0,   1.e20, 41.d0/              
      data ref21/44000.d0, 37.d0, 88000.d0, 49.d0,139000.d0,56.d0,              
     &          193000.d0, 68.d0,246000.d0, 74.d0,   1.e20,117.d0/              
      data ref22/48000.d0,153.d0,95000.d0,208.d0,151000.d0,234.d0,
     &          209000.d0,285.d0,268000.d0,300.d0,   1.e20,486.d0/  
      data tab77/  1000.0d0, 2.50d0, 2000.0d0, 3.0d0,                           
     & 3000.0d0, 3.50d0, 4000.0d0, 4.00d0, 5000.0d0, 4.50d0,                    
     & 6000.0d0, 5.0d0, 7000.0d0, 5.50d0, 8000.0d0, 6.0d0,                      
     & 9000.0d0, 6.50d0,10000.0d0,7.0d0, 1.e20, 7.50d0/                         
      data tab79/  1000.0d0, 2.50d0, 2000.0d0, 3.0d0,                           
     & 3000.0d0, 3.50d0, 4000.0d0, 4.0d0, 5000.0d0, 4.50d0,                     
     & 6000.0d0, 5.0d0, 6500.0d0, 5.50d0, 8000.0d0, 6.0d0,                      
     & 9000.0d0, 6.50d0,10000.0d0,7.50d0, 1.e20, 8.0d0/                         
      data tab84/  1000.0d0, 3.0d0, 2000.0d0, 3.50d0, 3000.0d0, 4.0d0,          
     & 4000.0d0, 4.50d0,5000.0d0, 5.0d0, 6000.0d0, 5.50d0, 6500.0d0,            
     & 6.0d0, 8000.0d0, 6.50d0, 9000.0d0, 7.0d0, 10000.0d0,7.50d0,              
     &1.e20, 8.0d0/                                                             
      data surtax/2*1.0d0,.90d0,.80d0,.840d0,5*1.0d0/                           
      data aif/1.0d0,1.060d0,1.13420d0,1.2362780d0,1.335180d0,                  
     &4*1.4152910d0,1.420d0/                                                    
c pmax,fmax,ylim,aif,pnsion, and surtax not used after 1986                     
c pmax contains variables used in computing the property tax credit:            
c   max credit, income exemption for married & single, rent percent             
      data pmax/3*410.0d0,18*500.0d0, 4300.0d0,2*6700.0d0,18*8700.0d0,          
     & 3000.0d0,2*3300.0d0, 18*5000.0d0,  3*.10d0,18*.20d0/                     
c fmax contains the same for fuel tax credit                                    
      data fmax/21*160.0d0, 4300.0d0,2*6700.0d0,18*8700.0d0,3000.0d0,           
     & 2*3300.0d0,18*5000.0d0, .04d0,20*.064d0/                                 
c ylim contains income limits for the property tax & fuel credit                
      data ylim/8300.0d0,2*10800.0d0,18*11200.0d0,3*7300.0d0,                   
     & 18*7500.0d0/                                                             
      data crtab / 3000.0d0, 16.0d0, 4000.0d0, 11.0d0, 1.e20, 7.0d0 /           
      data pnsion/3000.d0,4000.d0,3*5000.d0,18*20000.d0,25*24000.d0,            
     & las*24000.d0/                                                                    
      mst = int(d(2))               
      sep = 1
      deduc=0.d0                                                                   
      fedded=0.d0
      strbt=0.d0
      penexc=0.d0
c The standard deduction trial keeps property tax outside d.
      paidprop=d51
      if(int(extnd(49)).eq.51) paidprop=0d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      txp = d(7)                                                             
      if(law.le.1986) then                                                      
c indexing from 1978 to 1982. legislative discretion.                           
         rt=0.                                                                   
c AGI                                                                           
         agi=c(2)-d(22)                                                  
c alimony                                                                       
         if(law.le.1979)agi=agi-(6.65*d(38))                                  
c res energy                                                                    
c        if(law.ge.1978)agi=agi-c(76)                                        
         if(law.ge.1979.and.law.le.1983)agi=agi-xjobs(d,law)                  
         if(law.ge.1982.and.law.le.1986)agi=agi+c(32)                       
c interest and dividend income exclusions                                       
         if(law.ge.1980) then                                                    
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
            iexyr=int(d(101))
            if(int(extnd(49)).eq.14) iexyr=law
            agi=agi+divexc(d,c,iexyr)
            agi=agi-twn(d(14),0.0d0,200.d0*d(7))                            
            agi=agi-twn(d(12),0.0d0,200.d0*d(7))                            
         endif                                  
c pnsion exclusions 
         penlim=pnsion(law)
         if(law.ge.2022.and.max(d(205),d(206)).gt.65d0) then 
            penlim=max(pnsion(law),c(79))
         endif     
         if(d(9).gt.0) agi=agi-twn(                                               
     &      d(20)+d(72)+c(79),0.0d0,txp*penlim)
c Federal Tax Deduction
         if(law.le.1977.or.mrh.eq.1) then 
            aftax=c(52)-c(58)-c(59)                  
            fedded=max(aftax,0.0d0)                  
            taxmax=fedded                                                           
            if(agi.gt.0.and.c(2).gt.0) then                                    
               fedded=twn(fedded*(agi/c(2)),0.0d0,taxmax)                       
            endif
         endif
c  Standard Deduction                                                           
         ag=max(0.0d0,agi)                                                       
         if(law.le.1979) then                                                    
            if(mst.ne.3.and.mst.ne.6) then                                      
                minex=(1000.0d0*aif(law))/sep                                   
                stded=min(.1*ag,(1000.0d0*aif(law))/sep)                        
                sub=(c(68)*100.0d0)                                        
                sub=sub+.5*max(0.0d0,(ag-(1000.0d0+c(68)*750.0d0)))        
                sub=max(0.0d0, 800.0d0-sub)                                     
                allow = 200.0d0 +(100.0d0*c(68))+sub                       
                allow=min(1000.0d0*aif(law),allow)                              
                stded=max(stded,allow)                                          
            elseif(mst.eq.3.or.mst.eq.6) then                                   
                allow=aif(law)*min(500.0d0,100.0d0+(c(68)*100.0d0))        
                minex=500.0d0*aif(law)                                          
                stded = min(500.0d0*aif(law),.1d0*ag)                           
                stded=max(stded,allow)                                          
            endif                                                                
         elseif(law.ge.1980) then                                                
            stded=(1000.0d0*aif(law))/sep                                        
            minex=stded                                                          
         endif                                                                   
c state and loc var left out on purpose                                         
         xitded = 0.d0                                                           
         if(extnd(30).gt.0.and.c(26).gt.0)                                 
     &      xitded = c(24)-d(50)*c(24)/c(30)                      
c gasoline tax: arbitary distance assumed                                       
            xitded=xitded+(49*d(7))+(26*d(8))                                 
            if(law.ge.2022)xitded=min(30000.d0*d(7),xitded)
            deduc=max(xitded,stded)
c       Exemptions                                                              
            if(law.eq.1977) then                                                    
               exemp = 750.0d0*c(68)                                          
            else                                                                    
               exemp = 850.0d0*aif(law)*c(68)                                 
            endif                                                                   
            minex=minex+exemp                                                       
            taxinc=max(0.0d0,agi-deduc-exemp-fedded)                       
            if(law.le.1978)call look(tab77,taxinc,11,n,statax,             
     &         aif(law),0.0d0,rt,d)                                                       
            if(law.gt.1978.and.law.le.1983) call look(tab79,
     &         taxinc,11,n,statax,aif(law),0.0d0,rt,d)                                         
            if(law.ge.1984.and.law.le.1986) call look(tab84,
     &         taxinc,11,n,statax,aif(law),0.0d0,rt,d)                                         
c  surtax                                                                       
            divint=d(12)+d(14)        
            statax=statax*surtax(law)                  
            if(law.le.1978) then                                        
               statax=statax+.02*max(divint- 5000.d0*d(7),0.d0)        
            elseif(law.ge.1979) then                                                
               statax=statax+.02*max(divint-15000.0d0*d(7),0d0)        
            endif                                                                   
         else if(law.ge.1987) then                                                 
            agi = c(2)                                                       
c DR 0104AD line 1 uses the refund included on Schedule 1.
            refund=d(22)
            if(law.eq.2021.and.int(extnd(49)).eq.22) refund=0d0
            taxinc=max(0d0,c(29)-refund)
c CRS 39-22-104(3)(o) first applies in 2021. Remove TAXSIM's
c dividend marker before comparing with the filing status limit.
            if(law.eq.2021) then
               fedagi=cleanfagi(d,c)
               fedagi=anint(100d0*fedagi)/100d0
               qbcut=500000d0
               if(mst.eq.2) qbcut=1000000d0
               if(fedagi.gt.qbcut) taxinc=taxinc+c(181)
            endif
c unemployment compensation if fully taxable in 2020                            
            if(law.eq.2020) then                                                   
               taxinc = max(0.0d0,c(29)-d(22)+d(82)-c(78))         
            endif
            if(law.ge.2023.and.agi.gt.300000d0) then 
               sttaxr=c(201)
               deduc=max(c(3),c(24))
               addback=max(0d0,deduc-12000-sttaxr)
               if(mst.eq.2) addback=max(0d0,deduc-16000-sttaxr)
               taxinc=taxinc+addback
            endif
c DR 0104 line 2, CRS 39-22-104(3)(d). c(177) is saved before
c the itemized trial can zero c(3). Use zero for separate filers.
c TAXSIM lacks the other return for FYI Income 4's two-spouse test.
            fsded=c(177)
            if(sep.eq.2) fsded=0d0
c HB 01-1364 sec. 2. From 2000 use twice the single basic amount
c plus joint age and blindness additions. From 2003 the federal
c joint amount already does this. Apply the same threshold to
c the marriage penalty subtraction under (4)(j) and (k).
            if(mst.eq.2.and.in(law,2000,2002)) then
               extra=2d0*zbrack(1,law)-zbrack(2,law)
               fsded=fsded+extra
               if(c(26).eq.0d0) then
                  taxinc=max(0d0,taxinc-extra)
               elseif(c(24).gt.c(177)) then
                  taxinc=max(0d0,taxinc-max(0d0,fsded-c(24)))
               endif
            endif
            if(c(26).gt.0.and.law.ge.1992) then
c Schedule A line 5 (5a from 2018). d(50) can contain sales tax.
c Use the federal year and omit any input excluded by option 49.
               axamt=0d0
               if(d(101).ge.2018d0) then
                  i49=int(extnd(49))
                  realty=d(51)
                  personal=d(54)
                  if(i49.eq.51) realty=0d0
                  if(i49.eq.54) personal=0d0
c Check uncapped line 5d for a federal sales tax election under
c option 79. Property taxes take priority under the line 5e cap.
                  if(c(208).eq.0d0.and.i49.ne.50
     &               .and.c(217).eq.realty+d(50)+personal)
     &               axamt=min(d(50),c(215)-realty-personal)
               elseif(c(208).eq.0d0.and.c(215).eq.c(217)) then
                  axamt=c(215)
c FYI Income 4 (12/13), C1-C6. Allocate the Pease reduction
c among the deductions subject to it. c(24) is already net.
                  if(c(35).gt.0d0) axamt=axamt*(1d0-c(34)/c(35))
               endif
               adback=max(0d0,min(axamt,c(24)-fsded))
               taxinc=taxinc+adback
            endif
c Pension subtraction, CRS 39-22-104(4)(f), from 1989. Each person
c aged 55 or older has a cap, whether or not the filer itemizes.
c HB 99-1151 raises the cap at 65 to $24,000 from 2000.
        if(law.ge.1989) then
           cap65=pnsion(law)
           pension=d(20)+d(72)+c(79)
c Taxable social security is in pension, under the same cap
           ssat=0d0
           eldt55=d(205).ge.55
           elds55=d(206).ge.55
           eldt65=d(205).ge.65
           elds65=d(206).ge.65
           if(eldt55.neqv.elds55) then 
               pent=pension
               pens=0
           elseif(eldt55) then
               pent=pension/2
               pens=pension/2
           else
               pent=0
               pens=0
           endif

           pension=d(20)+d(72)+c(79)
           call penalloc(d,pension,55,retirt,retirs)
           if(eldt65) then
              subtrt=min(max(0d0,cap65-ssat),retirt)
           elseif(eldt55) then
              subtrt=min(max(0d0,20000d0-ssat),retirt)
           else
              subtrt=0
           endif
           if(elds65) then
              subtrs=min(cap65,retirs)
           elseif(elds55) then
              subtrs=min(max(0d0,20000d0),retirs)
           else
              subtrs=0
           endif
           penexc=subtrt+subtrs
c Without ages, a count of people 65 or older gives each filer a cap.
           if(law.le.2020.and.d(205)+d(206).eq.0d0.and.
     &        d(9).gt.0d0) penexc=twn(pension,0d0,cap65*txp)
         endif
         taxinc=max(0.0d0,taxinc-penexc)
c 2001+ Qualifying Charitable Contributions                                     
         if(law.gt.2001.and.c(26).lt.1.and.
     &      (law.lt.2011.or.d(105).eq.0))
     &      taxinc = max(0.0d0,taxinc-max(0.0d0,c(23)-500))
         statax = rate(law)*taxinc
         rt = rate(law)
         if(law.le.1999) then                                                    
            altax=.0375*max(0.0d0,c(69)-c(40))                          
         else                                                                    
            altax=.0347*max(0.0d0,c(69)-c(40))                          
         endif                                                                   
         statax=statax + max(altax-statax,0.0d0)                                 
      endif
      taxbc=statax 
c     Credits                                                                   
      gcred=0
      credit=0.                                                                 
      fuelcr=0.                                                                 
      foodcr=0.                                                                 
      foody=0.                                                                  
      propcr=0.                                                                 
      encr=0.                                                                   
      itc=0.                                                                    
      rebate=0.
      stref=0.                                                                     
      chcr = 0.                                                                 
      if(law.le.1986) then                                                      
        ag=max(0.0d0,agi)                                                       
        foody=ag/max(1d0,d(7)+d(8))
        mst = int(d(2))                                                      
        if(law.le.1979) then                                                    
          foodcr=(d(7)+d(8))*nint(tablki(crtab,3,foody,d)*             
     &     aif(law))                                                            
          if(law.ge.1978) then                                                  
            if(mst.eq.3.or.mst.eq.6)foodcr=crtab(2,3)*(d(7)+d(8))         
          endif                                                                 
        endif                                                                   
        if(law.ge.1980.and.law.le.1986)encr=min(d(38),3400.0d0)              
        itc=.1*d(33)                                                         
        if(law.le.1978) then                                                    
          itc=0.                                                                
        else if(law.eq.1979) then                                               
          itc=min(itc,5000.d0/sep)                                              
        else if(law.eq.1980.or.law.eq.1981) then                                
          if(law.eq.1981)itc=.15*d(33)                                       
          itc=min(itc,37000.d0/sep)                                             
        else if(law.ge.1982.and.law.le.1986) then                               
          itc=min(itc,10000.d0/sep)                                             
        endif                   
        ym=0                                                                    
        dm=0                                                                    
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then                   
          dm= 3                                                                 
          ym=2                                                                  
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then                          
          dm=2                                                                  
          ym=1                                                                  
        endif                                                                   
c  income for property credit purposes is larger than agi                       
        if(d(9).gt.0.or.d(10).gt.0.or.mst.eq.5) then                      
          hhy = d(159)
          if(law.eq.1977) hhy=anint(100d0*hhy)/100d0
          if(mst.eq.3.or.mst.eq.6) hhy=hhy*2.                                   
          if(hhy.le.ylim(law,ym)) then                                          
            propcr=max(pmax(law,1)-max(0.0d0,(hhy-pmax(law,dm)))*               
     &       pmax(law,4),0.0d0)                                                 
c HB 77-1197 and 80-1264 base the credit on property tax paid.
            propcr=min(propcr,(paidprop+.2*d(160)))
c           rent used as proxy for heat expense.                                
            if(law.ge.1979.and.law.le.1986)then                                 
              fuelcr=max(fmax(law,1)-(hhy-fmax(law,dm))*                        
     &         fmax(law,4),0.0d0)                                               
              fuelcr=min(fuelcr,(.1*d(160)))                                 
            endif                                                               
         endif                                                                  
        endif                                                                   
      endif
c HB 77-1726 gives homeowners 10% of tax paid, at least $25.
c Only tax still uncovered by the elderly or disabled rebate
c qualifies for additional relief. Dependents cannot claim it.
      if(law.eq.1977.and.d(105).eq.0.and.paidprop.gt.propcr) then
         propcr=min(paidprop,propcr+max(25d0,.1d0*paidprop))
      endif
c Senior Housing Credit
c most elderly will not be eligible according to this:. 
c https://tax.colorado.gov/income-qualified-senior-housing-income-tax-credit                             

      if(d(9).gt.0.and.(law.eq.2022.or.law.eq.2024)) then
         exc=ceil(max(0d0,c(2)-25000d0)/500d0)
         if(int(d(7)).eq.1) then 
            shcred=max(0d0,800-8d0*exc)
         elseif(int(d(7)).eq.2) then 
            shcred=max(0d0,800-4d0*exc)
         endif
      else
         shcred=0d0
      endif

c 1997-2001 and 2005, 2015 State Sales Tax Refund      
c CRS 39-22-120(4) uses federal AGI. From 1999, 39-22-2003(1.5)
c adds excluded benefits, so taxable SS and its phase-in cancel.
      if(law.eq.1997.or.law.eq.1998) then
         raw=c(2)
         clean=cleanfagi(d,c)
      else if(in(law,1999,2001).or.law.eq.2015) then
         raw=c(2)-c(79)+d(91)
         clean=raw-agimill(int(d(101)))
      endif
c Keep interpolation below the last inclusive tier in smooth mode.
      if(law.eq.1997)  then                                                     
        coagi=bandtop(raw,clean,ref97(1,2),1d0,d)
        stref = tablki(ref97,3,coagi,d)                                         
      else if (law.eq.1998)  then                                               
        coagi=bandtop(raw,clean,ref98(1,3),1d0,d)
        stref = tablki(ref98,4,coagi,d)                                         
      else if (law.eq.1999)  then                                               
        coagi=bandtop(raw,clean,ref99(1,5),1d0,d)
        stref = tablki(ref99,6,coagi,d)                                         
      else if (law.eq.2000)  then                                               
        coagi=bandtop(raw,clean,ref00(1,5),1d0,d)
        stref = tablki(ref00,6,coagi,d)                                         
      else if (law.eq.2001)  then                                               
        coagi=bandtop(raw,clean,ref01(1,5),1d0,d)
        stref = tablki(ref01,6,coagi,d)                                         
      else if (law.eq.2005)  then                                               
        stref = 15.d0                                                              
      else if (law.eq.2015)  then                                               
        coagi=bandtop(raw,clean,ref15(1,5),1d0,d)
        stref = tablki(ref15,6,coagi,d)                                         
      else if (law.eq.2021)  then
c 2021 DR 0104 lines 27-28 add whole-dollar federal AGI and nontaxable
c Social Security; line 32 tiers include each band's upper dollar.
c Strip TAXSIM's synthetic $.001 dividend and any SS phase-in shift.
        mill=0d0
        ifedyr=int(d(101))
        if(.not.ispuf.and.int(extnd(49)).ne.12.and.ifedyr.ge.1987.and.
     &     ifedyr.ne.2001.and.ifedyr.ne.2002)
     &     mill=min(.001d0,max(0d0,c(4)))
        slope=1d0
        ssmill=0d0
        if(ifedyr.ge.1987.and.c(91).gt.0d0.and.c(227).eq.0d0) then
           slope=c(91)
           if(c(105).gt.0d0.and.c(121).eq.0d0.and.c(127).eq.0d0)
     &        ssmill=max(0d0,(slope-1d0)*mill)
        endif
        agim=c(2)-mill*slope
        ssnt=d(91)-(c(79)-ssmill)
        coagim=agim+ssnt
        tol=0d0
        if(mill.gt.0d0) tol=64d0*epsilon(1d0)*
     &     max(1d0,abs(c(2))+abs(d(91)))
        tabagi=anint(agim+sign(tol,agim))+anint(ssnt+sign(tol,ssnt))
        if(int(extnd(88)).gt.0.or.tabagi.ge.ref21(1,5)) then
           do itab=1,5
              if(tabagi.le.ref21(1,itab)) exit
           enddo
           stref=ref21(2,itab)
        else
           stref=tablki(ref21,6,coagim,d)
        endif
c      else if (law.eq.2022) then 
c        stref = tablki(ref22,6,coagi,d)                                         
c      else if (law.ge.2023) then
c        stref = 800d0
      else
        stref = 0d0
      endif                                                                     
      if(stref.gt.0d0) strbt=stref*ncotabor(d,c,law,taxinc,altax)

      ctc = 0.                                                                

c Colorado Child Care Credit 1996+ refundable                                   
      chcr = 0.d0
      if(d(7).eq.2) then
         earnmin=max(0d0,min(c(211),c(212)))
      else
         earnmin=max(0d0,c(211))
      endif
      if(in(law,1996,2010)) then
         chcare=min(earnmin,c(53),max(0d0,c(52)-d(34)))
      endif
      agix = max(0.d0,c(2))
      if(law.eq.1996.or.law.eq.1997) then                        
        agix=bandtop(agix,cleanfagi(d,c),ch96(1,3),.01d0,d)
        chcr=chcare*tablki(ch96,4,agix,d)
      elseif(in(law,1998,2001)) then
         n6=numlt(6,d)
         ifedyr=int(d(101))
c Keep prior treatment when no tax remains for the federal CTC.
         if(n6.gt.0.and.ifedyr.ge.1998.and.c(81).le.0d0.and.
     &      (c(52).le.c(53)+d(34).or.c(93).gt.0d0)) then
            if(law.eq.1998) then
               chcr=.5d0*chcare
            elseif(law.eq.1999) then
               chcr=chcare*tablki(ch99,2,agix,d)
            else
               chcr=max(0d0,chcare*tablki(ch00,2,agix,d))
               ctc=300d0*n6
            endif
         else
c SB 98-158 and HB 00-1351 exclude AGI starting at 60001
c and 64001. Federal care already reflects earnings and tax.
            agix=wcent(cleanfagi(d,c),d)
            chcare=c(53)
            if(ifedyr.le.1986) chcare=c(176)
            if(ifedyr.lt.1998.or.c(81).le.0d0) n6=0
c Do not make itemizing worthwhile solely by creating
c federal tax where the standard deduction left none.
            if(law.lt.2000.and.n6.gt.0.and.d(4).eq.-1d0.and.
     &         int(extnd(51)).eq.0.and.c(24).lt.c(177).and.
     &         200d0*n6.gt..5d0*chcare) then
               saved=fed
               soasdi=foasdi
               semtx=femtx
               fd=d
               fd(4)=-2d0
               call nlaw(fd,ifedyr)
c An itemizer already ahead on care alone can claim both.
               stdtax=fed(1)+rt*max(0d0,fed(29)-refund)
     &                -.5d0*fed(53)
               if(fed(81).le.0d0.and.fed(52).le.fed(53)+fd(34)
     &            .and.c(1)+statax-.5d0*chcare.ge.stdtax) n6=0
               foasdi=soasdi
               femtx=semtx
               fed=saved
            endif
            if(agix.lt.60001d0) then
               ctc=200d0*n6
               chcr=max(0d0,.5d0*chcare-ctc)
c Each portion has its own offset and zero floor.
               if(law.ge.2000.and.chcare.gt.0d0) then
                  ctc=ctc+100d0*n6
                  chcr=chcr+max(0d0,.2d0*chcare-100d0*n6)
               endif
            elseif(law.ge.2000.and.agix.lt.64001d0.and.
     &             chcare.gt.0d0) then
               ctc=300d0*n6
               chcr=max(0d0,.7d0*chcare-ctc)
            endif
         endif
      elseif(in(law,2002,2010)) then
c Form 104CR: "Round all dollar amounts to the nearest dollar".
         agix=bandtop(agix,cleanfagi(d,c),ch96(1,3),1d0,d)
         chcr = chcare*tablki(ch96,4,agix,d)
      elseif(law.ge.2011) then
c DR 0347 Table A includes each upper end through 2018.
         agix=cleanfagi(d,c)
         if(int(extnd(88)).gt.0) agix=anint(100d0*agix)/100d0
         pct=.5d0
         if(law.le.2018)
     &      pct=tablk3(ch96,4,nearest(max(1d0,agix),-1d0),d)
         chcr=cocare(d,c,law,agix,pct)
      endif        
      x=0.d0
      if(in(law,2022,2023)) then
         ctcx=0.d0
         if(mst.eq.2) ctcx=10000.d0
c Only a resident with a federal child credit gets this one (C.R.S.
c 39-22-129(3)). Someone who can be claimed has no dependents.
c "$25,000 or less" and so on: each band includes its upper end.
         cfagi=cleanfagi(d,c)
         if(int(extnd(88)).eq.1) then
            cfagi=wdollar(cfagi,d)
         else
            cfagi=wcent(cfagi,d)
         endif
         if(cfagi.le.75000.d0+ctcx.and.d(105).le.0d0) then
            x3=d(210)*2000.d0
            x4=c(52)
c The care credit of 2021 is refundable: it takes nothing off x4.
            x5=c(53)
            if(int(d(101)).eq.2021) x5=0d0
c The credit for the elderly comes before the child credit too.
            x5=x5+c(240)
            x6=max(0d0,x4-x5)
            x7=min(x6,x3)
            x8=x3-x7
            x9=coctc(law)*d(210)
            x10=min(x8,x9)
c Without nonprop, as in the federal credit. A federal year before
c 1987 (option 79) doesn't set c(255).
            x11=c(255)
            if(d(101).lt.1987d0) x11=c(37)
            x12=max(x11-2500.d0,0.d0)
            x13=.15*x12
c DR 0104CN Section C/D: line 21 is the smaller of line 10 and line
c 13 (the 15% earned income limit), or for 3+ children (line 9 at
c least $4,500) of line 10 and line 19 = larger of line 13 and line 18
c (social security and Medicare taxes less the EIC), as Schedule 8812
            x19=x13
c The payroll amount counts half of self-employment tax.
            if(x9.ge.4500d0) x19=max(x13,max(0d0,c(253)-c(59)))
            x21=min(x10,x19)
            x22=x7+x21
            if(cfagi.le.25000.d0+ctcx) then
               ctcpc=.6d0
            elseif(cfagi.le.50000.d0+ctcx) then
               ctcpc=.3d0
            else
               ctcpc=.1d0
            endif
            ctc=x22*ctcpc
         endif

c Child Tax Credit and Family Affordability Tax Credit (str 12jun2024)
c DR 0104CN
c joint income brackets are just fage5fatcj less than singles.
c older child credit is fixed ratio of younger child credit. 
      elseif(law.ge.2024) then 
         if(sum(t(43:52)).gt.0d0) then
            n6=numlt(6,d)
            n16=numlt(17,d)-n6
         else
            n6=0
            n16=numlt(17,d)
         endif
         fatcr=n6*tablki(ctca(1,1,max(1,int(d(7))),law),4,agi,d)
         adjagi=agi-(d(7)-1)*age5fatcj(law)
         fatc=tablki(age5fatct(1,1,law),16,adjagi,d)
         fatc6=n6*fatc
         fatc16=n16*fatc*2400d0/3200d0
         ctc=fatcr+fatc6+fatc16
      endif

c Earned Income Credit 1999-2001 and 2015+                                      
      earncr = 0.                                                               
      if(law.ge.1999.and.d(3).ne.2d0) earncr=reic(law)*c(59)

c TABOR (Sales Tax) Credit (see stref)
c      if(law.le.2020) then
         taborcr=0.
c      elseif(law.ge.2021) then
c         y=agi+d(91)-c(79)
c         taborcr=tablki(tabor(1,1,law),6,y,d)
c      endif

c Income Qualified Senior Housing Credit 
c https://www.douglas.co.us/documents/hb24-1052-senior-housing-income-tax-credit.pdf/
c this should apply separately to mfs-combined returns
      ptc=0d0
c      if(d(9).gt.0.d0) then 
c         if(law.eq.2022) then 
c            ptc=max(0d0,1000-max(0d0,agi-25000)*.02)
c         elseif(law.ge.2024) then 
c             exc=max(0d0,agi-25500d0)
c             if(int(d(7)).eq.2) then 
c                crate=6d0/500d0
c             else
c                crate=8d0/500d0
c             endif          
c             ptc=max(0d0,d(7)*400d0-exc*crate)
c         endif
c      endif
      pcred=ptc
      credno=min(taxbc,propcr+fuelcr+foodcr+itc+encr)
      taxbc=statax
      statax=max(0.0d0,statax-credit)
      gcred=strbt
      credref=(earncr+chcr+ctc+shcred+gcred)
c 1977 Form 104 lines 17 and 18 are refundable.
      if(law.eq.1977) then
         credno=min(taxbc,foodcr)
         credref=credref+propcr
      endif
      credit=credno+credref
      statax=statax-credit
c SB 22-233 sec. 2 includes dependent filers age 18 by 12/31/21.
      if(d(205).ge.18d0) then
         rebate=rebatef(750d0*max(1d0,d(7)),law,2021,2022)
      endif
      statax=statax-rebate
      return                                                                    
      end                                                                       
      subroutine cotax(data,c,statax,law)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension data(255),d(255),c(255)
c Nlaw restores the omitted input. Keep it out of Colorado's
c subtractions, additions and refund income in both routines.
      d=data
      i49=int(extnd(49))
      if(any(i49.eq.[20,22,72,91])) d(i49)=0d0
      if(law.eq.2020.and.i49.eq.82) d(82)=0d0
c The early property and fuel credits use income computed before
c option 49. Recalculate it with the same omission as the return.
      if(law.le.1986) then
         select case(i49)
         case(11,12,14,17,20,41,68,70,79,82,91,211:215)
            d(i49)=0d0
            d(159)=hhincome(d)
         case(160)
            d(160)=0d0
         end select
      endif
      if(law.le.2021) then
         call cotax77(d,c,statax,law)
      else
         call cotax22(d,c,statax,law)
      endif
      return
      end

      double precision function cocare(d,c,law,x4,pct)
c DR 0347, CRS 39-22-119 and 39-22-119.5. Part III uses the
c allowed federal credit. Part IV is an alternative only when
c insufficient federal liability prevented a claim.
      implicit none
      integer law,numlt,iyr
      double precision d(255),c(255),x4,pct,x3,x6,x8,x11
      double precision cleanfagi,off,tol,dummy(13),extnd(0:100)
      common /psubr/ dummy,extnd
      cocare=0d0
      if(x4.gt.60000d0.or.d(3).eq.2d0) return
c Form 2441 line 6 includes the earnings test. The federal
c dollar caps exceed the expenses needed to reach the state caps.
      x3=c(204)
      x6=c(52)+c(70)
      x8=c(53)
      iyr=int(d(101))
c Option 79 keeps the federal year. In law79 c(176) is limited.
      if(iyr.le.1986) x8=c(176)
c A synthetic dividend alone can create both tax and a credit
c at exactly the standard deduction. Preserve 2021 refunds.
      if(x6.gt.0d0.and.x6.eq.c(28)) then
         off=c(2)-cleanfagi(d,c)
         tol=64d0*epsilon(1d0)*max(1d0,abs(c(2)))
         if(off.gt.0d0.and.c(29).le.off+tol) then
            x6=0d0
            if(iyr.ne.2021) x8=0d0
         endif
      endif
      if(law.ge.2022.and.extnd(30).eq.6) then
         write(*,*)'x3',x3
         write(*,*)'x4',x4
         write(*,*)'x5',c(197)
         write(*,*)'x6',x6
      endif
      if(x8.gt.0d0) then
         cocare=pct*x8
         if(law.ge.2022.and.extnd(30).eq.106) then
            write(*,*)'x8',x8
            write(*,*)'x9',cocare
         endif
      elseif(law.ge.2014.and.law.ne.2017.and.x4.le.25000d0
     &       .and.x6.le.0d0) then
         x11=.25d0*x3
         cocare=min(x11,500d0*min(2,numlt(13,d)))
         if(law.ge.2022.and.extnd(30).eq.106) then
            write(*,*)'x11',x11
            write(*,*)'x12',cocare
         endif
      endif
      end

      integer function ncotabor(d,c,law,taxinc,altax)
c CRS 39-22-120, 39-22-2003(1),(3) and 39-22-2005 (2023).
c Assume full-year Colorado residents filing on time. TAXSIM has
c no withholding or estimated payments (1997), so assume no claim
c for a refund of those payments. Wages alone do not establish one.
      implicit none
      integer law
      double precision d(255),c(255),taxinc,altax,gross,cutoff,exem
      logical required,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision x(55)
      common/xcom/x
c Section 39-22-104 regular tax starts above $10 in the DR 0104
c tables. Both joint filers share this liability before credits.
      required=anint(taxinc).gt.10d0
      if(law.le.2000) then
c Before HB 01-1001, mandatory filing also qualified (39-22-601).
c This included liability for any Colorado income tax, even AMT.
         required=required.or.anint(altax).gt.0d0
c Use federal total income before losses as a proxy for gross income
c and Form 1040 filing charts A and B. c(177) is the standard
c deduction before itemizing, already limited for dependent returns.
         gross=anint(c(65)-min(0d0,c(6))-min(0d0,c(8))
     &        -min(0d0,d(17)+d(211)+d(212)+d(214)+d(215)))
         if(d(105).gt.0d0) then
            required=required.or.gross.gt.anint(c(177))
         else
            cutoff=c(177)+exem(law)*d(7)
            if(d(3).eq.2d0) cutoff=exem(law)
            required=required.or.gross.ge.cutoff
         endif
      endif
c Age 18 on the prior December 31 is 19 at tax year end. Assume
c an omitted primary age is adult unless filing as a dependent.
      ncotabor=0
      if(required.or.d(205).ge.19d0.or.
     &   (d(205).eq.0d0.and.d(105).eq.0d0)) ncotabor=1
      if(d(2).eq.2d0.and.(required.or.d(206).ge.19d0))
     &   ncotabor=ncotabor+1
c 1997 CRS 39-22-120(4)(b) doubles a surviving spouse's refund.
c The CSV reader maps a survivor with a dependent to head.
      if(law.eq.1997.and.(d(2).eq.5d0.or.
     &   (isexe.and.d(2).eq.4d0.and.x(4).eq.5d0)))
     &   ncotabor=2*ncotabor
      end

      subroutine cotax22(d,c,statax,law)
c shouldn't use d210 for ctc since age of eligibility is different.
c for 2022 changed child care,added 2014-2020 low income childcare
c itemized deduction limitation,new rate,need to work on property tax credit
c and senior property tax credit but maybe not important because of low
c income limit. Why is pmax(2,*) not used?
      implicit double precision (A-H,O-Z)                                       
      logical coadd
      logical in,age55t,age55s,age65t,age65s,ss55all,eicunder25,exact
      logical isexe,agevars,depvars,ispuf
      parameter(last=2025,las=1)
      external tablki
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/t(55)
      common /psubr/ dummy(13),extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      double precision foodcr,foody,fuelcr,minex,itc
      namelist/co06/agimod,subtrt,subtrs,subtr,fedtax,
     & addback,taxinc1,taxinc,exc,shcmax,shcpo
c     & ,earncr,chcr,ctc,strbt,propcr,fuelcr,foodcr,itc,encr
c     & ,taborcr
c     & ,shcred
      integer ym,dm,sep                                                         
      double precision mill
      dimension ctca(2,4),fd(255)
      dimension d(255), c(255), coctc(2022:2023)                              
      dimension pnsion(2022:last),rate(2022:last),reic(2022:last)                                                        
      dimension tab77(2,11),tab79(2,11),tab84(2,11)              
c child care credit                                                             
c sales tax refund                                                              
      dimension ctc24a(2,4,2,2024:last)      
      dimension tabor(2,6,2022:last)
      dimension fat5pca(2,16,2024:last),fatagiadj(2024:last)
c Age 5 and under family affordability tax credit table from 
c DR 0104CN_2024

      data ctc24a/
     4 25000d0,1200d0, 50000d0,600d0, 75000d0,200d0, 1d20,0d0,
     j 35000d0,1200d0, 60000d0,600d0, 85000d0,200d0, 1d20,0d0,
     5 26000d0,1200d0, 51000d0,600d0, 77000d0,200d0, 1d20,0d0,
     j 36000d0,1200d0, 61000d0,600d0, 87000d0,200d0, 1d20,0d0/

      data fat5pca/
     4   15000,3200,  20000,2980,  25000,2760,  30000,2540,  
     &   35000,2320,  40000,2100,  45000,1880,  50000,1660,  
     &   55000,1440,  60000,1220,  65000,1000,  70000, 780,  
     &   75000, 560,  80000, 340,  85000, 120,  1d20 ,   0,
     5   15000,3273,  20000,3048,  25000,2823,  30000,2598, 
     &   35000,2373,  40000,2148,  45000,1923,  50000,1698, 
     &   55000,1473,  60000,1248,  65000,1023,  70000, 798, 
     &   75000, 573,  80000, 348,  85000, 123,  1d20 ,   0/
      data fatagiadj/10000d0,11000d0/

      dimension fat616pca(2,16,2024:last)
      data fat616pca/
     4 15000,2400, 20000,2235, 25000,2070, 30000,1905, 
     & 35000,1740, 40000,1575, 45000,1410, 50000,1245, 
     & 55000,1080, 60000, 915, 65000, 750, 70000, 585, 
     & 75000, 420, 80000, 255, 85000, 90, 1d20,  0d0, 
     5 15000,2455, 20000,2286, 25000,2117, 30000,1949, 
     & 35000,1780, 40000,1611, 45000,1442, 50000,1274, 
     & 55000,1105, 60000, 936, 65000, 767, 70000, 598, 
     & 75000, 430, 80000, 261, 85000,  92,  1d20,   0/

      data coctc/1500d0,1600d0/
c DR 0104 state sales tax refund per qualifying filer (2025 line 38).
      data tabor/
     2  48000.d0,153.d0,  95000.d0,208.d0, 151000.d0,234.d0,
     & 209000.d0,285.d0, 268000.d0,300.d0,     1.d20,486.d0,
     3 10*-1d20, 1d20,800d0,
     4  53000d0,177d0,  105000d0,240d0, 166000d0,277d0,
     & 233000d0,323d0,  302000d0,350d0,     1d20,565d0,
     5  52000d0, 19d0,  105000d0, 25d0, 168000d0, 29d0,
     & 233000d0, 35d0,  299000d0, 37d0,     1d20, 59d0/

      data rate/2*.044d0,.0425d0,.044d0/
c source for 2023-4 reic is str 6dec2023page4 and 29may2024                                       
      data reic/.2d0,2*.5d0,las*.5d0/
      exact=int(extnd(88)).gt.0
      mst = int(d(2))               
      sep = 1
      deduc=0.d0                                                                   
      fedded=0.d0
      strbt=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      agi=c(2)
      ifedyr=int(d(101))
      taxinc1=c(29)
      qbid=0d0
      stadd=0d0
      dedadd=0d0
c The coordinated additions require the combined Schedule A
c tax deduction and Form 6251 adjustments available from 2018.
      coadd=law.ge.2022.and.ifedyr.ge.2018
c DR 0104 line 1 includes negative federal taxable income.
      if(coadd) taxinc1=c(222)-c(181)-c(194)-c(221)
c Convert option 68 to state law dollars even if the federal
c trial omits the dividend increment.
      flate=1d0
      iyear=ifedyr+int(extnd(79))
      if(iyear.gt.law) then
         if(int(extnd(21)).gt.1) iyear=int(extnd(21))
         flate=xndxa(iyear)/xndxa(law)
      endif
c Compare AGI in cents for both addback limits. Keep the
c unrounded value for credits in default mode.
      if(coadd.and.law.eq.2022) then
c Line 3, CRS 39-22-104(3)(o). Only joint returns have the higher
c threshold. Remove the dividend increment unless option 49 or PUF
c omitted it.
         fedagi=agi
         if(.not.ispuf.and.int(extnd(49)).ne.12) fedagi=fedagi-.001d0
         addagi=anint(100d0*fedagi)/100d0
         qbcut=500000d0
         if(mst.eq.2) qbcut=1000000d0
         if(addagi.gt.qbcut) qbid=c(181)
         if(c(26).gt.0d0) then
c Line 2 excludes sales and property taxes. State income tax is
c limited to the remaining SALT deduction and the excess over the
c available standard deduction (zero if filing separately).
c Schedule A contains only taxes included in the federal trial.
            fd=d
            i49=int(extnd(49))
            if(i49.ge.1.and.i49.le.255) fd(i49)=0d0
            fsded=c(177)
            if(sep.eq.2) fsded=0d0
            salt=c(215)
            salt=salt-fd(51)-fd(54)
            if(fd(50).gt.saletx(fd,ifedyr))
     &         stadd=max(0d0,min(fd(50),salt,c(24)-fsded))
c Line 4, CRS 39-22-104(3)(p) and 1 CCR 201-2, Rule (3)(p)(2)-(3).
c Separate and head of household returns use the single limit.
c Reduce the excess by the individual income tax on line 2.
            if(addagi.ge.400000d0) then
               dedlim=30000d0
               if(mst.eq.2) dedlim=60000d0
               dedadd=max(0d0,c(24)-dedlim-stadd)
            endif
         endif
      else
         mill=0d0
         if(.not.ispuf.and.int(extnd(49)).ne.12.and.ifedyr.ge.1987.and.
     &      ifedyr.ne.2001.and.ifedyr.ne.2002) then
            mill=min(.001d0/flate,max(0d0,c(4)))
         endif
         slope=1d0
         if(ifedyr.ge.1987.and.c(91).gt.0d0.and.c(227).eq.0d0)
     &      slope=c(91)*flate
         fedagi=agi-mill*slope
         addagi=anint(100d0*fedagi)/100d0
         qbcut=500000d0
         if(mst.eq.2) qbcut=1000000d0
         if(addagi.gt.qbcut) qbid=c(181)
         if(c(26).gt.0d0) then
            if(coadd) then
               fd=d
               i49=int(extnd(49))
               if(i49.ge.1.and.i49.le.255) fd(i49)=0d0
               fsded=c(177)
               if(sep.eq.2) fsded=0d0
               salt=c(215)-fd(51)-fd(54)
               if(c(208).eq.0d0) then
                  if(int(extnd(79)).ge.0) then
                     stadd=max(0d0,min(fd(50),salt,c(24)-fsded))
                  elseif(fd(50).gt.saletx(fd,ifedyr)) then
                     stadd=max(0d0,min(fd(50),salt,c(24)-fsded))
                  endif
               endif
            elseif(ifedyr.ge.1987.or.c(208).eq.0d0) then
c With option 79 even a pre-1987 return can have a sales tax
c estimate in d(50). Only income tax belongs in the addition.
               stadd=min(c(215),d(50))
            endif
         endif
c CRS 39-22-104(3)(p.5) and 1 CCR 201-2 Rule 39-22-104(3)(p.5):
c from 2023, add back federal standard or itemized deductions above
c $12,000 ($16,000 joint) for AGI >= $300,000, reduced by line 2.
         if(law.ge.2023.and.addagi.ge.300000d0) then
            if(c(26).gt.0d0) then
               deduc=c(24)
            else
               deduc=c(3)
            endif
            dedlim=12000d0
            if(mst.eq.2) dedlim=16000d0
            dedadd=max(0d0,deduc-dedlim-stadd)
         endif
      endif
      if(exact) fedagi=addagi
      addback=stadd+dedadd+qbid

c Subraction from Taxable Income
c Social Security Exclusion
c CRS 39-22-104(4)(f): each person's age sets that person's cap.
c CSV counts the supplied ages. With only a count, take filer first.
      age65t=d(205).ge.65
      age65s=d(206).ge.65
      if(d(205).eq.0d0.and.d(206).eq.0d0) then
         age65t=d(9).ge.1
         age65s=d(9).ge.2
      endif
      age55t=d(205).ge.55.or.age65t
      age55s=d(206).ge.55.or.age65s
      ssben=c(79)
      call penalloc(d,ssben,55,ssbent,ssbens)
c 39-22-104(4)(f)(III)(A): from 2025 the $20,000 cap for ages 55-64
c rises to the taxable social security if AGI is at most $75,000
c ($95,000 if filing jointly)
      ss55lim=75000d0
      if(mst.eq.2) ss55lim=95000d0
c Test the limit in rounded income, without the dummy dividend.
      ssagi=agi
      if(law.ge.2025) then
         ssagi=cleanfagi(d,c)
         if(exact) then
            ssagi=wdollar(ssagi,d)
         else
            ssagi=wcent(ssagi,d)
         endif
      endif
      ss55all=law.ge.2025.and.ssagi.le.ss55lim
      if(age65t) then
         ssat=ssbent
      elseif(age55t.and.ss55all) then  
         ssat=ssbent
      elseif(age55t) then  
         ssat=min(20000d0,ssbent)
      else
         ssat=0
      endif
      if(age65s) then
         ssas=ssbens
      elseif(age55s.and.ss55all) then  
         ssas=ssbens
      elseif(age55s) then  
         ssas=min(20000d0,ssbens)
      else
         ssas=0
      endif

c Pension/Retirement Exclusion
      pension=d(20)+d(72)
      call penalloc(d,pension,55,retirt,retirs)
      if(age65t) then
         subtrt=min(max(0d0,24000d0-ssat),retirt)
      elseif(age55t) then 
         subtrt=min(max(0d0,20000d0-ssat),retirt)
      else 
         subtrt=0
      endif
      if(age65s) then
         subtrs=min(max(0d0,24000d0-ssas),retirs)
      elseif(age55s) then 
         subtrs=min(max(0d0,20000d0-ssas),retirs)
      else 
         subtrs=0
      endif

      ssben=c(79)
      subtr=ssat+ssas+subtrt+subtrs
c DR 0104AD line 1. Federal AMTI already excludes the refund.
      refund=d(22)
      if(int(extnd(49)).eq.22) refund=0d0
      taxinc=max(0d0,taxinc1+addback-subtr-refund)

c 2001+ Qualifying Charitable Contributions                                     
      if(c(26).lt.1.and.d(105).eq.0)
     &      taxinc = max(0.0d0,taxinc-max(0.0d0,c(23)-500))
      statax = rate(law)*taxinc
      rt = rate(law)
      if(coadd) then
c DR 0104AMT line 1 uses signed Form 6251 income less exemption.
         amti=c(69)
         amtex=c(40)
c Line 2 adds back QBI. Form 6251 already disallows the entire
c standard deduction or, for itemizers, all Schedule A taxes.
         amtadd=qbid
         if(c(26).gt.0d0.and.dedadd.gt.0d0) then
            amtadd=amtadd+max(0d0,dedadd-(c(215)-stadd))
c Restore losses floored before option 68 or after QBI in c(69).
c For Form 6251 line 5, statax scales the federal year's
c exemption c(49) and phase-out threshold c(241) together.
            base=agi-c(30)+fd(116)+c(71)
            if(base.lt.0d0.or.amti.eq.0d0) then
               amti=base+extnd(68)/flate-c(181)
               amtex=max(0d0,c(49)-.25d0*max(0d0,amti-c(241)))
            endif
         endif
c Line 4 includes the pension and social security subtractions.
         altax=.0347d0*max(0d0,amti-amtex+amtadd-subtr)
         amt=max(0d0,altax-statax)
         statax=statax+amt
      else
         altax=.0347*max(0d0,c(69)-c(40))
         statax=statax+max(altax-statax,0d0)
      endif
      taxbc=statax
c     Credits                                                                   
      credit=0.                                                                 
      fuelcr=0.                                                                 
      foodcr=0.                                                                 
      foody=0.                                                                  
      propcr=0.                                                                 
      encr=0.                                                                   
      itc=0.                                                                    
      rebate=0.
      stref=0.                                                                     
      chcr = 0.                                                                 

c Senior Housing Credit, CRS 39-22-544(4) and (4.5).
c No inputs identify a disqualifying 39-3-203 exemption, Article 31
c grant eligibility (full credit), or the 2024 part-year percentage.
c Assume full-year residence, no exemption and no grant override.
c Assume separate filers share a home and could file jointly.
      if(d(9).gt.0.and.(law.eq.2022.or.law.eq.2024)) then
c d(3) preserves separate status after the head of household
c assignment for returns with dependents.
         if(d(3).eq.2d0) sep=2
c DR 0104 uses completed $500 bands. Smooth by default.
         shcagi=c(2)
         if(exact) shcagi=anint(shcagi)
         exc=max(0d0,shcagi-25000d0)/500d0
         if(exact) exc=aint(exc)
         shcagimax=75000d0
         if(law.eq.2022) then
            shcmax=1000d0/sep
            shcstep=10d0/sep
         elseif(mst.eq.2) then
            shcmax=800d0
            shcstep=4d0
            shcagimax=125000d0
         else
            shcmax=800d0/sep
            shcstep=8d0/sep
         endif
         if(shcagi.le.shcagimax) then
            shcpo=exc*shcstep
            shcred=max(0d0,shcmax-shcpo)
         else
            shcred=0
            shcpo=0
         endif   
      else
         exc=0
         shcmax=0
         shcred=0
         shcpo=0
      endif
c Modified CO AGI includes Gross SSB                                            
      coagi = c(2) - c(79) + d(91)                                 
      if(int(extnd(30)).eq.0) strbt = stref*d(07)        
      gcred=strbt

c 1999-2001 Colorado Child Tax Credit                                           
c child credit only for children under age 5                                    
      ctc = 0.                                                                

c DR 0347 line 7 uses 50 percent at all eligible incomes.
      chcr=cocare(d,c,law,fedagi,.5d0)

      x=0.d0
      if(in(law,2022,2023)) then
         ctcx=0.d0
         if(mst.eq.2) ctcx=10000.d0
c Only a resident with a federal child credit gets this one (C.R.S.
c 39-22-129(3)). Someone who can be claimed has no dependents.
c "$25,000 or less" and so on: each band includes its upper end.
         cfagi=cleanfagi(d,c)
         if(int(extnd(88)).eq.1) then
            cfagi=wdollar(cfagi,d)
         else
            cfagi=wcent(cfagi,d)
         endif
         if(cfagi.le.75000.d0+ctcx.and.d(105).le.0d0) then
            x3=d(210)*2000.d0
            x4=c(52)
c The care credit of 2021 is refundable: it takes nothing off x4.
            x5=c(53)
            if(int(d(101)).eq.2021) x5=0d0
c The credit for the elderly comes before the child credit too.
            x5=x5+c(240)
            x6=max(0d0,x4-x5)
            x7=min(x6,x3)
            x8=x3-x7
            x9=coctc(law)*d(210)
            x10=min(x8,x9)
c Without nonprop, as in the federal credit. A federal year before
c 1987 (option 79) doesn't set c(255).
            x11=c(255)
            if(d(101).lt.1987d0) x11=c(37)
            x12=max(x11-2500.d0,0.d0)
            x13=.15*x12
c DR 0104CN Section C/D: line 21 is the smaller of line 10 and line
c 13 (the 15% earned income limit), or for 3+ children (line 9 at
c least $4,500) of line 10 and line 19 = larger of line 13 and line 18
c (social security and Medicare taxes less the EIC), as Schedule 8812
            x19=x13
c The payroll amount counts half of self-employment tax.
            if(x9.ge.4500d0) x19=max(x13,max(0d0,c(253)-c(59)))
            x21=min(x10,x19)
            x22=x7+x21
            if(cfagi.le.25000.d0+ctcx) then
               ctcpc=.6d0
            elseif(cfagi.le.50000.d0+ctcx) then
               ctcpc=.3d0
            else
               ctcpc=.1d0
            endif
            ctc=x22*ctcpc
         endif
c DR 0104CN lines 3, 6 and 9. Include each upper endpoint in
c tablk3's strict lookup. Option 88 steps the declining tables.
      else
         id7=max(1,int(d(7)))
         regagi=nearest(max(1d0,fedagi),-1d0)
         agictc=regagi
         if(id7.eq.2) agictc=agictc-fatagiadj(law)
c CRS 39-22-130 replaces the federal ages for both family
c affordability bands. Only 39-22-129 keeps the 152(c) test.
         n6=ndeplt(6,d)
         if(n6.gt.0) then 
            fatregpc=tablk3(ctc24a(1,1,id7,law),4,regagi,d)
            fatreg=numlt(6,d)*fatregpc
            fat5pc=tablk3(fat5pca(1,1,law),16,agictc,d)
            fat5=n6*fat5pc
            ctc=fatreg+fat5
         else
            fat5=0
            fatreg=0
         endif
         n16=ndeplt(17,d)-n6
         if(n16.gt.0) then 
            fat616pc=tablk3(fat616pca(1,1,law),16,agictc,d)
            fat616=n16*fat616pc
            ctc=fatreg+fat5+fat616
            if(extnd(30).eq.106) then 
               write(0,*)'x2',n6
               if(n6.gt.0) then
                  write(0,*)'x3',int(fatregpc),int(agi),int(agictc)
                  write(0,*)'x4',int(fatreg)
                  write(0,*)'x6',int(fat5pc),int(agictc)
                  write(0,*)'x7',int(fat5)
               endif
               write(0,*)'x8',n16
               write(0,*)'x9',int(fat616pc)
               write(0,*)'x10',int(fat616)
               write(0,*)'x',int(ctc),int(fatreg),int(fat5),int(fat616)
            endif
         endif
      endif

c Earned Income Credit 1999-2001 and 2015+                                      
c The age exception does not waive IRC 32(d). The separate
c flag survives the head-of-household conversion of input 66.
      if(d(3).ne.2d0) then
c DR 0104TN: ordinary minimum age 19. TAXSIM has no student,
c former foster youth or homeless youth status.
c Claimed filers use the federal credit without the age waiver.
         if(d(105).eq.0.and.eicunder25(d,19)) then
            earncr=reic(law)*c(188)
         else
            earncr=reic(law)*c(59)
         endif
      endif

c TABOR (Sales Tax) Credit
      agimod=agi+d(91)-c(79)
c DR 0104 (2024 lines 31-34) adds whole-dollar entries. Retain
c unrounded modified AGI for interpolation between thresholds.
      tabagi=anint(agi)+anint(d(91)-c(79))
c DR 0104 includes the upper dollar of each tier. Even when
c smoothing, tablki jumps to tier 6 at the upper limit of tier 5.
      if(exact.or.tabagi.ge.tabor(1,5,law)) then
         do itab=1,5
            if(tabagi.le.tabor(1,itab,law)) exit
         enddo
         taborcr=tabor(2,itab,law)
      else
         taborcr=tablki(tabor(1,1,law),6,agimod,d)
      endif
      taborcr=ncotabor(d,c,law,taxinc,altax)*taborcr
      gcred=gcred+taborcr
      credit = propcr+fuelcr+foodcr+itc+encr
      taxbc=statax
      statax=max(0.0d0,statax-credit)
      statax=statax-(earncr+chcr+ctc+shcred+taborcr)
      statax=statax-strbt
      credit = credit + earncr + chcr + ctc + shcred + gcred
c SB 22-233 sec. 2 includes dependent filers age 18 by the
c end of 2021. Assume timely filing and full-year residence.
      payees=d(7)
      if(law.eq.2022.and.d(105).eq.1d0.and.d(205).ge.19d0)
     &   payees=1d0
      rebate=rebatef(750d0*payees,law,2021,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.106) write(*,co06)
      return                                                                    
      end 
