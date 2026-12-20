      subroutine witax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      real inrst                                                                
      integer sep                                                               
      logical in
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      common/mtrstep/fdiff,mtr
      double precision rise94(3),fall94(3)
      double precision hc(255),pay(255)
      logical recalcse,dup89,roundh,wihage
      double precision hd(255),htol,ptol,stol,seded(2)
      parameter (errfac=64.d0*epsilon(1.d0))
      dimension d(255),c(255)                                           
c     tab names denote /S ingle or M arried/,/# of people over 65/,             
c       and the /year/                                                          
      double precision s077(8,11),s177(5,14)                                    
      double precision m077(9,17),m177(5,21),m277(9,25)
      dimension s079(3,10),s179(3,14)
      double precision m079(3,12),m179(3,15),m279(3,19),lowinc                  
      dimension dept77(2,7), dept79(2,9), aif(1979:1985),                       
     &chexp(2011:2021),tuiexp(1998:2022),aiftui(1998:2022)                      
      double precision ltg(1977:2022),iratax                                    
      dimension ex(2000:2022),exold(2000:2022),aif01(2001:2004)                 
c     real farmreg(2,9), farmsep(2,9)                                           
      dimension tabj87(2,3),tabp87(2,3),tabs87(2,3)                             
      dimension tabj98(2,3),tabp98(2,3),tabs98(2,3),aif98(1998:1999)            
      dimension tab77(2,15),tab79(2,8)                                          
      dimension tabj86(2,4),tabp86(2,4),tabs86(2,4)                             
      dimension tab(2,8)
      dimension tab00s(2,5), tab00j(2,5),tab00n(2,5)                            
      dimension tab01s(2,4), tab01j(2,5),tab01n(2,5)                            
      dimension tab05s(2,4), tab05j(2,4)                                        
      dimension tab06s(2,4), tab06j(2,4)                                        
      dimension tab07s(2,6), tab07j(2,6)                                        
      dimension tab08s(2,5), tab08j(2,5)                                        
      dimension tab09s(2,5), tab09j(2,5)                                        
      dimension tab13s(2,4), tab13j(2,4)                                        
      dimension tab14s(2,4), tab14j(2,4),aif14(2014:2018)                       
      dimension tab19s(2,4), tab19j(2,4)                                        
      dimension tab20s(2,4), tab20j(2,4)                                        
      dimension tab21s(2,4), tab21j(2,4)                                        
      dimension tab22s(2,4), tab22j(2,4)                                        
                                                                                
                                                                                
      dimension reach(1979:2022), teach(1979:2022), rmax(1979:2022)             
      dimension aifst(2000:2022),alms(1987:2018),almm(1987:2018),               
     &almphs(1987:2018),almphm(1987:2018)             
c Wisconsin Schedule EICW, 1993 Act 16, sec. 71.07(9e).
      data rise94/.0115d0,.0625d0,.1875d0/
      data fall94/.0082d0,.0447d0,.134d0/
c Tuiexp,aiftui from Tuition Expense Worksheet (Form SB)
      data tuiexp/7*3000.0d0,4244.0d0,4536.0d0,4843.0d0,5114.0d0,               
     & 2*6000.0d0,6185.0d0,6543.0d0,6943.0d0,6940.0d0,2*6943.0d0,               
     &   6958.0d0,2*6974.d0,6972.d0,6973.d0,6976.d0/                                    
      data aiftui/15*1.0d0,1.017d0,1.0324d0,1.05d0,1.052d0,1.0632d0,            
     &            1.0838d0,1.113d0, 1.1324d0, 1.1473d0,1.2076d0/ 
c max child care expense from Federal 2441                        
      data chexp/750.0d0,1500.0d0,2250.0d0,8*3000.0d0/                          
      data aif98/1.0d0,1.016d0/                                                 
      data aif14/1.0d0,1.017d0,1.019d0,1.03d0,1.05d0/                           
      data aif19/1.0d0/                                                         
c Standard deduction table                                                      
      data aifst/                                                               
     &       1.0d0, 1.03d0, 1.062d0, 1.082d0, 1.104d0, 1.134d0,                 
     &     1.175d0, 1.22d0, 1.244d0, 1.311d0, 1.292d0, 1.307d0,                 
     &     1.355d0, 1.37d0, 1.4d0  , 1.4236d0,1.d0,1.01d0,1.03d0,               
     &     1.058d0, 1.077d0,1.0905d0,1.148/                                           
      data aif01/ 1.d0, 1.0677d0,1.0867d0,1.1105d0/
c Exemptions (Form 1, line 10 in 2022)                             
      data ex   /600.d0,21*700.d0,700.d0/                                              
      data exold/200.d0,21*250.d0,250.d0/                                              
      data tab77/                                                               
     &     1000.0d0,  3.10d0,  2000.0d0,  3.40d0,  3000.0d0,  3.60d0,           
     &     4000.0d0,  4.80d0,  5000.0d0,  5.40d0,  6000.0d0,  5.90d0,           
     &     7000.0d0,  6.50d0,  8000.0d0,  7.60d0,  9000.0d0,  8.20d0,           
     &    10000.0d0,  8.80d0, 11000.0d0,  9.30d0, 12000.0d0,  9.90d0,           
     &    13000.0d0, 10.50d0, 14000.0d0, 11.10d0,     1.e20, 11.40d0/           
      data tab79/                                                               
     &     3000.0d0,  3.40d0,  6000.0d0,  5.20d0,  9000.0d0,  7.00d0,           
     &    12000.0d0,  8.20d0, 15000.0d0,  8.70d0, 20000.0d0,  9.10d0,           
     &    40000.0d0,  9.50d0,     1.e20, 10.00d0/                               
      data   tab/                                                               
     &0.d0,3.4d0,0.d0,5.2d0,0.d0,7.0d0,0.d0,8.2d0,0.d0,8.7d0,0.d0,9.1d0,        
     &0.d0,9.5d0,0.d0,10.d0/                                                    
      data tabj86/                                                              
     &    10000.0d0,  5.00d0, 20000.0d0, 6.600d0, 40000.0d0,  7.50d0,           
     &        1.e20,  7.90d0/                                                   
      data tabp86/                                                              
     &     5000.0d0,  5.00d0, 10000.0d0, 6.600d0, 20000.0d0,   7.50d0,          
     &        1.e20,  7.90d0/                                                   
      data tabs86/                                                              
     &     7500.0d0,  5.00d0, 15000.0d0, 6.600d0, 30000.0d0,   7.50d0,          
     &        1.e20,  7.90d0/                                                   
      data tabj87/                                                              
     &    10000.0d0,  4.90d0, 20000.0d0, 6.550d0,  1.e20, 6.930d0/              
      data tabp87/                                                              
     &     5000.0d0,  4.90d0, 10000.0d0, 6.550d0,  1.e20, 6.930d0/              
      data tabs87/                                                              
     &     7500.0d0,  4.90d0, 15000.0d0, 6.550d0,  1.e20, 6.930d0/              
      data tabj98/                                                              
     &    10000.0d0,  4.77d0, 20000.0d0, 6.370d0,  1.e20, 6.770d0/              
      data tabp98/                                                              
     &     5000.0d0,  4.77d0, 10000.0d0, 6.370d0,  1.e20, 6.770d0/              
      data tabs98/                                                              
     &     7500.0d0,  4.77d0, 15000.0d0, 6.370d0,  1.e20, 6.770d0/              
      data tab00s/                                                              
     &     5000.0d0,  4.73d0,  8000.0d0, 4.90d0 ,  16000.0d0,6.350d0,           
     &   116891.0d0,  6.55d0,     1.e20, 6.75d0/                                
      data tab00j/                                                              
     &     5000.0d0,  4.73d0, 11000.0d0, 4.85d0 ,  21000.0d0,6.350d0,           
     &   155851.0d0,  6.55d0,     1.e20, 6.75d0/                                
      data tab00n/                                                              
     &     5000.0d0,  4.73d0,  6000.0d0, 5.90d0 ,  11000.0d0,6.350d0,           
     &    77925.5d0,  6.55d0,     1.e20, 6.75d0/                                
      data tab01s/                                                              
     &     8000.0d0,  4.60d0, 16000.0d0, 6.20d0 , 116330.0d0, 6.50d0,           
     &        1.e20,  6.75d0/                                                   
      data tab01j/                                                              
     &    10000.0d0,  4.60d0, 11000.0d0, 5.10d0 ,  22000.0d0, 6.20d0,           
     &   155100.0d0,  6.50d0,     1.e20, 6.75d0/                                
      data tab01n/                                                              
     &     5000.0d0,  4.60d0,  6000.0d0, 5.70d0 , 11000.0d0,  6.20d0,           
     &    77550.0d0,  6.50d0,     1.e20, 6.75d0/                                
      data tab05s/                                                              
     &     8000.0d0,  4.60d0, 18000.0d0, 6.15d0, 132580.0d0,  6.50d0,           
     &        1.e20,  6.75d0/                                                   
      data tab05j/                                                              
     &    12000.0d0,  4.60d0, 24000.0d0, 6.15d0, 176770.0d0,  6.50d0,           
     &        1.e20,  6.75d0/                                                   
c                                                                               
      data tab06s/                                                              
     &     9000.0d0, 4.60d0, 19000.0d0, 6.150d0, 137410.0d0,  6.50d0,           
     &        1.e20, 6.75d0/                                                    
      data tab06j/                                                              
     &    12000.0d0, 4.60d0, 24000.0d0, 6.150d0, 183210.0d0,  6.50d0,           
     &        1.e20, 6.75d0/                                                    
c                                                                               
      data tab07s/1000.d0,4.4d0,9000.d0,4.6d0,11000.d0,5.3d0,                   
     &    19000.d0, 6.15d0,142650.d0, 6.5d0,    1.e20,6.75d0/                   
      data tab07j/1000.d0,4.4d0,12000.d0,4.6d0,13000.d0,5.3d0,                  
     &    25000.0d0, 6.15d0,190210.0d0, 6.50d0, 1.e20, 6.75d0/                  
c                                                                               
      data tab08s/                                                              
     &     1000.0d0, 4.40d0, 10000.0d0, 4.60d0 ,  19000.0d0, 6.150d0,           
     &   145460.0d0, 6.50d0,     1.e20, 6.75d0/                                 
      data tab08j/                                                              
     &     1000.0d0, 4.40d0, 13000.0d0, 4.60d0 ,  27000.0d0, 6.150d0,           
     &   193950.0d0, 6.50d0,     1.e20, 6.75d0/                                 
      data tab09s/                                                              
     &    10220.0d0, 4.60d0, 20440.0d0, 6.150d0, 153280.0d0, 6.50d0,            
     &   225000.0d0, 6.75d0,     1.e20, 7.750d0/                                
      data tab09j/                                                              
     &    13300.0d0, 4.60d0, 27000.0d0, 6.150d0, 199300.0d0, 6.50d0,            
     &   292500.0d0, 6.75d0,     1.e20, 7.750d0/                                
      data tab13s/                                                              
     &    10750.0d0, 4.40d0, 21490.0d0, 5.840d0, 236600.0d0, 6.27d0,            
     &        1.e20, 7.650d0/                                                   
      data tab13j/                                                              
     &    14330.0d0, 4.40d0, 28650.0d0, 5.840d0, 315460.0d0, 6.27d0,            
     &        1.e20, 7.650d0/                                                   
      data tab14s/                                                              
     &    10910.0d0, 4.0d0, 21820.0d0, 5.840d0, 240190.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab14j/                                                              
     &    14540.0d0, 4.0d0, 29090.0d0, 5.840d0, 320250.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab19s/                                                              
     &    11760.0d0, 3.86d0,23520.0d0, 5.040d0, 258950.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab19j/                                                              
     &    15680.0d0, 3.86d0,31360.0d0, 5.040d0, 345270.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab20s/                                                              
     &    11970.0d0, 3.54d0,23930.0d0, 4.650d0, 263480.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab20j/                                                              
     &    15960.0d0, 3.54d0,31910.0d0, 4.650d0, 351310.0d0, 6.27d0,             
     &        1.e20, 7.650d0/                                                   
      data tab21s/                                                              
     &    12120.0d0, 3.54d0,24250.0d0, 4.650d0, 266930.0d0, 5.3d0,              
     &        1.e20, 7.650d0/                                                   
      data tab21j/                                                              
     &    16160.0d0, 3.54d0,32330.0d0, 4.650d0, 355910.0d0, 5.3d0,              
     &        1.e20, 7.650d0/                                                   
      data tab22s/
     &12760.d0,3.54d0,25520.d0,4.65d0,280950d0,5.30d0,1.d20,7.65d0/
      data tab22j/
     &17010.d0,3.54d0,34030.d0,4.65d0,374600d0,5.30d0,1.d20,7.65d0/
                                                                              
