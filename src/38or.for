      subroutine ortax77(d,c,statax,law,upper,cap,addback)
c 2024 rates https://or-us.icalculator.com/income-tax-rates/2024.html
c guessed fed,xcred,surtax,eicr
      implicit double precision (A-H,O-Z)
      dimension upper(25)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      parameter(last=2025,las=1)                                       
      logical in,keepui,orui,invok,orkeep
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      dimension d(255),c(255), child(1989:2016)        
      dimension tabm77(2,7),tabm82(2,7),tabmin(2,6)
      dimension tabs77(2,7),tabs82(2,7),edges(2,1987:2019)
      dimension tab05(2,3),tab09(2,5),tab12(2,4)
      dimension tab20(2,4,2020:last)
      dimension wfei(1997:2015),wfdiv(1997:2015)                                
      dimension xmp(1977:1982),fed(1977:last),xcred(1983:last),                 
     &xcrmin(2007:2012)                                                         
      dimension surtax(1977:last),old(1:7)                                      
      dimension stand(1:7)                       
      dimension unex(1:7), care(2,1:7)
      dimension fam97(8,6),aifam(1997:2000),fam(2,7),
     & guideline(2,2001:2011),
     & perc16(23,2),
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
                                                     
      data perc16/                                                              
     1  .00d0, .10d0, .20d0, .30d0, .40d0, .50d0, .60d0, .70d0, .80d0,          
     1  .90d0,1.10d0,1.20d0,1.30d0,1.40d0,1.50d0,1.60d0,2.00d0,2.10d0,          
     1 2.20d0,2.30d0,2.40d0,2.60d0,3.00d0,                                      
     2  .05d0, .05d0, .10d0, .20d0, .30d0, .35d0, .40d0, .45d0, .50d0,          
     2  .55d0, .50d0, .45d0, .39d0, .33d0, .28d0, .25d0, .22d0, .20d0,          
     2  .15d0, .10d0, .05d0, .04d0, .00d0/                                      
c ORS 316.037. Single brackets, doubled on the joint schedule.
c Oregon PIT 1999 report, p. 169. Index from 1992 in $50 steps.
      data edges/
     &     2000, 5000,  ! 1987
     &     2000, 5000,  ! 1988
     &     2000, 5000,  ! 1989
     &     2000, 5000,  ! 1990
     &     2000, 5000,  ! 1991
     &     2000, 5000,  ! 1992
     &     2050, 5150,  ! 1993
     &     2100, 5250,  ! 1994
     &     2150, 5400,  ! 1995
     &     2200, 5550,  ! 1996
     &     2250, 5700,  ! 1997
     &     2300, 5800,  ! 1998
     &     2350, 5900,  ! 1999
     &     2450, 6100,  ! 2000
     &     2500, 6300,  ! 2001
     &     2500, 6250,  ! 2002
     &     2550, 6350,  ! 2003
     &     2600, 6500,  ! 2004
     &     2650, 6650,  ! 2005
     &     2750, 6850,  ! 2006
     &     2850, 7150,  ! 2007
     &     2900, 7300,  ! 2008
     &     3050, 7600,  ! 2009
     &     3050, 7650,  ! 2010
     &     3100, 7750,  ! 2011
     &     3150, 7950,  ! 2012
     &     3250, 8150,  ! 2013
     &     3300, 8250,  ! 2014
     &     3350, 8400,  ! 2015
     &     3350, 8450,  ! 2016
     &     3400, 8500,  ! 2017
     &     3450, 8700,  ! 2018
     &     3550, 8900/  ! 2019
      data child/                                                               
     &        14*2400.0d0,14*3000.0d0/                                          
      data wfei/                                                                
     &     2*6000.0d0,  6150.0d0,  6300.0d0,  6550.0d0,  6500.0d0,              
     &       6600.0d0,  6750.0d0,  6900.0d0,  7100.0d0,2*7550.0d0,              
     &       7850.0d0,  7900.0d0,  8000.0d0,  8200.0d0,  8400.0d0,              
     &       8550.0d0,  8700.0d0/                                               
      data wfdiv/                                                               
     &       2200.0d0,  2300.0d0,  2350.0d0,  2400.0d0,  2450.0d0,              
     &       2550.0d0,  2600.0d0,  2650.0d0,  2700.0d0,  2800.0d0,              
     &       2900.0d0,  2950.0d0,2*3100.0d0,  3150.0d0,  3200.0d0,
     &       3300.0d0,
     &       3350.0d0,  3400.0d0/                                               
      data aifam/1d0,1.025d0,1.044d0,1.06d0/
c HHS base and increment before povertf starts (see 47va.for).
      data guideline/
     & 8590,3020,8860,3080,8980,3140,9310,3180,9570,3260,
     & 9800,3400,10210,3480,10400,3600,10830,3740,10830,3740,
     & 10890,3820/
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
c 1987-2008
      data tab05/                                                               
     &     0.0d0,  5.0d0,   0.0d0,  7.0d0,  1.e20,  9.0d0/                      
c 2009-2011 (2009 ORS 316.037, note 1)
      data tab09/                                                               
     &      0.0d0, 5.0d0,   0.0d0,  7.0d0, 125000.0d0, 9.0d0,                   
     &    250000.0d0,10.8d0,      1.e20, 11.0d0/                                
c 2012-2019
      data tab12/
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
     & .9020d0,35*1.0d0,las*1.d0/
      data unex/20000.0d0, 25000.0d0, 3*20000.0d0, 0.0d0, 20000.0d0/            
      data stand/1800.0d0, 3000.0d0, 1500.0d0, 2640.0d0, 3000.0d0,              
     & 1500.0d0, 2640.0d0/                                                      
      common/xcom/x(55)
c ORS 316.695(1)(c): single or separate, joint or surviving spouse,
c and head of household. The booklets print these. From 2007 they
c follow the statute's index (12 months to the prior August over second
c quarter 2002, each increase rounded down to $5).
      dimension basic(3,2002:2021)
      data basic/
     2 1640,3280,2640, 1670,3345,2695, 1720,3445,2770, 1770,3545,2855,
     2 1840,3685,2965, 1825,3650,2940, 1865,3735,3005, 1945,3895,3135,
     2 1950,3900,3140, 1980,3960,3185, 2025,4055,3265, 2080,4160,3345,
     2 2115,4230,3405, 2145,4295,3455, 2155,4315,3475, 2175,4350,3500,
     2 2215,4435,3570, 2270,4545,3655, 2315,4630,3725, 2350,4700,3780/
