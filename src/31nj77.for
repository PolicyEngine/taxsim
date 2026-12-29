      subroutine njtax77(d,c,statax,law)
c 2025 guessed at retmaxa
      implicit double precision(a-h,o-z)
      parameter(last=2025,las=1)
      integer sep
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      logical replay
      logical in,notax,senior,separate,njeicwaiver,njsepnotax,split,
     &   whole,pair
      dimension d(255),c(255)
      dimension penex99(7,1999:2003),penex17(7,2017:2020)
      dimension taxnoa(1993:2001)
      dimension tab7790(2,3),tab91(2,6,2),tab9103(2,6,2)
      dimension rate(6,2,1993:1996)
      dimension tab04(2,7,2),tab09(2,9,2)
      dimension tab15(2,8,2015:last,2)
      dimension tabown(2,3),tabrnt(2,3)
      dimension child22(2,6,2022:last)
      dimension rent06(2,5),propmin(1996:last)
      dimension procen(1996:last)
      dimension dedmin(1996:last)
      dimension chcr18(2,6),chcr21(2,6)
      dimension eicrt(2000:last)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/data51/d51
      common/calc/
     &hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,
     &fedtax,rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      dimension retmaxa(1977:last)
      data retmaxa/23*5000d0,6250d0,7500d0,8750d0,
     3 14*10000d0,20000d0,30000d0,40000d0,5*50000d0,
     4 las*50000d0/
      data penex99/
     9  7500d0, 10000d0, 5000d0,2* 7500d0, 5000d0, 7500d0,
     &  9375d0, 12500d0, 6250d0,2* 9375d0, 6250d0, 9375d0,
     1 11250d0, 15000d0, 7500d0,2*11250d0, 7500d0,11250d0,
     2 13125d0, 17500d0, 8750d0,2*13125d0, 8750d0,13125d0,
     3 15000d0, 20000d0,10000d0,2*15000d0,10000d0,15000d0/
      data penex17/
     7 30000d0, 40000d0,20000d0,2*30000d0,20000d0,30000d0,
     8 45000d0, 60000d0,30000d0,2*45000d0,30000d0,45000d0,
     9 60000d0, 80000d0,40000d0,2*60000d0,40000d0,60000d0,
     & 75000d0,100000d0,50000d0,2*75000d0,50000d0,75000d0/  
      
      data tabown/
     & 20000d0,3250d0,50000d0,2600d0,1.d20,1857d0/
      data tabrnt/
     & 20000d0,1750d0,50000d0,1400d0,1.d20,1000d0/
     
      data taxnoa/3000d0,5*7500d0,3*10000d0/
 
      data tab7790/20000.d0,2.0d0,50000.d0,2.5d0,1.e20, .0d0/

      data tab91/
     s   20000.d0,  2.0d0,   35000.d0, 2.5d0, 40000.d0,  5.0d0,
     &   75000.d0,  6.5d0,      1.e20, 7.0d0,     1d20,  7.0d0,
     &   20000.0d0, 2.0d0,  50000.0d0, 2.5d0, 70000.0d0, 3.5d0,
     &   80000.0d0, 5.0d0, 150000.0d0, 6.5d0,     1.e20, 7.0d0/

      data rate/
     3 2.0d0, 2.500d0, 5.000d0, 6.500d0, 7.000d0, 0.00d0,
     m 2.0d0, 2.500d0, 3.500d0, 5.000d0, 6.500d0, 7.00d0,
     4 1.9d0, 2.375d0, 4.750d0, 6.175d0, 6.650d0, 0.00d0,
     m 1.9d0, 2.375d0, 3.325d0, 4.750d0, 6.175d0, 6.65d0,
     5 1.7d0, 2.125d0, 4.250d0, 6.013d0, 6.580d0, 0.00d0,
     m 1.7d0, 2.125d0, 2.975d0, 4.250d0, 6.013d0, 6.58d0,
     6 1.4d0, 1.750d0, 3.500d0, 5.525d0, 6.370d0, 0.00d0,
     m 1.4d0, 1.750d0, 2.450d0, 3.500d0, 5.525d0, 6.37d0/

      data tab04/
     &   20000.0d0, 1.4d0  ,  35000.0d0,  1.75d0, 40000.0d0, 3.5d0,
     &   75000.0d0, 5.525d0,  500000.0d0, 6.37d0, 1.e20,     8.97d0,
     &   1d21,0d0,
     &   20000.0d0, 1.4d0  ,  50000.0d0 , 1.75d0 , 70000.0d0, 2.45d0,
     &   80000.0d0, 3.5d0  , 150000.0d0 , 5.525d0,500000.0d0, 6.37d0,
     &       1.e20, 8.97d0/
      data tab09/
     &   20000.0d0, 1.4d0  ,  35000.0d0 , 1.75d0 , 40000.0d0, 3.5d0,
     &   75000.0d0, 5.525d0, 400000.0d0 , 6.37d0 ,500000.0d0, 8.0d0,
     & 1000000.0d0,10.25d0 ,       1.e20,10.75d0 ,2*1d20,
     &   20000.0d0, 1.4d0  ,  50000.0d0 , 1.75d0 , 70000.0d0, 2.45d0,
     &   80000.0d0, 3.5d0  , 150000.0d0 , 5.525d0,400000.0d0, 6.37d0,
     &  500000.0d0, 8.0d0  ,1000000.0d0 ,10.25d0 ,     1.e20,10.75d0/

       data tab15/
