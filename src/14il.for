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

      subroutine iltax77(d,c,statax,law)         
c rate,xmp,ctc for 2024 from 
c https://support.taxslayer.com/hc/en-us/articles/360029397931-What-s-new-in-2024-for-Illinois                        
c guessed eirt
      implicit double precision (A-H,O-Z)        
      parameter(last=2025,las=1)                               
      common/data51/d51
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
      agi=c(2)+divexc(d,c,law)+c(7)                           
c Illinois does not tax retirement plans                                        
      penson=d(20)+d(72)                                                  
c     if(law.ge.1982)agi=agi-penson                                             
      agi=agi-penson                                                            
      if(law.ge.1986)agi=agi-d(22)                                           
c Social Security benefits are not taxable in Illinois                          
      agi = agi - c(79)                                                    
c Exemptions                                                                    
      if(law.le.1989) then                                                      
        exemp=c(68)*xmp(law)                                               
      else if(law.ge.1990) then                                                 
        exemp = xmp(law)*c(68)+1000.*(d(9)+d(10))                    
      endif                                
      if(d(105).gt.0.d0) then                                                
c If d105>0 and your Illinois agi=<$2175, your exemption allowance is $2175.    
c If income is greater than $2175, your exemption allowance is 0.               
         if(agi.le.xmp(law)) then                                               
            exemp = xmp(law)                                                    
         else                                                                   
            exemp = 0.d0                                                        
         endif                                                                  
      endif 
      if(law.ge.2017.and.c(2).gt.250000.d0*d(7)) exemp=0.d0
      ptax=0.                                                                   
      if(law.ge.1983.and.law.le.1990) then                                      
c Former IITA 203(a)(2)(L) subtracts principal residence tax.
         ptax=d51
c note: for tax years 1989 and 1990 you can take twice the property tax         
c subtraction to which you would normally be entitled.                          
         if(law.ge.1989) ptax=ptax*2                                            
      endif                                                                     
      taxinc=max(0.0d0,agi-exemp-ptax)                                          
      statax=taxinc*rate(law)
      taxbc=statax                                                   
c Since 1991 Tax credit for Illinois property tax paid                          
      pcred=0.                                                                  
      if(law.ge.1991) then                                                      
c IITA 208 credits 5% of tax paid on the principal residence.
         pcred=min(statax,.05d0*d51)
c  2017+ c(2) should be le $250000.*d(7)                                
         if(law.ge.2017.and.c(2).gt.250000.*d(7)) pcred = 0.            
      endif                                                                     
      statax=statax-pcred                                                       
      gcred=d(34)                                                            
      statax=max(0.0d0,statax-gcred)                                           
c Since 2000 Education Expense Credit - non-refundable                          
      edcred = 0.                                                               
      if(law.ge.2000) then                                                      
        edcred = .25*max(0.0d0,d(143)+d(144) - 250.)                      
        if(law.le.2016) edcred = min(500.0d0,edcred)                            
        if(law.ge.2017.and.c(2).le.250000.*d(7)) then                   
          edcred = min(750.0d0,edcred)                                          
        endif                                                                   
      endif                                                                     
      statax = max(0.0d0,statax-edcred)               
c grant for elderly property taxes allowed?                                   
c Taxpayers who claimed EITC in federal return may claim 5% since 2000          
      earncr = 0                                                                
      if(law.ge.2000.and.law.le.2002) then                                           
c IL-1040 EIC worksheet limits the credit to remaining tax
c after the property and education credits.
         earncr = min(eirt(law)*c(59),statax)
      elseif(law.ge.2003) then 
         earncr = eirt(law)*c(59)                             
         if(law.eq.2021) then 
            call eiccr(d,law,agi,c(37),earncr,rtbs)
         endif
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
      if(law.ge.2021.and.c(2).lt.d(7)*200000.d0) then
        rebate = 50.d0*d(7)+min(300.d0,d(8)*100.d0)
      endif
      if(law.ge.2021.and.c(2).lt.d(7)*250000.d0) then 
        rebate = rebate + min(300.d0,pcred)
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      return                                                                    
      end                                                                       
      subroutine iltax21(d,c,statax,law)         
c rate,xmp,ctc for 2024 from 
c https://support.taxslayer.com/hc/en-us/articles/360029397931-What-s-new-in-2024-for-Illinois                        
c guessed eirt
      implicit double precision (A-H,O-Z)        
      parameter(last=2025,las=1)                               
      common/data51/d51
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
      agi=c(2)+divexc(d,c,law)+c(7)                           

c Illinois does not tax retirement plans                                        
      pension=d(20)+d(72)                                                  
      agi=agi-pension-d(22)-c(79)                                           

c Exemptions                                                                    
      exemp = xmp(law)*c(68)+1000.*(d(9)+d(10))                    
      if(d(105).gt.0.d0) then                                                
c If d105>0 and your Illinois agi=<$2175, your exemption allowance is $2175.    
c If income is greater than $2175, your exemption allowance is 0.               
         if(agi.le.xmp(law)) then                                               
            exemp = xmp(law)                                                    
         else                                                                   
            exemp = 0.d0                                                        
         endif                                                                  
      endif 
      if(c(2).gt.250000.d0*d(7)) exemp=0.d0

      taxinc=max(0.0d0,agi-exemp)                                          

      statax=taxinc*rt
      taxbc=statax              
                                     
c Since 1991 Tax credit for Illinois property tax paid                          
      if(c(2).le.250000*d(7)) then 
c Schedule ICR, Section A credits 5% of residential tax paid.
          pcred=min(statax,.05d0*d51)
      else
          pcred=0
      endif                                         

      statax=statax-pcred                                                       
      gcred=d(34)                                                            
      statax=max(0.0d0,statax-gcred)                                           

c Since 2000 Education Expense Credit - non-refundable                          
      
      if(c(2).le.250000.*d(7)) then                   
         edcred = .25*max(0.0d0,d(143)+d(144) - 250.)                      
         edcred = min(750.0d0,edcred)                                         
      else
         edcred=0
      endif                                                                   
  
      statax = max(0.0d0,statax-edcred)               

c EIC
      if(d(105).eq.0) then 
c 35 ILCS 5/212(b-5) covers ages 18-24 and (b-10) covers 65+.
         earncr=eirt(law)*c(59)
         if(law.ge.2023.and.d(225).eq.0.and.
     &      max(d(205),d(206)).ge.18) then
            earncr=eirt(law)*c(188)
         endif
      endif      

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
      agitol=childtol(d,c,law,.false.,0d0)
      fagi=cleanfagi(d,c)
      if(law.ge.2021.and.fagi-d(7)*200000.d0.lt.-agitol) then
        rebate = 50.d0*d(7)+min(300.d0,d(8)*100.d0)
      else
        rebate = 0.d0
      endif
      if(c(2).lt.d(7)*250000) then 
c IITA 208.5 includes credit above liability, up to $300.
        rebate = rebate + min(300.d0,.05d0*d51)
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-earncr-ctc-rebate
      return                                                                    
      end                                                                       
