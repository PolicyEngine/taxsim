      subroutine kytax77(d,c,statax,law)                                  
c str 8nov2024 provided 2024 stded and rate. aif* generated from fed 
c adjustment retire just extended as is.
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      dimension d(255),c(255)                                           
      double precision lowcrd                                            
      integer count,sep                                                         
      logical in,spl
      dimension rate(2018:last)
      dimension gap1(2,11),gap2(2,11),gap3(2,11)                                
      dimension tab(2,5),ch(1982:1986,2),ded(1977:last),                        
     & retire(1995:last,2),tab05(2,6)                                           
      dimension fam051(2,11),fam052(2,11), fam053(2,11), fam054(2,11)           
      dimension fam24(5,11,2024:2025),fam(2,11)
c Beginning with 1995 , part of most types of pension and                       
c retirement income is excluded from tax by Kentucky.                           
c     Year            Percent          Up to                                    
c                     excluded       Maximum of                                 
c     1995               25            $6250                                    
c     1996               50            $12500                                   
c     1997               75            $18750                                   
c     1998               100           $35000                                   
c     1999               100           $35700                                   
c     2000               100           $36414                                   
c     2001               100           $37500                                   
c     2002               100           $38775                                   
c     2003               100           $39400                                   
c     2004               100           $40200                                   
c     2005-2017          100           $41110                                   
c     2018-2024         100           $31110                                    
      dimension aif92(1992:2017),aiff1(2005:2024),aiff2(2005:2024),             
     &aiff3(2005:2024),aiff4(2005:2024),aif13(2013:2017)
      data rate/5*.05d0,.045d0,.04d0,las*.04d0/                        
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data aif92/                                                               
     &           1.0525d0, 1.0845d0, 1.118d0,  1.1470d0, 1.1795d0,              
     &           1.2120d0, 1.2450d0, 1.266d0,  1.2895d0, 1.3295d0,              
     &           1.3730d0, 1.3950d0, 1.427d0,  1.4595d0, 1.5050d0,              
     &           1.5640d0, 1.5995d0, 1.668d0,2*1.6955d0, 1.7365d0,              
     &           1.7815d0, 1.8115d0, 1.840d0,  1.8485d0, 1.8635d0/
c use top of column numbers in form ITC by first number in fam05l1-4]
c to back calculate calculate aiff[1-4]              
      data aiff1/                                                               
     5              1.0d0,1.024d0,1.067d0,1.087d0,2*1.132d0,1.138d0,            
     2     1.1567d0, 1.2d0, 1.220d0,1.230d0,1.2413793d0,1.260188d0,             
     8     1.2685475d0,1.305d0,1.333d0,
     1     1.3458d0,1.4200d0,1.5234d0,1.57366d0/                                 
      data aiff2/                                                               
     5              1.0d0,1.029d0,1.067d0,1.091d0,2*1.136d0,1.1465d0,           
     2     1.179d0, 1.2d0, 1.226d0,1.242d0,1.248636d0,1.2657833d0,              
     8     1.2829306d0,1.318d0,1.3437d0,
     1     1.3577d0,1.4270d0,1.5370,las*1.59314d0/                                 
      data aiff3/                                                               
     5              1.0d0,1.0317d0,1.067d0,1.0938d0,2*1.138d0,1.1516d0,         
     2     1.1865d0,1.214d0, 1.23d0 ,1.249d0,1.2529521d0,1.2691112d0,           
     8     1.2914853d0,1.326d0,1.3499d0,
     1     1.3648d0,1.4313d0,1.5450d0,las*1.60472d0/                                
      data aiff4/                                                               
     5              1.0d0,1.0336d0,1.067d0,1.0996d0,2*1.13953d0,1.155d0,        
     2     1.191d0,1.217d0, 1.23d0 ,1.253d0,1.2558139d0,1.2713178d0,            
     8     1.2971d0,1.3310d0,1.3540d0,
     1     1.3694d0,1.4341d0,1.5503d0,las*1.61240d0/                                    
      data tab/                                                                 
     &           3000.0d0,2.0d0,4000.0d0,3.0d0,5000.0d0,4.0d0,                  
     &           8000.0d0,5.0d0,   1.e20,6.0d0/                                 
      data tab05/                                                               
     &           3000.0d0,2.0d0, 4000.0d0,3.0d0,5000.0d0,4.0d0,                 
     &           8000.0d0,5.0d0,75000.0d0,5.80d0,  1.e20,6.0d0/                 
      data retire/                                                              
     1           6250.0d0, 12500.0d0, 18750.0d0, 35000.0d0, 35700.0d0,          
     1          36414.0d0, 37500.0d0, 38775.0d0, 39400.0d0, 40200.0d0,          
     1        13*41110.0d0,7*31110.d0,las*31110.d0,                                          
     2               .25d0,     .5d0,      .75d0,  27*1.0d0,las*1.d0/                    
