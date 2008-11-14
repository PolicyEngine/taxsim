c  Subroutines from Statutil
c
c
      double precision function socsec(data,law)
      implicit double precision (A-H,O-Z)
      dimension data(255),rate(1977:2013),ceil(1977:2013)
      data rate
     *      /      .0585,.0605,.0613,.0613,
     *       .0665,.0670,.0670,.0700,.0705,
     *       .0715,.0715,.0751,.0751,24*.0765/
      data ceil
     *     /        16500., 17700., 22900., 25900.,
     *      29700., 32400., 35700., 37800., 39600.,
     *      42000., 43800., 45000., 48000., 51300.,
     *      53400., 55500., 57600., 60600., 61200.,
     *      62700., 65400., 68400., 72600., 76200.,
     *      80400., 84900., 87000., 87900., 90000.,
     *      94200., 97500., 99400.,102400.,105000.,
     *     107620.,107620.,113050./
      if(data(85).ne.0.or.data(86).ne.0) then
         socsec =  (min(data(85),ceil(law))+min(data(86),ceil(law)))*
     &              rate(law)+(data(43)+data(44))
      else
         socsec=min(data(11),ceil(law))*rate(law)+data(43)+data(44)
      endif
      return
      end
      double precision function xjobs(data,law)
      implicit double precision (A-H,O-Z)
      dimension data(100),rate1(1977:1994),rate2(1977:1994)
      data rate1/10*.5,3*.4,5*0./
      data rate2/10*.25,8*0./
      amt1=0.
      amt2=0.
      xjobs=0.
      if(law.le.1986) then
          amt1=data(37)*2/3
          amt2=amt1/2
          xjobs=min(12000.0d0,(amt1/rate1(law))+(amt2/rate2(law)))
      elseif(law.ge.1987.and.law.le.1989) then
          amt1=data(37)
          amt2=0.
          xjobs=min(6000.0d0,(amt1/rate1(law)))
      elseif(law.ge.1990) then
          xjobs=0.
      endif
      return
      end
c
      subroutine look(table,y,ntab,n,statax,aif,data2,rt,data)
      implicit double precision (A-H,O-Z)
      common/times/z,p,txrate,h
      dimension table(2,ntab),data(255)
c negative data2 is signal that separate filing is allowed.
      h=0.
c     ntab=25
      call look2(table,y,ntab,n,statax,aif,dabs(data2),rt,data)
      if(data2.eq.-2.) then
         yh= max(data(85),data(86))+(y-data(11))/2.
         yw=y-yh
         h=2
         call look2(table,yw,ntab,n,taxw,aif,1.0d0,rt,data)
         h=1
         call look2(table,yh,ntab,n,taxh,aif,1.0d0,rt,data)
         if(taxw+taxh.gt.statax.and.data(209).eq.2)
     & write(*,*) 'should not file jointly',data(6),data(100),data(101)
         statax=min(statax,taxw+taxh)
      endif
      return
      end

      subroutine look2(table,y,ntab,n,statax,aif,data2,rt,data)
      implicit double precision (A-H,O-Z)
c aif=annual inflation factor if indexed,otherwise 1.
      common/times/z,p,txrate,h
      common/x/ct
c data2=marital status if joint filing is allowed,otherwise 0.
      dimension table(2,ntab),data(255)

c This line is in here to avoid unused variable errors
      if(data2.eq.543)write(*,*) 'unused var'

      ajnt=1.
      if(data2.eq.2.or.data2.eq.5.)ajnt=2
      y1=max(y/aif/ajnt,0.0d0)
      statax=0.
      rt=0.
      yleft=y1
      rate=table(2,1)/100.
      if(y1.lt.table(1,1)) goto 99
      statax=table(1,1)*table(2,1)/100.
      do 10 i=2,ntab
       if(table(1,i).lt.table(1,i-1).or.table(2,i).lt..1) then
        if(table(2,i).ne.0)write(*,2)table(1,i),table(1,i-1),table(2,i),
     &  data(101),data(6),data(100)
       endif
       yleft=y1-table(1,i-1)
       rate=table(2,i)/100.
           if(y1.lt.table(1,i)) goto 99
           statax=statax+(table(1,i)-table(1,i-1))*rate
1     format(1x,8f8.2)
2     format(' error in look2:',3f8.2,f6.0,f4.0,f12.0)
10    continue
      yleft=y1-table(1,ntab)
99    continue
      statax=aif*ajnt*(yleft*rate+statax)
c     calculating marginal tax rate
      rt=rate
c      if(ct.eq.1) then
c        write(*,*)
c      endif
      return
      end
      double precision function disap(y,alow,ahigh)
      implicit double precision (A-H,O-Z)
      if(ahigh.le.alow) write(6,100) alow,ahigh
