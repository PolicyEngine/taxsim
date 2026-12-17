      subroutine intax77(d,c,statax,law)                                  
c guessed at 2024 eicrate, Need to fix eitc 2011+
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      double precision modagi                                                   
      double precision ineiclimit
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),eld1(2,4), eld2(2,4)                      
      dimension ptab(2,9),rate(1977:last),eicrate(2021:last)                                       
      dimension  crmax(2011:2022,0:2), ymax(2011:2022,0:2)                      
      dimension rtbase(2011:2022,0:2), rtless(2011:2022,0:2)                    
c 2011-20 use continuous state credit amounts. For 2021 the
c rates and maxima are BEFORE rounding and applying Indiana's 9%.
c Rev. Proc. 2020-45 sec. 3.07 (before the federal expansion).
      data crmax/
     &  42.0d0,  43.0d0,44.0d0,2*45.0d0,2*46.0d0,47.d0,2*48.d0,
     &  543.15d0,las*56.d0,
     1   279.0d0, 285.0d0, 293.0d0,297.0d0,302.d0,304.d0,306.d0,311.d0,
     1   317.0d0, 323.0d0,3617.60d0,las*313.d0,
     2   460.0d0, 471.0d0, 483.0d0,491.0d0,499.d0,501.d0,505.d0,514.d0,
     2   525.0d0, 533.0d0,5980.d0,las*616.d0/
      data ymax/
     &  7600.0d0, 7800.0d0, 8000.0d0, 8200.0d0,3* 8400.d0,8500.d0,
     &  8650.0d0, 8900.0d0, 8880.d0,las*9250.d0,
     1 16750.0d0,17150.0d0,17550.0d0,17900.0d0,2*18200.d0,18350.d0,
     1 18750.0d0,19100.0d0,19350.0d0,19520.d0,las*20200.d0,
     2 16750.0d0,17150.0d0,17600.0d0,17950.0d0,2*18200.d0,18400.d0,
     2 18700.0d0,19050.0d0,19350.0d0,19520.d0,las*20200.d0/

      data rtbase/
     & 10*.006885d0,.0765d0,.006885d0,
     1 10*.030600d0,.34d0,.030600d0,
     2 10*.036000d0,.40d0,.036000d0/
      data rtless/
     & 10*.006885d0,.0765d0,.006885d0,
     1 10*.014382d0,.1598d0,.014382d0,
     2 10*.018954d0,.2106d0,.018954d0/

      data eld1/ 1000.0d0, 65.0d0,3000.0d0, 35.0d0,10000.0d0,                   
     & 25.0d0,1.e20,0.0d0/                                                      
      data eld2/ 1000.0d0,100.0d0,3000.0d0, 50.0d0,10000.0d0,                   
     & 40.0d0,1.e20,0.0d0/           
c added top bracket without access to any docs                                           
      data ptab/ 500.0d0, .750d0, 1000.0d0, .70d0, 1500.0d0, .50d0,             
     & 2000.0d0, .40d0, 2500.0d0,.30d0, 3000.0d0, .250d0, 4000.0d0,             
     &.20d0, 5000.0d0, .10d0,1d20,0d0 /                                                  
      data rate/3*.02d0,3*.019d0,4*.03d0,.032d0,27*.034d0,2*.033d0,             
     & 5*.0323d0,.0323d0,.0315d0,.0305d0,las*.03d0/
      data eicrate/.09d0,3*.1d0,las*.1d0/                                                               

      rt = rate(law)                                                            
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi = max(0.0d0,c(2)-d(22))                                       
c Social Security Benefits are not taxable in Indiana                           
      agi = agi - c(79)      
c 2020 unemployment compensation                                                
      if(law.eq.2020) agi = agi + d(82) - c(78)                         
c 2020 fed. stded+ cash $300 contribution                                       
      if(law.eq.2020.and.c(26).lt.1.d0)                                    
     & agi = agi + min(300.d0,d(58)) 
      if(law.eq.1981) agi=agi+divexc(d,c,law)-min(d(12),100.*        
     & d(7))                                                                 
c 2009 you must add back the unemployment compensation                          
c not included on your federal tax return                                       
      if(law.eq.2009.and.d(82).gt.0.0d0)                                     
     & agi = agi + min(d(82),d(7)*2400.0d0)                               
