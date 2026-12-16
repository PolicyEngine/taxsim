      subroutine njtax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2020) then
         call njtax77(d,c,statax,law)
      elseif(law.ge.2021) then
         call njtax21(d,c,statax,law)
      endif
      return
      end

      logical function njsepnotax(law,agi)
      implicit double precision(a-h,o-z)
c N.J.S.A. 54A:2-4(c). Separate limits apply through 1993,
c in 1994-98, 1999, 2000 and from 2001, regardless of dependents.
      dimension thres(1993:2001)
      data thres/1500d0,5*3750d0,5000d0,7500d0,10000d0/
c Compare cents to ignore TAXSIM's $.001 dividend adjustment.
      iyear=max(1993,min(law,2001))
      njsepnotax=anint(100d0*agi).le.100d0*thres(iyear)
      return
      end

      subroutine njtax21(d,c,statax,law)
c 2024 rates from https://nj-us.icalculator.com/income-tax-rates/2024.html
      implicit double precision(a-h,o-z)
      parameter(last=2025,las=1)
      integer sep
      logical in,notax,njsepnotax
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

c Property Tax Deduction on Worksheet H on NJ-1040 instructions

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
      penex=0d0
      if(mst.eq.3.or.mst.eq.6) sep=2
      m=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) m=2
      if(law.eq.2021.and.mst.eq.5) m=2

c AGI
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
      agi=d(11)+d(12)+d(14)+max(0.0d0,d17)+d(18)+
     & d(19)+d(23)+d(24)+max(0.0d0,c(6))+
     & max(0.0d0,c(8))+d(20)+d(72)+d(27)+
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
         frac=tablki(penpoa(1,1,ipo),4,agi,d)
         retmax=75000
         if(d(2).eq.2..or.sep.eq.2) retmax=100000/sep
c Worksheet D line 1: the cap up to $100,000, else frac of line 27
         x1=frac*agi
         if(frac.ge.1d0) x1=retmax
c Line 28a: lesser of line 20a and line B (the cap), 54A:6-10(b)(1)
         x2=min(frac*pension,x1)
         x3=x1-x2
         if(agi.lt.150000) then 
            penex=x2
         else
            penex=0
         endif
c other retirement exclusion
         unused=x3
         if(unused.gt.0) then 
            x4567=d(11)+max(0d0,d(17))+max(c(8),0d0)
            
            if(x4567.gt.3000) then 
               retoth=0
            else
c Only income not already excluded; NJ-1040 line 29 is not negative
               retoth=min(x3,max(0d0,agi-penex))
            endif
         else
            retoth=0
         endif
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

      taxic=agi-exemp-edical
      taxic=max(taxic,0d0)
      taxinc=taxic

c Calculate tax assuming property tax will be credit
      call look(tab15(1,1,law,m),taxic,8,n,taxc,1d0,0d0,rt,d)
      taxbc=taxc

c Credits

c  1990+ Homestead Property Tax credit
   
      ptax=d(51)+.18*d(160)
c hack to allow pcred for non-itemizers
      if(d51.gt.0.and.d(51).eq.0) then 
         ptax=d51+.18*d(160)
      endif

c No tax status, still gets refundable credits
      thres=10000*m
      if(sep.eq.2) then
         notax=njsepnotax(law,agi)
      elseif(law.eq.2021) then
c NJ-1040 line 29.
         notax=dnint(100d0*agi)/100d0.le.thres
      else
         notax=agi.le.thres
      endif

c Taxpayers under age 65 and not totally and permanently disabled
      pcred=0
      if(.not.notax) then 
         if(d(51).gt.0.and.agi.lt.40000) then
            pcred = 90.d0/sep
         elseif(d(160).gt.0) then
            pcred = 150.d0/sep
         endif
      else
         pcred=0
      endif

c Property Tax as a deduction
c taxid/taxic taxable income with deduction/credit
      pded =min(15000d0/sep,ptax)
      taxid = max(0.0d0,taxic-pded)
     
      if(notax) then 
         taxbc=0
         taxd=0
      endif
      call look(tab15(1,1,law,m),taxid,8,n,taxd,1d0,0d0,rt,d)
      if(ptax.gt.0) then 
         if((taxc-taxd).ge.50d0/sep) then
            taxinc=taxid
            taxbc=taxd
            pcred=0d0
         else 
            taxinc=taxic
            if(extnd(30).gt.0) pcred = 50d0/sep
            taxbc=taxc
         endif
         if(notax) then
            taxbc=0
            if(int(d(9)+d(10)).eq.0) pcred=0
         endif
      endif
c Child and dependent care credit
      chcr=c(53)*tablki(chcr21,6,taxinc-.001d0,d)

c Child tax credit
      if(law.ge.2022.and.sep.eq.1) then
         ctc=depage5(d)*tablki(child22(1,1,law),6,taxinc,d)
      else
         ctc=0
      endif

c NJEITC Earned Income Credit since 2000
      earncr=.4d0*c(59)
c P.L. 2021, c.130. d(3) preserves separate status after HOH recoding.
c Pub. 596 requires at least $1 earned. Both AGI and earnings
c must be below the limit.
c The continuous phaseout can leave a positive c(188) at the cutoff.
      call eicage(law,d,eicf)
      eiclim=amax(law,0,max(1,int(d(7))))
c Exclude alimony in c(37) from wages and net SE earnings.
      earned=max(0d0,d(11)+d17-.5d0*c(175))
      if(d(3).eq.2.and.numlt(19,d).eq.0) then
         earncr=0d0
      elseif(c(188).gt.0.and.eicf.eq.0.and.max(d(205),d(206)).ge.18
     &   .and.earned.ge.1d0.and.max(c(2),earned).lt.eiclim) then
         earncr=eicmin(law)
      endif

      credit=earncr+ctc+chcr+pcred
      credref=credit
      credno=0
      statax = taxbc-credref
      if(int(extnd(30)).eq.131) write(*,nj31)
      return
      end
