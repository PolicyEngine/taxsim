     
      subroutine artax(d,c,statax,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c .true.   forage65 special credit
c .false.  for deduction
      if(law.le.2020) then
         call artax77(d,c,statcrd,law,.true.)
         call artax77(d,c,statax,law,.false.)
         if(statcrd.lt.statax) then
            call artax77(d,c,statcrd,law,.true.)
         endif
      elseif(law.ge.2021) then
       if(extnd(30).eq.104) write(*,*)'spec65 false'
         call artax21(d,c,statax,law,.false.) 
       if(extnd(30).eq.104) write(*,*)'spec65 true'
         call artax21(d,c,statcrd,law,.true.)
         if(statax.lt.statcrd) then
            call artax21(d,c,statax,law,.false.)
         else 
            call artax21(d,c,statax,law,.true.)
         endif
      endif
      return
      end
      subroutine testar
      implicit double precision(a-h,o-z)
      dimension d(255)
      do i=1,2
         do j=0,2
            d(7)=i
            d(8)=j
            do k=15000,30000,5000
               agi=k
               call taxlow(agi,d,2024,tax)
            enddo
         enddo
      enddo
      stop
      end
      subroutine taxlow(agi,d,law,tlitt)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255)
      dimension tab(4,3,2,2021:last)

c Low Income Tax Tables
c "TO"/end-TO/TAXIS/endTAXIS,
c hoh and joint with 0|1 dep is the same.
c tab(start/end/stax/ftax,sngl/hoh/hoh+/jnt/jnt+,01deps/2+deps,year)
c jnt returns have same values for 0 and 1 deps
c should replace start with 2nd value.
      data tab/
     1 13054,15700,27,209, 18560,22600,62,438, 22125,26000, 86,746,
     j 22015,26100,70,486, 22015,26100,70,486, 26496,32200,100,945,
     2 13446,16000,26,201, 19117,23200,62,448, 22789,26600, 86,557,
     j 22675,26700,71,487, 22675,26700,71,487, 22291,33100,102,769,
     3 13849,16500,27,209, 19691,23900,64,458, 23472,27400, 89,574,
     j 23356,27500,72,499, 23356,27500,72,499, 28110,24100,105,775,
     4 14265,17000,27,216, 20282,24600,65,469, 24176,28200, 92,588,
     j 24057,28201,75,511, 24057,28201,75,511, 28935,35100,108,765,
     5 14701,17500,33,222, 20820,25300,67,481, 24818,29000, 94,603,
     j 24695,29000,77,524, 24695,29000,77,524, 29722,36100,111,790,
c 2026: DFA low income tables not yet published; 2025 carried
     6 14701,17500,33,222, 20820,25300,67,481, 24818,29000, 94,603,
     j 24695,29000,77,524, 24695,29000,77,524, 29722,36100,111,790/
      namelist/ar04/agi,idep,start,finish,stax,ftax,yrange,exc,rate
     & ,tlitt,bias
      bias=0
      exc=0
      rate=0
      itx=max(d(7),1d0)
      if(d(8).lt.1) then 
        idep=1
      elseif(d(8).lt.2) then 
        idep=2
      else
        idep=3
      endif
      start=tab(1,idep,itx,law)
      finish  =tab(2,idep,itx,law)
      stax =tab(3,idep,itx,law)
      ftax =tab(4,idep,itx,law)
      yrange=finish-start

      if((int(extnd(88))).eq.0) then
          tlitt=agi*(ftax/finish)
      else
         if(agi.lt.start) then 
            tlitt=0d0
         elseif(agi.gt.finish) then 
            tlitt=1d20
         else
           exc=agi-start
           rate=(ftax-stax)/yrange
           bias=.5*rate*100d0
           tlitt=stax+rate*exc+bias
         endif
         if(law.eq.2025.and.int(d(2)).eq.1) then
            if(agi.le.14701d0) then 
               tlitt=29
            endif
         endif
      endif
      if(int(extnd(30)).eq.104) write(*,ar04)
      return

      end

c      subroutine arlook(table,taxinc,m,n,statax,law,rt,d)
c      implicit double precision(a-h,o-z)
c      parameter(last=2024)
c      dimension table(2,m),tabtop(3,2021:last),d(255)
c      data tabtop/84500d0,5.9d0,687.5d0,  87001d0,4.7d0,627.2d0, 
c     &            89601d0,4.7d0,583.7d0,  92301d0,4.9d0,397.4d0/  
c      
c      if(taxinc.lt.tabtop(1,law)) then
c         call look(table,taxinc,m,n,statax,1d0,0d0,rt,d)
c      else
c         rt=tabtop(2,law)/100d0
c         exc=taxinc-tabtop(1,law)
c         offset=.01d0*exc
c         statax=rt*taxinc-max(0d0,offset)
c     & int(exc),int(offset),int(statax)
c      endif
c      return
c      end

      double precision function atcqif(taxinc,law)