c                                                                               
      data dept77/                                                              
     &    5000.0d0, 800.0d0, 6000.0d0, 700.0d0, 7000.0d0, 600.0d0,              
     &    8000.0d0, 500.0d0, 9000.0d0, 400.0d0, 9669.0d0, 300.0d0,              
     &       1.e20,   0.0d0/                                                    
      data dept79/                                                              
     &    5000.0d0, 800.0d0, 6000.0d0, 700.0d0, 7000.0d0, 600.0d0,              
     &    8000.0d0, 500.0d0, 9000.0d0, 400.0d0,10000.0d0, 300.0d0,              
     &   11000.0d0, 200.0d0,12000.0d0, 100.0d0,    1.e20,   0.0d0/              
      data s077/                                                                
     1 3200.0d0, 2600.0d0, 6*3200.0d0,                                          
     2 3300.0d0, 2500.0d0, 6*3300.0d0,                                          
     3 3400.0d0, 2200.0d0, 3000.0d0, 5*3400.0d0,                                
     4 3500.0d0, 1900.0d0, 2700.0d0, 5*3500.0d0,                                
     5 3600.0d0, 1550.0d0, 2350.0d0,   3150.0d0, 4*3600.0d0,                    
     6 5000.0d0, 1300.0d0, 2100.0d0,   2900.0d0,   3700.0d0, 4500.0d0,          
     & 2*5000.0d0,                                                              
     7 6000.0d0, 1300.0d0, 2000.0d0,   2700.0d0,   3400.0d0, 4100.0d0,          
     & 4800.0d0, 5500.0d0,                                                      
     8 7000.0d0, 1300.0d0, 1900.0d0,   2500.0d0,   3100.0d0, 3700.0d0,          
     & 4300.0d0, 4900.0d0,                                                      
     9 8000.0d0, 1300.0d0, 1800.0d0,   2300.0d0,   2800.0d0, 3300.0d0,          
     & 3800.0d0, 4300.0d0,                                                      
     & 8667.0d0, 1300.0d0, 1700.0d0,   2100.0d0,   2500.0d0, 2900.0d0,          
     & 3300.0d0, 3700.0d0,                                                      
     1    1.e20,7*-3000.0d0/                                                    
      data s177/  4200.0d0, 3450.0d0, 4200.0d0, 4200.0d0, 4200.0d0,             
     &            4300.0d0, 3350.0d0, 4150.0d0, 4300.0d0, 4300.0d0,             
     &            4400.0d0, 3000.0d0, 3800.0d0, 4400.0d0, 4400.0d0,             
     &            4500.0d0, 2650.0d0, 3450.0d0, 4250.0d0, 4500.0d0,             
     &            4600.0d0, 2350.0d0, 3150.0d0, 3950.0d0, 4600.0d0,             
     &            4700.0d0, 2050.0d0, 2850.0d0, 3650.0d0, 4450.0d0,             
     &            4800.0d0, 1700.0d0, 2500.0d0, 3300.0d0, 4100.0d0,             
     &            4900.0d0, 1500.0d0, 2300.0d0, 3100.0d0, 3900.0d0,             
     &            5000.0d0, 1300.0d0, 2100.0d0, 2900.0d0, 3700.0d0,             
     &            6000.0d0, 1300.0d0, 2000.0d0, 2700.0d0, 3400.0d0,             
     &            7000.0d0, 1300.0d0, 1900.0d0, 2500.0d0, 3100.0d0,             
     &            8000.0d0, 1300.0d0, 1800.0d0, 2300.0d0, 2800.0d0,             
     &            8667.0d0, 1300.0d0, 1700.0d0, 2100.0d0, 2500.0d0,             
     &               1.e20,-3000.0d0,-3000.0d0,-3000.0d0,-3000.0d0/             
      data m077/                                                                
     1 5200.0d0, 4000.0d0, 4700.0d0, 6*5200.0d0,                                
     2 5300.0d0, 3900.0d0, 4600.0d0, 6*5300.0d0,
     3 5400.0d0, 3600.0d0, 4300.0d0, 5000.0d0, 5*5400.0d0,
     4 5500.0d0, 3300.0d0, 4000.0d0, 4700.0d0, 5400.0d0, 4*5500.0d0,            
     5 5600.0d0, 3000.0d0, 3700.0d0, 4400.0d0, 5100.0d0, 4*5600.0d0,            
     6 5700.0d0, 2750.0d0, 3450.0d0, 4150.0d0, 4850.0d0, 5550.0d0,              
     & 3*5700.0d0,                                                              
     7 5800.0d0, 2500.0d0, 3200.0d0, 3900.0d0, 4600.0d0, 5300.0d0,              
     & 3*5800.0d0,                                                              
     8 5900.0d0, 2300.0d0, 3000.0d0, 3700.0d0, 4400.0d0, 5100.0d0,              
     & 5800.0d0, 2*5900.0d0,                                                    
     9 6000.0d0, 2100.0d0, 2800.0d0, 3500.0d0, 4200.0d0, 4900.0d0,              
     & 5600.0d0, 2*6000.0d0,                                                    
     & 6100.0d0, 1900.0d0, 2500.0d0, 3100.0d0, 3700.0d0, 4300.0d0,              
     & 4900.0d0, 5500.0d0, 6100.0d0,                                            
     1 6200.0d0, 1700.0d0, 2300.0d0, 2900.0d0, 3500.0d0, 4100.0d0,              
     & 4700.0d0, 5300.0d0, 5900.0d0,                                            
     2 6300.0d0, 1550.0d0, 2150.0d0, 2750.0d0, 3350.0d0, 3950.0d0,              
     & 4550.0d0, 5150.0d0, 5750.0d0,                                            
     3 6400.0d0, 1350.0d0, 1950.0d0, 2550.0d0, 3150.0d0, 3750.0d0,              
     & 4350.0d0, 4950.0d0, 5550.0d0,                                            
     4 7000.0d0, 1300.0d0, 1900.0d0, 2500.0d0, 3100.0d0, 3700.0d0,              
     & 4300.0d0, 4900.0d0, 5500.0d0,                                            
     5 8000.0d0, 1300.0d0, 1800.0d0, 2300.0d0, 2800.0d0, 3300.0d0,              
     & 3800.0d0, 4300.0d0, 4800.0d0,                                            
     6 8667.0d0, 1300.0d0, 1700.0d0, 2100.0d0, 2500.0d0, 2900.0d0,              
     & 3300.0d0, 3700.0d0, 4100.0d0,                                            
     7 1.e20,  8* -3000.0d0/                                                    
      data m177/  6200.0d0, 4800.0d0, 5400.0d0, 6000.0d0, 6200.0d0,             
     &            6300.0d0, 4750.0d0, 5350.0d0, 5950.0d0, 6300.0d0,             
     &            6400.0d0, 4450.0d0, 5050.0d0, 5650.0d0, 6250.0d0,             
     &            6500.0d0, 4150.0d0, 4750.0d0, 5350.0d0, 5950.0d0,             
     &            6600.0d0, 3850.0d0, 4450.0d0, 5050.0d0, 5650.0d0,             
     &            6700.0d0, 3600.0d0, 4200.0d0, 4800.0d0, 5400.0d0,             
     &            6800.0d0, 3350.0d0, 3950.0d0, 4550.0d0, 5150.0d0,             
     &            6900.0d0, 3150.0d0, 3750.0d0, 4350.0d0, 4950.0d0,             
     &            7000.0d0, 2950.0d0, 3550.0d0, 4150.0d0, 4750.0d0,             
     &            7100.0d0, 2800.0d0, 3300.0d0, 3800.0d0, 4300.0d0,             
     &            7200.0d0, 2600.0d0, 3100.0d0, 3600.0d0, 4100.0d0,             
     &            7300.0d0, 2450.0d0, 2950.0d0, 3450.0d0, 3950.0d0,             
     &            7400.0d0, 2250.0d0, 2750.0d0, 3250.0d0, 3750.0d0,             
     &            7500.0d0, 2100.0d0, 2600.0d0, 3100.0d0, 3600.0d0,             
     &            7600.0d0, 1950.0d0, 2450.0d0, 2950.0d0, 3450.0d0,             
     &            7700.0d0, 1750.0d0, 2250.0d0, 2750.0d0, 3250.0d0,             
     &            7800.0d0, 1600.0d0, 2100.0d0, 2600.0d0, 3100.0d0,             
     &            7900.0d0, 1450.0d0, 1950.0d0, 2450.0d0, 2950.0d0,             
     &            8000.0d0, 1300.0d0, 1800.0d0, 2300.0d0, 2800.0d0,             
     &            8677.0d0, 1300.0d0, 1700.0d0, 2100.0d0, 2500.0d0,             
     &            1.e20 ,4*-3000.0d0/                                           
