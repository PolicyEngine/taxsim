c Maryland Form 502, Instruction 1, Tables 1 and 2. See the
c year-by-year sources and scope notes in doc/md-worksheets.md.
      logical function mdmustfile(d,c,law,sub)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      integer limits(4,2017:2025)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c Single (including dependent), head, age additions for single
c or head and for each spouse on a joint return. No blindness.
      data limits/
     7 10400,13400,1550,1250,
     8 12000,18000,1600,1300,
     9 12200,18350,1650,1300,
     & 12400,18650,1650,1300,
     1 12550,18800,1700,1350,
     2 12950,19400,1750,1400,
     3 13850,20800,1850,1500,
     4 14600,21900,1950,1550,
     5 15750,23625,2000,1600/
      threshold=limits(1,law)
      if(d(3).eq.2d0) then
c No age increment on separate returns.
         if(law.eq.2017) threshold=4050d0
         if(law.eq.2018) threshold=5d0
      elseif(d(2).eq.2d0) then
         threshold=2*threshold+d(9)*limits(4,law)
      else
         if(d(2).eq.4d0) threshold=limits(2,law)
         if(d(205).ge.65d0) threshold=threshold+limits(3,law)
      endif

c Tax-General 10-805, IRS Pub. 501 Table 1. Count gross income
c before losses or adjustments, without Social Security. TAXSIM
c has net profits, not gross receipts. Use each positive amount
c separately, including each gain before Schedule D netting.
c d(17) includes both spouses' SE income, d(216) the second's.
      profit=max(0d0,d(17)-d(216))+max(0d0,d(216))
     &      +sum(max(0d0,d(211:212)))+sum(max(0d0,d(214:215)))
      gross=max(0d0,d(11))+max(0d0,d(12))+max(0d0,d(14))
     &     +sum(max(0d0,d(18:24)))+max(0d0,c(78))+profit
     &     +max(0d0,d(68))+max(0d0,d(70))+max(0d0,d(72))
     &     +max(0d0,d(224))
      if(extnd(86).gt.0d0) then
         gross=gross+max(0d0,c(8))
      else
c Option 89 also includes two Schedule C amounts in otherprop.
         prop=d(79)
         if(extnd(89).gt.0d0) prop=prop-d(211)-d(212)
         gross=gross+sum(max(0d0,d(73:78)))+max(0d0,prop)
     &        +max(0d0,d(213))
      endif
c Only dependent filers subtract other Maryland subtractions.
c Compare cents to remove the .001 added to dividends.
      if(d(105).gt.0d0) gross=gross-sub
      mdmustfile=dnint(100d0*gross).ge.100d0*threshold
      end

c Tax-General 10-704 (2018 Chs. 611 and 612) waives only the
c minimum age for workers without a qualifying child.
      double precision function eicmd19(d,c,law,earned)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical eicunder25
      eicmd19=0d0
      if(d(3).eq.2d0.or.d(202).lt.0d0.or.d(197).lt.0d0) return
      if(anint(c(179)*100d0).gt.dy(law)*100d0) return
      nkids=min(3,numlt(19,d))
      if(d(105).gt.0d0.and.(nkids.eq.0.or.d(205).lt.19d0)) return
      call eicage(law,d,eicf)
      if(eicf.eq.0d0) then
         if(law.lt.2018.or..not.eicunder25(d,1)) return
      endif

      higher=max(c(2),earned)
      m=max(1,int(d(7)))
c Pub. 596: test both limits (strictly) before the continuous rates.
      ceiling=amax(law,nkids,m)
c The nonjoint three-child limits differ from amax in two
c years. Pub. 596 (2020 p. 2, 2022 p. 2), Table 1.
      if(nkids.eq.3.and.m.eq.1) then
         if(law.eq.2020) ceiling=50954d0
         if(law.eq.2022) ceiling=53057d0
      endif
      if(earned.lt.1d0.or.higher.ge.ceiling) return
c Keep the federal result unless the age waiver or alimony
c requires a Maryland-only calculation.
      if(eicf.ne.0d0.and.d(21).eq.0d0) then
         eicmd19=c(59)
      else
         phaseout=rtless(law,nkids)*max(0d0,higher-ymaxf(law,nkids,m))
         eicmd19=max(0d0,min(rtbase(law,nkids)*earned,
     &                       crmax(law,nkids,m)-phaseout))
      endif
      end

c Federal AGI without the .001 that taxsim.for adds to dividends.
      double precision function agimd(d,c,grid)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical grid
      common /xcom/ x(55)
      double precision amounts(22)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c nlaw zeros the selected input for the federal calculation only.
c Excluding d(12) removes the dividend increment from AGI too.
      i49=int(extnd(49))
      bump=.001d0
      if(i49.eq.12) bump=0d0
      agimd=c(2)-bump
      grid=.false.
      ssa=c(84)
      if(ssa.eq.0d0) return
      mst=int(d(2))
      if(i49.eq.2) mst=0
c Option 86 supplies c(79) only for separate filers in law87.
c Keep the federal value for those filers (also see issue 369).
      if(extnd(86).gt.0d0.and.(mst.eq.3.or.mst.eq.6)) return
c Apply IRC 86(a) in double precision. Remove the dividend
c from provisional income before applying either rate or the cap.
c law87 saves the excess over the (possibly indexed) base in
c c(218), including 2020 UI before the later AGI adjustments.
c law24 uses that slot for gains. Its base is c(203) and c(2)
c includes c(79). Both routines store benefits after 49 in c(84).
      if(d(101).le.2023d0) then
         over=max(0d0,c(218)-bump)
      else
         over=max(0d0,agimd-c(79)+.5d0*ssa-c(203))
      endif
      band=filing(mst,9000.,12000.,9000.,0.)
      taxable=.5d0*min(over,band,ssa)+.85d0*max(0d0,over-band)
      agimd=agimd-c(79)+min(.85d0*ssa,taxable)
