c  ALABAMA
c  State 1
c  Updated through 2016
      subroutine altax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
c     common/opts/intnet
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension tab(2,4),tab82(2,3)
c     tab arrays hold data on tax increments and rates
      dimension data(255), comnew(255)
      data tab /1000.0d0,1.5d0,3000.0d0,3.0d0,5000.0d0,4.5d0,
     & 1.e20,5.0d0/
      data tab82/500.0d0, 2.0d0, 3000.0d0, 4.0d0, 1.e20, 5.0d0/
      rt=0.
      mst = data(2)
      ided = data(4)
c AGI
c no dividend exclusion
c Unemployment income is exempt from state taxes
c state tax refund is not taxable
      agi=comnew(2)+divexc(data,comnew,law)-comnew(78)-data(22)
      if(law.eq.2011.or.law.eq.2012) then
         if(data(43).le.14204.) then
           agi = agi + .5751*(data(43)+data(44))
          else
	   agi = agi + .5*(data(43)+data(44)) + 1067
	  endif
      else
         agi = agi + .5*(data(43)+data(44))
      endif
c The Capital Gains are treated similar to Federal Taxes,
c except that all gains are taxable and all losses are deduct. in the year incurred
c      agi=agi+(max(0.0d0,comnew(5))-max(0.0d0,comnew(6)))
      if(comnew(6).lt.0) agi = agi + abs(comnew(6))
      if(law.le.1981) then
        alimon=data(23)+data(62)
        agi=agi-alimon
        agi=agi+comnew(12)+comnew(14)
      endif
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)
c All social security income is exempt from state taxes
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.ge.1987) agi=agi-data(26)
      if(law.le.1981) then
        stded=twn(.1*agi,0.0d0,data(7)*1000.)
      else if(law.ge.1982.and.law.le.2006) then
        stded=twn(.2*agi,0.0d0,data(7)*2000.)
      else if(law.ge.2007) then
c New Standard Deduction since 2007
        stded = 2000.*data(7)
        if(mst.eq.1) then
           if(agi.ge.20500.and.agi.lt.30000.)
     &	   stded=2500-(agi-20000)*.052631578
           if(agi.lt.20500) stded = 2500.
        else if(mst.eq.4.or.mst.eq.7) then
           if(agi.gt.20500.and.agi.lt.30000.)
     &	   stded=4700-(agi-20000)*.284210526
           if(agi.lt.20500) stded = 4700.
        else
           if(agi.ge.20500/data(3).and.agi.lt.30000/data(3))
     &        stded = 7500./data(3) - (agi-20500/data(3))*.368421052
           if(agi.lt.20500) stded = 7500./data(3)
	endif
      endif
c XITDED
      ag=max(0.0d0,agi)
      if(law.le.1982) then
        xitded = data(56)+data(57)+comnew(23)+data(61)
     &  +max(0.0d0,data(63)-.02*ag)+data(66)
      else
        xitded = data(56)+data(57)+comnew(23)+max(0.0d0,data(61)-.1*ag)
     &  +max(0.0d0,data(63)-.02*ag)+data(66)
      endif
      if(law.le.1991) then
         xitded=xitded+max(0.0d0,max(0.0d0,data(48)-.01*ag)+
     &       data(49)+min(150.0d0,data(47))-.03*ag)
      else if(law.ge.1992) then
         xitded=xitded+max(0.0d0,data(49)-.04*ag)
      endif
      if(law.ge.1982) xitded=xitded+socsec(data,law)+data(51)+data(54)
      if(law.le.1981)xitded=xitded-max(0.0d0,comnew(23)-ag*.15)
c   accounts for deduction of fed inc tax
c   tax based on withholding; don't count for credits
c      if(law.le.1999)fedtax=max(comnew(52)-comnew(58),0.0d0)
      if(law.le.1999)fedtax=max(comnew(1),0.0d0)
      if(law.ge.2000.and.law.le.2008)fedtax =
     & max(comnew(52)+comnew(70)-comnew(58),0.0d0)
c 2009+ Federal Income Tax deduction worksheet
      if(law.ge.2009) fedtax =
     &max(0.0d0,comnew(154)-comnew(94)-comnew(59)-comnew(93)-comnew(92))
      deduc=max(stded,xitded)+fedtax
c     EXEMPTIONS
      if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        exemp=3000.
      else
        exemp=1500.
      endif
c Dependent Exemptions
      if(law.le.2006) exemp=exemp+300*data(8)
      if(law.ge.2007) then
        if(agi.le.20000) exemp=exemp+1000*data(8)
        if(agi.gt.20000.and.agi.le.100000) exemp=exemp+500*data(8)
        if(agi.gt.100000) exemp=exemp+300*data(8)
      endif
      taxinc=max(0.0d0,agi-deduc-exemp)
      if(law.le.1981) then
        call look(tab, taxinc,4,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.ge.1982) then
        taxy = taxinc/data(7)
	call look(tab82,taxy,3,n,stat,1.0d00, 0.0d0,rt,data)
        statax = stat*data(7)
      endif
c deduction for solar energy credit; non-refundable
      solcrd=0.
      if(law.ge.1981.and.law.le.1986)solcrd=data(38)
      statax=max(0.0d0,statax-solcrd)
      credit = solcrd
      return
      end
c   ALASKA
c   State 2
c
c
c
c   EAC revised Summer 1994
c
c     tax abolished for 1979 on
c     maximum tax on earned income not included
c     alternative tax on captial gains not included
c     aktab (x,1) for single people
c     aktab (x,2) for married filing jointly, surviving spouses
c     aktab (x,3) for heads of household
c
      subroutine aktax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension data(255),comnew(255)
      dimension aktab1(2,25),aktab2(2,25),aktab3(2,25),cred(1977:1988)
      data aktab1 /      2000.0d0, 3.0d0,  4000.0d0, 3.5d0,
     &  6000.0d0, 4.0d0,  8000.0d0, 5.0d0, 10000.0d0, 2.5d0,
     & 12000.0d0, 6.0d0, 14000.0d0, 7.0d0, 16000.0d0, 7.5d0,
     & 18000.0d0, 8.0d0, 20000.0d0, 8.5d0, 22000.0d0, 9.0d0,
     & 26000.0d0, 9.5d0, 32000.0d0,10.0d0, 38000.0d0,10.5d0,
     & 44000.0d0,11.0d0, 50000.0d0,11.5d0, 60000.0d0,12.0d0,
     & 70000.0d0,12.5d0, 80000.0d0,13.0d0, 90000.0d0,13.5d0,
     &100000.0d0,14.0d0,150000.0d0,14.0d0, 1.e20, 14.5d0,
     &      0.0d0,  0.0d0,       0.0d0,  0.0d0 /
      data aktab2/
     &   4000.0d0, 3.0d0,  8000.0d0, 3.5d0, 12000.0d0, 4.0d0,
     &  16000.0d0, 5.0d0, 20000.0d0, 5.5d0, 24000.0d0, 6.0d0,
     &  28000.0d0, 7.0d0, 32000.0d0, 7.5d0, 36000.0d0, 8.0d0,
     &  40000.0d0, 8.5d0, 44000.0d0, 9.0d0, 52000.0d0, 9.5d0,
     &  64000.0d0,10.0d0, 76000.0d0,10.5d0, 88000.0d0,11.0d0,
     & 100000.0d0,11.5d0,120000.0d0,12.0d0,140000.0d0,12.5d0,
     & 160000.0d0,13.0d0,180000.0d0,13.5d0,200000.0d0,14.0d0,
     & 300000.0d0,14.0d0,1.e20, 14.5d0,0.0d0,0.0d0,0.0d0,0.0d0 /
      data aktab3 /
     &    2000.0d0, 3.0d0,   4000.0d0, 3.5d0,  6000.0d0, 4.0d0,
     &    8000.0d0, 4.5d0,  10000.0d0, 5.0d0, 12000.0d0, 5.5d0,
     &   14000.0d0, 6.0d0,  16000.0d0, 6.5d0, 18000.0d0, 7.0d0,
     &   20000.0d0, 7.0d0,  22000.0d0, 7.5d0, 24000.0d0, 8.0d0,
     &   28000.0d0, 8.5d0,  32000.0d0, 9.0d0, 38000.0d0, 9.5d0,
     &   44000.0d0, 10.0d0, 50000.0d0,10.5d0, 60000.0d0,11.0d0,
     &   70000.0d0, 11.5d0, 80000.0d0,12.0d0, 90000.0d0,12.5d0,
     &  100000.0d0, 13.0d0,150000.0d0,13.5d0,200000.0d0,14.0d0,
     &  1.e20, 14.5d0 /
      data cred/0.0d0,100.0d0,200.0d0,300.0d0,8*0.0d0/
      statax=0.
      rt=0.
      mst = data(2)
c Personal income tax repealed in 1980 after the oil boom.
      if(law.gt.1979)return
      agi = comnew (2)
c 1978 0 bracket used instead of 1974
      stded=2200.
      m = 1
      if(mst.eq.2.or.mst.eq.5) then
        stded=3200.
        m = 2
      endif
      if(mst.eq.3.or.mst.eq.6) stded=1600.
      if(mst.eq.7.or.mst.eq.4) m = 3
      deduc=stded
      taxinc = agi - deduc
      if (m.eq.1)
     &call look(aktab1,taxinc, 23,n, statax,1.0d00,0.0d0,rt,data)
      if (m.eq.2)
     &call look(aktab2,taxinc, 23,n, statax,1.0d00,0.0d0,rt,data)
      if (m.eq.3)
     &call look(aktab3,taxinc, 25,n, statax,1.0d00,0.0d0,rt,data)
c   minimum tax
      statax=statax+.16*.15*data(81)
      txcred=cred(law)
      if(mst.eq.2)  txcred=txcred*2.
      credit=min(50.0d0,data(35))
      statax=max(0.0d0,statax-credit-txcred)
c1     format(1x,10f8.0)
      return
      end
c     ARIZONA
c     State 3
c    Updated through 2016
      subroutine  aztax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension data(255),comnew(255),tab(2,7),proptb(2,22),pr90tb(2,22)
      dimension t9093s(2,5) , t9093h(2,5)
      dimension tab94s(2,5) , tab94h(2,5)
      dimension tab95s(2,5) , tab95h(2,5)
      dimension tab97s(2,5) , tab97h(2,5)
      dimension tab98s(2,5) , tab98h(2,5)
      dimension tab99s(2,5) , tab99h(2,5)
      dimension tab06s(2,5) , tab06h(2,5)
      dimension tab07s(2,5) , tab07h(2,5)
      dimension ex(1995:2016),fag98m(4),fag98h(5)
      dimension aif(1977:2016),rtab(1977:1994),rfrac(1977:1994)
      dimension brkif(1977:1994), ptab(2,22),std(1990:2016)
      dimension aif92(1992:2012),aif13(2013:2017),aif15(2015:2016)
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/
      data aif15/1.0163d0,1.01785d0/
      data aif92/
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,  1.212d0,
     &  1.245d0 , 1.266d0 , 1.2895d0, 1.3295d0, 1.373d0 ,  1.395d0,
     &  1.427d0 , 1.4595d0, 1.505d0 , 1.564d0 , 1.5995d0,  1.668d0,
     &2*1.6955d0, 1.7365d0/
      data proptb /  1750.0d0, 225.0d0, 1850.0d0, 215.0d0, 1950.0d0,
     &      206.0d0, 2050.0d0, 250.0d0, 2150.0d0, 185.0d0, 2250.0d0,
     &      175.0d0, 2350.0d0, 165.0d0, 2450.0d0, 155.0d0, 2550.0d0,
     &      145.0d0, 2650.0d0, 135.0d0, 2750.0d0, 125.0d0, 2850.0d0,
     &      115.0d0, 2950.0d0, 105.0d0, 3050.0d0,  95.0d0, 3150.0d0,
     &       86.0d0, 3250.0d0,  75.0d0, 3350.0d0,  65.0d0, 3450.0d0,
     &       55.0d0, 3550.0d0,  45.0d0, 3650.0d0,  35.0d0, 3750.0d0,
     &       25.0d0, 1.e20,   0.0d0/
      data pr90tb /  
     &0.d0,502.d0,0.d0,479.d0,0.d0,457.d0,0.d0,435.d0,0.d0,412.d0,
     &0.d0,390.d0,0.d0,368.d0,0.d0,345.d0,0.d0,323.d0,0.d0,301.d0,
     &0.d0,279.d0,0.d0,256.d0,0.d0,234.d0,0.d0,212.d0,0.d0,189.d0,
     &0.d0,167.d0,0.d0,145.d0,0.d0,123.d0,0.d0,100.d0,0.d0, 78.d0,
     &0.d0, 56.d0,0.d0,  0.d0/
      data ptab/
     &1750.d0,0.d0,1850.d0,0.d0,1950.d0,0.d0,2050.d0,0.d0,2150.d0,0.d0,
     &2250.d0,0.d0,2350.d0,0.d0,2450.d0,0.d0,2550.d0,0.d0,2650.d0,0.d0,
     &2750.d0,0.d0,2850.d0,0.d0,2950.d0,0.d0,3050.d0,0.d0,3150.d0,0.d0,
     &3250.d0,0.d0,3350.d0,0.d0,3450.d0,0.d0,3550.d0,0.d0,3650.d0,0.d0,
     &3750.d0,0.d0,  1.e20,0.d0/
      data tab/ 1000.0d0,  2.0d0, 2000.0d0,  3.0d0, 3000.0d0, 4.0d0,
     &          4000.0d0,  5.0d0, 5000.0d0,  6.0d0, 6000.0d0, 7.0d0,
     &          1.e20,  8.0d0/
      data t9093s/      10000.0d0,   3.8d0, 25000.0d0,   4.40d0,
     &                  50000.0d0, 5.250d0,150000.0d0,   6.50d0,
     &                  1.e20,    7.0d0/
      data t9093h/      20000.0d0,   3.80d0, 50000.0d0,   4.40d0,
     & 100000.0d0,   5.250d0, 300000.0d0,  6.50d0,  1.e20,7.0d0/
      data tab94s/      10000.0d0,  3.250d0, 25000.0d0,   4.0d0,
     & 50000.0d0, 5.050d0,150000.0d0, 6.40d0, 1.e20, 6.90d0/
      data tab94h/      20000.0d0,  3.250d0, 50000.0d0,   4.0d0,
     & 100000.0d0, 5.050d0, 300000.0d0, 6.40d0, 1.e20, 6.90d0/
      data tab95s/      10000.0d0,  3.0d0, 25000.0d0,  3.50d0,
     & 50000.0d0, 4.20d0, 150000.0d0, 5.20d0, 1.e20, 5.60d0/
      data tab95h/      20000.0d0,  3.0d0, 50000.0d0,  3.50d0,
     & 100000.0d0, 4.20d0, 300000.0d0, 5.20d0, 1.e20, 5.60d0/
      data tab97s/         10000.0d0,  2.90d0, 25000.0d0,  3.30d0,
     & 50000.0d0, 3.90d0, 150000.0d0,  4.80d0, 1.e20, 5.170d0/
      data tab97h/      20000.0d0,  2.90d0, 50000.0d0,  3.30d0,
     & 100000.0d0, 3.90d0,300000.0d0, 4.80d0, 1.e20, 5.170d0/
      data tab98s/      10000.0d0,  2.880d0, 25000.0d0,  3.240d0,
     & 50000.0d0, 3.820d0,150000.0d0, 4.740d0, 1.e20, 5.10d0/
      data tab98h/      20000.0d0,  2.880d0, 50000.0d0,  3.240d0,
     & 100000.0d0, 3.820d0,300000.0d0, 4.740d0, 1.e20, 5.10d0/
      data tab99s/      10000.0d0,  2.870d0, 25000.0d0,  3.20d0,
     & 50000.0d0, 3.740d0,150000.0d0, 4.720d0, 1.e20, 5.040d0/
      data tab99h/      20000.0d0,  2.870d0, 50000.0d0,  3.20d0,
     & 100000.0d0, 3.740d0, 300000.0d0, 4.720d0, 1.e20, 5.040d0/
      data tab06s/      10000.0d0,  2.730d0, 25000.0d0, 3.040d0,
     & 50000.0d0, 3.550d0,150000.0d0, 4.480d0, 1.e20, 4.790d0/
      data tab06h/      20000.0d0,  2.730d0, 50000.0d0, 3.040d0,
     & 100000.0d0, 3.550d0, 300000.0d0, 4.480d0, 1.e20, 4.790d0/
      data tab07s/      10000.0d0,  2.590d0, 25000.0d0, 2.880d0,
     & 50000.0d0, 3.360d0, 150000.0d0, 4.240d0, 1.e20, 4.540d0/
      data tab07h/      20000.0d0,  2.590d0, 50000.0d0, 2.880d0,
     & 100000.0d0, 3.360d0,300000.0d0, 4.240d0, 1.e20, 4.540d0/
      data fag98m/     20000.0d0,  23600.0d0, 27300.0d0, 31000.0d0/
      data fag98h/     20000.0d0,  20135.0d0, 23800.0d0, 25200.0d0,
     & 26575.0d0/
      data rtab/50.0d0,83.0d0,92.0d0,107.0d0,120.0d0,130.0d0,132.0d0,
     & 4*100.0d0,85.0d0,6*70.0d0/
      data aif/1.00d0, 1.1010d0, 1.2260d0, 1.4220d0, 1.5890d0,
     & 1.7290d0, 1.7590d0, 1.8340d0,1.9410d0, 1.9960d0, 2.0450d0,
     &2.1250d0, 2.2290d0, 27*1.0d0/
      data rfrac/7*.10d0,11*.050d0/
      data brkif/6*1.0d0, 1.10170d0, 1.0610d0, 1.1230d0, 1.1550d0,
     & 1.1830d0, 1.2290d0, 1.290d0, 5*1.0d0/
      data ex/ 3*30.0d0,19*40.0d0/
      data std/5*3500.d0,6*3600.d0,4*4050.d0,4125.d0,4247.d0,
     & 4373.d0,4521.d0,2*4677.d0,4703.d0,4833.d0,4945.d0,5009.d0,
     & 5091.d0,5099.d0/
