      subroutine netax77(d,c,statax,law)                                  
c 2024 rates https://www.kiplinger.com/state-by-state-guide-taxes/nebraska
c guessed cred,st,addst,aif14
      implicit double precision (A-H,O-Z)     
      parameter(last=2025,las=1)                                  
      integer sep                                                               
      logical in,fullss,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)      
      logical refund,published
      integer fedyr
      double precision nebase,nebasetol,neminimum
      dimension d(255),c(255),fedby(255,-1:3),shares(-1:3)
      dimension rate(1977:1986),cred(1977:last)                                 
      dimension xmp(1987:1992),arate(1977:2013),                                
     & st(3,2003:last),addst(3,2003:last),ssax(3,2015:2023)
      dimension tabs(2,4), tabm(2,4), tabh(2,4), tabj(2,4)                      
      dimension tab87s(2,4), tab87m(2,4), tab87h(2,4), tab87j(2,4)              
      dimension tab89s(2,4), tab89m(2,4), tab89h(2,4), tab89j(2,4)              
      dimension tab90s(2,4), tab90m(2,4), tab90h(2,4), tab90j(2,4)              
      dimension tab91s(2,4), tab91m(2,4), tab91h(2,4), tab91j(2,4)              
      dimension tab93s(2,4),tab93j(2,4),tab93h(2,4)                             
      dimension tab98s(2,4),tab98j(2,4),tab98h(2,4)                             
      dimension tab03s(2,4),tab03j(2,4),tab03h(2,4)                             
      dimension tab06s(2,4),tab06j(2,4),tab06h(2,4)                             
      dimension tab07s(2,4),tab07j(2,4),tab07h(2,4)                             
      dimension tab13s(2,4),tab13j(2,4),tab13h(2,4)                             
      dimension brackets(3,3,2015:2023)
      dimension tab14s(2,4),tab14j(2,4),tab14h(2,4)                             
      dimension tab24s(2,4),tab24j(2,4),tab24h(2,4)
c                                                                               
      dimension sabj(2,4),sabh(2,4),sabs(2,4)                                   
      dimension add14s(4,2014:2017),add14j(4,2014:2017)
      dimension add14h(4,2014:2017),add14m(4,2014:2017)
      logical overcent
      dimension sab93j(4),sab93h(4),sab93s(4)                                   
      dimension sab94j(4),sab94h(4),sab94s(4)                                   
      dimension sab95j(4),sab95h(4),sab95s(4)                                   
      dimension sab96j(4),sab96h(4),sab96s(4)                                   
      dimension sab97j(4),sab97h(4),sab97s(4)                                   
      dimension sab98j(4),sab98h(4),sab98s(4)                                   
      dimension sab99j(4),sab99h(4),sab99s(4)                                   
      dimension sab00j(4),sab00h(4),sab00s(4)                                   
      dimension sab01j(4),sab01h(4),sab01s(4)                                   
      dimension sab02j(4),sab02h(4),sab02s(4)                                   
      dimension sab03j(4),sab03h(4),sab03s(4)                                   
      dimension sab04j(4),sab04h(4),sab04s(4)                                   
      dimension sab05j(4),sab05h(4),sab05s(4)                                   
      dimension sab06j(4),sab06h(4),sab06s(4)                                   
      dimension sab07j(4),sab07h(4),sab07s(4)                                   
      dimension sab08j(4),sab08h(4),sab08s(4)                                   
      dimension sab09j(4),sab09h(4),sab09s(4)                                   
      dimension sab10j(4),sab10h(4),sab10s(4)                                   
      dimension sab11j(4),sab11h(4),sab11s(4)                                   
      dimension sab12j(4),sab12h(4),sab12s(4)                                   
      dimension sab13j(4),sab13h(4),sab13s(4)                                   
      dimension aif92(1992:2012),aif13(2013:2017),aif14(2014:2024)
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.08d0/                        
c aif14 calculated from ratio of top bracket thresholds.
      data aif14/1.0d0,1.016d0 ,1.02d0, 1.0285d0,1.05d0,1.0767d0,               
     & 1.097d0,1.113086d0,1.144d0,1.2314d0, 1.2978d0/ 
      data aif92/1.0525d0, 1.0845d0, 1.118d0, 1.147d0,                          
     & 1.1795d0, 1.212d0, 1.245d0,  1.266d0, 1.2895d0,                          
     & 1.3295d0, 1.373d0, 1.395d0,  1.427d0, 1.4595d0,                          
     & 1.505d0 , 1.564d0, 1.5995d0, 1.668d0,1.671d0,1.6955d0,
     & 1.7365d0/                                                                
c NE DOR, History of Nebraska Income Tax and Sales Tax Rates,
c p. 1. Annual rates and food credits through 1983 (cred below).
      data rate /.18d0,.16d0,.18d0,2*.15d0,.18d0,.2d0,.19d0,.2d0,.19d0/
c Separate multiplier for additional federal taxes from LB773.
      data arate/10*.0d0,3*.2205d0,.2401d0,2*.259d0,21*.296d0/                  
c Nebraska Personal Exemption Credit form 1040N page 2 in 2022                     
      data cred/3*20.d0, 3*28.d0,  21.d0, 9*.0d0,  65.d0, 2*69.d0,              
     &            72.d0,   86.d0,  88.d0,  89.d0,  91.d0,   94.d0,              
     &            97.d0,   99.d0, 101.d0, 103.d0, 106.d0,  111.d0,              
     &           113.d0,2*118.d0, 120.d0, 123.d0, 126.d0,  128.d0,              
     &           130.d0,  131.d0, 132.d0, 134.d0, 137.d0,  140.d0,              
     &           142.d0,  146.d0, 157.d0, 166.d0, 171d0/
c Standard deduction, single, joint and head of household. 2003 is
c LB596 (2003). 2004-2006 are indexed from 2002 prices and rounded
c up to $10. 2007-2017 (LB367) equal the federal amounts. From 2018
c see page 1 of the 2022 form.
      data st/
     3          4750d0, 7950d0,7000d0,
     4          4860d0, 8140d0,7160d0,
     5          4980d0, 8320d0,7330d0,
     6          5130d0, 8580d0,7560d0,
     7          5350d0,10700d0,7850d0,
     8          5450d0,10900d0,8000d0,
     9          5700d0,11400d0,8350d0,
     &          5700d0,11400d0,8400d0,
     1          5800d0,11600d0,8500d0,
     2          5950d0,11900d0,8700d0,
     3          6100d0,12200d0,8950d0,
     4          6200d0,12400d0,9100d0,
     5          6300d0,12600d0,9250d0,
     6          6300d0,12600d0,9300d0,
     7          6350d0,12700d0,9350d0,
     8          6750.d0,13500.d0, 9900.d0,                                      
     9          6900.d0,13800.d0,10100.d0,                                      
     &          7000.d0,14000.d0,10300.d0,                                      
     1          7100.d0,14200.d0,10450.d0,
     2          7350.d0,14700.d0,10750.d0,                                      
     3          7900d0,15800d0,11600d0,
     4          8350d0,16700d0,12250d0,
     5          8600d0,17200d0,12600d0/

c Each age 65 or blindness addition. 2003 is LB355 (2004). From 2018
c calculate from first difference of stdded with 1 or 0 boxes checked
      data addst/
     3          1150d0, 950d0,1150d0,
     4          1180d0, 980d0,1180d0,
     5          1210d0,1000d0,1210d0,
     6          1250d0,1030d0,1250d0,
     7          1300d0,1050d0,1300d0,
     8          1350d0,1050d0,1350d0,
     9          1400d0,1100d0,1400d0,
     &          1400d0,1100d0,1400d0,
     1          1450d0,1150d0,1450d0,
     2          1450d0,1150d0,1450d0,
     3          1500d0,1200d0,1500d0,
     4          1550d0,1200d0,1550d0,
     5          1550d0,1250d0,1550d0,
     6          1550d0,1250d0,1550d0,
     7          1550d0,1250d0,1550d0,
     8          1600.d0,1300.d0,1600.d0,                                        
     9          1600.d0,1300.d0,1600.d0,                                        
     &          1650.d0,1350.d0,1650.d0,                                        
     1          1650.d0,1350.d0,1650.d0,
     2          1700.d0,1400.d0,1700.d0,                                        
     3          1850d0,1500d0,1850d0,
     4          1950d0,1581d0,1950d0,
     5          2000d0,1600d0,2000d0/
                                                                           