c contains rates and limits for non-itemizer charitable deduction               
      data ch/                                                                  
     &           3*.25d0, 2*.5d0,  2*50.0d0, 75.0d0,  2*1.e20/                  
      data ded/                                                                 
     &        20* 650.0d0,  900.0d0, 1200.0d0, 1500.0d0, 1700.0d0,              
     &           1750.0d0, 1800.0d0, 1830.0d0, 1870.0d0, 1910.0d0,              
     &           1970.0d0, 2050.0d0, 2100.0d0, 2190.0d0, 2210.0d0,              
     &           2240.0d0, 2290.0d0, 2360.0d0, 2400.0d0, 2440.0d0,              
     &           2460.0d0, 2480.0d0, 2530.0d0, 2590.0d0, 2650.0d0,              
     1           2690.0d0, 2770.d0,  2980d0,   3160d0,   3270/                                                      
      data fam051 /                                                             
     &            9570.0d0, 1.0d0, 9953.0d0, .9d0, 10336.0d0, .8d0,             
     &           10718.0d0, .70d0,11101.0d0, .6d0, 11484.0d0, .5d0,             
     &           11867.0d0, .40d0,12154.0d0, .3d0, 12441.0d0, .2d0,             
     &           12728.0d0, .10d0,    1.e20, .0d0/                              
      data fam052 /                                                             
     &           12830.0d0, 1.0d0,13343.0d0, .9d0, 13856.0d0, .8d0,             
     &           14370.0d0, .70d0,14883.0d0, .6d0, 15396.0d0, .5d0,             
     &           15909.0d0, .40d0,16294.0d0, .3d0, 16679.0d0, .2d0,             
     &           17064.0d0, .10d0,    1.e20, .0d0/                              
      data fam053 /                                                             
     &           16090.0d0, 1.0d0,16734.0d0, .9d0, 17377.0d0, .8d0,             
     &           18021.0d0, .70d0,18664.0d0, .6d0, 19308.0d0, .5d0,             
     &           19952.0d0, .40d0,20434.0d0, .3d0, 20917.0d0, .2d0,             
     &           21400.0d0, .10d0,    1.e20, .0d0/                              