c Tax Law is the same for 1995 and 1996
c indexing covers everything.
      mst = data(2)
      rt=0.
      credit = 0.
      phas92=100000./data(3)
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/data(3)
      if(law.ge.2013)
     &phas92 = filing(mst,250000.,300000.,275000.,150000.)*aif13(law)
c AGI
      agi=comnew(2)
      if(law.le.1980)agi=agi+divexc(data,comnew,law)
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
c     federal tax deduction is only for withholding and estimated
c     tax payments; don't include credits for this reason
c     fedtax=max(0.,comnew(1)-comnew(64)+comnew(59)+comnew(58))
      fedtax=max(0.0d0,comnew(1)+comnew(59)+comnew(58))
      if(law.le.1989)agi=agi-fedtax
c EXEMP
      txp=data(7)
      if(mst.eq.4.or.mst.eq.7)txp=txp+1.
      if(law.le.1989)then
        exemp=(((txp+data(9))*1000.)+(data(8)*600.)+(data(10)*500.))*
     &  aif(law)
      endif
      if(law.le.1978)exemp=exemp-xif(mst.eq.4.or.mst.eq.7,
     &  min(data(8),1.0d0)*600.*aif(law))
      if(law.ge.1990)exemp=((txp+data(8))*2000.)+
     &  ((data(9)+data(10))*1500.)
      if(law.ge.1992)exemp=((txp+data(8))*2100.)+
     &  (data(9)*1750.)+(data(10)*1500.)
      if(law.ge.1993.and.law.le.1996) exemp=((txp+data(9))*2100.)+
     &  (data(8)*2300.)+(data(10)*1500.)
      if(law.ge.1997) then
        txpex = txp
        if(data(8).gt.0.and.mst.eq.2) txpex=txpex+1
        exemp=txpex*2100.
        exemp = exemp + data(9)*2100 + data(10)*1500+data(8)*2300
       endif
c DEDUCTIONS
      if(law.le.1983) then
        fctr=nint(aif(law)*10.)/10.
      else if(law.eq.1984.or.law.eq.1985) then
        fctr=nint(aif(law)*100.)/100.
      else if(law.ge.1986) then
        fctr=aif(law)
      endif
      if(law.le.1989) then
         stded=twn(.1*fctr*agi,0.0d0,txp*500.*aif(law))
      else
         stded = txp * std(law)
	 if(mst.eq.4.or.mst.eq.7) stded = 2 * std(law)
      endif
      ag=max(0.0d0,comnew(2))
c what is the difference here between this & medical expenses--see 1992?
      health = data(47)+data(48)+data(49)
      if(law.le.1989) then
        xitded = comnew(30)+health-data(50)-comnew(20)
     &    +min(data(63),.02*ag)+data(54)+data(55)
        if(law.ge.1980)xitded = xitded+min(100.*data(7),data(65))
c Child Care Deduction--
        if(data(159).lt.6000./data(3))
     &           xitded = xitded+min(data(64),1200.0d0)
c ----------------------
        if(law.le.1979)xitded = xitded-data(60)
        char = data(58)+data(59)+data(60)
        if(law.le.1981)xitded = xitded-max(char-(.2*ag),0.0d0)
c itemized deduction=federal itemized deduct
      else
        xitded=comnew(30)
        if(agi.gt.phas92.and.law.ge.1991) then
          if(law.le.2005)	
     & reduce = min(.8*xitded,.03*(agi-phas92))
	  if(law.eq.2006.or.law.eq.2007)
     & reduce = 2*min(.8*xitded,.03*(agi-phas92))/3.
          if(law.eq.2008.or.law.eq.2009)
     & reduce = min(.8*xitded,.03*(agi-phas92))/3.
          if(law.ge.2010.and.law.le.2012)
     & reduce = 0
          xitded = xitded-reduce
        endif
	if(law.eq.1992)xitded = xitded+
     &   max(0.0d0,health -.06*comnew(2)-comnew(20))
        if(law.eq.1993)xitded = xitded+
     &   max(0.0d0,health -.04*comnew(2)-comnew(20))
        if(law.eq.1994)xitded = xitded+
     &   max(0.0d0,health -.02*comnew(2)-comnew(20))
        if(law.ge.1994)xitded = xitded+max(0.0d0,-comnew(20)+health)
      endif
