      program fedtest
      implicit double precision (A-H,O-Z)
      dimension data(255)
      common/newshr/comnew(255)
      common/year/k,db,id,eps,law
      common /ndpb/ jgtrra,ndp2,ndp3,nders
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      data nrec/0/,krec/0/
      open(10,file='fedtest.out')
      open(11,file='d:\small\small95.asc')
      lastyear=0
      nders = 1
5     continue
        call getrec(data,nfile,*99)
        do 11 i=1,255
11      comnew(i)=0.
        data(96)=-1
        agi=data(15)
        nrec=nrec+1
        if(data(100).eq.0) then
             write(*,*) 'zero weight record skipped'
             goto 5
        endif
        if(data(103).gt.lastyear) then
           write(*,*) data(103),nrec,' records read.'
           lastyear=data(103)
        endif
        if(data(96).eq.0.) then
c         write(*,*) 'bad data96 ',data(103),data(100)
          data(96)=-1.
        endif
        law = 2010
        call nlaw(data,law)
        c5210 = comnew(52)
        law = 2011
        call nlaw(data,law)
        c5211 = comnew(52)
        diff = abs(c5211-c5210)
        if(diff.gt.100) then
              krec = krec + 1
              write(10,*) 'data100 diff',data(100),diff
              data(101) = law
              write(10,2) (data(j),j=1,120)
              write(10,4) (comnew(j),j=1,110)
              law = 2010
              data(101) = law
              call nlaw(data,law)
              write(10,2) (data(j),j=1,120)
              write(10,4) (comnew(j),j=1,110)
              if(krec.gt.5) goto 99
        endif
      go to 5
99    continue
      write(*,*) 'normal eof at ', data(103),data(100),'k=',krec
2     format(12(10f10.0/)///)
4     format(11(10f10.0/)/ )
      stop
      end
      subroutine getrec(data,nfile,*)
      implicit double precision (A-H,O-Z)
      dimension data(255)
      save krec
      data krec/0/
      do 10 i=1,255
         data(i)=0.
10    continue
1     continue
      read(11,*,end=99) i,x
      if(i.le.0) goto 4
      if(i-254) 2,3,4
2     data(i)=x
      if(abs(data(i)).gt.9999999999.) then
          write(11,*) data
          stop 100
      endif
      goto 1
3     nfile=x
      krec=krec+1
c     if(mod(krec,500).eq.0) write(*,*) krec
      return
4     write(11,*)krec,'i out of range',i,x
99    return 1
      end
c$include fed02f.for
