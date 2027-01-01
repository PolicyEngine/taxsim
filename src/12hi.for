      subroutine hitax77(d,c, statax,law) 
c stded for 2024 from str 12jun2024,xmp,rtab guessed
      implicit double precision (A-H,O-Z)               
      parameter(last=2025,las=1)                        
      integer sep                                                               
      logical in,hirentok,joint,hidep86,hicap
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension stab77(2,12),stab87(2,8),stab88(2,8), stab89(2,8)               
      dimension htab77(2,12),htab87(2,8),htab88(2,8), htab89(2,8)               
      dimension htab99(2,9),stab99(2,9)                                         
      dimension ex77(2,12),ex80(2,12),ex88(2,8)                                 
      dimension htab01(2,9),stab01(2,9)                                         
      dimension htab02(2,9),stab02(2,9)                                         
      dimension htab07(2,9),stab07(2,9)                                         
      dimension htab09(2,12),stab09(2,12)                                       
      dimension htab16(2,9),stab16(2,9)                                         
      dimension htab18(2,12),stab18(2,12)                                       
      dimension htab25(2,12),stab25(2,12)
      dimension food(1977:1998)
      dimension food08(2,8),fd16(2,8),fds16(2,6)
      double precision lowcr                                                    
c    all are Ok,  except hh(pre 1987) -I kept the old value in                  
      dimension d(255), c(255), std(1977:   last,7),                       
     &   xmp(1977:last),gencrd(1977:1995),rtab(1977:last)                       
      data hiphas /166800./                                                     
c   separate tax rates for single&married and heads of households               
      data stab77/   500.0d0,  2.25d0, 1000.0d0, 3.25d0,                        
     &              1500.0d0,  4.5d0 , 2000.0d0, 5.0d0 ,                        
     &              3000.0d0,  6.5d0 , 5000.0d0, 7.5d0 ,                        
     &             10000.0d0,  8.5d0 ,14000.0d0, 9.5d0 ,                        
     &             20000.0d0, 10.0d0 ,30000.0d0,10.5d0 ,                        
     &            100000.0d0, 11.0d0 ,    1.e20,11.0d0/                         
      data stab87/  1000.0d0, 2.25d0,  2000.0d0, 4.25d0,                        
     &              3000.0d0, 6.25d0,  5000.0d0, 7.25d0,                        
     &             10000.0d0, 8.25d0, 14000.0d0, 9.25d0,                        
     &             20000.0d0, 9.75d0,     1.e20, 10.0d0/                        
      data stab88/  1200.0d0, 2.25d0,  2200.0d0, 4.25d0,                        
     &              3200.0d0, 6.25d0,  5200.0d0, 7.25d0,                        
     &             10200.0d0, 8.25d0, 14200.0d0, 9.25d0,                        
     &             20200.0d0, 9.75d0,     1.e20, 10.0d0/                        
      data stab89/  1500.0d0, 2.0d0 ,  2500.0d0, 4.0d0 ,                        
     &              3500.0d0, 6.0d0 ,  5500.0d0, 7.25d0,                        
     &             10500.0d0, 8.0d0 , 15500.0d0, 8.75d0,                        
     &             20500.0d0, 9.5d0 ,     1.e20,10.0d0/                         
      data stab99/  2000.0d0, 1.6d0 ,  4000.0d0, 3.9d0,                         
     &              8000.0d0, 6.8d0 , 12000.0d0, 7.2d0,                         
     &             16000.0d0, 7.5d0 , 20000.0d0, 7.8d0,                         
     &             30000.0d0, 8.2d0 , 40000.0d0, 8.5d0,                         
     &                 1.e20, 8.75d0/                                           
      data stab01/  2000.0d0, 1.5d0 ,  4000.0d0, 3.7d0,                         
     &              8000.0d0, 6.4d0 , 12000.0d0, 6.9d0,                         
     &             16000.0d0, 7.3d0 , 20000.0d0, 7.6d0,                         
     &             30000.0d0, 7.9d0 , 40000.0d0, 8.2d0,                         
     &                 1.e20, 8.5d0/                                            
      data stab02/  2000.0d0, 1.4d0 ,  4000.0d0, 3.2d0,                         
     &              8000.0d0, 5.5d0 , 12000.0d0, 6.4d0,                         
     &             16000.0d0, 6.8d0 , 20000.0d0, 7.2d0,                         
     &             30000.0d0, 7.6d0 , 40000.0d0, 7.9d0,                         
     &                 1.e20, 8.25d0/                                           
      data stab07/  2400.0d0, 1.4d0 ,  4800.0d0, 3.2d0,                         
     &              9600.0d0, 5.5d0 , 14400.0d0, 6.4d0,                         
     &             19200.0d0, 6.8d0 , 24000.0d0, 7.2d0,                         
     &             36000.0d0, 7.6d0 , 48000.0d0, 7.9d0,                         
     &                 1.e20, 8.25d0/                                           
      data stab09/  2400.0d0, 1.4d0 ,  4800.0d0, 3.2d0,                         
     &              9600.0d0, 5.5d0 , 14400.0d0, 6.4d0,                         
     &             19200.0d0, 6.8d0 , 24000.0d0, 7.2d0,                         
     &             36000.0d0, 7.6d0 , 48000.0d0, 7.9d0,                         
     &            150000.0d0, 8.25d0,175000.0d0, 9.0d0,                         
     &            200000.0d0,10.0d0,      1.e20,11.0d0/                         
      data stab16/  2400.0d0, 1.4d0 ,  4800.0d0, 3.2d0,                         
     &              9600.0d0, 5.5d0 , 14400.0d0, 6.4d0,                         
     &             19200.0d0, 6.8d0 , 24000.0d0, 7.2d0,                         
     &             36000.0d0, 7.6d0 , 48000.0d0, 7.9d0,                         
     &                 1.e20, 8.25d0/                                           
      data stab18/  2400.0d0, 1.4d0 ,  4800.0d0, 3.2d0,                         
     &              9600.0d0, 5.5d0 , 14400.0d0, 6.4d0,                         
     &             19200.0d0, 6.8d0 , 24000.0d0, 7.2d0,                         
     &             36000.0d0, 7.6d0 , 48000.0d0, 7.9d0,                         
     &            150000.0d0, 8.25d0,175000.0d0, 9.0d0,                         
     &            200000.0d0,10.0d0 ,     1.e20,11.0d0/                        
      data stab25/  9600.0d0, 1.4d0 , 14400.0d0, 3.2d0,
     &             19200.0d0, 5.5d0 , 24000.0d0, 6.4d0,
     &             36000.0d0, 6.8d0 , 48000.0d0, 7.2d0,
     &            125000.0d0, 7.6d0 ,175000.0d0, 7.9d0,
     &            225000.0d0, 8.25d0,275000.0d0, 9.0d0,
     &            325000.0d0,10.00d0,      1d20, 11.d0/

      data htab77/   500.0d0, 2.25d0, 1000.0d0,  2.75d0,                        
     &              1500.0d0, 3.9d0 , 2000.0d0,  4.10d0,                        
     &              3000.0d0, 5.5d0 , 5000.0d0,  6.60d0,                        
     &             10000.0d0, 7.9d0 ,20000.0d0,  9.15d0,                        
     &             30000.0d0,10.05d0,40000.0d0, 10.50d0,                        
     &             60000.0d0,10.750d0,   1.e20, 11.0d0/                         
      data htab87/  1000.0d0, 2.25d0,  2000.0d0, 3.25d0,                        
     &              3000.0d0, 5.25d0,  5000.0d0, 6.25d0,                        
     &             10000.0d0, 7.25d0, 20000.0d0, 8.90d0,                        
     &             40000.0d0, 9.80d0,     1.e20, 10.0d0/                        
      data htab88/  1200.0d0, 2.25d0,  2200.0d0, 3.25d0,                        
     &              3200.0d0, 5.25d0,  5200.0d0, 6.25d0,                        
     &             10400.0d0, 7.25d0, 20400.0d0, 8.90d0,                        
     &             40400.0d0, 9.80d0,     1.e20,10.0d0/                         
      data htab89/  1500.0d0, 2.0d0 ,  2500.0d0, 3.0d0,                         
     &              3500.0d0, 4.5d0 ,  5500.0d0, 5.9d0,                         
     &             11000.0d0, 7.25d0, 21000.0d0, 8.6d0,                         
     &             41000.0d0, 9.60d0,     1.e20,10.0d0/                         
      data htab99/  3000.0d0, 1.6d0 ,  6000.0d0, 3.9d0,                         
     &             12000.0d0, 6.8d0 , 18000.0d0, 7.2d0,                         
     &             24000.0d0, 7.5d0 , 30000.0d0, 7.8d0,                         
     &             45000.0d0, 8.2d0 , 60000.0d0, 8.5d0,                         
     &                 1.e20, 8.75d0/                                           
      data htab01/  3000.0d0,  1.5d0,  6000.0d0,  3.7d0,                        
     &             12000.0d0,  6.4d0, 18000.0d0,  6.9d0,                        
     &             24000.0d0,  7.3d0, 30000.0d0,  7.6d0,                        
     &             45000.0d0,  7.9d0, 60000.0d0,  8.2d0,                        
     &                 1.e20,  8.5d0/                                           
      data htab02/  3000.0d0,  1.4d0,  6000.0d0,  3.2d0,                        
     &             12000.0d0,  5.5d0, 18000.0d0,  6.4d0,                        
     &             24000.0d0,  6.8d0, 30000.0d0,  7.2d0,                        
     &             45000.0d0,  7.6d0, 60000.0d0,  7.9d0,                        
     &                 1.e20,  8.25d0/                                          
      data htab07/  3600.0d0,  1.4d0,  7200.0d0,  3.2d0,                        
     &             14400.0d0,  5.5d0, 21600.0d0,  6.4d0,                        
     &             28800.0d0,  6.8d0, 36000.0d0,  7.2d0,                        
     &             54000.0d0,  7.6d0, 72000.0d0,  7.9d0,                        
     &                 1.e20,  8.25d0/                                          
      data htab09/  3600.0d0,  1.4d0 ,  7200.0d0,  3.2d0,                       
     &             14400.0d0,  5.5d0 , 21600.0d0,  6.4d0,                       
     &             28800.0d0,  6.8d0 , 36000.0d0,  7.2d0,                       
     &             54000.0d0,  7.6d0 , 72000.0d0,  7.9d0,                       
     &            225000.0d0,  8.25d0,262500.0d0,  9.0d0,                       
     &            300000.0d0, 10.0d0 ,     1.e20, 11.0d0/                       
      data htab16/  3600.0d0,  1.4d0 ,  7200.0d0,  3.2d0,                       
     &             14400.0d0,  5.5d0 , 21600.0d0,  6.4d0,                       
     &             28800.0d0,  6.8d0 , 36000.0d0,  7.2d0,                       
     &             54000.0d0,  7.6d0 , 72000.0d0,  7.9d0,                       
     &                 1.e20,  8.25d0/                                          
      data htab18/  3600.0d0, 1.4d0 ,  7200.0d0, 3.2d0,                         
     &             14400.0d0, 5.5d0 , 21600.0d0, 6.4d0,                         
     &             28800.0d0, 6.8d0 , 36000.0d0, 7.2d0,                         
     &             54000.0d0, 7.6d0 , 72000.0d0, 7.9d0,                         
     &            225000.0d0, 8.25d0,262500.0d0, 9.0d0,                         
     &            300000.0d0,10.0d0 ,     1.e20,11.0d0/                         

      data htab25/ 14400.0d0, 1.4d0 , 21600.0d0, 3.20d0,
     &             28800.0d0, 5.5d0 , 36000.0d0, 6.40d0,
     &             54000.0d0, 6.8d0 , 72000.0d0, 7.20d0,
     &            187500.0d0, 7.6d0 ,262500.0d0, 7.90d0,
     &            337500.0d0, 8.25d0,412500.0d0, 9.00d0,
     &            487500.0d0,10.00d0,    1.e20, 11.0d0/