c 2025 Schedule ITC p.2 table: single 80% row ends at 16,902
c (108% of 15,650, KRS 141.066(2)(c)2)
      data fam24/
     & 15060, 20440, 25820, 31200, 100,
     & 15662, 21258, 26853, 32448,  90,
     & 16265, 22075, 27886, 33696,  80,
     & 16867, 22893, 28918, 34944,  70,
     & 17470, 23710, 29951, 36192,  60,
     & 18072, 24528, 30984, 37440,  50,
     & 18674, 25346, 32017, 38688,  40,
     & 19126, 25959, 32791, 39624,  30,
     & 19578, 26572, 33566, 40560,  20,
     & 20030, 27185, 34341, 41496,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     5 15650, 21150, 26650, 32150, 100,
     & 16276, 21996, 27716, 33436,  90,
     & 16902, 22842, 28782, 34722,  80,
     & 17528, 23688, 29848, 36008,  70,
     & 18154, 24534, 30914, 37294,  60,
     & 18780, 25380, 31980, 38580,  50,
     & 19406, 26226, 33046, 39866,  40,
     & 19876, 26861, 33846, 40831,  30,
     & 20345, 27495, 34645, 41795,  20,
     & 20815, 28130, 35445, 42760,  10,
     &  1d20,  1d20,  1d20,  1d20,   0/     
     
      data fam054 /                                                             
     &           19350.0d0, 1.0d0,20124.0d0, .9d0, 20898.0d0, .8d0,             
     &           21672.0d0, .70d0,22446.0d0, .6d0, 23220.0d0, .5d0,             
     &           23994.0d0, .40d0,24575.0d0, .3d0, 25155.0d0, .2d0,             
     &           25736.0d0, .10d0,    1.e20, .0d0/                              
      data gap1 /                                                               
     &            9570.0d0,  0.d0, 9953.0d0, 11.d0, 10336.0d0, 20.d0,           
     &           10718.0d0, 29.d0,11101.0d0, 37.d0, 11484.0d0, 45.d0,           
     &           11867.0d0, 51.d0,12154.0d0, 58.d0, 12441.0d0, 64.d0,           
     &           12728.0d0, 69.d0,    1.e20, .0d0/                              
      data gap2 /                                                               
     &           12830.0d0,  0.d0,13343.0d0,  7.d0, 13856.0d0, 13.d0,           
     &           14370.0d0, 18.d0,14883.0d0, 22.d0, 15396.0d0, 24.d0,           
     &           15909.0d0, 26.d0,16294.0d0, 27.d0, 16679.0d0, 28.d0,           
     &           17064.0d0, 28.d0,    1.e20, .0d0/                              
      data gap3 /                                                               
     &           16090.0d0, 0.d0,16734.0d0, 3.d0, 17377.0d0, 6.d0,              
     &           18021.0d0, 6.d0,18664.0d0, 6.d0, 19308.0d0, 4.d0,              
     &           19952.0d0, 0.d0,20434.0d0, 0.d0, 20917.0d0, 0.d0,              
     &           21400.0d0, 0.d0,    1.e20, .0d0/                               
      excli=.15*twn(d(14)-d(57),0.0d0,450*d(7))                        
      fedtax=max(0.0d0,c(1)-c(175)-                                   
     & max(0.0d0,c(70)-c(28)))                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      gapcr=0.d0
      famcr=0.d0
      gcred=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92 = 100000.d0/sep                                                    
      if(law.ge.1992.and.law.le.2017) phas92 = 100000.*aif92(law)/sep           
c      if(law.ge.2013)                                                          
c     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                    
c     AGI                                                                       
c ky agi becomes more like fed agi in 1990                                      
c self-employed health ins deduction is an addition to federal agi              
      addit=d(124)                                                           
      subtra=d(22)                                                           
      if(law.eq.1990) subtra=subtra+c(1)                                   
      if(law.le.1989) agi=c(2)-fedtax-xif(law.eq.1985,excli)
      if(law.ge.1990) agi=c(2)+addit-subtra
c 2009 KY has not adopted federal $2400 for unemployment                        
      if(law.eq.2009.or.law.eq.2020) agi = agi - c(78) + d(82)          
      if(law.eq.2020.and.c(26).lt.1.d0)                                    
     & agi = agi + min(300.d0,d(58))
      if(law.ge.1984) agi=agi-c(79)
c fed also has $100 dividend exclusion before 1986;                             
c ky keeps after 86 through 1989                                                
      if(law.ge.1987.and.law.le.1989) agi=agi-divexc(d,c,law)           
      if(law.le.1997) agi=agi-twn(d(12),0.0d0,100.*d(7))                  
      if(law.ge.1982.and.law.le.1986)agi=agi+c(32)                         
c ira contributions are not subject to federal limits after 1986                
      if(law.ge.1987)agi=agi-max(d(29),0.0d0)
c Retirement income exclusion                                                   
      retexc = 0.
      pension=d(20)+d(72)                                                              
      if(law.ge.1995) 
     & retexc=min(retire(law,2)*pension,retire(law,1))                     
      if(law.ge.1995) then 
         call penalloc(d,pension,25,pent,pens)
         retexc=min(31110d0,pent)+min(31110d0,pens)
      endif
      agi = agi-retexc
c 1987-1989 KY gives a 60% exclusion for long term capital gains                
      if(law.ge.1987.and.law.le.1989.and.c(6).gt.0) then                   
        agi = agi - .6*max(0.0d0,min(d(70),d(70)+d(60)))               
      endif                  
c Deductions                                                                    
      stded = ded(law)
c ky mrh Standard deduction doubled for mfs, not for mfj.                                                            
c      if(int(d(2)).eq.2) stded=2*stded
      if(law.ge.1982.and.law.le.1986) then                                      
        char=d(58)+d(59)                                                  
        stded=stded+(min(char*ch(law,1),ch(law,2)))                              
      endif                                                                     
