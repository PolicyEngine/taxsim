
      subroutine gatax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
c 2024 xyz rate from 8may2024 str guessed rtmax,xmp,stold,std,perch
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension tabs(2,6),tabm(2,6),gmp(7),fmp(7),rtmax(1977:last)              
      dimension xmp(1977:2022),stold(1987:last),std(1987:last,2),               
     &perch(2006:last),xmp23(3,2023:2023)                                                          
      dimension tabs19(2,6),tabm19(2,6)                                         
      double precision lic(2,6)                                                 
      data perch/0.1d0,0.2d0,17*0.3d0,las*.5d0/                                          
      data lic/6000.d0,26.d0,8000.d0,20.d0,10000.d0,14.d0,
     & 15000.d0,8.d0,20000.d0,5.d0,1.e20,0.d0/                                                
      data stold/11*700.d0,27*1300.d0,las*1300.d0/                                          
      data std/                                                                 
     1 31*2300.d0,4*4600.d0,2*5400d0,2*12000d0,                                                    
     2 31*3000.d0,4*6000.d0,2*7100d0,2*24000d0/                                                    
      data tabs/   750.d0,   1.d0,  2250.d0,  2.d0,  3750.d0,                   
     & 3.d0,  5250.d0,  4.d0, 7000.d0, 5.d0, 1.e20,  6.d0/                      
      data tabm/  1000.d0,   1.d0,  3000.d0,  2.d0,  5000.d0,                   
     & 3.d0,  7000.d0,  4.d0, 10000.d0, 5.d0, 1.e20,  6.d0/                     
      data tabs19/   750.d0,   1.d0,  2250.d0,  2.d0,  3750.d0,                 
     & 3.d0,  5250.d0,  4.d0, 7000.d0, 5.d0, 1.e20,  5.75d0/                    
      data tabm19/  1000.d0,   1.d0,  3000.d0,  2.0d0,  5000.d0,                
     & 3.d0,  7000.d0,  4.d0, 10000.d0, 5.d0, 1.e20,  5.75d0/                   
c Georgia unemployment income limits                                            
      data gmp/ 20000.0d0, 25000.0d0, 3*20000.0d0, 0.0d0, 20000.0d0/            
c Federal unemployment income limits                                            
      data fmp/ 12000.0d0, 18000.0d0, 3*20000.0d0, 0.0d0, 12000.0d0/            
c Retirement exclusion                                                          
c 1989 $8,000; 1990-1993 $10,000; O.C.G.A. 48-7-27(a)(5)(A)(i)-(ii)
      data rtmax/ 5*0.0d0, 4*2000.0d0, 3*4000.0d0,8000.0d0,3*10000.0d0,
     & 10000.0d0,11000.0d0,4*12000.0d0,                                         
     & 13000.0d0,13500.0d0,14000.0d0,14500.0d0,3*15000.0d0,25000.0d0,           
     & 30000.0d0,4*35000.0d0,13*65000.0d0,las*65000.d0/                                      
c exemptions for dependents, age and blindness,& + for hohs w/ deps             
      data xmp/10*700.d0, 7*1500.d0, 2000.d0,3*2500.d0,25*2700.d0/
      data xmp23/
     3 2700d0,3700d0,3000d0/
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
c AGI                                                                           
      agi=c(2)                                                             
      if(law.le.1988)agi=agi-d(22)                                           
c 2020 unemployment compension is taxable                                       
      if(law.eq.2020) then                                                      
        agi = agi + d(82) - c(78)                                       
      endif                                                                     
c 2021 please add back you up to $300 cash contributions if cded eq 0           
      if(law.eq.2021.and.c(26).le.0.d0.and.d(58).gt.0.d0) then          
         agi = agi + min(300.d0*d(7),d(58))                               
      endif                                                                     
c for years 1982-1986 (inclusive) Georgia used 1981 federal law                 
      if(law.ge.1982.and.law.le.1986) then                                      
         stira = min(max(d(29)-(c(11)-500.),0.0d0),500.0d0)             
         stklim = min(d(28),7500.0d0)                                        
         if(law.eq.1985.or.law.eq.1986)stklim=min(stklim,.15*c(37))        
         stkeo = max(c(14)-stklim,0.0d0)                                   
         agi = agi + stira + stkeo                                              
         agi = agi + c(32)                                                 
         if(law.eq.1982) then                                                   
           agi = agi - twn(d(13),0.0d0,200.d0/sep)                           
         endif                                                                  
         gemp = gmp(mst)                                                        
         femp = fmp(mst)                                                        
         stutx = min(.5*max(d(82)+agi-gemp,0.0d0),d(82))                  
         fdutx = min(.5*max(d(82)+agi-femp,0.0d0),d(82))                  
         agi = agi+(stutx-fdutx)                                                
         if(d(9).gt.0) then                                                  
           if(d(71).ge.100000.d0/sep) then                                   
             glim = 25000.d0/sep                                                
             flim = d(71)-(100000.d0/sep)                                    
             agi = agi+twn(flim,0.0d0,glim)                                     
           endif                                                                
         endif                                                                  
      endif                                           
      old = d(9) + d(10)                                                  

