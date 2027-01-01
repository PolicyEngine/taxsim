      double precision function nefedtax(d,c)
c Option 79 shifts Nebraska law, not the federal return.
c law60 through 1976 and law79 in 1977-86 save tax before
c credits in c(52). c(137) is pzbr in law60, unused in law79.
c Include the separate add-on minimum tax through 1982.
c From 1987 c(137) holds tax before credits, including AMT
c from 2000. Retirement distribution tax is always separate.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      iyr=int(d(101))
      if(iyr.lt.1987) then
         nefedtax=c(52)+d(42)
         if(iyr.le.1982) nefedtax=nefedtax+c(63)
      else
         nefedtax=c(137)+d(42)
      endif
      if(iyr.lt.2000) nefedtax=nefedtax+c(70)
      end

      subroutine nefedcap(d,c,law,agidec,statax)
c LB240 secs. 2, 7 (1993). Form 1040N Federal Tax Liability
c Worksheet. Apply after nonrefundable credits, before refunds.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      double precision nefedtax
      adj=0d0
      tol=0d0
c Line 27 instructions first use net adjustments in 2012.
      if(law.ge.2012) then
c A negative refund step can still raise net adjustments.
         adj=-agidec
         ssdec=agidec-d(22)
         if(ssdec.gt.0d0.and.c(79).gt.0d0) then
c Remove only the marker's effect on taxable Social Security
c from the share deducted, including partial exemptions.
            offset=c(2)-cleanfagi(d,c)
            if(offset.gt.0d0)
     &         adj=adj+(offset-.001d0)*(ssdec/c(79))
            tol=childtol(d,c,law,.false.,agidec)
         endif
      endif
      if(adj.ge.5000d0-tol) return
c 1996 Form 1040N line 25 includes federal AMT and IRA tax.
      fedlim=nefedtax(d,c)
      statax=max(0d0,min(statax,fedlim))
      return
      end

      subroutine netax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call netax77(d,c,statax,law)
      elseif(law.ge.2024) then
         call netax24(d,c,statax,law)
      endif
      return
      end

      subroutine netax24(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)     
      parameter(last=2025,las=1)                                  
      logical in,refund
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)      
      namelist/ne28/chcrref,chcrno,gcred,ocred,statax1,statax2
      namelist/ne28a/agi,chcrno,fedcare,perc2,frac2,chcrref,credno
      dimension d(255),c(255)                                           
      dimension cred(2024:last)                                 
      dimension st(3,2024:last),addst(3,2024:last)                                       
      dimension tabs(3,4,2024:last)
      dimension tabh(2,4,2024:last),tabj(2,4,2024:last)                      

c Nebraska Personal Exemption Credit form 1040N page 2 in 2022                     
      data cred/ 166.d0, 171d0/

c Standard deduction from page 1 of tax form in 2022                                                        
      data st/                                                                  
     4          8350d0,16700d0,12250d0,
     5          8600d0,17200d0,12600d0/

c calculate from first difference of stdded with 1 or 0 boxes checked
      data addst/                                                               
     4          1950d0,1600d0,1950d0,
     5          2000d0,1650d0,2000d0/
                                                                           
c 1040N line 15 Tax Calculation Schedule. Single and separate
c filers share the same lower bounds, base amounts and rates.
      data tabs/
     4 0,0,2.46d0,3900,95.94d0,3.51d0,
     & 23370,779.34d0,5.01d0,37670,1495.77d0,5.84d0,
     5 0,0,2.46d0,4030,99.14d0,3.51d0,
     & 24120,804.30d0,5.01d0,38870,1543.28d0,5.20d0/
      data tabj/
     4 7790,2.46d0,46760,3.51d0,75340,5.01d0,1d20,5.84d0,
     5 8040,2.46d0,48250,3.51d0,77730,5.01d0,1d20,5.20d0/
      data tabh/
     4 7270,2.46d0,37400,3.51d0,55850,5.01d0,1d20,5.84d0,
     5 7510,2.46d0,38590,3.51d0,57630,5.01d0,1d20,5.2d0/

      dimension ssbdeda(3,2021:2023)
      data ssbdeda/ 
     &  4460,59960,.4d0, 45790,61760,.4d0, 49310,66510,.6d0/
       
      fagi=c(2)-.002d0                              
      mst = int(d(2))                                                        
      rt = 0.                                                                   
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      agi=c(2)         
      ic68=int(c(68))

