                                                      
      subroutine dctax77(d,c, statax,law)
c guessed bbrack,xmp
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,dcelc,lowok
      common/mrhc/mrh
      common/xcom/xa(55)
      dimension xmp(1977:last)
c  ylowj,ylows,ylowh through 2017(2018+ Low Income tax crd eliminated)          
      dimension ylowj(0:4,1987:2017),xtra(1987:2017)                            
      dimension ylows(0:2,1987:2017), ylowh(0:2,1987:2017)                      
      dimension v(255),cc(255)
      dimension d(255),c(255),aif92(1992:2012)                          
      dimension tab77(2,10), tab87(2,3), tab88(2,3)                             
     &,tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab12(2,4)        
     &,tab15(2,5),tab16(2,6),tab22(2,7)                                                    
      dimension bbrack(3,2018:last),zbrmin(2018:last)                           
      integer dx2,sep                                                           
      dimension reic(2000:last)
      integer lowtab(10,56),irow,nex
c 2014 single, head of household, joint.
      data ((lowtab(i,irow),i=1,10),irow=1,11)/
     & 171,261,349,459,591,726,858,993,1125,1260,
     & 165,253,343,447,582,714,849,981,1116,1248,
     & 157,247,335,438,570,705,837,972,1077,1239,
     & 219,307,397,528,663,795,930,1062,1197,1329,
     & 211,301,389,519,651,786,918,1053,1185,1320,
     & 205,293,383,507,642,774,909,1041,1176,1308,
     &   0,355,447,582,714,849,981,1116,1248,1383,
     &   0,321,417,549,684,816,951,1083,1218,1350,
     &   0,301,389,519,651,786,918,1053,1185,1320,
     &   0,279,368,486,621,753,888,1020,1155,1287,
     &   0,258,347,456,588,723,855,990,1122,1257/
c 2015 in the same order, then separate. Survivors use joint.
      data ((lowtab(i,irow),i=1,10),irow=12,25)/
     & 133,223,311,402,534,669,801,936,1068,1203,
     & 125,213,303,391,522,654,789,921,1056,1188,
     & 115,205,293,383,507,642,774,909,1041,1176,
     & 129,217,307,395,528,660,795,927,1062,1194,
     & 119,209,297,387,513,648,780,915,1047,1182,
     & 111,199,289,377,501,633,768,900,1035,1167,
     &   0,349,456,591,723,858,990,1125,1257,1392,
     &   0,327,426,558,693,825,960,1092,1227,1359,
     &   0,307,395,528,660,795,927,1062,1194,1329,
     &   0,285,375,495,630,762,897,1029,1164,1296,
     &   0,265,353,465,597,732,864,996,1131,1266,
     & 133,223,311,402,534,669,801,936,1068,1203,
     & 113,201,291,379,504,636,771,903,1038,1170,
     &  91,181,269,359,471,606,738,873,1005,1140/
c 2016 and 2017, D-40 booklets page 17, in the 2015 order.
      data ((lowtab(i,irow),i=1,10),irow=26,39)/
     & 135,227,317,414,549,687,822,960,1095,1233,
     & 127,217,309,399,537,672,810,945,1083,1218,
     & 117,209,299,391,522,660,795,933,1068,1206,
     & 133,223,315,408,546,681,819,954,1092,1227,
     & 123,215,305,397,531,669,804,942,1077,1215,
     & 115,205,297,387,519,654,792,927,1065,1200,
     &   0,353,465,603,738,876,1011,1149,1284,1422,
     &   0,331,435,570,708,843,981,1116,1254,1389,
     &   0,311,402,540,675,813,948,1086,1221,1359,
     &   0,289,381,507,645,780,918,1053,1191,1326,
     &   0,269,359,477,612,750,885,1023,1158,1296,
     & 135,227,317,414,549,687,822,960,1095,1233,
     & 115,205,297,387,519,654,792,927,1065,1200,
     &  93,185,273,367,486,624,759,897,1032,1170/
      data ((lowtab(i,irow),i=1,10),irow=40,53)/
     & 119,211,301,393,525,663,798,936,1071,1209,
     & 111,201,293,383,513,648,786,921,1059,1194,
     & 101,193,283,375,498,636,771,909,1044,1182,
     &  83,173,265,355,471,606,744,879,1017,1152,
     &  73,165,255,347,456,594,729,867,1002,1140,
     &  65,155,247,337,444,579,717,852,990,1125,
     &   0,279,371,492,630,765,903,1038,1176,1311,
     &   0,259,349,462,597,735,870,1008,1143,1281,
     &   0,237,329,429,567,702,840,975,1113,1248,
     &   0,217,307,399,534,672,807,945,1080,1218,
     &   0,195,287,377,504,639,777,912,1050,1185,
     & 119,211,301,393,525,663,798,936,1071,1209,
     &  99,189,281,371,495,630,768,903,1041,1176,
     &  77,169,259,351,462,600,735,873,1008,1146/
c 2014 separate, D-40 booklet page 13.
      data ((lowtab(i,irow),i=1,10),irow=54,56)/
     & 255,344,439,582,715,849,984,1116,1251,1383,
     & 248,336,438,573,705,840,972,1107,1239,1374,
     & 241,329,429,561,696,828,963,1095,1230,1362/
      dimension zbrmindep(2018:last)
c Dependent filer worksheet line 2 (D-40 booklets 2018-2024):
c earned income plus 350 (2018-21), 400 (2022-23), 450 (2024).
      data zbrmindep/4*350d0,2*400d0,2*450d0/
c      dimension astd(2018:2025)
c      data astd/65,70,64,64,64,62,65,64/

      dimension chcrklim(3,2018:last)
c Schedule ELC per child, full limit and separate return limit.
      data chcrklim/
     8  1000,750000,375000, 1000,150000,75000,
     &  1010,151900,75900, 1020,153400,76700,
     2  1045,157200,78600, 1115,167400,83700,
     4  1160,174300,87100, 1200,180100,90000/

                      
      data reic/
     & .1d0,4*.25d0,3*.35d0,7*.4d0,7*.4d0,2*.7d0,.85d0,
     5 1.00d0/
      data bbrack/1600.d0,1300.d0,1600.d0, 1650.d0,1300.d0,1650.d0,             
     &            1650.d0,1300.d0,1650.d0, 1700.d0,1350.d0,1700.d0,
     2            1750.d0,1400.d0,1750.d0, 1850.d0,1500.d0,1850.d0,
     4            1950.d0,1550.d0,1950.d0, 2000.d0,1600.d0,2000.d0/
      data zbrmin/1050.d0,3*1100.d0,1150.d0,1250d0,1300d0,1350d0/
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     & 4000.0d0,  5.0d0,                                                        
     &  5000.0d0, 6.0d0, 10000.0d0, 7.0d0, 13000.0d0, 8.0d0, 17000.0d0,         
     & 9.0d0, 25000.0d0, 10.0d0,                                                
     &  1.e20, 11.0d0/                                                          
  

      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 9.50d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20, 9.50d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.30d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.00d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20, 8.70d0/           
      data tab07/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20, 8.50d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        
      data aif92/                                                               
     &   1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.212d0,             
     &   1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.395d0,             
     &   1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.668d0,             
     & 2*1.6955d0, 1.7365d0/                                                    
c 2018+ personal exemptions eliminated                                          
      data xmp/                                                                 
     &   10*750.0d0,  885.0d0, 1025.0d0, 1160.0d0, 1270.0d0,15*1370.0d0,        
     &   2*1500.0d0,6*1675.d0, 1725.0d0, 3*1775.0d0,7*0.d0,las*0.d0/                     
