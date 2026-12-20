
      subroutine detax77(d,c,statax,law)                                  
c guessed at 2024 chlim,xmp
c energy efficiency rebate (d(38)) should probably be ignored.
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024,las=1)
      integer sep                                                               
      logical in,mfs,agilow,sepcmb
      common/mrhc/mrh
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
c      dimension tab98(6,2),tab99(2,7),tab00(2,7),tab10(2,7),tab12(2,7)         
c tapenade noticed the subscripts were backwards - doesn't affect statax!       
      dimension tab98(2,6),tab99(2,7),tab00(2,7),tab10(2,7),tab12(2,7)          
      dimension tab(2,17),tab77(17),tab79(17),tab80(17),tab14(3,7)              
      dimension tab24(2,7)
      dimension tab85(17),tab86(17),tab87(17),tab88(17),tab96(17)               
      dimension d(255),c(255),xmp(1977:last,3),ded(1977:1986),          
     & xcoef(1991:1997),aif92(1992:2012),chlim(1999:last),pns(1977:last)        
     &,aif13(2013:2017)                                                         
      namelist/de08/ pent,pens,retyt,retys,retded,retdedt,retdeds,
     & agit,agis,agi,tage,sage,taxinh,taxinw,stath,statw,gcredt,gcreds,
     & eicref,eicnon
      data pns/22*3000.0d0,5000.0d0,24*12500.0d0,las*12500.d0/                               
      data chlim/4*720.0d0,18*1050.0d0,3*4000.d0,las*4000.d0/                                 
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data aif92/                                                               
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.2120d0,             
     &  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.3950d0,             
     &  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.6680d0,             
     &2*1.6955d0, 1.7365d0/                                                     
      data xcoef/1.,1.05250d0,1.08450d0,1.1180d0,1.1470d0,1.17950d0,            
     & 1.2120d0/                                                                
c Rates change, brackets don't.  Later these rates will be substituted          
c  into the "tab" array(up to 1998).                                            
      data tab / 1000.0d0, 0.0d0,  2000.0d0, 0.0d0, 3000.0d0, 0.0d0,            
     &           4000.0d0, 0.0d0,  5000.0d0, 0.0d0, 6000.0d0, 0.0d0,            
     &           8000.0d0, 0.0d0, 10000.0d0, 0.0d0,15000.0d0, 0.0d0,            
     &          20000.0d0, 0.0d0, 25000.0d0, 0.0d0,30000.0d0, 0.0d0,            
     &          40000.0d0, 0.0d0, 50000.0d0, 0.0d0,75000.0d0, 0.0d0,            
     &         100000.0d0, 0.0d0,     1.e20, 0.0d0/                             
c 1977                                                                          
      data tab77/1.6d0,2.2d0,3.3d0, 4.4d0, 5.5d0, 6.6d0, 7.7d0,                 
     &         3*8.8d0,9.3d0,9.9d0,12.1d0,13.2d0,15.4d0,16.5d0, 19.8d0/         
c 1979                                                                          
      data tab79/1.5d0 , 2.1d0, 3.15d0, 4.3d0, 5.35d0, 6.4d0 ,                  
     &           7.45d0, 8.4d0, 8.5d0 , 8.6d0, 9.05d0, 9.65d0,                  
     &          11.55d0,12.8d0,14.45d0,15.5d0,16.65d0/                          
c 1980                                                                          
      data tab80/1.4d0, 2.0d0,3.0d0,4.2d0,5.2d0, 6.2d0, 7.2d0,                  
     &           8.0d0, 8.2d0,8.4d0,8.8d0,9.4d0,11.0d0,12.2d0,                  
     &        3*13.5d0/                                                         
c 1985                                                                          
      data tab85/1.3d0,1.8d0,2.6d0,3.8d0,4.7d0,5.6d0, 6.5d0,                    
     &           7.2d0,7.4d0,7.6d0,7.9d0,8.5d0,9.9d0,                           
     &        4*10.7d0/                                                         
c 1986                                                                          
      data tab86/1.2d0,1.6d0,2.4d0,3.5d0,4.3d0,5.1d0,  5.9d0,                   
     &           6.6d0,6.7d0,6.9d0,7.2d0,7.7d0,9.0d0,4*9.7d0/                   
