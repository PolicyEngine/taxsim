
      subroutine tcalc2(d,lawyr,paid)
      implicit double precision(a-h,o-z)
      common/calc/st(25)
      dimension d(255),clean(255)
      common/newshr/c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/ssa/ficavars(31)
      common/nrecc/nrec
      integer, save :: lastwarn=-1
c A one-cent wage bump magnifies tax differences by 10,000.
      double precision, parameter :: warntol=1.d-8
      logical fixed,settled,schr,meschedr
      d(50)=0.
      lawst = lawyr + int(extnd(79))
c100   format(17(10f8.2/)/18(10f8.2/)////)
      fixed=extnd(91).gt.0.d0
c Keep the same side of a two-pass cycle as the original three passes.
      iters=21
      if(fixed) iters=int(extnd(91))
      settled=.false.
c The CSV driver adds .001 to dividends. Run the Maine Schedule R
c worksheet with the original amount so the increment cannot cross
c a credit or AMT threshold. Use the same income for the Maine
c cap. Then restore federal results with the ordinary inputs.
      schr=meschedr(d,lawst)
      do 10 i=1,iters
        if(d(100).le.-1) write(*,*) "iteration",i,int(d(50))
        if(schr) then
           clean=d
           clean(12)=d(12)-.001d0
c The CSV treats dividends as qualified, including mtr=12.
c When option 49 omits dividends, omit their qualified part too.
           clean(176)=clean(12)
           if(int(extnd(49)).eq.12) clean(176)=0d0
           call fedpass(clean,lawyr,.true.)
        else
           call nlaw(d,lawyr)
        endif
        c(74) = 0.
        do 20 ii=1,25
        st(ii) = 0.
20      continue
        if(d(6).ne.0) then
          call statax(d,lawst,c)
          if(schr) then
             sttax=c(74)
             eldallow=c(227)
             call nlaw(d,lawyr)
             c(74)=sttax
             c(227)=eldallow
          endif
c Sales tax is a deduction if greater than state income tax
          if(iters.gt.1) then 
             c(208)=saletx(d,lawst)
c Schedule A line 5a: separate rebate payments (Georgia's surplus
c refunds, Minnesota's direct rebate, Alabama's 2023 rebate and the
c rest in doc/salt-rebates.md) reduce net tax c(74), not income tax
c paid. Oregon's st(14) is the current OR-40 kicker credit
c (ORS 291.349(5)(e)-(f)), which does reduce the year's tax.
             d(50)=c(74)
             if(int(abs(d(6))).ne.38) d(50)=d(50)+max(0d0,st(14))
             if(c(208).gt.d(50)) then
                d(50)=c(208)
             else
                c(208)=0d0
             endif
          endif
        endif
c Federal tax uses the preceding pass's state deduction. Require an
c exact repeat to exit early, since even small changes can affect
c rate rounding. At the limit, allow for floating-point roundoff.
        if(.not.fixed.and.i.gt.1) then
          change=max(abs(c(1)-prevfed),abs(c(74)-prevstate),
     &               abs(d(50)-prevded))
          settled=change.eq.0.d0.or.(i.eq.iters.and.change.lt.warntol)
        endif
        if(d(100).eq.-2.and.(i.eq.iters.or.settled)) then
          write(90,*) ' data and c after iter i=',i
          write(90,1)(d(j),j=1,210),(c(j),j=1,180)
          write(90,'(12f10.2)') st
        endif
        if(settled) exit
        prevfed=c(1)
        prevstate=c(74)
        prevded=d(50)
10    continue
c Both candidates and the marginal rate runs share a record number.
      if(.not.fixed.and..not.settled.and.nrec.ne.lastwarn) then
        write(0,100) iters,nrec,d(100),lawyr,int(d(6))
100     format('TAXSIM warning: no convergence after ',i0,
     &         ' passes for record ',i0,' taxsimid=',f0.0,
     &         ' year=',i0,' state=',i0)
        lastwarn=nrec
      endif
c11    continue
c Schedule A excludes prior-year refunds from the current state
c tax deduction. Apply these payments only after the SALT iteration.
      if(paid.gt.0d0) then
         st(14)=st(14)+paid
         c(74)=c(74)-paid
      endif
      do 112 i=1,31
        ficavars(i)=0.
112   continue
      call sstax(d,c,lawyr)
      if(d(100).le.-3)write(*,1)(d(i),i=1,210),(c(i),i=
     & 1,180)
1     format(21(10f10.2/)///18(10f10.2/)///)
      return
      end