100   format(' error in disap',2g12.5)
      disap=1.-min(max(((y-alow)/ahigh-alow),0.0d0),1.0d0)
      return
      end
      double precision function xif(logic,real)
      implicit double precision (A-H,O-Z)
      logical logic
      xif=0.
      if(logic) xif=real
      return
      end

      double precision function tablk(table,n,y,data)
      implicit double precision (A-H,O-Z)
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

      double precision function tablki(table,n,y,data)
      implicit double precision (A-H,O-Z)
      dimension table(2,n),data(100)
      do 200 j=1,n
      num=j
      if(j+1.ge.n) goto 2
      if(table(1,j+1).le.table(1,j))write(6,100)table(1,j)
     $           ,table(1,j+1),data(6)
  100 format(' error in tablk',3g12.5)
   2  if(y.lt.table(1,j)) go to 210
  200 continue
  210 if(num.eq.1) then
         tablki = table(2,num)
      else if(num.lt.n) then
         w = (y-table(1,num-1))/(table(1,num)-table(1,num-1))
         if(table(2,num).gt.table(2,num-1)) then
           tablki = w*table(2,num-1) + (1-w)*table(2,num)
         else
           tablki = w*table(2,num) + (1-w)*table(2,num-1)
         endif
      else if(num.eq.n) then
         tablki=table(2,num)
      endif
      return
      end

      function lastk()
      implicit double precision (A-H,O-Z)
      lastk=13
      return
      end
      double precision function sorm(mart,a,b)
      implicit double precision (A-H,O-Z)
c     this soubroutine determines married or single status
      sorm=a
      if(mart.eq.2.or.mart.eq.3.or.mart.eq.6)sORM=b
      return
      end

      block data inpc87
      implicit double precision (A-H,O-Z)
      common/pce96/gnpd(1973:1999)
      data gnpd
     * /      34.02,36.96,40.37,42.79,45.59,48.75,52.70,57.38,62.70,
     *  66.51,69.24,71.8,74.05,75.66,77.84,80.46,83.56,86.83,89.76,
     *  91.70,94.16,96.14,98.19,100.,101.66,102.86,104.37/
      end
c
      double precision function keoles(data,comnew,lawyr)
      implicit double precision (A-H,O-Z)
c     adjusts keogh deductions to requested year levels
      dimension data(255),comnew(255)
      double precision keogh, kghmax,kghlim
      kghmax = 7500.
      if (lawyr.eq.1982.or.lawyr.eq.1983) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)-data(80)
      retlim = max(0.0d0,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      keoles=max(0.0d0,comnew(14)-keogh)
      return
      end
c
      double precision function irales(data,comnew,lawyr)
      implicit double precision (A-H,O-Z)
c     adjusts ira deductions tp requested year levels
      dimension data(255),comnew(255)
      double precision iramax, iralim
      sepret=data(3)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7)iramax = iramax/2.
      bus = data(17)+data(75)+data(79)-data(80)
      busnet = max(0.0d0,bus-comnew(14))
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
      irales=max(0.0d0,comnew(12)-ira)
      return
      end
c
      double precision function divexc(data,comnew,law)
      implicit double precision (A-H,O-Z)
c     computes the amount of the federal div (int) excl
      dimension data(255), comnew(255)
      divexc=0.
      diff=0.
      if(law.ne.1981) diff= data(12) - comnew(4)
      if(law.eq.1981) diff= data(12) + data(14) - comnew(4)
3     format(' error in divexc, year:',i5,'divs:',f8.0,'int:',f8.0,
     + 'divs net of exc (from fed prg):',f8.0)
      divexc=diff
      return
      end
c
      double precision function disab(data,comnew,law)
      implicit double precision (A-H,O-Z)
c     computes amount of federal disability exclusion
      dimension data(255),comnew(255)
      disab=0.
      if(law.ge.1981.and.law.le.1985) then
           disab=data(25)
        else
           disab=max(0.0d0,data(25)-comnew(16))
      endif
      return
      end
c
      double precision function trent(foreac,diff,
     & starty,stamnt,sign,tabby,tmax)
      implicit double precision (A-H,O-Z)
      trent=0.
      over=max(0.0d0,tabby-starty)
      if(over.gt.0) then
         trent=stamnt
         iplus=aint(over/foreac)
         if(sign.eq.1)trent=trent+(iplus*diff)
         if(sign.eq.-1)trent=trent-(iplus*diff)
         trent=max(0.0d0,min(trent,tmax))
      endif
      return
      end
c
c
      double precision function renter(data,comnew)
      implicit double precision (A-H,O-Z)
c     determines whether a return with no property tax is likely to
c     pay rent
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     & earncr,credit,rt
      dimension data(160), comnew(100)
      renter=0.
c      agi=max(0.0d0,comnew(2))
      y=data(11)+data(23)
      y=y+comnew(84)
      if(data(51).eq.0.or.data(160).gt.0.) renter=1.
      return
      end
c  WISCONSIN
c  State 50
c
c   Updated through 2007
      subroutine witax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      dimension data(255),comnew(255)
c     tab names denote /S ingle or M arried/,/# of people over 65/,
c       and the /year/
      double precision s077(8,11),s177(5,14)
      double precision m077(9,17),m177(5,21),m277(9,17)
      dimension s079(3,10),s179(3,14)
      double precision m079(3,12),m179(3,15),m279(3,19),lowinc
      dimension dept77(2,7), dept79(2,9), aif(1980:1985)
      double precision ltg(1977:2007)
      dimension ex(2000:2007),exold(2000:2007),aif01(2001:2004)
