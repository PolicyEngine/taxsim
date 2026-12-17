      subroutine sstax(d,c,jlaw)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      call payroll(d,c,jlaw,.false.)
      end

      subroutine payroll(d,c,jlaw,precise)
c Don't let anything here depend on calculations in income tax calculator
      implicit double precision(a-h,o-z)
      parameter(last=2026)
       namelist/nml/txpo,txph,seo,seh,toto,toth,wage,
     & empo,wgrto,trate,hrate,ssmaxa,himax,strate,shrate
      dimension d(255),c(255),j(4,2)
      dimension wage(2),seg(2),sen(2),seo(2),seh(2),totn(2),
     & empo(2),txpo(2),toto(2),emph(2),toth(2),txph(2),
     & totg(2)
      logical precise
      integer law,jlaw
      common/himaxc /himax(1960:last)
      common/tratec /trate(1960:last)
      common/stratec/strate(1960:last)
      common/hratec /hrate(1960:last)
      common/shratec/shrate(1960:last)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data j/85,17,211,212,86,216,214,215/
      sen=0
      law=min(last,jlaw)
c Use combined wages only when both individual amounts are missing.
c Opposite wages can sum to zero and still have taxable pay.
      if(d(85).eq.0d0.and.d(86).eq.0d0) d(85)=d(11)
c c75=fica,c175=setax,c180=addmtx,c190=tfica
      c( 75) = 0.d0
      c(175) = 0.d0
      c(180) = 0.d0
      c(183) = 0.d0
      c(184) = 0.d0
      c(190) = 0.d0
      emtx   = 0.d0
c preserve d17 (temporarily make it taxpayer se, d216 is spouse)

      d17=d(17)
      d216=d(216)
      d(17)=d17-d(216)

c 3 taxes (txp,emp,se) calculated for 2 funds (o,h) and 2 taxpayers (k).
c plus joint addmtx 

c txp? taxpayer on wages
c emp? employer on wages/wages paid
c se?  taxpayer on self employment income
c *h   health insurance 
c *o   retirement benefit
c k indexes spouses

      do k=1,2
         wage(k)  = max(0.d0,d(j(1,k)))
         seg(k)   = 0.d0
         sen(k)   = 0.d0
         txpo(k)  = 0.d0
         txph(k)  = 0.d0
         empo(k)  = 0.d0 
         emph(k)  = 0.d0
         seo(k)   = 0.d0
         seh(k)   = 0.d0
         totg(k)  = 0.d0
         totn(k)  = 0.d0
         toto(k)  = 0.d0
         toth(k)  = 0.d0
         addmtx   = 0.d0

c seg-income amount on se paychecks,sen-after .9235 haircut
         iext=4
         if(extnd(31).eq.1) then 
            incr=1
         else
            incr=2
         endif
         incr=1
c Schedule SE lines 1a-3 combine every business's profit or loss, so
c a loss in one offsets another's profit before the floor at zero
         do i=2,iext,incr
            seg(k)=seg(k)+d(j(i,k))
         enddo
         seg(k)=max(0.d0,seg(k))
         do i=2,iext,incr
            if(extnd(88).gt.0) then            
               if(i.eq.2.and.k.eq.1.and.d(17).gt.400.or.
     &            i.eq.6.and.k.eq.2.and.d(216).gt.400) cycle
            endif
            if(law.le.1989) then 
              sen(k)=seg(k)
            elseif(law.ge.1990) then
              sen(k)=.9235d0*seg(k)
            endif
         enddo
         totg(k)=seg(k)+wage(k)
         totn(k)=sen(k)+wage(k)
c Schedule SE line 4c: no SE tax if net earnings are under $400
         sent=sen(k)
         if(sent.lt.400.d0) sent=0.d0

c wage tax rate is taxpayer share only
         wgrto= trate(law)- hrate(law)
         serth=shrate(law)
         serto=strate(law)-serth
