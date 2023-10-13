      program stateless
c v(8) randomizes order of testing of law year.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical filler(fillersize)
      integer v(8)
      character*10 date,time,zone
      common/newshr/c
      common/calc/x(18)
      data nrec/0/,break/0/

      call date_and_time(date,time,zone,v)
      iskip=v(8)
      filler(1)=.true.
1     continue
      call getrec(d,nfile,*99)
      nrec=nrec+1
      if(nrec.lt.iskip) goto 1
      call date_and_time(date,time,zone,v)
      jskip=rand(v(8))*1000
      do j=1,63
        law=mod(j+jskip,63)+1960
        call nlaw(d,law)
        fed1=c(1)
        i2=0
        if(law.ge.1977) i2=51
        do ii=0,i2
           d(6)=mod(ii+jskip,51)
           if(law.ge.1977) call statax(d,law,c)
           call nlaw(d,law)
           fed2=c(1)
           if(abs(fed1-fed2).gt.2.d0) then
              write(*,'(21(10f10.0/))') (d(i),i=1,210)
              write(*,'(////)')
              write(*,'(21(10f10.0/))') (c(i),i=1,210)
              stop
           endif
        enddo
      enddo
      goto 1
99    continue
      write(*,*) 'nrec',nrec
      stop
      end    
