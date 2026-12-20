      subroutine mitax77(d,c,statax,law,flate)
cpension exclusion needs work
c rate from str13mar2024
c penex from  https://www.mersofmich.com/retiree/resources/changes-to-michigan-tax-on-retirement-and-pension-benefits/
c guessed xmp,pallow,cin2,fuelc3,frt,oldded,pended,mxobyr,pmax,reic
      implicit double precision (A-H,O-Z)                       
      parameter(last=2025,las=1)                
      integer sep
      logical in,dependent,senior,schronly,uionly,combined
      common/baseschr/schronly,uionly,combined
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
      dimension proptb(2,5),prtb18(2,5),fuelc1(6),rate(1977:last),              
     & cin(1977:1984),pmax(1960:last)                                                           
      dimension xmp(1977:last,2),pallow(1977:last),fuelc2(6,1985:2005)          
      dimension altmax(3,1984:2010)                            
      dimension cin2(1985:last),fuelc3(2006:last),frt(1977:last)                
      dimension oldded(1994:last),pended(1994:last),reic(2008:last)             
      dimension pcra(2,12),pcralim(2012:last),pc18(2,11)
      dimension mxobyr(2020:last)
c birth year from worksheet 2:tier 2 and tier 3 Michigan standard deduction
      data mxobyr/1953,1954,1956,1957,1958,1959/                
c earned income tax credit from MI-1040 Instructions                           
      data reic/0.1d0,3*0.2d0,11*0.06d0,2*.3d0,las*.30d0/     
      data pcra /                                                               
     & 21001.d0, 1.d0,22001.d0,.96d0,23001.d0,.92d0,24001.d0,.88d0,             
     & 25001.d0,.84d0,26001.d0,.80d0,27001.d0,.76d0,28001.d0,.72d0,             
     & 29001.d0,.68d0,30001.d0,.64d0,50001.d0,.60d0,    1d20,.00d0/
c limit on total household resources MI-1040 Instructions
      data pcralim/6*50000d0,3*60000d0,60600d0,2*67300d0,69700d0,
     5 71500/                            
      data pc18 /                                                               
     & 51001.d0, 1.d0,52001.d0,.9d0,53001.d0,.8d0,54001.d0,.7d0,                
     & 55001.d0, .6d0,56001.d0,.5d0,57001.d0,.4d0,58001.d0,.3d0,                
     & 59001.d0, .2d0,60001.d0,.1d0,1.e20,0.d0/           
c maximum homestead credit from MI-1040 instructions                      
      data pmax/58*1200.d0,4*1500.d0,1600.d0,1700d0,1800d0,1900d0/
c : Retirement and Pension Benefits Subtraction for Section D of Form 4884
c benefits up to from MI-1040 instructions
      data pended/                                                              
     &        13125.0d0,  30945.0d0,  31920.0d0,  32880.0d0,                    
     &        33630.0d0,  34170.0d0,  34920.0d0,  36090.0d0,                    
     &        37110.0d0,  37710.0d0,  38550.0d0,  39570.0d0,                    
     &        40920.0d0,  42240.0d0,  43440.0d0,2*45120.0d0,                    
     &        45842.0d0,  47309.0d0,  48302.0d0,  49027.0d0,                    
     &        49811.0d0,  49861.0d0,  50509.0d0,  51570.0d0,                    
     &        52808.0d0,  53759.0d0,  54404.0d0,  56961.d0,
     3        61518d0,    64840.0d0,las*65897.0d0/
c see page 3 of instructions for oldded
c senior citizens born prior to 1946 MI-1040 instructions                               
      data oldded/ 250.d0, 1032.d0, 1064.d0,   3500.d0, 7500.d0,                
     &   7620.d0, 7785.d0, 8048.d0, 8273.d0,   8408.d0, 8595.d0,                
     &   8828.d0, 9128.d0, 9420.d0, 9690.d0,2*10058.d0,10218.d0,                
     &  10545.d0,10767.d0,10929.d0,11104.d0,  11115.d0,11259.d0,                
     &  11495.d0,11771.d0,11983.d0,12127.d0,  12697.d0,13712d0,
     4  14274d0,14688d0/                                   
c multiply the amount on line (from MI-1040 Instructions)
      data rate/                                                                
     &           5*.046d0, .051d0 ,  .0635d0,  .0585d0,  .0533d0,               
     &           8*.046d0, .0447d0,5*.044d0 ,2*.042d0 ,  .041d0 ,               
     &             .04d0 , .0395d0,2*.039d0 ,  .0401d0,4*.0435d0,               
     &             .0433d0,10*.0425d0,.0405d0,.0425d0,las*.0425/                                           
c 2012+ no longer special exemption for seniors age 65 or older                 
c 2012+ no longer spercial exemp for unemployment comp = at least .5*agi        
      data xmp/                                                                 
     1        10*1500.0d0,  1600.0d0,  1800.0d0,  2000.0d0, 5*2100.0d0,         
     1         2*2400.0d0,  2500.0d0,2*2800.0d0,2*2900.0d0,   3000.0d0,         
     1         2*3100.0d0,  3200.0d0,  3300.0d0,  3400.0d0,   3500.0d0,         
     1         2*3600.0d0,  3700.0d0,  3763.0d0,  3950.0d0, 4*4000.0d0,         
     1           4050.0d0,  4400.0d0,  4750.0d0,  4900.0d0,    5000d0,
     4           5400d0,5600d0,
     1          las*5800d0,           
     2            10*.0d0,  1400.0d0,  1200.0d0,  1000.0d0,  10*900.0d0,        
     2           1800.0d0,3*1900.0d0,2*2000.0d0,  2100.0d0,  2*2200.0d0,        
     2         2*2300.0d0,2400.0d0, 13*0.0d0,las*0.d0/                                   
c "enter" form form 4884 section a "Tier 1" taxpayers born before 1946.
      data pallow/                                                              
     &                    5*1.e20,  65000.0d0,  68500.0d0,  70950.0d0,          
     &               27*73650.0d0,6*41000.0d0,  3*51000.0d0,51600.0d0,
     2               56961.d0,58300d0,60700d0,65897d0/          
      data proptb /                                                             
     &          3000.0d0,      .0d0,   4000.0d0,     .01d0,                     
     &          5000.0d0,     .02d0,   6000.0d0,     .03d0,                     
     &             1.e20,    .035d0/                                            
      data prtb18 /                                                             
     &          3000.0d0,      .0d0,   4000.0d0,     .01d0,                     
     &          5000.0d0,     .02d0,   6000.0d0,     .03d0,                     
     &             1.e20,    .032d0/                                            