c At the cap only gross benefits matter. Below it an indexed
c base can be fractional, and 85% of half an odd number of
c cents can put AGI on a .00025 rather than a .0005 boundary.
      if(taxable.lt..85d0*ssa) then
         if(c(203).ne.dnint(c(203))) return
         if(over.gt.band.and.mod(dnint(100d0*ssa),2d0).ne.0d0)
     &      return
      endif
c Check precision only, before the dividend increment and sums.
c Include the marginal increment and option 89 business income.
      amounts=(/x(11:21),x(28:32),x(35:36),x(53:54),extnd(52),
     &          merge(x(23),0d0,extnd(89).gt.0d0)/)
      grid=all(amounts.eq.dnint(100d0*amounts)/100d0)
      end

c The same in cents, half a cent up, to compare with a limit that
c income may equal but not exceed.
      double precision function fagimd(d,c,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical grid
      cents=100d0*agimd(d,c,grid)
c For cent inputs, 1/2 and 17/20 give twentieths of a cent.
c c(17) is total federal adjustments, including half of c(175)
c (c(214) in 2012). A loss or SE below the floor has no SE tax.
c Preserve actual fractional deductions before rounding to cents.
      if(grid.and.c(17).eq.dnint(100d0*c(17))/100d0)
     &   cents=dnint(20d0*cents)/20d0
      fagimd=dnint(cents)/100d0
      end

c Steps of federal AGI above start. Option 88 counts part of a step
c as a whole one, in cents. Otherwise steps are continuous, and
c rounding the income would distort the one-cent marginal rate.
      double precision function stepmd(d,c,law,start,width)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical grid
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).ne.0) then
         over=fagimd(d,c,law)-start
      else
         over=agimd(d,c,grid)-start
      endif
      stepmd=rup(over,width)/width
      end

c Personal exemption. With option 88, income at the top of a band
c stays in it (Tax-General 10-211(c)); tablk3 would move it up.
      double precision function exmd(table,d,c,law)
      implicit double precision(a-h,o-z)
      dimension table(2,6),d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      y=c(2)
      if(int(extnd(88)).ne.0) y=fagimd(d,c,law)-.005d0
      exmd=tablk3(table,6,y,d)
      end

c Form 502 resident worksheets, 2017-25. Both Maryland routines
c apply the filing test before computing nonrefundable credits.
      subroutine mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical mdmustfile
c Tax-General 10-809 preserves refundable credits for nonfilers.
      if(.not.mdmustfile(d,c,law,sub)) taxbc=0d0
c IRC 32(c)(2), EIC Worksheet B and Tax-General 10-709.
c Include signed SE income less half the SE tax. Taxable alimony
c stays in AGI but is excluded from earnings for both credits.
      business=d(17)+d(211)+d(214)+d(212)+d(215)
      earned=max(0d0,d(11)+business-.5d0*c(175))
      base=eicmd19(d,c,law,earned)
c 2021 Ch. 40 restricts 18A.1 to individuals without a qualifying
c child. Joint filers use 18A and 21A even in 2020.
      if(law.ge.2020.and.d(2).ne.2d0.and.numlt(19,d).eq.0) then
         if(law.le.2022) base=min(base,530d0)
         eicno=min(taxbc,base)
         eicref=max(0d0,base-taxbc)
      else
c 18A and 21A. Subtract the full precredit tax on 21A line 2.
         pct=.45d0
         if(law.eq.2017) pct=.27d0
         if(law.eq.2018.or.law.eq.2019) pct=.28d0
         eicno=min(taxbc,.5d0*base)
         eicref=max(0d0,pct*base-taxbc)
      endif

c 18B lines 1-5, Tax-General 10-709. Use federal AGI before
c Maryland subtractions. No EIC investment or age test here.
      ptcr=0d0
      if(d(105).gt.0d0.or.taxbc.le.eicno) return
c Both tests allow equality, in cents. SE tax has fractional cents.
      guideline=povertf(law,int(d(7)+d(8))-1)
      if(max(fagimd(d,c,law),dnint(100d0*earned)/100d0).le.guideline)
     &   ptcr=min(.05d0*earned,taxbc-eicno)
      end

      subroutine mdtax77(d,c,statax,law)
c 2024 rates from https://learn.valur.com/maryland-income-tax/
c 2024 chcr seems off see https://www.marylandtaxes.gov/tax-credits.php
c no source for 2024 stdm,pex just guessed
      implicit double precision (A-H,O-Z)  
      parameter(last=2025,las=1) 
      common/mrhc/mrh                                    
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ptcr,amt,fedtax,
     &rcred,refcr,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
      dimension aif92(1992:2012),aif13(2013:2017)                               
     &,tab92(2,5),tab(2,4),tab95(2,4),tab08(2,8),tab12(2,8),tab9507(2,4)        
     &,tbase8(2,8),tbas12(2,8),tb92(2,5)                                        
     &,stds(2,2019:last),stdm(2,2019:last)                                      
      dimension tab25(2,10,2)
      dimension pex(1977:last),xmp(1977:last),eicr(1998:2016)
      integer sep                                                               
      common/uisplitc/uisplit
      logical in,uisplit
      namelist/md21/credno,eldcr,ptcr,earncr,eicno,eicref,
     & credref,refcr,chref,credit,chcr,rebate

      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/