c     starting points for low income credit                                     
c low income credit numbers for 1998 are only guessed                           
c 2018+ low income credit is eliminated                                         
      data ylowj/                                                               
     & 227.4d0,284.7d0,267.6d0,250.5d0,233.40d0,293.0d0,266.0d0,                
     & 242.0d0,215.0d0,191.0d0,293.0d0,260.0d0,227.0d0,194.0d0,                 
     & 158.0d0,302.0d0,263.0d0,227.0d0,191.0d0,152.0d0,                         
     & 317.0d0,272.0d0,230.0d0,188.0d0,143.0d0,353.0d0,311.0d0,                 
     & 272.0d0,233.0d0,191.0d0,371.0d0,329.0d0,290.0d0,251.0d0,                 
     & 209.0d0,392.0d0,353.0d0,317.0d0,281.0d0,242.0d0,410.0d0,                 
     & 371.0d0,335.0d0,299.0d0,260.0d0,425.0d0,389.0d0,356.0d0,                 
     & 323.0d0,287.0d0,449.0d0,413.0d0,380.0d0,347.0d0,311.0d0,                 
     &           455.0d0,  430.0d0,   397.0d0,  366.0d0,  332.0d0,              
     &           479.0d0,  446.0d0,   415.0d0,  386.0d0,  353.0d0,              
     &           411.0d0,  384.0d0,   359.0d0,  334.0d0,  306.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           626.0d0,  596.0d0,   569.0d0,  543.0d0,  513.0d0,              
     &           550.0d0,  515.0d0,   480.0d0,  447.0d0,  424.0d0,              
     &           520.0d0,  493.0d0,   466.0d0,  439.0d0,  412.0d0,              
     &           435.0d0,  397.0d0,   373.0d0,  347.0d0,  323.0d0,              
     &           481.0d0,  447.0d0,   412.0d0,  386.0d0,  363.0d0,              
     &           483.0d0,  447.0d0,   414.0d0,  385.0d0,  363.0d0,              
     &           495.0d0,  459.0d0,   426.0d0,  393.0d0,  371.0d0,              
     &           531.0d0,  498.0d0,   468.0d0,  435.0d0,  405.0d0,              
     &           555.0d0,  525.0d0,   498.0d0,  468.0d0,  441.0d0,              
     &           355.0d0,  321.0d0,   301.0d0,  279.0d0,  258.0d0,              
     &           349.0d0,  327.0d0,   307.0d0,  285.0d0,  265.0d0,              
     &           353.0d0,  331.0d0,   311.0d0,  289.0d0,  269.0d0,              
     &           279.0d0,  259.0d0,   237.0d0,  217.0d0,  195.0d0/              
                                                                                
      data ylows/93.30d0,112.8d0,104.70d0,116.0d0,101.0d0, 83.0d0,              
     & 116.0d0, 92.00d0,  68.0d0,  122.0d0,  95.0d0,  65.0d0,                   
     & 131.0d0, 101.0d0,  68.0d0,  152.0d0, 125.0d0,  95.0d0,                   
     & 161.0d0, 134.0d0, 104.0d0,  173.0d0, 149.0d0, 122.0d0,                   
     & 182.0d0, 158.0d0, 131.0d0,  191.0d0, 170.0d0, 146.0d0,                   
     & 206.0d0, 185.0d0, 161.0d0,  211.0d0, 181.0d0, 164.0d0,                   
     & 221.0d0, 203.0d0, 182.0d0,  191.0d0, 179.0d0, 164.0d0,                   
     & 204.0d0, 191.0d0, 176.0d0,  204.0d0, 191.0d0, 176.0d0,                   
     & 221.0d0, 211.0d0, 199.0d0,  221.0d0, 211.0d0, 199.0d0,                   
     & 241.0d0, 236.0d0, 229.0d0,  201.0d0, 190.0d0, 179.0d0,                   
     & 183.0d0, 182.0d0, 174.0d0,  131.0d0, 119.0d0, 105.0d0,                   
     & 148.0d0, 137.0d0, 126.0d0,  147.0d0, 137.0d0, 125.0d0,                   
     & 151.0d0, 141.0d0, 129.0d0,  163.0d0, 155.0d0, 145.0d0,                   
     & 169.0d0, 163.0d0, 155.0d0,  171.0d0, 165.0d0, 157.00d0,                  
     & 133.0d0, 125.0d0, 115.0d0,  133.0d0, 127.0d0, 117.0d0,                   
     & 119.0d0, 111.0d0, 101.0d0/                                               
      data ylowh/40.2d0,143.7d0,135.6d0,140.0d0,122.0d0,107.0d0,                
     & 134.0d0, 110.0d0, 86.0d0,  137.0d0, 107.0d0,  80.0d0,                    
     & 146.0d0, 113.0d0, 83.0d0,  170.0d0, 140.0d0, 113.0d0,                    
     & 185.0d0, 155.0d0,128.0d0,  200.0d0, 173.0d0, 149.0d0,                    
     & 212.0d0, 185.0d0,161.0d0,  224.0d0, 200.0d0, 179.0d0,                    
     & 239.0d0, 215.0d0,194.0d0,  248.0d0, 218.0d0, 200.0d0,                    
     & 263.0d0, 242.0d0,224.0d0,  226.0d0, 211.0d0, 199.0d0,                    
     & 241.0d0, 226.0d0,214.0d0,  241.0d0, 226.0d0, 214.0d0,                    
     & 266.0d0, 254.0d0,244.0d0,  266.0d0, 254.0d0, 244.0d0,                    
     & 289.0d0, 281.0d0,276.0d0,  242.0d0, 231.0d0, 219.0d0,                    
     & 230.0d0, 222.0d0,214.0d0,  167.0d0, 153.0d0, 141.0d0,                    
     & 187.0d0, 176.0d0,165.0d0,  189.0d0, 177.0d0, 167.0d0,                    
     & 195.0d0, 183.0d0,173.0d0,  207.0d0, 197.0d0, 189.0d0,                    
     & 217.0d0, 209.0d0,203.0d0,  219.0d0, 211.0d0, 205.0d0,                    
     & 129.0d0, 119.0d0,111.0d0,  133.0d0, 123.0d0, 115.0d0,                    
     &  83.0d0,  73.0d0, 65.0d0/                                                
c ylowrt for 1989 should be 51                                                  
      data xtra/ 60.9d0,   54.0d0,   51.0d0,  45.0d0, 48.0d0, 57.0d0,           
     &           57.0d0,   63.0d0,   69.0d0,  72.0d0, 78.0d0, 85.0d0,           
     &           86.0d0,   84.0d0, 2*77.0d0,2*85.0d0, 93.0d0, 81.0d0,           
     &         114.0d0,2*119.0d0,2*120.0d0,126.0d0,3*109.0d0,2*92.0d0/          
c disqualified income limit for the eitc                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c D-40 gives survivors the joint deduction without income splitting.
      mstd=mst
      if(law.ge.2015) mstd=mstsurv(mst)
      nfile = int(filing(mstd,1.,2.,3.,2.))

C  AGI                                  
      addit=0
      subtra=0                                        
      if(law.le.1981) then                                                      
