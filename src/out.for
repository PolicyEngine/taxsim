      subroutine out(
     & mtr,idtl,x,nx,fold,sold,fica,frate,srate,ficar,data)
      implicit double precision(a-h,o-z)
      dimension data(255),x(nx)
      character(len=20) states(0:55)
      character(len=30) x0,x1
      character(len=1024) line
      character(len=63) lab1
      character(len=262) lab2
      character(len=4) statenum(0:51)
      character(len=8) lab3(16)
      character(len=1024) cdate
      character(len=48) bver,bcmt
      logical in,exist,specitem,primary
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      character (len=1024) b
      common/parms/exist,b
      common/newshr/c(255)
      common/calc/s(25)
      common/state/t(25)
      common/comold/d(255)
      common/nrecc/nrec
      common/specitemc/specitem
      common/cstates/states
      common/cfica/tr(4,2),xoasdi,th(4,2),hins,
     & eoa(2),ehi(2),ev(4,2)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c        1         2         3         4         5         6         7         8         9        10        11        
c23456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012
      data lab1/    
     &'taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar,tfica,'/
      data lab2/'v10,v11,v12,v13,v14,v15,v16,v17,v18,v19,v20,v21,v22,v23 
     &,v24,v25,v26,v27,v28,v29,v30,v31,v32,v33,v34,v35,v36,v37,v38,v39,v
     &40,v41,staxbc,srebate,senergy,sctc,sptcr,samt,qbid,niit,addmed,car
     &es,actc,'/
      data statenum/"00  ",
     & "01al","02ak","03az","04ar","05ca","06co","07ct","08de","09dc",
     & "10fl","11ga","12hi","13id","14il","15in","16ia","17ks","18ky",
     & "19la","20me","21md","22ma","23mi","24mn","25ms","26mo","27mt",
     & "28ne","29nv","30nh","31nj","32nm","33ny","34nc","35nd","36oh",
     & "37ok","38or","39pa","40ri","41sc","42sd","43tn","44tx","45ut",
     & "46vt","47va","48wa","49wv","50wi","51wy"/
      data lab3/ '      2L','  siitax','     agi','   exemp','   stded',
     &  '  xitem','  taxinc','    ptax','    chcr','     eic',' credits'
     &  ,'    rate',' staxbc','srebate','senergy','sctc'/

      data nrecout/0/
c keep space in comp date to protect it from m4 
      data comp date/1d0/
      if(nrec.eq.1) then
         cdate='"cd'//'2026120313'//trim(adjustl(b(1:80)))//'"'
c A release names the column after its version, such as taxsim_75_0_0.
c The executable still holds the build stamp above.
         call bldver(bver,bcmt)
         if(bver.ne.'none'.and.bver.ne.'unknown') then
            do i=1,len(bver)
               if(bver(i:i).eq.'.'.or.bver(i:i).eq.'-') bver(i:i)='_'
            enddo
            cdate='"taxsim_'//trim(bver)//trim(adjustl(b(1:80)))//'"'
         endif
         do i=1,1024
            if(cdate(i:i).eq.'/') cdate(i:i)=' '
         enddo
      endif
      spec1c=0.d0
      spec2c=0.d0
      spec1d=0.d0
      spec2d=0.d0
      if(extnd(23).ne.0.d0) then 
        spec1c=c(195)
        spec1d=d(195)
      endif
      if(data(6).ne.0) then
         s(12) = s(12)*100.
         t(12) = t(12)*100.
      else
         s(12) = 0.
         t(12) = 0.
      endif
      ficaout=paydisplay(fica,d(175))
      basefica=paydisplay(d(75),d(175))
      tfica=paydisplay(d(190),d(175))
c With the credit for the elderly (15% of half dollars) the tax
c often ends on half a cent. Round that up for display, a refund
c too. Rates use the exact tax.
      fout=fold
      sout=sold
      if(d(54).gt.0d0) then
         fout=sign(rndup(abs(fold)),fold)
         sout=sign(rndup(abs(sold)),sold)
      endif
      lawyr = int(data(101))