c Figure 71.02(2)(gq)3.e steps every $100. Keep each intervening
c row so equality at a breakpoint selects the next $100 band.
       data m277/                                                               
     1 7300.0d0, 5600.0d0, 6100.0d0, 6600.0d0, 7100.0d0,4*7300.0d0,             
     & 7400.0d0, 5300.0d0, 5800.0d0, 6300.0d0, 6800.0d0, 7300.0d0,
     & 7800.0d0, 8300.0d0, 8800.0d0,
     2 7500.0d0, 4950.0d0, 5450.0d0, 5950.0d0, 6450.0d0,  6950.0d0,             
     & 7450.0d0, 7500.0d0, 7500.0d0,                                            
     & 7600.0d0, 4650.0d0, 5150.0d0, 5650.0d0, 6150.0d0, 6650.0d0,
     & 7150.0d0, 7650.0d0, 8150.0d0,
     3 7700.0d0, 4450.0d0, 4950.0d0, 5450.0d0, 5950.0d0,  6450.0d0,             
     & 6950.0d0, 7450.0d0, 7700.0d0,                                            
     & 7800.0d0, 4200.0d0, 4700.0d0, 5200.0d0, 5700.0d0, 6200.0d0,
     & 6700.0d0, 7200.0d0, 7700.0d0,
     4 7900.0d0, 4050.0d0, 4550.0d0, 5050.0d0, 5550.0d0,  6050.0d0,             
     & 6550.0d0, 7050.0d0, 7550.0d0,                                            
     & 8000.0d0, 3850.0d0, 4350.0d0, 4850.0d0, 5350.0d0, 5850.0d0,
     & 6350.0d0, 6850.0d0, 7350.0d0,
     5 8100.0d0, 3650.0d0, 4050.0d0, 4450.0d0, 4850.0d0,  5250.0d0,             
     & 5650.0d0, 6050.0d0, 6450.0d0,                                            
     & 8200.0d0, 3450.0d0, 3850.0d0, 4250.0d0, 4650.0d0, 5050.0d0,
     & 5450.0d0, 5850.0d0, 6250.0d0,
     6 8300.0d0, 3300.0d0, 3700.0d0, 4100.0d0, 4500.0d0,  4900.0d0,             
     & 5300.0d0, 5700.0d0, 6100.0d0,                                            
     & 8400.0d0, 3100.0d0, 3500.0d0, 3900.0d0, 4300.0d0, 4700.0d0,
     & 5100.0d0, 5500.0d0, 5900.0d0,
     7 8500.0d0, 2950.0d0, 3350.0d0, 3750.0d0, 4150.0d0,  4550.0d0,             
     & 4950.0d0, 5350.0d0, 5750.0d0,                                            
     & 8600.0d0, 2800.0d0, 3200.0d0, 3600.0d0, 4000.0d0, 4400.0d0,
     & 4800.0d0, 5200.0d0, 5600.0d0,
     8 8700.0d0, 2600.0d0, 3000.0d0, 3400.0d0, 3800.0d0,  4200.0d0,             
     & 4600.0d0, 5000.0d0, 5400.0d0,                                            
     9 8800.0d0, 2450.0d0, 2850.0d0, 3250.0d0, 3650.0d0,  4050.0d0,             
     & 4450.0d0, 4850.0d0, 5250.0d0,                                            
     & 8900.0d0, 2300.0d0, 2700.0d0, 3100.0d0, 3500.0d0,  3900.0d0,             
     & 4300.0d0, 4700.0d0, 5100.0d0,                                            
     1 9000.0d0, 2150.0d0, 2550.0d0, 2950.0d0, 3350.0d0,  3750.0d0,             
     & 4150.0d0, 4550.0d0, 4950.0d0,                                            
     2 9100.0d0, 2000.0d0, 2300.0d0, 2600.0d0, 2900.0d0,  3200.0d0,             
     & 3500.0d0, 3800.0d0, 4100.0d0,                                            
     & 9200.0d0, 1900.0d0, 2200.0d0, 2500.0d0, 2800.0d0, 3100.0d0,
     & 3400.0d0, 3700.0d0, 4000.0d0,
     3 9300.0d0, 1800.0d0, 2100.0d0, 2400.0d0, 2700.0d0,  3000.0d0,             
     & 3300.0d0, 3600.0d0, 3900.0d0,                                            
     4 9400.0d0, 1700.0d0, 2000.0d0, 2300.0d0, 2600.0d0,  2900.0d0,             
     & 3200.0d0, 3500.0d0, 3800.0d0,                                            
     5 9500.0d0, 1550.0d0, 1850.0d0, 2150.0d0, 2450.0d0,  2750.0d0,             
     & 3050.0d0, 3350.0d0, 3650.0d0,                                            
     6 9670.0d0, 1450.0d0, 1750.0d0, 2050.0d0, 2350.0d0,  2650.0d0,             
     & 2950.0d0, 3250.0d0, 3550.0d0,                                            
     7 1.e20,8*-3000./                                                          
      data s079/3200.0d0, 2600.0d0, 3400.0d0,                                   
     &          3300.0d0, 2500.0d0, 3300.0d0,                                   
     &          5000.0d0, 2300.0d0, 3100.0d0,                                   
     &          6000.0d0, 2300.0d0, 3000.0d0,                                   
     &          7000.0d0, 2300.0d0, 2900.0d0,                                   
     &          8000.0d0, 2300.0d0, 2800.0d0,                                   
     &          9000.0d0, 2300.0d0, 2700.0d0,                                   
     &         11000.0d0, 2300.0d0, 2500.0d0,                                   
     &         12000.0d0, 2300.0d0, 2400.0d0,                                   
     &             1.e20, 2300.0d0, 2300.0d0/                                   
      data s179/4200.0d0, 3450.0d0, 4250.0d0,                                   
     &          4300.0d0, 3350.0d0, 4150.0d0,                                   
     &          4400.0d0, 3000.0d0, 3800.0d0,                                   
     &          4500.0d0, 2650.0d0, 3450.0d0,                                   
     &          4600.0d0, 2350.0d0, 3150.0d0,                                   
     &          5000.0d0, 2300.0d0, 3100.0d0,                                   
     &          6000.0d0, 2300.0d0, 3000.0d0,                                   
     &          7000.0d0, 2300.0d0, 2900.0d0,                                   
     &          8000.0d0, 2300.0d0, 2800.0d0,                                   
     &          9000.0d0, 2300.0d0, 2700.0d0,                                   
     &         10000.0d0, 2300.0d0, 2600.0d0,                                   
     &         11000.0d0, 2300.0d0, 2500.0d0,                                   
     &         12000.0d0, 2300.0d0, 2400.0d0,                                   
     &             1.e20, 2300.0d0, 2300.0d0/                                   
      data m079/5000.0d0, 4000.0d0, 4800.0d0,                                   
     &          5200.0d0, 4000.0d0, 4700.0d0,                                   
     &          5300.0d0, 3900.0d0, 4600.0d0,                                   
     &          5400.0d0, 3600.0d0, 4300.0d0,                                   
     &          6000.0d0, 3400.0d0, 4100.0d0,                                   
     &          7000.0d0, 3400.0d0, 4000.0d0,                                   
     &          8000.0d0, 3400.0d0, 3900.0d0,                                   
     &          9000.0d0, 3400.0d0, 3800.0d0,                                   
     &         10000.0d0, 3400.0d0, 3700.0d0,                                   
     &         11000.0d0, 3400.0d0, 3600.0d0,                                   
     &         12000.0d0, 3400.0d0, 3500.0d0,                                   
     &             1.e20, 3400.0d0, 3400.0d0/                                   
      data m179/5000.0d0, 4800.0d0, 5600.0d0,                                   
     &          6000.0d0, 4800.0d0, 5500.0d0,                                   
     &          6200.0d0, 4800.0d0, 5400.0d0,                                   
     &          6300.0d0, 4750.0d0, 5350.0d0,                                   
     &          6400.0d0, 4450.0d0, 5050.0d0,                                   
     &          6500.0d0, 4150.0d0, 4750.0d0,                                   
     &          6600.0d0, 3850.0d0, 4450.0d0,                                   
     &          6700.0d0, 3600.0d0, 4200.0d0,                                   
     &          7000.0d0, 3400.0d0, 4000.0d0,                                   
     &          8000.0d0, 3400.0d0, 3900.0d0,                                   
     &          9000.0d0, 3400.0d0, 3800.0d0,                                   
     &         10000.0d0, 3400.0d0, 3700.0d0,                                   
     &         11000.0d0, 3400.0d0, 3600.0d0,                                   
     &         12000.0d0, 3400.0d0, 3500.0d0,                                   
     &             1.e20, 3400.0d0, 3400.0d0/                                   
      data m279/5000.0d0, 5700.0d0, 6500.0d0,                                   
     &          6000.0d0, 5700.0d0, 6400.0d0,                                   
     &          7000.0d0, 5700.0d0, 6300.0d0,                                   
     &          7200.0d0, 5700.0d0, 6200.0d0,                                   
     &          7300.0d0, 5600.0d0, 6100.0d0,                                   
     &          7400.0d0, 5300.0d0, 5800.0d0,                                   
     &          7500.0d0, 4950.0d0, 5450.0d0,                                   
     &          7600.0d0, 4650.0d0, 5150.0d0,                                   
     &          7700.0d0, 4450.0d0, 4950.0d0,                                   
     &          7800.0d0, 4200.0d0, 4700.0d0,                                   
     &          7900.0d0, 4050.0d0, 4500.0d0,                                   
     &          8000.0d0, 3850.0d0, 4350.0d0,                                   
     &          8100.0d0, 3650.0d0, 4050.0d0,                                   
     &          8200.0d0, 3450.0d0, 3850.0d0,                                   
     &          9000.0d0, 3400.0d0, 3800.0d0,                                   
     &         10000.0d0, 3400.0d0, 3700.0d0,                                   
     &         11000.0d0, 3400.0d0, 3600.0d0,                                   
     &         12000.0d0, 3400.0d0, 3500.0d0,                                   
     &             1.e20, 3400.0d0, 3400.0d0/                                   
      data aif/ 1.0d0, 1.10d0, 1.20d0, 4*1.30d0 /                               
      data ltg
     & /.5d0, 4*.6d0, .4d0, .2d0, 3*.0d0, 22*.4d0,13*.3d0,.3d0/               
      data rmax/ 4*149.d0,3*99.d0,158.0d0, 138.0d0, 170.0d0, 9*200.0d0,         
     & 350.0d0,.0d0,22*300.0d0,300.d0/                                                 
c Homeowners School Property Tax Credit Table
      data teach/4*1.2d0,3*1.d0,.79d0,.69d0,.85d0,9*1.d0,
     & 1.4d0,0d0,23*1.2d0/
c Renters School Property Tax Credit Table
      data reach
     & /4*2.4d0,3*2.d0,1.58,1.38,1.7,9*2.,2.8,0.,22*2.4,2.4d0/            
c     data farmreg/ 55000.,  1.e20,  75000., 22000., 100000., 17500.,           
c    &             150000., 15000., 200000., 12500., 250000., 10000.,           
c    &             300000.,  7500., 400000.,  5000.,   1.e20,     0./           
c     data farmsep/ 27500.,  1.e20,  37500., 10000.,  50000.,  8750.,           
c    &              75000.,  7500., 100000.,  6250., 125000.,  5000.,           
c    &             150000.,  3750., 200000.,  2500.,   1.e20,     0./           
c     data requ/  9*3200., 14*5200.,                                            
c    &            9*5200., 7200., 5*7560., 8*8900.,                             
c    &            9*1000., 500., 11*510.,2*524./                                
      data alms /9*30000.0d0,6*33750.0d0,3*35750.0d0,40250.0d0,                 
     &11*33750.0d0,54300.0d0,  70300.0d0/                                       
      data almm /9*40000.0d0,6*45000.0d0,3*49000.0d0,58000.0d0,                 
     &11*45000.0d0,84500.0d0, 109400.0d0/                                       
      data almphs /2*112500.0d0,155000.0d0,27*112500.d0,120700.0d0,             
     & 500000.0d0/                                                              
      data almphm /2*150000.0d0,155000.0d0,27*150000.d0,160900.0d0,             
     &1000000.0d0/                                                              
      mst = int(d(2))                                                      
      if(mst.eq.5) mst=1  
      mar = int(sorm(mst,1.0d0,2.0d0))                                          
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c                                                                               
c only brackets are indexed.  for 1987 on standard deduction also.              
c                                                                               
      if(law.ge.1979.and.law.le.1985) then                                      
       do 20 i=1,8                                                              
        tab(1,i)=tab79(1,i)*aif(law)                                            
20     continue                                                                 
      endif                                                                     
      rt=0.                                                                     
c     AGI                                                                       
      agi=c(2)                                                             
      txp=d(7)                                                               
c Keep the inputs for Form 1, EIC and Schedule H consistent.
c nlaw restored the input omitted under option 49.
      hd = d
      hd(51) = d51
      if(.not.ispuf) hd(12) = hd(12) - .001d0
      i49 = int(extnd(49))
      if(in(i49,1,255)) hd(i49) = 0.d0
c Schedule I restores ARRA (2009) and ARPA (2020) unemployment
c exclusions before Form 1 line 1. See 2009 Form 1, pp. 12-13.
      ui = d(82)
      uirest = 0.d0
      if(law.eq.2009.or.law.eq.2020) then
         ui = hd(82)
         uirest = ui - c(78)
         agi = agi + ui - c(78)
      endif
      fagiwi = agi
c Schedule SB unemployment compensation subtraction worksheet
      phas = 0.d0
      uitax = 0.d0
      if(law.eq.2021) then                                                      
         xl5 = 12000.d0                                                          
         if(mst.eq.2) xl5 = 18000.d0                                             
         xl7 = max(0.d0,c(2)-(xl5+c(79)+d(22)))                     
         xl9 = min(d(82),.5*xl7)                                              
         ucsubt = max(0.d0,d(82)-xl9)                                         
         agi = agi - ucsubt
      else
         if(mst.eq.2.or.mst.eq.5) phas = 18000.                                    
         if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) phas = 12000.                        
c For 2020 assume separate filers lived together. If dependents
c changed mst, limit the worksheet loss to $1,500 (IRC 1211(b)).
c Leave agi paired with the full c(6) add-back on Schedule WD.
         if(law.eq.2020.and.d(3).eq.2.d0) then
            phas = 0.d0
            fagiwi = fagiwi + max(0.d0,-c(6)-1500.d0)
         endif
         if(ui.gt.0.d0) then
            uitax = min(ui,.5d0*max(0.d0,fagiwi-phas-c(79)-d(22)))
            agi = agi - ui + uitax
         endif
      endif
c A dependent has no self exemption but counts as one filer.
      filers = max(1.d0,txp)
      cgsub=0d0
      if(c(5).le.0.0d0) then                                               
        if(law.le.1981) then                                                    
c Wis. Stat. 71.05(1)(j). As in wihloss, short losses use the
c $1,000 allowance first. Deduct only the excess over the federal
c half of the net long loss.
c https://www.revenue.wi.gov/WisconsinTaxBulletin/013art.pdf#page=3
c https://www.revenue.wi.gov/WisconsinTaxBulletin/024lawa.pdf#page=6
          oldlim=max(0d0,1000d0*filers+min(0d0,d(68)))
          xloss=max(0d0,-d(70)-max(0d0,d(68)))
          cgsub=max(0d0,min(xloss,oldlim)-.5d0*xloss)
          agi=agi-cgsub
        endif                                                                   
      else if(c(5).gt.0.0d0) then
c long term gains taxable in full before 1982                                   
         if(law.le.1981) then                                                   
            agi = agi + c(7)                                               
         else if(law.eq.1982) then                                              
            agi = agi + 2*c(7)/3                                           
         else if(law.eq.1983) then                                              
            agi = agi + c(7)/3                                             
         else if(law.ge.1987) then                                              
            capgn = min(c(5),d(70))                                     
            capded = ltg(law) * capgn                                           
c agi=agi-(c(5)+capded) was before 12.09.2021                              
            agi = agi - capded                                                  
         endif                                                                  
      endif   
c State Income Tax Refund                                                       
      if(law.ge.1980)agi=agi-d(22)                                           
c Two-earner deduction in Federal AGI - an addition for Wisconsin AGI           
      if(law.ge.1982.and.law.le.1986)agi=agi+c(32)                         
c Social Security benefits in AGI are not taxable for 1984,1985                 
      if(law.ge.1986.and.law.le.2007.and.d(91).gt.0)                         
     &        agi = agi - max(0.0d0,c(79)-d(91)/2)                      