c     the fractions below are multiplied by a primary rate, contained           
c       in the adj array                                                        
c     tab - for years 1988-1992                                                 
c     state taxes review  vol.49 No.50                                          
c           February 9, 1998                                                    
c                                                                               
      data tab87j/3000.d0,2.d0,28000.d0,3.15d0,45000.d0,5.d0,1.e20,             
     & 5.9d0/                                                                   
      data tab87m/1500.d0,2.d0,14000.d0,3.15d0,22500.d0,5.0d0,1.e20,            
     & 5.9d0/                                                                   
      data tab87s/1800.d0,2.d0,16800.d0,3.15d0,27000.d0,5.d0,1.e20,             
     & 5.9d0/                                                                   
      data tab87h/2500.d0,2.d0,23000.d0,3.15d0,38000.d0,5.d0,1.e20,             
     & 5.9d0/                                                                   
      data tab89j/3000.d0,2.d0,28000.d0,3.1d0,45000.d0,4.8d0,1.e20,             
     & 5.9d0/                                                                   
      data tab89m/1500.d0,2.d0,14000.d0,3.1d0,22500.d0,4.8d0,1.e20,             
     & 5.9d0/                                                                   
      data tab89s/1800.d0,2.d0,16800.d0,3.1d0,27000.d0,4.8d0,1.e20,             
     & 5.9d0/                                                                   
      data tab89h/2500.d0,2.d0,23000.d0,3.1d0,38000.d0,4.8d0,1.e20,             
     & 5.9d0/                                                                   
      data tab90j/3000.d0,2.2d0,28000.d0,3.36d0,45000.d0,5.21d0,                
     & 1.e20,6.41d0/                                                            
      data tab90m/1500.d0,2.2d0,14000.d0,3.36d0,22500.d0,5.21d0,                
     & 1.e20, 6.41d0/                                                           
      data tab90s/1800.d0,2.2d0,16800.d0,3.36d0,27000.d0,5.21d0,                
     & 1.e20, 6.41d0/                                                           
      data tab90h/2500.d0,2.2d0,23000.d0,3.36d0,38000.d0,5.21d0,                
     & 1.e20, 6.41d0/                                                           
      data tab91j/3000.d0,2.37d0,28000.d0,3.63d0,45000.d0,5.62d0,               
     & 1.e20, 6.92d0/                                                           
      data tab91m/1500.d0,2.37d0,14000.d0,3.63d0,22500.d0,5.62d0,               
     & 1.e20, 6.92d0/                                                           
      data tab91s/1800.d0,2.37d0,16800.d0,3.63d0,27000.d0,5.62d0,               
     & 1.e20, 6.92d0/                                                           
      data tab91h/2500.d0,2.37d0,23000.d0,3.63d0,38000.d0,5.62d0,               
     & 1.e20, 6.92d0/                                                           
      data tab93s/2400.d0,2.62d0,17000.d0,3.65d0,26500.d0,5.24d0,               
     & 1.e20, 6.99d0/                                                           
      data tab93j/4000.d0,2.62d0,30000.d0,3.65d0,46750.d0,5.24d0,               
     & 1.e20, 6.99d0/                                                           
c head of household 1993: $3,800-24,000 (NE DOR bracket history)
      data tab93h/3800.d0,2.62d0,24000.d0,3.65d0,35000.d0,5.24d0,               
     & 1.e20, 6.99d0/                                                           
      data tab98s/2400.d0,2.51d0,17000.d0,3.49d0,26500.d0,5.01d0,               
     & 1.e20, 6.68d0/                                                           
      data tab98j/4000.d0,2.51d0,30000.d0,3.49d0,46750.d0,5.01d0,               
     & 1.e20, 6.68d0/                                                           
      data tab98h/3800.d0,2.51d0,24000.d0,3.49d0,35000.d0,5.01d0,               
     & 1.e20, 6.68d0/                                                           
      data tab03s/2400.d0,2.56d0,17000.d0,3.57d0,26500.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab03j/4000.d0,2.56d0,30000.d0,3.57d0,46750.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab03h/3800.d0,2.56d0,24000.d0,3.57d0,35000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab06s/2400.d0,2.56d0,17500.d0,3.57d0,27000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab06j/4000.d0,2.56d0,31000.d0,3.57d0,50000.d0,5.12d0,               
     & 1.e20, 6.840d0/                                                          
      data tab06h/3800.d0,2.56d0,25000.d0,3.57d0,35000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab07s/2400.d0,2.56d0,17500.d0,3.57d0,27000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab07j/4800.d0,2.56d0,35000.d0,3.57d0,54000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab07h/4500.d0,2.56d0,28000.d0,3.57d0,40000.d0,5.12d0,               
     & 1.e20, 6.84d0/                                                           
      data tab13s/2400.d0,2.46d0,17500.d0,3.51d0,27000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
      data tab13j/4800.d0,2.46d0,35000.d0,3.51d0,54000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
      data tab13h/4500.d0,2.46d0,28000.d0,3.51d0,40000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
      data tab14s/3000.d0,2.46d0,18000.d0,3.51d0,29000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
      data tab14j/6000.d0,2.46d0,36000.d0,3.51d0,58000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
      data tab14h/5600.d0,2.46d0,28800.d0,3.51d0,43000.d0,5.01d0,               
     & 1.e20, 6.84d0/                                                           
c 77-2715.03(3) rounds each limit to $10. Single, joint, head, from
c NE DOR, History of Individual Income Tax Rates by Brackets.
      data brackets/
     & 3050,18280,29460, 6090,36570,58920, 5690,29260,43680, ! 2015
     & 3060,18370,29590, 6120,36730,59180, 5710,29390,43880, ! 2016
     & 3090,18510,29830, 6170,37030,59660, 5760,29620,44230, ! 2017
     & 3150,18880,30420, 6290,37770,60840, 5870,30210,45110, ! 2018
     & 3230,19330,31160, 6440,38680,62320, 6020,30940,46200, ! 2019
     & 3290,19700,31750, 6570,39410,63500, 6130,31530,47080, ! 2020
     & 3340,19990,32210, 6660,39990,64430, 6220,31990,47760, ! 2021
     & 9*0, ! 2022 keeps the indexed schedule
     & 3700,22170,35730, 7390,44350,71460, 6900,35480,52980/ ! 2023
      data tab24s/3900d0,2.46d0,23370d0,3.51d0,37670d0,5.01,
     & 1d20,5.84/
      data tab24j/7790d0,2.46d0,46760d0,3.51d0,75340d0,5.01d0,
     & 1d20,5.84d0/
      data tab24h/7270d0,2.46d0,37400d0,3.51d0,55850d0,5.01d0,
     & 1d20,5.84d0/

c https://ne-us.icalculator.com/income-tax-rates/2025.html
      dimension tab25s(2,4),tab25j(2,4),tab25h(2,4)
      data tab25s/4030,2.46d0,24120,3.51d0,38870,5.01d0,1d20,5.2d0/
      data tab25j/8040,2.46d0,48250,3.51d0,77730,5.01d0,1d20,5.2d0/
      data tab25h/7510,2.46d0,38590,3.51d0,57630,5.01d0,1d20,5.2d0/
       
c                                                                               
      data sab93s/108450.0d0,  132450.0d0,  278450.0d0,373450.0d0/              
      data sab93j/108450.0d0,  148450.0d0,  408450.0d0,575950.0d0/              
      data sab93h/108450.0d0,  146450.0d0,  348450.0d0,458450.0d0/              
c                                                                               
      data sab94s/111800.0d0,  135800.0d0,  281800.0d0,376800.0d0/              
      data sab94j/111800.0d0,  151800.0d0,  411800.0d0,579300.0d0/              
      data sab94h/111800.0d0,  149800.0d0,  351800.0d0,461800.0d0/              