c arrays for changing excise tax exemption amounts                              
      data ex77/    5000.0d0, 40.0d0,   6000.0d0,  32.0d0,                      
     &              7000.0d0, 28.0d0,   8000.0d0,  26.0d0,                      
     &              9000.0d0, 22.0d0,  10000.0d0,  20.0d0,                      
     &             11000.0d0, 17.0d0,  12000.0d0,  14.0d0,                      
     &             13000.0d0, 11.0d0,  14000.0d0,   8.0d0,                      
     &             20000.0d0,  6.0d0,      1.e20,   0.0d0/                      
      data ex80/    5000.0d0, 48.0d0,   6000.0d0,  39.0d0,                      
     &              7000.0d0, 34.0d0,   8000.0d0,  32.0d0,                      
     &              9000.0d0, 27.0d0,  10000.0d0,  24.0d0,                      
     &             11000.0d0, 20.0d0,  12000.0d0,  17.0d0,                      
     &             13000.0d0, 14.0d0,  14000.0d0,  10.0d0,                      
     &             20000.0d0,  8.0d0,      1.e20,   0.0d0 /                     
       data ex88/   6000.0d0, 55.0d0,   8000.0d0,  45.0d0,                      
     &             10000.0d0, 35.0d0,  12000.0d0,  25.0d0,                      
     &             15000.0d0, 20.0d0,  20000.0d0,  15.0d0,                      
     &             30000.0d0, 10.0d0,      1.e20,   0.0d0/                      
       data food08/  5000.0d0, 85.0d0,  10000.0d0, 75.0d0,                      
     &              15000.0d0, 65.0d0,  20000.0d0, 55.0d0,                      
     &              30000.0d0, 45.0d0,  40000.0d0, 35.0d0,                      
     &              50000.0d0, 25.0d0,      1.e20, 0.0d0/                       
       data fd16/   5000.0d0, 110.0d0,  10000.0d0, 100.0d0,                     
     &             15000.0d0,  85.0d0,  20000.0d0,  70.0d0,                     
     &             30000.0d0,  55.0d0,  40000.0d0,  45.0d0,                     
     &             50000.0d0,  35.0d0,      1.e20,   0.0d0/                     
       data fds16/  5000.0d0, 110.0d0,  10000.0d0, 100.0d0,                     
     &             15000.0d0,  85.0d0,  20000.0d0,  70.0d0,                     
     &             30000.0d0,  55.0d0,      1.e20,   0.0d0/
c Standard deduction for each marital status                                    
c each line is for each marital status and all years                            
      data std/                                                                 
     1   5*1000.0d0, 5* 800.0d0, 2*1000.0d0,18*1500.0d0, 6*2000.0d0,            
     1  10*2200.0d0, 2200.d0,4400d0,las*4400d0,          
     2  10*1000.0d0, 2*1700.0d0,18*1900.0d0, 6*4000.0d0,10*4400.0d0,
     2  4400d0,8800d0,las*8800d0,            
     3  10* 500.0d0, 2* 850.0d0,18* 950.0d0, 6*2000.0d0,10*2200.0d0,            
     3  2200.d0,4400d0,las*4400d0,
     4   5*1000.0d0, 5* 800.0d0, 2*1500.0d0,18*1650.0d0, 6*2920.0d0,            
     4  10*3212.0d0, 3212.d0,6424d0,las*6424d0,         
     5  10*1000.0d0, 2*1700.0d0,18*1900.0d0, 6*4000.0d0,10*4400.0d0,            
     5  4400.d0,8800d0,las*8800d0,
     6  10* 500.0d0, 2* 850.0d0,18* 950.0d0, 6*2000.0d0,10*2200.0d0,            
     6  2200.d0,4400d0,las*4400d0,
     7   5*1000.0d0, 5* 800.0d0, 2*1500.0d0,18*1650.0d0, 6*2920.0d0,            
     7  10*3212.0d0, 3212.d0,6424d0,6424d0/                                                            
      data xmp/3*750.d0,5*1000.d0,28*1040.d0,12*1144.d0,las*1144.d0/                
      data gencrd/4*   0.0d0,    100.0d0,     25.0d0,                           
     &            6*   1.0d0,    125.0d0,     60.0d0,                           
     &            5*   1.0d0/                                                   
      data rtab/  4*   20.0d0, 44*50.0d0,las*50.d0/                                       
      data food/ 10*    0.0d0,  3*45.0d0,5* 55.0d0,4*27.0d0/                    
      rt=0.                                                                     
      mst = int(d(2))                                                        
