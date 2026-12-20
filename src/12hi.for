      subroutine hitax77(d,c, statax,law) 
c stded for 2024 from str 12jun2024,xmp,rtab guessed
      implicit double precision (A-H,O-Z)               
      parameter(last=2025,las=1)                        
      integer sep                                                               
      logical in,hirentok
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
      dimension fds23(2,6),fdj23(2,8)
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
      data stab87/  1000.0d0, 2.23d0,  2000.0d0, 4.25d0,                        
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
       data fds23/ 15000d0,220d0,20000d0,200d0,25000d0, 170d0,
     &             30000d0,140d0,40000d0,110d0,    1d20,  0d0/
       data fdj23/ 15000d0,220d0,20000d0,200d0,25000d0, 170d0,
     &             30000d0,140d0,40000d0,110d0,50000d0,  90d0,
     &             60000d0, 70d0,   1d20,  0d0/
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
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      reduce = 0.                                                               
c     AGI                                                                       
c Hawaii does not tax Social Security Benefits and                              
c some kinds of pensions taxed federally                                        
      agi = c(2) - c(79)                                    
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
      exema = exemp          
c 2009-2015 personal exemption phaseout                                         
      if(law.ge.2009.and.law.le.2015) then                                      
        phex = 119963.                                                          
        if(mst.eq.1) then                                                       
          phex = phex                                                           
        else if(mst.eq.4.or.mst.eq.7) then                                      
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
      if(d(105).gt.0.d0) exemp = 0.d0                                        
c DEDUCTIONS                                                                    
      stded=std(law,mst)
      if(law.eq.1980) stded=min(max(0.0d0,.1*agi),stded)                        
      if(law.le.1984.and.law.ge.1983) stded=stded                               
     & + (d(58)+d(59))*.25         
      if(law.eq.1985) stded=stded + (d(58)+d(59))*.5                      
      if(law.eq.1986) stded=stded + d(58)+d(59)
      if(law.ge.2018.and.d(105).gt.0d0) stded=hidepstd(d,c,stded)

c For tax years beginning after 1986, the zero bracket amount                   
c has been replaced by the standard deduction                                   
      xitded = c(30)
      if(law.eq.2020) xitded=max(0d0,xitded-c(235))
      if(law.ge.2018) then
c        state income tax deduction is NOT capped as under federal TCJA
         overcap = max(0.d0, d(50)+d(51)-10.d3/sep)
         xitded = xitded + overcap
      endif
