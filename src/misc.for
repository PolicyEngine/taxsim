
      subroutine crmarr124(d,c,taxinc,
     & fedtax,statax,crmar,law,stded)            
      implicit double precision (A-H,O-Z)                            
      common/oneage/lone
      parameter (last=2025,las=1)           
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      
      dimension crmax1(1999:last),eam(1999:last),ceil(1999:last)                
      dimension d(255),c(255)
      namelist/nml/exemp,earn,earnh,earns,xl10,xl11,xl15,fedtax,
     & x1,x2,eamb,cel1,statm,crmar,seficah,seficaw

c Schedule M1MA "computation of the marriage credit tax year"
c guessed at crmax1 eam ceil 2024
c  start of earn arrays                                                         
      data eam/14000.d0,  14250.d0,15000.d0,  16000.d0,3*17000.d0,              
     6 18000.d0,19000.d0,5*20000.d0,21000.d0,2*22000.d0,3*23000.d0,              
c M1MA line 6: 2024 $30,000, 2025 $31,000
     9 2*25000.d0,26000.d0,26000.d0,28000d0,30000,31000d0/                 
c  start of taxinc arrays  (M1MA Marriage Credit Table for Line 8)                                                    
      data ceil/ 25000.d0,  25680.d0,  26480.d0,2*28000.d0,29000.d0,            
     5  30000.d0,31000.d0,2*32000.d0,3*34000.d0,  35000.d0,36000.d0,            
c M1MA line 7: 2022 $42,000, 2023 $44,000, 2024 $47,000, 2025 $48,000
     4 3*37000.d0,2*38000.d0,39000.d0,2*40000.d0,42000d0,44000.d0,
     4 47000d0,48000d0/                                
c Maximum of marriage credit                                                    
      data crmax1/  261.d0,  268.d0,276.d0,285.d0,290.d0,296.d0,303.d0,         
     &313.d0,325.d0,332.d0,2*347.d0,352.d0,361.d0,1370.d0,1393.d0,              
     &1415.d0,1421.d0,1433.d0,1462.d0,1508.d0,1533.d0,1548.d0,1596.d0,
c M1MA line 19: 2023 $1,710, 2024 $1,801, 2025 $1,851
     3 1710d0,1801d0,1851d0/                  
      mst = int(d(2))
c 1999 - marriage credit - non refundable                                       
      crmar = 0.                                                                
c total earned income,taxable pensions,taxable SSB,self-employment inc          
c and farm income less the self-employment tax deduction                        
      earn = 0.
      if(mst.eq.2) then                                         
c 2000+ expansion to include taxable pension and SS income
c total earned income,taxable pensions,taxable SSB,self-employment inc
c and farm income less the self-employment tax deduction
c M1MA line 2: Schedule SE line 3 (profit or loss, no 92.35% factor)
c less the SE tax deduction, half of each spouse's SE tax (c(209),
c c(210); d(209) and d(210) are dependent counts)
        seih = d(211) + d(212) + d(17) - d(216) - .5d0*c(209)
        seis = d(214) + d(215) + d(216) - .5d0*c(210)
        share=.5d0*(d(20)+c(79))
        if(lone.gt.0) then
           share=c(79)/2
           if(lone.eq.1) seih=seih+d(20)+d(72)
           if(lone.eq.2) seis=seis+d(20)+d(72)
        endif
        earnh = d(85) + share + seih
        earns = d(86) + share + seis
        earn = min(earnh, earns)
      endif                                                                     
c for 1999+
      if(mst.eq.2) then                                         
c one personal exemption and 1/2 of the married-joint stded                     
          xl10 = stded/2                                                     
c computed taxable income of spouse B                                           
          xl11 = max(0.0d0,earn - xl10)                                         
c the tax for computed taxable income of Spouse B                               
c using the rate schedule for SINGLE                                            
          call mnrate24(1,xl11,fedtax,law,x1,rt,d)                             
c computed taxable income of spouse A                                           
          xl15 = max(0.0d0,taxinc - xl11)                                       
c the tax for computed taxable income of Spouse A                               
c using the rate schedule for SINGLE                                            
          call mnrate24(1,xl15,fedtax,law,x2,rt,d)                             
c Marriage credit
          eamb = eam(law)                                                       
          cel1 = ceil(law)                                                      
          statm = statax                                                        
          if(taxinc.lt.cel1.or.earn.lt.eamb) statm = 0.                         
          crmar = min(crmax1(law),max(0.0d0,statm-(x1+x2)))
      endif       
      return                                                                    
      end                                                                       

      subroutine oldnytax21(agi,y,mri,taxbc)
      implicit double precision(a-h,o-z)
      dimension tab(2,10,3),ws(9,3)
      logical rin,tireg
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/nywks/agi,y,mri,e3,e4,e5,excess,e7,e8,e9,e10,taxbc
      data tab/
     s      8500.d0, 4.0d0 ,  11700.d0, 4.5d0 ,  13900.d0, 5.25d0,
     2     21400.d0, 5.9d0 ,  80650.d0, 5.97d0, 215400.d0, 6.33d0,
     1   1077550.d0, 6.85d0,  5.e6,     9.65d0,     25.e6,10.3d0, 
     7         1d20,10.9d0,
     h    12800.0d0, 4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,
     &    32200.0d0, 5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,
     &  1616450.0d0, 6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     m     17150.d0, 4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,
     &     43000.d0, 5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,
     &   2155350.d0, 6.85d0, 5.e6,9.65d0, 25d6,10.3d0, 1d20,10.9d0/
      data ws/
     s 5*0d0,526d0,1646d0,3187d0,64317d0,
     h 5*0d0,742d0,2143d0,47403d0,79905d0,
     j 5*0d0,474d0,1056d0,2736d0,63086d0/
      tb=min(y,tab(1,1,mri))*tab(2,1,mri)/100.d0
      do i=2,9
         ii=i
         rate=tab(2,i,mri)/100.d0
         if(y.gt.tab(1,i,mri)) then 
            tb=tb+(tab(1,i,mri)-tab(1,i-1,mri))*rate
         else
            exit
         endif
      enddo
      if(tab(1,ii-1,mri).lt.300000) then 
         tilow=0
      else
         tilow=tab(1,ii-1,mri)
      endif
      tireg=rin(y,tilow,tab(1,ii,mri)) 
      bgpo=max(107650d0,tab(1,ii-1,mri))
      eopo=bgpo+50000

c Progressive Rate Structure (low income)
      if(y.le.tab(1,1,mri)) then 
         taxbc=y*tab(2,1,mri)/100
      elseif(agi.le.107560) then 
         taxbc=tb+(y-tab(1,ii-1,mri))*tab(2,ii,mri)/100
c Region not in phaseout (taxinc*rate, Line 3)
      elseif(agi.gt.eopo.or.agi.lt.bgpo) then
          taxbc=y*tab(2,ii,mri)/100
c In phaseout
      else
            topup=max(0d0,(y-tab(1,ii-1,mri))*tab(2,ii,mri)/100.d0)
            e3=y*tab(2,ii,mri)/100d0
            e4=tb+topup
            e5=e3-e4
            if(tilow.le.0) then
               excess=agi-107650
            else
               excess=agi-tab(1,ii,mri)
            endif
            frac=excess/50000
            e7=e5*frac-ws(ii-1,mri)
            e8=max(0d0,agi-tab(1,ii-1,mri))
            e9=min(1d0,max(0d0,e8)/50000d0)
            e10=e7*e9
            taxbc=e4+ws(ii-1,mri)+e10
         if(int(extnd(30)).eq.133) write(*,nywks)
      endif
      if(y.gt.tab(1,9,mri)) taxbc=y*tab(2,10,mri)/100
      return 
      end

      subroutine dummy
      dimension wfhdc24(4,26)
      data wfhdc24/
     A  2044, 8, 5, 5,  4088,18,15,15,  6132,28,25,25,
     D  8176,38,35,35, 10220,48,45,45, 12264,53,50,50,
     G 14308,58,55,55, 16352,63,60,60, 18396,68,65,65,
     J 22484,73,70,70, 24528,69,66,66, 26572,64,61,61,
     M 28616,59,56,56, 30660,53,50,50, 32704,48,45,45,
     P 40880,45,42,42, 42924,43,40,40, 44968,38,35,35,
     S 47012,33,30,30, 49056,28,25,25, 51100,18,15,15,
     V 53144, 8, 5, 5, 57232, 6, 4, 4, 61320, 4, 4, 4,
     X 61320, 0, 0, 0,  1d20, 0, 0, 0/
       return 
       end

      double precision function actca(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)

      dimension actcaa(2022:last)
      data actcaa/1500d0,1600d0,3*1700d0/

      if(law.le.last) then 
         actca=actcaa(law)
      else
         actca=actcaa(last)
      endif

      return
      end
      double precision function actclim(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)

      dimension actclima(2022:last)
      data actclima/4500d0,4800d0,3*5100d0/

      if(law.le.last) then 
         actclim=actclima(law)
      else
         actclim=actclima(last)
      endif

      return
      end