c frt is from last line of MI-1040CR-7
c percentage of federal home heating assistance from MI-1040CR-7
      data frt/0.d0,29*.76d0,.53d0,2*.65d0,2*.52d0,.48d0,.49d0,2*.5d0,         
     6         .67d0, 2*.75d0,.8d0,.85d0,1.d0,.9d0,.56d0,.52d0,
     5 las*.6d0/

c fuelc3 is first line of table A in BOOK_MI-1040CR-7.pdf
      data  fuelc3 / 378.d0, 394.d0, 401.d0, 2*418.d0,420.d0, 431.d0,            
     &  443.d0, 2*450.d0, 458.d0, 465.d0, 468.d0,482.d0,492.d0,497.d0,
     2  524.d0,562d0,581d0,las*604d0/
          
      data fuelc1 /200.d0, 240.d0, 280.d0, 310.0d0, 340.0d0, 370.0d0/           
      data fuelc2/                                                              
     & 272.0d0, 326.0d0, 379.0d0, 421.0d0, 480.0d0, 550.0d0,                    
     & 272.0d0, 326.0d0, 379.0d0, 425.0d0, 497.0d0, 570.0d0,                    
     & 272.0d0, 326.0d0, 379.0d0, 433.0d0, 506.0d0, 579.0d0,                    
     & 272.0d0, 326.0d0, 379.0d0, 450.0d0, 525.0d0, 601.0d0,                    
     & 272.0d0, 326.0d0, 389.0d0, 467.0d0, 546.0d0, 624.0d0,                    
     & 272.0d0, 326.0d0, 408.0d0, 490.0d0, 573.0d0, 655.0d0,                    
     & 272.0d0, 326.0d0, 408.0d0, 490.0d0, 573.0d0, 655.0d0,                    
     & 272.0d0, 355.0d0, 447.0d0, 539.0d0, 630.0d0, 722.0d0,                    
     & 272.0d0, 365.0d0, 459.0d0, 554.0d0, 649.0d0, 743.0d0,                    
     & 285.0d0, 380.0d0, 476.0d0, 571.0d0, 667.0d0, 762.0d0,                    
     & 285.0d0, 380.0d0, 476.0d0, 571.0d0, 667.0d0, 762.0d0,                    
     & 285.0d0, 380.0d0, 476.0d0, 571.0d0, 667.0d0, 762.0d0,                    
     & 305.0d0, 410.0d0, 515.0d0, 619.0d0, 724.0d0, 829.0d0,                    
     & 312.0d0, 420.0d0, 528.0d0, 635.0d0, 743.0d0, 851.0d0,                    
     & 319.0d0, 428.0d0, 536.0d0, 645.0d0, 754.0d0, 862.0d0,                    
     & 323.0d0, 435.0d0, 547.0d0, 658.0d0, 770.0d0, 882.0d0,                    
     & 332.0d0, 448.0d0, 565.0d0, 681.0d0, 797.0d0, 914.0d0,                    
     & 342.0d0, 461.0d0, 579.0d0, 698.0d0, 816.0d0, 935.0d0,                    
     & 347.0d0, 468.0d0, 589.0d0, 709.0d0, 830.0d0, 951.0d0,                    
     & 359.0d0, 482.0d0, 604.0d0, 727.0d0, 849.0d0, 972.0d0,                    
     & 369.0d0, 495.0d0, 620.0d0, 746.0d0, 871.0d0, 997.0d0/                    
      data  altmax/                                                             
     &    6263.0d0, 8428.0d0, 9231.0d0,  6463.0d0, 8698.0d0,                    
     &    9108.0d0, 6569.0d0, 8840.0d0,  9315.0d0,                              
     &    6678.0d0, 9122.0d0, 9285.0d0,  7060.0d0, 9154.0d0,                    
     &    9154.0d0, 7420.0d0, 9986.0d0, 11218.0d0,                              
     &    7790.0d0,10485.0d0,11491.0d0,  7790.0d0,10485.0d0,                    
     &   11491.0d0, 8313.0d0,11190.0d0, 11718.0d0,                              
     &    8523.0d0,11473.0d0,11927.0d0,  8789.0d0,11831.0d0,                    
     &   11927.0d0, 8789.0d0,11831.0d0, 11927.0d0,                              
     &    8789.0d0,11831.0d0,11927.0d0,  9558.0d0,12755.0d0,                    
     &   12755.0d0, 9774.0d0,12764.0d0, 12764.0d0,                              
     &   10011.0d0,12873.0d0,12873.0d0, 10350.0d0,13209.0d0,                    
     &   13209.0d0,10703.0d0,13573.0d0, 13573.0d0,                              
     &   10922.0d0,14345.0d0,14346.0d0, 10922.0d0,14345.0d0,                    
     &   14346.0d0,10922.0d0,14345.0d0, 14346.0d0,                              
     &   10922.0d0,14345.0d0,14346.0d0, 12066.0d0,16230.0d0,                    
     &   20282.0d0,12263.0d0,16502.0d0, 20282.0d0,                              
     &   12590.0d0,16942.0d0,21298.0d0, 12590.0d0,16942.0d0,                    
     &   21298.0d0,12691.0d0,17078.0d0, 21469.0d0/                              
c      data flmax/                                                               
c     &          1200.0d0, 1184.0d0, 1211.0d0, 1207.0d0,  1190.0d0,              
c     &          1234.0d0, 1264.0d0, 1264.0d0, 1289.0d0,3*1312.0d0,              
c     &          1400.0d0, 1403.0d0, 1404.0d0, 1416.0d0,  1453.0d0,              
c     &          1493.0d0, 1578.0d0, 1687.0d0, 1843.0d0,  2028.0d0,              
c     &        2*2231.0d0, 2351.0d0, 2430.0d0,2*2506.d0,4*2598.0d0,              
c     &          2642.0d0, 2737.0d0, 2*2741.0d0,2870.d0,  3047.0d0,
c     &          las*3340.d0/              
c inflation factor for fuel credit; uneven in later years                       
      data cin/                                                                 
     &      .0d0,  2*1.0d0, 1.13d0, 1.16d0, 1.27d0, 2*1.36d0/                   