c GA retirement income exclusion is available to those 62+ or disabled
      iageh = int(d(205))
      iagew = int(d(206))
      rtexc = 0.d0
      if(law.le.2023) then 
         rtmxern=4000d0
      else
         rtmxern=5000d0
      endif
      triex14=0
      sriex14=0
      if(law.ge.1989) then 
         businc=max(0d0,sum(d(211:215)))
         rty=sum(d([12,14,23]))+businc+max(0d0,c(6))
         if(d(205).ge.62.and.d(206).le.61) then
            triex14=min(d(85),rtmxern)+d(20)+d(72)+rty/d(7)
            sriex14=0d0
         elseif(d(206).ge.62.and.d(205).le.61) then 
            sriex14=min(d(86),rtmxern)+d(20)+d(72)+rty/d(7)
            triex14=0d0
         elseif(d(205).ge.62.and.d(206).ge.62) then 
            triex14=min(d(85),rtmxern)+(d(20)+d(72)+rty)/2d0
            sriex14=min(d(86),rtmxern)+(d(20)+d(72)+rty)/2d0
         else
         endif 
c Before 2012 one cap applies at every age from 62. From 2012 ages
c 62-64 get $35,000 and 65 and over rtmax; O.C.G.A. 48-7-27(a)(5)(A)(xiii)
         rtmaxt=rtmax(law)
         rtmaxs=rtmax(law)
         if(law.ge.2012) then 
            if(in(iageh,62,64)) then 
               rtmaxt=35000
            else
               rtmaxt=rtmax(law)
            endif
            if(in(iagew,62,64)) then
               rtmaxs=35000
            else
               rtmaxs=rtmax(law)
            endif
         endif
         rtexc=max(0d0,min(triex14,rtmaxt)+min(sriex14,rtmaxs))
      endif
c  Social Security Benefits (taxable portion)                                   
      if(law.ge.1988)agi = agi - c(79)                 
      
c  EXEMPTIONS                                                                   
c A federal dependent (d(105)=1) claims a Georgia personal
c exemption even though d(7)=0. See 2022 IT-511, page 13.
      filers=d(7)+d(105)
      if(law.le.1986) then                                                      
       exemp=d(7)*1500.d0+(d(8)+old)*xmp(law)                             
       if(law.le.1986.and.nfile.eq.3.and.d(8).gt.0)                          
     &  exemp = exemp + 800.d0                                                  
      else if(law.ge.1987.and.law.le.1993.) then                                
       exemp=xmp(law)*(d(7)+d(8))                                         
      else if(law.ge.1994.and.law.le.1997) then                                 
       exemp=d(7)*1500.d0 + d(8)*xmp(law)                                 
      else if(law.ge.1998.and.law.le.2002) then                                 
       exemp=xmp(law)*(filers + d(8))
      else if(law.ge.2003.and.law.le.2012) then                                 
       exemp=xmp(law)*filers + d(8)*3000.d0
      else if(in(law,2013,2022)) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
           exemp=xmp(law)*filers + d(8)*3000.d0
        else                                                                    
           exemp=3700.d0*filers + d(8)*3000.d0
        endif    
      elseif(law.eq.2023) then 
        if(mst.eq.1) then 
           exemp=xmp23(1,law)
        elseif(mst.eq.2) then
           exemp=2*xmp23(2,law)+d(8)*xmp23(3,law)
        elseif(mst.eq.4) then
           exemp=1*xmp23(1,law)+d(8)*xmp23(3,law)
        endif
      elseif(law.ge.2024) then
        exemp=4000d0*d(8)
      endif     

c Standard Deductions                                                           
      if(law.le.1982) then                                                      
        stded=twn(.15*agi,1300.d0/sep,2000.d0/sep)                              
      else if(law.ge.1983.and.law.le.1986) then                                 
        if(nfile.ne.2) then                                                     
           stded=twn(.15*agi,1500.0d0,2000.0d0)                                 
        else                                                                    
          stded=twn(.18*agi,1700.d0/sep,3000.d0/sep)                            
        endif                                                                   
      elseif(law.ge.1987) then                                                                      
        if(nfile.ne.2) then                                                     
          stded = std(law,1)                                                    
        else                                                                    
          stded = std(law,2)/sep                                                
        endif                                                                   
        if(law.le.2023) stded = stded + old*stold(law)
      endif      

c ITEMIZED DEDUCTIONS                                                           
      xitded=c(24)                            
      if(law.le.1986) then                                                      
        schedA=d(50)+d(55)                                                
        xitded=(c(24)-schedA)                                   
