      subroutine catax77(d,c,statax,law,eicok)

c Need to look at eic calculation for 2022 - at 10000 wages 1 dep seems a bit off - drf Jan2024
c guessed 2024 values for aifded,amax,amax17,crmax,em,ym,apc others from
c str 11sep2024 Note eic params 2021+ are in subroutine
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      dimension d(255),c(255),aif(1977:last)                            
      dimension tab77s(2,11),tab77h(2,11),tab87s(2,6),tab87h(2,6)               
      dimension tab82s(2,12),tab82h(2,12),tab3s(2,12),tab3h(2,12)               
      dimension tab1s(2,11), tab1h(2,11), tab2s(2,6), tab2h(2,6)                
      dimension rtabm(1977:1992),rtabs(1977:1992), xmpaif(1977:last)            
      dimension xmpdep(1998:last),aiftab(1977:2012),aifrent(1998:last)          
      double precision lowtab(2,6),ltab2(2,6)                                  
      dimension  amtaxh(2,12), amtaxs(2,12), aiflow(1977:1994),                 
     & aifren(1991:1992),aif1(1994:1998),amtrt(1987:last),                      
     & aif2(1991:1998),ak(1994:1998),aifded(1991:last),aif12(2012:last)         
      dimension tab91h(2,8), tab91s(2,8), tab4h(2,8), tab4s(2,8)                
      dimension tab96h(2,6), tab96s(2,6), tab5h(2,6), tab5s(2,6),               
     &tab9h(2,6), tab9s(2,6),tab11h(2,6), tab11s(2,6),                          
     &tab12(2,9),ts12(8),th12(8)                                                
      double precision ira,iralim,iramax,iratax,keogh,kghlim,kghmax,            
     &lowcr,noncr,line5da,line5ea
      dimension dylim(2015:last),crmax(2015:last,0:3),                          
     & amax(2015:last,0:3),ym(0:3,2017:last),em(0:3,2017:last),                 
     & amax17(0:3,2017:last)                                                    
      logical in,overlim,eicok
      integer sep,hoh                                                           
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
     5   1189d0,27425d0,21.67d0/      
      data tsx12/  9.325d3, 22.107d3, 34.892d3, 48.435d3, 61.214d3,
     &           312.686d3,375.221d3,625.369d3/
      data thx12/ 18.663d3, 44.217d3, 56.999d3, 70.542d3, 83.324d3,
     &           425.251d3,510.303d3,850.503d3/
      data amtrt/9*.085d0,12*.07d0,3*.0725d0,14*.07d0,las*.07d0/                          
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
c Itemized deduction phaseout Form 540 Schedule CA divide by 100000
      data aifded/  1.0d0    ,  1.0360d0 ,  1.06190d0,  1.07464d0,              
     5 1.09936d0,    1.11695d0,  1.14152d0,  1.16777d0,  1.19813d0,              
     & 1.24246d0,    1.30831d0,  1.32793d0,  1.35714d0,  1.39921d0,              
     5 1.43839d0,    1.50743d0,  1.55416d0,  1.63187d0,  1.60739d0,              
     & 1.62185d0,    1.66565d0,  1.69730d0,  1.72615d0,  1.76413d0,              
     5 1.78706d0,    1.82459d0,  1.87203d0,  1.94504d0,  2.00534d0,              
     & 2.03341d0,    2.12288d0,  2.299d0,    2.29910d0,  2.44857d0,
     5 2.52202d0/                                                 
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
      data aif1/3*1.0d0, 1.1250d0,1.43150d0/                                    
      data ak/2*.0850d0,3*.070d0/                                               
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
      subtra=0.
      addit=0.
      amt=0.
      alminy=0.
      mst = int(d(2))                                                        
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
        if(law.ge.1988.and.d(105).gt.0.)                                     
     &    stded = min(stded, max(c(37),500.                                
     & +xif(law.ge.1991,50.0d0)+xif(law.ge.1992,50.0d0)                         
     & +xif(law.ge.1995,50.0d0)+xif(law.ge.1998,50.0d0)                         
     & +xif(law.ge.2001,50.0d0)+xif(law.ge.2004,50.0d0)                         
     & +xif(law.ge.2006,50.0d0)+xif(law.ge.2008,50.0d0)                         
     & +xif(law.ge.2009,50.0d0)+xif(law.ge.2013,50.0d0)                         
     & +xif(law.ge.2015,50.0d0)+xif(law.ge.2019,50.0d0)))                       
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
        agi = c(2)                                                         
        addit = 0.d0                                                            
