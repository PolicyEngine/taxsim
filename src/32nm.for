



      subroutine nmtax77(d,c,statax,law,modagi,total)
c Problem in 2022 for 10000 wages one dep, low income credit is off $40
c cgded from20mar2024 guessed at exlow,eicr,chlim
      implicit double precision (A-H,O-Z)
      parameter (last=2025,las=1)                                       
      logical in,in1825,nmworks,older,pepsteps
      dimension depmin(1991:2021),unmar(1991:2021),wed(1991:2021)
      common/nmolder/older
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255), c(255)                                          
      dimension food(1977:1989),exlow(2,2006:last),eicr(2007:last)              
      double precision low77(0:6,19),low81(0:6,21),low94(0:6,23),               
     & low98(0:6,24),low21(0:6,24)
      double precision l77(2,19),l81(2,21),l94(2,23)
      double precision nmlictr,aif24(2024:last)
      double precision med,medexp,modagi                                    
      integer sep                                                               
      dimension adf(1977:1994), tabs(2,19), tabm(2,19), tabsp(2,19)             
      dimension proptb(2,17),xmp(1977:1999),amed(1977:1994)                     
      dimension tab77m(2,19),tb77sp(2,19),tab77s(2,19)                          
      dimension tab87m(2,7), tab87s(2,7), tab87h(2,7)                           
      dimension eldm85(2,7), eldm87(2,9), elds85(2,7), elds87(2,9)              
      dimension eldp85(2,7), eldp87(2,9), std86(1:7)                            
      dimension std90(1:7), tab94m(2,7), tab94s(2,8), tab94h(2,7)               
      dimension tab95m(2,9), tab95s(2,10), tab95h(2,8),tab95e(2,8)              
      dimension tab96m(2,8), tab98m(2,8), tab98s(2,10), tab98h(2,8)             
      dimension tab03m(2,7), tab03s(2,10), tab03h(2,6)                          
      dimension tab04m(2,5), tab04s(2,6), tab04h(2,5)                           
      dimension tab05m(2,4), tab05s(2,4), tab05h(2,4)                           
      dimension tab06m(2,4), tab06s(2,4)                                        
      dimension tab08m(2,4), tab08s(2,4)                                        
      dimension tab21m(2,5), tab21s(2,5)                                        
                                                                                
      dimension foods(2,4) , foodm(2,4),chlim(1981:last)                        
      dimension ctca(2,7),aif23(2023:last)
      data ctca/ 25000d0,600d0,  50000d0,400d0, 75000d0,200d0,
     &          100000d0,100d0, 200000d0, 75d0,350000d0, 50d0,
     &             1.d20,25d0/
c amount of credit per qualifying child is from PIT-RC table 4
c 7-2-18.34(D),(J): 2024+ amounts times CPI-U Sep of prior year
c over CPI-U Sep 2022 (296.808), rounded down to the dollar
      data aif23/1.d0,1.03700d0,1.06231d0/
c biggest low income credit over ...
      data aif24/1.d0,1.02442d0/
c exlow from form PIT-1 line 14 instructions                                    
      data exlow/27110.0d0,40667.0d0,                                           
     7           36667.0d0,55000.0d0,                                           
     8           36667.0d0,55000.0d0,                                           
     9           36667.0d0,55000.0d0,                                           
     &           36667.0d0,55000.0d0,                                           
     1           36667.0d0,55000.0d0,                                           
     2           36667.0d0,55000.0d0,                                           
     3           36667.0d0,55000.0d0,                                           
     4           36667.0d0,55000.0d0,                                           
     5           36667.0d0,55000.0d0,                                           
     6           36667.0d0,55000.0d0,                                           
     7           36667.0d0,55000.0d0,                                           
     8           36667.0d0,55000.0d0,                                           
     9           36667.0d0,55000.0d0,                                           
     &           36667.0d0,55000.0d0,                                           
     1           36667.0d0,55000.0d0,                                           
     2           36667.0d0,55000.0d0,                                           
     3           36667.0d0,55000.0d0,                                           
     4           36667.0d0,55000.0d0,                                           
     5           36667.0d0,55000.0d0/                                           
c eicr from PIT-1 line 25 instructions. Called "working family Credit" in NM                                          
      data eicr/.08d0,11*.1d0,2*.17d0,2*.2d0,
     &          2*.25d0,las*.25d0/
      data tab77m/  2000.0d0, 0.80d0,  4000.0d0, 1.0d0,  6000.0d0,              
     & 1.40d0,  8000.0d0, 1.80d0,                                               
     & 10000.0d0, 2.20d0, 12000.0d0, 2.60d0, 14000.0d0, 3.0d0,                  
     & 16000.0d0, 3.50d0, 20000.0d0, 4.0d0,                                     
     & 24000.0d0, 4.50d0, 28000.0d0, 5.0d0, 32000.0d0, 5.50d0,                  
     & 36000.0d0, 6.0d0, 40000.0d0, 6.50d0,                                     
     & 50000.0d0, 7.0d0, 70000.0d0, 7.50d0,100000.0d0, 8.0d0,                   
     & 200000.0d0, 8.50d0,  1.e20, 9.0d0/                                       
      data tab77s/  1000.0d0, 0.80d0,  2000.0d0, 0.80d0,                        
     & 3000.0d0, 0.90d0,  4000.0d0, 1.10d0,                                     
     & 5000.0d0, 1.30d0,  6000.0d0, 1.50d0,  7000.0d0, 1.80d0,                  
     & 8000.0d0, 2.30d0, 10000.0d0, 2.90d0,                                     
     & 12000.0d0, 3.50d0, 14000.0d0, 4.20d0, 16000.0d0, 4.90d0,                 
     & 18000.0d0, 5.60d0, 20000.0d0, 6.30d0,                                    
     & 25000.0d0, 7.0d0, 35000.0d0, 7.50d0, 50000.0d0, 8.0d0,                   
     & 100000.0d0, 8.50d0, 1.e20,  9.0d0/                                       
      data tb77sp/ 1000.0d0, .80d0,  2000.0d0, 1.0d0,  3000.0d0,                
     & 1.40d0,  4000.0d0, 1.80d0,                                               
     & 5000.0d0, 2.20d0,  6000.0d0, 2.60d0,  7000.0d0, 3.0d0,                   
     & 8000.0d0, 3.50d0, 10000.0d0, 4.0d0,                                      
     & 12000.0d0, 4.50d0, 14000.0d0, 5.0d0, 16000.0d0, 5.50d0,                  
     & 18000.0d0, 6.0d0, 20000.0d0, 6.50d0,                                     
     & 25000.0d0, 7.0d0, 35000.0d0, 7.50d0, 50000.0d0, 8.0d0,                   
     & 100000.0d0, 8.50d0,  1.e20, 9.0d0/                                       
      data tabm/                                                                
     &     2000.0d0, .0d0,  4000.0d0, .0d0,  6000.0d0, .0d0,                    
     &     8000.0d0, .0d0, 10000.0d0, .0d0, 12000.0d0, .0d0,                    
     &    14000.0d0, .0d0, 16000.0d0, .0d0, 20000.0d0, .0d0,                    
     &    24000.0d0, .0d0, 28000.0d0, .0d0, 32000.0d0, .0d0,                    
     &    36000.0d0, .0d0, 40000.0d0, .0d0, 50000.0d0, .0d0,                    
     &    70000.0d0, .0d0,100000.0d0, .0d0,200000.0d0, .0d0,                    
     &        1.e20, .0d0/                                                      
      data tabs/                                                                
     &     1000.0d0, .0d0,  2000.0d0, .0d0,  3000.0d0, .0d0,                    
     &     4000.0d0, .0d0,  5000.0d0, .0d0,  6000.0d0, .0d0,                    
     &     7000.0d0, .0d0,  8000.0d0, .0d0, 10000.0d0, .0d0,                    
     &    12000.0d0, .0d0, 14000.0d0, .0d0, 16000.0d0, .0d0,                    
     &    18000.0d0, .0d0, 20000.0d0, .0d0, 25000.0d0, .0d0,                    
     &    35000.0d0, .0d0, 50000.0d0, .0d0,100000.0d0, .0d0,                    
     &        1.e20, .0d0/                                                      
      data tabsp/                                                               
     &     1000.0d0, .0d0,  2000.0d0, .0d0,  3000.0d0, .0d0,                    
     &     4000.0d0, .0d0,  5000.0d0, .0d0,  6000.0d0, .0d0,                    
     &     7000.0d0, .0d0,  8000.0d0, .0d0, 10000.0d0, .0d0,                    
     &    12000.0d0, .0d0, 14000.0d0, .0d0, 16000.0d0, .0d0,                    
     &    18000.0d0, .0d0, 20000.0d0, .0d0, 25000.0d0, .0d0,                    
     &    35000.0d0, .0d0, 50000.0d0, .0d0,100000.0d0, .0d0,                    
     &        1.e20, .0d0/                                                      
      data tab87m/                                                              
     &     8000.0d0, 2.4d0, 16000.0d0, 3.8d0, 24000.0d0, 4.8d0,                 
     &    36000.0d0, 5.9d0, 48000.0d0, 6.9d0, 64000.0d0, 7.7d0,                 
     &        1.e20, 8.5d0/                                                     
      data tab87h/                                                              
     &     5200.0d0, 1.8d0, 10400.0d0, 3.0d0, 18000.0d0, 4.5d0,                 
     &    28000.0d0, 5.8d0, 40000.0d0, 6.9d0, 52000.0d0, 7.7d0,                 
     &        1.e20, 8.5d0/                                                     
      data tab87s/                                                              
     &     5200.0d0, 1.8d0, 10400.0d0, 3.0d0, 15600.0d0, 4.5d0,                 
     &    23400.0d0, 5.8d0, 31200.0d0, 6.9d0, 41600.0d0, 7.7d0,                 
     &        1.e20, 8.5d0/                                                     
      data tab94m/                                                              
     &     8000.0d0, 2.2d0, 16100.0d0, 3.2d0, 24000.0d0, 4.7d0,                 
     &    36000.0d0, 6.0d0, 48100.0d0, 7.1d0, 64000.0d0, 7.9d0,                 
     &        1.e20, 8.5d0/                                                     
      data tab94s/                                                              
     &     5500.0d0, 1.7d0,  6000.0d0, 2.8d0, 11000.0d0, 3.0d0,                 
     &    16000.0d0, 4.7d0, 27000.0d0, 6.0d0, 31200.0d0, 7.1d0,                 
     &    41600.0d0, 7.9d0,     1.e20, 8.5d0/                                   
      data tab94h/                                                              
     &     7000.0d0, 1.7d0, 14000.0d0, 3.2d0, 20000.0d0, 4.7d0,                 
     &    33000.0d0, 6.0d0, 48100.0d0, 7.1d0, 64000.0d0, 7.9d0,                 
     &        1.e20, 8.5d0/                                                     
