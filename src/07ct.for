      subroutine cttax(raw,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension raw(255),d(255),c(255),regular(255)
      common /psubr/ dummy(13),extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amtplus,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
c Schedule 1 cannot subtract a pension or benefit absent from AGI.
      d=raw
      i=int(extnd(49))
      if(any(i.eq.[20,72,91])) d(i)=0d0
c The early investment tax reads interest and the gain split.
      if(law.le.1991.and.any(i.eq.[14,68,70])) d(i)=0d0
      if(law.ge.2024) then
         call cttax24(d,c,statax,law)
      elseif(law.lt.1993.or.c(70).le.0d0) then
         call cttax77(d,c,statax,law,ssadj)
      else
c Get CT-1040 line 6 without the historical AMT calculation.
c Add line 9 before property tax and refundable credits.
         regular=c
         regular(70)=0d0
         call cttax77(d,regular,statax,law,ssadj)
         call ct6251(d,c,law,taxbc,amt,ssadj)
         taxbc=taxbc+amt
         amtplus=amtplus+amt
         statax=max(0d0,taxbc-pcred)-earncr-rebate
      endif
      return
      end

c CT-6251 Part I, CGS 12-701(a)(23)-(26), (30). The 1994 law's
c 19% and 5% apply from 1993. Only federal
c AMT payers file. Federal AMTI and tentative tax already reflect
c the allowed medical deduction, including the itemizing election.
      subroutine ct6251(d,c,law,regtax,amt,ssadj)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),fd(255),saved(255),basis(255)
      common/newshr/fed(255)
      common/cficachg/foasdi,femtx
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      amt=0d0
      if(c(70).le.0d0) return
      basis=c
      flate=1d0
      ftc=d(163)
      if(int(extnd(49)).eq.163) ftc=0d0
c Line 4 includes the Social Security subtraction. It excludes
c state tax refunds and the pension and annuity subtraction.
      ifed=int(d(101))
      if(c(79).gt.0d0.and.ifed.ge.1987) then
         sub=ssadj
         if(law.ge.2013) then
            mst=int(d(2))
            cutoff=filing(mst,75000.,100000.,100000.,75000.)
            if(law.lt.2019)
     &         cutoff=filing(mst,50000.,60000.,60000.,50000.)
            sub=c(79)
c Cents, or the return's whole dollars with option 88.
            ssagi=anint(100d0*cleanfagi(d,c))/100d0
            if(int(extnd(88)).eq.1)
     &         ssagi=anint(ssagi+8d0*spacing(ssagi))
            if(ssagi.ge.cutoff) then
c Law87 saves the section 86(b)(1) excess, including 2020 UI.
c Law24 reuses c(218) for gains.
               excess=c(218)
               if(ifed.lt.1994.or.ifed.ge.2024)
     &            excess=max(0d0,c(2)-c(79)+.5d0*c(84)-c(203))
               sub=max(0d0,sub-.25d0*min(c(84),excess))
            endif
         endif
c Refigure the exemption and gain rates on adjusted AMTI alone.
c Use federal-year dollars and restore the federal return.
         if(sub.gt.0d0) then
            fd=d
            iyear=ifed+int(extnd(79))
            if(iyear.gt.law) then
               if(int(extnd(21)).gt.1) iyear=int(extnd(21))
               flate=xndxa(iyear)/xndxa(law)
               fd(11:99)=d(11:99)*flate
               fd(111:199)=d(111:199)*flate
               fd(211:216)=d(211:216)*flate
               fd(224)=d(224)*flate
            endif
            saved=fed
            soasdi=foasdi
            semtx=femtx
            adj=extnd(68)
            extnd(68)=adj-sub*flate
            call nlaw_salt(fd,ifed,c(208)*flate)
            basis=fed
            extnd(68)=adj
            foasdi=soasdi
            femtx=semtx
            fed=saved
         endif
      endif
      amti=basis(69)/flate