c alternate inflation factor for some backets, fuel credit
c table A "for each exemption over 6" MI-1040-CR-7 Book                      
      data cin2/                                                                
     &    70.d0,  73.d0,  74.d0,  76.d0,  79.d0,  83.d0,                      
     &    86.d0,  92.d0,  95.d0,  96.d0,  99.d0, 102.d0,                      
     &   105.d0, 108.d0, 111.d0, 112.d0, 116.d0, 119.d0,                      
     &   121.d0, 122.d0, 126.d0, 131.d0, 134.d0, 139.d0,                      
     & 2*144.d0, 147.d0, 152.d0, 155.d0,2*156.d0,160.d0,                      
     &  161.d0, 166.d0, 170.d0, 173.d0,  175.d0, 182.d0,
     3  198d0,207d0,las*212d0/                           
      mst=int(d(2))                                                          
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      rt=rate(law)                                                              
      stded = 0.                                                                
      dependent=d(105).gt.0d0
      pension=d(20)+d(72)
      unearned=d(12)+d(14)
      divadj=0d0
      schr=c(54)/.15d0
      sscln=c(79)
      if(dependent) call misubbase(d,c,law,flate,pension,unearned,
     &                             divadj,schr,fedagi,tol,sscln)
      agi=c(2)
      if(law.ge.1982.and.law.le.1986)agi=agi+c(32)                   

c Social Security benefits are not taxable in Michigan 1984+                         
      if(law.ge.1984) then 
         ssben = c(79)
      else
         ssben=0d0
      endif

c Schedule 1 line 2 adds back the deduction taken federally.
c Option 79 shifts Michigan law, but d(101) is the federal year.
      ficaded=0d0
      if(law.ge.1998) then
        ficaded=.5d0*c(175)
        if(in(int(d(101)),2011,2012)) ficaded=c(214)
      endif

c MI AGI SchR income subtraction for elderly
      if(law.ge.2017) agi=agi-schr
c Pensions Exclusion                                                            
      maxage=max(d(205),d(206))
      ibyr=law-maxage
c A dependent has no personal exemption but files a single return.
      nfilers=max(1,int(d(7)))
      penexc = 0.                                                               
      if(law.le.1993) then                                                      
         if(nfile.ne.2)then                                                       
            penexc = min(d(20)+d(72),7500.0d0)                                
         else if(nfile.eq.2) then                                                 
            penexc = min(((d(20)+d(72))/sep),10000d0)                       
         endif                                                                    
      else                                                                      
         penlim=pended(law)*nfilers
         if(law.eq.1994.and.mst.eq.2) penlim=22500d0
c Apply the 2012 birth-year limits to the newly eligible returns.
c Tier 2 switches from pensions to an all-income deduction at 67.
         if(dependent.and.law.ge.2012.and.ibyr.ge.1946) then
            penlim=0d0
            if(ibyr.le.1952.and.maxage.lt.67) penlim=20000d0
         endif
         penexc=min(pension,penlim)
      endif
      if(d(9).lt.1) penexc = 0.                                              
c new alternate pension exclusion
      if(law.eq.2023) then 
         penexc=min(pended(law),.25d0*(d(20)+d(72)))
         if(d(7).eq.2) then
            penexc=min(pended(law),.25*(d(20)+d(72)))
         else
            penexc=min(pended(law)/2d0,.25*(d(20)+d(72)))
         endif
      elseif(law.eq.2024.and.max(d(205),d(206)).gt.64d0) then
         if(d(7).eq.2) then
            penexc=min(pended(law),(d(20)+d(72)))
         else
            penexc=min(pended(law)/2d0,(d(20)+d(72)))
         endif
c TA doesn't allow any pension exclusion in 2024.
c         penexc=0d0
      endif
c Senior investment income. Preserve the legacy birth-year test
c for other returns. Dependents must be 65 or older through 2011
c and born before 1946 thereafter (MCL 206.30(1)(p)).
      divded = 0.                    
      schrelief=0d0
      senior=ibyr.le.1946
      if(dependent) senior=maxage.ge.65.and.
     &                     (law.lt.2012.or.ibyr.lt.1946)
c A probe must not introduce a combined claim on a return
c with only the inherited Schedule R or unemployment omission.
      if(dependent.and.(in(law,2007,2016).and.schronly.or.
     &                  in(law,1994,2011).and.uionly)) then
         senior=.false.
         penexc=0d0
      endif
      if(law.ge.1994.and.senior) then
         divlim=oldded(law)*nfilers
         if(law.ge.1997) then
            if(dependent) then
               divlim=divlim-penexc
c 2007 PA 154 and 2009 PA 134, sec. 30(1)(f)(v),(r).
c The Schedule R base reduces both income and the limit.
c Starting in 2017 it is already deducted in agi above.
               if(law.ge.2007) divlim=divlim-schr
               if(law.ge.2007.and.law.lt.2017) schrelief=schr
            else
               unearned=unearned+max(0d0,c(6)-c(7))
            endif
         endif
         divded=min(unearned,max(0d0,divlim))
      endif
c Exemptions                                                                    
      num=int(d(7)+d(8)+d(9)+d(10))                                 
      old=d(9)+d(10)                                                      
      if(law.lt.1987) then                                                      
        exemp=num*xmp(law,1)                                                    
      else if(law.ge.1987) then                                                 
c extra exemption for the unemployed                                            
        ump=0.                                                                  
        if(d(82).ge.c(2)*.5)ump=1.                                      
        exemp=((num-old)*xmp(law,1))+((old+ump)*xmp(law,2))                     
        if(law.ge.2000.and.law.le.2011) exemp = exemp + d(8)*600             
        if((law.eq.1998.or.law.eq.1999).and.d(8).gt.0)                       
     &  exemp = exemp + 300*d(8)                                             
      endif       
      if(d(105).gt.0.d0) exemp = 1500.d0                                     
c Standard Deduction (3 tiers) 

      sdedt2 = 0.d0
      sdedt3 = 0.d0
      if(law.ge.2020) then
         ioage = int(max(d(205),d(206)))
         if(ioage.eq.0.and.d(9).gt.0d0) ioage=74
         iobyr = law-ioage