c rates for 95-97  for single and head of households are the same               
      data tab95s/                                                              
     &     5000.0d0, 1.7d0,  6000.0d0, 2.5d0, 10000.0d0, 3.2d0,                 
     &    11000.0d0, 3.3d0, 15000.0d0, 4.7d0, 16000.0d0, 4.8d0,                 
     &    26000.0d0, 6.0d0, 42000.0d0, 7.1d0, 65000.0d0, 7.9d0,                 
     &        1.e20, 8.5d0/                                                     
      data tab95h/                                                              
     &     7000.0d0, 1.7d0,  8000.0d0, 3.1d0, 14000.0d0, 3.2d0,                 
     &    20000.0d0, 4.7d0, 33000.0d0, 6.0d0, 56000.0d0, 7.1d0,                 
     &    83000.0d0, 7.9d0,     1.e20, 8.5d0/                                   
      data tab95m/                                                              
     &     7000.0d0, 2.0d0,  8000.0d0, 2.3d0, 16000.0d0, 3.2d0,                 
     &    23000.0d0, 4.7d0, 24000.0d0, 4.8d0, 40000.0d0, 6.0d0,                 
     &    56000.0d0, 7.1d0, 88000.0d0, 7.9d0,     1.e20, 8.5d0/                 
      data tab95e/                                                              
     &     3000.0d0, 2.2d0,  4000.0d0, 2.3d0, 8000.0d0, 3.2d0,                  
     &    12000.0d0, 4.7d0, 20000.0d0, 6.0d0,32000.0d0, 7.1d0,                  
     &    50000.0d0, 7.9d0,     1.e20, 8.5d0/                                   
      data tab96m/                                                              
     &     7000.0d0, 1.7d0, 8000.0d0, 1.8d0, 16000.0d0, 3.2d0,
     &    24000.0d0, 4.7d0, 40000.0d0, 6.0d0, 64000.0d0, 7.1d0,                 
     &   100000.0d0, 7.9d0,     1.e20, 8.5d0/                                   
      data tab98s/                                                              
     &     5000.0d0, 1.7d0,  6000.0d0, 2.5d0, 10000.0d0, 3.2d0,                 
     &    11000.0d0, 3.3d0, 15000.0d0, 4.7d0, 16000.0d0, 4.8d0,                 
     &    26000.0d0, 6.0d0, 42000.0d0, 7.1d0, 65000.0d0, 7.9d0,                 
     &        1.e20, 8.2d0/                                                     
      data tab03s/                                                              
     &     1000.0d0, 1.6d0,  5000.0d0, 1.7d0, 6000.0d0, 2.4d0,                  
     &    11000.0d0, 3.2d0, 12000.0d0, 4.6d0,16000.0d0, 4.7d0,                  
     &    26000.0d0, 6.0d0, 27000.0d0, 7.0d0,42000.0d0, 7.1d0,                  
     &        1.e20, 7.7d0/                                                     
      data tab04s/                                                              
     &     5000.0d0, 1.7d0,   6000.0d0, 2.4d0,  11000.0d0, 3.2d0,               
     &    16000.0d0, 4.7d0,  26000.0d0, 6.0d0,      1.e20, 6.8d0/               
      data tab05s/                                                              
     &     5500.0d0,  1.7d0, 11000.0d0, 3.2d0,  16000.0d0, 4.7d0,               
     &        1.e20,  5.7d0/                                                    
      data tab06s/                                                              
     &     5500.0d0,  1.7d0, 11000.0d0, 3.2d0,  16000.0d0, 4.7d0,               
     &        1.e20,  5.3d0/                                                    
      data tab08s/                                                              
     &     5500.0d0, 1.7d0,  11000.0d0, 3.2d0,  16000.0d0, 4.7d0,               
     &        1.e20, 4.9d0/                                                     
      data tab21s/                                                              
     &     5500.0d0, 1.7d0,  11000.0d0, 3.2d0,  16000.0d0, 4.7d0,               
     &   210000.0d0, 4.9d0,    1.e20, 5.9d0/                                    
      data tab98h/                                                              
     &     7000.0d0, 1.7d0,   8000.0d0, 3.1d0,  14000.0d0, 3.2d0,               
     &    20000.0d0, 4.7d0,  33000.0d0, 6.0d0,  56000.0d0, 7.1d0,               
     &    83000.0d0, 7.9d0,      1.e20, 8.2d0/                                  
      data tab03h/                                                              
     &     7000.0d0, 1.7d0,  14000.0d0, 3.2d0, 20000.0d0, 4.7d0,                
     &    33000.0d0, 6.0d0,  53000.0d0, 7.1d0,     1.e20, 7.7d0/                
      data tab04h/                                                              
     &     7000.0d0, 1.7d0,  14000.0d0, 3.2d0, 20000.0d0, 4.7d0,                
     &    33000.0d0, 6.0d0,      1.e20,  6.8d0/                                 
      data tab05h/                                                              
     &     7000.0d0, 1.7d0,  14000.0d0, 3.2d0, 20000.0d0, 4.7d0,                
     &        1.e20, 5.7d0/                                                     
      data tab98m/                                                              
     &     7000.0d0, 1.7d0,   8000.0d0, 1.8d0, 16000.0d0, 3.2d0,                
     &    24000.0d0, 4.7d0,  40000.0d0, 6.0d0, 64000.0d0, 7.1d0,                
     &   100000.0d0, 7.9d0,      1.e20, 8.2d0/                                  
      data tab03m/                                                              
     &     7000.0d0, 1.7d0,   8000.0d0, 3.1d0, 16000.0d0, 3.2d0,                
     &    23000.0d0, 4.7d0,  40000.0d0, 6.0d0, 63000.0d0, 7.1d0,                
     &        1.e20, 7.7d0/                                                     
      data tab04m/                                                              
     &     8000.0d0, 1.7d0,  16000.0d0, 3.2d0, 24000.0d0, 4.7d0,                
     &    40000.0d0, 6.0d0,      1.e20, 6.8d0/                                  
      data tab05m/                                                              
     &     8000.0d0, 1.7d0, 16000.0d0, 3.2d0, 24000.0d0, 4.70d0,                
     &        1.e20, 5.7d0/                                                     
      data tab06m/                                                              
     &     8000.0d0, 1.7d0, 16000.0d0, 3.2d0, 24000.0d0, 4.7d0,                 
     &        1.e20, 5.3d0/                                                     
      data tab08m/                                                              
     &     8000.0d0, 1.7d0, 16000.0d0, 3.2d0, 24000.0d0, 4.7d0,                 
     &     1.e20   , 4.9d0/                                                     
      data tab21m/                                                              
     &     8000.0d0, 1.7d0, 16000.0d0, 3.2d0, 24000.0d0, 4.7d0,                 
     &   315000.0d0, 4.9d0, 1.e20   , 5.9d0/                                    
      dimension tab25s(2,6),tab25m(2,6)
      data tab25s/5500,1.5d0, 16500,3.2d0,33500,4.3d0,
     &           66500,4.7d0,210000,4.9d0, 1d20,5.9d0/
      data tab25m/8000,1.5d0, 25000,3.2d0,50000,4.3d0,
     &          100000,4.7d0,315000,4.9d0, 1d20,5.9d0/

      data eldm85/                                                              
     &  30000.0d0, 6000.0d0, 33000.0d0, 5000.0d0, 36000.0d0, 4000.0d0,          
     &  39000.0d0, 3000.0d0, 42000.0d0, 2000.0d0, 45000.0d0, 1000.0d0,          
     &      1.e20,     .0d0/                                                    
      data elds85/                                                              
     &  18000.0d0, 6000.0d0, 19500.0d0, 5000.0d0, 21000.0d0, 4000.0d0,          
     &  22500.0d0, 3000.0d0, 24000.0d0, 2000.0d0, 25500.0d0, 1000.0d0,          
     &      1.e20,     .0d0/                                                    
      data eldp85/                                                              
     &  15000.0d0, 6000.0d0, 16500.0d0, 5000.0d0, 18000.0d0, 4000.0d0,          
     &  19500.0d0, 3000.0d0, 21000.0d0, 2000.0d0, 22500.0d0, 1000.0d0,          
     &      1.e20,     .0d0/                                                    
      data eldm87/                                                              
     &   30000.0d0, 8000.0d0, 33000.0d0, 7000.0d0, 36000.0d0, 6000.0d0,         
     &   39000.0d0, 5000.0d0, 42000.0d0, 4000.0d0, 45000.0d0, 3000.0d0,         
     &   48000.0d0, 2000.0d0, 51000.0d0, 1000.0d0,  1.e20,        .0d0/         
      data elds87/                                                              
     &   18000.0d0, 8000.0d0, 19500.0d0, 7000.0d0, 21000.0d0, 6000.0d0,         
     &   22500.0d0, 5000.0d0, 24000.0d0, 4000.0d0, 25500.0d0, 3000.0d0,         
     &   27000.0d0, 2000.0d0, 28500.0d0, 1000.0d0,  1.e20,        .0d0/         
      data eldp87/                                                              
     &   15000.0d0, 8000.0d0, 16500.0d0, 7000.0d0, 18000.0d0, 6000.0d0,         
     &   19500.0d0, 5000.0d0, 21000.0d0, 4000.0d0, 22500.0d0, 3000.0d0,         
     &   24000.0d0, 2000.0d0, 25500.0d0, 1000.0d0,  1.e20,        .0d0/         
