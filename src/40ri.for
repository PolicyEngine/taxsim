                                                   
      subroutine ritax77(d,c,statax,law) 
c check all last entries and return las to 1
c so far only eitcr has been updated per str. drf 28sep2024                                 
      implicit double precision(a-h,o-z)
      parameter(last=2025,las=2)
      logical in,okage
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),rate(1977:2000),aif(2002:last)            
      dimension r93mid(4),r93exc(4),r93top(4),r93pay(2,4)
      dimension phout(2,2011:2021)
      dimension tabs77(2,6),tabm77(2,5),tabs84(2,6),tabm84(2,5)                 
      dimension tabs88(2,5),tabm88(2,5),tabs99(2,5),tabm99(2,5)                 
      dimension tabs21(2,5),tabm21(2,5),tabs22(2,5),tabm22(2,5)
      dimension tabs98(2,5),tabm98(2,5),tabs97(2,5),tabm97(2,5)                 
      dimension tab01s(2,5),tab01h(2,5),tab01m(2,5)                             
      dimension tab02s(2,5),tab02h(2,5),tab02m(2,5)                             
      dimension tab(2,3),b1(2011:2021),b2(2011:2021)
      dimension stnds(2003:last),stndm(2003:last),stndh(2003:last)              
      dimension stndsep(2003:2010)
      dimension stndd(2003:2010),olds(2003:2010),oldm(2003:2010),               
     & ptr(1977:last),retlim(2017:last)                                                           
      dimension eicpr(2003:last),phase(3,2003:2010),excl(3,2003:2010)           
      dimension brack(3,2003:2009),flrate(2006:2010),xmp(2011:last),            
     & tssi(3,2016:2021),pen4ann(2,2017:last),chr(2001:last)
      double precision ltg                                                      
      integer sep                                                               
c Social Security worksheet line 6: single/head, joint/widow,
c married separately. See doc/ri-social-security.md.
      data tssi/
     6  80000,100000,80000,
     7  81575,101950,81575,
     8  83550,104450,83550,
     9  85150,106400,85150,
     &  86350,107950,86375,
     1  88950,111200,88975/
      data pen4ann/
     7                     80000d0,100000d0,  81900d0,102400d0,
     9  83450d0,104350d0,  84700d0,105850d0,  87200d0,109050d0,
     2  95800d0,119750d0, 101000d0,126250d0, 104200d0,130250d0,
     5 107000d0,133750d0/

      data xmp/3500.0d0,3650.0d0,3750.0d0, 3800.0d0, 3850.0d0,                  
     & 2*3900.0d0,4000.0d0,4100.0d0,4150.0d0,4250.0d0,4350.d0,                          
     3 4700d0,4950d0,5100/
      data flrate/.08d0,.075d0,.07d0,.065d0,.06d0/                              
      data chr/.255d0,22*.25d0,las*.25d0/                                                 
      data phase/                                                               
     3     112500.0d0,150000.0d0,112500.0d0,                                    
     4     112500.0d0,150000.0d0,112500.0d0,                                    
     5     115050.0d0,153450.0d0,115050.0d0,                                    
     6     118650.0d0,158200.0d0,118650.0d0,                                    
     7     123250.0d0,164350.0d0,123250.0d0,                                    
     8     126100.0d0,168150.0d0,126100.0d0,                                    
     9     131450.0d0,175300.0d0,131450.0d0,                                    
     &     131700.0d0,175650.0d0,131700.0d0 /                                   
      data brack/                                                               
     3      28400.0d0, 47450.0d0, 38050.0d0,                                    
     4      29050.0d0, 48500.0d0, 38900.0d0,                                    
     5      29700.0d0, 49650.0d0, 39800.0d0,                                    
     6      30650.0d0, 51200.0d0, 41050.0d0,                                    
     7      31850.0d0, 53150.0d0, 42650.0d0,                                    
     8      32550.0d0, 54400.0d0, 43650.0d0,                                    
     9      33950.0d0, 56700.0d0, 45500.0d0/                                    
      data excl /                                                               
     3     35750.0d0,49000.0d0,35750.0d0,                                       
     4     35750.0d0,49000.0d0,35750.0d0,                                       
     5     36550.0d0,50100.0d0,36550.0d0,                                       
     6     37700.0d0,51650.0d0,37700.0d0,                                       
     7     39150.0d0,53700.0d0,39150.0d0,                                       
     8     40050.0d0,54900.0d0,40050.0d0,                                       
     9     41750.0d0,57250.0d0,41750.0d0,                                       
     &     41850.0d0,57350.0d0,41850.0d0/                                       
c "the rhode island percentage is" in instructions
      data eicpr/                                                               
     & 2*.05d0,    .1d0,   9*.15d0,.1d0,.125d0,6*.15d0,.15d0,
     5 las*.16/                   
