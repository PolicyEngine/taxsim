c Maryland Form 502, Instruction 1, Tables 1 and 2. See the
c year-by-year sources and scope notes in doc/md-worksheets.md.
      logical function mdmustfile(d,c,law,sub)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      integer limits(4,2017:2025),prior(6,1977:2016)
      double precision mdflate
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c Article 81 sec. 294, then TG 10-805 and 10-809. IRS Form 1040
c filing charts and Pub. 501 Table 1. Single, head, joint,
c separate, age additions for unmarried and married filers.
      data prior/
     & 2950,2950,4700,750,750,750, ! 1977
     & 2950,2950,4700,750,750,750, ! 1978
     & 3300,3300,5400,1000,1000,1000, ! 1979
     & 3300,3300,5400,1000,1000,1000, ! 1980
     & 3300,3300,5400,1000,1000,1000, ! 1981
     & 3300,3300,5400,1000,1000,1000, ! 1982
     & 3300,3300,5400,1000,1000,1000, ! 1983
     & 3300,3300,5400,1000,1000,1000, ! 1984
     & 3430,3430,5620,1040,1040,1040, ! 1985
     & 3560,3560,5830,1080,1080,1080, ! 1986
     & 4440,4440,7560,1900,750,600, ! 1987
     & 4950,6350,8900,1950,750,600, ! 1988
     & 5100,6550,9200,2000,750,600, ! 1989
     & 5300,6800,9550,2050,800,650, ! 1990
     & 5550,7150,10000,2150,850,650, ! 1991
     & 5900,7550,10600,2300,900,700, ! 1992
     & 6050,7800,10900,2350,900,700, ! 1993
     & 6250,8050,11250,2450,950,750, ! 1994
     & 6400,8250,11550,2500,950,750, ! 1995
     & 6550,8450,11800,2550,1000,800, ! 1996
     & 6800,8700,12200,2650,1000,800, ! 1997
     & 6950,8950,12500,2700,1050,850, ! 1998
     & 7050,9100,12700,2750,1050,850, ! 1999
     & 7200,9250,12950,2800,1100,850, ! 2000
     & 7450,9550,13400,2900,1100,900, ! 2001
     & 7700,9900,13850,3000,1150,900, ! 2002
     & 7800,10050,15600,3050,1150,950, ! 2003
     & 7950,10250,15900,3100,1200,950, ! 2004
     & 8200,10500,16400,3200,1250,1000, ! 2005
     & 8450,10850,16900,3300,1250,1000, ! 2006
     & 8750,11250,17500,3400,1300,1050, ! 2007
     & 8950,11500,17900,3500,1350,1050, ! 2008
     & 9350,12000,18700,3650,1400,1100, ! 2009
     & 9350,12050,18700,3650,1400,1100, ! 2010
     & 9500,12200,19000,3700,1450,1150, ! 2011
     & 9750,12500,19500,3800,1450,1150, ! 2012
     & 10000,12850,20000,3900,1500,1200, ! 2013
     & 10150,13050,20300,3950,1550,1200, ! 2014
     & 10300,13250,20600,4000,1550,1250, ! 2015
     & 10350,13350,20700,4050,1550,1250/ ! 2016
c Single (including dependent), head, age additions for single
c or head and for each spouse on a joint return. No blindness.
      data limits/
     7 10400,13400,1550,1250,
     8 12000,18000,1600,1300,
     9 12200,18350,1650,1300,
     & 12400,18650,1650,1300,
     1 12550,18800,1700,1350,
     2 12950,19400,1750,1400,
     3 13850,20800,1850,1500,
     4 14600,21900,1950,1550,
     5 15750,23625,2000,1600/
      if(law.le.2016) then
         if(d(3).eq.2d0) then
            threshold=prior(4,law)
         elseif(d(2).eq.2d0.or.mstsurv(int(d(2))).eq.5) then
            threshold=prior(3,law)+d(9)*prior(6,law)
c A survivor has one fewer exemption than a joint return.
            if(d(2).ne.2d0) threshold=threshold-prior(4,law)
c In 1987 seniors skip the standard deduction phase-in.
            if(law.eq.1987.and.d(9).gt.0d0) threshold=threshold+1240
         else
            threshold=prior(1,law)
            if(d(2).eq.4d0) threshold=prior(2,law)
            if(d(205).ge.65d0) then
               threshold=threshold+prior(5,law)
               if(law.eq.1987) then
                  threshold=5650d0
                  if(d(2).eq.4d0) threshold=7050d0
               endif
            endif
         endif
      elseif(d(3).eq.2d0) then
         threshold=limits(1,law)
c No age increment on separate returns.
         if(law.eq.2017) threshold=4050d0
         if(law.eq.2018) threshold=5d0
      elseif(d(2).eq.2d0) then
         threshold=2*limits(1,law)+d(9)*limits(4,law)
      elseif(d(2).eq.4d0.and.mstsurv(int(d(2))).eq.5) then
c Form 502 has a separate survivor threshold before 2018.
         threshold=2*limits(1,law)
         if(law.eq.2017) threshold=16750d0
         if(d(205).ge.65d0) threshold=threshold+limits(4,law)
      else
         threshold=limits(1,law)
         if(d(2).eq.4d0) threshold=limits(2,law)
         if(d(205).ge.65d0) threshold=threshold+limits(3,law)
      endif

c Tax-General 10-805, IRS Pub. 501 Table 1. Count gross income
c before losses or adjustments, without Social Security. TAXSIM
c has net profits, not gross receipts. Use each positive amount
c separately, including each gain before Schedule D netting.
c d(17) includes both spouses' SE income, d(216) the second's.
      profit=max(0d0,d(17)-d(216))+max(0d0,d(216))
     &      +sum(max(0d0,d(211:212)))+sum(max(0d0,d(214:215)))
      divinc=d(12)
      if(.not.ispuf) divinc=divinc-.001d0/mdflate(d)
      gross=max(0d0,d(11))+max(0d0,divinc)+max(0d0,d(14))
     &     +sum(max(0d0,d(18:24)))+max(0d0,c(78))+profit
     &     +max(0d0,d(68))+max(0d0,d(70))+max(0d0,d(72))
     &     +max(0d0,d(224))
      if(extnd(86).gt.0d0) then
         gross=gross+max(0d0,c(8))
      else
c Option 89 also includes two Schedule C amounts in otherprop.
         prop=d(79)
         if(extnd(89).gt.0d0) prop=prop-d(211)-d(212)
         gross=gross+sum(max(0d0,d(73:78)))+max(0d0,prop)
     &        +max(0d0,d(213))
      endif
c Only dependent filers subtract other Maryland subtractions.
c Compare whole cents. A sum can end just below half a cent.
      if(d(105).gt.0d0) gross=gross-sub
      if(law.le.2016) gross=rndup(gross)
      mdmustfile=dnint(100d0*gross).ge.100d0*threshold
      end

c Tax-General 10-704 (2018 Chs. 611 and 612) waives only the
c minimum age for workers without a qualifying child.
      double precision function eicmd19(d,c,law,earned,ecents)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical isexe,agevars,depvars,ispuf,eicunder25,claimedqc
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision mdflate
      eicmd19=0d0
      if(d(3).eq.2d0.or.d(202).lt.0d0.or.d(197).lt.0d0) return
c Use the federal investment total, net of the dividend bump.
c c(179) keeps the .001 dividend bump in 2001-02 even though c(2)
c omits it; before 1996 there is no federal investment-income test.
      ebump=0d0
      if(.not.ispuf.and.int(extnd(49)).ne.12.and.int(d(101)).ge.1996)
     &   ebump=.001d0/mdflate(d)
      prop=centmd(c(179)-ebump,propscale(d,c,.true.))
      if(prop.gt.dy(law)) return
      nkids=min(3,int(d(225)))
c 10-704(c) gives a share of the credit allowable under IRC 32.
      if(d(105).gt.0d0.and.nkids.eq.0) return
      if(claimedqc(d,c,mdflate(d))) return
      call eicage(law,d,eicf)
      if(eicf.eq.0d0) then
         if(law.lt.2018.or..not.eicunder25(d,1)) return
      endif

      m=max(1,int(d(7)))
c Pub. 596: test both limits (strictly) before computing the credit.
      ceiling=amax(law,nkids,m)
      if(ecents.lt.1d0.or.ecents.ge.ceiling) return
      agi=fagimd(d,c,law)
      if(agi.ge.ceiling) return
c At the investment limit the federal test can zero c(59) due
c to the extra .001. Use the Maryland calculation in that case
c too, as for the age waiver and alimony.
      if(eicf.ne.0d0.and.earned.eq.c(37)) then
         eicmd19=c(59)
         if(c(59).gt.0d0.or.prop.lt.dy(law)) return
      endif
c Form 502, Instruction 18. Under option 88 look the credit up in
c the Pub. 596 table when there is no federal credit to copy, as
c with the minimum age waived, or when nonprop is in c(37).
      if(extnd(88).gt.0d0.and.law.le.2025) then
         call eictable(law,nkids,m,ecents,agi,eicmd19,eicpo)
         return
      endif
      higher=max(c(2),earned)
      phaseout=rtless(law,nkids)*max(0d0,higher-ymaxf(law,nkids,m))
      eicmd19=max(0d0,min(rtbase(law,nkids)*earned,
     &                    crmax(law,nkids,m)-phaseout))
      end