c from form RC-6
      data proptb /                                                             
     &     1000.0d0, 20.0d0, 2000.0d0, 25.0d0, 3000.0d0, 30.0d0,                
     &     4000.0d0, 35.0d0, 5000.0d0, 40.0d0, 6000.0d0, 45.0d0,                
     &     7000.0d0, 50.0d0, 8000.0d0, 55.0d0, 9000.0d0, 60.0d0,                
     &    10000.0d0, 75.0d0,11000.0d0, 90.0d0,12000.0d0,105.0d0,                
     &    13000.0d0,120.0d0,14000.0d0,135.0d0,15000.0d0,150.0d0,                
     &    16000.0d0,180.0d0,  1.e20, 0.0d0/                                     
      data low77/                                                               
     &     501.0d0, 87.0d0,103.0d0,115.0d0,125.0d0,132.0d0,209.0d0,             
     &    1001.0d0,102.0d0,131.0d0,152.0d0,172.0d0,187.0d0,307.0d0,             
     &    1501.0d0, 91.0d0,127.0d0,156.0d0,184.0d0,204.0d0,347.0d0,             
     &    2001.0d0, 68.0d0,111.0d0,146.0d0,183.0d0,209.0d0,362.0d0,             
     &    2501.0d0, 39.0d0, 89.0d0,128.0d0,173.0d0,203.0d0,363.0d0,             
     &    3001.0d0, 10.0d0, 60.0d0,106.0d0,157.0d0,192.0d0,354.0d0,             
     &    3501.0d0,  5.0d0, 29.0d0, 79.0d0,137.0d0,177.0d0,336.0d0,             
     &    4001.0d0,  3.0d0,  5.0d0, 49.0d0,115.0d0,158.0d0,314.0d0,             
     &    4501.0d0,   0.0d0, 4.0d0, 17.0d0, 89.0d0,136.0d0,288.0d0,             
     &    5001.0d0,   0.0d0, 3.0d0,  8.0d0, 62.0d0,113.0d0,255.0d0,             
     &    5501.0d0,   0.0d0, 0.0d0,  4.0d0, 33.0d0, 89.0d0,220.0d0,             
     &    6001.0d0,   0.0d0, 0.0d0,  3.0d0, 13.0d0, 62.0d0,183.0d0,             
     &    6501.0d0,   0.0d0, 0.0d0,  0.0d0,  7.0d0, 34.0d0,143.0d0,             
     &    7001.0d0,   0.0d0, 0.0d0,  0.0d0,  3.0d0, 15.0d0,112.0d0,             
     &    7501.0d0,   0.0d0, 0.0d0,  0.0d0,  0.0d0,  8.0d0, 83.0d0,             
     &    8001.0d0,   0.0d0, 0.0d0,  0.0d0,  0.0d0,  4.0d0, 52.0d0,             
     &    8501.0d0,   0.0d0, 0.0d0,  0.0d0,  0.0d0,  0.0d0, 21.0d0,             
     &    9001.0d0,   0.0d0, 0.0d0,  0.0d0,  0.0d0,  0.0d0,  5.0d0,             
     &       1.e20,    .0d0,  .0d0,   .0d0,   .0d0,   .0d0,   .0d0/             
      data low81/                                                               
     &   501.0d0, 105.0d0, 120.0d0, 130.0d0, 140.0d0, 150.0d0, 230.0d0,         
     &  1001.0d0, 130.0d0, 155.0d0, 180.0d0, 205.0d0, 225.0d0, 325.0d0,         
     &  1501.0d0, 120.0d0, 160.0d0, 195.0d0, 230.0d0, 250.0d0, 355.0d0,         
     &  2001.0d0, 110.0d0, 155.0d0, 190.0d0, 235.0d0, 265.0d0, 370.0d0,         
     &  2501.0d0,  80.0d0, 135.0d0, 180.0d0, 225.0d0, 260.0d0, 375.0d0,         
     &  3001.0d0,  50.0d0, 110.0d0, 160.0d0, 215.0d0, 245.0d0, 365.0d0,         
     &  3501.0d0,  30.0d0,  80.0d0, 135.0d0, 200.0d0, 240.0d0, 345.0d0,         
     &  4001.0d0,  20.0d0,  50.0d0, 105.0d0, 185.0d0, 230.0d0, 320.0d0,         
     &  4501.0d0,  10.0d0,  30.0d0,  75.0d0, 160.0d0, 210.0d0, 290.0d0,         
     &  5001.0d0,   5.0d0,  15.0d0,  50.0d0, 135.0d0, 190.0d0, 270.0d0,         
     &  5501.0d0,   0.0d0,  10.0d0,  30.0d0, 115.0d0, 160.0d0, 230.0d0,         
     &  6001.0d0,   0.0d0,   5.0d0,  15.0d0,  80.0d0, 140.0d0, 190.0d0,         
     &  6501.0d0,   0.0d0,   0.0d0,  10.0d0,  50.0d0, 120.0d0, 150.0d0,         
     &  7001.0d0,   0.0d0,   0.0d0,   5.0d0,  35.0d0,  95.0d0, 120.0d0,         
     &  7501.0d0,   0.0d0,   0.0d0,   0.0d0,  25.0d0,  65.0d0,  90.0d0,         
     &  8001.0d0, 3*0.0d0,  15.0d0,  40.0d0,  60.0d0,                           
     &  8501.0d0, 3*0.0d0,   5.0d0,  25.0d0,  45.0d0,                           
     &  9001.0d0, 4*0.0d0,  15.0d0,  30.0d0,                                    
     &  9501.0d0, 4*0.0d0,   5.0d0,  20.0d0,                                    
     & 10001.0d0, 5*0.0d0,  10.0d0, 1.e20,6*0.0d0/                              
      data low94/                                                               
     &  501.0d0, 120.0d0, 150.0d0, 175.0d0, 200.0d0, 225.0d0, 320.0d0,          
     & 1001.0d0, 135.0d0, 185.0d0, 225.0d0, 265.0d0, 300.0d0, 415.0d0,          
     & 1501.0d0, 135.0d0, 190.0d0, 235.0d0, 290.0d0, 325.0d0, 435.0d0,          
     & 2001.0d0, 135.0d0, 190.0d0, 235.0d0, 290.0d0, 325.0d0, 450.0d0,          
     & 2501.0d0, 135.0d0, 190.0d0, 240.0d0, 290.0d0, 325.0d0, 450.0d0,          
     & 3001.0d0, 135.0d0, 190.0d0, 240.0d0, 290.0d0, 325.0d0, 450.0d0,          
     & 3501.0d0, 135.0d0, 190.0d0, 240.0d0, 290.0d0, 325.0d0, 450.0d0,          
     & 4001.0d0, 135.0d0, 190.0d0, 240.0d0, 300.0d0, 335.0d0, 450.0d0,          
     & 4501.0d0, 135.0d0, 190.0d0, 240.0d0, 300.0d0, 355.0d0, 450.0d0,          
     & 5001.0d0, 115.0d0, 150.0d0, 205.0d0, 300.0d0, 355.0d0, 450.0d0,          
     & 5501.0d0,  95.0d0, 130.0d0, 165.0d0, 260.0d0, 355.0d0, 430.0d0,          
     & 6001.0d0,  75.0d0, 110.0d0, 145.0d0, 220.0d0, 315.0d0, 410.0d0,          
     & 6501.0d0,  55.0d0,  90.0d0, 125.0d0, 180.0d0, 275.0d0, 370.0d0,          
     & 7001.0d0,  35.0d0,  70.0d0, 105.0d0, 140.0d0, 235.0d0, 330.0d0,          
     & 7501.0d0,  15.0d0,  50.0d0,  85.0d0, 120.0d0, 195.0d0, 290.0d0,          
     & 8001.0d0,  10.0d0,  20.0d0,  50.0d0,  80.0d0, 130.0d0, 220.0d0,          
     & 8501.0d0,  10.0d0,  20.0d0,  30.0d0,  60.0d0,  90.0d0, 180.0d0,          
     & 9001.0d0,  10.0d0,  20.0d0,  30.0d0,  40.0d0,  70.0d0, 140.0d0,          
     & 9501.0d0,  10.0d0,  20.0d0,  30.0d0,  40.0d0,  60.0d0, 100.0d0,          
     &10001.0d0,  10.0d0,  20.0d0,  30.0d0,  40.0d0,  50.0d0,  80.0d0,          
     &11501.0d0,  10.0d0,  20.0d0,  30.0d0,  40.0d0,  50.0d0,  60.0d0,          
     &14001.0d0,   5.0d0,  10.0d0,  15.0d0,  20.0d0,  25.0d0,  30.0d0,          
     &            1.e20,   6*0.0d0/                                             
      data low98/                                                               
     &  501.0d0, 120.0d0, 160.0d0, 200.0d0, 240.0d0, 280.0d0, 320.0d0,          
     & 1001.0d0, 135.0d0, 195.0d0, 250.0d0, 310.0d0, 350.0d0, 415.0d0,          
     & 1501.0d0, 135.0d0, 195.0d0, 250.0d0, 310.0d0, 350.0d0, 435.0d0,          
     & 3501.0d0, 135.0d0, 195.0d0, 250.0d0, 310.0d0, 350.0d0, 450.0d0,          
     & 4501.0d0, 135.0d0, 195.0d0, 250.0d0, 310.0d0, 355.0d0, 450.0d0,          
     & 5001.0d0, 125.0d0, 190.0d0, 240.0d0, 305.0d0, 355.0d0, 450.0d0,          
     & 5501.0d0, 115.0d0, 175.0d0, 230.0d0, 295.0d0, 355.0d0, 430.0d0,          
     & 6001.0d0, 105.0d0, 155.0d0, 210.0d0, 260.0d0, 315.0d0, 410.0d0,          
     & 7001.0d0,  90.0d0, 130.0d0, 170.0d0, 220.0d0, 275.0d0, 370.0d0,          
     & 8001.0d0,  80.0d0, 115.0d0, 145.0d0, 180.0d0, 225.0d0, 295.0d0,          
     & 9001.0d0,  70.0d0, 105.0d0, 135.0d0, 170.0d0, 195.0d0, 240.0d0,          
     &10001.0d0,  65.0d0,  95.0d0, 115.0d0, 145.0d0, 175.0d0, 205.0d0,          
     &11001.0d0,  60.0d0,  80.0d0, 100.0d0, 130.0d0, 155.0d0, 185.0d0,          
     &12001.0d0,  55.0d0,  70.0d0,  90.0d0, 110.0d0, 135.0d0, 160.0d0,          
     &14001.0d0,  50.0d0,  65.0d0,  85.0d0, 100.0d0, 115.0d0, 140.0d0,          
     &15001.0d0,  45.0d0,  60.0d0,  75.0d0,  90.0d0, 105.0d0, 120.0d0,          
     &16001.0d0,  40.0d0,  55.0d0,  70.0d0,  85.0d0,  95.0d0, 110.0d0,          
     &17001.0d0,  35.0d0,  50.0d0,  65.0d0,  80.0d0,  85.0d0, 105.0d0,          
     &18001.0d0,  30.0d0,  45.0d0,  60.0d0,  70.0d0,  80.0d0,  95.0d0,          
     &19001.0d0,  25.0d0,  35.0d0,  50.0d0,  60.0d0,  70.0d0,  80.0d0,          
     &20001.0d0,  20.0d0,  30.0d0,  40.0d0,  50.0d0,  60.0d0,  65.0d0,          
     &21001.0d0,  15.0d0,  25.0d0,  30.0d0,  40.0d0,  50.0d0,  55.0d0,          
     &22001.0d0,  10.0d0,  20.0d0,  25.0d0,  35.0d0,  40.0d0,  45.0d0,          
     & 1.e20,6* 0.0d0/                                                          
c Low income comphrehensive tax rebate form RC-5 
      data low21/                                                              
     & 1001.0d0, 195.0d0, 260.0d0, 325.0d0, 390.0d0, 455.0d0, 520.0d0,          
     & 1501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 675.0d0,          
     & 2501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 705.0d0,          
     & 7501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 730.0d0,          
     & 8001.0d0, 205.0d0, 310.0d0, 390.0d0, 495.0d0, 575.0d0, 730.0d0,          
     & 9001.0d0, 185.0d0, 285.0d0, 375.0d0, 480.0d0, 575.0d0, 700.0d0,          
     &10001.0d0, 170.0d0, 250.0d0, 340.0d0, 425.0d0, 510.0d0, 665.0d0,          
     &11501.0d0, 145.0d0, 210.0d0, 275.0d0, 360.0d0, 445.0d0, 600.0d0,          
     &13001.0d0, 130.0d0, 185.0d0, 235.0d0, 295.0d0, 365.0d0, 480.0d0,          
     &14501.0d0, 115.0d0, 170.0d0, 220.0d0, 275.0d0, 315.0d0, 390.0d0,          
     &16501.0d0, 105.0d0, 155.0d0, 185.0d0, 235.0d0, 285.0d0, 335.0d0,          
     &18001.0d0, 100.0d0, 130.0d0, 165.0d0, 210.0d0, 250.0d0, 300.0d0,          
     &19501.0d0,  90.0d0, 115.0d0, 145.0d0, 180.0d0, 220.0d0, 260.0d0,          
     &21001.0d0,  80.0d0, 105.0d0, 140.0d0, 165.0d0, 185.0d0, 230.0d0,          
     &23001.0d0,  80.0d0, 105.0d0, 140.0d0, 165.0d0, 185.0d0, 230.0d0,          
     &24501.0d0,  75.0d0, 100.0d0, 120.0d0, 145.0d0, 170.0d0, 195.0d0,          
     &26001.0d0,  65.0d0,  90.0d0, 115.0d0, 140.0d0, 155.0d0, 180.0d0,          
     &27501.0d0,  55.0d0,  80.0d0, 105.0d0, 130.0d0, 140.0d0, 170.0d0,          
     &29501.0d0,  50.0d0,  75.0d0, 100.0d0, 115.0d0, 130.0d0, 155.0d0,          
     &31001.0d0,  40.0d0,  55.0d0,  80.0d0, 100.0d0, 115.0d0, 130.0d0,          
     &32501.0d0,  35.0d0,  50.0d0,  65.0d0,  80.0d0, 100.0d0, 105.0d0,          
     &34001.0d0,  25.0d0,  40.0d0,  50.0d0,  65.0d0,  80.0d0,  90.0d0,          
     &36001.0d0,  15.0d0,  35.0d0,  40.0d0,  55.0d0,  65.0d0,  75.0d0,          
     & 1.e20,6* 0.0d0/                                                          
       
      data l77/38*0.0d0/                                                        
      data l81/42*0.0d0/                                                        
      data l94/46*0.0d0/                                                        