c Additional Tax Credit for Qualified Indiviuals (Timely filing)
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      dimension atca(2,2022:last)
      data atca/
c 2026: not yet published; 2025 carried
     2 24300d0,60d0, 25000d0,60d0, 25800d0,60d0, 26900,60, 26900,60/
      excess=0d0
      if(law.ge.2022) then
         excess=max(0d0,taxinc-atca(1,law))
         atcqif=max(0d0,atca(2,law)-(5d0/100d0)*excess)
      else
         atcqif=0d0
      endif
      return
      end

      subroutine artax21(d,c,statax,law,spec65)
c lowa is wrong - why defined for 2022+ but not used
c https://www.arkansasonline.com/news/2021/jun/22/arkansas-individual-income-tax-rates-explained/
      implicit double precision(a-h,o-z)
      parameter(last=2026)
      logical spec65,in
      dimension d(255),c(255)
      dimension stda(2021:last)
      dimension icrda(4,2,2022:2023)
      dimension pcra(2021:last)
      dimension tab21(3,12),tab22(3,52),tab23(3,50),
     &          tab24(3,37),tab25(3,37),tab26(3,35)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxint,taxins,statt,stats
      namelist/ar04/atcqi,penexc,tlitt,taxinh,taxinw,pecrd,
     & spec65crd,pent,pens,taxinc,taxreg,taxcmb1,
     & deducc,agih,agiw,excess,pos,por,fcrdmax,fcrdpo,fcrd,
     & excessh,excessw,fcrdj,fcrdh,fcrdw

c 2026: 26-51-430(c): prior amount times the cost-of-living adjustment
c for the current calendar year (capped 3%), nearest $10: 2,470 x 1.03
c = 2,544 -> 2,540. DFA 2026 figure not yet published.
      data stda/2200d0,2270d0,2340d0,2410d0,2470d0,2540d0/
     
c 
c 2026: $29, DFA Withholding Tax Formula, Tax Year 2026
      data pcra/6*29d0/

      data icrda/
     2 150,10,1000,87000, 300,20,2000,174000, 
     3 150,10,1000,89600, 300,20,2000,179200/
