      subroutine artax77(d,c,statax,law,spec65,giveup,lone)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2022,las=1)
      logical in
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      logical mfsep
      dimension tab(2,6),tab99(5),tab00(5),tab01(5),tab02(5),                   
     &tab03(5),tab04(5),tab05(5),tab06(5),tab07(5),tab08(5),                    
     &tab09(5),tab10(5),tab11(5),tab12(5),tab13(5),tab14(5),
     &tab15t(3,6),tab16t(3,12),tbase(2,6)
      dimension tab17t(12,3),tab18t(12,3),tab19t(12,3),tab20t(12,3),            
     &tab21t(12,3),tab22t(6,3),ylow(4,0:2,2,2021:2022)
      dimension tabst1(2,10),tabst2(2,12),std(1998:2022)
      dimension actend(5,2008:2020)
      dimension tabend(5,2007:2020),top98(3),tax98(0:42,3)
      dimension aif92(1992:2016),pcr(1987:2022),pcrcg(1999:last)                
      integer sep
      logical spec65,giveup,widow,older,nonp,early,keep
      logical aritems
      double precision lossh,lossw,lossb
      dimension pay(2),tot(2)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
c raw is the CSV input. uisplit: each spouse's unemployment pay.
      common/dindiv/raw(255)
      common/uisplitc/uisplit
      common/arincc/arinc
      logical uisplit,aidends
      dimension addcr(3,2022:2022)
      dimension tlo21j1(1:43)
      data tlo21j1 /
     &       0.d0, 70.d0, 80.d0, 91.d0,101.d0,112.d0,122.d0,132.d0,
     &     143.d0,153.d0,164.d0,174.d0,184.d0,195.d0,205.d0,216.d0,
     &     226.d0,236.d0,247.d0,257.d0,268.d0,278.d0,288.d0,299.d0,
     &     309.d0,320.d0,330.d0,340.d0,351.d0,361.d0,372.d0,382.d0,
     &     392.d0,403.d0,413.d0,424.d0,434.d0,444.d0,455.d0,465.d0,
     &     476.d0,486.d0,999.d9 /   
      dimension tlo21j2(1:60)
      data tlo21j2 /
     &       0.d0,100.d0,110.d0,120.d0,131.d0,141.d0,152.d0,162.d0,
     &     172.d0,183.d0,193.d0,204.d0,214.d0,224.d0,235.d0,245.d0,
     &     256.d0,453.d0,465.d0,477.d0,489.d0,501.d0,513.d0,525.d0,
     &     537.d0,549.d0,561.d0,573.d0,585.d0,597.d0,609.d0,621.d0,
     &     633.d0,645.d0,657.d0,669.d0,681.d0,693.d0,705.d0,717.d0,
     &     729.d0,741.d0,753.d0,765.d0,777.d0,789.d0,801.d0,813.d0,
     &     825.d0,837.d0,849.d0,861.d0,873.d0,885.d0,897.d0,909.d0,
     &     921.d0,933.d0,945.d0,999.d9 /
      dimension tlo21h1(1:43)
      data tlo21h1 /
     &       0.d0, 62.d0, 71.d0, 81.d0, 90.d0, 99.d0,109.d0,118.d0,
     &     128.d0,137.d0,146.d0,156.d0,165.d0,175.d0,184.d0,193.d0,
     &     203.d0,212.d0,222.d0,231.d0,240.d0,250.d0,259.d0,269.d0,
     &     278.d0,287.d0,297.d0,306.d0,316.d0,325.d0,334.d0,344.d0,
     &     353.d0,363.d0,372.d0,381.d0,391.d0,400.d0,410.d0,419.d0,
     &     428.d0,438.d0,999.d9 /
      dimension tlo21h2(1:41)
      data tlo21h2 /
     &       0.d0, 86.d0, 99.d0,111.d0,123.d0,136.d0,148.d0,161.d0,
     &     173.d0,185.d0,198.d0,210.d0,223.d0,235.d0,247.d0,260.d0,
     &     272.d0,285.d0,297.d0,309.d0,322.d0,334.d0,347.d0,359.d0,
     &     371.d0,384.d0,396.d0,409.d0,421.d0,433.d0,446.d0,458.d0,
     &     471.d0,483.d0,495.d0,508.d0,520.d0,533.d0,732.d0,746.d0,
     &     999.d9 /
      data c1,c2,y1,y2/4*-9.d0/
c Additional Tax Credit for Qualified Individuals Worksheet in 
      data addcr/24300.d0,60.d0,.05/  
c Capital gains inclusion percentage from AR1000D
      data pcrcg/16*.7d0,.55d0,6*.5d0,las*.5d0/
c Standard deduction from AR1000F instructions under Tax computation                       
      data std/17*2000.0d0,7*2200.0d0,las*2270.d0/                                          
c The sheets of 2017-2020 print whole dollars: "But Not More Than
c $22,599", and the next rate from $22,600. 50 cents round up.
      data tab17t/
     & 4399.5d0,8699.5d0,13099.5d0,21699.5d0,
     & 36299.5d0,77400.5d0,78400.5d0,79400.5d0,
     & 80600.5d0,81600.5d0,82600.5d0,
     & 1.e20,
     2             0.9d0, 2.4d0, 3.4d0,  4.4d0, 5.0d0,6.0d0,6*6.9d0,            
     3             0.d0,65.99d0,152.98d0, 283.97d0,396.86d0,759.85d0,           
     3          1380.54d0,1280.54d0,1180.54d0,1080.54d0,980.54d0,               
     3          940.54d0/                                                       
      data tab18t/
     & 4499.5d0,8899.5d0,13399.5d0,22199.5d0,
     & 37199.5d0,79300.5d0,80300.5d0,81300.5d0,
     & 82500.5d0,83600.5d0,84600.5d0,
     & 1.e20,
     2             0.9d0, 2.4d0, 3.4d0,  4.4d0, 5.0d0,6.0d0,6*6.9d0,            
     3             0.d0,67.49d0,156.48d0, 290.47d0,405.96d0,777.95d0,           
     3          1402.74d0,1302.74d0,1202.74d0,1102.74d0,1002.74d0,              
     3          962.74d0/                                                       
      data tab19t/
     & 4599.5d0,9099.5d0,13699.5d0,22599.5d0,
     & 37899.5d0,80800.5d0,81800.5d0,82800.5d0,
     & 84100.5d0,85200.5d0,86200.5d0,
     & 1.e20,
     2             0.d0, 2.d0, 3.d0,  3.4d0, 5.0d0,6.0d0,6*6.9d0,               
     3             0.d0,91.98d0,182.97d0, 237.77d0,421.46d0,800.45d0,           
     3          1421.64d0,1321.64d0,1221.64d0,1121.64d0,1021.64d0,              
     3          981.64d0/                                                       
      data tab20t/
     & 4699.5d0,9199.5d0,13899.5d0,22899.5d0,
     & 38499.5d0,82000.5d0,83000.5d0,84000.5d0,
     & 85300.5d0,86400.5d0,87500.5d0,
     & 1.e20,
     2             0.d0, 2.d0, 3.d0,  3.4d0, 5.0d0,5.9d0,6*6.6d0,               
     3             0.d0,93.98d0,185.97d0, 241.57d0,427.71d0,774.2d0,            
     3          1255.7d0,1155.7d0,1055.7d0,955.7d0,855.7d0, 815.7d0/            
      data tab21t/ 4799.d0, 9499.d0, 14299.d0,23599.d0,39699.d0,                
     &            84500.d0,85500.d0, 86500.d0,87900.d0,89000.d0,                
     &            90100.d0, 1.e20,                                              
     2             0.d0, 2.d0, 3.d0,  3.4d0, 5.0d0,7*5.9d0,                     
     3             0.d0,95.98d0,190.97d0,248.17d0,439.96d0,797.25d0,            
     3          687.5d0,587.5d0,487.5d0 ,387.5d0 ,287.5d0 ,247.5d0/

       data tab22t/
     &  5099.d0, 10299.d0, 14699.d0, 24299.d0, 87000.d0,    1.d20,
     &     0.d0,     2.d0,     3.d0,    3.4d0,    4.9d0,    4.9d0,
     &     0.d0, 101.98d0, 204.97d0, 263.77d0, 628.25d0, 628.25d0/
c aif92 is real variable                                                        
      data aif92/                                                               
     &  1.0525, 1.0845, 1.1180, 1.1470, 1.1795, 1.2120,                         
     &  1.2450, 1.2660, 1.2895, 1.3295, 1.3730, 1.3950,                         
     &  1.4270, 1.4595, 1.5050, 1.5640, 1.5995, 1.6680,                         
     &2*1.6955, 1.7365, 1.   ,  1.0168, 1.033 , 1.0376/                         
      data tbase / 3000.0d0, 1.0d0, 6000.0d0, 2.50d0, 9000.0d0, 3.50d0,         
     & 15000.0d0, 4.50d0,  25000.0d0, 6.0d0, 1.e20, 7.0d0 /                     
      data tab99 /3100.0d0,6100.0d0, 9200.0d0,15300.0d0,25400.0d0/              
      data tab00 /3100.0d0,6200.0d0, 9300.0d0,15500.0d0,25900.0d0/              
      data tab01 /3200.0d0,6400.0d0, 9600.0d0,16000.0d0,26700.0d0/              
      data tab02 /3300.0d0,6600.0d0, 9900.0d0,16500.0d0,27500.0d0/              
      data tab03 /3300.0d0,6700.0d0,10000.0d0,16700.0d0,27900.0d0/              
      data tab04 /3400.0d0,6800.0d0,10300.0d0,17100.0d0,28500.0d0/              
      data tab05 /3500.0d0,7000.0d0,10500.0d0,17500.0d0,29200.0d0/              
      data tab06 /3600.0d0,7200.0d0,10800.0d0,18000.0d0,30100.0d0/              
      data tab07 /3700.0d0,7400.0d0,11100.0d0,18600.0d0,31000.0d0/              
      data tab08 /3800.0d0,7600.0d0,11400.0d0,18900.0d0,31700.0d0/              
      data tab09 /3900.0d0,7800.0d0,11700.0d0,19600.0d0,32600.0d0/              
      data tab10 /3900.0d0,7800.0d0,11800.0d0,19600.0d0,32700.0d0/              
      data tab11 /4000.0d0,8000.0d0,11900.0d0,19900.0d0,33200.0d0/              
      data tab12 /4100.0d0,8200.0d0,12200.0d0,20400.0d0,34000.0d0/              
      data tab13 /4200.0d0,8300.0d0,12400.0d0,20700.0d0,34600.0d0/
      data tab14 /4300.0d0,8400.0d0,12600.0d0,21000.0d0,35100.0d0/
