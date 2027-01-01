
      subroutine kstax77(d,c,statax,law,fedex,foodex)
c 2024 values from https://klrd.gov/2024/06/18/summary-of-special-session-sb-1/
c guessed at eicr,xmp,agimax food aifit
      implicit double precision (A-H,O-Z)          
      parameter(last=2025,las=1)                             
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/ct                    
      common/mrhc/mrh                                        
      dimension tab(2,8),                                                       
     & tabs88(2,2), tabj88(2,2)                                                 
      dimension tabs90(2,2), tabj90(2,2), tabs92(2,3), tabj92(2,3),             
     &tabs97(2,3),tabs98(2,3),eicr(1998:last)
      dimension tab13(2,2),tab14(2,2),tab15(2,2),tab17(2,3),tab18(2,3)          
      dimension tab24(2,2,2,2024:last)
      dimension socmax(1977:1997),selfmx(1977:1997)                             
      dimension d(255),c(255),xmp(1977:last),child(2,11)                
      dimension ftabm(2,4), ftabs(2,5)                                          
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      double precision ksded
      dimension agimax(1998:last), food(1998:last),aifit(2013:last) 
      dimension foodlo(1998:2012)
      dimension aifstd(2021:last)            
      dimension prop(1997:2004),hom98(2,23)
      double precision fedded,fedtax                                            
      integer sep                                                               
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      logical in
      data prop/7*25001.d0,26301.d0/
      data hom98/                                                               
     &          3001.0d0, 1.0d0 , 4001.0d0, .88d0,  5001.0d0, .84d0,            
     &          6001.0d0,  .8d0 , 7001.0d0, .76d0,  8001.0d0, .72d0,            
     &          9001.0d0,  .68d0,10001.0d0, .64d0, 11001.0d0, .60d0,            
     &         12001.0d0,  .56d0,13001.0d0, .52d0, 14001.0d0, .48d0,            
     &         15001.0d0,  .44d0,16001.0d0, .40d0, 17001.0d0, .36d0,            
     &         18001.0d0,  .32d0,19001.0d0, .28d0, 20001.0d0, .24d0,            
     &         21001.0d0,  .20d0,22001.0d0, .16d0, 23001.0d0, .12d0,            
     &         24001.0d0,  .08d0,    1.e20, .04d0/                              
      data aifit/.7d0,.65d0,4*.5d0,.75d0,5*1.d0,las*1.d0/                                
      data aifstd/3*1.0d0,1.03d0,1.06/
c Food sales tax refund through 2012: income up to agimax pays foodlo
c for each exemption, and up to twice agimax pays food. From 1998
c ch. 130, sec. 33, and the K-40 booklets of 2002-2012, linked in
c doc/ks-homestead.md. The two amounts are indexed and rounded
c separately from 2006, so one isn't always twice the other.
c From 2013 agimax and food are the limit and amount of the credit.
      data agimax/
     &           4*12500.0d0,12900.0d0,13150.0d0,13450.0d0,13800.0d0,
     &             14300.0d0,14850.0d0,15150.0d0,15950.0d0,
     &             17500.0d0,17700.0d0,18350.0d0,12*30615.0d0,
     &           las*30615.d0/
      data foodlo/4*60.0d0,4*72.0d0,75.0d0,78.0d0,80.0d0,84.0d0,
     &             90.0d0,91.0d0,94.0d0/
      data food/ 4*30.0d0,4*36.0d0,37.0d0,38.0d0,39.0d0,41.0d0,
     &             45.0d0,46.0d0,47.0d0,12*125.0d0,las*125.d0/
c EIC rate 1998+                                                                
      data eicr/                                                                
     &          4*.1d0, 5*.15d0, 3*.17d0,3*.18d0,12*.17d0,las*.17d0/         
      data tab /                                                                
     &          2000.0d0, 2.0d0,   3000.0d0, 3.5d0,  5000.0d0, 4.0d0,           
     &          7000.0d0, 5.0d0,  10000.0d0, 6.5d0, 20000.0d0, 7.5d0,           
     &         25000.0d0, 8.5d0,      1.e20, 9.0d0 /                            
      data tabs88/                                                              
     &            27500.0d0, 4.8d0,   1.e20, 6.1d0/                             
      data tabj88/                                                              
     &            35000.0d0, 4.05d0,  1.e20, 5.3d0/                             
      data tabs90/                                                              
     &            27500.0d0, 4.50d0,   1.e20, 5.95d0/                           
      data tabj90/                                                              
     &            35000.0d0, 3.65d0,  1.e20, 5.15d0/                            
      data tabs92/                                                              
     &            20000.0d0, 4.4d0, 30000.0d0, 7.5d0,  1.e20,  7.75d0/          
      data tabj92/                                                              
     &            30000.0d0, 3.5d0, 60000.0d0, 6.25d0, 1.e20,  6.45d0/          
      data tabs97/                                                              
     &            20000.0d0, 4.1d0, 30000.0d0, 7.50d0, 1.e20,  7.75d0/          
      data tabs98/                                                              
     &            15000.0d0, 3.5d0, 30000.0d0, 6.25d0, 1.e20,  6.45d0/          
      data tab13/ 15000.0d0, 3.0d0, 1.e20, 4.9d0 /                              
      data tab14/ 15000.0d0, 2.7d0, 1.e20, 4.8d0 /                              
      data tab15/ 15000.0d0, 2.7d0, 1.e20, 4.6d0 /                              
      data tab17/ 15000.0d0, 2.9d0, 30000.0d0, 4.90d0, 1.e20, 5.2d0/            
      data tab18/ 15000.0d0, 3.1d0, 30000.0d0, 5.25d0, 1.e20, 5.7d0/            