c HRS 235-52, and 235-51(a) from 1982, give surviving spouses the
c joint schedule.
      mrate=mst
      if(mst.eq.4) mrate=mstsurv(mst)
      joint=mst.eq.2.or.(mst.eq.4.and.mrate.eq.5)
c From 2007 use joint limits for exemptions (IRC 151(d)(3)(C)),
c state taxes (HRS 235-2.4) and the cap (Act 97 of 2011).
c The gains worksheet follows the joint rates from 2002.
      mform=mst
      if(law.ge.2007) mform=mrate
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      reduce = 0.                                                               
c Net the gains included in AGI.
      altcg=d(70)+min(0d0,d(68))
c     AGI                                                                       
c Hawaii does not tax Social Security Benefits and                              
c some kinds of pensions taxed federally                                        
      agi = c(2) - c(79)                                    
c Act 173 (1978) kept the federal deduction of half of a long-term
c gain for all of 1978. Act 62 (1979) took the new 60%. Replace
c c(7), the federal year's deduction, which differs only in 1978
c or under option 79. All of a gain counts from 1987 (Act 239).
c Through 1986 income leaves out the $.001 of dividends that the
c CLI adds to federal years from 1987.
      cgded=0d0
      if(law.le.1986) cgded=.5d0*max(0d0,altcg)
      if(in(law,1979,1986)) cgded=.6d0*max(0d0,altcg)
      if(law.le.2007) agi=agi+(c(7)-cgded)
      if(law.le.1986) agi=agi-agimill(int(d(101)))
c Act 25 (1982) sec. 1 leaves out the deduction for two-earner
c couples (IRC 221), which federal law had only in 1982-86.
      iyr=int(d(101))
      earn2=0d0
      if(in(iyr,1982,1986)) earn2=c(32)
      agi=agi+earn2
c Act 13 (2020), section 3. Apply section 461 as of 12/31/19.
      if(law.ge.2018) agi=agi+(old461(d,law,1d0)-c(226))
c 2020-2021 full unemployment compensation is taxable                           
      if(law.eq.2020.or.law.eq.2021) agi = agi+d(82)-c(78)              
c (02.23.2017 change) Pensions are not taxable in HI 
c only non-contrib pensions
       if(extnd(30).eq.1)agi = agi-d(72)-d(20)
c 2019+ alimony received is no longer included in the income                    
c divorced papers finalized after Jan 1,2019                                    
c      if(law.ge.2019) agi = agi - d(23)                                     
c EXEMPTIONS                    
      exemp=(d(7)+d(8)+d(9))*xmp(law)                                  
c Act 239 (1987) sec. 15 ended a dependent's own exemption.
      hidep86=law.le.1986.and.d(105).gt.0d0
      if(hidep86.and.d(7).eq.0d0) exemp=exemp+xmp(law)
      exema = exemp          
c 2009-2015 personal exemption phaseout                                         
      if(law.ge.2009.and.law.le.2015) then                                      
        phex = 119963.                                                          
        if(mform.eq.1) then                                                     
          phex = phex                                                           
        else if(mform.eq.4.or.mform.eq.7) then                                  
          phex = 1.25*phex                                                      
        else                                                                    
          phex = 1.5*phex/sep                                                   
        endif                                                                   
        if(extnd(88).eq.1) then                                               
          if(agi.gt.phex) then                                                    
           ln6 = int(1+ (agi-phex)/(2500.d0/sep))                                 
           exemp = max(0d0,exema - exema*.02*ln6)                                          
          endif                                                                   
        else
           ratio = 0.02*max(0.0d0,(agi-phex)/(2500.d0/sep))                       
           exemp = max(exema*(1.-ratio),0.0d0)                                    
        endif
      endif                                                                     
c disability exemption is exclusive of other exemptions                         
      n10 = int(d(10))                                                       
      n9 = int(d(9))                                                         
      if(n10.gt.0.) then                                                        
        exemp=7000.*d(10)                                                    
        if(n10.eq.1.and.n9.eq.2)exemp=9080.                                     
        if(n10.eq.1.and.n9.eq.1)exemp=8040.                                     
      endif                                                                     
c Before P.L. 108-311 a claimed filer could still claim a child.
      if(d(105).gt.0d0.and..not.hidep86) then
         exemp=0d0
         if(law.le.2004) exemp=d(8)*xmp(law)
      endif
c DEDUCTIONS                                                                    
      stded=std(law,mrate)
c HRS 235-2.3(d) kept the federal 10% of AGI of June 7, 1957.
c Act 208 (1981) ended it after 1981.
      if(law.le.1981) stded=min(max(0.0d0,.1*agi),stded)
c Section 142(a) of that day, and section 63(c)(6) from 1987,
c give none to a separate filer whose spouse itemizes.
      if((law.le.1981.or.in(law,1987,2007)).and.sep.eq.2.and.
     &   int(extnd(51)).eq.2) stded=0d0
c Gifts within Hawaii's limits of half of income, and 30% for
c property. Income is Hawaii's: HRS 235-2.3(b) leaves out section
c 86, so no benefits are in it. Leave out the $.001 as well.
      gifts=0d0
      if(law.le.2017) then
         base=max(0d0,agi)
         if(law.ge.1987) base=max(0d0,agi-agimill(iyr)/stflate(d))
         call stategifts(d,cash,asset)
         if(law.ge.2008) cash=max(0d0,cash-c(235))
         gifts=min(.5d0*base,cash+min(asset,.3d0*base))
      endif
c Former IRC 170(i) gives nonitemizers a share of those gifts. It
c is 25% of up to $100, or $300 in 1984, and half of that on a
c separate return (P.L. 97-34, section 121).
      if(in(law,1982,1983)) stded=stded+.25d0*min(gifts,100d0/sep)
      if(law.eq.1984) stded=stded+.25d0*min(gifts,300d0/sep)
      if(law.eq.1985) stded=stded+.5d0*gifts
      if(law.eq.1986) stded=stded+gifts
c Act 239 (1987), sections 1(6) and 3, adopts IRC 63(c)(5).
      if(law.ge.1987.and.d(105).gt.0d0)
     &   stded=hidepstd(d,c,stded,law)

c For tax years beginning after 1986, the zero bracket amount                   
c has been replaced by the standard deduction                                   
      xitded = c(30)
c Option 79 can bring the federal cap on state taxes (from 2018)
c or a sales tax in their place. Hawaii then had neither.
      if(law.le.2007.and.iyr.ge.2018) xitded=xitded-c(215)+
     &   sum(d([50,51,54]))
      if(law.ge.2008) fedagi=hifagi(d,c,law)
c Act 97 (2011), parts II and III, use the same federal AGI test.
      if(law.ge.2011) then
         phfagi=filing(mform,100000.,200000.,150000.,100000.)
         hicap=fedagi.ge.phfagi
         if(law.le.2012) hicap=wcent(fedagi,d).ge.phfagi
         xitded=hiitems(d,c,hicap)
         if(law.ge.2018) xitded=max(0d0,xitded+higift(d,c,law,agi))
      endif