c Last cent, rate and subtraction. The printed 2015 and 2016 tables
c use lower rates below $21,100 and $21,200. The 6.9% table is for
c "more than" $75,000 (Act 22 of 2015, sec. 2). Its subtraction falls
c by $100 above $76,000, $77,000, $78,000 and $79,000 and by $40
c above $80,000.
c Whole dollars, as the sheets of 2015 and 2016 print them.
      data tab15t/ 4299.49d0,.9d0,  0.0d0,  8399.49d0,2.4d0, 64.5d0,
     &            12699.49d0,3.4d0,148.5d0,21099.49d0,4.4d0,275.5d0,
     &            35299.49d0,6.0d0,596.3d0,      1d20,7.0d0,949.3d0/
      data tab16t/ 4299.49d0,.9d0,   0.0d0,  8499.49d0,2.4d0,  64.5d0,
     &            12699.49d0,3.4d0, 149.5d0,21199.49d0,4.4d0, 276.5d0,
     &            35099.49d0,5.0d0, 383.8d0, 75000.49d0,6.0d0, 734.8d0,
     &             76000.49d0,6.9d0,1349.7d0, 77000.49d0,6.9d0,1249.7d0,
     &             78000.49d0,6.9d0,1149.7d0, 79000.49d0,6.9d0,1049.7d0,
     &             80000.49d0,6.9d0, 949.7d0,      1d20,6.9d0, 909.7d0/
c Last income in each low income table: single, head and joint, the
c last two with 0 or 1 dependent and with 2 or more.
      data tabend/
     7 13500d0,19000d0,19000d0,21400d0,26700d0,
     8 13900d0,19400d0,19400d0,22000d0,27400d0,
     9 13800d0,19300d0,19300d0,21900d0,27400d0,
     & 14000d0,19600d0,19600d0,22400d0,27800d0,
     1 14400d0,20200d0,22900d0,22900d0,28700d0,
     2 14800d0,20800d0,23500d0,23600d0,29400d0,
     3 15100d0,21200d0,23900d0,24000d0,29900d0,
     4 15200d0,21400d0,24200d0,24400d0,30400d0,
     5 15100d0,21300d0,24200d0,24200d0,30200d0,
     6 15200d0,21400d0,24300d0,24300d0,30500d0,
     7 15500d0,22000d0,24800d0,24800d0,31000d0,
     8 15900d0,22500d0,25400d0,25500d0,31800d0,
     9 14900d0,21600d0,24800d0,24800d0,30800d0,
     & 15200d0,22000d0,25100d0,25200d0,31300d0/
c The act's own limits, in the same order, from 2008. It indexes them
c to the dollar by the average CPI-U of the 12 months to August, 3% at
c most: from 2007 (Act 195 of 2007) and from 2010 (Act 736 of 2011).
      data actend/
     8 13905d0,19570d0,19570d0,22042d0,27501d0,
     9 13931d0,19607d0,19607d0,22083d0,27553d0,
     & 14137d0,19896d0,19896d0,22410d0,27960d0,
     1 14340d0,20076d0,22739d0,22944d0,28475d0,
     2 14709d0,20592d0,23323d0,23534d0,29207d0,
     3 14958d0,20941d0,23719d0,23933d0,29702d0,
     4 15194d0,21272d0,24094d0,24311d0,30171d0,
     5 15263d0,21368d0,24202d0,24420d0,30307d0,
     6 15386d0,21540d0,24397d0,24617d0,30551d0,
     7 15691d0,21968d0,24882d0,25106d0,31158d0,
     8 16071d0,22499d0,25483d0,25713d0,31912d0,
     9 16376d0,22926d0,25968d0,26202d0,32518d0,
     & 16615d0,23261d0,26346d0,26584d0,32992d0/
c Printed 1998-2006 rows of $100 for option 88: single, head, joint
c (Act 328 of 1997, sec. 3). top98 is the last tax-free income.
      data top98/7800d0,12100d0,15500d0/
      data tax98/0d0,
     s  21d0, 22d0, 33d0, 35d0, 36d0, 38d0, 39d0, 41d0, 42d0, 44d0,
     s  45d0, 47d0, 48d0, 50d0, 51d0, 79d0, 81d0, 83d0, 85d0, 87d0,
     s  89d0, 91d0, 94d0, 96d0, 98d0,100d0,102d0,104d0,106d0,108d0,
     s 110d0,112d0,115d0,118d0,120d0,123d0, 6*1d20, 0d0,
     h  42d0, 43d0, 44d0, 45d0, 46d0, 47d0, 48d0, 49d0, 50d0, 84d0,
     h  85d0, 87d0, 88d0, 90d0, 91d0, 93d0, 94d0, 96d0, 97d0, 99d0,
     h 100d0,102d0,103d0,105d0,106d0,108d0,109d0,111d0,112d0,114d0,
     h 115d0,203d0,205d0,208d0,210d0,213d0,215d0,218d0,220d0,223d0,
     h 225d0, 1d20, 0d0,
     j  80d0, 81d0, 83d0, 84d0, 86d0,116d0,118d0, 35*1d20/
      data tabst1 /       3000.0d0,  .90d0, 4000.0d0, 1.70d0,                   
     & 5000.0d0, 2.20d0 , 6000.0d0, 2.30d0, 7000.0d0, 2.50d0,                   
     &10000.0d0, 3.150d0,16000.0d0, 4.50d0,17000.0d0, 5.90d0,                   
     &25000.0d0, 6.0d0  , 1.e20, 7.0d0/                                         
      data tabst2 / 3000.0d0,.90d0 , 4000.0d0,1.70d0, 5000.0d0,2.20d0,          
     & 6000.0d0, 2.50d0, 7000.0d0, 3.0d0 , 9000.0d0,3.50d0,                     
     &10000.0d0, 3.90d0,15000.0d0, 4.50d0,16000.0d0,5.20d0,                     
     &24000.0d0, 6.0d0 ,25000.0d0, 6.50d0, 1.e20, 7.0d0/                        
      data ylow/
c 2021
     s          13054.d0,15700.d0, 27.d0,209.d0,
     h          18560.d0,22600.d0, 62.d0,438.d0,
     2          22125.d0,26000.d0, 86.d0,746.d0,
     m          22015.d0,26100.d0, 70.d0,486.d0,
     1          22015.d0,26100.d0, 70.d0,486.d0,
     2          26496.d0,32200.d0,100.d0,945.d0,        
c 2022
     s          13446.d0,16000.d0, 26.d0,201.d0,
     h          19117.d0,23300.d0, 62.d0,448.d0,
     2          22789.d0,26600.d0, 86.d0,557.d0,
     m          22675.d0,26700.d0, 71.d0,487.d0,
     1          22675.d0,26700.d0, 71.d0,487.d0,
     2          27291.d0,33100.d0,102.d0,769.d0/
c Personal Credit Form AR1000F personal tax credits
      data pcr/18*20.,21.,22.,6*23.,7*26.,2*29.,las*29.d0/                                
      statax=1e20
c Act 27 of 1989 (3rd Ex.), secs. 1 and 6. The 65 Special
c credit starts in 1989. The pcr array starts in 1987.
      if(spec65.and.law.lt.1989) return
      if(spec65.and.d(205).lt.65.and.d(206).lt.65) return
      m=max(1,int(d(7)))
      rt=0.                   
      mst = int(d(2))                                                        
      sep = 1                                                                   
      over=0d0
      istep=0
      taxinh=0.d0
      taxinw=0.d0
      stath=0.d0
      statw=0.d0
      if(mst.eq.3.or.mst.eq.6) sep =2                                           
c The CSV reader turns a surviving spouse with a child into a head.
c Act 195 of 2007 puts surviving spouses with heads in the low
c income table. The law of 2003-06 gives them no table (see below).
      widow=mst.eq.5.or.(isexe.and.mst.eq.4.and.x(4).eq.5d0)
c These keep the older low income table result: couples through 1986,
c since look taxes a joint standard filer as two equal halves there,
c and surviving spouses of 1998-2002, since no table naming them was
c read for those years. So do couples with
c taxed unemployment pay in 2018-19 and no sui column: TAXSIM splits
c it in halves, and whether it is the primary's is open (#518). The
c household's ui, above pui plus sui, is no spouse's either. So do
c couples of 1998-2002 with nonprop. It may be pay, other income, a
c loss or an adjustment, and the credit depends on which. Other
c filers with nonprop keep only the older credit (nonp). Test the
c inputs without the cent that mtr adds, so that a return and its
c marginal pass agree.
      older=(mst.eq.2.and.law.le.1986).or.
     &   (widow.and.in(law,1998,2002))
      other=d(21)
      unemp=d(82)
      if(isexe) then
         other=x(18)
         unemp=max(x(21),x(35)+x(36))
      endif
      if(mst.eq.2.and.in(law,2018,2019).and.unemp.gt.0d0.and.
     &   (.not.uisplit.or.x(21).gt.x(35)+x(36)+.005d0)) older=.true.
      if(mst.eq.2.and.in(law,1998,2002).and.other.ne.0d0) older=.true.
      nonp=other.ne.0d0
c No couple keeps the older calculation of 1987-97. A pension that could
c be one spouse's or both spouses' is split as below (penalloc).
      keep=.false.
      if(keep) older=.true.
      if((giveup.or.lone.gt.0).and.older) return
c These years take the lowest lawful tax (see below).
      early=in(law,1987,1997).and..not.keep
      back=0d0
      lossh=0d0
      lossw=0d0
      ided = int(d(4))                                                       
c A rejected federal request must not force the itemizer rate
c table when Arkansas actually uses its standard deduction.
      if(ided.eq.-1.and.in(int(d(101)),1982,1986).and.
     &   c(26).eq.0d0) ided=0
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2009) phas92=100000.*aif92(law)/sep
c AGI                                                                           
      if(law.le.1998) then                                                      
        capgn = c(6)                                                       
c Acts 35 of 1987 and 933 of 1989: count the full net gain
c in c(5), before the federal long-term exclusion in c(6).
        if(in(law,1987,1990).and.int(d(101)).lt.1987.and.
     &     capgn.gt.0d0) capgn=c(5)
c From 1991 the 6% ceiling applies (26-51-815(b)).
        if(law.ge.1991.and.int(d(101)).lt.1987.and.c(6).gt.0)
     &     capgn=d(68)+d(70)
        if(law.le.1990.and.capgn.lt.0) capgn = c(5)                        
      else if(law.ge.1999) then                                                 
        if(c(6).gt.0) then                                                 
c Act 1173 of 2015, section 2 (AR1000D lines 7-12). From 2014
c limit only net long-term gain, after any short-term loss.
          capgn=d(70)+min(0d0,d(68))
          if(law.ge.2014) capgn=min(10d6,capgn)
