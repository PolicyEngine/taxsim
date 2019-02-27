      program webcalc27 
compilation date compdate
      implicit double precision(a-h,o-z)
      parameter(nx=27)
      dimension data(255),x(nx)
      character*64 arg,fname,mname
      common/state/t(12)
      common /dindiv/ data
      common/calc/s(12)
      common/comold/d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/nrecc/nrec
      common/newshr/comnew(255)
      character*8 date
      character*10 time,zone
      integer values(8),sgn
      data fname,arg,date/3*' '/
      data mname/"/tmp/webcalc.dat"/
      logical cgi
      cgi = .false.
      nrec = 0
comment      call date_and_time(date,time,zone,values)                           
      if(date(1:6).gt.'201909') then
         write(0,*) 'This taxsim binary is out of date and has expired.'
         write(0,*) 'A more recent version should be available from ',
     &  'feenberg@nber.org'
c         stop   0611
      endif  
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
      do 5 i=0,5      
       call getarg(i,arg)
          if(index(arg,'cgi.cgi').gt.0) then 
          write(*,'("Content-type: text/plain"//)')
          cgi=.true.      
        elseif(arg.eq.'full')   then 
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
          write(0,*) 'Plan',iext1,iext2
        else
          if(arg(1:1).gt.'@') then
            fname = arg
          endif
        endif
5     continue
      do 55 i=1,60
         mname(i:i) = fname(i:i)
         if(mname(i:i).eq.' '.or.mname(i:i).eq.'.') then
            mname(i:i+4) = '.msg'
            goto 56
      endif
55    continue
56    continue
      if(fname.ne.' ') then 
        open(5,file=fname,status='old')                                   
        open(0,file=mname,status='unknown')                               
      endif
 
1     continue
      do 4 i=1,nx
         x(i) = 0.d0
4     continue
      read(*,*,end=999,err=998) (x(i),i=1,nx)
      if(x(2).eq.0.or.x(1).lt.0)then 
        write(0,*) x
      endif
      if(x(2).eq.256) then
           write(0,*) 'TAXSIM OK (Version 27 compdate)'
           stop
      endif
      if(x(2).eq.254) goto 999
      if(x(5).eq.999) goto 999
c x(2) is a flag identifying a control record if too small to be a year
      if(x(2).lt.255) then
         if(x(1).le.9) then
           write(0,*) 'One of 2 possible user errors:'

           write(0,*) 'If you are using the webpage to upload a file,'
           write(0,*) 'the second variable in each record must be'
           write(0,*) 'the tax year - a number >=1960.'
           write(0,*) 
           write(0,*) 'Please get version 27 from '
           write(0,*) 'http://www.nber.org/stata'
           write(0,*) 'Webcalc.cgi is asking for version ', x(1)
           write(0,*) 'but this is taxsim27 compdate'
           write(0,*) x
           stop
         endif 
         mtr = x(2)
         idtl = x(3)

         if(x(4).gt.8.or.(x(6).ne.0.and.x(6).lt.12)) then
           if(x(4).ne.56.and.x(4).ne.52.and.
     &       x(4).ne.51.and.x(4).ne.89.and.
     &       x(4).ne.79.and.x(4).ne.13.and.x(4).ne.15) then
             write(0,*) 'Implausible spouse age or invalid option.' 
             write(0,*) 'Most options are disabled - if you need one'
             write(0,*) 'contact feenberg@nber.org'