c Social Security Benefits are not taxable in California                        
        subtra = d(22)+c(78)+c(79)                                 
        if(law.eq.2011.or.law.eq.2012) then                                     
c Effective Jan 1,2011, federal law increased the amount of adj.                
c CA does not confirm.                                                          
c 2011-2012 -- 5.65% instead of 7.65%                                           
          if(c(175).le.14204) then                                         
            subtra = subtra - (.5751-.5)*c(175)                            
          else                                                                  
            subtra = subtra - 1067                                              
          endif                                                                 
        endif                                                                   
        agi = agi+addit-subtra                                                  
c        xitded=max(0.d0,c(30)-d(50)+d(27)+c(198))                          
        xitded=max(0.d0,c(30)-d(50)+d(27))                          
        if(mst.eq.1.or.sep.eq.2) then                                           
          phaded=100000.                                                        
          if(law.ge.1992) phaded=100000.*aifded(law)                            
        else if(mst.eq.4.or.mst.eq.7) then                                      
          phaded=100000.*1.5                                                    
          if(law.ge.1992) phaded=100000.*aifded(law)*1.5                        
        else if(mst.eq.2.or.mst.eq.5) then                                      
          phaded=100000.*2.                                                     
          if(law.ge.1992) phaded=100000.*aifded(law)*2.                         
        endif
        if(mrh.eq.1.and.law.eq.2021) then
           if(mst.eq.1.or.mst.eq.2) phaded=212288.d0
           if(mst.eq.4.or.mst.eq.7) phaded=318437.d0
           if(mst.eq.2.or.mst.eq.5) phaded=424581.d0
           xitded = d(51) + d(56)
        endif                                   
        if(law.ge.1991.and.c(2).gt.phaded) then                            
          reduce = min(.8*xitded,.06d0*(c(2)-phaded))
          xitded = xitded-reduce                                                
        endif     
c Schedule CA (540), Part II, line 5e, column C. Keep cents
c as the state tax feeds back into the next deduction pass.
        if(c(201).gt.0d0) then 
           line5da=d(50)+d(51)+d(54)
           line5ea=min(10000d0,line5da)
           xitded=xitded+max(0d0,line5da-line5ea)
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
      if(law.le.1981) then                                                      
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
c since 1994 there are two limitations on exemption credits :                   
c a federal AGI limitation and  a California limitation computed                
c on Schedule P(540)in 1994 or California tentative min tax later.              
      nexmp=d(7)+d(9)+d(10)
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
         if(c(2).gt.phaded) then                                            
            if(law.lt.1998) then                                                   
               excess=c(2)-phaded                                                       
               if(excess.gt.25000.*aif2(law)/sep) then                  
                  excrd = 0.                                                        
               else          
                  excrd=max(0d0,excrd-nexmp*6d0*excess/2500d0/sep)                       
               endif
            else                                                                   
               cnt = ceil((c(2)-phaded)/(2500.d0/sep))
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
         else                                                                    
            if(law.ge.1994.and.law.le.1998) then                                   
               if(mst.eq.4.or.mst.eq.7.or.mst.eq.1) then                          
                  exc=30000.*aif1(law)                                       
               else                                                               
                  exc=20000.*aif1(law)*sep                                   
               endif                                                              
               if(mst.eq.4.or.mst.eq.7) then                                      
                  excess=150000.*aif2(law)                                     
               else                                                               
                  excess=100000.*aif2(law)*sep                                 
               endif                                                              
               if(agi.gt.phaded) then                                             
                  if(agi.lt.excess) then
                     akl=ak(law)                                           
                     if(stded.gt.xitded.and.ided.ne.-1) then                        
                     excrd=min(statax-akl*min(0.0d0,agi-exc),excrd)           
                     else
                        taxincm=d(49)+d(54)+d(56)+d(66)+taxinc-exc
                        epo=min(.025d0*c(2),taxincm)
                       excrd=min(statax-akl*min(epo,excrd),excrd)
                     endif
                  endif                                                          
               endif             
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
      gcred=excrd+lowcr
      if(d(105).gt.0.d0) lowcr = 0.d0    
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
        if(fagi.le.40000.) chcr = .50*c(176)                               
        if(fagi.gt.40000.and.fagi.le.70000.) chcr = .43*c(176)             
        if(fagi.gt.70000.and.fagi.le.100000.) chcr = .34*c(176)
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
      noncr=excrd+lowcr+eld+polcr+encred
      noncr=min(noncr,statax)
