      program webcalc32
compilation date compdate
      implicit double precision(a-h,o-z)
      parameter(nx=38,listmax=50)
      dimension data(255),x(nx),z(0:listmax)
      character*64 fname,mname
      character*256 arg
      common/state/t(12)
      common /dindiv/ data
      common/calc/s(12)
      common/comold/d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/nrecc/nrec
      common/ciu/iu
      common/newshr/comnew(255)
      common/xcom/x
      character*8 date
      character*3 inp
      character*10 time,zone
      character*1024 line
      character*56 lab1
      character*144 lab2
      integer values(8),sgn
      integer ivopt(9)
      data ivopt/0,13,15,51,52,56,56,79,89/
      data fname,arg,date/3*' '/
      data mname/"/tmp/webcalc.dat"/
      integer list(listmax),nuse
      data list/listmax*-9/
      logical cgi,last,isfirst
      data last/.false./,isfirst/.true./
      data lab1    
     & /'taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar'/
      data lab2/',v10,v11,v12,v13,v14,v15,v16,v17,v18,v19,v20,v21,v22,v2 
     &3,v24,v25,v26,v27,v28,v29,v30,v31,v32,v33,v34,v35,v36,v37,v38,v39,
     &v40,v41,v42,v43,v44,v45'/
      character*16 vars(2,nx)
       data vars/
     &  "taxsimid" ,"P", "year"     ,"P", "state"   ,"P","mstat"   ,"P",
     5  "page"     ,"P", "sage"     ,"P", "depx"    ,"P","dep13"   ,"P",
     9  "dep17"    ,"P", "dep18"    ,"P", "pwages"  ," ","swages"  ," ",   
     3  "dividends","P", "intrec"   ," ", "stcg"    ," ","ltcg"    ," ", 
     7  "otherprop"," ", "nonprop"  ," ", "pensions","P","gssi"    ,"P",
     1  "ui"       ,"P", "transfers","P", "rentpaid","P","proptax" ,"P", 
     5  "otheritem","P", "childcare","P", "mortgage","P","scorp"   ," ",
     9  "pbusinc"  ," ", "pprofinc" ," ", "sbusinc" ," ","sprofinc"," ",
     3  "idtl"     ,"P", "mtr"      ,"P", "pui"     ,"P","sui"     ,"P",
     7  "dep6"     ,"P", "dep19"    ,"P"/
      iu = 0
      do 700 i=0,100
         extnd(i) = 0.
700   continue
      call getarg(1,arg)
      if(index(arg,'-v').gt.0) then
         write(*,*) 'Compiled on compdate'
         stop
      endif
      call getarg(0,arg)
      if(index(arg,'txm'         ).gt.0) inp = 'tax'
      if(index(arg,'taxsim32.exe').gt.0) inp = 'tax'
      if(index(arg,'taxsim32'    ).gt.0) inp = 'tax'
      if(index(arg,'taxsim'      ).gt.0) inp = 'tax'
      if(index(arg,'bsdtax'      ).gt.0) inp = 'tax'
      if(index(arg,'page'        ).gt.0) inp = 'pag'
      if(index(arg,'webfile'     ).gt.0) inp = 'fil'
      if(index(arg,'stream'      ).gt.0) inp = 'str'
      if(inp.eq.'fil'.or.inp.eq.'pag') then 
         write(*,'("Content-type: text/plain"//)')
         iu = 6 
      endif
      if(inp.eq.'str') iu = 6
      if(inp.eq.'tax') iu = 6
      nrec = 0
comment      call date_and_time(date,time,zone,values)                           
c ommentssh      open(unit=7,file='/dev/console')
commentssh      iu=6
commentssh      inp='tax'
      do 40 i=1,255
        d(i) =0.d0
        data(i) = 0.d0
        comnew(i) = 0.d0
40    continue 
      data(3) = 1.d0
      data(96) = -1.d0
      fname = ' '
      mtr = 85
      idtl = 0
      ssaind = 0.d0
      maxlist = 500
      call firstline(line,list,listmax,nuse,inp,nx,vars)
c       write(0,*) 'list,listmax,nuse:',list,listmax,nuse
      do 5 i=1,5      
        call getarg(i,arg)
        if(arg.eq.'full')   then 
          idtl=2
        elseif(arg.eq.'detail') then
          idtl=5
        elseif(arg.eq.'other')  then
          mtr=17
        elseif(arg.eq.'wage')   then 
          mtr = 11
        elseif(arg.eq.'taxpayer') then
          mtr=85
        elseif(arg.eq.'spouse') then 
          mtr=86
        elseif(arg.eq.'long')   then 
          mtr = 70
        elseif(arg.eq.'mortgage') then
          mtr = 56
        elseif(arg.eq.'bother') then
          mtr=0
        elseif(arg.eq.'plan') then
          call getarg(i+1,arg)
          read(arg,*) iext1
          call getarg(i+2,arg)
          read(arg,*) iext2
          extnd(iext1) = iext2
          write(iu,*) 'Plan',iext1,iext2
        else
          if(i.ge.1.and.arg(1:1).gt.'@') then
            fname = arg
          endif
        endif
5     continue
c      if(date(1:6).gt.'202012') then
c         write(iu,*) 'This taxsim binary is out of date.'
c         write(iu,*) 'A more recent version should be available from ',
c     &  'feenberg@nber.org'
cc         stop   0611
c      endif  
      do 55 i=1,60
         mname(i:i) = fname(i:i)
         if(mname(i:i).eq.' '.or.mname(i:i).eq.'.') then
            mname(i:i+4) = '.msg'
            goto 56
      endif
