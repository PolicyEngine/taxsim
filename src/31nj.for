      subroutine njtax77(d,c,statax,law)
c 2024 rates from https://nj-us.icalculator.com/income-tax-rates/2024.html
c 2025 guessed at retmaxa
      implicit double precision(a-h,o-z)
      parameter(last=2026,las=2)
      integer sep
      logical in,notax,elig,eic253
      dimension d(255),c(255)
      dimension penex99(7,1999:2003),penex17(7,2017:2020)
      dimension penpoa(2,4,2)
      dimension taxnoa(1993:2001)
      dimension tab7790(2,3),tab91(2,6,2),tab9103(2,6,2)
      dimension rate(6,2,1993:1996)
      dimension tab04(2,7,2),tab09(2,9,2)
      dimension tab15(2,8,2015:last,2)
      dimension tabown(2,3),tabrnt(2,3)
      dimension child22(2,6,2022:last)
      dimension pcred98(1998:2008),propmin(1996:last)
      dimension procen(1996:last)
      dimension dedmin(1996:last)
      dimension chcr18(2,6),chcr21(2,6)
      dimension eicrt(2000:last)
      dimension eicmin(2007:last)
c if so, enter $ in NJ1040 instructions
c 2026 values in njtax77 repeat 2025; njtax21 computes 2021+
      data eicmin/13*0,215d0,601d0,224d0,240d0,253d0,260d0,260d0/ 
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/
     &hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,
     &fedtax,rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      dimension retmaxa(1977:last)
      data retmaxa/23*5000d0,6250d0,7500d0,8750d0,
     3 14*10000d0,20000d0,30000d0,40000d0,5*50000d0,
     4 las*50000d0/
      data penex99/
     9  7500d0, 10000d0, 5000d0,2* 7500d0, 5000d0, 7500d0,
     &  9375d0, 12500d0, 6250d0,2* 9375d0, 6250d0, 9375d0,
     1 11250d0, 15000d0, 7500d0,2*11250d0, 7500d0,11250d0,
     2 13125d0, 17500d0, 8750d0,2*13125d0, 8750d0,13125d0,
     3 15000d0, 20000d0,10000d0,2*15000d0,10000d0,15000d0/
      data penex17/
     7 30000d0, 40000d0,20000d0,2*30000d0,20000d0,30000d0,
     8 45000d0, 60000d0,30000d0,2*45000d0,30000d0,45000d0,
     9 60000d0, 80000d0,40000d0,2*60000d0,40000d0,60000d0,
     & 75000d0,100000d0,50000d0,2*75000d0,50000d0,75000d0/  
      
      data tabown/
     & 20000d0,3250d0,50000d0,2600d0,1.d20,1857d0/
      data tabrnt/
     & 20000d0,1750d0,50000d0,1400d0,1.d20,1000d0/
     
      data penpoa/
     s 100.d3,1.d0,125.d3,.375d0,150.d3,.1875d0,1d20,0.d0,
     m 100.d3,1.d0,125.d3,.500d0,150.d3,.2500d0,1d20,0.d0/

      data taxnoa/3000d0,5*7500d0,3*10000d0/
 
      data tab7790/20000.d0,2.0d0,50000.d0,2.5d0,1.e20, .0d0/

      data tab91/
     s   20000.d0,  2.0d0,   35000.d0, 2.5d0, 40000.d0,  5.0d0,
     &   75000.d0,  6.5d0,      1.e20, 7.0d0,     1d20,  7.0d0,
     &   20000.0d0, 2.0d0,  50000.0d0, 2.5d0, 70000.0d0, 3.5d0,
     &   80000.0d0, 5.0d0, 150000.0d0, 6.5d0,     1.e20, 7.0d0/

      data rate/
     3 2.0d0, 2.500d0, 5.000d0, 6.500d0, 7.000d0, 0.00d0,
     m 2.0d0, 2.500d0, 3.500d0, 5.000d0, 6.500d0, 7.00d0,
     4 1.9d0, 2.375d0, 4.750d0, 6.175d0, 6.650d0, 0.00d0,
     m 1.9d0, 2.375d0, 3.325d0, 4.750d0, 6.175d0, 6.65d0,
     5 1.7d0, 2.125d0, 4.250d0, 6.013d0, 6.580d0, 0.00d0,
     m 1.7d0, 2.125d0, 2.975d0, 4.250d0, 6.013d0, 6.58d0,
     6 1.4d0, 1.750d0, 3.500d0, 5.525d0, 6.370d0, 0.00d0,
     m 1.4d0, 1.750d0, 2.450d0, 3.500d0, 5.525d0, 6.37d0/

      data tab04/
     &   20000.0d0, 1.4d0  ,  35000.0d0,  1.75d0, 40000.0d0, 3.5d0,
     &   75000.0d0, 5.525d0,  500000.0d0, 6.37d0, 1.e20,     8.97d0,
     &   1d21,0d0,
     &   20000.0d0, 1.4d0  ,  50000.0d0 , 1.75d0 , 70000.0d0, 2.45d0,
     &   80000.0d0, 3.5d0  , 150000.0d0 , 5.525d0,500000.0d0, 6.37d0,
     &       1.e20, 8.97d0/
      data tab09/
     &   20000.0d0, 1.4d0  ,  35000.0d0 , 1.75d0 , 40000.0d0, 3.5d0,
     &   75000.0d0, 5.525d0, 400000.0d0 , 6.37d0 ,500000.0d0, 8.0d0,
     & 1000000.0d0,10.25d0 ,       1.e20,10.75d0 ,2*1d20,
     &   20000.0d0, 1.4d0  ,  50000.0d0 , 1.75d0 , 70000.0d0, 2.45d0,
     &   80000.0d0, 3.5d0  , 150000.0d0 , 5.525d0,400000.0d0, 6.37d0,
     &  500000.0d0, 8.0d0  ,1000000.0d0 ,10.25d0 ,     1.e20,10.75d0/

       data tab15/