c     none of these credits are refundable
      statax=statax-noncr
      iratax = d(42)/4          
c alternative minimum tax(87+),minimum tax on preference income(1979-86)        
      amt=0.                                                                    
      alminy=0.
      totprf=0.
c      reduce=0.
      subtra=0.
      addit=0.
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
      if(law.ge.1987) then                                                      
c  alminy = c(69) - d(50) + d(22)(commented out 05.31.2019           
c  after testing testact18_10.for)                                              
        if(xitded.gt.stded) then                                                
           agix = max(0.d0,agi)                                                 
           addprf = min(.025*agix,c(20))+d(51)+d(52)+d(54)        
        else                
c change to conform to mrh                                                    
c           addprf = stded-unused                                                       
           addprf = stded                                                       
        endif            
        totprf = addprf + d(81) - d(116)                                  
        alminy = totprf + taxinc + (max(0.0d0,-d(17)) +                       
     &  max(0.0d0,-d(21)) + max(0.0d0,-c(8)) + reduce)                    
c Form 540 Schedule P Alternative Minimum Tax Exemption Amount (Part II)                                                     
        if(law.le.1997) excl = c(49)                                       
        if(law.eq.1998) excl = filing(mst,42945.,57260.,42945.,28630.)          
        if(law.eq.1999) excl = filing(mst,44062.,58749.,44062.,29374.)          
        if(law.eq.2000) excl = filing(mst,45692.,60923.,45692.,30461.)          
        if(law.eq.2001) excl = filing(mst,48114.,64152.,45692.,30461.)          
        if(law.eq.2002) excl = filing(mst,48836.,65114.,48836.,32556.)          
        if(law.eq.2003) excl = filing(mst,49910.,66547.,49910.,33272.)          
        if(law.eq.2004) excl = filing(mst,51457.,68610.,51457.,34303.)          
        if(law.eq.2005) excl = filing(mst,52898.,70531.,52898.,35263.)          
        if(law.eq.2006) excl = filing(mst,55437.,73916.,55437.,36956.)          
        if(law.eq.2007) excl = filing(mst,57156.,76207.,57156.,38102.)          
        if(law.eq.2008) excl = filing(mst,60014.,80017.,60014.,40007.)          
        if(law.eq.2009) excl = filing(mst,59114.,78817.,59114.,39407.)          
        if(law.eq.2010) excl = filing(mst,59646.,79526.,59646.,39672.)          
        if(law.eq.2011) excl = filing(mst,61256.,81673.,61256.,40836.)          
        if(law.eq.2012) excl = filing(mst,62420.,83225.,62420.,41612.)          
        if(law.eq.2013) excl = filing(mst,63481.,84640.,63481.,42319.)          
        if(law.eq.2014) excl = filing(mst,64878.,86502.,64878.,43250.)          
        if(law.eq.2015) excl = filing(mst,65721.,87627.,65721.,43812.)          
        if(law.eq.2016) excl = filing(mst,67101.,89467.,67101.,44732.)          
        if(law.eq.2017) excl = filing(mst,68846.,91793.,68846.,45895.)          
        if(law.eq.2018) excl = filing(mst,71531.,95373.,71531.,44685.)          
        if(law.eq.2019) excl = filing(mst,73748.,98330.,73748.,49163.)          
        if(law.eq.2020) excl = filing(mst,74777.,99702.,74777.,49851.)          
        if(law.eq.2021) excl = filing(mst,78070.,104094.,78070.,52044.)         
        if(law.eq.2022) excl = filing(mst,84550.,112734.,84550.,56364.)                                                                              
        if(law.eq.2023) excl = filing(mst,87171.,116229.,87171.,58111.)
        if(law.ge.2024) excl = filing(mst,90048.,120065.,90048.,60029.)

