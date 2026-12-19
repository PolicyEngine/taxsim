      subroutine catax77(d,c,statax,law,eicok,divadj)

c Need to look at eic calculation for 2022 - at 10000 wages 1 dep seems a bit off - drf Jan2024
c guessed 2024 values for amax,amax17,crmax,em,ym,apc others from
c str 11sep2024 Note eic params 2021+ are in subroutine
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),aif(1977:last)                            
      dimension tab77s(2,11),tab77h(2,11),tab87s(2,6),tab87h(2,6)               
      dimension tab82s(2,12),tab82h(2,12),tab3s(2,12),tab3h(2,12)               
      dimension tab1s(2,11), tab1h(2,11), tab2s(2,6), tab2h(2,6)                
      dimension rtabm(1977:1992),rtabs(1977:1992), xmpaif(1977:last)            
      dimension xmpdep(1998:last),aiftab(1977:2012),aifrent(1998:last)          
      double precision lowtab(2,6),ltab2(2,6)                                  
      dimension  amtaxh(2,12), amtaxs(2,12), aiflow(1977:1994),                 
     & aifren(1991:1992),
     & aif2(1991:1998),aif12(2012:last)
      dimension tab91h(2,8), tab91s(2,8), tab4h(2,8), tab4s(2,8)                
      dimension tab96h(2,6), tab96s(2,6), tab5h(2,6), tab5s(2,6),               
     &tab9h(2,6), tab9s(2,6),tab11h(2,6), tab11s(2,6),                          
     &tab12(2,9),ts12(8),th12(8)                                                
      double precision ira,iralim,iramax,iratax,keogh,kghlim,kghmax,            
     &lowcr,noncr
      dimension dylim(2015:last),crmax(2015:last,0:3),                          
     & amax(2015:last,0:3),ym(0:3,2017:last),em(0:3,2017:last),                 
     & amax17(0:3,2017:last)                                                    
      logical in,overlim,eicok,caeicfiler,qss,isexe,agevars,depvars,
     &        ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      integer sep,hoh                                                           
      common/xcom/x(55)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension tsx12(8),thx12(8)
      dimension yctca(3,2019:last)
      data yctca/
     9   1000d0,25000d0,20.00d0, 1000d0,25000d0,20.00d0,
     1   1000d0,25000d0,20.00d0, 1083d0,25000d0,21.66d0,
     3   1117d0,25775d0,21.66d0, 1154d0,26626d0,21.67d0,
     5   1189d0,27425d0,21.71d0/      
      data tsx12/  9.325d3, 22.107d3, 34.892d3, 48.435d3, 61.214d3,
     &           312.686d3,375.221d3,625.369d3/
      data thx12/ 18.663d3, 44.217d3, 56.999d3, 70.542d3, 83.324d3,
     &           425.251d3,510.303d3,850.503d3/
      data ym/                                                                  
     7  5320.d0, 9434.d0,13723.d0,13805.d0,                                      
     8  5601.d0, 9875.d0,14375.d0,14375.d0,                                      
     9  4350.d0, 9350.d0,14100.d0,14350.d0,                                      
     &  4400.d0, 9530.d0,14355.d0,14520.d0,                                      
     1  4600.d0,10800.d0,14950.d0,15150.d0,
     2  4950.d0,10800.d0,16300.d0,16400.d0,
     3  5150.d0,11200.d0,16750.d0,16950.d0,
     4  5428.d0,11804.d0,17654.d0,17865.d0,
     5  5591.d0,12158.d0,18184.d0,18401.d0/                   
c from FTB 3514 instructions eic value at clawback inflection point                 
      data em/                                                                  
     7 100.d0,248.d0,249.d0,269.d0,                                             
     8 102.d0,256.d0,254.d0,255.d0,                                             
     9 200.d0,506.d0,509.d0,502.d0,                                             
     & 200.d0,506.d0,509.d0,502.d0,                                             
     1 212.d0,536.d0,535.d0,534.d0,
     2 232.d0,3*578.d0,237.d0,3*595.d0,
     4 245.d0,3*627.d0,252.d0,3*646.d0/

c Earned Income Tax Credit Investment Income Limit Form 3514 instructions                                             
c https://ca.db101.org/ca/programs/work_benefits/eitc/program2.htm
      data dylim /3400.d0,3471.d0,3561.d0,3699.d0,3828.d0,3882.d0,              
     1 4053.d0,4389.d0,4525d0,4674d0,4814d0/                                                                 
      data crmax/  
     &  214d0, 217d0, 223d0, 232d0, 240d0, 243d0, 255d0, 275d0, 285d0,
     4  300d0,302d0,
     1 1428d0,1452d0,1495d0,1554d0,1605d0,1626d0,1698d0,1843d0,1900d0,                                                      
     4 1505d0,2016d0,
     2 2358d0,2406d0,2467d0,2539d0,2651d0,2691d0,2809d0,3037d0,3137d0,                                                      
     4 2485d0,3339d0,
     3 2653d0,2706d0,2775d0,2885d0,2982d0,3027d0,3160d0,3417d0,3529d0,
     4 2796d0,3756d0/

c from form FTB Form 3514 instructions, twice income at max eic value
c 2021 values of amax from mrh
      data amax/ 
     &  6580.d0, 6718.d0, 6858.d0, 7150.d0, 7510.d0,
     &  7510.d0, 7510.d0, 8500.d0, 8800.d0, 9275.d0,
     &  9553.d0,
     1  9880.d0,10088.d0,10298.d0,11750.d0,11128.d0,
     1 11250.d0,11128.d0,13750.d0,13100.d0,13807.d0,
     1 14221.d0,
     2 13870.d0,14162.d0,14458.d0,15250.d0,15622.d0,
     2 15850.d0,15622.d0,17950.d0,18500.d0,19500.d0,
     2 20085.d0,
     3 13870.d0,14162.d0,14458.d0,16150.d0,15622.d0,
     3 15850.d0,15622.d0,17950.d0,18500.d0,19500.d0,
     3 20085.d0/

c 2020 amax,em,ym actual amounts are not found yet (02.23.2021 inna)            
      data amax17/                                                              
     7  15008.d0,22322.d0,22309.d0,22302.d0,                                    
     8  16750.d0,24950.d0,24950.d0,24950.d0,                                    
     9  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     &  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     1  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     2  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     3  30000.d0,30000.d0,30000.d0,30000.d0,
     4  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     5  30000.d0,30000.d0,30000.d0,30000.d0/                                    
                                                                                
      data aif12 / 1.0d0,1.017d0,1.0394d0,1.0529d0,1.075d0,1.103d0,             
     &   1.14610d0, 1.1814d0, 1.198d0, 1.25d0,1.35525d0,1.396544d0,
     4   1.44262d0, 1.486d0/                                   
c Form 540 Instructions for Renters Credit divide by 25000.
      data aifrent/   1.0d0     ,  1.026d0  ,  1.063960d0,  1.12036d0,          
     &1.137160d0,     1.162160d0,  1.19820d0,  1.231760d0,  1.29088d0,          
     &1.330880d0,     1.357440d0,  1.37648d0,  1.388880d0,2*1.42636d0,          
     &1.478200d0,     1.510720d0,  1.53036d0,  1.562480d0,  1.60312d0,          
     8 1.665640d0,     1.717280d0,  1.74132d0,  1.817920d0, 1.96800d0,     
     3 2.029800d0,     2.096400d0,  2.09640d0/                                 
c https://www.dir.ca.gov/oprl/cpi/entireccpi.pdf all urban
c need to multiply tax brackets by infl. adj. factor                            
      data tab77s/2000.0d0,  1.0d0,  3500.0d0,  2.0d0,5000.0d0,3.0d0,           
     & 6500.0d0,  4.0d0, 8000.0d0,  5.0d0,  9500.0d0,  6.0d0,                   
     &11000.0d0,  7.0d0,12500.0d0,  8.0d0, 14000.0d0,  9.0d0,                   
     &15500.0d0, 10.0d0,  1.e20, 11.0d0/                                        
      data tab77h/4000.0d0,  1.0d0,  6000.0d0,  2.0d0,7500.0d0,3.0d0,           
     & 9000.0d0,  4.0d0,10500.0d0,  5.0d0, 12000.0d0,6.0d0, 13500.0d0,          
     &7.0d0, 15000.0d0,  8.0d0, 16500.0d0,  9.0d0, 18000.0d0, 10.0d0,           
     &1.e20, 11.0d0/                                                            
      data tab82s/1580.0d0, 0.0d0, 4680.0d0, 1.0d0, 7080.0d0, 2.0d0,            
     & 9380.0d0, 3.0d0, 11680.0d0, 4.0d0, 14080.0d0,5.0d0,16480.0d0,            
     & 6.0d0, 18680.0d0, 7.0d0, 21180.0d0, 8.0d0,23380.0d0, 9.0d0,              
     &25780.0d0, 10.0d0, 1.e20, 11.0d0/                                         
      data tab82h/3070.0d0, 0.0d0, 9270.0d0,1.0d0,12270.0d0,2.0d0,              
     & 14670.0d0, 3.0d0, 16970.0d0,4.0d0,19270.0d0,5.0d0,21570.0d0,             
     &6.0d0, 23970.0d0, 7.0d0, 26170.0d0, 8.0d0,28570.0d0, 9.0d0,               
     &30870.0d0, 10.0d0, 1.e20, 11.0d0/                                         
      data tab87s/3650.0d0,1.0d0,8650.0d0,2.0d0,13650.0d0,4.0d0,                
     & 18950.0d0,6.0d0,24050.0d0,8.0d0,1.e20, 9.30d0/                           
      data tab87h/7300.0d0,1.0d0,17300.0d0,2.0d0,22300.0d0,4.0d0,               
     & 27600.0d0,6.0d0,32599.0d0,8.0d0,1.e20,9.30d0/                            
      data tab91s/4394.0d0,1.0d0,10414.0d0,2.0d0,16435.0d0,4.0d0,               
     & 22816.0d0,6.0d0,28835.0d0, 8.0d0, 100000.0d0, 9.30d0,                    
     &200000.0d0, 10.0d0, 1.e20, 11.0d0/                                        
      data tab91h/8789.0d0, 1.0d0, 20829.0d0, 2.0d0, 26848.0d0, 4.0d0,          
     & 33229.0d0, 6.0d0,39249.0d0, 8.0d0, 136115.0d0, 9.30d0,                   
     &272230.0d0,10.0d0, 1.e20, 11.0d0/                                         
      data tab96s/4908.0d0, 1.0d0, 11632.0d0, 2.0d0, 18357.0d0, 4.0d0,          
     & 25484.0d0, 6.0d0, 32207.0d0, 8.0d0,  1.e20, 9.30d0/                      
      data tab96h/9817.0d0, 1.0d0, 23264.0d0, 2.0d0, 29988.0d0, 4.0d0,          
     & 37114.0d0, 6.0d0, 43839.0d0, 8.0d0, 1.e20,  9.30d0/                      
      data lowtab/10900.0d0,1.0d0,12600.0d0,.80d0,14300.0d0,.60d0,              
     & 16000.0d0,.40d0,17700.0d0,.20d0,  1.e20,  0.0d0/                         
      data ltab2/0.0d0, 1.0d0,0.0d0, .80d0,0.0d0, .60d0,0.0d0,  .40d0,          
     &                0.0d0, .20d0,  1.e20,  0.0d0/                             
      data tab1s/0.0d0, 1.0d0,0.0d0, 2.0d0,0.0d0, 3.0d0,0.0d0, 4.0d0,           
     & 0.0d0, 5.0d0, 0.0d0, 6.0d0, 0.0d0,7.0d0, 0.0d0, 8.0d0, 0.0d0,            
     & 9.0d0, 0.0d0,10.0d0, 1.e20,11.0d0/                                       
      data tab1h/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 3.0d0, 0.0d0, 4.0d0,        
     & 0.0d0, 5.0d0, 0.0d0, 6.0d0, 0.0d0, 7.0d0,                                
     & 0.0d0, 8.0d0, 0.0d0, 9.0d0, 0.0d0,10., 1.e20,11.0d0/                     
      data tab3s/0.0d0, 0.0d0, 0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 3.0d0,        
     & 0.0d0, 4.0d0, 0.0d0, 5.0d0, 0.0d0,6.0d0,0.0d0,7.0d0,0.0d0, 8.0d0,        
     & 0.0d0,9.0d0, 0.0d0, 10.0d0, 1.e20, 11.0d0/                               
      data tab3h/0.0d0, 0.0d0, 0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 3.0d0,        
     & 0.0d0, 4.0d0, 0.0d0, 5.0d0, 0.0d0,6.0d0, 0.0d0, 7.0d0, 0.0d0,            
     & 8.0d0, 0.0d0, 9.0d0, 0.0d0, 10.0d0, 1.e20, 11.0d0/                       
      data tab2s/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0, 0.0d0,               
     & 6.0d0, 0.0d0, 8.0d0, 1.e20, 9.30d0/                                      
      data tab2h/0.0d0, 1.0d0, 0.0d0,2.0d0, 0.0d0, 4.0d0, 0.0d0, 6.0d0,         
     & 0.0d0, 8.0d0, 1.e20, 9.30d0/                                             
      data tab4s/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0, 0.0d0, 6.0d0,        
     & 0.0d0, 8.0d0, 0.0d0, 9.30d0, 0.0d0,10.0d0,1.e20,11.0d0/                  
      data tab4h/                                                               
     & 0.d0,1.d0,0.d0,2.d0,0.d0,4.d0,0.d0,6.d0,0.d0,8.d0,0.d0,9.3d0,            
     & 0.d0,10.d0,1.e20,11.d0/                                                  
      data tab5s/                                                               
     & 0.d0,1.d0,0.d0,2.d0,0.d0,4.d0,0.d0,6.d0,0.d0,8.d0,1.e20,9.3d0/           
      data tab5h/                                                               
     & 0.d0,1.d0,0.d0,2.d0,0.d0,4.d0,0.d0,6.d0,0.d0,8.d0,1.e20,9.3d0/           
      data tab9s/                                                               
     & 0.d0,1.25d0,0.d0,2.25d0,0.d0,4.25d0,0.d0,6.25d0,0.d0,8.25d0,             
     & 1.e20,9.55d0/                                                            
      data tab9h/                                                               
     & 0.d0,1.25d0,0.d0,2.25d0,0.d0,4.25d0,0.d0,6.25d0,0.d0,8.25d0,             
     & 1.e20,9.55d0/                                                            
      data tab11s/                                                              
     & 0.d0,1.d0,0.d0,2.d0,0.d0,4.d0,0.d0,6.d0,0.d0,8.d0,1.e20,9.3d0/           
      data tab11h/                                                              
     & 0.d0,1.d0,0.d0,2.d0,0.d0,4.d0,0.d0,6.d0,0.d0,8.d0,1.e20,9.3d0/           
