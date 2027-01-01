      subroutine idtax77(d,c,statax,law)                                  
c guessed at gr,dstdadd,dstded
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in,idmustfile,near88,dep87,oldfed,fedstd
      logical idyears,mustfile,idchoice,nodeps
      common/idworksheet/depearn,idyears
      common/idearly/earlyitems
      common/data51/d51
      double precision ageadd(2,1988:1992)
      data ageadd/750,600,750,600,800,650,850,650,900,700/
      common/mtrstep/fdiff,mtr
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision idbasic,idearned
      common/idround/resid(0:4,0:1)
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),xmp(1977:2012),gr(1977:last)              
      dimension tab77(2,6),tab87(2,8),tab00(2,8),tab01(2,8),tab12(2,7),         
     & aif01(2001:2022),tab18(2,7),tab21(2,5),tab22(2,4), 
     & ageded(1993:last,2), dedj(1993:last),deds(1993:last),                    
     & dedh(1993:last),dedw(1999:last),grsup(1977:last),
     & dstdadd(1987:last) 
      dimension rate23(2023:last)
      double precision itc                                                  
      dimension suba(2023:last)
      integer sep                                                               
      dimension aif92(1992:2012),aif13(2013:2017),dstded(1987:last)             
      data suba/4489d0,4673d0,las*4811d0/
c Standard deduction worksheet for Dependents
      data dstdadd/11*0d0,8*250d0,2*300d0,14*350d0,
     &             3*400d0,las*450d0/
      data dstded   /4*500.d0,550.d0,3*600.d0,3*650.d0,3*700.d0,                
     &  3*750.d0,2*800.d0,3*850.d0,900.d0,3*950.d0,2*1000.d0,4*1050.d0,         
     &  3*1100.d0,1150.d0,1250d0,1317d0,1350d0/                                                              
      data rate23/5.8d0,5.695d0,las*5.3d0/
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
c enter taxinc > $1000 value                                                    
      data gr/23*15.d0,8*20.d0,30d0,
     & 40.d0,50.d0,60.d0,70.d0,80.d0,90.d0,8*100.d0,120.d0,
     4 120d0,155d0/
      data grsup/5.d0,30*15.d0,17*20.d0,las*20.d0/
      data aif01/                                                               
     &           2*1.0d0, 2*1.086d0  ,   1.104d0,1.159d0,2*1.198d0,             
     &           1.272d0,   1.32288d0,   1.338d0,1.38d0 ,  1.409d0,             
     &           1.429d0,   1.452d0  ,   1.454d0,1.472d0,  1.504d0,             
     &           1.541d0,   1.567d0  ,   1.588d0,1.662d0/                               
      data aif92/                                                               
     &         1.0525d0, 1.0845d0, 1.118d0,  1.147d0 , 1.1795d0,                
     &         1.2120d0, 1.2450d0, 1.266d0,  1.2895d0, 1.3295d0,                
     &         1.3730d0, 1.3950d0, 1.427d0,  1.4595d0, 1.505d0 ,                
     &         1.5640d0, 1.5995d0, 1.668d0,2*1.6955d0, 1.7365d0/                
      data ageded/                                                              
     s       900.0d0, 2*950.0d0, 2*1000.0d0, 2*1050.0d0, 2*1100.0d0,            
     s    2*1150.0d0,  1200.0d0, 2*1250.0d0,   1300.0d0,   1350.0d0,            
     s    2*1400.0d0,2*1450.0d0,   1500.0d0, 4*1550.0d0,   1600.0d0,            
     s    2*1650.0d0,  1700.0d0,   1750.0d0,   1850.0d0,   1950.0d0,
     5    1990d0,                                              
     j       700.0d0, 2*750.0d0,  2*800.0d0,  3*850.0d0,  2*900.0d0,            
     j     2*950.0d0,2*1000.0d0, 2*1050.0d0, 2*1100.0d0, 2*1150.0d0,            
     j     2*1200.d0,3*1250.0d0, 3*1300.0d0,   1350.0d0, 1400.d0,
     j     1500d0, 1581d0, 1622d0/                        
c standard deductions                                                           
      data dedj/                                                                
     3       6200.0d0,   6350.0d0,  6550.0d0,  6700.0d0,  6900.0d0,             
     8       7100.0d0,   7350.0d0,  8800.0d0,  9100.0d0,  9400.0d0,             
     3       9500.0d0,   9700.0d0, 10000.0d0, 10300.0d0, 10700.0d0,             
     8      10900.0d0,2*11400.0d0, 11600.0d0, 11900.0d0, 12200.0d0,             
     4      12400.0d0,2*12600.0d0, 12700.0d0, 24000.0d0, 24400.0d0,             
     &      24800.0d0,  25100.0d0, 25900.d0,  27700d0,   28200.0d0,
     5      30000.0d0/                                              
      data deds/                                                                
     &       3700.0d0,  3800.0d0,  3900.0d0,  4000.0d0,  4150.0d0,              
     &       4250.0d0,  4300.0d0,  4400.0d0,  4550.0d0,  4700.0d0,              
     &       4750.0d0,  4850.0d0,  5000.0d0,  5150.0d0,  5350.0d0,              
     &       5450.0d0,2*5700.0d0,  5800.0d0,  5950.0d0,  6100.0d0,              
     &       6200.0d0,2*6300.0d0,  6350.0d0, 12000.0d0, 12200.0d0,              
     &      12400.0d0, 12550.0d0, 12950.d0,  13850d0,   14600.0d0,
     5      15000.0d0/                                         
      data dedh/                                                                
     &       5450.0d0,  5600.0d0,  5750.0d0,  5900.0d0,  6050.0d0,              
     &       6250.0d0,  6350.0d0,  6450.0d0,  6650.0d0,  6900.0d0,              
     &       7000.0d0,  7150.0d0,  7300.0d0,  7550.0d0,  7850.0d0,              
     &       8000.0d0,  8350.0d0,  8400.0d0,  8500.0d0,  8700.0d0,              
     &       8950.0d0,  9100.0d0,  9250.0d0,  9300.0d0,  9350.0d0,              
     &      18000.0d0, 18350.0d0, 18650.0d0,  18800.0d0,19400.d0,
     3      20800.0d0, 21900.0d0, 22500.0d0/                         
c 2023-5 values guessed
      data dedw/                                                                
     &       7200.0d0,  7350.0d0,  7600.0d0,  7850.0d0,  9500.0d0,              
     &       9700.0d0, 10000.0d0, 10300.0d0, 10700.0d0, 10900.0d0,              
     &    2*11400.0d0, 11600.0d0, 11900.0d0, 12200.0d0, 12400.0d0,              
     &    2*12600.0d0, 12700.0d0, 24000.0d0, 24400.0d0, 24800.0d0,              
     1      25500.0d0, 25900.d0,  27700d0,29296d0,30099.0d0/ 
      dimension stda(7,2008:last)
      data stda/
     8  5450, 8000,600,300, 900,1050,1350,
     9  5700, 8350,650,300, 950,1100,1400,
     &  5700, 8400,650,300, 950,1100,1400,
     1  5800, 8500,650,300, 950,1150,1450,
     2  5950, 8700,650,300, 950,1150,1450,
     3  6100, 8950,650,350,1000,1200,1500,
     4  6200, 9100,650,350,1000,1200,1550,
     5  6300, 9250,700,350,1050,1250,1550,
     6  6300, 9300,700,350,1050,1250,1550,
     7  6350, 9350,700,350,1050,1250,1550,
     8 12000,18000,700,350,1050,1300,1600,
     9 12200,18350,750,350,1100,1300,1650,
     & 12400,18650,750,350,1100,1300,1650,
     1 12550,18800,750,350,1100,1350,1700,
     2 12950,19400,750,400,1150,1400,1750,
     3 13850,20800,850,400,1250,1500,1850,
     4 14600,21900,850,450,1300,1550,1950,
     5 15000,22500,900,450,1350,1600,2000/