55    continue
56    continue
      if(fname.ne.' ') then 
c        open(5,file=fname,status='old')                                   
c        open(0,file=mname,status='unknown')                               
      endif
      do i=1,listmax
        z(i) = 0.d0
      enddo
1     continue
      if(inp.eq.'pag') then
      elseif(inp.eq.'str') then
        do i=1,nx
           x(i) = 0.d0
        enddo
        read(*,*,end=999,err=998) (z(i),i=1,nuse)
        do i=1,nuse
           x(list(i)) = z(i)
        enddo
      else
        read(*,'(a)',end=999,err=992) line
        if(line(1:2).eq.'--') goto 999
        if(line(1:3).eq.'eod') goto 999
        if(data(100).eq.-4) write(*,*) "line=",line
        read(line,*,end=998,err=993) (x(list(i)),i=1,nuse) 
      endif
      if(x(1).lt.0)then 
        write(iu,*) (int(x(i)),i=1,nx)
      endif
      nrec=nrec+1
      if(x(22).eq.1.d0) extnd(56)=1.
      data(100) = x(1)
      data(70) = 0.d0
      data(101) = x(2)
      lawyr = data(101)
      data(103) = x(2)
      data(3) = 1.d0
      data(7) = 1.d0
      data(8) = x(7)
      data(105) = 0.
      if(x(4).eq.1) then
        if(x(7).eq.0) then 
           data(2) = 1.d0
        else
           data(2) = 4.d0
        endif
      elseif(x(4).eq.2) then 
         data(2) = 2.d0
         data(7) = 2.d0
      elseif(x(4).eq.33) then
         data(2) = 1.d0
      elseif(x(4).eq.66.or.x(4).eq.6) then 
         data(2) = 6.d0
         data(3) = 2.d0
      elseif(x(4).eq.8) then
         data(2) = 1.d0
         data(7) = 0.d0
         data(105) = 1.d0
      elseif(x(4).eq.0) then
         data(2) = 0.
      elseif(x(4).eq.5) then 
         data(2) = 5.
      else
         write(iu,*) 'Bad mstat',x(4),"x=",x
         stop 4
      endif
      data(9) = 0.
      if(x(5).ge.65) data(9) = 1.d0
      if(x(6).ge.65) data(9) = data(9) + 1.d0
      data(205) = max(x(5),x(6))
      data(206) = min(x(5),x(6))
      data(17) = 0.d0
      if(x(11).ge.0) then 
         data(85) = x(11)
      else
         data(17) = x(11)
         data(85) = 0.d0
      endif
      if(x(12).ge.0) then 
         data(86) = x(12)
      else
         data(17) = data(17) + x(12)
         data(86) = 0.d0
      endif
      data(11)  = data(85) + data(86)
      data(12) = 0.d0
      data(24) = 0.d0
      data(200) = 1.d0
      data(201) = 0.d0
      if(data(11).ne.0) then 
        data(201)=data(86)/data(11)
        data(200) = x(7)/data(11)
      endif
      data(12)  = x(13) + .001d0
      data(176) = data(12)
      data(14)  = x(14)
      data(68)  = x(15)
      data(70)  = x(16)
      data(79)  = x(17)
      data(30)  = -x(18) 
      data(20)  = x(19)
      data(91)  = x(20)
      data(180) = x(36)
      data(82) = max(x(21),x(35)+x(36))
      if(x(1).lt.0) write(*,*) x,"x",data(82),data(180)
      data(41)  = x(22)
      data(160) = x(23)
      data(51)  = x(24)
      data(54)  = x(25)
      data(64)  = x(26)
      data(56)  = x(27)
      lawyr     = x(2)
      data(207) = x(8)
      data(208) = x(9)
      data(203) = x(10)
      data(209) = data(8) - data(203)
      data(213) = x(28)
      data(211) = x(29)
      data(212) = x(30)
      data(214) = x(31)
      data(215) = x(32)
      data(210) = x(37)
      if(extnd(89).gt.0) then 
        data(6) = 0.d0
        data(211) = x(3)
        data(212) = x(23)
        data(160) = 0.d0
        data(79)  = x(17) + data(211) + data(212)
      endif
      idtl = x(33)
      if(idtl.ge.10) then
        last=.true.
        idtl=idtl-10
      endif
      if(isfirst.and.idtl.eq.0) write(*,"( a56)") lab1
      if(isfirst.and.idtl.eq.2) write(*,"(a200)") lab1//lab2
      isfirst=.false.
      if(x(34).ne.0) mtr = x(34)
      if(x(1).eq.-1) write(*,*) "x34 ",x(34),mtr
      data(159) = data(11) + data(12)  + data(19)  + data(20)
     &          + data(93) + data(82)  + data(91)  + data(41)
     &          + data(14) + data(211) + data(213) + data(214)
     &          + data(215)
     &          + data(79) + max(data(68)+data(70),0.d0)
      call check(idtl,mtr,x,nx,data,vars)
c FICA tax and rate
      call sstax(data,lawyr)
      fica =  comnew(75)
      if(data(2).eq.0) fica = 0.d0
      if(mtr.eq.85) then
         ficar = comnew(148)
      elseif(mtr.eq.86) then
         ficar = comnew(149)
      elseif(mtr.eq.11) then
         ficar = comnew(150)
      else
         ficar = 0.
      endif
      ficar = ficar*100
