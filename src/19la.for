      subroutine latax(d,c,statax,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2020) then
         call latax77(d,c,statax,law)
      elseif(law.ge.2021) then
         call latax21(d,c,statax,law)
      endif
      return
      end

c taxsim.for increments nrec once per return and state, before the
c base calculation. Keep that filing decision for the marginal pass
c so the rate increment cannot turn a nonfiler into a filer.
      logical function la_nonfiler(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/nrecc/nrec
      integer, save :: lastrec=-1
      logical, save :: exempt
      logical la_base_nonfiler
      if(nrec.ne.lastrec) then
         exempt=la_base_nonfiler(d,c,law)
         lastrec=nrec
      endif
      la_nonfiler=exempt
      return
      end

c R.S. 47:101(A)(1) exempts federal nonfilers from Louisiana tax.
c Apply IRS Pub. 501, Tables 1-2, to nonblind singles under 65 with
c only wages and taxable interest. Other income can require filing.
      logical function la_base_nonfiler(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      la_base_nonfiler=.false.
      if(law.lt.2018.or.law.gt.2025) return
      if(d(2).ne.1d0.or.any(d(8:10).ne.0d0)) return
      if(min(d(11),d(14)).lt.0d0) return
      if(any(d(17:24).ne.0d0).or.any(d(211:216).ne.0d0)) return
      if(any(d((/41,68,70,72,79,82,91/)).ne.0d0)) return
c taxsim.for adds .001 to dividends even when none were received.
      if(d(12).ne.0.001d0) return
      gross=d(11)+d(14)
c Use the federal standard deduction before forced itemization.
c law87 saves it in zbrst. law24 applies the dependent cap to zbr.
c Option 79 shifts the state law year but leaves d(101) federal.
      threshold=c(177)
      if(int(d(101)).ge.2024) threshold=c(3)
      if(d(105).gt.0d0) then
         la_base_nonfiler=gross.le.threshold
      else
         la_base_nonfiler=gross.lt.threshold
      endif
      return
      end

      subroutine latax21(d,c,statax,law)
      implicit double precision (a-h,o-z)
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist /la19/agip,blindcr,earncr,frac,expense,taxbc,
     & credit,chcref,chcnoref,crdref,crdnoref,statax,pent,pens
      namelist/la19b/agi,subtr,penexc,ftadd,ftadd1,ftadd2,taxinc
      namelist/la19a/exc,taxinc,
     & aa,ab,ac1,ac2,ac3,ad,ae,af,aft,ag,agt,ah,aht,taxbc,tax1,tax2,tax3
      logical in,la_nonfiler
      dimension d(255),c(255)
      dimension xmpt(2021:last),xmpd(2021:last),xmpeld(2021:last)
      dimension tab21(2,3,2021:2024)
      dimension mstsep(7),msthoh(7)

c     Louisiana combines standard deduction and exemptions
      data xmpt /4*4500d0,las*4500d0/
      data xmpd/4*1000d0,las*1000d0/
      data xmpeld/4*6000,las*12000/
      dimension retmaxa(2021:last)
      data retmaxa/4*6000,las*12000/
 
      data tab21/
     1 12500d0,2.00d0,50000d0,4.00d0,1.d20,6.00d0,
     2 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0,
     3 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0,
     4 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0/

      data mstsep/1,1,2,1,1,2,1/
      data msthoh/1,2,2,3,1,2,1/
      sep=real(mstsep(int(d(2))))
      mst=d(2)
      chcref=0d0
      chcnoref=0d0
      frac=0d0
      expense=0d0


C Retirement Income Exemption for taxpayers over 65
      pension=d(20)+d(72)
      pent=0
      pens=0
      if(law.ge.1981.and.d(9).gt.0) then
         if(d(7).eq.1.and.d(9).eq.1) then
            pent=twn(d(20)+d(72),0d0,retmaxa(law))
         else
            call penalloc(d,pension,55,penta,pensa)
            if(d(205).ge.65) pent=twn(penta,0d0,retmaxa(law))
            if(d(206).ge.65) pens=twn(pensa,0d0,retmaxa(law))
         endif
      endif
      penexc=pent+pens

c Taxable Social Security Benefits
      ssben=c(79)

c Excess Itemized Deductions
      nfile=msthoh(int(d(2)))
      if(in(law,2021,2022)) then 
         xitded=max(0d0,c(20)-zbrack(nfile,law)/sep)
      elseif(law.ge.2023) then
         xitded=max(0d0,c(20)-zbrack(nfile,law)/sep)
      endif

c LA federal income tax deduction
      if(law.le.2021) then
         fedtax=c(52)+c(173)
         fedtax=c(01)+c(93)+c(59)+c(186)
c 2021 IT-540 Line 9 worksheet: Form 1040 line 22 (tax plus AMT less
c the nonrefundable credits c(58), incl. the credit for other
c dependents; the 2021 child care credit is refundable and is not in
c line 22) plus the NIIT c(173).
         fedtax=max(0d0,c(52)+c(70)-c(58))+c(173)
      else
         fedtax=0d0
      endif

c LA Schedule E limitation on federal deduction for exempt income
      subtr=0d0
      ftadd=0d0
      subtr=penexc+ssben
      ftadd=0d0
      if(law.le.2021) then
         if(min(c(2),fedtax,subtr).gt.0d0) then
            if(subtr.le.50000.d0) then
              ftadd1 = .25*max(0.d0,subtr-15000.d0)
            else
              ftadd1 = 8750.d0 + .4*(subtr - 50000.d0)
            endif
            perc = min(1.d0,subtr/c(2))
            ftadd2 = fedtax*perc
            if(extnd(30).gt.0) then 
               ftadd = min(ftadd1,ftadd2)
            else
               ftadd=ftadd2
            endif
         endif
      endif

c AGI
      agi=c(2)
      agi=agi-subtr+ftadd

c Tax Table Income Income
      if(law.le.2024) then 
         taxinc=max(0d0,agi-fedtax)
      else
         stded=12500
         if(mst.eq.2.or.mst.eq.4) stded=stded*2
         taxinc=max(0d0,agi-stded)
      endif
      if(int(extnd(30)).eq.119) write(*,la19b)

c Tax Table Tax from Form 540B Tax Computation Worksheet
c https://www.revenue.louisiana.gov/taxforms/6935(11_02)F.pdf
c From form IT-540b Non-Resident Tax
      if(law.le.2024) then
c IT-540 lines 6A-6B count the filer even when claimed elsewhere.
c Apply the combined allowance against the lowest bracket.
         units=max(1d0,d(7))
         aa=taxinc
         ab=min(tab21(1,1,law)*units,aa)
         ac1=xmpt(law)*units
         if(mst.eq.4) ac1=2*xmpt(law)
         ac2=xmpd(law)*(d(8)+d(9))
         ac3=ac1+ac2
         exemp=ac3
         ad=1
         ae=ac3*ad
         af=ab-ae
         aft=af*tab21(2,1,law)/100d0
         if(aa-ab.gt.0d0) then 
            ag=min(aa-ab,(tab21(1,2,law)-tab21(1,1,law))*units)
            agt=ag*tab21(2,2,law)/100d0
         else
            agt=0
         endif
         if(aa-tab21(1,2,law)*units.gt.0d0) then
            ah=aa-tab21(1,2,law)*units
            aht=ah*tab21(2,3,law)/100d0
         else
            aht=0
         endif
         taxbc=max(0d0,aft+agt+aht)
         if(int(extnd(30)).eq.119) write(*,la19a)
      else
         exemp=0d0
         taxbc=.03*taxinc
      endif
      if(la_nonfiler(d,c,law)) taxbc=0d0

c Nonrefundable Credits
      agip=max(c(2)-.02,0d0)
      if(agip.le.25000d0) then
         chcrnoref=0d0
      elseif(agip.gt.25000d0.and.agip.le.35000d0) then 
         chcrnoref=.3*c(53)
      elseif(agip.gt.35000d0.and.agip.le.60000d0) then
         chcrnoref=.1*c(53)
      elseif(agip.gt.60000d0) then
         chcrnoref=min(.1d0*c(53),25d0)
      endif
      blindcr=(1-mrh)*d(10)*100d0

c Refundable Credits 

c Earned Income
      earncr=.05*c(59)

c Child Care
      if(mst.eq.2) then 
         earnmin=min(c(205),c(206))
      else
         earnmin=c(205) 
      endif
      if(law.eq.2021) then 
         expense=min(d(64),8000d0*min(2,numlt(13,d)))
         if(mst.eq.6) expense=0
         if(c(2).le.25000) then 
            x8=.5
         else
            x8=0
         endif
         chcref=.5*x8*min(expense,earnmin)
      else
         if(agip.le.25000d0) then 
            excess=max(0d0,agip-15000d0)
            frac=.35d0-.05d0*excess/10000d0
            if(numlt(13,d).gt.0) then
               expense=c(204)
               chcref=min(earnmin,.5d0*frac*expense)
            endif
         else
            chcref=0d0
         endif
      endif  
      chcr=chcref+chcrnoref

c State Tax after credits      
      crdnoref=min(taxbc,blindcr+chcrnoref)
      crdref=earncr+chcref
      credit=crdnoref+crdref
      statax=taxbc-credit
      if(extnd(30).eq.119) write(*,la19)
      return
      end