c 2012 CA tax rate schedule -- 9 bracket rates                                  
      data tab12/                                                               
     &     0.d0, 1.d0 , 0.d0, 2.d0 , 0.d0, 4.d0,                                
     &     0.d0, 6.d0 , 0.d0, 8.d0 , 0.d0, 9.3d0,                               
     &     0.d0,10.3d0, 0.d0,11.3d0, 1.e20,12.3d0/                              
      data ts12/  7455.0d0, 17676.0d0, 27897.0d0, 38726.0d0, 48942.0d0,         
     &          250000.0d0,300000.0d0,500000.0d0/                               
      data th12/ 14920.0d0, 35351.0d0, 45571.0d0,  56400.0d0, 66618.0d0,        
     &          340000.0d0,408000.0d0,680000.0d0/                               
c                                                                               
      data rtabm/2*37.d0,11*137.d0,3*120.d0/                                    
      data rtabs/2*37.d0,14* 60.d0/                                             
      data xmpdep/253.d0,227.d0,235.d0,247.d0,251.d0,257.d0,                    
     &     265.d0,272.d0,285.d0,294.d0,309.d0,98.0d0,99.d0,315.d0,              
     &     321.d0,326.d0,333.d0,337.d0,344.d0,353.d0,367.d0,378.d0,             
     &     383.d0,400.d0,433.d0,446d0,461d0,475d0/                           
c Current expemption from form 540/$50.                            
      data xmpaif/10*0.0d0, 1.020d0, 1.040d0, 1.10d0, 1.160d0, 1.20d0,          
     & 1.240d0, 1.280d0, 1.30d0, 1.320d0,1.340d0,1.360d0,1.40d0,1.440d0,        
     & 1.50d0,1.580d0,1.60d0,1.640d0,1.70d0,1.740d0,1.820d0,1.880d0,            
     & 1.98d0,1.960d0,1.980d0,2.040d0,2.08d0,2.12d0,2.160d0,2.180d0,            
     6 2.22d0,2.28d0,2.36d0,2.44d0,2.48d0,2.58d0,2.8,2.88,2.98,
     5 3.06d0/                               
c     in order to get correct revenue estimates, must take account of           
c     the fact that the inflation factors vary slightly                         
c From tax brackets
      data aif/  1.0d0,   1.052d0, 1.10d0,  1.290d0, 1.40d0,  1.53d0,           
     & 1.510d0,  1.580d0, 1.650d0, 1.710d0, 1.880d0, 1.996d0, 2.07d0,           
     & 2.1690d0, 2.262d0, 2.343d0, 2.402d0, 2.431d0,                            
     & 2.4870d0, 2.527d0, 2.583d0, 2.642d0, 2.711d0,                            
     & 2.8110d0, 2.960d0, 3.004d0, 3.070d0, 3.165d0,                            
     & 3.2540d0, 3.410d0, 3.516d0, 3.692d0, 3.637d0,                            
     & 3.670d0,  3.769d0, 3.841d0, 3.906d0, 3.992d0,                            
     & 4.044d0,  4.129d0, 4.236d0, 4.401d0, 4.537d0,                            
     & 4.601d0,  4.803d0, 5.202d0, 5.363d0, 5.540d0,
     5 5.706d0/                                                       
      data aiftab/ 1.0d0, 1.0520d0, 1.10d0, 1.3190d0, 1.430d0, 1.0d0,           
     & .9870d0, 1.0320d0, 1.08570d0, 1.1250d0, 1.0d0,1.0480d0,                  
     &1.10140d0,1.1530d0, 1.0d0,1.0360d0,1.0620d0, 1.0750d0,                    
     &1.09945380d0,1.0d0, 1.02180d0,1.04540d0,1.0720d0,1.1120d0,                
     &1.1710d0,1.18867150d0,1.2150d0,1.2530d0,1.28740d0,1.3490d0,               
     &1.39120d0,1.460470d0,1.4390d0,1.45150d0,1.4910d0,1.520d0/                 
      data aiflow/8*0.0d0, 1.0d0, 1.0350d0, 1.0720d0, 1.120d0,                  
     & 6*1.180d0/                                                               
      data aif2/0.90d0,5*1.0d0, 1.14520d0,1.16780d0/                            
      data amtaxh/8000.0d0, 0.0d0, 10000.0d0,                                   
     & 0.50d0, 11500.0d0, 1.00d0, 13000.0d0, 1.50d0,                            
     & 14500.0d0, 2.0d0, 16000.0d0, 2.50d0, 17500.0d0, 3.0d0,                   
     & 19000.0d0, 3.50d0,20500.0d0, 4.0d0,  22000.0d0, 4.50d0,                  
     & 23500.0d0, 5.00d0,  1.e20, 5.50d0/                                       
      data amtaxs/4000.0d0, 0.0d0,  5500.0d0, 0.50d0,  7000.0d0, 1.0d0,         
     & 8500.0d0, 1.50d0,10000.0d0, 2.0d0, 11500.0d0, 2.50d0, 13000.0d0,         
     & 3.0d0, 14500.0d0, 3.50d0,16000.0d0, 4.0d0, 17500.0d0, 4.50d0,            
     &19000.0d0, 5.0d0,  1.e20, 5.50d0/                                         
      data aifren/1.0d0, 1.0360d0/                                              
c                                                                               
c     standard deduction, exemptions and tax barackets are indexed              
c                                                                               
      rt=0.                                                                     
      stded=0.
      reduce=0.
      amt=0.
      alminy=0.
      mst = int(d(2))                                                        
c Original status 5 uses Schedule Y in verified Form 540 years.
c Keep the federal status and filer count unchanged.
      qss=x(4).eq.5d0.and.(law.ge.1998.or.law.eq.1992.or.
     &                     law.eq.1994)
      if(qss) mst=5
      dep = d(8)                                                             
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      txp = d(7)                                                             
      ided = int(d(4))                                                       
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.                                
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      if(law.le.1978) then                                                      
        stded=1000.*txp                                                         
      else                                                                      
        stded=1000.*aif(law)*txp
        if(d(105).gt.0d0.and.law.ge.2015) then
          stded = cadepstd(d,c,law,1000d0*aif(law))
        else if(law.ge.1988.and.d(105).gt.0d0) then
          stded = min(stded, max(c(37),500.
     & +xif(law.ge.1991,50.0d0)+xif(law.ge.1992,50.0d0)                         
     & +xif(law.ge.1995,50.0d0)+xif(law.ge.1998,50.0d0)                         
     & +xif(law.ge.2001,50.0d0)+xif(law.ge.2004,50.0d0)                         
     & +xif(law.ge.2006,50.0d0)+xif(law.ge.2008,50.0d0)                         
     & +xif(law.ge.2009,50.0d0)+xif(law.ge.2013,50.0d0)))
        endif
      endif         
      if(law.le.1986) then                                                      
c AGI                                                                           
        totinc=d(11)+d(14)+d(12)+d(73)+d(74)+d(75)+           
     &  d(77)-d(78)+d(21)+d(20)+d(23)+d(24)+d(19)+         
     &  xif(law.le.1982,d(71))+d(79)-d(80)+d(17)                    
        kghmax=2500.                                                            
        einc=d(17)+d(75)+d(79)-d(80)+d(24)+d(21)+             
     &   d(11)                                                               
        kghlim=min(.1*einc,kghmax)                                              
        if(law.le.1978) then                                                    
          iralim=min(.1*einc,2500.0d0)                                          
        else if(law.le.1981) then                                               
          iralim=min(.15*einc,2500.0d0)                                         
        else                                                                    
          iramax=(1500.+xif(nfile.eq.2,250.0d0))/sep                            
          iralim=min(.15*einc,iramax)                                           
        endif                                                                   
        ira=min(d(29),iralim)                                                
        keogh=min(d(28),kghlim)                                              
        adj=d(25)+d(26)+d(27)+d(30)+d(62)+ira+keogh+             
     &   xif(law.ge.1979,d(22)+c(78))                                   

c  Deductions                                                                   
        xitded = 0.                                                             
        if(c(24).gt.0.and.c(30).gt.0) 
     &  xitded=c(24)-d(50)*c(24)/c(30)
        deduc=max(stded,xitded)                                                 
        char = d(58) + d(59) + d(60)                                 
        charni = 0.                                                           
        if(law.eq.1986) then                                                  
            charni = min(char,.2d0*c(2))                                         
        else if(law.eq.1985) then
            charni = min(.5*char,.2d0*c(2))
        else if(law.eq.1984) then                                             
            charni = .25*min(300.0d0/sep,char)                                  
        else if(law.eq.1982.or.law.eq.1983) then                              
            charni = .25*min(100.0d0/sep,char)                                  
        endif                                                                 
        stded=stded+charni
        deduc = max(stded,xitded)                                                
        deduc = deduc - xif(law.ge.1982,stded-charni)                                  
        cg=d(68)+.65*(d(70)+xif(law.ge.1983,d(71)))-d(67)-          
     &   d(69)                                                               
        if(cg.lt.0.) then                                                       
          taxy=totinc-adj-deduc-1510.*txp                                       
          cg=-1.*min(abs(cg),taxy,1000.0d0/sep)                                 
        endif                                                                   
        if(law.eq.1985.or.law.eq.1986) then                                     
          oldex = max(1000.*d(9)-.5*max(totinc-adj-25000.*d(9)/           
     &     sep,0.0d0),0.0d0)                                                    
          adj = adj+oldex                                                       
        endif                                                                   
        totinc = totinc + cg                                                    
        agi = max(totinc - adj,0.0d0)                                           
c Taxable Income                                                                
        taxinc = max(agi - deduc,0.0d0)
      else                                                                      
        reduce = 0.d0                                                           
        call caincome(law,d,c,divadj,fagi,agi,fscale,scale,
     &                exclude,services)
        phaded=caphase(law,mst)
        if(law.ge.2003) then
          call ca3526(d,c,law,divadj,fagi,phaded,xitded,reduce)
        else
          xitded=caitem(d,c)
          if(law.ge.1991.and.fagi.gt.phaded) then
            reduce = min(.8d0*xitded,.06d0*(fagi-phaded))
            xitded = xitded-reduce
          endif
        endif
        if(ided.eq.-2.and.law.eq.1999) xitded=0                                 
        deduc=max(stded,xitded)                                                 
        taxinc=max(0.0d0,agi-deduc)                                             
      endif
c      unused=max(0.d0,(deduc-max(agi,0.d0)))                                         
      ajnt=1.                                                                   
      if(mst.eq.2.or.mst.eq.5)ajnt=2.                                           
      hoh = 0                                                                   
c R&TC 17042 and IRC 2(b) allow older qualifying persons,
c including a dependent parent. Use TAXSIM's federal status.
      if(mst.eq.4) hoh = 1
      if(law.le.1981) then                                                      
        do 20 i=1,10                                                            
          tab1s(1,i)=nint(tab77s(1,i)*aiftab(law)/10)*10.*ajnt                  
          tab1h(1,i)=nint(tab77h(1,i)*aiftab(law)/10)*10.                       
20      continue                                                                
      else if(law.le.1986.and.law.ge.1982) then                                 
        do 25 i=1,11                                                            
          tab3s(1,i)=tab82s(1,i)*aiftab(law)*ajnt                               
          tab3h(1,i)=tab82h(1,i)*aiftab(law)                                    
25      continue                                                                
      else if(law.ge.1987.and.law.le.1990) then                                 
        do 30 i=1,5                                                             
          tab2s(1,i)=tab87s(1,i)*aiftab(law)*ajnt                               
          tab2h(1,i)=tab87h(1,i)*aiftab(law)                                    