c  XYZ rate tables                                                              
      data tab77 /                                                              
     &       1000.0d0, 2.0d0, 2000.0d0, 4.0d0, 3000.0d0, 4.5d0,                 
     &       4000.0d0, 5.5d0, 5000.0d0, 6.5d0,    1.e20, 7.5d0 /                
      data tab87 /                                                              
     &       1000.0d0, 2.0d0, 2000.0d0, 4.0d0, 3000.0d0, 4.5d0,                 
     &       4000.0d0, 5.5d0, 5000.0d0, 6.5d0, 7500.0d0, 7.5d0,                 
     &      20000.0d0, 7.8d0,    1.e20, 8.2d0/                                  
      data tab00 /                                                              
     &       1000.0d0, 1.9d0, 2000.0d0, 3.9d0, 3000.0d0, 4.4d0,                 
     &       4000.0d0, 5.4d0, 5000.0d0, 6.4d0, 7500.0d0, 7.4d0,                 
     &      20000.0d0, 7.7d0,    1.e20, 8.1d0/                                  
      data tab01 /                                                              
     &       1000.0d0,  1.6d0, 2000.0d0, 3.6d0, 3000.0d0, 4.1d0,                
     &       4000.0d0,  5.1d0, 5000.0d0, 6.1d0, 7500.0d0, 7.1d0,                
     &      20000.0d0,  7.4d0,    1.e20, 7.8d0/                                 
      data tab12 /                                                              
     &       1000.0d0,  1.6d0, 2000.0d0, 3.6d0, 3000.0d0, 4.1d0,                
     &       4000.0d0,  5.1d0, 5000.0d0, 6.1d0, 7500.0d0, 7.1d0,                
     &          1.e20,  7.4d0/                                                  
      data tab18 /                                                              
     &       1000.0d0,  1.125d0, 2000.0d0, 3.125d0, 3000.0d0, 3.625d0,          
     &       4000.0d0,  4.625d0, 5000.0d0, 5.625d0, 7500.0d0, 6.625d0,          
     &          1.e20,  6.925d0/                                                
      data tab21 /                                                              
     &       1000.0d0, 1.d0, 3000.0d0, 3.1d0, 4000.0d0,  4.5d0,                 
     &       5000.0d0, 5.5d0,  1.e20,  6.5d0/            
c use single rate rate schedule from The TaxBook
      data tab22/
     & 1661.d0,1.d0,4986.d0,3.d0,8310.d0,4.5d0,1.d20,6.d0/                       
                                                                                
      data xmp/                                                                 
     &        3* 750.0d0, 5*1000.0d0, 1040.0d0, 1080.0d0, 2*1900.0d0,           
     &          2000.0d0,   2050.0d0, 2150.0d0, 2300.0d0,   2350.0d0,           
     &          2450.0d0,   2500.0d0, 2550.0d0, 2650.0d0,   2700.0d0,           
     &          2750.0d0,   2800.0d0, 2900.0d0, 3000.0d0,   3050.0d0,           
     &          3100.0d0,   3200.0d0, 3300.0d0, 3400.0d0,   3500.0d0,           
     &        2*3650.0d0,   3700.0d0, 3800.0d0/                                 
      mst = int(d(2))
c A surviving spouse gets the federal joint standard deduction
c and age amount (Idaho Code 63-3022, IRC 63(c), 141 in 1977).
      mstd=mstsurv(mst)
c IRC 152(b)(1): from 2005 a claimed filer cannot claim anybody.
c Idaho takes the rule of its own year, too.
      nodeps=d(105).gt.0d0.and.(d(101).ge.2005d0.or.law.ge.2018)
      sep = 1                                                                   
      chcr=0d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      nblage = int(d(9)+d(10))
c Idaho 1988 on a federal year with the same kind of exemption.
c They differ only with option 79.
      iyr=int(d(101))
      idchoice=in(law,1987,1992).and.iyr.ne.law
      near88=law.eq.1988.and.in(iyr,1987,1990)
      oldfed=in(law,1987,1988).and.iyr.lt.1987
c Law87 saves the deduction before the federal election.
      fedstd=(law.eq.1987.and.iyr.eq.law).or.
     &       (in(law,1989,1992).and.in(iyr,1989,1992))
c Before 1979 the federal exemption includes a claimed filer
c and age. Neither counts under Idaho's 1987 law.
      dep87=law.eq.1987.and.iyr.le.1978.and.
     &      d(105).gt.0d0
      phas92=100000.d0/sep
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/sep              
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c     AGI                                                                       
c Basically federal agi definition                                              
      agi=c(2)                 
      taxable=c(79)
      if(idyears) then
         agi=cleanfagi(d,c)
c Keep taxable benefits on the same basis as federal AGI.
         if(taxable.gt.0d0)
     &      taxable=taxable+(agi-(c(2)-agimill(iyr)))
      endif
c Remove taxsim.for's .001 artificial dividend offset when it entered FAGI.
      if(law.ge.2018.and.d(101).ge.1987d0
     &   .and.int(d(101)).ne.2001.and.int(d(101)).ne.2002) then
         divoff=.001d0
         if(int(d(101)).gt.2025)
     &      divoff=.001d0*xndxa(2025)/xndxa(int(d(101)))
         agi=agi-divoff
      endif
c Idaho Code 63-3022(q)-(r), section 461(l) as of 1/1/20.
      if(law.ge.2018) agi=agi+(old461(d,law,1d0)-c(226))
c Idaho Code 63-3022D (1977 Ch. 83). Apply the state year's
c dollar limits to Form 2441 earnings, even under option 79. IRC 21
c needs a dependent, and a claimed filer has none.
      if(sep.eq.1.and..not.nodeps) then
         cap=2000d0
         if(law.ge.1982) cap=2400d0
         if(law.ge.2003) cap=3000d0
         if(law.eq.2021) cap=8000d0
         agi=agi-min(c(254),cap*min(2,nfedcare(d)))
      endif
      if(law.ge.1978) then                                                      
c state tax refunds,alt energy costs                                            
        agi=agi-d(22)
        agi=agi-d(38)
c Wages from jobs credit                                                        
        if(law.ge.1979.and.law.le.1986) agi=agi-xjobs(d,law)                 
        if(law.ge.1984)agi=agi-taxable
      endif                                 