c      data std84/2230.,3400.,1700.,2230.,3400.,1700.,2230./                    
c      data std85/2390.,3540.,1770.,2390.,3540.,1770.,2390./                    
      data std86/3000.0d0,4000.0d0,2000.0d0,3500.0d0,4000.0d0,                  
     & 2000.0d0,3500.0d0/                                                       
      data std90/3250.0d0,5450.0d0,2725.0d0,4750.0d0,5450.0d0,                  
     & 2725.0d0,4750.0d0/                                                       
c IRC 63(c)(5) and (f), annual amounts as in law87.
      data depmin/550,3*600,3*650,3*700,3*750,2*800,2*850,
     &            900,4*950,2*1000,4*1050,3*1100/
      data unmar/850,2*900,2*950,2*1000,2*1050,2*1100,2*1150,
     & 1200,2*1250,1300,1350,2*1400,2*1450,1500,4*1550,1600,
     & 2*1650,1700/
      data wed/650,2*700,2*750,2*800,3*850,2*900,2*950,2*1000,
     & 2*1050,2*1100,2*1150,2*1200,3*1250,3*1300,1350/
      data xmp/2*750.0d0,5*1000.0d0,2*0.0d0,4*2000.0d0,
     & 2050.0d0,9*0.0d0/                                                        
      data food/2*0.0d0,2*40.0d0,5*45.0d0,4*52.50d0/                            
      data foods/6000.0d0,52.50d0, 9000.0d0,38.0d0,10500.0d0,                   
     & 14.0d0,1.e20,0.0d0/                                                      
      data foodm/9000.0d0,52.50d0,14000.0d0,38.0d0,16000.0d0,                   
     & 14.0d0,1.e20,0.0d0/                                                      
      data amed/4*5.0d0,9*7.50d0,5*0.0d0/                                       
      data adf/4*1.0d0,.74410d0,.66410d0,4*.8670d0,8*1.0d0/                     
      data chlim/                                                               
     & 9*13936.0d0,   15808.0d0,  5*17680.0d0,  18200.0d0,                  
     & 20317.d0,10*21424.d0,27248.0d0,16*30160.d0,las*30160.d0/                 
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      fagi=c(2)-.0015d0                                  
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      if(law.le.1986) then                                                      
        do 10 i=1,19                                                            
          tabs(2,i)=(nint(10.*tab77s(2,i)*adf(law)))/10.                        
          tabm(2,i)=(nint(10.*tab77m(2,i)*adf(law)))/10.                        
          tabsp(2,i)=(nint(10.*tb77sp(2,i)*adf(law)))/10.                       
10      continue                                                                
        if(law.ge.1983) then                                                    
          tabs(2,14)=5.6                                                        
          tabm(2,14)=5.6                                                        
          tabsp(2,14)=5.6                                                       
        endif                                                                   
      endif                                                                     
c     AGI                                                                       
c Only eligibility uses rounded AGI. Keep the dividend marker
c out of both the 2006 phaseout and taxable income.
      clean=c(2)
      if(law.eq.2006) then
         clean=cleanfagi(d,c)
         fagi=clean
      endif
      agi=clean-d(22)
c Social Security Benefits are not taxable in NM 1984-1989,2022+                      
      if(law.ge.1984.and.law.le.1989) then 
         agi = agi + c(79)    
      else if(law.ge.2022) then 
         if(mst.eq.1) then
             if(fagi.lt.100000d0) agi=agi-c(79)
         else
             if(fagi.lt.150000d0/sep) agi=agi-c(79)
         endif
      endif
c Net Capital gains deduction                                                   
      cgded = 0.d0                                                              
      if(c(6).gt.0) then                                                   
        if(in(law,1999,2002)) then
           cgded = min(c(6),1000.0d0)         
        elseif(law.eq.2003) then 
           cgded = min(c(6),max(1000.0d0,.1*c(6)))        
        elseif(law.eq.2004) then
           cgded = min(c(6),max(1000.0d0,.2*c(6)))        
        elseif(law.eq.2005) then
           cgded = min(c(6),max(1000.0d0,.3*c(6)))        
        elseif(in(law,2006,2019)) then      
           cgded = min(c(6),max(1000.0d0,.5*c(6)))
        elseif(law.ge.2020) then                                         
c 7-2-34(D): net capital gain as in IRC 1222(11), LTCG over net STCL
           ancg = max(0d0,min(d(70),d(70)+d(68))+d(18))
           cgded = min(ancg,max(1000.0d0,.4*ancg))
        endif  
      endif                                                                     
      cgded = cgded/sep                                                         
c cgded moved to taxinc
c NM itemized deductions
      xitded = 0.
c A dependent is one filer for the age or blindness test.
      nold = int(min(d(10)+d(9),max(1d0,d(7))))
c Option 79 changes the year of the deduction, not the election.
c Keep New Mexico's own 1986-90 amounts below.
      statebasic=c(3)
      if(law.ne.int(d(101)).or.in(law,2010,2020)) then
         if(law.le.1985) then
c Federal zero bracket amounts (Form 1040 rate schedules).
            nf=mstsurv(mst)
            statebasic=filing(nf,2300.,3400.,2300.,1700.)
            if(law.le.1978)
     &         statebasic=filing(nf,2200.,3200.,2200.,1600.)
            if(law.eq.1985)
     &         statebasic=filing(nf,2390.,3540.,2390.,1770.)
         elseif(law.ge.1991) then
            nf=int(filing(mstsurv(mst),1.,2.,3.,2.))
            statebasic=zbrack(nf,law)/sep
c Limit only the basic amount for a claimed dependent.
            if(d(105).gt.0d0) then
c Use this return's wages, signed business income and taxable
c fellowship, less its federal self-employment tax deduction.
               earned=d(11)+d(17)+sum(d(211:212))+sum(d(214:215))
     &                +max(0d0,d(21))
               if(in(int(d(101)),2011,2012)) then
                  earned=earned-c(214)
               elseif(d(101).ge.1990) then
                  earned=earned-.5d0*c(175)
               endif
               plus=0d0
               if(law.ge.1998) plus=250d0
               if(law.ge.2006) plus=300d0
               if(law.ge.2013) plus=350d0
               statebasic=min(statebasic,max(depmin(law),
     &                        earned+plus))
            endif
            extra=unmar(law)
            if(nf.eq.2) extra=wed(law)
            statebasic=statebasic+(d(9)+d(10))*extra
c In 2008 and 2009 property tax counted in the federal amount.
            if(in(law,2008,2009)) statebasic=statebasic+
     &         min(max(0d0,d51),max(1d0,d(7))*500d0)
         endif
      endif
c What the filer could have claimed, itemizing or not (line 10).
      couldstd=statebasic
      if(law.eq.int(d(101))) statebasic=c(3)
c PIT-1 (1996), line 11 takes the federal amount. SB 10 (2010 special
c session), sections 7 and 14, starts the exclusion in 2010.
      if(in(law,1996,2009).and.c(26).gt.0) then
         xitded = c(24)
      elseif(c(26).gt.0) then
c        calculate federal standard deduction amount
         fsded = 0.d0
c The worksheet is in the booklets since 2011. In 2010, line 8
c takes all of Schedule A line 5 back.
         if(in(law,2011,2020)) fsded=couldstd
         if(in(law,2011,2017)) fsded=max(0d0,couldstd+extnd(75))
         if(law.eq.2021) then
            m = mstsurv(mst)
c PIT-1 line 10 uses the standard deduction before itemizing.
c https://realfile.tax.newmexico.gov/2021pit-1-ins.pdf#page=23
c https://www.irs.gov/pub/irs-prior/p929--2021.pdf#page=7
            if(d(101).ne.2021) then
               fsded=couldstd
            else if(d(105).gt.0d0) then
c The federal worksheet caps the basic amount before adding age.
               fsded = c(244)
            else if(m.eq.2.or.m.eq.5) then
               fsded = 25100.d0 + nold * 1350.d0
            else if(m.eq.4) then
               fsded = 18800.d0 + nold * 1700.d0
            else if(sep.eq.2) then
               fsded = 12550.d0 + nold * 1350.d0
            else
               fsded = 12550.d0 + nold * 1700.d0
            endif
         endif
c A separate filer whose spouse itemizes could claim nothing (IRC
c 63(c)(6)(A)).
         if(sep.eq.2.and.int(extnd(51)).eq.2) fsded=0d0
c        follow NM Line 10 Worksheet
         xline1 = d(50)
         xline2 = d(50) + d(51)
         xline3 = 0.d0
         if(xline2.gt.0.d0) xline3 = xline1 / xline2
         xline4 = min(xline2, 10.d3/sep)
c SB 10 (2010) takes out the state tax of Schedule A line 5. IRC
c 164(b)(6) first caps it in federal 2018, whatever the state law.
         if(in(law,2010,2017).and.int(d(101)).lt.2018) then
c c(215) is that line.
            xline4 = max(0.d0,c(215))
c Worksheet lines 3-5: scale it as IRC 68 cut Schedule A.
            xline3 = 1.d0
            if(law.ge.2013.and.c(30).gt.0.d0)
     &         xline3 = min(1.d0,c(24)/c(30))
         endif
         xline5 = xline4 * xline3
         xline6 = min(xline4, xline5)
         xline7 = fsded
         xline8 = c(24)
         xline9 = max(0.d0, xline8 - xline7)
         xline10= min(xline6, xline9)
         xitded = c(24)-xline10
      endif
c Standard Deduction
      stded = 0.d0                                                            
      if(law.le.1985) then                                       
        stded=statebasic
      elseif(law.ge.1986.and.law.le.1989) then                                 
        stded=std86(mst)                                                        
      elseif(law.eq.1990) then                                                 
        stded=std90(mst)
      elseif(in(law,1991,2024)) then 
        stded=c(3)
c PIT-1 line 12 follows the federal election: an itemizer, or the
c separate filer whose spouse itemizes, has no standard deduction.
        if(law.ne.int(d(101))) then
           stded=statebasic
           if(c(26).gt.0d0.or.(sep.eq.2.and.int(extnd(51)).eq.2))
     &        stded=0d0
