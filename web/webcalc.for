      program gruber
      implicit double precision(a-h,o-z)
      parameter(nx=22)
      dimension data(255),x(nx)
      common/state/t(12)
c      common /psubr/ xndx, amtpi,almnpx,ctc17,egtrra,almzbr,almst,almbex
      common /dindiv/ data
      common/calc/s(12)
      common/comold/d(255)
      common/newshr/comnew(255)
      open(unit=16,file='/tmp/fort.15',status='unknown')
      do 100 i=1,255
100   data(i)=0.
      data(3) = 1
      data(96) = -1
1     continue
      read(*,*,end=999) mtr,idtl,(x(i),i=1,nx)
      data(100) = x(1)
      data(70) = 0.
      if(x(2).ge.19601977) then
         lawyr = int(x(2)/10000)
         lawsta = x(2) - lawyr*10000.
      else
         lawyr = x(2)
         lawsta = lawyr
      endif
      data(101) = lawyr
      data(103) = lawyr
      data(7)   = 1
      if(x(4).eq.2) data(7) = 2
      data(2) = x(4)
      if(x(4).eq.3..or.x(4).eq.4.) data(2) = 4.
      if(x(4).eq.8.) then
        data(2) = 1
        data(105) = 1
      else
        data(105) = 0
      endif
c 0402 means 4 exemptions, 2 under 17.
      if(x(5).lt.100.) then
         data(8) = x(5)
         data(208) = 0.
      else
        data(8)   = int(x(5)/100)
        data(208) = x(5)-100*data(8)
      endif
      data(9)   = x(6)
      data(85) = x(7)
      data(86) = x(8)
      data(11)  = data(85) + data(86)
      data(200) = 1.
      data(201) = 0.
      if(data(11).ne.0) then
        data(201)=data(86)/data(11)
        data(200) = x(7)/data(11)
      endif
      data(12)  = x(9) + .001
      data(19)  = x(10)
      data(20)  = x(11)
      data(91)  = x(12)
      data(41)  = x(13)
      data(160) = x(14)
      data(51)  = x(15)
      data(66)  = x(16)
      data(64)  = x(17)
      data(82)  = x(18)
      data(159) = data(11) + data(12) + data(19) + data(20)
     &          + data(41) + data(82) + data(91)
      if(x(19).ne.0) data(208) = x(19)
      data(56)  = x(20)
      data(68)  = x(21)
      data(70)  = x(22)

      call check(idtl,mtr,x,nx,data)

c FICA tax and rate
      call sstax(data,lawyr)
      fica =  comnew(75)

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
      else
         is=x(3)
         if=is
      endif

      datamtr = data(mtr)
      data85 = data(85)
      data86 = data(86)
      data159 = data(159)
      data11 = data(11)
      do 30 istate=is,if
         data(mtr) = datamtr
         data(11) = data85 + data86
         data(85) = data85
         data(86) = data86
         data(159) = data159
         data(6) = istate
         if(data(100).eq.-1) write(*,*) ' base calculation '
         call tcalc (data,lawyr,lawsta)
         do 110 i=1,255
            d(i) = comnew(i)
110      continue
         s(1) = data159
         do 120 i=1,12
            t(i) = s(i)
120      continue
         fold = comnew(1)
         agiold = comnew(2)
         sold = comnew(74)
          if(data(100).eq.-1)
     &     write(*,1300) (data(i),i=1,160),(comnew(i),i=1,160)
1300     format(16(10f8.2/)//(16(10f8.2/)//))
         frate = 0.
         srate = 0.
         do 39 sign=1,-1,-2
           if(mtr .ne.0) then
              if(idtl.eq.5) then
                fdiff = sign*1.
              else
                fdiff = sign*.1
              endif
            data(mtr) = datamtr + fdiff
            data(159) = data159 + fdiff
            if(mtr.eq.11) then
               if(data11.ne.0) then
                  data(85) = data85 + fdiff*(data85/data11)
                  data(86) = data86 + fdiff*(data86/data11)
               else
                  data(85) = fdiff/2.
                  data(86) = fdiff/2.
               endif
            endif
            data(11) = data(85) + data(86)
            if(data(100).eq.-1)write(*,*) ' Increment income item '
            call tcalc2(data,lawyr,lawsta)
            s(1) = data(159)
            fnew  = comnew(1)
            snew  = comnew(74)
            frate =100*sign*(fnew - fold)/fdiff
            srate =100*sign*(snew - sold)/fdiff
            if(data(100).eq.-1)write(*,*) 'frate,fnew,fold,fdiff',
     & frate,fnew,fold,fdiff
            if(data(100).eq.-2) write(*,*) snew,sold,fdiff,
     & (int(s(i)),i=1,12)
            ftan  = comnew(72)
            if(abs(frate).lt.100.and.abs(srate).lt.25) goto 91
         endif
39    continue
91    continue
      call out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data,
     & lawyr,lawsta)