c Before 1997 law87 stores taxable AMTI and its rate, but
c only computes the tentative tax locally (no gain split).
      if(law.lt.2013.and.ifed.le.1996) then
         sep=filing(int(d(2)),1.,1.,1.,2.)
         tentative=basis(98)*basis(99)
         if(ifed.ge.1993.and.basis(98).gt.175000d0/sep)
     &      tentative=tentative-3500d0/sep
      else
         tentative=basis(88)+basis(89)
      endif
      tentative=tentative/flate
      cap=.055d0
      if(law.le.2002) cap=.05d0
c Lines 14-21. Compare the lesser tax to CT-1040 line 6.
      if(int(extnd(88)).eq.1) then
         t1=anint(.19d0*(anint(tentative)-anint(ftc)))
         t2=anint(cap*anint(amti))
         amt=max(0d0,min(t1,t2)-anint(regtax))
      else
         amt=max(0d0,min(.19d0*(tentative-ftc),cap*amti)
     &               -regtax)
      endif
      end

c What rounding each line of the federal return and of CT-1040 to
c whole dollars adds to Connecticut AGI. Social Security and pension
c lines cancel where Connecticut subtracts them in full. Transfers
c are on neither return. fedadd is the federal part. other is what
c more it would be if otherprop held dividends, on one line with d(12).
c fedlow is fedadd by the worksheet in whole dollars alone. fedoth is
c what other does to the federal return, with taxable benefits.
      double precision function ctlines(d,c,ssb,pension,law,mill,
     &   fedadd,fedlow,other,fedoth,adjust,capped)
      implicit double precision(a-h,o-z)
      double precision mill,lineup,seline,most
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255),e(255)
      integer item(9)
      data item/11,12,14,21,211,212,213,214,215/
      logical capped
      capped=.false.
      adjust=0d0
      ifed=int(d(101))
      ctlines=0d0
      fedadd=0d0
      fedlow=0d0
      other=0d0
      fedoth=0d0
c Projected years are in dollars of another year.
      if(int(d(101))+int(extnd(79)).gt.law) return
      e=d
c TAXSIM's dividend isn't on the return. Slot 17 holds the profits
c of both spouses. Losses count up to the federal limits, which are
c in whole dollars.
      if(mill.gt.0d0) e(12)=d(12)-.001d0
      i=int(extnd(49))
      if(i.gt.0.and.i.le.255) e(i)=0d0
      do k=1,4
         ctlines=ctlines+lineup(e(item(k)))
      enddo
c Take the roundoff out of the difference: half a dollar rounds up.
c Only an amount that is a cent apart from roundoff is one.
c Schedule SE uses the split that produced c(209) and c(210)
c before option 49 removed a wage or profit share.
      p1=d(17)-d(216)
      cent=anint(1d2*p1)/1d2
      if(abs(p1-cent).le.16d0*epsilon(1d0)*(abs(d(17))+abs(d(216))))
     &   p1=cent
      p2=d(216)
c Form 461 line 16 adds back the excess of rounded business
c losses over the federal limit. c(239) is the unrounded net
c before the addback in c(226). Either net can cross the cap.
      business=0d0
      if(i.ne.17) business=lineup(p1)+lineup(p2)
c Without the spouse share, round the combined profit once.
      if(i.eq.216) business=lineup(d(17))
      do k=5,9
         business=business+lineup(e(item(k)))
      enddo
      business=business+lineup(e(79))
      if(ifed.ge.2021) then
         excess=eblf(ifed,d)-anint(c(239)+business)
         adjust=max(0d0,excess)-c(226)
