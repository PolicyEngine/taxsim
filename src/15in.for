      subroutine intax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      double precision q(255),ineic
      logical in
      double precision modagi                                                   
      common/data51/d51
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),eld1(2,4), eld2(2,4)                      
      dimension ptab(2,9),rate(1977:last)
      dimension  crmax(2011:2022,0:2), ymax(2011:2022,0:2)                      
      dimension rtbase(2011:2022,0:2), rtless(2011:2022,0:2)                    
c Indiana's continuous schedule through 2022. In 2021 and 2022
c apply 9% and 10% after computing the credit at federal rates
c with no joint increment (Rev. Procs. 2020-45, sec. 3.07 and
c 2021-45, sec. 3.06). The state has its own income limits.
      double precision cutoff(0:2,2021:2022)
      data cutoff/15900d0,42100d0,47900d0,
     &            16400d0,43450d0,49399d0/
      data crmax/
     &  42.0d0,  43.0d0,44.0d0,2*45.0d0,2*46.0d0,47.d0,2*48.d0,
     &  543.d0,560.d0,
     1   279.0d0, 285.0d0, 293.0d0,297.0d0,302.d0,304.d0,306.d0,311.d0,
     1   317.0d0, 323.0d0,3618.d0,3733.d0,
     2   460.0d0, 471.0d0, 483.0d0,491.0d0,499.d0,501.d0,505.d0,514.d0,
     2   525.0d0, 533.0d0,5980.d0,6164.d0/
      data ymax/
     &  7600.0d0, 7800.0d0, 8000.0d0, 8200.0d0,3* 8400.d0,8500.d0,
     &  8650.0d0, 8900.0d0, 8880.d0,9160.d0,
     1 16750.0d0,17150.0d0,17550.0d0,17900.0d0,2*18200.d0,18350.d0,
     1 18750.0d0,19100.0d0,19350.0d0,19520.d0,20130.d0,
     2 16750.0d0,17150.0d0,17600.0d0,17950.0d0,2*18200.d0,18400.d0,
     2 18700.0d0,19050.0d0,19350.0d0,19520.d0,20130.d0/

      data rtbase/
     & 10*.006885d0,2*.0765d0,
     1 10*.030600d0,2*.34d0,
     2 10*.036000d0,2*.40d0/
      data rtless/
     & 10*.006885d0,2*.0765d0,
     1 10*.014382d0,2*.1598d0,
     2 10*.018954d0,2*.2106d0/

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

      rt = rate(law)                                                            
      mst = int(d(2))
c The standard trial saves property tax separately from d(51).
      paid=d51
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi = max(0.0d0,c(2)-d(22))                                       
c Social Security Benefits are not taxable in Indiana                           
      agi = agi - c(79)      
c Add back only unemployment excluded federally ($2,400 per
c recipient in 2009). IT-40 Schedule 1, line 7, boxes A - B.
c https://forms.in.gov/download.aspx?id=7505
      if(law.eq.2009.or.law.eq.2020) agi = agi + d(82) - c(78)
c 2020 fed. stded+ cash $300 contribution                                       
      if(law.eq.2020.and.c(26).lt.1.d0)                                    
     & agi = agi + c(235)
c Use the federal year for the exclusion added back.
      iexyr=int(d(101))
      if(law.eq.1981) agi=agi+divexc(d,c,iexyr)
     &   -min(d(12),100.*d(7))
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
c Renter's deduction (IC 6-3-2-6). IT-40 Schedule 2, line 1
c allows rent paid up to the annual cap. SEA 408 (2020), sec. 23
c sets a $1,500 MFS cap from 2021. See both IT-40 booklets, p. 15.
c 2020 https://forms.in.gov/Download.aspx?id=14769
c 2021 https://forms.in.gov/Download.aspx?id=15125
      dedr = 0.                                                                 
      if(law.ge.1979.and.law.le.1998) then                                      
         dedr = min(d(160),1500.0d0)                                         
      else if(law.ge.1999.and.law.le.2002) then                                 
         dedr = min(d(160),2000.0d0)                                         
      else if(law.ge.2003.and.law.le.2007) then                                 
         dedr = min(d(160),2500.0d0)                                         
      else if(law.ge.2008.and.law.le.2020) then
         dedr = min(d(160),3000.0d0)                                         
      else if(law.ge.2021) then
         dedr = min(d(160),3000.d0/sep)
      endif                  