c Phase-out                                                                     
        phase = filing(mst,112500.,150000.,112500.,75000.)                      
        if(law.eq.1998)phase=filing(mst,161044.,214725.,161044.,107362.)        
        if(law.eq.1999)phase=filing(mst,165231.,220308.,165231.,110153.)        
        if(law.eq.2000)phase=filing(mst,171345.,228459.,171345.,114229.)        
        if(law.eq.2001)phase=filing(mst,180426.,240567.,180426.,120283.)        
        if(law.eq.2002)phase=filing(mst,183132.,244176.,183132.,122087.)        
        if(law.eq.2003)phase=filing(mst,187161.,249548.,187161.,124773.)        
        if(law.eq.2004)phase=filing(mst,192963.,257284.,192963.,128641.)        
        if(law.eq.2005)phase=filing(mst,198366.,264488.,198366.,132243.)        
        if(law.eq.2006)phase=filing(mst,207888.,277183.,207888.,138591.)        
        if(law.eq.2007)phase=filing(mst,214333.,285776.,214333.,142887.)        
        if(law.eq.2008)phase=filing(mst,225050.,300065.,225050.,150031.)        
        if(law.eq.2009)phase=filing(mst,221674.,295564.,221674.,147781.)        
        if(law.eq.2010)phase=filing(mst,223669.,298224.,223669.,149111.)        
        if(law.eq.2011)phase=filing(mst,229708.,306276.,229708.,153137.)        
        if(law.eq.2012)phase=filing(mst,234072.,312095.,234072.,156047.)        
        if(law.eq.2013)phase=filing(mst,238051.,317401.,238051.,158700.)        
        if(law.eq.2014)phase=filing(mst,243288.,324384.,243288.,162191.)        
        if(law.eq.2015)phase=filing(mst,246451.,328601.,246451.,164299.)        
        if(law.eq.2016)phase=filing(mst,251626.,335502.,251626.,167749.)        
        if(law.eq.2017)phase=filing(mst,258168.,344225.,258168.,172110.)        
        if(law.eq.2018)phase=filing(mst,268237.,357650.,268237.,178822.)        
        if(law.eq.2019)phase=filing(mst,276552.,368737.,276552.,184365.)        
        if(law.eq.2020)phase=filing(mst,280419.,373892.,280419.,186946.)        
        if(law.eq.2021)phase=filing(mst,292763.,390351.,292763.,195172.)
        if(law.eq.2022)phase=filing(mst,317062.,422750.,317062.,211371.)
c str17sep2024 gives different values for 2023        
        if(law.eq.2023)phase=filing(mst,326891.,435855.,326891.,217924.)        
        if(law.ge.2024)phase=filing(mst,337678.,450238.,337678.,225115.)        
                                                                                
c Exclusion Phase-out                                                           
        phaout = .25*max(0.0d0,alminy-phase)                                    
        exclnt = max(0.0d0,excl-phaout)                                         
        alminc = max(0.0d0,alminy-exclnt)                                       
        amt = alminc*amtrt(law)                                                 
        amt=max(0.0d0,amt-taxbc)                                               
      endif          
      statax=statax+iratax+amt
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
          if(agi.le.25000.d0*jrent*aifrent(law))                                
     &          rcred = jrent*60.*renter(d,c)                              
      endif       
      statax = max(0.0d0,statax-rcred)