c GA uses 1982 fed medical and casualty provisions, 1983-86                     
        agix=max(agi,0.0d0)                                                     
        gins=min(.5*d(47),150.0d0)                                           
        gmed=((d(48)-(.01*agix))+d(47)-gins+d(49)-(.03*agix))+         
     &    gins                                                                  
        gxit=max((gmed-c(20)),0.0d0)                                       
        if(law.ge.1983)xitded=xitded+gxit                                       
      endif  
      ided = int(d(4))                                                       
      if(law.eq.1999.and.ided.eq.-2) xitded=0                                   
      deduc = max(xitded,stded)                                                 
      taxinc = max(0.0d0,agi-deduc-exemp-rtexc)
      if(law.le.2018) then                                                      
        if(nfile.eq.1) then                                                     
          call look(tabs,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)                
        else                                                                    
c do not use -d(2) in look for GA -- Inna Shapiro 04.19.2019                 
          taxy = taxinc*sep                                                     
          call look(tabm,taxy,6,n,stat,1.0d00,0.0d0,rt,d)                    
          statax = stat/sep                                                     
        endif                                                                   
      elseif(in(law,2019,2023)) then                                                                      
        if(nfile.eq.1) then                                                     
          call look(tabs19,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)              
        else                                                                    
c do not use -d(2) in look for GA -- Inna Shapiro 04.19.2019                 
          taxy = taxinc*sep                                                     
          call look(tabm19,taxy,6,n,stat,1.0d00,0.0d0,rt,d)                  
          statax = stat/sep                                                     
        endif                       
      elseif(law.eq.2024) then 
          statax=.0539d0*taxinc
      elseif(law.ge.2025) then 
          statax=.0519d0*taxinc
      endif                                                                     
      taxbc=statax
c Credits                                                                       
      credit=0.                                                                 
c Child Care Credit is not allowable in 1987-2005                               
      chcr=0.                                                                   
      if(law.ge.1978.and.law.le.1986) then                                      
        chmax=twn(d(8)*2000.d0,2000.0d0,4000.0d0)                            
        chexp=min(d(64),chmax,(max(d(11)+d(17),0.0d0)))                
        chcr=chexp*.02                                                          
      else if(law.ge.2006) then                                                 
        chcare = min(c(53),max(0.0d0,c(52) - d(34)))               
        chcr = perch(law)*c(53)                                           
      endif
      chcr=min(taxbc,chcr)

c Low-Income Credit does not exist 1987-1991                                    
      ycred=0.                                                                  
      if(law.le.1986) then                                                      
       if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                                
         txp=1.d0                                                               
       else                                                                     
         txp=2.d0                                                               
       endif                                                                    
       ycred=max(0.0d0,min((15.*txp),(15.*txp-(c(2)-(3000.*txp)))))        
      else if(law.ge.1992) then                                                 
        ycred = tablki(lic,6,c(2)+.001,d)*(d(7)+d(8)+old)              
      endif     
      if(d(105).gt.0.d0) ycred = 0.d0                                        
      solar=0.                                                                  
      solar=min(d(38),1000.0d0)                                              

