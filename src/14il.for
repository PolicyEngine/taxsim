      subroutine iltax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2020) then 
         call iltax77(d,c,statax,law)
      else
         call iltax21(d,c,statax,law)
      endif
      return
      end

      double precision function ileic(d,c,law)
c 35 ILCS 5/212. Return the federal base for the Illinois share.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical waiver
c d(3) retains separate status even for legacy input 66.
      ileic=0d0
      if(d(3).eq.2d0) return
      if(law.ge.2021.and.d(105).ne.0d0) return
c Paragraphs (b-5) and (b-10) waive the federal age limits.
      waiver=law.ge.2023.and.d(225).eq.0d0.and.
     &       max(d(205),d(206)).ge.18d0
c The federal pass saves the table credit before the age test.
      ileic=merge(c(188),c(59),waiver)
      end

      subroutine iltax77(d,c,statax,law)         
c rate,xmp,ctc for 2024 from 
c https://support.taxslayer.com/hc/en-us/articles/360029397931-What-s-new-in-2024-for-Illinois                        
c guessed eirt
      implicit double precision (A-H,O-Z)        
      parameter(last=2025,las=1)                               
      logical eligible
      double precision ileic
      common/data51/d51
      double precision paid
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension rate(1977:last),xmp(1977:last),eirt(2000:last)                  
      data eirt/12*.05d0,0.075d0,4*.1d0,.14d0,5*.18d0,2*.2d0,
     4 las*.2d0/
      data rate/6*.0250d0,.030d0,.02750d0,4*.0250d0,.02750d0,                   
     & 21*.030d0,4*.050d0,2*.0375d0,.043549d0,7*.0495d0,las*.0495/                        
      data xmp/21*1000.0d0,1300.0d0,1650.0d0,12*2000.0d0,2050.d0,               
     & 2100.d0,2125.d0,2150.d0,2*2175.d0,2225.d0,2275.d0,2325.d0,               
     & 2375.d0,2425.d0,2425d0,2775d0,2850d0/                                                                 
      rt=rate(law)                                                              
c AGI                                                                           
c Illinois agi does not include federal div or cap gns exclusions               
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
      iexyr=int(d(101))
      if(int(extnd(49)).eq.14) iexyr=law
      agi=c(2)+divexc(d,c,iexyr)+c(7)
c Illinois does not tax retirement plans                                        
c Only subtract retirement income included in federal AGI.
      i49=int(extnd(49))
      penson=merge(0d0,d(20),i49.eq.20)
     &      +merge(0d0,d(72),i49.eq.72)
      paid=merge(0d0,d51,i49.eq.51)
c     if(law.ge.1982)agi=agi-penson                                             
      agi=agi-penson                                                            
      if(law.ge.1986)agi=agi-d(22)                                           
c Social Security benefits are not taxable in Illinois                          
      agi = agi - c(79)                                                    
c Exemptions                                                                    
c IL-1040 line 10a. Since 1992 a dependent loses only the
c basic amount above that year's threshold.
c https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K204
      exemp=c(68)*xmp(law)
      if(d(105).gt.0.d0) then                                                
c Illinois restores dividends even with 49=12. PUF has no marker.
         if(law.ge.1992.and..not.ispuf) agi=agi-.001d0/stflate(d)
         exemp=0d0
         if(law.lt.1992.or.wcent(agi,d).le.wcent(xmp(law),d))
     &      exemp=xmp(law)
      endif 
      if(law.ge.1990) exemp=exemp+1000d0*(d(9)+d(10))
c 35 ILCS 5/204(g) and Schedule ICR use federal AGI. Only
c spouses filing jointly have a $500,000 ceiling.
c https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K208
      eligible=.true.
      if(law.ge.2017) eligible=cleanfagi(d,c)-250000d0*
     &   max(1d0,d(7)).le.childtol(d,c,law,.false.,0d0)
      if(.not.eligible) exemp=0d0
      ptax=0.                                                                   
      if(law.ge.1983.and.law.le.1990) then                                      
c Former IITA 203(a)(2)(L) subtracts principal residence tax.
         ptax=paid
c note: for tax years 1989 and 1990 you can take twice the property tax         
c subtraction to which you would normally be entitled.                          
         if(law.ge.1989) ptax=ptax*2                                            
      endif                                                                     
      taxinc=max(0.0d0,agi-exemp-ptax)                                          
      statax=taxinc*rate(law)
      taxbc=statax                                                   
c Since 1991 Tax credit for Illinois property tax paid                          
      pcred=0.                                                                  
c IITA 208 credits 5% of tax paid on the principal residence.
      if(law.ge.1991.and.eligible) pcred=min(statax,.05d0*paid)
      statax=statax-pcred                                                       
      gcred=d(34)                                                            
      statax=max(0.0d0,statax-gcred)                                           