c Only a gain is part exempt (Act 1005 of 1999, AR1000D line 8).
          capgn=min(capgn,pcrcg(law)*capgn)+max(0d0,d(68))
c 2015 has 50% on Jan. and 55% on Feb.- Dec. I take 55%                         
c 2016 has 55% for a half-year and 50% for another half. I take 50%
        else                                                                    
          capgn = c(6)                                                     
        endif                                                                   
      endif                                                                     
c Nor does it hold all of a long-term loss. The booklets allow up to
c $3,000 of a net loss.
      if(law.ge.1991.and.int(d(101)).lt.1987.and.c(6).le.0d0)
     &   capgn=max(d(68)+d(70),-3000d0/sep)

c Act 882 of 1991: the 6% ceiling is for a net capital gain, so a
c long-term gain less a short-term loss (IRC 1222(11)). It is what
c capgn holds beyond a net short-term gain. nlaw keeps that gain in
c c(238) from 1987.
      short=c(238)
      if(int(d(101)).lt.1987) short=max(0d0,d(68))
      gain=0d0
      if(in(law,1991,1998)) gain=max(0d0,capgn-short)

      divs=d(12)-c(4)
      intinc=int(min(xif(law.le.1986,150d0*m),d(14)))
      alimon=d(62)-d(23)                                                  
      pnsion=d(20)+d(72)
      if(law.le.2017) then                                                      
         pendis=pnsion+c(82)                                               
      else                                                                      
         pendis = pnsion                                                        
      endif                                                                     
c As in artax21, exclude the dependent's CSV dividend marker.
      div=d(12)
      if(d(105).gt.0) div=div-.001d0
      agi = d(11)+div+d(14)+d(23)+d(17)+d(19)+
     & d(20)+d(72)                
      agi = agi+d(21)-d(26)-d(124)-d(62)+d(24)
      agi = agi+capgn+c(8)-c(14)
c 2018+ qbi income                                                              
      agi = agi+d(211)+d(212)+d(213)
      if(mst.eq.2) agi=agi+d(214)+d(215)
      if(mrh.eq.1.and.mst.ne.2) agi=agi-d(214)              
c 2018+ Unemployment Compensation is subject to the income tax                  
c Act 154 exempts unemployment benefits from income tax for 2020 and 2021       
c      if(law.ge.2018.and.law.le.2019) agi=agi+d(82)
      if(in(law,2018,2019).or.law.ge.2022) then 
         agi=agi+d(82)
      endif
      if(law.eq.1982) then                                                      
        agi=agi+max((c(12)-1500.-xif(mst.eq.2,875.0d0)),0.0d0)             
        agi=agi+max((c(14)-7500.),0.0d0)                                   
      endif                  
      if(law.lt.1983) agi=agi+alimon                                            
c Keep the old treatment before the 1994 move from itemizing.
      if(in(law,1989,1993)) agi=agi-d(26)
      if(law.eq.1983)agi=agi-min(1000d0,pnsion)                               
      if(law.eq.1984)agi=agi-min(2000d0,pnsion)                          
      if(in(law,1985,1986)) agi=agi-min(6000d0,pendis)
      penexc=0d0
      penh=0d0
      penw=0d0
      if(mst.eq.2) call penalloc(d,pendis,55,pent,pens)
c Act 27 of 1989 (3rd Ex.), sec. 1(d), gives the 65 Special credit
c only to those who claim no exemption, from 1989 on.
      if(law.ge.1987.and.(.not.(spec65.or.giveup).or.
     &   (keep.and.law.le.1989))) then
c The act exempts $6,000 "received ... by any resident", so each
c spouse has one: "Cannot exceed $6,000 per taxpayer" (booklets).
c Split a couple's pension between the spouses as artax21 does.
         penexc=min(pendis,6000d0)
         if(mst.eq.2.and..not.older) then
            penh=min(pent,6000d0)
            penw=min(pens,6000d0)
            if(lone.eq.1) penw=0d0
            if(lone.eq.2) penh=0d0
            penexc=penh+penw
         endif
         agi=agi-penexc
      endif
c Act 817 of 1999 extended the $6,000 exemption from income tax for benefits    
c paid from an employer sponsored retirement plan to distributions from an IRA. 
c This exemption will be available to calendar year 2000 State of Arkansas      
c Individual Income Tax returns. The aggregate exclusion may not exceed $6,000  
c for all retirement plans for each taxpayer. The taxpayer must be 59 ? years of
c age at the time of the distribution unless the distribution is because of     
c disability or death of the taxpayer.                                          
c DEDUCTIONS                                                                    
      if (law.ge.1998) then                                                     
          stded=std(law)*m
      else if (early) then
c Act 124 of 1951: 10% of gross income up to $1,000, or $500 on a
c married person's separate return, "in lieu of itemizing". Act 328
c of 1997 replaced it in 1998. A couple on one joint return has one.
c Gross income is before the adjustments that agi takes. A negative
c nonprop holds adjustments too, such as IRA contributions (README).
c A loss is a deduction too, as in argross.
          call arloss(d,c,capgn,lossh,lossw,lossb)
          back=d(26)+d(124)+d(62)+c(14)+max(0d0,-d(21))+lossb
          back=back+lossh+lossw
          stded=twn(.1d0*(agi+back),0d0,1000d0/sep)
      else if (keep) then
          stded=twn(.1d0*agi,0d0,2000d0*m/sep)
      else if (mst.eq.1) then
          stded=twn(.1d0*agi,0d0,1000d0)
      else                                                                      
          stded=twn(.1d0*agi,0.0d0,4000.d0*m/sep)
      endif                                                                     
c Federal nonitemizer gifts. From 1998 c(81) holds a credit.
      if(in(law,1983,1986).and.in(int(d(101)),1982,1986))
     &   stded=stded+c(81)
      xitded = max(0.0d0,c(30)-d(50))                                   
c Federal Schedule A caps property plus income or sales tax.
c Replace that line with Arkansas property taxes before taking
c out federal gifts.
      if(in(law,1977,2017).and.in(int(d(101)),2018,2025))
     &   xitded=max(0d0,c(30)-c(215)+d(51)+d(54))
c Keep the old nonitemizer adjustment outside the replacement.
      if(.not.early.and.d(254).eq.1d0.and.
     &   c(26).eq.0d0.and.law.lt.1998.and.
     &   in(int(d(101)),1982,1986)) xitded=xitded+giftded(d,c)
c Act 382 of 1987, sec. 22: apply the gift limits to Arkansas
c income before the itemized deduction reduction. Law79 keeps
c the full gift in c(30) but moves it to c(231) on cancellation
c and for ordinary nonitemizers from 1982. AR3 lines 1 and 16
c (2016) use Arkansas AGI, excluding unemployment pay.
      if(early.or.in(law,1998,2017)) then
         fedgift=c(23)
         if(in(int(d(101)),1977,1986).and.c(231).gt.0d0)
     &      fedgift=c(231)
         xitded=max(0d0,xitded-fedgift)
     &      +argift(d,agi-armill(d),law)
      endif
c Arkansas has not conformed to certain provisions in TCJA                      
      if(law.ge.2018) then                                                      
        agix = max(0.d0,agi)                                                    
        edical = max(0.0d0,d(47)+d(48)+d(49)-.1*agix)                  
        tmisc = max(0.0d0,d(63)-.02*agix)                                    
        xitded=edical+d(51)+d(54)+d(56)+tmisc
     &        +d(66)
     &        +argift(d,agi-armill(d),law)
      endif                                                                     
c AR3 dropped the limit in 2010.
      if(agi.gt.phas92.and.law.ge.1991.and.law.le.2009) then
        reduce = min(.8*xitded,.03*(agi-phas92))                                
c AR doesn't have 1/3 and 2/3 decreasing of "reduce" in 2006-2008               
        if(law.eq.2009) then                                                    
          reduce = min(.8*xitded,.01*(agi-phas92))                              
        endif                                                                   
        xitded = xitded-reduce                                                  
      endif                                                                     
      if(ided.eq.-2.and.d(254).eq.0.and..not.in(law,2008,2009))
     &   xitded=0
c Subtracting federal Schedule A state tax can leave a roundoff
c error at a tie and switch the rate table on successive passes.
      if(in(law,1983,1986).and.d(101).ge.1998d0.and.
     &   abs(xitded-stded).lt.1d-8) xitded=stded
      deduc = max(stded,xitded)
c The separate state trial compares taxes in tcalc. The standard
c table uses AGI, so its saving need not equal tax on stded.
      aritems=in(law,1983,1986).and.d(254).eq.1d0
      if(aritems) deduc=xitded
      taxinc=max(0.0d0,agi-deduc)                                               
      if(mst.eq.2.and.agi.gt.0) then
         earnh = d(85)+d(211)+d(212)
         earnw = d(86)+d(214)+d(215)                                            
c "Business income may not be split between you and your spouse"
c (booklets). It goes to the earner, as in artax21, and so does
c each spouse's pension less exemption.
         if(.not.older) then
            earnh=earnh+d(17)-d(216)+pent-penh
            earnw=earnw+d(216)+pens-penw
            if(uisplit.and.in(law,2018,2019)) then
               earnh=earnh+d(82)-d(180)
               earnw=earnw+d(180)
            endif
         endif
         share=agi-earnh-earnw
         agih = earnh+.5d0*share
         agiw = earnw+.5d0*share
         if(aritems.or.xitded.gt.stded) then
            frac=agih/agi
      if(mrh.eq.1)frac=anint(100d0*agih/agi)/100d0                                                         
            dedh = xitded*frac
            dedw = xitded*(1.d0-frac)
         else
            dedh = 0.5d0*stded
            dedw = 0.5d0*stded
         endif
         taxinh=max(0.0d0,agih-dedh)                                             
         taxinw=max(0.0d0,agiw-dedw)
c Both without the dividend marker, shares of the deduction included,
c to choose the 2015 and 2016 rows.
         bump=armill(d)
         baseh=agih-bump/2
         basew=agiw-bump/2
         if(xitded.gt.stded.and.agi.gt.bump) then
            frac=baseh/(agi-bump)
            if(mrh.eq.1) frac=anint(100d0*frac)/100d0
            dedh=xitded*frac
            dedw=xitded*(1d0-frac)
         endif
         baseh=max(0d0,baseh-dedh)
         basew=max(0d0,basew-dedw)
      endif
      do 999 i=1,6                                                              
      do 998 j=1,2                                                              
        tab(j,i) = tbase(j,i)                                                   
998   continue                                                                  
999   continue                                                                  
      if(early) then
