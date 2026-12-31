      subroutine njtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,
     & chcr,earncr,credit,rt,taxbc,rest(12)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
c Option 49 restores the dividend before the state calculation.
      fdiv=0d0
      if(.not.ispuf) fdiv=.001d0/stflate(d)
      if(law.le.2020) then
         call njtax77(d,c,statax,law)
      elseif(law.ge.2021) then
         call njomit(d,fdiv)
         call njtax21(d,c,statax,law,fdiv)
      endif
c Keep full precision for marginal rates, including at cent ties.
      call njprint(agi)
      call njprint(taxinc)
      call njprint(taxbc)
      call njprint(statax)
      contains
c Formatted output can round a half cent to even. Move only ties
c toward the cent selected by the form, after all calculations.
      subroutine njprint(x)
      implicit double precision(a-h,o-z)
      y=abs(x)
      z=rndup(y)
      edge=(anint(100d0*z)-.5d0)/100d0
      if(y.le.edge.and.z.ge.edge) x=sign(z,x)
      end
      end

c P.L. 2011, c.60, Schedule NJ-BUS-2. Regular income minus
c nonnegative net income equals the lesser of the profits and the
c losses of all categories. otherprop can be rent, a category, or
c income that isn't business income, and the input doesn't say. A
c category can only raise the deduction, so without it the deduction
c is never too large. No prior losses supplied.
      double precision function busloss(law,biz,scorp)
      implicit double precision(a-h,o-z)
      busloss=0d0
      if(law.lt.2012) return
      profit=max(0d0,biz)+max(0d0,scorp)
      deficit=max(0d0,-biz)+max(0d0,-scorp)
      busloss=min(profit,deficit)*(min(5,law-2011)/10d0)
      end

      logical function njsepnotax(law,agi)
      implicit double precision(a-h,o-z)
c N.J.S.A. 54A:2-4(c). Separate limits apply through 1993,
c in 1994-98, 1999, 2000 and from 2001, regardless of dependents.
      dimension thres(1993:2001)
      data thres/1500d0,5*3750d0,5000d0,7500d0,10000d0/
c The caller supplies income in cents.
      iyear=max(1993,min(law,2001))
      njsepnotax=agi.le.thres(iyear)
      return
      end