c Itemized Deduction                                                            
      if(law.le.2017) then                                                      
        xitded=max(0.d0,c(30)-d(50))                                    
        if(agi.gt.phas92.and.law.ge.1991.and.law.le.2017) then                  
          reduce = min(.8*xitded,.03*(agi-phas92))                              
          if(law.ge.2006.and.law.le.2007) reduce = 2*reduce/3                   
          if(law.ge.2008.and.law.le.2009) reduce = reduce/3                     
          if(law.eq.2010.and.law.le.2012) reduce = 0.d0                         
          xitded = xitded-reduce                                                
        endif                                                                   
        if(law.le.1989)then                                                     
          child=0                                                               
          ytest=agi+fedtax                                                      
          if(ytest.le.44600.) then                                              
            if(d(8).gt.0..and.d(8).lt.2.) then                            
              child=min(2400.0d0,c(53))                                    
            else if(d(8).gt.1.and.d(8).lt.3.) then                        
              child=min(3600.0d0,c(53))                                    
            else if(d(8).gt.2.) then                                         
              child=min(4800.0d0,c(53))                                    
            endif                                                               
            if(ytest.ge.35000.)child=max(0.0d0,child-((ytest-35000)/2.))        
          endif                                                                 
          xitded=xitded+child                                                   
        endif                                                                   
      else if(law.ge.2018) then                                                 
        xitded = d(56) + c(23)+d(66)                                 
      endif                                                                     
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc=max(stded,xitded)                                                   
c   ignore additional deduc. for separate returns w/ dep. spouse y=0.           

c Taxable Income                                                                
      taxinc=max(0.0d0,agi-deduc)                                               
      spl=mst.eq.2.and.agi.gt.0d0
      if(spl) then
         deds=max(ded(law),.5d0*xitded)
         call splitagi(agi,0d0,0d0,d,c,agih,agiw)
         taxinh=max(0d0,agih-deds)
         taxinw=max(0d0,agiw-deds)
         taxinb=taxinh+taxinw
      endif

      if(law.le.2004) then                                                      
        if(spl) then                                          
           call look(tab,taxinh,5,n,stath,1.0d0,0.0d0,rt,d)                  
           call look(tab,taxinw,5,n,statw,1.0d0,0.0d0,rt,d)                  
           taxcmb = stath+statw                                     
        endif                                                                   
        call look(tab,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)
                           
      else if(in(law,2005,2017)) then                                 
         if(spl) then                                         
            call look(tab05,taxinh,6,n,stath,1d0,0d0,rt,d)                
            call look(tab05,taxinw,6,n,statw,1d0,0d0,rt,d)                
            taxcmb=stath+statw                                     
         endif
         call look(tab05,taxinc,6,n,statax,1d0,0d0,rt,d)                 
      else if(law.ge.2018) then
         if(spl) then 
            stath=rate(law)*taxinh
            statw=rate(law)*taxinw
            taxcmb=stath+statw
         endif
         statax=rate(law)*taxinc
      endif
      if(spl) then
         if(taxcmb.lt.statax) statax=taxcmb
      endif
      taxbc=statax
      gcred = 0.                                                                
      lowcrd = 0.                                                               
      chcr = 0.                                                                 
      credit = 0.                                                               
c Child Care Credit
      if(law.ge.1990) then
         chcr = min(max(0d0,c(52)+c(63)),c(53)*.2)
      endif
      if(law.le.1989) then                                                      
         if(law.ge.1984.and.law.le.1986) credit=min(d(38),1500d0)          
         statax=max(statax-credit,0.0d0)                                         
      else
c elderly and blind get 2 credits for each condition (Personal Credits)         
         if(law.lt.2004) then                                                    
            count=int(d(7)+d(8)+2.d0*(d(9)+d(10)))                   
            gcred=20.*count                                                      
         else if(law.ge.2014.and.law.le.2017) then                               
            gcred = 10.d0*(d(7) + d(8)) + 40.d0*(d(9)+d(10))         
         else if(law.ge.2018) then                                               
c 2018+ PERSONAL TAX CREDITS?if you are 65 or over, blind.                      
c All other personal tax credits were repealed.                                 
            gcred = 4*(d(9)+d(10))*10.d0                                   
         endif             
         statax=max(statax-gcred,0.0d0)