c        sded tier 2 calculations
         if(ioage.ge.67.and.iobyr.ge.1946.and.iobyr.le.1952) then
            sdedt2 = 20.d3
c next line is provisional
            if(mst.eq.2) sdedt2 = 40.d3
            sdedt2 = max(0d0,max(0.d0,sdedt2-exemp)-sscln)
         endif
c        sded tier 3 calculations
         if(ioage.ge.67.and.iobyr.ge.1953.and.iobyr.le.mxobyr(law)) then
            sdedt3 = 20.d3
            if(mst.eq.2) sdedt3 = 40.d3
            sdedt3 = max(0.d0,sdedt3-sscln-exemp)
         endif
      endif
      stded=sdedt2+sdedt3
c where is standard deduction on tax form?
      stded=max(stded,penexc)
      suba=penexc+ssben
      subb=ssben+stded
      subc=divded
c For dependents, keep taxable Social Security in either case.
c Through 1996 choose pension or investments. From 1997 add the
c investment amount remaining after the pension offset above.
      if(dependent.and.law.ge.1994) then
         subc=ssben+divded
         if(law.ge.1997) subc=suba+divded
      endif
      sched1sub=max(suba,subb,subc)+schrelief
      sched1add=ficaded
c Former sec. 30(3),(4). On combined claims the senior and
c unemployment exemptions can exhaust income before the new
c deductions. MI-1040 line 9f uses only UI included in AGI.
      if(dependent.and.in(law,1987,2011)) then
         allowance=1500d0
         if(law.lt.2000) allowance=1000d0
         if(law.eq.1988) allowance=500d0
         if(law.eq.1987) allowance=0d0
         if(maxage.ge.65) allowance=allowance+xmp(law,2)
         if(c(78).gt.0d0.and.2*c(78)+tol.ge.fedagi)
     &      allowance=allowance+xmp(law,2)
         if(combined.and.senior.and.law.ge.1994) exemp=allowance
      endif
c Former sec. 30(1)(j). Limit the contribution to the income
c left after all available exemptions and subtractions, even
c those missing from the inherited dependent tax calculation.
      if(dependent.and.law.le.2011.and.d(65).gt.0d0) then
         remain=agi+sched1add-sched1sub-exemp
         if(law.ge.1987) then
            remain=c(2)-divadj+sched1add-sched1sub-allowance
            if(law.ge.2007) remain=remain-(schr-schrelief)
c Qualifying IRA after age 59 1/2, blocked above until age 65.
            if(maxage.ge.60.and.maxage.lt.65) then
               cap=7500d0
               if(law.ge.1994) cap=pended(law)
               remain=remain-min(pension,cap)
            endif
            if(fedagi.le.1500d0+tol) remain=0d0
         endif
         sched1sub=sched1sub+min(50d0,d(65),max(0d0,remain))
      else if(.not.dependent.and.law.le.2011) then
c PA 554 of 1978 doubled the joint limit starting in 1979.
         polmax=50d0
         if(mst.eq.2.and.law.ge.1979) polmax=100d0
         sched1sub=sched1sub+min(polmax,d(65))
      endif

c Itemized deductions
      xitded=c(24)
      

c  Computation of Taxable Income and Tax
      taxinc=agi+sched1add-sched1sub-exemp
      if(dependent.and.senior.and.law.ge.1994)
     &   taxinc=taxinc-divadj
      taxinc=max(taxinc,0d0)
      regtax=rate(law)*taxinc                                                   
      if(d(105).gt.0.d0.and.agi.lt.1500.d0) then                             
         exemp  = 0.d0                                                          
         taxinc = 0.d0                                                          
         regtax = 0.d0                                                          
      endif                                                                     
      taxbc=regtax
c  solar energy credit                                                          
      solar=0.                                                                  
      if(law.ge.1979)solar=d(38)
                                             
c  regular property tax credit is refundable                                    
      ptax=0.                                                                   
      pcred=0.                                                                  
c Non-negative total household resources 
      hhy = max(0.d0,d(159)-.5*c(213))                                
      hy=mrh*d(159)+(1-mrh)*hhy
      all = 0.d0                                                                
      all = pallow(law)                                                         
      if(hhy.le.all+9000.d0) then                                               
        if(law.le.2017) then                                                    
           ptax=d51()+xif(law.le.1993,.17*d(160))
     &          +xif(law.ge.1994,.2*d(160))                                  
        else                                                                    
           ptax=d51()+.23d0*d(160)
        endif    
        if(old.lt.1.) then                                                      
          if(law.le.2017) then                                                  
             pcred=.6*max(ptax-.035d0*hhy,0.0d0)                                
          else                                                                  
             pcred=.6*max(ptax-.032d0*hhy,0.0d0)
          endif                                                                 
        else if(d(9).gt.0.and.d(10).lt.1.) then                           
c special old age property tax credit                                           
c assume state equalized value of homestead less than r3500.                    
          if(law.lt.1980) then                                                  
             pcred=ptax                                                          
          else if(law.ge.1980) then                                             
             if(law.le.2017) then                                                
                tbl2 = tablki(proptb,5,hhy,d)                                  
             else                                                                
                tbl2 = tablki(prtb18,5,hhy,d)  
             endif                                                               
             pcred = max(ptax - tbl2*hhy,0.d0)
             if(law.ge.2012) then                                                
c percentage for 2012+ for senior claimants                                     
                tbl1 = tablki(pcra,12,hhy,d)                                   
                pcred = pcred*tablki(pcra,12,hhy,d) 
             endif                                                               
c alternative pcred for senior renters   
             if(d(160).gt.0) pcred=max(0d0,min(1500d0,d(160)-.4*hhy))
          endif                      
        else if(d(10).gt.0) then                                             
c special blind or veteran's property tax credit                                
          pcred=ptax                                                            
        endif                                                                   
c        if(law.le.2017) then                                                    
c           pcred=min(pcred,1200.0d0)                                            
c        else                                                                    
c           pcred=min(pcred,1500.0d0)          
c        endif          
        pcred=min(pcred,pmax(law))
c reduction of credit for hhy over a certain amount                             
        if(hhy.gt.all) then                                                     
            steps = ceil((hhy-all)/1000.d0)
            pcred = pcred*max(0.d0,(1.d0-0.1d0*steps))
        endif                                                                   
      endif