c Exemption and standard deduction worksheets: the income where the
c phase-out starts, and the size of each 20 percent step. 2015 and
c 2019-21 also in the Division's inflation advisories.
      data phout/175000,5000, 181900,5200, 186550,5350, 189700,5400,
     5 192700,5500, 193600,5550, 195150,5550, 199000,5700,
     9 203850,5800, 207700,5950, 210750,6000/
      data stnds/                                                               
     &     4750.0d0,  4850.0d0,  5000.0d0,  5150.0d0,  5350.0d0,                
     &     5450.0d0,  5700.0d0,  5700.0d0,  7500.0d0,  7800.0d0,  
     &     8000.0d0,  8100.0d0,  8275.0d0,  8300.0d0,  8375.0d0,  
     &     8525.0d0,  8750.0d0,  8900.0d0,  9050.0d0,  9300.d0,
     &    10000d0,    10550d0,  10900/                                      
      data stndh/                                                               
     &     7000.0d0,  7150.0d0,  7300.0d0,  7550.0d0,  7850.0d0,                
     &     8000.0d0,  8350.0d0,  8400.0d0, 11250.0d0, 11700.0d0,                
     &    12000.0d0, 12200.0d0, 12400.0d0, 12450.0d0, 12550.0d0,                
     &    12800.0d0, 13100.0d0, 13350.0d0, 13550.0d0, 13950.d0,                           
     3    15050,     15850d0,   16350/
      data stndm/                                                               
     &     7950.0d0,  8150.0d0,  8300.0d0,  8600.0d0,  8900.0d0,                
     &     9100.0d0,  9500.0d0,  9550.0d0, 15000.0d0, 15600.0d0,                
     &    16000.0d0, 16250.0d0, 16550.0d0, 16600.0d0, 16750.0d0,                
     &    17050.0d0, 17500.0d0, 17800.0d0, 18100.0d0, 18600.d0,
     3    20050d0,   21150d0,   21800/                           
c RI-1040 separate amounts before the 2011 reform. In 2010 the
c separate amount stayed at $4,750 when the joint amount rose.
      data stndsep/3975,4075,4150,4300,4450,4550,4750,4750/
      data stndd/
     &      750.0d0, 2*800.0d0, 2*850.0d0, 900.0d0,2*950.0d0/                   
      data olds /                                                               
     &     1150.0d0,  1200.0d0,2*1250.0d0,1300.0d0, 1350.0d0,                   
     &   2*1400.0d0/                                                            
      data oldm /                                                               
     &    2*950.0d0,2*1000.0d0,2*1050.0d0,2*1100.0d0/
c search google for "rhode island recalculated inflation adjusted amount" 
c divide top threshold by 125000                            
      data aif/                                                                 
     2     1.0d0, 1.016d0, 1.0385d0, 1.063d0, 1.0966d0,                         
     7   1.138d0, 1.165d0, 1.2147d0, 1.216d0, 1.0000d0,                            
     2   1.039d0, 1.066d0, 1.0840d0, 1.101d0, 1.1016d0,                      
     7   1.115d0, 1.1408d0,1.1648d0, 1.186d0, 1.2044d0, 
     2   1.2404d0,1.3356d0,1.4084d0,1.4532/ 
c Property Tax Relief Claim Form RI1040H
      data ptr/                                                                 
     &    2*150.d0, 5*175.d0, 13*200.d0,  9*250.d0, 8*300.d0,                    
     &      305.d0,   320.d0,    335.d0,    350.d0,   365.d0,                    
     &      385.d0,   400.d0,    415.d0,    600.d0,   675.d0,
     5  las*700.d0/                                        
      data rate/                                                                
c 44-30-2: 17% for years ending by 12/31/1977, 19% from 1978;
c 27.5% from January 1, 1991; 1992 and 1993 below
     &     .17d0, 3*.19d0, .1924d0, .219d0, .2675d0, .255d0, .2315d0,           
     &     .2221d0, .2346d0,3*.2296d0,7*.2750d0, .270d0, .2650d0,               
     &      .260d0/                                                             
      data retlim/6*15000d0,20000d0,las*50000/                                             