c 2020 unemployment compensation taxes in full                                  
      if(law.eq.2020) agi = agi+d(82)-c(78)
c Deductions                                                                    
      sitax=d(50)
      usitded=c(30)
c Law79 leaves gifts out of Schedule A on the standard trial
c and in automatic mode when it takes a nonitemizer allowance.
      if((idyears.or.idchoice).and.in(iyr,1982,1986).and.
     &   (d(4).eq.-2d0.or.c(23).gt.0d0))
     &   usitded=usitded+c(231)
      if(law.ge.2018) then
         usitded = c(30)
         sitax = d(50)
         cap = 10000.d0/sep
         retax = d(51)
         usitax = sitax+retax
         if(usitax.gt.cap) sitax = max(0.d0,cap-retax)
         if(int(d(101)).ge.2025) sitax=max(0d0,min(d(50),
     &      c(215)-(d(51)+d(54))))
      elseif(idchoice.and.iyr.ge.2018.and.d(4).eq.-2d0) then
c The federal standard return elected neither income nor sales
c tax. Keep only property taxes within the federal SALT limit.
         sitax=max(0d0,c(215)-d(51)-d(54))
c Form 1040 line 10b already reduced the income Idaho starts with.
         if(iyr.eq.2020) usitded=usitded-c(235)
      endif
      xitded = max(0.d0,usitded-sitax)
      if(law.ge.2018.and.int(extnd(79)).ne.0.and.iyr.ge.1987)
     &   xitded=scheda79(d,c,law,d(51)+d(54))
      if(idchoice.and.iyr.le.1976) xitded=max(xitded,earlyitems)

c State Tax Declaration Phaseout                                                
c      xitded=max(0.d0,c(30)-d(50))
      if(law.ge.1991.and.law.le.2017) then        
         if(agi.gt.phas92.and.c(30).gt.0) then
c The standard election clears c(24), but leaves the federal
c reduction in c(34). Prorate it as on an itemized return.
            if(idchoice.and.c(26).eq.0d0) then
               xitded=xitded*(1d0-c(34)/c(30))
            else
               xitded=max(0d0,c(24)-sitax*c(24)/c(30))
            endif
         endif
      endif

c Standard deduction 
      if(law.eq.1977) then                                                      
         if(mstd.eq.1.or.mstd.eq.4.or.mstd.eq.7) then
            stded=twn(.16*agi,1700.0d0,2400.0d0)                                  
         else                                                                    
c IRC 141(b)-(c) as of 1/1/77. With option 79, other federal
c years can allow other exemptions or drop expenses. The joint
c limits offset that, so they stay.
            nsep=1
            if(in(iyr,1977,1978)) nsep=sep
            stded=twn(.16*agi,2100.d0/nsep,2800.d0/nsep)
         endif                                                                   
      elseif(idyears.and.law.eq.1979) then
c Use the 1979 zero bracket, before federal indexing. A
c surviving spouse has the joint amount, IRC 63(d)(1)(B).
         stded=filing(mstd,2300d0,3400d0,2300d0,1700d0)
      elseif(oldfed.or.near88.or.
     &       (in(law,1987,1992).and.iyr.ne.law)) then
c IRC 63(c), (f) and (h). Idaho Code 63-3022(l) lets a
c taxpayer choose this deduction even after itemizing on the
c federal return, where c(3) can be zero. Option 51=2 says a
c separate filer's spouse itemizes, so 63(c)(6) allows none.
         nsd=2
         add=600d0
         if(mstd.eq.1) nsd=1
         if(mstd.eq.4.or.mstd.eq.7) nsd=3
         if(nsd.ne.2) add=750d0
         if(law.ge.1988) add=ageadd(merge(2,1,nsd.eq.2),law)
c In 1987 age or blindness brings the 1988 basic amount too.
         stded=zbrack(nsd,merge(1988,law,
     &      law.eq.1987.and.nblage.gt.0))/sep
c Use the earnings by Idaho's year before the basic deduction cap.
         if(d(105).gt.0d0)
     &      stded=min(stded,max(dstded(law),idearned(d,law)))
         stded=stded+add*nblage
         if(sep.eq.2.and.int(extnd(51)).eq.2) stded=0d0
         if(in(iyr,1987,2023)) stded=max(0d0,stded+extnd(75))
      elseif(fedstd) then
c Idaho Code 63-3022(l). The separate amount already includes
c the married age allowance and half the joint basic amount.
         stded=max(0d0,c(244)+extnd(75))
      elseif(in(law,1978,1992)) then
         stded=c(3)
         if(in(law,1982,1986)) stded=stded+c(23)                   
         if(sep.eq.2) then                                                       
            if(law.ge.1988.and.law.le.1989) then                                  
               stded= stded-150.*nblage                                           
            elseif(law.eq.1990) then                                              
               stded= stded-150.*nblage+25.                                       
            elseif(in(law,1991,1992)) then                              
               stded= stded-200.*nblage                                           
            endif                                                                 
         endif                                                                   
      elseif(in(law,1993,1998)) then                                 
         if(mstd.eq.1) then
            stded=deds(law)                                                      
         else if(mstd.eq.4.or.mstd.eq.7) then
            stded=dedh(law)                                                      
         else                                                                    
            stded=dedj(law)/sep                                                  
         endif                                                                   
      else if(in(law,1999,2007)) then                                                 
         if(mstd.eq.1) then
            stded=deds(law)                                                      
         else if(mstd.eq.4.or.mstd.eq.7) then
            stded=dedh(law)                                                      
c 63-3022N adds to a joint return only, not a surviving spouse.
         else if(mstd.eq.2) then
            stded=dedj(law)                                                      
         else                                                                    
            stded=dedw(law)/sep                                                  
         endif                                                                   
      elseif(in(law,2008,2010).and.iyr.eq.law) then
c Idaho Form 40 allows the federal standard deduction including
c Schedule L even when federal itemized deductions are taken.
         stded=c(177)
c IRC 63(c)(6)(A) bars it when the other spouse itemizes.
         if(sep.eq.2.and.int(extnd(51)).eq.2) stded=0d0
      elseif(in(law,2008,2024)) then
         basic=idbasic(d,c,law,stda(1,law))
c A separate filer adds the married amount, 1,350 in 2021.
         if(mst.eq.2.or.mstd.ne.mst.or.sep.eq.2) then
            stded=basic+stda(6,law)*(d(9)+d(10))
         else
            stded=basic+stda(7,law)*(d(9)+d(10))
         endif
c IRC 63(c)(7) and Schedule L use the state year. The federal
c standard trial may have cleared the property tax in d(51).
         if(in(law,2008,2009)) stded=stded+
     &      min(max(0d0,d51),merge(1000d0,500d0,mst.eq.2))
         if(in(law,2009,2010)) stded=stded+max(0d0,d(55))
         if(law.le.2010.and.sep.eq.2.and.int(extnd(51)).eq.2)
     &      stded=0d0
      else
         stded=c(3)
      endif
c Form 40 for 2021, line 16 worksheet, step 6: cash gifts of up to
c $300, or $600 on a joint return, are added.
      gifts=0d0
      if(law.eq.2021) then
         gifts=twn(d(58),0d0,merge(600d0,300d0,mst.eq.2))
         stded=stded+gifts
      endif
