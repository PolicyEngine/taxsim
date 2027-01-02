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

c The driver copies the elected return to /state/ before stepping
c income. Both federal trials use that same earlier-year payment.
      double precision function fixedpay(amount,law,ipaid)
      implicit double precision(a-h,o-z)
      common/state/baseout(25)
      common/mtrstep/fdiff,mtr
      common /psubr/ dummy(13),extnd(0:100)
      fixedpay=amount
      if(law.eq.ipaid.and.int(extnd(27)).eq.0.and.fdiff.ne.0d0)
     &   fixedpay=baseout(14)
      end

c Apply qualifying-year law to the supplied household and income.
c Assume timely filing and qualifying residency. The next ordinary
c calculation resets /newshr/ and /calc/ before using them again.
      subroutine priorrebate(d,law,paid)
      implicit double precision(a-h,o-z)
      dimension d(255),q(255),saved(0:100)
      common/xcom/x(55)
      double precision oldx(55),oldf(255),olds(25),oldfica(31)
      double precision item(255),fitm(255),ages(10)
      common/ssa/ficavars(31)
      common/newshr/f(255)
      common/calc/s(25)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical replay
      common/gareplay/band,replay
      common/mtrstep/fdiff,mtr
      logical keepstd
      logical, save :: basestd=.false.
      double precision, save :: basecredit=0d0
      logical wide,separate,eicok
      common/gayear/owncap
      common/kseic/eicgot
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf

      paid=0d0
      replay=.false.
      if(fdiff.eq.0d0) then
         basestd=.false.
         basecredit=0d0
      endif
      owncap=0d0
c Option 51 at 4 keeps the first federal pass and skips state tax.
c An earlier return would overwrite /newshr/.
      i51=int(extnd(51))
      if(i51.eq.4) return
      id=int(abs(d(6)))
      if(id.eq.17) then
c The homestead refund counts the federal earned income credit
c received in the year, generally last year's (K-40H line 4). Work
c it out by last year's law and ages, with this return's income.
c It is no payment, and a marginal step leaves it alone.
         if(fdiff.ne.0d0.or.law.lt.2005) return
         iy=int(d(101))-1
         oldx=x
         call earlierages(d,iy,q)
         q(101)=iy
         q(103)=iy
         q(50)=0d0
         saved=extnd
         if(int(d(101)).ge.2024) extnd(87)=0d0
         call nlaw(q,iy)
         eicgot=f(59)
         extnd=saved
         x=oldx
         return
      endif
      if(id.eq.33.and.law.eq.2024) then
c Tax Law 606(c-1)(5). Fix the 2023 IT-213 payment before
c either 2024 deduction trial. Use this return's income.
         if(int(extnd(27)).ne.0.or.d(105).gt.0d0) return
         q=d
         nchild=numlt(17,d)
c A positive age under one marks a newborn. Zero is unknown.
c With counts alone keep the estimate from numlt.
         if(agevars) then
            do i=243,252
               if(d(i).gt.0d0.and.d(i).lt.1d0) then
                  q(8)=max(0d0,q(8)-1d0)
                  q(i)=0d0
               elseif(d(i).ge.1d0) then
c /xcom/ already excludes children as old as both filers.
c Subtracting a year from both sides preserves that test.
                  q(i)=max(.5d0,x(i-200)-1d0)
               endif
            enddo
            nchild=ndeplt(17,q)
            q(208)=nchild
            q(207)=ndeplt(13,q)
            q(210)=ndeplt(6,q)
            q(203)=ndeplt(19,q)
            q(209)=count(q(243:252).ge.19d0)
            q(225)=q(203)
         endif
         if(nchild.eq.0) return
         q(101)=2023d0
         q(103)=2023d0
         q(50)=0d0
         saved=extnd
         oldx=x
         oldf=f
         olds=s
         oldfica=ficavars
         extnd(21)=0d0
         if(int(d(101)).ge.2024) extnd(87)=0d0
         if(agevars) x(43:52)=q(243:252)
c As in tcalc, keep expenses for IT-196 on both trials.
c Option 51=3 leaves the larger deduction to the federal return.
         if(i51.eq.0) then
            item=q
            item(4)=-1d0
            call tcalc2(item,2023,0d0)
            fitm=f
         endif
         if(i51.eq.0.or.i51.eq.1) q(4)=-2d0
         if(i51.eq.2) q(4)=-1d0
         call tcalc2(q,2023,0d0)
