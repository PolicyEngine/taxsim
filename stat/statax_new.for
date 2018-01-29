c
c  main subroutine statax
c
      subroutine statax(data,lawyr,comnew)
      implicit double precision (A-H,O-Z)
      parameter(lastat=2016)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,earncr,credit,rt
      common /xndxac/ xndxa(1981:2023)
      dimension data(255),comnew(255)
      dimension ds(255),coms(255)
c DO NOT FORGET TO UPDATE parameter(lastat=2016) EVERY YEAR
      agi=0.
      exemp =0.
      stded =0.
      xitded=0.
      taxinc=0.
      pcred =0.
      chcr  =0.
      earncr=0.
      credit=0.
      stax=0.
      rt=0.
      hy=data(159)
      rent=data(160)
      comnew(74)=0.
      id=abs(data(6))
      if(id.lt.1.or.id.gt.51) then
91234  write(0,*) 'State ID must be in range [0..51]'
       return
      endif

      if(lawyr.lt.1977) then
91235  write(0,*) 'State Tax Calculator available for years 1977+'
       return
      endif

      flate = 1.
      law = lawyr
      if(extnd(21).gt.0) law = extnd(21)
      if(law.gt.lastat) then
        flate = xndxa(law)/xndxa(lastat)
	law = lastat
      endif


      do 100 i=1,255
         ds(i) = data(i)
100	 coms(i) = comnew(i)

      do 200 i=11,99
         ds(i) = data(i)/flate
         ds(i+100) = data(i+100)/flate
200   continue
      do 300 i=1,98
         if(i.ne.26.and.i.ne.65.and.i.ne.72.and.i.ne.73)
     &   coms(i) = comnew(i)/flate
300   continue


      go to (1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,
     @  21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,
     @  41,42,43,44,45,46,47,48,49,50,51),id
    1 continue
      call altax(ds,coms,stax,law)
      go to 80
    2 continue
      call aktax(ds,coms,stax,law)
      go to 80
    3 continue
      call aztax(ds,coms,stax,law)
      go to 80
    4 continue
      call artax(ds,coms,stax,law)
      go to 80
    5 continue
      call catax(ds,coms,stax,law)
      go to 80
    6 continue
      call cotax(ds,coms,stax,law)
      go to 80
    7 continue
      call cttax(ds,coms,stax,law)
      go to 80
    8 continue
      call detax(ds,coms,stax,law)
      go to 80
    9 continue
      call dctax(ds,coms,stax,law)
      go to 80
   10 continue
      go to 80
   11 continue
      call gatax(ds,coms,stax,law)
      go to 80
   12 continue
      call hitax(ds,coms,stax,law)
      go to 80
   13 continue
      call idtax(ds,coms,stax,law)
      go to 80
   14 continue
      call iltax(ds,coms,stax,law)
      go to 80
   15 continue
      call intax(ds,coms,stax,law)
      go to 80
   16 continue
      call iatax(ds,coms,stax,law)
      go to 80
   17 continue
      call kstax(ds,coms,stax,law)
      go to 80
   18 continue
      call kytax(ds,coms,stax,law)
      go to 80
   19 continue
      call latax(ds,coms,stax,law)
      go to 80
   20 continue
      call metax(ds,coms,stax,law)
      go to 80
   21 continue
      call mdtax(ds,coms,stax,law)
      go to 80
   22 continue
      call matax(ds,coms,stax,law)
      go to 80
   23 continue
      call mitax(ds,coms,stax,law)
      go to 80
   24 continue
      call mntax(ds,coms,stax,law)
      go to 80
   25 continue
      call mstax(ds,coms,stax,law)
      go to 80
   26 continue
      call motax(ds,coms,stax,law)
      go to 80
   27 continue
      call mttax(ds,coms,stax,law)
      go to 80
   28 continue
      call netax(ds,coms,stax,law)
      go to 80
   29 continue
      goto 80
   30 continue
      call nhtax(ds,coms,stax,law)
      go to 80
   31 continue
      call njtax(ds,coms,stax,law)
      go to 80
   32 continue
      call nmtax(ds,coms,stax,law)
      go to 80
   33 continue
      call nytax(ds,coms,stax,law)
      go to 80
   34 continue
      call nctax(ds,coms,stax,law)
      go to 80
   35 continue
      call ndtax(ds,coms,stax,law)
      go to 80
   36 continue
      call ohtax(ds,coms,stax,law)
      go to 80
   37 continue
      call oktax(ds,coms,stax,law)
      go to 80
   38 continue
      call ortax(ds,coms,stax,law)
      go to 80
   39 continue
      call patax(ds,coms,stax,law)
      go to 80
   40 continue
      call ritax(ds,coms,stax,law)
      go to 80
   41 continue
      call sctax(ds,coms,stax,law)
      go to 80
   42 continue
      goto 80
   43 continue
      call tntax(ds,coms,stax,law)
      goto 80
   44 continue
      go to 80
   45 continue
      call uttax(ds,coms,stax,law)
      go to 80
   46 continue
      call vttax(ds,coms,stax,law)
      go to 80
   47 continue
      call vatax(ds,coms,stax,law)
      go to 80
   48 continue
      goto 80
   49 continue
      call wvtax(ds,coms,stax,law)
      go to 80
   50 continue
      call witax(ds,coms,stax,law)
      go to 80
   51 continue
   80 continue
      comnew(74) = stax*flate 
      return
      end