c     real farmreg(2,9), farmsep(2,9)
      dimension tabj87(2,3),tabp87(2,3),tabs87(2,3)
      dimension tabj98(2,3),tabp98(2,3),tabs98(2,3)
      dimension tabj99(2,3),tabp99(2,3),tabs99(2,3)
      dimension tab77(2,15),tab79(2,8)
      dimension tabj86(2,4),tabp86(2,4),tabs86(2,4)
      dimension tab(2,8), tb2(2,26)
      dimension tab00s(2,5), tab00j(2,5),tab00n(2,5)
      dimension tab01s(2,4), tab01j(2,5),tab01n(2,5)
      dimension tab05s(2,4), tab05j(2,4)
      dimension tab06s(2,4), tab06j(2,4)
      dimension reach(1986:2007), teach(1986:2007), rmax(1986:2007)
      dimension aifst(2000:2007),alms(1987:2007),almm(1987:2007)
c Standard deduction table
      data aifst/1.,1.03,1.062,1.082,1.104,1.134,1.175,1.22/
      data aif01/1.,1.0677,1.0867,1.1105/
      data ex/600.,7*700./
      data exold/200.,7*250./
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
      data tabj99/ 10160., 4.77, 20320., 6.37,  1.e20, 6.77/
      data tabp99/  5080., 4.77, 10160., 6.37,  1.e20, 6.77/
      data tabs99/  7620., 4.77, 15240., 6.37,  1.e20, 6.77/
      data tab00s/5000. ,  4.73,  8000.,  4.9 ,  16000.,6.35,
     &          116891. ,  6.55,  1.e20,  6.75/
      data tab00j/5000. ,  4.73, 11000.,  4.85 , 21000.,6.35,
     &          155851. ,  6.55,  1.e20,  6.75/
      data tab00n/5000. ,  4.73,  6000.,  5.9  , 11000.,6.35,
     &           77925.5,  6.55,  1.e20,  6.75/
      data tab01s/8000. ,  4.6,  16000.,6.2,
     &          116330. ,  6.5,  1.e20,  6.75/
      data tab01j/10000. ,  4.6, 11000.,  5.1 ,22000.,6.2,
     &           155100. ,  6.5,  1.e20,  6.75/
      data tab01n/5000. ,  4.6,  6000.,  5.7  , 11000.,6.2,
     &           77550. ,  6.5,  1.e20,  6.75/
      data tab05s/ 8000.,4.6,18000.,6.2,132580.,6.5,1.e20,6.75/
      data tab05j/12000.,4.6,24000.,6.2,176770.,6.5,1.e20,6.75/
c
      data tab06s/ 9000.,4.6,19000.,6.2,137410.,6.5,1.e20,6.75/
      data tab06j/12000.,4.6,24000.,6.2,183210.,6.5,1.e20,6.75/
c
      data dept77/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
     &             9000., 400., 9669., 300., 1.e20,   0./
      data dept79/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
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
      data aif/ 1.1, 1.2, 4*1.3 /
      data ltg/.5, 4*.6, .4, .2, 3*0., 21*-.6/
      data rmax/   158., 138., 170., 9*200.,350.,0.,8*300./
      data teach/ .785, .69, .85, 9*1.,1.4,0.,8*3./
      data reach/1.58, 1.38, 1.7, 9*2.,2.8,0.,8*2.4/
c     data farmreg/ 55000.,  1.e20,  75000., 22000., 100000., 17500.,
c    &             150000., 15000., 200000., 12500., 250000., 10000.,
c    &             300000.,  7500., 400000.,  5000.,   1.e20,     0./
c     data farmsep/ 27500.,  1.e20,  37500., 10000.,  50000.,  8750.,
c    &              75000.,  7500., 100000.,  6250., 125000.,  5000.,
c    &             150000.,  3750., 200000.,  2500.,   1.e20,     0./
c     data requ/  9*3200., 14*5200.,
c    &            9*5200., 7200., 5*7560., 8*8900.,
c    &            9*1000., 500., 11*510.,2*524./
      data tb2/ 52*0./
      data alms /9*30000.,6*33750.,3*35750.,40250.,2*33750./
      data almm /9*40000.,6*45000.,3*49000.,58000.,2*45000./
c
c only brackets are indexed.  for 1987 on standard deduction also.
c
      if(law.ge.1980.and.law.le.1985) then
       do 20 i=1,8
        tab(1,i)=tab79(1,i)*aif(law)
20     continue
      endif
      rt=0.
c     AGI
      agi=comnew(2)
      txp=data(7)
c     different capital loss rules
      if(comnew(5).lt.0.0d0) then
        if(law.le.1981) then
c           capital losses are deductable in full (vs.50% for fed) up
c           to r1,000 per taxpayer
          if(data(68).lt.0.0d0) then
            if(data(70).gt.(-2000*txp).and.data(70).lt.0.0d0) then
              caplss=max(data(70),-1000*txp)
              agi=agi + min(caplss-.5*data(70),0.0d0)
            endif
          else if(data(68).ge.0.0d0) then
            xnet=data(70)+data(68)
            if(xnet.gt.(-2000*txp).and.xnet.lt.0.0d0)then
              caplss=max(xnet,-1000*txp)
              agi=agi + min(caplss-(.5*xnet),0.0d0)
            endif
          endif
        else if(law.ge.1987) then
