
      subroutine tcalc2(d,lawyr,paid)
      implicit double precision(a-h,o-z)
      common/calc/st(25)
      dimension d(255)
      common/newshr/c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/ssa/ficavars(31)
      d(50)=0.
      sales=0d0
      lawst = lawyr + int(extnd(79))
c100   format(17(10f8.2/)/18(10f8.2/)////)
      iters=3
      if(extnd(91).gt.0.d0) iters=int(extnd(91))
      do 10 i=1,iters
        if(d(100).le.-1) write(*,*) "iteration",i,int(d(50))
        call nlaw(d,lawyr)
c Schedule A line 5 can be either sales or income tax. Pass the
c election that supplied d(50) to the state with this return.
        c(208)=sales
        c(74) = 0.
        do 20 ii=1,25
        st(ii) = 0.
20      continue
        if(d(6).ne.0) then
          call statax(d,lawst,c)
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
             sales=c(208)
          endif
        endif
        if(d(100).eq.-2.and.i.eq.iters) then 
          write(90,*) ' data and c after iter i=',i
          write(90,1)(d(j),j=1,210),(c(j),j=1,180)
          write(90,'(12f10.2)') st
        endif
10    continue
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