c Option 79 can bring a federal SALT cap before Act 97.
      if(in(law,2008,2010).and.iyr.ge.2018)
     &   xitded=hiitems(d,c,.false.)
c Replace federal gifts after hiitems removes any cash already
c deducted in federal AGI. law79 keeps the full Schedule A gift
c in c(231) on a nonitemizing trial.
      if(law.le.2017) then
         held=c(23)
         if(in(iyr,1977,1986)) held=max(held,c(231))
         if(law.ge.2008) held=held-c(235)
         xitded=xitded+(gifts-held)
      endif
c N-11 Worksheet A-1 uses 7.5% of Hawaii AGI for all ages
c from 2017 (Acts 27 of 2018, 13 of 2020 and 89 of 2021).
      if(law.ge.2017.and.(int(d(4)).ne.2.or.sep.ne.2)) then
         edical = d(47)+d(48)+d(49)
         xitded = max(0d0,xitded-c(230)
     &      +max(0d0,edical-.075d0*max(0d0,agi)))
      endif
      if(agi.gt.100000.d0/sep.and.law.ge.1991.and.law.le.2010) then             
       reduce = min(.8*xitded,.03*(agi-100000.d0/sep))                          
       if(law.ge.2006.and.law.le.2007) reduce = 2*reduce/3.                     
       if(law.ge.2008.and.law.le.2009) reduce = reduce/3.                       
       if(law.eq.2010) reduce = 0.                                              
       xitded = xitded-reduce                                                   
      endif
c hiphas($166,800) -- limitation for the HI AGI 
      if(law.ge.2011.and.agi.gt.hiphas/sep) then                                
         reduce = min(.8*xitded,.03*(agi-hiphas/sep))                           
         xitded = xitded-reduce
      endif       
      if(law.ge.2011.and.law.le.2015) then                                      
c Act 97 (2011) sec. 3. From 2013 the cap leaves gifts out (Act
c 256 of 2013): the lesser of the section 68 limit above and the
c cap plus the gifts that Hawaii allows.
c https://files.hawaii.gov/tax/news/announce/ann11-20.pdf
c https://files.hawaii.gov/tax/news/announce/ann13-22.pdf
c N-11 Total Itemized Deductions Worksheet, p. 38, lines 12-21.
c https://taxsim.nber.org/historical_state_tax_forms/HI/2015/n11ins.pdf
         cap=filing(mform,25000.,50000.,37500.,25000.)
         if(law.ge.2013) cap=cap+gifts
         if(hicap) xitded=min(cap,xitded)
      endif
c Act 22 (1982) shifts the old tables by the zero bracket
c amount. Deduct only the excess here, then shift the lookup
c before splitting joint income. Keep reported taxinc intact.
      zba=0d0
      sched=xitded
      if(law.le.1986.and.law.ge.1982) then
           zba=std(law,mrate)
           xitded=max(0d0,xitded-zba)
           stded=max(0d0,stded-zba)
      endif
      ided = int(d(4))                                                       
      deduc=max(xitded,stded)  
c N-11 allows an extra cash deduction only for 2021.
      cashded=0d0
      if(stded.gt.xitded.and.law.eq.2021) then
         casmax=300d0
         if(mst.eq.2) casmax=600d0
         call stategifts(d,cash,asset)
         cashded=max(0d0,min(casmax,cash)-c(235))
         agi=agi-cashded
      endif
c Former HRS 235-53(a)(4)(B): a separate filer whose spouse
c itemizes adds back the unused zero bracket amount. The filer
c itemizes too, so drop the nonitemizer's share of the gifts.
      unzba=0d0
      if(zba.gt.0d0.and.sep.eq.2.and.int(extnd(51)).eq.2
     &   .and.d(4).eq.-1d0) then
         unzba=max(0d0,zba-max(0d0,sched))
         deduc=xitded
      endif
      taxinc=max(0.0d0,agi - exemp - deduc + unzba)
      taxy=max(0d0,taxinc-zba)