c The standard trial stays standard in New York in 2023
c and wins a tie on combined federal and state tax.
         if(i51.eq.0) then
            if(fitm(1)+fitm(74).lt.f(1)+f(74)) then
               q=item
               f=fitm
            endif
         endif
         x=oldx
         call nyctc18(q,f,2023,ctc,nchild)
         call nychildpay(q,f,2023,ctc,paid)
         f=oldf
         s=olds
         ficavars=oldfica
         extnd=saved
         return
      endif
      if(id.eq.23) then
c 2023 PA 4, MCL 206.272(2). Early in 2024 the state mailed 24%
c more of the 2022 federal EIC to those who claimed its own 6%.
c Work that credit out by 2022 law from this return's income, with
c everybody two years younger. mitax21 handles option 27=1.
         if(law.ne.2024.or.int(extnd(27)).ne.0) return
         if(fdiff.ne.0d0) then
            paid=fixedpay(0d0,law,2024)
            return
         endif
         q=d
         oldx=x
         where(d(205:206).gt.0d0) q(205:206)=max(.5d0,d(205:206)-2d0)
         where(x(5:6).gt.0d0) x(5:6)=max(.5d0,x(5:6)-2d0)
c Children born after 2022 don't count. Zero is unknown.
c With counts alone keep the count of this return.
         if(agevars) then
            ages=0d0
            where(d(243:252).ge.2d0) ages=max(.5d0,d(243:252)-2d0)
            q(243:252)=ages
            call youngerchildren(2022,ages)
            q(225)=count(ages.gt.0d0.and.ages.lt.19d0)
         endif
         q(101)=2022d0
         q(103)=2022d0
         q(50)=0d0
         saved=extnd
         extnd(21)=0d0
         if(int(d(101)).ge.2024) extnd(87)=0d0
         call nlaw(q,2022)
         paid=.24d0*f(59)
         extnd=saved
         x=oldx
         return
      endif
      if(id.eq.24) then
c 2023 Minn. Laws ch. 64, art. 1, sec. 49. Ages belong to the
c input year.
         if(d(105).ne.0d0) return
         if(rebatef(1d0,law,2021,2023).eq.0d0) return
         units=merge(2d0,1d0,int(d(2)).eq.2)
         ndep=int(d(8))
c Count all ages, including adults and dependents without an
c age (0; an infant is entered as .5). With counts alone retain
c depx. Only the first ten dependents have individual slots.
         if(agevars) then
            do i=1,min(10,int(d(8)))
               if(d(242+i).gt.0d0.and.
     &            d(242+i).lt.d(101)-2021d0) ndep=ndep-1
            enddo
         endif
         q=d
         q(101)=2021d0
         q(103)=2021d0
         q(50)=0d0
         saved=extnd
         extnd(21)=0d0
         call nlaw(q,2021)
c Remove the dividend marker and its effect on taxable benefits.
c Round once to cents by default or whole dollars on Form M1.
         fagi=fagiround(q,f,clean,benefit)
         extnd=saved
         if(fagi.le.75000d0*units)
     &      paid=260d0*(units+min(3,ndep))
         return
      endif
      if(id.eq.41) then
c SC Act 228 sec. 6 and IL 22-18. For timely filers, replay the
c 2021 eligibility calculation with its own credits and SALT.
         if(law.ne.2022.or.int(extnd(27)).ne.0) return
c The two years have different federal EIC age rules.
         call stateeicdata(d,2021,q)
         q(101)=2021d0
         q(103)=2021d0
         if(i51.eq.1) q(4)=-2d0
         if(i51.eq.2) q(4)=-1d0
         saved=extnd
         extnd(21)=0d0
         extnd(27)=1d0
         call tcalc2(q,2021,0d0)
         paid=s(14)
         extnd=saved
         return
      endif
      if(id.eq.11) then
c O.C.G.A. 48-7-20.1 to 20.4 return line 16 of an earlier Form
c 500, up to a cap. Work that return out by its own year's law,
c with the deduction that costs less in all. Liability years are
c 2020, 2021, 2023 and 2024, paid two years later or, with option
c 27=1, booked with the return whose tax they refund.
         lawst=int(d(101))
         iy=0
         do k=2022,2026
            if(k.ne.2024.and.rebatef(1d0,lawst,k-2,k).gt.0d0) iy=k-2
         enddo
         if(iy.eq.0) return
c HB 1302 leaves out claimed dependents.
         if(iy.eq.2020.and.d(105).gt.0d0) return
         cap=250d0*max(1d0,d(7))
