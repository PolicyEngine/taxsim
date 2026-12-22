      subroutine ortax77(d,c,statax,law)
c 2024 rates https://or-us.icalculator.com/income-tax-rates/2024.html
c guessed fed,xcred,surtax,aifst,agimax,eicr                                   
      implicit double precision (A-H,O-Z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      parameter(last=2025,las=1)                                       
      logical in
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      dimension d(255),c(255), aif92(1991:2012),child(1989:2016)        
      dimension tabm77(2,7),tabm82(2,7),tabm87(2,3),tabmin(2,6)
      dimension tabs77(2,7),tabs82(2,7),tabs87(2,3),tbase(2,4)                  
      dimension tab95m(2),tab95s(2),tab00m(2),tab00s(2)                         
      dimension tab94m(2),tab94s(2)                                             
      dimension tab96m(2),tab96s(2),tab97m(2),tab97s(2)                         
      dimension tab98m(2),tab98s(2),tab99m(2),tab99s(2)                         
      dimension tab01m(2),tab01s(2)                                             
      dimension tabs(2,3),tabm(2,3)                                             
      dimension tab05(2,3),tab09(2,5),tab12(2,4)
      dimension tab20(2,4,2020:last)
      dimension wfei(1997:2015),wfdiv(1997:2015)                                
      dimension xmp(1977:1982),fed(1977:last),xcred(1983:last),                 
     &xcrmin(2007:2012)                                                         
      dimension surtax(1977:last),old(1:7)                                      
      dimension stand(1:7), stand02(1:7),aifst(2002:last)                       
      dimension unex(1:7), care(2,1:7),aif13(2013:2017),t12(2,2011:2019)        
     &,t05(2,2004:2007),t09(2,2008:2010),tm13(3,2013:2019)                      
      dimension fam97(8,6),aifam(1997:2015),fam(2,7),                           
     & povert(2,2016:last),perc16(23,2),agimax(2,2016:last),                    
     & eicr(1997:last),eicr022(2017:last),ctcspo(2022:last)
      integer sep,qual,sing                                                     
c     ipct is indexed from 1,2,..,25 corresponding to A,B,...,Y
c not sure what 31 is all about. We ignore <3 and >6 values, use 3-6 only.
      dimension ipct36(31),ipct612(31)
      data ipct612/ 5, 15, 25, 35, 45, 50, 55, 60, 65, 70,
     &          70, 66, 61, 56, 50, 45, 42, 42, 42, 42,
     &          40, 35, 30, 25, 15,  5,  4,  4,  4,  4,  0/
      data ipct36/
     a  8,18,28,38,48,53,58,63,68,73,
     j 69,64,59,53,48,45,43,38,33,28,
     u 18,8,6,4,0,6*0/
c "income limit for full credit" OR-40 instructions   
c Kids Credit worksheet "Phaseout amount" (2023 line 4 $25,000,
c 2024 line 4 $25,750, 2025 line 5 $26,550); credit ends $5,000 above
      data ctcspo/2*25000d0,25750d0,las*26550d0/

c "percentage of federal EITC"
c Table 7 in 2022 instructions. Younger than 3 not modeled.                                                   
      data eicr/11*.05d0,6*.06d0,6*.08d0,5*.09d0,las*.09/                               
      data eicr022/3*.11,5*.12,las*.12/
c Working Family Household and Dependent Care Credit.
c see http://aspe.hhs.gov/poverty-guidelines 2nd number is 
c additional per person. 
      data povert/                                                              
     6 11800.d0,4160.d0,                                                        
     7 12060.d0,4180.d0,                                                        
     8 12140.d0,4320.d0,                                                        
     9 12490.d0,4420.d0,                                                        
     & 12760.d0,4480.d0,                                                        
     1 12880.d0,4540.d0,
     2 13590.d0,4720.d0,
     3 14580.d0,5140.d0,
     4 15060d0,5380d0,
     5 las*15650d0,las*5500d0/
c    6 15960d0,5680/                                                      
c agimax,povert are on schdule OR-WFHDC
c "agi limit" first row, row2-row1 from OR-WFHDC
       data agimax/                                                             
     6 48060.d0,12420.d0,                                                       
     7 48720.d0,12540.d0,                                                       
     8 49380.d0,12960.d0,                                                       
     9 50730.d0,13260.d0,                                                       
     & 51720.d0,13440.d0,                                                       
     1 52260.d0,13620.d0,
     2 54930.d0,14160.d0,                                                       
     3 59160.d0,15420.d0,
     4 62355.d0,16253.d0, 
     5 63450.d0,16500.d0/
      dimension wftab(25,2:8)
c From 2024 Publication OR-WFHDC-TB household size 2
      data wftab/ 
     2  2044d0,  4088d0,  6132d0,  8176d0, 10220d0,
     & 12264d0, 14308d0, 16352d0, 18396d0, 22484d0,
     & 24528d0, 26572d0, 28616d0, 30660d0, 32704d0,
     & 40880d0, 42924d0, 44968d0, 47012d0, 49056d0,
     & 51100d0, 53144d0, 57232d0, 61320d0,    1d20,
     3  2582d0,  5164d0,  7746d0, 10328d0, 12910d0, 
     & 15492d0, 18074d0, 20626d0, 23238d0, 28402d0,
     & 30984d0, 33566d0, 36148d0, 38730d0, 41312d0,
     & 51640d0, 54222d0, 56804d0, 59386d0, 61968d0,
     & 64550d0, 67132d0, 72296d0, 77460d0,    1d20,
     4  3120d0,  6240d0,  9360d0, 12480d0, 15600d0,
     & 18720d0, 21840d0, 24960d0, 28080d0, 34320d0,
     & 37440d0, 40560d0, 43680d0, 46800d0, 49920d0,
     & 62400d0, 65520d0, 68640d0, 71760d0, 74880d0,
     & 78000d0, 81120d0, 87360d0, 93600d0,    1d20,
     5  3658d0,  7316d0, 10974d0, 14632d0, 18290d0,
     & 21948d0, 25606d0, 29264d0, 32922d0, 40238d0,
     & 43896d0, 47554d0, 51212d0, 54870d0, 58528d0,
     & 73160d0, 76818d0, 80476d0, 84134d0, 87792d0, 
     & 91450d0, 95108d0,102424d0,109740d0,    1d20,
     6  4196d0,  8392d0, 12588d0, 16784d0, 20980d0,
     & 25176d0, 29372d0, 33568d0, 37764d0, 46156d0,
     & 50352d0, 54548d0, 58744d0, 62940d0, 67136d0,
     & 83920d0, 88116d0, 92312d0, 96508d0,100704d0,
     &104900d0,109096d0,117488d0,125880d0,    1d20,
     7  4734d0,  9468d0, 14202d0, 18936d0, 23670d0, 
     & 28404d0, 33138d0, 37872d0, 42606d0, 52074d0, 
     & 56808d0, 61542d0, 66276d0, 71010d0, 75744d0, 
     & 94680d0, 99414d0,104148d0,108882d0,113616d0,
     &118616d0,123084d0,132552d0,142020d0,    1d20,
     8  5272d0, 10544d0, 15816d0, 21088d0, 26360d0,
     & 31632d0, 36904d0, 42176d0, 47488d0, 57992d0,
     & 63264d0, 68536d0, 73808d0, 79080d0, 84352d0,
     &105440d0,110712d0,115984d0,121256d0,126528d0,
     &131800d0,137072d0,147616d0,158160d0,    1d20/                   
                                                     
      data perc16/                                                              
     1  .00d0, .10d0, .20d0, .30d0, .40d0, .50d0, .60d0, .70d0, .80d0,          
     1  .90d0,1.10d0,1.20d0,1.30d0,1.40d0,1.50d0,1.60d0,2.00d0,2.10d0,          
     1 2.20d0,2.30d0,2.40d0,2.60d0,3.00d0,                                      
     2  .05d0, .05d0, .10d0, .20d0, .30d0, .35d0, .40d0, .45d0, .50d0,          
     2  .55d0, .50d0, .45d0, .39d0, .33d0, .28d0, .25d0, .22d0, .20d0,          
     2  .15d0, .10d0, .05d0, .04d0, .00d0/                                      
      data t12/                                                                 
     1         3150.0d0,7950.0d0,                                               
     2         3250.0d0,8150.0d0,                                               
     3         3300.0d0,8250.0d0,                                               
     4         3350.0d0,8400.0d0,                                               
     5         3350.0d0,8400.0d0,                                               
     6         3350.0d0,8450.0d0,                                               
     7         3400.0d0,8500.0d0,                                               
     8         3450.0d0,8700.0d0,                                               
     9         3550.0d0,8900.0d0/                                               
                                                                                
      data tm13/                                                                
     3         6500.0d0,16300.0d0,250000.d0,                                    
     4         6700.0d0,16800.0d0,250000.d0,                                    
     5         6700.0d0,16800.0d0,250000.d0,                                    
     6         6700.0d0,16900.0d0,250000.d0,                                    
     7         6800.0d0,17000.0d0,250000.d0,                                    
     8         6900.0d0,17400.0d0,250000.d0,                                    
     9         7100.0d0,17800.0d0,250000.d0/                                    
                                                                                
      data t09/                                                                 
     8         3050.0d0,7600.0d0,                                               
     9         3050.0d0,7650.0d0,                                               
     1         3100.0d0,7750.0d0/                                               
      data t05/                                                                 
     4         2600.0d0,6500.0d0,                                               
     5         2600.0d0,6500.0d0,                                               
     6         2750.0d0,6850.0d0,                                               
     7         2850.0d0,7150.0d0/                                               
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data child/                                                               
     &        14*2400.0d0,14*3000.0d0/                                          
      data aifst/                                                               
     &     1.0d0, 1.02d0  , 1.05d0 , 1.0800d0, 1.122d0, 1.1128d0,               
     &  1.1370d0, 1.1860d0, 1.189d0, 1.2073d0, 1.235d0, 1.2683d0,               
     &  1.2900d0, 1.3079d0, 1.314d0, 1.3260d0, 1.350d0, 1.3841d0,               
     &  1.4116d0, 1.4300d0, 1.480d0, 1.5884d0, 1.67967,las*1.72866/     
      data wfei/                                                                
     &     2*6000.0d0,  6150.0d0,  6300.0d0,  6550.0d0,  6500.0d0,              
     &       6600.0d0,  6750.0d0,  6900.0d0,  7100.0d0,2*7550.0d0,              
     &       7850.0d0,  7900.0d0,  8000.0d0,  8200.0d0,  8400.0d0,              
     &       8550.0d0,  8700.0d0/                                               
      data wfdiv/                                                               
     &       2200.0d0,  2300.0d0,  2350.0d0,  2400.0d0,  2450.0d0,              
     &       2550.0d0,  2600.0d0,  2650.0d0,  2700.0d0,  2800.0d0,              
     &     2*2950.0d0,2*3100.0d0,  3150.0d0,  3200.0d0,  3300.0d0,              
     &       3350.0d0,  3400.0d0/                                               
      data aif92/                                                               
     &     1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,            
     &  1.2120d0,  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,            
     &  1.3950d0,  1.4270d0, 1.4595d0, 1.505d0 , 1.564d0 , 1.5995d0,            
     &  1.6680d0,2*1.6955d0, 1.7365d0/                                          
      data aifam/                                                               
     &      1.0d0,  1.025d0 , 1.044d0 , 1.06d0 ,  1.45d0  ,  1.50d0 ,           
     &     1.52d0,  1.570d0 , 1.620d0 , 1.654d0,  1.7215d0,  1.755d0,           
     &  2*1.827d0,  1.840d0 , 1.886d0 , 1.916d0,  1.97d0  ,  2.003d0/           
      data tabm77/                                                              
     &     1000.0d0,  4.0d0,   2000.0d0,  5.0d0, 4000.0d0,  6.0d0,              
     &     6000.0d0,  7.0d0,   8000.0d0,  8.0d0,10000.0d0,  9.0d0,              
     &        1.e20, 10.0d0/                                                    
      data tabs77/                                                              
     &      500.0d0,  4.0d0,   1000.0d0,  5.0d0,  2000.0d0, 6.0d0,              
     &     3000.0d0,  7.0d0,   4000.0d0,  8.0d0,  5000.0d0, 9.0d0,              
     &        1.e20, 10.0d0/                                                    
      data tabm82/                                                              
     &     1000.0d0,  4.2d0,   2000.0d0,  5.3d0,  4000.0d0, 6.5d0,              
     &     6000.0d0,  7.6d0,   8000.0d0,  8.7d0, 10000.0d0, 9.8d0,              
     &        1.e20, 10.8d0/                                                    
      data tabs82/                                                              
     &      500.0d0,  4.2d0,   1000.0d0,  5.3d0,  2000.0d0, 6.5d0,              
     &     3000.0d0,  7.6d0,   4000.0d0,  8.7d0,  5000.0d0, 9.8d0,              
     &        1.e20, 10.8d0/                                                    
c 2004-2008                                                                     
      data tab05/                                                               
     &     0.0d0,  5.0d0,   0.0d0,  7.0d0,  1.e20,  9.0d0/                      
c 2009                                                                          
      data tab09/                                                               
     &      0.0d0, 5.0d0,   0.0d0,  7.0d0, 125000.0d0, 9.0d0,                   
     &    250000.0d0,10.8d0,      1.e20, 11.0d0/                                
c 2012-2019                                                                     
      data tbase/                                                               
     &         0.0d0, 5.0d0,  0.0d0,  7.0d0, 125000.0d0, 9.0d0,                 
     &         1.e20, 9.9d0/                                                    
c 2020+                                                                          
      data tab20/                                                               
     & 3600d0,4.75d0, 9050d0,6.75d0,125d3,8.75d0,1.e20,9.90d0,
     1 3650d0,4.75d0, 9200d0,6.75d0,125d3,8.75d0,1.e20,9.90d0,       
     2 3750d0,4.75d0, 9450d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     3 4050d0,4.75d0,10200d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     4 4300d0,4.75d0,10750d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     5 4400d0,4.75d0,11050d0,6.75d0,125d3,8.75d0,1.d20,9.90d0/
      data tabm87/                                                              
     &      4200.0d0, 5.0d0,  10300.0d0,  7.0d0,      1.e20, 9.0d0/             
      data tabs87/                                                              
     &      2000.0d0, 5.0d0,   5000.0d0,  7.0d0,      1.e20, 9.0d0/             
      data tab94m/  3900.0d0, 10600.0d0/                                        
      data tab94s/  1800.0d0,   5500.0d0/                                       
      data tab95m/  4300.0d0,  10800.0d0/                                       
      data tab95s/  2150.0d0,   5450.0d0/                                       
      data tab96m/  4400.0d0,  11100.0d0/                                       
      data tab96s/  2250.0d0,   5550.0d0/                                       
      data tab97m/  4500.0d0,  11400.0d0/                                       
      data tab97s/  2350.0d0,   5850.0d0/                                       
      data tab98m/  4600.0d0,  11600.0d0/                                       
      data tab98s/  2400.0d0,   5900.0d0/                                       
      data tab99m/  4700.0d0,  11700.0d0/                                       
      data tab99s/  2400.0d0,   5950.0d0/                                       
      data tab00m/  4800.0d0,  11900.0d0/                                       
      data tab00s/  2400.0d0,   6050.0d0/                                       
      data tab01m/  5000.0d0,  12600.0d0/                                       
      data tab01s/  2500.0d0,   6400.0d0/                                       
c        1      2      3      4      5      6      7     8                      
      data fam97/                                                               
     & 11850.0d0,15900.0d0,20000.0d0,24100.0d0,28150.0d0,32250.0d0,             
     1 36300.0d0,40400.0d0,                                                     
     & 12600.0d0,17000.0d0,21350.0d0,25700.0d0,30000.0d0,34400.0d0,             
     2 38750.0d0,43100.0d0,                                                     
     & 13400.0d0,18050.0d0,22650.0d0,27300.0d0,31900.0d0,36550.0d0,             
     3 41150.0d0,45800.0d0,                                                     
     & 14200.0d0,19100.0d0,24000.0d0,28900.0d0,33800.0d0,38700.0d0,             
     4 43600.0d0,48450.0d0,                                                     
     & 15000.0d0,20150.0d0,25340.0d0,30500.0d0,35650.0d0,40850.0d0,             
     5 46000.0d0,51150.0d0,                                                     
     & 15800.0d0,21200.0d0,26650.0d0,32100.0d0,37550.0d0,43000.0d0,             
     6 48400.0d0,53850.0d0/                                                     
      data fam/                                                                 
     &     .0d0,  .4d0 , .0d0, .36d0,  .0d0, .32d0, .0d0, .24d0,                
     &     .0d0,  .16d0, .0d0, .08d0, 1.e20, .0d0/                              
c ORS 316.037(2)-(5). The first $3,000 is exempt. The higher
c brackets still start at $5,000, $7,000, $9,000 and $12,000.
      data tabmin/3000.d0,0.d0,
     &   5000.0d0,  1.0d0,   7000.0d0, 1.5d0,  9000.0d0, 2.0d0,                 
     &  12000.0d0,  2.5d0,      1.e20, 3.0d0/                                   
      data xmp /2*750.0d0,4*1000.0d0/ 
c Federal Tax Liability Subtraction AGI Phaseout. Table 5 page 14 2022.                                          
      data fed /                                                                
     &    2*5000.0d0, 8*7000.0d0, 15*3000.0d0, 3250.0d0, 3500.0d0,              
     &      4000.0d0,   4500.0d0,    5000.0d0, 5500.0d0, 5600.0d0,              
     &    2*5850.0d0,   5950.0d0,    6100.0d0, 6250.0d0, 6350.0d0,              
     &      6450.0d0,   6500.0d0,    6550.0d0, 6650.0d0, 6800.0d0,              
     &      6950.0d0,   7050.0d0,    7250.d00, 7800.0D0, 8250.0d0, 
     5  las*8500.0d0/                     
c "this is your exemption credit" 
      data xcred/                                                               
     &     4*85.0d0,  86.0d0,  89.0d0,  94.0d0,  98.0d0, 104.0d0,               
     &      109.0d0, 113.0d0, 116.0d0, 120.0d0, 124.0d0, 128.0d0,               
     &      132.0d0, 134.0d0, 139.0d0, 142.0d0, 145.0d0, 147.0d0,               
     &      151.0d0, 154.0d0, 159.0d0, 165.0d0, 169.0d0, 176.0d0,               
     9      177.0d0, 179.0d0, 183.0d0, 188.0d0, 191.0d0, 194.0d0,               
     6      195.0d0, 197.0d0, 201.0d0, 206.0d0, 210.0d0, 213.0d0,
     2      219.0d0, 236.0d0, 249.0d0, 256.0d0/                      
      data xcrmin/ 55.0d0, 56.0d0,2*58.0d0,59.0d0,60.0d0/                       
      data surtax/8*1.0d0,.9230d0,1.0d00,.8340d0,1.0d0,                         
     & 3*.9020d0,33*1.0d0,las*1.d0/                                                      
      data unex/20000.0d0, 25000.0d0, 3*20000.0d0, 0.0d0, 20000.0d0/            
      data stand/1800.0d0, 3000.0d0, 1500.0d0, 2640.0d0, 3000.0d0,              
     & 1500.0d0, 2640.0d0/                                                      
c Standard Deduction is Table 6 in 2022
c https://digitalcollections.library.oregon.gov/nodes/view/252888
      data stand02/                                                             
     &     1640.0d0, 3280.0d0, 1640.0d0, 2640.0d0, 3280.0d0, 1640.0d0,          
     &     2640.0d0/       
c Form 40 single standard deduction, the dependent worksheet cap.
      dimension depcap(2002:2021)
      data depcap/
     2 1640,1670,1720,1770,1840,1825,1865,1945,1950,1980,
     2 2025,2080,2115,2145,2155,2175,2215,2270,2315,2350/
      data old/ 1200.0d0, 2*1000.0d0, 1200.0d0, 2*1000.0d0,1200.0d0/            
      data care/ 5000.0d0, .30d0, 10000.0d0, .150d0, 15000.0d0,                 
     & .080d0, 25000.0d0, .060d0,                                               
     &  35000.0d0, .050d0, 45000.0d0, .040d0, 1.e20, 0.0d0/                     
c                                                                               
c indexing never went into effect.                                              
      rt = 0.                                                                   
      sing = 0                                                                  
      mst = int(d(2))                                                        
c A dependent has no self exemption. Only a joint return has
c two taxpayers for the income exclusion and credits below.
      txp=merge(2d0,1d0,mst.eq.2)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      ided = int(d(4))                                                       
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)sing = 1                              
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     &    phas92=100000.*aif92(law)/sep                                         
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
      do 1000 i=1,4                                                             
      do  999 j=1,2                                                             
        tab12(j,i) = tbase(j,i)                                                 