c Nontaxable portion of unemployment compensation                               
      if(d(82).gt.0.0d0) then                                                
         untax = 12000.                                                         
         if(mst.eq.2) untax = 18000.                                            
         if(law.le.2008) then                                                   
           xlin6 = min(c(78),.5*max(0.0d0,c(2)-untax))                
           unded = c(78) - xlin6                                           
         else                                                                   
           xlin7 = .5*max(0.0d0,c(2)+d(82)-c(78)-untax)            
           unded = max(0.0d0,d(82) - xlin7)                                  
         endif                                                                  
         agi = agi - unded                                                      
      endif                  
c Rent deduction                                                                
      dedr = 0.                                                                 
      if(law.ge.1979.and.law.le.1998) then                                      
         dedr = min(d(160),1500.0d0)                                         
      else if(law.ge.1999.and.law.le.2002) then                                 
         dedr = min(d(160),2000.0d0)                                         
      else if(law.ge.2003.and.law.le.2007) then                                 
         dedr = min(d(160),2500.0d0)                                         
      else if(law.ge.2008) then                                                 
         dedr = min(d(160),3000.0d0)                                         
      endif                  
      if(sep.eq.2) dedr = dedr/sep                                              
c New in 1999 Homeowner's Residential Property Tax Deduction                    
      dedown = 0.                                                               
      if(law.ge.1999) dedown = min(d(51),2500.0d0)                           
      if(sep.eq.2) dedown = dedown/sep 
                                         
c New 1997-1998 , an earned income tax deduction if agi<$12,000.                
      dedei = 0.                                                                
      if((law.eq.1997.or.law.eq.1998).and.d(8).gt.0.and.                     
     &    agi.lt.12000.and.                                                     
     &    .8*max(0.0d0,agi).lt.d(11)+d(17))                               
     &           dedei = 12000. - max(0.0d0,agi)                                
c Deductions                                                                    
      deduc = dedr + dedei+dedown                  
c Exemptions                                                                    
      exemp=0.                                                                  
c Additional exemptions for elderly are correct                                 
      if(law.le.1979) then                                                      
        exemp=(d(7)+d(9))*1000.+(d(8)+d(10))*500.                   
      else if(law.ge.1980.and.law.le.1984) then                                 
        exemp=(c(68)+d(9))*500.                                         
        if(mst.eq.2) then                                                       
          xtra1=twn((agi/3)-500.d0,0.0d0,500.0d0)                               
          xtra2=twn(((agi*2)/3)-500.d0,0.0d0,500.0d0)                           
          xtra=xtra1+xtra2                                                      
        else if(mst.ne.2) then                                                  
          xtra=twn(agi-500.d0,0.0d0,500.0d0)                                    
        endif                                                                   
        exemp=exemp+xtra                                                        
      else if(law.eq.1985.or.law.eq.1986) then                                  
        exemp=c(68)*1000.d0                                                
      else if(law.ge.1987) then                                                 
        exemp=(d(105)+c(68)+d(9)+d(10))*1000.d0                   
c Beginning in 1997 , an additional exemption of $500 is allowed for            
c For 1999,an additional exemption of $500 for elder with fedagi < $40k         
        if(law.ge.1999) exemp = exemp+                                          
     &      xif(c(2).lt.40000.,500.0d0)*d(9)                            
      endif               
c 1997-1998 additional exemption for Dependent child $500 and $1500 in 1999
      neic=int(d(8)-d(209))
      if(d(255).eq.0.d0) neic=int(d(8))     
      if(law.eq.1997.or.law.eq.1998) then                                       
         exemp = exemp + 500.*neic                                           
      elseif(law.ge.1999) then
         exemp = exemp + 1500.*neic
      endif                         
c Calculation of Tax                                                            
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
      statax=taxinc*rate(law)                                                   
      if(law.eq.1979)statax=statax*.85                                          
      taxbc=statax
c Credits                                                                       
c Credit before 1981                                                            
      ptax=d(51)+.2*d(160)                                                
      pcred=0.                                                                  
      if(law.le.1980.and.d(9).gt.0)pcred=twn(tablki(ptab,9,                  
     &               d(159),d)*ptax,0.0d0,500.0d0)                        
c Elderly credits for all years                                                 
      ecred=0.                                                                  
      if(d(9).gt.0.and.c(2).lt.10000) then                              
        if(law.le.1980)ecred=xif(d(159).lt.15000.,25.0d0)                    
        if(law.le.1979)ecred=ecred+2./15.*c(54)                            
        if(law.eq.1980)ecred=ecred+19./150.*c(54)                          
        if(law.ge.1981.and.law.le.1984) then                                    
          ecred=tablki(eld1,4,c(2),d)                                   
          if(d(9).gt.1..and.mst.eq.2) ecred=ecred+25.                        
        endif                                                                   
        if(law.ge.1985) then                                                    
          ecred=tablki(eld2,4,c(2),d)
          if(d(9).gt.1.and.mst.eq.2)ecred=ecred + 40.                        
        endif                                                                   
      endif                                                                     