c 1987                                                                          
      data tab87/1.0d0,1.4d0,2.2d0,3.2d0,3.9d0,4.6d0,  5.4d0,                   
     &           6.0d0,6.1d0,6.3d0,6.5d0,7.0d0,8.2d0,4*8.8d0/                   
c 1988                                                                          
      data tab88/2*0.0d0,3.1d0,2*3.2d0,3*5.0d0,2*6.0d0,                         
     &             6.6d0,7.0d0,  7.6d0,4*7.7d0/                                 
c 1996                                                                          
      data tab96/0.0d0,0.0d0 , 3.1d0,2*3.2d0,3*5.0d0,2*6.0d0,                   
     &           6.4d0,6.66d0, 7.1d0,4*7.1d0/                                   
c 1998                                                                          
      data tab98 /   3000.0d0, 3.10d0, 8000.0d0, 4.860d0,                       
     & 18000.0d0, 5.80d0, 23000.0d0, 6.20d0,28000.0d0, 6.440d0,                 
     & 1.e20, 6.90d0/                                                           
c 1999                                                                          
      data tab99 /   1000.0d0, 2.50d0,  3000.0d0, 2.60d0, 8000.0d0,             
     & 4.30d0, 18000.0d0, 5.20d0, 23000.0d0, 5.60d0, 58000.0d0,                 
     & 5.950d0,1.e20, 6.40d0/                                                   
c 2000-2009                                                                     
      data tab00 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,              
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,                  
     & 5.550d0,1.e20, 5.950d0/                                                  
c 2010-2011                                                                     
      data tab10 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,              
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,                  
     & 5.550d0,1.e20, 6.950d0/                                                  
c 2012-2013                                                                     
       data tab12 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,             
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,                  
     & 5.550d0,1.e20, 6.750d0/                                                  
c 2014-2023
c 30 Del.C. 1102(a)(14) rates; subtraction = rate x bracket bottom less
c tax below it: 5.55% x 25,000 - 1,001 = 386.50 (was 386)
       data tab14/
     &  2000d0,   0d0,   0.0d0,    5000d0, 2.20d0,   44d0, 
     & 10000d0, 3.9d0, 129.0d0,   20000d0, 4.80d0,  219d0, 
     & 25000d0, 5.2d0, 299.0d0,   60000d0, 5.55d0,386.5d0,
     &    1d20, 6.6d0,1016.5d0/
c 2024+
       data tab24/
     &  2000d0,  0d0,  5000d0,2.2d0, 10000d0,3.9d0,
     & 20000d0,4.8d0, 25000d0,5.2d0, 60000d0,5.55d0, 
     &    1d20,6.6d0/
      data xmp/
     &  8*600.0d0,800.0d0,2*1000.0d0,8*1250.0d0,27*0.0d0,las*0.d0,                
     &  11*1.0d0,35*0.0d0,las*0.d0,                                     
     &  10*0.0d0,2*.250d0,37*.50d0,las*.5d0/                            
      data ded/10*.20d0/                                                        
      taxinh=0.
      taxinw=0.
      statw=1d20
      stath=1d20 
      do 20 i=1,17                                                              
         if(law.eq.1977.or.law.eq.1978) tab(2,i)=tab77(i)                       
         if(law.eq.1979) tab(2,i)=tab79(i)                                      
         if(law.ge.1980.and.law.le.1984) tab(2,i)=tab80(i)                      
         if(law.eq.1985) tab(2,i)=tab85(i)                                      
         if(law.eq.1986) tab(2,i)=tab86(i)                                      
         if(law.eq.1987) tab(2,i)=tab87(i)                                      
         if(law.ge.1988.and.law.le.1995) tab(2,i)=tab88(i)                      
         if(law.eq.1996) tab(2,i)=tab96(i)                                      
20    continue                                                                  
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/sep              
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c   AGI                                                                         
c    can't add fed tax refund or subtract interest on US obligations            
c    adjustment for poor and elderly/can't calculate for disabled               

c Social Security Benefits and State Tax refund are not taxable                 
      agi=c(2)-c(79)-d(22)    

c unemployment compensation is not taxable in 2021                              
      if(law.eq.2021) agi = agi - d(82) 
      bexp=d(9)+d(10)                                                     
      pension=d(20)+d(72)
      penexc = 0.                                                               
      eri=0.d0

c guess at ages if not specified
      tage=d(205)
      sage=d(206)
      if(d(205).eq.0) then
         if(d(9).ge.1d0) tage=65d0
         if(d(9).eq.2d0) sage=65d0
      endif