c New in 1999 Homeowner's Residential Property Tax Deduction                    
      dedown = 0.                                                               
c IT-40 limits the homeowner deduction to $2,500. From 2021
c the limit is $1,250 on a separate return.
      if(law.ge.2021) then
         dedown = min(paid,2500.d0/sep)
      else if(law.ge.1999) then
         dedown = min(paid,2500.d0)
      endif
                                         
c 1997-98 earned income tax deduction (IC 6-3-2.5): income under
c $12,000, a child under 19 and more than 80% of income earned from
c wages or a business. Worksheet for Schedule 1, line 18 or 17:
c https://forms.in.gov/Download.aspx?id=2958 (1997)
c https://forms.in.gov/Download.aspx?id=2959 (1998)
c It starts from IT-40 line 5, before Indiana's deductions for
c unemployment pay, state refunds and Social Security. Exactly 80%
c isn't enough; 1d-9 is for the roundoff of the sums.
      dedei = 0.
      nchild=ndep18(d)
      if(d(255).eq.0.d0) nchild=int(d(8))
      aline5=max(0d0,cleanfagi(d,c))
      if((law.eq.1997.or.law.eq.1998).and.nchild.gt.0.and.
     &    aline5.lt.12000d0.and..8d0*aline5+1d-9.lt.
     &    d(11)+d(17)+d(211)+d(212)+d(214)+d(215))
     &           dedei = 12000d0 - aline5
c Deductions                                                                    
      deduc = dedr + dedei+dedown                  
c Exemptions                                                                    
      exemp=0.                                                                  
c Indiana counts the dependent filer. Federal exemptions in
c c(68) already include that filer through 1986.
c https://www.irs.gov/pub/irs-prior/i1040--1979.pdf#page=7
c https://forms.in.gov/download.aspx?id=2407 (IT-40P, line 9)
c https://www.in.gov/dor/files/ib117.pdf#page=2
      filers=d(7)+d(105)
      countin=c(68)+xif(d(101).ge.1987d0,d(105))
      if(law.le.1979) then                                                      
        exemp=(filers+d(9))*1000d0+(d(8)+d(10))*500d0
      else if(law.ge.1980.and.law.le.1984) then                                 
        exemp=(countin+d(9))*500d0
        if(mst.eq.2) then                                                       
          xtra1=twn((agi/3)-500.d0,0.0d0,500.0d0)                               
          xtra2=twn(((agi*2)/3)-500.d0,0.0d0,500.0d0)                           
          xtra=xtra1+xtra2                                                      
        else if(mst.ne.2) then                                                  
          xtra=twn(agi-500.d0,0.0d0,500.0d0)                                    
        endif                                                                   
        exemp=exemp+xtra                                                        
      else if(law.eq.1985.or.law.eq.1986) then                                  
        exemp=countin*1000d0
      else if(law.ge.1987) then                                                 
        exemp=(countin+d(9)+d(10))*1000d0
c Beginning in 1997 , an additional exemption of $500 is allowed for            
c For 1999,an additional exemption of $500 for elder with fedagi < $40k         
        if(law.ge.1999) exemp = exemp+                                          
     &      xif(c(2).lt.40000.,500.0d0)*d(9)                            
      endif               
c 1997-1998 additional exemption for Dependent child $500 and $1500 in 1999
      nchild=ndep18(d)
      if(d(255).eq.0.d0) nchild=int(d(8))
c IT-40 Schedule 3: a claimed filer keeps only personal exemptions.
      if(law.ge.2005.and.d(101).ge.2005d0.and.d(105).gt.0d0)
     &   nchild=0
      if(law.eq.1997.or.law.eq.1998) then                                       
         exemp = exemp + 500.*nchild
      elseif(law.ge.1999) then
         exemp = exemp + 1500.*nchild
      endif                         
c Calculation of Tax                                                            
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
      statax=taxinc*rate(law)                                                   
      if(law.eq.1979)statax=statax*.85                                          
      taxbc=statax
c Credits                                                                       
c Credit before 1981                                                            
c IT-40P uses property tax paid or the rent equivalent.
      ptax=paid+.2*d(160)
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
      if(in(law,1999,2002)) then
c IN-EIC sections A-D. Use total income before adjustments
c and earnings before the federal credit's eligibility tests.
         total=max(0d0,c(65)+(cleanfagi(d,c)-c(2)))
         earned=c(255)
         if(d(101).lt.1987d0) then