c  tab24(limeinxyz,incomebracket,filetype,year)
      data tab24/ 
     4 23000d0,5.2d0,1d20,5.58d0,46000d0,5.2d0,1d20,5.58d0,
     5 23000d0,5.2d0,1d20,5.58d0,46000d0,5.2d0,1d20,5.58d0/
      data ftabm/                                                               
     &            20000.0d0, 4.75d0, 35000.0d0,5.0d0, 45000.0d0, 8.5d0,         
     &                1.e20, 8.75d0/                                            
      data ftabs/                                                               
     &             2000.0d0, 4.75d0, 10000.0d0,5.6d0, 20000.0d0,5.75d0,         
     &            30000.0d0, 8.50d0,     1.e20,8.75d0/                          
      data xmp/2*750.0d0,9*1000.0d0,1950.0d0,9*2000.0d0,27*2250.0d0,
     & las*2250.d0/            
      data child/                                                               
     &         5000.0d0, 1.0d0,  6000.0d0, .9d0,  7000.0d0, .8d0,               
     &         8000.0d0, .7d0 ,  9000.0d0, .6d0, 10000.0d0, .5d0,               
     &        11000.0d0, .4d0 , 12000.0d0, .3d0, 13000.0d0, .2d0,               
     &        14000.0d0, .1d0 ,     1.e20, .0d0/                                
      data socmax/                                                              
     &         965.25d0, 1070.8d0, 1403.8d0, 1587.7d0, 1975.05d0,               
     &        2170.8d0 , 2391.9d0, 2532.6d0, 13*1.e20/                          
      data selfmx/                                                              
     &         1303.5d0, 1433.7d0 , 1854.9d0, 2097.9d0,  2405.7d0,              
     &         3029.4d0, 3337.95d0, 4271.4d0, 13*1.e20/                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      txp = 1                                                                   
      if(mst.eq.2) txp = 2                                                      
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      iyr=int(d(101))
      offset=agimill(iyr)/stflate(d)
      rawagi=c(2)-offset
      fagi=cleanfagi(d,c)
      benefits=c(79)+(fagi-rawagi)
      tested=wcent(fagi,d)
      if(int(extnd(88)).gt.0) tested=wdollar(fagi,d)
      agi=fagi
      ssline=0d0
c Remove exempt benefits from the same AGI that included them.
      if((law.eq.2007.and.tested.le.50000d0).or.
     &   (law.ge.2008.and.tested.le.75000d0).or.law.ge.2024) then
         agi=rawagi-c(79)
         ssline=benefits
      endif
      agi=agi-d(22)
      if(law.le.1987) agi=agi-xjobs(d,law)

c Schedule S, K.S.A. 79-32,117(b)(xix)-(xx) and (c)(xx).
c Reverse only business income and SE deductions in federal AGI.
      if(in(law,2013,2016)) then
         if(iyr.ge.1987) then
c law87 limits losses and takes rental losses separately.
            business=c(239)+c(226)+min(0d0,c(151))
         else
c law60 and law79 add Schedule C and S corporations outside
c Schedule E.
            business=c(8)+d(17)+sum(d(211:215))
         endif
         seded=0d0
         if(iyr.ge.1990) seded=.5d0*c(175)
         if(in(iyr,2011,2012)) seded=c(214)
         agi=agi+seded-business
      endif
c Standard Deduction                                                            
      if(law.le.1987) then                                                      
        if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then                             
          stded=twn(.16*agi,1700.0d0,2400.0d0)                                  
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then                          
          stded=twn(.16*agi,2100.d0/sep,2800.d0/sep)                            
        endif                                                                   
      else if(in(law,1988,1997)) then                                 
        stded=filing(mst,3000.,5000.,4400.,2500.)                               
        xstd=d(9)+d(10)                                                   
        xstd=xstd*sorm(mst,750.0d0,600.0d0)                                     
        stded=stded+xstd                                                        
      else if(in(law,1998,2020)) then                                                 
        stded = filing(mst,3000.,6000.,4500.,3000.)                             
        if(law.ge.2013.and.law.le.2020)                                         
     &  stded = filing(mst,3000.,7500.,5500.,3750.)                             
c K-40 Worksheet II limits claimed dependents with income other
c than earnings. The booklets for 1998-2001 weren't found, so keep
c the full amount there. Check dividends, interest, net gains,
c Schedule E, pensions, taxable unemployment and Social Security
c separately so losses cannot mask income. Ignore the .001 dividend.
        if(law.ge.2002.and.d(105).gt.0d0) then
          unearned=max(c(4)-offset,c(6),c(8),
     &       c(78),benefits)
c Nonwage nonprop is unearned. Negative adjustments do not reduce
c wages or net business earnings.
          unearned=max(unearned,d(14))
          unearned=max(unearned,d(20))
          unearned=max(unearned,d(21))
          if(wcent(unearned,d).gt.0d0) then
            earned=c(255)
            if(d(101).lt.1987d0) earned=c(37)
            stded=min(stded,max(500d0,earned))
          endif
        endif
      elseif(law.ge.2021) then
        stded = aifstd(law)*filing(mst,3500.,8000.,6000.,4000.)
      endif
c Add the age or blindness amount after any dependent limit.
      if(law.ge.1998) then
        nxstd = int(d(9)+d(10))                                           
c Separate filers with dependents have mst=4 but retain d(3)=2.
        mstadd=mst
        if(law.le.2020.and.d(3).eq.2d0) mstadd=6
        xstd = nxstd*sorm(mstadd,850.0d0,700.0d0)
        stded = stded+xstd                                                      
      endif                                                                     
c Federal tax deduction                                                         
c the $5000/$10000 special tax limitation on the federal tax income deduction   
c expired on December 31,1984.                                                  
c in 1987 all taxpayers are allowed to deduct their federal income tax          
      fedtax=max(0.0d0,c(1))                                               
      if(law.le.1982.or.law.eq.1987) then
        fedded=fedtax                                                           
      else if(law.eq.1983.or.law.eq.1984) then                                  
c K.S.A. 79-32,120(c)(i)-(ii). A dependent is one filer (txp)
c for both the federal income tax limit and the payroll tax caps.
c https://www.kslegislature.gov/historical_data/minutes/1986/
c 1985_H_Min_ATX_0204.pdf#page=10
c Apply the limit to the Kansas share of federal liability.
        share=0d0
        if(fagi.gt.0d0) share=fedtax*(max(0d0,agi)/fagi)
        fedded=min(share,max(5000d0*txp,.5d0*share))
        fedtax=fedded
      else if(law.ge.1985.and.law.le.1986) then                                 
        fedded=fedtax*max(agi,0.0d0)/max(fagi,1.0d0)
      else
        fedded=0d0
      endif                                                                     
c Itemized Deductions                                                           
c if you did not itemize your deductions on your federal return,                
c you must take the stded on your Kansas return(through 2020)                   
      xitded = 0.                                                               
      ag = max(0.0d0,agi)
