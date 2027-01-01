      subroutine motax77(d,c,statax,law,bizp,bizs)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      namelist/mo26/seit,agit,seis,agis,seitot,aldt,alds,
     & agirest,dedtot,xitded,dedt,deds,taxinc,taxyt,taxys,fedtax,
     & rtf,stded,fsded,ficaded,taxt,taxs,
     & phase,excess,ssaxmp,ratio,cap,xnet
      common/oneage/lone

      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyt,taxys,taxt,taxs
      common/times/zitem,ptax,txrate,h                                          
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255), c(255), vui(255)
      dimension aift(2017:2021)
      dimension perc(2007:last),ssmax(2007:last)
      double precision  motab19(2,9),motab(2,10),motab21(2,9),magi,                          
     & motab22(2,10),motab23(2,8,2023:last)
      integer sep                                                               
      logical in,mustitem
      dimension top19(2019:2023),ztax(2017:2022)
      dimension stdeda(4,2021:last)
      data stdeda/
     1  12550,18800,1350,1350,  12950,19400,1750,1400,  
     3  13850,20800,1850,1570,  14600,21900,2000,1600,
     5  15750,23625,2000,1600/
      

      data top19/3*5.4d0,5.3d0,4.95d0/
      data perc/.2d0,.35d0,.5d0,.65d0,.8d0,13*1.0d0,las*1.d0/                            
c ssmax from MO-A part3 section A line 7
c maximum social security benefit amount                                        
      data ssmax/ 32500.d0,3*33703.d0,34141.d0,35234.d0,                        
     &            35939.d0,36442.d0,2*36976.d0,37089.d0,                        
     &            37720.d0,38437.d0,39014.d0,39365.d0,
     2            41373d0,44683d0,46381d0,47633d0/                          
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

c 2022 MO-1040 tax chart: $0 to $111 tax is $0 (ztax test below);
c at least $112, 1.5% of all MO taxable income, so no 0% band.
      data motab22/   111d0,1.5d0, 1121d0,1.5d0, 2242d0,2d0, 
     & 3363d0,2.5d0, 4484d0,3d0, 5605d0,3.5d0, 6726d0,4d0,
     & 7847d0,4.5d0, 8968d0,5d0,   1d20,5.3d0/
     
      data motab23/
     3 1207d0,    0d0,2414d0,2d0,3621d0,2.5d0,4828d0,    3d0,
     & 6035d0,  3.5d0,7242d0,4d0,8449d0,4.5d0,  1d20, 4.95d0,
     4 1273d0,    0d0,2546d0,2d0,3819d0,2.5d0,5092d0,    3d0,
     & 6365d0,  3.5d0,7638d0,4d0,8911d0,4.5d0,  1d20, 4.80d0,
     5 1313d0,    0d0,2626d0,2d0,3939d0,2.5d0,5252d0, 3.00d0,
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
     4          las*10469d0 /                                   
c aift from dividing top threshold by 8000.
      data aift /1.008d0,1.028d0,1.053d0,1.073d0,1.088d0/
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      ssaxmp=0d0
c AGI                                                                           
c almost exactly federal definition of agi                                      
      agi=c(2)-d(22)-bizp-bizs
      if(law.ge.2025) then 
         agi=agi-c(6)
      endif
c A dependent files a single return even when d(7) is zero.
      filers=max(1d0,d(7))
c Exemptions                                                                    
      ns=1                                                                      
      if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)ns=2                                  
      if(mst.eq.5.and.d(8).ge.1)ns=3                                         
      if(mst.eq.4.or.mst.eq.7)ns=4                                              
      exemp=0.                                                                  
      if(ns.eq.1.or.ns.eq.2) then                                               
       if(law.le.1997) then
          exemp=filers*1200.d0 + d(8)*400.d0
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
c RSMo 143.161.2 gives it from 1999 without the condition of
c subsection 1. Through 2017 it is within the 3500 above. The
c booklets of 2018-21 leave it out; that of 2022 has it again.
      if(law.ge.2018.and.(ns.eq.3.or.ns.eq.4)) exemp=exemp+1400.d0
           
c 2017 you qualify for an addit pers exemp of $500(for each qual spouse)        
      if(law.eq.2017.and.d(105).lt.1.d0) then                                
       if(mst.eq.2) then                                                        