c guessed at std[sm] for 2025                       
      data stds/                                                                
     9 1500d0,2250d0, 1550d0,2300d0, 1550d0,2350d0, 1600d0,2400d0,
     3 1700d0,2550d0, 1800d0,2700d0,2*3350d0/
      data stdm/                                                                
     9 3050d0,4550d0, 3100d0,4650d0, 3100.d0,4700.d0, 3200.d0,4850.d0,
     3 3450d0,5150d0, 3650d0,5450d0,2*6700d0/                                        
      data eicr/2*.1d0,.15d0,2*.16d0,.18d0,4*.2d0,7*.25d0,
     &          .255d0,.26d0/
c tables for 1992-94                                                            
      data tb92/                                                                
     &        1000.0d0, 2.0d0, 2000.0d0, 3.0d0, 3000.0d0, 4.0d0,                
     &      150000.0d0, 5.0d0,    1.e20, 6.0d0/                                 
      data tab95/                                                               
     &        1000.0d0, 2.0d0, 2000.0d0, 3.0d0, 3000.0d0, 4.0d0,                
     &           1.e20, 5.0d0/                                                  
c Rates for 2008-2011                                                           
      data tbase8/                                                              
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0 ,             
     &            2.e5, 4.75d0,    35.e4, 5.0d0 ,     5.e5, 5.25d0,             
     &            1.e6, 5.50d0,    1.e20, 6.25d0/                               
c Rates for 2012+                                                               
      data tbas12/                                                              
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0 ,             
     &           15.e4, 4.75d0,   175.e3, 5.0d0 ,   225.e3, 5.25d0,             
     &            3.e5, 5.50d0,    1.e20, 5.75d0/                               
      data tab /                                                                
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0,              
     &           1.e20,5.0d0 /                                                  

      data tab25/
     s    1000,2.00d0,    2000,3.00d0,    3000,4.00d0, 100000,4.75d0,
     &  125000,5.00d0,  150000,5.25d0, 250000,5.50d0, 500000,5.75d0,
     & 1000000,6.25d0,    1d20,6.50d0,
     m    1000,2.00d0,    2000,3.00d0,   3000,4.00d0, 150000,4.75d0,
     &  175000,5.00d0,  225000,5.25d0, 300000,5.50d0, 600000,5.75d0,
     & 1200000,6.25d0,    1d20,6.50/

      dimension tab25s(3,10),tab25m(3,10)
      data tab25s/
     &    1000,2.00d0,    0d0,   2000,3.00d0,  10.00d0,   
     &    3000,4.00d0,   30d0, 100000,4.75d0,  52.50d0, 
     &  125000,5.00d0,  302d0, 150000,5.25d0, 615.00d0, 
     &  250000,5.50d0,  990d0, 500000,5.75d0,1615.00d0,
     & 1000000,6.25d0, 4155d0,   1d20,6.50d0,6615.00d0/
      data tab25m/
     &    1000,2.00d0,      0d0,   2000,3.00d0,  10.00d0,
     &    3000,4.00d0,     30d0, 150000,4.75d0,  52.50d0,
     &  175000,5.00d0, 427.50d0, 225000,5.25d0, 865.00d0,
     &  300000,5.50d0,1427.50d0, 600000,5.75d0, 217750d0,
     & 1200000,6.25d0,5177.50d0,   1d20,6.50d0,8177.50d0/

      data aif92/                                                               
     &            1.0525d0, 1.0840d0, 1.118d0,  1.147d0 , 1.1795d0,             
     &            1.212d0 , 1.245d0 , 1.266d0,  1.2895d0, 1.3295d0,             
     &            1.373d0 , 1.395d0 , 1.427d0,  1.4595d0, 1.5050d0,             
     &            1.564d0 , 1.5995d0, 1.668d0,2*1.6955d0, 1.7365d0/             
c maximum allowable exclusion 
c from pension exclusion computation worksheet 
      data pex/                                                                 
     &           3200.0d0,  5200.0d0,  5700.0d0,  6400.0d0,  7400.0d0,          
     &           8700.0d0,3*8500.0d0,  8600.0d0,  9100.0d0,  9500.0d0,          
     &          10100.0d0, 10800.0d0, 11800.0d0, 12300.0d0, 13100.0d0,          
     &          13600.0d0, 13800.0d0, 14400.0d0, 15000.0d0, 15900.0d0,          
     &          16100.0d0, 16500.0d0, 17300.0d0, 18500.0d0, 19900.0d0,          
     &          20700.0d0, 21500.0d0, 22600.0d0, 23600.0d0, 24000.0d0,          
     &          24500.0d0, 26100.0d0, 26300.0d0, 27100.0d0, 27800.0d0,          
     &          29000.0d0, 29200.0d0, 29400.0d0, 29900.0d0, 30600.0d0,          
     &          31100.0d0, 33100.0d0, 34300.0d0, 34300d0,   36200.d0,
     4          39500d0, 41200d0/                                
      data xmp/                                                                 
     &        10*800.0d0, 2*1000.0d0, 2*1100.0d0, 7*1200.0d0, 1750.0d0,         
     &        2*1850.0d0,   2100.0d0, 6*2400.0d0, 17*3200.0d0,
     &        las*3200.d0/                  
      dimension xmp08(2,7,2),xmp12(2,6,2),ixmp(7)
      data xmp08/
     & 100000.d0,3200.d0,125000.d0,2400.d0,150000.d0,1800.d0,      
     & 175000.d0,1200.d0,200000.d0,1200.d0,250000.d0, 600.d0,
     &     1.d20,600.d0,
     & 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,      
     & 175000.d0,2400.d0,200000.d0,1800.d0,250000.d0,1200.d0,
     &     1.d20,600.d0/

      data xmp12/
     s 100000.d0,3200.d0,125000.d0,1600.d0,150000.d0, 800.d0,
     s 175000.d0,   0.d0,200000.d0,   0.d0,    1.d20,   0.d0,
     j 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,
     j 175000.d0,1600.d0,200000.d0, 800.d0,    1.d20,   0.d0/

      data ixmp/1,2,1,2,1,1,1/
      mst = int(d(2))                                                        
      txp = d(7)                                                             
      sep = 1                                                                   
      chexp=0.d0
      penexc=0.d0
      twoear=0.d0
      capded=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
      phas92 = 100000.d0/sep                                                    
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/sep              
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c     AGI                                                                       