c fuel credit - Home Heating Credit Claim                                       
      fuel = 0.                                                                 
c Standard Credit                                                               
      nexemp = 0                                                                
      amex = d(7)+d(8)+d(10)                                           
      if(d(105).gt.0.d0) amex = 0.d0
c Looks like MI does not include elderly exemption in amex                      
      nexemp=int(min(amex,6.0d0))                                               
      xemp=max(0.0d0,amex - 6.)
      fc=0d0 
      if(nexemp.gt.0) then                                                      
        if(law.le.1984) then                                                    
         fuel=max(0.0d0,(fuelc1(nexemp)*cin(law))-.035*hhy)                      
        else                                                                    
c fuel credits are unevenly adjusted 1985-2005                                  
         if(law.le.2005) then 
            fc=fuelc2(nexemp,law)+xemp*cin2(law)                    
         else
            fc=fuelc3(law)+max(0.0d0,amex-1)*cin2(law)              
         endif
         fuel=max(0.0d0,fc-.035d0*hhy)
        endif                                                                   
      endif          

c Home Heating Credit MI-1040CR-7
      fuel = fuel*frt(law)
c Earned income credit since 2008                                               
      earncr = 0.                                                               
      if(law.ge.2008) then                                                      
         earncr = reic(law)*c(59)                                          
      endif                                                                     
      credit=solar+fuel+pcred+earncr

c changed for new accounting of refundable credits; solar was the               
c only regularly non-refundable credit               
      statax=max(0.0d0,regtax-solar)-pcred-fuel-earncr
      solcrd=fuel+solar
      return
      end

      subroutine mitax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      flate=1d0
      lawst=int(d(101))+int(extnd(79))
      if(lawst.gt.law) then
         lawf=lawst
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         flate=xndxa(lawf)/xndxa(law)
      endif
      if(law.le.2020) then
         call mitax77(d,c,statax,law,flate)
      else
         call mitax21(d,c,statax,law,flate)
      endif
      return
      end

      subroutine mitax21(d,c,statax,law,flate)
cpension exclusion needs work
c rate from str13mar2024
c penex from  https://www.mersofmich.com/retiree/resources/changes-to-michigan-tax-on-retirement-and-pension-benefits/
c guessed xmp,fuelc3,frt,oldded,pended,mxobyr,pmax,reic
      implicit double precision (A-H,O-Z)                       
      parameter(last=2025,las=1)                
      integer sep                                                               
      logical in,is65,dependent
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/mi23/hy,nexemp,tbl2,tbl1,ptax,steps,pcred
     & ,num,agi,x34,x35,x37,x38,x41,x42,x43,x44,hhstd,xhh36,xhh37
     & ,xhh40,xhh41,xhh42
     & ,hhalt,hhcrd,credits,taxbc,earncr,statax,unearned
     & ,ssben,sched1sub,sched1add,exemp,
     & sdedt2,sded3,suba,subb,subc,divded,penexc,pent,pens,
     & subtr,penex,stded
      dimension d(255),c(255)                                           
      dimension proptb(2,5),prtb18(2,5),rate(2021:last),              
     & pmax(1960:last),ptaxrnta(2,5)                                                           
      dimension xmp(2021:last),pcrb(2021:last)         
      dimension fuelc3(2021:last),frt(2021:last)                
      dimension oldded(2021:last),pended(2021:last),reic(2021:last)             
      dimension pcra(2,12),pcratb(2021:last),pcrmax(2021:last)
      dimension mxobyr(2021:last)
      dimension x47a(2021:last)
      data x47a/1.d0,.9d0,.56d0,.52d0,.6d0/

c birth year from worksheet 2:tier 2 and tier 3 Michigan standard deduction
      data mxobyr/
     1 1954,1956,1957,1958,1959/                
c earned income tax credit from MI-1040 Instructions                           
      data reic/
     1 2*0.06d0,2*.3d0,las*.30d0/     
      data pcra/                                                               
     & 21001.d0, 1.d0,22001.d0,.96d0,23001.d0,.92d0,24001.d0,.88d0,             
     & 25001.d0,.84d0,26001.d0,.80d0,27001.d0,.76d0,28001.d0,.72d0,             
     & 29001.d0,.68d0,30001.d0,.64d0,50001.d0,.60d0,    1d20,.00d0/
      data pcratb/
     1 60600,63000,67300,69700,71500/

      dimension hhcrda(4,2021:last)
      data hhcrda/
     1 497,175,14186,5000,
     2 524,182,14957,5200,
     3 562,198,16043,5657,
     4 581,208,16586,5943,
     5 604,212,17243,6057/

c Home Heating Alternate Credit MI-1040CR Book
      dimension hhalta(0:4,2021:last)
      data hhalta/
     1 3047, 15237,20504,25775,27700,
     2 3340, 18592,25018,31449,34227,
     3 3500, 17534,23595,29661,31818,
     4 3606, 18111,24371,30636,32782,
     5 3765, 18592,25018,31449,34227/

c maximum homestead credit from MI-1040 instructions                      
      data pmax/58*1200.d0,4*1500.d0,1600.d0,1700d0,1800d0,1900d0/
c : Retirement and Pension Benefits Subtraction for Section D of Form 4884
c benefits up to from MI-1040 instructions

      dimension penpcta(2021:last)
      data penpcta/1,1,.25,.5,.75/
      data pended/                                                              
     1  54404.0d0,56961.d0,61518d0,64040.0d0,las*65897/
c see page 3 of instructions for oldded
c senior citizens born prior to 1946 MI-1040 instructions                               
      data oldded/
     1 12127.d0,12697.d0,13712d0,14274d0,las*14688d0/                                   
c multiply the amount on line (from MI-1040 Instructions)
      data rate/                                                                
     & 2*.0425d0,.0405d0,.0425d0,las*.0425/                                           

      data xmp/                                                                 
     1 4900.0d0,5000d0,5400d0,5600d0,las*5800d0/           