c for separate returns, filed combined                                          
          call uiowned(d,c,vui)
          call mosplit(agi,0d0,0d0,law,vui,c,agit,agis)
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
c MO-A Part 3 Section C, RSMo 143.125: the year's percentage of the
c taxable benefits, less income over the limit, once per return. The
c benefits belong to the spouse who is 62 or older, or to both.
         if(max(d(205),d(206)).ge.62d0)
     &      ssaxmp=max(0d0,perc(law)*c(79)-excess)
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
c Private pensions, 2021 MO-A Part 3 B, line 7 per filer.
c https://dor.mo.gov/forms/MO-A_2021.pdf#page=3
c https://dor.mo.gov/pdf/pension.pdf suggests min age should be 62
      if(law.ge.1999.and.max(d(205),d(206)).ge.0) then 
        pencon=filing(mst,25000.,32000.,25000.,16000.)
c RSMo 143.124.3 has 3000 to 5000 for private pensions of 1999-2001,
c but the input doesn't tell them from public ones, which have 6000.
        pension=min(6000d0*filers,d(20)+d(72))
        if(lone.gt.0) pension=min(6000d0,pension)
        pended=pension-max(0.d0,agi-c(79)-pencon)
        pended=max(0.d0,pended)
      else
        pended=0.d0
      endif
c      exemp=exemp+pended
c Missouri follows federal eligibility for the self exemption.
c Dependents could claim it through 1986.
c https://revisor.mo.gov/main/OneSection.aspx?section=143.151
c https://www.irs.gov/pub/irs-soi/87inar.pdf#page=9
      if(law.ge.1987.and.d(105).gt.0d0) exemp=0d0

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
c Federal itemization trials clear c(3) after saving c(177).
       if(law.ge.1993.or.c(26).gt.0d0) stded=c(177)
       if(law.ge.1988.and.int(extnd(79)).ne.0)
     &    stded=stdmo(d,c,law,sep)
c RSMo 143.131 from 1990. A separate filer whose spouse itemizes
c (option 51 set to 2) must itemize and has no standard deduction.
       mustitem=law.ge.1990.and.sep.eq.2.and.int(extnd(51)).eq.2
       if(mustitem) stded=0d0
c Itemized Deductions                                                           
      if(c(26).gt.0d0.or.mustitem) then
c Option 79 can move the state year across the federal SALT cap.
         if(d(101).ge.2018) then
            asalt = c(217)
            cap = c(215)
            ratio = 0.d0
            xnet = 0.d0
c Match federal SALT to distinguish sales tax.
            saltinc = d(50)+d(51)+d(54)
            if(d(50).gt.0.d0.and.c(208).eq.0.d0.and.
     &         abs(asalt-saltinc).le.
     &         1d-6*max(1d0,abs(asalt))) then
               if(asalt.gt.cap.and.asalt.gt.0.d0) then
c              MO-A Part 2 worksheet: Schedule A lines 5a, 5d, 5e.
                  ratio = d(50) / asalt
                  xnet = ratio * cap
               else
c              MO-A line 9 logic
                  xnet = d(50)
               endif
            endif
         else
            xnet=precapmo(c,law)
         endif
c Payroll taxes are documented for itemizers from 1980.
         ficaded=0d0
         if(law.ge.1980) then
c MO-A lines 2-6. Employee FICA plus SE tax less the federal
c deduction (1040 line 27), which starts in 1990. In 2011-12
c it can exceed half of SE tax, and c(214) holds it then.
c From 2013 c(190) also includes Additional Medicare Tax.
            fedse=0d0
            if(d(101).ge.1990) fedse=.5d0*c(175)
            if(in(int(d(101)),2011,2012)) fedse=c(214)
            ficaded=c(190)-fedse
         endif
         if(law.le.2012) then
c Slot 24 includes investment interest and any Pease cut.
c Before 1987 it holds the full amount, not just the excess.
c The federal routine clears slot 24, not slot 30, when income is
c below the exemptions. This spouse must still itemize for Missouri.
            sched=c(24)
            if(c(26).le.0d0) then
               sched=c(30)-c(34)
c Slot 24 carries option 61's limit on the deduction (law87).
               if(in(int(d(101)),1987,2023).and.extnd(61).gt.0d0)
     &            sched=min(sched,extnd(61))
            endif
            xitded=max(0d0,sched-xnet+ficaded)
         else
            xitded=max(0d0,c(30)+ficaded-xnet)
            xitded=max(0d0,xitded-c(34))
         endif
       ided = int(d(4))                                                      
       if(law.eq.1999.and.ided.eq.-2) xitded=0                                  
       deduc=max(stded,xitded)                                                  
      else                                                                      
        deduc = stded                                                           
      endif
      rtf=0.d0
