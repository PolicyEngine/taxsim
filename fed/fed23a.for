c   ****************************************************************************
c   copied from fed22d.for on 09.12.2022                                                                            
c   2018 NEW Tax law (Trump)             !!   setax = comnew(175)  !!           
c   FEDERAL TAX LAW  1960 to 2023           do not rename c150 (Inna 09.07.2016)
c   Modified 06/10/2022  extnd(91)          National Bureau of Economic Research
c   use extnd if you need :25 through 36,62, and 67 (10.01.2022)                
c   12/16/2019 updates for Social Security maximum tax earnings                 
c   03/27/2020 updates for qbi (d211) and sstb (d212)                           
c   01/11/2021 recovery credit (EEPE1 & EEPE2)                                  
c   01/12/2021 2021 tax actual numbers                                          
c   02/04/2021 cash contributions updates for CARES                             
c   03/23/2021 unemployment income exclusion update for 2020                    
c   04/15/2021 < $150k AGI limit for the unemployment compensation exclusion    
c   04/21/2021 exact amounts for QBID phaseouts for 2019(including separate retu
c   05/20/2021 additional part of non-refundable 2021 CTC                       
c   11/14/2021 data(216) se income of Secondary Taxpayer, data(17) total se inco
c   11/18/2021 2022 actual numbers https://taxfoundation.org/2022-tax-brackets/ 
c   11/19/2021 2021 disqualified invest income is up to $10000(from $3650 in 202
c   01/20/2022 2021 Recovery Rebate Credit                                      
c   09/12/2022 2014+ Premium Tax Credit
c   11/22/2022 2023 actual numbers https://taxfoundation.org/2023-tax-brackets/
c   ****************************************************************************
c                                                                               
      subroutine nlaw(data,lawyr)                                               
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension data(255)                                                       
      integer lawyr                                                             
      do 1 i=1,255                                                              
      comnew(i)=0.                                                              
1     continue                                                                  
      call sstax(data,lawyr)                                                    
      if (lawyr.lt.1960.or.lawyr.gt.2023) then                                  
         write (*,*) 'LAWYR ',lawyr,'  must be in range [1960 .. 2023]'            
        stop 666                                                                
      endif                                                                     
      mstat = int(data(2))                                                           
      if (mstat.lt.1.or.mstat.gt.7) then                                        
        write(*,*) 'Marital Status must be in range [1..7] '                      
        write(*,*) 'Year',data(103),' Value',mstat,' Record',data(100)           
      continue                                                                  
      endif                                                                     
c      data(3) = 1.                                                             
c      if(mstat.eq.3.or.mstat.eq.6) data(3) = 2.                                
      i = int(extnd(49))                                                             
      if(i.gt.0) then                                                           
        datai = data(i)                                                         
        data(i) = 0.                                                            
      endif                                                                     
      if (lawyr.le.1976) call law60(data,lawyr)                                 
      if (lawyr.ge.1977.and.lawyr.le.1986) call law79(data,lawyr)               
      if (lawyr.ge.1987.and.lawyr.le.2023) call law87(data,lawyr)               
      if(int(comnew(29)).eq.0) comnew(100)=0.                                       
      if(i.gt.0) data(i) = datai                                                
c                                                                               
      return                                                                    
      end                                                                       
c                                                                               
c    ******************************************************************         
c      Payroll Tax Calculator for tax Years 1960 to 2013                        
c      Share of husband/wives wages gotten from data(201)                       
c      Payroll tax value returned by comnew(75)                                 
c      Employer contributions are fully borne by employee                       
c    *******************************************************************        
      subroutine sstax(data,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      integer sepret                                                            
      dimension data(255)                                                       
      dimension himax(1960:2023),trate(1960:2023)                               
      dimension hrate(1960:2023),strate(1960:2023),shrate(1960:2023)            
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /xndxac/ xndxa(1981:2023)                                          
      common /ssmaxa/ ssmax(1960:2029)                                          
      common /newshr/ comnew(255)                                               
      common /ssa/                                                              
     &fica,fica1,fica2,oas,oas1, oas2,oasw1,oasw2,oasb1,oasb2,                  
     1c11,c12,hi,hi1,hi2, hiw1,hiw2,hib1,hib2,earn,                             
     2earn1,earn2,smax,hmax,wages, wage1,wage2,owrate,obrate,hwrate,            
     3hbrate                                                                    
                                                                                
      data himax/                                                               
     6   4800.,   4800.,   4800.,   4800.,   4800.,                             
     6   4800.,   6600.,   6600.,   7800.,   7800.,                             
     7   7800.,   7800.,   9000.,  10800.,  13200.,                             
     7  14100.,  15300.,  16500.,  17700.,  22900.,                             
     8  25900.,  29700.,  32400.,  35700.,  37800.,                             
     8  39600.,  42000.,  43800.,  45000.,  48000.,                             
     9  51300., 125000., 130200., 135000.,   9e10 ,                             
     9   9e10 ,   9e10 ,   9e10 ,   9e10 ,   9e10 ,                             
     &   9e10 ,   9e10 ,   9e10 , 21* 9e10/                                     
c                                                                               
c  trate is the total tax rate (OASDI plus HI)                                  
c  hrate is the HI rate                                                         
c  note that in 1984, employer contribution was only 6.7%                       
c                                                                               
      data trate/                                                               
     6  .03000, .03000, .03125, .03625, .03625,                                 
     6  .03625, .04200, .04400, .04400, .04800,                                 
     7  .04800, .05200, .05200, .05850, .05850,                                 
     7  .05850, .05850, .05850, .06050, .06130,                                 
     8  .06130, .06650, .06700, .06700, .07000,                                 
     8  .07050, .07150, .07150, .07510, .07510,                                 
     9  .07650, .07650, .07650, .07650, .07650,                                 
     9  .07650, .07650, .07650, .07650, .07650,                                 
     &  .07650, .07650, .07650, 8*.07650,2*.06650,                              
     & 11*.07650 /                                                              
      data hrate/                                                               
     6  .00000, .00000, .00000, .00000, .00000,                                 
     6  .00000, .00350, .00500, .00600, .00600,                                 
     7  .00600, .00600, .00600, .01000, .00900,                                 
     7  .00900, .00900, .00900, .01000, .01050,                                 
     8  .01050, .01300, .01300, .01300, .01300,                                 
     8  .01350, .01450, .01450, .01450, .01450,                                 
     9  .01450, .01450, .01450, .01450, .01450,                                 
     9  .01450, .01450, .01450, .01450, .01450,                                 
     &  .01450, .01450, .01450, 21*.01450/                                      
c                                                                               
c  Self Employment rates, strate is total tax rate, shrate is HI rate           
c  in 1984-1989, there was a non-refundable credit?                             
c  2.7%(1984), 2.3%(1985) and 2.0%(1986-9)                                      
c                                                                               
      data strate/                                                              
     6 .04500, .04500, .04700, .05400, .05400,                                  
     6 .05400, .06150, .06400, .06400, .06900,                                  
     7 .06900, .07500, .07500, .08000, .07900,                                  
     7 .07900, .07900, .07900, .08100, .08100,                                  
     8 .08100, .09300, .09350, .09350, .11300,                                  
     8 .11800, .12300, .12300, .13020, .13020,                                  
     9 .15300, .15300, .15300, .15300, .15300,                                  
     9 .15300, .15300, .15300, .15300, .15300,                                  
     & .15300, .15300, .15300, 8*.15300,2*.14300,                               
     & 11*.15300/                                                               
      data shrate/                                                              
     6  .00000, .00000, .00000, .00000, .00000,                                 
     6  .00000, .00350, .00500, .00600, .00600,                                 
     7  .00600, .00600, .00600, .01000, .00900,                                 
     7  .00900, .00900, .00900, .01000, .01050,                                 
     8  .01050, .01300, .01300, .01300, .02600,                                 
     8  .02700, .02900, .02900, .02900, .02900,                                 
     9  .02900, .02900, .02900, .02900, .02900,                                 
     9  .02900, .02900, .02900, .02900, .02900,                                 
     &  .02900, .02900, .02900, 21*.02900/                                      
c                                                                               
      mstat = int(data(2))                                                           
      sepret = 1                                                                
      if(mstat.eq.3.or.mstat.eq.6) sepret = 2                                   
      wages = data(11)                                                          
      buscom = max(0.0d0,data(17)) + max(0.d0,data(21))                         
      bus = buscom                                                              
     &  + max(0.d0,data(211)) + max(0.d0,data(212))                             
     &  + max(0.d0,data(214)) + max(0.d0,data(215))                             
                                                                                
      if(mstat.ne.2) then                                                       
        wage1 = wages                                                           
        wage2 = 0.                                                              
        bus1 = bus                                                              
        bus2 = 0.                                                               
      else                                                                      
        wage1 = data(85)                                                        
        wage2 = data(86)                                                        
c data(216) - partner's se income/loss                                          
c data(17) - total se income/loss                                               
c sey2 - partner's se income                                                    
c sey1 - taxpayer's se income                                                   
        sey1 = max(0.d0,data(17)-data(216))                                     
        sey2 = max(0.d0,data(216))                                              
c        sey1 = abs(abs(data(17)) - abs(data(216)))                             
c        sey2 = abs(data(216))                                                  
        bus1  = sey1 + max(0.d0,data(211)) + max(0.d0,data(212))                
        bus2  = sey2 + max(0.d0,data(214)) + max(0.d0,data(215))                
      endif                                                                     
      if(lawyr.ge.1990) then                                                    
         bus = .9235*bus                                                        
         bus1 = .9235*bus1                                                      
         bus2 = .9235*bus2                                                      
      endif                                                                     
      earn = bus + wages                                                        
      earn1 = wage1 + bus1                                                      
      earn2 = wage2 + bus2                                                      
                                                                                
      comnew(182) = earn                                                        
c                                                                               
      oas1 = 0.                                                                 
      oas2 = 0.                                                                 
      hi1 = 0.                                                                  
      hi2 = 0.
      oasb1 = 0.
      oasb2 = 0.                 
      hib1 = 0.
      hib2 = 0.

      smax = ssmax(lawyr)                                                       
      if(lawyr.le.2023) then                                                    
        owrate = 2.*(trate(lawyr)-hrate(lawyr))                                 
        obrate = strate(lawyr)-shrate(lawyr)                                    
        hwrate = 2.*hrate(lawyr)                                                
        hbrate = shrate(lawyr)                                                  
        hmax = himax(lawyr)                                                     
      else                                                                      
        owrate = 2.* (trate(2023)-hrate(2023))                                  
        obrate = (strate(2023)-shrate(2023))                                    
        hwrate = 2.*hrate(2023)                                                 
        hbrate = shrate(2023)                                                   
        hmax = himax(2023)*xndxa(lawyr)/xndxa(2023)                             
      endif                                                                     
                                                                                
c                                                                               
      r1o=0.                                                                    
      r1h=0.                                                                    
      r2o=0.                                                                    
      r2h=0.                                                                    
      if (wage1.ge.smax) then                                                   
         oasw1 = owrate*smax                                                    
         oas1 = oasw1                                                           
      elseif (earn1.ge.smax) then                                               
         oasw1 = owrate*wage1                                                   
         oasb1 = obrate*(smax-wage1)                                            
         oas1 = oasw1+oasb1                                                     
      else                                                                      
         oasw1 = owrate*wage1                                                   
         oasb1 = obrate*bus1                                                    
         oas1 = oasw1+oasb1                                                     
         r1o = owrate                                                           
      endif                                                                     
                                                                                
      if (wage1.ge.hmax) then                                                   
         hiw1 = hwrate*hmax                                                     
         hi1 = hiw1                                                             
      elseif (earn1.ge.hmax) then                                               
         hiw1 = hwrate*wage1                                                    
         hib1 = hbrate*(hmax-wage1)                                             
         hi1 = hiw1+hib1                                                        
      else                                                                      
         hiw1 = hwrate*wage1                                                    
         hib1 = hbrate*bus1                                                     
         r1h = hwrate                                                           
         hi1 = hiw1+hib1                                                        
      endif                                                                     
                                                                                
c                                                                               
      if (wage2.ge.smax) then                                                   
         oasw2 = owrate*smax                                                    
         oas2 = oasw2                                                           
      elseif (earn2.ge.smax) then                                               
         oasw2 = owrate*wage2                                                   
         oasb2 = obrate*(smax-wage2)                                            
         oas2 = oasw2+oasb2                                                     
      else                                                                      
         oasw2 = owrate*wage2                                                   
         oasb2 = obrate*bus2                                                    
         oas2 = oasw2+oasb2                                                     
         r2o = owrate                                                           
      endif                                                                     
      if (wage2.ge.hmax) then                                                   
         hiw2 = hwrate*hmax                                                     
         hi2 = hiw2                                                             
      elseif (earn2.ge.hmax) then                                               
         hiw2 = hwrate*wage2                                                    
         hib2 = hbrate*(hmax-wage2)                                             
         hi2 = hiw2+hib2                                                        
      else                                                                      
         hiw2 = hwrate*wage2                                                    
         hib2 = hbrate*bus2                                                     
         r2h = hwrate                                                           
         hi2 = hiw2+hib2                                                        
      endif                                                                     
c                                                                               
      oas = oas1+oas2                                                           
                                                                                
c Additional Medicare Tax .9% on earned income                                  
      addmtx = 0.                                                               
      if(lawyr.ge.2013) then                                                    
        thres = 200000.d0                                                       
        if(mstat.eq.2.or.sepret.eq.2) thres = 250000.d0/sepret                  
        addmtx = .009*max(0.0d0,wages - thres) +                                
     &  .009*max(0.0d0,bus - max(0.0d0,thres - wages))                          
        if(addmtx.gt.0) then                                                    
             r1h = r1h + .009                                                   
             r2h = r2h + .009                                                   
             hi1 = hi1 + addmtx*(wage1 + bus1)/(wages+bus)                      
             hi2 = hi2 + addmtx*(wage2 + bus2)/(wages+bus)                      
        endif                                                                   
      endif                                                                     
      comnew(180) = addmtx                                                      
      if(comnew(180).gt.0.d0) comnew(185) = .009d0                              
                                                                                
c total SS + Medicare taxes paid by a taxpayer                                  
      ssmed = .5*(oasw2+oasw1+hiw2+hiw1)+oasb2+oasb1+hib2+hib1+addmtx           
      comnew(190) = ssmed                                                       
                                                                                
      hi  = hi1+hi2                                                             
                                                                                
      sur1 = 0.                                                                 
      sur2 = 0.                                                                 
      brk = extnd(37)                                                           
      if(brk.gt.0) then                                                         
         sur1 = owrate*max(0.0d0,earn1-brk)                                     
         sur2 = owrate*max(0.0d0,earn2-brk)                                     
         fica = fica + sur1 + sur2                                              
         if(sur1.gt.0) r1o = owrate                                             
         if(sur2.gt.0) r2o = owrate                                             
      endif                                                                     
      fica1 = oas1+hi1+sur1                                                     
      fica2 = oas2+hi2+sur2                                                     
c      write(0,*) 'oas1+hi1+sur1',oas1,hi1,sur1                                 
c      write(0,*) 'oas2+hi2+sur2',oas2,hi2,sur2                                 
                                                                                
      fica = oas+hi                                                             
      if(fica.le.0) fica = 0.                                                   
      comnew(75)  = fica                                                        
      comnew(148)  = r1o+r1h                                                    
      comnew(149)  = r2o+r2h                                                    
      comnew(150) = 0                                                           
      if(earn.gt.0)                                                             
     & comnew(150) = comnew(148)*earn1/earn + comnew(149)*earn2/earn            
c SE tax calculation based on reported 'wage1','wage2',and 'bus1','bus2'        
c      exwage = max(0.d0,smax-wages)                                            
c      bussst = .124*min(exwage,bus)                                            
c      busmed = .029*bus                                                        
c      setax = bussst + busmed                                                  
      exwag1 = max(0.d0,smax-wage1)                                             
      busss1 = .124*min(exwag1,bus1)                                            
      busmd1 = .029*bus1                                                        
      exwag2 = max(0.d0,smax-wage2)                                             
      busss2 = .124*min(exwag2,bus2)                                            
      busmd2 = .029*bus2                                                        
      busmed = .029*bus                                                         
      if(mstat.eq.2) busmed  = busmd1 + busmd2                                  
      setax = busss1 + busss2 + busmed                                          
c Primary taxpayer Social Security and Medicare taxes                           
      comnew(183) = fica1+busss1+busmd1                                         
c Secondary taxpayer Social Security and Medicare taxes                         
      comnew(184) = fica2+busss2+busmd2                                         
c      write(0,*) 'fica1+busss1+busmd1',fica1,busss1,busmd1                     
c      write(0,*) 'fica2+busss2+busmd2',fica2,busss2,busmd2                     
                                                                                
c Total SE TAXES                                                                
      comnew(175) = setax                                                       
c Self-Employment Income Imputation based on data(43)                           
      if(data(43).gt..153*smax) then                                            
         sey = (data(43) - .124*smax)/(.029*.9235)                              
      else                                                                      
         sey = data(43)/(.153*.9235)                                            
      endif                                                                     
      if(lawyr.eq.2011.or.lawyr.eq.2012) then                                   
        if(data(43).gt..133*smax) then                                          
         sey = (data(43) - .104*smax)/(.029*.9235)                              
       else                                                                     
         sey = data(43)/(.133*.9235)                                            
       endif                                                                    
      endif                                                                     
      comnew(76) = sey                                                          
      return                                                                    
      end                                                                       
c                                                                               
c                                                                               
c    ******************************************************************         
c              1960 to 1979 Law   (1979 law is not used)                        
c    ******************************************************************         
c                                                                               
      subroutine law60(data,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      dimension ebs(1971:1979),ebm(1971:1979),ebh(1971:1979),                   
     & ebsep(1971:1979)                                                         
      dimension eas(1971:1979),eam(1971:1979),eah(1971:1979),                   
     & easep(1971:1979)                                                         
      integer sepret, lawyr                                                     
      double precision kghlim,ira,keogh,ints,iralim,iramax                      
      double precision invest                                                   
      common /newshr/                                                           
     &tax  ,agi,zbr,divall,fullcg, capgn,capded,schede,com09,retlim,            
     1iralim,ira,kghlim,keogh,com15, dislim,adjust,drugs,hins,edical,           
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earned,psinc,com39,com40,         
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,com49,altax,             
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7com71,rate,com73,statax,fica, com76,pretax,untax,ssagi,excess,            
     8chcred,disab,amex,ssa,com85, c86,capinc,c88,c89,bp,                       
     9 c91, c92, c93, c94, c95, c96, c97, c98,almrat,regrat,                    
     &c101,c102,c103,c104,c105,c106,pira,rira,pdical,rdical,                    
     &pchar,rchar,c113,c114,pchild,rchild,peic,reic,palm,ralm,                  
     &c121,c122,c123,c124,c125,c126,c127,c128,c129,c130,                        
     &c131,c132,punemp,runemp,pold,rold,pzbr,rzbr,petax,retax,                  
     &pgen,rgen,c143,c144,c145,c146,c147,c148,c149,c150,                        
     &c151,c152,c153,taxaft,taxnoa,c156,c157,c158,c159,c160,                    
     &c161,c162,c163,c164,c165,c166,c167,c168,c169,c170,                        
     &c171,c172,c173,c174,c175,c176,zbrst,comadd(78)                            
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      data ebs/6*38000.,2*40200.,41500./                                        
      data ebm/6*52000.,2*55200.,60000./                                        
      data ebh/6*38000.,2*40200.,44700./                                        
      data ebsep/8*26000.,28300./                                               
      data eas/8*13290.,13392./                                                 
      data eam/8*18060.,19678./                                                 
      data eah/8*12240.,13961./                                                 
      data easep/8*9030.,9839./                                                 
c  Marital status and sepret                                                    
      mstat = int(data(2))                                                             
      sepret=1                                                                  
      nfile=2                                                                   
      if(mstat.eq.1) then                                                       
        nfile=1                                                                 
      elseif(mstat.eq.3.or.mstat.eq.6) then                                     
        sepret=2                                                                
      elseif(mstat.eq.4.or.mstat.eq.7) then                                     
        nfile=3                                                                 
      endif                                                                     
c   Taxable income                                                              
      div = data(12)                                                            
      divexc = 50.                                                              
      if(mstat.eq.2) divexc = 2*divexc                                          
      if(lawyr.gt.1964) divexc = 2*divexc                                       
      if(data(176)+data(177).gt.0.0d0) then                                     
        divall = max(0.0d0,data(176)+data(177)-divexc)                          
      else                                                                      
        divall = max(0.0d0,data(12)-divexc)                                     
      endif                                                                     
      ints=data(14)                                                             
c  capgn- taxable capital gains and losses  Schedule D                          
      capded = 0.                                                               
      caprat = .6                                                               
      if(lawyr.lt.1978) caprat = .5d0                                           
      if(lawyr.eq.1978) caprat = .167d0*.6d0+.833d0*.5d0                        
      if(lawyr.ge.1978) clslim = -3000.d0/sepret                                
      if(lawyr.eq.1977) clslim = -2000.d0/sepret                                
      if(lawyr.le.1976.and.lawyr.ge.1971) clslim = -1000.d0/sepret              
      if(lawyr.le.1970) clslim = -1000.d0                                       
      fullcg=data(68)+data(70)                                                  
      capgn = fullcg                                                            
      if(fullcg.gt.0.) then                                                     
        if(data(70).gt.0.) then                                                 
          capded=caprat*data(70)                                                
          if(data(68).lt.0.)                                                    
     &       capded= max(0.0d0,fullcg*caprat)                                   
          capgn=fullcg-capded                                                   
        endif                                                                   
      else                                                                      
        if(lawyr.le.1976) then                                                  
           capgn =max(clslim,fullcg)                                            
        else                                                                    
          if(data(70).lt.0.) capgn = 0.5*fullcg                                 
          if((data(68).lt.0).and.(data(70).lt.0.))                              
     &       capgn=.5*data(70)+data(68)                                         
          capgn = max(clslim,capgn)                                             
        endif                                                                   
      endif                                                                     
c schedule e income                                                             
      schede=data(72)+data(73)+data(74)+data(75)+data(77)+data(79)              
c  ti - total income after exclusions                                           
      ti=divall+capgn+schede+data(11)+ints+data(17)+                            
     &(1.-caprat)*data(18)+                                                     
     &data(19)+data(20)+data(21)+data(22)+data(23)+data(24)                     
      earned = data(11)+max(0.0d0,data(17))                                     
      unearn = ti-earned                                                        
c  Adjustments to income 1960-79                                                
      bus=data(17)+data(75)+data(79)+data(21)                                   
      retlim=max(0.0d0,.15*bus)                                                 
c     kghlim=min(retlim,7500.0d0)*data(7)                                       
      kghlim=7500*data(7)                                                       
      keogh=min(data(28),kghlim)                                                
      ira=0.                                                                    
      busnet=0.                                                                 
      iramax=0.                                                                 
      iralim=0.                                                                 
      if(lawyr.ge.1975) then                                                    
        iramax=3000.d0/sepret                                                   
        busnet=max(0.0d0,bus-keogh)                                             
        iralim=min(data(11)+busnet,iramax)                                      
        ira=min(data(29),iralim)                                                
      endif                                                                     
      preagi = divall+capgn+schede+data(11)+ints+data(17)+(1.-caprat)*          
     & data(18)+ data(19)+data(20)+data(21)+data(22)+data(23)+data(24)-         
     &           (ira+data(26)+data(27)+keogh+data(30)-data(62))                
      exagi  = max(0.0d0,preagi - 15000.)                                       
      untax = 0.                                                                
      dislim = max(0.0d0,5200. - exagi)                                         
      disab  = min(dislim,data(25))                                             
      twoded = 0.                                                               
      if (mstat.eq.2.and.lawyr.ge.1982) then                                    
         wife     =  min(data(85),data(86))                                     
         twoded   =  min(3000.0d0,.1*wife)                                      
         if (lawyr.eq.1982) twoded = min(1500.0d0,.05*wife)                     
      endif                                                                     
      adjust=ira+data(25)+data(26)+data(27)+keogh+data(30)+twoded               
      if(lawyr.ge.1977) adjust = adjust + data(62)                              
c   AGI                                                                         
      agi = ti-adjust                                                           
      agix = max(0.0d0,agi)                                                     
c   Schedule A                                                                  
c medical deductions                                                            
      drugs = max(0.0d0,data(48)-.01*agix)                                      
      hins = min(150.0d0,.5*data(47))                                           
      edical = max(0.0d0,drugs+data(49)-.03*agix)                               
      if (lawyr.ge.1977)                                                        
     &edical = max(0.0d0,drugs+data(49)-.03*agix+data(47)-hins)                 
      edical=edical+hins                                                        
c charity                                                                       
      alim50 = .5*agix                                                          
      if(agi.lt.0) then                                                         
        cash = 0.                                                               
        asset = 0.                                                              
      else                                                                      
        if(cash.gt.alim50) then                                                 
          cash = alim50                                                         
          asset = 0.                                                            
        else                                                                    
          unchar = alim50-cash                                                  
          asset = min(asset,alim50,unchar)                                      
          asset = max(0.0d0,asset)                                              
        endif                                                                   
      endif                                                                     
      char = cash + asset                                                       
c  casualty or theft loss                                                       
      cas = data(61)                                                            
c  political contributions                                                      
      if (lawyr.le.1974) then                                                   
          polcon = min(50.0d0,data(65))                                         
          if(mstat.eq.2) polcon =  min(100.0d0,data(65))                        
      else                                                                      
          polcon = min(100.0d0,data(65))                                        
          if(mstat.eq.2) polcon =  min(200.0d0,data(65))                        
      endif                                                                     
      dedint = data(56)+data(57)                                                
      deduc=edical+polcon+char+data(50)+data(51)+data(52)+                      
     &data(53)+data(54)+data(55)+dedint+                                        
     &cas+data(63)+data(66)                                                     
c      if(lawyr.eq.1973.or.lawyr.eq.1975) deduc = deduc+data(62)                
      if(lawyr.le.1976) deduc = deduc+data(62)                                  
      if(lawyr.le.1975) deduc = deduc+data(64)                                  
c zbr for [1977,1979]                                                           
      if(lawyr.eq.1978.or.lawyr.eq.1977) then                                   
        zbr = 2200.d0                                                           
        if(nfile.eq.2) zbr = 3200.d0/sepret                                     
      endif                                                                     
      if (lawyr.eq.1979) then                                                   
        zbr = 2300.d0                                                           
        if(nfile.eq.2) zbr = 3400.d0/sepret                                     
      endif                                                                     
c Exemptions for 1960-1976                                                      
      exemps=data(7)+data(8)+data(9)+data(10)                                   
c      if(mstat.eq.6.and.(lawyr.ge.1969.and.lawyr.le.1971))                      
c     & exemps = exemps + 1                                                      
      if((lawyr.le.1978).and.(lawyr.ge.1972)) then                              
        amex=750.*exemps                                                        
      else if(lawyr.eq.1971) then                                               
        amex=675.*exemps                                                        
      else if(lawyr.eq.1970) then                                               
        amex=625.*exemps                                                        
      else if(lawyr.le.1969) then                                               
        amex=600.*exemps                                                        
      else                                                                      
        amex=1000.*exemps                                                       
      endif                                                                     
      if (lawyr.eq.1976) then                                                   
        if(nfile.eq.2) then                                                     
          zbr=max(min(2800.0d0/sepret,.16d0*agix),2100.0d0/sepret)              
        else                                                                    
          zbr=max(min(2400.0d0,.16*agix),1700.0d0)                              
        endif                                                                   
      elseif (lawyr.eq.1975) then                                               
        if(nfile.eq.2)then                                                      
          zbr=max(min(2600.0d0/sepret,.16*agix),1900.0d0/sepret)                
        else                                                                    
          zbr=max(min(2300.0d0,.16*agix),1600.0d0)                              
        endif                                                                   
      elseif((lawyr.le.1974).and.(lawyr.ge.1972)) then                          
        zbr=max(min(2000.0d0/sepret,.15*agix),1300.0d0/sepret)                  
      elseif (lawyr.eq.1971) then                                               
        zbr=max(min(1500.0d0/sepret,.13*agix),1050.0d0/sepret)                  
      elseif (lawyr.le.1970.and.lawyr.ge.1964) then                             
        zbr=max(min(1000.0d0/sepret,.1*agix),min(1000.0d0/sepret,               
     &     200.d0/sepret+100.*exemps))                                          
      elseif (lawyr.le.1963) then                                               
        zbr=min(1000.0d0/sepret,.1*agix)                                        
      endif                                                                     
c zbrst for state purposes                                                      
      zbrst = zbr                                                               
c  deduc calculated to be the greater of total allowed                          
c  itemized deductions or the standard deduction                                
c  data(4) fixes the itemizer status of the individual for marginal             
c  tax rate calculations if the value is -1 or -2                               
      cded = 0.                                                                 
      excess = 0.                                                               
c      if(data(4).eq.-1.) zbr = 0.                                              
c      if(data(4).eq.-2.) deduc = 0.                                            
      taxy=0.                                                                   
      pzbr=0                                                                    
      if (lawyr.ge.1977) then                                                   
        if (deduc.gt.zbr) then                                                  
          cded=1.                                                               
          excess = deduc - zbr                                                  
        endif                                                                   
        add105 = 0.                                                             
        if (data(105).gt.0..and.unearn.ge.1000.) then                           
c subtract ira so that when ira is limited by earnings, tax be smooth           
           tmp105 = earned - ira                                                
           if (cded.gt.0.) tmp105 = max(tmp105,deduc)                           
           add105 = max(0.0d0,zbr-tmp105)                                       
        endif                                                                   
        yad = agi - deduc + zbr                                                 
        taxy = agi - excess - amex + add105                                     
        if(taxy.lt.0) zbr = max(0.0d0,zbr + taxy)                               
        if(taxy.lt.0.and.zbr.gt.0) pzbr=1                                       
        taxy = max(0.0d0,taxy)                                                  
        taxinc = max(0.0d0, agi - excess - zbr - amex)                          
      else                                                                      
        yad = agi - deduc                                                       
        if (deduc.gt.zbr) then                                                  
          cded = 1.                                                             
          taxinc = max(0.0d0,agi-deduc-amex)                                    
        else                                                                    
          deduc=0.                                                              
          cded=0.                                                               
          taxinc = max(0.0d0,agi-zbr-amex)                                      
        endif                                                                   
      endif                                                                     
c                                                                               
      deducp = deduc                                                            
      dedphs = 0.                                                               
      if(lawyr.le.1970.and.sepret.eq.2) then                                    
         nfile1 = 1                                                             
      else                                                                      
         nfile1 = nfile                                                         
      endif                                                                     
c Don't itemize unless this is a benefit                                        
      if(cded.gt.0.and.taxinc.le.0.and.agi-amex-zbr.le.0) then                  
         cded = 0.                                                              
         deduc= 0.                                                              
         excess =0.                                                             
      endif                                                                     
c  Tax table calls                                                              
      if (lawyr .le. 1963)                                                      
     &    call tax62(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.eq.1964)                                                        
     &    call tax64(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.ge.1965.and.lawyr.le.1970)                                      
     &    call tax70(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.ge.1971.and.lawyr.le.1976)                                      
     &    call tax74(regtax,regrat,nfile1,sepret,taxinc)                        
      if(lawyr.eq.1977.or.lawyr.eq.1978)                                        
     &    call rtax77(regtax,regrat,nfile1,sepret,taxy)                         
      if(lawyr.eq.1979)                                                         
     &    call rtax79(regtax,regrat,nfile1,sepret,taxy)                         
      if(taxinc.eq.0) regrat=0.                                                 
      rgrate   =  regrat*100                                                    
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      garb=0.                                                                   
      garb1=0.                                                                  
      garb2=0.                                                                  
      if (fullcg.gt.0..and.lawyr.le.1978) then                                  
        cg1 = max(taxinc - capded,0.0d0)                                        
        if (lawyr.eq.1977.or.lawyr.eq.1978) then                                
            cg1 = max(taxy - capded,0.0d0)                                      
            call rtax77(cgtx1,garb1,nfile1,sepret,cg1)                          
        else if(lawyr.ge.1971.and.lawyr.le.1976) then                           
            call tax74   (cgtx1,garb1,nfile1,sepret,cg1)                        
        else if(lawyr.ge.1965.and.lawyr.le.1970) then                           
            call tax70   (cgtx1,garb1,nfile1,cg1)                               
        else if(lawyr.eq.1964) then                                             
            call tax64   (cgtx1,garb1,nfile1,cg1)                               
        else                                                                    
            call tax62   (cgtx1,garb1,nfile1,cg1)                               
        endif                                                                   
        cgtx2 = .5*capded                                                       
        cgtx3 = 0.                                                              
        if(min(data(70),data(68)+data(70)).gt.50000.d0/sepret) then             
         if(lawyr.eq.1970) then                                                 
c year 1970                                                                     
          call tax70(xl32,garb,nfile1,max(taxinc,capded))                       
          call tax70(xl33,garb,nfile1,                                          
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = min(max(0.0d0,xl32 - xl33),                                   
     &               .295*max(0.0d0,                                            
     &           min(data(70),data(68)+data(70))-50000.d0/sepret))              
          call tax70(cgtx1,garb1,nfile1,cg1)                                    
          cgtx3 =  .25*50000.d0/sepret                                          
         else if (lawyr.eq.1971) then                                           
c year 1971                                                                     
          call tax74(xl32,garb,nfile1,sepret,max(taxinc,capded))                
          call tax74(xl33,garb,nfile1,sepret,                                   
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = min(max(0.0d0,xl32 - xl33),                                   
     &               .325*max(0.0d0,                                            
     &       min(data(70),data(68)+data(70))-50000.d0/sepret))                  
          call tax74(cgtx1,garb1,nfile1,sepret,cg1)                             
          cgtx3 =  .25*50000.d0/sepret                                          
         else if (lawyr.ge.1972.and.lawyr.le.1975) then                         
c year 1972-1975                                                                
          call tax74(xl32,garb,nfile1,sepret,max(taxinc,capded))                
          call tax74(xl33,garb,nfile1,sepret,                                   
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = max(0.0d0,xl32 - xl33)                                        
          call tax74(cgtx1,garb1,nfile1,sepret,cg1)                             
          cgtx3 =  .25*50000.d0/sepret                                          
         endif                                                                  
        endif                                                                   
        if(lawyr.ge.1976.and.lawyr.le.1978) then                                
c years 1976-1978                                                               
         if(lawyr.ge.1977) then                                                 
c years 1977-1978                                                               
           if (capded * 2..le.50000.d0/sepret) go to 424                        
           call rtax77(cgtx31,garb,nfile1,sepret,taxinc)                        
           call rtax77(cgtx32,garb2,nfile1,sepret,cg1+25000.d0/sepret)          
c  Computation of cgtx3 in Alternative Tax  1975 (Sch.D)                        
         else                                                                   
c years 1976                                                                    
c Refund half tax on sale of principal residence                                
           subd = data(71)                                                      
           cg3  = max(taxinc,capded)                                            
           if (subd.le.50000.d0/sepret) go to 424                               
           subd = 50000.d0/sepret                                               
           call tax74   (cgtx31,garb,nfile1,sepret,cg3)                         
           call tax74   (cgtx32,garb2,nfile1,sepret,cg1+subd*0.5)               
         endif                                                                  
         cgtx2 = max(12500.0d0/sepret,cgtx2)                                    
         cgtx3  = max(0.0d0,cgtx31 - cgtx32)                                    
        endif                                                                   
 424    acgtax = cgtx1 + cgtx2 + cgtx3                                          
      endif                                                                     
c  Preference Income                                                            
      pref = 0.                                                                 
      if (lawyr.le.1978) then                                                   
        exded  = deduc - edical - data(62)-.6*agi                               
        if (exded.gt.agi*.4) exded = agi *.4                                    
        if (exded.lt.0..or.cded.lt.1.) exded = 0.                               
        pref = capded + data(18)+data(81)+data(82)-data(83)+                    
     &         data(84)-data(87)+exded+data(95)                                 
      endif                                                                     
      pref = max(0.0d0,pref)                                                    
      if (lawyr.eq.1979) then                                                   
        prfded = 0.                                                             
        prfddy = 0.                                                             
        prfded = deduc - edical - data(61) - data(50)                           
        prfddy = agi -   edical - data(61) - data(50)                           
        prfddy = max(0.0d0,prfddy)                                              
        exded  = prfded - .6*prfddy                                             
        if (exded.lt.0..or.cded.lt.1.) exded = 0.                               
      endif                                                                     
c  Maximum tax on earned income, data94 is personal service income              
      etax = -1.                                                                
      if (lawyr.le.1979.and.lawyr.ge.1971) then                                 
        if(mstat.eq.1) then                                                     
           ebot = ebs(lawyr)                                                    
           eacc = eas(lawyr)                                                    
        else if(mstat.eq.2.or.mstat.eq.5) then                                  
           ebot = ebm(lawyr)                                                    
           eacc = eam(lawyr)                                                    
        else if(mstat.eq.4.or.mstat.eq.7) then                                  
           ebot = ebh(lawyr)                                                    
           eacc = eah(lawyr)                                                    
        else                                                                    
           ebot = ebsep(lawyr)                                                  
           eacc = easep(lawyr)                                                  
        endif                                                                   
        psinc = earned + max(0.0d0,data(75))+                                   
     &           data(20)+data(72)-data(138)                                    
        if(agi.gt.0) psinc = twn(psinc,0.0d0,agi)                               
        if (sepret.eq.2) go to 444                                              
        if (agi.ne.0.) go to 4422                                               
        eratio = 1.0                                                            
        go to 4424                                                              
 4422   eratio = min(psinc/agi,1.0d0)                                           
        if (agi.le.0.) go to 444                                                
        if (eratio.le.0..or.agi.le.0.) goto 444                                 
 4424   if(lawyr.le.1976) then                                                  
            eti = taxinc*eratio - (max(0.0d0,pref-30000.))                      
            etinc = eti                                                         
        else if(lawyr.ge.1977.and.lawyr.le.1978) then                           
            eti = taxy*eratio-pref                                              
            etinc = eti - zbr                                                   
        else                                                                    
            eti = taxinc*eratio-pref                                            
            etinc = eti                                                         
        endif                                                                   
        etop = eti - ebot                                                       
        if (etop.le.0.) go to 444                                               
        if (lawyr.ge.1971.or.lawyr.le.1976)                                     
     &  call tax74(partax,z,nfile1,sepret,etinc)                                
        if (lawyr.eq.1977.or.lawyr.eq.1978)                                     
     &  call tax77(etinc,sepret,nfile,z,partax)                                 
        if (lawyr.eq.1979) call tax79(etinc,sepret,nfile,z,partax)              
        if(lawyr.ge.1972) etax = regtax - partax + .5*etop +eacc                
        if(lawyr.eq.1971) etax = regtax - partax + .6*etop +eacc                
      endif                                                                     
 444  continue                                                                  
c   Income Averaging 1960-79                                                    
      if (lawyr.lt.1965)  go to 462                                             
      if (data(96).lt.0.) go to 462                                             
      avrinc = taxinc - .3*data(96)                                             
      if (avrinc.lt.3000.) go to 462                                            
c    Income Averaging  1965 - 1970 only                                         
      if (lawyr.ge.1965.and.lawyr.le.1970) then                                 
        call tax70(atax1,arate1,nfile1,.3*data(96)+.2*avrinc)                   
        call tax70(atax2,arate2,nfile1,.3*data(96))                             
      endif                                                                     
c  Income Averaging 1971 - 1976 only                                            
      if (lawyr.ge.1971.and.lawyr.le.1976) then                                 
        call tax74(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)            
        call tax74(atax2,arate2,nfile1,sepret,.3*data(96))                      
      endif                                                                     
c  Income Averaging 1977 - 1978 only                                            
      if (lawyr.ge.1977.and.lawyr.le.1978) then                                 
        call rtax77(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)           
        call rtax77(atax2,arate2,nfile1,sepret,.3*data(96))                     
      endif                                                                     
c  Income Averaging 1979 only                                                   
      if (lawyr.eq.1979) then                                                   
        call rtax79(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)           
        call rtax79(atax2,arate2,nfile1,sepret,.3*data(96))                     
      endif                                                                     
c                                                                               
      avrtax = 4.*(atax1 - atax2) + atax1                                       
      go to 464                                                                 
 462  avrtax = -1.                                                              
 464  continue                                                                  
c  Combine alternative tax                                                      
c        calt = 0 regtax                                                        
c             = 1 alternative tax on gains                                      
c             = 2 maximum tax                                                   
c             = 3 (1) and (2)                                                   
c             = 4 average tax                                                   
      altax  = regtax                                                           
      calt   = 0.                                                               
      acgsav = 0.                                                               
      if(acgtax.gt.0) then                                                      
        acgsav  =  max(0.0d0,regtax-acgtax)                                     
        altax = regtax-acgsav                                                   
        calt    = 1.                                                            
      endif                                                                     
      if (etax.gt.0) then                                                       
        if (etax.lt.altax) then                                                 
            altax = etax                                                        
            calt  = 2.                                                          
        endif                                                                   
        if (etax.lt.regtax.and.acgsav.gt.0) then                                
            altax = etax - acgsav                                               
            calt  = 3.                                                          
        endif                                                                   
      endif                                                                     
      if (avrtax.gt.-1.and.avrtax.lt.altax) then                                
          altax = avrtax                                                        
          calt  = 4.                                                            
      endif                                                                     
      tax = altax                                                               
c IRA marginal rate                                                             
      rira=0.                                                                   
      pira=0.                                                                   
      if(ira.gt.0.and.data(11)+busnet.lt.iramax.and.                            
     &data(29).gt.iralim) then                                                  
         pira=1.                                                                
         rira = -rgrate                                                         
      endif                                                                     
c Charitable contributions marginal rate                                        
      rchar=0.                                                                  
      pchar=0.                                                                  
      if(cded.gt.0..and.char.gt.0.and.agi.gt.0.) then                           
        if(cash.gt..5*agi) then                                                 
         rchar=.5*rgrate                                                        
         pchar=1.                                                               
        else                                                                    
         if(.5*agi.lt.data(59)+data(60).or.                                     
     &    (unchar.lt.data(59)+data(60).and.unchar.gt.0.))then                   
          rchar=.5*rgrate                                                       
          pchar=1.                                                              
         endif                                                                  
        endif                                                                   
      endif                                                                     
c Marginal rate for zbr for years before 1976                                   
      rzbr=0                                                                    
      if(cded.lt.1.and.int(calt).ne.2.and.pira.eq.0) then                            
       if (lawyr.eq.1976.and.                                                   
     &     ((nfile.eq.2.and.2800./sepret.gt..16*agix.and.                       
     &   .16*agix.gt.2100./sepret).or.(nfile.ne.2.and.                          
     &   2400.gt..16*agix.and..16*agix.gt.1700))) then                          
            pzbr=1                                                              
            rzbr=rgrate*.16                                                     
       elseif (lawyr.eq.1975.and.                                               
     &     ((nfile.eq.2.and.2600./sepret.gt..16*agix.and.                       
     &   .16*agix.gt.1900./sepret).or.(nfile.ne.2.and.                          
     &   2300.gt..16*agix.and..16*agix.gt.1600))) then                          
            pzbr=1                                                              
            rzbr=rgrate*.16                                                     
       elseif(lawyr.le.1974.and.lawyr.ge.1972.and.                              
     &         2000./sepret.gt..15*agix.and.                                    
     &   .15*agix.gt.1300./sepret) then                                         
            pzbr=1                                                              
            rzbr=rgrate*.15                                                     
       elseif (lawyr.eq.1971.and.                                               
     &         1500./sepret.gt..13*agix.and.                                    
     &   .13*agix.gt.1050./sepret) then                                         
            pzbr=1                                                              
            rzbr=rgrate*.13                                                     
       elseif (lawyr.le.1970.and.lawyr.ge.1964.and.                             
     &         1000./sepret.gt..1*agix.and.                                     
     &   .1*agix.gt.min(1000.0d0/sepret,200./sepret+100.*exemps)) then          
            pzbr=1                                                              
            rzbr=rgrate*.1                                                      
       elseif (lawyr.le.1962.and.1000./sepret.gt..1*agix) then                  
            pzbr=1                                                              
            rzbr=rgrate*.1                                                      
       endif                                                                    
      endif                                                                     
c Medical deduction marginal rate                                               
      pdical=0.                                                                 
      rdical=0.                                                                 
      if(cded.gt.0.) then                                                       
       if(edical-hins.gt.0) then                                                
        pdical=1.                                                               
        if(rate.gt.0.) then                                                     
         rdical=.03*rgrate                                                      
         if(data(48).gt..01*agix) rdical=.04*rgrate                             
        endif                                                                   
       endif                                                                    
      endif                                                                     
      rate=rgrate+rira+rdical-rchar-rzbr                                        
      if(lawyr.le.1981.and.int(calt).eq.1.and.acgtax.lt.regtax.                      
     & and.pira.eq.0) then                                                      
         rate=garb1*100*(1+pdical*.03-pchar*.5)                                 
         if(lawyr.ge.1977)                                                      
     &    rate=(garb1+garb-garb2)*100*(1+pdical*.03-pchar*.5)                   
      endif                                                                     
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
      if((int(calt).eq.2.or.int(calt).eq.3).and.agi.gt.0) then                            
         petax=1.                                                               
c        f= (taxinc+psinc)/agi -taxinc*psinc/(agi*agi)                          
c        retax=(f*(regrat-z+.5)+(1-f)*regrat)*100                               
c        retax=100*(regrat-z+.5+(agi-psinc)*(agi-taxinc)*(z-.5)/                
c    &(agi*agi))                                                                
         rpref=0.                                                               
         if(lawyr.le.1978.and.exded.gt.0) then                                  
           rpref=-.6                                                            
           if(edical.gt.0) rpref=-.57                                           
           if(exded.gt..4*agi) rpref=.4                                         
         endif                                                                  
         retax=100*(regrat-z+.5+(z-.5)*((agi-psinc)*(agi-taxinc)/               
     &(agi*agi)+rpref))                                                         
c        if(lawyr.eq.1979.and.regrat.eq.z) retax=100*(regrat-z+.5)              
         if(int(calt).eq.3)                                                          
     &  retax=retax-100*max(0.0d0,regrat-garb1)                                 
         if(pira.eq.0) rate=retax*(1+pdical*.03-pchar*.5)                       
         if(pira.eq.1) rate=retax+rira                                          
      endif                                                                     
c Tax Surcharge                                                                 
      if(lawyr.eq.1968) then                                                    
         tax = 1.075 * tax                                                      
         rate = 1.075 *rate                                                     
      else if(lawyr.eq.1969) then                                               
        tax = 1.1   * tax                                                       
        rate = 1.1  * rate                                                      
      else if(lawyr.eq.1970) then                                               
        tax = 1.025 * tax                                                       
        rate = 1.025 *rate                                                      
      endif                                                                     
      taxbc = tax                                                               
c   General tax credit 1976-1978 or                                             
c   $30 personal exemption credit for 1975                                      
      gencr = 0.                                                                
      if(lawyr.eq.1975) then                                                    
        gencr = 30.*exemps                                                      
      else if(lawyr.ge.1976.and.lawyr.le.1978) then                             
        gencr = max (35.*exemps, min(180.0d0,.02*taxinc))                       
      endif                                                                     
c  Credits                                                                      
c  Child care credit   chr = 20% for 1976-1979                                  
      chcr = 0.                                                                 
      chwage = 0.                                                               
      chmax = 0.                                                                
      ncccr = int(min(data(207),2.0d0))                                              
      if (lawyr.ge.1976) then                                                   
          if (ncccr.eq.1) chmax = 2000.                                         
          if (ncccr.eq.2) chmax = 4000.                                         
          chwage = max(0.0d0,data(11)+data(17))                                 
          if(chwage.le.0) chwage = 0.                                           
          child = min(chmax,chwage,data(64))                                    
          chr = 0.2                                                             
          chcr = child * chr                                                    
      endif                                                                     
c   Limits for elderly                                                          
      exagi=0.                                                                  
      eldlim = 0.                                                               
      if (lawyr.ge.1976) then                                                   
        exagi = agi - 10000./sepret                                             
        if (nfile.eq.2) exagi = agi - 7500.                                     
        if (exagi.lt.0) exagi = 0.                                              
            eldlim = 2500.                                                      
        if(nfile.eq.2.and.data(9).gt.1.and.sepret.eq.1) eldlim = 3750.d0        
        if(nfile.eq.2.and.data(9).eq.1.and.sepret.eq.2) eldlim = 1875.d0        
        eldlim = .15*(eldlim - .5*exagi)                                        
        if (eldlim.lt.0) eldlim = 0.                                            
        elder = min(data(32),eldlim)                                            
      else                                                                      
        elder = data(32)                                                        
      endif                                                                     
c Credit for contributions to candidates for public office                      
      if (lawyr.ge.1972) then                                                   
         canlim =25.d0                                                          
         if(lawyr.eq.1979) canlim = 50.d0                                       
         if (mstat.eq.2.) canlim = 2*canlim                                     
         candid = min(canlim,data(35)/2)                                        
      else                                                                      
         candid = 0.                                                            
      endif                                                                     
c Investment Credit                                                             
      invest =data(33)                                                          
c Foreign Tax Credit                                                            
      forgn = 0.                                                                
      if (lawyr.gt.1962) forgn = data(34)                                       
c Win Credit                                                                    
      win = 0.                                                                  
      if (lawyr.gt.1971)  win =data(36)                                         
c Retirement income credit or Jobs Credit                                       
      if (lawyr.eq.1960.or.lawyr.eq.1969.or.lawyr.eq.1976) then                 
         jobs = 0                                                              
      else                                                                      
         jobs =int(data(37))                                                         
      endif                                                                     
c Residential Energy Credit                                                     
      energy = 0.                                                               
      if (lawyr.gt.1974) energy =data(38)                                       
      credit = chcr+candid+elder+gencr+win+energy+invest+                       
     &         forgn+jobs+data(40)                                              
      if(credit.ge.tax) rate=0.                                                 
      crdnoa = credit                                                           
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
      credit = max(0.0d0,min(credit,tax))                                       
      tax    = max(0.0d0,tax-credit)                                            
      taxaft = tax                                                              
c Marginal Tax Rate for Child Care Credit                                       
      pchild = 0.                                                               
      rchild = 0.                                                               
      if(chcr.gt.0.and.chwage.lt.chmax.and.chwage.lt.data(64).                  
     & and.tax.gt.0)  then                                                      
         pchild=1                                                               
         rchild=20.                                                             
      endif                                                                     
c  Marginal rate for elderly credit                                             
      pold=0.                                                                   
      rold=0.                                                                   
      if(taxbc.gt.credit.and.eldlim.gt.0.and.eldlim.lt.data(32).                
     &   and.exagi.gt.0) then                                                   
        pold=1.                                                                 
        rold=.15*.5*100                                                         
        if(pira.eq.1) rold=0.                                                   
      endif                                                                     
c Marginal rate for General Tax Credit                                          
      pgen=0                                                                    
      rgen=0                                                                    
      if (lawyr.ge.1976.and.lawyr.le.1978.and.tax.gt.0) then                    
        if(mstat.eq.2.or.mstat.eq.5) then                                       
            if(.02*(taxinc-3200.).lt.180.and.gencr.gt.35.*exemps) then          
               pgen=1                                                           
               rgen=.02*100*(1.-pchar*.5)                                       
            endif                                                               
        else                                                                    
            if(.02*(taxinc-2200.).lt.180.d0/sepret.and.gencr.gt.                
     &  35*exemps) then                                                         
               pgen=1                                                           
               rgen=.02*100*(1.-pchar*.5)                                       
            endif                                                               
        endif                                                                   
      endif                                                                     
      rate=rate+rold-rgen-rchild                                                
c  Earned Income Tax Credit                                                     
      earncr = 0.                                                               
      crmax = 400.                                                              
      ymax = 4000.                                                              
      rtbase = .1                                                               
      rtless = .1                                                               
c     amax = 8000.                                                              
      if(lawyr.eq.1979) then                                                    
         crmax = 500.                                                           
         ymax = 6000.                                                           
         rtbase = .1                                                            
         rtless = .125                                                          
c        amax = 10000.                                                          
      endif                                                                     
      peic=0                                                                    
      reic=0.                                                                   
      if(lawyr.ge.1975) then                                                    
         earncr = min(crmax,rtbase*earned)                                      
         ncr=0                                                                  
         if(earncr.lt.crmax) ncr=1                                              
         if (agi.gt.ymax.or.earned.gt.ymax)                                     
     &  earncr = max(0.0d0,earncr-rtless*(max(earned,agi)-ymax))                
         if (sepret.eq.2.or.data(8).eq.0.or.data(105).gt.0) earncr=0.           
         if(data(202).lt.0) earncr = 0.                                         
         if(earncr.le.0) earncr = 0.                                            
         if(earncr.gt.0..and.earncr.lt.crmax)then                               
            reic=-rtbase                                                        
            peic=1.                                                             
            if((agi.gt.ymax.or.earned.gt.ymax).and.earncr.gt.0) then            
              if(ncr.eq.1)reic=-rtbase+rtless                                   
              if(ncr.eq.0)reic=rtless                                           
              if(agi.gt.earned) then                                            
                if(ncr.eq.1)reic=(-rtbase+rtless)*(1+.5*punemp)                 
                if(ncr.eq.0)reic=rtless*(1+.5*punemp)                           
              endif                                                             
            endif                                                               
         endif                                                                  
         reic=reic*100                                                          
      endif                                                                     
      rate=rate+reic                                                            
c  Minimum tax 1970-79                                                          
      almtax = 0.                                                               
      addmin = 0.                                                               
      if(taxbc.le.chcr + candid + elder) then                                   
         credm = chcr + candid + elder - taxbc                                  
      else                                                                      
         credm = 0.                                                             
      endif                                                                     
c      credm  = chcr + candid + elder + data(38)                                
      if(lawyr.le.1975) then                                                    
       offset = 30000.d0/sepret+                                                
     &      tax+data(39)+data(40)+data(42)+data(80)-credit                      
       addmin = max(0.0d0,(data(81)+ capgn - offset)*.10-credm-gencr)           
      else                                                                      
       offset = .5*(tax+data(39)+data(40)+data(42) - credit)                    
       if (offset.lt.10000./sepret) offset= 10000./sepret                       
       if(lawyr.le.1978) then                                                   
         addmin = max(0.0d0,(data(81) + capgn - offset)*.15 - credm)            
       else                                                                     
c Capital Gains are preferance items for the AMT since 1979                     
         addmin = max(0.0d0,(data(81) - offset)*.15 - credm)                    
       endif                                                                    
      endif                                                                     
      ralm=0.                                                                   
      palm=0.                                                                   
      if (lawyr.ge.1979) then                                                   
            alminy = agi-amex-excess-zbr+capded+(1.-caprat)*                    
     &                  data(18)+data(116)                                      
            almtax = .1*(max(alminy-20000./sepret,0.0d0))+                      
     &               .1*(max(alminy-60000./sepret,0.0d0))+                      
     &               .05*(max(alminy-100000./sepret,0.0d0))                     
           almtax = max(0.0d0,almtax-data(39)-addmin-tax)                       
           almtax = max(0.0d0,almtax - data(34))                                
           if(almtax.gt.0) palm=1.                                              
           tax = tax+almtax+addmin                                              
           almrat=0.0d0                                                         
           if(almtax.gt.0..and.alminy.gt.20000/sepret) almrat=.1d0              
           if(almtax.gt.0..and.alminy.gt.60000/sepret) almrat=.2d0              
           if(almtax.gt.0..and.alminy.gt.100000/sepret) almrat=.25d0            
           ralm=almrat*100                                                      
           if(pira.eq.1) ralm=0                                                 
           if(taxy.eq.0.and.excess.gt.0.and.zbr.gt.0) ralm=0.                   
           if(pdical.eq.1) then                                                 
               rdical=.03*almrat                                                
               if(data(48).gt..01*agix) rdical=.04*almrat                       
           endif                                                                
           if(palm.gt.0.and.(rate.eq.0.or.addmin.eq.0.or.                       
     & (addmin.gt.0.and.offset.eq.10000/sepret)))  rate=ralm+reic               
           if(palm.gt.0.and.addmin.gt.0.and.offset.gt.10000/sepret)             
     &rate=ralm+100*rdical                                                      
           if(palm.gt.0.and.pchar.gt.0) rate=.5*ralm                            
           if(pzbr.gt.0.and.palm.gt.0) rate=reic                                
      endif                                                                     
      if (lawyr.ge.1969.and.lawyr.le.1978) tax = tax + addmin                   
      if (lawyr.ge.1969.and.lawyr.le.1979.and.addmin.gt.0.                      
     & and.almtax.lt.1) then                                                    
        if(offset.gt.10000/sepret) rate=rate-rate*.5*.15                        
        if(chcr.gt.0) rate=rate-rchild                                          
      endif                                                                     
c     almtax = max(0.0d0,tax - taxaft)                                          
      almpay = 0.                                                               
      if (almtax.gt.0.) almpay = 1.                                             
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
      eitc = earncr                                                             
      if (tax.lt.eitc) then                                                     
         if (tax.gt.0.) eitc = tax                                              
         if (tax.le.0.) eitc = 0.                                               
      endif                                                                     
      taxsoi = taxaft - eitc                                                    
      taxnoa = taxbc - crdnoa - earncr                                          
      tax = tax - earncr                                                        
      pretax = max(regtax,altax,almtax,avrtax,(tax+eitc+credit))                
      if(palm.gt.0) ralm = ralm - rgrate                                        
      return                                                                    
      end                                                                       
c    ***************************************************************************
c             1979 to 1986 Law                                                  
c    ***************************************************************************
c                                                                               
      subroutine law79(data,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      double precision ints,iramax,iralim,ira,keogh,kghmax,kghlim               
      double precision jobs,invest,uxemp1(7),uxemp2(7)                          
      integer nfile,lawyr,datayr,sepret                                         
      dimension ebs(1977:1981),ebm(1977:1981),ebh(1977:1981),                   
     & ebsep(1977:1981)                                                         
      dimension eas(1977:1981),eam(1977:1981),eah(1977:1981),                   
     & easep(1977:1981)                                                         
      logical in                                                                
      common /xndxac/ xndxa(1981:2023)                                          
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/                                                           
     &tax,agi,zbr,divall,fullcg,capgn,capded,schede,c09,retlim,                 
     1iralim,ira,kghlim,keogh,c15,dislim,adjust,drugs,hins,edical,              
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earned,psinc,com39,com40,         
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,com49,altax,              
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7c71,rate,com73,statax,fica, c76,pretax,untax,ssagi,excess,                
     8chcred,disab,amex,ssa,c85, c86,capinc,c88,c89,bp,                         
     9 c91, c92, c93, c94, c95, c96, c97,c98,almrat,regrat,                     
     &c101,c102,c103,c104,pssa,rssa,pira,rira,pdical,rdical,                    
     &pchar,rchar,c113,c114,pchild,rchild,peic,reic,palm,ralm,                  
     &c121,c122,c123,c124,pcasu,rcasu,pdisab,rdisab,c129,c130,                  
     &c131,c132,punemp,runemp,pold,rold,c137,c138,petax,retax,                  
     &c141,c142,c143,c144,c145,c146,c147,c148,c149,c150,                        
     &c151,c152,c153,c154,taxnoa,c156,c157,c158,c159,c160,                      
     &c161,c162,c163,c164,c165,c166,c167,c168,c169,c170,                        
     &c171,c172,c173,c174,c175,c176,zbrst,comadd(78)                            
      data uxemp1   /20000.,25000.,3*20000.,0.,20000./                          
      data uxemp2   /12000.,18000.,3*12000.,0.,12000./                          
      data ebs/2*40200.,3*41500./                                               
      data ebm/2*55200.,3*60000./                                               
      data ebh/2*40200.,3*44700./                                               
      data ebsep/2*26000.,3*28300./                                             
      data eas/2*13290.,3*13392./                                               
      data eam/2*18060.,3*19678./                                               
      data eah/2*12240.,3*13961./                                               
      data easep/2*9030.,3*9839./                                               
      gencr = 0.                                                                
      xndx = 1.                                                                 
      if (lawyr.eq.1985) xndx = 1.04                                            
      if (lawyr.eq.1986) xndx = 1.08                                            
      if (lawyr.eq.1987) xndx = 1.10                                            
      if (lawyr.eq.1988) xndx = 1.14                                            
      if (lawyr.eq.1989) xndx = 1.24                                            
      datayr = int(data(103))                                                   
c  Marital status and sepret                                                    
      mstat = int(data(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      nfile = int(filing(mstat,1.,2.,3.,2.))                                    
c                                                                               
      ints = data(14)                                                           
      if (lawyr.eq.1981) then                                                   
         divexc = 200.                                                          
         if (mstat.eq.2.) divexc = 400.                                         
      else if(lawyr.eq.1979) then                                               
         divexc = data(13)                                                      
      else                                                                      
         divexc = 100.                                                          
         if (mstat.eq.2.) divexc = 200.                                         
      endif                                                                     
      if(lawyr.eq.1981) then                                                    
        if(data(176) + data(177).gt.0) then                                     
           divall = max(0.d0,data(176) + data(177) + ints - divexc)             
        else                                                                    
           divall = max(0.0d0,data(12) + ints - divexc)                         
        endif                                                                   
        ints = 0.                                                               
      else                                                                      
        if(data(176) + data(177).gt.0) then                                     
           divall = max(0.d0,data(176) + data(177) - divexc)                    
        else                                                                    
           divall = max(0.0d0,data(12) - divexc)                                
        endif                                                                   
      endif                                                                     
c                                                                               
c     Capital gains                                                             
c                                                                               
      caprat = .6d0                                                             
      if (lawyr.le.1977) caprat = .5d0                                          
      clslim = 2000./sepret                                                     
      if (lawyr.ge.1978) clslim =  3000./sepret                                 
      fullcg = data(68)+data(70)                                                
c      if(datayr.gt.1986.and.datayr.lt.1989) fullcg=fullcg+data(90)             
      capgn = fullcg                                                            
      if (fullcg.gt.0.) then                                                    
         capded = caprat*min(max(0.0d0,data(70)),fullcg)                        
         capgn = fullcg-capded                                                  
      else                                                                      
         if (data(68).ge.0.) capgn = .5*fullcg                                  
         if (data(70).ge.0.) capgn = fullcg                                     
         if (data(68).lt.0..and.data(70).lt.0.)                                 
     &      capgn = data(68)+.5*data(70)                                        
         capgn = max(-clslim,capgn)                                             
         capded = 0.                                                            
      endif                                                                     
c                                                                               
c     Adjustments                                                               
c                                                                               
      kghmax = 7500.                                                            
      if (in(lawyr,1982,1983)) kghmax = 15000.                                  
      if (lawyr.ge.1984) kghmax = 30000.                                        
c     bus = data(17)+data(75)+data(79)                                          
      bus = data(17)+max(0.0d0,data(75))+max(0.0d0,data(79))+                   
     &max(0.d0,data(21))                                                        
      retlim = max(0.0d0,.15*bus)                                               
      kghlim = min(retlim,kghmax)*data(7)                                       
      keogh = min(data(28),kghlim)                                              
      iramax = 3000./sepret                                                     
      if (lawyr.ge.1981) iramax = 4000./sepret                                  
      if (nfile.ne.2) iramax = iramax/2.                                        
      busnet = max(0.0d0,bus-keogh)                                             
      iralim = min(data(11)+busnet,iramax)                                      
      ira = min(data(29),iralim)                                                
c                                                                               
      schede = data(73)+data(74)+data(75)+data(76)+                             
     &         data(77)+data(78)+data(79)                                       
      preagi = divall+capgn+schede+data(11)+ints+data(17)+data(18)+             
     &            data(19)+data(20)+data(21)+data(22)+data(23)+                 
     &            data(24)-(ira+data(26)+data(27)+keogh+data(30)-               
     &            data(62))+data(72)                                            
      disab = data(25)                                                          
      exagi = preagi-15000.                                                     
      if (exagi.lt.0.) exagi = 0.                                               
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      if (disab.gt.dislim) disab = dislim                                       
c                                                                               
      twoded = 0.                                                               
      if (lawyr.ge.1982.and.mstat.eq.2) then                                    
         wife = max(0.0d0,min(data(85),data(86)))                               
         twoded = min(3000.0d0,.1*wife)                                         
         if (lawyr.eq.1982) twoded = min(1500.0d0,.05*wife)                     
      endif                                                                     
      adjust = disab+ira+data(26)+data(27)+keogh+data(30)+data(62)+             
     &      twoded                                                              
c                                                                               
      ti = divall+schede+data(11)+ints+data(17)+((1.-caprat)*                   
     &            data(18))+data(19)+data(20)+data(21)+data(22)+                
     &            data(23)+data(24)+data(72)                                    
      earned =  max(0.0d0,data(11)+data(17)+data(21))                           
      if (capgn.lt.0.) capgn = -min(-capgn,max(ti,0.0d0))                       
      unearn = ti-earned+capgn                                                  
      agi = ti-adjust+capgn                                                     
c                                                                               
c     Unemployment compensation                                                 
c                                                                               
      uxemp = uxemp1(mstat)                                                     
      if (lawyr.ge.1982) uxemp = uxemp2(mstat)                                  
      untax = min(.5*max(data(82)+agi-uxemp,0.0d0),data(82))                    
      if (lawyr.le.1978) untax = 0.                                             
      agi = agi+untax                                                           
c                                                                               
c     Ssa in agi                                                                
c                                                                               
      ssagi = 0.                                                                
      ssa = max(0.0d0,data(91))                                                 
      ssbase = 0.                                                               
      if (lawyr.ge.1984.and.ssa.gt.0.) then                                     
         ssbase = agi+.5*ssa+twoded                                             
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)                         
         if(extnd(17).ne.0.0d0) ssexcl =                                        
     &    filing(mstat,25000.,32000.,25000.,0.)*xndxa(lawyr)/xndxa(1984)        
         ssbase = max(0.0d0,ssbase-ssexcl)                                      
         ssagi = min(.5*ssa,.5*ssbase)                                          
         agi = agi+ssagi                                                        
      endif                                                                     
c Itemized deductions                                                           
      agix = max(0.0d0,agi)                                                     
c Medical                                                                       
      drugs = data(48)-.01*agix                                                 
      if (drugs.lt.0.) drugs = 0.                                               
      hins = .5*data(47)                                                        
      if (hins.gt.150.) hins = 150.                                             
      if (lawyr.le.1982) edical = drugs+data(47)-hins+data(49)-.03*agix         
      if (lawyr.ge.1983) edical = drugs+data(47)+data(49)-.05*agix              
      if (edical.lt.0.) edical = 0.                                             
      if (lawyr.le.1982) edical = edical+hins                                   
c Charity                                                                       
      unchar = 0.                                                               
      cash = data(58)                                                           
      asset = data(59)+data(60)                                                 
      if (agi.lt.0.) then                                                       
         cash = 0.                                                              
         asset = 0.                                                             
      else                                                                      
         if (cash.gt..5*agi) then                                               
            cash = .5*agi                                                       
            asset = 0.                                                          
         else                                                                   
            unchar = .5*agi - cash                                              
            asset = min(asset,.5*agi,unchar)                                    
            asset = max(0.0d0,asset)                                            
         endif                                                                  
      endif                                                                     
      char = cash+asset                                                         
c Political Contributions                                                       
      polcon = min(100.0d0,data(65))                                            
      if (mstat.eq.2.) polcon =min(200.0d0,data(65))                            
      if (lawyr.ge.1979) polcon = 0.                                            
c Casualty or Theft Losses                                                      
      casu = max(0.0d0,data(61)-100.)                                           
      if(lawyr.ge.1983) casu = max(0.0d0,casu-.1*agix)                          
      deduc = edical+polcon+data(50)+data(51)+data(52)+                         
     &            data(53)+data(54)+data(55)+data(56)+data(57)+                 
     &            casu+data(63)+data(66)                                        
      if (lawyr.le.1981) deduc = deduc+char                                     
      zbr = 2300.*xndx                                                          
      if (nfile.eq.2) zbr = (3400.*xndx)/sepret                                 
      if (lawyr.le.1978) zbr = 2200.                                            
      if (lawyr.le.1978.and.nfile.eq.2) zbr = 3200./sepret                      
c zbrst for state purposes                                                      
      zbrst = zbr                                                               
c Non-itemizer deduction for charitable contributions                           
c 1979-1981   no above the line contributions allowed                           
c 1982-1983   25% up to first $100 ($50 if sepret)                              
c 1984        25% up to first $300 ($150 if sepret)                             
c 1985        50% with no limit                                                 
c 1986        100%                                                              
c  Difference3                                                                  
c                                                                               
      cded = 0.                                                                 
      excess = 0.                                                               
      charni = 0.                                                               
      if (in(lawyr,1982,1983))                                                  
     &    charni = .25*min(100.0d0/sepret,char)                                 
      if (lawyr.eq.1984)                                                        
     &    charni = .25*min(300.0d0/sepret,char)                                 
      if (lawyr.eq.1985) charni = .5*char                                       
      if(extnd(55).gt.0) charni = 0.                                            
      if (lawyr.eq.1986) charni = char                                          
c     if(data(4).eq.-1) zbr = 0.                                                
c     if(data(4).eq.-2) deduc = 0.                                              
      deducp = deduc                                                            
      if (lawyr.le.1981) then                                                   
        if (deduc.gt.zbr) then                                                  
          cded = 1.                                                             
          excess = deduc-zbr                                                    
        else                                                                    
          deduc = 0.                                                            
        endif                                                                   
      else                                                                      
        if((deduc+char.gt.zbr+charni.and.data(4).ge.0).or.data(4).eq.-1)        
     &    then                                                                  
           cded = 1.                                                            
           deduc = deduc + char                                                 
           deducp = deduc                                                       
           excess = deduc - zbr                                                 
           charni = 0.                                                          
        else                                                                    
          char = charni                                                         
          deduc = 0.                                                            
        endif                                                                   
      endif                                                                     
      dedphs = 0.                                                               
c  dependent limitations                                                        
      add105 = 0.                                                               
      if (data(105).gt.0..and.unearn.ge.1000..and.cded.gt.0.) then              
         tmp105 = earned - ira                                                  
         tmp105 = max(tmp105,deduc)                                             
         add105 = max(0.0d0,zbr-tmp105)                                         
      endif                                                                     
      exemps = data(7)+data(8)+data(9)+data(10)                                 
      amex = 750.*exemps                                                        
      if (lawyr.ge.1979) amex = 1000.*exemps*xndx                               
      taxy = agi-excess-amex-charni+add105                                      
      taxinc = agi-excess-amex-zbr-charni+add105                                
      if (taxy.lt.0.) taxy = 0.                                                 
      if (taxinc.lt.0.) taxinc = 0.                                             
c Don't itemize unless this is a benefit...                                     
      if(cded.gt.0.and.taxinc.eq.0.and.agi-amex-zbr-charni.le.0) then           
         cded = 0                                                               
         deduc= 0                                                               
         char = charni                                                          
         excess=0.                                                              
      endif                                                                     
c     Regular tax                                                               
      if (lawyr.le.1978) call tax77(taxinc,sepret,nfile,regrat,regtax)          
      if (in(lawyr,1979,1981))                                                  
     &   call tax79(taxy,sepret,nfile,regrat,regtax)                            
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.ge.1984) call tax84(taxy,sepret,nfile,regrat,regtax)            
c Rate Reduction Credit for 1981                                                
      if (lawyr.eq.1981) then                                                   
         regtx1 = regtax                                                        
         regtax = .9875*regtax                                                  
         rgrate = .9875*regrat                                                  
      endif                                                                     
      tax = regtax                                                              
      rgrate = regrat*100                                                       
c SS benefits marginal rate                                                     
      pssa=0.                                                                   
      rssa=0.                                                                   
      if(ssagi.gt.0.and.ssa.gt.ssbase.and.                                      
     &agi+.5*ssa+twoded.gt.filing(mstat,25000.,32000.,25000.,0.)) then          
        pssa=1.                                                                 
        rssa=.5*rgrate                                                          
      endif                                                                     
c Unemployment compensation marginal rate                                       
      runemp=0.                                                                 
      punemp=0.                                                                 
      if(untax.gt.0.and.untax.lt.data(82))then                                  
       punemp=1.                                                                
       runemp=.5*rgrate                                                         
      endif                                                                     
c IRA marginal rate                                                             
      rira=0.                                                                   
      pira=0.                                                                   
      if(ira.gt.0.and.data(11)+busnet.lt.iramax.and.                            
     &data(29).ge.iralim) then                                                  
         pira=1.                                                                
         rira = -rgrate                                                         
      endif                                                                     
c marginal rate on agi changes                                                  
      ragi=rgrate                                                               
c Medical deduction marginal rate                                               
      pdical=0.                                                                 
      rdical=0.                                                                 
      if(lawyr.le.1982.and.edical-hins.gt.0.) then                              
        pdical=1.                                                               
        if(rgrate.gt.0.and.cded.gt.0.and.pira.eq.0) then                        
         rdical=.03*rgrate                                                      
         if(data(48).gt..01*agix) rdical=.04*rgrate                             
        endif                                                                   
      elseif(lawyr.ge.1983.and.edical.gt.0.) then                               
        pdical=1.                                                               
        if(rgrate.gt.0.and.cded.gt.0.and.pira.eq.0) then                        
         rdical=.05*rgrate                                                      
         if(data(48).gt..01*agix) rdical=.06*rgrate                             
        endif                                                                   
      endif                                                                     
c Charitable contributions marginal rate                                        
      rchar=0.                                                                  
      pchar=0.                                                                  
      if(cded.gt.0..and.char.gt.0.and.agi.gt.0.) then                           
        if(data(58).gt..5*agi) then                                             
         rchar=.5*rgrate                                                        
         pchar=1.                                                               
        else                                                                    
         if(.5*agi.lt.data(59)+data(60).or.                                     
     &    (unchar.lt.data(59)+data(60).and.unchar.gt.0.))then                   
          rchar=.5*rgrate                                                       
          pchar=1.                                                              
         endif                                                                  
        endif                                                                   
      endif                                                                     
c Disability marginal rate                                                      
      pdisab=0.                                                                 
      rdisab=0.                                                                 
      if(disab.gt.0.and.disab.lt.data(25).and.exagi.gt.0)then                   
         pdisab=1.                                                              
         rdisab=rgrate                                                          
      endif                                                                     
c Casualty marginal rate                                                        
      pcasu = 0.                                                                
      rcasu = 0.                                                                
      if(lawyr.ge.1983.and.data(61)-100.gt..1*agix) pcasu = 1.                  
      if(pcasu.eq.1.) rcasu = .1*rgrate                                         
      rate = rgrate+rira+runemp+rssa+rdical-rchar-rcasu+rdisab                  
      addtax=0.                                                                 
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      garb=0.                                                                   
      garb1=0.                                                                  
      garb2=0.                                                                  
      if (fullcg.gt.0..and.lawyr.le.1978) then                                  
         cg1 = taxinc-capded                                                    
         if (cg1.lt.0.) cg1 = 0.                                                
         call tax77(cg1,sepret,nfile,garb1,cgtx1)                               
         cgtx2 = 0.5*capded                                                     
         cgtx3 = 0.                                                             
         if (capded*2.0.le.50000./sepret) goto 424                              
         subd = data(71)                                                        
         if (subd.lt.50000./sepret) subd = 50000./sepret                        
         if (subd.ge.capded*2.) goto 424                                        
         cgtx2 = 0.25*subd                                                      
         cg3 = taxinc                                                           
         if (capded.gt.taxinc) cg3 = capded                                     
         call tax77(cg3,sepret,nfile,garb,cgtx31)                               
         call tax77(cg1+subd*0.5,sepret,nfile,garb2,cgtx32)                     
         cgtx3 = cgtx31-cgtx32                                                  
424      acgtax = cgtx1+cgtx2+cgtx3                                             
      endif                                                                     
      if(lawyr.eq.1981.and.min(data(70),data(68)+data(70)).gt.0) then           
        cg1 = max(0.0d0,taxy - .4*min(data(70),data(68)+data(70)))              
        call tax79(cg1,sepret,nfile,garb,cgtx1)                                 
        cgtx1 = .9875*cgtx1                                                     
        cgtx2 = .2*min(data(70),data(68)+data(70))                              
        acgtax = cgtx1+cgtx2                                                    
      endif                                                                     
c     Preference income                                                         
      pref = 0.                                                                 
      prfded = 0.                                                               
      prfddy = 0.                                                               
      exded = 0.                                                                
      if (cded.gt.0.) then                                                      
         if (lawyr.le.1978) then                                                
            exded = max(0.0d0,deduc-edical-data(61)-.60*agi)                    
            if (exded.gt.agi*.4) exded = agi*.4                                 
            pref = capded+data(18)+data(81)+data(82)+data(83)+                  
     &             data(84)+data(11)+data(87)+exded                             
            pref = max(0.0d0,pref)                                              
         else                                                                   
            prfded = max(0.0d0,deduc-edical-data(61)-data(50))                  
            prfddy = max(0.0d0,agi-edical-data(61)-data(50))                    
            exded = max(0.0d0,prfded-0.6*prfddy)                                
            pref = max(0.0d0,data(164))                                         
         endif                                                                  
      endif                                                                     
c Maximum tax on earned income                                                  
      etax = -1.                                                                
      if (lawyr.le.1981) then                                                   
         if(mstat.eq.1) then                                                    
           ebot = ebs(lawyr)                                                    
           eacc = eas(lawyr)                                                    
         else if(mstat.eq.2.or.mstat.eq.5) then                                 
           ebot = ebm(lawyr)                                                    
           eacc = eam(lawyr)                                                    
         else if(mstat.eq.4.or.mstat.eq.7) then                                 
           ebot = ebh(lawyr)                                                    
           eacc = eah(lawyr)                                                    
         else                                                                   
           ebot = ebsep(lawyr)                                                  
           eacc = easep(lawyr)                                                  
         endif                                                                  
         psinc = earned + max(0.0d0,data(75))+                                  
     &           data(20)+data(72)-data(138)                                    
         if(agi.gt.0) psinc = twn(psinc,0.0d0,agi)                              
         if (sepret.eq.2) goto 444                                              
         if (agi.ne.0.) goto 4422                                               
         eratio = 1.0                                                           
         goto 4424                                                              
4422     eratio = min(psinc/agi,1.0d0)                                          
         if (eratio.le.0..or.agi.le.0.) goto 444                                
4424     if(lawyr.ge.1979) then                                                 
            eti = taxy*eratio-pref                                              
         else                                                                   
            eti = taxinc*eratio-pref                                            
         endif                                                                  
         etop = eti - ebot                                                      
         if (etop.le.0.) go to 444                                              
         if (lawyr.le.1978) call tax77(eti,sepret,nfile,z,partax)               
         if (in(lawyr,1979,1981))                                               
     &      call tax79(eti,sepret,nfile,z,partax)                               
         if(lawyr.eq.1981) then                                                 
           etax = .9875*(regtx1-partax+eacc) + .5*etop                          
         else                                                                   
           etax = regtax-partax+eacc + .5*etop                                  
         endif                                                                  
         if(capgn.gt.0.and.lawyr.gt.1981) then                                  
           etax = max(0.0d0,.5*(min(cg1,eti)-ebot))+                            
     &            cgtx2+.9875*(eacc+max(0.0d0,cgtx1-partax))                    
         endif                                                                  
      endif                                                                     
444   continue                                                                  
c                                                                               
c     Income averageing                                                         
c     Data(96): sum of taxinc for base period (4 years previous to 1984)        
c     .3 is equal to 120%/4                                                     
c     .3*data(96) is 120% of average income in base period                      
c     avrinc      is excess of this period income over base                     
c     atax1       is tax on base plus .2 of excess for this year                
c     atax2       is tax on base income                                         
c     4*(atax1-atax2) is tax on excess spread over 4 years                      
      if (data(96).lt.0.) goto 462                                              
      avrinc = taxinc-0.3*data(96)                                              
      if (lawyr.ge.1979) avrinc = taxy-0.3*data(96)                             
      if (avrinc.le.3000.) goto 462                                             
      if (lawyr.le.1978) then                                                   
         call tax77(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax77(0.3*data(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (in(lawyr,1979,1981)) then                                             
         call tax79(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
c Rate Reduction Credit for 1981                                                
         if (lawyr.eq.1981) atax1 = .9875*atax1                                 
         call tax79(0.3*data(96),sepret,nfile,arate2,atax2)                     
c Rate Reduction Credit for 1981                                                
         if (lawyr.eq.1981) atax2 = .9875*atax2                                 
      endif                                                                     
      if (lawyr.eq.1982) then                                                   
         call tax82(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax82(0.3*data(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (lawyr.eq.1983) then                                                   
         call tax83(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax83(0.3*data(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (lawyr.ge.1984) then                                                   
         call tax84(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax84(0.3*data(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      avrtax = 4.*(atax1-atax2)+atax1                                           
      goto 464                                                                  
462   avrtax = -1.                                                              
464   continue                                                                  
c                                                                               
c   Combine alternative taxes -- amended 2/27/98 by Dan Feenberg                
c   Select the lowest among the following 5 alternative taxes                   
c        calt = 0 regtax                                  comnew(28)            
c        calt = 1 alternative tax on gains     (acgtax)   comnew(45)            
c        calt = 2 maximum tax on earned income (etax)     comnew(43)            
c        calt = 3 (1) and (2)                  (altax3)   comnew(46)            
c        calt = 4 average tax                  (avrtax)   comnew(47)            
c        calt (combined alternative taxes indicator)      comnew(48)            
c        altax (combined alternative taxes)               comnew(50)            
c                                                                               
      altax = regtax                                                            
      calt = 0.                                                                 
      acgsav = 0.                                                               
      if(acgtax.gt.0) then                                                      
c        acgsav = max(0.0d0,regtax-acgtax)                                      
c        altax = regtax - acgsav                                                
         altax = min(acgtax,altax)                                              
         calt = 1                                                               
      endif                                                                     
      if(etax.gt.0) then                                                        
        if(etax.lt.altax) then                                                  
           altax = etax                                                         
           calt = 2                                                             
        endif                                                                   
        if(etax.lt.regtax.and.acgsav.gt.0) then                                 
           altax = etax - acgsav                                                
           calt = 3                                                             
        endif                                                                   
      endif                                                                     
      if(avrtax.gt.-1..and.avrtax.lt.altax) then                                
         altax = avrtax                                                         
         calt = 4                                                               
      endif                                                                     
      taxbc = altax                                                             
      if(lawyr.le.1981.and.int(calt).eq.1.and.acgtax.lt.regtax.                      
     & and.pira.eq.0) rate=garb*100*(1+pdical*.03-pchar*.5+punemp*.5)           
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
      if((int(calt).eq.2.or.int(calt).eq.3).and.agi.gt.0) then                            
         petax=1.                                                               
         retax=100*(regrat-z+.5+(z-.5)*(agi-psinc)*(agi-taxinc)/                
     &(agi*agi))                                                                
         if(int(calt).eq.3)                                                          
     &  retax=retax-100*max(0.0d0,regrat-garb1)                                 
         if(pira.eq.0) rate=retax+pdical*rdical-pchar*.5*retax                  
         if(pira.eq.1.0d0) rate=retax+rira                                      
      endif                                                                     
c Child care credit                                                             
      ncccr = int(min(data(207),2.0d0))                                              
      if(lawyr.le.1981) then                                                    
        chmax=2000.*ncccr                                                       
      else                                                                      
        chmax=2400.*ncccr                                                       
      endif                                                                     
      chwage = max(0.0d0,data(11)+data(17))                                     
      if(chwage.le.0) chwage = 0.                                               
      child = min(chmax,chwage,data(64))                                        
      chr = 0.2                                                                 
      if(lawyr.ge.1982) chr =max(.2d0,.3-max((agi-8000.)/200000.,0.0d0))        
      chcr = child*chr                                                          
c Indicator for Child Care Credit Phaseout                                      
      pchild = 0.                                                               
      rchild=0.                                                                 
      if(child.gt.0) pchild = 1.                                                
      if(chr.gt..2.and.chr.lt..3.and.pchild.eq.1) rchild=child/2000.            
      if(chwage.lt.chmax.and.chwage.lt.data(64).and.pchild.eq.1) then           
       if(chr.lt..3) then                                                       
         rchild=-(rchild+20.)                                                   
       else                                                                     
         rchild=-30.                                                            
       endif                                                                    
      endif                                                                     
c Limits for elderly                                                            
      exagi = agi-10000./sepret                                                 
      if (nfile.ne.2) exagi = agi-7500.                                         
      if (exagi.lt.0.) exagi = 0.                                               
      eldlim = 2500.                                                            
      if (nfile.eq.2) then                                                      
         eldlim = 3750.                                                         
         if (int(data(9)).eq.1) eldlim = 2500.                                  
         if (sepret.eq.2) eldlim = 1875.                                        
      endif                                                                     
      if (lawyr.ge.1984) eldlim = 2.*eldlim                                     
      eldlim = .15*(eldlim-(.5*exagi+data(91)-ssagi))                           
      if (eldlim.lt.0.) eldlim = 0.                                             
      elder = min(eldlim,data(32))                                              
c     Polical campaign credit                                                   
      canlim = 25.                                                              
      if (lawyr.ge.1979) canlim = 50.                                           
      if (mstat.eq.2) canlim = 2.*canlim                                        
      candid = min(canlim,data(35)/2.)                                          
      if (polcon.eq.0.) candid = min(canlim,(data(65)+data(35))/2.)             
      invest = data(33)                                                         
      jobs = data(37)                                                           
      energy = data(38)                                                         
      if (lawyr.le.1983) then                                                   
         credit = chcr+candid+elder+data(36)+energy+invest+                     
     &            data(34)+jobs+data(40)                                        
      else                                                                      
         credit = chcr+elder+data(34)+energy+candid+data(40)+invest+jobs        
      endif                                                                     
      crdnoa = credit                                                           
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
c  Marginal rate for elderly credit                                             
      pold=0.                                                                   
      rold=0.                                                                   
      if(taxbc.gt.credit.and.eldlim.gt.0.and.eldlim.lt.data(32).                
     & and.rate.gt.0) then                                                      
        pold=1.                                                                 
        rold=.15*.5*100                                                         
        if(pdisab.gt.0) rold=2*.15*.5*100                                       
      endif                                                                     
      rate=rate+rold+rchild                                                     
      if(taxbc.le.credit) rate=0.                                               
      credit = min(credit,taxbc)                                                
      tax = taxbc-credit                                                        
      taxaft = tax                                                              
c     Earned income credit                                                      
      earncr = 0.                                                               
      peic=0                                                                    
      reic=0.                                                                   
      if(lawyr.ge.1975) then                                                    
        if (lawyr.le.1978) then                                                 
         crmax = 400.                                                           
         ymax = 4000.                                                           
         rtbase = .1                                                            
         rtless = .1                                                            
         amax = 8000.                                                           
        else if (lawyr.ge.1979.and.lawyr.le.1984) then                          
         crmax = 500.                                                           
         ymax = 6000.                                                           
         rtbase = .1                                                            
         rtless = .125                                                          
         amax = 10000.                                                          
        else if (lawyr.ge.1985) then                                            
         crmax = 550.                                                           
         ymax = 6500.                                                           
         rtbase = .11                                                           
         rtless = .1222                                                         
         amax = 11000.                                                          
        endif                                                                   
        if(max(agi,earned).le.amax) then                                        
           earncr =  min(crmax,rtbase*earned)                                   
           if(max(agi,earned).gt.ymax)                                          
     &       earncr = max(0.0d0,earncr - rtless*(max(agi,earned)-ymax))         
        endif                                                                   
        ncr=0                                                                   
        if(earncr.lt.crmax) ncr=1                                               
        if (sepret.eq.2.or.data(8).eq.0.or.data(105).gt.0) earncr=0.            
        if(data(202).lt.0.or.data(197).lt.0.) earncr = 0.                       
        if(earncr.le.0) earncr = 0.                                             
        if(earncr.gt.0..and.earncr.lt.crmax)then                                
          reic=-rtbase                                                          
          peic=1.                                                               
          if((agi.gt.ymax.or.earned.gt.ymax).and.earncr.gt.0) then              
           if(ncr.eq.1)reic=-rtbase+rtless                                      
           if(ncr.eq.0)reic=rtless                                              
           if(agi.gt.earned) then                                               
            if(ncr.eq.1)reic=(-rtbase+rtless)*(1+.5*pssa+.5*punemp)             
            if(ncr.eq.0)reic=rtless*(1+.5*pssa+.5*punemp)                       
           endif                                                                
          endif                                                                 
        endif                                                                   
        reic=reic*100                                                           
        if(credit.lt.taxbc) then                                                
         rate=rate+reic                                                         
        else                                                                    
         rate=reic                                                              
        endif                                                                   
      endif                                                                     
c     Alternative Minimum tax                                                   
      almtax = 0.                                                               
      almrat = 0.                                                               
      addmin = 0.                                                               
      if (lawyr.le.1981) then                                                   
         offset = .5*(tax+data(39)+data(40)+data(42))                           
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if(taxbc.le.chcr + candid + elder + data(38)) then                     
            credm = chcr + candid + elder +data(38)- taxbc                      
         else                                                                   
            credm = 0.                                                          
         endif                                                                  
c        credm  = chcr + candid + elder + data(38)                              
         if(data(155).gt.0)addmin = max(0.0d0,(data(81)-offset)*                
     &    .15-credm)                                                            
         if (lawyr.ge.1979) then                                                
           alminy = agi-amex-excess-zbr+capded+(1.-caprat)*                     
     &                  data(18)+data(116)                                      
           almtax = .1*(max(alminy-20000./sepret,0.0d0))+                       
     &              .1*(max(alminy-60000./sepret,0.0d0))+                       
     &              .05*(max(alminy-100000./sepret,0.0d0))                      
                                                                                
           almtax = max(0.0d0,almtax-data(39)-addmin-tax)                       
           almtax = max(0.0d0,almtax - data(34))                                
           tax = tax+almtax+addmin                                              
           if(almtax.gt.0) then                                                 
              if(alminy.gt.20000/sepret) almrat=.1d0                            
              if(alminy.gt.60000/sepret) almrat=.2d0                            
              if(alminy.gt.100000/sepret) almrat=.25d0                          
           endif                                                                
           rach=0.                                                              
           raed=0.                                                              
           raira=0.                                                             
           if(cded.lt.1.and.taxinc.eq.0.                                        
     & and.((asset.gt.0.and.asset.lt.data(59)+data(60)).or.                     
     & data(58).gt..5*agi.and.agi.gt.0)) rach=-.5*almrat                        
           if(pdical.eq.1.and.cded.lt.1.and.taxinc.eq.0) then                   
              raed=.03*almrat                                                   
              if(data(48).gt..01*agix) raed=.04*almrat                          
           endif                                                                
c          if(iralim.gt.0.and.taxinc.eq.0) raira=-almrat                        
           almrat=almrat+rach+raed+raira                                        
         else                                                                   
           tax = tax+addmin                                                     
         endif                                                                  
         if(addmin.gt.0.and.data(81).gt.offset.and.                             
     &  offset.gt.10000/sepret) rate=rate*(1-.15*.5)                            
      endif                                                                     
      if (lawyr.eq.1982) then                                                   
         offset = .5*(tax+data(39)+data(40)+data(42))                           
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if(taxbc.le.chcr + candid + elder + data(38)) then                     
            credm = chcr + candid + elder +data(38)- taxbc                      
         else                                                                   
            credm = 0.                                                          
         endif                                                                  
c         credm = chcr+candid+elder+data(38)                                    
         if(data(155).gt.0) then                                                
          addmin = max(0.0d0,(data(81)-offset)*.15)                             
          addmin = max(0.0d0,addmin - min(.15*data(116),addmin))                
          addmin = max(0.0d0,addmin-credm)                                      
          if(addmin.gt.0.and.data(81).gt.offset.and.                            
     &  offset.gt.10000/sepret) rate=rate*(1-.15*.5)                            
         endif                                                                  
         tax = tax+addmin                                                       
         alminy = agi - excess - zbr - amex + capded + exded                    
         almtax = .1*(max(alminy-20000./sepret,0.0d0))+                         
     &            .1*(max(alminy-60000./sepret,0.0d0))                          
         almtax=max(0.0d0,almtax-taxaft-addmin-data(39))                        
         tax=tax+almtax                                                         
         almr=0.                                                                
         if(almtax.gt.0..and.alminy.gt.20000/sepret) almr=.1                    
         if(almtax.gt.0..and.alminy.gt.60000/sepret) almr=.2                    
         pexc = 0.                                                              
         if(excess.gt.0) pexc = 1.                                              
         pexded=0.                                                              
         if(exded.gt.0.and.prfddy.gt.0) pexded = 1.                             
         almrat=almr*(1-pexc*(pchar*.5-pdical*.03)                              
     &         +pexded*(pchar*.5-.6*(1+pdical*.03)))                            
         if(zbr.gt.0)  almrat=almrat-almr*(1+pdical*.03)                        
      endif                                                                     
      if (lawyr.ge.1983) then                                                   
         if(mstat.eq.1.or.mstat.eq.4.or.mstat.eq.7) then                        
          offset = 30000.                                                       
         else                                                                   
          offset = 40000./sepret                                                
         endif                                                                  
         if(cded.gt.0) then                                                     
           prfded = max(0.0d0,edical-.05*agix)+char+data(61)+data(116)          
         else                                                                   
           prfded = data(116)                                                   
           if(lawyr.eq.1986) prfded = charni+data(116)                          
         endif                                                                  
         pref = capded+data(81)+(1.-caprat)*max(0.0d0,data(18))                 
         if(fullcg.lt.0) pref = fullcg-capgn+data(81)+                          
     & (1.-caprat)*max(0.0d0,data(18))                                          
         alminy = max(0.0d0,agi-prfded+pref)                                    
         almtax = .2*max(0.0d0,alminy-offset)                                   
         if(almtax.gt.0) almrat=.2d0                                            
         if(cded.lt.1.and.zbr.gt.0) almrat = 0.                                 
         if ((almtax-data(34)).gt.tax.and.almtax.gt.0.) then                    
            tax = almtax -min(almtax,data(34))                                  
         endif                                                                  
      endif                                                                     
      if(lawyr.ge.1983) almtax = max(0.0d0,tax-taxaft)                          
      palm=0                                                                    
      ralm=0.                                                                   
      if(almtax.gt.0) palm= 1                                                   
      if(palm.gt.0.) then                                                       
        ralm=almrat*(1+.5*pssa)*100                                             
        if(punemp+pssa.le.0.and.pira.gt.0.and.pchar+pdical.le.0..and.           
     &   cded.gt.0) ralm=0.                                                     
        rate=ralm+reic                                                          
        if(zbr.gt.0.and.lawyr.lt.1982)then                                      
              rate=0.                                                           
              if(peic.eq.1) rate=reic                                           
        endif                                                                   
        if(zbr.eq.0)rate=ralm+reic                                              
        if(cded.gt.0.and.char.gt.0.and.agi.gt.0.and.lawyr.ne.1982)then          
         if(data(58).gt..5*agi)  rate=.5*rate                                   
         if(data(58).lt..5*agi.and.                                             
     &      (.5*agi.lt.data(59)+data(60).or.                                    
     &        (unchar.lt.data(59)+data(60).and.unchar.gt.0.)))                  
     &     rate=.5*rate                                                         
        endif                                                                   
      endif                                                                     
      if(palm.gt.0.and.cded.gt.0..and.pdical.gt.0.and.agi.gt.0.) then           
          if(lawyr.ge.1983) then                                                
             if(data(48).lt..01*agix) rate=rate*(1+.05)                         
             if(data(48).gt..01*agix) rate=rate*(1+.06)                         
          else                                                                  
             if(data(48).lt..01*agix) rate=rate*(1+.03)                         
             if(data(48).gt..01*agix) rate=rate*(1+.04)                         
          endif                                                                 
      endif                                                                     
      if(palm.gt.0.and.pira.gt.0) rate=reic                                     
      if(palm.gt.0.and.punemp.gt.0.and.agi.gt.0.) rate=1.5*ralm                 
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
      eitc = earncr                                                             
      if (tax.lt.eitc) then                                                     
         if (tax.gt.0.) eitc = tax                                              
         if (tax.le.0.) eitc = 0.                                               
      endif                                                                     
      taxsoi = taxaft - eitc                                                    
      taxnoa = taxbc - crdnoa - earncr                                          
      tax = tax - earncr                                                        
      pretax = max(regtax,altax,almtax,avrtax,(tax+eitc+credit))                
      if(palm.gt.0) ralm = ralm - rgrate                                        
      return                                                                    
      end                                                                       
c ******************************************************************************
c ******************************************************************************
c   Tax years 1986-2023, includes changes in the Tax Reform Acts of             
c   1986 and 97. (updated 04/15/21)                                             
c   diff between fed21a.for & fed21b.for: < $150k AGI limit for the unemployment
c   compensation exclusion                                                      
c   lawend = 2021                                                               
c ******************************************************************************
c ******************************************************************************
c                                                                               
      subroutine law87(data,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      common /xndxac/ xndxa(1981:2023)                                          
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /alm/ almsp,almr1,almr2                                            
      common /ssmaxa/ ssmax(1960:2029)                                          
      common /user/ zbrack(3,1987:2023),exem(1987:2023),                        
     &crmax(1987:2023,0:3,1:2),ymax(1987:2023,0:3,1:2),                         
     1rtbase(1987:2023,0:3), rtless(1987:2023,0:3),                             
     2chmax(1998:2023),ealim(2001:2023),cphas(7)                                
      common /newshr/                                                           
     &tax,agi,zbr,divall,fullcg,  capgn,capded,schede,coeff,retlim,             
     1iralim,ira,kghlim,keogh,ltg, dislim,adjust,drugs,hins,edical,             
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earny,psinc,exphs,exclnt,         
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,excl,altax,               
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7addprf,rate,chr,statax,fica,c76,pretax,untax,ssagi,excess,                
     8chcred,disab,amex,ssa,tax2, telcr,capinc,tamt1,tamt2,bp,                  
     9dagidw,hoperf,chcr1,wpaycr,dyeic,tenpct,misc,alminc,almrat,regrat,        
     &pded,rded,pexem,rexem,pssa,rssa,pira,rira,pdical,rdical,                  
     &pchar,rchar,pcht,rcht,pchild,rchild,peic,reic,palm,ralm,                  
     &prent,rrent,pmisc,rmisc,pcasu,rcasu,pdisab,rdisab,psave,rsave,            
     &pxmp,rxmp,c133,c134,pold,rold,taxbca,xl38,xl39,xl40,                      
     &amtnon,oldcr,paddcr,raddcr,pedu,redu,xitamt,hope,life,c150,               
     &rent,ymod,taxng,taxaft,taxnoa,taxnon,sch10,sch20,sch25,pdedy,             
     &bppamt,bppeic,crdlst,pwpay,rwpay,pmcare,rmcare,xl46,xl47,amtr5,           
     &amtr15,amtr25,dicare,tax3,setax,chcrbc,zbrst,taxltg,disqy,addmtx,         
     &dedbus,ssearn,sstax1,sstax2,rmear,cares,rcare,eicme,addamt,ssmed,         
     &ptcr,pptcr,rptcr,secded,c195,c196,chcrst,comadd(58)                                                                
c 09.07.2016 please do not change the name c150 in law87                        
      dimension data(255),eapct(2001:2023),exclds(1990:2023)                    
      dimension bbrack(3,1987:2023),almsep(1990:2023),amtsep(1990:2023)         
      dimension pinta(1987:1991),dstded(1987:2023),almspf(2013:2023)            
      dimension phas(1991:2012),zbrmin(1987:2023),                              
     & phctcm(2018:2023),phctch(2018:2023)                                      
      dimension edphls(1998:2023),edphhs(1998:2023),hopelm(1998:2023)           
      dimension edphlm(1998:2023),edphhm(1998:2023),uithrs(1987:2023)           
c pass-through income deduction threshold                                       
      dimension phin(2018:2023,2),phout(2018:2023,2)
c Premium Tax Credit -- form 8962 for yours 2014+
      dimension fpov(2014:2023,2),apov(2014:2023,2),hpov(2014:2023,2)
c
      double precision iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg           
      double precision life,hope,newcr                                          
      integer datayr,sepret,amtage(1990:2023)                                   
      logical in  
      data fpov/
     1  11490.d0,11670.d0,11770.d0,11880.d0,12060.d0,12140.d0,12490.d0,
     1  3*12760.d0,
     2  4020.d0,4060.d0,2*4160.d0,4180.d0,4320.d0,4420.d0,3*4480.d0/
      data apov/
     1  14350.d0,14580.d0,14720.d0,14840.d0,15060.d0,15180.d0,15600.d0,
     1  3*15950.d0,
     2  5030.d0,5080.d0,2*5200.d0,5230.d0,5400.d0,5530.d0,3*5600.d0/
      data hpov/
     1  13230.d0,13420.d0,13550.d0,13670.d0,13860.d0,13960.d0,14380.d0,
     1  3*14860.d0,
     2  4620.d0,4670.d0,2*4780.d0,4810.d0,4970.d0,5080.d0,3*5150.d0/
      data eapct/3*.10d0,20*.150d0/                                             
      data phctch/6*200000.d0/                                                  
      data phctcm/6*400000.d0/                                                  
      data phin/                                                                
     1   157500.d0,160700.d0,163300.d0,164900.d0,170050.d0,182100.d0,                   
     2   315000.d0,321400.d0,326600.d0,329800.d0,340100.d0,364200.d0/                   
      data phout/                                                               
     1   207500.d0,210700.d0,213300.d0,214900.d0,220500.d0,232100.d0,                            
     2   415000.d0,421400.d0,426600.d0,429800.d0,440100.d0,464200.d0/                             
      data zbrmin/4*500.d0,550.d0,5*600.d0,650.d0,3*700.d0,                     
     & 3*750.d0,2*800.d0,2*850.d0,  900.d0,4*950.d0,2*1000.d0,                  
     & 4*1050.d0, 5*1100.d0/                                                    
      data pinta    /.65,.40,.20,.10,.00/                                       
      data almspf    /179500.d0,182500.d0,185400.d0,186300.d0,187800.d0,        
     &                191100.d0,194800.d0,197900.d0,199900.d0,                  
     &                206100.d0,220700.d0/                                                
      data dstded   /4*500.d0,550.d0,3*600.d0,3*650.d0,3*700.d0,                
     &  3*750.d0,2*800.d0,3*850.d0,900.d0,3*950.d0,2*1000.d0,4*1050.d0,         
     &  5*1100.d0/                                                              
      data phas  /100000.,105250.,108450.,111800.,114700.,117950.,              
     &            121200.,124500.,126600.,128950.,132950.,137300.,              
     &            139500.,142700.,145950.,150500.,156400.,159950.,              
     &         2* 166800.,2*169550./                                            
      data bbrack /750., 600., 750., 750., 600., 750., 750., 600., 750.,        
     &             800., 650., 800., 850., 650., 850., 900., 700., 900.,        
     &             900., 700., 900., 950., 750., 950., 950., 750., 950.,        
     &            1000., 800.,1000.,1000., 800.,1000.,1050., 850.,1050.,        
     &            1050., 850.,1050.,1100., 850.,1100.,1100., 900.,1100.,        
     &            1150., 900.,1150.,1150., 950.,1150.,1200., 950.,1200.,        
     &            1250.,1000.,1250.,1250.,1000.,1250.,1300.,1050.,1300.,        
     &            1350.,1050.,1350.,1400.,1100.,1400.,1400.,1100.,1400.,        
     &            1450.,1150.,1450.,1450.,1150.,1450.,1500.,1200.,1500.,        
     &            1550.,1200.,1550.,1550.,1250.,1550.,1550.,1250.,1550.,        
     &            1550.,1250.,1550.,1600.,1300.,1600.,1650.,1300.,1650.,        
     &            1650.,1300.,1650.,1700.,1350.,1700.,1750.,1400.,1750.,        
     &            1750.,1400.,1750./                                            
      data edphls /4*40000.d0,2*41000.d0,42000.d0,43000.d0,45000.d0,            
     &    47000.d0,  48000.d0,2*50000.d0,51000.d0,52000.d0,53000.d0,            
     &    54000.d0,2*55000.d0,  56000.d0,57000.d0,58000.d0,4*59000.d0/          
      data edphhs /4*50000.d0, 2*51000.d0,52000.d0,53000.d0,55000.d0,           
     &    57000.d0,  58000.d0, 2*60000.d0,61000.d0,62000.d0,63000.d0,           
     &    64000.d0,2*65000.d0,   66000.d0,67000.d0,68000.d0,4*69000.d0/         
      data edphlm /4*80000.d0,   82000.d0,   83000.d0,   85000.d0,              
     &    87000.d0,  90000.d0,   94000.d0,   96000.d0,2*100000.d0,              
     &   102000.d0, 104000.d0,  107000.d0,  108000.d0,2*110000.d0,              
     &   112000.d0, 114000.d0,  116000.d0, 4*118000.d0/                         
      data edphhm /4*100000.d0, 102000.d0,  103000.d0,  105000.d0,              
     &   107000.d0,  110000.d0, 114000.d0,  116000.d0,2*120000.d0,              
     &   122000.d0,  124000.d0, 127000.d0,  128000.d0,  130000.d0,              
     &   131000.d0,  132000.d0, 134000.d0,  136000.d0,4*138000.d0/              
      data hopelm/8*1000.d0,2*1100.d0,1200.d0,2*2500.d0,13*2000.d0/             
      data exclds /6*1000.d0,2*1300.d0,5000.d0,5100.d0,5200.d0,5350.d0,         
     &       5500.d0,5600.d0,  5750.d0,5850.d0,6050.d0,6250.d0,6400.d0,         
     &     2*6700.d0,6800.d0,  6950.d0,7150.d0,7250.d0,7400.d0,7400.d0,         
     &       7500.d0,7600.d0,  7700.d0,7800.d0,7900.d0,2*8200.d0/                       
      data almsep/                                                              
     &     3* 20000.d0, 8* 22500.d0, 2* 24500.d0, 3* 29000.d0,                  
     &        31275.d0,    33125.d0,    34975.d0,    35475.d0,                  
     &        36225.d0,    37225.d0,    39375.d0,    40400.d0,                  
     &        41050.d0,    41700.d0,    41900.d0,    42250.d0,                  
     &        54700.d0,    55850.d0,    56700.d0,    57300.d0,
     &        59050.d0,    63250.d0/                  
      data amtsep/                                                              
     &     3*155000.d0, 8*165000.d0, 2*173000.d0, 3*191000.d0,                  
     &       200100.d0,   207500.d0,   214900.d0,   216900.d0,                  
     &       219900.d0,   223900.d0,   232500.d0,   238550.d0,                  
     &       242450.d0,   246250.d0,   247450.d0,   249450.d0,                  
     &       718800.d0,   733700.d0,   745200.d0,   752800.d0,
     &       776100.d0,   831150.d0 /                               
c      data amtage /16*14,2*18,14*24/                                           
      data amtage /16*14,2*18,10*24,6*0/                                        
      data uithrs /22*0.d0,2400.d0,10*0.d0,10200.d0,3*0.d0/                     
c Public Law 116-94, Div O, section 501, suspended the special exemption limit  
c that would have applied in 2019 (and retroactively in 2018) to certain children
c please change lawend to 2024 when 2024 update comes up  
      lawend = lawyr                                                            
      if(lawyr.gt.2023) lawend = 2023                                           
      gencr = 0.                                                                
      xndx = xndxa(lawyr)                                                       
      datayr = int(data(103))                                                   
      blind = data(09)+data(10)                                                 
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)                     
c  Where MSTAT is data(2)                                                       
c       V1    is the value of Filing if single                                  
c       V2    is the value of Filing if filing jointly                          
c       V3    is the value of Filing if head of household                       
c       V4    is the value of Filing if filing separately                       
c                                                                               
c  Marital status and sepret                                                    
      mstat = int(data(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      nfile = int(filing(mstat,1.,2.,3.,2.))                                    
      if(lawyr.le.lawend) then                                                  
        exema  = exem(lawyr)                                                    
        zbrmia = zbrmin(lawyr)                                                  
        zbr= zbrack(nfile,lawyr)/sepret+bbrack(nfile,lawyr)*blind               
c if you paid real estate taxes in 2008 or in 2009                              
       if(lawyr.eq.2008.or.lawyr.eq.2009)                                       
     &  zbr = zbr + min(data(51),data(7)*500.)                                  
c 2009 and 2010 additional Motor Vehicle Tax paid                               
       if((lawyr.ge.2009.and.lawyr.le.2010).and.data(55).gt.0)                  
     &  zbr = zbr + data(55)                                                    
        if(lawyr.ge.1998) hplm = hopelm(lawyr)                                  
        if(lawyr.ge.1991.and.lawyr.le.2012) phasa  = phas(lawyr)                
        dstdea = dstded(lawyr)                                                  
        if(lawyr.ge.1990) exds = exclds(lawyr)                                  
        if(lawyr.ge.1990) almspr = almsep(lawyr)                                
        if(lawyr.ge.1990) amtsp = amtsep(lawyr)                                 
      else                                                                      
        exema  = exem(lawend)*xndx/xndxa(lawend)                                
        zbrmia = zbrmin(lawend)*xndx/xndxa(lawend)                              
        zbr=(zbrack(nfile,lawend)/sepret+bbrack(nfile,lawend)*blind)*           
     &     xndx/(lawend)                                                   
        dstdea = dstded(lawend)*xndx/xndxa(lawend)                              
        hplm = hopelm(lawend)*xndx/xndxa(lawend)                                
        exds = exclds(lawend)*xndx/xndxa(lawend)                                
        almspr = almsep(lawend)*xndx/xndxa(lawend)                              
        amtsp = amtsep(lawend)*xndx/xndxa(lawend)                               
      endif                                                                     
      capded = 0.                                                               
c  Income terms used in imputation modules (see taxsim.ndx)                     
c  Long Term CAPITAL GAINS                                                      
c  1987-1996 gains treated as ordinary income, 28% top rate                     
c  1997-2000 20% maximum rate after 5/3/97 (10% for 15% bracket)                
c  Beginning 2001, 18% maximum rate (8% for 15% bracket) for assets             
c  held 5 years or more                                                         
c  For 1997, 1/3 of LTG changed to short to reflect transition year             
c  and holding period of 18 months after Jun97; ignore collectibles             
c                                                                               
      gshort = data(68)                                                         
      glong = data(70)                                                          
      fullcg = gshort+glong                                                     
      if(lawyr.ge.1997) fullcg = fullcg + data(18)                              
      capgn = fullcg                                                            
      capgn = max(capgn,-3000.0d0/sepret)                                       
      ltg = 0.                                                                  
      if(lawyr.ge.1997.and.fullcg.gt.0.) then                                   
         if(glong+data(18).gt.0..and.gshort.ge.0.) ltg = glong+data(18)         
         if(glong+data(18).gt.0..and.gshort.lt.0.) ltg = fullcg                 
      endif                                                                     
c HDP                                                                           
      if(data(176)+data(177).gt.0) then                                         
        divall = data(12)                                                       
        divq = data(12) - data(177)                                             
        divo = data(177)                                                        
      else                                                                      
        divall = data(12)                                                       
        divq = .67*data(12)                                                     
        divo = .33*data(12)                                                     
      endif                                                                     
      if(lawyr.ge.2003) then                                                    
        if(ltg.ge.0.0d0) then                                                   
          ltg = ltg + divq                                                      
        else                                                                    
          ltg = divq                                                            
        endif                                                                   
      endif                                                                     
c  Schedule E is given without rent income or loss here                         
      schede = data(74)+data(75)+data(76)+data(77)+data(78)+data(79)            
     & +data(213)                                                               
      rent = data(73)                                                           
      if(rent.ge.0) schede = schede+rent                                        
c extnd(86) : use data(142) instead of schede                                   
      if(extnd(86).gt.0.0d0) then                                               
         schede = data(142)                                                     
         rent = 0.                                                              
      endif                                                                     
      untax = data(82)                                                          
c Unemployment compensation exclusion -- ARRA 2009                              
      if(lawyr.eq.2009.and.extnd(44).eq.0.and.untax.gt.0)                       
     & untax = max(0.0d0,untax -uithrs(lawyr))                                  
      d17 = data(17)+data(211)+data(214)+data(212)+data(215)+data(213)          
      ti = capgn+data(11)+divall+data(14)+data(20)+                             
     & data(22)+data(23)+data(72)+schede+(d17-data(213))+                       
     & data(21)+data(24)+data(19)                                               
      if(lawyr.ne.2020) ti = ti + untax                                         
c  Keoughs & ira                                                                
c  next 2 c lines is for heritage                                               
      retlim = max(0.0d0,.15*(d17+data(76)+data(21))) +                         
     & .15*max(data(145)-data(114),0.0d0)                                       
      kghmax = 30000.*data(7)                                                   
      keogh = min(retlim,kghmax,data(28))                                       
      if(extnd(86).gt.0.0d0)  keogh = data(28)                                  
      ira = 0.                                                                  
      iramax = 2000.                                                            
      if(lawyr.ge.2002.and.lawyr.le.2004) iramax = 3000.                        
      if(lawyr.ge.2005.and.lawyr.le.2007) iramax = 4000.                        
      if(lawyr.ge.2008.and.(lawyr.le.2012.or.extnd(2).eq.1))                    
     & iramax = 5000.                                                           
      if(lawyr.ge.2013.and.lawyr.le.2015) iramax = 5500.                        
      if(lawyr.gt.2015) iramax = 5500*xndxa(lawyr)/xndxa(2015)                  
c for joint returns                                                             
      if(mstat.eq.2) then                                                       
        if(lawyr.le.1996) then                                                  
          wife =min(data(119),data(120))                                        
          husb =max(data(119),data(120),data(11)+d17-wife)                      
          husmax = min(husb,iramax)                                             
          wifmax = min(wife,iramax)                                             
          if (wifmax.lt.250.) wifmax = 250.                                     
          iramax = husmax + wifmax                                              
        else                                                                    
          iramax = data(7)*iramax                                               
        endif                                                                   
      endif                                                                     
      ira = min(iramax,data(29))                                                
c Other adjustments                                                             
      exagi = max(0.0d0,ti-15000.)                                              
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      disab = min(data(25),dislim)                                              
      pdisab =0.                                                                
      if(disab.lt.data(25).and.dislim.gt.0) pdisab=1.                           
      amov = 0.                                                                 
      if(lawyr.ge.1994) amov = data(26)                                         
      if(extnd(87).gt.0) setax = data(43)                                       
c Earned income                                                                 
      earny = max(0.0d0,data(11) + (d17-data(213)) + data(21)-.5*setax)         
      if(lawyr.eq.2011.or.lawyr.eq.2012) then                                   
c 2011-2012 -- 5.65% instead of 7.65%                                           
          if(setax.le..133*ssmax(lawyr)) then                                   
           earny=max(0.0d0,                                                     
     &     data(11)+(d17-data(213))+data(21)-.5751*setax)                       
          else                                                                  
           earny = max(0.0d0,data(11) + (d17-data(213)) + data(21)-             
     &     .5*setax-.133*.0751*ssmax(lawyr))                                    
          endif                                                                 
      endif                                                                     
      earned = earny                                                            
c Total adjustments                                                             
      adjust = disab+keogh+data(30)+data(62)+data(124)+amov+data(27)            
      if(lawyr.ge.1990.and.lawyr.ne.2011.and.lawyr.ne.2012)                     
     & adjust = adjust+.5*setax                                                 
      if(lawyr.eq.2011.or.lawyr.eq.2012) then                                   
c 2011-2012 -- 5.65% instead of 7.65%                                           
          if(setax.le..133*ssmax(lawyr)) then                                   
           adjust = adjust + .5751*setax                                        
          else                                                                  
           adjust = adjust + .5*setax + .133*.0751*ssmax(lawyr)                 
          endif                                                                 
      endif                                                                     
      agi = ti-adjust                                                           
c rate (such as .2 times secondary earnings) (extnd(69))                        
c maximum earning eligible for deduction     (extnd(70))                        
c rate of clawback per 1000 of AGI           (extnd(71))                        
c threshold to start clawback                (extnd(72))                        
      twoded = 0.                                                               
      if (mstat.eq.2) then                                                      
         wife = max(0.d0,min(data(85),data(86)))                                
         sed1 = max(0.d0,                                                       
     &   extnd(69)-max(0.d0,extnd(71)*(agi-extnd(72))/1e3))                     
         twoded = max(0.d0,sed1*min(wife,extnd(70)))                            
      endif                                                                     
      adjust = adjust + twoded                                                  
      agi = agi - twoded                                                        
c Passive loss limitations apply only to rental losses                          
c Non-rental losses are considered allowable if reported by the SOI             
c Pensions in AGI:  data(20)+data(72)   Total pensions:  data(139), not used    
c Rental loss phaseout                                                          
      prent=0.                                                                  
      if(rent.lt.0) then                                                        
         phase1 = 100000./sepret                                                
         phase2 = 150000./sepret                                                
         if(agi.lt.phase1)  rent = max(-25000.0d0/sepret,rent)                  
         if (agi.ge.phase2) rent = 0.                                           
         if (agi.lt.phase2.and.agi.ge.phase1) then                              
c rent = rent*(phase2-agi)/(50000./sepret) -- old calculations                  
c form 8582 Passive activity loss limitations (Part II)                         
            excess = phase2 - agi                                               
            alimit = min(.5*excess,25000.d0/sepret)                             
            arent = -rent                                                       
c 'arent' and 'alimit' are positive amounts                                     
            rent = -min(arent,alimit)                                           
            prent=1                                                             
         endif                                                                  
         if(extnd(58).gt.0) prent = 0                                           
         ti = ti + rent                                                         
         agi = agi + rent                                                       
         schede = schede + rent                                                 
      endif                                                                     
c Phaseout of ira                                                               
      phaira = filing(mstat,25000.,40000.,25000.,20000.)*xndx                   
      if(lawyr.eq.1997) phaira=filing(mstat,35000.,50000.,35000.,35000.)        
      if(lawyr.eq.1998) phaira=filing(mstat,40000.,60000.,40000.,40000.)        
      if(lawyr.eq.1999) phaira=filing(mstat,41000.,61000.,41000.,41000.)        
      if(lawyr.eq.2000) phaira=filing(mstat,42000.,62000.,42000.,42000.)        
      if(lawyr.eq.2001) phaira=filing(mstat,43000.,63000.,43000.,43000.)        
      if(lawyr.eq.2002) phaira=filing(mstat,44000.,64000.,44000.,44000.)        
      if(lawyr.eq.2003) phaira=filing(mstat,50000.,70000.,50000.,50000.)        
      if(lawyr.eq.2004) phaira=filing(mstat,55000.,75000.,55000.,55000.)        
      if(lawyr.eq.2005) phaira=filing(mstat,60000.,80000.,60000.,60000.)        
      if(lawyr.eq.2006) phaira=filing(mstat,60000.,85000.,60000.,85000.)        
      if(lawyr.eq.2007)phaira=filing(mstat,62000.,103000.,62000.,62000.)        
      if(lawyr.eq.2008)phaira=filing(mstat,63000.,105000.,63000.,63000.)        
      if(lawyr.eq.2009)phaira=filing(mstat,65000.,105000.,65000.,65000.)        
      if(lawyr.eq.2010)phaira=filing(mstat,66000.,109000.,66000.,66000.)        
      if(lawyr.eq.2011)phaira=filing(mstat,66000.,110000.,66000.,66000.)        
      if(lawyr.eq.2012)phaira=filing(mstat,68000.,112000.,68000.,68000.)        
      if(lawyr.eq.2013)phaira=filing(mstat,69000.,115000.,69000.,69000.)        
      if(lawyr.eq.2014)phaira=filing(mstat,70000.,116000.,70000.,70000.)        
      if(lawyr.ge.2015.and.lawyr.le.2016)                                       
     &                 phaira=filing(mstat,71000.,118000.,71000.,71000.)        
      if(lawyr.ge.2017) then                                                    
      phaira=filing(mstat,71000.,118000.,71000.,71000.)*xndx/xndxa(2016)        
      endif                                                                     
      range = 10000.                                                            
      agira=agi                                                                 
      if (agi.gt.phaira) then                                                   
         agira=agi                                                              
         ira = ira*(1.-(agi-phaira)/range)                                      
         if (ira.lt.0.) ira = 0.                                                
      endif                                                                     
      if(extnd(86).gt.0.0d0)  ira = data(29)                                    
      agi = agi - ira                                                           
      adjust = adjust + ira                                                     
c SSB in agi                                                                    
      ssa = max(0.0d0,data(91))                                                 
      ssagi = 0.                                                                
      pssa=0.                                                                   
      if (ssa.gt.0.) then                                                       
         ymod = agi+data(41)+.5*ssa                                             
         if(lawyr.eq.2020) ymod = ymod + data(82)                               
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)                         
         if(extnd(17).ne.0.0d0) ssexcl =                                        
     &    filing(mstat,25000.,32000.,25000.,0.)*xndxa(lawyr)/xndxa(1984)        
         if (lawyr.le.1993) ssagi = min(ssa,max(0.0d0,ymod-ssexcl))*.5          
         if (lawyr.ge.1994) then                                                
             xlin9 = max(0.0d0,ymod-ssexcl)                                     
             xlin11 = max(0.0d0,xlin9 -                                         
     &       filing(mstat,9000.,12000.,9000.,0.))                               
             xlin13 = .5 *                                                      
     &        min(xlin9,filing(mstat,9000.,12000.,9000.,0.))                    
             xlin14 = min(xlin13, .5*ssa)                                       
            ssagi = min(.85*ssa, xlin14 + .85*xlin11)                           
c Next formulas have economics sense                                            
c           ssexcl1 =  ssexcl+filing(mstat,9000.,12000.,9000.,0.)               
c           if(ymod.ge.ssexcl.and.ymod.le.ssexcl1) then                         
c            ssagi = .5*(ymod-ssexcl,ssa)                                       
c           else if(ymod.gt.ssexcl1) then                                       
c            ssagi = min(.85*(ymod-ssexcl1)+.5(ssexcl1-ssexcl),.85*ssa)         
c           endif                                                               
         endif                                                                  
         if(extnd(86).gt.0.0d0.and.sepret.eq.2) ssagi = data(92)                
         agi = agi + ssagi                                                      
         ti = ti + ssagi                                                        
         if(lawyr.ge.1994) then                                                 
           if(ssagi.gt.0.and..85*ssa.gt.xlin14 + .85*xlin11) pssa = 1           
         else                                                                   
           if(ssa.gt.ymod-ssexcl.and.ymod.gt.ssexcl) pssa=1                     
         endif                                                                  
      endif                                                                     
      pssa1=0.                                                                  
      pssa2=0.                                                                  
      if(pssa.eq.1.and.lawyr.ge.1994) then                                      
       if(xlin9.gt.filing(mstat,9000.,12000.,9000.,0.))then                     
          pssa1=1                                                               
       else if(xlin9.lt.filing(mstat,9000.,12000.,9000.,0.).and.                
     &   xlin13.lt..5*ssa) then                                                 
          pssa2=1.                                                              
        endif                                                                   
      endif                                                                     
      if(lawyr.le.1993) pssa2=pssa                                              
      dagidw = 1. + pssa1*.85 + pssa2*.5 + pdisab                               
     &+ prent*abs(max(data(73),-25000.0d0/sepret))/(50000.0d0/sepret)           
c 2020 CARES has $10200 unemployment exemption for a taxpayer(and spouse) if mod
      if(lawyr.eq.2020.and.untax.gt.0.d0) then                                  
        if(agi.lt.150000.d0) then                                               
           exclw = min(data(180),uithrs(lawyr))                                 
           exclh = max(0.d0,min(untax - data(180),uithrs(lawyr)))               
           excl = exclw + exclh                                                 
           untax = untax - excl                                                 
        endif                                                                   
        agi = agi + untax                                                       
        ti = ti + untax                                                         
      endif                                                                     
      agix = max(0.0d0,agi)                                                     
c Itemized Deductions                                                           
c Charitable contributions                                                      
      pchar=0.                                                                  
      pchar1=0.                                                                 
      pchar2=0.                                                                 
      cash = data(58)                                                           
      asset = data(59)+data(60)                                                 
      alim50 = .5*agix                                                          
c For 2020-21, a temporary suspension of certain limitations that apply to cash 
      if(lawyr.eq.2020.or.lawyr.eq.2021) alim50 = 1.e20                         
      unchar = 0.                                                               
      if (agi.lt.0.) then                                                       
         cash = 0.                                                              
         asset = 0.                                                             
      else                                                                      
         if (cash.gt.alim50) then                                               
            cash = alim50                                                       
            asset = 0.                                                          
            pchar1=1                                                            
         else                                                                   
            unchar = alim50 - cash                                              
            if(asset.gt..3*agi.and.unchar.gt..3*agi) pchar2=1                   
            if(unchar.lt.asset.and.unchar.lt..3*agi) pchar1=1                   
c            asset = min(asset,.3*agi,unchar)                                   
c            asset = max(0.0d0,asset)                                           
         endif                                                                  
      endif                                                                     
      asset = min(.3*agix,asset)                                                
      char = min(alim50,cash+asset)                                             
      char = max(0.0d0,char)                                                    
      pchar=pchar1+pchar2                                                       
c Miscelleneous deduction                                                       
      misc = data(63)                                                           
      misc = max(0.0d0,misc-.02*agix)                                           
c TCJA eliminates misc ded subject to 2% floor                                  
      if(lawyr.ge.2018.and.lawyr.le.2025) misc = 0.d0                           
      pmisc=0                                                                   
      if(misc.gt.0) pmisc=1                                                     
c Medical Deduction                                                             
      edical = data(47)+data(48)+data(49)                                       
      if((lawyr.ge.2013.and.lawyr.le.2016).and.data(9).lt.1) then               
         edical = max(0.0d0,edical-.1*agix)                                     
      else if(lawyr.le.2018) then                                               
         edical = max(0.0d0,edical-.075*agix)                                   
      else                                                                      
         edical = max(0.0d0,edical-.1*agix)                                     
      endif                                                                     
c Casuaty or Theft Losses                                                       
      casu = max(0.0d0,data(61)-100.)                                           
      casu = max(0.0d0,casu-.1*agix)                                            
      if(lawyr.eq.2009) casu = max(0.0d0,data(61)-max(500.0d0,.1*agix))         
c Interest deduction                                                            
      persin = min(data(57),2000.0d0)                                           
      if (datayr.ge.1987) persin=data(121)                                      
      if (lawyr.ge.1987.and.lawyr.lt.1991) then                                 
         persin = pinta(lawyr)*persin                                           
      else                                                                      
         persin = 0.                                                            
      endif                                                                     
      busint = max(0.0d0,data(57)-persin)                                       
      xid = max(0.0d0,divall+data(14)+capgn)                                    
      dedint = min(xid,busint)                                                  
      xmov = data(26)                                                           
      if (lawyr.ge.1994) xmov = 0                                               
      if(lawyr.le.2017) then                                                    
         sttax = data(50)                                                       
         if(lawyr.ge.2004.and.lawyr.le.2013) sttax = max(sttax,data(52))        
         deduc1 = char+sttax+data(51)+data(54)+data(56)+                        
     &   misc+busint+persin+data(66)+xmov                                       
      else                                                                      
c 2018+ state and local taxes and Real estate property taxes                    
c and Personal property taxes are now capped at $10K on Sch A                   
c         sttax = min(10000.d0/sepret,data(51)+data(50)+data(54))               
c         deduc1 = sttax + data(56)+char+busint+persin+data(66)                 
         sttax=data(51)+data(50)+data(54)                                       
         stxlim= 10000.d0/sepret                                                
         if(extnd(8).gt. 0) stxlim=extnd(8)/sepret                              
         if(extnd(8).eq.-1) stxlim=0                                            
         sttax=min(stxlim,sttax)                                                
         deduc1 = sttax + data(56)+char+busint+persin+data(66)                  
      endif                                                                     
c Motor Vehicle tax is a part of itemized deductions                            
      if(lawyr.eq.2009.or.lawyr.eq.2010) deduc1 = deduc1+data(55)               
      dedint = data(56)+busint+persin                                           
      deduc2 = casu+edical+data(53)                                             
c      write(16,*) 'deduc1 deduc2 in fed',deduc1,deduc2                         
                                                                                
c deducp - total amount of item. deductions before phaseout.                    
c Needed for state tax calculator                                               
      deducp = deduc1+deduc2                                                    
c Deductions phase-out indicator                                                
      pded = 0.                                                                 
      dedphs = 0.                                                               
      dlim1 = 0.                                                                
      dlim2 = 0.                                                                
      if (lawyr.ge.1991.and.lawyr.le.2017) then                                 
c Pease Limitations; no limitations 2018+                                       
         if(lawyr.le.2012) then                                                 
            phase = phasa/sepret                                                
         else if (lawyr.eq.2013) then                                           
            phase = filing(mstat,250000.,300000.,275000.,150000.)               
         else if (lawyr.eq.2014) then                                           
            phase = filing(mstat,254200.,305050.,279650.,152525.)               
         else if (lawyr.eq.2015) then                                           
            phase = filing(mstat,258250.,309900.,284050.,154950.)               
         else if (lawyr.eq.2016) then                                           
            phase = filing(mstat,259400.,311300.,285350.,155650.)               
         else if (lawyr.eq.2017) then                                           
            phase = filing(mstat,261500.,313800.,287650.,156900.)               
         endif                                                                  
         dlim1 = .03*max(0.0d0,agi-phase)                                       
         dlim2 = .8*max(0.0d0,deduc1-data(57)-data(168))                        
         if(lawyr.eq.2006.or.lawyr.eq.2007)then                                 
            dlim1 = 2*dlim1/3                                                   
            dlim2 = 2*dlim2/3                                                   
         endif                                                                  
         if(lawyr.eq.2008.or.lawyr.eq.2009) then                                
            dlim1 = dlim1/3                                                     
            dlim2 = dlim2/3                                                     
         endif                                                                  
         if(lawyr.ge.2010.and.lawyr.le.2012) then                               
            dlim1 = 0.                                                          
            dlim2 = 0.                                                          
         endif                                                                  
         dedphs = min(dlim1,dlim2)                                              
         deduc1 = deduc1 - dedphs                                               
c       write(16,*) 'deduc1 after phaseout in fed',deduc1                       
                                                                                
         if(dedphs.gt.0.and.dedphs.lt.dlim2) pded = 1                           
         if(dedphs.gt.0.and.dedphs.lt.dlim2) pdedy = 1                          
         if((pchar.eq.1.or.pmisc.eq.1).and.dedphs.eq.dlim2.                     
     &    and.dedphs.gt.0) pded=1                                               
      endif                                                                     
      deduc = max(0.0d0,deduc1+deduc2)                                          
c MSF wants a limit for itemized deductions                                     
      if(extnd(61).gt.0) deduc = min(deduc,extnd(61))                           
      if(lawyr.le.lawend) then                                                  
       c141 = zbrack(1,lawyr)                                                   
       if(gjtrra.ne.0.0d0.and.(mstat.eq.2.or.sepret.eq.2)) then                 
        if(lawyr.eq.2003) zbr= 7950.d0/sepret+bbrack(nfile,lawyr)*blind         
        if(lawyr.eq.2004) zbr= 8100.d0/sepret+bbrack(nfile,lawyr)*blind         
       endif                                                                    
      else                                                                      
       c141 = zbrack(1,lawend) *xndx/xndxa(lawend)                              
      endif                                                                     
c   Zero bracket amount, includes calculations for dependent returns            
      earnkd = data(11)+max(0.0d0,d17-data(124))                                
      if(lawyr.ge.1998.and.lawyr.le.2005) earnkd = earnkd+250.                  
      if(lawyr.ge.2006.and.lawyr.le.2012) earnkd = earnkd+300.                  
      if(lawyr.ge.2013.and.lawyr.le.2021) earnkd = earnkd+350. 
      if(lawyr.ge.2022) earnkd = earnkd+400. 
      if (data(105).gt.0.)zbr = min(zbr,max(zbrmia,earnkd))                     
      if(extnd(39).gt.0.) then                                                  
       if(mstat.eq.1.or.mstat.eq.3.or.mstat.eq.6)zbr = zbr + extnd(39)          
       if(mstat.eq.2.or.mstat.eq.5) zbr = zbr + 2*extnd(39)                     
       if(mstat.eq.4.or.mstat.eq.7) zbr = zbr + 1.5*extnd(39)                   
      endif                                                                     
      if(extnd(42).gt.0.and.extnd(43)-extnd(42).gt.0) zbr =                     
     & zbr*(1-twn((agi-extnd(42)/extnd(43)-extnd(42)),0.0d0,1.0d0))             
c zbrst for state purposes                                                      
      zbrst = zbr                                                               
c  Itemized Deductions                                                          
      cded = 0.                                                                 
      yad = agi                                                                 
      excess = 0.                                                               
      if(data(4).eq.-1.or.data(4).eq.3) zbr = 0.                                
      if(data(4).eq.-2.or.data(4).eq.3) deduc = 0.                              
      if(data(4).eq.1.and.sepret.eq.2) zbr = 0.                                 
      if(data(4).eq.2.and.sepret.eq.2) then                                     
         deduc = 0.                                                             
         deducp = 0                                                             
      endif                                                                     
      zbr = max(0.0d0,zbr+extnd(75))                                            
      cas = 0.d0                                                                
c 2021 take up to $300 ($600 for joint) cash contributions if stded             
      if(lawyr.eq.2021) cas = min(300.d0*data(7),data(58))                      
      if ((deduc.gt.zbr+cas.and.data(4).ge.0).or.data(4).eq.-1) then            
         cded = 1.                                                              
         yad = yad-deduc+zbr+cas                                                
         excess = deduc-zbr-cas                                                 
      else if(data(4).eq.-3) then                                               
c Always take deductions as max(item,zbr+cas) if data(4)=-3                     
         ded = max(deduc,zbr+cas)                                               
         if(ded.ne.zbr+cas) then                                                
           cded = 1.                                                            
         else                                                                   
           cded = 0.                                                            
         endif                                                                  
         yad = agi-ded+zbr+cas                                                  
      else                                                                      
         deduc = 0.                                                             
         yad = yad-cas                                                          
      endif                                                                     
c 2020 take up to $300/sepret cash contributions if you take stded              
      if(cded.eq.0.and.lawyr.eq.2020.and.data(58).gt.0.d0) then                 
         agi  = agi - min(300.d0/sepret,data(58))                               
         yad = yad - min(300.d0/sepret,data(58))                                
      endif                                                                     
      exemps = data(7)+data(8)                                                  
c No exemption for dependent returns                                            
      xmp = 1 + data(08)                                                        
c extnd(74) -- no exemption for a spouse                                        
      if(mstat.eq.2) xmp = xmp + (1-extnd(74))                                  
c      xmp = data(07)+data(08)                                                  
      amex = exema*xmp                                                          
      if(extnd(85).gt.0) then                                                   
         amex = max(0.0d0,amex - data(7)*exema)                                 
         exemps = exemps - data(7)                                              
      endif                                                                     
      if(lawyr.ge.2018) amex = 0.                                               
c Exemption phaseout                                                            
      ratio = 0.                                                                
      exmphl = 0.                                                               
      if (in(lawyr,1991,1996)) then                                             
         exmphl =                                                               
     &     filing(mstat,100000.,150000.,125000.,75000.)*xndx/1.143              
         if (agi.gt.exmphl) then                                                
           ratio = 0.02*max(0.0d0,(agi-exmphl)/(2500./sepret))                  
           amex = max(amex*(1.-ratio),0.0d0)                                    
         endif                                                                  
      elseif (lawyr.ge.1997.and.lawyr.le.2017)then                              
         if (lawyr.le.1998)                                                     
     &exmphl = filing(mstat,124500.,186800.,155650.,93400.)                     
         if (lawyr.eq.1999)                                                     
     &exmphl = filing(mstat,126600.,189950.,158300.,94975.)                     
         if (lawyr.eq.2000)                                                     
     &exmphl = filing(mstat,128950.,193400.,161150.,96700.)                     
         if (lawyr.eq.2001)                                                     
     &exmphl = filing(mstat,132950.,199450.,166200.,99725.)                     
         if (lawyr.eq.2002)                                                     
     &exmphl = filing(mstat,137300.,206000.,171650.,103000.)                    
         if (lawyr.eq.2003)                                                     
     &exmphl = filing(mstat,139500.,209250.,174400.,104625.)                    
         if (lawyr.eq.2004)                                                     
     &exmphl = filing(mstat,142700.,214050.,178350.,107025.)                    
         if (lawyr.eq.2005)                                                     
     &exmphl = filing(mstat,145950.,218950.,182450.,109475.)                    
         if (lawyr.eq.2006)                                                     
     &exmphl = filing(mstat,150500.,225750.,188150.,112875.)                    
         if(lawyr.eq.2007)                                                      
     &exmphl = filing(mstat,156400.,234600.,195500.,117300.)                    
         if(lawyr.eq.2008)                                                      
     &exmphl = filing(mstat,159950.,239950.,199950.,119975.)                    
         if(lawyr.eq.2009.or.lawyr.eq.2010)                                     
     &exmphl = filing(mstat,166800.,250200.,208500.,125000.)                    
         if(lawyr.eq.2011.or.lawyr.eq.2012)                                     
     &exmphl = filing(mstat,169550.,254350.,211950.,127300.)                    
         if(lawyr.eq.2013)                                                      
     &exmphl = filing(mstat,250000.,300000.,275000.,150000.)                    
         if(lawyr.eq.2014)                                                      
     &exmphl = filing(mstat,254200.,305050.,279650.,152525.)                    
          if(lawyr.eq.2015)                                                     
     &exmphl = filing(mstat,258250.,309900.,284050.,154950.)                    
          if(lawyr.eq.2016)                                                     
     &exmphl = filing(mstat,259400.,311300.,285350.,155650.)                    
          if(lawyr.eq.2017)                                                     
     &exmphl = filing(mstat,261500.,313800.,287650.,156900.)                    
         if (agi.gt.exmphl) then                                                
          if(lawyr.ge.2010.and.lawyr.le.2012) then                              
             ratio=0.                                                           
          else                                                                  
             ratio = min(1.0d0,.02*max(0.0d0,agi-exmphl)/(2500/sepret))         
          endif                                                                 
          amphs =  ratio * amex                                                 
          if(lawyr.le.2005.or.lawyr.ge.2011) then                               
            amphs =  ratio * amex                                               
          else if(lawyr.eq.2006.or.lawyr.eq.2007) then                          
            amphs =  ratio * amex * 2/3                                         
          else if(lawyr.eq.2008.or.lawyr.eq.2009) then                          
            amphs =  ratio * amex * 1/3                                         
          endif                                                                 
c a flag to turn off the personal exemptions phaseout                           
          if(extnd(14).eq.2.0d0) amphs = 0.                                     
          amex = amex - amphs                                                   
         endif                                                                  
      endif                                                                     
      if (data(105).gt.0.) then                                                 
         amex = 0.d0                                                            
         exemps = 0.d0                                                          
      endif                                                                     
      exphs=exema*xmp-amex                                                      
c a flag to turn off the personal exemption                                     
      if(extnd(14).eq.1.0d0) amex = 0.                                          
      pexem = 0.                                                                
      if(amex.gt.0.and.exphs.gt.0.and.agi-exmphl.le.122500/sepret)              
     & pexem=1.                                                                 
c taxable income                                                                
      if (data(105).eq.0.) then                                                 
        taxin1 = yad-amex-zbr  
      else                                                                      
        if (lawyr.le.1997) then                                                 
           taxin1 = agi-max(deduc,min(zbr,max(dstdea,earned)))                  
        elseif (in(lawyr,1998,2000)) then                                       
         taxin1 = agi-max(deduc,min(zbr,max(dstdea,earned+250.)))               
        elseif (in(lawyr,2001,2005)) then                                       
           depstd = dstdea                                                      
           taxin1 = agi-max(deduc,min(zbr,max(depstd,earned+250.)))             
        elseif (in(lawyr,2006,2012)) then                                       
           depstd = dstdea                                                      
           taxin1 = agi-max(deduc,min(zbr,max(depstd,earned+300.)))             
        else                                                                    
           depstd = dstdea                                                      
           taxin1 = agi-max(deduc,min(zbr,max(depstd,earned+350.)))             
                                                                                
        endif                                                                   
      endif                                                                     
      taxinc = max(0.0d0,taxin1) 
      dedbus = 0.d0                                                             
c 2018+ pass-through income qualifies for 20% deduction                         
      if(lawyr.ge.2018) then                                                    
        nunmar = 1                                                              
        if(data(2).eq.2) nunmar = 2                                             
        if(lawyr.le.lawend) then                                                
             phin1 = phin(lawyr,nunmar)                                         
             phout1 = phout(lawyr,nunmar)                                       
             if(lawyr.eq.2019.and.sepret.eq.2) then                             
               phin1 = 160725.d0                                                
               phout1 = 210725.d0                                               
             endif                                                              
        else                                                                    
             phin1 = phin(lawend,nunmar)*xndx/xndxa(lawend)                     
             phout1 = phout(lawend,nunmar)*xndx/xndxa(lawend)                   
        endif                                                                   
        cgain = max(0.d0,capgn)+data(176)                                       
        sstbde = 0.d0                                                           
        qbided = 0.d0                                                           
c QBI  w/o phase-out                                                            
        d211 = max(0.0d0,data(211))+max(0.0d0,data(214))                        
c SSTB w phase out                                                              
        d212 = max(0.0d0,data(212))+max(0.0d0,data(215))                        
c       write(0,*) 'd212',d212                                                  
c                                                                               
        if(d212.gt.0.d0.or.data(213).gt.0.d0) then                              
c data(213) S-Corp income                                                       
           sstb = data(213)                                                     
           if(d212.gt.0.d0) then                                                
              ratio = d212/(d211+d212)                                          
              sstb = sstb + max(0.d0,d212 - .5*setax*ratio)                     
           endif                                                                
c           write(0,*) 'sstb',sstb                                              
c           write(0,*) 'taxinc phin1 phout1',taxinc,phin1,phout1                
c  sstb specified service trade or business                                     
c  where principal asset is the reputation or skill                             
           perc1 = min(1.d0,max(0.d0,(taxinc - phin1)/(phout1 - phin1)))        
           perc2 = 1-perc1                                                      
           sstb = sstb*perc2                                                    
c           write(0,*) 'perc1 perc2 sstb',perc1,perc2,sstb                      
                                                                                
           sstbde = .2*sstb                                                     
c           write(0,*) '1 sstbde',sstbde                                         
c           sstbde = sstbde*perc2                                                
c          write(0,*) '2 sstbded',sstbde                                        
        endif                                                                   
        if(d211.gt.0.d0) then                                                   
c  qbi  all other pass-through businesses                                       
           ratio = d211/(d211+d212)                                             
           qbi = max(0.d0,d211 - .5*setax*ratio)                                
c          write(0,*) d211,setax,ratio                                          
           qbided = .2d0*qbi                                                    
        endif                                                                   
        dedbus = min(sstbde+qbided,.2*max(0.d0,taxinc - cgain))                 
        taxinc = max(0.d0, taxinc - dedbus)                                     
      endif 
      secded = 0.                                                               
      if (mstat.eq.2) then                                    
         wife = max(0.0d0,min(data(85),data(86)))                               
         secded = min(extnd(23),extnd(24)*wife)                                         
      endif                                                                     
      taxinc = max(0.d0, taxinc - secded) 
c      write(0,*) 'secded taxinc',secded,taxinc
c Don't itemize unless this is a benefit                                        
      if((cded.gt.0.and.taxinc.eq.0.and.agi-amex-zbr.lt.0).or.                  
     &             data(4).eq.-2)then                                           
         cded = 0.                                                              
         deduc= 0.                                                              
         edical = 0.                                                            
      endif                                                                     
c  surtax on 15% rate savings, only for 1988-90                                 
c  difference4                                                                  
      rsave = 0.                                                                
      psave = 0.                                                                
      tax2 = 0.                                                                 
      saving = 0.                                                               
      if (in(lawyr,1988,1990)) then                                             
         phase = filing(mstat,43150.,71900.,61650.,35950.)*xndx                 
         if (taxinc.gt.phase) then                                              
            saving = filing(mstat,2320.5,3867.5,3107.0,3867.5)*xndx             
            tax2 = .05*(taxinc-phase)                                           
            rsave = .05*dagidw                                                  
            if (tax2.gt.saving) then                                            
               tax2 = saving                                                    
               rsave = 0.                                                       
            endif                                                               
         endif                                                                  
         if(rsave.gt.0) psave = 1.                                              
      endif                                                                     
c                                                                               
c     Exemption surtax, only for 1988-1996                                      
c                                                                               
c  difference5                                                                  
      tax3 = 0.                                                                 
      rxmp = 0.                                                                 
      pxmp = 0.                                                                 
      if (in(lawyr,1988,1996)) then                                             
         phase = filing(mstat,89560.,149250.,123790.,113300.)*xndx              
         if (taxinc.gt.phase) then                                              
            tax3 = .05*(taxinc-phase)                                           
            rxmp = .05*dagidw                                                   
            if (tax3.ge.amex*.28) then                                          
              rxmp = 0.                                                         
              if(pexem.eq.1)                                                    
     &    rxmp=-.28*.02*exema*xmp/(2500./sepret)*dagidw                         
            endif                                                               
            if (tax3.gt.amex*.28) tax3 = amex*.28                               
         endif                                                                  
         if(rxmp.ne.0) pxmp = 1.                                                
      endif                                                                     
c                                                                               
c Regular tax.  Use taxin3 to avoid changing the value of taxinc                
c during tax table calculations.                                                
c                                                                               
      brac15=0.                                                                 
      surtax = 0.                                                               
      taxin3 = taxinc                                                           
      tax11=0.                                                                  
      if (lawyr.eq.1987) then                                                   
         call tax87(taxin3,sepret,nfile,regrat,tax11,data)                      
         regtax=tax11                                                           
      elseif   (in(lawyr,1988,1990)) then                                       
         call tax88(taxin3,sepret,nfile,regrat,tax11)                           
         regtax=tax11                                                           
      elseif (in(lawyr,1991,1992)) then                                         
         call tax91(taxin3,sepret,nfile,regrat,tax11,data,regtax)               
      elseif(lawyr.eq.1993) then                                                
         data68=data(68)                                                        
         data70=data(70)                                                        
         data(68)=0.                                                            
         data(70)=0.                                                            
         call tax93                                                             
     &(taxin3,sepret,nfile,regrat,tax11,data,tax36,surtax,short,regtax)         
         data(68)=data68                                                        
         data(70)=data70                                                        
         call tax93                                                             
     &(taxin3,sepret,nfile,regrat,tax11,data,tax36,surtax,short,regtax)         
      elseif(in(lawyr,1994,1996)) then                                          
         call tax94                                                             
     & (taxin3,sepret,nfile,regrat,tax11,data,tax36,surtax,short,lawyr,         
     & regtax)                                                                  
      elseif(in(lawyr,1997,2000)) then                                          
         call tax97                                                             
     &   (taxin3,sepret,nfile,regrat,tax11,data,lawyr,brac15,                   
     &                  regtax,taxng,taxltg,ltg)                                
      elseif(lawyr.ge.2001) then                                                
        if(egtrra.eq.1.0d0) then                                                
         call tax01                                                             
     &   (lawyr,taxin3,sepret,nfile,regrat,tax11,data,brac15,                   
     &       regtax,taxng,taxltg,ltg,sch10,sch20,sch25,addtax)                  
        else                                                                    
         call tax97                                                             
     &   (taxin3,sepret,nfile,regrat,tax11,data,lawyr,brac15,                   
     &                  regtax,taxng,taxltg,ltg)                                
        endif                                                                   
      endif                                                                     
c                                                                               
      taxbc = max(0.0d0,tax11+tax2+tax3)                                        
      if(lawyr.ge.2000) taxbc = taxbc + data(46)                                
c      write(0,*) 'taxinc taxbc',taxinc,taxbc                                   
      if(taxin1.lt.0) regrat=0.                                                 
      rgrate = regrat*100                                                       
c rexem- additional rate because of exemptions phaseout                         
      rexem= 0.                                                                 
      if(pexem.eq.1.) rexem =                                                   
     &  dagidw*rgrate*.02*exema*xmp/(2500./sepret)                              
c      write(*,*) 'rexem dagidw rgrate .02*exema*xmp/(2500./sepret)',           
c     &rexem, dagidw, rgrate, .02*exema*xmp/(2500./sepret)                      
c rded- additional rate because of itemized deduction phaseout                  
      rded = 0.                                                                 
      pded1=0                                                                   
      pded2=0                                                                   
      if(pded.eq.1.and.cded.gt.0) rded = .03*rgrate                             
      if(pded.eq.1.and.cded.gt.0.and.dedphs.eq.dlim2.and.pchar2.eq.1)           
     & then                                                                     
        rded=.3*.8*rgrate                                                       
        pded1=1                                                                 
      endif                                                                     
      if(pded.eq.1.and.cded.gt.0.and.dedphs.eq.dlim2.and.pchar1.eq.1)           
     &  then                                                                    
         rded=.5*.8*rgrate                                                      
         pded2=1                                                                
      endif                                                                     
      if(lawyr.eq.2006.or.lawyr.eq.2007) then                                   
        rded = .66*rded                                                         
        rexem = .66*rexem                                                       
      else if(lawyr.eq.2008.or.lawyr.eq.2009) then                              
        rded = .33*rded                                                         
        rexem = .33*rexem                                                       
      else if(lawyr.eq.2010) then                                               
        rded = 0.                                                               
        rexem = 0.                                                              
      endif                                                                     
c rcasu -additional rate because of casualty and theft losses                   
      rcasu = 0.                                                                
      pcasu = 0.                                                                
      if(data(61)-100.gt..1*agix.and.cded.gt.0) pcasu = 1                       
      if(pcasu.eq.1)  rcasu = .1*rgrate*dagidw                                  
c rdical -additional rate because of medical expenses amount                    
      rdical = 0.                                                               
      pdical = 0.                                                               
      if(data(47)+data(48)+data(49).gt.0.075*agix.and.cded.gt.0) then           
        pdical = 1                                                              
        rdical = .075*rgrate*dagidw                                             
      endif                                                                     
c rchar - additional rate because of charitable contributions                   
      rchar = 0.                                                                
      if(cded.gt.0) then                                                        
        if(pchar1.eq.1)  then                                                   
         rchar=.5*rgrate*dagidw                                                 
        elseif(pchar2.eq.1) then                                                
         rchar=.3*rgrate*dagidw                                                 
        endif                                                                   
      endif                                                                     
c rmisc -additional rate because of miscelleneous deductions                    
      rmisc=0                                                                   
      if(cded.gt.0.and.pmisc.eq.1) rmisc=.02*rgrate*dagidw                      
c Marginal rate for disability                                                  
      rdisab =0.                                                                
      if(pdisab.eq.1)  rdisab=rgrate                                            
      ddeddw=0                                                                  
      if(cded.gt.0)                                                             
     &ddeddw=(pdical*.075+.1*pcasu+.02*pmisc-.5*pchar1-.3*pchar2+               
     &.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw                                  
c                                                                               
c Alternative Minimum Tax                                                       
c TRA2001 provides for an additional $2000 in pers against the AMT              
c which we add to excl                                                          
c                                                                               
c  no regular tax, only amt                                                     
      if(extnd(16).gt.0.and.lawyr.ge.2000) taxbc = 0.                           
      amtpi2=amtpi**(lawyr-2001.0d0)                                            
      almtax = 0.                                                               
      if(lawyr.gt.lawend) then                                                  
         excl = filing(mstat,81300.,126500.,75900.,63250.)*                     
     & xndx/xndxa(lawend) 
      else if(lawyr.eq.2023) then                                               
         excl = filing(mstat,81300.,126500.,75900.,63250.)                      
      else if(lawyr.eq.2022) then                                               
         excl = filing(mstat,75900.,118100.,75900.,59050.)                      
      else if(lawyr.eq.2021) then                                               
         excl = filing(mstat,73600.,114600.,73600.,57300.)                      
      else if(lawyr.eq.2020) then                                               
         excl = filing(mstat,72900.,113400.,72900.,56700.)                      
      else if(lawyr.eq.2019) then                                               
         excl = filing(mstat,71700.,111700.,71700.,55850.)                      
      else if(lawyr.eq.2018) then                                               
         excl = filing(mstat,70300.,109400.,70300.,54700.)                      
      else if(lawyr.eq.2017) then                                               
         excl = filing(mstat,54300.,84500.,54300.,42250.)                       
      else if(lawyr.eq.2016) then                                               
         excl = filing(mstat,53900.,83800.,53900.,41900.)                       
      else if(lawyr.eq.2015) then                                               
         excl = filing(mstat,53600.,83400.,53600.,41700.)                       
      else if(lawyr.eq.2014) then                                               
         excl = filing(mstat,52800.,82100.,52800.,41050.)                       
      else if(lawyr.eq.2013) then                                               
         excl = filing(mstat,51900.,80800.,51900.,40400.)                       
      else if(lawyr.eq.2012) then                                               
         excl = filing(mstat,50600.,78750.,50600.,39375.)                       
      else if(lawyr.eq.2011) then                                               
         excl = filing(mstat,48450.,74450.,48450.,37225.)                       
      else if(lawyr.eq.2010) then                                               
         excl = filing(mstat,47450.,72450.,47450.,36225.)                       
      else if(lawyr.eq.2009) then                                               
         excl = filing(mstat,46700.,70950.,46700.,35475.)                       
      else if(lawyr.eq.2008) then                                               
         excl = filing(mstat,46200.,69950.,46200.,34975.)                       
      else if(lawyr.eq.2007) then                                               
         excl = filing(mstat,44350.,66250.,44350.,33125.)                       
      else if(lawyr.eq.2006) then                                               
         excl = filing(mstat,42500.,62550.,42500.,31275.)                       
      else if(lawyr.ge.2003.and.lawyr.le.2005) then                             
         excl = filing(mstat,40250.,58000.,40250.,29000.)                       
      else if(lawyr.ge.2001.and.lawyr.le.2002) then                             
         excl = filing(mstat,35750.,49000.,35750.,24500.)                       
      else if(lawyr.ge.1993.and.lawyr.le.2000) then                             
         excl = filing(mstat,33750.,45000.,33750.,22500.)                       
      else                                                                      
         excl = filing(mstat,30000.,40000.,30000.,20000.)                       
      endif                                                                     
      if(gjtrra.ne.0.0d0.and.(lawyr.eq.2003.or.lawyr.eq.2004))                  
     &    excl = filing(mstat,35750.,49000.,35750.,24500.)                      
c AMT Exclusion Base Phaseout                                                   
      phase = filing(mstat,112500.,150000.,112500.,75000.)                      
      if(lawyr.eq.2013)                                                         
     & phase = filing(mstat,115400.,153900.,115400.,76950.)                     
      if(lawyr.eq.2014)                                                         
     & phase = filing(mstat,117300.,156500.,117300.,78250.)                     
      if(lawyr.eq.2015)                                                         
     & phase = filing(mstat,119200.,158900.,119200.,79450.)                     
      if(lawyr.eq.2016)                                                         
     & phase = filing(mstat,119700.,159700.,119700.,79850.)                     
      if(lawyr.eq.2017)                                                         
     & phase = filing(mstat,120700.,160900.,120700.,80450.)                     
      if(lawyr.eq.2018)                                                         
     & phase = filing(mstat,500000.,1000000.,500000.,500000.)                   
      if(lawyr.eq.2019)                                                         
     & phase = filing(mstat,510300.,1020600.,510300.,510300.)                   
      if(lawyr.eq.2020)                                                         
     & phase = filing(mstat,518400.,1036800.,518400.,518400.)                   
      if(lawyr.eq.2021)                                                         
     & phase = filing(mstat,523600.,1047200.,523600.,523600.)                   
      if(lawyr.eq.2022)                                                         
     & phase = filing(mstat,539900.,1079800.,539900.,539900.)                   
      if(lawyr.eq.2023)                                                         
     & phase = filing(mstat,578150.,1156300.,578150.,578150.)                   
      if(lawyr.gt.lawend)                                                       
     & phase = filing(mstat,578150.,1156300.,578150.,578150.)*                  
     & xndx/xndxa(lawend)                                                       
      if(lawyr.lt.2018) then                                                    
           xitamt = deducp -                                                    
     &    (data(50)+data(51)+misc+min(.025*agix,edical)+data(54))               
      else                                                                      
c 2018+ for itemizers, only state and local taxes and foreign income taxes      
c need to be adjusted                                                           
           xitamt = deducp - sttax                                              
      endif                                                                     
      if(cded.gt.0) then                                                        
        if(lawyr.lt.1990) then                                                  
          addprf = data(50) + data(51) + misc + edical + data(54)               
     &     - data(22) +  data(81) + amex                                        
          if(lawyr.le.1987) addprf = addprf + .4*data(121)                      
          alminy = max(0.0d0,agi - deduc - amex + data(116) + addprf)           
        else                                                                    
          if(lawyr.le.2017) then                                                
            addprf = data(50)+data(51)+misc+data(54)-data(22)+data(81)          
          else                                                                  
            addprf = sttax - data(22)+data(81)                                  
          endif                                                                 
          if(lawyr.le.2012.or.                                                  
     &    (lawyr.ge.2013.and.lawyr.le.2016.and.data(9).gt.0))                   
     &     addprf = addprf+min(.025*agix,edical)                                
c         if(lawyr.gt.2005) addprf = addprf - misc                              
          if(lawyr.ge.1991.and.lawyr.le.1992) addprf = addprf + dedphs          
          alminy = max(0.0d0,agi - deducp +data(116)+ addprf)                   
          if(data(4).eq.-1.d0.and.deducp.eq.0.d0)                               
     &    alminy = max(0.0d0,agi-data(153)+data(116)+ addprf)                   
        endif                                                                   
        if(almst.eq.1.0d0) alminy = alminy - data(50)                           
      else                                                                      
        if(lawyr.le.1990) then                                                  
         if(data(4).ne.3) then                                                  
          addprf = zbr + amex + data(81) - data(22)                             
          alminy = max(0.0d0,agi - zbr - amex + data(116) + addprf)             
         else                                                                   
          addprf = data(81) + amex                                              
          alminy = max(0.0d0,                                                   
     &    agi - data(153)  - deducp - amex + data(116)  + addprf)               
         endif                                                                  
        else                                                                    
         if(data(4).eq.3.0d0.or.data(4).eq.-1.0d0) then                         
          addprf = data(81)                                                     
c          alminy = max(0.0d0,agi -deducp -data(153)+data(116) +addprf)         
          alminy = max(0.0d0,agi - data(153) + data(116) + addprf)              
         else                                                                   
          if(almzbr.eq.1) then                                                  
            addprf = - data(22)+data(81)                                        
          else                                                                  
            addprf = zbr - data(22)+data(81)                                    
          endif                                                                 
          alminy = max(0.0d0,agi + data(116)+ addprf)                           
          if (data(4).eq.1.and.taxinc.eq.0.and.xitamt.gt.0)                     
     &    alminy = max(0.0d0,agi-xitamt-data(22)+data(81)+data(116))            
         endif                                                                  
        endif                                                                   
      endif                                                                     
c Alternative tax net operating loss deduction                                  
      if(data(116).gt.0) then                                                   
       if(lawyr.le.1993.and.lawyr.ne.1989.and.lawyr.ne.1988) then               
            alminy = alminy - min(.9*alminy,data(116))                          
       else if (lawyr.eq.1989.or.lawyr.eq.1988) then                            
            alminy = max(0.0d0,alminy - data(166))                              
       endif                                                                    
      endif                                                                     
c Separate return: additional income 1990 +                                     
      if(lawyr.ge.1990) then                                                    
        if(sepret.eq.2)                                                         
     &  alminy = alminy + min(almspr,.25*max(0.0d0,alminy-amtsp))               
      endif                                                                     
      if(almnpx.eq.1.0d0) alminy=max(0.0d0,alminy-amex)                         
      if(extnd(68).ne.0) alminy = max(0.0d0,alminy + extnd(68))                 
c QBI deduction starts in 2018                                                  
      if(lawyr.ge.2018) alminy=max(0.0d0,alminy-dedbus)                         
      pref = max(0.0d0,addprf-zbr)                                              
c Exclusion Phase-out                                                           
      phaout = .25*max(0.0d0,alminy-phase)                                      
      exclnt = max(0.0d0,excl-phaout)                                           
      if(lawyr.ge.1990) then                                                    
        if(lawyr.le.lawend)  then                                               
          nagep = amtage(lawyr)                                                 
        else                                                                    
          nagep = amtage(lawend)                                                
        endif                                                                   
        n205 = int(data(205))                                                        
        if(n205.gt.0) then                                                      
c reported older taxpayer age                                                   
           if(n205.lt.nagep)                                                    
     &     exclnt = max(0.0d0,min(exclnt,exds+earned))                          
        else                                                                    
c not reported primary taxpayer age but is a dependent                          
           if(data(105).gt.0.0d0)                                               
     &     exclnt = max(0.0d0,min(exclnt,exds+earned))                          
        endif                                                                   
      endif                                                                     
      alminc = max(0.0d0,alminy-exclnt)                                         
      almsp = 175000.0d0                                                        
      if(lawyr.ge.2013.and.lawyr.le.lawend) then                                
         almsp = almspf(lawyr)                                                  
      elseif (lawyr.gt.lawend) then                                             
         almsp = almspf(lawend)*xndx/xndxa(lawend)                              
      endif                                                                     
      if (lawyr.ge.1997) then                                                   
c        g1250 = 0.                                                             
c        if(data(115).gt.0) g1250 = data(115)                                   
c         cglong = max(0.0d0,ltg - g1250)                                       
         cglong =                                                               
     &   max(0.0d0,ltg-data(138)-data(115)-max(0.0d0,data(117)))                
         if(alminc-cglong.gt.almsp/sepret) then                                 
            almrat = almr2                                                      
            almbak = (almr2-almr1)*almsp/sepret                                 
            if(lawyr.ge.2001) then                                              
              almrat = almr2*amtmul                                             
              almbak = (almr2-almr1)*almsp*amtmul/sepret                        
            endif                                                               
         else                                                                   
            almrat = almr1                                                      
            if(lawyr.ge.2001) almrat = almr1*amtmul                             
            almbak = 0.                                                         
         endif                                                                  
      else if(lawyr.ge.1993.and.lawyr.le.1996) then                             
         if(alminc.gt.almsp/sepret) then                                        
            almrat = almr2                                                      
            almbak = (almr2-almr1)*almsp/sepret                                 
         else                                                                   
            almrat = almr1                                                      
            almbak = 0.                                                         
         endif                                                                  
      elseif(lawyr.eq.1991.or.lawyr.eq.1992) then                               
         almrat=.24d0                                                           
         almbak = 0.                                                            
      else                                                                      
         almrat=.21d0                                                           
         almbak = 0.                                                            
      endif                                                                     
      almrat = almrat*(1+extnd(77)/100)                                         
c                                                                               
c  Starting in 1997, tax capital gains for purposes of the minimum tax          
c  at no more than 20%.  We ignore the 10% rate due to complexity and           
c  low probability that anyone will benefit from this rate                      
c                                                                               
      if (lawyr.le.1996) then                                                   
         tamt = almrat*alminc-almbak                                            
      elseif (lawyr.ge.1997) then                                               
        if(ltg.gt.1) then                                                       
         xl37 = max(0.0d0,data(176)-data(138))+ ltg - data(176) -               
     &          min(data(115)+data(117),ltg - data(176))                        
         xl38 = data(115)                                                       
         xl39 = min(xl37+xl38,                                                  
     &   max(0.0d0,data(176)-data(138))+ ltg - data(176))                       
c        xl37 = max(0.0d0,ltg-data(138)-data(115))                              
c        xl37 = ltg - max(0.0d0,min(data(115),capgn))                           
c        xl38 = data(198)+data(115)                                             
c        xl39 = min(xl37+xl38,ltg)                                              
         xl40 = min(alminc,xl39)                                                
         xl41 = alminc - xl40                                                   
         amtnon = xl41                                                          
         if(lawyr.le.2000) then                                                 
c line-by-line 2000Form6251                                                     
            xl20d = ltg                                                         
            xl21d = data(138)                                                   
            xl22d = max(0.0d0,xl20d - xl21d)                                    
            xl23d = max(0.0d0,data(68) + data(117))                             
            xl24d = max(0.0d0,min(data(117),xl23d))                             
            xl25d = data(115)                                                   
            xl26d = xl24d + xl25d                                               
            xl27d = max(0.0d0,xl22d - xl26d)                                    
            xl28d = max(0.0d0,taxinc - xl27d)                                   
            xl29d = min(brac15,taxinc)                                          
            xl30d = min(xl28d,xl29d)                                            
            xl31d = max(0.0d0,taxinc - xl22d)                                   
            xl32d = max(xl30d,xl31d)                                            
            xl34d = xl29d                                                       
            xl35d = xl30d                                                       
            xl36d = xl34d - xl35d                                               
            xl29 = alminc                                                       
            xl30 = xl27d                                                        
            xl31 = xl25d                                                        
            xl32 = xl30 + xl31                                                  
            xl33 = xl22d                                                        
            xl34 = min(xl32,xl33)                                               
            if(data(18).gt.0.0d0) then                                          
              amtnon = max(0.0d0,alminc - data(18))                             
            else                                                                
              amtnon = max(0.0d0,alminc - xl34)                                 
            endif                                                               
         endif                                                                  
         if(amtnon.le.almsp/sepret) then                                        
           tamt1 = almr1*amtnon                                                 
         else                                                                   
           tamt1 = almr2*amtnon - almbak                                        
         endif                                                                  
c rates on capital gains in amt taxable income                                  
         cgrat1 = .1*amtmul                                                     
         cgrate = .2*amtmul                                                     
c the Tax Increase Prevention and Reconciliation Act of 2005                    
         if(lawyr.ge.2003) then                                                 
           cgrat1 = .05*amtmul                                                  
           if(lawyr.ge.2008) cgrat1 = 0.                                        
           cgrate = .15*amtmul                                                  
         endif                                                                  
         xl43 = brac15                                                          
c line14 from sch D worksheet                                                   
          if(data(138).gt.1.0d0) then                                           
            xl2d = data(176)                                                    
            xl3d = data(138)                                                    
c            xl4 = max(0.0d0,data(176)-data(138))+                              
c     &   max(0.0d0,min(data(70),data(70)+data(68))-data(185))                  
            xl4d = 0                                                            
            xl5d = max(0.0d0,xl3d - xl4d)                                       
            xl6d = max(0.0d0,xl2d - xl5d)                                       
            xl7d = min(data(70),data(70)+data(68))+data(18)                     
            xl8d = min(xl3d,xl4d)                                               
            xl9d = max(0.0d0,xl7d-xl8d)                                         
            xl10d = xl6d + xl9d                                                 
          else                                                                  
            xl6d = data(176)                                                    
            xl9d = ltg - xl6d                                                   
            xl10d = ltg                                                         
          endif                                                                 
          xl11d = max(0.0d0,data(115))                                          
          xl12d = min(xl11d,xl9d)                                               
          xl13d = xl10d - xl12d                                                 
          xl14d = max(0.0d0,taxinc - xl13d)                                     
         xl44 =  xl14d                                                          
         xl45 = max(0.0d0,xl43 - xl44)                                          
         xl46 = min(xl37,alminc)                                                
         xl47 = min(xl45,xl46)                                                  
c        write(0,*) 'xl47',xl47                                                 
         amtr5 = cgrat1*xl47                                                    
         amtr15 = cgrate*(xl46 - min(xl45,xl46))                                
c         amtr25 = .25*(min(ltg,alminc) - xl46)                                 
         amtr25 = .25*(alminc-amtnon-xl47-(xl46 - min(xl45,xl46)))              
         if(lawyr.le.2000) then                                                 
            xl37 = xl36d                                                        
            xl38 = min(alminc,xl30,xl37)                                        
            amtr5 = cgrat1*xl38                                                 
            xl40 = min(alminc,xl30)                                             
            xl41 = xl38                                                         
            xl42 = xl40 - xl41                                                  
            amtr15 = cgrate*xl42                                                
            xl44 = alminc                                                       
            xl45 = amtnon +xl38 + xl42                                          
            xl46 = max(0.0d0,xl44 - xl45)                                       
            amtr25 = .25*xl46                                                   
         endif                                                                  
         if(taxinc.le.0.0d0) amtr25 = 0.                                        
         tamt2 = amtr5 + amtr15 + amtr25                                        
c xxxxxxxxxxxxxxxx                                                              
c        if(lawyr.ge.2013) tamt2 = tamt2 + addtax                               
         if(lawyr.ge.2013.and.ltg.gt.0.d0) then                                 
          if(nfile.eq.1) then                                                   
            if(lawyr.eq.2013)topbrk = 400000.d0                                 
            if(lawyr.eq.2014)topbrk = 406750.d0                                 
            if(lawyr.eq.2015)topbrk = 413200.d0                                 
            if(lawyr.eq.2016)topbrk = 415050.d0                                 
            if(lawyr.eq.2017)topbrk = 418400.d0                                 
            if(lawyr.eq.2018)topbrk = 425800.d0                                 
            if(lawyr.eq.2019)topbrk = 434550.d0                                 
            if(lawyr.eq.2020)topbrk = 441450.d0                                 
            if(lawyr.eq.2021)topbrk = 445850.d0                                 
            if(lawyr.eq.2022)topbrk = 459750.d0
            if(lawyr.ge.2023)topbrk = 492300*xndx/xndxa(2023)
          else if(nfile.eq.3) then                                              
            if(lawyr.eq.2013)topbrk = 425000.d0                                 
            if(lawyr.eq.2014)topbrk = 432200.d0                                 
            if(lawyr.eq.2015)topbrk = 439000.d0                                 
            if(lawyr.eq.2016)topbrk = 441000.d0                                 
            if(lawyr.eq.2017)topbrk = 444550.d0                                 
            if(lawyr.eq.2018)topbrk = 452400.d0                                 
            if(lawyr.eq.2019)topbrk = 461700.d0                                 
            if(lawyr.eq.2020)topbrk = 469050.d0                                 
            if(lawyr.eq.2021)topbrk = 473750.d0                                 
            if(lawyr.eq.2022)topbrk = 488500.d0
            if(lawyr.ge.2023)topbrk = 523050*xndx/xndxa(2023)                     
          else                                                                  
            if(lawyr.eq.2013)topbrk = 450000.d0/sepret                          
            if(lawyr.eq.2014)topbrk = 457600.d0/sepret                          
            if(lawyr.eq.2015)topbrk = 464850.d0/sepret                          
            if(lawyr.eq.2016)topbrk = 466950.d0/sepret                          
            if(lawyr.eq.2017)topbrk = 470700.d0/sepret                          
            if(lawyr.eq.2018)topbrk = 479000.d0/sepret                          
            if(lawyr.eq.2019)topbrk = 488850.d0/sepret                          
            if(lawyr.eq.2020)topbrk = 496600.d0/sepret                          
            if(lawyr.eq.2021)topbrk = 501600.d0/sepret                          
            if(lawyr.eq.2022)topbrk = 517200.d0/sepret
            if(lawyr.ge.2023)topbrk = (553850.d0/sepret)*xndx/
     &   xndxa(2023)         
          endif                                                                 
c amt income calculation (form 6251)                                            
          schd7 = max(0.0d0, taxinc - ltg)                                      
          almcg = min(alminc,ltg)                                               
          part15 = max(0.d0,brac15 - schd7)                                     
          alm0 = min(almcg,part15)                                              
          alm15 = min(almcg - alm0,max(0.d0,topbrk - schd7 - part15))           
          alm20 = max(0.d0,almcg - (alm0+alm15))                                
          alm25 = max(0.d0,alminc-(amtnon+alm0+alm15+alm20))                    
c amt tax calculation with ltg income (form 6251)                               
          amtr5 = cgrat1*alm0                                                   
          amtr15 = cgrate*alm15                                                 
          amtr20 = .2*alm20                                                     
          amtr25 = .25*alm25                                                    
          tamt2a = amtr5+amtr15+amtr20+amtr25                                   
c additional amt (5%) -- addamt                                                 
          amtra = cgrate*(alm15+alm20)                                          
          addamt = .05*alm20                                                    
          tamt2 = tamt2+addamt                                                  
         endif                                                                  
c xxxxxxxxxxxx                                                                  
         tamt = tamt1 + tamt2                                                   
        else                                                                    
         if(alminc.le.almsp/sepret) then                                        
           tamt1 = almr1*alminc                                                 
         else                                                                   
           tamt1 = almr2*alminc - almbak                                        
         endif                                                                  
         tamt2 = 0.                                                             
         tamt = tamt1 + tamt2                                                   
        endif                                                                   
      endif                                                                     
      if(lawyr.le.1993) then                                                    
         amtftc = data(34)                                                      
      else                                                                      
         amtftc = data(163)                                                     
      endif                                                                     
      almtax = max(0.0d0,tamt - amtftc - max(taxbc-data(34),0.0d0))             
      if(extnd(50).gt.0) almtax = 0.                                            
      almpay = 0.                                                               
      if (almtax.gt.0.) almpay = 1.                                             
      if(lawyr.le.1999)taxbca = taxbc                                           
      if(lawyr.ge.2000)taxbca = taxbc + almtax                                  
      bpamt = 0.                                                                
      if(almtax.gt.0) then                                                      
         if(alminc.le.almsp) then                                               
            bpamt = alminc                                                      
         else                                                                   
            bpamt = alminc - almsp                                              
         endif                                                                  
      endif                                                                     
      bppamt = taxinc - (alminc - bpamt)                                        
c Credits                                                                       
c Child care credit                                                             
      ncccr = int(min(data(207),2.0d0))                                              
      if(lawyr.le.2002) then                                                    
        child = min(data(64),2400.0d0*ncccr)                                    
      else if(lawyr.ge.2003.and.lawyr.le.2020) then                             
        child = min(data(64),3000.0d0*ncccr)                                    
      else if(lawyr.ge.2021) then                                               
        child = min(data(64),8000.0d0*ncccr)                                    
      endif                                                                     
c      if(mstat.eq.2)                                                           
c     &child = max(0.0d0,min(child,data(85),data(86)))                          
      if(mstat.ne.2) then                                                       
         child = max(0.0d0,min(child,earny))                                    
      else                                                                      
         earnww = max(0.d0,earny - data(85) - data(86))                         
         earnh = data(85) + earnww/2                                            
         earnw = data(86) + earnww/2                                            
c qbi for primary taxpayer and spouse separate                                  
c        if(d17.gt.0.and.lawyr.ge.2018) then                                    
         if(d17-data(213).gt.0.d0) then                                         
             setaxh = setax*(data(211) + data(212))/d17                         
             setaxw = setax*(data(214) + data(215))/d17                         
             seleft = setax - setaxh - setaxw                                   
             earnww = max(0.0d0,data(17)+data(21)-.5*seleft)                    
             earnh = max(0.0d0,data(85)+data(211)+data(212)-.5*setaxh)          
     &+earnww/2                                                                 
             earnw = max(0.0d0,data(86)+data(214)+data(215)-.5*setaxw)          
     &+earnww/2                                                                 
         endif                                                                  
         child = max(0.0d0,min(child,earnh,earnw))                              
      endif                                                                     
      chr = 0.                                                                  
      if(lawyr.le.2002) then                                                    
        chr = .01*max(20.0d0,30.-max((agi-10000.)/2000.,0.0d0))                 
      else if(lawyr.ge.2003.and.lawyr.le.2020) then                             
        chr = .01*max(20.0d0,35.-max((agi-15000.)/2000.,0.0d0))                 
      else if(lawyr.ge.2021) then                                               
        if(agi.le.125000.d0) then                                               
           chr = .5                                                             
        else if(agi.le.183000.d0) then                                          
           chr = .01*(50.-max((agi-125000.)/2000.,0.0d0))                       
        else if(agi.le.400000.d0) then                                          
           chr = .2d0                                                           
        else if(agi.le.438000.d0) then                                          
           chr = .01*(20.-max((agi-400000.)/2000.,0.0d0))                       
        endif                                                                   
      endif                                                                     
c 2021 chcr is refundable                                                       
      chcr = chr*child 
      chcrst = chcr
c      write(0,*) 'agi chcr chr child',agi,chcr,chr,child                       
                                                                                
c Indicator for Child Care Credit Phaseout!                                     
      pchild = 0.                                                               
      rchild=0.                                                                 
      if(chr.gt..2.and.chr.lt..3.and.chcr.gt.0.and.                             
     & (lawyr.le.2002.or.lawyr.ge.2013)) pchild = 1.                            
      if(chr.gt..2.and.chr.lt..35.and.chcr.gt.0.and.                            
     & (lawyr.gt.2002.and.lawyr.lt.2013)) pchild = 1.                           
      if(pchild.eq.1) rchild = 100*.01*dagidw*child/2000.                       
      chcr = max(0.0d0,1 - extnd(57))*chcr                                      
      rfchcr = 0                                                                
      if(extnd(73).gt.0) then                                                   
        rfchcr = chcr                                                           
        chcr = 0                                                                
      endif                                                                     
      if(child.gt.0.and.chcr.gt.0) then                                         
        if(extnd(57).gt.0.and.extnd(57).lt.1) then                              
         pchild = 1                                                             
         rchild = 100*(1 - extnd(57))*dagidw                                    
        else if(extnd(57).eq.1) then                                            
         pchild = 0                                                             
         rchild = 0                                                             
        endif                                                                   
      endif                                                                     
c Elder credit                                                                  
c      elder = data(32)                                                         
      elder = 0.                                                                
      pold=0.                                                                   
      rold=0.                                                                   
      if(data(9).gt.0) then                                                     
       exagi = max(0.0d0,agi-10000/sepret)                                      
       eldlim = 7500/sepret                                                     
       if(data(9).eq.1.0d0.and.sepret.ne.2) then                                
         exagi = max(0.0d0,agi-7500)                                            
         eldlim = 5000.                                                         
       endif                                                                    
       elder = .15*max(0.0d0,eldlim-(.5*exagi+data(91)-ssagi))                  
      endif                                                                     
c    EARNED INCOME TAX CREDIT                                                   
      call eitcr(data,lawyr,agi,earny,earncr,rtbs    )                          
c  New credits from TRA97                                                       
c   Child Tax Credit, Additional Child Tax Credit, and Education Credits        
c   Child Tax Credit is $400 per child in 1998, $500 per child in 1999          
c      children under 17 are imputed based on figures from the SOI and          
c      and the Statistical Abstract of the US                                   
c   chpute = under 17 year old dependents                                       
c   Education credit                                                            
c      educred incorporates non-refundability and stacking rules                
c      (older credits applied first, child tax & education credits last)        
c   Nonrefundability limits are apportioned evenly between Child and            
c   Education credits whenever stacking becomes an issue.                       
      chcred = 0.                                                               
      edcred = 0.                                                               
c Phase-out indicator for Child Tax Credit                                      
      pcht = 0.                                                                 
      rcht = 0.                                                                 
      chcr1 = 0.                                                                
      ctcred = 0.                                                               
      paddcr = 0.
      odcred = 0.
      life = 0.                                                                 
      hope = 0.                                                                 
      precrd = 0.                                                               
      famcr = 0.                                                                
      if (lawyr.ge.1998) then                                                   
         xlin10 = max(0.0d0,taxbca-chcr-elder)                                  
         if(lawyr.eq.2021) xlin10 = max(0.0d0,taxbca-elder)                     
         ideps = int(data(208))                                                      
         if(egtrra.eq.0) then                                                   
           precrd = 500*ideps                                                   
         else                                                                   
c Accelerated Increase in Child Tax Credit                                      
           chcmax=chmax(lawyr)                                                  
c maximum child tax credit is $800 for each kid after 2010                      
           if(extnd(7).eq.1.and.lawyr.ge.2010) chcmax = 800.                    
           if(gjtrra.ne.0.0d0) then                                             
              if(lawyr.eq.2003.or.lawyr.eq.2004) chcmax = 600.                  
           endif                                                                
           precrd = chcmax*ideps                                                
         endif                                                                  
c TCJA 2018+ $500 credit for qualifying                                         
c dependents other than qualifying children                                     
         if(lawyr.ge.2018) then                                                 
           odcred = 500*max(0.d0,data(8)-ideps)                                 
           if(lawyr.le.2020) precrd = precrd + odcred                           
           if(lawyr.ge.2021) then                                               
c 2021 Biden's American Rescue Plan Act                                         
c data(210) - number of children under 6 y.o.                                   
c ideps-data(210) - number of children between 6 y.o. and 17 y.o.               
             ccrmax = data(210)*3600 + (ideps-data(210))*3000                   
                                                                                
             crmx17 = ccrmax - ideps*2000.d0                                    
             crfile = filing(mstat,6250.,12500.,4375.,6250.)                    
             crmx17 = min(crmx17,crfile)                                        
c            write(0,*) 'ccrmax crmx17',ccrmax,crmx17                           
                                                                                
c phaseouts                                                                     
             thresh = filing(mstat,75000.,150000.,112500.,75000.)               
             ccr17 = ccrmax - min(crmx17,.05*max(0.d0,agi - thresh))            
c            write(0,*) 'ccrmax ccr17',ccrmax,ccr17                             
                                                                                
c marginal tax rate for 2021 additional part of CTC                             
             if(ccr17.gt.0.and.ccr17.lt.crmx17) then                            
                rcht = .05                                                      
                pcht = 1.                                                       
             endif                                                              
             precrd = odcred + ccr17                                            
c                write(0,*) '0 precrd ',precrd                                  
           endif                                                                
         endif                                                                  
         cphase = cphas(mstat)                                                  
c 2018+ new phaseout CTC starts with agi > $400,000 for joints                  
c and $200,000 for all other taxpayers, 440k and 240k for 2021                  
         if(lawyr.ge.2018) then                                                 
          cphase = phctch(lawyr)                                                
          if(mstat.eq.2) cphase = phctcm(lawyr)                                 
         endif                                                                  
c         precrd = phaser(agi,cphase,.05d0,precrd)                              
                                                                                
                                                                                
         if (agi.gt.cphase) then                                                
           excess = agi-cphase                                                  
           reduc = (excess/1000.)*50.                                           
           precrd = max(0.0d0,precrd-reduc)                                     
         endif                                                                  
c                write(0,*) '1 precrd ',precrd                                  
         if(precrd.gt.0.and.precrd.lt.xlin10) then                              
             pcht = 1.d0                                                        
             rcht = .05d0                                                       
         endif                                                                  
         if(lawyr.ne.2021) then                                                 
           ctcred = min(precrd,xlin10)                                          
         else                                                                   
           ctcred = precrd                                                      
         endif                                                                  
c        write(0,*) 'ctcred',ctcred                                             
c 2021 CTC is refundable and does not depend on taxbc                           
c Additional Child Tax Credit                                                   
         cssmax = ssmax(lawyr)                                                  
         ssmtax = .0765*min(cssmax,ssearn)                                      
c        ssmtax = .0765*min(cssmax,max(0.0d0,earned))                           
         if(lawyr.eq.2011.or.lawyr.eq.2012)                                     
     &   ssmtax = .0565*min(cssmax,ssearn)                                      
c     &   ssmtax = .0565*min(cssmax,max(0.0d0,earned))                          
         if (ideps.gt.2) then                                                   
            if(lawyr.ge.1998.and.lawyr.le.2000) then                            
              xline5 = max(0.0d0,ssmtax-earncr)                                 
              xline8 = max(0.0d0,precrd-ctcred)                                 
              chcr1 = min(xline5,xline8)                                        
            endif                                                               
         endif                                                                  
         if(chcr1.gt.0) then                                                    
           if(chcr1.eq.xline8) raddcr = rgrate                                  
         endif                                                                  
         chcred = ctcred                                                        
         chcred = (1-extnd(15))*chcred                                          
c        write(0,*) '1 chcred',int(chcred)                                      
c Education Credit                                                              
         if(lawyr.eq.1998)  then                                                
           edcred = data(143)+.2*data(144)                                      
         else if(lawyr.ge.1999) then                                            
           xlim = 10000.                                                        
           if(lawyr.le.2002) xlim = 5000.                                       
           life = .2*min(data(144),xlim)                                        
c           if(data(110).gt.0.and.                                              
c     &            (lawyr.le.2008.or.lawyr.gt.2017)) then                       
c             if(data(143)/data(110).le.hplm) then                              
c                hope = data(143)                                               
c             else                                                              
c                colc = min(2*hplm*data(110),data(143))                         
c                cold = min(hplm*data(110),colc)                                
c                hope = .5*(colc + cold)                                        
c             endif                                                             
c           endif                                                               
c ARRA 2009 - American Opportunity Credit                                       
c           if(lawyr.ge.2009.and.lawyr.le.2017) hope = data(143)                
           hope = data(143)                                                     
           if(sepret.eq.2) then                                                 
c You cannot claim edcred if filing status is married filing separately         
              hope = 0.                                                         
              life = 0.                                                         
           endif                                                                
           hoperf = 0.                                                          
           if(lawyr.ge.2009.and.data(158).gt.0.0d0) hoperf = .4*hope            
           hope = hope - hoperf                                                 
           edcred = hope + life                                                 
           if(life.eq.0.0d0) hope = edcred                                      
           if(hope.eq.0.0d0) life = edcred                                      
         endif                                                                  
         phase1 = edphls(lawend)*xndxa(lawyr)/xndxa(lawend)                     
         phase2 = edphhs(lawend)*xndxa(lawyr)/xndxa(lawend)                     
         if(mstat.eq.2) then                                                    
           phase1 = edphlm(lawend)*xndxa(lawyr)/xndxa(lawend)                   
           phase2 = edphhm(lawend)*xndxa(lawyr)/xndxa(lawend)                   
         endif                                                                  
         pedu = 0.                                                              
         redu = 0.                                                              
         if(lawyr.le.2008) then                                                 
           if (agi.ge.phase2) edcred = 0.                                       
           if (agi.gt.phase1.and.agi.lt.phase2.and.edcred.gt.0) then            
             pedu = 1.                                                          
             redu = 100*edcred/(10000.*data(07))                                
             edcred = edcred*(phase2-agi)/(10000.*data(07))                     
           endif                                                                
         else                                                                   
c ARRA 2009+ phaseouts only for American Opportunity Credit(refundable)         
c reflects lines from 2009 form 8863                                            
           hoptot = hope + hoperf                                               
           phaseh = 90000.                                                      
           if(mstat.eq.2) phaseh = 180000.                                      
           delta = 10000*data(7)                                                
           phash1 = phaseh - delta                                              
           excess = phaseh - agi                                                
           if(excess.le.0.0d0) then                                             
              hope = 0                                                          
              hoperf = 0                                                        
              life = 0                                                          
              edcred = 0                                                        
           else                                                                 
              if(excess.ge.delta) then                                          
                 pcnt = 1.                                                      
              else                                                              
                 pcnt = excess/delta                                            
              endif                                                             
              hope = hoptot*pcnt                                                
              if (agi.gt.phash1.and.agi.lt.phaseh.and.hope.gt.0) then           
                pedu = 1.                                                       
                redu = 100*hope/delta                                           
              endif                                                             
              if(data(158).gt.0.0d0) hoperf = .4*hope                           
              hope = hope - hoperf                                              
           endif                                                                
c Phaseouts for the Lifetime Learning Credit (non-refundable) 2009+             
           excess = phase2 - agi                                                
           if(excess.le.0.0d0) then                                             
              life = 0                                                          
           else                                                                 
              if(excess.ge.delta) then                                          
                 pcnt = 1.                                                      
              else                                                              
                 pcnt = excess/delta                                            
              endif                                                             
              life = life*pcnt                                                  
              if (agi.gt.phase1.and.agi.lt.phase2.and.life.gt.0) then           
                pedu = 1.                                                       
                redu = 100*life/delta                                           
              endif                                                             
           endif                                                                
           edcred = hope+life                                                   
         endif                                                                  
c  Stacking Credits: old credits first, child and education credits last        
c           oldcr =                                                             
c     &    chcr+elder+data(33)+data(35)+data(37)+data(38)+data(40)              
         oldcr = elder+data(35)+data(38)+data(40)+data(37)                      
         if(lawyr.ne.2021) oldcr = chcr+oldcr                                   
         if(lawyr.eq.2021)  then                                                
            newcr = edcred+famcr                                                
         else                                                                   
            newcr = edcred+chcred+famcr                                         
         endif                                                                  
         totcr = newcr+oldcr                                                    
         if (taxbca.ge.oldcr.and.taxbca.lt.totcr) then                          
c tax after old ref + child + life credits                                      
           taxtmp = max(0.0d0,taxbca-totcr)                                     
c           edcred = taxbca - taxtmp                                            
         endif                                                                  
      endif                                                                     
c total non-refundable credits                                                  
      chcrbc = chcr                                                             
      avail = taxbc                                                             
      if(lawyr.ge.2000) avail = avail + almtax                                  
      if(lawyr.ne.2021) then                                                    
        chcr = min(chcr,avail)                                                  
        avail = max(0.0d0,avail - chcr - elder - data(34))                      
      endif                                                                     
      if(lawyr.ge.1998)  then                                                   
         edcred = min(avail,edcred)                                             
         avail = avail - edcred                                                 
      endif                                                                     
      avail = max(0.0d0,avail - data(38) - data(35) - data(40))                 
      credit = oldcr + edcred + famcr                                           
      if(lawyr.ge.1998.and.lawyr.ne.2021)  then                                 
         chcred = min(avail,chcred)                                             
         avail = avail - chcred                                                 
         credit = credit + chcred                                               
      endif                                                                     
c                                                                               
      if(lawyr.ge.2000) then                                                    
        crdlst = max(0.0d0,credit - taxbc - almtax)                             
      else                                                                      
        crdlst = max(0.0d0,chcr + elder + precrd - taxbc)                       
      endif                                                                     
c Phase-out Indicator for SS Benefits                                           
      rssa=0.                                                                   
      if(pssa.eq.1) then                                                        
         if(lawyr.ge.1994.and.peic.gt.0.d0) then                                
            if(reic.ne.rtbs) then                                               
               if(pssa1.eq.1)  then                                             
                  rssa= .85*rgrate                                              
               else if(pssa2.eq.1) then                                         
                  rssa=.5*rgrate                                                
               endif                                                            
            else                                                                
               if(pssa1.eq.1) then                                              
                  rssa= .85*(rgrate-reic)+reic                                  
               else if(pssa2.eq.1) then                                         
                  rssa=.5*(rgrate-reic)+reic                                    
               endif                                                            
            endif                                                               
         else                                                                   
           rssa=.5*rgrate                                                       
         endif                                                                  
      endif                                                                     
c Phase out indicator for elderly credit                                        
      if(exagi.gt.0.and.elder.gt.0) then                                        
        pold=1.                                                                 
        rold=max(0.0d0,.15*dagidw*(50-rssa))                                    
      endif                                                                     
c Phase-out Indicator for Rental Loss                                           
      rrent=0.                                                                  
       if(prent.eq.1.)                                                          
     & rrent= abs(max(data(73),-25000.0d0/sepret))/(50000.0d0/sepret)*          
     & (rgrate-reic)+reic                                                       
c Phase-out Indicator for ira                                                   
       pira = 0                                                                 
       rira=0.                                                                  
       if(agira.gt.phaira.and.data(29).gt.0.and.ira.gt.0) then                  
         pira = 1                                                               
         rira= min(iramax,data(29))/range*rgrate                                
         if(peic.gt.0.0d0) then                                                 
           if(reic.ne.rtbs)                                                     
     & rira = min(iramax,data(29))/range*(rgrate-reic)+reic                     
         endif                                                                  
       endif                                                                    
       if(extnd(58).gt.0) then                                                  
         pira = 0                                                               
         rira = 0.                                                              
       endif                                                                    
c                                                                               
      rrate = rssa+rira+rrent+rchild+rold+rdisab                                
     &+rgrate+rdical+(rsave+rxmp)*100+rded+rexem                                
     &-rchar+rcasu+rmisc+redu                                                   
      rate = rrate + reic + rcht                                                
c Phase-out indicator for Almtax                                                
      palm = 0.                                                                 
      ralm = 0.                                                                 
      if(almtax.gt.0.and.data(105).ne.1) then                                   
         coeff=1.                                                               
         if(exclnt.gt.0.and.phaout.gt.0) coeff=1.25                             
         if(lawyr.ge.1997.and.alminc.lt.ltg) almrat = 0.                        
         ralm=coeff*almrat*100*dagidw                                           
         if(cded.gt.0) then                                                     
          ralm=coeff*100*almrat*(dagidw+ddeddw-.02*pmisc*dagidw)                
          if(lawyr.gt.1993.or.lawyr.lt.1989)                                    
     & ralm=coeff*100*almrat*(dagidw+ddeddw-.02*pmisc*dagidw-                   
     & (.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw)                               
          if(pdical.eq.1) then                                                  
            if(.025*agix.lt.edical) then                                        
             ralm=ralm+coeff*.025*dagidw*100*almrat                             
            else                                                                
             ralm=ralm-coeff*.075*dagidw*100*almrat                             
            endif                                                               
          endif                                                                 
         endif                                                                  
         if(taxbca.lt.credit) ralm=ralm-                                        
     & rgrate*(dagidw-.5*pchar1-.3*pchar2)-rded-rmisc-rexem                     
         if(lawyr.ge.1997.and.ltg.gt.alminc+100.) then                          
            if(amtr25.gt.0) then                                                
               ralm = .25*coeff*100*dagidw                                      
            else if(amtr15.gt.0.and.amtr25.eq.0) then                           
               ralm = cgrate*coeff*100*dagidw                                   
            else if(amtr5.gt.0.and.amtr15.eq.0.and.amtr25.eq.0) then            
               ralm = cgrat1*coeff*100*dagidw                                   
            endif                                                               
         endif                                                                  
         if(lawyr.ge.1998.and.tamt.eq.0) ralm= rcht + rchild + rold             
         if(pchar1.eq.1.and.rgrate.eq.0) ralm=ralm*(1-pchar1*.5)                
         ralm = ralm - rrate                                                    
         if(ralm.gt.0) palm = 1.                                                
         rate = ralm + reic + rcht + rrate                                      
      endif                                                                     
c  Starting in 2001, the Child Tax Credit is refundable to the extent           
c  of 10 percent of earned income in excess of $10,000                          
      earnch = max(0.0d0,earned)                                                
      if (lawyr.ge.2001.and.lawyr.ne.2021) then                                 
        earlim = ealim(lawyr)                                                   
c 2019 through 2023 eapct set to 2018 value. Please fix when actual numbers come
        tenpct = eapct(lawyr)*max(0.0d0,earnch - earlim)                        
        if(lawyr.le.2017) then                                                  
           chcr1 = min(precrd-chcred,tenpct)                                    
           if(ideps.gt.2.and.tenpct.lt.precrd-chcred)                           
     &chcr1 = min(precrd-chcred,max(tenpct,max(0.0d0,ssmtax-earncr)))           
        endif                                                                   
        if(lawyr.ge.2018.and.lawyr.ne.2021) then
c max for aditional child tax credit -- refch	
          refch = 1400.d0                                                       
          if(lawyr.eq.2022) refch = 1500.d0 
          if(lawyr.eq.2023) refch = 1600.d0	  
          xl5 = min(precrd - chcred,refch*ideps)                                
          xl8 = tenpct                                                          
          if(ideps*refch.lt.4200.d0) then                                       
             chcr1 = min(xl5,xl8)                                               
          else                                                                  
            if(xl8.lt.xl5) then                                                 
             xl14 = max(xl8,max(0.0d0,ssmtax-earncr))                           
             chcr1 = min(xl5,xl14)                                              
            else                                                                
             chcr1 = xl5                                                        
            endif                                                               
          endif                                                                 
        endif                                                                   
        raddcr = 0.                                                             
        chcr1 = (1 - extnd(15))*chcr1                                           
        if(chcr1.gt.0) then                                                     
         if(chcr1.eq.precrd-chcred.and.chcred.gt.0) then                        
          raddcr = rgrate                                                       
          if(lawyr.ge.2000.and.almtax.gt.0.and.ralm.gt.0) raddcr = ralm         
          if(chcred.eq.xlin10)  raddcr = raddcr + rchild                        
          if(pcht.eq.1.or.(precrd.lt.ideps*chcmax.and.agi.gt.cphase))           
     &    raddcr = raddcr + 5.                                                  
         else if(chcr1.lt.precrd-chcred) then                                   
          raddcr = - eapct(lawyr)*100                                           
         else if(chcr1.eq.ssmtax-earncr) then                                   
          raddcr = -7.65 - reic                                                 
          if(lawyr.eq.2011.or.lawyr.eq.2012) raddcr = -5.65 - reic              
         endif                                                                  
         paddcr = 1                                                             
         rate=rate+raddcr                                                       
        endif                                                                   
      endif                                                                     
      if(lawyr.eq.2021) chcr1 = chcred                                          
c 2009-2010 Making Work Pay and Government Retiree Credits                      
c(refundable line 63 of 2009 Form 1040)                                         
      wpaycr = 0                                                                
      pwpay = 0                                                                 
      rwpay = 0                                                                 
      if((lawyr.eq.2009.or.lawyr.eq.2010).and.                                  
     &data(105).lt.1.and.earny.gt.0.and.agi.lt.95000*data(7)) then              
         crwpay = 400.                                                          
         wpaycr = max(0.0d0,min(crwpay*data(7),.062*earny) -                    
     &   .02*max(0.0d0,agi-data(7)*75000))                                      
         if(wpaycr.gt.0.and.agi.gt.data(7)*75000) then                          
           rwpay = 2.                                                           
           pwpay = 1                                                            
           rate = rate + rwpay                                                  
         endif                                                                  
c        if(data(91).gt.0.and.earnch.eq.0.)                                     
         if(data(91).gt.0)                                                      
     & wpaycr = max(0.0d0,wpaycr - min(data(91),data(7)*250))                   
      endif                                                                     
      credit = credit+data(34)                                                  
c            write(0,*) '3 credit', int(credit) 

c 2014+ Premium Tax Credit (form 8962)
      ptcr = 0
      pptcr = 0
      rptcr = 0
      if(lawyr.ge.2014.and.data(105).lt.1.d0) then
        family = data(7)+data(8)
        fedpov = fpov(lawyr,1)+fpov(lawyr,2)*(family-1)
        if(data(6).eq.2.d0) 
     &    fedpov = apov(lawyr,1)+apov(lawyr,2)*(family-1)
        if(data(6).eq.12.d0) 
     &    fedpov = hpov(lawyr,1)+hpov(lawyr,2)*(family-1)
c        write(0,*) 'federal poverty level family size',fedpov,family 
        hagi = agi+data(91)-ssagi+data(41)+data(221)
        perc = 100*hagi/fedpov
	if(perc.gt.300.d0.and.perc.lt.400) then
          figure = .095d0
          rptcr = figure*100
	else if(perc.le.300.d0.and.perc.ge.133) then
          figure = .03d0+(perc-133.d0)*.065d0/167.d0
c	  rptcr = figure*perc*.065d0/167.d0
          rptcr = -.0218 + (.07784/fedpov)*hagi
        else if(perc.lt.133) then
          figure = .02d0
	  rptcr = figure*100
        endif
c       write(0,*) 'perc hagi figure',perc,hagi,figure
        if(perc.lt.400.d0) then
	   premium = data(222)
           hiphase = figure*hagi
	   ptcr = data(222) - hiphase 
c          write(0,*) 'hiphase',hiphase
c          write(0,*) 'premium',premium
c          write(0,*) 'ptcr',ptcr
           pptcr = 1
        endif
c       write(0,*) 'premium tax credit',ptcr
c       write(0,*) 'marginal rate for premium tax credit',rptcr
      endif
      rate = rate + rptcr                                                                           
c Credit if no AMT                                                              
      crdnoa =credit                                                            
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
c      if(extnd(15).ne.0.0d0) chcr1 = 0.                                        
      taxnoa = taxbc-crdnoa-earncr-chcr1-hoperf-wpaycr-rfchcr-ptcr                   
c 2021 Child and Dependent care credit is refundable                            
      if(lawyr.eq.2021) taxnoa = taxnoa - chcr                                  
c      write(0,*) 'taxnoa taxbc crdnoa chcr1 chcr earncr',                      
c     & taxnoa,taxbc,crdnoa,chcr1,chcr,earncr                                   
      pmcare = 0                                                                
      rmcare = 0                                                                
      if(lawyr.ge.2000) then                                                    
         dicare = 0.                                                            
c 2013+ Additional Medicare tax on "unearned" Investment Income                 
         if(lawyr.ge.2013) then                                                 
           thres = 200000.d0                                                    
           if(mstat.eq.2.or.sepret.eq.2) thres = 250000.d0/sepret               
           if(agi.gt.thres) then                                                
c when d213 is available, schede won't include d213.                            
c  So leave only 'schede' then(06.18.2019)                                      
              dinc=max(0.0d0,data(14)+data(12)+capgn+schede-data(213))          
c The NIIT allows state and local income taxes attributable to                  
c the investment income to be deducted                                          
              if(lawyr.le.2017) then                                            
                  expnse = data(50)*min(1.d0,dinc/agi)                          
              else                                                              
                  expnse = min(data(50),10000.d0/sepret)*                       
     &            min(1.d0,dinc/agi)                                            
              endif                                                             
              dinc = max(0.0d0,dinc - expnse)                                   
              dicare = .038*min(dinc,agi-thres)                                 
              if(agi-thres.lt.dinc) then                                        
                  pmcare = 1.d0                                                 
                  rmcare = 3.8d0                                                
              endif                                                             
              rate = rate + rmcare + rmear                                      
           endif                                                                
           taxnoa = taxnoa + dicare                                             
         endif                                                                  
         taxaft = max(0.0d0,taxbc+almtax+dicare-credit)                         
      else                                                                      
         taxaft = max(0.0d0,taxbc-credit)                                       
      endif                                                                     
      if(crdlst.gt.0.or.                                                        
     & (lawyr.le.1999.and.precrd.gt.0.and.                                      
     &   precrd+chcr+elder+edcred+data(34).ge.taxbc).or.                        
     & (lawyr.ge.2000.and.lawyr.ne.2021.and.precrd.gt.0.and.                    
     &   precrd+chcr+elder+edcred+data(34).ge.taxbca).or.                       
     & (lawyr.eq.2021.and.                                                      
     &   elder+edcred+data(34).ge.taxbca)) then                                 
         if(lawyr.ge.2000) credit = taxbca                                      
c        write(0,*) '4 credit', int(credit)                                     
         if(lawyr.lt.2000) credit = taxbc                                       
         if(dagidw.ne.0.and.reic.gt.0) reic = reic/dagidw                       
         if(lawyr.ge.2000) rate = reic + raddcr + rdical                        
         if(lawyr.lt.2000) rate = reic + raddcr + ralm                          
      endif                                                                     
c data(182)  - first time home buyer credit                                     
      tax = taxaft - earncr - chcr1 - hoperf - wpaycr - rfchcr                  
     &      - data(182)                                                         
c 2021 Child and Dependent care credit is refundable                            
      if(lawyr.eq.2021) tax = tax - chcr                                        
c      write(0,*) 'tax taxaft chcr1 earncr chcr',                               
c     & tax,taxaft,chcr1,earncr,chcr                                            
c 2006 Refundable Credit for Federal Telephone Excise Tax Paid                  
      telcr = 0.                                                                
      if(lawyr.eq.2006.and.exemps.gt.0)telcr = 10*(min(exemps,4.0d0)+2.)        
      tax = tax - telcr                                                         
c 2020-1 Refundable Recovery Rebate Credit                                      
      cares = 0.d0                                                              
      rcare = 0.d0                                                              
      eip1 = 0.d0                                                               
      eip2 = 0.d0                                                               
      eip3 = 0.d0                                                               
      if(lawyr.ge.2020.and.data(105).lt.1.d0) then                              
        ncare = 1                                                               
        if(mstat.eq.2) ncare = 2                                                
        phcare = 75000.d0 * ncare                                               
        if(mstat.eq.4.or.mstat.eq.7) phcare = 75000.d0*1.5                      
        if(lawyr.eq.2020) then                                                  
          eip1 = 1200.d0*ncare + 500*data(207)                                  
          eip2 =  600.d0*ncare + 600*data(207)                                  
          if(agi.gt.phcare) then                                                
            eip1 = max(0.0d0,eip1 - .05*(agi - phcare))                         
            eip2 = max(0.0d0,eip2 - .05*(agi - phcare))                         
            if(eip1+eip2.gt.0.d0) rcare = .05                                   
          endif                                                                 
        endif                                                                   
        if(lawyr.eq.2021) then                                                  
          phmax = 80000.d0*ncare                                                
          if(mstat.eq.4.or.mstat.eq.7) phmax = 80000.d0*1.5                     
          if(agi.lt.phmax) then                                                 
            eip3 = 1400.d0*ncare + 1400.d0*data(8)                              
            if(agi.gt.phcare) then                                              
              rcare = (phmax-agi)/(phmax-phcare)                                
              eip3 = eip3*rcare                                                 
            endif                                                               
          endif                                                                 
        endif                                                                   
        if(extnd(22).eq.0.) then                                                
           cares = eip1 + eip2 + eip3
           rcare = rcare*100
           rate = rate + rcare                                              
        endif                                                                   
      endif                                                                     
      tax = tax - cares                                                         
c      write(0,*) 'tax cares',tax,cares                                         
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
c  data46 is computed other taxes, a residual                                   
c (earncr-eitc) refundable part of Earned Income Credit                         
      eitc = earncr                                                             
      if (taxaft.le.eitc) eitc = taxaft                                         
      taxsoi = taxaft - eitc                                                    
c      taxsoi = taxaft - eitc + rrcred                                          
      pretax = max(regtax,almtax,(tax+credit+eitc+chcr1))                       
      if(lawyr.eq.2021)                                                         
     & pretax = max(regtax,almtax,(tax+credit+eitc+chcr1+chcr))                 
      crdnon=credit                                                             
      taxnon=max(0.0d0,taxbc+almtax-crdnon)                                     
      if(extnd(53).eq.data(100).and.data(100).ne.0) call prntdc(data)           
      return                                                                    
      end                                                                       
      subroutine prntdc(d)                                                      
      implicit double precision(a-h,o-z)                                        
      dimension d(255)                                                          
      common/newshr/c(255)                                                      
      common/calc/st(12)                                                        
      save krec                                                                 
      data krec/0/                                                              
      krec = krec + 1                                                           
      write(15,200) (i,i=1,10)                                                  
      do 10 i=0,18                                                              
          write(15,100) i,(int(d(i*10+j)),j=1,10),i*10                          
10    continue                                                                  
      write(15,'(////)')                                                        
      write(15,200) (i,i=1,10)                                                  
      do 20 i=0,18                                                              
        write(15,100)i,(int(c(i*10+j)),j=1,10),i*10                               
20    continue                                                                  
       write(15,300) (int(st(i)),i=1,12)                                         
c      if(krec.ge.10) stop 10                                                   
100   format(i4,10i8,i4,'-')                                                    
200   format(4x,10i8/)                                                          
300   format('  st',12i8,31(/))                                                 
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c     TAX TABLE COMPUTATIONS and XYZ TAX TABLES 1960 to 2001                    
c   ****************************************************************************
c                                                                               
c   Calculate regular taxes 1960-63                                             
c                                                                               
      subroutine tax62(tax,rate,nfile,taxinc)                                   
      implicit double precision (A-H,O-Z)                                       
      common /tab62/ toptab(77),tmrtab(77),acctab(78),ibeg(3)                   
      itab=ibeg(nfile)                                                          
      faster=taxinc                                                             
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = acctab(itab)+(faster-toptab(itab-1))*rate                           
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   Calculate regular taxes 1964                                                
c                                                                               
      subroutine tax64(tax,rate,nfile,taxinc)                                   
      implicit double precision (A-H,O-Z)                                       
      common /tab64/ toptab(91),tmrtab(91),acctab(92),ibeg(3)                   
      itab=ibeg(nfile)                                                          
      faster=taxinc                                                             
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=acctab(itab)+(faster-toptab(itab-1))*rate                             
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   Calculate regular taxes 1965-1970                                           
c                                                                               
      subroutine tax70(tax,rate,nfile,taxinc)                                   
      implicit double precision (A-H,O-Z)                                       
      common /tab70/ toptab(86),tmrtab(86),acctab(87),ibeg(3)                   
      itab=ibeg(nfile)                                                          
      faster=taxinc                                                             
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=acctab(itab)+(faster-toptab(itab-1))*rate                             
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   Calculate regular taxes 1971-1976                                           
c                                                                               
      subroutine tax74(tax,rate,nfile,sepret,taxinc)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab74/ toptab(86),tmrtab(86),acctab(87),ibeg(3)                   
      integer sepret                                                            
      itab=ibeg(nfile)                                                          
      faster=taxinc*sepret                                                      
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   Calculate regular taxes 1977-78                                             
c                                                                               
      subroutine rtax77(tax,rate,nfile,sepret,taxinc)                           
      implicit double precision (A-H,O-Z)                                       
      common /l6077/ toptab(89),tmrtab(89),acctab(90),ibeg(3)                   
      integer sepret                                                            
      itab=ibeg(nfile)                                                          
      faster=taxinc*sepret                                                      
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   Calculate regular taxes 1979                                                
c                                                                               
      subroutine rtax79(tax,rate,nfile,sepret,taxinc)                           
      implicit double precision (A-H,O-Z)                                       
      common /l6079/ toptab(52),tmrtab(52),acctab(53),ibeg(3)                   
      integer sepret                                                            
      itab=ibeg(nfile)                                                          
      faster=taxinc*sepret                                                      
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c    Second set of Tax table lookup for 1977 and 1978                           
c                                                                               
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)                           
      implicit double precision (A-H,O-Z)                                       
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),                    
     &                     acctab(83)                                           
      integer sepret                                                            
      ttax = 0.                                                                 
      atab = 0.                                                                 
      btab = 0.                                                                 
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile) - 1                                                    
10    itab = itab+1                                                             
      atab = toptab(itab)                                                       
      if (faster.le.atab) goto 200                                              
      trate = tmrtab(itab)                                                      
      ttax = ttax+trate*(atab-btab)                                             
      btab = atab                                                               
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (ttax+rate*(faster-btab))/sepret                                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1979-1981                                            
c                                                                               
      subroutine tax79(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab79/  toptab(52),tmrtab(52),acctab(53),ibeg(3)                  
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret                  
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1982                                                 
c                                                                               
      subroutine tax82(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab82/  toptab(43),tmrtab(43),acctab(44),ibeg(3)                  
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret                  
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1983                                                 
c                                                                               
      subroutine tax83(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab83/  toptab(46),tmrtab(46),acctab(47),ibeg(3)                  
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret                  
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1984-1986                                            
c                                                                               
      subroutine tax84(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab84/  toptab(49),tmrtab(49),acctab(50),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.xndx*toptab(itab)) goto 200                                 
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/              
     &            sepret                                                        
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1987 incorporates 28% max rate on gains.             
c                                                                               
      subroutine tax87(taxinc,sepret,nfile,rate,tax,data)                       
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      common /tab87/  toptab(18),tmrtab(18),acctab(19),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      double precision cgflag                                                   
      integer sepret                                                            
      itab = ibeg(nfile)                                                        
      ttab = toptab(itab+3)/sepret                                              
      cglong = min(data(70),data(68)+data(70))                                  
      cglong = max(cglong,0.0d0)                                                
c                                                                               
      if (taxinc.ge.ttab.and.taxinc-cglong.le.ttab) then                        
c                                                                               
c     Tax on income up to 28% bracket plus 28% of excess.                       
c                                                                               
         rate = tmrtab(itab)                                                    
         t28 = (taxinc-ttab)                                                    
         tax = acctab(itab+4)/sepret+.28*t28                                    
         if(t28.gt.0.and.rate.eq.0) rate=.28                                    
      else                                                                      
c                                                                               
c     Tax on non-cg income plus 28% of cg income.                               
c                                                                               
         if (taxinc.lt.ttab) then                                               
            faster = taxinc*sepret                                              
            cgflag = 0.                                                         
         else                                                                   
            faster = (taxinc-cglong)*sepret                                     
            cgflag = 1.                                                         
         endif                                                                  
10       itab = itab+1                                                          
         if (faster .le. toptab(itab)) goto 200                                 
         goto 10                                                                
200      continue                                                               
         rate = tmrtab(itab)                                                    
         tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/                     
     &               sepret                                                     
         if (tax.le.0.) rate = 0.                                               
         tax = tax+.28*cglong*cgflag                                            
         if(cglong.gt.0.and.rate.eq.0) rate=.28                                 
      endif                                                                     
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1988 to 1990                                         
c                                                                               
      subroutine tax88(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab88/   toptab(9),tmrtab(9),acctab(10),ibeg(3)                   
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.xndx*toptab(itab)) goto 200                                 
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/              
     &            sepret                                                        
      if (tax.le.0.) rate = 0.                                                  
      return                                                                    
      end                                                                       
c                                                                               
c     Tax table lookup for 1991 incorporates 28% max rate on gains.             
c                                                                               
      subroutine tax91(taxinc,sepret,nfile,rate,tax,data,regtax)                
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      common /tab91/  toptab(12),tmrtab(12),acctab(13),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /xndxac/ xndxa(1981:2023)                                          
                                                                                
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)/sepret                                             
      top28 = toptab(itab+2)/sepret                                             
      acc = 0                                                                   
c                                                                               
c index to 1991 levels                                                          
c                                                                               
      pcglg=0                                                                   
c      blowup = xndx/1.124                                                      
      blowup = xndx/xndxa(1991)                                                 
                                                                                
      cglong = min(data(70),data(68)+data(70))/blowup                           
      taxin2 = taxinc/blowup                                                    
      taxin3 = taxin2                                                           
      faster = taxin3*sepret                                                    
                                                                                
                                                                                
101   itab = itab+1                                                             
      if (faster .le. toptab(itab)) goto 100                                    
      acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))                      
      goto 101                                                                  
100   continue                                                                  
      rate = tmrtab(itab)                                                       
      regtax = (acc+rate*(faster-toptab(itab-1)))/sepret                        
                                                                                
      regtax = regtax*blowup                                                    
                                                                                
      if (regtax.le.0.) rate = 0.                                               
      acc=0.                                                                    
      itab = ibeg(nfile)                                                        
      if(data(70).gt.0..and.cglong.gt.0..                                       
     &               and.taxin2.gt.top28) then                                  
        taxin3 = max(taxin2-cglong,bot28)                                       
        faster = taxin3*sepret                                                  
        pcglg=1                                                                 
10      itab = itab+1                                                           
        if (faster .le. toptab(itab)) goto 200                                  
        acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))                    
        goto 10                                                                 
200     continue                                                                
        rate = tmrtab(itab)                                                     
        tax = (acc+rate*(faster-toptab(itab-1)))/sepret                         
        excess = taxin2 - taxin3                                                
        tax = tax+.28*excess                                                    
        if(excess.gt.0.and.pcglg.gt.0.and.taxin2-cglong.lt.bot28)               
     &  rate=.28                                                                
        tax = tax*blowup                                                        
        if (tax.le.0.) rate = 0.                                                
      else                                                                      
        tax=regtax                                                              
      endif                                                                     
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c    Clinton tax increases for tax year 1993                                    
c   ****************************************************************************
c                                                                               
      subroutine tax93                                                          
     &(taxinc,sepret,nfile,regrat,tax,data,tax36,surtax,short,regtax)           
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      common /tab93/ toptab(18),tmrtab(18),acctab(19),ibeg(3)                   
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = min(data(70),data(68)+data(70))                                  
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)                                                    
      top28 = toptab(itab+2)                                                    
      taxin2=taxinc                                                             
      pcglg=0.                                                                  
      taxin3 = taxin2                                                           
      faster = taxin3*sepret                                                    
101   itab = itab+1                                                             
      if (faster .le. toptab(itab)) goto 100                                    
         rate=tmrtab(itab)                                                      
         acc=acc+rate*(toptab(itab)-toptab(itab-1))                             
         goto 101                                                               
100      continue                                                               
      regrat = tmrtab(itab)                                                     
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret                      
c                                                                               
      acc=0.                                                                    
      itab = ibeg(nfile)                                                        
      if(data(70).gt.0..and.cglong.gt.0..and.                                   
     &    taxin2*sepret.gt.top28) then                                          
        taxin3 = max(taxin2-cglong,bot28)                                       
        faster = (taxin3)*sepret                                                
        pcglg=1.                                                                
10      itab = itab+1                                                           
        if (faster .le. toptab(itab)) goto 200                                  
        rate=tmrtab(itab)                                                       
        acc=acc+rate*(toptab(itab)-toptab(itab-1))                              
        goto 10                                                                 
200     continue                                                                
        rate = tmrtab(itab)                                                     
        taxncg = (acc+rate*(faster-toptab(itab-1)))/sepret                      
        excess = taxin2 - taxin3                                                
        tax = taxncg+.28*excess                                                 
        if(excess.gt.0.and.pcglg.gt.0.and.taxin2-cglong.lt.bot28)               
     &  rate=.28                                                                
        if (tax.le.0.) rate = 0.                                                
      else                                                                      
        tax=regtax                                                              
      endif                                                                     
      tax36 = 0.                                                                
      surtax = 0.                                                               
      itab = ibeg(nfile)                                                        
      itab = itab+1                                                             
      taxnbk = (faster-toptab(itab-1))/sepret                                   
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then                             
         short = (toptab(itab)-faster)/sepret                                   
      else                                                                      
         short = 0.                                                             
      endif                                                                     
      along=toptab(itab)-faster                                                 
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then              
         if(along.eq.0) along=34000                                             
      endif                                                                     
      tax36=0.                                                                  
      surtax=0.                                                                 
      if(mod(itab,6).eq.5) then                                                 
         tax36 = .05*taxnbk                                                     
         surtax = 0.                                                            
      elseif(mod(itab,6).eq.0) then                                             
         tax36 = .05*(faster-toptab(itab-2))/sepret                             
         surtax = .036*taxnbk                                                   
      else                                                                      
         tax36=0.                                                               
         surtax=0.                                                              
      endif                                                                     
      if (tax.le.0.) rate = 0.                                                  
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c    Clinton tax increases for years beginning in 1994                          
c   ****************************************************************************
c                                                                               
      subroutine tax94                                                          
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short,lawyr,              
     & regtax)                                                                  
      implicit double precision (A-H,O-Z)                                       
      dimension data(255), ibeg(3),toptab(18),tmrtab(18)                        
      common /tab94/ top94(18),tmr94(18),ibeg94(3)                              
      common /tab95/ top95(18),tmr95(18),ibeg95(3)                              
      common /tab96/ top96(18),tmr96(18),ibeg96(3)                              
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = 0.                                                               
      if (data(70).gt.0.)                                                       
     &    cglong = max(0.0d0,min(data(70),data(68)+data(70)))                   
c                                                                               
      if (lawyr.eq.1994) then                                                   
         do 11 i=1,3                                                            
         ibeg(i) = ibeg94(i)                                                    
11       continue                                                               
         do 12 i=1,18                                                           
         toptab(i) = top94(i)                                                   
         tmrtab(i) = tmr94(i)                                                   
12       continue                                                               
      elseif (lawyr.eq.1995) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg95(i)                                                    
21       continue                                                               
         do 22 i=1,18                                                           
         toptab(i) = top95(i)                                                   
         tmrtab(i) = tmr95(i)                                                   
22       continue                                                               
      elseif (lawyr.eq.1996) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg96(i)                                                    
31       continue                                                               
         do 32 i=1,18                                                           
         toptab(i) = top96(i)                                                   
         tmrtab(i) = tmr96(i)                                                   
32       continue                                                               
      endif                                                                     
c                                                                               
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)                                                    
      top28 = toptab(itab+2)                                                    
      taxin3 = 0                                                                
      excess = 0.                                                               
      faster =taxinc*sepret                                                     
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      rate=tmrtab(itab)                                                         
      acc=acc+rate*(toptab(itab)-toptab(itab-1))                                
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      regtax = (acc+rate*(faster-toptab(itab-1)))/sepret                        
      regrat = rate                                                             
      tax = regtax                                                              
      acc = 0.                                                                  
      if(cglong.gt.0) then                                                      
         itab = ibeg(nfile)                                                     
         bot28 = toptab(itab+1)                                                 
         top28 = toptab(itab+2)                                                 
         taxin3 =max(bot28/sepret,taxinc-cglong)                                
         faster = taxin3*sepret                                                 
         excess=max(0.0d0,taxinc - taxin3)                                      
101      itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 2001                                  
         rate=tmrtab(itab)                                                      
         acc=acc+rate*(toptab(itab)-toptab(itab-1))                             
         goto 101                                                               
2001     continue                                                               
         rate = tmrtab(itab)                                                    
         if((acc+rate*(faster-toptab(itab-1)))/sepret+.28*excess.lt.            
     & regtax) then                                                             
          tax=(acc+rate*(faster-toptab(itab-1)))/sepret+.28*excess              
          if(bot28/sepret.gt.taxinc-cglong) rate=0.28                           
         endif                                                                  
      endif                                                                     
      tax36 = 0.                                                                
      surtax = 0.                                                               
      short = 0.                                                                
      taxnbk = (faster-toptab(itab-1))/sepret                                   
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then                             
         short = (toptab(itab)-faster)/sepret                                   
      endif                                                                     
      along=toptab(itab)-faster                                                 
      if(data(70).gt.0.and.cglong.gt.0.and.taxinc*sepret.gt.top28) then         
         if(along.eq.0) along=34000                                             
      endif                                                                     
      if(mod(itab,6).eq.5) then                                                 
         tax36 = .05*taxnbk                                                     
         surtax = 0.                                                            
      elseif(mod(itab,6).eq.0) then                                             
         tax36 = .05*(faster-toptab(itab-2))/sepret                             
         surtax = .0360*taxnbk                                                  
      endif                                                                     
c      if (tax.le.0.) rate = 0.                                                 
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c      TRA97                                                                    
c   ****************************************************************************
c                                                                               
      subroutine tax97 (taxinc,sepret,nfile,rate,tax,data,lawyr,brac15,         
     &                  regtax,taxng,taxltg,ltg)                                
      implicit double precision (A-H,O-Z)                                       
      double precision ltg                                                      
      dimension data(255), ibeg(3),toptab(18),tmrtab(18)                        
      common /tab97/ top97(18),tmr97(18),ibeg97(3)                              
      common /tab98/ top98(18),tmr98(18),ibeg98(3)                              
      common /tab99/ top99(18),tmr99(18),ibeg99(3)                              
      common /tab00/ top00(18),tmr00(18),ibeg00(3)                              
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common/newshr/comnew(255)                                                 
      common /xndxac/ xndxa(1981:2023)                                          
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = max(0.0d0,ltg-data(115)-data(138))                               
      taxin9 = max(0.0d0,taxinc-cglong)                                         
c                                                                               
      if (lawyr.eq.1997) then                                                   
         do 11 i=1,3                                                            
         ibeg(i) = ibeg97(i)                                                    
11       continue                                                               
         do 12 i=1,18                                                           
         toptab(i) = top97(i)                                                   
         tmrtab(i) = tmr97(i)                                                   
12       continue                                                               
      elseif (lawyr.eq.1998) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg98(i)                                                    
21       continue                                                               
         do 22 i=1,18                                                           
         toptab(i) = top98(i)                                                   
         tmrtab(i) = tmr98(i)                                                   
22       continue                                                               
      elseif (lawyr.eq.1999) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg99(i)                                                    
31       continue                                                               
         do 32 i=1,18                                                           
         toptab(i) = top99(i)                                                   
         tmrtab(i) = tmr99(i)                                                   
32       continue                                                               
      elseif (lawyr.eq.2000.or.egtrra.ne.1) then                                
         do 41 i=1,3                                                            
         ibeg(i) = ibeg00(i)                                                    
41       continue                                                               
         do 42 i=1,18                                                           
         toptab(i) = top00(i)*xndxa(lawyr)/xndxa(2000)                          
         tmrtab(i) = tmr00(i)                                                   
42       continue                                                               
      endif                                                                     
                                                                                
      last1 = ibeg(1) + ibeg(3) - ibeg(2) - 1                                   
      tmrtab(last1) = tmrtab(last1) + extnd(18)                                 
      tmrtab(ibeg(1)-1)  = tmrtab(ibeg(1)-1) + extnd(18)                        
      tmrtab(ibeg(3)-1)  = tmrtab(ibeg(3)-1) + extnd(18)                        
                                                                                
      mstat = int(data(2))                                                           
      if(mstat.eq.1) then                                                       
           brac15=toptab(14)                                                    
      else if(mstat.eq.4.or.mstat.eq.7) then                                    
           brac15=toptab(8)                                                     
      else                                                                      
           brac15=toptab(2)/sepret                                              
      endif                                                                     
      itab = ibeg(nfile)                                                        
      faster = taxinc*sepret                                                    
101   itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 100                                      
      rate = tmrtab(itab)                                                       
      acc = acc+rate*(toptab(itab)-toptab(itab-1))                              
      goto 101                                                                  
100   continue                                                                  
      regrat = tmrtab(itab)                                                     
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret                      
      bp = toptab(itab-1)                                                       
      if(regtax.le.0) regrat=0.                                                 
c                                                                               
      acc = 0.                                                                  
      itab = ibeg(nfile)                                                        
      faster = taxin9*sepret                                                    
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      rate = tmrtab(itab)                                                       
      acc = acc+rate*(toptab(itab)-toptab(itab-1))                              
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                         
                                                                                
      if(taxng.le.0) rate=0.                                                    
      bpng = toptab(itab-1)                                                     
c                                                                               
c  if rate eq .15, then taxin9 is below the 15% bracket                         
c                                                                               
      taxltg = 0.                                                               
      if(cglong.gt.0) then                                                      
        taxltg=.1*(max(0.0d0,min(taxinc,brac15/sepret)-taxin9))+                
     & .2*(min(taxinc,cglong)-max(0.0d0,min(taxinc,brac15/sepret)               
     &-taxin9))+.25*data(115)                                                   
      endif                                                                     
c calculations line-by-line Schedule D for the year 1999                        
      if(ltg.gt.0) then                                                         
c data18 is non-schedule D capital gains in agi                                 
         xlin20 = ltg                                                           
         xlin21 = data(138)                                                     
         xlin22 = max(0.0d0,xlin20-xlin21)                                      
         xlin23 = max(0.0d0,data(68)+data(117))                                 
         xlin24 = max(0.0d0,min(data(117),xlin23))                              
         xlin25 = data(115)                                                     
         xlin26 = xlin25 + xlin24                                               
         xlin27 = max(0.0d0,xlin22-xlin26)                                      
         xlin28 = max(0.0d0,taxinc-xlin27)                                      
         xlin29 = min(brac15,taxinc)                                            
         xlin30 = min(xlin28,xlin29)                                            
         xlin31 = max(0.0d0,taxinc-xlin22)                                      
         xlin32 = max(xlin30,xlin31)                                            
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet                                                    
           w3 = max(0.0d0,taxinc - data(18))                                    
           xlin32 = w3                                                          
         endif                                                                  
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
         faster = xlin32*sepret                                                 
1000     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 2000                                  
         rate = tmrtab(itab)                                                    
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 1000                                                              
2000     continue                                                               
         rate = tmrtab(itab)                                                    
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         if(taxng.le.0) rate=0.                                                 
         bpng = toptab(itab-1)                                                  
         xlin36 = max(0.0d0,xlin29-xlin28)                                      
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           w5 = min(brac15,taxinc)                                              
           if(w3.ge.w5) then                                                    
              w7 = 0.                                                           
           else                                                                 
              w6 = w3                                                           
              w7 = max(0.0d0,w5 - w6)                                           
           endif                                                                
           xlin37 = w7                                                          
         endif                                                                  
         schd10 = .1*xlin36                                                     
         xlin38 = min(taxinc,xlin27)                                            
         xlin40 = xlin38 - xlin36                                               
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           if(data(18).eq.w7) then                                              
             w11 = 0.                                                           
           else                                                                 
             w9 = min(taxinc,data(18))                                          
             w11 = max(0.0d0,w9 - w7)                                           
           endif                                                                
           xlin40 = w11                                                         
         endif                                                                  
         schd20 = .2*xlin40                                                     
         xlin42 = min(xlin22,xlin25)                                            
         xlin43 = xlin22 + xlin32                                               
         xlin45 = max(0.0d0,xlin43-taxinc)                                      
         xlin46 = max(0.0d0,xlin42-xlin45)                                      
         schd25 = .25*xlin46                                                    
         xlin49 = xlin32+xlin36+xlin40+xlin46                                   
         xlin50 = taxinc-xlin49                                                 
         schd28 = .28*xlin50                                                    
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           schd28 = 0                                                           
         endif                                                                  
         taxltg = schd10 + schd20 + schd25 + schd28                             
      endif                                                                     
      if(regtax.lt.taxng+taxltg) then                                           
         tax = regtax                                                           
      else                                                                      
         tax = taxng+taxltg                                                     
         bp = bpng                                                              
      endif                                                                     
c     comnew(96) =regtax-tax                                                    
      comnew(90) = bp                                                           
c                                                                               
      return                                                                    
      end                                                                       
c                                                                               
c                                                                               
c   ****************************************************************************
c      TRA2001                                                                  
c   ****************************************************************************
c                                                                               
      subroutine tax01 (lawyr,taxinc,sepret,nfile,rate,tax,data,brac15,         
     &                  regtax,taxng,taxltg,ltg,sch10,sch20,sch25,              
     &                  addtax)                                                 
      implicit double precision (A-H,O-Z)                                       
      double precision ltg                                                      
      dimension data(255)                                                       
      common /tab01/ top01(21),tmr01(21),ibeg01(3)                              
      common /tab02/ top02(21),tmr02(21),ibeg02(3)                              
      common /tab03/ top03(21),tmr03(21),ibeg03(3)                              
      common /tab04/ top04(21),tmr04(21),ibeg04(3)                              
      common /tab05/ top05(21),tmr05(21),ibeg05(3)                              
      common /tab06/ top06(21),tmr06(21),ibeg06(3)                              
      common /tab07/ top07(21),tmr07(21),ibeg07(3)                              
      common /tab08/ top08(21),tmr08(21),ibeg08(3)                              
      common /tab09/ top09(21),tmr09(21),ibeg09(3)                              
      common /tab10/ top10(21),tmr10(21),ibeg10(3)                              
      common /tab11/ top11(21),tmr11(21),ibeg11(3)                              
      common /tab12/ top12(21),tmr12(21),ibeg12(3)                              
      common /tab13/ top13(24),tmr13(24),ibeg13(3)                              
      common /tab14/ top14(24),tmr14(24),ibeg14(3)                              
      common /tab15/ top15(24),tmr15(24),ibeg15(3)                              
      common /tab16/ top16(24),tmr16(24),ibeg16(3)                              
      common /tab17/ top17(24),tmr17(24),ibeg17(3)                              
      common /tab18/ top18(24),tmr18(24),ibeg18(3)                              
      common /tab19/ top19(24),tmr19(24),ibeg19(3)                              
      common /tab20/ top20(24),tmr20(24),ibeg20(3)                              
      common /tab21/ top21(24),tmr21(24),ibeg21(3)                              
      common /tab22/ top22(24),tmr22(24),ibeg22(3) 
      common /tab23/ top23(24),tmr23(24),ibeg23(3)   
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/comnew(255)                                                
      common /cgrt/ cgrat1,cgrate                                               
      common /xndxac/ xndxa(1981:2023)                                          
      dimension ibeg(3),toptab(24),tmrtab(24)                                   
      integer sepret                                                            
      at28 = 0.                                                                 
      x2012 = 1.973                                                             
      x2013 = 2.0223                                                            
      nmax = 21                                                                 
      if(lawyr.ge.2013) nmax = 24                                               
      if(lawyr.eq.2001) then                                                    
         do 11 i=1,3                                                            
         ibeg(i) = ibeg01(i)                                                    
11       continue                                                               
         do 12 i=1,21                                                           
         toptab(i) = top01(i)                                                   
         tmrtab(i) = tmr01(i)                                                   
12       continue                                                               
      else if(lawyr.eq.2002) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg02(i)                                                    
21       continue                                                               
         do 22 i=1,21                                                           
         toptab(i) = top02(i)                                                   
         tmrtab(i) = tmr02(i)                                                   
22       continue                                                               
      else if(lawyr.eq.2003) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg03(i)                                                    
31       continue                                                               
         do 32 i=1,21                                                           
         toptab(i) = top03(i)                                                   
         tmrtab(i) = tmr03(i)                                                   
32       continue                                                               
      elseif(lawyr.eq.2004) then                                                
         do 41 i=1,3                                                            
         ibeg(i) = ibeg04(i)                                                    
41       continue                                                               
         do 42 i=1,21                                                           
         toptab(i) = top04(i)                                                   
         tmrtab(i) = tmr04(i)                                                   
42       continue                                                               
      elseif(lawyr.eq.2005) then                                                
         do 51 i=1,3                                                            
         ibeg(i) = ibeg05(i)                                                    
51       continue                                                               
         do 52 i=1,21                                                           
         toptab(i) = top05(i)                                                   
         tmrtab(i) = tmr05(i)                                                   
52       continue                                                               
      elseif(lawyr.eq.2006) then                                                
         do 61 i=1,3                                                            
         ibeg(i) = ibeg06(i)                                                    
61       continue                                                               
         do 62 i=1,21                                                           
         toptab(i) = top06(i)                                                   
         tmrtab(i) = tmr06(i)                                                   
62       continue                                                               
      elseif(lawyr.eq.2007) then                                                
         do 71 i=1,3                                                            
         ibeg(i) = ibeg07(i)                                                    
71       continue                                                               
         do 72 i=1,21                                                           
         toptab(i) = top07(i)                                                   
         tmrtab(i) = tmr07(i)                                                   
72       continue                                                               
      elseif(lawyr.eq.2008) then                                                
         do 81 i=1,3                                                            
         ibeg(i) = ibeg08(i)                                                    
81       continue                                                               
         do 82 i=1,21                                                           
         toptab(i) = top08(i)                                                   
         tmrtab(i) = tmr08(i)                                                   
82       continue                                                               
      elseif(lawyr.eq.2009) then                                                
         do 83 i=1,3                                                            
         ibeg(i) = ibeg09(i)                                                    
83       continue                                                               
         do 84 i=1,21                                                           
         toptab(i) = top09(i)                                                   
         tmrtab(i) = tmr09(i)                                                   
84       continue                                                               
      elseif(lawyr.eq.2010) then                                                
         do 85 i=1,3                                                            
         ibeg(i) = ibeg10(i)                                                    
85       continue                                                               
         do 86 i=1,21                                                           
         toptab(i) = top10(i)                                                   
         tmrtab(i) = tmr10(i)                                                   
86       continue                                                               
      elseif(lawyr.eq.2011) then                                                
          do 91 i=1,3                                                           
          ibeg(i) = ibeg11(i)                                                   
91        continue                                                              
          do 92 i=1,21                                                          
          toptab(i) = top11(i)                                                  
          tmrtab(i) = tmr11(i)                                                  
92        continue                                                              
      elseif(lawyr.eq.2012) then                                                
          do 95 i=1,3                                                           
          ibeg(i) = ibeg12(i)                                                   
95        continue                                                              
          do 96 i=1,21                                                          
          toptab(i) = top12(i)                                                  
          tmrtab(i) = tmr12(i)                                                  
96        continue                                                              
      elseif(lawyr.eq.2013) then                                                
          do 901 i=1,3                                                          
          ibeg(i) = ibeg13(i)                                                   
901       continue                                                              
          do 902 i=1,24                                                         
          toptab(i) = top13(i)                                                  
          tmrtab(i) = tmr13(i)                                                  
902       continue                                                              
      elseif(lawyr.eq.2014) then                                                
c Federal Individual Income Tax Rates for 2014                                  
          do 911 i=1,3                                                          
          ibeg(i) = ibeg14(i)                                                   
911       continue                                                              
          do 912 i=1,24                                                         
          toptab(i) = top14(i)                                                  
          tmrtab(i) = tmr14(i)                                                  
912       continue                                                              
      elseif(lawyr.eq.2015) then                                                
c Federal Individual Income Tax Rates for 2015                                  
          do 921 i=1,3                                                          
          ibeg(i) = ibeg15(i)                                                   
921       continue                                                              
          do 922 i=1,24                                                         
          toptab(i) = top15(i)                                                  
          tmrtab(i) = tmr15(i)                                                  
922       continue                                                              
      elseif(lawyr.eq.2016) then                                                
          do 931 i=1,3                                                          
          ibeg(i) = ibeg16(i)                                                   
931       continue                                                              
          do 932 i=1,24                                                         
          toptab(i) = top16(i)                                                  
          tmrtab(i) = tmr16(i)                                                  
932       continue                                                              
      elseif(lawyr.eq.2017) then                                                
c Federal Individual Income Tax Rates for 2017                                  
          do 941 i=1,3                                                          
          ibeg(i) = ibeg17(i)                                                   
941       continue                                                              
          do 942 i=1,24                                                         
          toptab(i) = top17(i)                                                  
          tmrtab(i) = tmr17(i)                                                  
942       continue                                                              
      elseif(lawyr.eq.2018) then                                                
c Federal Individual Income Tax Rates for 2018                                  
          do 951 i=1,3                                                          
          ibeg(i) = ibeg18(i)                                                   
951       continue                                                              
          do 952 i=1,24                                                         
          toptab(i) = top18(i)                                                  
          tmrtab(i) = tmr18(i)                                                  
952       continue                                                              
      elseif(lawyr.eq.2019) then                                                
c Federal Individual Income Tax Rates for 2019                                  
          do 961 i=1,3                                                          
          ibeg(i) = ibeg19(i)                                                   
961       continue                                                              
          do 962 i=1,24                                                         
          toptab(i) = top19(i)                                                  
          tmrtab(i) = tmr19(i)                                                  
962       continue                                                              
      elseif(lawyr.eq.2020) then                                                
c Federal Individual Income Tax Rates for 2020                                  
          do 971 i=1,3                                                          
          ibeg(i) = ibeg20(i)                                                   
971       continue                                                              
          do 972 i=1,24                                                         
          toptab(i) = top20(i)                                                  
          tmrtab(i) = tmr20(i)                                                  
972       continue                                                              
      elseif(lawyr.eq.2021) then                                                
c Federal Individual Income Tax Rates for 2021                                  
          do 981 i=1,3                                                          
          ibeg(i) = ibeg21(i)                                                   
981       continue                                                              
          do 982 i=1,24                                                         
          toptab(i) = top21(i)                                                  
          tmrtab(i) = tmr21(i)                                                  
982       continue                                                              
      elseif(lawyr.eq.2022) then                                                
c Federal Individual Income Tax Rates for 2022                                 
          do 991 i=1,3                                                          
          ibeg(i) = ibeg22(i)                                                   
991       continue                                                              
          do 992 i=1,24                                                         
          toptab(i) = top22(i)                         
          tmrtab(i) = tmr22(i)                               
992       continue                                                              
      elseif(lawyr.ge.2023) then                                                
c Federal Individual Income Tax Rates for 2023+                                 
          do 993 i=1,3                                                          
          ibeg(i) = ibeg22(i)                                                   
993       continue                                                              
          do 994 i=1,24                                                         
          toptab(i) = top22(i)*xndxa(lawyr)/xndxa(2023)                         
          tmrtab(i) = tmr22(i)*(1+extnd(76)/100)                                
994       continue                                                              
          do 1001 j = 0,2                                                       
          tmrtab(6+8*j) = tmrtab(6+8*j) + extnd(63)                             
          tmrtab(7+8*j) = tmrtab(7+8*j) + extnd(64)                             
          tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(65)                             
1001      continue                                                              
c extnd(45) - the top rate is extnd(45)                                         
          if(extnd(45).gt.0) then                                               
           do 934 j= 1,nmax                                                     
           tmrtab(j) = min(extnd(45),tmrtab(j))                                 
934        continue                                                             
          endif                                                                 

      endif                                                                     
      if(extnd(46).gt.0) then                                                   
        if(lawyr.ge.2013) then                                                  
c extnd(46) adds a little to the 3 top bracket rates 2013+                      
           do 905 j= 0,2                                                        
             tmrtab(6+8*j) = tmrtab(6+8*j) + extnd(46)                          
             tmrtab(7+8*j) = tmrtab(7+8*j) + extnd(46)                          
             tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(46)                          
905        continue                                                             
        else                                                                    
c extnd(46) adds a little to the 2 top bracket rates 2001-2012                  
           do 906 j= 0,2                                                        
             tmrtab(6+7*j) = tmrtab(6+7*j) + extnd(46)                          
             tmrtab(7+7*j) = tmrtab(7+7*j) + extnd(46)                          
906        continue                                                             
        endif                                                                   
      endif                                                                     
c 15% rate bracket for joint returns as percentage of 15% for singles           
c added 10/01/2007                                                              
      last1 = ibeg(1) + ibeg(3) - ibeg(2) - 1                                   
      last2 = last1 - 1                                                         
      tmrtab(last1) = tmrtab(last1) + extnd(18)                                 
      tmrtab(last2) = tmrtab(last2) + extnd(19)                                 
      tmrtab(ibeg(1)-1)  = tmrtab(ibeg(1)-1) + extnd(18)                        
      tmrtab(ibeg(1)-2)  = tmrtab(ibeg(1)-2) + extnd(19)                        
      tmrtab(ibeg(3)-1)  = tmrtab(ibeg(3)-1) + extnd(18)                        
      tmrtab(ibeg(3)-2)  = tmrtab(ibeg(3)-2) + extnd(19)                        
c extnd(59) - Marty wants to simulate the effect of a 20% reduction in the brack
c rates(No change in capital gains or AMT)                                      
       do 359 i = 1,nmax                                                        
          tmrtab(i) = (1-extnd(59))*tmrtab(i)                                   
359    continue                                                                 
c extnd(60) - Marty wants to subtract a fixed number of                         
c percentage points from the tax rate                                           
      do 360 i = 1,nmax                                                         
          tmrtab(i) = max(0.0d0,tmrtab(i) - extnd(60))                          
360   continue                                                                  
      if(extnd(48).gt.0.and.lawyr.eq.2005) then                                 
c extnd48 changes the top rate a little for the year 2005                       
          do 999 j= 0,2                                                         
          tmrtab(7+7*j) = tmrtab(7+7*j) + extnd(48)                             
999       continue                                                              
      endif                                                                     
c     cglong = max(0.0d0,ltg-data(138)-data(115))                               
      cglong = max(0.0d0,ltg-data(115))                                         
      taxin9 = max(0.0d0,taxinc-cglong)                                         
c !!! it is important to have cglong formula for 2013+ and high taxinc !!!      
      taxltg = 0.                                                               
      sch10 = 0                                                                 
      sch20 = 0                                                                 
      sch25 = 0                                                                 
      sch28 = 0                                                                 
      r10 = 0.                                                                  
      r20 = 0.                                                                  
c Regular Tax calculation                                                       
      acc = 0.                                                                  
      itab = ibeg(nfile)                                                        
      itab0 = itab+1                                                            
      faster = taxinc*sepret                                                    
101   itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 100                                      
      rate = tmrtab(itab)*ratmul                                                
      acc = acc+rate*(toptab(itab)-toptab(itab-1))                              
      goto 101                                                                  
100   continue                                                                  
      regrat = tmrtab(itab)*ratmul                                              
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret                      
      bp = toptab(itab-1)                                                       
      if(taxinc.eq.0.0d0) regrat = tmrtab(itab0)*ratmul                         
      if(regtax.le.0.0d0) regtax = 0.                                           
      comnew(153) = regrat*100                                                  
      tax = regtax                                                              
c brac15 definition                                                             
      if(nfile.eq.1) then                                                       
          brac15 = toptab(17)                                                   
          if(lawyr.ge.2013.and.lawyr.le.2017) brac15 = toptab(19)               
          if(lawyr.eq.2018) brac15 = 38600.d0                                   
          if(lawyr.eq.2019) brac15 = 39375.d0                                   
          if(lawyr.eq.2020) brac15 = 40000.d0                                   
          if(lawyr.eq.2021) brac15 = 40400.d0                                   
          if(lawyr.eq.2022) brac15 = 41675.d0   
 	  if(lawyr.ge.2023) brac15 = 44625*xndx/xndxa(2023) 
      else if(nfile.eq.3) then                                                  
          brac15 = toptab(10)                                                   
          if(lawyr.ge.2013.and.lawyr.le.2017) brac15 = toptab(11)               
          if(lawyr.eq.2018) brac15 = 51700.d0                                   
          if(lawyr.eq.2019) brac15 = 52750.d0                                   
          if(lawyr.eq.2020) brac15 = 53600.d0                                   
          if(lawyr.eq.2021) brac15 = 54100.d0                                   
          if(lawyr.eq.2022) brac15 = 55800.d0 
          if(lawyr.ge.2023) brac15 = 59750*xndx/xndxa(2023)
      else                                                                      
          if(lawyr.le.2017) brac15 = toptab(3)/sepret                           
          if(lawyr.eq.2018) brac15 = 77200.d0/sepret                            
          if(lawyr.eq.2019) brac15 = 78750.d0/sepret                            
          if(lawyr.eq.2020) brac15 = 80000.d0/sepret                            
          if(lawyr.eq.2021) brac15 = 80800.d0/sepret                            
          if(lawyr.eq.2022) brac15 = 83350.d0/sepret
          if(lawyr.ge.2023) brac15 = (89250.d0/sepret)*xndx/xndxa(2023)         
      endif                                                                     
c Capital Gain rates definition                                                 
      cgrat1 = .1*cgmul                                                         
      cgrate = .2*cgmul                                                         
c Tax Increase Prevention and reconciliation Act of 2005                        
      if(lawyr.ge.2003) then                                                    
           cgrat1 = .05*cgmul                                                   
           if(lawyr.ge.2008) cgrat1 = 0.                                        
           cgrate = .15*cgmul                                                   
      endif                                                                     
c 2001 and 2002 tax special tax calculation                                     
      if(lawyr.le.2002) then                                                    
         xl4 = max(0.0d0,ltg - data(138))                                       
         xl5 = max(0.0d0,data(68)+data(117))                                    
         xl6 = max(0.0d0,min(xl5,data(117)))                                    
         xl9 = max(0.0d0,xl4-xl6-data(115))                                     
         xl10 = max(0.0d0,taxinc - xl9)                                         
         xl12 = min(xl10,brac15)                                                
         xl13 = max(0.0d0,taxinc - xl4)                                         
         taxin9 = max(xl12,xl13)                                                
c taxng calculation                                                             
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
         faster = taxin9*sepret                                                 
10       itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 200                                   
         rate = tmrtab(itab)*ratmul                                             
         if(rate.ge..27.and.rate.le..29)                                        
     &   at28 = (faster-toptab(itab-1))/sepret                                  
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 10                                                                
200      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(taxin9.le.0) rate = 0.                                              
         if(taxng.le.0) taxng = 0.                                              
c  if rate eq .15, then taxin9 is below the 15% bracket                         
         xl16 = max(0.0d0,brac15-xl12)                                          
         sch10 = cgrat1*xl16                                                    
         xl22 = min(taxinc,xl9)                                                 
         xl24 = max(0.0d0,xl22 - xl16)                                          
         sch20 = cgrate*xl24                                                    
         xl26 = min(xl4,data(115))                                              
         xl27 = xl4+taxin9                                                      
         xl29 = max(0.0d0,xl27-taxinc)                                          
         xl30 = max(0.0d0,xl26-xl29)                                            
         sch25 = .25*xl30                                                       
         xl33 = taxinc-(taxin9+xl16+xl24+xl30)                                  
         sch28 = .28*max(0.0d0,xl33)                                            
         taxltg=sch10+sch20+sch25+sch28                                         
      endif                                                                     
      if(lawyr.eq.2003) then                                                    
c line-by-line 2003 sch D calculations                                          
         xl1 = taxinc                                                           
         xl6 = data(176)                                                        
         xl9 = max(0.0d0,comnew(6))                                             
         xl10 = ltg                                                             
         xl11 = max(0.0d0,data(115)+data(117))                                  
         xl12 = min(xl9,xl11)                                                   
         xl13 = xl10 - xl12                                                     
         xl14 = max(0.0d0,xl1 - xl13)                                           
         xl15 = min(taxinc,brac15)                                              
         xl16 = min(xl14,xl15)                                                  
         xl17 = max(0.0d0,xl1 - xl10)                                           
         xl18 = max(xl16,xl17)                                                  
         xl19 = xl15 - xl16                                                     
         xl20 = xl6                                                             
         xl21 = min(xl19,xl20)                                                  
         sch5 = .05*xl21                                                        
         xl23 = xl19 - xl21                                                     
         sch10 = .1*xl23                                                        
         xl29 = min(xl1,xl13)                                                   
         xl31 = max(0.0d0,xl29 - xl19)                                          
         xl32 = data(176)                                                       
         xl34 = xl32 - xl21                                                     
         xl35 = min(xl31,xl34)                                                  
         sch15 = .15*xl35                                                       
         xl37 = xl31 - xl35                                                     
         sch20 = .2*xl37                                                        
         xl39 = min(xl9,max(0.0d0,data(115)))                                   
         xl40 = xl10 + xl18                                                     
         xl41 = xl1                                                             
         xl42 = max(0.0d0,xl40 - xl41)                                          
         xl43 = max(0.0d0,xl39 - xl42)                                          
         sch25 = .25*xl43                                                       
         xl46 = xl1 - xl18 - xl19 - xl31 - xl43                                 
         sch28 = .28*xl46                                                       
         taxltg = sch5+sch10+sch15+sch20+sch25+sch28                            
c non-gain taxable income for 2003                                              
         faster = xl18*sepret                                                   
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
2003     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 203                                   
         rate = tmrtab(itab)*ratmul                                             
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 2003                                                              
203      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(faster.le.0) rate = 0.                                              
         if(taxng.le.0) taxng = 0.                                              
      endif                                                                     
      if(lawyr.ge.2004) then                                                    
c line-by-line calculations for the year 2004                                   
         if(data(138).gt.1.0d0) then                                            
            xl2 = data(176)                                                     
            xl3 = data(138)                                                     
c            xl4 = max(0.0d0,data(176)-data(138))+                              
c     &  max(0.0d0,min(data(70),data(70)+data(68))-data(185))                   
            xl4 = 0                                                             
            xl5 = max(0.0d0,xl3 - xl4)                                          
            xl6 = max(0.0d0,xl2 - xl5)                                          
            xl7 = min(data(70),data(70)+data(68))+data(18)                      
            xl8 = min(xl3,xl4)                                                  
            xl9 = max(0.0d0,xl7-xl8)                                            
c           xl10 = xl6 + xl9                                                    
         else                                                                   
            xl6 = data(176)                                                     
            xl9 = max(0.0d0,ltg - xl6)                                          
c            xl10 = ltg                                                         
         endif                                                                  
         xl10 = xl6 + xl9                                                       
         xl11 = max(0.0d0,data(115)+data(117))                                  
         xl12 = min(xl11,xl9)                                                   
         xl13 = xl10 - xl12                                                     
         xl14 = max(0.0d0,taxinc - xl13)                                        
         xl15 = brac15                                                          
         xl16 = min(xl15,taxinc)                                                
         xl17 = min(xl14,xl16)                                                  
         xl18 = max(0.0d0,taxinc-xl10)                                          
         xl19 = max(xl18,xl17)                                                  
         xl20 = xl16 - xl17                                                     
         sch10 = cgrat1*xl20                                                    
         xl21 = min(taxinc,xl13)                                                
         xl22 = xl20                                                            
         xl23 = max(0.0d0,xl21 - xl22)                                          
         sch20 = cgrate*xl23                                                    
         xl25 = min(xl9,data(115))                                              
         xl26 = xl10 + xl19                                                     
         xl27 = taxinc                                                          
         xl28 = max(0.0d0,xl26 - xl27)                                          
         xl29 = max(0.0d0,xl25 - xl28)                                          
         sch25 = .25*xl29                                                       
         xl31 =  xl19 + xl20 + xl23 + xl29                                      
         xl32 = taxinc - xl31                                                   
         sch28 = .28*xl32                                                       
         taxltg = sch10 + sch20 +sch25 + sch28                                  
         faster = xl19*sepret                                                   
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
c non-gain taxable income for 2004                                              
1000     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 201                                   
         rate = tmrtab(itab)*ratmul                                             
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 1000                                                              
201      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(faster.le.0) rate = 0.                                              
         if(taxng.le.0) taxng = 0.                                              
      endif                                                                     
      if (min(taxinc,brac15).gt.taxin9) then                                    
           if(taxinc.lt.brac15.and.taxin9.lt.1.) r10 = .1                       
           if(taxinc.gt.brac15.and.taxin9.gt.0.) r10 = -.1                      
      endif                                                                     
      if (min(taxinc,cglong).gt.max(0.0d0,                                      
     &              min(taxinc,brac15)-taxin9)) then                            
            if(min(taxinc,brac15) - taxin9.le.0.) then                          
              if(taxinc.lt.cglong) r20 = cgrate                                 
            else                                                                
              if(taxinc.gt.cglong) then                                         
               if(taxinc.gt.brac15.and.taxin9.gt.0.) r20=cgrate                 
               if(taxinc.lt.brac15.and.taxin9.le.0.) r20=-cgrate                
              else                                                              
               if(taxinc.gt.brac15.and.taxin9.gt.0.) r20=2*cgrate               
               if(taxinc.gt.brac15.and.taxin9.lt.1.) r20=cgrate                 
               if(taxinc.lt.brac15.and.taxin9.gt.0.) r20=cgrate                 
              endif                                                             
            endif                                                               
      endif                                                                     
      rate = max(rate,max(r10,r20))                                             
      addtax = 0.                                                               
      if(lawyr.ge.2013.and.cglong.gt.0) then                                    
        if(nfile.eq.1) then                                                     
          if(lawyr.le.2017) topbrk = toptab(23)                                 
          if(lawyr.eq.2018)topbrk = 425800.d0                                   
          if(lawyr.eq.2019)topbrk = 434550.d0                                   
          if(lawyr.eq.2020)topbrk = 441450.d0                                   
          if(lawyr.eq.2021)topbrk = 445850.d0                                   
          if(lawyr.eq.2022)topbrk = 459650.d0 
          if(lawyr.ge.2023)topbrk = 492300*xndx/xndxa(2023)
        else if(nfile.eq.3) then                                                
          if(lawyr.le.2017)topbrk = toptab(15)                                  
          if(lawyr.eq.2018)topbrk = 452400.d0                                   
          if(lawyr.eq.2019)topbrk = 461700.d0                                   
          if(lawyr.eq.2020)topbrk = 469050.d0                                   
          if(lawyr.eq.2021)topbrk = 473750.d0                                   
          if(lawyr.eq.2022)topbrk = 488500.d0
          if(lawyr.ge.2023)topbrk = 523050*xndx/xndxa(2023)                     
        else                                                                    
          if(lawyr.le.2017)topbrk = toptab(7)/sepret                            
          if(lawyr.eq.2018)topbrk = 479000.d0/sepret                            
          if(lawyr.eq.2019)topbrk = 488850.d0/sepret                            
          if(lawyr.eq.2020)topbrk = 496600.d0/sepret                            
          if(lawyr.eq.2021)topbrk = 501600.d0/sepret                            
          if(lawyr.eq.2022)topbrk = 517200.d0/sepret
          if(lawyr.ge.2023)topbrk = (553850.d0/sepret)*xndx/xndxa(2023)         
        endif                                                                   
        if(taxin9.gt.topbrk) then                                               
           addtax = .05*cglong                                                  
        else if (taxinc.gt.topbrk) then                                         
           addtax = .05*min(taxinc-topbrk,cglong)                               
        endif                                                                   
        taxltg = taxltg + addtax                                                
        if(addtax.gt.0) rate = rate + .05                                       
      endif                                                                     
      if(regtax.le.taxng+taxltg) then                                           
         tax = regtax                                                           
      else                                                                      
         tax = taxng+taxltg                                                     
         bp = bpng                                                              
      endif                                                                     
      if(extnd(66).gt.0) then                                                   
        tax = regtax                                                            
        rate = regrat                                                           
      endif                                                                     
      comnew(96) = regtax-tax                                                   
      comnew(90) = bp                                                           
      comnew(152) = at28                                                        
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c    Estate Tax Imputation = comnew(201)                                        
c   ****************************************************************************
c      combined estate and gift taxes imputed to capital income over            
c      $30,000  only for those 65 and over                                      
c      1985=6.422, 1986=6.658, 1987=7.493, 1988=7.594, 1989=8.745               
c      1990=11.500, 1991=11.138, 1992=11.143, 1993=12.577, 1994=15.225          
c      NOTE this module is calibrated only for actual year data 1985-94         
c                                                                               
      subroutine estate(data,lawyr)                                             
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      dimension data(255),factor(1985:1994)                                     
      double precision muni,inter                                               
      data factor /0.18778,0.14226,0.20178,0.19880,0.19890,                     
     *             0.12190,0.11285,0.12272,0.13201,0.15536/                     
c                                                                               
      if (lawyr.lt.1985.or.lawyr.gt.1994) then                                  
         comnew(201) = 0.                                                       
         return                                                                 
      endif                                                                     
      inter = data(14)                                                          
      rent = data(73)                                                           
      royal = data(74)                                                          
      div = data(12)                                                            
      muni = data(41)                                                           
      gains = data(68)+data(70)+data(18)+data(19)                               
      trust = data(77)                                                          
      part = data(75)                                                           
      scorp = data(79)                                                          
      capinc = div+muni+gains+trust+part+scorp+inter+rent+royal                 
      egtax = 0.                                                                
      if (capinc.ge.30000.) egtax = factor(lawyr)*(capinc-30000.)               
      if (data(9).lt.1.) egtax = 0.                                             
      comnew(201) = egtax                                                       
      return                                                                    
      end                                                                       
c                                                                               
c   *******************************************************************         
c    Corporate Tax Imputation  (comnew202 is the imputed CIT)                   
c   *******************************************************************         
c                                                                               
c      based on the Feldstein/Jung algorithm                                    
c      AT THIS TIME, tested only 1985 and 1991                                  
c      x1 to x4 have been recalculated by Dan Feenberg from 1985-1994           
c      x1 (not used) reduction in dividends caused by CIT, per $ of dvds        
c      x2 (not used) reduction in retained earnings per dollar of dvds          
c      x3  additional corporate tax liability per $ of double precision int inc 
c      x4  additional corporate tax liability per $ of dividends and ren        
c      expect (not used) is the avrg inflation rate over the prior 5 yrs        
c      Actual CIT in billions, Fiscal year                                      
c        1985=61.33, 1986=63.14, 1987=83.93, 1988=94.51, 1989=103.3             
c        1990=93.51, 1991=98.09, 1992=100.3, 1993=117.5, 1994=140.4             
c                                                                               
      subroutine cit(data,lawyr)                                                
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      common /misc/ inreal,x1,x2                                                
      dimension data(255),x(4,1985:1994)                                        
      dimension expect(1985:1994),rint(1985:1994),pint(1985:1994)               
      double precision inreal,intnet                                            
c                                                                               
c  x1,x2,x3,x4 for 1985 to 1994                                                 
c                                                                               
      data x / 0.491, 0.226, 0.127, 0.605,                                      
     6         0.449, 0.206, 0.150, 0.601,                                      
     7         0.573, 0.394, 0.171, 0.804,                                      
     8         0.571, 0.393, 0.167, 0.830,                                      
     9         0.466, 0.321, 0.149, 0.640,                                      
     *         0.411, 0.283, 0.146, 0.602,                                      
     1         0.350, 0.240, 0.602, 0.338,                                      
     2         0.343, 0.236, 0.117, 0.386,                                      
     3         0.339, 0.233, 0.121, 0.397,                                      
     4         0.397, 0.273, 0.130, 0.436/                                      
      data expect / 5.48, 3.81, 3.32, 3.50, 3.60,                               
     *              3.97, 4.44, 4.31, 4.08, 3.63/                               
      data rint / 6.22, 5.72, 5.89, 6.08, 6.18,                                 
     *              6.24, 5.97, 5.64, 5.34, 5.86/                               
      data pint /12.57,13.34,13.28,13.30,13.42,                                 
     *             13.32,13.17,12.92,12.79,12.77/                               
c                                                                               
      if (lawyr.lt.1985.or.lawyr.gt.1994) then                                  
         comnew(202) = 0.                                                       
         return                                                                 
      endif                                                                     
      recrat = (rint(lawyr)-expect(lawyr))/rint(lawyr)                          
      payrat = (pint(lawyr)-expect(lawyr))/pint(lawyr)                          
      recint = data(14)+data(41)                                                
      payint = data(56)+data(57)                                                
      intnet = recint-payint                                                    
c                                                                               
c   net real interest calculation ala Jun/Feldstein                             
c                                                                               
      recvd = recrat*recint/(.82)                                               
      payed = payrat*payint/(.82)                                               
      inreal = recvd-payed                                                      
c                                                                               
      div = data(12)                                                            
      x1 = x(1,lawyr)                                                           
      x2 = x(2,lawyr)                                                           
      x3 = x(3,lawyr)                                                           
      x4 = x(4,lawyr)                                                           
c                                                                               
c  Retax is picked up from the CEX (data160) for non-itemizers                  
c                                                                               
      retax = data(51)                                                          
      deduc = data(48)+data(49)+data(50)+data(51)+data(52)+                     
     *        data(53)+data(54)+data(55)+data(56)+data(57)+                     
     *        data(58)+data(59)+data(60)+data(61)+data(63)+                     
     *        data(65)+data(66)                                                 
      if (deduc.lt.2000..and.data(51).lt.1.) retax = data(160)                  
      tax3 = x3*div                                                             
      tax4 = x4*(intnet+0.8407*retax)                                           
      citax = tax3+tax4                                                         
      comnew(202) = citax                                                       
c                                                                               
      return                                                                    
      end                                                                       
                                                                                
      subroutine eitcr(data,lawyr,agi,earny,earncr,rtbs)                        
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /xndxac/ xndxa(1981:2023)                                          
      common /user/ zbrack(3,1987:2023),exem(1987:2023),                        
     &crmax(1987:2023,0:3,1:2),ymax(1987:2023,0:3,1:2),                         
     1rtbase(1987:2023,0:3), rtless(1987:2023,0:3),                             
     2chmax(1998:2023),ealim(2001:2023),cphas(7)                                
      dimension data(255),dy(1996:2023)                                         
c                                                                               
c    ***************************************************************************
c       EITC   Earned Income Tax Credit Parameters                              
c       crmax :  maximum eitc (adjusted for inflation)                          
c       ymax  :  beginning of eitc phaseout   (2001 levels are 2000 levels      
c       rtbase:  phasein rate = rtbase         adjusted by assumed inflation    
c       rtless:  phaseout rate = rtless        of 2 percent)                    
c    ***************************************************************************
c     (&=zero dependents,  1=one dependent,  2=two plus dependents)             
c                                                                               
      dimension  crmaxa(0:3,1:2),   ymaxa(0:3,1:2)                              
      dimension rtb(1987:2023,0:3), rtl(1987:2023,0:3)                          
      dimension amax(1987:2023,0:3,1:2)                                         
      dimension amaxa(0:3,1:2)                                                  
      dimension amax01(37),amax11(37),amax21(37),amax31(37),                    
     & amax02(37),amax12(37),amax22(37),amax32(37)                              
      double precision modagi                                                   
      equivalence (amax01,amax(1987,0,1))                                       
      equivalence (amax11,amax(1987,1,1))                                       
      equivalence (amax21,amax(1987,2,1))                                       
      equivalence (amax31,amax(1987,3,1))                                       
      equivalence (amax02,amax(1987,0,2))                                       
      equivalence (amax12,amax(1987,1,2))                                       
      equivalence (amax22,amax(1987,2,2))                                       
      equivalence (amax32,amax(1987,3,2))                                       
c                                                                               
      data amax01/                                                              
     &     0.d0,    0.d0,    0.d0,    0.d0,     0.d0,    0.d0,    0.d0,         
     &  9000.d0, 9234.d0, 9677.d0, 9770.d0, 10030.d0,10195.d0,10300.d0,         
     & 10710.d0,11060.d0,11233.d0,11490.d0, 11750.d0,12120.d0,12590.d0,         
     & 12880.d0,13440.d0,13460.d0,13740.d0, 13980.d0,14340.d0,14590.d0,         
     & 14820.d0,14880.d0,15010.d0,15270.d0, 15570.d0,15820.d0,21430.d0,         
     & 2*16480.d0/                                                              
      data amax11/                                                              
     1 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     1 23755.d0,24396.d0,25078.d0,25750.d0,26473.d0,26928.d0,27413.d0,          
     1 28281.d0,29201.d0,29666.d0,30338.d0,31030.d0,32001.d0,33241.d0,          
     1 33995.d0,35463.d0,35535.d0,36132.d0,36920.d0,37870.d0,38511.d0,          
     1 39131.d0,39296.d0,39617.d0,40320.d0,41094.d0,41756.d0,42158.d0,          
     1 2*43492.d0/                                                              
      data amax21/                                                              
     2 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     2 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30590.d0,31152.d0,          
     2 32121.d0,33178.d0,33692.d0,34458.d0,35263.d0,36348.d0,37783.d0,          
     2 38646.d0,40295.d0,40363.d0,41044.d0,41952.d0,43038.d0,43756.d0,          
     2 44454.d0,44648.d0,45007.d0,45802.d0,46703.d0,47440.d0,47915.d0,          
     2 2*49399.d0/                                                              
      data amax31/                                                              
     3 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     3 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30590.d0,31152.d0,          
     3 32121.d0,33178.d0,33692.d0,34458.d0,35263.d0,36348.d0,37783.d0,          
     3 38646.d0,43279.d0,43352.d0,43998.d0,45060.d0,46227.d0,46997.d0,          
     3 47747.d0,47955.d0,48340.d0,49194.d0,50162.d0,50594.d0,51464.d0,          
     3 2*53059.d0/                                                              
      data amax02/                                                              
     &     0.d0,    0.d0,      0.d0,    0.d0,    0.d0,    0.d0,    0.d0,        
     &  9000.d0, 9234.d0,   9677.d0, 9770.d0,10030.d0,10195.d0,10300.d0,        
     & 10710.d0,12060.d0,  12233.d0,12490.d0,13750.d0,14120.d0,14590.d0,        
     & 15880.d0,18440.d0,2*18470.d0,19190.d0,19680.d0,20020.d0,20330.d0,        
     & 20430.d0,20600.d0,  20950.d0,21370.d0,21710.d0,27380.d0,                 
     & 2*22610.d0/                                                              
      data amax12/                                                              
     1 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     1 23755.d0,24396.d0,25078.d0,25760.d0,26473.d0,26910.d0,27450.d0,          
     1 28281.d0,30201.d0,30666.d0,31338.d0,33030.d0,34001.d0,35241.d0,          
     1 36995.d0,40463.d0,40545.d0,41132.d0,42130.d0,43210.d0,43941.d0,          
     1 44651.d0,44846.d0,45207.d0,46010.d0,46884.d0,47646.d0,48108.d0,          
     1 2*49622.d0/                                                              
      data amax22/                                                              
     2 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     2 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30590.d0,31152.d0,          
     2 32121.d0,34178.d0,34692.d0,35458.d0,37263.d0,38348.d0,39783.d0,          
     2 41646.d0,45295.d0,45373.d0,46044.d0,47162.d0,48378.d0,49186.d0,          
     2 49974.d0,50198.d0,50597.d0,51492.d0,52493.d0,53330.d0,53865.d0,          
     2 2*55529.d0/                                                              
      data amax32/                                                              
     3 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,          
     3 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30590.d0,31152.d0,          
     3 32121.d0,34178.d0,34692.d0,35458.d0,37263.d0,38348.d0,39783.d0,          
     3 41646.d0,48279.d0,48352.d0,48998.d0,50270.d0,51567.d0,52427.d0,          
     3 53267.d0,53505.d0,53930.d0,54884.d0,55952.d0,56844.d0,57414.d0,          
     3 2*59187.d0/                                                              
       data dy /2200.d0,2250.d0,2300.d0,2350.d0,2400.d0,2450.d0,2550.d0,        
     & 2600.d0,2650.d0,2700.d0,2800.d0,2900.d0,2950.d0,2*3100.d0,               
     & 3150.d0,3200.d0,3300.d0,3350.d0,2*3400.d0,3450.d0,3500.d0,               
     & 3600.d0,3650.d0,10000.d0,2*10300.d0/                                              
      lawend = lawyr                                                            
      if(lawyr.gt.2022) lawend = 2022                                           
c  Marital status and sepret                                                    
      mstat = int(data(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
c actual normal numbers for EITC                                                
      if(lawyr.le.lawend) then                                                  
         if(lawyr.ge.1996) dylim = dy(lawyr)                                    
         do 997 i=0,3                                                           
         do 996 j=1,2                                                           
          crmaxa(i,j) = crmax(lawyr,i,j)                                        
          ymaxa(i,j) = ymax(lawyr,i,j)                                          
          amaxa (i,j) = amax (lawyr,i,j)                                        
          rtb(lawyr,i) = rtbase(lawyr,i)                                        
          rtl(lawyr,i) = rtless(lawyr,i)                                        
996      continue                                                               
997      continue                                                               
      else                                                                      
         dylim = dy(lawend)*xndxa(lawyr)/xndxa(lawend)                          
         do 999 i=0,3                                                           
         do 998 j=1,2                                                           
          crmaxa(i,j) = crmax(lawend,i,j)*xndxa(lawyr)/xndxa(lawend)            
          ymaxa (i,j) = ymax (lawend,i,j)*xndxa(lawyr)/xndxa(lawend)            
          amaxa (i,j) = amax (lawend,i,j)*xndxa(lawyr)/xndxa(lawend)            
          rtb(lawyr,i) = rtbase(lawyr,i)                                        
          rtl(lawyr,i) = rtless(lawyr,i)                                        
998      continue                                                               
999      continue                                                               
      endif                                                                     
c    EARNED INCOME TAX CREDIT                                                   
c    crmaxa = credit max      ymaxa = beginning of phaseout range               
c    rtbase = credit rate    rtless = phaseout rate                             
c    ieic = 0, 1, or 2 dependents.                                              
c    after 1999, income limits are indexed by 3% but rates are left unchanged   
c    data106 is children at home, data107 is children away from home            
c    AGI and EARNED are limited by amax for eligibility of EIC                  
      earncr = 0.                                                               
c Indicator for EIC Phase-out                                                   
      peic = 0.                                                                 
      reic = 0                                                                  
      am = 0.                                                                   
      ym = 0.                                                                   
      dep = 2.                                                                  
      if(lawyr.ge.2009) dep = 3.                                                
      ieic = int(max(0.0d0,                                                     
     & min(data(8)-data(209),data(8)-data(107)-data(108),dep)))                 
      if(lawyr.ge.1994) ieic = int(min(dep,data(203)))                               
c Number of earners: separate returns and dependent returns -- no EIC.          
      nearn=0                                                                   
      if (data(7).eq.1.and.sepret.eq.1) nearn=1                                 
      if (mstat.eq.2) nearn=2                                                   
      modagi = agi                                                              
      if(comnew(6).lt.0.and.lawyr.le.2002) modagi = modagi - comnew(6)          
      if(comnew(8).lt.0.and.lawyr.le.2002) modagi = modagi - comnew(8)          
      d17 = data(17)+data(211)+data(214)+data(212)+data(215)+data(213)          
      if(lawyr.eq.1997.and.d17.lt.0) modagi = modagi - .5*d17                   
      if(lawyr.gt.1997.and.d17.lt.0.and.lawyr.le.2002)                          
     & modagi = modagi - .75*d17                                                
      if(nearn.eq.0) then                                                       
         earncr = 0.d0                                                          
      else if (nearn.gt.0) then                                                 
c EITC parameters                                                               
         rtbs = rtb(lawyr,ieic)                                                 
         rtlw = rtl(lawyr,ieic)                                                 
         ym = ymaxa(ieic,nearn)                                                 
         crm = crmaxa(ieic,nearn)                                               
         am = amaxa(ieic,nearn)                                                 
c Earned Income for EITC purposes is earny                                      
         if(extnd(89).gt.0) earny = data(98)                                    
         earncr=min(rtbs*earny,crm)                                             
c        write(0,*) '1 fed earncr rtbs earny crm',earncr,rtbs,earny,crm         
         if(earncr.lt.crm.and.max(modagi,earny).lt.ym) then                     
           peic = 1.                                                            
           reic = -rtbs*comnew(91)                                              
         endif                                                                  
                                                                                
         if (modagi.gt.ym.or.earny.gt.ym) then                                  
            eicpo =  rtlw*max(0.0d0,max(modagi,earny)- ym)                      
            earncr= min(earncr,max(0.0d0,crm - eicpo))                          
c        write(0,*) '2 fed earncr',earncr                                       
                                                                                
            if(earncr.gt.0) then                                                
              peic = 1.                                                         
              reic = rtlw*comnew(91)                                            
            endif                                                               
         endif                                                                  
         reic=reic*100                                                          
         if (lawyr.le.1993.and.ieic.eq.0) then                                  
          earncr = 0.                                                           
         else                                                                   
           if (modagi.gt.ym+crm/rtlw.or.earny.gt.ym+crm/rtlw)earncr=0.          
         endif                                                                  
         if ((modagi.gt.am+20.or.earny.gt.am+20).and.earncr.gt.10) then         
c        stop 144                                                               
         endif                                                                  
         if(earncr.le.0) earncr = 0.                                            
                                                                                
         if(lawyr.lt.1994.and.data(8).eq.0) earncr = 0.                         
         if(data(202).lt.0.or.data(197).lt.0.) earncr = 0.                      
         if(data(105).gt.0.and.lawyr.ge.1991) earncr = 0.                       
c Separate returns are not eligible for EIC                                     
c 2021 you may qualify for EITC if filing sepatate                              
         if(sepret.eq.2.and.lawyr.ne.2021) earncr = 0.                          
c Disqualified Income for years 1997+                                           
         if(lawyr.ge.1996) then                                                 
          disqy =  max(0.0d0,comnew(6))+comnew(4)+data(14)+                     
     &    max(0.0d0,data(73))+max(0.0d0,data(74))+max(0.0d0,data(75))+          
     &    max(0.0d0,data(76))+max(0.0d0,data(77))+max(0.0d0,data(78))+          
     &    max(0.0d0,data(79))+max(0.0d0,data(19))                               
          dyeic = 0.                                                            
          if(disqy.gt.dylim) then                                               
c extnd(56) turns off the smoothing of the EIC with respect to property income  
             if(extnd(56).gt.0) then                                            
               earncr = 0.                                                      
             else                                                               
               earncr = max(0.0d0,earncr-(disqy-dylim))                         
             endif                                                              
             dyeic = 1.                                                         
          endif                                                                 
         endif                                                                  
c Childless people over 65 y.o. are not eligible for the EITC                   
c (if joint -- both should be aged )                                            
c 2021: you no longer need to be under age 65 to claim the EIC w/o a qualifying 
         if(data(9).ge.data(7).and.ieic.eq.0.and.lawyr.ne.2021)                 
     &   earncr = 0.                                                            
c extnd(13) is in use for webcalc to turn off the EITC                          
         if(extnd(13).ne.0.0d0) earncr = 0.                                     
c 2020 Maine eic eligibility includes childless people 18-24 y.o.               
         comnew(188) = earncr                                                   
c if agep is reported                                                           
c Childless people younger than 25 y.o. are not eligible for the EITC           
c n205 -- the age of the older taxpayer                                         
c n206 -- the age of the younger taxpayer                                       
         n205 = int(data(205))                                                       
         n206 = int(data(206))                                                       
         if(lawyr.ge.2021) then                                                 
           if(((n205.lt.19.and.n205.gt.0).or.                                   
     &         (n206.lt.19.and.n206.gt.0)).and.ieic.eq.0) earncr = 0            
         else                                                                   
           if(((n205.lt.25.and.n205.gt.0).or.                                   
     &         (n205.gt.65.and.n206.lt.25.and.n206.gt.0))                       
     &         .and.lawyr.ge.1994.and.ieic.eq.0) earncr = 0                     
         endif                                                                  
         comnew(117) = peic                                                     
         comnew(118) = reic                                                     
      endif                                                                     
      bpeic = max(0.0d0,earny-am)                                               
      if(earncr.gt.0) then                                                      
          if(earny.gt.0.and.earny.le.crm/rtbs) then                             
             bpeic = earny                                                      
          else if(earny.gt.crm/rtbs.and.earny.le.ym) then                       
             bpeic = earny - crm/rtbs                                           
          else if(earny.gt.ym.and.earny.le.am) then                             
             bpeic = earny - ym                                                 
          endif                                                                 
      endif                                                                     
      bppeic = comnew(29) - (earny - bpeic)                                     
      comnew(162) = bppeic                                                      
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c    Functions                                                                  
c   ****************************************************************************
c                                                                               
c  phaser returns the phased out amount of amax                                 
c                                                                               
      double precision function phaser(agi,thresh,rpd,crmax)                    
      implicit double precision(A-H,O-Z)                                        
      common /dindiv/ data(255)                                                 
      excess = max(0.d0,agi - thresh)                                           
      reduc = excess*rpd                                                        
      phaser = max(0.d0,crmax - reduc)                                          
      return                                                                    
      end                                                                       
c                                                                               
c  twn returns upper bound, lower bound or actual value ("a")                   
c  if actual value falls between the two bounds                                 
c                                                                               
      double precision function twn(a,amin,amax)                                
      implicit double precision(A-H,O-Z)                                        
      common /dindiv/ data(255)                                                 
      if (amin.gt.amax) then                                                    
        write(6,100) a,amin,amax,data(100),data(6)                                
      continue                                                                  
      endif                                                                     
100   format(' Error in TWN',5G12.5)                                            
      twn = max(amin,min(amax,a))                                               
      return                                                                    
      end                                                                       
c                                                                               
c    this function rounds down to next lowest $50                               
c                                                                               
      double precision function trunc(value,modder)                             
      implicit double precision(A-H,O-Z)                                        
      double precision value,modder                                             
      trunc = value-mod(value,modder)                                           
      return                                                                    
      end                                                                       
c                                                                               
c     This function returns appropriate values based on marital status.         
c     First variable is MARITAL STATUS [data(02]                                
c     Second variable is value for filing as a SINGLE                           
c     Third variable is value for filing JOINTLY                                
c     Fourth variable is value for filing as HEAD of HOUSEHOLD                  
c     Fifth variable is value for filing MARRIED but SEPARATELY                 
c                                                                               
      double precision function filing(mstat,single,joint,hoh,separ)            
      implicit double precision (A-H,O-Z)                                       
      real single,joint,hoh,separ                                               
      integer mstat                                                             
      filing = single                                                           
      if (mstat.eq.2.or.mstat.eq.5) filing = joint                              
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh                                
      if (mstat.eq.3.or.mstat.eq.6) filing = separ                              
      return                                                                    
      end                                                                       
c                                                                               
c     In(lawyr,year1,year2) returns a value of .true. if the year               
c     Contained in LAWYR is between year1 and year2, INCLUSIVE.                 
c     Year1 must be smaller than year2.                                         
c                                                                               
      logical function in(lawyr,year1,year2)                                    
      integer year1,year2,lawyr                                                 
      in = .false.                                                              
      if (lawyr.ge.year1.and.lawyr.le.year2) in = .true.                        
      return                                                                    
      end                                                                       
c                                                                               
c   ****************************************************************************
c    Miscellaneous Subroutines                                                  
c   ****************************************************************************
c                                                                               
c   This subroutine is necessary since V94, the table generator, uses           
c   it to call nlaw, the federal law routine.                                   
c                                                                               
      subroutine newtax(data,lawyr)                                             
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      double precision data                                                     
      call nlaw(data,lawyr)                                                     
      return                                                                    
      end                                                                       
c                                                                               
c   These subroutines prevent error messages in some earlier programs           
c                                                                               
      subroutine behave                                                         
      return                                                                    
      end                                                                       
      subroutine setup                                                          
      return                                                                    
      end                                                                       
      subroutine setage                                                         
      return                                                                    
      end                                                                       
      subroutine lawus                                                          
      return                                                                    
      end                                                                       
c                                                                               
c  Tax table lookups for 1993 and 1994 are done in the main subroutine          
c  Block data containing tax table information                                  
c  Check second block77 and block79                                             
c                                                                               
      block data bl62                                                           
      implicit double precision (A-H,O-Z)                                       
      common /tab62/ toptab(77),tmrtab(77),acctab(78),ibeg(3)                   
      data ibeg /1,26,51/                                                       
      data toptab /0.,2000.,4000.,6000.,8000.,10000.,                           
     &               12000.,14000.,16000.,18000.,20000.,                        
     &               22000.,26000.,32000.,38000.,                               
     &               44000.,50000.,60000.,70000.,80000.,                        
     &               90000.,100000.,150000.,200000.,1.e29,                      
     &        0.,4000.,8000.,12000.,16000.,20000.,24000.,                       
     &               28000.,32000.,36000.,                                      
     &               40000.,44000.,52000.,64000.,76000.,88000.,                 
     &               100000.,120000.,140000.,160000.,180000.,200000.,           
     &               300000.,400000.,1.e29,                                     
     &        0.,2000.,4000.,6000.,8000.,10000.,12000.,                         
     &               14000.,16000.,18000.,20000.,22000.,24000.,                 
     &               28000.,32000.,38000.,44000.,50000.,                        
     &               60000.,70000.,80000.,90000.,                               
     &               100000.,150000.,200000.,                                   
     &               300000.,1.e29/                                             
      data tmrtab  / 0.,.2,.22,.26,.3,                                          
     &                  .34,.38,.43,.47,.5 ,.53,                                
     &              .56,.59,.62,.65,.69,.72,.75,                                
     &              .78,.81,.84,.87,.89,.9 ,.91,                                
     &          0.,.2 ,.22,.26,.3 ,.34,                                         
     &              .38,.43,.47,.5 ,.53,.56,                                    
     &              .59,.62,.65,.69,.72,.75,                                    
     &              .78,.81,.84,.87,.89,.9 ,.91,                                
     &          0.,.2 ,.21,.24,.26,.3 ,                                         
     &              .32,.36,.39,.42,.43,.47,                                    
     &              .49,.52,.54,.58,                                            
     &              .62,.66,.68,.71,.74,.76,                                    
     &              .8 ,.83,.87,.9 ,.91/                                        
      data acctab /0.0,                                                         
     &                0.,400., 840.,1360.,1960.,2640.,                          
     &                  3400.,4260.,5200.,6200.,7260.,                          
     &                  8380.,10740.,14460.,18360.,22500.,                      
     &                  26820.,34320.,42120.,50220.,58620.,67320.,              
     &                  111820.,156820,1.e29,                                   
     &                0.,800.,1680.,2720.,3920.,5280.,6800.,                    
     &                  8520.,10400.,12400.,                                    
     &                 14520.,16760.,21480.,28920.,36720.,45000.,               
     &                 53640.,68640.,84240.,100440.,117240.,134640.,            
     &                 223640.,313640.,1.e29,                                   
     &                0.,400.,820.  ,1300.,1820.,2420.,3060.,                   
     &                  3780.,4560 .,5400.,6260.,7200.,8180.,                   
     &                 10260.,12420.,15900.,19620.,23580.,                      
     &                 30380.,37480.,44880.,52480.,                             
     &                 60480.,101980.,145480.,                                  
     &                 235480.,1.e29/                                           
      end                                                                       
c                                                                               
      block data bl64                                                           
      implicit double precision (A-H,O-Z)                                       
      common /tab64/ toptab(91),tmrtab(91),acctab(92),ibeg(3)                   
      data ibeg /1,28,55/                                                       
      data toptab  /0.,500.,1000.,1500.,2000.,4000.,                            
     &                6000.,8000.,10000.,12000.,14000.,                         
     &                16000.,18000.,20000.,22000.,26000.,32000.,                
     &                38000.,44000.,50000.,60000.,70000.,80000.,                
     &                90000.,100000.,200000.,1.e29,                             
     &              0.,1000.,2000.,3000.,4000.,8000.,12000.,                    
     &               16000.,20000.,24000.,28000.,32000.,36000.,                 
     &               40000.,44000.,52000.,64000.,76000.,88000.,                 
     &               100000.,120000.,140000.,160000.,180000.,200000.,           
     &               400000.,1.e29,                                             
     &              0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,             
     &               14000.,16000.,18000.,20000.,22000.,24000.,26000.,          
     &               28000.,32000.,36000.,38000.,40000.,44000.,50000.,          
     &               52000.,60000.,64000.,70000.,76000.,80000.,88000.,          
     &               90000.,100000.,120000.,140000.,160000.,180000.,            
     &               200000.,1.e29/                                             
      data tmrtab /0.,.16,.165,.175,.18,.2,.235,.27,.305,                       
     &                 .34,.375,.41, .445,.475,.505,                            
     &                .535,.56,.585,.61,.635,.66,.685,.71,                      
     &                .735,.75,.765,.77,                                        
     &              0.,.16,.165,.175,.18,.2,.235,.27,.305,.34,                  
     &                .375,.41,.445,.475,.505,.535,.56,                         
     &                .585,.61,.635,.66,.685,.71,.735,.75,                      
     &                .765,.77,                                                 
     &              0.,.16,.175,.19,.22,.23,.27,.29,                            
     &                .32,.34,.375,.39,.425,.435,.455,.47,                      
     &                .485,.515,.53,.54,.56,.585,.595,                          
     &                .61,.62,.635,.65,.66,.67,.69,.695,                        
     &                .71,.725,.74,.75,.755,.77/                                
                                                                                
      data acctab /0.0,                                                         
     &                0.,80., 162.5,250.,340.,740.,                             
     &                  1210.,1750.,2360.,3040.,3790.,                          
     &                  4610.,5500.,6450.,7460.,9600.,                          
     &                  12960.,16470.,20130.,23940.,30540.,37390.,              
     &                  44490.,51840,59340.,135840.,1.e29,                      
     &                0.,160.,325.,500.,680.,1480.,2420.,                       
     &                  3500.,4720.,6080.,7580.,9220.,                          
     &                 11000.,12900.,14920.,19200.,25920.,32940.,               
     &                 40260.,47880.,61080.,74780.,88980.,103680.,              
     &                 118680.,271680.,1.e29,                                   
     &                0.,160.,335.,715.,1155.,1615.,2155.,                      
     &                  2735.,3375.,4055.,4805.,5585.,6435.,                    
     &                  7305.,8215.,9155.,11095.,13155.,14215.,                 
     &                 15295.,17535.,21045.,22235.,                             
     &                 27115.,29595.,33405.,37305.,39945.,45305.,               
     &                 46685.,53635.,67835.,82335.,97135.,112135.,              
     &                 127235.,1.e29/                                           
      end                                                                       
                                                                                
c                                                                               
      block data bl70                                                           
      implicit double precision (A-H,O-Z)                                       
      common /tab70/ toptab(86),tmrtab(86),acctab(87),ibeg(3)                   
      data ibeg /1,27,53/                                                       
      data toptab  /0.,500.,1000.,1500.,2000.,                                  
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,            
     &               18000.,20000.,22000.,                                      
     &               26000.,32000.,38000.,44000.,50000.,                        
     &               60000.,70000.,80000.,90000.,100000.,1.e29,                 
     &          0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,          
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,          
     &               64000.,76000.,88000.,100000.,120000.,140000.,              
     &               160000.,180000.,200000.,1.e29,                             
     &          0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,          
     &                16000.,18000.,20000.,22000.,24000.,26000.,                
     &               28000.,32000.,36000.,38000.,40000.,44000.,                 
     &               50000.,52000.,64000.,70000.,76000.,80000.,                 
     &               88000.,100000.,120000.,140000.,160000.,180000.,            
     &               1.e29/                                                     
      data tmrtab /0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,                      
     &                .36,.39,.42,.45,.48,.5,.53,.55,                           
     &                .58,.6,.62,.64,.66,.68,.69,.7,                            
     &             0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,                  
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,                        
     &                .62,.64,.66,.68,.69,.7,                                   
     &             0.,.14,.16,.18,.2,.22,.25,.27,                               
     &                .31,.32,.35,.36,.4,.41,.43,.45,                           
     &                .46,.48,.5,.52,.53,.55,.56,.58,.59,.61,                   
     &                .62,.63,.64,.66,.67,.68,.69,.7/                           
                                                                                
      data acctab /0.0,                                                         
     &                0.,70., 145.,225.,310.,690.,                              
     &                  1130.,1630.,2190.,2830.,3550.,                          
     &                  4330.,5170.,6070.,7030.,9030.,                          
     &                 12210.,15510.,18990.,22590.,28790.,35190.,               
     &                 41790.,48590.,55490.,1.e29,                              
     &                0.,140.,290.,450.,620.,1380.,2260.,                       
     &                  3260.,4380.,5660.,7100.,8660.,                          
     &                 10340.,12140.,14060.,18060.,24420.,31020.,               
     &                 37980.,45180.,57580.,70380.,83580.,97180.,               
     &                 110980.,1.e29,                                           
     &                0.,140.,300.,660.,1060.,1500.,2000.,                      
     &                  2540.,3160.,3800.,4500.,5220.,6020.,                    
     &                  6840.,7700.,8600.,10440.,12360.,13360.,                 
     &                 14400.,16520.,19820.,20940.,                             
     &                 27900.,31440.,35100.,37580.,42620.,50300.,               
     &                 63500.,76900.,90500.,104300.,                            
     &                 1.e29/                                                   
      end                                                                       
c                                                                               
      block data bl74                                                           
      implicit double precision (A-H,O-Z)                                       
      common /tab74/ toptab(86),tmrtab(86),acctab(87),ibeg(3)                   
      data ibeg /1,27,53/                                                       
      data toptab  /0.,500.,1000.,1500.,2000.,                                  
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,            
     &               18000.,20000.,22000.,                                      
     &               26000.,32000.,38000.,44000.,50000.,                        
     &               60000.,70000.,80000.,90000.,100000.,1.e29,                 
     &            0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,        
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,          
     &               64000.,76000.,88000.,100000.,120000.,140000.,              
     &               160000.,180000.,200000.,1.e29,                             
     &            0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,        
     &                16000.,18000.,20000.,22000.,24000.,26000.,                
     &               28000.,32000.,36000.,38000.,40000.,44000.,                 
     &               50000.,52000.,64000.,70000.,76000.,80000.,                 
     &               88000.,100000.,120000.,140000.,160000.,180000.,            
     &               1.e29/                                                     
      data tmrtab /0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,                      
     &                 .29,.31,.34,.36,.38,.4,.45,.5,                           
     &                 .55,.6,.62,.64,.66,.68,.69,.7,                           
     &           0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,                    
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,                        
     &                .62,.64,.66,.68,.69,.7,                                   
     &           0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,                        
     &              .31,.32,.35,.36,.38,.41,.42,.45,.48,                        
     &              .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,                    
     &              .66,.67,.68,.69,.7/                                         
      data acctab /0.0,                                                         
     &                0.,70., 145.,225.,310.,690.,                              
     &                  1110.,1590.,2090.,2630.,3210.,                          
     &                  3830.,4510.,5230.,5990.,7590.,                          
     &                 10290.,13290.,16590.,20190.,26390.,32790.,               
     &                 39390.,46190.,53090.,1.e29,                              
     &                0.,140.,290.,450.,620.,1380.,2260.,                       
     &                  3260.,4380.,5660.,7100.,8660.,                          
     &                 10340.,12140.,14060.,18060.,24420.,31020.,               
     &                 37980.,45180.,57580.,70380.,83580.,97180.,               
     &                 110980.,1.e29,                                           
     &                0.,140.,300.,660.,1040.,1480.,1940.,                      
     &                  2440.,2980.,3540.,4160.,4800.,5500.,                    
     &                  6220.,6980.,7800.,9480.,11280.,12240.,                  
     &                 13260.,15340.,18640.,19760.,                             
     &                 26720.,30260.,33920.,36400.,41440.,49120.,               
     &                 62320.,75720.,89320.,103120.,                            
     &                 1.e29/                                                   
c                                                                               
      end                                                                       
c                                                                               
      block data bloc77                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab77/ ibeg(3),iend(3),toptab(83),tmrtab(83),acctab(83)           
      data ibeg /1,26,51/                                                       
      data iend /25,50,83/                                                      
      data toptab /500.,1000.,1500.,2000.,4000.,6000.,8000.,                    
     &               10000.,12000.,14000.,16000.,18000.,20000.,                 
     &               22000.,26000.,32000.,38000.,44000.,50000.,                 
     &               60000.,70000.,80000.,90000.,100000.,1.e29,                 
     &               1000.,2000.,3000.,4000.,8000.,12000.,16000.,               
     &               20000.,24000.,28000.,32000.,36000.,40000.,                 
     &               44000.,52000.,64000.,76000.,88000.,100000.,                
     &               120000.,140000.,160000.,180000.,200000.,                   
     &               1.e29,1000.,2000.,4000.,6000.,8000.,10000.,                
     &               12000.,14000.,16000.,18000.,20000.,22000.,                 
     &               24000.,26000.,28000.,32000.,36000.,38000.,                 
     &               40000.,44000.,50000.,52000.,64000.,70000.,                 
     &               76000.,80000.,88000.,100000.,120000.,                      
     &               140000.,160000.,180000.,1.e29/                             
      data tmrtab/0.14,0.15,0.16,0.17,0.19,0.21,0.24,0.25,0.27,0.29,            
     *0.31,0.34,0.36,0.38,0.40,0.45,0.50,0.55,0.60,0.62,0.64,0.66,0.68,         
     *0.69,0.70,                                                                
     *0.14,0.15,0.16,0.17,0.19,0.22,0.25,0.28,0.32,0.36,0.39,0.42,0.45,         
     *0.48,0.50,0.53,0.55,0.58,0.60,0.62,0.64,0.66,0.68,0.69,0.70,              
     *0.14,0.16,0.18,0.19,0.22,0.23,0.25,0.27,0.28,0.31,0.32,0.35,0.36,         
     *0.38,0.41,0.42,0.45,0.48,0.51,0.52,0.55,0.56,0.58,0.59,0.61,0.62,         
     *0.63,0.64,0.66,0.67,0.68,0.69,0.70/                                       
      data acctab/0.,70.,145.,225.,310.,690.,1110.,1590.,2090.,2630.,           
     *3210.,3830.,4510.,5230.,5990.,7590.,10290.,13290.,16590.,20190.,          
     *26390.,32790.,39390.,46190.,53090.,                                       
     *0.,140.,290.,450.,620.,1380.,2260.,3260.,4380.,5660.,7100.,8660.,         
     *10340.,12140.,14060.,18060.,24420.,31020.,37980.,45180.,57580.,           
     *70380.,83580.,97180.,110980.,                                             
     *0.,140.,300.,660.,1040.,1480.,1940.,2440.,2980.,3540.,4160.,4800.,        
     *5500.,6220.,6980.,7800.,9480.,11280.,12240.,13260.,15340.,18640.,         
     *19760.,26720.,30260.,33920.,36400.,41440.,49120.,62320.,75720.,           
     *89320.,103120./                                                           
c                                                                               
      end                                                                       
c                                                                               
      block data bloc79                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab79/ toptab(52),tmrtab(52),acctab(53),ibeg(3)                   
      data ibeg /35,1,18/                                                       
      data toptab /                                                             
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,          
     2 45800.,60000.,85600.,109400.,162400.,215400.,1.e29,                      
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,                  
     4 28800.,34100.,44700.,60600.,81800.,108300.,161300.,1.e29,                
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,            
     6 23500.,28800.,34100.,41500.,55300.,81800.,108300.,1.e29/                 
      data tmrtab   /                                                           
     1 2*0.,.14,.16,.18,.21,.24,.28,.32,.37,.43,.49,.54,.59,.64,.68,.7,         
     2 2*.0,.14,.16,.18,.22,.24,.26,.31,.36,.42,.46,.54,.59,.63,.68,.70,        
     3 2*0.,.14,.16,.18,.19,.21,.24,.26,.30,.34,.39,.44,.49,.55,.63,            
     4 .68,.70/                                                                 
      data acctab   /0.0,                                                       
     1 2*0.,294.,630.,1404.,2265.,3273.,4505.,6201.,8162.,12720.,               
     2 19678.,33502.,47544.,81464.,117504.,999.e29,                             
     3 2*0.,294.,630.,1026.,1708.,2476.,3308.,4951.,6859.,9085.,13961.,         
     4 22547.,35055.,51750.,87790.,999.e29 ,                                    
     5 2*0.,154.,314.,692.,1072.,1555.,2059.,2605.,3565.,5367.,                 
     6 7434.,9766.,13392.,20982.,37677.,55697.,999.e29/                         
c                                                                               
      end                                                                       
c                                                                               
      block data bl77                                                           
      implicit double precision (A-H,O-Z)                                       
      common /l6077/ toptab(89),tmrtab(89),acctab(90),ibeg(3)                   
      data ibeg /1,28,55/                                                       
      data toptab /0.,2200.,2700.,3200.,3700.,                                  
     &                4200.,6200.,8200.,10200.,12200.,14200.,16200.,            
     &               18200.,20200.,22200.,                                      
     &               24200.,28200.,34200.,40200.,46200.,                        
     &               52200.,62200.,72200.,82200.,92200.,                        
     &               102200,1.e29,                                              
     &          0.,3200.,4200.,5200.,6200.,7200.,11200.,15200.,19200.,          
     &               23200.,27200.,31200.,35200.,39200.,43200.,47200.,          
     &               55200.,67200.,79200.,91200.,103200.,123200.,               
     &               143200.,163200.,183200.,203200.,1.e29,                     
     &          0.,2200.,3200.,4200.,6200.,8200.,10200.,12200.,14200.,          
     &                16200.,18200.,20200.,22200.,24200.,26200.,                
     &               28200.,30200.,34200.,38200.,40200.,                        
     &               42200.,46200.,52200.,54200.,66200.,72200.,                 
     &               78200.,82200.,90200.,102200.,122200.,142200.,              
     &               162200.,182200.,1.e29/                                     
      data tmrtab /2*0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,                    
     &                .29,.31,.34,.36,.38,.4,.45,.5,                            
     &                .55,.6,.62,.64,.66,.68,.69,.7,                            
     &              2*0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,               
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,                        
     &                .62,.64,.66,.68,.69,.7,                                   
     &              2*0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,                   
     &                   .31,.32,.35,.36,.38,.41,.42,.45,.48,                   
     &                  .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,                
     &                  .66,.67,.68,.69,.7/                                     
      data acctab /0.0,                                                         
     &               2*0.,70., 145.,225.,310.,690.,                             
     &                  1110.,1590.,2090.,2630.,3210.,                          
     &                  3830.,4510.,5230.,5990.,7590.,                          
     &                 10290.,13290.,16590.,20190.,26390.,32790.,               
     &                 39390.,46190.,53090.,1.e29,                              
     &               2*0.,140.,290.,450.,620.,1380.,2260.,                      
     &                  3260.,4380.,5660.,7100.,8660.,                          
     &                 10340.,12140.,14060.,18060.,24420.,31020.,               
     &                 37980.,45180.,57580.,70380.,83580.,97180.,               
     &                 110980.,1.e29,                                           
     &               2*0.,140.,300.,660.,1040.,1480.,1940.,                     
     &                  2440.,2980.,3540.,4160.,4800.,5500.,                    
     &                  6220.,6980.,7800.,9480.,11280.,12240.,                  
     &                 13260.,15340.,18640.,19760.,                             
     &                 26720.,30260.,33920.,36400.,41440.,49120.,               
     &                 62320.,75720.,89320.,103120.,                            
     &                 1.e29/                                                   
c                                                                               
      end                                                                       
c                                                                               
      block data bl79                                                           
      implicit double precision (A-H,O-Z)                                       
      common /l6079/ toptab(52),tmrtab(52),acctab(53),ibeg(3)                   
      data ibeg /1,19,36/                                                       
      data toptab /0.,2300.,3400.,4400.,6500.,8500.,                            
     &                10800.,12900.,15000.,18200.,23500.,                       
     &                28800.,34100.,41500.,55300.,81800.,108300.,               
     &               1.e29,                                                     
     &             0.,3400.,5500.,7600.,11900.,16000.,20200.,                   
     &               24600.,29900.,35200.,45800.,60000.,85600.,                 
     &               109400.,162400.,215400.,1.e29,                             
     &             0.,2300.,4400.,6500.,8700.,11800.,15000.,18200.,             
     &              23500.,28800.,34100.,44700.,                                
     &               60600.,81800.,108300.,161300.,1.e29/                       
      data tmrtab /2*0.,.14,.16,.18,.19,.21,.24,.26,                            
     &                .30,.34,.39,.44,.49,.55,                                  
     &                .63,.68,.7,                                               
     &              2*0.,.14,.16,.18,.21,.24,.28,.32,.37,                       
     &                .43,.49,.54,.59,.64,.68,.7,                               
     &              2*0.,.14,.16,.18,.22,.24,.26,                               
     &                .31,.36,.42,.46, .54,.59,.63,.68,.7/                      
      data acctab /0.0,                                                         
     &               2*0.,154., 314.,692.,1072.,1555.,                          
     &                   2059.,2605.,3565.,5367.,7434.,                         
     &                   9766.,13392.,20982.,37677.,55697., 1.e29,              
     &               2*0.,294.,630.,1404.,2265.,3273.,4505.,                    
     &                   6201.,8162.,12720.,19678.,33502.,                      
     &                   47544.,81464.,117504., 1.e29,                          
     &               2*0.,294.,630.,1026.,1708.,2476.,3308.,                    
     &                   4951.,6859.,9085.,13961.,22547.,35055.,                
     &                  51750.,87790., 1.e29/                                   
c                                                                               
      end                                                                       
c                                                                               
      block data bloc82                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab82/  toptab(43),tmrtab(43),acctab(44),ibeg(3)                  
      data ibeg /29,1,15/                                                       
      data toptab /                                                             
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,          
     2 45800.,60000.,85600.,1.e29,                                              
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,                  
     4 28800.,34100.,44700.,60600.,1.e29,                                       
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,            
     6 23500.,28800.,34100.,41500.,1.e29/                                       
      data tmrtab   /                                                           
     1 2*0.,.12,.14,.16,.19,.22,.25,.29,.33,.39,.44,.49,.50,                    
     2 2*0.,.12,.14,.16,.20,.22,.23,.28,.32,.38,.41,.49,.50,                    
     3 2*0.,.12,.14,.16,.17,.19,.22,.23,.27,.31,.35,.40,.44,.50/                
      data acctab   /0.0,                                                       
     1 2*0.,252.,546.,1234.,2013.,2937.,4037.,5574.,7323.,11457.,17705.,        
     2 30249.,999.e29,                                                          
     3 2*0.,252.,546.,898.,1518.,2222.,2958.,4442.,6138.,8152.,12498.,          
     4 20289.,999.e29,                                                          
     5 2*0.,132.,272.,608.,948.,1385.,1847.,2330.,3194.,4837.,6692.,            
     6 8812.,12068.,999.e29/                                                    
c                                                                               
      end                                                                       
c                                                                               
      block data bloc83                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab83/ toptab(46),tmrtab(46),acctab(47),ibeg(3)                   
      data ibeg /31,1,16/                                                       
      data toptab /                                                             
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,          
     2 45800.,60000.,85600.,109400.,.999e29,                                    
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,                  
     4 28800.,34100.,44700.,60600.,81800.,999.e29,                              
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,            
     6 23500.,28800.,34100.,41500.,55300.,999.e29/                              
      data tmrtab /                                                             
     1 2*0.,.11,.13,.15,.17,.19,.23,.26,.30,.35,.40,.44,.48,.5,                 
     2 2*0.,.11,.13,.15,.18,.19,.21,.25,.29,.34,.37,.44,.48,.50,                
     3 2*0.,.11,.13,.15,.15,.17,.19,.21,.24,.28,.32,.36,.40,.45,.50/            
      data acctab /0.0,                                                         
     1 2*0.,231.,504.,1149.,1846.,2644.,3656.,5034.,6624.,10334.,16014.,        
     2 27278.,38702.,999.e29,                                                   
     3 2*0.,231.,504.,834.,1392.,2000.,2672.,3997.,5534.,7336.,11258.,          
     4 18254.,28430.,999.e29,                                                   
     5 2*0.,121.,251.,566.,866.,1257.,1656.,2097.,2865.,4349.,6045.,            
     6 7953.,10913.,17123.,999.e29/                                             
c                                                                               
      end                                                                       
c                                                                               
      block data bloc84                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab84/ toptab(49),tmrtab(49),acctab(50),ibeg(3)                   
      data ibeg /33,1,17/                                                       
      data toptab /                                                             
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,          
     2 45800.,60000.,85600.,109400.,162400.,1.e29,                              
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,                  
     4 28800.,34100.,44700.,60600.,81800.,108300.,1.e29,                        
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,            
     6 23500.,28800.,34100.,41500.,55300.,81800.,1.e29/                         
      data tmrtab   /                                                           
     1 2*0.d0,.11d0,.12d0,.14d0,.16d0,.18,.22,.25,.28,.33,.38,.42,.45,          
     $ 0.49,0.50,                                                               
     2 2*0.,.11,.12,.14,.17,.18,.20,.24,.28,.32,.35,.42,.45,                    
     $ 0.48,0.50,                                                               
     3 2*0.,.11,.12,.14,.15,.16,.18,.20,.23,.26,.30,.34,.38,.42,                
     $ 0.48,0.50/                                                               
      data acctab   /0.0,                                                       
     1 2*0.,231.,483.,1085.,1741.,2497.,3465.,4790.,6274.,9772.,15168.,         
     2 25920.,36630.,62600.,1.e29,                                              
     3 2*0.,231.,483.,791.,1318.,1894.,2534.,3806.,5290.,6986.,10696.,          
     4 17374.,26914.,39634.,1.e29,                                              
     5 2*0.,121.,241.,535.,835.,1203.,1581.,2001.,2737.,4115.,5705.,            
     6 7507.,10319.,16115.,28835.,1.e29/                                        
c                                                                               
      end                                                                       
c                                                                               
      block data bloc87                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab87/ toptab(18),tmrtab(18),acctab(19),ibeg(3)                   
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,3000.,28000.,45000.,90000.,1.e29,                                     
     3 0.,2500.,23000.,38000.,80000.,1.e29,                                     
     5 0.,1800.,16800.,27000.,54000.,1.e29/                                     
      data tmrtab /                                                             
     1 0.d0,.11d0,.15d0,.28d0,.35d0,.385d0,                                     
     2 0.d0,.11d0,.15d0,.28d0,.35d0,.385d0,                                     
     3 0.d0,.11d0,.15d0,.28d0,.35d0,.385d0/                                     
      data acctab /0.0,                                                         
     1 0.,330,4080.,8840.,24590.,1.e29,                                         
     3 0.,275,3350.,7550.,22250.,1.e29,                                         
     5 0.,198,2448.,5304.,14754.,1.e29/                                         
c                                                                               
      end                                                                       
c                                                                               
      block data bloc88                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab88/ toptab(9),tmrtab(9),acctab(10),ibeg(3)                     
      data ibeg /7,1,4/                                                         
      data toptab /                                                             
     1 0.,29750.,1.e29,                                                         
     3 0.,23900.,1.e29,                                                         
     5 0.,17850.,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,                                                        
     2 0.d0,.15d0,.28d0,                                                        
     3 0.d0,.15d0,.28d0/                                                        
      data acctab /0.0,                                                         
     1 0.,4462.5,1.e29,                                                         
     3 0.,3585.,1.e29,                                                          
     5 0.,2677.5,1.e29/                                                         
c                                                                               
      end                                                                       
c                                                                               
      block data bloc91                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab91/  toptab(12),tmrtab(12),acctab(13),ibeg(3)                  
      data ibeg /9,1,5/                                                         
      data toptab /                                                             
     1 0.,34000.,82150.,1.e29,                                                  
     2 0.,27300.,70450.,1.e29,                                                  
     3 0.,20350.,49300.,1.e29/                                                  
      data tmrtab   /                                                           
     1 0.,.15d0,.28d0,.31d0,                                                    
     2 0.,.15d0,.28d0,.31d0,                                                    
     3 0.,.15d0,.28d0,.31d0/                                                    
      data acctab   /0.0,                                                       
     1 0.,5100,18582,1.e29,                                                     
     2 0.,4095.,16177,1.e29,                                                    
     3 0.,3052.5,11158.5,1.e29/                                                 
c                                                                               
      end                                                                       
c                                                                               
c     Tax table lookup Clinton 17 Feb 1993 plan                                 
c     This table is used only for 1993, because some brackets are               
c     indexed and some are not.                                                 
c                                                                               
      block data bloc93                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab93/ toptab(18),tmrtab(18),acctab(19),ibeg(3)                   
      data ibeg /13,1,7/                                                        
      data toptab  /                                                            
     1 0.,36900.,89150.,140000.,250000.,1.e29,                                  
     2 0.,29600.,76400.,127500.,250000.,1.e29,                                  
     3 0.,22100.,53500.,115000.,250000.,1.e29/                                  
      data tmrtab /                                                             
     1 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     2 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     3 0.,.15d0,.28d0,.31d0,.36d0,.396d0/                                       
      data acctab /0.0,                                                         
     1 0.,5100.,18582.,32775.,68962.,1.e29,                                     
     2 0.,4095.,16177.,26914.,71326.,1.e29,                                     
     3 0.,3052.5,11158.5,19670.,74280.,1.e29/                                   
c                                                                               
      end                                                                       
c                                                                               
      block data bloc94                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab94/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,38000.,91850.,140000.,250000.,1.e29,                                  
     2 0.,30500.,78700.,127500.,250000.,1.e29,                                  
     3 0.,22750.,55100.,115000.,250000.,1.e29/                                  
      data tmrtab /                                                             
     1 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     2 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     3 0.,.15d0,.28d0,.31d0,.36d0,.396d0/                                       
      end                                                                       
c                                                                               
      block data bloc95                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab95/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,39000.,94250.,143600.,256500.,1.e29,                                  
     2 0.,31250.,80750.,130800.,256500.,1.e29,                                  
     3 0.,23350.,56550.,117950.,256500.,1.e29/                                  
      data tmrtab /                                                             
     1 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     2 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     3 0.,.15d0,.28d0,.31d0,.36d0,.396d0/                                       
      end                                                                       
c                                                                               
      block data bloc96                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab96/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,40100.,96900.,147700.,263750.,1.e29,                                  
     2 0.,32150.,83050.,134500.,263750.,1.e29,                                  
     3 0.,24000.,58150.,121300.,263750.,1.e29/                                  
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
      end                                                                       
c                                                                               
c  tax brackets for 1997                                                        
c                                                                               
      block data bloc97                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab97/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,41200.,99600.,151750.,271050.,1.e29,                                  
     2 0.,33050.,85350.,138200.,271050.,1.e29,                                  
     3 0.,24650.,59750.,124650.,271050.,1.e29/                                  
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets for 1998                                                        
c                                                                               
      block data bloc98                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab98/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,42350.,102300.,155950.,278450.,1.e29,                                 
     2 0.,33950., 87700.,142000.,278450.,1.e29,                                 
     3 0.,25350., 61400.,128100.,278450.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets for 1999                                                        
c                                                                               
      block data bloc99                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab99/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,43050.,104050.,158550.,283150.,1.e29,                                 
     2 0.,34550., 89150.,144400.,283150.,1.e29,                                 
     3 0.,25750., 62450.,130250.,283150.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets for 2000                                                        
c                                                                               
      block data bloc00                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab00/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,43850.,105950.,161450.,288350.,1.e29,                                 
     2 0.,35150., 90800.,147050.,288350.,1.e29,                                 
     3 0.,26250., 63550.,132600.,288350.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2001                                                            
c                                                                               
      block data bloc01                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab01/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,12000.,45200.,109250.,166500.,297350.,1.e29,                          
     2 0.,10000.,36250., 93650.,151650.,297350.,1.e29,                          
     3 0., 6000.,27050., 65550.,136750.,297350.,1.e29/                          
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.275d0,.305d0,.355d0,.391d0,                            
     2 0.d0,.10d0,.15d0,.275d0,.305d0,.355d0,.391d0,                            
     3 0.d0,.10d0,.15d0,.275d0,.305d0,.355d0,.391d0/                            
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2002                                                            
c                                                                               
      block data bloc02                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab02/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,12000.d0,46700.d0,112850.d0,171950.d0,307050.d0,1.e29,              
     2 0.d0,10000.d0,37450.d0, 96700.d0,156600.d0,307050.d0,1.e29,              
     3 0.d0, 6000.d0,27950.d0, 67700.d0,141250.d0,307050.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0,                               
     2 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0,                               
     3 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0/                               
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2003                                                            
c                                                                               
      block data bloc03                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab03/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14000.d0,56800.d0,114650.d0,174700.d0,311950.d0,1.e29,              
     2 0.d0,10000.d0,38050.d0, 98250.d0,159100.d0,311950.d0,1.e29,              
     3 0.d0, 7000.d0,28400.d0, 68800.d0,143500.d0,311950.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2004                                                            
c                                                                               
      block data bloc04                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab04/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14300.d0,58100.d0,117250.d0,178650.d0,319100.d0,1.e29,              
     2 0.d0,10200.d0,38900.d0,100500.d0,162700.d0,319100.d0,1.e29,              
     3 0.d0, 7150.d0,29050.d0, 70350.d0,146750.d0,319100.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2005                                                            
c                                                                               
      block data bloc05                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab05/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14600.d0,59400.d0,119950.d0,182800.d0,326450.d0,1.e29,              
     2 0.d0,10450.d0,39800.d0,102800.d0,166450.d0,326450.d0,1.e29,              
     3 0.d0, 7300.d0,29700.d0, 71950.d0,150150.d0,326450.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2006                                                            
c                                                                               
      block data bloc06                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab06/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,15100.d0,61300.d0,123700.d0,188450.d0,336550.d0,1.e29,                
     2 0.,10750.d0,41050.d0,106000.d0,171650.d0,336550.d0,1.e29,                
     3 0., 7550.d0,30650.d0, 74200.d0,154800.d0,336550.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2007                                                            
c                                                                               
      block data bloc07                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab07/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,15650.d0,63700.d0,128500.d0,195850.d0,349700.d0,1.e29,                
     2 0.,11200.d0,42650.d0,110100.d0,178350.d0,349700.d0,1.e29,                
     3 0., 7825.d0,31850.d0, 77100.d0,160850.d0,349700.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2008                                                            
c                                                                               
      block data bloc08                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab08/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,16050.d0,65100.d0,131450.d0,200300.d0,357700.d0,1.e29,                
     2 0.,11450.d0,43650.d0,112650.d0,182400.d0,357700.d0,1.e29,                
     3 0., 8025.d0,32550.d0, 78850.d0,164550.d0,357700.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c                                                                               
c  tax brackets 2009                                                            
c                                                                               
      block data bloc09                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab09/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,16700.d0,67900.d0,137050.d0,208850.d0,372950.d0,1.e29,              
     2 0.d0,11950.d0,45500.d0,117450.d0,190200.d0,372950.d0,1.e29,              
     3 0.d0, 8350.d0,33950.d0, 82250.d0,171550.d0,372950.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c                                                                               
c                                                                               
c  tax brackets 2010                                                            
c                                                                               
      block data bloc10                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab10/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,16750.d0,68000.d0,137300.d0,209250.d0,373650.d0,1.e29,              
     2 0.d0,11950.d0,45550.d0,117650.d0,190550.d0,373650.d0,1.e29,              
     3 0.d0, 8375.d0,34000.d0, 82400.d0,171850.d0,373650.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2011                                                            
c                                                                               
      block data bloc11                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab11/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,17000.d0,69000.d0,139350.d0,212300.d0,379150.d0,1.e29,              
     2 0.d0,12150.d0,46250.d0,119400.d0,193350.d0,379150.d0,1.e29,              
     3 0.d0, 8500.d0,34500.d0, 83600.d0,174400.d0,379150.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2012                                                            
c                                                                               
      block data bloc12                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab12/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,17400.d0,70700.d0,142700.d0,217450.d0,388350.d0,1.e29,              
     2 0.d0,12400.d0,47350.d0,122300.d0,198050.d0,388350.d0,1.e29,              
     3 0.d0, 8700.d0,35350.d0, 85650.d0,178650.d0,388350.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2013                                                            
c                                                                               
      block data bloc13                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab13/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,17850.d0,72500.d0,146400.d0,223050.d0,398350.d0,                    
     1 450000.d0,1.e29,                                                         
     2 0.d0,12750.d0,48600.d0,125450.d0,203150.d0,398350.d0,                    
     2 425000.d0,1.e29,                                                         
     3 0.d0, 8925.d0,36250.d0, 87850.d0,183250.d0,398350.d0,                    
     3 400000.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2014                                                            
c                                                                               
      block data bloc14                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab14/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18150.d0,73800.d0,148850.d0,226850.d0,405100.d0,                    
     1 457600.d0,1.e29,                                                         
     2 0.d0,12950.d0,49400.d0,127550.d0,206600.d0,405100.d0,                    
     2 432200.d0,1.e29,                                                         
     3 0.d0, 9075.d0,36900.d0, 89350.d0,186350.d0,405100.d0,                    
     3 406750.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2015                                                            
c                                                                               
      block data bloc15                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab15/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18450.d0,74900.d0,151200.d0,230450.d0,411500.d0,                    
     1 464850.d0,1.e29,                                                         
     2 0.d0,13150.d0,50200.d0,129600.d0,209850.d0,411500.d0,                    
     2 439000.d0,1.e29,                                                         
     3 0.d0, 9225.d0,37450.d0, 90750.d0,189300.d0,411500.d0,                    
     3 413200.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2016                                                            
c                                                                               
      block data bloc16                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab16/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18550.d0,75300.d0,151900.d0,231450.d0,413350.d0,                    
     1 466950.d0,1.e29,                                                         
     2 0.d0,13250.d0,50400.d0,130150.d0,210800.d0,413350.d0,                    
     2 441000.d0,1.e29,                                                         
     3 0.d0, 9275.d0,37650.d0, 91150.d0,190150.d0,413350.d0,                    
     3 415050.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2017                                                            
c                                                                               
      block data bloc17                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab17/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18650.d0,75900.d0,153100.d0,233350.d0,416700.d0,                    
     1 470700.d0,1.e29,                                                         
     2 0.d0,13350.d0,50800.d0,131200.d0,212500.d0,416700.d0,                    
     2 444550.d0,1.e29,                                                         
     3 0.d0, 9325.d0,37950.d0, 91900.d0,191650.d0,416700.d0,                    
     3 418400.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2018                                                            
c                                                                               
      block data bloc18                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab18/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19050.d0,77400.d0,165000.d0,315000.d0,400000.d0,                    
     1 600000.d0,1.e29,                                                         
     2 0.d0,13600.d0,51800.d0, 82500.d0,157500.d0,200000.d0,                    
     2 500000.d0,1.e29,                                                         
     3 0.d0, 9525.d0,38700.d0, 82500.d0,157500.d0,200000.d0,                    
     3 500000.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2019                                                            
c                                                                               
      block data bloc19                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab19/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19400.d0,78950.d0,168400.d0,321450.d0,408200.d0,                    
     1 612350.d0,1.e29,                                                         
     2 0.d0,13850.d0,52850.d0, 84200.d0,160700.d0,204100.d0,                    
     2 510300.d0,1.e29,                                                         
     3 0.d0, 9700.d0,39475.d0, 84200.d0,160725.d0,204100.d0,                    
     3 510300.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2020                                                            
c                                                                               
      block data bloc20                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab20/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19750.d0,80250.d0,171050.d0,326600.d0,414700.d0,                    
     1 622050.d0,1.e29,                                                         
     2 0.d0,14100.d0,53700.d0, 85500.d0,163300.d0,207350.d0,                    
     2 518400.d0,1.e29,                                                         
     3 0.d0, 9875.d0,40125.d0, 85525.d0,163300.d0,207350.d0,                    
     3 518400.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2021                                                            
c                                                                               
      block data bloc21                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab21/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19900.d0,81050.d0,172750.d0,329850.d0,418850.d0,                    
     1 628300.d0,1.e29,                                                         
     2 0.d0,14200.d0,54200.d0, 86350.d0,164900.d0,209400.d0,                    
     2 523600.d0,1.e29,                                                         
     3 0.d0, 9950.d0,40525.d0, 86375.d0,164925.d0,209425.d0,                    
     3 523600.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c                                                                               
c  tax brackets 2022                                                            
c                                                                               
      block data bloc22                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab22/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,20550.d0,83550.d0,178150.d0,340100.d0,431900.d0,                    
     1 647850.d0,1.e29,                                                         
     2 0.d0,14650.d0,55900.d0, 89050.d0,170050.d0,215950.d0,                    
     2 539900.d0,1.e29,                                                         
     3 0.d0,10275.d0,41775.d0, 89075.d0,170050.d0,215950.d0,                    
     3 539900.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c
c                                                                               
c  tax brackets 2023                                                            
c                                                                               
      block data bloc23                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab23/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,22000.d0,89450.d0,190750.d0,364200.d0,462500.d0,                    
     1 693750.d0,1.e29,                                                         
     2 0.d0,15700.d0,59850.d0, 95350.d0,182100.d0,231250.d0,                    
     2 578125.d0,1.e29,                                                         
     3 0.d0,11000.d0,44725.d0, 95375.d0,182100.d0,231250.d0,                    
     3 578125.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
c
c  initialization comnew                                                        
c                                                                               
      block data comout                                                         
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      data comnew/255*1.0d0/                                                    
c                                                                               
      end                                                                       
c                                                                               
c                                                                               
c  initialization xndxa                                                         
c                                                                               
      block data xndx                                                           
      implicit double precision (A-H,O-Z)                                       
      common /xndxac/ xndxa(1981:2023)                                          
c                                                                               
c 12.03.2018 2018+ inflation rate 2.5% 
c 10.24.2022 the inflation rate for 2022 and 2023 to 2.59048d0,2.77388d0
        data xndxa /  .768d0, .815d0, .842d0, .879d0, .910d0, .927d0,           
     &        2*1.d0,1.041d0,1.091d0,1.144d0,1.204d0,1.241d0,1.279d0,           
     &       1.312d0,1.347d0,1.360d0,1.397d0,1.420d0,1.446d0,1.504d0,           
     &       1.554d0,1.579d0,1.620d0,1.660d0,1.702d0,1.744d0,1.788d0,           
     &       1.832d0,1.878d0,1.925d0,1.954d0,1.979d0,2.046d0,2.120d0,           
     &       2.196d0,2.276d0,2.3329d0,2.3912225d0,2.451003d0,2.512278d0,        
     &       2.59048d0,2.77388d0/                                                
      end                                                                       
c                                                                               
c                                                                               
c  initialization ssmax                                                         
c                                                                               
      block data ssm                                                            
      implicit double precision (A-H,O-Z)                                       
      common /ssmaxa/ ssmax(1960:2029)                                          
      data ssmax/                                                               
     6   4800.d0,   4800.d0,   4800.d0,   4800.d0,   4800.d0,                   
     6   4800.d0,   6600.d0,   6600.d0,   7800.d0,   7800.d0,                   
     7   7800.d0,   7800.d0,   9000.d0,  10800.d0,  13200.d0,                   
     7  14100.d0,  15300.d0,  16500.d0,  17700.d0,  22900.d0,                   
     8  25900.d0,  29700.d0,  32400.d0,  35700.d0,  37800.d0,                   
     8  39600.d0,  42000.d0,  43800.d0,  45000.d0,  48000.d0,                   
     9  51300.d0,  53400.d0,  55500.d0,  57600.d0,  60600.d0,                   
     9  61200.d0,  62700.d0,  65400.d0,  68400.d0,  72600.d0,                   
     &  76200.d0,  80400.d0,  84900.d0,  87000.d0,  87900.d0,                   
     &  90000.d0,  94200.d0,  97500.d0, 102000.d0, 106800.d0,                   
     & 106800.d0, 106800.d0, 110100.d0, 113700.d0, 117000.d0,                   
     & 118500.d0, 118500.d0, 127200.d0, 128400.d0, 132900.d0,                   
     & 137700.d0, 142800.d0, 147000.d0, 153600.d0, 159300.d0,                   
     & 165300.d0, 171300.d0, 177300.d0, 183600.d0, 190200.d0/                   
c actual numbers through 2022. Please update 2023+ when it is available.        
c Inna's note from 03.21.2022                                                   
      end                                                                       
c                                                                               
c                                                                               
c  initialization amtpi                                                         
c                                                                               
      block data amptpi                                                         
      implicit double precision (A-H,O-Z)                                       
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      data xndx/0.0d0/                                                          
      data amtpi/1.0d0/                                                         
      data almnpx/0.0d0/                                                        
      data egtrra/1.0d0/                                                        
      data almzbr/1.0d0/                                                        
      data almst/0.0d0/                                                         
c  initialization The President Tax Cut 2003                                    
c enders - continue gjtrra                                                      
      data enders/0.0d0/                                                        
      data gjtrra/0.0d0/                                                        
      data ratmul/1.0d0/                                                        
      data cgmul/1.0d0/                                                         
      data amtmul/1.0d0/                                                        
      data tipra/1.0d0/                                                         
c wilhlc for Mark Wilhelm                                                       
      data wilhlc/0.0d0/                                                        
      data extnd /101*0.0d0/                                                    
      end                                                                       
c                                                                               
c  parameter initialization for AMT                                             
c                                                                               
      block data almdat                                                         
      implicit double precision (A-H,O-Z)                                       
      common /alm/ almsp,almr1,almr2                                            
      data almsp/175000.0d0/                                                    
c almr1 - lower rate                                                            
      data almr1/.260d0/                                                        
c almr2 - higher rate                                                           
      data almr2/.280d0/                                                        
c                                                                               
      end                                                                       
c                                                                               
      block data params                                                         
      implicit double precision(A-H,O-Z)                                        
      common /user/ zbrack(3,1987:2023),exem(1987:2023),                        
     &crmax(1987:2023,0:3,1:2),ymax(1987:2023,0:3,1:2),                         
     1rtbase(1987:2023,0:3), rtless(1987:2023,0:3),                             
     2chmax(1998:2023),ealim(2001:2023),cphas(7)                                
      data zbrack/ 2540.d0, 3760.d0, 2540.d0, 3000.d0, 5000.d0, 4400.d0,        
     9             3100.d0, 5200.d0, 4550.d0, 3250.d0, 5450.d0, 4750.d0,        
     1             3400.d0, 5700.d0, 5000.d0, 3600.d0, 6000.d0, 5250.d0,        
     3             3700.d0, 6200.d0, 5450.d0, 3800.d0, 6350.d0, 5600.d0,        
     5             3900.d0, 6550.d0, 5750.d0, 4000.d0, 6700.d0, 5900.d0,        
     7             4150.d0, 6900.d0, 6050.d0, 4250.d0, 7100.d0, 6250.d0,        
     9             4300.d0, 7200.d0, 6350.d0, 4400.d0, 7350.d0, 6450.d0,        
     1             4550.d0, 7600.d0, 6650.d0, 4700.d0, 7850.d0, 6900.d0,        
     3             4750.d0, 9500.d0, 7000.d0, 4850.d0, 9700.d0, 7150.d0,        
     5             5000.d0,10000.d0, 7300.d0, 5150.d0,10300.d0, 7550.d0,        
     7             5350.d0,10700.d0, 7850.d0, 5450.d0,10900.d0, 8000.d0,        
     9             5700.d0,11400.d0, 8350.d0, 5700.d0,11400.d0, 8400.d0,        
     1             5800.d0,11600.d0, 8500.d0, 5950.d0,11900.d0, 8700.d0,        
     3             6100.d0,12200.d0, 8950.d0, 6200.d0,12400.d0, 9100.d0,        
     5             6300.d0,12600.d0, 9250.d0, 6300.d0,12600.d0, 9300.d0,        
     7             6350.d0,12700.d0, 9350.d0,12000.d0,24000.d0,18000.d0,        
     9            12200.d0,24400.d0,18350.d0,12400.d0,24800.d0,18650.d0,        
     1            12550.d0,25100.d0,18800.d0,12950.d0,25900.d0,19400.d0,        
     3            13850.d0,27700.d0,20800.d0/                                   
      data exem /                                                               
     & 1900.d0,1950.d0,2000.d0,2050.d0,2150.d0,2300.d0,2350.d0,2450.d0,         
     & 2500.d0,2550.d0,2650.d0,2700.d0,2750.d0,2800.d0,2900.d0,3000.d0,         
     & 3050.d0,3100.d0,3200.d0,3300.d0,3400.d0,3500.d0,2*3650.d0,               
     & 3700.d0,3800.d0,3900.d0,3950.d0,4000.d0,2*4050.d0,6*0.d0/                
      data crmax/                                                               
     &     0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0, 306.d0,        
     &   314.d0, 323.d0, 332.d0, 341.d0, 347.d0, 353.d0, 364.d0, 376.d0,        
     &   382.d0, 390.d0, 399.d0, 412.d0, 428.d0, 438.d0, 457.d0, 457.d0,        
     &   464.d0, 475.d0, 487.d0, 496.d0, 503.d0, 506.d0, 510.d0, 519.d0,        
     &   529.d0, 538.d0,1502.d0,560.d0,600.d0,                                       
     1   851.d0, 874.d0, 910.d0, 953.d0,1192.d0,1324.d0,1434.d0,2038.d0,        
     1  2094.d0,2152.d0,2210.d0,2271.d0,2312.d0,2353.d0,2428.d0,2506.d0,        
     1  2547.d0,2604.d0,2662.d0,2747.d0,2853.d0,2917.d0,3043.d0,3050.d0,        
     1  3094.d0,3169.d0,3250.d0,3305.d0,3359.d0,3373.d0,3400.d0,3461.d0,        
     1  3526.d0,3584.d0,3618.d0,3733.d0,3995.d0,                                      
     2   851.d0, 874.d0, 910.d0, 953.d0,1235.d0,1384.d0,1511.d0,2528.d0,        
     2  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,        
     2  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5028.d0,5036.d0,        
     2  5112.d0,5236.d0,5372.d0,5460.d0,5548.d0,5572.d0,5616.d0,5716.d0,        
     2  5828.d0,5920.d0,5980.d0,6164.d0,6604.d0,                                      
     3   851.d0, 874.d0, 910.d0, 953.d0,1235.d0,1384.d0,1511.d0,2528.d0,        
     3  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,        
     3  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5657.d0,5666.d0,        
     3  5751.d0,5891.d0,6044.d0,6143.d0,6242.d0,6269.d0,6318.d0,6431.d0,        
     3  6557.d0,6660.d0,6728.d0,6935.d0,7430.d0,                                      
     &     0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0, 306.d0,        
     &   314.d0, 323.d0, 332.d0, 341.d0, 347.d0, 353.d0, 364.d0, 376.d0,        
     &   382.d0, 390.d0, 399.d0, 412.d0, 428.d0, 438.d0, 457.d0, 457.d0,        
     &   464.d0, 475.d0, 487.d0, 496.d0, 503.d0, 506.d0, 510.d0, 519.d0,        
     &   529.d0, 538.d0,1502.d0,560.d0,600.d0,                                       
     1   851.d0, 874.d0, 910.d0, 953.d0,1192.d0,1324.d0,1434.d0,2038.d0,        
     1  2094.d0,2152.d0,2210.d0,2271.d0,2312.d0,2353.d0,2428.d0,2506.d0,        
     1  2547.d0,2604.d0,2662.d0,2747.d0,2853.d0,2917.d0,3043.d0,3050.d0,        
     1  3094.d0,3169.d0,3250.d0,3305.d0,3359.d0,3373.d0,3400.d0,3461.d0,        
     1  3526.d0,3584.d0,3618.d0,3733.d0,3995.d0,                                      
     2   851.d0, 874.d0, 910.d0, 953.d0,1235.d0,1384.d0,1511.d0,2528.d0,        
     2  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,        
     2  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5028.d0,5036.d0,        
     2  5112.d0,5236.d0,5372.d0,5460.d0,5548.d0,5572.d0,5616.d0,5716.d0,        
     2  5828.d0,5920.d0,5980.d0,6164.d0,6604.d0,                                        
     3   851.d0, 874.d0, 910.d0, 953.d0,1235.d0,1384.d0,1511.d0,2528.d0,        
     3  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,        
     3  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5657.d0,5666.d0,        
     3  5751.d0,5891.d0,6044.d0,6143.d0,6242.d0,6269.d0,6318.d0,6431.d0,        
     3  6557.d0,6660.d0,6728.d0,6935.d0,7430.d0/                                      
      data ymax/  7*0.d0, 5000.d0, 5150.d0, 5300.d0, 5450.d0, 5600.d0,          
     &  5700.d0, 5800.d0, 5950.d0, 6050.d0, 6240.d0, 6390.d0, 6550.d0,          
     &  6740.d0, 7000.d0, 7160.d0, 7470.d0, 7480.d0, 7590.d0, 7750.d0,          
     &  7970.d0,  8110.d0, 8250.d0,8270.d0,8340.d0,8490.d0,8650.d0,             
     &  8790.d0,11610.d0,9160.d0,9800.d0,                                             
     1   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,         
     1  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,         
     1  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,         
     1  15740.d0,16420.d0,16460.d0,16690.d0,17100.d0,                           
     1  17530.d0,17830.d0,18150.d0,18190.d0,18340.d0,18660.d0,19030.d0,         
     1  19330.d0,19520.d0,20130.d0,21560.d0,                                         
     2   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,         
     2  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,         
     2  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,         
     2  15740.d0,16420.d0,16460.d0,16690.d0,17100.d0,                           
     2  17530.d0,17830.d0,18150.d0,18190.d0,18340.d0,18660.d0,19030.d0,         
     2  19330.d0,19520.d0,20130.d0,21560.d0,                                           
     3   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,         
     3  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,         
     3  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,         
     3  15740.d0,16420.d0,16460.d0,16690.d0,17100.d0,                           
     3  17530.d0,17830.d0,18150.d0,18190.d0,18340.d0,18660.d0,19030.d0,         
     3  19330.d0,19520.d0,20130.d0,21560.d0,                                           
     &  7*0.d0, 5000.d0, 5150.d0, 5300.d0, 5450.d0, 5600.d0, 5700.d0,           
     & 5800.d0, 5950.d0, 7050.d0, 7240.d0, 7390.d0, 8550.d0, 8750.d0,           
     & 9000.d0,10160.d0,12470.d0,12490.d0,12590.d0,13000.d0,13310.d0,           
     &13540.d0,13750.d0,13820.d0,13930.d0,14170.d0,14450.d0,14680.d0,           
     &17550.d0,15290.d0,16370.d0,                                                     
     1 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,           
     111000.d0,11300.d0,11650.d0,11950.d0,12300.d0,12500.d0,12700.d0,           
     113090.d0,14520.d0,14730.d0,15040.d0,16400.d0,16850.d0,17390.d0,           
     118740.d0,21420.d0,21460.d0,21690.d0,22300.d0,22870.d0,23260.d0,           
     123650.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,           
     126260.d0,28120.d0,                                                              
     2 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,           
     211000.d0,11300.d0,11650.d0,11950.d0,12300.d0,12500.d0,12700.d0,           
     213090.d0,14520.d0,14730.d0,15040.d0,16370.d0,16810.d0,17390.d0,           
     218740.d0,21420.d0,21460.d0,21690.d0,22300.d0,22870.d0,23260.d0,           
     223650.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,           
     226260.d0,28120.d0,                                                              
     3 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,           
     311000.d0,11300.d0,11650.d0,11950.d0,12300.d0,12500.d0,12700.d0,           
     313090.d0,14520.d0,14730.d0,15040.d0,16370.d0,16810.d0,17390.d0,           
     318740.d0,21420.d0,21460.d0,21790.d0,22300.d0,22870.d0,23260.d0,           
     323650.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,           
     326260.d0,28120.d0/                                                              
c           1      2      3      4      5      6      7      8                  
      data rtbase/                                                              
c          1     2     3     4     5     6     7     8     9    10              
     &.00d0,.00d0,.00d0,.00d0,.00d0,.00d0,.00d0,.0765d0,.0765d0,.0765d0,        
     &.0765d0,.0765d0,.0765d0,.0765d0,20*.0765d0,.153d0,2*.0765d0,              
     1.14d0,.14d0,.14d0,.14d0,.167d0,.176d0,.185d0,.26d0,.34d0,.34d0,           
     1.34d0,.34d0,.34d0,.34d0,23*.34d0,                                         
     2.14d0,.14d0,.14d0,.14d0,.1703d0,.184d0,.195d0,.3d0,.36d0,.4d0,            
     2.4d0,.4d0,.4d0,.4d0,23*.4d0,                                              
     3.14d0,.14d0,.14d0,.14d0,.1703d0,.184d0,.195d0,.3d0,.36d0,.4d0,            
     3.4d0,.4d0,.4d0,.4d0,8*.4d0,15*.45d0 /                                     
      data rtless/                                                              
c          1     2     3     4     5     6     7     8     9    10              
     & .0d0,.0d0,.0d0,.0d0,.0d0,.0d0,.0d0,.0765d0,.0765d0,.0765d0,              
     & .0765d0,.0765d0,.0765d0,.0765d0,20*.0765d0,.153d0,02*.0765d0,            
     1 .1d0,.1d0,.1d0,.1d0,.1193d0,.1257d0,.1321d0,.1598d0,.1598d0,             
     1 .1598d0,.1598d0,.1598d0,.1598d0,.1598d0,23*.1598d0,                      
     2 .1d0,.1d0,.1d0,.1d0,.1236d0,.1314d0,.1393d0,.1768d0,.2022d0,             
     2 .2106d0,.2106d0,.2106d0,.2106d0,.2106d0,23*.2106d0,                      
     3 .1d0,.1d0,.1d0,.1d0,.1236d0,.1314d0,.1393d0,.1768d0,.2022d0,             
     3 .2106d0,.2106d0,.2106d0,.2106d0,.2106d0,23*.2106d0/                      
      data chmax /400.d0,2*500.d0,2*600.d0,15*1000.d0,6*2000.d0/                
      data ealim/10000.d0,10350.d0,10500.d0,10750.d0,11000.d0,11300.d0,         
     & 11750.d0,8500.d0,9*3000.d0,6*2500.d0/                                    
      data cphas /                                                              
     &75000.d0,110000.d0,55000.d0,75000.d0,110000.d0,55000.d0,75000.d0/         
      end                                                                       
                                                                                
      function saletx(data,lawyr)                                               
c from http://www.nber.org/~taxsim/salestax                                     
c for years past LASTYR, use LASTYR and deflate data                            
      implicit double precision(a-h,o-z)                                        
       parameter (LASTYR=2015)                                                  
      common/newshr/comnew(255)                                                 
      common/xndxac/xndxa(1981:2023)                                            
      dimension data(255)                                                       
      dimension x(1:3,1:51,2004:LASTYR)                                         
      data x/                                                                   
     &  1.912,.3941,.2443,  0.000,.0000,.0000,  1.698,.4311,.1692,              
     &  2.394,.3854,.2375,  1.843,.4253,.1918,  0.847,.4440,.1828,              
     &  1.668,.4363,.1914,  0.000,.0000,.0000,  1.520,.4482,.1931,              
     &  1.942,.4236,.1862,  1.098,.4635,.2000,  1.901,.4079,.2418,              
     &  2.122,.4079,.2422,  2.564,.3791,.2583,  1.733,.4404,.1933,              
     &  1.403,.4531,.1886,  2.162,.3996,.2430,  1.569,.4464,.1952,              
     &  1.167,.4419,.1892,  1.079,.4724,.1828,  0.763,.4960,.2126,              
     &  1.166,.4688,.1729,  1.909,.4144,.1735,  1.704,.4444,.1766,              
     &  2.592,.3826,.2427,  2.044,.3922,.2453,  0.000,.0000,.0000,              
     &  1.477,.4499,.1842,  1.229,.4717,.2169,  0.000,.0000,.0000,              
     &  1.419,.4558,.2049,  2.156,.3949,.2328,  1.036,.4596,.2181,              
     &  1.463,.4338,.1706,  1.379,.4510,.1799,  1.698,.4407,.1721,              
     &  2.161,.3814,.2379,  0.000,.0000,.0000,  1.038,.4845,.2021,              
     &  1.212,.4726,.1735,  2.183,.3943,.2369,  1.369,.4418,.2713,              
     &  2.779,.3620,.2415,  1.748,.4386,.1834,  2.086,.3945,.2463,              
     &  0.787,.5013,.2050,  1.714,.4080,.2462,  1.970,.4191,.1698,              
     &  2.521,.3863,.2382,  1.276,.4625,.1806,  2.063,.3946,.2445,              
     &  0.929,.4717,.2670,  0.000,.0000,.0000, -0.457,.6164,.2063,              
     &  0.963,.5146,.2610, -0.395,.6166,.2154, -0.640,.5619,.1993,              
     & -0.505,.6187,.1759,  0.000,.0000,.0000, -0.696,.6228,.1946,              
     & -0.260,.6002,.2291, -0.252,.5621,.1844,  0.600,.5149,.2637,              
     &  1.247,.4712,.2691, -0.189,.5963,.2226,  0.334,.5440,.2118,              
     & -0.324,.5981,.2075,  0.919,.5033,.2789,  0.231,.5519,.2032,              
     & -0.570,.6000,.1944, -0.795,.6151,.2213, -0.447,.5993,.2145,              
     & -0.495,.5946,.1822, -0.196,.5953,.2153, -0.403,.6106,.1952,              
     &  1.122,.5142,.2607,  0.024,.5441,.2170,  0.000,.0000,.0000,              
     & -0.244,.5992,.1993, -0.107,.5945,.2082,  0.000,.0000,.0000,              
     & -0.490,.6164,.1838, -0.285,.5982,.2045, -0.603,.6033,.2097,              
     & -0.381,.5879,.2284, -0.355,.5923,.2238, -0.063,.5852,.2085,              
     &  0.470,.5278,.2553,  0.000,.0000,.0000, -0.379,.6032,.1980,              
     & -0.263,.6053,.1921,  0.815,.5052,.2817,  0.549,.5159,.2663,              
     &  0.912,.5288,.2566, -0.158,.6017,.2103,  0.775,.5083,.2696,              
     & -1.467,.6759,.1696,  0.071,.5493,.2109,  0.015,.5893,.2130,              
     &  0.966,.5147,.2571, -0.348,.6006,.1972,  0.572,.5112,.2693,              
     &  0.793,.4898,.2324,  0.000,.0000,.0000, -0.543,.6345,.1111,              
     &  0.731,.5456,.1861, -0.220,.6224,.1087, -0.738,.5783,.1347,              
     & -0.584,.6375,.0790,  0.000,.0000,.0000, -0.871,.6481,.0852,              
     & -0.456,.6300,.1274, -0.307,.5736,.1299,  0.405,.5441,.1804,              
     &  0.952,.5025,.2207,  0.042,.5909,.1379,  0.298,.5553,.1507,              
     & -0.450,.6219,.1035,  0.637,.5388,.2040,  0.148,.5666,.1467,              
     & -0.694,.6233,.0893, -0.890,.6362,.0950, -0.388,.6061,.1125,              
     & -0.530,.6074,.0921, -0.276,.6135,.1121, -0.429,.6291,.0826,              
     &  0.982,.5352,.1956, -0.111,.5659,.1580,  0.000,.0000,.0000,              
     & -0.372,.6231,.0906, -0.198,.6135,.1072,  0.000,.0000,.0000,              
     & -0.268,.6141,.0946, -0.433,.6255,.0935, -0.838,.6247,.1026,              
     & -0.357,.5972,.1275, -0.464,.6138,.1216, -0.320,.6171,.0978,              
     &  0.262,.5567,.1813,  0.000,.0000,.0000, -0.340,.6097,.1078,              
     & -0.170,.6067,.1044,  0.518,.5409,.1941,  0.341,.5450,.1900,              
     &  0.811,.5487,.1817, -0.279,.6248,.1088,  0.511,.5418,.1984,              
     & -1.319,.6764,.0411,  0.339,.5378,.1816, -0.161,.6180,.1045,              
     &  0.739,.5453,.1825, -0.502,.6266,.0949, -0.164,.5804,.1510,              
     &  0.969,.4679,.3092,  0.000,.0000,.0000,  0.126,.5648,.2314,              
     &  1.176,.4953,.2678,  0.249,.5704,.2308, -0.605,.5587,.2386,              
     &  0.239,.5547,.1953,  0.000,.0000,.0000, -0.021,.5631,.2097,              
     &  0.293,.5513,.2567, -0.158,.5546,.2228,  1.006,.4822,.2827,              
     &  1.295,.4774,.3015,  0.477,.5446,.2404,  0.510,.5347,.2342,              
     &  0.394,.5370,.2277,  1.234,.4805,.2872,  0.376,.5420,.2305,              
     & -0.009,.5514,.2139, -0.299,.5713,.2294,  0.063,.5598,.2255,              
     & -0.126,.5640,.2092,  0.181,.5670,.2160,  0.041,.5760,.1996,              
     &  1.531,.4807,.2809,  0.218,.5260,.2708,  0.000,.0000,.0000,              
     &  0.364,.5511,.2045,  0.331,.5583,.2134,  0.000,.0000,.0000,              
     &  0.479,.5486,.1979,  0.372,.5467,.2104, -0.093,.5500,.1977,              
     &  0.162,.5401,.2354,  0.072,.5569,.2414,  0.280,.5556,.2047,              
     &  0.703,.5092,.2810,  0.000,.0000,.0000,  0.029,.5714,.1965,              
     &  0.316,.5620,.1795,  0.608,.5302,.2516,  0.959,.4823,.2830,              
     &  1.371,.4895,.2794,  0.527,.5433,.2336,  0.640,.5190,.2471,              
     & -0.323,.5844,.1463,  0.442,.5248,.2623,  0.523,.5508,.2144,              
     &  1.073,.5049,.2538,  0.287,.5481,.2056, -0.021,.5499,.2247,              
     &  0.970,.4714,.2756,  0.000,.0000,.0000, -0.010,.5798,.1826,              
     &  0.779,.5309,.2131,  0.089,.5889,.1813, -0.639,.5654,.1930,              
     &  0.032,.5772,.1448,  0.000,.0000,.0000, -0.305,.5887,.1646,              
     &  0.022,.5793,.2038, -0.128,.5530,.1886,  0.934,.4941,.2344,              
     &  1.310,.4790,.2694,  0.338,.5591,.1968,  0.618,.5362,.2000,              
     &  0.164,.5697,.1906,  1.148,.4888,.2655,  0.399,.5404,.2005,              
     & -0.205,.5729,.1692, -0.477,.5900,.1718,  0.121,.5726,.1678,              
     & -0.257,.5762,.1482,  0.127,.5721,.1765, -0.145,.5965,.1474,              
     &  1.448,.4906,.2493, -0.054,.5634,.1972,  0.000,.0000,.0000,              
     &  0.188,.5678,.1708,  0.231,.5696,.1736,  0.000,.0000,.0000,              
     &  0.104,.5843,.1481,  0.264,.5583,.1655, -0.403,.5809,.1502,              
     &  0.454,.5250,.2202, -0.051,.5704,.1913,  0.107,.5720,.1680,              
     &  0.714,.5114,.2476,  0.000,.0000,.0000,  0.012,.5722,.1629,              
     &  0.526,.5343,.1650,  0.144,.5739,.1718,  0.823,.4985,.2475,              
     &  1.125,.5156,.2322,  0.254,.5709,.1914,  0.598,.5235,.2214,              
     & -0.243,.5646,.1394,  0.281,.5201,.2269,  0.270,.5728,.1760,              
     &  0.826,.5264,.2153,  0.089,.5681,.1720, -0.299,.5788,.1741,              
     &  0.568,.5108,.2045,  0.000,.0000,.0000, -0.278,.6095,.0996,              
     &  0.434,.5662,.1407, -0.162,.6257,.0943, -0.936,.5996,.0975,              
     & -0.207,.6043,.0806,  0.000,.0000,.0000, -0.757,.6386,.0673,              
     & -0.343,.6217,.1086, -0.562,.5963,.1000,  0.724,.5176,.1736,              
     &  0.795,.5287,.2045,  0.012,.5843,.1283,  0.402,.5645,.1195,              
     &  0.074,.5924,.1155,  0.825,.5231,.2047, -0.243,.6061,.1184,              
     & -0.662,.6187,.0994, -0.988,.6430,.0752, -0.221,.5996,.1120,              
     & -0.579,.6093,.0775, -0.207,.5988,.1093, -0.322,.6201,.0836,              
     &  1.094,.5288,.1827, -0.424,.5929,.1433,  0.000,.0000,.0000,              
     & -0.057,.5963,.1030, -0.088,.5970,.1087,  0.000,.0000,.0000,              
     & -0.307,.6263,.0762, -0.126,.5972,.1062, -0.799,.6228,.0717,              
     & -0.023,.5782,.1141, -0.520,.6067,.1504, -0.181,.6034,.0931,              
     &  0.230,.5580,.1869,  0.000,.0000,.0000, -0.339,.6089,.0808,              
     &  0.207,.5678,.0940,  0.032,.5905,.0944,  0.552,.5281,.1836,              
     &  0.809,.5421,.1801,  0.096,.5915,.1228,  0.162,.5682,.1583,              
     & -0.953,.6350,.0557, -0.190,.5665,.1522, -0.141,.6152,.1085,              
     &  0.325,.5748,.1507, -0.165,.5967,.1061, -0.726,.6224,.1007,              
     &  1.831,.3944,.2779,  0.000,.0000,.0000,  0.804,.5145,.2235,              
     &  1.273,.4827,.2433,  1.089,.5111,.2085,  0.587,.4580,.2023,              
     &  0.774,.5094,.1974,  0.000,.0000,.0000,  0.313,.5340,.2138,              
     &  0.908,.5071,.2191,  0.903,.4592,.1981,  1.501,.4426,.2700,              
     &  0.962,.5044,.2395,  2.163,.4064,.2809,  1.580,.4492,.2147,              
     &  1.470,.4479,.2129,  1.738,.4444,.2972,  1.319,.4605,.2094,              
     &  0.503,.5078,.2135,  0.248,.5253,.2089,  1.255,.4624,.2006,              
     &  1.210,.4597,.1618,  1.264,.4621,.1981,  0.806,.5153,.2084,              
     &  1.954,.4461,.2819,  1.016,.4584,.2421,  0.000,.0000,.0000,              
     &  0.843,.5073,.2254,  1.496,.4527,.1944,  0.000,.0000,.0000,              
     &  0.935,.5090,.1983,  0.714,.5044,.2302,  0.421,.5071,.2071,              
     &  1.289,.4731,.2534,  1.057,.4613,.2266,  0.872,.5021,.2097,              
     &  1.317,.4570,.2817,  0.000,.0000,.0000,  0.788,.5024,.1965,              
     &  1.515,.4446,.1861,  0.960,.4996,.2164,  1.339,.4511,.2907,              
     &  2.171,.4151,.2651,  0.998,.5025,.2376,  1.201,.4694,.2633,              
     &  1.096,.4462,.1428,  1.187,.4385,.2388,  0.929,.5118,.2360,              
     &  1.306,.4806,.2622,  0.829,.5003,.2274,  0.459,.5093,.2190,              
     &  1.572,.4186,.2361,  0.000,.0000,.0000,  0.606,.5387,.1454,              
     &  1.000,.5077,.1668,  0.653,.5450,.1288,  0.316,.4831,.1429,              
     &  0.556,.5395,.1206,  0.000,.0000,.0000,  0.261,.5423,.1028,              
     &  0.592,.5371,.1321,  0.559,.4910,.1474,  1.175,.4739,.2031,              
     &  1.870,.4304,.2327,  1.319,.4621,.1639,  1.349,.4729,.1524,              
     &  0.565,.5424,.1543,  1.783,.4489,.2379,  0.867,.5032,.1434,              
     &  0.163,.5397,.1264,  0.192,.5309,.1105,  0.602,.5265,.1501,              
     &  0.843,.4881,.1070,  0.888,.4959,.1398,  0.369,.5571,.1195,              
     &  1.810,.4611,.2176,  0.697,.4898,.1791,  0.000,.0000,.0000,              
     &  0.569,.5332,.1448,  1.058,.4924,.1364,  0.000,.0000,.0000,              
     &  0.547,.5461,.1037,  0.393,.5508,.1006,  0.072,.5401,.1097,              
     &  1.105,.4818,.1904,  0.849,.4804,.1673,  0.562,.5317,.1282,              
     &  1.189,.4695,.2232,  0.000,.0000,.0000,  0.502,.5283,.1082,              
     &  1.204,.4738,.1200,  0.644,.5296,.1366,  1.154,.4695,.2243,              
     &  1.593,.4752,.1993,  0.708,.5310,.1540,  0.998,.4898,.1900,              
     &  0.629,.4891,.0679,  0.918,.4618,.1819,  0.547,.5480,.1402,              
     &  1.104,.5015,.1967,  0.536,.5288,.1417,  0.127,.5418,.1270,              
     &  1.629,.4168,.2130,  0.000,.0000,.0000,  0.908,.5175,.1088,              
     &  1.239,.4907,.1341,  1.005,.5134,.0979,  0.322,.4842,.1315,              
     &  1.128,.5009,.1098,  0.000,.0000,.0000,  0.525,.5206,.1007,              
     &  0.969,.5081,.1055,  0.586,.4907,.1286,  1.590,.4404,.1904,              
     &  1.910,.4291,.2153,  1.179,.4776,.1376,  1.382,.4720,.1405,              
     &  1.053,.5042,.1206,  1.960,.4380,.2096,  1.041,.4891,.1301,              
     &  0.539,.5104,.1013,  0.414,.5154,.1011,  0.889,.5040,.1195,              
     &  1.004,.4740,.1183,  1.039,.4846,.1208,  1.010,.5043,.0972,              
     &  2.095,.4409,.1884,  0.766,.4854,.1590,  0.000,.0000,.0000,              
     &  0.958,.5040,.1113,  1.293,.4738,.1174,  0.000,.0000,.0000,              
     &  1.099,.5000,.0924,  1.153,.4857,.1069,  0.575,.4964,.0979,              
     &  1.224,.4684,.1612,  0.787,.4872,.1497,  0.963,.5009,.1025,              
     &  1.428,.4544,.1914,  0.000,.0000,.0000,  1.047,.4801,.1085,              
     &  1.380,.4592,.1246,  1.091,.4954,.1023,  1.441,.4490,.1953,              
     &  1.831,.4582,.1728,  1.105,.5004,.1235,  1.291,.4687,.1604,              
     &  1.027,.4507,.1033,  0.858,.4688,.1704,  1.044,.5082,.1134,              
     &  1.239,.4906,.1416,  0.914,.4997,.1160,  0.570,.5069,.1006,              
     &  1.233,.4510,.2339,  0.000,.0000,.0000, -0.351,.6169,.1507,              
     &  0.379,.5680,.1592,  0.067,.5958,.1345, -0.085,.5182,.1586,              
     &  0.190,.5805,.1397,  0.000,.0000,.0000, -0.618,.6186,.1187,              
     &  0.007,.5899,.1387,  0.035,.5382,.1536,  0.171,.5630,.2236,              
     &  1.558,.4602,.2324,  0.862,.5037,.1647,  0.934,.5108,.1597,              
     &  0.010,.5922,.1600,  1.214,.5025,.2270,  0.539,.5312,.1586,              
     & -0.404,.5915,.1283, -0.636,.6063,.1241, -0.105,.5865,.1543,              
     &  0.420,.5273,.1247,  0.539,.5273,.1478, -0.166,.6062,.1179,              
     &  1.311,.5088,.2072,  0.227,.5311,.1901,  0.000,.0000,.0000,              
     & -0.108,.5948,.1499,  0.845,.5113,.1445,  0.000,.0000,.0000,              
     & -0.010,.5955,.1096, -0.743,.6476,.1632, -0.530,.5928,.1094,              
     &  0.431,.5360,.1867,  0.408,.5212,.1675,  0.029,.5813,.1287,              
     &  0.710,.5161,.2058,  0.000,.0000,.0000, -0.119,.5807,.1237,              
     &  0.808,.5112,.1266,  0.033,.5849,.1433,  0.679,.5160,.2122,              
     &  0.981,.5312,.1907,  0.127,.5834,.1602,  0.466,.5395,.1842,              
     &  0.361,.5110,.0945,  0.599,.4952,.1825,  0.106,.5885,.1462,              
     &  0.065,.5881,.1649,  0.014,.5761,.1451, -0.361,.5868,.1299,              
     &  1.228,.4514,.2332,  0.000,.0000,.0000, -0.357,.6174,.1505,              
     &  0.368,.5690,.1592,  0.056,.5968,.1347, -0.082,.5180,.1578,              
     &  0.178,.5815,.1396,  0.000,.0000,.0000, -0.626,.6194,.1180,              
     & -0.004,.5908,.1392,  0.026,.5391,.1523,  0.161,.5639,.2237,              
     &  1.555,.4607,.2314,  0.857,.5042,.1647,  0.928,.5114,.1589,              
     & -0.001,.5932,.1601,  1.206,.5032,.2270,  0.534,.5318,.1577,              
     & -0.410,.5921,.1277, -0.639,.6066,.1246, -0.109,.5870,.1539,              
     &  0.415,.5278,.1243,  0.534,.5278,.1469, -0.171,.6067,.1174,              
     &  1.303,.5097,.2070,  0.220,.5318,.1892,  0.000,.0000,.0000,              
     & -0.118,.5956,.1502,  0.839,.5119,.1439,  0.000,.0000,.0000,              
     & -0.023,.5967,.1094, -0.757,.6489,.1633, -0.542,.5938,.1097,              
     &  0.423,.5367,.1866,  0.402,.5217,.1668,  0.020,.5822,.1289,              
     &  0.706,.5165,.2055,  0.000,.0000,.0000, -0.130,.5818,.1233,              
     &  0.805,.5115,.1262,  0.021,.5860,.1433,  0.666,.5172,.2122,              
     &  0.973,.5320,.1904,  0.116,.5844,.1605,  0.460,.5401,.1839,              
     &  0.355,.5116,.0940,  0.592,.4960,.1813,  0.096,.5895,.1459,              
     &  0.057,.5888,.1649,  0.003,.5771,.1451, -0.368,.5874,.1301,              
     &  1.228,.4514,.2332,  0.000,.0000,.0000, -0.357,.6174,.1505,              
     &  0.368,.5690,.1592,  0.056,.5968,.1347, -0.082,.5180,.1578,              
     &  0.178,.5815,.1396,  0.000,.0000,.0000, -0.626,.6194,.1180,              
     & -0.004,.5908,.1392,  0.026,.5391,.1523,  0.161,.5639,.2237,              
     &  1.555,.4607,.2314,  0.857,.5042,.1647,  0.928,.5114,.1589,              
     & -0.001,.5932,.1601,  1.206,.5032,.2270,  0.534,.5318,.1577,              
     & -0.410,.5921,.1277, -0.639,.6066,.1246, -0.109,.5870,.1539,              
     &  0.415,.5278,.1243,  0.534,.5278,.1469, -0.171,.6067,.1174,              
     &  1.303,.5097,.2070,  0.220,.5318,.1892,  0.000,.0000,.0000,              
     & -0.118,.5956,.1502,  0.839,.5119,.1439,  0.000,.0000,.0000,              
     & -0.023,.5967,.1094, -0.757,.6489,.1633, -0.542,.5938,.1097,              
     &  0.423,.5367,.1866,  0.402,.5217,.1668,  0.020,.5822,.1289,              
     &  0.706,.5165,.2055,  0.000,.0000,.0000, -0.130,.5818,.1233,              
     &  0.805,.5115,.1262,  0.021,.5860,.1433,  0.666,.5172,.2122,              
     &  0.973,.5320,.1904,  0.116,.5844,.1605,  0.460,.5401,.1839,              
     &  0.355,.5116,.0940,  0.592,.4960,.1813,  0.096,.5895,.1459,              
     &  0.057,.5888,.1649,  0.003,.5771,.1451, -0.368,.5874,.1301               
     & /                                                                        
      saletx = 0.                                                               
      is = int(data(6))                                                              
      iy = lawyr                                                                
      if(is.gt.51) return                                                       
      if(is.eq.0..or.iy.lt.2004) return                                         
      if(iy.gt.LASTYR) then                                                     
         iy = LASTYR                                                            
      else                                                                      
         iy = lawyr                                                             
      endif                                                                     
      hy = comnew(2)+data(91)-comnew(79)+data(41)                               
      dhy = (xndxa(iy)/xndxa(lawyr))*hy                                         
      if(hy.gt.0.and.data(7)+data(8).gt.0.) then                                
        saletx = exp(x(1,is,iy)+x(2,is,iy)*log(dhy)+                            
     &                x(3,is,iy)*log(data(8)+data(7)))                          
        saletx = saletx*xndxa(lawyr)/xndxa(iy)                                  
       else                                                                     
        saletx = 0.                                                             
       endif                                                                    
      return                                                                    
      end                                                                       