30    continue
      goto 1
999   continue
      stop
      end

      subroutine check(idtl,mtr,x,nx,data)
      implicit double precision(a-h,o-z)
      dimension x(nx),data(255)
      if(idtl.eq.5) then
        write(*,*) 'NBER TAXSIM Model v6.0',mtr
        if(mtr.eq.85) then
          write(*,*) 'Marginal tax rate wrt taxpayer earnings.'
        elseif(mtr.eq.17) then
          write(*,*) 'Marginal tax rate wrt non-wage income.'
        elseif(mtr.eq.86) then
          write(*,*) 'Marginal tax rate wrt spouse earning.'
        elseif(mtr.eq.70) then
          write(*,*) 'Marginal rate wrt long-term gains.'
        elseif(mtr.eq.56) then
          write(*,*) 'Marginal rate wrt Mortgage Interest Paid.'
        elseif(mtr.eq.56) then
          write(*,*) 'Marginal rate wrt Other deductions.'
        else
          write(*,*) 'Marginal rate not requested.'
        endif
        write(*,*)
        write(*,*) 'Input Data:                   '
        write(*,2) '   1. Record ID:            ',  x(1)
        write(*,2) '   2. Tax Year:             ',  x(2)
        write(*,2) '   3. State Code:           ',  x(3)
        write(*,2) '   4. Marital Status:       ',  x(4)
        write(*,2) '   5. Dependent Exemptions: ',  x(5)
        write(*,2) '   6. Age Exemptions:       ',  x(6)
        write(*,2) '   7. Wages (Primary):      ',  x(7)
        write(*,2) '   8. Wages (Spouse):       ',  x(8)
        write(*,2) '   9. Dividend Income:      ',  x(9)
        write(*,2) '  10. Other Property:       ',  x(10)
        write(*,2) '  11. Taxable Pensions:     ',  x(11)
        write(*,2) '  12. Gross Social Security:',  x(12)
        write(*,2) '  13. Non-taxable Transfers:',  x(13)
        write(*,2) '  14. Rent Paid:            ',  x(14)
        write(*,2) '  15. Property Taxes Paid:  ',  x(15)
        write(*,2) '  16. Other Itemized Deds:  ',  x(16)
        write(*,2) '  17. Child Care Expenses:  ',  x(17)
        write(*,2) '  18. UI Compensation:      ',  x(18)
        write(*,2) '  19. Children under 17     ',  x(19)
        write(*,2) '  20. Mortgage Interest     ',  x(20)
        write(*,2) '  21. Short Term Gains      ',  x(21)
        write(*,2) '  22. Long Term Gains       ',  x(22)
        write(*,*) ' '
      endif
      if(data(100).eq.-1) write(*,*) 'idtl',idtl,x(2),x(3)
      if(idtl.lt.0.or.idtl.gt.5) then
         write(*,*) 'Debug Flag out of bounds   : ',idtl
         write(*,*) '(should not occur)'
         goto 8
      endif

      if((mtr.lt.11.or.mtr.gt.99).and.mtr.ne.0) then
         write(*,*) 'Request for marginal rate on a code'
         goto 8
      endif

      if(data(208).gt.data(8)) then
         write(*,*) 'More children under 17 than total children',data(8)
     & ,data(208)
         goto 8
      endif

      if(data(8).gt.15.or.data(208).gt.15) then
         write(*,*) 'Too many dependents:',data(8),data(208)
         goto 8
      endif
      if(x(6).gt.2..or.x(6).lt.0) then
         write(*,*) 'Should be 0,1 or 2 aged taxpayers:',x(3)
         goto 8
      endif
      if(x(3).gt.55..or.x(3).lt.-1) then
         write(*,*) 'State code must be within  [-1,55].'
         write(*,*) 'SOI codes are used, not Census codes.'
         goto 8
      endif
      do 10 i=4,nx
         if(i.eq.10.or.i.eq.21.or.i.eq.22) goto 10
         if(x(i).lt.0) goto 9