c Single
     5  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     5 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,    1d20, 0.000,
     6  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     6 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,    1d20, 0.000,
     7  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     7 500000., 6.37,   1.d20, 8.97,    1d20, 0.00,    1d20, 0.d00,
     8  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     8 500000., 6.37,5000000., 8.97,   1.d20,10.75,    1d20, 0.000,
     9  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     9 500000., 6.37,5000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     &  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     & 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     1  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     1 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     2  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     2 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     3  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     3 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     4  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     4 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     5  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     5 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
c Joint
     5  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     5 150000., 5.525, 500000., 6.37,   1.d20, 8.97,    1d20, 0.00,
     6  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     6 150000., 5.525, 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,
     7  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     7 150000., 5.525, 500000., 6.37,   1.e20, 8.97,    1d20, 0.00,
     8  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     8 150000., 5.525, 500000., 6.37,5000000., 8.97,   1.d20,10.75,
     9  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     9 150000., 5.525, 500000., 6.37,5000000., 8.97,   1.d20,10.75,
     &  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     & 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     1  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     1 150000., 5.250, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     2  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     2 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     3  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     3 150000., 5.530, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     4  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     4 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     5  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     5 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75/

c P.L. 2007 c.111. Reductions from the $350 tenant rebate.
      data rent06/20000d0,0d0,35000d0,50d0,50000d0,150d0,
     &            100000d0,270d0,1d20,270d0/
      data propmin/25.d0, 37.5d0, 27*50.d0,las*50.d0/
      data procen/  .5d0,  .75d0, 27* 1.d0,las* 1.d0/
c Property Tax Deduction on Worksheet H on NJ-1040 instructions
      data dedmin/
     & 2500.d0,5625.d0,20*10000.d0,7*15000.d0,las*15000.d0/

      data chcr18/ 20000.d0,.5d0, 30000.d0,.4d0,40000.d0,.3d0,
     &             50000.d0,.2d0, 60000.d0,.1d0,1.d20,   .0d0/
      data chcr21/ 30000.d0,.5d0, 60000.d0,.4d0,90000.d0,.3d0,
     &            120000.d0,.2d0,150000.d0,.1d0,1.d20,   .0d0/
      data child22/30000.d0,500.d0,40000.d0,400.d0,50000.d0,300.d0,
     &             60000.d0,200.d0,80000.d0,100.d0,1.d20,0.d0,
     &             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     &             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
     4             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     4             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
     5             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     5             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0/
