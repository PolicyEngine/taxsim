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
      dimension d(255),c(255),v(255)
      common /psubr/ dummy(13),extnd(0:100)
      logical waiver
c IRS earned income amounts for 0, 1 and 2+ children, by year.
c See doc/federal-eitc.md for the annual revenue procedures.
      integer caps(0:2,2000:2025)
      data caps/
     & 4610, 6920, 9720, 4760, 7140,10020, 4910, 7370,10350,
     & 4990, 7490,10510, 5100, 7660,10750, 5220, 7830,11000,
     & 5380, 8080,11340, 5590, 8390,11790, 5720, 8580,12060,
     & 5970, 8950,12570, 5980, 8970,12590, 6070, 9100,12780,
     & 6210, 9320,13090, 6370, 9560,13430, 6480, 9720,13650,
     & 6580, 9880,13870, 6610, 9920,13930, 6670,10000,14040,
     & 6780,10180,14290, 6920,10370,14570, 7030,10540,14800,
     & 9820,10640,14950, 7320,10980,15410, 7840,11750,16510,
     & 8260,12390,17400, 8490,12730,17880/

c d(3) retains separate status even for legacy input 66.
      ileic=0d0
      if(d(3).eq.2d0) return
      if(law.ge.2021.and.d(105).ne.0d0) return
c Paragraphs (b-5) and (b-10) waive the federal age limits.
      waiver=law.ge.2023.and.d(225).eq.0d0.and.
     &       max(d(205),d(206)).ge.18d0
      iy=int(d(101))
      if(extnd(88).ne.1d0.or.iy.lt.2000.or.iy.gt.2025) then
         ileic=merge(c(188),c(59),waiver)
         return
      endif

c Option 79 shifts only the state share and waiver. Look up the
c federal table in original dollars, then undo the scaling.
      flate=1d0
      iyr=iy+int(extnd(79))
      if(iyr.gt.2025) then
         if(int(extnd(21)).gt.1) iyr=int(extnd(21))
         flate=xndxa(iyr)/xndxa(2025)
      endif
c Mirror the federal exclusions even where the continuous
c phaseout reaches zero before the last published band.
      v=d
      i49=int(extnd(49))
      if(i49.gt.0.and.i49.le.255) v(i49)=0d0
      n=min(3,int(v(225)))
      if(iy.lt.2009) n=min(n,2)
      m=max(1,int(v(7)))
      if(v(202).lt.0d0.or.v(197).lt.0d0) return
      if(v(105).gt.0d0.and.(n.eq.0.or.v(205).lt.19d0)) return
      if(dnint(c(179)*flate*100d0).gt.dy(iy)*100d0) return
      call eicage(iy,v,eicf)
      if(eicf.eq.0d0.and..not.waiver) return

c Pub. 596, Worksheet A/B. Use post-option-49 earnings excluding
c nonprop. Through 2001 the second lookup uses modified AGI.
      call dolsum(d,c,iy,etol,atol)
      earn=(c(255)+etol)*flate
      agi=(cleanfagi(d,c)+atol)*flate
      if(iy.le.2001) then
         v(17)=v(17)*flate
         agi=agi+(eicmagi(v,iy)-c(2)*flate)
      endif
      high=max(earn,agi)
      cutoff=amax(iy,n,m)
      if(earn.lt.1d0.or.high.ge.cutoff) return

c IRC 32(f). Bands crossing the plateau pay the peak. Use the
c unrounded peak for phaseout through 2023, then the rounded
c maximum. Shorten the last band at the strict income cutoff.
      cap=caps(min(n,2),iy)
      rate=rtbase(iy,n)
      peak=rate*cap
      if(iy.ge.2024) peak=crmax(iy,n,m)
      band=50d0*aint(earn/50d0)
      base=peak
      if(band+50d0.le.cap) base=rate*(band+25d0)
      band=50d0*aint(high/50d0)
      start=ymaxf(iy,n,m)
      if(band.ge.start) then
         eicmid=(band+min(band+50d0,cutoff))/2d0
         base=min(base,peak-rtless(iy,n)*(eicmid-start))
      endif
c The 2000-02 tables have a $1 minimum in short final bands.
      if(iy.le.2002) base=max(1d0,base)
      ileic=dnint(max(0d0,base))/flate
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
c IL-1040 line 10a. Since 1992 a dependent loses only the
c basic amount above that year's threshold. Compare cents to
c ignore the .001 dividend included in Illinois base income.
c https://www.ilga.gov/legislation/ilcs/fulltext?DocName=003500050K204
      exemp=c(68)*xmp(law)
      if(d(105).gt.0.d0) then                                                
         exemp=0d0
         if(law.lt.1992.or.dnint(100d0*agi).le.100d0*xmp(law))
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
c IITA 208 credits 5% of tax paid on the principal residence.
      if(law.ge.1991.and.eligible) pcred=min(statax,.05d0*d51)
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
c IL-1040 lines 10a-c and Schedule ICR, as in iltax77.
      exemp=xmp(law)*c(68)
      if(d(105).gt.0.d0) then                                                
         exemp=0d0
         if(dnint(100d0*agi).le.100d0*xmp(law)) exemp=xmp(law)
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
          pcred=min(statax,.05d0*d51)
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
        rebate = rebate + min(300.d0,.05d0*d51)
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-earncr-ctc-rebate
      return                                                                    
      end                                                                       