c At the limit the allowed loss is fixed even when rounding
c reduces the addback or leaves it unchanged.
         capped=excess.ge.0d0.or.c(226).gt.0d0
      endif
      ctlines=ctlines+business+adjust
      if(e(68)+e(70).gt.-3000d0)
     &   ctlines=ctlines+lineup(e(68))+lineup(e(70))
      ctlines=ctlines+lineup(c(78))
      if(e(12).gt.0d0.and.e(79).gt.0d0) other=lineup(e(12)+e(79))
     &   -lineup(e(12))-lineup(e(79))
      if(extnd(87).le.0d0) then
         if(i.eq.17) p1=0d0
         if(i.eq.17) p2=0d0
         se=seline(ifed,c(209),d(85),p1,e(211),e(212))
     &     +seline(ifed,c(210),d(86),p2,e(214),e(215))
         ctlines=ctlines-se
c Identify a changed deduction for the first Table A step only.
         if(ifed.ne.law) adjust=adjust-se
     &      +seline(law,c(209),d(85),p1,e(211),e(212))
     &      +seline(law,c(210),d(86),p2,e(214),e(215))
      endif
c Taxable benefits are a line of the federal return as well. Its
c worksheet starts from the rounded lines and rounds each of its own.
c Take the larger result, by cents or by dollars, so that a return
c near a limit keeps what it had if either one reaches it.
      fedadd=ctlines+lineup(e(20))+lineup(e(72))
c Round the taxable benefits once, straight to dollars, without what
c TAXSIM's dividend adds to them: 50 or 85 percent of it, or none
c where half or 85 percent of all benefits is the limit.
      clean=c(79)
      gross=max(0d0,e(91))
      half=.5d0*gross
      if(clean.gt.0d0.and.abs(clean-half).gt..002d0.and.
     &   clean.lt..85d0*gross-.002d0) then
         wide=9d3
         if(int(d(2)).eq.2) wide=12d3
         if(c(203).le.0d0) wide=0d0
         slope=.5d0
         if(c(2)-c(79)+half-c(203).gt.wide) slope=.85d0
         clean=clean-slope*mill+1d-7
      endif
      bens=clean+lineup(clean)
      bens2=bens
      benlow=0d0
      gross=gross+lineup(gross)
      over=0d0
      if(gross.gt.0d0) then
         half=.5d0*gross
         half=half+lineup(half)
         over=max(0d0,anint(c(2)-c(79)-mill+fedadd)+half-c(203))
         wide=9d3
         if(int(d(2)).eq.2) wide=12d3
         if(c(203).le.0d0) wide=0d0
         part=.5d0*min(over,wide)
         part=min(half,part+lineup(part))
         rest=.85d0*max(0d0,over-wide)
         most=.85d0*gross
         benlow=min(part+rest+lineup(rest),most+lineup(most))
         over2=max(0d0,over+other)
         part=.5d0*min(over2,wide)
         part=min(half,part+lineup(part))
         rest=.85d0*max(0d0,over2-wide)
         bens2=max(bens,min(part+rest+lineup(rest),
     &      most+lineup(most)))
         bens=max(bens,benlow)
      endif
      fedoth=other+bens2-bens
      fedlow=fedadd+benlow-c(79)
      fedadd=fedadd+bens-c(79)
c Connecticut then taxes a quarter of the benefits or of that excess.
      if(ssb.ne.c(79)) then
         part=.25d0*min(gross,over)
         ctlines=ctlines+part+lineup(part)-(c(79)-ssb)
      endif
      if(pension.ne.d(20)+d(72)) ctlines=ctlines+lineup(e(20))
     &   +lineup(e(72))-lineup(pension)
      end

c What Schedule SE's whole dollars add to half of the tax in setax.
c Line 4a rounds net earnings, lines 10 and 11 each tax, line 13 half
c of their sum. At the wage base line 9 is the base less wages.
      double precision function seline(law,setax,wage,p1,p2,
     &   p3)
      implicit double precision(a-h,o-z)
      double precision lineup
      up(x)=x+lineup(x)
      seline=0d0
      gross=.9235d0*max(0d0,p1+p2+p3)
      base=.9235d0*max(0d0,up(p1)+up(p2)+up(p3))
      earn=up(base)