c 60 or over pension exclusion (line 34 in 2006)

c retirement exclusion for those 60 and over  (line 39 in 2006)                            
      eldexc = 0.d0
      pension=d(20)+d(72)
      call penalloc(d,pension,60,pent,pens)
      cret=d(12)+d(14)+c(6)
c 30 Del.C. 1106(b)(3): eligible retirement income (interest,
c dividends, capital gains) counts only for a person age 60 or older;
c under 60 only pensions, up to $2,000. Joint: 1/2 each (f.1.B).
      crett=cret
      crets=0d0
      if(d(7).gt.1) then
          crett=cret/2
          crets=cret/2
      endif
      if(tage.ge.60d0) pent=pent+crett
      if(mst.eq.2.and.sage.ge.60d0) pens=pens+crets
      agilow=agi.lt.10000*d(7)
      if(tage.ge.60d0) then 
         retdedt=min(pent,12500.d0)
         if(c(205).lt.2500.and.agilow)retdedt=retdedt+2000
      else
         retdedt=min(pent,2000d0)
      endif
      if(mst.eq.2) then 
         if(sage.ge.60d0) then 
            retdeds=min(pens,12500.d0)
            if(c(206).lt.2500.and.agilow) then
               retdedt=retdeds+min(pens,2000d0)
            endif
         else
            retdeds=min(pens,2000d0)
         endif
      else
         retdeds=0
      endif
      retded=retdedt+retdeds
c Married Filing Combined Return
      if(mst.eq.2) then
c PIT-RES line 6 subtracts each spouse's exclusion in that spouse's
c column before line 12 Delaware AGI (filing status 4), so split the
c AGI net of the exclusion; splitagi then takes retdedt/retdeds from
c the right spouse.
         call splitagi(agi-retded,retdedt,retdeds,d,c,agit,agis)
         cinc=agi-(agit+agis)
      else
         agit=0
         agis=0
      endif
      agi=max(0d0,agi-retded)

c     DEDUCTIONS                                                                
c     when 1987 data is in use; after 1988 separate filers are allowed          
c     different passive real estate losses than fed 
      stdmfc=0d0                            
c Each spouse's standard deduction for the combined separate
c calculation is set only from 2000
      stdedh=0d0
      stdedw=0d0
      if(law.le.1987) then                                                      
c Former 30 Del. C. 1108 and 1107(b) give single filers both
c deduction limits even if someone else claims them. Section
c 1110 ties personal exemptions to the federal count in c(68).
c https://www.legis.delaware.gov/SessionLaws/Chapter?id=28246
c https://www.legis.delaware.gov/SessionLaws/Chapter?id=27138
        filers=max(1d0,d(7))
        stded=min(filers*1000.d0/sep,.1*max(0.0d0,agi))
        stdmfc=stded/2
      else if(law.ge.1988.and.law.le.1998) then                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then                   
          stded=1300.d0                                                         
        else                                                                    
          stded=1600.d0/sep                                                     
          stdmfc=stded/2
        endif                                                                   
      else if(law.eq.1999) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then                   
          stded=3250.d0
        else                                                                    
          stded=4000.d0/sep                                                     
          stdmfc=stded/2                                                       
        endif                                                                   
      else if(law.ge.2000) then 
        stded=3250d0*d(7)
        stdedh=3250d0
        stdedw=3250d0                                                         
c 30 Del. C. 1108(a)(3) gives a dependent the single deduction.
c Keep the historical calculation before the years reviewed.
        if(law.ge.2018.and.d(105).gt.0d0) stded=stdedh
      endif         

c additional standard deduction for old people or blind                         
      stdaddh = 0.d0
      stdaddw = 0.d0
      stdadd  =0d0
      stdx=0d0
      if(law.ge.1987.and.law.le.1998) then                                      
         stdx=1000.                                               
      elseif (law.ge.1999) then                                                 
         stdx=2500.                                               
      endif           
      if(mst.eq.2) then
         if(d(205).le.0) then 
            if(int(d(9)).eq.1) stdaddh = stdx
            if(int(d(9)).eq.2) stdaddw = stdx
         else
            if(d(205).ge.65) stdaddh=stdx
            if(d(206).ge.65) stdaddw=stdx
         endif
         stdadd=stdaddh+stdaddw
      else
         if(d(9).ge.1) stdadd=stdx
      endif  
      stdedh=min(agit,stdedh+stdaddh)
      deduch=stdedh
      stdedw=min(agis,stdedw+stdaddw)
      deducw=stdedw