c "enter" form form 4884 section a "Tier 1" taxpayers born before 1946.
      data pcrb/                                                              
     1 51600,54000,58300,60700,las*62500/
      data ptaxrnta/3000,0, 4000,.01d0, 5000,.02d0,
     & 6000,.03d0, 1d20,.032d0/          
      data pcrmax/
     1 1500,1600,1700,1800,1900/  
      data proptb /                                                             
     &          3000.0d0,      .0d0,   4000.0d0,     .01d0,                     
     &          5000.0d0,     .02d0,   6000.0d0,     .03d0,                     
     &             1.e20,    .035d0/                                            
      data prtb18 /                                                             
     &          3000.0d0,      .0d0,   4000.0d0,     .01d0,                     
     &          5000.0d0,     .02d0,   6000.0d0,     .03d0,                     
     &             1.e20,    .032d0/                                            
c frt is from last line of MI-1040CR-7
c percentage of federal home heating assistance from MI-1040CR-7
      data frt/
     1 1.d0,.9d0,.56d0,.52d0,las*.6d0/

c fuelc3 is first line of table A in BOOK_MI-1040CR-7.pdf
      data  fuelc3/
     1 497.d0,524.d0,562d0,581d0,las*604d0/
          
      mst=int(d(2))                                                          
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
      rt=rate(law)                                                              
      steps=0
      tbl1=0
      tbl2=0
c     AGI               

c Additions to income                                                           
c Keep the heating credit's secaded separate from Schedule 1.
      secaded=c(213)/2
      ficaded=secaded
      if(in(int(d(101)),2011,2012)) ficaded=c(214)
      agi=c(2)+ficaded

c Social Security benefits are not taxable in Michigan 1984+                         
c      ssben=c(79)

c MI AGI SchR income subtraction for elderly
      dependent=d(105).gt.0d0
      pension=d(20)+d(72)
      capinc=d(12)+d(14)+c(6)
      schr=c(54)/.15d0
      sscln=c(79)
      if(dependent) call misubbase(d,c,law,flate,pension,capinc,
     &                             divadj,schr,fedagi,tol,sscln)
      agi=agi-schr

c MI-1040 line 9a is zero for a dependent. Worksheet 2 uses this
c regular exemption, not the separate $1,500 on line 9e.
      num=int(d(7)+d(8))
      if(dependent) num=0
      exemp=num*xmp(law)

c Worksheet 2, Form 4884 and Schedule 1 use single limits for
c dependents and double the limits on joint returns only.
      nfilers=max(1,int(d(7)))

      ioage = max(d(205),d(206))
      if(ioage.eq.0.and.d(9).gt.0d0) ioage=74
      iobyr = law-ioage
      penex=0
      stded=0
      if(ioage.ge.59) then
         byr = law-ioage
         line7 = 20000*nfilers
         stded = 0
         if(byr.le.1945) then
            stded = 0                              ! Tier 1
         elseif(byr.le.1952) then
            stded = line7                          ! Tier 2: no ssagi here
         elseif(byr.le.law-67) then
            stded = max(0d0,line7 - sscln - exemp)  ! Tier 3: lines 8-11
         endif
      else
         stded = 0                              ! under 67: not ssagi
      endif

c Retirement and pension subtraction, Form 4884 (key person = older
c spouse). Born before 1946 (Section A): benefits up to pended.
c 2021-2022: none for those born after 1945 (Tier 2/3 standard
c deduction instead). 2023-2025 Worksheet 3.3 (Section D): 25% of
c pended for born 1946-1958 (2023), 50% for 1946-1962 (2024), 75%
c for 1946-1966 (2025); those who reached 67 take the larger of
c this and the Tier 2/3 standard deduction (Worksheet 2).
      ibyr=iobyr
      penpct=0
      if(ibyr.le.1945) then 
         penpct=1
      elseif(law.eq.2023) then 
         if(ibyr.le.1958) penpct=.25
      elseif(law.eq.2024) then 
         if(ibyr.le.1962) penpct=.5
      elseif(law.ge.2025) then 
         if(ibyr.le.1966) penpct=.75
      endif
      penlim=penpct*pended(law)*nfilers
      penex=min(penlim,pension)

      subtr = max(stded, penex)    ! "claim the most beneficial subtraction"

c Schedule 1 dividend/interest/capital gains deduction for those born
c before 1946 (line 26 in 2021, line 28 in 2024). Worksheet: limit
c (single, doubled on a joint return) less the pension subtraction
c and the amount used for the federal elderly credit; the deduction
c is the smaller of that and the interest, dividends and gains, and
c is added to the pension subtraction.
      if(iobyr.lt.1946) then
         divlim=max(0d0,oldded(law)*nfilers-subtr-schr)
         subtr=subtr+max(0d0,min(capinc,divlim))
      endif
c Line 9e applies even below the filing threshold. Exclude the
c $.001 added to dividends in taxsim.for from both the investment
c subtraction above and income at the exemption boundary.
      taxinc=agi-subtr-c(79)
      if(dependent) then
         exemp=1500d0
         taxinc=taxinc-divadj
c MCL 206.52 exempts the filer on federal AGI before additions.
         if(fedagi.le.1500d0+tol) taxinc=0d0
      endif
      taxinc=max(taxinc-exemp,0d0)
      taxbc=rate(law)*taxinc           

c  regular property tax credit is refundable                                    
      ptax=0.                                                                   
      pcred=0.                                                                  
c Non-negative total household resources
      busloss=-min(0d0,d(17))
c MI-1040CR-7 line 24 (also MI-1040CR): net capital gains and losses,
c losses not over $3,000 ($1,500 married filing separately). d(159)
c leaves losses out.
      caplos=max(-3000d0/sep,min(0d0,d(68)+d(70)))
      hy = max(0.d0,d(159)+busloss+caplos)
c special old age property tax credit                                           
c assume state equalized value of homestead less than 13500.                    
c percentage for 2012+ for senior claimants                                     
c alternative pcred for senior renters                                          
c special blind or veteran's property tax credit                                
c reduction of credit for hy over a certain amount                             
      x34=.032d0*hy
      ptax=d51()+.23*d(160)
      x35 = max(ptax - x34,0.d0)
      x37=0
      x38=0
      x41=0
      if(d(9).gt.0d0.and.d(10).lt.1.and.hy.le.pcratb(law)) then
         pcra(1,11)=pcratb(law)                                               
         x37 = tablki(pcra,12,hy,d)
         x38=min(x37*x35,pcrmax(law))
         x41=.6d0*x35                                 
         x39=min(x35,1900d0)
         x42=x38
         x43=tablki(pcra,12,hy-pcratb(law),d) 
         x44=x42*x43
         pcred=x44
      elseif(d(10).gt.0) then                                             
         pcred=proptax  
      else
         pcred=.6d0*x35
      endif                                                                   
      pcred=min(pcred,pmax(law))
      if(hy.gt.pcrb(law)) then                                                     
         steps = ceil((hy-pcrb(law))/1000.d0)
         pcred = pcred*max(0.d0,(1.d0-0.1d0*steps))
      endif
      if(max(d(205),d(206)).gt.62.and.d(160).gt.0d0) then