c 2011+ the child and dependent care expense credit is nonrefundable.           
      if(law.le.2010) then                                                      
         statax = statax - chcr                                                 
      else if (law.ge.2011) then                                                
         statax = max(0.d0,statax - chcr)                                       
      endif
      credit = noncr + rcred + chcr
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
            earned = c(37)
          endif
          earned=max(0d0,earned)
          ieic = int(max(0.0d0,
     &    min(d(8)-d(209),d(8)-d(107)-d(108),3.0d0)))
          if(d(203).gt.0) ieic = int(min(3.0d0,d(203)))
          ieic=min(ieic,3)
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
          eicok=.not.overlim.and.sep.ne.2.and.d(105).le.0d0
          if(law.eq.2020) then
             if(d(3).eq.2d0) eicok=.false.
             age=max(d(205),d(206))
             if(ieic.eq.0.and.age.gt.0d0.and.age.lt.18d0)
     &          eicok=.false.
          endif
          if(.not.eicok) earncr=0d0
      endif
      if(law.ge.2022) then 
         call caeic2(d,agi,law,eicagi)
         call caeic2(d,earned,law,eicearn)
         earncr=min(eicagi,eicearn)
         if(disqy.ge.dylim(law)) earncr = 0.
      endif
c Young Child Tax Credit 2019+; d210=number of children under 6 y.o.            
      if(law.ge.2019.and.((earncr.gt.0).or.(law.ge.2022))) then                     
         if(d(210).gt.0.d0) then                     
            excess=max(0d0,earned-yctca(2,law)) 
            young = max(0.d0,yctca(1,law)-yctca(3,law)*excess/100)
            if(overlim) young=0d0
         endif                                                                
      endif                               
      ctc=young
c Mental Health Services Tax 
      amhs=0d0
      if(law.ge.2005) amhs=max(0d0,taxinc-1d6)*.01
      credit=min(statax,credit)
      statax = statax - earncr - young+amhs 
      credit = credit + earncr + young
      return                                                                    
      end                                                                       

      subroutine caeic(d,c,law,earncr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),dylim(2015:2022)
c Earned Income Tax Credit Investment Income Limit Form 3514 instructions              $
      data dylim /3400.d0,3471.d0,3561.d0,3699.d0,3828.d0,3882.d0,
     1 4053.d0,4389.d0/

      ieic=int(max(0.0d0, min(d(8)-d(209),d(8)-d(107)-d(108),3.0d0)))            
      earncr=0.d0
      if(law.le.2016) then
         earned = d(11)
      else
         earned = c(37)
      endif
      earned=max(0d0,earned)
c no CA eitc for separate returns
      if(int(d(3)).eq.2) return
c no CA eitc for dependent returns
      if(d(105).gt.0.d0) return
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
      if(posagi.lt.earned) goto 99
      call caeic2(d,posagi,law,earncr1)
      earncr=min(earncr1,earncr2)
c age restriction on EITC
99    continue
      call eicage(law,d,eicf)
      earncr=earncr*eicf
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

      ieic = int(max(0.0d0,
     &    min(d(8)-d(209),d(8)-d(107)-d(108),3.0d0)))
      if(d(203).gt.0) ieic=int(d(203))  
  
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

       
      subroutine catax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical eicok
      if(law.le.2020) then
         call catax77(d,c,statax,law,eicok)
      else
         call catax21(d,c,statax,law)
      endif
      return
      end

      subroutine catax21(d,c,statax,law)                                 