c Older federal years omit capital gains from c(65).
            total=max(0d0,c(2)+c(17))
            earned=c(37)
         endif
         call dolsum(d,c,law,etol,atol)
         call stateeicdata(d,law,q)
         if(q(225).gt.0d0.and.earned.gt.0d0.and.total.lt.12000d0
     &      .and.earned-.8d0*total.ge.-(etol+.8d0*atol))
     &      earncr=.034d0*(12000d0-total)
      else if(law.ge.2003.and.law.le.2008) then           
         earncr =  .06*c(59)                                                 
      else if(law.ge.2009.and.law.le.2010) then                              
         earncr =  .09*c(59)                                               
      elseif(in(law,2011,2022)) then
c Schedule IN-EIC uses federal qualifying children. Indiana's
c separate table stops at two (IC 6-3.1-21-6).
         call stateeicdata(d,law,q)
         ieic=min(2,int(q(225)))
         elig=1d0
         fedeic=ineic(d,c,law)
         if(fedeic.le.0d0) elig=0d0
         if(ieic.eq.0.and.d(205)+d(206).gt.0d0.and.
     &      .not.in(int(d(205)+1d0/365d0+1d-5),25,64).and.
     &      (mst.ne.2.or.
     &       .not.in(int(d(206)+1d0/365d0+1d-5),25,64))) elig=0d0
         crm = crmax(law,ieic)
         ym = ymax(law,ieic)
         rtbs = rtbase(law,ieic)
         rtlw = rtless(law,ieic)
         call eicagin(d,c,law,earny,modagi)
c 2021 IT-40 checklist and 2022 Publication EIC, pp. 4, 12-17.
c https://forms.in.gov/Download.aspx?id=15432
c Worksheet 1 counts only passive Schedule E activities. Earnings
c and modified AGI must each be below the limit before rounding.
         if(law.ge.2021) then
            call eicinvest(d,c,disqy,tol)
            fdiv=0d0
            if(law.eq.2021) then
               if(disqy-3650d0.gt.tol) elig=0d0
               fdiv=agimill(int(d(101)))
            else
               if(dnint(100d0*disqy).gt.380000d0) elig=0d0
            endif
            call dolsum(d,c,law,etol,atol)
            if(cutoff(ieic,law)-earny.le.etol.or.
     &         cutoff(ieic,law)-(modagi-fdiv).le.atol) elig=0d0
         endif
         eicpo=rtlw*max(0d0,max(modagi,earny)-ym)
         earncr=elig*max(0d0,min(rtbs*earny,crm-eicpo))
         if(law.eq.2021) earncr=.09d0*earncr
c 2022 Worksheets A and B subtract 10% of federal AMT and
c limit the result to 10% of the federal credit.
         if(law.eq.2022) earncr=.10d0*min(fedeic,
     &                                max(0d0,earncr-c(70)))
      endif
      credit = pcred + ecred + earncr
c  negative tax is refunded; 2/13/91 new accounting for refundable credit
      statax = statax - credit 
c IT-40 line 14 assumes timely 2011 and 2012 resident returns.
c Step 3 requires positive modified liability. Compare cents
c so the .001 dividend alone cannot trigger a refund.
c https://forms.in.gov/download.aspx?id=10879#page=10
      if(law.eq.2012.and.dnint(statax*100d0).gt.0d0) then
         credit = credit + 111d0*filers
         statax = statax - 111d0*filers
      endif                                   
c  negative tax is refunded; 2/13/91 new accounting for refundable crdt         
      if(law.ge.1980.and.law.le.1994)                                           
     & statax = statax-min(d(38),max(statax,0.0d0))                          
c The Solar and Wind Energy Carry-Over Credit has been repealed since 1995.     
c Therefore, no additional carryover credits are allowed.
c Both refunds ($125 and $200) follow the timely 2020 return.
c The dependent restriction applies only to the nonfiler route.
c https://www.in.gov/dor/files/ib110.pdf#page=2
      rebate=rebatef(325d0*filers,law,2020,2022)
      statax=statax-rebate
      return                                                                    
      end                                                                       
      double precision function ineic(d,c,law)
c Schedule IN-EIC. Test a claimed filer against Indiana's year
c of IRC 32(c)(1)(B) and 152(d), including on marginal passes.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),q(255),work(255)
      logical claimedqc
      ineic=c(59)
      iyr=int(d(101))
      if(d(105).le.0d0.or.iyr.eq.law) return
      if(claimedqc(d,c,1d0,law)) then
         ineic=0d0
         return
      endif
      if(ineic.gt.0d0.or.iyr.lt.1991.or.d(225).eq.0d0) return
      if(.not.claimedqc(d,c,1d0,iyr)) return