c Exemption credit limits: single, joint or surviving spouse, head
c and separate, as the booklets print them.
      dimension exlim(4,2007:2012)
      data exlim/
     7 156400,234600,195500,117300, 159950,239950,199950,119950,
     9 166750,250150,208450,125050, 167100,250650,208850,125300,
     1 169550,254350,211950,127150, 173650,260500,217100,130250/
c Federal tax subtraction limits by federal AGI, for a single filer:
c under $125,000, then in $5,000 steps to $145,000, where it ends.
c Full-year booklets (Form 40, OR-40), federal tax liability line.
      dimension fedstp(5,2009:2021)
      data fedstp/
     9 5850,4650,3500,2300,1150, 5850,4700,3500,2350,1150,
     1 5950,4750,3550,2350,1150, 6100,4850,3650,2400,1200,
     3 6250,5000,3750,2500,1250, 6350,5050,3800,2500,1250,
     5 6450,5150,3850,2550,1250, 6500,5200,3900,2600,1300,
     7 6550,5200,3900,2600,1300, 6650,5300,4000,2650,1300,
     9 6800,5450,4100,2700,1350, 6950,5550,4150,2750,1350,
     1 7050,5650,4200,2800,1400/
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
c common/xcom/ keeps the status entered. States otherwise see a
c surviving spouse with a dependent as head of household.
      kst=mst
      if(x(4).eq.5) kst=5

c AGI                                                                           
c OR-40 line 12 is separate from the federal tax on line 10.
c Oregon excludes taxable Social Security below. Remove only the
c original mill here, since c(79) includes its effect on benefits.
      iyr=int(d(101))
      agi=c(2)
      if(law.ge.2008) agi=agi-agimill(iyr)/stflate(d)
      if(law.ge.2008.and.int(extnd(49)).ne.22) agi=agi-d(22)
      orui=in(law,1981,1984).and.d(82).gt.0d0.and.
     &     int(extnd(49)).ne.82
      keepui=.false.
      if(law.ge.1982.and.law.le.1986) then
        agi=agi+c(32)
c Federal 1981 used the full combined exclusion and already
c included the benefits taxable under Oregon's 1982 rule.
        keepui=int(d(101)).eq.1981
c In 1983-84 keep the old calculation only where the two
c possible limits give different taxable benefits. Section 85
c includes all benefits and adds back excluded disability.
        if(keepui.and.in(law,1983,1984).and.d(82).gt.0d0
     &     .and.int(extnd(49)).ne.82.and.unex(mst).gt.0d0) then
          lowlim=12000
          if(mst.eq.2) lowlim=18000
          base=cleanfagi(d,c)-c(78)+c(82)
          keepui=wcent(base+d(82),d).le.lowlim.or.
     &           wcent(base-d(82),d).ge.unex(mst)
        endif
c ORS 316.695(6) limits the combined exclusion to $200/$400.
        if(.not.keepui) then
c Do not exclude interest again from Oregon income
c when option 49 already removed it from federal income.
          orint=d(14)
          if(int(extnd(49)).eq.14) orint=0d0
c Apply the combined limit to the remaining amounts.
          agi=agi-max(0d0,min(c(4)+orint,100d0*txp))
        endif
      endif
c ORS 316.012 retained the 1980 IRC through 1982. Replace
c federal taxable benefits once. Section 85 tests income
c before the disability exclusion and before taxable benefits.
      if(orui.and.law.le.1982.and..not.keepui) then
        base=cleanfagi(d,c)-c(78)+(agi-c(2))
        total=base+d(82)
        if(in(iyr,1979,1983)) total=total+c(82)
        if(law.eq.1981.and.in(iyr,1982,1986))
     &     total=total+c(32)
        untax=0d0
        if(wcent(total,d).gt.unex(mst))
     &     untax=min(.5d0*(total-unex(mst)),d(82))
        agi=base+untax
c From 1983 follow federal AGI. Preserve the unresolved
c federal 1981 cases where the two limits disagree.
      else if(in(law,1983,1984).and.in(iyr,1979,1981).and.
     &        unex(mst).gt.0d0.and..not.keepui) then
        untax=min(.5d0*max(agi-unex(mst),0d0),d(82))
        agi=agi+c(78)-untax
      endif

c Social Security Benefits are not taxable in Oregon                            
      if(law.ge.1984) agi=agi-c(79)                                        
c Keep signed income for the loss limit before flooring AGI.
      household=agi
      agi=max(agi,0.0d0) 
                     
c ORS 316.680 and 316.685. Include federal AMT on either
c deduction election. Federal credits are limited to regular
c tax through 1999 and can offset AMT from 2000.
      fedtax=max(0d0,c(52)+c(70)-d(44)-c(58))
c ORS 316.067(1)(b), 316.068(4). Include the Form 4625
c income tax (IRC 56) before applying the separate or full cap.
c ORS 316.680(1)(b), 1987: any federal income tax. Option 79 can
c pair that law with a year of this minimum tax.
      if((law.le.1978.and.in(int(d(103)),1977,1978)).or.
     &   (law.ge.1987.and.iyr.le.1986)) fedtax=fedtax+c(63)
      if(law.ge.1980)fedtax=fedtax+d(34) 
      if(law.ge.1981)fedtax=fedtax+d(42)
c Form 40 line 13 uses the federal rebate after the phaseout.
      if(law.eq.2008) fedtax=max(0d0,fedtax-c(202))
c 2009-2010 please use Making work pay credit                                   
      fedtax = max(0.0d0,fedtax - c(94))
c 2020 recovery stimulus credit                                                 
      fedtax = max(0.0d0,fedtax - c(186))
c The child and care credits were refundable on the federal return of
c 2021 (2021 OR-40 instructions, federal tax worksheet). With other
c federal years c(58) holds the care credit already.
      if(iyr.eq.2021) fedtax=max(0d0,fedtax-c(93)-c(53))
      if(iyr.eq.2008.and.law.eq.2021)
     &   fedtax=max(0d0,fedtax-c(202))