c Need to look at eic calculation for 2022 - at 10000 wages 1 dep seems a bit off - drf Jan2024
c guessed 2024 values for aifded,amax,amax17,crmax,em,ym,apc others from
c str 11sep2024 Note eic params 2021+ are in subroutine
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      dimension d(255),c(255)
      dimension aif(2021:last)                            
      dimension xmpaif(2021:last)            
      dimension xmpdep(2021:last),renta(2021:last)          
      double precision lowtab(2,6),ltab2(2,6)                                  
      dimension  amtaxh(2,12), amtaxs(2,12),                      
     & aifded(2021:last),tabs(2,9,2021:last),tabh(2,9,2021:last)                                                
      double precision ira,iralim,iramax,iratax,keogh,kghlim,kghmax,            
     &lowcr,noncr                                                               
      dimension dylim(2021:last),crmax(0:3,2021:last),                          
     & amax(0:3,2021:last),ym(0:3,2021:last),em(0:3,2021:last),                 
     & amax17(0:3,2021:last)                                                    
      logical in,useband
      integer sep,hoh                                                           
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
     5   1189d0,27425d0,21.67d0/      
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
      data amtrt/.07d0/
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

c 2020 amax,em,ym actual amounts are not found yet (02.23.2021 inna)            
      data amax17/                                                              
     1  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     2  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     3  30000.d0,30000.d0,30000.d0,30000.d0,
     4  30000.d0,30000.d0,30000.d0,30000.d0,                                    
     5  30000.d0,30000.d0,30000.d0,30000.d0/                                    
                                                                                
c Form 540 Instructions for Renters Credit divide by 25000.
      data renta/             
     & 90896,98440,101492,104842,107988/
c Itemized deduction phaseout Form 540 Schedule CA divide by 100000
c 2022: single $229,908 (540 booklet line 32, Schedule CA line 29)
      data aifded/                
     1 2.12288d0,  2.29908d0,    2.37035d0,  2.44857d0,    2.52202d0/                                                 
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
     5  11079, 1.0d0,  26264, 2.0d0,  41452, 4.0d0,  
     5  57542, 6.0d0,  72724, 8.0d0, 371749, 9.3d0,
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
     5  22173, 1.0d0,  52530, 2.0d0,  67716, 4.0d0,
     5  83805, 6.0d0,  98990, 8.0d0, 505209, 9.3d0,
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

                                                              
c nlaw restores the input that option 49 omitted federally.
      fed(i)=merge(0d0,d(i),i.eq.int(extnd(49)))
      fedabs(i)=abs(fed(i))
c Form 540 lines 18 and 19 are nonnegative. Round half up.
      whole(v,s)=aint(v)+merge(1d0,0d0,
     &            .5d0-mod(v,1d0).le.64d0*epsilon(1d0)*s)

      rt=0.                                                                     
      stded=0.
      reduce=0.
      subtra=0.
      addit=0.
      amt=0.
      alminy=0.
      mst = int(d(2))                                                        
      dep = d(8)                                                             
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      txp = d(7)                                                             
      ided = int(d(4))                                                       
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.                                
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      stded=1000.*aif(law)*txp
      useband=d(105).gt.0.and.int(extnd(88)).gt.0
      if(d(105).gt.0) then
         i49=int(extnd(49))
c Form 540 line 18, dependent worksheet. Smooth in default mode.
         stded=min(1000d0*aif(law),max(depmin(law),
     &                                 c(37)+depadd(law)))
         if(d(101).ge.2021) then
c Form 461 net plus its disallowed loss, then allowed negative
c rent (added after Form 461). Do not mix in excluded benefits.
            allowed=c(227)+c(226)+min(0d0,c(151))
            divs=c(4)
            if(i49.ne.12) divs=divs-.001d0
            other=fed(21)
c Without the dependent flag, law24 groups 21 instead of the
c four additional business slots with 17 on Form 461.
            if(i49.eq.105.and.d(101).ge.2024)
     &         other=fed(211)+fed(214)+fed(212)+fed(215)
            agi=fed(11)+divs+fed(14)+fed(20)+fed(23)+fed(72)
     &         +c(6)+other+fed(24)+fed(19)+fed(224)
     &         +allowed-c(17)
c A restored refund is still subtracted under option 49.
            if(i49.eq.22) agi=agi-d(22)
         else