c                                                                               
      data sab95s/114700.0d0,  138700.0d0,  284700.0d0,379700.0d0/              
      data sab95j/114700.0d0,  154700.0d0,  414700.0d0,582200.0d0/              
      data sab95h/114700.0d0,  152700.0d0,  354700.0d0,464700.0d0/              
c                                                                               
      data sab96s/117950.0d0,  141950.0d0,  287950.0d0,382950.0d0/              
      data sab96j/117950.0d0,  157950.0d0,  417950.0d0,585450.0d0/              
      data sab96h/117950.0d0,  155950.0d0,  357950.0d0,467950.0d0/              
c                                                                               
      data sab97s/121200.0d0,  145200.0d0,  291200.0d0,386200.0d0/              
      data sab97j/121200.0d0,  161200.0d0,  421200.0d0,588700.0d0/              
      data sab97h/121200.0d0,  159200.0d0,  361200.0d0,471200.0d0/              
c                                                                               
      data sab98s/124500.0d0,  148500.0d0,  294500.0d0,389500.0d0/              
      data sab98j/124500.0d0,  164500.0d0,  424500.0d0,592000.0d0/              
      data sab98h/124500.0d0,  162500.0d0,  364500.0d0,474500.0d0/              
c                                                                               
      data sab99s/126600.0d0,  150600.0d0,  296600.0d0,391600.0d0/              
      data sab99j/126600.0d0,  166600.0d0,  426600.0d0,594100.0d0/              
      data sab99h/126600.0d0,  164600.0d0,  366600.0d0,476600.0d0/              
c                                                                               
      data sab00s/128950.0d0,  152950.0d0,  298950.0d0,393950.0d0/              
      data sab00j/128950.0d0,  168950.0d0,  428950.0d0,596450.0d0/              
      data sab00h/128950.0d0,  166950.0d0,  368950.0d0,478950.0d0/              
c                                                                               
      data sab01s/132950.0d0,  156950.0d0,  302950.0d0,397950.0d0/              
      data sab01j/132950.0d0,  172950.0d0,  432950.0d0,600450.0d0/              
      data sab01h/132950.0d0,  170950.0d0,  372950.0d0,482950.0d0/              
c                                                                               
      data sab02s/137300.0d0,  161300.0d0,  307300.0d0,402300.0d0/              
      data sab02j/137300.0d0,  177300.0d0,  437300.0d0,604800.0d0/              
      data sab02h/137300.0d0,  175300.0d0,  377300.0d0,487300.0d0/              
c                                                                               
      data sab03s/139500.0d0,  163500.0d0,  309500.0d0,404500.0d0/              
      data sab03j/139500.0d0,  179500.0d0,  439500.0d0,607000.0d0/              
      data sab03h/139500.0d0,  177500.0d0,  379500.0d0,489500.0d0/              
c                                                                               
      data sab04s/142700.0d0,  166700.0d0,  312700.0d0,407700.0d0/              
      data sab04j/142700.0d0,  182700.0d0,  442700.0d0,610200.0d0/
      data sab04h/142700.0d0,  180700.0d0,  382700.0d0,492700.0d0/              
c                                                                               
      data sab05s/145950.0d0,  169950.0d0,  315950.0d0,410950.0d0/              
      data sab05j/145950.0d0,  185950.0d0,  445950.0d0,613450.0d0/              
      data sab05h/145950.0d0,  183950.0d0,  385950.0d0,495950.0d0/              
c                                                                               
      data sab06s/150500.0d0,  174500.0d0,  325500.0d0,420500.0d0/              
      data sab06j/150500.0d0,  190500.0d0,  460500.0d0,650500.0d0/              
      data sab06h/150500.0d0,  188500.0d0,  400500.0d0,500500.0d0/              
c                                                                               
      data sab07s/156400.0d0,  180400.0d0,  331400.0d0,426400.0d0/              
      data sab07j/156400.0d0,  204400.0d0,  506400.0d0,696400.0d0/              
      data sab07h/156400.0d0,  201400.0d0,  436400.0d0,556400.0d0/              
c                                                                               
      data sab08s/159950.0d0,  183950.0d0,  334950.0d0,429950.0d0/              
      data sab08j/159950.0d0,  207950.0d0,  509950.0d0,699950.0d0/              
      data sab08h/159950.0d0,  204950.0d0,  439950.0d0,559950.0d0/              
c                                                                               
      data sab09s/166800.0d0,  190800.0d0,  341800.0d0,436800.0d0/              
      data sab09j/166800.0d0,  214800.0d0,  516800.0d0,706800.0d0/              
      data sab09h/166800.0d0,  211800.0d0,  446800.0d0,566800.0d0/              
c                                                                               
      data sab10s/167100.0d0,  191100.0d0,  342100.0d0,437100.0d0/              
      data sab10j/167100.0d0,  215100.0d0,  517100.0d0,707100.0d0/              
      data sab10h/167100.0d0,  212100.0d0,  447100.0d0,567100.0d0/              
c                                                                               
      data sab11s/169550.0d0,  193550.0d0,  344550.0d0,439550.0d0/              
      data sab11j/169550.0d0,  217550.0d0,  519550.0d0,709550.0d0/              
      data sab11h/169550.0d0,  214550.0d0,  449550.0d0,569550.0d0/              
c                                                                               
      data sab12s/173650.0d0,  197650.0d0,  348650.0d0,443650.0d0/              
      data sab12j/173650.0d0,  221650.0d0,  523650.0d0,713650.0d0/              
      data sab12h/173650.0d0,  218650.0d0,  453650.0d0,573650.0d0/              
c                                                                               
      data sab13s/250000.0d0,  274000.0d0,  425000.0d0,520000.0d0/              
      data sab13j/300000.0d0,  348000.0d0,  650000.0d0,840000.0d0/              
      data sab13h/275000.0d0,  320000.0d0,  555000.0d0,675000.0d0/              
c Additional Tax Rate Schedule, 1040N booklets for 2014-17, p. 30.
c Start of the first band, then the end of each band.
      data add14s/
     & 254200d0,284200d0,434200d0,544200d0,
     & 258250d0,288750d0,441050d0,552850d0,
     & 259400d0,290000d0,443100d0,555300d0,
     & 261500d0,292400d0,446600d0,559800d0/
      data add14j/
     & 305050d0,365050d0,665050d0,885050d0,
     & 309900d0,370800d0,675600d0,899100d0,
     & 311300d0,372500d0,678600d0,903100d0,
     & 313800d0,375500d0,684100d0,910400d0/
      data add14h/
     & 279650d0,335650d0,567650d0,709650d0,
     & 284050d0,340950d0,576650d0,720850d0,
     & 285350d0,342450d0,579250d0,724150d0,
     & 287650d0,345250d0,583850d0,729950d0/
      data add14m/
     & 152525d0,182525d0,332525d0,442525d0,
     & 154950d0,185450d0,337750d0,449550d0,
     & 155650d0,186250d0,339350d0,451550d0,
     & 156900d0,187800d0,342000d0,455200d0/
c                                                                               
      data xmp/                                                                 
     &     1100.0d0, 1130.0d0, 1180.0d0,1230.0d0, 1290.0d0, 1360.0d0/           

      data ssax/
     5 43000.d0,58000.d0,1.d0,43000.d0,58000.d0,1.d0,
     7 43000.d0,58000.d0,1.d0,43000.d0,58000.d0,1.d0,
     9 43000.d0,58000.d0,1.d0,43820.d0,59100.d0,1.d0,
     1 44460.d0,59960.d0,1.d0,45790.d0,61760.d0,.4d0,
     3 49310d0,66510d0,.6d0/