c Low Income Credit
         num=min(4,max(1,numlt(24,d)+int(d(7))))  
         if(law.ge.2005) then 
            if(law.lt.2017) then
               penlim=41100
            else
               penlim=31100
            endif
            penex=min(pension,d(9)*penlim)
         else
            penex=0d0
         endif
         agimod=max(c(2)+d(41),agi)
         if(law.ge.1990.and.law.le.2004) then                                    
             if(agi.le.5000.)lowcrd=statax*1.                                   
             if(agi.gt.5000..and.agi.le.10000.)lowcrd=statax*.5                 
             if(agi.gt.10000..and.agi.le.15000.)lowcrd=statax*.25               
             if(agi.gt.15000..and.agi.le.20000.)lowcrd=statax*.15               
             if(agi.gt.20000..and.agi.le.25000.)lowcrd=statax*.05               
             credit=chcr+lowcrd                                                 
             statax=max(statax-credit,0.0d0)
             credit = credit + gcred                                            
         elseif(in(law,2005,2023)) then                                                
c Family Size Credit and Personal tax credit 2005+                             
c You may qualify for the Family Size Tax Credit even if you are claimed as a de
             famcr = 0.                                                         
             perc = 0.                       
             num=max(1,numlt(24,d)+int(d(7)))                      
             if(num.eq.1) perc=tablki(fam051,11,agimod/aiff1(law),d)         
             if(num.eq.2) perc=tablki(fam052,11,agimod/aiff2(law),d)         
             if(num.eq.3) perc=tablki(fam053,11,agimod/aiff3(law),d)         
             if(num.ge.4) perc=tablki(fam054,11,agimod/aiff4(law),d)
             famcr = statax * perc
c 2019-2020 Income Gap Tax Credit for taxpayers who are eligible for Family tax 
c and have family size of three or less                                         
             gapcr = 0.d0                                                       
             if((law.ge.2019.and.law.le.2020).and.famcr.gt.0.d0) then           
                if(num.eq.1) gapcr=tablki(gap1,11,agimod/aiff1(law),d)         
                if(num.eq.2) gapcr=tablki(gap2,11,agimod/aiff2(law),d)         
                if(num.ge.3) gapcr=tablki(gap3,11,agimod/aiff3(law),d)         
             endif
             credit = credit + famcr + chcr + gcred + gapcr                     
             statax = max(0.0d0,statax - famcr - chcr)
         elseif(law.ge.2024) then
             do ii=1,11
                fam(1,ii)=fam24(num,ii,law)
                fam(2,ii)=fam24(5,ii,law)
             enddo
             if(agi.gt.fam(1,10)) then 
                famcr=0d0
             else
                famcr=.01*tablki(fam,11,c(2),d)*statax
             endif
             credit = credit + famcr + chcr + gcred + gapcr                     
             statax = max(0.0d0,statax - famcr - chcr)
         endif                                                                   
      endif
      ylow=gapcr+famcr+gcred
      rebate=0.
      return                                                                    
      end                                                                       
      subroutine kytax(d,c,statax,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call kytax77(d,c,statax,law)
      else
         call kytax22(d,c,statax,law)
      endif
      return
      end

      subroutine kytax22(d,c,statax,law)                                  
c str 8nov2024 provided 2024 stded and rate. aif* generated from fed 
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      dimension d(255),c(255)                                           
      double precision lowcrd                                            
      integer count,sep                                                         
      logical in,spl
      dimension rate(2022:last)
      dimension ded(2022:last)                        
      dimension fam22(5,11,2022:last),fam(2,11)
      data rate/.05d0,.045d0,.04d0,las*.04d0/                        

c use top of column numbers in form ITC by first number in fam05l1-4]
c to back calculate calculate aiff[1-4]              
      data ded/                                                                 
     2  2770.d0,  2980d0,   3160d0,   3270/                                                      