c Social Security Income in agi for 2015-2020                                   
      agi=agi-d(22)
      ms=int(d(7)) 
      if(in(law,2021,2023)) then 
         if(mst.eq.2) then 
            if(agi.lt.ssbdeda(2,law)) ssbded=c(79)*ssbdeda(3,law)  
         else
            if(agi.lt.ssbdeda(1,law)) ssbded=c(79)*ssbdeda(3,law)
         endif                       
      elseif(law.ge.2024) then
         ssbded=c(79)
      endif
c 77-2716.01(4), 1040N line 8. All the state income tax in federal
c deductions comes off, even the part over the federal limit. An
c elected sales tax stays.
      sttax=d(50)
      if(c(208).gt.0d0) sttax=0d0
      xitded=max(0d0,c(24)-sttax)*c(26)
c 1040N uses the joint deduction and rates after the SS test.
      if(mst.eq.4.and.mstsurv(mst).eq.5) mst=2
      nfile = int(filing(mst,1.,2.,3.,2.))
      nblind = int(d(09)+d(10))                                         
      stded = st(nfile,law)/sep+addst(nfile,law)*nblind                    
c 1040N line 6. The separate Schedule 1-A deduction is in c(221).
c Option 79 can select a federal year that clears c(3) on Schedule A.
      if(d(105).gt.0d0) stded=min(stded,
     &   merge(c(177),c(3),c(26).gt.0d0))
      deduc=stded
      if(int(c(26)).eq.1) deduc=max(xitded,stded)
      taxinc=max(0d0,agi-deduc-ssbded)
      if(mst.eq.1.or.sep.eq.2) then
c Social Security cancels in line 14. Only the dividend marker
c itself can remain, in the same dollars as the federal inputs.
         iyr=int(d(101))
         divoff=0d0
         if(iyr.ge.1987.and.iyr.ne.2001.and.iyr.ne.2002)
     &      divoff=eicdiv()
         lawst=iyr+int(extnd(79))
         if(lawst.gt.last) then
            if(int(extnd(21)).gt.1) lawst=int(extnd(21))
            divoff=divoff*xndxa(last)/xndxa(lawst)
         endif
         taxinc=max(0d0,taxinc-divoff)
c Each band includes its upper endpoint. Accumulate unrounded
c tax for a continuous schedule unless option 88 selects the
c printed bases, which round to cents at each bracket.
         tol=childtol(d,c,law,.false.,deduc)
         taxbc=0d0
         n=1
         do i=2,4
            if(taxinc-tabs(1,i,law).le.tol) exit
            width=tabs(1,i,law)-tabs(1,n,law)
            taxbc=taxbc+tabs(3,n,law)*width/100d0
            n=i
         enddo
         if(int(extnd(88)).eq.1) taxbc=tabs(2,n,law)
         taxbc=taxbc
     &        +tabs(3,n,law)*(taxinc-tabs(1,n,law))/100d0
c Round a half-cent tie up on output, even after the tax is
c added to other items on Schedule A. Retain fractional cents.
         cents=100d0*taxbc
         err=64d0*spacing(cents)
         if(abs(mod(cents,1d0)-.5d0).le.err)
     &      taxbc=(.5d0*anint(2d0*cents)+err)/100d0
         rt=tabs(3,n,law)/100d0
      elseif(mst.eq.2) then
         call look(tabj(1,1,law),taxinc,4,n,taxbc,1d0,0.0d0,rt,d)             
      elseif(mst.eq.4) then
         call look(tabh(1,1,law),taxinc,4,n,taxbc,1d0,0d0,rt,d)               
      endif      