c 44-30-2(a)(1)(v): 1993 Schedules X, Y-1, Y-2 and Z
      data r93mid/31172d0,35929d0,17964d0,33385d0/
      data r93exc/31172d0,35928d0,17964d0,33385d0/
      data r93top/79772d0,75528d0,37764d0,77485d0/
      data r93pay/9300d0,22689d0,10822d0,21732d0,5073d0,10528d0,
     &  10008d0,22158d0/
      data tabs77/                                                              
     &              1000.0d0, .03d0,  1500.0d0, .04d0,  2000.0d0, .05d0,        
     &              2500.0d0, .06d0,  8000.0d0, .07d0,  1.e20, .0d0/            
      data tabm77/                                                              
     &              1500.0d0, .03d0,  2000.0d0, .04d0,  2500.0d0, .05d0,        
     &              8000.0d0, .06d0,  1.e20, .0d0/                              
      data tabs84/                                                              
     &              1200.0d0, .03d0,  2000.0d0, .04d0,  2500.0d0, .05d0,        
     &              3000.0d0, .06d0, 11000.0d0, .07d0,  1.e20, .0d0/            
      data tabm84/                                                              
     &              2000.0d0, .03d0,  2500.0d0, .04d0,  3000.0d0, .05d0,        
     &             12500.0d0, .06d0,     1.e20, .0d0/                           
      data tabs88/                                                              
     &              4000.0d0, .03d0,  6000.0d0, .04d0,  8000.0d0, .05d0,        
     &             12500.0d0, .06d0,     1.e20, .0d0/                           
      data tabm88/                                                              
     &              4000.0d0, .03d0,  6000.0d0, .04d0, 11000.0d0, .05d0,        
     &             12500.0d0, .06d0,     1.e20, .0d0/                           
      data tabs97/                                                              
     &              4000.0d0, .03d0,  6000.0d0, .04d0,  8000.0d0, .05d0,        
     &             18000.0d0, .06d0,     1.e20, .0d0/                           
      data tabm97/                                                              
     &              4000.0d0, .03d0,  6000.0d0, .04d0, 11000.0d0, .05d0,        
     &             18000.0d0, .06d0,     1.e20, .0d0/                           
      data tabs98/                                                              
     &              6000.0d0, .03d0,  9000.0d0, .04d0, 12000.0d0, .05d0,        
     &             25000.0d0, .06d0,     1.e20, .0d0/                           
      data tabm98/                                                              
     &              6000.0d0, .03d0,  9000.0d0, .04d0, 15000.0d0, .05d0,        
     &             25000.0d0, .06d0,     1.e20, .0d0/                           
      data tabs99/  6000.d0,.03d0,9000.d0,.04d0,12000.d0,.05d0,                 
     &             30000.d0,.06d0,  1.e20,0.d0/                                 
      data tabm99/  6000.d0,.03d0,9000.d0,.04d0,15000.0d0,.05d0,                
     &             30000.d0,.06d0,  1.e20,0.d0/                                 
      data tabs21/  6000.d0,.03d0,9000.d0,.04d0,12000.d0,.05d0,                 
     &             30000.d0,.06d0,  1.e20,0.d0/                                 
      data tabm21/  6000.d0,.03d0,9000.d0,.04d0,15000.0d0,.05d0,                
     &             30000.d0,.06d0,  1.e20,0.d0/                                 
      data tabs22/  6000.d0,.03d0,9000.d0,.04d0,12000.d0,.05d0,                 
     &             35000.d0,.06d0,  1.e20,0.d0/                                 
      data tabm22/  6000.d0,.03d0,9000.d0,.04d0,15000.0d0,.05d0,                
     &             35000.d0,.06d0,  1.e20,0.d0/                                 
      
      data tab01s/                                                              
     &      27050.0d0,3.825d0,  65550.0d0,7.14d0  , 136750.0d0,7.905d0,         
     &     297350.0d0,9.180d0,      1.e20,10.098d0/                             
      data tab01h/                                                              
     &      36250.0d0,3.825d0,  93650.0d0,7.14d0  , 151650.0d0,7.905d0,         
     &     297350.0d0,9.18d0 ,      1.e20,10.098d0/                             
      data tab01m/                                                              
     &      45200.0d0,3.825d0, 109250.0d0,7.14d0  , 166500.0d0,7.905d0,         
     &     297350.0d0,9.18d0 ,      1.e20,10.098d0/                             
      data tab02s/                                                              
     &      27950.0d0,3.750d0,  67700.0d0,7.0d0  , 141250.0d0,7.75d0,           
     &     307050.0d0,9.0d0  ,      1.e20,9.9d0/                                
      data tab02h/                                                              
     &      37450.0d0,3.750d0,  96700.0d0,7.0d0  , 156600.0d0,7.75d0,           
     &     307050.0d0,9.0d0  ,      1.e20,9.90d0/                               
      data tab02m/ 46700.d0,3.75d0,112850.d0,7.d0,171950.d0,7.75d0,             
     &            307050.d0,9.0d0 ,    1.e20,9.9d0/                             
c RI Tax Rate Schedules for all filing statuses. The two
c thresholds are rounded independently each year.
      data b1/
     1  55000, 57150, 58600, 59600, 60550, 60850,
     7  61300, 62550, 64050, 65250, 66200/
      data b2/
     1 125000,129900,133250,135500,137650,138300,
     7 139400,142150,145600,148350,150550/
      mst=int(d(2))                                                          
      nfile=int(filing(mst,1.,2.,3.,2.))                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2
      agi=c(2)
      agitol=childtol(d,c,law,.false.,0d0)
      fagi=cleanfagi(d,c)
c Social Security worksheet lines 5-13. For one eligible spouse
c attribute the combined benefits to that spouse (full share).
      if(law.ge.2016.and.c(79).gt.0d0) then
c In 2021 the age is 66 and two months. A whole age of 66 passes,
c since ten of the twelve birth months qualify. Option 30 takes 66.
         ssage=66d0
         if(law.eq.2021.and.extnd(30).le.0) ssage=66d0+2d0/12d0
         okage=d(205).ge.ssage.or.d(205).eq.66d0
         if(mst.eq.2.and.(d(206).ge.ssage.or.d(206).eq.66d0))
     &      okage=.true.
         iss=int(filing(mst,1.,2.,1.,3.))
         if(okage) then
            if(fagi-tssi(iss,law).lt.-agitol) agi=agi-c(79)
         endif
      endif
c Schedule M pension modification. See doc/ri-pension-age.md.
      if(law.ge.2017) then
         penagilim=pen4ann(im1(d(7)),law)
         if(law.eq.2021.and.sep.eq.2) penagilim=87225d0
         if(fagi-penagilim.lt.-agitol) then