c New for 2008: Social Security benefits are not taxable in WI                  
      if(law.ge.2008) agi = agi - c(79)                                    
c Form 1 code 26, then Schedule SB line 17. Wis. Stat.
c 71.05(1)(ae) through 2020 and 71.05(6)(b)54 thereafter.
c Assume taxable pensions and IRAs qualify and split equally
c on joint returns. For separate returns assume the other
c spouse has no income for the combined federal AGI test.
      retded = 0.d0
      rinc = 0.d0
      agimax = 15000.d0
      if(law.ge.2009) then
         if(mst.eq.2.or.d(3).eq.2.d0) agimax = 30000.d0
         rshare = min(5000.d0,max(0.d0,hd(20)+hd(72))/filers)
         if(hd(205).ge.65.d0) rinc = rshare
         if(mst.eq.2.and.hd(206).ge.65.d0) rinc = rinc + rshare
         if(rinc.gt.0.d0) then
c Form 1 federal AGI includes taxable Social Security. Schedule I
c line 5 in 2009 refigures IRC 86 after restoring UI. In 2020
c law87 already used full UI in the benefits worksheet.
            fagi = cleanfagi(d,c) + (fagiwi-c(2))
            if(law.eq.2009.and.uirest.gt.0.d0.and.
     &         c(84).gt.0.d0.and.c(227).eq.0.d0) then
               fagi = fagiwi - c(79) - eicdiv()
               excess = max(0.d0,fagi+.5d0*c(84)-c(203))
               band = filing(mst,9000.,12000.,9000.,0.)
               fagi = fagi + min(.85d0*c(84),
     &            .5d0*min(c(84),excess,band)
     &            + .85d0*max(0.d0,excess-band))
            endif
            atol = childtol(d,c,law,.false.,0.d0)
            if(fagi.lt.agimax-atol) retded = rinc
            agi = agi - retded
         endif
      endif
c new in 1998 Tuition Expenses subtraction                                      
      tuided = 0.d0
      if(law.ge.1998.and.(d(143).gt.0.or.d(144).gt.0)) then               
         tuided = min(tuiexp(law)*d(110),d(143) + d(144))              
         tuiph = 50000.*aiftui(law)                                             
         if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)                                   
     &   tuiph = 80000.*aiftui(law)/sep                                         
         if(c(2).gt.tuiph) tuided =                                        
     &   tuided - tuided*(c(2)-tuiph)/(10000*aiftui(law)*d(7))          
         agi = agi - tuided                                                     
      endif     
c Form 1, later Schedule SB. Cap federal Form 2441 line 6.
      if(in(law,2011,2021)) then
         ncccr=min(2,nfedcare(d))
         agi=agi-max(0d0,min(c(204),chexp(law)*ncccr))
      endif
c Schedule WD line 28 uses Wisconsin ordinary income. Restore
c the federal loss after the other Wisconsin adjustments. The
c $500 limit through 2022 also applies to separate returns.
      if(law.ge.1987.and.c(6).lt.0.d0) then
         caplss = -c(6)
         agi = agi + caplss
         agi = agi - min(caplss,500.d0,max(0.d0,agi))
      endif
c Standard Deduction
      if(law.le.1978)depadd=tablki(dept77,7,agi,d)                           
      if(law.ge.1979)depadd=tablki(dept79,9,agi,d)                           
      if(law.le.1978) then                                                      
c for years before 1978                                                         
          stded=twn(.15*agi,0.0d0,2000.0d0)+depadd                              
      else if(law.ge.1979.and.law.le.1985) then                                 
c for years 1979 - 1985                                                         
c       get stded from low inc tables                                           
        stded=0.                                                                
      else if(law.eq.1989) then
c 1989 Wis. Stat. 71.05(22)(d). Heads of household file as single.
        if(mar.eq.1) then
          stded=max(0d0,5200d0-.12d0*max(0d0,agi-7500d0))
c The continuous formula reaches zero at $50,833.33. Option 88
c applies the explicit $50,830 cutoff to AGI in cents so the
c default $0.001 dividend cannot cross it.
          if(extnd(88).gt.0d0.and.anint(100d0*agi).gt.5083000d0)
     &       stded=0d0
        else if(mst.eq.2) then
          stded=max(0d0,8900d0-.19778d0*max(0d0,agi-10000d0))
        else
          stded=max(0d0,4230d0-.19778d0*max(0d0,agi-4750d0))
        endif
      else if(law.ge.1986.and.law.le.1999) then                                 
c for years 1986+                                                               
        if(mar.eq.1) then                                                       
c for single, widowed and head of household                                     
           if(agi.le.7500.) then                                                
              stded = 5200.                                                     
              if(law.eq.1999) stded = 5280.                                     
           else                                                                 
              stded = max(0.0d0,5170.-(agi-7500.)*.12)                          
              if(law.eq.1999) stded = max(0.0d0,5280.-(agi-7500.)*.12)          
           endif                                                                
           if(law.ge.1994.and.(mst.eq.4.or.mst.eq.7)) then                      
c A new "head of household" filing status is available in 1994+                 
             if(agi.le.7500.) then                                              
                stded = 7040.                                                   
                if(law.eq.1999) stded = 7150.                                   
             elseif (agi.gt.7500..and.agi.le.25000.) then                       
                stded = max(0.0d0,6984.-(agi-7500.)*.225)                       
                if(law.eq.1999)stded = max(0.0d0,7121.-(agi-7500.)*.225)        
             else                                                               
                stded = max(0.0d0,3070.-(agi-25000.)*.12)                       
                if(law.eq.1999)stded = max(0.0d0,3181.-(agi-25000.)*.12)        
             endif                                                              
           endif                                                                
        endif                                                                   
        if(mar.eq.2) then                                                       
         if(mst.eq.2) then                                                      
c for married jointly                                                           
          if(law.eq.1986) then                                                  
c for year 1986 only                                                            
             if(agi.le.10000.) then                                             
              stded = 7200.                                                     
             else                                                               
               stded=max(0.0d0,7173.-(agi-10000.)*.128)                         
             endif                                                              
          elseif(law.eq.1987) then                                              
c for year 1987 only                                                            
             if(agi.le.10000.) then                                             
              stded = 7560.                                                     
             else                                                               
               stded=max(0.0d0,7529.-(agi-10000.)*.125)                         
             endif                                                              
          elseif(law.ge.1988) then                                              
c for years 1988+                                                               
             if(agi.le.10000.) then                                             
              stded = 8900.                                                     
              if(law.eq.1999) stded = 9040.                                     
             else                                                               
               stded=max(0.0d0,8851.-(agi-10000.)*.1978)                        
               if(law.eq.1999)stded=max(0.0d0,9022.-(agi-10000.)*.1978)         
             endif                                                              
          endif                                                                 
         endif                                                                  
        if(mst.ne.2) then                                                       
c for married separately                                                        
          if(law.eq.1986) then                                                  
c for year 1986 only                                                            
             if(agi.le.4750.) then                                              
                stded = 3420.                                                   
             elseif(agi.gt.4750.and.agi.le.5500) then                           
                stded = max(0.0d0,3407.-(agi-4750.)*.053)                       
             else                                                               
                stded=max(0.0d0,3367.-(agi-5500.)*.11)                          
             endif                                                              
          else if(law.eq.1987) then                                             
c for year 1987 only                                                            
             if(agi.le.4750.) then                                              
                stded = 3590.                                                   
             elseif(agi.gt.4750.and.agi.le.5500) then                           
                stded = max(0.0d0,3574.-(agi-4750.)*.092)                       
             else                                                               
                stded=max(0.0d0,3528.-(agi-5500.)*.125)                         
             endif                                                              
          elseif(law.ge.1988.and.law.le.1998) then                              
c for years 1988-98                                                             
             if(agi.le.4750.) then                                              
                stded = 4230.                                                   
             elseif(agi.gt.4750.and.agi.le.5500) then                           
                stded = max(0.0d0,4205.-(agi-5000.)*.148)                       
             else                                                               
                stded=max(0.0d0,4131.-(agi-5500.)*.198)                         
             endif                                                              
          elseif(law.eq.1999) then                                              
c for year 1999 separate filing                                                 
             if(agi.le.4830.) then                                              
                stded = 4300.                                                   
             elseif(agi.gt.4830.and.agi.le.5500) then                           
                stded = max(0.0d0,4283.-(agi-4830.)*.132)                       
             else                                                               
                stded=max(0.0d0,4283.-(agi-5500.)*.1978)                        
             endif                                                              
          endif                                                                 
         endif                                                                  
        endif                                                                   
      else if(law.ge.2000) then                                                 
c for year 2000  
        coeff = aifst(law)                                                      
        if(mst.eq.1) then                                                       
c for single                                                                    
           if(law.lt.2016) then                                                 
c b=start of phaseout,c=end of phaseout,from standard deduction table
             b = 10500*coeff                                                    
             if(agi.le.b) then                                                  
              stded = 7200*coeff                                                
             else                                                               
              stded = max(0.0d0,7200*coeff-(agi-b)*.12)                         
             endif                                                              
           else if(law.ge.2016) then                                            
             b = 14800*coeff                                                    
             cc = 100383*coeff                                                   
             if(agi.le.b) then                                                  
               stded = 10270*coeff     
             else if(agi.gt.b.and.agi.le.cc) then                                
               stded = 10270*coeff - .12*(agi-b)
             else                                                               
               stded= 0.                                                        
             endif                                                              
           endif                                                                
        else if(mst.eq.4.or.mst.eq.7) then                                      
c for head of household                                                         
         if(law.le.2015) then                                                   
           b = 10500*coeff                                                      
           cc = 30500*coeff                                                      
           if(agi.le.b) then                                                    
              stded = 9300*coeff                                                
           else if (agi.gt.b.and.agi.le.cc) then                                 
                stded = max(0.0d0,9300*coeff-(agi-b)*.238)                      
           else                                                                 
                stded = max(0.0d0,4826*coeff-(agi-cc)*.12)                       
           endif
         else if(law.ge.2016) then                                              
           b = 14800*coeff                                                      
c The steep phase-out ends where the single filer's deduction is
c larger. Taking the larger amount leaves no jump where they meet.
           xb = max(0d0,agi-b)
           stded = max(0d0,13260*coeff-.22515d0*xb,
     &                 10270*coeff-.12d0*xb)
         endif                                                                  
        else if(mst.eq.2.or.mst.eq.5) then                                      
c for married jointly                                                           
         if(law.le.2015) then                                                   
           if(agi.lt.14500*coeff) then                                          
              stded = 12970*coeff                                               
           else if(agi.ge.14500*coeff.and.agi.lt.16500*coeff) then              
              stded = 12970*coeff - (agi - 14500*coeff)*.166                    
           else if(agi.ge.16500*coeff.and.agi.lt.80148*coeff) then              
              stded = max(0.0d0,                                                
     &        12638*coeff-.19775*max(0.d0,agi - 16500*coeff))                   
           endif                                                                
         else if(law.ge.2016) then                                              
c The standard deduction is increased for married persons jointly and sep 2016  
           if(agi.lt.21360*coeff) then                                          
              stded = 19010*coeff                                               
           else if(agi.ge.21360*coeff.and.agi.lt.117477*coeff) then             
              stded = 19010*coeff - (agi - 21360*coeff)*.19778                  
           else                                                                 
              stded = 0                                                         
           endif                                                                
         endif                                                                  
        else                                                                    
c for married separately                                                        
         if(law.le.2015) then                                                   
           b = 6920*coeff                                                       
           cc = 8000*coeff                                                       
           if(agi.le.b) then                                                    
                stded = 6160*coeff                                              
           elseif(agi.gt.b.and.agi.le.cc) then                                   
                stded = max(0.0d0,6160*coeff-(agi-b)*.156)                      
           else                                                                 
                stded = max(0.0d0,4996*coeff-(agi-cc)*.198)                      
           endif                                                                
         else if(law.ge.2016) then                                              
           b = 10140*coeff                                                      
           cc = 55797*coeff                                                      
           if(agi.le.b) then                                                    
                stded = 9030*coeff                  
           else if(agi.gt.b.and.agi.le.cc) then                                  
                stded = max(0.0d0,9030*coeff-(agi-b)*.19778)
           else                                                                 
                stded= 0                                                        
           endif                                                                
         endif                                                                  
        endif                                                                   
      endif

