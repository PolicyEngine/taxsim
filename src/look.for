      subroutine look(table,y,ntab,n,statax,aif,data2,rt,data)
c subroutine look looks up y in table and returns statax
      implicit double precision (A-H,O-Z)
      common/times/z,p,txrate,h
      common/mrhc/mrh
      dimension table(2,ntab),data(255)
      integer d2,d209
      d209 = int(data(209))
      d2 = int(data2)
c negative data2 is signal that separate filing is allowed.
      h=0.
      call look2(table,y,ntab,n,statax,aif,dabs(data2),rt,data)
      if(d2.eq.-2) then
         yh= max(data(85),data(86))+(y-data(11))/2.
         yw=y-yh
         h=2
         call look2(table,yw,ntab,n,taxw,aif,1.0d0,rt,data)
         h=1
         call look2(table,yh,ntab,n,taxh,aif,1.0d0,rt,data)
         if(taxw+taxh.gt.statax.and.d209.eq.2) then
           continue
         endif
         statax=min(statax,taxw+taxh)
      endif
      return
      end

      subroutine look2(table,y,ntab,n,statax,aif,data2,rt,data)
      implicit double precision (A-H,O-Z)
c aif=annual inflation factor if indexed,otherwise 1.
      common/times/z,p,txrate,h
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c data2=marital status if joint filing is allowed,otherwise 0.
      dimension table(2,ntab),data(255)
      integer d2
      d2 = int(data2)
c This line is in here to avoid unused variable errors
      if(table(1,ntab).lt.300000) then 
        write(0,*)'TAXSIM:in look2 bad table array'
        write(0,*) ntab,sngl(table)
        write(0,*) 'mstat:',data(2)
        write(0,*) 'state:',data(6)
        write(0,*) 'taxsimid',data(100)
        call backtrace
        stop 201
      endif
      ajnt=1.
      if(d2.eq.2.or.d2.eq.5)ajnt=2
      y1=max(y/ajnt,0.0d0)
      if(int(extnd(30)).eq.201)
     & write(*,*)'u1',int(y1),int(y),sngl(aif)
      statax=0.
      rt=0.
      yleft=y1
      rate=table(2,1)/100.
      if(y1.lt.aif*table(1,1)) then 
         ii=1
         goto 99
      endif
      statax=aif*table(1,1)*table(2,1)/100.
      if(int(extnd(30)).eq.201) then
         write(*,*)'u2',1,int(statax),int(statax)
     &   , 0,0,int(aif*table(1,1))
     &   , sngl(rate)
      endif
      do 10 i=2,ntab
        ii=i
        if(table(1,i).lt.table(1,i-1)
     & .or.table(2,i).ge.1d9.or.table(2,i).lt..1) then
          if(table(2,i).gt.0) then
            d101 = data(101)
            d100 = data(100)
            write(*,*) 'TAXSIM:in look2',
     & table(1,i),table(1,i-1),table(2,i),d101,data(6),d100
          endif
        endif
        yleft=y1-aif*table(1,i-1)
        rate=table(2,i)/100.
        if(y1.lt.aif*table(1,i)) goto 99
        taxinb=(table(1,i)-table(1,i-1))*rate*aif
        statax=statax+taxinb
        if(int(extnd(30)).eq.201) then
           write(*,*)'u3',ii,int(statax),int(taxinb),
     &     int(aif*(table(1,i)-table(1,i-1))),
     &     int(aif*table(1,i-1)),int(aif*table(1,i)),sngl(rate)
        endif
10    continue
      yleft=y1-aif*table(1,ntab)
99    continue
      taxinb=yleft*rate
      statax=(taxinb+statax)*ajnt
      if(int(extnd(30)).eq.201) then
        write(*,*)'u4',ii,int(statax),int(taxinb),
     &     int(table(1,max(1,ii-1))),
     &     int(y1),
     &     int(aif*table(1,max(1,ii-1))),
     &     int(aif*y1),sngl(rate)
         write(*,*)'u5',99,int(statax),sngl(aif),int(ajnt)
         write(*,100)'u7',int(y1),'*',sngl(rate),"-",int(statax),
     & '=',int(y1*rate-statax)
      endif
c     calculating marginal tax rate
      rt=rate
100   format(a2,1x,i8,a1,f4.2,a1,i7,a1,i6)
      return
      end