c---------------------------------------                                        
      sabs(2,1) = 0.                                                            
      sabj(2,1) = 0.                                                            
      sabh(2,1) = 0.                                                            
      if(law.ge.1993.and.law.le.1996) then                                      
        sabs(2,2) =  .437                                                       
        sabs(2,3) =  .334                                                       
        sabs(2,4) =  .175                                                       
        sabj(2,2) =  .437                                                       
        sabj(2,3) =  .334                                                       
        sabj(2,4) =  .175                                                       
        sabh(2,2) =  .437                                                       
        sabh(2,3) =  .334                                                       
        sabh(2,4) =  .175                                                       
      else if (law.ge.1997.and.law.le.2002) then                                
        sabs(2,2) =  .417                                                       
        sabs(2,3) =  .319                                                       
        sabs(2,4) =  .167                                                       
        sabj(2,2) =  .417                                                       
        sabj(2,3) =  .319                                                       
        sabj(2,4) =  .167                                                       
        sabh(2,2) =  .417                                                       
        sabh(2,3) =  .319                                                       
        sabh(2,4) =  .167                                                       
      else if (law.ge.2003.and.law.le.2012) then                                
        sabs(2,2) =  .428                                                       
        sabs(2,3) =  .327                                                       
        sabs(2,4) =  .172                                                       
        sabj(2,2) =  .428                                                       
        sabj(2,3) =  .327                                                       
        sabj(2,4) =  .172                                                       
        sabh(2,2) =  .428                                                       
        sabh(2,3) =  .327                                                       
        sabh(2,4) =  .172                                                       
      else if (law.ge.2013) then                                                
        sabs(2,2) =  .438                                                       
        sabs(2,3) =  .333                                                       
        sabs(2,4) =  .183                                                       
        sabj(2,2) =  .438                                                       
        sabj(2,3) =  .333                                                       
        sabj(2,4) =  .183                                                       
        sabh(2,2) =  .438                                                       
        sabh(2,3) =  .333                                                       
        sabh(2,4) =  .183                                                       
      endif                                                                     
      if(law.eq.1993) then                                                      
        do 1993 j=1,4                                                           
          sabs(1,j)=sab93s(j)                                                   
          sabj(1,j)=sab93j(j)                                                   
          sabh(1,j)=sab93h(j)                                                   
 1993   continue                                                                
      endif                                                                     
      if(law.eq.1994) then                                                      
        do 1994 j=1,4                                                           
          sabs(1,j)=sab94s(j)                                                   
          sabj(1,j)=sab94j(j)                                                   
          sabh(1,j)=sab94h(j)                                                   
 1994   continue                                                                
      endif                                                                     
      if(law.eq.1995) then                                                      
        do 1995 j=1,4                                                           
          sabs(1,j)=sab95s(j)                                                   
          sabj(1,j)=sab95j(j)                                                   
          sabh(1,j)=sab95h(j)                                                   
 1995   continue                                                                
      endif                                                                     
      if(law.eq.1996) then                                                      
        do 1996 j=1,4                                                           
          sabs(1,j)=sab96s(j)                                                   
          sabj(1,j)=sab96j(j)                                                   
          sabh(1,j)=sab96h(j)                                                   
 1996   continue                                                                
      endif                                                                     
      if(law.eq.1997) then                                                      
        do 1997 j=1,4                                                           
          sabs(1,j)=sab97s(j)                                                   
          sabj(1,j)=sab97j(j)                                                   
          sabh(1,j)=sab97h(j)                                                   
 1997   continue                                                                
      endif                                                                     
      if(law.eq.1998) then                                                      
        do 1998 j=1,4                                                           
          sabs(1,j)=sab98s(j)                                                   
          sabj(1,j)=sab98j(j)                                                   
          sabh(1,j)=sab98h(j)                                                   
 1998   continue                                                                
      endif                                                                     
      if(law.eq.1999) then                                                      
        do 1999 j=1,4                                                           
          sabs(1,j)=sab99s(j)                                                   
          sabj(1,j)=sab99j(j)                                                   
          sabh(1,j)=sab99h(j)                                                   
 1999   continue                                                                
      endif                                                                     
      if(law.eq.2000) then                                                      
        do 2000 j=1,4                                                           
          sabs(1,j)=sab00s(j)                                                   
          sabj(1,j)=sab00j(j)                                                   
          sabh(1,j)=sab00h(j)                                                   
 2000   continue                                                                
      endif                                                                     
      if(law.eq.2001) then                                                      
        do 2001 j=1,4                                                           
          sabs(1,j)=sab01s(j)                                                   
          sabj(1,j)=sab01j(j)                                                   
          sabh(1,j)=sab01h(j)                                                   
 2001   continue                                                                
      endif                                                                     
      if(law.eq.2002) then                                                      
        do 2002 j=1,4                                                           
          sabs(1,j)=sab02s(j)                                                   
          sabj(1,j)=sab02j(j)                                                   
          sabh(1,j)=sab02h(j)                                                   
 2002   continue                                                                
      endif                                                                     
      if(law.eq.2003) then                                                      
        do 2003 j=1,4                                                           
          sabs(1,j)=sab03s(j)                                                   
          sabj(1,j)=sab03j(j)                                                   
          sabh(1,j)=sab03h(j)                                                   
 2003   continue                                                                
      endif                                                                     
      if(law.eq.2004) then                                                      
        do 2004 j=1,4                                                           
          sabs(1,j)=sab04s(j)                                                   
          sabj(1,j)=sab04j(j)                                                   
          sabh(1,j)=sab04h(j)                                                   
 2004   continue                                                                
      endif                                                                     
      if(law.eq.2005) then                                                      
        do 2005 j=1,4                                                           
          sabs(1,j)=sab05s(j)                                                   
          sabj(1,j)=sab05j(j)                                                   
          sabh(1,j)=sab05h(j)                                                   
 2005   continue                                                                
      endif                                                                     
      if(law.eq.2006) then                                                      
        do 2006 j=1,4                                                           
          sabs(1,j)=sab06s(j)                                                   
          sabj(1,j)=sab06j(j)                                                   
          sabh(1,j)=sab06h(j)                                                   
 2006   continue                                                                
      endif                                                                     
      if(law.eq.2007) then                                                      
        do 2007 j=1,4                                                           
          sabs(1,j)=sab07s(j)                                                   
          sabj(1,j)=sab07j(j)                                                   
          sabh(1,j)=sab07h(j)                                                   
 2007   continue                                                                
      endif                                                                     
      if(law.eq.2008) then                                                      
        do 2008 j=1,4                                                           
          sabs(1,j)=sab08s(j)                                                   
          sabj(1,j)=sab08j(j)                                                   
          sabh(1,j)=sab08h(j)                                                   
 2008   continue                                                                
      endif                                                                     
      if(law.eq.2009) then                                                      
        do 2009 j=1,4                                                           
          sabs(1,j)=sab09s(j)                                                   
          sabj(1,j)=sab09j(j)                                                   
          sabh(1,j)=sab09h(j)                                                   
 2009   continue                                                                
      endif                                                                     
      if(law.eq.2010) then                                                      
        do 2010 j=1,4                                                           
          sabs(1,j)=sab10s(j)                                                   
          sabj(1,j)=sab10j(j)                                                   
          sabh(1,j)=sab10h(j)                                                   
 2010   continue                                                                
      endif                                                                     
      if(law.eq.2011) then                                                      
        do 2011 j=1,4                                                           
          sabs(1,j)=sab11s(j)                                                   
          sabj(1,j)=sab11j(j)                                                   
          sabh(1,j)=sab11h(j)                                                   
 2011   continue                                                                
      endif                                                                     
c 2012 ---                                                                      
      if(law.eq.2012) then                                                      
        do 2012 j=1,4                                                           
          sabs(1,j)=sab12s(j)                                                   
          sabj(1,j)=sab12j(j)                                                   
          sabh(1,j)=sab12h(j)                                                   
2012   continue                                                                 
      endif                                                                     
c 2013+ ---                                                                     
      if(law.eq.2013) then
        do 2013 j=1,4                                                           
          sabs(1,j)=sab13s(j)*aif13(law)                                        
          sabj(1,j)=sab13j(j)*aif13(law)                                        
          sabh(1,j)=sab13h(j)*aif13(law)                                        
 2013   continue                                                                
      endif                                                                     

c-----------------------------------------------                                
      credit=0.                                                                 
      mst = int(d(2))                                                        
      rt = 0.                                                                   
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      if(in(law,2014,2017)) then
         do j=1,4
            sabs(1,j)=add14s(j,law)
            sabh(1,j)=add14h(j,law)
            sabj(1,j)=add14j(j,law)