30      continue                                                                
      else if(law.ge.1991.and.law.le.1995) then                                 
        do 35 i=1,7                                                             
          tab4s(1,i)=tab91s(1,i)*aiftab(law)*ajnt                               
          tab4h(1,i)=tab91h(1,i)*aiftab(law)                                    
35      continue                                                                
      else if(law.ge.1996.and.law.le.2008) then                                 
        do 40 i=1,5                                                             
          tab5s(1,i)=tab96s(1,i)*aiftab(law)*ajnt                               
          tab5h(1,i)=tab96h(1,i)*aiftab(law)                                    
40      continue                                                                
      else if(law.ge.2009.and.law.le.2010) then                                 
        do 45 i=1,5                                                             
          tab9s(1,i)=tab96s(1,i)*aiftab(law)*ajnt                               
          tab9h(1,i)=tab96h(1,i)*aiftab(law)                                    
45      continue                                                                
      else if(law.eq.2011) then                                                 
        do 50 i=1,5                                                             
          tab11s(1,i)=tab96s(1,i)*aiftab(law)*ajnt                              
          tab11h(1,i)=tab96h(1,i)*aiftab(law)                                   
50      continue                                                                
      else if(law.ge.2012) then                                                 
        do 55 i=1,8                                                             
           if(law.eq.2021.and.mrh.eq.1) then
c             use exact tax bracket values in 2021
              if(hoh.ne.1) then
                 tab12(1,i) = tsx12(i)*ajnt
              else
                 tab12(1,i) = thx12(i)
              endif
           else
c             use indexed tax bracket values in other years
              if(hoh.ne.1) then
                 tab12(1,i) = aif12(law)*ts12(i)*ajnt
              else
                 tab12(1,i) = aif12(law)*th12(i)
              endif
           endif