c NJEITC on form NJ-1040
      data eicrt/.1d0,.15d0,.175d0,5*.2d0,.225d0,.25d0,5*.2d0,.3d0,
     & 2*.35d0,.37d0,.39d0,5*.4d0, las*.4d0/
c Option 49 restores the state dividend, including the mill.
      fdiv=.001d0
      if(ispuf) fdiv=0d0
      replay=.false.
      go to 1
c The qualifying return already removed the mill before nlaw.
      entry njreplay77(d,c,statax,law,divmark)
      fdiv=divmark
      replay=.true.
1     continue
      sep=1
      child=0d0
      refno=0d0
      chcrref=0d0
      chcrnref=0d0
      mst=int(d(2))
c Separate filers with dependents retain the separate rate schedule.
      if(law.eq.2020.and.d(3).eq.2d0) mst=6
      retoth=0d0
      tie=0d0
      penex=0d0
      if(mst.eq.3.or.mst.eq.6) sep=2
      m=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) m=2
      if(law.eq.2020.and.mst.eq.5) m=2
      rescr=0d0
c rate and breakpoint modifications
      if(in(law,1977,1982)) then 
        tab7790(2,3)=2.5d0
      elseif(in(law,1983,1990)) then 
c P.L. 1982, c.229: 3.5% over $50,000 from 1983.
         tab7790(2,3)=3.5d0
      elseif(in(law,1991,2003)) then 
         do mm=1,2
            do i=1,6
               tab9103(1,i,mm)=tab91(1,i,mm)
               tab9103(2,i,mm)=rate(i,mm,itwn(law,1993,1996))
            enddo
         enddo
      endif
c AGI
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
c A loss in one category can't reduce another, N.J.S.A. 54A:5-2.
c From 1987 federal Schedule E, c(8), nets S corporation income
c with rents and royalties. Before that it leaves S corporations
c out. Only from 1987 does option 86 replace Schedule E.
c Option 49 at 213 leaves S corporation income out.
      scorp=0d0
      proper=c(8)
c NJ treated S corporations as C corporations through 1993.
      if(int(extnd(49)).ne.213.and.
     &   (int(d(101)).lt.1987.or.extnd(86).le.0d0)) then
         if(law.ge.1994) scorp=d(213)
         if(int(d(101)).ge.1987) proper=c(8)-d(213)
      endif
c Net gains count in full, N.J.S.A. 54A:5-1(c). c(6) is only the
c federal share of them before 1987.
      gain=c(5)
      wages=max(0d0,d(11))
      agi=wages+d(12)+d(14)+max(0.0d0,d17)+d(18)+
     & d(19)+d(23)+d(24)+max(0.0d0,gain)+
     & max(0.0d0,proper)+max(0d0,scorp)+d(20)+d(72)+d(27)+
     & max(0.0d0,d(21))
       ti=agi

c Pension Exclusion
c Cap by year and filing status, N.J.S.A. 54A:6-10(b)(1)
      penmax=0d0
      if(law.le.2003)       penmax=penex99(mst,max(law,1999))
      if(in(law,2004,2016)) penmax=penex99(mst,2003)
      if(in(law,2017,last)) penmax=penex17(mst,min(law,2020))
c 2005-2020: none if gross income is over $100,000, 54A:6-10(b)(2).
c Compare whole cents without TAXSIM's $.001 dividend. A couple
c with a split pension rounds all lines or none (2017 instructions,
c p. 13; 2018-20, p. 4). From 2017 only the pension of the spouse
c who is 62 or older counts.
c The 2021 partial bands (P.L.2021, c.129) are in njtax21.
      pair=law.ge.2017.and.mst.eq.2.and.
     &   max(d(205),d(206)).ge.62d0.and.
     &   min(d(205),d(206)).ge.55d0.and.min(d(205),d(206)).lt.62d0
      split=pair.and.ownpension(d).gt.0d0
      whole=split.and.int(extnd(88)).gt.0
      gross=merge(wdollar(agi-fdiv,d),wcent(agi-fdiv,d),whole)
      if(law.ge.2005.and.gross.gt.100000d0) penmax=0d0