c 60    continue 
                                                               
c Since 1999, Earned Income Credit: Schedule IN-EIC.                            
      earncr = 0.
      if(law.ge.1999.and.law.le.2002                                            
     &   . and.d(8).gt.0.and.(c(37).ge..8*c(65)                    
     &   .or.c(65).lt.1.d0).and.c(65).lt.12000) then
         if(c(59).gt.0) earncr = .034*(12000.-max(0.0d0,c(65)))                       
      else if(law.ge.2003.and.law.le.2008) then           
         earncr =  .06*c(59)                                                 
      else if(law.ge.2009.and.law.le.2010) then                              
         d8 = d(8)                                                         
         if(d8.gt.2) then                                                     
           d(8) = 2                                                        
           call nlaw(d,law)                                                
         endif                                                                
         d(8) = d8
         call nlaw(d,law)
         earncr =  .09*c(59)                                               
      elseif(in(law,2011,2021)) then
c Schedule IN-EIC uses federal qualifying children. Indiana's
c separate table stops at two (IC 6-3.1-21-6).
         nkids=numlt(19,d)
         ieic=min(2,nkids)
         copy=eiccopy(d)
         earny=eicearned(d,c)
         seadj=seadjustin(d,c,law)
         fedagi=eicagi(d,c,law,copy,seadj)
         modagi=eicagin(d,c,fedagi,copy)
         fedcr=c(59)
         if(copy.ne.0d0) call ineicfed(d,c,law,copy,fedagi,fedcr)
c Preserve half-dollar ties in the table lookups after the SE
c deduction, alimony exclusion and dividend correction.
         fuzz=4d0*epsilon(1d0)*(abs(c(2))+abs(c(37))+abs(copy)
     &        +abs(seadj)+abs(modagi-fedagi)+abs(c(79))+abs(d(21)))
         fileearn=anint(earny+seadj+fuzz)
         fileagi=anint(modagi+fuzz)
         elig=1d0
c Pub. 596 checklist: at least $1 of earnings.
         if(fedcr.le.0d0.or.fileearn.lt.1d0) elig=0d0
         dylim=dy(law)
         if(law.eq.2021) then
            dylim=3650d0
            earny=fileearn
            modagi=fileagi
         else
c Use the actual end bands for eligibility. Inside that range
c keep the continuous phase-in and phaseout on unrounded income.
            ceiling=ineiclimit(law,mst,nkids,fileearn,fileagi,
     &                         anint(fedagi+fuzz))
            fedagi=eicagi(d,c,law,copy,0d0)
            modagi=eicagin(d,c,fedagi,copy)
         endif
c Publication EIC, Worksheet 1. An active loss cannot offset
c passive income in the investment test, even before 2021.
         if(dyexsc(d,c).gt.dylim) elig=0d0
         if(ieic.eq.0.and..not.in(int(d(205)),25,64).and.
     &      (mst.ne.2.or..not.in(int(d(206)),25,64))) elig=0d0
         crm = crmax(law,ieic)
         ym = ymax(law,ieic)
         rtbs = rtbase(law,ieic)
         rtlw = rtless(law,ieic)
         if(law.eq.2021) then
c IT-40 pp. 34-42. Use the midpoint of each $50 table band.
c The last nonzero bands end at $15,900/$42,100/$47,900.
            earny=50d0*aint(earny/50d0)+25d0
            modagi=50d0*aint(modagi/50d0)+25d0
         endif
         eicpo=rtlw*max(0d0,max(modagi,earny)-ym)
         earncr=elig*max(0d0,min(rtbs*earny,crm-eicpo))
         if(law.eq.2021) then
c Round the reference EIC to dollars before taking 9 percent.
            earncr=anint(.09d0*anint(earncr))
            earncr=max(0d0,earncr-anint(.09d0*c(70)))
         else
            earncr=min(earncr,ceiling)
         endif
      elseif(law.gt.2021) then 
         earny=c(37)
         if(c(179).le.3800) then 
            d7=d(7)
            d8=d(8)
            d(7)=1
            d(8)=min(d(8),2d0)
            call eiccr(d,law,agi,earny,earncr,rtbs)
            earncr=eicrate(law)*earncr
            d(7)=d7
            d(8)=d8
            call eiccr(d,law,agi,earny,dummy,rtbs)
         endif
      endif
      credit = pcred + ecred + earncr