c Line 4c: under $400 there is no tax, and that is after rounding.
c setax applied it to the cents. Wages take up the base first.
      if(abs(gross-400d0).le.2d0) then
         half=0d0
         room=min(earn,max(0d0,ssmax(law)-up(wage)))
         if(earn.ge.400d0)
     &      half=up(.5d0*(up(.124d0*room)+up(.029d0*earn)))
         seline=half-.5d0*setax
         return
      endif
      if(setax.le.0d0) return
c Close to the wage base only the rounded lines tell if it binds.
      oasdi=setax-.029d0*gross
      room=max(0d0,ssmax(law)-up(wage))
      if(abs(gross-max(0d0,ssmax(law)-wage)).le.2d0) then
         oasdi=.124d0*min(earn,room)
      elseif(oasdi.lt..124d0*gross-1d-6) then
         oasdi=oasdi-.124d0*lineup(max(0d0,wage))
      else
         oasdi=.124d0*earn
      endif
      half=.5d0*(up(oasdi)+up(.029d0*earn))
      seline=up(half)-.5d0*setax
c Other rates, or an item that option 49 leaves out.
      if(abs(seline).gt.2d0) then
         half=.5d0*up(setax)
         seline=up(half)-.5d0*setax
      endif
      end

c What rounding to whole dollars adds. Half dollars round up in
c size, and the spacing allows for roundoff.
      double precision function lineup(x)
      double precision x
      lineup=anint(x+sign(8d0*spacing(x),x))-x
      end

c The row of Table E for this Connecticut AGI. Limits are inclusive.
      integer function ictrow(table,m,agi)
      double precision table(3,28),agi
      do ictrow=1,27
         if(agi.le.table(m,ictrow)) return
      enddo
      end

      subroutine cttax24(d,c,statax,law)
c sources:
c https://taxsim.nber.org/historical_state_tax_forms/CT/2024/2024-R-0130.pdf
c https://www.ssa.gov/policy/docs/statcomps/supplement/2022/2a29-2a32.html

      parameter(last=2025,las=1)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      dimension basea(2,2,2024:last),pentab(2,10,2)
      dimension xmp(4),tab24(2,7),pobrk1a(3,4)
      equivalence(st,hy)
      dimension st(25),num24st(25)   
      
      common/data51/d51
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mtrstep/fdiff,mtr
      logical later,full,full0,unsure,unsur0
      logical capped,cap0
      save full0,unsur0,ii0,offset,cap0
      logical isexe,agevars,depvars,ispuf
      double precision mill

      namelist/ct07/law,agi,mst1,
     & spo,excpe,row,exemp,
     & taxinc,regtax,
     & recap1,exc2,recap2,exc3,
     & recap3,exc4,recap4,recap,
     & credno,credref,ii,ptc,
     & proptax,m,proppos,exc,steps,
     & pctpt,pcred

      dimension propa(3,2024:last)
      data  propa/
     4 49500,70500,54500,
     5 49500,70500,54500/
     
      data basea/
     4 32000d0,44000d0,25000d0,34000d0,
     5 32000d0,44000d0,25000d0,34000d0/

      data pobrk1a/
     & 56500d0,101500d0,250d0, 100500d0,145500d0,500d0,
     & 50250d0, 72750d0,250d0,  78500d0,114500d0,400d0/

      data pentab/
     1  75000d0,  1d0,  77500d0,.850d0,  80000d0,.700d0,   
     &  82500d0,.55d0,  85000d0,.400d0,  87500d0,.250d0,
     &  90000d0,.10d0,  95000d0,.050d0, 100000d0,.025d0,
     &     1d20,0d0,
     2 100000d0,  1d0,  105000d0,.85d0, 110000d0,.700d0,
     & 115000d0,.55d0,  120000d0,.40d0, 125000d0,.250d0,
     & 130000d0,.10d0,  140000d0,.05d0, 150000d0,.025d0,
     &     1d20,0d0/