c Form 40: a separate filer whose spouse itemizes must itemize too
c (option 51 at 2). The filing chart keeps the amount.
      chart=stded-gifts
      if(in(law,2011,2024).and.sep.eq.2.and.
     &   int(extnd(51)).eq.2) stded=0d0
c nblage- number of age and blind exemptions                                    
c IRC 63(c)(5). Limit the basic amount before adding age.
      if(in(law,1993,2007).and.d(105).gt.0d0) then
         earned=depearn
c Another federal year can treat self-employment tax differently.
         if(iyr.ne.law) earned=idearned(d,law)
         if(int(extnd(88)).eq.1) then
            earned=wdollar(earned,d)
         else
            earned=wcent(earned,d)
         endif
         stded=min(stded,max(dstded(law),earned+dstdadd(law)))
      endif
      if(nblage.ge.1.and.law.eq.1987.and..not.oldfed.and.
     &   .not.fedstd) then
           if(mst.eq.1) then                                                    
              stded=3750.+750.*(nblage-1)                                       
           else if(mstd.eq.2.or.mstd.eq.5) then
              stded=5600.+600.*(nblage-1)                                       
           else if(mst.eq.3.or.mst.eq.6) then                                   
              stded=3100.+600.*(nblage-1)                                       
           else                                                                 
              stded=5150.+750.*(nblage-1)
c Preserve the prior result under option 79 when later
c federal exemption rules differ.
              if(iyr.gt.1987) stded=5100.+800.*(nblage-1)
           endif                                                                
      elseif(nblage.ge.1.and.in(law,1993,2007)) then
           if(mstd.eq.1.or.mstd.eq.4.or.mstd.eq.7) then
              nmst=1                                                            
           else                                                                 
              nmst=2                                                            
           endif                                                                
           stded=stded+ageded(law,nmst)*nblage                                  
      endif                                                                     
      if(dep87.or.(law.eq.1987.and.iyr.gt.1987.and.
     &   d(105).gt.0d0)) then
c IRC 63(c)(5), (f), (h). Limit the basic amount before age.
         basic=zbrack(1,1987)
         if(nblage.gt.0) basic=zbrack(1,1988)
c Nonprop counts as earnings, as in
c doc/fed-dependent-fellowship.md.
         stded=min(basic,max(500d0,idearned(d,law)))+750d0*nblage
      elseif(d(105).gt.0.and.in(law,1987,1992).and.
     &       .not.(in(law,1988,1992).and.iyr.ne.law).and.
     &       .not.(near88.or.oldfed.or.fedstd)) then
         stded=min(stded,max(dstded(law),c(37)+350d0))
      endif                                                                     
      if((fedstd.or.in(law,1993,2007)).and.sep.eq.2.and.
     &   int(extnd(51)).eq.2) stded=0d0

c Enhanced deduction for seniors probably a mistake
      if(.false.) then
      if(law.le.2024) then 
         age65ded=0d0
         if(d(205).ge.65.or.d(9).gt.0) age65ded=6000d0
         if(d(206).ge.65.or.d(9).eq.2) age65ded=age65ded+6000d0
         excess=max(0d0,agi-75000*d(9))
         age65ded=max(0d0,age65ded-.06*excess)
      elseif(in(law,2025,2028)) then 
         age65ded=c(221)
      endif
      else
         age65ded=0
      endif
      deduc=max(xitded,stded)

c The federal exemptions at Idaho's own amount in 1979 (ch. 255)
c and 1988 (ch. 373). Under IRC 151 from 1987, age and blindness
c no longer count as exemptions, nor does a claimed filer.
      exemp = c(83)
c IRC 151(d)(5) follows Idaho's law year under option 79.
      if(law.ge.2018) exemp=0d0
      if(dep87) exemp=d(8)*exem(1987)
      if(law.eq.1979.and.in(iyr,1979,1986))
     &   exemp=c(83)*xmp(1979)/max(1000d0,xmp(iyr))
      if(near88) exemp=c(83)*xmp(1988)/exem(iyr)
      if(oldfed) exemp=(d(7)+d(8))*xmp(law)
c Taxable income                      
      taxinc=max(0.0d0,agi-deduc-exemp-age65ded)
c Apply the schedule to cents, keeping the full percentage
c deduction until taxable income is complete.
      if(idyears.and.law.eq.1977.and.sep.eq.2) then
c Reuse the base return's cent adjustment in the marginal
c rate pass, for the same deduction trial.
         k=min(4,max(0,int(-d(4))))
         l=min(1,max(0,int(d(254))))
         if(fdiff.eq.0d0) resid(k,l)=wcent(taxinc,d)-taxinc
         taxinc=taxinc+resid(k,l)
      endif

c 2018+ Qualified business income deduction                                     
      if(law.ge.2018)
     &   taxinc=max(0d0,taxinc-qbiid(d,c,law,stded,age65ded))
c Tax before credits calculation                                                
c Married filing jointly and Head of households have the same tax rate schedule 
      txp = 1                
      if(law.le.2022.and.
     & (mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5)) txp = 2                  
      tinc = taxinc/txp                                                         
      if(law.le.1986) then                                                      
        call look(tab77,tinc,6,n,stat,1.0d00,0.0d0,rt,d)                     
      else if(law.ge.1987.and.law.le.1999) then                                 
        call look(tab87,tinc,8,n,stat,1.0d00,0.0d0,rt,d)                     
      else if(law.eq.2000) then                                                 
        call look(tab00,tinc,8,n,stat,1.0d00,0.0d0,rt,d)                     
      else if(law.ge.2001.and.law.le.2011) then                                 
         call look(tab01,tinc,8,n,stat,aif01(law),0.0d0,rt,d)                
      else if(law.ge.2012.and.law.le.2017) then                                 
         call look(tab12,tinc,7,n,stat,aif01(law),0.0d0,rt,d)                
      else if(law.ge.2018.and.law.le.2020) then                                 
c all tax rates decreased by 0.475%                                             
         call look(tab18,tinc,7,n,stat,aif01(law),0.0d0,rt,d)                
      else if(law.eq.2021) then                                                 
         call look(tab21,tinc,5,n,stat,aif01(law),0.0d0,rt,d)
      else if(law.eq.2022) then
         call look(tab22,tinc,4,n,stat,      1.d0,0.0d0,rt,d)                
      else if(law.ge.2023) then
         sub=suba(law)
         if(d(2).eq.2.or.d(2).eq.4)sub=2d0*suba(law) 
         rt=rate23(law)/100d0
         stat=rt*max(0d0,taxinc-sub)
      endif                                                                     
      statax = stat * txp                                                       
      taxbc = statax
c  Credits                                                                      
c nonref Child Tax Credit 2018+                                                 
      ctc = 0.d0                                                             
      if(law.ge.2018) then                                                      
c Corrected 2021 Form 40 line 25 includes age 17. The dep17
c column already reflects that year. With ages, use state law.
         nkid=numlt(17,d)
         if(law.eq.2021.and.agevars) nkid=numlt(18,d)
         ctc=205d0*nkid
      endif                                                                     
      if(nodeps) ctc=0d0
      ctc = min(ctc,statax)