c new calculation of stded for 2016+

      
      bpoint=0
      bpstd=0
      z=0.
      if(law.ge.2016) then 
        fstd = 10270*aifst(law)
        if(mst.eq.4.) then
           fstd=fstd*1.29d0
           bpoint=43237*aifst(law)
           if(agi.lt.bpoint) then 
              phase=max(0.d0,agi-fstd-1500.d0*aifst(law))
              stded1=max(0.d0,fstd-phase*.225d0)
           else
              phase=max(0.d0,bpoint-fstd-1500.d0*aifst(law))
              z=max(0.d0,fstd-phase*.225d0)
              stded1=max(0.d0,z-max(0.d0,(agi-43237)*.12))
           endif
        elseif(mst.eq.2) then 
           fstd=fstd*1.85d0
           phase=max(0.d0,agi-fstd-2500.d0*aifst(law))
           stded1=max(0.d0,fstd-phase*.198d0)
        else
           phase=max(0.d0,agi-fstd-4500.d0*aifst(law))
           stded1=max(0.d0,fstd-phase*.12d0)
        endif
      endif

c      2021 exact standard deduction calculations
      if(law.ge.2021) then

         coef=aifst(law)/aifst(2021)
         if(mst.eq.1) then
c           single
            h = 11.200d3*coef
            b = 16.150d3*coef
            r = 0.12d0
            stded = h
              if(agi.gt.b) stded = max(0.d0, h-(agi-b)*r)
         else if(mst.eq.2) then
c           joint
            h = 20.730d3*coef
            b = 23.300d3*coef
            r = 0.19778d0
            stded = h
            if(agi.gt.b) stded = max(0.d0, h-(agi-b)*r)
         else if(mst.eq.4) then
c           head of household
            h = 14.470d3*coef
            b = 16.150d3*coef
            r = 0.22515d0
            hs = 11.200d3*coef
            rs = 0.12d0
c Not less than the single filer's deduction
            xb = max(0d0,agi-b)
            stded = max(0d0,h-r*xb,hs-rs*xb)
         else
c           separate
            h = 9.850d3*coef
            b = 11.060d3*coef
            r = 0.19778d0
            stded = h
            if(agi.gt.b) stded = max(0.d0, h-(agi-b)*r)
         endif
      endif

c Standard deduction for Dependents                                             
      if(d(105).gt.0.d0) then                                                
        stded = min(stded,max(1050.d0,c(37) + 350.d0))                     
      endif                                                                     
c  low income allowance only before 1986                                        
      lowinc = 0.                                                               
      nold = int(d(9))                                                       
      idep = int(d(8))+2                                                     
      if(law.le.1978) then
c WI subtracts UI and can use the capital loss inputs even
c when option 49 masked them for the federal calculation.
         wiscale=c(166)+max(0d0,d(82))
c Only an active loss adjustment uses federally masked capital inputs.
         if(cgsub.gt.0d0)
     &      wiscale=wiscale+abs(d(68))+abs(d(70))
         witol=64d0*epsilon(1d0)*wiscale
         wiagi=agi
c Only dependents beyond the width of a table use depadd.
         do i=1,5
            if(abs(wiagi-dept77(1,i)).le.witol) wiagi=dept77(1,i)
         enddo
         depadd=tablki(dept77,7,wiagi,d)
        if(mar.eq.1.and.nold.eq.0) then                                         
          lowinc=witab(s077,8,11,wiagi,idep,depadd,law,witol)
        else if(mar.eq.1.and.nold.eq.1) then                                    
          lowinc=witab(s177,5,14,wiagi,idep,depadd,law,witol)
        else if(mar.eq.2.and.nold.eq.0) then                                    
          lowinc=witab(m077,9,17,wiagi,idep,depadd,law,witol)
        else if(mar.eq.2.and.nold.eq.1) then                                    
          lowinc=witab(m177,5,21,wiagi,idep,depadd,law,witol)
        else if(mar.eq.2.and.nold.eq.2) then                                    
          if(int(extnd(88)).eq.1) then
            lowinc=witab(m277,9,25,wiagi,idep,depadd,law,witol)
          else
            lowinc=witab(m277(:,(/1,3,5,7,9,11,13,15,16,17,
     &             18,19,21,22,23,24,25/)),9,17,wiagi,idep,
     &             depadd,law,witol)
          endif
        endif                                                                   
      else if(law.ge.1979.and.law.le.1985) then                                 
        if(mar.eq.1.and.nold.eq.0) then                                         
          lowinc=witab(s079,3,10,agi,idep,depadd,law,0d0)
        else if(mar.eq.1.and.nold.eq.1) then                                    
          lowinc=witab(s179,3,14,agi,idep,depadd,law,0d0)
        else if(mar.eq.2.and.nold.eq.0) then                                    
          lowinc=witab(m079,3,12,agi,idep,depadd,law,0d0)
        else if(mar.eq.2.and.nold.eq.1) then                                    
          lowinc=witab(m179,3,15,agi,idep,depadd,law,0d0)
        else if(mar.eq.2.and.nold.eq.2) then                                    
          lowinc=witab(m279,3,19,agi,idep,depadd,law,0d0)
        endif                                                                   
      endif               
      stded=max(stded,lowinc)                                                   
c    Itemized Deductions                                                        
c    become credit after 1986                                                   
c Truncate interest without overflowing a default integer.
      inrst=aint(d(56)+d(57))
      contr=d(58)+d(59)+d(60)                                          
      if(law.le.1985) then                                                      
        xitded=c(30)                                                       
c       if(law.le.1983)xitded=xitded+c(76)                                 
        if(law.ge.1979.and.law.le.1985) then                                    
          xitded=xitded+min(d(65),100.*txp)                                  
          xitded=max(0.d0,xitded-d(50)-d(51)-d(52)-d(55))           
        endif                                                                   
      else if(law.ge.1986) then                                                 
        health=c(20)
c Schedule I, Part II: Wisconsin retained the 10% floor
c through 2020. Schedule 1 uses Wisconsin-adjusted FAGI.
        if(law.eq.2019.or.law.eq.2020) health =
     &    max(0d0,d(47)+d(48)+d(49)-.1d0*max(0d0,fagiwi))
        xitded=health+contr+inrst
c 1986 Wisconsin 71.09(6r). Portfolio interest is subject
c to the other-interest ceiling (no employee stock loan).
        if(law.eq.1986) xitded=health+contr+d(56)
     &                         +min(1200d0/sep,c(236))
        if(law.ge.1987)xitded=xitded+d(26)+                                  
     &          max(0.0d0,d(63)-.02*c(2))+d(66)                      
      endif                                                                     
      xitded = max(0.0d0,xitded)                                                
      if(law.le.1985) then                                                      
        deduc = max(xitded,stded)                                               
        taxinc = max(0.0d0,agi-deduc)                                           
      else if(law.ge.1986) then                                                 
        deduc = stded                                                           
        taxinc = max(0.0d0,agi-stded)                                           
      endif                                                                     
c Deduction for Exemptions since 2000                                           
      exemp = 0.d0                                                              
      if(law.ge.2000) exemp=ex(law)*(d(8)+d(7))                           
     &+exold(law)*(d(9)+d(10))                                            
      if(d(105).gt.0.d0) exemp = 0.d0                                        
      taxinc=max(taxinc-exemp,0.0d0)                                            
c  joint filing not allowed pre-86                                              
      if(law.le.1978) then                                                      
        call look(tab77,taxinc,15,n,statax,1.0d00,-d(2),rt,d)             
      else if(law.ge.1979.and.law.le.1985) then                                 
        call look(tab,taxinc,8,n,statax,1.0d00,-d(2),rt,d)                
      else if(law.eq.1986) then                                                 
        if(mst.eq.2)                                                            
     &   call look(tabj86,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)               
        if(mst.eq.3.or.mst.eq.6)                                                
     &   call look(tabp86,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)               
        if(mar.eq.1)                                                            
     &   call look(tabs86,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)
      else if(law.ge.1987.and.law.le.1997) then                                 
        if(mst.eq.2)                                                            
     &   call look(tabj87,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)               
        if(mst.eq.3.or.mst.eq.6)                                                
     &   call look(tabp87,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)               
        if(mar.eq.1)                                                            
     &   call look(tabs87,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)               
      else if(law.eq.1998.or.law.eq.1999) then                                  
        if(mst.eq.2)                                                            
     &   call look(tabj98,taxinc,3,n,statax,aif98(law),0.0d0,rt,d)           
        if(mst.eq.3.or.mst.eq.6)                                                
     &   call look(tabp98,taxinc,3,n,statax,aif98(law),0.0d0,rt,d)           
        if(mar.eq.1)                                                            
     &   call look(tabs98,taxinc,3,n,statax,aif98(law),0.0d0,rt,d)           
      else if(law.eq.2000) then                                                 
        if(mst.eq.2)                                                            
     &   call look(tab00j,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)               
        if(mst.eq.3.or.mst.eq.6)                                                
     &   call look(tab00n,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)               
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)                                    
     &   call look(tab00s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)               
      else if(law.ge.2001.and.law.le.2004) then                                 
        if(mst.eq.2)                                                            
     &   call look(tab01j,taxinc,5,n,statax,aif01(law),0.0d0,rt,d)           
        if(mst.eq.3.or.mst.eq.6)                                                
     &   call look(tab01n,taxinc,5,n,statax,aif01(law),0.0d0,rt,d)           
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)                                    
     &   call look(tab01s,taxinc,4,n,statax,aif01(law),0.0d0,rt,d)           
      else if(law.eq.2005) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab05s,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab05j,taxy,4,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2006) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab06s,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab06j,taxy,4,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2007) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab07s,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab07j,taxy,6,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2008) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab08s,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab08j,taxy,5,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.ge.2009.and.law.le.2012) then                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab09s,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab09j,taxy,5,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2013) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab13s,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab13j,taxy,4,n,stat,1.0d0,0.0d0,rt,d)                    
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.ge.2014.and.law.le.2018) then                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab14s,taxinc,4,n,statax,aif14(law),0.0d0,rt,d)           
        else                                                                    
         taxy = taxinc*sep                                                      