c Taxable refunds                                                               
      fagi = c(2)-mrh*16d-4
      agi  = fagi-d(22)
c Child and dependent care expenses                                             
c  subtraction from agi -- child care expenses                                  
      chnum=min(2,nfedcare(d))
      if(sep.eq.2) chnum=0
      chexp=0.d0
      if(in(law,1978,2002)) then 
         chexp=min(2400.d0*chnum,d(64))
      elseif(law.ge.2003) then 
         chexp=min(3000.d0*chnum,d(64))
      endif
      if(mst.eq.2) then 
         earnmin=min(d(85),d(86))
      else
         earnmin=d(85)
      endif
      chexp=min(chexp,earnmin)
      agi=max(0.d0,agi-chexp)

c Pension exclusion -- does not include IRA as d(20) for the base            
      penmax = max(0.0d0,pex(law)*d(9)-d(91))                             
c      penexc = twn(d(72)+d(20),0.d0,penmax)
c      if(mst.eq.2.and.d(9).lt.2.and.d(9).gt.0) then                       
c         subh = 0.                                                              
c         subw = penexc                                                          
c      endif                                                                     

      retinc=d(20)+d(72)
      call penalloc(d,retinc,59,pent,pens)
      call penalloc(d, d(91),65,ssit,ssis)
      if(d(205).lt.65) pent=0
      if(d(206).lt.65) pens=0
      subt= twn(pex(law)-ssit,0d0,pent)
      subs= twn(pex(law)-ssit,0d0,pens)
      penexc=subt+subs
      agi = max(0.d0,agi-penexc)
c Taxable Social Security                                                       
      if(law.ge.1985)agi = agi-c(79)
      if(law.le.1986) agi = agi+.5*max(c(36)-10000.*txp,0.0d0)             
     &                         +divexc(d,c,law)                         
      if(law.eq.1980)agi = agi-twn(d(14),0.0d0,200.*d(7))                 
      if(law.ge.1980.and.law.le.1986)agi=agi-min(c(25),50*d(7))         

c RELIEF Act (2021 Ch. 39). Assume qualifying UI. Subtract only
c benefits included in FAGI, after the 2020 federal exclusion.
      uided=0d0
      puiex=0d0
      suiex=0d0
      if(in(law,2020,2021).and.d(82).gt.0d0) then
         uilim=filing(mst,75000.,100000.,100000.,75000.)
         if(d(3).eq.2d0.or.d(105).gt.0d0) uilim=75000d0
         if(fagimd(d,c,law).le.uilim) then
            uided=max(0d0,c(78))
            agi=agi-uided
c splitagi allocates gross UI, including federally excluded UI.
c Remove it from both spouses before the two-income subtraction.
            suiex=d(82)/2d0
            if(uisplit) suiex=d(180)
            puiex=d(82)-suiex
         endif
      endif

c two-income married couple subtraction
      if(law.ge.1982.and.law.le.1986)agi = agi+c(32)                       
      if (mst.eq.2.and.c(2).gt.0.d0) then                                  
        twoear = 0.                                                             
        call splitagi(c(2)-uided,puiex,suiex,d,c,agih,agiw)
        subtr = d(22) + penexc + chexp + c(79)                          
        twoh = max(0.0d0,agih - .5*subtr)                                       
        twow = max(0.0d0,agiw - .5*subtr)         
        if(d(9).eq.1.and.penexc.gt.0)then                                    
          twoh = max(0.0d0,agih - .5*(d(22)+chexp+c(79))-subt)          
          twow = max(0.0d0,agiw - .5*(d(22)+chexp+c(79))-subs)          
        endif                                                                   
        if(law.ge.1992.and.agih*agiw.gt.0) then                                 
         if(law.le.1994)then                                                    
           if(fagi.le.150000.) twoear = 1200.                              
           if(fagi.gt.150000.) twoear = 1000.                              
           twoear = min(twoear,min(twoh,twow))                                  
         else if(law.ge.1995) then                                              
           twoear = 1200.                                                       
           if(law.eq.1998)  twoear = 1154.                                      
           twoear = min(twoear,min(twoh,twow))
         endif                                                                  
        endif                                                                   
        agi = max(0.0d0,agi-twoear)
      endif
      if(law.ge.1984) agi = agi-xjobs(d,law)
c 1985 is correct; not 1984:controller ask some to withhold until law           
c          is passed on ssagi & whether or not taxable                          
c capital gains stuff:discontinued in 1992                                      
      if(law.ge.1987.and.law.le.1990.and.c(5).gt.0)                        
     &  agi = agi-(.4*c(5))                                                
      if(law.eq.1991.and.c(5).gt.0)then                                    
        if(mst.eq.2) then                                                       
           astep = min(.3*c(5),15000.0d0)                                  
           bstep =max((fagi-c(5))-100000.,0.0d0)*.5                   
        else                                                                    
           astep = min(.3*c(5),7500.0d0)                                   
           bstep = max((fagi-c(5))-50000.,0.0d0)*.5                   
        endif                                                                   
        capded = max(astep-bstep,0.0d0)                                         
        agi = agi-capded                                                        
      endif                    