999   continue                                                                  
1000  continue                                                                  
c AGI                                                                           
c      agi=c(2) - d(22)(i am not sure state tax refund is not taxable 05
      agi=c(2)                                                             
      if(law.ge.1982.and.law.le.1986) then                                      
        agi=agi+c(32)                                                      
c Oregon retained the 1980 IRC in 1982. ORS 316.695(6) then
c continued the $200/$400 limit. c(4) is net of federal relief.
        agi=agi-max(0d0,min(c(4)+d(14),100d0*txp))
      endif              
c code follows different federal laws                                           
      if(law.ge.1981.and.law.le.1984) then                                      
        unx=unex(mst)                                                           
        untax=min(.5*max(agi-unx,0.0d0),d(82))                               
        agi=agi+c(78)-untax                                                
      endif                                                                     

c Social Security Benefits are not taxable in Oregon                            
      if(law.ge.1984) agi=agi-c(79)                                        
      agi=max(agi,0.0d0) 
                     
c ORS 316.680 and 316.685. Include federal AMT on either
c deduction election. Federal credits are limited to regular
c tax through 1999 and can offset AMT from 2000.
      fedtax=max(0d0,c(52)+c(70)-d(44)-c(58))
c ORS 316.067(1)(b), 316.068(4). Include the Form 4625
c income tax (IRC 56) before applying the separate or full cap.
      if (law.le.1978.and.in(int(d(103)),1977,1978))
     &   fedtax=fedtax+c(63)
      if(law.ge.1980)fedtax=fedtax+d(34) 
      if(law.ge.1981)fedtax=fedtax+d(42)
c The tax rebates (economic stimulus payments) from the IRS may reduce          
c 2008 federal tax subtraction.                                                 
      if(law.eq.2008) fedtax =                                                  
     &   max(0.0d0,fedtax - 600*d(7) - 300*d(8))                          
c 2009-2010 please use Making work pay credit                                   
      fedtax = max(0.0d0,fedtax - c(94))
c 2020 recovery stimulus credit                                                 
      fedtax = max(0.0d0,fedtax - c(186))
c 2021 CTC refundable                                                           
      if(law.eq.2021) fedtax = max(0.0d0,fedtax-c(93)-c(53))                   
c The subtraction is limited by the AGI phaseouts
      nlim = 1                                                                  
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.4.or.mst.eq.7) nlim=2                   
      fagi = c(2)
      if(law.ge.2021.and.int(extnd(88)).eq.1) then
         if(fagi.lt.125000.*nlim) then
            fedlim = 7050.d0
         else if(fagi.lt.130000.*nlim) then
            fedlim = 5650.d0
         else if(fagi.lt.135000.*nlim) then
            fedlim = 4200.d0
         else if(fagi.lt.140000.*nlim) then
            fedlim = 2800.d0
         else if(fagi.lt.145000.*nlim) then
            fedlim = 1400.d0
         else
              fedlim = 0.d0
         endif
         fedlim=fedlim*(fed(law)/fed(2021))/sep
      else
         fedlim = fed(law)/sep
         fedpo=max(0.d0,fagi-122500.d0*nlim)*fedlim/(nlim*25000.d0)
         fedlim=max(0.d0,fedlim-fedpo)
      endif
      fedtax=twn(fedtax,0.0d0,fedlim)                