c  Grocery credit        
      d78=d(7)+d(8)                                                       
      gcred=0d0
      if(.true.) then 
         if(law.eq.1977) then
            gcred = d78*15 + d(9)*5
         else if(law.gt.1977.and.law.le.2000) then
            gcred=(d(7)+d(8)+d(9))*15
         else if(law.gt.2000.and.law.le.2007) then
            gcred=(d78)*20+d(9)*15
         else if(law.gt.2007) then
            gcred = d78*gr(law)
c Idaho excludes the artificial dividend and includes the limit.
            if(law.le.2014) then
               groceryinc=taxinc-agimill(iyr)
               if(int(extnd(88)).gt.0) then
                  groceryinc=wdollar(groceryinc,d)
               else
                  groceryinc=wcent(groceryinc,d)
               endif
               if(groceryinc.le.1000d0) then
                  if(law.le.2013)gcred = gcred + d78*20
                  if(law.eq.2014)gcred = gcred + d78*10
               endif
            endif
            if(law.le.2024) gcred = gcred + d(9)*20
         endif
      endif
c no grocery credit for dependent returns                                       
      if(d(105).gt.0.d0) gcred = 0.d0

c Investment credit                                                             
      itc=min(d(33),.5*statax)                                               
      polc=0.                                                                   
      if(law.ge.1979)polc=min(.5*d(65),5.*d(7))                           

c Form 40 exempts blind filers from the Permanent Building Fund.
      bfund=0d0
      gy=hy-d(91)+taxable
      if(idyears.and..not.ispuf) gy=gy-.001d0
      mustfile=.false.
      if(law.le.1996.or.d(10).eq.0d0) then
c The filing chart doesn't count the gifts of 2021.
         if(.not.in(law,2011,2024)) chart=stded
         mustfile=idmustfile(d,c,law,chart,gy)
      endif
c 1977 ch. 104 suspended the fund tax for one year.
      if(mustfile.and.law.ne.1977.and.d(10).eq.0d0) bfund=10d0
c Idaho Code 63-3024A. Below the limit only personal relief
c remains. The law's "over sixty-two (62)" stays the same from
c 1977 to 1996, and Forms 40 from 1994 read it as 62 or older.
      if(law.le.1996.and..not.mustfile.and.d(105).eq.0d0) then
         nolder=count(d(205:204+int(d(7))).ge.62d0)
         gcred=15d0*max(nolder,int(d(9)),int(d(10)))
     &        +d(9)*merge(5d0,15d0,law.eq.1977)
      endif                                                                     

      credit = itc+polc+gcred+ctc
      statax = statax+bfund-credit 
c Idaho Code 63-3024B(2)-(4). Eligibility uses the later of
c the two required returns. Approximate the earlier Form 40
c line 20 (2019 or 2020) with current tax before credits.
      filers=max(1d0,d(7))
      people=filers+d(8)
      if(nodeps) people=filers
      rebate=rebatef(max(50d0*people,.09d0*taxbc),law,2020,2021)
     &      +rebatef(max(75d0*people,.12d0*taxbc),law,2021,2022)
     &      +rebatef(max(300d0*filers,.10d0*taxbc),law,2021,2022)

      statax=statax-rebate
      return                                                                    
      end                                                                       
      subroutine idtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2022) then 
         call idtax77(d,c,statax,law)
      else
         call idtax22(d,c,statax,law)
      endif
      return 
      end

c Schedule A by the state year's limit on state and local taxes.
c The federal year had another limit, or none before 2018. salt is
c the tax to count: Form 40 line 14 leaves the income tax out.
      double precision function scheda79(d,c,law,salt)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255)
      iyr=int(d(101))
      sep=1d0
      if(d(2).eq.3.or.d(2).eq.6) sep=2d0
      used=d(50)+d(51)+d(54)
      if(iyr.ge.2018) used=c(215)
      fagi=c(2)-agimill(iyr)/stflate(d)
      cap=saltlimf(law)
      if(law.ge.2025) cap=cap-.3d0*twn(fagi-500000d0/sep,0d0,1d5)
c IRC 164(b)(7): 40,400 for 2026, 1 percent more each year to 2029,
c then 10,000 again. Projected returns are in 2025 dollars.
      iyear=iyr+int(extnd(79))
      if(iyear.gt.2025) then
         flate=stflate(d)
         cap=10000d0
         grow=1.01d0**(iyear-2026)
         if(iyear.le.2029) cap=max(cap,40400d0*grow
     &      -.3d0*max(0d0,fagi*flate-505000d0*grow/sep))
         cap=cap/flate
      endif
      scheda79=max(0d0,c(30)-used+min(cap/sep,salt))
      end

c Form 40 line 18. Option 79 changes the year of the federal
c deduction, but the income limit still starts at federal AGI.
c Form 8995 line 11 takes off the federal deduction, which counts
c the state income tax on Schedule A within the SALT limit of the
c state year. senior is that year's deduction from age 65.
      double precision function qbiid(d,c,law,stded,senior)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),pay(255),se(255),saved(2)
      common /psubr/ dummy(13),extnd(0:100)
      common/cficachg/foasdi,femtx
      logical etotal
      qbiid=c(181)
      iyr=int(d(101))
      if(int(extnd(79)).eq.0.or.iyr.lt.1987) return
c Projected state returns arrive in 2025 dollars, including the
c artificial dividend in both AGI and qualified dividends.
      flate=stflate(d)
      fagi=c(2)-agimill(iyr)/flate
c Option 51 takes one of the deductions for everybody.
      amount=stded
      if(int(extnd(51)).ne.1)
     &   amount=scheda79(d,c,law,d(50)+d(51)+d(54))
      if(int(extnd(51)).ne.2) amount=max(stded,amount)
      base=fagi-amount-senior
      etotal=extnd(86).gt.0d0
      schede=sum(d(74:79))+d(213)+max(0d0,d(73))
      if(etotal) schede=d(142)
      call form461(d,law,schede,etotal,d17,dis,eblnii,ptbus,ptsst,
     &             share)
c Schedule SE uses the state year's wage base. Use nominal
c earnings for its $400 floor and preserve federal FICA slopes.
      pay=d
      pay(11:17)=d(11:17)*flate
      pay(85:86)=d(85:86)*flate
      pay(211:216)=d(211:216)*flate
      saved=[foasdi,femtx]
      call sstax(pay,se,min(2026,iyr+int(extnd(79))))
      foasdi=saved(1)
      femtx=saved(2)
      call qbiparts(d,law,base,d(12)-eicdiv()/flate,ptbus,ptsst,
     &     se(209)/flate,se(210)/flate,se(213)/flate,perc,
     &     sesh,sesw,amount,cap)
      qbiid=max(0d0,min(amount,cap))
      end

      subroutine idtax22(d,c,statax,law)