c all capital losses limited to r500
          caplss=max(comnew(5),-500.0d0)
          agi=agi-min(comnew(5)-caplss,0.0d0)
        endif
      else if(comnew(5).gt.0.0d0) then
c long term gains taxable in full before 1982, have a different exc
c from fed 82 and 83, and have an exclusion in 87, 88, 89
       if(data(68).ge.0.) then
         agi=agi+(ltg(law)*max(data(70),0.0d0))
       else if(data(68).lt.0) then
         agi=agi+(ltg(law)*max(data(70)+data(68),0.0d0))
       endif
       agi=agi+comnew(7)
      endif
c State Income Tax Refund
      if(law.ge.1980)agi=agi-data(22)
c Two-earner deduction in Federal AGI - an addition for Wisconsin AGI
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
c Social Security benefits in AGI are not taxable for 1984,1985
      if(law.ge.1986.and.data(91).gt.0)
     &        agi = agi - max(0.0d0,comnew(79)-data(91)/2)
      mst=data(2)
      mar=sorm(mst,1.0d0,2.0d0)
      sep=data(3)
c Standard Deduction
      if(law.le.1978) then
c for years before 1978
          stded=twn(.15*agi,0.0d0,2000.0d0)+depadd
      else if(law.ge.1979.and.law.le.1985) then
c for years 1979 - 1985
c       get stded from low inc tables
        stded=0.
      else if(law.ge.1986.and.law.le.1999) then
c for years 1986+
        if(mar.eq.1) then
c for single, widowed and head of household
           if(agi.le.7500.) then
              stded = 5200.
              if(law.eq.1999) stded = 5280.
           else
              stded = max(0.0d0,5170.-(agi-7500.)*.12)
              if(law.eq.1999) stded = max(0.0d0,5280.-(agi-7500.)*.12)
           endif
           if(law.ge.1994.and.(mst.eq.4.or.mst.eq.7)) then
c A new "head of household" filing status is available in 1994+
             if(agi.le.7500.) then
                stded = 7040.
                if(law.eq.1999) stded = 7150.
             elseif (agi.gt.7500..and.agi.le.25000.) then
                stded = max(0.0d0,6984.-(agi-7500.)*.225)
                if(law.eq.1999)stded = max(0.0d0,7121.-(agi-7500.)*.225)
             else
                stded = max(0.0d0,3070.-(agi-25000.)*.12)
                if(law.eq.1999)stded = max(0.0d0,3181.-(agi-25000.)*.12)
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
               stded=max(0.0d0,7173.-(agi-10000.)*.128)
             endif
          elseif(law.eq.1987) then
c for year 1987 only
             if(agi.le.10000.) then
              stded = 7560.
             else
               stded=max(0.0d0,7529.-(agi-10000.)*.125)
             endif
          elseif(law.ge.1988) then
c for years 1988+
             if(agi.le.10000.) then
              stded = 8900.
              if(law.eq.1999) stded = 9040.
             else
               stded=max(0.0d0,8851.-(agi-10000.)*.1978)
               if(law.eq.1999)stded=max(0.0d0,9022.-(agi-10000.)*.1978)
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
                stded = max(0.0d0,3407.-(agi-4750.)*.053)
             else
                stded=max(0.0d0,3367.-(agi-5500.)*.11)
             endif
          else if(law.eq.1987) then
c for year 1987 only
             if(agi.le.4750.) then
                stded = 3590.
             elseif(agi.gt.4750.and.agi.le.5500) then
                stded = max(0.0d0,3574.-(agi-4750.)*.092)
             else
                stded=max(0.0d0,3528.-(agi-5500.)*.125)
             endif
          elseif(law.ge.1988.and.law.le.1998) then
c for years 1988-98
             if(agi.le.4750.) then
                stded = 4230.
             elseif(agi.gt.4750.and.agi.le.5500) then
                stded = max(0.0d0,4205.-(agi-5000.)*.148)
             else
                stded=max(0.0d0,4131.-(agi-5500.)*.198)
             endif
          elseif(law.eq.1999) then
c for year 1999 separate filing
             if(agi.le.4830.) then
                stded = 4300.
             elseif(agi.gt.4830.and.agi.le.5500) then
                stded = max(0.0d0,4283.-(agi-4830.)*.132)
             else
                stded=max(0.0d0,4283.-(agi-5500.)*.1978)
             endif
          endif
         endif
        endif
      else if(law.ge.2000) then
c for year 2000
        coeff = aifst(law)
        if(mst.eq.1) then
c for single
           b = 10500*coeff
           if(agi.le.b) then
              stded = 7200*coeff
           else
              stded = max(0.0d0,7200*coeff-(agi-b)*.12)
           endif
        else if(mst.eq.4.or.mst.eq.7) then
