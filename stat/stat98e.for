c   ALABAMA
c   State 1
c
c   Updated through 1997
c
      subroutine altax(data,comnew,statax,law)
      common/calc/hy,rent,
     & agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real tab(2,4),tab82(2,3),fedtax
c     tab arrays hold data on tax increments and rates
      real data(255), comnew(255)
      data tab / 1000., 1.5, 3000., 3., 5000., 4.5, 1.e20,5./
      data tab82/500., 2., 3000., 4., 1.e20, 5./
      rt=0.
c   AGI
c   no dividend exclusion
      agi=comnew(2)+divexc(data,comnew,law)-comnew(78)
c   no capital gain treatment- use entire capital gain
      agi=agi+(comnew(5)-comnew(6))
      if(law.le.1981) then
        alimony=data(23)+data(62)
        agi=agi-alimony
        agi=agi+comnew(12)+comnew(14)
      endif
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.ge.1987) agi=agi-data(26)
      if(law.le.1981) then
        stded=twn(.1*agi,0.,data(7)*1000.)
      else if(law.ge.1982) then
        stded=twn(.2*agi,0.,data(7)*2000.)
      endif
c     XITDED
      xitded=max(comnew(24),comnew(3))-data(50)
      if(law.ge.1982) xitded=xitded+socsec(data,law)+data(43)+data(44)
      xitded=xitded-comnew(20)
      ag=max(0.,agi)
      xitded=xitded+max(0.,data(48)+data(49)+data(47)-(.04*ag))
      if(law.le.1981)xitded=xitded-max(0.,comnew(23)-ag*.15)
      if(law.le.1987)xitded=xitded-data(26)
c   accounts for deduction of fed inc tax
c   tax based on withholding; don't account for credits
      fedtax=max(comnew(1)+comnew(58)+comnew(59),0.)
      deduc=max(stded,xitded)+fedtax
c     EXEMPTIONS
      if(data(2).eq.4.or.data(2).eq.7.or.data(2).eq.2)then
        exemp=3000.
      else
        exemp=1500.
      endif
      exemp=exemp+300*data(8)
      taxinc=max(0.,agi-deduc-exemp)
      if(law.le.1981) then
        call look(tab, taxinc,4,n,statax,1.,0.,rt)
      else if(law.ge.1982) then
        taxy=taxinc
        if(data(2).eq.2.) taxy=taxy/2.
        call look(tab82,taxy,3,n,statax,1.,0.,rt)
        if(data(2).eq.2.) statax=statax*2.
      endif
c    deduction for solar energy credit; non-refundable
      solcrd=0.
      if(law.ge.1981.and.law.le.1986)solcrd=data(38)
      statax=max(0.,statax-solcrd)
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
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      dimension aktab1(2,25),aktab2(2,25),aktab3(2,25),cred(1977:1988)
      real dum1a(30), dum1b(20), dum2a(30), dum2b(20), dum3a(30),
     &  dum3b(20)
      equivalence (aktab1(1,1),dum1a(1)), (aktab1(1,16),dum1b(1))
      equivalence (aktab2(1,1),dum2a(1)), (aktab2(1,16),dum2b(1))
      equivalence (aktab3(1,1),dum3a(1)), (aktab3(1,16),dum3b(1))
      data dum1a  / 2000., 3., 4000., 3.5, 6000., 4.,   8000., 5.,
     & 10000.,2.5, 12000., 6.,14000., 7., 16000., 7.5, 18000., 8.,
     & 20000.,8.5, 22000., 9., 26000.,9.5,32000., 10., 38000., 10.5,
     & 44000., 11. /
      data dum1b /
     &  50000., 11.5,  60000., 12., 70000., 12.5, 80000., 13.,
     &  90000., 13.5, 100000., 14.,150000., 14.,   1.e20, 14.5,
     &      0.,  0.,       0.,  0. /
      data dum2a /
     &   4000., 3.,  8000., 3.5, 12000., 4.,  16000., 5.,   20000.,5.5,
     &  24000., 6., 28000., 7.,  32000., 7.5, 36000., 8.,   40000.,8.5,
     &  44000., 9., 52000., 9.5, 64000., 10., 76000., 10.5, 88000.,11./
      data dum2b /
     &  100000., 11.5, 120000., 12., 140000., 12.5, 160000., 13.,
     &  180000., 13.5, 200000., 14., 300000., 14.,    1.e20, 14.5,
     &       0.,  0.,       0.,  0. /
      data dum3a /
     &    2000., 3.,   4000., 3.5,  6000., 4.,   8000., 4.5, 10000.,5.,
     &   12000., 5.5, 14000., 6.,  16000., 6.5, 18000., 7.,  20000.,7.,
     &   22000., 7.5, 24000., 8.,  28000., 8.5, 32000., 9., 38000.,9.5/
      data dum3b /
     &   44000., 10., 50000., 10.5,  60000., 11., 70000., 11.5,
     &   80000., 12., 90000., 12.5, 100000.,13., 150000., 13.5,
     &   200000., 14., 1.e20, 14.5 /
      data cred/0.,100.,200.,300.,8*0./
      statax=0.
      rt=0.
      if(law.ge.1979)return
      agi = comnew (2)
c    1978 0 bracket used instead of 1974
      stded=2200.
      if(data(2).eq.2..or.data(2).eq.5.) stded=3200.
      if(data(2).eq.3..or.data(2).eq.6.) stded=1600.
      deduc=stded
      taxinc = agi - deduc
      m = 1
      if(data(2).eq.2..or.data(2).eq.5.) m=2
      if(data(2).eq.7..or.data(2).eq.4.) m=3
      if (m.eq.1) call look(aktab1,taxinc, 23,n, statax,1.,0.,rt)
      if (m.eq.2) call look(aktab2,taxinc, 23,n, statax,1.,0.,rt)
      if (m.eq.3) call look(aktab3,taxinc, 25,n, statax,1.,0.,rt)
c   minimum tax
      statax=statax+.16*.15*data(81)
      txcred=cred(law)
      if(data(2).eq.2.)  txcred=txcred*2.
      credit=min(50.,data(35))
      statax=max(0.,statax-credit-txcred)
1     format(1x,10f8.0)
      return
      end


c
c     ARIZONA
c     State 3
c  missing 1986--1989 tax forms so can't check
c  problem with property tax???
c    Updated through 1997
      subroutine aztax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,rcred,cred,credit,rt
      real data(255),comnew(255),tab(2,7),proptb(2,22), fctr
      real tab9093(2,5), tab94(2,5) , tab95(2,5),tab97(2,5)
c    real ptabb(2,20), ptaba(2,20)
      real aif(1977:1997),rtab(1977:1994),rfrac(1977:1994)
      real brkif(1977:1994), fedtax, ptab(2,22)
      data proptb /  1750., 225., 1850., 215., 1950., 206., 2050.,250.,
     &  2150., 185., 2250., 175., 2350., 165., 2450., 155., 2550.,145.,
     &  2650., 135., 2750., 125., 2850., 115., 2950., 105., 3050., 95.,
     &  3150.,  86., 3250.,  75., 3350.,  65., 3450.,  55., 3550.,45.,
     &  3650.,  35., 3750.,  25., 1.e20,   0./
      data ptab/     1750.,   0., 1850.,   0., 1950.,   0., 2050.,  0.,
     &  2150.,   0., 2250.,   0., 2350.,   0., 2450.,   0., 2550.,  0.,
     &  2650.,   0., 2750.,   0., 2850.,   0., 2950.,   0., 3050.,  0.,
     &  3150.,   0., 3250.,   0., 3350.,   0., 3450.,   0., 3550.,  0.,
     &  3650.,   0., 3750.,   0., 1.e20,   0./
c NOT SURE WHAT PTABA OR PTABB DO. THEY ARE NEVER USED?
c     data ptaba/     1750.,  502.,  1850., 479., 1950.,  457.,  2050.,  435.,
c    &  2150.,  412., 2250.,  390.,  2350., 368., 2450.,  348.,  2550.,  323.,
c    &  2650.,  301., 2750.,  279.,  2850., 256., 2950.,  234.,  3050.,  212.,
c    &  3150.,  189., 3250.,  167.,  3350., 145., 3450.,  123.,  3550.,  100.,
c    &  3650.,  78.,  3750.,  56.,   1.e20,   0./
c     data ptabb/   2500.,   502.,  2650., 479., 2800.,  457.,  2950.,  435.,
c    &  3100., 412., 3250.,   390.,  3400., 368., 3550.,  348.,  3700.,  323.,
c    &  3850., 301., 4000.,   279.,  4150., 256., 4300.,  234.,  4450.,  212.,
c    &  4600., 189., 4750.,   167.,  4900., 145., 5050.,  123.,  5200.,  100.,
c    &  5350., 78.,  5500.,   56.,   1.e20,   0./
      data tab/      1000.,   2., 2000.,   3., 3000.,   4., 4000.,  5.,
     &  5000.,   6., 6000.,   7., 1.e20,   8./
      data tab9093/      10000.,   3.8, 25000.,   4.4, 50000.,   5.25,
     &                150000.,  6.5,  1.e20,   7./

      data tab94/      10000.,  3.25, 25000.,   4., 50000., 5.05,
     &                150000., 6.4, 1.e20, 6.9/

      data tab95/      10000.,  3., 25000.,  3.5, 50000., 4.2,
     &                150000., 5.2, 1.e20, 5.6/

      data tab97/      10000.,  2.9, 25000.,  3.3, 50000., 3.9,
     &                150000., 4.8, 1.e20, 5.17/

      data rtab/50.,83.,92.,107.,120.,130.,132.,4*100.,85.,6*70./
      data aif/1.0, 1.101, 1.226, 1.422, 1.589, 1.729, 1.759, 1.834,
     &       1.941, 1.996, 2.045, 2.125, 2.229, 8*1./
      data rfrac/7*.1,11*.05/
      data brkif/6*1., 1.1017, 1.061, 1.123, 1.155, 1.183, 1.229, 1.29,
     &           5*1./
c TAX LAW IS ABSOLUTELY THE SAME IN 1995 AND 1996 YEARS
c indexing covers everything.
c
      rt=0.
c     AGI
      agi=comnew(2)+data(22)
      if(law.le.1980)agi=agi+divexc(data,comnew,law)
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
c     federal tax deduction is only for withholding and estimated
c     tax payments; don't include credits for this reason
c     fedtax=max(0.,comnew(1)-comnew(64)+comnew(59)+comnew(58))
      fedtax=max(0.,comnew(1)+comnew(59)+comnew(58))
      if(law.le.1989)agi=agi-fedtax
c     EXEMP
      mst=data(2)
      txp=data(7)
      famcr=0.
      if(mst.eq.4.or.mst.eq.7)txp=txp+1.
      if(law.le.1989)then
        exemp=(((txp+data(9))*1000.)+(data(8)*600.)+(data(10)*500.))*
     &  aif(law)
      endif
      if(law.le.1978)exemp=exemp-xif(mst.eq.4.or.mst.eq.7,
     &  min(data(8),1.)*600.*aif(law))
      if(law.ge.1990)exemp=((txp+data(8))*2000.)+
     &  ((data(9)+data(10))*1500.)
      if(law.ge.1992)exemp=((txp+data(8))*2100.)+
     &  (data(9)*1750.)+(data(10)*1500.)
      if(law.ge.1993.and.law.le.1996) exemp=((txp+data(9))*2100.)+
     &  (data(8)*2300.)+(data(10)*1500.)
      if(law.eq.1997) then
             if(data(8).gt.0.and.mst.eq.2) txp=txp+1
             exemp=((txp+data(9))*2100.)+
     &       (data(8)*2300.)+(data(10)*1500.)
             if(mst.eq.3.or.mst.eq.6.and.data(8).gt.0)
     &        exemp=3150.+data(9)*2100.+
     &       data(8)*2300.+data(10)*1500.
       endif
c     DEDUCTIONS
      if(law.le.1983) then
        fctr=nint(aif(law)*10.)/10.
      else if(law.eq.1984.or.law.eq.1985) then
        fctr=nint(aif(law)*100.)/100.
      else if(law.ge.1986) then
        fctr=aif(law)
      endif
      if(law.le.1989)stded=twn(.1*fctr*agi,0.,txp*500.*aif(law))
      if(law.ge.1990.and.law.le.1994)stded=txp*3500.
      if(law.ge.1995)stded=txp*3600.
      ag=max(0.,comnew(2))
c what is the difference here between this & medical expenses--see 1992?????????
      health = data(47)+data(48)+data(49)
      xitded = max(comnew(24),comnew(3))+health-data(50)-comnew(20)
      if(law.ge.1980)xitded = xitded+min(100.*data(7),data(65))
      if(hy.lt.6000./data(3)) xitded = xitded+min(data(64),1200.)
      if(law.le.1979)xitded = xitded-data(60)
      char = data(58)+data(59)+data(60)
      if(law.le.1981)xitded = xitded-max(char-(.2*ag),0.)
c itemized deduction=federal itemized deduct
      if(law.ge.1990)xitded = comnew(24)
      if(law.eq.1992)xitded = comnew(24)-comnew(20)+health-.06*comnew(2)
      if(law.eq.1993)xitded = comnew(24)-comnew(20)+health-.04*comnew(2)
      if(law.eq.1994)xitded = comnew(24)-comnew(20)+health-.02*comnew(2)
      if(law.eq.1995)xitded = comnew(24)-comnew(20)+health
      statax=0.
c     state income tax is an allowable deduction after 1980
c      do 120 iter=1,2
c        if(law.ge.1980)xitded=xitded+statax
        deduc=max(stded,xitded)
        taxinc=max(agi - deduc - exemp,0.)
        if(law.le.1989) then
          call look(tab,taxinc,7,n,statax,brkif(law),data(2),rt)
        else if(law.ge.1990.and.law.le.1993)then
            call look(tab9093,taxinc,5,n,statax,brkif(law),0.,rt)
        else if(law.eq.1994) then
            call look(tab94,taxinc,5,n,statax,1.,data(2),rt)
        else if(law.eq.1995.or.law.eq.1996) then
            call look(tab95,taxinc,5,n,statax,1.,data(2),rt)
        else if(law.eq.1997) then
            call look(tab97,taxinc,5,n,statax,1.,data(2),rt)
        endif
        comnew(90)=statax
c  120 continue
c      this continue statement was originally located farther down
c      in the program, but it should go here because the state tax
c      deduction is based on withholding;  the credits would not
c      be accounted for in the withholding equation.
c res energy credit; non-refundable;  appears to follow approx fed %
      solcrd=min(data(38),1000.)
      statax=max(0.,statax-solcrd)
c refundable property tax credit
c after 1989 no longer indexes
      pcred=0.
      rcred=0.
      more=0.
      pens=data(72)+data(20)+data(91)
      if(data(2).ne.1..or.data(8).ne.0.)more=1.
      if(data(9).gt.0.or.pens.gt.0) then
          do 20 i=1,21
             ptab(1,i)=proptb(1,i) + (750.*more)
             ptab(2,i)=proptb(2,i)*aif(law)
20        continue
          pcred=tablki(ptab,22,hy,data)
      endif
c renters credit; changes after 1989
      if(law.le.1989)rcred=twn(rfrac(law)*rent,0.,rtab(law))
      if(law.ge.1990.and.law.le.1991.and.agi.le.25000.)
     &       rcred=min(twn(rfrac(law)*rent,0.,rtab(law)),55.)
      credit=max(pcred,rcred)
c Family income Credit since 1995
      if(law.ge.1995) then
        fagi   = 20000.
        famlim = 120.
        if((mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5)
     &                               .and.agi.le.fagi) then
           famcr=min(famlim,(data(8)+data(7))*30.)
        elseif((mst.eq.1.or.mst.eq.3.or.mst.eq.6).
     &              and.agi.le.fagi/2.) then
           famcr=min(famlim/2.,(data(8)+data(7))*30.)
        endif
      endif
      credit = credit + famcr
      statax = max(0.,statax-credit)
      return
      end
c  ARKANSAS
c  State 4
c  Updated through 1997
c
      subroutine artax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      dimension tab(2,6)
      data tab / 3000., 1., 6000., 2.5, 9000., 3.5, 15000., 4.5,
     &  25000., 6., 1.e20, 7. /
      rt=0.
c     AGI
      capgn=comnew(5)-comnew(6)
      divs=data(12)-comnew(4)
      intinc=min(xif(law.le.1986,150.*data(7)),data(14))
      alimony=data(62)-data(23)
      pension=data(20)+data(72)
      pendis=pension+comnew(82)
      agi=comnew(2)+capgn+divs-intinc-data(22)+data(26)-
     & comnew(78)
      if(law.eq.1982) then
        agi=agi+max((comnew(12)-1500.-xif(data(2).eq.2,875.)),0.)
        agi=agi+max((comnew(14)-7500.),0.)
        endif
      if(law.lt.1983) agi=agi+alimony
      if(law.eq.1983)agi=agi-min(1000.,pension)
      if(law.eq.1984)agi=agi-min(2000.*data(7),pension)
      if(law.ge.1985)agi=agi-min(6000.*data(7),pendis)
      if(law.ge.1989)agi=agi-data(26)
      if(law.ge.1990)agi=agi+xif(pendis.ge.6000.,pendis-6000.)
c     DEDUCTIONS
      if (law.ge.1987) then
          stded=twn(.1*agi,0.,2000./data(3))
      else
          stded=twn(.1*agi,0.,4000./data(3))
      endif
c     non-itemizer charitable contribution
      if(law.ge.1983.and.law.le.1986)stded=stded+comnew(81)
      xitded=comnew(24)-data(50)
      mst=data(2)
      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc)
      call look(tab,taxinc,6,n,statax,1.,0.,rt)
c low income tax table before 1991
      if(data(10).eq.0.and.data(9).eq.0.and.data(8).le.2) then
        if(law.le.1990)then
          if(mst.eq.1.and.taxinc.le.3100.) then
            statax=aint((taxinc-2990.)/10)
            if(taxinc.lt.3010.)statax=0.
          else if(mst.eq.2.and.data(8).eq.0.and.agi.le.4100.) then
            statax=aint(((taxinc-3990.)/10))*1.2
            if(taxinc.lt.4008.)statax=0.
          else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then
            if(data(8).eq.1.and.agi.le.4600.) then
              statax=aint(((taxinc-4490.)/10))*1.7
              if(taxinc.lt.4505.)statax=0.
            endif
            if(data(8).eq.2.and.agi.le.5100.) then
              statax=aint(((taxinc-4990.)/10))*1.1
              if(taxinc.lt.5004.)statax=0.
            endif
          endif
        endif
      endif
c low income tax table after 1991:numbers approximate w/in $10
      if(data(10).eq.0.and.data(9).eq.0.and.data(8).le.2.and.
     & data(2).ne.6.and.data(2).ne.3.and.law.ge.1991)then
        if(mst.eq.1..and.taxinc.le.11400.) then
          if(taxinc.lt.5500.)statax=0.
          if(taxinc.ge.5500.)statax=(taxinc-3000.)*.01
          if(taxinc.ge.8400.)statax=(taxinc-3000.)*.02
          if(taxinc.ge.10600.)statax=(taxinc-2500.)*.02
        else if((mst.eq.2.or.mst.eq.5).and.taxinc.lt.16200.) then
          if(taxinc.lt.10000.)statax=0.
          if(taxinc.ge.10000.)statax=(taxinc-3000.)*.01
          if(taxinc.ge.11000.)statax=(taxinc-2000.)*.01
          if(taxinc.ge.13000.)statax=(taxinc-1500.)*.02
          if(taxinc.ge.14000.)statax=(taxinc-500.)*.02
        else if((mst.eq.4.or.mst.eq.7).and.taxinc.lt.16200.) then
          if(taxinc.lt.7200.)statax=0.
          if(taxinc.ge.7200.)statax=(taxinc-3000.)*.01
          if(taxinc.ge.11600.)statax=(taxinc-2000.)*.02
          if(taxinc.ge.13000.)statax=(taxinc-1500.)*.02
          if(taxinc.ge.14000.)statax=(taxinc-500.)*.02
        endif
      endif
c EXEMPTIONS
      gcred=17.50*(data(7)+data(9)+data(10))+6.*data(8)
      if(law.ge.1987) then
        gcred=20.*(data(7)+data(9)+data(10)+data(8))
        if(mst.eq.4.or.mst.eq.7)gcred=gcred+20.
      endif
      dep=min(data(8),2.)
      chcr=.1*comnew(53)
      if(law.eq.1982)chcr=min(chcr,40.*dep)
      credit=chcr+gcred+data(55)
      statax=max(statax-credit,0.)
      if(law.ge.1990)statax=statax-xif(data(9).gt.0.and.pendis.lt.6000.
     & ,20.*data(9))
70    continue
      return
      end

c   CALIFORNIA
c   State 5
c
c   Updated to 1997

      subroutine catax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(255),comnew(255),aif(1977:1997), ira, iralim, iramax
      real tab77s(2,11),tab77h(2,11),tab87s(2,6),tab87h(2,6), keogh
      real tab82s(2,12),tab82h(2,12),tab3s(2,12),tab3h(2,12)
      real tab1s(2,11), tab1h(2,11), tab2s(2,6), tab2h(2,6), kghlim
      dimension rtabm(1977:1992),rtabs(1977:1992), xmpaif(1977:1997)
      real lowtab(2,6), ltab2(2,6), lowcr, aiftab(1977:1997), kghmax
      real noncr, amtaxh(2,12), amtaxs(2,12), aiflow(1977:1994),
     & aifrent(1991:1992),aifexemp(1991:1997),aif1(1994:1997),
     & aif2(1991:1997),ak(1994:1997)
      real tab91h(2,8), tab91s(2,8), tab4h(2,8), tab4s(2,8)
c   need to multiply tax brackets by infl. adj. factor
      data tab77s/2000.,  1.,  3500.,  2.,  5000.,  3.,  6500.,  4.,
     &            8000.,  5.,  9500.,  6., 11000.,  7., 12500.,  8.,
     &           14000.,  9., 15500., 10.,  1.e20, 11./
      data tab77h/4000.,  1.,  6000.,  2.,  7500.,  3.,  9000.,  4.,
     &           10500.,  5., 12000.,  6., 13500.,  7., 15000.,  8.,
     &           16500.,  9., 18000., 10.,  1.e20, 11./
      data tab82s/1580., 0., 4680., 1., 7080., 2., 9380., 3., 11680.,
     &           4., 14080., 5., 16480., 6., 18680., 7., 21180., 8.,
     &           23380., 9., 25780., 10., 1.e20, 11./
      data tab82h/3070., 0., 9270., 1., 12270., 2., 14670., 3., 16970.,
     &           4., 19270., 5., 21570., 6., 23970., 7., 26170., 8.,
     &           28570., 9., 30870., 10., 1.e20, 11./
      data tab87s/3650.,  1.,  8650.,  2., 13650.,  4., 18950.,  6.,
     &           24050.,  8.,  1.e20, 9.3/
      data tab87h/7300.,  1., 17300.,  2., 22300.,  4., 27600.,  6.,
     &           32599.,  8.,  1.e20, 9.3/
      data tab91s/4394., 1., 10414., 2., 16435., 4., 22816., 6.,
     &           28835., 8., 100000., 9.3, 200000., 10., 1.e20, 11./
      data tab91h/8789., 1., 20829., 2., 26848., 4., 33229., 6.,
     &           39249., 8., 136115., 9.3, 272230., 10., 1.e20, 11./
      data lowtab/10900., 1., 12600.,  .8, 14300., .6, 16000.,  .4,
     &            17700., .2,  1.e20,  0./
      data ltab2/     0., 1.,     0., .8,      0., .6,     0.,  .4,
     &                0., .2,  1.e20,  0./
      data tab1s/0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0., 6., 0.,7.,
     &           0., 8., 0., 9., 0.,10., 1.e20,11./
      data tab1h/0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0., 6., 0.,7.,
     &           0., 8., 0., 9., 0.,10., 1.e20,11./
      data tab3s/0., 0., 0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0.,6.,
     &           0., 7., 0., 8., 0., 9., 0., 10., 1.e20, 11./
      data tab3h/0., 0., 0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0.,6.,
     &           0., 7., 0., 8., 0., 9., 0., 10., 1.e20, 11./
      data tab2s/0., 1., 0., 2., 0., 4., 0., 6., 0., 8., 1.e20, 9.3/
      data tab2h/0., 1., 0., 2., 0., 4., 0., 6., 0., 8., 1.e20, 9.3/
      data tab4s/0.,1.,0.,2.,0.,4.,0.,6.,0.,8.,0.,9.3,0.,10.,1.e20,11./
      data tab4h/0.,1.,0.,2.,0.,4.,0.,6.,0.,8.,0.,9.3,0.,10.,1.e20,11./
      data rtabm/2* 37.,11*137.,3*120./
      data rtabs/2*37.,14*60./
      data xmpaif/10*0., 1.02, 1.04, 1.1, 1.16, 1.2, 1.24, 1.28, 1.3,
     &1.32,1.34,1.36/
c     in order to get correct revenue estimates, must take account of
c     the fact that the inflation factors vary slightly
      data aif/1., 1.052, 1.1, 1.29, 1.4, 1.53, 1.51, 1.58, 1.65,
     & 1.71, 1.88, 1.996, 2.07, 2.169, 2.262, 2.343, 2.402, 2.431,
     & 2.487, 2.527, 2.583/
      data aiftab/ 1., 1.052, 1.1, 1.319, 1.43, 1., .987, 1.032,
     & 1.0857, 1.125, 1.,1.048,1.1014,1.153,1.,1.036,1.062, 1.075,
     & 1.0994538,1.1169776,1.1415566/
      data aiflow/8*0., 1., 1.035, 1.072, 1.12, 6*1.18/
      data aifexemp/1.,1.036,1.0619,1.07464,1.09936, 1.11695,1.14152/
      data aif1/3*1., 1.125/
      data ak/0.85, 0.85, 0.7, 0.7/
      data aif2/0.9,5*1., 1.1/
      data amtaxh/8000., 0.0, 10000.,
     & 0.5, 11500., 1.0, 13000., 1.5,
     &           14500., 2.0, 16000., 2.5, 17500., 3.0, 19000., 3.5,
     &           20500., 4.0, 22000., 4.5, 23500., 5.0,  1.e20, 5.5/
      data amtaxs/4000., 0.0,  5500., 0.5,  7000., 1.0,  8500., 1.5,
     &           10000., 2.0, 11500., 2.5, 13000., 3.0, 14500., 3.5,
     &           16000., 4.0, 17500., 4.5, 19000., 5.0,  1.e20, 5.5/
      data aifrent/1., 1.036/
c
c     standard deduction, exemptions and tax barackets are indexed
c
      rt=0.
      rcred = 0.
      mst=data(2)
      dep=data(8)
      nfile = int(filing(mst,1.,2.,3.,2.))
      txp=data(7)
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.
      sep=data(3)
      if(law.le.1978) then
        stded=1000.*txp
      else
        stded=1000.*aif(law)*txp
        if(law.ge.1988.and.data(105).eq.1.)
     &    stded = min(stded, max(comnew(37),500.+ xif(law.ge.1991,50.)
     &    +xif(law.ge.1992,50.) + xif(law.ge.1995,50.)))
      endif
      if(law.le.1986) then
        totinc=data(11)+data(14)+data(12)+data(73)+data(74)+data(75)+
     &   data(77)-data(78)+data(21)+data(20)+data(23)+data(24)+
     &   xif(law.le.1982,data(71))+data(79)-data(80)+data(17)
        kghmax=2500.
        einc=data(17)+data(75)+data(79)-data(80)+data(24)+data(21)+
     &   data(11)
        kghlim=min(.1*einc,kghmax)
        if(law.le.1978) then
          iralim=min(.1*einc,2500.)
        else if(law.le.1981) then
          iralim=min(.15*einc,2500.)
        else
          iramax=(1500.+xif(nfile.eq.2,250.))/sep
          iralim=min(.15*einc,iramax)
        endif
        ira=min(data(29),iralim)
        keogh=min(data(28),kghlim)
        adj=data(25)+data(26)+data(27)+data(30)+data(62)+ira+keogh+
     &   xif(law.ge.1979,data(22)+comnew(78))
        xitded=max(comnew(3),comnew(24))-data(50)-xif(law.ge.1982,stded)
        deduc=max(stded,xitded)
        cg=data(68)+.65*(data(70)+xif(law.ge.1983,data(71)))-data(67)-
     &   data(69)
        if(cg.lt.0.) then
          taxy=totinc-adj-deduc-1510.*txp
          cg=-1.*min(abs(cg),taxy,1000./sep)
        endif
        if(law.eq.1985.or.law.eq.1986) then
          oldex=max(1000.*data(9)-.5*max(totinc-adj-25000.*data(9)/
     &     sep,0.),0.)
          adj=adj+oldex
        endif
        totinc=totinc+cg
        agi=max(totinc-adj,0.)
        charni=0
        if(deduc.eq.stded) then
          if(law.eq.1984)charni=comnew(81)
          if(law.eq.1985)charni=min(.5*data(58),.2*agi)
          if(law.eq.1986)charni=min(data(58),.2*agi)
        endif
        taxinc=max(agi-deduc-charni,0.)
      else
        agi=comnew(2)
        addit=0
        subtrat=data(22)+data(82)+data(92)
        cg=data(68)+data(70)-data(67)-data(69)
        if(cg.lt.0.) then
          cacg=-1*min(abs(cg),3000./sep)
        else
          cacg=cg
        endif
        adjcg=comnew(6)-cacg
        if(adjcg.gt.0.) then
          subtrat=subtrat+adjcg
        else
          addit=addit+adjcg
        endif
        agi=agi+addit-subtrat
        xitded=comnew(24)-data(50)+data(27)
        if(law.ge.1991) then
          if(agi.ge.filing(mst,100000.,200000.,150000.,100000.)) then
            diff=xitded-.075*comnew(2)-data(49)+data(53)+data(61)
            if(diff.gt.0.) then
              testinc=comnew(2)-filing(mst,100.,200.,150.,100.)*1000.
              if(testinc.gt.0.) then
                xitded=xitded-min(diff*.8,testinc*.06)
              endif
            endif
          endif
        endif
        deduc=max(stded,xitded)
        taxinc=agi-deduc
      endif
      ajnt=1.
      if(mst.eq.2.or.mst.eq.5)ajnt=2.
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
      else if(law.ge.1991) then
        do 35 i=1,7
          tab4s(1,i)=tab91s(1,i)*aiftab(law)*ajnt
          tab4h(1,i)=tab91h(1,i)*aiftab(law)
35      continue
      endif
      hoh=0.
      if(mst.eq.4.or.mst.eq.7)hoh=1.
      if(law.le.1981) then
        if(hoh.ne.1)call look(tab1s,taxinc,11,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab1h,taxinc,11,n,statax,1.,0.,rt)
      else if(law.ge.1982.and.law.le.1986) then
        if(hoh.ne.1)call look(tab3s,taxinc,12,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab3h,taxinc,12,n,statax,1.,0.,rt)
      else if(law.ge.1987.and.law.le.1990) then
        if(hoh.ne.1)call look(tab2s,taxinc,6,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab2h,taxinc,6,n,statax,1.,0.,rt)
      else if(law.ge.1991) then
        if(hoh.ne.1)then
          call look(tab4s,taxinc,8,n,statax,1.,0.,rt)
        else
          call look(tab4h,taxinc,8,n,statax,1.,0.,rt)
        endif
      endif
      if(law.le.1986) then
        if(mst.eq.4.or.mst.eq.7.or.mst.eq.5)dep=max(0.,dep-1.)
        blnd=data(10)
        exemp=(nint(25.*aif(law))*txp)
        exemp=exemp + (nint(8.*aif(law))*(dep+blnd))
        if(law.eq.1978)exemp=(100*txp) + (8*(dep+blnd))
      else if(law.ge.1987) then
        exemp=50.*xmpaif(law)*(txp+data(9)+data(10)+dep)
      endif
      if(law.ge.1991) then
        if(mst.eq.1.or.sep.eq.2)    ex=100000.*aifexemp(law)
        if(mst.eq.2.or.mst.eq.5)    ex=200000.*aifexemp(law)
        if(mst.eq.4.or.mst.eq.7)    ex=150000.*aifexemp(law)
        if(comnew(2).gt.ex) then
           if((comnew(2)-ex).gt.25000.*aif2(law)/sep) then
              exemp = 0.
           else
c              exemp = max(0.,exemp - (dep + txp + data(9) + data(10))
c     &                *6.*nint((comnew(2)-ex)/2500./sep))
              exemp = max(0.,exemp - (dep + txp + data(9) + data(10))
     &                *6.*(comnew(2)-ex)/2500./sep)
           endif
        else
c since 1994 there are two limitations on exemption credits :
c a federal AGI limitation and  a California limitation computed
c on Schedule P(540)in 1994 or California tentative min tax later.
           if(law.ge.1994) then
             if(mst.eq.4.or.mst.eq.7.or.mst.eq.1) then
                exc     =30000.*aif1(law)
                excess  = 150000.*aif2(law)
             else
                exc     =40000.*aif1(law)/sep
                excess  = 200000.*aif2(law)/sep
             endif
             if(agi.gt.ex) then
               if(agi.lt.excess) then
                 if(stded.ge.xitded) then
                   exemp=min(statax-ak(law)*min(0.,agi-exc),exemp)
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
        if(hy.le.(10000*txp).and.data(81).lt.1) then
          lowcr=40.*xif(law.ge.1979,aif(law))
          lowcr=nint(max(0.,lowcr-((agi-5000.)*.5)))
        endif
      else if(law.ge.1985.and.law.le.1991) then
        div=1.
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)div=2.
        do 40 i=1,5
           ltab2(1,i)=(lowtab(1,i)*aiflow(law))/div
40      continue
        lowcr=statax*tablk(ltab2,6,agi,data)
      endif
c     child care credit
c the credit for child and dependent care expenses has expired
c and may no longer be claimed since 1993
      chcr=0.
      if(law.le.1984) then
        chmax=min(2000.*data(8),4000.)
        chwage=max(0.,data(11)+data(17))
        chcr=.03*min(chmax,chwage,data(64))
      else if(law.eq.1985.or.law.eq.1986) then
        chcr=.1*comnew(53)
        if(agi.ge.20000)chcr=.05*comnew(53)
      else if(law.ge.1987.and.law.le.1990) then
        chcr=.3*comnew(53)
      else if(law.ge.1991.and.law.le.1992) then
        fagi=comnew(2)
        if(fagi.le.40000.)chcr=.3*comnew(53)
        if(fagi.gt.40000..and.fagi.le.70000.)chcr=comnew(53)/4
        if(fagi.gt.70000..and.fagi.le.100000.)chcr=comnew(53)/5
        if(fagi.gt.100000.)chcr=.15*comnew(53)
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
      noncr=exemp+lowcr+chcr+eld+polcr+encred
c     none of these credits are refundable
      statax=max(0.,statax-noncr)
      iratax=data(42)/4
c     alternative minimum tax
      amt=0.
      prefs=max(0.,data(81)+min(data(17),0.)+data(80))
      pref2=prefs/ajnt
      if(hoh.eq.1)call look(amtaxh,prefs,12,n,amt,1.,0.,art)
      if(hoh.eq.0)call look(amtaxs,pref2,12,n,amt,1.,0.,art)
      amt=amt*ajnt
      amt=max(0.,amt-statax+exemp)
      statax=statax+iratax+amt
c rent cred independent of income or rent paid
c
c Due to a tax law change , renter's credit has been eliminated
c since 1993 . A taxpayer may not claim the credit on your
c personal income tax return
c
      if(law.le.1978.and.law.ge.1977) then
         rcred = rtabs(law)*renter(data,comnew)
      else if(law.ge.1979.and.law.le.1990) then
         if (mst.eq.1) then
             rcred = rtabs(law) * renter(data,comnew)
         else
             rcred = rtabm(law) * renter(data,comnew)/sep
         endif
      else if(law.ge.1991.and.law.le.1992) then
       if(mst.eq.1.or.sep.eq.2) then
         if(agi.le.20500.*aifrent(law).and.agi.gt.20000.*aifrent(law))
     &          rcred = .5 * rtabs(law) * renter(data,comnew)
         if(agi.le.20000.*aifrent(law))
     &          rcred =      rtabs(law) * renter(data,comnew)
       else
         if(agi.le.41000.*aifrent(law).and.agi.gt.40000.*aifrent(law))
     &          rcred = .5 * rtabm(law) * renter(data,comnew)
         if(agi.le.40000.*aifrent(law))
     &          rcred =      rtabm(law) * renter(data,comnew)
       endif
      endif
      statax = max(0.,statax-rcred)
      credit = noncr + rcred
      return
      end
c  COLORADO
c  State 6
c
c  Updated through 1997
c one change 1992: question on itmzd deduction: addback?????????????
      subroutine cotax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real foodcr,foody,fuelcr,minex,itc
      integer ym,dm
      dimension data(255), comnew(255), crtab(2,3)
      dimension pmax(1977:1997,4),ylim(1977:1997,2),fmax(1977:1997,4),
     & pnsion(1977:1997)
      dimension tab77(2,11),aif(1977:1986),tab79(2,11),tab84(2,11)
      dimension surtax(1977:1986)
      data tab77/  1000., 2.5, 2000., 3.0, 3000., 3.5, 4000., 4.0,
     & 5000., 4.5, 6000., 5.0, 7000., 5.5, 8000., 6.0, 9000., 6.5,
     & 10000.,7.0, 1.e20, 7.5/
      data tab79/  1000., 2.5, 2000., 3.0, 3000., 3.5, 4000., 4.0,
     & 5000., 4.5, 6000., 5.0, 6500., 5.5, 8000., 6.0, 9000., 6.5,
     & 10000.,7.5, 1.e20, 8.0/
      data tab84/  1000., 3., 2000., 3.5, 3000., 4., 4000., 4.5,
     & 5000., 5., 6000., 5.5, 6500., 6., 8000., 6.5, 9000., 7.,
     & 10000.,7.5, 1.e20, 8.0/
      data surtax/2*1.,.9,.8,.84,5*1./
      data aif/1.,1.06,1.1342,1.236278,1.33518,4*1.415291,1.42/
c pmax,fmax,ylim,aif,pnsion, and surtax not used after 1986
c pmax contains variables used in computing the property tax credit:
c   max credit, income exemption for married & single, rent percent
      data pmax/3*410.,18*500., 4300.,2*6700.,18*8700.,  3000.,2*3300.,
     & 18*5000.,  3*.1,18*.2/
c fmax contains the same for fuel tax credit
      data fmax/21*160., 4300.,2*6700.,18*8700.,3000.,2*3300.,18*5000.,
     &  .04,20*.064/
c ylim contains income limits for the property tax & fuel credit
      data ylim/8300.,2*10800.,18*11200.,  3*7300.,18*7500./
      data crtab / 3000., 16., 4000., 11., 1.e20, 7. /
      data pnsion/3000.,4000.,3*5000.,16*20000./
      if(law.le.1986) then
c       indexing from 1978 to 1982. legislative discretion.
        rt=0.
c       AGI
        agi=comnew(2)-data(22)
c alimony
        if(law.le.1979)agi=agi-(6.65*data(38))
c res energy
        if(law.ge.1978)agi=agi-comnew(76)
        if(law.ge.1979.and.law.le.1983)agi=agi-xjobs(data,law)
        if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
c       interest and dividend exclusions
        if(law.ge.1980) then
          agi=agi+divexc(data,comnew,law)
          agi=agi-twn(data(14),0.,200.*data(7))
          agi=agi-twn(data(12),0.,200.*data(7))
        endif
c pnsion exclusions
        agi=agi-twn(data(20)+data(72),0.,pnsion(law)*data(7))
        fedded=0.
        fedded=max(comnew(1)-comnew(59),0.)
        if(law.le.1981) then
          if(data(20).gt.0.and.(data(20)+data(72)).lt.comnew(2))fedded=
     &     max(0., fedded*((data(20)+data(72))/max(1.,comnew(2))))
        endif
        taxmax=fedded
        if(agi.gt.0.and.comnew(2).gt.0) then
          fedded=twn(fedded*(agi/comnew(2)),0.,taxmax)
        endif
c       Standard Deduction
        if(law.le.1979) then
            if(data(2).ne.3.or.data(2).ne.6) then
                ag=max(0.,agi)
                minex=(1000.*aif(law))/data(3)
                stded=min(.1*ag,(1000.*aif(law))/data(3))
                sub=(comnew(68)*100.)
                sub=sub+.5*max(0.,(ag-(1000.+comnew(68)*750.)))
                sub=max(0., 800.-sub)
                allow = 200. +(100.*comnew(68))+sub
                allow=min(1000.*aif(law),allow)
                stded=max(stded,allow)
              elseif(data(2).eq.3.or.data(2).eq.6) then
                allow=aif(law)*min(500.,100.+(comnew(68)*100.))
                minex=500.*aif(law)
                stded = min(500.*aif(law),.1*ag)
                stded=max(stded,allow)
             endif
        elseif(law.ge.1980) then
           stded=(1000.*aif(law))/data(3)
           minex=stded
        endif
c state and loc var left out on purpose
        xitded=(comnew(24)-data(50))*comnew(26)
c gasoline tax: arbitary distance assumed
        xitded=xitded+(49*data(7))+(26*data(8))
        deduc=max(xitded,stded)
c       Exemptions
        if(law.eq.1977) then
            exemp = 750*comnew(68)
        else
            exemp = 850.*aif(law)*comnew(68)
        endif
        minex=minex+exemp
        taxinc = max(0.,agi - deduc - exemp - fedded)
        if(law.le.1978)call look(tab77,taxinc,11,n,statax,aif(law),
     &     0.,rt)
        if(law.gt.1978.and.law.le.1983) call look(tab79,taxinc,11,n,
     &   statax,aif(law),0.,rt)
        if(law.gt.1984.and.law.le.1986) call look(tab84,taxinc,11,n,
     &   statax,aif(law),0.,rt)
c  surtax
        statax=statax*surtax(law)
        if(law.le.1978) then
          statax=statax+.02*max(data(12)+data(14)-5000.*data(7),0.)
        elseif(law.ge.1979) then
          statax=statax+.02*max(data(12)+data(14)-15000.*data(7),0.)
        endif
      else if(law.ge.1987) then
        taxinc=comnew(29)-data(22)
c additions to federal taxable income: state income tax claimed as
c a deduction on Schedule A , federal form 1040
c (if a person did itemized deductions on his federal  return, he must add back
c to income on your Colorado return any state income tax included in his total
c federal itemized deduction.)
         if(comnew(26).eq.1.and.law.ge.1992) taxinc= taxinc+data(50)
c subractions to federal taxable income: pnsion exclusions
        taxinc=taxinc-twn(data(20)+data(72),0.,pnsion(law)*data(7))
        statax=taxinc*.05
        altax=.0375*comnew(69)
        statax=statax + max(altax-statax,0.)
      endif
c     Credits
      credit=0.
      if(law.le.1986) then
        fuelcr=0.
        foodcr=0.
        foody=0.
        propcr=0.
        ag=max(0.,agi)
        foody=(ag/(data(7)+data(8)))
        mst=data(2)
        if(law.le.1979) then
          foodcr=(data(7)+data(8))*nint(tablk(crtab,3,foody,data)*
     &     aif(law))
          if(law.ge.1978) then
            if(mst.eq.3.or.mst.eq.6)foodcr=crtab(2,3)*(data(7)+data(8))
          endif
        endif
        encr=0.
        if(law.ge.1980.and.law.le.1986)encr=min(data(38),3400.)
        itc=0.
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
        ym=0.
        dm=0.
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
          dm= 3.
          ym=2.
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          dm=2.
          ym=1.
        endif
c  income for property credit purposes is larger than agi
        propcr=0.
        fuelcr=0.
        if(data(9).gt.0.or.data(10).gt.0.or.data(2).eq.5) then
          hhy=hy
          if(data(2).eq.3.or.data(2).eq.6) hhy=hy*2.
          if(hhy.le.ylim(law,ym)) then
            propcr=max(pmax(law,1)-max(0.,(hhy-pmax(law,dm)))*
     &       pmax(law,4),0.)
            propcr=min(propcr,(data(51)+.2*rent))
            if(law.eq.1977)propcr=propcr+.1*(data(51)+.15*rent)
c           rent used as proxy for heat expense.
            if(law.ge.1979.and.law.le.1986)then
              fuelcr=max(fmax(law,1)-(hhy-fmax(law,dm))*
     &         fmax(law,4),0.)
              fuelcr=min(fuelcr,(.1*rent))
            endif
         endif
        endif
      endif
c-- Since 1997 there is  State Sales Tax Refund Credit ----
      cr=0.
      if(law.ge.1997)  then
        if(comnew(2).le.15000.) cr=37.
        if(comnew(2).ge.15001.and.comnew(2).le.100000.)
     &                          cr=60.
        if(comnew(2).ge.100001.)cr=80.
        if(data(07).eq.2) cr = cr * data(07)
      endif
c----------------------------------------------------------
      credit = propcr + fuelcr + foodcr + cr + itc + encr
      statax=max(0.,statax-credit)
1     format(6(1x,f8.0))
2     format(6(1x,a8))
      return
      end
c  CONNECTICUT
c  State 7
c  Updated through 1997
c  until 1991 Conneticut just had tax on cap gains,interest & dividends.
c  In 1991 Connecticut enacted a flat rate income tax
      subroutine cttax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,10),tab84(2,6),tab85(2,13),tab86(2,12),
     & tab89(2,14), tab91(2,14),
     & tab96s(2,2),tab96h(2,2),tab96m(2,2),
     & tab97s(2,2),tab97h(2,2),tab97m(2,2)
      dimension Bsin(2,5),Bhead(2,5),Bjoin(2,5)
      dimension B95sin(2,28),B95head(2,28),B95join(2,28)
      dimension data(255),comnew(255)
      real inctax
c arrays for Tax Table B through 1994 :Personal Tax Credit Percentages
      data Bsin/15000.,.75,20000.,.35,25000.,.15,48000.,.10,48001.,0./
      data Bhead/24000.,.75,34000.,.35,44000.,.15,74000.,.10,74001.,0./
      data Bjoin/30000.,.75,40000.,.35,50000.,.15,96000.,.10,96001.,0./
c arrays for Tax Table B since 1995 :Personal Tax Credit Percentages
      data B95sin/15000.,.75,15500.,.70,16000.,.65,16500.,0.60,
     & 17000.,.55,17500.,.50,18000.,.45,18500.,.4 ,20000.,.35,
     & 20500.,.3 ,21000.,.25,21500.,.2 ,25000.,.15,25500.,.14,
     & 26000.,.13,26500.,.12,27000.,.11,48000.,.1 ,48500.,.09,
     & 49000.,.08,49500.,.07,50000.,.06,50500.,.05,51000.,.04,
     & 51500.,.03,52000.,.02,52500.,.01,52501.,.0 /
      data B95head/24000.,.75,24500.,.70,25000.,.65,25500.,0.60,
     & 26000.,.55,26500.,.50,27000.,.45,27500.,.4 ,34000.,.35,
     & 34500.,.3 ,35000.,.25,35500.,.2 ,44000.,.15,44500.,.14,
     & 45000.,.13,45500.,.12,46000.,.11,74000.,.1 ,74500.,.09,
     & 75000.,.08,75500.,.07,76000.,.06,76500.,.05,77000.,.04,
     & 77500.,.03,78000.,.02,78500.,.01,78501.,.0 /
      data B95join/30000.,.75,30500.,.70,31000.,.65,31500.,0.60,
     & 32000.,.55,32500.,.50,33000.,.45,33500.,.4 ,40000.,.35,
     & 40500.,.3 ,41000.,.25,41500.,.2 ,50000.,.15,50500.,.14,
     & 51000.,.13,51500.,.12,52000.,.11,96000.,.1 ,96500.,.09,
     & 97000.,.08,97500.,.07,98000.,.06,98500.,.05,99000.,.04,
     & 99500.,.03,100000.,.02,100500.,.01,100501.,.0 /
c  for 1996 year
      data tab96s/2250.,3.,1.e20,4.5/
      data tab96h/3500.,3.,1.e20,4.5/
      data tab96m/4500.,3.,1.e20,4.5/
c  for 1997 year
      data tab97s/ 6250.,3.,1.e20,4.5/
      data tab97h/10000.,3.,1.e20,4.5/
      data tab97m/12500.,3.,1.e20,4.5/
c  arrays for conn cap gains,interest,& dividends
      data tab/20000.,0.,22000.,.01,24000.,.02,28000.,.03,
     &     30000.,.04,35000.,.05,40000.,.06,
     &     50000.,.075,100000.,.08,1.e20,.09/
      data tab84/50000.,0.,60000.,.06,70000.,.08,80000.,.1,100000.,.12,
     & 1.e20,.13/
      data tab85/50000., 0.,54000.,.01,58000.,.02,62000.,.03,66000.,.04,
     &           70000.,.05,74000.,.06,78000.,.07,82000.,.08,
     &           86000.,.09,90000.,.10,100000.,.12,1.e20,.13/
      data tab86/54000., 0.,58000.,.01,62000.,.02,66000.,.03,70000.,.04,
     &           74000.,.05,78000.,.06,82000.,.07,86000.,.08,90000.,.09,
     &           100000.,.11,1.e20,.12/
      data tab89/54000., 0.,  56000., .01, 58000., .02, 60000., .03,
     &           62000.,.04,  66000., .05, 70000., .06,
     &           74000.,.07,  78000., .08, 82000., .09,
     &           86000.,.10,  90000., .11, 100000.,.13, 1.e20,  .14/
      data tab91/54000.,  0., 56000., .075,58000., .015, 60000., .02,
     &           62000., .028,66000., .035,70000., .04,  74000., .048,
     &           78000., .055,82000., .06, 86000., .068, 90000., .075,
     &           100000.,.088,  1.e20, .095/

      amcred = 0.
      rt     = 0.
c  AGI
      subract=data(22)+xif(law.le.1993,data(26))
      agi=comnew(2)
      if(law.ge.1985)agi=agi-comnew(79)
      if(law.ge.1991)agi=agi-subract
c Exemptions
      if(law.le.1990)exemp=(data(7)+data(9)+data(10))*100.
c exemptions after 1991 based on agi and marital status
c  single exemption 1991
      if(law.ge.1991.) then
        if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)then
          if(agi.le.24000.) exemp=12000.
          if(agi.ge.35001.) exemp=0.
          if(agi.ge.24001.and.agi.le.35000.) then
            nagi=int((agi-24000.)/1000.)+1
            exemp=12000.-(nagi*1000.)
          endif
c head of household exemption 1991
        elseif(data(2).eq.4.or.data(2).eq.7)then
          if(agi.le.38000.) exemp=19000.
          if(agi.ge.56001.) exemp=0.
          if(agi.ge.38001..and.agi.le.6000.) then
             nagi=int((agi-38000.)/1000.)+1
             exemp=19000.-(nagi*1000)
          endif
c  married filing jointly or widower exemption 1991
        else
          if(agi.le.48000.) exemp=24000.
          if(agi.ge.71001.) exemp=0.
          if(agi.ge.48001..and.agi.le.71000.) then
             nagi=int((agi-48000.)/1000.)+1
             exemp=24000.-(nagi*1000.)
          endif
        endif
      endif
c Cap Gains, Dividends, and Interest Liability
      gain=comnew(6)+data(18)
      if(law.le.1990) then
        cgtax=max(0.,(gain-exemp)*.07)
      else if(law.eq.1991) then
        cgtax=max(0.,min(.034*agi,
     &               (gain-100.*(data(7)+data(9)+data(10)))*.0475))
      endif
      divint=data(12)+data(14)
      if(law.lt.1983)call cttab(tab  ,10,agi,data(12),divtax,rt)
      if(law.ge.1983)call cttab(tab  ,10,agi,divint,divtax,rt)
      if(law.eq.1984)call cttab(tab84,6,agi,divint,divtax,rt)
      if(law.eq.1985)call cttab(tab85,13,agi,divint,divtax,rt)
      if(law.ge.1986.and.law.le.1988)
     & call cttab(tab86,12,agi,divint,divtax,rt)
      if(law.ge.1989.and.law.le.1990)
     & call cttab(tab89,14,agi,divint,divtax,rt)
      if(law.eq.1991)call cttab(tab91,14,agi,divint,divtax,rt)
c Calculation of Tax
      if(law.le.1990)then
        taxinc = gain + divint
        statax=cgtax+divtax
      else if(law.ge.1991)then
        taxinc= max(0.,agi - exemp)
        rt=0.045
        if(law.eq.1991) rt=0.015
        if(law.le.1995) then
           xtax = taxinc * rt
        elseif(law.eq.1996) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)
     &    call look(tab96s,taxinc,2,n,xtax,1.,0.,rt)
          if(data(2).eq.4.or.data(2).eq.7)
     &    call look(tab96h,taxinc,2,n,xtax,1.,0.,rt)
          if(data(2).eq.5.or.data(2).eq.2)
     &    call look(tab96m,taxinc,2,n,xtax,1.,0.,rt)
        elseif(law.eq.1997) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)
     &    call look(tab97s,taxinc,2,n,xtax,1.,0.,rt)
          if(data(2).eq.4.or.data(2).eq.7)
     &    call look(tab97h,taxinc,2,n,xtax,1.,0.,rt)
          if(data(2).eq.5.or.data(2).eq.2)
     &    call look(tab97m,taxinc,2,n,xtax,1.,0.,rt)
        endif
c Personal Tax Credits
c credp - percentage rate---
       if(law.ge.1991.and.law.le.1994) then
        if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)
     &    credp=tablk(Bsin,5,agi,data)
        if(data(2).eq.4.or.data(2).eq.7) credp=tablk(Bhead,5,agi,data)
        if(data(2).eq.2.or.data(2).eq.5) credp=tablk(Bjoin,5,agi,data)
       elseif(law.ge.1995) then
        if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)
     &    credp=tablk(B95sin,28,agi,data)
        if(data(2).eq.4.or.data(2).eq.7)
     &   credp=tablk(B95head,28,agi,data)
        if(data(2).eq.2.or.data(2).eq.5)
     &   credp=tablk(B95join,28,agi,data)
       endif
c---------------------------
       ytax=xtax*credp
       inctax=xtax-ytax
       statax=inctax
       if(law.eq.1991) statax = statax + cgtax + divtax
c---------------------------
       sep=data(3)
       mst = int(data(2))
       if(law.ge.1993.and.data(81).gt.0.) then
         xprefs=comnew(69)-subract
         if(data(2).eq.3.or.data(2).eq.6.and.xprefs.gt.165000.) then
           if(xprefs.gt.255000.)then
             xprefs=xprefs+22500.
           else
             xprefs=xprefs+.25*(xprefs-165000.)
           endif
         endif
         xemp=sorm(mst,33750.,45000./sep)
         xln9=max(0.,xprefs-sorm(mst,112500.,150000./sep))*.25
         xemp=max(0.,xemp-xln9)
         xln11=max(0.,xprefs-xemp)
         if(xln11.gt.0.) then
           if(xln11.gt.(175000./sep)) then
             xln12=(45500./sep)+(xln11-175000.)*.28-xif(law.ge.1994,
     &        3500./sep)
           else
             xln12=xln11*.26
           endif
           if(law.le.1993) then
             amt=max((xln12*.23)-statax,0.)
           else if(law.ge.1994) then
             amt    = max(min(xln12*.19,xprefs*.05)-inctax,0.)
c amcred - Adjusted Net Connecticut Minimum Tax Credit since 1994
c line 7 Form CT-1040 in 1994
             amcred = min(xln12*.19,max((-amt),0.))
           endif
         else
           amt=0.
         endif
         statax = max(statax - amcred,0.)
         statax=  max(statax + amt   ,0.)
       endif
c Credit for property taxes paid on your primary residence and/or
c motor vehicle : since 1996 year and not more than $100
       if(law.ge.1996) then
          crprop=min(100.,data(54))
          statax=max(0.,statax-crprop)
       endif
      endif
      return
      end
c
      subroutine cttab(tab,n,agi,div,statax,rate)
      dimension tab(2,n)
      statax=0.
      do 10 i=1,n
      rt=tab(2,i)
      if(rt.ge..15)write(*,*)'TAX RATE ERROR IN CTTAX'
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
c     Updated through 1997
      subroutine detax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,17),tab77(17),tab79(17),tab80(17)
      dimension tab85(17),tab86(17),tab87(17),tab88(17),
     &tab96(17),tab97(17)
      dimension data(255),comnew(255),xmp(1977:1997,3),ded(1977:1986),
     & xcoef(1991:1997)
      data xcoef/1.,1.0525,1.0845,1.118,1.147,1.1795,1.212/
      data tab /     1000., 0.,  2000., 0.,  3000., 0.,  4000., 0.,
     &  5000., 0.,   6000., 0.,  8000., 0., 10000., 0., 15000., 0.,
     & 20000., 0.,  25000., 0., 30000., 0., 40000., 0., 50000., 0.,
     & 75000., 0., 100000., 0.,  1.e20, 0./
c Rates change, brackets don't.  Later these rates will be substituted
c  into the "tab" array.
      data tab77/1.6,2.2,3.3,4.4,5.5,6.6,7.7,3*8.8,9.3,9.9,
     &           12.1,13.2,15.4,16.5,19.8/
      data tab79/1.5,2.1,3.15,4.3,5.35,6.4,7.45,8.4,8.5,8.6,
     &           9.05,9.65,11.55,12.8,14.45,15.5,16.65/
      data tab80/1.4,2.0,3.0,4.2,5.2,6.2,7.2,8.0,8.2,8.4,8.8,9.4,
     &           11.,12.2,3*13.5/
      data tab85/1.3,1.8,2.6,3.8,4.7,5.6,6.5,7.2,7.4,7.6,7.9,8.5,
     &           9.9,11.0,3*12.2/
      data tab86/1.2,1.6,2.4,3.5,4.3,5.1,5.9,6.6,6.7,6.9,7.2,7.7,
     &           9.0,4*9.7/
      data tab87/1.0,1.4,2.2,3.2,3.9,4.6,5.4,6.0,6.1,6.3,6.5,7.0,8.2,
     &           4*8.8/
      data tab88/0.,0.,3.1,2*3.2,3*5.0,2*6.,6.6,7.0,7.6,
     &           4*7.7/
      data tab96/0.,0.,3.1,2*3.2,3*5.0,2*6.,6.4,6.66,7.1,
     &           4*7.1/
      data tab97/0.,0.,3.,3.1,2*3.1,4.8,4.85,4.9,2*5.8,6.16,6.44,
     &           4*6.9/

      data xmp/8*600.,800.,2*1000.,8*1250.,2*0., 11*1.0,10*0., 10*0.,
     & 2*.25,9*.5/
      data ded/10*.2/
      do 20 i=1,17
         if(law.eq.1977.or.law.eq.1978) tab(2,i)=tab77(i)
         if(law.eq.1979) tab(2,i)=tab79(i)
         if(law.ge.1980.and.law.le.1984) tab(2,i)=tab80(i)
         if(law.eq.1985) tab(2,i)=tab85(i)
         if(law.eq.1986) tab(2,i)=tab86(i)
         if(law.eq.1987) tab(2,i)=tab87(i)
         if(law.ge.1988.and.law.le.1995) tab(2,i)=tab88(i)
         if(law.eq.1996) tab(2,i)=tab96(i)
         if(law.eq.1997) tab(2,i)=tab97(i)
20    continue

      rt=0.
c   AGI
c    can't add fed tax refund or subtract interest on US obligations
c    adjustment for poor and elderly/can't calculate for disabled
      agi=comnew(2)
      texp=data(7)
      bexp=data(9)+data(10)
      eary=data(11)+data(17)+data(21)
      pension=data(20)+data(72)

      if(agi.le.(10000.*texp).and.eary.le.(2500.*texp))
     &  agi=agi-(2000.*bexp)
c     under 60 pnsion exclusion
      agi=agi-(min((2000.*texp),pension))-data(22)
c     additional pnsion exclusion for those over 60
      if(law.ge.1984) then
        agi=agi-twn((pension-2000.),0.,1000.*data(9))
        agi=agi-comnew(79)
      endif
c     DEDUCTIONS
c     when 1987 data is in use; after 1988 separate filers are allowed
c     different passive real estate losses than fed
      mst=data(2)
      if(law.le.1987) then
        stded=min(1000./data(3),.1*max(0.,agi))
      else if(law.ge.1988) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then
          stded=1300.
        else
          stded=(1600./data(3))
        endif
      endif
      if(law.ge.1987)stded=stded+(bexp*1000.)
      xitded = comnew(24)-data(50)
      if(law.ge.1981) xitded = xitded+data(34)
      if(law.le.1986) then
          ylimi = ded(law)
          char = data(58)+data(59)+data(60)
          xitded = xitded-max(char-ylimi*max(0.,agi),0.)
      endif
      if(law.eq.1987) xitded = xitded * 1.12
c limits put on xitded like federal limits
      if(law.ge.1991) then
         if(mst.eq.2.and.law.eq.1991) then
            limit = 100000.*xcoef(law)
            if(agi.gt.limit)
     &       xitded = xitded -min(.80*xitded,(agi-limit)*.03)
         elseif(data(03).eq.2) then
            limit = 50000.*xcoef(law)
            if(agi.gt.limit) xitded = min(.80*xitded,(agi-limit)*.03)
         endif
      endif
      deduc = max(stded,xitded)
c A taxpayer can elect to use the standard deduction even he uses
c itemized deductions in the Federal law.
c     EXEMPTIONS
      num=comnew(68)
      if(law.eq.1989)num=num+data(9)
      if(law.le.1987) then
        exemp=(num*xmp(law,1))+twn(comnew(1),0.,300.*texp)
c since 1996 only personal exemption credit exists, no exemptions
      else if(law.ge.1988) then
        exemp=(num*xmp(law,1))
      endif
      taxinc = max(0.,agi - deduc - exemp)
      call look(tab,taxinc,17,n,statax,1.,0.,rt)
      cred=comnew(53)*xmp(law,3)
      if(law.ge.1977)cred=cred+ min(5.*data(38),200.)
c- since-1996-$100-times-exemptions-plus-age-ex.----
      if(law.ge.1996) cred = cred+(num + data(9))*100.
c---------------------------------------------------
      statax=max(0.,statax-cred)
1     format(1x,10f8.0)
      return
      end
c
c  DISTRICT OF COLUMBIA
c  State 9
c
c  Status: Updated through 1997
      subroutine dctax(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
c     xmp and ylowrt should be dimensioned through 1993?
      dimension tab77(2,10), tab87(2,3), xmp(1977:1997),tab88(2,3)
      dimension prop1(2,7), prop2(2,5), xtra(1987:1997)
      dimension ylowj(0:4,1987:1997)
      dimension ylows(0:2,1987:1997), ylowh(0:2,1987:1997)
      dimension data(255),comnew(255)
      integer dx2
      data tab77 /  1000., 2.,  2000., 3.,  3000., 4.,  4000.,  5.,
     &  5000., 6., 10000., 7., 13000., 8., 17000., 9., 25000., 10.,
     &  1.e20, 11./
      data tab87/  10000., 6., 20000., 8., 1.e20, 10./
      data tab88/  10000., 6., 20000., 8., 1.e20, 9.5/
      data xmp/10*750.,885.,1025.,1160.,1270.,7*1370./
      data prop1 / 3000., .015, 5000., .02, 7000., .025, 10000.,
     &  .03, 15000., .035, 20000., .04, 1.e20, 100. /
      data prop2 / 5000., .01, 10000., .015 , 15000., .02, 20000.,
     &  .025, 1.e20, 100. /
c     starting points for low income credit
      data ylowj/227.4,  284.7,  267.6,  250.5,  233.4,
     &           293.0,  266.,   242.0,  215.0,  191.0,
     &           293.0,  260.,   227.0,  194.0,  158.0,
     &           302.0,  263.,   227.0,  191.0,  152.0,
     &           317.0,  272.,   230.0,  188.0,  143.0,
     &           353.0,  311.,   272.0,  233.0,  191.0,
     &           371.0,  329.,   290.0,  251.0,  209.0,
     &           392.0,  353.,   317.0,  281.0,  242.0,
     &           410.0,  371.,   335.0,  299.0,  260.0,
     &           425.0,  389.,   356.0,  323.0,  287.0,
     &           449.0,  413.,   380.0,  347.0,  311.0/
      data ylows/93.3, 112.8, 104.7,  116.0, 101.,  83.0,
     &           116., 92.0,   68.0,  122.,  95.0,  65.0,
     &           131., 101.,   68.0,  152.,  125.,  95.0,
     &           161., 134.,  104.0,  173.,  149.,  122.,
     &           182., 158.,  131.0,  191.,  170.,  146.,
     &           206., 185.,  161.0/
      data ylowh/40.2, 143.7, 135.6,  140.0, 122.0, 107.,
     &           134., 110.0,  86.0,  137.0, 107.0,  80.,
     &           146., 113.0,  83.0,  170.0, 140.0, 113.,
     &           185., 155.0, 128.0,  200.,  173.,  149.,
     &           212., 185.0, 161.0,  224.,  200.,  179.,
     &           239., 215.0, 194.0/
c     ylowrt for 1989 should be 51
      data xtra/ 60.9, 54., 51.,45.,48., 57., 57., 63.,
     &69.,72.,78.   /

      rt=0.
C     AGI
      if(law.le.1981) then
        addit=divexc(data,comnew,law)+comnew(12)+comnew(14)+data(30)
        subtra=comnew(78)+data(22)+data(26)
        agi=comnew(2)+addit-subtra
      else if(law.ge.1982) then
        agi=comnew(2)-data(22)
        if(law.ge.1982.and.law.le.1986) then
          agi=agi+ comnew(32)
        endif
        if(law.ge.1984)agi=agi-comnew(79)
c       government employee pnsion exclusion
        if(law.ge.1986)agi=agi-min(3000.,data(72))
      endif
c  Standard Deduction
      if(law.le.1981) then
        stded=twn(.1*agi,0.,1000./data(3))
      else if(law.ge.1982.and.law.le.1986) then
        stded=1000./data(3)
      else if(law.ge.1987) then
        stded=2000./data(3)
      endif
c  Itemized Deductions
      if(law.le.1981) then
        xitded=(comnew(24)-max(comnew(23)-.15*max(agi,0.),0.)-data(60)-
     &   data(65))*comnew(26)
      else
        xitded=(comnew(24)-data(50)-data(60))*comnew(26)
      endif
      deduc=max(stded,xitded)
c     Exemptions
c  exemptions equal to exemptions of irs code with modifications
      amnt=xmp(law)
      exemp=(data(7)+data(8)+data(9)+data(10))*amnt
      if(data(2).eq.4..or.data(2).eq.7.)exemp= exemp+ amnt
      taxinc=max(0.,agi-deduc-exemp)
      if(law.le.1986) then
        call look(tab77,taxinc,10,n,statax,1.,0.,rt)
      else if(law.eq.1987) then
        call look(tab87,taxinc,3,n,statax,1.,0.,rt)
      else if(law.ge.1988) then
        call look(tab88,taxinc,3,n,statax,1.,0.,rt)
      endif
c     Credits
c Credit for D.C. campaign contributions through 1988
      polcr=0.
      if(law.le.1982) then
        polcr=twn(.5*comnew(25),0.,25.*data(7))
      elseif(law.ge.1983.and.law.le.1988) then
        polcr=twn(.5*comnew(25),0.,50.*data(7))
      endif
c Credit for child care expenses 6% of employment related expenses
c for years ..-1980,
c 30% of the credit allowed on the Federal form for 1981-1988
c 32% of the credit allowed on the Federal form for 1989-1997
      chcr=0.
      if(law.le.1981) then
         chcr=comnew(76)*.06
      elseif(law.ge.1982.and.law.le.1988) then
         chcr=comnew(53)*.3
      else
         chcr=comnew(53)*.32
      endif
c   refund credit  property tax credit
      pcred=0.
      ptax=0.
      if(hy.le.20000.) then
        qu=data(9)+data(10)
        ptax=max(.15*rent,data(51))
        if(qu.ge.1) then
          pcred=max(0.,(ptax-tablki(prop2,5,hy,data)*hy))
        else
          pcred=max(0.,(ptax-tablki(prop1,7,hy,data)*hy))
          if(hy.lt.3000) then
             pcred=.95*pcred
          else
             pcred=.75*pcred
          endif
        endif
        credit=twn(pcred,0.,750.)
      endif
c     low income tax credit in DC since 1987
c tables change in 1988, 1989, 1990 is this a correct way of doing it???
c what is dx1 doing???
      ycr = 0.
      if(comnew(1).lt.1..and.law.ge.1987) then
        allow = data(7)+data(8)+data(9)+data(10)-1.
        dx2 = data(9)+data(10)
        if(data(2).ne.2) dx2 = min(data(9)+data(10),2.)
        if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6) then
          ycr = ylowj(dx2,law)/data(3)
          ycr = ycr + xtra(law)*allow
        else if(data(2).eq.1) then
          ycr = ylows(dx2,law) + xtra(law)*allow
        else if(data(2).eq.4.or.data(2).eq.7) then
          ycr = ylowh(dx2,law) + xtra(law)*allow
        endif
      endif
      credit = credit + chcr + ycr + polcr
      statax=max(0.,statax-credit)
      return
      end
c  GEORGIA
c  State 11

c  Updated through 1998
c
      subroutine gatax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      dimension tabs(2,6),tabm(2,6),gmp(7),fmp(7),rtmax(1977:1998)
      dimension xmp(1977:1998)
      real lic(5,2)
      data lic/6000.,26.,8000.,20.,10000.,14.,15000.,8.,20000.,5./
      data tabs/   750.,   1.,  2250.,  2.,  3750.,  3.,  5250.,  4.,
     &  7000., 5., 1.e20,  6./
      data tabm/  1000.,   1.,  3000.,  2.,  5000.,  3.,  7000.,  4.,
     & 10000., 5., 1.e20,  6./
c     Georgia unemployment income limits
      data gmp/ 20000., 25000., 3*20000., 0., 20000./
c     Federal unemployment income limits
      data fmp/ 12000., 18000., 3*20000., 0., 12000./
c     Retirement income exclusion maximums; not limited to pnsions
      data rtmax/ 5*0., 4*2000., 3*4000.,4*8000.,10000.,11000.,4*12000./
c     exemptions for dependents, age and blindness,& + for hohs w/ deps
      data xmp/ 10*700., 7*1500., 2000.,3*2500.,2700./
      rt=0.
      mst =data(2)
      sepret=data(3)
      nfile = int(filing(mst,1.,2.,3.,2.))
c     AGI
      agi=comnew(2)
      if(law.le.1986)agi=agi-data(22)
c   for years 1982-1986 (inclusive) Georgia used 1981 federal law
      if(law.ge.1982.and.law.le.1986) then
         stira=min(max(data(29)-(comnew(11)-500.),0.),500.)
         stklim=min(data(28),7500.)
         if(law.eq.1985.or.law.eq.1986)stklim=min(stklim,.15*comnew(37))
         stkeo=max(comnew(14)-stklim,0.)
         agi=agi+stira+stkeo
         agi=agi+comnew(32)
         if(law.eq.1982) then
           agi=agi-twn(data(13),0.,(200./data(3)))
         endif
         gemp=gmp(mst)
         femp=fmp(mst)
         stutx=min(.5*max(data(82)+agi-gemp,0.),data(82))
         fdutx=min(.5*max(data(82)+agi-femp,0.),data(82))
         agi=agi+(stutx-fdutx)
         if(data(9).gt.0) then
           if(data(71).ge.(100000/data(3))) then
             glim=(25000/data(3))
             flim=data(71)-(100000./data(3))
             agi=agi+twn(flim,0.,glim)
           endif
         endif
      endif
      old=data(9)+data(10)
      rtexc=0.
      if(old.gt.0) then
        rtexc=min(comnew(2),rtmax(law)*old)
        if(law.ge.1986.and.law.le.1988) then
          if(comnew(37).gt.(1200.*data(7))) rtexc=0.
        endif
        if(law.ge.1989) then
          rter=min(comnew(37),(4000.*data(7)))
          rtexc=min(data(7)*rtmax(law),rter+comnew(65)-comnew(37))
        endif
        agi=agi-rtexc
      endif
      if(law.ge.1984)agi=agi-comnew(79)
c    EXEMPTIONS
      if(law.le.1986.or.law.ge.1994.and.law.le.1997) then
       exemp=data(7)*1500.+(data(8)+old)*xmp(law)
       if(law.le.1986.and.nfile.eq.3.and.data(8).gt.0) exemp=exemp+800.
      else if(law.ge.1987.and.law.le.1993.or.law.eq.1998) then
       exemp=xmp(law)*(data(7)+data(8)+old)
      endif
c    STANDARD DEDUCTIONS
      if(law.le.1982) then
        stded=twn(.15*agi,1300./data(3),2000./data(3))
      else if(law.ge.1983.and.law.le.1986) then
        stded=twn(.15*agi,1500.,2000.)
        if(nfile.eq.2) then
          stded=twn(.18*agi,(1700./data(3)),(3000./data(3)))
        endif
      else if(law.ge.1987) then
        stded=2300. + (old*700.)
        if(nfile.eq.2)stded=(3000./data(3)) + (old*700.)
      endif
c    ITEMIZED DEDUCTIONS
      xitded=comnew(24)*comnew(26)
      if(law.le.1986) then
        schedA=data(50)+data(55)
        xitded=(comnew(24)-schedA)*comnew(26)
c       GA uses 1982 fed medical and casualty provisions, 1983-86
        agix=max(agi,0.)
        gins=min(.5*data(47),150.)
        gmed=((data(48)-(.01*agix))+data(47)-gins+data(49)-(.03*agix))+
     &    gins
        gxit=max((gmed-comnew(20)),0.)
        if(law.ge.1983)xitded=xitded+gxit
      endif
      deduc=max(xitded,stded)
      taxinc=max(0.,agi-deduc-exemp)
      if(nfile.eq.1) then
          call look(tabs,taxinc,6,n,statax,1.,0.,rt)
      else
          taxy=taxinc*sepret
          call look(tabm,taxy,6,n,statax,1.,1.,rt)
          statax=statax/sepret
      endif
c
c   CREDITS
c
      credit=0.
      chcr=0.
c Child Care Credit is no longer allowable in 1987
      if(law.ge.1978.and.law.le.1986) then
        chmax=twn(data(8)*2000.,2000.,4000.)
        chexp=min(data(64),chmax,(max(data(11)+data(17),0.)))
        chcr=chexp*.02
        if(chcr.gt.80.)write(*,*)'Ga child care credit out of range.'
      endif

c Low-Income Credit exists through 1986 and since 1992
      ycred=0.
      if(law.le.1986) then
       if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
         txp=1.
       else
         txp=2.
       endif
       ycred=max(0.,min((15.*txp),(15.*txp-(comnew(2)-(3000.*txp)))))
      else if(law.ge.1992.and.law.le.1997) then
       do 1 j=1,5
         if(comnew(2).lt.lic(j,1)) ycred=lic(j,2)*(data(7)+data(8)+
     &                                             2*old)
    1  continue
      endif
      solar=0.
      solar=min(data(38),1000.)
      credit=chcr+ycred+solar
      statax=max(0., statax-credit)
      return
      end
c   HAWAII
c   State 12
c
c   Updated through 1997
c
      subroutine hitax(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension stab77(2,12),stab87(2,8),stab88(2,8), stab89(2,8)
      dimension htab77(2,12),htab87(2,8),htab88(2,8), htab89(2,8)
      dimension ex77(2,12),ex80(2,12),ex88(2,8)
      dimension food(1977:1997)
c    all are Ok,  except hh(pre 1987) -I kept the old value in
      dimension data(255), comnew(255), std(1977:1997,7),
     &   xmp(1977:1997),gencrd(1977:1995),rtab(1977:1997)
      real nover
c   separate tax rates for single&married and heads of households
      data stab77/      500.,  2.25,  1000.,  3.25,   1500.,  4.50,
     &  2000.,  5.00,  3000.,  6.50,  5000.,  7.50,  10000.,  8.50,
     & 14000.,  9.50, 20000., 10.00, 30000., 10.50, 100000., 11.00,
     &  1.e20, 11.00/
      data stab87/     1000.,  2.23,  2000.,  4.25,   3000.,  6.25,
     &  5000.,  7.25, 10000.,  8.25, 14000.,  9.25,  20000.,  9.75,
     &  1.e20, 10.00/
      data stab88/     1200.,  2.25,  2200.,  4.25,   3200.,  6.25,
     &  5200.,  7.25, 10200.,  8.25, 14200.,  9.25,  20200.,  9.75,
     &  1.e20, 10.00/
      data stab89/     1500.,  2.00,  2500.,  4.00,   3500.,  6.00,
     &  5500.,  7.25, 10500.,  8.00, 15500.,  8.75,  20500.,  9.5,
     &  1.e20, 10.00/
      data htab77/      500.,  2.25,  1000.,  2.75,   1500.,  3.90,
     &  2000.,  4.10,  3000.,  5.50,  5000.,  6.60,  10000.,  7.90,
     & 20000.,  9.15, 30000., 10.05, 40000., 10.50,  60000., 10.75,
     &  1.e20, 11.00/
      data htab87/     1000.,  2.25,  2000.,  3.25,   3000.,  5.25,
     &  5000.,  6.25, 10000.,  7.25, 20000.,  8.90,  40000.,  9.80,
     &  1.e20, 10.00/
      data htab88/     1200.,  2.25,  2200.,  3.25,   3200.,  5.25,
     &  5200.,  6.25, 10400.,  7.25, 20400.,  8.90,  40400.,  9.80,
     &  1.e20, 10.00/
      data htab89/     1500.,  2.00,  2500.,  3.00,   3500.,  4.50,
     &  5500.,  5.90, 11000.,  7.25, 21000.,  8.60,  41000.,  9.60,
     &  1.e20, 10.00/
c    arrays for changing excise tax exemption amounts
      data ex77/ 5000.,   40.,  6000.,  32.,   7000.,   28.,
     &  8000.,  26.,   9000.,   22., 10000.,   20.,  11000.,   17.,
     & 12000.,  14.,  13000.,  11., 14000.,    8.,  20000.,    6.,
     & 1.e20,0./
      data ex80/ 5000.,   48.,  6000.,   39.,   7000.,   34.,
     &  8000.,  32.,   9000.,   27., 10000.,   24.,  11000.,   20.,
     & 12000.,  17.,  13000.,   14., 14000.,  10.,  20000.,    8.,
     & 1.e20,0./
       data ex88/     6000.,55.,8000., 45.,  10000.,   35.,
     & 12000.,  25.,  15000.,   20., 20000.,   15.,  30000.,   10.,
     & 1.e20,0./
      data std/   5*1000., 5*800.,2*1000.,9*1500., 10*1000.,2*1700.,
     &  9*1900.,  10*500., 2*850.,9*950.,  5*1000.,5*800.,2*1500.,
     &  9*1650.,  10*1000.,2*1700.,9*1900.,  10*500., 2*850.,9*950.,
     &  5*1000.,  5*800.,  11*1500./
      data xmp/3*750.,5*1000.,13*1040./
      data gencrd/4*0.,100.,25.,6*1.,125.,60.,5*1./
      data rtab/4*20.,17*50./
      data food/10*0.,3*45.,5*55.,3*27./
      rt=0.
c     AGI
      agi = comnew(2)
c    EXEMPTIONS
      exemp=(data(7)+data(8)+data(9))*xmp(law)
c    disability exemption is exclusive of other exemptions
      if(data(10).gt.0.) then
        exemp=7000.*data(10)
        if(data(10).eq.1.and.data(9).eq.2)exemp=9080.
        if(data(10).eq.1.and.data(9).eq.1)exemp=8040.
      endif
c     DEDUCTIONS
      mst=data(2)
      stded=std(law,mst)
      if(law.eq.1980) stded=min(max(0.,.1*agi),stded)
      if(law.le.1984.and.law.ge.1983) stded=stded
     & + (data(58)+data(59))*.25
      if(law.eq.1985) stded=stded + (data(58)+data(59))*.5
      if(law.eq.1986) stded=stded + data(58)+data(59)
c For tax years beginning after 1986, the zero bracket amount
c has been replaced by the standard deduction
      xitded=(comnew(24)-data(50))*comnew(26)
      if(law.le.1986.and.law.ge.1982) then
           xitded=xitded-std(law,mst)
           stded =stded -std(law,mst)
      endif
c For years before 1987 std(law,mst) is the zero bracket amount
      statax=0.
      do 100 iter=1,2
        xitded=xitded+statax
        deduc=max(xitded,stded)
        taxinc=max(0.,agi - exemp - deduc)
        if (mst.eq.4.or.mst.eq.7) then
             if(law.le.1986)then
                 call look(htab77,taxinc,12,n,statax,1.,0.,rt)
             else if(law.eq.1987) then
                 call look(htab87,taxinc,8,n,statax,1.,0.,rt)
             elseif(law.eq.1988) then
                 call look(htab88,taxinc,8,n,statax,1.,0.,rt)
             elseif(law.ge.1989) then
                 call look(htab89,taxinc,8,n,statax,1.,0.,rt)
             endif
        elseif(mst.ne.4.and.mst.ne.7) then
             if(law.ge.1982.and.law.le.1986) then
                taxy=taxinc-std(law,mst)
             else
                taxy=taxinc
             endif
             if(mst.eq.2)taxy=taxy/2.
             if(law.le.1986)then
                 call look(stab77,taxy,12,n,statax,1.,0.,rt)
             else if(law.eq.1987) then
                 call look(stab87,taxy,8,n,statax,1.,0.,rt)
             else if(law.eq.1988) then
                 call look(stab88,taxy,8,n,statax,1.,0.,rt)
             else if(law.ge.1989) then
                 call look(stab89,taxy,8,n,statax,1.,0.,rt)
             endif
             if(mst.eq.2)statax=statax*2.
        endif
100   continue
c   CREDITS
c   credits which can not exceed total tax amount
c     lose 1% for each 2K income over 10000.
      nover=min(5.,aint((agi-10000.)/2000.))
      child=0.
      if(law.le.1989)child=comnew(76)*(.15-(nover*.01))
      if(law.ge.1990)child=comnew(76)*(.25-(nover*.01))
c child care never previously included???
c The General Income Tax Credit is not available in 1996+
      gencr = 0.
      if(law.le.1995) then
        gencr = (gencrd(law)*(data(7)+data(8))) + child
        if(law.ge.1979) gencr = gencr + data(34)
        if(law.le.1979) gencr = gencr + .5*data(35)
        if(law.ge.1981.and.law.le.1986) gencr = gencr+(.6*data(38))
      endif
c not able to calc energy conservation credit (1990):not in PC Tax files
c not able to calc new employee credit(1990):not in PC Tax files
c   credits which can be included in a refund
c   actual law treats surviving spouse as joint return
      xnum=comnew(68)+xif(mst.eq.5,1.)
      rcred=xif(law.le.1988.and.agi.lt.20000..and.rent.gt.1000.,
     &                  rtab(law)*xnum)
      rcred=xif(law.ge.1989.and.agi.lt.30000..and.rent.gt.1000.,
     &                  rtab(law)*xnum)
c renters credit 30% of fed credit (1990)
      rcred=rcred*max(data(9),1.)
c The Excise Credit  is repealed in 1995
      exc=0.
      if(law.le.1979)then
          exc=tablk(ex77,12,agi,data)*max(data(9),1.)
        else if(law.ge.1980.and.law.le.1987) then
          exc=tablk(ex80,12,agi,data)*max(data(9),1.)
        elseif(law.ge.1988.and.law.le.1994) then
          exc=tablk(ex88,8,agi,data)*max(data(9),1.)
      endif
c The Food Credit
      foodcr=food(law)*(data(7)+data(8))
      credit = gencr + rcred + exc+foodcr
      statax=max(0.,statax - credit)
1     format(1x,10f8.0)
      return
      end

c  IDAHO
c  State 13
c  Updated through 1997
c
      subroutine idtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(100),comnew(100),itc,aif92(1991:1997),
     & xmp(1977:1997)
      real tabs77(2,6),tabs87(2,8),tabm77(2,6),tabm87(2,8),
     &ageded(1993:1997,2), dedj(1993:1997),deds(1993:1997),
     &dedh(1993:1997)
c ageded - delta for stded when a person is blind or aged
c      data ageded/2*750.,800.,850.,2*900.,2*950.,2*1000.,
c     &            2*600.,2*650.,2*700.,2*750.,2*800./
      data ageded/900.,2*950.,2*1000.,
     &            700.,2*750.,2*800./

c --- standard deductions for most people for 1993-1997
      data dedj/6200.,6350.,6550.,6700.,6900./
      data deds/3700.,3800.,3900.,4000.,4150./
      data dedh/5450.,5600.,5750.,5900.,6050./
c  ------------
      data aif92/1., 1.05, 1.0845, 1.118,1.147,1.1795,1.212/

      data tabs77 /1000., 2., 2000., 4., 3000., 4.5, 4000., 5.5, 5000.,
     &  6.5, 1.e20, 7.5 /
      data tabm77 /2000., 2., 4000., 4., 6000., 4.5, 8000., 5.5, 10000.,
     &  6.5, 1.e20, 7.5 /
      data tabs87 /1000., 2., 2000., 4., 3000., 4.5, 4000., 5.5, 5000.,
     &  6.5,  7500., 7.5, 20000., 7.8, 1.e20, 8.2 /
      data tabm87 /2000., 2., 4000., 4., 6000., 4.5, 8000., 5.5, 10000.,
     &  6.5, 15000., 7.5, 40000., 7.8, 1.e20, 8.2 /
c XMP - exemption amount
      data xmp/3*750.,5*1000.,1040.,1080.,2*1900.,2000., 2050.,
     &2150., 2300., 2350.,2450.,2500.,2550.,2650./
      mst=data(2)
      sep=data(3)
      rt=0.
      nblage=data(9)+data(10)
c     AGI
c  basically federal agi definition
      agi=comnew(2)
      if(law.ge.1978) then
c       state tax refunds,child care costs,alt energy costs
        agi=agi-data(22)-comnew(76)-data(38)
c  wages from jobs credit
        if(law.ge.1979.and.law.le.1986) agi=agi-xjobs(data,law)
        if(law.ge.1984)agi=agi-comnew(79)
      endif
c     Deductions
c State Tax Declaration Phaseout
      tx=data(50)+data(55)
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*(data(50)+data(55))
          endif
        endif
      endif
      xitded=max(0.,comnew(24)-tx)
c standard deduction equals fed standard deduction most years
      if(law.eq.1977) then
        if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
          stded=twn(.16*agi,1700.,2400.)
        else
          stded=twn(.16*agi,2100.,2800.)
        endif
      else if(law.ge.1978.and.law.le.1992) then
        stded=comnew(3)
        if(law.ge.1982.and.law.le.1986)stded=stded+comnew(81)
        if(sep.eq.2) then
          if(law.ge.1988.and.law.le.1989) then
             stded= stded-150.*nblage
          elseif(law.eq.1990) then
             stded= stded-150.*nblage+25.
          elseif(law.ge.1991.and.law.le.1992) then
             stded= stded-200.*nblage
          endif
        endif
      else if(law.ge.1993) then
        if(mst.eq.1) then
           stded=deds(law)
        else if(mst.eq.4.or.mst.eq.7) then
           stded=dedh(law)
        else
           stded=dedj(law)/sep
        endif
      endif
c nblage- number of age and blind exemptions
      if(nblage.ge.1.and.law.eq.1987) then
           if(mst.eq.1) then
              stded=3750.+750.*(nblage-1)
           else if(mst.eq.2.or.mst.eq.5) then
              stded=5600.+600.*(nblage-1)
           else if(mst.eq.3.or.mst.eq.6) then
              stded=3100.+600.*(nblage-1)
           else
              stded=5100.+800.*(nblage-1)
           endif
      elseif(nblage.ge.1.and.law.ge.1993) then
           if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
              nmst=1
           else
              nmst=2
           endif
           stded=stded+ageded(law,nmst)*nblage
      endif

      deduc=max(xitded,stded)
c     Exemptions
      exemp =(data(7)+data(8)+data(9)+data(10))*xmp(law)
c  taxable income
      taxinc=max(0.,agi-deduc-exemp)
c  different tax scales for joint filers, and single hoh.s
      m=0
      if(data(2).eq.2.or.data(2).eq.4.or.data(2).eq.7)m=1
      if(data(2).eq.5.and.data(8).gt.0.)m=1
      if(law.le.1986) then
        if(m.eq.1)call look(tabm77,taxinc,6,n,statax,1.,0.,rt)
        if(m.ne.1)call look(tabs77,taxinc,6,n,statax,1.,0.,rt)
      else if(law.ge.1987) then
        if(m.eq.1)call look(tabm87,taxinc,8,n,statax,1.,0.,rt)
        if(m.ne.1)call look(tabs87,taxinc,8,n,statax,1.,0.,rt)
      endif
c     Credits
c  grocery credit
      grcred=(data(7)+data(8)+data(9))*15.
      if(law.eq.1977)grcred=grcred-(data(9)*10.)
      itc=min(data(33),.5*statax)
      polc=0.
      if(law.ge.1979)polc=min(.5*data(65),5.*data(7))
      charc=0.
      if(law.ge.1979.and.law.le.1981) then
        charc=min(.2*statax,.5*(data(58)+data(59)),50.*data(7))
c  doubled because another identical credit is added for youth
      else if(law.ge.1982.and.law.le.1987) then
        charc=min(.4*statax,.5*(data(58)+data(59)),150.*data(7))
      endif
      credit=itc+polc+charc

c     permanent builing fund tax
      lim=0.
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
        lim=2300.+xif(law.ge.1981,1000.)+(data(9)*1000.)
      else if(data(2).eq.2.or.data(2).eq.5) then
        lim=3400.+xif(law.ge.1981,2000.)+(data(9)*1000.)
      else if(data(2).eq.3.or.data(2).eq.6) then
        lim=750.+xif(law.ge.1981,250.)
      endif
      if(law.ge.1978) then
        if(agi.gt.lim.and.data(10).eq.0)statax=statax+10.
      endif

      credit=credit+grcred

      statax=max(0.,statax-credit)
      return
      end
c
c   ILLINOIS
c   State 14
c
c   Updated through 1997


      subroutine iltax(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      dimension rate(1977:1997)
      data rate/6*.025,.03,.0275,4*.025,.0275,8*.03/

      rt=rate(law)
c AGI
c illinois agi does not include federal div or cap gns exclusions
      agi=comnew(2)+divexc(data,comnew,law)+comnew(7)
c illinois does not tax retirement plans
      pension=data(20)+data(72)
      if(law.ge.1982)agi=agi-pension
      if(law.ge.1986)agi=agi-data(22)

c     EXEMPTIONS
      exemp=comnew(68)*1000.
      ptax=0.
      if(law.ge.1983.and.law.le.1990) then
         ptax=data(51)
c note: for tax years 1989 and 1990 you can take twice the property tax
c subtraction to which you would normally be entitled.
         if(law.ge.1989) ptax=ptax*2
      endif
      taxinc=max(0.,agi-exemp-ptax)

      statax=taxinc*rate(law)
c Since 1991 Tax credit for Illinois property tax paid
      if(law.le.1990) then
         pcred=0.
      else
         pcred=min(statax,.05*data(51))
      endif
      statax=statax-pcred
      gcred=data(34)
      statax=max(0.,statax-gcred)
c   grant for elderly's property taxes allowed?
      return
      end
c
c  INDIANA
c  State 15
c
c  Updated through 1997
c
      subroutine intax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),eld1(2,4), eld2(2,4)
      dimension ptab(2,8),rate(1977:1997)
      data eld1/ 1000., 65.,3000., 35.,10000., 25.,1.e20,0./
      data eld2/ 1000.,100.,3000., 50.,10000., 40.,1.e20,0./
      data ptab/ 500., .75, 1000., .7, 1500., .5, 2000., .4, 2500.,
     &      .3, 3000., .25, 4000., .2, 5000., .1 /
      data rate/3*.02,3*.019,4*.03,.032,10*.034/
      rt=rate(law)
c     AGI
      agi=comnew(2)-data(22)
      if(law.ge.1979)agi=max(0.,agi-min(rent,1500.))
      if(law.eq.1981)agi=agi+divexc(data,comnew,law)-min(data(12),100.*
     & data(7))
c     Exemptions
      exemp=0.
c     additional exemptions for elderly are correct
      if(law.le.1979) then
        exemp=(data(7)+data(9))*1000.+(data(8)+data(10))*500.
      else if(law.ge.1980.and.law.le.1984) then
        exemp=(comnew(68)+data(9))*500.
        if(data(2).eq.2) then
          xtra1=twn((agi/3)-500.,0.,500.)
          xtra2=twn(((agi*2)/3)-500.,0.,500.)
          xtra=xtra1+xtra2
        else if(data(2).ne.2) then
          xtra=twn(agi-500.,0.,500.)
        endif
        exemp=exemp+xtra
      else if(law.eq.1985.or.law.eq.1986) then
        exemp=comnew(68)*1000.
      else if(law.ge.1987) then
        exemp=(comnew(68)+data(9)+data(10))*1000.
c beginning in 1997 , an additional exemption of $500 is allowed for
c certain dependent children
        if(law.ge.1997) exemp=exemp+data(8)*500.
      endif
c     Calculation of Tax
      taxinc=max(0.,agi-exemp)
      statax=taxinc*rate(law)
      if(law.eq.1979)statax=statax*.85
c     Credits
c credit before 1981
      ptax=data(51)+.2*rent
      pcred=0.
      if(law.le.1980.and.data(9).gt.0)pcred=twn(tablk(ptab,8,hy,data)*
     & ptax,0.,500.)
c elderly credits for all years
      ecred=0.
      if(data(9).gt.0.) then
        if(law.le.1980)ecred=xif(hy.lt.15000.,25.)
        if(law.le.1979)ecred=ecred+2./15.*comnew(54)
        if(law.eq.1980)ecred=ecred+19./150.*comnew(54)
        if(law.ge.1981.and.law.le.1984) then
          ecred=tablk(eld1,4,agi,data)
          if(data(9).ge.2.and.data(2).eq.2) ecred=ecred+25.
        endif
        if(law.ge.1985) then
          ecred=tablk(eld2,4,agi,data)
          if(data(9).ge.2.and.data(2).eq.2)ecred=ecred + 40.
        endif
      endif
60    continue
      credit=pcred+ecred
c  negative tax is refunded; 2/13/91 new accounting for refundble credits
      statax=max(0.,statax - credit)
      if(law.ge.1980.and.law.le.1994)
     & statax=statax-min(data(38),max(statax,0.))
c The Solar and Wind Energy Carry-Over Credit has been repealed since 1995.
c Therefore , no additional carryover credits are allowed.
      return
      end
c
c  IOWA
c  State 16
c
c  Updated through 1998
c
      subroutine iatax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,13),tab87(2,9),tab89(2,9),tab90(2,9),tab91(2,9),
     &tab95(2,9),tab96(2,9),tab97(2,9),tab98(2,9),tab99(2,9),
     &chcr90(2,8),chcr93(2,6),eicr(1977:1999,2)
      dimension aif(1977:1998),xmp(1977:1999)
      dimension alt1(7),alt2(7),rat(1985:1998)
      dimension data(255),comnew(255),stnd(1977:1999,3),exy(1977:1998,2)
      data alt1 /   26000.,  35000.,  17500.,2*26000.,
     &              17500.,  26000. /
      data alt2 /  112500., 150000.,  75000.,2*112500.,
     &              75000., 112500. /
      data rat /   0.09,12*0.075, 0.068 /

      data eicr /   13*1.e20, 20264.,  21250.,  22370.,23050., 6*1.e20,
     &              13*0.   ,      .05,     .06,   8*.065/
      data tab /   1000.,  .5,  2000., 1.25,  3000., 2.75,  4000., 3.5,
     & 7000., 5.,  9000.,  6., 15000.,   7., 20000.,   8., 25000.,  9.,
     &30000.,10., 40000., 11., 75000.,  12.,  1.e20,  13. /
      data tab87/  1000.,  .4,  2000.,   .8,  4000. , 2.7,  9000., 5.,
     &            15000., 6.8, 20000.,  7.2, 30000., 7.55, 45000., 8.8,
     &             1.e20, 9.98/
      data tab89/  1016.,  .4,  2032.,   .8,  4064. , 2.7,  9144., 5.0,
     &            15240., 6.8, 20320.,  7.2, 30480., 7.55, 45720., 8.8,
     &             1.e20, 9.98/
      data tab90/  1038.,  .4,  2076.,   .8,  4153. , 2.7,  9342., 5.0,
     &            15570., 6.8, 20760.,  7.2, 31140., 7.55, 46710., 8.8,
     &             1.e20, 9.98/
      data tab91/  1060.,  .4,  2120.,   .8,  4240. , 2.7,  9540., 5.0,
     &            15900., 6.8, 21200.,  7.2, 31800., 7.55, 47700., 8.8,
     &             1.e20, 9.98/
      data tab95/  1068.,  .4,  2136.,   .8,  4272. , 2.7,  9612., 5.0,
     &            16020., 6.8, 21360.,  7.2, 32040. , 7.55,48060., 8.8,
     &             1.e20, 9.98/
c   tab95 is filed by checking , not from the booklet
      data tab96/  1089.,  .4,  2178.,   .8,  4356. , 2.7,  9801., 5.0,
     &            16335., 6.8, 21780.,  7.2, 32670. , 7.55, 49005., 8.8,
     &             1.e20, 9.98/
      data tab97/  1112.,  .4,  2224.,   .8,  4448. , 2.7,  10008., 5.0,
     &            16680., 6.8, 22240.,  7.2, 33360. , 7.55, 50040., 8.8,
     &             1.e20, 9.98/
      data tab98/  1136.,  .36,  2272., .72, 4544., 2.43,  10224., 4.5,
     &            17040., 6.12, 22720.,6.48, 34080. , 6.8, 51120., 7.92,
     &             1.e20, 8.98/
      data tab99/  1148.,  .36,  2296., .72, 4592., 2.43,  10332., 4.5,
     &            17220., 6.12, 22960.,6.48, 34440. , 6.8, 51660., 7.92,
     &             1.e20, 8.98/
     /
      data chcr90/  10000., .75, 20000., .65, 25000., .55,  35000., .50,
     &              40000., .40, 45000., .30, 50000., .20,  1.e20,  .10/
      data chcr93/  10000., .75, 20000., .65, 25000., .55,  35000., .50,
     &              40000., .40, 1.e20,   0./
      data xmp/2*10.,11.,12.,13.,14.,12*15.,5*40./
      data aif/1.,1.,8*1.023,12*1./
      data stnd/ 2*.1,    8*.15,  13*1.,
     &     2*1000., 8*1200., 3*1230., 1260., 1280.,1310.,1330.,1340.,
     &     1360.,1380.,1410.,1440.,1460.,
     &     2*1000., 8*3000., 3*3030., 3100., 3160.,3220.,3270.,3310.,
     &     3350.,3400.,3480.,3550.,3590./
c y levels for other and single filers which exempt them from taxes
      data exy/2*4000.,13*5000.,7500.,6*9000.,2*4000.,8*5000.,5*7500.,
     &         11500.,6*13500./
c only income brackets and a pnsion exclusion are indexed pre-1987.
c indexing is contingent on a general fund surplus.
      rt=0.
      mst=data(2)
      nfile = int(filing(mst,1.,2.,3.,2.))
c     AGI
      agi=comnew(2)-data(22)
c federal tax refunds are included in agi, but are not in the program
      if(law.le.1987)agi=agi-xjobs(data,law)
      if(law.ge.1982.and.law.le.1984)agi=agi+comnew(32)
      txp=data(7)
      if (law.eq.1981) then
        agi=agi+divexc(data,comnew,law)-twn(data(12)+data(14),0.,100.
     &   *txp)
      endif
c     Standard Deduct
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
        stded=twn(stnd(law,1)*agi,0.,stnd(law,2))
      else
        stded=twn(stnd(law,1)*agi,0.,stnd(law,3))
      endif
c charitable contribution deduction for non-itemizers
      if(law.ge.1984.and.law.le.1986) then
        stded=stded+twn(.25*(data(58)+data(59)+data(60)),0.,75.)
      endif
c     Itemized Deduct
      xitded=max(0.,comnew(24)-data(50))
      if(law.le.1985)xitded=xitded+min(.05*data(65),100.*data(7))
      xitded=xitded*comnew(26)
      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc+data(43)-max(0.,comnew(1)))
      if(law.le.1986) then
        call look(tab,taxinc,13,n,statax,aif(law),0.,rt)
      else if(law.ge.1987.and.law.lt.1989) then
        call look(tab87,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1989) then
        call look(tab89,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1990) then
        call look(tab90,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.ge.1991.and.law.le.1994) then
        call look(tab91,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1995) then
        call look(tab95,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1996) then
        call look(tab96,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1997) then
        call look(tab97,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1998) then
        call look(tab98,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1999) then
        call look(tab99,taxinc,9,n,statax,aif(law),0.,rt)
      endif
c alternate tax computation
      if(law.ge.1987.and.data(2).ne.1) then
         altax=max(0.,(agi-exy(law,2))*.0998)
         statax=min(statax,altax)
      endif
c extra lump-sum distribution tax can not be calculated
c alternative minimum tax
      if(law.le.1981) then
         alty=0.
      else if(law.eq.1982) then
         alty=comnew(70)*.25
      else if(law.eq.1983.or.law.eq.1984) then
         alty=comnew(70)*.7
c for years since 1985 min tax is calculated usind Form 6251
c rat(law) is only a guess for 1986-1995 because of the absence
c of the form  6251 for these years
      else if(law.ge.1985) then
        alty=max(0.,(comnew(69)-alt2(mst)))
        alty=max(0.,comnew(69)- (alt1(mst)-.25*alty))
        alty=max(0.,alty*rat(law)-statax)
      endif
      statax=statax + alty
c  Credits
c exemption credit
      if(law.le.1994) then
         gcred=(xmp(law)+5.)*(data(7)+data(9)+data(10))+
     &   xmp(law)*data(8)
         if(nfile.eq.3)gcred=gcred+xmp(law)+5.
      else if(law.ge.1995.and.law.le.1998) then
         gcred=(xmp(law)/2.)*(data(7)+data(9)+data(10))+
     &   (xmp(law)*data(8))
         if(nfile.eq.3)gcred=gcred+xmp(law)/2.
      endif
      gcred=gcred+data(34)
c child care credit
      if(law.le.1981) then
        child=comnew(53)*.05
      else if(law.ge.1982.and.law.le.1985) then
        child=data(64)*.1
      else if(law.ge.1986.and.law.le.1989) then
        child=comnew(53)*.45
      else if(law.ge.1990.and.law.le.1992) then
        child=comnew(53)*tablk(chcr90,8,comnew(2),data)
      else if(law.ge.1993.and.law.le.1997) then
c Only taxpayers with less than $40,000.of net income are eligible
c for the credit since 1993
        child=comnew(53)*tablk(chcr93,6,comnew(2),data)
       endif
c earned income credit began in 1990
       if(comnew(2).lt.eicr(law,1)) then
            earncr=eicr(law,2)*comnew(59)
       else
            earncr=0.
       endif
      credit=gcred+child+earncr
      statax = max(0., statax-credit)
c  Tax reducing income for single taxpayers for 1987+
      if(law.ge.1987.and.data(2).eq.1) then
         statax=max(min(agi-exy(law,1),statax),0.)
      endif
c low income have 0 tax 1992 and after
      if(law.eq.1992)then
        if(data(2).eq.1.and.comnew(2).le.7500.)statax=0.
        if(data(2).gt.1.and.comnew(2).le.11500.)statax=0.
      else if(law.ge.1993)then
        if(data(2).eq.1.and.comnew(2).le.9000.)statax=0.
        if(data(2).gt.1.and.comnew(2).le.13500.)statax=0.
      endif
      return
      end
c  KANSAS
c  State 17
c  Updated through 1997
c     looks like it's done for 1989, but prop and food are off
      subroutine kstax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/temp/ct
      real tabs(2,8), tabm(2,8), tabs88(2,2), tabj88(2,2), fedded
      real tabs90(2,2), tabj90(2,2), tabs92(2,3), tabj92(2,3),
     &tabs97(2,3),aif(1991:1998)
      real socmax(1977:1997),selfmx(1977:1997)
      real data(255),comnew(255),xmp(1977:1997),child(2,11)
      real ftabm(2,4), ftabs(2,5), fedtax , hom98(2,24)
      data hom98/ 3000., 1., 4000.,.88, 5000.,.84, 6000.,.8, 7000.,.76,
     &            8000.,.72, 9000.,.68,10000.,.64,11000.,.6,12000.,.56,
     &           13000.,.52,14000.,.48,15000.,.44,16000.,.4,17000.,.36,
     &           18000.,.32,19000.,.28,20000.,.24,21000.,.2,22000.,.16,
     &           23000.,.12,24000.,.08,25000.,.04,1.e20 , 0./
      data aif  /   1.,      1.0525,  1.0845,    1.118, 1.147,
     &              1.1795,  1.212 ,    1.245       /
      data tabs /    2000., 2.0,   3000., 3.5,  5000., 4., 7000., 5.,
     & 10000., 6.5, 20000., 7.5,  25000., 8.5,  1.e20, 9. /
      data tabm /    4000., 2.0,   6000., 3.5, 10000., 4., 14000., 5.,
     & 20000., 6.5, 40000., 7.5,  50000., 8.5,  1.e20, 9. /
      data tabs88/  27500., 4.8,   1.e20, 6.10/
      data tabj88/  35000., 4.05,  1.e20, 5.30/
      data tabs90/  27500., 4.5,   1.e20, 5.95/
      data tabj90/  35000., 3.65,  1.e20, 5.15/
      data tabs92/  20000., 4.4, 30000., 7.5,  1.e20, 7.75/
      data tabj92/  30000., 3.5, 60000., 6.25, 1.e20, 6.45/
      data tabs97/  20000., 4.1, 30000., 7.5,  1.e20, 7.75/
      data ftabm/   20000., 4.75, 35000., 5.0, 45000., 8.5, 1.e20,8.75/
      data ftabs/    2000., 4.75, 10000., 5.6, 20000., 5.75,
     &              30000., 8.5,   1.e20, 8.75/
      data xmp/  2*750., 9*1000., 1950., 9*2000./
      data child/   5000., 1.0,  6000., .9,  7000., .8,  8000., .7,
     &  9000., .6, 10000.,  .5, 11000., .4, 12000., .3, 13000., .2,
     & 14000., .1,  1.e20,  .0/
      data socmax/965.25,1070.8,1403.8,1587.7,1975.05,2170.8,2391.9,
     & 2532.6,13*1.e20/
      data selfmx/1303.5,1433.7,1854.9,2097.9,2405.7,3029.4,3337.95,
     & 4271.4,13*1.e20/

      rt=0.
c     AGI
      agi = comnew(2)-data(22)
      if(law.le.1987)agi=agi-xjobs(data,law)

c     Standard Deduction
      mst=data(2)
      if(law.le.1987) then
        if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then
          stded=twn(.16*agi,1700.,2400.)
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          stded=twn(.16*agi,2100./data(3),2800./data(3))
        endif
      else if(law.ge.1988) then
        stded=filing(mst,3000.,5000.,4400.,2500.)
        xstd=data(9)+data(10)
        realm=mst
        xstd=xstd*sorm(mst,750.,600.)
        stded=stded+xstd
       endif
c Federal tax deduction
c the $5000/$10000 spesial tax limitation on the federal tax income deduction
c expired on December 31,1984.
c in 1987 all taxpayers are allowed to deduct their federal income tax
      fedtax=max(0.,comnew(1))
      if(law.le.1982.or.law.ge.1987.and.law.le.1988) then
        fedded=fedtax
      else if(law.eq.1983.or.law.eq.1984) then
        if(fedtax.le.5000.*data(7)) then
           fedded=fedtax
        else if(fedtax.gt.5000*data(7).and.fedtax.le.10000*data(7)) then
           fedded=5000.*data(7)
        else
           fedded=.5*fedtax
        endif
      else if(law.ge.1985.and.law.le.1986) then
        fedded=fedtax*max(agi,0.)/max(comnew(2),1.)
      else if(law.ge.1989) then
        fedded=0.
      endif
c Itemized Deductions
      if(comnew(26).gt.0) then
        if(law.le.1987) then
          edm=max(0.,data(49)+data(48)+data(47)-50.)
          soc=twn(socsec(data,law),0.,socmax(law)*data(7))
          addtx=twn(data(43)+data(44),0.,selfmx(law)*data(7))
          xitded=comnew(24)-data(50)-comnew(20)+edm+soc+addtx
          if(law.ge.1979.and.law.le.1986)
     &      xitded=xitded+min(comnew(25),100.*data(7))
        else if(law.ge.1988.and.law.le.1990) then
          xitded=(comnew(24)-data(50))
        else
          if(comnew(2).le.100000.*aif(law)/data(3)) then
             xitded=(comnew(24)-data(50))
          else
             fline3 = max(comnew(24)-comnew(20)-data(61),0.)
             if(fline3.ne.0) then
               fline9 = min(.03*max(comnew(2)-100000.*aif(law),0.),
     &           .8 *fline3)
               sline1 = fline9/fline3
c fline3,fline9 - lines 3 and 9 of the federal it.ded. worksheet
c sline1        - the first line of the state it. ded. worksheet
               xitded = comnew(24) -data(50)*(1-sline1)
             else
               xitded=(comnew(24)-data(50))
             endif
          endif
        endif
      else
        xitded=0.
      endif
      deduc=max(stded,xitded)
      exemp = comnew(68)*xmp(law)
c     Calculation of Tax
      taxinc=max(0.,agi-deduc-exemp-fedded)
      if (law.le.1987) then
         if(mst.eq.2)call look(tabm,taxinc,8,n,statax,1.,0.,rt)
         if(mst.ne.2)call look(tabs,taxinc,8,n,statax,1.,0.,rt)
      else if(law.eq.1988.or.law.eq.1989)then
        if(mst.ne.2)call look(tabs88,taxinc,2,n,statax,1.,0.,rt)
        if(mst.eq.2)call look(tabj88,taxinc,2,n,statax,1.,0.,rt)
      else if(law.eq.1990.or.law.eq.1991) then
        if(mst.ne.2)call look(tabs90,taxinc,2,n,statax,1.,0.,rt)
        if(mst.eq.2)call look(tabj90,taxinc,2,n,statax,1.,0.,rt)
      else if(law.ge.1989.and.law.le.1991) then
c if claiming a deduct for fed inc tax....only lasts through 1991
        taxy=max(0.,taxinc-fedtax)
        if(mst.ne.2)call look(ftabs,taxy,5,n,ftax,1.,0.,rt)
        if(mst.eq.2)call look(ftabm,taxy,4,n,ftax,1.,0.,rt)
        statax=min(statax,ftax)
      else if(law.ge.1992) then
        if(mst.ne.2) then
           if(law.le.1996) then
             call look(tabs92,taxinc,3,n,statax,1.,0.,rt)
           else if(law.ge.1997) then
             call look(tabs97,taxinc,3,n,statax,1.,0.,rt)
           endif
        else
           call look(tabj92,taxinc,3,n,statax,1.,0.,rt)
        endif
      endif
c    Credits
c  credit for taxes paid to other states not included
c  child care credit
      if(law.le.1987) then
         chcr=comnew(53)*tablk(child,11,agi,data)
      else
         chcr=.25*comnew(53)
      endif
c federal and kansas solar energy credits expire after 1986, but
c   carryover should still be counted by data(38)
c the credit was limited to $1500. per dwelling for tax years 1984 and 1985
c the solar energy credit expired as December 31,1985
      if(law.le.1979) then
         encred=min(1000.,data(38))
      else if(law.ge.1980.and.law.le.1985) then
         encred=min(1500.,data(38))
      else
         encred=0.
      endif
c Homestead and Food Sales Tax
c  food credit
      pcred=0
      if(law.eq.1977.or.law.eq.1978) then
        if(law.eq.1977) then
           bound=8150.
        else
           bound=9200.
        endif
        if(hy.le.bound) then
         prop=data(51)+.12*rent
         if(hy.le.3400.) then
            pcred = prop
         else if(hy.gt.3400) then
            if(hy.le.4200.) then
               claw =max(0.,(hy-3400.)*.02)
            else if(hy.gt.4200.and.hy.le.4600.)  then
               claw = 16.+ max(0.,(hy-4200)*.04)
            else
               claw = 32.+ max(0.,(hy-4600)*.045)
            endif
            pcred=max(0.,min(395.,int(prop/5)*5.)-claw)
c            if(pcred.lt.5.) pcred=0.
         endif
        endif
c formulas interpolate the table in the booklet
      else if(law.ge.1979.and.law.le.1988.and.hy.le.12800.)then
         prop=data(51)+.15*rent
         if(hy.le.3400.) then
            pcred = prop
         else if(hy.gt.3400) then
            if(hy.le.3500.) then
               claw =max(0.,(hy-3400.)*.01)
            else if(hy.gt.3500.and.hy.le.4000.)  then
               claw = 1. + max(0.,(hy-3500.)*.02)
            else if(hy.gt.4000.and.hy.le.4600.)  then
               claw = 11.+ max(0.,(hy-4000.)*.03)
            else if(hy.gt.4600.and.hy.le.8600.)  then
               claw = 29.+ max(0.,(hy-4600.)*.04)
            else
               claw = 189.+ max(0.,(hy-8600.)*.05)
            endif
c            pcred=max(0.,min(395.,int(prop/5)*5.)-claw)
c using int doesn't give us a monotone function
            pcred=max(0.,min(395.,prop)-claw)
c            if(pcred.lt.5.) pcred=0.
         endif
      else if(law.ge.1989.and.law.le.1994.and.hy.le.15000.) then
         prop=data(51)+.15*rent
         if(hy.le.3400.) then
            pcred = prop
         else if(hy.gt.3400) then
            if(hy.le.4200.) then
               claw =max(0.,(hy-3400.)*.02)
            else if(hy.gt.4200.and.hy.le.4600.)  then
               claw = 16.+ max(0.,(hy-4200)*.04)
            else
               claw = 32.+ max(0.,(hy-4600)*.045)
            endif
c            pcred=max(0.,min(490.,int(prop/10)*10.)-claw)
            pcred=max(0.,min(490.,prop)-claw)
c            if(pcred.lt.5.) pcred=0.
         endif

      else if(law.eq.1996.or.law.eq.1995.and.hy.le.17200.) then
         prop=data(51)+.15*rent
         if(hy.le.3400.) then
            pcred = prop
         else if(hy.gt.3400) then
            if(hy.le.4200.) then
               claw =max(0.,(hy-3400.)*.02)
            else if(hy.gt.4200.and.hy.le.4600.)  then
               claw = 16.+ max(0.,(hy-4200)*.04)
            else
               claw = 32.+ max(0.,(hy-4600)*.045)
            endif
c            pcred=max(0.,min(590.,int(prop/10)*10.)-claw)
            pcred=max(0.,min(590.,prop)-claw)
c            if(pcred.lt.5.) pcred=0.
         endif
      else if(law.ge.1997) then
          prop  = min(data(51)+.2*rent,600.)
          pcred = prop * tablk(hom98,24,hy,data)
      endif
c Kansas food sales tax refund
      fd=0.
      if(law.le.1985) then
       if(hy.le.10000.)fd=20.*twn(data(9)+data(10),0.,data(7)+data(8))
      else if(law.ge.1986.and.law.le.1997) then
       if(hy.lt.5000.)                  fd=40.+30.*(data(7)+data(8)-1.)
       if(hy.ge.5000..and.hy.lt.10000.) fd=30.+25.*(data(7)+data(8)-1.)
       if(hy.ge.10000..and.hy.le.13000.)fd=20.+15.*(data(7)+data(8)-1.)
      else if(law.ge.1998) then
       if(hy.le.12500.)                 fd=60.*(data(7)+data(8))
       if(hy.gt.12500..and.hy.le.25000.)fd=30.*(data(7)+data(8))
      endif
      credit = chcr + encred + pcred + fd
      statax = max(0.,statax - credit)
      return
      end

c  Subroutines from Statutil
c
c
      function   socsec(data,law)
      dimension data(255),rate(1977:1999),ceil(1977:1999)
      data rate
     *      /      .0585,.0605,.0613,.0613,
     *       .0665,.0670,.0670,.0700,.0705,
     *       .0715,.0715,.0751,.0751,10*.0765/
      data ceil
     *     /       16500.,17700.,22900.,25900.,
     *      29700.,32400.,35700.,37800.,39600.,
     *      42000.,43800.,45000.,48000.,51300.,
     *      53400.,55500.,57600.,60600.,61200.,
     *      62700.,65400.,68400.,72600. /
      socsec=min(data(11),ceil(law))*rate(law)+data(43)+data(44)
      if(data(85).ne.0.and.data(86).ne.0.) then
        socsec=(min(data(85),ceil(law))+min(data(86),ceil(law)))*
     &   rate(law)+data(43)+data(44)
      endif
      return
      end
      function xjobs(data,law)
      real data(100),rate1(1977:1994),rate2(1977:1994)
      data rate1/10*.5,3*.4,5*0./
      data rate2/10*.25,8*0./
      amt1=0.
      amt2=0.
      xjobs=0.
      if(law.le.1986) then
          amt1=data(37)*2/3
          amt2=amt1/2
          xjobs=min(12000.,(amt1/rate1(law))+(amt2/rate2(law)))
        elseif(law.ge.1987.and.law.le.1989) then
          amt1=data(37)
          amt2=0.
          xjobs=min(6000.,(amt1/rate1(law)))
        elseif(law.ge.1990) then
          xjobs=0.
      endif
      return
      end
c
      subroutine look(table,y,ntab,n,statax,aif,data2,rt)
      common/times/z,p,txrate,h
      dimension table(2,ntab)
c negative data2 is signal that separate filing is allowed.
      h=0.
      if(data2.eq.-2.) then
          yh=(2./3.)*y
          yw=(1./3.)*y
          h=2
          call look2(table,yw,ntab,n,taxw,aif,1.,rt)
          h=1
          call look2(table,yh,ntab,n,taxh,aif,1.,rt)
          statax=taxw+taxh
      else
          h=0
          call look2(table,y,ntab,n,statax,aif,abs(data2),rt)
      endif
      return
      end



      subroutine look2(table,y,ntab,n,statax,aif,data2,rt)
c aif=annual inflation factor if indexed,otherwise 1.
      common/times/z,p,txrate,h
      common/x/ct
c data2=marital status if joint filing is allowed,otherwise 0.
      dimension table(2,ntab)

c This line is in here to avoid unused variable errors
      if(data2.eq.543)write(*,*) 'unused var'

      ajnt=1.
c     if(data2.eq.2.or.data2.eq.5.)ajnt=2
      y1=max(y/aif/ajnt,0.)
      statax=0.
      rt=0.
      yleft=y1
      rate=table(2,1)/100.
      if(y1.lt.table(1,1)) goto 99
      statax=table(1,1)*table(2,1)/100.
      do 10 i=2,ntab
       if(table(1,i).lt.table(1,i-1).or.table(2,i).lt..1) then
         if(table(2,i).ne.0)write(6,2)table(1,i),table(1,i-1),table(2,i)
        endif
        yleft=y1-table(1,i-1)
        rate=table(2,i)/100.
           if(y1.lt.table(1,i)) goto 99
           statax=statax+(table(1,i)-table(1,i-1))*rate
1     format(1x,8f8.2)
2     format(' error in look2:',3f8.2)
10    continue
      yleft=y1-table(1,ntab)
99    continue
      statax=aif*ajnt*(yleft*rate+statax)
c     calculating marginal tax rate
      rt=rate
      if(h.eq.2) then
          plusw=rate
          plush=0.
          txrate=0.
       elseif(h.eq.1) then
          plush=rate*2.
          txrate=((plusw+plush)/3.)
       elseif(h.eq.0) then
          txrate=rate
      endif
      return
      end
      function disap(y,alow,ahigh)
      if(ahigh.le.alow) write(6,100) alow,ahigh
100   format(' error in disap',2g12.5)
      disap=1.-min(max(((y-alow)/ahigh-alow),0.),1.)
      return
      end
      function xif(logic,real)
      logical logic
      xif=0.
      if(logic) xif=real
      return
      end

      function tablk(table,n,y,data)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension table(2,n),data(100)
      do 200 j=1,n
      num=j
      if(j+1.ge.n) goto 2
      if(table(1,j+1).le.table(1,j))write(6,100)table(1,j)
     $           ,table(1,j+1),data(6)
100   format(' error in tablk',3g12.5)
   2  if(y.lt.table(1,j)) go to 210
  200 continue
      tablk=0.
  210 tablk=table(2,num)
      return
      end

      function tablki(table,n,y,data)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension table(2,n),data(100)
      do 200 j=1,n
      num=j
      if(j+1.ge.n) goto 2
      if(table(1,j+1).le.table(1,j))write(6,100)table(1,j)
     &           ,table(1,j+1),data(6)
100   format(' error in tablk',3g12.5)
   2  if(y.lt.table(1,j)) go to 210
  200 continue
  210 if(num.eq.1) then
         tablki = table(2,num)
      else
         w = (y-table(1,num-1))/(table(1,num)-table(1,num-1))
         tablki = w*table(2,num-1) + (1-w)*table(2,num)
      endif
      return
      end

      function lastk()
      lastk=13
      return
      end
      function sorm(mart,a,b)
c     this soubroutine determines married or single status
      sorm=a
      if(mart.eq.2.or.mart.eq.3.or.mart.eq.6)sORM=b
      return
      end

      block data initpce92
      common/pce92/gnpd(1973:1997)
c     gnpd - gross domestic product
      data gnpd
     * /      22.14,23.97,26.11,29.13,32.46,36.69,40.96,44.59,49.90,
     *  51.92,56.28,62.49,66.95,70.82,75.14,80.87,87.10,91.98,94.75,
     *  100. ,105.02,111.25,116.42,122.69,129.89/
      end
      subroutine impute(data,comnew,law)
c        this subroutine imputes rent based on income and year.
      common/pce92/gnpd
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     & gcred,credit,rt

c
c from table b-3 economic report of president Jan 1993.
c pce (total) deflator.
c gnpd(1) for 1973
c     benefit in 1979=287/month per table 108 of ssb ass
      dimension gnpd(1973:1997),data(100),comnew(100)
      hy=data(11)+data(12)+data(14)+max(0.,data(17))+
     &       max(0.,data(20)+data(72))+max(0.,data(21))+max(0.,data(22))
     &     + data(23)+data(25)+max(0.,data(68))+max(0.,data(70))
     &     +data(73)+data(74)+data(77)+max(0.,data(79))
     &     +data(82)+data(24)
      hy=hy+comnew(84)
c 287 is average monthly ss benefitin 1979
c rent regression based on 1973 Consumer Expenditure Survey
c     if(rent.gt.0) return
      if(data(51).eq.0.) then
          rent=1750.*(gnpd(law)/gnpd(1992))+.1*hy
      else
          rent=0.
      endif
      return
      end
c
      function keoless(data,comnew,lawyr)
c     adjusts keogh deductions to requested year levels
      dimension data(255),comnew(255)
      real kghlim, kghmax
      kghmax = 7500.
      if (lawyr.eq.1982.or.lawyr.eq.1983) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)-data(80)
      retlim = max(0.,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      keoless=max(0.,comnew(14)-keogh)
      return
      end
c
      function iraless(data,comnew,lawyr)
c     adjusts ira deductions tp requested year levels
      dimension data(255),comnew(255)
      real iramax, iralim
      sepret=data(3)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7)iramax = iramax/2.
      bus = data(17)+data(75)+data(79)-data(80)
      busnet = max(0.,bus-comnew(14))
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
      iraless=max(0.,comnew(12)-ira)
      return
      end
c
      function divexc(data,comnew,law)
c     computes the amount of the federal div (int) excl
      dimension data(255), comnew(255)
      divexc=0.
      diff=0.
      if(law.ne.1981) diff= data(12) - comnew(4)
      if(law.eq.1981) diff= data(12) + data(14) - comnew(4)
      divexc=diff
      return
      end
c
      function disab(data,comnew,law)
c     computes amount of federal disability exclusion
      dimension data(255),comnew(255)
      disab=0.
      if(law.ge.1981.and.law.le.1985) then
           disab=data(25)
        else
           disab=max(0.,data(25)-comnew(16))
      endif
      return
      end
c
      function trent(foreac,diff,starty,startmnt,sign,tabby,tmax)
      trent=0.
      over=max(0.,tabby-starty)
      if(over.gt.0) then
         trent=startmnt
         iplus=aint(over/foreac)
         if(sign.eq.1)trent=trent+(iplus*diff)
         if(sign.eq.-1)trent=trent-(iplus*diff)
         trent=max(0.,min(trent,tmax))
      endif
      return
      end
c
c
      function renter(data,comnew)
c     determines whether a return with no property tax is likely to
c     pay rent
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     & gcred,credit,rt
      real data(100), comnew(100)
      renter=0.
      agi=max(0.,comnew(2))
      y=data(11)+data(23)
      y=y+comnew(84)
      if(data(51).eq.0.or.rent.gt.0.) renter=1.
      return
      end
c
c PolicyEngine removed the function ran2 here. It appears to come from
c the book Numerical Recipes, which has its own copyright.

c
c   ****************************************************************************
c
c   FEDERAL TAX LAW  1960 to 1999            last modified 08/26/1999
c   by Andy Mitrusi, Inna Shapiro, et al
c   National Bureau of Economic Research
c
c    New for 1999:
c     - Two earner imputation
c     - Social Security payroll tax calculator (requires two earner imputation)
c     - Education Credit imputations (called within TRA86)
c
c   ****************************************************************************
c
      subroutine nlaw(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255)
      integer lawyr
      if (lawyr.lt.1979) then
        write (*,*) 'The value of LAWYR ',lawyr,' is out of bounds'
        write(*,*)  'Be sure that lawyr is properly initialized.'
        write (*,*) 'LAWYR must be at least 1960'
        write(*,*)  'NFILE is no longer used as an argument'
        write (*,*) 'The correct syntax is call NLAW(DATA,LAWYR)'
        stop 666
      endif
c      if (lawyr.le.1978) call law60(data,lawyr)
      if (lawyr.ge.1979.and.lawyr.le.1986) call oldlaw(data,lawyr)
      if (lawyr.ge.1987) call tra86(data,lawyr)
c
      return
      end
c
c    *******************************************************************
c      Payroll Tax Calculator for tax Years 1960 to 1999
c      Depends of results of share from IMPUTE2
c      Employer contributions are fully borne by employee
c      1984 WILL BE FIXED AT A LATER DATE
c      Self Employment tax as an adjustment to AGI has to be
c         fixed for 1994, 1996, 1997, and 1999
c    *******************************************************************
c
      subroutine sstax(data,lawyr,share)
      dimension data(255)
      dimension ssmax(1960:1999),himax(1960:1999),trate(1960:1999)
      dimension hrate(1960:1999),strate(1960:1999),shrate(1960:1999)
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      data ssmax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300.,  53400.,  55500.,  57600.,  60600.,
     9  61200.,  62700.,  65400.,  68400.,  72600./
      data himax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300., 125000., 130200., 135000.,   9e29 ,
     9   9e29 ,   9e29 ,   9e29 ,   9e29 ,   9e29 /
c
c  trate is the total tax rate (OASDI plus HI)
c  hrate is the HI rate
c  note that in 1984, employer contribution was only 6.7%
c
      data trate/
     6  3.000, 3.000, 3.125, 3.625, 3.625,
     6  3.625, 4.200, 4.400, 4.400, 4.800,
     7  4.800, 5.200, 5.200, 5.850, 5.850,
     7  5.850, 5.850, 5.850, 6.050, 6.130,
     8  6.130, 6.650, 6.700, 6.700, 7.000,
     8  7.050, 7.150, 7.150, 7.510, 7.510,
     9  7.650, 7.650, 7.650, 7.650, 7.650,
     9  7.650, 7.650, 7.650, 7.650, 7.650/
      data hrate/
     6  0.000, 0.000, 0.000, 0.000, 0.000,
     6  0.000, 0.350, 0.500, 0.600, 0.600,
     7  0.600, 0.600, 0.600, 1.000, 0.900,
     7  0.900, 0.900, 0.900, 1.000, 1.050,
     8  1.050, 1.300, 1.300, 1.300, 1.300,
     8  1.350, 1.450, 1.450, 1.450, 1.450,
     9  1.450, 1.450, 1.450, 1.450, 1.450,
     9  1.450, 1.450, 1.450, 1.450, 1.450/
c
c  Self Employment rates, strate is total tax rate, shrate is HI rate
c  in 1984-1989, there was a non-refundable credit?
c  2.7%(1984), 2.3%(1985) and 2.0%(1986-9)
c
      data strate/
     6  4.500,  4.500,  4.700,  5.400,  5.400,
     6  5.400,  6.150,  6.400,  6.400,  6.900,
     7  6.900,  7.500,  7.500,  8.000,  7.900,
     7  7.900,  7.900,  7.900,  8.100,  8.100,
     8  8.100,  9.300,  9.350,  9.350, 11.300,
     8 11.800, 12.300, 12.300, 13.020, 13.020,
     9 15.300, 15.300, 15.300, 15.300, 15.300,
     9 15.300, 15.300, 15.300, 15.300, 15.300/
      data shrate/
     6  0.000, 0.000, 0.000, 0.000, 0.000,
     6  0.000, 0.350, 0.500, 0.600, 0.600,
     7  0.600, 0.600, 0.600, 1.000, 0.900,
     7  0.900, 0.900, 0.900, 1.000, 1.050,
     8  1.050, 1.300, 1.300, 1.300, 2.600,
     8  2.700, 2.900, 2.900, 2.900, 2.900,
     9  2.900, 2.900, 2.900, 2.900, 2.900,
     9  2.900, 2.900, 2.900, 2.900, 2.900/
c
c  Wages are allocated according to the "share" from Impute2
c
      bus = max(0.,data(17))
      busf = bus
      wages = data(11)
      wagef = wages
      earn = bus+wages
      earnf = earn
      bus1 = 0.
      bus2 = 0.
      wage1 = 0.
      wage2 = 0.
      earn1 = 0.
      earn2 = 0.
c
      fica = 0.
      fica1 = 0.
      fica2 = 0.
      fica1h = 0.
      fica2h = 0.
      ficaw = 0.
      ficab = 0.
      ficaw1 = 0.
      ficaw2 = 0.
      ficab1 = 0.
      ficab2 = 0.
c
c  Joint filers, 1 refers to higher earning spouse, 2 to lower earner
c
      if (data(02).eq.2.) then
         share1 = 1.-share
         share2 = share
         wage1 = wages*share1
         wage2 = wages*share2
         bus1 = bus*share1
         bus2 = bus*share2
         earn1 = wage1+bus1
         earn2 = wage2+bus2
         if (wage1.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn1.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*wage1
            ficab1 = 0.01*strate(lawyr)*(ssmax(lawyr)-wage1)
         else
            ficaw1 = 0.02*trate(lawyr)*wage1
            ficab1 = 0.01*strate(lawyr)*bus1
         endif
         if (wage1.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn1.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*wage1+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wage1)
         else
            fica1h = 0.02*hrate(lawyr)*wage1+0.01*shrate(lawyr)*bus1
         endif
         if (wage2.ge.ssmax(lawyr)) then
            ficaw2 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn2.ge.ssmax(lawyr)) then
            ficaw2 = 0.02*trate(lawyr)*wage2
            ficab2 = 0.01*strate(lawyr)*(ssmax(lawyr)-wage2)
         else
            ficaw2 = 0.02*trate(lawyr)*wage2
            ficab2 = 0.01*strate(lawyr)*bus2
         endif
         if (wage2.ge.himax(lawyr)) then
            fica2h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn2.ge.himax(lawyr)) then
            fica2h = 0.02*hrate(lawyr)*wage2+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wage2)
         else
            fica2h = 0.02*hrate(lawyr)*wage2+0.01*shrate(lawyr)*bus2
         endif
      endif
c
c  Single filers
c
      if (data(02).ne.2.) then
         share1 = 1.
         wage1 = wages
         bus1 = bus
         earn1 = wage1+bus1
         if (wages.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*wages
            ficab1 = 0.01*strate(lawyr)*(ssmax(lawyr)-wages)
         else
            ficaw1 = 0.02*trate(lawyr)*wages
            ficab1 = 0.01*strate(lawyr)*bus
         endif
         if (wages.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*wages+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wages)
         else
            fica1h = 0.02*hrate(lawyr)*wages+0.01*shrate(lawyr)*bus
         endif
      endif
      ficaw = ficaw1+ficaw2
      ficab = ficab1+ficab2
      fica1 = ficaw1+ficab1
      fica2 = ficaw2+ficab2
      fica = fica1+fica2
      ficah = fica1h+fica2h
c
      return
      end
c
c    *********************************************************************
c             1979 to 1986 Law
c    *********************************************************************
c
      subroutine oldlaw(data,lawyr)
      dimension data(255)
      real ints,iramax,iralim,ira,keogh,kghmax,kghlim
      real jobs,invest,uxemp1(7),uxemp2(7),trunc,temp
      integer nfile,lawyr,datayr
      logical in
      common /psubr/  xndx, xnd(11)
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      data uxemp1   /20000.,25000.,3*20000.,0.,20000./
      data uxemp2   /12000.,18000.,3*12000.,0.,12000./
c
      xndx = 1.
      if (lawyr.eq.1985) xndx = 1.04
      if (lawyr.eq.1986) xndx = 1.08
      if (lawyr.eq.1987) xndx = 1.10
      if (lawyr.eq.1988) xndx = 1.14
      if (lawyr.eq.1989) xndx = 1.24
c
      datayr = int(data(103))
      mstat = data(02)
      sepret = data(03)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
      div = data(12)
      ints = data(14)
      divexc = 100.
      if (data(2).eq.2.) divexc = 200.
      divexc = min(div,divexc)
      divnet = div-divexc
      if (lawyr.eq.1981) then
         divexc = 200.
         if (data(02).eq.2.) divexc = 400.
         divexc = min(div+ints,divexc)
         divnet = div+ints-divexc
         ints = 0.
      endif
c
c     Capital gains
c
      caprat = .6
      if (lawyr.le.1977) caprat = .5
      clslim = -2000./sepret
      if (lawyr.ge.1978) clslim = -3000./sepret
      capded = 0.
      fullcg = data(68)+data(70)
      if(datayr.gt.1986.and.datayr.lt.1989) fullcg=fullcg+data(90)
      capgn = fullcg
      if (fullcg.gt.0.) then
         if (data(70).gt.0.) then
            capded = data(70)*caprat
            if (data(68).lt.0.)
     &         capded = max(0.,(data(70)+data(68))*caprat)
            capgn = fullcg-capded
         endif
      else
         if (data(70).lt.0.) capgn = 0.5*fullcg
         if ((data(68).lt.0.).and.(data(70).lt.0.))
     &      capgn = data(68)+0.5*data(70)
         capgn = max(clslim,capgn)
      endif
c
c     Adjustments
c
      kghmax = 7500.
      if (in(lawyr,1982,1983)) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)-data(80)
      retlim = max(0.,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if (nfile.ne.2) iramax = iramax/2.
      busnet = max(0.,bus-keogh)
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
c
      schede = data(72)+data(73)+data(74)+(data(75)-data(76))+
     &            (data(77)-data(78))+(data(79)-data(80))
      preagi = divnet+capgn+schede+data(11)+ints+data(17)+data(18)+
     &            data(19)+data(20)+data(21)+data(22)+data(23)+
     &            data(24)-(ira+data(26)+data(27)+keogh+data(30)-
     &            data(62))
      disab = data(25)
      exagi = preagi-15000.
      if (exagi.lt.0.) exagi = 0.
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      if (disab.gt.dislim) disab = dislim
c
      twoded = 0.
      if (lawyr.ge.1982.and.data(02).eq.2.) then
         wife = min(data(85),data(86))
         twoded = min(3000.,.1*wife)
         if (lawyr.eq.1982) twoded = min(1500.,.05*wife)
      endif
      adjust = disab+ira+data(26)+data(27)+keogh+data(30)+data(62)+
     &            twoded
c
      ti = divnet+schede+data(11)+ints+data(17)+((1.-caprat)*
     &            data(18))+data(19)+data(20)+data(21)+data(22)+
     &            data(23)+data(24)
      earny =  data(11)+max(0.,data(17))
      unearn = ti-earny
c
      if (capgn.lt.0.) capgn = -min(-capgn,max(ti,0.))
      capded = max(0.,min(capded,ti+capgn))
      agi = ti-adjust+capgn
c
c     Unemployment compensation
c
      uxemp = uxemp1(mstat)
      if (lawyr.ge.1982) uxemp = uxemp2(mstat)
      untax = min(.5*max(data(82)+agi-uxemp,0.),data(82))
      if (lawyr.le.1978) untax = 0.
      agi = agi+untax
c
c     Ssa in agi
c
      ssagi = 0.
      ssa = max(0.,data(91))
      if (lawyr.ge.1984.and.ssa.gt.0.) then
         ssbase = agi+.5*ssa+twoded
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         ssbase = max(0.,ssbase-ssexcl)
         ssagi = min(.5*ssa,.5*ssbase)
         agi = agi+ssagi
      endif
c
c     Itemized deductions
c
      agix = max(0.,agi)
c
c     Medical
c
      drugs = data(48)-.01*agix
      if (drugs.lt.0.) drugs = 0.
      hins = .5*data(47)
      if (hins.gt.150.) hins = 150.
      if (lawyr.le.1982) edical = drugs+data(47)-hins+data(49)-.03*agix
      if (lawyr.ge.1983) edical = drugs+data(47)+data(49)-.05*agix
      if (edical.lt.0.) edical = 0.
      if (lawyr.le.1982) edical = edical+hins
c
c     Charity
c
      unchar = 0.
      cash = data(58)
      asset = data(59)+data(60)
      if (agi.lt.0.) then
         cash = 0.
         asset = 0.
      else
         if (cash.gt..5*agi) then
            cash = .5*agi
            asset = 0.
         else
            unchar = .5*agi - cash
            asset = min(asset,.3*agi,unchar)
            asset = max(0.,asset)
         endif
      endif
      char = cash+asset
c
      polcon = min(100.,data(65))
      if (data(02).eq.2.) polcon = min(200.,data(65))
      if (lawyr.ge.1979) polcon = 0.
c
      deduc = edical+polcon+data(50)+data(51)+data(52)+
     &            data(53)+data(54)+data(55)+data(56)+data(57)+
     &            data(61)+data(63)+data(66)
      if (lawyr.le.1981) deduc = deduc+char
      zitem = max(0.,deduc)
      zbr = 2300.*xndx
      if (nfile.eq.2) zbr = (3400.*xndx)/sepret
      if (lawyr.le.1978) zbr = 2200.
      if (lawyr.le.1978.and.nfile.eq.2) zbr = 3200./sepret
c
c     Non-itemizer dedution for charitable contributions
c     1979-1981   no above the line contributions allowed
c     1982-1983   25% up to first $100 ($50 if sepret)
c     1984        25% up to first $300 ($150 if sepret)
c     1985        50% with no limit
c     1986        100%
c
      cded = 0.
      excess = 0.
      charni = 0.
      if (lawyr.le.1981.and.deduc.gt.zbr) then
          cded = 1.
          excess = deduc-zbr
      endif
      if(lawyr.ge.1982) then
        if (deduc.gt.zbr) then
           cded = 1.
           excess = deduc-zbr
           deduc = deduc+char
        else
          if (in(lawyr,1982,1983))
     &        charni = min(25./sepret,char)
          if (lawyr.eq.1984)
     &        charni = min(75./sepret,.25*char)
          if (lawyr.eq.1985) charni = .5*char
          if (lawyr.eq.1986) charni = char
          char = charni
        endif
      endif
c  depended limitations
      add105 = 0.
      if (data(105).eq.1..and.unearn.ge.1000.) then
         tmp105 = earny
         if (cded.eq.1.) tmp105 = max(tmp105,deduc)
         add105 = max(0.,zbr-tmp105)
      endif
c
      exemps = data(7)+data(8)+data(9)+data(10)
      amex = 750.*exemps
      if (lawyr.ge.1979) amex = 1000.*exemps*xndx
      taxy = agi-excess-amex-charni+add105
      taxinc = agi-excess-amex-zbr-charni+add105
      if (taxy.lt.0.) taxy = 0.
      if (taxinc.lt.0.) taxinc = 0.
c
c     Regular tax
c
      if (lawyr.le.1978) call tax77(taxy,sepret,nfile,regrat,regtax)
      if (in(lawyr,1979,1981))
     &   call tax79(taxy,sepret,nfile,regrat,regtax,lawyr)
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.ge.1984) call tax84(taxy,sepret,nfile,regrat,regtax)
      tax = regtax
      rate = regrat
      addtax=0.
c
c     Alternative computation of tax (for capital gains)
c
      acgtax = -1.
      if (fullcg.gt.0..and.lawyr.le.1978) then
         cg1 = taxinc-capded
         if (cg1.lt.0.) cg1 = 0.
         call tax77(cg1,sepret,nfile,garb,cgtx1)
         cgtx2 = 0.5*capded
         cgtx3 = 0.
         if (capded*2.0.le.50000./sepret) goto 424
         subd = data(71)
         if (subd.lt.50000./sepret) subd = 50000./sepret
         if (subd.ge.capded*2.) goto 424
         cgtx2 = 0.25*subd
         cg3 = taxinc
         if (capded.gt.taxinc) cg3 = capded
         call tax77(cg3,sepret,nfile,garb,cgtx31)
         call tax77(cg1+subd*0.5,sepret,nfile,garb,cgtx32)
         cgtx3 = cgtx31-cgtx32
424      acgtax = cgtx1+cgtx2+cgtx3
      endif
c
c     Preference income
c
      pref = 0.
      prfded = 0.
      prfddy = 0.
      exded = 0.
      if(cded.eq.1) then
        if (lawyr.le.1978) then
         exded = max(0.,deduc-edical-data(61)-.6*agi)
         if (exded.gt.agi*.4) exded = agi*.4
         pref = capded+data(18)+data(81)+data(82)+data(83)+
     &               data(84)+data(85)+data(86)+data(87)+exded
        else
         prfded = deduc-edical-data(61)-data(50)
         prfddy = agi-edical-data(61)-data(50)
         prfddy = max(0.,prfddy)
         exded = max(0.,prfded-0.6*prfddy)
        endif
      endif
c
c     Maximum tax on earned income
c
      etax = -1.
      earny = max(data(94), data(11)+max(0.,data(17)))
      if (lawyr.le.1981) then
         if (earny.ge.0.) earny = data(11)+.3*(data(17)+data(75)+
     &      data(76)+data(77)+data(78)+data(79)+data(80))
         if (earny.lt.0.) earny = 0.
         psinc = earny+data(20)+data(72)
         if (sepret.eq.2.) goto 444
         if (agi.ne.0.) goto 4422
         eratio = 1.0
         goto 4424
4422     eratio = min((psinc-data(138))/agi,1.)
         if (eratio.le.0..or.agi.le.0.) goto 444
4424     eti = taxinc*eratio-pref
         if (nfile.eq.1) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 41500.
            if (lawyr.le.1978) eacc = 13290.
            if (lawyr.ge.1979) eacc = 13392.
         endif
         if (nfile.eq.2) then
            if (lawyr.eq.1977) ebot = 52000./sepret
            if (lawyr.eq.1978) ebot = 55200./sepret
            if (lawyr.ge.1979) ebot = 60000./sepret
            if (lawyr.le.1978) eacc = 18060./sepret
            if (lawyr.ge.1979) eacc = 19678./sepret
         endif
         if (nfile.eq.3) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 44700.
            if (lawyr.le.1978) eacc = 12240.
            if (lawyr.ge.1979) eacc = 13961.
         endif
         etop = eti-ebot
         if (etop.le.0.) go to 444
         if (lawyr.le.1978) call tax77(eti,sepret,nfile,z,partax)
         if (in(lawyr,1979,1981))
     &      call tax79(eti,sepret,nfile,z,partax,lawyr)
         if (lawyr.eq.1982) call tax82(eti,sepret,nfile,z,partax)
         if (lawyr.eq.1983) call tax83(eti,sepret,nfile,z,partax)
         if (lawyr.ge.1984) call tax84(eti,sepret,nfile,z,partax)
         etax = regtax-partax+0.5*etop+eacc
      endif
444   continue
c
c     Income averageing
c     Data(96): sum of taxinc for base period (4 years previous to 1984)
c     .3 is equal to 120%/4
c     .3*data(96) is 120% of average income in base period
c     avrinc      is excess of this period income over base
c     atax1       is tax on base plus .2 of excess for this year
c     atax2       is tax on base income
c     4*(atax1-atax2) is tax on excess spread over 4 years
      if (data(96).lt.0.) goto 462
      avrinc = taxinc-0.3*data(96)
      if (lawyr.ge.1979) avrinc = taxy-0.3*data(96)
      if (avrinc.le.3000.) goto 462
      if (lawyr.le.1978) then
         call tax77(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax77(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (in(lawyr,1979,1981)) then
         call tax79(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1,
     &      lawyr)
         call tax79(0.3*data(96),sepret,nfile,arate2,atax2,lawyr)
      endif
      if (lawyr.eq.1982) then
         call tax82(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax82(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.eq.1983) then
         call tax83(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax83(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.ge.1984) then
         call tax84(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax84(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      avrtax = 4.*(atax1-atax2)+atax1
      goto 464
462   avrtax = -1.
464   continue
c
c     Combine alternative taxes -- amended 2/27/98 by Dan Feenberg
c     This section selects the lowest among the following 5 alternative taxes
c        calt = 0 regtax                                  comnew(28)
c        calt = 1 alternative tax on gains     (acgtax)   comnew(45)
c        calt = 2 maximum tax on earned income (etax)     comnew(43)
c        calt = 3 (1) and (2)                  (altax3)   comnew(46)
c        calt = 4 average tax                  (avrtax)   comnew(47)
c        calt (combined alternative taxes indicator)      comnew(48)
c        altax (combined alternative taxes)               comnew(50)
c
      altax = regtax
      calt = 0.
      acgsav = 0.
      if(acgtax.gt.0.) then
         acgsav = max(0.,regtax-acgtax)
         altax = regtax - acgsav
         calt = 1
      endif
      if(etax.gt.0.) then
        if(etax.lt.altax) then
           altax = etax
           calt = 2
        endif
        if(etax.lt.regtax.and.acgsav.gt.0) then
           altax = etax - acgsav
           calt = 3
        endif
      endif
      if(avrtax.gt.-1..and.avrtax.lt.altax) then
         altax = avrtax
         calt = 4
      endif
      taxbc = altax
c
c     Credits:  general tax credit
c
      gencr = max(35.*exemps,min(180.,.02*taxinc))
      if (sepret.eq.2.) gencr = 35.*exemps
      if (lawyr.ge.1979) gencr = 0.
c
c     Child care credit
c
      chmax = 0.
      if (data(08).eq.1.) chmax = 2000.
      if (data(08).ge.2.) chmax = 4000.
      if (lawyr.ge.1982) chmax = 1.2*chmax
      chwage = max(0.,data(11)+data(17))
      child = min(chmax,chwage,data(64))
      chr = 0.2
      if (lawyr.ge.1982) then
         temp = trunc(agi,2000.)
         chr = 0.3-max((temp-8000.)/200000.,0.)
      endif
      chcr = max(0.,child*chr)
c
c     Limits for elderly
c
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-7500.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.
      if (nfile.eq.2) then
         eldlim = 3750.
         if (data(09).eq.1.) eldlim = 2500.
         if (sepret.eq.2.) eldlim = 1875.
      endif
      if (lawyr.ge.1984) eldlim = 2.*eldlim
      eldlim = 0.15*(eldlim-0.5*exagi)
      if (eldlim.lt.0.) eldlim = 0.
      elder = min(eldlim,data(32))
c
c     Polical campaign credit
c
      canlim = 25.
      if (lawyr.ge.1979) canlim = 50.
      if (data(02).eq.2.) canlim = 2.*canlim
      candid = min(canlim,data(35)/2.)
      if (polcon.eq.0.) candid = min(canlim,(data(65)+data(35))/2.)
c
      invest = data(33)
      forein = data(34)
      win = data(36)
      jobs = data(37)
      energy = data(38)
      if (lawyr.ge.1982) win = 0.
      if (lawyr.ge.1986) energy = 0.
      credit = chcr+candid+elder+gencr+win+energy+invest+forein+jobs
      credit = min(credit,taxbc)
c
c     Earned income credit
c
      earncr = 0.
      if(mstat.ne.3.and.mstat.ne.6.and.data(8).gt.0) then
        if (lawyr.le.1984) then
           call earn(500.,6000.,earny,.1,.125,earncr)
        else
           call earn(550.,6500.,earny,.1,.1222,earncr)
        endif
      else
        earncr=0.
      endif
      if (data(5).eq.8.) earncr = 0.
      if (data(105).eq.1.) earncr = 0.
      tax = taxbc-credit
      taxaft = tax
c
c     Minimum tax
c
      almtax = 0.
      addmin = 0.
      if (lawyr.le.1981) then
         offset = 0.50*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset)*.15-credm)
         if (lawyr.ge.1979) then
            alminy = agi-amex-excess-zbr+capded+exded+(1.-caprat)*
     &                  data(18)
            almtax = .10*(max(alminy-20000.,0.))+
     &                  .10*(max(alminy-60000.,0.))+
     &                  .05*(max(alminy-100000.,0.))
            tax = tax+addmin
            if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &         tax = almtax-min(forein,almtax)
         endif
         if (lawyr.le.1978) tax = tax+addmin
      endif
      if (lawyr.eq.1982) then
         offset = .5*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset-data(94))*.15-credm)
         tax = tax+addmin
         alminy = agi-excess-zbr-amex
c
c     Almoff is the amount of tax which credits can offset
c
         almoff = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         alminy = alminy + exded + capded + (1.-caprat)*data(18)
         almtax = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         almerr = almtax-min(almoff,credit-earncr-data(34))
         almerr = almtax-min(almerr,data(34))
         almerr = max(almerr,0.)
         if (almerr.gt.tax+earncr.and.almerr.gt.0.)
     &      tax = almerr-earncr
      endif
      if (lawyr.ge.1983) then
         offset = 30000.
         if (data(07).eq.2.) offset = 40000./sepret
         prfded = edical+char+data(61)+data(56)+data(57)
         pref = capded+data(81)+(1.-caprat)*data(18)
         altagi = agi
c        if (lawyr.ge.1984.and.data(94).gt.1.) altagi = data(95)
         alminy = altagi-prfded+capded+data(81)+(1.-caprat)*data(18)
         almtax = .2*max(0.,alminy-offset)
         if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &      tax = almtax - min(almtax,forein)
      endif
      almtax = max(0.,tax-taxaft)
      almpay = 0
      if(almtax.gt.0) almpay = 1
c
c  taxsoi is the SOI definition of Total Tax, does not include the refunded
c  portion of the EITC
c
      tax = tax + data(46)
      eictax = max(0.,min(tax,earncr))
      taxsoi = tax - eictax
      tax = tax - earncr
      pretax = max(regtax,altax,almtax,avrtax,(tax+earncr+credit))
      return
      end
c
c *****************************************************************************
c *****************************************************************************
c   Tax years 1986-2001, includes changes in the Tax Reform Acts of 1986 and 97
c   For 1999 brackets, we use projections from Commerce Clearing House
c   For 2000 brackets and beyond, we assume 3 percent inflation
c *****************************************************************************
c *****************************************************************************
c
      subroutine tra86(data,lawyr)
      common /psubr/  xndx,apars(10), xndx99
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      dimension data(255),zbrack(7),zbr87(7),xndxa(1987:2001)
      dimension pinta(1987:1991),dstded(1987:2000)
      real iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg
      real life,life1,life2,life3,life4,life20,life21
      real life22,life23,hope
      integer nfile,datayr,lawyr
      logical in
c
c    *********************************************************************
c     EITC   Earned Income Tax Credit Parameters
c       crmax :  maximum eitc (adjusted for inflation)
c       ymax  :  beginning of eitc phaseout   (1999 levels = 1998 for now)
c       rtbase:  phasein rate = rtbase        (1999 levels = 1998 for now)
c       rtless:  phaseout rate = rtless       (1999 levels = 1998 for now)
c       (line1=0 dependents;  line2=1 dependents;  line3=2 dependents)
c    *********************************************************************
c
      dimension crmax(1987:1999,0:2),ymax(1987:1999,0:2)
      dimension rtbase(1987:1999,0:2),rtless(1987:1999,0:2)
      real line10
      data crmax
     &   /7*0., 306., 318., 331., 332., 341., 347.,
     &   851.,874.,910.,953.,1192.,1324.,1434.,2038.,2122.,2206.,2210.,
     &  2271.,2312.,
     &   851.,874.,910.,953.,1235.,1384.,1511.,2528.,3193.,3688.,
     &  3656.,3756.,3816./
      data ymax
     &  /7*0., 5000., 5200., 5410., 5450., 5600., 5600.,
     &   6920.,9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     &   11440.,11900., 11950., 12300., 12300.,
     &   6920.,9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     &   11440.,11900., 11950., 12300., 12300./
      data rtbase
     &  / 7*0.,                  6*.0765,
     &   .14,3*.14,.167,.176,.185,.26,5*.34,
     &   .14,3*.14,.1703,.184,.185,.30,.36,4*.40/
      data rtless
     & / 7*0.,                   6*.0765,
     & .1,3*.1,2*.126,.1321,6*.16,
     & .1,3*.1,2*.126,.1321,.1768,.2022,.2106,.2108,.2111,.2111/
      data iramax   /2000./
      data zbrack   /3000.,5000.,2500.,4400.,5000.,2500.,4400./
      data zbr87    /2540.,3760.,1880.,2540.,3760.,1880.,2540./
c
c  Inflation Indexing Parameters, estimates based on ratio of bracket amounts
c  for 2000, 2001 and later years, we use 3.0% to determine xndx
c
      data xndxa    /1.,1.,1.0414,1.0908,1.1435,1.2043,1.2406,1.2785,
     &1.3117,1.3471,1.36,1.397,1.421,1.463,1.507/
      data pinta    /.65,.40,.20,.10,.0/
      data dstded   /4*500.,550.,3*600.,3*650.,3*700./
      xndx = xndxa(lawyr)
      if (lawyr.ge.2002) xndx = xndxa(2001)*1.03**(lawyr-2001)
      sepret = data(03)
      datayr = int(data(103))
c
c  Marital status
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)
c  Where MSTAT is data(02)
c       V1    is the value of Filing if single
c       V2    is the value of Filing if filing jointly
c       V3    is the value of Filing if head of household
c       V4    is the value of Filing if filing separately
c
      if (data(2).lt.1..or.data(2).gt.7.) then
         data(2) = 1.
      endif
      mstat = data(02)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
c  Capital gains
c    1987-1996  Gains are treated as ordinary income with a top rate of
c                28 percent for long term gains
c    1997-2001  New preferential treatment:
c       -  long term gains have max rate of 20% after May 3, 1997
c          and 10% for those in 15% bracket
c       -  starting in 2001, gains have a max rate of 18%
c          (8% for 15% bracket) for assets held more than 5 years
c     for 1997, 1/3 of LTG changed to short
c     (imputation for transition year changes)
c     (Holding period of 18 months after Jun97
c      and collectibles are ignored.)
c
      gains = data(68)
      gainl = data(70)
      if (lawyr.eq.1997) then
         gains = gains + gainl/3.
         gainl = 2.*gainl/3.
      endif
c
      if (in(datayr,1981,1989)) then
         glong = gainl + data(90)
      else
         glong = gainl
      endif
      fullcg = gains + glong
      ltg = 0.
      if (lawyr.ge.1997.and.fullcg.gt.0.)
     *   ltg = max(0.,min(fullcg,gainl))
      capgn = fullcg
      capgn = max(capgn,-3000./sepret)
c
c
c     Limiting losses -- passive losses are included only for rental income
c                        all other items are allowable losses if negative
      bus = data(74)+data(77)-data(78)+data(79)-data(80)+
     &            data(75)-data(122)
      rent = data(73)
      divnet = data(12)
      untax = data(82)
      ti = capgn+data(11)+data(12)+data(14)+data(20)+
     &            data(22)+data(23)+data(72)+bus+data(17)+data(18)+
     &            data(21)+data(24)+data(19)+data(123)+data(82)
c
c     Rental loss phaseout
c
      agiaa = ti-data(30)-data(62)-data(113)-data(124)
      phase1 = 100000./sepret
      phase2 = 150000./sepret
      rneg = max(-25000./sepret,rent)
      if (agiaa.ge.phase2) rneg = 0.
      if (agiaa.lt.phase2.and.agiaa.ge.phase1)
     *              rneg = rneg*(phase2-agiaa)/(50000./sepret)
      if (rent.ge.0) ti = ti+rent
      if (rent.lt.0) then
        ti = ti+rneg
        rendis = rent-rneg
      else
        rendis=0.
      endif
      schede = bus + data(72) -data(122) - rendis
c
c     Keoughs & ira
c
      retlim = max(0.,.15*(data(11)+data(17)+data(76)))
      kghmax = 30000.
      keogh = min(retlim,kghmax,data(28))
      ira = 0.
c
      earny = data(11)+max(0.,data(17))
      earned = data(11)+data(17)
      wife = min(data(119),data(120))
      husb = max(data(119),data(120),earned-wife)
      husmax = min(husb,2000.)
      wifmax = min(wife,2000.)
      if (wifmax.lt.250.) wifmax = 250.
      iramax = 2000.
      if (data(02).eq.2.) iramax = husmax + wifmax
      ira = min(iramax,data(29))
c
c     Other adjustments
c
      exagi = max(0.,ti-15000.)
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      disab = min(data(25),dislim)
      amoving = data(26)
      if(lawyr.lt.1994) amoving = 0.
      adjust = disab+data(28)+data(30)+data(62)+data(124)+amoving
      adjust = adjust+0.5*data(43)
      agi = ti-adjust
c
c     Ssa in agi
c
      ssa = max(0.,data(91))
      ssagi = 0.
      if (ssa.gt.0.) then
         ymod = agi+data(41)+.5*ssa
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         if (lawyr.le.1993) ssagi = min(ssa,max(0.,ymod-ssexcl))*.5
         if (lawyr.ge.1994) then
             xlin9 = max(0.,ymod-ssexcl)
             xlin11 = max(0.,xlin9 -
     &       filing(mstat,9000.,12000.,9000.,0.))
             xlin13 = .5 * min(xlin9,xlin11)
             xlin14 = min(xlin13, .5*ssa)
             ssagi = min(.85*ssa, xlin14 + .85*xlin11)
         endif
         agi = agi+ssagi
      endif
c
765   format (3f7.0,f10.0,3f7.0,f12.0,2f7.0)
c
c     Phaseout of ira
c
      phase = filing(mstat,25000.,40000.,25000.,20000.)*xndx
      range = 10000.
      if (agi.gt.phase) then
         ira = ira*(1.-(agi-phase)/(range))
         if (ira.lt.0.) ira = 0.
      endif
      agi = agi-data(29)
      adjust = adjust+data(29)
      agix = max(0.,agi)
c
c     Deductions
c
      cash = data(58)
      asset = data(59)+data(60)
      if (agi.lt.0.) then
         cash = 0.
         asset = 0.
      else
         if (cash.gt..5*agi) then
            cash = .5*agi
            asset = 0.
         else
            unchar = .5*agi - cash
            asset = min(asset,.3*agi,unchar)
            asset = max(0.,asset)
         endif
      endif
      char = cash + asset
      misc = data(27)+max(0.,data(63))
      misc = max(0.,misc-.02*agix)
      edical = data(47)+data(48)+data(49)
      edical = max(0.,edical-.075*agix)
      casu = data(61)
      casu = max(0.,casu-.1*agix)
c
c     Interest deduction
c
      persin = min(data(57),2000.)
      if (datayr.ge.1987) persin=data(121)
      if (lawyr.ge.1987.and.lawyr.lt.1991) then
         persin = pinta(lawyr)*persin
      else
         persin = 0.
      endif
      busint = max(0.,data(57)-persin)
      xid = max(0.,data(12)+data(14)+capgn)
      dedint = min(xid,busint)
      xmoving = data(26)
      if(lawyr.ge.1994) xmoving = 0
      deduc1 = char+data(50)+data(51)+data(56)+misc+busint+persin+
     &            data(66)+xmoving
      dedint = data(56)+busint+persin
      deduc2 = casu+edical+data(53)
c
c     Deduction phaseout  100,000   105,250   108,450   111,800
c                         1.1435    1.183     1.2406    1.2785
c
      dedphs = 0
      if (lawyr.ge.1991) then
         if (in(lawyr,1991,1996)) phase = (xndx/1.1435)*100000./sepret
         if (lawyr.eq.1997) phase = 121200./sepret
         if (lawyr.eq.1998) phase = 124500./sepret
         if (lawyr.eq.1999) phase = 126600./sepret
         if (lawyr.ge.2000) phase = xndx*(126600./sepret)
         dlim1 = .03*max(0.,agi-phase)
         dlim2 = .8*deduc1
         dedphs = min(dlim1,dlim2)
         deduc1 = deduc1 - dedphs
      endif
      deduc = deduc1+deduc2
c
      blind = data(09)+data(10)
      blind = 750.*blind*xndx
      blind = filing(mstat,blind,.8*blind,blind,blind)
      blind = trunc(blind,50.)
c
c   Zero bracket amount, includes calculations for dependent returns
c
      if (in(lawyr,1987,1996)) then
         zbr = trunc(zbrack(mstat)*xndx,50.)+blind
         if (lawyr.eq.1987) zbr = zbr87(mstat)+blind
         zbrmin = 500.
         if (lawyr.eq.1991) zbrmin = 550.
         if (lawyr.ge.1992) zbrmin = 600.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(5).eq.8..or.data(105).eq.1.)
     *      zbr = max(zbrmin,min(zbr,earnkd))
      endif
c
      if (lawyr.ge.1997) blind = data(09)+data(10)
      if (lawyr.eq.1997) then
         if (mstat.eq.1) zbr = 4150.+1000.*blind
         if (mstat.eq.2) zbr = 6900./sepret+800.*blind
         if (mstat.eq.3) zbr = 6050.+1000.*blind
      endif
c
      if (lawyr.eq.1998) then
         if (mstat.eq.1) zbr = 4250.+1050.*blind
         if (mstat.eq.2) zbr = 7100./sepret+850.*blind
         if (mstat.eq.3) zbr = 6250.+1050.*blind
      endif
c
      if (lawyr.eq.1999) then
         if (mstat.eq.1) zbr = 4300.+1050.*blind
         if (mstat.eq.2) zbr = 7200./sepret+850.*blind
         if (mstat.eq.3) zbr = 6350.+1050.*blind
      endif
c
      if (lawyr.ge.2000) then
         if (mstat.eq.1) zbr = trunc(xndx*4300.,50.)+1050.*blind
         if (mstat.eq.2) zbr = trunc(xndx*7200.,50.)/sepret+850.*blind
         if (mstat.eq.3) zbr = trunc(xndx*6350.,50.)+1050.*blind
      endif
      if (lawyr.ge.1997) then
         zbrmin = 650.
         if (lawyr.ge.1998) zbrmin = 700.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(5).eq.8..or.data(105).eq.1.)
     *       zbr = max(zbrmin,min(zbr,earnkd))
      endif
c
c  Itemized Deductions
c
      cded = 0.
      yad = agi
      zitem = max(deduc,0.)
      excess = 0.
      if (deduc.gt.zbr) then
         cded = 1.
         yad = yad-deduc+zbr
         excess = deduc-zbr
      else
         deduc = 0.
      endif
c
c     Exemptions (round down to next lowest $50)
c     No exemption for dependent returns
c     Exemption amount increased by $50 each year after 1996, not by xndx
c
      xmp = data(07)+data(08)
      amex = trunc(xmp*2000.*xndx/1.038,50.)
      if (lawyr.ge.1997) amex = xmp*2650.+50.*(lawyr-1997)
      if (data(5).eq.8..or.data(105).eq.1.) amex = 0.
c
c     Exemption phaseout  (after 1998 amounts are projections)
c
      ratio = 0.
      if (in(lawyr,1991,1996)) then
         exemphl =
     *     filing(mstat,100000.,150000.,125000.,75000.)*xndx/1.143
         if (agi.gt.exemphl) then
           ratio = 0.02*max(0.,(agi-exemphl)/(2500./sepret))
           amex = max(amex*(1.-ratio),0.)
         endif
      elseif (lawyr.ge.1997) then
         if (lawyr.eq.1997.or.lawyr.eq.1998)
     *      exemphl = filing(mstat,124500.,186800.,155650.,93400.)
         if (lawyr.eq.1999)
     *      exemphl = filing(mstat,126600.,189950.,158300.,94975.)
         if (lawyr.ge.2000) exemphl =
     *     trunc(xndx*filing(mstat,126600.,189950.,158300.,94975.),50.)
         if (agi.gt.exemphl) then
           ratio = 0.02*trunc(max(0.,agi-exemphl)/(2500./sepret),1.)
           amex = max(0.,(1.-ratio)*amex)
         endif
      endif
c
c taxable income
c
      if (data(105).ne.1.) then
        taxinc = max(0.,yad-amex-zbr)
      else
        if (lawyr.le.1997) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny)))
        elseif (in(lawyr,1998,2000)) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny+250.)))
        else
           depstd = dstded(2000)*1.03**(lawyr-2000)
           taxinc = max(0.,agi-min(zbr,max(depstd,earny+250.)))
        endif
      endif
c
c  surtax on 15% rate savings, only for 1988-90
c
      tax2 = 0.
      saving = 0.
      if (in(lawyr,1988,1990)) then
         phase = filing(mstat,43150.,71900.,61650.,35950.)*xndx
         if (taxinc.gt.phase) then
            saving = filing(mstat,2320.5,3867.5,3107.0,3867.5)*xndx
            tax2 = .05*(taxinc-phase)
            if (tax2.gt.saving) then
               tax2 = saving
            endif
         endif
      endif
c
c     Exemption surtax, only for 1988-1996
c
      tax3 = 0.
      if (in(lawyr,1988,1996)) then
         phase = filing(mstat,89560.,149250.,123790.,113300.)*xndx
         if (taxinc.gt.phase) then
            tax3 = .05*(taxinc-phase)
            if (tax3.gt.amex*.28) tax3 = amex*.28
         endif
      endif
      exemps = data(7)+data(8)
c
c     Regular tax.  Use taxin3 to avoid changing the value of taxinc
c     during tax table calculations.
c
      surtax = 0.
      taxin3 = taxinc
      if (lawyr.eq.1987) then
         call tax87(taxin3,sepret,nfile,regrat,regtax,data)
      elseif   (in(lawyr,1988,1990)) then
         call tax88(taxin3,sepret,nfile,regrat,regtax)
      elseif (in(lawyr,1991,1992)) then
         call tax91(taxin3,sepret,nfile,regrat,regtax,data)
      elseif(lawyr.eq.1993) then
         data68 = data(68)
         data70 = data(70)
         data(68)=0.
         data(70)=0.
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
         data(68) = data68
         data(70) = data70
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(in(lawyr,1994,1996)) then
         call tax94
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(lawyr.ge.1997) then
         call tax97
     &   (taxin3,sepret,nfile,regrat,regtax,ltg,lawyr)
      endif
c
      regtax = regtax+tax2+tax3
      taxbc = regtax
      tax = max(0.,regtax)
      rate = regrat
c
c     Child care credit
c
      child = data(64)
      if ((data(8).le.1.).and.(child.gt.2400.)) child = 2400.
      if ((data(8).gt.1.).and.(child.gt.4800.)) child = 4800.
      chr = max(20,int(30-max((agi-10000.)/2000.,0.)))/100.
      chcr = chr*child
c
c    Elder credit
c
      elder = data(32)
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-5000.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.*2.
      if (nfile.ne.2) goto 504
      eldlim = 3750.*2.
      if (data(9).eq.1.) eldlim = 2500.*2.
      if (sepret.eq.2.) eldlim = 1875.*2.
504   eldlim = 0.15*(eldlim-0.5*exagi)
      eldlim = max(eldlim,0.)
      if (elder.gt.eldlim) elder = eldlim
c
c    EARNED INCOME TAX CREDIT
c    (data from Liebman note of 9/17/93 and xeroxed page from green book)
c    crmax = credit max      ymax = beginning of phaseout range
c    rtbase = credit rate    rtless = pahseout rate
c    ieic = 0, 1, or 2 dependents.
c    after 1999, income limits are indexed by 3% but rates are left unchanged
c
      earncr = 0.
      ieic = min(data(8),2.)
      if (datayr.ge.1995) ieic = min(ieic,int(data(106)))
      wages = data(11)+max(0.,data(17))
      if(mstat.ne.3.and.mstat.ne.6.) then
         if (lawyr.le.1999) then
            crxmax = crmax(lawyr,ieic)
            yxmax  = ymax(lawyr,ieic)
            rtxbas = rtbase(lawyr,ieic)
            rtxles = rtless(lawyr,ieic)
         else
            crxmax = 1.03**(lawyr-1999)*crmax(1999,ieic)
            yxmax  = 1.03**(lawyr-1999)*ymax(1999,ieic)
            rtxbas = 1.03**(lawyr-1999)*rtbase(1999,ieic)
            rtxles = 1.03**(lawyr-1999)*rtless(1999,ieic)
         endif
         call earn(crxmax,yxmax,wages,rtxbas,rtxles,earncr)
      else
         earncr=0.
      endif
      if (data(5).eq.8.) earncr = 0.
      if (data(105).eq.1.) earncr = 0.
c
c  Education credit, call EDUCATE for HOPE and LIFE values, phase out below
c  Need to calculate this credit before the child tax credit
c  Education routine is called in 1995 and later,  to compute population and
c  other statistics, but is not credited toward taxes until 1998.
c
      edcred = 0.
c
c  Child Tax Credit, part of the 1997 reforms
c  and Additional Child Tax Credit
c    $400 per child in 1998, $500 per child starting in 1999
c    imputation of children under 17 as a percent of all dependents:
c      chpute = (under17)/(all dependents) from (Statistical abstract)/(SOI)
c    chicred is the amount of credit that can be applied against taxes
c
      ctcred = 0.
      addcrd = 0.
      chicred = 0.
      if (lawyr.ge.1998) then
         line10 = max(0.,tax-chcr-elder)
         chpute = 0.828
         childs = chpute*data(8)
         if (lawyr.eq.1998) precrd = 400.*childs
         if (lawyr.ge.1999) precrd = 500.*childs
         cphase = 110000./sepret
         if (nfile.eq.1.or.nfile.eq.3) cphase = 75000.
         if (agi.gt.cphase) then
            excess = agi-cphase
            reduc = int(excess/1000.+0.999)*50.
            precrd = max(0.,precrd-reduc)
         endif
         ctcred = min(precrd,line10)
         if (childs.gt.2.*chpute) then
           ptax = .0765*min(68400.,data(11)+max(0.,data(17)))
           line5 = max(0.,ptax-earncr)
           line8 = max(0.,precrd-ctcred)
           addcrd = min(line5,line8)
         endif
      endif
      chicred = ctcred+addcrd
c
      credit = chcr+elder+data(34)+data(37)
      if (lawyr.ge.1998) then
        if (tax.le.credit) chicred = 0.
        if (tax.gt.credit) chicred = min(chicred,tax-credit)
        credit = credit+chicred
      endif
c
      if (lawyr.ge.1998) then
        edcredit = edcred
        if (tax.le.credit) then
           edcredit = 0.
           hope = 0.
           life = 0.
        endif
        if (tax.gt.credit.and.edcred.gt.0.) then
           edcredit = min(edcred,tax-credit)
           if (tax-credit.lt.edcred) then
              edusplit = (tax-credit)/edcred
              life = edusplit*life
              hope = edusplit*hope
           endif
        endif
        credit = credit+edcredit
      endif
      tax = max(0.,tax-credit)
c
c    Alternative Minimum Tax
c
      if(lawyr.ge.1993) then
         excl = filing(mstat,33750.,45000.,33750.,22500.)
      else
         excl = filing(mstat,30000.,40000.,30000.,20000.)
      endif
      phase = filing(mstat,112500.,150000.,112500.,75000.)
c
      if(lawyr.ge.1994) then
         if(agi.gt.175000./sepret) then
            almrat = .28
            almbak = 3500./sepret
         else
            almrat = .26
            almbak = 0.
         endif
      elseif(lawyr.eq.1993) then
         almrat=.26
         almbak = 0.
      elseif(lawyr.eq.1991.or.lawyr.eq.1992) then
         almrat=.24
         almbak = 0.
      else
         almrat=.21
         almbak = 0.
      endif
      if(cded.eq.1) then
        addprf = data(50)+data(51)+misc+data(66)+min(.25*agix,edical)
      else
        addprf = zbr
      endif
      alminy = taxin3+ amex + dedphs + data(116) -.9*data(116) + addprf
      phaseout = .25*max(0.,alminy-phase)
      exclnet = max(0.,excl-phaseout)
      prealm = almrat*(alminy-exclnet)-almbak
      prealm = max(0.,prealm)
      almtax = max(0.,prealm-tax)
      tax = tax+almtax
c
      almpay = 0.
      if (almtax.gt.0.) almpay = 1.
c
      eictax = max(0.,min(tax,earncr))
      tax = tax + data(46)
      taxsoi = tax - eictax
      tax = tax - earncr
      pretax = max(regtax,almtax,(tax+credit+eictax))
c
      return
      end
c
c   *********************************************************************
c    Clinton tax increases for tax year 1993
c   *********************************************************************
c
      subroutine tax93
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/ xndx, apars(10), xndx99
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      cglong = min(data(70),data(68)+data(70))
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      taxncg = (acc+rate*(faster-toptab(itab-1)))/sepret
      excess = taxin2 - taxin3
      comnew(102)=excess
      tax = taxncg+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      tax36=0.
      surtax=0.
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .036*taxinbk
      else
         tax36=0.
         surtax=0.
      endif
      if (tax.le.0.) rate = 0.
      return
      end
c
c   *********************************************************************
c    Clinton tax increases for years beginning in 1994
c   *********************************************************************
c
      subroutine tax94
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(10), xndx99
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      blowup = xndx/1.2785
      cglong = min(data(70),data(68)+data(70))/blowup
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      tax = tax+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .0360*taxinbk
      endif
      tax = blowup*tax
      surtax = blowup*surtax
      tax36 = blowup*tax36
      short = blowup*short
      if (tax.le.0.) rate = 0.
      return
      end
c
c   *********************************************************************
c      TRA97
c   *********************************************************************
c
      subroutine tax97 (taxinc,sepret,nfile,rate,tax,ltg,lawyr)
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(10), xndx99
      common/newshr/comnew(255)
      real ltg,ltgtax
      taxin9 = max(0.,taxinc-ltg)
      xnd = 1.
      if (lawyr.eq.1998) xnd = 1.0275
      if (lawyr.eq.1999) xnd = 1.045
      if (lawyr.ge.1999) xnd = 1.045*xndx
      itab = ibeg(nfile)
      acc = 0.
      faster = taxin9*sepret
10    itab = itab+1
      if (faster.le.xnd*toptab(itab)) goto 200
      rate = tmrtab(itab)
      acc = acc+rate*xnd*(toptab(itab)-toptab(itab-1))
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acc+rate*(faster-xnd*toptab(itab-1)))/sepret
c
c  long term gains
c
      ltgtax = 0.
      if (rate.eq.0.15) then
         brack15 = xnd*toptab(itab)
         ltgtax = 0.1*ltg
         if (taxin9.lt.brack15.and.taxinc.gt.brack15)
     *      ltgtax = 0.1*(brack15-taxin9)+0.2*(taxinc-brack15)
         if (taxin9.ge.brack15) ltgtax = ltgtax+0.2*ltg
      elseif (rate.ge.0.28) then
         ltgtax = 0.2*ltg
      endif
      tax = tax+ltgtax
c
      return
      end
c
c   *********************************************************************
c    Earned Income Tax Credit done as a subroutine
c   *********************************************************************
c
      subroutine earn (crmax,ymax,wages,rtbase,rtless,ecr)
      common /newshr/ comnew(255)
      agi = comnew(2)
      topy = max(wages,agi)
      if (rtless.eq.0.) then
         ecr = 0.
         return
      endif
      phaseout = ymax-crmax/rtless
      if (topy.ge.phaseout) then
         ecr = 0.
         return
      endif
      if (topy.le.ymax) ecr = min(rtbase*wages,crmax)
      if (topy.gt.ymax) ecr = crmax-rtless*(topy-ymax)
      return
      end
c
c   *********************************************************************
c    Estate Tax Imputation = comnew(201)
c   *********************************************************************
c      combined estate and gift taxes imputed to capital income over $30,000
c      only for those 65 and over
c      1985=6.422, 1986=6.658, 1987=7.493, 1988=7.594, 1989=8.745
c      1990=11.500, 1991=11.138, 1992=11.143, 1993=12.577, 1994=15.225
c      NOTE this module is calibrated only for actual year data 1985-94
c
      subroutine estate(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255),factor(1985:1994)
      real muni,int
      data factor /0.18778,0.14226,0.20178,0.19880,0.19890,
     *             0.12190,0.11285,0.12272,0.13201,0.15536/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(201) = 0.
         return
      endif
      int = data(14)
      rent = data(73)
      royal = data(74)
      div = data(12)
      muni = data(41)
      gains = data(68)+data(70)+data(18)+data(19)
      trust = data(77)-data(78)
      part = data(75)
      scorp = data(79)-data(80)
      capinc = div+muni+gains+trust+part+scorp+int+rent+royal
      egtax = 0.
      if (capinc.ge.30000.) egtax = factor(lawyr)*(capinc-30000.)
      if (data(09).eq.0.) egtax = 0.
      comnew(201) = egtax
      return
      end
c
c   *******************************************************************
c    Corporate Tax Imputation  (comnew202 is the imputed CIT)
c   *******************************************************************
c
c      based on the Feldstein/Jung algorithm
c      AT THIS TIME, tested only 1985 and 1991
c      x1 to x4 have been recalculated by Dan Feenberg from 1985 to 1994
c      x1 (not used) reduction in dividends caused by CIT, per $ of dvds
c      x2 (not used) reduction in retained earnings per dollar of dvds
c      x3  additional corporate tax liability per $ of real int inc
c      x4  additional corporate tax liability per $ of dividends and ren
c      expect (not used) is the avrg inflation rate over the prior 5 yrs
c      Actual CIT in billions, Fiscal year
c        1985=61.33, 1986=63.14, 1987=83.93, 1988=94.51, 1989=103.3
c        1990=93.51, 1991=98.09, 1992=100.3, 1993=117.5, 1994=140.4
c
      subroutine cit(data,lawyr)
      common /newshr/ comnew(255)
      common /misc/ inreal,x1,x2
      dimension data(255),x(4,1985:1994)
      dimension expect(1985:1994),rint(1985:1994),pint(1985:1994)
      real inreal,intnet
c
c  x1,x2,x3,x4 for 1985 to 1994
c
      data x / 0.491, 0.226, 0.127, 0.605,
     6         0.449, 0.206, 0.150, 0.601,
     7         0.573, 0.394, 0.171, 0.804,
     8         0.571, 0.393, 0.167, 0.830,
     9         0.466, 0.321, 0.149, 0.640,
     *         0.411, 0.283, 0.146, 0.602,
     1         0.350, 0.240, 0.602, 0.338,
     2         0.343, 0.236, 0.117, 0.386,
     3         0.339, 0.233, 0.121, 0.397,
     4         0.397, 0.273, 0.130, 0.436/
      data expect / 5.48, 3.81, 3.32, 3.50, 3.60,
     *              3.97, 4.44, 4.31, 4.08, 3.63/
      data rint / 6.22, 5.72, 5.89, 6.08, 6.18,
     *              6.24, 5.97, 5.64, 5.34, 5.86/
      data pint /12.57,13.34,13.28,13.30,13.42,
     *             13.32,13.17,12.92,12.79,12.77/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(202) = 0.
         return
      endif
      recrat = (rint(lawyr)-expect(lawyr))/rint(lawyr)
      payrat = (pint(lawyr)-expect(lawyr))/pint(lawyr)
      recint = data(14)+data(41)
      payint = data(56)+data(57)
      intnet = recint-payint
c
c   net real interest calculation ala Jun/Feldstein
c
      recvd = recrat*recint/(.82)
      payed = payrat*payint/(.82)
      inreal = recvd-payed
c
      div = data(12)
      x1 = x(1,lawyr)
      x2 = x(2,lawyr)
      x3 = x(3,lawyr)
      x4 = x(4,lawyr)
c
c  Retax is picked up from the CEX (data160) for non-itemizers when available
c
      retax = data(51)
      deduc = data(48)+data(49)+data(50)+data(51)+data(52)+
     *        data(53)+data(54)+data(55)+data(56)+data(57)+
     *        data(58)+data(59)+data(60)+data(61)+data(63)+
     *        data(65)+data(66)
      if (deduc.lt.2000..and.data(51).eq.0.) retax = data(160)
      tax3 = x3*div
      tax4 = x4*(intnet+0.8407*retax)
      citax = tax3+tax4
      comnew(202) = citax
c
      return
      end
c
c   *********************************************************************
c    Functions
c   *********************************************************************
c
c  twn returns upper bound, lower bound or actual value ("a")
c  if actual value falls between the two bounds
c
      function twn(a,amin,amax)
      if (amin.gt.amax) write(6,100) amin,amax
100   format(' Error in TWN',3G12.5)
      twn = max(amin,min(amax,a))
      return
      end
c
c    this function rounds down to next lowest $50
c
      real function trunc(value,modder)
      real value,modder
      trunc = value-mod(value,modder)
      return
      end
c
c     This function returns appropriate values based on marital status.
c     First variable is MARITAL STATUS [data(02]
c     Second variable is value for filing as a SINGLE
c     Third variable is value for filing JOINTLY
c     Fourth variable is value for filing as HEAD of HOUSEHOLD
c     Fifth variable is value for filing MARRIED but SEPARATELY
c
      function filing(mstat,single,joint,hoh,separ)
      real single,joint,hoh,separ
      integer mstat
      filing = single
      if (mstat.eq.2.or.mstat.eq.5) filing = joint
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh
      if (mstat.eq.3.or.mstat.eq.6) filing = separ
      return
      end
c
c     In(lawyr,year1,year2) returns a value of .true. if the year
c     Contained in LAWYR is between year1 and year2, INCLUSIVE.
c     Year1 must be smaller than year2.
c
      logical function in(lawyr,year1,year2)
      integer year1,year2,lawyr
      in = .false.
      if (lawyr.ge.year1.and.lawyr.le.year2) in = .true.
      return
      end
c
c   *********************************************************************
c    Miscellaneous Subroutines
c   *********************************************************************
c
c   This subroutine is necessary since V94, the table generator, uses
c   it to call nlaw, the federal law routine.
c
      subroutine newtax(data,lawyr)
      dimension data(255)
      real data
      call nlaw(data,lawyr)
      return
      end
c
c   These subroutines prevent error messages in some earlier programs
c
      subroutine behave
      return
      end
      subroutine setup
      return
      end
      subroutine setage
      return
      end
      subroutine lawus
      return
      end
c
c   *********************************************************************
c     TAX TABLES AND TAX TABLE COMPUTATIONS
c   *********************************************************************
c
c     Tax table lookup for 1977 and 1978
c
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),
     &                     acctab(83)
      ttax = 0.
      atab = 0.
      btab = 0.
      faster = taxinc*sepret
      itab = ibeg(nfile) - 1
10    itab = itab+1
      atab = toptab(itab)
      if (faster.le.atab) goto 200
      trate = tmrtab(itab)
      ttax = ttax+trate*(atab-btab)
      btab = atab
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (ttax+rate*(faster-btab))/sepret
      return
      end
c
c     Tax table lookup for 1979-1981
c
      subroutine tax79(taxinc,sepret,nfile,rate,tax,lawyr)
      common /tab79/  ibeg(3),toptab(52),tmrtab(52),acctab(53)
      integer lawyr
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      if (lawyr.eq.1981) then
         tax = .9875*tax
         rate = .9875*rate
      endif
      return
      end
c
c     Tax table lookup for 1982
c
      subroutine tax82(taxinc,sepret,nfile,rate,tax)
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1983
c
      subroutine tax83(taxinc,sepret,nfile,rate,tax)
      common /tab83/  ibeg(3),toptab(46),tmrtab(46),acctab(47)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1984-1986
c
      subroutine tax84(taxinc,sepret,nfile,rate,tax)
      common /tab84/  ibeg(3),toptab(49),tmrtab(49),acctab(50)
      common /psubr/  xndx, xnd(11)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      return
      end
c
c     Tax table lookup for 1987 incorporates 28% max rate on gains.
c
      subroutine tax87(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab87/  ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/  xndx, xnd(11)
      real cgflag
      itab = ibeg(nfile)
      ttab = toptab(itab+3)/sepret
      cglong = min(data(70),data(68)+data(70))
      cglong = max(cglong,0.)
c
      if (taxinc.ge.ttab.and.taxinc-cglong.le.ttab) then
c
c     Tax on income up to 28% bracket plus 28% of excess.
c
         t28 = (taxinc-ttab)
         tax = acctab(itab+4)/sepret+.28*t28
      else
c
c     Tax on non-cg income plus 28% of cg income.
c
         if (taxinc.lt.ttab) then
            faster = taxinc*sepret
            cgflag = 0.
         else
            faster = (taxinc-cglong)*sepret
            cgflag = 1.
         endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         goto 10
200      continue
         rate = tmrtab(itab)
         tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/
     &               sepret
         if (tax.le.0.) rate = 0.
         tax = tax+.28*cglong*cgflag
      endif
      return
      end
c
c     Tax table lookup for 1988 to 1990
c
      subroutine tax88(taxinc,sepret,nfile,rate,tax)
      common /tab88/   ibeg(3),toptab(9),tmrtab(9),acctab(10)
      common /psubr/  xndx, xnd(11)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      if (tax.le.0.) rate = 0.
      return
      end
c
c     Tax table lookup for 1991 incorporates 28% max rate on gains.
c
      subroutine tax91(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      common /psubr/  xndx, xnd(11)
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      bot28 = toptab(itab+1)/sepret
      top28 = toptab(itab+2)/sepret
      acc = 0
c
c index to 1991 levels
c
      blowup = xndx/1.124
      cglong = min(data(70),data(68)+data(70))/blowup
      taxin2 = taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..
     &               and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
        faster = taxin3*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      comnew(102) = excess
      tax = tax+.28*excess
      tax = tax*blowup
      if (tax.le.0.) rate = 0.
      return
      end
c
c  Tax table lookups for 1993 and 1994 are done in the main subroutine
c  Block data containing tax table information
c  Check second block77 and block79
c
      block data bl62
      common /tab62/ ibeg(3),toptab(77),tmrtab(77),acctab(78)
      data ibeg /1,26,51/
      data toptab /0.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,
     &               44000.,50000.,60000.,70000.,80000.,
     &               90000.,100000.,150000.,200000.,1.e29,
     &        0.,4000.,8000.,12000.,16000.,20000.,24000.,
     &               28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               300000.,400000.,1.e29,
     &        0.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,
     &               28000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,
     &               100000.,150000.,200000.,
     &               300000.,1.e29/
      data tmrtab  / 0.,.2,.22,.26,.3,
     &                  .34,.38,.43,.47,.5 ,.53,
     &              .56,.59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.22,.26,.3 ,.34,
     &              .38,.43,.47,.5 ,.53,.56,
     &              .59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.21,.24,.26,.3 ,
     &              .32,.36,.39,.42,.43,.47,
     &              .49,.52,.54,.58,
     &              .62,.66,.68,.71,.74,.76,
     &              .8 ,.83,.87,.9 ,.91/
      data acctab /0.0,
     &                0.,400., 840.,1360.,1960.,2640.,
     &                  3400.,4260.,5200.,6200.,7260.,
     &                  8380.,10740.,14460.,18360.,22500.,
     &                  26820.,34320.,42120.,50220.,58620.,67320.,
     &                  111820.,156820,1.e29,
     &                0.,800.,1680.,2720.,3920.,5280.,6800.,
     &                  8520.,10400.,12400.,
     &                 14520.,16760.,21480.,28920.,36720.,45000.,
     &                 53640.,68640.,84240.,100440.,117240.,134640.,
     &                 223640.,313640.,1.e29,
     &                0.,400.,820.  ,1300.,1820.,2420.,3060.,
     &                  3780.,4560 .,5400.,6260.,7200.,8180.,
     &                 10260.,12420.,15900.,19620.,23580.,
     &                 30380.,37480.,44880.,52480.,
     &                 60480.,101980.,145480.,
     &                 235480.,1.e29/
      end
c
      block data bl64
      common /tab64/ ibeg(3),toptab(91),tmrtab(91),acctab(92)
      data ibeg /1,28,55/
      data toptab  /0.,500.,1000.,1500.,2000.,4000.,
     &                6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,26000.,32000.,
     &                38000.,44000.,50000.,60000.,70000.,80000.,
     &                90000.,100000.,200000.,1.e29,
     &              0.,1000.,2000.,3000.,4000.,8000.,12000.,
     &               16000.,20000.,24000.,28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               400000.,1.e29,
     &              0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,50000.,
     &               52000.,60000.,64000.,70000.,76000.,80000.,88000.,
     &               90000.,100000.,120000.,140000.,160000.,180000.,
     &               200000.,1.e29/
      data tmrtab /0.,.16,.165,.175,.18,.2,.235,.27,.305,
     &                 .34,.375,.41, .445,.475,.505,
     &                .535,.56,.585,.61,.635,.66,.685,.71,
     &                .735,.75,.765,.77,
     &              0.,.16,.165,.175,.18,.2,.235,.27,.305,.34,
     &                .375,.41,.445,.475,.505,.535,.56,
     &                .585,.61,.635,.66,.685,.71,.735,.75,
     &                .765,.77,
     &              0.,.16,.175,.19,.22,.23,.27,.29,
     &                .32,.34,.375,.39,.425,.435,.455,.47,
     &                .485,.515,.53,.54,.56,.585,.595,
     &                .61,.62,.635,.65,.66,.67,.69,.695,
     &                .71,.725,.74,.75,.755,.77/

      data acctab /0.0,
     &                0.,80., 162.5,250.,340.,740.,
     &                  1210.,1750.,2360.,3040.,3790.,
     &                  4610.,5500.,6450.,7460.,9600.,
     &                  12960.,16470.,20130.,23940.,30540.,37390.,
     &                  44490.,51840,59340.,135840.,1.e29,
     &                0.,160.,325.,500.,680.,1480.,2420.,
     &                  3500.,4720.,6080.,7580.,9220.,
     &                 11000.,12900.,14920.,19200.,25920.,32940.,
     &                 40260.,47880.,61080.,74780.,88980.,103680.,
     &                 118680.,271680.,1.e29,
     &                0.,160.,335.,715.,1155.,1615.,2155.,
     &                  2735.,3375.,4055.,4805.,5585.,6435.,
     &                  7305.,8215.,9155.,11095.,13155.,14215.,
     &                 15295.,17535.,21045.,22235.,
     &                 27115.,29595.,33405.,37305.,39945.,45305.,
     &                 46685.,53635.,67835.,82335.,97135.,112135.,
     &                 127235.,1.e29/
      end

c
      block data bl70
      common /tab70/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &          0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &          0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,
     &                .36,.39,.42,.45,.48,.5,.53,.55,
     &                .58,.6,.62,.64,.66,.68,.69,.7,
     &             0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &             0.,.14,.16,.18,.2,.22,.25,.27,
     &                .31,.32,.35,.36,.4,.41,.43,.45,
     &                .46,.48,.5,.52,.53,.55,.56,.58,.59,.61,
     &                .62,.63,.64,.66,.67,.68,.69,.7/

      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1130.,1630.,2190.,2830.,3550.,
     &                  4330.,5170.,6070.,7030.,9030.,
     &                 12210.,15510.,18990.,22590.,28790.,35190.,
     &                 41790.,48590.,55490.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1060.,1500.,2000.,
     &                  2540.,3160.,3800.,4500.,5220.,6020.,
     &                  6840.,7700.,8600.,10440.,12360.,13360.,
     &                 14400.,16520.,19820.,20940.,
     &                 27900.,31440.,35100.,37580.,42620.,50300.,
     &                 63500.,76900.,90500.,104300.,
     &                 1.e29/
      end
c
      block data bl74
      common /tab74/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &            0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &            0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                 .29,.31,.34,.36,.38,.4,.45,.5,
     &                 .55,.6,.62,.64,.66,.68,.69,.7,
     &           0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &           0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &              .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &              .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &              .66,.67,.68,.69,.7/
      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bloc77
      common /tab77/ ibeg(3),iend(3),toptab(83),tmrtab(83),acctab(83)
      data ibeg /1,26,51/
      data iend /25,50,83/
      data toptab /500.,1000.,1500.,2000.,4000.,6000.,8000.,
     &               10000.,12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &               1000.,2000.,3000.,4000.,8000.,12000.,16000.,
     &               20000.,24000.,28000.,32000.,36000.,40000.,
     &               44000.,52000.,64000.,76000.,88000.,100000.,
     &               120000.,140000.,160000.,180000.,200000.,
     &               1.e29,1000.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,22000.,
     &               24000.,26000.,28000.,32000.,36000.,38000.,
     &               40000.,44000.,50000.,52000.,64000.,70000.,
     &               76000.,80000.,88000.,100000.,120000.,
     &               140000.,160000.,180000.,1.e29/
      data tmrtab/0.14,0.15,0.16,0.17,0.19,0.21,0.24,0.25,0.27,0.29,
     *0.31,0.34,0.36,0.38,0.40,0.45,0.50,0.55,0.60,0.62,0.64,0.66,0.68,
     *0.69,0.70,
     *0.14,0.15,0.16,0.17,0.19,0.22,0.25,0.28,0.32,0.36,0.39,0.42,0.45,
     *0.48,0.50,0.53,0.55,0.58,0.60,0.62,0.64,0.66,0.68,0.69,0.70,
     *0.14,0.16,0.18,0.19,0.22,0.23,0.25,0.27,0.28,0.31,0.32,0.35,0.36,
     *0.38,0.41,0.42,0.45,0.48,0.51,0.52,0.55,0.56,0.58,0.59,0.61,0.62,
     *0.63,0.64,0.66,0.67,0.68,0.69,0.70/
      data acctab/0.,70.,145.,225.,310.,690.,1110.,1590.,2090.,2630.,
     *3210.,3830.,4510.,5230.,5990.,7590.,10290.,13290.,16590.,20190.,
     *26390.,32790.,39390.,46190.,53090.,
     *0.,140.,290.,450.,620.,1380.,2260.,3260.,4380.,5660.,7100.,8660.,
     *10340.,12140.,14060.,18060.,24420.,31020.,37980.,45180.,57580.,
     *70380.,83580.,97180.,110980.,
     *0.,140.,300.,660.,1040.,1480.,1940.,2440.,2980.,3540.,4160.,4800.,
     *5500.,6220.,6980.,7800.,9480.,11280.,12240.,13260.,15340.,18640.,
     *19760.,26720.,30260.,33920.,36400.,41440.,49120.,62320.,75720.,
     *89320.,103120./
c
      end
c
      block data bloc79
      common /tab79/   ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /35,1,18/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,215400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,161300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,108300.,1.e29/
      data tmrtab   /
     1 2*0.,.14,.16,.18,.21,.24,.28,.32,.37,.43,.49,.54,.59,.64,.68,.7,
     2 2*.0,.14,.16,.18,.22,.24,.26,.31,.36,.42,.46,.54,.59,.63,.68,.70,
     3 2*0.,.14,.16,.18,.19,.21,.24,.26,.30,.34,.39,.44,.49,.55,.63,
     4 .68,.70/
      data acctab   /0.0,
     1 2*0.,294.,630.,1404.,2265.,3273.,4505.,6201.,8162.,12720.,
     2 19678.,33502.,47544.,81464.,117504.,999.e29,
     3 2*0.,294.,630.,1026.,1708.,2476.,3308.,4951.,6859.,9085.,13961.,
     4 22547.,35055.,51750.,87790.,999.e29 ,
     5 2*0.,154.,314.,692.,1072.,1555.,2059.,2605.,3565.,5367.,
     6 7434.,9766.,13392.,20982.,37677.,55697.,999.e29/
c
      end
c
      block data bl77
      common /law6077/ ibeg(3),toptab(89),tmrtab(89),acctab(90)
      data ibeg /1,28,55/
      data toptab /0.,2200.,2700.,3200.,3700.,
     &                4200.,6200.,8200.,10200.,12200.,14200.,16200.,
     &               18200.,20200.,22200.,
     &               24200.,28200.,34200.,40200.,46200.,
     &               52200.,62200.,72200.,82200.,92200.,
     &               102200,1.e29,
     &          0.,3200.,4200.,5200.,6200.,7200.,11200.,15200.,19200.,
     &               23200.,27200.,31200.,35200.,39200.,43200.,47200.,
     &               55200.,67200.,79200.,91200.,103200.,123200.,
     &               143200.,163200.,183200.,203200.,1.e29,
     &          0.,2200.,3200.,4200.,6200.,8200.,10200.,12200.,14200.,
     &                16200.,18200.,20200.,22200.,24200.,26200.,
     &               28200.,30200.,34200.,38200.,40200.,
     &               42200.,46200.,52200.,54200.,66200.,72200.,
     &               78200.,82200.,90200.,102200.,122200.,142200.,
     &               162200.,182200.,1.e29/
      data tmrtab /2*0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                .29,.31,.34,.36,.38,.4,.45,.5,
     &                .55,.6,.62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &                   .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &                  .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &                  .66,.67,.68,.69,.7/
      data acctab /0.0,
     &               2*0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &               2*0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &               2*0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bl79
      common /law6079/ ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /1,19,36/
      data toptab /0.,2300.,3400.,4400.,6500.,8500.,
     &                10800.,12900.,15000.,18200.,23500.,
     &                28800.,34100.,41500.,55300.,81800.,108300.,
     &               1.e29,
     &             0.,3400.,5500.,7600.,11900.,16000.,20200.,
     &               24600.,29900.,35200.,45800.,60000.,85600.,
     &               109400.,162400.,215400.,1.e29,
     &             0.,2300.,4400.,6500.,8700.,11800.,15000.,18200.,
     &              23500.,28800.,34100.,44700.,
     &               60600.,81800.,108300.,161300.,1.e29/
      data tmrtab /2*0.,.14,.16,.18,.19,.21,.24,.26,
     &                .30,.34,.39,.44,.49,.55,
     &                .63,.68,.7,
     &              2*0.,.14,.16,.18,.21,.24,.28,.32,.37,
     &                .43,.49,.54,.59,.64,.68,.7,
     &              2*0.,.14,.16,.18,.22,.24,.26,
     &                .31,.36,.42,.46, .54,.59,.63,.68,.7/
      data acctab /0.0,
     &               2*0.,154., 314.,692.,1072.,1555.,
     &                   2059.,2605.,3565.,5367.,7434.,
     &                   9766.,13392.,20982.,37677.,55697., 1.e29,
     &               2*0.,294.,630.,1404.,2265.,3273.,4505.,
     &                   6201.,8162.,12720.,19678.,33502.,
     &                   47544.,81464.,117504., 1.e29,
     &               2*0.,294.,630.,1026.,1708.,2476.,3308.,
     &                   4951.,6859.,9085.,13961.,22547.,35055.,
     &                  51750.,87790., 1.e29/
c
      end
c
      block data bloc82
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      data ibeg /29,1,15/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,1.e29/
      data tmrtab   /
     1 2*0.,.12,.14,.16,.19,.22,.25,.29,.33,.39,.44,.49,.50,
     2 2*0.,.12,.14,.16,.20,.22,.23,.28,.32,.38,.41,.49,.50,
     3 2*0.,.12,.14,.16,.17,.19,.22,.23,.27,.31,.35,.40,.44,.50/
      data acctab   /0.0,
     1 2*0.,252.,546.,1234.,2013.,2937.,4037.,5574.,7323.,11457.,17705.,
     2 30249.,999.e29,
     3 2*0.,252.,546.,898.,1518.,2222.,2958.,4442.,6138.,8152.,12498.,
     4 20289.,999.e29,
     5 2*0.,132.,272.,608.,948.,1385.,1847.,2330.,3194.,4837.,6692.,
     6 8812.,12068.,999.e29/
c
      end
c
      block data bloc83
      common /tab83/ ibeg(3),toptab(46),tmrtab(46),acctab(47)
      data ibeg /31,1,16/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,.999e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,999.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,999.e29/
      data tmrtab /
     1 2*0.,.11,.13,.15,.17,.19,.23,.26,.30,.35,.40,.44,.48,.5,
     2 2*0.,.11,.13,.15,.18,.19,.21,.25,.29,.34,.37,.44,.48,.50,
     3 2*0.,.11,.13,.15,.15,.17,.19,.21,.24,.28,.32,.36,.40,.45,.50/
      data acctab /0.0,
     1 2*0.,231.,504.,1149.,1846.,2644.,3656.,5034.,6624.,10334.,16014.,
     2 27278.,38702.,999.e29,
     3 2*0.,231.,504.,834.,1392.,2000.,2672.,3997.,5534.,7336.,11258.,
     4 18254.,28430.,999.e29,
     5 2*0.,121.,251.,566.,866.,1257.,1656.,2097.,2865.,4349.,6045.,
     6 7953.,10913.,17123.,999.e29/
c
      end
c
      block data bloc84
      common /tab84/ ibeg(3),toptab(49),tmrtab(49),acctab(50)
      data ibeg /33,1,17/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,1.e29/
      data tmrtab   /
     1 2*0.,.11,.12,.14,.16,.18,.22,.25,.28,.33,.38,.42,.45,
     & 0.49,0.50,
     2 2*0.,.11,.12,.14,.17,.18,.20,.24,.28,.32,.35,.42,.45,
     & 0.48,0.50,
     3 2*0.,.11,.12,.14,.15,.16,.18,.20,.23,.26,.30,.34,.38,.42,
     & 0.48,0.50/
      data acctab   /0.0,
     1 2*0.,231.,483.,1085.,1741.,2497.,3465.,4790.,6274.,9772.,15168.,
     2 25920.,36630.,62600.,1.e29,
     3 2*0.,231.,483.,791.,1318.,1894.,2534.,3806.,5290.,6986.,10696.,
     4 17374.,26914.,39634.,1.e29,
     5 2*0.,121.,241.,535.,835.,1203.,1581.,2001.,2737.,4115.,5705.,
     6 7507.,10319.,16115.,28835.,1.e29/
c
      end
c
      block data bloc87
      common /tab87/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab /
     1 0.,3000.,28000.,45000.,90000.,1.e29,
     3 0.,2500.,23000.,38000.,80000.,1.e29,
     5 0.,1800.,16800.,27000.,54000.,1.e29/
      data tmrtab /
     1 0.,.11,.15,.28,.35,.385,
     2 0.,.11,.15,.28,.35,.385,
     3 0.,.11,.15,.28,.35,.385/
      data acctab /0.0,
     1 0.,330,4080.,8840.,24590.,1.e29,
     3 0.,275,3350.,7550.,22250.,1.e29,
     5 0.,198,2448.,5304.,14754.,1.e29/
c
      end
c
      block data bloc88
      common /tab88/ ibeg(3),toptab(9),tmrtab(9),acctab(10)
      data ibeg /7,1,4/
      data toptab /
     1 0.,29750.,1.e29,
     3 0.,23900.,1.e29,
     5 0.,17850.,1.e29/
      data tmrtab /
     1 0.,.15,.28,
     2 0.,.15,.28,
     3 0.,.15,.28/
      data acctab /0.0,
     1 0.,4462.5,1.e29,
     3 0.,3585.,1.e29,
     5 0.,2677.5,1.e29/
c
      end
c
      block data bloc91
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      data ibeg /9,1,5/
      data toptab /
     1 0.,34000.,82150.,1.e29,
     2 0.,27300.,70450.,1.e29,
     3 0.,20350.,49300.,1.e29/
      data tmrtab   /
     1 0.,.15,.28,.31,
     2 0.,.15,.28,.31,
     3 0.,.15,.28,.31/
      data acctab   /0.0,
     1 0.,5100,18582,1.e29,
     2 0.,4095.,16177,1.e29,
     3 0.,3052.5,11158.5,1.e29/
c
      end
c
c     Tax table lookup Clinton 17 Feb 1993 plan
c     This table is used only for 1993, because some brackets are
c     indexed and some are not.
c
      block data bloc93
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab  /
     1 0.,36900.,89150.,140000.,250000.,1.e29,
     2 0.,29600.,76400.,127500.,250000.,1.e29,
     3 0.,22100.,53500.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
      data acctab /0.0,
     1 0.,5100.,18582.,32775.,68962.,1.e29,
     2 0.,4095.,16177.,26914.,71326.,1.e29,
     3 0.,3052.5,11158.5,19670.,74280.,1.e29/
c
      end
c
      block data bloc94
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,38000.,91850.,140000.,250000.,1.e29,
     2 0.,30500.,78700.,127500.,250000.,1.e29,
     3 0.,22750.,55100.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
c
c  tax brackets for 1997 and beyond
c
      block data bloc97
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,41200.,99600.,151750.,271050.,1.e29,
     2 0.,33050.,85350.,138200.,271050.,1.e29,
     3 0.,24650.,59750.,124650.,271050.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
c  KENTUCKY
c  State 18

c  Updated 1997

      subroutine kytax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      real lowcrd
      real tab(2,5),ch(1982:1986,2)
      data tab/3000.,2.,4000.,3.,5000.,4.,8000.,5.,1.e20,6./
c contains rates and limits for non-itemizer charitable deduction
      data ch/3*.25,2*.5,  2*50.,75.,2*1.e20/
      excli=.15*twn(data(14)-data(57),0.,450*data(7))
      fedtax=max(0.,comnew(1)-data(43)-max(0.,comnew(70)-comnew(28)))
      rt=0.
c     AGI
c ky agi becomes more like fed agi in 1990
      addit=data(75)
      subtract=data(22)
      if(law.eq.1990) subtract=subtract+comnew(1)
      if(law.le.1989) agi=comnew(2)-fedtax-xif(law.eq.1985,excli)
      if(law.ge.1990) agi=comnew(2)+addit-subtract
      if(law.ge.1984)agi=agi-comnew(79)
c fed also has $100 dividend exclusion before 1986; ky keeps after 86
      agi=agi+divexc(data,comnew,law)
      agi=agi-twn(data(12),0.,100.*data(7))
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
c ira contributions are not subject to federal limits after 1986
      if(law.ge.1987)agi=agi-max(data(29),0.)
c     DEDUCTIONS
      if (law.le.1996) then
         stded = 650.
      else
         stded = 900.
      endif
      if(law.ge.1982.and.law.le.1986) then
        char=data(58)+data(59)
        stded=stded+min(char*ch(law,1),ch(law,2))
      endif
      xitded=(comnew(24)-data(50))*comnew(26)
      if(law.le.1989)then
        child=0
        ytest=agi+fedtax
        if(ytest.le.44600.) then
          if(data(8).eq.1) then
            child=min(2400.,comnew(76))
          else if(data(8).eq.2) then
            child=min(3600.,comnew(76))
          else if(data(8).ge.3) then
            child=min(4800.,comnew(76))
          endif
          if(ytest.ge.35000.)child=max(0.,child-((ytest-35000)/2.))
        endif
        xitded=xitded+child
      endif
c fed reduces misc deducs by 2% of agi and consumer int by 35% after 86
c      what was I doing here?
c      if(law.ge.1987) then
c        xitded=xitded+data(66)+(.02*max(0.,agi))
c        xitded=xitded+data(57)*.35
c      endif
      deduc=max(stded,xitded)
c   ignore additional deduc. for separate returns w/ dep. spouse y=0.
      taxinc=max(0.,agi-deduc)
      call look(tab,taxinc,5,n,statax,1.,0.,rt)
      gcred=0.
      lowcrd=0.
c   elderly and blind get 2 credits for each condition
      count=data(7)+data(8)+(2*data(9))+(2*data(10))
      gcred=20.*count
      if(law.le.1989)credit=gcred
      if(law.ge.1984.and.law.le.1986)credit=credit+min(data(38),1500.)
      if(law.ge.1990)then
        statax=max(statax-gcred,0.)
        if(agi.le.5000.)lowcrd=statax*1.
        if(agi.gt.5000..and.agi.le.10000.)lowcrd=statax*.5
        if(agi.gt.10000..and.agi.le.15000.)lowcrd=statax*.25
        if(agi.gt.15000..and.agi.le.20000.)lowcrd=statax*.15
        if(agi.gt.20000..and.agi.le.25000.)lowcrd=statax*.05
        childcrd=comnew(53)*.2
        credit=childcrd+lowcrd
      endif
      statax=max(statax-credit,0.)
      return
      end
c     LOUISIANA
c     State 19
c     Updated through 1997
c
      subroutine latax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100),tab77(2,3)
      real tab80(2,3),tab83(2,3),stxmp(1977:1997,2),xmpd(1977:1997)
      integer txp
      data tab77/ 7500., 2.,50000., 4.,1.e20, 6./
      data tab80/10000., 2.,50000., 4.,1.e20, 6./
      data tab83/ 5500., 2.,50000., 4.,1.e20, 6./
c     Louisiana combines standard deduction and exemptions
      data stxmp/3*3500.,3*6000.,15*4500., 3*6000.,3*12000.,15*9000./
      data xmpd/3*400.,18*1000./
        rt=0.
        mst=data(2)
        nfile = int(filing(mst,1.,2.,3.,2.))
c     AGI
        if(law.le.1979) then
           agi=comnew(2)-max(0.,comnew(28))
        else
           agi=comnew(2)-max(0.,comnew(1))
        endif
        if(law.ge.1981)agi=agi-twn(data(20)+data(72),0.,6000.*data(9))
        if(law.ge.1985)agi=agi-comnew(79)
        if(law.ge.1980)agi=agi-max(0.,comnew(24)-comnew(3))
c     Exemptions
        txp=data(7)
        if(nfile.eq.3)txp=2.
        depx=(data(8)+data(9)+data(10))*xmpd(law)
        stded=stxmp(law,txp)/data(3)
        taxinc=max(0.,agi-stded)
        if(law.ge.1977.and.law.le.1979) then
           call look(tab77,taxinc,3,n,statax,1.,data(2),rt)
           statax=max(0.,statax-depx*rt)
        else if(law.ge.1980.and.law.le.1982) then
           call look(tab80,taxinc,3,n,statax,1.,data(2),rt)
           statax=max(0.,statax-depx*rt)
        else if(law.ge.1983) then
           call look(tab83,taxinc,3,n,statax,1.,data(2),rt)
           statax=max(0.,statax-depx*0.02)
        endif
c     Credits
c     credit for child education
      edcr=0.
      if(law.ge.1979.and.law.le.1985.or.law.ge.1996) then
       edcr=25.*data(8)
      endif
c     10% of federal credits given
      if(law.le.1979) then
         fedcr=0.
      else
         fedcr=.1*comnew(58)
      endif
      if(law.ge.1986)fedcr=min(fedcr,25.)
c     credits for blindness and other disabilties
      bcr=data(10)*100.
c     credits can not exceed tax amounts
      statax=max(statax-fedcr-edcr-bcr,0.)
1     format(1x,10f8.0)
      return
      end
c  MAINE
c  State 20
c
c  Updated through 1998
      subroutine metax(data,comnew,statax,law)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      integer txp
      real data(255), comnew(255), std(7)
      real xmp(1977:1998), hylim(1977:1994,2), child(1977:1998)
c     real yindx(3), fed(7), aif(1977:1993)
      real tabs77(2,8), tabm77(2,8)
      real tabs78(2,8), tabm78(2,8), tabh78(2,8)
      real tabs79(2,8), tabm79(2,8), tabh79(2,8)
      real tabs83(2,8), tabm83(2,8), tabh83(2,8)
      real tabs84(2,8), tabm84(2,8), tabh84(2,8)
      real tabs85(2,8), tabm85(2,8), tabh85(2,8)
      real tabs86(2,8), tabm86(2,8), tabh86(2,8)
      real tabs87(2,8), tabm87(2,8), tabh87(2,8)
      real tabm88(2,4), tabs88(2,4), tabh88(2,4)
      real tabm89(2,4), tabs89(2,4), tabh89(2,4)
      real tabm91(2,5), tabs91(2,5), tabh91(2,5)
      real tabm93(2,4), tabs93(2,4), tabh93(2,4)
      real mxmp(2,3), sxmp(2,3), hxmp(2,3), add(1991:1998,2)
c
      data add/ 650., 2*700., 2*750., 2* 800.,  850.,
     &          820., 2*900., 2*950., 2*1000., 1050./
c 1977 year
      data tabs77/     2000., 1.,  4000., 2.,  6000., 4., 8000., 6.,
     &  10000., 7., 15000., 8., 25000., 9.,  1.e20, 10. /
      data tabm77/     4000., 1.,  8000., 2., 12000., 4.,16000., 6.,
     &  20000., 7., 30000., 8., 50000., 9., 1.e20, 10. /
c 1978 year
      data tabs78/     2000., 1.,  4000., 2.,  6000., 3.5, 8000., 6.,
     &  10000., 7., 15000., 8., 25000., 9.1,  1.e20, 10. /
      data tabm78/     4000., 1.,  8000., 2., 12000., 3.5,16000., 6.,
     &  20000., 7., 30000., 8., 50000., 9.1, 1.e20, 10. /
      data tabh78/     3000., 1.,  6000., 2.,  9000., 3.5,12000., 6.,
     &  15000., 7., 22500., 8., 37500., 9.1, 1.e20, 10. /
c 1979-1982 years
      data tabs79/     2000., 1.,  4000., 2.,  6000., 3., 8000., 6.,
     &  10000., 7., 15000., 8., 25000., 9.2,  1.e20, 10. /
      data tabm79/     4000., 1.,  8000., 2., 12000., 3.,16000., 6.,
     &  20000., 7., 30000., 8., 50000., 9.2, 1.e20, 10. /
      data tabh79/     3000., 1.,  6000., 2.,  9000., 3.,12000., 6.,
     &  15000., 7., 22500., 8., 37500., 9.2, 1.e20, 10. /
c 1983 year
      data tabs83/    2000., 1.  ,  4000., 2.,  6000., 3., 8000., 5.85,
     & 10000., 6.85, 15000., 7.96, 25000.,9.16,   1.e20, 10. /
      data tabm83/    4000., 1.  ,  8000., 2., 12000.,2.95,16000., 5.8,
     &  20000., 6.9, 30000., 7.96, 50000., 9.15, 1.e20, 10. /
      data tabh83/    3000., 1.  ,  6000., 2.,  9000., 3.,12000., 5.75,
     & 15000., 6.95, 22500., 7.96, 37500., 9.3, 1.e20, 10. /
c 1984 year
      data tabs84/    2000., 1.  ,  4000., 2., 6000., 2.95, 8000., 5.75,
     & 10000., 6.85, 15000., 7.92, 25000.,9.14,   1.e20, 10. /
      data tabm84/  4000., 1., 8000., 1.975, 12000.,2.925,16000., 5.65,
     &  20000., 6.825, 30000., 7.92, 50000., 9.1, 1.e20, 10. /
      data tabh84/    3000., 1.,6000., 1.9,  9000., 2.96,12000., 5.64,
     & 15000., 6.85, 22500., 7.9, 37500., 9.15, 1.e20, 10. /
c 1985 year
      data tabs85/    2000., 1.  ,  4000., 2., 6000., 2.9, 8000., 5.6,
     & 10000., 6.75, 15000., 7.88, 25000.,9.1,   1.e20, 10. /
      data tabm85/  4000., 1., 8000., 1.95, 12000.,2.875,16000., 5.5,
     &  20000., 6.75, 30000., 7.88, 50000., 9.075, 1.e20, 10. /
      data tabh85/    3000., 1.,6000., 1.93,  9000., 2.9,12000., 5.43,
     & 15000., 6.77, 22500., 7.88, 37500., 9.1, 1.e20, 10. /
c 1986 year
      data tabs86/    2000., 1.  ,  4000., 2., 6000., 2.85, 8000., 5.45,
     & 10000., 6.7, 15000., 7.84, 25000.,9.08,   1.e20, 10. /
      data tabm86/  4000., 1., 8000., 1.925, 12000.,2.85,16000., 5.35,
     &  20000., 6.675, 30000., 7.85, 50000., 9.045, 1.e20, 10. /
      data tabh86/    3000., 1.,6000., 1.93,  9000., 2.87,12000., 5.33,
     & 15000., 6.7, 22500., 7.85, 37500., 9.06, 1.e20, 10. /
c 1987 year
      data tabs87/    2000., 1.  ,  4000., 2., 6000., 2.8, 8000., 5.3,
     & 10000., 6.65, 15000., 7.82, 25000.,9.05,   1.e20, 10. /
      data tabm87/  4000., 1., 8000., 1.9, 12000.,2.825,16000., 5.2,
     &  20000., 6.625, 30000., 7.82, 50000., 9.02, 1.e20, 10. /
      data tabh87/    3000., 1.,6000., 1.93,  9000., 2.83,12000., 5.23,
     & 15000., 6.63, 22500., 7.83, 37500., 9.01, 1.e20, 10. /
c 1988 year
      data tabm88/  13000., 2., 20000., 4., 30000., 6., 1.e20, 8./
      data tabs88/   6000., 2., 10000., 4., 16250., 6., 1.e20, 8./
      data tabh88/  10000., 2., 15150., 4., 22000., 6., 1.e20, 8./
c 1989-1990 years
      data tabm89/   8000., 2., 16000., 4.5, 32000., 7., 1.e20, 8.5/
      data tabs89/   4000., 2.,  8000., 4.5, 16000., 7., 1.e20, 8.5/
      data tabh89/   6000., 2., 12000., 4.5, 24000., 7., 1.e20, 8.5/
c 1991-1992 years
      data tabm91/   8250., 2.1, 16500., 4.725, 33000., 7.35,
     &             75000.,  8.925,  1.e20,  9.89/
      data tabs91/   4150., 2.1,  8250., 4.725, 16500., 7.35,
     &             37500., 8.925,   1.e20, 9.89/
      data tabh91/   6200., 2.1, 12400., 4.725, 24750., 7.35,
     &             56250., 8.925,   1.e20, 9.89/
c 1993 and on years
      data tabm93/ 8250., 2., 16500., 4.5, 33000., 7., 1.e20, 8.5/
      data tabs93/ 4150., 2., 8250., 4.5, 16500., 7., 1.e20, 8.5/
      data tabh93/ 6200., 2., 12400., 4.5, 24750., 7., 1.e20,8.5/
c
      data mxmp/ 40000., 55., 50000., 65., 1.e20, 30./
      data sxmp/ 20000., 55., 25000., 65., 1.e20, 30./
      data hxmp/ 30000., 55., 37500., 65., 1.e20, 30./
      data std/60., 100., 50., 88., 100., 50., 88./
      data xmp / 1000.,1200.,9*1000.,0.,4*2000.,4*2100.,2150.,2400./
c
c     *** missing values for 85, 86 and 89: guessed
      data hylim/4500., 3*5000., 5600., 3*6200.,3*7400.,7*0.,
     &           5000., 3*6000., 6700., 3*7400.,3*9200.,7*0./
      data child/ 9*.15, .16, .20, 11*.25/
c zero bracket amount for itemized deductions; 1988 law
      rt=0.
c      AGI
      agi=comnew(2)
      if(law.ge.1979)agi=agi-data(22)
      if(law.ge.1981)agi=agi-xjobs(data,law)
c fed and maine have different div and int exclusions in 1981
      if(law.eq.1981) then
        agi=agi+divexc(data,comnew,law)
        agi=agi-min(data(12),100.*data(7))
      endif
      if(law.ge.1984)agi=agi-comnew(79)
c     Standard Deductions and Exemptions
      mst=int(data(2))
      sep=data(3)
      if(law.le.1982) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         stded=twn(.16*agi,1700.,2400.)
        else
         stded=twn(.16*agi,2100./sep,2800./sep)
        endif
      else if(law.ge.1983.and.law.le.1987) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         stded=twn(.16*agi,1700.,2500.)
        else if(mst.eq.2.or.mst.eq.5) then
         stded=twn(.16*agi,2100.,2900.)
        elseif(mst.eq.3.or.mst.eq.6) then
         stded=twn(.16*agi,1100.,1400.)
        endif
      else if(law.eq.1988) then
c in 1988, the standard deduction becomes a credit
        stded=0.
      else
        stded=comnew(3)
      endif
c  no income taxes from ANY jurisdiction are allowed as itemized deds
c  eventually decided not to subtract data(55)
c     Itemized Deductions
      if(law.le.1988) then
         xitded=comnew(24)-data(50)
c  since everyone takes the standard credit, must subtract
c  standard deduc from itemized deducs in 1988
         if(law.eq.1988) xitded=max(0.,xitded- comnew(3))
      else
         xitded=max(0.,(comnew(24)-data(50))*comnew(26))
      endif
      if(law.ge.1991) then
         mst=data(2)
         if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
            stded=stded + add(law,2)*(data(9)+data(10))
         else
            stded=stded + add(law,1)*(data(9)+data(10))
         endif
      endif
      deduc=max(stded,xitded)
c     Exemptions
c  exemptions are a credit in 1988; xmp(law)=0.
      exemp=comnew(68)*xmp(law)+xif(law.ge.1987,((data(9)+data(10))
     &    *xmp(law)))
      taxinc = max(0.,agi - deduc - exemp)
c
c before 1978, heads of household are taxed at the single rate
      if(law.le.1977) then
        if(mst.eq.2.or.mst.eq.5) then
          call look(tabm77,taxinc,8,n,statax,1.,0.,rt)
        else
          call look(tabs77,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1978) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs78,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh78,taxinc,8,n,statax,1.,0.,rt)
        else
          call look(tabm78,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1979.and.law.le.1982) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs79,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh79,taxinc,8,n,statax,1.,0.,rt)
        else
          call look(tabm79,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1983) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs83,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh83,taxinc,8,n,statax,1.,0.,rt)
        else
           call look(tabm83,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1984) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs84,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh84,taxinc,8,n,statax,1.,0.,rt)
        else
           call look(tabm84,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1985) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs85,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh85,taxinc,8,n,statax,1.,0.,rt)
        else
           call look(tabm85,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1986) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs86,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh86,taxinc,8,n,statax,1.,0.,rt)
        else
           call look(tabm86,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1987) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs87,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh87,taxinc,8,n,statax,1.,0.,rt)
        else
           call look(tabm87,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1988) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs88,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh88,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm88,taxinc,4,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1989.and.law.le.1990) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs89,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh89,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm89,taxinc,4,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1991.and.law.le.1992) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs91,taxinc,5,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh91,taxinc,5,n,statax,1.,0.,rt)
        else
          call look(tabm91,taxinc,5,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1993) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs93,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh93,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm93,taxinc,4,n,statax,1.,0.,rt)
        endif
      endif
c Low-Income Tax Credit for 1997 and on--------------
      if(law.ge.1997.and.taxinc.le.2000.) statax=0.
c ---------------------------------------------------
c     Extra Tax
      if(comnew(70).ge.1) then
        if(law.le.1985) then
          txm=.15*max(0.,comnew(70)-comnew(28))
        else if (law.ge.1986.and.law.le.1990) then
          txm=.03*comnew(69)
        else if (law.ge.1991) then
          txm=.27*max(0.,comnew(70)-comnew(28))
        endif
      else
        txm=0.
      endif
      iratax=0.
      if(law.ge.1986)iratax=.15*data(42)
      statax=statax+txm+iratax
c     not required to file me return, if not required to file fed
c     if(comnew(29).le.0)statax=0.
c  Credits
c  Credit for elderly
      eldcr=0.
      if(law.ge.1978)eldcr=.2*comnew(54)
c  Energy System Credit
      encred=0.
      if(law.ge.1979.and.law.le.1988)encred=min(data(38)*1.3,100.)
c Child Care Credit
      chcr=child(law)*comnew(53)
      credit=eldcr+chcr+encred
c Property tax credit
      txp=twn(data(7),1.,2.)
      pcred=0.
      ptax=max(data(51),.25*rent)
      qual=0.
      if(data(25).gt.0)qual=1.
      if(law.le.1987) then
        if(hy.le.hylim(law,txp)) then
          if(law.eq.1977) then
            pcred=twn(ptax-.1*max(0.,hy-3000.),0.,400.)
            pcred=pcred*twn(data(9),0.,1.)
          else if(law.ge.1978.and.law.le.1987) then
            pcred=twn(ptax,0.,400.)
            pcred=pcred*twn(data(9)+data(10)+qual,0.,1.)
          endif
        endif
      else if(law.eq.1988) then
        if(data(9)+data(10).gt.0) then
          if(txp.eq.1) then
            if(hy.le.6800)pcred=min(400.,ptax)
            if(hy.gt.6800.and.hy.le.7000)pcred=min(300.,.75*ptax)
            if(hy.gt.7000.and.hy.le.7200)pcred=min(200.,.50*ptax)
            if(hy.gt.7200.and.hy.le.7400)pcred=min(100.,.25*ptax)
          else if(txp.eq.2) then
            if(hy.le.8100)pcred=min(400.,ptax)
            if(hy.gt.8100.and.hy.le.8500)pcred=min(300.,.75*ptax)
            if(hy.gt.8500.and.hy.le.8800)pcred=min(200.,.50*ptax)
            if(hy.gt.8800.and.hy.le.9200)pcred=min(100.,.25*ptax)
          endif
        endif
c          there is a table for people with hy.lt.28000
      else if(law.ge.1989) then
        pcred=0.
      endif
      pcred=pcred*twn(data(9)+data(10),0.,1.)
      if(law.eq.1987)credit=credit+(data(7)+data(8)+data(9)+data(10))*9.
      if(law.eq.1978) then
        credit=credit+max(0.,min(rent,32.),min(64.,data(51)))
      endif
c standard deduction for 1988
      if(law.eq.1988) then
        credit=credit+twn(.02*comnew(37),10.,std(mst))
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          credit=credit+tablk(sxmp,3,agi,data)
        else if(mst.eq.4.or.mst.eq.7) then
          credit=credit+tablk(hxmp,3,agi,data)
        else
          credit=credit+tablk(mxmp,3,agi,data)
        endif
      endif
      statax=max(0.,statax-credit)
c     new accounting for refundable property tax credit
      statax=max(0.,statax-pcred)
      return
      end
c
c   MARYLAND
c   State 21
c
c   Updated through 1997
      subroutine mdtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(255),comnew(255)
      real aif92(1991:1997),tabm92(2,5),tabs92(2,5)
      real tab(2,4),pex(1977:1997)
      real xmp(1977:1997)
      data tabm92/1000.,2.,2000.,3.,3000.,4.,150000.,5.,1.e20,6./
      data tabs92/1000.,2.,2000.,3.,3000.,4.,100000.,5.,1.e20,6./
      data tab / 1000., 2., 2000., 3., 3000., 4., 1.e20,5. /
      data aif92/1., 1.05, 1.0845, 1.118,1.147,1.1795,1.212/
c pnsion exclusion
      data pex/ 3200., 5200., 5700., 6400., 7400., 8700.,
     &        3*8500., 8600., 9100., 9500.,  10100.,10800.,11800.,
     &         12300.,13100.,13600.,13800.,  14400.,15000./
      data xmp/10*800., 2*1000., 2*1100.,7*1200./
      txp = data(7)
      rt = 0.
      chnum = data(8)
      if(chnum.gt.2.) chnum = 2.
c     AGI
      agi = comnew(2)+.5*max(comnew(36)-10000.*txp,0.)-data(22)
      agi = agi-twn(data(20)+data(72),0.,pex(law)*data(9))
      if(law.le.1986)agi = agi+divexc(data,comnew,law)
      if(law.ge.1978)agi = agi-max(2400.*chnum,data(64))
      if(law.eq.1980)agi = agi-twn(data(14),0.,200.*data(7))
      if(law.ge.1980.and.law.le.1986)agi=agi-min(comnew(25),50*data(7))
c 2earner deduction
      if(law.ge.1982.and.law.le.1986)agi = agi+comnew(32)
      if(law.ge.1992.and.(data(2).eq.2.or.data(2).eq.3)) then
        if(law.le.1994)then
          if(comnew(2).le.150000.) twoearn = 1200.
          if(comnew(2).gt.150000.) twoearn = 1000.
        else if(law.ge.1995) then
          twoearn = 1200.
        endif
        agi = agi-twoearn
      endif
      if(law.ge.1984) agi = agi-xjobs(data,law)
c     1985 is correct; not 1984:comptroller ask some to withhold until law
c          is passed on ssagi & whether or not taxable
      if(law.ge.1985)agi = agi-comnew(79)
c capital gains stuff:discontinued in 1992
      if(law.ge.1987.and.law.le.1990)agi = agi-(.4*comnew(5))
      if(law.eq.1991)then
        if(data(2).eq.2)astep = min(.3*comnew(5),15000.)
        if(data(2).ne.2)astep = min(.3*comnew(5),7500.)
        if(data(2).eq.2)bstep =max((comnew(2)-comnew(5))-100000.,0.)*.5
        if(data(2).ne.2)bstep = max((comnew(2)-comnew(5))-50000.,0.)*.5
        capded = max(astep-bstep,0.)
        agi = agi-capded
      endif
c Standard Deduction
      sep = data(3)
      mst = int(data(2))
      if(law.le.1978) then
        stded = min(txp*500.,.1*max(0.,agi))
      else if(law.ge.1979.and.law.le.1986) then
        stded = min(txp*1500.,.13*max(0.,agi))
      else if(law.ge.1987.and.law.le.1989) then
        stded = twn(.15*agi,txp*1000.,txp*2000.)
        stded = stded+(data(9)+data(10))*800.
      else if(law.ge.1990) then
        stded = twn(.15*agi,txp*1500.,txp*2000.)
      endif
c Itemized Deductions
      tx = data(50)
      if(law.ge.1993) then
        xline4 = max(0.,data(49)-.075*comnew(2))
        xline8 = data(50)+data(51)+data(46)
        xline11 = data(53)
        xline12 = data(56)+data(53)+data(57)
        xline16 = data(58)+data(59)+data(60)
        xline17 = data(61)
        xline18 = data(26)
        xline24 = max(data(27)+data(63)-.02*comnew(2),0.)
        xline25 = data(66)
        xtot = xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff = xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2 = comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst = min(.8*xdiff,.03*xdiff2)
            xline26 = xtot-xconst
            xprop = (xdiff-(xtot-xline26))/xdiff
            tx = xprop*data(50)
          endif
        endif
      endif
      xitded = comnew(24)-tx
      if(law.le.1986) then
        if(comnew(26).eq.0.) xitded = min(xitded,comnew(3))
      else if(law.ge.1987) then
        xitded = xitded*comnew(26)
      endif
      deduc = max(xitded,stded)
c Tax Calculation
      if(law.le.1989)exemp = comnew(68)*xmp(law)
      if(law.ge.1990)then
        blage = data(9)+data(10)
        exemp = (blage*1000.)+((comnew(68)-blage)*xmp(law))
      endif
      taxinc = max(0.,agi-deduc-exemp)
      if(law.le.1991) then
        call look(tab,taxinc,4,n,statax,1.,0.,rt)
      else
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs92,taxinc,5,n,statax,1.,0.,rt)
        else
          call look(tabm92,taxinc,5,n,statax,1.,0.,rt)
        endif
      endif
c Credits
      ecred = 0.
      if(law.ge.1987)ecred = .5*comnew(59)
      credit = ecred
      statax = max(0.,statax-credit)
      return
      end
c  MASSACHUSETTS
c  State 22
c  Updated through 1997
      subroutine matax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(255), comnew(255)
      integer mst
      real blind, bus, ch, fica, rnt, scred, s, ntscr
      dimension xmps(1977:1997),xmplim(1977:1997),surtax(1977:1997)
      dimension sec(1977:1997),xmpd(1977:1997), xmpo(1977:1997)
      dimension gnx(1977:1997),sslim(1977:1997)
      dimension nts(1977:1997,2), tab89(1977:1997)
      dimension licrh(1995:1997), licrm(1995:1997),add(1995:1997)
      dimension txph(1995:1997)
      data txph/3400.,4520.,4065./
      data licrh/19250.,21210.,20414./
      data add/1000.,1330.,1195./
      data licrm/21000.,23536.,22505./
      data xmps/5*2000.,14*2200.,2925.,2630./
      data xmpd/600., 9*700.,11*1000./
      data xmpo/600., 20*700./
      data sec/600.,700.,3*800.,5*1000.,11*0./
      data xmplim/4400., 4500., 3*4600., 4800., 13*4400.,5850.,5260./
      data surtax/9*1.075,12*1./
      data gnx/3*0., .2, .4, .6, 15*.5/
      data sslim/5*1.e20, 2170.8, 15*2000./
      data nts/ 7*3000., 3600., 4400.,  6000., 11*8000.,
     &          7*5000., 6100., 7200., 10000., 8*12000.,11000.
     &          ,12120.,11665./
      data tab89/ 12*.05, .05375,.0595,.0625,6*.0595/
c   condition for receiving extra exemptions
      mst = int(data(2))
      blind=0.
      bus=0.
      ch=0.
      fica=0.
      ntscr=0.
      rnt=0.
      scred=0.
      s=0.
      txcr=0.
      x=0.
      rt=0.
c   AGI
      if(law.le.1984.and.data(2).eq.2)x=1.
      if(law.ge.1985.and.data(2).ne.3.or.data(2).ne.6)x=1.
c   calculate A INCOME; taxed at 10%; after 1990 taxed at 12%
      if(law.le.1996) then
        cg=0.
c   calculc cap gain using massachusetts exclusion,limit loss carryforward
        cfd=0.
        ccg=data(67)+data(69)
c   carryovers already included in gains figures
        if(law.le.1982)cg=data(70)-max(data(70)*gnx(law),0.)
     &   +data(68)+ccg
        if(law.ge.1983)cg=data(70)+data(68)
     &    -max((data(70)+data(68))*gnx(law),0.)+ccg
        if(ccg.le.cg) then
          cg=cg-ccg
          cfd=0.
        else if(ccg.gt.cg) then
          cfd=min(1000.,ccg-cg)
          cg=max(0.,cg-ccg)
        endif
        ainc=cg + max(0.,data(14)+data(12)-cfd)
       else
        ainc= data(12) + data(14) + max(0.,data(68))
       endif
       if(law.eq.1997) ainc = data(12) + data(14)
c  calculate B INCOME; taxed at approximately 5%
c  uses federal agi definitions (w/adjustments) from previous years
c
      b1inc=data(11)+data(17)
      b2inc=data(72)+data(24)+data(23)
      if(law.eq.1977) then
        b1inc=b1inc+(comnew(8)-data(72))
        edical=comnew(20)
      else if(law.ge.1978.and.law.le.1982) then
c        jlaw=1979
c        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        if(law.eq.1982)b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.ge.1983.and.law.le.1985) then
c        jlaw=1983
c        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.eq.1986.or.law.eq.1987) then
c        jlaw=1985
c        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.ge.1988.and.law.le.1989) then
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.ge.1990) then
        binc = b1inc+b2inc+ (comnew(8)-data(72))+ comnew(78)
        edical=comnew(20)
      endif
      comnew(69)=0.
c     Deductions
      fica=min(socsec(data,law),sslim(law))
c     assumes dependents are less than 12 years old
      if(data(8).gt.0.and.law.le.1996) ch=600.
      if(data(8).gt.0.and.law.ge.1997) ch=1200.
      if(law.eq.1982)ch=min(ch,2000.*data(8))
      if(law.eq.1981)rnt=rent*.5
      if(law.ge.1982) rnt=min(rent*.5,2500.)
      if(law.eq.1997.and.data(3).eq.2) rnt=min(rent*.5,1250.)
c     provision actually starts earlier;TAXSIM var does not until 1982
      if(law.ge.1982)bus=data(27)
c      if(law.eq.1997) then
c        rnt  = 0.
c        fica = 0.
c        ch   = 0.
c      endif
      bded=fica+ch+rnt+bus+data(26)+data(30)+data(62)
      if (law.le.1989) then
          agi=ainc+b1inc+b2inc
      else
          agi=ainc + binc
      endif
      if(law.eq.1997) agi=agi+0.5*max(0.,data(68)+data(70))
c     Exemptions
      txp=xmps(law)/data(3)
      if(data(2).eq.2) then
        if(law.le.1986) then
          spy=min(data(85),data(86))
          txp=txp+(spy+sec(law))
          txp=min(txp,xmplim(law))
        else
          txp=min(data(7)*xmps(law),xmplim(law))
        endif
      endif
      if(law.ge.1995) then
         if(mst.eq.4.or.mst.eq.7) txp=txph(law)
      endif
      edical=edical*x
      blind=data(10)*2200.
      exemp=(data(8)*xmpd(law))+(data(9)*xmpo(law))+txp+edical+blind
      binc=b1inc+b2inc
      if(law.ne.1989) taxbinc= max(0.,binc-bded-exemp)
c     SPECIFIC ORDER in which deductions/exemptions must be taken
      if(law.eq.1989) then
       loss1=0.
       loss2=0.
       if(b1inc.lt.0.)loss1=b1inc
       if(b2inc.lt.0.)loss2=b2inc
       if(law.le.1988) then
         binc=max(0.,binc-bded)
         xtra=max(0.,exemp-binc)
         binc=max(0.,binc-exemp)
c  special conditions for exemps against 10% income
         ainc=max(0.,ainc-(x*xtra))
       else if(law.eq.1989) then
c  calculate 5.375% taxable income
         b1inc=max(0.,b1inc+loss2)
         xded=max(0.,min(bded,bded-b1inc))
         b1inc=max(0.,b1inc-bded)
         xex=max(0.,exemp-b1inc)
         b1inc=max(0.,b1inc-exemp)
c  calculate 5% taxable income
         b2inc=max(0.,b2inc+loss1)
         b2inc=max(0.,b2inc-xded)
         xex2=max(0.,xex-b2inc)
         b2inc=max(0.,b2inc-xex)
c  'x' is  marital status binary variable
         ainc=max(0.,ainc-(x*xex2))
       endif
      else
        bagi = binc - bded
        if(bagi.lt.exemp.and.data(3).eq.1) then
           exded = exemp - bagi
           ainc=max(0.,ainc-exded)
        endif
      endif
      taxinc=taxbinc+ainc
      if(law.ne.1989) then
        statxb=tab89(law)*taxbinc
      else
        statxb=.05*b2inc+tab89(law)*max(0.,(b1inc-bded-exemp))
      endif
      rt=tab89(law)
      if(law.le.1989)statxa=.10*ainc
      if(law.ge.1990)statxa=.12*ainc
      if(law.ne.1984) then
        pretax=(statxa+statxb) * surtax(law)
      else
        if(binc.gt.60000.) statxb = surtax(law)*statxb
        if(ainc.gt.60000.) statxa = surtax(law)*statxa
        pretax = statxa + statxb
      endif
c ------ tax on long term capital gains 4% in 1997 -----
      if(law.eq.1997.and.data(70).ne.0.)
     &    pretax = pretax + max(0.,.04*data(70))
c ------------------------------------------------------
c     only single and joint filers can receive credits
c     for 1995 and on only single, joint and head of household
c     can receive credits: No Tax Status or Limited Income Credit
      if ( law.le.1994.and.law.ge.1984) then
        if(mst.eq.1) then
          s=1.
        else if(mst.eq.2) then
          s=2.
        endif
      elseif(law.ge.1995) then
        if(mst.eq.1) then
          s=1.
        elseif(mst.eq.2.or.mst.eq.7.or.mst.eq.4) then
          s=2.
        endif
      endif
c     no tax status determination and sales tax credit
      if(law.ge.1984.and.law.le.1994) then
       if(s.eq.1.) then
        if(agi.le.nts(law,1)) then
          ntscr=pretax
        else if((agi.le.14000..and.agi.gt.nts(law,1)).and.
     &    (pretax.ge..1*(agi-nts(law,1))))  then
          txcr=max(pretax-((agi-nts(law,1))*.1),0.)
        endif
       else if(s.eq.2.) then
        if(agi.le.nts(law,2)) then
          ntscr=pretax
        else if((agi.le.21000..and.agi.gt.nts(law,2)).and.
     &     (pretax.ge..1*(agi-nts(law,2)))) then
           txcr=max(pretax-((agi-nts(law,2))*.1),0.)
        endif
       endif
      else if(law.ge.1995) then
       if(s.eq.1) then
          if(agi.le.nts(law,1))then
             ntscr=pretax
          else if((agi.gt.nts(law,1).and.agi.le.14000.).and.
     &       (pretax.ge..1*(agi-nts(law,1)))) then
             txcr=pretax - .1*(agi - nts(law,1))
          endif
       else if(s.eq.2.) then
          numdep = data(8)
          if(mst.eq.7.or.mst.eq.4) then
            ntsr  = nts  (law,2)
            licrr = licrh(law)
          elseif (mst.eq.2) then
            ntsr  = nts  (law,2) + add(law)
            licrr = licrm(law)
          endif
          if (agi.le.ntsr + numdep * 1000.) then
             ntscr = pretax
          else if(agi.gt.ntsr.and.
     &       agi.le.(licrr + numdep * 1750.).and.
     &       pretax.gt..1*(agi-ntsr - numdep * 1000.)) then
             txcr=pretax-0.1*(agi-ntsr-1000.*numdep)
          endif
       endif
      else
         scred=(8.*data(7))+(4.*data(8))
      endif
c   tax can not reduce income below a certain point
c     Credits
      credit=ntscr + txcr + scred + min(data(38),1000.)
      statax=max(0.,pretax-credit)
      return
      end
c  MICHIGAN
c  State 23
c
c  Updated through 1998
      subroutine mitax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(100),comnew(100)
      dimension proptb(2,5),fuelcr1(6),rate(1977:1998),cin(1977:1984)
      dimension xmp(1977:1998,2),pallow(1977:1998),fuelcr2(6,1985:1998)
      dimension cin2(1985:1998)
      data rate/5*.046,.051,.0635,.0585,.0533,8*.046,.0447,
     &          4*.044/
      data xmp/10*1500.,1600.,1800.,2000.,5*2100.,2*2400.,2500.,2800.,
     &         10*0.,1400.,1200.,1000.,9*900./
      data pallow/5*1.e20, 65000., 68500., 70950., 14*73650./
      data proptb / 3000., 0., 4000.,.01,5000.,.02,6000.,.03,
     &  1.e20,.035/
      data fuelcr1 / 200., 240., 280., 310., 340., 370. /
      data fuelcr2/ 272., 326., 379., 421., 480., 550.,
     &              272., 326., 379., 425., 497., 570.,
     &              272., 326., 379., 433., 506., 579.,
     &              272., 326., 379., 450., 525., 601.,
     &              272., 326., 389., 467., 546., 624.,
     &              272., 326., 408., 490., 573., 655.,
     &              272., 326., 408., 490., 573., 655.,
     &              272., 355., 447., 539., 630., 722.,
     &              272., 365., 459., 554., 649., 743.,
     &              285., 380., 476., 571., 667., 762.,
     &              285., 380., 476., 571., 667., 762.,
     &              285., 380., 476., 571., 667., 762.,
     &              305., 410., 515., 619., 724., 829.,
     &              312., 420., 528., 635., 743., 851./
c     inflation factor for fuel credit; uneven in later years
      data cin/0.,2*1.,1.13,1.16,1.27,2*1.36 /
c     alternate inflation factor for some backets, fuel credit
      data cin2/70.,73.,74.,76.,79.,83.,86.,92.,95.,96.,99.,102.,105.,
     &         108./
      mstat=data(2)
      nfile = int(filing(mstat,1.,2.,3.,2.))
      rt=rate(law)
c     AGI
      agi=comnew(2)+min(data(65),data(7)*50.)
      if(nfile.ne.2)then
        agi=agi-min(data(20)+data(72),7500.)
      else if(nfile.eq.2) then
        agi=agi-min(((data(20)+data(72))/data(3)),10000.)
      endif
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.ge.1987)agi=agi-data(22)
c     Exemptions
      num=data(7)+data(8)+data(9)+data(10)
      old=data(9)+data(10)
      if(law.lt.1987) then
        exemp=num*xmp(law,1)
      else if(law.ge.1987) then
c     extra exemption for the unemployed
        ump=0.
        if(data(82).ge.comnew(2)*.5)ump=1.
        exemp=((num-old)*xmp(law,1))+((old+ump)*xmp(law,2))
      endif
c  Computation of Taxable Income and Tax
      taxinc=max(agi-exemp,0.)
      regtax=rate(law)*taxinc
c  Credits
c  solar energy credit
      solar=0.
      if(law.ge.1979)solar=data(38)
c  regular property tax
      ptax=0.
      pcred=0.
      all=0.
      all=pallow(law)
      if(hy.le.all+9000.) then
        ptax=data(51)+xif(law.le.1993,.17*rent)+xif(law.ge.1994,.2*rent)
        if(old.eq.0) then
          pcred=min(1200.,max(.6*(ptax-.035*hy),0.))
        else if(data(9).gt.0.and.data(10).eq.0.) then
c         special old age property tax credit
c           assume state equalized value of homestead less than r3500.
          if(law.lt.1980) then
            pcred=ptax
          else if(law.ge.1980) then
            pcred=max(ptax-tablki(proptb,5,hy,data)*hy,0.)
          endif
        else if(data(10).gt.0) then
c special blind or veteran's property tax credit
          pcred=ptax
        endif
c reduction of credit for hy over a certain amount
        if(hy.gt.all) then
          over=(max(hy-all,0.))/1000.
          deg=over+1.
          credit=max(0.,(pcred-(.1*pcred*deg)))
        endif
        pcred=min(pcred,1200.)
      endif
c fuel credit
       fuel=0.
       nexemp=0.
       xemp=0.
       nexemp=min(data(7)+data(8)+data(9)+data(10),6.)
       xemp=max(0.,data(7)+data(8)+data(9)+data(10) - 6.)
       if(law.le.1984) then
         fuel=max(0.,(fuelcr1(nexemp)*cin(law))-.035*hy)
       else if(law.ge.1985) then
c fuel credits are unevenly adjusted after 1985
         fc=fuelcr2(nexemp,law)+xemp*cin2(law)
         fuel=max(0.,(fc-.035*hy))
       endif
       credit=solar+fuel+pcred
c changed for new accounting of refundable credits; solar was the
c only regularly non-refundable credit
       statax=max(0.,regtax-credit)
50     continue
       return
       end
c  MINNESOTA
c  State 24
c
c  Updated through 1998
      subroutine mntax(data,comnew,statax,law)
      real data(255),comnew(255)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      integer deps
      real p1r(2,24),aif2(1993:1998)
      real p1o(2,21),p1(2,17),p2(2,15),p3(2,5),p2o(2,9)
      real cred(1977:1986),plmax(1977:1986),hcred,cded(1977:1998)
      real stnd(1988:1998,5)
      real maxcla2
      real stdaif(1977:1986), cmax(1977:1998,2), seless(1977:1998)
      real pnsion (1977:1986,2),semax(1977:1998)
      real eld(4,3),ylow(6,4),cymax(1977:1998,2)
      data stnd/3000.,3100.,3250.,3400.,3600.,3700.,3800.,3900.,
     &          4000.,4150.,4250.,
     &          5000.,5200.,5450.,5700.,6000.,6200.,6350.,6550.,
     &          6700.,6900.,7100.,
     &          4400.,4550.,4750.,5000.,5250.,5450.,5600.,5750.,
     &          5900.,6050.,6250.,
     &          2*750.,800.,850.,2*900.,2*950.,2*1000.,1050.,
     &          2*600.,2*650.,2*700.,2*750.,2*800.,850./
      data ylow  /4400.,5200.,6000.,6700.,  7300., 7800.,
     &            4800.,5800.,6900.,7800.,  8400., 8900.,
     &            5500.,7000.,8000.,8900.,  9600.,10000.,
     &            5800.,7400.,8800.,10000.,10500.,11000./
      data pnsion/0.,  7200., 10000., 7*11000.,
     &                    0., 13000., 8*17000./
      data eld/35000., 32000., 28000., 17500.,
     &         10000., 10000.,  8000.,  5000.,
     &         15000., 12000., 12000.,  7500./
      data seless/ 2*.75, 2*.76, 2*1., 3*.75, .6,12*1./
      data semax/  1.e20, 358.43, 445.18, 503.5, 18*1.e20/
      data cred  /  21.,  40.,  55.,  60.,  66.,  67.,  68.,  70.,  70.,
     &              73./
      data plmax /  25.,  25.,  50.,  50.,  50.,  50.,  50.,  50.,  50.,
     &              50./
      data cded/4*12000., 2*15000., 14000., 5*10000., 5*13351.,
     &            15640.,   16050., 16500.,   16960.,17420./
      data cymax/ 4*18000., 2*23000., 6*24000.,4*27000.,28830.,29290.,
     &              29700.,   30150.,   30610.,  31070.,
     &            4*15000., 2*31000., 6*24000.,4*27000.,28830.,29290.,
     &              29700.,   30150.,   30610.,  31070./
      data cmax/ 4*150., 2*400., 480., 15*720.,
     &           4*300., 2*800., 960., 15*1440./
      data stdaif/4*1.,1.103, 1.125, 1.135, 1.15, 1.2, 1.25/
      data p1r/ 4000., 1. , 5000., 1.1, 7000.,1.2, 9000.,1.3,
     &          11000., 1.4,13000., 1.5,14000.,1.6,15000.,1.7,
     &          17000., 1.8,18000., 1.9,19000.,2.0,20000.,2.2,
     &          21000., 2.4,22000., 2.6,23000.,2.7,24000.,2.8,
     &          25000., 2.9,26000., 3.0,27000.,3.1,28000.,3.2,
     &          29000., 3.3,30000., 3.4,35000.,3.5, 1.e20,0. /
      data p1o/ 1000., 1.2, 2000., 1.3, 3000.,1.4,  4000.,1.6,
     &           5000., 1.7, 7000., 1.9, 8000.,2.1,  9000.,2.2,
     &          10000., 2.3,11000., 2.4,12000.,2.5, 14000.,2.6,
     &          15000., 2.8,16000., 3. ,17000.,3.2, 21000.,3.3,
     &          24000., 3.4,35000., 3.5,40000.,3.7, 60000.,4. ,
     &            1.e20,    0. /
      data p2o/ 2000., .18, 5000., .2, 9000., .25, 14000.,.3,
     &          16000., .35,21000., .4,35000., .45, 60000.,.5,
     &          1.e20,0. /

      data aif2/1., 1.03, 1.06, 1.09, 1.12, 1.14/
      data p1/   3000., .05, 4000., .06, 5000., .07,  6000., .08,
     &           7000., .09, 8000.,1.  , 9000.,1.1 , 10000.,1.2 ,
     &          11000.,1.3 ,12000.,1.4 ,13000.,1.5 , 21000.,1.6 ,
     &          23000.,1.8 ,26000.,2.  ,31000.,2.2 , 36000.,2.4 ,
     &          1.e20,0./
      data p2/   3000., 687., 3500., 685., 4000., 682., 4500.,680.,
     &           5000., 677., 6000., 660., 7000., 646., 8000.,630.,
     &           9000., 612.,10000., 592.,11000., 570.,12000.,546.,
     &          13000., 520.,14000., 505.,15000., 490./
      data p3/  21000., 380.,22000., 364.,23000., 348.,24000.,286.,
     &          25000., 268./
c indexing covers brackets,standard deduction and general credit.
      rt=0.
c
c
c     AGI
      agi = comnew(2)-data(22)
      if(law.le.1982)agi=agi-data(33)
      if(law.le.1984)agi=agi-xjobs(data,law)
c     lower capital gains deduction
      if(law.ge.1979.and.law.le.1982)agi=agi + (.1*comnew(7))
      if(law.ge.1979.and.law.le.1986)agi=agi-comnew(78)
      if(law.ge.1982.and.law.le.1985)agi=agi+comnew(32)
      if(law.eq.1984)agi=agi-comnew(79)
c     pnsion exclusion
      if(law.le.1986) then
         taxpen=data(20)+data(72)
         tlim=max(0.,comnew(2)-pnsion(law,2))
         penexcl=min(taxpen,max(0.,pnsion(law,1) - tlim))
c     true after 1987**********************
         if(law.eq.1985.or.law.eq.1986) then
           if(data(9).eq.0.and.data(10).eq.0.)penexcl=0.
         endif
      else
         penexcl=0.
      endif
      agi=agi-penexcl
c     use old ira and keough limits for some years
      if(law.ge.1982.and.law.le.1984) then
        agi=agi+keoless(data,comnew,1981)
        agi=agi+iraless(data,comnew,1981)
      endif
c federal tax deduction
      fedtax=max(0.,comnew(1)-(data(43)*seless(law)))
      fedtax=max(0.,fedtax-max(((1.-seless(law))*data(43))-semax(law),
     & 0.))
c     pro rated by minnesota agi / federal agi
      if(comnew(2).gt.0.and.agi.ge.0) then
        fedtax=fedtax*min(1.,((agi+data(22))/comnew(2)))
      endif
      if(law.le.1984)agi=agi-fedtax
c  deduction for the elderly and disabled
      eldded=0.
      mst=data(2)
      num=data(9)+data(10)
      if(law.ge.1988.and.num.gt.0) then
        if(mst.eq.2.and.num.ge.2)ndx=4
        if(mst.eq.2.and.num.eq.1)ndx=3
        if(mst.ne.2.and.mst.ne.3.and.mst.ne.6)ndx=2
        if(mst.eq.3.or.mst.eq.6)ndx=1
c       income limits
        if(comnew(2).le.eld(ndx,1)) then
          eldded=eld(ndx,2)-(comnew(84)-comnew(79))
          yless=max(0.,comnew(2)-eld(ndx,3))/2.
          eldded=max(0.,eldded-yless)
        endif
      endif
c     Exemptions are deductions only after 1987
      exemps=0.
      if(law.ge.1987) exemps=comnew(83)
c deductions. percentage standard deduction or itemized.
      txp=data(7)
      sep=data(3)
      ag=max(0.,agi)
      if(law.le.1978) then
        stded=min(1000.*stdaif(law),.1*ag)
      else if(law.ge.1979.and.law.le.1984) then
        stded=min(2000*stdaif(law),.1*ag)
      else if(law.eq.1985.or.law.eq.1986) then
        stded=min((2000*stdaif(law))/sep,.1*ag)
      else if(law.ge.1987) then
        stded=comnew(3)
      endif
c     Itemized Deductions
      xitded=comnew(24)-data(50)
      if(law.le.1981)xitded=xitded-comnew(20)+data(47)+data(48)+data(49)
      if(law.le.1982)xitded=xitded + min(data(65),100.*txp)
      if(law.le.1984)xitded=xitded-max(comnew(23)-.3*ag,0.)
      if(law.ge.1987)xitded=xitded*comnew(26)
      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc-exemps)
      if(law.ge.1988.and.comnew(26).eq.1.) then
        old=data(9)+data(10)
        mst=data(2)
        nfile=filing(mst,1.,2.,3.,2.)
        oldd=stnd(law,5)*old
        if(nfile.eq.1.or.nfile.eq.3) oldd=old*stnd(law,4)
        add=min(max(comnew(24)-stnd(law,nfile)/sep-oldd,0.),data(50))
        subract=data(22)+eldded
        taxinc=max(0.,comnew(29)-subract+add)
      endif
c   Since 1987 line 1 in Minnesota Form M-1 is Federal Taxable Income.
c   Our code repeats calculations with Federal AGI in Federal Form ,and
c   Minnesota taxinc is the same if it had been calculated from Fed. taxinc
      call mnrate(mst,taxinc,fedtax,law,statax,rt)
c MARK
      polcr=0.
      if(law.le.1986) then
c       IGNORE this section if you are trying to get a simple idea of the
c         minn tax system
c       calculate credit value of political contributions deduction; can
c       take either deduction or credit
        xitded=xitded+min(data(65),100.*txp)
        deduc=max(stded,xitded)
        taxinc=max(0.,agi-deduc-exemps)
c       calculate tax with political deduction
        call mnrate(mst,taxinc,fedtax,law,poltax,prt)
c       credit value is difference between tax w/ & w/out the deduction
        polcr1=max(0.,statax-poltax)
c       credit value can not be greater than statax
        polcr2=min(.5*data(65),plmax(law)*txp,statax)
c
        if(polcr1.gt.polcr2) then
          statax=poltax
        else if(polcr2.ge.polcr1) then
          xitded=xitded-min(data(65),100.*txp)
          deduc=max(stded,xitded)
          taxinc=max(0.,agi-deduc-exemps)
          call mnrate(mst,taxinc,fedtax,law,statax,rt)
          polcr=min(.5*data(65),plmax(law)*txp)
        endif
      endif
c     Non Refundable Credits
      if(law.eq.1977) then
        gcred=(data(7)+data(8)+data(9))*cred(law)
        gcred=gcred + (data(10)*25.)
      else if(law.eq.1978) then
c         taxpayer exemption is r40; additional taxpayer exemptions for
c         age and blindness are r20 for the first exemption for each
c         taxpayer, and r30 for the next exemption for each taxpayer.
c         Dependent exemptions are r40 each.
        gcred=(40.*data(7))+(20.*data(9))+(20*data(10))
        gcred=gcred+(10.*max(0.,data(10)+data(9)-data(7)))
        gcred=gcred+(40.*data(8))
      else if(law.ge.1979.and.law.le.1986) then
        gcred=comnew(68)*cred(law)
      else if(law.ge.1987) then
        gcred=0.
      endif
c  homemaker credit
c  credit for homemakers with at least one dependent
      hcred=0.
      if(law.ge.1978.and.law.le.1984) then
        hcred=50.
        if(txp.eq.1.) then
          if(data(11).gt.0.or.data(17).ne.0)hcred=0.
        endif
        if(data(85).ne.0.or.data(86).ne.0)hcred=0.
        if(mst.eq.3.or.mst.eq.6)hcred=0.
        if(data(8).eq.0)hcred=0.
        if(law.ge.1979.and.comnew(2).gt.(25000./sep))hcred=0.
      endif
c residential energy credit
      encred=0.
      if(law.ge.1979.and.law.le.1984)encred=.7*data(38)
c credit for elderly and disabled
      eldcr=0.
      if(law.eq.1987)eldcr=comnew(54)*.4
      credit=gcred+polcr+hcred+encred+eldcr
c low income credit
      crlow=0.
      if(law.le.1984.and.comnew(2).le.20000.) then
        npop=min(data(7)+data(8),6.)
        ndx=nint(min(law-1976.,4.))
        ytest=max(0.,.15*(hy-ylow(npop,ndx)))
        crlow=max(0.,statax-credit-ytest)
      endif
      credit=credit+crlow
c 1991 credit for working families
      if(law.ge.1991.and.data(11).le.21250.and.data(8).ge.1) then
        work=xif(law.le.1992,.10*comnew(59))
        work=work+xif(law.ge.1993,.05*comnew(59))
        credit=credit+work
      endif
c child care credit: refundable
      chcr=0.
      deps=min(data(8),2.)
      deps=max(deps,1)
      if(comnew(2).le.cymax(law,deps)) then
        cost=0.
        if(law.le.1980) then
          cost=comnew(53)/2.
        else if(law.eq.1981) then
          cost=comnew(53)
        else if(law.eq.1982.or.law.eq.1983) then
          cost=.2*comnew(76)
        else if(law.ge.1984) then
          cost=comnew(53)
        endif
        cost=min(cost,cmax(law,deps))
        over=max(0.,comnew(2)-cded(law))
        if(law.le.1982) then
          chcr=max(0.,cost-(.05*over))
        else if(law.ge.1983) then
          chcr=max(0.,cost-(.05*deps*over))
        endif
      endif
      credit=credit+chcr
      statax=max(0.,statax-credit)
c property tax credit
      pcred = 0.
      if(law.ge.1993) then
c for years 1993 and on
        ptxo = data(51)
        ptxr= .2*rent
        pcredo = 0.
        pcredr = 0.
        if(ptxr.gt.0.) then
c tablk(p1r,...) is treshold percentage  for renters
         ptxr=min(ptxr,tablk(p1r,24,hy/aif2(law),data)*hy/100.)
         if(hy/aif2(law).lt.28000.) then
           clawr = 0.
         else if(hy/aif2(law).ge.28000..and.hy/aif2(law).lt.35000.) then
           clawr=max(0.,min(1000.*aif2(law),(hy-28000.*aif2(law))*.1))
         else
           clawr=1000.*aif2(law)
         endif
c refr   - maximum refund for renters
         refr=1000.*aif2(law) - clawr
         if(hy.le.35000.*aif2(law)) then
c ppc - percent paid by claimant
            ppc = .5*hy/(35000.*aif2(law))
         else
            ppc=0.
         endif
         pcredr = min(refr,ppc*hy)
c pcredr - property tax refund for renters
        else if(ptxo.gt.0.) then
         ptxo=min(ptxo,tablki(p1o,21,hy/aif2(law),data)*hy/100.)
         if(hy.le.58000.*aif2(law)) then
          clawo=max(0.,min(430.*aif2(law),(hy-57000.*aif2(law))*.143))
         else if(hy.gt.58000.*aif2(law).and.hy.le.60000.*aif2(law)) then
          clawo=max(0.,min(430.*aif2(law),(hy-58000.*aif2(law))*.1))
         else
           clawo=430.*aif2(law)
         endif
         refo=430.*aif2(law) - clawo
         ppc = tablk(p2o,9,hy/aif2(law),data)
         pcredo = min(refo,ppc*hy)
c pcredo - property tax refund for owners
        endif
        pcred = pcredo + pcredr
      else if(law.le.1992) then
c for years before 1992
        ptx = data(51) + .2*rent
        if(ptx.gt.0.) then
         ptx = min(ptx,tablk(p1,17,hy,data)*hy/100.)
         if(hy.lt.15000.) then
          clawbk = tablk(p2,15,hy,data)
         else if(hy.ge.15000.and.hy.lt.20000.) then
          clawbk = 475.- (hy-15000.)*.015
         else if(hy.ge.20000.and.hy.lt.26000.) then
          clawbk = tablk(p3,5,hy,data)
         else if(hy.ge.26000.and.hy.lt.33000.) then
          clawbk = 180.- (hy-26000.)*.02
         else if(hy.ge.33000.and.hy.lt.40000.) then
          clawbk = max(0.,min(700.,(hy-33000.)*.1))
         else
c if hy equal or more 40000. , property refund=0.
           clawbk = 700.
         endif
         ref1 = 700. - clawbk
         if(hy.lt.33000.) then
            cla1 = ref1
         else if(hy.ge.33000..and.hy.lt.38000.) then
            cla1 = 726.+ (hy-33000.)*.022
         else if(hy.ge.38000..and.hy.lt.39000.) then
            cla1 = 912.
         else if(hy.ge.39000..and.hy.lt.40000.) then
            cla1 = 936.
         else
            cla1 = 0.
         endif
         if(data(9)+data(10).gt.0.) then
           if(hy.lt.10000.) then
              percent =  5.
           else if(hy.ge.10000..and.hy.lt.14000.) then
              percent =  5.+(hy-10000.)*0.001
           else if(hy.ge.14000..and.hy.lt.20000.) then
              percent = 10.+(hy-14000.)*0.0005
           else if(hy.ge.20000..and.hy.lt.26000.) then
              percent = 13.+(hy-20000.)*0.003
           else if(hy.ge.25000..and.hy.lt.30000.) then
              percent = 30.+(hy-25000.)*0.005
           else if(hy.ge.30000..and.hy.lt.40000.) then
              percent = 50.
           else
              percent = 100.
           endif
         else
           if(hy.lt.5000.) then
              percent =  5.+hy*0.001
           else if(hy.ge.5000..and.hy.lt.21000.) then
              percent = 10.+(hy-5000.)*0.001
           else if(hy.ge.21000..and.hy.lt.26000.) then
              percent = 25.+(hy-21000.)*0.002
           else if(hy.ge.26000..and.hy.lt.30000.) then
              percent = 35.+(hy-26000.)*0.003
           else if(hy.ge.30000..and.hy.lt.40000.) then
              percent = 50.
           else
              percent = 100.
           endif
         endif
         cla2= max(0.,(ptx - cla1 - ref1))*percent/100.
         if(cla2.gt.0.) then
          if(hy.lt.24000.) then
           maxcla2 = 0.
          else if(hy.ge.24000..and.hy.lt.31000.) then
           maxcla2 = 20.+ (hy-24000.)*0.3
          else if(hy.ge.31000..and.hy.lt.40000.) then
           maxcla2 = 225.+ (hy-31000.)*0.1
          else
           maxcla2 = 1225.
          endif
          ref2  = 1125.-max(cla2,maxcla2)
         else
          ref2 = 0.
         endif
         addref = max(0.,ref2 - ref1)
c addref - additional refund, ref1 -first refund
         pcred  = addref +ref1
        endif
      endif
      statax=max(0.,statax-pcred)
      return
      end
      subroutine mnrate(mst,taxinc,fedtax,law,statax,rate)
      real surtax(1977:1998)
      real tab87s(2,4), tab87j(2,4), tab87h(2,4)
      real tab88s(2,4), tab88j(2,4), tab88h(2,4)
      real tab91s(2,3), tab91j(2,3), tab91h(2,3)
      real tabs(2,3), tabj(2,3), tabh(2,3)
      real tab77(2,13), aif(1977:1998)
      real tb85am(2,9),tb85bm(2,16),tb85as(2,11),tb85bs(2,11)
      data surtax/ 5* 1., 1.07,  1.1, 15*  1./
      data aif   /   1.0,  1.0,  1.1011,  1.196, 1.306, 1.332, 1.342,
     &  1.379,  1.0, 1.037, 5*1.0, 1.051, 1.085, 1.1180485,1.1471183,
     &  1.1797269, 1.2123356,1.2379562/
      data tab77/      500.,  1.6,  1000.,  2.2,  2000.,  3.5,
     &  3000.,  5.8,  4000.,  7.3,  5000.,  8.8,  7000., 10.2,
     &  9000., 11.5, 12500., 12.8, 20000., 14.0, 27500., 15.0,
     & 40000.,  0.0,  1.e20,  0.0/
      data tb85bm/     875.,  1.5,  1750.,  2.0,  3500.,  2.9,
     &  5375.,  4.8,  7000.,  5.9,  7125.,  6.1,  8875.,  7.2,
     & 12375.,  8.3, 14000.,  9.3, 16000., 10.0, 21500., 11.0,
     & 22125., 11.3, 25500., 12.3, 28500., 12.6, 31750., 13.7,
     &  1.e20, 14.0/
      data tb85am/    1200.,  1.7,  1700.,  2.1,  2700.,  2.3,
     &  5600.,  3.3,  9100.,  5.3, 12600.,  6.8, 17800.,  8.5,
     & 30800.,  9.3, 1.e20,   9.9/
      data tb85bs/     700.,  1.3,  1400.,  1.9,  2800.,  3.2,
     &  4300.,  5.4,  5700.,  6.9,  7100.,  8.4,  9900.,  9.8,
     & 12800., 11.1, 15400., 12.4, 19400., 13.6,  1.e20, 14.0/
      data tb85as/     300.,  1.0,   600.,  1.6,   900.,  1.6,
     &  1300.,  2.1,  2000.,  2.7,  2800.,  3.7,  4300.,  4.5,
     &  6400.,  6.1,  9400.,  7.5, 16200.,  9.3,  1.e20,  9.9/
      data tab87s/    3000.,  4.0,  7500.,  6.0, 16000.,  8.0,
     &                1.e20,  9.0/
      data tab87j/    4000.,  4.0, 11000.,  6.0, 21000.,  8.0,
     &                1.e20,  9.0/
      data tab87h/    3500.,  4.0,  9250.,  6.0, 18500.,  8.0,
     &                1.e20,  9.0/
      data tab88s/13000., 6.0, 42800., 8.0, 93000., 8.5, 1.e20, 8.0/
      data tab88j/19000., 6.0, 75500., 8.0, 165000., 8.5, 1.e20, 8.0/
      data tab88h/16000., 6.0, 64300., 8.0, 135000., 8.5, 1.e20,  8.0/
      data tab91s/13700., 6., 45000., 8., 1.e20, 8.5/
      data tab91j/20000., 6., 79120., 8., 1.e20, 8.5/
      data tab91h/16800., 6., 67390., 8., 1.e20, 8.5/
      data tabs/0., 6., 0., 8., 1.e20, 8.5/
      data tabj/0., 6., 0., 8., 1.e20, 8.5/
      data tabh/0., 6., 0., 8., 1.e20, 8.5/
c regular tax. until 1985 a single schedule with separate
c accounting for husbands and wives. in 1985 joint filing is
c established and the federal income tax deduction is made
c optional.
c
c     top brackets vary from year to year before 1985
c
      if(law.eq.1977) then
        do 10 i=12,13
          tab77(2,i)=15.0
10      continue
      else if(law.eq.1978.or.law.eq.1979) then
        tab77(2,12)=16.0
        tab77(2,13)=17.0
      else if(law.ge.1980.and.law.le.1984) then
        do 20 i=12,13
          tab77(2,i)=16.0
20      continue
      endif
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)filer=1.
      if(mst.eq.2.or.mst.eq.5)filer=2.
      if(mst.eq.4.or.mst.eq.7)filer=3.
      if(law.le.1984) then
        call look(tab77,taxinc,13,n,statax,aif(law),0.,rt)
        rate=rt
      else if(law.eq.1985.or.law.eq.1986) then
        txinca=taxinc
        txincb=max(0.,taxinc-fedtax)
        c1=aif(law)
        if(filer.eq.1.or.filer.eq.3) then
          call look(tb85as,txinca,11,n,taxa,c1,0.,rta)
          call look(tb85bs,txincb,11,n,taxb,c1,0.,rtb)
        else if(filer.eq.2.) then
          call look(tb85am,txinca,9,n,taxa,c1,0.,rta)
          call look(tb85bm,txincb,16,n,taxb,c1,0.,rtb)
        endif
        if(taxa.lt.taxb) then
          taxinc=txinca
          statax=taxa
          rate=rta
        else
          taxinc=txincb
          statax=taxb
          rate=rtb
        endif
      else if(law.eq.1987) then
        if(filer.eq.1)call look(tab87s,taxinc,4,n,statax,1.,0.,rt)
        if(filer.eq.2)call look(tab87j,taxinc,4,n,statax,1.,0.,rt)
        if(filer.eq.3)call look(tab87h,taxinc,4,n,statax,1.,0.,rt)
        rate=rt
      else if(law.ge.1988.and.law.le.1990) then
        if(filer.eq.1)call look(tab88s,taxinc,4,n,statax,1.,0.,rt)
        if(filer.eq.2)call look(tab88j,taxinc,4,n,statax,1.,0.,rt)
        if(filer.eq.3)call look(tab88h,taxinc,4,n,statax,1.,0.,rt)
        rate=rt
      else if(law.ge.1991) then
        do 30 i=1,2
          tabs(1,i)=aif(law)*tab91s(1,i)
          tabj(1,i)=aif(law)*tab91j(1,i)
          tabh(1,i)=aif(law)*tab91h(1,i)
30      continue
        if(filer.eq.1.)call look(tabs,taxinc,3,n,statax,1.,0.,rt)
        if(filer.eq.2.)call look(tabj,taxinc,3,n,statax,1.,0.,rt)
        if(filer.eq.3.)call look(tabh,taxinc,3,n,statax,1.,0.,rt)
        rate=rt
      endif
      statax=statax*surtax(law)
      return
      end
c  MISSISSIPPI
c  State 25
c
c  Updated through 1998   August 03,1999
      subroutine mstax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      dimension data(255),comnew(255)
      dimension xmp(1977:1998,2),old(1977:1998),dep(1977:1998)
      dimension tab77(2,2),tab83(2,3)
      data xmp/2*4500.,2*5250.,18*6000.,
     &         2*6500.,2*8000.,17*9500.,10000./
      data old/2*750., 20*1500./
      data dep/2*750., 20*1500./
      data tab77/5000., 3., 1.e20, 4./
      data tab83/5000., 3.,10000., 4.,1.e20, 5./

      rt=0.
c     AGI
      agi=comnew(2)-comnew(6)+data(70)+data(68)+divexc(data,comnew,law)
      retiry=data(20)+data(72)
      if(law.le.1978) retiry=retiry+comnew(84)
      if(law.le.1989) then
        agi=agi-min(retiry,5000.*data(7))
      else if(law.ge.1990.and.law.le.1993) then
        agi=agi-min(retiry,6000.*data(7))
      else
        agi=agi-retiry
      endif
      if(law.le.1978) agi=agi+data(62)-data(23)+data(26)
      if(law.le.1979) agi=agi+comnew(12)+comnew(14)+data(30)
      if(law.le.1980) agi=agi-data(22)
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
c     Exemptions
      mst = data(2)
      if(mst.ne.1) then
        exemp = (xmp(law,2))/data(3)
        if(law.eq.1998.and.(mst.eq.4.or.mst.eq.7)) exemp = 9500.
      else
        exemp = xmp(law,1)
      endif
      exemp = exemp+(data(8)*dep(law))+((data(9)+data(10))*old(law))
c     Standard deduction
      txp = data(7)
      if(law.le.1978)stded = min(750.*txp,.15*max(0.,agi))
      if(law.eq.1979)stded = min(1500.*txp,.15*max(0.,agi))
      if(law.ge.1980)then
        stded = 2300.
        if(mst.ne.1) stded = 3400./data(3)
        if(law.eq.1998.and.(mst.eq.2.or.data(3).eq.2))
     &                                      stded = 4200./data(3)
      endif
c     Itemized Deduction
c State Income Taxes are not deductible on MS itemized deductions Schedule
      xitded = comnew(24)*comnew(26)-data(50)
      if(law.le.1978) then
        taxded = data(55)+data(52)
        contri = data(58)+data(59)+data(60)-(.2*max(0.,agi))
        medical = comnew(20)-max(data(47)+data(48)+data(49)-2000.,0.)
        xitded = xitded-taxded-contri-medical
      endif
c in 1992 you can choose to use federal or ms way of itemizing
      if(law.eq.1992)xitded=max(xitded,comnew(85))
c     Tax Calculation
      statax=0.
c  statax deduct until 1992
      do 100 iter=1,2
        if(law.ge.1979.and.law.le.1991) xitded=xitded+statax
        deduc=max(stded,xitded)
        taxinc=max((agi-deduc-exemp),0.)
c       married couples must compute tax seperately before & incl 1983
        if(law.le.1982)call look(tab77,taxinc,2,n,statax,1.,-data(2),rt)
        if(law.eq.1983)call look(tab83,taxinc,3,n,statax,1.,-data(2),rt)
        if(law.ge.1984)call look(tab83,taxinc,3,n,statax,1.,0.,rt)
100   continue
      return
      end
c  MISSOURI
c  State 26
c
c  Status: Updated through 1998
      subroutine motax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(255), comnew(255)
      dimension proptb(2,25),basadj(1977:1998),aif92(1991:1998)
      real motab (2,10),ymax(1977:1998),pmax(1977:1998),ss(1977:1998)
      real addm (1977:1998)
      data aif92/ 1., 1.05, 1.0845, 1.118, 1.147, 1.1795, 1.212, 1.245/
      data motab /  1000., 1.5,  2000., 2. ,  3000., 2.5,  4000., 3.,
     &  5000., 3.5, 6000., 4.,   7000., 4.5,  8000., 5.,   9000., 5.5,
     &  1.e20, 6./
      data ss/  965., 1071., 1404., 1588., 1975., 2170., 2391., 2533.,
     &  2791., 3003., 3132., 3380., 3605., 3925., 5123., 3411.,3571.,
     &  3757., 3794., 3887., 4055., 4241./
      data proptb /   2400., 0.00, 2600.,  .125, 2800.,  .25,
     2  3000.,  .375, 3200., 0.50, 3400.,  .625, 3600.,  .75,
     3  3800.,  .875, 4000., 1.00, 4200., 1.125, 4400., 1.25,
     4  4600., 1.375 ,4800., 1.50, 5000., 1.625, 5200., 1.75,
     5  5400., 1.875, 5600., 2.  , 5800., 2.25 , 6000., 2.5 ,6200.,2.75,
     6  6400., 3.   , 6600., 3.25, 6800., 3.5  , 7000., 3.75 ,
     8  8500., 4. /
      data basadj/  3*0.,     200.,   400.,  2*600.,  1000.,
     &             1300.,    1500.,  1700.,   1900.,  2600.,
     &             2900.,    3200.,  6*3500.,10600./
      data addm/ 12*500.,   10*2000./
      data ymax/ 5*8500., 2*10000., 11000.,  11500.,
     &   12000.,  12500.,   13000., 13500.,  14000.,
     &   14500.,  6*15000., 25000./
      data pmax/  8*500.,  14*750./
      sep=data(3)
      rt=0.
c     AGI
c     almost exactly federal definition of agi
      agi=comnew(2)-data(22)
c     Exemptions
      s=1.
      if(data(2).eq.1)s=1.
      if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6)s=2.
      if(data(2).eq.5.and.data(8).ge.1)s=3.
      if(data(2).eq.4.or.data(2).eq.7)s=4.
      exemp=0.
      if(s.eq.1.or.s.eq.2) then
       if(law.le.1997) then
          exemp=(data(7)*1200.) + (data(8)*400.)
       else if(law.eq.1998) then
          exemp=(data(7)*1200.) + (data(8)*1200.)
       endif
      elseif(s.eq.3.or.s.eq.4) then
       if(law.le.1997) then
          exemp=2000. + (data(8)*400.)
       else if(law.eq.1998) then
          exemp=2000. + (data(8)*1200.)
       endif
      endif
c pension exemp if gov not private pension:assume it is public
      if(law.ge.1990)then
        magi=agi-comnew(79)
        if(data(2).ne.1)slim=25000.
        if(data(2).eq.1)slim=16000.
        if(magi.ge.slim)scred=0.
        if(magi.le.slim)scred=min(6000.,slim-magi)
        exemp=exemp+scred
      endif
c     Standard Deduction
      stded=0.
      stded=comnew(3)
c     Itemized Deductions
      xitded=0.
      xitded=comnew(24)
      fica=min(socsec(data,law),ss(law)*data(7))
c this is a little uncler
      stax= data(50)+data(55)
c State Tax Declaration Phaseout
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            stax=xprop*stax
          endif
        endif
      endif
      septx=data(43)
      if(law.eq.1993)septx=min(11058.*data(7),data(43))
      xitded=xitded+fica-stax+septx
      deduc=max(stded,xitded)
c  extra federal tax deductions for non- and itemezers
c  subtract other taxes because they are included in comnew(1);
c  don't want to double count for itemizers
      fedtax=max(0.,comnew(1)-septx)
      if(law.ge.1994)fedtax=min(fedtax,10000./sep)
      deduc=deduc+fedtax
      taxinc=max(0.,agi-deduc-exemp)
      call look(motab,taxinc,10,n,statax,1.,0.,rt)
      hy1=hy
      if(data(2).eq.2) hy1=max(0.,hy1-addm(law))
      if(data(9).gt.0..and.hy1.lt.ymax(law)) then
c        1979 law - propr tax credit - f refundable
         ptax=min(data(51)+.2*rent,pmax(law))
c        for the purposes of this table, credit is computed on
c        the midpoints of r25 brackets
         do 60 i=1,25
            base = proptb(1,i)+basadj(law)
c the formula has been taken from "Personal Income Taxes -Missoury"
            if(i.eq.25) base=ymax(law)
            ded=hy1*(proptb(2,i)/100.)
            if(hy1.le.base) go to 65
60       continue
         i=25
         ded=hy1*(proptb(2,i)/100.)
65       pcred=max(ptax-ded,0.)
      else
         pcred=0.
      endif
      if(law.le.1978) pcred=min(pcred,statax)
      credit=pcred
c  changed for new accounting of prop tax
      statax=max(0.,statax-credit)
      return
      end

c  MONTANA
c  State 27
c  Updated through 1998
      subroutine mttax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(255),comnew(255),ptab(2,12)
      real aif(1977:1998),xmp(1977:1998),surtax(1977:1998),ccr(3)
      real tab(2,10),st(1977:1998),minst(1996:1998)
      data tab / 1000., 2., 2000., 3., 4000., 4., 6000., 5., 8000.,
     & 6., 10000., 7., 14000., 8., 20000., 9., 35000., 10., 1.e20, 11./
      data xmp/650.,650.,1050.,1250.,752.,940.,960. ,1000.,1040.,1060.,
     &100.,1140.,1200.,1260.,1320.,1360.,1400.,1430.,1480.,1520.,1550.,
     &1580./
      data st/2*500., 2*1000., 1640., 1760., 1800., 1880., 1950., 1990.,
     &        2060., 2140., 2250.,2360.,2470.,2540.,2620.,2690.,
     &        2770., 2*2840., 2960./
      data minst/2*1260., 1310./
      data ptab/2000.,0.,3000.,.006,4000.,.016,5000.,.024,6000.,.028,
     &          7000.,.032, 8000.,.035,9000.,.039,10000.,.042,
     &         11000.,.045,12000.,.048,1.e20,.05/
      data aif/4*1.,1.1,1.17,1.2,1.25,2*1.3,1.37,1.43,3*1.5,1.6,1.7,1.8,
     &         1.85,1.9,1.94,1.97/
      data surtax/4*1.1, 6*1., 2*1.1, 1*1.,1.05,1.,1.023,1.047,5*1./
      data ccr/2400.,3600.,4800./
c
c indeing covers brackets,exemptions and standard deduction.
c
      rt=0.
c     AGI
      AGI = comnew(2)
c Reductions of Income
c State refund
      agi = agi-data(22)
c Since 1987 Reduction of Income : 40% of capital gains
      if(law.ge.1987) agi = agi - .4*max(0.,data(70))
c Adjustments decreasing income
c each taxpayer can deduct up to r360 of annuity, pension and so on.
      if(law.ge.1981.and.law.le.1986)agi=agi-min(360.,data(72))
c For aged people there is an exclision up to r800 of interest income
      if(law.ge.1981.and.data(9).gt.0)agi=agi-
     &   min(data(14),800.*data(9))
c Unemployment benefits are not taxable to Montana.
      if(law.ge.1984)agi = agi-data(82)
c Additions to Income
c Filing separately returns can't claim the marriage deduction.
c So this federal deduction becomes an addition to the Montana AGI.
      if(law.ge.1983.and.law.le.1986.and.data(3).eq.2.)
     &   agi = agi+comnew(32)
c Capital Loss for filing separately
      if(law.ge.1984.and.data(3).eq.2.and.data(68)+data(70).lt.0.) then
         if(law.le.1994) then
            agi=agi+max(1500.,abs(data(68)+data(70)))
         else
            if(abs(data(68)+data(70)).gt.1500.) then
                agi=agi+abs(data(68)+data(70))-1500.
            else
                agi=agi+abs(data(68)+data(70))
           endif
         endif
      endif
c  social security benefits are taxed on a different agi base
      ssagi=0.
      ssa=comnew(84)
      if(law.ge.1984.and.ssa.gt.0) then
        ssbase=agi+.5*ssa+comnew(32)
        ssexcl=25000.
        if(data(2).eq.2.or.data(2).eq.5) ssexcl=32000.
        if(data(2).eq.3.or.data(2).eq.6) ssexcl=0.
        if(law.ge.1994.and.ssexcl.eq.0.) ssexcl=16000.
        ssbase=max(0.,ssbase-ssexcl)
        ssagi=min(.5*ssa,.5*ssbase)
        mst=data(2)
        sep=data(3)
        if(law.ge.1994) then
          ssagi2=ssagi
          xlin24=min(ssagi2,sorm(mst,4500.,6000./sep))+.85*
     &     (agi+.5*ssa+comnew(32)-sorm(mst,4500.,6000./sep))
          ssagi=min(.85*ssa,xlin24)
        endif
      endif
      agi=agi+(ssagi-comnew(79))
c TAXATION OF RETIREMENT INCOME  1991 ??? copy of 1099r need to get.
c     Standard Deduction
c indexed to inflation, but not in the same way as the brackets
      txp = data(7)
      if(data(2).eq.4.or.data(2).eq.7) txp = 2
      if(law.le.1978) stded = min(500.*txp,.1*max(0.,agi))
      if(law.eq.1979.or.law.eq.1980)stded=min(1000.*txp,.15*max(0.,agi))
      if(law.ge.1981) stded = min(st(law)*txp,.2*max(0.,agi))
      if(law.ge.1996) stded = max(minst(law)*txp,stded)
c     Itemized Deduction
      xitded=max(0.,comnew(24))-data(50)-data(55)+max(0.,comnew(1))
c     child care expense goes under itemized deduction
      ich=0.
      chexp=0.
      if(data(8).gt.0) then
        ich=twn(0.+data(8),1.,3.)
        chexp=min(data(64),ccr(ich))
        chexp=max(0.,chexp-.5*max(0.,agi-18000.))
      endif
      xitded=xitded+chexp
      deduc=max(stded,xitded)
c     Tax Calculation
c     blindness and age exemptions apply to all years
      exemp=(data(7)+data(8)+data(9)+data(10))*xmp(law)
      taxinc=max(0.,agi-deduc-exemp)
      call look(tab,taxinc,10,n,statax,aif(law),0.,rt)
      statax=statax*surtax(law)
c     Credits
c     property tax credit
      if(law.eq.1981) then
          ptax=max(data(51),.15*rent)
        else
          ptax=data(51)+.15*rent
      endif
      pcred=0.
      if(data(9).gt.0) then
        if(law.ge.1981.and.law.lt.1983) then
            pcred=min(max(ptax-hy*tablk(ptab,12,hy,data),0.),150.)
        elseif(law.ge.1983) then
c if hy>35000, person doesn't qualify for elderly/renter credit in 1998
            if(law.le.1997) then
              hy1 = max(0.,hy-4000.)
            else if (law.gt.1997) then
              if(hy.le.35000.) then
                 hy1 = max(0.,hy-6300.)
              else
                 hy1 = 0.
              endif
            endif
            if(law.le.1994) then
              a =  ptax-hy1*tablk(ptab,12,hy1,data)
              pcred=min(max(0.,ptax-hy1*tablk(ptab,12,hy1,data)),400.)
            else if(law.gt.1994) then
              pcred=min(max(ptax-hy1*tablk(ptab,12,hy1,data),0.),1000.)
            endif
        endif
      endif
c     investment credit
      if(law.le.1982)crinv=.2*data(33)
      if(law.ge.1983)crinv=.05*data(33)
      ecred=data(38)
      credit=crinv+ecred
      statax=max(0.,statax-credit)
c     changed for new accounting of property tax credit
      statax=max(0.,statax-pcred)
      if(statax.lt.1.) statax=0.
1     format(1x,10f8.0)
      return
      end
c  State 28
c  NEBRASKA
c surcharge for business depreciation? 1991-- can't find in comnew/data
c
c   Updated through 1997
      subroutine netax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(100),comnew(100)
      dimension rate(1977:1997),cred(1977:1997)
      dimension xmp(1987:1997),arate(1977:1997)
      dimension tabs(2,4), tabm(2,4), tabh(2,4), tabj(2,4)
      dimension tab87s(2,4), tab87m(2,4), tab87h(2,4), tab87j(2,4)
      dimension tab93s(2,4),tab93j(2,4),tab93h(2,4)
      dimension tab97s(2,4),tab97j(2,4),tab97h(2,4)
c
      real surtabj(2,4),surtabh(2,4),surtabs(2,4),suraif(1991:1997)
      real surtab93j(2,4),surtab93h(2,4),surtab93s(2,4)
      real surtab94j(2,4),surtab94h(2,4),surtab94s(2,4)
      real surtab95j(2,4),surtab95h(2,4),surtab95s(2,4)
      real surtab96j(2,4),surtab96h(2,4),surtab96s(2,4)
      real surtab97j(2,4),surtab97h(2,4),surtab97s(2,4)
      data suraif/1.,1.05,1.0845,1.118,1.147,1.1795,1.212/
      data rate /.18,.16,.18,2*.15,.18,.20,.19,.20,.19,11*0./
      data arate/10*0., 3*.2205,.2401,2*.259,5*.296/
      data cred/3*20.,3*28.,21.,9*0.,65.,2*69.,72.,86./
c     the fractions below are multiplied by a primary rate, contained
c       in the adj array
c     tab - for years 1988-1992
c     state taxes review  vol.49 No.50
c           February 9, 1998
c
      data tabj/ 3000., .64, 28000., .96, 45000., 1.53, 1.e20, 1.84/
      data tabm/ 1500., .64, 14000., .96, 22500., 1.53, 1.e20, 1.84/
      data tabs/ 1800., .64, 16800., .96, 27000., 1.53, 1.e20, 1.84/
      data tabh/ 2500., .64, 23000., .96, 38000., 1.53, 1.e20, 1.84/
      data tab87j/ 3000., .64, 28000., 1., 45000., 1.59, 1.e20, 1.87/
      data tab87m/ 1500., .64, 14000., 1., 22500., 1.59, 1.e20, 1.87/
      data tab87s/ 1800., .64, 16800., 1., 27000., 1.59, 1.e20, 1.87/
      data tab87h/ 2500., .64, 23000., 1., 38000., 1.59, 1.e20, 1.87/
c     tab93 - for years 1993-1996
c     state taxes review vol. 57 no.4 January 22,1996
c                        vol. 58 no.3 January 26,1997
c      data tab93s/2460., 2.62, 15060., 3.65, 26560., 5.24, 1.e20, 6.99/
c      data tab93j/4410., 2.62, 30410., 3.65, 47110., 5.24, 1.e20, 6.99/
c      data tab93h/3910., 2.62, 24110., 3.65, 35160., 5.24, 1.e20, 6.99/
c
      data tab93s/2400., 2.62, 15000., 3.65, 26500., 5.24, 1.e20, 6.99/
      data tab93j/4000., 2.62, 30000., 3.65, 46750., 5.24, 1.e20, 6.99/
      data tab93h/3800., 2.62, 24100., 3.65, 35000., 5.24, 1.e20, 6.99/
c
c     state taxes review
c     vol.59 no.4
c     January 26,1998
      data tab97s/2460., 2.51, 15060., 3.49, 26560., 5.01,
     & 1.e20, 6.68/
      data tab97j/4060., 2.51, 30010., 3.49, 46710., 5.01,
     &  1.e20, 6.68/
      data tab97h/3800., 2.51, 24060., 3.49, 35010., 5.01,
     &  1.e20, 6.68/
c
      data surtab93s/108450., 0., 132450., .437, 278450.,
     & .334,373450., .175/
      data surtab93j/108450., 0., 148450., .437, 408450.,
     & .334,575950., .175/
      data surtab93h/108450., 0., 146450., .437, 348450.,
     &  .334,458450., .175/
c
      data surtab94s/111800., 0., 135800., .437, 281800.,
     &  .334,376800., .175/
      data surtab94j/111800., 0., 151800., .437, 411800.,
     &  .334,579300., .175/
      data surtab94h/111800., 0., 149800., .437, 351800.,
     &  .334,461800., .175/
c
      data surtab95s/114700., 0., 138700., .437, 284700.,
     &  .334,379700., .175/
      data surtab95j/114700., 0., 154700., .437, 414700.,
     &  .334,582200., .175/
      data surtab95h/114700., 0., 152700., .437, 354700.,
     & .334,464700., .175/
c
      data surtab96s/117950., 0., 141950., .437, 297950.,
     &  .334,382950., .175/
      data surtab96j/117950., 0., 157950., .437, 417950.,
     &  .334,585450., .175/
      data surtab96h/117950., 0., 155950., .437, 357950.,
     &  .334,467950., .175/
c
      data surtab97s/121200., 0., 145200., .417, 291200.,
     &  .319,386200., .167/
      data surtab97j/121200., 0., 161200., .417, 421200.,
     &  .319,575950., .167/
      data surtab97h/121200., 0., 159200., .417, 361200.,
     &  .319,471200., .167/
c
      data xmp/ 1100., 1130., 1180.,1230., 1290., 1360., 5*0. /
c---------------------------------------
      if(law.eq.1993) then
        do 1993 i=1,2
        do 1993 j=1,4
          surtabs(i,j)=surtab93s(i,j)
          surtabj(i,j)=surtab93j(i,j)
          surtabh(i,j)=surtab93h(i,j)
 1993   continue
      endif
      if(law.eq.1994) then
        do 1994 i=1,2
        do 1994 j=1,4
          surtabs(i,j)=surtab94s(i,j)
          surtabj(i,j)=surtab94j(i,j)
          surtabh(i,j)=surtab94h(i,j)
 1994   continue
      endif
      if(law.eq.1995) then
        do 1995 i=1,2
        do 1995 j=1,4
          surtabs(i,j)=surtab95s(i,j)
          surtabj(i,j)=surtab95j(i,j)
          surtabh(i,j)=surtab95h(i,j)
 1995   continue
      endif
      if(law.eq.1996) then
        do 1996 i=1,2
        do 1996 j=1,4
          surtabs(i,j)=surtab96s(i,j)
          surtabj(i,j)=surtab96j(i,j)
          surtabh(i,j)=surtab96h(i,j)
 1996   continue
      endif
      if(law.eq.1997) then
        do 1997 i=1,2
        do 1997 j=1,4
          surtabs(i,j)=surtab97s(i,j)
          surtabj(i,j)=surtab97j(i,j)
          surtabh(i,j)=surtab97h(i,j)
 1997   continue
      endif
c-----------------------------------------------
      credit=0.
      mst=int(data(2))
      rt=0.
      stcred=0.
      sep=data(3)
c Nebraska Personal Credit
      stxcr = 0.
      if(law.le.1992) then
        stxcr=cred(law)*(data(7)+data(8))
      elseif(law.ge.1993) then
        if(law.eq.1993)
     &   agdiff=max(0.,comnew(2)-filing(mst,54000.,90000.,75000.,
     &     45000.))
        if (law.eq.1994)
     &   agdiff=max(0.,comnew(2)-filing(mst,56000.,93000.,78000.,
     &     46500.))
        if (law.eq.1995)
     &   agdiff=max(0.,comnew(2)-filing(mst,58000.,96000.,80000.,
     &     48000.))
        if (law.eq.1996)
     &     agdiff=max(0.,comnew(2)-filing(mst,59000.,98000.,82000.,
     &     49000.))
        if(law.ge.1997)
     &     agdiff=max(0.,comnew(2)-filing(mst,61000.,101000.,84000.,
     &     50500.))
        xcred=max(0.,cred(law)-5*(int(agdiff/(5000./sep))+1.))
        stxcr=xcred*comnew(68)
      endif
      ocred=0.
c     elderly credit
      if(law.ge.1981.and.law.le.1988) then
        ocred=comnew(54)*.5
      else if(law.ge.1989) then
        ocred=comnew(54)
      endif
c     res energy credit
      ecred=0.
      if(law.ge.1982.and.law.le.1987)ecred=data(38)
c     child care credit
      chcr=0.
      if(law.ge.1989)chcr=.25*comnew(53)
      credit=stxcr+ecred
      stcred=ocred+chcr
c      tax before crdt
       if(law.le.1986) then
        fedtax=max(comnew(77),0.)
        statax=max(0.,(rate(law)*fedtax))
        rt=rate(law)*comnew(72)
       else
        agi=comnew(2)
        if(law.ge.1988) agi=agi-data(22)
        xitded=(comnew(24)-data(50)-data(55))*comnew(26)
        stded=comnew(3)
c  std deduction phaseout see instructions p.10,1993
c  state inc tax refunds
c  deduc,state&loc tax flag itmzd
c  zero bracet amt
          if(law.ge.1993) then
          diff=max(0.,comnew(2)-100000.*suraif(law)/sep)
          stded=max(0.,comnew(3)-.1*diff)
        endif
c
        if(law.eq.1987)stded=stded-10.
c       exemps
        taxinc=max(0.,agi-comnew(68)*xmp(law)-max(xitded,stded))
        if((law.le.1992).and.(law.ge.1987)) then
          if (law.eq.1987) then
             do 1987 i=1,4
             tabs(2,i)=tab87s(2,i)
             tabm(2,i)=tab87m(2,i)
             tabj(2,i)=tab87j(2,i)
             tabh(2,i)=tab87h(2,i)
 1987        continue
          endif
          if(data(2).eq.1) then
            call netab(taxinc,tabs,statax,law,rt)
          else if(data(2).eq.2) then
            call netab(taxinc,tabj,statax,law,rt)
          else if(data(2).eq.3.or.data(2).eq.6) then
            call netab(taxinc,tabm,statax,law,rt)
          else if(data(2).eq.4.or.data(2).eq.5.or.data(2).eq.7) then
            call netab(taxinc,tabh,statax,law,rt)
          endif
        else
          dagi=comnew(2)
          if (law.eq.1997) then
             do 1 i=1,4
             tab93s(2,i)=tab97s(2,i)
             tab93j(2,i)=tab97j(2,i)
             tab93h(2,i)=tab97h(2,i)
    1        continue
          endif
          if(data(2).eq.1) then
            call netab(taxinc,tab93s,statax,law,rt)
            call look(surtabs,dagi,4,n,surtx,1.,0.,surrt)
            statax=statax+surtx
          else if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6) then
            if(data(2).ne.2) then
              taxy=taxinc*2
              dagi=comnew(2)*2
              call netab(taxy,tab93j,stax,law,rt)
              call look(surtabj,dagi,4,n,srtx,1.,0.,surrt)
              statax=stax/2+srtx/2
            else
              call netab(taxinc,tab93j,statax,law,rt)
              call look(surtabj,dagi,4,n,surtx,1.,0.,surrt)
              statax=statax+surtx
            endif
          else
            call netab(taxinc,tab93h,statax,law,rt)
            call look(surtabh,dagi,4,n,surtx,1.,0.,surrt)
            statax=statax+surtx
          endif
        endif
      endif
c     no change 2/13/91
c     some credits can not exceed state tax, other can
      amt=arate(law)*(comnew(70)+data(42))
      statax=statax+amt
      statax=max(statax-stcred,0.)
c      if(law.ge.1993) statax=min(statax,comnew(77))
      statax=statax-credit
      return
      end
c
c
      subroutine netab(taxy,tab,tax,law,rt)
      dimension tab(2,4), temp(4)
      dimension adj(1987:1997)
c     for 1990 this number is 3.43 (get from rate for over 50000 at end of
c     of tax table). 1990 rate is 6.41%
      data adj/ 3*3.15,3.43,2*3.7,5*1./
      do 20 i=1,4
         temp(i)=0.
         temp(i)=tab(2,i)
         tab(2,i)=(tab(2,i)*adj(law)*10.)
         tab(2,i)=(nint(tab(2,i))/10.)
20    continue
      call look(tab,taxy,4,n,tax,1.,0.,rt)
      do 30 i=1,4
         tab(2,i)=temp(i)
30    continue
      return
      end
c   NEW HAMPSHIRE
c   State 30
c
c   Updated through 1998  May , 1999
      subroutine nhtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
c This line is in here to avoid unused variable error
      if(comnew(2).eq.-76587.87)write(*,*) 'unused variable'
      if(law.ge.1995) then
        statax=max(.05*(data(12)+data(14)-data(7)*2400.
     &   -(data(9)+data(10))*1200.),0.)
      else if(law.ge.1981.and.law.le.1994) then
        statax=max(.05*(data(12)+data(14)-(data(7)+data(9)+data(10))*
     &   1200.),0.)
      else
        statax=max(.05*(data(12)+data(14)-(data(7)+data(9)+data(10))*
     &   600.),0.)
      endif
      rt=.0
      return
      end
c  NEW JERSEY
c  State 31
c
c  Updated though 1998  May 13,1999
      subroutine njtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
c   different rates apply for commutrs to penn or ny
      dimension tab(2,3),tabown(2,3),pexcl(7),tabs91(2,5),tabm91(2,6)
      dimension data(255), comnew(255), rate94s(5), rate94m(6)
      dimension rate95s(5), rate95m(6), rate96s(5), rate96m(6)
      dimension dedmin(1996:1998),procent(1996:1998),amount(1996:1998)
      data rate94s/1.9,2.375,4.75,6.175,6.65/
      data rate94m/1.9,2.375,3.325,4.75,6.175,6.65/
      data rate95s/1.7,2.125,4.25,6.013,6.58/
      data rate95m/1.7,2.125,2.975,4.25,6.013,6.58/
      data rate96s/1.4,1.75,3.5,5.525,6.37/
      data rate96m/1.4,1.75,2.45,3.5,5.525,6.37/
      data tab/20000., 2., 50000., 2.5, 1.e20, 0./
      data tabs91/ 20000., 2., 35000., 2.5, 40000., 5., 75000., 6.5,
     &             1.e20, 7./
      data tabm91/ 20000., 2., 50000., 2.5, 70000., 3.5, 80000., 5.,
     &            150000., 6.5, 1.e20, 7./
      data tabown/20000.,3250.,50000.,2600.,1.e20,1857./
      data pexcl/7500., 10000., 5000., 2*7500., 5000., 7500./
      data dedmin/2500.,5625.,10000./
      data procent/.5,.75,1./
      data amount/25.,37.5,50./
      rt=0.
c     AGI
      subract=comnew(78)+comnew(79)+data(62)
      agi=data(11)+data(12)+data(14)+data(17)+data(18)+data(19)+
     & data(21)+data(23)+data(24)+comnew(5)+comnew(8)-
     & xif(law.ge.1992,subract)
      pnsion=data(20)+data(72)
      retiry=data(11)+data(17)+data(75)
c     Deductions
      mst=data(2)
c     pnsion and retirement income exclusion
      deduct=pexcl(mst)
      xtra=max(0.,deduct-pnsion)
      if(data(9).gt.0.or.data(10).gt.0.) then
        agi=agi-twn(pnsion,0.,deduct)
        if(retiry.le.3000.) then
          agi=agi-min(xtra,max(0.,agi))
        endif
      endif
c     Exemptions
      if(law.le.1990)exemp=(data(7)+data(8)+data(9)+data(10))*1000.
      if(law.ge.1991)exemp=(data(7)+data(9)+data(10))*1000.+
     &                  (data(8)*1500.)
      edical=max(0.,(data(47)+data(48)+data(49)-.02*max(0.,agi)))
      taxinc=max(0.,agi-exemp-edical)
c     Credits
      sep=data(3)
      rescred=0.
      rded = 0.
      pded = 0.
      ptax = data(51) + 0.18 * rent
      if(law.ge.1985.and.law.le.1989.and.agi.gt.3000/sep) then
        floor=tablk(tabown,3,taxinc,data)/sep
        rded=xif(rent.gt.0.,max(floor*.54,.18*rent))*renter(data,comnew)
        pded=xif(data(51).gt.0.,max(floor    , data(51)))
c new homestead property tax rebate implement 1990,
c but does not offset income tax
        xtra=pded+rded-taxinc
        if(xtra.gt.0) rescred=.02*xtra
      endif
      taxinc=max(0.,taxinc-rded-pded)
c rates for years through 1990
      if(law.le.1982) then
        tab(2,3)=2.5
      else if(law.ge.1983) then
        tab(2,3)=3.5
      endif
c rates for years 1994 and on
      if(law.eq.1994) then
        do 1 i=1,5
 1      tabs91(2,i)=rate94s(i)
        do 2 i=1,6
 2      tabm91(2,i)=rate94m(i)
      else if(law.eq.1995) then
        do 3 i=1,5
 3      tabs91(2,i)=rate95s(i)
        do 4 i=1,6
 4      tabm91(2,i)=rate95m(i)
      else if(law.ge.1996) then
        do 5 i=1,5
 5      tabs91(2,i)=rate96s(i)
        do 6 i=1,6
 6      tabm91(2,i)=rate96m(i)
      endif
c       State Tax  Calculation
      if(law.le.1990) then
        call look(tab,taxinc,3,n,statax,1.,0.,rt)
      else
        if(data(2).eq.2.or.data(2).eq.4)then
          call look(tabm91,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tabs91,taxinc,5,n,statax,1.,0.,rt)
        endif
      endif
c  No Tax Status
      if((law.le.1993.and.agi.lt.3000./sep).or.
     &   (law.ge.1994.and.agi.lt.7500./sep)) statax=0.
      rebate = 0.
c  Residental Property Tax Credit
      if(law.le.1984) then
        if(rent.gt.0) then
          pcred=65.
          if(data(9).gt.0.or.data(10).gt.0) pcred = pcred + 35.
        endif
      else if(law.ge.1985.and.law.le.1989) then
        if(agi.le.3000./sep) then
          if(rent.gt.0.) pcred=35.
          if(data(51).gt.0.) pcred=65.
        endif
c  1990 -1995 Homestead Property Tax Rebate
      else if(law.ge.1990.and.law.le.1995) then
c  3line of worksheet of the rebate application
        reb = max(0.,ptax - .05 * agi)
        if(data(51).gt.0.) then
           if(agi.le.35000.) then
             rebate = max(150.,min(500.,reb))/sep
           else if(agi.gt.35000.and.agi.le.70000.) then
             if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
                 rebate = max(150.,min(500.,reb))/sep
             else
                 rebate = 150.
             endif
           else if(agi.gt.70000.and.agi.le.100000.) then
             rebate = 100./sep
           endif
        else if(rent.gt.0.) then
           if(agi.le.35000.) then
             rebate = max(65.,min(500.,reb))/sep
           else if(agi.gt.35000.and.agi.le.70000.) then
             if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
                 rebate = max(65.,min(500.,reb))/sep
             else
                 rebate = 65.
             endif
           else if(agi.gt.70000.and.agi.le.100000.) then
              rebate = 35./sep
           endif
        endif
c
c New in 1996-98 Prop. Tax Deduct/Credit which allows either to deduct
c a portion of prop.taxes or rent or to take a credit against their
c income tax due.
c
      else if(law.ge.1996) then
        pded =min(dedmin(law),procent(law)*ptax)
        taxpr = max(0.,taxinc - pded)
        if(data(2).eq.2.or.data(2).eq.4)then
          call look(tabm91,taxpr,6,n,statpr,1.,0.,rt)
        else
          call look(tabs91,taxpr,5,n,statpr,1.,0.,rt)
        endif
        if((statax-statpr).ge.amount(law)) then
           taxinc = max(0.,taxinc - pded)
           statax = statpr
        else
           pcred = amount(law)
        endif
      endif
c  changed 2/13/91 for new accounting of pcred
      credit=rescred+pcred
      statax=max(0.,statax-credit)
      statax = statax - rebate
c  statax < 0. means you have got a rebate in 1990 - 1995
      return
      end
c  NEW MEXICO
c  State 32
c
c  Updated through 1998     (May 20,1999)

      subroutine nmtax(data,comnew,statax,law)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255), comnew(255)
      real food(1977:1989)
      real low77(0:6,19),low81(0:6,21),low94(0:6,23),low98(0:6,24)
      real l77(2,19), l81(2,21) , l94(2,23), l98(2,24)
      real adf(1977:1994), tabs(2,19), tabm(2,19), tabsp(2,19)
      real proptb(2,17),xmp(1977:1998),amed(1977:1994)
      real tab77m(2,19),tb77sp(2,19),tab77s(2,19)
      real tab87m(2,7), tab87s(2,7), tab87h(2,7)
      real eldm85(2,7), eldm87(2,9), elds85(2,7), elds87(2,9)
      real eldp85(2,7), eldp87(2,9), std86(1:7)
      real std90(1:7), tab94m(2,7), tab94s(2,7), tab94h(2,7)
      real tab95m(2,9), tab95s(2,10), tab95h(2,8),tab95sep(2,8)
      real tab96m(2,8), tab98m(2,8), tab98s(2,10), tab98h(2,8)
      real foods(2,4) , foodm(2,4)
      real chlim(1981:1998)
      data tab77m/  2000., 0.8,  4000., 1.0,  6000., 1.4,  8000., 1.8,
     &10000., 2.2, 12000., 2.6, 14000., 3.0, 16000., 3.5, 20000., 4.0,
     &24000., 4.5, 28000., 5.0, 32000., 5.5, 36000., 6.0, 40000., 6.5,
     &50000., 7.0, 70000., 7.5,100000., 8.0,200000., 8.5,  1.e20, 9.0/
      data tab77s/  1000., 0.8,  2000., 0.8,  3000., 0.9,  4000., 1.1,
     & 5000., 1.3,  6000., 1.5,  7000., 1.8,  8000., 2.3, 10000., 2.9,
     &12000., 3.5, 14000., 4.2, 16000., 4.9, 18000., 5.6, 20000., 6.3,
     &25000., 7.0, 35000., 7.5, 50000., 8.0,100000., 8.5, 1.e20,  9.0/
      data tb77sp/ 1000., 0.8,  2000., 1.0,  3000., 1.4,  4000., 1.8,
     & 5000., 2.2,  6000., 2.6,  7000., 3.0,  8000., 3.5, 10000., 4.0,
     &12000., 4.5, 14000., 5.0, 16000., 5.5, 18000., 6.0, 20000., 6.5,
     &25000., 7.0, 35000., 7.5, 50000., 8.0,100000., 8.5,  1.e20, 9.0/
      data tabm/    2000., 0.0,  4000., 0.0,  6000., 0.0,  8000., 0.0,
     &10000., 0.0, 12000., 0.0, 14000., 0.0, 16000., 0.0, 20000., 0.0,
     &24000., 0.0, 28000., 0.0, 32000., 0.0, 36000., 0.0, 40000., 0.0,
     &50000., 0.0, 70000., 0.0,100000., 0.0,200000., 0.0,  1.e20, 0.0/
      data tabs/    1000., 0.0,  2000., 0.0,  3000., 0.0,  4000., 0.0,
     & 5000., 0.0,  6000., 0.0,  7000., 0.0,  8000., 0.0, 10000., 0.0,
     &12000., 0.0, 14000., 0.0, 16000., 0.0, 18000., 0.0, 20000., 0.0,
     &25000., 0.0, 35000., 0.0, 50000., 0.0,100000., 0.0, 1.e20,  0.0/
      data tabsp/   1000., 0.0,  2000., 0.0,  3000., 0.0,  4000., 0.0,
     & 5000., 0.0,  6000., 0.0,  7000., 0.0,  8000., 0.0, 10000., 0.0,
     &12000., 0.0, 14000., 0.0, 16000., 0.0, 18000., 0.0, 20000., 0.0,
     &25000., 0.0, 35000., 0.0, 50000., 0.0,100000., 0.0,  1.e20, 0.0/
      data tab87m/  8000., 2.4, 16000., 3.8, 24000., 4.8, 36000., 5.9,
     &             48000., 6.9, 64000., 7.7,  1.e20, 8.5/
      data tab87h/  5200., 1.8, 10400., 3.0, 18000., 4.5, 28000., 5.8,
     &             40000., 6.9, 52000., 7.7,  1.e20, 8.5/
      data tab87s/  5200., 1.8, 10400., 3.0, 15600., 4.5, 23400., 5.8,
     &             31200., 6.9, 41600., 7.7,  1.e20, 8.5/
      data tab94m/  8000., 2.2, 16100., 3.2, 24000., 4.7, 36000., 6.0,
     &             48100., 7.1, 64000., 7.9,  1.e20, 8.5/
      data tab94s/  5500., 1.7, 11000., 3.0, 16000., 4.7, 27000., 6.0,
     &             31200., 7.1, 41600., 7.9,  1.e20, 8.5/
      data tab94h/  7000., 1.7, 14000., 3.2, 20000., 4.7, 33000., 6.0,
     &             48100., 7.1, 64000., 7.9,  1.e20, 8.5/
c rates for 95-97  for single and head of households are the same
      data tab95s/  5000., 1.7,  6000., 2.5, 10000., 3.2, 11000., 3.3,
     &             15000., 4.7, 16000., 4.8, 26000., 6.,
     &             42000., 7.1, 65000., 7.9, 1.e20,  8.5/
      data tab95h/  7000., 1.7,  8000., 3.1, 14000., 3.2, 20000., 4.7,
     &             33000., 6. , 56000., 7.1, 83000., 7.9, 1.e20,  8.5/
      data tab95m/  7000., 2.2,  8000., 2.3, 16000., 3.2, 23000., 4.7,
     &             24000., 4.8, 40000., 6. , 56000., 7.1, 88000., 7.9,
     &             1.e20,  8.5/
      data tab95sep/  3000., 2.2,  4000., 2.3, 8000., 3.2, 12000., 4.7,
     &               20000., 6. , 32000., 7.1, 50000.,7.9, 1.e20,  8.5/
      data tab96m/  7000., 1.7,  8000., 1.8, 16000., 3.2, 24000., 4.7,
     &             40000., 6. , 64000., 7.1,100000., 7.9, 1.e20,  8.5/
      data tab98s/  5000., 1.7,  6000., 2.5, 10000., 3.2, 11000., 3.3,
     &             15000., 4.7, 16000., 4.8, 26000., 6.,
     &             42000., 7.1, 65000., 7.9, 1.e20,  8.2/
      data tab98h/  7000., 1.7,  8000., 3.1, 14000., 3.2, 20000., 4.7,
     &             33000., 6. , 56000., 7.1, 83000., 7.9, 1.e20,  8.2/
      data tab98m/  7000., 1.7,  8000., 1.8, 16000., 3.2, 24000., 4.7,
     &             40000., 6. , 64000., 7.1,100000., 7.9, 1.e20,  8.2/
      data eldm85/    30000., 6000., 33000., 5000., 36000., 4000.,
     & 39000., 3000., 42000., 2000., 45000., 1000.,  1.e20,    0./
      data elds85/    18000., 6000., 19500., 5000., 21000., 4000.,
     & 22500., 3000., 24000., 2000., 25500., 1000.,  1.e20,    0./
      data eldp85/    15000., 6000., 16500., 5000., 18000., 4000.,
     & 19500., 3000., 21000., 2000., 22500., 1000.,  1.e20,    0./
      data eldm87/    30000., 8000., 33000., 7000., 36000., 6000.,
     & 39000., 5000., 42000., 4000., 45000., 3000., 48000., 2000.,
     & 51000., 1000.,  1.e20,    0./
      data elds87/    18000., 8000., 19500., 7000., 21000., 6000.,
     & 22500., 5000., 24000., 4000., 25500., 3000., 27000., 2000.,
     & 28500., 1000.,  1.e20,    0./
      data eldp87/    15000., 8000., 16500., 7000., 18000., 6000.,
     & 19500., 5000., 21000., 4000., 22500., 3000., 24000., 2000.,
     & 25500., 1000.,  1.e20,    0./
      data proptb /    1000.,  40.,   2000.,   50.,  3000.,   60.,
     &  4000.,   70.,  5000.,  80.,   6000.,   90.,  7000.,  100.,
     &  8000.,  110.,  9000., 120.,  10000.,  150., 11000.,  180.,
     & 12000.,  210., 13000., 240.,  14000.,  270., 15000.,  300.,
     & 16000.,  360.,  1.e20, 0./
      data low77/ 500.,  87., 103., 115., 125., 132., 209.,
     &           1000., 102., 131., 152., 172., 187., 307.,
     &           1500.,  91., 127., 156., 184., 204., 347.,
     &           2000.,  68., 111., 146., 183., 209., 362.,
     &           2500.,  39.,  89., 128., 173., 203., 363.,
     &           3000.,  10.,  60., 106., 157., 192., 354.,
     &           3500.,   5.,  29.,  79., 137., 177., 336.,
     &           4000.,   3.,   5.,  49., 115., 158., 314.,
     &           4500.,   0.,   4.,  17.,  89., 136., 288.,
     &           5000.,   0.,   3.,   8.,  62., 113., 255.,
     &           5500.,   0.,   0.,   4.,  33.,  89., 220.,
     &           6000.,   0.,   0.,   3.,  13.,  62., 183.,
     &           6500.,   0.,   0.,   0.,   7.,  34., 143.,
     &           7000.,   0.,   0.,   0.,   3.,  15., 112.,
     &           7500.,   0.,   0.,   0.,   0.,   8.,  83.,
     & 8000., 0., 0., 0., 0., 4.,52., 8500., 0.,0.,0.,0.,0.,21.,
     & 9000., 0., 0., 0., 0., 0., 5.,1.e20,  0.,0.,0.,0.,0.,0./
      data low81/  500., 105., 120., 130., 140., 150., 230.,
     &            1000., 130., 155., 180., 205., 225., 325.,
     &            1500., 120., 160., 195., 230., 250., 355.,
     &            2000., 110., 155., 190., 235., 265., 370.,
     &            2500.,  80., 135., 180., 225., 260., 375.,
     &            3000.,  50., 110., 160., 215., 245., 365.,
     &            3500.,  30.,  80., 135., 200., 240., 345.,
     &            4000.,  20.,  50., 105., 185., 230., 320.,
     &            4500.,  10.,  30.,  75., 160., 210., 290.,
     &            5000.,   5.,  15.,  50., 135., 190., 270.,
     &            5500.,   0.,  10.,  30., 115., 160., 230.,
     &            6000.,   0.,   5.,  15.,  80., 140., 190.,
     &            6500.,   0.,   0.,  10.,  50., 120., 150.,
     &            7000.,   0.,   0.,   5.,  35.,  95., 120.,
     &            7500.,   0.,   0.,   0.,  25.,  65.,  90.,
     & 8000., 0., 0., 0.,15.,40., 60.,8500.,0.,0.,0.,5.,25.,45.,
     & 9000., 0., 0., 0., 0.,15.,30., 9500.,0.,0.,0.,0., 5.,20.,
     &10000., 0., 0., 0., 0., 0.,10., 1.e20,0.,0.,0.,0., 0.,0./
      data low94/  500., 120., 150., 175., 200., 225., 320.,
     &            1000., 135., 185., 225., 265., 300., 415.,
     &            1500., 135., 190., 235., 290., 325., 435.,
     &            2000., 135., 190., 235., 290., 325., 450.,
     &            2500., 135., 190., 240., 290., 325., 450.,
     &            3000., 135., 190., 240., 290., 325., 450.,
     &            3500., 135., 190., 240., 290., 325., 450.,
     &            4000., 135., 190., 240., 300., 335., 450.,
     &            4500., 135., 190., 240., 300., 355., 450.,
     &            5000., 115., 150., 205., 300., 355., 450.,
     &            5500.,  95., 130., 165., 260., 355., 430.,
     &            6000.,  75., 110., 145., 220., 315., 410,
     &            6500.,  55.,  90., 125., 180., 275., 370.,
     &            7000.,  35.,  70., 105., 140., 235., 330.,
     &7500.,15.,50.,85.,120.,195.,290., 8000.,10.,20.,50.,80.,130.,220.,
     &8500.,10.,20.,30., 60., 90.,180., 9000.,10.,20.,30.,40., 70.,140.,
     &9500.,10.,20.,30., 40., 60.,100.,10000.,10.,20.,30.,40., 50., 80.,
     &11500.,10.,20.,30.,40., 50., 60.,14000., 5.,10.,15.,20., 25., 30.,
     &            1.e20,   0.,   0.,   0.,   0.,   0.,   0./
      data low98/  500., 120., 160., 200., 240., 280., 320.,
     &            1000., 135., 195., 250., 310., 350., 415.,
     &            1500., 135., 195., 250., 310., 350., 435.,
     &            3500., 135., 195., 250., 310., 350., 450.,
     &            4500., 135., 195., 250., 310., 355., 450.,
     &            5000., 125., 190., 240., 305., 355., 450.,
     &            5500., 115., 175., 230., 295., 355., 430.,
     &            6000., 105., 155., 210., 260., 315., 410.,
     &            7000.,  90., 130., 170., 220., 275., 370.,
     &            8000.,  80., 115., 145., 180., 225., 295.,
     &            9000.,  70., 105., 135., 170., 195., 240.,
     &           10000.,  65.,  95., 115., 145., 175., 205.,
     &11000.,60.,80.,100.,130.,155.,185.,12000.,55.,70.,90.,110.,
     & 135.,160.,14000.,50.,65.,85.,100.,115.,140.,15000.,45.,60.,
     &  75., 90.,  105., 120.,
     &16000.,40.,55.,70.,85.,95.,110.,17000.,35.,50.,65.,80.,85.,105.,
     &18000.,30.,45.,60.,70.,80.,95.,19000.,25.,35.,50.,60.,70.,80.,
     &20000.,20.,30.,40.,50.,60.,65.,21000.,15.,25.,30.,40.,50.,55.,
     &22000.,10.,20.,25.,35.,40.,45.,1.e20, 0., 0., 0., 0., 0., 0./
      data l77/38*0./
      data l81/42*0./
      data l94/46*0./
      data l98/48*0./
c      data std84/2230.,3400.,1700.,2230.,3400.,1700.,2230./
c      data std85/2390.,3540.,1770.,2390.,3540.,1770.,2390./
      data std86/3000.,4000.,2000.,3500.,4000.,2000.,3500./
      data std90/3250.,5450.,2725.,4750.,5450.,2725.,4750./
      data xmp/2*750.,5*1000.,2*0.,4*2000.,2050.,8*0./
      data food/2*0.,2*40.,5*45.,4*52.5/
      data foods/6000.,52.5, 9000.,38.,10500.,14.,1.e20,0./
      data foodm/9000.,52.5,14000.,38.,16000.,14.,1.e20,0./
      data amed/4*5.,9*7.5,5*0/
      data adf/4*1.,.7441,.6641,4*.867,8*1./
      data chlim/9*13936.,15808.,5*17680.,18200.,20137.,21424./
c
      rt=0.
      if(law.le.1986) then
        do 10 i=1,19
          tabs(2,i)=(nint(10.*tab77s(2,i)*adf(law)))/10.
          tabm(2,i)=(nint(10.*tab77m(2,i)*adf(law)))/10.
         tabsp(2,i)=(nint(10.*tb77sp(2,i)*adf(law)))/10.
10      continue
        if(law.ge.1983) then
          tabs(2,14)=5.6
          tabm(2,14)=5.6
          tabsp(2,14)=5.6
        endif
      endif
c     AGI
      mst=data(2)
      sep=data(3)
      if(mst.eq.1)mstat=1
      if(mst.eq.3.or.mst.eq.6)mstat=2
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)mstat=3
      agi = comnew(2)
      elded = 0.
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.ge.1981.and.law.le.1984) then
        elded=6000*data(9)
      else if(law.eq.1985.or.law.eq.1986) then
        if(mstat.eq.2)elded=tablk(eldp85,7,agi,data)*data(9)
        if(mstat.eq.1)elded=tablk(elds85,7,agi,data)*data(9)
        if(mstat.eq.3)elded=tablk(eldm85,7,agi,data)*data(9)
      else if(law.ge.1987) then
        nold=min(data(10)+data(9),data(7))
        if(mstat.eq.2)elded=tablk(eldp87,9,agi,data)*nold
        if(mstat.eq.1)elded=tablk(elds87,9,agi,data)*nold
        if(mstat.eq.3)elded=tablk(eldm87,9,agi,data)*nold
      endif
c     Itemized Deductions
      xitded=comnew(24)
c     Standard Deduction
      if(law.le.1985) then
        stded=comnew(3)
      else if(law.ge.1986.and.law.le.1989) then
        stded=std86(mst)
      else if(law.eq.1990) then
        stded=std90(mst)
      else if(law.ge.1991) then
        stded=comnew(3)
      endif
      if(law.ge.1982.and.law.le.1985)stded=stded+comnew(81)
      deduc = max(xitded,stded)
c     Exemptions
      if(law.eq.1984.or.law.eq.1985.or.law.ge.1991) then
        exemp=comnew(83)
      else
        exemp=xmp(law)*comnew(68)
      endif
c Taxable Income
      taxinc = max(0.,agi-elded-deduc-exemp)
c Statax Calculation
c before 1986
      if(law.le.1986) then
        if(mstat.eq.1)call look(tabs,taxinc,19,n,statax,1.,0.,rt)
        if(mstat.eq.2)call look(tabsp,taxinc,19,n,statax,1.,0.,rt)
        if(mstat.eq.3)call look(tabm,taxinc,19,n,statax,1.,0.,rt)
      else
c after 1986
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)mstat=3
        if(mst.eq.4)mstat=2
        if(mst.eq.1)mstat=1
c single
        if(mstat.eq.1) then
           if(law.ge.1987.and.law.le.1993) then
             call look(tab87s,taxinc,7,n,statax,1.,0.,rt)
           else if(law.eq.1994) then
             call look(tab94s,taxinc,7,n,statax,1.,0.,rt)
           else if(law.ge.1995.and.law.le.1997) then
             call look(tab95s,taxinc,10,n,statax,1.,0.,rt)
           else if(law.ge.1998) then
             call look(tab98s,taxinc,10,n,statax,1.,0.,rt)
           endif
c head of household
        else if(mstat.eq.2) then
           if(law.ge.1987.and.law.le.1993) then
              call look(tab87h,taxinc,7,n,statax,1.,0.,rt)
           else if(law.eq.1994) then
              call look(tab94h,taxinc,7,n,statax,1.,0.,rt)
           else if(law.ge.1995.and.law.le.1997) then
              call look(tab95h,taxinc,8,n,statax,1.,0.,rt)
           else if(law.ge.1998) then
              call look(tab98h,taxinc,8,n,statax,1.,0.,rt)
           endif
        else
c married
           taxy=taxinc*sep
           if(law.ge.1987.and.law.le.1993) then
              call look(tab87m,taxy,7,n,statax,1.,0.,rt)
           else if(law.eq.1994) then
              call look(tab94m,taxy,7,n,statax,1.,0.,rt)
           else if(law.eq.1995) then
              if(sep.eq.1)then
                call look(tab95m,taxinc,9,n,statax,1.,0.,rt)
              else
                call look(tab95sep,taxinc,8,n,statax,1.,0.,rt)
              endif
           else if(law.eq.1996.or.law.eq.1997) then
              call look(tab96m,taxy,8,n,statax,1.,0.,rt)
           else
              call look(tab98m,taxy,8,n,statax,1.,0.,rt)
           endif
           if(law.ne.1995) statax=statax/sep
        endif
      endif
c     Credits
c  all credits are refundable
      credit=0.
c
c Low Income Comprehensive Tax Rebate
c
      ncred=min(data(7)+data(8)+data(9)+data(10),6.)
c     actually starts in 1984?
      if(law.ge.1985)ncred=min(ncred+data(9)+data(10),6.)
      ycred=0.
      if(law.le.1980) then
c before 1980
        do 15 i=1,19
          l77(1,i)=low77(0,i)
          l77(2,i)=low77(ncred,i)
15      continue
        ycred = tablk(l77,19,hy,data)
c 1981 - 1993
      else if(law.ge.1981.and.law.le.1993) then
        do 25 i=1,21
          l81(1,i) = low81(0,i)
          l81(2,i) = low81(ncred,i)
25      continue
        ycred = tablki(l81,21,hy,data)
c 1994 -1997
      else if(law.ge.1994.and.law.le.1997) then
        do 35 i=1,23
          l94(1,i) = low94(0,i)
          l94(2,i) = low94(ncred,i)
35      continue
        ycred = tablki(l94,23,hy,data)
c 1998+
      else
        do 45 i=1,24
          l98(1,i) = low98(0,i)
          l98(2,i) = low98(ncred,i)
45      continue
        ycred = tablki(l98,24,hy,data)
      endif
c
c  low income food and medical crdt
c
      if(law.le.1985) then
        xtra = (food(law)*ncred) + max(amed(law)*ncred,.04*comnew(20))
      else if(law.ge.1986.and.law.le.1989) then
        if(ycred.gt.0.) xtra = (data(7)+data(8))*food(law)
      else if(law.ge.1990) then
        if(data(2).eq.1) then
          xtra = tablki(foods,4,hy,data)*(data(7)+data(8))
        else
          xtra = tablki(foodm,4,hy/sep,data)*(data(7)+data(8))
        endif
      endif
c
c child day care credit only since 1981
c
      child=0.
      exp=0.
      chcr=0.
      if(law.ge.1981) then
       if(hy.lt.chlim(law)) then
        child = min(data(8),4.)
        exp = min(.4*data(64),480.*child)
        chcr = max(0.,min(1200.,exp)-comnew(76))
       endif
      endif
c
c  property tax rebate for persons 65 or over
c                      with a Modified AGI of r16,000 or less
c
      pcred=0.
      if(data(9).gt.0..and.hy.le.16000.) then
       pmax=tablki(proptb,7,hy,data)
       if(law.ge.1981) pmax=pmax/2
       if(law.ge.1985) pmax=pmax/data(3)
       ptax=data(51)+.06*rent
       pcred=twn(ptax-pmax,0.,250.)
      endif
      credit = ycred + xtra + chcr + pcred
      statax=statax-credit
c
c     changed 2/13/91 for new accounting of property tax credit
c credit for state and local taxes not included
      return
      end
c   NEW YORK
c   state 33
c   Updated through 1998             June 25,1999
      subroutine nytax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/rates/mrate
      real mrate
      dimension data(255),comnew(255)
      real famded, lowfam(2,9), hifam1(2,7), hifam2(2,9), famtab(2,4)
c tax rates for NY State Tax
      real tab(2,15), tab86(2,13)
      real tab87m(2,8), tab87s(2,8),tab87h(2,8)
      real tab88m(2,7), tab88s(2,7), tab88h(2,7), ptab85(2,8)
      real tab89m(2,5), tab89s(2,5), tab89h(2,5)
      real tab95m(2,5), tab95s(2,5), tab95h(2,5)
      real tab96m(2,5), tab96s(2,5), tab96h(2,5)
      real tab97m(2,5), tab97s(2,5), tab97h(2,5)
      real pmxt78(2,4), eldmax78(2,4), ptab78(2,4), eldtab78(2,4)
      real eldmax81(2,3), ptab81(2,4), eldtab81(2,5), ptab82(2,5)
      real max78(2,3),max80(2,4),max81(2,5),max85(2,6),max86(2,6)
      real child96(2,12)
      dimension stdr(1977:1984),stdmax(1977:1984)
      dimension stdm(1977:1998),stds(1977:1998),stdh(1977:1998)
      dimension xded(7),xmp(1977:1998)
      dimension htab1(2,5),htabs(2,7),htabm(2,8),htabd(2,4)
      data lowfam/    31000.,    0., 32000.,  500., 33000., 1000.,
     & 34000., 1500., 35000., 2000., 36000., 2500., 37000.,    0.,
     & 38000.,  0.,  1.e20,  1.e20/
      data hifam1/    31000., 3000., 32000., 2500., 33000., 2000.,
     & 34000., 1500., 35000., 1000., 36000.,  500.,  1.e20,    0./
      data hifam2/    31000., 4000., 32000., 3500., 33000., 3000.,
     & 34000., 2500., 35000., 2000., 36000., 1500., 37000., 1000.,
     & 38000.,  500.,  1.e20,    0./
      data child96/   10000., .3  , 10400., .295, 10800., .285,
     & 11200.,.275, 11600., .265, 12000., .255, 12400., .245,
     & 12800.,.235, 13200., .225, 13600., .215, 13999., .205,
     &  1.e20,.2  /
      data tab/      1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 13000.,  8., 15000.,  9., 17000., 10.,
     & 19000., 11., 21000., 12., 23000., 13., 25000.,  0., 30000.,  0.,
     &  1.e20,  0./
      data tab86/    1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 13500.,  8., 16000.,  9., 18500., 10.,
     & 21000., 11., 23500., 12., 26000., 13.,  1.e20, 13.5/
      data tab87m/   1700.,  2.,  5000.,  3.,  8300.,  4., 11700.,  5.,
     & 15000.,  6., 18300.,  7., 23300.,  8.,  1.e20,  8.5/
      data tab87s/   1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 14000.,  8.,  1.e20,  8.5/
      data tab87h/   1300.,  2.,  3400.,  3.,  5600.,  4.,  7800.,  5.,
     & 10100.,  6., 12400.,  7., 15400.,  8.,  1.e20,  8.5/
      data tab88m/   6000.,  3., 10200.,  4., 14600.,  5., 18800.,  6.,
     & 24800.,  7., 34000.,  8.,  1.e20,  8.375/
      data tab88s/   3000.,  3.,  5100.,  4.,  7300.,  5.,  9400.,  6.,
     & 12400.,  7., 17000.,  8.,  1.e20,  8.375/
      data tab88h/   3800.,  3.,  6000.,  4.,  8300.,  5., 10500.,  6.,
     & 13600.,  7., 18300.,  8.,  1.e20,  8.375/
      data tab89m/  11000.,  4., 16000.,  5., 22000.,  6., 26000.,  7.,
     & 1.e20,  7.875/
      data tab89s/   5500.,  4.,  8000.,  5., 11000.,  6., 13000.,  7.,
     & 1.e20,  7.875/
      data tab89h/   7500.,  4., 11000.,  5., 15000.,  6., 17000.,  7.,
     & 1.e20,  7.875/
      data tab95m/  11000.,  4., 16000.,  5., 22000.,  6., 26000.,  7.,
     & 1.e20,  7.59375/
      data tab95s/   5500.,  4.,  8000.,  5., 11000.,  6., 13000.,  7.,
     & 1.e20,  7.59375/
      data tab95h/   7500.,  4., 11000.,  5., 15000.,  6., 17000.,  7.,
     & 1.e20,  7.59375/
      data tab96m/  11000.,  4., 16000.,  5., 22000.,  6., 26000.,  7.,
     & 1.e20,  7.125/
      data tab96s/   5500.,  4.,  8000.,  5., 11000.,  6., 13000.,  7.,
     & 1.e20,  7.125/
      data tab96h/   7500.,  4., 11000.,  5., 15000.,  6., 17000.,  7.,
     & 1.e20,  7.125/
      data tab97s/   8000.,  4., 11000., 4.5, 13000.,5.25, 20000., 5.9,
     & 1.e20,  6.85/
      data tab97m/  16000.,  4., 22000., 4.5, 26000.,5.25, 40000., 5.9,
     & 1.e20,  6.85/
      data tab97h/  11000.,  4., 15000., 4.5, 17000.,5.25, 30000., 5.9,
     & 1.e20,  6.85/
      data famtab/   1000.,  2.,  3000.,  3.,  4000.,  4.,  1.e20,9999./
      data htab1/5000.,65., 6000.,50., 7000.,40.,25000.,35.,  1.e20,0./
      data htabs/5000.,75., 6000.,60., 7000.,50.,20000.,45., 25000.,40.,
     &          28000.,20., 1.e20,0./
      data htabm/5000.,75., 6000.,60., 7000.,50.,20000.,45., 25000.,40.,
     &          28000.,35.,32000.,15., 1.e20,0./
      data htabd/20000., 15., 25000., 10., 32000., 5., 1.e20, 0./
c     not 77
      data max78/ 21000.,  0., 23000.,   1.,  1.e20,  2./
      data max80/ 19000.,  0., 21000.,   1., 23000.,  2., 1.e20,   3./
      data max81/ 17000.,  0., 19000.,   1., 21000.,  2.,
     &            23000.,  3.,  1.e20,   4./
      data max85/ 15000,   0., 17000.,   .5, 19000., 1.5, 21000., 2.5,
     &            23000., 3.5,  1.e20, 4.25/
      data max86/ 16000.,  0., 18500.,   .5, 21000., 1.5, 23500., 2.5,
     &           26000., 3.5,  1.e20,  4./
      data xmp/2*650.,700.,2*750.,3*800.,2*850.,900.,11*1000./
      data stdr/.15,3*.16,4*.17/
      data stdm/1500.,3*1900.,4*2000.,2750.,3000.,5300.,8500.,6*9500.,
     &10800.,12350.,2*13000./
      data stds/1000.,3*1400.,4*1500.,2500.,2600.,3600.,5000.,6*6000.,
     & 6600.,7400.,2*7500./
      data stdh/10*0., 4600., 6000., 6*7000.,8150.,10000.,2*10500./
      data stdmax/2000.,3*2400.,4*2500./
      data pmxt78/  5400.,  20.,  7200., 15., 12000., 10.,  1.e20, 0./
      data eldmax78/7200., 200., 10000., 40., 12000., 15.,  1.e20, 0./
      data ptab78/  5400.,  .05, 10000., .06, 12000., .07,  1.e20,1.e20/
      data eldtab78/3600.,  .04,  5400., .05,  7200., .06,  1.e20,1.e20/
      data eldmax81/7200., 250., 13500.,100.,  1.e20,  0./
      data ptab81/  5400.,  .05, 10000., .06, 13500., .07,  1.e20,1.e20/
      data eldtab81/3600.,  .04,  5400., .05,  7200., .06,  13500,  .07,
     &              1.e20,1.e20/
      data ptab82/  3600.,  .04,  5400.,.045, 10000.,.055, 16000., .065,
     &            2*1.e20/
      data ptab85/  3000., .035,  5000., .04,  7000.,.045,  9000.,  .05,
     &             11000., .055,  14000.,.06, 18000.,.065,  1.e20,   0./
      data xded/ 100000., 200000., 100000.,150000., 200000., 100000.,
     & 150000./
c
c     The federal disability income exclusion figure in to the NY pnsion
c     exclusion, but it's not worth calculating since we have no
c     SOI variable post-84, when
      rt=0.
      mst=data(2)
      sep=data(3)
c     New York State AGI ----------------
      agi=comnew(2)-data(22)-min(data(20)+data(72),data(9)*20000.)
      if(law.eq.1977)  agi=agi+(.2*max(0.,comnew(5)))
      if(law.ge.1978.and.law.le.1982)agi=agi+(.1*max(0.,comnew(5)))
      if(law.ge.1984)agi=agi-comnew(79)
c     Standard Deduction ----------------
      mst=data(2)
      if(law.le.1984) then
        if(mst.eq.1)stded=twn(stdr(law)*agi,stds(law),stdmax(law))
        if(mst.ne.1) then
          stded=twn(stdr(law)*agi,stdm(law),stdmax(law))
          stded=stded/sep
        endif
      else if(law.ge.1985) then
        if(mst.eq.1) then
           stded=stds(law)
        else if(mst.eq.4.or.mst.eq.7) then
           stded=stdh(law)
        else
           stded=stdm(law)/sep
        endif
      endif
c     Standard deductions for dependents
        if(law.ge.1987.and.law.le.1995) then
          if(data(103).ge.1987.and.data(4).eq.1)
     &     stded=2800.
        else if(law.eq.1996) then
          if(data(103).ge.1987.and.data(4).eq.1)
     &     stded=2900.
        else
          if(data(103).ge.1987.and.data(4).eq.1)
     &     stded=3000.
        endif
c     Itemized Deductions
      xitded=(comnew(24)-data(50))*comnew(26)
c  reduced itemized deducs for high income taxpayers
      reduce = 0.
      xover = 0.
      if(law.ge.1988) then
        if(agi.gt.100000..and.agi.le.475000)
     &    xover=(twn(agi-xded(mst),0.,50000.))/50000.
        if(agi.gt.475000.and.agi.le.525000)xover=(agi-475000.)/50000.
        if(agi.gt.525000)xover=2.
        if(law.eq.1988)reduce=xover*.1
        if(law.eq.1989)reduce=xover*.25
        xitded=max(0.,xitded-(xitded*reduce))
      endif
      deduc=max(stded,xitded)
c Exemptions for Dependents ONLY
      if(law.le.1987) then
         exemp=comnew(68)*xmp(law)
      else
         exemp=data(8)*xmp(law)
      endif
c Taxable Income
      taxinc=max(0.,agi-deduc-exemp)
      taxy = taxinc
c     family adjustment; allows deduction of income taxed at usual rates,
c     ONLY for 1985-1986
      famded = 0.
      if((mst.eq.2.or.mst.eq.3.or.mst.eq.6).and.
     &(law.eq.1985.or.law.eq.1986)) then
c     based on combined income of separate filers
        if(mst.ne.2)taxy=taxinc*2.
        if(law.eq.1985) then
          lowfam(2,7)=1.e20
          lowfam(2,8)=1.e20
          if(taxy.le.6000) then
            famded=max(0.,(.5*taxy)-tablk(lowfam,9,agi,data))
          else if(taxy.gt.6000.and.taxy.le.36000.) then
            famded=tablk(hifam1,7,agi,data)
          endif
        else if(law.eq.1986) then
          lowfam(2,7)=1000.
          lowfam(2,8)=500.
          if(taxy.le.8000) then
            famded=max(0.,(.5*taxy)-tablk(lowfam,9,agi,data))
          else if(taxy.gt.8000.and.taxy.le.38000.) then
            famded=tablk(hifam2,9,agi,data)
          endif
        endif
        if(famded.gt.4000)write(*,*)'ERROR IN NYTAX, FAM. ADJ. > 4,000'
        taxinc=max(0.,taxinc-famded)
      endif
c
c  Real Property Tax deduction ONLY for1979 and aged
c  This amount is allowed ONLY if you do not claim the
c  Real Property Tax Credit
      realded=0.
      if(law.eq.1979.and.data(9).gt.0.) then
        renttx=0.
        if(rent.le.300*12)renttx=.25*rent
        ptax=0.
c  estimated value of property tax to keep home w/in property value limit
        if(data(51).le.2000)ptax=data(51)
        ptax=max(renttx,ptax)
       if(hy.lt.5400)then
          realded=0.
        else if(hy.ge.5400.and.hy.lt.7200) then
          if(ptax.gt.(.06*hy))realded=450.
        else if(hy.ge.7200.and.hy.lt.10000) then
          if(ptax.gt.(.06*hy))realded=300.
        else if(hy.ge.10000.and.hy.lt.12000) then
          if(ptax.gt.(.07*hy))realded=250.
        else if(hy.ge.12000) then
          realded=0.
        endif
      taxinc=max(0.,taxinc-realded)
      endif
c ------------------
c     New York State tax calculation
c     marital status for tax rates schedules
      if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)mri=1.
      if(data(2).eq.4.or.data(2).eq.7)mri=2.
      if(data(2).eq.2.or.data(2).eq.5)mri=3.
c     The state maximum tax rates were reduced year by year
      if(law.eq.1977) then
        tab(2,13)=14.
        tab(2,14)=15.
        tab(2,15)=15.
      else if(law.eq.1978) then
        tab(2,13)=14.
        tab(2,14)=14.
        tab(2,15)=15.
      else if(law.ge.1979.and.law.le.1984) then
        tab(2,13)=14.
        tab(2,14)=14.
        tab(2,15)=14.
      else if(law.eq.1985) then
        tab(2,13)=13.75
        tab(2,14)=13.75
        tab(2,15)=13.75
      endif
      if(law.le.1985) then
       call look(tab,taxinc,15,n,statax,1.,0.,rt)
      else if(law.eq.1986) then
       call look(tab86,taxinc,13,n,statax,1.,0.,rt)
      else if(law.eq.1987) then
       if(mri.eq.1)call look(tab87s,taxinc,8,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab87h,taxinc,8,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab87m,taxinc,8,n,statax,1.,0.,rt)
      else if(law.eq.1988) then
       if(mri.eq.1)call look(tab88s,taxinc,7,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab88h,taxinc,7,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab88m,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1989.and.law.le.1994) then
       if(mri.eq.1)call look(tab89s,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab89h,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab89m,taxinc,5,n,statax,1.,0.,rt)
      else if(law.eq.1995) then
       if(mri.eq.1)call look(tab95s,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab95h,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab95m,taxinc,5,n,statax,1.,0.,rt)
      else if(law.eq.1996) then
       if(mri.eq.1)call look(tab96s,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab96h,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab96m,taxinc,5,n,statax,1.,0.,rt)
      else
       if(mri.eq.1)call look(tab97s,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.2)call look(tab97h,taxinc,5,n,statax,1.,0.,rt)
       if(mri.eq.3)call look(tab97m,taxinc,5,n,statax,1.,0.,rt)
      endif
c     tax on shifted 'family adjustment' income
c The Tax Reform and Reduction Act of 1987 has eliminated the difficult
c maximum tax and family adjustment calculations
c
c Family adjustment ONLY for 1985-1986 and for married people :
c joint and separate
      famtax = 0.
      if(famded.gt.0)call look(famtab,famded,4,n,famtax,1.,0.,frt)
      statax = statax + famtax
c Maximum Tax on personal service income  ONLY for 1978-1986
      save = 0.
      if(law.ge.1978.and.law.le.1986) then
c     psinc - personal service income
        psinc = max(data(94),data(11)+data(17)+data(20)+data(72)+
     &  .3*(data(75)+data(79)-data(80)),0.)
        psinc = max(0.,psinc-data(26)-comnew(12)-comnew(14))
c
        percen = 0.
        if(agi.ne.0) percen = psinc/agi
c     pstaxinc - Personal Service Taxable income
        pstaxinc=percen*taxy
        pstaxinc=max(0.,pstaxinc-max(data(81),comnew(36)))
c     subtract the 'extra' tax on personal income over a certain level
        if(law.eq.1978.or.law.eq.1979) then
          call look(max78,pstaxinc,3,n,save,1.,0.,psrt)
        else if(law.eq.1980) then
          call look(max80,pstaxinc,4,n,save,1.,0.,psrt)
        else if(law.ge.1981.and.law.le.1984) then
          call look(max81,pstaxinc,5,n,save,1.,0.,psrt)
        else if(law.eq.1985) then
          call look(max85,pstaxinc,6,n,save,1.,0.,psrt)
        else if(law.eq.1986) then
          call look(max86,pstaxinc,5,n,save,1.,0.,psrt)
        endif
      endif
      statax = statax - save
c     1987-1988 the maximum tax on personl service income is replaced
c     with an extra tax on unearned income
      unytax = 0.
      if(law.eq.1987.and.law.eq.1988) then
        unearny=data(12)+data(14)+comnew(5)+data(82)
c     unearned income also includes certain lump sum distributions, but
c       can't measure
        if(law.eq.1987)pcent=.03
        if(law.eq.1988)pcent=.02
        if((agi.lt.200000.and.sep.ne.2).or.
     &     (agi.lt.150000.and.sep.eq.2)) then
          unytax=(max(0.,(agi - 100000./sep))/100000.)*
     &    pcent*unearny
        else if((agi.ge.200000.and.sep.ne.2).or.
     &          (agi.ge.150000.and.sep.eq.2)) then
          unytax=pcent*unearny
        endif
      endif
      statax = statax + unytax
c WHO MUST FILE? ------------------------
c before 1986
      if((law.le.1985).and.
     & (agi.le.2500*data(7)*sep.or.agi.le.exemp))statax = 0.
c for 1986
      if((law.eq.1986).and.
     & ((mst.ne.1.and.agi.le.8000.).or.
     &  (mst.eq.1.and.agi.le.4000.)).or.
     & (agi.le.exemp)) statax = 0.
c for 1987
      if((law.eq.1987).and.
     & ((mst.eq.1.and.data(4).eq.1.and.agi.le.2800.).or.
     &  (mst.eq.1.and.data(4).ne.1.and.agi.le.3600.).or.
     &  (mst.eq.3..or.mst.eq.6.and.agi.le.2650.).or.
     &  ((mst.eq.2..or.mst.eq.4.or.mst.eq.5).and.agi.le.4000.)))
     &  statax = 0.
c for 1988 - 1995
      if(law.ge.1988) then
        if(data(4).ne.1.and.agi.le.4000.) statax = 0.
        if((data(4).eq.1).and.
     &     (((law.ge.1988.and.law.le.1995).and.agi.le.2800.).or.
     &      (law.eq.1996.and.agi.le.2900.).or.
     &      (law.ge.1997.and.agi.le.3000.)))
     &  statax = 0.
      endif
c----------------------------------------
c     CREDITS
c     CHILD and Dependant Care is refundable in 1977 only and
c     beginning with tax year 1996
      if(law.eq.1977) chcr=.2*comnew(53)
      if(law.gt.1977.and.law.le.1995) chcr=min(statax,.2*comnew(53))
      if(law.eq.1996)
     &  chcr = comnew(53)*tablk(child96,12,agi,data)
      if(law.eq.1997) then
       if(agi.le.10000.) then
          percent = .6
       else if(agi.gt.10000.and.agi.lt.14000.) then
          percent = .595 - .0001*(agi - 10100.)
       else
          percent = .2
       endif
       chcr = comnew(53)*percent
      endif
      if(law.ge.1998) then
        if(agi.le.17000.) then
          percent = 1.
       else if(agi.gt.17000.and.agi.lt.30000.) then
          percent = .997 - .00000615*(agi - 17100.)
       else
          percent = .2
       endif
       chcr = comnew(53)*percent
      endif
      if(law.eq.1977.or.law.ge.1996) then
         statax = statax - chcr
      else
         statax = max(0.,statax - chcr)
      endif
c     ENERGY credit - non refundable
      encred=0.
      if(law.eq.1984.or.law.eq.1985)encred=min(data(38),2750.)
      statax = max(0.,statax - encred)
c----------------------------------------
c     household credit: not refundable
      hcred=0.
      if(data(105).ne.1) then
        if(mst.ne.3.and.mst.ne.6)hhy=hy
        if(mst.eq.3.or.mst.eq.6)hhy=hy*2.
        if(law.ge.1978.and.law.le.1985) then
           hcred=tablk(htab1,5,hhy,data)+xif(law.ge.1982,5.)
        else if(law.ge.1986) then
          if(mst.eq.1)hcred = tablk(htabs,7,hhy,data)
          if(mst.ne.1)hcred = tablk(htabm,8,hhy,data)+(comnew(68)*
     &     tablk(htabd,4,hhy,data))
        endif
      endif
      statax = max(0.,statax - hcred)
c----------------------------------------
c Real Property Tax Credit - refundable
c elderly have bigger deductions.
      if(law.le.1980) then
        ptax=(.25*rent)+(.5*data(51))
      else
        ptax=.25*rent+data(51)
      endif
      if(law.eq.1977) then
        pcred=0.
      else if(law.ge.1978.and.law.le.1980) then
       if(law.eq.1979.and.realded.gt.0.) then
        pcred = 0.
       else
        if(data(9).eq.0) then
          pmax=tablk(pmxt78,4,hy,data)
          pcred=twn(ptax-(hy*tablk(ptab78,4,hy,data)),0.,pmax)
        else if(data(9).gt.0) then
          pmax=tablk(eldmax78,4,hy,data)
          pcred=twn(ptax-(hy*tablk(eldtab78,4,hy,data)),0.,pmax)
        endif
       endif
      else if(law.eq.1981) then
        if(data(9).eq.0) then
          pmax=45.
          pcred=twn(ptax-(hy*tablk(ptab81,4,hy,data)),0.,pmax)
        else if(data(9).gt.0) then
          pmax=tablk(eldmax81,3,hy,data)
          pcred=twn(ptax-(hy*tablk(eldtab81,5,hy,data)),0.,pmax)
        endif
      else if(law.ge.1982.and.law.le.1984) then
        if(data(9).eq.0) then
          pmax=45.
        else if(data(9).gt.0) then
          pmax = 50.
          if(hy.le.7200)pmax=250
          if(hy.gt.7200.and.hy.le.16000)pmax=100.
        endif
        pcred=twn(ptax-(hy*tablk(ptab82,5,hy,data)),0.,pmax)
      else if(law.ge.1985) then
        if(data(9).gt.0.) pmax=86.+disap(hy,0.,18000.)*289.
        if(data(9).eq.0.) pmax=41.+disap(hy,0.,18000.)*34.
        pcred=twn(ptax-max(0.,hy)*tablk(ptab85,8,hy,data),0.,pmax)
      endif
c Schedule B - to be completed by renters
c      if(.25*rent.gt.1350.)pcred=0.
      statax = statax - pcred
c----------------------------------------
c New York State earned income credit - refundable
      earncr = xif(law.ge.1994,.075*comnew(59))
      statax = statax - earncr
c----------------------------------------
      credit = encred+hcred+pcred+earncr+chcr
c----------------------------------------
c     Other New York State Taxes (for expl,line41 of IT-201 for 1997)
c     alternative minimum tax:
c     xtinc- Total New York tax preference items.
      xtinc = data(81)+data(83)+data(87)+data(88)+data(89)
c     ded - specific deduction
      ded=5000./sep
      xtinc=max(xtinc-ded-statax,0.)
      statax=statax+.06*xtinc
      return
      end
c  NORTH CAROLINA
c  State 34
c
c  Updated through 1998    July 06,1999
      subroutine nctax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      real tab77(2,5), tabs89(2,2), tabh89(2,2), tabm89(2,2)
      real tabs91(2,3), tabh91(2,3), tabm91(2,3)
      real xemp(1990:1994),xexemp(1995:1998,2)
      dimension xmp(1977:1993),xmp2(1977:1993),xmpc(1977:1993)
      real h,w,hcred,wcred,lcred
c arrays tab..94 are for the child credit ,
c rates are the result of the sum rates for kids over 7 years old and
c under 7 years old (.22=.13+.09;.195=.115+.08;.17=.10+.07)
      real tabm94(2,3),tabs94(2,3),tabh94(2,3),ch95(4)
      data tabm94/25000.,.22,40000.,.195,1.e20,.17/
      data tabs94/15000.,.22,24000.,.195,1.e20,.17/
      data tabh94/20000.,.22,32000.,.195,1.e20,.17/
      data ch95/60000.,80000.,100000.,50000./
      data tab77 /2000.,3.,4000.,4.,6000.,5.,10000.,6.,1.e20,7. /
      data tabs89/12750., 6., 1.e20, 7./
      data tabh89/17000., 6., 1.e20, 7./
      data tabm89/21750., 6., 1.e20, 7./
      data tabs91/12750., 6.,  60000.,7.,1.e20, 7.75/
      data tabh91/17000., 6.,  80000.,7.,1.e20, 7.75/
      data tabm91/21250., 6., 100000.,7.,1.e20, 7.75/
      data xmp / 3*2000., 9*2100., 5*0. /
      data xmp2/ 3*1000., 9*1100., 5*0. /
      data xmpc/ 3*600.,700.,8*800., 5*0./
      data xemp/ 50., 150., 300., 350.,450./
      data xexemp/ 250.,   50., 150.,200.,
     &             500.,  550., 650.,700./
      rt=0.
      mstat = data(02)
c     AGI
      agi=comnew(2)
      if(law.le.1988)agi=agi+ data(62)
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.le.1986) then
        agi=agi+max(0.,comnew(5)-comnew(6))+max(0.,data(12)-comnew(4))+
     &   (data(82)-comnew(78))
        if(law.ge.1983.and.law.le.1986)agi=agi+comnew(32)
      endif
      if(law.ge.1989) then
        agi=agi-data(22)
        agi=max(0.,agi-min(data(20)+data(72),0.,data(9)*2000.))
      endif
c need to check this see page 8 1991 form??????
c Inna's answer is that calculations of North Car. taxable income
c haven't used calculations with agi (06/22/98)
      if(law.ge.1991) agi=agi-data(56)
      ch = 0.
      if(data(8).eq.1.)ch = 1
      if(data(8).ge.2)ch = 2
c      STATE TAXES BEFORE 1989
c      must divide up income, deductions, etc
c      before 1989, no joint filing allowed
c      itemized deductions somewhat different from federal deductions
      if(law.le.1988) then
c no carryover contributions allowed
        char = min((data(58)+data(59)),.15*max(0.,agi))
        propert=data(51)+data(53)+data(56)
        health=data(47)+data(48)+data(49)
        xitded=char+propert+data(57)+data(61)+
     &          data(62)+data(63)+max(health-.05*max(0.,agi),0.)
       if(law.le.1978) then
        xitded=xitded+min(data(64),4800.)
       else if(law.eq.1979.or.law.eq.1980) then
        xitded=xitded+min(data(64),ch*2000.)
       endif
       if(data(2).eq.2) then
c           calculate proportion of income for husbands and wives first
c           with the figures given for certain credits; if there is no
c           information in these, assign arbitrary fraction.
          if(data(85).gt.0.) then
            h=data(85)/(data(85)+data(86))
            w=data(86)/(data(85)+data(86))
          else if(data(85).eq.0.) then
            x=1
            h=x/3
            w=(x*2)/3
          endif
          yh=h*max(0.,agi)
          yw=w*max(0.,agi)
c  interest exclusion
          if(law.ge.1980.and.law.le.1982) then
            yh=max(0.,yh-min(100.,data(14)*h))
            yw=max(0.,yw-min(100.,data(14)*w))
          endif
c  have to figure deductions and exemptions separately
          xh=h*xitded
          xw=w*xitded
          if(h.gt.w) then
            eh=xmp2(law)
            ew=xmp(law)
          else
            ew=xmp2(law)
            eh=xmp(law)
          endif
          if(data(9).gt.1) then
            oh=1.
            ow=1.
          else if(data(9).eq.1) then
            oh=1.
            ow=0.
          else
            oh=0.
            ow=0.
          endif
          if(data(10).gt.1) then
            bh=1.
            bw=1.
          else if(data(10).eq.1) then
            bh=1.
            bw=0.
          else
            bh=0.
            bw=0.
          endif
c  also divided dependent exemptions
          ch=nint(data(8)*h)
          cw=data(8)-ch
          eh=eh+((oh+bh)*xmp(law))+(ch*xmpc(law))
          ew=ew+((ow+bw)*xmp(law))+(cw*xmpc(law))
          if(law.le.1979) then
            sth=min(.1*yh,500.)
            stw=min(.1*yw,500.)
          else if(law.ge.1980.and.law.le.1988) then
            sth=min(.1*yh,550.)
            stw=min(.1*yw,550.)
          endif
c  husband and wife required to deduct the same way
          if((xh+xw).gt.(sth+stw))then
            dedh=xh
            dedw=xw
          else
            dedh=sth
            dedw=stw
          endif
          taxyh=max(0.,yh-dedh-eh)
          taxyw=max(0.,yw-dedw-ew)
          call look(tab77,taxyh,5,n,staxh,1.,0.,hrt)
          call look(tab77,taxyw,5,n,staxw,1.,0.,wrt)
          taxinc = taxyh+taxyw
       else
          if(law.ge.1980.and.law.le.1982) agi=(max(0.,
     &                             agi-min(100.,data(14))))
          if(law.le.1979) then
            stded=min(.1*max(0.,agi),500.)
          else
            stded=min(.1*max(0.,agi),550.)
          endif
          deduc=max(stded,xitded)
          exemp=xmp(law)+(data(9)+data(10))*xmp2(law)+
     &            (data(8)*xmpc(law))
          taxinc=max(0.,agi-deduc-exemp)
          call look(tab77,taxinc,5,n,statax,1.,0.,rt)
       endif
      endif
C     STATE TAXES AFTER 1989
c     Standard Deduction
c     tax (not agi) calculation changes dramatically in 1989
      if(law.ge.1989) then
        if(mstat.eq.1) then
          stded=3000.
        else if(mstat.eq.4.or.mstat.eq.7) then
          stded=4400.
        else
          stded=5000./data(3)
        endif
c       Standard deduction for dependents
        if (law.ge.1994.and.law.le.1998.and.data(105).eq.1) then
         eary = comnew(37)
         if (law.eq.1998) eary = eary + 250.
         if(mstat.eq.1)  then
            stded = min(stded,max(500.,eary))
         else if(mstat.eq.4.or.mstat.eq.7) then
            stded = min(stded,max(500.,eary))
         else
            stded = min(stded,max(500.,eary))
         endif
        endif
c       Additions for standard deductions for age 65 or older or blind
        xndx=(data(9)+data(10))*sorm(int(data(2)),750.,600.)
        stded=stded+xndx
        if(comnew(26).eq.1) then
           deduc = min(data(50),max(comnew(24) - stded,0.))
        else
           deduc = max(comnew(3) - stded,0.)
        endif
c       no exemptions until 1990
        if(law.ge.1990.and.law.le.1994) then
           exemp=comnew(68)*xemp(law)
           if(comnew(2).gt.comnew(109))
     &         exemp = exemp*(1 - comnew(108))
        elseif(law.ge.1995) then
           exemphl = filing(mstat,60000.,100000.,80000.,50000.)
           if(comnew(2).lt.exemphl) then
             exemp = comnew(68)*xexemp(law,1)
           else
             exemp = comnew(68)*xexemp(law,2)*(1-comnew(108))
           endif
        endif
        deduc = deduc+exemp
        taxinc = max(0.,comnew(29) + deduc - data(22))
        if(law.le.1990) then
         if(mstat.eq.2.or.mstat.eq.5) then
           call look(tabm89,taxinc,2,n,statax,1.,data(2),rt)
         else if(mstat.eq.4.or.mstat.eq.7) then
           call look(tabh89,taxinc,2,n,statax,1.,0.,rt)
         else if(mstat.eq.1) then
           call look(tabs89,taxinc,2,n,statax,1.,0.,rt)
         else
           call look(tabm89,taxinc,2,n,statax,1.,-data(2),rt)
         endif
        else
         if(mstat.eq.4.or.mstat.eq.7) then
           call look(tabh91,taxinc,3,n,statax,1.,0.,rt)
         else if(mstat.eq.1) then
           call look(tabs91,taxinc,3,n,statax,1.,0.,rt)
         else
           tax1 = taxinc * data(3)
           call look(tabm91,tax1,3,n,stat1,1.,0.,rt)
           statax = stat1/data(3)
         endif
        endif
      endif
c     CREDITS
      credit = 0.
      lcred = 0.
      hcred = 0.
      wcred = 0.
c     first credit to be taken, low income credit through 1988.
      if(law.ge.1986.and.law.le.1988) then
        if(data(2).ne.2)then
          if(agi.le.5000)lcred=25.
          if(agi.le.10000.and.agi.gt.5000.)lcred=20.
          if(agi.le.15000.and.agi.gt.10000.)lcred=15.
          statax=max(statax-lcred,0.)
          credit = credit + lcred
        else if(data(2).eq.2)then
          if(yh.le.5000)hcred=25.
          if(yh.le.10000.and.yh.gt.5000.)hcred=20.
          if(yh.le.15000.and.yh.gt.10000.)hcred=15.
          staxh=max(staxh-hcred,0.)
          credit = credit + hcred
          if(yw.le.5000)wcred=25.
          if(yw.le.10000.and.yw.gt.5000.)wcred=20.
          if(yw.le.15000.and.yw.gt.10000.)wcred=15.
          staxw=max(staxw-wcred,0.)
          credit = credit + wcred
        endif
      endif
c  child care credit
      chcr=0.
      if(law.ge.1981.and.law.le.1984) then
        chcr=.07*min(ch*2000.,data(64))
      else if(law.ge.1985.and.law.le.1989) then
        chcr=.07*min(ch*2200.,data(64))
      else
c Assume for 1990 onward that one half of child expenses is for kids
c under 7 years old  and another half for kids over 7
        if(law.ge.1990.and.law.le.1993) then
           chcr = min(ch*2400.,(.07+.1)*.5*data(64))
        else
c Credit for Child and Dependent Care Expenses  for 1994 onward
c          for head of household
           if(mstat.eq.4.or.mstat.eq.7) then
             chcr = min(ch*2400.,
     &                tablk(tabh94,3,comnew(2),data)*.5*data(64))
c          for single
           else if(mstat.eq.1) then
             chcr = min(ch*2400.,
     &                tablk(tabs94,3,comnew(2),data)*.5*data(64))
c          for married jointly and separately
           else
             chcr = min(ch*2400.,
     &               tablk(tabm94,3,comnew(2)*data(3),data)*.5*data(64))
           endif
        endif
      endif
      statax = max(0.,statax - chcr)
      credit = credit + chcr
c Credit for solar heating, cooling, or hot water systems
c This credit was repealed in 1992
      if(law.le.1991) then
        ecred = min(1000.,.25*data(38))
        if(law.le.1988.and.data(2).eq.2) then
            if(staxh.gt.staxw)staxh = max(staxh-chcr,0.)
            if(staxw.ge.staxh)staxw = max(staxw-chcr,0.)
            if(staxh.gt.staxw)staxh = max(staxh-ecred,0.)
            if(staxw.ge.staxh)staxw = max(staxw-ecred,0.)
            statax = staxh+staxw
            rt = (hrt+wrt)/2.
        endif
        statax = max(0.,statax-ecred)
        credit = credit + ecred
      endif
c     Tax Credit for children since 1995
      if(law.ge.1995) then
        child = 0.
        mstat = data(02)
        ind = int(filing(mstat,1.,2.,3.,4.))
        if(comnew(2).le.ch95(ind))  child = data(8)*60.
        statax = max(0.,statax-child)
        credit = credit + child
      endif
c     Credit for charitable contributions since 1997
c     This credit can be claimed ONLY by taxpayers who claim
c     the standard deduction on their federal form
      if(law.ge.1997.and.comnew(26).eq.0.) then
         contr = .0275*max(0.,data(58)+data(59) - .02*comnew(2))
         statax = max(0.,statax - contr)
         credit = credit + contr
      endif
      return
      end
c  NORTH DAKOTA
c  State 35
c
c  Updated through 1998   June 17,1999
c
      subroutine ndtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/taxpar/dum(3),zbrack(7)
      common/times/zitem,ptax,txrate,h
      dimension data(255),comnew(255)
      dimension tab77(2,7), tab79(2,6), tab83(2,8), tab87(2,8)
      dimension xmp(1977:1986), alt(1981:1998)
      real int
      data alt/ 2*.075, 4*.105, 12*.14/
      data xmp/4*750., 4*1000., 1040., 1080./
      data tab77/ 1000., 1.  ,  3000.,  2.,  5000., 3.,
     &            6000., 3.  ,  7000.,  5.,  8000., 7.5,
     &            1.e20,10./
      data tab79/ 3000., 1.  ,  5000.,  2.,  8000., 3.,
     &           12000., 4.  , 30000.,  5.,  1.e20, 7.5/
      data tab83/ 3000., 2.  ,  5000.,  3.,  8000., 4.,
     &           15000., 5.  , 25000.,  6., 35000., 7.,
     &           50000., 8.  ,  1.e20,  9./
      data tab87/ 3000., 2.67,  5000.,  4.,  8000., 5.33,
     &           15000., 6.67, 25000.,  8., 35000., 9.33,
     &           50000.,10.67,  1.e20, 12./
      txp = data(7)
      mst = data(2)
      rt=0.
c  AGI
      if(law.le.1980) then
        agi = comnew(2) + (comnew(7)/6.) - xif(law.eq.1980,data(22))
        xitded = comnew(24)
      else if(law.eq.1981.or.law.eq.1982) then
        agi=comnew(2)
        div=data(12)
        int=data(14)
c  interest exclusion is in addition to federal int/div excl
c  can't exclude the same interest twice
        if(law.eq.1981) then
          agi=agi+divexc(data,comnew,law)
          agi=agi-min(int,200*txp)
          int=max(0.,int-200*txp)
          agi=agi-min(int+div,200*txp)
        else if(law.eq.1982) then
          agi=agi-min(data(14),200.*data(7))
        endif
        agi=agi-data(22)
        xitded=comnew(24)
      else if(law.ge.1983) then
        agi=comnew(2)
        if(law.eq.1983)xitded=comnew(24)
        if(law.eq.1984) then
          agi=comnew(2)
          xitded=comnew(24)
        endif
        if(law.eq.1985.or.law.eq.1986) then
          agi=comnew(2)
          xitded=comnew(24)
          if(law.eq.1985)agi=agi-comnew(79)
        endif
        if(law.eq.1987.or.law.eq.1988) then
          agi=comnew(2)
          xitded=comnew(24)
c          if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) agi =agi-300.
        endif
        if(law.ge.1989) then
          agi=comnew(2)
          xitded=comnew(24)
        endif
        agi=agi-data(22)-min(data(14),300.*txp)
      endif
      agi=agi+data(50)
      pcn=1.
      if(comnew(2).gt.0) pcn=twn(agi/comnew(2),0.,1.)
c      fded=(max(0.,comnew(1)+data(34)-data(44))) * pcn
      fded = (max(0.,comnew(77)-comnew(58)+data(34)+data(39)+data(42)
     &-comnew(59)+max(0.,comnew(70)-data(33)))) * pcn
c
      if(law.le.1986) then
c     Itemized Deductions
        xitded=max(0.,xitded+data(47)+data(48)+data(49)-comnew(20))
        if(law.le.1980) then
          if(data(2).eq.1..or.data(2).eq.7..or.data(2).eq.4.) then
            stded=twn(.16*agi,1700.,2400.)
          else
            stded=twn(.16*agi,2100.,2800.)/data(3)
          endif
        else
          stded=comnew(3)
        endif
c     must itemize if federal itemizer
        if(comnew (26).eq.1) then
          deduc = xitded+fded
        else
          deduc = max(stded,xitded)+fded
        endif
c      Exemptions
        exemp=comnew(68)*xmp(law)
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)
     &  exemp = exemp + 300.
        taxinc = max(0.,agi-deduc-exemp)
      else
c     Since 1987 Federal Taxable Income has become a base for imputing
c     North Dakota Taxable Income
c
c     addex - additional exemption amount for Married Filing joint or
c     Head of household or Qualifying widow.
        addex = 0.
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)
     &  addex = 300.
        taxinc = max(0.,
     &  comnew(29)+data(50)-min(data(14),300.*txp)-fded-addex)
      endif
c     Taxable Income
      if(law.eq.1977) then
        call look(tab77,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1978.and.law.le.1982) then
        call look(tab79,taxinc,6,n,statax,1.,0.,rt)
      else if(law.ge.1983.and.law.le.1986) then
        call look(tab83,taxinc,8,n,statax,1.,0.,rt)
      else if(law.eq.1987.or.law.eq.1988) then
        call look(tab87,taxinc,8,n,statax,1.,0.,rt)
      else if(law.ge.1989) then
        call look(tab87,taxinc,8,n,statax,1.,0.,rt)
      endif
c     Contribution Credit
      contcr = 0.
c     credit is actually allowed only against educational contributions;
c     I am assuming rational citizens, if they choose to contribute,
c     they will see it is profitable to give to education.
      contcr = min(.5*(data(58)+data(59)+data(60)),.4*statax)
      if(law.le.1980)contcr = min(contcr,100.)
      if(law.ge.1981)contcr = min(contcr,250.)
      statax = max(0.,statax-contcr-(data(38)/3.5))
c
c     alternate tax calculation  Form 37-S (Short form) since 1981
c     The majority of taxpayers will benefit by using Form 37-S
c
      if(law.ge.1981) then
        fedtax = max(0.,comnew(1))*pcn
        tax2 = alt(law)*fedtax
        statax = min(statax,tax2)
        if(statax.eq.tax2) rt = alt(law)
c      "Energy Cost Relief Credit" up to a maximum of r100 only
c       in 1981 and 1982
        costcr = 0.
        if(law.eq.1981.or.law.eq.1982) costcr = twn(statax,0.,100.)
        statax = max(0.,statax - costcr)
      endif
      hy=0
      exemp=0
      return
      end
c  OHIO
c  State 36
c
c  Updated through 1998
c
      subroutine ohtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/z,p,txrate,h
      common/x/ct
      dimension data(255),comnew(255),tab(2,8),tab77(2,6)
      dimension tab83(8,8),sentab(2,6),tab93(2,9),tab96(2,9),tab97(2,9)
     &,tab98(2,9)
      data tab77 /5000., .5, 10000.,  1., 15000.,  2.,
     &  20000.,  2.5, 40000.,  3., 1.e20, 3.5/
c                       1982,    1983, 1984,  1985,  1986,  1987,  1988
      data tab83/5000.,  .625,  .9165,  .95,  .903,  .855,  .751,  .743,
     &          10000., 1.25,  1.833,  1.9,  1.805, 1.71,  1.502, 1.486,
     &          15000., 2.5,   3.666,  3.8,  3.61,  3.42,  3.004, 2.972,
     &          20000., 3.125, 4.5825, 4.75, 4.513, 4.275, 3.755, 3.715,
     &          40000., 3.75,  5.499,  5.7,  5.415, 5.13,  4.506, 4.457,
     &          80000., 4.375, 6.4155, 6.65, 6.318, 5.985, 5.257, 5.201,
     &         100000., 5.0,   7.332,  7.6,  7.22,  6.84,  6.008, 5.943,
     &           1.e20, 6.25,  9.165,  9.5,  9.025, 8.55,  6.9,   6.9/
      data tab/ 5000.,  0.,  10000., 0.,  15000., 0., 20000., 0.,
     &         40000.,  0.,  80000., 0., 100000., 0.,  1.e20, 0./
      data tab93/ 5000.,0.,10000.,0.,15000.,0.,20000.,0.,40000.,0.,
     &         80000.,0.,100000.,0.,200000.,0.,1.e20, 7.5/
      data tab96/ 5000., .693,10000.,1.387,15000., 2.775, 20000.,3.469,
     &           40000.,4.162,80000.,4.857,100000.,5.550,200000.,6.444,
     &           1.e20, 7.004/
      data tab97/ 5000., .713,10000.,1.426,15000., 2.853, 20000.,3.566,
     &           40000.,4.279,80000.,4.993,100000.,5.706,200000.,6.624,
     &           1.e20, 7.201/
      data tab98/ 5000., .673,10000.,1.347,15000., 2.694, 20000.,3.368,
     &           40000.,4.040,80000.,4.715,100000.,5.388,200000.,6.255,
     &           1.e20, 6.799/
      data sentab/500., 0., 1500., 25., 3000., 50., 5000., 80.,
     & 8000., 130., 1.e20, 200./
      rt=0.
c     AGI
c     state y tx refunds and disability are always subtracted from agi
      agi=comnew(2)-data(22)-comnew(82)
      if(law.le.1982.and.data(9).gt.0) then
        agi=agi-min(data(20)+data(72),4000.)
      endif
      if(law.ge.1980) agi = agi-xjobs(data,law)
      if(law.ge.1984) agi = agi-comnew(79)
c     Exemptions; no deductions
      if(law.le.1995) then
       exemp = 650.*(data(7)+data(8))
      else if(law.eq.1996) then
       exemp = 750.*data(7) + 850.*data(8)
      else if(law.eq.1997) then
       exemp = 850.*data(7) + 1050.*data(8)
      else
       exemp = 950.*data(7) + 1050.*data(8)
      endif
c Taxable Income
      taxinc = max(0.,agi-exemp)
c Credits from Schedule B
      regcred=0.
c     energy credit
      ecred=0.
      if(law.le.1985)ecred=min(1000.,data(38))
c     child care credit : updated through 1998
      child=0.
      if(law.ge.1989.and.law.le.1992.and.agi.le.30000.) then
        child = min(comnew(76)*.25,360.)
      else if(law.ge.1993.and.law.le.1996.and.agi.le.40000) then
        if(agi.lt.20000.) then
          child=comnew(76)*.35
        else
          child=comnew(76)*.25
        endif
      else if(law.ge.1997.and.agi.le.40000) then
        if(agi.lt.20000.) then
          child=comnew(76)
        else
          child=comnew(76)*.25
        endif
      endif
c     retirement credits
      snrcr=0.
      retcr=0.
      if(data(9).gt.0.) then
        if(law.le.1982)snrcr=25.
        if(law.ge.1983) then
          snrcr=50.
          retcr=tablk(sentab,6,data(20)+data(72),data)
          if(law.ge.1990) retcr=min(200.,retcr)
        endif
      endif
      regcred=ecred+child+snrcr+retcr
c     exemption credit
      excred = 0.
      if(law.ge.1983) excred = 20.*(data(7) + data(8))
      if(law.ge.1982.and.law.le.1995) then
        do 20 i=1,8
          if(law.eq.1982)tab(2,i)=tab83(2,i)
          if(law.eq.1983)tab(2,i)=tab83(3,i)
          if(law.eq.1984)tab(2,i)=tab83(4,i)
          if(law.eq.1985)tab(2,i)=tab83(5,i)
          if(law.eq.1986)tab(2,i)=tab83(6,i)
          if(law.eq.1987)tab(2,i)=tab83(7,i)
          if(law.ge.1988.and.law.le.1992)tab(2,i)=tab83(8,i)
          if(law.ge.1993.and.law.le.1995)tab93(2,i)=tab83(8,i)
20      continue
      endif
      dedy=0.
      dedtx=0.
      y=taxinc
      if(law.le.1981) then
c years before 1982
        call look(tab77,taxinc,6,n,statax,1.,0.,rt)
        statax = max(0.,statax-regcred)
        call ohjoin(data,statax,comnew,law)
c 1982
      else if(law.eq.1982) then
        call look(tab,taxinc,8,n,statax,1.,0.,rt)
        statax = max(0.,statax-regcred)
        call ohjoin(data,statax,comnew,law)
c          two extra deduction yield different results; must calculate
c           both ways
      else if(law.ge.1983.and.law.le.1988) then
c 1983 - 1988
c   method 1
        dedy=350*(data(7)+data(8))
        y=max(0.,y-dedy)
        call look(tab,y,8,n,stax1,1.,0.,rt)
        dedy=int(dedy*txrate)
        if(law.eq.1983)stax1 = stax1-regcred
        if(law.ne.1983)stax1 = max(0.,stax1-regcred)
c         this is calculated after credits are subtracted
        call ohjoin(data,stax1,comnew,law)
c         method 2
        dedtx=20.*(data(7)+data(8))
        call look(tab,taxinc,8,n,stax2,1.,0.,rt2)
        if(law.eq.1983)stax2 = stax2-regcred-dedtx
        if(law.ne.1983)stax2 = max(0.,stax2-regcred-dedtx)
        call ohjoin(data,stax2,comnew,law)
        statax = min(stax1,stax2)
        if(statax.eq.stax2) rt = rt2
        statax = max(0.,statax - excred)
      else if(law.ge.1989.and.law.le.1992) then
        call look(tab,taxinc,8,n,statax,1.,0.,rt)
        statax = max(0.,statax - regcred)
        statax = max(0.,statax - excred)
        call ohjoin(data,statax,comnew,law)
      else if(law.ge.1993.and.law.le.1995) then
        call look(tab93,taxinc,9,n,statax,1.,0.,rt)
        statax = max(0.,statax - regcred)
        statax = max(0.,statax - excred)
        call ohjoin(data,statax,comnew,law)
      else if(law.eq.1996) then
        call look(tab96,taxinc,9,n,statax,1.,0.,rt)
        statax = max(0.,statax - regcred)
        statax = max(0.,statax - excred)
        call ohjoin(data,statax,comnew,law)
      else if(law.eq.1997) then
        call look(tab97,taxinc,9,n,statax,1.,0.,rt)
        statax = max(0.,statax - regcred)
        statax = max(0.,statax - excred)
        call ohjoin(data,statax,comnew,law)
       else if(law.ge.1998) then
        call look(tab98,taxinc,9,n,statax,1.,0.,rt)
        statax = max(0.,statax - regcred)
        statax = max(0.,statax - excred)
        call ohjoin(data,statax,comnew,law)
      endif
      return
      end
c
      subroutine ohjoin(data,statax,comnew,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real jcred
      dimension data(255),comnew(255),crtab(2,3),crt83(2,6),crt84(2,4)
      data crtab/ 10000.,.2,20000.,.12,1.e20,.05/
      data crt83/ 10000.,.2,20000.,.16,25000.,.12,50000.,.1,
     &            75000.,.07,1.e20,.06/
      data crt84/ 25000.,.2,50000.,.15,75000.,.1,1.e20,.05/
c     in order to receive two-earner joint deduction, each spouse
c      must have earned income of at least r500.
c     if(data(85).gt.500.and.data(86).gt.500.and.data(2).eq.2) then
      if(data(2).eq.2.and.comnew(37).gt.1000) then
        if(law.lt.1983)jcred=max(0.,tablk(crtab,3,taxinc,data)*statax)
        if(law.eq.1983)jcred=max(0.,tablk(crt83,3,taxinc,data)*statax)
        if(law.ge.1984)jcred=max(0.,tablk(crt84,3,taxinc,data)*statax)
        if(law.ge.1989)jcred=min(jcred,650.)
        statax=max(0.,statax-jcred)
      endif
      return
      end
c  OKLAHOMA
c  State 37
c
c  Status: Updated through 1998     July 9,1999
      subroutine oktax(data,comnew,statax,law)
      common/x/ct
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/z,p,txrate,h
      dimension data(255),comnew(255)
      real fedtax, five
      real tabs79(2,18),tabm79(2,18),tabs77(2,7),tabh77(2,7),tabm77(2,7)
      real tabss90(2,8),tabmm90(2,8)
      real ymax(1977:1998), tabs88(2,11), tabm88(2,11)
      real tabs90(2,11), tabm90(2,11)
      data tabs77/ 1000., .5, 2500., 1., 3750., 2., 5000., 3.,
     & 6250., 4.,  7500., 5., 1.e20, 6./
      data tabh77/ 1500., .5, 3750., 1., 5625., 2., 7500., 3.,
     & 9375., 4., 11250., 5., 1.e20, 6./
      data tabm77/ 2000., .5, 5000., 1., 7500., 2., 10000., 3.,
     & 12500., 4.,15000., 5., 1.e20, 6./
      data tabss90/ 1000., .5, 2500., 1., 3750., 2., 4900., 3.,
     & 6200., 4.,  7700., 5., 10000., 6., 1.e20, 7./
      data tabmm90/ 2000., .5, 5000., 1., 7500., 2., 9800., 3.,
     & 12200., 4.,15000., 5., 21000., 6., 1.e20, 7./
      data tabs79/  1000.,.5,2500.,1.,3750.,2.,  5000.,3.,
     &   6250.,4.,  7500.,5.,9250.,6.,11250.,7.,13250.,8.,
     &  15250.,9., 17500.,10.,21000.,11.,27000.,12.,
     &  33000.,13.,39000.,14.,43000.,15.,49000.,16.,
     &  1.e20,17./
      data tabm79/  2000.,  .5,  5000.,  1.,  7500.,  2.,  9000.,  3.,
     &  10500., 4.,12000.,  5., 13500.,  6., 15000.,  7., 17000.,  8.,
     &  23000., 9.,29000., 10., 38000., 11., 48000., 12., 58000., 13.,
     &  69000.,14.,81000., 15., 94000., 16.,  1.e20, 17./
      data tabs88/  1000.,  .5,  2500.,  1.,  3750.,  2.,  5000.,  3.,
     &  6250., 4.,  7500.,  5.,  9250.,  6., 11250.,  7., 13250.,  8.,
     & 15250., 9.,  1.e20, 10./
      data tabm88/  2000.,  .5,  5000.,  1.,  7500.,  2.,  9000.,  3.,
     & 10500., 4., 12000.,  5., 13500.,  6., 15000.,  7., 17000.,  8.,
     & 23000., 9.,  1.e20, 10./
      data tabs90/  1000.,  .5,  2500.,  1.,  3750.,  2.,  4900.,  3.,
     &  6100., 4.,  7500.,  5.,  9000.,  6., 10500.,  7., 12500.,  8.,
     & 16000., 9.,  1.e20, 10./
      data tabm90/  2000.,  .5,  5000.,  1.,  7500.,  2.,  8900.,  3.,
     & 10400., 4., 12000.,  5., 13250.,  6., 15000.,  7., 18000.,  8.,
     & 24000., 9.,  1.e20, 10./
      data ymax/3*6600., 4*7200., 5*8500., 8*10000.,2*12000./
      rt=0.
c     AGI
      agi=comnew(2)+divexc(data,comnew,law)
      if(law.le.1987) then
          agi=agi-twn(data(12)+data(14),0.,100*data(7))
        elseif(law.ge.1988) then
          agi=agi-twn(data(14),0.,100*data(7))
      endif
      if(law.ge.1978)agi=agi-min(100.*data(7),data(65))
      if(law.ge.1981.and.law.le.1986)agi=agi-comnew(81)
      if(law.ge.1985)agi=agi-comnew(79)
c     Exemptions
      if(law.le.1981) then
          exemp=(data(7)+data(8)+data(9)+data(10))*750.
       elseif(law.ge.1982.and.law.le.1986) then
          exemp=(data(7)+data(8)+data(9)+data(10))*1000.
       elseif(law.ge.1987) then
          exemp=(data(7)+data(8)+data(10))*1000.
          old=0.
          if(data(2).ne.1.and.data(2).ne.4.and.data(2).ne.7.and
     &      .hy.le.25000/data(3)) old=1.
          if(data(2).eq.1.and.hy.lt.15000.) old=1.
          if(data(2).eq.4.or.data(2).eq.7.and.hy.lt.19000.)old=1.
          exemp=exemp+(data(9)*old*1000.)
      endif
c     Deductions
      xitded=comnew(24)*comnew(26)
      stded=twn(.15*agi,(1000./data(3)),(2000/data(3)))
      deduc=max(xitded,stded)
      fedtax=0.
      if(law.le.1978) then
          five=max(0.,comnew(1)-500.)
          if(five.eq.0.)fedtax=max(0.,comnew(1))
          if(five.ne.0)fedtax=500. + (five*.05)
          fedtax=min(fedtax,1700.)
        elseif(law.ge.1979) then
          fedtax=max(0.,(comnew(1)-data(43)+data(34)))
      endif
      perc1 = min(1.,max(0.,agi/(exemp+deduc)))
      taxya=max(0.,agi-perc1*(deduc+exemp))
      perc2 = min(1.,max(0.,agi/comnew(2)))
      taxyb=max(0.,taxya-perc2*fedtax)
      if(law.le.1978) then
          if(data(2).eq.2.or.data(2).eq.5) then
              call look(tabm77,taxyb,7,n,statax,1.,0.,rt)
            elseif(data(2).eq.4.or.data(2).eq.7) then
              call look(tabh77,taxyb,7,n,statax,1.,0.,rt)
            else
              call look(tabs77,taxyb,7,n,statax,1.,0.,rt)
          endif
      elseif(law.ge.1979.and.law.le.1987) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabs77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabs79,taxyb,18,n,stax2,1.,0.,rt2)
          else
              call look(tabm77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabm79,taxyb,18,n,stax2,1.,0.,rt2)
          endif
          statax=min(stax1,stax2)
          if(statax.eq.stax2) rt=rt2
      elseif(law.ge.1988.and.law.le.1989) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabs77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabs88,taxyb,11,n,stax2,1.,0.,rt2)
            else
              call look(tabm77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabm88,taxyb,11,n,stax2,1.,0.,rt2)
          statax=min(stax1,stax2)
          if(statax.eq.stax2) rt=rt2
          endif
        elseif(law.ge.1990) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabss90,taxya,8,n,stax1,1.,0.,rt)
              call look(tabs90,taxyb,11,n,stax2,1.,0.,rt2)
            else
              call look(tabmm90,taxya,8,n,stax1,1.,0.,rt)
              call look(tabm90,taxyb,11,n,stax2,1.,0.,rt2)
          endif
          statax=min(stax1,stax2)
          if(statax.eq.stax2) then
              rt=rt2
              taxinc=taxyb
          else
              taxinc=taxya
          endif
      endif
c     Credits
c Child Care Credit
      chcr=0.
      chcr=comnew(53)*.2*perc2
c Solar Energy Credit
c what about solar energy credit?
c only one Form 508 for 1995 and instrcns for this credit in the booklet 1990.
      ecred = 0.
      if(law.le.1994) then
        ecred = min(3500.,.35*data(38))
      elseif(law.ge.1995) then
        ecred = min(7500.,.3*min(25000.,data(38)))
      endif
c  Credit for property tax relief
      pcred=0.
      if(hy.lt.ymax(law).and.data(9).gt.0)
     &   pcred=min(max(0.,data(51)-.01*hy),200.)
c  Sales tax credit for those who have agi<12000.  1990+
      scred = 0.
      if(law.ge.1990.and.hy.le.12000)
     & scred = 40.* (data(7)+data(8))
      credit = chcr + ecred + pcred + scred
      statax = max(0.,statax-credit)
c      if(ct.eq.1..and.agi.lt.50000) then
      return
      end
c  OREGON
c  State 38
c
c  Updated through 1998        July 12,1999
c     compared to 1981 tax form 1 feb 82
c     min.tax not modelled. acir,ffgf claim indexing for 81 but not form
c     property tax refund not depend on y, like fl and nj. not modeled
c
      subroutine ortax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/temp/count
      dimension data(255),comnew(255), aif92(1991:1998)
      real tabm77(2,7),tabm82(2,7),tabm87(2,3),tabm95(2,3),tabmin(2,5)
      real tabs77(2,7),tabs82(2,7),tabs87(2,3),tabs95(2,3)
      real tabs96(2,3),tabm96(2,3),tabs97(2,3),tabm97(2,3)
      real tabs98(2,3),tabm98(2,3)
      dimension xmp(1977:1982),fed(1977:1998),xcred(1983:1998)
      dimension surtax(1977:1998),  stand(1:7), old(1:7)
      dimension unex(1:7), care(2,1:7)
      dimension family(8,6),fam(2,7)
      data aif92/ 1., 1.0525, 1.0845, 1.118,4*1./
      data tabm77/  1000.,  4.,   2000.,  5.,  4000.,  6.,
     & 6000.,  7.,  8000.,  8.,  10000.,  9.,  1.e20,  10./
      data tabs77/   500.,  4.,   1000.,  5.,  2000.,  6.,
     & 3000.,  7.,  4000.,  8.,   5000.,  9.,  1.e20,  10./
      data tabm82/  1000., 4.2,   2000., 5.3,  4000., 6.5,
     & 6000., 7.6,  8000., 8.7,  10000., 9.8,  1.e20,  10.8/
      data tabs82/   500., 4.2,   1000., 5.3,  2000., 6.5,
     & 3000., 7.6,  4000., 8.7,   5000., 9.8,  1.e20,  10.8/
      data tabm87/  4200.,  5.,  10300.,  7.,  1.e20,   9./
      data tabs87/  2000.,  5.,   5000.,  7.,  1.e20,   9./
      data tabm95/  4350.,  5.,  10850.,  7.,  1.e20,   9./
      data tabs95/  2150.,  5.,   5450.,  7.,  1.e20,   9./
      data tabm96/  4450.,  5.,  11050.,  7.,  1.e20,   9./
      data tabs96/  2250.,  5.,   5550.,  7.,  1.e20,   9./
      data tabm97/  4550.,  5.,  11450.,  7.,  1.e20,   9./
      data tabs97/  2350.,  5.,   5850.,  7.,  1.e20,   9./
      data tabm98/  4600.,  5.,  11700.,  7.,  1.e20,   9./
      data tabs98/  2400.,  5.,   5900.,  7.,  1.e20,   9./
c        1      2      3      4      5      6      7     8
      data family/
     & 11850.,15900.,20000.,24100.,28150.,32250.,36300.,40400.,
     & 12600.,17000.,21350.,25700.,30000.,34400.,38750.,43100.,
     & 13400.,18050.,22650.,27300.,31900.,36550.,41150.,45800.,
     & 14200.,19100.,24000.,28900.,33800.,38700.,43600.,48450.,
     & 15000.,20150.,25340.,30500.,35650.,40850.,46000.,51150.,
     & 15800.,21200.,26650.,32100.,37550.,43000.,48400.,53850./
      data fam/0.,.4,0.,.36,0.,.32,0.,.24,0.,.16,0.,.08,1.e20,0./
      data tabmin/  5000.,  1.,   7000., 1.5,  9000.,   2.,
     & 12000., 2.5, 1.e20,  3./
      data xmp /2*750.,4*1000./
      data fed /2*5000.,8*7000.,12*3000/
      data xcred/4*85., 86., 89., 94., 98.,104.,109.,113.,116.,
     &120.,124.,128.,132./
      data surtax/8*1.,.923,1.,.834,1.,3*.902,7*1./
      data unex/20000., 25000., 3*20000., 0., 20000./
      data stand/1800., 3000., 1500., 2640., 3000., 1500., 2640./
      data old/ 1200., 2*1000., 1200., 2*1000., 1200./
      data care/ 5000., .3, 10000., .15, 15000., .08, 25000., .06,
     &  35000., .05, 45000., .04, 1.e20, 0./
c
c indexing never went into effect.
      rt=0.
      sing=0.
      sep=data(3)
      mstat=data(2)
      if(mstat.eq.1.or.mstat.eq.3.or.mstat.eq.6)sing=1.
c     AGI
      agi=comnew(2) - data(22)
      if(law.ge.1982.and.law.le.1986) then
        agi=agi+comnew(32)
        agi=agi-max(0.,min((comnew(4)+data(14)),100.*data(7)))
      endif
c     code follows different federal laws
      if(law.ge.1981.and.law.le.1984) then
        unx=unex(mstat)
        untax=min(.5*max(agi-unx,0.),data(82))
        agi=agi+comnew(78)-untax
      endif
      if(law.ge.1984) agi=agi-comnew(79)
      agi=max(agi,0.)
c     federal tax deduction
      fedtax=max(0.,comnew(1)-data(43)-data(44)-comnew(59))
      if(law.ge.1980)fedtax=fedtax+data(34)
      if(law.ge.1981)fedtax=fedtax+data(42)
      fedtax=twn(fedtax,0.,fed(law)/sep)
c     Standard Deduction
      if(law.le.1986) then
        stded=twn(.13*agi,(1050./sep),(1500./sep))
      else if(law.ge.1987) then
        stded=stand(mstat)
        stded=stded+((data(9)+data(10))*old(mstat))
        if(data(7).eq.0)stded=500
      endif
c State Tax Declaration Phaseout
      tx=data(50)+data(55)
      if(law.ge.1991) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*(data(50)+data(55))
          endif
        endif
      endif
c     Itemized Deductions
      xitded=comnew(24)-tx
      if(law.ge.1992.and.data(9).gt.0) then
        xitded=comnew(24)-comnew(20)+min(data(47)+data(48)+data(49),
     &   .075*comnew(2))
      endif
      deduc=max(stded,xitded)
c     Exemptions
      exemp = 0.
      if(law.le.1982) exemp=comnew(68)*xmp(law)
      taxinc=max(0.,agi-deduc-exemp-fedtax)
c     adjust for different size brackets
      if (law.le.1981) then
         if(sing.eq.0) call look(tabm77,taxinc,7,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs77,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1982.and.law.le.1986) then
         if(sing.eq.0) call look(tabm82,taxinc,7,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs82,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1987.and.law.le.1994) then
         if(sing.eq.0) call look(tabm87,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs87,taxinc,3,n,statax,1.,0.,rt)
      else if(law.eq.1995) then
         if(sing.eq.0) call look(tabm95,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs95,taxinc,3,n,statax,1.,0.,rt)
      else if(law.eq.1996) then
         if(sing.eq.0) call look(tabm96,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs96,taxinc,3,n,statax,1.,0.,rt)
      else if(law.eq.1997) then
         if(sing.eq.0) call look(tabm97,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs97,taxinc,3,n,statax,1.,0.,rt)
      else if(law.ge.1998) then
         if(sing.eq.0) call look(tabm98,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs98,taxinc,3,n,statax,1.,0.,rt)
      endif
c     Alternative Minimum Tax
      altax=0.
      if(law.le.1986) then
        prefs=comnew(36)
        if(data(3).eq.1.or.mstat.eq.3.or.mstat.eq.6) prefs=prefs*2
        qual=0.
        if(prefs.gt.10000) qual=1.
        if(agi.gt.20000.and.prefs.gt.3000)qual=1.
        if(qual.eq.1.)call look(tabmin,prefs,5,n,altax,1.,0.,art)
      endif
      statax=statax+altax
      statax=max(0.,statax)
c CREDITS !!!
c Credit for Elderly and Child Care Credit
      txp=data(7)
      ecred = 0.
      chcr = 0.
      if(law.le.1978) then
        ecred=.15*comnew(32)
        chcr=.4*comnew(53)
      else if(law.ge.1979.and.law.lt.1987) then
        taxmax=max(0.,(comnew(1)-comnew(58)))
        ecred=min(.15*taxmax,.15*comnew(32))
        chcr=min(.4*taxmax,.4*comnew(53))
      else
         ecred=.4*comnew(54)
         if(law.eq.1987.or.law.eq.1988) then
           chcr=.4*comnew(53)
         else
           y=max(0.,comnew(29))
           chcr=tablk(care,7,y,data)*data(64)
         endif
      endif
c Retirement Income credit since 1991
      rcred = 0.
      if(law.ge.1991) then
         if(agi.le.(22500.*txp)) then
          rcred=.09*(min(data(20)+data(72),max(0.,max((7500.*txp)-
     &    comnew(84),0.)-max(hy-(15000.*txp),0.))))
         endif
         if(law.eq.1994.and.comnew(84).gt.(7500.*txp))rcred=0.
      endif
c Political Contribution Credit
c     law covers 1977-1989, variables do not
      polit=0.
      if(law.ge.1978.and.law.le.1986) then
        polit=min(.5*comnew(25),25.*data(7))
      else if(law.ge.1987) then
        polit=min(data(35),50.*data(7))
      endif
      altcr=min(data(38),1000.)
c Exemption Credit
      gcred = 0.
      if(law.ge.1983) gcred = xcred(law)*comnew(68)
c Since 1997 Oregon  has allowed Earned Income Credit
      earncr = 0.
      if (law.ge.1997) earncr = .05*comnew(59)
c Working Family Credit since 1997
      famcr = 0.
      if(law.ge.1997.and.comnew(37).gt.6000.and.data(3).eq.1.) then
        numhh = comnew(68)
        if(numhh.gt.8) numhh = 8
        do 1 i=1,6
1       fam(1,i) = family(numhh,i)
        famcr = data(64) * tablk(fam,7,comnew(2),data)
      endif
      credit=twn((polit+ecred+chcr+altcr+gcred+rcred+earncr+famcr),
     & 0.,statax)
      statax=statax-credit
      if(statax.gt.0)statax=statax*surtax(law)
c     changed 2/13/91 as part of accounting for property tax
      return
      end
c   PENNSYLVANIA
c   State 39

c   Updated through 1998  July 13,1999
c
      subroutine patax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension rate(1977:1998)
      data rate/.02,5*.022,.0245,.024,.0235,.0216,4*.021,.026,.0295,
     &          6*.028/
      rt=rate(law)
c     AGI
c     no capital losses allowed
      agi=data(11)+data(12)+data(14)+data(17)+max(0.,data(18))+
     & max(0.,data(19))+max(0.,comnew(5))+comnew(8)+data(21)+data(24)
c     law allows deduction of emp bus exp for all years; TAXSIM
c       variable does not begin until 1979
      if(law.ge.1979)agi=agi-data(27)
      if(law.ge.1982)agi=agi-data(26)
      taxinc=max(0.,agi)
      statax = taxinc * rt
c Forgiveness Credit
      eligy=taxinc+data(23)
c     Can't determine if there are two earners in the family; count
c     the spouse as a dependent, figuring if he/she weren't, the couple
c     would still derive financial benefit by filing separately.
      txp=data(7)-1.
      dep1=0.
      dep2=0.
      if(txp.eq.0.)then
        if(data(8).eq.1) then
          dep1=1.
          dep2=0.
        else if(data(8).ge.2) then
          dep1=1.
          dep2=data(8)-1.
        endif
      else if(txp.gt.0) then
        dep1=1.
        dep2=data(8)
      endif
c     Determine if filer is independent
      if(law.le.1986) then
         allow=3000.+(dep1*1200.)+(dep2*750.)
      else if(law.eq.1987) then
         allow=4500.+(dep1*1500.)+(dep2*1000.)
      else if(law.ge.1988.and.law.le.1994) then
         allow=6300.+(dep1*1500.)+(dep2*1000.)
      else if(law.ge.1995.and.law.le.1996) then
         allow = 6300.+(dep1+dep2)*3000.
      else if(law.eq.1997) then
         allow = 6300.+(dep1*3000.)+(dep2*4000.)
      else if(law.ge.1998) then
         allow = 6500.+(dep1*6500.)+(dep2*6000.)
      endif
      remain= max(0.,eligy-allow)
      if(law.le.1997) then
         perc = max(0.,1. - remain/1000.)
      else
         perc = max(0.,1. - remain/2500.)
      endif
      credit = statax * perc
      statax = statax - credit
      return
      end
c   RHODE ISLAND
c   State 40
c
c   Updated through 1998
c   no changes yet I am not sure this was calc correctly to begin with??
c   tax table changes in 1992
c
      subroutine ritax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),rate(1977:1998)
      dimension tabs77(2,6),tabm77(2,5),tabs84(2,6),tabm84(2,5)
      dimension tabs88(2,5),tabm88(2,5)
      dimension tabs98(2,5),tabm98(2,5),tabs97(2,5),tabm97(2,5)
      data rate/4*.19,.1924,.219,.2675,.255,.2315,.2221,.2346,4*.2296,
     & 6*.275,.27/
      data tabs77/  1000., .03,  1500., .04,  2000., .05,
     & 2500., .06,  8000., .07, 1.e20, 100./
      data tabm77/  1500., .03,  2000., .04,  2500., .05,
     &  8000., .06, 1.e20, 100./
      data tabs84/  1200., .03,  2000., .04,  2500., .05,  3000., .06,
     & 11000., .07, 1.e20, 100./
      data tabm84/  2000., .03,  2500., .04,  3000., .05, 12500., .06,
     & 1.e20, 100./
      data tabs88/  4000., .03,  6000., .04,  8000., .05, 12500., .06,
     & 1.e20, 100./
      data tabm88/  4000., .03,  6000., .04, 11000., .05, 12500., .06,
     & 1.e20, 100./
      data tabs97/  4000., .03,  6000., .04,  8000., .05, 18000., .06,
     & 1.e20, 100./
      data tabm97/  4000., .03,  6000., .04, 11000., .05, 18000., .06,
     & 1.e20, 100./
      data tabs98/  6000., .03,  9000., .04, 12000., .05, 25000., .06,
     & 1.e20, 100./
      data tabm98/  6000., .03,  9000., .04, 15000., .05, 25000., .06,
     & 1.e20, 100./
      rt=rate(law)*comnew(72)
      agi=comnew(2)
      fedtax=max(0.,comnew(1)-data(43))
      statax=rate(law) * fedtax
      crinv=.5*data(33)
      ecred=twn(.5*data(38),0.,1000.)
      pcred=0.
      ptax=0.
      frac=0.
c property tax relief credit
      if(data(9).ge.1.) then
        ptax = data(51)+rent*.2
        if(data(7).ge.2..or. data(8).ge.1.) then
           if(law.le.1983) then
             frac = tablk(tabm77,5,hy,data)
           else if(law.ge.1984.and.law.le.1987) then
             frac = tablk(tabm84,5,hy,data)
           else if(law.ge.1988.and.law.le.1996) then
             frac = tablk(tabm88,5,hy,data)
           else if(law.eq.1997) then
             frac = tablk(tabm97,5,hy,data)
           else if(law.eq.1998) then
             frac = tablk(tabm98,5,hy,data)
          endif
        else if(data(7).eq.1..and.data(8).eq.0.) then
           if(law.le.1983) then
             frac = tablk(tabs77,6,hy,data)
           else if(law.ge.1984.and.law.le.1987) then
             frac = tablk(tabs84,6,hy,data)
           else if(law.ge.1988.and.law.le.1996) then
             frac = tablk(tabs88,5,hy,data)
           else if(law.eq.1997) then
             frac = tablk(tabs97,5,hy,data)
           else if(law.eq.1998) then
             frac = tablk(tabs98,5,hy,data)
          endif
        endif
        if(law.le.1978) then
           pcred = twn(ptax-frac*hy,0.,150.)
        else if(law.ge.1979.and.law.le.1983) then
           pcred = twn(ptax-frac*hy,0.,175.)
        else if(law.ge.1984.and.law.le.1996) then
           pcred = twn(ptax-frac*hy,0.,200.)
        else
           pcred = twn(ptax-frac*hy,0.,250.)
        endif
      endif
      if(statax.ge.100)statax=twn(statax-crinv,100.,statax)
      statax=max(0.,statax-ecred)
c refunds allowed
c     changed 2/13/91; property tax accounting
      statax = max(0.,statax-pcred)
      credit = pcred + ecred + crinv
      return
      end
c   SOUTH CAROLINA
c   State 41

c   Updated through 1998  July 22,1999

c  need to find label for retirement income
c  update to fed tax law in 1990
c
      subroutine sctax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),aif92(1992:1998)
      dimension tab(2,6),tab85s(2,7),tab85j(2,7),tab85m(2,7)
      dimension tab86s(2,7),tab86j(2,7),tab86m(2,7),tab87(2,5)
      dimension aif(1977:1998), gas(1977:1981)
      dimension pnsion(1977:1998),pns65(1993:1998),char(1977:1984)
      data aif92/1., 1.0845, 1.118,1.147,1.1795,1.212,1.245/
      data tab/     2000., 2.,  4000., 3.,  6000.,4.,
     &  8000., 5., 10000., 6.,  1.e20, 7./
      data tab85s/  2390., 0.,  4410., 2.,  6430., 3.,  8450., 4.,
     & 10470., 5., 12490., 6.,  1.e20, 7./
      data tab86s/  2550., 0.,  4500., 2.,  6500., 3.,  8500., 4.,
     & 10500., 5., 12600., 6.,  1.e20, 7./
      data tab85j/  3540., 0.,  5560., 2.,  7580., 3.,  9600., 4.,
     & 11620., 5., 13840., 6.,  1.e20, 7./
      data tab86j/  3650., 0.,  5800., 2.,  7700., 3.,  9700., 4.,
     & 11700., 5., 14000., 6.,  1.e20, 7./
      data tab85m/  1770., 0.,  3790., 2.,  5810., 3.,  7830., 4.,
     &  9850., 5., 11870., 6.,  1.e20, 7./
      data tab86m/  1850., 0.,  3900., 2.,  5800., 3.,  7900., 4.,
     &  9800., 5., 12000., 6.,  1.e20, 7./
      data tab87/   4000., 3.,  6000., 4.,  8000., 5., 10000., 6.,
     &  1.e20, 7./
      data pnsion/6*0., 2*1200., 2100., 13*3000./
      data pns65 /6*10000./
      data char/6*.3,.2,.1/
      data aif/7*1.,1.009,5*1.,1.005,1.06786,1.1,1.117857,1.128571,
     &1.1464285,1.1642857,1.1821428,1.1928571/
      data gas/3*78,91,101/
c
c brackets, deductions and exemptions are indexed.
c
      sep=data(3)
      rt=0.
c     AGI
      if(law.le.1984) then
        agi=comnew(2)+divexc(data,comnew,law)+max(0.,data(82)-
     &    comnew(78))
        call sccg(cg,data)
        agi=agi-comnew(6)+cg
        if(law.ge.1980)agi=agi-twn(data(38)*1.4,0.,1000.)
        if(law.eq.1982) then
          agi=agi+iraless(data,comnew,1980)+keoless(data,comnew,1980)
        endif
        if(law.ge.1982)agi=agi-twn(data(12)+data(14),0.,200.*data(7))
      else if(law.ge.1985) then
        agi=comnew(29)
        agi=agi-xjobs(data,law)
      endif
      agi=agi-data(22)
      if(law.ge.1979)agi=agi-disab(data,comnew,law)
c retirement exclusion
      retded = 0.
      if(law.ge.1983.and.law.le.1992)
     &   retded = twn(data(20)+data(72),0.,pnsion(law) *data(7))
c ???Since 1993 the algorithm must be :
c 1. if you take up to r3000 exclusion before 65+ you can
c    claim this exclusion for the rest of your life
c 2. if you take up to r1000 exclusion at 65+.You didn't take
c    retirement exclusions before the age of 65.
      if(law.ge.1993) then
         if(data(9).eq.0.)  then
           retded = twn(data(20)+data(72),0.,pnsion(law) *data(7))
         else if(data(9).ge.1.) then
           retded = twn(data(20)+data(72),0.,pns65(law)*data(7))
           if(data(9).eq.1..and.data(2).eq.2.)
     &      retded = twn(data(20)+data(72),0.,pns65(law)+pnsion(law))
         endif
      endif
c Age 65 and older deduction since 1997
c Maximum deduction allowed r11500 for each person age 65 and older.
      if (law.ge.1997.and.data(9).gt.0.) retded = 11500.* data(7)
      agi = agi - retded
      if(law.ge.1984) agi=agi-comnew(79)
      if(law.le.1983.and.data(9).gt.0) then
        if(data(8).eq.0.and.agi.le.2800) return
        if(data(8).gt.0.and.agi.le.4000) return
      endif
      if(law.le.1984) then
        ag=max(0.,agi)
        stded=min(.1*ag*aif(law),aif(law)*500.*data(7))
        xitded=comnew(24)-comnew(20)-data(50)
        jlaw=1980
        call nlaw(data,jlaw)
        fedtax=comnew(1)
        call nlaw(data,law)
        xitded=xitded-data(60)+twn(fedtax,0.,500.*data(7))
c       assume 10,000 miles driven per taxpayer
        if(law.le.1981) xitded=xitded + (gas(law)*data(7))
        ed=data(47)+data(48)+data(49)
        if(law.le.1982)xitded=xitded+max(0.,ed-ag*.05)
        if(law.ge.1983)xitded=xitded+max(0.,ed-ag*.03)
        contrib=data(58)+data(59)
        clim=char(law)*ag
        if(contrib.gt.clim)xitded=xitded-(contrib-clim)
c       no exclusion from casualty loss
        if(data(61).gt.0)xitded=xitded+100.
        if(law.ge.1982)xitded=xitded+max(0.,(data(61)-ag*.1))-data(61)
        chcr=min(data(64),((min(data(8),3.)*1200.)+1200.))
        chcr=max(chcr-max(0.,.5*(agi-18000.)),0.)
        xitded=xitded+chcr
        deduc=max(stded,xitded)
c       Exemptions
        exemp =  comnew(68)*aif(law)*800.
        if(data(2).eq.4.or.data(2).eq.7)exemp=exemp+aif(law)*800.
        if(data(2).eq.5.and.data(8).gt.0)exemp=exemp+aif(law)*800.
        taxinc = max(0.,agi - deduc - exemp)
        call look(tab,taxinc,6,n,statax,aif(law),0.,rt)
        foodcr=0.
        if(law.eq.1984)foodcr=(data(8)+data(7))*12.5
        statax=statax-foodcr
        credit = foodcr
      else if(law.ge.1985) then
        tx = 0.
c if you deducted state and local income taxes while itemizing
c on your federal return , you are required to add all or part of
c this amount
        if(comnew(26).gt.0.) then
          tx = data(50)
          xtot = comnew(24)
          if(law.ge.1992) then
             if(comnew(2).gt.100000*aif92(law)/sep)
     &          tx = data(50) - (data(50)+ data(51) +
     &               data(46))*data(50)/.075*comnew(2)
                tx = min(tx,xtot-comnew(3))
          endif
        endif
c Net gain on assets held two or more years has been allowed subtraction
c since 1990 : 14% in 1990, 29% in 1991-1994 and 44% since 1995
        dedgain = 0.
        if(law.eq.1990) then
           dedgain = .14 * (data(70)- data(88))
        else if(law.ge.1991.and.law.le.1994) then
           dedgain = .29 * (data(70)-data(88))
           if(law.ge.1993) dedgain = dedgain -.29*data(83)
        else if(law.ge.1995) then
           dedgain = .44 * (data(70)-data(88) -data(83))
        endif
        taxinc=max(0.,agi + tx - dedgain)
        mst=data(2)
        if(law.eq.1985.or.law.eq.1986) then
          if(mst.eq.1.) then
            if(law.eq.1985)call look(tab85s,taxinc,7,n,statax,1.,0.,rt)
            if(law.eq.1986)call look(tab86s,taxinc,7,n,statax,1.,0.,rt)
          else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
            if(law.eq.1985)call look(tab85j,taxinc,7,n,statax,1.,0.,rt)
            if(law.eq.1986)call look(tab86j,taxinc,7,n,statax,1.,0.,rt)
          else if(mst.eq.3..or.mst.eq.6.) then
            if(law.eq.1985)call look(tab85m,taxinc,7,n,statax,1.,0.,rt)
            if(law.eq.1986)call look(tab86m,taxinc,7,n,statax,1.,0.,rt)
          endif
        else if(law.ge.1987) then
          call look(tab87,taxinc,5,n,statax,aif(law),0.,rt)
        endif
c CREDITS !!!
c Child and dependent care Credit
        chcr = 0.
        if(data(3).eq.1.) then
          if (law.le.1986) then
            chcr = .07*min(2000.*min(data(8),2.),data(64))
          else
            chcr = .07*min(2400.*min(data(8),2.),data(64))
          endif
        endif
c Elderly Credit
        eldcred = min(.2*data(32),300.)
c Energy Credit
        ecred = 0.
        if(law.le.1986) ecred = data(38)*1.4
c Two wage earner Credit (married couple)
        twocrd = 0.
        if(law.ge.1987.and.data(2).eq.2) then
          earnles = min(data(85),data(86))
          twocrd = twn(earnles*.007,0.,210.)
        endif
c Total non-refundable credits
        credit = chcr + ecred + twocrd + eldcred
        statax = max(0.,statax-credit)
      endif
      return
      end
c
c     no carryovers are allowed; I didn't include the carryover here
c      because people who had filed sc returns the previous year
c      would not have a carryover this year
      subroutine sccg(cg,data)
      dimension data(255)
      real lterm
      lterm=.5*data(70)
      cg=lterm+data(68)
      return
      end
c   TENNESSEE
c   State 43
c
c   Updated through 1998. No modifications in recent years

c  we assume all dividends from out of state.
c
      subroutine tntax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
c This line is in here to avoid unused variable error
      if(comnew(2).eq.-65435.876)write(*,*) 'unused var'
c     Calculating Taxinc
      if(law.le.1985) then
          taxinc=data(12)+data(14)
          statax=.06*taxinc
          if(data(2).ne.2.and.data(9).gt.0.and.hy.le.6000)statax=0.
          if(data(2).eq.2.and.data(9).gt.0.and.hy.le.10000)statax=0.
          if(data(10).gt.0)statax=0.
          if(taxinc.le.(25*data(7)))statax=0.
      else if(law.ge.1986) then
          taxinc=max(0.,data(12)+data(14)-(1250*data(7)))
          if(data(2).eq.2.and.data(10).eq.1)taxinc=taxinc*.5
          statax=taxinc*.06
          if(data(2).ne.2.and.data(9).gt.0.and.hy.lt.9000)statax=0.
          if(data(2).eq.2.and.data(9).gt.0.and.hy.lt.15000)statax=0.
          if(data(10).gt.0.)then
            if(data(2).ne.2) statax=0.
            if(data(2).eq.2.and.data(10).eq.2)statax=0.
          endif
      endif
      rt=.0
      return
      end
c   UTAH
c   State 45
c   Updated through 1997

      subroutine uttax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      real aif92(1991:1997)
      dimension tabs(2,7),tabm(2,6),tab82(2,6),tab88(2,6),tabm88(2,6)
      dimension tab96(2,6),tabm96(2,6),tab97(2,6),tabm97(2,6)
      dimension pnsion(1977:1997,2),percen(1977:1997)
      dimension exem(1995:1997)
      data aif92/1., 1.05, 1.0845, 1.118,1.147,1.1795,1.212/
      data tabs /     750.,  2.25,  1500.,  3.25,  2250., 4.25,
     & 3000., 5.25,  3750.,  6.25,  4500.,  7.25,  1.e20, 7.75 /
      data tab82/    750.,  2.75,  1500.,  3.75,  2250., 4.75,
     & 3000., 5.75,  3750.,  6.75,  1.e20,  7.75/
      data tabm/    1500.,  2.75,  3000.,  3.75,  4500., 4.75,
     & 6000., 5.75,  7500.,  6.75,  1.e20,  7.75/
      data tab88/    750., 2.55, 1500., 3.5, 2250., 4.4, 3000., 5.35,
     & 3750., 6.25, 1.e20, 7.2/
      data tabm88/  1500.,2.55,3000.,3.5,4500., 4.4, 6000., 5.35,
     & 7500., 6.25, 1.e20, 7.2/
      data tab96/    750., 2.55, 1500., 3.5, 2250., 4.4, 3000., 5.35,
     & 3750., 6., 1.e20, 7./
      data tabm96/  1500.,2.55,3000.,3.5,4500., 4.4, 6000., 5.35,
     & 7500., 6., 1.e20, 7./
      data tab97/    750., 2.3, 1500., 3.3, 2250., 4.2, 3000., 5.2,
     & 3750., 6., 1.e20, 7./
      data tabm97/  1500.,2.3,3000.,3.3,4500., 4.2, 6000., 5.2,
     & 7500., 6., 1.e20, 7./
      data pnsion/10*4800.,2500.,10*4800.,10*6000.,3600.,6000.,9*7500./
      data percen/10*1., 0., .33, 9*.5/
      data exem/1875.,1913.,1988./
      rt=0.
c Algorithm mirors structure on actual tax form
      agi=comnew(2)
c Deductions
      xitded=comnew(24)*comnew(26)
      if(law.le.1986) then
        stded=twn(.15*agi,1300./data(3),2000/data(3))*
     &   (xif(law.gt.1980,-comnew(26)) + 1.)
      else if(comnew(26).eq.1) then
        stded=0
      else
        stded=comnew(3)
      endif
      deduc=max(xitded,stded)
c Exemptions
      sep=data(3)
      mst = data(2)
      if(law.lt.1987) then
        exemp = 750*comnew(68)
      else if(law.ge.1987.and.law.le.1994) then
        exemp = comnew(83)*.75
      else
        exemp = comnew(68)*exem(law)
      endif
c Federal Tax deduction
      fedtax=max(0.,comnew(70)+data(42)+data(39)+comnew(28)-comnew(53)-
     & comnew(54))*percen(law)
c State Tax refund included in Federal Income
      stateref=data(22)
c Retirement income deduction
      retded = 0.
      divrent = data(12)+data(14)+data(73)
      retinc = data(20)+data(72)+data(92)+divrent*min(1.,data(9))
      if(law.ge.1988) then
        if(mst.eq.1.or.mst.eq.5) then
            phase = 25000.
        else
            phase = 32000./sep
        endif
        ret = max(0.,comnew(2) - phase)
        if(data(9).eq.0.and.retinc.gt.0) then
c if a taxpayer or both a taxpayer and his wife are under the age 65,
c they are eligible for retirement income deduction only if they have
c qualifying income
          quainc = min(retinc,pnsion(law,1))
          retded = max(0.,-.5*ret + data(7)*quainc)
        else if(data(9).eq.1) then
          retded = max(0.,-.5*ret + pnsion(law,2))
        else if(data(9).eq.2) then
          retded = max(0.,-.5*ret + 2*pnsion(law,2))
        endif
c I can't distinguish if one of the spouses is 65 and older and
c another one is under 65 with a qualifying income. So I got only
c a case when one spouse is 65 and older and another without
c qualifying income
      else
        divrent = data(12)+data(14)+data(73)
        retinc = data(20)+data(72)+data(92)+divrent*min(1.,data(9))
        if(data(9).eq.0) then
          retded=twn(retinc,0.,data(7)*pnsion(law,1))
        else if(data(9).eq.1) then
          retded=twn(retinc,0.,pnsion(law,2)+(data(7)-1)*pnsion(law,1))
        else
          retded=twn(retinc,0.,data(7)*pnsion(law,2))
        endif
      endif
c State Tax Declaration Phaseout
      tx=data(50)
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*data(50)
          endif
        endif
      endif
      taxinc=max(0.,agi-retded-stateref-fedtax-exemp-deduc+tx)
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
        if(law.lt.1988) then
          call look(tabm,taxinc,6,n,statax,1.,0.,rt)
        else if(law.ge.1988.and.law.le.1995) then
          call look(tabm88,taxinc,6,n,statax,1.,0.,rt)
        else if(law.eq.1996) then
          call look(tabm96,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tabm97,taxinc,6,n,statax,1.,0.,rt)
        endif
      else
        if(law.lt.1982) then
          call look(tabs,taxinc,7,n,statax,1.,0.,rt)
        else if(law.ge.1982.and.law.le.1987) then
          call look(tab82,taxinc,6,n,statax,1.,0.,rt)
        else if(law.ge.1988.and.law.le.1995) then
          call look(tab88,taxinc,6,n,statax,1.,0.,rt)
        else if(law.eq.1996) then
          call look(tab96,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tab97,taxinc,6,n,statax,1.,0.,rt)
        endif
      endif
c  Non-refudable Credits
c  Credit for energy systems installation
      encr=0.
      if(law.ge.1980.and.law.le.1985) then
        encr = twn(data(38)*.6,0.,1000.)
      else if(law.ge.1986) then
        encr = twn(data(38)*1.4,0.,1500.)
      endif
      statax = max(0.,statax-encr)
      xcred=0.
      if(law.eq.1988.and.statax.le.80)xcred=twn(.125*statax,0.,10.)
      statax = max(0.,statax-xcred)
      credit=encr+xcred
      return
      end
c
c  VERMONT
c  State 46
c  Updated through 1998             August 11,1999
c  sales and use tax credit not implemented
c
      subroutine vttax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),crlow82(11,2),crlow77(11,2)
      real lowcr,yl(1986:1998)
      dimension tab77(2,7),rate(1977:1998),ntab(1977:1998),tab85(2,9)
      dimension tab87(2,4), tab86(2,5), phone(1986:1998), tab91(2,3)
      dimension tab95(2,4)
      data tab77 / 4000., .04, 8000., .045, 12000., .05, 16000.,
     &    .055, 20000., .06,25000., .07, 1.e20,0./
      data tab85/ 4000., .035, 8000., .04, 12000., .045, 16000.,
     & .05, 20000., .055, 24000., .06, 28000., .065, 32000., .07,
     & 1.e20, 0./
      data tab86/ 4000., .035, 8000., .04, 12000., .045, 32000., .05,
     & 1.e20, 0./
      data tab87/ 4000., .035, 8000., .04, 12000., .045, 1.e20, .05/
      data tab95/ 5000., .035, 10000.,.04, 15000., .045, 1.e20, .05/
      data rate/2*.25,3*.23,.24,2*.26,2*.265,.258,.23,2*.25,3*.28,5*.25/
      data ntab/ 6*6, 2*7, 9, 5, 12*4/
      data phone/ 72., 2*86.4,9*108.,126./
      data tab91/3400.,28.,13100,31., 1.e20,34./
      data yl/ 4*13000.,14735.,2*15096.,16500.,17200.,17553.,18130.,
     &           18568.,18988./
      data crlow82/ 52., 1.,  68., .9,  84., .8, 99., .7, 115., .6,
     &           130., .5, 145., .4, 162., .3,178., .2, 195., .1,
     &           1.e20, 0./
      data crlow77/ 50., 1.,  65., .9,  80., .8, 95., .7, 110., .6,
     &             125., .5, 140., .4, 155., .3,170., .2, 185., .1,
     &           1.e20, 0./
c
      taxinc = comnew(28)+comnew(70)+data(39)+data(42)-comnew(53)-
     & comnew(54)-data(33)
      if(law.le.1990.or.law.ge.1994) then
         statax = taxinc*rate(law)
         rt = rate(law)
      else if(law.ge.1991.and.law.le.1993) then
        call look(tab91,taxinc,3,n,statax,1.,0.,rt)
      endif
c Non refundable credits
c Low Income Credit looks as repealed in 1991
      lowcr = 0.
      if((law.le.1990.and.law.ge.1982).and.hy.le.7000.) then
        lowcr = statax * tablk(crlow82,11,statax,data)
      else if(((law.le.1981.and.law.ge.1978).and.hy.le.7000.).or.
     &        (law.eq.1977.and.data(9).gt.0.and.hy.lt.6000.)) then
        lowcr = statax * tablk(crlow77,11,statax,data)
      endif
c Students who are Vermont Residents. Maximum credit is r10.
c The student himself must be a taxpayer
c This credit looks like repealed in 1989
      studcr = 0.
      if(data(7).ne.0.and.law.le.1988)studcr = min(10.,statax)
c     Refundable Credits
c Homeowner or Renter Refund claim
      frac = 0.
      ptax = .2*rent+data(51)
      pcred = 0.
      if(data(9).gt.0.) then
        if(law.le.1984) then
          frac = tablk(tab77,ntab(law),hy,data)
          pcred = twn(ptax-frac*hy,0.,500.)
        else if(law.eq.1985) then
          frac = tablk(tab85,ntab(law),hy,data)
          pcred = twn(ptax-frac*hy,0.,750.)
        else if(law.eq.1986) then
          frac = tablk(tab86,ntab(law),hy,data)
          pcred = twn(ptax-frac*hy,0.,750.)
        else if(law.ge.1987.and.law.le.1990) then
          frac = tablk(tab87,ntab(law),hy,data)
          ptax = data(51) + .24*rent
          if(law.le.1989) then
            pcred = max(ptax-frac*hy,0.)
          else if(law.eq.1990)then
            pcred = twn(ptax-frac*hy,0.,2000.)
            if(hy.ge.60001) pcred = 0.
          endif
        else if(law.ge.1991.and.law.le.1994) then
          frac = tablk(tab87,ntab(law),hy,data)
            ptax = data(51) + .20*rent
            pcred = twn(ptax-frac*hy,0.,1350.)
            if(hy.gt.45000.)  pcred = 0.
        else if(law.ge.1995) then
            ptax = data(51) + rent
            frac = tablk(tab95,ntab(law),hy,data)
            if(law.le.1997) then
              if(hy.le.44000.) then
                pcred = twn(ptax-frac*hy,0.,1500.)
              else if(hy.gt.44000..and.hy.le.47000.) then
                pcred = 1500.-.5*(hy-44000.)
              endif
            else
              pcred = max(ptax-frac*hy,0.)
            endif
            if(hy.gt.47000.) pcred = 0.
        endif
      endif
c  old age telephone credit
      telcr = 0.
      if(data(9).gt.0.and.law.ge.1986) then
         if(hy.lt.yl(law)) telcr = phone(law)
      endif
c  earned income credit
      earncr = 0.
      if(law.eq.1988)earncr = max(0.,.23*comnew(59))
      if(law.ge.1989)earncr = max(0.,.25*comnew(59))
      statax = max(statax-lowcr-studcr,0.)
      statax = statax - pcred - telcr - earncr
      credit = lowcr + studcr + pcred + telcr + earncr
      return
      end
c  VIRGINIA
c  State 47
c  Updated through 1998     August 19,1999
      subroutine vatax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension tab(2,4), most(1977:1998), socmax(1977:1994)
      dimension aif92(1992:1998)
      dimension oldded(1977:1987), xmp(1977:1998)
      data tab /  3000.,  2., 5000.,  3., 0.,  5.,  1.e20,  5.75 /
      data most/ 10*12000., 14000., 15000., 16000., 9*17000./
      data socmax/4952., 5518., 6640., 6864., 8124., 9035., 8508.,
     &     8436., 8926., 9120., 9468., 10056., 10788.,5*11100./
      data oldded/10*400., 200./
      data xmp/   10*600., 700., 11*800./
      data aif92/1.0525, 1.0845, 1.118,1.147,1.1795,1.212,1.245/
      rt = 0.
      mst = data(2)
c     AGI
      agi = comnew(2)-data(22)
c Additional deduction of r400 or $200 for each "65 or over"
      if(law.le.1987) agi = agi-oldded(law)*data(9)
c Additional deduction of r200 for "blind" exemption
      if(law.eq.1987) agi = agi-oldded(law)*data(10)
c Two-earner deduction is an addition to Federal AGI
      if(law.ge.1982.and.law.le.1986)agi = agi+comnew(32)
c Social security benefits in AGI
      if(law.ge.1984) agi = agi-comnew(79)
c Who must file
      if(law.ge.1979.and.law.le.1986) then
        if(agi.lt.3000) return
      else if(law.ge.1987) then
        thres = sorm(mst,5000.,8000.)
        if(agi.lt.thres/data(3))return
      endif
c Qualifying Retirement income sutraction for 1989
c Age deduction for 1990 and onward
      elder = 0.
      retiry = data(20)+data(72)
      if(law.ge.1989.and.data(9).ge.1.) then
        if(law.eq.1989) then
          if(retiry.le.16000.) then
            agi = agi-twn(data(20)+data(72),0.,16000.)
          else if(retiry.ge.16001.and.retiry.le.40000) then
            agi = agi-twn(((64000-retiry)/6),0.,7992.)
          endif
        endif
        if(law.eq.1990) elder = min(comnew(2),12000.)
        if(law.eq.1991) elder = min(comnew(2),12467.)
        if(law.eq.1992) elder = min(comnew(2),12472.)
        if(law.eq.1993.or.law.eq.1994) elder = min(comnew(2),12944.)
        if(law.eq.1995) elder = min(comnew(2),10000.)
        if(law.ge.1996) elder = min(comnew(2),12000.)
        agi = agi+data(43)-elder
      endif
c Standard Deductions
      if(law.le.1986) then
        stded = twn(.15*agi, 1300./data(3), 2000./data(3))
      else if(law.eq.1987) then
        if(mst.eq.2) then
           stded = 2000.
        else
           stded = 1000.
        endif
      else if(law.eq.1988) then
        if(mst.eq.2) then
           stded = 2700.
        else
           stded = 1350.
        endif
      else if(law.ge.1989) then
        stded = sorm(mst,3000.,5000/data(3))
      endif
c Itemized Deducitons
      sep=data(3)
      xitded = (comnew(24)-data(50))*comnew(26)
      if(law.le.1978)xitded = xitded+(comnew(76)*comnew(26))
      if(law.ge.1992) then
       if(comnew(2).ge.(100000.*aif92(law)/sep))then
        xline4 = max(0.,data(49)-.075*comnew(2))
        xline8 = data(50)+data(51)+data(46)
        xline11 = data(53)
        xline12 = data(56)+data(53)+data(57)
        xline16 = data(58)+data(59)+data(60)
        xline17 = data(61)
        xline18 = data(26)
        xline24 = max(data(27)+data(63)-.02*comnew(2),0.)
        xline25 = data(66)
        xtot = xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff = xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2 = comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst = min(.8*xdiff,.03*xdiff2)
            xline26 = xtot-xconst
            xprop = (xdiff-(xtot-xline26))/xdiff
            tx = xprop*data(50)
            xitded = comnew(24)-tx
          endif
        endif
       endif
      endif
c Child and Dependant Care expenses
      child = 0.
      if(law.ge.1979.and.law.le.1982) then
         child = min(data(64),min(data(8),2.)*2000.)
      else if(law.gt.1982) then
         child = min(data(64),min(data(8),2.)*2400.)
      endif
      deduc = max(stded,xitded)+child
c     Exemptions
      exemp = (data(7)+data(8)+data(9)+data(10))*xmp(law)
c Taxable Income
      taxinc = max(0.,agi - deduc - exemp)
c Calculation of State Tax
      tab(1,3) = most(law)
      call look(tab,taxinc,4,n,statax,1.,0.,rt)
c CREDITS!!!
c All Credits are non-refundable
c -- Old Age Credit  was repealed in 1990
      ocred = 0.
      if(law.le.1989) then
        resid = max(0.,agi-12000)
        bens = comnew(84)
        ocred = .05*(max(0.,((socmax(law)*data(9))-bens -resid*2.)))
        if(law.eq.1989.and.retiry.ge.2000)  ocred = 0.
      endif
c -- Energy credit for 1983-1986
      encred = 0.
      if(law.ge.1983.and.law.le.1986) then
        encred = min(data(38)*.6,1000.)
      endif
c --
      credit = ocred+encred
      statax = max(statax-credit,0.)
      return
      end
c   WEST VIRGINIA
c   State 49
c
c   Updated through 1998
c
      subroutine wvtax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
c      dimension altmin(1977:1998)
      dimension tab77(2,24),tab83h(2,24),tab83(2,24)
      dimension tab84(2,17),tab84h(2,18)
      dimension tab87(2,5),tab87p(2,5)
      dimension xmp(1977:1998),surtax(1983:1985)
      data tab77/        2000.,  2.1,   4000.,  2.3,  6000.,  2.8,
     2    8000.,  3.2,  10000.,  3.5,  12000.,  4.,
     3   14000.,  4.6,  16000.,  4.9,  18000.,  5.3,
     4   20000.,  5.4,  22000.,  6.,   26000.,  6.1,
     5   32000.,  6.5,  38000.,  6.8,  44000.,  7.2,
     6   50000.,  7.5,  60000.,  7.9,  70000.,  8.2,
     7   80000.,  8.6,  90000.,  8.8, 100000.,  9.1,
     8  150000.,  9.3, 200000.,  9.5,   1.e20,  9.6 /
      data tab83/        2000.,  2.1,    4000.,   2.3, 6000.,2.8,
     &   8000.,  3.2,   10000.,  3.5,   12000.,   4.,
     &  14000.,  5.12,  16000.,  5.65,  18000.,  6.42,
     &  20000.,  6.9,   22000.,  7.65,  26000.,  8.42,
     &  32000.,  9.5,   38000., 10.4,   44000., 11.25,
     &  50000., 11.55,  60000., 11.65,  70000., 11.8,
     &  80000., 11.9,   90000., 11.95, 100000., 12.02,
     & 150000., 12.025,200000., 12.125, 1.e20,  12.15/
      data tab83h/        2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &   8000.,  3.2,    10000.,  3.5,   12000.,  3.85,
     &  14000.,  4.67,   16000.,  5.2,   18000.,  5.9,
     &  20000.,  6.3,    22000.,  7.05,  26000.,  7.67,
     &  32000.,  8.75,   38000.,  9.5,   44000., 10.35,
     &  50000., 10.57,   60000., 10.67,  70000., 10.82,
     &  80000., 11.9,    90000., 11.95, 100000., 12.02,
     & 150000., 12.025, 200000., 12.125, 1.e20,  12.15/
      data tab84/         2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &    8000., 3.2,    10000.,  3.5,   12000.,  4.,
     &  14000.,  5.3,    16000.,  5.9,   18000.,  6.8,
     &  20000.,  7.4,    22000.,  8.2,   26000.,  9.2,
     &  32000., 10.5,    38000., 11.6,   44000., 12.6,
     &  60000., 12.9,     1.e20, 13.0/
      data tab84h/        2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &    8000., 3.2,    10000.,  3.5,   12000.,  3.8,
     &  14000.,  4.7,    16000.,  5.3,   18000.,  6.1,
     &  20000.,  6.6,    22000.,  7.4,   26000.,  8.2,
     &  32000.,  9.5,    38000., 10.4,   44000., 11.4,
     &  60000., 11.6,    70000., 11.7,    1.e20, 13.0/
      data tab87/        10000.,  3.0,   25000.,  4.0,
     &  40000.,  4.5,    60000.,  6.0,   1.e20,   6.5/
      data tab87p/        5000.,  3.0,   12500.,  4.0,
     &  20000.,  4.5,    30000.,  6.0,   1.e20,   6.5/
      data xmp   /6*600.,700.,3*800.,12*2000./
      data surtax/ 1.09, 1.12, 1.06/
c      data altmin/6*0., .1875, 15*.25/
      mst = data(2)
      rt = 0.
c     AGI
      agi = comnew(2)
c 2earner deduc
      if(law.ge.1982.and.law.le.1986)agi = agi+comnew(32)
c State Income Tax Refund
      if(law.ge.1984)agi = agi-data(22)
c ssagi
      if(law.ge.1984.and.law.le.1987)agi = agi-comnew(79)
c surviving Spouse deduction
      if(law.ge.1981.and.mst.eq.5) agi = agi-twn(agi,0.,8000.)
c The statndard deduction as well as all itemized deductions have
c been eliminated since 1987
c --  Standard Deduction
      if(law.le.1986) then
        stded = min(.1*max(0.,agi), 1000.)
      else if(law.ge.1987) then
        stded=0.
      endif
c -- Itemized Deductions
      if(law.le.1986) then
c     deduc,other stat&loc tax ,flad for itmzd deduc
        xitded=(comnew(24)-data(55))*comnew(26)
      else if(law.ge.1987) then
        xitded=0.
      endif
      deduc=max(stded,xitded)
c --
c     Exemptions
      exemp = comnew(68)*xmp(law)
      if(law.ge.1987.and.mst.eq.5) exemp = exemp + xmp(law)
      if(data(103).ge.1987.and.law.ge.1987) then
        if(data(4).eq.1)exemp=500.
      endif
c     Taxable Income
      taxinc = max(0.,agi - deduc - exemp)
c Low Income Earned Income Exclusion - NEW in 1997
      if(law.ge.1997.and.comnew(2).le.10000./data(3))
     &  taxinc = max(0.,taxinc - min(10000./mst,comnew(37)))
c State Tax Calculation
      taxy = taxinc
      if(mst.eq.2.or.mst.eq.5)taxy=taxinc/2.
      if(law.le.1982) then
        call look(tab77,taxy,24,n,statax,1.,0.,rt)
        if(mst.eq.2.or.mst.eq.5)statax=statax*2.
      else if(law.eq.1983) then
        if(mst.ne.4.and.mst.ne.7) then
          call look(tab83,taxy,24,n,statax,1.,0.,rt)
          if(mst.eq.2.or.mst.eq.5)statax=statax*2.
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tab83h,taxy,24,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1984.and.law.le.1986) then
        if(mst.ne.4.and.mst.ne.7) then
          call look(tab84,taxy,17,n,statax,1.,0.,rt)
          if(mst.eq.2.or.mst.eq.5)statax=statax*2.
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tab84h,taxy,17,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1987) then
        if(mst.eq.3.or.mst.eq.6)
     &  call look(tab87p,taxinc,5,n,statax,1.,0.,rt)
        if(mst.ne.3.and.mst.ne.6)
     &  call look(tab87,taxinc,5,n,statax,1.,0.,rt)
      endif
c-- Surtax  --
      if(taxinc.gt.10000.*data(7).and.(law.ge.1983.and.law.le.1985))
     &                    statax=surtax(law)*statax
c--
c     alttax=altmin(law)*(comnew(70)+comnew(50))
c     statax=max(0.,alttax-statax)+statax
c Credits
c West Virginia has a few credits but they are very specific not common
      credit=0.
      statax=max(0.,statax-credit)
      return
      end
c   WISCONSIN
c   State 50
c
c   Updated through 1998    August 30,1999

      subroutine witax(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(100)
c     tab names denote /S ingle or M arried/,/# of people over 65/,
c       and the /year/
      real s077(8,11),s177(5,14),m077(9,17),m177(5,21),m277(9,17)
      real s079(3,10),s179(3,14),m079(3,12),m179(3,15),m279(3,19),lowinc
      real deptb77(2,7), deptb79(2,9), aif(1977:1998)
      real ltg(1977:1998)
c     real farmreg(2,9), farmsep(2,9)
      real tabj87(2,3),tabp87(2,3),tabs87(2,3)
      real tabj98(2,3),tabp98(2,3),tabs98(2,3)
      real tab77(2,15),tab79(2,8),tabj86(2,4),tabp86(2,4),tabs86(2,4)
      real tab(2,8), tb2(2,26)
      real reach(1986:1998), teach(1986:1998), rmax(1986:1998)
      real requ(1977:1998,3)
      data tab77/1000.,  3.1,  2000.,  3.4,  3000.,  3.6,  4000.,  4.8,
     &           5000.,  5.4,  6000.,  5.9,  7000.,  6.5,  8000.,  7.6,
     &           9000.,  8.2, 10000.,  8.8, 11000.,  9.3, 12000.,  9.9,
     &          13000., 10.5, 14000., 11.1,  1.e20, 11.4/
      data tab79/3000.,  3.4,  6000.,  5.2,  9000.,  7.0, 12000.,  8.2,
     &          15000.,  8.7, 20000.,  9.1, 40000.,  9.5,  1.e20, 10.0/
      data   tab/   0.,  3.4,     0.,  5.2,     0.,  7.0,     0.,  8.2,
     &              0.,  8.7,     0.,  9.1,     0.,  9.5,     0., 10.0/
      data tabj86/ 10000., 5.0, 20000., 6.60, 40000., 7.5,  1.e20,  7.9/
      data tabp86/  5000., 5.0, 10000., 6.60, 20000., 7.5,  1.e20,  7.9/
      data tabs86/  7500., 5.0, 15000., 6.60, 30000., 7.5,  1.e20,  7.9/
      data tabj87/ 10000., 4.9, 20000., 6.55,  1.e20, 6.93/
      data tabp87/  5000., 4.9, 10000., 6.55,  1.e20, 6.93/
      data tabs87/  7500., 4.9, 15000., 6.55,  1.e20, 6.93/
      data tabj98/ 10000., 4.77, 20000., 6.37,  1.e20, 6.77/
      data tabp98/  5000., 4.77, 10000., 6.37,  1.e20, 6.77/
      data tabs98/  7500., 4.77, 15000., 6.37,  1.e20, 6.77/
      data deptb77/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
     &             9000., 400., 9669., 300., 1.e20,   0./
      data deptb79/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
     &             9000., 400.,10000., 300.,11000., 200.,12000., 100.,
     &             1.e20,   0./
      data s077/  3200., 2600., 3200., 3200., 3200., 3200., 3200., 3200,
     &            3300., 2500., 3300., 3300., 3300., 3300., 3300., 3300,
     &            3400., 2200., 3000., 3400., 3400., 3400., 3400., 3400,
     &            3500., 1900., 2700., 3500., 3500., 3500., 3500., 3500,
     &            3600., 1550., 2350., 3150., 3600., 3600., 3600., 3600,
     &            5000., 1300., 2100., 2900., 3700., 4500., 5000., 5000,
     &            6000., 1300., 2000., 2700., 3400., 4100., 4800., 5500,
     &            7000., 1300., 1900., 2500., 3100., 3700., 4300., 4900,
     &            8000., 1300., 1800., 2300., 2800., 3300., 3800., 4300,
     &            8667., 1300., 1700., 2100., 2500., 2900., 3300., 3700,
     &            1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000/
      data s177/  4200., 3450., 4200., 4200., 4200.,
     &            4300., 3350., 4150., 4300., 4300.,
     &            4400., 3000., 3800., 4400., 4400.,
     &            4500., 2650., 3450., 4250., 4500.,
     &            4600., 2350., 3150., 3950., 4600.,
     &            4700., 2050., 2850., 3650., 4450.,
     &            4800., 1700., 2500., 3300., 4100.,
     &          4900., 1500., 2300., 3100., 3900.,
     &            5000., 1300., 2100., 2900., 3700.,
     &            6000., 1300., 2000., 2700., 3400.,
     &            7000., 1300., 1900., 2500., 3100.,
     &            8000., 1300., 1800., 2300., 2800.,
     &            8667., 1300., 1700., 2100., 2500.,
     &             1.e20,-3000.,-3000.,-3000.,-3000./
      data m077/
     & 5200., 4000., 4700., 5200., 5200., 5200., 5200., 5200., 5200.,
     & 5300., 3900., 5300., 5300., 5300., 5300., 5300., 5300., 5300.,
     & 5400., 3600., 3600., 4300., 5000., 5400., 5400., 5400., 5400.,
     & 5500., 3300., 4000., 4700., 5400., 5500., 5500., 5500., 5500.,
     & 5600., 3000., 3700., 4400., 5100., 5600., 5600., 5600., 5600.,
     & 5700., 2750., 3450., 4150., 4850., 5550., 5700., 5700., 5700.,
     & 5800., 2500., 3200., 3900., 4600., 5300., 5800., 5800., 5800.,
     & 5900., 2300., 3000., 3700., 4400., 5100., 5800., 5900., 5900.,
     & 6000., 2100., 2800., 3500., 4200., 4900., 5600., 6000., 6000.,
     & 6100., 1900., 2500., 3100., 3700., 4300., 4900., 5500., 6100.,
     & 6200., 1700., 2300., 2900., 3500., 4100., 4700., 5300., 5900.,
     & 6300., 1550., 2150., 2750., 3350., 3950., 4550., 5150., 5750.,
     & 6400., 1350., 1950., 2550., 3150., 3750., 4350., 4950., 5550.,
     & 7000., 1300., 1900., 2500., 3100., 3700., 4300., 4900., 5500.,
     & 8000., 1300., 1800., 2300., 2800., 3300., 3800., 4300., 4800.,
     & 8667., 1300., 1700., 2100., 2500., 2900., 3300., 3700., 4100.,
     & 1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000./
      data m177/  6200., 4800., 5400., 6000., 6200.,
     &            6300., 4750., 5350., 5950., 6300.,
     &            6400., 4450., 5050., 5650., 6250.,
     &            6500., 4150., 4750., 5350., 5950.,
     &            6600., 3850., 4450., 5050., 5650.,
     &            6700., 3600., 4200., 4800., 5400.,
     &            6800., 3350., 3950., 4550., 5150.,
     &            6900., 3150., 3750., 4350., 4950.,
     &            7000., 2950., 3550., 4150., 4750.,
     &            7100., 2800., 3300., 3800., 4300.,
     &            7200., 2600., 3100., 3600., 4100.,
     &            7300., 2450., 2950., 3450., 3950.,
     &            7400., 2250., 2750., 3250., 3750.,
     &            7500., 2100., 2600., 3100., 3600.,
     & 7600.,1950.,2450.,2950.,3450.,7700.,1750.,2250.,2750.,3250.,
     & 7800.,1600.,2100.,2600.,3100.,7900.,1450.,1950.,2450.,2950.,
     & 8000.,1300.,1800.,2300.,2800.,8677.,1300.,1700.,2100.,2500.,
     &            1.e20,-3000.,-3000.,-3000.,-3000./
       data m277/
     & 7300., 5600., 6100., 6600., 7100., 7300., 7300., 7300., 7300.,
     & 7500., 4950., 5450., 5950., 6450., 6950., 7450., 7500., 7500.,
     & 7700., 4450., 4950., 5450., 5950., 6450., 6950., 7450., 7700.,
     & 7900., 4050., 4550., 5050., 5550., 6050., 6550., 7050., 7550.,
     & 8100., 3650., 4050., 4450., 4850., 5250., 5650., 6050., 6450.,
     & 8300., 3300., 3700., 4100., 4500., 4900., 5300., 5700., 6100.,
     & 8500., 2950., 3350., 3750., 4150., 4550., 4950., 5350., 5750.,
     & 8700., 2600., 3000., 3400., 3800., 4200., 4600., 5000., 5400.,
     & 8800., 2450., 2850., 3250., 3650., 4050., 4450., 4850., 5250.,
     & 8900., 2300., 2700., 3100., 3500., 3900., 4300., 4700., 5100.,
     & 9000., 2150., 2550., 2950., 3350., 3750., 4150., 4550., 4950.,
     & 9100., 2000., 2300., 2600., 2900., 3200., 3500., 3800., 4100.,
     & 9300., 1800., 2100., 2400., 2700., 3000., 3300., 3600., 3900.,
     & 9400., 1700., 2000., 2300., 2600., 2900., 3200., 3500., 3800.,
     & 9500., 1550., 1850., 2150., 2450., 2750., 3050., 3350., 3650.,
     & 9670., 1450., 1750., 2050., 2350., 2650., 2950., 3250., 3550.,
     & 1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000./
      data s079/3200., 2600., 3400.,
     &          3300., 2500., 3300.,
     &          5000., 2300., 3100.,
     &          6000., 2300., 3000.,
     &          7000., 2300., 2900.,
     &          8000., 2300., 2800.,
     &          9000., 2300., 2700.,
     &         11000., 2300., 2500.,
     &         12000., 2300., 2400.,
     &          1.e20, 2300., 2300./
      data s179/4200., 3450., 4250.,
     &          4300., 3350., 4150.,
     &          4400., 3000., 3800.,
     &          4500., 2650., 3450.,
     &          4600., 2350., 3150.,
     &          5000., 2300., 3100.,
     &          6000., 2300., 3000.,
     &          7000., 2300., 2900.,
     &          8000., 2300., 2800.,
     &          9000., 2300., 2700.,
     &         10000., 2300., 2600.,
     &         11000., 2300., 2500.,
     &         12000., 2300., 2400.,
     &          1.e20, 2300., 2300./
      data m079/5000., 4000., 4800.,
     &          5200., 4000., 4700.,
     &          5300., 3900., 4600.,
     &          5400., 3600., 4300.,
     &          6000., 3400., 4100.,
     &          7000., 3400., 4000.,
     &          8000., 3400., 3900.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data m179/5000., 4800., 5600.,
     &          6000., 4800., 5500.,
     &          6200., 4800., 5400.,
     &          6300., 4750., 5350.,
     &          6400., 4450., 5050.,
     &          6500., 4150., 4750.,
     &          6600., 3850., 4450.,
     &          6700., 3600., 4200.,
     &          7000., 3400., 4000.,
     &          8000., 3400., 3900.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data m279/5000., 5700., 6500.,
     &          6000., 5700., 6400.,
     &          7000., 5700., 6300.,
     &          7200., 5700., 6200.,
     &          7300., 5600., 6100.,
     &          7400., 5300., 5800.,
     &          7500., 4950., 5450.,
     &          7600., 4650., 5150.,
     &          7700., 4450., 4950.,
     &          7800., 4200., 4700.,
     &          7900., 4050., 4500.,
     &          8000., 3850., 4350.,
     &          8100., 3650., 4050.,
     &          8200., 3450., 3850.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data aif/3*1., 1.1, 1.2, 4*1.3, 13*1./
      data ltg/.5, 4*.6, .4, .2, 3*0., 12*-.6/
      data rmax/   158., 138., 170., 9*200.,350./
      data teach/ .785, .69, .85, 9*1.,1.4/
      data reach/1.58, 1.38, 1.7, 9*2.,2.8/
c     data farmreg/ 55000.,  1.e20,  75000., 20000., 100000., 17500.,
c    &             150000., 15000., 200000., 12500., 250000., 10000.,
c    &             300000.,  7500., 400000.,  5000.,   1.e20,     0./
c     data farmsep/ 27500.,  1.e20,  37500., 10000.,  50000.,  8750.,
c    &              75000.,  7500., 100000.,  6250., 125000.,  5000.,
c    &             150000.,  3750., 200000.,  2500.,   1.e20,     0./
      data requ/  9*3200., 13*5200.,
     &            9*5200., 7200., 5*7560., 7*8900.,
     &            9*1000., 500., 11*510.,524./
      data tb2/ 52*0./
c
c only brackets are indexed.  for 1987 on standard deduction also.
c
      do 20 i=1,8
        tab(1,i)=tab79(1,i)*aif(law)
20    continue
      rt=0.
c     AGI
      agi=comnew(2)
      txp=data(7)
c     different capital loss rules
      if(comnew(5).lt.0) then
        if(law.le.1981) then
c           capital losses are deductable in full (vs.50% for fed) up
c           to r1,000 per taxpayer
          if(data(68).lt.0) then
            if(data(70).gt.(-2000*txp).and.data(70).lt.0) then
              caploss=max(data(70),-1000*txp)
              agi=agi + min(caploss-(.5*data(70)),0.)
            endif
          else if(data(68).ge.0) then
            xnet=data(70)+data(68)
            if(xnet.gt.(-2000*txp).and.xnet.lt.0)then
              caploss=max(xnet,-1000*txp)
              agi=agi + min(caploss-(.5*xnet),0.)
            endif
          endif
        else if(law.ge.1987) then
c             all capital losses limited to r500
          caploss=max(comnew(5),-500.)
          agi=agi-min(comnew(5)-caploss,0.)
        endif
      else if(comnew(5).gt.0) then
c       long term gains taxable in full before 1982, have a different exc
c       from fed 82 and 83, and have an exclusion in 87, 88, 89
       if(data(68).ge.0.) then
         agi=agi+(ltg(law)*max(data(70),0.))
       else if(data(68).lt.0) then
         agi=agi+(ltg(law)*max(data(70)+data(68),0.))
       endif
       agi=agi+comnew(7)
      endif
c State Income Tax Refund
      if(law.ge.1980)agi=agi-data(22)
c Two-earner deduction in Federal AGI - an addition for Wisconsin AGI
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
c Social Security benefits in AGI are not taxable for 1984
      if(law.ge.1984)agi=agi-comnew(79)
      mst=data(2)
      mar=sorm(mst,1.,2.)
      sep=data(3)
c
c     Standard Deduction
c
      if(law.le.1978) then
c for years before 1978
          stded=twn(.15*agi,0.,2000.)+depadd
      else if(law.ge.1979.and.law.le.1985) then
c for years 1979 - 1985
c       get stded from low inc tables
        stded=0.
      else if(law.ge.1986) then
c for years 1986+
        if(mar.eq.1) then
c for single, widowed and head of household
           if(agi.le.7500.) then
              stded = 5200.
           else
              stded = max(0.,5170.-(agi-7500.)*.12)
           endif
           if(law.ge.1994.and.(mst.eq.4.or.mst.eq.7)) then
c A new "head of household" filing status is available in 1994+
             if(agi.le.7500.) then
                stded = 7040.
             elseif (agi.gt.7500..and.agi.le.25000.) then
                stded = max(0.,6984.-(agi-7500.)*.225)
             else
                stded = max(0.,3070.-(agi-25000.)*.12)
             endif
           endif
        endif
        if(mar.eq.2) then
         if(mst.eq.2) then
c for married jointly
          if(law.eq.1986) then
c for year 1986 only
             if(agi.le.10000.) then
              stded = 7200.
             else
               stded=max(0.,7173.-(agi-10000.)*.128)
             endif
          elseif(law.eq.1987) then
c for year 1987 only
             if(agi.le.10000.) then
              stded = 7560.
             else
               stded=max(0.,7529.-(agi-10000.)*.125)
             endif
          elseif(law.ge.1988) then
c for years 1988+
             if(agi.le.10000.) then
              stded = 8900.
             else
               stded=max(0.,8851.-(agi-10000.)*.1978)
             endif
          endif
         endif
        if(mst.ne.2) then
c for married separately
          if(law.eq.1986) then
c for year 1986 only
             if(agi.le.4750.) then
                stded = 3420.
             elseif(agi.gt.4750.and.agi.le.5500) then
                stded = max(0.,3407.-(agi-4750.)*.053)
             else
                stded=max(0.,3367.-(agi-5500.)*.11)
             endif
          else if(law.eq.1987) then
c for year 1987 only
             if(agi.le.4750.) then
                stded = 3590.
             elseif(agi.gt.4750.and.agi.le.5500) then
                stded = max(0.,3574.-(agi-5000.)*.092)
             else
                stded=max(0.,3528.-(agi-5500.)*.125)
             endif
          elseif(law.ge.1988) then
c for years 1988+
             if(agi.le.4750.) then
                stded = 4230.
             elseif(agi.gt.4750.and.agi.le.5500) then
                stded = max(0.,4205.-(agi-5000.)*.148)
             else
                stded=max(0.,4131.-(agi-5500.)*.198)
             endif
          endif
         endif
        endif
      endif


c  low income allowance only before 1986
      old=data(9)
      idep=data(8)+2.
      if(law.le.1978)depadd=tablk(deptb77,7,agi,data)
      if(law.ge.1979)depadd=tablk(deptb79,9,agi,data)
      if(law.le.1978) then
        if(mar.eq.1.and.old.eq.0.) then
          lowinc=witab(s077,tb2,8,11,agi,idep,depadd)
        else if(mar.eq.1.and.old.eq.1.) then
          lowinc=witab(s177,tb2,5,14,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.0.) then
          lowinc=witab(m077,tb2,9,17,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.1.) then
          lowinc=witab(m177,tb2,5,21,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.2.) then
          lowinc=witab(m277,tb2,9,26,agi,idep,depadd)
        endif
      else if(law.ge.1979.and.law.le.1985) then
        if(mar.eq.1.and.old.eq.0.) then
          lowinc=witab(s079,tb2,3,10,agi,idep,depadd)
        else if(mar.eq.1.and.old.eq.1.) then
          lowinc=witab(s179,tb2,3,14,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.0.) then
          lowinc=witab(m079,tb2,3,12,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.1.) then
          lowinc=witab(m179,tb2,3,15,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.2.) then
          lowinc=witab(m279,tb2,3,19,agi,idep,depadd)
        endif
      else if(law.ge.1986) then
        lowinc=0.
      endif
      stded=max(stded,lowinc)
c    Itemized Deductions
c    become credit after 1986
      inrst=data(56)+data(57)
      contrib=data(58)+data(59)+data(60)
      if(law.le.1985) then
        xitded=comnew(24)
        if(law.le.1983)xitded=xitded+comnew(76)
        if(law.ge.1979.and.law.le.1985) then
          xitded=xitded+min(data(65),100.*txp)
          xitded=xitded-data(50)-data(51)-data(52)-data(55)
        endif
      else if(law.ge.1986) then
        health=data(47)+data(48)+data(49)
        xitded=health+contrib+inrst
        if(law.ge.1987)xitded=xitded+data(26)+data(63)+data(66)
      endif
      xitded = max(0.,xitded)
      if(law.le.1985) then
        deduc = max(xitded,stded)
        taxinc = max(0.,agi-deduc)
      else if(law.ge.1986) then
        taxinc = max(0.,agi-stded)
      endif
c  joint filing not allowed pre-86
      if(law.le.1978) then
        call look(tab77,taxinc,15,n,statax,1.,-data(2),rt)
      else if(law.ge.1979.and.law.le.1985) then
        call look(tab,taxinc,8,n,statax,1.,-data(2),rt)
      else if(law.eq.1986) then
        if(mst.eq.2)call look(tabj86,taxinc,4,n,statax,1.,0.,rt)
        if(mst.eq.3.or.mst.eq.4)call look(tabp86,taxinc,4,n,statax,1.,
     &       0.,rt)
        if(mar.eq.1)call look(tabs86,taxinc,4,n,statax,1.,0.,rt)
      else if(law.ge.1987.and.law.le.1997) then
        if(mst.eq.2)call look(tabj87,taxinc,3,n,statax,1.,0.,rt)
        if(mst.eq.3.or.mst.eq.6)call look(tabp87,taxinc,3,n,statax,1.,
     &       0.,rt)
        if(mar.eq.1)call look(tabs87,taxinc,3,n,statax,1.,0.,rt)
      else if(law.ge.1998) then
        if(mst.eq.2)call look(tabj98,taxinc,3,n,statax,1.,0.,rt)
        if(mst.eq.3.or.mst.eq.6)call look(tabp98,taxinc,3,n,statax,1.,
     &       0.,rt)
        if(mar.eq.1)call look(tabs98,taxinc,3,n,statax,1.,0.,rt)
      endif
      if(law.eq.1979)statax=statax-min(statax*.16,900.)
c 10% surtax in 1983
      if(law.eq.1983)statax=statax*1.1
c
c     Credits
c  non-refundable credits, taken pre-amnt, ira tax
c 1. Personal exemption credits
      if(law.le.1985) then
          exemp=(20*txp) + (5*data(9)) + (20*data(8))
          if(mst.eq.4.or.mst.eq.7) exemp = exemp + 20.
      elseif(law.ge.1986) then
          exemp=(25*data(9)) + (50*data(8))
      endif
c 2. Wisconsin Itemized deduction credit since 1986
      xcred = 0.
      if(law.ge.1986) xcred = .05*max(0.,xitded - stded)
c 3. School Property Tax Credit
      rcred=0.
      tcred=0.
      if(law.eq.1978) then
        if(data(51).eq.0) then
          rcred = 40.
        else
          tcred = twn(.1*data(51),40.,100.)
        endif
      elseif(law.ge.1979.and.law.le.1982) then
        if(data(51).eq.0.)rcred=(.024*rent)
        tcred=.12*data(51)
      else if(law.ge.1983.and.law.le.1985) then
        if(data(51).eq.0)rcred=(.02*rent)
        tcred=.1*data(51)
      else if(law.ge.1986) then
        cmax=rmax(law)/sep
        rstep=reach(law)
        if(data(51).eq.0)rcred=trent(100.,rstep,0.,1.,1.,rent,cmax)
        tstep=teach(law)
        tcred=trent(25.,tstep,0.,1.,1.,data(51),cmax)
      endif
      rcred=rcred*renter(data,comnew)
c 4. Child and Dependent Care Credit only for 1984 - 1985
      chcr = 0.
      if(law.eq.1984.or.law.eq.1985)  chcr=.3*comnew(53)
c 5. Working Families Tax Credit depends on WAGI. New in 1998.
      wcred = 0.
      if(law.ge.1998.and.data(105).eq.0.) then
         if(agi.le.9000.*data(7)) then
           wcred = statax
         elseif ((agi.le.10000..and.data(2).ne.2).or.
     &           (agi.le.19000..and.data(2).eq.2))  then
           if(data(2).eq.2) then
             eline7 = 19.-.001*agi
           else
             eline7 = 10.-.001*agi
           endif
           wcred = eline7*(statax -(exemp+xcred+tcred+rcred))
         endif
      endif
c 6.  Earned Income Credit
      earncr = 0.
c 1984-1985 Wisconsin EIC - 30% of federal EIC
      if(law.eq.1984.or.law.eq.1985)  then
         earncr=.3*comnew(59)
c for 1989-1994 % depends on number of children
      elseif(law.ge.1989) then
c the number of qualifying children = 1
         if(data(8).eq.1.) then
            if(law.ge.1989.and.law.le.1994) then
                    earncr=.05*comnew(59)
            else
                    earncr=.04*comnew(59)
            endif
         elseif(data(8).eq.2.) then
c the number of qualifying children = 2
            if(law.ge.1989.and.law.le.1994) then
                    earncr=.25*comnew(59)
            elseif(law.eq.1995) then
                    earncr=.16*comnew(59)
            else
                    earncr=.14*comnew(59)
            endif
         elseif(data(8).ge.3.) then
c the number of qualifying children = 3 and more
            if(law.ge.1989.and.law.le.1994) then
                    earncr=.75*comnew(59)
            elseif(law.eq.1995) then
                    earncr=.50*comnew(59)
            else
                    earncr=.43*comnew(59)
            endif
         endif
       endif
      credit = xcred+exemp+earncr+chcr+rcred+tcred+wcred
c for years before 1989 EIC was non-refudable
      if(law.le.1988) statax = max(0.,statax-credit)
      if(law.ge.1989)
     &   statax = max(0.,statax-exemp-xcred-rcred-tcred-wcred)
c    Additional Taxes
c alternative minimum tax
      amt=0.
      if(law.ge.1981.and.law.le.1985) then
        xtra=(contrib+inrst+data(66)-(.6*max(0.,agi)))
        xtra=max(0.,xtra)
        amt=max(0.,(data(81)+comnew(7)+data(18))+xtra-10000.)*.05
      else if(law.eq.1986) then
        amt=max(0.,(.55*comnew(70)))
      else if(law.ge.1987) then
        alminy=comnew(69)
        if(mar.eq.1) then
          if(law.ne.1989)phsout = .25*(max(0.,alminy-112500.))
          if(law.eq.1989)phsout = .25*(max(0.,alminy-155000.))
          if(law.le.1995) then
            alminy=alminy-max(0.,30000.-phsout)
          else
            alminy=alminy-max(0.,33750.-phsout)
          endif
        else if(mar.eq.2) then
          if(law.ne.1989)phsout = .25*(max(0.,alminy-(150000./sep)))
          if(law.eq.1989)phsout = .25*(max(0.,alminy-(155000./sep)))
          if(law.le.1995) then
               alminy=alminy-max(0.,40000./data(3)-phsout)
          else
               alminy=alminy-max(0.,45000./data(3)-phsout)
          endif
        endif
c amt -tentative minimum tax
        amt=max(0.,(alminy*.065))
      endif
c 7.  Married couple Credit when both spouses are employed since 1986
c     still non-refundable
      twocrd=0.
      if(law.ge.1986.and.law.le.1988) then
        twocrd = .025*min(18000.,min(data(85),data(86)))
      else if(law.ge.1989.and.law.le.1997) then
        twocrd = .02*min(15000.,min(data(85),data(86)))
      else if(law.ge.1998) then
        twocrd = .0217*min(14010.,min(data(85),data(86)))
      endif
      credit = credit + twocrd
      if(law.eq.1986) statax = max(0.,statax-twocrd)
c alternative minimum tax
      amt = max(0.,amt - statax)
      statax = statax+amt
      if(law.ge.1987)statax =max(0.,statax-twocrd)
c IRA, other retirement plans, MSA's penalties
      iratax=0.
      if(law.ge.1984) iratax = .33*data(42)
      statax = statax+iratax
c  filing requirements Who must file?
      if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then
        if(hy.lt.(requ(law,1) + requ(law,3)*data(9)))statax=0.
        return
      else
        if(hy.lt.(requ(law,2) + requ(law,3)*data(9)))statax=0.
        return
      endif
c
c     Refundable Credits
c   EIC becomes refundable in 1989 onward
      if(law.ge.1989) statax = statax-earncr
c  9.  Wisconsin Homestead Credit
      pcred=0.
      if(law.eq.1977..or.law.eq.1978) then
       if(hy.le.9300) then
c for year 1977,1978
        ptax = min(800.,data(51) + rent/4)
        if(hy.le.4000.) then
              tablea = 0.
        else
              tablea = (hy-4000)*.15
        endif
        tableb = max(0.,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.15) then
           pcred = tableb*.667
        else
           pcred = tableb *0.8
        endif
       endif
      else if(law.ge.1979.and.law.le.1982) then
       if(hy.le.14000) then
c for year 1979-1982
        ptax = min(1000.,data(51) + rent/4)
        if(hy.le.5000.) then
              tablea = 0.
        else
              tablea = (hy-5000)*.111
        endif
        tableb = max(0.,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.15) then
           pcred = tableb*.667
        else
           pcred = tableb *0.8
        endif
       endif
      else if(law.ge.1983.and.hy.le.15500.) then
c for year 1983
        ptax = min(1100.,data(51) + rent/5)
        if(hy.le.7000.) then
              tablea = 0.
        else
              tablea = (hy-7000)*.1294
        endif
        tableb = max(0.,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.10) then
           pcred = tableb*1.1
        else
           pcred = tableb *0.8
        endif
      else if(law.ge.1984..and.law.le.1988.and.hy.le.16500.) then
c for years 1984-1988
        ptax = min(1200.,data(51) + rent/4)
        if(hy.le.7400.) then
              tablea = 0.
        else
              tablea = (hy-7400)*.13167
        endif
        tableb = max(0.,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.10) then
           pcred = tableb*1.1
        else
           pcred = tableb *0.8
        endif
      else if(law.ge.1989.and.law.le.1990) then
c for year 1989-1990
        hymod = max(0.,hy - 250*data(8))
        if(hymod.le.18000.) then
          ptax = min(1350.,data(51) + rent/4)
          if(hymod.le.8000.) then
              tablea = 0.
          else
              tablea = (hy-8000)*.135
          endif
          tableb = max(0.,ptax - tablea)
          if(tableb.eq.0.) then
             pcred = 0.
          elseif(tableb.gt.0.and.tableb.le.10) then
             pcred = tableb*1.1
          else
             pcred = tableb *0.8
          endif
        endif
      else if(law.ge.1991) then
c for years 1991+
        hymod = max(0.,hy - 250*data(8))
        if(hymod.le.19154.) then
          ptax = min(1450.,data(51) + rent/4)
          if(hymod.le.8000.) then
              tablea = 0.
          else
              tablea = (hy-8000)*.13
          endif
          tableb = max(0.,ptax - tablea)
          if(tableb.eq.0.) then
            pcred = 0.
          elseif(tableb.gt.0.and.tableb.le.10) then
            pcred = tableb*1.1
          else
            pcred = tableb *0.8
          endif
        endif
      endif
      credit = credit + pcred
      statax = statax - pcred
      return
      end