c Iowa reportable benefits can leave half a cent of tax.
c Restore ties for display only, after computing marginal rates.
      if(data(6).eq.16.and.in(lawyr+int(extnd(79)),2005,2017)
     &   .and.data(91).gt.0d0.and.data(105).eq.0d0.and.
     &   data(2).ne.6d0) sout=sign(rndup(abs(sold)),sold)
c taxsim restores household income after the Montana calculation.
      if(data(6).eq.27.and.lawyr+int(extnd(79)).ge.2024
     &   .and..not.ispuf) then
         t(1)=rndhi(t(1)-.001d0)
         s(1)=rndhi(s(1)-.001d0)
      endif
      write(x0,'(f20.0)') x(1)
      lenx1=1
      x1=" "
      do 1 i=1,30
         if(x0(i:i).ne.' ') then 
            x1(lenx1:lenx1)=x0(i:i)
            lenx1=lenx1+1
         endif
1     continue
      if(idtl.eq.0.or.idtl.eq.3) then
         if(idtl.eq.0.and.nrec.eq.1) then
             write(*,"(a)") lab1//trim(cdate)
         endif
         write(line,213) x1(1:lenx1),lawyr,int(data(6)),
     &     fout,sout,ficaout,frate,srate,ficar,tfica,
     &     '0'
         call putlin(line,1024)
      elseif(idtl.eq.2.or.idtl.eq.4) then