c     4 150,10,1000,94438, 300,20,2000,188877/

      data tab21/
     &  4799,0.0,  0.00,  9499,2.0, 95.98, 14299,3.0,190.97,
     & 23599,3.4,248.17, 39699,5.0,439.96, 84500,5.9,797.25,
     & 85500,5.9,687.50, 86500,5.9,587.50, 87900,5.9,487.50,
     & 89000,5.9,387.50, 90100,5.9,287.50,  1d20,5.9,247.50/

      data tab22/
     &  5099,0.00,  0.00, 10299,2.00,101.98, 14699,3.00,204.97, 
     & 24299,3.40,263.77, 87000,4.90,628.25, 87100,4.90,627.20, 
     & 87200,4.90,617.20, 87300,4.90,607.20, 87400,4.90,597.20, 
     & 87600,4.90,587.20, 87700,4.90,577.20, 87800,4.90,567.20, 
     & 87900,4.90,557.20, 88000,4.90,547.20, 88100,4.90,537.20, 
     & 88200,4.90,527.20, 88300,4.90,517.20, 88400,4.90,507.20, 
     & 88500,4.90,497.20, 88600,4.90,487.20, 88700,4.90,477.20, 
     & 88800,4.90,467.20, 88900,4.90,457.20, 89000,4.90,447.20, 
     & 89100,4.90,437.20, 89200,4.90,427.20, 89300,4.90,417.20, 
     & 89400,4.90,407.20, 89500,4.90,397.20, 89600,4.90,387.20, 
     & 89700,4.90,377.20, 89800,4.90,367.20, 89900,4.90,357.20, 
     & 90000,4.90,347.20, 90100,4.90,337.20, 90200,4.90,327.20, 
     & 90300,4.90,317.20, 90400,4.90,307.20, 90500,4.90,297.20, 
     & 90600,4.90,287.20, 90700,4.90,277.20, 90800,4.90,267.20, 
     & 90900,4.90,257.20, 91100,4.90,247.20, 91200,4.90,237.20, 
     & 91300,4.90,227.20, 91400,4.90,217.20, 91500,4.90,207.20, 
     & 91600,4.90,197.20, 91700,4.90,187.20, 91800,4.90,177.20, 
     & 1d20,4.90,167.20/

      data tab23/
     &  5200,0.00,  0.00,  10599,2.00,105.98,  15099,3.00,211.97, 
     & 24999,3.40,272.37,  89600,4.70,597.35,  89700,4.70,583.70, 
     & 89800,4.70,573.70,  89900,4.70,563.70,  90000,4.70,553.70, 
     & 90200,4.70,543.70,  90300,4.70,533.70,  90400,4.70,523.70, 
     & 90500,4.70,513.70,  90600,4.70,503.70,  90700,4.70,493.70, 
     & 90800,4.70,483.70,  90900,4.70,473.70,  91100,4.70,463.70, 
     & 91200,4.70,453.70,  91300,4.70,443.70,  91400,4.70,433.70, 
     & 91500,4.70,423.70,  91600,4.70,413.70,  91700,4.70,403.70, 
     & 91800,4.70,393.70,  91900,4.70,383.70,  92000,4.70,373.70, 
     & 92100,4.70,363.70,  92200,4.70,353.70,  92300,4.70,343.70, 
     & 92400,4.70,333.70,  92500,4.70,323.70,  92600,4.70,313.70, 
     & 92700,4.70,303.70,  92800,4.70,293.70,  92900,4.70,283.70, 
     & 93000,4.70,273.70,  93100,4.70,263.70,  93200,4.70,253.70, 
     & 93300,4.70,243.70,  93400,4.70,233.70,  93500,4.70,223.70, 
     & 93600,4.70,213.70,  93800,4.70,203.70,  93900,4.70,193.70, 
     & 94000,4.70,183.70,  94100,4.70,173.70,  94200,4.70,163.70, 
     &100000,4.70,153.70,   1d20,4.70,153.70/

      data tab24/
     &  5499,0.00,  0.00, 10899,2.00,109.98, 15599,3.00,218.97,
     & 25699,3.40,281.37, 92300,3.90,409.86, 92400,3.90,397.40,
     & 92500,3.90,387.40, 92600,3.90,377.40, 92700,3.90,367.40,
     & 92800,3.90,357.40, 92900,3.90,347.40, 93000,3.90,337.40,
     & 93100,3.90,327.40, 93200,3.90,317.40, 93300,3.90,307.40,
     & 93400,3.90,297.40, 93500,3.90,287.40, 93600,3.90,277.40,
     & 93700,3.90,267.40, 93800,3.90,257.40, 93900,3.90,247.40,
     & 94000,3.90,237.40, 94100,3.90,227.40, 94200,3.90,217.40,
     & 94300,3.90,207.40, 94500,3.90,197.40, 94600,3.90,187.40,
     & 94700,3.90,177.40, 94800,3.90,167.40, 94900,3.90,157.40,
     & 95000,3.90,147.40, 95100,3.90,137.40, 95200,3.90,127.40,
     & 95300,3.90,117.40, 95400,3.90,107.40, 95500,3.90,97.40,
     &  1d20,3.90, 87.40/

c From 2025_TaxBrackets.pdf (TI<=,rate,minus adjustment)
      data tab25/
     &  5599,0.00,  0.00,  11199,2.00,111.98,  15999,3.00,223.97,
     & 26399,3.40,287.97,  94700,3.90,419.96,  94800,3.90,399.30,
     & 94900,3.90,389.30,  95000,3.90,379.30,  95100,3.90,369.30,
     & 95200,3.90,359.30,  95300,3.90,349.30,  95400,3.90,339.30,
     & 95500,3.90,329.30,  95600,3.90,319.30,  95700,3.90,309.30,
     & 95800,3.90,299.30,  95900,3.90,289.30,  96000,3.90,279.30,
     & 96100,3.90,269.30,  96200,3.90,259.30,  96300,3.90,249.30,
     & 96400,3.90,239.30,  96500,3.90,229.30,  96600,3.90,219.30,
     & 96700,3.90,209.30,  96800,3.90,199.30,  96900,3.90,189.30,
     & 97000,3.90,179.30,  97100,3.90,169.30,  97200,3.90,159.30,  
     & 97300,3.90,149.30,  97400,3.90,139.30,  97500,3.90,129.30, 
     & 97600,3.90,119.30,  97700,3.90,109.30,  97800,3.90, 99.30,
     & 1d20, 3.90, 89.30/      