c In 2021 only option 30 assumes an early birthday for age 66.
            penage=66d0
            if(law.eq.2021.and.extnd(30).le.0) penage=66d0+2d0/12d0
c Split the combined pension equally among eligible filers.
c Each adds one $15,000 cap, including a spouse filing jointly.
            nqual=0
            if(d(205).ge.penage) nqual=1
            if(mst.eq.2.and.d(206).ge.penage) nqual=nqual+1
            if(nqual.gt.0) agi=agi-min(d(20)+d(72),nqual*retlim(law))
         endif
      endif
c 2009 unemployment compensation is taxed in full                               
      if(law.eq.2009) agi = agi - c(78) + d(82)                         
c 2020 CARES Act              
      if(law.eq.2020) then                                                      
         agi = agi + d(82) - c(78)                                      
c        if(int(c(26)).eq.1) agi = agi + min(300.d0,d(58))              
      endif             
      earncr = 0.                                                               
c Through 2009 the net long-term gain has lower rates. The state's
c Schedule D takes the smaller of federal Schedule D lines 15 and 16,
c so it leaves out short-term gains and qualified dividends.
c 44-30-2.6(c)(2)(B) cites 26 USC 1(h), which since 2003 counts
c qualified dividends, so the statute can be read either way for
c 2007-09. This follows the state's forms, the same in each year. Under
c option 79 only the part of the gain in federal AGI counts: c(6)
c less a net short-term gain.
      ltg=max(0d0,min(d(18)+d(70)+min(0d0,d(68)),
     &     c(6)-max(0d0,d(68))))
      if(law.ge.2010) ltg=0d0
      if(law.le.2000) then                                                      
c Convert federal percentage points to a fraction first.
c This preserves the 7.215% rounding tie at 26% of 27.75%.
        rt=rate(law)*(c(72)/100d0)

c tax before credits less foreign tax credit, credit for child and dependent    
c care expenses, credit for elderly, earned income credit                       
        if(law.ge.1986) then                                                    
c RI allows EITC in 1986                                                        
              fedtax=max(0.0d0,c(52)-                                      
     &        d(34)-c(53)-c(54)-c(59))                        
c In 1986 the EIC can exhaust the state base. At a zero balance
c only a positive change in federal tax can raise state tax.
              if(law.eq.1986.and.fedtax.eq.0d0) then
                 rt=max(0d0,rt)
                 if(c(52)-d(34)-c(53)-c(54).lt.c(59)) rt=0d0
              endif
        else                                                                    
c The 1979-85 base omits EIC, so remove its wage slope as well.
              if(law.ge.1979) rt=rate(law)*(c(72)-c(118))/100d0
              fedtax=max(0.0d0,c(52)-                                      
     &        d(34)-c(53)-c(54))                                   
        endif      
c Schedule R reduces this base before the federal general credit.
c Use its rate from law79 while there is still state tax to pay.
        if(law.le.1978.and.c(54).gt.0) then
           rt=0.
           if(fedtax.gt.0) rt=rate(law)*c(145)/100.d0
        endif
        statax=rate(law) * fedtax
c 44-30-2(a)(1)(iv): 1992 liability above $15,000 at 29.75%
        if(law.eq.1992) statax=.275d0*min(fedtax,15000d0)
     &    +.2975d0*max(0d0,fedtax-15000d0)
c 44-30-2(a)(1)(v): 1993 schedules by federal income tax liability
        if(law.eq.1993) then
          j93=1
          if(mst.eq.2.or.mst.eq.5) j93=2
          if(sep.eq.2) j93=3
          if(mst.eq.4.or.mst.eq.7) j93=4
          if(fedtax.gt.r93top(j93)) then
            statax=r93pay(2,j93)+.2505d0*(fedtax-r93top(j93))
          elseif(fedtax.gt.r93mid(j93)) then
            statax=r93pay(1,j93)+.2755d0*(fedtax-r93exc(j93))
          elseif(fedtax.gt.15000d0) then
            statax=4125d0+.32d0*(fedtax-15000d0)
          endif
        endif
      else if(law.ge.2001.and.law.le.2010) then                                 
        if(law.le.2002) then                                                    
          taxinc = c(29)                                                   
        else
          if(mst.eq.1) then                                                     
             stded = stnds(law) + (d(9)+d(10))*olds(law)                  
          elseif(mst.eq.4.or.mst.eq.7) then                                     
             stded = stndh(law) + (d(9)+d(10))*olds(law)                  
          elseif(sep.eq.2) then
             stded = stndsep(law) + (d(9)+d(10))*oldm(law)
          else                                                                  
             stded = stndm(law) + (d(9)+d(10))*oldm(law)                  
          endif                                                                 
          if(d(105).gt.0.0d0) then                                           
              stded=min(stded,max(stndd(law),c(37)+250.))                  
          endif                                                                 
          xitded = max(0.d0,c(30)-c(34))                              
          deduc = max(stded,xitded)                                             
          taxinc = max(0.0d0,agi-deduc-c(83))                              
        endif                                                                   
                                                                    
        if(mst.eq.1) then                                                       
          if(law.eq.2001) then                                                  
             call look(tab01s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)           
          else if (law.ge.2002.and.law.le.2010) then                            
             call look(tab02s,taxinc,5,n,statax,aif(law),0.0d0,rt,d)         
          endif                                                                 
        else if(mst.eq.4.or.mst.eq.7) then                                      
          if(law.eq.2001) then                                                  
             call look(tab01h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)           
          else if (law.ge.2002.and.law.le.2010) then                            
             call look(tab02h,taxinc,5,n,statax,aif(law),0.0d0,rt,d)         
          endif                                                                 
        else                                                                    
          taxy1= taxinc*sep                                                     
          if(law.eq.2001) then                                                  
                call look(tab01m,taxy1,5,n,tax1,1.0d00,0.0d0,rt,d)           
          else if (law.ge.2002.and.law.le.2010) then                            
                call look(tab02m,taxy1,5,n,tax1,aif(law),0.0d0,rt,d)         
          endif                                                                 
          statax = tax1/sep                                                     
        endif