c d(4) at -2 is the trial with the standard deduction. Before 1987
c c(26) is set there too for a claimed filer's unused zero bracket.
           if(d(4).eq.-2d0) then
              stded=statebasic
              xitded=0d0
           endif
        endif
      elseif(law.ge.2025) then 
        stded=c(177) 
      endif                                                                     
c A later federal return can carry a child credit in c(81).
      if(in(law,1982,1985).and.law.eq.int(d(101)))
     &   stded=stded+c(81)
      deduc = max(xitded,stded)                                                 

c Exemptions                                                                    
c NMSA 7-2-2 and 7-2-5.8 count people. Before 1987 c(68)
c also counts age and blindness, which PIT-ADJ handles below.
      people=c(68)
      if(law.ne.int(d(101))) people=d(7)+d(8)
c IRC 151(d)(5) suspends personal exemptions even when option 79
c pairs New Mexico law with a federal return from before 2018.
      if(law.ge.2018) then
        exemp=0.d0
      else if(law.eq.1984.or.law.eq.1985.or.law.ge.1991) then
        if(law.eq.int(d(101))) then
          exemp=c(83)
        elseif(law.le.1985) then
c Form 1040 through 1985 predates the table in exem().
          exemp=1000d0*people
          if(law.eq.1985) exemp=1040d0*people
        else
          perex=exem(law)
          exemp=people*perex
          base=cleanfagi(d,c)
          call applypep(law,mstsurv(mst),sep,base,base,
     &         stepcent(base),0d0,perex,exemp,pepsteps,threshold)
        endif
      else                                                                      
        exemp=xmp(law)*c(68)                                               
      endif                                                                     
c Exemption for Persons 65 or older or blind (Form ADJ-5)
      elded = 0.                                                                
      if(mst.eq.1)mstat=1                                                       
      if(mst.eq.3.or.mst.eq.6)mstat=2                                           
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)mstat=3                   
      if(d(9)+d(10).gt.0.) then         
       if(law.ge.1981.and.law.le.1984) then                                     
        elded=6000*d(9)                                                      
       else if(law.eq.1985.or.law.eq.1986) then                                 
        if(mstat.eq.2)elded=tablki(eldp85,7,fagi,d)*d(9)                   
        if(mstat.eq.1)elded=tablki(elds85,7,fagi,d)*d(9)                   
        if(mstat.eq.3)elded=tablki(eldm85,7,fagi,d)*d(9)                   
       else if(law.ge.1987) then                                                
        if(mstat.eq.2)elded=eldsnm(eldp87,fagi,d,c,law)*nold
        if(mstat.eq.1)elded=eldsnm(elds87,fagi,d,c,law)*nold
        if(mstat.eq.3)elded=eldsnm(eldm87,fagi,d,c,law)*nold
       endif                                                                    
      endif                                                                     
      exemp=exemp+elded
c since 2006 low- and middle-income tax exemption (additional)                  
c Form PIT-1 instructions page 25 in 2022
      if(law.ge.2006) then                                                      
        if(mst.eq.1) agilow = exlow(1,law)                                      
        if(mst.ne.1) agilow = exlow(2,law)/sep                                  
c HB 410 (2005) sec. 5 includes the 2006 limits. The separate one
c is $20,333, not half of $40,667. PIT-1 rounds to whole dollars.
        agilowtest=clean
        if(law.eq.2006) then
           if(sep.eq.2) agilow=20333d0
           agilowtest=wcent(clean,d)
           if(int(extnd(88)).gt.0) agilowtest=wdollar(clean,d)
        endif
        if(agilowtest.le.agilow) then
         if(law.eq.2006)phase = filing(mst,16000.,24000.,24000.,12000.)         
         if(law.ge.2007)phase = filing(mst,20000.,30000.,30000.,15000.)         
         perc  = filing(mst,.15,.1,.1,.2)                                       
         exemp = exemp +                                                        
     &   people*max(0.0d0,2500. - perc*max(0.0d0,clean-phase))
        endif                                                                   
      endif
c A dependent keeps only the 1987+ PIT-ADJ exemption (7-2-5.2 C).
c https://realfile.tax.newmexico.gov/2019pit-adj-ins.pdf#page=4
      if(d(105).gt.0d0) exemp = xif(law.ge.1987,elded)
c Medical Care Expenses - New in 2000                                           
      med = 0.                                                                  
      if(law.ge.2000) then                                                      
        if(c(26).lt.1.0d0) then                                            
          medexp=d(47)+d(48)+d(49)                                     
        else                                                                    
          medexp=d(47)+d(48)+d(49)-c(20)                          
        endif                       
        fagi=clean
        if(law.eq.2006) fagi=agilowtest
        if(medexp.gt.0) then
           if(mst.eq.4.or.mst.eq.7) then                                        
              if(fagi.lt.20000) med=.25*medexp                                   
              if(fagi.ge.20000.and.fagi.lt.50000) med=.15*medexp                  
              if(fagi.ge.50000) med=.1*medexp                                    
           else if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                       
              if(fagi.lt.15000) med=.25*medexp                                   
              if(fagi.ge.15000.and.fagi.lt.35000) med=.15*medexp                  
              if(fagi.ge.35000) med=.1*medexp                                    
           else                                                                 
              if(fagi.lt.30000) med=.25*medexp                                   
              if(fagi.ge.30000.and.fagi.lt.70000) med=.15*medexp                  
              if(fagi.ge.70000) med=.1*medexp                                    
           endif                                                                
        endif                                                                   
      endif     
c 2019+ Deduction for Certain Dependents for hoh or joint                       
c Taxable Income                                                                
      cerdep = 0.d0                                                             
c PIT-1 line 13 excludes surviving spouses carried as heads.
      if(law.ge.2019.and.d(105).eq.0d0.and.
     *   (mstsurv(mst).eq.4.or.mst.eq.2)) then
         cerdep = 4000.*max(0.0d0,d(8)-1.)                                   
      endif                                                                     
      taxinc=max(0.0d0,agi-cgded-deduc-exemp-med-cerdep)                      
c Statax Calculation                                                            
c before 1986                                                                   
      if(law.le.1986) then                                                      
        if(mstat.eq.1)                                                          
     &   call look(tabs,taxinc,19,n,statax,1.0d00,0.0d0,rt,d)                
        if(mstat.eq.2)                                                          
     &   call look(tabsp,taxinc,19,n,statax,1.0d00,0.0d0,rt,d)               
        if(mstat.eq.3)                                                          
     &   call look(tabm,taxinc,19,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.le.2005) then                                                 
c 1986 - 2005                                                                   
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)mstat=3                             
        if(mst.eq.4.or.mst.eq.7)mstat=2                                         
        if(mst.eq.1)mstat=1                                                     
c single                                                                        
        if(mstat.eq.1) then                                                     
           if(law.ge.1987.and.law.le.1993) then                                 
             call look(tab87s,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.eq.1994) then                                            
             call look(tab94s,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.ge.1995.and.law.le.1997) then                            
             call look(tab95s,taxinc,10,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.ge.1998.and.law.le.2002) then                            
             call look(tab98s,taxinc,10,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.2003) then                                            
             call look(tab03s,taxinc,10,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.2004) then                                            
             call look(tab04s,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.eq.2005) then                                            
             call look(tab05s,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)           
           endif                                                                
c head of household                                                             
        else if(mstat.eq.2) then                                                
           if(law.ge.1987.and.law.le.1993) then                                 
              call look(tab87h,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.1994) then                                            
              call look(tab94h,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.ge.1995.and.law.le.1997) then                            
              call look(tab95h,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.ge.1998.and.law.le.2002) then                            
              call look(tab98h,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.2003) then                                            
              call look(tab03h,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.2004) then                                            
              call look(tab04h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)          
           else if(law.eq.2005) then                                            
              call look(tab05h,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)
           endif                                                                
        else                                                                    
c married                                                                       
           taxy=taxinc*sep                                                      
           if(law.ge.1987.and.law.le.1993) then                                 
              call look(tab87m,taxy,7,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.eq.1994) then                                            
              call look(tab94m,taxy,7,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.eq.1995) then                                            
              if(sep.lt.2.)then                                                 
                call look(tab95m,taxinc,9,n,statax,1.0d00,0.0d0,rt,d)        
              else                                                              
              call look(tab95e,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)          
              endif                                                             
           else if(law.eq.1996.or.law.eq.1997) then                             
              call look(tab96m,taxy,8,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.ge.1998.and.law.le.2002) then                            
              call look(tab98m,taxy,8,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.eq.2003) then                                            
              call look(tab03m,taxy,7,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.eq.2004) then                                            
              call look(tab04m,taxy,5,n,statax,1.0d00,0.0d0,rt,d)            
           else if(law.eq.2005) then                                            
              call look(tab05m,taxy,4,n,statax,1.0d00,0.0d0,rt,d)            
           endif                                                                
           if(law.ne.1995) statax=statax/sep                                    
        endif                                                                   
      else if (law.ge.2006) then                                                
        if(mst.eq.1) then                                                       
           if(law.eq.2006.or.law.eq.2007) then                                  
             call look(tab06s,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)           
           else if(law.ge.2008.and.law.le.2020) then                            
             call look(tab08s,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)           
           else if(in(law,2021,2024)) then                                            
             call look(tab21s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)           
           elseif(law.ge.2025) then 
             call look(tab25s,taxinc,6,n,statax,1d0,0d0,rt,d) 
           endif             
        else                                                                    
           taxy = taxinc*sep                                                    
           if(law.eq.2006.or.law.eq.2007) then                                  
             call look(tab06m,taxy,4,n,statax,1.0d00,0.0d0,rt,d)             
           else if(law.ge.2008.and.law.le.2020) then                            
             call look(tab08m,taxy,4,n,statax,1.0d00,0.0d0,rt,d)             
           else if(in(law,2021,2024)) then                                            
             call look(tab21m,taxy,5,n,statax,1.0d00,0.0d0,rt,d)             
           elseif(law.ge.2025) then 
             call look(tab25m,taxy,6,n,statax,1d0,0d0,rt,d) 
           endif                                                                
           statax = statax/sep                                                  
        endif                                                                   
      endif                                                                     
      taxbc=statax
c Credits

c  all working family credit is refundable                                                   
      credit=0.                                                                 
c Low Income Comprehensive Tax Rebate                                           
      band=modagi
      if(int(extnd(88)).gt.0.and..not.older) band=total
      ncred=int(min(d(7)+d(8)+2*d(9),6.0d0))
      ycred=0.                                                                  
      if(ncred.gt.0) then                                                       
       if(law.le.1980) then                                                     
c before 1980                                                                   
        do 15 i=1,19                                                            
          l77(1,i)=low77(0,i)                                                   
          l77(2,i)=low77(ncred,i)                                               
15      continue                                                                
        ycred = tablki(l77,19,band,d)
c 1981 - 1993                                                                   
       else if(law.ge.1981.and.law.le.1993) then                                
        do 25 i=1,21                                                            
          l81(1,i) = low81(0,i)                                                 
          l81(2,i) = low81(ncred,i)                                             
25      continue                                                                
        ycred = tablki(l81,21,band,d)
c 1994 -1997                                                                    
       else if(law.ge.1994.and.law.le.1997) then                                
        do 35 i=1,23                                                            
          l94(1,i) = low94(0,i)                                                 
          l94(2,i) = low94(ncred,i)                                             