c State income tax comes out only if the federal deduction holds
c it: not beside the sales tax.
      sttax=d(50)
      if(c(208).gt.0d0) sttax=0d0
c Option 79: give property taxes first use of federal Schedule A
c line 5e, as in the state refund worksheet. nlaw restored d.
      if(iyr.ge.2018.and.law.le.2014.and.sttax.gt.0d0) then
         proptax=d(51)+d(54)
         sttax=min(sttax,max(0d0,c(215)-proptax))
      endif
      if(c(26).gt.0.and.law.le.2020) then                                  
        if(law.le.1987) then                                                    
          edm=max(0.0d0,d(49)+d(48)+d(47)-50.)                         
c K-40 itemized deductions (1986 lines 48-49) limit wage FICA
c and self-employment tax separately. socsec includes both.
c https://www.kslegislature.gov/historical_data/minutes/1988/
c 1987_H_Min_TAX_0128.pdf#page=32
          soc=wagefica(d,law)
          soc=twn(soc,0d0,socmax(law)*txp)
          addtx=twn(c(175)+d(44),0d0,selfmx(law)*txp)
          xitded=max(0.d0,c(24)-sttax-c(20)+edm+soc+addtx)
          if(law.ge.1979.and.law.le.1986)                                       
     &      xitded=xitded+min(c(25),100.*d(7))                          
        else if(law.ge.1988.and.law.le.1990) then                               
          xitded=max(0.d0,c(24)-sttax)
        else if(law.ge.1991.and.law.le.2009) then                               
c K-40 Worksheet II removes only the surviving state tax.
c Schedule A line 3 is the pre-cut total subject to the limit.
c c(34) is the federal cut (line 9, or line 11 in 2008).
          sline1=0d0
          if(c(35).gt.0d0) sline1=c(34)/c(35)
          xitded=max(0d0,c(24)-sttax*(1d0-sline1))
        else if(law.ge.2010.and.law.le.2012) then                               
             xitded = max(c(24)-sttax,0.0d0)
        else if(in(law,2015,2017)) then
c K.S.A. 79-32,120(a)(2): gifts, and a share of home mortgage interest
c and property tax. Nothing else.
             own=d(51)+d(54)+d(56)
             xitded=aifit(law)*own+c(23)
        else if(in(law,2013,2014)) then
c Schedule S Part C starts with Schedule A line 29. Remove
c only the tax and gifts left after the limit, then restore
c the gifts without the Kansas percentage reduction.
          share=1d0
          if(c(35).gt.0d0) share=1d0-c(34)/c(35)
          gifts=c(23)*share
          xitded=aifit(law)*max(c(24)-sttax*share-gifts,0d0)
     &           +gifts
                                                                                
        else if(law.ge.2018) then                                               
          own=d(51)+d(54)+d(56)
          xitded = aifit(law)*(c(20)+own)+c(23)
        endif                                                                   
      endif                                                                     
      if(law.ge.2021) then                                                      
c Kansas Schedule A, line 2: federal AGI, not Kansas's.
        edical = max(0.d0,d(47)+d(48)+d(49)-.075d0*max(0d0,c(2)))
        own=d(51)+d(54)+d(56)
        xitded = edical + own+c(23)
        if(c(235).gt.0d0) xitded=max(0d0,xitded-c(235))
      endif                                                                     
      deduc=max(stded,xitded)                                                   

c Exemptions                                                                    
      if(law.le.2023) then
         exemps = fedex
         if(mst.eq.4.or.mst.eq.7) exemps = exemps+1                                
         exemp = exemps*xmp(law)
      elseif(law.ge.2024) then
         exemp=9160d0*d(7)+2320d0*d(8)
         if(mst.eq.4.or.mst.eq.7) exemp=exemp+2320d0                                
      endif                                                   

c Taxable Income                                                                
      taxinc=max(0.0d0,agi-deduc-exemp-fedded)
c Calculation of Tax                                                            
      if (law.le.1987) then                                                     
       call look(tab,taxinc,8,n,statax,1.0d00,-d(2),rt,d)                 
      else if(law.eq.1988) then
       fedtax=0d0
       if(mst.ne.2)                                                             
     &  call look(tabs88,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)                
       if(mst.eq.2)                                                             
     &  call look(tabj88,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)                
      else if(in(law,1989,1991)) then
       if(mst.ne.2)                                                             
     &  call look(tabs90,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)                
       if(mst.eq.2)                                                             
     &  call look(tabj90,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)                
c K.S.A. 79-32,110(a)(3)-(4) and 79-32,120(c)(3).
c K-40FD deducts the Kansas share of federal liability, capped
c at the full liability. Keep the ordinary schedule on a tie.
       if(fagi.gt.0d0) fedded=fedtax*(min(ag,fagi)/fagi)
       taxy=max(0d0,taxinc-fedded)
       if(mst.eq.2) then
         call look(ftabm,taxy,4,n,ftax,1d0,0d0,frt,d)
       else
         call look(ftabs,taxy,5,n,ftax,1d0,0d0,frt,d)
       endif
c Scale the tie allowance by the terms of AGI and the amounts
c actually deducted.
       iyr=int(d(101))
       div=c(4)
       if(div.ne.0d0) div=div-.001d0
       scale=abs(div)+abs(d(14))+abs(d(19))+abs(d(20))
     &      +abs(d(21))+abs(d(22))+abs(d(23))+abs(d(24))
     &      +abs(d(72))+abs(d(224))+abs(c(78))+abs(c(79))
     &      +abs(c(17))+abs(exemp)+abs(fedded)
c Include gross itemized deduction inputs when itemizing so
c offsetting mortgage and otheritem do not under-scale ties.
       if(c(26).gt.0d0.and.xitded.ge.stded) then
         scale=scale+abs(d(56))+abs(d(66))+abs(c(20))+abs(c(23))
     &        +abs(d(57))+abs(d(61))+abs(d(63))
     &        +abs(d(53))+abs(d(26))
         if(iyr.le.2017) then
           scale=scale+abs(d(51))+abs(d(54))+abs(d(50))
         else
           scale=scale+abs(deduc)
         endif
       else
         scale=scale+abs(deduc)
       endif
c Joint wage trials split the step between spouses before summing.
c Count each spouse's base wage and increment separately.
       scale=scale+abs(x(11))+abs(x(12))
     &      +abs(d(85)-x(11))+abs(d(86)-x(12))