c MaximumExemptionThreshold,NoExemptionThreshold
c sngl/joint/sep/hoh
      data xmp/
     & 15000,24000,12000,19000/

      data tab24/
     &  10000d0,2.00d0,  50000d0,4.5d0, 100000d0,5.50d0,
     & 200000d0,6.00d0, 250000d0,6.5d0, 500000d0,6.90d0,     
     &     1d20,6.99d0/

      dimension ptca(3,28),ptcb(28),ptcsep(28)
c CT-1040 Table E, inclusive separate-return AGI limits for ptcb.
      data ptcsep/
     & 15000,15500,16000,16500,17000,17500,18000,
     & 18500,20000,20500,21000,21500,25000,25500,
     & 26000,26500,27000,48000,48500,49000,49500,
     & 50000,50500,51000,51500,52000,52500,1d20/
      data ptca/
     7 18800d0, 30000d0,24000d0,  19300d0, 30500d0,24500d0,
     6 19800d0, 31000d0,25000d0,  20300d0, 31500d0,25500d0,
     4 20800d0, 32000d0,26000d0,  21300d0, 32500d0,26500d0,
     4 21800d0, 33000d0,27000d0,  22300d0, 33500d0,27500d0,
     3 25000d0, 40000d0,34000d0,  25500d0, 40500d0,34500d0,
     2 26000d0, 41000d0,35000d0,  26500d0, 41500d0,35500d0,
     1 31300d0, 50000d0,44000d0,  31800d0, 50500d0,44500d0,
     & 32300d0, 51000d0,45000d0,  32800d0, 51500d0,45500d0,
     & 33300d0, 52000d0,46000d0,  60000d0, 96000d0,74000d0,
     & 60500d0, 96500d0,74500d0,  61000d0, 97000d0,75000d0,
     & 61500d0, 97500d0,75500d0,  62000d0, 98000d0,76000d0,
     & 62500d0, 98500d0,76500d0,  63000d0, 99000d0,77000d0,
     & 63500d0, 99500d0,77500d0,  64000d0,100000d0,78000d0,
     & 64500d0,100500d0,78500d0,  3*1d20/
      data ptcb/
     1 .75d0,.70d0,.65d0,.60d0,.55d0,.50d0,.45d0,
     8 .40d0,.35d0,.30d0,.25d0,.20d0,.15d0,.14d0,
     5 .13d0,.12d0,.11d0,.10d0,.09d0,.08d0,.07d0,
     2 .06d0,.05d0,.04d0,.03d0,.02d0,.01d0,.00d0/

      dimension mst2a(7),mst4a(7),mst5a(7),mst124(7)
      data mst2a/1,2,1,1,1,1,1/
      data mst4a/1,2,3,4,1,1,1/      
      data mst5a/1,2,2,3,1,1,1/
      data mst124/1,2,1,4,1,1,1/
      
      dimension thresa(4),rangea(4)
      data thresa/75000d0,100000d0,75000d0,100000d0/
      data rangea/25000d0, 50000d0,25000d0, 25000d0/

      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amtplus,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      gcred=0
      amtplus=0d0
      mst=d(2)
c Keep the original pension and Social Security indexes.
      mj=mst
      if(mst.eq.4.and.mstsurv(mst).eq.5) mj=2
      mst1=mst124(mj)
      if(mst.eq.3.or.mst.eq.6) mst1=3
      mst2=mst2a(mst)
      mst4=mst4a(mst)
      mst5=mst5a(mj)