c The exclusion to add back is the federal year's.
        iexyr=int(d(101))
        addit=divexc(d,c,iexyr)+c(12)+c(14)+d(30)
        subtra=c(78)+d(22)+d(26)                                     
        agi=c(2)+addit-subtra                                              
      else                                                                      
        agi=c(2)-d(22)                                                  
        if(law.ge.1982.and.law.le.1986) agi = agi + c(32)                  
        if(law.ge.1984)agi=agi-c(79)  
c  government employee pension exclusion                                        
c (TaxSim does not use this exclusion if a pension is                           
c  specifically from government)                                                
c     if(law.ge.1986) agi = agi - min(3000.*d(9),d(72)+d(20))          
      endif                                                                     
c D-40 Schedule I, Calculation A, line 6 (2014 onward).
c Only from 2021 does D.C. also exclude unemployment pay.
      if(law.ge.2021) agi=agi-c(78)
      sedis=0d0
      if(law.ge.2014) then
         call dcloss(d,c,v,addh,addw)
         sedis=addh+addw
         agi=agi+sedis
      endif
c  Standard Deduction                                                           
      if(law.le.1981) then                                                      
        stded = twn(.1d0*agi,0.0d0,1000.d0/sep)                                 
      else if(law.ge.1982.and.law.le.1986) then                                 
        stded = 1000.d0/sep                                                     
      else if(law.ge.1987.and.law.le.2005) then                                 
        stded = 2000.d0/sep                                                     
      else if(law.eq.2006.or.law.eq.2007) then                                  
        stded = 2500.d0/sep                                                     
      else if(law.eq.2008.or.law.eq.2009) then                                  
c D-40 line 17 includes real estate taxes claimed as part of
c the federal standard deduction.
        stded = 4000.d0/sep + c(242)
      else if(law.ge.2010.and.law.le.2012) then                                 
        stded = 4000.d0/sep                                                     
      else if(law.eq.2013) then                                                 
        stded = 4100.d0/sep                                                     
      else if(law.eq.2014) then                                                 
        stded = 4150.d0/sep                                                     
      else if(law.ge.2015.and.law.le.2016) then                                 
        if(mst.eq.2.or.mstd.eq.5) then
          stded = 8350.                                                         
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 6500.                                                         
        else                                                                    
          stded = 5200.                                                         
        endif                                                                   
      else if(law.eq.2017) then                                                 
        if(mst.eq.2.or.mstd.eq.5) then
          stded = 10275.                                                        
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 7800.                                                         
        else                                                                    
          stded = 5650.                                                         
        endif                                                                   
      else if(law.ge.2018) then
        blind=0
        if(d(205).ge.65)blind=blind+1
        if(d(206).ge.65)blind=blind+1                                                 
        if(mstd.ne.mst) blind=d(9)+d(10)
        stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
        if(d(105).gt.0) then                                                 
c   stded calculations for dependent returns                                    
c D-40 Standard Deduction Worksheet for Dependent Filers: line 4a is
c the smaller of line 2 (the larger of zbrmin and earned income plus
c zbrmindep) and line 3 (basic amount); line 4b adds the aged/blind.
           earnkd = d(11)+max(0.0d0,d(17)-d(124))
           earnkd = earnkd + zbrmindep(law)
           stded = min(zbrack(nfile,law)/sep,max(zbrmin(law),earnkd))
     &           + bbrack(nfile,law)*blind
        endif                                                                   
      endif                                                                     
      deduc = stded                                                             
c  Itemized Deductions                                                          
      xitded = 0.                                                               
      fullit = 0d0
c Law 8-17 requires the federal election starting in 1989.
c Before then use allowable expenses before the federal election,
c excluding income tax, if they exceed the local standard amount.
      if(law.lt.1989.or.(c(26).gt.0.and.c(30).gt.0)) then
       if(law.lt.1989) then
        xitded=c(30)-d(50)
c Through 1988 exclude income tax, keeping elected sales tax
c (1947 act, title III, sec. 3(a)(3), D.C. Code 47-1803.3(a)(3)).
        if(c(208).gt.0d0) then
          xitded=c(30)
        else if(d(101).ge.2018) then
c Keep property first within the federal cap before choosing.
          proptx=d(51)+d(54)
          xitded=c(30)-max(0d0,c(215)-proptx)
        endif
        if(law.le.1981) then
c The 15% limit applies to the full eligible gift, including
c cash and property on a separate D.C. itemized return.
c Exclude disallowed d(60) from gift before applying the 15% cap.
           gift=c(23)
           if(d(101).le.1986) gift=max(c(23),c(231))
           if(in(int(d(101)),1982,1986)) gift=c(21)+c(22)
           gift=max(0d0,gift-d(60))
           xitded=xitded-d(60)-c(25)
     &        -max(gift-.15d0*max(agi,0d0),0d0)
        endif
       else if (law.le.2017) then
        xitded=max(0.0d0,c(24)-d(50)*c(24)/c(30))             
c From 2018 Schedule A caps income or sales tax together with
c property taxes. Give property taxes first use of the cap.
        if(d(101).ge.2018) then
          proptx=d(51)+d(54)
          xitded=max(0d0,c(24)-max(0d0,c(215)-proptx))
        endif
c Through 2003 the D-40 removes income tax only. Keep sales tax.
        if(law.le.2003.and.c(208).gt.0d0) xitded=c(24)
       else if (law.ge.2018) then                                               
c Calculation F starts after the federal itemized deduction limit.
c Restore property tax after removing Schedule A's capped total.
        if(d(101).ge.2018) then
          proptx=d(51)+d(54)
c In 2025 the cap depends on income.
          if(d(101).eq.2025) then
            xitded=c(30)-(c(215)-proptx)
          else
            sttax=min(10000.d0/sep,d(50)+proptx)
            xitded=c(30)-min(d(50),sttax-proptx)
          endif
        else
c Before the federal cap, Schedule A listed property separately.
          xitded=c(24)-d(50)
          if(d(101).ge.1987) xitded=c(24)-c(215)
          xitded=max(0d0,xitded)
        endif
       endif                                                                    
       if(law.ge.2011) then
          fullit=xitded
          call dcitemlim(d,c,agi,sep,xitded)
       endif                                                                    
       tol=64d0*epsilon(1d0)*(abs(c(30))+abs(d(50))+abs(d(60))+
     &    abs(c(25))+abs(agi)+abs(stded))
       if(law.lt.1989.and.xitded.le.stded+tol) then
          xitded=0d0
       else
          deduc=xitded
       endif
      endif                                                                     
c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
c  Exemptions                                                                   
c  exemptions equal to exemptions of irs code with modifications                
      amnt=xmp(law)                                                             
      exemp=(d(7)+d(8)+d(9)+d(10))*amnt 
      if(mstd.eq.4.or.mst.eq.7)exemp= exemp+ amnt
      if(d(105).gt.0) exemp = 0.d0                                           
      fullxm=exemp
c 2015-2017 Exemption phaseout
      if(law.ge.2015.and.law.le.2017) then                                      
         phagi=agi-agimill(int(d(101)))
c The 2017 booklet, line 18, asks for federal income here.
         if(law.eq.2017) phagi=cleanfagi(d,c)
         exemp=fullxm*dcshare(phagi)
      endif                    