c Separate returns use twice AGI and halve the resulting tax.
            if(sep.eq.2) sabj(1,j)=2*add14m(j,law)
         enddo
      endif
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012) phas92=100000.*aif92(law)/sep             
      if(law.eq.2013)
     & phas92 = aif13(law)*250000*filing(mstsurv(mst),1.,1.2,1.1,.6)
      if(in(law,2014,2017)) then
         phas92=filing(mstsurv(mst),real(add14s(1,law)),
     &          real(add14j(1,law)),real(add14h(1,law)),
     &          real(add14m(1,law)))
      endif
c tax before crdt                                    
      agidec=0d0                           
      if(law.le.1986) then                                                      
         fedtax=nebase(law,d,c)
c The bracket rate is the change in that base for another cent of
c wages, times the state's percentage.
         call wagegrid(d,fedby,3,step)
         do i=-1,3
            shares(i)=nebase(law,d,fedby(1,i))
         enddo
         statax=rate(law)*fedtax
         rt=rate(law)*sharerate(shares,step)
         tol=nebasetol(d,c)
      else                                                                      
c Option 36 supplies Nebraska additions to federal AGI (77-2716).
         agiadd=max(0d0,extnd(36))
         published=in(law,2015,2021).or.law.eq.2023
         fagi=c(2)
         if(published) fagi=cleanfagi(d,c)
         agi=fagi
c Exclude the CSV dividend marker at the 1987 bracket breaks
c and at zero federal taxable income through 1992.
         if(law.le.1992) then
            agi=cleanfagi(d,c)
            divinc=c(2)-agi
            tol=childtol(d,c,law,.false.,c(24)+c(3))
         endif
         agi=agi+agiadd
         if(law.ge.1988) agidec=agidec+d(22)                                        
c 77-2716(13), 2022-2023: AGI of the limit "or less". Compare whole
c cents. With option 88 compare whole dollars, as Form 1040N says,
c with an exact half rounded up.
         fullss=.false.
         if(in(law,2022,2023)) then
            sslimit=ssax(merge(2,1,mst.eq.2),law)
            fullss=.not.overcent(cleanfagi(d,c),sslimit)
            if(int(extnd(88)).ne.0)
     &         fullss=wdollar(cleanfagi(d,c),d).le.sslimit
         endif
c Test clean federal AGI once, in cents or form dollars.
         if(in(law,2015,2021).and.c(79).gt.0d0) then
            sslimit=ssax(1,law)
            if(mst.eq.2) sslimit=ssax(2,law)
c Remove both the marker and its share of taxable benefits.
            ssagi=fagiround(d,c,clean,benefit)
            agi=clean+agiadd
            if(.not.overcent(ssagi,sslimit)) then
               agidec=agidec+benefit
            else if(law.eq.2021) then
               agidec=agidec+.05d0*benefit
            endif
         endif
         agi=agi-agidec
         ssaded=0.d0                   
         if(in(law,2022,2023)) then
            if(fullss) then
               ssaded=c(79)
            else
               ssaded=c(79)*ssax(3,law)
            endif
         elseif(law.ge.2024) then
            ssaded=c(79)
         endif
         agi=agi-ssaded
c In 2023 the benefits subtracted above still hold the marker's
c effect. Restore their share here. The benefits of 2015-21 are
c clean already, and nefedcap adjusts its own copy.
         if(law.eq.2023.and.c(79).gt.0d0) then
            ssdec=agidec+ssaded-d(22)
            offset=c(2)-fagi-agimill(int(d(101)))/stflate(d)
            agi=agi+offset*(ssdec/c(79))
         endif
         if(law.eq.1987) then
c LB773 sec. 10. Only federal itemizers can claim Schedule A
c less the state and local income taxes actually deducted.
            xitded=c(24)
            if(int(extnd(49)).ne.50) xitded=max(0d0,xitded-d(50))
         else
c 77-2716.01(3), from 2018 (4), and 1040N line 8. All the state
c income tax in federal deductions comes off, even the part over a
c federal limit. An elected sales tax stays. Option 49 can keep the
c tax out of the federal deductions.
            sttax=d(50)
            if(c(208).gt.0d0.or.int(extnd(49)).eq.50) sttax=0d0
c Through 2005 only the amount deducted on the federal return
c comes off (LB1234, 1988, and LB300, 1991).
            if(law.le.2005) sttax=min(sttax,c(215))
            xitded=max(0d0,c(24)-sttax)*c(26)
         endif
c Use joint rates for survivors after testing their own SS limit.
c LB773 (1987) sec. 8 takes the federal schedules. Since LB240
c (1993) sec. 3 each federal filing status has one schedule, and
c the 2010-2017 booklets give survivors the joint column.
         if(law.ge.1988.and.mstsurv(mst).eq.5) mst=2
         nfile = int(filing(mst,1.,2.,3.,2.))
         nblind = int(d(09)+d(10))                                         
         if(law.eq.1987) then
c LB773 sec. 10(2) uses filing status alone, including for
c aged and dependent filers. Follow law87 for surviving spouses.
            if(isexe.and.mst.eq.4) then
               if(x(4).eq.5d0) mst=2
            endif
            stded=filing(mst,2530.,3740.,2530.,1870.)
         else
c 77-2716.01, Form 1040N lines 6 and 10. The property and vehicle
c taxes on federal Schedule L don't count. Federal itemizers get
c the greater of the standard and itemized amounts. The itemized
c trial clears c(3), so take the federal amount, with age and
c blindness and any dependent limit, from c(244). Federal years
c without it leave c(3) whole.
            stded=c(3)-c(242)-c(243)
            if((c(26).gt.0d0.or.c(3).le.0d0).and.c(244).gt.0d0)
     &         stded=c(244)
c From 2003 the law allows the smaller of the federal amount and
c the state's own. From 2018 only a dependent's federal amount is
c smaller, except with option 79.
            if(law.ge.2003) then
               own=st(nfile,law)/sep+addst(nfile,law)*nblind
               stded=min(stded,own)
               if(law.ge.2018.and.d(105).le.0d0) stded=own
            endif
         endif
c  std deduction phaseout see instructions p.10,1993                            
c  state inc tax refunds                                                        
c  deduc,state&loc tax flag itmzd                                               
c  zero bracket amt                                                             
c  Neb. LB 968 (2006) secs. 11, 17 repealed both cuts from 2006.
         if(law.ge.1993.and.law.le.2005) then
            diff=max(0.0d0,c(2)-phas92)                                     
            stded=max(0.0d0,stded-.1*diff)
c 77-2716.03(3)-(4). Start from the federal amount before the
c federal cut, without state income tax. Medical costs, casualty
c and gambling losses and investment interest are protected.
            if(diff.gt.0d0.or.c(34).gt.0d0) then
               sttax=min(d(50),c(215))
c Elected sales tax isn't an income tax.
               if(c(208).gt.0d0.or.c(215).gt.c(217)) sttax=0d0
               prot=c(20)+c(236)
               if(in(int(d(101)),1991,2017)) prot=c(30)-c(35)
               dis=max(0d0,c(30)-prot-sttax)
               gifts=min(c(23),dis)
               if(law.ge.1995) then
c LB 300 (1995) sec. 1. Gifts stay in full.
                  dis=dis-gifts
                  xitded=prot+gifts+max(.2d0*dis,dis-.1d0*diff)
               else
c LB 240 (1993) sec. 6. Gifts are in the base, but their share
c loses $1 for every $33 1/3 of excess instead of every $10.
                  cut=0d0
                  if(dis.gt.0d0)
     &               cut=(.1d0*(dis-gifts)+.03d0*gifts)/dis*diff
                  xitded=prot+max(.2d0*dis,dis-cut)
               endif
               xitded=xitded*c(26)
            endif
         endif
         deduc=stded
         if(int(c(26)).eq.1) deduc=max(xitded,stded)
         exemp = 0.                                                              
         if(law.ge.1987.and.law.le.1992) exemp = c(68)*xmp(law)
         taxinc=max(0.0d0,agi - exemp - deduc)