c Single
     5  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     5 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,    1d20, 0.000,
     6  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     6 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,    1d20, 0.000,
     7  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     7 500000., 6.37,   1.d20, 8.97,    1d20, 0.00,    1d20, 0.d00,
     8  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     8 500000., 6.37,   1.d20, 8.97,   1.d20, 1d20,    1d20, 0.000,
     9  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     9 500000., 6.37,5000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
     &  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     & 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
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
     6  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     6 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
c Joint
     5  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     5 150000., 5.525, 500000., 6.37,   1.d20, 8.97,    1d20, 0.00,
     6  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     6 150000., 5.525, 500000., 6.37,   1.d20, 8.97,    1d20, 0.d0,
     7  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     7 150000., 5.525, 500000., 6.37,   1.e20, 8.97,    1d20, 0.00,
     8  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     8 150000., 5.525, 500000., 6.37,   1.d20, 8.97,    1d20, 0.00,
     9  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     9 150000., 5.525, 500000., 6.37,5000000., 8.97,   1.d20,10.75,
     &  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     & 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     1  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     1 150000., 5.250, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     2  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     2 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     3  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     3 150000., 5.530, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     4  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     4 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     5  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     5 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     6  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     6 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75/

      data pcred98/35d0,40d0,60d0,3*100d0,   5*150d0/
      data propmin/25.d0, 37.5d0, 27*50.d0,las*50.d0/
      data procen/  .5d0,  .75d0, 27* 1.d0,las* 1.d0/
c Property Tax Deduction on Worksheet H on NJ-1040 instructions
      data dedmin/
     & 2500.d0,5625.d0,20*10000.d0,7*15000.d0,las*15000.d0/

      data chcr18/ 20000.d0,.5d0, 30000.d0,.4d0,40000.d0,.3d0,
     &             50000.d0,.2d0, 60000.d0,.1d0,1.d20,   .0d0/
      data chcr21/ 30000.d0,.5d0, 60000.d0,.4d0,90000.d0,.3d0,
     &            120000.d0,.2d0,150000.d0,.1d0,1.d20,   .0d0/
      data child22/30000.d0,500.d0,40000.d0,400.d0,50000.d0,300.d0,
     &             60000.d0,200.d0,80000.d0,100.d0,1.d20,0.d0,
     &             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     &             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
     4             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     4             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
     5             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     5             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
     6             30000.d0,1000.d0,40000.d0,800.d0,50000.d0,600.d0,
     6             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0/