c Option 79 can pair the state return with earlier federal law.
            agi=c(2)-d(22)-c(78)-c(79)
            if(i49.ne.12) agi=agi-.001d0
         endif
      else
         agi=c(2)-(d(22)+c(78)+c(79))
      endif
      xitded=max(0.d0,c(30)-d(50)+d(27))                     
      if(mst.eq.1.or.sep.eq.2) then                                           
         phaded=100000.*aifded(law)                            
      else if(mst.eq.4.or.mst.eq.7) then                                      
         phaded=100000.*aifded(law)*1.5                        
      else if(mst.eq.2.or.mst.eq.5) then                                      
         phaded=100000.*aifded(law)*2. 
      endif
      if(c(2).gt.phaded) then                            
         reduce = min(.8*xitded,.06d0*(c(2)-phaded))
         xitded = xitded-reduce                                               
      endif     
c CA doesn't limit SALT deduction. Part II Schedule CA
c yes it does
c      xitded=xitded+c(201)
      deduc=max(stded,xitded)                            
      taxinc=max(0.0d0,agi-deduc)                                           
c Form 540 line 31. The single dependent uses the tax table
c through $100,000. Bands end at $50, $150, ..., $99,950,
c $100,000. Only option 88 uses the printed table.
      if(useband) then
c Federal wages and SE use totals formed before option 49.
         wages=0d0
         if(i49.ne.11) wages=abs(d(85))+abs(d(86))
         schedc=fedabs(211)+fedabs(212)+fedabs(214)+fedabs(215)
         if(i49.ne.17) schedc=schedc+abs(d(17)-d(216))+abs(d(216))
c Only earnings enter the dependent worksheet. Round the items
c separately before subtracting the larger line 18 amount.
         stded=whole(stded,wages+schedc+fedabs(21)
     &                         +.5d0*abs(c(175)))
         dedscl=abs(c(30))+abs(d(50))+abs(d(27))+abs(reduce)
         filedit=whole(xitded,dedscl)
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
         if(i49.eq.22) scale=scale+abs(d(22))
         deduc=max(stded,filedit)
         filed=whole(max(0d0,agi-deduc),scale+deduc)
         useband=filed.le.100000
         if(useband) then
            xitded=filedit
            taxinc=filed
         else
            taxinc=max(0d0,agi-max(stded,xitded))
         endif
      endif
      if(useband) then
         band=min(99975d0,100d0*aint((taxinc+49d0)/100d0))
         call look(tabs(1,1,law),band,9,n,taxbc,1d0,d(2),rt,d)
         taxbc=dnint(taxbc)
      else if(mst.eq.4) then
         call look(tabh(1,1,law),taxinc,9,n,taxbc,1d0,.0d0,rt,d)
      else
         call look(tabs(1,1,law),taxinc,9,n,taxbc,1d0,d(2),rt,d)
      endif
      statax=taxbc
      credit=0d0

c Tax Credits            
c since 1994 there are two limitations on exemption credits :                   
c a federal AGI limitation and  a California limitation computed                
c on Schedule P(540)in 1994 or California tentative min tax later.              
      nexmp=d(7)+d(9)+d(10)
      ndep=d(8) 
      excrd=nexmp*50d0*xmpaif(law)+ndep*xmpdep(law)
c limiting the exemption credit by federal AGI
      if(c(2).gt.phaded) then                                            
         cnt = ceil((c(2)-phaded)/(2500.d0/sep))
         xa=c(2)
         xb=phaded
         xc=max(0d0,xa-xb)
         xd=ceil(xc/(2500/sep))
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
      subtra=0.
      addit=0.
      if(xitded.gt.stded) then                                                
         agix = max(0.d0,agi)                                                 
         addprf = min(.025*agix,c(20))+d(51)+d(52)+d(54)        
      else                
          addprf = stded                                                       
      endif            
      totprf = addprf + d(81) - d(116)                                  
c Schedule P (540) Part I line 17 AMTI exclusion (trade or business
c income, Sch C d(17) and Sch E c(8)) and line 18 itemized deductions
c limitation (reduce) are subtracted from AMTI, not added
      alminy = totprf + taxinc + max(0.0d0,-d(21)) - (max(0.0d0,d(17))
     &  + max(0.0d0,c(8)) + reduce)