c 2026: Act 1 of 2026 (1st Ex. Sess., HB 1001), 26-51-201(a)(4):
c 3.7% top rate; over the (A) limit 2% on the first bracket and 3.7%
c above, less the (C) bracket adjustment ($290 down by $10 per $100).
c (a)(5),(d): the tables are indexed by the 2026 cost-of-living
c adjustment, CPI-U 12 months to Aug 2026 over 12 months to Aug 2025,
c capped at 3% (= 3%), rounded to $100: 5,600 11,200 16,000 26,400
c 94,700 4,700 -> 5,800 11,500 16,500 27,200 97,500 4,800. Minus
c adjustments as in DFA's cards. DFA 2026 card not yet published.
c TI<=, rate, minus adjustment
      data tab26/
     & 5799,0.00,0.00,  11499,2.00,115.98,  16499,3.00,230.97,
     & 27199,3.40,296.97,  97500,3.70,378.56,  97600,3.70,371.60,
     & 97700,3.70,361.60,  97800,3.70,351.60,  97900,3.70,341.60,
     & 98000,3.70,331.60,  98100,3.70,321.60,  98200,3.70,311.60,
     & 98300,3.70,301.60,  98400,3.70,291.60,  98500,3.70,281.60,
     & 98600,3.70,271.60,  98700,3.70,261.60,  98800,3.70,251.60,
     & 98900,3.70,241.60,  99000,3.70,231.60,  99100,3.70,221.60,
     & 99200,3.70,211.60,  99300,3.70,201.60,  99400,3.70,191.60,
     & 99500,3.70,181.60,  99600,3.70,171.60,  99700,3.70,161.60,
     & 99800,3.70,151.60,  99900,3.70,141.60,  100000,3.70,131.60,
     & 100100,3.70,121.60,  100200,3.70,111.60,  100300,3.70,101.60,
     & 100400,3.70,91.60,  1d20,3.70,81.60/

      statax=1e20
      atcqi=0d0
      m=max(1,int(d(7)))
      mst=d(7)
      if(int(d(2)).eq.4) mst=3
      agih=0
      agiw=0
      excess=0
      pos=0
      por=0
      fcrdmax=0
      fcrdpo=0
      excessh=0
      excessw=0
      
c Pension exclusion can't be taken with pension credit
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens)
      penexc=0d0
      refcrd=0d0
      if(pension.gt.0d0.and..not.spec65) then
         penexc=min(pent,6000d0)
         if(d(7).gt.1)penexc=penexc+min(pens,6000d0)
      endif
      if(spec65) penexc=0d0

c Capital Gains (big gains will file jointly)
      if(c(6).gt.0) then
         if(d(68).lt.0) then
            capgn=.5d0*min(d(7)*10d6,d(70)+d(68))
         else
            capgn=.5d0*min(d(7)*10d6,d(70))+d(68)
         endif
      else
         capgn = c(6)
      endif

c AGI
      agi=d(11)+d(12)+d(14)+d(23)+d(17)+d(19)+
     &d(21)-d(26)-d(124)-d(62)+d(24)
     &+pension-penexc+capgn+c(8)-c(14)
     &+d(211)+d(212)+d(214)+d(215)
      if(law.ge.2018) then 
         if(law.ne.2021) agi=agi+d(82)
      endif

c Taxable Income
      stded = stda(law)*d(7)
      agix = max(0.d0,agi)
      edical = max(0.0d0,d(47)+d(48)+d(49)-.1*agix)
      tmisc = max(0.0d0,d(63)-.02*agix)
      xitded = edical+d(51)+d(54)+d(56)+c(23)+tmisc     
      deducj=max(stded,xitded)
      deducc=max(stded,xitded)
      taxinc=max(0d0,agi-deducj)
c shouldn't this be taxinc, not agi?
      atcqi=atcqif(taxinc,law)*d(7)

c Tax
      select case (law)
         case(2021)
            call tminus(tab21,12,taxinc,taxreg,rt)
         case(2022)
            call tminus(tab22,52,taxinc,taxreg,rt)
         case(2023)
            call tminus(tab23,50,taxinc,taxreg,rt)
         case(2024)
            call tminus(tab24,37,taxinc,taxreg,rt)
         case(2025)
            if(taxinc.le.100000) then 
               call tminus(tab25,37,taxinc,taxreg,rt)
            else
               taxreg=.039d0*(taxinc-100000)+3809
            endif
         case(2026)
            call tminus(tab26,35,taxinc,taxreg,rt)
      end select
      if(law.eq.2021) then 
         call taxlow21(agi,d,law,tlitt)
      else
         call taxlow(agi,d,law,tlitt)
      endif
      if(tlitt.lt.taxreg) then
           taxbc=tlitt
      else
          taxbc=taxreg
      endif