c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
      if(law.le.1986) then                                                      
        call look(tab77,taxinc,10,n,statax,1.0d0,0.0d0,rt,d)                 
      else if(law.eq.1987) then                                                 
        call look(tab87,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1988.and.law.le.1999) then                                 
        call look(tab88,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2000) then                                                 
        call look(tab00,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
c The 2004 D-40, page 11, still charges 9.3% above $30,000.
      else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2005) then
        call look(tab05,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2006) then                                                 
        call look(tab06,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2007.and.law.le.2011) then                                 
        call look(tab07,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2012.and.law.le.2014) then                                 
        call look(tab12,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2015) then                                                 
        call look(tab15,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2016.and.law.le.2021) then                                                 
        call look(tab16,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
      else if(law.ge.2022) then
        call look(tab22,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)
      endif      
      if(mst.eq.2.and.agi.gt.0) then
         if(law.lt.2014) v=d
         cc=c
         ownh=0d0
         ownw=0d0
         if(law.ge.1982.and.law.le.2020) then
c D-40 Schedule S, Calculation J.
c Line d: agi already leaves out taxable benefits, so splitagi must
c not add them to the older spouse's column.
            if(law.ge.1984) cc(79)=0d0
c Federal AGI had no self-employment tax deduction before 1990.
            if(int(d(101)).lt.1990) cc(209:210)=0d0
c With option 79 the federal year can exclude some unemployment.
c Give each spouse the taxable part.
c Through 1986 the federal exclusion applies to the household.
c Prorate by receipts. Without sui, splitagi halves the total.
            if(int(d(101)).le.1986) then
               if(d(82).gt.0d0) v(180)=c(78)*(d(180)/d(82))
            else
               uiex=0d0
               if(int(d(101)).eq.2009) uiex=2400d0
               if(int(d(101)).eq.2020) uiex=10200d0
               if(c(78).lt.d(82)) v(180)=max(0d0,v(180)-uiex)
               v(180)=min(v(180),c(78))
            endif
            v(82)=c(78)
c Total only, even if the file has both individual columns.
            if(in(law,1982,1989).and.xa(21).gt.0d0.and.
     &         xa(35).eq.0d0.and.xa(36).eq.0d0) v(180)=c(78)/2d0
         endif
         if(law.le.2017.and.fullxm.gt.0d0) then
c Line g: each spouse's own exemptions, with the one for age 65.
c The form doesn't say whose the dependents are. Pool them with
c the line f deduction when both columns keep the same share.
            ownh=amnt
            ownw=amnt
            if(d(205).ge.65d0) ownh=2d0*amnt
            if(d(206).ge.65d0) ownw=2d0*amnt
         endif
c Through 1981 and from 2021 agi leaves out all unemployment pay: it
c doesn't matter who got it. Before 1990 federal income had no
c deduction for self-employment tax either.
         if(law.le.1981.or.law.ge.2021) then
c Schedule S, Calculation J. Neither column includes benefits.
            if(law.ge.2021) cc(79)=0d0
            v(82)=0d0
            v(180)=0d0
            if(d(101).lt.1990d0) cc(209:210)=0d0
         endif
c Calculation J assigns the addition to the spouse with the loss.
         call splitagi(agi-sedis,0d0,0d0,v,cc,agih,agiw)
         if(law.ge.2014) then
            agih=agih+addh
            agiw=agiw+addw
         endif
c         agih=agih-xa(35)
c         agiw=agiw-xa(36)
         dedex=deduc+exemp
         nalloc=0
         if(in(law,2015,2017).and.fullxm.gt.0d0) then
c Split before rounding. In 2017 restore taxable benefits to
c their federal column and leave out D.C. loss additions.
            if(law.eq.2017) then
               cc(79)=c(79)
               call splitagi(phagi,0d0,0d0,v,cc,phh,phw)
            else
c splitagi shares the artificial dividend equally.
               phh=agih-(agi-phagi)/2d0
               phw=agiw-(agi-phagi)/2d0
            endif
            shareh=dcshare(phh)
            sharew=dcshare(phw)
            depamt=fullxm-ownh-ownw
            ownh=ownh*shareh
            ownw=ownw*sharew
            dedex=deduc+ownh+ownw+depamt*sharew
c If the columns keep different amounts, try each division
c of whole dependents, starting with all in the second column.
            if(shareh.ne.sharew) then
               nalloc=nint(depamt/amnt)
               ownw=ownw+depamt*sharew
            endif
         endif
c         dedexh=min(agih,.5*dedex)
c         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih-ownh,agiw-ownw,dedex-ownh-ownw,
     &                 taxinh,taxinw)
c         wloss=min(0d0,agiw-dedexw)
c         hloss=min(0d0,agih-dedexh)
c         taxinh=agih-dedexh+hloss-xa(34)
c         taxinw=agiw-dedexw+wloss-xa(35)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call dcstax(law,taxinh,taxinw,taxbc,d,rth,rtw)
         if(nalloc.gt.0) then
            do nh=1,nalloc
               call dedalloc(agih-ownh-nh*amnt*shareh,
     &            agiw-ownw+nh*amnt*sharew,deduc,th,tw)
               call dcstax(law,th,tw,trial,d,rh,rw)
               if(trial.lt.taxbc) then
                  taxbc=trial
                  taxinh=th
                  taxinw=tw
                  rth=rh
                  rtw=rw
               endif
            enddo
         endif
         call pickrt(rt,rth,rtw,statax,taxbc)
         statax = min(statax,taxbc)
      if(int(extnd(30)).eq.109) then 
         write(*,*)'xd0',int(agih),int(agiw)
         write(*,*)'xd1',int(dedexh),int(dedexw)
         write(*,*)'xd2',int(wloss),int(hloss)
         write(*,*)'xd3',int(taxinh),int(taxinw)
         write(*,*)'xd4',int(taxbc),int(statax)
      endif
      else
         dedex=0d0
         hloss=0d0
         wloss=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      taxbc=statax
     
c  Credits                                                                      
      credit = 0.                                                               
c  Credit for D.C. campaign contributions through 1988                          
      polcr=0.                                                                  
      if(law.le.1982) then                                                      
        polcr=twn(.5d0*c(25),0.0d0,25.d0*d(7))                          
      elseif(law.ge.1983.and.law.le.1988) then                                  
        polcr=twn(.5d0*c(25),0.0d0,50.d0*d(7))                          
      endif                                                                     
c  Credit for child care expenses 6% of employment related expenses             
c  for years ..-1980,                                                           
c  30% of the credit allowed on the Federal form for 1981-1988                  
c  32% of the credit allowed on the Federal form for 1989-1999                  
      chcr = 0.                                                                 
c  if(law.le.1981) chcr = .06*c(76)                                        
      if(law.ge.1982.and.law.le.1988) then                                      
         chcr = c(176)*.3                                                  
      else                                                                      
         chcr = c(176)*.32                                                 
      endif

c  Credit for Keep Child Care Affordable
      if(law.ge.2018) then
         if(dcelc(taxinc,deduc,fullit,sedis,chcrklim(:,law),d,c,
     &            law)) then
            chcrkca=min(chcrklim(1,law)*ndeplt(4,d),d(64))
         else
            chcrkca=0d0
         endif
c DC Code 47-1806.15(c)(1) requires a federal dependent.
         if(d(105).gt.0d0.and.d(101).ge.2005d0) chcrkca=0d0
         chcr=min(taxbc,chcr)+chcrkca
      endif
                        
      call dcschedh(d,c,law,hy,pcred)
c  low income tax credit in DC 1987-2017                                        
      ycr = 0.                                                                  
c The $.001 dividend adds under .0005 of tax, a cent of income more.
      lowok=c(52).le.5d-4.and.in(law,1987,2017)
      if(in(law,1987,2013)) then
c D-40 filing limit uses the standard deduction before itemizing.
        ceiling=c(177)+c(83)
        testagi=cleanfagi(d,c)