c The subtraction is limited by the AGI phaseouts
      nlim = 1                                                                  
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.4.or.mst.eq.7) nlim=2                   
c Separate filers get half the limit, but the full limit from 2009
c to 2012 (ORS 316.695(3)(d), 2009 and 2011 editions).
      fsep=sep
      if(in(law,2009,2012)) fsep=1d0
      fagi = cleanfagi(d,c)
      if(law.ge.2009.and.int(extnd(88)).eq.1) then
c The form rounds federal AGI to whole dollars, once.
         fagi=wdollar(fagi,d)/nlim
         istep=1+int(twn((fagi-120000d0)/5000d0,0d0,5d0))
         fedlim=0d0
         if(istep.le.5) fedlim=fedstp(istep,law)/fsep
      else
         fedlim = fed(law)/fsep
c Measure 66 starts the phase-out in 2009. Before that the limit is
c the same at any income (ORS 316.695, 1983 to 2007 editions).
         if(law.ge.2009) then
            fedpo=max(0d0,fagi-122500d0*nlim)*fedlim/(nlim*25000d0)
            fedlim=max(0d0,fedlim-fedpo)
         endif
      endif
c For a higher cap, allow only the increase left after the
c actual federal rebate. Only qualifying children add $300.
      if(iyr.eq.2008.and.in(law,2009,2020)) then
         oldlim=fed(law)/sep*(1d0
     &      -twn((cleanfagi(d,c)-122500d0*nlim)/(nlim*25000d0),0d0,1d0))
         fedtax=max(min(fedtax,oldlim),fedtax-c(202))
      endif
      fedtax=twn(fedtax,0.0d0,fedlim)                
c Standard Deduction. From 2022 it is in ortax22.
c The reader converts surviving spouses with children to heads. Here
c they get the joint amounts.
      if(law.le.1986) then                                                      
        stded=twn(.13*agi,1050.0d0/sep,1500.0d0/sep)                            
      else if(law.ge.1987.and.law.le.2001) then                                 
        stded=stand(kst)
        oldamt=(d(9)+d(10))*old(kst)
c Through 1988 ORS 316.695(8) limits the whole deduction, with the
c amounts at 65. From 1989 it limits the basic amount alone
c (Oregon Laws 1989, c.625 s.86).
        if(d(105).gt.0.and.law.le.1988) then
          stded=ordepstd(law,d,c,stded+oldamt)
        else
          if(d(105).gt.0) stded=ordepstd(law,d,c,stded)
          stded=stded+oldamt
        endif
      else if(law.ge.2002) then
        icol=1
        if(kst.eq.2.or.kst.eq.5) icol=2
        if(kst.eq.4.or.kst.eq.7) icol=3
        stded=basic(icol,law)
        if(d(105).gt.0) stded=ordepstd(law,d,c,stded)
        stded=stded+(d(9)+d(10))*old(kst)
      endif
c State Tax Declaration Phaseout                                                
      tx = 0.d0                                                                 
      if(law.le.2013) then                                                      
        tx=d(50)                                                             
      else if(law.ge.2014.and.law.le.2017) then                                 
        tx = max(d(52),d(50))                                             
      endif                                                                     
      ag=max(0d0,c(2))
      if(law.ge.2008) ag=max(0d0,cleanfagi(d,c))
      if(law.ge.2018) then
c Schedule OR-A lines 1-4 include premiums and prescriptions,
c even when the federal return takes the standard deduction.
         xlin4=max(0d0,d(47)+d(48)+d(49)-.075d0*ag)
         xlin8=min(10000d0/sep,d(51)+d(54))
c Line 16 uses Form 4952 directly.
         xlin12=d(56)+d(53)+c(236)
c OR-40 excludes the gift taken on federal Form 1040 line 10b.
         xlin16=giftded(d,c)-c(235)
         xlin17=max(0d0,d(61)-.1d0*ag)
         xitded=xlin4+xlin8+xlin12+xlin16+xlin17+d(26)+d(66)
      else
         xlin4=c(230)
c Subtract only the income tax left after the federal limit
c (Publication OR-17 for 2016, page 90).
         if(c(35).gt.0d0) then
            share=1d0-c(34)/c(35)
            if(int(extnd(88)).eq.1) share=anint(1d3*share)/1d3
            tx=share*tx
         endif
         xitded=max(0d0,c(30)-c(34)-tx)
      endif
c ORS 316.695(1)(d) through 2012. Schedule A already includes
c the amount above the floor. Either spouse can qualify.
      if(law.ge.1991.and.law.le.2012) then
         minage=min(62,58+(law-1991)/2)
         if(d(205).ge.minage.or.
     &      (mst.eq.2.and.d(206).ge.minage)) then
            xitded=xitded+min(d(47)+d(48)+d(49),.075d0*ag)
         endif
      endif
c In 1982-86 law79 keeps nonitemizers' gifts outside c(30).
      if(d(254).eq.1.and.law.le.2017.and.in(int(d(101)),1982,1986))
     &   xitded=xitded+giftded(d,c)
      if(ided.eq.-2.and.d(254).eq.0.and..not.in(law,2008,2009))
     &   xitded=0d0
c next line is for dctest                                                       
c      if(agi.le.25000) xitded=0                                                
c                                                                               
      deduc=max(stded,xitded)                                                   
c Compare both choices with the subtraction for unused expenses.
      if(cap.gt.0d0) then
         expenses=d(47)+d(48)+d(49)
         deduc=max(stded+min(expenses,cap),
     &             xitded+min(max(0d0,expenses-xlin4),cap))
      endif
      exemp = 0.                                                                
      if(law.le.1982) exemp=c(68)*xmp(law)                               
      taxinc=max(0.0d0,agi-deduc-exemp-fedtax)                                  

      num = 2                                                                   
      if(sing.eq.1) num = 1                                                     
