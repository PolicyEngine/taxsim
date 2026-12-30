
      subroutine gatax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
c 2024 xyz rate from 8may2024 str guessed rtmax,xmp,stold,std,perch
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      logical unsure,before
      common/gaown/iowner,unsure,before(0:1)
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
         rtmaxt=rtmax(law)
         rtmaxs=rtmax(law)
         if(law.ge.2012) then
            if(d(205).lt.65) rtmaxt=35000d0
            if(d(206).lt.65) rtmaxs=35000d0
         endif
         call ga_retirement(d,c,agi,law,1d0,4000d0,rtmaxt,rtmaxs,
     &                      x5t,x5s,x14t,x14s)
         rtexc=min(x5t+x14t,rtmaxt)+min(x5s+x14s,rtmaxs)
         agi=agi-rtexc
      endif
c  Social Security Benefits (taxable portion)                                   
      if(law.ge.1988)agi = agi - c(79)                 
      
c  EXEMPTIONS                                                                   
c A federal dependent (d(105)=1) claims a Georgia personal
c exemption through 2023 even though d(7)=0. Ga. Code 92-3106,
c 91A-3606 and O.C.G.A. 48-7-26. See 2022 IT-511, page 13.
      filers=d(7)+d(105)
      if(law.le.1986) then                                                      
       exemp=filers*1500.d0+(d(8)+old)*xmp(law)
       if(law.le.1986.and.nfile.eq.3.and.d(8).gt.0)                          
     &  exemp = exemp + 800.d0                                                  
      else if(law.ge.1987.and.law.le.1993.) then                                
       exemp=xmp(law)*(filers+d(8))
      else if(law.ge.1994.and.law.le.1997) then                                 
       exemp=filers*1500.d0 + d(8)*xmp(law)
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
        elseif(sep.eq.2.and.(d(8).gt.0.or..not.unsure.or.
     &         iowner.gt.0)) then
c Keep the existing treatment of unsure separate filers only
c for current tax. Earlier line 16 needs the filer exemption.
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
          rt=.0539d0
          statax=rt*taxinc
      elseif(law.ge.2025) then 
          rt=.0519d0
          statax=rt*taxinc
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
        ycred = ga_band(lic,d,c)*(d(7)+d(8)+old)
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
      return                                                                    
      end                                                                       

c Only the replay of the earlier Form 500 uses printed bands in
c smooth mode. Its credit affects Schedule A on the next pass.
      double precision function ga_band(lic,d,c)
      implicit double precision(a-h,o-z)
      double precision lic(2,6)
      dimension d(255),c(255)
      logical replay
      common/gareplay/band,replay
      if(replay) then
         agi=fagiround(d,c,clean,benefit)
         income_band=1+count(lic(1,1:5).le.agi)
         band=lic(2,income_band)
         ga_band=band
      else
         ga_band=tablki(lic,6,c(2)+.001,d)
      endif
      end

      subroutine ga_retirement(input,c,agi,law,flate,rtmxern,
     &                         capt,caps,x5t,x5s,x14t,x14s)
c IT-511 retirement income exclusion worksheet, lines 1-14.
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision input(255),losst,losss,losse
      logical unsure,before
      common/gaown/iowner,unsure,before(0:1)
      common/mtrstep/fdiff,mtr
      dimension d(255),c(255)
c Statax projects d(17), wages and federal results to state law
c dollars. Use the same dollars for the business and spouse shares.
      d=input
      d(211:216)=d(211:216)/flate
c Match option 49's federal income without changing eligibility.
c AGI uses the totals in d(11) and d(17). Omitting an ownership
c share alone leaves the corresponding total intact.
      i=int(extnd(49))
      select case(i)
      case(11)
         d(85:86)=0d0
      case(17)
         d(17)=0d0
         d(216)=0d0
      case(12,14,20,21,23,68,70,72,74:79,211:215)
         d(i)=0d0
      end select
c Net each person's wages and business income before the earned
c limit. As in sstax, d(17) includes the spouse's d(216).
      selft=d(17)-d(216)
      selfs=d(216)
      bust=selft+d(211)+d(212)
      buss=selfs+d(214)+d(215)
      earnedt=d(85)+bust
      earneds=d(86)+buss