c Schedule D Tax Worksheet                                                      
c 2001 and 2002 no code for tax computation                                     
c using maximum capital gains rates because of complexity                       
        tax25 = 0.d0                                                            
        tax50 = 0.d0                                                            
        if(ltg.gt.0.and.law.ge.2003.and.law.le.2009) then                       
           taxnon = max(0.0d0,taxinc - ltg)                                     
           if(mst.eq.1) then                                                    
             call look(tab02s,taxnon,5,n,stanon,aif(law),0.0d0,rt,d)         
           else if(mst.eq.4.or.mst.eq.7) then                                   
             call look(tab02h,taxnon,5,n,stanon,aif(law),0.0d0,rt,d)         
           else                                                                 
             taxn1 = taxnon*sep                                                 
             call look(tab02m,taxn1,5,n,staxn1,aif(law),0.0d0,rt,d)          
             stanon = staxn1/sep                                                
           endif                                                                
           br  = min(taxinc,brack(nfile,law)/sep)                               
           taxbr  = min(taxnon,br)                                              
           taxy25 = br - taxbr                                                  
           tax25 = .025*taxy25                                                  
           taxy50 = min(ltg,taxinc)-taxy25                                      
           tax50  = .05*taxy50                                                  
           taxscd = stanon + tax25 + tax50                                      
           statax = min(taxscd,statax)                                          
        endif                                                                   
      else if(law.ge.2011) then
c 2011 changes: fewer tax brackets,                                             
c a decrease in the top marginal income tax rate                                
c higher standard deduction mounts for most taxpayers                           
c the elimination of using federal itemized deductions                          
c the elimination of additional st ded schedules                                
        if(mst.eq.1) then                                                       
            stded = stnds(law)                                                  
        elseif(mst.eq.4.or.mst.eq.7) then                                       
            stded = stndh(law)                                                  
        else                                                                    
            stded = stndm(law)                                                  
        endif                                                                   
        exemp = c(68)*xmp(law)                                  
        ratio=risteps(d,agi-c(2)+fagi,phout(1,law),
     &   phout(2,law))
        ratio=max(.0d0,1-ratio*.2d0)
        stded = ratio*stded                                         
        exemp = ratio*exemp                
c RI-1040 worksheets for 2011-21 use the single amount for
c separate returns. Half the joint amount is $25 too high in 2014.
        if(sep.eq.2) then
           stded = ratio*stnds(law)
           deduc = stded
        else
           deduc = stded/sep
        endif
        taxinc = max(0.0d0,agi-deduc-exemp)
        tab(1,1)=b1(law)
        tab(2,1)=3.75d0
        tab(1,2)=b2(law)
        tab(2,2)=4.75d0
        tab(1,3)=1.d20
        tab(2,3)=5.99d0
        call look(tab,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)
      endif
c Rhode Island Alternative Minimum tax starts in 2001;                          
c 2011 -- the elimination of AMT                                                
      altax=0.                                                                  
      if((law.ge.2001.and.law.le.2002).and.c(70).gt.0.0d0)                 
     & altax=max(0.0d0,.25*c(70)-statax+.25*d(34))                      
c Form RI-6251 is for filers with a federal minimum tax: RI-1040
c instructions, line 9, 2003-10, and 44-30-2.6(c). Test it, and
c taxable income below, in whole cents: TAXSIM's $.001 dividend can
c leave a fraction of a cent where the return has zero. The dividend
c moves this tax by less than $.0001, so it stays in here.
      if(law.ge.2003.and.law.le.2010.and.c(70).ge..005d0) then
        exclnt = max(0.0d0, excl(nfile,law)/sep -                               
     &   .25*max(0.0d0,c(69) - phase(nfile,law)/sep))                      
c Number of lines based on Form RI-6251 for the year 2003                       
        alminy = max(0.0d0,c(69) - exclnt)                                 
c Part 1: 6.5 and 7 percent of the taxable excess.
        amtnon = ritent(alminy,dble(sep))