c Retirement Income Exclusion
c Other income up to the unused cap, 54A:6-15(a); NJ-1040 Worksheet D
      if(max(d(205),d(206)).ge.62d0) then
         pension=d(20)+d(72)
         eligible=pension
         if(split.or.(pair.and.pension.gt.0d0)) then
            call penalloc(d,pension,55,pent,pens)
            eligible=pent
            if(d(205).lt.62d0) eligible=pens
         endif
         penex=min(penmax,eligible)
         unused=max(0d0,penmax-penex)
c Worksheet D counts the same S share as gross income.
         earned=wages+max(0d0,d17)+max(0d0,scorp)
c With option 88 it adds lines that are already in dollars.
         if(whole) earned=wdollar(wages,d)+
     &      wdollar(max(0d0,d17),d)+wdollar(max(0d0,scorp),d)
         earned=merge(wdollar(earned,d),wcent(earned,d),whole)
c Only income not already excluded; NJ-1040 line 29 is not negative
         agip=max(0d0,agi-penex)
c Line 28b leaves out the younger spouse's pension and earnings. It
c leaves out the mill too, which comes off before the tax below.
         if(split) then
            agip=max(0d0,agi-fdiv-pension-younger(d))
         elseif(eligible.lt.pension) then
c Only the marginal pass gives this couple a pension. Its younger
c half stays taxed. The limits stay in cents, except the filing
c limit with option 88.
            agip=max(0d0,agi-pension)
            tie=wcent(penex,d)-penex
            if(int(extnd(88)).gt.0) tie=(agi-fdiv-penex)-
     &         (wdollar(agi-fdiv,d)-wdollar(penex,d))
         endif
         if(earned.gt.3000d0) agip=0d0
         retoth=min(unused,agip)
c Rates need full precision. Round only for the filing limit and
c the bands of the care credit.
         if(split) form=formnj29(agi-fdiv,penex,agip,penmax,d)
      endif
c Special Exclusion for those never eligible for SS Bens
c We guess that if no SS by age 72, they are not eligible.
      spcexc=0d0
c      retspec=0d0
c      if(law.ge.2005.and.d(91).le.0d0) then
c         if(d(205).ge.72d0) retspec=3000d0
c         if(d(206).ge.72d0) retspec=retspec+3000d0
c         if(c(79).le.0d0) then
c            eli = 0.d0
c            if(mst.eq.2) then
c               if(d(206).ge.72) eli = 1.d0
c            else
c               if(d(205).ge.72) eli = 1.d0
c            endif
c            spcexc = eli * 6000.d0
c            if(mst.eq.1) spcexc = eli * 3000.d0
c         endif
c      endif
      agi=agi-penex-spcexc-retoth
      agip=max(0d0,agi) 

c Exemptions
c NJ-1040 lines 10 and 11 require federal dependents.
      deps=d(8)
      if(d(105).gt.0d0.and.d(101).ge.2005d0.and.
     &   int(extnd(49)).ne.105) deps=0d0
      exemp=1000d0*(max(1d0,d(7))+deps+d(9)+d(10))
      if(law.ge.1991) exemp=exemp+deps*500d0

c Itemized deductions
      edical=d(47)+d(48)+d(49)
      edical=max(0d0,edical-.02*agip)

c Taxable Income with no property tax deduction

      abld=busloss(law,d17,scorp)
      taxic=agi-exemp-edical-abld
      taxic=max(taxic,0d0)
c Keep the continuous tax and rate calculation. For the form,
c remove the mill before computing the medical deduction.
      smooth=taxic
      agi=agi-fdiv
c The unused exclusion cannot take income below zero.
      if(retoth.gt.0d0) agi=max(0d0,agi)
      edical=max(0d0,d(47)+d(48)+d(49)-.02d0*max(0d0,agi))
      taxinc=max(0d0,agi-exemp-edical-abld)