c inna 04.30.2018 do not change to ,-d(2),                                   
         call look(tab14j,taxy,4,n,stat,1.0d0,0.d0,rt,d)                     
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2019) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         call look(tab19s,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab19j,taxy,4,n,stat,1.0d0,0.d0,rt,d)                     
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2020) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         call look(tab20s,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab20j,taxy,4,n,stat,1.d0,0.d0,rt,d)                     
         statax = stat/sep                                                      
        endif

      else if(law.eq.2021) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         call look(tab21s,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab21j,taxy,4,n,stat,1.d0,0.d0,rt,d)                     
         statax = stat/sep                                                      
        endif                                                                   
      else if(law.eq.2022) then                                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         call look(tab22s,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                
        else                                                                    
         taxy = taxinc*sep                                                      
         call look(tab22j,taxy,4,n,stat,1.d0,0.d0,rt,d)                     
         statax = stat/sep                                                      
        endif                                                                   
      endif                                                                     
      if(law.eq.1979)statax=statax-min(statax*.16,900.0d0)                      
c 10% surtax in 1983                                                            
      if(law.eq.1983)statax=statax*1.1                                          
      taxbc=statax

c     Credits                                                                   
c  non-refundable credits, taken pre-amnt, ira tax                              
c 1. Personal exemption credits before year 2000.                               
      exempc = 0.                                                               
      if(law.le.1985) then                                                      
          exempc=(20.*txp) + (5*d(9)) + (20*d(8))                         
          if(mst.eq.4.or.mst.eq.7) exempc = exempc + 20.                        
      elseif(law.gt.1985.and.law.le.1996) then                                  
          exempc=(25*d(9)) + (50*d(8))                                    
      elseif(law.gt.1996.and.law.le.1999) then                                  
         exempc =  50.*d(8)                                                  
         if(d(9).gt.0.0d0) then                                              
           if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                            
             if(d(159).le.30000) exempc = exempc + 25.                       
             if(d(159).gt.30000.and.d(159).le.31000)                      
     &         exempc = exempc + 25 - .025*(d(159)-30000)                    
           elseif(mst.eq.2) then                                                
             if(d(159).le.40000) exempc = exempc + 25.*d(9)               
             if(d(159).gt.40000..and.d(159).le.41000.)                    
     &         exempc = exempc + 25.*d(9) - .025*(d(159)-40000.)          
           else                                                                 
             if(d(159).le.20000.) exempc = exempc + 25.                      
             if(d(159).gt.20000..and.d(159).le.21000.)                    
     &         exempc = exempc + 25. - .025*(d(159)-20000.)                  
           endif                                                                
         endif                                                                  
      endif                                                                     
c 2. Wisconsin Itemized deduction credit since 1986 Schedule 1, form 1                            
      xcred = 0.d0                                                              
      ided = int(d(4))                                                       
      if(law.eq.1999.and.ided.eq.-2) xitded=0                                   
      if(law.ge.1986) xcred = .05*max(0.0d0,xitded - stded)                     
c 3. School Property Tax Credit                                                 
c The School property tax/rent credit is 0 for 1999                             
      spcred = 0.d0                                                             
      if(law.eq.1978) then                                                      
        if(d(160).gt.0.0d0) then                                             
          spcred = 40.d0                                                        
        else                                                                    
c WI Tax Bulletin 9 bases the 1978 credit on tax accrued.
          spcred = twn(.1*d51,40.0d0,100.0d0)
        endif                                                                   
      else if(law.ge.1979) then                                                 
c Form 1 school credit includes rent with heat. From 1986
c separate returns have half the combined limit (Act 261).
          schoolmax = rmax(law)
          if(law.ge.1986) schoolmax = schoolmax/sep
          rcrd = reach(law) * d(160) / 100
          tcrd = teach(law) * d51 / 10
          spcred = min(rcrd + tcrd, schoolmax)
      endif

c Wis. Stat. 71.09(12c). The earnings-limited federal credit
c before the tax limit is c(53) in law79 and c(197) in law87.
      chcr=0d0
      if(in(law,1984,1985)) chcr=.3d0*max(0d0,c(53))
      if(law.eq.2022) chcr=.5d0*c(197)
c 5. Working Families Tax Credit Worksheet depends on WAGI. New in 1998.                  
      wcred = 0.                                                                
      if(law.ge.1998.and.d(105).lt.1.0d0) then                               
         if(agi.le.9000.*d(7)) then                                          
           wcred = statax                                                       
         elseif ((agi.le.10000..and.mst.ne.2).or.                               
     &           (agi.le.19000..and.mst.eq.2))  then                            
           if(mst.eq.2) then                                                    
             eline7 = 19.d0-.001*agi                                            
           else                                                                 
             eline7 = 10.d0-.001*agi                                            
           endif                                                                
           wcred = eline7*max(0.0d0,statax -exempc-xcred-spcred)                
         endif                                                                  
      endif
c 6.  Earned Income Credit                                                      
      earncr = 0.d0                                                             
c Wis. Stat. 71.07(9e), Form 1. Count children as in eiccr,
c retaining a third child even when the federal table stops at
c one or two. A childless federal credit earns no Wisconsin EIC.
      nfed = max(0,min(3,int(d(225))))
      ieic = nfed
c Before 1992 the rate used resident dependent children.
c Approximate adult children by a 15-year gap to the older
c filer. If a filer's age is missing, count them all. Use input
c ages to avoid an imputed spouse age of 40.
      if(in(law,1989,1991).and.agevars) then
         if(x(5).le.0d0.or.(mst.eq.2.and.x(6).le.0d0)) then
            ieic=min(3,int(d(8)))
         else
            older=x(5)
            if(mst.eq.2) older=max(older,x(6))
            do i=43,52
               if(x(i).ge.19d0.and.x(i).le.older-15d0)
     &            ieic=min(3,ieic+1)
            enddo
         endif
      endif
      eicfed = c(59)
c The federal age test started in 1991. If only adult children
c qualify in 1989-90, compute the one federal schedule locally
c for the Wisconsin percentage. Leave the federal return alone.
      if(in(law,1989,1990).and.nfed.eq.0.and.ieic.gt.0.and.
     &   (mst.eq.2.or.mst.eq.4).and.d(105).eq.0d0) then
         eicmax=crmax(law,1,mar)
         eicstart=ymaxf(law,1,mar)
         eicpo=rtless(law,1)*max(0d0,max(c(2),c(37))-eicstart)
         eicfed=max(0d0,min(rtbase(law,1)*c(37),eicmax-eicpo)
     &                  -c(70))
      endif
c For 2020, the Schedule I add-back can only reduce the federal
c EIC through its phaseout. Use AGI before the SB subtraction.
      if(law.eq.2020.and.uirest.gt.0.d0.and.
     &   eicfed.gt.0.d0.and.ieic.gt.0) then
c Form 1 line 27 uses the federal EIC column, single for dependents.
c https://www.revenue.wi.gov/TaxForms2020/2020-Form1-inst.pdf#page=28
c https://www.revenue.wi.gov/TaxForms2020/2020-ScheduleI-inst.pdf
         mwi = int(filers)
         eicrate = rtless(law,ieic)
         eicstart = ymaxf(law,ieic,mwi)
         if(int(extnd(88)).eq.1) then
c Recompute both EIC table lookups. Federal c(59) is continuous.
c Use law87 earnings without nonprop and AGI before Schedule SB.
c https://www.irs.gov/pub/irs-prior/p596--2020.pdf#page=31
c https://www.irs.gov/pub/irs-drop/rp-19-44.pdf#page=10
            earn=dnint(hd(11)+hd(17)+hd(211)+hd(214)
     &                 +hd(212)+hd(215)-.5d0*c(175))
            high=max(earn,dnint(fagiwi-eicdiv()))
            eicend=amax(law,ieic,mwi)
            eicfed=0d0
            if(earn.ge.1d0.and.high.lt.eicend) then
c As in priorrebate, use $50 midpoints except for bands crossing
c the plateau. Shorten the last band at the income limit.
               rate=rtbase(law,ieic)
               cap=merge(10540d0,14800d0,ieic.eq.1)
               peak=rate*cap
               band=50d0*aint(earn/50d0)
               eicfed=peak
               if(band+50d0.le.cap) eicfed=rate*(band+25d0)
               band=50d0*aint(high/50d0)
               if(band.ge.eicstart) then
                  eicmid=(band+min(band+50d0,eicend))/2d0
                  eicpo=eicrate*(eicmid-eicstart)
                  eicfed=min(eicfed,peak-eicpo)
               endif
               eicfed=dnint(max(0d0,eicfed))
            endif
         else
            eicmax = crmax(law,ieic,mwi)
            eicpo = eicrate*max(0.d0,fagiwi-eicstart)
            eicfed = min(eicfed,max(0.d0,eicmax-eicpo))
         endif
      endif
c 1984-1985 Wisconsin EIC - 30% of federal EIC
      if(law.eq.1984.or.law.eq.1985)  then                                      
         earncr=.3*c(59)                                                   
c Schedule EICW. Only AGI contains the dividend adjustment.
c Apply both statutory limits before rounding in either mode.
      elseif(law.eq.1994) then
         fdiv=eicdiv()
         if(int(d(101)).le.1986.or.int(d(101)).eq.2001.or.
     &      int(d(101)).eq.2002) fdiv=0d0
         agi94=c(2)-fdiv
         call dolsum(d,c,law,etol,atol)
         if(ieic.gt.0.and.sep.eq.1.and.d(105).eq.0d0.and.
     &      c(37)-23740d0.le.etol.and.agi94-23740d0.le.atol) then
            base94=max(c(37),agi94)
c Exact mode only. Resolve a half-cent tie on the larger income.
            if(int(extnd(88)).eq.1) then
               cents=100d0*base94
               whole=aint(cents)
               tol=100d0*merge(atol,etol,agi94.gt.c(37))
               if(.5d0-(cents-whole).le.tol) whole=whole+1d0
               base94=whole/100d0
            endif
            cap94=7980d0*rise94(ieic)
            cut94=fall94(ieic)*max(0d0,base94-12570d0)
            earncr=max(0d0,min(c(37)*rise94(ieic),cap94-cut94))
         endif
c for 1989-1993 % depends on number of children                                 
      elseif(law.ge.1989) then                                                  
c the number of qualifying children = 1                                         
         if(ieic.eq.1) then                                                     
            if(law.ge.1989.and.law.le.1993) then                                
                    earncr=.05*eicfed
            elseif(law.ge.1995) then                                            
                    earncr=.04*eicfed
            endif                                                               
         elseif(ieic.eq.2) then                                                 
c the number of qualifying children = 2                                         
            if(law.ge.1989.and.law.le.1993) then                                
                    earncr=.25*eicfed
            elseif(law.eq.1995) then                                            
                    earncr=.16*c(59)                                       
            elseif(law.ge.1996.and.law.le.2010) then                            
                    earncr=.14*c(59)                                       
            elseif(law.ge.2011) then                                            
                    earncr=.11*eicfed
            endif                                                               
         elseif(ieic.ge.3) then                                                 
c the number of qualifying children = 3 and more                                
            if(law.ge.1989.and.law.le.1993) then                                
                    earncr=.75*eicfed
            elseif(law.eq.1995) then                                            
                    earncr=.50*c(59)                                       
            elseif(law.ge.1996.and.law.le.2010) then                            
                    earncr=.43*c(59)                                       
            else                                                                
                    earncr=.34*eicfed
            endif                                                               
         endif                                                                  
      endif                                                                     

      if(law.ge.2021) then
c        apply investment income limit that is lower than federal limit
         if(law.ge.2022) then 
            xlimit=3800
         else
            xlimit = 3650.d0
         endif
         call eicinvest(d,c,disqy,tol)
         if(disqy-xlimit.gt.tol) earncr=0d0
      endif
c Form 1 disallows the EIC on a separate return, including
c in 2021-22 when federal law allows some separated spouses.
      if(d(3).eq.2.d0) earncr = 0.d0

c 7.  Married couple Credit when both spouses are employed since 1986           
c still non-refundable                                                          
      twocrd=0.                                                                 
      if(mst.eq.2) then                                                         
         earh = max(0.0d0,c(211))                                                      
c     &   d(85)+d(211)+d(212)+.5*d(17)+.5*d(21))                  
         earw = max(0.0d0,c(212))
c     &   d(86)+d(214)+d(215)+.5*d(17)+.5*d(21))                  
         earmin = min(earh,earw)                                                
         if(law.ge.1986.and.law.le.1988) then                                   
           twocrd = .025*min(18000.0d0,earmin)                                  
         else if(law.ge.1989.and.law.le.1997) then                              
           twocrd = .02*min(15000.0d0,earmin)                                   
         else if(law.eq.1998) then                                              
           twocrd = .0217*min(14010.0d0,earmin)                                 
         else if(law.eq.1999) then                                              
           twocrd = .025*min(14000.0d0,earmin)                                  
         else if(law.eq.2000) then                                              
           twocrd = .0275*min(16000.0d0,earmin)                                 
         else if(law.ge.2001) then                                              
c Schedule 2,form 1

           twocrd = .03*min(16000.0d0,earmin)
         endif                                                                  
      endif

c for years before 1989 EIC was non-refundable
      if(law.le.1988) then 
         earncrn=earncr
         earncrr=0
      else
         earncrn=0
         earncrr=earncr
      endif
      refno=twocrd+xcred+exempc+chcr+spcred+wcred+earncrn
      statax=max(0d0,statax-refno)  

c Additional Taxes                                                              
c alternative minimum tax                                                       
c Wisconsin eliminates AMT, effective for tax years beginning after December 31,
      amt=0.                                                                    
      if(law.ge.1981.and.law.le.1985.and.xitded.gt.10000) then                  
        xtra=(contr+inrst+d(66)-(.6*max(0.0d0,agi)))                         
        xtra=max(0.0d0,xtra)                                                    
        amt=max(0.0d0,(d(81)+c(7)+d(18))+xtra-10000.)*.05            
      else if(law.eq.1986) then                                                 
        amt=max(0.0d0,.55*c(70))                                           
      else if(law.ge.1987.and.law.le.2018) then                                 
c Schedule MT uses the same UI and retirement adjustments.
        alminy = c(69)-d(22)-c(79)+uirest-retded
        if(ui.gt.0.d0) alminy = alminy - ui + uitax
c capital gain subtraction                                                      
        if(d(68).ge.0.) then                                                 
         alminy = alminy +(ltg(law)*max(d(70),0.0d0))                        
        else if(d(68).lt.0) then                                             
         alminy = alminy +(ltg(law)*max(d(70)+d(68),0.0d0))               
        endif                                                                   
        if(mar.eq.1) then                                                       
          phsout = .25*max(0.0d0,alminy-almphs(law))                            
          alminy = alminy-max(0.0d0,alms(law)-phsout)                           
        else if(mar.eq.2) then                                                  
          phsout = .25*max(0.0d0,alminy-(almphm(law)/sep))                      
          alminy = alminy-max(0.0d0,almm(law)-phsout)                           
        endif                                                                   
c amt -tentative minimum tax                                                    
        amt = max(0.0d0,alminy*.065 - statax)                                   
        statax = statax + amt                                                   
      endif                      

c alternative minimum tax through 2018                                          
      amt = max(0.0d0,amt - statax)                                             
      statax = statax+amt   
c IRA, other retirement plans, MSA's penalties                                  
      iratax=0.0d0                                                              
      if(law.ge.1984) iratax = .33*d(42)                                     
      statax = statax+iratax                                                    