c guessed at gr,dstdadd,dstded
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in,idmustfile,nodeps
      double precision idbasic,idearned
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),gr(2022:last)              
      dimension tab22(2,4), 
     & ageded(2022:last,2), dedj(2022:last),deds(2022:last),                    
     & dedh(2022:last),dedw(2022:last),
     & dstdadd(1987:last) 
      dimension rate23(2023:last)
      double precision itc                                                  
      dimension suba(2023:last)
      integer sep                                                               
      dimension dstded(1987:last)            
 
      data suba/4489d0,4673d0,las*4811d0/
c Standard deduction worksheet for Dependents
      data dstdadd/35*350.d0,3*400.d0,las*450d0/                                  
      data dstded   /4*500.d0,550.d0,3*600.d0,3*650.d0,3*700.d0,                
     &  3*750.d0,2*800.d0,3*850.d0,900.d0,3*950.d0,2*1000.d0,4*1050.d0,         
     &  3*1100.d0,1150.d0,1250d0,1317d0,1350d0/                                                              
      data rate23/5.8d0,5.695d0,las*5.3d0/

c enter taxinc > $1000 value                                                    
      data gr/100.d0,120.d0,120d0,155d0/
      data ageded/ 
     s 1750.d0, 1850.d0, 1950d0, 1990d0,                                              
     j 1400.d0, 1500.d0, 1581d0, 1622d0/                        
c standard deductions                                                           
      data dedj/                                                                
     2 25900.d0,  27700d0,   28200.0d0, 30000.0d0/                                              
      data deds/                                                                
     2      12950.d0,  13850d0,   14600.0d0,
     5      15000.0d0/                                         
      data dedh/                                                                
     2     19400.d0, 20800.0d0, 21900.0d0, 22500.0d0/                         
c 2023-5 values guessed
      data dedw/                                                                
     2 25900.d0,  27700d0,29296d0,30099.0d0/ 
      dimension stda(7,2022:last)
      data stda/
     2 12950,19400,750,400,1150,1400,1750,
     3 13850,20800,850,400,1250,1500,1850,
     4 14600,21900,850,450,1300,1550,1950,
     5 15750,23625,900,450,1350,1600,2000/

c  XYZ rate tables                                                              
c use single rate rate schedule from The TaxBook
      data tab22/
     & 1661.d0,1.d0,4986.d0,3.d0,8310.d0,4.5d0,1.d20,6.d0/                       
                                                                                
      mst = int(d(2))                                                        
c IRC 152(b)(1): from 2005 a claimed filer cannot claim anybody.
c Idaho takes the rule of its own year, too.
      nodeps=d(105).gt.0d0.and.(d(101).ge.2005d0.or.law.ge.2018)
      sep = 1                                                                   
      chcr=0d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      nblage = int(d(9)+d(10))                                            

c     AGI                                                                       
c Basically federal agi definition                                              
      agi=c(2)      
c Remove taxsim.for's .001 artificial dividend offset when it entered FAGI.
      if(d(101).ge.1987d0
     &   .and.int(d(101)).ne.2001.and.int(d(101)).ne.2002) then
         divoff=.001d0
         if(int(d(101)).gt.2025)
     &      divoff=.001d0*xndxa(2025)/xndxa(int(d(101)))
         agi=agi-divoff
      endif
c state tax refunds,alt energy costs                                            
      agi = agi-d(22)-d(38)  
c Form 39R Part B uses Form 2441 earnings with Idaho's own
c $12,000 expense limit from 2023 (Idaho Code 63-3022D).
      if(sep.eq.1.and.nfedcare(d).gt.0.and.
     &   .not.nodeps) agi=agi-min(c(254),12000d0)

c Wages from jobs credit                                                        
      agi=agi-c(79)                                       

c Deductions                                                                    
      sitax=d(50)
      usitded=c(30)
      sitax = d(50)
      cap = 10000.d0/sep
      retax = d(51)
      usitax = sitax+retax
      if(usitax.gt.cap) sitax = max(0.d0,cap-retax)
c Form 40, line 14: from 2025 the federal limit isn't $10,000. Take
c what it leaves on Schedule A after the property taxes.
      if(int(d(101)).ge.2025) sitax=max(0d0,min(d(50),
     &   c(215)-(d(51)+d(54))))
      xitded = max(0.d0,usitded-sitax)
      if(int(extnd(79)).ne.0.and.int(d(101)).ge.1987)
     &   xitded=scheda79(d,c,law,d(51)+d(54))

c Filing follows the state year's basic deduction even when
c forced federal itemization sets c(3) to zero.
      basic=idbasic(d,c,law,stda(1,law))
c Keep federal treatment for same-year returns and for federal
c 2025 beside a projected year. law stops at 2025, so an older
c federal year beside a projected one reaches or passes it.
      if(law.le.2024.or.(int(d(101)).lt.law.and.
     &   int(d(101))+int(extnd(79)).ge.law).or.
     &   (int(d(101)).gt.law.and.
     &   int(d(101))+int(extnd(79)).eq.law)) then
         if(mst.eq.2.or.mstsurv(mst).ne.mst.or.sep.eq.2) then
            stded=basic+stda(6,law)*(d(9)+d(10))
         else
            stded=basic+stda(7,law)*(d(9)+d(10))
         endif
      else
         stded=c(3)
      endif  
c Form 40: a separate filer whose spouse itemizes must itemize too.
      if(sep.eq.2.and.int(extnd(51)).eq.2) stded=0d0
 
c IRC 151(d)(5)(C), Schedule 1-A. Option 79 shifts the law
c year but not ages. The phaseout and deduction are unindexed.
      iyear=int(d(101))+int(extnd(79))
      age65ded=0d0
      if(int(extnd(79)).eq.0) then
         if(in(law,2025,2028)) age65ded=c(221)
      elseif(in(iyear,2025,2028).and.sep.eq.1.and.d(9).gt.0) then
         flate=stflate(d)
         agi65=wcent(cleanfagi(d,c),d)*flate
         start=merge(150000d0,75000d0,mst.eq.2)
         excess=twn(agi65-start,0d0,100000d0)
         age65ded=(6000d0-.06d0*excess)*d(9)/flate
      endif
      deduc=max(xitded,stded)

c All years here have zero personal exemptions (IRC 151(d)(5)).
      exemp=0d0
c Taxable income                      
      taxinc=max(0.0d0,agi-deduc-exemp-age65ded)
c 2018+ Qualified business income deduction                                     
      taxinc=max(0d0,taxinc-qbiid(d,c,law,stded,age65ded))

c Tax before credits calculation                                                
c Married filing jointly and Head of households have the same tax rate schedule 
      txp = 1                
      if(law.le.2022.and.
     & (mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5)) txp = 2                  
      tinc = taxinc/txp                                                         
      if(law.eq.2022) then
         call look(tab22,tinc,4,n,stat,      1.d0,0.0d0,rt,d)                
      else if(law.ge.2023) then
         sub=suba(law)
         if(d(2).eq.2.or.d(2).eq.4)sub=2d0*suba(law) 
         rt=rate23(law)/100d0
         stat=rt*max(0d0,taxinc-sub)
      endif                                                                     
      statax = stat * txp                                                       
      taxbc = statax
c  Credits                                                                      
c nonref Child Tax Credit 2018+                                                 
      ctc = 205.d0*numlt(17,d)       
      if(nodeps) ctc=0d0
      ctc = min(ctc,statax)