c RSMo 143.171 (1972 SB 549, p. 703). Nonrefundable credits
c already include the allowed 1987 Schedule R amount (c(240)).
      if(law.lt.2000) then
         fedtax=max(0d0,c(52)+c(63)+c(70)-c(58)+d(34)-c(59))
      else if(law.le.2020) then
c MO-1040 tax from federal return. In 2001 line 11 adds back
c Form 1040 line 47, so count only the other credits in c(58).
         fedcred=c(58)
         if(law.eq.2001.and.d(101).eq.2001)
     &      fedcred=c(142)+c(56)+c(81)+d(34)
c Subtract EIC, refundable education, first-time homebuyer,
c Making Work Pay and net premium credits as listed. Omit
c additional CTC and the 2008 and 2020 recovery rebates.
         taxret=c(52)-fedcred-c(59)
         if(law.ge.2009) taxret=taxret-c(92)
         if(in(law,2009,2011)) taxret=taxret-d(182)
         if(in(int(d(101)),2009,2010)) taxret=taxret-c(94)
         if(law.ge.2014) taxret=taxret-c(191)
c Other federal tax adds AMT and foreign tax credit back
c after the zero floor (2010 lines 10-12, 2020 lines 9-11).
         fedtax=max(0d0,taxret)+c(70)+d(34)
      else
c 2021 MO-1040 line 9, Form 1040 line 22 less EIC.
         fedtax=max(0d0,c(52)+c(70)-c(58)-c(59))
      endif
c Use whole dollars only for the MO-1040 percentage lookup.
      if(law.ge.2019) then      
        if(int(extnd(88)).gt.0.or.int(extnd(30)).ge.1) then
           hagi = anint(agi)
           if(bizp+bizs.gt.0d0)
     &        hagi=wdollar(agi-agimill(int(d(101))),d)
           if(hagi.le.25000.d0) then                                                
             rtf = .35d0                                                           
           else if(hagi.le.50000.d0) then                                           
             rtf = .25d0                                                           
           else if(hagi.le.100000.d0) then                                          
             rtf = .15d0     
           else if(hagi.le.125000.d0) then                                          
             rtf = .05d0                                                           
           else                                                                    
             rtf = 0.d0                                                            
           endif               
        else                                                  
           excess=max(0.d0,agi-50000.d0)
           rtf=max(0.d0,min(.35d0,.35d0-excess/250000.d0))
        endif
        fedtax = max(0d0,rtf*fedtax)
      endif                                                                     
c RSMo 143.171. Full liability before 1994, then $5,000 per filer.
c https://revisor.mo.gov/main/OneSection.aspx?section=143.171
      if(law.ge.1994) fedtax=min(fedtax,5000d0*filers)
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
c RSMo 143.021, from 1973: no tax on taxable income under 100. On
c a combined return it holds for each spouse (143.031.3). From 2017
c use the limit of the tax chart (ztax). Compare whole cents, without
c TAXSIM's own dividend of a tenth of a cent.
      divown=c(2)-cleanfagi(d,c)
      if(law.le.2016.and.wcent(taxinc-divown,d).lt.100d0) statax=0d0
      if(mst.eq.2.and.agi.gt.0.d0) then                                                         
         call uiowned(d,c,vui)
         call mosplit(agi,bizp,bizs,law,vui,c,agit,agis)
         dedtot = max(0.d0, agi - taxinc)
         call moalloc(d,agit,agis,divown,dedtot,taxinc,
     &                dedt,deds,taxyt,taxys,pct)
c        calculate MO income tax for each spouse
         if(law.le.2018) then
            call look2(motab,taxyt,10,n,taxt,aif,0.0d0,rth,d)
            call look2(motab,taxys,10,n,taxs,aif,0.0d0,rtw,d)
         else if(law.eq.2019) then
            call look2(motab19,taxyt,9,n,taxt,aif,0.d0,rth,d)
            call look2(motab19,taxys,9,n,taxs,aif,0.d0,rtw,d)
         else if(law.eq.2020) then
            call look2(motab19,taxyt,9,n,taxt,aif,0.d0,rth,d)
            call look2(motab19,taxys,9,n,taxs,aif,0.d0,rtw,d)
         else if(law.eq.2021) then
            call look2(motab21,taxyt,9,n,taxt,1.d0,0.d0,rth,d)
            call look2(motab21,taxys,9,n,taxs,1.d0,0.d0,rtw,d)
         else if(law.eq.2022) then
            call look2(motab22,taxyt,10,n,taxt,1.d0,0.d0,rth,d)
            call look2(motab22,taxys,10,n,taxs,1.d0,0.d0,rtw,d)
         else if(law.ge.2023) then
            call look2(motab23(1,1,law),taxyt,8,n,taxt,1d0,0d0,rth,d)
            call look2(motab23(1,1,law),taxys,8,n,taxs,1d0,0d0,rtw,d)
         endif
         if(in(law,2017,2022)) then
            if(taxyt.le.ztax(law)) taxt = 0.d0
            if(taxys.le.ztax(law)) taxs = 0.d0
         endif
         if(law.le.2016.and.int(extnd(88)).eq.1) then
            base=max(0d0,taxinc-divown)
            if(wcent(base*pct/100,d).lt.100d0) taxt=0d0
            if(wcent(base*(100-pct)/100,d).lt.100d0) taxs=0d0
         else if(law.le.2016) then