c            write(0,*) 'TAXSIM: Option selection invalid', x(4),x(6)
c            write(0,*) 'Options must be within 0 - 100 or blank'
c            write(0,*)
c     &      'http://www.nber.org/taxsim/taxsim27/options.html'
             stop
           endif
         endif
         iext1 = x(4)
         extnd(iext1) = x(5)
         iext2 = x(6)
         extnd(iext2) = x(7)
         if(x(4)+x(6).ne.0.d0) then
         write(0,*)'MODIFIED LAW. See list of options at'
         write(0,*)
     &      'http://www.nber.org/taxsim/taxsim27/options.html'
         if(iext1.gt.0) write(0,*)'Option ',iext1,' ',extnd(iext1)
         if(iext2.gt.0) write(0,*)'Option ',iext2,' ',extnd(iext2)
         endif
         goto 1
      endif
      nrec=nrec+1
      if(x(1).eq.-2) write(0,*) nrec,x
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
           if(data(100).eq.-2)write(0,*)'d2,x4 ',data(2),x(4)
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
         write(0,*) 'Bad mstat',x(4),"x=",x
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
      if(data(100).lt.0)write(0,*)'aa',data(85),data(86),data(17)
     & ,x(11),x(12)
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
      data(82)  = x(21)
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
      if(extnd(89).gt.0) then 
        data(6) = 0.d0
        data(211) = x(3)
        data(212) = x(23)
        data(160) = 0.d0
        data(79)  = x(17) + data(211) + data(212)
      endif
      data(159) = data(11) + data(12) + data(19) + data(20)
     &          + data(93) + data(82) + data(91) + data(41)
     &          + data(79) + max(data(68)+data(70),0.d0)
     &          + data(14)
      call check(idtl,mtr,x,nx,data)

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
      data85 = data(85)
      data86 = data(86)
      data159 = data(159)
      data11 = data(11)
      data(93) = 1.d0
      do 30 istate=is,if
         data(mtr) = datamtr
         data(11) = data85 + data86
         data(85) = data85
         data(86) = data86      
         data(159) = data159
         data(6) = istate
c        if(data(100).eq.-1.d0) write(0,*) ' base calculation '
         call tcalc (data,lawyr)
         do 110 i=1,255
            d(i) = comnew(i)
110      continue
         if(data(100).le.-1) then
            write(0,*) ' comnew='
            write(0,'(21(10f8.0/)//)') (d(i),i=1,210)
            write(0,'(6f10.2)') s
         endif
         s(1) = data159
         do 120 i=1,12
            t(i) = s(i)
120      continue
         fold = comnew(1)
         agiold = comnew(2)
         sold = comnew(74)
         if(extnd(89).gt.0) sold=comnew(181)
c         if(data(100).eq.-1)write(0,*)'fold ',fold,sold,agiold
1300     format(16(10f10.2/)//(16(10f10.2/)//))
         frate = 0.
         srate = 0.
         do 39 sgn=1,-1,-2
           if(data(100).lt.0) write(0,*) 'a',data(85),data(86),
     & data85,data86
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
            if(data(100).lt.0)write(0,*) 'a1',fdiff*(data85/data11)
            if(data(100).lt.0)write(0,*) 'a2',fdiff*(data86/data11)
                  data(85) = data85 + fdiff*(data85/data11)
                  data(86) = data86 + fdiff*(data86/data11)
               else
            if(data(100).lt.0)write(0,*) 'a3',fdiff,data(85),data(86)
                  data(85) = fdiff/2.d0
                  data(86) = fdiff/2.d0
               endif
            if(data(100).lt.0)write(0,*) 'a4',data(85),data(86)
     &, data85,data86
            endif
            data(11) = data(85) + data(86)
c            if(data(100).eq.-1)write(0,*) 'Increment Income item ',fdiff
             if(data(100).lt.0) write(0,*) 'b',data(85),data(86)
            call tcalc(data,lawyr)
             if(data(100).lt.0) write(0,*) 'c',data(85),data(86)
            s(1) = data(159)
            fnew  = comnew(1)
            snew  = comnew(74)
            frate =100.d0*(fnew - fold)/fdiff
            srate =100.d0*(snew - sold)/fdiff
            if(data(100).le.-2)write(0,*) 'frate,fnew,fold,fdiff',
     & frate,fnew,fold,fdiff
            if(data(100).le.-2) write(0,*) snew,sold,fdiff,
     & (int(s(i)),i=1,12)
            ftan  = comnew(72)
            if(abs(frate).lt.100.and.abs(srate).lt.25) goto 91 
         endif
       if(data(100).lt.0) write(0,*) 'd',data(85),data(86)
     & ,data85,data86
39    continue
       if(data(100).lt.0) write(0,*) 'e',data(85),data(86)
     & ,data85,data86
91    continue
      srate = twn(srate,-99.d0,999.d0)
      frate = twn(frate,-99.d0,999.d0)
      call out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data)
      data(mtr) = datamtr