c NJEITC on form NJ-1040
      data eicrt/.1d0,.15d0,.175d0,5*.2d0,.225d0,.25d0,5*.2d0,.3d0,
     & 2*.35d0,.37d0,.39d0,5*.4d0, las*.4d0/
      sep=1
      child=0d0
      refno=0d0
      chcrref=0d0
      chcrnref=0d0
      mst=int(d(2))
      retoth=0d0
      penex=0d0
      if(mst.eq.3.or.mst.eq.6) sep=2
      m=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) m=2
      rescr=0d0
c rate and breakpoint modifications
      if(in(law,1977,1982)) then 
        tab7790(2,3)=2.5d0
      elseif(in(law,1983,1990)) then 
         tab7790(2,3)=2.5    
      elseif(in(law,1991,2003)) then 
         do mm=1,2
            do i=1,6
               tab9103(1,i,mm)=tab91(1,i,mm)
               tab9103(2,i,mm)=rate(i,mm,itwn(law,1993,1996))
            enddo
         enddo
      endif
c AGI
      d17=d(17)+d(211)+d(214)+d(212)+d(215)
      agi=d(11)+d(12)+d(14)+max(0.0d0,d17)+d(18)+
     & d(19)+d(23)+d(24)+max(0.0d0,c(6))+
     & max(0.0d0,c(8))+d(20)+d(72)+d(27)+
     & max(0.0d0,d(21))
       ti=agi

c Pension Exclusion
      penmax=0d0
      if(law.le.2003)       penmax=penex99(mst,max(law,1999))
      if(agi.lt.150000d0) then 
         if(in(law,2004,2016)) penmax=penex99(mst,2003)
         if(in(law,2017,last)) penmax=penex17(mst,min(law,2020))
      endif
      frac=tablki(penpoa(1,1,int(d(7))),4,agi,d)

c Retirement Income Exclusion
c A fraction is excluded, up to a maximum
      penmax=penmax*frac
      if(max(d(205),d(206)).ge.62d0) then
         pension=d(20)+d(72)
         if(frac.lt.1) then
            penmax=frac*pension
            othmax=frac*(c(2)-c(79))
         else
            if(d(7).eq.2) then
               penmax=100000
               othmax=100000
            else
               penmax=75000
               othmax=75000
            endif
         endif
         penex=min(penmax,pension)
         unused=max(0d0,othmax-penex)
         earned=d(11)
         do i=211,215
            earned=d(i)+earned
         enddo
         agip=max(0d0,agi)
         if(earned.le.3000d0) then 
           retoth=min(unused,agip)
         endif
      endif
c Special Exclusion for those never eligible for SS Bens
c We guess that if no SS by age 72, they are not eligible.
      spcexc=0d0
c      retspec=0d0
c      if(law.ge.2005.and.d(91).le.0d0) then
c         if(d(205).ge.72d0) retspec=3000d0
c         if(d(206).ge.72d0) retspec=retspec+3000d0
c         if(c(79).le.0d0) then
c            eli = 0.d0
c            if(mst.eq.2) then
c               if(d(206).ge.72) eli = 1.d0
c            else
c               if(d(205).ge.72) eli = 1.d0
c            endif
c            spcexc = eli * 6000.d0
c            if(mst.eq.1) spcexc = eli * 3000.d0
c         endif
c      endif
      agi=agi-penex-spcexc-retoth
      agip=max(0d0,agi) 

c Exemptions
      exemp=1000d0*(d(7)+d(8)+d(9)+d(10))
      if(law.ge.1991) exemp=exemp+d(8)*500d0

c Itemized deductions
      edical=d(47)+d(48)+d(49)
      edical=max(0d0,edical-.02*agip)

c Taxable Income with no property tax deduction

      taxic=agi-exemp-edical
      taxic=max(taxic,0d0)
      taxinc=taxic

c No tax status, still gets refundable credits
      notax=.false.
      if(law.ge.1993) then
        thres=taxnoa(min(law,2001))
        if(law.eq.2000) thres=thres*m*.75d0
        if(law.ge.2001) thres=thres*m
        if(agi.le.thres/sep) then
           statax=0d0
           notax=.true.
        endif
      endif