c Take the lower tax of the standard deduction (k=1) and the items
c (k=2), whatever the federal return took. No act of 1987-97 sets a
c least amount for items or ties them to the federal choice. A couple
c may file one joint return or two on one form. There each spouse has
c a standard deduction of up to $500 or a share of the items by
c income. The table comes later.
        statax=1d20
        do k=1,2
          ded=stded
          if(k.eq.2) ded=xitded
          y=max(0d0,agi-ded)
          call look(tab,y,6,n,tax,1d0,0d0,rtk,d)
          tax=tax-.01d0*min(gain,max(0d0,y-25000d0))
          yh=0d0
          yw=0d0
          th=0d0
          tw=0d0
          if(mst.eq.2.and.agi.gt.0) then
            both=.5d0*(back-lossh-lossw)
            dedh=twn(.1d0*(agih+both+lossh),0d0,500d0)
            dedw=twn(.1d0*(agiw+both+lossw),0d0,500d0)
            if(k.eq.2) then
              frac=twn(agih/agi,0d0,1d0)
              if(mrh.eq.1) frac=anint(100d0*frac)/100d0
              dedh=xitded*frac
              dedw=xitded-dedh
            endif
            yh=max(0d0,agih-dedh)
            yw=max(0d0,agiw-dedw)
            call look(tab,yh,6,n,th,1d0,0d0,rth,d)
            call look(tab,yw,6,n,tw,1d0,0d0,rtw,d)
            th=th-.01d0*min(.5d0*gain,max(0d0,yh-25000d0))
            tw=tw-.01d0*min(.5d0*gain,max(0d0,yw-25000d0))
            call pickrt(rtk,rth,rtw,tax,th+tw)
            tax=min(tax,th+tw)
          endif
          if(tax.lt.statax) then
            statax=tax
            rt=rtk
            taxinc=y
            taxinh=yh
            taxinw=yw
            stath=th
            statw=tw
          endif
        enddo
      else if(law.le.1986.or.keep) then
        if(.not.aritems.and.stded.ge.xitded.and.ided.ne.-1) then
c For taxpayers who take standard deductions before 1987
          if(sep.eq.1) then                                                     
            call look(tabst1,agi,10,n,statax,1.0d00,-d(2),rt,d)           
          else                                                                  
            call look(tabst2,agi,12,n,statax,1.0d00,-d(2),rt,d)           
          endif                                                                 
        else                          