c Separate filers retain d(3)=2 even when recoded as heads.
         if(int(filing(int(d(2)),1.,2.,3.,2.)).eq.3.and.
     &      d(3).ne.2d0) cap=375d0
c The return refunds its own tax: tcalc does it once that is known.
         if(iy.eq.lawst) then
            owncap=cap
            return
         endif
         saved=extnd
         extnd(21)=0d0
         extnd(27)=2d0
         if(int(d(101)).ge.2024) extnd(87)=0d0
         best=huge(best)
         f24=0d0
         f26=0d0
c Slot 4 is -2 for the standard deduction and -1 for itemizing.
         do k=2,1,-1
            if(any(i51.eq.[1,2]).and.k.eq.i51) cycle
            q=d
            q(101)=iy
            q(103)=iy
c Ages belong to the input year. Rebuild
c the count for the extra deduction and let penalloc use the
c earlier ages for the retirement exclusion (48-7-27).
            where(d(205:206).gt.0d0)
     &         q(205:206)=max(0d0,d(205:206)-(d(101)-iy))
            q(9)=count(q(205:206).ge.65d0)
c In 2021 the federal child credit also counted children of 17.
            if(agevars) q(208)=numlt(merge(18,17,iy.eq.2021),q)
            if(i51.ne.3) q(4)=-k
            replay=.true.
            band=0d0
            call tcalc2(q,iy,0d0)
            replay=.false.
            cost=f(1)+f(74)