c Standard Deduction                                                            
      txpded = txp                                                              
c A dependent taxpayer also gets a single standard deduction.
      if(law.ge.2017) txpded=max(1d0,txp)
      if(mst.eq.4.or.mst.eq.7) txpded = txpded+1                                
      if(law.le.1978) then                                                      
        stded = min(txpded*500.,.1*max(0.0d0,agi))                              
      else if(law.ge.1979.and.law.le.1986) then                                 
        stded = min(txpded*1500.,.13*max(0.0d0,agi))                            
      else if(law.ge.1987.and.law.le.1989) then                                 
        stded = twn(.15*agi,txpded*1000.d0,txpded*2000.d0)                      
        stded = stded+(d(9)+d(10))*800.                                   
      else if(law.ge.1990.and.law.le.2017) then                                 
        stded = twn(.15*agi,txpded*1500.d0,txpded*2000.d0)                      
      else if(law.eq.2018) then                                                 
          stded = twn(.15*agi,txpded*1500.d0,txpded*2250.d0)                    
      else if(law.ge.2019) then
        if(mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5) then                   
          stded = twn(.15*agi,stdm(1,law),stdm(2,law))
        else                                                                    
          stded = twn(.15*agi,stds(1,law),stds(2,law))  
        endif                                                                   
      endif                   
c Itemized Deductions                                                           
      xitded = 0.           
      if(law.le.1990) then                                                 
         xitded = max(c(30)-d(50),c(3))                             
      elseif(in(law,1991,2017)) then
         xitded = max(c(30)-d(50),c(3))                             
         if(agi.gt.phas92.and.c(30).gt.0)                                  
     &  xitded=max(0.d0,c(24)-d(50)*c(24)/c(30))              
      else if(law.ge.2018) then 
         if(c(26).gt.0d0.and.c(30).gt.0d0) then
            cap=10000.d0
            capsalt=min(cap,d(50)+d(51))
            capptax=min(cap,d(51))
            xitded=max(0.d0,c(30)-capsalt)+capptax
         endif
      endif

c Itemized deduction phaseout
      if(law.ge.2025) then
         xitdedpo=.075d0*max(0d0,c(2)-200000d0/sep)
      else
         xitdedpo=0d0
      endif                                                                     
      deduc = max(c(26)*xitded-xitdedpo,stded)                                                 

c Exemptions amount                                                             
      exemp = 0.    
      nexmp=int(d(7)+d(8))
      blage = (d(9)+d(10))*1000                                         
      i=ixmp(mst)
      if(law.le.1989) then 
         exemp = c(68)*xmp(law)                                
      elseif(law.ge.1990.and.law.le.2007) then                                                       
        exemp = blage+nexmp*xmp(law)                               
      elseif(law.ge.2008.and.law.le.2011) then 
        exemp=nexmp*tablki(xmp08(1,1,i),7,fagi,d)+blage
      elseif(law.ge.2012) then
        do ii=243,252
           if(d(ii).ge.65.d0) nexmp=nexmp+1
        enddo
        exemp=nexmp*exmd(xmp12(1,1,i),d,c,law)+blage
      endif
      if(d(105).gt.0) exemp=0.d0
      taxinc = max(0.0d0,agi-deduc-exemp)
c Tax calculation
      if(law.le.1991) then                                                      
          call look(tab,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1992.and.law.le.1994) then                                 
          do 109 i=1,5                                                          
          do 108 j=1,2                                                          
          tab92(j,i) = tb92(j,i)                                                