c Part 2, maximum capital gains rates. The gain here is the smaller
c of the taxable excess and the gain. The 2.5 percent rate covers no
c more than it does in the regular tax. A filer with no taxable
c income doesn't complete Schedule D, so the form gives that filer
c no Part 2. The default departs from the form on purpose, to stay
c smooth: it keeps the 5 percent rate there. For one filer in 2006 the
c form gives 4049.50 and the default 3449.50 (rows 28 and 33 of
c tests/cases/ri-short-term-gains.csv).
c Take the dividend out of taxable income before that test. The 1d-4
c keeps an exact half cent, which the dividend's state tax lowers.
        clean=taxinc-(c(2)-cleanfagi(d,c))+1d-4
        if(ltg.gt.0d0.and.
     &     (clean.ge..005d0.or.int(extnd(88)).ne.1)) then
           amtg=min(ltg,alminy)
           room=min(taxinc,brack(nfile,law)/sep)-max(0d0,taxinc-ltg)
           room=max(0d0,room)
           amtnon=min(amtnon,ritent(alminy-amtg,dble(sep))
     &           +.05d0*amtg-.025d0*min(amtg,room))
        endif
c 44-30-2.6(c)(2)(F)(1), (3): the excess of the tentative tax, less
c the minimum tax's foreign tax credit, over the regular tax before
c credits. The 2008-10 forms have no line for that credit, but the
c statute gives it. TAXSIM leaves it at zero.
        altax=max(0d0,amtnon-.25d0*d(164)-statax)
      endif
      statax=statax+altax         
c since 2006 RI Alternative Flat Tax                                            
c 2011 - the elimination of Alternative flat tax method                         
      if(law.ge.2006.and.law.le.2010) then                                      
        fltax = flrate(law)*max(0.0d0,c(2))                                
        statax = min(statax,fltax)                                              
      endif                                                                     
      taxbc=statax

c Credits                                                                       
      crinv=.5*d(33)                                                         
      ecred=twn(.5*d(38),0.0d0,1000.0d0)                                     
      pcred=0.                                                                  
      ptax=0.                                                                   
      frac=0.                                                                   

c RI non-refundable credit for child and dependent care expenses
      chcr = 0.d0
      if(law.ge.2001) then
         fcdcc = c(53)
         if(law.ne.2021)
     &        fcdcc = min(c(53),max(0.d0,c(52)-d(34)))
         chcr = chr(law)*fcdcc
         statax=max(0d0,statax-chcr)
      endif

c property tax relief credit  
      hy=max(0d0,d(159))
      if(d(9).gt.0.) then                                                    
c RI-1040H uses real estate tax on the homestead.
        ptax = d51+d(160)*.2
        if(c(68).gt.1) then           
           if(law.le.1983.and.hy.lt.8000.) then                                 
             frac = tablki(tabm77,5,hy,d)                                    
           else if(law.ge.1984.and.law.le.1987.and.hy.lt.12500.) then           
             frac = tablki(tabm84,5,hy,d)                                    
           else if(law.ge.1988.and.law.le.1996.and.hy.lt.12500.) then           
             frac = tablki(tabm88,5,hy,d)                                    
           else if(law.eq.1997.and.hy.lt.18000.) then                           
             frac = tablki(tabm97,5,hy,d)                                    
           else if(law.eq.1998.and.hy.le.25000.) then                           
             frac = tablki(tabm98,5,hy,d)                                    
           else if(in(law,1999,2020).and.hy.lt.30000.) then                           
             frac = tablki(tabm99,5,hy,d)
           else if(law.eq.2021) then 
             frac=tablki(tabm21,5,hy,d)
           else if(in(law,2022,last)) then 
             frac = tablki(tabm22,5,hy*(aif(2022)/aif(law)),d)
          endif                                                                 
        else          
           if(law.le.1983.and.hy.lt.8000) then                                  
             frac = tablki(tabs77,6,hy,d)                                    
           else if(law.ge.1984.and.law.le.1987.and.hy.lt.11000.) then           
             frac = tablki(tabs84,6,hy,d)                                    
           else if(law.ge.1988.and.law.le.1996.and.hy.lt.12500.) then           
             frac = tablki(tabs88,5,hy,d)                                    
           else if(law.eq.1997.and.hy.lt.18000.) then                           
             frac = tablki(tabs97,5,hy,d)                                    
           else if(law.eq.1998.and.hy.lt.25000.) then                           
             frac = tablki(tabs98,5,hy,d)                                    
           else if(in(law,1999,2020).and.hy.lt.30000.) then                           
             frac = tablki(tabs99,5,hy,d)
           else if(law.eq.2021.and.hy.lt.30000) then 
             frac = tablki(tabs21,5,hy,d)
           else if(in(law,2022,last)) then
             frac=tablki(tabs22,5,hy*(aif(2022)/aif(law)),d) 
          endif                                                                 
        endif
        if(frac.gt.0.0d0) then
           pcred=twn(ptax-frac*hy,0.0d0,ptr(law))
        endif
      endif         
      if(statax.ge.100)statax=twn(statax-crinv,100.0d0,statax)
      statax=max(0.0d0,statax-ecred)
c refunds allowed                                                               
c     changed 2/13/91; property tax accounting                                  
c RI Earned Income Credit  2001-2002 - nonrefundable                            
      if(law.eq.2001) earncr=.255*c(59)                                    
      if(law.eq.2002) earncr=.25*c(59)                                     
      if(law.le.2002) statax = max(0.0d0,statax-pcred-earncr)