c Share out the income without the dividend, as the form would.
            part=0d0
            if(agit+agis.gt.divown) part=max(0d0,taxinc-divown)
     &         /(agit+agis-divown)
            if(wcent(part*(agit-.5d0*divown),d).lt.100d0) taxt=0d0
            if(wcent(part*(agis-.5d0*divown),d).lt.100d0) taxs=0d0
         endif
         call pickrt(rt,rth,rtw,statax,taxt+taxs)
         if(taxt+taxs.lt.statax) statax = taxt + taxs
      endif      
      taxbc=statax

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
      double precision function precapmo(c,law)
c Before 2018 Schedule A separates property tax. Exclude sales
c tax and reduce income tax by its share of the section 68 cut.
c The 1995 instructions (page 6) date that reduction from tax year
c 1993. Before then all state income tax comes off.
      implicit double precision(a-h,o-z)
      dimension c(255)
      precapmo=0d0
      if(c(208).eq.0d0.and.c(215).eq.c(217)) then
         precapmo=c(215)
         if(law.ge.1993.and.c(35).gt.0d0)
     &      precapmo=precapmo*(1d0-c(34)/c(35))
      endif
      end

      double precision function ptsinc(d,c,law,biz)
c MO-PTS: start with Missouri income after MO-A line 17.
c Lines 1-7 hold the RSMo 135.010(5) items from 1999 on.
c Line 1: federal AGI, or zero if it is negative (Eilian v.
c Director of Revenue, Mo. 2013, SC93075), less from 2025 the net
c capital gain of federal line 7a (MO-A line 18; 143.121.3(14)).
c Line 2: Social Security that federal AGI leaves out.
c Line 3: unemployment pay that federal AGI leaves out.
c Line 6: transfers.
c Line 7: add back capital and other nonbusiness losses under
c 135.010(5)(d). Treat otherprop as nonbusiness unless option 86
c replaces Schedule E. c(226) is the loss that
c Form 461 keeps out of federal AGI. Any loss below zero AGI
c stays out, because line 1 already ignores it.
c Round MO-1040 line 1 and MO-A lines 17 and 18 separately.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      fagi=c(2)-d(22)-agimill(int(d(101)))
      gain=0d0
      if(law.eq.2025) gain=max(0d0,c(6))
      closs=max(0d0,-c(6))
      if(extnd(86).le.0d0) closs=closs+max(0d0,-d(79)-c(226))
      below=max(0d0,-fagi)
c Line 3: unemployment pay that federal AGI leaves out (2020).
      aid=d(41)+max(0d0,d(82)-c(78))
      if(int(extnd(88)).eq.1) then
c The dividend marker can lift taxable benefits over a half dollar.
         benefit=c(79)
         round=fagiround(d,c,fagi,benefit)
         if(law.ge.2018) then
            off=agimill(int(d(101)))
            fagi=fedlines(d,c,fagi,benefit,off)
            below=max(0d0,-fagi)
            closs=closs-max(0d0,-c(6))+max(0d0,-wgains(d,c,stflate(d)))
            if(law.eq.2025) gain=max(0d0,wgains(d,c,stflate(d)))
         endif
         ptsinc=wdollar(max(0d0,fagi),d)-biz
     &      -wdollar(gain,d)
     &      +wdollar(c(84),d)-wdollar(benefit,d)+wdollar(aid,d)
     &      +max(0d0,wdollar(closs,d)-wdollar(below,d))
      else
         ptsinc=wcent(max(0d0,fagi)-biz-gain+c(84)-c(79)+aid
     &      +max(0d0,closs-below),d)
      endif
      end

      subroutine moalloc(d,agit,agis,divown,dedtot,taxinc,
     &                   dedt,deds,taxyt,taxys,pct)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).eq.1) then