c Old property/renter deduction or credit
      pded=0d0
      rded=0d0
      pcred=0d0
      if(in(law,1985,1989)) then 
         if(agi.gt.3000d0/sep) then
            if(d(51).gt.0) then
               floor=tablki(tabown,3,taxic,d)/sep
               pded=max(floor,d(51))
            else
               floor=tablki(tabrnt,3,taxic,d)/sep
               pded=max(floor,.18*d(160))
            endif
            excess=max(0d0,pded+rded-taxic) 
            pcred=.02*excess
         endif   
      elseif(law.le.1989) then
         if(d(51).gt.0d0) then 
            pcred=65d0
         else
            pcred=35d0
         endif
      endif

c Calculate tax assuming property tax will be credit
      if(law.le.1990) then
        call look(tab7790,taxic,3,n,statax,1d0,0d0,rt,d)
      endif
      if(in(law,1991,2003)) then
         call look(tab9103(1,1,m),taxic,6,n,statax,1d0,0d0,rt,d)
      elseif(in(law,2004,2008).or.in(law,2010,2014)) then
         call look(tab04(1,1,m),taxic,7,n,statax,1d0,0d0,rt,d)
      elseif(law.eq.2009) then
         call look(tab09(1,1,m),taxic,9,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2015) then
         call look(tab15(1,1,law,m),taxic,8,n,statax,1d0,0d0,rt,d)
      endif
      if(notax) then
         statax=0
         taxic=0
      endif
      taxbc=statax
       

c Credits

c  1990+ Homestead Property Tax credit
   
      ptax=d(51)+.18*d(160)
      
      elig=in(law,1990,2003).or.(in(law,2004,2008).and.d(160).gt.0d0) 
      if(elig) then
         if(d(9)+d(10).gt.0) then
            xcess = max(0.0d0,ptax - .05 * agi)
            if(d(51).gt.0) then
               if(agi.le.35000) then
                  pcred = twn(xcess,150d0,500d0)/sep
                  if(law.ge.2001) pcred=twn(xcess,150d0,775d0)/sep
               else if(agi.gt.35000.and.agi.le.70000.) then
                  if(m.eq.2) then
                     pcred = twn(xcess,150d0,500d0)/sep
                     if(law.ge.2001)pcred=twn(xcess,150d0,775d0)/sep
                  else
                     pcred = 150.d0/sep
                  endif
               else if(agi.gt.70000.and.agi.le.100000.) then
                  pcred = 100.d0/sep
               endif
            else if(d(160).gt.0.d0) then
               if(agi.le.35000.d0) then
                  pcred = twn(xcess,65d0,500d0)/sep
                  if(law.ge.2001) pcred=twn(xcess,100d0,775.0d0)/sep
               else if(agi.gt.35000.and.agi.le.70000.) then
                  if(m.eq.2) then
                     pcred = twn(xcess,65d0,500d0)/sep
                     if(law.ge.2001) pcred = 100.d0/sep
                  else
                     pcred = 65./sep
                     if(law.ge.2001) pcred = 100.d0/sep
                  endif
               else if(agi.gt.70000.and.agi.le.100000.) then
                 pcred=pcred98(law)/sep
               endif
            endif
         else if(d(9)+d(10).lt.1.) then

c Taxpayers under age 65 and not totally and permanently disabled
            if(d(51).gt.0.and.agi.lt.40000) pcred = 90.d0/sep
            if(d(160).gt.0) then
               if(law.le.1998.and.agi.lt.40000)  pcred = 30.d0/sep
               if(law.eq.1999.and.agi.lt.100000) pcred = 40.d0/sep
               if(law.eq.2000.and.agi.lt.100000) pcred = 60.d0/sep
               if(in(law,2001,2003).and.agi.lt.1.d5) pcred=1.d2/sep
               if(law.ge.2004) pcred = 150.d0/sep
            endif
         endif
      endif