c Georgia Resident Itemizer Tax Credit
      if(law.ge.2024) then
         if(xitded.gt.stded) then 
           gritc=min(taxbc,300d0*d(7))
         else
           gritc=0d0
         endif
      else
         gritc=0d0
      endif

      if(law.le.2009) then                                                      
        statax=max(0.0d0,statax-chcr-solar)-ycred                         
      else                                                                      
        statax=max(0.0d0,statax-chcr-solar-ycred-gritc)                         
      endif                                                                     
      credit = chcr + solar + ycred +gritc
      if(law.ge.2021.and.taxbc.gt.0d0) then
         rebate=gasurplus(d,c,nfile,taxbc,law,1d0)
         statax=statax-rebate
      endif
      return                                                                    
      end                                                                       
      subroutine gatax(d,c,statax,law,lawyr,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call gatax77(d,c,statax,law)
      else
         call gatax24(d,c,statax,law,lawyr,flate)
      endif
      return
      end
      subroutine gatax24(d,c,statax,law,lawyr,flate)
      implicit double precision (A-H,O-Z)                                       
c 2024 xyz rate from 8may2024 str guessed rtmax,xmp,stold,std,perch
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      namelist/ga11/gritc,x5t,x5s,x14t,x14s,x15t,x15s,x16t,x16s,
     & x17t,x17s,rtexc,rtmxern,agi
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension perch(2024:last)                                                          
      double precision lic(2,6)                                                 
      dimension rtmxerna(2023:last)
      data rtmxerna/4000,5000,5000/

      data perch/
     4 0.3d0,las*.5d0/                                          
      data lic/6000.d0,26.d0,8000.d0,20.d0,10000.d0,14.d0,
     & 15000.d0,8.d0,20000.d0,5.d0,1.e20,0.d0/                                                

      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
c AGI                                                                           
      agi=c(2)                                                             
c GA retirement income exclusion is available to those 62+ or disabled
c From 2024 Retirement Exclusion Worksheet
      iaget = int(d(205))
      iages = int(d(206))
      rtexc=0
      rtmxern=rtmxerna(law)
      pension=d(20)+d(72)
      call penalloc(d,pension,62,pent,pens)
      call penalloc(d,c(79),62,ssat,ssas)
c what about other pass-thrus?
      pui=d(82)-d(180)
      sui=d(180)
      pension=d(20)+d(72)
      call penalloc(d,pension,62,pent,pens)
      x5t=xif(iaget.ge.62,min(rtmxern,c(205)))
      x5s=xif(iages.ge.62,min(rtmxern,c(206)))
      x14t=(d(12)+d(14)+c(8))/d(7)+d(211)+pent
      x14s=(d(12)+d(14)+c(8))/d(7)+d(212)+pens
      x15t=x5t+x14t
      x15s=x5s+x14s
      if(in(iaget,62,64)) then
         x16t=min(35000d0,x15t)
      elseif(iaget.ge.65) then
         x16t=min(65000d0,x15t)
      else
         x16t=0
      endif
      if(in(iages,62,64)) then 
         x16s=min(35000d0,x15s)
      elseif(iages.ge.65) then 
         x16s=min(65000d0,x15s)
      else
         x16s=0
      endif
      x17t=min(x15t,x16t)
      x17s=min(x15s,x16s)
      rtexc=max(0d0,x17t+x17s)
      agi=agi-rtexc
     
c  Social Security Benefits (taxable portion)                                   
      agi = agi - c(79)                 

c  EXEMPTIONS                                                                   
      exemp=4000d0*d(8)

c Standard Deductions                                                           
      if(nfile.ne.2) then                                                     
         stded = 12000                                                    
      else                                                                    
         stded = 24000/sep                                                
      endif                                                                   

c ITEMIZED DEDUCTIONS                                                           
      xitded=c(24)                            
      deduc = max(xitded,stded)                                                 

      taxinc = max(0.0d0,agi-deduc-exemp)                                       
      if(law.eq.2024) then 
          statax=.0539d0*taxinc
      elseif(law.ge.2025) then 
          statax=.0519d0*taxinc
      endif                                                                     
      taxbc=statax

c Credits                                                                       
      credit=0.                                                                 

c Child Care Credit is not allowable in 1987-2005                               
      chcare = min(c(53),max(0.0d0,c(52) - d(34)))               
      chcr = perch(law)*c(53)                                           

c Low-Income Credit does not exist 1987-1991       
      old=d(9)+d(10)
      ycred = tablki(lic,6,c(2)+.001,d)*(d(7)+d(8)+old)              
      if(d(105).gt.0.d0) ycred = 0.d0                                        
      solar=0.                                                                  
      solar=min(d(38),1000.0d0)                                              

c Georgia Resident Itemizer Tax Credit
      if(xitded.gt.stded) then 
         gritc=min(taxbc,300d0*d(7))
      else
         gritc=0d0
      endif

      statax=max(0.0d0,statax-chcr-solar-ycred-gritc)                         

c Credits
      credit = chcr + solar + ycred +gritc
      if(taxbc.gt.0d0) then
         rebate=gasurplus(d,c,nfile,taxbc,lawyr,flate)
         statax=statax-rebate
      endif
      if(int(extnd(30)).eq.111) write(*,ga11)
      return                                                                    
      end                                                                       

      double precision function gasurplus(d,c,nfile,taxbc,law,flate)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
c Georgia Code 48-7-20.1 through 20.4. A single return approximates
c the liability year's Form 500 line 16 (before credits), filing
c status and earnings with those of the modeled year. Divide the
c caps by flate because statax scales projected dollars back up.
      cap=250d0*d(7)
c Separate filers retain d(3)=2 even when recoded as heads.
      if(nfile.eq.3.and.d(3).ne.2d0) cap=375d0
c HB 1302 excludes all claimed dependents (d(7)=0). HB 162,
c HB 112 and HB 1000 allow dependents with earned income.
      hb1302=twn(taxbc,0d0,cap/flate)
      if(d(105).gt.0d0.and.c(205).gt.0d0) cap=250d0
      base=twn(taxbc,0d0,cap/flate)
c Book in the payment year by default. Option 27=1 uses the second
c required return year. Liability years are 2020, 2021, 2023, 2024.
      gasurplus=rebatef(hb1302,law,2021,2022)
     &         +rebatef(base,law,2022,2023)
     &         +rebatef(base,law,2024,2025)
     &         +rebatef(base,law,2025,2026)
      return
      end