c A binding capital loss limit replaces the entire net loss.
c Law79 halves a net long-term loss before applying the limit.
       capnet=c(5)
       if(in(iyr,1977,1986).and.capnet.lt.0d0
     &      .and.d(70).lt.0d0)
     &      capnet=capnet-.5d0*max(capnet,d(70))
       if(capnet.lt.c(6)) then
         scale=scale+abs(c(6))
       else
         scale=scale+abs(d(68))+abs(d(70))
       endif
c Form 461 (2021+ under option 79): count the allowed loss at
c full weight and raw capped magnitudes at 1/32 weight so cents
c rounding is covered without over-scaling past one cent.
       schedc=abs(d(211))+abs(d(212))
     &       +abs(d(214))+abs(d(215))
       if(iyr.ge.2021.and.c(226).gt.0d0) then
         business=d(17)+d(211)+d(214)+d(212)+d(215)+c(8)
         scale=scale+abs(business+c(226))
     &        +(abs(d(17))+schedc+abs(c(226)))/32d0
       else
         scale=scale+abs(d(17)-d(216))+abs(d(216))
         if(extnd(86).gt.0d0) then
           scale=scale+abs(c(8))
         else
           other=d(79)
           if(extnd(89).gt.0d0) other=other-d(211)-d(212)
           scale=scale+abs(c(151))+abs(d(74))+abs(d(75))
     &          +abs(d(76))+abs(d(77))+abs(d(78))
     &          +abs(other)+abs(d(213))
         endif
         scale=scale+abs(d(211))+abs(d(212))
     &        +abs(d(214))+abs(d(215))
       endif