c From 2010 test District AGI instead of zero regular federal tax.
        if(law.ge.2010) then
          testagi=agi-agimill(int(d(101)))/stflate(d)
          lowok=.true.
        endif
        if(int(extnd(88)).gt.0) then
          testagi=wdollar(testagi,d)
          ceiling=wdollar(ceiling,d)
          lowok=lowok.and.wdollar(c(70),d).le.0d0
        else
          testagi=wcent(testagi,d)
          ceiling=wcent(ceiling,d)
          lowok=lowok.and.wcent(c(70),d).le.0d0
        endif
c Through 2000 claimed dependents have a separate zero-tax test.
        if(law.ge.2010) then
          lowok=lowok.and.testagi.le.ceiling
        else if(law.gt.2000.or.d(105).eq.0) then
          lowok=lowok.and.testagi.lt.ceiling
        endif
      else if(in(law,2014,2017).and.d(105).gt.0) then
        lowok=wcent(c(52),d).le.0d0.and.wcent(cleanfagi(d,c),d)
     &        .le.wcent(c(3)+exem(law)*d(7),d)
      else if(in(law,2014,2017)) then
c DC AGI already excludes state refunds and taxable Social Security.
c D-40 (2014) counts dependents and blindness. From 2015 use
c the minimum filing requirement under DC Code 47-1806.04(e)(2).
        mfed=mstsurv(mst)
        nf=int(filing(mfed,1.,2.,3.,2.))
        if(law.eq.2014) then
          addage=1550d0
          if(nf.eq.2) addage=1200d0
          ceiling=zbrack(nf,law)/sep+addage*(d(9)+d(10))
     &           +exem(law)*(d(7)+d(8))
        else
          addage=1550d0
          if(nf.eq.2) addage=1250d0
          ceiling=zbrack(nf,law)+addage*d(9)+exem(law)*d(7)
          if(sep.eq.2) ceiling=exem(law)
        endif
        testagi=agi-agimill(int(d(101)))
c From 2015 the Code tests net federal income, which leaves out
c D.C.'s own addition of business losses. The 2014 chart starts
c from D.C. income.
        if(law.ge.2015) testagi=testagi-sedis
        lowok=dnint(100d0*testagi).le.100d0*ceiling
     &        .and.c(70).eq.0d0
      endif
      if(lowok.and.d(105).lt.1) then
        allow=d(8)+d(10)+d(9)
        dx2=int(d(9)+d(10))
        if(mst.ne.2) dx2=min(dx2,2)
        if(law.ge.2014) then
c Age and blindness choose the row, federal exemptions the column.
c The 2014 table has no row for survivors. Later ones use joint.
          irow=1+dx2
          if(mfed.eq.4.or.mfed.eq.7) irow=4+dx2
          if(mfed.eq.2.or.mfed.eq.5) irow=7+dx2
          if(law.ge.2015) irow=irow+11+14*(law-2015)
          if(sep.eq.2) irow=23+dx2+14*(law-2015)
          if(sep.eq.2.and.law.eq.2014) irow=54+dx2
          nex=int(d(7)+d(8))
          ycr=lowtab(min(nex,10),irow)
          if(nex.gt.10) ycr=ycr+(nex-10)*
     &       (lowtab(10,irow)-lowtab(9,irow))
        else if(mstd.ne.mst) then
c Joint table for two exemptions, by age and blindness, then the
c other dependents.
          ycr=ylowj(dx2,law)+xtra(law)*(d(8)-1d0)
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          ycr = ylowj(dx2,law)/sep                                              
          ycr = ycr + xtra(law)*allow                                           
        else if(mst.eq.1) then                                                  
c  Low Income Credit for Single Taxpayers                                       
          ycr = ylows(dx2,law) + xtra(law)*allow                                
        else                                                                    
          ycr = ylowh(dx2,law) + xtra(law)*allow                                
        endif                                                                   
      else if(lowok.and.d(105).gt.0
     &        .and.wcent(c(3)-stded,d).gt.0d0) then