c The temporary surtax expired after 1984 (PIT 1999, p. 169).
      if(law.le.1981.or.law.eq.1985.or.law.eq.1986) then
         if(sing.eq.0)                                                          
     &    call look(tabm77,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
         if(sing.eq.1)                                                          
     &    call look(tabs77,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.le.1984) then
         if(sing.eq.0)                                                          
     &    call look(tabm82,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
         if(sing.eq.1)                                                          
     &    call look(tabs82,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.le.2019) then
         taxy = taxinc/num
         if(law.le.2008) then
            tab05(1,1:2) = edges(:,law)
            call look(tab05,taxy,3,n,statx,1d0,0d0,rt,d)
         else if(law.le.2011) then
            tab09(1,1:2) = edges(:,law)
            call look(tab09,taxy,5,n,statx,1d0,0d0,rt,d)
         else
            tab12(1,1:2) = edges(:,law)
            call look(tab12,taxy,4,n,statx,1d0,0d0,rt,d)
         endif
         statax = num * statx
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
c ORS 316.078 includes $45,000. Remove only the federal marker.
              y=max(0d0,c(29)-(c(2)-cleanfagi(d,c)))
              y=max(0d0,bandtop(wcent(y,d),y,45000d0,1d0,d))
              chcr=tablki(care,7,y,d)*                                       
     &     min(c(37),min(d(64),min(2.0d0,d(8))*child(law)))          
           endif                                                                
         endif                                                                  
      endif     
      rcred = 0.     
c ORS 316.157. Credit 811 doubles the limits only on joint returns.
      if(law.ge.1991) then 
         pension=d(20)+d(72)
c Only pension that is in income counts. Option 49 can leave it out.
         if(int(extnd(49)).eq.20) pension=d(72)
         household=household+d(41)+addback
         if(pension.gt.0.and.household.lt.22500d0*txp) then
            call penalloc(d,pension,55,pent,pens)
c 58 in 1991-92, 59, 60 and 61 in the next pairs of years, then 62.
            minage=min(62,58+(law-1991)/2)
            if(d(205).lt.minage) pent=0
            if(d(206).lt.minage) pens=0
            retinc=maX(0.d0,pent+pens)             !xline3
            base=max(0d0,7500.d0*txp-d(91))        !xline6
            if(int(extnd(49)).eq.91) base=7500d0*txp
            h=max(0d0,household-15000.d0*txp)    !xline9
            rcred=0.09d0*(min(retinc,max(0.d0,base-h)))
         endif
c ORS 316.087(5): no elderly credit for a filer who claims this one.
c The filer chooses, once per return, so allow only the larger.
         if(rcred.gt.ecred) then
            ecred=0d0
         else
            rcred=0d0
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
        phasa=exlim(1,law)
        if(kst.eq.2.or.kst.eq.5) phasa=exlim(2,law)
        if(kst.eq.4.or.kst.eq.7) phasa=exlim(3,law)
        if(sep.eq.2) phasa=exlim(4,law)
c The worksheet rounds up, so an exact multiple adds no step.
c Form 40 line 8 is in whole dollars. The cents take no allowance:
c in 2011 and 2012 half of self-employment tax can leave income
c within 2d-11 dollars of a half cent.
        fagi=anint(100d0*cleanfagi(d,c))/100d0
        if(int(extnd(88)).eq.1) fagi=wdollar(cleanfagi(d,c),d)
        steps=(fagi-phasa)*sep/2500d0
        if(steps.gt.0d0) then
c Minimum credit                                                                
          gcrmin = orgcred(d,c,law,xcrmin(law))
          nl4=ceiling(steps-1d-9)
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
        divinc=d(12)+d(14)+max(0d0,c(6))
        if(int(extnd(49)).eq.12) divinc=d(14)+max(0d0,c(6))
        if(int(extnd(49)).eq.14) divinc=d(12)+max(0d0,c(6))
        if(law.lt.2001) then
          invok=divinc.lt.wfdiv(law)
          fam(1,1:6)=fam97(numhh,:)*aifam(law)
          famagi=c(2)
        else
c ORS 315.262 excludes only investment income above the limit.
          invok=wcent(divinc-armill(d)/stflate(d),d).le.wfdiv(law)
c The statute uses the household's own poverty level, past eight too.
          nhh=max(1,int(c(68)))
          if(law.lt.2012) then
            pov=guideline(1,law)+(nhh-1)*guideline(2,law)
          else
            pov=povertf(law,nhh-1)
          endif
c Schedule WFC prints 200 through 250 percent to the nearest $50.
          do i=1,6
            fam(1,i)=50d0*anint(pov*(19+i)/500d0)
          enddo
          fagi=cleanfagi(d,c)
          famagi=bandtop(wcent(fagi,d),fagi,fam(1,6),1d0,d)
        endif
        if(c(37).ge.wfei(law).and.invok)
     &    famcr=d(64)*tablki(fam,7,famagi,d)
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
c Schedule OR-WFHDC: a child under 13 must be the filer's dependent.
      if(law.ge.2016.and.d(105).gt.0d0.and.int(d(101)).ge.2005.and.
     &   int(extnd(49)).ne.105) ncccr=0
      if(law.ge.2016.and.sep.eq.1.and.ncccr.gt.0.and.
     &   d(64).gt.0.d0) then
         agip=max(agi,cleanfagi(d,c))
c The printed bands are in whole dollars.
c An income under half a dollar stays in the first band.
         cents=wcent(agip,d)
         if(.not.orkeep(d)) then
            agip=wdollar(agip+orcents(d,c,agip),d)
         elseif(int(extnd(88)).eq.1) then
            agip=wdollar(agip,d)
         else
            agip=cents
         endif
c Include the upper end of each band in the strict itablt lookup.
         agip=agip-0.003d0
         if(cents.gt.0d0.and.int(extnd(88)).ne.1)
     &      agip=max(agip,.001d0)
         if(agip.gt.0d0) then
c Form 2441 lines 4-5: earnings less half of the tax on them.
            call orhalf(d,c,agi,halfh,halfs)
            expens = min(d(64),12000.0d0*ncccr)
            earnh = d(85)+d(211)+d(212)+d(17)-d(216)-halfh
            if(mst.eq.2) then
               earns = d(86)+d(214)+d(215)+d(216)-halfs
               expens = max(0.0d0,min(expens,earnh,earns))
            else
               expens = max(0.0d0,min(expens,earnh))
            endif

            num = int(c(68))
            irow=itablt(upper,25,agip)
            fp=0d0
            if(irow.le.24) then 
               pct=(1d0-fp)*ipct36(irow)+fp*ipct36(irow+1)
            else
               pct=0d0
            endif
c From 2018 the age columns use January 1, when a child is a year
c younger than at year end (Oregon Laws 2017, ch. 638, secs. 2-3).
c Before that they use the age at the close of the tax year.
c Row W (23) is 6, 6, 4.
            iage3=3
            iage6=6
            if(agevars.and.law.ge.2018) iage3=4
            if(agevars.and.law.ge.2018) iage6=7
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
c Tax after credits, the base of the refunds of 1978-2000 tax.
      taxac=max(0d0,statax)
c The Oregon surplus credit (kicker) -- refundable                              
c https://digitalcollections.library.oregon.gov/nodes/view/197628
c Add the kickers, so a later one does not overwrite an earlier one.
c DOR 2014 law changes: a refundable credit on the 2015 return of
c 5.6 percent of 2014 tax before credits.
c 2017 OR-40-FY p.18 line 36: 5.6 percent of 2016 liability.
c 2019 OR-40-FY p.17 line 34: 17.171 percent of 2018 liability.
c 2021 OR-40 inst p.18: 17.341 percent of 2020 liability.
      if(int(extnd(30)).ge.1) then
         rebate=0 
         if(law.eq.2017) rebate=.056*taxbc
         if(law.eq.2019) rebate=.17171*taxbc
         if(law.eq.2021) rebate=.17341*taxbc
      else
         rebate=rebatef(.056*taxbc,law,2016,2017)
     &         +rebatef(.17171*taxbc,law,2018,2019)
     &         +rebatef(.17341*taxbc,law,2020,2021)
      endif
c The 2015 credit. The driver takes option 30 from 1 on.
      credit15=.056d0*taxbc
      if(int(extnd(30)).ge.1) then
         if(law.eq.2015) rebate=rebate+credit15
      else
         rebate=rebate+rebatef(credit15,law,2014,2015)
      endif
c Earlier refunds were paid apart from the return. Option 30 selects
c mode 1, so it books them in the year they were based on.
c 1978 tax: Oregon Laws 1979 ch. 239, 9 percent of tax after credits.
c Ch. 581 sec. 7 pays nothing under $1. Test whole cents.
c Leave the dividend marker, taxed at the bracket rate, out of the
c test, with its effect on taxable Social Security.
      refund=.09d0*taxac
      due=taxac-rt*(c(2)-cleanfagi(d,c))
      if(wcent(.09d0*due,d).lt.1d0) refund=0d0
c 1994, 1996 and 1998 tax: DOR PIT 1999 report, page 23 of the file.
c 2000 and 2006 tax: DOR 2006 statistics (101-406-08), page 39 of the
c file. The 2007 Legislature moved the base to tax before credits.
      rebate=rebate+rebatef(refund,law,1978,1979)
     &             +rebatef(.0627d0*taxac,law,1994,1995)
     &             +rebatef(.1437d0*taxac,law,1996,1997)
     &             +rebatef(.0457d0*taxac,law,1998,1999)
     &             +rebatef(.0602d0*taxac,law,2000,2001)
     &             +rebatef(.186d0*taxbc,law,2006,2007)

c A credit on the return, from 2014 tax on, lowers the tax here. The
c earlier payments were on no return, so tcalc subtracts them, once,
c after it has chosen the deductions.
      if(law.ge.2014) statax=statax-rebate
      credit = credit + rebate + surt
      return                                                                    
      end                                                                       

      subroutine orhalf(d,c,agi,halfh,halfs)
c The part of each spouse's self-employment tax that federal law
c deducts. It goes by the federal year, which option 79 can set
c apart from Oregon's: nothing before 1990, more in 2011 and 2012.
c An income of a few cents is zero in whole dollars. The forms give
c no credit then, but TAXSIM keeps the first band. Such a return keeps
c whole earnings too. A marginal run follows the return itself.
      implicit double precision(a-h,o-z)
      logical orkeep
      logical, save :: tiny=.false.
      dimension d(255),c(255)
      common/mtrstep/fdiff,mtr
      if(fdiff.eq.0d0) tiny=wdollar(max(agi,cleanfagi(d,c)),d).le.0d0
      halfh=0d0
      halfs=0d0
      if(d(101).lt.1990d0) return
      if(tiny.or.orkeep(d)) return
      halfh=.5d0*c(209)
      halfs=.5d0*c(210)
      if(d(101).eq.2011d0.or.d(101).eq.2012d0) then
         halfh=c(251)
         halfs=c(252)
      endif
      end

      logical function orkeep(d)
c Option 49 at 216 leaves the spouse's profit in the total (17),
c so the federal return keeps it and nothing is left out.
c True if option 49 leaves income out of the federal return. The
c care credit then reads its percentage at too low an income, so
c it keeps whole earnings and bands in cents. An empty item, or
c TAXSIM's $.001 dividend, leaves out nothing. Judge the item
c without what mtr adds, so the marginal pass follows the return.
c Also true without the children's ages. Counts by age group don't
c show who is under three or just turned six, where Oregon pays a
c larger share, so that credit stays as it was until age1 is there.
      implicit double precision(a-h,o-z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),list(17)
      common /psubr/ dummy(13),extnd(0:100)
      common/mtrstep/fdiff,mtr
      data list/11,12,14,17,20,21,68,70,72,79,82,91,211,212,213,
     &   214,215/
      orkeep=.not.agevars
      if(orkeep) return
      do k=1,17
         if(int(extnd(49)).eq.list(k)) then
            item=list(k)
            base=d(item)
            if(mtr.eq.item.or.(item.eq.11.and.
     &         (mtr.eq.85.or.mtr.eq.86))) base=base-fdiff/stflate(d)
            orkeep=abs(base).gt..005d0/stflate(d)
         endif
      enddo
      end

c The cents that option 49 leaves out of federal income where orkeep
c is false: up to half a cent of the item and what mtr adds to it.
c The care credit's band counts them, and what they add to taxable
c Social Security. The first cents of unemployment pay in 2020 aren't
c income. base is the federal income without the item. Gains count
c as far as the limit on capital losses lets them.
      double precision function orcents(d,c,base)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      orcents=0d0
      i=int(extnd(49))
      if(.not.any(i.eq.[11,12,14,17,20,21,68,70,72,79,82,211,212,213,
     &   214,215,91])) return
      if(i.eq.82.and.int(d(101)).eq.2020) return
      orcents=d(i)
      if(i.eq.12) orcents=max(0d0,d(i)-.001d0/stflate(d))
      if(i.eq.68.or.i.eq.70) orcents=max(-3000d0,d(68)+d(70))
     &   -max(-3000d0,d(68)+d(70)-d(i))
      if(i.eq.91) orcents=0d0
      if(d(91).le.0d0) return
      other=base-c(79)
      if(int(d(101)).eq.2020) other=other+d(82)-c(78)
      held=c(79)
      if(i.ne.91) held=orbenefit(d,other)
      orcents=orcents+orbenefit(d,other+orcents)-held
      end

c Publication 915: taxable Social Security is half of what is over
c one income, up to half of the benefits, and from 1994 85% of what
c is over another.
      double precision function orbenefit(d,other)
      implicit double precision(a-h,o-z)
      dimension d(255)
      iyr=int(d(101))
      flate=stflate(d)
      j=jstat(int(d(2)))
      gap=filing(j,9000.,12000.,9000.,0.)/flate
      over=max(0d0,other+.5d0*d(91)
     &   -filing(j,25000.,32000.,25000.,0.)/flate)
      if(iyr.le.1993) gap=max(gap,over)
      orbenefit=min(.85d0*d(91),.5d0*min(over,gap,d(91))
     &   +.85d0*max(0d0,over-gap))
      if(iyr.le.1983) orbenefit=0d0
      end

c ORS 316.085(5). From 2013 only federal AGI above the limit
c disallows the credit. Remove the dividend marker and its effect
c on taxable Social Security before testing the inclusive limit.
      double precision function orgcred(d,c,law,amount)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      orgcred=amount*c(68)
c ORS 316.085(1), from 1987: one for each filer and dependent, none
c for a filer claimed by someone else, for whom d(7) is 0. With option
c 79 c(68) can come from a federal year that counts him, and age 65.
      if(law.ge.1987) orgcred=min(orgcred,amount*(d(7)+d(8)))
      if(law.lt.2013) return
      mst=int(d(2))
      ngcred=int(d(7))
      if(mst.eq.4.or.mst.eq.7.or.mst.eq.5) ngcred=2
      fagi=cleanfagi(d,c)
c The form rounds federal AGI to whole dollars, once.
      if(law.ge.2022.and.int(extnd(88)).eq.1) then
         fagi=wdollar(fagi,d)
      else
         fagi=wcent(fagi,d)
      endif
      if(fagi.gt.100000d0*ngcred) orgcred=0d0
      end

c ORS 316.695(8), Form OR-40 dependent standard deduction.
c From 1989 cap is the basic amount and the caller adds the amounts
c for age or blindness. In 1987 and 1988 cap includes them.
      double precision function ordepstd(law,d,c,cap)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255),e(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c ORS 316.695: $500 or earnings through 1996. From 1997 the amount
c under IRC 63(c)(5) (Oregon Laws 1997, c.99 ss.2-3).
      dimension depmin(1987:2025),addon(1987:2025)
      data depmin/10*500,650,3*700,
     &            3*750,2*800,2*850,900,4*950,2*1000,
     &            4*1050,3*1100,1150,1250,1300,1350/
      data addon/11*0,8*250,7*300,9*350,2*400,2*450/
c Earned income is pay for work and net self-employment less
c deductible SE tax. As on the federal return, count positive
c nonprop as taxable fellowship income. Leave out option 49's item.
      e=d
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) e(i49)=0d0
      semp=e(17)+e(211)+e(214)+e(212)+e(215)
      seded=0d0
      if(law.ge.1990) seded=.5d0*c(175)
      if(law.eq.2011.or.law.eq.2012) seded=c(214)
      earned=max(0d0,e(11)+semp+max(0d0,e(21))-seded)
      ordepstd=min(cap,max(depmin(law),earned+addon(law)))
      return
      end

      subroutine ortax(raw,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      dimension upper(25)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension raw(255)
      integer limits(24)
      data limits/10,20,30,40,50,60,70,80,90,110,120,130,
     & 140,150,160,200,210,220,230,240,250,260,280,300/
c Both OR-A routines use the same expenses as the federal
c calculation, including on the independent itemized trial.
      d=raw
      i49=int(extnd(49))
      if(any(i49.eq.[50,51,56,58,66,72])) d(i49)=0d0
c The older UI worksheet can recompute federal benefits.
      if(law.le.1984.and.i49.eq.82) d(82)=0d0
c OR-WFHDC-TB counts a filer claimed as a dependent. Households
c of eight or more share the same poverty guideline.
      if(law.ge.2016.and.d(64).gt.0d0) then
         txp=merge(2d0,1d0,int(d(2)).eq.2)
         numh=twn(txp+d(8),2d0,8d0)
         pov=povertf(law,numh-1)
         upper(1:24)=pov*limits/100d0
         upper(25)=1d20
      endif
c ORS 316.693. Pool the limits of qualifying filers since
c TAXSIM has only one medical expense total for a couple.
      cap=0d0
      if(law.ge.2013.and.d(47)+d(48)+d(49).gt.0d0) then
         mst=int(d(2))
         minage=min(66,62+(law-2012)/2)
         nqual=0
         if(d(205).ge.minage) nqual=1
         if(mst.eq.2.and.d(206).ge.minage) nqual=nqual+1
         scale=1d0
         if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)
     &      scale=2d0
         fagi=wcent(cleanfagi(d,c),d)
         if(fagi.le.100000d0*scale) cap=1000d0
         if(fagi.lt.50000d0*scale) cap=1400d0
         if(fagi.lt.25000d0*scale) cap=1800d0
         cap=cap*nqual
      endif
c ORS 316.157: household income adds back each kind of loss over
c $1,000: sales, trade or business, and rents. Form 461 already
c left c(226) out of federal income.
      addback=0d0
      if(law.ge.1991) then
         i49=int(extnd(49))
         scorp=d(213)
         if(i49.eq.213) scorp=0d0
         trade=d(17)+d(211)+d(214)+d(212)+d(215)+scorp
         if(i49.eq.17.or.i49.eq.211.or.i49.eq.212.or.
     &      i49.eq.214.or.i49.eq.215) trade=trade-d(i49)
c Schedule E in c(8) holds S corporation income only from 1987.
         rents=c(8)
         if(d(101).ge.1987) rents=rents-scorp
         addback=max(0d0,-1000d0-trade)+max(0d0,-1000d0-rents)
         addback=max(0d0,addback-c(226))+max(0d0,-1000d0-c(6))
      endif
      if(law.le.2021) then
         call ortax77(d,c,statax,law,upper,cap,addback)
      else
         call ortax22(d,c,statax,law,upper,cap,addback)
      endif
      return
      end

      subroutine ortax22(d,c,statax,law,upper,cap,addback)
c 2024 rates https://or-us.icalculator.com/income-tax-rates/2024.html
      implicit double precision (A-H,O-Z)
      dimension upper(25),clean(255)
      logical usetable,orkeep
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
     & ncccr,expens,earns,num,irow,
     & fp,pct,wfhdc,rebate,pent,pens,retinc,h
      dimension d(255),c(255)     
      dimension tab22(2,4,2022:last)
      dimension fed(2021:last),xcred(2022:last)
      dimension old(1:7)                                      
      dimension aifst(2022:last),                       
     & eicr(2022:last),eicr022(2022:last),ctcspo(2022:last)
      integer sep,qual                                                     
c     ipct is indexed from 1,2,..,25 corresponding to A,B,...,Y
c not sure what 31 is all about. We ignore <3 and >6 values, use 3-6 only.
      dimension ipct36(31),ipct612(31)
      dimension ctca(2022:last)
      double precision activity(211:215),losses,schedc,schede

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

      common/xcom/x(55)
      dimension m123a(7)
      data m123a/1,2,1,3,2,1,1/

c Standard Deduction is Table 6 in 2022
c https://digitalcollections.library.oregon.gov/nodes/view/252888
      data old/ 1200.0d0, 2*1000.0d0, 1200.0d0, 2*1000.0d0,1200.0d0/            
c                                                                               
c indexing never went into effect.                                              
      rt = 0.                                                                   
      mst = int(d(2))                                             
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
      orbase=c(2)-c(79)-agimill(int(d(101)))/stflate(d)
c Social Security Benefits are not taxable in Oregon                            
c OR-40 line 12. OR-17 also excludes it from household income.
      refund=d(22)
      if(int(extnd(49)).eq.22) refund=0d0
      agi=orbase-refund
      agi=max(agi,0.0d0) 
c The subtraction is limited by the AGI phaseouts. Separate filers
c use their full AGI and half the cap (OR-40 instructions, Table 4).
      if(mst.eq.2.or.mst.eq.5.or.mst.eq.4.or.mst.eq.7) then
         nlim=2
      else
         nlim=1
      endif
      fagi=cleanfagi(d,c)
      tabval=wcent(fagi,d)/nlim
c The form rounds federal AGI to whole dollars, once.
      if(int(extnd(88)).gt.0) tabval=wdollar(fagi,d)/nlim
      fedlim=tablki(fedlima(1,1,law),6,tabval,d)/sep
      fedtax=orsub(c)

c Standard Deduction   
      kst=mst
      if(x(4).eq.5) kst=5
      m123=m123a(kst)
      stded=stdeda(m123,law)
      if(d(105).gt.0) stded=ordepstd(law,d,c,stded)
      stded=stded+(d(9)+d(10))*old(kst)

      call orded22(c,xitded,deduc)
      taxinc=max(0.0d0,agi-deduc-fedtax)                                  
      if(d(2).eq.4) then 
        num=2
      else
        num=max(1d0,d(7))
      endif
      taxy=taxinc/num
      call look(tab22(1,1,law),taxy,4,n,statx,1d0,0d0,rt,d)
      statax=statx*num
c OR-40 line 20. Column J doubles the bracket limits for joint
c filers, heads and surviving spouses. Column S uses num=1.
c Round each bracket at the midpoint. Keep the schedule rt for v41.
c Line 19 is in whole dollars. Leave out the $.001 dividend.
      usetable=int(extnd(88)).eq.1
      if(usetable) then
         call orfed()
         sub=orsub(clean)
         call orded22(clean,tabitems,tabded)
         base=clean(2)-clean(79)-refund
         taxtab=wdollar(max(0d0,base-tabded-sub),d)
         usetable=taxtab.lt.50000d0
      endif
      if(usetable) then
         if(taxtab.lt.20d0) then
            midpt=10
         else if(taxtab.lt.50d0) then
            midpt=35
         else if(taxtab.lt.100d0) then
            midpt=75
         else
            midpt=100*int(taxtab/100d0)+50
         endif
         statax=0d0
         bottom=0d0
         do 100 i=1,3
            top=min(dble(midpt),num*tab22(1,i,law))
            statax=statax+anint((top-bottom)*tab22(2,i,law)/100d0)
            bottom=top
  100    continue
      endif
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
      if(int(extnd(49)).eq.20) pension=d(72)
      household=wcent(orbase+d(41)+addback-refund,d)
      if(pension.gt.0.and.household.lt.22500d0*txp) then
         call penalloc(d,pension,55,pent,pens)
         if(d(205).lt.62) pent=0
         if(d(206).lt.62) pens=0
         retinc=maX(0.d0,pent+pens)             !xline3
         base=max(0d0,7500.d0*txp-d(91))        !xline6
         if(int(extnd(49)).eq.91) base=7500d0*txp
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
c Schedule OR-WFHDC: a child under 13 must be the filer's dependent.
      if(d(105).gt.0d0.and.int(d(101)).ge.2005.and.
     &   int(extnd(49)).ne.105) ncccr=0
      if(sep.eq.1.and.ncccr.gt.0.and.d(64).gt.0.d0) then
         agip=max(agi,fagi)
c The care bands are in whole dollars and include their upper ends.
         if(int(extnd(88)).eq.1) then
            if(.not.orkeep(d)) agip=agip+orcents(d,c,agip)
            agip=bandtop(agip,agip,upper(24),1d0,d)
         elseif(orkeep(d)) then
            agip=wcent(agip,d)-.003d0
         else
c An income under half a dollar stays in the first band.
            cents=wcent(agip,d)
            agip=wdollar(agip+orcents(d,c,agip),d)-.003d0
            if(cents.gt.0d0) agip=max(agip,.001d0)
         endif
         if(agip.gt.0d0) then
c Form 2441 lines 4-5: earnings less half of the tax on them.
            call orhalf(d,c,agi,halfh,halfs)
            expens = min(d(64),12000.0d0*ncccr)
            earnh = d(85)+d(211)+d(212)+d(17)-d(216)-halfh
            if(mst.eq.2) then
               earns = d(86)+d(214)+d(215)+d(216)-halfs
               expens = max(0.0d0,min(expens,earnh,earns))
            else
               earns=0
               expens = max(0.0d0,min(expens,earnh))
            endif
            num = int(c(68))
            irow=itablt(upper,25,agip)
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
c ORS 315.273(1)(a) keeps the dependent rule of IRC 152(b)(1).
      if(d(105).gt.0d0.and.int(d(101)).ge.2005.and.
     &   int(extnd(49)).ne.105) numkid=0
      ctcmax=min(5,numkid)*ctca(law)
c ORS 315.273(1)(c). The OR-40 worksheet takes each net loss
c from Schedule 1 separately. Line 3 includes both spouses.
      factor=0d0
      if(law.ge.2023.and.numkid.gt.0) then
         i49=int(extnd(49))
         activity=d(211:215)
         if(i49.ge.211.and.i49.le.215) activity(i49)=0d0
         schedc=sum(activity(211:212))+sum(activity(214:215))
         if(i49.ne.17) schedc=schedc+d(17)
c Line 5. Before 1987 federal AGI adds S corporations separately.
         schede=c(8)
         if(d(101).lt.1987) schede=schede+activity(213)
c Include allowed capital losses and exclude the Form 461 denial.
         losses=max(0d0,-schedc)+max(0d0,-schede)
     &        +max(0d0,-c(6))-c(226)
c OR-40 line 15 includes the federal tax subtraction on line 10.
c Remove the marker dividend from federal tax as well as income
c before rounding at a worksheet boundary.
         sub=fedtax
         if(fedtax.gt.0d0) then
            call orfed()
            sub=orsub(clean)
         endif
c Keep negative income and convert the nominal $20,000 to
c state law dollars before adding back the excess.
         raw=orbase-refund-sub
     &       +max(0d0,losses-20000d0/stflate(d))
         qualinc=wcent(raw,d)
         if(int(extnd(88)).eq.1) qualinc=wdollar(raw,d)
         factor=twn((qualinc-ctcspo(law))/5000d0,0d0,1d0)
         if(int(extnd(88)).eq.1)
     &      factor=anint(rndup(100d0*factor))/100d0
      endif
      ctc=ctcmax*(1d0-factor)
      statax=statax-wfhdc-ctc
      credit = credit + wfhdc+ctc
c The Oregon surplus credit (kicker) -- refundable                              
c Every two years, the Oregon DAS determines whether there is                   
c a surplus and the amount to be returned to taxpayers as a kicker              
      rebate = 0.d0
c The driver takes option 30 from 1 on.
      if(int(extnd(30)).ge.1) then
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
      contains

c OR-40 line 10 starts with Form 1040 line 22, including AMT
c after nonrefundable credits.
      double precision function orsub(f)
      implicit none
      double precision f(255),tax,twn
      tax=max(0d0,f(52)+f(70)-d(44)-f(58))
c OR-40 line 10 excludes EITC. Option 79 can bring refundable
c credits from a different federal year into the worksheet.
      if(int(d(101)).eq.2008) tax=tax-f(202)
      tax=tax-f(94)-f(186)
      if(int(d(101)).eq.2021) tax=tax-f(93)-f(53)
      tax=max(0d0,tax)
      orsub=twn(tax+d(34)+d(42),0d0,fedlim)
      end function orsub

c Recompute line 10 without the dividend, including its effect
c on taxable benefits. Keep the federal election and restore the
c original return for the schedule and reported amounts.
      subroutine orfed()
      implicit none
      double precision fd(255),saved(255),federal(255)
      double precision soasdi,semtx,foasdi,femtx,flate
      double precision eicdiv,stflate
      common/newshr/federal
      common/cficachg/foasdi,femtx
      clean=c
      if(eicdiv().eq.0d0) return
      fd=d
      flate=stflate(d)
      fd(11:99)=d(11:99)*flate
      fd(111:199)=d(111:199)*flate
      fd(211:216)=d(211:216)*flate
      fd(224)=d(224)*flate
      fd(12)=fd(12)-eicdiv()
      if(extnd(86).le.0d0.or.d(176).eq.d(12)) fd(176)=fd(12)
      saved=federal
      soasdi=foasdi
      semtx=femtx
      ispuf=.true.
      call nlaw_salt(fd,int(d(101)),c(208)*flate)
      ispuf=.false.
      clean=federal/flate
      foasdi=soasdi
      femtx=semtx
      federal=saved
      end subroutine orfed

c Use the same Schedule OR-A deductions on both federal returns.
      subroutine orded22(c,xitded,deduc)
      implicit none
      double precision c(255),xitded,deduc,ag,xl4,xl8,xl12,xl16
      double precision xl17,xl18,xl24,xl25,xtot,expenses,saltlim
      double precision giftded,saltlimf,twn
      integer ided
      ided=int(d(4))
      ag=max(0d0,fagi)
c Schedule OR-A uses 7.5% of federal AGI even when the federal
c return takes the standard deduction and clears c(20).
      xl4=max(0d0,d(47)+d(48)+d(49)-.075d0*ag)
c Schedule OR-A line 9 uses the federal limit, which from 2025
c falls by 30% of AGI over $500,000 ($250,000 separate), to $10,000.
      saltlim=saltlimf(law)
      if(law.ge.2025) saltlim=saltlim
     &   -30000d0*twn((ag-500000d0/sep)/100000d0,0d0,1d0)
      xl8=min(saltlim/sep,d(51)+d(54))
c Schedule OR-A line 16, taxable portfolio investments.
      xl12=d(56)+d(53)+c(236)
c Option 79 can pair these years with federal 2020 and line 10b.
      xl16=giftded(d,c)-c(235)
      xl17=max(0.0d0,d(61)-.1*ag)
      xl18=d(26)
      xl24=0.d0
      xl25=d(66)
      xtot=xl4+xl8+xl12+xl16+xl17+xl18+xl24+xl25
      xitded = xtot
      if(ided.eq.-2.and.d(254).eq.0) xitded=0d0
      deduc=max(stded,xitded)
c Compare both choices with the subtraction for unused expenses.
      if(cap.gt.0d0) then
         expenses=d(47)+d(48)+d(49)
         deduc=max(stded+min(expenses,cap),
     &             xitded+min(max(0d0,expenses-xl4),cap))
      endif
      end subroutine orded22
      end subroutine ortax22