c Only the reported schedule gets the allowance. Keep the
c continuous minimum for tax, including in marginal trials.
       fedtax=0d0
       if(statax-ftax.gt.64d0*epsilon(1d0)*scale) then
         taxinc=taxy
         rt=frt
         fedtax=fedded
       endif
       statax=min(statax,ftax)
      else if(law.ge.1992.and.law.le.2012) then                                 
        if(mst.ne.2) then                                                       
           if(law.le.1996) then                                                 
             call look(tabs92,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.eq.1997) then                                            
             call look(tabs97,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.ge.1998) then                                            
             call look(tabs98,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)           
           endif                                                                
        else                                                                    
           call look(tabj92,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
        endif                                                                   
      else if(law.eq.2013) then                                                 
       call look(tab13,taxinc,2,n,statax,1.0d00,-d(2),rt,d)               
      else if(law.eq.2014) then                                                 
       call look(tab14,taxinc,2,n,statax,1.0d00,-d(2),rt,d)               
      else if(law.eq.2015.or.law.eq.2016) then                                  
       call look(tab15,taxinc,2,n,statax,1.0d00,-d(2),rt,d)               
      else if(law.eq.2017) then                                                 
       call look(tab17,taxinc,3,n,statax,1.0d00,-d(2),rt,d)               
      else if(in(law,2018,2023)) then                                                 
       call look(tab18,taxinc,3,n,statax,1.0d00,-d(2),rt,d)
      elseif(law.ge.2024) then 
       call look(tab24(1,1,im1(d(7)),law),
     &      taxinc,2,n,statax,1d0,0d0,rt,d)                          
      endif                                                                     
c K-40 line 7. Round each Schedule S entry before adding it.
      if(law.ge.2016) then
         limit=2500*txp
         if(law.le.2017) limit=merge(12500,5000,mst.eq.2)
         taxed=wcent(taxinc,d)
         fedinc=cleanfagi(d,c)
         if(int(extnd(88)).gt.0) then
            taxed=wdollar(fedinc,d)-wdollar(ssline,d)
            taxed=taxed-wdollar(d(22),d)
            if(law.eq.2016) then
               sched=c(8)
               if(iyr.ge.1987) sched=sched+min(0d0,c(151))
               taxed=taxed+wdollar(seded,d)-wdollar(sched,d)
     &              -wdollar(business-sched,d)
            endif
            taxed=taxed-ksded(d,c,law,stded,aifit(law),fedinc)
     &                 -exemp
         endif
         if(taxed.le.limit) statax=0d0
      endif
      taxbc=statax

c Credits                                                                       
c child care credit                                                             
      chcr = 0.d0                                                               
      chcare = c(53)
      if(law.le.1987) then                                                      
c K-40 1986, page 23: each band includes its upper end.
         chcr=chcare*tablki(child,11,agi-.001d0,d)
      else if((law.ge.1988.and.law.le.2012)) then                
         chcr=.25*chcare                                                        
      else if(in(law,2013,2018)) then 
         chcr=0d0
      else if(law.eq.2019) then                                                 
         chcr=.1875*chcare
      elseif(in(law,2020,2023)) then
         chcr=.25d0*chcare
      elseif(law.ge.2024) then
         chcr=.5d0*chcare                                                      
      endif                                                                     

c federal and kansas solar energy credits expire after 1986, but                
c carryover should still be counted by d(38)                                 
c the credit was limited to $1500. per dwelling for tax years 1984 and 1985     
c the solar energy credit expired as December 31,1985                           
      if(law.le.1979) then                                                      
         encred=min(1000.0d0,d(38))                                          
      else if(law.ge.1980.and.law.le.1985) then                                 
         encred=min(1500.0d0,d(38))                                          
      else                                                                      
         encred=0.                                                              
      endif                                                                     

c Earlier homestead schedules. kstax applies the eligibility
c test and pays the claim after the income tax credits.
      pcred=0d0
c K.S.A. 79-4508 bases the refund on accrued homestead tax.
      if(law.eq.1977.or.law.eq.1978) then                                       
        if(law.eq.1977) then                                                    
           bound=8150.                                                          
        else                                                                    
           bound=9200.                                                          
        endif                                                                   
        if(d(159).le.bound) then                                             
         pr1=d51+.12*d(160)
         if(d(159).le.3400.) then                                            
            pcred = pr1                                                         
         else if(d(159).gt.3400) then                                        
            if(d(159).le.4200.) then                                         
               claw =max(0.0d0,(d(159)-3400.)*.02)                           
            else if(d(159).gt.4200.and.d(159).le.4600.)then               
               claw = 16.+ max(0.0d0,(d(159)-4200)*.04)                      
            else                                                                
               claw = 32.+ max(0.0d0,(d(159)-4600)*.045)                     
            endif                                                               
            pcred=max(0.0d0,min(395.0d0,pr1-claw))                              
c            if(pcred.lt.5.) pcred=0.                                           
         endif
        endif                                                                   
c formulas interpolate the table in the booklet                                 
      else if(law.ge.1979.and.law.le.1988.and.d(159).le.12800.)then          
         pr1=d51+.15*d(160)
         if(d(159).le.3400.) then                                            
            pcred = pr1                                                         
         else if(d(159).gt.3400) then                                        
            if(d(159).le.3500.) then                                         
               claw =max(0.0d0,(d(159)-3400.)*.01)                           
            else if(d(159).gt.3500.and.d(159).le.4000.)then               
               claw = 1. + max(0.0d0,(d(159)-3500.)*.02)                     
            else if(d(159).gt.4000.and.d(159).le.4600.)  then             
               claw = 11.+ max(0.0d0,(d(159)-4000.)*.03)                     
            else if(d(159).gt.4600.and.d(159).le.8600.)  then             
               claw = 29.+ max(0.0d0,(d(159)-4600.)*.04)                     
            else                                                                
               claw = 189.+ max(0.0d0,(d(159)-8600.)*.05)                    
            endif            
c            pcred=max(0.0d0,min(395.0d0,int(pr1/5)*5.)-claw)                   
c using int doesn't give us a monotone function                                 
            pcred=max(0.0d0,min(395.0d0,pr1)-claw)                              
c            if(pcred.lt.5.) pcred=0.                                           
         endif                                                                  
      else if(law.ge.1989.and.law.le.1994.and.d(159).le.15000.)then          
         pr1=d51+.15*d(160)
         if(d(159).le.3400.) then                                            
            pcred = pr1                                                         
         else if(d(159).gt.3400) then                                        
            if(d(159).le.4200.) then                                         
               claw =max(0.0d0,(d(159)-3400.)*.02)                           
            else if(d(159).gt.4200.and.d(159).le.4600.)  then             
               claw = 16.+ max(0.0d0,(d(159)-4200)*.04)                      
            else                                                                
               claw = 32.+ max(0.0d0,(d(159)-4600)*.045)                     
            endif                                                               
c            pcred=max(0.0d0,min(490.0d0,int(pr1/10)*10.)-claw)                 
            pcred=max(0.0d0,min(490.0d0,pr1)-claw)                              
c            if(pcred.lt.5.) pcred=0.                                           
         endif                  
      else if(in(law,1995,1996)) then
c Remove the rate dividend before rounding household income.
         rawhy=d(159)-armill(d)
         hycent=wcent(rawhy,d)
c K.S.A. 79-4502(a) started from adjusted gross income, so losses
c count as far as AGI takes them. 1997 Session Laws, ch. 41,
c sec. 15 left them out only for claims from October 16, 1997.
c The department also counted the EIC. hycent stays as it is for
c the food refund below.
         rawhy=cleanfagi(d,c)-d(22)-c(79)+d(91)+d(41)+c(59)
         hhy=wcent(rawhy,d)
         if(int(extnd(88)).gt.0) hhy=wdollar(rawhy,d)
         pr1=.15d0*d(160)
         pr1=pr1+d51
c K.S.A. 79-4509 caps the combined claim before the reduction.
c 1997 Session Laws, ch. 41, sec. 17 prints the 1979-96 schedule.
         if(hhy.le.3500d0) then
            claw=.01d0*max(0d0,hhy-3000d0)
         else if(hhy.le.4000d0) then
            claw=5d0+.02d0*(hhy-3500d0)
         else if(hhy.le.4500d0) then
            claw=15d0+.03d0*(hhy-4000d0)
         else if(hhy.le.7000d0) then
            claw=30d0+.04d0*(hhy-4500d0)
         else
            claw=130d0+.045d0*(hhy-7000d0)
         endif
c No refund with more than $17,200 of household income.
         if(hhy.le.17200d0) pcred=max(0d0,min(600d0,pr1)-claw)
c Send half cents up at output without losing the rate slope.
         if(pcred.gt.0d0) pcred=rndup(pcred)
c Kansas paid no claim under $5, and K.S.A. 79-4508 took claims to
c the nearest dollar, so $4.50 is $5. The refund itself keeps cents.
         if(anint(pcred).lt.5d0) pcred=0d0
      else if(in(law,1997,2004)) then
         ptax=d51
         ptax=min(600d0,ptax+.2d0*d(160))
c K.S.A. 79-4502(a), 1997 ch. 41 sec. 15. Exclude net losses
c after offsetting household profits. hhincome already floors
c partnerships and S corporations. Food uses this income in 1997.
         profit=d(17)+d(79)+max(0d0,sum(d(211:215)))
         rawhy=d(159)-min(0d0,profit)
c CSV income includes the dividend mill even for claimed filers.
         if(.not.ispuf) rawhy=rawhy-.001d0
         if(int(extnd(88)).gt.0) then
            hycent=wdollar(rawhy,d)
         else
            hycent=wcent(rawhy,d)
         endif
         if(hycent.le.prop(law)-1d0)
     &      pcred=ptax*tablki(hom98,23,hycent,d)
      else if(law.ge.2021) then
         pcred=safesr(d,c,law)
      endif
c Kansas food sales tax refund
      fd=0.                                                                     
      if(law.le.1985) then                                                      
       if(d(159).le.10000.)                                                  
     &      fd=20.*twn(d(9)+d(10),0.0d0,d(7)+d(8))                  
      else if(law.ge.1986.and.law.le.1997) then                                 
c K.S.A. 79-3633 and 79-3635 before the 1998 changes (secs. 32-33).
c https://kslegislature.gov/historical_data/sessionlaws/1998/
c 1998_O_SessionLaws_Chapter130.html
c Use age 55 by year-end per 79-3633(d). Only blindness is
c modeled for disability. K-40H lines 16-19 pay the full food
c refund even when the household owes no income tax.
c https://kslegislature.gov/historical_data/minutes/1998/
c 1998_S_Min_ATX_0203.pdf#page=9
         gcred=0d0
         if(max(d(205),d(206)).ge.55d0.or.d(10).gt.0d0.or.
     &      ndeplt(18,d).gt.0) then
c Count the filer even if claimed elsewhere. Drop the .001 dividend
c from household income when testing the inclusive $13,000 ceiling.
            others=txp+d(8)-1d0
            if(in(law,1995,1997)) then
               hhy=hycent
            else
               hhy=wcent(d(159),d)
            endif
            if(hhy.lt.5000d0) then
               gcred=40d0+30d0*others
            else if(hhy.lt.10000d0) then
               gcred=30d0+25d0*others
            else if(hhy.le.13000d0) then
               gcred=20d0+15d0*others
            endif
         endif
      else if(in(law,1998,2024)) then              
c kstax decides who qualifies. Through 2012 every Kansas exemption
c counts, and the limits apply to Kansas income (1998 ch. 130,
c sec. 32) to the cent, or in whole-dollar lines with option 88.
         if(law.le.2012) then
            full=fagi-d(22)
            tested=wcent(agi,d)
            if(int(extnd(88)).gt.0)
     &         tested=wdollar(full,d)-wdollar(full-agi,d)
c A filer claimed by someone else counts too (see kstax).
            people=exemps
            if(d(105).gt.0d0) people=foodex
            if(foodex.gt.0d0) then
               if(tested.le.agimax(law)) then
                  fd=foodlo(law)*people
               else if(tested.le.2*agimax(law)) then
                  fd = food(law)*people
               endif
            endif
         else
            if(tested.le.agimax(law)) fd=food(law)*foodex
         endif
      endif
c Earned Income Credit  - new in 1998                                           
c Kansas allows a State Earned Income Credit based on                           
c a percentage of the federal EIC                                               

      earncr = 0.
      if(law.ge.1998) earncr = eicr(law) * c(59)
c K-40 payments through 2012 include both credits in full.
      if(in(law,1998,2012)) then
         credit=min(statax,chcr+encred)+earncr+fd
         statax=statax-credit
         rebate=0d0
         return
      endif
      if(earncr.gt.0) then 	
         x4=earncr-(taxbc-min(taxbc,chcr))
         if(x4.ge.0) then 
            eicno=taxbc-chcr
            eicref=x4
         else
            eicno=earncr
            eicref=0
         endif
      else
         x4=0
         eicno=0
         eicref=0
      endif
      credno=min(statax,chcr+encred+fd+eicno)
      if(in(law,1986,1997).and.gcred.gt.0d0) then
         credit=credno+gcred
         statax=statax-credit
      else if(law.le.2012) then
         statax = statax-credno
      else if(law.ge.2013) then
        statax = statax-credno-eicref
         credit=credno+eicref
      endif
      rebate=0.d0                                                                          
      return                                                                    
      end                                                                       
      subroutine kstax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/data51/d51
c Exemptions for the food credit, zero if nobody qualifies. From
c 2013 the filer must be 55 all year (K.S.A. 79-32,271(c)). The
c K-40 asks for a child under 18 who lived there all year, so a
c baby (age under 1) doesn't qualify the household.
      foodex=0d0
c Exemptions on the federal return. A filer claimed by someone else
c has none for dependents from 2005 (IRC 152(b)(1)). For 2024 and
c 2025 c(68) still counts them.
      fedex=c(68)
      if(d(105).gt.0d0.and.d(101).ge.2005d0) fedex=0d0
      if(law.ge.1998.and.law.le.2024) then
         minage=55
         if(law.ge.2013) minage=56
         kids=ndeplt(18,d)
         nadult=int(d(8))-kids
c A missing age is no proof that a dependent is an adult. With depx
c alone every dependent counts as a child, as elsewhere.
         if(agevars) nadult=count(d(243:252).ge.18d0)
         kids=kids-count(d(243:252).gt.0d0.and.d(243:252).lt.1d0)
c The child must also be claimed on the federal return.
         if(d(105).gt.0d0.and.d(101).ge.2005d0) then
            nadult=0
            kids=0
         endif
c Through 2012 a household is the claimant and all others for whom
c an exemption is claimed (1998 ch. 130, sec. 32). Federal returns
c from 1987 give a filer claimed by someone else no exemption.
         people=fedex
         if(law.le.2012.and.d(105).gt.0d0.and.d(101).ge.1987d0)
     &      people=people+1d0
         if(max(d(205),d(206)).ge.minage.or.d(10).gt.0d0.or.
     &      kids.gt.0) foodex=people
c 79-32,271(d) counts no dependent of 18 or older.
         if(law.ge.2013) foodex=max(0d0,foodex-nadult)
      endif

      if(law.le.2022) then
         call kstax77(d,c,statax,law,fedex,foodex)
      else
         call kstax23(d,c,statax,law,fedex,foodex)
      endif

c K.S.A. 79-4502(e), K-40H lines 1-3. Either spouse may qualify.
c Age 55 all year means 56 at year-end (60 all year in 1977).
c A child must be under 18 all year and born before January 1.
c Counts alone cannot distinguish infants. The CSV has no
c disability or survivor status.
      minage=55+max(0,1982-law)
      if(int(max(d(205),d(206))).le.minage.and.d(10).eq.0d0) then
         infants=count(d(243:252).gt.0d0.and.d(243:252).lt.1d0)
         if(law.eq.1977.or.ndeplt(18,d).le.infants) then
            pcred=0d0
            return
         endif
      endif
c Only one claim per household. Compare K-40H with the K-40PT
c already calculated for 2021 onward, as Kansas WebFile does.
      if(law.ge.2005) then
         call kshome(d,c,law,refund)
         pcred=max(pcred,refund)
      endif
c K.S.A. 79-4504. Pay the full claim, even with no tax due.
c Report it once in v37 and in total credits, leaving taxbc
c and the separate food sales tax refund (gcred) intact.
      if(pcred.gt.0d0) then
         statax=statax-pcred
         credit=taxbc-statax
      endif
      end

      double precision function safesr(d,c,law)
c Kansas K-40PT lines 3-12. Either spouse must be 65 all year.
      implicit double precision(a-h,o-z)
      double precision kshinc
      dimension d(255),c(255),upper(2021:2025)
      common/data51/d51
      common /psubr/ dummy(13),extnd(0:100)
      data upper/20900,22000,23700,24500,25380/
      safesr=0d0
      if(max(d(205),d(206)).lt.66d0.or.d51.le.0d0) return
c Household income is K-40H's, with all of Social Security.
      if(dnint(100d0*kshinc(d,c,law,1d0)).gt.100d0*upper(law)) return
      safesr=.75d0*d51
      if(int(extnd(88)).eq.1) safesr=dnint(.75d0*dnint(d51))
      end

      double precision function kshinc(d,c,law,share)
c Kansas household income of K-40H and K-40PT, lines 4-9. They
c count a different share of Social Security.
c Start before the 2013-16 Kansas business exclusions.
c Restore net capital and operating losses allowed in federal AGI
c and any excluded unemployment. Replace taxable SS with the
c form's share. Use this year's federal EIC for the amount received.
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      logical whole,isexe,agevars,depvars,ispuf,la_base_nonfiler
      logical nofile
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/comexe/isexe,agevars,depvars,ispuf
      whole=int(extnd(88)).eq.1
      business=c(239)+c(226)+min(0d0,c(151))
      if(law.ge.2021.and.law.le.2025) then
c K-40H and K-40PT, lines 4-5. Keep losses separate from
c royalties and other gains. Form 461 already restored c(226).
         business=min(0d0,d(17)-d(216))+min(0d0,d(216))
     &           +sum(min(0d0,d(211:212)))+sum(min(0d0,d(214:215)))
     &           +c(226)
         if(extnd(86).gt.0d0) then
            business=business+min(0d0,d(142))
         else
            business=business+min(0d0,d(213))+sum(min(0d0,d(74:79)))
     &              +min(0d0,c(151))
         endif
      endif
      base=c(2)-d(22)-c(79)-min(0d0,c(6))-min(0d0,business)
c Remove the .001 CSV dividend in the same dollars as federal
c AGI. Keep the full marginal increment even in projected years.
      iyr=int(d(101))
      if(.not.ispuf.and.c(4).ne.0d0.and.iyr.ge.1987.and.
     &   iyr.ne.2001.and.iyr.ne.2002) then
         offset=.001d0
         lawst=iyr+int(extnd(79))
         if(lawst.gt.law) then
            if(int(extnd(21)).gt.1) lawst=int(extnd(21))
            offset=offset*xndxa(law)/xndxa(lawst)
         endif
         base=base-offset
      endif
      exemptui=d(82)-c(78)
      ss=d(91)
      aid=d(41)
      eic=c(59)
      if(whole) then
c K-40 instructions: a resident files if required federally or
c if Kansas AGI exceeds the standard deduction plus exemptions.
         nofile=.false.
         if(law.ge.2021.and.law.le.2025.and.
     &      dnint(100d0*agi).le.dnint(100d0*(stded+exemp)))
     &      nofile=la_base_nonfiler(d,c,law)
         if(nofile) then
c K-40H and K-40PT lines 4, 5 and 7 without a K-40. Restore
c adjustments before splitting off wages and pensions. Positive
c nonprop stays with interest, dividends and other taxable income.
            wages=d(11)
            pension=d(20)+d(72)
            other=base+c(17)-min(0d0,d(21))-wages-pension
            base=dnint(max(0d0,rndup(wages)))+dnint(max(0d0,pension))
     &          +dnint(max(0d0,dnint(100d0*other)/100d0))
         else
            base=dnint(dnint(100d0*base)/100d0)
         endif
c The dividend offset can also depress a half-dollar EIC.
         eic=dnint(dnint(100d0*eic)/100d0)
         exemptui=dnint(exemptui)
         ss=dnint(ss)
         aid=dnint(aid)
      endif
      ss=share*ss
      if(whole) ss=dnint(ss)
      kshinc=max(0d0,base)+eic+exemptui+ss+aid
      end

      subroutine kshome(d,c,law,refund)
c Kansas K-40H. Annual forms and assumptions in doc/ks-homestead.md.
      implicit double precision(a-h,o-z)
      common/data51/d51
      common /psubr/ dummy(13),extnd(0:100)
      double precision kshinc
      dimension d(255),c(255),upper(2005:2025)
      logical whole
c Line 10, inclusive. Each row starts a five-year period.
      data upper/
     & 27000,28000,29100,29700,31300,
     & 30800,31200,32400,32900,33400,
     & 34000,34100,34450,35000,35700,
     & 36300,36600,37750,40500,42600,
     & 43389/
      refund=0d0
      whole=int(extnd(88)).eq.1
c Lines 11-13. Assume qualifying occupied property, appraised
c at most $350,000 from 2007. Use tax before itemization trials.
      paid=d51
      rent=0d0
      if(law.le.2012) rent=d(160)
      if(whole) then
         paid=dnint(paid)
         rent=dnint(rent)
      endif
      rent=rent*merge(.20d0,.15d0,law.lt.2007)
      if(whole) rent=dnint(rent)
      paid=min(paid+rent,merge(600d0,700d0,law.lt.2007))
      if(paid.le.0d0) return

c Lines 4-9. Half of Social Security counts from 2007.
      hhy=kshinc(d,c,law,merge(.5d0,1d0,law.ge.2007))
c Compare the combined amount in cents. The sum of several
c fractional amounts can land just above the inclusive limit.
      if(dnint(100d0*hhy).gt.100d0*upper(law)) return

c Lines 14-15, K.S.A. 79-4508. ceil interpolates by default and
c counts each started $1,000 under option 88. The first reduction
c changed from 12 points to 4 in 2006 (2006 ch. 205, sec. 13).
      if(law.eq.2005) then
         steps=ceil(max(0d0,hhy-3000d0)/1000d0)
         pct=max(0d0,100d0-12d0*min(1d0,steps)
     &                      -4d0*max(0d0,steps-1d0))
      else
         steps=ceil(max(0d0,hhy-6000d0)/1000d0)
         pct=max(5d0,100d0-4d0*min(10d0,steps)
     &                     -5d0*max(0d0,steps-10d0))
      endif
      refund=paid*pct/100d0
      if(whole) refund=dnint(refund)
      if(refund.lt.5d0) refund=0d0
      end

c K-40 line 4 for the whole-dollar limit only. Schedule A (or
c Schedule S through 2017) totals the printed expense lines.
      double precision function ksded(d,c,law,stded,share,fagi)
      implicit double precision(a-h,o-z)
      double precision fagi,ksitems
      dimension d(255),c(255)
      ksded=wdollar(stded,d)
      if(law.le.2020.and.c(26).le.0d0) return
      ksitems=0d0
      if(law.ge.2021) then
         bills=wdollar(sum(d(47:49)),d)
         flooramt=wdollar(.075d0*max(0d0,wdollar(fagi,d)),d)
         ksitems=max(0d0,bills-flooramt)
      else if(law.ge.2018) then
         ksitems=wdollar(c(20),d)
      endif
      ksitems=ksitems+wdollar(d(51),d)
      ksitems=ksitems+wdollar(d(54),d)
      ksitems=ksitems+wdollar(d(56),d)
      cash=min(c(21),c(23))
      gifts=wdollar(cash,d)+wdollar(c(23)-cash,d)
      if(law.ge.2021) gifts=gifts-wdollar(max(0d0,c(235)),d)
      ksded=max(ksded,wdollar(share*ksitems,d)+gifts)
      end

      subroutine kstax23(d,c,statax,law,fedex,foodex)
c 2024 values from https://klrd.gov/2024/06/18/summary-of-special-session-sb-1/
      implicit double precision (A-H,O-Z)          
      parameter(last=2025,las=1)                             
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension tab18(2,3)          
      dimension tab24(2,2,2,2024:last)
      dimension d(255),c(255)                
      dimension aifstd(2023:last)            
      double precision fedded,fedtax                                            
      integer sep                                                               
      logical in
      double precision ksded
      data aifstd/1.0d0,1.03d0,1.03/

      data tab18/ 15000.0d0, 3.1d0, 30000.0d0, 5.25d0, 1.e20, 5.7d0/            

c  tab24(limeinxyz,incomebracket,filetype,year)
      data tab24/ 
     4 23000d0,5.2d0,1d20,5.58d0,46000d0,5.2d0,1d20,5.58d0,
     5 23000d0,5.2d0,1d20,5.58d0,46000d0,5.2d0,1d20,5.58d0/

      rt=0.                                                                     
      mst = int(d(2))                                                        
      txp = 1                                                                   
      if(mst.eq.2) txp = 2                                                      
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      agi=c(2)-d(22)
c K-40 line 7. Exclude the dividend marker before rounding
c fractional cents from Schedule SE. Line 2 removes taxable SS.
      if(law.eq.2023) agi=agi-agimill(int(d(101)))
c K-40 line 1 against the inclusive limits, as in kstax77.
      tested=wcent(cleanfagi(d,c),d)
      if(int(extnd(88)).gt.0) tested=wdollar(cleanfagi(d,c),d)
      if(law.eq.2023.and.tested.le.75000d0) then
         agi=agi-c(79)
      elseif(law.ge.2024) then
         agi=agi-c(79) 
      endif

c Standard Deduction                                                            
      stded = aifstd(law)*filing(mst,3500.,8000.,6000.,4000.)
      nxstd = int(d(9)+d(10))                                           
      xstd = nxstd*sorm(mst,850.0d0,700.0d0)                                  
      stded = stded+xstd                                                      

c Itemized Deductions                                                           
c if you did not itemize your deductions on your federal return,                
c you must take the stded on your Kansas return(through 2020)                   
c Kansas Schedule A, line 2: federal AGI, not Kansas's.
      edical = max(0.d0,d(47)+d(48)+d(49)-.075d0*max(0d0,c(2)))
      own=d(51)+d(54)+d(56)
      xitded = edical + own+c(23)
      if(c(235).gt.0d0) xitded=max(0d0,xitded-c(235))
      deduc=max(stded,xitded)                                                   

c Exemptions                                                                    
      if(law.le.2023) then
         exemps = fedex
         if(mst.eq.4.or.mst.eq.7) exemps = exemps+1                                
         exemp = exemps*2250
      elseif(law.ge.2024) then
c K.S.A. 79-32,121 gives each filer $9,160 even if claimed.
c The $2,320 needs a dependent claimed on the federal return.
         exemp=9160d0*txp
         if(d(105).le.0d0.or.d(101).lt.2005d0)
     &      exemp=exemp+2320d0*d(8)
         if(mst.eq.4.or.mst.eq.7) exemp=exemp+2320d0                                
      endif                                                   
c Taxable Income                                                                
      taxinc=max(0.0d0,agi-deduc-exemp)

c Calculation of Tax                                                            
      if(law.eq.2023) then                                                 
         call look(tab18,taxinc,3,n,statax,1.0d00,-d(2),rt,d)
c K.S.A. 79-32,110(e) includes $2,500 ($5,000 joint).
c Keep the continuous tax base. Only line 7 tests whole dollars.
         taxed=dnint(100d0*taxinc)/100d0
         fedinc=cleanfagi(d,c)
         if(int(extnd(88)).gt.0) then
            taxed=wdollar(fedinc,d)
            taxed=taxed-wdollar(d(22),d)
            if(tested.le.75000d0) then
               ssline=c(79)+(fedinc-(c(2)-agimill(int(d(101)))))
               taxed=taxed-wdollar(ssline,d)
            endif
            taxed=taxed-ksded(d,c,law,stded,1d0,fedinc)-exemp
         endif
         if(taxed.le.2500d0*txp) statax=0d0
      elseif(law.ge.2024) then 
         id7=max(1d0,d(7))
         call look(tab24(1,1,id7,law),taxinc,2,n,statax,1d0,0d0,rt,d)                          
      endif                                                                     
      taxbc=statax

c Credits                                                                       

c child care credit                                                             
      chcr = 0.d0                                                               
      chcare = c(53)
      if(law.eq.2023) then
         chcr=.25d0*chcare
      elseif(law.ge.2024) then
         chcr=.5d0*chcare                                                      
      endif                                                                     

c kstax compares this SAFESR amount with the K-40H claim.
      pcred=safesr(d,c,law)

c Kansas food sales tax refund                                                  
      fd=0.                                                                     
      if(law.le.2024) then              
         if(tested.le.30615d0) fd=125d0*foodex
      endif

c Earned Income Credit 
c partial refundability of eic is gotten wrong.

      earncr = .17*c(59)

c KS EITC is only partially refundable in 2013+
c KS Food Sales Tax Credit is non-refundable in 2013+
      xnoref_eitc = min(earncr, max(0.d0, statax - chcr))
      ref_eitc = earncr - xnoref_eitc
      statax = max(0.d0, statax - chcr - xnoref_eitc - fd)
      statax = statax - ref_eitc
c Report only the credits used, including any refundable EIC.
      credit=taxbc-statax
      rebate=0.d0                                                                          
      return                                                                    
      end                                                                       
