      double precision function rebatef(rebate,law,ielig,ipaid)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      i27=extnd(27)
      if(i27.eq.0.and.law.eq.ipaid) then
         rebatef=rebate
      elseif(i27.eq.1.and.law.eq.ielig) then
         rebatef=rebate
      elseif(i27.eq.2) then
         rebatef=0d0
      else
         rebatef=0d0
      endif
      return
      end

c Apply qualifying-year law to the supplied household and income.
c Assume timely filing and qualifying residency. The next ordinary
c calculation resets /newshr/ and /calc/ before using them again.
      subroutine priorrebate(d,law,paid)
      implicit double precision(a-h,o-z)
      dimension d(255),q(255)
      common/newshr/f(255)
      common/calc/s(25)
      logical wide,separate,in,eicok

      paid=0d0
      id=int(abs(d(6)))
      if(id.ne.5.and.id.ne.21.and.id.ne.31.and.id.ne.32)
     &   return
      if(d(105).ne.0d0) return

c rebatef selects payment year, eligibility year, or neither.
      iy=2020
      if(id.eq.21) iy=2019
      r21=rebatef(1d0,law,iy,2021)
      r22=0d0
      r23=0d0
      if(id.eq.5) r22=rebatef(1d0,law,2020,2022)
      if(id.eq.32) then
         r22=rebatef(1d0,law,2021,2022)
         r23=rebatef(1d0,law,2021,2023)
         if(r22+r23.gt.0d0) iy=2021
      endif
      if(r21+r22+r23.eq.0d0) return

      q=d
      q(101)=iy
      q(103)=iy
      q(50)=0d0
c Remove taxsim's .001 dividend from the qualifying return only.
      q(12)=dnint(100d0*q(12))/100d0
      q(176)=q(12)
c d(3) preserves separate status even with dependents.
      separate=q(3).eq.2d0.or.q(2).eq.3d0.or.q(2).eq.6d0
      if(separate) q(2)=6d0
      mst=int(q(2))
      wide=mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7
      call nlaw(q,iy)
      s=0d0
      s(1)=q(159)
      s(2)=q(160)

c Use whole-dollar earnings and AGI for the EIC income tests.
c Rounding the continuous credit can lose the first or last
c eligible dollar, or leave a residual at the cutoff.
      earned=dnint(f(37))
      eicy=max(earned,dnint(f(2)))
      if(id.eq.21.or.(id.eq.32.and.iy.eq.2020)) then
c IRS Pub. 596 (2019 and 2020), eligibility checklist, p. 30.
c Keep the other eiccr exclusions, including investment income.
         if(separate.or.f(179).gt.dy(iy)) return
         if(q(202).lt.0d0.or.q(197).lt.0d0) return
         nkids=min(3,int(q(203)))
         eiclim=amax(iy,nkids,int(q(7)))
c The 2020 nonjoint 3+ entry in amax transposes two digits.
         if(iy.eq.2020.and.nkids.eq.3.and.mst.ne.2) eiclim=50954d0
         if(earned.lt.1d0.or.eicy.ge.eiclim) return
c Count EIC children, independently of eicage's treatment of
c adult dependents (#128). As in eicage, zero ages mean unknown.
c Maryland waives the minimum age only (2018 Ch. 611).
         if(q(203).eq.0d0.and.q(205)+q(206).gt.0d0) then
            minage=25
            if(id.eq.21) minage=0
            if(.not.in(int(q(205)),minage,64).and.
     &         (mst.ne.2.or..not.in(int(q(206)),minage,64))) return
         endif
      endif

      select case(id)
      case(5)
         call catax77(q,f,xtax,iy,eicok)
c Golden State Stimulus I and II (WIC 8150 and 8150.2).
c Assume SSNs. TAXSIM has no ITIN input. Use whole Form 540 dollars.
         gsep=1d0
         if(separate) gsep=2d0
         ga=dnint(s(3))
         gl=75000d0/gsep
         gs1=0d0
c FTB 3514 (2020) includes $30,000 in every child-count column.
         if(eicok.and.earned.ge.1d0.and.eicy.lt.30001d0) gs1=600d0
         gs2=0d0
         if(ga.ge.1d0.and.ga.le.gl.and.dnint(q(11)).le.gl) then
            if(gs1.eq.0d0) gs2=600d0
            if(q(8).gt.0d0) gs2=gs2+500d0
         endif
         paid=r21*(gs1+gs2/gsep)
c Middle Class Tax Refund (FTB Bulletin 22.13), from October 2022.
         mult=1
         if(wide) mult=2
         amt=0d0
         if(ga.le.250000d0*mult) amt=200d0
         if(ga.le.125000d0*mult) amt=250d0
         if(ga.le.75000d0*mult) amt=350d0
         nunits=1
         if(mst.eq.2) nunits=2
         if(q(8).gt.0d0) nunits=nunits+1
         paid=paid+r22*amt*nunits

      case(21)
c Maryland RELIEF Act (2021 Ch. 39 sec. 6), 2019 state EIC.
         paid=300d0*r21
         if(wide) paid=500d0*r21

      case(31)
c NJ 54A:9-30. Use the qualifying-child count as a proxy for
c section 152(c). NJ-1040 line 50 precedes refundable credits.
         if(q(203).le.0d0) return
         call njtax77(q,f,xtax,iy)
         gross=dnint(100d0*s(3))/100d0
         rlim=75000d0
         if(wide) rlim=150000d0
         bal=dnint(100d0*(s(13)-s(9)))/100d0
         if(gross.le.rlim.and.bal.ge.1d0)
     &      paid=r21*min(500d0,bal)

      case(32)
         fagi=dnint(100d0*f(2))/100d0
         if(iy.eq.2020) then
c NM 2021 SB 1 sec. 2 requires the 2020 working families credit.
            rlim=31200d0
            if(wide) rlim=39000d0
            if(fagi.le.rlim) paid=600d0*r21
         else
c Two 2022 HB 2 installments plus the income-tested HB 163
c payment. HB 547 adds one uncapped rebate in 2023.
            unit=250d0
            rlim=75000d0
            if(wide) then
               unit=500d0
               rlim=150000d0
            endif
            paid=r22*2d0*unit+r23*2d0*unit
            if(fagi.lt.rlim) paid=paid+r22*unit
         endif
      end select
      return
      end