c Separate filing allowed
      taxcmb=1d20
      if(mst.eq.2) then
c no adjustment for seca
         call splitagi(agi,0d0,0d0,d,c,agih,agiw)
          if(xitded.lt.stded) then 
             hdedpc=.5
          else
             hdedpc=agih/(agih+agiw)
          endif
          deduch=deducc*hdedpc
          deducw=deducc*(1d0-hdedpc)
          taxinh=max(0d0,agih-deduch)
          taxinw=max(0d0,agiw-deducw)
          select case (law)
             case(2021)
                call tminus(tab21,12,taxinh,taxh,rt)
                call tminus(tab21,12,taxinw,taxw,rt)
             case(2022)
                call tminus(tab22,52,taxinh,taxh,rt)
                call tminus(tab22,52,taxinw,taxw,rt)
             case(2023)
                call tminus(tab23,50,taxinh,taxh,rt)
                call tminus(tab23,50,taxinw,taxw,rt)
             case(2024)
                call tminus(tab24,37,taxinh,taxh,rt)
                call tminus(tab24,37,taxinw,taxw,rt)
             case(2025)
                call tminus(tab25,37,taxinh,taxh,rt)
                call tminus(tab25,37,taxinw,taxw,rt)
             case(2026)
                call tminus(tab26,35,taxinh,taxh,rt)
                call tminus(tab26,35,taxinw,taxw,rt)
          end select
          taxcmb=taxh+taxw
          atcqih=atcqif(taxinh,law)
          atcqiw=atcqif(taxinw,law)
      else
          taxcmb=1d20
          taxinh=0
          taxinw=0
          atcqih=0
          atcqiw=0
      endif

c Credits (all are non-refundable)

c Child and Dependent Care Credit
      if(law.eq.2021) then
         chr=.01*max(20d0,35d0-max((agi-15000d0)/2000d0,0d0))
         chrmax=min(d(207),2d0)*3000
         if(d(7).eq.1) then 
           earnmin=c(205)
         else
           earnmin=min(c(205),c(206))
         endif
         child=min(d(64),chrmax,earnmin)
         chcr=child*chr*.2
      else
         chcr=.2*c(197)
      endif

c Personal Tax Credit
      pecrd=pcra(law)*(d(7)+d(8)+d(9))
      if(mst.eq.3) pecrd=pecrd+pcra(law)

c Inflation Relief Credit
      fcrdh=0
      fcrdw=0
      fcrdj=0
      if(in(law,2022,2023)) then 
         excess=max(0d0,taxinc-icrda(4,m,law))
         fcrdmax=150*d(7)
         fcrdpo=10*d(7)*ceil(excess/1000)
         fcrdj=max(0d0,fcrdmax-fcrdpo)
         if(mst.eq.2) then 
            excessh=max(0d0,taxinh-icrda(4,1,law))
            fcrdpoh=10*ceil(excessh/1000)
            fcrdmax=150
            fcrdh=max(0d0,fcrdmax-fcrdpoh)
            excessw=max(0d0,taxinw-icrda(4,1,law))
            fcrdpow=10*ceil(excessw/1000)
            fcrdw=max(0d0,fcrdmax-fcrdpow)
            fcrdsc=fcrdh+fcrdw
         endif
      endif

c 65 Special Credit
c Additional Tax Credit for Qualified Individuals
c TA and PE get this wrong, spouse is entitled to atcqiw
      if(spec65) then 
         spec65crd=pcra(law)*d(9)
         pecrd=pecrd+spec65crd
      else
         spec65crd=0d0
      endif 
      credit=chcr+pecrd
      taxbc1=taxbc-credit-atcqi-fcrdj
      taxcmb1=taxcmb-credit-atcqih-atcqiw-fcrdh-fcrdw
      statax=max(0d0,min(taxbc1,taxcmb1))
      if(statax.eq.taxcmb1) then 
         taxbc=taxcmb
         credit=credit+atcqih+atcqiw+fcrdh+fcrdw
         gcred=pecrd+fcrdh+fcrdw
      else
         credit=credit+atcqi+fcrdj
         gcred=fcrdj
      endif
      if(int(extnd(30)).eq.104) write(*,ar04)
      return
      end