c  negative tax is refunded; 2/13/91 new accounting for refundable credit
      statax = statax - credit 
c 2012 year only -- Automatic Taxpayer Refund Credit
      if(law.eq.2012.and.statax.gt.0) then
         credit = credit + 111*d(7)
         statax = statax - 111*d(7)
      endif                                   
c  negative tax is refunded; 2/13/91 new accounting for refundable crdt         
      if(law.ge.1980.and.law.le.1994)                                           
     & statax = statax-min(d(38),max(statax,0.0d0))                          
c The Solar and Wind Energy Carry-Over Credit has been repealed since 1995.     
c Therefore, no additional carryover credits are allowed.
c Rebate
      if(law.ge.2020.and.d(105).eq.0.d0) then
         rebate=325.d0*d(7)
         rebate=rebatef(rebate,law,2020,2022)
      else
         rebate=0d0
      endif
      statax=statax-rebate
      return                                                                    
      end                                                                       
      subroutine intax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2022) then
         call intax77(d,c,statax,law)
      else
         call intax23(d,c,statax,law)
      endif
      return
      end

      subroutine intax23(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      double precision modagi                                                   
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      dimension eld2(2,4)                     
      dimension rta(2023:last)
      data rta/3.15,3.05,3.00/
      data eld2/ 1000.0d0,100.0d0,3000.0d0, 50.0d0,10000.0d0,
     & 40.0d0,1.e20,0.0d0/
       
      rt = rta(law)/100d0                                                            
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi = max(0.0d0,c(2)-d(22)) 
                                      
c Social Security Benefits are not taxable in Indiana                           
      agi = agi - c(79)      

c Nontaxable portion of unemployment compensation                               
      if(d(82).gt.0.0d0) then                                                
         untax = 12000.                                                         
         if(mst.eq.2) untax = 18000.                                            
         xlin7 = .5*max(0.0d0,c(2)+d(82)-c(78)-untax)            
         unded = max(0.0d0,d(82) - xlin7)                                  
         agi = agi - unded                                                      
      endif                  

c Rent deduction                                                                
      dedr = min(d(160),3000.0d0)                                         
      if(sep.eq.2) dedr = dedr/sep                                              

c Homeowner's Residential Property Tax Deduction                    
      dedown = min(d(51),2500.0d0)                           
      if(sep.eq.2) dedown = dedown/sep 
                                         
c Deductions                                                                    
      deduc = dedr+dedown
                  
c Exemptions                                                                    
      exemp=(d(105)+c(68)+d(9)+d(10))*1000.d0                   
      exemp = exemp+xif(c(2).lt.40000.,500.0d0)*d(9)                            

c 1997-1998 additional exemption for Dependent child $500 and $1500 in 1999
      neic=int(d(8)-d(209))
      if(d(255).eq.0.d0) neic=int(d(8))     
      exemp = exemp + 1500.*neic

c Calculation of Tax                                                            
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
      statax=taxinc*rt                                                   
      taxbc=statax

c Credits                                                                       

c Elderly credits for all years                                                 
      ecred=0.                                                                  
      if(d(9).gt.0.and.c(2).lt.10000) then                              
         ecred=tablki(eld2,4,c(2),d)
         if(d(9).gt.1.and.mst.eq.2)ecred=ecred + 40.                        
      endif                                                                   

c Earned Income Credit: Schedule IN-EIC.                            
      earncr=.1*c(59)
      credit=ecred+earncr
      statax = statax - credit

c Rebate
      if(d(105).eq.0.d0) then
         rebate=325.d0*d(7)
         rebate=rebatef(rebate,law,2020,2022)
      else
         rebate=0d0
      endif
      return                                                                    
      end                                                                       
      double precision function eicagin(d,c,fedagi,copy)
c Publication EIC, Worksheet 3: modified AGI for Indiana's credit,
c 2011-21. Capital losses count in full (line 3) and business losses
c at 75% (line 12). Schedule C stands alone (line 5). Rental real
c estate, partnerships and S corporations combine first (lines
c 7-10), so otherprop and scorp, both in c(8), offset each other.
c TAXSIM has no input for the trust, royalty and personal property
c losses that count in full (lines 13-16).
      implicit double precision (A-H,O-Z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),dd(255)
c Option 49 drops one input from the federal return and restores it
c after, so c() excludes it but d() has it back (see eicmagi).
      dd = d
      i49 = int(extnd(49))
      if(i49.ge.1.and.i49.le.255) dd(i49) = 0d0
      semp = dd(17)+dd(211)+dd(214)+dd(212)+dd(215)
      bloss=max(0d0,-semp)+max(0d0,copy-c(8))
      caploss=max(0d0,-c(6))
      eicagin=max(0d0,fedagi+caploss+.75d0*bloss)
      end

      double precision function ineiclimit(law,mst,nkids,earned,
     &                                     modified,federal)
c Annual IT-40 EIC tables, 2011-20. The first and last payable
c amounts are $1. Limit the continuous approximation throughout
c those bands so eligibility never switches by more than $1.
      implicit none
      integer law,mst,nkids,k,last(2011:2020,0:2)
      integer finish(2011:2020,0:2),fedlast(0:2),fedend(0:2)
      double precision earned,modified,federal,income
c Start of the final $1 bands, then the first $0 bands. In 2020
c the last $50 of the checklist range already pays zero for
c zero or one child (IT-40 pp. 38, 41).
      data last/
     & 13400,13750,14150,14350,14600,14650,14800,15050,15350,15600,
     & 35950,36800,37850,38400,39050,39200,39500,40200,41000,41650,
     & 40900,41850,43050,43700,44400,44550,44950,45700,46600,47350/
      data finish/
     & 13550,13900,14300,14500,14750,14800,14950,15200,15500,15750,
     & 36050,36900,37900,38500,39100,39250,39600,40300,41050,41700,
     & 40950,41950,43100,43750,44450,44600,45000,45800,46700,47400/
      data fedlast/14100,37750,42950/,fedend/14250,37850,43000/
      k=min(nkids,2)
      income=max(earned,modified)
      ineiclimit=huge(1d0)
      if(earned.lt.50.or.(k.eq.0.and.earned.lt.200).or.
     &   income.ge.last(law,k)) ineiclimit=1d0
      if((k.eq.0.and.earned.lt.50).or.income.ge.finish(law,k))
     &   ineiclimit=0d0
c Worksheets A and B also cap the credit at 9% of federal EIC.
c Pub. 596, 2011 p. 57 and 2013 pp. 28, 32-33. Only these
c nonjoint columns reach $1 or zero earlier. Use AGI before
c Worksheet 3 adds back losses.
      if(mst.eq.2.or.nkids.gt.2) return
      income=max(earned,federal)
      if(law.eq.2011.and.k.eq.1.and.income.ge.36000)
     &   ineiclimit=0d0
      if(law.eq.2013) then
         if(income.ge.fedlast(k)) ineiclimit=min(ineiclimit,1d0)
         if(income.ge.fedend(k)) ineiclimit=0d0
      endif
      end

      double precision function seadjustin(d,c,law)
c Replace the continuous deduction only for table lookups.
c sstax saves each filer's line 4a, before the $400 test.
c Schedule SE lines 4a, 9-13, in cents. Guard exact half-cent
c ties against binary conversion of the 92.35 percent product.
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      seadjustin=0d0
      if(law.le.2012) then
         seadjustin=c(214)
      else
         if(extnd(87).gt.0d0) return
         seadjustin=.5d0*c(175)
      endif
      do i=1,2
         base=100d0*c(218+i)
         base=anint(base+2d0*epsilon(1d0)*abs(base))
         if(base.lt.40000d0) cycle
         room=max(0d0,ssmax(law)-max(0d0,d(84+i)))
         covered=min(base,anint(100d0*room))
         hi=anint(29d0*base/1000d0)
         if(law.le.2012) then
c 2011-12 long Schedule SE lines 10-13, payroll tax holiday.
            oasdi=anint(104d0*covered/1000d0)
            ded=anint((596d0*oasdi+500d0*hi)/1000d0)
         else
            oasdi=anint(124d0*covered/1000d0)
            ded=anint((oasdi+hi)/2)
         endif
         seadjustin=seadjustin-ded/100d0
      enddo
      end

      subroutine ineicfed(d,c,law,copy,fedagi,fedcr)
c A duplicate can exhaust the federal credit or push investment
c income over its limit. Ask the federal routine about eligibility
c with the same correction. eiccr reads and writes /newshr/, not
c the local copy passed to intax by statax. Restore it afterward.
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255),dd(255),saved(255)
      common /newshr/ fed(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dd=d
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) dd(i49)=0d0
      dd(12)=dd(12)-eicdiv()
      saved=fed
      fed(2)=fedagi
      fed(8)=c(8)-copy
      call eiccr(dd,law,fedagi,c(37),fedcr,rtbs)
      call eicage(law,dd,eicf)
      fedcr=fedcr*eicf
      fed=saved
      end