c Nebraska Personal Exemption Credit                                                      
      gcred=cred(law)*(d(7)+d(8))
      if(d(105).gt.0d0.and.d(101).ge.2005d0) gcred=0d0

c elderly credit                                                                
      ocred=c(54)                                                        

c Form 2441N line 7 uses federal AGI before Nebraska adjustments.
c Keep the CSV dividend marker out of the eligibility and rate tests.
c Form 1040N takes whole dollars (option 88), a half rounded up.
      careagi=cleanfagi(d,c)
      tol=childtol(d,c,law,.false.,0d0)
      if(int(extnd(88)).ne.0) then
         careagi=wdollar(careagi,d)
         refund=careagi.le.wdollar(29000d0,d)
c A projected limit rounds to whole dollars too.
         tol=.5d0/stflate(d)
      else
         careagi=wcent(careagi,d)
         refund=careagi.le.wcent(29000d0,d)
      endif
      if(.not.refund) then
c Neb. Rev. Stat. 77-2715.07(2)(a) uses the allowed credit.
c Option 57 is already in c(53). Option 73 moves it to refunds.
         fedcare=c(53)
         if(extnd(73).gt.0d0) then
            fedcare=c(197)*max(0d0,1d0-extnd(57))
         elseif(int(d(101)).le.1986) then
c Under option 79, law60 and law79 save the tax-limited amount.
            fedcare=c(176)
         endif
         chcrno=.25d0*fedcare
      else
         chcrno=0
      endif
      credno=min(taxbc,chcrno+gcred+ocred)

c refundable child and dependent care expenses credit

      num6=ndeplt(6,d)
c 2024 Form 1040N line 46, child care tax credit for parent or legal
c guardian (Neb. Rev. Stat. 77-7203): only for a child 5 or younger
c in licensed or subsidized child care (childcare expenses here) or
c when total household income (federal MAGI, here federal AGI) is at
c or below the poverty level. $2,000 per child to $75,000 of income,
c $1,000 per child to $150,000. povertf counts additional persons.
      povert=povertf(law,ic68-1)
      chcr46=0
      if(d(64).gt.0.or.fagi.le.povert) then
         if(fagi.le.75000) then
            chcr46=2000*num6
         elseif(fagi.le.150000) then
            chcr46=1000*num6
         endif
      endif
      if(extnd(30).lt.1) chcr46=0
      if(refund) then
c Form 2441N uses federal qualifying expenses before the tax
c limit. Keep the federal year under option 79 and the option
c 49 omissions in c(204). Law87 and law24 apply option 57.
         iyr=int(d(101))
         frac1=cdccrate(iyr,careagi,tol)
         if(iyr.le.1981) frac1=.2d0
         fedcare=frac1*c(204)
         if(iyr.ge.1987)
     &      fedcare=fedcare*max(0d0,1d0-extnd(57))
         perc2=100d0-10d0*phaseunits(careagi,22000d0,1000d0,tol)
         frac2=perc2/100d0
         chcrref=fedcare*frac2
         if(int(extnd(30)).eq.128) write(*,ne28a)
c The parent or guardian credit has its own under-six test.
         chcrref=chcrref+chcr46
      else
         chcrref=chcr46
      endif

      statax1=max(taxbc-credno,0.0d0)

c 2006 a Nebraska Earned Income Credit - refundable                             
      earncr = .1d0*c(59)                                                               
      credref=chcrref+earncr
      chcr=chcrref+chcrno
      statax2=statax1
      call nefedcap(d,c,law,d(22)+ssbded,statax2)
      statax=statax2 - credref
      credit=credref+credno
      if(int(extnd(30)).eq.128) write(*,ne28)
      return                                                                    
      end                                                                       