c Property Tax as a credit
c taxid/taxic taxable income with deduction/credit
      if(law.ge.1996.and.ptax.gt.2) then
         pded =min(dedmin(law)/sep,procen(law)*ptax)
         taxid = max(0.0d0,taxic-pded)
         if(in(law,1996,2003)) then 
            call look(tab91(1,1,m),taxid,6,n,taxd,1d0,0d0,rt,d)
         elseif(in(law,2004,2008).or.in(law,2010,2014)) then
            call look(tab04(1,1,m),taxid,7,n,taxd,1d0,0d0,rt,d)
         elseif(law.eq.2009) then
            call look(tab09(1,1,m),taxid,9,n,taxd,1d0,0d0,rt,d)
         elseif(law.ge.2015) then
            call look(tab15(1,1,law,m),taxid,8,n,taxd,1d0,0d0,rt,d)
         endif
c        if(agi.gt.d(7)*10000d0) then
           if((statax-taxd).ge.propmin(law)/sep) then
              taxinc=taxid
              taxbc=taxd
              pcred=0d0
           else 
              taxinc=taxic
              pcred = propmin(law)/sep
              taxbc=statax
           endif
        endif
        if(ptax.gt.0.and.(d(205).ge.65.or.d(206).ge.65)) then
c           pcred = propmin(law)/sep
        endif
c      endif

c Child and dependent care credit
      chcrnref=0.d0
      chcrref=0.d0
      if(in(law,2018,2020)) then
         chcrnref=c(53)*tablki(chcr18,6,taxinc,d)
      elseif(law.ge.2021) then
         chcrref=c(53)*tablki(chcr21,6,taxinc-.001d0,d)
      endif
      chcr=chcrref+chcrnref
      credit=rescr+pcred
      if(law.le.2021) credit=credit+chcrnref
c Skip to here for no tax status
1000  continue

c Child tax credit
      ctc=0.d0
      if(law.ge.2022) then
         ctc=d(210)*tablki(child22(1,1,law),6,taxinc,d)
      endif
      statax=statax-rescr-pcred

c NJEITC Earned Income Credit since 2000
      earncr=0d0
      if(agi.le.20000.and.d(8).gt.0.and.in(law,2000,2006))then
         earncr = eicrt(law)*c(59)
      elseif(law.ge.2007) then 
         earncr = eicrt(law)*c(59)
         if(law.ge.2024) earncr=eicrt(law)*c(188)
         call eicage(law,d,eicf)
         if(c(188).gt.0.and.eicf.le.0) then
            eicp=0
            eics=0
            if(int(d(105)).eq.0.and.mst.ne.4) then
               if(d(85).gt.0.and.d(205).ge.18) then
                  eicp=max(eicmin(law),d(85)*eicrt(law))
               endif
               if(d(86).gt.0.and.d(206).ge.18) then
                  eics=max(eicmin(law),d(86)*eicrt(law))
               endif
            endif
            earnmin=min(eicmin(law),eicp)+min(eicmin(law),eics)
            earnmin=min(earnmin,eicmin(law))
            earncr=max(earnmin,earncr)
         endif
      endif
      statax = statax - earncr-ctc
      if(law.ge.2021) statax=statax-chcrref
      chcr=chcrref+chcrnref

      refno=chcrnref+pcred
      ref=earncr+chcrref+ctc
      if(law.le.1984) then
        credit=min(refno,taxbc)+ref
      else
        credit=refno+ref
      endif
      if(notax) then 
         statax=min(taxbc-ref-pcred,0.d0)
      else
         statax=taxbc-credit
      endif
      return
      end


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
      subroutine njtax21(d,c,statax,law)
c 2024 rates from https://nj-us.icalculator.com/income-tax-rates/2024.html
      implicit double precision(a-h,o-z)
      parameter(last=2026,las=2)
      integer sep
      logical in,notax
      dimension d(255),c(255)
      dimension penpoa(2,4,2),penex17(7)
      dimension tab15(2,8,2021:last,2)
      dimension child22(2,6,2022:last)
      dimension chcr21(2,6)
      dimension eicmin(2021:last)