c The return's own pension. The marginal pass adds a step to it with
c mtr=20 or 72, which must not change the rules for the return.
      double precision function ownpension(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/mtrstep/fdiff,mtr
      ownpension=d(20)+d(72)
      if(mtr.eq.20.or.mtr.eq.72)
     &   ownpension=ownpension-fdiff/stflate(d)
      end

c Wages and business income of the spouse under 62, GIT-1&2 p. 25.
c Losses count as zero on each line, so take no more than the
c couple's own line after option 49.
      double precision function younger(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      wage=d(86)
      bus=d(216)+d(214)+d(215)
      if(d(205).lt.62d0) then
         wage=d(85)
         bus=d(17)-d(216)+d(211)+d(212)
      endif
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
      younger=min(max(0d0,d(11)),max(0d0,wage))+
     &   min(max(0d0,d17),max(0d0,bus))
      end

c NJ-1040 line 29 for a split pension: line 27 less lines 28a and
c 28b, each rounded once, to dollars with option 88. oth is the
c income that line 28b can cover. If the cap (in dollars with
c option 88) binds, line 28b is what line 28a leaves of it. agi
c leaves out TAXSIM's $.001 dividend.
      double precision function formnj29(agi,penex,oth,cap,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      y=penex
      z=oth
      if(oth.ge.cap-penex) then
         y=penex+(cap-penex)
         z=0d0
      endif
      if(int(extnd(88)).gt.0) then
         x=wdollar(agi,d)-min(cap,wdollar(penex,d)+wdollar(oth,d))
      else
         x=wcent(agi,d)-wcent(y,d)-wcent(z,d)
      endif
      formnj29=wcent(x,d)
      end

      logical function njeicwaiver(d,c,law)
c NJ-1040 line 58 (2020), line 57 (2021). The fixed credit
c waives only the childless age rule. The caller checks status.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical eicunder25
      njeicwaiver=.false.
      if(d(105).gt.0d0.or.d(225).ne.0d0) return
      if(d(202).lt.0d0.or.d(197).lt.0d0) return
      call eicage(law,d,eicf)
      if(eicf.ne.0d0) return
      if(law.eq.2020) then
         if(.not.eicunder25(d,21)) return
      elseif(max(d(205),d(206)).lt.18d0) then
         return
      endif
c Pub. 596 uses strict income limits even if the continuous
c federal credit reaches zero early. c(255) excludes alimony
c and reflects option 49. Compare investment income in cents.
      eiclim=amax(law,0,max(1,int(d(7))))
      njeicwaiver=c(255).ge.1d0.and.
     &   max(wcent(cleanfagi(d,c),d),wcent(c(255),d)).lt.eiclim
     &   .and.wcent(c(179)-eicdiv()/stflate(d),d).le.dy(law)
      end

c Work on statax's private copy or the rebate's qualifying return.
c Keep the dividend marker that the caller will subtract.
c At 85, 86, 180 and 216 the couple's total stays in income, and
c younger still takes the spouse's own share.
      subroutine njomit(d,fdiv)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      i=int(extnd(49))
      if(i.eq.11) d(85:86)=0d0
      if(i.eq.12) d(12)=fdiv
      if(i.eq.17) d(216)=0d0
      if(any(i.eq.[11,14,17,20,72,211,212,214,215]))
     &   d(i)=0d0
      end

      subroutine njtax21(d,c,statax,law,fdiv)
      implicit double precision(a-h,o-z)
      parameter(last=2025,las=1)
      integer sep
      logical in,notax,njsepnotax,njeicwaiver,separate,split,whole,slope
      dimension d(255),c(255)
      dimension penpoa(2,4,3),penex17(7)
      dimension tab15(2,8,2021:last,2)
      dimension child22(2,6,2022:last)
      dimension chcr21(2,6)
      dimension eicmin(2021:last)
c NJ-1040 amounts for filers ineligible for federal EIC due to age.
      data eicmin/601d0,224d0,240d0,253d0,260d0/ 
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/
     &hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,
     &fedtax,rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      common/data51/d51
      
      namelist/nj31/penmax,othmax,penext,penexs,
     & othy,othyc,otht,oths,x1t,x1s,retotht,retoths,
     & earned,agi,eicf,credref,mst,frac,dmaxt,dmaxs,
     & x4567t,x4567s,pension,pent,pens,xlinb,xlina,
     & x28a,x4567,retoth,unused,penex
      data penex17/
     & 75000d0,100000d0,50000d0,2*75000d0,50000d0,75000d0/  
      
c Columns: single/HoH/QW, joint, separate; 54A:6-10(b)(1)
      data penpoa/
     s 100.d3,1.d0,125.d3,.375d0,150.d3,.1875d0,1d20,0.d0,
     m 100.d3,1.d0,125.d3,.500d0,150.d3,.2500d0,1d20,0.d0,
     p 100.d3,1.d0,125.d3,.250d0,150.d3,.1250d0,1d20,0.d0/

       data tab15/
c Single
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
     1  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     1 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     2  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     2 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     3  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     3 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     4  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     4 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     5  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     5 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75/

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
      sep=1
      child=0d0
      refno=0d0
      chcrref=0d0
      chcrnref=0d0
      mst=int(d(2))
c Separate filers with dependents retain the separate rate schedule.
      if(law.eq.2021.and.d(3).eq.2d0) mst=6
      retoth=0d0
      split=.false.
      whole=.false.
      tie=0d0
      penex=0d0
      if(mst.eq.3.or.mst.eq.6) sep=2
      m=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) m=2
      if(law.eq.2021.and.mst.eq.5) m=2

c AGI
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
c A loss in one category can't reduce another, N.J.S.A. 54A:5-2.
c Federal Schedule E, c(8), nets S corporation income with rents
c and royalties, but before 1987 it leaves S corporations out.
c Option 86 replaces c(8). Option 49 at 213 takes S corporation
c income out of c(8), and it stays out here.
      scorp=0d0
      proper=c(8)
      if(int(extnd(49)).ne.213.and.
     &   (int(d(101)).lt.1987.or.extnd(86).le.0d0)) then
         scorp=d(213)
         if(d(101).ge.1987d0) proper=c(8)-scorp
      endif
      wages=max(0d0,d(11))
      agi=wages+(d(12)-fdiv)+d(14)+max(0d0,d17)+d(18)+
     & d(19)+d(23)+d(24)+max(0.0d0,c(5))+
     & max(0.0d0,proper)+max(0d0,scorp)+d(20)+d(72)+d(27)+
     & max(0.0d0,d(21))
       ti=agi
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens)
      if(d(205)+d(206).gt.0) then 
         if(d(205).lt.62) pent=0
         if(d(206).lt.62) pens=0
      else
         if(d(9).eq.0) then
            pent=0
            pens=0
         elseif(d(9).eq.1) then 
            pent=pension
            pens=0
         elseif(d(9).eq.2) then 
            pent=pension/2
            pens=pent
         endif
      endif
      if(max(d(205),d(206)).ge.62) then
c Separate filers have their own column (25%, 12.5%), 54A:6-10(b)(1)
         ipo=max(1,int(d(7)))
         if(sep.eq.2) ipo=3
c Worksheet D is read as income other than a pension, so what line
c 28a leaves of a split pension stays taxed. Line 28b covers only
c the income of the spouse who is 62 or older.
         split=mst.eq.2.and.ownpension(d).gt.0d0.and.
     &      min(d(205),d(206)).ge.55d0.and.
     &      min(d(205),d(206)).lt.62d0
c Such a couple rounds all lines or none (instructions, p. 4).
         whole=split.and.int(extnd(88)).gt.0
c The share falls in steps, and each band includes its last cent
c (last dollar for a couple that rounds). By default it isn't
c smoothed, except for a couple with one spouse of 55 to 61: the
c input doesn't say whose pension it is, so its slope stays.
c The same couple without a pension keeps the slope for the rate on
c a first dollar of one (mtr=20 or 72) if it earns over $3,000. If
c it earns less, the other exclusion covers that dollar's half too.
         slope=split.or.(mst.eq.2.and.pent+pens.lt.pension.and.
     &      wcent(wages+max(0d0,d17)+max(0d0,scorp),d).gt.3000d0)
         slope=slope.and.int(extnd(88)).le.0
         if(int(extnd(88)).gt.0.or.slope) then
            bandagi=bandtop(agi,agi,penpoa(1,3,ipo),
     &         merge(1d0,.01d0,whole),d)
         else
c Half a cent of the state year, like the cent of wcent.
            bandagi=wcent(agi,d)-.005001d0/stflate(d)
         endif
c Start the slide only above the last cent of the full exclusion.
         if(slope.and.wcent(agi,d).le.100000d0)
     &      bandagi=min(bandagi,100000d0)
         do ib=1,3
            if(bandagi.lt.penpoa(1,ib,ipo)) exit
         enddo
         frac=penpoa(2,ib,ipo)
         if(slope) frac=tablki(penpoa(1,1,ipo),4,bandagi,d)
         retmax=75000
         if(d(2).eq.2..or.sep.eq.2) retmax=100000/sep
c Worksheet D line 1: the cap up to $100,000, else frac of line 27.
         x1=min(frac*agi,retmax)
         if(frac.ge.1d0) x1=retmax
c With option 88 the form takes it from line 27 in dollars.
         cap=x1
         if(whole) cap=wdollar(min(frac*wdollar(agi,d),retmax),d)
c Line 28a: lesser of line 20a and line B (the cap), 54A:6-10(b)(1).
c Only the pension of a spouse aged 62 or older counts.
         x2=min(frac*(pent+pens),x1)
         other=agi-x2
         if(split) then
            other=max(0d0,agi-pension-younger(d))
         elseif(mst.eq.2.and.pent+pens.lt.pension) then
c Only the marginal pass gives this couple a pension. Its younger
c half stays taxed. The limits stay in cents, except the filing
c limit with option 88.
            other=agi-pension
            tie=wcent(x2,d)-x2
            if(int(extnd(88)).gt.0) tie=(agi-x2)-
     &         (wdollar(agi,d)-wdollar(x2,d))
         endif
         x3=x1-x2
         if(bandagi.lt.150000) then 
            penex=x2
         else
            penex=0
         endif
c other retirement exclusion
         unused=x3
         if(unused.gt.0) then 
c Worksheet D counts wages, net business profits and S corporation
c income, each at least zero. Rent doesn't count.
            x4567=wages+max(0d0,d17)+max(0d0,scorp)
c With option 88 it adds lines that are already in dollars.
            if(whole) x4567=wdollar(wages,d)+
     &         wdollar(max(0d0,d17),d)+wdollar(max(0d0,scorp),d)
            x4567=merge(wdollar(x4567,d),wcent(x4567,d),whole)
            if(x4567.gt.3000d0) other=0d0
c Only income not already excluded; NJ-1040 line 29 is not negative
            retoth=min(x3,max(0d0,other))
         else
            retoth=0
         endif
c Rates need full precision. Round only for the filing limit and
c the bands of the credits.
         if(split) form=formnj29(agi,penex,other,cap,d)
      endif
      agi=agi-penex-retoth
      agip=max(0d0,agi) 
c Exemptions
      exemp=1000d0*(max(1d0,d(7))+d(8)+d(9)+d(10))
      exemp=exemp+d(8)*500d0

c Itemized deductions
      edical=d(47)+d(48)+d(49)
      edical=max(0d0,edical-.02*agip)

c Taxable Income with no property tax deduction

      abld=busloss(law,d17,scorp)
c From 2026 the share falls above $500,000 of gross income (P.L.
c 2026, c.22). Projected years keep the older result there.
      njyear=int(d(101))+int(extnd(79))
      if(njyear.gt.2025) then
         if(int(extnd(21)).gt.1) njyear=int(extnd(21))
         if(agip*xndxa(njyear)/xndxa(2025).gt.5d5) abld=0d0
      endif
      taxic=agi-exemp-edical-abld
      taxic=max(taxic,0d0)
      taxinc=taxic

c Calculate tax assuming property tax will be credit
      call look(tab15(1,1,law,m),taxic,8,n,taxc,1d0,0d0,rt,d)
      taxbc=taxc

c Credits

c NJ-1040 line 29. The filing threshold includes its last cent.
      thres=10000d0*m
      if(mst.eq.5) thres=20000d0
      if(sep.eq.2) then
         notax=njsepnotax(law,wcent(agi,d))
      else
         if(.not.split) form=wcent(agi-tie,d)
         notax=form.le.thres
      endif

c NJ-1040 line 63. TAXSIM cannot establish living apart.
c d(3) also retains separate status for legacy input 66.
      separate=sep.eq.2.or.d(3).eq.2d0
c Whole dollars: round each category, then the share of the loss.
      abldw=0d0
      if(whole.and.abld.gt.0d0) abldw=wdollar(busloss(law,
     &   wdollar(d17,d),wdollar(scorp,d)),d)

c NJ-1040 Worksheets G and H. Owners and tenants compare the
c tax saved by deducting home tax and 18% of rent with $50.
      ptax=d51+.18d0*d(160)
      if(int(extnd(49)).eq.51) ptax=.18d0*d(160)
      pcred=0d0
      if(notax) then
c N.J.S.A. 54A:3A-20 allows the credit to elderly, blind or
c disabled nonfilers. A deduction cannot reduce zero tax.
         taxbc=0d0
         if(ptax.gt.0d0.and.d(9)+d(10).gt.0d0) pcred=50d0/sep
      elseif(ptax.gt.0d0) then
         pded=min(15000d0/sep,ptax)
         taxid=max(0d0,taxic-pded)
         call look(tab15(1,1,law,m),taxid,8,n,taxd,1d0,0d0,rtd,d)
c The child and care credits follow taxable income. Compare what
c is owed after them. A tie takes the deduction, as before.
         if(taxc-taxd.ge.50d0/sep+njafter(taxic)-njafter(taxid)) then
            taxinc=taxid
            taxbc=taxd
            rt=rtd
         else
            pcred=50d0/sep
         endif
      endif

c Child and dependent care credit, chcr, and child tax credit, ctc
      both=njafter(taxinc)

c NJEITC including P.L. 2021, c.130.
      earncr=0d0
      if(.not.separate) then
         earncr=.4d0*c(59)
         if(njeicwaiver(d,c,law)) earncr=eicmin(law)
      endif

      credit=earncr+ctc+chcr+pcred
      credref=credit
      credno=0
      statax = taxbc-credref
      if(int(extnd(30)).eq.131) then
         earned=c(255)
         call eicage(law,d,eicf)
         write(*,nj31)
      endif
      return

      contains

c The child tax credit and the care credit at taxable income t.
      double precision function njafter(t)
      double precision, intent(in) :: t
c Taxable income, line 42, to look up in the credits' bands
      y=t
      if(whole) y=form-wdollar(exemp+edical,d)-abldw
     &                 -wdollar(taxic-t,d)
      chcr=0d0
      if(.not.separate) then
         band=bandtop(t,y,chcr21(1,5),.01d0,d)
         chcr=c(53)*tablki(chcr21,6,band,d)
      endif
      ctc=0d0
      if(law.ge.2022.and.sep.eq.1) then
         band=bandtop(t,y,child22(1,5,law),.01d0,d)
         ctc=depage5(d)*tablki(child22(1,1,law),6,band,d)
      endif
      njafter=chcr+ctc
      end function njafter
      end