c The additional tax tests income in cents in both modes. Round
c before doubling a separate filer's income. Taxable income stays
c unrounded: a rounded one distorts the marginal rate.
c The amount of the additional tax stays unrounded too.
         aagi=fagi
         if(published) then
            fagi=wcent(fagi,d)
         endif
         if(law.le.1992) then                                                    
         if(law.eq.1987.or.law.eq.1988) then                                  
             do 2987 i=1,4                                                      
             do 1987 j=1,2                                                      
             tabs(j,i)=tab87s(j,i)                                              
             tabm(j,i)=tab87m(j,i)                                              
             tabj(j,i)=tab87j(j,i)                                              
             tabh(j,i)=tab87h(j,i)                                              
 1987        continue                                                           
 2987        continue                                                           
         endif                                                                 
         if (law.eq.1989) then                                                 
             do 2989 i=1,4                                                      
             do 1989 j=1,2                                                      
             tabs(j,i)=tab89s(j,i)                                              
             tabm(j,i)=tab89m(j,i)                                              
             tabj(j,i)=tab89j(j,i)                                              
             tabh(j,i)=tab89h(j,i)                                              
 1989        continue                                                           
 2989        continue                                                           
         endif                                                                 
         if (law.eq.1990) then                                                 
             do 2990 i=1,4                                                      
             do 1990 j=1,2                                                      
             tabs(j,i)=tab90s(j,i)                                              
             tabm(j,i)=tab90m(j,i)                                              
             tabj(j,i)=tab90j(j,i)                                              
             tabh(j,i)=tab90h(j,i)                                              
 1990        continue                                                           
 2990        continue                                                           
         endif                                                                 
         if (law.eq.1991.or.law.eq.1992) then                                  
             do 2991 i=1,4                                                      
             do 1991 j=1,2                                                      
             tabs(j,i)=tab91s(j,i)                                              
             tabm(j,i)=tab91m(j,i)                                              
             tabj(j,i)=tab91j(j,i)                                              
             tabh(j,i)=tab91h(j,i)                                              
 1991        continue                                                           
 2991        continue                                                           
         endif                                                                 
         if(mst.eq.1) then
            call look(tabs,taxinc,4,n,statax,1d0,0d0,rt,d)
         else if(mst.eq.2) then
            call look(tabj,taxinc,4,n,statax,1d0,0d0,rt,d)
         else if(mst.eq.3.or.mst.eq.6) then
            call look(tabm,taxinc,4,n,statax,1d0,0d0,rt,d)
         else if(mst.eq.4.or.mst.eq.5.or.mst.eq.7) then
            call look(tabh,taxinc,4,n,statax,1d0,0d0,rt,d)
         endif
c LB773 sec. 8(2)(e). Round the base in column C, not the tax
c on the excess. Only the 3.15% band adds fractional dollars.
         if(law.eq.1987) then
            brk2=filing(mst,tabs(1,2),tabj(1,2),tabh(1,2),
     &                  tabm(1,2))
            if(taxinc.gt.brk2+tol) then
               brk1=filing(mst,tabs(1,1),tabj(1,1),tabh(1,1),
     &                     tabm(1,1))
               base=(brk2-brk1)*tabs(2,2)/100d0
               statax=statax+(anint(base)-base)
            endif
         endif                                                                 
      else                                                                    
c 1993+	                                                                        
          dagi=fagi
          if(law.ge.1993.and.law.le.1996) then                                  
             do 11 i=1,4                                                        
             do 1 j=1,2                                                         
              tabs(j,i) = tab93s(j,i)                                           
              tabj(j,i) = tab93j(j,i)                                           
              tabh(j,i) = tab93h(j,i)                                           
1            continue                                                           
11           continue                                                           
          else if(law.ge.1997.and.law.le.2002) then                             
             do 21 i=1,4                                                        
             do 2 j=1,2                                                         
              tabs(j,i) = tab98s(j,i)                                           
              tabj(j,i) = tab98j(j,i)                                           
              tabh(j,i) = tab98h(j,i)                                           
2            continue                                                           
21           continue                                                           
          else if(law.ge.2003.and.law.le.2005) then                             
             do 31 i=1,4                                                        
             do 3 j=1,2                                                         
              tabs(j,i) = tab03s(j,i)                                           
              tabj(j,i) = tab03j(j,i)                                           
              tabh(j,i) = tab03h(j,i)                                           
3            continue                                                           
31           continue                                                           
          else if(law.eq.2006) then                                             
             do 41 i=1,4                                                        
             do 4 j=1,2                                                         
              tabs(j,i) = tab06s(j,i)                                           
              tabj(j,i) = tab06j(j,i)                                           
              tabh(j,i) = tab06h(j,i)                                           
4            continue                                                           
41           continue                                                           
          else if(law.ge.2007.and.law.le.2012) then                             
             do 51 i=1,4                                                        
             do 5 j=1,2                                                         
              tabs(j,i) = tab07s(j,i)                                           
              tabj(j,i) = tab07j(j,i)                                           
              tabh(j,i) = tab07h(j,i)                                           
5            continue                                                           
51           continue                                                           
          else if(law.eq.2013) then                                             
             do 61 i=1,4                                                        
             do 6 j=1,2                                                         
              tabs(j,i) = tab13s(j,i)                                           
              tabj(j,i) = tab13j(j,i)                                           
              tabh(j,i) = tab13h(j,i)                                           
6            continue                                                           
61           continue                                                           
          else if(in(law,2014,2023)) then                                             
             tabs=tab14s
             tabj=tab14j
             tabh=tab14h
             if(law.eq.2014.or.law.eq.2022) then
                tabs(1,:)=tab14s(1,:)*aif14(law)
                tabj(1,:)=tab14j(1,:)*aif14(law)
                tabh(1,:)=tab14h(1,:)*aif14(law)
             else
                tabs(1,1:3)=brackets(:,1,law)
                tabj(1,1:3)=brackets(:,2,law)
                tabh(1,1:3)=brackets(:,3,law)
c Separate filers have the single limits. The tax below is half the
c tax on twice their income. Half the joint limits can be $10 off.
                if(sep.eq.2) tabj(1,1:3)=2*brackets(:,1,law)
             endif
             if(law.eq.2023) then
                tabs(2,4)=6.64d0
                tabj(2,4)=6.64d0
                tabh(2,4)=6.64d0
             endif
          elseif(law.ge.2024) then 
              tabs=tab24s
              tabj=tab24j
              tabh=tab24h
          endif                                                                 
c 77-2716.03, now subsection (2). The additional tax takes back the
c lower brackets on 10% of the income over the threshold. With less
c taxable income than that, the top rate applies to all of it (1040N
c special instructions).
          if(mst.eq.1) then                                                     
            call look(tabs,taxinc,4,n,statax,1d0,0d0,rt,d)
            if(law.le.2017) then                                                
             if(dagi.gt.phas92) then                                            
              if(taxinc.ge..1d0*(fagi-phas92)) then
               if(dagi.le.sabs(1,4)) then                                      
                  call look(sabs,aagi,4,n,surtx,1d0,0d0,surrt,d)        
                  statax=statax+surtx                                           
               else                                                             
                  surtx = (sabs(1,4)-sabs(1,3))*sabs(2,4)/100+                  
     &                  (sabs(1,3)-sabs(1,2))*sabs(2,3)/100+                    
     &                  (sabs(1,2)-sabs(1,1))*sabs(2,2)/100                     
                  statax=statax+surtx                                           
               endif                                                            
              else                                                              
               rt=tabs(2,4)/100d0
               statax=rt*taxinc
              endif                                                             
             endif                                                              
            endif                                                               
          else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then                        
            if(mst.ne.2) then                                                   
              taxy=taxinc*2                                                     
              dagi=fagi*2
              aagi=aagi*2
              call look(tabj,taxy,4,n,stax,1d0,0.0d0,rt,d)                 
              statax = stax/2                                                   
              if(law.le.2017) then                                              
               if(dagi.gt.phas92) then                                          
                if(taxinc.ge..1d0*(fagi-phas92)) then
                 if(dagi.le.sabj(1,4)) then                                     
                  call look(sabj,aagi,4,n,surtx,1d0,0d0,surrt,d)        
                  statax=statax+surtx/2                                         
                 else                                                           
                  surtx = (sabj(1,4)-sabj(1,3))*sabj(2,4)/100+                  
     &                  (sabj(1,3)-sabj(1,2))*sabj(2,3)/100+                    
     &                  (sabj(1,2)-sabj(1,1))*sabj(2,2)/100                     
                  statax=statax+surtx/2                                         
                 endif                                                          
                else                                                            
                 rt=tabj(2,4)/100d0
                 statax=rt*taxinc
                endif                                                           
               endif                                                            
              endif                                                             
            else                                                                
              call look(tabj,taxinc,4,n,statax,1d0,0.0d0,rt,d)             
              if(law.le.2017) then                                              
               if(dagi.gt.phas92) then                                          
                if(taxinc.ge..1d0*(fagi-phas92)) then
                 if(dagi.le.sabj(1,4)) then                                     
                  call look(sabj,aagi,4,n,surtx,1d0,0.0d0,surrt,d)        
                  statax=statax+surtx                                           
                 else                                                           
                  surtx = (sabj(1,4)-sabj(1,3))*sabj(2,4)/100+                  
     &                  (sabj(1,3)-sabj(1,2))*sabj(2,3)/100+                    
     &                  (sabj(1,2)-sabj(1,1))*sabj(2,2)/100                     
                  statax=statax+surtx                                           
                 endif                                                          
                else                                                            
                 rt=tabj(2,4)/100d0
                 statax=rt*taxinc
                endif                                                           
               endif                                                            
              endif                                                             
            endif                                                               
          else                                                                  