c 2025 Schedule ITC p.2 table: single 80% row ends at 16,902
c (108% of 15,650, KRS 141.066(2)(c)2)
      data fam22/
     2 13590, 18310, 23030, 27750, 100,
     & 14134, 19042, 23951, 28860,  90,
     & 14677, 19775, 24872, 29970,  80,
     & 15221, 20507, 25794, 31080,  70,
     & 15764, 21240, 26715, 32190,  60,
     & 16308, 21972, 27636, 33300,  50,
     & 16852, 22704, 28557, 34410,  40,
     & 17259, 23254, 29248, 35243,  30,
     & 17667, 23803, 29939, 36075,  20,
     & 18075, 24352, 30630, 36908,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     3 14580, 19720, 24860, 30000, 100,
     & 15163, 20509, 25854, 31200,  90,
     & 15746, 21298, 26849, 32400,  80,
     & 16330, 22086, 27843, 33600,  70,
     & 16913, 22875, 28838, 34800,  60,
     & 17496, 23664, 29832, 36000,  50,
     & 18079, 24453, 30826, 37200,  40,
     & 18517, 25044, 31572, 38100,  30,
     & 18954, 25636, 32318, 39000,  20,
     & 19391, 26228, 33064, 39900,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     4 15060, 20440, 25820, 31200, 100,
     & 15662, 21258, 26853, 32448,  90,
     & 16265, 22075, 27886, 33696,  80,
     & 16867, 22893, 28918, 34944,  70,
     & 17470, 23710, 29951, 36192,  60,
     & 18072, 24528, 30984, 37440,  50,
     & 18674, 25346, 32017, 38688,  40,
     & 19126, 25959, 32791, 39624,  30,
     & 19578, 26572, 33566, 40560,  20,
     & 20030, 27185, 34341, 41496,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     5 15650, 21150, 26650, 32150, 100,
     & 16276, 21996, 27716, 33436,  90,
     & 16902, 22842, 28782, 34722,  80,
     & 17528, 23688, 29848, 36008,  70,
     & 18154, 24534, 30914, 37294,  60,
     & 18780, 25380, 31980, 38580,  50,
     & 19406, 26226, 33046, 39866,  40,
     & 19876, 26861, 33846, 40831,  30,
     & 20345, 27495, 34645, 41795,  20,
     & 20815, 28130, 35445, 42760,  10,
     &  1d20,  1d20,  1d20,  1d20,   0/     
     
c nlaw restores the input that option 49 omitted federally.
      fed(i)=merge(0d0,d(i),i.eq.int(extnd(49)))
      fedabs(i)=abs(fed(i))

      excli=.15*twn(d(14)-d(57),0.0d0,450*d(7))                        
      fedtax=max(0.0d0,c(1)-c(175)-                                   
     & max(0.0d0,c(70)-c(28)))                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      famcr=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c     AGI                                                                       
      addit=d(124)                                                           
      subtra=d(22)                                                           
      agi=c(2)+addit-subtra
      agi=agi-c(79)
      agi=agi-max(d(29),0.0d0)
      fagi=c(2)+d(41)      

c Retirement income exclusion                                                   
      pension=d(20)+d(72)                                                              
      call penalloc(d,pension,0,penta,pensa)
      pentd=min(31110d0,penta)
      pensd=min(31110d0,pensa)
      penti=penta-pentd
      pensi=pensa-pensd
      retexc=pentd+pensd
      agi = agi-retexc

c Deductions                                                                    
      stded = ded(law)

c Itemized Deduction                                                            
      xitded = d(56) + c(23)+d(66)                                 
      ided = int(d(4))                                                       
      deduc=max(stded,xitded)                                                   

c Taxable Income                                                                
      taxinc=max(0.0d0,agi-deduc)                                               
      spl=mst.eq.2.and.agi.gt.0d0
      if(spl) then
         stded=ded(law)*2
         deduc=max(stded,xitded)
         deds=max(ded(law),.5d0*xitded)
         call splitagi(agi+retexc,0d0,0d0,d,c,agih,agiw)
         taxinh=max(0d0,agih-pentd-deds)
         taxinw=max(0d0,agiw-pensd-deds)
         taxinb=taxinh+taxinw
         stath=rate(law)*taxinh
         statw=rate(law)*taxinw
         if(d(205).ge.65) stath=max(0d0,stath-40d0)
         if(d(206).ge.65) statw=max(0d0,statw-40d0)
         taxcmb=stath+statw
      endif
      statax=rate(law)*taxinc-40d0*(d(9)+d(10))
      if(spl) then
         if(taxcmb.lt.statax) then 
            statax=taxcmb
            stded=ded(law)
            deduc=max(stded,xitded)
         endif 
      endif
      taxbc=statax
      lowcrd = 0.                                      
      chcr = 0.                                                                 
      credit = 0.                                                               

c Child Care Credit
      chcr = min(max(0d0,c(52)+c(63)),c(53)*.2)
c Schedule ITC, section C. A dependent still counts as a filer.
      num=min(4,numlt(24,d)+max(1,int(d(7))))