c Acts 10 (1974) and 62 (1979) print the head of household tax on
c $60,000 as $5,757, not the $5,767 that the rates add up to.
c Follow them with option 88, on income in cents. Act 22 (1982)
c prints $5,767.
      hohcut=0d0
      if(law.le.1981.and.int(extnd(88)).eq.1) hohcut=10d0
      if (mrate.eq.4.or.mrate.eq.7) then
             if(law.le.1986)then                                                
              call look(htab77,taxy,12,n,statax,1.0d00,0.0d0,rt,d)
              if(wcent(taxy,d).gt.60000d0) statax=statax-hohcut
             else if(law.eq.1987) then                                          
              call look(htab87,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.eq.1988) then                                           
              call look(htab88,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.1989.and.law.le.1998) then                           
              call look(htab89,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.1999.and.law.le.2000) then                           
              call look(htab99,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.eq.2001) then                                           
              call look(htab01,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2002.and.law.le.2006) then                           
              call look(htab02,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2007.and.law.le.2008) then                           
              call hilook(htab07,taxinc,9,statax,rt,d,law,joint,.true.)
             elseif(law.ge.2009.and.law.le.2015) then                           
              call hilook(htab09,taxinc,12,statax,rt,d,law,joint,.true.)
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call hilook(htab16,taxinc,9,statax,rt,d,law,joint,.true.)
             elseif(in(law,2018,2024)) then                                           
              call hilook(htab18,taxinc,12,statax,rt,d,law,joint,.true.)
             elseif(law.ge.2025) then                                                               
              call hilook(htab25,taxinc,12,statax,rt,d,law,joint,.true.)
             endif         
      elseif(mrate.ne.4.and.mrate.ne.7) then
             if(joint)taxy=taxy/2
             if(law.le.1986)then                                                
              call look(stab77,taxy,12,n,statax,1.0d00,0.0d0,rt,d)           
             else if(law.eq.1987) then                                          
              call look(stab87,taxy,8,n,statax,1.0d00,0.0d0,rt,d)            
             else if(law.eq.1988) then                                          
              call look(stab88,taxy,8,n,statax,1.0d00,0.0d0,rt,d)            
             else if(law.ge.1989.and.law.le.1998) then                          
              call look(stab89,taxy,8,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.1999.and.law.le.2000) then                           
              call look(stab99,taxy,9,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(law.eq.2001) then                                           
              call look(stab01,taxy,9,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2002.and.law.le.2006) then                           
              call look(stab02,taxy,9,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2007.and.law.le.2008) then                           
              call hilook(stab07,taxy,9,statax,rt,d,law,joint,.false.)
             elseif(law.ge.2009.and.law.le.2015) then                           
              call hilook(stab09,taxy,12,statax,rt,d,law,joint,.false.)
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call hilook(stab16,taxy,9,statax,rt,d,law,joint,.false.)
             elseif(in(law,2018,2024)) then                                           
              call hilook(stab18,taxy,12,statax,rt,d,law,joint,.false.)
             elseif(law.ge.2025) then            
              call hilook(stab25,taxy,12,statax,rt,d,law,joint,.false.)
             endif                                                              
             if(joint)statax=statax*2.
      endif     
c The 1982-86 tables print no tax up to the zero bracket.
      if(taxinc.lt.zba) rt=0d0
c Acts 10 (1974) and 173 (1978), HRS 235-51(c). Act 62 (1979)
c ended the alternative tax. Income holds altcg less cgded.
      if(in(law,1977,1978).and.altcg.gt.0d0) then
         taxyng=max(0d0,taxinc-(altcg-cgded))
         if(mrate.eq.4.or.mrate.eq.7) then
            call look(htab77,taxyng,12,n,statng,1d0,0d0,altrt,d)
            if(wcent(taxyng,d).gt.60000d0) statng=statng-hohcut
         else
            if(joint) taxyng=taxyng/2
            call look(stab77,taxyng,12,n,statng,1d0,0d0,altrt,d)
            if(joint) statng=statng*2
         endif
c v41 keeps the bracket of the whole taxable income.
         statax=min(statax,statng+.04d0*altcg)
      endif
c N-11 capital gains worksheet uses status even with no exemption.
c HRS 235-51(f) leaves the brackets below 7.25% at ordinary rates.
      if(law.eq.1987) then
         brack=filing(mrate,3000.,6000.,5000.,3000.)
      elseif(law.eq.1988) then
         brack=filing(mrate,3200.,6400.,5200.,3200.)
      elseif(in(law,1989,1998)) then
         brack=filing(mrate,3500.,7000.,5500.,3500.)
      elseif(in(law,1999,2001)) then
         brack=filing(mrate,12000.,24000.,18000.,12000.)
      elseif(in(law,2002,2006)) then
         brack=filing(mrate,20000.,40000.,30000.,20000.)
      else
         brack=filing(mform,24000.,48000.,36000.,24000.)
      endif
c Act 239 (1987) began the limit in 1987. Act 22 (1982) had none.
      if(altcg.gt.0d0.and.taxinc.gt.brack
     &   .and.law.ge.1987) then
c Keep the bracket on actual taxable income for v41.
           regrt=rt
c non-gain taxable income                                                       
           taxyng=max(brack,max(0d0,taxinc-altcg))
           taxycg=max(0d0,taxinc-taxyng)
c The Hawaii capital gains tax on real estate is 7.25%                          
           taxy=taxyng
           if (mrate.eq.4.or.mrate.eq.7) then
             if(law.le.1986)then                                                
              call look(htab77,taxy,12,n,statng,1.0d00,0.0d0,rt,d)
             else if(law.eq.1987) then                                          
              call look(htab87,taxyng,8,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.eq.1988) then                                           
              call look(htab88,taxyng,8,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.1989.and.law.le.1998) then                           
              call look(htab89,taxyng,8,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.1999.and.law.le.2000) then                           
              call look(htab99,taxyng,9,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.eq.2001) then                                           
              call look(htab01,taxyng,9,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2002.and.law.le.2006) then                           
              call look(htab02,taxyng,9,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2007.and.law.le.2008) then                           
              call hilook(htab07,taxyng,9,statng,rt,d,law,joint,.true.)
             elseif(law.ge.2009.and.law.le.2015) then                           
              call hilook(htab09,taxyng,12,statng,rt,d,law,joint,.true.)
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call hilook(htab16,taxyng,9,statng,rt,d,law,joint,.true.)
             elseif(in(law,2018,2024)) then                                           
              call hilook(htab18,taxyng,12,statng,rt,d,law,joint,.true.)
             elseif(law.ge.2025) then 
              call hilook(htab25,taxyng,12,statng,rt,d,law,joint,.true.)
             endif                                                              
           elseif(mrate.ne.4.and.mrate.ne.7) then
             if(joint)taxy=taxy/2
             if(law.le.1986)then                                                
              call look(stab77,taxy,12,n,statng,1.0d00,0.0d0,rt,d)           
             else if(law.eq.1987) then                                          
              call look(stab87,taxy,8,n,statng,1.0d00,0.0d0,rt,d)            
             else if(law.eq.1988) then                                          
              call look(stab88,taxy,8,n,statng,1.0d00,0.0d0,rt,d)            
             else if(law.ge.1989.and.law.le.1998) then                          
              call look(stab89,taxy,8,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.1999.and.law.le.2000) then                           
              call look(stab99,taxy,9,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(law.eq.2001) then                                           
              call look(stab01,taxy,9,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2002.and.law.le.2006) then                           
              call look(stab02,taxy,9,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2007.and.law.le.2008) then                           
              call hilook(stab07,taxy,9,statng,rt,d,law,joint,.false.)
             elseif(law.ge.2009.and.law.le.2015) then                           
              call hilook(stab09,taxy,12,statng,rt,d,law,joint,.false.)
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call hilook(stab16,taxy,9,statng,rt,d,law,joint,.false.)
             elseif(in(law,2018,2024)) then                                           
              call hilook(stab18,taxy,12,statng,rt,d,law,joint,.false.)
             elseif(law.ge.2025) then            
              call hilook(stab25,taxy,12,statng,rt,d,law,joint,.false.)
             endif                                                              
             if(joint)statng=statng*2.
           endif                                                                
           statcg = taxycg * .0725                                              
           statax = min(statax,statng + statcg) 
           rt=regrt
      endif                                                                     
      taxbc = statax
c   CREDITS                                                                     
c Income without the $.001 of dividends that the CLI adds, which
c agi already leaves out through 1986, and the same in whole cents.
c The gift of 2021 is on N-11 line 23, after the income of line 20.
      clean=agi+cashded
      if(law.ge.1987) clean=clean-agimill(int(d(101)))
      cents=wcent(clean,d)
c HRS 235-55.6(d). Apply the earned income test to each spouse.
c Acts 25 (1982) and 13 (1989). Use Hawaii's year for ages.
c Counts alone cannot distinguish ages 13-14 from 15-16.
      limit=13
      if(agevars.and.law.le.1988) limit=15
      ncare=min(2,ndeplt(limit,d))
      cexp=min(c(254),2400d0*ncare)
      if(in(law,1982,2007)) then
c HRS 235-55.6(a)(2): one point less for each $2,000 "(or
c fraction thereof)" of income over $10,000 (Act 25 of 1982) or,
c from 1989, $22,000 (Act 321). 15% falls to 10%, and from 1990
c 25% to 15% (Act 322). Option 88 takes whole points.
         over=clean
         if(int(extnd(88)).eq.1) over=cents
         over=max(0d0,over-merge(10000d0,22000d0,law.le.1988))
         points=over/2000d0
         if(int(extnd(88)).eq.1) points=ceiling(min(points,10d0))
         crate=.01d0*max(10d0,15d0-points)
         if(law.ge.1990) crate=.01d0*max(15d0,25d0-points)
      else if(in(law,2008,2015)) then
         crate=.01*max(15.0d0,25.-max((agi-22000.)/2000.,0.0d0))
      else if(law.ge.2016) then
c HRS 235-55.6(a)(2): each step ends "not over" its limit. Compare
c whole cents, without the $.001 that the CLI adds to dividends.
         if(cents.le.25.d3) then
            crate = 0.25d0
         else if(cents.le.50.d3) then
            steps = ceiling((cents-25.d3)/5.d3)
            crate = 0.25d0 - steps*0.01d0
         else
            crate = 0.15d0
         endif
      endif
c Act 196 (1977): 5% of up to $2,000 for each of two children.
c Act 234 (1981) made it 10%.
      if(law.le.1981) then
         crate=.05d0
         if(law.eq.1981) crate=.1d0
         cexp=min(cexp,2000d0*ncare)
      endif
      chcr = crate*cexp
c HRS 235-55.6(a)(1) excludes dependent filers since 1977.
      if(sep.eq.2.or.d(105).gt.0d0) chcr=0d0

c The General Income Tax Credit is not available in 1996+                       
      gencr = 0.                                                                
      if(law.le.1995) then                                                      
c       gencr = (gencrd(law)*(d(7)+d(8))) + child                         
        gencr = gencrd(law)*(d(7)+d(8))                                   
        if(law.ge.1979) gencr = gencr + d(34)                                
        if(law.le.1979) gencr = gencr + .5*d(35)                             
        if(law.ge.1981.and.law.le.1986) gencr = gencr+(.6*d(38))             
      endif                                                                     
c The General Income Tax Credit in 2001:fixed amount of $1 per                  
c qualified exemption                                                           
      if((law.ge.2001.and.law.le.2006).or.(law.ge.2008.and.law.le.2009))        
     & gencr =  1.*(d(7)+d(8))                                            
c---------------------------------------------------------                      
c Act 210 (2007), section 2. Each band cuts the credit by $10.
      if(law.eq.2007) then
        if(mst.eq.4.and.mrate.eq.5) then
c The act does not place surviving spouses. Keep their old line.
           if(c(2).lt.60000) gencr = 140.-70.*c(2)/60000.
        else
           fedagi=max(0d0,wcent(cleanfagi(d,c),d))
           top=filing(mst,30000.,60000.,60000.,30000.)
           if(fedagi.lt.top) then
              if(int(extnd(88)).eq.1) then
                 steps=int(fedagi/5000d0)
                 if(fedagi.ge.20000d0)
     &              steps=4+int((fedagi-20000d0)/10000d0)
              else
c Join band centers, holding the first and last amounts flat.
                 steps=max(0d0,(fedagi-2500d0)/5000d0)
                 if(fedagi.gt.17500d0)
     &              steps=3d0+(fedagi-17500d0)/7500d0
                 if(fedagi.gt.25000d0)
     &              steps=4d0+(fedagi-25000d0)/10000d0
                 steps=min(steps,merge(4d0,7d0,top.eq.30000d0))
              endif
              gencr=filing(mst,65.,160.,140.,65.)-10d0*steps
           endif
        endif
      endif
c----------------------------------------------------------                     
c not able to calc energy conservation credit (1990):not in PC Tax files        
c not able to calc new employee credit(1990):not in PC Tax files                
c   credits which can be included in a refund                                   
c   actual law treats surviving spouse as joint return                          
      rcred=0.                                                                  
      xnum=d(7)+d(8)+d(9)                                              
      if(hirentok(d,c,law,agi,1d0,cashded)) rcred=rtab(law)*xnum
c HRS 235-55.5, 235-55.8 and 235-55.85 pay "under" each limit,
c in whole cents. By default the excise credit slides from limit
c to limit, and only the last one, where it ends, is exact.
      cragi=clean
      exctop=20000d0
      if(law.ge.1988) exctop=30000d0
      if(int(extnd(88)).gt.0.or.cents.ge.exctop) cragi=cents
c renters credit 30% of fed credit (1990)                                       
c      rcred=rcred*max(d(9),1.0d0)                                            
c The Excise Credit  is repealed in 1995                                        
      exc=0.                                                                    
      if(law.le.1979)then                                                       
          exc=tablki(ex77,12,cragi,d)*(d(7)+d(8)+d(9))
      else if(law.ge.1980.and.law.le.1987) then                                 
          exc=tablki(ex80,12,cragi,d)*(d(7)+d(8)+d(9))
      elseif(law.ge.1988.and.law.le.1994) then                                  
          exc=tablki(ex88,8,cragi,d)*(d(7)+d(8)+d(9))
      endif

c The Food Tax Credit is no longer available since 1999                         
      foodcr = 0.                                                               
      if(law.le.1998) foodcr=food(law)*(d(7)+d(8))                        
c HRS 235-55.85 pays only below $20,000.
      lowcr = 0.                                                                
      if(in(law,1999,2007).and.d(105).eq.0d0) then
         if(cents.lt.10000) lowcr = (d(7)+d(8))*35
         if(cents.ge.10000.and.cents.lt.15000) lowcr = (d(7)+d(8))*25
         if(cents.ge.15000.and.cents.lt.20000) lowcr = (d(7)+d(8))*10
      endif                                                                     
c N-311. Interpolate down the schedule unless option 88 steps it.
c Separate filers use the married steps with zero spouse AGI.
      if(in(law,2008,2015)) then
         exc=(d(7)+d(8))*tablk3(food08,8,fedagi,d)
      elseif(in(law,2016,2022)) then
         if(sep.eq.2) then
            exc=(d(7)+d(8))*tablk(fd16,8,fedagi,d)
         elseif(mst.eq.1) then
            exc=(d(7)+d(8))*tablk3(fds16,6,fedagi,d)
         else
            exc=(d(7)+d(8))*tablk3(fd16,8,fedagi,d)
         endif
      endif
c A dependent cannot claim the N-311 credit.
      if(d(105).gt.0.d0) then                                                
        exc = 0.d0                                                              
        foodcr = 0.d0                                                           
      endif
               
      earncr = 0.d0                                                            
      if(law.ge.2018.and.law.le.2022) then                                      
        earncr =  .2d0*c(59)                                               
c N-11 line 34: nonrefundable credits limited to line 27 tax minus
c the refundable credits, food/excise, renters and child care
        earncr = min(earncr,max(0.d0,statax-exc-rcred-chcr))
      elseif(law.ge.2023) then 
        earncr=.4*c(59)
      endif
      gcred=gencr+exc+foodcr+lowcr
c HRS 235-55.6(b), Act 196 (1977), held the child care credit to
c the tax less the other credits. Act 19 (1985) struck that.
      if(law.le.1984)
     &   chcr=min(chcr,max(0d0,statax-gcred-rcred))
      credref = gcred+rcred+chcr+earncr
c The child care credit is already held to the tax through 1984.
c Every credit left here is paid out.
      credno = 0d0
      statax=statax-credref
      
      statax = max(statax,statax-credno)
      credit = credref + credno             
      if(law.ge.2021.and.d(105).eq.0d0) then
         rebate=0d0
         if(fedagi.lt.d(7)*100000.d0) then
           rebate=300.d0
         else
           rebate=100.d0
         endif
         rebate=rebate*(d(7)+d(8))
         rebate=rebatef(rebate,law,2021,2022)
         statax=statax-rebate
      endif  
      return                                                                    
      end                                                                       
      subroutine hitax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2022) then
         call hitax77(d,c,statax,law)
      else
         call hitax23(d,c,statax,law)
      endif
      return
      end