c The credit uses a different income. Keep the filer's bracket.
       filerate=rt
       if(law.eq.1987) then                                                     
        call look(tab87,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.1988.and.law.le.1999) then                                
        call look(tab88,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.eq.2000) then
        call look(tab00,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2005) then
        call look(tab05,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2006) then                                                
        call look(tab06,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2007.and.law.le.2011) then                                
        call look(tab07,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2012.and.law.le.2014) then                                
        call look(tab12,c(3)-stded,4,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2015) then                                                
        call look(tab15,c(3)-stded,5,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2016.and.law.le.2021) then                                
        call look(tab16,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       else if(law.ge.2022) then
        call look(tab22,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       endif                                                                    
       rt=filerate
      endif 
c D.C. Code 47-1806.15(b)(3): only regular care stops at tax.
      credit = credit + chcr + polcr
      if(law.ge.2021) credit=credit-chcrkca
      statax=max(0.0d0,statax-credit)
      stat1 =max(0.0d0,statax-ycr)
c New in 2000 + earned income credit                                            
      earncr = 0                                                                
c D.C. Code 47-1806.04(f). The separate worksheet starts in
c 2015 and uses the qualifying child count even if EIC is zero.
      if(in(law,2000,2014).or.
     &   (law.ge.2015.and.numlt(19,d).gt.0)) then
         earncr=reic(law)*c(59)
      elseif(law.ge.2015) then
         call dcchildless(d,c,law,sep,earncr)
      endif
      stat2 = statax - earncr
c Taxpayer may not claim both the Low Income Credit and the EITC.               
      if(stat1.le.stat2) then                                                  
         statax=stat1 
         credit=credit+ycr+pcred            
      else           
         statax=stat2 
         credit=credit+earncr+pcred
      endif                        
c  Property tax credit is a refund
      statax = statax - pcred
      if(law.ge.2021) then
         statax=statax-chcrkca
         credit=credit+chcrkca
      endif
      return                                                                    
      contains
c D.C. Code 47-1806.02(h-1): each $2,500 or fraction thereof.
      double precision function dcshare(income)
      double precision income,excess
      intrinsic ceiling
      excess=max(0d0,wcent(income,d)-150000d0)
      dcshare=(50-ceiling(min(125000d0,excess)/2500d0))/50d0
      end function
      end
      subroutine dcchildless(d,c,law,sep,earncr)
c D.C. credit for filers without a qualifying child.
      implicit none
      integer law,sep
      double precision d(255),c(255),earncr,eicf,earned,dy,
     & tol,disqy,agimax,rate,maximum,limit,peak(2015:2025),
     & start(2015:2025)
c Annual D-40 starts. The statutory ceiling itself reaches zero.
      data start/18111,18292,18622,18862,19239,19489,19743,
     &           20532,21888,22566,23288/
c DC Code 47-1806.04(f)(4) uses the federal earned income amount.
c No qualifying child, 2015-25. Rev. Procs. 2014-61, 2015-53,
c 2016-55, 2018-18, 2018-57, 2019-44, 2021-23, 2021-45,
c 2022-38, 2023-34 and 2024-40, respectively.
      data peak/6580,6610,6670,6780,6920,7030,9820,7320,
     &          7840,8260,8490/
      earncr=0d0
c Section A. Either spouse may meet the age test.
      if(d(105).gt.0.or.sep.eq.2) return
      call eicage(law,d,eicf)
      if(eicf.eq.0d0) return
c 47-1806.04(f)(1)(C) disregards IRC 32(a)(2) but keeps 32(i).
c Filing Schedule E alone does not bar the credit.
      call eicinvest(d,c,disqy,tol)
      if(disqy-dy(law).gt.tol) return
      earned=c(37)
      agimax=max(earned,c(2))
c DC Code 47-1806.04(f)(1)(C)(ii) and 47-1804.07(c).
c Phase out the unrounded maximum, then limit the earnings
c credit to that amount (#361).
      rate=.0765d0
      if(law.eq.2021) rate=.153d0
      maximum=rate*peak(law)
      limit=maximum-.0848d0*max(0d0,agimax-start(law))
      earncr=max(0d0,min(rate*min(earned,peak(law)),limit))
      end

      subroutine dcstax(law,taxyh,taxyw,tax,d,rth,rtw)         
      implicit double precision (A-H,O-Z)
      logical in
      dimension tab77(2,10),tab87(2,3),tab88(2,3),tab08(2,3),tab12(2,4),        
     &tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab15(2,5),
     &d(255),tab16(2,6),tab22(2,7)                                                      
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     &              4000.0d0, 5.0d0,  5000.0d0, 6.0d0, 10000.0d0, 7.0d0,        
     &             13000.0d0, 8.0d0, 17000.0d0, 9.0d0, 25000.0d0,10.0d0,        
     &                 1.e20,11.0d0/                                            
      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20,  9.5d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20,  9.5d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.3d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.0d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20,  8.7d0/           
      data tab08/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20,  8.5d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/        
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      if(law.le.1986) then                                                      
            call look2(tab77,taxyh,10,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab77,taxyw,10,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.1987) then                                                 
            call look2(tab87,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab87,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.1988.and.law.le.1999) then                                 
            call look2(tab88,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab88,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2000) then                                                 
            call look2(tab00,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab00,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2001.and.law.le.2004) then
            call look2(tab01,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab01,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2005) then
            call look2(tab05,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab05,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2006) then                                                 
            call look2(tab06,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab06,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2007.and.law.le.2011) then
            call look2(tab08,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab08,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2012.and.law.le.2014) then                                 
            call look2(tab12,taxyh,4,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab12,taxyw,4,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2015) then                                                 
            call look2(tab15,taxyh,5,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab15,taxyw,5,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(in(law,2016,2021)) then                                                 
            call look2(tab16,taxyh,6,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab16,taxyw,6,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2022) then
            call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rtw,d)
      endif
      tax=taxh+taxw
      return                                                                    
      end                                                                       
      logical function dcelc(taxinc,deduc,fullit,added,elc,d,c,law)
c DC Code 47-1806.15(d)(5) excludes income above the limit.
c Schedule ELC prints a separate limit for separate returns.
c Spouses on one D-40 keep the full limit even with split tax.
c fullit is an itemizer's deduction before the 5% reduction, and
c added is what D.C. adds to federal income.
      implicit none
      integer law,iyr,iyear,lawf,sep
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders
      double precision gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision elc(3),limit,d(255),c(255)
      double precision deduc,fullit,added,factor,divoff,xndxa
      double precision wdollar,cleanfagi,fagi,ss,agi,used,basic
      double precision fagiround,fedlines
      double precision start,taxinc,age,senior,childtol
      logical oldyear
      integer mstsurv
c PUF or <=1986/2001-02 federal law already stripped .001.
      factor=1d0
      lawf=0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      iyr=int(d(101))
      divoff=0d0
      if(.not.ispuf.and.iyr.gt.1986.and.
     &   iyr.ne.2001.and.iyr.ne.2002) divoff=.001d0/factor
c Itemized deductions of a federal year before 2018 can hold the
c state income tax. Keep the older test for them. Separate returns
c have their own limit, and D.C. has announced the limits for 2026.
      oldyear=iyr.lt.2018.and.fullit.gt.0d0.and.
     &   lawf.ne.2026.and.int(d(3)).ne.2
      if(oldyear) then
         dcelc=taxinc-divoff.le.elc(2)+childtol(d,c,law,.false.,
     &      deduc+added)
         return
      endif
c The D-40 rounds each line to whole dollars before it adds or
c subtracts: federal income, additions, subtractions, deduction.
c Leave out TAXSIM's dividend and the benefits it makes taxable.
      fagi=cleanfagi(d,c)
      ss=c(79)+(fagi-(c(2)-divoff))
      if(law.ge.2021) then
c Use fagiround's clean outputs for unscaled federal lines.
         if(factor.eq.1d0) agi=fagiround(d,c,fagi,ss)
         agi=fedlines(d,c,fagi,ss,divoff)-wdollar(c(78),d)
      else
         agi=wdollar(fagi,d)
      endif
      agi=agi+wdollar(added,d)-wdollar(d(22),d)-wdollar(ss,d)
c Calculation F takes the 5% from the D-40's whole-dollar income.
      used=deduc
      if(fullit.gt.0d0) then
         sep=1
         if(int(d(2)).eq.3.or.int(d(2)).eq.6) sep=2
c The 5% starts at $200,000 in dollars of 2026 as well.
         start=divoff
         if(lawf.eq.2026) start=start+200000d0/sep*(1d0-1d0/factor)
         used=fullit
         call dcitemlim(d,c,agi+start,sep,used)
      endif
      limit=elc(2)
      if(int(d(3)).eq.2) limit=elc(3)
c For 2026 D.C. has announced the limits, and the basic standard
c deductions of 2025 again.
      if(lawf.eq.2026) then
         limit=184300d0/factor
         if(int(d(3)).eq.2) limit=92100d0/factor
         basic=15000d0
         if(int(d(2)).eq.4.or.int(d(2)).eq.7) basic=22500d0
         if(int(d(2)).eq.2.or.mstsurv(int(d(2))).eq.5) basic=30000d0
         if(fullit.le.0d0.and.deduc.ge.basic) then
c The addition for age or blindness is $1,650, or $2,050 for
c unmarried people (Rev. Proc. 2025-32), $50 more than for 2025.
            age=1600d0
            if(basic.eq.22500d0.or.(basic.eq.15000d0.and.
     &         int(d(3)).ne.2)) age=2000d0
            used=basic/factor+(deduc-basic)*(age+50d0)/(age*factor)
         endif
c From 2026, 47-1803.04 allows the federal senior deduction.
c A loss can put federal income below the phaseout even when
c D.C. adds the loss back. Round this line on its own.
         senior=0d0
         if(int(d(2)).eq.2) then
            senior=max(0d0,6000d0/factor
     &         -.06d0*max(0d0,fagi-150000d0/factor))
            senior=senior*min(2d0,d(9))
         else if(d(7).eq.1d0.and.int(d(3)).ne.2.and.
     &            d(205).ge.65d0) then
            senior=max(0d0,6000d0/factor
     &         -.06d0*max(0d0,fagi-75000d0/factor))
         endif
         agi=agi-wdollar(senior,d)
      endif
c Schedule ELC uses D-40 taxable income including the addition.
      dcelc=agi-wdollar(used,d).le.limit+1d-6
      end

c DC Law 19-21 sec. 8012, effective 2011. D-40 Calculation F
c protects section 163(d) interest after the other limits.
      subroutine dcitemlim(d,c,agi,sep,xitded)
      implicit none
      integer sep,iyr,iyear,lawf
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders
      double precision gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision d(255),c(255),agi,xitded,testagi,excess
      double precision fagi,casu,exempt,factor,divoff,xndxa
c PUF or <=1986/2001-02 federal law already stripped .001.
      factor=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      iyr=int(d(101))
      divoff=0d0
      if(.not.ispuf.and.iyr.gt.1986.and.
     &   iyr.ne.2001.and.iyr.ne.2002) divoff=.001d0/factor
      testagi=agi-divoff
      fagi=c(2)-divoff
      excess=testagi-200000d0/sep
      if(excess.le.0d0) return
c Form 4684 applies the 10% floor to federal AGI.
      casu=max(0d0,d(61)-100d0-.1d0*max(0d0,fagi))
      exempt=min(max(0d0,xitded),c(20)+c(236)+casu)
      xitded=exempt+max(0d0,xitded-exempt-.05d0*excess)
      end

      subroutine dcloss(d,c,v,addh,addw)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),v(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      mst=int(d(2))
c Schedule I, Calculation A, line 6. Start with each spouse's
c loss in federal AGI (47-1803.02(b)(1)). As in form461, spread
c the federal disallowance across the loss activities.
      v=d
      if(mst.ne.2) v(216)=0d0
      hloss=max(0d0,v(216)-v(17))+max(0d0,-v(211))
      wloss=max(0d0,-v(216))+max(0d0,-v(214))
      if(d(101).ge.2021d0.and.c(226).gt.0d0.and.
     &   (hloss+wloss.gt.0d0.or.v(212).lt.0d0.or.
     &    v(215).lt.0d0)) then
         other=sum(max(0d0,-v(74:79)))+max(0d0,-v(213))
         if(extnd(86).gt.0d0) other=max(0d0,-v(142))
         other=other+max(0d0,-v(212))+max(0d0,-v(215))
         share=min(1d0,c(226)/(hloss+wloss+other))
c Give splitagi the allowed amounts so it won't divide the
c disallowance equally between spouses as unassigned income.
         v(17)=v(17)+share*(hloss+wloss)
         v(216)=v(216)+share*wloss
         v(212)=v(212)+share*max(0d0,-v(212))
         v(215)=v(215)+share*max(0d0,-v(215))
         hloss=hloss-share*hloss
         wloss=wloss-share*wloss
      endif
      addh=max(0d0,hloss-12000d0)
      addw=max(0d0,wloss-12000d0)
      end

      subroutine dctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call dctax77(d,c,statax,law)
      elseif(law.ge.2024) then
         call dctax24(d,c,statax,law)
      endif
      return
      end
      subroutine testdedalloc
      implicit double precision(a-h,o-z)
      do i=1,3
         agit=i*1000-1000
         do j=1,3
            agis=j*1000-1000
            do k=1,3
               dedex=k*500
      call dedalloc(agit,agis,dedex,dedext,dedexs)
            enddo
         enddo
      enddo
      stop
      end
      
      subroutine dedalloc(agit,agis,dedex,taxint,taxins)
      implicit double precision(a-h,o-z)
      namelist/dc09/mst,dedex,agit,dedt,taxint,agis,deds,taxins,
     & pcredu,agix
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(.false.) then 
         if(agit.ge.agis) then 
            taxint=agit-dedex
            taxins=agis
         else
            taxint=agit
            taxins=agis-dedex
         endif
      else
         diff=abs(agit-agis)
         addsub=min(dedex,.5d0*diff)
         if(agit.ge.agis) then
            diff=agit-agis
            dedt=max(0d0,min(dedex,diff))
            rest=dedex-dedt
            dedt=dedt+.5*rest
            deds=max(0d0,dedex-dedt)
            taxint=agit-dedt
            taxins=agis-deds
         else
            diff=agis-agit
            deds=min(dedex,diff)
            rest=dedex-deds
            deds=deds+.5*rest
            dedt=dedex-deds
            taxint=agit-dedt
            taxins=agis-deds
         endif
      endif
      if(int(extnd(30)).eq.109) write(*,dc09)
      return 
      end
      subroutine dctax24(d,c, statax,law)
c guessed bbrack,xmp
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,dcelc
      common/mrhc/mrh
      common/xcom/xa(55)
      dimension cui(255)
      dimension d(255),c(255),tab22(2,7)                                                    
      dimension v(255)
      dimension bbrack(3,2024:last),zbrmin(2024:last)                           
      integer dx2,sep                                                           
      dimension reic(2024:last)
      dimension zbrmindep(2024:last)

      dimension chcrklim(3,2024:last)
      data chcrklim/
     4  1160,174300,87100, 1200,180100,90000/

c Dependent filer worksheet line 2 (D-40 booklet 2024): earned
c income plus $450. 2025 has no dependent worksheet.
      data zbrmindep/450d0,450d0/
      data reic/ .7d0,1.00d0/
      data bbrack/
     4            1950.d0,1550.d0,1950.d0, 2000.d0,2000.d0,2000.d0/
      data zbrmin/1300d0,1350d0/

      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      mstd=mstsurv(mst)
      nfile = int(filing(mstd,1.,2.,3.,2.))
      blind = d(09)+d(10)                                                 
C  AGI                                  
      call dcloss(d,c,v,addh,addw)
      sedis=addh+addw
      agi=c(2)-d(22)-c(79)-c(78)+sedis                                                  

c  Standard Deduction                                                           
      if(law.le.2024) then 
         stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
      else
         if(mstd.ne.mst) then
            stded=30000+blind*1600
         elseif(mst.eq.2) then
            stded=30000+d(9)*1600
         elseif(mst.eq.4) then 
            stded=22500+d(9)*2000
         else
            stded=15000+d(9)*1600
            if(mst.eq.1) stded=stded+d(9)*400
         endif
      endif
c Dependent filers: 2024 D-40 worksheet lines 2-4c (see dctax77).
c From 2025 D.C. Code 47-1801.04(3A) and (44)(A)(v) give dependent
c filers the full basic standard deduction ($15,000, 2025 D-40 p. 4).
      if(d(105).gt.0.and.law.le.2024) then
c   stded calculations for dependent returns                                    
          earnkd = d(11)+max(0.0d0,d(17)-d(124))
          earnkd = earnkd + zbrmindep(law)
          stded = min(zbrack(nfile,law)/sep,max(zbrmin(law),earnkd))
     &          + bbrack(nfile,law)*blind
      endif                                                                   
      deduc = stded                                                             

c  Itemized Deductions                                                          
      xitded = 0.                                                               
      fullit = 0d0
      if(c(26).gt.0..and.c(30).gt.0) then                             
c Calculation F line d takes real estate tax from Schedule A
c line 5b. Before 2018 it is already outside the income tax line.
         xitded=c(24)-c(215)
         if(d(101).ge.2018) xitded=xitded+d(51)
         if(d(101).lt.1987) xitded=c(24)-d(50)
         xitded=max(0d0,xitded)
         fullit=xitded
         call dcitemlim(d,c,agi,sep,xitded)
         deduc = xitded                                                           
      endif                                                                     

c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      exemp=0

c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)
      call look(tab22,taxinc,7,n,taxbcreg,1.0d0,0.0d0,rt,d)
      taxbcmb=1d20
      if(mst.eq.2.and.agi.gt.0) then                                            
c Schedule S, Calculation J. Split only D.C. income. Neither
c unemployment nor Social Security belongs in either column.
         v(82)=0d0
         v(180)=0d0
         cui=c
         cui(79)=0d0
         if(d(101).lt.1990d0) cui(209:210)=0d0
         call splitagi(agi-sedis,0d0,0d0,v,cui,agih,agiw)
         agih=agih+addh
         agiw=agiw+addw
         dedex=deduc+exemp
         dedexh=min(agih,.5*dedex)
         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih,agiw,dedex,taxyh,taxyw)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rth,d)
         call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rtw,d)
         if(int(extnd(30)).eq.109) then 
            write(*,*)"d1",int(agih),int(agiw)
            write(*,*)"d2",int(dedexh),int(dedexw)
            write(*,*)"d3",int(taxyh),int(taxyw)
            write(*,*)"d4",int(taxh),int(taxw)
         endif
         taxbcmb=taxh+taxw
      else
         dedex=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      
      call pickrt(rt,rth,rtw,taxbcreg,taxbcmb)
      taxbc=min(taxbcreg,taxbcmb)
 