55      continue                                                                
      endif                                                                     
      if(qss) then
        tol=cabracktol(d,c,scale,stded,xitded,reduce)
        call cascheduley(law,taxinc,statax,rt,d,tol)
      else if(law.le.1981) then
        if(hoh.ne.1)                                                            
     &  call look(tab1s,taxinc,11,n,statax,1.0d0,0.0d0,rt,d)                 
        if(hoh.eq.1)                                                            
     &  call look(tab1h,taxinc,11,n,statax,1.0d0,0.0d0,rt,d)                 
      else if(law.ge.1982.and.law.le.1986) then                                 
        if(hoh.ne.1)                                                            
     &  call look(tab3s,taxinc,12,n,statax,1.0d0,0.0d0,rt,d)                 
        if(hoh.eq.1)                                                            
     &  call look(tab3h,taxinc,12,n,statax,1.0d0,0.0d0,rt,d)                 
      else if(law.ge.1987.and.law.le.1990) then                                 
        if(hoh.ne.1)                                                            
     &  call look(tab2s,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                  
        if(hoh.eq.1)                                                            
     &  call look(tab2h,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1991.and.law.le.1995) then                                 
        if(hoh.ne.1)then                                                        
          call look(tab4s,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
          call look(tab4h,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
        endif                                                                   
      else if(law.ge.1996.and.law.le.2008) then                                 
        if(hoh.ne.1)then                                                        
          call look(tab5s,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
          call look(tab5h,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
        endif                                                                   
      else if(law.ge.2009.and.law.le.2010) then                                 
        if(hoh.ne.1)then                                                        
          call look(tab9s,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
        else                                                                    
          call look(tab9h,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                
        endif                                                                   
      else if(law.eq.2011) then                                                 
        if(hoh.ne.1)then                                                        
          call look(tab11s,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)               
        else                                                                    
          call look(tab11h,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)               
        endif                                                                   
      else if(law.ge.2012) then                                                 
          call look(tab12,taxinc,9,n,statax,1.0d0,0.0d0,rt,d)                
      endif                                                                     
      taxbc = statax
      credit=0d0
c Tax Credits            
      nexmp=d(7)+d(9)+d(10)
      if(qss) nexmp=2+d(9)+d(10)
      ndep=d(8) 
      if(law.le.1986) then                                                      
         if(mst.eq.4.or.mst.eq.7.or.mst.eq.5)dep=max(0.0d0,dep-1.)               
         blnd=d(10)                                                           
         excrd=(nint(25.*aif(law))*txp)                                          
         excrd=excrd+(nint(8.*aif(law))*(dep+blnd))                            
         if(law.eq.1978)excrd=(100*txp)+(8d0*(dep+blnd))                         
      else if(in(law,1987,1997)) then                                 
         excrd=50.*xmpaif(law)*(nexmp+dep)
      elseif(law.ge.1998) then                                                                       
         excrd=nexmp*50d0*xmpaif(law)+ndep*xmpdep(law)
      endif
      if(law.ge.1991) then                                                      
c limiting the exemption credit by federal AGI                                  
         if(.not.qss) phaded=caexstart(law,mst)
         if(fagi.gt.phaded) then
            if(law.lt.1998) then                                                   
               excess=fagi-phaded
               if(qss) then
                  cnt=caexsteps(fagi,phaded,fscale)
                  cut=6d0*cnt
                  excrd=max(0d0,excrd-(nexmp+dep)*cut)
                  if(cnt-10d0.gt.catol(fscale)/2500d0) excrd=0d0
               else if(excess.gt.25000.*aif2(law)/sep) then
                  excrd = 0.
               else          
                  excrd=max(0d0,excrd-nexmp*6d0*excess/2500d0/sep)                       
               endif
            else                                                                   
               if(qss) then
                  cnt=caexsteps(fagi,phaded,fscale)
               else
                  cnt=ceil((fagi-phaded)/(2500.d0/sep))
               endif
               xe = cnt * 6.d0
               ntxp = 1
               if(mst.eq.2.or.mst.eq.5) ntxp = 2
               xf = ntxp + d(9) + d(10)
               xg = xe * xf
               xh = xf * 50.d0 * xmpaif(law)
               xi = max(0.d0, xh-xg)
               xj = dep
               xk = xe * xj
               xl = xj * xmpdep(law)
               xm = max(0.d0, xl-xk)
               excrd = xi + xm
            endif                                                                  
         endif                     
      endif
      if(d(105).gt.0.d0) excrd = 0.d0
c     hhn low income credit; starts out as an amnt, later a % of tax                
c the credits for taxpayers with income under $22,841, military income          
c and for the elderly and disabled have expired and may no longer be claimed    
c since 1992                                                                    
      lowcr=0.                                                                  
      if(law.le.1983) then                                                      
        if(d(159).le.(10000*txp).and.d(81).lt.1) then                     
          lowcr=40.*xif(law.ge.1979,aif(law))                                   
          lowcr=nint(max(0.0d0,lowcr-((agi-5000.)*.5)))                         
        endif                                                                   
      else if(law.ge.1985.and.law.le.1991) then                                 
        div=1.                                                                  
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)div=2.                              
        do 450 i=1,5                                                            
           ltab2(1,i)=(lowtab(1,i)*aiflow(law))/div                             
450      continue                                                               
        lowcr=statax*tablki(ltab2,6,agi,d)                                   
      endif                                                                     
c     child care credit                                                         
c the credit for child and dependent care expenses has expired                  
c and may no longer be claimed for 1993 - 1999                                  
c New in 2000 : Child and dependent care expenses credit                        
      chcr=0.  
      fagi=c(2)                                                            
c c(176) = total amount of the federal cccr before avail                   
      if(law.le.1984) then                                                      
        chmax=min(2000.*d(8),4000.0d0)                                       
        chwage=max(0.0d0,d(11)+d(17))                                     
        chcr=.03*min(chmax,chwage,d(64))                                     
      else if(law.eq.1985.or.law.eq.1986) then                                  
        chcr=.1*c(53)                                                      
        if(agi.ge.20000)chcr=.05*c(53)                                     
      else if(law.ge.1987.and.law.le.1990) then                                 
        chcr=.3*c(53)                                                      
      else if(law.ge.1991.and.law.le.1992) then                                 
        if(fagi.le.40000.)chcr=.3*c(53)                                    
        if(fagi.gt.40000..and.fagi.le.70000.)chcr=c(53)/4                  
        if(fagi.gt.70000..and.fagi.le.100000.)chcr=c(53)/5                 
        if(fagi.gt.100000.)chcr=.15*c(53)                                  
      else if(law.ge.2000.and.law.le.2002) then                                 
        if(fagi.le.40000.) chcr = .63*c(176)                               
        if(fagi.gt.40000.and.fagi.le.70000.) chcr = .53*c(176)             
        if(fagi.gt.70000.and.fagi.le.100000.) chcr = .42*c(176)            
      else if(law.ge.2003.and.law.le.2020) then                                                 
c R&TC 17024.5, 17052.6. January 2005 Code through 2009.
        fedcare=c(176)
        cuterr=0d0
c Select by eligible people even below the expense limit.
        if(law.eq.2009.and.min(2d0,c(248)).gt.nfedcare(d)) then
           fedcare=c(245)
           iyr=int(d(101))
           if(.not.ispuf.and.int(extnd(49)).ne.12.and.iyr.gt.1986.and.
     &        iyr.ne.2001.and.iyr.ne.2002) fagi=fagi-.001d0
           cuterr=childtol(d,c,law,.false.,0d0)
        endif
        if(fagi.le.40000d0+cuterr) then
           chcr=.50*fedcare
        elseif(fagi.le.70000d0+cuterr) then
           chcr=.43*fedcare
        elseif(fagi.le.100000d0+cuterr) then
           chcr=.34*fedcare
        endif
      else if(law.ge.2021) then 
         ncccr = min(2,numlt(13,d))
         chmax=min(3000.d0*ncccr,6000.d0)
         chexp = min(d(64),chmax)
         earnh = max(0.d0, d(85) + d(211) + d(212))
         earns = max(0.d0, d(86) + d(214) + d(215))
         if(mst.eq.2) then
            child = min(chexp,earnh,earns)
         else
            child = min(chexp,earnh)
         endif
         if(fagi.le.15.0d3) then
            ratio1 = 0.35d0
         else
            steps = ceiling((fagi-15.0d3)/2.0d3)
            ratio1 = max(0.20d0, 0.35d0-steps*0.01d0)
         endif
         if(fagi.le.40.0d3) then
            ratio2 = 0.50d0
         else if (fagi.le.70.0d3) then
            ratio2 = 0.43d0
         else if (fagi.le.100.0d3) then
            ratio2 = 0.34d0
         else
            ratio2 = 0.0d0
         endif
         chcr = child * ratio1 * ratio2
      endif                     

c     credit for elderly                                                        
      eld=0.                                                                    
      if(law.ge.1978.and.law.le.1983) then                                      
        eld=min(d(32),c(54))                                            
      else if(law.ge.1984.and.law.le.1991) then                                 
        eld=.5*min(d(32),c(54))                                         
      endif                                                                     
      polcr=0.                                                                  
      if(law.ge.1987)polcr=min(.25*d(65),25.*txp)                            
c     energy credit; not related to federal credit, but d38 was best            
c       estimate                                                                
      encred=d(38)
c Schedule P Part II compares tentative minimum tax to regular
c tax before credits. Keep TMT for the separate credit limits.
      tmt=0d0
      amt=0d0
      if(law.ge.1987) then
        if(xitded.gt.stded) then                                                
           agix = max(0.d0,agi)                                                 
c Schedule P lines 3 and 18. Add back taxes and reverse the
c R&TC 17077 limitation only if regular tax used itemized
c deductions (R&TC 17062, former IRC 56(b)(1)(F)).
           addprf = min(.025*agix,c(20))+d(51)+d(52)+d(54)-reduce
        else                
c change to conform to mrh                                                    
c           addprf = stded-unused                                                       
           addprf = stded                                                       
        endif            
        totprf = addprf + d(81) - d(116)                                  
c Schedule P line 15 keeps AGI less deductions even if negative.
c Signed nonprop is already in AGI.
c A deductible loss alone is no preference. TAXSIM has no
c separate IRC 469(m) transitional passive loss deduction.
        alminy=agi+(totprf-deduc)
        if(law.ge.1996) alminy=alminy-exclude
c Restore surviving spouse status lost in the HOH conversion.
        tmt=catmt(law,merge(5,mst,x(4).eq.5d0),alminy,
     &            cachildex(law,d,services))
        amt=max(0d0,tmt-taxbc)
      endif
c R&TC 17039(c), 17054. 1989 ch. 1352 removed the exception
c for exemptions. 1999 ch. 930 restored it. Limit after AGI
c phaseout (1998 Form 540 line 21, Worksheet III, P and T).
      if(in(law,1989,1998).and.tmt.gt.0d0)
     &   excrd=min(excrd,max(0d0,taxbc-tmt))
      gcred=excrd+lowcr
      if(d(105).gt.0.d0) lowcr = 0.d0
      noncr=excrd+lowcr+eld+polcr+encred
      noncr=min(noncr,statax)
c     none of these credits are refundable
      statax=statax-noncr
      iratax = d(42)/4
c Minimum tax on preference income (1979-86).
      if(law.ge.1979.and.law.le.1986) then
       prefs=max(0.0d0,d(81)+min(d(17),0.0d0)+d(80)+d(116))
       pref2=prefs/ajnt
       if(hoh.eq.1)call look(amtaxh,prefs,12,n,amt,1.0d0,0.0d0,art,
     & d)
       if(hoh.eq.0)call look(amtaxs,pref2,12,n,amt,1.0d0,0.0d0,art,
     & d)
       amt=amt*ajnt
       amt=max(0.0d0,amt-statax)
      endif
c 1992 Form 540 Step 6 line 26 and Schedule P Part III A1
c (2011+). Care follows exemptions and precedes rent. R&TC
c 17039 limits care even without payable AMT. Refundable 2000-10.
      if(in(law,1987,1992).or.law.ge.2011)
     &   chcr=min(chcr,max(0d0,statax-tmt))
c Avoid cancellation at half cents when TMT exceeds tax.
      if(amt.gt.0d0.and.law.ge.1987) then
         statax=tmt-noncr+iratax
      else
         statax=statax+iratax+amt
      endif
c rent cred independent of income or rent paid                                  
c Due to a tax law change, renter's credit was eliminated in 1993.              
c 1998 -- a credit is back                                                      
      rcred = 0.                                                                
      if(law.ge.1977.and.law.le.1978) then                                      
         rcred = rtabs(law)*renter(d,c)                                 
      else if(law.ge.1979.and.law.le.1990) then                                 
         if (mst.eq.1) then                                                     
             rcred = rtabs(law) * renter(d,c)                           
         else                                                                   
             rcred = rtabm(law) * renter(d,c)/sep                       
         endif                                                                  
      else if(law.ge.1991.and.law.le.1992) then                                 
       if(mst.eq.1.or.sep.eq.2) then                                            
         if(agi.le.20500.*aifren(law).and.agi.gt.20000.*aifren(law))            
     &          rcred = .5 * rtabs(law) * renter(d,c)                   
         if(agi.le.20000.*aifren(law))                                          
     &          rcred =      rtabs(law) * renter(d,c)                   
       else                                                                     
         if(agi.le.41000.*aifren(law).and.agi.gt.40000.*aifren(law))            
     &          rcred = .5 * rtabm(law) * renter(d,c)                   
         if(agi.le.40000.*aifren(law))                                          
     &          rcred =      rtabm(law) * renter(d,c)                   
       endif                                                                    
      elseif(in(law,1993,1997)) then 
            rcred=0
      else if(law.ge.1998) then                                                 
          jrent = 2                                                             
          if(int(d(2)).eq.1.or.sep.eq.2) jrent = 1                                
          if(agi-25000.d0*jrent*aifrent(law).le.catol(scale))
     &          rcred = jrent*60.*renter(d,c)                              
      endif       
      statax = max(0.0d0,statax-rcred)
c 2011+ the child and dependent care expense credit is nonrefundable.           
      if(law.le.2010) then                                                      
         statax = statax - chcr                                                 
      else if (law.ge.2011) then                                                
         statax = max(0.d0,statax - chcr)                                       
      endif
c Form 540 lines 31-33 and 47-48. Limit reported nonrefundable
c credits to tax before credits. Care was refundable in 2000-10.
c Through 1992 rent was refundable (former R&TC 17053.5,
c 1992 Form 540 line 40). Keep it outside the reporting cap.
      if(law.le.1992) then
         credit=min(taxbc,noncr+chcr)+rcred
      else if(in(law,2000,2010)) then
         credit=min(taxbc,noncr+rcred)+chcr
      else
         credit=min(taxbc,noncr+rcred+chcr)
      endif
c 2015+ refundable California Earned Income Tax Credit(EITC)
      eicok=.false.
      earncr = 0.d0
      young = 0.d0
      base=0d0
      base2=0d0
      if(law.ge.2015) then
c California does not allow the credit for self-employment income 2015-2016
          if(law.le.2016) then
            earned = d(11)
          else
c FTB 3514 line 19 excludes taxable alimony d(21) included in c(37).
            earned = d(11)+d(17)+d(211)+d(214)+d(212)+d(215)
     &               -.5d0*c(175)
          endif
          earned=max(0d0,earned)
          ieic=min(3,int(d(225)))
          disqy =  max(0.0d0,c(6))+c(4)+d(14)+
     &    max(0.0d0,d(73))+max(0.0d0,d(74))+max(0.0d0,d(75))+
     &    max(0.0d0,d(76))+max(0.0d0,d(77))+max(0.0d0,d(78))+
     &    max(0.0d0,d(79))+max(0.0d0,d(19))
          am = amax(law,ieic)
          cr = crmax(law,ieic)
          posagi = max(0.0d0,c(2))
          earned=max(0d0,earned)
          if(earned.lt..5*am) base = earned
          if(earned.ge..5*am) base = max(0.0d0,am - earned)
          if(earned.gt.0.d0)  earncr = base*cr/(.5*am)
          if(posagi.ge..5*am) then
             base = max(0.0d0,am - posagi)
             earncr = min(earncr,base*cr/(.5*am))
          endif
c 2017+ expanded EIC; amax17 - expanded (new);
          if(law.ge.2017) then
            ym1 = ym(ieic,law)
            em1 = em(ieic,law)
            tgbeta=-9
            if(earned.gt.ym1.or.posagi.gt.ym1) then
              tgbeta = em1/(amax17(ieic,law)-ym1)
c em1 - amount of EIC based on ym1 earned income
              base2 = max(0.0d0,amax17(ieic,law) - max(posagi,earned))
              if(earned.gt.0.d0) earncr = base2 * tgbeta
            endif
          endif
          overlim=disqy.ge.dylim(law)
c 2020 FTB 3514 step 2 allows exactly $3,882. Ignore the .001
c added to dividends when testing the limit for both credits.
          if(law.eq.2020)
     &       overlim=dnint(100d0*disqy)/100d0.gt.dylim(law)
c Return the tests other than earnings and AGI for GSS I.
c The 2020 table still pays $1 where the formula reaches zero.
          eicok=.not.overlim.and.sep.ne.2.and.caeicfiler(d,law)
          if(.not.eicok) earncr=0d0
      endif
      if(law.ge.2022) then 
         call caeic2(d,agi,law,eicagi)
         call caeic2(d,earned,law,eicearn)
         earncr=min(eicagi,eicearn)
         if(disqy.ge.dylim(law)) earncr = 0.
      endif
c Young Child Tax Credit 2019+; d210=number of children under 6 y.o.            
      if(law.ge.2019.and.earncr.gt.0d0) then
         if(ieic.gt.0.and.d(210).gt.0d0) then
            excess=max(0d0,earned-yctca(2,law)) 
            young = max(0.d0,yctca(1,law)-yctca(3,law)*excess/100)
            if(overlim) young=0d0
         endif                                                                
      endif                               
      ctc=young
c Mental Health Services Tax 
      amhs=0d0
      if(law.ge.2005) amhs=max(0d0,taxinc-1d6)*.01
      statax = statax - earncr - young+amhs 
      credit = credit + earncr + young
      return                                                                    
      end                                                                       

      logical function caeicfiler(d,law)
c FTB 3514 Steps 3 and 4. A child under 19 must be younger
c than either joint filer. Without a qualifying child the
c filer age range is 25-64 through 2017 and 18+ thereafter.
      implicit double precision(a-h,o-z)
      dimension d(255)
c Step 3 excludes a filer who is another person's qualifying
c child. Step 4 excludes all dependent filers. The separate
c return exception requires evidence of living apart.
      caeicfiler=.false.
      if(d(3).eq.2d0) return
      if(d(225).gt.0d0) then
         caeicfiler=d(105).eq.0d0.or.d(205).ge.19d0
      elseif(d(105).gt.0d0) then
         return
      elseif(law.le.2017) then
         call eicage(law,d,eicf)
         caeicfiler=eicf.gt.0d0
      else
         age=d(205)
         if(d(2).eq.2d0) age=max(age,d(206))
         caeicfiler=age.eq.0d0.or.age.ge.18d0
      endif
      end

      subroutine caeic(d,c,law,earncr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),dylim(2015:2022)
c Earned Income Tax Credit Investment Income Limit Form 3514 instructions              $
      data dylim /3400.d0,3471.d0,3561.d0,3699.d0,3828.d0,3882.d0,
     1 4053.d0,4389.d0/

      logical caeicfiler
      earncr=0.d0
      if(law.le.2016) then
         earned = d(11)
      else
         earned = d(11)+d(17)+d(211)+d(214)+d(212)+d(215)
     &            -.5d0*c(175)
      endif
      earned=max(0d0,earned)
      if(.not.caeicfiler(d,law)) return
      disqy =  max(0.0d0,c(6))+c(4)+d(14)+
     &    max(0.0d0,d(73))+max(0.0d0,d(74))+max(0.0d0,d(75))+
     &    max(0.0d0,d(76))+max(0.0d0,d(77))+max(0.0d0,d(78))+
     &    max(0.0d0,d(79))+max(0.0d0,d(19))
      if(disqy.gt.dylim(law)) return
      posagi=max(0.d0,c(2))
      if(c(6).lt.0.d0) posagi=posagi-c(6)
      if(d(17).lt.0.d0) posagi=posagi-d(17)
      call caeic2(d,earned,law,earncr2)
      earncr=earncr2
      if(posagi.lt.earned) return
      call caeic2(d,posagi,law,earncr1)
      earncr=min(earncr1,earncr2)
      return
      end

      subroutine caeic2(d,y,law,earncr)
      parameter (last=2025)
      implicit double precision(a-h,o-z)
      double precision max_income,max_credit
      common/mrhc/mrh
      dimension d(255),c(255)
      dimension amax(0:2,2015:last)
      dimension apc(0:1,2015:last) 
      dimension crmax(0:3,2015:last)
      dimension rtbase(0:3)

      data rtbase/.065d0,.289d0,.34d0,.3825d0/
      
c https://www.dir.ca.gov/oprl/cpi/entireccpi.pdf all urban
c value for 2023 is 332.035. 

c Thanks to Neel Lal <nlal@uchicago.edu> for these values. See also
c amax= last value in eic table
c crmax=income at peak eic value
c apc= ? (just inflated Lal's numbers for 2024 to get 2025)
      data amax/
     5  6580.d0, 9880.d0,13870.d0,
     6  6717.d0,10087.d0,14161.d0,
     7 15010.d0,22300.d0,22300.d0,
     8 16750.d0,24950.d0,24950.d0,
     9 3*30000d0,3*30000d0,3*30000d0,
     2 3*30000d0,3*30950d0,3*31950d0,
     5 3*32900d0/

       data crmax/
     5  214.d0  ,1428.d0,2358.d0,2653.d0,
     6  217.d0,1452.d0,2406.d0,2706.d0,
     7  223.d0,1495.d0,2467.d0,2775.d0,
     8  232.d0,1554.d0,2559.d0,2879.d0,
     9  240.d0,1605.d0,2651.d0,2982.d0,
     &  243.d0,1626.d0,2691.d0,3027.d0,
     1  255.d0,1698.d0,2809.d0,3160.d0,
     2  275.d0,1843.d0,3037.d0,3417.d0,
     3  285.d0,1900.d0,3137.d0,3529.d0,
     4  294.d0,1958.d0,3239.d0,3634.d0,
     5  302.d0,2016.d0,3339.d0,3756.d0/

       data apc/     4*0.d0,
     7 100.d0,250.d0,100.d0,250.d0,
     9 200.d0,505.d0,200.d0,512.d0,
     1 212.d0,534.d0,229.d0,579.d0,
     3 232.d0,597.d0,245.d0,629.d0,
     5 252.d0,615.d0/

c crmax largest value in column
c amax  last row of column with positive amount
c y                - either earned income or positive agi
c max_income       - twice income at max credit
c cred_pc          - phasein and primary phaseout ratios
c max_credit       - maximum credit
c alt_phase_credit - value of credit at inflection point
c wage_global_max  - earnings at max_credit
c wage_alt_pc      - income at inflection point
c alt_po_pc        - 2nd phaseout ratio

      ieic=min(3,int(d(225)))
  
      max_income = amax(min(ieic,2),law)
      cred_pc    = rtbase(min(ieic,3))
      max_credit = crmax(min(ieic,3),law) 
      alt_phase_credit  = apc(min(ieic,1),law)
      wage_global_max=max_credit/cred_pc
      wage_alt_po=
     & wage_global_max+(alt_phase_credit-max_credit)/(-cred_pc)
      alt_po_pc=-alt_phase_credit/(max_income-wage_alt_po)
      if(y.lt.wage_global_max) then 
         earncr=max(0d0,y)*cred_pc
      else if(y.ge.wage_global_max.and.y.lt.wage_alt_po) then
         earncr=max_credit-cred_pc*(y-wage_global_max)
      else if(y.ge.wage_alt_po.and.y.lt.max_income) then
         earncr=alt_phase_credit+(alt_po_pc)*(y-wage_alt_po)
      else if(y.ge.max_income) then
         earncr=0.d0
      else
      endif
      return
      end

       
c Form 540, line 18, California Standard Deduction Worksheet
c for Dependents. The cap is the single amount even when the
c filer cannot claim a personal exemption (lines 6 and 7).
      double precision function cadepstd(d,c,law,single)
      implicit double precision (a-h,o-z)
      parameter(last=2025)
      dimension d(255),c(255),flooramt(2015:2025),extra(2015:2025)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data flooramt/4*1050d0,3*1100d0,1150d0,1250d0,1300d0,1350d0/
      data extra/7*350d0,2*400d0,2*450d0/
      lawst=int(d(101))+int(extnd(79))
      lawf=lawst
      if(int(extnd(21)).gt.1) lawf=int(extnd(21))
      flate=1d0
      if(lawst.gt.last) flate=xndxa(lawf)/xndxa(last)
c Federal dependent worksheet: wages plus net business earnings
c less deductible SE tax. Exclude nonprop before the zero floor
c in c(37) so it cannot offset wages or count as earnings.
c Deflate d(211:215), which statax does not scale in projected years.
      earned = d(11)+d(17)+(d(211)+d(214)+d(212)+d(215))/flate
     &         -.5d0*c(175)
      cadepstd = min(single,max(flooramt(law),earned+extra(law)))
      return
      end

      subroutine catax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical eicok
      if(law.le.2020) then
         call catax77(d,c,statax,law,eicok,.001d0)
      else
         call catax21(d,c,statax,law)
      endif
      return
      end

c Schedule CA (540), Part II. From 2003 the federal default
c excludes qualified dividends. FTB 3526 still counts them.
      subroutine ca3526(d,c,law,divadj,fagi,phaded,xitded,reduce)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c FTB 3526 lines 4a-8, no capital gain election or carryover.
c Item 63 and item 57 cannot both be stepped from CSV.
      lawst=int(d(101))+int(extnd(79))
      lawf=lawst
      if(int(extnd(21)).gt.1) lawf=int(extnd(21))
      flate=1d0
      if(law.eq.2025.and.lawst.gt.2025)
     &   flate=xndxa(lawf)/xndxa(2025)
      iyr=int(d(101))
      divoff=divadj/flate
      if(iyr.le.1986.or.iyr.eq.2001.or.iyr.eq.2002) divoff=0d0
      drop=min(divoff,max(0d0,c(4)))
      portfolio=c(237)+(c(4)-drop)+c(238)
      caint=min(max(0d0,d(57)),max(0d0,portfolio))
      i49=int(extnd(49))
      if(i49.eq.57) caint=0d0
c FTB 3526 lines 9-10 replace federal investment interest.
      total=max(0d0,caitem(d,c)-c(236)+caint)
c Itemized Deductions Worksheet line 2 uses California amounts
c through 2016, then refers to the federal Schedule A amount.
      exempt=caint
      if(law.ge.2017) exempt=c(236)
      reduce=min(.8d0*max(0d0,total-exempt),
     &           .06d0*max(0d0,fagi-phaded))
      xitded=max(0d0,total-reduce)
      end

c Schedule CA itemized deductions and QSS exemption credits.
c Single/MFS, HOH, joint/QSS.
c See doc/ca-schedule-p.md for the annual sources.
      double precision function caphase(law,mst)
      implicit double precision(a-h,o-z)
      integer limits(3,1998:2025)
      data limits /
     & 116777,175166,233556, 119813,179720,239628, ! 1998-99
     & 124246,186370,248494, 130831,196248,261664, ! 2000-01
     & 132793,199192,265589, 135714,203574,271432, ! 2002-03
     & 139921,209885,279846, 143839,215762,287682, ! 2004-05
     & 150743,226119,301491, 155416,233129,310837, ! 2006-07
     & 163187,244785,326379, 160739,241113,321483, ! 2008-09
     & 162186,243283,324376, 166565,249852,333134, ! 2010-11
     & 169730,254599,339464, 172615,258927,345235, ! 2012-13
     & 176413,264623,352830, 178706,268063,357417, ! 2014-15
     & 182459,273692,364923, 187203,280808,374411, ! 2016-17
     & 194504,291760,389013, 200534,300805,401072, ! 2018-19
     & 203341,305016,406687, 212288,318437,424581, ! 2020-21
     & 229908,344867,459821, 237035,355558,474075, ! 2022-23
     & 244857,367291,489719, 252203,378310,504411/ ! 2024-25
      if(law.ge.1998) then
         i=int(filing(mst,1.,3.,2.,1.))
         caphase=limits(i,law)
      else if(law.eq.1994) then
         caphase=filing(mst,107464.,214929.,161196.,107464.)
      else
c 1991 ch. 117 ss. 13,17 and 1992 Schedule CA line 29.
c Retain the prior index in unverified years.
         caphase=filing(mst,100000.,200000.,150000.,100000.)
         if(law.eq.1992)
     &      caphase=filing(mst,103600.,207200.,155400.,103600.)
         if(law.eq.1993) caphase=caphase*1.06190d0
         if(law.eq.1995) caphase=caphase*1.09936d0
         if(law.eq.1996) caphase=caphase*1.11695d0
         if(law.eq.1997) caphase=caphase*1.14152d0
      endif
      end

c Form 540 line 32 for other filers is outside the Schedule CA
c change. Retain its indexed start, including the original
c 2010 and 2025 factors, and option 88 treatment of $6 steps.
      double precision function caexstart(law,mst)
      implicit double precision(a-h,o-z)
      caexstart=caphase(law,1)
      if(law.eq.2010) caexstart=1.62185d0*100000d0
      if(law.eq.2025) caexstart=2.52202d0*100000d0
      caexstart=caexstart*filing(mst,1.,2.,1.5,1.)
      end

c Federal AGI drives the credit and itemized limits. California
c AGI excludes taxable Social Security, unemployment and refunds.
c Keep the scale of the amounts reaching each comparison separate.
      subroutine caincome(law,d,c,divadj,fagi,agi,fscale,scale,
     &                    exclude,services)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),q(255)
      common /xcom/ x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c nlaw restores the field omitted by option 49.
      q=d
      i=int(extnd(49))
      if(i.gt.0.and.i.le.255) q(i)=0d0
c Deflate d(211:216) when statax deflated the rest of d and c
c in projected years. priorrebate calls catax77 with law=2020
c without deflating.
      lawst=int(d(101))+int(extnd(79))
      lawf=lawst
      if(int(extnd(21)).gt.1) lawf=int(extnd(21))
      flate=1d0
      if(law.eq.2025.and.lawst.gt.2025)
     &   flate=xndxa(lawf)/xndxa(2025)
      if(flate.ne.1d0) q(211:216)=q(211:216)/flate
      call cabusiness(d,q,c,flate,biznet,exclude,services,bscale)
      if(i.ne.11) services=services+max(0d0,d(85))+max(0d0,d(86))
c The qualifying return in priorrebate already removed the offset,
c as do law79 (<=1986) and law87 (2001-02).
      iyr=int(d(101))
      divoff=divadj/flate
      if(iyr.le.1986.or.iyr.eq.2001.or.iyr.eq.2002) divoff=0d0
      div=c(4)
      if(div.ne.0d0) div=div-divoff
      fagi=c(2)
      if(c(4).ne.0d0) fagi=fagi-divoff
c Federal 2020 nonitemizer cash deduction is outside c(17).
      gift=0d0
      if(d(101).eq.2020.and.c(26).eq.0d0) then
         cap=300d0
         if(q(2).eq.3.or.q(2).eq.6) cap=150d0
         gift=min(cap,max(0d0,q(58)))
      endif
c Signed income and each spouse's marginal wage increment.
      gross=abs(div)+abs(c(17))+gift+abs(q(19))+abs(q(20))
     &     +abs(q(23))+abs(q(24))+abs(q(72))+abs(q(224))
      if(i.ne.11) gross=gross+abs(x(11))+abs(x(12))
     &     +abs(d(85)-x(11))+abs(d(86)-x(12))
      if(i.ne.14) gross=gross+abs(x(14))+abs(d(14)-x(14))
      if(i.ne.21) gross=gross+abs(x(18))+abs(d(21)-x(18))
      if(c(5).lt.c(6)) then
         gross=gross+abs(c(6))
      else
         if(i.ne.68) gross=gross+abs(x(15))+abs(d(68)-x(15))
         if(i.ne.70) gross=gross+abs(x(16))+abs(d(70)-x(16))
         if(d(101).ge.1997) gross=gross+abs(q(18))
      endif
c Group the federal allowed loss before combining it with wages.
c Schedule E in federal AGI includes option 89's duplicate.
      bus=q(17)+q(211)+q(214)+q(212)+q(215)+c(8)+c(226)
      gbscale=bscale
      if(c(226).gt.0d0) bscale=abs(bus)
      fscale=gross+bscale+abs(q(22))+abs(c(78))+abs(c(79))
c No federal slot stores AGI before UI and Social Security. Use
c the allowed components when subtracting large excluded amounts
c or a capped loss would lose precision in the rest of income.
      agi=fagi
      if(d(101).lt.1987) then
c Option 79 can pair newer state law with law79. Its c(8)
c omits S corporations and 1981 c(4) includes interest.
         agi=fagi-(q(22)+c(78)+c(79))
         biznet=biznet+q(213)
      else if(law.eq.2025.and.lawst.gt.2025) then
c statax deflates the federal totals, but leaves business
c fields above slot 199 in current dollars.
         agi=fagi-(q(22)+c(78)+c(79))
      else if(c(78).ne.0d0.or.c(79).ne.0d0.or.q(22).ne.0d0.or.
     &        c(226).gt.0d0.or.law.eq.2019.or.law.eq.2020) then
         other=q(11)+div+q(14)+q(20)+q(23)+q(72)+c(6)
     &        +q(21)+q(24)+q(19)+q(224)-c(17)-gift
         if(c(226).gt.0d0)
     &      fagi=other+bus+q(22)+c(78)+c(79)
         agi=other+bus
      endif
c R&TC 17560.5. Schedule CA 8f, Form 461 (2019) and FTB 3461
c (2020), lines 10-16. Exclude employee pay and UI. Apply the
c state limit once even when option 79 shifts the federal base.
      if(law.eq.2019.or.law.eq.2020) then
         allowance=merge(255000d0,259000d0,law.eq.2019)
         if(q(2).eq.2) allowance=2d0*allowance
         addback=max(0d0,-biznet-allowance)
         if(d(101).lt.1987) then
            agi=agi+addback
         else
            bus=bus-c(226)+addback
            agi=other+bus
         endif
         if(biznet.lt.-allowance) then
            bscale=abs(bus)
         else
            bscale=gbscale
         endif
      endif
      scale=gross+bscale
c California did not conform to the 2011-12 payroll tax holiday.
      if(law.eq.2011.or.law.eq.2012) then
         adj=1067d0
         if(c(175).le.14204d0) adj=(.5751d0-.5d0)*c(175)
         agi=agi+adj
         scale=scale+abs(adj)
      endif
      end

      double precision function catol(scale)
      implicit double precision(a-h,o-z)
      catol=64d0*epsilon(1d0)*scale
      end

c Count only the deduction taken. Separate signed otheritem
c from nonnegative deductions before replacing the tax line.
      double precision function cabracktol(d,c,scale,stded,
     &                                    xitded,reduce)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      extra=stded
      if(xitded.gt.stded) then
         other=d(66)
         if(int(extnd(49)).eq.66) other=0d0
         extra=abs(c(30)-other)+abs(other)+abs(d(27))+reduce
         if(d(101).ge.2018) then
            extra=extra+abs(c(215))+abs(d(51))+abs(d(54))
         else
            extra=extra+abs(d(50))
         endif
      endif
      cabracktol=catol(scale+extra)
      end

c Form 540 line 32. Only option 88 uses whole dollars (half
c up) and started $2,500 steps. Keep the default continuous.
      double precision function caexsteps(agi,start,scale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      base=agi
      if(int(extnd(88)).eq.1) then
         base=aint(agi)
         if(.5d0-(agi-base).le.catol(scale)) base=base+1d0
      endif
      caexsteps=ceil(max(0d0,base-start)/2500d0)
      end

c Keep look's continuous tax. At a printed bracket boundary v41
c reports the rate on the next dollar. A sum of cent inputs can
c land just below the exact boundary when terms cancel.
      subroutine calook(tab,nb,income,mst,tax,rt,d,tol)
      implicit double precision(a-h,o-z)
      double precision tab(2,nb),income,d(255)
      call look(tab,income,nb,n,tax,1d0,dble(mst),rt,d)
      scale=filing(mst,1.,2.,1.,1.)
      do i=1,nb-1
         edge=scale*tab(1,i)
         if(abs(income-edge).le.tol) then
            rt=tab(2,i+1)/100d0
            return
         endif
      enddo
      end

c R&TC 17045. Use printed Schedule Y for surviving spouses
c through 2020. From 2021 look already doubles the exact X edges.
      subroutine cascheduley(law,income,tax,rt,d,tol)
      implicit double precision(a-h,o-z)
      double precision income,tab(2,9),d(255)
      integer edges(5,1998:2020),upper(3,2012:2020)
      data edges /
     & 10262,24322,38386,53288,67346, ! 1998
     & 10528,24954,39384,54674,69096,
     & 10918,25878,40842,56696,71652,
     & 11496,27250,43006,59700,75450,
     & 11668,27658,43652,60596,76582,
     & 11924,28266,44612,61930,78266,
     & 12294,29142,45994,63850,80692,
     & 12638,29958,47282,65638,82952, ! 2005
     & 13244,31396,49552,68788,86934,
     & 13654,32370,51088,70920,89628,
     & 14336,33988,53642,74466,94110,
     & 14120,33478,52838,73350,92698,
     & 14248,33780,53314,74010,93532,
     & 14632,34692,54754,76008,96058,
     & 14910,35352,55794,77452,97884, ! 2012
     & 15164,35952,56742,78768,99548,
     & 15498,36742,57990,80500,101738,
     & 15700,37220,58744,81546,103060,
     & 16030,38002,59978,83258,105224,
     & 16446,38990,61538,85422,107960,
     & 17088,40510,63938,88754,112170,
     & 17618,41766,65920,91506,115648,
     & 17864,42350,66842,92788,117268/ ! 2020
      data upper /
     & 500000,600000,1000000, 508500,610200,1017000,
     & 519688,623624,1039374, 526444,631732,1052886,
     & 537500,644998,1074996, 551476,661768,1102946,
     & 572984,687576,1145960, 590746,708890,1181484,
     & 599016,718814,1198024/
      tab(2,1:6)=(/1d0,2d0,4d0,6d0,8d0,9.3d0/)
      if(law.lt.1998) then
         if(law.eq.1992) tab(1,1:7)=(/9104,21578,34054,47274,
     &                                59746,207200,414400/)
         if(law.eq.1994) tab(1,1:7)=(/9444,22384,35324,49038,
     &                                61974,214928,429858/)
         tab(2,7:8)=(/10d0,11d0/)
         nb=8
      else
         tab(1,1:5)=edges(:,law)
         nb=6
         if(law.eq.2009.or.law.eq.2010)
     &      tab(2,1:6)=tab(2,1:6)+.25d0
         if(law.ge.2012) then
            tab(1,6:8)=upper(:,law)
            tab(2,7:9)=(/10.3d0,11.3d0,12.3d0/)
            nb=9
         endif
      endif
      tab(1,nb)=1d20
      call calook(tab,nb,income,0,tax,rt,d,tol)
      end

c Schedule P Part I line 17, R&TC 17062(b)(4), FTB 6839 Q3.
c Treat each Schedule C field as a separate service business.
c Count profits before losses for the child and receipts tests.
      subroutine cabusiness(d,q,c,flate,biznet,exclude,services,bscale)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),q(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common /xcom/ x(55)
      i=int(extnd(49))
      bscale=abs(q(211))+abs(q(212))+abs(q(214))+abs(q(215))
      if(i.ne.17) bscale=bscale+abs(x(53))+abs(x(54))
     &            +abs(d(17)-(x(53)+x(54)))
      services=max(0d0,q(211))+max(0d0,q(212))
     &        +max(0d0,q(214))+max(0d0,q(215))
c d(17) combines both spouses. d(216) is the spouse's share.
      s216=d(216)/flate
      if(i.ne.17) services=services+max(0d0,d(17)-s216)
     &                             +max(0d0,s216)
      sche=c(8)
      receipts=services
      if(extnd(86).gt.0d0) then
c Option 86 supplies only a Schedule E total.
         receipts=receipts+max(0d0,sche)
         bscale=bscale+abs(sche)
      else
c Use otherprop as business income. Under option 89 it also
c contains the primary business and professional amounts.
         bscale=bscale+abs(q(213))+abs(q(74))+abs(q(75))
     &         +abs(q(76))+abs(q(77))+abs(q(78))+max(0d0,q(73))
         prop=q(79)
         if(extnd(89).gt.0d0.and.i.ne.79) then
            bscale=bscale+abs(x(3))+abs(x(23))
            prop=prop-(d(211)+d(212))/flate
            sche=sche-(d(211)+d(212))/flate
         endif
         if(i.ne.79) bscale=bscale+abs(x(17))+abs(prop-x(17))
         receipts=receipts+max(0d0,prop)+max(0d0,q(213))
      endif
      biznet=q(17)+q(211)+q(214)+q(212)+q(215)+sche
c Positive profits are a lower bound on aggregate receipts.
c Assume eligibility only if that bound is below $1 million.
      exclude=0d0
      if(1d6-receipts.gt.catol(receipts))
     &   exclude=max(0d0,biznet-.5d0*c(175)-c(14))
      end

c IRC 59(j), Schedule P line 22 worksheet, lines 7-10.
c Use dependent status as a proxy for the parent, support and
c student tests. Before 1998 the calculation needed parent data.
      double precision function cachildex(law,d,services)
      implicit double precision(a-h,o-z)
      dimension d(255)
      integer extra(1998:2025)
      data extra /
     & 5000,5100,5200,5350,5500,5500,5750,5850, ! 1998-2005
     & 6050,6300,6400,6700,6700,6800,6950,7150, ! 2006-2013
     & 7250,7400,7400,7500,7600,7750,7950,7850, ! 2014-2021
     & 8300,8950,9450,9750/                     ! 2022-2025
      cachildex=huge(0d0)
      if(law.lt.1998.or.d(105).eq.0d0) return
      if(d(205).ge.merge(14,24,law.lt.2010)) return
c IRC 911(d)(2). Wages and service income before SE tax.
c Schedule SE nets losses across businesses for payroll only.
      cachildex=services+extra(law)
      end

c Schedule P lines 21-24. See doc/ca-schedule-p.md for sources.
      double precision function catmt(law,mst,amti,childcap)
      implicit double precision(a-h,o-z)
      integer p(8,1987:2025)
c Exemptions and phase-out starts in single/HOH, joint/surviving
c spouse, separate order. Then separate-return worksheet threshold
c (0 if inapplicable) and tax rate in basis points.
      data p /
     &  30000, 40000,20000,112500,150000, 75000,     0,700, ! 1987
     &  30000, 40000,20000,112500,150000, 75000,155000,700, ! 1988
     &  30000, 40000,20000,112500,150000, 75000,155000,700, ! 1989
     &  30000, 40000,20000,112500,150000, 75000,155000,700, ! 1990
     &  30000, 40000,20000,112500,150000, 75000,155000,850, ! 1991
     &  30000, 40000,20000,112500,150000, 75000,155000,850, ! 1992
     &  30000, 40000,20000,112500,150000, 75000,155000,850, ! 1993
     &  30000, 40000,20000,112500,150000, 75000,155000,850, ! 1994
     &  30000, 40000,20000,112500,150000, 75000,155000,850, ! 1995
     &  30000, 40000,20000,112500,150000, 75000,155000,700, ! 1996
     &  33750, 45000,22500,112500,150000, 75000,165000,700, ! 1997
     &  42945, 57260,28630,161044,214725,107362,221882,700, ! 1998
     &  44062, 58749,29374,165231,220308,110153,227649,700, ! 1999
     &  45692, 60923,30461,171345,228459,114229,236073,700, ! 2000
     &  48114, 64152,32075,180426,240567,120283,248583,700, ! 2001
     &  48836, 65114,32556,183132,244176,122087,252311,700, ! 2002
     &  49910, 66547,33272,187161,249548,124773,257861,700, ! 2003
     &  51457, 68610,34303,192963,257284,128641,265853,700, ! 2004
     &  52898, 70531,35263,198366,264488,132243,273295,700, ! 2005
     &  55437, 73916,36956,207888,277183,138591,286415,700, ! 2006
     &  57156, 76207,38102,214333,285776,142887,295295,700, ! 2007
     &  60014, 80017,40007,225050,300065,150031,310060,700, ! 2008
     &  59114, 78817,39407,221674,295564,147781,305409,725, ! 2009
     &  59646, 79526,39762,223669,298224,149111,308159,725, ! 2010
     &  61256, 81673,40836,229708,306276,153137,316481,700, ! 2011
     &  62420, 83225,41612,234072,312095,156047,322495,700, ! 2012
     &  63481, 84640,42319,238051,317401,158700,327976,700, ! 2013
     &  64878, 86502,43250,243288,324384,162191,335191,700, ! 2014
     &  65721, 87627,43812,246451,328601,164299,339547,700, ! 2015
     &  67101, 89467,44732,251626,335502,167749,346677,700, ! 2016
     &  68846, 91793,45895,258168,344225,172110,355690,700, ! 2017
     &  71531, 95373,47685,268237,357650,178822,369562,700, ! 2018
     &  73748, 98330,49163,276552,368737,184365,381017,700, ! 2019
     &  74780, 99707,49851,280424,373899,186946,386350,700, ! 2020
     &  78070,104094,52044,292763,390351,195172,403348,700, ! 2021
     &  84550,112734,56364,317062,422750,211371,436827,700, ! 2022
     &  87171,116229,58111,326891,435855,217924,450368,700, ! 2023
     &  90048,120065,60029,337678,450238,225115,465231,700, ! 2024
     &  92749,123667,61830,347808,463745,231868,479188,700/ ! 2025
      i=int(filing(mst,1.,2.,1.,3.))
      excl=p(i,law)
      phase=p(i+3,law)
      base=amti
      if(i.eq.3.and.p(7,law).gt.0)
     &   base=base+min(excl,.25d0*max(0d0,amti-p(7,law)))
      allowed=max(0d0,excl-.25d0*max(0d0,base-phase))
      allowed=min(allowed,childcap)
c Apply the basis points before division to keep half cents.
      catmt=p(8,law)*max(0d0,base-allowed)/10000d0
      end

      double precision function caitem(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c R&TC 17201, 17220. Schedule CA (540) Part II, 2018 onward.
c Combine 5a B and 5e C before the line 29 worksheet. Replace
c federal Schedule A line 5e in c(30) with both property taxes.
c c(215) reflects the separate-return cap and the 2025 limits.
c Option 79 shifts only state law. Before federal 2018, Schedule
c A lines 6-7 are already separate from line 5 in c(30).
      if(d(101).ge.2018) then
         caitem=max(0d0,c(30)-c(215)+d(51)+d(54)+d(27))
      else
         caitem=max(0d0,c(30)-d(50)+d(27))
      endif
      end

      subroutine catax21(d,c,statax,law)                                 

c Need to look at eic calculation for 2022 - at 10000 wages 1 dep seems a bit off - drf Jan2024
c guessed 2024 values for amax,amax17,crmax,em,ym,apc others from
c str 11sep2024 Note eic params 2021+ are in subroutine
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      dimension d(255),c(255),q(255)
      dimension aif(2021:last)                            
      dimension xmpaif(2021:last)            
      dimension xmpdep(2021:last),renta(2021:last)          
      double precision lowtab(2,6),ltab2(2,6)                                  
      dimension  amtaxh(2,12), amtaxs(2,12),                      
     & tabs(2,9,2021:last),tabh(2,9,2021:last)
      double precision ira,iralim,iramax,iratax,keogh,kghlim,kghmax,            
     &lowcr,noncr                                                               
      dimension dylim(2021:last),crmax(0:3,2021:last),                          
     & amax(0:3,2021:last),ym(0:3,2021:last),em(0:3,2021:last),                 
     & amax17(0:3,2021:last)                                                    
      logical in,caeicfiler,eicok,qss,useband,isexe,agevars,depvars,
     &   ispuf
      integer sep,hoh
      common/xcom/x(55)
      common/comexe/isexe,agevars,depvars,ispuf
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/ca05/excrd,nexmp,ndep
      namelist/cape/xa,xb,xc,xd,xe,xf,xg,xh,xi,xj,xk,xl,xm,excrd

c Form 540 line 18 references the federal dependent worksheet,
c line 2, before the federal cap and age or blindness additions.
      dimension depmin(2021:last),depadd(2021:last)
      data depmin/1100,1150,1250,1300,1350/
      data depadd/350,400,400,450,450/
      dimension tsx12(8),thx12(8)
      dimension yctca(3,2019:last)
      data yctca/
     9   1000d0,25000d0,20.00d0, 1000d0,25000d0,20.00d0,
     1   1000d0,25000d0,20.00d0, 1083d0,25000d0,21.66d0,
     3   1117d0,25775d0,21.66d0, 1154d0,26626d0,21.67d0,
     5   1189d0,27425d0,21.71d0/      
c YCTC wage and total net loss limit, FTB 3514 Step 8 lines 23a/23b
      dimension yclim(2022:last)
      data yclim/32490d0,33497d0,34602d0,35640d0/
c CalEITC worksheet line 5 thresholds (0, 1, 2+ children), FTB 3514
      dimension eiclow(0:2,2021:last)
      data eiclow/3922d0,5890d0,8268d0, 4248d0,6379d0,8954d0,
     &  4380d0,6577d0,9232d0, 4525d0,6794d0,9537d0,
     &  4661d0,6998d0,9823d0/
      data tsx12/  9.325d3, 22.107d3, 34.892d3, 48.435d3, 61.214d3,
     &           312.686d3,375.221d3,625.369d3/
      data thx12/ 18.663d3, 44.217d3, 56.999d3, 70.542d3, 83.324d3,
     &           425.251d3,510.303d3,850.503d3/
      data ym/                                                                  
     1  4600.d0,10800.d0,14950.d0,15150.d0,
     2  4950.d0,10800.d0,16300.d0,16400.d0,
     3  5150.d0,11200.d0,16750.d0,16950.d0,
     4  5428.d0,11804.d0,17654.d0,17865.d0,
     5  5591.d0,12158.d0,18184.d0,18401.d0/                   
c from FTB 3514 instructions eic value at clawback inflection point                 
      data em/                                                                  
     1 212.d0,536.d0,535.d0,534.d0,
     2 232.d0,3*578.d0,237.d0,3*595.d0,
     4 245.d0,3*627.d0,252.d0,3*646.d0/

c Earned Income Tax Credit Investment Income Limit Form 3514 instructions                                             
c https://ca.db101.org/ca/programs/work_benefits/eitc/program2.htm
      data dylim/              
     1 4053.d0,4389.d0,4525d0,4674d0,4814d0/                                                                 

      data crmax/
     1      255,1698,2809,3160,  275,1843,3037,3417,
     3      285,1900,3137,3529,  300,1505,2485,2796,
     5      302,2016,3339,3756/  
  

c from form FTB Form 3514 instructions, twice income at max eic value
c 2021 values of amax from mrh

      data amax/
     1 7510, 11128, 15622, 15622,
     2 8500, 12750, 17950, 17950,
     3 8800, 13100, 18500, 18500,
     4 9275, 13807, 19500, 19500,
     5 9553, 14221, 20085, 20085/

c FTB 3514 earned income and federal AGI limits by year.
      data amax17/4*30000d0,4*30000d0,4*30950d0,4*31950d0,
     &            4*32900d0/

c Form 540 Instructions for Renters Credit divide by 25000.
      data renta/             
     & 90896,98440,101492,104842,107988/
c https://www.dir.ca.gov/oprl/cpi/entireccpi.pdf all urban
c need to multiply tax brackets by infl. adj. factor                            

c 2012 CA tax rate schedule -- 9 bracket rates                                  

      data tabs/      
     1   9325, 1.0d0,  22107, 2.0d0,  34892, 4.0d0,  
     1  48435, 6.0d0,  61214, 8.0d0, 312686, 9.3d0,
     1 375221,10.3d0, 625369,11.3d0,   1d20,12.3d0,                               
     2  10099, 1.0d0,  23942, 2.0d0,  37788, 4.0d0,  
     2  52455, 6.0d0,  66295, 8.0d0, 338639, 9.3d0,
     2 406364,10.3d0, 677275,11.3d0,   1d20,12.3d0,                               
     3  10412, 1.0d0,  24684, 2.0d0,  38959, 4.0d0,  
     3  54081, 6.0d0,  68350, 8.0d0, 349137, 9.3d0,
     3 418961,10.3d0, 698271,11.3d0,   1d20,12.3d0,                               
     4  10756, 1.0d0,  25499, 2.0d0,  40245, 4.0d0,  
     4  55866, 6.0d0,  70606, 8.0d0, 360659, 9.3d0,
     4 432787,10.3d0, 721314,11.3d0,   1d20,12.3d0,                               
c 2025 Form 540 Schedule X. look doubles the brackets for Y.
     5  11079, 1.0d0,  26264, 2.0d0,  41452, 4.0d0,  
     5  57542, 6.0d0,  72724, 8.0d0, 371479, 9.3d0,
     5 445771,10.3d0, 742953,11.3d0,   1d20,12.3d0/                               
 
      data tabh/    
     1  18663, 1.0d0,  44217, 2.0d0,  56999, 4.0d0,
     1  70542, 6.0d0,  83324, 8.0d0, 425251, 9.3d0,
     1 510303,10.3d0, 850503,11.3d0,   1d20,12.3d0,                               
     2  20212, 1.0d0,  47887, 2.0d0,  61730, 4.0d0,
     2  76397, 6.0d0,  90240, 8.0d0, 460547, 9.3d0,
     2 552658,10.3d0, 921095,11.3d0,   1d20,12.3d0,                               
     3  20839, 1.0d0,  49371, 2.0d0,  63644, 4.0d0,
     3  78765, 6.0d0,  93037, 8.0d0, 474824, 9.3d0,
     3 569790,10.3d0, 949649,11.3d0,   1d20,12.3d0,                               
     4  21527, 1.0d0,  51000, 2.0d0,  65744, 4.0d0,
     4  81364, 6.0d0,  96107, 8.0d0, 490493, 9.3d0,
     4 588593,10.3d0, 980987,11.3d0,   1d20,12.3d0,                               
c 2025 Form 540 Schedule Z.
     5  22173, 1.0d0,  52530, 2.0d0,  67716, 4.0d0,
     5  83805, 6.0d0,  98990, 8.0d0, 505208, 9.3d0,
     5 606251,10.3d0,1010417,11.3d0,   1d20,12.3d0/

                                                                           
      data xmpdep/
     &    400, 433, 446, 461, 475/                           
c Current expemption from form 540/$50.                            
      data xmpaif/2.58d0, 2.8d0, 2.88d0, 2.98d0, 3.06d0/                               

c From tax brackets
      data aif/  
     & 4.803d0, 5.202d0, 5.363d0, 5.540d0, 5.706d0/                                                       

      data amtaxh/8000.0d0, 0.0d0, 10000.0d0,                                   
     & 0.50d0, 11500.0d0, 1.00d0, 13000.0d0, 1.50d0,                            
     & 14500.0d0, 2.0d0, 16000.0d0, 2.50d0, 17500.0d0, 3.0d0,                   
     & 19000.0d0, 3.50d0,20500.0d0, 4.0d0,  22000.0d0, 4.50d0,                  
     & 23500.0d0, 5.00d0,  1.e20, 5.50d0/                                       
      data amtaxs/4000.0d0, 0.0d0,  5500.0d0, 0.50d0,  7000.0d0, 1.0d0,         
     & 8500.0d0, 1.50d0,10000.0d0, 2.0d0, 11500.0d0, 2.50d0, 13000.0d0,         
     & 3.0d0, 14500.0d0, 3.50d0,16000.0d0, 4.0d0, 17500.0d0, 4.50d0,            
     &19000.0d0, 5.0d0,  1.e20, 5.50d0/                                         
c                                                                               
c     standard deduction, exemptions and tax barackets are indexed              
c                       

                                                              
c Round half up away from zero, preserving sign.
      whole(v,s)=sign(aint(abs(v))+merge(1d0,0d0,
     &   .5d0-mod(abs(v),1d0).le.64d0*epsilon(1d0)*s),v)

      rt=0.                                                                     
      stded=0.
      reduce=0.
      amt=0.
      alminy=0.
      mst = int(d(2))                                                        
c Original status 5 uses Schedule Y in verified Form 540 years.
c Keep the federal status and filer count unchanged.
      qss=x(4).eq.5d0
      if(qss) mst=5
      dep = d(8)                                                             
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      txp = d(7)                                                             
      ided = int(d(4))                                                       
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.                                
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      stded=1000.*aif(law)*txp
      if(d(105).gt.0d0) stded = cadepstd(d,c,law,1000d0*aif(law))
      reduce = 0.d0
      call caincome(law,d,c,.001d0,fagi,agi,fscale,scale,
     &                exclude,services)
      phaded=caphase(law,mst)
      call ca3526(d,c,law,.001d0,fagi,phaded,xitded,reduce)
      deduc=max(stded,xitded)
      taxinc=max(0.0d0,agi-deduc)
c Form 540 line 31. The single dependent uses the tax table
c through $100,000. Only option 88 uses whole-dollar filed lines
c and the printed $100 bands; default mode stays continuous.
      useband=d(105).gt.0d0.and.int(extnd(88)).gt.0
      if(useband) then
         i49=int(extnd(49))
         iyr=int(d(101))
         q=d
         if(i49.gt.0.and.i49.le.255) q(i49)=0d0
         lawst=iyr+int(extnd(79))
         lawf=lawst
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         flate=1d0
         if(law.eq.2025.and.lawst.gt.2025)
     &      flate=xndxa(lawf)/xndxa(2025)
         if(flate.ne.1d0) then
            q(211:216)=q(211:216)/flate
            q(224)=q(224)/flate
         endif
         divoff=.001d0/flate
         if(c(4).eq.0d0.or.iyr.le.1986.or.iyr.eq.2001.or.
     &      iyr.eq.2002) divoff=0d0
         rdiv=c(4)-divoff
         wages=0d0
         if(i49.ne.11) wages=abs(x(11))+abs(x(12))
     &        +abs(d(85)-x(11))+abs(d(86)-x(12))
         rwage=whole(q(11),wages)
         rschc=q(17)+q(211)+q(214)+q(212)+q(215)
         bscal=abs(q(211))+abs(q(214))+abs(q(212))+abs(q(215))
         if(i49.ne.17) bscal=bscal+abs(d(17)-d(216))+abs(d(216))
c Gross Schedule E scale before offsetting components cancel.
         buse=abs(c(8))
         if(extnd(86).le.0d0) then
            buse=abs(c(151))+abs(q(74))+abs(q(75))+abs(q(76))
     &          +abs(q(77))+abs(q(78))+abs(q(213))
            if(i49.ne.79) then
               rother=d(79)
               if(extnd(89).gt.0d0) then
                  rother=rother-(d(211)+d(212))/flate
                  if(i49.eq.211.or.i49.eq.212)
     &               buse=buse+abs(d(i49))/flate
               endif
               buse=buse+abs(rother)
            endif
         endif
c Dependent worksheet (Form 540 line 18): whole-dollar earned lines.
         rearn=rwage+whole(rschc,bscal)
     &        -whole(.5d0*c(175),abs(.5d0*c(175)))
         rstd=min(anint(1000d0*aif(law)),
     &            max(depmin(law),rearn+depadd(law)))
c Schedule CA income lines rounded individually before summing.
         if(iyr.lt.1987) then
            ragi=whole(agi,scale)
         else
            if(c(226).gt.0d0) then
               bus=rschc+c(8)+c(226)
               rbus=whole(bus,abs(bus))
            else
               rbus=whole(rschc,bscal)+whole(c(8),buse)
            endif
            rgain=abs(c(6))
            if(c(5).ge.c(6)) then
               rgain=0d0
               if(i49.ne.68) rgain=rgain+abs(x(15))+abs(d(68)-x(15))
               if(i49.ne.70) rgain=rgain+abs(x(16))+abs(d(70)-x(16))
               if(iyr.ge.1997) rgain=rgain+abs(q(18))
            endif
            rgift=0d0
            if(iyr.eq.2020.and.c(26).eq.0d0) then
               rcap=300d0
               if(q(2).eq.3.or.q(2).eq.6) rcap=150d0
               rgift=anint(min(rcap,max(0d0,q(58))))
            endif
            ragi=rwage+whole(rdiv,abs(rdiv))+anint(q(14))
     &          +anint(q(20))+anint(q(23))+anint(q(72))
     &          +whole(c(6),rgain)+anint(q(21))+anint(q(24))
     &          +anint(q(19))+anint(q(224))+rbus
     &          -whole(c(17),abs(c(17)))-rgift
         endif
c Schedule CA Part II itemized lines rounded individually.
c Use c(230) (schedmed) so medical stays separate when cded == 0.
         rmed=anint(c(230))
         rprop=anint(q(51))
         rper=anint(q(54))
c FTB 3526 investment interest replaces federal c(236).
         rdrop=min(divoff,max(0d0,c(4)))
         rport=c(237)+(c(4)-rdrop)+c(238)
         rcaint=min(max(0d0,q(57)),max(0d0,rport))
         if(abs(c(31)-(q(56)+c(236))).lt.0.005d0) then
            rdint=anint(q(56))+anint(rcaint)
         else
            rdint=anint(max(0d0,c(31)-c(236)+rcaint))
         endif
         if(abs(c(23)-(q(58)+q(59)+q(60))).lt.0.005d0) then
            rchar=anint(q(58))+anint(q(59)+q(60))
         else
            rchar=anint(c(23))
         endif
         if(iyr.ge.2018) then
            rres=c(30)-c(215)-c(230)-c(31)-c(23)
            rscal=abs(c(30))+abs(c(215))+abs(c(230))
     &           +abs(c(31))+abs(c(23))
         else
            rres=c(30)-q(50)-q(51)-q(54)-c(230)-c(31)-c(23)
            rscal=abs(c(30))+abs(q(50))+abs(q(51))+abs(q(54))
     &           +abs(c(230))+abs(c(31))+abs(c(23))
         endif
         filedit=max(0d0,rmed+rprop+rper+rdint+rchar
     &                   +whole(rres,rscal)+anint(q(27)))
         rfagi=ragi+anint(q(22))+anint(c(78))+anint(c(79))
         rred=0d0
         if(rfagi.gt.phaded) then
            rred=anint(min(.8d0*max(0d0,filedit-anint(c(236))),
     &                     .06d0*(rfagi-phaded)))
            filedit=max(0d0,filedit-rred)
         endif
         rded=max(rstd,filedit)
         filed=max(0d0,ragi-rded)
         useband=filed.le.100000d0
         if(useband) then
            agi=ragi
            stded=rstd
            xitded=filedit
            reduce=rred
            deduc=rded
            taxinc=filed
         endif
      endif
      tol=cabracktol(d,c,scale,stded,xitded,reduce)
      if(useband) then
         band=min(99975d0,100d0*aint((taxinc+49d0)/100d0))
         call look(tabs(1,1,law),band,9,n,taxbc,1d0,d(2),rt,d)
         taxbc=dnint(taxbc)
      else if(mst.eq.4) then
         call calook(tabh(1,1,law),9,taxinc,mst,taxbc,rt,d,tol)
      else
         call calook(tabs(1,1,law),9,taxinc,mst,taxbc,rt,d,tol)
      endif
      statax=taxbc
      credit=0d0

c Tax Credits            
      nexmp=d(7)+d(9)+d(10)
      if(qss) nexmp=2+d(9)+d(10)
      ndep=d(8) 
      excrd=nexmp*50d0*xmpaif(law)+ndep*xmpdep(law)
c Only surviving spouses change exemption treatment here.
      if(.not.qss) phaded=caexstart(law,mst)
      if(fagi.gt.phaded) then
         xa=fagi
         xb=phaded
         xc=max(0d0,xa-xb)
         if(qss) then
            xd=caexsteps(fagi,phaded,fscale)
         else
            xd=ceil(xc/(2500/sep))
         endif
         xe = xd*6.d0
         ntxp = 1
         if(mst.eq.2.or.mst.eq.5) ntxp = 2
         xf = ntxp + d(9) + d(10)
         xg = xe * xf
         xh = xf * 50.d0 * xmpaif(law)
         xi = max(0.d0, xh-xg)
         xj = dep
         xk = xe * xj
         xl = xj * xmpdep(law)
         xm = max(0.d0, xl-xk)
         xn=xi+xm
         excrd = xi + xm
         if(int(extnd(30)).eq.105) write(*,cape)
      endif
      if(d(105).gt.0.d0) excrd = 0.d0

c     hhn low income credit; starts out as an amnt, later a % of tax                
c the credits for taxpayers with income under $22,841, military income          
c and for the elderly and disabled have expired and may no longer be claimed    
c since 1992                                                                    
      gcred=excrd

c     child care credit                                                         
c the credit for child and dependent care expenses has expired                  
c and may no longer be claimed for 1993 - 1999                                  
c New in 2000 : Child and dependent care expenses credit                        
      chcr=0.  
      fagi=c(2)                                                            
c c(176) = total amount of the federal cccr before avail                   
      ncccr = min(2,numlt(13,d))
      chmax=min(3000.d0*ncccr,6000.d0)
      chexp = min(d(64),chmax)
      if(sep.eq.2) chexp=0
      earnh = max(0.d0, d(85) + d(211) + d(212))
      earns = max(0.d0, d(86) + d(214) + d(215))
      if(mst.eq.2) then
         child = min(chexp,earnh,earns)
      else
         child = min(chexp,earnh)
      endif
      if(fagi.le.15.0d3) then
         ratio1 = 0.35d0
      else
         steps = ceiling((fagi-15.0d3)/2.0d3)
         ratio1 = max(0.20d0, 0.35d0-steps*0.01d0)
      endif
      if(fagi.le.40.0d3) then
         ratio2 = 0.50d0
      else if (fagi.le.70.0d3) then
         ratio2 = 0.43d0
      else if (fagi.le.100.0d3) then
         ratio2 = 0.34d0
      else
         ratio2 = 0.0d0
      endif
      chcr = child * ratio1 * ratio2

      polcr=min(.25*d(65),25.*txp)                            
c     energy credit; not related to federal credit, but d38 was best            
c       estimate                                                                
      encred=d(38)
      noncr=excrd+polcr+encred
      noncr=min(noncr,statax)
c     none of these credits are refundable
      statax=statax-noncr
      iratax = d(42)/4          
c alternative minimum tax(87+),minimum tax on preference income(1979-86)        
      amt=0.                                                                    
      alminy=0.
      totprf=0.
      if(xitded.gt.stded) then                                                
         agix = max(0.d0,agi)                                                 
         addprf = min(.025*agix,c(20))+d(51)+d(52)+d(54)-reduce
      else                
          addprf = stded                                                       
      endif            
      totprf = addprf + d(81) - d(116)                                  
c Schedule P lines 15, 17 and 18. Keep negative income, exclude
c business income and reverse the itemized deduction limitation.
      alminy=agi+(totprf-deduc)-exclude
c Restore surviving spouse status lost in the HOH conversion.
      tmt=catmt(law,merge(5,mst,x(4).eq.5d0),alminy,
     &          cachildex(law,d,services))
      amt=max(0d0,tmt-taxbc)
c Schedule P Part III lines 1-3 and A1 line 5, before Section B
c rent. TMT limits care even if no AMT is due (R&TC 17039).
      chcr=min(chcr,max(0d0,statax-tmt))
      statax=max(taxbc,tmt)-noncr+iratax
c rent cred independent of income or rent paid                                  
c Due to a tax law change, renter's credit was eliminated in 1993.              
c 1998 -- a credit is back                                                      
      rcred = 0.                                                                

      if(d(7).eq.2.or.(d(8).gt.0.and.sep.eq.1)) then
         renty=renta(law)
c Preserve the existing whole-dollar gate. The first ineligible
c dollar must stay ineligible after summing cent amounts.
         if(renty+1d0-agi.gt.catol(scale)) rcred=120*renter(d,c)
      else
         renty=renta(law)/2
         if(renty+1d0-agi.gt.catol(scale)) rcred=60*renter(d,c)
      endif
      statax = max(0.0d0,statax-rcred)

c 2011+ the child and dependent care expense credit is nonrefundable.           
      statax = max(0.d0,statax - chcr)     
c Form 540 lines 31-33 and 47-48, before refundable credits.
      credit=min(taxbc,noncr+rcred+chcr)
c 2015+ refundable California Earned Income Tax Credit(EITC)
      earncr = 0.d0
      young = 0.d0
      base=0d0
      base2=0d0

c FTB 3514 line 19 excludes taxable alimony d(21) included in c(37).
      lawst=int(d(101))+int(extnd(79))
      lawf=lawst
      if(int(extnd(21)).gt.1) lawf=int(extnd(21))
      flate=1d0
      if(lawst.gt.last) flate=xndxa(lawf)/xndxa(last)
      earned=d(11)+d(17)+(d(211)+d(214)+d(212)+d(215))/flate
     &       -.5d0*c(175)
      earned=max(0d0,earned)
      ieic=min(3,int(d(225)))
      disqy =  max(0.0d0,c(6))+c(4)+d(14)+
     &    max(0.0d0,d(73))+max(0.0d0,d(74))+max(0.0d0,d(75))+
     &    max(0.0d0,d(76))+max(0.0d0,d(77))+max(0.0d0,d(78))+
     &    max(0.0d0,d(79))+max(0.0d0,d(19))
      am = amax(ieic,law)
      cr = crmax(ieic,law)
      posagi = max(0.0d0,c(2))
      earned=max(0d0,earned)
      if(earned.lt..5*am) base = earned
      if(earned.ge..5*am) base = max(0.0d0,am - earned)
      if(earned.gt.0.d0)  earncr = base*cr/(.5*am)
      if(posagi.ge..5*am) then
         base = max(0.0d0,am - posagi)
         earncr = min(earncr,base*cr/(.5*am))
      endif
c 2017+ expanded EIC; amax17 - expanded (new);
      ym1 = ym(ieic,law)
      em1 = em(ieic,law)
      tgbeta=-9
      if(earned.gt.ym1.or.posagi.gt.ym1) then
         tgbeta = em1/(amax17(ieic,law)-ym1)
c em1 - amount of EIC based on ym1 earned income
         base2 = max(0.0d0,amax17(ieic,law) - max(posagi,earned))
         if(earned.gt.0.d0) earncr = base2 * tgbeta
      endif
      if(law.ge.2021) then 
         call caeic2(d,c(2),law,eicagi)
         call caeic2(d,earned,law,eicearn)
         earncr=min(eicagi,eicearn)
c CalEITC worksheet Part II: federal AGI (line 3) below the threshold,
c leave line 5 blank and take the earned income credit (line 2)
         if(c(2).lt.eiclow(min(ieic,2),law)) earncr=eicearn
         if(disqy.ge.dylim(law)) earncr = 0.
      endif
c FTB 3514 Step 1. The exception requires a qualifying child
c and separation facts that TAXSIM cannot establish.
      eicok=sep.ne.2.and.caeicfiler(d,law)
      if(.not.eicok) earncr=0d0
c FTB 3514 steps 1, 2 and 8. Compare inclusive limits in cents.
      if(eicok.and.ieic.gt.0.and.d(210).gt.0d0.and.
     &   dnint(100d0*disqy).le.100d0*dylim(law).and.
     &   dnint(100d0*c(2)).le.100d0*amax17(ieic,law).and.
     &   earned.le.amax17(ieic,law)) then
         if(earned.gt.0d0) then
            excess=max(0d0,earned-yctca(2,law))
            young=max(0d0,yctca(1,law)-yctca(3,law)*excess/100)
         elseif(law.ge.2022) then
c With nonpositive earnings, lines 23a and 23b also limit wages
c and Form 540 line 17 total net loss without capital loss limits.
            divadj=0d0
            if(.not.ispuf.and.int(extnd(49)).ne.12) divadj=.001d0
            unragi=agi-divadj-c(6)+d(68)+d(70)
            if(d(11).le.yclim(law).and.
     &         dnint(-100d0*unragi).le.100d0*yclim(law))
     &         young=yctca(1,law)
         endif
      endif
c FTB 3514 steps 3, 4 and 8. A dependent with a child is
c barred if also a qualifying child, even for zero-income
c YCTC. Like eiccr, assume no student or disability exception.
      if(d(105).gt.0.and.(ieic.eq.0.or.d(205).lt.19)) then
         earncr=0d0
         young=0d0
      endif
      ctc=young

c Mental Health Services Tax 
      amhs=max(0d0,taxinc-1d6)*.01
      statax = statax - earncr - young+amhs
c R&TC 17043, Form 540 line 62. The surcharge is tax.
      credit = credit + earncr + young
      if(int(extnd(30)).eq.105) write(*,ca05)
      return                                                                    
      end                                                                       

      subroutine caeic2a(d,y,lawmrh,earncr)
      parameter (last=2025)
      implicit double precision(a-h,o-z)
      double precision max_income,max_credit
      common/mrhc/mrh
      dimension d(255),c(255)
      dimension amax(0:2,2015:last)
      dimension apc(0:1,2015:last) 
      dimension crmax(0:3,2015:last)
      dimension rtbase(0:3)

      data rtbase/.065d0,.289d0,.34d0,.3825d0/
      
c https://www.dir.ca.gov/oprl/cpi/entireccpi.pdf all urban
c value for 2023 is 332.035. 

c Thanks to Neel Lal <nlal@uchicago.edu> for these values. See also
c amax= last value in eic table
c crmax=income at peak eic value
c apc= ? (just inflated Lal's numbers for 2024 to get 2025)
      data amax/
     5  6580.d0, 9880.d0,13870.d0,
     6  6717.d0,10087.d0,14161.d0,
     7 15010.d0,22300.d0,22300.d0,
     8 16750.d0,24950.d0,24950.d0,
     9 3*30000d0,3*30000d0,3*30000d0,
     2 3*30000d0,3*30950d0,3*31950d0,
     5 3*32900d0/

       data crmax/
     5  214.d0  ,1428.d0,2358.d0,2653.d0,
     6  217.d0,1452.d0,2406.d0,2706.d0,
     7  223.d0,1495.d0,2467.d0,2775.d0,
     8  232.d0,1554.d0,2559.d0,2879.d0,
     9  240.d0,1605.d0,2651.d0,2982.d0,
     &  243.d0,1626.d0,2691.d0,3027.d0,
     1  255.d0,1698.d0,2809.d0,3160.d0,
     2  275.d0,1843.d0,3037.d0,3417.d0,
     3  285.d0,1900.d0,3137.d0,3529.d0,
     4  294.d0,1958.d0,3239.d0,3634.d0,
     5  302.d0,2016.d0,3339.d0,3756.d0/

       data apc/     4*0.d0,
     7 100.d0,250.d0,100.d0,250.d0,
     9 200.d0,505.d0,200.d0,512.d0,
     1 212.d0,534.d0,229.d0,579.d0,
     3 232.d0,597.d0,245.d0,629.d0,
     5 252.d0,615.d0/

c crmax largest value in column
c amax  last row of column with positive amount
c y                - either earned income or positive agi
c max_income       - twice income at max credit
c cred_pc          - phasein and primary phaseout ratios
c max_credit       - maximum credit
c alt_phase_credit - value of credit at inflection point
c wage_global_max  - earnings at max_credit
c wage_alt_pc      - income at inflection point
c alt_po_pc        - 2nd phaseout ratio

      if(lawmrh.eq.2021) then
         law=lawmrh-mrh
      else
         law=lawmrh
      endif
      ieic=min(3,int(d(225)))
  
      max_income = amax(min(ieic,2),law)
      cred_pc    = rtbase(min(ieic,3))
      max_credit = crmax(min(ieic,3),law) 
      alt_phase_credit  = apc(min(ieic,1),law)
      wage_global_max=max_credit/cred_pc
      wage_alt_po=
     & wage_global_max+(alt_phase_credit-max_credit)/(-cred_pc)
      alt_po_pc=-alt_phase_credit/(max_income-wage_alt_po)
      if(y.lt.wage_global_max) then 
         earncr=max(0d0,y)*cred_pc
      else if(y.ge.wage_global_max.and.y.lt.wage_alt_po) then
         earncr=max_credit-cred_pc*(y-wage_global_max)
      else if(y.ge.wage_alt_po.and.y.lt.max_income) then
         earncr=alt_phase_credit+(alt_po_pc)*(y-wage_alt_po)
      else if(y.ge.max_income) then
         earncr=0.d0
      else
      endif
      return
      end
