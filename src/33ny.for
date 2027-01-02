      subroutine nytax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),statec(255)
      common/data51/d51
      common /psubr/ dummy(13),extnd(0:100)
      if(law.le.2021) then
c IT-558 requires federal amounts recomputed under the Code
c as of March 1, 2020 for tax years beginning before 2022.
         statec=c
         if(law.ge.2018) then
            statec(226)=old461(d,law)
            statec(2)=c(2)+(statec(226)-c(226))
         endif
         propcr=it214(statec)
         call nytax77(d,statec,statax,law,propcr)
      else
         propcr=it214(c)
         call nytax22(d,c,statax,law,propcr)
      endif
      c(74)=statax
      return

      contains
c IT-214 tables give inclusive upper bounds. Interpolate between
c them unless option 88 requests the printed value for the band.
      double precision function band(tab,n,y)
      implicit double precision(a-h,o-z)
      dimension tab(2,n)
      band=tab(2,1)
      if(y.le.tab(1,1)) return
      do i=2,n
         if(y.le.tab(1,i)) then
            w=ceil((y-tab(1,i-1))/(tab(1,i)-tab(1,i-1)))
            band=tab(2,i-1)+w*(tab(2,i)-tab(2,i-1))
            return
         endif
      enddo
      band=tab(2,n)
      end function band

      double precision function it214(fed)
      implicit double precision(a-h,o-z)
      double precision fed(255)
      logical senior,whole
      dimension rate78(2,5),young78(2,5),rate82(2,5)
      dimension young81(2,5)
      dimension cap78(2,3),ycap78(2,4),cap81(2,2)
      dimension rate85(2,7),cap25(2,7),ycap25(2,4)
c TSB-M-78(5)I, 80(12)I and 81(9)I. Rates per $1,000.
      data rate78/3600,40,5400,50,7200,60,10000,70,13500,70/
      data young78/3600,50,5400,50,7200,60,10000,60,12000,70/
      data young81/3600,50,5400,50,7200,60,10000,60,13500,70/
      data rate82/3600,40,5400,45,7200,55,10000,55,16000,65/
      data cap78/7200,200,10000,40,12000,15/
      data ycap78/5400,20,7200,15,10000,12.5d0,12000,10/
      data cap81/7200,250,10000,100/
c Tax Law 606(e), IT-214 Table 1 and 2025 Tables A and B.
      data rate85/3000,35,5000,40,7000,45,9000,50,11000,55,
     &            14000,60,18000,65/
      data cap25/3000,375,5000,330,7000,300,9000,260,11000,230,
     &           14000,200,18000,150/
      data ycap25/5000,75,9000,70,14000,60,18000,50/

      it214=0d0
      if(law.lt.1978.or.d(105).ne.0) return
c The monthly adjusted rent limit applies to the entire claim.
c Assume twelve rental months and no charges for utilities.
      if(d(160).gt.12*450) return
      if(law.lt.1985.and.d(160).gt.12*300) return
c Household income includes untaxed Social Security and transfers.
c From 2025 line 8 uses federal AGI. IT-214 requires whole dollars
c on every money line from 2012 (and Schedule C in 1985-2005).
      whole=law.ge.2012.and.int(extnd(88)).eq.1
      if(whole) then
c IT-201 line 19a includes the refund and taxable benefits.
c fed carries NY's Form 461. In 2020 ny215 uses full UI and
c line 18 excludes the federal line 10b gift.
         call ny215(d,fed,extnd,unused,y,law,tabagi,.false.)
         if(law.lt.2025) then
c Before 2025 count all benefits once, including the untaxed part.
            y=tabagi+anint(d(22))+anint(d(91))
            y=y+anint(anint(100d0*d(41))/100d0)
         endif
         y=max(0d0,y)
      else
         y=c(2)
c New York's own Form 461 amount, 2018 to 2021 (N-20-7).
         if(law.ge.2018) y=y+(fed(226)-c(226))
         if(law.eq.2020) then
            y=y+c(235)
            y=y+(d(82)-c(78))
         endif
         if(law.lt.2025) y=y+d(91)-c(79)+d(41)
         y=max(0d0,anint(100d0*y)/100d0)
         if(law.ge.1985.and.law.le.2005.and.int(extnd(88)).eq.1)
     &      y=anint(y)
      endif
      if(y.gt.18000) return
      if(law.lt.1985.and.y.gt.16000) return
      if(law.lt.1982.and.y.gt.13500) return
      if(law.lt.1981.and.y.gt.12000) return
      senior=d(9).gt.0
c From 2025 IT-214 line 7 also counts dependents age 65 or over.
      if(law.ge.2025) then
         do i=1,min(10,int(d(8)))
            if(d(242+i).ge.65) senior=.true.
         enddo
      endif
      frac=.5d0
      if(law.lt.1985) then
         if(law.ge.1982) then
            rate=band(rate82,5,y)
         elseif(senior) then
            rate=band(rate78,5,y)
         elseif(law.eq.1981) then
            rate=band(young81,5,y)
         else
            rate=band(young78,5,y)
         endif
c Through 1984 senior homeowners at or below $7,200 use 25%
c of the excess. All other claimants use 50%.
         if(senior) then
            if(d51.gt.0) frac=.25d0+.25d0*
     &         ceil(twn((y-7200)/2800,0d0,1d0))
            if(law.lt.1981) then
               cap=band(cap78,3,y)
            else
               cap=band(cap81,2,y)
            endif
         else
            cap=45d0
            if(law.lt.1981) cap=band(ycap78,4,y)
         endif
      else
         rate=band(rate85,7,y)
         if(law.ge.2025) then
            if(senior) then
               cap=band(cap25,7,y)
            else
               cap=band(ycap25,4,y)
            endif
         else
c Tables A and B reduce the maximum for each $1,000 over $1,000.
            steps=ceil(max(0d0,y-1000)/1000)
            cap=75-2*steps
            if(senior) cap=375-17*steps
         endif
      endif
c Combine owner tax and the rent equivalent before subtracting
c the income floor. No optional exempt taxes are reported.
      paid=d51+.25d0*d(160)
      flooramt=y*rate/1000
      if(whole) then
         paid=anint(d51)+anint(.25d0*anint(d(160)))
         flooramt=anint(flooramt)
      endif
      if(paid.le.flooramt) return
c From 2025 a positive excess qualifies for the entire table amount.
      it214=cap
      if(law.lt.2025) it214=min(cap,frac*(paid-flooramt))
      if(whole) it214=anint(it214)
      end function it214
      end

      subroutine nysalt(d,c,base,tax)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c IT-201-D takes expenses from Schedule A.
      if(d(101).lt.2018) then
c Property taxes are separate from income or sales tax.
         tax=c(215)
         base=c(30)-tax
      else
c Line 5 excludes the property taxes in uncapped federal SALT.
         prop=d(51)+d(54)
         base=c(30)-c(215)+prop
         tax=c(217)-prop
      endif
      return
      end

      subroutine nyitem(d,c,law,agi,fedagi,pcred,agi33,xitded)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      double precision nyagi,nyratio,nytol,nygift
      logical exact,whole21
c IT-196-I line 40 worksheet, single, joint, head, separate.
      dimension threshold(4,2018:2025)
      data threshold/
     & 266700,320000,293350,160000, 273150,327750,300450,163850,
     & 278300,334000,306150,167000, 282400,338850,310600,169400,
     & 290850,349000,319950,174500, 313200,375850,344500,187900,
     & 330200,396250,363250,198100, 340700,408850,374800,204400/

      mst=int(d(2))
      if(law.ge.1987) mst=mstsurv(mst)
      exact=int(extnd(88)).eq.1
      whole21=law.eq.2021.and.exact
      if(whole21) then
c Caller supplies IT-201 income before and after subtractions.
         fagi=fedagi
         nyagi=agi
         fscale=abs(fagi)
      else
         call nyagibasis(d,c,law,agi,fedagi,divoff,fagi,nyagi,
     &                   fscale)
      endif
      if(law.eq.2020) fscale=fscale+
     &   abs(fedagi-c(2)-(d(82)-c(78)))
      agiscale=fscale+abs(fedagi-agi)
      nytol=64d0*epsilon(1d0)*agiscale
c IT-196 line 19 starts with allowable Schedule A gifts. Even
c with the 2020-21 cash election, total gifts cannot exceed AGI.
      agix=max(0d0,fagi)
      gifts=nygift(c(23),agix,law)

c Tax Law 615(f). IT-201-I and IT-196-I Worksheets 3 and 4
c round each $50,000 fraction to four places under option 88.
c Keep the original AGI for the pre-2018 continuous calculation.
      phaseagi=nyagi
      if(law.lt.2018.and..not.exact) phaseagi=agi
      start=filing(mst,100000.,200000.,150000.,100000.)
      first=min(5d4,max(0d0,phaseagi-start))
      second=min(5d4,max(0d0,phaseagi-475000d0))
      rate=.25d0
      if(law.eq.1988) rate=.10d0
      adj=rate*(nyratio(first,5d4,agiscale)
     &         +nyratio(second,5d4,agiscale))