c for head of household
           b = 10500*coeff
           c = 30500*coeff
           if(agi.le.b) then
              stded = 9300*coeff
           else if (agi.gt.b.and.agi.le.c) then
                stded = max(0.0d0,9300*coeff-(agi-b)*.225)
           else
                stded = max(0.0d0,4826*coeff-(agi-c)*.12)
           endif
        else if(mst.eq.2.or.mst.eq.5) then
c for married jointly
           b= 14500*coeff
           if(agi.le.b) then
              stded = 12970*coeff
           else
c               stded=max(0.0d0,12934*coeff-(agi-14500*coeff)*.197)
               stded=max(0.0d0,12934*coeff-(agi-b)*.175)
           endif
        else
c for married separately
           b = 6920*coeff
           c = 8000*coeff
           if(agi.le.b) then
                stded = 6160*coeff
           elseif(agi.gt.b.and.agi.le.c) then
                stded = max(0.0d0,6160*coeff-(agi-b)*.156)
           else
                stded = max(0.0d0,4996*coeff-(agi-c)*.198)
           endif
        endif
      endif
c  low income allowance only before 1986
      nold=data(9)
      idep=data(8)+2.
      if(law.le.1978)depadd=tablk(dept77,7,agi,data)
      if(law.ge.1979)depadd=tablk(dept79,9,agi,data)
      if(law.le.1978) then
        if(mar.eq.1.and.nold.eq.0) then
          lowinc=witab(s077,tb2,8,11,agi,idep,depadd)
        else if(mar.eq.1.and.nold.eq.1) then
          lowinc=witab(s177,tb2,5,14,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.0) then
          lowinc=witab(m077,tb2,9,17,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.1) then
          lowinc=witab(m177,tb2,5,21,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.2) then
          lowinc=witab(m277,tb2,9,26,agi,idep,depadd)
        endif
      else if(law.ge.1979.and.law.le.1985) then
        if(mar.eq.1.and.nold.eq.0) then
          lowinc=witab(s079,tb2,3,10,agi,idep,depadd)
        else if(mar.eq.1.and.nold.eq.1) then
          lowinc=witab(s179,tb2,3,14,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.0) then
          lowinc=witab(m079,tb2,3,12,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.1) then
          lowinc=witab(m179,tb2,3,15,agi,idep,depadd)
        else if(mar.eq.2.and.nold.eq.2) then
          lowinc=witab(m279,tb2,3,19,agi,idep,depadd)
        endif
      else if(law.ge.1986) then
        lowinc=0.
      endif
      stded=max(stded,lowinc)
c    Itemized Deductions
c    become credit after 1986
      inrst=data(56)+data(57)
      contr=data(58)+data(59)+data(60)
      if(law.le.1985) then
        xitded=comnew(24)
c       if(law.le.1983)xitded=xitded+comnew(76)
        if(law.ge.1979.and.law.le.1985) then
          xitded=xitded+min(data(65),100.*txp)
          xitded=xitded-data(50)-data(51)-data(52)-data(55)
        endif
      else if(law.ge.1986) then
        health=comnew(20)
        xitded=health+contr+inrst
        if(law.ge.1987)xitded=xitded+data(26)+
     &          max(0.0d0,data(63)-.02*comnew(2))+data(66)
      endif
      xitded = max(0.0d0,xitded)
      if(law.le.1985) then
        deduc = max(xitded,stded)
        taxinc = max(0.0d0,agi-deduc)
      else if(law.ge.1986) then
        taxinc = max(0.0d0,agi-stded)
      endif
c Deduction for Exemptions since 2000
      exemp = 0.
      if(law.ge.2000) exemp=ex(law)*(data(8)+data(7))
     &+exold(law)*(data(9)+data(10))
      taxinc=max(taxinc-exemp,0.0d0)
c  joint filing not allowed pre-86
      if(law.le.1978) then
        call look(tab77,taxinc,15,n,statax,1.0d00,-data(2),rt,data)
      else if(law.ge.1979.and.law.le.1985) then
        call look(tab,taxinc,8,n,statax,1.0d00,-data(2),rt,data)
      else if(law.eq.1986) then
        if(mst.eq.2)
     &   call look(tabj86,taxinc,4,n,statax,1.0d00,0.0d0,rt,data)
        if(mst.eq.3.or.mst.eq.4)
     &   call look(tabp86,taxinc,4,n,statax,1.0d00,0.0d0,rt,data)
        if(mar.eq.1)
     &   call look(tabs86,taxinc,4,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.ge.1987.and.law.le.1997) then
        if(mst.eq.2)
     &   call look(tabj87,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mst.eq.3.or.mst.eq.6)
     &   call look(tabp87,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mar.eq.1)
     &   call look(tabs87,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.eq.1998) then
        if(mst.eq.2)
     &   call look(tabj98,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mst.eq.3.or.mst.eq.6)
     &   call look(tabp98,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mar.eq.1)
     &   call look(tabs98,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.eq.1999) then
        if(mst.eq.2)
     &   call look(tabj99,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mst.eq.3.or.mst.eq.6)
     &   call look(tabp99,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
        if(mar.eq.1)
     &   call look(tabs99,taxinc,3,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.eq.2000) then
        if(mst.eq.2)
     &   call look(tab00j,taxinc,5,n,statax,1.0d00,0.0d0,rt,data)
        if(data(3).eq.2)
     &   call look(tab00n,taxinc,5,n,statax,1.0d00,0.0d0,rt,data)
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)
     &   call look(tab00s,taxinc,5,n,statax,1.0d00,0.0d0,rt,data)
      else if(law.ge.2001.and.law.le.2004) then
        if(mst.eq.2)
     &   call look(tab01j,taxinc,5,n,statax,aif01(law),0.0d0,rt,data)
        if(data(3).eq.2)
     &   call look(tab01n,taxinc,5,n,statax,aif01(law),0.0d0,rt,data)
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)
     &   call look(tab01s,taxinc,4,n,statax,aif01(law),0.0d0,rt,data)
      else if(law.eq.2005) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         call look(tab05s,taxinc,4,n,statax,1.0d0,0.0d0,rt,data)
        else
         taxy = taxinc/data(3)
         call look(tab05j,taxy,4,n,statax,1.0d0,0.0d0,rt,data)
         statax = statax*data(3)
        endif
      else if(law.ge.2006) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
         call look(tab06s,taxinc,4,n,statax,1.0d0,0.0d0,rt,data)
        else
         taxy = taxinc/data(3)
         call look(tab06j,taxy,4,n,statax,1.0d0,0.0d0,rt,data)
         statax = statax*data(3)
        endif
      endif
      if(law.eq.1979)statax=statax-min(statax*.16,900.0d0)