c  Credit for child care expenses and Keep Child Care Affordable             
      chcrreg=c(176)*.32
      if(dcelc(taxinc,deduc,fullit,sedis,chcrklim(:,law),d,c,law)) then
         chcrkca=min(chcrklim(1,law)*ndeplt(4,d),d(64))
      else
         chcrkca=0d0
      endif
      if(d(105).gt.0d0.and.d(101).ge.2005d0) chcrkca=0d0
      chcr=min(taxbc,chcrreg)+chcrkca

      call dcschedh(d,c,law,hy,pcred)
c D-40 lines 27d-e. A dependent parent is not an EIC child.
      if(numlt(19,d).gt.0) then
         earncr=reic(law)*c(59)
      else
         call dcchildless(d,c,law,sep,earncr)
      endif
      credno=chcrreg
      credref = chcrkca+earncr+pcred                                      
      statax = max(0d0,taxbc-credno)-credref
      return                                                                    
      end                                                                       

      subroutine dcschedh(d,c,law,hy,pcred)
c Schedule H, Homeowner and Renter Property Tax Credit
      implicit double precision (A-H,O-Z)
      common/times/zitem,ptax,txrate,h
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      integer sep
      dimension d(255),c(255),prop1(2,6),prop2(2,4)
      dimension prop(3,2014:2025)
      namelist/dc09/ptax,maxage,nqu,agix,pcredu,pcred