c Itemized deductions                                                           
      if(law.le.2017) then                                                      
        xitded = max(0.0d0,c(30)-d(50))                                 
      else if(law.eq.2018) then                                                 
        sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                    
        xitded = c(30) - min(d(50),sttax - (d(51)+d(54)))         
      else if(law.ge.2019) then                                                 
         sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                   
         allowed = min(10000.d0/sep,d(51)+d(50)+d(54))                   
c PIT-RSA line 5f caps SALT at $10,000 ($5,000 if married filing separately).
         xitded = c(230)+min(10000d0/sep,d(51)+d(52)+d(54)+d(55))
     & +d(56)+d(57)+d(53)+d(58)+d(59)+d(60)+max(0d0,d(61)-.1d0*c(2))   
         if(mrh.eq.1)xitded=min(10000.d0/sep,d(51))+d(54)+d(56)
      endif                                                                     
      if(law.ge.1981) xitded = xitded+d(34)                                  
      if(law.le.1986) then                                                      
          ylimi = ded(law)                                                      
          char = d(58)+d(59)+d(60)                                     
          xitded = xitded-max(char-ylimi*max(0.0d0,agi),0.0d0)                  
      endif                                                                     
      if(law.eq.1987) xitded = xitded * 1.12                                    
      if(law.ge.1991.and.law.le.2017) then                                      
          if(agi.gt.phas92) then                                                
            reduce = min(.8*xitded,.03*(agi-phas92))                            
            if(law.eq.2006.or.law.eq.2007) reduce = 2*reduce/3                  
            if(law.eq.2008.or.law.eq.2009) reduce = reduce/3                    
            if(law.ge.2010.and.law.le.2012) reduce = 0                          
            xitded = xitded-reduce                                              
          endif                                                                 
      endif     
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc = max(stded+stdadd,xitded)             
c A taxpayer can elect to use the standard deduction even he uses               
c itemized deductions in the Federal law.                                       
c EXEMPTIONS                                                                    
      num=int(c(68))                                                       
      if(law.eq.1989)num=num+int(d(9))                                       
      exemp = 0.                                                                
      if(law.le.1987) then                                                      
       exemp=(num*xmp(law,1))+twn(c(1),0.0d0,300.d0*filers)