c Form 540 Schedule P Alternative Minimum Tax Exemption Amount (Part II)                                                     
      if(law.eq.2021) excl = filing(mst,78070.,104094.,78070.,52044.)         
      if(law.eq.2022) excl = filing(mst,84550.,112734.,84550.,56364.)                                                                              
      if(law.eq.2023) excl = filing(mst,87171.,116229.,87171.,58111.)
      if(law.ge.2024) excl = filing(mst,90048.,120065.,90048.,60029.)

c Phase-out                                                                     
      if(law.eq.2021)phase=filing(mst,292763.,390351.,292763.,195172.)
      if(law.eq.2022)phase=filing(mst,317062.,422750.,317062.,211371.)
c str17sep2024 gives different values for 2023        
      if(law.eq.2023)phase=filing(mst,326891.,435855.,326891.,217924.)        
      if(law.ge.2024)phase=filing(mst,337678.,450238.,337678.,225115.)        
                                                                                
c Exclusion Phase-out                                                           
      phaout = .25*max(0.0d0,alminy-phase)                                    
      exclnt = max(0.0d0,excl-phaout)                                         
      alminc = max(0.0d0,alminy-exclnt)                                       
      amt = alminc*amtrt                                                 
      amt=max(0.0d0,amt-taxbc)                                               
      statax=statax+iratax+amt
c rent cred independent of income or rent paid                                  
c Due to a tax law change, renter's credit was eliminated in 1993.              
c 1998 -- a credit is back                                                      
      rcred = 0.                                                                

      if(d(7).eq.2.or.(d(8).gt.0.and.sep.eq.1)) then
         renty=renta(law)
         if(int(agi).le.renty) rcred = 120*renter(d,c)
      else
         renty=renta(law)/2
         if(int(agi).le.renty) rcred = 60.*renter(d,c)
      endif
      statax = max(0.0d0,statax-rcred)

c 2011+ the child and dependent care expense credit is nonrefundable.           
      statax = max(0.d0,statax - chcr)     
      credit = noncr + rcred + chcr
c 2015+ refundable California Earned Income Tax Credit(EITC)
      earncr = 0.d0
      young = 0.d0
      base=0d0
      base2=0d0

c California does not allow the credit for self-employment income 2015-2016
      earned = c(37)
      earned=max(0d0,earned)
      ieic = int(max(0.0d0,
     &    min(d(8)-d(209),d(8)-d(107)-d(108),3.0d0)))
      if(d(203).gt.0) ieic = int(min(3.0d0,d(203)))
      ieic=min(ieic,3)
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
      if(sep.eq.2) earncr=0d0
c Apply the 2021-22 childless restrictions after the worksheet.
      if(in(law,2021,2022).and.ieic.eq.0) then
         if(d(3).eq.2d0) earncr=0d0
         age=max(d(205),d(206))
         if(age.gt.0d0.and.age.lt.18d0) earncr=0d0
      endif
c Young Child Tax Credit 2019+; d210=number of children under 6 y.o.            
      if(sep.eq.1.and.(earncr.gt.0.or.law.ge.2022)) then
         if(d(210).gt.0.d0) then                     
            excess=max(0d0,earned-yctca(2,law)) 
            young = max(0.d0,yctca(1,law)-yctca(3,law)*excess/100)
            if(disqy.ge.dylim(law)) young = 0.
c FTB 3514 Step 8: CA earned income zero or less, no YCTC if wages
c (line 23a) or the total net loss, Form 540 line 17 (line 23b),
c exceed the limit
            if(c(37).le.0d0.and.law.ge.2022) then
               if(d(11).gt.yclim(law)) young=0
               if(-c(2).gt.yclim(law)) young=0
            endif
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
      credit=min(statax,credit)
      statax = statax - earncr - young+amhs
      credit = credit + earncr + young+amhs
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
      ieic = int(max(0.0d0,
     &    min(d(8)-d(209),d(8)-d(107)-d(108),3.0d0)))
      if(d(203).gt.0) ieic=int(d(203))  
  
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