c Act 110 (2006) and N-11. Each column starts with the printed
c tax for single, joint or head. Joint amounts round separately.
      subroutine hilook(tab,y,nt,tax,rt,d,law,joint,head)
      implicit double precision (a-h,o-z)
      logical joint,head
      dimension tab(2,nt),d(255)
      integer base(12,3),newbase(12,3)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data base/
     & 0,34,110,374,682,1008,1354,2266,3214,11629,13879,16379,
     & 0,67,221,749,1363,2016,2707,4531,6427,23257,27757,32757,
     & 0,50,166,562,1022,1512,2030,3398,4820,17443,20818,24568/
      data newbase/
     & 0,134,288,552,859,1675,2539,8391,12341,16466,20966,25966,
     & 0,269,576,1104,1718,3350,5078,16782,24682,32932,41932,51932,
     & 0,202,432,828,1289,2513,3809,12587,18512,24699,31449,38949/

      call look(tab,y,nt,n,tax,1d0,0d0,rt,d)
      if(int(extnd(88)).ne.1) return
c Callers halve joint income and double the returned tax.
      scale=merge(2d0,1d0,joint)
      k=1
      if(joint) k=2
      if(head) k=3
      clean=scale*y-agimill(int(d(101)))/stflate(d)
      amount=max(0d0,clean)
      if(law.ge.2018) then
         amount=wdollar(amount,d)
c N-11 directs lower incomes to the Tax Table.
         if(amount.lt.wdollar(100000d0,d)) return
      endif
c "Over ... but not over": the top stays in its bracket.
      edge=0d0
      do i=1,nt-1
         top=scale*tab(1,i)
         if(law.ge.2018) top=wdollar(top,d)
         if(wcent(amount,d).le.wcent(top,d)) exit
         edge=top
      enddo
c The temporary upper brackets have no confirmed printed bases.
      if(law.le.2015.and.i.gt.9) return
      fixed=base(i,k)
      if(law.ge.2025) fixed=newbase(i,k)
      rt=tab(2,i)/100d0