c Federal EITC parameters (IRC 32). For amaxa, crmaxa and ymaxa
c the year runs fastest: 40 years for each of 0,1,2,3+ children,
c first nonjoint, then joint. Repeat the top tier before 2009.
c 1987 PL 99-514 sec. 111. 1991-93 rates PL 101-508 sec. 11111.
c 1994-95 rates and 1994 amounts PL 103-66 sec. 13131.
c 1996 limits PL 104-193 sec. 909. 2021 PL 117-2 secs. 9621,9624.
c Inflation adjustments by tax year (IRS Rev. Proc.):
c 1988 Form 1040 instructions, 1989 88-56, 1990 90-7, 1991 90-64,
c 1992 91-65, 1993 92-102, 1995 94-72, 1996 95-53, 1997 96-59,
c 1998 97-57, 1999 98-61, 2000 99-42, 2001 2001-13, 2002 2001-59,
c 2003 2002-70, 2004 2003-85, 2005 2004-71, 2006 2005-70,
c 2007 2006-53, 2008 2007-66, 2009 2008-66 as revised by 2009-21,
c 2010 2009-50, 2011 2011-12, 2012 2011-52, 2013 2013-15,
c 2014 2013-35, 2015 2014-61, 2016 2015-53, 2017 2016-55,
c 2018 2018-18, 2019 2018-57, 2020 2019-44, 2021 2021-23,
c 2022 2021-45, 2023 2022-38, 2024 2023-34, 2025 2024-40,
c 2026 2025-32.
c Rev. Proc. 91-46 sec. 2 revised 90-64 sec. 5. The 1991
c tables phase out completely at $21,250. See doc/federal-eitc.md.
      double precision function amax(law,ndep,m)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension amaxa(1987:last,0:3,1:2)
      data amaxa/
     7     0.d0,    0.d0,    0.d0,    0.d0,     0.d0,    0.d0,    0.d0,
     4  9000.d0, 9230.d0, 9500.d0, 9770.d0, 10030.d0,10200.d0,10380.d0,
     1 10710.d0,11060.d0,11230.d0,11490.d0, 11750.d0,12120.d0,12590.d0,
     8 12880.d0,13440.d0,13460.d0,13660.d0, 13980.d0,14340.d0,14590.d0,
     5 14820.d0,14880.d0,15010.d0,15270.d0, 15570.d0,15820.d0,21430.d0,
     2 16480.d0, 17640d0,18591d0,19104d0,  19540d0,

     1 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     1 23755.d0,24396.d0,25078.d0,25760.d0,26473.d0,26928.d0,27413.d0,
     1 28281.d0,29201.d0,29666.d0,30338.d0,31030.d0,32001.d0,33241.d0,
     1 33995.d0,35463.d0,35535.d0,36052.d0,36920.d0,37870.d0,38511.d0,
     1 39131.d0,39296.d0,39617.d0,40320.d0,41094.d0,41756.d0,42158.d0,
     1 43492.d0,46560d0,49084d0,   50434d0,51593d0,                            

     2 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     2 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30580.d0,31152.d0,
     2 32121.d0,33178.d0,33692.d0,34458.d0,35263.d0,36348.d0,37783.d0,
     2 38646.d0,40295.d0,40363.d0,40964.d0,41952.d0,43038.d0,43756.d0,
     2 44454.d0,44648.d0,45007.d0,45802.d0,46703.d0,47440.d0,47915.d0,
     2 49399.d0,52918d0, 55768d0,57310d0,58629d0,                              

     3 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     3 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30580.d0,31152.d0,
     3 32121.d0,33178.d0,33692.d0,34458.d0,35263.d0,36348.d0,37783.d0,
     3 38646.d0,43279.d0,43352.d0,43998.d0,45060.d0,46227.d0,46997.d0,
     3 47747.d0,47955.d0,48340.d0,49194.d0,50162.d0,50954.d0,51464.d0,
     3 53057.d0,56838d0,59899d0,61555d0,62974d0,

     &     0.d0,    0.d0,      0.d0,    0.d0,    0.d0,    0.d0,    0.d0,
     &  9000.d0, 9230.d0,   9500.d0, 9770.d0,10030.d0,10200.d0,10380.d0,
     & 10710.d0,12060.d0,  12230.d0,12490.d0,13750.d0,14120.d0,14590.d0,
     & 15880.d0,18440.d0,18470.d0,18740.d0,19190.d0,19680.d0,20020.d0,
     & 20330.d0,20430.d0,20600.d0,20950.d0,21370.d0,21710.d0,27380.d0,
     & 22610.d0,24210d0,25511d0,26214d0,26820d0,                               

     1 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     1 23755.d0,24396.d0,25078.d0,25760.d0,26473.d0,26928.d0,27413.d0,
     1 28281.d0,30201.d0,30666.d0,31338.d0,33030.d0,34001.d0,35241.d0,
     1 36995.d0,40463.d0,40545.d0,41132.d0,42130.d0,43210.d0,43941.d0,
     1 44651.d0,44846.d0,45207.d0,46010.d0,46884.d0,47646.d0,48108.d0,
     1 49622.d0,53120d0,56004d0,57554d0,  58863d0,                             

     2 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     2 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30580.d0,31152.d0,
     2 32121.d0,34178.d0,34692.d0,35458.d0,37263.d0,38348.d0,39783.d0,
     2 41646.d0,45295.d0,45373.d0,46044.d0,47162.d0,48378.d0,49186.d0,
     2 49974.d0,50198.d0,50597.d0,51492.d0,52493.d0,53330.d0,53865.d0,
     2 55529.d0,59478d0,62688d0,64430d0,   65899d0,                            

     3 15432.d0,18576.d0,19340.d0,20264.d0,21250.d0,22370.d0,23050.d0,
     3 25296.d0,26673.d0,28495.d0,29290.d0,30095.d0,30580.d0,31152.d0,
     3 32121.d0,34178.d0,34692.d0,35458.d0,37263.d0,38348.d0,39783.d0,
     3 41646.d0,48279.d0,48362.d0,49078.d0,50270.d0,51567.d0,52427.d0,
     3 53267.d0,53505.d0,53930.d0,54884.d0,55952.d0,56844.d0,57414.d0,
     3 59187.d0,63398d0,66819d0,68675d0,70244d0/

      if(law.le.last) then 
         amax=amaxa(law,ndep,m)
      else
         amax=amaxa(law,ndep,m)*xndxa(law)/xndxa(last)
      endif

      return
      end
      block data blocexe
      implicit double precision(a-h,o-z) 
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      data agevars/.false./
      data depvars/.false./
      data ispuf/.false./
      data isexe/.true./
      end
      double precision function chmax(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension chmaxa(1998:last)

      
      data chmaxa /400.d0,2*500.d0,2*600.d0,15*1000.d0,7*2000.d0,
     5 2*2200.d0/
      if(law.le.last) then 
         chmax=chmaxa(law)
      else
         chmax=chmaxa(law)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function crmax(law,ndep,m)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension crmaxa(1987:last,0:3,2)
c Keep cents for 1987 (IRS Doc. 6209, code 292) and 1990
c (Rev. Proc. 90-7 sec. 6.02): 14% of $6,080 and $6,810.
      data crmaxa/
     &     0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0, 306.d0,
     &   314.d0, 323.d0, 332.d0, 341.d0, 347.d0, 353.d0, 364.d0, 376.d0,
     &   382.d0, 390.d0, 399.d0, 412.d0, 428.d0, 438.d0, 457.d0, 457.d0,
     &   464.d0, 475.d0, 487.d0, 496.d0, 503.d0, 506.d0, 510.d0, 519.d0,
     &   529.d0, 538.d0,1502.d0,560.d0,600.d0,632.d0,    649.d0, 664.d0,       

     1  851.2d0, 874.d0, 910.d0,953.4d0,1192.d0,1324.d0,1434.d0,2038.d0,
     1  2094.d0,2152.d0,2210.d0,2271.d0,2312.d0,2353.d0,2428.d0,2506.d0,
     1  2547.d0,2604.d0,2662.d0,2747.d0,2853.d0,2917.d0,3043.d0,3050.d0,
     1  3094.d0,3169.d0,3250.d0,3305.d0,3359.d0,3373.d0,3400.d0,3461.d0,
     1  3526.d0,3584.d0,3618.d0,3733.d0,3995.d0,4213.d0,4328.d0,4427.d0,       

     2  851.2d0, 874.d0, 910.d0,953.4d0,1235.d0,1384.d0,1511.d0,2528.d0,
     2  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,
     2  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5028.d0,5036.d0,
     2  5112.d0,5236.d0,5372.d0,5460.d0,5548.d0,5572.d0,5616.d0,5716.d0,
     2  5828.d0,5920.d0,5980.d0,6164.d0,6604.d0,6960.d0,7152.d0,7316.d0,       

     3  851.2d0, 874.d0, 910.d0,953.4d0,1235.d0,1384.d0,1511.d0,2528.d0,
     3  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,
     3  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5657.d0,5666.d0,
     3  5751.d0,5891.d0,6044.d0,6143.d0,6242.d0,6269.d0,6318.d0,6431.d0,
     3  6557.d0,6660.d0,6728.d0,6935.d0,7430.d0,7830.d0,8046.d0,8231.d0,       

     &     0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0,   0.d0, 306.d0,
     &   314.d0, 323.d0, 332.d0, 341.d0, 347.d0, 353.d0, 364.d0, 376.d0,
     &   382.d0, 390.d0, 399.d0, 412.d0, 428.d0, 438.d0, 457.d0, 457.d0,
     &   464.d0, 475.d0, 487.d0, 496.d0, 503.d0, 506.d0, 510.d0, 519.d0,
     &   529.d0, 538.d0,1502.d0,560.d0,  600.d0, 632.d0, 649.d0, 664.d0,       

     1  851.2d0, 874.d0, 910.d0,953.4d0,1192.d0,1324.d0,1434.d0,2038.d0,
     1  2094.d0,2152.d0,2210.d0,2271.d0,2312.d0,2353.d0,2428.d0,2506.d0,
     1  2547.d0,2604.d0,2662.d0,2747.d0,2853.d0,2917.d0,3043.d0,3050.d0,
     1  3094.d0,3169.d0,3250.d0,3305.d0,3359.d0,3373.d0,3400.d0,3461.d0,
     1  3526.d0,3584.d0,3618.d0,3733.d0,3995.d0,4213.d0,4328.d0,4427.d0,       

     2  851.2d0, 874.d0, 910.d0,953.4d0,1235.d0,1384.d0,1511.d0,2528.d0,
     2  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,
     2  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5028.d0,5036.d0,
     2  5112.d0,5236.d0,5372.d0,5460.d0,5548.d0,5572.d0,5616.d0,5716.d0,
     2  5828.d0,5920.d0,5980.d0,6164.d0,6604.d0,6960.d0,7152.d0,7316.d0,       

     3  851.2d0, 874.d0, 910.d0,953.4d0,1235.d0,1384.d0,1511.d0,2528.d0,
     3  3110.d0,3556.d0,3656.d0,3756.d0,3816.d0,3888.d0,4008.d0,4140.d0,
     3  4204.d0,4300.d0,4400.d0,4536.d0,4716.d0,4824.d0,5657.d0,5666.d0,
     3  5751.d0,5891.d0,6044.d0,6143.d0,6242.d0,6269.d0,6318.d0,6431.d0,
     3  6557.d0,6660.d0,6728.d0,6935.d0,7430.d0,7830.d0,8046.d0,8231.d0/

      if(law.le.last) then 
         crmax=crmaxa(law,ndep,m)
      else
         crmax=crmaxa(law,ndep,m)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function dy(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension dya(1996:last)     
       data dya/2200.d0,2250.d0,2300.d0,2350.d0,2400.d0,2450.d0,2550.d0,
     3  2600.d0,2650.d0,2700.d0,2800.d0,2900.d0,2950.d0,2*3100.d0,
     1  3150.d0,3200.d0,3300.d0,3350.d0,2*3400.d0,3450.d0,3500.d0,
     9  3600.d0,3650.d0,10000.d0,1*10300.d0,11000d0,11600d0,11950d0,
     6  12200d0/

      if(law.le.1995) then 
         dy=1d20
      elseif(law.le.last) then 
         dy=dya(law)
      else
         dy=dya(last)*xndxa(law)/xndxa(last)
      endif
      return
      end
      double precision function ealim(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension ealima(2001:last)

      data ealima/10000.d0,10350.d0,10500.d0,10750.d0,11000.d0,11300.d0,
     & 11750.d0,8500.d0,9*3000.d0,9*2500.d0/

      if(law.le.last) then 
         ealim=ealima(law)
      else
         ealim=ealima(law)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function eblf(lawyr,d)
c Form 461 line 15, expressed as the most negative allowed loss.
c Only a joint return doubles the amount, even when a dependent
c has no personal exemption. Option 79 shifts only the state year.
      implicit none
      integer lawyr
      double precision d(255),ebl(2021:2026)
      data ebl/262000,270000,289000,305000,313000,256000/
      eblf=-1d20
      if(lawyr.lt.2021.or.lawyr.gt.2026) return
      eblf=-ebl(lawyr)
      if(d(2).eq.2) eblf=2d0*eblf
      end

      double precision function old461(input,law,flate)
c Original Form 461, lines 1-16. State law dollars throughout.
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision input(255),d(255),early(2018:2020)
      data early/250000,255000,259000/
c Only Georgia passes undeflated business income.
      d=input
      d(211:215)=d(211:215)/flate
c Lines 2, 5 and 6. Exclude nonbusiness items and rental losses
c subject to the separate passive loss rules.
      schedc=d(17)+d(211)+d(214)+d(212)+d(215)
      schede=sum(d(74:79))+d(213)+max(0d0,d(73))
c Option 86 replaces Schedule E from federal tax year 1987.
c Option 79 shifts only the state year used for the threshold.
      if(input(101).ge.1987.and.extnd(86).gt.0d0) schede=d(142)
c Lines 1 and 7 include employee pay and unemployment benefits.
      total461=schedc+schede+d(11)+d(82)
c Only married filing jointly doubles the indexed threshold.
      if(law.lt.2021) then
         threshold=early(law)
c Kentucky 2020 Form 461-K line 15 retains the 2019 amount.
         if(law.eq.2020.and.abs(d(6)).eq.18) threshold=255000d0
         if(d(2).eq.2) threshold=2d0*threshold
      else
         threshold=-eblf(law,d)
      endif
      old461=max(0d0,-threshold-total461)
      end

      subroutine form461(d,lawyr,schede,etotal,d17,busdis,
     &                   eblnii,ptbus,ptsst,share)
      implicit none
      integer lawyr
      logical etotal
      double precision d(255),schede,d17,busdis,eblnii,ptbus,ptsst
      double precision eblf,eloss,sloss,closs,sstloss,share,scorp
c Lines 2, 5 and 6. Self-employment includes farm income. Schedule
c E already includes S corporations. Exclude wages, nonprop and
c portfolio gains and losses (lines 1 and 10-13).
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
c Form 8995-A includes only S corporation items used in taxable
c income. Option 86 supplies a total with no separate S corporation.
      scorp=0d0
      if(.not.etotal) scorp=d(213)
      ptbus=d(211)+d(214)+scorp+d(17)
      ptsst=d(212)+d(215)
      busdis=0d0
      share=0d0
      eblnii=0d0
      if(lawyr.lt.2021) return
c Line 16 goes on Schedule 1 as a positive adjustment.
      busdis=max(0d0,eblf(lawyr,d)-(d17+schede))
      if(busdis.eq.0d0) return

c Prorate the disallowed loss over the reported loss activities.
      sloss=max(0d0,-scorp)
      if(etotal) then
         eloss=max(0d0,-schede)
      else
         eloss=sum(max(0d0,-d(74:79)))+sloss
      endif
      sstloss=max(0d0,-d(212))+max(0d0,-d(215))
c Reg. 1.199A-3(b)(1)(iv)(B). Only allowed losses enter QBI,
c before the section 199A(d)(3) percentage applies to SSTBs.
      closs=max(0d0,-(d(17)-d(216)))+max(0d0,-d(216))
     &     +max(0d0,-d(211))+max(0d0,-d(214))
      share=busdis/(sstloss+closs+eloss)
      ptsst=ptsst+share*sstloss
      ptbus=ptbus+share*(closs+sloss)

c Section 1411(c)(1)(B) permits only allowed deductions. Allocate
c the Schedule E share for Form 8960 under Reg. 1.1411-4(g)(1),
c combining each filer's non-SSTB self-employment income.
      closs=max(0d0,-(d(17)-d(216)+d(211)))
     &     +max(0d0,-(d(216)+d(214)))
      eblnii=busdis*eloss/(eloss+closs+sstloss)
      end

      subroutine testeic
      implicit double precision(a-h,o-z)
      dimension c(255),d(255)
      data c/255*0/,d/255*0/
      d(2)=1
      d(7)=d(2)
      law=2025
      do i=1,70
         d(11)=i*1000
         d(8)=0
         call eiccr(d,law,d(11),d(11),eic0,rtbs)
         d(8)=1
         call eiccr(d,law,d(11),d(11),eic1,rtbs)
         write(*,*) int(d(11)),int(eic0),int(eic1)
      enddo
      stop
      end
      logical function eicunder25(d,minage)
c State EIC exceptions for younger filers without qualifying children.
c Either spouse can qualify. Age zero means no age was supplied.
      implicit double precision (a-h,o-z)
      dimension d(255)
      logical in
      eicunder25=d(225).eq.0d0.and.
     &    (in(int(d(205)),minage,24).or.in(int(d(206)),minage,24))
      return
      end

      subroutine eiccr(d,law,agi,earny,earncr,rtbs)                        
      implicit double precision (a-h,o-z)
      dimension d(255)
      common /newshr/ c(255)
      call eicwork(d,c,law,earny,earncr,rtbs,int(d(225)),
     &   int(d(225)),.false.,.true.,1d0,.true.,.true.)
      end

      double precision function childtol(d,c,law,invest,extra)
c Gross dollars entering the earlier EIC investment test, or AGI
c for the state care bands. Extra holds net passive income for
c the investment test or computed state amounts for care.
      implicit double precision (a-h,o-z)
      dimension d(255),c(255),a(255)
      double precision eblf
      logical invest,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      iyear=int(d(101))
      flate=1d0
      if(.not.invest) then
         lawst=iyear+int(extnd(79))
         if(lawst.gt.2025) then
            lawf=lawst
            if(int(extnd(21)).gt.1) lawf=int(extnd(21))
            flate=xndxa(lawf)/xndxa(2025)
         endif
      endif
c Recover the trial increment separately from each original input.
c Slots with no CSV amount (e.g. 18, 73:78) hold just the step.
      a=abs(d)
      if(.not.ispuf) then
         a(12)=abs(x(13))/flate+abs(d(12)-(x(13)+.001d0)/flate)
         a(14)=abs(x(14))/flate+abs(d(14)-x(14)/flate)
         a(68)=abs(x(15))/flate+abs(d(68)-x(15)/flate)
         a(70)=abs(x(16))/flate+abs(d(70)-x(16)/flate)
         prop=x(17)
         a(79)=abs(prop)/flate
         if(extnd(89).gt.0d0) then
c Option 89 copies state and rent into 211 and 212 as well.
c Count both once.
            prop=prop+x(3)+x(23)
            a(79)=a(79)+(abs(x(3))+abs(x(23)))/flate
         endif
         a(79)=a(79)+abs(d(79)-prop/flate)
         if(.not.invest) then
c Joint mtr 11 splits the step before recomputing combined wages.
            a(11)=(abs(x(11))+abs(x(12)))/flate
     &           +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
            a(17)=(abs(x(53))+abs(x(54)))/flate
     &           +abs(d(17)-(x(53)+x(54))/flate)
            a(20)=abs(x(19))/flate+abs(d(20)-x(19)/flate)
            a(21)=abs(x(18))/flate+abs(d(21)-x(18)/flate)
            ui=max(x(21),x(35)+x(36))
            a(82)=abs(ui)/flate+abs(d(82)-ui/flate)
            a(91)=abs(x(20))/flate+abs(d(91)-x(20)/flate)
         endif
      endif

c Keep offsetting inputs when the net survives. A binding cap
c replaces full gains c(5) with the allowed amount c(6).
      gains=a(68)+a(70)+a(18)
      if(c(5).lt.c(6)) gains=abs(c(6))
      if(invest.and.c(6).lt.0d0) gains=0d0
      scale=a(12)+a(14)+gains
c c(151) is the rent left after the passive loss limitation.
      if(extnd(86).gt.0d0) then
         sched=a(142)
      else
         sched=abs(c(151))+sum(a(74:79))
         if(.not.invest) sched=sched+a(213)
         if(extnd(89).gt.0d0) then
            a(211)=0d0
            a(212)=0d0
         endif
      endif
      if(invest) then
c A net passive loss is floored away before the comparison.
         if(extra.ge.0d0) scale=scale+sched
      else
c law87 adds only busallow, then any allowed rental loss. law24
c sums gross terms with the add-back. Option 79 shifts state law
c only, so select the federal calculation by the original year.
         business=a(17)+(a(211)+a(212)+a(214)+a(215))+sched
         if(iyear.ge.2021.and.c(226).gt.0d0) then
            allowed=eblf(iyear,d)/flate
            business=abs(allowed)+abs(min(0d0,c(151)))
         endif
c law87 and law24 total income, then actual federal adjustments.
         scale=scale+a(11)+business
     &        +a(19)+a(20)+a(21)+a(23)+a(24)+a(72)+a(224)
     &        +abs(c(17))+extra
         select case(int(abs(d(6))))
         case(5)
            scale=scale+a(22)+a(82)+a(91)
         case(16)
            scale=scale+abs(d(22))+abs(d(91))+a(82)
         case(9)
c DC subtracts the taxable amounts included in federal AGI.
c Their cancellation still loses precision at the ELC limit.
            scale=scale+abs(d(22))+abs(c(79))
            if(law.ge.2021) then
               scale=scale+abs(c(78))
            else
               scale=scale+a(82)
            endif
            if(iyear.eq.2020.and.c(235).gt.0d0)
     &         scale=scale+abs(c(235))
         case default
            scale=scale+a(22)+a(82)+max(a(91),abs(c(79)))
            if(iyear.eq.2020.and.c(235).gt.0d0)
     &         scale=scale+abs(c(235))
         end select
      endif
      childtol=64d0*epsilon(1d0)*scale
      end

c Federal AGI c(2) in state-year dollars with TAXSIM's synthetic
c $.001 dividend marker (and any resulting SS phase-in shift)
c removed.
      double precision function cleanfagi(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      cleanfagi=fagibase(d,c,stflate(d))
      end

c Whole cents of a tax as the report prints it. The runtime rounds
c the exact binary amount, so an exact half cent can go either way.
c out.for rounds it up beside the credit for the elderly.
      double precision function centshown(x,elderly)
      implicit none
      double precision x,elderly,y,rndup
      character(len=24) text
      y=x
      if(elderly.gt.0d0) y=sign(rndup(abs(x)),x)
      write(text,'(f24.2)') y
      read(text,'(f24.2)') y
      centshown=anint(100d0*y)
      end

c Income in the return's own whole cents, for a test against a limit.
c d and the limits are in the last law year's dollars, so a projected
c year is put back first. The caller leaves out TAXSIM's $.001
c dividend.
      double precision function wcent(x,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      flate=stflate(d)
      wcent=anint(100d0*rndup(x*flate))/100d0/flate
      end

c The same for a form in whole dollars. Round once, straight from the
c unrounded income. Half a dollar rounds away from zero.
      double precision function wdollar(x,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      flate=stflate(d)
      wdollar=anint(rndup(x*flate))/flate
      end

c Restore cents lost in a projected year's division before using
c the same Schedule C profits on Schedule SE and income lines.
      subroutine cprofits(d,w)
      implicit double precision(a-h,o-z)
      dimension d(255),w(6)
      w=stflate(d)*[d(17)-d(216),d(211:212),d(216),d(214:215)]
      where(abs(w-anint(100d0*w)/100d0).lt.1d-8)
     &   w=anint(100d0*w)/100d0
      end

c Net gain or deductible loss of Schedule D, short-term and
c long-term each in whole dollars. Before 1987, or if c(6) isn't
c their sum within the loss limit, round c(6). f turns d and c into
c the dollars of the form: stflate(d) beside a projected state year.
      double precision function wgains(d,c,f)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      whole(x)=anint(rndup(x*f))/f
      wgains=whole(c(6))
      if(int(d(101)).lt.1987) return
      cap=filing(int(d(2)),3000.,3000.,3000.,1500.)/f
      if(abs(max(-cap,d(68)+d(70)+d(18))-c(6)).gt..005d0) return
      wgains=max(-cap,whole(d(68))+whole(d(70)+d(18)))
      end

c Federal AGI from whole-dollar lines. Keep wages, each business and
c Schedule E separate, and round each spouse's Schedule SE as its
c lines do. The balance holds the rest.
c The caller supplies AGI and taxable benefits without the mill.
      double precision function fedlines(d,c,fagi,ss,divoff)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      call formlines(d,c,fagi,ss,divoff,stflate(d),fedlines,
     &               unused,.false.,.false.)
      end

c Federal worksheets use nominal dollars even with a projected
c state. The EIC worksheets add losses back in eiclosses.
      subroutine formlines(d,c,fagi,ss,divoff,f,total,ein,fed,eic)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255),v(255)
      double precision lines(23),seline,w(6)
      common/himaxc/himax(1960:2026)
      logical fed,eic,in
      whole(x)=anint(rndup(x*f))/f
      v=d
      lines=[v(11),v(12)-divoff,v(14),v(19:24),c(6),ss,c(78),
     &   v(17)-v(216),v(211:212),v(216),v(214:215),
     &   merge(v(142),sum(v(73:79))+v(213),extnd(86).gt.0d0),
     &   c(226),-c(14),-v(62),-v(124)]
      balance=fagi-sum(lines)
      lines(10)=wgains(d,c,f)
c Form 461 takes its amounts from the whole-dollar lines, so what it
c adds back comes from them too. The limit is in the federal year's
c dollars, d in those of the last law year.
      iyr=int(d(101))
      w=lines(13:18)
      if(.not.fed) call cprofits(d,w)
      lines(13:18)=w/f
      if(iyr.ge.2021) lines(20)=max(0d0,eblf(iyr,d)/f
     &   -sum([(whole(lines(k)),k=13,19)]))
c The balance has half of each spouse's tax. seline is what the whole
c dollars of Schedule SE add to it. 2011 and 2012 had other halves.
c Option 87 replaces the tax through 2023; law24 deducts its own.
      firstse=0d0
      secondse=0d0
      if(iyr.ge.2013.and.(iyr.ge.2024.or.extnd(87).le.0d0)) then
         firstse=seline(iyr,f*c(209),f*v(85),w(1),w(2),w(3))/f
         secondse=seline(iyr,f*c(210),f*v(86),w(4),w(5),w(6))/f
      endif
      if(eic.or.(fed.and.iyr.ge.1990)) then
c Worksheet B uses the same profits and deduction as Form 1040.
         profits=sum([(whole(w(k)),k=1,6)])
         raw=.5d0*c(175)
         if(iyr.eq.2011.or.iyr.eq.2012) raw=c(214)
c There was no such deduction before 1990.
         if(iyr.lt.1990) raw=0d0
         ded=whole(raw+firstse+secondse)
         if(in(iyr,1990,2012).and.
     &      (iyr.ge.2011.or.extnd(87).le.0d0)) then
c Short Schedule SE for earnings below the wage base.
            ded=0d0
            do k=1,6,3
               base=whole(.9235d0*sum([(whole(w(j)),j=k,k+2)]))
               if(base.lt.400d0) cycle
               wage=max(0d0,whole(v(85+(k-1)/3)))
               if(base+wage.gt.ssmax(iyr)) then
c Long Schedule SE when wages and profits reach the cap.
                  room=max(0d0,ssmax(iyr)-wage)
                  if(iyr.le.1993)
     &               base=min(base,max(0d0,himax(iyr)-wage))
                  hi=whole(.029d0*base)
                  if(iyr.ge.2011) then
                     ded=ded+whole(.596d0*whole(.104d0*room)
     &                   +.5d0*hi)
                  else
                     ded=ded+whole(.5d0*(whole(.124d0*room)+hi))
                  endif
                  cycle
               endif
               if(iyr.ge.2011) then
                  ded=ded+whole(.5751d0*whole(.133d0*base))
               else
                  ded=ded+whole(.5d0*whole(.153d0*base))
               endif
            enddo
         endif
         balance=balance-(ded-raw)
         ein=whole(v(11))+profits-ded
      else
         balance=balance-firstse-secondse
      endif
      total=whole(balance)
     &   +sum([(whole(lines(k)),k=1,size(lines))])
c Form 1040 Social Security Benefits Worksheet. Replace the federal
c amount only here. MO and DC subtract the same line we add.
c Keep supplied separate-return benefits under option 86.
      if(int(extnd(88)).ne.1.or.iyr.lt.1984.or.c(84).le.0d0
     &   .or.c(227).ne.0d0) go to 10
      total=total-whole(ss)
      gross=anint(rndup(f*c(84)))
      half=anint(.5d0*gross)
      other=anint(f*total)
c Add back the two-earner deduction through 1986. In 2020 count
c unemployment before the exclusion.
      if(iyr.le.1986) other=other+anint(rndup(f*c(32)))
      if(iyr.eq.2020) other=other+anint(rndup(f*d(82)))
     &   -anint(rndup(f*c(78)))
      mst=jstat(int(d(2)))
      base=filing(mst,25000.,32000.,25000.,0.)
      if(iyr.le.2023.and.extnd(17).ne.0d0)
     &   base=anint(base*xndxa(iyr)/xndxa(1984))
      over=max(0d0,other+half-base)
      if(iyr.lt.1994) then
         ss=min(half,anint(.5d0*over))
      else
         span=filing(mst,9000.,12000.,9000.,0.)
         first=min(half,anint(.5d0*min(over,span)))
         ss=min(anint(.85d0*gross),
     &      first+anint(.85d0*max(0d0,over-span)))
      endif
      ss=ss/f
      total=total+ss
   10 return
      end

c Federal modified AGI of 1996-2001 in whole dollars. Section 32(c)(5)
c restores capital losses and part of business losses after the
c Social Security worksheet. New York 2020-2021 has no such rule.
      subroutine eiclosses(d,c,total)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),w(6)
      whole(x)=anint(rndup(x))
      iyr=int(d(101))
      if(iyr.lt.1996.or.iyr.gt.2001) return
      w=[d(17)-d(216),d(211:212),d(216),d(214:215)]
      profits=sum([(whole(w(k)),k=1,6)])
      pct=merge(.5d0,.75d0,iyr.le.1997)
      total=total-min(0d0,wgains(d,c,1d0))
     &   +whole(pct*(max(0d0,-profits)+max(0d0,-whole(c(8)))))
      end

c Restore a half cent or dollar on the magnitude before ANINT.
      double precision function rndup(y)
      implicit double precision(a-h,o-z)
      if(y.lt.0d0) then
         rndup=-rndhi(-y)
      else
         rndup=rndhi(y)
      endif
      end

c Always add the allowance for display and upper bounds.
c Half of self-employment tax can end a real
c income within 25d-10 dollars of a half cent (2d-11 in 2011 and
c 2012), and with taxable Social Security within 125d-12. So allow no more than 4 epsilons of the
c inputs, or of y if that is more, and never over a ten-thousandth of
c a cent. Federal AGI can lose 3.4 epsilons. Rent isn't income, and
c transfers count only through y.
      double precision function rndhi(y)
      implicit double precision(a-h,o-z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      scale=abs(y)
      if(.not.ispuf) scale=max(scale,sum(abs(x(11:21)))+
     &   sum(abs(x(28:32)))+abs(x(35))+abs(x(36))+abs(x(53))+abs(x(54)))
      rndhi=y+min(1d-6,4d0*epsilon(1d0)*scale)
      end

c Income to look up in a tablki table whose bands include their tops.
c x is the income tablki would smooth, and clean leaves out TAXSIM's
c $.001 dividend. With option 88 the form's rounding decides: unit is
c .01 for cents and 1 for the nearest dollar. unit 0 is for a law that
c starts each band at the next whole dollar: by default cents don't
c count, and with option 88 the form rounds to the nearest dollar.
c By default only the top of the last band, where the benefit ends,
c is exact. A projected limit rounds to the same unit as the income.
      double precision function bandtop(x,clean,top,unit,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      flate=stflate(d)
      step=.01d0
      if(int(extnd(88)).gt.0) step=unit
      if(unit.eq.0d0) step=1d0
      if(unit.eq.0d0.and.int(extnd(88)).le.0) then
         y=aint(rndhi(clean*flate))
      else
         y=anint(rndup(clean*flate)/step)
      endif
      edge=(y-.5001d0)*step/flate
      bandtop=x
      if(int(extnd(88)).gt.0) then
         bandtop=edge
      elseif(x.ge.top.and.edge.lt.top) then
         bandtop=top-1d-6
      endif
      end

c The factor statax divides dollars by in a projected state year.
      double precision function stflate(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      lawst=int(d(101))+int(extnd(79))
      stflate=1d0
      if(lawst.gt.2025) then
         lawf=lawst
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         stflate=xndxa(lawf)/xndxa(2025)
      endif
      end

c The federal pass always uses nominal dollars, even if option
c 79 requests a projected state return.
      double precision function fagibase(d,c,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      fagibase=fagiless(d,c,flate,agimill(int(d(101)))/flate)
      end

c Federal AGI after taking off dollars of ordinary income, with the
c change that makes in taxable Social Security.
      double precision function fagiless(d,c,flate,off)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      iyear=int(d(101))
      fagiless=c(2)-off
      if(off.eq.0d0) return
c tax01 overwrites c(152), so use law87's saved xlin9 in c(218)
c for 1994-2023 and recover provisional income from c(2) in
c <=1993 and 2024+. c(84) holds ssa; c(227) flags
c option 86 supplied MFS benefits.
      if(c(79).gt.0d0.and.c(227).eq.0d0) then
         ssa=c(84)
         if(iyear.le.1993) then
            prov=max(0d0,fagiless-c(79)+.5d0*ssa-c(203))
            ss=.5d0*min(ssa,prov)
         else
            if(iyear.le.2023) then
               prov=max(0d0,c(218)-off)
            else
               prov=max(0d0,fagiless-c(79)+.5d0*ssa-c(203))
            endif
            mstat=int(d(2))
            span=filing(jstat(mstat),9000.,12000.,9000.,0.)/flate
            ss=min(.85d0*ssa,.5d0*min(prov,span,ssa)
     &         +.85d0*max(0d0,prov-span))
         endif
         fagiless=fagiless+(ss-c(79))
      endif
      end

c What to add to d(68)+d(70) to get the net gain in exact cents. A
c gain of $1,200,000,000.12 less a loss of $1,200,000,000 computes to
c $.1199998856. A net that isn't in whole cents stays as it is.
      double precision function gainfix(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      gain=d(68)+d(70)
      gainfix=anint(100d0*gain)/100d0-gain
      if(abs(gainfix).gt.4d0*epsilon(1d0)*(abs(d(68))+abs(d(70))))
     &   gainfix=0d0
      end

c After gainfix, only the other amounts need an allowance.
c Go straight to the form unit, even just below a half dollar.
      double precision function gainround(y,d)
      implicit double precision(a-h,o-z)
      logical isexe,agevars,depvars,ispuf
      dimension d(255)
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common /psubr/ dummy(13),extnd(0:100)
      scale=100d0
      if(int(extnd(88)).gt.0) scale=1d0
      upper=rndhi(abs(y))
      size=abs(d(68))+abs(d(70))
      gain=d(68)+d(70)
      if(.not.ispuf.and.abs(anint(100d0*gain)/100d0-gain)
     &   .le.4d0*epsilon(1d0)*size) then
         other=sum(abs(x(11:14)))+sum(abs(x(17:21)))
     &      +sum(abs(x(28:32)))+abs(x(35))+abs(x(36))
     &      +abs(x(53))+abs(x(54))
         upper=min(upper,abs(y)+4d0*epsilon(1d0)*max(abs(y),other))
      endif
      if(y.lt.0d0) upper=-upper
      gainround=anint(scale*upper)/scale
      end

c Before 1987 only part of a gain is in federal AGI.
      double precision function fagiround(d,c,clean,benefit)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      iyear=int(d(101))
      if(iyear.lt.1987) then
         clean=cleanfagi(d,c)
         benefit=c(79)
         if(int(extnd(88)).gt.0) then
            fagiround=wdollar(clean,d)
         else
            fagiround=wcent(clean,d)
         endif
         return
      endif
c A net loss over the limit isn't in AGI.
      fix=0d0
      if(d(68)+d(70).gt.-filing(int(d(2)),3000.,3000.,3000.,1500.))
     &   fix=gainfix(d)
      off=agimill(iyear)-fix
      clean=fagiless(d,c,1d0,off)
      benefit=c(79)+(clean-(c(2)-off))
      fagiround=gainround(clean,d)
      end

c IRC 32(a). Earnings set the rising limit. Only the declining
c limit can depend on the change in AGI (including taxable SS).
      subroutine eiclimits(earny,modagi,dagidw,ym,crm,rtbs,rtlw,
     &                     am,cutagi,eicpo,earncr,peic,reic)
      implicit none
      double precision earny,modagi,dagidw,ym,crm,rtbs,rtlw
      double precision eicpo,earncr,peic,reic,eiccap,am
      double precision phaseagi,slope,residue,cutagi,tail,tailcap
      phaseagi=modagi
      slope=rtlw
      eicpo=rtlw*max(0d0,max(modagi,earny)-ym)
      eiccap=max(0d0,crm-eicpo)
c Rounding the published maximum can leave a positive balance
c at the completed phase-out. Taper just that excess over the
c final $50 (one table interval) to avoid a jump at the limit.
      residue=crm-rtlw*(am-ym)
      tail=rtlw+max(0d0,residue)/50d0
      tailcap=tail*max(0d0,am-max(earny,cutagi))
      if(tailcap.le.eiccap) then
         slope=tail
         eiccap=tailcap
         eicpo=crm-eiccap
         phaseagi=cutagi
      endif
      earncr=min(rtbs*earny,eiccap)
c At a positive tie the next dollar follows the declining cap.
c Allow for roundoff in the rate comparison only. At zero wages
c the phase-in still applies unless the cap is exhausted.
      peic=0d0
      reic=0d0
      if(eicpo.gt.0d0.and.earncr.gt.0d0.and.
     &   eiccap-earncr.le.8d0*epsilon(crm)*crm) then
         peic=1d0
         reic=slope*merge(dagidw,1d0,phaseagi.ge.earny)
      else if(earncr.lt.eiccap) then
         peic=1d0
         reic=-rtbs
      endif
      reic=reic*100d0
      end

c Form 1040 and Pub. 596. See doc/federal-eitc.md for the
c earned income amounts and the annual printed table checks.
      subroutine eictable(iy,n,m,earn,agi,credit,eicpo)
      implicit double precision(a-h,o-z)
      integer caps(0:2,1991:2025)
      data caps/
     &    0, 7140, 7140,    0, 7520, 7520,    0, 7750, 7750,
     & 4000, 7750, 8425, 4100, 6160, 8640, 4220, 6330, 8890,
     & 4340, 6500, 9140, 4460, 6680, 9390, 4530, 6800, 9540,
     & 4610, 6920, 9720, 4760, 7140,10020, 4910, 7370,10350,
     & 4990, 7490,10510, 5100, 7660,10750, 5220, 7830,11000,
     & 5380, 8080,11340, 5590, 8390,11790, 5720, 8580,12060,
     & 5970, 8950,12570, 5980, 8970,12590, 6070, 9100,12780,
     & 6210, 9320,13090, 6370, 9560,13430, 6480, 9720,13650,
     & 6580, 9880,13870, 6610, 9920,13930, 6670,10000,14040,
     & 6780,10180,14290, 6920,10370,14570, 7030,10540,14800,
     & 9820,10640,14950, 7320,10980,15410, 7840,11750,16510,
     & 8260,12390,17400, 8490,12730,17880/

      credit=0d0
      eicpo=0d0
      high=max(earn,agi)
      if(iy.le.1986) then
c "Over ... but not over" through 1986. Compare cents.
         if(anint(100d0*earn).le.0d0) return
         rise=50d0*ceil(anint(earn*100d0)/5000d0)-50d0
         fall=50d0*ceil(anint(high*100d0)/5000d0)-50d0
         cap=5000d0
         rate=merge(.11d0,.10d0,iy.ge.1985)
         start=merge(6500d0,6000d0,iy.ge.1985)
         slope=merge(11d0/90d0,.125d0,iy.ge.1985)
         cutoff=merge(11000d0,10000d0,iy.ge.1985)
      else
c From 1991 "at least ... but less than", starting at $1.
         cutoff=amax(iy,n,m)
         if(high.ge.cutoff) eicpo=crmax(iy,n,m)
         if(earn.lt.1d0.or.high.ge.cutoff) return
         rise=50d0*aint(earn/50d0)
         fall=50d0*aint(high/50d0)
         cap=caps(min(n,2),iy)
         rate=rtbase(iy,n)
         start=ymaxf(iy,n,m)
         slope=rtless(iy,n)
c Pub. 596 (2018), dagger on the joint row at exactly $24,350.
         if(iy.eq.2018.and.m.eq.2.and.n.gt.0.and.
     &      anint(100d0*high).eq.2435000d0) fall=fall-50d0
      endif
c Bands crossing either end of the plateau pay the peak.
c From 2024 phase out the rounded maximum. Only AGI in the
c declining bands can lower the earnings lookup.
      peak=rate*cap
      if(iy.ge.2024) peak=crmax(iy,n,m)
      base=peak
      if(fall.ge.start) then
         center=(fall+min(fall+50d0,cutoff))/2d0
         base=peak-slope*(center-start)
      endif
c Short final bands paid at least one dollar through 2002.
      if(iy.ge.1991.and.iy.le.2002) base=max(1d0,base)
      eicpo=dnint(peak)-dnint(base)
      if(rise+50d0.le.cap) base=min(base,rate*(rise+25d0))
      credit=dnint(max(0d0,base))
      end

      subroutine eiccount(d,law,earny,earncr,rtbs,nkids,nrate,old,
     &                    checkinv,federal)
      implicit double precision (a-h,o-z)
      dimension d(255)
      logical old,checkinv,federal
      common /newshr/ c(255)
      call eiccalc(d,c,law,earny,earncr,rtbs,nkids,nrate,old,
     &             checkinv,1d0,federal)
      end

c Use the same year's dollars for earnings, AGI and investment
c income when a state reruns the federal calculation.
      subroutine eiccalc(d,c,law,earny,earncr,rtbs,nkids,nrate,old,
     &                   checkinv,flate,federal)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical old,checkinv,federal
      call eicwork(d,c,law,earny,earncr,rtbs,nkids,nrate,old,
     &             checkinv,flate,federal,.false.)
      end

c Investment income for the limit on the EIC, from the whole-dollar
c lines of Form 1040. Schedule D has short and long-term gains on
c separate lines. Losses don't reduce the other income.
      double precision function eiclimit(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      passive=c(8)
      if(extnd(86).le.0d0) passive=c(151)+sum(d(74:79))
      eiclimit=anint(rndup(d(12)-eicdiv()))+anint(rndup(d(14)))
     &   +max(0d0,wgains(d,c,1d0))+anint(rndup(max(0d0,passive)))
      end

c A state can request a federal table for its own income lines.
c Only the original federal return uses the Form 1040 lines here.
      subroutine eicwork(d,c,law,earny,earncr,rtbs,nkids,nrate,old,
     &                   checkinv,flate,federal,original)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026,las=1)
      logical in,old,overlim,checkinv,table,federal,original
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension d(255)                                         
      
      logical claimedqc
      double precision modagi
      namelist/eiccrnml/m,rtbs,rtlw,ym,crm,am,eicpo,
     &  disqy,modagi,earny,peic,reic,earncr
c IRC 32 rates and indexed amounts are sourced above amax.
c The continuous calculation uses the published maximum.
c No separate earned income amount: the plateau starts when the
c phase-in reaches crmax. Both modes end by amax.
      disqy=0d0

c  Marital status and sepret                                                    
      mstat = int(d(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      
      dylim = dy(law)

      ieic=nkids
      if(law.le.1990) then 
         ieic=min(ieic,1)
      elseif(law.le.2008) then 
         ieic=min(ieic,2)
      else
         ieic=min(ieic,3)
      endif

c Modified AGI for the phase-out (32(c)(5)); Minnesota's working
c family credit uses the same measure for 1998-2001.
      modagi=c(2)
      if(in(law,1996,2001)) modagi=eicmagi(d,law)
c EITC parameters     
c A dependent has d(7)=0 but uses the single-filer column.
      m=max(1,int(d(7)))
c For count inputs use the same estimate for rates and limits.
c With individual ages keep the EIC age test in taxsim.for.
      nelig=min(3,nrate)
      if(depvars) nelig=ieic
      rtbs = rtbase(law,nelig)
      rtlw = rtless(law,nelig)
      ym = ymaxf(law,ieic,m)                                                 
      crm = crmax(law,ieic,m)                                               
      am = amax(law,ieic,m)                                                 
c Keep the continuous phase-out base. Remove the marker and
c its effect on benefits for the cutoff and table comparisons.
c Iowa's 2009 alternative credit keeps the formula.
      table=federal.and.int(extnd(88)).eq.1.and.in(law,1991,2025)
     &      .and.(law.ge.1994.or.ieic.gt.0)
      cutagi=modagi+(fagibase(d,c,flate)-c(2))
c At a tie, even a floating-point residual can trigger a state
c credit. Check for cancellation within the last half cent.
      gap=am-max(earny,cutagi)
      if(gap.gt.0d0.and.gap.lt..005d0) then
         call dolsum(d,c,law,etol,atol)
         if(am-earny.le.etol.or.am-cutagi.le.atol) cutagi=am
      endif
      if(old.or.table) modagi=cutagi
      if(table) then
         if(original) then
c Worksheets A and B use these lines for both limits and bands.
            off=agimill(law)
            fagi=fagibase(d,c,flate)
            ss=c(79)+(fagi-(c(2)-off))
            call formlines(d,c,fagi,ss,off,1d0,adj,ein,.true.,.true.)
            call eiclosses(d,c,adj)
         else
            call dolsum(d,c,law,etol,atol)
            ein=earny+etol
            adj=modagi+atol
            if(in(law,1998,2000).and.ieic.eq.2) then
               ein=anint(100d0*earny)/100d0
               adj=anint(100d0*modagi)/100d0
            endif
         endif
         call eictable(law,ieic,m,ein,adj,earncr,eicpo)
         if(in(law,1998,2000).and.ieic.eq.2)
     &      earncr=max(0d0,earncr-c(70))
         peic=0d0
         reic=0d0
      else
         call eiclimits(earny,modagi,c(91),ym,crm,rtbs,rtlw,
     &                  am,cutagi,eicpo,earncr,peic,reic)
      endif
      if(earncr.lt.0) stop 144                          
c An ineligible filer gets no credit and so no phase-in or phase-out
c rate (peic, reic feed the marginal rates and some states' credits).
      inelig=0
c Through 1990 only joint, surviving spouse and head of
c household returns qualified. Dependent returns remain single.
      if(law.le.1990.and.mstat.ne.2.and.mstat.ne.5.and.
     &   mstat.ne.4.and.mstat.ne.7) inelig=1
      if(law.le.1993.and.ieic.eq.0) inelig=1
      if(d(202).lt.0.or.d(197).lt.0.) inelig=1
      if(d(105).gt.0.and.law.ge.1991) then
         if(ieic.eq.0.or.claimedqc(d,c,flate,int(d(101)))) inelig=1
      endif
c The 32(d)(2) exception requires a qualifying child and proof
c of separation, which TAXSIM cannot establish.
      if(sepret.eq.2) inelig=1
c IRC 32(i)(2). Neither gains nor losses from active S
c corporations enter the passive total. Sum the passive inputs
c directly to avoid cancellation against d(213). Option 86
c supplies an undivided Schedule E total. NY 2021 tests its own.
      overlim=.false.
      if(checkinv) then
         passive=0d0
         if(law.ge.1996) then
            passive=c(8)
            if(extnd(86).le.0d0) then
               passive=c(151)
               do i=74,79
                  passive=passive+d(i)
               enddo
            endif
            disqy=max(0d0,c(6))+max(0d0,passive)
            disqy=disqy+d(12)
            disqy=disqy+d(14)
         endif
c State worksheets expect the raw dividend in c(179). Remove
c its marker only for the inclusive federal limit comparison.
         c(179)=disqy
         if(law.ge.1996) disqy=disqy-eicdiv()/flate
         if(original.and.table.and.law.ge.1996) then
c Investment Income Worksheet adds the separate return lines.
            disqy=eiclimit(d,c)
            overlim=disqy.gt.dylim
         else if(old) then
            overlim=disqy.gt.dylim+childtol(d,c,law,.true.,passive)
         else
            overlim=anint(disqy*100d0).gt.dylim*100d0
         endif
      endif
      if(overlim) then
          inelig=1
          dyeic=1
      else
          dyeic=0
      endif
      if(inelig.eq.1) then
         earncr=0d0
         peic=0d0
         reic=0d0
      endif
c 2020 Maine eic eligibility includes childless people 18-24 y.o.               
c NJ needs eic before age cutoffs
c age eligibility
      c(117) = peic                                                     
      c(118) = reic
      if(int(extnd(30)).eq.160) write(*,eiccrnml)
      return                                                                    
      end                                                                       
      logical function claimedqc(d,c,flate,iyr)
c Can this claimed filer only be the qualifying child of someone
c else? IRC 32(c)(1)(B) then denies the EIC. Yes under age 19.
c Yes too at the gross income limit for a qualifying relative
c (152(d)). Before 2005 parents could claim a student under 24 at
c any income, also one with a home of his own, who can get the EIC
c (32(c)(3)(A)(ii)). We can't see student status or the home, so
c ages 19-23 pass then. Below the limit we lack student and
c disability information. State routines share this test. Flate
c turns their projected dollars into those of the return.
c Two rare cases are missed: a claim that a divorced parent released
c (152(e)) for a filer who lives with neither parent, and wages from
c a sheltered workshop (152(d)(4)) of nobody's qualifying child.
      implicit double precision (A-H,O-Z)
      logical in
      dimension d(255),c(255),v(255),qrtest(2018:2025)
      double precision income
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data qrtest/4150,4200,4300,4300,4400,4700,5050,5200/
      common/mtrstep/fdiff,mtr
      logical qcbase,qcstate,qcheld,qcans
      common/qcbasec/qcbase,qcstate
      common/qcheldc/qcheld,qcans
      claimedqc=.false.
      if(d(105).le.0d0) return
c The bracket rates of some states ask at wages a cent apart.
      if(qcheld) then
         claimedqc=qcans
         return
      endif
c A marginal step keeps the answer of the return itself: a student
c who is a parent's qualifying child is one on both sides of the
c limit, and the input doesn't show who is.
      if(fdiff.ne.0d0) then
         claimedqc=qcbase
         if(iyr.ne.int(d(101))) claimedqc=qcstate
         return
      endif
      claimedqc=d(205).lt.19d0
      if(claimedqc.or..not.in(iyr,1991,2025)) return
      if(iyr.lt.2005.and.d(205).lt.24d0) return
      limit=exem(iyr)
      if(iyr.ge.2018) limit=qrtest(iyr)
      v=d
      v(12)=v(12)-eicdiv()/flate
c Take the CSV reader's dividend marker out of taxable benefits.
      off=agimill(int(d(101)))/flate
      benefit=c(79)+(fagiless(d,c,flate,off)-(c(2)-off))
c A state year of its own (option 79) counts the unemployment pay
c that year taxed: IRC 85(c) left out $2,400 in 2009 and, below
c $150,000 of other income, $10,200 in 2020.
      ui=c(78)
      if(iyr.ne.int(d(101))) then
         ui=max(0d0,d(82))
         uiall=ui
         if(iyr.eq.2009) ui=max(0d0,ui-2400d0/flate)
         if(iyr.eq.2020.and.(c(2)-off-c(78))*flate.lt.150000d0)
     &      ui=max(0d0,ui-10200d0/flate)
c Taxable benefits by that year's rule, too: IRC 86 since 1994. The
c worksheet of 2020 takes the unemployment pay before it leaves
c the $10,200 out.
         if(iyr.ge.1994) then
            income=c(2)-off-benefit-c(78)+ui
            if(iyr.eq.2020) income=income-ui+uiall
c Federal law before 1987 left out some dividends (in 1981 and
c interest, too) and part of a long-term gain, and had other limits
c for losses. Half of the self-employment tax comes off since 1990.
            if(d(101).lt.1987d0) then
               paid=max(0d0,v(12))
               if(d(101).eq.1981d0) paid=paid+max(0d0,d(14))
               divexc=100d0
               if(d(101).lt.1964d0) divexc=50d0
               if(d(101).eq.1981d0) divexc=200d0
               income=income+min(paid,divexc)
     &               +max(c(5),-3000d0/flate)-c(6)
            endif
            if(d(101).lt.1990d0) then
               semp=.9235d0*(d(17)+d(211)+d(212)+d(214)+d(215))
               if(semp*flate.ge.400d0) income=income-.0765d0*semp
            endif
            over=max(0d0,income+.5d0*d(91)-25000d0/flate)
            band=9000d0/flate
            benefit=min(.85d0*d(91),.5d0*min(over,band,d(91))
     &                  +.85d0*max(0d0,over-band))
         endif
      endif
c Add taxable unemployment and benefits before adjustments.
c Count positive gains and profits separately. TAXSIM lacks
c gross receipts. Option 86 gives only a Schedule E total.
      gross=max(0d0,v(11))+max(0d0,v(12))+max(0d0,v(14))
     &     +sum(max(0d0,v(18:24)))+max(0d0,ui)+max(0d0,benefit)
     &     +max(0d0,v(68))+max(0d0,v(70))+max(0d0,v(72))
     &     +max(0d0,v(224))+max(0d0,v(17)-v(216))
     &     +max(0d0,v(216))+sum(max(0d0,v(211:212)))
     &     +sum(max(0d0,v(214:215)))
      if(extnd(86).gt.0d0) then
         gross=gross+max(0d0,c(8))
      else
         gross=gross+sum(max(0d0,v(73:79)))+max(0d0,v(213))
      endif
c Not rounded to cents: taxable benefits can end in parts of one.
c Allow only for the roundoff of the sum.
      claimedqc=gross*flate+1d-9.ge.limit
      end

      double precision function eicdiv()
c taxsim.for adds a mill to d(12) unless PUF.
      implicit double precision (A-H,O-Z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      eicdiv=.001d0
      if(ispuf) eicdiv=0d0
      end

      double precision function agimill(iyr)
c Federal income totals already omit the marker in these years.
c Use the federal year even when option 79 shifts state law.
      implicit none
      integer iyr
      double precision eicdiv
      agimill=0d0
      if(iyr.ge.1987.and.iyr.ne.2001.and.iyr.ne.2002)
     &   agimill=eicdiv()
      end

      double precision function eicprop(v)
c Magnitudes before option 89 combined otherprop with two
c business inputs. Preserve a marginal increment on item 79.
      implicit double precision (A-H,O-Z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common /xcom/ xa(55)
      dimension v(255)
      eicprop=abs(v(79))
      if(extnd(89).gt.0d0)
     &   eicprop=abs(xa(3))+abs(xa(23))+abs(v(79)-xa(3)-xa(23))
      end

      subroutine eicinvest(d,c,disqy,tol)
c Investment ceilings for DC and for IN and WI in 2021-22.
      implicit double precision (A-H,O-Z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      id=int(abs(d(6)))
      iyr=int(d(101))
      fdiv=agimill(iyr)
      disqy=c(179)-eicdiv()
c Count gross inputs only for positive terms in eiccr.
      gross=abs(c(4)-fdiv)+abs(d(14))
      if(c(6).gt.0d0) gross=gross+abs(d(68))+abs(d(70))
     &                           +abs(d(18))
      if(id.eq.50) then
c Wisconsin keeps its separate floors on the property items.
         prop=sum(max(0d0,d(73:79)))+max(0d0,d(19))
         disqy=c(4)-fdiv+d(14)+max(0d0,c(6))+prop
         gross=gross+prop
         if(d(79).gt.0d0) gross=gross-d(79)+eicprop(d)
      elseif(extnd(86).gt.0d0) then
c Option 86 supplies the whole Schedule E amount.
         gross=gross+max(0d0,c(8))
      else
c The federal total already excludes active S corporations.
         passive=sum(d(74:79))+c(151)
         if(passive.gt.0d0) then
            gross=gross+sum(abs(d(74:78)))+eicprop(d)+abs(c(151))
         endif
      endif
      tol=64d0*epsilon(1d0)*gross
      end

      subroutine dolsum(d,c,law,etol,atol)
c Gross dollar scales for the separate earnings and AGI limits
c in WI and IN. Use the amounts that reach law87.
      implicit double precision (A-H,O-Z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      wages=abs(d(85))+abs(d(86))
      schc=abs(d(211))+abs(d(212))+abs(d(214))+abs(d(215))
      schc=schc+abs(d(17)-d(216))+abs(d(216))
      both=wages+abs(d(21))+.5d0*abs(c(175))
      etol=64d0*epsilon(1d0)*(both+schc)
c Count the allowed rent, taxable benefits and deductions once.
      sche=abs(c(151))+sum(abs(d(74:78)))+eicprop(d)+abs(d(213))
      if(extnd(86).gt.0d0) sche=abs(c(8))
      business=schc+sche
      if(law.ge.2021.and.c(226).gt.0d0) then
c Form 461 caps the combined loss in AGI, but Indiana Worksheet 3
c adds back 75% of uncapped negative Schedule C and E totals.
         semp=d(17)+d(211)+d(214)+d(212)+d(215)
         business=abs(semp+c(8)+c(226))
         if(semp.lt.0d0) business=business+.75d0*schc
         if(c(8).lt.0d0) business=business+.75d0*sche
      endif
      gains=abs(d(68))+abs(d(70))
      if(law.ge.2021) gains=gains+abs(d(18))
      if(c(6).gt.c(5)) gains=abs(c(6))
      iyr=int(d(101))
      fdiv=agimill(iyr)
      gross=both+business+gains+abs(c(4)-fdiv)+abs(d(14))
     &     +abs(d(19))+abs(d(20))+sum(abs(d(22:24)))+abs(d(72))
     &     +abs(d(224))+abs(c(78))+abs(c(79))+abs(c(12))
     &     +abs(c(14))+abs(c(32))+abs(c(82))+abs(d(26))
     &     +abs(d(27))+abs(d(30))+abs(d(62))+abs(d(124))
      atol=64d0*epsilon(1d0)*gross
      end

      double precision function exem(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension exema(1987:last)
      data exema /
     & 1900.d0,1950.d0,2000.d0,2050.d0,2150.d0,2300.d0,2350.d0,2450.d0,
     & 2500.d0,2550.d0,2650.d0,2700.d0,2750.d0,2800.d0,2900.d0,3000.d0,
     & 3050.d0,3100.d0,3200.d0,3300.d0,3400.d0,3500.d0,2*3650.d0,
     & 3700.d0,3800.d0,3900.d0,3950.d0,4000.d0,2*4050.d0,9*0.d0/

      if(law.le.last) then 
         exem=exema(law)
      else
         exem=exema(last)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function eicmagi(d,law)
c AGI modified for losses, as section 32(c)(5) defines it for the EITC
c phase-out. Plain AGI outside 1996-2001.
      implicit double precision (A-H,O-Z)
      logical in
      common /newshr/ c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255)
c Modified AGI (32(c)(5)) runs 1996-2001: PRWORA (P.L. 104-193) sec.
c 910(c) from 1996; EGTRRA sec. 303(d), 303(i) use AGI from 2002.
      eicmagi = c(2)
      if(in(law,1996,2001)) then
         if(c(6).lt.0.) then
            eicmagi = eicmagi - c(6)
         endif
c Pub. 596 (1998), p. 10. Net Schedule E lines 26, 31 and 39
c before testing for a loss. c(8) combines otherprop and scorp
c after option 86. There is no separate trust loss input.
c 50% (PRWORA sec. 910(b)) to 1997, 75% from 1998 (TRA97 sec. 1085(b)),
c computed separately for sole proprietorships (signed SE income, as
c in law87; sstax drops losses from c(219) and c(220)) and for other
c businesses (32(c)(5)(B)(iv)).
         blpct = .75d0
         if(law.le.1997) blpct = .5d0
         semp = d(17)+d(211)+d(214)+d(212)+d(215)
         if(semp.lt.0) eicmagi = eicmagi - blpct*semp
         if(c(8).lt.0) eicmagi = eicmagi - blpct*c(8)
      endif
      return
      end
      subroutine test
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/newshr/c

      write(*,*)'begin'
      c=0d0
      d=0d0
1     continue
      read(*,*,end=99) d(1:254)
      do law=2025,2026
        call law87(d,law)
      write(*,*)'c1',law,int(c(1)),int(c(2))
      enddo
      goto 1
99    continue
      stop
      end

      subroutine logline(line)
      character(len=1024) line
      logical isexist
      inquire(exist=isexist,file="/tmp/.taxsim.log")
      if(isexist) then 
         write(93,*)line
         open(93,file="/tmp/.taxsim.log",position="append")
      endif
      return
      end
      integer function m123(d)
      double precision d(255)
      integer msta(8)
      data msta/1,2,1,3,1,1,1,1/
      m123=msta(int(d(2)))
      return
      end
      subroutine optalloc(x,yh,ys,xh,xs)
c     allocate x between xh and xs so as to reduce the larger of yh and ys
c     taken from mrh_taxsimA.f
      implicit double precision (A-H,O-Z)
      xh = 0.d0
      xs = 0.d0
      if(x.le.0.d0) return
      ydiff = abs(yh-ys)
      if(ydiff.le.0.d0) then
         xh = 0.5d0*x
         xs = 0.5d0*x
         return
      endif
      if(ydiff.ge.x) then
         if(yh.gt.ys) then
            xh = x
         else
            xs = x
         endif
      else
c        ydiff < x
         if(yh.gt.ys) then
            xh = ydiff
         else
            xs = ydiff
         endif
         xx = x - ydiff
         xh = xh+0.5d0*xx
         xs = xs+0.5d0*xx
      endif
      return
      end
      subroutine penalloc(d,y,iage,pent,pens)
      implicit double precision(a-h,o-z)
      common/oneage/lone
      dimension d(255)
c The supplied age identifies the recipient even below iage.
      if(lone.eq.1) then
         pent=y
         pens=0d0
      elseif(lone.eq.2) then
         pent=0d0
         pens=y
      else
         call benalloc(d,y,iage,pent,pens)
      endif
      end

      subroutine benalloc(d,y,iage,pent,pens)
c Split benefits or an unassigned pension equally unless only
c one spouse has reached iage. Then that spouse gets it all.
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      dimension d(255)
      namelist/penallocnml/y,iage,pent,pens
      mstat=d(2)
c Social Security uses both ages, including the imputed one.
      aget=d(205)
      ages=d(206)
      if(mstat.eq.2) then
            if(aget.ge.iage.and.ages.lt.iage) then 
               pent=y
               pens=0
            elseif(aget.lt.iage.and.ages.ge.iage) then
               pens=y
               pent=0
            elseif(aget.ge.iage.and.ages.ge.iage) then
               pens=y/2
               pent=pens
            else
               pens=y/2
               pent=y/2
            endif
      else
         pent=y
         pens=0
      endif
c      write(*,penallocnml)
      return
      end       
c Form 8962. TAXSIM has one annual premium and no advance payments.
      subroutine ptcredit(d,law,sepret,agi,ssagi,hagi,ptcr,pptcr,
     &                    rptcr)
      implicit none
      integer law,sepret,extra,i
      double precision d(255),agi,ssagi,hagi,ptcr,pptcr,rptcr
      double precision povertf,fpl,perc,figure,slope
      double precision alaska(2,2014:2026),hawaii(2,2014:2026)
      double precision cutoff(6),pct(0:6),regular(0:6,2014:2026)
c Form 8962 tables 1-2 and 1-3, indexed by coverage year.
      data alaska/
     & 14350,5030, 14580,5080, 14720,5200, 14840,5200,
     & 15060,5230, 15180,5400, 15600,5530, 15950,5600,
     & 16090,5680, 16990,5900, 18210,6430, 18810,6730, 19550,6880/
      data hawaii/
     & 13230,4620, 13420,4670, 13550,4780, 13670,4780,
     & 13860,4810, 13960,4970, 14380,5080, 14680,5150,
     & 14820,5220, 15630,5430, 16770,5910, 17310,6190, 17990,6330/
c IRC 36B(b)(3)(A). Flat below 133% of FPL, then interpolate
c between the listed percentages. Rev. Procs. 2014-37, 2014-62,
c 2016-24, 2017-36, 2018-34, 2019-29 and 2025-25.
      data cutoff/133,150,200,250,300,400/
      data regular(:,2014:2020)/
     & 2.00,3.00,4.00,6.30,8.05,9.50,9.50,
     & 2.01,3.02,4.02,6.34,8.10,9.56,9.56,
     & 2.03,3.05,4.07,6.41,8.18,9.66,9.66,
     & 2.04,3.06,4.08,6.43,8.21,9.69,9.69,
     & 2.01,3.02,4.03,6.34,8.10,9.56,9.56,
     & 2.08,3.11,4.15,6.54,8.36,9.86,9.86,
     & 2.06,3.09,4.12,6.49,8.29,9.78,9.78/
      data regular(:,2026)/2.10,3.14,4.19,6.60,8.44,9.96,9.96/

      ptcr=0d0
      pptcr=0d0
      rptcr=0d0
      hagi=0d0
      if(law.lt.2014.or.d(105).ge.1d0) return
c IRC 36B(d)(2)(B) includes untaxed Social Security, not transfers.
      hagi=agi+d(91)-ssagi+d(221)
c No input for the exception to the joint filing requirement.
      if(d(222).le.0d0.or.sepret.eq.2) return
      extra=max(0,int(d(7)+d(8))-1)
      fpl=povertf(law-1,extra)
      if(d(6).eq.2) fpl=alaska(1,law)+extra*alaska(2,law)
      if(d(6).eq.12) fpl=hawaii(1,law)+extra*hawaii(2,law)
c In 2017 both tables use a smaller increment through person 7.
      if(law.eq.2017.and.(d(6).eq.2.or.d(6).eq.12))
     &   fpl=fpl-20d0*min(extra,6)
      perc=100d0*hagi/fpl
c 2021 Form 8962 line 5 for unemployment compensation recipients.
      if(law.eq.2021.and.d(82).gt.0d0) perc=133d0
      if(perc.lt.100d0) return
      if(law.ge.2021.and.law.le.2025) then
c ARPA and IRA remove the cliff. Rev. Procs. 2023-29 and 2024-35.
         pct=(/0d0,0d0,0d0,2d0,4d0,6d0,8.5d0/)
      else
         if(perc.gt.400d0) return
         pct=regular(:,law)
      endif
      slope=0d0
      figure=pct(0)
      if(perc.ge.400d0) then
         figure=pct(6)
      else if(perc.ge.133d0) then
         do i=1,5
            if(perc.lt.cutoff(i+1)) then
               slope=(pct(i+1)-pct(i))/(cutoff(i+1)-cutoff(i))
               figure=pct(i)+slope*(perc-cutoff(i))
               exit
            endif
         enddo
      endif
      ptcr=max(0d0,d(222)-hagi*figure/100d0)
      if(ptcr.gt.0d0) then
         pptcr=1d0
c The contribution changes with both income and its percentage.
         rptcr=figure+perc*slope
      endif
      end

      double precision function refcha(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension refchaa(2001:last)
  
      data refchaa/21*1400d0,1500d0,1600d0,3*1700d0/
      if(law.le.last) then 
         refcha=refchaa(law)
      else
         refcha=refchaa(law)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function refchm(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension refchma(2001:last)
      data refchma/21*4200d0,4500d0,4800d0,3*5100d0/

      if(law.le.last) then 
         refchm=refchma(law)
      else
         refchm=refchma(law)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function rtbase(law,ndep)
      implicit double precision(a-h,o-z)
      parameter(last=2026,las=1)
      dimension rtbasea(1987:last,0:3)

      data rtbasea/
c          1     2     3     4     5     6     7     8     9    10
c 0 dependents
     & .0d0,.00d0,.00d0,.00d0,.00d0,.00d0,.00d0,.0765d0,.0765d0,.0765d0,
     7 .0765d0,.0765d0,.0765d0,.0765d0,20*.0765d0,.153d0,4*.0765d0,
     4 las*.0765d0,
c 1 dependent
     1 .14d0,.14d0,.14d0,.14d0,.167d0,.176d0,.185d0,.263d0,.34d0,.34d0,

     1 .34d0,.34d0,.34d0,.34d0,25*.34d0,las*.34d0,                             

c 2 dependents
     2 .14d0,.14d0,.14d0,.14d0,.173d0,.184d0,.195d0,.3d0,.36d0,.4d0,

     2 .4d0,.4d0,.4d0,.4d0,25*.4d0,las*.4d0,                                   

c 3+ dependents
     3 .14d0,.14d0,.14d0,.14d0,.173d0,.184d0,.195d0,.3d0,.36d0,.4d0,

     3 .4d0,.4d0,.4d0,.4d0,8*.4d0,17*.45d0,las*.45d0 /

      rtbase=rtbasea(min(last,law),ndep)

      return
      end
      double precision function rtless(law,ndep)
      implicit double precision(a-h,o-z)
      parameter(last=2026,las=1)
      dimension rtlessa(1987:last,0:3)

      data rtlessa/        
c 0 dependents
     & .0d0,.0d0,.0d0,.0d0,.0d0,.0d0,.0d0,.0765d0,.0765d0,.0765d0,
     & .0765d0,.0765d0,.0765d0,.0765d0,20*.0765d0,.153d0,4*.0765d0,
     4 .0765d0,
     1 .1d0,.1d0,.1d0,.1d0,.1193d0,.1257d0,.1321d0,.1598d0,.1598d0,
     1 30*.1598d0,las*.1598d0,
     2 .1d0,.1d0,.1d0,.1d0,.1236d0,.1314d0,.1393d0,.1768d0,.2022d0,
     2 .2106d0,.2106d0,.2106d0,.2106d0,.2106d0,25*.2106d0,las*.2106d0,         
     3 .1d0,.1d0,.1d0,.1d0,.1236d0,.1314d0,.1393d0,.1768d0,.2022d0,
     3 .2106d0,.2106d0,.2106d0,.2106d0,.2106d0,25*.2106d0,.2106d0/

      rtless=rtlessa(min(law,last),ndep)

      return
      end
      double precision function saltlimf(law)
      parameter(last=2026)
      dimension saltlim(2018:last)
      data saltlim/7*10000d0,2*40000d0/
      logical in
      if(in(law,2018,last)) then
        saltlimf=saltlim(law)
      else
        saltlimf=saltlim(last)
      endif
      return
      end
      subroutine testfullret
      double precision ssfra,age
      age=65
      law=2025
      retage=ssfra(age,law)
      write(*,*)'x',law,age,retage
      age=66
      retage=ssfra(age,law)
      write(*,*)'x',law,age,retage
      stop
      end

      double precision function ssfra(age,law)
c return social security full retirement age based on
c birthyear (if age is known) or guess 65 otherwise.
      implicit double precision(a-h,o-z)
      dimension fullretage(1955:1959)
c      55      56      57   58      59    
      data fullretage/
     5 66.1666,66.3333,66.5,66.6666,66.8333/
      if(age.gt.0) then 
         ibirth=law-int(age)
         if(ibirth.le.1954) then 
            ssfra=65
         elseif(ibirth.le.1959) then 
            ssfra=fullretage(ibirth)
         else
            ssfra=67
         endif
      else
         ssfra=65
      endif
      return
      end
      double precision function ssmax(law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension ssmaxa(1960:last)     
c https://www.ssa.gov/oact/cola/cbb.html
      data ssmaxa/
     6   4800.d0,   4800.d0,   4800.d0,   4800.d0,   4800.d0,
     6   4800.d0,   6600.d0,   6600.d0,   7800.d0,   7800.d0,
     7   7800.d0,   7800.d0,   9000.d0,  10800.d0,  13200.d0,
     7  14100.d0,  15300.d0,  16500.d0,  17700.d0,  22900.d0,
     8  25900.d0,  29700.d0,  32400.d0,  35700.d0,  37800.d0,
     8  39600.d0,  42000.d0,  43800.d0,  45000.d0,  48000.d0,
     9  51300.d0,  53400.d0,  55500.d0,  57600.d0,  60600.d0,
     9  61200.d0,  62700.d0,  65400.d0,  68400.d0,  72600.d0,
     &  76200.d0,  80400.d0,  84900.d0,  87000.d0,  87900.d0,
     &  90000.d0,  94200.d0,  97500.d0, 102000.d0, 106800.d0,
     & 106800.d0, 106800.d0, 110100.d0, 113700.d0, 117000.d0,
     & 118500.d0, 118500.d0, 127200.d0, 128400.d0, 132900.d0,
     & 137700.d0, 142800.d0, 147000.d0, 160200.d0, 168600.d0,
     5 176100.d0,  184500d0/


      if(law.le.last) then 
         ssmax=ssmaxa(law)
      else
         ssmax=ssmaxa(law)*xndxa(law)/xndxa(last)
      endif

      return
      end
      subroutine testtminus
      implicit double precision(a-h,o-z)
      dimension tab(3,7)
      data tab/
     &  2000d0,   0d0,   0.0d0,    5000d0, 2.20d0,   44d0,
     & 10000d0, 3.9d0, 129.0d0,   20000d0, 4.80d0,  219d0,
     & 25000d0, 5.2d0, 299.0d0,   60000d0, 5.55d0,  386d0,
     &    1d20, 6.6d0,1016.5d0/

1     continue
        read(*,*,end=99,err=1)y
        call tminus(tab,7,y,statax,rt)
        write(*,'(f10.2)') sngl(statax),sngl(rt*y-statax)
        goto 1
99    continue
      stop 
      end
      subroutine xmpalloc(xmpd,ndep,staxt,staxs,dcred)
c allocate exemption credit optimally to separate/combined taxpayers 
c input staxt,staxs - tax liability of taxpayer and spouse
c output dcred - sum of allowable dcreds,  
c input xmpd,ndep - credit per dep and # of deps
c staxt,staxs - tax before credits

      implicit double precision(a-h,o-z)

      if(staxt.lt.0) write(*,*)'TAXSIM: error staxt in xmpalloc'
      if(staxs.lt.0) write(*,*)'TAXSIM: error staxs in xmpalloc'
      if(ndep.gt.15) write(*,*)'TAXSIM: error ndep in xmpalloc'
      if(xmpd.lt.0) write(*,*)'TAXSIM: error xmpd in xmpalloc'
      if(ndep.gt.0) then
         taxt=staxt
         taxs=staxs
         dcredt=0
         dcreds=0
         do i=1,ndep
            if(taxt.ge.taxs) then
               dcredt=dcredt+xmpd
               taxt=taxt-xmpd
            else
               dcreds=dcreds+xmpd
               taxs=taxs-xmpd
            endif
         enddo
         dcredt=min(dcredt,staxt)
         dcreds=min(dcreds,staxs)
         dcred=dcredt+dcreds
      elseif(ndep.eq.0) then 
         dcred=0
      else
         write(*,*)'TAXSIM: Error ndep in xmpalloc'
      endif
      return
      end   
      double precision function xndxa(law)                                                           
      implicit double precision (A-H,O-Z)
      parameter(last=2026)                                       
c                                                                               
c 12.03.2018 2018+ inflation rate 2.5% 
c 10.24.2022 the inflation rate for 2022 and 2023 to 2.59048d0,2.77388d0
c inflation rate to 2025,2026 =1.03/year
        dimension xndxaa(1981:last)
        data xndxaa/    .768d0, .815d0, .842d0, .879d0, .910d0, .927d0,           
     &        2*1.d0,1.041d0,1.091d0,1.144d0,1.204d0,1.241d0,1.279d0,           
     &       1.312d0,1.347d0,1.360d0,1.397d0,1.420d0,1.446d0,1.504d0,           
     &       1.554d0,1.579d0,1.620d0,1.660d0,1.702d0,1.744d0,1.788d0,           
     &       1.832d0,1.878d0,1.925d0,1.954d0,1.979d0,2.046d0,2.120d0,           
     &       2.196d0,2.276d0,2.3329d0,2.3912225d0,2.451003d0,2.512278d0,        
     &       2.59048d0,2.77388d0,2.92366952d0,3.01137,3.10173/        
      if(law.le.last) then 
         xndxa=xndxaa(law)
      else
         xndxa=xndxaa(last)*1.03d0**(law-last)
      endif
      end                                                                       
      double precision function ymaxf(law,ndep,m)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension ymaxa(1987:last,0:3,1:2)
c     Phaseout begins (year,#children)

      data ymaxa/ 7*0.d0, 5000.d0, 5130.d0, 5280.d0, 5430.d0, 5570.d0,
     &  5670.d0, 5770.d0, 5950.d0, 6150.d0, 6240.d0, 6390.d0, 6530.d0,
     &  6740.d0, 7000.d0, 7160.d0, 7470.d0, 7480.d0, 7590.d0, 7770.d0,
     &  7970.d0,  8110.d0, 8240.d0,8270.d0,8340.d0,8490.d0,8650.d0,
     &  8790.d0,11610.d0,9160.d0,9800.d0,10330d0,10620.d0,10860.d0,            

     1   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     1  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     1  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,
     1  15740.d0,16420.d0,16450.d0,16690.d0,17090.d0,
     1  17530.d0,17830.d0,18110.d0,18190.d0,18340.d0,18660.d0,19030.d0,
     1  19330.d0,19520.d0,20130.d0,21560.d0,22720d0,23350.d0,23890.d0,         

     2   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     2  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     2  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,
     2  15740.d0,16420.d0,16450.d0,16690.d0,17090.d0,
     2  17530.d0,17830.d0,18110.d0,18190.d0,18340.d0,18660.d0,19030.d0,
     2  19330.d0,19520.d0,20130.d0,21560.d0,22720d0,23350.d0,23890.d0,         

     3   6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     3  11000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     3  13090.d0,13520.d0,13730.d0,14040.d0,14370.d0,14810.d0,15390.d0,
     3  15740.d0,16420.d0,16450.d0,16690.d0,17090.d0,
     3  17530.d0,17830.d0,18110.d0,18190.d0,18340.d0,18660.d0,19030.d0,
     3  19330.d0,19520.d0,20130.d0,21560.d0,22720d0,23350.d0,23890.d0,         

     &  7*0.d0, 5000.d0, 5130.d0, 5280.d0, 5430.d0, 5570.d0, 5670.d0,
     & 5770.d0, 5950.d0, 7150.d0, 7240.d0, 7390.d0, 8530.d0, 8740.d0,
     & 9000.d0,10160.d0,12470.d0,12490.d0,12670.d0,12980.d0,13310.d0,
     &13540.d0,13750.d0,13820.d0,13930.d0,14170.d0,14450.d0,14680.d0,
     &17560.d0,15290.d0,16370.d0,17250d0,17730.d0,18140.d0,

     1 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     111000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     113090.d0,14520.d0,14730.d0,15040.d0,16370.d0,16810.d0,17390.d0,
     118740.d0,21420.d0,21460.d0,21770.d0,22300.d0,22870.d0,23260.d0,
     123630.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,
     126260.d0,28120.d0,29640d0,30470.d0,31160.d0,                             

     2 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     211000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     213090.d0,14520.d0,14730.d0,15040.d0,16370.d0,16810.d0,17390.d0,
     218740.d0,21420.d0,21460.d0,21770.d0,22300.d0,22870.d0,23260.d0,
     223630.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,
     226260.d0,28120.d0,29640d0,30470.d0,31160.d0,                             

     3 6920.d0, 9840.d0,10240.d0,10730.d0,11250.d0,11840.d0,12200.d0,
     311000.d0,11290.d0,11610.d0,11930.d0,12260.d0,12460.d0,12690.d0,
     313090.d0,14520.d0,14730.d0,15040.d0,16370.d0,16810.d0,17390.d0,
     318740.d0,21420.d0,21460.d0,21770.d0,22300.d0,22870.d0,23260.d0,
     323630.d0,23740.d0,23930.d0,24350.d0,24820.d0,25220.d0,25470.d0,
     326260.d0,28120.d0,29640d0,30470.d0,31160.d0/

      if(ndep.gt.3) then 
          write(*,*)'TAXSIM: ndep.gt.3',ndep
          call backtrace
          stop 144
      endif
      if(m.gt.2) then 
          write(*,*)'TAXSIM: m.gt.2',m
          call backtrace
          stop 144
      endif
      if(law.lt.1987) then 
          write(*,*)'TAXSIM: law.lt.1987',law
          call backtrace
          stop 144
      endif
      if(law.le.last) then 
         ymaxf=ymaxa(law,ndep,m)
      else
         ymaxf=ymaxa(law,ndep,m)*xndxa(law)/xndxa(last)
      endif

      return
      end
      double precision function zbrack(m,law)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension zbracka(3,1987:last)
      data zbracka/
     7      2540.d0, 3760.d0, 2540.d0,  3000.d0, 5000.d0, 4400.d0,
     9      3100.d0, 5200.d0, 4550.d0,  3250.d0, 5450.d0, 4750.d0,
     1      3400.d0, 5700.d0, 5000.d0,  3600.d0, 6000.d0, 5250.d0,
     3      3700.d0, 6200.d0, 5450.d0,  3800.d0, 6350.d0, 5600.d0,
     5      3900.d0, 6550.d0, 5750.d0,  4000.d0, 6700.d0, 5900.d0,
     7      4150.d0, 6900.d0, 6050.d0,  4250.d0, 7100.d0, 6250.d0,
     9      4300.d0, 7200.d0, 6350.d0,  4400.d0, 7350.d0, 6450.d0,
     1      4550.d0, 7600.d0, 6650.d0,  4700.d0, 7850.d0, 6900.d0,
     3      4750.d0, 9500.d0, 7000.d0,  4850.d0, 9700.d0, 7150.d0,
     5      5000.d0,10000.d0, 7300.d0,  5150.d0,10300.d0, 7550.d0,
     7      5350.d0,10700.d0, 7850.d0,  5450.d0,10900.d0, 8000.d0,
     9      5700.d0,11400.d0, 8350.d0,  5700.d0,11400.d0, 8400.d0,
     1      5800.d0,11600.d0, 8500.d0,  5950.d0,11900.d0, 8700.d0,
     3      6100.d0,12200.d0, 8950.d0,  6200.d0,12400.d0, 9100.d0,
     5      6300.d0,12600.d0, 9250.d0,  6300.d0,12600.d0, 9300.d0,
     7      6350.d0,12700.d0, 9350.d0, 12000.d0,24000.d0,18000.d0,
     9     12200.d0,24400.d0,18350.d0, 12400.d0,24800.d0,18650.d0,
     1     12550.d0,25100.d0,18800.d0, 12950.d0,25900.d0,19400.d0,
     3     13850.d0,27700.d0,20800.d0, 14600.d0,29200.d0,21900.d0,
     5     15750.d0,31500.d0,23625.d0, 16100.d0,32200.d0,24150.d0/

      if(law.le.last) then 
         zbrack=zbracka(m,law)
      else
         zbrack=zbracka(m,last)*xndxa(law)/xndxa(last)
      endif
      return
      end

      double precision function giftded(d,c)
c Gifts within the federal limits, as on Schedule A. In 1982-86 law79
c replaces a nonitemizer's c(23) and saves the full gift in c(231).
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical in
      giftded=c(23)
      if(c(26).eq.0d0.and.in(int(d(101)),1982,1986)) giftded=c(231)
      end

      subroutine pickrt(rt,rth,rtw,joint,apart)
c The bracket rate for a couple. Keep the joint rate unless two
c columns cost less, then report the higher column's, as look does.
      implicit none
      double precision rt,rth,rtw,joint,apart
      if(apart.lt.joint) rt=max(rth,rtw)
      end

      subroutine wagestep(d,fed)
      implicit none
      double precision d(255),fed(255,-1:2),step
      call wagegrid(d,fed,2,step)
      end

      subroutine wagegrid(d,fed,last,step)
c Federal results one step below the primary earner's wages,
c at wages, one and two steps above, and for Nebraska and North
c Dakota also half a step above. Rhode Island,
c Vermont, Nebraska and North Dakota taxed a share of federal tax
c in some years through 2000, so their bracket rates need the
c change in it. No federal rate has just the
c taxes and credits they count. The state tax deduction stays as
c it is.
      implicit double precision(a-h,o-z)
      common/newshr/c(255)
      common/cficachg/foasdi,femtx
      dimension d(255),fed(255,-1:last),wages(255),saved(255)
      logical claimedqc,qcheld,qcans
      common/qcheldc/qcheld,qcans
c For a midpoint check, keep enough bits in the tax difference
c even when the spacing of the wage or federal tax grows large.
      step=.01d0
      if(last.eq.3) then
         scale=max(abs(d(11)),abs(d(85)),abs(c(52)),abs(c(70)))
         step=max(step,spacing(scale)*2d0**21)
      endif
      lawyr=int(d(101))
      saved=c
      boasdi=foasdi
      bemtx=femtx
      qcheld=.false.
      qcans=claimedqc(d,c,1d0,lawyr)
      qcheld=.true.
      do i=-1,last
        wages=d
        delta=i*step
        if(i.eq.3) delta=.5d0*step
        wages([11,85,159])=d([11,85,159])+delta
c Wages cannot fall below zero. Use a tenth of the step.
        if(i.lt.0.and.d(85).lt.step)
     &    wages([11,85,159])=d([11,85,159])+.1d0*step
        call nlaw_salt(wages,lawyr,saved(208))
        fed(:,i)=c
      enddo
      qcheld=.false.
      if(d(85).lt.step) fed(:,-1)=fed(:,0)-10d0*(fed(:,-1)-fed(:,0))
      foasdi=boasdi
      femtx=bemtx
      c=saved
      end

      double precision function sharerate(x,step)
c Two edges can enclose one full interval at a distinct rate.
c Keep it if both halves agree. Otherwise apply the usual rule
c for a split cent or a jump, with differences scaled to a cent.
      implicit none
      double precision x(-1:3),step,centrate
      if(abs((x(3)-x(0))-(x(1)-x(3))).lt.1d-6*step) then
         sharerate=anint((x(1)-x(0))/step*1d6)/1d6+0d0
      else
         sharerate=centrate((x(-1:2)-x(0))*(.01d0/step))
      endif
      end

      double precision function centrate(x)
c Change per dollar over the next cent, from wagestep's results.
c If the cent before or after has the same rate, no printed step,
c limit or bracket edge falls inside it. Past a step or limit, use
c the cent after. If an edge splits the cent, its rate is a blend of
c the two beside it, so use the nearer. The last digits of the
c differences are noise that could move a rate that ends in a five.
      implicit none
      double precision x(-1:2),r(3)
      r=anint((x(0:2)-x(-1:1))*1d8)/1d6+0d0
      centrate=r(2)
      if(min(abs(r(2)-r(1)),abs(r(2)-r(3))).lt.1d-4) return
      centrate=r(3)
      if(r(2).gt.min(r(1),r(3)).and.r(2).lt.max(r(1),r(3)).and.
     &   abs(r(2)-r(1)).lt.abs(r(2)-r(3))) centrate=r(1)
      end