c Standard Deduction                                                            
      if(law.le.1986) then                                                      
        stded=twn(.13*agi,1050.0d0/sep,1500.0d0/sep)                            
      else if(law.ge.1987.and.law.le.2001) then                                 
        stded=stand(mst)+((d(9)+d(10))*old(mst))                          
        if(d(7).lt.1.)stded=500.0d0                                          
      else if(law.ge.2002) then                                                 
        if(d(105).gt.0) then
           stded=ordepstd(law,d,c,depcap(law))
        else
           stded=stand02(mst)*aifst(law)
        endif
        stded=stded+(d(9)+d(10))*old(mst)
      endif                                                                     
c State Tax Declaration Phaseout                                                
      tx = 0.d0                                                                 
      if(law.le.2013) then                                                      
        tx=d(50)                                                             
      else if(law.ge.2014.and.law.le.2017) then                                 
        tx = max(d(52),d(50))                                             
      endif                                                                     
      if(law.ge.1991) then                                                      
        ag = max(0.0d0,c(2))                                               
c Schedule OR-A lines 1-4 include premiums and prescriptions,
c even when the federal return takes the standard deduction.
        if(law.ge.2018) then
           xlin4=max(0d0,d(47)+d(48)+d(49)-.075d0*ag)
        else
           xlin4=c(230)
        endif
        if(law.le.2017) then                                                    
          xlin8=tx+d(51)+d(54)                                            
        else                                                                    
          xlin8=min(10000.d0/sep,d(51)+d(54))                             
        endif                                                                   
        xlin11=d(53)                                                         