c if so, enter $ in NJ1040 instructions
c 2026: the NJ-1040 line 58 amount for filers who meet every federal
c EIC test but age is 40% of the federal maximum credit with no child
c (2025: "enter $260" = .4 x $649); the 2026 federal maximum is $664
c (Rev. Proc. 2025-32 sec. 3.06), so .4 x $664 = $265.60, rounded $266
      data eicmin/601d0,224d0,240d0,253d0,260d0,266d0/ 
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
      
      data penpoa/
     s 100.d3,1.d0,125.d3,.375d0,150.d3,.1875d0,1d20,0.d0,
     m 100.d3,1.d0,125.d3,.500d0,150.d3,.2500d0,1d20,0.d0/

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
     6  20000., 1.40,  35000., 1.75,  40000., 3.50,  75000., 5.525,
     6 500000., 6.37,1000000., 8.97,   1.d20,10.75,    1d20, 0.d00,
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
     5 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75,
     6  20000., 1.400,  50000., 1.75,  70000., 2.45,  80000., 3.50,
     6 150000., 5.525, 500000., 6.37,1000000., 8.97,   1.d20,10.75/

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
     5             60000.d0,400.d0,80000.d0,200.d0,1.d20,0.d0,
c 2026-2028: N.J.S.54A:4-17.1 as amended by P.L.2026, c.26: "In
c taxable years 2026, 2027, and 2028 ... $30,000 or under $1,250 over
c $30,000 but not over $40,000 $1,000 over $40,000 but not over $50,000
c $750 over $50,000 but not over $60,000 $500 over $60,000 but not over
c $80,000 $250"
     6             30000.d0,1250.d0,40000.d0,1000.d0,50000.d0,750.d0,
     6             60000.d0,500.d0,80000.d0,250.d0,1.d20,0.d0/
c NJEITC on form NJ-1040
      sep=1
      child=0d0
      refno=0d0
      chcrref=0d0
      chcrnref=0d0
      mst=int(d(2))
      retoth=0d0
      penex=0d0
      if(mst.eq.3.or.mst.eq.6) sep=2
      m=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) m=2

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
         frac=tablki(penpoa(1,1,int(d(7))),4,agi,d)
         retmax=75000
         if(d(2).eq.2..or.sep.eq.2) retmax=100000/sep
         x1=frac*agi
c         x1=retmax
         x2=frac*pension
         x3=x1-x2
         if(agi.lt.150000) then 
            penex=frac*pension
         else
            penex=0
         endif
c         write(*,*)'d1',sngl(frac),int(x1),int(x2),int(x3)
c other retirement exclusion
         unused=x3
         if(unused.gt.0) then 
            x4567=d(11)+max(0d0,d(17))+max(c(8),0d0)
            
c          write(*,*)'d2',int(x4567)
            if(x4567.gt.3000) then 
               retoth=0
            else
               retoth=x3
            endif
         else
            retoth=0
         endif
      endif
      agi=agi-penex-retoth
      agip=max(0d0,agi) 
c      write(*,*)'d3',int(agi),int(penex),int(retoth)
c Exemptions
      exemp=1000d0*(d(7)+d(8)+d(9)+d(10))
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
      if(agi.le.thres/sep) then
         notax=.true.
      else
         notax=.false.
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
      if(law.ge.2022) then
         ctc=d(210)*tablki(child22(1,1,law),6,taxinc,d)
      else
         ctc=0
      endif

c NJEITC Earned Income Credit since 2000
      if(law.le.2023) then 
         earncr=.4d0*c(59)
      elseif(law.ge.2024) then 
         earncr=.4d0*c(188)
      endif
      call eicage(law,d,eicf)
      if(c(188).gt.0.and.eicf.le.0) then
         eicp=0
         eics=0
         if(int(d(105)).eq.0.and.mst.ne.4) then
            if(c(205).gt.0.and.d(205).ge.18) then
               eicp=max(eicmin(law),c(205)*.4d0)
            endif
            if(c(206).gt.0.and.d(206).ge.18) then
               eics=max(eicmin(law),c(206)*.4d0)             
            endif
         endif
         earnmin=min(eicmin(law),eicp)+min(eicmin(law),eics)
         earnmin=min(earnmin,eicmin(law))
         earncr=max(earnmin,earncr)
      endif

      credit=earncr+ctc+chcr+pcred
      credref=credit
      credno=0
      statax = taxbc-credref
      if(int(extnd(30)).eq.131) write(*,nj31)
      return
      end