c Option 88 taxes the form income without the mill. So does a
c couple with a split pension, for the tax and for Worksheet H.
c The care credit goes by the same income.
      if(int(extnd(88)).eq.1.or.split) then
         taxic=taxinc
         smooth=taxinc
      endif

c N.J.S.A. 54A:2-4. Compare gross income in cents so the
c dividend adjustment cannot put a nonfiler above the threshold.
      gross=wcent(agi-tie,d)
      if(split) gross=form
      notax=.false.
      if(sep.eq.2) then
         notax=njsepnotax(law,gross)
      else
         thres=taxnoa(max(1993,min(law,2001)))
         if(m.eq.2.or.mst.eq.5) then
            if(law.eq.2000) thres=15000d0
            if(law.ge.2001) thres=20000d0
         endif
         notax=gross.le.thres
      endif

c Home tax and the tax share of rent paid by this filer.
      ptax=d51+.18d0*d(160)
c Mixed claims prorate flat amounts by time in each home.
c Without dates assume equal periods as owner and tenant.
      owner=0d0
      if(d51.gt.0d0) owner=1d0
      if(d51.gt.0d0.and.d(160).gt.0d0) owner=.5d0
      senior=d(9)+d(10).gt.0d0
      pcred=0d0
      if(in(law,1985,1989).and.ptax.gt.0d0) then
c P.L. 1985 c.304 sec. 8 and NJ-1040-H. Spouses filing
c separately each get half the nonfiler refund.
         if(notax) then
            pcred=(65d0*owner+35d0*(1d0-owner))/sep
         else
c Secs. 3-5. Only full-year owners or tenants get a minimum.
c These are statutory floors on either setting of option 88.
c tablk uses strict upper bounds, so include the final cent.
            y=wcent(taxinc,d)-.01d0
            pded=ptax
            if(d(160).eq.0d0) then
               pded=max(ptax,tablk(tabown,3,y,d)/sep)
            elseif(d51.eq.0d0) then
               pded=max(ptax,tablk(tabrnt,3,y,d)/sep)
            endif
c Sec. 6 refunds only the excess at the lowest tax rate.
            pcred=.02d0*max(0d0,pded-taxic)
            taxic=max(0d0,taxic-pded)
            taxinc=max(0d0,taxinc-pded)
         endif
c Secs. 13 and 15. The refundable tenant credit is in addition
c to either the nonfiler refund or the deduction and its excess.
c Prorate for time renting, then split between separate returns.
         if(d(160).gt.0d0) then
            rentamt=65d0
            if(senior) rentamt=100d0
            pcred=pcred+rentamt*(1d0-owner)/sep
         endif
      elseif(law.le.1984) then
c The 1977 Division of Taxation report, p. 25, uses equalized
c home value and the municipal effective rate. Neither is an
c input, so $65 is a proxy for the owner rebate.
         if(d51.gt.0d0) then
            pcred=65d0
c P.L. 1976 c.47, N.J.S.A. 54A:4-3. A tenant gets $65, or
c $100 at 65 or older. Only tenants qualify for this credit.
         else if(d(160).gt.0d0) then
            pcred=65d0
            if(d(9).gt.0d0) pcred=100d0
            pcred=pcred/sep
         endif
      endif

c Calculate tax assuming property tax will be credit
      if(law.le.1990) then
        call look(tab7790,taxic,3,n,statax,1d0,0d0,rt,d)
      endif
      if(in(law,1991,2003)) then
         call look(tab9103(1,1,m),taxic,6,n,statax,1d0,0d0,rt,d)
      elseif(in(law,2004,2008).or.in(law,2010,2014)) then
         call look(tab04(1,1,m),taxic,7,n,statax,1d0,0d0,rt,d)
      elseif(law.eq.2009) then
         call look(tab09(1,1,m),taxic,9,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2015) then
         call look(tab15(1,1,law,m),taxic,8,n,statax,1d0,0d0,rt,d)
      endif
      if(notax) then
         statax=0
      endif
      taxbc=statax