c hoh                                                                           
            call look(tabh,taxinc,4,n,statax,1d0,0d0,rt,d)               
                                                                                
            if(law.le.2017) then                                                
             if(dagi.gt.phas92) then                                            
               if(taxinc.ge..1d0*(fagi-phas92)) then
                if(dagi.le.sabh(1,4)) then                                      
                 call look(sabh,aagi,4,n,surtx,1d0,0.0d0,surrt,d)         
                 statax=statax+surtx                                            
                else                                                            
                 surtx = (sabh(1,4)-sabh(1,3))*sabh(2,4)/100+                   
     &                  (sabh(1,3)-sabh(1,2))*sabh(2,3)/100+                    
     &                  (sabh(1,2)-sabh(1,1))*sabh(2,2)/100                     
                 statax=statax+surtx                                            
                endif                                                           
               else                                                             
                rt=tabh(2,4)/100d0
                statax=rt*taxinc
               endif                                                            
             endif                                                              
            endif                                                               
          endif                                                                 
        endif                                                                   
      endif      
      taxbc=statax
c Nebraska Personal Exemption Credit                                                      
      stxcr = 0.                                                                
      if(law.le.1986) then
c LB30 (1977), LB197 (1981), LB17 (1983) sec. 3. Refundable
c per resident, excluding extra age and blindness exemptions.
         gcred=cred(law)*(d(7)+d(8))
      elseif(law.le.1992) then
        stxcr=cred(law)*(d(7)+d(8))                                       
      elseif(law.ge.1993) then                                                  
        if(law.eq.1993)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,54000.,90000.,                   
     &   75000.,45000.))                                                        
        if (law.eq.1994)                                                        
     &   agdiff=max(0.0d0,c(2)-filing(mst,56000.,93000.,                   
     &  78000.,46500.))                                                         
        if (law.eq.1995)                                                        
     &   agdiff=max(0.0d0,c(2)-filing(mst,58000.,96000.,                   
     &   80000.,48000.))                                                        
        if (law.eq.1996)                                                        
     &   agdiff=max(0.0d0,c(2)-filing(mst,59000.,98000.,                   
     &   82000.,49000.))                                                        
        if(law.eq.1997)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,61000.,101000.,                  
     &   84000.,50500.))                                                        
        if(law.eq.1998)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,62000.,104000.,                  
     &   87000.,52000.))                                                        
        if(law.eq.1999)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,64000.,106000.,                  
     &   88000.,53000.))                                                        
        if(law.eq.2000)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,65000.,107000.,                  
     &   90000.,53500.))                                                        
        if(law.eq.2001)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,67000.,111000.,                  
     &   92000.,55500.))                                                        
        if(law.eq.2002)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,69000.,114000.,                  
     &   95000.,57000.))                                                        
        if(law.eq.2003)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,70000.,116000.,                  
     &   97000.,58000.))                                                        
        if(law.eq.2004)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,72000.,119000.,                  
     &   99000.,59500.))                                                        
        if(law.eq.2005)                                                         
     &   agdiff=max(0.0d0,c(2)-filing(mst,73000.,122000.,                  
     &  101000.,61000.))                                                        
c Personal Exemption credit for 2006 will no longer be phased out               
c at higher incomes                                                             
        if(law.ge.2006) agdiff = 0.                                             
c 77-2716.01(1), LB240 (1993) sec. 5. $5 for each $5,000 over the
c limit "or portion thereof". Separate filers have half the joint
c limit, but the same $5,000. Option 88 counts a started step.
        fedagi=cleanfagi(d,c)
        if(int(extnd(88)).eq.1) fedagi=wcent(fedagi,d)
c An income up to the limit has no step. Rounded up, it can only
c reach the limit itself.
        steps=0d0
        if(agdiff.gt.0d0)
     &     steps=phaseunits(agdiff-(c(2)-fedagi),0d0,5000d0,.005d0)
        xcred=max(0.0d0,cred(law)-5*steps)
        stxcr=xcred*c(68)                                                  
      endif

c elderly credit                                                                
      ocred=0.                                                                  
      if(in(law,1981,1986)) then
c LB197 sec. 1, LB372 sec. 15. Fifty percent of the federal credit
c allowed under IRC 37/22 (Schedule R after Form 1040 care credit).
        ocred=.5d0*c(240)
      elseif(in(law,1987,1988)) then
        ocred=c(54)*.5                                                     
      else if(law.ge.1989) then                                                 
        ocred=c(54)                                                        
      endif                     
c res energy credit                                                             
      ecred=0.                                                                  
      if(law.ge.1982.and.law.le.1987)ecred=d(38)                             
c non-refundable credits                                                        
      credit=stxcr+ecred+ocred

c child care credit nonrefundable until 1998                                    
      chcr=0.                                                                   
      chcref = 0.                                                               
      if(law.ge.1989) chcr=.25*c(53)                                       

c Form 2441N lines 7-11 and 77-2715.07(2), from LB1028 (1998).
c Test the same federal AGI for the refundable credit ($29,000 or
c less) and the switch to the nonrefundable credit.
      refund=.false.
      if(in(law,1998,2023)) then
         careagi=cleanfagi(d,c)
c The 1040N booklets from 2010 take whole dollars, a half up.
c Those for 1998-2009 weren't found, so use whole cents.
         if(int(extnd(88)).ne.0.and.law.ge.2010) then
            careagi=wdollar(careagi,d)
         else
            careagi=wcent(careagi,d)
         endif
         refund=careagi.le.29000d0
         tol=childtol(d,c,law,.false.,0d0)
c Option 88 steps both percentages. Otherwise interpolate.
         units=phaseunits(careagi,22000d0,1000d0,tol)
         frac2=(100d0-10d0*units)/100d0
         if(refund) then
c c(204) keeps federal eligibility and expenses under options
c 49 and 79. Apply option 57 before the federal tax limit.
            fedyr=int(d(101))
            frac1=cdccrate(fedyr,careagi,tol)
            if(fedyr.le.1981) frac1=.2d0
            fedcare=frac1*c(204)
            if(fedyr.ge.1987)
     &         fedcare=fedcare*max(0d0,1d0-extnd(57))
            chcref=fedcare*frac2
         endif
      elseif(law.ge.2024) then
         numelig=ndeplt(6,d)
         if(mst.eq.2) then 
            earnmin=min(c(205),c(206))
         else
            earnmin=c(205)
         endif