108       continue                                                              
109       continue                                                              
          if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) tab92(1,4) = 100000.             
          call look(tab92,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                
      else if(law.ge.1995.and.law.le.2007) then                                 
          do 111 i=1,2                                                          
          do 110 j=1,4                                                          
          tab9507(i,j) = tab95(i,j)                                             
110       continue                                                              
111       continue                                                              
          if(law.eq.1998) tab9507(2,4) = 4.875                                  
          if(law.ge.1999.and.law.le.2000) tab9507(2,4) = 4.85                   
          if(law.eq.2001) tab9507(2,4) = 4.8                                    
          if(law.ge.2002.and.law.le.2007) tab9507(2,4) = 4.75                   
          call look(tab9507,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)              
      else if(law.ge.2008.and.law.le.2011) then                                 
          do 113 i=1,8                                                          
          do 112 j=1,2                                                          
            tab08(j,i) = tbase8(j,i)                                            
112       continue                                                              
113       continue                                                              
          if(mst.eq.1.or.sep.eq.2.or.d(105).gt.0) then                       
            tab08(1,4) = 1.5e5                                                  
            tab08(1,5) = 3.e5                                                   
          endif                                                                 
          call look(tab08,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
      else if(in(law,2012,2024)) then                                                 
          do 115 i=1,8                                                          
          do 114 j=1,2                                                          
            tab12(j,i) = tbas12(j,i)                                            
114       continue                                                              
115       continue                                                              
          if(mst.eq.1.or.sep.eq.2.or.d(105).gt.0) then                       
            tab12(1,4) = 1.e5                                                   
            tab12(1,5) = 1.25e5                                                 
            tab12(1,6) = 1.5e5                                                  
            tab12(1,7) = 2.5e5                                                  
          endif                                                                 
          call look(tab12,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2025) then
c          m12=d(7) 
c          call look(tab25(1,1,m12),taxinc,10,n,statax,1d0,0d0,rt,d)
          if(mst.eq.2.or.mst.eq.4) then 
             call tminus(tab25m,10,taxinc,statax,rt)
          else
             call tminus(tab25s,10,taxinc,statax,rt)
          endif
c Tax-General 10-105(a)(3): 2% of IRC 1222(11) net capital gain
          if(c(2).gt.350000) statax=statax+.02d0*max(0d0,
     &       min(d(70)+d(18),d(70)+d(18)+d(68)))
      endif                    

                                                    
      taxbc = statax

c Credits
      earncr=0d0
      eicref=0d0
      eicno=0d0
      ptcr=0d0
      if(law.ge.2017) then
         sub=d(22)+penexc+chexp+uided
         call mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
         earncr=eicno+eicref
      elseif(law.ge.1987) then
         eicno=.5d0*c(59)
         if(law.ge.2009.or.(law.ge.1998.and.d(8).gt.0d0))
     &      eicref=eicr(law)*c(59)
      endif

c Maryland child tax credit worksheet (21c)
      if(law.ge.2023.and.c(2).lt.15000d0) then 
         ctc=500d0*d(210)
      else
         ctc=0d0
      endif
      refcr=eicref+ctc
c Non-refundable Credit for Child and Dependent Care Expenses                   
      chr = 0.
      if(law.eq.2000) then                                                      
       chr =.001*max(0.0d0,                                                     
     &   (250.-max((fagi-30000.d0/sep)/(40.d0/sep),0.0d0)))                
      elseif(law.ge.2001.and.law.le.2018) then                                  
       chr =.001*max(0.0d0,                                                    
     &(3250.-max((c(2)-41000.d0/sep)/(1000.d0/(325*sep)),0.0d0)))          
      elseif(law.ge.2019) then                                                  
         if(mst.eq.2) then                                                       
            steps=stepmd(d,c,law,50000d0,3000d0)
            chr=. 32d0*max(0.d0,1.d0-.01*steps)
            fagim=75000.d0
            if(law.eq.2021) then
               if(fagimd(d,c,law).gt.149050d0) chr=0.d0
               fagim=78150.d0
            endif
         else
            steps=stepmd(d,c,law,30000d0,2000d0)
            chr=.32d0*max(0.d0,1.d0-.01*steps)    
            fagim=50000.d0
            if(law.eq.2021) then
               if(fagimd(d,c,law).gt.95900d0) chr=0.d0
               fagim=52100.d0 
            endif
         endif                                                                   
      endif
      chcr = chr*min(c(53),max(0.0d0,c(52)-d(34)))
      if(law.eq.2021) then
c        US CDCC is fully refundable only in 2021
         chcr = chr*c(53)
      else
         chcr = chr*min(c(53),max(0.0d0,c(52)-d(34)))
      endif


c Senior Tax Credit 2022+
      eldcr=0.d0
      if(d(9).gt.0.and.law.ge.2022) then
        if(mst.eq.2) then 
           if(d(9).ge.2.) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
           elseif(d(9).eq.1) then
              if(fagimd(d,c,law).le.150000d0) eldcr=1000.d0
           endif
        elseif(mst.eq.4) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
        else
           if(fagimd(d,c,law).le.100000d0) eldcr=1000.d0
        endif
      statax=max(0d0,statax-eldcr)
      endif

c Refundable part of child care credit
      chref = 0.d0                                                              
      if(law.ge.2019) then                                                      
        if(fagimd(d,c,law).le.fagim) chref = max(0.d0,chcr - taxbc)
      endif               

c The 2019-return RELIEF payment is calculated in priorrebate.
      rebate=0d0
c 21B (2021 booklet p. 24) refunds only the excess. The 2021
c federal credit is refundable, but adding all of chcr again
c here would pay it twice on a return exempt under 10-809.
      credno=min(taxbc,eldcr+eicno+ptcr+chcr)
      credref=eicref+chref
      credit=credno+credref
      statax=taxbc-credno-credref-rebate
      if(int(extnd(30)).eq.121) write(*,md21)
      return                                                                    
      end                                                                       
      subroutine mdtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call mdtax77(d,c,statax,law)
      else
         call mdtax22(d,c,statax,law)
      endif
      return
      end

      subroutine mdtax22(d,c,statax,law)                                 
c 2024 rates from https://learn.valur.com/maryland-income-tax/
c 2024 chcr seems off see https://www.marylandtaxes.gov/tax-credits.php
c no source for 2024 stdm,pex just guessed
      implicit double precision (A-H,O-Z)  
      parameter(last=2025,las=1)
      common/mrhc/mrh                                    
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ptcr,amt,fedtax,
     &rcred,refcr,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      common/xcom/x(55)
      dimension d(255),c(255)                                           
      dimension stds(2,2022:last),stdm(2,2022:last)                                      
      dimension tab25(2,10,2)
      dimension pex(2022:last)
      integer sep
      logical in
      dimension chra(2,2022:last)
      namelist/md21/xitdedpo,stded,deduc,c30,d50,cgtax,
     & earncr,subt,subs,penexc,statax,taxbc,credno,credref,
     & chref,eicref,eicno,eiclocal,taxlocal,pent,pens,ptcr

c Form 502CR Part B: no credit for federal AGI above these.
      data chra/
     2 102600,159500, 103650,161100, 109300,169900,
     5 112100,174300/

c guessed at std[sm] for 2025                       
      data stds/
     2  1600,2400,  1700,2550,  1800,2700, 3350,3350/
      data stdm/                                                                
     2  3200,4850,  3450,5150, 3650,5450, 6700,6700/
c Rates for 2022-2024                                                               
      dimension tbam(2,8),tbas(2,8)
      data tbam/                                                              
     &        1000d0, 2.00d0 ,  2000d0, 3.0d0 ,   3000d0, 4.00d0 ,             
     &      150000d0, 4.75d0, 175000d0, 5.0d0  ,225000d0, 5.25d0,             
     &            3.e5, 5.50d0,    1.e20, 5.75d0/                               
      data tbas/                                                              
     &          1000d0, 2.00d0 ,  2000d0, 3.0d0,   3000d0, 4.00d0 ,             
     &        100000d0, 4.75d0, 125000d0, 5.0d0, 150000d0, 5.25d0,
     &        250000d0, 5.5d0,      1d20, 5.75d0/             

      data tab25/
     s    1000,2.00d0,    2000,3.00d0,    3000,4.00d0, 100000,4.75d0,
     &  125000,5.00d0,  150000,5.25d0, 250000,5.50d0, 500000,5.75d0,
     & 1000000,6.25d0,    1d20,6.50d0,
     m    1000,2.00d0,    2000,3.00d0,   3000,4.00d0, 150000,4.75d0,
     &  175000,5.00d0,  225000,5.25d0, 300000,5.50d0, 600000,5.75d0,
     & 1200000,6.25d0,    1d20,6.50/

      dimension tab25s(3,10),tab25m(3,10)
      data tab25s/
     &    1000,2.00d0,    0d0,   2000,3.00d0,  10.00d0,   
     &    3000,4.00d0,   30d0, 100000,4.75d0,  52.50d0, 
     &  125000,5.00d0,  302d0, 150000,5.25d0, 615.00d0, 
     &  250000,5.50d0,  990d0, 500000,5.75d0,1615.00d0,
     & 1000000,6.25d0, 4155d0,   1d20,6.50d0,6615.00d0/
      data tab25m/
     &    1000,2.00d0,      0d0,   2000,3.00d0,  10.00d0,
     &    3000,4.00d0,     30d0, 150000,4.75d0,  52.50d0,
     &  175000,5.00d0, 427.50d0, 225000,5.25d0, 865.00d0,
     &  300000,5.50d0,1427.50d0, 600000,5.75d0,2177.50d0,
     & 1200000,6.25d0,5177.50d0,   1d20,6.50d0,8177.50d0/

c maximum allowable exclusion 
c from pension exclusion computation worksheet 
      data pex/                                                                 
     2  34300d0,   36200.d0,  39500d0, 41200d0/                                

      dimension xmp12(2,6,2),ixmp(7)

      data xmp12/
     s 100000.d0,3200.d0,125000.d0,1600.d0,150000.d0, 800.d0,
     s 175000.d0,   0.d0,200000.d0,   0.d0,    1.d20,   0.d0,
     j 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,
     j 175000.d0,1600.d0,200000.d0, 800.d0,    1.d20,   0.d0/

      data ixmp/1,2,1,2,1,1,1/

c     Worksheet 21b in Resident booklet
      dimension chcra(2,2022:last)
      data chcra/
     2 55750,83650, 56300,84500, 59400,89100, 60900,91400/

      mst = int(d(2))                                                        
      txp = d(7)                                                             
      sep = 1                                                                   
      chexp=0.d0
      penexc=0.d0
      twoear=0.d0
      capded=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       

c Taxable refunds                                                               
      fagi = c(2)
      agi  = fagi-d(22)
       
c Child and dependent care expenses                                             
c  subtraction from agi -- child care expenses                                  
      chnum=min(2,numlt(13,d))
      if(sep.eq.2) chnum=0
      chexp=min(3000.d0*chnum,d(64))
      if(mst.eq.2) then 
         earnmin=min(d(85),d(86))
      else
         earnmin=d(85)
      endif
      chexp=min(chexp,earnmin)
      agi=max(0.d0,agi-chexp)

c Pension exclusion - unsure about age limit
      retinc=d(20)+d(72)                               
      call penalloc(d,retinc,65,pent,pens)
      if(d(205).lt.65) pent=0
      if(d(206).lt.65) pens=0
      call penalloc(d, d(91),55,ssit,ssis)
      subt= twn(pex(law)-ssit,0d0,pent)
      subs= twn(pex(law)-ssis,0d0,pens)
      penexc=subt+subs
      agi = max(0.d0,agi-penexc)

c Taxable Social Security                                                       
      agi = agi-c(79)

c two-income married couple subraction                                          
      if (mst.eq.2.and.c(2).gt.0.d0) then                                  
         twoear = 0.                                                             
         call splitagi(agi,0d0,0d0,d,c,agih,agiw)
         subtr = d(22) + penexc + chexp + c(79)                          
         twoh = max(0.0d0,agih - .5*subtr)                                       
         twow = max(0.0d0,agiw - .5*subtr)                                       
         if(d(9).eq.1.and.penexc.gt.0)then                                    
            twoh = max(0.0d0,agih - .5*(d(22)+chexp+c(79))-subt)          
            twow = max(0.0d0,agiw - .5*(d(22)+chexp+c(79))-subs)          
         endif 
         twoear=min(1200d0,max(0d0,min(twoh,twow)))
c        cinc=d(12)+d(14)+max(0d0,d(17))+max(0d0,d(213))+c(79)
c        cinc=cinc+max(0d0,c(6))
c        twoh=d(85)+d(211)+d(212)+.5*cinc+x(35)
c        twow=d(86)+d(214)+d(215)+.5*cinc+x(36)
c        if(twoh*twow.gt.0) then                                 
c           twoear = min(1200d0,twoh,twow)
c        endif
        agi = max(0.0d0,agi-twoear)
      endif
      agi = agi-xjobs(d,law)

c 1985 is correct; not 1984:controller ask some to withhold until law           
c          is passed on ssagi & whether or not taxable                          
c capital gains stuff:discontinued in 1992                                      
c      astep = min(.3*c(5),7500.0d0)                                   
c      bstep = max((fagi-c(5))-50000.,0.0d0)*.5                   
c      capded = max(astep-bstep,0.0d0)                                         
      agi = agi-capded                                                        
      agi=fagi-d(22)-chexp-penexc-c(79)-twoear-xjobs(d,law)-capded

c Standard Deduction                                                            
      txpded = txp                                                              
      if(mst.eq.4.or.mst.eq.7) txpded = txpded+1                                
      if(mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5) then                   
         stded = twn(.15*agi,stdm(1,law),stdm(2,law))
      else                                                                    
         stded = twn(.15*agi,stds(1,law),stds(2,law))                          
      endif                                                                   

c Itemized deduction phaseout
      if(law.le.2024) then
         xitdedpo=0d0
      else
         xitdedpo=.075d0*max(0d0,c(2)-200000d0/sep)
      endif                                                                     

c Itemized Deductions
      c30=c(30)
      d50=d(50)                                                           
      if(c(26).gt.0) then 
         xitded = max(0d0,c30-c(201)-xitdedpo)    
      else
         xitded=0
      endif
      deduc = max(xitded,stded)                                                 

c Exemptions amount                                                             
      exemp = 0.    
      nexmp=int(d(7)+d(8))                            
      blage = (d(9)+d(10))*1000                                         
      i=ixmp(mst)
      do ii=243,245
          if(d(ii).ge.65.d0) nexmp=nexmp+1
      enddo
      exemp=nexmp*exmd(xmp12(1,1,i),d,c,law)+blage
      if(d(105).gt.0) exemp=0.d0
      taxinc = max(0.0d0,agi-deduc-exemp)

c Tax calculation
      cgtax=0d0
      if(law.le.2024) then 
         if(mst.eq.2.or.mst.eq.4.or.mst.eq.5) then 
           call look(tbam,taxinc,8,n,taxbc,1d0,0d0,rt,d)
         else
            call look(tbas,taxinc,8,n,taxbc,1d0,0d0,rt,d)
         endif                
      else if(law.ge.2025) then
          if(mst.eq.2.or.mst.eq.4) then 
             call tminus(tab25m,10,taxinc,taxbc,rt)
          else
             call tminus(tab25s,10,taxinc,taxbc,rt)
          endif
c 2% Capital Gains Surtax, Tax-General 10-105(a)(3) and (4): 2% of
c the "net capital gain, as defined and determined under the Internal
c Revenue Code" in Maryland AGI when federal AGI exceeds $350,000.
c IRC 1222(11): net long-term gain over net short-term loss, so a
c net short-term gain is not in the base (Technical Bulletin 58).
          if(fagimd(d,c,law).gt.350000d0) cgtax=.02d0*max(0d0,
     &       min(d(70)+d(18),d(70)+d(18)+d(68)))
          taxbc=taxbc+cgtax
      endif               

                                         
c Credits

c Non-refundable Credit for Child and Dependent Care Expenses
c Dependent filers have d(7)=0 and use the single column.
      m=max(1,int(d(7)))
      if(fagimd(d,c,law).le.chra(m,law)) then
         if(mst.eq.2) then                                                       
            steps=stepmd(d,c,law,50000d0,3000d0)
            chr=. 32d0*max(0.d0,1.d0-.01*steps)
         else
            steps=stepmd(d,c,law,30000d0,2000d0)
            chr=.32d0*max(0.d0,1.d0-.01*steps)    
         endif                                                                   
         chcr = chr*min(c(53),max(0.0d0,c(52)-d(34)))
      else
         chcr=0
      endif

c Senior Tax Credit 2022+
      eldcr=0.d0
      if(d(9).gt.0.and.law.ge.2022) then
        if(mst.eq.2) then 
           if(d(9).ge.2.) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
           elseif(d(9).eq.1) then
              if(fagimd(d,c,law).le.150000d0) eldcr=1000.d0
           endif
        elseif(mst.eq.4) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
        else
           if(fagimd(d,c,law).le.100000d0) eldcr=1000.d0
        endif
      endif

      sub=d(22)+penexc+chexp
      call mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
      earncr=eicno+eicref

c Refundable Credits

c Worksheet 21C.
      ctc=0d0
      if(law.ge.2025) then
         steps=stepmd(d,c,law,15000d0,1000d0)
         ctc=d(210)*max(0d0,500d0-50d0*steps)
      elseif(law.ge.2023.and.fagimd(d,c,law).le.15000d0) then
         ctc=d(210)*500d0
      endif

c Refundable part of child care credit
      if(fagimd(d,c,law).le.chcra(m,law)) then
         chref=max(0.d0,chcr-taxbc)
      else
         chref=0
      endif
      credno=min(taxbc,chcr+ptcr+eldcr+eicno)
      credref=eicref+chref+ctc
      credit=credno+credref
      statax=taxbc-credit

c Local tax
      if(.false.) then
         eiclocal=0
         if(law.le.1999) then 
            taxlocal=.5*taxbc
         elseif(law.le.2005) then 
            taxlocal=.0248*taxinc
            eiclocal=.0248*c(59)
         else
            taxlocal=.032*taxinc
            eiclocal=.032*c(59)
         endif
      else
         taxlocal=0
         eiclocal=0
      endif
      taxlocal=taxlocal-eiclocal
      statax=statax+taxlocal
      rebate=0.d0
      if(int(extnd(30)).eq.121) write(*,md21)
      return                                                                    
      end                                                                       