c Homestead Property Tax Rebate. For spouses sharing a home,
c reconstruct joint payments from equal shares and assume no
c other spouse income. Apply the separate share after the caps.
      ylim=35000d0
      if(m.eq.2.or.mst.eq.5.or.sep.eq.2) ylim=70000d0
      if(in(law,1990,2002).and.ptax.gt.0d0.and.
     &   gross.le.100000d0) then
c P.L. 1990 c.61 secs. 3-5. All ages qualify in 1990.
c The FY93 budget (P.L. 1992 c.40) restricts 1991 claims.
         if(law.eq.1990.or.senior) then
            ownmin=150d0
            rentmin=65d0
            if(gross.gt.70000d0) then
               ownmin=100d0
               rentmin=35d0
               if(law.eq.1999) rentmin=40d0
            endif
c P.L. 2001 c.159 applies from tax year 2000.
            if(law.ge.2000) rentmin=100d0
            pcred=owner*ownmin+(1d0-owner)*rentmin
            if(gross.le.ylim) then
               cap=500d0
               if(law.eq.2000) cap=750d0
               if(law.ge.2001) cap=775d0
               xcess=ptax*sep-.05d0*gross
               pcred=max(pcred,min(cap,xcess))
            endif
         else
c P.L. 1999 c.63 extends the tenant ceiling for 1998 claims.
            if(gross.le.40000d0) pcred=owner*90d0
            if(law.ge.1998.or.gross.le.40000d0) then
               rentamt=30d0
               if(law.eq.1999) rentamt=40d0
               if(law.ge.2000) rentamt=100d0
               pcred=pcred+(1d0-owner)*rentamt
            endif
         endif
         if(int(extnd(88)).eq.1) pcred=dnint(pcred)
         pcred=pcred/sep
      elseif(in(law,2003,2008).and.ptax.gt.0d0) then
c P.L. 2004 c.40 secs. 4-6. Prorate 2003 mixed claims.
c From 2004 only the tenant application accompanies NJ-1040.
c Assume a filer reporting rent rented on October 1 and supplied
c annual rent for that claim.
         if(law.ge.2004.and.d(160).gt.0d0) owner=0d0
         if(law.eq.2003.and.owner.gt.0d0) then
            paid=d51*sep/owner
            xcess=paid-.05d0*gross
            if(int(extnd(88)).eq.1) xcess=dnint(xcess)
            if(senior.and.gross.le.70000d0) then
               pcred=twn(xcess,1000d0,1200d0)
            elseif(gross.le.125000d0) then
               pcred=twn(xcess,600d0,800d0)
            elseif(gross.le.200000d0) then
               pcred=500d0
            endif
            pcred=owner*min(paid,pcred)
         endif
         if(d(160).gt.0d0.and.gross.le.100000d0) then
c Tenant appropriations for FY06-10 (P.L. 2005 c.132, 2006
c c.45, 2007 c.111, 2008 c.35 and 2009 c.68).
            rentamt=0d0
            if(senior) then
               rentamt=150d0
               cap=825d0
               if(law.ge.2006) then
                  rentamt=160d0
                  cap=860d0
               endif
c The 2006 senior amounts are minimum rebates.
               if(law.eq.2006) rentamt=max(rentamt,
     &            350d0-tablk(rent06,5,gross-.005d0,d))
c TR-1040 line 9 reports zero below the filing requirement.
c FY09 and FY10 use $70,000 for all senior tenant claims.
               y=gross
               if(law.ge.2006.and.notax) y=0d0
               if(law.ge.2007) ylim=70000d0
               if(y.le.ylim) then
                  xcess=.18d0*d(160)*sep/(1d0-owner)-.05d0*y
                  if(int(extnd(88)).eq.1) xcess=dnint(xcess)
                  rentamt=twn(xcess+50d0,rentamt,cap)
               endif
            elseif(law.eq.2003) then
               rentamt=150d0
            elseif(law.le.2005) then
               rentamt=75d0
            elseif(law.eq.2006) then
