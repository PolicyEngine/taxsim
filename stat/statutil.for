c  Subroutines from Statutil
c
c
      double precision function socsec(data,law)
      implicit double precision (A-H,O-Z)
      dimension data(255),rate(1977:2013),ceil(1977:2013)
      data rate
     *      /      .0585,.0605,.0613,.0613,
     *       .0665,.0670,.0670,.0700,.0705,
     *       .0715,.0715,.0751,.0751,21*.0765,
     *       .0565, 2*.0765/
      data ceil
     *     /        16500., 17700., 22900., 25900.,
     *      29700., 32400., 35700., 37800., 39600.,
     *      42000., 43800., 45000., 48000., 51300.,
     *      53400., 55500., 57600., 60600., 61200.,
     *      62700., 65400., 68400., 72600., 76200.,
     *      80400., 84900., 87000., 87900., 90000.,
     *      94200., 97000.,102000.,106800.,106800.,
     *     106800.,115800.,115800./
      mst = data(2) 
      if(mst.eq.2) then
         fica =  (min(data(85),ceil(law))+min(data(86),ceil(law)))*
     &              rate(law)
      else
         fica = min(data(11),ceil(law))*rate(law)
      endif
      socsec =  fica + data(43)+data(44)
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
      integer d2,d209
      d209 = data(209)
      d2 = data2
c negative data2 is signal that separate filing is allowed.
      h=0.
c     ntab=25
      call look2(table,y,ntab,n,statax,aif,dabs(data2),rt,data)
      if(d2.eq.-2) then
         yh= max(data(85),data(86))+(y-data(11))/2.
         yw=y-yh
         h=2
         call look2(table,yw,ntab,n,taxw,aif,1.0d0,rt,data)
	 h=1
         call look2(table,yh,ntab,n,taxh,aif,1.0d0,rt,data)
	 if(taxw+taxh.gt.statax.and.d209.eq.2)
     & write(0,*) 'should not file jointly',data(6),data(100),data(101)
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
      integer d2
      d2 = data2

c This line is in here to avoid unused variable errors
c      if(d2.eq.543)write(0,*) n,'unused var'

      ajnt=1.
      if(d2.eq.2.or.d2.eq.5)ajnt=2
      y1=max(y/aif/ajnt,0.0d0)
      statax=0.
      rt=0.
      yleft=y1
      rate=table(2,1)/100.
      if(y1.lt.table(1,1)) goto 99
      statax=table(1,1)*table(2,1)/100.
      do 10 i=2,ntab
       if(table(1,i).lt.table(1,i-1).or.table(2,i).lt..1) then
        if(table(2,i).gt.0)
     &  write(0,2)table(1,i),table(1,i-1),table(2,i),
     &  data(101),data(6),data(100)
       endif
       yleft=y1-table(1,i-1)
       rate=table(2,i)/100.
           if(y1.lt.table(1,i)) goto 99
           statax=statax+(table(1,i)-table(1,i-1))*rate
c1     format(1x,8f8.2)
2     format(' error in look2:',3f8.2,f6.0,f4.0,f12.0)
10    continue
      yleft=y1-table(1,ntab)
99    continue
      statax=aif*ajnt*(yleft*rate+statax)
c     calculating marginal tax rate
      rt=rate
c      if(ct.eq.1) then
c        write(0,*)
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
      mst = data(2)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)iramax = iramax/2.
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
c3     format(' error in divexc, year:',i5,'divs:',f8.0,'int:',f8.0,
c     + 'divs net of exc (from fed prg):',f8.0)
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
      integer sign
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
      if(data(51).lt.1.or.data(160).gt.0.) renter=1.
      return
      end