c Strip TAXSIM's synthetic $.001 dividend marker before thresholds.
      mill=0d0
      ifedyr=int(d(101))
      if(.not.ispuf.and.int(extnd(49)).ne.12.and.ifedyr.ge.1987.and.
     &   ifedyr.ne.2001.and.ifedyr.ne.2002) then
         flate=1d0
         iyear=ifedyr+int(extnd(79))
         if(iyear.gt.law) then
            if(int(extnd(21)).gt.1) iyear=int(extnd(21))
            flate=xndxa(iyear)/xndxa(law)
         endif
         mill=min(.001d0/flate,max(0d0,c(4)))
      endif

C Social Security and Pension Deductions
c CT-1040 Pension and Annuity Worksheet: full exclusion applies only
c strictly below $75,000 ($100,000 MFJ); at the threshold use 85%.
      thres=thresa(mst2)
      fagi=anint(100d0*(c(2)-mill))/100d0
c Form CT-1040 line 1 is in whole dollars. The spacings allow for
c roundoff when the sum is exactly a half dollar.
      if(int(extnd(88)).eq.1) fagi=anint(fagi+8d0*spacing(fagi))
      if(fagi.lt.thres) then 
         ssbded=c(79)
         pended=d(20)+d(72)
      else
         agimod=c(2)+d(41)-c(79)
         compinc=agimod+.5*d(91)
         if(agimod.gt.basea(1,mst2,law)) then
            base=basea(2,mst2,law)
         else
            base=basea(1,mst2,law)
         endif
         excess=max(0d0,compinc-base)
         ssbded=max(0d0,c(79)-min(.25*d(91),excess))
         range=rangea(mst4)
         if(int(extnd(88)).gt.0) then
            penagi=fagi
         else
            penagi=max(thres,c(2)-mill)
         endif
c The cutoff ends the subtraction even when interpolating.
         frac=0d0
         if(fagi.lt.pentab(1,9,mst2))
     &      frac=tablki(pentab(1,1,mst2),10,penagi,d)
         pended=frac*(d(20)+d(72))
      endif

c Social Security Benefit Deduction 
      ff=0
      if(d(91).gt.0) then
         if(mst.eq.2.or.mst.eq.4) then 
            thres=100000
         else
            thres=75000
         endif
         if(fagi.ge.thres) then    
            aa=d(91)
            bb=c(2)-c(79)+.5*d(91)-c(203)
            cc=min(aa,bb)
            dd=.25*cc
            ee=c(79)
            ff=ee-dd
         else
            ff=c(79)
         endif
      endif

c AGI: federal AGI with the 12-701(a)(20) modifications only; nontaxable
c transfers (d(41)) are not in federal AGI and are not an addition.
c CT-1040 Schedule 1 line 42 follows the federal AGI tests.
      refund=d(22)
      if(int(extnd(49)).eq.22) refund=0d0
      agi=c(2)-refund-ff-pended

c Strip the dividend marker. Form CT-1040 line 5 is in whole dollars.
      agim=agi-mill
      if(int(extnd(88)).eq.1) then
         recagi=anint(agim+8d0*spacing(agim))
         ptcagi=recagi
      else
         recagi=agim
         ptcagi=anint(100d0*agim)/100d0
      endif

c Personal Exemption Phaseout starts at twice max exemption
     
      spo=2d0*xmp(mst1)
      if(int(extnd(88)).eq.1) then
         excpe=ptcagi-spo
      else
         excpe=agi-spo-.02
      endif
      row=max(0d0,excpe/1000d0)
      forms=ctlines(d,c,ff,pended,law,mill,fedadd,fedlow,other,
     &   fedoth,adjust,capped)
c Where line 1 in whole dollars reaches the limit for pensions or for
c benefits, the form takes off less than the smooth line above does.
c The tax is too low already then, so the half step below stays.
      fedln=c(2)-mill+fedadd+.01d0
      extra=0d0
      if(fedln.ge.thresa(mst2)) extra=pended-min(pended,
     &   tablk(pentab(1,1,mst2),10,fedln,d)*(d(20)+d(72)))
      if(d(91).gt.0d0.and.fedln.ge.thres) extra=extra+ff-min(ff,
     &   c(79)-.25d0*min(d(91),c(2)-c(79)+.5d0*d(91)-c(203)))