c MO-1040 lines 5-7. Share the dummy dividend, but remove its
c effect on taxable benefits from their owner as in mosplit.
         flate=stflate(d)
         off=agimill(int(d(101)))/flate
         law=int(d(101))+int(extnd(79))
         iage=55
         if(law.ge.2007.and.law.le.2023.and.
     &      max(d(205),d(206)).ge.62d0) iage=62
         call benalloc(d,divown-off,iage,yt,st)
c Keep whole dollars in the return's year. Dividing both by
c flate again can put 7Y just below a half point. Round it up
c (97.5 becomes 98) and use the balance for 7S. A loss gets 0%.
         y=max(0d0,anint(rndup((agit-off/2-yt)*flate)))
         s=max(0d0,anint(rndup((agis-off/2-st)*flate)))
         pct=0d0
         if(y+s.gt.0d0) pct=anint(100*y/(y+s))
         dedt=dedtot*pct/100
         deds=dedtot*(100-pct)/100
c Line 25 (2021), line 27 (2025): split the subtotal itself.
         taxyt=taxinc*pct/100
         taxys=taxinc*(100-pct)/100
      else
         dedt = dedtot * agit / (agit + agis)
         deds = dedtot * agis / (agit + agis)
         taxyt = max(0.d0, agit - dedt)
         taxys = max(0.d0, agis - deds)
      endif
      end

      subroutine mosplit(agi,exclh,excls,law,d,c,agit,agis)
c Each spouse's Missouri income, RSMo 143.031. Taxable Social
c Security belongs to the spouse who receives it. splitagi adds it
c to pensions and divides the sum at age 55. For 2007 to 2023 the
c exemption (RSMo 143.125) gives it to the spouse of 62 or older, or
c half to each if both are. Move the difference. If nobody is 62,
c there is no exemption and splitagi's rule stays.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical in
      shift=0d0
      if(in(law,2007,2023).and.max(d(205),d(206)).ge.62d0) then
         call benalloc(d,c(79),55,pool,other)
         call benalloc(d,c(79),62,own,other)
         shift=own-pool
      endif
      call splitagi(agi,exclh-shift,excls+shift,d,c,agit,agis)
      end

      subroutine motax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyt,taxys,taxt,taxs
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision upper(1977:1997),lower(1977:1997)
      logical in
      dimension share(2018:2025),work(255),w(6)
      data share/.05d0,3*.10d0,.15d0,3*.20d0/
      data upper/2*7500,8500,9000,9500,2*10000,11000,11500,12000,
     &           12500,13000,13500,14000,14500,6*15000/
      data lower/3*2400,2600,3*2800,3400,3700,3900,4100,4300,
     &           5000,5300,5600,6*5900/

c MO-PTC, RSMo 135.010, 135.025 and 135.030. Rent and property
c tax together indicate part-year ownership with prorated tax.
      owned=d51
      rented=d(160)
      spouse=2000d0
      paid=owned+min(750d0,.2d0*rented)
c MO-PTS lines 11 and 12 are in whole dollars.
      iyear=int(d(101))+int(extnd(79))
      if(in(iyear,1999,2025).and.int(extnd(88)).eq.1)
     &   paid=wdollar(owned,d)+min(750d0,wdollar(.2d0*rented,d))
      if(law.ge.2008) then
         paid=min(1100d0,paid)
         base=14300d0
         if(owned.gt.0d0.and.rented.eq.0d0) then
            spouse=4000d0
            ymax=30000d0
         else
            ymax=27500d0
            if(law.ge.2020) ymax=27200d0
         endif
      else if(law.ge.1998) then
         paid=min(750d0,paid)
         base=13000d0
         ymax=25000d0
      else
         paid=min(750d0,paid)
         if(law.le.1984) paid=min(500d0,paid)
         if(law.le.1988) spouse=500d0
         base=lower(law)
         ymax=upper(law)
      endif
c Compare cents so the .001 dividend cannot move an income band.
      hy1=dnint(100d0*d(159))/100d0
c MO-A line 17, RSMo 143.022. Assume Missouri sources. Treat
c mixed farm/self-employment fields as Schedule C (farm profit
c also qualifies from 2023). Floor C before adding Schedule E
c part II. Split unassigned scorp like splitagi, never count rents.
      bizp=0d0
      bizs=0d0
      work=d
      if(in(iyear,1999,2025)) then
         if(extnd(86).gt.0d0) work(213)=0d0
         pass=work(213)
         if(d(2).eq.2) pass=pass/2
         cp=work(17)-work(216)+work(211)+work(212)
         cs=work(216)+work(214)+work(215)
         if(law.ge.2018) then
            bizp=share(law)*max(0d0,max(0d0,cp)+pass)
            bizs=share(law)*max(0d0,max(0d0,cs)+work(213)-pass)
         endif