c Interpolate the ordinary tenant chart unless option 88
c requests its printed steps, inclusive of the last cent.
               y=gross
               if(int(extnd(88)).eq.1) y=y-.005d0
               rentamt=350d0-tablki(rent06,5,y,d)
            elseif(law.eq.2007) then
               rentamt=80d0
            endif
            pcred=pcred+(1d0-owner)*rentamt
         endif
         pcred=pcred/sep
      endif

c N.J.S.A. 54A:3A-17 to -20. The homestead rebate is separate
c from the choice between a deduction and a refundable credit.
c Only elderly, blind or disabled nonfilers can claim the credit.
      separate=sep.eq.2.or.d(3).eq.2d0
      tibase=taxinc
c Whole dollars: round each category, then the share of the loss.
      abldw=0d0
      if(whole.and.abld.gt.0d0) abldw=wdollar(busloss(law,
     &   wdollar(d17,d),wdollar(scorp,d)),d)
      if(law.ge.1996.and.ptax.gt.0d0.and.
     &   (.not.notax.or.senior)) then
         pded=min(dedmin(law)/sep,procen(law)*ptax)
c 2009 NJ-1040 Schedule 1, pp. 35-38. Chart A limits only
c the owner's share. Above $250,000 even a mixed claim is
c credit only. Assume no additional income on a spouse's return.
         if(law.eq.2009.and.d51.gt.0d0) then
            cap=10000d0
            if(.not.senior) then
               if(gross.gt.150000d0) cap=5000d0
               if(gross.gt.250000d0) cap=0d0
            endif
            rded=min(.18d0*d(160),10000d0/sep)
            pded=min(10000d0,min(d51,cap/sep)+rded)
            if(cap.eq.0d0) pded=0d0
         endif
c Both columns use the same year's schedule. Keep the rate
c and taxable income from the column with the lower net tax.
         taxid=max(0d0,taxic-pded)
         if(in(law,1996,2003)) then
            call look(tab9103(1,1,m),taxid,6,n,taxd,1d0,0d0,rtd,d)
         elseif(in(law,2004,2008).or.in(law,2010,2014)) then
            call look(tab04(1,1,m),taxid,7,n,taxd,1d0,0d0,rtd,d)
         elseif(law.eq.2009) then
            call look(tab09(1,1,m),taxid,9,n,taxd,1d0,0d0,rtd,d)
         elseif(law.ge.2015) then
            call look(tab15(1,1,law,m),taxid,8,n,taxd,1d0,0d0,rtd,d)
         endif
c The care credit of 2018 to 2020 follows taxable income. Compare
c what is owed after it.
c The replay for the 2021 rebate keeps the choice of Worksheet H,
c which leaves that credit out and takes both taxes from the printed
c table. The rebate then gives the tax back.
         if(replay) then
            care=0d0
            if(int(extnd(88)).gt.0) then
c A split pension already has its form income (see njcare).
               form=wdollar(taxic,d)
               if(whole) form=max(0d0,gross-wdollar(exemp+edical,d)
     &                                -abldw)
               saved=njrow(form)-njrow(max(0d0,form-wdollar(pded,d)))
            else
               saved=njrow(taxic)-njrow(taxid)
            endif
         else
            care=njcare(taxic,statax)-njcare(taxid,taxd)
            saved=statax-taxd
         endif
         if(saved.ge.propmin(law)/sep+care) then
            smooth=taxid
            taxinc=max(0d0,taxinc-pded)
            taxbc=taxd
            rt=rtd
         else
            pcred=pcred+propmin(law)/sep
         endif
      endif