c The limits of $1 and $10 million for gifts meet IT-201 line 33,
c which is in whole dollars from 2012 (agi33, option 88 only).
c Before 2012 a return could keep its cents.
      if(exact.and.law.ge.2012) nyagi=agi33

      if(law.ge.2018) then
         call nysalt(d,c,base,tax)
         m=int(filing(mst,1.,2.,3.,4.))
         excess=max(0d0,fagi-threshold(m,law))
         if(whole21) then
c IT-196 lines 1-39. Rebuild the Schedule A total in whole
c dollars with New York's medical, miscellaneous and loss floors.
            edical=max(0d0,anint(d(47)+d(48)+d(49))
     &                    -anint(agix/10))
            stmisc=max(0d0,anint(d(63))-anint(agix/50))
c Lines 16 and 17: property, then elected cash up to the rest of
c AGI, each in whole dollars.
            call stategifts(d,cash,asset)
            call giftelect(agix,cash,asset)
            asset=anint(rndup(asset))
            cash=min(agix-asset,anint(cash))
            gifts=cash+asset
            casu=max(0d0,anint(d(61))-100d0-anint(agix/10))
            base=max(0d0,edical+stmisc+gifts+casu+anint(d(51))
     &           +anint(d(54))+anint(d(56))+anint(d(53))
     &           +anint(c(236))+anint(d(66)))
            tax=anint(rndup(tax))
c Line 40 excludes qualified cash. Worksheet 2 uses the rounded
c disallowance for its four-place share of income or sales tax.
            subject=max(0d0,base+tax-edical-anint(c(236))-casu
     &           -anint(d(168))-cash)
            disallow=anint(min(80*subject,3*excess)/100)
            share=0d0
            if(subject.gt.0d0) share=anint(1d4*disallow/subject)
            subtotal=max(0d0,base-disallow+anint(share*tax/1d4))
c Worksheets 3-6. Round the quarter before applying the share.
            if(nyagi.gt.1d7) then
               xitded=anint(gifts/4)
            elseif(nyagi.gt.1d6) then
               xitded=anint(gifts/2)
            elseif(nyagi.gt.525000d0) then
               xitded=subtotal-anint(subtotal/2)
            else
               quarter=anint(subtotal/4)
               xitded=subtotal-anint(quarter*anint(first/5)/1d4)
     &                        -anint(quarter*anint(second/5)/1d4)
            endif
            return
         endif
c From 2022 IT-196 line 6 reduces real estate taxes by property
c tax credits claimed. Rent alone cannot reduce other expenses.
         if(law.ge.2022) base=base-min(max(0d0,d(51)),pcred)
c IT-196 lines 2 and 26 use federal AGI before state exclusions.
c In 2020 IT-201 line 19a includes excluded unemployment benefits.
         edical=max(0d0,d(47)+d(48)+d(49)-.10d0*agix)
c IT-196 lines 23-28 apply the 2% floor once.
         stmisc=max(0d0,d(63)-.02d0*agix)
         base=base-c(230)+edical+stmisc
         base=base-(c(23)-gifts)
c IT-196 casualty worksheet line 17 uses recomputed AGI.
c Replace the loss in c(30). Federal Schedule A used AGI
c before line 10b and New York's Form 461 adjustment.
         if(law.eq.2020) then
            fedbase=max(0d0,c(2)+c(235)-c(226))
            fedcas=max(0d0,d(61)-100d0-.10d0*fedbase)
            casu=max(0d0,d(61)-100d0-.10d0*agix)
            base=base-fedcas+casu
         else
            casu=max(0d0,d(61)-100d0-.10d0*max(0d0,c(2)-divoff))
         endif
c Line 40 includes uncapped taxes. Medical, allowed investment
c interest c(236), casualty and gambling losses are outside 80%.
         subject=max(0d0,base+tax-edical-c(236)-casu-d(168))
c IT-196 line 16a excludes elected cash from the line 40 limit.
c Assume all cash qualifies. Noncash gifts count toward AGI first.
         if(law.eq.2020.or.law.eq.2021)
     &      subject=max(0d0,subject-max(0d0,gifts-c(22)))
         disallow=min(.8d0*subject,.03d0*excess)
c Worksheet 2 reduces the line 41(A) subtraction by the share
c already disallowed on line 40.
         share=0d0
         if(subject.gt.0d0) then
            scale=fscale+abs(tax)+abs(d(51))+abs(d(54))
     &           +abs(d(56))+abs(c(23))+abs(d(53))+abs(d(66))
     &           +stmisc
            share=disallow/subject
            if(exact.and.disallow.lt..8d0*subject)
     &         share=nyratio(excess,subject/.03d0,scale)
         endif
c A rounded share cannot leave more than the eligible expenses.
         subtotal=min(base,max(0d0,base-disallow+share*tax))
         xitded=subtotal*(1d0-adj)
c Tax Law 615(g). Above $1 million only the specified share of
c gifts survives (worksheets 5-6 through 2024, line 47 in 2025).
         if(nyagi-1d6.gt.nytol) xitded=.50d0*gifts
         if(nyagi-1d7.gt.nytol) xitded=.25d0*gifts
         return
      endif

c Pre-2018 Tax Law 615(g) replaces the adjustment above $1 million.
      if(law.ge.2009.and.nyagi-1d6.gt.nytol) then
         xitded=.50d0*gifts
         if(law.ge.2010.and.law.lt.2030.and.nyagi-1d7.gt.nytol)
     &      xitded=.25d0*gifts
         if(c(26).eq.0d0) xitded=0d0
         return
      endif
      xitded=max(0d0,xitded-xitded*adj)
      return
      end

      double precision function hhsepny(law,agi,ih,hhca)
      implicit double precision(a-h,o-z)
c NY Tax Law 606(b), IT-201 Table 3. Each separate return gets
c half the Table 2 credit. The combined count includes both spouses.
c Assume no income or additional dependents on the other return.
      dimension hhca(2,9,2),extra(8)
      data extra/4*15d0,2*10d0,2*5d0/
      hagi=anint(100d0*agi)/100d0
      if(law.ge.2012) hagi=anint(hagi)
      hhsepny=0d0
      do i=1,8
         if(hagi.le.hhca(1,i,2)) then
            base=(hhca(2,i,2)+(min(ih,7)-1)*extra(i))/2
            add=extra(i)/2
c From 2012 Table 3 rounds the column and the increment for
c each person over seven separately (notes 3 and 5).
            if(law.ge.2012) then
               base=anint(base)
               add=anint(add)
            endif
            hhsepny=base+max(ih-7,0)*add
            return
         endif
      enddo
      end

      double precision function hhcredny(d,c,law,agiin,mst,isep,ih,hhca)
      implicit double precision(a-h,o-z)
c NY Tax Law 606(b)(2), effective taxable years from 1986.
c For 1986 use c(68) for household size and add IT-220 line 27
c to NY income before calling the household credit worksheet.
c Single uses Table 1; joint, surviving spouse and head of household
c use Table 2. Separate returns use hhsepny.
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      integer law,mst,isep,ih,i,iyr,nadd
      dimension d(255),c(255),hhca(2,9,2),extra(8)
      data extra/4*15d0,2*10d0,2*5d0/
      iyr=int(d(101))
      divoff=.001d0
      if(ispuf.or.iyr.le.1986.or.
     &   iyr.eq.2001.or.iyr.eq.2002) divoff=0d0
      dmark=min(divoff,max(0d0,c(4)))
      slope=1d0
      if(iyr.ge.1987.and.c(91).gt.0d0) slope=c(91)
      fagi=agiin-dmark*slope
      hhcredny=0d0
      nadd=max(0,ih-1)
      hagi=anint(100d0*fagi)/100d0
      if(int(extnd(88)).gt.0) then
c IT-201 rounds federal AGI to the cent through 2011 and to the
c dollar from 2012. Each statutory band runs "over ... not over".
c From 2012 the caller supplies the sum of rounded form lines.
         if(law.ge.2012) hagi=agiin
         if(mst.eq.1) then
            do i=1,6
               if(hagi.le.hhca(1,i,1)) then
                  hhcredny=hhca(2,i,1)
                  return
               endif
            enddo
         else
            do i=1,8
               if(hagi.le.hhca(1,i,2)) then
                  hhcredny=hhca(2,i,2)/isep+nadd*extra(i)
                  return
               endif
            enddo
         endif
      else
c Default mode keeps tablki for the base table and flat per-person
c add-ons so multi-person households do not drift upward inside bands.
         if(mst.eq.1) then