c Deflation factor nlaw applies to federal inputs and outputs when
c the requested state law year exceeds Maryland's last modeled year.
      double precision function mdflate(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      lawst=int(d(101))+int(extnd(79))
      mdflate=1d0
      if(lawst.gt.2025) then
         lawf=lawst
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         mdflate=xndxa(lawf)/xndxa(2025)
      endif
      end

c Option 49, PUF, <=1986 and 2001-02 already omit the dividend
c increment from federal AGI.
      double precision function mdbump(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      logical isexe,agevars,depvars,ispuf
      double precision mdflate
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      iyr=int(d(101))
      mdbump=0d0
      if(ispuf.or.int(extnd(49)).eq.12.or.iyr.le.1986
     &   .or.iyr.eq.2001.or.iyr.eq.2002) return
      mdbump=.001d0/mdflate(d)
      end

c Federal AGI without the .001 that taxsim.for adds to dividends.
      double precision function agimd(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision mdbump,mdflate
      i49=int(extnd(49))
      bump=mdbump(d)
      agimd=c(2)-bump
      ssa=c(84)
      if(c(79).eq.0d0.or.bump.eq.0d0) return
      mst=int(d(2))
      if(i49.eq.2) mst=0
c Option 86 supplies c(79) only for separate filers in law87.
c Keep the federal value for those filers (also see issue 369).
      if(c(227).ne.0d0.or.(extnd(86).gt.0d0.and.
     &   (mst.eq.3.or.mst.eq.6))) return
c Apply IRC 86(a) in double precision. Remove the dividend
c from provisional income before applying either rate or the cap.
c law87 saves the excess over the (possibly indexed) base in
c c(218), including 2020 UI before the later AGI adjustments.
c law24 uses that slot for gains. Its base is c(203) and c(2)
c includes c(79). Both routines store benefits after 49 in c(84).
c Before 1994 law87 has only the 50% band and no c(218).
      if(d(101).lt.1994d0) then
         over=max(0d0,agimd-c(79)+.5d0*ssa-c(203))
         agimd=agimd-c(79)+.5d0*min(over,ssa)
         return
      elseif(d(101).le.2023d0) then
         over=max(0d0,c(218)-bump)
      else
         over=max(0d0,agimd-c(79)+.5d0*ssa-c(203))
      endif
      band=filing(mst,9000.,12000.,9000.,0.)/mdflate(d)
      taxable=.5d0*min(over,band,ssa)+.85d0*max(0d0,over-band)
      agimd=agimd-c(79)+min(.85d0*ssa,taxable)
      end

c Absolute scale for the rounding error only. nlaw has restored
c the option 49 slot. Option 89 has already remapped the inputs.
c Keep the two capital gains separate even if their sum is small.
      double precision function propscale(d,c,eic)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical eic
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer, parameter :: gains(*)=(/18,68,70/)
      iomit=int(extnd(49))
      propscale=0d0
      if(iomit.ne.12) propscale=abs(d(12))
      if(iomit.ne.14) propscale=propscale+abs(d(14))
c The loss cap replaces the net gain in AGI. EIC investment
c income omits losses on both Schedule D and Schedule E.
      if(c(5).lt.c(6)) then
         if(.not.eic) propscale=propscale+abs(c(6))
      elseif(.not.eic.or.c(6).gt.0d0) then
         do j=1,size(gains)
            i=gains(j)
            if(i.ne.iomit) propscale=propscale+abs(d(i))
         enddo
      endif
      if(eic.and.c(8).le.0d0) return
c Schedule E is supplied as a total under option 86.
      if(extnd(86).gt.0d0) then
         propscale=propscale+abs(c(8))
      else
         do i=73,78
            if(i.ne.iomit) propscale=propscale+abs(d(i))
         enddo
c Option 89 added two Schedule C inputs before option 49.
c For AGI, earnscale already includes each surviving input.
         if(iomit.ne.79) then
            prop=d(79)
            if(extnd(89).gt.0d0) then
               prop=prop-d(211)-d(212)
               do i=211,212
                  if(eic.or.i.eq.iomit) propscale=propscale+abs(d(i))
               enddo
            endif
            propscale=propscale+abs(prop)
         endif
         if(iomit.ne.213) propscale=propscale+abs(d(213))
      endif
      end

c Wages and self-employment combine two filers before nlaw.
      double precision function earnscale(d,iomit)
      implicit double precision(a-h,o-z)
      dimension d(255)
      double precision mdflate
      common/xcom/x(55)
      flate=mdflate(d)
      earnscale=0d0
      if(iomit.ne.11) earnscale=(abs(x(11))+abs(x(12)))/flate
     &   +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
      if(iomit.ne.17) earnscale=earnscale+abs(d(17)-d(216))
     &                         +abs(d(216))
      do i=211,215
         if(i.ne.213.and.i.ne.iomit) earnscale=earnscale+abs(d(i))
      enddo
      end

c Add the remaining income terms, adjustments and section 86
c operands. No amount for the return is computed from this sum.
      double precision function agiscale(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      double precision eblf,mdflate
      logical capped
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer, parameter :: gains(*)=(/18,68,70/)
      integer, parameter :: fields(*)=(/19,20,21,22,23,24,72,82,224/)
      iomit=int(extnd(49))
      iyr=int(d(101))
      flate=mdflate(d)
c From 2021 Form 461 caps Schedule C plus E at eblf(iyr,d). Count
c only the allowed loss and any passive rent loss c(151) in AGI.
      capped=iyr.ge.2021.and.c(226).gt.0d0
      if(capped) then
         agiscale=0d0
         if(iomit.ne.12) agiscale=abs(d(12))
         if(iomit.ne.14) agiscale=agiscale+abs(d(14))
         if(c(5).lt.c(6)) then
            agiscale=agiscale+abs(c(6))
         else
            do j=1,size(gains)
               i=gains(j)
               if(i.ne.iomit) agiscale=agiscale+abs(d(i))
            enddo
         endif
         if(iomit.ne.11) agiscale=agiscale
     &      +(abs(x(11))+abs(x(12)))/flate
     &      +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
         allowed=eblf(iyr,d)/flate
         if(iomit.eq.2.and.d(2).eq.2d0) allowed=.5d0*allowed
         agiscale=agiscale+abs(allowed)+abs(c(17))
         if(extnd(86).le.0d0.and.iomit.ne.73)
     &      agiscale=agiscale+abs(min(0d0,c(151)))
      else
         agiscale=propscale(d,c,.false.)+earnscale(d,iomit)+abs(c(17))
      endif
      do j=1,size(fields)
         i=fields(j)
         if(i.ne.iomit) agiscale=agiscale+abs(d(i))
      enddo
      mst=int(d(2))
      if(iomit.eq.2) mst=0
c In 2020 only, law87 subtracts Form 1040 line 10b cash gift c(235).
      if(iyr.eq.2020.and.c(235).gt.0d0) agiscale=agiscale+abs(c(235))
c Skip the section 86 calculation when agimd takes the override.
      if(c(227).ne.0d0.or.(extnd(86).gt.0d0.and.
     &   (mst.eq.3.or.mst.eq.6))) then
         agiscale=agiscale+abs(c(79))
         return
      endif
      if(c(79).gt.0d0) agiscale=agiscale+c(84)+abs(c(79))
     &                        +abs(c(203))
      end

c Round only for worksheet limits. Test the distance to the
c half cent without adding the allowance to income. Even with
c large offsets, rounding can advance at most one cent.
      double precision function centmd(x,scale)
      implicit double precision(a-h,o-z)
      integer(kind=8) whole
      cents=100d0*x
      whole=floor(cents,kind=8)
      frac=cents-whole
      tol=64d0*epsilon(1d0)*100d0*scale
      if(frac.gt.0d0.and..5d0-frac.le.tol) whole=whole+1
      centmd=whole/100d0
      end

      double precision function fagimd(d,c,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      fagimd=centmd(agimd(d,c),agiscale(d,c))
      end

c Steps of federal AGI above start. Option 88 counts part of a step
c as a whole one, in cents. Otherwise steps are continuous, and
c rounding the income would distort the one-cent marginal rate.
      double precision function stepmd(d,c,law,start,width)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).ne.0) then
         over=fagimd(d,c,law)-start
      else
         over=agimd(d,c)-start
      endif
      stepmd=rup(over,width)/width
      end

c Personal exemption. With option 88, income at the top of a band
c stays in it (Tax-General 10-211(c)); tablk3 would move it up.
      double precision function exmd(table,d,c,law)
      implicit double precision(a-h,o-z)
      dimension table(2,6),d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      y=c(2)
      if(int(extnd(88)).ne.0) y=fagimd(d,c,law)-.005d0
      exmd=tablk3(table,6,y,d)
      end

c Form 502 resident worksheets, 2017-25. Both Maryland routines
c apply the filing test before computing nonrefundable credits.
      subroutine mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical mdmustfile,uisplit
      common/xcom/x(55)
      common/uisplitc/uisplit
      double precision mdbump,mdflate,fd(255),loweragi
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer, parameter :: business(*)=(/17,211,214,212,215/)
c Tax-General 10-809 preserves refundable credits for nonfilers.
      if(.not.mdmustfile(d,c,law,sub)) taxbc=0d0
c IRC 32(c)(2), EIC Worksheet B and Tax-General 10-709.
c Federal earny (c(37)) already includes signed business income
c less half the SE tax, after option 49. Remove only the nonprop
c it included (e.g. taxable alimony, #267). nlaw restored d(21).
      iomit=int(extnd(49))
      other=d(21)
      if(iomit.eq.21) other=0d0
      earned=max(0d0,c(37)-other)
      scale=earnscale(d,iomit)+.5d0*abs(c(175))
      if(other.lt.0d0.and.c(37).eq.0d0) then
c A negative adjustment can hide wages at earny's zero floor.
c Neither federal routine saves the signed amount before flooring.
         profit=0d0
         do j=1,size(business)
            i=business(j)
            if(i.ne.iomit) profit=profit+d(i)
         enddo
         if(iomit.ne.11) profit=profit+d(11)
         earned=max(0d0,profit-.5d0*c(175))
      else
         scale=scale+abs(other)
      endif
      ecents=centmd(earned,scale)
      base=eicmd19(d,c,law,earned,ecents)
c 2021 Ch. 40 restricts 18A.1 to individuals without a qualifying
c child. Joint filers use 18A and 21A even in 2020.
      if(law.ge.2020.and.d(2).ne.2d0.and.int(d(225)).eq.0) then
         if(law.le.2022) base=min(base,530d0)
         eicno=min(taxbc,base)
         eicref=max(0d0,base-taxbc)
      else
c 18A and 21A. Subtract the full precredit tax on 21A line 2.
         pct=.45d0
         if(law.eq.2017) pct=.27d0
         if(law.eq.2018.or.law.eq.2019) pct=.28d0
         eicno=min(taxbc,.5d0*base)
         eicref=max(0d0,pct*base-taxbc)
      endif

c 18B lines 1-5, Tax-General 10-709. Use federal AGI before
c Maryland subtractions. No EIC investment or age test here.
      ptcr=0d0
      if(d(105).gt.0d0.or.taxbc.le.eicno) return
c Both tests allow equality, in cents. SE tax has fractional cents.
      guideline=povertf(law,int(d(7)+d(8))-1)
      if(max(fagimd(d,c,law),ecents).le.guideline)
     &   ptcr=min(.05d0*earned,taxbc-eicno)
      return

c Worksheet 13D uses the pension shares from Worksheet 13A,
c including any pension received by a spouse under 65.
      entry mdtwo(d,c,uided,puiex,suiex,care,pent,pens,
     &            pt,ps,two,off)
c Keep the dividend increment out of both spouses' incomes.
      bump=mdbump(d)
      fed=c(2)-uided-bump
      call uiowned(d,c,fd)
      uit=puiex
      uis=suiex
c IRC 85(c) excludes benefits per recipient. When Maryland
c subtracts them all, puiex and suiex already cover gross UI.
      iyr=int(d(101))
      if(uisplit.and.(iyr.eq.2009.or.iyr.eq.2020).and.
     &   uit+uis.eq.0d0.and.d(82)-c(78).ge..005d0) then
         uilim=merge(2400d0,10200d0,iyr.eq.2009)/mdflate(d)
         uit=min(uilim,d(82)-d(180))
         uis=min(uilim,d(180))
      endif
      i=int(extnd(49))
c nlaw restores excluded amounts before the state calculation.
      if(i.eq.20.or.i.eq.72.or.i.eq.22) fd(i)=0d0
      if(i.eq.11) fd(85:86)=0d0
      if(i.eq.82) then
         fd(82)=0d0
         fd(180)=0d0
         uit=0d0
         uis=0d0
      endif
      if(i.eq.17) then
         fd(17)=0d0
         fd(216)=0d0
      endif
      if(i.ge.211.and.i.le.215.or.i.ge.74.and.i.le.79) fd(i)=0d0
c Allocate the Form 461 addback in proportion to losses.
c Leave shared losses in splitagi's residual. Option 86
c replaces Schedule E with its total.
      if(c(226).gt.0d0) then
         blosst=max(0d0,fd(216)-fd(17))+sum(max(0d0,-fd(211:212)))
         blosss=max(0d0,-fd(216))+sum(max(0d0,-fd(214:215)))
         eloss=sum(max(0d0,-fd(74:79)))+max(0d0,-fd(213))
         if(extnd(86).gt.0d0) eloss=max(0d0,-c(8))
         addback=c(226)/max(c(226),blosst+blosss+eloss)
         uit=uit-addback*blosst
         uis=uis-addback*blosss
      endif
c Cancel splitagi's deduction when option 87 omits it from AGI.
c splitagi already handles federal years before 1990.
      if(extnd(87).gt.0d0.and.iyr.ge.1990.and.iyr.le.2023.and.
     &   iyr.ne.2011.and.iyr.ne.2012) then
         uit=uit-c(209)/2
         uis=uis-c(210)/2
      endif
      call splitagi(fed,uit,uis,fd,c,h,w)
c With a spouse of 65 or older, use the exclusion's pension split.
c Nobody younger has an exclusion, so splitagi's age 55 split
c stays. Benefits stay at 55.
      shift=0d0
      if(max(d(205),d(206)).ge.65d0) then
         call penalloc(d,fd(20)+fd(72),55,oldp,olds)
         shift=pent-oldp
         h=h+shift
         w=w+(pens-olds)
      endif
      call penalloc(d,c(79),55,ht,wt)
      shared=(fd(22)+care)/2
      loweragi=min(h-ht-pt,w-wt-ps)-shared
      two=max(0d0,loweragi)
c Preserve the existing rounding of state AGI outside the fix.
c A shared dividend used to reduce the increment by half below
c the cap. Where ownership changes keep only a half-cent guard.
      off=0d0
c Use original pension and Social Security on both rate passes.
      if(x(19).eq.0d0.and.x(20).eq.0d0.and.all(fd.eq.d).and.
     &   care.eq.0d0.and.d(72).eq.0d0)
     &   off=min(1200d0,max(0d0,loweragi+bump/2))-min(1200d0,two)
      if(abs(uit-puiex-uis+suiex).ge..005d0.or.
     &   (abs(shift).ge..005d0.and.x(19).gt.0d0)) off=.99d0*bump
      end

c Form 502 line 9 (Tax-General 10-208(e), 1978 Md. Ch. 42).
c Form 2441 expenses in c(204) already reflect each spouse's
c wages, business profit or loss and deductible SE tax. Keep
c Maryland's own dollar limit in 2021 and under option 79.
      double precision function mdcare(expense,nqual,law,sep)
      implicit none
      double precision expense,cap
      integer nqual,law,sep
      mdcare=0d0
      if(law.lt.1978.or.sep.eq.2) return
      cap=2000d0
      if(law.ge.1982) cap=2400d0
      if(law.ge.2003) cap=3000d0
      mdcare=max(0d0,min(expense,cap*min(2,nqual)))
      end

c Could itemizing raise the federal minimum tax of 1977-82? Interest,
c gifts and other items above 60 percent of income were a preference.
c With no regular tax, income is low and they reach the minimum tax
c only beside capital gains. Leave out what mtr adds, so a return
c and its marginal pass agree. A large step in gains (option 52)
c stays in if it can bring the minimum tax beside itemized
c deductions. Of these,
c 60 to 100 percent of income count. The first $10,000 of preferences
c are free, and from 1979 the first $20,000 of income after the
c deductions with 60 percent of gains, half on a separate return.
c Taxes don't count among the 60 to 100 percent then (Form 6251).
c From 1979 the other preferences have a tax of their own, the same
c with either deduction. Amounts are in the state year's dollars.
      logical function mdpref(d,c)
      implicit double precision(a-h,o-z)
      logical mintax
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mtrstep/fdiff,mtr
      flate=stflate(d)
      iyear=int(d(101))
c A short-term loss comes off the gains first. Leave no doubt out: take
c 60 percent of gains from 1978 (sales after October), and take the
c larger excess deductions, with or without the taxes, one of which
c option 49 can have left out.
      gains=d(70)
      gnet=max(0d0,gains+min(0d0,d(68)))
      if(int(extnd(49)).eq.68) gnet=max(0d0,gains)
      prefs=max(0d0,d(81))+max(0d0,d(164))
      free=1d4/flate
      if(d(2).eq.3d0.or.d(2).eq.6d0) free=free/2
      if(iyear.le.1978) then
         extra=max(0d0,min(c(30),max(0d0,c(2)))-.6d0*max(0d0,c(2)))
         share=.5d0
         if(iyear.eq.1978) share=.6d0
         mintax=share*gnet+prefs+extra.gt.free
      else
         taxes=d(50)+d(51)+d(52)+d(54)+d(55)
         extra=max(0d0,c(30)-taxes-.6d0*max(0d0,c(2)-taxes))
         extra=max(extra,c(30)-.6d0*max(0d0,c(2)))
         mintax=c(2)-c(30)-c(83)+.6d0*gnet+extra.gt.2*free
      endif
      if(mtr.eq.70.and..not.mintax) gains=gains-fdiff/flate
      own81=d(81)
      own164=d(164)
      if(mtr.eq.81) own81=own81-fdiff/flate
      if(mtr.eq.164) own164=own164-fdiff/flate
      prefs=max(0d0,own81)+max(0d0,own164)
      if(int(extnd(49)).eq.70) gains=0d0
      mdpref=iyear.le.1982.and.(gains.gt..005d0/flate.or.
     &   prefs.gt.1d-6)
      end

c Are the deductions other than state tax more than the zero bracket
c amount? A marginal pass follows its base run: whether the step
c decides it turns on state tax paid, which isn't known. tcalc
c makes an itemized trial, d(4) = -1, and a standard one.
c fedinc is federal income after all itemized deductions. A gift
c beside the zero bracket amount can leave no federal tax although
c itemizing would. Then the rule isn't for this return.
      logical function mditem(d,other,zba,fedinc)
      implicit none
      double precision d(255),other,zba,fdiff,wcent,fedinc
      integer mtr,k
      logical, save :: base(2)=.false.
      common/mtrstep/fdiff,mtr
      k=1
      if(d(4).eq.-1d0) k=2
c Schedule A and the zero bracket amount are in cents.
      mditem=wcent(other,d).gt.wcent(zba,d)+1d-6
      if(d(101).ge.1982d0.and.wcent(fedinc,d).gt.1d-6) mditem=.false.
      if(fdiff.eq.0d0) then
         base(k)=mditem
      else
         mditem=base(k)
      endif
      end

      subroutine mdtax77(d,c,statax,law)
c 2024 rates from https://learn.valur.com/maryland-income-tax/
c 2024 chcr seems off see https://www.marylandtaxes.gov/tax-credits.php
c no source for 2024 stdm,pex just guessed
      implicit double precision (A-H,O-Z)  
      parameter(last=2025,las=1) 
      common/mrhc/mrh                                    
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ptcr,amt,fedtax,
     &rcred,refcr,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),own(255)
      dimension tab92(2,5),tab(2,4),tab95(2,4),tab08(2,8)
     &,tab12(2,8),tab9507(2,4)
     &,tbase8(2,8),tbas12(2,8),tb92(2,5)                                        
     &,stds(2,2019:last),stdm(2,2019:last)                                      
      dimension tab25(2,10,2)
      dimension pex(1977:last),xmp(1977:last),eicr(1998:2016)
      dimension chra(2,2019:2021),chcra(2,2019:2021)
      double precision mdcare
      integer sep                                                               
      common/uisplitc/uisplit
      logical mdpref,mditem,over,norule,ruled
      common/mdrulec/norule,ruled
      common/mtrstep/fdiff,mtr
      double precision, save :: mill0(2)=0d0
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension clean(255)
      logical in,uisplit,dep502,mdmustfile
      namelist/md21/credno,eldcr,ptcr,earncr,eicno,eicref,
     & credref,refcr,chref,credit,chcr,rebate

c guessed at std[sm] for 2025                       
      data stds/                                                                
     9 1500d0,2250d0, 1550d0,2300d0, 1550d0,2350d0, 1600d0,2400d0,
     3 1700d0,2550d0, 1800d0,2700d0,2*3350d0/
      data stdm/                                                                
     9 3050d0,4550d0, 3100d0,4650d0, 3100.d0,4700.d0, 3200.d0,4850.d0,
     3 3450d0,5150d0, 3650d0,5450d0,2*6700d0/                                        
c Form 502CR Part B and Worksheet 21B. Individual, then joint.
c https://mgaleg.maryland.gov/2020RS/Statute_Web/gtg/gtg.pdf#page=254
      data chra/92000,143000, 92950,144450, 95900,149050/
      data chcra/50000,75000, 50500,75750, 52100,78150/
      data eicr/2*.1d0,.15d0,2*.16d0,.18d0,4*.2d0,7*.25d0,
     &          .255d0,.26d0/
c tables for 1992-94                                                            
      data tb92/                                                                
     &        1000.0d0, 2.0d0, 2000.0d0, 3.0d0, 3000.0d0, 4.0d0,                
     &      150000.0d0, 5.0d0,    1.e20, 6.0d0/                                 
      data tab95/                                                               
     &        1000.0d0, 2.0d0, 2000.0d0, 3.0d0, 3000.0d0, 4.0d0,                
     &           1.e20, 5.0d0/                                                  
c Rates for 2008-2011                                                           
      data tbase8/                                                              
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0 ,             
     &            2.e5, 4.75d0,    35.e4, 5.0d0 ,     5.e5, 5.25d0,             
     &            1.e6, 5.50d0,    1.e20, 6.25d0/                               
c Rates for 2012+                                                               
      data tbas12/                                                              
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0 ,             
     &           15.e4, 4.75d0,   175.e3, 5.0d0 ,   225.e3, 5.25d0,             
     &            3.e5, 5.50d0,    1.e20, 5.75d0/                               
      data tab /                                                                
     &        1000.0d0, 2.0d0 , 2000.0d0, 3.0d0 , 3000.0d0, 4.0d0,              
     &           1.e20,5.0d0 /                                                  

      data tab25/
     s    1000,2.00d0,    2000,3.00d0,    3000,4.00d0, 100000,4.75d0,
     &  125000,5.00d0,  150000,5.25d0, 250000,5.50d0, 500000,5.75d0,
     & 1000000,6.25d0,    1d20,6.50d0,
     m    1000,2.00d0,    2000,3.00d0,   3000,4.00d0, 150000,4.75d0,
     &  175000,5.00d0,  225000,5.25d0, 300000,5.50d0, 600000,5.75d0,
     & 1200000,6.25d0,    1d20,6.50/

      dimension tab25s(3,10),tab25m(3,10)
      data tab25s/
     &    1000,2.00d0,    0d0,   2000,3.00d0,  10.00d0,   
     &    3000,4.00d0,   30d0, 100000,4.75d0,  52.50d0, 
     &  125000,5.00d0,302.5d0, 150000,5.25d0, 615.00d0,
     &  250000,5.50d0,  990d0, 500000,5.75d0,1615.00d0,
     & 1000000,6.25d0, 4115d0,   1d20,6.50d0,6615.00d0/
      data tab25m/
     &    1000,2.00d0,      0d0,   2000,3.00d0,  10.00d0,
     &    3000,4.00d0,     30d0, 150000,4.75d0,  52.50d0,
     &  175000,5.00d0, 427.50d0, 225000,5.25d0, 865.00d0,
     &  300000,5.50d0,1427.50d0, 600000,5.75d0, 217750d0,
     & 1200000,6.25d0,5177.50d0,   1d20,6.50d0,8177.50d0/

c maximum allowable exclusion 
c from pension exclusion computation worksheet 
      data pex/                                                                 
     &           3200.0d0,  5200.0d0,  5700.0d0,  6400.0d0,  7400.0d0,          
     &           8700.0d0,3*8500.0d0,  8600.0d0,  9100.0d0,  9500.0d0,          
     &          10100.0d0, 10800.0d0, 11800.0d0, 12300.0d0, 13100.0d0,          
     &          13600.0d0, 13800.0d0, 14400.0d0, 15000.0d0, 15900.0d0,          
     &          16100.0d0, 16500.0d0, 17300.0d0, 18500.0d0, 19900.0d0,          
     &          20700.0d0, 21500.0d0, 22600.0d0, 23600.0d0, 24000.0d0,          
     &          24500.0d0, 26100.0d0, 26300.0d0, 27100.0d0, 27800.0d0,          
     &          29000.0d0, 29200.0d0, 29400.0d0, 29900.0d0, 30600.0d0,          
     &          31100.0d0, 33100.0d0, 34300.0d0, 34300d0,   36200.d0,
     4          39500d0, 41200d0/                                
      data xmp/                                                                 
     &        10*800.0d0, 2*1000.0d0, 2*1100.0d0, 7*1200.0d0, 1750.0d0,         
     &        2*1850.0d0,   2100.0d0, 6*2400.0d0, 17*3200.0d0,
     &        las*3200.d0/                  
      dimension xmp08(2,7,2),xmp12(2,6,2),ixmp(7)
      data xmp08/
     & 100000.d0,3200.d0,125000.d0,2400.d0,150000.d0,1800.d0,      
     & 175000.d0,1200.d0,200000.d0,1200.d0,250000.d0, 600.d0,
     &     1.d20,600.d0,
     & 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,      
     & 175000.d0,2400.d0,200000.d0,1800.d0,250000.d0,1200.d0,
     &     1.d20,600.d0/

      data xmp12/
     s 100000.d0,3200.d0,125000.d0,1600.d0,150000.d0, 800.d0,
     s 175000.d0,   0.d0,200000.d0,   0.d0,    1.d20,   0.d0,
     j 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,
     j 175000.d0,1600.d0,200000.d0, 800.d0,    1.d20,   0.d0/

      data ixmp/1,2,1,2,1,1,1/
      mst = int(d(2))                                                        
      txp = d(7)                                                             
      sep = 1                                                                   
      penexc=0.d0
      twoear=0.d0
      off=0d0
      capded=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       

c Taxable refunds                                                               
      fagi = c(2)-mrh*16d-4
      dep502=d(105).gt.0d0.and.in(law,2007,2009)
      if(dep502) then
c Remove TAXSIM's dividend before applying the Maryland limits.
c Option 49 can already have excluded the dividend federally.
         fagi=c(2)
         if(int(extnd(49)).ne.12) fagi=fagi-.001d0
      endif
      agi  = fagi-d(22)
      chexp=mdcare(c(204),nfedcare(d),law,sep)
      agi=agi-chexp
c Before 1987 a loss first meets the additions below.
      if(law.ge.1987) agi=max(0d0,agi)

c Pension exclusion -- does not include IRA as d(20) for the base            
      penmax = max(0.0d0,pex(law)*d(9)-d(91))                             
c      penexc = twn(d(72)+d(20),0.d0,penmax)
c      if(mst.eq.2.and.d(9).lt.2.and.d(9).gt.0) then                       
c         subh = 0.                                                              
c         subw = penexc                                                          
c      endif                                                                     

      retinc=d(20)+d(72)
      if(mst.eq.2.and.law.ge.1993) then
         if(int(extnd(49)).eq.20) retinc=d(72)
         if(int(extnd(49)).eq.72) retinc=d(20)
      endif
      call penalloc(d,retinc,merge(65,59,law.ge.1993),pent,pens)
      call penalloc(d, d(91),65,ssit,ssis)
c Form 502 Worksheet 13A uses each spouse's own benefits.
c A downward pension rate step can take either share below zero.
      subt=twn(pex(law)-ssit,0d0,max(0d0,pent))
      subs=twn(pex(law)-ssis,0d0,max(0d0,pens))
      if(d(205).lt.65) subt=0
      if(d(206).lt.65) subs=0
      penexc=subt+subs
      agi=agi-penexc
      if(law.ge.1987) agi=max(0d0,agi)
c Taxable Social Security                                                       
      if(law.ge.1985)agi = agi-c(79)
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
      iexyr=int(d(101))
      if(int(extnd(49)).eq.14) iexyr=law
c Article 81 sec. 280B counts people, not personal exemptions.
      people=txp
      if(law.le.1986.and.d(105).gt.0d0) people=1d0
c Half of the preferences of IRC 57 above $10,000 a person. They
c include the untaxed part of a long-term gain (57(a)(9)(A), 92
c Stat. 2868). Only the 1979-82 federal calculation leaves it out
c of c(36). In 1982 there is no Form 4625, so add up its parts.
c The federal return's year counts here, not iexyr.
      if(law.le.1986) then
         prefs=c(36)
         if(in(int(d(101)),1979,1982)) then
            if(int(d(101)).eq.1982) then
               prefs=c(35)
               if(int(extnd(49)).ne.81) prefs=prefs+max(0d0,d(81))
            endif
            prefs=prefs+c(7)
            if(int(extnd(49)).ne.18)
     &         prefs=prefs+.6d0*max(0d0,d(18))
         endif
         agi=agi+.5d0*max(prefs-10000d0*people,0d0)+divexc(d,c,iexyr)
      endif
c A claimed filer has no exemption, d(7), but is one person too.
c With option 49 at 14 the interest isn't in federal income.
      if(law.eq.1980.and.int(extnd(49)).ne.14)
     &   agi=agi-twn(d(14),0d0,200*max(1d0,d(7)))
      if(law.ge.1980.and.law.le.1986)agi=agi-min(c(25),50*d(7))         

c RELIEF Act (2021 Ch. 39). Assume qualifying UI. Subtract only
c benefits included in FAGI, after the 2020 federal exclusion.
      uided=0d0
      puiex=0d0
      suiex=0d0
      if(in(law,2020,2021).and.d(82).gt.0d0) then
         uilim=filing(mst,75000.,100000.,100000.,75000.)
         if(d(3).eq.2d0.or.d(105).gt.0d0) uilim=75000d0
         if(fagimd(d,c,law).le.uilim) then
            uided=max(0d0,c(78))
            agi=agi-uided
c Remove each spouse's part from the two-income subtraction: gross
c pay, or before 1987 what federal income has of it, as in mdtwo.
            call uiowned(d,c,own)
            suiex=own(82)/2d0
            if(uisplit) suiex=own(180)
            puiex=own(82)-suiex
         endif
      endif

c two-income married couple subtraction
      if(law.ge.1982.and.law.le.1986)agi = agi+c(32)                       
      if (mst.eq.2.and.c(2).gt.0.d0) then                                  
        if(law.eq.1992) then
c 1992 First Special Session ch. 2, section 3. Use each spouse's
c wages and net self-employment as personal service compensation.
          twoear=careearn(d)
        elseif(law.ge.1993) then
c 1993 ch. 256 substitutes each spouse's modified Maryland AGI.
          call mdtwo(d,c,uided,puiex,suiex,chexp,pent,pens,
     &               subt,subs,twoear,off)
        endif
        twoear=min(1200d0,twoear)
        if(in(law,1992,1994)) then
          if(fagimd(d,c,law).gt.150000d0) twoear=min(1000d0,twoear)
        endif
        if(law.eq.1998) twoear=min(1154d0,twoear)
        agi = max(0.0d0,agi-twoear-off)
      endif
      if(law.ge.1984) agi = agi-xjobs(d,law)
      if(law.le.1986) agi=max(0d0,agi)
c 1985 is correct; not 1984:controller ask some to withhold until law           
c          is passed on ssagi & whether or not taxable                          
c Capital gains, 1987-91. Tax-General 10-207(i) subtracts a share of
c the net capital gain of IRC 1222(11): long-term gain over a net
c short-term loss. A short-term gain gets nothing.
c Option 49 can leave either gain out of federal income.
      gainl=merge(0d0,d(70),int(extnd(49)).eq.70)
      gains=merge(0d0,d(68),int(extnd(49)).eq.68)
      gainlt=max(0d0,min(c(5),gainl,gainl+gains))
      if(in(law,1987,1990)) agi=agi-.4d0*gainlt
      if(law.eq.1991.and.gainlt.gt.0d0) then
        if(mst.eq.2) then
           astep=min(.3d0*gainlt,15000d0)
           bstep=max((fagi-gainlt)-100000d0,0d0)*.5d0
        else
           astep=min(.3d0*gainlt,7500d0)
           bstep=max((fagi-gainlt)-50000d0,0d0)*.5d0
        endif
        capded = max(astep-bstep,0.0d0)                                         
        agi = agi-capded                                                        
      endif                    
c Standard Deduction                                                            
c A dependent has no personal exemption but uses the single limits.
c https://mgaleg.maryland.gov/2019RS/Statute_Web/gtg/gtg.pdf#page=222
      txpded=max(1d0,txp)
c Article 81 sec. 282 (1979 Ch. 211): $3,000 on a joint return and
c $1,500 on any other. Heads and survivors have the single limit.
      if((mst.eq.4.or.mst.eq.7).and.law.ge.1987) txpded=txpded+1
      if(law.le.1978) then
        stded = min(txpded*500.,.1*max(0.0d0,agi))                              
      else if(law.ge.1979.and.law.le.1986) then                                 
        stded = min(txpded*1500.,.13*max(0.0d0,agi))                            
c 1989 Ch. 9, sections 2 and 8: from 1989 the minimum is $1,500, and
c an exemption of $1,000 replaces the $800 for age or blindness.
      else if(law.le.1988) then
        stded = twn(.15*agi,txpded*1000.d0,txpded*2000.d0)                      
        stded = stded+(d(9)+d(10))*800.                                   
      else if(law.le.2017) then
        stded = twn(.15*agi,txpded*1500.d0,txpded*2000.d0)                      
      else if(law.eq.2018) then                                                 
          stded = twn(.15*agi,txpded*1500.d0,txpded*2250.d0)                    
      else if(law.ge.2019) then
        if(mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5) then                   
          stded = twn(.15*agi,stdm(1,law),stdm(2,law))
        else                                                                    
          stded = twn(.15*agi,stds(1,law),stds(2,law))  
        endif                                                                   
      endif                   
c Itemized Deductions                                                           
      xitded = 0.           
      if(law.le.1990) then                                                 
         xitded = max(c(30)-d(50),c(3))                             
      elseif(in(law,1991,2017)) then
         if(c(26).gt.0d0.and.c(30).gt.0d0) then
c Worksheet 14A starts with Schedule A after the federal limit.
c Use federal AGI before Maryland subtractions. c(35) excludes
c medical, investment interest, casualty and gambling losses.
            base14=fagimd(d,c,law)
            msch=mst
            if(law.ge.2013) msch=mstsurv(mst)
            call peaselimit(int(d(101)),msch,base14,c(35),cut,cap)
            feditems=c(30)-cut
            if(extnd(61).gt.0d0) feditems=min(feditems,extnd(61))
c Remove income tax, retaining elected sales tax. From 1993
c ch. 255, prorate over just the items subject to the limit.
            taxpaid=0d0
            if(c(208).eq.0d0.and.c(215).eq.c(217))
     &         taxpaid=c(215)
c For 2013 Worksheet 14A with a later federal SALT cap, remove
c only income tax left after property tax uses the cap.
            if(law.eq.2013.and.mst.eq.2.and.c(208).eq.0d0.and.
     &         int(d(101)).ge.2018)
     &         taxpaid=max(0d0,d(50)-(c(217)-c(215)))
            if(law.ge.1993.and.c(35).gt.0d0)
     &         taxpaid=taxpaid*(1d0-cut/c(35))
            xitded=max(0d0,feditems-taxpaid)
            if(law.eq.2013) then
c Parts I-II. Only Maryland itemizers add the excess federal
c deduction on Form 502 line 5. Part III still uses the actual
c federal reduction to apportion the income tax on line 17b.
               excess=max(0d0,base14-178150d0/sep)
               prot=c(35)
c Federal years without Pease have no base in c(35).
               if(mst.eq.2.and..not.in(int(d(101)),1991,2017))
     &            prot=c(30)
               tentative=c(30)-min(.03d0*excess,.8d0*prot)
               addback=max(0d0,feditems-tentative)
c Worksheet 13D line 2 includes the addition. Share it equally
c and compare itemizing with the standard deduction after 13D.
               gain=0d0
               if(mst.eq.2.and.addback.gt.0d0) then
                  call mdtwo(d,c,uided-addback,puiex,suiex,chexp,
     &                       pent,pens,subt,subs,both,off2)
                  gain=min(1200d0,both)-twoear
               endif
               if(xitded-addback+gain.gt.stded) then
                  agi=agi+addback-gain
               else
                  xitded=0d0
               endif
            endif
         endif
      else if(law.ge.2018) then 
         if(c(26).gt.0d0.and.c(30).gt.0d0) then
            cap=10000.d0
            capsalt=min(cap,d(50)+d(51))
            capptax=min(cap,d(51))
            xitded=max(0.d0,c(30)-capsalt)+capptax
         endif
      endif

c Itemized deduction phaseout
      if(law.ge.2025) then
         xitdedpo=.075d0*max(0d0,c(2)-200000d0/sep)
      else
         xitdedpo=0d0
      endif                                                                     
      deduc = max(c(26)*xitded-xitdedpo,stded)                                                 

c Exemptions amount                                                             
      exemp = 0.    
      nexmp=int(d(7)+d(8))
      blage = (d(9)+d(10))*1000                                         
      i=ixmp(mst)
      if(law.le.1988) then
         exemp = c(68)*xmp(law)
      elseif(law.eq.1989) then
         exemp = c(68)*xmp(law)+blage
      elseif(law.ge.1990.and.law.le.2007) then                                                       
        exemp = blage+nexmp*xmp(law)                               
      elseif(law.ge.2008.and.law.le.2011) then 
c The earlier chart has the same inclusive upper limits. Keep
c the original interpolated argument outside worksheet mode.
        y=fagi
        if(int(extnd(88)).ne.0) y=fagimd(d,c,law)-.005d0
        exemp=nexmp*tablki(xmp08(1,1,i),7,y,d)+blage
      elseif(law.ge.2012) then
        do ii=243,252
           if(d(ii).ge.65.d0) nexmp=nexmp+1
        enddo
        exemp=nexmp*exmd(xmp12(1,1,i),d,c,law)+blage
      endif
      if(d(105).gt.0) exemp=0.d0

c Law79 clears a voluntary election when neither choice leaves
c taxable income. Former IRC 63(g) still allows it. Article 81
c sec. 282 makes the Maryland standard deduction optional.
c Keep the old treatment of omitted state tax and early dependent
c preference items. Option 79 can separate the two law years.
c Keep it too where itemizing could raise the federal minimum tax,
c because the federal return is already done here.
c Article 81 sec. 281(a-1) still allows items up to the federal
c zero bracket amount when the full election is unavailable.
      dmill=0d0
      ktrial=1
      if(d(4).eq.-1d0) ktrial=2
      other=c(30)-d(50)
      if(int(extnd(49)).eq.50) other=c(30)
c Law79 omits gifts on a forced standard trial or when the items
c fit within the zero bracket and nonitemizer gift allowance.
      gift=0d0
      if(d(4).eq.-2d0.or.c(30)+c(231).le.c(3)+c(23)+1d-6)
     &   gift=c(231)
      other=other+gift
      over=mditem(d,other,c(3),c(2)-c(30)-gift-c(83))
c A claimed filer who earns less than the zero bracket amount must
c itemize federally, but can't deduct more than the own items here.
c State tax alone can put the federal deduction over the limit.
c Switching federal elections must not turn that tax into items.
      if(in(law,1977,1986).and.in(int(d(101)),1977,1986)
     &   .and.(c(26).eq.0d0.or.(c(30).gt.c(3).and.other.lt.c(3)
     &   .and.int(extnd(49)).ne.50)
     &   .or.(d(105).gt.0d0.and.other.le.c(3)))) then
         ruled=over.and.c(29).eq.0d0.and..not.norule
     &      .and.d(4).ne.-2d0.and.int(extnd(49)).ne.50
     &      .and.(d(105).eq.0d0.or.d(101).ge.1982d0)
     &      .and..not.mdpref(d,c)
         if(.not.ruled) other=min(other,c(3))
c Leave out the .001 that the CSV driver adds to dividends. With
c almost no income left it would show in the rate. With option 49 at
c 12 the federal return has none, but the exclusion added back above
c does.
         dmill=eicdiv()/stflate(d)
         if(int(extnd(49)).eq.12.and..not.ispuf) then
            flate=stflate(d)
            clean=d
            clean(12)=d(12)-.001d0/flate
            dmill=divexc(d,c,iexyr)-divexc(clean,c,iexyr)
         endif
c Use the same income on both sides of a tie. Otherwise the
c dividend marker changes the rate on the first cent of items.
         pct=.13d0
         if(law.le.1978) pct=.10d0
         stdnet=min(stded,pct*max(0d0,agi-dmill))
         if(other.gt.stdnet+1d-7) then
            xitded=other
            deduc=other
c If the base used standard, add only the saving over standard.
            if(fdiff.ne.0d0.and.mill0(ktrial).eq.0d0)
     &         deduc=stded+(other-stdnet)
         else
            if(fdiff.ne.0d0.and.mill0(ktrial).ne.0d0)
     &         deduc=stdnet
            dmill=0d0
            if(c(26).ne.0d0) then
               xitded=other
               deduc=min(deduc,stded)
            endif
         endif
      endif
c The next cent can end this rule, so the marginal pass leaves out
c what its base run did.
      if(fdiff.eq.0d0) then
         mill0(ktrial)=dmill
      else
         dmill=mill0(ktrial)
      endif
      taxinc = max(0.0d0,agi-deduc-exemp-dmill)
c Tax calculation
      if(law.le.1991) then                                                      
          call look(tab,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1992.and.law.le.1994) then                                 
          do 109 i=1,5                                                          
          do 108 j=1,2                                                          
          tab92(j,i) = tb92(j,i)                                                
108       continue                                                              
109       continue                                                              
          if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) tab92(1,4) = 100000.             
          call look(tab92,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                
      else if(law.ge.1995.and.law.le.2007) then                                 
          do 111 i=1,2                                                          
          do 110 j=1,4                                                          
          tab9507(i,j) = tab95(i,j)                                             
110       continue                                                              
111       continue                                                              
          if(law.eq.1998) tab9507(2,4) = 4.875                                  
          if(law.ge.1999.and.law.le.2000) tab9507(2,4) = 4.85                   
          if(law.eq.2001) tab9507(2,4) = 4.8                                    
          if(law.ge.2002.and.law.le.2007) tab9507(2,4) = 4.75                   
          call look(tab9507,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)              
      else if(law.ge.2008.and.law.le.2011) then                                 
          do 113 i=1,8                                                          
          do 112 j=1,2                                                          
            tab08(j,i) = tbase8(j,i)                                            
112       continue                                                              
113       continue                                                              
          if(mst.eq.1.or.sep.eq.2.or.d(105).gt.0) then                       
            tab08(1,4) = 1.5e5                                                  
            tab08(1,5) = 3.e5                                                   
          endif                                                                 
          call look(tab08,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
      else if(in(law,2012,2024)) then                                                 
          do 115 i=1,8                                                          
          do 114 j=1,2                                                          
            tab12(j,i) = tbas12(j,i)                                            
114       continue                                                              
115       continue                                                              
          if(mst.eq.1.or.sep.eq.2.or.d(105).gt.0) then                       
            tab12(1,4) = 1.e5                                                   
            tab12(1,5) = 1.25e5                                                 
            tab12(1,6) = 1.5e5                                                  
            tab12(1,7) = 2.5e5                                                  
          endif                                                                 
          call look(tab12,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)                
      else if(law.ge.2025) then
c          m12=d(7) 
c          call look(tab25(1,1,m12),taxinc,10,n,statax,1d0,0d0,rt,d)
          if(mst.eq.2.or.mst.eq.4) then 
             call tminus(tab25m,10,taxinc,statax,rt)
          else
             call tminus(tab25s,10,taxinc,statax,rt)
          endif
c Tax-General 10-105(a)(3): 2% of IRC 1222(11) net capital gain
          if(fagimd(d,c,law).gt.350000d0) statax=statax+.02d0
     &       *max(0d0,
     &       min(d(70)+d(18),d(70)+d(18)+d(68)))
      endif                    

                                                    
      taxbc = statax

c Credits
      earncr=0d0
      eicref=0d0
      eicno=0d0
      ptcr=0d0
      sub=d(22)+penexc+chexp+uided
c Zero liability before credits. Keep refundable EIC below filing.
      if(law.lt.2017) then
         if(in(law,1987,1990)) sub=sub+.4d0*gainlt
         if(.not.mdmustfile(d,c,law,sub+capded)) taxbc=0d0
      endif
      if(law.ge.2017) then
         call mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
         earncr=eicno+eicref
      elseif(law.ge.1987) then
         eicno=.5d0*c(59)
         if(law.ge.2009.or.(law.ge.1998.and.d(8).gt.0d0))
     &      eicref=eicr(law)*c(59)
      endif

c Maryland child tax credit worksheet (21c): under-six dependents,
c including qualifying relatives (TG 10-751). A claimed filer has
c no dependents under IRC 152(b)(1).
      if(law.ge.2023.and.fagimd(d,c,law).le.15000d0.and.
     &   d(105).le.0d0) then
         ctc=500d0*depage5(d)
      else
         ctc=0d0
      endif
      refcr=eicref+ctc
c Non-refundable Credit for Child and Dependent Care Expenses                   
      chr = 0.
      if(law.eq.2000) then                                                      
       if(int(extnd(88)).gt.0) then
          steps=stepmd(d,c,law,30000d0/sep,1000d0/sep)
          chr=.25d0*max(0d0,1d0-.1d0*steps)
       else
          chr=.001*max(0.0d0,
     &   (250.-max((fagi-30000.d0/sep)/(40.d0/sep),0.0d0)))
       endif
      elseif(law.ge.2001.and.law.le.2018) then                                  
c Tax-General 10-716 until 2019 Ch. 432 and Form 502CR Part B: 32.5%,
c less a tenth of that per started $1,000 of federal AGI over
c $41,000, and nothing over $50,000. Separate returns halve these.
         if(fagimd(d,c,law).le.50000d0/sep) chr=.325d0*(1d0-
     &      .1d0*stepmd(d,c,law,41000d0/sep,1000d0/sep))
      elseif(law.ge.2019) then                                                  
         m=max(1,int(d(7)))
         if(fagimd(d,c,law).le.chra(m,law)) then
            if(mst.eq.2) then
               steps=stepmd(d,c,law,50000d0,3000d0)
            else
               steps=stepmd(d,c,law,30000d0,2000d0)
            endif
c The 2019 chart subtracts a percentage point per step.
c The revised 2020 chart subtracts 1% of the initial credit.
c https://mgaleg.maryland.gov/2019RS/fnotes/bil_0000/sb0870.pdf#page=2
            if(law.eq.2019) then
               chr=.32d0-.01d0*steps
            else
               chr=.32d0*(1d0-.01d0*steps)
            endif
         endif                                                                   
      endif
      if(law.eq.2021) then
c        US CDCC is fully refundable only in 2021
         chcr = chr*c(53)
      elseif(law.ge.2001.and.law.le.2018) then
c Part B line 2 is the credit from Form 2441, whose tax limit
c includes the alternative minimum tax, c(70).
         chcr=chr*min(c(53),max(0d0,c(52)+c(70)-d(34)))
      else
         chcr = chr*min(c(53),max(0.0d0,c(52)-d(34)))
      endif


c Senior Tax Credit 2022+
      eldcr=0.d0
      if(d(9).gt.0.and.law.ge.2022) then
        if(mst.eq.2) then 
           if(d(9).ge.2.) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
           elseif(d(9).eq.1) then
              if(fagimd(d,c,law).le.150000d0) eldcr=1000.d0
           endif
        elseif(mst.eq.4) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
        else
           if(fagimd(d,c,law).le.100000d0) eldcr=1000.d0
        endif
      statax=max(0d0,statax-eldcr)
      endif

c Refundable part of child care credit
      chref = 0.d0                                                              
      if(law.ge.2019) then                                                      
         if(fagimd(d,c,law).le.chcra(m,law))
     &      chref=max(0d0,chcr-taxbc)
      endif               

c The 2019-return RELIEF payment is calculated in priorrebate.
      rebate=0d0
c 21B (2021 booklet p. 24) refunds only the excess. The 2021
c federal credit is refundable, but adding all of chcr again
c here would pay it twice on a return exempt under 10-809.
      credno=min(taxbc,eldcr+eicno+ptcr+chcr)
      credref=eicref+chref
      credit=credno+credref
      statax=taxbc-credno-credref-rebate
      if(int(extnd(30)).eq.121) write(*,md21)
      return                                                                    
      end                                                                       
      subroutine mdtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),dcopy(255),ccopy(255)
      double precision saved(25)
      double precision, save :: saving(2)=0d0
      logical norule,ruled
      common/mdrulec/norule,ruled
      common/calc/state(25)
      common/mtrstep/fdiff,mtr
      double precision mdflate
      flate=mdflate(d)
      if(flate.ne.1d0) then
         d(211:216)=d(211:216)/flate
         d(224)=d(224)/flate
      endif
      if(law.le.2021) then
         norule=.false.
         ruled=.false.
         k=1
         if(d(4).eq.-1d0) k=2
         if(fdiff.eq.0d0) saving(k)=0d0
         if(law.gt.1986) then
            call mdtax77(d,c,statax,law)
            return
         endif
c Without a federal income tax the itemized deductions count, unless
c they could raise the federal minimum tax. A large step in gains can
c bring that tax, and which deduction is cheaper then isn't worked out
c here. Compare with the capped election at both ends and take
c off what the full election saves on the return itself.
         if(fdiff.eq.0d0) then
            saved=state
            dcopy=d
            ccopy=c
            norule=.true.
            call mdtax77(dcopy,ccopy,statstd,law)
            norule=.false.
            state=saved
         endif
         call mdtax77(d,c,statax,law)
         if(fdiff.eq.0d0) then
            if(ruled) saving(k)=statstd-statax
         elseif(mtr.eq.70.and..not.ruled.and.c(26).eq.0d0) then
            statax=statax-saving(k)
         endif
      else
         call mdtax22(d,c,statax,law)
      endif
      return
      end

      subroutine mdtax22(d,c,statax,law)                                 
c 2024 rates from https://learn.valur.com/maryland-income-tax/
c 2024 chcr seems off see https://www.marylandtaxes.gov/tax-credits.php
c no source for 2024 stdm,pex just guessed
      implicit double precision (A-H,O-Z)  
      parameter(last=2025,las=1)
      common/mrhc/mrh                                    
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ptcr,amt,fedtax,
     &rcred,refcr,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      common/xcom/x(55)
      dimension d(255),c(255)                                           
      dimension stds(2,2022:last),stdm(2,2022:last)                                      
      dimension tab25(2,10,2)
      dimension pex(2022:last)
      double precision mdcare
      integer sep
      logical in
      dimension chra(2,2022:last)
      namelist/md21/xitdedpo,stded,deduc,c30,d50,cgtax,
     & earncr,subt,subs,penexc,statax,taxbc,credno,credref,
     & chref,eicref,eicno,eiclocal,taxlocal,pent,pens,ptcr

c Form 502CR Part B: no credit for federal AGI above these.
      data chra/
     2 102600,159500, 103650,161100, 109300,169900,
     5 112100,174300/

c guessed at std[sm] for 2025                       
      data stds/
     2  1600,2400,  1700,2550,  1800,2700, 3350,3350/
      data stdm/                                                                
     2  3200,4850,  3450,5150, 3650,5450, 6700,6700/
c Rates for 2022-2024                                                               
      dimension tbam(2,8),tbas(2,8)
      data tbam/                                                              
     &        1000d0, 2.00d0 ,  2000d0, 3.0d0 ,   3000d0, 4.00d0 ,             
     &      150000d0, 4.75d0, 175000d0, 5.0d0  ,225000d0, 5.25d0,             
     &            3.e5, 5.50d0,    1.e20, 5.75d0/                               
      data tbas/                                                              
     &          1000d0, 2.00d0 ,  2000d0, 3.0d0,   3000d0, 4.00d0 ,             
     &        100000d0, 4.75d0, 125000d0, 5.0d0, 150000d0, 5.25d0,
     &        250000d0, 5.5d0,      1d20, 5.75d0/             

      data tab25/
     s    1000,2.00d0,    2000,3.00d0,    3000,4.00d0, 100000,4.75d0,
     &  125000,5.00d0,  150000,5.25d0, 250000,5.50d0, 500000,5.75d0,
     & 1000000,6.25d0,    1d20,6.50d0,
     m    1000,2.00d0,    2000,3.00d0,   3000,4.00d0, 150000,4.75d0,
     &  175000,5.00d0,  225000,5.25d0, 300000,5.50d0, 600000,5.75d0,
     & 1200000,6.25d0,    1d20,6.50/

      dimension tab25s(3,10),tab25m(3,10)
      data tab25s/
     &    1000,2.00d0,    0d0,   2000,3.00d0,  10.00d0,   
     &    3000,4.00d0,   30d0, 100000,4.75d0,  52.50d0, 
     &  125000,5.00d0,302.5d0, 150000,5.25d0, 615.00d0,
     &  250000,5.50d0,  990d0, 500000,5.75d0,1615.00d0,
     & 1000000,6.25d0, 4115d0,   1d20,6.50d0,6615.00d0/
      data tab25m/
     &    1000,2.00d0,      0d0,   2000,3.00d0,  10.00d0,
     &    3000,4.00d0,     30d0, 150000,4.75d0,  52.50d0,
     &  175000,5.00d0, 427.50d0, 225000,5.25d0, 865.00d0,
     &  300000,5.50d0,1427.50d0, 600000,5.75d0,2177.50d0,
     & 1200000,6.25d0,5177.50d0,   1d20,6.50d0,8177.50d0/

c maximum allowable exclusion 
c from pension exclusion computation worksheet 
      data pex/                                                                 
     2  34300d0,   36200.d0,  39500d0, 41200d0/                                

      dimension xmp12(2,6,2),ixmp(7)

      data xmp12/
     s 100000.d0,3200.d0,125000.d0,1600.d0,150000.d0, 800.d0,
     s 175000.d0,   0.d0,200000.d0,   0.d0,    1.d20,   0.d0,
     j 100000.d0,3200.d0,125000.d0,3200.d0,150000.d0,3200.d0,
     j 175000.d0,1600.d0,200000.d0, 800.d0,    1.d20,   0.d0/

      data ixmp/1,2,1,2,1,1,1/

c     Worksheet 21b in Resident booklet
      dimension chcra(2,2022:last)
      data chcra/
     2 55750,83650, 56300,84500, 59400,89100, 60900,91400/

      mst = int(d(2))                                                        
      txp = d(7)                                                             
      sep = 1                                                                   
      penexc=0.d0
      twoear=0.d0
      off=0d0
      capded=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       

c Taxable refunds                                                               
      fagi = c(2)
      agi  = fagi-d(22)
       
      chexp=mdcare(c(204),numlt(13,d),law,sep)
      agi=max(0.d0,agi-chexp)

c Worksheet 13A assigns pensions and benefits at age 65.
      retinc=d(20)+d(72)
      if(mst.eq.2) then
         if(int(extnd(49)).eq.20) retinc=d(72)
         if(int(extnd(49)).eq.72) retinc=d(20)
      endif
      call penalloc(d,retinc,65,pent,pens)
      call penalloc(d, d(91),65,ssit,ssis)
      subt=twn(pex(law)-ssit,0d0,max(0d0,pent))
      subs=twn(pex(law)-ssis,0d0,max(0d0,pens))
      if(d(205).lt.65) subt=0
      if(d(206).lt.65) subs=0
      penexc=subt+subs
      agi = max(0.d0,agi-penexc)

c Taxable Social Security                                                       
      agi = agi-c(79)

c Worksheet 13D starts with federal income before subtractions.
      if (mst.eq.2.and.c(2).gt.0.d0) then
        call mdtwo(d,c,0d0,0d0,0d0,chexp,pent,pens,
     &             subt,subs,twoear,off)
        twoear=min(1200d0,twoear)
        agi = max(0.0d0,agi-twoear-off)
      endif
      agi = agi-xjobs(d,law)

c 1985 is correct; not 1984:controller ask some to withhold until law           
c          is passed on ssagi & whether or not taxable                          
c capital gains stuff:discontinued in 1992                                      
c      astep = min(.3*c(5),7500.0d0)                                   
c      bstep = max((fagi-c(5))-50000.,0.0d0)*.5                   
c      capded = max(astep-bstep,0.0d0)                                         
      agi = agi-capded                                                        
      agi=fagi-d(22)-chexp-penexc-c(79)-twoear-off-
     &    xjobs(d,law)-capded

c Standard Deduction                                                            
      txpded = txp                                                              
      if(mst.eq.4.or.mst.eq.7) txpded = txpded+1                                
      if(mst.eq.4.or.mst.eq.7.or.mst.eq.2.or.mst.eq.5) then                   
         stded = twn(.15*agi,stdm(1,law),stdm(2,law))
      else                                                                    
         stded = twn(.15*agi,stds(1,law),stds(2,law))                          
      endif                                                                   

c Itemized deduction phaseout
      xitdedpo=0d0
      if(law.ge.2025)
     &   xitdedpo=.075d0*max(0d0,agimd(d,c)-200000d0/sep)

c Form 502 lines 17a-c, Instructions 14 and 16. Tax-General 10-218.
c https://mgaleg.maryland.gov/2026RS/Statute_Web/gtg/gtg.pdf#page=296
      c30=c(30)
      d50=d(50)                                                           
      xitded=0d0
      if(c(26).gt.0d0) then
c Give real and personal property taxes (d(51), d(54)) priority
c by reducing income tax by disallowed SALT (Schedule A 5d - 5e).
c Line 5e includes option 8. Skip elected sales tax in d(50).
c On the first pass d(50) is zero even if 5a includes sales tax.
         taxpaid=0d0
         if(c(208).eq.0d0.and.int(extnd(49)).ne.50)
     &      taxpaid=max(0d0,d50-(c(217)-c(215)))
         xitded=max(0d0,c30-taxpaid-xitdedpo)
      endif
      deduc = max(xitded,stded)                                                 

c Exemptions amount                                                             
      exemp = 0.    
      nexmp=int(d(7)+d(8))                            
      blage = (d(9)+d(10))*1000                                         
      i=ixmp(mst)
c Tax-General 10-211(b)(2) covers each dependent age 65 or older.
c https://mgaleg.maryland.gov/2025RS/Statute_Web/gtg/gtg.pdf#page=287
      do ii=243,242+min(10,int(d(8)))
          if(d(ii).ge.65.d0) nexmp=nexmp+1
      enddo
      exemp=nexmp*exmd(xmp12(1,1,i),d,c,law)+blage
      if(d(105).gt.0) exemp=0.d0
      taxinc = max(0.0d0,agi-deduc-exemp)

c Tax calculation
      cgtax=0d0
      if(law.le.2024) then 
         if(mst.eq.2.or.mst.eq.4.or.mst.eq.5) then 
           call look(tbam,taxinc,8,n,taxbc,1d0,0d0,rt,d)
         else
            call look(tbas,taxinc,8,n,taxbc,1d0,0d0,rt,d)
         endif                
      else if(law.ge.2025) then
          if(mst.eq.2.or.mst.eq.4) then 
             call tminus(tab25m,10,taxinc,taxbc,rt)
          else
             call tminus(tab25s,10,taxinc,taxbc,rt)
          endif
c 2% Capital Gains Surtax, Tax-General 10-105(a)(3) and (4): 2% of
c the "net capital gain, as defined and determined under the Internal
c Revenue Code" in Maryland AGI when federal AGI exceeds $350,000.
c IRC 1222(11): net long-term gain over net short-term loss, so a
c net short-term gain is not in the base (Technical Bulletin 58).
          if(fagimd(d,c,law).gt.350000d0) cgtax=.02d0*max(0d0,
     &       min(d(70)+d(18),d(70)+d(18)+d(68)))
          taxbc=taxbc+cgtax
      endif               

                                         
c Credits

c Non-refundable Credit for Child and Dependent Care Expenses
c Dependent filers have d(7)=0 and use the single column.
      m=max(1,int(d(7)))
      if(fagimd(d,c,law).le.chra(m,law)) then
         if(mst.eq.2) then                                                       
            steps=stepmd(d,c,law,50000d0,3000d0)
            chr=. 32d0*max(0.d0,1.d0-.01*steps)
         else
            steps=stepmd(d,c,law,30000d0,2000d0)
            chr=.32d0*max(0.d0,1.d0-.01*steps)    
         endif                                                                   
         chcr = chr*min(c(53),max(0.0d0,c(52)-d(34)))
      else
         chcr=0
      endif

c Senior Tax Credit 2022+
      eldcr=0.d0
      if(d(9).gt.0.and.law.ge.2022) then
        if(mst.eq.2) then 
           if(d(9).ge.2.) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
           elseif(d(9).eq.1) then
              if(fagimd(d,c,law).le.150000d0) eldcr=1000.d0
           endif
        elseif(mst.eq.4) then 
              if(fagimd(d,c,law).le.150000d0) eldcr=1750.d0
        else
           if(fagimd(d,c,law).le.100000d0) eldcr=1000.d0
        endif
      endif

      sub=d(22)+penexc+chexp
      call mdworksheets(d,c,law,sub,taxbc,eicno,eicref,ptcr)
      earncr=eicno+eicref

c Refundable Credits

c Worksheet 21C (TG 10-751: under-six dependents, incl. relatives).
c A claimed filer has no dependents under IRC 152(b)(1).
      ctc=0d0
      if(d(105).gt.0d0) then
         continue
      elseif(law.ge.2025) then
         steps=stepmd(d,c,law,15000d0,1000d0)
         ctc=depage5(d)*max(0d0,500d0-50d0*steps)
      elseif(law.ge.2023.and.fagimd(d,c,law).le.15000d0) then
         ctc=depage5(d)*500d0
      endif

c Refundable part of child care credit
      if(fagimd(d,c,law).le.chcra(m,law)) then
         chref=max(0.d0,chcr-taxbc)
      else
         chref=0
      endif
      credno=min(taxbc,chcr+ptcr+eldcr+eicno)
      credref=eicref+chref+ctc
      credit=credno+credref
      statax=taxbc-credit

c Local tax
      if(.false.) then
         eiclocal=0
         if(law.le.1999) then 
            taxlocal=.5*taxbc
         elseif(law.le.2005) then 
            taxlocal=.0248*taxinc
            eiclocal=.0248*c(59)
         else
            taxlocal=.032*taxinc
            eiclocal=.032*c(59)
         endif
      else
         taxlocal=0
         eiclocal=0
      endif
      taxlocal=taxlocal-eiclocal
      statax=statax+taxlocal
      rebate=0.d0
      if(int(extnd(30)).eq.121) write(*,md21)
      return                                                                    
      end                                                                       