c The Schedule R pass needs the exact Schedule SE rates. Single
c precision in blkfica can move the deduction across a threshold
c on a sub-cent step. Preserve the regular federal calculation.
         if(precise.and.law.ge.1990) then
            serth=.029d0
            serto=.124d0
            if(law.eq.2011.or.law.eq.2012) serto=.104d0
         endif

c OASDI
c         empo(k)=wgrto*wage(k)
         txpo(k)=wgrto*min(ssmax(jlaw),wage(k))
         empo(k)=txpo(k)
c 2011-2012: the payroll tax holiday cut only the employee's OASDI rate
         if(law.eq.2011.or.law.eq.2012)
     &      empo(k)=.062d0*min(ssmax(jlaw),wage(k))
         headroom=max(0d0,ssmax(jlaw)-wage(k))
         seo(k) =serto*min(max(0d0,sent),headroom)
         toto(k)=empo(k)+txpo(k)+seo(k)

c HINS: before 1994 HI had a wage base (himax): the OASDI base through
c 1990, its own base 1991-93. Wages use it first, for both shares; SE
c earnings are taxed only up to the base less the year's wages
         wagh=min(wage(k),himax(law))
         emph(k)=hrate(law)*wagh
         txph(k)=hrate(law)*wagh
         seh(k) =serth*min(sent,max(0d0,himax(law)-wage(k)))
         toth(k)=emph(k)+txph(k)+seh(k)
c ADDMDX

         if(law.ge.2013) then 
            emtx=emtx+wage(k)+sent
         endif
         c(75) = c(75)+toto(k)+toth(k)
         c(175)= c(175)+seo(k)+seh(k)
         c(190)= c(190)+txpo(k)+txph(k)+seo(k)+seh(k)
      enddo
      addmtx=addmedtax(d,emtx)
c      if(c(190).gt.0d0) c(175)=c(175)+addmtx*c(175)/c(190)
      c(75)=c(75)+addmtx
      c(190)=c(190)+addmtx
      c(180)= addmtx
      c(183)=txpo(1)+txph(1)+seo(1)+seh(1)
      c(184)=txpo(2)+txph(2)+seo(2)+seh(2)
      c(205)=totn(1)
      c(206)=totn(2)
      c(209)=seo(1)+seh(1)
      c(210)=seo(2)+seh(2)
      c(211)=totg(1)
      c(212)=totg(2)
      c(213)=seo(1)+seo(2)+seh(1)+seh(2)
c c(214): 2011-2012 SE deduction, after each spouse's OASDI cap
c (P.L. 111-312 sec. 601(b)(2), extended through 2012)
      if(law.eq.2011.or.law.eq.2012)
     &   c(214)=sum(.596d0*seo+.5d0*seh)
      c(219)=sen(1)
      c(220)=sen(2)
      c(228)=wage(1)+seg(1)
      c(229)=wage(1)+seg(1)
      d(17)=d17
c      write(*,nml)    
       if(.false.) then
         write(*,*)'wage',int(wage)
         write(*,*)'sen ',int(sen)
         write(*,*)'txpo',int(txpo)
         write(*,*)'txph',int(txph)
         write(*,*)'empo',int(empo)
         write(*,*)'emph',int(emph)
         write(*,*)'seo ',int(seo)
         write(*,*)'seh ',int(seh)
         write(*,*)'c175',int(c(175))
         write(*,*)'totg',int(totg)
         write(*,*)'totn',int(totn)
         write(*,*)'toto',int(toto)
         write(*,*)'toth',int(toth)
         write(*,*)'amtx',int(addmtx)
c         write(*,'(26(10f8.0/))') c
      endif
      return
      end

c Form 8959 lines 5 and 9. Separate returns keep d(3)=2 even
c when dependents cause d(2) to be recoded to head of household.
      double precision function addmedtax(d,earnings)
      implicit double precision (a-h,o-z)
      dimension d(255)
      thres=200000.d0
      if(d(2).eq.2) thres=250000.d0
      if(d(3).eq.2) thres=125000.d0
      addmedtax=.009*max(0.d0,earnings-thres)
      end