c Line 9 includes Schedule D losses up to the line 21 limit.
c Floor the sum only on line 14. Schedule E c(8) already reflects
c Form 8582, but Form 461 line 16 is a separate AGI adjustment.
c Lines 8 and 10 are alimony and other income: count positive
c nonprop. A negative one can be an adjustment, not a loss.
      other=max(0d0,d(21))
      shared=d(12)+d(14)+d(23)+c(6)+c(8)
      scorp=d(213)
      if(extnd(86).gt.0d0) scorp=0d0
c IT-511 Schedule 1 retains section 461(l) before CARES.
c The low-income credit still uses federal AGI.
      excess=c(226)
      if(law.ge.2018) then
         excess=old461(input,law,flate)
         agi=agi+(excess-c(226))
      endif
      if(excess.gt.0d0) then
c Prorate the Georgia Form 461 line 16 adjustment over gross
c losses from each activity. Nonbusiness income is excluded.
c Rental losses enter Schedule E after the limit. Match old461
c when option 86 replaces the individual Schedule E amounts.
         losse=sum(max(0d0,-d(74:79)))+max(0d0,-d(213))
         if(d(101).ge.1987.and.extnd(86).gt.0d0) losse=max(0d0,-c(8))
         losst=max(0d0,-selft)+max(0d0,-d(211))+max(0d0,-d(212))
         losss=max(0d0,-selfs)+max(0d0,-d(214))+max(0d0,-d(215))
         total=losst+losss+losse
         if(total.gt.0d0) then
            share=min(1d0,excess/total)
            earnedt=earnedt+share*losst
            earneds=earneds+share*losss
            shared=shared+share*losse
            scorp=scorp+share*max(0d0,-scorp)
         endif
      endif
c From 2011 IT-511 puts active S corporation income on line 2.
c Earlier line 16 allocates it separately for each owner below.
      if(law.ge.2011.and.iowner.eq.0) then
c With option 79 the federal year can precede 1987, when
c d(213) entered AGI directly instead of through c(8).
         if(d(101).lt.1987.and.extnd(86).le.0d0)
     &      shared=shared+d(213)
         shared=shared-scorp
         if(d(2).eq.2) then
            earnedt=earnedt+scorp/2d0
            earneds=earneds+scorp/2d0
c The ownership test below covers only unallocated income.
            d(213)=0d0
         else
            earnedt=earnedt+scorp
         endif
      endif
c Split unallocated investments only on joint returns. A dependent
c filing a return owns the full amount even though d(7) is zero.
      if(d(2).eq.2) shared=shared/2d0
      call penalloc(d,d(20)+d(72),62,pent,pens)
      x5t=0d0
      x5s=0d0
      x14t=0d0
      x14s=0d0
c IT-511 also allows permanent and total disability at any age.
c TAXSIM has no disability input, so only age can qualify a filer.
      if(d(205).ge.62) x5t=max(0d0,min(earnedt,rtmxern))
      if(d(2).eq.2.and.d(206).ge.62)
     &   x5s=max(0d0,min(earneds,rtmxern))
c Each spouse excludes only his or her own income, and line 14 of
c the one can't use a loss of the other. But the input doesn't say
c who owns a couple's pensions, investments and other income. Two
c owners can give exclusions that differ by no more than the losses
c (or the gains, if less) and what one spouse alone would have over
c the limit. The limit is 0 for a spouse under 62. If that is over a
c cent, the return is unsure. Before 2011 this omits nonprop.
c A cent more or less, or TAXSIM's $.001 of dividends, doesn't
c matter.
      unsure=.false.
      eldest=d(205)
      if(d(2).eq.2) eldest=max(d(205),d(206))
      if(d(2).eq.2.and.eldest.ge.62) then