c  Grocery credit        
      d78=d(7)+d(8)                                                       
      gcred = d78*gr(law)
      if(law.le.2024) then
         gcred=gcred+d(9)*20
      endif

c no grocery credit for dependent returns                                       
      if(d(105).gt.0.d0) gcred = 0.d0

c Investment credit                                                             
      itc=min(d(33),.5*statax)                                               
      polc=min(.5*d(65),5.*d(7))                           

c Form 40 exempts blind filers from the Permanent Building Fund.
      bfund=0d0
      gy=int(d(159))-d(91)+c(79)
      if(d(10).eq.0) then 
c Include age and blindness even if federal itemization or the
c extra 2025 senior deduction changes taxable income.
         cutoff=basic+stda(7,law)*nblage
         if(idmustfile(d,c,law,cutoff,gy)) bfund=10d0
      endif                                                                     
      credit = itc+polc+gcred+ctc
      statax = statax+bfund-credit 
      rebate=0.d0
      return                                                                    
      end                                                                       

      double precision function idbasic(d,c,law,stda)
c Form 40 standard deduction worksheet before age and blindness.
      implicit double precision(a-h,o-z)
      logical in
      common /psubr/ dummy(13),extnd(0:100)
      double precision idearned
      dimension d(255),c(255),stda(7)
      if(d(2).eq.4d0) then
         idbasic=stda(2)
         if(mstsurv(4).eq.5) idbasic=2d0*stda(1)
      elseif(d(105).gt.0d0) then
c Form 40 line 16 worksheet. Dependents use the single cap even
c with d(7)=0. The caller adds age and blindness after the cap.
c https://tax.idaho.gov/wp-content/uploads/forms/EIN00046/
c EIN00046_10-30-2017.pdf#page=9
         if(law.le.2024) then
c d(11) includes the mtr=86 step. Keep business losses signed.
c Form 1040 lines 7, 12 and 18 less line 27. As in law87,
c positive nonprop represents a taxable fellowship. Schedule SE
c uses a special deduction in 2011 and 2012.
c https://www.irs.gov/pub/irs-prior/f1040sse--2012.pdf#page=2
            semp=d(17)+d(211)+d(214)+d(212)+d(215)
            seded=.5d0*c(175)
            if(d(101).eq.2011.or.d(101).eq.2012) seded=c(214)
            earned=d(11)+semp+max(0d0,d(21))-seded
         else
c Include synthetic mtr=86 spouse-wage steps on single dependents.
            earned=c(211)-.5d0*c(175)
            if(d(2).eq.1d0) earned=earned+d(86)
         endif
c Option 79 pairs this year with another federal year. A
c projected year arrives as law 2025.
         iyr=int(d(101))
         iyear=iyr+int(extnd(79))
         if((in(law,2008,2010).or.law.ge.2018).and.iyr.ne.law.and.
     &      (iyear.eq.law.or.iyr.lt.law.and.iyear.gt.2025))
     &      earned=idearned(d,law)
         idbasic=min(stda(1),max(stda(5),earned+stda(4)))
      else
         idbasic=stda(1)*d(7)
      endif
      return
      end

c Earnings of a claimed filer on the federal worksheet of Idaho's
c year, for a return of another federal year. A positive nonprop is
c a taxable fellowship. From 1990 half of the self-employment tax
c comes off. The cap of Social Security tax doesn't matter: such
c earnings are far over the basic deduction. The $400 of IRC
c 1402(b)(2) isn't indexed, but d is in 2025 dollars beside a
c projected year.
      double precision function idearned(d,law)
      implicit double precision(a-h,o-z)
      dimension d(255)
      semp=d(17)+d(211)+d(214)+d(212)+d(215)
      half=0d0
      if(law.ge.1990.and..9235d0*semp*stflate(d).ge.400d0)
     &   half=.5d0*.153d0*.9235d0*semp
c P.L. 111-312 and 112-96: 59.6% of 10.4% and half of 2.9%.
      if((law.eq.2011.or.law.eq.2012).and.half.gt.0d0)
     &   half=(.596d0*.104d0+.5d0*.029d0)*.9235d0*semp
      idearned=max(0d0,d(11)+semp+max(0d0,d(21))-half)
      end

      logical function idmustfile(d,c,law,threshold,gy)
c Idaho Code 63-3030 and 63-3082. Form 40 filing charts.
      implicit double precision(a-h,o-z)
      double precision idearned
      dimension d(255),c(255)
      common/xcom/x(55)
      logical isexe,agevars,depvars,ispuf,overcent,in
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      mst=int(d(2))
      if(law.lt.1996) then
c Idaho Code 63-3030(a)(1), 1977 ch. 85 and 1981 ch. 291.
         mst=mstsurv(mst)
         if(law.lt.1981) then
            xlim=filing(mst,2350.,3400.,2350.,750.)
            if(d(3).ne.2d0) xlim=xlim+750d0*d(9)
            if(mst.eq.5) xlim=2650d0
         else
            xlim=filing(mst,3300.,5400.,3300.,1000.)
            if(d(3).ne.2d0) xlim=xlim+1000d0*d(9)
            if(mst.eq.5) xlim=4400d0
         endif
c Count positive receipts separately, including each spouse.
         gross=max(0d0,d(85))+max(0d0,d(86))
     &        +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &        +sum(max(0d0,d(18:24)))+max(0d0,d(68))+max(0d0,d(70))
     &        +sum(max(0d0,d(72:79)))+sum(max(0d0,d(211:215)))
     &        +c(78)+c(79)
c The federal year sets the dividend exclusion. In 1981
c interest shares it, but a loss cannot offset dividends.
         iyr=int(d(101))
         divoff=merge(0d0,.001d0,ispuf)
         if(iyr.ne.1981) gross=gross+max(0d0,d(14))
         if(iyr.eq.1981) then
            gross=gross+max(0d0,max(0d0,d(12)-divoff)
     &           +max(0d0,d(14))-merge(400d0,200d0,mst.eq.2))
         elseif(iyr.lt.1987) then
            gross=gross+c(4)
         else
            gross=gross+max(0d0,d(12)-divoff)
            if(c(79).gt.0d0)
     &         gross=gross+cleanfagi(d,c)-c(2)+agimill(iyr)
         endif
         idmustfile=wcent(gross,d).ge.xlim
c The higher limit leaves out a claimed filer under federal
c section 6012(a)(1)(C), who files from 1000. Federal law names
c other income of 1000 through 1986, and in 1987-88 income over
c the deduction, which includes 750 for age or blindness.
c Idaho 1989 ch. 181 writes the 1000 of other income itself.
         if(law.ge.1981.and.d(105).gt.0d0) then
            earned=max(0d0,d(85))+max(0d0,d(86))+max(0d0,d(21))
     &           +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &           +sum(max(0d0,d(211:212)))+sum(max(0d0,d(214:215)))
            if(in(law,1987,1988)) then
               chart=zbrack(1,merge(1988,law,d(9)+d(10).gt.0d0))
               chart=min(chart,max(500d0,idearned(d,law)))
     &            +750d0*(d(9)+d(10))
               if(wcent(gross,d).ge.1000d0.and.
     &            wcent(gross,d).gt.wcent(chart,d)) idmustfile=.true.
            elseif(wcent(gross-earned,d).ge.1000d0) then
               idmustfile=.true.
            endif
         endif
         return
      endif
      if(d(105).gt.0d0) then