c  filing requirements Who must file?                                           
c     if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then                               
c       if(hy.lt.(requ(law,1) + requ(law,3)*d(9)))statax=0.                  
c       return                                                                  
c     else                                                                      
c       if(hy.lt.(requ(law,2) + requ(law,3)*d(9)))statax=0.                  
c       return                                                                  
c     endif                                                                     
c     Refundable Credits                          
c  9.  Wisconsin Homestead Credit                                               
c Wis. Stat. 71.09(7)(a), then 71.52(5)-(6). Rebuild household
c income from the adjusted inputs used for Form 1.
c Federal AGI contains the dividend increment unless suppressed
c or removed federally by law60/law79 (<=1986) or law87 (2001-02).
      bump = .001d0
      if(ispuf.or.i49.eq.12.or.int(d(101)).le.1986.or.
     &   int(d(101)).eq.2001.or.int(d(101)).eq.2002) bump = 0.d0
c Option 86 replaces Schedule E. Option 89 includes business
c income in both otherprop and the active business fields.
      dup89 = extnd(89).gt.0.d0.and.i49.ne.79
      if(law.ge.1987.and.extnd(86).gt.0.d0) then
        dup89 = .false.
        hd(73:78) = 0.d0
        hd(79) = c(8)
        hd(213) = 0.d0
      else if(dup89) then
c Use the original property income even when option 49 removed
c the repurposed rent. Subtracting it from d(79) loses cents.
        hd(79) = x(17)
        if(mtr.eq.79) hd(79) = hd(79) + fdiff
      endif
      hc = c
      almpaid = hd(62)
c Schedule H question 1d tests each spouse separately. Use
c primary psemp directly. Only the marginal increment at 17
c belongs to the primary beyond the original CSV amounts.
      seincr = 0.d0
      if(mtr.eq.17) seincr = fdiff
      pse = x(53) + seincr
      pscale = abs(x(53)) + abs(seincr)
      if(i49.eq.17) then
        pse = 0.d0
        pscale = 0.d0
        hd(216) = 0.d0
      endif
      hd(17) = pse + hd(216)
      sescale = pscale + abs(hd(216))
c Apply Schedule D before removing S corporation amounts from
c Wisconsin income under 71.05(1)(f) for 1977-78.
      wiloss = 0.d0
      gainscale = abs(hd(68)) + abs(hd(70)) + abs(hd(18))
      if(law.le.1986) wiloss = wihloss(hd,hc,law,extnd(17),
     &                                gainscale)
      if(law.le.1978) hd(213) = 0.d0
c Count the two wage increments at their destinations. The combined
c slot still includes both wages when only 85 or 86 is suppressed.
      pwscale = abs(x(11)) + abs(d(85)-x(11))
      swscale = abs(x(12)) + abs(d(86)-x(12))
      wagescale = pwscale + swscale
      if(i49.eq.11) then
        wagescale = 0.d0
        hd(85:86) = 0.d0
      endif
      if(i49.eq.11.or.i49.eq.85) pwscale = 0.d0
      if(i49.eq.11.or.i49.eq.86) swscale = 0.d0
      earnh = hd(85) + pse + hd(211) + hd(212)
      earns = hd(86) + hd(216) + hd(214) + hd(215)
c Federal payroll runs before option 49. Preserve each signed
c business sum for Schedule SE before applying the loss floors.
c Use separate business slots so sstax never needs to recover
c the primary amount by subtracting the spouse from a total.
      recalcse = law.ge.1990.and.(i49.eq.11.or.i49.eq.17.or.
     &         i49.eq.85.or.i49.eq.86.or.i49.eq.211.or.
     &         i49.eq.212.or.i49.eq.214.or.i49.eq.215.or.
     &         i49.eq.216.or.hd(216).ne.0.d0.or.mtr.eq.216)
      if(recalcse) then
        pay = hd
        pay(11) = 0.d0
        pay(17) = 0.d0
        pay(216) = 0.d0
        pay(211) = pse + hd(211)
        pay(214) = hd(216) + hd(214)
        call sstax(pay,hc,law)
      endif
c 71.05(6)(b)43, Schedule SB. Form 2441 lines 4-5 use signed
c earnings less each spouse's deductible SE tax. In 2011-12
c Schedule SE line 13 deducts 59.6% of OASDI and 50% of HI.
      seded = .5d0*hc(209:210)
      if(in(law,2011,2012)) seded = seded + .096d0*
     &  max(0.d0,hc(209:210)-.029d0*hc(219:220))
      hcare = 0.d0
      if(in(law,2011,2021).and.hd(3).ne.2.d0) then
        hcare = min(hd(64),chexp(law)*min(2,nfedcare(hd)),
     &              earnh-seded(1))
        if(mst.eq.2) hcare = min(hcare,earns-seded(2))
        hcare = max(0.d0,hcare)
      endif
c 2021 Act 1, ss. 89 and 133(1). From 2021 the earnings test
c includes each spouse's own IRC 164(f) deduction.
      if(law.lt.2021) seded = 0.d0
      earnh = earnh - seded(1)
      earns = earns - seded(2)
      ptol = errfac*(pwscale + pscale + abs(hd(211))
     &              + abs(hd(212)) + abs(seded(1)))
      stol = errfac*(swscale + abs(hd(216)) + abs(hd(214))
     &              + abs(hd(215)) + abs(seded(2)))
c 2017 Act 59. Schedule H adds back disqualified losses for
c nonfarmers from 2018. Do not net losses against profits.
      if(law.ge.2018) then
        hd(17) = max(0.d0,pse) + max(0.d0,hd(216))
        sescale = max(0.d0,hd(216))
        if(pse.gt.0.d0) sescale = sescale + pscale
        hd(79) = max(0.d0,hd(79))
        hd(211:215) = max(0.d0,hd(211:215))
      endif
c Terms common to hhincome and the 2009-17 federal AGI test.
c Use the effective Schedule E and keep signed offsets separate.
      shared = wagescale + sescale + abs(hd(12)) + abs(hd(14))
     &       + abs(hd(19)) + abs(hd(20)) + abs(hd(23))
     &       + abs(hd(72)) + abs(hd(74)) + abs(hd(75))
     &       + abs(hd(76)) + abs(hd(77)) + abs(hd(78))
     &       + abs(hd(79)) + abs(hd(211)) + abs(hd(212))
     &       + abs(hd(213)) + abs(hd(214)) + abs(hd(215))
c Marginal passes can add taxable pensions (72), Schedule E
c income (73-78) or capital gain distributions (18). Net the
c distribution as long-term gain before flooring total gains.
      hd(70) = hd(70) + hd(18)
      roundh = law.ge.2002.and.extnd(88).gt.0.d0
c Cash support and, from 2008, all Social Security are separate
c nontaxable entries on Schedule H line 9. Keep their whole
c dollars out of the rounding decision on the other income.
      extra9 = 0.d0
      grossss = hd(91)
      if(roundh) then
        extra9 = wihdollar(hd(41),errfac*abs(hd(41)))
        hd(41) = 0.d0
        if(law.ge.2008) then
          extra9 = extra9 + wihdollar(grossss,errfac*abs(grossss))
          hd(91) = 0.d0
        endif
      endif
      hymod = hhincome(hd) + sum(hd(72:78)) - hcare
c Form 1 includes ordinary income at 24. Taxable recoveries
c at 22 drop out in 1980. Keep these local to Wisconsin.
      refund = 0.d0
      if(law.lt.1980) refund = hd(22)
      hymod = hymod + refund + hd(24)
c Deduct qualifying adjustments to income. Moving expenses
c were itemized in 1987-93. IRA and Keogh contributions are
c added back from 1983 and 1987 respectively (WTB 33, 52).
      hmove = hd(26)
      if(in(law,1987,1993)) hmove = 0.d0
      hira = 0.d0
      hkeogh = 0.d0
      if(law.le.1982.and.hd(29).gt.0.d0) hira = max(0.d0,c(12))
      if(law.le.1986.and.hd(28).gt.0.d0) hkeogh = c(14)
c CARES Act sec. 2204. In 2020 only, the nonitemizer amount
c reduces AGI (capped at $300 / $150 MFS, floored at zero).
      gift = 0.d0
      if(law.eq.2020.and.c(26).eq.0.d0.and.i49.ne.58) then
        gift = min(max(0.d0,hd(58)),300.d0/sep)
      endif
      hymod = hymod - hd(27) - hd(30) - almpaid - hmove
     &              - hira - hkeogh - gift
c d(159) floors the combined business amount. Allow current
c losses through 2017. Retain the Schedule SE deduction.
      hymod = hymod + min(0.d0,sum(hd(211:215)))
      hse = 0.d0
      if(in(law,2011,2012)) then
        hse = hc(214)
      else if(law.ge.1990) then
        hse = .5d0*hc(175)
      endif
      hymod = hymod - hse
c Treat positive nonprop as maintenance, negative as an IRA
c deduction. The IRA and investment addbacks start in 1983
c (DOR Bulletins 24 and 33). d(159) already counts full gains.
      hother = hd(21)
      hexcl = 0.d0
      hlt = 0.d0
      if(law.ge.1983) then
        hother = max(0.d0,hother)
      else
        if(law.eq.1981) then
          hexcl = min(hd(12)+hd(14),200.d0*filers)
        else
          hexcl = min(hd(12),100.d0*filers)
        endif
c Wisconsin taxed full gains through 1981 and 80% of net
c long-term gain in 1982. c(7) omits distributions at 18.
        if(law.eq.1982) hlt =
     &    .2d0*max(0.d0,min(hd(70),hd(68)+hd(70)))
      endif
      hymod = hymod + hother - hexcl - hlt
c 71.05(10)(c), Schedule WD. Limit current losses to Wisconsin
c ordinary income. Remove the dividend increment before limiting
c the loss and use Schedule H's own Form 2441 calculation.
      if(in(law,1987,2017).and.c(6).lt.0.d0) then
c Start before the state adjustments. Do not cancel restored UI
c against itself. Federal AGI already honors option 49.
        before = c(2) - bump - c(6) - c(79)
        hadj = hc(17)
        if(dup89.or.recalcse) then
c No federal slot excludes the option 89 duplicate or the SE
c deduction on suppressed pay. Use law87's allowed rent, UI
c and adjustments with the original property income.
          if(recalcse) then
            fedse = .5d0*c(175)
            if(in(law,2011,2012)) fedse = c(214)
            hadj = hadj - fedse + hse
          endif
          before = hd(11)+hd(12)+hd(14)+hd(17)+sum(hd(19:24))
     &           + hd(72)+c(151)+sum(hd(74:79))+sum(hd(211:215))
     &           + hd(224)+c(78)-hadj
        endif
c Restore the 2009 exclusion after either federal calculation.
        before = before + uirest
c Schedule WD line 28 omits capital transactions. Refigure the
c Form 1 unemployment worksheet and the taxable benefits using
c that base. Wisconsin retained IRC 86 as of December 1992 until
c it excluded all benefits in 2008 (71.05(6)(b)21).
        wiord = before - hd(22) - hcare - tuided
        if(hd(82).gt.0.d0) wiord = wiord - hd(82) +
     &    min(hd(82),.5d0*max(0.d0,before-hd(22)-phas))
        if(law.lt.2008.and.grossss.gt.0.d0) then
c c(203) is law87's filing threshold, including option 17.
          hss = .5d0*min(grossss,max(0.d0,
     &          before+.5d0*grossss-c(203)))
          if(extnd(86).gt.0.d0.and.sep.eq.2) hss = hd(92)
          wiord = wiord + hss
        endif
c Use the same retirement amounts as Form 1. Gross pensions
c remain in H, but only taxable pensions can offset losses.
        if(law.ge.2009) then
c The pension limit uses Form 1 line 1 including capital
c transactions. Even the artificial dividend can change c(79).
c Refigure the taxable share on the corrected federal base
c (IRC 86). Under option 86 retain supplied separate benefits.
          fagi = before + c(6)
          fedss = c(79)
          if(grossss.gt.0.d0.and.
     &       (extnd(86).le.0.d0.or.sep.ne.2)) then
            excess = max(0.d0,fagi+.5d0*grossss-c(203))
            band = filing(mst,9000.,12000.,9000.,0.)
            fedss = min(.85d0*grossss,.5d0*min(grossss,excess,band)
     &            + .85d0*max(0.d0,excess-band))
          endif
          fagi = fagi + fedss
          capscale = gainscale
          if(c(6).gt.c(5)) capscale = abs(c(6))
          atol = errfac*(shared + capscale + abs(hd(21))
     &         + abs(hd(22)) + abs(hd(24)) + abs(hd(224))
     &         + abs(c(151)) + abs(c(78)) + abs(fedss)
     &         + abs(hadj) + abs(uirest))
          if(fagi.lt.agimax-atol) wiord = wiord - rinc
        endif
c law87 includes distributions in c(5) and c(6) from 1997.
        caplss = -c(6)
        if(law.lt.1997) caplss = max(0.d0,-c(5)-hd(18))
        wiloss = min(caplss,500.d0,max(0.d0,wiord))