c For taxpayers who take itemized deductions before 1987
          call look(tab,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                  
          if(mst.eq.2.and.agi.gt.0) then                                        
           call look(tab,taxinh,6,n,stath,1.0d0,0.0d0,rth,d)
           call look(tab,taxinw,6,n,statw,1.0d0,0.0d0,rtw,d)
           call pickrt(rt,rth,rtw,statax,stath+statw)
           statax = min(statax,stath+statw)
          endif
        endif                                                                   
      else if(law.ge.1998.and.law.le.2014) then
        if(law.eq.1999) then                                                    
          do 1999 i=1,5                                                         
          tab(1,i) = tab99(i)                                                   
1999      continue                                                              
        else if(law.eq.2000) then                                               
          do 2000 i=1,5                                                         
          tab(1,i) = tab00(i)                                                   
2000      continue                                                              
        else if(law.eq.2001) then                                               
          do 2001 i=1,5                                                         
          tab(1,i) = tab01(i)                                                   
2001      continue                                                              
        else if(law.eq.2002) then                                               
          do 2002 i=1,5                                                         
          tab(1,i) = tab02(i)                                                   
2002      continue                                                              
        else if(law.eq.2003) then                                               
          do 2003 i=1,5                                                         
          tab(1,i) = tab03(i)                                                   
2003      continue                                                              
        else if(law.eq.2004) then                                               
          do 2004 i=1,5                                                         
          tab(1,i) = tab04(i)
2004      continue                                                              
        else if(law.eq.2005) then                                               
          do 2005 i=1,5                                                         
          tab(1,i) = tab05(i)                                                   
2005      continue                                                              
        else if(law.eq.2006) then                                               
          do 2006 i=1,5                                                         
          tab(1,i) = tab06(i)                                                   
2006      continue                                                              
        else if(law.eq.2007) then                                               
          do 2007 i=1,5                                                         
          tab(1,i) = tab07(i)                                                   
2007      continue                                                              
        else if(law.eq.2008) then                                               
          do 2008 i=1,5                                                         
          tab(1,i) = tab08(i)                                                   
2008      continue                                                              
        else if(law.eq.2009) then                                               
          do 2009 i=1,5                                                         
          tab(1,i) = tab09(i)                                                   
2009      continue                                                              
        else if(law.eq.2010) then                                               
          do 2010 i=1,5                                                         
          tab(1,i) = tab10(i)                                                   
2010      continue                                                              
        else if(law.eq.2011) then                                               
          do 2011 i=1,5                                                         
          tab(1,i) = tab11(i)                                                   
2011      continue                                                              
        else if(law.eq.2012) then
          do 2012 i=1,5                                                         
          tab(1,i) = tab12(i)                                                   
2012      continue                                                              
        else if(law.eq.2013) then
          do 2013 i=1,5
          tab(1,i) = tab13(i)
2013      continue
        else if(law.eq.2014) then                                               
          do 2014 i=1,5                                                         
          tab(1,i) = tab14(i)                                                   
2014      continue                                                              
        endif                                                                   
        if(law.ge.2014) tab(2,1) = .9d0                                         
        call look(tab,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)                    
c Section 26-51-815(b) through 1998: tax on a net capital gain is at
c most 6%. That gain is long-term, less a short-term loss. The rate is
c 7% above $25,000. In two columns each spouse has half of the gain.
        statax=statax-.01d0*min(gain,max(0d0,taxinc-25000d0))
        if(mst.eq.2.and.agi.gt.0) then                                          

           call look(tab,taxinh,6,n,stath,1.0d0,0.0d0,rth,d)
           call look(tab,taxinw,6,n,statw,1.0d0,0.0d0,rtw,d)
           stath=stath-.01d0*min(.5d0*gain,max(0d0,taxinh-25000d0))
           statw=statw-.01d0*min(.5d0*gain,max(0d0,taxinw-25000d0))
           call pickrt(rt,rth,rtw,statax,stath+statw)
           statax = min(statax,stath+statw)
        endif
      else if(law.eq.2015) then
c Choose the row without the dividend marker.
        bump=armill(d)
        call arbracket(tab15t,6,taxinc,taxinc-bump,d,statax,rt)
        if(mst.eq.2.and.agi.gt.0) then                                          
           call arbracket(tab15t,6,taxinh,baseh,d,stath,rth)
           call arbracket(tab15t,6,taxinw,basew,d,statw,rtw)
           call pickrt(rt,rth,rtw,statax,stath+statw)
           statax = min(statax,stath+statw)                                     
        endif                                                                   
      else if(law.eq.2016) then                                                 
        bump=armill(d)
        call arbracket(tab16t,12,taxinc,taxinc-bump,d,statax,rt)
        if(mst.eq.2.and.agi.gt.0) then                                          
           call arbracket(tab16t,12,taxinh,baseh,d,stath,rth)
           call arbracket(tab16t,12,taxinw,basew,d,statw,rtw)
           call pickrt(rt,rth,rtw,statax,stath+statw)
           statax = min(statax,stath+statw)                                     
        endif                                                                   
      else if(law.eq.2017) then                                                 
         do 10 i=1,12                                                           
           if(taxinc.lt.tab17t(i,1)) go to 20                                   
10       continue                                                               
20      statax = tab17t(i,2)*taxinc/100 - tab17t(i,3)                           
         rt=tab17t(i,2)/100
         if(mst.eq.2.and.agi.gt.0) then                                         
            do 11 i=1,12                                                        
              if(taxinh.lt.tab17t(i,1)) go to 21                                
11          continue                                                            
21          stath = tab17t(i,2)*taxinh/100 - tab17t(i,3)                        
         rth=tab17t(i,2)/100
            do 12 i=1,12                                                        
              if(taxinw.lt.tab17t(i,1)) go to 22                                
12          continue                                                            
22          statw = tab17t(i,2)*taxinw/100 - tab17t(i,3)                        
         rtw=tab17t(i,2)/100
            call pickrt(rt,rth,rtw,statax,stath+statw)
            statax = min(statax,stath+statw)                                    
         endif                                                                  
      else if(law.eq.2018) then                                                 
         do 100 i=1,12                                                          
           if(taxinc.lt.tab18t(i,1)) go to 200                                  
100       continue                                                              
200      statax = tab18t(i,2)*taxinc/100 - tab18t(i,3)                          
         rt=tab18t(i,2)/100
         if(mst.eq.2.and.agi.gt.0) then                                         
            do 110 i=1,12                                                       
             if(taxinh.lt.tab18t(i,1)) go to 210                                
110          continue                                                           
210          stath = tab18t(i,2)*taxinh/100 - tab18t(i,3)                       
         rth=tab18t(i,2)/100
            do 120 i=1,12                                                       
              if(taxinw.lt.tab18t(i,1)) go to 220                               
120         continue                                                            
220         statw = tab18t(i,2)*taxinw/100 - tab18t(i,3)                        
         rtw=tab18t(i,2)/100
            call pickrt(rt,rth,rtw,statax,stath+statw)
            statax = min(statax,stath+statw)                                    
         endif                                                                  
      else if(law.eq.2019) then                                                 
         do 130 i=1,12                                                          
           if(taxinc.lt.tab19t(i,1)) go to 140                                  
130      continue                                                               
140      statax = tab19t(i,2)*taxinc/100 - tab19t(i,3)                          
         rt=tab19t(i,2)/100
         if(mst.eq.2.and.agi.gt.0) then                                         
            do 150 i=1,12                                                       
             if(taxinh.lt.tab19t(i,1)) go to 160                                
150         continue                                                            
160         stath = tab19t(i,2)*taxinh/100 - tab19t(i,3)                        
         rth=tab19t(i,2)/100
            do 170 i=1,12                                                       
              if(taxinw.lt.tab19t(i,1)) go to 180                               
170         continue                                                            
180         statw = tab19t(i,2)*taxinw/100 - tab19t(i,3)                        
         rtw=tab19t(i,2)/100
            call pickrt(rt,rth,rtw,statax,stath+statw)
            statax = min(statax,stath+statw)                                    
         endif                                                                  
      else if(law.eq.2020.and.extnd(88).ge.1d0) then
c AR1000F regular table. Remove the dividend marker before
c rounding line 28, including each spouse's share on status 4.
         bump=armill(d)
         tol=64d0*epsilon(1d0)*(abs(agi)+deduc)
         statax=artable(transpose(tab20t),12,law,taxinc-bump,tol)
         do i=1,12
            if(taxinc.lt.tab20t(i,1)) exit
         enddo
         rt=tab20t(i,2)/100
         do i=1,12
            if(taxinh.lt.tab20t(i,1)) exit
         enddo
         rth=tab20t(i,2)/100
         do i=1,12
            if(taxinw.lt.tab20t(i,1)) exit
         enddo
         rtw=tab20t(i,2)/100
         if(mst.eq.2.and.agi.gt.0) then
            h=agih-bump/2
            w=agiw-bump/2
            if(xitded.gt.stded.and.agi.gt.bump) then
               frac=h/(agi-bump)
               if(mrh.eq.1) frac=anint(100d0*frac)/100d0
               dedh=xitded*frac
               dedw=xitded*(1d0-frac)
            endif
            stath=artable(transpose(tab20t),12,law,
     &                    max(0d0,h-dedh),tol)
            statw=artable(transpose(tab20t),12,law,
     &                    max(0d0,w-dedw),tol)
            call pickrt(rt,rth,rtw,statax,stath+statw)
            statax=min(statax,stath+statw)
         endif
      else if(law.eq.2020) then                                                 
         do 131 i=1,12                                                          
           if(taxinc.lt.tab20t(i,1)) go to 141                                  
131      continue                                                               
141      statax = tab20t(i,2)*taxinc/100 - tab20t(i,3)                          
         rt=tab20t(i,2)/100
         if(mst.eq.2.and.agi.gt.0) then                                         
            do 151 i=1,12                                                       
             if(taxinh.lt.tab20t(i,1)) go to 161                                
151         continue                                                            
161         stath = tab20t(i,2)*taxinh/100 - tab20t(i,3)                        
         rth=tab20t(i,2)/100
            do 171 i=1,12                                                       
              if(taxinw.lt.tab20t(i,1)) go to 181                               
171         continue                                                            
181         statw = tab20t(i,2)*taxinw/100 - tab20t(i,3)                        
         rtw=tab20t(i,2)/100
            call pickrt(rt,rth,rtw,statax,stath+statw)
            statax = min(statax,stath+statw)                                    
         endif                                                                  
      else if(law.eq.2021) then                                                 

      do 132 i=1,12
         if(taxinc.lt.tab21t(i,1)) go to 142
132      continue
142      statax = tab21t(i,2)*taxinc*1.d-2 - tab21t(i,3)
         joint = 1
         if(mst.eq.2.and.agi.gt.0) then
            do 152 i=1,12
             if(taxinh.lt.tab21t(i,1)) go to 162
152         continue
162         stath = tab21t(i,2)*taxinh*1.d-2 - tab21t(i,3)
            do 172 i=1,12
              if(taxinw.lt.tab21t(i,1)) go to 182
172         continue
182         statw = tab21t(i,2)*taxinw*1.d-2 - tab21t(i,3)
            statxs = stath+statw
            statxj = statax
         endif
      elseif(law.ge.2022) then
         do 232 i=1,6                   
            j=i
            if(taxinc.lt.tab22t(i,1)) go to 242    
232      continue
242      continue  
         statax = tab22t(j,2)*taxinc/100
         if(taxinc.gt.tab22t(5,1)) then
            adjust=max(167.20d0,
     &      tab22t(5,3)-(taxinc-tab22t(5,1))/10.d0)
         else
            adjust=tab22t(j,3)                         
         endif   
         statax=statax-adjust
         if(mst.eq.2.and.agi.gt.0) then                                         
            do 252 i=1,6
               j=i                                                       
               if(taxinh.lt.tab22t(i,1)) go to 262                                
252         continue                                                            
            continue         
262         stath = tab22t(j,2)*taxinh/100 
            if(taxinh.gt.tab22t(5,1)) then
               adjust=max(167.20d0,
     &         tab22t(5,3)-(taxinc-tab22t(5,1))/10.d0)
            else
               adjust=tab22t(j,3)                         
            endif   
            stath = stath-adjust
            do 272 i=1,6  
               j=i                                                     
               if(taxinw.lt.tab22t(i,1)) go to 282                               
272         continue                                                            
282         statw = tab22t(j,2)*taxinw/100                         
            adjust=max(357.2d0,628.25d0-((taxinw-24300)/10.d0))
            if(taxinw.gt.tab22t(5,1)) then
               adjust=max(167.20d0,
     &         tab22t(5,3)-(taxinc-tab22t(5,1))/10.d0)
            else
               adjust=tab22t(j,3)                         
            endif   
            statw = statw-adjust                          
            statax = min(statax,stath+statw)                                    
            mfsep=.false.
            if(statax.gt.stath+statw) mfsep=.true.
         endif
c        call look(tab22t,taxinc,6,n,statax,1.d0,-d(2),rt,d)                            
      endif                    
c For tax years 2003-2004, the act imposes a 3% income tax surcharge            
      if(law.ge.2003.and.law.le.2004) statax = 1.03*statax                      
c 1998 - 2002 Working Taxpayer Credit                                           
      work = 0.                                                                 
      work86 = 0.                                                               
      work85 = 0.                                                               
      if(law.ge.1998.and.law.le.2002) then                                      
        if(d(85).gt.0.and.d(86).gt.0) then                                
           winc85 = max(d(85),d(86))+d(21)+d(17)                    
           winc86 = min(d(85),d(86))                                      
           if(winc85.gt.400.) work85 = min(50.0d0,.00125*winc85)                
           if(winc86.gt.400.) work86 = min(50.0d0,.00125*winc86)                
           work = work85+work86                                                 
        else                                                                    
           winc = d(11)+d(21)+d(17)                                    
           if(winc.gt.400.) work = min(50.0d0,.00125*winc)                      
        endif                                                                   
c Ark. Code 26-51-510, as Act 1724 of 2003 prints it. Each spouse
c is a taxpayer with an own credit, on own wages and net business
c income up to $40,000. A business loss doesn't reduce the wages.
c But "in no event shall the credit exceed" the credit on the
c taxpayer's total income. It "may not be taken if the taxpayer
c claims" the pension exemption. That ends the credit of the spouse
c who claims it, and not the other's. The act doesn't ask for $400.
c The older code does, and that stays. A separate return leaves out
c the other spouse's income, so it keeps the older credit above.
        if(sep.eq.1.and..not.(older.or.nonp)) then
c Total income is before the adjustments that agi takes.
           back=d(26)+d(124)+d(62)+c(14)-armill(d)
           pay(1)=0d0
           pay(2)=0d0
           if(mst.eq.2.and.agi.gt.0) then
              if(penh.le.0d0)
     &           pay(1)=d(85)+max(0d0,d(17)-d(216)+d(211)+d(212))
              if(penw.le.0d0)
     &           pay(2)=d(86)+max(0d0,d(216)+d(214)+d(215))
              tot(1)=agih+.5d0*back
              tot(2)=agiw+.5d0*back
           else                                                                 
              if(penexc.le.0d0)
     &           pay(1)=d(11)+max(0d0,d(17)+d(211)+d(212))
              tot(1)=agi+back
              tot(2)=0d0
           endif                                                                
c The credit is each taxpayer's own, so the cap is the credit on his
c or her own total income. On a joint return the act doesn't say in
c so many words that the other's loss stays out of it (#1199).
           cap=0d0
           do i=1,2
              earned=min(pay(i),tot(i))
              if(wcent(earned,d).gt.400d0)
     &           cap=cap+min(50d0,.00125d0*earned)
           enddo
c 4% of social security tax, not 2%, with gross income within
c $11,400 or $16,200, the couple's together. Gross income leaves out
c Social Security, unemployment pay and the exempt part of a pension
c (2002 booklet, sections 8 and J).
           gross=arinc-penexc
           top=16200d0
           if(mst.eq.1) top=11400d0
           work=cap
           if(wcent(gross,d).le.top) work=2*cap
        endif                                                                   
      endif
c Compare the regular tax less the credit. staxbc is the tax before
c it, so keep the part used.
      used=min(work,statax)
      statax=statax-used
c LOW INCOME TAX TABLE                                                          
c Taxpayers who use the Low Income Table do not qualify for                     
c the Working Taxpayer Credit                                                   
c Whole cents, so the last cent of a row has the same slope.
      rawagi=agi
      regtax=statax
      statax=1d20
c Act 328 of 1997, sec. 3, picks the row by gross income.
c Losses still reduce the regular tax above.
      rowinc=agi-armill(d)
      if(in(law,1998,2006).and..not.older) rowinc=arinc
      agi=wcent(rowinc,d)
c Test the last row on the same whole dollar as the printed
c table. Keep the smooth approximations inside the later tables.
      isize=1
      if(mst.eq.4.or.mst.eq.7) isize=2
      if(mst.eq.2.or.mst.eq.5) isize=3
      iend=2*isize-1
      if(isize.gt.1.and.d(8).le.1) iend=iend-1
      if(extnd(88).ge.1d0.and..not.older) then
         if(in(law,1998,2006)) then
c Keep the pre-2003 allowance for interior row boundaries.
            if(law.lt.2003.and.
     &         rowinc.lt.merge(11400d0,16200d0,isize.eq.1)) then
               agi=anint(rowinc+1d-7)
            else
               agi=wdollar(rowinc,d)
            endif
         endif
         if(in(law,2007,2020)) then
            if(agi.gt.tabend(iend,law).and.
     &         wdollar(rowinc,d).le.tabend(iend,law))
     &         agi=tabend(iend,law)
         endif
      endif
c low income tax table before 1991                                              
      if(law.le.1990)then                                                       
          if(mst.eq.1.and.agi.le.3100.) then                                    
            statax=(agi-2990.)/10                                               
            if(agi.lt.3010.)statax=0.                                           
          else if(mst.eq.2.and.d(8).lt.1.and.agi.le.4100.) then              
            statax=((agi-3990.)/10)*1.2                                         
            if(agi.lt.4008.)statax=0.                                           
          else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then                        
            if(d(8).le.1.and.agi.le.4600.) then                              
              statax=((agi-4490.)/10)*1.7                                       
              if(agi.lt.4505.)statax=0.                                         
            endif                                                               
            if(d(8).ge.2.and.agi.le.5100.) then                              
              statax=((agi-4990.)/10)*1.1                                       
              if(agi.lt.5004.)statax=0.                                         
            endif                                                               
          endif                                                                 
      endif 
c low income tax table after 1991:numbers approximate w/in $10                  
c for years 1998-2002 NOTE: The standard deduction and                          
c the working taxpayer credit are incorporated into                             
c the low income tax table.                                                     
c The rows of 2019 and 2020 hold whole dollars.
      rowagi=dint(agi+.5d0)
      if(sep.eq.1.and.law.ge.1991)then                                          
        if(mst.eq.1) then                                                       
c 1997 and before single                                                        
         if(law.le.1997) then                                                   
          if(agi.le.5550) statax=0.                                             
          if(agi.gt.5550.and.agi.le.8400)statax = 26 + (agi-5500)*.01           
          if(agi.gt.8400.and.agi.le.11400)statax=106+(agi-8400)*.02
c 1998 - 2006 single                                                            
         else if(law.ge.1998.and.law.le.2006) then                              
          if(agi.le.7800) statax = 0.                                           
c Keep the printed jumps at $8,000 and $9,300.
          if(agi.gt.7800.and.agi.le.8000)
     &     statax=21d0+(agi-7800)*.01d0
          if(agi.gt.8000.and.agi.le.9300)
     &     statax=32.5d0+(agi-8000)*.015d0
          if(agi.gt.9300.and.agi.le.11400)
     &     statax=77d0+(agi-9300)*.022d0
c 2007 single                                                                   
         else if(law.eq.2007) then                                              
          if(agi.le.10200) statax = 0.                                          
          if(agi.gt.10200.and.agi.le.13500)statax = 29.+                        
     &    (agi-10200)*.073939394                                                
c 2008 single                                                                   
         else if(law.eq.2008) then                                              
          if(agi.le.10506) statax = 0.                                          
          if(agi.gt.10506.and.agi.le.13900)statax = 33. +                       
     &    (agi-10506)*.07424867                                                 
c 2009 single                                                                   
         else if(law.eq.2009) then                                              
          if(agi.le.10526) statax = 0.                                          
          if(agi.gt.10526.and.agi.le.13800)statax = 32. +                       
     &    (agi-10526)*.068                                                      
c 2010 single                                                                   
         else if(law.eq.2010) then                                              
          if(agi.le.10681) statax = 0.                                          
          if(agi.gt.10681.and.agi.le.14000)statax = 33. +                       
     &    (agi-10681)*.075                                                      
c 2011 single                                                                   
         else if(law.eq.2011) then                                              
          if(agi.le.10940) statax = 0.                                          
          if(agi.gt.10940.and.agi.le.14400)statax = 35. +                       
     &    (agi-10940)*.075                                                      
c 2012 single                                                                   
         else if(law.eq.2012) then                                              
          if(agi.le.11221) statax = 0.                                          
          if(agi.gt.11221.and.agi.le.14800)statax = 36. +                       
     &    (agi-11220)*.075                                                      
c 2013 single                                                                   
         else if(law.eq.2013) then                                              
          if(agi.le.11411) statax = 0.                                          
          if(agi.gt.11411.and.agi.le.15100)statax = 37. +                       
     &    (agi-11410)*.075                                                      
c 2014 single                                                                   
         else if(law.eq.2014) then                                              
          if(agi.le.11591) statax = 0.                                          
          if(agi.gt.11591.and.agi.le.15200)statax = 36. +                       
     &    (agi-11591)*.076                                                      
c 2015 single                                                                   
         else if(law.eq.2015) then                                              
          if(agi.le.11643) statax = 0.                                          
          if(agi.gt.11643.and.agi.le.15100)statax = 35. +                       
     &    (agi-11643)*.073                                                      
c 2016 single                                                                   
         else if(law.eq.2016) then                                              
          if(agi.le.11736) statax = 0.                                          
          if(agi.gt.11736.and.agi.le.15200)statax = 35. +                       
     &    (agi-11736)*.073                                                      
c 2017 single                                                                   
         else if(law.eq.2017) then                                              
          if(agi.lt.11970) statax = 0.                                          
          if(agi.ge.11970.and.agi.le.15500)statax = 36. +                       
     &    (agi-11970)*.07365                                                    
c 2018 single                                                                   
         else if(law.eq.2018) then                                              
          if(agi.lt.12260) statax = 0.                                          
          if(agi.ge.12260.and.agi.le.15900)statax = 37. +                       
     &    (agi-12260)*.0739                                                     
c 2019 single                                                                   
         else if(law.eq.2019) then                                              
          if(rowagi.le.12492) statax = 0.                                          
          if(rowagi.gt.12492.and.agi.le.14900)statax = 25. +                       
     &    (agi-12492)*.0692                                                     
c 2020 single                                                                   
         else if(law.eq.2020) then                                              
          if(rowagi.lt.12675) statax = 0.                                          
          if(rowagi.ge.12675.and.agi.le.15200)statax = 26. +                       
     &    (agi-12675)*.0693                                                     
c 2021 single                                                                   
         else if(law.ge.2021) then   
          stax=statax   
                                        
          if(agi.lt.13054) statax = 0.                                          
          if(agi.ge.13054.and.agi.le.15700)statax = 27. +                       
     &    (agi-13054)*.0688
          statax=min(stax,statax)                                                     
         endif                                                                  
        else if(mst.eq.2.or.mst.eq.5) then                                      
c 1997 and before married                                                       
         if(law.le.1997) then                                                   
          if(agi.le.10000) statax = 0.                                          
          if(agi.gt.10000.and.agi.le.13000)statax = 71. +                       
     &    (agi-10000)*.01467                                                    
          if(agi.gt.13000.and.agi.le.16200)statax = 230. +                      
     &    (agi-13000)*.03                                                       
c 1998 - 2006 married                                                           
         else if(law.ge.1998.and.law.le.2006) then                              
           if(agi.le.15500) then                                                
              statax = 0.                                                       
           else if(agi.le.16000..and.agi.gt.15500) then                         
              statax = 78.5+(agi-15500)*.015                                    
           else if(agi.le.16200..and.agi.gt.16000) then                         
              statax = 114.+(agi-16000)*.02                                     
           endif                                                                
c 2007 married                                                                  
         else if(law.eq.2007) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.17200) then                                              
                statax = 0.                                                     
             else if(agi.gt.17200.and.agi.le.21400) then                        
                statax = 66. + (agi-17200.)*.1121412857                         
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.20700.) then                                             
                statax = 0.                                                     
             else if(agi.gt.20700..and.agi.le.26700) then                       
                statax = 97. + (agi-20700)*.123333                              
             endif                                                              
           endif                                                                
