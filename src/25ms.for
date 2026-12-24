      subroutine mstax77(d,c,statax,law)          
c 2024 rates https://www.dor.ms.gov/individual/tax-rates
c guessed xmp,old,aif13                        
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mrhc/mrh
      common/times/zitem,ptax,txrate,h                                          
      dimension d(255),c(255)                            
c All updates from instructions               
      dimension xmp(1977:last,2),old(1977:last),dep(1977:last)                  
      dimension aif92(1991:2012),aif13(2013:2025)                               
      dimension tab77(2,2),tab83(2,3),tab18(2,4),tab19(2,4)                     
      dimension tab20(2,4),tab21(2,4),tab22(2,3),tab23(2,2,2023:2024)                                
      dimension tab25(2,2,2025:last)
      integer sep                                                               
      logical in,keep
      data aif92/                                                               
     &        1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,         
     &      1.212d0,  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,         
     &      1.395d0,  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0,         
     &      1.668d0,2*1.6955d0, 1.7365d0/                                       
      data aif13/
     & 1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0,7*0.0d0,las*0.d0/               
c Filing Status and Exemptions from form 80-100
      data xmp/
     & 2* 4500.0d0,2*5250.0d0,44*6000.0d0,las*6000.d0,                             
     & 2* 6500.0d0,2*8000.0d0,17*9500.0d0,10000.0d0,11000.0d0,          
     &        25*12000.0d0,las*12000.d0/                                                     
      data old/   2*750.0d0, 46*1500.0d0,las*1500.d0/
c Additional Exemptions from form 80-100                                       
      data dep/   2*750.0d0, 46*1500.0d0,las*1500.d0/                                       
      data tab77/  5000.0d0, 3.0d0,    1.e20, 4.0d0/                            
      data tab83/  5000.0d0, 3.0d0,10000.0d0, 4.0d0,1.e20, 5.0d0/               
      data tab18/  1000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab19/  2000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab20/  3000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab21/  4000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab22/  5000.0d0, 0.0d0, 10000.d0, 4.0d0, 1.e20, 5.0d0/              
      data tab23/ 10000d0,0d0,1d20,5.0d0, 10000d0,0d0,1d20,4.7d0/
c Schedule of Tax Computation in form 80-100
      data tab25/10000d0,0d0, 1d20,4.4d0/
                                                                                
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     &  phas92=100000.*aif92(law)/sep                                           
      if(law.ge.2013)                                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c AGI                                                                           
c Form 80-105 first allows SE tax in 2017. Reverse the deduction
c taken in the federal year before applying the state percentage.
      halfse=.5d0*c(175)
      if(in(int(d(101)),2011,2012)) halfse=c(214)
c The law of 1977-78 hasn't been read. Keep the old amounts where
c it decides which is nearer: dependents, Social Security benefits
c and a federal standard deduction taken despite larger expenses,
c which are hidden here. Option 51 can set it, and it can save the
c minimum tax of 1977-78 on large gains (c(7) is the untaxed part).
c Up to $1 can be the step of a marginal rate run.
      iyr=int(d(101))
      gifts=sum(d(58:60))
      keep=law.le.1978.and.(d(105).gt.0d0.or.d(91).gt.1d0.or.
     &   int(extnd(51)).eq.1.or.
     &   (iyr.le.1978.and.c(7).gt.5d3/sep))
c The exclusion to add back is the federal year's. In 1977-78 the
c limit on gifts can offset the old amount, so gifts keep it too.
      iexyr=iyr
      if(keep.or.(law.le.1978.and.gifts.gt.1d0)) iexyr=law
c Notice 80-19-001 allows current losses without the federal cap.
      agi=c(2)-c(226)+divexc(d,c,iexyr)+halfse
      if(law.eq.2017) agi = agi - .17*c(175)                               
      if(law.eq.2018) agi = agi - .34*c(175)                               
      if(law.ge.2019) agi = agi - .5*c(175)                                