c Family Size Credit
      do ii=1,11
         fam(1,ii)=fam22(num,ii,law)
         fam(2,ii)=fam22(5,ii,law)
      enddo
      if(d(105).gt.0) then
c 740 instructions, modified gross income worksheet. No separate
c municipal bond or lump-sum distribution input. Remove TAXSIM's
c dividend unless option 49 has already excluded dividends.
         i49=int(extnd(49))
         agimod=max(c(2),agi)
         if(i49.ne.12) agimod=agimod-.001d0
c law24 adds back the disallowed loss after summing income.
c Apply that offset inside Form 461 for the credit comparison.
         if(d(101).ge.2024.and.c(226).gt.0) then
            allowed=c(227)+c(226)+min(0d0,c(151))
            divs=c(4)
            if(i49.ne.12) divs=divs-.001d0
            other=fed(21)
            if(i49.eq.105)
     &         other=fed(211)+fed(214)+fed(212)+fed(215)
            agimod=fed(11)+divs+fed(14)+fed(20)+fed(23)+fed(72)
     &            +c(6)+other+fed(24)+fed(19)+fed(224)
     &            +allowed-c(17)+fed(22)+c(78)+c(79)
     &            +max(0d0,agi-c(2))
         endif
c Schedule ITC section C includes each upper endpoint. Allow
c for offsetting AGI components, including business losses.
c Federal wages and SE use totals formed before option 49.
         wages=0d0
         if(i49.ne.11) wages=abs(d(85))+abs(d(86))
         schedc=fedabs(211)+fedabs(212)+fedabs(214)+fedabs(215)
         if(i49.ne.17) schedc=schedc+abs(d(17)-d(216))+abs(d(216))
c Schedule E uses the allowed rental amount. Option 86
c supplies the total instead. Under 89, the two amounts folded
c into 79 survive there even if 49 clears one on Schedule C.
         business=schedc+abs(c(8))
         if(extnd(86).le.0) then
            business=schedc+abs(c(151))+fedabs(74)+fedabs(75)
     &              +fedabs(76)+fedabs(77)+fedabs(78)+fedabs(213)
            if(i49.ne.79) then
               other=d(79)
               if(extnd(89).gt.0) then
                  other=other-d(211)-d(212)
                  if(i49.eq.211.or.i49.eq.212)
     &               business=business+abs(d(i49))
               endif
               business=business+abs(other)
            endif
         endif
c Only the allowed loss and subsequent rent reach this sum.
         separate=fedabs(21)
         if(c(226).gt.0) then
            business=abs(c(227)+c(226))+max(0d0,-c(151))
            if(i49.eq.105.and.d(101).ge.2024)
     &         separate=fedabs(211)+fedabs(212)
     &                 +fedabs(214)+fedabs(215)
         endif
         gains=fedabs(68)+fedabs(70)+fedabs(18)
         if(c(5).lt.c(6)) gains=abs(c(6))
         scale=wages+business+gains+fedabs(14)+fedabs(19)
     &        +fedabs(20)+separate+fedabs(23)+fedabs(24)
     &        +fedabs(72)+fedabs(224)+abs(c(17))
         if(i49.ne.12) scale=scale+abs(c(4)-.001d0)
         scale=scale+fedabs(22)+abs(c(78))+abs(c(79))
c Count state adjustments only when state AGI wins the maximum.
         if(agi.gt.c(2)) scale=scale+abs(addit)+abs(subtra)
     &        +max(d(29),0d0)+abs(retexc)
         tol=64d0*epsilon(1d0)*scale
         if(int(extnd(88)).gt.0) then
            do ii=1,10
               if(agimod-fam(1,ii).le.tol) then
                  famcr=statax*fam(2,ii)/100d0
                  exit
               endif
            enddo
         else
c Use the usual tablki interpolation at the corrected income.
c Resolve numerical ties before its strict endpoint test.
            do ii=1,10
               if(abs(agimod-fam(1,ii)).le.tol) then
                  agimod=fam(1,ii)
                  exit
               endif
            enddo
            famcr=.01d0*tablki(fam,11,agimod,d)*statax
         endif
      elseif(agi.gt.fam(1,10)) then
         famcr=0d0
      else
         famcr=.01*tablki(fam,11,c(2),d)*statax
      endif
      gcred=famcr
      credit=chcr + famcr
      statax=max(0.0d0,statax-credit)
      rebate=0.
      return                                                                    
      end                                                                       