c Through 2017 c(30) already carries the allowed interest.
c It is outside the section 68 base used to prorate Oregon
c income tax (OAR 150-316-0557, 2017 Pub. OR-17, page 88).
c From 2018 Schedule OR-A line 16 uses Form 4952 directly.
        xlin12=d(56)+d(53)
        if(law.ge.2018) xlin12=xlin12+c(236)
        xlin16=d(58)+d(59)+d(60)                                       
        xlin17=max(0.0d0,d(61)-.1*ag)                                        
        xlin18=d(26)                                                         
        if(law.le.2017) then                                                    
          xlin24=max(d(27)+d(63)-.02*ag,0.0d0)                            
        else                                                                    
c no misc ded subject to 2% floor in 2018                                       
          xlin24=0.d0                                                           
        endif                                                                   
        xlin25=d(66)                                                         
        xtot=xlin4+xlin8+xlin12+xlin16+xlin17+xlin18+xlin24+                    
     &   xlin25                                                                 
        xdiff=xtot-xlin4-xlin11-xlin17                                          
        if(xdiff.gt.0.d0.and.law.le.2017) then                                  
          xdiff2=c(2) - phas92                                             
          if(xdiff2.gt.0.) then                                                 
            xconst=min(.8*xdiff,.03*xdiff2)                                     
            xlin26=xtot-xconst                                                  
            xprop=(xdiff-(xtot-xlin26))/xdiff                                   
            tx=xprop*tx                                                         
          endif                                                                 
        endif                                                                   
      endif     
      if(law.le.2017) then                                                      
        xitded=max(0.0d0,c(30) -c(34)- tx)                            
      else                                                                      
        xitded = xtot                                                           
c 2020 cares act                                                                
        if(law.eq.2020.and.c(26).lt.1) xitded =                            
     &  xitded - min(300.d0,d(58))                                           
      endif                                                                     
c     Itemized Deductions for old  people                                       
      if((law.ge.1992..and.law.le.2017).and.d(9).gt.0) then                  
        xitded=max(0.0d0,c(30)-c(34)-tx-c(20)+                      
     &   min(d(47)+d(48)+d(49),.075d0*c(2)))                      
      endif                                                                     
c      if(ided.eq.-2.and.law.eq.1999) xitded=0.                                 
      if(ided.eq.-2.and.(law.lt.2008.or.law.gt.2009)) xitded=0.
c next line is for dctest                                                       
c      if(agi.le.25000) xitded=0                                                
c                                                                               
      deduc=max(stded,xitded)                                                   
      exemp = 0.                                                                
      if(law.le.1982) exemp=c(68)*xmp(law)                               
      taxinc=max(0.0d0,agi-deduc-exemp-fedtax)                                  
      if(law.ge.1994) then                                                      
         do 22 i=1,2                                                            
         do 20 j=1,3                                                            
         tabm(i,j)=tabm87(i,j)                                                  
         tabs(i,j)=tabs87(i,j)                                                  
20       continue                                                               
22       continue                                                               
         if(law.eq.1994) then                                                   
           do 40 i=1,2                                                          
            tabm(1,i)=tab94m(i)                                                 
            tabs(1,i)=tab94s(i)                                                 
40         continue                                                             
         endif                                                                  
         if(law.eq.1995) then                                                   
           do 50 i=1,2                                                          
            tabm(1,i)=tab95m(i)                                                 
            tabs(1,i)=tab95s(i)                                                 
50         continue                                                             
         endif                                                                  
         if(law.eq.1996) then                                                   
           do 60 i=1,2                                                          
            tabm(1,i)=tab96m(i)                                                 
            tabs(1,i)=tab96s(i)                                                 
60         continue                                                             
         endif                                                                  
         if(law.eq.1997) then                                                   
           do 70 i=1,2                                                          
            tabm(1,i)=tab97m(i)                                                 
            tabs(1,i)=tab97s(i)                                                 
70         continue                                                             
         endif                                                                  
         if(law.eq.1998) then                                                   
           do 80 i=1,2                                                          
            tabm(1,i)=tab98m(i)                                                 
            tabs(1,i)=tab98s(i)                                                 
80         continue                                                             
         endif                                                                  
         if(law.eq.1999) then                                                   
           do 90 i=1,2                                                          
            tabm(1,i)=tab99m(i)                                                 
            tabs(1,i)=tab99s(i)                                                 
90         continue                                                             
         endif                                                                  
         if(law.eq.2000) then                                                   
           do 100 i=1,2                                                         
            tabm(1,i)=tab00m(i)                                                 
            tabs(1,i)=tab00s(i)                                                 
100        continue                                                             
         endif                                                                  
         if(law.ge.2001.and.law.le.2003) then                                   
           do 101 i=1,2                                                         
            tabm(1,i)=tab01m(i)                                                 
            tabs(1,i)=tab01s(i)                                                 