10    continue
      return

9     write(*,*) 'Inappropriate negative value:', x(i)
      write(*,*) 'Only other income or ST/LT gains may be negative'
      write(*,*) 'Perhaps items missing/out of sequence?'
      write(*,*) 'Item number                 :',i
8     write(*,*) 'Record ID                   :',x(1)
      write(*,*) 'Law Year                    :',x(2)
      write(*,*) 'State id                    :',x(3)
      write(*,*) 'Abandoning processing        '
      stop 1
2     format(    a31,2f11.2 )
      end

      subroutine tcalc(data,lawyr,lawsta)
      implicit double precision(a-h,o-z)
      dimension data(255)
      common/newshr/comnew(255)

c Compulsory itemization
      data(4) = -1
      call tcalc2(data,lawyr,lawsta)
      taxitm = comnew(1) + comnew(74)
      if(data(100).eq.-1)write(*,*)'taxitm=',taxitm,comnew(1),comnew(74)

c Compulsory standard deduction
      data(4) = -2
      call tcalc2(data,lawyr,lawsta)
      taxstd = comnew(1) + comnew(74)
      if(data(100).eq.-1)write(*,*)'taxstd=',taxstd,comnew(1),comnew(74)

c If itemization is better, use it
      if(taxitm.lt.taxstd) then
         data(04) = -1
         call tcalc2(data,lawyr,lawsta)
         if(data(100).eq.-1)write(*,*)'use taxitm',comnew(1),comnew(74)
      endif
      return
      end

      subroutine tcalc2(data,lawyr,lawsta)
      implicit double precision(a-h,o-z)
      common/calc/st(12)
      dimension data(255),data2(255)
      dimension cpi(1976:2004)
      common/newshr/comnew(255)
      data cpi/ 56.9, 60.6, 65.2, 72.6, 82.4, 90.9, 96.5, 99.6,103.9,
     &         107.6,109.6,113.6,118.3,124. ,130.7,136.2,140.3,144.5,
     &         148.2,152.4,156.9,160.5,163. ,166.6,172.2,177.1,179.9,
     &         184. ,188.9/
      deflat = cpi(lawsta)/cpi(lawyr)
      data(50)=0.
      call nlaw(data,lawyr)
        do 11 j=1,10
           data2(j)=data(j)
           data2(j+100) = data(j+100)
11      continue
        do 12 j = 11,99
           data2(j) = data(j)*deflat
           data2(j+100) = data(j+100)*deflat
12      continue
      do 10 i=1,3
        call nlaw(data,lawyr)
        if(data(100).eq.-2)write(*,*)i,comnew(1),comnew(2),comnew(24)
        comnew(74) = 0.
        if (lawsta.gt.2002) lawsta = 2004
        c26 = comnew(26)
        do 30 j=1,100
30      comnew(j) = comnew(j)*deflat
        comnew(26) = c26
        if(data(6).ne.0) then
        if(data(100).eq.-2)write(*,*)'call stax,d50 ',data(50)
            call statax(data2,lawsta,comnew)
            if(data(100).eq.-2)write(*,*) 'state tax=',comnew(74)
        do 13 is=1,12
           st(is)=st(is)/deflat
13      continue
        endif
        data(50)=comnew(74)/deflat
        data2(50) = comnew(74)
      if(data(100).eq.-2)write(*,*) 'deflated =',data(50)
10    continue
      stax = data(50)
      if(lawyr.ne.lawsta) call nlaw(data,lawyr)
      i=4
      if(data(100).eq.-2)write(*,*)i,comnew(1),comnew(2),comnew(24)
      call sstax(data,lawyr)
      comnew(74)=stax
      if(data(100).eq.-1)write(*,1)(data(i),i=1,160),(comnew(i),i=
     & 1,160)