c cdcc should not be limited by the credit limit worksheet
         cdcc=min(d(64),numelig*2000d0,earnmin)
         if(agi.lt.povertf(law,int(c(68)))) then
            chcref=min(cdcc,2000d0*numelig) 
         elseif(agi.le.150000d0.and.d(64).ge.2999d0*numelig) then
            if(extnd(30).eq.0) chcref=min(cdcc,2000d0*numelig)
         else
            chcref=0
         endif
         exc1=max(0d0,agi-15000d0)
         frac1=max(.28d0,.35d0-.01*exc1/2000d0)
         exc2=max(0d0,agi-22000d0)
         frac2=frac1*max(.3d0,1d0-.1*exc2/1000d0)
         chcref=frac2*chcref
      endif                                                                     
      if(.not.refund) credit=credit+chcr



c no change 2/13/91                                                             
c some credits can not exceed state tax, other can                              
c Alternative Minimum Tax Eliminated 2014+                                      
      amt = 0.                                                                  
c 1040N line 16, section 77-2715(2)(a). For the 2001 dependent
c worksheet use Nebraska taxable income without the dividend mill.
      if(law.eq.2001.and.d(101).eq.2001d0.and.d(105).gt.0d0) then
         fedti=max(0d0,taxinc-(c(2)-cleanfagi(d,c)))
         amt=arate(law)*
     &      (neminimum(d,c,fedti,agiadd,deduc.le.stded)+d(42))
      elseif(law.le.2013) then
         amt=arate(law)*(c(70)+d(42))
      endif
      statax=statax+amt
      statax=max(statax-credit,0.0d0)
c 2006 a Nebraska Earned Income Credit - refundable                             
      earncr = 0.                                                               
      if(law.eq.2006) earncr = .08*c(59)                                   
      if(law.ge.2007) earncr = .1*c(59)
      if(law.le.1986) then
         statax=statax-gcred
         if(statax.lt.0d0.and.statax.gt.-2d0+rate(law)*tol) statax=0d0
         credit=taxbc-statax
      elseif(law.le.1992) then
c LB773 sec. 5. Exempt only at zero federal liability. The
c dividend marker alone can put c(29) and c(137) above zero.
         if(agiadd.lt.5000d0.and.(c(137).le.0d0.or.
     &      (c(137).eq.c(28).and.c(29).le.divinc+tol))) statax=0d0
      else
         call nefedcap(d,c,law,agiadd,agidec+ssaded,statax)
      endif
      statax=statax - chcref 
      credit = credit + earncr + chcref  
c only for comparison -- should be the last line before return                  
      if(chcref.gt.0) chcr = chcref    
      statax=statax-earncr
      
      return                                                                    
      end                                                                       

      double precision function neminimum(d,c,ti,agiadd,std)
c Federal minimum tax worked out again on Nebraska income. Revenue
c rulings 22-97-1 to 22-13-2 give the lines of Form 6251. The
c regular tax is the federal tax on Nebraska taxable income ti. A
c filer with Nebraska's standard deduction starts from Nebraska
c AGI. The rulings don't name one who itemized on the federal
c return: count no more than the federal minimum tax there.
c The booklets ask for this only if there is a federal minimum tax.
      implicit double precision(a-h,o-z)
      logical std,isexe,agevars,depvars,ispuf,waspuf
      dimension d(255),c(255),fd(255),saved(255)
      common/newshr/fed(255)
      common/cficachg/foasdi,femtx
      common/fedctc/ctcred
      save /fedctc/
      common/neincome/ownti
      common/psubr/ dummy(13),extnd(0:100)
      common/comexe/isexe,agevars,depvars,ispuf
      neminimum=c(70)
      ifed=int(d(101))
      if(c(70).le.0d0) return
      fd=d
c Neither side takes a foreign tax credit.
      fd(34)=0d0
      fd(163)=0d0
      if(std) fd(4)=-2d0
      waspuf=ispuf
      if(.not.ispuf) then
         fd(12)=fd(12)-.001d0
         if(extnd(86).le.0d0.or.d(176).eq.d(12)) fd(176)=fd(12)
         ispuf=.true.
      endif
      saved=fed
      savectc=ctcred
      soasdi=foasdi
      semtx=femtx
      adj=extnd(68)
      extnd(68)=adj+agiadd
      ownti=ti
      call nlaw_salt(fd,ifed,c(208))
      neminimum=fed(70)
      if(std.and.c(26).gt.0d0) neminimum=min(neminimum,c(70))
      ownti=-1d0
      extnd(68)=adj
      fed=saved
      ctcred=savectc
      foasdi=soasdi
      femtx=semtx
      ispuf=waspuf
      end

      block data neincomes
      implicit double precision(a-h,o-z)
      common/neincome/ownti
      data ownti/-1d0/
      end

      double precision function nebase(law,d,c)
c Federal tax that Nebraska took a share of through 1986.
c Sec. 77-2715(1), 1983 Form 1040N lines 15-16. Use the elected
c federal tax before credits. c(77) can undo income averaging,
c maximum tax on earnings or the alternative tax on gains.
      implicit double precision(a-h,o-z)
      logical in,uses79
      integer fedyr
      double precision nebasetol
      dimension d(255),c(255)
c Form 6251, 1979-81. Tax before credits.
      gross79(a)=.10d0*(max(0d0,a-20000d0/sep)
     &                 +max(0d0,a-60000d0/sep))
     &          +.05d0*max(0d0,a-100000d0/sep)
      sep=1d0
      if(int(d(2)).eq.3.or.int(d(2)).eq.6) sep=2d0
      fedtax=c(52)
c Option 79 shifts state law only. Other federal routines use
c the saved law79 slots for different amounts.
      fedyr=int(d(101))
      uses79=in(fedyr,1977,1986)
      tol=nebasetol(d,c)
c Reverse only the 1981 rate reduction from IRC 6428 (saved in c(143)).
      if(uses79.and.fedyr.eq.1981) fedtax=fedtax+c(143)
c IRC 56(b), 58(h). No prior income to absorb a loss. Only
c preferences above the shortfall in unfloored taxable income
c can benefit this return. Form 4625 lines 1a, 1k and 8-16.
      if(law.le.1978) then
         offset=max(10000d0/sep,.5d0*fedtax)
         base=c(2)-c(83)-c(80)-c(3)
         prefs=c(35)+c(7)+min(0d0,base)
         if(prefs.gt.offset+tol) fedtax=fedtax+.15d0*(prefs-offset)
      else
c RR 22-10-4 p. 2. With no sec. 77-2716 adjustments, compare
c tentative minimum tax with pre-credit regular plus add-on.
c c(70) is net of credits. law79 saves gross tax in c(146).
         fedtax=fedtax+c(63)
         if(uses79) then
            tentative=c(146)
c Recompute 1979-82 AMT bands with full state tolerance for ties.
            if(in(fedyr,1979,1981).and.c(142).gt.0d0) then
               amti=c(69)
               tentative=gross79(amti)
c ERTA sec. 102 and PL 97-448 sec. 101(aa). A binding
c ceiling limits the gain to AMTI.
               if(fedyr.eq.1981.and.c(7).gt.0d0) then
                  gain=c(7)/.6d0
                  ceiling=gross79(amti-gain)+.2d0*min(gain,amti)
                  if(ceiling.le.tentative+tol)
     &               tentative=min(ceiling,tentative)
               endif
            endif
            if(tentative.gt.fedtax+tol) fedtax=tentative
         else
            tentative=c(52)-c(58)+c(63)+c(70)
            if(c(70).gt.0d0.and.tentative.gt.fedtax+tol)
     &         fedtax=tentative
         endif
      endif
c LB273 (1985) secs. 49, 71. Form 1040N line 6 includes IRA tax.
      if(law.ge.1985) fedtax=fedtax+d(42)
      nebase=fedtax
      end

      double precision function nebasetol(d,c)
c Roundoff in that base. From the full federal input scale, in case
c large inputs cancel.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical in
      if(in(int(d(101)),1977,1986)) then
         scale=c(166)+abs(c(169))+abs(c(24))+abs(c(80))+abs(c(83))
     &       +abs(c(3))+abs(c(7))+abs(c(35))+abs(c(69))
      else
         scale=abs(c(2))+abs(c(24))+abs(c(52))+abs(c(70))
      endif
      nebasetol=64d0*epsilon(1d0)*max(scale,1d0)
      end