c since 1996 only personal exemption credit exists, no exemptions               
      else if(law.ge.1988.and.law.le.1995) then                                 
        exemp=(num*xmp(law,1))                                                  
      endif           

      taxinc = max(0.0d0,agi-deduc-exemp) 
      if(mst.eq.2.and.agi.gt.0) then
         if(xitded.gt.stded) then
            if(mst.eq.2) then
               if(agi.gt.0.d0) then
                  deduch = xitded*agit/agi
                  deducw = xitded*agis/agi
               endif
            else
               deduc = xitded
            endif
         else
            deduch=stdedh
            deducw=stdedw
         endif
         taxinh=max(0.d0,agit-deduch-.5d0*exemp)
         taxinw=max(0.d0,agis-deducw-.5d0*exemp)
      endif
      stath=1d20
      statw=1d20
      if(law.le.1996) then                                                      
          call look(tab,taxinc,17,n,statax,1.0d00,0.0d0,rt,d)                
          if(mst.eq.2.and.agi.gt.0) then                                        
            call look(tab,taxinh,17,n,stath,1.0d00,0.0d0,rt,d)               
            call look(tab,taxinw,17,n,statw,1.0d00,0.0d0,rt,d)               
          endif                                                                 
      else if(law.eq.1997.or.law.eq.1998) then                                  
          call look(tab98,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
          if(mst.eq.2.and.agi.gt.0) then                                        
            call look(tab98,taxinh,6,n,stath,1.0d0,0.0d0,rt,d)               
            call look(tab98,taxinw,6,n,statw,1.0d0,0.0d0,rt,d)               
          endif                                                                 
      else if(law.eq.1999) then                                                 
           call look(tab99,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)               
           if(mst.eq.2.and.agi.gt.0) then                                       
             call look(tab99,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)              
             call look(tab99,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)              
           endif                                                                
      else if(law.ge.2000.and.law.le.2009) then                                 
          call look(tab00,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                
c	  write(0,*) 'taxinc statax',taxinc,statax                                    
          if(mst.eq.2.and.agi.gt.0) then                                        
            call look(tab00,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)               
            call look(tab00,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)               
          endif                                                                 
      else if(law.ge.2010.and.law.le.2011) then                                 
          call look(tab10,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                
          if(mst.eq.2.and.agi.gt.0) then                                        
            call look(tab10,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)               
            call look(tab10,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)               
          endif                                                                 
      else if(law.ge.2012.and.law.le.2013) then                                 
          call look(tab12,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                
          if(mst.eq.2.and.agi.gt.0) then                                        
            call look(tab12,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)               
            call look(tab12,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)               
          endif                                                                 
      else if(in(law,2014,2023)) then 
          call tminus(tab14,7,taxinc,statax,rt)
          if(mst.eq.2.and.agi.gt.0) then                                        
             call tminus(tab14,7,taxinh,stath,rt)                                                
             call tminus(tab14,7,taxinw,statw,rt) 
          endif      
      elseif(law.ge.2024) then 
          call look(tab24,taxinc,7,n,statax,1d0,0d0,rt,d)
          if(mst.eq.2.and.agi.gt.0) then
            call look(tab24,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)
            call look(tab24,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)
          endif                                                 
      endif  
c combined separate (status 4) is chosen below, after the personal
c and child care credits, which status 4 limits
      taxbc=statax
      sepbc=stath+statw
      sepcmb=.false.
c allocate person exemption credit
      if(law.le.1995) then
         pcrd=0d0 
      elseif(in(law,1996,1999)) then
         pcrd=100d0
      elseif(law.ge.2000) then
         pcrd=110d0
      endif

      gcred=pcrd*(d(7)+d(8))
      gcredt=pcrd
      gcreds=pcrd
      if(d(205).ge.60.or.d(9).ge.1) then 
         gcred=gcred+pcrd
         gcredt=gcredt+pcrd
      endif
      if(d(206).ge.60.or.d(9).ge.2) then
         gcred=gcred+pcrd 
         gcreds=gcreds+pcrd
      endif
      if(sepbc.lt.1d19) then 
         depmaxst=int((stath-gcredt)/110)
         depmaxss=int((statw-gcreds)/110)
         depst=min(d(8),depmaxst)
         depss=d(8)-depst
         gcredt=gcredt+depst*110
         gcreds=gcreds+depss*110
         stath=max(0d0,stath-gcredt)
         statw=max(0d0,statw-gcreds)
      endif
      statax=max(0d0,statax-gcred)

      pecred=taxbc-statax
      statax=max(0.0d0,statax)

c Child Care Credit since 1987                                                  
         chcr=c(53)*xmp(law,3)                                                
         if(law.ge.1999) chcr = min(chcr,chlim(law))                               
         statax=max(0d0,statax-chcr)

c Line 30: on a combined separate return the child care credit is
c applied only against the tax of the spouse with the lower taxable
c income. Choose joint or combined separate by the tax after the
c personal and child care credits.
      if(sepbc.lt.1d19) then 
         chcrs=min(chcr,stath,statw)
         stats=stath+statw-chcrs
         if(stats.lt.statax) then 
            sepcmb=.true.
            taxbc=sepbc
            statax=stats
            chcr=chcrs
         endif
      endif

c since 2006, EITC - non-refundable                                             
      earncr = 0.                                                               
      if(law.ge.2006.and.law.le.2020) then                                      
         earncr = .2*c(59)                                                 
         statax=max(0.0d0,statax-earncr)
         credit = earncr
      else if(law.ge.2021) then                                                 
c ref crdt of 4.5% of the fed eic or a nonref crdt of 20% of the fed eic        
         eicref =.045d0*c(59)
         eicnon =.2d0*c(59)
         statax1=statax-eicref
         statax2=max(0d0,statax-eicnon)
         if(statax1.lt.statax2) then 
           statax=statax1
           credit=credit+eicref
           earncr=eicref
         else
           earncr=min(statax,eicnon)
           statax=statax2
           credit=credit+eicnon
         endif
      endif           

c 83 Del. Laws ch. 290 includes eligible dependent filers.
      rebate=rebatef(300d0*max(1d0,d(7)),law,2020,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.108) write(*,de08)
      return                                                                    
      end    