c Choose as tcalc does: the standard deduction on a tie, unless its
c trial ended up itemizing fewer expenses (#472).
            if(k.eq.1) then
               keepstd=cost.ge.best.and.(f26.le.0d0.or.
     &            f(24).le.f24.or.cost-best.gt.1d-9)
c A small probe can cross a tie within a printed credit band.
c Keep the base election there, but allow a real credit step.
               if(fdiff.eq.0d0) then
                  basestd=keepstd
                  basecredit=band
               elseif(i51.eq.0.and.int(extnd(88)).le.0.and.
     &            abs(fdiff).le.1d0.and.abs(cost-best).lt.abs(fdiff)
     &            .and.s(11).ge.s(13).and.band.eq.basecredit.and.
     &            band.gt.0d0.and.band.lt.26d0.and.d(105).eq.0) then
                  keepstd=basestd
               endif
               if(keepstd) cycle
            endif
            f24=f(24)
            f26=f(26)
            best=cost
c Line 16 is in whole dollars on the form (option 88).
            tax16=s(13)
            if(int(extnd(88)).gt.0) tax16=wdollar(tax16,q)
c The later acts admit claimed dependents who earned income.
            if(d(105).gt.0d0.and.f(205).le.0d0) tax16=0d0
         enddo
         paid=min(cap,tax16)
         extnd=saved
         return
      endif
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

c Ages and dependents belong to the qualifying year.
      oldx=x
      call earlierages(d,iy,q)
      q(101)=iy
      q(103)=iy
      q(50)=0d0
c Remove taxsim's .001 dividend from the qualifying return only.
      if(id.eq.31) then
c Keep fractional dividends until New Jersey totals income.
         if(.not.ispuf) q(12)=q(12)-.001d0
      else
         q(12)=dnint(100d0*q(12))/100d0
      endif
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

      fagi=dollars(f(2))
      if(id.eq.21.or.(id.eq.32.and.iy.eq.2020)) then
         earned=dollars(f(255))
         eicy=max(earned,fagi)
c IRS Pub. 596 (2019 and 2020), eligibility checklist, p. 30.
c Match eiccount's inclusive investment income test in cents.
         if(separate.or.anint(100d0*f(179)).gt.100d0*dy(iy)) go to 90
         if(q(202).lt.0d0.or.q(197).lt.0d0) go to 90
         nkids=min(3,int(q(225)))
         eiclim=amax(iy,nkids,int(q(7)))
         if(earned.lt.1d0.or.eicy.ge.eiclim) go to 90
c Pub. 596 rule 11. A Jan. 1 birthday qualifies at both ends.
c Maryland waives the minimum age only (2018 Ch. 611).
         if(mst.ne.2) q(206)=0d0
         if(nkids.eq.0.and.any(q(205:206).gt.0d0)) then
            agemin=25d0-1d0/365d0-1d-5
            if(id.eq.21) agemin=1d0
            if(.not.any(q(205:206).ge.agemin.and.
     &                  q(205:206).lt.65d0)) go to 90
         endif

         call eictable(iy,nkids,int(q(7)),earned,fagi,fedeic,eicpo)
      endif

      select case(id)
      case(5)
         semp=q(17)+q(211)+q(214)+q(212)+q(215)
         earned=dollars(max(0d0,q(11)+semp-.5d0*f(175)))
         eicy=max(earned,fagi)
c The qualifying return has already removed the dividend offset.
         call catax77(q,f,xtax,iy,eicok,0d0)
c Golden State Stimulus I and II (WIC 8150 and 8150.2).
c Assume SSNs. TAXSIM has no ITIN input. Use whole Form 540 dollars.
         gsep=1d0
         if(separate) gsep=2d0
         ga=dollars(s(3))
         gl=75000d0/gsep
         gs1=0d0
c FTB 3514 (2020) includes $30,000 in every child-count column.
         if(eicok.and.earned.ge.1d0.and.eicy.lt.30001d0) gs1=600d0
         gs2=0d0
         if(ga.ge.1d0.and.ga.le.gl.and.dollars(q(11)).le.gl) then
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
c Form 502 Worksheet 18A, line 2.
         if(dollars(.50d0*fedeic).lt.1d0) go to 90
         paid=300d0*r21
         if(wide) paid=500d0*r21

      case(31)
c NJ 54A:9-30. Use the qualifying-child count as a proxy for
c section 152(c). NJ-1040 line 50 precedes refundable credits.
         if(q(225).le.0d0) go to 90
         call njreplay77(q,f,xtax,iy,0d0)
         gross=s(3)
         rlim=75000d0
         if(wide) rlim=150000d0
         bal=wcent(s(13)-s(9),q)
         if(gross.le.rlim.and.bal.ge.1d0)
     &      paid=r21*min(500d0,bal)

      case(32)
         if(iy.eq.2020) then
c NM 2021 SB 1 sec. 2 requires the 2020 working families credit.
c PIT-1 uses whole dollars for both line 25 and AGI.
            if(dollars(.17d0*fedeic).lt.1d0) go to 90
            rlim=31200d0
            if(wide) rlim=39000d0
            if(fagi.le.rlim) paid=600d0*r21
         else
c Two 2022 HB 2 installments plus HB 163 sec. 4 if whole-dollar
c 2021 PIT-1 AGI is below the limit. HB 547 is uncapped in 2023.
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
   90 x=oldx
      return

      contains
c Round return amounts to cents first so floating-point error
c cannot push a half dollar below the rounding threshold.
      double precision function dollars(x)
      double precision, intent(in) :: x
      dollars=dnint(dnint(100d0*x)/100d0)
      end function dollars
      end

c The household at the end of an earlier year iy, for a payment that
c rests on that year's return: years off all ages, and no dependents
c born later. q is the return for iy, and /xcom/ gets the same ages
c for numlt, so the caller puts x back. With counts alone the
c dependents stay. d(101) is the input year.
      subroutine earlierages(d,iy,q)
      implicit none
      integer iy,i,numlt
      double precision d(255),q(255),x(55),ages(10),back
      logical isexe,agevars,depvars,ispuf
      common/xcom/x
      common/comexe/isexe,agevars,depvars,ispuf
      q=d
      back=int(d(101))-iy
      if(back.le.0d0) return
      where(d(205:206).gt.0d0)
     &   q(205:206)=max(.5d0,d(205:206)-back)
      where(x(5:6).gt.0d0) x(5:6)=max(.5d0,x(5:6)-back)
      q(9)=count(q(205:206).ge.65d0)
      if(.not.agevars) return
      ages=0d0
      do i=1,10
c Zero is a dependent of unknown age, who stays.
         if(d(242+i).le.0d0) cycle
         if(d(242+i).lt.back) then
            q(8)=max(0d0,q(8)-1d0)
         else
            ages(i)=max(.5d0,d(242+i)-back)
         endif
      enddo
c The driver made an unmarried filer with dependents a head of
c household. Without them the filer was single. A surviving spouse
c (5 in the input) keeps the joint amounts.
      if(q(8).le.0d0.and.d(8).gt.0d0.and.q(2).eq.4d0)
     &   q(2)=merge(5d0,1d0,x(4).eq.5d0)
c As in taxsim.for: every age in d, those of the federal credits in
c /xcom/. In 2021 the child credit also counted children of 17.
      q(243:252)=ages
      call youngerchildren(iy,ages)
      x(43:52)=ages
      q(203)=numlt(19,q)
      q(207)=numlt(13,q)
      q(208)=numlt(merge(18,17,iy.eq.2021),q)
      q(209)=count(ages.ge.19d0)
      q(210)=numlt(6,q)
      q(225)=q(203)
      end