c 2003-2014, non-ref + refundable part of earncr                                
      if(law.ge.2003) then                                                      
        if(law.le.2014) then                                                    
          earnon =  min(statax,.25*c(59))                                  
          earref =  eicpr(law)* (.25*c(59)-earnon)                         
          earncr = earnon + earref                                              
        else                                                                    
c 2015 refundable                                                               
          earncr = eicpr(law)*c(59)                                        
        endif                                                                   
        statax = statax - earncr - pcred
      endif                                                                     
      if(law.ge.1986.and.law.le.2000) then                                      
        fed = max(0.0d0,c(52)-d(34)-c(53)-c(54))              
        if(fed.gt.c(59)) then                                              
           earncr = rate(law)*c(59)                                        
        else                                                                    
           earncr = rate(law)*fed                                               
        endif                                                                   
      endif                                                                     
      credit = pcred + ecred + crinv + earncr + chcr  
c R.I. 44-30-103. Inclusive federal AGI limit, doubled only
c for joint returns. Count claimed dependents through age 18.
      rebate=0.d0
      if(law.ge.2021.and.d(105).eq.0.d0) then
         reblim=100000d0*d(7)
         if(fagi.le.reblim+64d0*spacing(reblim)) then
            rebate=250.d0*min(3,ndep18(d))
         endif
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      return                                                                    
      end                                                                       
       subroutine ritax(d,c,statax,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call ritax77(d,c,statax,law)
      else
         call ritax22(d,c,statax,law)
      endif
      return
      end

      subroutine ritax22(d,c,statax,law) 
c check all last entries and return las to 1
c so far only eitcr has been updated per str. drf 28sep2024                                 
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in,isold,oldt,olds
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/ri40/agi,divisor,quot,ratio,stded,exemp,deduc
     & ,taxinc,ssat,ssas,fra,pensubt,pensubs,subtr
      dimension d(255),c(255)
      dimension tab(2,3),b1(2022:last),b2(2022:last)
      dimension stnds(2022:last),stndm(2022:last),stndh(2022:last)              
      dimension stdpoa(2,2022:last)
      dimension ptr(2022:last),retlim(2022:last)                                                           
      dimension eicpr(2022:last)           
      dimension xmp(2022:last),            
     & tssi(3,2022:last),pen4ann(2,2022:last)
      double precision ltg                                                      
      integer sep                                                               

c Form TI-1040H Property Tax Relief Claim
      dimension tabs22(2,5),tabm22(2,5),tablim(2022:last)
      data tabs22/  6000.d0,.03d0,9000.d0,.04d0,12000.d0,.05d0,
     &             35000.d0,.06d0,  1.e20,0.d0/                             
      data tabm22/  6000.d0,.03d0,9000.d0,.04d0,15000.0d0,.05d0,            
     &             35000.d0,.06d0,  1.e20,0.d0/
      data tablim/35000,37870,39275,40730/

c Social Security worksheet line 6: single/head, joint/widow,
c married separately. See doc/ri-social-security.md.
      data tssi/
     2  95800,119750, 95800,
     3 101000,126250,101025,
     4 104200,130250,104225,
     5 107000,133750,107000/
      data pen4ann/
     2  95800d0,119750d0, 101000d0,126250d0, 104200d0,130250d0,
     5 107000d0,133750d0/

      data xmp/
     2 4350.d0, 4700d0,4950d0,5100/

      data eicpr/                                                               
     2  2*.15d0,.16d0,las*.16d0/                   
      data stnds/                                                               
     2 9300.d0, 10000d0,    10550d0,  10900/                                      
      data stndh/                                                               
     2 13950.d0,  15050,     15850d0,   16350/
      data stndm/                                                               
     2 18600.d0,   20050d0,   21150d0,   21800/

      data stdpoa/
     2 217050,6200,  233750,6700,  246450,7050, 254250,7250/                            

c RI Tax Rate Schedules for all filing statuses.
      data b1/ 68200, 73450, 77450, 79900/
      data b2/155050,166950,176050,181650/

      data ptr/                                                                 
     2    600,   650, 675, las*700/                                        

      data retlim/15000,20000,20000,las*50000/                                             

      mst=int(d(2))                                                          
      nfile=int(filing(mst,1.,2.,3.,2.))                                        
      sep = 1

      if(mst.eq.3.or.mst.eq.6) sep = 2
      agi=c(2)
      agitol=childtol(d,c,law,.false.,0d0)
      fagi=cleanfagi(d,c)
c Line 5 requires 66 years plus 4, 6, 8 or 10 months at year end.
c Lines 8-13: assign all benefits to the sole qualifying spouse.
c Option 30 allows for a birthday early in the year: 66 passes.
      ssage=66d0+2*(law-2020)/12d0
      if(extnd(30).gt.0) ssage=66d0
      iss=int(filing(mst,1.,2.,1.,3.))
      ssat=0d0
      ssas=0d0
      if(c(79).gt.0d0) then
         if(d(205).ge.ssage) ssat=c(79)
         if(mst.eq.2.and.d(206).ge.ssage) then
            ssat=ssat/2d0
            ssas=c(79)-ssat
         endif
      endif
      sssub=0d0
      if(fagi-tssi(iss,law).lt.-agitol) sssub=ssat+ssas

c The pension modification has its own age and income tests.
      fra=ssfra(d(205),law)
c addfactor to compensate for jan v dec assumed birthdate
      if(extnd(30).gt.0) then
         adf=.9999
      else
         adf=0
      endif
      oldt=d(205).gt.0.and.d(205)+adf.ge.fra
      olds=mst.eq.2.and.d(206).gt.0.and.
     &     d(206)+adf.ge.ssfra(d(206),law)
c Apply the pension limit per qualifying recipient.
      penagilim=pen4ann(im1(d(7)),law)
      pensubt=0
      pensubs=0
      pent=0d0
      pens=0d0
      if((oldt.or.olds).and.fagi-penagilim.lt.-agitol) then
         pension=d(20)+d(72)
         if(mst.eq.2) then
            if(oldt.and..not.olds) then
               pent=pension
            elseif(olds.and..not.oldt) then
               pens=pension
            else
               pent=pension/2d0
               pens=pent
            endif
         else
            pent=pension
         endif
         if(oldt) pensubt=min(pent,retlim(law))
         if(olds) pensubs=min(pens,retlim(law))
      endif
      subtr=sssub+pensubt+pensubs
      agi=agi-subtr
      earncr = 0.                                                               
      ltg = max(0.0d0,c(6))  
      if(mst.eq.1) then                                                       
          stded = stnds(law)                                                  
      elseif(mst.eq.4.or.mst.eq.7) then                                       
          stded = stndh(law)                                                  
      else                                                                    
          stded = stndm(law)                                                  
      endif                                                                   
      exemp = c(68)*xmp(law)                                  
      divisor=stdpoa(2,law)
      quot=risteps(d,fagi,stdpoa(1,law),divisor)
      ratio=max(.0d0,1-quot*.2d0)
      stded = ratio*stded
      exemp = ratio*exemp
      deduc = stded/sep                                                       
c Report the deduction actually used on a separate return.
      if(sep.eq.2) stded=deduc
      taxinc = max(0.0d0,agi-deduc-exemp)
      tab(1,1)=b1(law)
      tab(2,1)=3.75d0
      tab(1,2)=b2(law)
      tab(2,2)=4.75d0
      tab(1,3)=1.d20
      tab(2,3)=5.99d0
      call look(tab,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)
      taxbc=statax

c Credits                                                                       
      crinv=.5*d(33)                                                         
      ecred=twn(.5*d(38),0.0d0,1000.0d0)                                     
      pcred=0.                                                                  
      ptax=0.                                                                   
      frac=0.                                                                   

c RI non-refundable credit for child and dependent care expenses
      chcr = 0.d0
      fcdcc = min(c(53),max(0.d0,c(52)-d(34)))
      chcr = .25d0*fcdcc
      statax=max(0d0,statax-chcr)

c property tax relief credit  
      hy=max(0d0,d(159))
      if(d(9).gt.0.) then                                                    
c RI-1040H uses real estate tax on the homestead.
         ptax = d51+d(160)*.2
         pcredy=sngl(hy*tablim(2022)/tablim(law))
         if(c(68).gt.1) then           
            frac=tablki(tabm22,5,pcredy,d)
         else          
            frac=tablki(tabs22,5,pcredy,d) 
         endif          
         if(frac.gt.0.0d0) then
            pcred=twn(ptax-frac*hy,0.0d0,ptr(law))                
         endif
      endif         
      if(statax.ge.100)statax=twn(statax-crinv,100.0d0,statax)
      statax=max(0.0d0,statax-ecred)

c Refundable Credits                                                               
      earncr = eicpr(law)*c(59)                                        
      statax = statax - earncr - pcred
      credit = pcred + ecred + crinv + earncr + chcr  
c Apply the same federal AGI test before RI subtractions when
c reporting the 2021 rebate in its payment year (2022).
      rebate=0.d0
      if(law.eq.2022.and.d(105).eq.0.d0) then
         reblim=100000d0*d(7)
         if(fagi.le.reblim+64d0*spacing(reblim)) then
            rebate=250.d0*min(3,ndep18(d))
         endif
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.140) write(*,ri40)
      return                                                                    
      end                                                                       

c Rhode Island tentative minimum tax, 44-30-2.6(c)(2)(F)(2) and (5):
c 6.5 percent of the taxable excess and 7 percent above $175,000
c ($87,500 on a separate return).
      double precision function ritent(excess,sep)
      implicit double precision(a-h,o-z)
      ritent=.065d0*excess+.005d0*max(0d0,excess-175000d0/sep)
      end

c Steps of the exemption and standard deduction phase-out. The
c worksheets round a fraction up to the next whole number, so
c option 88 does. It tests the return's own dollars: whole cents,
c a half cent up, without the $.001 dividend and before statax
c deflates them. The allowance keeps a half cent from falling just
c under one in floating point. The default stays smooth.
      double precision function risteps(d,agi,start,step)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      exc=agi-start
      width=step
      if(int(extnd(88)).eq.1) then
         flate=stflate(d)
         exc=anint(agi*flate*100d0+1d-4)/100d0-start*flate
         width=step*flate
      endif
      risteps=ceil(max(0d0,exc)/width)
      end