35      continue                                                                
        ycred = tablki(l94,23,band,d)
       else if(law.le.2020) then
        ycred=nmlictr(low98,law,ncred,sep,modagi,total,d)
       else
        ycred=nmlictr(low21,law,ncred,sep,modagi,total,d)
       endif                                                                    
      endif          
      if(d(105).gt.0.d0) ycred = 0.d0
c  low income food and medical crdt                                             
        xtra = 0.                                                                 
      if(law.le.1985) then                                                      
        xtra = (food(law)*ncred) + max(amed(law)*ncred,.04*c(20))          
      else if(law.ge.1986.and.law.le.1989) then                                 
        if(ycred.gt.0.) xtra = (d(7)+d(8))*food(law)                      
      else if(law.eq.1990) then                                                 
        if(mst.eq.1) then                                                       
          xtra = tablki(foods,4,d(159),d)*(d(7)+d(8))               
        else                                                                    
          xtra = tablki(foodm,4,d(159)/sep,                                  
     &     d)*(d(7)+d(8))                                              
        endif                                                                   
      endif                                      
c NM cdcc: child day care credit only since 1981
      child=0.
      exp=0.
      chcr=0.
      if(law.ge.1981) then
         top=chlim(law)
c The older result, below, had two digits of 1997 the wrong way round.
         if(older.and.law.eq.1997) top=20137d0
         if(total.le.top+64d0*spacing(top)) then
            if(nmworks(d,c)) then
               child = min(nmcare(d),4)
               avgexp = 0.d0
               if(child.gt.0) avgexp = d(64) / child
               allowexp = min(0.4d0*avgexp, 480.d0)
c PIT-RC line 21 subtracts Schedule 3 line 2. The federal
c 2021 credit goes to line 13g, even if option 79 shifts NM.
               fcdcc = min(c(53), c(52))
               if(int(d(101)).eq.2021) fcdcc=0d0
               chcr = max(0.0d0, min(1200.0d0, allowexp*child) - fcdcc)
c NMSA 7-2-18.1(G) halves the net household credit.
               if(d(3).eq.2d0) chcr=chcr/2d0
            endif
         endif
      endif 
c  refundable property tax rebate for persons 65 or over Form RC-1                                  
c  with a Modified AGI of $16k or less                                          
      pcred=0.                
      if(d(9).gt.0d0.and.
     &   d(105).eq.0d0.and.
     &   total.le.16000d0+64d0*spacing(16000d0)) then
       base=modagi
       if(int(extnd(88)).gt.0.and..not.older) base=total
c An income that rounds to 16000 is still in the last band.
       base=min(base,16000d0)
       pmax=tablki(proptb,17,base-.0015d0,d)
c PIT-RC, Section III uses tax billed on the principal residence.
       ptax=d51+.06*d(160)
       pcred=twn(ptax-pmax,0.0d0,250.d0/sep)                                    
      endif                                                                     
c Since 2007 -- Working families tax credit                                     

      in1825=in(int(d(205)),18,24).or.in(int(d(206)),18,24) 
c NMSA 7-2-18.15 retains the federal filing status test even
c for the 2021 age waiver. No evidence of separation is supplied.
      if(d(3).eq.2d0) then
         earncr=0d0
      elseif(in(law,2007,2020)) then
         earncr = eicr(law)*c(59)
      elseif(law.ge.2021.and.in1825) then
         earncr=eicr(law)*c(188)
      elseif(law.ge.2021) then
         earncr=eicr(law)*c(59)
      else
         earncr=0
      endif
c NMSA 7-2-18.34(A) excludes dependent filers.
      if(law.ge.2023.and.d(105).eq.0d0) then
         nkid=numlt(17,d)
         ctc=aint(tablki(ctca,7,c(2),d)*aif23(law))*nkid
      else
         ctc=0d0
      endif
      refcrd=earncr+pcred+ycred+xtra+chcr+ctc
      statax = statax-refcrd
      credit=refcrd                

c One-time payments are applied after federal itemization.
      rebate=0d0
      gcred=ycred
      return                                                                    
      end                                                                       

      double precision function eldsnm(table,fagi,d,c,law)
c NMSA 7-2-5.2 (1987 on) and PIT-ADJ Table 1 include the top of
c each AGI band. At a top use the printed amount, ignoring the
c dividend marker. Compare whole cents. With option 88 compare
c whole dollars, which PIT-1 requires from 1997.
c Between cutoffs retain TAXSIM's interpolation and option 88.
      implicit double precision (a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension table(2,9),d(255),c(255)
      logical dollar
      dollar=int(extnd(88)).gt.0.and.law.ge.1997
      agi=wcent(cleanfagi(d,c),d)
      if(dollar) agi=wdollar(cleanfagi(d,c),d)
      do i=1,8
         top=wcent(table(1,i),d)
         if(dollar) top=wdollar(table(1,i),d)
         if(agi.eq.top) then
            eldsnm=table(2,i)
            return
         endif
      enddo
      eldsnm=tablki(table,9,fagi,d)
      end

      integer function nmcare(d)
c PIT-RC counts children under 15. The dep17 band also covers
c ages 15 and 16, so count only children known to be younger
c from dep13 or dep6. With ages, use the actual cutoff.
      implicit none
      double precision d(255)
      integer ndeplt
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
c NMSA 7-2-18.1(B) excludes dependent filers in both paths.
      if(d(105).gt.0d0) then
         nmcare=0
      elseif(depvars) then
         nmcare=int(max(d(207),d(210)))
      else
         nmcare=ndeplt(15,d)
      endif
      end

      double precision function nmlictr(low,law,ncred,sep,modagi,
     &                                  total,d)
c PIT-RC Table 1 (1998 onward). The older tables store the next
c band's first dollar, the 2024+ tables the inclusive upper limit.
      implicit double precision (a-h,o-z)
      double precision low(0:6,24),table(2,24),modagi,d(255)
      integer sep
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      offset=merge(1d0,0d0,law.lt.2024)
c The 2023 rebate uses September 2022 / 2021 CPI-U, rounded
c to 1.082. Starting in 2024 the tables include the adjustment.
      factor=merge(1.082d0,1d0,law.eq.2023)
      nmlictr=0d0
      top=low(0,23)-offset
      if(total.gt.top+64d0*spacing(top)) return
c NMSA 7-2-14(A). A separate filer gets half the printed joint
c amount. Assume a resident spouse with no additional income or
c dependents. See 2022 PIT-RC lines 2h and 3.
      ncol=min(6,ncred+sep-1)
      if(int(extnd(88)).gt.0) then
         do i=1,23
            top=low(0,i)-offset
            if(total.le.top+64d0*spacing(top)) then
c Nearest dollar reproduces every published 2023 Table 1 cell.
               nmlictr=anint(factor*low(ncol,i))/sep
               return
            endif
         enddo
      else
c Keep TAXSIM's continuous interpolation in default mode.
         do i=1,24
            table(1,i)=low(0,i)
            table(2,i)=low(ncol,i)
         enddo
         gross=modagi
         if(law.ge.2022) gross=modagi-.01d0
         nmlictr=factor*tablki(table,24,gross,d)/sep
      endif
      end

      subroutine nmtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      double precision modagi
      logical isexe,agevars,depvars,ispuf,older
      logical, save :: both0=.false.,older0=.false.
      common/nmolder/older
      common/mtrstep/fdiff,mtr
      common/comexe/isexe,agevars,depvars,ispuf
c PIT-RC modified gross income, NMSA 7-2-2(L): "undiminished by
c losses". The Bureau of Revenue used the same words in February
c 1976, so take it for every year. Include alimony
c received, ignoring negative adjustments.
c Each kind of income counts at zero or more, each spouse's wages too.
      wages=max(0d0,d(85))+max(0d0,d(86))
      other=max(0d0,d(70))+max(0d0,d(68))+max(0d0,d(24))
     &+max(0d0,d(211))+max(0d0,d(212))+max(0d0,d(213))
     &+max(0d0,d(214))+max(0d0,d(215))+max(0d0,d(21))
      modagi=max(0d0,wages)+other
     &+sum(max(0d0,d([91,82,12,14,23,20,72,19])))
c PIT-RC line 8: a loss counts as zero. It offsets no profit of
c another business, no rent and no other income. Slot 17 holds
c both spouses, 216 the spouse alone.
      modagi=modagi+max(0d0,d(17)-d(216))+max(0d0,d(216))
     &+max(0d0,d(79))
c Sections 7-2-18 and 7-2-18.1 include the ceiling. Remove the
c CSV dividend marker for these comparisons. Keep the existing
c offsets for the interpolated rebate tables.
c The form has whole dollars. Without option 88 compare cents.
      older=.false.
      call nmpick(d,c,statax,law,modagi)
c Transfers may be benefits that count as income or that rule the care
c credit out, or payments that don't. The input doesn't say. So with
c transfers the change can raise tax but not lower it: the older
c result stays if it is higher. A marginal pass follows the return.
      if(fdiff.eq.0d0) both0=d(41).gt.0d0
      if(.not.both0) return
      taxnew=statax
      older=.true.
      modagi=d(11)+other+d(91)+d(82)+d(12)+d(14)+d(23)+d(20)
     &+d(72)+d(19)+max(0d0,d(17))+d(79)
      call nmpick(d,c,statax,law,modagi)
c On equal tax the older result stays too, with its marginal rate.
      if(fdiff.eq.0d0) older0=statax.ge.taxnew
      if(older0) return
      older=.false.
      modagi=max(0d0,wages)+other
     &+sum(max(0d0,d([91,82,12,14,23,20,72,19])))
     &+max(0d0,d(17)-d(216))+max(0d0,d(216))+max(0d0,d(79))
      call nmpick(d,c,statax,law,modagi)
      end

      subroutine nmpick(d,c,statax,law,modagi)
c total is the income for the limits, without the dividend marker. The
c older result compares it as it is, without rounding.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      double precision modagi
      logical isexe,agevars,depvars,ispuf,older
      common/nmolder/older
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ dummy(13),extnd(0:100)
      total=modagi-merge(0d0,.001d0,ispuf)
      if(.not.older) then
         if(int(extnd(88)).gt.0) then
            total=wdollar(total,d)
         else
            total=wcent(total,d)
         endif
      endif
      if(law.le.2021) then
         call nmtax77(d,c,statax,law,modagi,total)
      else
         call nmtax22(d,c,statax,law,modagi,total)
      endif
      end

      logical function nmworks(d,c)
c NMSA 7-2-18.1(A)(5) and (B)(2): the filer, or both spouses on a
c joint return, work for others or run a business. A loss counts.
c Test each business before Schedule SE nets and floors profit. A
c marginal step that brings a business to exactly zero leaves it a
c business, so test the amount before the step as well.
      implicit none
      double precision d(255),c(255),fdiff,s,stflate
      integer mtr
      common/mtrstep/fdiff,mtr
      logical older,spouse
      common/nmolder/older
      if(older) then
         nmworks=c(205).gt.0d0
         if(int(d(2)).eq.2) nmworks=nmworks.and.c(206).gt.0d0
         return
      endif
      nmworks=d(85).gt.0d0.or.d(17).ne.d(216).or.
     &   any(d(211:212).ne.0d0)
      s=fdiff/stflate(d)
      if(fdiff.ne.0d0) nmworks=nmworks
     &   .or.(mtr.eq.17.and.abs(d(17)-s-d(216)).gt.1d-9)
     &   .or.(mtr.eq.211.and.abs(d(211)-s).gt.1d-9)
     &   .or.(mtr.eq.212.and.abs(d(212)-s).gt.1d-9)
      if(int(d(2)).ne.2) return
      spouse=d(86).gt.0d0.or.d(216).ne.0d0.or.any(d(214:215).ne.0d0)
      if(fdiff.ne.0d0) spouse=spouse
     &   .or.(mtr.eq.216.and.abs(d(216)-s).gt.1d-9)
     &   .or.(mtr.eq.214.and.abs(d(214)-s).gt.1d-9)
     &   .or.(mtr.eq.215.and.abs(d(215)-s).gt.1d-9)
      nmworks=nmworks.and.spouse
      end

      subroutine nmtax22(d,c,statax,law,modagi,total)
c Problem in 2022 for 10000 wages one dep, low income credit is off $40
      implicit double precision (A-H,O-Z)
      parameter (last=2025,las=1)                                       
      logical in,in1825,nmworks,older,idyears
      double precision q(255)
      common/idworksheet/depearn,idyears
      common/nmolder/older
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255), c(255)                                          
      dimension eicr(2022:last)              
      double precision depmin(2022:last),ageadd(2,2022:last)
      data depmin/1150,1250,1300,1350/
      data ageadd/1750,1400,1850,1500,1950,1550,2000,1600/
      double precision low21(0:6,24),low24(0:6,24,2024:last)
      double precision nmlictr,aif24(2024:last)
      double precision med,medexp,modagi                                    
      integer sep                                                               
      dimension tabs(2,19), tabm(2,19), tabsp(2,19)             
      dimension proptb(2,17)                    
      dimension tab21m(2,5), tab21s(2,5)                                        
      dimension eldm87(2,9),eldp87(2,9),elds87(2,9)                                                                          
      dimension chlim(1981:last)                        
      dimension ctca(2,7),aif23(2023:last)
      data ctca/ 25000d0,600d0,  50000d0,400d0, 75000d0,200d0,
     &          100000d0,100d0, 200000d0, 75d0,350000d0, 50d0,
     &             1.d20,25d0/