c Only the claim takes business income from whole-dollar lines.
c Each business has a Schedule C. Only the S corporation part of E
c qualifies.
         claim=bizp+bizs
         if(law.ge.2018.and.int(extnd(88)).eq.1) then
c MO-PTS through 2025 uses the same unscaled profits as AGI.
            call cprofits(d,w)
            cp=sum([(wdollar(w(k),d),k=1,3)])
            cs=sum([(wdollar(w(k),d),k=4,6)])
            corp=wdollar(work(213),d)
            pass=corp
            if(d(2).eq.2) pass=corp/2
c MO-A line 17 rounds the deduction in each spouse's column.
            claim=wdollar(share(law)*max(0d0,max(0d0,cp)+pass),d)
     &         +wdollar(share(law)*max(0d0,max(0d0,cs)+corp-pass),d)
         endif
         hy1=ptsinc(d,c,law,claim)
      endif
c Later years have new limits and retain d(159).

      if(d(2).eq.2) hy1=hy1-spouse
      pcred=0d0
      if(d(9).gt.0d0.and.paid.gt.0d0.and.hy1.le.ymax) then
         if(hy1.le.base) then
            pcred=paid
         else
c RSMo 135.030 raises the rate at each income step. By default
c the steps are smoothed. Option 88 uses the claim chart, with the
c midpoints of the income and $25 tax bands, including a short
c final band at the income ceiling.
            step=300d0
            if(law.lt.1998) step=200d0
            steps=ceil((hy1-base)/step)
            yred=hy1
            taxpd=paid
            if(int(extnd(88)).eq.1) then
               bottom=base+(steps-1)*step
               yred=(bottom+min(ymax,bottom+step))/2
               taxpd=25d0*ceiling(paid/25d0)-12.5d0
            endif
c The 1/8 point steps double at 1% through 1978 and at 2%
c through 1997, up to 4%. From 1998 use 1/16 point per band.
            if(law.lt.1998) then
               knee=16
               if(law.le.1978) knee=8
               eighth=min(32d0,steps+max(0d0,steps-knee))
               pcred=max(0d0,taxpd-yred*eighth/800d0)
            else
               pcred=max(0d0,taxpd-yred*steps/1600d0)
            endif
            if(int(extnd(88)).eq.1) pcred=anint(pcred)
         endif
      endif

      if(law.le.2021) then
         call motax77(work,c,statax,law,bizp,bizs)
      else
         call motax22(work,c,statax,law,bizp,bizs)
      endif
      return
      end

c RSMo 143.131, IRC 63(c) and (f). Option 79 changes the
c worksheet year, leaving the federal election in place.
      double precision function stdmo(d,c,law,sep)
      implicit double precision (a-h,o-z)
      integer sep
      logical in,idyears
      double precision idearned
      common/idworksheet/depearn,idyears
      common/data51/d51
      dimension d(255),c(255),aged(2,1988:2025)
      dimension depmin(1988:2025),extra(1988:2025)
c Single or head, then married or surviving spouse.
      data aged/
     &  750,600, 750,600, 800,650, 850,650, 900,700, 900,700,
     &  950,750, 950,750,1000,800,1000,800,1050,850,1050,850,
     & 1100,850,1100,900,1150,900,1150,950,1200,950,
     & 1250,1000,1250,1000,1300,1050,1350,1050,1400,1100,
     & 1400,1100,1450,1150,1450,1150,1500,1200,1550,1200,
     & 1550,1250,1550,1250,1550,1250,1600,1300,1650,1300,
     & 1650,1300,1700,1350,1750,1400,1850,1500,1950,1550,
     & 2000,1600/
      data depmin/3*500,550,3*600,3*650,3*700,3*750,2*800,
     & 2*850,900,4*950,2*1000,4*1050,3*1100,1150,1250,1300,1350/
      data extra/10*0,8*250,7*300,9*350,2*400,2*450/
      nf=int(filing(mstsurv(int(d(2))),1.,2.,3.,2.))
      basic=zbrack(nf,law)/sep
      if(d(105).gt.0d0) then
c Federal earnings. From 2024 use the saved
c earnings including positive fellowship income only. Beside
c another federal year, half the self-employment tax comes off
c as in the state's year.
         if(int(d(101)).ne.law) then
            earned=idearned(d,law)
         elseif(d(101).ge.2024) then
            earned=merge(c(37),c(255),d(21).gt.0d0)
         else
            earned=depearn
         endif
         basic=min(basic,max(depmin(law),earned+extra(law)))
      endif
      boxes=d(9)+d(10)
      stdmo=basic+aged(merge(2,1,nf.eq.2),law)*boxes