c 10% surtax in 1983
      if(law.eq.1983)statax=statax*1.1
c
c     Credits
c  non-refundable credits, taken pre-amnt, ira tax
c 1. Personal exemption credits before year 2000.
      exempc = 0.
      if(law.le.1985) then
          exempc=(20.*txp) + (5*data(9)) + (20*data(8))
          if(mst.eq.4.or.mst.eq.7) exempc = exempc + 20.
      elseif(law.le.1996) then
          exempc=(25*data(9)) + (50*data(8))
      elseif(law.le.1999) then
         exempc =  50.*data(8)
         if(data(9).gt.0.0d0) then
           if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
             if(data(159).le.30000) exempc = exempc + 25.
             if(data(159).gt.30000.and.data(159).le.31000)
     &         exempc = exempc + 25 - .025*(data(159)-30000)
           elseif(mst.eq.2) then
             if(data(159).le.40000) exempc = exempc + 25.*data(9)
             if(data(159).gt.40000..and.data(159).le.41000.)
     &         exempc = exempc + 25.*data(9) - .025*(data(159)-40000.)
           else
             if(data(159).le.20000.) exempc = exempc + 25.
             if(data(159).gt.20000..and.data(159).le.21000.)
     &         exempc = exempc + 25. - .025*(data(159)-20000.)
           endif
         endif
      endif
c 2. Wisconsin Itemized deduction credit since 1986
      xcred = 0.
      if(law.eq.1999.and.data(4).eq.-2) xitded=0
      if(law.ge.1986) xcred = .05*max(0.0d0,xitded - stded)
c 3. School Property Tax Credit
c The School property tax/rent credit is not available in 1999
      rcred=0.
      tcred=0.
      if(law.eq.1978) then
        if(data(51).eq.0) then
          rcred = 40.
        else
          tcred = twn(.1*data(51),40.0d0,100.0d0)
        endif
      elseif(law.ge.1979.and.law.le.1982) then
        if(data(51).eq.0.)rcred=.024*data(160)
        tcred=.12*data(51)
      else if(law.ge.1983.and.law.le.1985) then
        if(data(51).eq.0.d0)rcred=.02*data(160)
        tcred=.1*data(51)
      else if((law.ge.1986.and.law.le.1998).or.law.ge.2000) then
c For 2000+numbers are given if Heat Is Included in Rent
        cmax=rmax(law)/sep
        rstep=reach(law)
        if(data(51).eq.0.0d0)
     &    rcred=trent(100.0d0,rstep,0.0d0,1.0d00,1.0d0,data(160),cmax)
        tstep=teach(law)
        if(law.le.1999) then
         tcred=trent(25.0d0,tstep,0.0d0,1.0d00,1.0d0,data(51),cmax)
        else if(law.ge.2000) then
         tcred=trent(25.0d0,tstep,0.0d0,2.0d00,1.0d0,data(51),cmax)
        endif
      endif
      rcred=rcred*renter(data,comnew)
c 4. Child and Dependent Care Credit only for 1984 - 1985
      chcr = 0.
      if(law.eq.1984.or.law.eq.1985)  chcr=.3*comnew(53)
c 5. Working Families Tax Credit depends on WAGI. New in 1998.
      wcred = 0.
      if(law.ge.1998.and.data(105).ne.1.0d0) then
         if(agi.le.9000.*data(7)) then
           wcred = statax
         elseif ((agi.le.10000..and.mst.ne.2).or.
     &           (agi.le.19000..and.mst.eq.2))  then
           if(mst.eq.2) then
             eline7 = 19.-.001*agi
           else
             eline7 = 10.-.001*agi
           endif
           wcred = eline7*max(0.0d0,statax -exempc-xcred-tcred-rcred)
         endif
      endif