c        pcred=max(0d0,1900-tablki(ptaxrnta,5,hy,d)*hy)
      endif
c worksheet 5 of
c Alternative property tax credit for renters age 65 and over.
      is65=max(d(205),d(206)).ge.65 
      if(is65.and.d(160).gt.0d0.and.hy.le.pcratb(law)) then
         xa=pcred
         xb=d(160)
         xc=.4*hy
         xd=max(0d0,xb-xc)
         xe=max(xa,xd)
         pcred=max(pcred,min(pmax(law),xe))
      endif
c Home Heating Credit Claim MI1040CR-7                                       
      nexemp = 0                                                                
      amex = d(7)+d(8)+d(10)-1d0
      if(d(105).gt.0.d0) amex = 0.d0
      nexemp=int(min(amex,6.0d0))
c Home Heating Credit MI-1040CR-7
c Standard Credit
      hhmaxhy=hhcrda(3,law)+max(1,nexemp)*hhcrda(4,law)
      if(hy.lt.hhmaxhy) then               
         each=max(0,nexemp)
         xhh36=hhcrda(1,law)+each*hhcrda(2,law)
         xhh37=max(0d0,.035d0*(hy-secaded))
         hhstd=x47a(law)*max(0d0,xhh36-xhh37)
      else
         xhh36=0
         xhh37=0
         hhstd=0
      endif
c Alternate credit
      hhaltmaxy=hhalta(min(nexemp,4),law)
      if(hy.lt.hhaltmaxy) then
         xhh40=hhalta(0,law)
c         xhh40=0
         xhh41=.11d0*hy
         xhh42=max(0d0,xhh40-xhh41)
         hhalt=.7d0*xhh42
      else
         hhalt=0
      endif
      hhcrd=hhstd
c Earned Income Credit
      earncr = reic(law)*c(59)
      
c changed for new accounting of refundable credits; solar was the               
c only regularly non-refundable credit     
      credref=hhcrd+pcred+earncr
      credit=credref          
      statax=taxbc-credit
c senergy: the home heating credit included in statax, as in mitax77
      solcrd=hhcrd
      if(int(extnd(30)).eq.123) write(*,mi23)
      return
      end
      subroutine miretsub(iyear,pension,iage,subtr)
c Michigan Retirement and Pension Benefits Subtraction (Form 4884)
c for one person, single-filer limits.
c
c Inputs:  iyear   - tax year (integer)
c          pension - taxable private pension, annuity and IRA
c                    distributions (excluding premature distributions)
c          iage     - age at end of tax year; birth year = iyear-iage
c Output:  subtr   - subtraction from AGI
c
c Rules by birth year (PA 4 of 2012, PA 4 of 2023):
c  Before 2012     everyone: pension up to the cap
c  Born <= 1945    (Tier 1) pension up to the cap
c  2012-2022:
c   born 1946-1952 (Tier 2) up to $20,000 until age 67, then nothing
c                  (replaced by the Michigan standard deduction)
c   born >= 1953   (Tier 3) nothing (standard deduction at 67)
c  2023+ phase-in of the Tier 1 cap for those born after 1945:
c   born 1946-1952 100%
c   2023: born 1953-1954  25%
c   2024: born 1953-1958  50%
c   2025: born 1953-1962  75%
c   2026+: everyone      100%
c
c Not modeled: public (government) pensions are not capped for
c Tier 1; the joint-return cap is double; the Michigan standard
c deduction for Tier 2/3 at age 67 is a separate alternative and the
c taxpayer takes the larger. Years after the last table year use the
c last cap without indexing.
c Caps are pended() from 23mi77.for (1994-2025).
      implicit double precision (a-h,o-z)
      parameter(ifirst=1994,ilast=2025)
      dimension cap(ifirst:ilast)
      data cap/
     &        13125.0d0,  30945.0d0,  31920.0d0,  32880.0d0,
     &        33630.0d0,  34170.0d0,  34920.0d0,  36090.0d0,
     &        37110.0d0,  37710.0d0,  38550.0d0,  39570.0d0,
     &        40920.0d0,  42240.0d0,  43440.0d0,2*45120.0d0,
     &        45842.0d0,  47309.0d0,  48302.0d0,  49027.0d0,
     &        49811.0d0,  49861.0d0,  50509.0d0,  51570.0d0,
     &        52808.0d0,  53759.0d0,  54404.0d0,  56961.0d0,
     &        61518.0d0,  64840.0d0,  65897.0d0/

      subtr=0d0
      if(pension.le.0d0) return
      if(iyear.lt.ifirst) then
         subtr=min(pension,7500d0)
         return
      endif
      xcap=cap(min(iyear,ilast))
      ibyr=iyear-iage

      if(iyear.lt.2012.or.ibyr.le.1945) then
         pct=1d0
      elseif(iyear.le.2022) then
         pct=0d0
         if(ibyr.le.1952.and.iage.lt.67d0) xcap=20000d0
         if(ibyr.le.1952.and.iage.lt.67d0) pct=1d0
      elseif(ibyr.le.1952.or.iyear.ge.2026) then
         pct=1d0
      elseif(iyear.eq.2023.and.ibyr.le.1954) then
         pct=.25d0
      elseif(iyear.eq.2024.and.ibyr.le.1958) then
         pct=.50d0
      elseif(iyear.eq.2025.and.ibyr.le.1962) then
         pct=.75d0
      else
         pct=0d0
      endif
      subtr=min(pension,pct*xcap)
      return
      end

      subroutine misubbase(d,c,law,flate,pension,invest,divadj,schr,
     &                     fedagi,tol,sscln)