30    continue
      goto 1
998   continue
      if(cgi) then 
        read(*,*,end=999) arg
        if(index(arg,'ontent').gt.0) goto 999
      endif
      if(nrec.gt.0) then
      write(0,*) 
      write(0,*) 'TAXSIM: I/O conversion error on input for record ', 
     &            nrec+1
      write(0,*) 'TAXSIM:Last successful read had record id ',data(100),
     & ' state ', data(6), ' for year ',data(101)
      endif
999   continue
      if(nrec.eq.0) then 
        write(0,*) 'TAXSIM: No records read. Perhaps fewer than 27' 
        write(0,*) 'values were sent or you did not chose a file in'  
        write(0,*) 'the dialog box, or perhaps a firewall problem.' 
        write(0,*) 'See  http://www.nber.org/taxsim/ftp-problem.html'
        write(0,*) 'for an explanation'
      endif
      stop
      end

      subroutine check(idtl,mtr,x,nx,data)
      implicit double precision(a-h,o-z)
      dimension x(nx),data(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      character*8 mslab(8)
      data mslab/'Single','Joint',' ','HoH',3*' ','Separate'/
      common/nrecc/nrec
      if(idtl.eq.5) then
        write(6,*) 'NBER TAXSIM Model v27 (compdate) With TCJA'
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
        write(6,*)
        write(6,*) 'Input Data:                   '
        write(6,3) '    1. Record ID:            ',  x(1)
        write(6,2) '    2. Tax Year:             ',  x(2)
        write(6,2) '    3. State Code:           ',  x(3)
        ms = data(2)
1       format(a31,f11.2,1x,a8)
        write(6,1) '    4. Marital Status:       ',  x(4),mslab(ms)
        write(6,2) '  5-6. Age (Txpyr/Spouse)    ',  x(5),x(6)
        write(6,2) '    7. Dependent Exemptions: ',  x(7)
        write(6,2) ' 8-10. Children <13/17/18    ',  x(8),x(9),x(10)
        write(6,2) '11-12. Wages (Txpyr/Spouse) ',  x(11),x(12)
        if(x(11).lt.0.or.x(12).lt.0) write(6,*)
     &  '       Negative wages become Schedule C loss'
        if(extnd(89).gt.0) write(6,*) 'Not including business income'
        write(6,2) '   13. Dividend Income:      ',  x(13)
        write(6,2) '   14. Interest Received     ',  x(14)
        write(6,2) '   15. Short Term Gains      ',  x(15)
        write(6,2) '   16. Long Term Gains       ',  x(16)
        write(6,2) '   17. Other Property:       ',  x(17)
        write(6,2) '   18. Other Non-Property:   ',  x(18)
        write(6,2) '   19. Taxable Pensions:     ',  x(19)
        write(6,2) '   20. Gross Social Security:',  x(20)
        write(6,2) '   21. UI Compensation:      ',  x(21)
        write(6,2) '   22. Non-taxable Transfers:',  x(22)
        write(6,2) '   23. Rent Paid:            ',  x(23)
        write(6,2) '   24. Property Taxes Paid:  ',  x(24)
        write(6,2) '   25. Other Itemized Deds:  ',  x(25)
        write(6,2) '   26. Child Care Expenses:  ',  x(26)
        write(6,2) '   27. Mortgage Interest     ',  x(27)
        write(6,*) ' '
      endif
c     if(data(166).eq.-1.d0) write(6,*) 'idtl',idtl,x(2),x(3)
      if(idtl.lt.0d0.or.idtl.gt.5.d0) then
         write(0,*) 'Debug Flag out of bounds   : ',idtl
         write(0,*) '(should not occur)'
         goto 8
      endif
 
      
      if((mtr.lt.11.or.mtr.gt.99).and.mtr.ne.0.d0) then
         write(0,*) 'Request for marginal rate on a code'
         goto 8
      endif
      
      if(int(abs(data(2))).ge.7.or.int(abs(data(2))).eq.5) then 
         write(0,*) 'Bad value for mstat',data(2)
         goto 8
      endif


      if(data(207).gt.data(208).or.
     &   data(208).gt.data(203).or.
     &   data(203).gt.data(8)) then 
         write(0,*) 'Inconsistent dependent values. Note that ',
     &   'total includes under 18 includes under 17 includes under 13'
         write(0,*) data(207),data(208),data(203),data(8)
      endif

      if(data(207).gt.data(208)) then
         write(0,*) 'More children under 13 than children under 17',
     & data(207),data(208)
         goto 8
      endif

      if(data(208).gt.data(203)) then
         write(0,*) 'More children under 17 than children under 13',
     &  data(208),data(203)
         goto 8
      endif

      if(data(203).gt.data(8)) then
         write(0,*) 'More children under 18 than total dependents',
     & data(203),data(8)
         goto 8
      endif

      if(data(8).gt.15.or.data(208).gt.15) then
         write(0,*) 'More than 15 dependents:',data(8)
         goto 8
      endif

      if(data(8).ne.int(data(8))) then
         write(0,*) 'Must have integer number of dependents:',data(8)
         goto 8
      endif

      if(x(5).lt.0.or.x(5).gt.114) then
         write(0,*) 'Unbelievable primary age:',x(5)
         goto 8
      endif

      if(x(6).lt.0.or.x(6).gt.114) then
         write(0,*) 'Unbelievable spouse age:',x(6)
         goto 8
      endif

      if(x(3).gt.51.d0.or.x(3).lt.-3.d0) then
         write(0,*) 'State code must be within  [-3,51].',x(3)
         write(0,*) 'SOI codes are used, not Census codes.'
         goto 8
      endif

      if(x(3).ne.int(x(3))) then
         write(0,*) 'State code must be integer.',x(3)
         goto 8
      endif

      if(x(2).lt.1960d0.or.x(2).gt.2023d0) then
          write(0,*) 'Federal tax calculator available 1960 - 2023 only'
          goto 8
      endif

      if(x(2).ne.int(x(2))) then
          write(0,*) 'Tax law year must be integer.',x(2)
          goto 8
      endif

      if(data(6).ne.0.d0.and.
     &   (x(2).lt.1977)) then
         write(0,*) 'State tax calculator available 1977+ only'
         goto 8
      endif

      if(x(4).ne.2d0.and.x(12).ne.0d0) then
         write(0,*) 'Non-joint return with 2 wage-earners'
         write(0,*) 'Separate filers should report only own income'
         write(0,*) 'Secondary wage ',x(12)
         goto 8
      endif
      if(x(4).ne.2.d0.and.x(6).gt.0d0) then
         write(0,*) 'Non-joint return with age of secondary taxpayer'
         write(0,*) 'Ages ',x(6)
         goto 8
      endif
      do 10 i=4,nx
         if(i.ge.15.and.i.le.18) goto 10
         if(i.eq.11.or.i.eq.12) goto 10
         if(x(i).lt.0) goto 9
10    continue
 
      return

9     write(0,*) 'Inappropriate negative value:', x(i)            
      write(0,*) 'Perhaps items missing/out of sequence?'
      write(0,*) 'Item number in error        :',i
8     write(0,*) 'Record ID                   :',x(1)
      write(0,*) 'Logical Record Number       :',nrec
      write(0,*) 'Law Year                    :',x(2)
      write(0,*) 'State id                    :',x(3)
      write(0,*) 'Data record, as converted   :',x
      write(0,*) 'Abandoning processing'
      stop 1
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
      if(data(100).lt.0)write(0,*)'d205,6tcalc',data(205),data(206)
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

      if(data(100).eq.-1)write(0,*)'taxitm,std',taxitm,taxstd
c If itemization is better, use it
      if(extnd(51).eq.0) then
        if(taxitm.lt.taxstd.or.extnd(51).eq.1) then
           data(04) = -1
           call tcalc2(data,lawyr)
        endif
      endif
      return
      end

      subroutine tcalc2(data,lawyr)
      implicit double precision(a-h,o-z)
      common/calc/st(12)
      dimension data(255)
      common/newshr/comnew(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data(50)=0.
      lawst = lawyr + int(extnd(79))
        
100   format(17(10f8.2/)/18(10f8.2/)////)
      do 10 i=1,3
      if(data(100).le.-1) write(0,*) ' iteration ',i
        call nlaw(data,lawyr)
       if(data(100).le.-1) write(0,*) 'back from nlaw ',comnew(1),
     & comnew(24)
        comnew(74) = 0.
        if(data(100).lt.0)write(0,*)'f',data(85),data(86)
        do 20 ii=1,12
        st(ii) = 0.
20      continue
        if(data(6).ne.0) then 
         if(data(100).le.-2) write(0,*) 'before statax ',data(6),
     & comnew(74)
          call statax(data,lawst,comnew)
        if(data(100).lt.0)write(0,*)'f',data(85),data(86)
         if(data(100).le.-2) write(0,*) 'back from statax',comnew(74)
          data(50)=max(saletx(data,lawst),comnew(74),0.d0)
        endif
        if(data(100).le.-3) then 
          write(0,1)(data(j),j=1,210),(comnew(j),j=1,180)
          write(0,'(6f10.2)') st
        endif
10    continue
11    continue
      call sstax(data,lawyr)
      if(data(100).le.-2)write(0,1)(data(i),i=1,210),(comnew(i),i=
     & 1,180)
        if(data(100).lt.0)write(0,*)'g',data(85),data(86)
1     format(21(10f10.2/)///18(10f10.2/)///)
      if(data(100).eq.-1)write(0,*) 'sales tax allowed ',st
      return
      end

      block data
      logical isfirst
      common/first/isfirst
      data isfirst/.true./
      end

      subroutine out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data)
      implicit double precision(a-h,o-z)
      dimension data(255),x(27)
      character*20 names(0:55)
      character*57 lab1
      character*132 lab2
      logical isfirst
      data lab1    
     & /'taxsim_id year state fiitax siitax fica frate srate ficar'/
      data lab2/' v10 v11 v12 v13 v14 v15 v16 v17 v18 v19 v20 v21 v22 
     &v23 v24 v25 v26 v27 v28 v29 v30 v31 v32 v33 v34 v35 v36 v37 v38 
     &v39 v40 v41'/
      data names/' ',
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
      common/first/isfirst

      if(isfirst.and.idtl.eq.0) write(*,"( a57)") lab1
      if(isfirst.and.idtl.eq.2) write(*,"(a189)") lab1//lab2
      isfirst=.false.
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
      if(idtl.eq.0) then
      write(*,200)     x(1) ,lawyr,int(data(6)),fold,
     &   sold ,fica ,frate,srate,ficar
      elseif(idtl.eq.2) then
         write(*,200)     x(1) ,int(data(101)),int(data(6)),fold,
     &   sold,fica,frate,srate,ficar,
     &   d( 2), d(78), d(79), d( 3) ,d(83),
     &   d(39), d(34), d(24), d(29), d(28),
     &   d(174), d(51), d(81), d(93), d(53), 
     &   d(59), d(69), d(70), d(52), d(75),
     &   (s(i ),i=1,12)
      elseif(idtl.eq.3) then
         write(*,201)     x(1) ,int(data(101)),int(data(6)),fold,
     &   sold,fica,frate,srate,ficar,
     &   d( 2), d(78), d(79), d( 3) ,d(83),
     &   d(39), d(34), d(24), d(29), d(28),
     &   d(174), d(51), d(81), d(93), d(53), 
     &   d(59), d(69), d(70), d(52), d(75),
     &   (s(i ),i=1,12)
        if(data(100).eq.-1) write(0,*) 'd(1)',d(1)
      elseif(idtl.eq.5) then
       write(*,*)  'Basic Output:               '
        write(*,6) '   1. Record ID:                ',      x(1)
        write(*,3) '   2. Year:                     ',  int(x(2))
        write(*,5) '   3. State (SOI code):         ',  int(data(6)),
     &  names(min(55,int(data(6))))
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
        write(*,2) '  11. UI in AGI 79+             ',  d(78),c(78)
        write(*,2) '  12. Social Security in AGI 84+',  d(79),c(79)
        write(*,2) '  13. Zero Bracket Amount       ',  d( 3),c( 3)
        write(*,2) '  14. Personal Exemptions       ',  d(83),c(83)
        write(*,2) '  15. Exemption Phaseout 91+    ',  d(39),c(39)
        write(*,2) '  16. Deduction Phaseout 91+    ',  d(34),c(34)
        write(*,2) '  17. Deductions allowed        ',  d(24),c(24)
        write(*,2) '  18. Federal Taxable Income    ',  d(29),c(29)
        write(*,2) '  19. Federal Regular Tax       ',  d(28),c(28)
        if(data(101).eq.2000.)
     &  write(*,21) '      (Excludes 2001 Rate Reduction Credit)'
        if(data(101).eq.2001)
     &  write(*,21) '      (Includes 2001 Rate Reduction Credit)'
        write(*,2) '  20. Exemption Surtax 88-96    ',  d(174),c(174)
        write(*,2) '  21. General Tax Credit 75-78  ',  d(51),c(51)
        if(int(data(208)).eq.0) then
        write(*,2) '  22. Child Tax Credit*17/22 98+',  d(81),c(81)
        else
        write(*,2) '  22. Child Tax Credit          ',  d(81),c(81)
        endif
        if(lawyr.eq.2009.or.lawyr.eq.2010) then 
        write(*,2) '      Make Work Pay Crdt 2009-10',  d(94),c(94)
        endif
        write(*,2) '  23  Refundable Part           ',  d(93),c(93)
        write(*,2) '  24. Child Care Credit 76+     ',  d(53),c(53)
        write(*,2) '  25. Earned Income Credit 75+  ',  d(59),c(59)
        write(*,2) '  26. Alternative Min Income:   ',  d(69),c(69)
        write(*,2) '  27. AMT                       ',  d(70),c(70)
        if(lawyr.eq.2006.and.d(86)+c(86).gt.0)
     &  write(*,2) '      Telephone Tax Refund      ',  d(86),c(86)
        if(lawyr.ge.2013) then
        write(*,*) '      Additional Medicare Taxes 2013+' 
        write(*,2) '  XX  Net Investment Income Tax ',  d(173),c(173)
        write(*,2) '  XX  Additional Tax on Earnings',  d(180),c(180)
        endif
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
6     format( 3x,a29,f14.0)
21    format( 3x,a43)
3     format( 3x,a31,i11)
5     format( 3x,a31,i11,8x,a20)
200   format(f
     & fsize .0,1x,2(i
     & fsize ,1x),40(f
     & fsize .2,1x))
201   format(f0.0,2i12,40f13.2)
      return
      end