c 2011+ you can claim State (and Local General Sales Taxes) deduction           
c if your Federal AGI is less than $100,000(single or separately;               
c or less than $150,000 (head of household);                                    
c or less than $200,000 (married filing jointly or a qualifying widow(er).)     
      if(law.ge.2013) then                                                      
        if(mst.eq.4.or.mst.eq.7) then                                           
           phfagi = 150000.                                                     
        else if(mst.eq.1.or.sep.eq.2) then                                      
           phfagi = 100000.                                                     
        else                                                                    
           phfagi = 200000.                                                     
        endif                                                                   
        sttax = d(50)                                                        
        if(law.le.2013) sttax = max(sttax,d(52))                             
        if(c(2).gt.phfagi) xitded = max(0.d0,xitded - sttax)               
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
c Act 97 (2011) sec. 3 and Act 256 (2013) sec. 1.
c https://files.hawaii.gov/tax/news/announce/ann11-20.pdf
c https://files.hawaii.gov/tax/news/announce/ann13-22.pdf
c N-11 Total Itemized Deductions Worksheet, p. 38, lines 12-21.
c https://taxsim.nber.org/historical_state_tax_forms/HI/2015/n11ins.pdf
c Dependents file as single even with no personal exemption.
         phas92=filing(mst,100000.,200000.,150000.,100000.)
         cap=filing(mst,25000.,50000.,37500.,25000.)
c Test inclusive federal AGI limits without the dividend marker.
         agitol=childtol(d,c,law,.false.,0d0)
         if(cleanfagi(d,c)-phas92.ge.-agitol) xitded=min(cap,xitded)
      endif
      if(law.le.1986.and.law.ge.1982) then                                      
           xitded=max(0.0d0,max(0.0d0,c(30)-std(law,mst)))                 
           stded =max(0.0d0,stded -std(law,mst))                                
      endif
c For years before 1987 std(law,mst) is the zero bracket amount                 
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc=max(xitded,stded)  
c N-11 allows an extra cash deduction only for 2021.
      cashded=0d0
      if(stded.gt.xitded.and.law.eq.2021) then
         casmax=300d0
         if(mst.eq.2) casmax=600d0
         cashded=min(casmax,d(58))
         agi=agi-cashded
      endif
      taxinc=max(0.0d0,agi - exemp - deduc)
      if (mst.eq.4.or.mst.eq.7) then                                            
             if(law.le.1986)then                                                
              call look(htab77,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)         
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
              call look(htab07,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2009.and.law.le.2015) then                           
              call look(htab09,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)         
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call look(htab16,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)          
             elseif(in(law,2018,2024)) then                                           
              call look(htab18,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)         
             elseif(law.ge.2025) then                                                               
              call look(htab25,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)
             endif         
      elseif(mst.ne.4.and.mst.ne.7) then                                        
             taxy = taxinc                                                      
             if(mst.eq.2)taxy=taxinc/2                                          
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
              call look(stab07,taxy,9,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2009.and.law.le.2015) then                           
              call look(stab09,taxy,12,n,statax,1.0d00,0.0d0,rt,d)           
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call look(stab16,taxy,9,n,statax,1.0d00,0.0d0,rt,d)            
             elseif(in(law,2018,2024)) then                                           
              call look(stab18,taxy,12,n,statax,1.0d00,0.0d0,rt,d)
             elseif(law.ge.2025) then            
              call look(stab25,taxy,12,n,statax,1.0d00,0.0d0,rt,d)
             endif                                                              
             if(mst.eq.2)statax=statax*2.                                    
      endif     
      altcg=min(d(70),d(68)+d(70))                     
      if(altcg.gt.0) then                                        
           if (mst.eq.4.or.mst.eq.7) then                                       
              brack = 36000.                                                    
           else                                                                 
              brack = 24000. * d(7)                                          
           endif                                                                
c non-gain taxable income                                                       
           taxyng=max(brack,max(0d0,taxinc-altcg))
           taxycg=max(0d0,taxinc-taxyng)
c The Hawaii capital gains tax on real estate is 7.25%                          
           if (mst.eq.4.or.mst.eq.7) then                                       
             if(law.le.1986)then                                                
              call look(htab77,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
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
              call look(htab07,taxyng,9,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(law.ge.2009.and.law.le.2015) then                           
              call look(htab09,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call look(htab16,taxyng,9,n,statng,1.0d00,0.0d0,rt,d)          
             elseif(in(law,2018,2024)) then                                           
              call look(htab18,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
             elseif(law.ge.2025) then 
              call look(htab25,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
             endif                                                              
           elseif(mst.ne.4.and.mst.ne.7) then                                   
             taxy = taxyng                                                      
             if(mst.eq.2)taxy=taxyng/2                                          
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
              call look(stab07,taxy,9,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(law.ge.2009.and.law.le.2015) then                           
              call look(stab09,taxy,12,n,statng,1.0d00,0.0d0,rt,d)           
             elseif(law.eq.2016.or.law.eq.2017) then                            
              call look(stab16,taxy,9,n,statng,1.0d00,0.0d0,rt,d)            
             elseif(in(law,2018,2024)) then                                           
              call look(stab18,taxy,12,n,statng,1.0d00,0.0d0,rt,d)
             elseif(law.ge.2025) then            
              call look(stab25,taxy,12,n,statng,1.0d00,0.0d0,rt,d)           
             endif                                                              
             if(mst.eq.2)statng=statng*2.        
           endif                                                                
           statcg = taxycg * .0725                                              
           statax = min(statax,statng + statcg) 
      endif                                                                     
      taxbc = statax
c   CREDITS                                                                     
c Child care credit                                                             
      if(law.le.2023) then 
         cexp = min(d(64),2400.d0*min(2,ndepcare(d)))
      else
         cexp=min(d(64),10000d0*ndeplt(13,d))
      endif
      if(mst.eq.2) cexp = min(cexp,c(205),c(206))
      if(mst.ne.2) cexp = min(cexp,c(205))
      if(law.le.1989) then
         crate=.01*max(10.0d0,15.-max((agi-21000.)/2000.,0.0d0))
      else if(law.ge.1990.and.law.le.2015) then
         crate=.01*max(15.0d0,25.-max((agi-22000.)/2000.,0.0d0))
      else if(law.ge.2016) then
         if(agi.le.25.d3) then
            crate = 0.25d0
         else if(agi.le.50.d3) then
            steps = ceiling((agi-25.d3)/5.d3)
            crate = 0.25d0 - steps*0.01d0
         else
            crate = 0.15d0
         endif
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
c A General Income Tax Credit for 2007 based on                                 
c the taxpayer's filing status and amount of federal agi                        
      if(law.eq.2007) then                                                      
        if(mst.eq.4.or.mst.eq.7)  then                                          
c inna made linear function for the table in instructions                       
           if(c(2).lt.60000) gencr = 140.-70.*c(2)/60000.             
        else if(mst.eq.2.or.mst.eq.5) then                                      
           if(c(2).lt.60000) gencr = 160.-90.*c(2)/60000.             
        else                                                                    
           if(c(2).lt.30000) gencr = 65.-25.*c(2)/30000.              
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
c HRS 235-55.5(b), 235-55.7(c). The excise tables have the
c same exclusive upper bounds, ending at the renter cutoff.
c Use the exact edge as the lookup key only on a numerical tie.
      cragi=agi
      if(in(law,1978,1981)) then
         crscale=c(166)
c Option 30 subtracts pensions even if masked federally.
         if(extnd(30).eq.1) then
            if(int(extnd(49)).eq.20) crscale=crscale+abs(d(20))
            if(int(extnd(49)).eq.72) crscale=crscale+abs(d(72))
         endif
         crtol=64d0*epsilon(1d0)*crscale
         do i=1,11
            if(abs(agi-ex77(1,i)).le.crtol) cragi=ex77(1,i)
         enddo
      endif
c renters credit 30% of fed credit (1990)                                       
c      rcred=rcred*max(d(9),1.0d0)                                            
c The Excise Credit  is repealed in 1995                                        
      exc=0.                                                                    
      if(law.le.1979)then                                                       
          exc=tablki(ex77,12,cragi,d)*max(d(9),1.0d0)*d(7)
      else if(law.ge.1980.and.law.le.1987) then                                 
          exc=tablki(ex80,12,cragi,d)*max(d(9),1.0d0)*d(7)
      elseif(law.ge.1988.and.law.le.1994) then                                  
          exc=tablki(ex88,8,agi,d)*max(d(9),1.0d0)*d(7)                
      endif

c The Food Tax Credit is no longer available since 1999                         
      foodcr = 0.                                                               
      if(law.le.1998) foodcr=food(law)*(d(7)+d(8))                        
c Low income refundable tax credit is provided                                  
c taxpayers with AGI=< $20k  in 1999                                            
      lowcr = 0.                                                                
      if(law.ge.1999.and.law.le.2007) then                                      
         if(agi.lt.10000) lowcr = (d(7)+d(8))*35                          
         if(agi.ge.10000.and.agi.lt.15000) lowcr = (d(7)+d(8))*25         
         if(agi.ge.15000.and.agi.le.20000) lowcr = (d(7)+d(8))*10         
      endif                                                                     
      fedagi = max(0.0d0,c(2))
      if(law.ge.2008.and.law.le.2015) then                                      
c Refundable Food/Excise Credit in 2008
        exc = (d(8)+d(7))*tablki(food08,8,fedagi,d)                    
      elseif(in(law,2016,2022)) then                                                  
c N-311 lines 4-7 use the married table and combined federal AGI.
c Assume the other spouse files separately with zero AGI.
        if(mst.eq.6.and.d(8).gt.0) then
            exc = (d(8)+d(7))*tablk(fd16,8,fedagi,d)
        elseif(mst.ne.1) then
            exc = (d(8)+d(7))*tablki(fd16,8,fedagi,d)
        else                                                                    
            exc = (d(8)+d(7))*tablki(fds16,6,fedagi,d)                 
        endif 
      elseif(law.ge.2023) then 
        if(mst.eq.6.and.d(8).gt.0) then
            exc = (d(8)+d(7))*tablk(fdj23,8,fedagi,d)
        elseif(mst.ne.1) then
            exc = (d(8)+d(7))*tablki(fdj23,8,fedagi,d)                  
        else        
            exc = (d(8)+d(7))*tablki(fds23,6,fedagi,d)                 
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
      credref = gcred+rcred+chcr+earncr
c No nonrefundable credits on this path
      credno = 0d0
      statax=statax-credref
      
      statax = max(statax,statax-credno)
      credit = credref + credno             
      if(law.ge.2021.and.d(105).eq.0d0) then
         rebate=0d0
         agitol=childtol(d,c,law,.false.,0d0)
         fagi=cleanfagi(d,c)
         if(fagi-d(7)*100000.d0.lt.-agitol) then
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

      double precision function hidepstd(d,c,full)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
c HRS 235-2.4(a)(3), N-11 line 23 (2018-2025). Count wages and
c signed business income less half the SE tax. Before 2021 c(37)
c includes nonprop, which can be a deductible IRA contribution.
      semp=d(17)+d(211)+d(214)+d(212)+d(215)
      earned=d(11)+semp-.5d0*c(175)
      hidepstd=min(full,max(500d0,earned))
      return
      end

      logical function hirentok(d,c,law,agi,flate,cashded)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c HRS 235-55.7(b)-(c) excludes dependents and requires rent
c over $1,000. Keep the earlier inclusive rent test.
      hirentok=.false.
      if(law.ge.2018) then
         if(d(105).ne.0d0.or.d(160).le.1000d0) return
      else
         if(d(160).lt.1000d0) return
      endif

c Subtracting c(79) already cancels the SS phase-in shift.
c Only the dividend marker remains, in state-year dollars.
c eicdiv returns zero for PUF data and option 49 = 12.
c Use the federal year even when option 79 shifts Hawaii law.
      iyear=int(d(101))
      hagi=agi
      if(iyear.gt.1986.and.iyear.ne.2001.and.iyear.ne.2002)
     &   hagi=agi-eicdiv()/flate

c Include the 2021 cash deduction. For Hawaii's Form 461, add
c the disallowed loss to the allowed loss counted by childtol.
      extra=abs(cashded)
      if(law.ge.2018) extra=extra+abs(c(226))
c Option 49 masks federal inputs that Hawaii uses after nlaw
c restores them. Unmasked pensions and UI are already counted.
      i49=int(extnd(49))
      if(extnd(30).eq.1d0.and.(i49.eq.20.or.i49.eq.72))
     &   extra=extra+abs(d(i49))
      if((law.eq.2020.or.law.eq.2021).and.i49.eq.82)
     &   extra=extra+abs(d(82))
      if(iyear.le.1986) then
c The law79 scale omits UI before 1979. A shifted state year
c can still use it on Form 461 or directly in Hawaii AGI.
         if(iyear.lt.1979.and.law.ge.2018.and.i49.ne.82)
     &      extra=extra+abs(d(82))
         agitol=64d0*epsilon(1d0)*(c(166)+extra)
      else
         agitol=childtol(d,c,law,.false.,extra)
      endif
      if(law.le.1988) then
         hirentok=hagi-20000.d0.lt.-agitol
      else
         hirentok=hagi-30000.d0.lt.-agitol
      endif
      end

      subroutine hitax23(d,c, statax,law) 
c stded for 2024 from str 12jun2024,xmp,rtab guessed
      implicit double precision (A-H,O-Z)               
      parameter(last=2025,las=1)                        
      integer sep                                                               
      logical in,hirentok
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
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      reduce = 0.                                                               
c     AGI                                                                       
c Hawaii does not tax Social Security Benefits and                              
c some kinds of pensions taxed federally                                        
      agi = c(2) - c(79)                                    
c HRS 235-2.4(cc). Project business income to N-11 dollars.
      iyear=int(d(101))+int(extnd(79))
      flate=1d0
      if(iyear.gt.law) then
         if(int(extnd(21)).gt.1) iyear=int(extnd(21))
         flate=xndxa(iyear)/xndxa(law)
      endif
      agi=agi+(old461(d,law,flate)-c(226))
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
      stded=std(mst,law)
      if(d(105).gt.0d0) stded=hidepstd(d,c,stded)

      xitded = c(30)+c(201)
      if(mst.eq.4.or.mst.eq.7) then                                           
         phfagi = 150000.                                                     
      else if(mst.eq.1.or.sep.eq.2) then                                      
         phfagi = 100000.                                                     
      else                                                                    
         phfagi = 200000.                                                     
      endif                                                                   
      sttax = d(50)                                                        
      if(c(2).gt.phfagi) xitded = max(0.d0,xitded - sttax)               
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
      if(mst.eq.4.or.mst.eq.7) then
         if(law.le.2024) then  
            call look(htab18,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)         
         elseif(law.ge.2025) then                                                               
            call look(htab25,taxinc,12,n,statax,1.0d00,0.0d0,rt,d)
         endif         
      elseif(mst.ne.4.and.mst.ne.7) then                                        
         taxy = taxinc                                                      
         if(mst.eq.2)taxy=taxinc/2                                          
         if(law.le.2024)then                                                
            call look(stab18,taxy,12,n,statax,1.0d00,0.0d0,rt,d)
         elseif(law.ge.2025) then            
            call look(stab25,taxy,12,n,statax,1.0d00,0.0d0,rt,d)
         endif                                                              
         if(mst.eq.2)statax=statax*2.                                    
      endif     
      altcg=min(d(70),d(68)+d(70))                     
      if(altcg.gt.0) then                                        
           if (mst.eq.4.or.mst.eq.7) then                                       
              brack = 36000.                                                    
           else                                                                 
              brack = 24000. * d(7)                                          
           endif                                                                
c non-gain taxable income                                                       
           taxyng=max(brack,max(0d0,taxinc-altcg))
           taxycg=max(0d0,taxinc-taxyng)
c The Hawaii capital gains tax on real estate is 7.25%                          
           if (mst.eq.4.or.mst.eq.7) then                                       
             if(law.le.2024)then                                                
              call look(htab18,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
             elseif(law.ge.2025) then 
              call look(htab25,taxyng,12,n,statng,1.0d00,0.0d0,rt,d)         
             endif                                                              
           elseif(mst.ne.4.and.mst.ne.7) then                                   
             taxy = taxyng                                                      
             if(mst.eq.2)taxy=taxyng/2                                          
             if(law.le.2024) then                                           
                call look(stab18,taxy,12,n,statng,1d0,0d0,rt,d)
             else            
                call look(stab25,taxy,12,n,statng,1d0,0d0,rt,d)           
             endif                                                              
             if(mst.eq.2)statng=statng*2.        
           endif                                                                
           statcg = taxycg * .0725                                              
           statax = min(statax,statng + statcg) 
      endif                                                                     
      taxbc = statax

c CREDITS                                                                     
c Child care credit                                                             
      if(law.le.2022) then 
         cexp = min(d(64),2400.d0*ndeplt(13,d))
      else
         cexp=min(d(64),10000d0*min(2,ndeplt(13,d)))
      endif
      if(mst.eq.2) cexp = min(cexp,c(205),c(206))
      if(mst.ne.2) cexp = min(cexp,c(205))
      if(agi.le.25.d3+.1) then
         crate = 0.25d0
      else if(agi.le.50.d3) then
         steps = ceiling((agi-25.d3)/5.d3)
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

      fedagi = max(0.0d0,c(2)) 
      if(law.ge.2023) then 
c N-311 lines 4-7. The other spouse files separately with zero AGI.
        if(mst.eq.6.and.d(8).gt.0) then
            exc = (d(8)+d(7))*tablk(fdj23,8,fedagi,d)
        elseif(mst.ne.1) then
            exc = (d(8)+d(7))*tablki(fdj23,8,fedagi,d)                  
        else        
            exc = (d(8)+d(7))*tablki(fds23,6,fedagi,d)                 
        endif 
      else
        exc=0
      endif     
c A dependent cannot claim the N-311 credit.
      if(d(105).gt.0.d0) then                                                
        exc = 0.d0                                                              
        foodcr = 0.d0                                                           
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
