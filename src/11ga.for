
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

c IT-511 retirement worksheet, lines 15-17. Before 2012 one
c cap applies at every age from 62. O.C.G.A. 48-7-27(a)(5)(A).
      if(law.ge.1989) then
         call ga_retirement(d,c,law,agi,fedagi,4000d0,
     &                      x5t,x5s,x14t,x14s)
         rtmaxt=rtmax(law)
         rtmaxs=rtmax(law)
         if(law.ge.2012) then
            if(d(205).lt.65) rtmaxt=35000d0
            if(d(206).lt.65) rtmaxs=35000d0
         endif
         rtexc=min(x5t+x14t,rtmaxt)+min(x5s+x14s,rtmaxs)
         agi=agi-rtexc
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
        elseif(sep.eq.2.and.d(8).gt.0) then
           exemp=xmp23(2,law)+d(8)*xmp23(3,law)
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

c Georgia follows the federal election (cded) throughout 1977-2023.
c See Ga. Laws 1975, p. 844 and former O.C.G.A. 48-7-27(a)(1).
      xitded=c(24)
      if(law.le.1986.and.c(26).gt.0d0) then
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
      deduc = merge(xitded,stded,c(26).gt.0d0)
      taxinc = max(0.0d0,agi-deduc-exemp)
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
        ycred = tablki(lic,6,fedagi+.001,d)*(d(7)+d(8)+old)
      endif     
      if(d(105).gt.0.d0) ycred = 0.d0                                        
      solar=0.                                                                  
      solar=min(d(38),1000.0d0)                                              

      if(law.le.2009) then                                                      
        statax=max(0.0d0,statax-chcr-solar)-ycred                         
      else                                                                      
        statax=max(0.0d0,statax-chcr-solar-ycred)
      endif                                                                     
      credit = chcr + solar + ycred
      if(law.ge.2021.and.taxbc.gt.0d0) then
         rebate=gasurplus(d,c,nfile,taxbc,law,1d0)
         statax=statax-rebate
      endif
      return                                                                    
      end                                                                       

      subroutine ga_retirement(input,c,law,agi,fedagi,rtmxern,
     &                         x5t,x5s,x14t,x14s)
c IT-511 retirement income exclusion worksheet, lines 1-14.
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision input(255),losst,losss,losse
      dimension d(255),c(255),buslim(2018:2025)
      data buslim/250000d0,255000d0,259000d0,262000d0,
     &            270000d0,289000d0,305000d0,313000d0/
c Federal AGI uses the totals in d(11) and d(17). Option 49
c omitting only an ownership share leaves that total intact.
      d=input
      i=int(extnd(49))
      if(i.gt.0.and.i.ne.85.and.i.ne.86.and.i.ne.216) d(i)=0d0
      if(i.eq.11) d(85:86)=0d0
      if(i.eq.17) d(216)=0d0
c Net each person's wages and business income before the earned
c limit. As in sstax, d(17) includes the spouse's d(216).
      selft=d(17)-d(216)
      selfs=d(216)
      bust=selft+d(211)+d(212)
      buss=selfs+d(214)+d(215)
      earnedt=d(85)+bust
      earneds=d(86)+buss
c Schedule D line 21 limits c(6). Schedule E c(8) already reflects
c Form 8582, but Form 461 line 16 is a separate AGI adjustment.
      shared=d(12)+d(14)+d(23)+c(6)+c(8)
      fedagi=c(2)
      excess=0d0
c Georgia retains section 461(l) as it applied before CARES.
c Original Form 461 line 1 includes wages. Only joint returns
c double the threshold on line 15.
      if(law.ge.2018.and.law.le.2025) then
         threshold=buslim(law)*merge(2,1,d(2).eq.2)
         business=bust+buss+c(8)
         excess=max(0d0,-business-d(11)-threshold)
         agi=agi-c(226)+excess
c IT-511 low income credit worksheet line 1 requires federal AGI.
c Federal Form 461 includes Schedule C but excludes employee pay.
         if(law.ge.2021.and.law.eq.input(103))
     &      fedagi=c(2)-c(226)+max(0d0,-business-threshold)
      endif
c Allocate the disallowance by loss before netting profits, as
c for Form 8960. Include only the rental loss allowed on Form 8582.
      if(excess.gt.0d0) then
         losst=max(0d0,-selft-d(211))+max(0d0,-d(212))
         losss=max(0d0,-selfs-d(214))+max(0d0,-d(215))
         losse=sum(max(0d0,-d(74:79)))+max(0d0,-d(213))
     &         +max(0d0,-c(151))
         if(extnd(86).gt.0) losse=max(0d0,-c(8))
         total=losst+losss+losse
         if(total.gt.0d0) then
            earnedt=earnedt+excess*losst/total
            earneds=earneds+excess*losss/total
            shared=shared+excess*losse/total
         endif
      endif
c Treat unallocated investments as jointly held.
      if(d(2).eq.2) shared=shared/2d0
      call penalloc(d,d(20)+d(72),62,pent,pens)
      x5t=0d0
      x5s=0d0
      x14t=0d0
      x14s=0d0
      if(d(205).ge.62) then
         x5t=max(0d0,min(earnedt,rtmxern))
         x14t=max(0d0,pent+shared)
      endif
      if(d(2).eq.2.and.d(206).ge.62) then
         x5s=max(0d0,min(earneds,rtmxern))
         x14s=max(0d0,pens+shared)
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
      logical in,itemize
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
c IT-511 raised the earned portion to $5,000 in 2024.
      rtmxern=rtmxerna(law)
      call ga_retirement(d,c,law,agi,fedagi,rtmxern,
     &                   x5t,x5s,x14t,x14s)
      x15t=x5t+x14t
      x15s=x5s+x14s
      x16t=35000d0
      x16s=35000d0
      if(d(205).ge.65) x16t=65000d0
      if(d(206).ge.65) x16s=65000d0
      x17t=min(x15t,x16t)
      x17s=min(x15s,x16s)
      rtexc=x17t+x17s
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

c Form 500 lines 11, 12 and 19 (2024 IT-511, pp. 16-17).
c Federal cded records the election even for a small Schedule A.
      xitded=c(24)
      itemize=c(26).gt.0d0
      deduc=merge(xitded,stded,itemize)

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
      ycred = tablki(lic,6,fedagi+.001,d)*(d(7)+d(8)+old)
      if(d(105).gt.0.d0) ycred = 0.d0                                        
      solar=0.                                                                  
      solar=min(d(38),1000.0d0)                                              

c Georgia Resident Itemizer Tax Credit, O.C.G.A. 48-7-27.1.
      filers=d(7)+d(105)
      gritc=0d0
      if(itemize) gritc=min(taxbc,300d0*filers)

c Form 500 lines 22-23 limit credits used to line 16 tax.
      credit=min(taxbc,chcr+solar+ycred+gritc)
      statax=taxbc-credit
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