c 2008 married                                                                  
         else if(law.eq.2008) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.17716.) then                                             
                statax = 0.                                                     
             else if(agi.gt.17716.and.agi.le.22000) then                        
                statax = 74. + (agi-17716)*.112745098                           
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.21321.) then                                             
                statax = 0.                                                     
             else if(agi.gt.21321..and.agi.le.27400) then                       
                statax = 107. + (agi-21321)*.124198                             
             endif                                                              
           endif                                                                
c 2009 married                                                                  
         else if(law.eq.2009) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.17749.) then                                             
                statax = 0.                                                     
             else if(agi.gt.17749..and.agi.le.21900) then                       
                statax = 73. + (agi-17749.)*.113                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.21361.) then                                             
                statax = 0.                                                     
             else if(agi.gt.21361..and.agi.le.27400) then                       
                statax = 107. + (agi-21362.)*.1235                              
             endif                                                              
           endif                                                                
c 2010 married                                                                  
         else if(law.eq.2010) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.18011.) then                                             
                statax = 0.                                                     
             else if(agi.gt.18011..and.agi.le.22400) then                       
                statax = 76. + (agi-18011.)*.11255                              
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.21676.) then                                             
                statax = 0.                                                     
             else if(agi.gt.21676.and.agi.le.27800) then                        
                statax = 108. + (agi-21676)*.124755                             
             endif                                                              
           endif                                                                
c 2011 married                                                                  
         else if(law.eq.2011) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.18448.) then                                             
                statax = 0.                                                     
             else if(agi.gt.18448.and.agi.le.22900) then                        
                statax = 78. + (agi-18448.)*.1137                               
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.22202) then                                              
                statax = 0.                                                     
             else if(agi.gt.22202.and.agi.le.28700) then                        
                statax = 112. + (agi-22202)*.1243                               
             endif                                                              
           endif                                                                
c 2012 married                                                                  
         else if(law.eq.2012) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.18922.) then                                             
                statax = 0.                                                     
             else if(agi.gt.18922.and.agi.le.23600) then                        
                statax = 81. + (agi-18922.)*.113                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.22773) then                                              
                statax = 0.                                                     
             else if(agi.gt.22773.and.agi.le.29400) then                        
                statax = 116. + (agi-22773)*.1257                               
             endif                                                              
           endif                                                                
c 2013 married                                                                  
         else if(law.eq.2013) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.19243.) then                                             
                statax = 0.                                                     
             else if(agi.gt.19243.and.agi.le.24000) then                        
                statax = 83. + (agi-19243.)*.115                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             rowagi=agi
             if(mst.eq.2.and.extnd(88).ge.1d0)
     &          rowagi=wdollar(rawagi-armill(d),d)
             if(rowagi.le.23159) then
                statax = 0.
             else if(rowagi.le.29900) then
c Printed rows rise by $11.50 per $100 up to $24,700 (a half dollar
c is dropped) and by $13 after it. The default follows both slopes.
                if(mst.eq.2.and.extnd(88).ge.1d0) then
                   irow=max(0,ceiling((rowagi-23200)/100))
                   statax=aint(118.5d0+11.5d0*irow)
                   if(irow.gt.15) statax=303+13*(irow-16)
                else
                   statax = 118. + (agi-23159)*.115
                   if(mst.eq.2) statax=max(statax,
     &                303d0+(agi-24750.5d0)*.13d0)
                endif
             endif                                                              
           endif                                                                
c 2014 married                                                                  
         else if(law.eq.2014) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.19547.) then                                             
                statax = 0.                                                     
             else if(agi.gt.19547.and.agi.le.24400) then                        
                statax = 84. + (agi-19547.)*.114                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.23525) then                                              
                statax = 0.                                                     
             else if(agi.gt.23525.and.agi.le.30400) then                        
                statax = 120. + (agi-23525.)*.125                               
             endif                                                              
           endif                                                                
c 2015 married                                                                  
         else if(law.eq.2015) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.19635.) then                                             
                statax = 0.                                                     
             else if(agi.gt.19635.and.agi.le.24200) then                        
                statax = 79. + (agi-19635.)*.112                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.23631) then                                              
                statax = 0.                                                     
             else if(agi.gt.23631.and.agi.le.30200) then                        
                statax = 114. + (agi-23631.)*.1267                              
             endif                                                              
           endif                                                                
c 2016 married                                                                  
         else if(law.eq.2016) then                                              
           if(d(8).le.1) then                                                
             if(agi.le.19793.) then                                             
                statax = 0.                                                     
             else if(agi.gt.19793.and.agi.le.24300) then                        
                statax = 80. + (agi-19793.)*.1138                               
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.23821) then                                              
                statax = 0.                                                     
             else if(agi.gt.23821.and.agi.le.30500) then                        
                statax = 116. + (agi-23821.)*.12                                
             endif                                                              
           endif                                                                
c 2017 married                                                                  
         else if(law.eq.2017) then                                              
           if(d(8).le.1) then                                                
             if(agi.lt.20187) then                                              
                statax = 0.                                                     
             else if(agi.ge.20187.and.agi.le.24800) then                        
                statax = 82. + (agi-20187.)*.1136                               
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.lt.24295) then                                              
                statax = 0.                                                     
             else if(agi.ge.24295.and.agi.le.31000) then                        
                statax = 118. + (agi-24295.)*.121                               
             endif                                                              
           endif                                                                