c Table A keeps the full exemption through its last whole dollar. The
c form rounds the lines one by one. With it, read Table E at the
c form's line 5 as well. If only otherprop decides either one, the
c smooth line and the cents stay, and the marginal run follows the
c first run. A state year projected from another year's dollars
c keeps the smooth line too.
      line5=mst5
      if(mst1.eq.3) line5=1
      agiln=ptcagi+forms-.01d0
      top=spo-agiln
      ii=ictrow(ptca,line5,agiln)
      unsure=(top.ge.0d0.neqv.top.ge.other).or.
     &   ii.ne.ictrow(ptca,line5,agiln+other)
c otherprop can also decide whether the pension comes off in full.
      if(d(20)+d(72)+d(91).gt.0d0) unsure=unsure.or.
     &   (fedln.ge.thresa(mst2).neqv.fedln+fedoth.ge.thresa(mst2))
      if(d(91).gt.0d0) unsure=unsure.or.
     &   (fedln.ge.thres.neqv.fedln+fedoth.ge.thres)
c So can the cents of taxable benefits, where the form in whole
c dollars is still below the limit.
      fedln0=c(2)-mill+fedlow+.01d0
      if(d(91).gt.0d0) unsure=unsure.or.
     &   (fedln.ge.thresa(mst2).neqv.fedln0.ge.thresa(mst2)).or.
     &   (fedln.ge.thres.neqv.fedln0.ge.thres)
      later=int(d(101))+int(extnd(79)).gt.law
      full=top.ge.0d0.and.extra.lt..005d0.and.
     &   .not.unsure.and..not.later
      if(fdiff.eq.0d0) then
         full0=full
         unsur0=unsure
         ii0=ii
      elseif(unsure.or.unsur0) then
         full=full0
         ii=ii0
      endif
      if(int(extnd(88)).eq.1.or.mst1.eq.3) then
         row=ceil(row) 
      elseif(full) then
c The half step below belongs to the phase-out only.
         row=0d0
      else
         row=row+.5d0
      endif
      exemp=max(0d0,xmp(mst1)-row*1000d0)
c Taxable Income
c When the corrected lines put income above the full exemption,
c apply the first printed reduction until the smooth reduction
c catches up. Use the same whole dollars for taxable income.
      taxinc=agi-exemp
c Keep the same cap test and offset for the marginal calculation.
c agim already excludes any fully deductible pension.
      if(fdiff.eq.0d0) then
         offset=anint(agim+forms)-agi
         cap0=capped
      endif
      if(int(extnd(88)).ne.1.and.(cap0.or.adjust.gt.1d-7).and.
     &   top.lt.0d0.and.row.lt.1d0.and..not.unsure) then
         exemp=xmp(mst1)-1000d0
         taxinc=agi+offset-exemp
      endif
      
c Tax Before Credits
      if(mj.eq.4) then
         hohinc=taxinc/1.6d0
         call look(tab24,hohinc,7,n,regtax,1d0,1d0,rt,d)
         regtax=1.6d0*regtax
      elseif(mj.eq.2) then
         taxin2=taxinc/2.d0
         call look(tab24,taxin2,7,n,regtax,1d0,1d0,rt,d)
         regtax=regtax*2.d0
      else
         call look(tab24,taxinc,7,n,regtax,1d0,1d0,rt,d)
      endif