c -1 is a special state code meaning do all states
      if(x(3).eq.-1) then
         is=1
         if=51
      elseif(x(3).eq.-3.d0) then
         is=1
         if=10
      else
         is=x(3)
         if=is
      endif
      
      diff = .01d0
      if(extnd(52).ne.0d0) diff=extnd(52)
      datamtr = data(mtr)
      if(x(1).eq.-1) write(*,*) 'datamtr,mtr ',datamtr,mtr
      data85 = data(85)
      data86 = data(86)
      data159 = data(159)
      data11 = data(11)
      data(93) = 1.d0
      if(x(1).lt.0)write(*,*)'is,if',is,if
      do 30 istate=is,if
         data(mtr) = datamtr
         data(11) = data85 + data86
         data(85) = data85
         data(86) = data86      
         data(159) = data159
         data(6) = istate
         call tcalc (data,lawyr)
         if(idtl.eq.11)
     &    write(*,*)"st=",(int(s(i)),i=1,12) 
         if(idtl.eq.9)write(90,10)(data(i),i=1,210),
     &       (comnew(i),i=1,180)
10    format(21(10f12.2/)///18(10f12.2/)///)

         do 110 i=1,255
            d(i) = comnew(i)
110      continue
         if(data(100).le.-1) then
            write(iu,*) ' comnew='
            write(iu,'(21(10f9.2/)//)') (d(i),i=1,210)
            write(iu,'(6f10.2)') s
         endif
         s(1) = data159
         do 120 i=1,12
            t(i) = s(i)
120      continue
         fold = comnew(1)
         agiold = comnew(2)
         sold = comnew(74)
         if(extnd(89).gt.0) sold=comnew(181)
c         if(data(100).eq.-1)write(iu,*)'fold ',fold,sold,agiold
1300     format(16(10f10.2/)//(16(10f10.2/)//))
         frate = 0.
         srate = 0.
         do 39 sgn=1,-1,-2
           if(mtr .ne.0) then 
              if(idtl.eq.5) then
                fdiff = sgn*1.d0
              else
                fdiff = sgn*diff
              endif
            data(mtr) = datamtr + fdiff
            if(mtr.lt.47.or.mtr.gt.63)data(159) = data159 + fdiff
            if(mtr.eq.11) then
               if(data11.ne.0) then
                  data(85) = data85 + fdiff*(data85/data11)
                  data(86) = data86 + fdiff*(data86/data11)
               else
                  data(85) = fdiff/2.d0
                  data(86) = fdiff/2.d0
               endif
            endif
            data(11) = data(85) + data(86)
            call tcalc(data,lawyr)
            s(1) = data(159)
            fnew  = comnew(1)
            snew  = comnew(74)
            frate =100.d0*(fnew - fold)/fdiff
            srate =100.d0*(snew - sold)/fdiff
            ftan  = comnew(72)
            if(abs(frate).lt.100.and.abs(srate).lt.25) goto 91 
         endif
39    continue
91    continue
      srate = twn(srate,-99.d0,999.d0)
      frate = twn(frate,-99.d0,999.d0)
      call out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data)
      data(mtr) = datamtr
30    continue
      if(inp.eq.'pag') goto 999
      if(last) goto 999
      goto 1
998   continue
      if(nrec.gt.0) then
      write(iu,*) 'TAXSIM:'
      write(iu,*)'TAXSIM: I/O conversion error on input for record ' 
     & ,nrec+1
      if(i.ne.nuse)write(iu,*)'TAXSIM: ',nuse,' items expected '
     & ,'but fewer were found. At or near record ',x(1)
      if(inp.eq."file") then 
        write(iu,*) 'TAXSIM: Possibly file too large for http.'
        write(iu,*) 'TAXSIM: See ',
     &   'http://taxsim.nber.org/taxsim32/nottoolarge.html'
      endif 
      write(iu,*) 'TAXSIM:Last good read was record ',data(100),
     & ' state ', data(6), ' for year ',data(101)
      write(iu,*) (x(ii),ii=1,nuse)
      endif
992   stop 992
993   write(*,*)'TAXSIM:Conversion error at record:',nrec
      write(*,*)'record=','"',trim(line),'"'
      stop 993
999   continue
c ommentssh     write(iu,*) nrec, ' records read'
      if(nrec.eq.0) then 
        write(iu,*) 'TAXSIM: No records read. Communication problem?' 
      endif
      stop
      end

      subroutine check(idtl,mtr,x,nx,data,vars)
      implicit double precision(a-h,o-z)
      dimension x(nx),data(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/ciu/iu
      character*8 mslab(8)
      data mslab/'Single','Joint',' ','HoH',3*' ','Separate'/
      common/nrecc/nrec
      character*16 vars(2,nx)

      if(idtl.eq.5) then
        write(6,*)'NBER TAXSIM Model v32 (compdate) With TCJA'
        write(6,*)'State law coded through 2020'
        write(6,*)'State laws for 2020+ extrapolated from 2020'
         iext1 = x(4)
        if(mtr.eq.85) then
          write(6,*) 'Marginal tax rate wrt taxpayer earnings.'
        elseif(mtr.eq.17) then
          write(6,*) 'Marginal tax rate wrt non-wage income.'
        elseif(mtr.eq.86) then
          write(6,*) 'Marginal tax rate wrt spouse earning.'
        elseif(mtr.eq.70) then
          write(6,*) 'Marginal rate wrt long-term gains.'
        elseif(mtr.eq.56) then
          write(6,*) 'Marginal rate wrt Mortgage Interest Paid.'
        elseif(mtr.eq.56) then
          write(6,*) 'Marginal rate wrt Other deductions.'
        else
          write(6,*) 'Marginal rate not requested.'
        endif
      endif
      ierr=0
c     if(data(166).eq.-1.d0) write(6,*) 'idtl',idtl,x(2),x(3)
      if(idtl.lt.0d0.or.idtl.gt.15.d0) then
         write(iu,*) 'TAXSIM: Debug Flag out of bounds   : ',idtl
         write(iu,*) 'TAXSIM: (should not occur)'
         ierr=1
      endif
      
      if((mtr.lt.11.or.mtr.gt.99).and.mtr.ne.0.d0) then
         write(iu,*) 'TAXSIM: Request for marginal rate on a code'
            ierr=2
      endif
      
      if(int(abs(data(2))).ge.7.or.int(abs(data(2))).eq.5) then 
         write(iu,*) 'TAXSIM: Bad value for mstat',data(2)
         ierr=3
      endif

      if(data(207).gt.data(208)) then
         write(iu,*) 'TAXSIM: More children under 13 than children',
     & ' under 17',data(207),data(208)
         ierr=5
      endif

      if(data(210).gt.data(207)) then
         write(iu,*) 'TAXSIM: More children under 6 than under 13',
     &  data(210),data(207)
        ierr=6
      endif

      if(data(207).gt.data(208)) then
         write(iu,*) 'TAXSIM: More children under 13 than under 17',
     &  data(207),data(208)
        ierr=6
      endif

      if(data(209).gt.data(8)) then
         write(iu,*) 'TAXSIM: More children under 18 than total ',
     & 'dependents',data(209),data(8)
         ierr=7
      endif

      if(data(8).gt.15.or.data(208).gt.15) then
         write(iu,*) 'TAXSIM: More than 15 dependents:',data(8)
         ierr=8
      endif

      if(data(8).ne.int(data(8))) then
         write(iu,*) 'TAXSIM: Must have integer number of dependents:',data(8)
         ierr=9
      endif

      if(x(5).lt.0.or.x(5).gt.114) then
         write(iu,*) 'TAXSIM: Unbelievable primary age:',x(5)
         ierr=10
      endif

      if(x(6).lt.0.or.x(6).gt.114) then
         write(iu,*) 'TAXSIM: Unbelievable spouse age:',x(6)
         ierr=11
      endif

      if(x(3).gt.51.d0.or.x(3).lt.-3.d0) then
         write(iu,*) 'TAXSIM: State code must be within  [-3,51].',x(3)
         write(iu,*) 'TAXSIM: SOI codes are used, not Census codes.'
         ierr=12
      endif

      if(x(3).ne.int(x(3))) then
         write(iu,*) 'TAXSIM: State code must be integer.',x(3)
         ierr=13
      endif

      if(x(2).lt.1960d0.or.x(2).gt.2023d0) then
          write(iu,*) 'TAXSIM: Federal tax calculator available', 
     & ' 1960 - 2023 only.'
          ierr=14
      endif

      if(x(2).ne.int(x(2))) then
          write(iu,*) 'TAXSIM: Tax law year must be integer.',x(2)
          ierr=15
      endif

      if(data(6).ne.0.d0.and.
     &   (x(2).lt.1977)) then
         write(iu,*) 'TAXSIM: State tax calculator available 1977+ only'
         ierr=16
      endif

      if(x(4).ne.2d0) then 
        if(x(12)+abs(x(31))+abs(x(32))+x(36).ne.0d0) then
           write(iu,*) 'TAXSIM: Secondary wage ',x(12)
           write(iu,*) 'TAXSIM: Secondary QBI,SSBI ',x(31),x(32)
           write(iu,*) 'TAXSIM: Secondary UI',x(36)
           write(iu,*) 'TAXSIM: Non-joint return with spousal income'
           write(iu,*) 'TAXSIM: Separate filers report only own income'
           ierr=17
        endif
      endif
      if(x(4).ne.2.d0.and.x(6).gt.0d0) then
         write(iu,*) 'TAXSIM: Non-joint return with non-zero sage'
         write(iu,*) 'TAXSIM: Ages ',x(6)
         ierr=19
      endif
      do 10 i=4,nx
         if(x(i).lt.0.and.vars(2,i).eq."P") then
            ierr=-1
            exit
         endif
10    continue

      if(ierr.eq.-1) then
9     write(iu,*) 'TAXSIM: Disallowed negative value:', x(i)            
      write(iu,*) 'TAXSIM: Item in error            :',i,vars(1,i),x(i)
      endif
      if(ierr.ne.0) then
8     write(iu,*) 'TAXSIM: Record ID                :',x(1)
      write(iu,*) 'TAXSIM: Logical Record Number    :',nrec
      write(iu,*) 'TAXSIM: Law Year                 :',x(2)
      write(iu,*) 'TAXSIM: State id                 :',x(3)
      write(iu,*) 'TAXSIM: Data record, as converted:',
     & (int(x(ii)),ii=1,32)
      write(iu,*) 'TAXSIM: Abandoning processing    :',ierr      
      write(iu,*) 'TAXSIM: Taxsim32 version of      : compdate'
      endif
      if(idtl.eq.5) then 
        write(6,*)
        write(6,*) 'Input Data:                   '
        write(6,3) '    1. Record ID:            ',  x(1)
        write(6,2) '    2. Tax Year:             ',  x(2)
        write(6,2) '    3. State Code:           ',  x(3)
        ms = data(2)
1       format(a31,f11.2,1x,a8)
        write(6,1) '    4. Marital Status:       ',  x(4),mslab(ms)
        write(6,2) '  5 6. Age (Txpyr/Spouse):   ',  x(5),x(6)
        write(6,2) '    7. Dependent Exemptions: ',  x(7)
        write(6,2) ' 8-10. Children <13/17/18:   ',  x(8),x(9),x(10)
        write(6,2) '11-12. Wages (Txpyr/Spouse): ',  x(11),x(12)
        if(x(11).lt.0.or.x(12).lt.0) write(6,*)
     &  '       Negative wages become Schedule C loss:'
        if(extnd(89).gt.0) write(6,*) 'Not including business income'
        write(6,2) '   13. Dividend Income:      ',  x(13)
        write(6,2) '   14. Interest Received:    ',  x(14)
        write(6,2) '   15. Short Term Gains:     ',  x(15)
        write(6,2) '   16. Long Term Gains:      ',  x(16)
        write(6,2) '   17. Other Property:       ',  x(17)
        write(6,2) '   18. Other Non-Property:   ',  x(18)
        write(6,2) '   19. Taxable Pensions:     ',  x(19)
        write(6,2) '   20. Gross Social Security:',  x(20)
        write(6,2) '   21. Tot/Txpy/Spouse UI   :',  x(21),x(35),x(36)
        write(6,2) '   22. Non-taxable Transfers:',  x(22)
        write(6,2) '   23. Rent Paid:            ',  x(23)
        write(6,2) '   24. Property Taxes Paid:  ',  x(24)
        write(6,2) '   25. Other Itemized Deds:  ',  x(25)
        write(6,2) '   26. Child Care Expenses:  ',  x(26)
        write(6,2) '   27. Mortgage Interest:    ',  x(27)
        write(6,2) '   28. S-Corp profits:       ',  x(28)
        write(6,2) '29 31. Txpy/Spous QBI w/o PO:',  x(29),x(31)
        write(6,2) '30 32. Txpy/Spouse SSTB w PO:',  x(30),x(32)
        write(6,*) ' '
      endif
      if(ierr.ne.0) stop 1
      return
2     format(    a31,3f11.2 )
3     format(    a31,2f13.0 )
      end

      subroutine tcalc(data,lawyr)
      implicit double precision(a-h,o-z)
      dimension data(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/newshr/comnew(255)

      if(data(2).eq.0.) return
      if(data(100).lt.0)write(*,*)'extnd51',extnd(51)
c Compulsory itemization
      if(extnd(51).eq.0.or.extnd(51).eq.1) then
        data(4) = -1
        call tcalc2(data,lawyr)
        taxitm = comnew(1) + comnew(74)
      endif

c Compulsory standard deduction
      if(extnd(51).eq.0.or.extnd(51).eq.2) then
        data(4) = -2
        call tcalc2(data,lawyr)

        taxstd = comnew(1) + comnew(74)
      endif

c If itemization is better, use it
      if(extnd(51).eq.0) then
        if(taxitm.lt.taxstd.or.extnd(51).eq.1) then
           data(04) = -1
           call tcalc2(data,lawyr)
        endif
      endif
      if(data(100).lt.0)write(*,*) 'itm,std',taxitm,taxstd
      if(data(100).lt.0)write(*,*) 'd4 c24 ',data(4),comnew(24)
      return
      end

      subroutine tcalc2(data,lawyr)
      implicit double precision(a-h,o-z)
      common/calc/st(12)
      dimension data(255)
      common/newshr/comnew(255)
      common/ciu/iu
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data(50)=0.
      lawst = lawyr + int(extnd(79))
        
100   format(17(10f8.2/)/18(10f8.2/)////)
      do 10 i=1,3
      if(data(100).le.-1) write(iu,*) ' call nlaw iteration ',i
        call nlaw(data,lawyr)
       if(data(100).le.-1) write(iu,*) 'back from nlaw ',comnew(1),
     & comnew(24)
        comnew(74) = 0.
        do 20 ii=1,12
        st(ii) = 0.
20      continue
        if(data(6).ne.0) then 
          call statax(data,lawst,comnew)
         if(data(100).le.-2) write(*,*) 'back from statax',comnew(74)
          data(50)=max(saletx(data,lawst),comnew(74),0.d0)
        endif
        if(data(100).le.-3) then 
          write(iu,*) 'data and comnew after calculation i=',i
          write(iu,1)(data(j),j=1,210),(comnew(j),j=1,180)
          write(iu,'(6f10.2)') st
        endif
10    continue
11    continue
      call sstax(data,lawyr)
      if(data(100).le.-2)write(0,1)(data(i),i=1,210),(comnew(i),i=
     & 1,180)
1     format(21(10f10.2/)///18(10f10.2/)///)
      if(data(100).eq.-19)write(19,*)data
      if(data(100).eq.-19)write(19,*)comnew
      return
      end

      subroutine out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data)
      implicit double precision(a-h,o-z)
      dimension data(255),x(27)
      character*20 states(0:55)
      character*30 x0,x1
      common/ciu/iu
      data states/' ',
     & 'Alabama', 'Alaska', 'Arizona', 'Arkansas', 'California',
     & 'Colorado', 'Connecticut', 'Delaware', 'DC', 'Florida',
     & 'Georgia', 'Hawaii', 'Idaho', 'Illinois', 'Indiana', 'Iowa',
     & 'Kansas', 'Kentucky', 'Louisiana', 'Maine', 'Maryland',
     & 'Massachusetts', 'Michigan', 'Minnesota', 'Mississippi',
     & 'Missouri', 'Montana', 'Nebraska', 'Nevada', 'New Hampshire',
     & 'New Jersey', 'New Mexico', 'New York', 'North Carolina',
     & 'NorthDakota', 'Ohio', 'Oklahoma', 'Oregon', 'Pennsylvania',
     & 'Rhode Island', 'South Carolina', 'South Dakota', 'Tennessee',
     & 'Texas', 'Utah', 'Vermont', 'Virginia', 'Washington',
     & 'West Virginia', 'Wisconsin', 'Wyoming',4*' '/	

      common/newshr/c(255)
      common/calc/s(12)
      common/state/t(12)
      common/comold/d(255)

      if(data(6).ne.0) then
      s(12) = s(12)* 100.
      t(12) = t(12)*100.
      else
      s(12) = 0.
      t(12) = 0.
      endif
      d148=d(148)*100
      d149=d(149)*100
      lawyr = data(101)
      write(x0,'(f20.0)') x(1)
      j=1
      x1=" "
      do i=1,30
         if(x0(i:i).ne.' ') then 
            x1(j:j)=x0(i:i)
            j=j+1
         endif
      enddo
      if(idtl.eq.0) then
      if(data(100).lt.0) then
       write(*,*) 'x1',x1
       write(*,*) 'lawyr',lawyr
       write(*,*) 'd6',int(data(6))
       write(*,*) 'fold',fold
       write(*,*) 'sold',sold
       write(*,*) 'fica',fica
       write(*,*) 'frate',frate
       write(*,*) 'srate',srate
       write(*,*) 'ficar',ficar
      endif
      write(*,202)     trim(x1) ,lawyr,int(data(6)),fold,
     &   sold ,fica ,frate,srate,ficar
      elseif(idtl.eq.2) then
         write(*,200) x1,int(data(101)),int(data(6)),fold,
     &   sold,fica,frate,srate,ficar,
     &   d( 2), d(78), d(79), d( 3) ,d(83),
     &   d(39), d(34), d(24), d(29), d(28),
     &   d(174), d(51), d(81), d(93), d(53), 
     &   d(59), d(69), d(70), d(52), d(75),
     &   (s(i ),i=1,12),d(182),d(173),d(180),d(186)
      elseif(idtl.eq.3) then
         write(*,201)trim(x1),int(data(101)),int(data(6)),
     &   fold,sold,fica,frate,srate,ficar,
     &   d( 2), d(78), d(79), d( 3) ,d(83),
     &   d(39), d(34), d(24), d(29), d(28),
     &   d(174), d(51), d(81), d(93), d(53), 
     &   d(59), d(69), d(70), d(52), d(75),
     &   (s(i ),i=1,12)
        if(data(100).eq.-1) write(iu,*) 'd(1)',d(1)
      elseif(idtl.eq.5) then
        write(*,*)  'Basic Output:               '
        write(*,6) '   1. Record ID:                ',  x1
        write(*,3) '   2. Year:                     ',  int(x(2))
        write(*,5) '   3. State (SOI code):         ',  int(data(6)),
     &  states(min(55,int(data(6))))
        write(*,2) '   4. Federal IIT Liability:    ',  fold
        write(*,2) '   5. State IIT Liability:      ',  sold
        write(*,2) '   6. SS Payroll Tax Liability: ',  fica
        if(mtr.eq.85) then
          write(*,*) 'Marginal Rates wrt  Earner'
        elseif(mtr.eq.86) then
          write(*,*) 'Marginal Rates wrt Secondary Earner'
        elseif(mtr.eq.11) then 
          write(*,*) 'Marginal Rates wrt Weighted Average Earnings'
        elseif(mtr.eq.17) then
          write(*,*) 'Marginal Rates wrt Other Income'
        elseif(mtr.eq.70) then
          write(*,*) 'Marginal Rates wrt Long-term Gains.'
        else
          write(*,*) 'No marginal rates requested'
        endif
        write(*,2) '   7. Federal Marginal Rate:    ',  frate
        write(*,2) '   8. State Marginal Rate:      ',  srate
        if(mtr.eq.11) then
           write(*,2) '   9. Weighted Payroll Tax Rate:',  ficar
        elseif(mtr.eq.85) then
           write(*,2) '   9. Taxpayer SS Rate:         ',  d148
        elseif(mtr.eq.86) then
           write(*,2) '   9. Spouse SS Rate:           ',  d149
        else
           write(*,2) '   9. No SS Tax on Other Income:',  0.
        endif
        write(*,2) ' '
        write(*,*) 'Federal Tax Calculation:              Base        +
     &$1'
        write(*,2) '  10. Federal AGI               ',  d(2),c( 2)
        write(*,2) '  11. UI in AGI 1979+           ',  d(78),c(78)
        write(*,2) '  12. Social Security in AGI 84+',  d(79),c(79)
        write(*,2) '  13. Zero Bracket Amount       ',  d( 3),c( 3)
        write(*,2) '  14. Personal Exemptions       ',  d(83),c(83)
        write(*,2) '  15. Exemption Phaseout 1991+  ',  d(39),c(39)
        write(*,2) '  16. Deduction Phaseout 1991+  ',  d(34),c(34)
        write(*,2) '  17. Deductions allowed        ',  d(24),c(24)
        write(*,2) '      QBI deduction             ',  d(181),c(181)
        write(*,2) '  18. Federal Taxable Income    ',  d(29),c(29)
        write(*,2) '  19. Federal Regular Tax       ',  d(28),c(28)
        if(data(101).eq.2000.)
     &  write(*,21) '      (Excludes 2001 Rate Reduction Credit)'
        if(data(101).eq.2001)
     &  write(*,21) '      (Includes 2001 Rate Reduction Credit)'
        write(*,2) '  20. Exemption Surtax 1988-96  ',  d(174),c(174)
        write(*,2) '  21. General Tax Credit 1975-8 ',  d(51),c(51)
        if(int(data(208)).eq.0) then
        write(*,2) '  22. Child Tax Credit*17/22 98+',  d(81),c(81)
        else
        write(*,2) '  22. Child Tax Credit          ',  d(81),c(81)
        endif
        if(lawyr.eq.2009.or.lawyr.eq.2010) then 
        write(*,2) '      Make Work Pay Crdt 2009-10',  d(94),c(94)
        endif
        write(*,2) '  23  Refundable Part           ',  d(93),c(93)
        write(*,2) '  24. Child Care Credit 1076+   ',  d(53),c(53)
        write(*,2) '  25. Earned Income Credit 1975+',  d(59),c(59)
        write(*,2) '  26. Alternative Min Income:   ',  d(69),c(69)
        write(*,2) '  27. AMT                       ',  d(70),c(70)
        if(lawyr.eq.2006.and.d(86)+c(86).gt.0)
     &  write(*,2) '      Telephone Tax Refund      ',  d(86),c(86)
        write(*,2) '  28. Income Tax Before Credits ',  d(52),c(52)
        write(*,2) '  29. FICA                      ',  d(75),c(75)
        if(data(6).ne.0) then
          write(*,2)
          write(*,*) 'State Tax Calculation:      '
          write(*,2) '  30. Household Income          ',t(1), s(1)
          write(*,2) '  31. Imputed Rent              ',t(2),s(2)
          write(*,2) '  32. AGI                       ',t(3),s(3)
          write(*,2) '  33. Exemptions                ',t(4),s(4)
          write(*,2) '  34. Standard Deduction        ',t(5),s(5)
          write(*,2) '  35. Itemized Deductions       ',t(6),s(6)
          write(*,2) '  36. Taxable Income            ',t(7),s(7)
          write(*,2) '  37. Property Tax Credit       ',t(8),s(8)
          write(*,2) '  38. Child Care Credit         ',t(9),s(9)
          write(*,2) '  39. EIC                       ',t(10),s(10)
          write(*,2) '  40. Total Credits             ',t(11),s(11)
          write(*,2) '  41. Bracket Rate              ',t(12),s(12)
          write(*,2) '      State Tax after Credits   ',d(74),c(74)
        endif
        if(lawyr.gt.2018) write(*,*) 'TCJA 2018+'
          write(*,*) ' '
          write(*,2) '  42. QBI Deduction             ',d(181),c(181)

        if(lawyr.ge.2013) then
          write(*,*) 'Additional Medicare Taxes 2013+' 
          write(*,2) '  43. Net Investment Income Tax ',d(173),c(173)
          write(*,2) '  44. Medicare Tax on Earnings  ',d(180),c(180)
        endif
        if(lawyr.eq.2020) then
          write(*,*) 'CARES act 2020 only '  
          write(*,2) '  45. CARES Recovery Rebates    ',d(186),c(186)
        endif
        write(*,*)
        write(*,*) 'Decomposition of Federal Marginal Rate'
        write(*,*) '   (taxpayer earned income)'
        write(*,2)
        write(*,*) 'Regular Income Tax'
        write(*,2) '  Bracket rate from X,Y or Z      ',  d( 66)
        write(*,2) '  Deduction Phaseout:             ',  d(102)
        write(*,2) '  Exemption Phaseout:             ',  d(104)
        write(*,2) '  Social Security Phasein:        ',  d(106)
        write(*,2) '  Child Tax Credit:               ',  d(114)
        write(*,2) '  Child Care Credit:              ',  d(116)
        write(*,2) '  Refundable Part of CTC:         ',  d(144)
        write(*,2) '  Earned Income Credit:           ',  d(118)
        write(*,2) '  Surtax on 15% bracket:          ',  d(130)
        write(*,2) '  Exemption Surtax:               ',  d(132)
        write(*,2) '  Unemployment Insurance:         ',  d(134)
        write(*,2) '  Max Tax on Earned Income:       ',  d(140)
        write(*,2) '  Elderly Credit:                 ',  d( 54)
        write(*,2) '  Dependent Care Credit:          ',  d( 53)
        write(*,2) '  Percentage Std Deduction:       ',  d(138)
        write(*,2) '  Medicare tax on Unearned Income:',  d(167)
        write(*,2) '  Cares Recovery Rebates:         ',  d(187)
        write(*,2)
        write(*,*) 'Alternative Minimum Income Tax  '
        write(*,2) '  AMT Bracket Rate          ', d(99)*100
        write(*,2) '  AMT Phaseout              ', d(99)*100*(d(9)-1.)
        write(*,2)
        if(d(119).eq.0) then 
        write(*,*) 'Only Regular Tax Relevant'
        else
        write(*,*) 'Only AMT Rate Relevant'
        endif
        write(*,2) '  Total Marginal Rate:      ', d( 72)
        write(*,2) '  FICA w Medicare (t,s):    ',  d148,d149
      endif

2     format( 3x,a31,f11.2,1x,f11.2)
6     format( 3x,a32,a30)
21    format( 3x,a43)
3     format( 3x,a31,i11)
5     format( 3x,a31,i11,8x,a20)
200   format(a,",",2(i fsize ,","),43(f fsize .2,","),f fsize .2)
201   format(a," ",2(i fsize ," "),43(f fsize .2," "),f fsize .2)
202   format(a,",",2(i fsize ,","), 5(f fsize .2,","),f fsize .0)
      return
      end

       subroutine firstline(a,list,listmax,nuse,inp,nx,vars)
      implicit double precision(a-z)
      integer i,j,iu,listmax,list(listmax),nuse,iostat,nx
c nnames number of known vars in names
c dnames list of names in data first line
c nlist max number of vars in data
c x(i) = z(list(i)) converts ith data element into appropriate place in x
c z(0) must be zero for this to work for missing data elements
       character*16 dnames(listmax)
       character*1024 a,b
       character*3 inp
       character*16 vars(2,nx)
       common/ciu/iu

      namelist /nml/
     &  taxsimid,year,state,mstat,page,
     &  sage,depx,dep13,dep17,dep18,
     &  pwages,swages,dividends,intrec,stcg,
     &  ltcg,otherprop,nonprop,pensions,gssi,
     &  ui,transfers,rentpaid,proptax,otheritem,
     &  childcare,mortgage,scorp,pbusinc,pprofinc,
     &  sbusinc,sprofinc,idtl,pui,sui,dep6,dep19,
     &  mtr,filetype,opt,brief
        common/xcom/
     &  taxsimid,year,state,mstat,page,
     &  sage,depx,dep13,dep17,dep18,
     &  pwages,swages,dividends,intrec,stcg,
     &  ltcg,otherprop,nonprop,pensions,gssi,
     &  ui,transfers,rentpaid,proptax,otheritem,
     &  childcare,mortgage,scorp,pbusinc,pprofinc,
     &  sbusinc,sprofinc,idtl,mtr,pui,sui,dep6,
     &  dep19
      b=" "
      do i=1,listmax
         dnames(i) = " "
      enddo
      a='                                                  '
      nuse=nx
1     continue
      read(*,'(a)',end=999,err=998) a
c      write(*,*) a
      if(inp.eq."tax") then 
        if(index(a,":")     .gt.0) goto 1
        if(index(a,"essage").gt.0) goto 1
        if(index(a,"---")   .gt.0) goto 1
      endif
      if(inp.eq.'fil') then
         if(index(a,'-----').eq.0) then 
           write(*,*) 'abend in firstline - no boundary line',a
         endif 
         read(*,"(a)") a
         if(index(a,'-Disposition').eq.0) then
           write(*,*) 'abend in 2nd line - no Disposition line',a
         endif
         read(*,'(a)',end=995,err=994) a
         if(index(a,'-Type').eq.0) then 
           write(*,*) 'abend in 3rd line - no Type line',a
         endif
         read(*,'(a)') a
         if(a.ne.' ') then
           write(*,*) 'abend in 4th line - not blank',a
         endif
         read(*,"(a)") a
      endif
c next line is names line
      if(inp.eq.'pag') then
         if(index(a,'&').eq.0) then 
           write(0,*) 'abend in firstline - no &'
         endif 
         b(1:6) = ' $nml '
         do i=1,1017
            b(i+6:i+6)=a(i:i)
            if(a(i:i).eq.'&') b(i+6:i+6)=','
            if(a(i:i).eq.' ') then
              b(i+7:i+7) = '/'
              exit
            endif
         enddo
         read(b,nml)
         write(*,*) trim(b)
         do i=1,nuse
            list(i) = i
         enddo
      endif
      if(inp.eq.'fil'.or.inp.eq.'csv'.or.
     &        inp.eq.'tax') then
         do i=1,50   
            dnames(i) = ' '
            list(i) = 0
         enddo
         read(a,*,end=9,iostat=iostat) dnames
9        continue
         do i=1,listmax
            if(dnames(i).eq.' ') goto 99
            do j=1,nx
               if(dnames(i).eq.vars(1,j)) list(i) = j
            enddo
            if(dnames(i).eq.'x42001') exit
            if(list(i).eq.0) then 
               write(*,*) "TAXSIM: ERROR ",dnames(i),
     &         " is not a taxsim32 input variable."
               stop 901
             endif
         enddo
99       continue
         nuse = i-1
      endif
      if(nuse.lt.2.or.nuse.gt.38) then
        write(*,*) 'error at first line or no first line ',nuse
     & ,pf,"a=",a(1:40),'dnames=',dnames
        stop 25
      endif

      return
994   stop 994
995   stop 995 
996   stop 996
997   stop 997
998   stop 998
999   stop 999
      end