c 6.  Earned Income Credit
      earncr = 0.
c 1984-1985 Wisconsin EIC - 30% of federal EIC
      if(law.eq.1984.or.law.eq.1985)  then
         earncr=.3*comnew(59)
c for 1989-1993 % depends on number of children
      elseif(law.ge.1989) then
c the number of qualifying children = 1
         earned=comnew(37)
         if(data(8).eq.1.0d0) then
            if(law.ge.1989.and.law.le.1993) then
                    earncr=.05*comnew(59)
c Only in 1994 Schedule EICW exists.
            else if(law.eq.1994) then
               earncr = min(.012*earned,92.0d0)
               if (agi.gt.12570.or.earned.gt.12570)
     &          earncr= max(0.0d0,earncr-.008*(max(agi,earned)-12570))
                if (mst.eq.3.or.mst.eq.6.or.data(105).gt.0.0d0)earncr=0.
            elseif(law.ge.1995) then
                    earncr=.04*comnew(59)
            endif
         elseif(data(8).eq.2.0d0) then
c the number of qualifying children = 2
            if(law.ge.1989.and.law.le.1993) then
                    earncr=.25*comnew(59)
            elseif(law.eq.1994) then
               earncr = min(.063*earned,499.0d0)
               if (agi.gt.12570.or.earned.gt.12570)
     &          earncr= max(0.0d0,earncr-.045*(max(agi,earned)-12570))
                if(mst.eq.3.or.mst.eq.6.or.data(105).gt.0.0d0)earncr=0.
            elseif(law.eq.1995) then
                    earncr=.16*comnew(59)
            else
                    earncr=.14*comnew(59)
            endif
         elseif(data(8).ge.3.0d0) then
c the number of qualifying children = 3 and more
            if(law.ge.1989.and.law.le.1993) then
                    earncr=.75*comnew(59)
            elseif(law.eq.1994) then
               earncr = min(.188*earned,1496.0d0)
               if (agi.gt.12570.or.earned.gt.12570)
     &          earncr= max(0.0d0,earncr-.134*(max(agi,earned)-12570))
                if (mst.eq.3.or.mst.eq.6.or.data(105).gt.0.0d0)earncr=0.
            elseif(law.eq.1995) then
                    earncr=.50*comnew(59)
            else
                    earncr=.43*comnew(59)
            endif
         endif
      endif
      credit = xcred+exempc+earncr+chcr+rcred+tcred+wcred
c for years before 1989 EIC was non-refudable
      if(law.le.1988) statax = max(0.0d0,statax-credit)
      if(law.ge.1989)
     &   statax = max(0.0d0,statax-exempc-xcred-rcred-tcred-wcred)
c Additional Taxes
c alternative minimum tax
      amt=0.
      if(law.ge.1981.and.law.le.1985) then
        xtra=(contr+inrst+data(66)-(.6*max(0.0d0,agi)))
        xtra=max(0.0d0,xtra)
        amt=max(0.0d0,(data(81)+comnew(7)+data(18))+xtra-10000.)*.05
      else if(law.eq.1986) then
        amt=max(0.0d0,.55*comnew(70))
      else if(law.ge.1987) then
        alminy=comnew(69)
        if(law.eq.1989)phsout = .25*max(0.0d0,alminy-(155000./sep))
        if(mar.eq.1) then
          if(law.ne.1989)phsout = .25*max(0.0d0,alminy-112500.)
          alminy=alminy-max(0.0d0,alms(law)-phsout)
        else if(mar.eq.2) then
          if(law.ne.1989)phsout = .25*max(0.0d0,alminy-(150000./sep))
          alminy=alminy-max(0.0d0,almm(law)/data(3)-phsout)
        endif
c amt -tentative minimum tax
        amt=max(0.0d0,alminy*.065)
      endif
c 7.  Married couple Credit when both spouses are employed since 1986
c still non-refundable
      twocrd=0.
      if(law.ge.1986.and.law.le.1988) then
        twocrd = .025*min(18000.0d0,min(data(85),data(86)))
      else if(law.ge.1989.and.law.le.1997) then
        twocrd = .02*min(15000.0d0,min(data(85),data(86)))
      else if(law.eq.1998) then
        twocrd = .0217*min(14010.0d0,min(data(85),data(86)))
      else if(law.eq.1999) then
        twocrd = .025*min(14000.0d0,min(data(85),data(86)))
      else if(law.eq.2000) then
        twocrd = .0275*min(16000.0d0,min(data(85),data(86)))
      else if(law.ge.2001) then
        twocrd = .03*min(16000.0d0,min(data(85),data(86)))
      endif
      credit = credit + twocrd
      if(law.eq.1986) statax = max(0.0d0,statax-twocrd)
c alternative minimum tax
      amt = max(0.0d0,amt - statax)
      statax = statax+amt
      if(law.ge.1987)statax =max(0.0d0,statax-twocrd)
c IRA, other retirement plans, MSA's penalties
      iratax=0.
      if(law.ge.1984) iratax = .33*data(42)
      statax = statax+iratax