c Since 2000 Education Expense Credit - non-refundable                          
      edcred = 0.                                                               
      if(law.ge.2000.and.eligible) then
        edcred = .25*max(0.0d0,d(143)+d(144) - 250.)                      
        if(law.le.2016) edcred = min(500.0d0,edcred)                            
        if(law.ge.2017) edcred = min(750.0d0,edcred)
      endif                                                                     
      statax = max(0.0d0,statax-edcred)               
c grant for elderly property taxes allowed?                                   
c Taxpayers who claimed EITC in federal return may claim 5% since 2000          
      earncr = 0                                                                
      if(law.ge.2000) then
         earncr=eirt(law)*ileic(d,c,law)
c IL-1040 EIC worksheet limits the credit to remaining tax
c after the property and education credits.
         if(law.le.2002) earncr=min(earncr,statax)
      endif
      if(numlt(12,d).gt.0) then 
         if(law.eq.2024) then  
            ctc=.2d0*earncr
         elseif(law.ge.2025) then 
            ctc=.4d0*earncr
         else
            ctc=0d0
         endif
      endif
      statax=statax-earncr-ctc                                                  
      credit=pcred+gcred+earncr+edcred+ctc
      rebate=0
      return                                                                    
      end                                                                       
      subroutine iltax21(d,c,statax,law)         
c rate,xmp,ctc for 2024 from 
c https://support.taxslayer.com/hc/en-us/articles/360029397931-What-s-new-in-2024-for-Illinois                        
c guessed eirt
      implicit double precision (A-H,O-Z)        
      parameter(last=2025,las=1)                               
      logical eligible
      double precision ileic
      common/data51/d51
      double precision paid
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension xmp(2021:last),eirt(2021:last)                  
      data eirt/
     1 2*.18d0,2*.2d0,las*.2d0/
      data xmp/
     1 2375.d0,2425.d0,2425d0,2775d0,2850d0/                                                                 

      rt=.0495                                                              

c AGI                                                                           
c Illinois agi does not include federal div or cap gns exclusions               
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
      iexyr=int(d(101))
      if(int(extnd(49)).eq.14) iexyr=law
      agi=c(2)+divexc(d,c,iexyr)+c(7)

c Illinois does not tax retirement plans                                        
c Only subtract retirement income included in federal AGI.
      i49=int(extnd(49))
      pension=merge(0d0,d(20),i49.eq.20)
     &      +merge(0d0,d(72),i49.eq.72)
      paid=merge(0d0,d51,i49.eq.51)
      agi=agi-pension-d(22)-c(79)                                           

c Exemptions                                                                    
c IL-1040 lines 10a-c and Schedule ICR, as in iltax77.
      exemp=xmp(law)*c(68)
      if(d(105).gt.0.d0) then                                                
         if(.not.ispuf) agi=agi-.001d0/stflate(d)
         exemp=0d0
         if(wcent(agi,d).le.wcent(xmp(law),d)) exemp=xmp(law)
      endif 
      exemp=exemp+1000d0*(d(9)+d(10))
      agitol=childtol(d,c,law,.false.,0d0)
      fagi=cleanfagi(d,c)
      eligible=fagi-250000d0*max(1d0,d(7)).le.agitol
      if(.not.eligible) exemp=0d0

      taxinc=max(0.0d0,agi-exemp)                                          

      statax=taxinc*rt
      taxbc=statax              
                                     
c Since 1991 Tax credit for Illinois property tax paid                          
      if(eligible) then
c Schedule ICR, Section A credits 5% of residential tax paid.
          pcred=min(statax,.05d0*paid)
      else
          pcred=0
      endif                                         

      statax=statax-pcred                                                       
      gcred=d(34)                                                            
      statax=max(0.0d0,statax-gcred)                                           

c Since 2000 Education Expense Credit - non-refundable                          
      
      if(eligible) then
         edcred = .25*max(0.0d0,d(143)+d(144) - 250.)                      
         edcred = min(750.0d0,edcred)                                         
      else
         edcred=0
      endif                                                                   
  
      statax = max(0.0d0,statax-edcred)               

c EIC
      earncr=eirt(law)*ileic(d,c,law)

c Child Tax Credit
      if(numlt(12,d).gt.0) then 
         if(law.eq.2024) then  
            ctc=.2d0*earncr
         elseif(law.ge.2025) then 
            ctc=.4d0*earncr
         else
            ctc=0d0
         endif
      endif

      credit=pcred+gcred+earncr+edcred+ctc
c PA 102-0700 excludes dependents from the individual rebate
c (212.1) but uses the property credit ceiling for 208.5.
c https://www.ilga.gov/ftp/Public%20Acts/102/102-0700.htm
      if(d(105).eq.0d0.and.fagi-d(7)*200000d0.lt.-agitol) then
        rebate = 50.d0*d(7)+min(300.d0,d(8)*100.d0)
      else
        rebate = 0.d0
      endif
      if(eligible) then
c IITA 208.5 includes credit above liability, up to $300.
        rebate = rebate + min(300.d0,.05d0*paid)
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-earncr-ctc-rebate
      return                                                                    
      end                                                                       