c 2018 married                                                                  
         else if(law.eq.2018) then                                              
           if(d(8).le.1) then                                                
             if(agi.lt.20675) then                                              
                statax = 0.                                                     
             else if(agi.ge.20675.and.agi.le.25500) then                        
                statax = 85. + (agi-20675.)*.11337                              
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(agi.le.24882) then                                              
                statax = 0.                                                     
             else if(agi.gt.24882.and.agi.le.31800) then                        
                statax = 122. + (agi-24882.)*.1208                              
             endif                                                              
           endif                                                                
c 2019 married                                                                  
         else if(law.eq.2019) then                                              
           if(d(8).le.1) then                                                
             if(rowagi.le.21067) then                                              
                statax = 0.                                                     
             else if(rowagi.gt.21067.and.agi.le.24800) then                        
                statax = 66. + (agi-21067.)*.102                                
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(rowagi.le.25355) then                                              
                statax = 0.                                                     
c The printed tax jumps from 261 to 450 after 27,000.
             else if(rowagi.gt.25355.and.rowagi.le.27000) then
                statax = 95. + (agi-25355.)*.10091
             else if(rowagi.gt.27000.and.agi.le.30800) then
                statax = 450. + (agi-27001.)*.11687
             endif                                                              
           endif                                                                
c 2020 married                                                                  
         else if(law.eq.2020) then                                              
           if(d(8).le.1) then                                                
             if(rowagi.lt.21375) then                                              
                statax = 0.                                                     
             else if(rowagi.ge.21375.and.agi.le.25200) then                        
                statax = 67. + (agi-21375.)*.1033                               
             endif                                                              
           else if(d(8).ge.2) then                                           
             if(rowagi.lt.25726) then                                              
                statax = 0.                                                     
c The printed tax jumps from 253 to 445 after 27,300.
             else if(rowagi.ge.25726.and.rowagi.le.27300) then
                statax = 97. + (agi-25726.)*.09911
             else if(rowagi.gt.27300.and.agi.le.31300) then
                statax = 445. + (agi-27301.)*.11703
             endif                                                              
           endif                                                                
c 2021 married                                                                  
         else if(law.eq.2021) then                                              
            agix = agi - 2.d-3
            if(int(d(8)).le.1) then
               if(agix.le.22015.d0) then
                  istep = 1
               elseif(agix.le.22100.d0) then
                  istep = 2
               else
                  over = agix-22100.d0
                  istep = min(43,2+int(ceiling(over/100.d0)))
               endif
               taxlo = tlo21j1(istep)
            else 
               if(agix.le.26496.d0) then
                  istep = 1
               elseif(agix.le.26500.d0) then
                  istep = 2
               else
                  over = agix-26500.d00
                  istep = min(60,2+int(ceiling(over/100.d0)))
               endif
               taxlo = tlo21j2(istep)
            endif
c           use AR low-income table tax only if beneficial and filing jointly
            staxlo = min(statxj,taxlo)
            if(statxs.lt.staxlo) then
               joint = 0
               statax = statxs
            else
               statax = staxlo
            endif
         endif                                                                  
        else if(mst.eq.4.or.mst.eq.7) then                                      
c 1997 and before hoh                                                           
         if(law.le.1997) then                                                   
           if(agi.le.7200.) then                                                
             statax=0.                                                          
           else if(agi.le.11600..and.agi.gt.7200) then                          
             statax=42.+max(0.0d0,agi-7400)*.0119                               
           else if(agi.le.16200..and.agi.gt.11600) then                         
             statax=189.+(agi-11600)*.03                                        
           endif                                                                
c 1998-2006 hoh                                                                 
         else if (law.ge.1998.and.law.le.2006) then                             
           if(agi.le.12100.) then                                               
              statax = 0.                                                       
           else if(agi.le.13000..and.agi.gt.12100) then                         
              statax = 41.+(agi-12100)*.01                                      
           else if(agi.le.15200.and.agi.gt.13000) then                          
               statax = 82.5+(agi-13000)*.015                                   
           else if(agi.le.16200.and.agi.gt.15200) then                          
               statax = 200.5+(agi-15200)*.025                                  
           endif                                                                
c 2007 hoh                                                                      
         else if (law.eq.2007) then                                             
           if(agi.le.14500.) then                                               
              statax = 0.                                                       
           else if(agi.gt.14500..and.agi.le.19000) then                         
              statax = 59. + (agi-14500.)*.102666                               
           endif                                                                
c 2008 hoh                                                                      
         else if (law.eq.2008) then                                             
           if(agi.le.14935.) then                                               
              statax = 0.                                                       
           else if(agi.gt.14935..and.agi.le.19400) then                         
              statax = 67. + (agi-14935.)*.103471                               
           endif                                                                
c 2009 hoh                                                                      
         else if (law.eq.2009) then                                             
           if(agi.le.14963.) then                                               
              statax = 0.                                                       
           else if(agi.gt.14963..and.agi.le.19300) then                         
              statax = 66. + (agi-14963.)*.104                                  
           endif                                                                
c 2010 hoh                                                                      
         else if (law.eq.2010) then                                             
           if(agi.le.15184) then                                                
              statax = 0.                                                       
           else if(agi.gt.15184..and.agi.le.19600) then                         
              statax = 67. + (agi-15184)*.1046                                  
           endif                                                                
c 2011 hoh                                                                      
         else if (law.eq.2011) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.15552) then                                              
                statax = 0.                                                     
             else if(agi.gt.15552.and.agi.le.20200) then                        
                statax = 70. + (agi-15552)*.104                                 
             endif                                                              
           else                                                                 
             if(agi.le.18539.) then                                             
                statax = 0.                                                     
             else if(agi.gt.18539..and.agi.le.22900) then                       
                statax = 97. + (agi-18540)*.1365                                
             endif                                                              
           endif                                                                
c 2012 hoh                                                                      
         else if (law.eq.2012) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.15952.) then                                             
                statax = 0.                                                     
             else if(agi.gt.15952.and.agi.le.20800) then                        
                statax = 72. + (agi-15952)*.104                                 
             endif                                                              
           else                                                                 
             if(agi.le.19016) then                                              
                statax = 0.                                                     
             else if(agi.gt.19016.and.agi.le.23500) then                        
                statax = 100. + (agi-19016)*.136                                
             endif                                                              
           endif                                                                
c 2013 hoh                                                                      
         else if (law.eq.2013) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.16223.) then                                             
                statax = 0.                                                     
             else if(agi.gt.16223.and.agi.le.21200) then                        
                statax = 74. + (agi-16223)*.105                                 
             endif                                                              
           else                                                                 
             if(agi.le.19338) then                                              
                statax = 0.                                                     
             else if(agi.gt.19338.and.agi.le.23900) then                        
                statax = 102. + (agi-19338)*.135                                
             endif                                                              
           endif                                                                
c 2014 hoh                                                                      
         else if (law.eq.2014) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.16479.) then                                             
                statax = 0.                                                     
             else if(agi.gt.16479.and.agi.le.21400) then                        
                statax = 74. + (agi-16479)*.104                                 
             endif                                                              
           else                                                                 
             if(agi.le.19644) then                                              
                statax = 0.                                                     
             else if(agi.gt.19644.and.agi.le.24200) then                        
                statax = 103. + (agi-19644)*.137                                
             endif                                                              
           endif                                                                
c 2015 hoh                                                                      
         else if (law.eq.2015) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.16553.) then                                             
                statax = 0.                                                     
             else if(agi.gt.16553.and.agi.le.21300) then                        
                statax = 71. + (agi-16553)*.103                                 
             endif                                                              
           else                                                                 
             if(agi.le.19733) then                                              
                statax = 0.                                                     
             else if(agi.gt.19733.and.agi.le.24200) then                        
                statax = 99. + (agi-19733)*.139                                 
             endif                                                              
           endif                                                                
c 2016 hoh                                                                      
         else if (law.eq.2016) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.16686.) then                                             
                statax = 0.                                                     
             else if(agi.gt.16686.and.agi.le.21400) then                        
                statax = 72. + (agi-16686)*.105                                 
             endif                                                              
           else                                                                 
             if(agi.le.19891) then                                              
                statax = 0.                                                     
             else if(agi.gt.19891.and.agi.le.24300) then                        
                statax = 100. + (agi-19891)*.139                                
             endif                                                              
           endif                                                                
c 2017 hoh                                                                      
         else if (law.eq.2017) then                                             
           if(d(8).le.1) then                                                
             if(agi.lt.17019) then                                              
                statax = 0.                                                     
             else if(agi.ge.17019.and.agi.le.22000) then                        
                statax = 74. + (agi-17019)*.1024                                
             endif                                                              
           else                                                                 
             if(agi.lt.20287) then                                              
                statax = 0.                                                     
             else if(agi.ge.20287.and.agi.le.24800) then                        
                statax = 102. + (agi-20287)*.139                                
             endif                                                              
           endif                                                                
c 2018 hoh                                                                      
         else if (law.eq.2018) then                                             
           if(d(8).le.1) then                                                
             if(agi.le.17430) then                                              
                statax = 0.                                                     
             else if(agi.gt.17430.and.agi.le.22500) then                        
                statax = 76. + (agi-17430)*.1026                                
             endif                                                              
           else                                                                 
             if(agi.le.20777) then                                              
                statax = 0.                                                     
             else if(agi.gt.20777.and.agi.le.25400) then                        
                statax = 105. + (agi-20777)*.138                                
             endif                                                              
           endif                                                                
c 2019 hoh                                                                      
         else if (law.eq.2019) then                                             
           if(d(8).le.1) then                                                
             if(rowagi.le.17761) then                                             
                statax = 0.                                                     
             else if(rowagi.gt.17761.and.agi.le.21600) then                        
                statax = 58. + (agi-17761)*.093                                 
             endif                                                              
           else                                                                 
             if(rowagi.le.21172) then                                             
                statax = 0.                                                     
             else if(rowagi.gt.21172.and.agi.le.24800) then                        
                statax = 81. + (agi-21172)*.123                                 
             endif                                                              
           endif                                                                
c 2020 hoh                                                                      
         else if (law.eq.2020) then                                             
           if(d(8).le.1) then                                                
             if(rowagi.lt.18021) then                                             
                statax = 0.                                                     
             else if(rowagi.ge.18021.and.agi.le.22000.) then                       
                statax = 59. + (agi-18021)*.0922                                
             endif                                                              
           else                                                                 
             if(rowagi.lt.21482) then                                              
                statax = 0.                                                     
             else if(rowagi.ge.21482.and.agi.le.25100) then                        
                statax = 83. + (agi-21482)*.123                                 
             endif                                                              
           endif                                                                