c Child and dependent care credit
c NJ-1040 line 45. Assume spouses filing separately live together.
      chcrnref=njcare(smooth,taxbc)
      chcrref=0.d0
      if(law.ge.2021.and..not.separate) then
         chcrref=c(53)*tablki(chcr21,6,taxinc,d)
      endif
      chcr=chcrref+chcrnref
      credit=rescr+pcred
      if(law.le.2021) credit=credit+chcrnref
c Skip to here for no tax status
1000  continue

c Child tax credit
      ctc=0.d0
      if(law.ge.2022) then
         ctc=depage5(d)*tablki(child22(1,1,law),6,taxinc,d)
      endif
      statax=statax-rescr-pcred

c NJEITC Earned Income Credit since 2000
      earncr=0d0
      if(.not.separate.and.law.ge.2000.and.(law.ge.2007.or.
     &   (gross.le.20000d0.and.d(225).gt.0d0))) then
         earncr = eicrt(law)*c(59)
         if(law.eq.2020) then
c P.L. 2020, c.98. Only ages 21-24 qualify for the fixed amount.
            if(njeicwaiver(d,c,law)) earncr=215d0
         endif
      endif
      statax = statax - earncr-ctc
      if(law.ge.2021) statax=statax-chcrref
      chcr=chcrref+chcrnref

      refno=chcrnref+pcred
      ref=earncr+chcrref+ctc
      if(law.le.1984) then
        credit=min(refno,taxbc)+ref
      else
        credit=refno+ref
      endif
c Through 1984 use the capped credit even when no tax is due.
      if(notax.and.law.ge.1985) then
         statax=min(taxbc-ref-pcred,0.d0)
      else
         statax=taxbc-credit
      endif
c Report the same cents used by the income tests.
      agi=gross
      taxinc=wcent(taxinc,d)
      return

      contains

c The care credit of 2018 to 2020 at taxable income t and tax tx.
c Tax by the printed table of 2015-20: below $100,000 the tax on
c the middle of each $50 row, in whole dollars.
      double precision function njrow(t)
      double precision t,x,r
      integer k
      x=wcent(t,d)
      if(x.lt.100000d0) x=50d0*aint(x/50d0+1d-9)+25d0
      call look(tab15(1,1,law,m),x,8,k,njrow,1d0,0d0,r,d)
      if(x.lt.100000d0) njrow=anint(njrow)
      end function njrow

      double precision function njcare(t,tx)
      double precision, intent(in) :: t,tx
      njcare=0d0
c Taxable income to look up in the credits' bands
      y=max(0d0,tibase-(taxic-t))
      if(whole) y=gross-wdollar(exemp+edical,d)-abldw
     &                 -wdollar(taxic-t,d)
      if(law.eq.2020.and..not.separate) then
c Worksheet J and Form 2441 use discrete rates. tablk tests
c strictly below the bracket end, so include its final cent.
c With option 88 the replay takes the column of Worksheet H: income
c and deduction in whole dollars, each rounded once.
         if(replay.and.int(extnd(88)).gt.0) then
            if(.not.whole) y=max(0d0,wdollar(tibase,d)
     &                              -wdollar(taxic-t,d))
         else
            y=wcent(y,d)
         endif
         pct=tablk(chcr18,6,y-.01d0,d)
         yf=c(2)
         if(fdiv.gt.0d0) yf=cleanfagi(d,c)
         yf=wcent(yf,d)
         fpct=.01d0*max(20,35-ceiling(
     &        max(0d0,yf-15000d0)/2000d0))
         fcare=min(c(53),fpct*c(204))
         njcare=min(tx,pct*fcare,500d0*min(2,numlt(13,d)))
      elseif(in(law,2018,2019).and..not.separate) then
c P.L.2018, c.45, sec. 5. Each band includes its top. The credit
c stops at $500 for one child, $1,000 for more, and at the tax.
         band=bandtop(t,y,chcr18(1,5),.01d0,d)
         njcare=min(tx,c(53)*tablki(chcr18,6,band,d),
     &      500d0*min(2,nfedcare(d)))
      endif
      end function njcare
      end