c At the final limit tablki enters the open-ended zero band. Keep
c interpolation inside the table and include the limit, in whole
c cents because a sum of cents can land just over it.
            hhcredny=tablki(hhca(1,1,1),9,fagi,d)
            if(hagi.eq.hhca(1,6,1)) hhcredny=hhca(2,6,1)
         else
            hhcredny=tablki(hhca(1,1,2),9,fagi,d)/isep
            if(hagi.eq.hhca(1,8,2)) hhcredny=hhca(2,8,2)/isep
            if(hagi.le.20000d0) then
               hhcredny=hhcredny+15d0*nadd
            elseif(hagi.le.25000d0) then
               hhcredny=hhcredny+10d0*nadd
            elseif(hagi.le.32000d0) then
               hhcredny=hhcredny+5d0*nadd
            else
               hhcredny=0d0
            endif
         endif
      endif
      end

      subroutine ny213c(d,c,nfed,earned,payroll)
c IT-213 Worksheet C lines 4a and 7 (Worksheet B from 2023).
      implicit none
      integer nfed
      double precision d(255),c(255),earned,payroll,seded
c Schedule 8812 uses wages and net self-employment. Exclude
c Schedule E (including S corporations) and nonprop, which
c c(37) includes.
      seded=.5d0*c(175)
      earned=max(0d0,d(11)+d(17)+d(211)+d(214)+d(212)+d(215)-seded)
c Line 7 uses IT-213 line 4 and Schedule 8812 (2018 line 13,
c 2021 line 25). sstax saves employee tax plus half SE tax.
      payroll=0d0
      if(nfed.ge.3) payroll=max(0d0,c(253)-c(59))
      end

      subroutine nyctc18(d,c,law,ctc,numfed)
      implicit double precision(a-h,o-z)

      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)    
      dimension a3a(7),d(255),c(255)
      data a3a/75000d0,110000d0,55000d0,75000d0,110000d0,
     & 55000d0,75000d0/
      
      namelist /nyctcnml/a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,
     & wc1,wc2,wc3,wc4,wc5,wc6,wc7,wc8,wc9,
     & f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16,
     & ctc
c Mark skipped worksheet lines on every call for option 30 diagnostics.
      wc3=-9
      wc4=-9
      wc5=-9
      wc6=-9
      wc7=-9
      wc8=-9
      f9=-9
      f10=-9
      f11=-9
      f12=-9
      if(law.le.2022) then
          numkid=numfed-numlt(4,d)
      else
          numkid=numfed
      endif
c Worksheet A line 1: IT-213 line 4 (all federal qualifying children) x $1,000
      a1=numfed*1000
c IT-213 uses whole-dollar AGI; c(2) can carry a fraction of a cent
      a2=wdollar(cleanfagi(d,c),d)
c Use IT-201 line 19 before state subtractions, as on IT-215.
      if(int(extnd(88)).eq.1)
     &   call ny215(d,c,extnd,unused,a2,law,tabagi,.false.)
c IT-213 Worksheet A uses $75,000 for single filers and $55,000
c for married taxpayers filing separately.
      a3=a3a(int(d(2)))
c      if(c(2).ge.a3) then 
c          ctc=0
c          return
c      endif
c IT-213 Worksheet A line 4: increase the excess to the next multiple of $1,000
      a4=max(0d0,dble(ceiling((a2-a3)/1000d0)))*1000d0
      a5=.05*a4
      a6=max(0d0,a1-a5)
      a7=c(52)+c(70)
c Foreign tax, elderly, education and care credits (Schedule 3). The
c 2021 federal care credit is refundable and not on these lines.
      a8=d(34)+c(54)+c(56)
      if(int(d(101)).ne.2021) a8=a8+c(53)
      if(int(extnd(88)).eq.1) then
         a7=wdollar(a7,d)
         a8=wdollar(a8,d)
      endif
      a9=max(0d0,a7-a8)
      a10=min(a6,a9)                         ! limitation to fiitax
      f6=a10
      if(.true.) then 
         wc9=0   ! always do wkst c, even if unnecessary
         wc1=a6
         wc2=f6
         if(wc2.ge.wc1) then 
             f7=0 
             goto 99    
         endif
         wc3=wc1-wc2
         call ny213c(d,c,numfed,wc4,wc7)
         if(int(extnd(88)).eq.1) then
            wc4=wdollar(wc4,d)
            wc7=wdollar(wc7,d)
         endif
         wc5=wc4-3000
         wc6=.15*max(0d0,wc5)
         if(int(extnd(88)).eq.1) wc6=wdollar(wc6,d)
         wc8=max(wc6,wc7)
         wc9=min(wc3,wc8)
         f7=wc9
      endif

99    continue  
      f8=f6+f7
      if(f8.gt.0) then 
          f9=numfed
          f10=f8/f9
          f11=numkid
          f12=f10*f11
          if(int(extnd(88)).eq.1) then
c From 2023 the form takes 33% of the sum directly.
             if(law.le.2022) then
                f10=wdollar(f10,d)
                f12=f10*f11
             else
                f12=f8
             endif
          endif
          f13=.33*f12
          if(int(extnd(88)).eq.1) f13=wdollar(f13,d)
      else
          f13=0
      endif
      f14=numkid
      f15=100*f14
c IT-213: if line 3 is No (FAGI above the limit), skip lines 14 and 15
      if(a2.gt.a3) f15=0
      f16=max(f13,f15)
c IT-213: the child is claimed as a dependent on the federal return.
      if(d(105).gt.0d0) f16=0
      ctc=f16
      if(int(extnd(30)).eq.1331)  write(*,nyctcnml)
      return
      end
      

c Sum of magnitudes entering AGI, before pension exclusions.
c Keep offsetting earnings separate, but count only allowed losses
c and computed adjustments.
      subroutine nyagibasis(d,c,law,agi,recomp,
     &                       divoff,fagi,nyagi,fscale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255)
      double precision nyagi
c law87 already stripped the mill in 2001-02.
      iyr=int(d(101))
      divoff=.001d0
      if(ispuf.or.iyr.eq.2001.or.iyr.eq.2002) divoff=0d0
c IT-196 (2020) lines 2, 26 and line 40 worksheet line 5
c all refer to IT-201 line 19a, before NY pension exclusions.
      fagi=c(2)-divoff
      if(law.eq.2020) fagi=recomp-divoff
      nyagi=agi-divoff
c Count the two shares of a joint marginal increment separately.
      wages=abs(x(11))+abs(x(12))+abs(d(85)-x(11))
     &     +abs(d(86)-x(12))
      ui=abs(c(78))
      if(law.eq.2020) ui=abs(d(82))
      business=abs(d(211))+abs(d(212))+abs(d(214))+abs(d(215))
      business=business+abs(x(53))+abs(x(54))
     &        +abs(d(17)-(x(53)+x(54)))
c Schedule E. Use the rental loss after its own passive loss limit.
      prop=abs(d(79))
      if(extnd(89).gt.0d0)
     &    prop=abs(x(17))+abs(x(3))+abs(x(23))
     &        +abs(d(79)-(x(17)+x(3)+x(23)))
      rent=c(151)
      sched=abs(rent)+abs(d(74))+abs(d(75))+abs(d(76))
     &     +abs(d(77))+abs(d(78))+prop+abs(d(213))
      if(extnd(86).gt.0d0) sched=abs(d(142))
      business=business+sched
c Form 461. In law24 the gross loss and its disallowed part
c are added on opposite sides of other income. A large loss can
c erase a real fraction of a cent from c(2). Only in this case
c regroup those terms before testing IT-196 rounding points.
      if(c(226).gt.0d0) then
         payui=d(11)+c(78)
c State law through 2021 includes pay and UI in the loss limit.
         if(law.le.2021) then
            allowed=d(17)+d(211)+d(214)+d(212)+d(215)+c(8)
            allowed=allowed+d(11)+d(82)+c(226)
            payui=0d0
            wages=0d0
            ui=0d0
         else
c Passive rental losses are applied after Form 461.
            allowed=eblf(int(d(101)),d)+min(0d0,c(151))
         endif
         business=abs(allowed)
         fagi=payui+allowed+(c(4)-divoff)+c(6)+d(14)
     &        +d(19)+d(20)+d(21)+d(22)+d(23)+d(24)+d(72)
     &        +d(224)-c(17)+c(79)
         nyagi=fagi+(agi-recomp)
      endif
      gains=abs(d(68))+abs(d(70))
      if(d(101).ge.1997) gains=gains+abs(d(18))
      if(c(5).lt.c(6)) gains=abs(c(6))
      fscale=wages+ui+business+gains+abs(c(4)-divoff)
     &    +abs(d(14))+abs(d(19))+abs(d(20))+abs(d(21))
     &    +abs(d(22))+abs(d(23))+abs(d(24))+abs(d(72))
     &    +abs(d(224))+abs(c(17))+abs(c(79))
      end