c  filing requirements Who must file?
c     if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then
c       if(hy.lt.(requ(law,1) + requ(law,3)*data(9)))statax=0.
c       return
c     else
c       if(hy.lt.(requ(law,2) + requ(law,3)*data(9)))statax=0.
c       return
c     endif

c     Refundable Credits
c  9.  Wisconsin Homestead Credit
      pcred=0.
      tablea = 0.
      if(law.eq.1977.or.law.eq.1978) then
       if(data(159).le.9300.0d0) then
c for year 1977,1978
        ptax = min(800.0d0,data(51) + data(160)/4)
        if(data(159).gt.4000)tablea = (data(159)-4000)*.15
        tableb = max(0.0d0,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.15) then
           pcred = tableb*.667
        else
           pcred = tableb *0.8
        endif
       endif
      else if(law.ge.1979.and.law.le.1982) then
       if(data(159).le.14000.0d0) then
c for year 1979-1982
        ptax = min(1000.0d0,data(51) + data(160)/4)
        if(data(159).gt.5000.) tablea = (data(159)-5000)*.111
        tableb = max(0.0d0,ptax - tablea)
        if(tableb.eq.0.) then
           pcred = 0.
        elseif(tableb.gt.0.and.tableb.le.15) then
           pcred = tableb*.667
        else
           pcred = tableb *0.8
        endif
       endif
      else if(law.eq.1983.and.data(159).le.15500.0d0) then
c for year 1983
        ptax = min(1100.0d0,data(51) + data(160)/5)
        if(data(159).gt.7000) tablea = (data(159)-7000)*.1294
        tableb = max(0.0d0,ptax - tablea)
        if(tableb.eq.0.0d0) then
           pcred = 0.
        elseif(tableb.gt.0..and.tableb.le.10.) then
           pcred = tableb*1.1
        else
           pcred = tableb *0.8
        endif
      elseif(law.ge.1984.and.law.le.1988.and.data(159).le.16500.0d0)then
c for years 1984-1988
        ptax = min(1200.0d0,data(51) + data(160)/4)
        if(data(159).gt.7400.) tablea = (data(159)-7400)*.13167
        tableb = max(0.0d0,ptax - tablea)
        if(tableb.eq.0.0d0) then
           pcred = 0.
        elseif(tableb.gt.0..and.tableb.le.10.0d0) then
           pcred = tableb*1.1
        else
           pcred = tableb *0.8
        endif
      else if(law.ge.1989.and.law.le.1990) then
c for year 1989-1990
        hymod = max(0.0d0,data(159) - 250*data(8))
        if(hymod.le.18000.0d0) then
          ptax = min(1350.0d0,data(51) + data(160)/4)
          if(hymod.gt.8000.) tablea = (hy-8000.)*.135
          tableb = max(0.0d0,ptax - tablea)
          if(tableb.eq.0.0d0) then
             pcred = 0.
          elseif(tableb.gt.0..and.tableb.le.10.0d0) then
             pcred = tableb*1.1
          else
             pcred = tableb *0.8
          endif
        endif
      else if(law.ge.1991) then
c for years 1991+
        hymod = max(0.0d0,data(159) - 250.*data(8))
        if((law.le.1998.and.hymod.le.19154.0d0).or.
     &     (law.eq.1999.and.hymod.le.20290.0d0).or.
     &     (law.ge.2000.and.hymod.le.24500.0d0)) then
          ptax = min(1450.0d0,data(51) + data(160)/4)
          if(law.le.1998) tablea = max(0.0d0,hymod-8000.)*.13
          if(law.eq.1999) tablea = max(0.0d0,hymod-8000.)*.1177
          if(law.eq.2000) tablea = max(0.0d0,hymod-8000.)*.0877
          if(law.eq.2001) tablea = max(0.0d0,hymod-8000.)*.08855
          if(law.eq.2002) tablea = max(0.0d0,hymod-8000.)*.08565
          if(law.ge.2003) tablea = max(0.0d0,hymod-8000.)*.08788
          tableb = max(0.0d0,ptax - tablea)
          if(tableb.eq.0.0d0) then
            pcred = 0.
          elseif(tableb.gt.0.0d0.and.tableb.le.10.0d0) then
            pcred = tableb*1.1
          else
            pcred = tableb *0.8
          endif
        endif
      endif
      credit = credit + pcred
      statax = statax - pcred
c EIC becomes refundable in 1989 onward
      if(law.ge.1989) statax = statax-earncr
      return
      end
c
      double precision function witab(tab,tab2,m,n,y,ndx,depadd)
      implicit double precision(a-h,o-z)
      dimension tab2(2,n), tab(m,n)
      do 20 i=1,n
         tab2(1,i)=tab(1,i)
20    continue
      plus=max(0,ndx-m)
      if(ndx.le.m) then
          do 22 i=1,n
            tab2(2,i)=tab(ndx,i)
22        continue
      elseif(ndx.gt.m) then
          do 24 i=1,n
              tab2(2,i)=tab(m,i)
24        continue
       endif
       do 30 j=1,n
         num=j
         if(y.le.tab2(1,j)) go to 40
         witab=0.
30     continue
40     witab=tab2(2,num)+(plus*depadd)
       return
       end