c Generally, retirement income, pensions, annuities are not subject to MS Income
c if recipient has met the retirement plan requirements.                        
c Early distributions are not considered retirement income and may be subject to
      retiry = d(20) + d(72)   
      if(law.le.1989) then                                                      
        agi=agi-min(retiry,5000.*d(7))                                       
      else if(law.ge.1990.and.law.le.1993) then                                 
        agi=agi-min(retiry,6000.*d(7))                                       
      else if(law.ge.1994) then                                                 
        agi=agi-retiry                                                          
      endif                  
      if(law.le.1978) agi=agi+d(62)-d(23)+d(26)                        
      if(law.le.1979) agi=agi+c(12)+c(14)+d(30)                    
      agi = agi - d(22)                                                      
      if(law.ge.1982.and.law.le.1986) agi=agi+c(32)                        
c SS benefits and pensions are not taxable in MS                                
      if(law.ge.1984) then                                                      
         agi=agi-c(79)                                                     
      else                                                                      
         agi = agi + (d(91)-c(79))                                      
      endif                                                                     
c Form 80-105 has no adjustment for federal line 10b gifts.
      agi=agi+c(235)
c 2020 CARES Act                                                                
      if(law.eq.2020) then                                                      
         agi = agi + d(82) - c(78)                                      
      endif                  
c Exemptions                                                                    
      if(mst.ne.1) then                                                         
        exemp = xmp(law,2)                                                      
        if(mst.eq.4.or.mst.eq.7)exemp = 8000.                                   
      else                                                                      
        exemp = xmp(law,1)                                                      
      endif                                                                     
c Miss. Code 27-7-21(d): head of family gets $8,000 in 1979-80
c and $9,500 thereafter, plus dependents beyond the first.
c From 1981, $8,000 plus $1,500 for every dependent is equivalent.
      depnum=d(8)
      if(in(law,1979,1980).and.(mst.eq.4.or.mst.eq.7))
     &   depnum=max(0d0,depnum-1d0)
      exemp = exemp+depnum*dep(law)+(d(9)+d(10))*old(law)
      if(sep.eq.2) exemp = exemp/2                                              
c Standard deduction                                                            
      txp = d(7)                                                             
      if(law.le.1978)stded = min(750.*txp,.15*max(0.0d0,agi))                   
      if(law.eq.1979)stded = min(1500.*txp,.15*max(0.0d0,agi))                  
      if(law.ge.1980)then                                                       
        stded = 2300.d0                                                         
        if(mst.ne.1) stded = 3400.d0/sep                                        
        if(law.eq.1998.and.(mst.eq.2.or.sep.eq.2)) stded = 4200.d0/sep          
        if(law.ge.1999.and.(mst.eq.2.or.sep.eq.2)) stded = 4600.d0/sep          
      endif          

c Itemized Deduction                                                            
c State Income Taxes have not been deductible on MS itemized deductions Sched   
c since 1992                                                                    
      if(law.le.1991) then                                                      
        xitded = c(30)                                                     
      elseif(law.ge.2021.or.(law.ge.2018.and.d(254).eq.1)) then
         xitded=amsitm(d,c,law,dble(sep))
      else
        xitded = max(0.d0,c(30)-d(50))                                  
        if(agi.gt.phas92.and.c(30).gt.0.and.law.le.2017)                   
     &   xitded = max(0.d0,c(30)-c(34) -                              
     &   (d(50) - d(50)*c(34)/c(30)))
c In 1982-86 law79 keeps nonitemizers' gifts outside c(30).
         if(d(254).eq.1.and.in(int(d(101)),1982,1986))
     &      xitded=xitded+giftded(d,c)
      endif
      if(law.le.1978) then                                                      
        taxded = d(55)+d(52)                                              
        contri = d(58)+d(59)+d(60)-(.2*max(0.0d0,agi))                 
c Unused room under the 20% limit on gifts is not a deduction.
c Later federal returns don't show all gifts and expenses here.
        if(.not.keep.and.(in(iyr,1977,1981).or.
     &     (in(iyr,1982,1986).and.gifts.le.1d0)))
     &     contri = max(0d0,contri)
        edical = c(20)-max(d(47)+d(48)+d(49)-2000.,0.0d0)         
        xitded = max(0.d0,xitded-taxded-contri-edical)                          
      endif                                                                     