c IT-201-I and IT-196-I. In exact mode compare the unrounded
c numerator with the half point in dollars, then round ties up.
      double precision function nyratio(amount,base,scale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      nyratio=amount/base
      if(int(extnd(88)).ne.1.or.amount.le.0d0) return
      units=aint(1d4*nyratio)
      half=(units+.5d0)*base/1d4
      if(half-amount.le.64d0*epsilon(1d0)*scale) units=units+1d0
      nyratio=min(1d0,units/1d4)
      end

      subroutine nytax22(d,c,statax,law,propcr)
      implicit double precision(a-h,o-z)

      common/mtrstep/fdiff,mtr
      double precision, save :: baserebate
      common/oneage/lone
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/xcom/x(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255)
      dimension tab22(3,9,3),tab24(3,9,3)

      data tab22/
     s     8500., 4.00,     0.00,     11700.,  4.5,   42.50,
     s    13900., 5.25,   130.25,     80650., 5.85,   213.65,
     s   215400., 6.25,   536.25,   1077550., 6.85,  1828.65,
     s  5000000., 9.65, 32000.05,  25000000.,10.30, 64500.05,
     s  1d20    ,10.90, 214500.05,
     j    17150., 4.,       0.00,     23600.,  4.5,     85.75,
     j    27900., 5.25,   262.75,    161550., 5.85,   430.15,
     j   323200., 6.25,  1076.35,   2155350., 6.85,  3015.55,
     j  5000000., 9.65, 63365.35,  25000000.,10.30,95865.35,
     j  1d20    ,10.90,245865.35,
     h    12800., 4.00,     0.00,     17650.,  4.5,    64.00,
     h    20900., 5.25,   196.38,    107650., 5.85,   321.78,
     h   269300., 6.25,   752.38,   1616450., 6.85,  2368.18,
     h  5000000., 9.65, 47628.78,  25000000.,10.30, 80128.78,
     h  1d20    ,10.90, 230128.78/

c Head of household 4.5% bracket ends at $17,650 (IT-201-I 2023
c p. 46, 2024 and 2025 p. 33, HOH tax rate schedule).
      data tab24/
     s     8500,  4.00,        0,     11700, 4.50,    42.50, 
     s    13900,  5.25,   130.25,     80650, 5.50,   165.00, 
     s   215400,  6.00,   568.25,   1077550, 6.85,  2399.15,
     s  5000000,  9.65, 32570.55,  25000000,10.30, 65070.55,
     s     1d20, 10.90,215070.55,
     j    17150., 4.00,     0.00,    23600.,4.5,     85.75,
     j    27900., 5.25,   262.75,   161550.,5.50,   332.50,
     j   323200., 6.00,  1140.25,  2155350.,6.85,  3887.45,
     j  5000000., 9.65, 64237.25, 25000000.,10.30,96737.25,
     j  1d20    ,10.90,248737.25,
     h    12800,  4.00,     0.00,     17650, 4.50,    64.00,
     h    20900,  5.25,   196.38,    107650, 5.50,   248.63,
     h   269300,  6.00,   786.88,   1616450, 6.85,  3075.93,
     h  5000000,  9.65, 48336.53,  25000000,10.30, 80836.53,
     h     1d20, 10.90,230836.53/

      dimension wkst22(5,7,3),wkst24(5,7,3)
c columns are worksheet#,rec-base-amt,incr-ben-amt,mult-by
c Head of household worksheet 13 covers taxable income up to and
c worksheet 14 line 6 starts at $1,616,450 (IT-201-I 2022-2025).
      data wkst24/
     s       7,  215400,     0,      0,  6.0,
     8       8, 1077550,   568,   1831,    0,
     9       9,     5d6,  2399,  30172,    0,
     O      10,    1d20, 32571,  32500,    0,
     1      11,    1d20,     0,      0, 10.9,
     &    10*0,
     j       1,  161550,     0,      0,  5.5,
     2       2,  323200,   333,    807,    0,
     3       3, 2155350,  1140,   2747,    0,
     4       4,     5d6,  3887,  60350,    0,
     5       5,    1d20, 64237,  32500,    0,
     6       6,    1d20,     0,      0, 10.9,
     &     5*0,
     h      12,  269300,     0,      0,  6.0,
     3      13, 1616450,   787,   2289,    0,
     4      14,     5d6,  3076,  45261,    0,
     5      15,    1d20, 48337,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/

c Worksheets 4 and 9 print 60,349 and 30,171 in 2022, a dollar
c more from 2023 (IT-201-I 2022, pp. 46 and 48).
      data wkst22/
     s       7,  215400,     0,      0, 6.25,
     8       8, 1077550,   536,   1293,    0,
     9       9,     5d6,  1829,  30171,    0,
     O      10,    1d20, 32000,  32500,    0,
     1      11,    1d20,     0,      0, 10.9,
     &    10*0,
     j       1,  161550,     0,      0, 5.85,
     2       2,  323200,   430,    646,    0,
     3       3, 2155350,  1076,   1940,    0,
     4       4,     5d6,  3016,  60349,    0,
     5       5,    1d20, 63365,  32500,    0,
     6       6,    1d20,     0,      0, 10.9,
     &     5*0,
     h      12,  269300,     0,      0, 6.25,
     3      13, 1616450,   752,   1616,    0,
     4      14,     5d6,  2368,  45261,    0,
     5      15,    1d20, 47629,  32500,    0,
     6      16,       0,     0,      0, 10.9,
     &    10*0/

      dimension stda(4),rthrs(4,2022:2025)
      data stda/8000,16050,11200,8000/
      data rthrs/
     & 290850,349000,319950,174500, 313200,375850,344500,187900,
     & 330200,396250,363250,198100, 340700,408850,374800,204400/

c Household Credit
      dimension hhca(2,9,2)
      data hhca/
     s  5000d0,75d0,   6000d0,60d0,   7000d0,50d0,
     s 20000d0,45d0,  25000d0,40d0,  28000d0,20d0,
     s    1d20, 0d0,     1d20, 0d0,     1d20, 0d0,
     j  5000d0,90d0,   6000d0,75d0,   7000d0,65d0,
     j 20000d0,60d0,  22000d0,60d0,  25000d0,50d0,
     j 28000d0,40d0,  32000d0,20d0,     1d20, 0d0/

      logical oldt,olds,in,exact,usetab
      double precision nytable,rdol,hhcredny,vtline1
c Round to dollars. Millionths only take binary noise off a half.
      rdol(v)=anint(anint(1d6*v)/1d6)
c Whole dollars straight from the amount, not by way of cents.
      rone(v)=sign(anint(rndup(abs(v))),v)

      fedabs(i)=abs(d(i))

c IT-196. Round only in exact mode. Allow for binary error on
c input lines. Subsequent fractions use whole-dollar operands.
      whole(v,s)=merge(sign(aint(abs(v))+merge(1d0,0d0,
     &   .5d0-mod(abs(v),1d0).le.64d0*epsilon(1d0)*s),v),v,exact)
      rounded(v)=merge(anint(v),v,exact)

      exact=int(extnd(88)).gt.0
      mst=d(2)
      m=int(filing(mstsurv(mst),1.,2.,3.,4.))
      sep=d(3)
      hy = max(0d0,c(2)+d(91)-c(79)+d(41))
c Pension Exclusion (NY Tax Law 612(c)(3-a), IT-201 line 29:
c age 59.5+, up to $20,000 per qualifying spouse from pensions
c included in federal AGI. TAXSIM has one combined pension input
c and year-end ages only: if one spouse is >=59.5 all pension is
c attributed to that spouse (up to $20k); if both on a joint return
c are >=59.5 the couple gets up to $40k. Ages >=59.5 qualify fully;
c ages <59.5 receive $0.)
      oldt=d(205).ge.59.5d0
      olds=mst.eq.2.and.d(206).ge.59.5d0
      pension=max(0d0,d(20)+d(72))
      pensub=0d0
c If only one age was given, the pension is that spouse's.
      if(oldt.and.olds.and.lone.eq.0) then
         pensub=min(pension,40000d0)
      elseif(oldt.or.olds) then
         pensub=min(pension,20000d0)
      endif
c IT-201 line 27 subtracts taxable Social Security at any age
      penex=pensub+c(79)
c IT-201 line 25, Tax Law 612(c)(7): subtract a state income tax
c refund in federal AGI.
      refund=d(22)

c AGI
      agi=c(2)-refund-penex
      if(d(105).gt.0) then
         divoff=.001d0
         if(ispuf.or.c(4).eq.0d0) divoff=0d0
         divs=c(4)-divoff
c Form 461 net plus its disallowed loss, then allowed negative
c rent (added after Form 461). Do not mix in excluded benefits
c or federally taxable state refunds (IT-201 lines 25 and 27).
         allowed=c(239)+c(226)+min(0d0,c(151))
         base=d(11)+divs+d(14)+d(20)+d(23)+d(72)
     &       +c(6)+d(21)+d(24)+d(19)+d(224)
     &       +allowed-c(17)+c(78)
         depagi=base+d(22)+c(79)
         agi=base-pensub
         wages=abs(x(11))+abs(x(12))
     &        +abs(d(85)-x(11))+abs(d(86)-x(12))
         schedc=fedabs(211)+fedabs(212)+fedabs(214)+fedabs(215)
         schedc=schedc+abs(d(17)-d(216))+abs(d(216))
c Schedule E uses the allowed rental amount. Option 86
c supplies the total instead. Under 89, two Schedule C amounts
c are folded into 79.
         buse=abs(c(8))
         if(extnd(86).le.0) then
            buse=abs(c(151))+fedabs(74)+fedabs(75)
     &          +fedabs(76)+fedabs(77)+fedabs(78)+fedabs(213)
            other=d(79)
            if(extnd(89).gt.0) other=other-d(211)-d(212)
            buse=buse+abs(other)
         endif
         business=schedc+buse
c Only the allowed loss and subsequent rent reach this sum.
         if(c(226).gt.0) then
            business=abs(c(239)+c(226))+max(0d0,-c(151))
         endif
         gains=fedabs(68)+fedabs(70)+fedabs(18)
         if(c(5).lt.c(6)) gains=abs(c(6))
         scale=wages+business+gains+fedabs(14)+fedabs(19)
     &        +fedabs(20)+fedabs(21)+fedabs(23)+fedabs(24)
     &        +fedabs(72)+fedabs(224)+abs(c(17))+abs(divs)
     &        +abs(c(78))
c IT-201 filing depends on federal AGI before NY subtractions.
         scale=scale+fedabs(22)+abs(c(79))
         tol=64d0*epsilon(1d0)*scale
         if(exact) then
c Subtract the same taxable benefits that entered federal AGI.
            fedagi=vtline1(d,c,ss)
            rbase=fedagi-rounded(d(22))-rounded(ss)
            stateagi=rbase-rounded(pensub)
            agi=stateagi
            depagi=fedagi
         else
            fedagi=depagi
            stateagi=agi
         endif
      endif

c Standard Deduction
      stded=stda(m)
      if(d(105).gt.0) stded=3100d0

c Real Property Tax Credit IT-214 (computed in nytax via it214())
c IT-214 line 4 excludes anyone claimable as a dependent.
      pcred=propcr
      if(d(105).gt.0) pcred=0d0

c Itemized Deductions
      if(d(105).gt.0.and.exact) then
         fagix=max(0d0,fedagi)
         dedsop=rthrs(m,law)
c Line 40 worksheet.
         call nysalt(d,c,base41,tax5raw)
         taxscale=abs(c(217))+abs(d(51))+abs(d(54))
         tax5=whole(max(0d0,tax5raw),taxscale)
         dint=c(31)
         other=base41-c(230)-dint-c(23)-d(51)-d(54)
         residual=abs(base41)+abs(c(230))+abs(dint)
     &           +abs(c(23))+abs(d(51))+abs(d(54))
         if(abs(dint-(d(56)+c(236))).lt.0.005d0) then
            rdint=rounded(d(56))+rounded(c(236))
         else
            rdint=whole(dint,abs(dint))
         endif
         rchar=giftlines(fagix)
         rmisc=max(0d0,rounded(d(63))-rounded(.02d0*fagix))
         rmed=max(0d0,rounded(d(47)+d(48)+d(49))
     &                -rounded(.1d0*fagix))
         total=tax5+rounded(d(51))+rounded(d(54))+rdint+rchar
     &        +whole(other,residual)+rmisc
         exempt=max(0d0,d(61)-100d0-.1d0*fagix)
         casualty=whole(exempt,fedabs(61)+.1d0*fagix)
         base40=max(0d0,total-casualty-whole(c(236),abs(c(236)))
     &                  -rounded(d(168)))
         excess=max(0d0,fedagi-dedsop)
         dedphs=rounded(min(.8d0*base40,.03d0*excess))
c Worksheet 2 lines 3-8. Only subtract the portion of line 5
c remaining after the overall limitation.
         ratio=0d0
         if(base40.gt.0) ratio=rounded(10000d0*dedphs/base40)
         sub41=tax5-rounded(tax5*ratio/10000d0)
         xitded=max(0d0,total+rmed-dedphs-sub41)
c IT-196 lines 46-47, worksheets 3-6, single filer.
         if(stateagi.gt.1000000d0) then
            xitded=rounded(.50d0*rchar)
            if(stateagi.gt.10000000d0)
     &         xitded=rounded(.25d0*rchar)
         elseif(stateagi.gt.525000) then
            xitded=xitded-rounded(xitded/2)
         elseif(stateagi.gt.100000) then
            quarter=rounded(xitded/4)
            ramp=min(50000d0,stateagi-100000d0)
            if(stateagi.gt.475000) then
               xitded=xitded-quarter
               ramp=stateagi-475000d0
            endif
            xitded=xitded-rounded(quarter*rounded(ramp/5)/10000d0)
         endif
         xitded=max(0d0,xitded)
      elseif(d(105).gt.0) then
         call nyitem(d,c,law,c(2)-penex-d(22),c(2),pcred,agi,xitded)
      else
c IT-201 lines 19, 25, 27, 29 and 33 in whole dollars.
         ragi=agi
         if(int(extnd(88)).eq.1) then
            rc2=vtline1(d,c,ss)
            ragi=rc2-rone(ss)-rone(pensub)-rone(refund)
         endif
         call nyitem(d,c,law,agi,c(2),pcred,ragi,xitded)
      endif

c College Tuition Deduction not implemented
      tuit=sum(d(143:144))
      edded=min(10000d0,tuit)

c Personal Exemptions for dependents only
      exemp=(c(68)-d(7))*1000

c Taxable Income
      deduc=max(stded,xitded)
c The dependent worksheet above already excluded the marker.
      base=agi
      if(d(105).le.0d0) base=agi-agimill(int(d(101)))
      taxinc=max(0d0,base-deduc-exemp)
c Tax Before Credits with Worksheets 1-16.
c Married filing separately uses the single rate schedule and tax
c computation worksheets 7-11 (IT-201-I 2022-2025, "Single and
c married filing separately - filing status 1 and 3").
      mtab=m
      if(m.eq.4) mtab=1
      usetab=.false.
      if(int(extnd(88)).eq.1) then
         if(d(105).gt.0) then
            ragi=stateagi
            rcare=stateagi
            rtaxi=max(0d0,ragi-deduc-anint(exemp))
            usetab=ragi.le.107650d0.and.rtaxi.lt.65000d0
         else
c IT-201-I and IT-196-I require whole-dollar amounts on each income,
c subtraction, deduction and exemption line, and put qualifying
c surviving spouses (mstat=5, converted to HOH when depx>0) in the
c joint column.
c IT-201 line 33 also feeds IT-216.
         rcare=ragi
         rc2x=max(0d0,rc2)
         call nysalt(d,c,rbase,rtax)
         redic=max(0d0,rdol(d(47)+d(48)+d(49))-rdol(.1d0*rc2x))
         rmisc=max(0d0,rdol(d(63))-rdol(.02d0*rc2x))
         rchar=giftlines(rc2x)
         d51net=d(51)-min(max(0d0,d(51)),pcred)
         xrest=rbase-c(230)-c(23)-d(51)-d(54)-d(56)-d(53)
         rxit=max(0d0,redic+rdol(d51net)+rdol(d(54))+rdol(d(56))+rchar+
     &        rdol(d(53))+rmisc+rdol(xrest))
         m40=int(filing(mst,1.,2.,3.,4.))
         if(int(x(4)).eq.5) m40=2
         rexcs=max(0d0,rc2x-rthrs(m40,law))
         if(rexcs.gt.0d0) then
            rcasu=max(0d0,rdol(d(61))-100d0-rdol(.10d0*rc2x))
            rtaxr=rdol(rtax)
            rsubj=rxit+rtaxr-redic-rdol(c(236))-rcasu-rdol(d(168))
            rdis=rdol(min(.8d0*max(0d0,rsubj),.03d0*rexcs))
            rshr=0d0
            if(rsubj.gt.0d0) rshr=anint(1d4*rdis/rsubj)/1d4
            rxit=min(rxit,max(0d0,rxit-rdis+rdol(rshr*rtaxr)))
         endif
         radj=0d0
c Above the table range line 47 also needs IT-196 worksheets
c 4-6. Apply the same limits as nyitem to whole-dollar lines.
         if(ragi.gt.1d6) then
            rxit=anint(.5d0*rchar)
            if(ragi.gt.1d7) rxit=anint(.25d0*rchar)
         elseif(ragi.gt.525000d0) then
            radj=anint(rxit/2)
         elseif(ragi.gt.475000d0) then
            quarter=anint(rxit/4)
            share=anint((ragi-475000d0)/5)
            radj=quarter+anint(quarter*share/1d4)
         elseif(ragi.gt.100000d0) then
            rphas=filing(mst,100000d0,200000d0,150000d0,100000d0)
            if(int(x(4)).eq.5) rphas=200000d0
            rproc=anint(1d4*max(0d0,min(50000d0,ragi-rphas))/50000d0)
     &            /1d4
            radj=rdol(rproc*rdol(.25d0*rxit))
         endif
         rxit=max(0d0,rxit-radj)
         rded=max(stded,rxit)
         rtaxi=max(0d0,ragi-rded-anint(exemp))
         usetab=ragi.le.107650d0.and.rtaxi.lt.65000d0
         endif
      endif
      if(int(extnd(88)).eq.1) then
         mtbl=mtab
         if(int(x(4)).eq.5) mtbl=2
         if(usetab) then
            taxbc=nytable(law,mtbl,rtaxi)
         elseif(law.eq.2022) then
            call nysched(tab22(:,:,mtbl),wkst22(:,:,mtbl),
     &                   ragi,rtaxi,taxbc)
         else
            call nysched(tab24(:,:,mtbl),wkst24(:,:,mtbl),
     &                   ragi,rtaxi,taxbc)
         endif
      else
c A claimed filer's AGI above already leaves TAXSIM's dividend out.
         bump=agimill(law)
         if(d(105).gt.0d0) bump=0d0
c Half of federal setax, c(175): both spouses, or option 87's tax.
         seded=.5d0*c(175)
         if(law.le.2022) then
            call nyminus(tab22(1,1,mtab),9,wkst22(1,1,mtab),7,agi,
     &           bump,taxinc,seded,deduc.le.stded,taxbc)
         else
            call nyminus(tab24(1,1,mtab),9,wkst24(1,1,mtab),7,agi,
     &           bump,taxinc,seded,deduc.le.stded,taxbc)
         endif
      endif
c v41 is the schedule rate at taxable income before any rounding.
c Surviving spouses use the joint schedule.
      mrt=mtab
      if(int(x(4)).eq.5) mrt=2
      do 41 i=9,1,-1
         if(law.le.2022) then
            if(i.eq.9.or.taxinc.lt.tab22(1,i,mrt)) rt=tab22(2,i,mrt)
         else
            if(i.eq.9.or.taxinc.lt.tab24(1,i,mrt)) rt=tab24(2,i,mrt)
         endif
41    continue
      rt=rt/100d0
c Filing Requirement
      if(d(105).eq.1) then
c IT-201, Who must file, Tax Law 651(a)(1)(B). No NY additions.
         if(depagi-3100d0.le.tol) taxbc=0
      else
         if(agi.le.3000) taxbc=0
      endif

C Credits, Non-Refundable

C Household Credit
      hcred=0d0
      if(int(d(105)).eq.0) then
         hhagi=c(2)
         if(int(extnd(88)).eq.1) hhagi=rc2
         if(x(4).eq.6.or.x(4).eq.66) then
            hcred=hhsepny(law,hhagi,2+int(d(8)),hhca)
         elseif(m.eq.1.or.m.eq.2.or.m.eq.3) then
            ih=int(d(7)+d(8))
            hcred=hhcredny(d,c,law,hhagi,mst,int(sep),ih,hhca)
         endif
      endif
      gcred=min(hcred,taxbc)      

c Real Property Tax Credit IT-214 set above before nyitem.
c College Tuition Credit
      ctuit = d(143)+d(144)
      if(tuit.ge.5000.) then 
         edcred=.04*ctuit
      else
         edcred=min(200d0,ctuit)
      endif

C Refundable Credits

c Earned Income Credit 
      earny = c(37)
       eitc=c(59)
c 2021 NYS eic for individuals with No Qualifying Children
      earncr = max(0.0d0,.3d0*eitc-min(hcred,max(0d0,taxbc)))

c Child and Dependent Care Credit
c IT-216 line 13 uses NY AGI, in whole dollars on the form.
      agix=wcent(base,d)
      if(int(extnd(88)).eq.1) then
         percen=care216(rcare)
      else
         percen=pnycdc(base,agix)
      endif
      num=numlt(13,d)
      if(num.eq.0) then 
         chcrlim=0
      elseif(num.eq.1) then 
         chcrlim=3000
      elseif(num.eq.2) then
         chcrlim=6000
      elseif(num.eq.3) then
         chcrlim=7500
      elseif(num.eq.4) then 
         chcrlim=8500
      elseif(num.gt.4) then 
         chcrlim=9000
      endif
c IT-216 lines 6-8 allow more than the federal two-person cap.
      expense=min(chcrlim,c(254))
      chcr=c(73)*expense*percen
      if(mst.eq.6) chcr=0
c IT-216 follows eligibility for the federal credit.
      if(d(105).gt.0d0) chcr=0

c Empire State Child Tax Credit
      if(law.le.2024) then 
          call nyctc18(d,c,law,ctc,numlt(17,d))
      else
c 2025 IT-213 lines 1-9: $1,000 per child under 4, $330 per child
c 4-16, less 1.65% of FAGI (rounded down to $1,000) over the limit
          call nyctc(ctc,d,c,law,mst,agi)
      endif

c Tax Law 606(qqq): 2025 inflation refund based on the 2023 IT-201.
c In payment year mode this record stands in for the 2023 return.
      rebate=0d0
      if((law.eq.2023.or.law.eq.2025).and.d(105).eq.0d0) then
         rbagi=anint(agi)
c IT-201 line 33 comes from whole-dollar lines.
         if(int(extnd(88)).eq.1) rbagi=ragi
c x(4) retains surviving spouse status after conversion to HOH.
         if(m.eq.2.or.x(4).eq.5d0) then
            if(rbagi.le.150000d0) then
               rebate=400
            elseif(rbagi.le.300000d0) then
               rebate=300
            endif
         else
            if(rbagi.le.75000d0) then
               rebate=200
            elseif(rbagi.le.150000d0) then
               rebate=150
            endif
         endif
      endif
      rebate=rebatef(rebate,law,2023,2025)
c A change in 2025 income cannot change the 2023 return.
      if(law.eq.2025.and.int(extnd(27)).eq.0) then
         if(fdiff.eq.0d0) baserebate=rebate
         rebate=baserebate
      endif
c Book with IT-213 only on request. priorrebate handles 2024.
      if(law.eq.2023.and.int(extnd(27)).eq.1.and.
     &   d(105).eq.0d0) then
         call nychildpay(d,c,law,ctc,pay)
         rebate=rebate+pay
      endif
      
      refno=gcred+edcred
      refcrd=pcred+ctc+earncr+chcr+rebate
      credit=refno+refcrd
      statax=max(0d0,taxbc-refno)-refcrd
      return

      contains
c IT-196 lines 16 and 17 carry separate Schedule A amounts.
c Apply the limits before rounding each line for line 19.
      double precision function giftlines(income)
      implicit none
      double precision income,cash,asset,flag1,flag2,rndup
      double precision nygift
      call stategifts(d,cash,asset)
      call giftlimit(income,cash,asset,flag1,flag2)
      giftlines=nygift(anint(rndup(cash))+anint(rndup(asset)),
     &                 income,law)
      end function giftlines
      end

      subroutine nyctc(ctc,d,c,law,mst,agi)
c Empire State Child Credit, Tax Law 606(c-1), Form IT-213. Refundable.
c 2018-2024: the greater of 33% of the federal child credit computed
c   under pre-TCJA rules (IT-213 worksheets A and C) attributable to
c   NY qualifying children, or $100 per NY qualifying child. The $100
c   minimum is not available if FAGI exceeds the threshold.
c   NY qualifying children are ages 4-16 through 2022, 0-16 2023-2024.
c 2025+: $1000 per child under 4 plus $330 (2025) or $500 (2026+) per
c   child 4-16, reduced by $16.50 for each $1000 by which FAGI (rounded
c   down to $1000) exceeds the threshold.
c   https://www.tax.ny.gov/pit/credits/empire_state_child_credit.htm
c Thresholds: $110,000 joint, $55,000 separate, $75,000 otherwise.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/nyctca/law,mst,nfed,nny,nlt4,n4to16,thresh,fagi,excess,
     &   wa1,wa6,wa8,wa11,wanon,wc3,wc6,wc9,wcadd,fedcr,x33,x100,ctc

      ctc=0d0
      nny=0
      excess=0d0
      wa1=0d0
      wa6=0d0
      wa8=0d0
      wa11=0d0
      wanon=0d0
      wc3=0d0
      wc6=0d0
      wc9=0d0
      wcadd=0d0
      fedcr=0d0
      x33=0d0
      x100=0d0
      fagi=c(2)
c IT-213 takes IT-201 line 19, in whole dollars.
      if(int(extnd(88)).eq.1)
     &   call ny215(d,c,extnd,unused,fagi,law,tabagi,.false.)
      if(mst.eq.2.or.mst.eq.5) then
         thresh=110000d0
      elseif(mst.eq.3.or.mst.eq.6) then
         thresh=55000d0
      else
         thresh=75000d0
      endif
c NY Tax Law 606(c-1)(1-a)(D) has its own age test.
      if(law.ge.2025.and.law.le.2027) then
         nfed=ndeplt(17,d)
         nlt4=ndeplt(4,d)
      else
         nfed=numlt(17,d)
         nlt4=numlt(4,d)
      endif
      n4to16=max(0,nfed-nlt4)

      if(law.ge.2025) then
         if(law.eq.2025) then
            amt416=330d0
         else
            amt416=500d0
         endif
c IT-213 line 6: FAGI rounded down to the nearest $1000
         if(int(extnd(88)).eq.1) then
            excess=max(0d0,1000d0*aint(max(0d0,fagi)/1000d0)-thresh)
         else
            excess=max(0d0,fagi-thresh)
         endif
         ctc=1000d0*nlt4+amt416*n4to16
         reduction=16.5d0*excess/1000d0
         if(law.eq.2025.and.int(extnd(88)).eq.1)
     &      reduction=wdollar(reduction,d)
         ctc=max(0d0,ctc-reduction)
      else
         if(law.le.2022) then
            nny=n4to16
         else
            nny=nfed
         endif
         if(nny.gt.0) then
c Worksheet A: pre-TCJA federal child credit, limited by tax liability
            wa1=1000d0*nfed
            wa6=rup(max(0d0,fagi-thresh),1000d0)
            wa8=max(0d0,wa1-.05d0*wa6)
            wa11=max(0d0,c(52)+c(70)-(c(51)+c(53)+c(54)+c(56)))
            wanon=min(wa8,wa11)
c Worksheet C: pre-TCJA additional child tax credit
            wc3=wa8-wanon
            wc6=.15d0*max(0d0,c(37)-3000d0)
            wc9=0d0
            if(nfed.ge.3) wc9=max(0d0,.5d0*c(75)-c(59))
            wcadd=min(wc3,max(wc6,wc9))
            fedcr=wanon+wcadd
c IT-213 lines 9-16: share attributable to NY qualifying children
            x33=.33d0*fedcr*nny/nfed
            x100=100d0*nny
            if(fagi.gt.thresh) x100=0d0
            ctc=max(x33,x100)
c IT-213: the child is claimed as a dependent on the federal return.
            if(d(105).gt.0d0) ctc=0d0
         endif
      endif
c      if(int(extnd(30)).eq.133) write(*,nyctca)
      return
      end
 
c IT-201-I 2022-25, state rate schedule and worksheets 1-16.
      subroutine nysched(tab,wkst,agi,ti,tax)
      implicit double precision(a-h,o-z)
      dimension tab(3,9),wkst(5,7)
c Worksheets 6, 11 and 16 depend on AGI, even if deductions
c put taxable income in a lower bracket.
      if(agi.gt.25d6) then
         tax=anint(ti*1090d0/1d4)
         return
      endif
c Compute the printed base by accumulating basis points and
c rounding once at the lower limit. Include the upper limit.
      total=0d0
      lower=0
      do i=1,9
         rate=anint(tab(2,i)*100d0)
         if(ti.le.tab(1,i)) exit
         total=total+rate*(tab(1,i)-lower)
         lower=int(tab(1,i))
      enddo
      tax=anint(total/1d4)+anint(rate*(ti-lower)/1d4)
      if(agi.le.107650d0) return

c First worksheet in each column phases in the difference
c from line 3. Later ones supply both recapture amounts.
      start=107650d0
      do j=1,6
         if(ti.le.wkst(2,j)) exit
         start=wkst(2,j)
      enddo
      benefit=wkst(4,j)
      if(j.eq.1) then
         flat=anint(ti*anint(100d0*wkst(5,j))/1d4)
         benefit=flat-tax
      endif
c The four-place share increases by .0001 per five dollars.
      share=anint(min(50000d0,agi-start)/5d0)
      tax=tax+wkst(3,j)+anint(benefit*share/1d4)
      end

      subroutine nyminus(tab,ntab,wkst,nwkst,agi,bump,taxinc,
     &                   seded,standard,statax)
      implicit double precision (A-H,O-Z)
      logical standard,fits,over,ongrid
      common/xcom/x(55)
      common/mtrstep/fdiff,mtr
      dimension tab(3,ntab),wkst(5,nwkst)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/nml/agi,jj,thres,excagi,taxinc,progtax3,
     & flattax,rt,ii,rba4,bai5,x8,x9,statax
c Is income v over the limit b, in whole cents with half cents up?
c rough: allow for the noise of the sums, 3.5 epsilons of the inputs,
c or half an epsilon for income off the grid: a larger allowance
c carries incomes just below a half cent over the limit.
c fits: most incomes end within four decimals apart from half of
c self-employment tax. Possible ones then lie 2.5d-9 apart, so
c compare that grid, if the half is held finely enough.
      rough(v)=anint(100d0*(v+room*slack))/100d0
      grid(v)=anint((v+seded)*1d4)
      fits(v)=ongrid.and.abs(grid(v)/1d4-seded-v).le.slack.and.
     &        spacing(seded).lt.5d-10
      over(v,b)=(fits(v).and.(grid(v)-b*1d4)/1d4-seded.ge.
     &          .005d0-1.25d-9).or.(.not.fits(v).and.rough(v).gt.b)
c The grid needs amounts and a step of up to four decimals. Option
c 69 deducts its rate times the lower wage of a couple: with a wage
c and cap in cents, a rate in hundredths keeps it on the grid.
      ongrid=all(x(11:32).eq.anint(1d4*x(11:32))/1d4).and.
     &      all(x(35:36).eq.anint(1d4*x(35:36))/1d4).and.
     &      all(x(53:54).eq.anint(1d4*x(53:54))/1d4).and.
     &      fdiff.eq.anint(1d4*fdiff)/1d4
      if(x(4).eq.2d0.and.extnd(69).ne.0d0) ongrid=ongrid.and.
     &   extnd(69).eq.anint(100d0*extnd(69))/100d0.and.
     &   extnd(70).eq.anint(100d0*extnd(70))/100d0.and.
     &   extnd(71).eq.0d0
      room=.875d0
      if(standard.and..not.ongrid) room=.125d0
      slack=rndhi(agi)-agi
      do i=1,ntab
         ii=i
         if(taxinc.lt.tab(1,i)) exit
      enddo
      rt=tab(2,ii)/100d0
      flattax=taxinc*rt
      progtax3=flattax-tab(3,ii)

c IT-201-I worksheets 6, 11 and 16 use AGI for the cutoff
c and charge 10.9% even in a lower taxable income bracket.
c Compare whole cents without TAXSIM's $.001 dividend (bump).
      if(over(agi-bump,25d6)) then
         statax=taxinc*.109d0
         return
      endif

c "Not over" includes the upper limit. Compare whole cents only.
c Itemized deductions can have finer digits that look like noise.
      do j=1,7
         jj=j
         if(standard.and..not.over(taxinc,wkst(2,jj))) exit
         if(.not.standard.and.rough(taxinc).le.wkst(2,jj)) exit
      enddo

      if(jj.ge.2) then 
         thres=wkst(2,jj-1)
      else
         thres=107650
      endif
      rba4=wkst(3,jj)
      bai5=wkst(4,jj)
c Worksheets 1, 7 and 12, line 3: taxable income times the
c worksheet rate (wkst(5,1), e.g. 6% for head of household), not
c the rate of the bracket that holds taxable income
      if(jj.eq.1.and.wkst(5,1).gt.0) flattax=taxinc*wkst(5,1)/100d0
      excagi=max(0d0,agi-thres)
      x8=min(excagi,50000d0)/50000d0
      if(int(bai5).eq.0) bai5=(flattax-progtax3)
      x9=bai5*x8
      statax=progtax3+rba4+x9
      if(int(extnd(30)).eq.133) write(8,nml)
      return
      end

      double precision function nytable(law,mtab,taxinc)
      implicit double precision(a-h,o-z)
c IT-201-I New York State Tax Table, 1987-2025. See doc/ny-table.md.
      dimension brk(7,3),bps(8)
      integer col(3)
      data col/1,3,2/
      dimension top(4,3),base(4,3),rate(4)
      data top/
     &  8500d0, 11700d0, 13900d0,  80650d0,
     & 17150d0, 23600d0, 27900d0, 161550d0,
     & 12800d0, 17650d0, 20900d0, 107650d0/
      data base/
     &   0d0, 340d0, 484d0,    600d0,
     &   0d0, 686d0, 976.25d0, 1202d0,
     &   0d0, 512d0, 730d0,    901d0/
      data rate/4.00d0, 4.50d0, 5.25d0, 5.50d0/
      if(taxinc.le.0d0) then
         nytable=0d0
         return
      endif
      y=taxinc+1.d-10
      if(y.lt.50d0.and.law.ge.1988) then
         first=13d0
         if(law.le.1995) first=10d0
         if(law.eq.1988) first=25d0
         nytable=0d0
         if(y.ge.first) nytable=1d0
         if(y.ge.25d0.and.law.gt.1988) nytable=2d0
         return
      endif
      xmid=50d0*floor(y/50d0)+25d0
      if(law.lt.2022) then
c Use the printed schedule base (cumulative tax rounded once)
c and round the tax at the midpoint. Bracket order is S, H, J.
         call nybrackets(law,brk,bps)
         xlo=0d0
         total=0d0
         do i=1,7
            hi=brk(i,col(mtab))
            if(xmid.lt.hi) exit
            total=total+(hi-xlo)*bps(i)
            xlo=hi
         enddo
         nytable=anint(total/1d4)+anint((xmid-xlo)*bps(i)/1d4)
         return
      endif
c 2022-25 use the exact $976.25 joint base at $23,600.
      r4=rate(4)
      if(law.le.2022) r4=5.85d0
      xlo=0d0
      do i=1,4
         if(xmid.lt.top(i,mtab)) then
            rt=rate(i)
            if(i.eq.4) rt=r4
            raw=base(i,mtab)+(xmid-xlo)*rt/100d0
            nytable=dble(int(raw+0.5d0+1.d-12))
            return
         endif
         xlo=top(i,mtab)
      enddo
      nytable=0d0
      return
      end


      subroutine nytaxp(agi,y,mri,taxbc)
      implicit double precision(a-h,o-z)
      dimension tab(2,10,3),ws(9,3)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data tab/
     s      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,
     2     21400.d0,   5.9d0 ,  80650.d0, 5.97d0,215400.d0,  6.33d0,
     1   1077550.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1d20,10.9d0,
     h     12800.0d0,   4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,
     &     32200.0d0,   5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,
     &   1616450.0d0,  6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     m     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,
     &     43000.d0,   5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,
     &   2155350.d0,   6.85d0, 5.e6,9.65d0, 25d6,10.3d0, 1d20,10.9d0/
      data ws/
     s 5*0d0,526d0,1646d0,3187d0,64317d0,
     h 5*0d0,742d0,2143d0,47403d0,79905d0,
     j 5*0d0,474d0,1056d0,2736d0,63086d0/
      tb=min(y,tab(1,1,mri))*tab(2,1,mri)/100.d0
      do i=2,9
         ii=i
         rate=tab(2,i,mri)/100.d0
         if(y.gt.tab(1,i,mri)) then 
            tb=tb+(tab(1,i,mri)-tab(1,i-1,mri))*rate
         else
            exit
         endif
      enddo
      if(agi.gt.tab(1,ii-1,mri)+50000) then 
         taxbc=y*tab(2,ii,mri)/100
      else
         topup=max(0d0,(y-tab(1,ii,mri))*tab(2,ii+1,mri)/100.d0)
         tb=tb+topup
         e3=y*tab(2,ii+1,mri)/100d0
         e5=e3-tb
         e7=e5-ws(ii,mri)
         e8=max(0d0,agi-max(107650d0,tab(1,ii,mri)))
         e9=min(1d0,max(0d0,e8)/50000d0)
         e10=e7*e9
         taxbc=tb+ws(ii,mri)+e10
      endif
      return 
      end
      subroutine nymakewks
      dimension tab(2,10,3)
      data tab/
     &      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,
     &     21400.d0,   5.9d0 ,  80650.d0, 5.97d0,215400.d0,  6.33d0,   
     &   1077550.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     &     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,
     &     43000.d0,   5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,   
     &   2155350.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0,
     &     12800.0d0,   4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,
     &     32200.0d0,   5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,
     &   1616450.0d0,  6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0/
          j=1
          i=1
          rated=tab(2,1,i)/100
          save=0
c          write(*,*)1,rated*100,brkd,save
          write(*,1)int(tab(1,1,i)),tab(2,1,i),int(save)

          j=2
          rated=(tab(2,2,i)-tab(2,1,i))/100
          brkd=tab(1,1,i)-0
          save=rated*brkd
c          write(*,*)2,rated*100,brkd,save
          write(*,1)int(tab(1,2,i)),tab(2,2,i),int(save)

c          j=3
c          rated=(tab(2,3,i)-tab(2,2,i))/100
c          brkd=tab(1,2,i)-tab(1,1,i)
c          save=save+rated*brkd
c          write(*,*)3,rated*100,brkd,save
c          write(*,1)int(tab(1,3,i)),tab(2,3,i),int(save)
       do j=3,10
          rated=(tab(2,j,i)-tab(2,j-1,i))/100
          brkd=tab(1,j-1,i)-tab(1,j-2,i)
          save=save+rated*brkd
c          write(*,*)3,rated*100,brkd,save
          write(*,1)int(tab(1,j,i)),tab(2,j,i),int(save),
     & rated*100,brkd
       enddo
1      format(i8,',',f5.2,',',i7,',',f5.2,f8.0)
2      format(e8.1,',',f5.2,',',i7,',')
       stop
       end

      double precision function care216(income)
c IT-216 line 13, NYS limitation table, 2018-2025. The caller
c supplies whole dollars. Each $200 row includes its upper end.
c Store printed thousandths, including the jumps at 55 and 60k.
      implicit none
      double precision income
      integer low(75),high(75)
      data low/
     & 1099,1098,1097,1095,1094,1093,1091,1090,1089,1087,
     & 1086,1085,1083,1082,1081,1079,1078,1077,1075,1074,
     & 1073,1071,1070,1069,1067,1066,1065,1063,1062,1061,
     & 1059,1058,1057,1055,1054,1053,1051,1050,1049,1047,
     & 1046,1045,1043,1042,1041,1039,1038,1037,1035,1034,
     & 1033,1031,1030,1029,1027,1026,1025,1023,1022,1021,
     & 1019,1018,1017,1015,1014,1013,1011,1010,1009,1007,
     & 1006,1005,1003,1002,1001/
      data high/
     & 1162,1150,1137,1125,1112,1099,1088,1075,1062,1050,
     & 1037,1025,1013,1000, 987, 975, 963, 950, 938, 925,
     &  912, 901, 888, 875, 863,
     &  927, 913, 900, 886, 872, 859, 845, 831, 819, 805,
     &  791, 778, 764, 750, 737, 723, 709, 696, 682, 668,
     &  656, 642, 628, 615, 601,
     & 1070,1047,1022, 996, 973, 947, 922, 899, 873, 848,
     &  824, 799, 773, 750, 724, 699, 676, 650, 625, 601,
     &  576, 550, 527, 502, 476/
      if(income.le.25000d0) then
         care216=1.1d0
      elseif(income.le.40000d0) then
         care216=low(1+(int(income)-25001)/200)/1000d0
      elseif(income.le.50000d0) then
         care216=1d0
      elseif(income.le.65000d0) then
         care216=high(1+(int(income)-50001)/200)/1000d0
      elseif(income.le.150000d0) then
         care216=.6d0
      else
         care216=.2d0
      endif
      end

      double precision function pnycdc(agi,limitagi)
c NY Tax Law 606(c)(1-a) from 2018 includes each lower limit.
c Compare cents at the limits and use unrounded AGI on slopes.
      implicit none
      double precision agi,limitagi,share
      if(limitagi.lt.50000d0) then
         pnycdc=1d0+min(15000d0,max(0d0,40000d0-agi))/150000d0
      elseif(limitagi.lt.65000d0) then
         share=1d0-.8d0*(agi-50000d0)/15000d0
         if(limitagi.lt.55000d0) then
            pnycdc=share*1.1682d0
         elseif(limitagi.lt.60000d0) then
            pnycdc=share*1.2733d0
         else
            pnycdc=share*2.322d0
         endif
      elseif(limitagi.lt.150000d0) then
         pnycdc=.6d0
      else
         pnycdc=.2d0
      endif
      return
      end

c 2018 IT-196-I pp. 3-4 (line 16) keep the federal gift rules of
c 2017, with cash up to half of federal AGI. From 2019 New York
c follows the 60% limit.
      double precision function nygift(gift,agi,law)
      implicit none
      double precision gift,agi
      integer law
      nygift=min(gift,agi)
      if(law.eq.2018) nygift=min(gift,.5d0*agi)
      end