c IRC 63(c)(1)(C) and (7): in 2008 and 2009 the deduction included
c real property tax of up to $500, or $1,000 on a joint return.
      if(in(law,2008,2009)) stdmo=stdmo
     &   +min(max(0d0,d51),max(1d0,d(7))*500d0)
      end

      subroutine motax22(d,c,statax,law,bizp,bizs)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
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
      dimension vui(255)
      dimension perc(2022:last),ssmax(2022:last)
      double precision motab22(2,10),motab23(2,8,2023:last)
      integer sep                                                               
      logical in,mustitem,eligible
      dimension stdeda(4,2022:last)

      dimension disqa(2023:last)
      data disqa/4050,4300,4400/

      data stdeda/
     2  12950,19400,1750,1400,  13850,20800,1850,1500,  
     4  14600,21900,2000,1600,  15750,23625,2000,1600/
      
c ssmax from MO-A part3 section A line 7
c maximum social security benefit amount                                        
      data ssmax/41373d0,44683d0,46381d0,47633d0/                          

c 2022 MO-1040 tax chart: $0 to $111 tax is $0 (ztax test below);
c at least $112, 1.5% of all MO taxable income, so no 0% band.
      data motab22/   111d0,1.5d0, 1121d0,1.5d0, 2242d0,2d0, 
     & 3363d0,2.5d0, 4484d0,3d0, 5605d0,3.5d0, 6726d0,4d0,
     & 7847d0,4.5d0, 8968d0,5d0,   1d20,5.3d0/
     
      data motab23/
     3 1207d0,    0d0,2414d0,2d0,3621d0,2.5d0,4828d0,    3d0,
     & 6035d0,  3.5d0,7242d0,4d0,8449d0,4.5d0,  1d20, 4.95d0,
     4 1273d0,    0d0,2546d0,2d0,3819d0,2.5d0,5092d0,    3d0,
     & 6365d0,  3.5d0,7638d0,4d0,8911d0,4.5d0,  1d20, 4.80d0,
     5 1313d0,    0d0,2626d0,2d0,3939d0,2.5d0,5252d0, 3.00d0,
     & 6565d0,  3.5d0,7878d0,4d0,9191d0,4.5d0,  1d20, 4.70d0/

      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      ssaxmp=0d0

c AGI                                                                           
c almost exactly federal definition of agi                                      
      agi=c(2)-d(22)-bizp-bizs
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
          call uiowned(d,c,vui)
          call mosplit(agi,bizp,bizs,law,vui,c,agit,agis)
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
c MO-A Part 3 Section C requires age 62 by December 31.
c An aged exemption establishes age 65 when both ages are absent.
         if(d(205).eq.0.and.d(206).eq.0.and.d(9).gt.0) then
            xc7=c(79)
         else
            call benalloc(d,c(79),62,pent,pens)
            xc7=0d0
            if(d(205).ge.62) xc7=xc7+pent
            if(d(206).ge.62) xc7=xc7+pens
         endif
         ssaxmp=max(0d0,xc7-xc3)
      elseif(law.ge.2024) then
c         if(d(205).ge.62.or.d(9).ge.1) then
c            ssaxmp=c(79)/d(7)
c         endif
c         if(d(206).ge.62.and.d(206).gt.0.or.d(9).ge.2) then
c            ssaxmp=ssaxmp+c(79)/d(7)
c         endif
         call benalloc(d,c(79),0,pent,pens)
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
      xb4=filing(mst,25000.,32000.,25000.,16000.)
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
      stded=c(177)
c Leave projections beyond the last Missouri tax chart alone.
      if(int(extnd(79)).ne.0.and.
     &   int(d(101))+int(extnd(79)).le.last)
     &   stded=stdmo(d,c,law,sep)
c RSMo 143.131 from 1990. A separate filer whose spouse itemizes
c (option 51 set to 2) must itemize and has no standard deduction.
      mustitem=sep.eq.2.and.int(extnd(51)).eq.2
      if(mustitem) stded=0d0
c Itemized Deductions                                                           
      if(c(26).gt.0d0.or.mustitem) then
         asalt = c(217)
         cap = c(215)
         ratio = 0.d0
         xnet = 0.d0
c Match federal SALT to distinguish sales tax.
         saltinc = d(50)+d(51)+d(54)
         if(d(101).lt.2018) then
            xnet=precapmo(c,law)
         else if(d(50).gt.0.d0.and.c(208).eq.0.d0.and.
     &      abs(asalt-saltinc).le.
     &      1d-6*max(1d0,abs(asalt))) then
            if(asalt.gt.cap.and.asalt.gt.0.d0) then