c Income in federal AGI available for Michigan subtractions.
      implicit double precision (a-h,o-z)
      double precision invest,eblf
      common/himaxc/himax(1960:2026)
      common/xcom/x(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255),dd(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c nlaw restores the option 49 input after computing c().
      dd=d
      if(flate.ne.1d0) then
         dd(211:216)=dd(211:216)/flate
         dd(224)=dd(224)/flate
      endif
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) dd(i49)=0d0
      iyr=int(d(101))
      pension=dd(20)+dd(72)
c Option 49=12, PUF, law60/law79 (<=1986) and law87 (2001-02)
c already removed the CLI dividend offset federally.
      divadj=.001d0/flate
      if(ispuf.or.i49.eq.12.or.iyr.le.1986.or.iyr.eq.2001.or.
     &   iyr.eq.2002) divadj=0d0
c Use post-offset dividends c(4) and interest dd(14) directly so
c 2001-02 c(179)'s raw d(12) cannot inject a spurious .001 mill.
      if(iyr.eq.1981) then
         invest=c(4)
      elseif(iyr.lt.1987) then
         invest=c(4)+dd(14)
      else
         invest=max(0d0,c(4)-divadj)+dd(14)
      endif
      if(law.ge.1997) invest=invest+max(0d0,c(6))
c Remove the artificial dividend mill and replace single-precision
c SE deduction before recomputing IRC 86 taxable Social Security.
      fedagi=c(2)-divadj
      seadj=0d0
      sescale=0d0
      if(iyr.ge.1990.and.c(175).gt.0d0.and.extnd(87).eq.0d0) then
         ficaded=c(175)/2
         ssrate=.062d0
         if(iyr.eq.2011.or.iyr.eq.2012) then
            ficaded=c(214)
            ssrate=.596d0*.104d0
         endif
         seadj=ficaded
         sescale=ficaded
         do k=1,2
            if(c(208+k).le.0d0) cycle
            se=c(218+k)
            wages=c(204+k)-se
            ss=ssrate*min(se,max(0d0,ssmax(iyr)/flate-wages))
            hi=.0145d0*min(se,max(0d0,himax(iyr)/flate-wages))
            seadj=seadj-ss-hi
            sescale=sescale+ss+hi
         enddo
         fedagi=fedagi+seadj
      endif
      taxable=c(79)
      ui=c(78)
      if(taxable.gt.0d0.and.c(227).eq.0d0.and.
     &   (divadj.gt.0d0.or.seadj.ne.0d0)) then
         provisional=fedagi-c(79)+.5d0*c(84)
         if(iyr.eq.2020) then
            ui=dd(82)
            provisional=provisional+ui-c(78)+c(235)
         endif
         excess=max(0d0,provisional-c(203))
         if(iyr.le.1993) then
            taxable=.5d0*min(excess,c(84))
         else
            band=filing(int(d(2)),9000.,12000.,9000.,0.)/flate
            taxable=min(.85d0*c(84),.5d0*min(excess,band,c(84))
     &              +.85d0*max(0d0,excess-band))
         endif
         fedagi=fedagi-c(79)+taxable
      endif
      sscln=taxable
c For inclusive AGI tests, scale roundoff by the magnitudes of
c all income and adjustment terms entering AGI, even if they cancel.
      scale=abs(c(4)-divadj)+abs(dd(14))+abs(dd(19))+abs(dd(20))
     &     +abs(dd(21))+abs(dd(22))+abs(dd(23))+abs(dd(24))
     &     +abs(dd(72))+abs(dd(224))+abs(ui)+abs(taxable)+divadj
     &     +sescale
      if(i49.ne.11) scale=scale+(abs(x(11))+abs(x(12)))/flate
     &     +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
      if((iyr.ge.1987.and.c(5).lt.c(6)).or.
     &   (iyr.lt.1987.and.c(6).le.-3000d0)) then
         scale=scale+abs(c(6))
      else
         scale=scale+abs(dd(68))+abs(dd(70))+abs(dd(18))
      endif
      if(iyr.ge.2021.and.c(226).gt.0d0) then
         allowed=eblf(iyr,d)/flate
         if(i49.eq.2.and.d(2).eq.2d0) allowed=.5d0*allowed
         scale=scale+abs(allowed)
         if(extnd(86).le.0d0.and.i49.ne.73)
     &      scale=scale+abs(min(0d0,c(151)))
      else
         if(i49.ne.17) scale=scale+abs(d(17)-d(216)/flate)
     &        +abs(d(216)/flate)
         if(extnd(86).gt.0d0) then
            scale=scale+abs(c(8))
         else
            other=dd(79)
            if(extnd(89).gt.0d0.and.i49.ne.79) then
               other=other-(d(211)+d(212))/flate
               dd(211)=d(211)/flate
               dd(212)=d(212)/flate
            endif
            scale=scale+abs(c(151))+abs(dd(74))+abs(dd(75))
     &           +abs(dd(76))+abs(dd(77))+abs(dd(78))
     &           +abs(other)+abs(dd(213))
         endif
         scale=scale+abs(dd(211))+abs(dd(212))
     &        +abs(dd(214))+abs(dd(215))
      endif
      scale=scale+abs(c(17))+abs(c(82))+abs(c(14))+abs(c(12))
     &     +abs(c(32))+.5d0*abs(c(175))+abs(dd(26))+abs(dd(27))
     &     +abs(dd(30))+abs(dd(62))
      if(iyr.eq.2020) scale=scale+abs(c(235))
      tol=64d0*epsilon(1d0)*scale
c Adjust the federal pre-limit credit for the change in
c excess AGI on Schedule R, including the extra dividend.
      schr=c(54)/merge(.15d0,dble(.15),iyr.le.1986)
      if(iyr.ge.1987.and.dd(9).eq.1d0) then
         excess=max(0d0,fedagi-7500d0/flate)
         if(schr.gt.0d0) then
            schr=schr+.5d0*(c(55)-excess)
         else if(excess.lt.c(55)) then
c A zero federal credit hides the distance to the floor.
c Recover the single filer's base before applying the floor.
            schr=5000d0/flate-(dd(91)-taxable)-.5d0*excess
         endif
         if(schr.le.tol) schr=0d0
      else if(schr.gt.0d0) then
         schr=schr+.5d0*min(divadj,c(55))
      endif
      end