c State detail from t, the base pass; s holds the marginal-rate pass
         if(idtl.eq.2.and.nrec.eq.1) then
           write(*,"(a)")trim(lab1//lab2)//trim(cdate)
         endif
         write(line,200) 
     &   x1,int(data(101)),int(data(6)),fout,sout,
     &   ficaout,frate,srate,ficar,tfica,
     1   d(  2), d( 78), d( 79), d( 3),
     &   d( 83), d( 39), d( 34), d( 24), d( 29), 
     2   d( 28), d(174), d( 51), d( 81), d( 93), 
     &   d( 53), d( 59), d( 69), d( 70), d( 52), 
     3   basefica, (t(i ),i=1,18), d(181), d(173),
     4   d(180),d(186),d(93),'0'

c leave "le n" to avoid false editor search matches
c         le n = 1024
         nrecout=nrecout+1
         call putlin(line,1024)
      elseif(idtl.eq.5) then
         if(d(24).lt.d(177).and.d(26).eq.1) then
            write(*,*)
            write(*,*) 'This taxpayer reduced the sum of federal and'
            write(*,*) 'and state income tax by itemizing, despite'
            write(*,*) 'having few deductions to claim. '
            write(*,*)
         endif
         write(*,*)  'Basic Output:               '
         write(*,6) '   1. Record ID:                ',  x1
         write(*,3) '   2. Year:                     ',  int(x(2))
         if(x(3).gt.0) then
           write(*,5) '   3. State (SOI code):         ',int(data(6)),
     &     states(min(55,int(data(6))))
         elseif(x(55).gt.0.) then 
           write(*,5) '   3. State (FIPS code):        ',int(x(55)),
     &     states(int(data(6)))
         else
           write(*,5) '      State not specified'
         endif
         write(*,2) '   4. Federal IIT Liability:    ',  fout
         write(*,2) '   5. State IIT Liability:      ',  sout
         write(*,2) '   6. SS Payroll Tax Liability: ',  ficaout
         if(mtr.eq.85) then
           write(*,*) 'Marginal Rates wrt  Earner'
         elseif(mtr.eq.86) then
           write(*,*) 'Marginal Rates wrt Secondary Earner'
         elseif(mtr.eq.11) then 
           write(*,*) 'Marginal Rates wrt Weighted Average Earnings'
         elseif(mtr.eq.17) then
           write(*,*) 'Marginal Rates wrt Self-Employment Income'
         elseif(mtr.eq.70) then
           write(*,*) 'Marginal Rates wrt Long-term Gains.'
         elseif(mtr.eq.56) then
           write(*,*) 'Marginal Rates wrt Mortgage and Other Deductions'
         else
           write(*,*) 'Marginal Rates for mtr code',mtr
         endif
         write(*,2) '   7. Federal Marginal Rate:    ',  frate
         write(*,2) '   8. State Marginal Rate:      ',  srate
         write(*,2) '   9. FICA Marginal Rate:       ',  ficar
         write(*,2) ' '
         write(*,*) 'Federal Tax Calculation:              Base        
     &+$1'
         write(*,2) '  10. Federal AGI               ',  d(2),c( 2)
         write(*,2) '  11. UI in AGI 1979+           ',  d(78),c(78)
         write(*,2) '  12. Social Security in AGI 84+',  d(79),c(79)
         write(*,2) '  13. Zero Bracket Amount       ',  d( 3),c( 3)
         write(*,2) '  14. Personal Exemptions       ',  d(83),c(83)
         write(*,2) '  15. Exemption Phaseout 1991+  ',  d(39),c(39)
         write(*,2) '  16. Deduction Phaseout 1991+  ',  d(34),c(34)
         write(*,2) '  17. Itemized Deductions       ',  d(24),c(24)
         if(c(208).gt.0d0)
     &   write(*,2) '      Sales tax deduction       ',  d(208),c(208)
         write(*,2) '      QBI deduction             ',  d(181),c(181)
         write(*,2) '  18. Federal Taxable Income    ',  d(29),c(29)
         write(*,2) '  19. Federal Regular Tax       ',  d(28),c(28)
         if(in(lawyr,2000,2001))
     &    write(*,21) '      (Excludes 2001 Rate Reduction Credit)'
         write(*,2) '  20. Exemption Surtax 1988-90  ',  d(174),c(174)
         write(*,2) '  21. General Tax Credit 1975-8 ',  d(51),c(51)
         write(*,2) '  22. Child Tax Credit 1998+    ',  d(81),c(81)
         write(*,2) '      Additional CTC            ',  d(93),c(93)
         if(lawyr.eq.2009.or.lawyr.eq.2010) then 
           write(*,2) '      Make Work Pay Crdt 2009-10',  d(94),c(94)
         endif
         write(*,2) '  23  Refundable Part           ',  d(93),c(93)
         write(*,2) '  24. Child Care Credit 1976+   ',  d(53),c(53)
         write(*,2) '      Tentative Elderly Credit  ',d(54),c(54)
         write(*,2) '  25. Earned Income Credit 1975+',  d(59),c(59)
         write(*,2) '  26. Alternative Min Income:   ',  d(69),c(69)
         write(*,2) '  27. AMT                       ',  d(70),c(70)
         if(lawyr.eq.2008) then 
           write(*,2) '     2008 Recovery Rebate     ',d(202),c(202)
         endif
         if(lawyr.eq.2006.and.d(86)+c(86).gt.0)
     &     write(*,2) '      Telephone Tax Refund      ',  d(86),c(86)
           write(*,2) '  28. Income Tax Before Credits ',  d(52),c(52)
           write(*,2) '      Total Credits             ',  d(58),c(58)
         if(lawyr.ge.2013)
     &     write(*,2) '      Net Investment Income Tax ',  d(173),c(173)
           write(*,2) '  29. FICA                      ',basefica,
     &                 paydisplay(c(75),c(175))
           write(*,2) '      Taxpayer share of FICA    ',tfica,
     &                 paydisplay(c(190),c(175))
         if(data(6).ne.0) then
           write(*,2)
           write(*,*) 'State Tax Calculation:      '
           write(*,2) '  30. Household Income          ',t(1),s(1)
           write(*,2) '  31. Rent                      ',t(2),s(2)
           write(*,2) '  32. AGI                       ',t(3),s(3)
           write(*,2) '  33. Exemptions                ',t(4),s(4)
           write(*,2) '  34. Standard Deduction        ',t(5),s(5)
           write(*,2) '  35. Itemized Deductions       ',t(6),s(6)
           write(*,2) '      Federal tax deduction     ',t(19),s(19)
           write(*,2) '  36. Taxable Income            ',t(7),s(7)
           write(*,2) '      Tax before credits        ',t(13),s(13)
           write(*,2) '      Bracket Rate              ',t(12),s(12)
           write(*,2) '  37. Property Tax Credit       ',t(8),s(8)
           write(*,2) '      Rent credit               ',t(20),s(20)
           write(*,2) '  38. Child Care Credit         ',t(9),s(9)
           write(*,2) '  39. EIC                       ',t(10),s(10)
           write(*,2) '      Energy|Fuel Credit        ',t(15),s(15)
           write(*,2) '      Child Tax Credit          ',t(16),s(16)
           write(*,2) '  40. Total Credits             ',t(11),s(11)
           write(*,2) '      Energy/Fuel credit        ',t(15),s(15)
           write(*,2) '      General/Food/Low Inc crd  ',t(17),s(17)
           write(*,2) '      AMT                       ',t(18),s(18)
         endif
         if(s(14).gt.0d0) then
           write(*,*) ' '
           write(*,2) '      Rebate                    ',t(14),s(14)
         endif
         if(lawyr.gt.2018) then 
           write(*,*) ' '
           write(*,*) 'TCJA 2018+'
           write(*,2) '  42. QBI Deduction             ',d(181),c(181)
         endif
         if(lawyr.ge.2013) then
           write(*,*) ' '
           write(*,*) 'Additional Medicare Taxes 2013+' 
           write(*,2) '  43. Net Investment Income Tax ',d(173),c(173)
           write(*,2) '  44. Medicare Tax on Earnings  ',d(180),c(180)
         endif
           write(*,*) ' '
         if(in(lawyr,2020,2021)) then
           write(*,*) 'CARES act 2020-1 only '  
           write(*,2) '  45. CARES Recovery Rebates    ',d(186),c(186)
         endif
         if(spec1d.ne.0.or.spec1c.ne.0)
     &     write(*,2) '  46. Optional returned value #1  ',spec1d,spec1c
         if(spec2d.ne.0.or.spec2c.ne.0)
     &     write(*,2) '  47. Optional returned value #2  ',spec2d,spec2c
      
c Only compare passes when the whole dollar goes to primary wages.
c Joint mtr=11 splits it by wages, equally if they sum to zero.
         primary = mtr.eq.85.or.(mtr.eq.11.and.(x(4).ne.2.or.
     &             (x(11).ne.0.and.x(12).eq.0)))
         primary = primary.and.int(extnd(54)).gt.0
c /comold/ holds the base /newshr/ values. Slots 53 and 54 are
c dollars. rchild (116) covers both child and dependent care,
c and rold (136) is the elderly credit rate in percentage points.
         rchild = d(116)
         rold = d(136)
         rcht = d(114)
         raddcr = d(144)
         reic = d(118)
         total = d(72)
c Only law60 subtracts rchild and rzbr. Later laws reuse slot
c 138 for other purposes, including AMT worksheet dollars.
         rzbr = 0d0
         if(lawyr.le.1976) then
            if(rchild.ne.0d0) rchild = -rchild
            if(d(138).ne.0d0) rzbr = -d(138)
         endif
c Law24 uses stepped care percentages and caps the refundable
c CTC. Use the actual changes in allowed credits and liability
c for the primary wage trial. Slot 240 is allowed Schedule R.
         if(lawyr.ge.2024.and.primary) then
            rchild = 100d0*(d(53)-c(53))
c Option 73 moves care out of slot 53 before the tax limit.
            if(extnd(73).gt.0d0) rchild = 100d0*(d(197)-c(197))
     &         *max(0d0,1d0-extnd(57))
            rold = 100d0*(d(240)-c(240))
            rcht = 100d0*(d(81)-c(81))
            raddcr = 100d0*(d(93)-c(93))
            if(int(extnd(88)).eq.1.and.lawyr.le.2025)
     &         reic = 100d0*(d(59)-c(59))
c A credit step can exceed line 7's display cap of 999 points.
            total = 100d0*(c(1)-d(1))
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
         write(*,2) '  Child Tax Credit:               ',  rcht
         write(*,2) '  Child Care Credit:              ',  rchild
         write(*,2) '  Refundable Part of CTC:         ',  raddcr
         write(*,2) '  Earned Income Credit:           ',  reic
c Law87 stores rsave and rxmp as fractions.
         write(*,2) '  Surtax on 15% bracket:          ',100d0*d(130)
         write(*,2) '  Exemption Surtax:               ',100d0*d(132)
         write(*,2) '  Unemployment Insurance:         ',  d(134)
         if(in(lawyr,1971,1981)) 
     &   write(*,2) '  Max Tax on Earned Income:       ',  d(140)
         write(*,2) '  Elderly Credit:                 ',  rold
         write(*,2) '  Percentage Std Deduction:       ',  rzbr
         write(*,2) '  Medicare tax on Unearned Income:',  d(167)
         write(*,2) '  Cares Recovery Rebates:         ',  d(187)
         write(*,2)
         write(*,*) 'Alternative Minimum Income Tax  '
         write(*,2) '  AMT Bracket Rate          ', d(99)*100
c The AMT multiplier is unset (zero) outside the AMT calculation.
         write(*,2) '  AMT Phaseout              ',
     &              d(99)*100d0*max(0d0,d(9)-1d0)
         write(*,2)
         if(d(119).eq.0) then 
           write(*,*) 'Only Regular Tax Relevant'
         else
           write(*,*) 'Only AMT Rate Relevant'
         endif
c Law79 also reports the difference from its analytical total.
         if(in(lawyr,1977,1986).and.primary) then
            total = frate
            if (abs(frate-d(72)).gt..01d0)
     &         write(*,2) '  Not in the parts above:   ', frate-d(72)
         endif
         write(*,2) '  Total Marginal Rate:      ', total
         write(*,2) '  FICA (selected mtr):      ',  ficar
         if(lawyr.ge.2024.and.primary) then
            write(*,*) 'Total uses the uncapped $1 wage change.'
         else if(.not.(in(lawyr,1977,1986).and.primary)) then
            write(*,*) 'Total uses the analytical wage rate.'
            write(*,*) 'Credit limits can make components overlap.'
         endif
         if(specitem) then 
            write(*,*)' This taxpayer takes the standard deduction'
            write(*,*)' on the Federal return, although itemizing'
            write(*,*)' would lower Federal tax. It saves them'
            write(*,*)' more state tax.'
         endif
      elseif(idtl.eq.6) then 
         if(data(6).eq.1d0) write(*,'(18a8)') lab3
         write(*,100) statenum(int(data(6))),int(c(74)),
     &     (int(s(i)),i=3,15),law,int(data(6))
      endif
      if(idtl.eq.5.and.x(1).lt.0) then
         write(*,*)' data' 
         write(*,800) (int(data(i)),i=1,220)
         write(*,*)' comnew'
         write(*,800) (int(d(i)),i=1,220)
800      format(/22(10i8/)///)
      endif
100   format(a8,14i8)
2     format( 3x,a31,f12.2,1x,f12.2)
6     format( 3x,a32,a30)
21    format( 3x,a43)
3     format( 3x,a31,i11)
5     format( 3x,a31,i11,8x,a20)
213   format(a14,",",2(i8,","),6(f14.2,","),f14.2,",",a)
200   format(a,",",2(i0 ,","),50( f0 .2,","),a8)
      return
      end

c Schedule SE can leave an exact half cent (46175 * .153).
c Round ties up for display only, allowing for roundoff when
c adding OASDI and Medicare. Rates use the unrounded amounts.
      double precision function paydisplay(amount,setax)
      implicit double precision(a-h,o-z)
      paydisplay=amount
      if(setax.le.0d0) return
      cents=100d0*amount
      if(abs(mod(cents,1d0)-.5d0).le.min(.01d0,4d0*spacing(cents)))
     &   paydisplay=(aint(cents)+1d0)/100d0
      end