c Household income brackets through 2013, sections A and B.
      data prop1 /
     &    3000d0,.015d0,  5000d0,.020d0, 7000d0,.025d0,
     &   10000d0,.030d0, 15000d0,.035d0,   1d20,.040d0/
      data prop2 /
     &    5000d0,.010d0, 10000d0,.015d0, 15000d0,.020d0,
     &      1d20,.025d0/
c Federal AGI limits under 70 and at 70 or older, then credit cap.
      data prop/
     4 40000,60000,1000,
     5 40000,60000,1000,
     6 50000,60000,1000,
     7 50500,61900,1025,
     8 51000,62600,1025,
     9 55000,75000,1200,
     & 55700,75900,1200,
     1 56200,76700,1225,
     2 57600,78600,1250,
     3 61300,83700,1325,
     4 63900,87100,1375,
     5 66000,90000,1425/

c DC Code 47-1806.06(e)(2) uses one housing status on Dec. 31.
c With no date in TAXSIM, assume a filer reporting rent ended
c the year renting. Section A alone applies to that residence.
      maxage=max(d(205),d(206))
      pcred=0d0
      ptax=d(51)
      factor=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      if(law.le.2013) then
c Schedule H lines d, f and g include business losses, the
c reported capital gain or loss and alimony received. Include
c the excluded portion of long-term gains in gross income.
         sep=1
         if(int(d(2)).eq.3.or.int(d(2)).eq.6) sep=2
         fullcg=d(68)+d(70)
         if(d(101).ge.1997) fullcg=fullcg+d(18)
         if(fullcg.gt.0d0) then
            hcg=fullcg
         elseif(d(101).le.1986) then
            clslim=3000d0/sep
            if(d(101).le.1977) clslim=2000d0/sep
            if(d(68).ge.0d0) then
               hcg=.5d0*fullcg
            elseif(d(70).ge.0d0) then
               hcg=fullcg
            else
               hcg=d(68)+.5d0*d(70)
            endif
            hcg=max(-clslim,hcg)
         else
            hcg=max(-3000d0/sep,fullcg)
         endif
         divh=d(12)
         if(.not.ispuf) divh=max(0d0,d(12)-.001d0/factor)
         hy=d(11)+divh+d(14)+d(17)+d(19)+d(20)+max(0d0,d(21))
     &      +d(23)+d(41)+d(79)+d(82)+d(91)+sum(d(211:215))+hcg
         hinc=dnint(max(0d0,hy)*100d0)/100d0
         if(hinc.gt.20000d0) return
c Section A disallows a rent share above household income.
c Keep 15% of rent to hundredths of a cent for the comparison.
         share=dnint(.15d0*d(160)*1d4)/1d4
         if(law.ge.2007.and.share.gt.hinc) share=0d0
         if(d(160).gt.0d0) ptax=share
         if(maxage.ge.62.or.d(10).gt.0d0) then
            pcred=ptax-tablk(prop2,4,hinc,d)*hinc
         elseif(law.eq.1977) then
c DC Law 2-45, sec. 4 limits section A to the first $400 of tax.
            base=min(ptax,400d0)
            if(hinc.lt.3000d0) then
               pcred=.80d0*(base-.02d0*hinc)
            elseif(hinc.lt.5000d0) then
               pcred=.70d0*(base-.03d0*hinc)
            elseif(hinc.lt.7000d0) then
               pcred=.60d0*(base-.04d0*hinc)
            endif
         else
            pcred=ptax-tablk(prop1,6,hinc,d)*hinc
            if(hinc.lt.3000d0) then
               pcred=.95d0*pcred
            else
               pcred=.75d0*pcred
            endif
         endif
c Law 2-130 replaced the 1977 schedule. Law 3-37 section 5(c)
c reinstated the $750 ceiling effective November 20, 1979.
         pcred=max(0d0,pcred)
         if(law.ne.1978) pcred=min(750d0,pcred)
      else
         if(d(160).gt.0d0) ptax=.20d0*d(160)
c Remove the synthetic dividend mill's effect on federal AGI before
c rounding to cents for the Schedule H brackets and ceilings.
c Federal law <=1986 and 2001-02 already stripped .001 from c(2).
         iyr=int(d(101))
         dmark=0d0
         if(.not.ispuf.and.iyr.gt.1986.and.
     &      iyr.ne.2001.and.iyr.ne.2002)
     &      dmark=min(.001d0/factor,max(0d0,c(4)))
         slope=1d0
         if(c(91).gt.0d0) slope=c(91)*factor
         agix=max(0d0,c(2)-dmark*slope)
         hinc=dnint(100d0*agix*factor)/100d0/factor
         nqu=0
         if(maxage.ge.70) nqu=1
         rate=.03d0
         if(nqu.eq.0) then
            if(law.ge.2019.and.hinc.ge.52000d0) then
               rate=.05d0
            elseif(hinc.ge.25000d0) then
               rate=.04d0
            endif
         endif
         pcredu=0d0
         if(hinc.le.prop(1+nqu,law)) pcredu=max(0d0,ptax-rate*agix)
         pcred=min(prop(3,law),pcredu)
      endif
c A dependent claimant must be at least 65.
      if(d(105).gt.0d0.and.d(205).lt.65d0) pcred=0d0
      if(law.ge.2024.and.int(extnd(30)).eq.109) write(*,dc09)
      end