c Check that only the federal claim test denied the credit.
c Use copies so eicwork leaves federal rates and income intact.
      q=d
      q(105)=0d0
      work=c
      n=int(q(225))
      call eicwork(q,work,iyr,c(255),test,rate,n,n,.false.,
     &             .true.,1d0,.true.,.true.)
      if(test.le.0d0) return
      call stateeicdata(d,law,q)
      n=int(q(225))
      if(n.eq.0) return
      q(105)=0d0
      call eicwork(q,work,law,c(255),ineic,rate,n,n,.false.,
     &             .true.,1d0,.true.,.true.)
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
      double precision ineic
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      double precision modagi                                                   
      common/data51/d51
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)
      dimension eld2(2,4)                     
      dimension rta(2023:last)
      data rta/3.15,3.05,3.00/
      data eld2/ 1000.0d0,100.0d0,3000.0d0, 50.0d0,10000.0d0,
     & 40.0d0,1.e20,0.0d0/
       
      rt = rta(law)/100d0                                                            
      mst = int(d(2))
c The standard trial saves property tax separately from d(51).
      paid=d51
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

c IC 6-3-2-6(b)(2). 2024 IT-40 Schedule 2, line 1 (booklet
c p. 16) limits separate filers to $1,500 of rent paid.
c https://forms.in.gov/Download.aspx?id=16353
      dedr = min(d(160),3000.d0/sep)

c Homeowner's Residential Property Tax Deduction                    
c IT-40 Schedule 2 line 2 caps tax paid at $1,250 if separate.
      dedown = min(paid,2500.d0/sep)
                                         
c Deductions                                                                    
      deduc = dedr+dedown
                  
c Exemptions                                                                    
      countin=c(68)+xif(d(101).ge.1987d0,d(105))
      exemp=(countin+d(9)+d(10))*1000d0
      exemp = exemp+xif(c(2).lt.40000.,500.0d0)*d(9)                            

c 1997-1998 additional exemption for Dependent child $500 and $1500 in 1999
      nchild=ndep18(d)
      if(d(255).eq.0.d0) nchild=int(d(8))
c IT-40 Schedule 3 excludes dependents of a claimed filer.
      if(d(101).ge.2005d0.and.d(105).gt.0d0) nchild=0
      exemp = exemp + 1500.*nchild
c IT-40 Schedule IN-DEP, box F, from 2023: 3,000 instead of 1,500 in
c the first year of a child. An age between 0 and 1 is that year.
      if(d(255).ne.0d0.and.nchild.gt.0) exemp=exemp+1500d0*
     &   count(d(243:252).gt.0d0.and.d(243:252).lt.1d0)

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

c HEA 1001 sec. 100. Schedule IN-EIC A-1 and A-3 use the
c federal credit directly from 2023 (no state worksheets).
      earncr=.10d0*ineic(d,c,law)
      credit=ecred+earncr
      statax = statax - credit

c The automatic taxpayer refunds ended in 2022 (see intax77).
      rebate=0d0
      return                                                                    
      end                                                                       
      subroutine eicagin(d,c,law,earny,modagi)
c Publication EIC, Worksheet 3: modified AGI for Indiana's credit,
c 2011-22. Capital losses count in full (line 3) and business losses
c at 75% (line 12). Schedule C stands alone (line 5). Rental real
c estate, partnerships and S corporations combine first (lines
c 7-10), so otherprop and scorp, both in c(8), offset each other.
c TAXSIM has no input for the trust, royalty and personal property
c losses that count in full (lines 13-16).
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      double precision modagi
      semp = d(17)+d(211)+d(214)+d(212)+d(215)
      bloss=max(0d0,-semp)+max(0d0,-c(8))
      caploss=max(0d0,-c(6))
      if(law.eq.2022) then
c Step 6 and Worksheet B use wages and net SE earnings, excluding
c nonprop in c(37). Start Worksheet 3 without the dividend marker.
         earny=max(0d0,d(11)+semp-.5d0*c(175))
         fagi=cleanfagi(d,c)
      else
         earny=c(255)
         if(d(101).lt.1987d0) earny=c(37)
         fagi=c(2)
      endif
      modagi=max(0d0,fagi+caploss+.75d0*bloss)
      end