c Tax Calculation                                                               
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999.and.d(254).eq.0) xitded=0
      deduc=max(stded,xitded)                                                   
      taxinc=max(agi-deduc-exemp,0.0d0)                                         
      if(law.le.1982)                                                            
     &call look(tab77,taxinc,2,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.ge.1983.and.law.le.2017)                                           
     &call look(tab83,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2018)                                                           
     &call look(tab18,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2019)                                                           
     &call look(tab19,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2020)                                                           
     &call look(tab20,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2021)                                                           
     &call look(tab21,taxinc,4,n,statax,1.d0,0.0d0,rt,d)
      if(law.eq.2022)                                                           
     &call look(tab22,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      if(in(law,2023,2024)) then                                                            
         call look(tab23(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2025) then 
         call look(tab25(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      endif                   
      if(mst.eq.2.and.agi.gt.0) then                                            
         seih = d(211)+d(212)
         if(seih.gt.0.d0) seih = seih-0.5d0*c(175)
         seiw = d(214)+d(215)
         if(seiw.gt.0.d0) seiw = seiw-0.5d0*c(175)
         agish = 0.5d0*max(0.d0,agi-d(11)-seih-seiw)
         agih = d(85)+seih+agish
         agiw = d(86)+seiw+agish
         call splitagi(agi,0d0,0d0,d,c,agih,agiw)
c ms allows optimal assignment of exemp
         call optalloc(exemp+deduc,agih,agiw,xmpdedh,xmpdedw)
         taxyh = max(agih-xmpdedh,0.0d0)                                        
         taxyw = max(agiw-xmpdedw,0.0d0)
         if(in(law,1977,1982)) then
            call look2(tab77,taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab77,taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.ge.1983.and.law.le.2017) then                              
            call look2(tab83,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab83,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2018) then                                              
            call look2(tab18,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab18,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2019) then                                              
            call look2(tab19,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab19,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2020) then                                              
            call look2(tab20,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab20,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2021) then                                              
            call look2(tab21,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab21,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2022) then                                              
            call look2(tab22,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab22,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(in(law,2023,2024)) then                                              
            call look2(tab23(1,1,law),taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab23(1,1,law),taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         elseif(law.ge.2025) then 
            call look2(tab25(1,1,law),taxyh,2,n,taxh,1d00,0d0,rth,d)
            call look2(tab25(1,1,law),taxyw,2,n,taxw,1d00,0d0,rtw,d)
         endif
         call pickrt(rt,rth,rtw,statax,taxh+taxw)
         statax = min(statax,taxh+taxw)                                         
      endif
      taxbc=statax                                                                     
      if(law.ge.2023.and.c(2).le.50000d0) then 
         chcr=.25d0*c(53)
      else
         chcr=0d0
      endif
      crdnon=min(taxbc,chcr)
      statax=statax-crdnon
      credit=crdnon
      rebate=0.d0
      return                                                                    
      end                                                                       
      subroutine mstax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call mstax77(d,c,statax,law)
      else
         call mstax22(d,c,statax,law)
      endif
      return
      end
      subroutine mstax22(d,c,statax,law)          
c 2024 rates https://www.dor.ms.gov/individual/tax-rates
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mrhc/mrh
      common/times/zitem,ptax,txrate,h                                          
      namelist/ms25cmb/agih,agiw,taxyh,taxyw,taxh,taxw,
     & exch,excw,dedxmph,dedxmpw
      dimension d(255),c(255)                            
c All updates from instructions               
      dimension tab22(2,3),tab23(2,2,2023:2024)                                
      dimension tab25(2,2,2025:last)
      integer sep                                                               
      logical in
    

      data tab22/  5000.0d0, 0.0d0, 10000.d0, 4.0d0, 1.e20, 5.0d0/              
      data tab23/ 10000d0,0d0,1d20,5.0d0, 10000d0,0d0,1d20,4.7d0/

c Schedule of Tax Computation in form 80-100
      data tab25/10000d0,0d0, 1d20,4.4d0/
                                                                                
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c AGI                                                                           
c Form 80-105 takes the full current loss (Notice 80-19-001).
c The exclusion to add back is the federal year's.
      agi=c(2)-c(226)+divexc(d,c,int(d(101)))
     &   -d(22)-d(20)-d(72)-c(79)
c Option 79 can pair 2020's line 10b gift with a later state year.
      agi=agi+c(235)
c Option 79 can pair a 2011-12 federal return with the 50% limit.
      if(in(int(d(101)),2011,2012)) agi=agi+c(214)-.5d0*c(175)
      d20=d(20)
      d72=d(72)
      d(20)=0
      d(72)=0
      call splitagi(agi,0d0,0d0,d,c,agih,agiw)
      d(20)=d20
      d(72)=d72

c Generally, retirement income, pensions, annuities are not subject to MS Income
c if recipient has met the retirement plan requirements.                        
c Early distributions are not considered retirement income and may be subject to
c SS benefits and pensions are not taxable in MS                                

c Exemptions                                                                    
      if(mst.eq.2) then                                                         
         exemp = 12000 
      elseif(mst.eq.4.or.mst.eq.7) then
         exemp = 8000.                                   
      else                                                                      
         exemp = 6000                                                     
      endif                                                                     
      exemp = exemp+1500d0*(d(8)+d(9)+d(10))/sep            

c Standard deduction                                                            
      txp = d(7)                                                             
      stded = 2300.d0                                                         
      if(mst.ne.1) stded = 3400.d0/sep                                        
      if(mst.eq.2.or.sep.eq.2) stded = 4600.d0/sep          

c Itemized Deduction                                                            
      xitded=amsitm(d,c,law,dble(sep))

c Tax Calculation                                                               
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc=max(stded,xitded)                                                   
      taxinc=max(agi-deduc-exemp,0.0d0)                                         
      if(law.eq.2022) then                                                           
         call look(tab22,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      elseif(in(law,2023,2024)) then                                                            
         call look(tab23(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2025) then 
         call look(tab25(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      endif                   
      if(mst.eq.2.and.agi.gt.0) then                                            
c ms allows optimal assignment of exemp
         exch=max(0d0,agih-5000)
         excw=max(0d0,agiw-5000)
         dedxmph=min(deduc+exemp,exch)
         dedxmpw=max(0d0,deduc+exemp-exch)
         taxyh = max(agih-dedxmph,0.0d0)                                        
         taxyw = max(agiw-dedxmpw,0.0d0)
         call dedalloc(agih,agiw,deduc+exemp,taxyh,taxyw)
         if(law.eq.2022) then                                              
            call look2(tab22,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab22,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(in(law,2023,2024)) then                                              
            call look2(tab23(1,1,law),taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab23(1,1,law),taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         elseif(law.ge.2025) then 
            call look2(tab25(1,1,law),taxyh,2,n,taxh,1d00,0d0,rth,d)
            call look2(tab25(1,1,law),taxyw,2,n,taxw,1d00,0d0,rtw,d)
         endif
         call pickrt(rt,rth,rtw,statax,taxh+taxw)
         statax = min(statax,taxh+taxw)         
         if(int(extnd(30)).eq.125) write(*,ms25cmb)                                
      endif
      taxbc=statax                             
      chcr=0                                        
      if(law.ge.2023.and.c(2).le.50000d0) then 
         chcr=.25d0*c(53)
      else
         chcr=0d0
      endif
      crdnon=min(taxbc,chcr)
      statax=statax-crdnon
      credit=crdnon
      rebate=0.d0
      return                                                                    
      end                                                                       

      double precision function amsitm(d,c,law,sep)
c Form 80-108 tells a filer with the federal standard deduction to
c use the federal Schedule A as a worksheet. Line 3b removes state
c income tax before the limit on the other taxes.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      agi=max(0d0,c(2))
      cap=saltlimf(law)
c From 2025 the limit falls by 30% of AGI over $500,000.
      if(law.ge.2025) cap=cap
     &   -30000d0*twn((agi-500000d0/sep)/100000d0,0d0,1d0)
      amsitm=max(0d0,sum(d(47:49))-.075d0*agi)
     &   +min(cap/sep,d(51)+d(54))+d(56)+c(236)+d(53)
     &   +giftded(d,c)+max(0d0,d(61)-100d0-.1d0*agi)+d(66)
      end