c Addbacks of tax savings from lower initial rates (CT-1040 Tables C-D)
c https://www.cga.ct.gov/current/pub/chap_229.htm#sec_12-700
c https://www.cga.ct.gov/2025/TOB/H/PDF/2025HB-07272-R00-HB.PDF
      if(mj.eq.4) then
         exc1=max(0d0,recagi-pobrk1a(1,4))
         recap1=twn(ceil(exc1/4000d0)*40d0,0d0,400d0)
         exc2=max(0d0,recagi-168000d0)
         recap2=twn(ceil(exc2/8000d0)*40d0,0d0,400d0)
         exc3=max(0d0,recagi-320000d0)
         recap3=twn(ceil(exc3/8000d0)*140d0,0d0,4200d0)
         exc4=max(0d0,recagi-800000d0)
         recap4=twn(ceil(exc4/8000d0)*80d0,0d0,720d0)
      elseif(mj.eq.2) then
         exc1=max(0d0,recagi-100500d0)
         recap1=twn(ceil(exc1/ 5000d0)* 50d0,0d0, 500d0)
         exc2=max(0d0,recagi-210000d0)
         recap2=twn(ceil(exc2/10000d0)* 50d0,0d0, 500d0)
         exc3=max(0d0,recagi-400000d0)
         recap3=twn(ceil(exc3/10000d0)*180d0,0d0,5400d0)
         exc4=max(0d0,recagi-1000000d0)
         recap4=twn(ceil(exc4/10000d0)*100d0,0d0, 900d0)
      else
         exc1=max(0d0,recagi-56500d0)
         if(mst1.eq.3) then
            exc1=max(0d0,recagi-pobrk1a(1,3))
            recap1=twn(ceil(exc1/2500d0)*25d0,0d0,250d0)
         else
            recap1=twn(ceil(exc1/5000d0)*25d0,0d0,250d0)
         endif
         exc2=max(0d0,recagi-105000d0)
         recap2=twn(ceil(exc2/5000d0)*25d0,0d0,250d0)
         exc3=max(0d0,recagi-200000d0)
         recap3=twn(ceil(exc3/5000d0)*90d0,0d0,2700d0)
         exc4=max(0d0,recagi-500000d0)
         recap4=twn(ceil(exc4/5000d0)*50d0,0d0,450d0)
      endif
      recap=recap1+recap3+recap4
      if(law.ge.2024) recap=recap+recap2

c Tax before Credits
      taxbc=regtax+recap

c Personal Tax Credit Use (1-pofrac) times taxbc
      if(mst1.eq.3) then
         do i=1,28
            ii=i
            if(ptcagi.le.ptcsep(i)) exit
         enddo
      elseif(int(extnd(88)).eq.1.or..not.full) then
         ii=ictrow(ptca,mst5,ptcagi)
      endif
      ptc=taxbc*ptcb(ii)

c CT-1040 line 9 follows the personal credit in line 6.
      call ct6251(d,c,law,taxbc-ptc,amtplus,0d0)
      taxbc=taxbc+amtplus
 
c Property Tax Credit
c CT-1040 Schedule 3, CGS 12-704c(c). Separate returns have
c half the joint threshold and half the joint band width.
      proptax=min(300d0,d51)
      if(int(extnd(49)).eq.51) proptax=0d0
      m=mst5
      proppos=propa(m,law)
      width=10000d0
      if(mst1.eq.3) then
         proppos=propa(2,law)/2
         width=5000d0
      endif
      exc=max(0d0,recagi-proppos)
      steps=ceil(exc/width)
      pctpt=min(100d0,15*steps)
c Lines 65-68 subtract the rounded reduction from the capped tax.
      if(int(extnd(88)).eq.1) then
         proptax=anint(proptax)
         pcred=proptax-anint(proptax*pctpt/100)
      else
         pcred=proptax-proptax*pctpt/100
      endif

c Earned Income Credit
      earncr=.4d0*c(59)
      if(law.ge.2025.and.c(59).gt.0.and.d(225).gt.0) then
         earncr=earncr+250
      endif

c Tax after Credits
      credno=min(gcred+ptc+pcred,taxbc)
      credref=earncr
      statax=max(taxbc-credno,0d0)-credref
      if(int(extnd(30)).eq.107) write(*,ct07)
      return
      end