c Round only for comparison. The tax can enter its own deduction.
      tax=(fixed+rt*(scale*y-edge))/scale
      end

      double precision function hidepstd(d,c,full,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      logical idyears,in,worksheet
      common/idworksheet/depearn,idyears
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c HRS 235-2.4(a), Act 13 (1989). The federal worksheet counts
c taxable fellowships and uses the federal year for SE tax.
c Keep half the SE tax during the payroll tax holiday.
      worksheet=in(law,1989,2017)
      if(in(int(d(101)),2011,2012).and.c(175).gt.0d0)
     &   worksheet=.false.
      if(worksheet) then
         earned=depearn
      else
         semp=d(17)+d(211)+d(214)+d(212)+d(215)
         earned=d(11)+semp
         if(law.ge.1990) earned=earned-.5d0*c(175)
         if(law.ge.2018) earned=earned+max(0d0,d(21))
      endif
      if(worksheet.or.(law.ge.2018.and.d(21).gt.0d0)) then
         if(int(extnd(88)).eq.1) then
            earned=wdollar(earned,d)
         else
            earned=wcent(earned,d)
         endif
      endif
      hidepstd=min(full,max(500d0,earned))
      return
      end

      double precision function hifagi(d,c,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c Clean the federal dividend marker and its Social Security effect
c in state-year dollars. Snap only roundoff at whole-dollar edges.
      fagi=cleanfagi(d,c)
      if(d(101).le.1986) then
         tol=64d0*epsilon(1d0)*c(166)
      else
         tol=childtol(d,c,law,.false.,0d0)
      endif
      if(abs(fagi-anint(fagi)).le.tol) fagi=anint(fagi)
      hifagi=fagi
      end

      double precision function hiitems(d,c,disallow)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical disallow
c N-11 Worksheet A-2. Remove only income or sales tax included
c on Schedule A. Option 79 leaves the federal year in d(101).
      amount=c(30)
      if(d(101).ge.2018) then
c Replace capped SALT with uncapped taxes or just property taxes.
         allowed=c(217)
         if(disallow) allowed=d(51)+d(54)
         amount=amount-c(215)+allowed
      elseif(disallow) then
         if(d(101).ge.1987) then
            amount=amount-c(215)
         else
            amount=amount-d(50)
            amount=amount-d(52)
         endif
      endif
      hiitems=max(0d0,amount-c(235))
      end

c The change in deductible gifts from using Hawaii AGI, N-11 line
c 20, for the limits. Hawaii adopted the 60% limit on cash for 2018
c to 2025 (Act 27, SLH 2018) and the election to deduct cash up to
c all of AGI for 2020 and 2021 (Act 13, SLH 2020; Act 89, SLH 2021).
c Line 21d first subtracts cash deducted without itemizing, c(235).
      double precision function higift(d,c,law,agi)
      implicit none
      integer law
      double precision d(255),c(255),agi,base,cash,asset,pc1,pc2
      double precision armill
      base=max(0d0,agi-armill(d))
      call stategifts(d,cash,asset)
      cash=max(0d0,cash-c(235))
      if(law.eq.2020.or.law.eq.2021) then
         call giftelect(base,cash,asset)
      else
         call giftlimit(base,cash,asset,pc1,pc2)
      endif
      higift=cash+asset-(c(23)-c(235))
      end

      logical function hirentok(d,c,law,agi,flate,cashded)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
c HRS 235-55.7(b)-(c) excludes dependents and requires rent
c over $1,000 since Act 15 (1977 special session).
      hirentok=.false.
      if(d(105).ne.0d0.or.wcent(d(160),d).le.1000d0) return

c Subtracting c(79) already cancels the SS phase-in shift.
c Only the dividend marker remains, in state-year dollars.
c eicdiv returns zero for PUF data.
c Use the federal year even when option 79 shifts Hawaii law.
      iyear=int(d(101))
      hagi=agi
      if(iyear.gt.1986.and.iyear.ne.2001.and.iyear.ne.2002
     &   .and.law.gt.1986) hagi=agi-eicdiv()/flate

c Include the 2021 cash deduction. For Hawaii's Form 461, add
c the disallowed loss to the allowed loss counted by childtol.
      extra=abs(cashded)
      if(law.ge.2018) extra=extra+abs(c(226))
      if(iyear.le.1986) then
c The law79 scale omits UI before 1979. A shifted state year
c can still use it on Form 461 or directly in Hawaii AGI.
         if(iyear.lt.1979.and.law.ge.2018)
     &      extra=extra+abs(d(82))
         agitol=64d0*epsilon(1d0)*(c(166)+extra)
      else
         agitol=childtol(d,c,law,.false.,extra)
      endif
      if(law.le.1988) then
c An excise credit band ends here too. Use its whole cents.
         hirentok=wcent(hagi,d).lt.20000d0
      else
         hirentok=hagi-30000.d0.lt.-agitol
      endif
      end

      subroutine hitax23(d,c, statax,law) 
c stded for 2024 from str 12jun2024,xmp,rtab guessed
      implicit double precision (A-H,O-Z)               
      parameter(last=2025,las=1)                        
      integer sep                                                               
      logical in,hirentok,joint
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension htab18(2,12),stab18(2,12)                                       
      dimension htab25(2,12),stab25(2,12)
      dimension fds23(2,6),fdj23(2,8)
      double precision lowcr                                                    
      dimension d(255), c(255)                       

c   separate tax rates for single&married and heads of households               
      data stab18/  2400.0d0, 1.4d0 ,  4800.0d0, 3.2d0,                         
     &              9600.0d0, 5.5d0 , 14400.0d0, 6.4d0,                         
     &             19200.0d0, 6.8d0 , 24000.0d0, 7.2d0,                         
     &             36000.0d0, 7.6d0 , 48000.0d0, 7.9d0,                         
     &            150000.0d0, 8.25d0,175000.0d0, 9.0d0,                         
     &            200000.0d0,10.0d0 ,     1.e20,11.0d0/                        
      data stab25/  9600.0d0, 1.4d0 , 14400.0d0, 3.2d0,
     &             19200.0d0, 5.5d0 , 24000.0d0, 6.4d0,
     &             36000.0d0, 6.8d0 , 48000.0d0, 7.2d0,
     &            125000.0d0, 7.6d0 ,175000.0d0, 7.9d0,
     &            225000.0d0, 8.25d0,275000.0d0, 9.0d0,
     &            325000.0d0,10.00d0,      1d20, 11.d0/

      data htab18/  3600.0d0, 1.4d0 ,  7200.0d0, 3.2d0,                         
     &             14400.0d0, 5.5d0 , 21600.0d0, 6.4d0,                         
     &             28800.0d0, 6.8d0 , 36000.0d0, 7.2d0,                         
     &             54000.0d0, 7.6d0 , 72000.0d0, 7.9d0,                         
     &            225000.0d0, 8.25d0,262500.0d0, 9.0d0,                         
     &            300000.0d0,10.0d0 ,     1.e20,11.0d0/                         

      data htab25/ 14400.0d0, 1.4d0 , 21600.0d0, 3.20d0,
     &             28800.0d0, 5.5d0 , 36000.0d0, 6.40d0,
     &             54000.0d0, 6.8d0 , 72000.0d0, 7.20d0,
     &            187500.0d0, 7.6d0 ,262500.0d0, 7.90d0,
     &            337500.0d0, 8.25d0,412500.0d0, 9.00d0,
     &            487500.0d0,10.00d0,    1.e20, 11.0d0/

c arrays for changing excise tax exemption amounts                              
       data fds23/ 15000d0,220d0,20000d0,200d0,25000d0, 170d0,
     &             30000d0,140d0,40000d0,110d0,    1d20,  0d0/
       data fdj23/ 15000d0,220d0,20000d0,200d0,25000d0, 170d0,
     &             30000d0,140d0,40000d0,110d0,50000d0,  90d0,
     &             60000d0, 70d0,   1d20,  0d0/

      dimension std(7,2021:last)
      data std/
     1 2200,4400,2200,3212,4400,2200,3212,
     2 2200,4400,2200,3212,4400,2200,3212,
     3 2200,4400,2200,3212,4400,2200,3212,
     4 4400,8800,4400,6424,8800,4400,6424,
     5 4400,8800,4400,6424,8800,4400,6424/

      rt=0.                                                                     
      mst = int(d(2))                                                        
c N-11 gives surviving spouses joint rates and deduction limits.
      mrate=mst
      if(mst.eq.4) mrate=mstsurv(mst)
      joint=mst.eq.2.or.(mst.eq.4.and.mrate.eq.5)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      reduce = 0.                                                               
c     AGI                                                                       
c Hawaii does not tax Social Security Benefits and                              
c some kinds of pensions taxed federally                                        
      agi = c(2) - c(79)                                    
c HRS 235-2.4(cc)
      iyear=int(d(101))+int(extnd(79))
      flate=1d0
      if(iyear.gt.law) then
         if(int(extnd(21)).gt.1) iyear=int(extnd(21))
         flate=xndxa(iyear)/xndxa(law)
      endif
      agi=agi+(old461(d,law,1d0)-c(226))
c Leave out the two-earner deduction of a federal year 1982-86.
      if(in(int(d(101)),1982,1986)) agi=agi+c(32)
c (02.23.2017 change) Pensions are not taxable in HI 
c only non-contrib pensions
       if(extnd(30).eq.1)agi = agi-d(72)-d(20)

c EXEMPTIONS                    
      exemp=(d(7)+d(8)+d(9))*1144                                  
      exema = exemp          

c disability exemption is exclusive of other exemptions                         
      n10 = int(d(10))                                                       
      n9 = int(d(9))                                                         
      if(n10.gt.0.) then                                                        
        exemp=7000.*d(10)                                                    
        if(n10.eq.1.and.n9.eq.2)exemp=9080.                                     
        if(n10.eq.1.and.n9.eq.1)exemp=8040.                                     
      endif                                                                     
      if(d(105).gt.0.d0) exemp = 0.d0                                        

c DEDUCTIONS                                                                    
      stded=std(mrate,law)
      if(d(105).gt.0d0) stded=hidepstd(d,c,stded,law)

      fedagi=hifagi(d,c,law)
      phfagi=filing(mrate,100000.,200000.,150000.,100000.)
      xitded=max(0d0,hiitems(d,c,fedagi.ge.phfagi)
     &           +higift(d,c,law,agi))
c N-11 Worksheet A-1 uses Hawaii AGI. Subtract the federal
c Schedule A medical amount in c(30) before adding Hawaii's.
      if(int(d(4)).ne.2.or.sep.ne.2) then
         edical = d(47)+d(48)+d(49)
         xitded = max(0d0,xitded-c(230)
     &      +max(0d0,edical-.075d0*max(0d0,agi)))
      endif

      hiphas=166800
      if(agi.gt.hiphas/sep) then                                
         reduce = min(.8*xitded,.03*(agi-hiphas/sep))                           
         xitded = xitded-reduce
      endif       
      deduc=max(xitded,stded)
      taxinc=max(0.0d0,agi - exemp - deduc)
      if(mrate.eq.4.or.mrate.eq.7) then
         if(law.le.2024) then  
              call hilook(htab18,taxinc,12,statax,rt,d,law,joint,.true.)
         elseif(law.ge.2025) then                                                               
              call hilook(htab25,taxinc,12,statax,rt,d,law,joint,.true.)
         endif         
      elseif(mrate.ne.4.and.mrate.ne.7) then
         taxy = taxinc                                                      
         if(joint)taxy=taxinc/2
         if(law.le.2024)then                                                
              call hilook(stab18,taxy,12,statax,rt,d,law,joint,.false.)
         elseif(law.ge.2025) then            
              call hilook(stab25,taxy,12,statax,rt,d,law,joint,.false.)
         endif                                                              
         if(joint)statax=statax*2.
      endif     
c Net the gains included in AGI.
      altcg=d(70)+min(0d0,d(68))
c N-11 capital gains worksheet uses status even with no exemption.
      brack=filing(mrate,24000.,48000.,36000.,24000.)
      if(altcg.gt.0d0.and.taxinc.gt.brack) then
c Keep the bracket on actual taxable income for v41.
           regrt=rt
c non-gain taxable income                                                       
           taxyng=max(brack,max(0d0,taxinc-altcg))
           taxycg=max(0d0,taxinc-taxyng)
c The Hawaii capital gains tax on real estate is 7.25%                          
           if (mrate.eq.4.or.mrate.eq.7) then
             if(law.le.2024)then                                                
              call hilook(htab18,taxyng,12,statng,rt,d,law,joint,.true.)
             elseif(law.ge.2025) then 
              call hilook(htab25,taxyng,12,statng,rt,d,law,joint,.true.)
             endif                                                              
           elseif(mrate.ne.4.and.mrate.ne.7) then
             taxy = taxyng                                                      
             if(joint)taxy=taxyng/2
             if(law.le.2024) then                                           
              call hilook(stab18,taxy,12,statng,rt,d,law,joint,.false.)
             else            
              call hilook(stab25,taxy,12,statng,rt,d,law,joint,.false.)
             endif                                                              
             if(joint)statng=statng*2.
           endif                                                                
           statcg = taxycg * .0725                                              
           statax = min(statax,statng + statcg) 
           rt=regrt
      endif                                                                     
      taxbc = statax

c CREDITS                                                                     
c Schedule X lines 22-25 use Hawaii's higher expense limit.
      cexp=min(c(254),10000d0*min(2,ndeplt(13,d)))
c HRS 235-55.6(a)(2): each step ends "not over" its limit. Compare
c whole cents, without the $.001 that the CLI adds to dividends.
      cents=wcent(agi-agimill(int(d(101))),d)
      if(cents.le.25.d3) then
         crate = 0.25d0
      else if(cents.le.50.d3) then
         steps = ceiling((cents-25.d3)/5.d3)
         crate = 0.25d0 - steps*0.01d0
      else
         crate = 0.15d0
      endif
      chcr = crate*cexp
c HRS 235-55.6(a)(1), Form N-11 line 30.
      if(sep.eq.2.or.d(105).gt.0d0) chcr=0d0
      rcred=0.                                                                  
      xnum=d(7)+d(8)+d(9)                                              
      if(hirentok(d,c,law,agi,flate,0d0)) rcred=50*xnum

c N-311 lines 4-9. Separate filers use the married steps even
c without children. Assume the other spouse files with zero AGI.
      if(d(105).gt.0d0) then
         exc=0d0
      elseif(sep.eq.2) then
         exc=(d(7)+d(8))*tablk(fdj23,8,fedagi,d)
      elseif(mst.eq.1) then
         exc=(d(7)+d(8))*tablk3(fds23,6,fedagi,d)
      else
         exc=(d(7)+d(8))*tablk3(fdj23,8,fedagi,d)
      endif
               
      earncr = 0.d0                                                            
      if(law.le.2022) then                                      
        earncr =  .2d0*c(59)                                               
        earncr = min(earncr,max(0.d0,statax))
      else 
        earncr=.4*c(59)
      endif
      gcred=exc
      credref = exc+rcred+chcr
      statax = statax-credref
c 2018-2022 a new nonrefundable EITC equal to 20% of fed EITC                   
      credit = credref + earncr             
      statax = statax - earncr                                                  
c      rebate=rebatef(rebate,law,2021,2022)
c      statax=statax-rebate
      return                                                                    
      end                                                                       