c state income tax is an allowable deduction after 1980
      aiflk=1.
      if(law.ge.2015) aiflk = aif15(law)
      deduc=max(stded,xitded)
      taxinc=max(agi - deduc - exemp,0.0d0)
      if(law.le.1989) then
       call look(tab,taxinc,7,n,statax,brkif(law),0.d0,rt,data)
      else if(law.ge.1990.and.law.le.1993)then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(t9093h,taxinc,5,n,statax,brkif(law),0.d0,rt,data)
       else
        call look(t9093s,taxinc,5,n,statax,brkif(law),0.d0,rt,data)
       endif
      else if(law.eq.1994) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab94h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab94s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.eq.1995.or.law.eq.1996) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab95h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab95s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.eq.1997) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab97h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab97s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.eq.1998) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab98h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab98s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.ge.1999.and.law.le.2005) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab99h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab99s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.eq.2006) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab06h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab06s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      else if(law.ge.2007) then
       if(mst.eq.4.or.mst.eq.7.or.mst.eq.2) then
        call look(tab07h,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       else
        call look(tab07s,taxinc,5,n,statax,aiflk,0.d0,rt,data)
       endif
      endif
c res energy credit; non-refundable;  appears to follow approx fed %
      solcrd=min(data(38),1000.0d0)
      statax=max(0.0d0,statax-solcrd)
c refundable property tax credit
c after 1989 no longer indexes
      pcred=0.
      rcred=0.
      more=0
      pens=data(72)+data(20)+data(91)
      if(mst.ne.1.or.data(8).gt.0.)more=1
      if(data(9).gt.0.and.pens.gt.0) then
          do 20 i=1,21
	     ptab(1,i)=proptb(1,i) + (750.*more)
             if(law.le.1989) then
                ptab(2,i)=proptb(2,i)*aif(law)
             else
                ptab(2,i)=pr90tb(2,i)
             endif
20        continue
          pcred=tablki(ptab,22,data(159),data)
      endif
c renters credit; changes after 1989
      if(law.le.1989)rcred=twn(rfrac(law)*data(160),0.0d0,rtab(law))
      if(law.ge.1990.and.law.le.1991.and.agi.le.25000.)
     &       rcred=min(twn(rfrac(law)*data(160),0.0d0,rtab(law)),55.0d0)
      credit=max(pcred,rcred)
c Family income Credit since 1995
      famcr=0.
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
        fagi   = 10000.
        famlim = 60.
        if(law.ge.1998) famlim = 120.
      else
        fagi   = 20000.
        famlim = 120.
        if(law.ge.1998) famlim = 240.
      endif
      if(mst.eq.2.and.law.ge.1998) then
        if(data(8).le.1) fagi = fag98m(1)
        if(data(8).eq.2) fagi = fag98m(2)
        if(data(8).eq.3) fagi = fag98m(3)
        if(data(8).ge.4) fagi = fag98m(4)
      else if((mst.eq.4.or.mst.eq.7).and.law.ge.1998) then
        if(data(8).le.1) fagi = fag98h(1)
        if(data(8).eq.2) fagi = fag98h(2)
        if(data(8).eq.3) fagi = fag98h(3)
        if(data(8).eq.4) fagi = fag98h(4)
        if(data(8).ge.5) fagi = fag98h(5)
      endif
      if(law.ge.1995.and.agi.le.fagi)
     &   famcr=min(famlim,(data(8)+data(7))*ex(law))
      statax = max(0.0d0,statax-famcr)
c Credit For Increased Excise Taxes  2001+
      excise = 0.
      if(law.ge.2001) then
        numb = data(7)
        if(mst.eq.4.or.mst.eq.7) numb = 2
        if(comnew(2).le.12500*numb)
     &  excise = min(25.0d0*(data(7)+data(8)),100.0d0)
      endif
      credit = credit + excise
      statax = statax-credit
      credit = credit + famcr
      return
      end
c  ARKANSAS
c  State 4
c  Updated through 2016
      subroutine artax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension data(255),comnew(255)
      dimension tab(2,6),tab99(5),tab00(5),tab01(5),tab02(5),
     &tab03(5),tab04(5),tab05(5),tab06(5),tab07(5),tab08(5),
     &tab09(5),tab10(5),tab11(5),tab12(5),tab13(5),tab14(5)
      dimension tabst1(2,10),tabst2(2,12),std(1998:2016),
     & aif13(2013:2017)
      real aif92(1992:2016),pcr(1987:2016),pcrcg(1999:2016)
      integer sep
      data pcrcg/16*.7d0,.55d0,.5d0/
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/
      data std/17*2000.0d0,2*2200.0d0/
c aif92 is real variable
      data aif92/
     &  1.0525, 1.0845, 1.1180, 1.1470, 1.1795, 1.2120,
     &  1.2450, 1.2660, 1.2895, 1.3295, 1.3730, 1.3950,
     &  1.4270, 1.4595, 1.5050, 1.5640, 1.5995, 1.6680,
     &2*1.6955, 1.7365, 1.   , 1.0168, 1.033d0 , 1.0376/
      data tab / 3000.0d0, 1.0d0, 6000.0d0, 2.50d0, 9000.0d0, 3.50d0,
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
      data tabst1 /       3000.0d0,  .90d0, 4000.0d0, 1.70d0,
     & 5000.0d0, 2.20d0 , 6000.0d0, 2.30d0, 7000.0d0, 2.50d0,
     &10000.0d0, 3.150d0,16000.0d0, 4.50d0,17000.0d0, 5.90d0,
     &25000.0d0, 6.0d0  , 1.e20, 7.0d0/
      data tabst2 / 3000.0d0,.90d0 , 4000.0d0,1.70d0, 5000.0d0,2.20d0,
     & 6000.0d0, 2.50d0, 7000.0d0, 3.0d0 , 9000.0d0,3.50d0,
     &10000.0d0, 3.90d0,15000.0d0, 4.50d0,16000.0d0,5.20d0,
     &24000.0d0, 6.0d0 ,25000.0d0, 6.50d0, 1.e20, 7.0d0/
c Personal Credit   (data for years 1987-2006) -- real variable
      data pcr/18*20.,21.,22.,6*23.,4*26./
      rt=0.
      mst = data(2)
      sep = data(3)
      ided = data(4)
      phas92=100000./data(3)
      if(law.ge.1992.and.law.le.2012) phas92=100000.*aif92(law)/data(3)
      if(law.ge.2013)
     &phas92 = filing(mst,250000.,300000.,275000.,150000.)*aif13(law)
c AGI
      if(law.le.1998) then
        capgn = comnew(6)
	if(law.le.1990.and.capgn.lt.0) capgn = comnew(5)
      else if(law.ge.1999) then
        if(comnew(6).gt.0) then
          if(data(68).lt.0) then
	    capgn = pcrcg(law)*(data(70) + data(68))
          else
	    capgn = pcrcg(law)*data(70) + data(68)
c 2015 has 50% on Jan. and 55% on Feb.- Dec. I take 55% 
c 2016 has 55% for a half-year and 50% for another half. I take 50%
          endif
        else
	  capgn = comnew(6)
        endif
	if(law.ge.2014) capgn = min(capgn,10000000.0d0)
      endif
      divs=data(12)-comnew(4)
      intinc=min(xif(law.le.1986,150.*data(7)),data(14))
      alimon=data(62)-data(23)
      pnsion=data(20)+data(72)
      pendis=pnsion+comnew(82)
c      agi=comnew(2)-comnew(6)+capgn+divs-intinc-data(22)+data(26)-
c     & comnew(78)-comnew(79)+.5*(data(43)+data(44))
      agi = data(11)+data(12)+data(14)+data(23)+data(17)+capgn
     &+comnew(8)+data(21)-data(26)-data(124)-comnew(14)-data(62)
     &+data(20)+data(72)+data(24)+data(19)

      if(law.eq.1982) then
        agi=agi+max((comnew(12)-1500.-xif(mst.eq.2,875.0d0)),0.0d0)
        agi=agi+max((comnew(14)-7500.),0.0d0)
      endif
      if(law.lt.1983) agi=agi+alimon
      if(law.ge.1989)agi=agi-data(26)

      if(law.eq.1983)agi=agi-min(1000.0d0,pnsion)

      if(law.eq.1984)agi=agi-min(2000.*data(7),pnsion)
      if(law.ge.1985.and.law.le.1989)agi=agi-min(6000.*data(7),pendis)
      if(law.ge.1990)then
        penexc = min(pendis,data(7)*6000.)
        agi = agi - penexc
c        agi=agi+xif(pendis.ge.6000.,pendis-6000.)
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
          stded=std(law)*data(7)
      else if (law.ge.1987.and.law.le.1997) then
          stded=twn(.1*agi,0.0d0,2000.*data(7)/data(3))
      else
          stded=twn(.1*agi,0.0d0,4000.*data(7)/data(3))
      endif
c non-itemizer charitable contribution
      if(law.ge.1983.and.law.le.1986)stded=stded+comnew(81)
      xitded = max(0.0d0,comnew(30)-data(50))
      if(agi.gt.phas92.and.law.ge.1991) then
        if(law.le.2008) then
          reduce = min(.8*xitded,.03*(agi-phas92))
c AR doesn't have 1/3 and 2/3 decreasing of "reduce" in 2006-2008
        else if(law.eq.2009) then
          reduce = min(.8*xitded,.01*(agi-phas92))
        else if(law.ge.2010.and.law.le.2012) then
	  reduce = 0.
        endif
          xitded = xitded-reduce
      endif
      if(ided.eq.-2) xitded=0
      deduc = max(stded,xitded)
c      if(law.le.1997.and.stded.gt.xitded) deduc = 0.
      taxinc=max(0.0d0,agi-deduc)
      if(mst.eq.2.and.agi.gt.0) then
        agih = max(data(85),data(86))+.5*(agi - data(11))
        agiw = agi-agih
	xitdh = xitded*agih/agi
        xitdw = xitded-xitdh
        dedh = max(.5*stded,xitdh)
        dedw = max(.5*stded,xitdw)
c        stdh = stded*agih/agi
c        stdw = stded - stded*agih/agi
c        dedh = max(stdh,xitdh)
c        dedw = max(stdw,xitdw)
        taxinh=max(0.0d0,agih-dedh)
        taxinw=max(0.0d0,agiw-dedw)
      endif
      if(law.le.1997) then
        if(stded.ge.xitded.and.ided.ne.-1) then
c For taxpayers who take standard deductions before 1998
          if(sep.eq.1) then
            call look(tabst1,agi,10,n,statax,1.0d00,-data(2),rt,data)
          else
            call look(tabst2,agi,12,n,statax,1.0d00,-data(2),rt,data)
          endif
        else
c For taxpayers who take itemized deductions before 1998
          call look(tab,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
          if(mst.eq.2.and.agi.gt.0) then
           call look(tab,taxinh,6,n,stath,1.0d0,0.0d0,rt,data)
           call look(tab,taxinw,6,n,statw,1.0d0,0.0d0,rt,data)
           statax = min(statax,stath+statw)
          endif
        endif
      else if(law.ge.1998.and.law.le.2014) then
        if(law.eq.1999) then
	  do 1999 i=1,5
1999      tab(1,i) = tab99(i)
        else if(law.eq.2000) then
	  do 2000 i=1,5
2000      tab(1,i) = tab00(i)
        else if(law.eq.2001) then
	  do 2001 i=1,5
2001      tab(1,i) = tab01(i)
        else if(law.eq.2002) then
	  do 2002 i=1,5
2002      tab(1,i) = tab02(i)
        else if(law.eq.2003) then
	  do 2003 i=1,5
2003      tab(1,i) = tab03(i)
        else if(law.eq.2002) then
	  do 2004 i=1,5
2004      tab(1,i) = tab04(i)
        else if(law.eq.2005) then
	  do 2005 i=1,5
2005      tab(1,i) = tab05(i)
        else if(law.eq.2006) then
	  do 2006 i=1,5
2006      tab(1,i) = tab06(i)
        else if(law.eq.2007) then
	  do 2007 i=1,5
2007      tab(1,i) = tab07(i)
        else if(law.eq.2008) then
	  do 2008 i=1,5
2008      tab(1,i) = tab08(i)
        else if(law.eq.2009) then
	  do 2009 i=1,5
2009      tab(1,i) = tab09(i)
        else if(law.eq.2010) then
	  do 2010 i=1,5
2010      tab(1,i) = tab10(i)
        else if(law.eq.2011) then
	  do 2011 i=1,5
2011      tab(1,i) = tab11(i)
        else if(law.eq.2012) then
	  do 2012 i=1,5
2012      tab(1,i) = tab12(i)
        else if(law.eq.2013) then
	  do 2013 i=1,5
2013      tab(1,i) = tab13(i)
        else if(law.eq.2014) then
	  do 2014 i=1,5
2014      tab(1,i) = tab14(i)
        endif
        if(law.eq.2014) tab(2,1) = .9d0
        call look(tab,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        if(mst.eq.2.and.agi.gt.0) then
           call look(tab,taxinh,6,n,stath,1.0d0,0.0d0,rt,data)
           call look(tab,taxinw,6,n,statw,1.0d0,0.0d0,rt,data)
           statax = min(statax,stath+statw)
        endif
      else if(law.eq.2015) then
        if(taxinc.ge.0.and.taxinc.le.4299) then
	   statax = taxinc * .009
        else if (taxinc.ge.4300.and.taxinc.le.8399) then
	   statax = taxinc * .024 - 64.49
        else if (taxinc.ge.8400.and.taxinc.le.12699) then
	   statax = taxinc * .034 - 148.48
        else if (taxinc.ge.12700.and.taxinc.le.21099) then
	   statax = taxinc * .044 - 275.47
        else if (taxinc.ge.21100.and.taxinc.le.35299) then
	   statax = taxinc * .06 - 596.25
        else if (taxinc.ge.35300) then
	   statax = taxinc * .07 - 949.24
        endif
	if(mst.eq.2) then
         if(taxinh.ge.0.and.taxinh.le.4299) then
	   stath = taxinh * .009
         else if (taxinh.ge.4300.and.taxinh.le.8399) then
	   stath = taxinh * .024 - 64.49
         else if (taxinh.ge.8400.and.taxinh.le.12699) then
	   stath = taxinh * .034 - 148.48
         else if (taxinh.ge.12700.and.taxinh.le.21099) then
	   stath = taxinh * .044 - 275.47
         else if (taxinc.ge.21100.and.taxinh.le.35299) then
	   stath = taxinh * .06 - 596.25
         else if (taxinh.ge.35300) then
	   stath = taxinh * .07 - 949.24
         endif

         if(taxinw.ge.0.and.taxinw.le.4299) then
	   statw = taxinw * .009
         else if (taxinw.ge.4300.and.taxinw.le.8399) then
	   statw = taxinw * .024 - 64.49
         else if (taxinw.ge.8400.and.taxinw.le.12699) then
	   statw = taxinw * .034 - 148.48
         else if (taxinw.ge.12700.and.taxinw.le.21099) then
	   statw = taxinw * .044 - 275.47
         else if (taxinw.ge.21100.and.taxinw.le.35299) then
	   statw = taxinw * .06 - 596.25
         else if (taxinw.ge.35300) then
	   statw = taxinw * .07 - 949.24
         endif
         statax = min(statax,stath+statw)
        endif
      else if(law.eq.2016) then
        if(taxinc.ge.0.and.taxinc.le.4299) then
	   statax = taxinc * .009
        else if (taxinc.ge.4300.and.taxinc.le.8399) then
	   statax = taxinc * .024 - 64.49
        else if (taxinc.ge.8400.and.taxinc.le.12699) then
	   statax = taxinc * .034 - 149.48
        else if (taxinc.ge.12700.and.taxinc.le.21199) then
	   statax = taxinc * .044 - 276.47
        else if (taxinc.ge.21200.and.taxinc.le.35099) then
	   statax = taxinc * .05 - 383.76
        else if (taxinc.ge.35100.and.taxinc.le.75000) then
	   statax = taxinc * .06 - 734.75
        else if (taxinc.ge.75001.and.taxinc.le.76000) then
	   statax = taxinc * .069 - 1349.64
        else if (taxinc.ge.76001.and.taxinc.le.77000) then
	   statax = taxinc * .069 - 1249.64
        else if (taxinc.ge.77001.and.taxinc.le.78000) then
	   statax = taxinc * .069 - 1149.64
        else if (taxinc.ge.78001.and.taxinc.le.79000) then
	   statax = taxinc * .069 - 1049.64
        else if (taxinc.ge.79001.and.taxinc.le.80000) then
	   statax = taxinc * .069 - 949.64
        else if (taxinc.ge.80001) then
	   statax = taxinc * .069 - 909.64
        endif
	if(mst.eq.2) then
         if(taxinh.ge.0.and.taxinh.le.4299) then
	   stath = taxinh * .009
         else if (taxinh.ge.4300.and.taxinh.le.8399) then
	   stath = taxinh * .024 - 64.49
         else if (taxinh.ge.8400.and.taxinh.le.12699) then
	   stath = taxinh * .034 - 149.48
         else if (taxinh.ge.12700.and.taxinh.le.21199) then
	   stath = taxinh * .044 - 276.47
         else if (taxinh.ge.21200.and.taxinh.le.35099) then
	   stath = taxinh * .05 - 383.76
         else if (taxinh.ge.35100.and.taxinh.le.75000) then
	   stath = taxinh * .06 - 734.75
         else if (taxinh.ge.75001.and.taxinh.le.76000) then
	   stath = taxinh * .069 - 1349.64
         else if (taxinh.ge.76001.and.taxinh.le.77000) then
	   stath = taxinh * .069 - 1249.64
         else if (taxinh.ge.77001.and.taxinh.le.78000) then
	   stath = taxinh * .069 - 1149.64
         else if (taxinh.ge.78001.and.taxinh.le.79000) then
	   stath = taxinh * .069 - 1049.64
         else if (taxinh.ge.79001.and.taxinh.le.80000) then
	   stath = taxinh * .069 - 949.64
         else if (taxinh.ge.80001) then
	   stath = taxinh * .069 - 909.64
         endif
         if(taxinw.ge.0.and.taxinw.le.4299) then
	   statw = taxinw * .009
         else if (taxinw.ge.4300.and.taxinw.le.8399) then
	   statw = taxinw * .024 - 64.49
         else if (taxinw.ge.8400.and.taxinw.le.12699) then
	   statw = taxinw * .034 - 149.48
         else if (taxinw.ge.12700.and.taxinw.le.21199) then
	   statw = taxinw * .044 - 276.47
         else if (taxinw.ge.21200.and.taxinw.le.35099) then
	   statw = taxinw * .05 - 383.76
         else if (taxinw.ge.35100.and.taxinw.le.75000) then
	   statw = taxinw * .06 - 734.75
         else if (taxinw.ge.75001.and.taxinw.le.76000) then
	   statw = taxinw * .069 - 1349.64
         else if (taxinw.ge.76001.and.taxinw.le.77000) then
	   statw = taxinw * .069 - 1249.64
         else if (taxinw.ge.77001.and.taxinw.le.78000) then
	   statw = taxinw * .069 - 1149.64
         else if (taxinw.ge.78001.and.taxinw.le.79000) then
	   statw = taxinw * .069 - 1049.64
         else if (taxinw.ge.79001.and.taxinw.le.80000) then
	   statw = taxinw * .069 - 949.64
         else if (taxinw.ge.80001) then
	   statw = taxinw * .069 - 909.64
         endif
         statax = min(statax,stath+statw)
        endif
      endif
c For tax years 2003-2004, the act imposes a 3% income tax surcharge
      if(law.ge.2003.and.law.le.2004) statax = 1.03*statax
c 1998 - 2002 Working Taxpayer Credit
      work = 0.
      work86 = 0.
      work85 = 0.
      if(law.ge.1998.and.law.le.2002) then
        if(data(85).gt.0.and.data(86).gt.0) then
           winc85 = max(data(85),data(86))+data(21)+data(17)
           winc86 = min(data(85),data(86))
           if(winc85.gt.400.) work85 = min(50.0d0,.00125*winc85)
           if(winc86.gt.400.) work86 = min(50.0d0,.00125*winc86)
           work = work85+work86
        else
           winc = data(11)+data(21)+data(17)
           if(winc.gt.400.) work = min(50.0d0,.00125*winc)
        endif
      endif
      statax=max(statax-work,0.0d0)
c LOW INCOME TAX TABLE
c Taxpayers who use the Low Income Table do not qualify for
c the Working Taxpayer Credit
c low income tax table before 1991
      if(law.le.1990)then
          if(mst.eq.1.and.agi.le.3100.) then
            statax=aint((agi-2990.)/10)
            if(agi.lt.3010.)statax=0.
          else if(mst.eq.2.and.data(8).lt.1.and.agi.le.4100.) then
            statax=aint(((agi-3990.)/10))*1.2
            if(agi.lt.4008.)statax=0.
          else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then
            if(data(8).le.1.and.agi.le.4600.) then
              statax=aint(((agi-4490.)/10))*1.7
              if(agi.lt.4505.)statax=0.
            endif
            if(data(8).ge.2.and.agi.le.5100.) then
              statax=aint(((agi-4990.)/10))*1.1
              if(agi.lt.5004.)statax=0.
            endif
          endif
      endif
c low income tax table after 1991:numbers approximate w/in $10
c for years 1998-2002 NOTE: The standard deduction and
c the working taxpayer credit are incorporated into
c the low income tax table.
      if(sep.eq.1.and.law.ge.1991)then
        if(mst.eq.1) then
c 1997 and before single
	 if(law.le.1997) then
          if(agi.le.5500) statax=0.
          if(agi.gt.5500.and.agi.le.8400)statax = 26 + (agi-5500)*.01
          if(agi.gt.8400.and.agi.lt.11400)statax = 106 + (agi-8400)*.02
c 1998 - 2006 single
         else if(law.ge.1998.and.law.le.2006) then
          if(agi.le.7800) statax = 0.
          if(agi.gt.7800.and.agi.le.11400)statax = 21. + (agi-7800)*.034
c 2007 single
       	 else if(law.eq.2007) then
          if(agi.le.10200) statax = 0.
          if(agi.gt.10200.and.agi.le.13500)statax = 29.+
     &	  (agi-10200)*.073939394
c 2008 single
      	 else if(law.eq.2008) then
          if(agi.le.10506) statax = 0.
          if(agi.gt.10506.and.agi.le.13900)statax = 33. +
     &	  (agi-10506)*.07424867
c 2009 single
	 else if(law.eq.2009) then
          if(agi.le.10526) statax = 0.
          if(agi.gt.10526.and.agi.le.13800)statax = 32. +
     &	  (agi-10526)*.068
c 2010 single
	 else if(law.eq.2010) then
          if(agi.le.10681) statax = 0.
          if(agi.gt.10681.and.agi.le.14000)statax = 33. +
     &	  (agi-10681)*.075
c 2011 single
         else if(law.eq.2011) then
          if(agi.le.10940) statax = 0.
          if(agi.gt.10940.and.agi.le.14400)statax = 35. +
     &	  (agi-10940)*.075
c 2012 single
         else if(law.eq.2012) then
          if(agi.le.11220) statax = 0.
          if(agi.gt.11220.and.agi.le.14800)statax = 36. +
     &	  (agi-11220)*.075
c 2013 single
         else if(law.eq.2013) then
          if(agi.le.11410) statax = 0.
          if(agi.gt.11410.and.agi.le.15100)statax = 37. +
     &	  (agi-11410)*.075
c 2014 single
         else if(law.eq.2014) then
          if(agi.le.11591) statax = 0.
          if(agi.gt.11591.and.agi.le.15200)statax = 36. +
     &	  (agi-11591)*.076
c 2015 single
         else if(law.eq.2015) then
          if(agi.le.11643) statax = 0.
          if(agi.gt.11643.and.agi.le.15100)statax = 35. +
     &	  (agi-11643)*.073
c 2016 single
         else if(law.eq.2016) then
          if(agi.le.11736) statax = 0.
          if(agi.gt.11736.and.agi.le.15200)statax = 35. +
     &	  (agi-11736)*.073
         endif
        else if(mst.eq.2.or.mst.eq.5) then
c 1997 and before married
         if(law.le.1997) then
          if(agi.le.10000) statax = 0.
          if(agi.gt.10000.and.agi.le.13000)statax = 71. +
     &	  (agi-10000)*.01467
          if(agi.gt.13000.and.agi.le.16200)statax = 230. +
     &	  (agi-13000)*.03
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
           if(data(8).le.1) then
             if(agi.le.17200) then
                statax = 0.
             else if(agi.gt.17200.and.agi.le.21400) then
                statax = 66. + (agi-17200.)*.1121412857
             endif
           else if(data(8).ge.2) then
	     if(agi.le.20700.) then
                statax = 0.
             else if(agi.gt.20700..and.agi.le.26700) then
                statax = 97. + (agi-20700)*.123333
	     endif
           endif
c 2008 married
         else if(law.eq.2008) then
           if(data(8).le.1) then
             if(agi.le.17716.) then
                statax = 0.
             else if(agi.gt.17716.and.agi.le.22000) then
                statax = 74. + (agi-17716)*.112745098
             endif
           else if(data(8).ge.2) then
             if(agi.le.21321.) then
                statax = 0.
	     else if(agi.gt.21321..and.agi.le.27400) then
                statax = 107. + (agi-21321)*.124198
             endif
           endif
c 2009 married
	 else if(law.eq.2009) then
           if(data(8).le.1) then
             if(agi.le.17749.) then
                statax = 0.
             else if(agi.gt.17749..and.agi.le.21900) then
                statax = 73. + (agi-17749.)*.113
             endif
           else if(data(8).ge.2) then
             if(agi.le.21362.) then
                statax = 0.
             else if(agi.gt.21362..and.agi.le.27400) then
                statax = 107. + (agi-21362.)*.1235
             endif
           endif
c 2010 married
	 else if(law.eq.2010) then
           if(data(8).le.1) then
             if(agi.le.18011.) then
                statax = 0.
             else if(agi.gt.18011..and.agi.le.22400) then
                statax = 76. + (agi-18011.)*.11255
             endif
           else if(data(8).ge.2) then
             if(agi.le.21676.) then
                statax = 0.
             else if(agi.gt.21676.and.agi.le.27800) then
                statax = 108. + (agi-21676)*.124755
             endif
           endif
c 2011 married
	 else if(law.eq.2011) then
           if(data(8).le.1) then
             if(agi.le.18448.) then
                statax = 0.
             else if(agi.gt.18448.and.agi.le.22400) then
                statax = 78. + (agi-18448.)*.1137
             endif
           else if(data(8).ge.2) then
             if(agi.le.22202) then
                statax = 0.
             else if(agi.gt.22202.and.agi.le.27800) then
                statax = 112. + (agi-22202)*.1243
             endif
           endif
c 2012 married
  	 else if(law.eq.2012) then
           if(data(8).le.1) then
             if(agi.le.18992.) then
                statax = 0.
             else if(agi.gt.18922.and.agi.le.23600) then
                statax = 81. + (agi-18922.)*.113
             endif
           else if(data(8).ge.2) then
             if(agi.le.22773) then
                statax = 0.
             else if(agi.gt.22773.and.agi.le.29400) then
                statax = 116. + (agi-22773)*.1257
             endif
           endif
c 2013 married
  	 else if(law.eq.2013) then
           if(data(8).le.1) then
             if(agi.le.19242.) then
                statax = 0.
             else if(agi.gt.19243.and.agi.le.24000) then
                statax = 83. + (agi-19243.)*.115
             endif
           else if(data(8).ge.2) then
             if(agi.le.23159) then
                statax = 0.
             else if(agi.gt.23159.and.agi.le.29900) then
                statax = 118. + (agi-23159)*.115
             endif
           endif
c 2014 married
  	 else if(law.eq.2014) then
           if(data(8).le.1) then
             if(agi.le.19547.) then
                statax = 0.
             else if(agi.gt.19547.and.agi.le.24400) then
                statax = 84. + (agi-19547.)*.114
             endif
           else if(data(8).ge.2) then
             if(agi.le.23525) then
                statax = 0.
             else if(agi.gt.23525.and.agi.le.30400) then
                statax = 120. + (agi-23525.)*.125
             endif
           endif
c 2015 married
  	 else if(law.eq.2015) then
           if(data(8).le.1) then
             if(agi.le.19635.) then
                statax = 0.
             else if(agi.gt.19635.and.agi.le.24200) then
                statax = 79. + (agi-19635.)*.112
             endif
           else if(data(8).ge.2) then
             if(agi.le.23631) then
                statax = 0.
             else if(agi.gt.23631.and.agi.le.30200) then
                statax = 114. + (agi-23631.)*.1267
             endif
           endif
c 2016 married
  	 else if(law.eq.2016) then
           if(data(8).le.1) then
             if(agi.le.19793.) then
                statax = 0.
             else if(agi.gt.19793.and.agi.le.24300) then
                statax = 80. + (agi-19793.)*.1138
             endif
           else if(data(8).ge.2) then
             if(agi.le.23821) then
                statax = 0.
             else if(agi.gt.23821.and.agi.le.30500) then
                statax = 116. + (agi-23821.)*.12
             endif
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
           else if(agi.le.16100.and.agi.gt.15200) then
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
	   if(data(8).le.1) then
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
	   if(data(8).le.1) then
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
	   if(data(8).le.1) then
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
	   if(data(8).le.1) then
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
	   if(data(8).le.1) then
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
	   if(data(8).le.1) then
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
         endif
        endif
      endif
c Arkansas Capital Gains and Losses Adjustment AR1000DGW
      if(law.le.1998.and.law.ge.1991.and.taxinc.gt.25000) statax =
     & statax -  .01*min(taxinc-25000,15000.0d0,max(0.0d0,comnew(6)))
c Total Personal Credits
      if(law.le.1986) then
        gcred=17.50*(data(7)+data(9)+data(10))+6.*data(8)
      else
        gcred= pcr(law)*(data(7)+data(9)+data(10)+data(8))
        if(mst.eq.4.or.mst.eq.7) gcred=gcred+pcr(law)
      endif
c Child Care Credit
      dep = min(data(8),2.0d0)
      child = min(comnew(53),max(0.0d0,comnew(52)-data(34)))
      if(law.ge.1998) then
         chcr = max(0.0d0,.2*child)
      else
         chcr = max(0.0d0,.1*child)
      endif
      if(law.eq.1982)chcr=min(chcr,40.*dep)
      credit=chcr+gcred
      statax=max(statax-credit,0.0d0)
      credit=credit+work
      return
      end
c   CALIFORNIA
c   State 5
c
c   Updated to 2016
      subroutine catax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension data(255),comnew(255),aif(1977:2016)
      dimension tab77s(2,11),tab77h(2,11),tab87s(2,6),tab87h(2,6)
      dimension tab82s(2,12),tab82h(2,12),tab3s(2,12),tab3h(2,12)
      dimension tab1s(2,11), tab1h(2,11), tab2s(2,6), tab2h(2,6)
      dimension rtabm(1977:1992),rtabs(1977:1992), xmpaif(1977:2016)
      dimension xmpdep(1998:2016),aiftab(1977:2012),aifrent(1998:2016)
      double precision lowtab(2,6), ltab2(2,6)
      dimension  amtaxh(2,12), amtaxs(2,12), aiflow(1977:1994),
     & aifren(1991:1992),aif1(1994:1998),
     & aif2(1991:1998),ak(1994:1998),aifded(1991:2016),aif12(2012:2016)
      dimension tab91h(2,8), tab91s(2,8), tab4h(2,8), tab4s(2,8)
      dimension tab96h(2,6), tab96s(2,6), tab5h(2,6), tab5s(2,6),
     &tab9h(2,6), tab9s(2,6),tab11h(2,6), tab11s(2,6),
     &tab12(2,9),ts12(8),th12(8)
      double precision ira,iralim,iramax,iratax,keogh,kghlim,kghmax,
     &lowcr,noncr
      dimension dylim(2015:2016),crmax(2015:2016,0:3),
     &amax(2015:2016,0:3) 
      integer sep,hoh
      data dylim /  3400.0d0, 3471.0d0/
      data crmax/ 214.d0,  217.d0,
     1            1428.d0,1452.d0,
     2            2358.d0,2406.d0,
     3            2653.d0,2706.d0/
      data amax / 6580.d0,  6718.d0,
     1           9880.d0,  10088.d0,
     2          13870.d0,  14162.d0,
     3          13870.d0,  14162.d0/
      data aif12 / 1.0d0, 1.017d0, 1.0394d0, 1.0529d0, 1.075d0/
      data aifrent/   1.0d0     ,  1.026d0  ,  1.063960d0,  1.120360d0,
     &1.137160d0,     1.162160d0,  1.19820d0,  1.231760d0,  1.290880d0,
     &1.330880d0,     1.357440d0,  1.37648d0,  1.388880d0,2*1.426360d0,
     &1.478200d0,     1.510720d0,  1.53036d0,  1.562480d0/
      data aifded/   1.0d0     ,  1.0360d0  ,  1.06190d0 ,  1.074640d0,
     &1.099360d0,    1.116950d0,  1.141520d0,  1.167770d0,  1.198130d0,
     &1.242460d0,    1.308310d0,  1.327930d0,  1.357140d0,  1.399210d0,
     &1.438390d0,    1.507430d0,  1.554160d0,  1.631870d0,  1.607390d0,
     &1.621850d0,    1.665650d0,  1.69730d0 ,  1.726150d0,  1.764130d0,
     &1.787060d0,    1.824590d0/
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
      data tab4h/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0, 0.0d0, 6.0d0,
     & 0.0d0, 8.0d0, 0.0d0, 9.30d0, 0.0d0, 10.0d0,1.e20,11.0d0/
      data tab5s/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0, 0.0d0, 6.0d0,
     & 0.0d0, 8.0d0,1.e20, 9.30d0/
      data tab5h/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0, 0.0d0, 6.0d0,
     & 0.0d0, 8.0d0,1.e20, 9.30d0/
      data tab9s/0.0d0, 1.250d0, 0.0d0, 2.250d0, 0.0d0, 4.250d0, 0.0d0,
     & 6.250d0, 0.0d0, 8.250d0, 1.e20, 9.550d0/
      data tab9h/0.0d0, 1.250d0, 0.0d0, 2.250d0, 0.0d0, 4.250d0, 0.0d0,
     & 6.250d0, 0.0d0, 8.250d0, 1.e20, 9.550d0/
      data tab11s/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0,0.0d0,6.0d0,
     & 0.0d0, 8.0d0, 1.e20, 9.30d0/
      data tab11h/0.0d0, 1.0d0, 0.0d0, 2.0d0, 0.0d0, 4.0d0,0.0d0,6.0d0,
     & 0.0d0, 8.0d0, 1.e20, 9.30d0/
c 2012 CA tax rate schedule -- 9 bracket rates
      data tab12/
     &     0.0d0, 1.0d0 , 0.0d0, 2.0d0 , 0.0d0, 4.0d0,
     &     0.0d0, 6.0d0 , 0.0d0, 8.0d0 , 0.0d0, 9.3d0,
     &     0.0d0,10.3d0 , 0.0d0,11.3d0 , 1.e20,12.3d0/
      data ts12/  7455.0d0, 17676.0d0, 27897.0d0, 38726.0d0, 48942.0d0,
     &          250000.0d0,300000.0d0,500000.0d0/
      data th12/ 14920.0d0, 35351.0d0, 45571.0d0,  56400.0d0, 66618.0d0,
     &          340000.0d0,408000.0d0,680000.0d0/
c
      data rtabm/2* 37.0d0,11*137.0d0,3*120.0d0/
      data rtabs/2*37.0d0,14*60.0d0/
      data xmpdep/253.d0,227.d0,235.d0,247.d0,251.d0,257.d0,
     &     265.d0,272.d0,285.d0,294.d0,309.d0,98.0d0,99.d0,315.d0,
     &     321.d0,326.d0,333.d0,337.d0,344.d0/
      data xmpaif/10*0.0d0, 1.020d0, 1.040d0, 1.10d0, 1.160d0, 1.20d0,
     & 1.240d0, 1.280d0, 1.30d0, 1.320d0,1.340d0,1.360d0,1.40d0,1.440d0,
     & 1.50d0,1.580d0,1.60d0,1.640d0,1.70d0,1.740d0,1.820d0,1.880d0,
     & 1.98d0,1.960d0,1.980d0,2.040d0,2.08d0,2.12d0,2.160d0,2.180d0,
     & 2.22d0/
c     in order to get correct revenue estimates, must take account of
c     the fact that the inflation factors vary slightly
      data aif/1.0d0, 1.0520d0, 1.10d0, 1.290d0, 1.40d0, 1.530d0,
     & 1.510d0,  1.580d0, 1.650d0,1.710d0, 1.880d0, 1.9960d0, 2.070d0,
     & 2.1690d0, 2.262d0, 2.3430d0, 2.4020d0, 2.4310d0,
     & 2.4870d0, 2.527d0, 2.5830d0, 2.6420d0, 2.7110d0,
     & 2.8110d0, 2.960d0,  3.0040d0, 3.0700d0, 3.1650d0,
     & 3.2540d0, 3.410d0, 3.5160d0, 3.6920d0, 3.6370d0,
     & 3.670d0,  3.769d0, 3.8410d0, 3.9060d0, 3.9920d0,
     & 4.044d0,  4.129d0/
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
      mst = data(2)
      dep=data(8)
      nfile = int(filing(mst,1.,2.,3.,2.))
      txp=data(7)
      ided = data(4)
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.
      sep=data(3)
      if(law.le.1978) then
        stded=1000.*txp
      else
        stded=1000.*aif(law)*txp
        if(law.ge.1988.and.data(105).gt.0.)
     &    stded = min(stded, max(comnew(37),500.
     & +xif(law.ge.1991,50.0d0)+xif(law.ge.1992,50.0d0)
     & +xif(law.ge.1995,50.0d0)+xif(law.ge.1998,50.0d0)
     & +xif(law.ge.2001,50.0d0)+xif(law.ge.2004,50.0d0)
     & +xif(law.ge.2006,50.0d0)+xif(law.ge.2008,50.0d0)
     & +xif(law.ge.2009,50.0d0)+xif(law.ge.2013,50.0d0)
     & +xif(law.ge.2015,50.0d0)))
      endif
      if(law.le.1986) then
c AGI
        totinc=data(11)+data(14)+data(12)+data(73)+data(74)+data(75)+
     &  data(77)-data(78)+data(21)+data(20)+data(23)+data(24)+data(19)+
     &  xif(law.le.1982,data(71))+data(79)-data(80)+data(17)
        kghmax=2500.
        einc=data(17)+data(75)+data(79)-data(80)+data(24)+data(21)+
     &   data(11)
        kghlim=min(.1*einc,kghmax)
        if(law.le.1978) then
          iralim=min(.1*einc,2500.0d0)
        else if(law.le.1981) then
          iralim=min(.15*einc,2500.0d0)
        else
          iramax=(1500.+xif(nfile.eq.2,250.0d0))/sep
          iralim=min(.15*einc,iramax)
        endif
        ira=min(data(29),iralim)
        keogh=min(data(28),kghlim)
        adj=data(25)+data(26)+data(27)+data(30)+data(62)+ira+keogh+
     &   xif(law.ge.1979,data(22)+comnew(78))
        cg=data(68)+.65*(data(70)+xif(law.ge.1983,data(71)))-data(67)-
     &   data(69)
        if(cg.lt.0.) then
          taxy=totinc-adj-deduc-1510.*txp
          cg=-1.*min(abs(cg),taxy,1000.0d0/sep)
        endif
        if(law.eq.1985.or.law.eq.1986) then
          oldex = max(1000.*data(9)-.5*max(totinc-adj-25000.*data(9)/
     &     sep,0.0d0),0.0d0)
          adj = adj+oldex
        endif
        totinc = totinc + cg
        agi = max(totinc - adj,0.0d0)
c  Deductions
c        xitded=max(comnew(3),comnew(30))-data(50)
        xitded = comnew(24)-data(50)
	deduc=max(stded,xitded)
        if(stded.gt.xitded) then
          char = data(58) + data(59) + data(60)
	  charni = 0.
	  if(law.eq.1986) then
	    charni = min(char,.2d0*agi)
          else if(law.eq.1985) then
            charni = min(.5*char,.2d0*agi)
          else if(law.eq.1984) then
	    charni = .25*min(300.0d0/data(3),char)
          else if(law.eq.1982.or.law.eq.1983) then
	    charni = .25*min(100.0d0/data(3),char)
          endif
	  deduc = stded + charni
        endif
        deduc = deduc - xif(law.ge.1982,stded)
c Taxable Income
        taxinc = max(agi - deduc,0.0d0)
      else
        agi = comnew(2)
        addit = 0
c Social Security Benefits are not taxable in California
        subtra = data(22)+comnew(78)+comnew(79)
	if(law.eq.2011.or.law.eq.2012) then
c Effective Jan 1,2011, federal law increased the amount of adj.
c CA does not confirm.
c 2011-2012 -- 5.65% instead of 7.65%
	  if(data(43).le.14204) then
            subtra = subtra - (.5751-.5)*data(43)
          else
	    subtra = subtra - 1067
          endif
        endif
c        cg = data(68)+data(70)-data(67)-data(69)
c        if(cg.lt.0.) then
c          cacg = -1*min(abs(cg),3000./sep)
c        else
c          cacg = cg
c        endif
c        adjcg = max(0.0d0,comnew(6))-cacg
c         if(adjcg.gt.0.) then
c          subtra = subtra+adjcg
c        else
c          addit = addit+adjcg
c        endif
        agi = agi+addit-subtra
        xitded=comnew(30)-data(50)+data(27)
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
	if(law.ge.1991.and.comnew(2).gt.phaded) then
          reduce = min(.8*xitded,.06*(comnew(2)-phaded))
          xitded = xitded-reduce
        endif
        if(ided.eq.-2.and.law.eq.1999) xitded=0
        deduc=max(stded,xitded)
        taxinc=max(0.0d0,agi-deduc)
      endif
      ajnt=1.
      if(mst.eq.2.or.mst.eq.5)ajnt=2.
      hoh = 0
      if(mst.eq.4.or.mst.eq.7) hoh = 1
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
	   if(hoh.ne.1) then
	      tab12(1,i) = aif12(law)*ts12(i)*ajnt
           else
              tab12(1,i) = aif12(law)*th12(i)
           endif
55      continue
      endif
      if(law.le.1981) then
        if(hoh.ne.1)
     &  call look(tab1s,taxinc,11,n,statax,1.0d0,0.0d0,rt,data)
        if(hoh.eq.1)
     &  call look(tab1h,taxinc,11,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.1982.and.law.le.1986) then
        if(hoh.ne.1)
     &  call look(tab3s,taxinc,12,n,statax,1.0d0,0.0d0,rt,data)
        if(hoh.eq.1)
     &  call look(tab3h,taxinc,12,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.1987.and.law.le.1990) then
        if(hoh.ne.1)
     &  call look(tab2s,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        if(hoh.eq.1)
     &  call look(tab2h,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.1991.and.law.le.1995) then
        if(hoh.ne.1)then
          call look(tab4s,taxinc,8,n,statax,1.0d0,0.0d0,rt,data)
        else
          call look(tab4h,taxinc,8,n,statax,1.0d0,0.0d0,rt,data)
        endif
      else if(law.ge.1996.and.law.le.2008) then
        if(hoh.ne.1)then
          call look(tab5s,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        else
          call look(tab5h,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        endif
      else if(law.ge.2009.and.law.le.2010) then
        if(hoh.ne.1)then
          call look(tab9s,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        else
          call look(tab9h,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        endif
      else if(law.eq.2011) then
        if(hoh.ne.1)then
          call look(tab11s,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        else
          call look(tab11h,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
        endif
      else if(law.ge.2012) then
          call look(tab12,taxinc,9,n,statax,1.0d0,0.0d0,rt,data)
      endif
      if(law.le.1986) then
        if(mst.eq.4.or.mst.eq.7.or.mst.eq.5)dep=max(0.0d0,dep-1.)
        blnd=data(10)
        exemp=(nint(25.*aif(law))*txp)
        exemp=exemp + (nint(8.*aif(law))*(dep+blnd))
        if(law.eq.1978)exemp=(100*txp) + (8*(dep+blnd))
      else if(law.ge.1987.and.law.le.1997) then
        exemp=50.*xmpaif(law)*(data(7)+data(9)+data(10)+dep)
      else
c In 1998:$253;1999:$227;2000:$235;2001:$247;2004:$265 for each dependent
        exemp=50.*xmpaif(law)*(data(7)+data(9)+data(10))+
     &   dep*xmpdep(law)
      endif
      if(law.ge.1991) then
c limiting the exemption credit by federal AGI
        if(comnew(2).gt.phaded) then
         if(law.lt.1998) then
           if((comnew(2)-phaded).gt.25000.*aif2(law)/sep) then
              exemp = 0.
           else
              exemp=max(0.0d0,exemp - (dep + txp + data(9) + data(10))
     &                *6.*(comnew(2)-phaded)/2500./sep)
           endif
         else
           num = int(1 + (comnew(2)-phaded)/(2500./sep))
           exemp = max(0.0d0,exemp - (dep+txp+data(9)+data(10))*6*num)
         endif
        else
c since 1994 there are two limitations on exemption credits :
c a federal AGI limitation and  a California limitation computed
c on Schedule P(540)in 1994 or California tentative min tax later.
         if(law.ge.1994.and.law.le.1998) then
             if(mst.eq.4.or.mst.eq.7.or.mst.eq.1) then
                exc     =30000.*aif1(law)
             else
                exc     =20000.*aif1(law)*sep
             endif
             if(mst.eq.4.or.mst.eq.7) then
                excess  = 150000.*aif2(law)
             else
                excess  = 100000.*aif2(law)*sep
             endif
             if(agi.gt.phaded) then
               if(agi.lt.excess) then
                 if(stded.gt.xitded.and.ided.ne.-1) then
                   exemp=min(statax-ak(law)*min(0.0d0,agi-exc),exemp)
                 else
                   exemp= min(statax -ak(law)*(min(.025*comnew(2),
     &   data(49))+ data(54) +data(56) +data(66) + taxinc -exc),exemp)
                 endif
               endif
             endif
         endif
        endif
      endif
c     low income credit; starts out as an amnt, later a % of tax
c the credits for taxpayers with income under $22,841, military income
c and for the elderly and disabled have expired and may no longer be claimed
c since 1992
      lowcr=0.
      if(law.le.1983) then
        if(data(159).le.(10000*txp).and.data(81).lt.1) then
          lowcr=40.*xif(law.ge.1979,aif(law))
          lowcr=nint(max(0.0d0,lowcr-((agi-5000.)*.5)))
        endif
      else if(law.ge.1985.and.law.le.1991) then
        div=1.
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)div=2.
        do 450 i=1,5
           ltab2(1,i)=(lowtab(1,i)*aiflow(law))/div
450      continue
        lowcr=statax*tablk(ltab2,6,agi,data)
      endif
c     child care credit
c the credit for child and dependent care expenses has expired
c and may no longer be claimed for 1993 - 1999
c New in 2000 : Child and dependent care expenses credit
      chcr=0.
      fagi=comnew(2)
c comnew(176) = total amount of the federal cccr before avail 
      if(law.le.1984) then
        chmax=min(2000.*data(8),4000.0d0)
        chwage=max(0.0d0,data(11)+data(17))
        chcr=.03*min(chmax,chwage,data(64))
      else if(law.eq.1985.or.law.eq.1986) then
        chcr=.1*comnew(53)
        if(agi.ge.20000)chcr=.05*comnew(53)
      else if(law.ge.1987.and.law.le.1990) then
        chcr=.3*comnew(53)
      else if(law.ge.1991.and.law.le.1992) then
        if(fagi.le.40000.)chcr=.3*comnew(53)
        if(fagi.gt.40000..and.fagi.le.70000.)chcr=comnew(53)/4
        if(fagi.gt.70000..and.fagi.le.100000.)chcr=comnew(53)/5
        if(fagi.gt.100000.)chcr=.15*comnew(53)
      else if(law.ge.2000.and.law.le.2002) then
        if(fagi.le.40000.) chcr = .63*comnew(176)
        if(fagi.gt.40000.and.fagi.le.70000.) chcr = .53*comnew(176)
        if(fagi.gt.70000.and.fagi.le.100000.) chcr = .42*comnew(176)
      else if(law.ge.2003) then
        if(fagi.le.40000.) chcr = .50*comnew(176)
        if(fagi.gt.40000.and.fagi.le.70000.) chcr = .43*comnew(176)
        if(fagi.gt.70000.and.fagi.le.100000.) chcr = .34*comnew(176)
      endif
c     credit for elderly
      eld=0.
      if(law.ge.1978.and.law.le.1983) then
        eld=min(data(32),comnew(54))
      else if(law.ge.1984.and.law.le.1991) then
        eld=.5*min(data(32),comnew(54))
      endif
      polcr=0.
      if(law.ge.1987)polcr=min(.25*data(65),25.*txp)
c     energy credit; not related to federal credit, but d38 was best
c       estimate
      encred=data(38)
      noncr=exemp+lowcr+eld+polcr+encred
c     none of these credits are refundable
      statax=max(0.0d0,statax-noncr)
      iratax = data(42)/4
c alternative minimum tax
      amt=0.
      prefs=max(0.0d0,data(81)+min(data(17),0.0d0)+data(80)+data(116))
      pref2=prefs/ajnt
      if(hoh.eq.1)call look(amtaxh,prefs,12,n,amt,1.0d0,0.0d0,art,
     &data)
      if(hoh.eq.0)call look(amtaxs,pref2,12,n,amt,1.0d0,0.0d0,art,
     &data)
      amt=amt*ajnt
      amt=max(0.0d0,amt-statax)
      statax=statax+iratax+amt
c rent cred independent of income or rent paid
c Due to a tax law change, renter's credit was eliminated in 1993.
c 1998 -- a credit is back
      rcred = 0.
      if(law.ge.1977.and.law.le.1978) then
         rcred = rtabs(law)*renter(data,comnew)
      else if(law.ge.1979.and.law.le.1990) then
         if (mst.eq.1) then
             rcred = rtabs(law) * renter(data,comnew)
         else
             rcred = rtabm(law) * renter(data,comnew)/sep
         endif
      else if(law.ge.1991.and.law.le.1992) then
       if(mst.eq.1.or.sep.eq.2) then
         if(agi.le.20500.*aifren(law).and.agi.gt.20000.*aifren(law))
     &          rcred = .5 * rtabs(law) * renter(data,comnew)
         if(agi.le.20000.*aifren(law))
     &          rcred =      rtabs(law) * renter(data,comnew)
       else
         if(agi.le.41000.*aifren(law).and.agi.gt.40000.*aifren(law))
     &          rcred = .5 * rtabm(law) * renter(data,comnew)
         if(agi.le.40000.*aifren(law))
     &          rcred =      rtabm(law) * renter(data,comnew)
       endif
      else if(law.ge.1998) then
          jrent = 2
	  if(data(2).eq.1.or.data(3).eq.2) jrent = 1
          if(agi.le.25000*data(7)*aifrent(law))
     &	  rcred = jrent*60.*renter(data,comnew)
      endif
      statax = max(0.0d0,statax-rcred)
c 2011+ the child and dependent care expense credit is nonrefundable.
      if(law.le.2010) then
         statax = statax - chcr
      else if (law.ge.2011) then
         statax = max(0.d0,statax - chcr)
      endif
      credit = noncr + rcred + chcr
c 2005+ Additional Mental Health Services Tax for taxinc>1.e6
      if(law.ge.2005) statax = statax + .01*max(0.0d0,taxinc-1000000)
c 2015+ refundable California Earned Income Tax Credit(EITC)
      earncr = 0
      if(law.ge.2015) then
c California does not allow the credit for self-employment income
          earned = data(11)
          ieic = int(max(0.0d0,
     &    min(data(8)-data(209),data(8)-data(107)-data(108),3.0d0)))
          if(data(203).gt.0) ieic = min(3.0d0,data(203))
          disqy =  max(0.0d0,capgn)+divall+data(14)+
     &	  max(0.0d0,data(73))+max(0.0d0,data(74))+max(0.0d0,data(75))+
     &	  max(0.0d0,data(76))+max(0.0d0,data(77))+max(0.0d0,data(78))+
     &	  max(0.0d0,data(79))+max(0.0d0,data(19))
          am = amax(law,ieic)
          cr = crmax(law,ieic)
          if(disqy.le.dylim(law).and.earned.le.am)then
	    if(earned.lt..5*am) base = earned
	    if(earned.ge..5*am) base = max(0.0d0,am - earned)
	    earncr = base*cr/(.5*am)    
          endif 
      	  posagi = max(0.0d0,comnew(2))
          if(posagi.ge..5*am) then
	    base = max(0.0d0,am - posagi)
	    earncr = min(earncr,base*cr/(.5*am))    
          endif 
c no CA eitc for separate returns
	  if(sep.eq.2) earncr = 0.
      endif
      statax = statax - earncr
      credit = credit + earncr
      return
      end
c  COLORADO
c  State 6
c
c  Updated through 2016
      subroutine cotax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      double precision foodcr,foody,fuelcr,minex,itc
      integer ym,dm
      dimension data(255), comnew(255), crtab(2,3)
      dimension pmax(1977:1997,4),ylim(1977:1997,2),fmax(1977:1997,4),
     & pnsion(1977:2016)
      dimension tab77(2,11),aif(1977:1986),tab79(2,11),tab84(2,11)
      dimension surtax(1977:1986),subtr(2000:2001),xmar(2000:2002)
      data subtr/ 1200.0d0,1500.0d0/
      data xmar/ 8800.0d0,9100.0d0,9400.0d0/
      data tab77/  1000.0d0, 2.50d0, 2000.0d0, 3.0d0,
     & 3000.0d0, 3.50d0, 4000.0d0, 4.00d0, 5000.0d0, 4.50d0,
     & 6000.0d0, 5.0d0, 7000.0d0, 5.50d0, 8000.0d0, 6.0d0,
     & 9000.0d0, 6.50d0,10000.0d0,7.0d0, 1.e20, 7.50d0/
      data tab79/  1000.0d0, 2.50d0, 2000.0d0, 3.0d0,
     & 3000.0d0, 3.50d0, 4000.0d0, 4.0d0, 5000.0d0, 4.50d0,
     & 6000.0d0, 5.0d0, 6500.0d0, 5.50d0, 8000.0d0, 6.0d0,
     & 9000.0d0, 6.50d0,10000.0d0,7.50d0, 1.e20, 8.0d0/
      data tab84/  1000.0d0, 3.0d0, 2000.0d0, 3.50d0, 3000.0d0, 4.0d0,
     & 4000.0d0, 4.50d0,5000.0d0, 5.0d0, 6000.0d0, 5.50d0, 6500.0d0,
     & 6.0d0, 8000.0d0, 6.50d0, 9000.0d0, 7.0d0, 10000.0d0,7.50d0,
     &1.e20, 8.0d0/
      data surtax/2*1.0d0,.90d0,.80d0,.840d0,5*1.0d0/
      data aif/1.0d0,1.060d0,1.13420d0,1.2362780d0,1.335180d0,
     &4*1.4152910d0,1.420d0/
c pmax,fmax,ylim,aif,pnsion, and surtax not used after 1986
c pmax contains variables used in computing the property tax credit:
c   max credit, income exemption for married & single, rent percent
      data pmax/3*410.0d0,18*500.0d0, 4300.0d0,2*6700.0d0,18*8700.0d0,
     & 3000.0d0,2*3300.0d0, 18*5000.0d0,  3*.10d0,18*.20d0/
c fmax contains the same for fuel tax credit
      data fmax/21*160.0d0, 4300.0d0,2*6700.0d0,18*8700.0d0,3000.0d0,
     & 2*3300.0d0,18*5000.0d0, .04d0,20*.064d0/
c ylim contains income limits for the property tax & fuel credit
      data ylim/8300.0d0,2*10800.0d0,18*11200.0d0,3*7300.0d0,
     & 18*7500.0d0/
      data crtab / 3000.0d0, 16.0d0, 4000.0d0, 11.0d0, 1.e20, 7.0d0 /
      data pnsion/3000.0d0,4000.0d0,3*5000.0d0,18*20000.0d0,
     & 17*24000.0d0/
      mst = data(2)
      txp = data(7)
      if(law.le.1986) then
c indexing from 1978 to 1982. legislative discretion.
        rt=0.
c AGI
        agi=comnew(2)-data(22)
c alimony
        if(law.le.1979)agi=agi-(6.65*data(38))
c res energy
c      if(law.ge.1978)agi=agi-comnew(76)
        if(law.ge.1979.and.law.le.1983)agi=agi-xjobs(data,law)
        if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
c interest and dividend income exclusions
        if(law.ge.1980) then
          agi=agi+divexc(data,comnew,law)
          agi=agi-twn(data(14),0.0d0,200.*data(7))
          agi=agi-twn(data(12),0.0d0,200.*data(7))
        endif
c pnsion exclusions
        if(data(9).gt.0) agi=agi-
     & twn(data(20)+data(72)+comnew(79),0.0d0,data(2)*pnsion(law))
        fedded=max(comnew(52) - comnew(58) - comnew(59),0.0d0)
        taxmax=fedded
        if(agi.gt.0.and.comnew(2).gt.0) then
          fedded=twn(fedded*(agi/comnew(2)),0.0d0,taxmax)
        endif
c  Standard Deduction
        ag=max(0.0d0,agi)
        if(law.le.1979) then
            if(mst.ne.3.and.mst.ne.6) then
                minex=(1000.0d0*aif(law))/data(3)
                stded=min(.1*ag,(1000.0d0*aif(law))/data(3))
                sub=(comnew(68)*100.0d0)
                sub=sub+.5*max(0.0d0,(ag-(1000.0d0+comnew(68)*750.0d0)))
                sub=max(0.0d0, 800.0d0-sub)
                allow = 200.0d0 +(100.0d0*comnew(68))+sub
                allow=min(1000.0d0*aif(law),allow)
                stded=max(stded,allow)
            elseif(mst.eq.3.or.mst.eq.6) then
                allow=aif(law)*min(500.0d0,100.0d0+(comnew(68)*100.0d0))
                minex=500.0d0*aif(law)
                stded = min(500.0d0*aif(law),.1d0*ag)
                stded=max(stded,allow)
           endif
        elseif(law.ge.1980) then
           stded=(1000.0d0*aif(law))/data(3)
           minex=stded
        endif
c state and loc var left out on purpose
        xitded=(comnew(24)-data(50))*comnew(26)
c gasoline tax: arbitary distance assumed
        xitded=xitded+(49*data(7))+(26*data(8))
        deduc=max(xitded,stded)
c       Exemptions
        if(law.eq.1977) then
            exemp = 750.0d0*comnew(68)
        else
            exemp = 850.0d0*aif(law)*comnew(68)
        endif
        minex=minex+exemp
        taxinc = max(0.0d0,agi - deduc - exemp - fedded)
        if(law.le.1978)call look(tab77,taxinc,11,n,statax,aif(law),
     &     0.0d0,rt,data)
        if(law.gt.1978.and.law.le.1983) call look(tab79,taxinc,11,n,
     &   statax,aif(law),0.0d0,rt,data)
        if(law.ge.1984.and.law.le.1986) call look(tab84,taxinc,11,n,
     &   statax,aif(law),0.0d0,rt,data)
c  surtax
        statax=statax*surtax(law)
        if(law.le.1978) then
         statax=statax+.02*max(data(12)+data(14)-5000.0d0*data(7),0.0d0)
        elseif(law.ge.1979) then
        statax=statax+.02*max(data(12)+data(14)-15000.0d0*data(7),0.0d0)
        endif
      else if(law.ge.1987) then
         agi = comnew(2)
         taxinc = max(0.0d0,comnew(29)-data(22))
c additions to federal taxable income: state income tax claimed as
c a deduction on Schedule A , federal form 1040
c (if a person did itemized deductions on his federal  return, he must add back
c to income on your Colorado return any state income tax included in his total
c federal itemized deduction.)
        if(comnew(26).gt.0.and.law.ge.1992) then
	  taxinc= taxinc + min(data(50),comnew(24)-comnew(3))	
        endif
c subractions to federal taxable income: pnsion exclusions
        penexc=twn(data(20)+data(72)+comnew(79),0.0d0,pnsion(law)*txp)
        if(data(9).gt.0) taxinc=max(0.0d0,taxinc-penexc)
c 2000-2001 interest, dividend and capital gain subtraction
        if(law.ge.2000.and.law.le.2001)
     &          taxinc=max(0.0d0,taxinc-min(subtr(law)*data(7),
     &                        data(12)+data(14)+max(0.0d0,comnew(06))))
c 2000-2002 Marrige Penalty Subtraction
        if(mst.eq.2.and.law.ge.2000.and.law.le.2002) then
          if(comnew(26).lt.1.) taxinc =
     &                max(0.0d0,taxinc-(xmar(law)-comnew(3)))
          if(comnew(26).gt.0..and.comnew(24).gt.comnew(3)) taxinc =
     &       max(0.0d0,taxinc-max(0.0d0,(xmar(law)-comnew(24))))
          if(law.ge.2001.and.data(9)+data(10).gt.0)  taxinc =
     &       max(0.0d0,taxinc-900*(data(9)+data(10)))
        endif
c 2001+ Qualifying Charitable Contributions
        if(law.gt.2001.and.comnew(26).lt.1..and.comnew(23).gt.0)
     &      taxinc = max(0.0d0,taxinc-max(0.0d0,comnew(23)-500))
        if(law.le.1998) then
           statax = taxinc*.05
        else if(law.eq.1999) then
c The income tax rate was reduced from 5% to 4.75% in 1999
           statax = taxinc*.0475
        else if(law.ge.2000) then
c The income tax rate was reduced from 4.75% to 4.63% in 2000
           statax = taxinc*.0463
        endif
        if(law.le.1999) then
          altax=.0375*max(0.0d0,comnew(69)-comnew(40))
        else
          altax=.0347*max(0.0d0,comnew(69)-comnew(40))
        endif
        statax=statax + max(altax-statax,0.0d0)
      endif
c     Credits
      credit=0.
      fuelcr=0.
      foodcr=0.
      foody=0.
      propcr=0.
      encr=0.
      itc=0.
      cr=0.
      if(law.le.1986) then
        ag=max(0.0d0,agi)
        foody=(ag/(data(7)+data(8)))
        mst=data(2)
        if(law.le.1979) then
          foodcr=(data(7)+data(8))*nint(tablk(crtab,3,foody,data)*
     &     aif(law))
          if(law.ge.1978) then
            if(mst.eq.3.or.mst.eq.6)foodcr=crtab(2,3)*(data(7)+data(8))
          endif
        endif
        if(law.ge.1980.and.law.le.1986)encr=min(data(38),3400.0d0)
        itc=.1*data(33)
        if(law.le.1978) then
          itc=0.
        else if(law.eq.1979) then
          itc=min(itc,5000./data(3))
        else if(law.eq.1980.or.law.eq.1981) then
          if(law.eq.1981)itc=.15*data(33)
          itc=min(itc,37000./data(3))
        else if(law.ge.1982.and.law.le.1986) then
          itc=min(itc,10000./data(3))
        endif
        ym=0
        dm=0
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
          dm= 3
          ym=2
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          dm=2
          ym=1
        endif
c  income for property credit purposes is larger than agi
        if(data(9).gt.0.or.data(10).gt.0.or.mst.eq.5) then
          hhy = data(159)
          if(mst.eq.3.or.mst.eq.6) hhy=hhy*2.
          if(hhy.le.ylim(law,ym)) then
            propcr=max(pmax(law,1)-max(0.0d0,(hhy-pmax(law,dm)))*
     &       pmax(law,4),0.0d0)
            propcr=min(propcr,(data(51)+.2*data(160)))
            if(law.eq.1977)propcr=propcr+.1*(data(51)+.15*data(160))
c           rent used as proxy for heat expense.
            if(law.ge.1979.and.law.le.1986)then
              fuelcr=max(fmax(law,1)-(hhy-fmax(law,dm))*
     &         fmax(law,4),0.0d0)
              fuelcr=min(fuelcr,(.1*data(160)))
            endif
         endif
        endif
      endif
c 1997-2001 and 2005, 2015 State Sales Tax Refund
c Modified CO AGI includes Gross SSB
      coagi = comnew(2) - comnew(79) + data(91)
      if(law.eq.1997)  then
        if(coagi.lt.15001) cr=37.
        if(coagi.ge.15001.and.coagi.lt.100001.) cr=60.
        if(coagi.ge.100001) cr=80.
      else if(law.eq.1998)  then
        if(coagi.lt.20001) cr=142.
        if(coagi.ge.20001.and.coagi.lt.50001) cr=195.
        if(coagi.ge.50001.and.coagi.lt.95001) cr=276.
        if(coagi.ge.95001) cr=384.
      else if(law.eq.1999)  then
        if(coagi.lt.25001) cr=159.
        if(coagi.ge.25001.and.coagi.lt.50001) cr=212.
        if(coagi.ge.50001.and.coagi.lt.75001) cr=244.
        if(coagi.ge.75001.and.coagi.lt.100001) cr=290.
        if(coagi.ge.100001.and.coagi.lt.125001) cr=312.
        if(coagi.ge.125001)cr=502.
      else if(law.eq.2000)  then
        if(coagi.lt.26001) cr=182.
        if(coagi.ge.26001.and.coagi.lt.53001) cr=245.
        if(coagi.ge.53001.and.coagi.lt.78001) cr=288.
        if(coagi.ge.78001.and.coagi.lt.103001) cr=325.
        if(coagi.ge.103001.and.coagi.lt.126001) cr=363.
        if(coagi.ge.126001) cr=574.
      else if(law.eq.2001)  then
        if(coagi.lt.27001) cr=144.
        if(coagi.ge.27001.and.coagi.lt.56001) cr=187.
        if(coagi.ge.56001.and.coagi.lt.83001) cr=220.
        if(coagi.ge.83001.and.coagi.lt.110001) cr=252.
        if(coagi.ge.110001.and.coagi.lt.135001) cr=283.
        if(coagi.ge.135001) cr=451.
      else if(law.eq.2005) then
          cr = 15.
      else if(law.eq.2015)  then
        if(coagi.lt.36001) cr=13.
        if(coagi.ge.36001.and.coagi.lt.77001) cr=18.
        if(coagi.ge.77001.and.coagi.lt.120001) cr=21.
        if(coagi.ge.120001.and.coagi.lt.163001) cr=23.
        if(coagi.ge.163001.and.coagi.lt.204001) cr=24.
        if(coagi.ge.204001) cr=41.
      endif
      cr = cr * data(07)
c Colorado Child Care Credit since 1996 refundable
      chcr = 0.
      chcare = min(comnew(53),max(0.0d0,comnew(52)-data(34)))
      if(law.eq.1996.or.law.eq.1997) then
         if(comnew(2).le.25000.) chcr = .5*chcare
         if(comnew(2).gt.25000.and.comnew(2).le.35000.)
     &               chcr = .3*chcare
         if(comnew(2).gt.35000.and.comnew(2).le.60000.)
     &               chcr = .1*chcare
      elseif(law.eq.1998) then
         chcr = .5*chcare
      elseif(law.eq.1999) then
         if(comnew(2).le.60000) chcr = .5*chcare
      elseif(law.ge.2000.and.law.le.2001) then
         if(comnew(2).le.64000)chcr=max(0.0d0,.7*chcare-300*data(8))
      elseif(law.ge.2002) then
         if(comnew(2).le.25000) then
           chcr = .5*chcare
         else if(comnew(2).gt.25000.and.comnew(2).le.35000) then
           chcr = .3*chcare
         else if(comnew(2).gt.35000.and.comnew(2).le.60000) then
           chcr = .1*chcare
         endif
      endif
c 1999-2001 Colorado Child Tax Credit
      child = 0.
c child credit only for children under age 5
c we assume that children are older than 5 y.o.
c      if(law.eq.1999.and.comnew(2).le.60000.and.comnew(1).gt.0)
c     & child = 200.*data(8)
c      if(law.eq.2000.and.comnew(2).le.64000.and.comnew(1).gt.0)
c     & child = 300.*data(8)
c     if(law.eq.2001.and.comnew(2).le.64000.
c    &   and.comnew(81)+comnew(93).gt.0)
c    &  child = min(comnew(81)+comnew(93),300.*data(8))
c ---------------------------------------------------------
c Earned Income Credit 1999-2001
      earncr = 0.
      if(law.eq.1999) then
           earncr = .085*comnew(59)
      else if((law.ge.2000.and.law.le.2001).or.law.ge.2015) then
           earncr = .1*comnew(59)
      endif
c ---------------------------------------------------------
      credit = propcr+fuelcr+foodcr+itc+encr
      statax=max(0.0d0,statax-credit)-cr-earncr-chcr-child
      credit = credit + cr + earncr + chcr + child
c1     format(6(1x,f8.0))
c2     format(6(1x,a8))
      return
      end
c  CONNECTICUT
c  State 7
c  Updated through 2016
c  until 1991 Connecticut just had tax on cap gains,interest & dividends.
c  In 1991 Connecticut enacted a flat rate income tax
      subroutine cttax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension tab(2,10),tab84(2,6),tab85(2,13),tab86(2,12),
     & tab89(2,14), tab91(2,14),reic(2011:2016),
     & tab96s(2,2),tab96h(2,2),tab96m(2,2),
     & tab97s(2,2),tab97h(2,2),tab97m(2,2),
     & tab98s(2,2),tab98h(2,2),tab98m(2,2),
     & tab99s(2,2),tab99h(2,2),tab99m(2,2),
     & tab03s(2,2),tab03h(2,2),tab03m(2,2),
     & tab09s(2,3),tab09h(2,3),tab09m(2,3),
     & tab11s(2,6),tab11h(2,6),tab11m(2,6),
     & tab15s(2,7),tab15h(2,7),tab15m(2,7)
c Tax Recapture
      dimension rmaxh(2011:2016),rmaxs(2011:2016),
     &          ragih(2011:2016),ragis(2011:2016),
     &          rateh(2011:2016),rates(2011:2016) 
      dimension aifpc(1995:2016),xmps(2008:2016),
     & phses(1997:2016),phseh(1997:2016),phsej(1997:2016),prop2(2,8)
     &,prop(1996:2016)
      dimension Bsin(2,6),Bhead(2,6),Bjoin(2,6)
      dimension B95sin(2,29),B00sin(2,29),B95hed(2,29),B95joi(2,29)
      dimension data(255),comnew(255)
      double precision inctax
      integer sep
      data prop2 /
     &    0.0d0, .00d0, 0.0d0, .15d0, 0.0d0,.30d0,  0.0d0, .45d0, 
     &    0.0d0, .60d0, 0.0d0, .75d0, 0.0d0,.90d0,   1.e20,1.00d0/

      data phses /3*52500.d0,53500.d0,3*54500.d0,3*55000.d0, 55500.d0,
     &            5*56500.d0,60500.d0,  62500.d0,  47500.d0,49500.0d0/
      data phseh /19* 78500.d0,54500.0d0/
      data phsej /19*100500.d0,70500.0d0/
      data xmps /4*13000.d0,13500.d0,14000.d0,2*14500.d0,15000.d0/
      data rmaxs/4*2250.d0,2*3150.d0/
      data rmaxh/4*3600.d0,2*4920.d0/
      data ragis/6*200000.d0/
      data ragih/6*320000.d0/
      data rateh/4*.015d0,2*.0175d0/
      data rates/4*.015d0,2*.0180d0/
c inflation factor for personal credits (singles)
      data aifpc/5*1.0d0,1.02d0,3*1.042d0,3*1.052d0,1.0625d0,4*1.083d0,
     &           1.125d0,1.167d0,1.207d0,1.208333d0,1.2129032/
c arrays for Tax Table B through 1994 :Personal Tax Credit Percentages
      data Bsin/12001.0d0,1.0d0, 15001.0d0,.75d0,20001.0d0,.35d0,
     &          25001.0d0,.15d0, 48001.0d0,.10d0,1.e20,.0d0/
      data Bhead/19001.0d0,1.0d0,24001.0d0,.75d0,34001.0d0,.35d0,
     &           44001.0d0,.15d0,74001.0d0,.10d0,1.e20,.0d0/
      data Bjoin/24001.0d0,1.0d0, 30001.0d0,.75d0,40001.0d0,.35d0,
     &           50001.0d0,.15d0, 96001.0d0,.10d0,1.e20,.0d0/
c arrays for Tax Table B since 1995 :Personal Tax Credit Percentages
      data B95sin/12001.0d0,1.0d0,
     &  15001.0d0,.75d0,15501.0d0,.7d0 ,16001.0d0,.65d0,16501.0d0,.6d0 ,
     &  17001.0d0,.55d0,17501.0d0,.5d0 ,18001.0d0,.45d0,18501.0d0,.4d0 ,
     &  20001.0d0,.35d0,20501.0d0,.3d0 ,21001.0d0,.25d0,21501.0d0,.2d0 ,
     &  25001.0d0,.15d0,25501.0d0,.14d0,26001.0d0,.13d0,26501.0d0,.12d0,
     &  27001.0d0,.11d0,48001.0d0,.1d0 ,48501.0d0,.09d0,49001.0d0,.08d0,
     &  49501.0d0,.07d0,50001.0d0,.06d0,50501.0d0,.05d0,51001.0d0,.04d0,
     &  51501.0d0,.03d0,52001.0d0,.02d0,52501.0d0,.01d0,1.e20,.0d0 /
      data B95hed/19001.0d0,1.0d0,
     &  24001.0d0,.75d0,24501.0d0,.7d0 ,25001.0d0,.65d0,25501.0d0,.6d0,
     &  26001.0d0,.55d0,26501.0d0,.5d0 ,27001.0d0,.45d0,27501.0d0,.4d0,
     &  34001.0d0,.35d0,34501.0d0,.3d0 ,35001.0d0,.25d0,35501.0d0,.2d0,
     &  44001.0d0,.15d0,44501.0d0,.14d0,45001.0d0,.13d0,45501.0d0,.12d0,
     &  46001.0d0,.11d0,74001.0d0,.1d0 ,74501.0d0,.09d0,75001.0d0,.08d0,
     &  75501.0d0,.07d0,76001.0d0,.06d0,76501.0d0,.05d0,77001.0d0,.04d0,
     &  77501.0d0,.03d0,78001.0d0,.02d0,78501.0d0,.01d0,1.e20,.0d0 /
      data B95joi/24001.0d0,1.0d0,
     &  30001.0d0,.75d0,30501.0d0,.7d0,31001.d0,.65d0,31501.d0,.6d0,
     &  32001.0d0,.55d0,32501.0d0,.5d0,33001.d0,.45d0,33501.d0,.4d0,
     &  40001.0d0,.35d0,40501.0d0,.3d0,41001.d0,.25d0,41501.d0,.2d0,
     &  50001.0d0,.15d0,50501.0d0,.14d0,51001.d0,.13d0,51501.d0,.12d0,
     &  52001.0d0,.11d0,96001.0d0,.1d0,96501.d0,.09d0,97001.d0,.08d0,
     &  97501.0d0,.07d0,98001.0d0,.06d0,98501.d0,.05d0,99001.d0,.04d0,
     &  99501.0d0,.03d0,100001.0d0,.02d0,100501.d0,.01d0,1.e20,.0d0 /
c  for 1996 year
      data tab96s/2250.0d0,3.0d0,1.e20,4.50d0/
      data tab96h/3500.0d0,3.0d0,1.e20,4.50d0/
      data tab96m/4500.0d0,3.0d0,1.e20,4.50d0/
c  for 1997 year
      data tab97s/ 6250.0d0,3.0d0,1.e20,4.50d0/
      data tab97h/10000.0d0,3.0d0,1.e20,4.50d0/
      data tab97m/12500.0d0,3.0d0,1.e20,4.50d0/
c  for 1998 year
      data tab98s/ 7500.0d0,3.0d0,1.e20,4.50d0/
      data tab98h/12000.0d0,3.0d0,1.e20,4.50d0/
      data tab98m/15000.0d0,3.0d0,1.e20,4.50d0/
c  for 1999 year
      data tab99s/10000.0d0,3.0d0,1.e20,4.50d0/
      data tab99h/16000.0d0,3.0d0,1.e20,4.50d0/
      data tab99m/20000.0d0,3.0d0,1.e20,4.50d0/
c  for 2003-2008 year
      data tab03s/10000.0d0,3.0d0,1.e20,5.0d0/
      data tab03h/16000.0d0,3.0d0,1.e20,5.0d0/
      data tab03m/20000.0d0,3.0d0,1.e20,5.0d0/
c  for 2009-2010 year
      data tab09s/10000.0d0,3.0d0, 500000.0d0,5.0d0,1.e20,6.50d0/
      data tab09h/16000.0d0,3.0d0, 800000.0d0,5.0d0,1.e20,6.50d0/
      data tab09m/20000.0d0,3.0d0,1000000.0d0,5.0d0,1.e20,6.50d0/
c  for 2011-2014 year
      data tab11s/10000.0d0,3.0d0, 50000.0d0,5.0d0,100000.0d0,5.50d0,
     &           200000.0d0,6.0d0,250000.0d0,6.5d0,1.e20,6.7d0    /
      data tab11h/16000.0d0,3.0d0, 80000.0d0,5.0d0,160000.0d0,5.50d0,
     &           320000.0d0,6.0d0,400000.0d0,6.5d0,1.e20,6.7d0    /
      data tab11m/20000.0d0,3.0d0,100000.0d0,5.0d0,200000.0d0,5.5d0,
     &           400000.0d0,6.0d0,500000.0d0,6.5d0,1.e20,6.7d0   /
c  for 2015+ year
      data tab15s/10000.0d0,3.0d0, 50000.0d0,5.0d0,100000.0d0,5.50d0,
     &           200000.0d0,6.0d0,250000.0d0,6.5d0,500000.0d0,6.90d0,
     &                1.e20,6.99d0    /
      data tab15h/16000.0d0,3.0d0, 80000.0d0,5.0d0,160000.0d0,5.50d0,
     &           320000.0d0,6.0d0,400000.0d0,6.5d0,800000.0d0,6.90d0,
     &                1.e20,6.99d0    /
      data tab15m/20000.0d0,3.0d0,100000.0d0,5.0d0, 200000.0d0,5.5d0,
     &           400000.0d0,6.0d0,500000.0d0,6.5d0,1000000.0d0,6.9d0,
     &                1.e20,6.99d0   /
c maximum property tax credit allowed
      data prop/100.0d0,  215.0d0,350.0d0,425.0d0,3*500.0d0,3*350.0d0,
     &        5*500.0d0,5*300.0d0,200.0d0/
c  arrays for conn cap gains,interest,& dividends
      data tab/  19999.0d0, 0.0d0, 21999.0d0, .01d0 ,
     &           23999.0d0, .02d0, 27999.0d0, .03d0 ,
     &           29999.0d0, .04d0, 34999.0d0, .05d0 ,
     &           39999.0d0, .06d0, 49999.0d0, .075d0,
     &           99999.0d0, .08d0,    1.e20 , .09d0 /
      data tab84/49999.0d0, 0.0d0, 59999.0d0, .06d0 ,
     &           69999.0d0, .08d0, 79999.0d0, .1d0  ,
     &           99999.0d0, .12d0,     1.e20, .13d0 /
      data tab85/49999.0d0, 0.0d0, 53999.0d0, .01d0,
     &           57999.0d0, .02d0, 61999.0d0, .03d0,
     &           65999.0d0, .04d0, 69999.0d0, .05d0,
     &           73999.0d0, .06d0, 77999.0d0, .07d0,
     &           81999.0d0, .08d0, 85999.0d0, .09d0,
     &           89999.0d0, .10d0, 99999.0d0, .12d0,
     &           1.e20    , .13d0/
      data tab86/53999.0d0, 0.0d0, 57999.0d0, .01d0,
     &           61999.0d0, .02d0, 65999.0d0, .03d0,
     &           69999.0d0, .04d0, 73999.0d0, .05d0,
     &           77999.0d0, .06d0, 81999.0d0, .07d0,
     &           85999.0d0, .08d0, 89999.0d0, .09d0,
     &           99999.0d0, .11d0,  1.e20   , .12d0/
      data tab89/53999.0d0, 0.0d0,  55999.0d0, .01d0,
     &           57999.0d0, .02d0,  59999.0d0, .03d0,
     &           61999.0d0, .04d0,  65999.0d0, .05d0,
     &           69999.0d0, .06d0,  73999.0d0, .07d0,
     &           77999.0d0, .08d0,  81999.0d0, .09d0,
     &           85999.0d0, .10d0,  89999.0d0, .11d0,
     &           99999.0d0, .13d0,  1.e20    , .14d0/
      data tab91/53999.0d0, 0.0d0  , 55999.0d0, .0075d0,
     &           57999.0d0, .015d0 , 59999.0d0, .020d0 ,
     &           61999.0d0, .0275d0, 65999.0d0, .035d0 ,
     &           69999.0d0, .04d0  , 73999.0d0, .0475d0,
     &           77999.0d0, .055d0 , 81999.0d0, .06d0  ,
     &           85999.0d0, .0675d0, 89999.0d0, .075d0 ,
     &           99999.0d0, .0875d0,  1.e20   , .095d0/
      data reic/2*.3d0,.25d0,3*.275d0/
      rt  = 0.
      mst = data(2)
      sep = data(3)
c  AGI
      subrac=data(22)+xif(law.le.1993,data(26))
      agi=comnew(2)
      if(law.ge.1991)agi=agi-subrac
c Social Security Benefits are not taxable for
c mst = 2,5,4,7 and comnew(2)< $60K; for mst=1,3,6 and comnew(2)< $50K
c if comnew(2) is above , ssb are phased out.
c
      if(law.ge.1985.and.comnew(79).gt.0) then
        if ((agi.lt.60000.and.(mst.eq.2.or.mst.eq.4.or.mst.eq.7)).or.
     &      (agi.lt.50000.and.(mst.eq.1.or.mst.eq.3.or.mst.eq.6))) then
            agi=agi-comnew(79)
        else
           if(mst.eq.1.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
              excl = 25000.
           elseif(mst.eq.2) then
              excl = 32000.
           elseif(mst.eq.3.or.mst.eq.6) then
              excl = 0.
           endif
           if(law.le.1999) then
               agi = agi -  max(0.0d0,comnew(79) - 0.5*
     &            min(0.5*max(0.0d0,data(159)-.5*data(91)-
     &                        comnew(17)- excl),.5*data(91)))
           else
               if(excl.gt.0) then
		  agi = agi - (comnew(79) - .25 * min(data(91),excl))
               endif
           endif
        endif
      endif
c Exemptions
      if(law.le.1990)exemp=(data(7)+data(9)+data(10))*100.
c exemptions after 1991 based on agi and marital status
c  single exemption 1991
      if(law.ge.1991) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)then
          if(law.le.1999) then
             exemp=twn(12000-(agi-24000),0.0d0,12000.0d0)
          else if(law.eq.2000.and.mst.eq.1) then
	     exemp=twn(12250-(agi-24500),0.0d0,12250.0d0)
          else if(law.eq.2001.and.mst.eq.1) then
             exemp=twn(12750-(agi-25500),0.0d0,12750.0d0)
          else if(law.eq.2002.and.mst.eq.1) then
             exemp=twn(12500-(agi-25000),0.0d0,12500.0d0)
          else if(law.ge.2003.and.law.le.2006.and.mst.eq.1) then
             exemp=twn(12625-(agi-25250),0.0d0,12625.0d0)
          else if(law.eq.2007.and.mst.eq.1) then
             exemp=twn(12750-(agi-25500),0.0d0,12750.0d0)
c Singles 2008+
          else if(law.ge.2008.and.mst.eq.1) then
	    xmp = xmps(law) 
   	    exemp = twn(xmp-(agi-2*xmp),0.0d0,xmp)
	  else if(law.ge.2000.and.sep.eq.2) then
            exemp=twn(12000-(agi-24000),0.0d0,12000.0d0)
          endif
c head of household exemption 1991
        elseif(mst.eq.4.or.mst.eq.7)then
          exemp=twn(19000-(agi-38000),0.0d0,19000.0d0)
c  married filing jointly or widower exemption 1991
        else
	  exemp=twn(24000-(agi-48000),0.0d0,24000.0d0)
        endif
      endif
c The scheduled increases will resume beginning with the 2012 taxable year
c (for Personal Exemptions and Credits)
c
c Cap Gains, Dividends, and Interest Liability
      gain = max(comnew(6),0.0d0)
c 1987-1988 Long-Term Capital Gains are reported at 100% in Federal tax returns,
c a 60% deduction is allowed at CT tax returns
      if(law.eq.1987.or.law.eq.1988) then
         if(data(68).le.0.and.gain.gt.0)gain=gain-.6*(data(70)+data(68))
	 if(data(68).gt.0.and.data(70).gt.0) gain = gain - .6*data(70)
      endif
      gain = gain +data(18)
      if(law.le.1990) then
        cgtax=max(0.0d0,(gain-exemp)*.07)
      else if(law.eq.1991) then
        cgtax=max(0.0d0,min(.034*agi,
     &               (gain-100.*(data(7)+data(9)+data(10)))*.0475))
      endif
      divint=data(12)+data(14)
c Calculation of Tax
      if(law.lt.1983) then
         call cttab(tab  ,10,agi,data(12),divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else if(law.eq.1983) then
         call cttab(tab  ,10,agi,divint,divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else if(law.eq.1984) then
         call cttab(tab84,6,agi,divint,divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else if(law.eq.1985) then
         call cttab(tab85,13,agi,divint,divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else if(law.ge.1986.and.law.le.1988) then
         call cttab(tab86,12,agi,divint,divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else if(law.ge.1989.and.law.le.1990) then
         call cttab(tab89,14,agi,divint,divtax,rt)
         taxinc = gain + divint
         statax=cgtax+divtax
      else
         taxinc= max(0.0d0,agi - exemp)
	 if(law.ge.1991.and.law.le.1995)then
            rt=0.045
            if(law.eq.1991) then
              call cttab(tab91,14,agi,divint,divtax,rt)
              rt=0.015
            endif
            xtax = taxinc * rt
         elseif(law.eq.1996) then
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab96s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab96h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab96m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
         elseif(law.eq.1997) then
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab97s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab97h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab97m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
         elseif(law.eq.1998) then
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab98s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,
     &data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab98h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab98m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
         elseif(law.ge.1999.and.law.le.2002) then
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab99s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab99h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab99m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
         elseif(law.ge.2003.and.law.le.2008) then
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab03s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab03h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab03m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,data)
         elseif(law.ge.2009.and.law.le.2010) then
	    if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &       call look(tab09s,taxinc,3,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.4.or.mst.eq.7)
     &       call look(tab09h,taxinc,3,n,xtax,1.0d00,0.0d0,rt,data)
            if(mst.eq.5.or.mst.eq.2)
     &       call look(tab09m,taxinc,3,n,xtax,1.0d00,0.0d0,rt,data)
         elseif(law.ge.2011) then
	    if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
              if(law.le.2014) then
                call look(tab11s,taxinc,6,n,xtax,1.0d00,0.0d0,rt,data)
              else
                call look(tab15s,taxinc,7,n,xtax,1.0d00,0.0d0,rt,data)
              endif 
c 2011 3% tax rate phase out add-back - stax
              if(mst.eq.1) then
	        stax = min(200.0d0,.03*1000*max(0.0d0,agi - 56500)/5000)
	      else
      	        stax = min(200.0d0,.03*1000*max(0.0d0,agi - 50250)/2500)
              endif
c 2011 Tax Recapture for Taxpayers with Higher AGI - rtax
              rtax = min(rates(law)*max(0.d0,agi-ragis(law)),rmaxs(law))
	    endif
            if(mst.eq.4.or.mst.eq.7) then
              if(law.le.2014) then
         	call look(tab11h,taxinc,6,n,xtax,1.0d00,0.0d0,rt,data)
              else
         	call look(tab15h,taxinc,7,n,xtax,1.0d00,0.0d0,rt,data)
              endif
c 2011 3% tax rate phase out add-back - stax
	      stax = min(320.d0,.03*1600*max(0.0d0,agi - 78500)/4000)
c 2011 Tax Recapture for Taxpayers with Higher AGI - rtax
              rtax = min(rateh(law)*max(0.d0,agi-ragih(law)),rmaxh(law))
            endif
            if(mst.eq.5.or.mst.eq.2) then
              if(law.le.2014) then
                call look(tab11m,taxinc,6,n,xtax,1.0d00,0.0d0,rt,data)
              else 
                call look(tab15m,taxinc,7,n,xtax,1.0d00,0.0d0,rt,data)
              endif
c 2011 3% tax rate phase out add-back - stax
	      stax = min(400.0d0,.03*2000*max(0.0d0,agi - 100500)/5000)
c 2011 Tax Recapture for Taxpayers with Higher AGI - rtax
      	      rtax = min(rates(law)*max(0.0d0,agi-2*ragis(law)),
     &	     2*rmaxs(law))
            endif
	    xtax = xtax + stax + rtax
         endif
      endif
c Personal Tax Credits
c credp - percentage rate---
      if(law.ge.1991) then
       if(law.ge.1991.and.law.le.1994) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)
     &    credp=tablki(Bsin,6,agi,data)
        if(mst.eq.4.or.mst.eq.7) credp=tablki(Bhead,6,agi,data)
        if(mst.eq.2.or.mst.eq.5) credp=tablki(Bjoin,6,agi,data)
       elseif(law.ge.1995) then
        if(mst.eq.1) then 
     	   credp=tablki(B95sin,29,agi/aifpc(law),data)
        else if(mst.eq.4.or.mst.eq.7) then
           credp=tablki(B95hed,29,agi,data)
        else
           credp=tablki(B95joi,29,agi*sep,data)
        endif
       endif
       ytax=xtax*credp
       inctax=xtax-ytax
       statax=inctax
      endif
      if(law.eq.1991) statax = statax + cgtax + divtax
c---------------------------
      sep=data(3)
      amcred =0.
      if(law.ge.1993.and.data(81).gt.0.) then
         xprefs=comnew(69)-subrac
         if(mst.eq.3.or.mst.eq.6.and.xprefs.gt.165000.) then
           if(xprefs.gt.255000.)then
             xprefs=xprefs+22500.
           else
             xprefs=xprefs+.25*(xprefs-165000.)
           endif
         endif
         xemp=sorm(mst,33750.0d0,45000.0d0/sep)
         xln9=max(0.0d0,xprefs-sorm(mst,112500.0d0,150000.0d0/sep))*.25
         xemp=max(0.0d0,xemp-xln9)
         xln11=max(0.0d0,xprefs-xemp)
         if(xln11.gt.0.) then
           if(xln11.gt.(175000./sep)) then
             xln12=(45500./sep)+(xln11-175000.)*.28-xif(law.ge.1994,
     &        3500.0d0/sep)
           else
             xln12=xln11*.26
           endif
           if(law.le.1993) then
             amt=max((xln12*.23)-statax,0.0d0)
           else if(law.ge.1994) then
             amt    = max(min(xln12*.19,xprefs*.05)-inctax,0.0d0)
c amcred - Adjusted Net Connecticut Minimum Tax Credit since 1994
c line 7 Form CT-1040 in 1994
             amcred = min(xln12*.19,max((-amt),0.0d0))
           endif
         else
           amt=0.
         endif
         statax = max(statax - amcred,0.0d0)
         statax=  max(statax + amt   ,0.0d0)
      endif
c Credit for property taxes paid on your primary residence and/or
c motor vehicle : since 1996 year and not more than $100
c $500 in 2000, $425 in 1999, $350 in 1998, $215 in 1997
      pcred=0.
      if(law.ge.1996)  then
       pcred=min(prop(law),data(51))
c Credit for property taxes paid is subject to limitations since 1997
       if(law.ge.1997) then
        if(mst.eq.1) then
	   phse = phses(law)
        else if(mst.eq.4.or.mst.eq.7) then
	   phse = phseh(law)
        else
           phse = phsej(law)/data(3)
        endif
	agix = max(0.0d0,agi)
	do 1001 i = 1,7
        prop2(1,i) = phse + (i-1)*10000   
1001    continue
        pct = tablki(prop2,8,agix,data)
c Property Tax Credit Limitation
        pcred = pcred - pct*pcred
       endif
      endif
      statax=max(0.0d0,statax-pcred)
c New in 2011 - Connecticut EITC
      earncr = 0.
      if(law.ge.2011.and.law.le.2016) earncr = reic(law)*comnew(59)
      statax = statax - earncr
      credit = pcred + amcred + earncr
      return
      end
c
      subroutine cttab(tab,n,agi,div,statax,rate)
      implicit double precision (A-H,O-Z)
      dimension tab(2,n)
      statax=0.
      do 10 i=1,n
      rt=tab(2,i)
      if(rt.ge..15) then
91234 write(0,*)'TAX RATE ERROR IN CTTAX'
      continue
      endif 
      if(agi .le. tab(1,i)) goto 20
10    continue
      i=n
20    continue
      statax=statax+(rt*div)
      rate=rt
      return
      end
c
c     DELAWARE
c     State 8
c
c     Updated through 2016
      subroutine detax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
c      dimension tab99(8,2),tab00(7,2),tab98(7,2)
      dimension tab99(7,2),tab00(6,2),tab98(6,2),tab09(7,2),tab12(7,2)
      dimension tab(2,17),tab77(17),tab79(17),tab80(17),tab14(7,2)
      dimension tab85(17),tab86(17),tab87(17),tab88(17),tab96(17)
      dimension data(255),comnew(255),xmp(1977:2016,3),ded(1977:1986),
     & xcoef(1991:1997),aif92(1992:2012),chlim(1999:2016),pns(1977:2016)
     &,aif13(2013:2017)
      data pns/22*3000.0d0,5000.0d0,17*12500.0d0/
      data chlim/4*720.0d0,14*1050.0d0/
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/
      data aif92/
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.2120d0,
     &  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.3950d0,
     &  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.6680d0,
     &2*1.6955d0, 1.7365d0/
      data xcoef/1.,1.05250d0,1.08450d0,1.1180d0,1.1470d0,1.17950d0,
     & 1.2120d0/
c Rates change, brackets don't.  Later these rates will be substituted
c  into the "tab" array(up to 1998).
      data tab / 1000.0d0, 0.0d0,  2000.0d0, 0.0d0, 3000.0d0, 0.0d0,
     &           4000.0d0, 0.0d0,  5000.0d0, 0.0d0, 6000.0d0, 0.0d0,
     &           8000.0d0, 0.0d0, 10000.0d0, 0.0d0,15000.0d0, 0.0d0,
     &          20000.0d0, 0.0d0, 25000.0d0, 0.0d0,30000.0d0, 0.0d0,
     &          40000.0d0, 0.0d0, 50000.0d0, 0.0d0,75000.0d0, 0.0d0,
     &         100000.0d0, 0.0d0,     1.e20, 0.0d0/
c     data tab98 /   2000., 0.,  5000., 3.1, 10000., 4.86,
c    & 20000., 5.8, 25000., 6.2,30000., 6.44,
c    & 1.e20, 6.9/
c     data tab99 /   2000., 0.,  3000., 2.5,  5000., 2.6,
c    & 10000., 4.3, 20000., 5.2, 25000., 5.6, 60000., 5.95,
c    & 1.e20, 6.4/
c     data tab00 /   2000., 0.,   5000., 2.2,
c    & 10000., 3.9, 20000., 4.8, 25000., 5.2, 60000., 5.55,
c    & 1.e20, 5.95/
c 1977
      data tab77/1.6d0,2.2d0,3.3d0, 4.4d0, 5.5d0, 6.6d0, 7.7d0,
     &         3*8.8d0,9.3d0,9.9d0,12.1d0,13.2d0,15.4d0,16.5d0, 19.8d0/
c 1979
      data tab79/1.5d0 , 2.1d0, 3.15d0, 4.3d0, 5.35d0, 6.4d0 ,
     &           7.45d0, 8.4d0, 8.5d0 , 8.6d0, 9.05d0, 9.65d0,
     &          11.55d0,12.8d0,14.45d0,15.5d0,16.65d0/
c 1980
      data tab80/1.4d0, 2.0d0,3.0d0,4.2d0,5.2d0, 6.2d0, 7.2d0,
     &           8.0d0, 8.2d0,8.4d0,8.8d0,9.4d0,11.0d0,12.2d0,
     &        3*13.5d0/
c 1985
c      data tab85/1.3d0,1.8d0,2.6d0,3.8d0,4.7d0,5.6d0, 6.5d0,
c     &           7.2d0,7.4d0,7.6d0,7.9d0,8.5d0,9.9d0,11.0d0,
c     &        3*12.2d0/
c 1985
      data tab85/1.3d0,1.8d0,2.6d0,3.8d0,4.7d0,5.6d0, 6.5d0,
     &           7.2d0,7.4d0,7.6d0,7.9d0,8.5d0,9.9d0,
     &        4*10.7d0/
c 1986
      data tab86/1.2d0,1.6d0,2.4d0,3.5d0,4.3d0,5.1d0,  5.9d0,
     &           6.6d0,6.7d0,6.9d0,7.2d0,7.7d0,9.0d0,4*9.7d0/
c 1987
      data tab87/1.0d0,1.4d0,2.2d0,3.2d0,3.9d0,4.6d0,  5.4d0,
     &           6.0d0,6.1d0,6.3d0,6.5d0,7.0d0,8.2d0,4*8.8d0/
c 1988
      data tab88/2*0.0d0,3.1d0,2*3.2d0,3*5.0d0,2*6.0d0,
     &             6.6d0,7.0d0,  7.6d0,4*7.7d0/
c 1996
      data tab96/0.0d0,0.0d0 , 3.1d0,2*3.2d0,3*5.0d0,2*6.0d0,
     &           6.4d0,6.66d0, 7.1d0,4*7.1d0/
c 1998
      data tab98 /   3000.0d0, 3.10d0, 8000.0d0, 4.860d0,
     & 18000.0d0, 5.80d0, 23000.0d0, 6.20d0,28000.0d0, 6.440d0,
     & 1.e20, 6.90d0/
c 1999
      data tab99 /   1000.0d0, 2.50d0,  3000.0d0, 2.60d0, 8000.0d0,
     & 4.30d0, 18000.0d0, 5.20d0, 23000.0d0, 5.60d0, 58000.0d0,
     & 5.950d0,1.e20, 6.40d0/
c 2000
      data tab00 /   3000.0d0, 2.20d0,  8000.0d0, 3.90d0,18000.0d0,
     & 4.80d0, 23000.0d0, 5.20d0, 58000.0d0, 5.550d0, 1.e20, 5.950d0/
c 2009-2011
      data tab09 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,
     & 5.550d0,1.e20, 6.950d0/
c 2012-2013
       data tab12 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,
     & 5.550d0,1.e20, 6.750d0/
c 2014+
       data tab14 /   2000.0d0, 0.0d0,  5000.0d0, 2.20d0,10000.0d0,
     & 3.90d0, 20000.0d0, 4.80d0, 25000.0d0, 5.20d0,60000.0d0,
     & 5.550d0,1.e20, 6.60d0/
      data xmp/8*600.0d0,800.0d0,2*1000.0d0,8*1250.0d0,21*0.0d0,
     &                   11*1.0d0,29*0.0d0,
     &                   10*0.0d0,2*.250d0,28*.50d0/
      data ded/10*.20d0/
      do 20 i=1,17
         if(law.eq.1977.or.law.eq.1978) tab(2,i)=tab77(i)
         if(law.eq.1979) tab(2,i)=tab79(i)
         if(law.ge.1980.and.law.le.1984) tab(2,i)=tab80(i)
         if(law.eq.1985) tab(2,i)=tab85(i)
         if(law.eq.1986) tab(2,i)=tab86(i)
         if(law.eq.1987) tab(2,i)=tab87(i)
         if(law.ge.1988.and.law.le.1995) tab(2,i)=tab88(i)
         if(law.eq.1996) tab(2,i)=tab96(i)
20    continue
      rt=0.
      mst = data(2)
      phas92=100000./data(3)
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/data(3)
      if(law.ge.2013) 
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)
c   AGI
c    can't add fed tax refund or subtract interest on US obligations
c    adjustment for poor and elderly/can't calculate for disabled
      agi=comnew(2)
c Social Security Benefits and State Tax refund are not taxable
      agi=agi-comnew(79)-data(22)
      texp=data(7)
      bexp=data(9)+data(10)
      penson=data(20)+data(72)
      penexc = 0.
      if(data(9).lt.1.) then
c under 60 pnsion exclusion (line 34 in 2006)
       penexc = min(data(7)*2000.0d0,penson)
      else if(data(9).eq.1) then
       penexc = min(pns(law),penson+.5*(data(14)+data(12)+
     &  max(0.0d0,comnew(6))+
     &  max(0.0d0,data(73))))
c 60 or over pension exclusion (line 34 in 2006)
      else
       penexc = min(2*pns(law),penson+data(14)+data(12)+
     &  max(0.0d0,comnew(6))+ max(0.0d0,data(73)))
      endif
      penexc = max(0.0d0,penexc)
      agi = agi - penexc
c exclusion for those 60 and over  (line 39 in 2006)
      if(law.ge.1984.and.data(9).gt.0.and.comnew(37).lt.2500*data(9)
     &.and.agi.le.10000*data(9))  agi= agi - 2000.*data(9)
c     DEDUCTIONS
c     when 1987 data is in use; after 1988 separate filers are allowed
c     different passive real estate losses than fed
      mst=data(2)
      if(law.le.1987) then
        stded=min(data(7)*1000./data(3),.1*max(0.0d0,agi))
      else if(law.ge.1988.and.law.le.1998) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then
          stded=1300.
        else
          stded=(1600./data(3))
        endif
      else if(law.eq.1999) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then
          stded=3250.
        else
          stded=(4000./data(3))
        endif
      else if(law.ge.2000) then
        stded = 3250. * data(7)
      endif
c additional standard deduction for old people or blind
      if(law.ge.1987.and.law.le.1998) then
         stded=stded+(bexp*1000.)
      elseif (law.ge.1999) then
         stded=stded+(bexp*2500.)
      endif
c Itemized deductions
      xitded = max(0.0d0,comnew(30)-data(50))
      if(law.ge.1981) xitded = xitded+data(34)
      if(law.le.1986) then
          ylimi = ded(law)
          char = data(58)+data(59)+data(60)
          xitded = xitded-max(char-ylimi*max(0.0d0,agi),0.0d0)
      endif
      if(law.eq.1987) xitded = xitded * 1.12
      if(agi.gt.phas92.and.law.ge.1991) then
          reduce = min(.8*xitded,.03*(agi-phas92))
	  if(law.eq.2006.or.law.eq.2007) reduce = 2*reduce/3
	  if(law.eq.2008.or.law.eq.2009) reduce = reduce/3
	  if(law.ge.2010.and.law.le.2012) reduce = 0
          xitded = xitded-reduce
      endif
      ided = data(4)
      if(ided.eq.-2.and.law.eq.1999) xitded=0
      deduc = max(stded,xitded)
c A taxpayer can elect to use the standard deduction even he uses
c itemized deductions in the Federal law.
c     EXEMPTIONS
      num=comnew(68)
      if(law.eq.1989)num=num+data(9)
      exemp = 0.
      if(law.le.1987) then
       exemp=(num*xmp(law,1))+twn(comnew(1),0.0d0,300.*texp)
c since 1996 only personal exemption credit exists, no exemptions
      else if(law.ge.1988.and.law.le.1995) then
        exemp=(num*xmp(law,1))
      endif
      taxinc = max(0.0d0,agi - deduc - exemp)
c According to the Tax Table, taxes for taxable income 0-$2000 are 0
c for all income levels
      if(law.ge.1997.and.law.le.2008) taxinc = max(0.0d0,taxinc - 2000)
      if(mst.eq.2.and.agi.gt.0) then
        agih = max(data(85),data(86))+.5*(agi - data(11))
        agiw = agi-agih
c        xitdh = xitded*agih/agi
c        xitdw = xitded-xitdh
c        dedh = max(.5*stded,xitdh)
c        dedw = max(.5*stded,xitdw)
         dedh = deduc*agih/agi
         dedw = deduc - dedh
        taxinh=max(0.0d0,agih-dedh-.5*exemp)
        taxinw=max(0.0d0,agiw-dedw-.5*exemp)
        if(law.ge.1997.and.law.le.2008) then
          taxinh=max(0.0d0,taxinh- 2000.)
          taxinw=max(0.0d0,taxinw -2000.)
        endif
      endif
      if(law.le.1996) then
          call look(tab,taxinc,17,n,statax,1.0d00,0.0d0,rt,data)
          if(mst.eq.2.and.agi.gt.0) then
            call look(tab,taxinh,17,n,stath,1.0d00,0.0d0,rt,data)
            call look(tab,taxinw,17,n,statw,1.0d00,0.0d0,rt,data)
            statax = min(statax,stath+statw)
          endif
      else if(law.eq.1997.or.law.eq.1998) then
          call look(tab98,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
          if(mst.eq.2.and.agi.gt.0) then
            call look(tab98,taxinh,6,n,stath,1.0d0,0.0d0,rt,data)
            call look(tab98,taxinw,6,n,statw,1.0d0,0.0d0,rt,data)
            statax = min(statax,stath+statw)
          endif
      else if(law.eq.1999) then
           call look(tab99,taxinc,7,n,statax,1.0d0,0.0d0,rt,data)
           if(mst.eq.2.and.agi.gt.0) then
             call look(tab99,taxinh,7,n,stath,1.0d0,0.0d0,rt,data)
             call look(tab99,taxinw,7,n,statw,1.0d0,0.0d0,rt,data)
             statax = min(statax,stath+statw)
           endif
      else if(law.ge.2000.and.law.le.2008) then
          call look(tab00,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
          if(mst.eq.2.and.agi.gt.0) then
            call look(tab00,taxinh,6,n,stath,1.0d0,0.0d0,rt,data)
            call look(tab00,taxinw,6,n,statw,1.0d0,0.0d0,rt,data)
            statax = min(statax,stath+statw)
          endif
      else if(law.ge.2009.and.law.le.2011) then
          call look(tab09,taxinc,7,n,statax,1.0d0,0.0d0,rt,data)
	  if(mst.eq.2.and.agi.gt.0) then
            call look(tab09,taxinh,7,n,stath,1.0d0,0.0d0,rt,data)
            call look(tab09,taxinw,7,n,statw,1.0d0,0.0d0,rt,data)
            statax = min(statax,stath+statw)
          endif
      else if(law.ge.2012.and.law.le.2013) then
          call look(tab12,taxinc,7,n,statax,1.0d0,0.0d0,rt,data)
	  if(mst.eq.2.and.agi.gt.0) then
            call look(tab12,taxinh,7,n,stath,1.0d0,0.0d0,rt,data)
            call look(tab12,taxinw,7,n,statw,1.0d0,0.0d0,rt,data)
             statax = min(statax,stath+statw)
          endif
      else if(law.ge.2014) then
          call look(tab14,taxinc,7,n,statax,1.0d0,0.0d0,rt,data)
	  if(mst.eq.2.and.agi.gt.0) then
            call look(tab14,taxinh,7,n,stath,1.0d0,0.0d0,rt,data)
            call look(tab14,taxinw,7,n,statw,1.0d0,0.0d0,rt,data)
            statax = min(statax,stath+statw)
          endif
      endif
c Child Care Credit since 1987
      chcr=comnew(53)*xmp(law,3)
      if(law.ge.1999) chcr = min(chcr,chlim(law))
      cred = 0.
      if(law.ge.1977)cred = min(5.*data(38),200.0d0)
c- since-1996-personal exemption credit----
      pecred = 0.
      if(law.ge.1996.and.law.le.1999) then
         pecred = (num + data(9))*100.
      else if(law.ge.2000) then
         pecred = (num + data(9))*110.
      endif
c since 2006, EITC - non-refundable
      earncr = 0.
      if(law.ge.2006) earncr = .2*comnew(59)
      credit = chcr + cred + pecred + earncr
      statax=max(0.0d0,statax-credit)
      return
      end
c
c  DISTRICT OF COLUMBIA
c  State 9
c  Status: Updated through 2016
      subroutine dctax(data,comnew, statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      common/times/zitem,ptax,txrate,h
      dimension prop1(2,7), prop2(2,5), xtra(1987:2016)
      dimension ylowj(0:4,1987:2016),xmp(1977:2016)
      dimension ylows(0:2,1987:2016), ylowh(0:2,1987:2016)
      dimension data(255),comnew(255),aif92(1992:2012)
      dimension tab77(2,10), tab87(2,3), tab88(2,3)
     &,tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab12(2,4)
     &,tab15(2,5),tab16(2,6) 
      dimension crmax(2015:2016),amax(2015:2016),ymax(2015:2016)
      dimension prop(2014:2016)
      integer dx2
      data crmax /  503.d0,  506.d0/
      data amax  /24040.d0,24254.d0/
      data ymax  /18111.d0,18292.d0/
      data prop  /2*40000.d0,50000.d0/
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
      data aif92/
     &   1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.212d0,
     &   1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.395d0,
     &   1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.668d0,
     & 2*1.6955d0, 1.7365d0/
      data xmp/
     &   10*750.0d0,  885.0d0, 1025.0d0, 1160.0d0, 1270.0d0,15*1370.0d0,
     &   2*1500.0d0,6*1675.d0, 1725.0d0, 2*1775.0d0/
      data prop1 /
     &    3000.0d0, .015d0, 5000.0d0, .02d0 ,  7000.0d0, .025d0,
     &   10000.0d0, .030d0,15000.0d0, .035d0, 20000.0d0, .040d0,
     &       1.e20,1.0d0/
      data prop2 /
     &    5000.0d0, .010d0, 10000.0d0, .015d0, 15000.0d0,.020d0,
     &   20000.0d0, .025d0,     1.e20,1.0d0/
c     starting points for low income credit
c low income credit numbers for 1998 are only guessed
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
     &           353.0d0,  331.0d0,   311.0d0,  289.0d0,  269.0d0/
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
     & 133.0d0, 125.0d0, 115.0d0,  133.0d0, 127.0d0, 117.0d0/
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
     & 129.0d0, 119.0d0,111.0d0,  133.0d0, 123.0d0, 115.0d0/
c ylowrt for 1989 should be 51
      data xtra/ 60.9d0,   54.0d0,   51.0d0,  45.0d0, 48.0d0, 57.0d0,
     &           57.0d0,   63.0d0,   69.0d0,  72.0d0, 78.0d0, 85.0d0,
     &           86.0d0,   84.0d0, 2*77.0d0,2*85.0d0, 93.0d0, 81.0d0,
     &          114.0d0,2*119.0d0,2*120.0d0,126.0d0,3*109.0d0,92.0d0/
      rt=0.
      mst = data(2)
      sep = data(3)
C  AGI
      if(law.le.1981) then
        addit=divexc(data,comnew,law)+comnew(12)+comnew(14)+data(30)
        subtra=comnew(78)+data(22)+data(26)
        agi=comnew(2)+addit-subtra
      else
        agi=comnew(2)-data(22)
        if(law.ge.1982.and.law.le.1986) agi = agi + comnew(32)
        if(law.ge.1984)agi=agi-comnew(79)
c  government employee pension exclusion
c (TaxSim does not use this exclusion if a pension is 
c  specifically from government)
c     if(law.ge.1986) agi = agi - min(3000.*data(9),data(72)+data(20))
      endif
c  Standard Deduction
      if(law.le.1981) then
        stded = twn(.1*agi,0.0d0,1000/sep)
      else if(law.ge.1982.and.law.le.1986) then
        stded = 1000/sep
      else if(law.ge.1987.and.law.le.2005) then
        stded = 2000/sep
      else if(law.eq.2006.or.law.eq.2007) then
        stded = 2500/sep
      else if(law.eq.2008.or.law.eq.2009) then
        stded = 4000/sep + min(data(51),data(7)*500.)
      else if(law.ge.2010.and.law.le.2012) then
        stded = 4000/sep
      else if(law.eq.2013) then
        stded = 4100/sep
      else if(law.eq.2014) then
        stded = 4150/sep
      else if(law.ge.2015) then
        if(mst.eq.2.or.mst.eq.5) then
	  stded = 8350.
        else if(mst.eq.4.or.mst.eq.7) then
	  stded = 6500.
        else
	  stded = 5200.
        endif
      endif
c  Itemized Deductions
      xitded = 0.
      if(comnew(26).gt.0..and.comnew(30).gt.0) then
       if(law.le.1981) then
        xitded=comnew(24)-max(comnew(23)-.15*max(agi,0.0d0),0.0d0)
     &   -data(60)-data(65)
       else
        xitded=max(0.0d0,comnew(24)-data(50)*comnew(24)/comnew(30))
       endif
      endif
c  Taxpayer MUST itemize deductions if he itemized on his Fed Return
      ided = data(4)
      if(ided.eq.-2.and.law.eq.1999) xitded=0
      deduc = max(xitded,stded)
c  Exemptions
c  exemptions equal to exemptions of irs code with modifications
      amnt=xmp(law)
      exemp=(data(7)+data(8)+data(9)+data(10))*amnt
      if(mst.eq.4.or.mst.eq.7)exemp= exemp+ amnt
c 2015+ Exemption phaseout
      if(law.ge.2015) then
         exmphl = 150000.
         ratio = min(1.0d0,.02*max(0.0d0,agi-exmphl)/(2500/sep))  
         amphs =  ratio * exemp
	 exemp = exemp - amphs
      endif
c  Taxable Income
      taxinc=max(0.0d0,agi-deduc-exemp)
      if(law.le.1986) then
        call look(tab77,taxinc,10,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.eq.1987) then
        call look(tab87,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.1988.and.law.le.1999) then
        call look(tab88,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.eq.2000) then
        call look(tab00,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.eq.2005) then
        call look(tab05,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.eq.2006) then
        call look(tab06,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.2007.and.law.le.2011) then
        call look(tab07,taxinc,3,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.2012.and.law.le.2014) then
        call look(tab12,taxinc,4,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.eq.2015) then
        call look(tab15,taxinc,5,n,statax,1.0d0,0.0d0,rt,data)
      else if(law.ge.2016) then
        call look(tab16,taxinc,6,n,statax,1.0d0,0.0d0,rt,data)
      endif
      if(mst.eq.2.and.agi.gt.0) then
        agih = max(data(85),data(86)) + (agi-data(11))/2.
        agiw = agi-agih
        exemph=exemp*agih/agi
        exempw=exemp-exemph
        stdedh=stded*agih/agi
        stdedw=stded - stdedh
        xitdh= xitded*agih/agi
        xitdw= xitded-xitdh
      call dcstax(law,agih,agiw,stdedh,stdedw,exemph,exempw,taxst,data)
      call dcstax(law,agih,agiw,xitdh,xitdw,exemph,exempw,taxit,data)
        statax = min(statax,taxit,taxst)
      endif
c  Credits
      credit = 0.
c  Credit for D.C. campaign contributions through 1988
      polcr=0.
      if(law.le.1982) then
        polcr=twn(.5*comnew(25),0.0d0,25.*data(7))
      elseif(law.ge.1983.and.law.le.1988) then
        polcr=twn(.5*comnew(25),0.0d0,50.*data(7))
      endif
c  Credit for child care expenses 6% of employment related expenses
c  for years ..-1980,
c  30% of the credit allowed on the Federal form for 1981-1988
c  32% of the credit allowed on the Federal form for 1989-1999
      chcr = 0.
c  if(law.le.1981) chcr = .06*comnew(76)
      if(law.ge.1982.and.law.le.1988) then
         chcr = comnew(176)*.3
      else
         chcr = comnew(176)*.32
      endif
c  refund credit  property tax credit
      pcred = 0.
      ptax = 0.
      nqu = 0
      if(mst.eq.2.and.data(9)+data(10).gt.1.d0) nqu = 1
      if(mst.ne.2.and.data(9)+data(10).gt.0.d0) nqu = 1
      if(law.le.2013.and.hy.le.20000) then
           ptax=max(.15*data(160),data(51))
           if(nqu.gt.0) then
c          pcred=max(0.0d0,
c     &     (ptax-tablki(prop2,5,hy,data)*hy))
c to avoid notches we interpolate % of household income
             pcred = max(0.0d0,ptax - hy*(1 + hy/20000)/100)
           else if(ngu.eq.0) then  
c          pcred=max(0.0d0,
c     &     (ptax-tablki(prop1,7,data(159),data)*data(159)))
             pcred = max(0.0d0,ptax - hy*(1.5 + hy/8000)/100)
             if(hy.lt.3000) then
               pcred=.95*pcred
             else
               pcred=.75*pcred
             endif
           endif 
	   pcred = min(750.0d0,pcred)
      else if(law.ge.2014) then
           ptax=max(.2*data(160),data(51))
	   agix = max(0.0d0,comnew(2))
           if((nqu.eq.1.and.agix.le.60000.0d0).or.
     &	      (nqu.eq.0.and.agix.lt.25000.0d0)) 
     &          pcred = max(0.0d0,ptax - .03*agix)
           if(nqu.eq.0.and.agix.ge.25000.0d0.and.agix.le.prop(law)) 
     &	        pcred = max(0.0d0,ptax - .04*agix) 
	   pcred = min(1000.0d0,pcred)
      endif
c  low income tax credit in DC since 1987
      ycr = 0.
      if(comnew(52).eq.0.and.law.ge.1987.and.data(105).lt.1) then
        allow = data(8)+data(10)+data(9)
        dx2 = data(9)+data(10)
        if(mst.ne.2) dx2 = min(data(9)+data(10),2.0d0)
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          ycr = ylowj(dx2,law)/sep
          ycr = ycr + xtra(law)*allow
        else if(mst.eq.1) then
c  Low Income Credit for Single Taxpayers
          ycr = ylows(dx2,law) + xtra(law)*allow
        else
          ycr = ylowh(dx2,law) + xtra(law)*allow
        endif
      else if(comnew(52).eq.0.and.law.ge.1987.
     &and.comnew(3)-stded.gt.0.and.data(105).gt.0) then
       if(law.eq.1987) then
        call look(tab87,comnew(3)-stded,3,n,ycr,1.0d00,-data(2),rt,data)
       else if(law.ge.1988.and.law.le.1999) then
        call look(tab88,comnew(3)-stded,3,n,ycr,1.0d00,-data(2),rt,data)
       else if(law.ge.2000) then
        call look(tab00,comnew(3)-stded,3,n,ycr,1.0d00,-data(2),rt,data)
       else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,comnew(3)-stded,3,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.eq.2005) then
        call look(tab05,comnew(3)-stded,3,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.eq.2006) then
        call look(tab06,comnew(3)-stded,3,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.ge.2007.and.law.le.2011) then
        call look(tab07,comnew(3)-stded,3,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.ge.2012.and.law.le.2014) then
        call look(tab12,comnew(3)-stded,4,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.eq.2015) then
        call look(tab15,comnew(3)-stded,5,n,ycr,1.0d0,-data(2),rt,data)
       else if(law.ge.2016) then
        call look(tab16,comnew(3)-stded,6,n,ycr,1.0d0,-data(2),rt,data)
       endif
      endif
c Calculation of eligibility of the low income credit
      if(agi.ge.comnew(3)+comnew(83)) ycr = 0
      credit = credit + chcr + polcr
      statax=max(0.0d0,statax-credit)
      stat1 =max(0.0d0,statax-ycr)
c New in 2000 + earned income credit
      earncr = 0
      earned = comnew(37)
      agimax = max(earned,comnew(2))
      if(law.eq.2000) earncr = .1*comnew(59)
      if(law.ge.2001.and.law.le.2004) earncr = .25*comnew(59)
      if(law.ge.2005.and.law.le.2007) earncr = .35*comnew(59)
      if(law.ge.2008.and.law.le.2014) earncr = .4*comnew(59)
      if(law.ge.2015.and.data(8).gt.0.d0) earncr = .4*comnew(59)
c 2015+ special rule for childless people
      if(law.ge.2015.and.data(8).lt.1.d0) then
         am = amax(law)
	 cr = crmax(law)
	 ym = ymax(law)
	 if(agimax.le.am) 
     &  earncr = min(cr,.0765*earned)-.0848*max(0.0d0,agimax - ym)
      endif
      stat2 = statax - earncr
c Taxpayer may not claim both the Low Income Credit and the EITC.
      statax = min(stat1,stat2)
      if(statax.eq.stat1) then
         credit = credit + ycr + pcred
       else if (statax.eq.stat2) then
         credit = credit + earncr + pcred
       endif
c  Property tax credit is a refund
      statax = statax - pcred
      return
      end
      subroutine dcstax(law,agih,agiw,dedh,dedw,exemph,exempw,tax,data)
      implicit double precision (A-H,O-Z)
      dimension tab77(2,10),tab87(2,3),tab88(2,3),tab08(2,3),tab12(2,4),
     &tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab15(2,5),
     &data(255),tab16(2,6) 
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
      data tab07/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20,  8.5d0/
      data tab08/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20,  8.5d0/
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/
      taxyh=max(0.0d0,agih-dedh-exemph)
      taxyw=max(0.0d0,agiw-dedw-exempw)
      if(law.le.1986) then
            call look2(tab77,taxyh,10,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab77,taxyw,10,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.1987) then
            call look2(tab87,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab87,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.ge.1988.and.law.le.1999) then
            call look2(tab88,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab88,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.2000) then
            call look2(tab00,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab00,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.ge.2001.and.law.le.2004) then
            call look2(tab01,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab01,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.2005) then
            call look2(tab05,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab05,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.2006) then
            call look2(tab06,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab06,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.2007) then
            call look2(tab07,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab07,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.ge.2008.and.law.le.2011) then
            call look2(tab08,taxyh,3,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab08,taxyw,3,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.ge.2012.and.law.le.2014) then
            call look2(tab12,taxyh,4,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab12,taxyw,4,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.eq.2015) then
            call look2(tab15,taxyh,5,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab15,taxyw,5,n,taxw,1.0d0,0.0d0,rt,data)
      else if(law.ge.2016) then
            call look2(tab16,taxyh,6,n,taxh,1.0d0,0.0d0,rt,data)
            call look2(tab16,taxyw,6,n,taxw,1.0d0,0.0d0,rt,data)
      endif
      tax=taxh+taxw
      return
      end