c Keep the original trades when a net loss passes through.
c Only the allowed loss reaches H when either limit binds.
        if(wiloss.lt.caplss) gainscale = wiloss
      endif
c From 2018 Schedule H adds back the nonfarmer's current loss.
      hymod = hymod - wiloss
      hallow = 0.d0
      if(law.le.1978.and.(d(9).gt.0.d0.or.
     &   maxval(d(243:252)).ge.65.d0)) hallow = 600.d0
      if(in(law,1989,2009)) hallow = 250.d0*d(8)
      if(law.ge.2010) hallow = 500.d0*d(8)
c From 2018 a net loss contributes nothing, even to the scale.
      if(law.ge.2018.and.hd(68)+hd(70).lt.0.d0) gainscale = 0.d0
      hscale = shared + gainscale + abs(hd(73)) + abs(hd(82))
     &       + abs(hd(91)) + abs(hd(41)) + abs(hother)
     &       + abs(hcare) + abs(hse) + abs(hexcl) + abs(hlt)
     &       + abs(refund) + abs(hd(24))
     &       + abs(hd(27)) + abs(hd(30)) + abs(almpaid)
     &       + abs(hmove) + abs(hira) + abs(hkeogh) + abs(gift)
      if(roundh) then
        hymod = wihdollar(hymod,errfac*hscale) + extra9
        htol = 0.d0
      else
        hscale = hscale + abs(hallow)
        htol = errfac*hscale
      endif
      hymod = hymod - hallow

      pcred = 0.d0
      abase = 0.d0
      arate = 0.d0
      pmax = 0.d0
c DOR Bulletins 37 and 52. Flat 20% in 1983, 25% again in
c 1984. With heat unspecified, retain TAXSIM's shares from 1987.
      renttax = hd(160)/4
      if(law.eq.1983.or.law.ge.1991) renttax = hd(160)/5
      ptax = hd(51) + renttax
      if(law.le.1978.and.hymod.le.9300.d0+htol) then
        pmax = 800.d0
        abase = 4000.d0
        arate = .15d0
      else if(in(law,1979,1982).and.hymod.le.14000.d0+htol) then
c 1985 Wis. Stat. 71.09(7)(gp), (gq).
        pmax = 1000.d0
        if(law.le.1980) then
          abase = 5000.d0
          arate = 1.d0/9.d0
        else
          abase = 6000.d0
          arate = .125d0
        endif
      else if(law.eq.1983.and.hymod.le.15500.d0+htol) then
c 71.09(7)(gr). The (gs) increase was paid separately
c (DOR Bulletin 37, p. 29).
        pmax = 1100.d0
        abase = 7000.d0
        arate = .1294d0
      else if(in(law,1984,1988).and.hymod.le.16500.d0+htol) then
c 71.09(7)(grm), (grn).
        pmax = 1200.d0
        if(law.le.1985) then
          abase = 7400.d0
          arate = .13187d0
        else
          abase = 7600.d0
          arate = .13483d0
        endif
      else if(law.eq.1989.and.hymod.le.18000.d0+htol) then
c 1989 Wis. Stat. 71.54(1)(c)-(d), (2)(b).
        pmax = 1350.d0
        abase = 8000.d0
        arate = .135d0
      else if(in(law,1990,1998).and.hymod.le.19154.d0+htol) then
        pmax = 1450.d0
        abase = 8000.d0
        arate = .13d0
      else if(law.eq.1999.and.hymod.le.20290.d0+htol) then
c 1999 Wis. Stat. 71.54(1)(e)-(f).
        pmax = 1450.d0
        abase = 8000.d0
        arate = .118d0
      else if(in(law,2000,2009).and.hymod.le.24500.d0+htol) then
        pmax = 1450.d0
        abase = 8000.d0
        arate = .08788d0
      else if(law.ge.2010.and.hymod.le.24680.d0+htol) then
c Schedule H line 12c (2010), 71.54(1)(g)2.
        pmax = 1460.d0
        abase = 8060.d0
        arate = .08785d0
      endif
      if(extnd(88).gt.0.d0.and.law.ge.1995) then
c Wis. Stat. 71.55(9). Published Schedule H tables verified
c from 1995. Use the continuous formula for earlier years.
        if(pmax.gt.0.d0) pcred = wihtable(law,hymod,htol,
     &    hd(51),hd(160),abase,arate,pmax,errfac)
      else
c Decide the floor in income dollars, before choosing the scale
c for the property comparison. A tie contributes no reduction.
        tablea = 0.d0
        if(hymod.gt.abase+htol)
     &    tablea = max(0.d0,hymod-abase)*arate
c Wis. Stat. 71.09(7)(hm), then 71.54(3). Keep continuous
c amounts through the minimum and allow for roundoff at zero.
        tableb = min(pmax,ptax) - tablea
c Only the capped property amount reaches Table B. Keep both
c components below the cap. A floored Table A contributes zero.
        bscale = abs(hd(51)) + abs(renttax)
        if(ptax.gt.pmax) bscale = pmax
        if(tablea.gt.0.d0) bscale = bscale + hscale
        btol = errfac*bscale
        if(tableb.gt.btol) pcred = max(10.d0,.8d0*tableb)
      endif
      if(.not.wihage(d)) pcred = 0.d0
c 2017 Schedule H. Assume no disability without that input.
c Either spouse may satisfy the positive earned-income test.
      if(law.ge.2017.and.d(205).lt.62.and.earnh.le.ptol.and.
     &   (mst.ne.2.or.(d(206).lt.62.and.earns.le.stol))) pcred = 0.d0
      refcrd=pcred+earncrr          
      statax = statax - refcrd
      return                                                                    
      end                                                                       
c                                                                               
      double precision function witab(tab,m,n,y,ndx,depadd,law,tol)
      implicit double precision(a-h,o-z)
      dimension tab(m,n)
c Wis. Stat. 71.02(2)(gq)3.a-e and 4.a use exclusive upper
c bounds. The last finite entry in each 1977-78 table is only
c the switch to the percentage deduction, not a statutory edge.
      do j=1,n-1
         if(law.le.1978.and.j.lt.n-1) then
            if(tab(1,j+1)-tab(1,j).eq.200d0) then
               if(y-tab(1,j).le.tol) exit
            else
               if(y-tab(1,j).lt.-tol) exit
            endif
         else
            if(y.le.tab(1,j)) exit
         endif
      enddo
      witab=tab(min(m,ndx),j)+max(0,ndx-m)*depadd
       return                                                                   
       end                                                                      

      double precision function wihtable(law,hh,htol,prop,rent,
     &                                   base,rate,cap,eps)
c Schedule H, credit computation tables A and B (option 88).
c Price the midpoint of each half-open band, including the
c shortened last band. The 2010 indexed table uses the full
c cap / span ratio, not the statutory rate rounded to .08785.
      implicit none
      integer law
      double precision hh,htol,prop,rent,base,rate,cap,eps
      double precision width,top,slope,h,tol,p,btol,lo,mid,a,b
      double precision wihdollar
      width = 115.d0
      slope = rate
      if(law.le.1998) then
        width = 80.d0
        top = 19154.d0
      else if(law.eq.1999) then
        width = 85.d0
        top = 20290.d0
      else if(law.le.2009) then
        top = 24500.d0
      else
        top = 24680.d0
        slope = cap/(top-base)
      endif
c From 2002 the form requires whole-dollar entries. Round
c the rent before multiplying, then round the share separately.
      h = hh
      tol = htol
      p = prop + rent/5.d0
      btol = eps*(abs(prop)+abs(rent/5.d0))
      if(law.ge.2002) then
        p = wihdollar(prop,eps*abs(prop)) +
     &      wihdollar(wihdollar(rent,eps*abs(rent))/5.d0,0.d0)
        btol = 0.d0
      endif
      wihtable = 0.d0
      if(h.ge.top-tol) return
      a = 0.d0
      if(h.ge.base-tol) then
        lo = base + width*aint(max(0.d0,h-base)/width)
        if(h.ge.lo+width-tol) lo = lo + width
        mid = (lo+min(top,lo+width))/2.d0
        a = aint((mid-base)*slope+.5d0)
      endif
c Table A is now a printed integer. Only uncapped property
c inputs can carry an error into B. Its first paid band
c starts at one cent. The cap has a row of its own.
      if(p.ge.cap-btol) then
        p = cap
        btol = 0.d0
      endif
      b = p-a
      if(b.lt..01d0-btol) return
      lo = 10.d0*aint(max(0.d0,b)/10.d0)
      if(b.ge.lo+10.d0-btol) lo = lo + 10.d0
      wihtable = max(10.d0,.8d0*min(cap,lo+5.d0))
      end

      double precision function wihdollar(x,tol)
c Schedule H lines with preprinted cents. Half dollars round up.
      implicit none
      double precision x,tol,whole
      whole = aint(abs(x))
      if(abs(x)-whole.ge..5d0-tol) whole = whole + 1.d0
      wihdollar = sign(whole,x)
      end

      double precision function wihloss(d,c,law,indexss,gainscale)
c 1977-86 Schedule D and Form 1040. Reg. 1.1211-1(b)(2),(4)-(7).
c law79 limits c(6) to gross income. The loss actually used is
c limited by ordinary taxable income before personal exemptions.
      implicit none
      integer law,mst
      double precision d(255),c(255),filing,filers,net,short,half
      double precision cap,oldlim,invest,earned,ordinary,zba,ex
      double precision base,indexss,xndxa,gainscale
      wihloss = 0.d0
      net = -c(5) - d(18)
      if(net.le.0.d0) return
      mst = int(d(2))
      filers = max(1.d0,d(7))
c The federal base before capital transactions is not stored.
c Count each business once with federal adjustments. IRC 116
c excludes dividends (also interest in 1981), even after the 1983 change
c to Wisconsin's household income definition.
      invest = d(14) + max(0.d0,d(12)-100.d0*filers)
      if(law.eq.1981) invest = max(0.d0,d(12)+d(14)-200.d0*filers)
      earned = d(11)+d(17)+d(211)+d(212)+d(214)+d(215)
      ordinary = earned + invest + sum(d(19:24)) + sum(d(72:79))
     &         + d(213) + d(224) - c(17)
c Refigure Form 1040 without capital transactions. c(78) and
c c(79) already reflect the loss. IRC 85 and 86 measure income
c before the two-earner deduction, c(32).
      if(law.ge.1979.and.d(82).gt.0.d0) then
        base = filing(mst,20000.,25000.,20000.,0.)
        if(law.ge.1982) base = filing(mst,12000.,18000.,12000.,0.)
        ordinary = ordinary + min(d(82),.5d0*
     &             max(0.d0,ordinary+c(32)+d(82)-base))
      endif
      if(law.ge.1984.and.d(91).gt.0.d0) then
        base = filing(mst,25000.,32000.,25000.,0.)
        if(indexss.ne.0.d0) base = base*xndxa(law)/xndxa(1984)
        ordinary = ordinary + .5d0*min(d(91),
     &             max(0.d0,ordinary+c(32)+.5d0*d(91)-base))
      endif
c IRC 63. c(3) uses approximate inflation factors in 1985-86.
      zba = c(3)
      if(law.eq.1985) zba = filing(mst,2390.,3540.,2390.,1770.)
      if(law.eq.1986) zba = filing(mst,2480.,3670.,2480.,1835.)
      if(d(105).gt.0.d0) then
c Dependent's unused zero bracket amount, Form 1040 worksheet.
        ex = 1000.d0
        if(law.le.1978) ex = 750.d0
        if(law.eq.1985) ex = 1040.d0
        if(law.eq.1986) ex = 1080.d0
        if(ordinary-earned.ge.ex) zba = min(zba,max(0.d0,earned))
      endif
      if(c(26).gt.0.d0) then
c Forced itemization can select less than the zero bracket.
c Only excess itemized deductions reduce the ordinary base.
        zba = max(zba,c(24))
      else if(law.ge.1982) then
        zba = zba + c(23)
      endif
c Apply short-term losses first, then half the net long loss.
      short = max(0.d0,min(net,-d(68)))
      half = .5d0*(net-short)
      cap = 3000.d0
      if(law.eq.1977) cap = 2000.d0
      if(mst.eq.3.or.mst.eq.6) cap = cap/2.d0
      if(law.le.1981) then
c Wis. Stat. 71.05(1)(j). Only the unused part of the old
c allowance can improve on the federal long-term deduction.
        oldlim = max(0.d0,1000.d0*filers-short)
        if(half.lt.oldlim.and.net-short.gt.oldlim)
     &     gainscale = short + oldlim
        half = max(half,min(net-short,oldlim))
      endif
      wihloss = min(short+half,cap,max(0.d0,ordinary-zba))
      if(wihloss.lt.short+half) gainscale = wihloss
      end