c           MO-A Part 2 worksheet: Schedule A lines 5a, 5d, 5e.
               ratio = d(50) / asalt
               xnet = ratio * cap
            else
               xnet = d(50)
            endif
         endif
c MO-A Part 2 lines 2-7: employee payroll tax with the additional
c Medicare tax once (c(190) includes it); self-employment tax less
c the federal deduction for half of it (Schedule 1, line 15)
c Option 79 can pair these years with an earlier federal one. The
c deduction starts in 1990, and c(214) holds it for 2011-12.
         fedse=0d0
         if(d(101).ge.1990) fedse=.5d0*c(175)
         if(in(int(d(101)),2011,2012)) fedse=c(214)
         ficaded=c(190)-fedse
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
c MO-1040 line 9: Form 1040 line 22 (after nonrefundable credits)
c minus the earned income credit (line 27/27a)
      fedtax = max(0.d0,c(52)+c(70)-c(58)-c(59))

c RSMo 143.171 federal tax deduction percentage (2019+):
c Option 88/30 uses the statutory AGI tiers; default mode smooths
c linearly between band midpoints so marginal rates stay continuous.
      if(int(extnd(88)).gt.0.or.int(extnd(30)).ge.1) then
         hagi = anint(agi)
         if(bizp+bizs.gt.0d0)
     &      hagi=wdollar(agi-agimill(int(d(101))),d)
         if(hagi.le.25000.d0) then
            rtf = .35d0
         else if(hagi.le.50000.d0) then
            rtf = .25d0
         else if(hagi.le.100000.d0) then
            rtf = .15d0
         else if(hagi.le.125000.d0) then
            rtf = .05d0
         else
            rtf = 0.d0
         endif
      else
         if(agi.le.12500.d0) then
            rtf = .35d0
         else if(agi.le.37500.d0) then
            rtf = .35d0 - .10d0*(agi-12500.d0)/25000.d0
         else if(agi.le.75000.d0) then
            rtf = .25d0 - .10d0*(agi-37500.d0)/37500.d0
         else if(agi.le.112500.d0) then
            rtf = .15d0 - .10d0*(agi-75000.d0)/37500.d0
         else if(agi.le.137500.d0) then
            rtf = .05d0 - .05d0*(agi-112500.d0)/25000.d0
         else
            rtf = 0.d0
         endif
      endif
      fedded = max(0d0,rtf*fedtax)
c https://revisor.mo.gov/main/OneSection.aspx?section=143.171
      fedded=min(fedded,5000d0*max(1d0,d(7)))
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
         call uiowned(d,c,vui)
         call mosplit(agi,bizp,bizs,law,vui,c,agit,agis)
         dedtot = max(0.d0, agi - taxinc)
         divown=c(2)-cleanfagi(d,c)
         call moalloc(d,agit,agis,divown,dedtot,taxinc,
     &                dedt,deds,taxyt,taxys,pct)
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
            call look2(motab22,taxyt,10,n,taxt,1.d0,0.d0,rth,d)
            call look2(motab22,taxys,10,n,taxs,1.d0,0.d0,rtw,d)
         else if(law.ge.2023) then
            call look2(motab23(1,1,law),taxyt,8,n,taxt,1d0,0d0,rth,d)
            call look2(motab23(1,1,law),taxys,8,n,taxs,1d0,0d0,rtw,d)
         endif
         if(law.eq.2022) then
            if(taxyt.le.111) taxt = 0.d0
            if(taxys.le.111) taxs = 0.d0
         endif
         call pickrt(rt,rth,rtw,statax,taxt+taxs)
         if(taxt+taxs.lt.statax) statax = taxt + taxs
      endif      
      taxbc=statax
      earncr=0

c MO-WFTC line 2. Check the filing status. From 2024 MO-1040
c also lists claimed dependents as a separate filing status.
      if(law.ge.2023.and.sep.eq.1.and.
     &   (law.eq.2023.or.d(105).eq.0d0)) then
c RSMo 143.177: 26 U.S.C. 32(i) bars investment income that
c "exceeds" the limit. The 2023 form also bars the limit itself.
         if(law.eq.2023) then
            eligible=c(179).lt.disqa(law)
         else
            eligible=wcent(c(179)-eicdiv()/stflate(d),d)
     &               .le.wcent(disqa(law),d)
         endif
         if(eligible) then
            if(law.eq.2023) then
               earncr=min(statax,.1*c(59))
            else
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