101        continue                                                             
         endif                                                                  
      endif                                                                     
      num = 2                                                                   
      if(sing.eq.1) num = 1                                                     
      if (law.le.1981) then                                                     
         if(sing.eq.0)                                                          
     &    call look(tabm77,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
         if(sing.eq.1)                                                          
     &    call look(tabs77,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.ge.1982.and.law.le.1986) then                                 
         if(sing.eq.0)                                                          
     &    call look(tabm82,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
         if(sing.eq.1)                                                          
     &    call look(tabs82,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.ge.1987.and.law.le.1993) then                                 
         if(sing.eq.0)                                                          
     &    call look(tabm87,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)              
         if(sing.eq.1)                                                          
     &    call look(tabs87,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.ge.1994.and.law.le.2003) then                                 
         if(sing.eq.0)                                                          
     &    call look(tabm,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)                
         if(sing.eq.1)                                                          
     &    call look(tabs,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.2004.and.law.lt.2008) then                                 
         do 2005 i=1,2                                                          
         tab05(1,i) = t05(i,law)                                                
2005     continue                                                               
         taxy = taxinc/num                                                      
         call look(tab05,taxy,3,n,statx,1.0d00,0.0d0,rt,d)                   
         statax = num * statx                                                   
      else if(law.ge.2008.and.law.lt.2011) then                                 
         do 2009 i=1,2                                                          
         tab09(1,i) = t09(i,law)                                                
2009     continue                                                               
         taxy = taxinc/num                                                      
         call look(tab09,taxy,5,n,statx,1.0d00,0.0d0,rt,d)                   
         statax = num * statx                                                   
      else if(law.ge.2011.and.law.le.2012) then                                 
         do 2012 i=1,2                                                          
         tab12(1,i) = t12(i,law)                                                
2012     continue                                                               
         taxy = taxinc/num                                                      
         call look(tab12,taxy,4,n,statx,1.0d00,0.0d0,rt,d)                   
         statax = num * statx                                                   
      else if(law.ge.2013.and.law.le.2019) then                                 
         do 2013 i=1,2                                                          
         tab12(1,i) = t12(i,law)                                                
2013     continue                                                               
c For filing single or married/RDP filing separately                            
         if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                   
     &    call look(tab12,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)               
         if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then                  
c For filing jointly, hoh, or qualifying widow with dependent child             
           do 2014 i=1,3                                                        
           tab12(1,i) = tm13(i,law)                                             
2014       continue                                                             
           call look(tab12,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)              
         endif                                                                  
      else if(law.ge.2020) then                                                 
         taxy = taxinc/num                                                      
         if(law.ge.2020) call look                                                        
     &      (tab20(1,1,law),taxy,4,n,statx,1d0,0d0,rt,d)                   
         statax = num * statx                                                   
      endif                           
      altax=0.                                                                  
      if(law.le.1986) then
        prefs=c(36)
        prefscale=c(169)
c ORS 316.037(4)(b) uses IRC 57. Only the 1979-82 federal
c calculation omits the gain deduction from c(36). Form 4726
c line 8 (including a reported d(164)) excludes it. In 1982
c there is no Form 4726. Combine Form 6251 lines 4a and 4b
c with any other Form 4625 preferences. Option 49's omitted
c input has been restored by nlaw.
        ifedyr=int(d(101))
        if(in(ifedyr,1979,1982)) then
           if(ifedyr.eq.1982) then
              prefs=c(35)
              if(int(extnd(49)).ne.81) prefs=prefs+max(0d0,d(81))
           endif
           prefs=prefs+c(7)
           if(int(extnd(49)).ne.18)
     &        prefs=prefs+.6d0*max(0d0,d(18))
           prefscale=c(170)
        endif
        qual=0
c ORS 316.037(2),(5). Both preference limits are exclusive.
c A tie has zero excess. Only positive excess can reach look.
        preftol = 64.d0*epsilon(1.d0)*prefscale
        if (prefs-10000.d0/sep.gt.preftol) qual=1
c ORS 316.037(2)(a),(4)(a),(5) includes federal AGI of exactly
c $20,000 ($10,000 separate), before Oregon adjustments.
c law79 already strips TAXSIM's dividend mill in all years 1977-86.
        prefagi = c(2)
c law79 retains the magnitudes behind federal AGI in c(166).
        agitol = 64.d0*epsilon(1.d0)*c(166)
        if (prefagi-20000.d0/sep.ge.-agitol.and.
     &      prefs-3000.d0/sep.gt.preftol) qual=1
        if(qual.eq.1)                                                           
     &   call look(tabmin,prefs,6,n,altax,1.d0/sep,0.d0,art,d)
      endif                                                                     
      statax=statax+altax                                                       
      statax=max(0.0d0,statax)                                                  
      taxbc = statax                  

c Credits
c ORS 316.087 allows 15% of the federal elderly credit claimed.
c From 1984 the care credit uses available federal tax first.
      ecred = 0.
c Schedule R requires age 65 for filers with wages alone.
      if(law.le.1986.and.d(9).gt.0) then
        taxleft=max(0.d0,c(52)-c(51))
        if(law.ge.1984) taxleft=max(0.d0,taxleft-c(53))
        ecred=.15d0*min(taxleft,c(54))
      endif

c Child Care
      chcr = 0.                                                                 
      if(law.le.1978) then                                                      
        chcr=.4*c(53)                                                      
      else if(law.ge.1979.and.law.lt.1987) then                                 
        taxmax=max(0.0d0,c(1)-c(58))                                  
        chcr=min(.4*taxmax,.4*c(53))                                       
      else if(law.ge.1987.and.law.le.2015) then                                 
c child and dependent care credit expired as of January 1, 2016                 
         ecred=.4*c(54)                                                    
         if(law.eq.1987.or.law.eq.1988) then                                    
           chcr=.4*c(53)                                                   
         else                                                                   
           if(c(53).gt.0) then                                             
              y=max(0.0d0,c(29))                                           
              chcr=tablki(care,7,y,d)*                                       
     &     min(c(37),min(d(64),min(2.0d0,d(8))*child(law)))          
           endif                                                                
         endif                                                                  
      endif     
      rcred = 0.     
c ORS 316.157. Credit 811 doubles the limits only on joint returns.
      if(law.ge.1991) then 
         pension=d(20)+d(72)
         if(pension.gt.0.and.agi.le.(22500.*txp)) then
            call penalloc(d,pension,55,pent,pens)
            if(d(205).lt.62) pent=0
            if(d(206).lt.62) pens=0
            retinc=maX(0.d0,pent+pens)             !xline3
            base=max(0d0,7500.d0*txp-d(91))        !xline6
            h=max(0d0,agi+d(41)-(15000.d0*txp))    !xline9
            rcred=0.09d0*(min(retinc,max(0.d0,base-h)))
         endif
      endif

      polit=0.                                                                  
      if(law.ge.1978.and.law.le.1986) then                                      
        polit=min(.5*c(25),25.*d(7))                                    
      else if(law.ge.1987) then                                                 
        polit=min(d(35),50.*d(7))                                         
      endif                                                                     
      altcr=min(d(38),1000.0d0)                                              

c Exemption Credit
      gcred = 0.
      if(law.ge.1983) gcred=orgcred(d,c,law,xcred(law))
c Exemption Credit Phaseout since 2007 and through 2012                         
      if(law.ge.2007.and.law.le.2012) then                                      
        phasa = aif92(law) * 100000                                             
        if(mst.eq.4.or.mst.eq.7) then                                           
          phasa = 1.25 * phasa                                                  
        else if(mst.eq.2.or.mst.eq.5.or.sep.eq.2) then                          
          phasa =   1.5 * phasa/sep                                               
        endif                                                                   
        if(c(2).gt.phasa) then                                             
c Minimum credit                                                                
          gcrmin = xcrmin(law) * c(68)                                     
          nl4 = int((c(2) - phasa)/(2500.d0/sep) + 1)                      
          xl5 = nl4 * 0.02                                                      
          gcred = max(gcrmin,gcred * (1-xl5))                                   
        endif                                                                   
      endif                                                                     

c Earned Income Credit 
      if(law.ge.2017.and.ndeplt(3,d).gt.0) then
         earncr=eicr022(law)*c(59)
      elseif(law.ge.1997) then 
         earncr=eicr(law)*c(59)
      else
         earncr=0
      endif

c Through 2015 Schedule WFC uses federal exemptions.
      numhh = int(max(1.0d0,min(8.0d0,c(68))))                             
c WFC expired as of Jan 1, 2016.1997-2002 nonref;2003-2015 refund               
      famcr = 0.                                                                
c ORS 315.262(1)(f) requires a qualifying child under 13.
      ncccr = min(2,numlt(13,d))
      if(in(law,1997,2015).and.sep.eq.1.and.ncccr.gt.0) then
        if(c(37).ge.wfei(law).and.                                         
     &       d(12)+d(14)+max(0.0d0,c(6)).lt.wfdiv(law)) then         
        do 1 i=1,6                                                              
          fam(1,i) = 0.                                                         
          if(law.ge.1997) fam(1,i) = fam97(numhh,i)*aifam(law)                  
1       continue                                                                
        famcr = d(64) * tablki(fam,7,c(2),d)                         
       endif                                                                    
      endif              
c non-refundable credits
      credit=polit+ecred+chcr+altcr+gcred+rcred
      if(law.ge.1997.and.law.le.2005) then                                      
         credit=credit+earncr                                                    
         if(law.le.2002) credit=credit+famcr                                     
      endif
c v38: dependent care credit plus the Working Family credit
      chcr=chcr+famcr
      statax=max(0.0d0,statax-credit)
      if(law.ge.2003) then                                                      
          statax = statax - famcr                                               
          credit = credit + famcr                                               
      endif
      if(law.ge.2006) then                                                      
          statax = statax - earncr                                              
          credit = credit + earncr          
      endif
      wfhdc = 0.d0
      if(law.ge.2016.and.sep.eq.1.and.ncccr.gt.0.and.
     &   d(64).gt.0.d0) then
         agip=max(agi,c(2))-0.003d0
         if(agip.gt.0d0) then
            expens = min(d(64),12000.0d0*ncccr)
            earnh = d(85)+d(211)+d(212)+d(17)-d(216)
            if(mst.eq.2) then
               earns = d(86)+d(214)+d(215)+d(216)
               expens = max(0.0d0,min(expens,earnh,earns))
            else
               expens = max(0.0d0,min(expens,earnh))
            endif

            num = int(c(68))
            agi24=agip*povert(1,2024)/povert(1,law)
c corrected for 2021
            if(law.eq.2021) agi24=agip*158160d0/133980d0
c Schedule OR-WFHDC counts a filer claimed as a dependent.
            numh=twn(txp+d(8),2d0,8d0)
            irow=itablt(wftab(1,numh),25,agi24)
            fp=0d0
            if(irow.le.24) then 
               pct=(1d0-fp)*ipct36(irow)+fp*ipct36(irow+1)
            else
               pct=0d0
            endif
c The age columns use January 1, when a child is a year younger
c than at year end (ORS 315.264(2)). Row W (23) is 6, 6, 4.
            iage3=3
            iage6=6
            if(agevars) iage3=4
            if(agevars) iage6=7
            if(irow.le.23) then
               if(numlt(iage3,d).gt.0) then
                  if(irow.lt.23) pct=pct+2d0
               elseif(numlt(iage6,d).le.0) then
                  pct=pct-3d0
                  if(irow.eq.23) pct=4d0
               endif
            endif
            wfhdc=expens*pct/100d0
         endif
      endif
      if(law.ge.2016) chcr=wfhdc

c Oregon Kids Credit
      if(law.ge.2023) then 
         numkid=numlt(6,d)
         ctcmax=min(5,numkid)*1000d0
         factor=twn((agi-ctcspo(law))/5000d0,0d0,1d0)
         ctc=ctcmax*(1d0-factor)
      else
         ctc=0d0
      endif
      statax=statax-wfhdc-ctc 
      credit = credit + wfhdc+ctc
      surt=statax*(1d0-surtax(law))
      if(statax.gt.0) statax=statax*surtax(law)
c The Oregon surplus credit (kicker) -- refundable                              
c https://digitalcollections.library.oregon.gov/nodes/view/197628
c Add the kickers, so a later one does not overwrite an earlier one.
c 2017 OR-40-FY p.18 line 36: 5.6 percent of 2016 liability.
c 2019 OR-40-FY p.17 line 34: 17.171 percent of 2018 liability.
c 2021 OR-40 inst p.18: 17.341 percent of 2020 liability.
      if(extnd(30).gt.0) then
         rebate=0 
         if(law.eq.2017) rebate=.056*taxbc
         if(law.eq.2019) rebate=.17171*taxbc
         if(law.eq.2021) rebate=.17341*taxbc
      else
         rebate=rebatef(.056*taxbc,law,2016,2017)
     &         +rebatef(.17171*taxbc,law,2018,2019)
     &         +rebatef(.17341*taxbc,law,2020,2021)
      endif

      statax = statax - rebate   
      credit = credit + rebate + surt
      return                                                                    
      end                                                                       

c ORS 316.085(5). From 2013 only federal AGI above the limit
c disallows the credit. Remove the dividend marker and its effect
c on taxable Social Security before testing the inclusive limit.
      double precision function orgcred(d,c,law,amount)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      orgcred=amount*c(68)
      if(law.lt.2013) return
      mst=int(d(2))
      ngcred=int(d(7))
      if(mst.eq.4.or.mst.eq.7.or.mst.eq.5) ngcred=2
      agitol=childtol(d,c,law,.false.,0d0)
      if(cleanfagi(d,c)-100000d0*ngcred.gt.agitol) orgcred=0d0
      end

c ORS 316.695(8), Form OR-40 dependent standard deduction.
c Limit the basic amount before adding amounts for age or blindness.
      double precision function ordepstd(law,d,c,cap)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      dimension depmin(2002:2025),addon(2002:2025)
      data depmin/2*750,2*800,2*850,900,4*950,2*1000,
     &            4*1050,3*1100,1150,1250,1300,1350/
      data addon/4*250,7*300,9*350,2*400,2*450/
c Earned income is pay for work and net self-employment less
c deductible SE tax. Alimony and IRA adjustments affect AGI only.
      semp=d(17)+d(211)+d(214)+d(212)+d(215)
      seded=.5d0*c(175)
      if(law.eq.2011.or.law.eq.2012) seded=c(214)
      earned=d(11)+semp-seded
      ordepstd=min(cap,max(depmin(law),earned+addon(law)))
      return
      end

      subroutine ortax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call ortax77(d,c,statax,law)
      else
         call ortax22(d,c,statax,law)
      endif
      return
      end
      subroutine ortax22(d,c,statax,law)
c 2024 rates https://or-us.icalculator.com/income-tax-rates/2024.html
      implicit double precision (A-H,O-Z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      parameter(last=2025,las=1)                                       
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      namelist/or38/agi,taxy,taxinc,taxbc,m123,
     & polit,ecred,chcr,altcr,gcred,rcred,ctc,
     & ncccr,expens,earns,num,agi24,numh,irow,
     & fp,pct,wfhdc,rebate,pent,pens,retinc,h
      dimension d(255),c(255)     
      dimension tab22(2,4,2022:last)
      dimension fed(2021:last),xcred(2022:last)
      dimension old(1:7)                                      
      dimension aifst(2022:last),                       
     & povert(2,2022:last),agimax(2,2022:last),                    
     & eicr(2022:last),eicr022(2022:last),ctcspo(2022:last)
      integer sep,qual                                                     
c     ipct is indexed from 1,2,..,25 corresponding to A,B,...,Y
c not sure what 31 is all about. We ignore <3 and >6 values, use 3-6 only.
      dimension ipct36(31),ipct612(31)
      dimension ctca(2022:last)

      dimension stdeda(3,2022:last)
      data stdeda/
     2 2420,4840,3895,  2605,5210,4195, 2745,5495,4420,
     5 2835,5670,4560/

      dimension fedlima(2,6,2022:last)
      data fedlima/
     2 125000,7250, 130000,5800, 135000,4350,
     & 140000,2900, 145000,1450,   1d20,   0,
     3 125000,7800, 130000,6250, 135000,4700,
     & 140000,3100, 145000,1550,   1d20,   0,
     4 125000,8250, 130000,6600, 135000,4950,
     & 140000,3300, 145000,1650,   1d20,   0,
     5 125000,8500, 130000,6800, 135000,5100,
     & 140000,3400, 145000,1700,   1d20,   0/

       dimension aif24(2022:last)
c Ratios of agi last limit for 8 exemptions to 2024 value
       data aif24/1.1306,1.0420,1.0,.9735/

      data ctca/0,1000,1000,1050/

      data ipct612/ 5, 15, 25, 35, 45, 50, 55, 60, 65, 70,
     &          70, 66, 61, 56, 50, 45, 42, 42, 42, 42,
     &          40, 35, 30, 25, 15,  5,  4,  4,  4,  4,  0/
      data ipct36/
     a  8,18,28,38,48,53,58,63,68,73,
     j 69,64,59,53,48,45,43,38,33,28,
     u 18,8,6,4,0,6*0/
c "income limit for full credit" OR-40 instructions   
c Kids Credit worksheet "Phaseout amount" (2023 line 4 $25,000,
c 2024 line 4 $25,750, 2025 line 5 $26,550); credit ends $5,000 above
      data ctcspo/2*25000d0,25750d0,las*26550d0/

c "percentage of federal EITC"
c Table 7 in 2022 instructions. Younger than 3 not modeled.                                                   
      data eicr/3*.09d0,las*.09/                               
      data eicr022/3*.12,las*.12/
c Working Family Household and Dependent Care Credit.
c see http://aspe.hhs.gov/poverty-guidelines 2nd number is 
c additional per person. 
      data povert/                                                              
     2 13590.d0,4720.d0,
     3 14580.d0,5140.d0,
     4 15060d0,5380d0,
     5 las*15650d0,las*5500d0/
c    6 15960d0,5680/                                                      
c agimax,povert are on schdule OR-WFHDC
c "agi limit" first row, row2-row1 from OR-WFHDC
       data agimax/                                                             
     2 54930.d0,14160.d0,                                                       
     3 59160.d0,15420.d0,
     4 62355.d0,16253.d0, 
     5 63450.d0,16500.d0/
      dimension wftab(25,2:8)
c From 2024 Publication OR-WFHDC-TB household size 2
      data wftab/ 
     2  2044d0,  4088d0,  6132d0,  8176d0, 10220d0,
     & 12264d0, 14308d0, 16352d0, 18396d0, 22484d0,
     & 24528d0, 26572d0, 28616d0, 30660d0, 32704d0,
     & 40880d0, 42924d0, 44968d0, 47012d0, 49056d0,
     & 51100d0, 53144d0, 57232d0, 61320d0,    1d20,
     3  2582d0,  5164d0,  7746d0, 10328d0, 12910d0, 
     & 15492d0, 18074d0, 20626d0, 23238d0, 28402d0,
     & 30984d0, 33566d0, 36148d0, 38730d0, 41312d0,
     & 51640d0, 54222d0, 56804d0, 59386d0, 61968d0,
     & 64550d0, 67132d0, 72296d0, 77460d0,    1d20,
     4  3120d0,  6240d0,  9360d0, 12480d0, 15600d0,
     & 18720d0, 21840d0, 24960d0, 28080d0, 34320d0,
     & 37440d0, 40560d0, 43680d0, 46800d0, 49920d0,
     & 62400d0, 65520d0, 68640d0, 71760d0, 74880d0,
     & 78000d0, 81120d0, 87360d0, 93600d0,    1d20,
     5  3658d0,  7316d0, 10974d0, 14632d0, 18290d0,
     & 21948d0, 25606d0, 29264d0, 32922d0, 40238d0,
     & 43896d0, 47554d0, 51212d0, 54870d0, 58528d0,
     & 73160d0, 76818d0, 80476d0, 84134d0, 87792d0, 
     & 91450d0, 95108d0,102424d0,109740d0,    1d20,
     6  4196d0,  8392d0, 12588d0, 16784d0, 20980d0,
     & 25176d0, 29372d0, 33568d0, 37764d0, 46156d0,
     & 50352d0, 54548d0, 58744d0, 62940d0, 67136d0,
     & 83920d0, 88116d0, 92312d0, 96508d0,100704d0,
     &104900d0,109096d0,117488d0,125880d0,    1d20,
     7  4734d0,  9468d0, 14202d0, 18936d0, 23670d0, 
     & 28404d0, 33138d0, 37872d0, 42606d0, 52074d0, 
     & 56808d0, 61542d0, 66276d0, 71010d0, 75744d0, 
     & 94680d0, 99414d0,104148d0,108882d0,113616d0,
     &118616d0,123084d0,132552d0,142020d0,    1d20,
     8  5272d0, 10544d0, 15816d0, 21088d0, 26360d0,
     & 31632d0, 36904d0, 42176d0, 47488d0, 57992d0,
     & 63264d0, 68536d0, 73808d0, 79080d0, 84352d0,
     &105440d0,110712d0,115984d0,121256d0,126528d0,
     &131800d0,137072d0,147616d0,158160d0,    1d20/                   
                                                     
      data aifst/                                                               
     &  1.480d0, 1.5884d0, 1.67967,las*1.72866/     
 
      data tab22/                                                               
     2 3750d0,4.75d0, 9450d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     3 4050d0,4.75d0,10200d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     4 4300d0,4.75d0,10750d0,6.75d0,125d3,8.75d0,1.d20,9.90d0,
     5 4400d0,4.75d0,11100d0,6.75d0,125d3,8.75d0,1.d20,9.90d0/

c        1      2      3      4      5      6      7     8                      

c Federal Tax Liability Subtraction AGI Phaseout. Table 5 page 14 2022.                                          
      data fed /                                                                
     1  7050.0d0, 7250.d00, 7800.0D0, 8250.0d0,las*8500.0d0/                     
c "this is your exemption credit" 
      data xcred/                                                               
     2      219.0d0, 236.0d0, 249.0d0, 256.0d0/                      

      dimension m123a(7)
      data m123a/1,2,1,3,1,1,1/

c Standard Deduction is Table 6 in 2022
c https://digitalcollections.library.oregon.gov/nodes/view/252888
      data old/ 1200.0d0, 2*1000.0d0, 1200.0d0, 2*1000.0d0,1200.0d0/            
c                                                                               
c indexing never went into effect.                                              
      rt = 0.                                                                   
      mst = int(d(2))                                             
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      ided = int(d(4))                                                       
c AGI                                                                           
      agi=c(2)                                                             

c Social Security Benefits are not taxable in Oregon                            
      agi=agi-c(79)                                        
      agi=max(agi,0.0d0) 
c OR-40 line 10 worksheet starts with Form 1040 line 22,
c including AMT after nonrefundable credits.
      fedtax=max(0d0,c(52)+c(70)-d(44)-c(58))
      fedtax=fedtax+d(34)+d(42)
c The subtraction is limited by the AGI phaseouts. Separate filers
c use their full AGI and half the cap (OR-40 instructions, Table 4).
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.4.or.mst.eq.7) then
         tabval=c(2)/2
      else
         tabval=c(2)
      endif
      fedlim=tablki(fedlima(1,1,law),6,tabval,d)/sep
      fedtax=twn(fedtax,0.0d0,fedlim)                

c Standard Deduction   
      m123=m123a(int(d(2)))                                                         
      stded=stdeda(m123,law)
      if(d(105).gt.0) stded=ordepstd(law,d,c,stded)
      stded=stded+(d(9)+d(10))*old(mst)

c State Tax Declaration Phaseout                                                
      tx = 0                                                                 
      ag = max(0.0d0,c(2))                                               
c Schedule OR-A uses 7.5% of federal AGI even when the federal
c return takes the standard deduction and clears c(20).
      xl4=max(0d0,d(47)+d(48)+d(49)-.075d0*ag)
c Schedule OR-A line 9 uses the federal limit, which from 2025
c falls by 30% of AGI over $500,000 ($250,000 separate), to $10,000.
      saltlim=saltlimf(law)
      if(law.ge.2025) saltlim=saltlim
     &   -30000d0*twn((c(2)-500000d0/sep)/100000d0,0d0,1d0)
      xl8=min(saltlim/sep,d(51)+d(54))
      xl11=d(53)                                                         
c Schedule OR-A line 16, taxable portfolio investments.
      xl12=d(56)+d(53)+c(236)
      xl16=d(58)+d(59)+d(60)                                       
      xl17=max(0.0d0,d(61)-.1*ag)                                        
      xl18=d(26)                                                         
      xl24=0.d0                                                           
      xl25=d(66)                                                         
      xtot=xl4+xl8+xl12+xl16+xl17+xl18+xl24+xl25                                                                 
      xitded = xtot                                                           
      if(ided.eq.-2) xitded=0.
      deduc=max(stded,xitded)                                                   

      taxinc=max(0.0d0,agi-deduc-fedtax)                                  
      if(d(2).eq.4) then 
        num=2
      else
        num=max(1d0,d(7))
      endif
      taxy=taxinc/num
      call look(tab22(1,1,law),taxy,4,n,statx,1d0,0d0,rt,d)
c OR-40 line 20, column S (single, including dependents, or
c separate). Keep the schedule rate for v41. The printed tax
c rounds each bracket's tax separately at the band midpoint.
      if(extnd(88).eq.1d0.and.(mst.eq.1.or.sep.eq.2)
     &   .and.taxinc.lt.50000d0) then
         if(taxinc.lt.20d0) then
            midpt=10
         else if(taxinc.lt.50d0) then
            midpt=35
         else if(taxinc.lt.100d0) then
            midpt=75
         else
            midpt=100*int(taxinc/100d0)+50
         endif
         statx=0d0
         bottom=0d0
         do 100 i=1,3
            top=min(dble(midpt),tab22(1,i,law))
            statx=statx+anint((top-bottom)*tab22(2,i,law)/100d0)
            bottom=top
  100    continue
      endif
      statax=statx*num
      taxbc = statax                  

c Credits
c ORS 316.157. Credit 811 doubles the limits only on joint returns.
      txp=merge(2d0,1d0,mst.eq.2)
      ecred = 0.                                                                

c Child Care
      chcr = 0.                                                                 
      rcred = 0.     

c Retirement Credit
      pension=d(20)+d(72)
c OR-17, household income. Limit each net loss to $1,000.
c Add back only losses still included after Form 461.
      business=d(17)+d(211)+d(214)+d(212)+d(215)
      excess=max(0d0,-1000d0-business)+max(0d0,-1000d0-c(8))
      household=c(2)-c(79)+d(41)+max(0d0,-1000d0-c(6))
     &         +max(0d0,excess-c(226))
      if(pension.gt.0.and.household.lt.22500d0*txp) then
         call penalloc(d,pension,55,pent,pens)
         if(d(205).lt.62) pent=0
         if(d(206).lt.62) pens=0
         retinc=maX(0.d0,pent+pens)             !xline3
         base=max(0d0,7500.d0*txp-d(91))        !xline6
         h=max(0d0,household-15000d0*txp)        !xline9
         rcred=0.09d0*(min(retinc,max(0.d0,base-h)))
      endif

      polit=min(d(35),50.*d(7))                                         
      altcr=min(d(38),1000.0d0)                                              

c Exemption Credit
      gcred=orgcred(d,c,law,xcred(law))

c Earned Income Credit 
      if(ndeplt(3,d).gt.0) then
         earncr=eicr022(law)*c(59)
      else 
         earncr=eicr(law)*c(59)
      endif

c non-refundable credits
      credit=polit+ecred+chcr+altcr+gcred+rcred
      statax=max(0.0d0,statax-credit)
      statax = statax - earncr             
      credit = credit + earncr          
      wfhdc = 0.d0
      ncccr = min(2,numlt(13,d))
      if(sep.eq.1.and.ncccr.gt.0.and.d(64).gt.0.d0) then
         agip=max(agi,c(2))-0.003d0
         if(agip.gt.0d0) then
            expens = min(d(64),12000.0d0*ncccr)
            earnh = d(85)+d(211)+d(212)+d(17)-d(216)
            if(mst.eq.2) then
               earns = d(86)+d(214)+d(215)+d(216)
               expens = max(0.0d0,min(expens,earnh,earns))
            else
               earns=0
               expens = max(0.0d0,min(expens,earnh))
            endif
            num = int(c(68))
c            agi24=agip*povert(1,2024)/povert(1,law)
            agi24=aif24(law)*agip
c Schedule OR-WFHDC line 12 counts a filer claimed as a dependent.
            numh=twn(txp+d(8),2d0,8d0)
            irow=itablt(wftab(1,numh),25,agi24)
            fp=0d0
            if(irow.le.24) then 
               pct=(1d0-fp)*ipct36(irow)+fp*ipct36(irow+1)
            else
               pct=0d0
            endif
c The age columns use January 1, when a child is a year younger
c than at year end (ORS 315.264(2)). Row W (23) is 6, 6, 4.
            iage3=3
            iage6=6
            if(agevars) iage3=4
            if(agevars) iage6=7
            if(irow.le.23) then
               if(numlt(iage3,d).gt.0) then
                  if(irow.lt.23) pct=pct+2d0
               elseif(numlt(iage6,d).le.0) then
                  pct=pct-3d0
                  if(irow.eq.23) pct=4d0
               endif
            endif
            wfhdc=expens*pct/100d0
         endif
      endif
      chcr=wfhdc

c Oregon Kids Credit
      numkid=numlt(6,d)
      if(sep.eq.2) numkid=0
      ctcmax=min(5,numkid)*ctca(law)
      factor=twn((agi-(ctcspo(law)))/5000d0,0d0,1d0)
      ctc=ctcmax*(1d0-factor)
      statax=statax-wfhdc-ctc
      credit = credit + wfhdc+ctc
c The Oregon surplus credit (kicker) -- refundable                              
c Every two years, the Oregon DAS determines whether there is                   
c a surplus and the amount to be returned to taxpayers as a kicker              
      rebate = 0.d0
      if(extnd(30).gt.0) then 
         if(law.eq.2023) rebate=.44280d0*taxbc
         if(law.eq.2025) rebate=.09863d0*taxbc 
      else          
c Add the kickers, so the 2024-25 call does not overwrite 2022-23.
c 2023 OR-40 inst p.19: 44.28 percent of 2022 liability.
         rebate=rebatef(.44280d0*taxbc,law,2022,2023)
     &         +rebatef(.09863d0*taxbc,law,2024,2025)
      endif
c extnd27 is never set, so this line reset extnd(27) (rebate year
c option) to 0 after the first call, and the kicker moved to the
c year paid even when extnd(27)=1 asked for the eligibility year.
c     extnd(27)=extnd27
      statax = statax - rebate   
      if(int(extnd(30)).eq.138) write(*,or38)
      return                                                                    
      end                                                                       