c For current tax from 2011, each spouse already has half the
c active S corporation income in earnings. The smallest exclusion
c with positive nonprop puts the net pool with the spouse with
c less room. Separating a loss can only raise the sum after the
c line 14 floors. A spouse under 62 has no room.
c Keep the base return's allocation on the marginal pass.
         baseother=d(21)
         if(mtr.eq.21.and.extnd(49).ne.21d0)
     &      baseother=baseother-fdiff/flate
         if(law.ge.2011.and.iowner.eq.0.and.baseother.gt.0d0) then
            pool=max(0d0,2d0*shared+d(20)+d(72)+other)
            if(min(d(205),d(206)).lt.62) return
            if(capt-x5t.le.caps-x5s) then
               x14t=pool
            else
               x14s=pool
            endif
            return
         endif
         gains=other+max(0d0,d(20)+d(72))+max(0d0,d(12))
     &        +max(0d0,d(14))+max(0d0,d(23))+max(0d0,d(68))
     &        +max(0d0,d(70))+sum(max(0d0,d(74:79)))+max(0d0,d(213))
         drops=max(0d0,-d(20)-d(72))+max(0d0,-d(12))
     &        +max(0d0,-d(14))+max(0d0,-d(23))+max(0d0,-d(68))
     &        +max(0d0,-d(70))+sum(max(0d0,-d(74:79)))+max(0d0,-d(213))
         topt=merge(capt,0d0,d(205).ge.62)
         tops=merge(caps,0d0,d(206).ge.62)
         spread=min(gains,min(gains,drops)
     &         +max(0d0,x5t+gains-topt,x5s+gains-tops))
         unsure=wcent(spread,d).gt..01d0
      endif
c A marginal rate keeps the answer of the return itself, so that it
c can't show the step between the two.
      if(eldest.ge.62) then
c Earlier line 16 still needs the owner calculation for scorp.
         if(iowner.gt.0.and.law.ge.2011.and.d(213).ne.0d0)
     &      unsure=.true.
         i=min(iowner,1)
         if(fdiff.ne.0d0) unsure=before(i)
         before(i)=unsure
c For earlier line 16, assign the whole pool by halves, to the
c filer or to the spouse. Assume material participation for
c S corporation income (worksheet line 2 instead of Schedule E).
         if(iowner.gt.0.and.unsure) then
            part=1d0
            if(d(2).eq.2) then
               shared=2d0*shared
               if(iowner.eq.1) part=.5d0
               if(iowner.eq.3) part=0d0
            endif
            pool=shared+d(20)+d(72)+other-scorp
            if(d(205).ge.62) then
               x5t=max(0d0,min(earnedt+part*scorp,rtmxern))
               x14t=max(0d0,part*pool)
            endif
            if(d(2).eq.2.and.d(206).ge.62) then
               x5s=max(0d0,min(earneds+(1d0-part)*scorp,rtmxern))
               x14s=max(0d0,(1d0-part)*pool)
            endif
            return
         endif
         if(unsure.or.(d(2).eq.2.and.min(d(205),d(206)).lt.62))
     &      other=0d0
         shared=shared+merge(other/2d0,other,d(2).eq.2)
      endif
      if(d(205).ge.62) x14t=max(0d0,pent+shared)
      if(d(2).eq.2.and.d(206).ge.62) x14s=max(0d0,pens+shared)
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
      x16t=35000d0
      x16s=35000d0
      if(d(205).ge.65) x16t=65000d0
      if(d(206).ge.65) x16s=65000d0
      call ga_retirement(d,c,agi,law,flate,rtmxern,x16t,x16s,
     &                   x5t,x5s,x14t,x14s)
      x15t=x5t+x14t
      x15s=x5s+x14s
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
c O.C.G.A. 48-7-27(b)(3). Add back only the excess SALT
c deducted on Schedule A line 5e, including Georgia income tax.
      if(itemize) xitded=xitded-max(0d0,c(215)-10000d0/sep)
      deduc=merge(xitded,stded,itemize)

      taxinc = max(0.0d0,agi-deduc-exemp)                                       
      if(law.eq.2024) then 
          rt=.0539d0
          statax=rt*taxinc
      elseif(law.ge.2025) then 
          rt=.0519d0
          statax=rt*taxinc
      endif                                                                     
      taxbc=statax

c Credits                                                                       
      credit=0.                                                                 

c Child Care Credit is not allowable in 1987-2005                               
      chcare = min(c(53),max(0.0d0,c(52) - d(34)))               
      chcr = perch(law)*c(53)                                           

c Low-Income Credit does not exist 1987-1991       
      old=d(9)+d(10)
      ycred = ga_band(lic,d,c)*(d(7)+d(8)+old)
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
      if(int(extnd(30)).eq.111) write(*,ga11)
      return                                                                    
      end