1     format(16(10f8.2/)///16(10f8.2/)///)
      if(data(100).eq.-1)write(*,2) st
2     format(10f8.0/2f8.2)
      return
      end

      subroutine out(mtr,idtl,x,fold,sold,fica,frate,srate,ficar,data,
     & lawyr,lawsta)
      implicit double precision(a-h,o-z)
      dimension data(255),x(18)
      character*20 names(0:55)
      common/newshr/c(255)
      common/calc/s(12)
      common/state/t(12)
      common/comold/d(255)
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

      s(12) = s(12)* 100.
      t(12) = t(12)*100.
      d148=d(148)*100
      d149=d(149)*100
      if(idtl.eq.0) then
      write(*,200) int(x(1)),int(data(101)),int(data(6)),fold,
     &   sold ,fica ,frate,srate,ficar
      elseif(idtl.eq.2) then
         write(*,200) int(x(1)),int(data(101)),int(data(6)),fold,
     &   sold,fica,frate,srate,ficar,
     &   d( 2), d(78), d(79), d( 3) ,d(83),
     &   d(39), d(34), d(24), d(29), d(28),
     &   d(76), d(51), d(81), d(93), d(53),
     &   d(59), d(69), d(70), d( 1), d(75),
     &   (s(i ),i=1,12)
        if(data(100).eq.-1) write(*,*) d(1)
      elseif(idtl.eq.5) then
       write(*,*)  'Basic Output in  ',lawyr,' nominal dollars:'
        write(*,3) '   1. Record ID:                ',  int(x(1))
        write(*,3) '   2. Year for federal tax:     ',  lawyr
        write(*,3) '   2. Year for state tax:       ',  lawsta
        write(*,5) '   3. State (SOI code):         ',  int(data(6)),
     &  names(int(data(6)))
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
        write(*,2) '  20. Exemption Surtax 88-96    ',  d(76),c(76)
        write(*,2) '  21. General Tax Credit 75-78  ',  d(51),c(51)
        if(ctc17.eq.0) then
        write(*,2) '  22. Child Tax Credit*17/22 98+',  d(81),c(81)
        else
        write(*,2) '  22. Child Tax Credit          ',  d(81),c(81)
        endif
        write(*,2) '  23  Refundable Part           ',  d(93),c(93)
        write(*,2) '  24. Child Care Credit 76+     ',  d(53),c(53)
        write(*,2) '  25. Earned Income Credit 75+  ',  d(59),c(59)
        write(*,2) '  26. Alternative Min Income:   ',  d(69),c(69)
        write(*,2) '  27. AMT                       ',  d(70),c(70)
        write(*,2) '  28. Income Tax After Credits  ',  d( 1),c( 1)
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
        endif

        write(*,*)
        write(*,*) 'Detailed Analytic Calculation of',
     & ' the Marginal Rate on Taxpayer Earned Income:'
        write(*,2) '  Bracket rate from X,Y or Z',  d(66)
        write(*,2) '  Deduction Phaseout:       ',  d(102)
        write(*,2) '  Exemption Phaseout:       ',  d(104)
        write(*,2) '  Social Security Phasein:  ',  d(106)
        write(*,2) '  Child Tax Credit:         ',  d(114)
        write(*,2) '  Child Care Credit:        ',  d(116)
        write(*,2) '  Earned Income Credit:     ',  d(118)
        write(*,2) '  AMT Phaseout:             ',  d(120)
        write(*,2) '  Surtax on 15% bracket:    ',  d(130)
        write(*,2) '  Exemption Surtax:         ',  d(132)
        write(*,2) '  Unemployment Insurance:   ',  d(134)
        write(*,2) '  Max Tax on Earned Income: ',  d(140)
        write(*,2) '  Elderly Credit:           ',  d(136)
        write(*,2) '  General Tax Credit:       ',  d(142)
        write(*,2) '  Percentage Std Deduction  ',  d(138)
        write(*,2) '  Total Income Tax:         ',  d( 72)
        write(*,2) '  FICA (t,s):               ',  d148,d149
      endif
2     format( 3x,a31,f11.2,1x,f11.2)
3     format( 3x,a31,i8)
5     format( 3x,a31,i7,8x,a20)
200   format(i8,i5,i3,2(1x,f11.2),1x,f10.2,3(1x,f6.2),34(1x,f11.2))
      return
      end