c amount of credit per qualifying child is from PIT-RC table 4
c 7-2-18.34(D),(J): 2024+ amounts times CPI-U Sep of prior year
c over CPI-U Sep 2022 (296.808), rounded down to the dollar
      data aif23/1.d0,1.03700d0,1.06231d0/
c biggest low income credit over ...
      data aif24/1.d0,1.02442d0/
c exlow from form PIT-1 line 14 instructions                                    

c eicr from PIT-1 line 25 instructions. Called "working family Credit" in NM                                          
      data eicr/.2d0,2*.25d0,las*.25d0/                                     

      data tab21s/
     &     5500.0d0, 1.7d0,  11000.0d0, 3.2d0,  16000.0d0, 4.7d0,
     &   210000.0d0, 4.9d0,    1.e20, 5.9d0/

      data tab21m/                                                              
     &     8000.0d0, 1.7d0, 16000.0d0, 3.2d0, 24000.0d0, 4.7d0,                 
     &   315000.0d0, 4.9d0, 1.e20   , 5.9d0/                                    
      dimension tab25s(2,6),tab25m(2,6)
      data tab25s/5500,1.5d0, 16500,3.2d0,33500,4.3d0,
     &           66500,4.7d0,210000,4.9d0, 1d20,5.9d0/
      data tab25m/8000,1.5d0, 25000,3.2d0,50000,4.3d0,
     &          100000,4.7d0,315000,4.9d0, 1d20,5.9d0/

      data elds87/                                                              
     &   18000.0d0, 8000.0d0, 19500.0d0, 7000.0d0, 21000.0d0, 6000.0d0,         
     &   22500.0d0, 5000.0d0, 24000.0d0, 4000.0d0, 25500.0d0, 3000.0d0,         
     &   27000.0d0, 2000.0d0, 28500.0d0, 1000.0d0,  1.e20,        .0d0/
         
      data eldm87/
     &   30000.0d0, 8000.0d0, 33000.0d0, 7000.0d0, 36000.0d0, 6000.0d0,
     &   39000.0d0, 5000.0d0, 42000.0d0, 4000.0d0, 45000.0d0, 3000.0d0,
     &   48000.0d0, 2000.0d0, 51000.0d0, 1000.0d0,  1.e20,        .0d0/

      data eldp87/                                                              
     &   15000.0d0, 8000.0d0, 16500.0d0, 7000.0d0, 18000.0d0, 6000.0d0,         
     &   19500.0d0, 5000.0d0, 21000.0d0, 4000.0d0, 22500.0d0, 3000.0d0,         
     &   24000.0d0, 2000.0d0, 25500.0d0, 1000.0d0,  1.e20,        .0d0/         

c from form RC-6
      data proptb /                                                             
     &     1000.0d0, 20.0d0, 2000.0d0, 25.0d0, 3000.0d0, 30.0d0,                
     &     4000.0d0, 35.0d0, 5000.0d0, 40.0d0, 6000.0d0, 45.0d0,                
     &     7000.0d0, 50.0d0, 8000.0d0, 55.0d0, 9000.0d0, 60.0d0,                
     &    10000.0d0, 75.0d0,11000.0d0, 90.0d0,12000.0d0,105.0d0,                
     &    13000.0d0,120.0d0,14000.0d0,135.0d0,15000.0d0,150.0d0,                
     &    16000.0d0,180.0d0,  1.e20, 0.0d0/                                     

c Low income comphrehensive tax rebate form RC-5 
      data low21/                                                              
     & 1001.0d0, 195.0d0, 260.0d0, 325.0d0, 390.0d0, 455.0d0, 520.0d0,          
     & 1501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 675.0d0,          
     & 2501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 705.0d0,          
     & 7501.0d0, 220.0d0, 315.0d0, 405.0d0, 505.0d0, 570.0d0, 730.0d0,          
     & 8001.0d0, 205.0d0, 310.0d0, 390.0d0, 495.0d0, 575.0d0, 730.0d0,          
     & 9001.0d0, 185.0d0, 285.0d0, 375.0d0, 480.0d0, 575.0d0, 700.0d0,          
     &10001.0d0, 170.0d0, 250.0d0, 340.0d0, 425.0d0, 510.0d0, 665.0d0,          
     &11501.0d0, 145.0d0, 210.0d0, 275.0d0, 360.0d0, 445.0d0, 600.0d0,          
     &13001.0d0, 130.0d0, 185.0d0, 235.0d0, 295.0d0, 365.0d0, 480.0d0,          
     &14501.0d0, 115.0d0, 170.0d0, 220.0d0, 275.0d0, 315.0d0, 390.0d0,          
     &16501.0d0, 105.0d0, 155.0d0, 185.0d0, 235.0d0, 285.0d0, 335.0d0,          
     &18001.0d0, 100.0d0, 130.0d0, 165.0d0, 210.0d0, 250.0d0, 300.0d0,          
     &19501.0d0,  90.0d0, 115.0d0, 145.0d0, 180.0d0, 220.0d0, 260.0d0,          
     &21001.0d0,  80.0d0, 105.0d0, 140.0d0, 165.0d0, 185.0d0, 230.0d0,          
     &23001.0d0,  80.0d0, 105.0d0, 140.0d0, 165.0d0, 185.0d0, 230.0d0,          
     &24501.0d0,  75.0d0, 100.0d0, 120.0d0, 145.0d0, 170.0d0, 195.0d0,          
     &26001.0d0,  65.0d0,  90.0d0, 115.0d0, 140.0d0, 155.0d0, 180.0d0,          
     &27501.0d0,  55.0d0,  80.0d0, 105.0d0, 130.0d0, 140.0d0, 170.0d0,          
     &29501.0d0,  50.0d0,  75.0d0, 100.0d0, 115.0d0, 130.0d0, 155.0d0,          
     &31001.0d0,  40.0d0,  55.0d0,  80.0d0, 100.0d0, 115.0d0, 130.0d0,          
     &32501.0d0,  35.0d0,  50.0d0,  65.0d0,  80.0d0, 100.0d0, 105.0d0,          
     &34001.0d0,  25.0d0,  40.0d0,  50.0d0,  65.0d0,  80.0d0,  90.0d0,          
     &36001.0d0,  15.0d0,  35.0d0,  40.0d0,  55.0d0,  65.0d0,  75.0d0,          
     & 1.e20,6* 0.0d0/                                                          
       
      data low24/
     &  1000, 218, 291, 364, 437, 510, 583,
     &  1500, 246, 353, 454, 566, 639, 757,
     &  2500, 246, 353, 454, 566, 639, 791,
     &  7500, 246, 353, 454, 566, 639, 819,
     &  8000, 230, 347, 437, 555, 645, 819,
     &  9000, 207, 319, 420, 538, 645, 785,
     & 10000, 190, 280, 381, 476, 572, 746,
     & 11500, 162, 235, 308, 403, 499, 673,
     & 13000, 145, 207, 263, 331, 409, 538,
     & 14500, 129, 190, 246, 308, 353, 437,
     & 16500, 117, 173, 207, 263, 319, 375,
     & 18000, 112, 145, 185, 235, 280, 336,
     & 19500, 100, 129, 162, 201, 246, 291,
     & 21000,  89, 117, 157, 185, 207, 258,
     & 23000,  89, 117, 157, 185, 207, 258,
     & 24500,  84, 112, 134, 162, 190, 218,
     & 26000,  72, 100, 129, 157, 173, 201,
     & 27500,  61,  89, 117, 145, 157, 190,
     & 29500,  56,  84, 112, 129, 145, 173,
     & 31000,  44,  61,  89, 112, 129, 145,
     & 32500,  39,  56,  72,  89, 112, 117,
     & 34000,  28,  44,  56,  72,  89, 100,
     & 36000,  16,  39,  44,  61,  72,  84,
     &  1d20,  6*0d0,
     &  1000, 224, 298, 373, 448, 522, 597,
     &  1500, 252, 362, 465, 580, 655, 775,
     &  2500, 252, 362, 465, 580, 655, 810,
     &  7500, 252, 362, 465, 580, 655, 839,
     &  8000, 235, 356, 448, 568, 660, 839,
     &  9000, 212, 327, 431, 551, 660, 804,
     & 10000, 195, 287, 390, 488, 586, 764,
     & 11500, 166, 241, 316, 413, 511, 689,
     & 13000, 149, 212, 270, 339, 419, 551,
     & 14500, 132, 195, 252, 316, 362, 448,
     & 16500, 120, 178, 212, 270, 327, 385,
     & 18000, 114, 149, 189, 241, 287, 344,
     & 19500, 103, 132, 166, 206, 252, 298,
     & 21000,  91, 120, 160, 189, 212, 264,
     & 23000,  91, 120, 160, 189, 212, 264,
     & 24500,  86, 114, 137, 166, 195, 224,
     & 26000,  74, 103, 132, 160, 178, 206,
     & 27500,  63,  91, 120, 149, 160, 195,
     & 29500,  57,  86, 114, 132, 149, 178,
     & 31000,  45,  63,  91, 114, 132, 149,
     & 32500,  40,  57,  74,  91, 114, 120,
     & 34000,  28,  45,  57,  74,  91, 103,
     & 36000,  17,  40,  45,  63,  74,  86,
     &  1d20,  6*0d0/
                                             
      data chlim/                                                               
     & 9*13936.0d0,   15808.0d0,  5*17680.0d0,  18200.0d0,                  
     & 20317.d0,10*21424.d0,27248.0d0,16*30160.d0,las*30160.d0/                 
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      fagi=c(2)                                  
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
     