c 2021 hoh                                                                      
         else if (law.eq.2021) then
           stax=statax                                             
           if(d(8).le.1) then                                                
             if(agi.lt.18561) then                                              
                statax = 0.                                                     
             else if(agi.ge.18561.and.agi.le.22600.) then                       
                statax = 62. + (agi-18561)*.093                                 
             endif                                                              
           else                                                                 
             if(agi.lt.22125) then                                              
                statax = 0.                                                     
             else if(agi.ge.22125.and.agi.le.26000) then                        
                statax = 86. + (agi-22125)*.17                                  
             endif                                                              
           endif                                                                
         statax=min(stax,statax)                                                                       
                                                                                
         endif                                                                  
        endif                                                                   
      endif
c Low Income Tax Tables (writes over standard results)
      if(law.ge.2022) then
         lifs=m
         idep=int(min(d(8),2.d0))
         y1=ylow(1,idep,lifs,law)
         y2=ylow(2,idep,lifs,law)
         if(taxinc.gt.y1.and.taxinc.lt.y2) then 
           c1=ylow(3,idep,lifs,law)
           c2=ylow(4,idep,lifs,law)
           statax=max(0.d0,(taxinc-y1)*((c2-c1)/(y2-y1)))
         endif
      endif
c Use the same dollar that passed the end test above.
      if(sep.eq.1.and.in(law,1998,2006).and.extnd(88).ge.1d0.and.
     &   statax.lt.1d19.and..not.older) then
         irow=ceiling(min(42d0,max(0d0,(agi-top98(isize))/100d0)))
         statax=tax98(irow,isize)
      endif
c Act 95 of 1991, sec. 2(c), closes the table to users of the $6,000
c exemption. Act 785 of 1993, sec. 6, bars itemizers too, so a filer
c who takes the table gives up his items. The exemption of sec. 2(a)
c is not the table: no tax up to 5550 single, 10000 joint, 7150 head.
      if(law.ge.1991.and.penexc.gt.0d0.and..not.older) then
        top=7150d0
        if(mst.eq.1) top=5550d0
        if(mst.eq.2) top=10000d0
        if(.not.early.or.statax.gt.0d0.or.
     &     wcent(rowinc+back,d).gt.top) statax=1d20
      endif
c Income from all sources, taxed or not, must fall within the
c table (Ark. Code 26-51-301(g), new in Act 195 of 2007). For
c 2003-06 only the booklets have that rule. By Act 328 the end of
c the table is tested on gross income, in the rows above.
      if(in(law,2007,2020).and..not.older) then
c Start before losses, then add exempt benefits. Keep AGI for
c the row and leave transfers to aidends.
         rawtot=arinc+d(91)
         if(.not.in(law,2018,2019)) rawtot=rawtot+d(82)
         total=wcent(rawtot,d)
c Keep cents for the separate transfer test.
         endinc=total
         if(extnd(88).ge.1d0) endinc=wdollar(rawtot,d)
c The booklets end the table at its last printed row. The act's own
c limit is often higher, and between the two it isn't settled which
c one counts. So transfers end the table only above both.
         edge=tabend(iend,law)
         if(law.ge.2008) edge=max(edge,actend(iend,law))
         if(iend.eq.5.and.law.eq.2013) edge=edge+100d0
c Each trial of the pension exemption has its own total.
         ntrial=lone
         if(spec65) ntrial=3
         if(giveup) ntrial=4
c The act's limit for 2007 is "less than", the booklet's isn't.
         rowend=tabend(iend,law)
         if(law.eq.2007) rowend=rowend-.01d0
         if(aidends(d,total,edge,rowend,ntrial).or.
     &      endinc.gt.tabend(iend,law))
     &      statax=1d20
      endif
c Ark. Code 26-51-301 through 2006 opens the table to single people,
c couples filing jointly and heads. "All other persons" pay the
c regular rates (f)(2). Its heads are those of IRC 2(b), which leaves
c out surviving spouses. The 2003-06 booklets put them in the
c couples' column. The act decides.
      if(widow.and.in(law,2003,2006)) statax=1d20
      agi=rawagi
c The 2003 and 2004 table instructions add the 3% surcharge.
c Filers may use the regular table (booklets, 1997-2020).
      if(in(law,2003,2004)) statax=1.03d0*statax
      if(statax.gt.regtax.and.(law.ge.1991.or.statax.gt.1d19)) then
         statax=regtax
      else
c The table wins, so the working taxpayer credit isn't used.
         work=0d0
         used=0d0
      endif
      if(keep.and.law.ge.1991.and.taxinc.gt.25000d0) statax=statax-
     &   .01d0*min(taxinc-25000d0,15000d0,max(0d0,capgn))
      taxbc=statax+used

c Acts 20 of 1957 and 382 of 1987, sec. 24. The single credit
c and the credit for claiming a dependent are separate.
      if(law.le.1986) then                                                      
        gcred=17.50*(m+d(9)+d(10))+6.*d(8)
      else                                                                      
        gcred=pcr(law)*(m+d(9)+d(10)+d(8))
        if(mst.eq.4.or.mst.eq.7) gcred=gcred+pcr(law)                           
ctapenade does this make an unnecessary notch? what about small pension?
c        if(d(20)+d(72).eq.0.d0.and.d(9).gt.0.d0)                       
c     &  gcred = gcred + pcr(law)
      endif    
           

c Non-refundable Child Care Credit AR2441
c general cases
      if(in(law,0,1975)) then
         chcr=0d0
      elseif(d(101).eq.2021) then
c Option 79 must not import the temporary federal expansion.
         base=arcare(d,c,extnd(88).ge.1d0)
         if(extnd(88).ge.1d0) base=wdollar(base,d)
         chcr=merge(.1d0,.2d0,law.le.1997)*base
         if(extnd(88).ge.1d0) chcr=wdollar(chcr,d)
         chcr=chcr*max(0d0,1d0-extnd(57))
      elseif(in(law,1976,1997)) then
         chcr=max(0d0,.1d0*c(53))
c Act 787 of 2011 sections 33 and 36 update section 21 in 2011.
      elseif(in(law,2009,2010)) then
         chcr=.2d0*c(246)
      elseif(law.ge.1998) then
         chcr=max(0d0,.2d0*c(53))
      endif
c special cases
      if(law.eq.1982) then 
         chcr=min(chcr,40d0*min(2,nfedcare(d)))
      endif

c Inflationary Relief Income Tax Credit Worksheet (2022+)
      relief=0.d0
      if(law.eq.2022)relief=max(0.d0,m*150.d0-
     & max(0.d0,(taxinc-m*87000.d0)/100.d0))
c addcrd extended to singles in 2022
      addcrd=0.d0
      if(law.ge.2022) then 
         a1=addcr(1,law)
         a2=addcr(2,law)
         a3=addcr(3,law)
         if(mfsep.and.d(7).eq.2) then
            addcrd=max(0.d0,a2-max(0.d0,(taxinh-a1))*a3)
            addcrd=max(0.d0,a2-max(0.d0,(taxinw-a1))*a3)+addcrd
         else 
            addcrd=max(0.d0,a2-max(0.d0,(taxinc-a1))*a3)
       endif
      endif
      credit=chcr+gcred+relief+addcrd
      if(spec65) then 
        exemp=d(9)*pcr(law)
        credit=credit+exemp
      elseif(lone.gt.0.and.d(207-lone).ge.65) then
c The credit is for the spouse who doesn't claim the exemption.
        exemp=pcr(law)
        credit=credit+exemp
      else
        exemp=0.d0
      endif
c      if(spec65) credit=credit+exemp
      statax=max(statax-credit,0.0d0)
      credit=credit+work
      return                                                                    
      end                                                                       

c Untaxed transfers count too, so they can end the use of the table.
c The form is in whole dollars. Where rounding its lines could keep
c the total within the table, leave the transfers out. A marginal
c step changes that only if the form is certain at both ends, or
c after more than two dollars. row is the last printed row's end. If
c the total is past it at both ends, the step changes nothing.
      logical function aidends(d,total,tabend,row,ntrial)
      implicit none
      double precision d(255),total,tabend,fdiff,wages,x,room,own
      double precision armill,busi
      double precision row,form
      integer mtr,i,item(27),sure,ntrial,held,base,n
      logical past
      logical, save :: past0(0:4)=.false.
      common/mtrstep/fdiff,mtr
      common/arheld/held(0:4)
      double precision xin
      common/xcom/xin(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      data item/12,14,17,20,21,41,68,70,72,79,82,91,
     &  211,212,213,214,215,216,19,23,24,73,74,75,76,77,78/
      own=total+dnint(1d2*max(0d0,d(41)))/1d2
      room=0d0
      busi=0d0
c Entries can have fractions of a cent, and several of them can add
c up to a cent. So any entry that isn't in whole dollars gives room.
      wages=d(85)+d(86)
      if(abs(wages-anint(wages)).gt.1d-6) room=.5d0
c form is the total of the lines in whole dollars.
      form=own+anint(wages)-wages
      do i=1,27
         x=d(item(i))
         if(item(i).eq.12) x=x-armill(d)
c artax cleared S corporation income, which is in Schedule E.
         if(item(i).eq.213.and.isexe) x=xin(28)
         if(abs(x-anint(x)).gt.1d-6) room=room+.5d0
         if(item(i).ne.216) form=form+anint(x)-x
         if(item(i).eq.17.or.(item(i).ge.211.and.item(i).ne.213.and.
     &      item(i).le.215)) busi=busi+abs(x)
      enddo
c Schedule SE rounds its own lines, and half of the tax comes off.
      if(busi.gt..004d0) room=room+1.5d0
c 1: the total is over the end, -1: within the table, 0: not certain
      sure=0
      if(own.gt.tabend+room+.001d0) sure=1
      if(own.le.tabend-room+.001d0) sure=-1
      if(d(41).le.0d0) sure=-1
c A step into a pension can bring a trial that the return didn't have.
c arcalc clears held (9) before each return.
      n=ntrial
      if(held(n).eq.9) n=0
      base=held(n)
      past=max(own,form).gt.row+.001d0
c A step down from past the end that is within the last row, in cents
c and in whole dollars, reaches the table.
      if(base.eq.1.and.sure.eq.0.and.fdiff.lt.0d0.and..not.past)
     &   sure=-1
      if(fdiff.eq.0d0) then
         held(ntrial)=sure
         past0(ntrial)=past
      elseif(base.ne.9.and.(sure.eq.0.or.(past.and.past0(n)).or.
     &   (base.eq.0.and.abs(fdiff).le.2d0))) then
         sure=base
      endif
      aidends=sure.eq.1
      end