c Preserve the single dependent fallback when the worksheet
c below does not apply.
         if(law.le.2020) then
            xlim=2300d0+1000d0*d(9)
         elseif(law.le.2022) then
            xlim=12550d0+1700d0*d(9)
         elseif(law.eq.2025) then
            xlim=15000d0+2000d0*d(9)
         else
            xlim=idlimit(1,int(d(9)),law)
         endif
         idmustfile=overcent(gy,xlim)
      else
c IRC 6012 excuses only income below the limit. Compare cents.
c Form 40 counts income and gains, not losses or transfers.
         xlim=idlimit(mstsurv(mst),int(d(9)),law)
         gross=max(0d0,d(85))+max(0d0,d(86))
     &        +max(0d0,d(14))+max(0d0,d(12))
     &        +max(0d0,d(17)-d(216))+max(0d0,d(216))
     &        +sum(max(0d0,d(18:24)))+max(0d0,d(68))+max(0d0,d(70))
     &        +sum(max(0d0,d(72:79)))+max(0d0,d(82))
     &        +sum(max(0d0,d(211:215)))+c(79)
         idmustfile=anint(gross*100d0).ge.xlim*100d0
      endif
      cutoff=threshold
c Form 40 filing chart from 2018. Separate filers of any age
c must file at $5 gross income, with or without dependents.
      if(law.ge.2018.and.d(3).eq.2d0) then
         cutoff=5d0
c IRC 152(b)(1): from federal 2005 a claimed filer cannot
c claim dependents, even when the input lists children.
      elseif(d(2).ne.1d0.or.(d(8).ne.0d0.and.
     &       .not.(d(105).gt.0d0.and.d(101).ge.2005d0))) then
         return
c Use gross income for the dependent worksheet. Household income
c (gy) omits fellowships and can net losses against receipts.
      elseif(d(105).gt.0d0.and.(d(9)+d(10).gt.0d0.or.
     &       in(law,2018,2024))) then
c Idaho adopted IRC 6012(a)(1) in 1996 (Ch. 37). Before the
c state worksheet starts, use the federal basic plus age/blind
c amount before itemization and Schedule L additions.
         if(law.lt.2011) then
            if(law.ne.int(d(101))) return
            cutoff=c(244)
         endif
      else
c Other singles use the chart for wages, interest and dividends.
c Select it on the original row before any marginal income step.
         if(law.lt.2018.or.d(9)+d(10).gt.0d0) return
         if(min(x(11)+x(12),x(14)).lt.0d0) return
         if(any(x(15:20).ne.0d0)) return
         if(max(x(21),x(35)+x(36)).ne.0d0.or.x(22).ne.0d0) return
         if(x(53).ne.0d0.or.any(d(211:216).ne.0d0)) return
      endif

c The dependent tests reduce to gross income above the worksheet
c deduction including age and blindness after the single cap.
c Other filers must file at the threshold itself.
c Form 40 and Form 1040 Chart A count gross receipts and gains.
c A loss in one category cannot reduce income from another.
c Use positive business income where receipts are unavailable.
c Remove only the CSV dividend marker, including in projected years.
      divoff=merge(0d0,.001d0,ispuf)
      lawst=int(d(101))+int(extnd(79))
      if(lawst.gt.2025) then
         if(int(extnd(21)).gt.1) lawst=int(extnd(21))
         divoff=divoff*xndxa(2025)/xndxa(lawst)
      endif
      gross=max(0d0,d(11))+max(0d0,d(14))+max(0d0,d(12)-divoff)
     &     +sum(max(0d0,d(17:24)))+max(0d0,d(68))+max(0d0,d(70))
     &     +sum(max(0d0,d(72:79)))+max(0d0,d(82))
     &     +sum(max(0d0,d(211:215)))
c Count only the taxable part of Social Security. On a benefits
c probe the single filer's Form 1040 worksheet uses gross income
c before benefits, without the dividend offset.
      taxable=c(79)
      if(taxable.gt.0d0.and.d(3).eq.2d0) then
c Separate returns use a different Social Security worksheet.
c Remove only the dividend marker's effect on taxable benefits.
         taxable=taxable-max(0d0,c(2)-cleanfagi(d,c)-divoff)
      elseif(taxable.gt.0d0.and.d(101).ge.2018d0) then
         excess=max(0d0,gross+.5d0*d(91)-c(203))
         taxable=min(.85d0*d(91),.5d0*min(d(91),9000d0,excess)
     &           +.85d0*max(0d0,excess-9000d0))
      endif
      gross=gross+taxable
c Compare directly with a binary-roundoff tolerance so exact ties
c (including half-cent totals and large cancellations) stay tied
c while genuine fractional-cent steps remain distinct.
      scale=abs(d(11))+abs(d(14))+abs(d(12))+sum(abs(d(17:24)))
     &     +abs(d(68))+abs(d(70))+sum(abs(d(72:79)))+abs(d(82))
     &     +sum(abs(d(211:215)))
     &     +abs(taxable)+abs(cutoff)+abs(x(11))+abs(x(12))
     &     +abs(x(13))+abs(x(14))+1d0
      tol=64d0*epsilon(1d0)*scale
      if(d(105).gt.0d0) then
         idmustfile=gross-cutoff.gt.tol
      else
         idmustfile=gross-cutoff.ge.-tol
      endif
      return
      contains
      double precision function idlimit(mst,older,law)
c Idaho Code 63-3030 adopts IRC 6012(a)(1) from 1996.
c Use federal basic deductions and exemptions before itemizing.
      implicit none
      integer mst,older,law
      double precision zbrack,exem,personal,age(2,1996:2025)
c Age additions from law87 bbrack and the 2025 Form 40 chart.
c Single or head, then joint or surviving spouse.
      data age/
     & 1000,800, 1000,800, 1050,850, 1050,850, 1100,850,
     & 1100,900, 1150,900, 1150,950, 1200,950, 1250,1000,
     & 1250,1000, 1300,1050, 1350,1050, 1400,1100, 1400,1100,
     & 1450,1150, 1450,1150, 1500,1200, 1550,1200, 1550,1250,
     & 1550,1250, 1550,1250, 1600,1300, 1650,1300, 1650,1300,
     & 1700,1350, 1750,1400, 1850,1500, 1950,1550, 2000,1600/
      personal=exem(law)
      if(mst.eq.3.or.mst.eq.6) then
         idlimit=personal
         if(law.ge.2018) idlimit=5d0
      elseif(mst.eq.2.or.mst.eq.5) then
         idlimit=zbrack(2,law)+personal+age(2,law)*older
         if(mst.eq.2) idlimit=idlimit+personal
      else
         idlimit=zbrack(1,law)
         if(mst.eq.4.or.mst.eq.7) idlimit=zbrack(3,law)
         idlimit=idlimit+personal+age(1,law)*older
      endif
      end function idlimit
      end function idmustfile