c     AGI                                                                       
      agi = c(2)-d(22)                                                  
c Social Security Benefits are not taxable in NM 1984-1989,2022+                      
c HB 163 (2022) sec. 7: AGI "shall not exceed" the limit. bandtop
c tests whole cents, or the PIT-1's whole dollars with option 88.
      sslim=150000d0/sep
      if(mst.eq.1) sslim=100000d0
      clean=cleanfagi(d,c)
      if(bandtop(clean,clean,sslim,1d0,d).lt.sslim) agi=agi-c(79)

c Net Capital gains deduction                                                   
c 7-2-34: net capital gain as in IRC 1222(11), LTCG over net STCL;
c PIT-ADJ line 16: greater of 100% up to $1,000, or 40% (2022-2024)
      ancg = max(0d0,min(d(70),d(70)+d(68))+d(18))
      if(law.le.2024) then 
         cgded = max(min(ancg,1000d0/sep),.4*ancg)
      else
c 2025 PIT-ADJ line 16 halves the joint limit on separate returns.
         cgded = twn(ancg,0d0,2500d0/sep)
      endif
      if(c(6).gt.0) then 
        agi=agi-cgded
      endif

c The standard deduction that the filer could claim: PIT-1 line 10,
c step 7. c(3) can be zero on an itemizing trial. c(177) includes
c the dependent limit, age and blindness.
      fsded=c(177)
c With option 79 use the state year's Form 1040 worksheet.
      if(law.ne.int(d(101))) then
         nf=int(filing(mstsurv(mst),1.,2.,3.,2.))
         fsded=zbrack(nf,law)/sep
         if(d(105).gt.0d0) then
            earned=merge(c(37),c(255),d(21).gt.0d0)
c The federal routines before 1987 leave only depearn.
            if(d(101).lt.1987d0) earned=depearn
            extra=merge(450d0,400d0,law.ge.2024)
            fsded=min(fsded,max(depmin(law),earned+extra))
         endif
         ia=merge(2,1,nf.eq.2)
         fsded=fsded+ageadd(ia,law)*(d(9)+d(10))
      endif
c Separate filer whose spouse itemizes (IRC 63(c)(6)(A)).
      if(sep.eq.2.and.int(extnd(51)).eq.2) fsded=0d0

c NM itemized deductions
      xitded = 0.
      if(c(26).gt.0) then
c PIT-1 line 10 uses federal Schedule A lines 5d and 5e,
c including the federal year's limit and phaseout (option 79).
         xline1 = d(50)
c NMSA 7-2-2(N)(2) adds back income and sales taxes.
         xline2 = c(217)
         xline3 = 0.d0
         if(xline2.gt.0.d0) xline3 = xline1 / xline2
c PIT-1 line 10, step 3: "Round to 4 decimal places."
         if(int(extnd(88)).gt.0) xline3=anint(xline3*1d4)/1d4
         xline4 = c(215)
         xline5 = xline4 * xline3
         xline6 = min(xline4, xline5)
         xline7 = fsded
         xline8 = c(24)
         xline9 = max(0.d0, xline8 - xline7)
         xline10= min(xline6, xline9)
         xitded = c(24)-xline10
      endif

c Standard Deduction
      stded = 0.d0                                                            
      if(law.le.2024) then 
        stded=c(3)
      elseif(law.ge.2025) then 
        stded=c(177) 
      endif                                                                     
c PIT-1 line 12 follows the federal election. With option 79 both
c choices use the state year's standard deduction.
      if(c(26).gt.0d0) then
         if(stded.gt.0d0) stded=fsded
      else if(law.ne.int(d(101))) then
         stded=fsded
      endif
      deduc=stded
      if(c(26).gt.0) deduc=xitded

c Exemption for Persons 65 or older or blind (Form ADJ-5)
      elded = 0.                                                                
      if(mst.eq.1)mstat=1                                                       
      if(mst.eq.3.or.mst.eq.6)mstat=2                                           
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)mstat=3                   
      if(d(9)+d(10).gt.0.) then         
c 2024 PIT-ADJ line 13 and Table 1 count each qualifying filer.
c https://www.tax.newmexico.gov/forms-publications/
         nold=int(min(d(10)+d(9),max(1d0,d(7))))
         if(mstat.eq.2)elded=eldsnm(eldp87,fagi,d,c,law)*nold
         if(mstat.eq.1)elded=eldsnm(elds87,fagi,d,c,law)*nold
         if(mstat.eq.3)elded=eldsnm(eldm87,fagi,d,c,law)*nold
      endif                                                                     
      exemp=elded
c since 2006 low- and middle-income tax exemption (additional)                  
c Form PIT-1 instructions page 25 in 2022
      if(mst.eq.1) agilow =36667d0                                      
      if(mst.ne.1) agilow = 55000d0/sep                                  
      if(c(2).le.agilow.and.d(105).eq.0d0) then
         phase = filing(mst,20000.,30000.,30000.,15000.)         
         perc  = filing(mst,.15,.1,.1,.2)                                       
         people=c(68)
         if(law.ne.int(d(101))) people=d(7)+d(8)
         exemp=exemp+people*max(0d0,2500d0-perc*max(0d0,c(2)-phase))
      endif                                                                   

c Medical Care Expenses - New in 2000                                           
      med = 0.                                                                  
      if(c(26).lt.1.0d0) then                                            
         medexp=d(47)+d(48)+d(49)                                     
      else                                                                    
         medexp=d(47)+d(48)+d(49)-c(20)                          
      endif                       
      if(medexp.gt.0) then
         if(mst.eq.4.or.mst.eq.7) then                                        
            if(fagi.lt.20000) med=.25*medexp                                   
            if(fagi.ge.20000.and.fagi.lt.50000) med=.15*medexp                  
            if(fagi.ge.50000) med=.1*medexp                                    
         else if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                       
            if(fagi.lt.15000) med=.25*medexp                                   
            if(fagi.ge.15000.and.fagi.lt.35000) med=.15*medexp                  
            if(fagi.ge.35000) med=.1*medexp                                    
         else                                                                 
            if(fagi.lt.30000) med=.25*medexp                                   
            if(fagi.ge.30000.and.fagi.lt.70000) med=.15*medexp                  
            if(fagi.ge.70000) med=.1*medexp                                    
         endif                                                                
      endif                                                                   

c Taxable Income                                                                
      cerdep = 0.d0                                                             
c PIT-1 line 13 excludes surviving spouses carried as heads.
      if(d(105).eq.0d0.and.
     *   (mstsurv(mst).eq.4.or.mst.eq.2)) then
         cerdep = 4000.*max(0.0d0,d(8)-1.)                                   
      endif                                                                     
      taxinc=max(0.0d0,agi-deduc-exemp-med-cerdep)                      

c Statax Calculation                                                            
      if(mst.eq.1) then                                                       
           if(in(law,2022,2024)) then                                            
             call look(tab21s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)           
           elseif(law.ge.2025) then 
             call look(tab25s,taxinc,6,n,statax,1d0,0d0,rt,d) 
           endif             
      else                                                                    
           taxy = taxinc*sep                                                    
           if(in(law,2022,2024)) then                                            
             call look(tab21m,taxy,5,n,statax,1.0d00,0.0d0,rt,d)             
           elseif(law.ge.2025) then 
             call look(tab25m,taxy,6,n,statax,1d0,0d0,rt,d) 
           endif                                                                
           statax = statax/sep                                                  
      endif                                                                     
      taxbc=statax

c Credits

c  all working family credit is refundable                                                   
      credit=0.                                                                 
c Low Income Comprehensive Tax Rebate                                           
      ncred=int(min(d(7)+d(8)+2*d(9),6.0d0))                   
      ycred=0.                                                                  
      if(ncred.gt.0) then                                                       
         if(law.le.2023) then
            ycred=nmlictr(low21,law,ncred,sep,modagi,total,d)
         else
            ycred=nmlictr(low24(0,1,law),law,ncred,sep,modagi,
     &                    total,d)
         endif
      endif
      if(d(105).gt.0.d0) ycred = 0.d0

c cdcc: child day care credit 
      child=0.
      exp=0.
      chcr=0.
      if(total.le.chlim(law)+64d0*spacing(chlim(law))) then
         if(nmworks(d,c)) then
            child = min(nmcare(d),4)
            avgexp = 0.d0
c            if(child.gt.0) avgexp = d(64) / child
            if(child.gt.0) avgexp=min(250d0*8d0,d(64)/child)
            allowexp = min(0.4d0*avgexp, 480.d0)
c Use the federal year for the Schedule 3 offset, as in nmtax77.
            fcdcc = min(c(53),c(52))
            if(int(d(101)).eq.2021) fcdcc=0d0
            chcr=max(0.0d0,min(1200.0d0,allowexp*child)-fcdcc)
            if(d(3).eq.2d0) chcr=chcr/2d0
         endif
      endif
c  refundable property tax rebate for persons 65 or over Form RC-1                                  
c  with a Modified AGI of $16k or less                                          
      pcred=0.                
      if(d(9).gt.0d0.and.
     &   d(105).eq.0d0.and.
     &   total.le.16000d0+64d0*spacing(16000d0)) then
         base=modagi
       if(int(extnd(88)).gt.0.and..not.older) base=total
c An income that rounds to 16000 is still in the last band.
         base=min(base,16000d0)
       pmax=tablki(proptb,17,base-.0015d0,d)
c PIT-RC, Section III uses tax billed on the principal residence.
         ptax=d51+.06*d(160)
         pcred=twn(ptax-pmax,0.0d0,250.d0/sep)                                    
      endif                                                                     

c Since 2007 -- Working families tax credit                                     
      earncr = 0.
      in1825=in(int(d(205)),18,24).or.in(int(d(206)),18,24) 
c As in nmtax77, d(3) includes legacy separate returns.
      if(d(3).eq.2d0) then
         earncr=0d0
      elseif(in1825) then
         earncr=eicr(law)*c(188)
      else
         earncr=eicr(law)*c(59)
      endif
c NMSA 7-2-18.34(A) excludes dependent filers.
      if(law.ge.2023.and.d(105).eq.0d0) then
c The child credit uses IRC 152(c) qualifying children.
         call stateeicdata(d,law,q)
         nkid=int(q(225))
c PIT-8453 requires whole dollars on PIT-1 for the band test.
         ctcagi=c(2)-.1
         if(int(extnd(88)).gt.0)
     &      ctcagi=bandtop(clean,clean,ctca(1,6),1d0,d)
         ctc=aint(tablki(ctca,7,ctcagi,d)*aif23(law))*nkid
c NMSA 7-2-18.34(G) halves the joint amount after rounding.
         if(d(3).eq.2d0) ctc=ctc/2d0
      else
         ctc=0d0
      endif
      refcrd=earncr+pcred+ycred+chcr+ctc
      statax = statax-refcrd
      credit=refcrd                
c One-time payments are applied after federal itemization.
      rebate=0d0
      gcred=ycred
      return                                                                    
      end                                                                       
