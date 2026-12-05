      subroutine witest
c child care needs a look at for 2024
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical spec67
      common/newshr/c
      common/mrh/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,wfcrd,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      data d/255*0d0/
      c=0d0

      d(2)=1
      d(3)=1
      d(6)=50
      d(7)=1
      law=2022
      do i=10,110,2
         d(14)=i*1000
         call nlaw(d,law)
         call witax23(d,c,statax,law,spec67)
      enddo
      end

      subroutine witax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      logical spec67
      dimension d(255),c(255),cf(255)
      dimension statev(25),sf(25)
      common/calc/statev
      if(law.le.2022) then 
         call witax77(d,c,statax,law)
      else 
         spec67=.false.
         call witax23(d,c,taxf,law,spec67)
         statax=taxf
         cf=c
         sf=statev
         if(law.ge.2025.and.(d(205).ge.67.or.d(206).ge.67)) then 
            spec67=.true.
            call witax23(d,c,taxt,law,spec67)
            statax=taxt
            if(taxf.lt.taxt) then 
               c=cf
               statev=sf
               spec67=.false.
               call witax23(d,c,taxf,law,spec67)
               statax=taxf
            endif
         endif
      endif
      return
      end

      subroutine witax23(d,c,statax,law,spec67)
c https://docs.legis.wisconsin.gov/misc/lfb/informational_papers/january_2023/0002_individual_income_tax_informational_paper_2.pdf
c chcr from str 13mar2024 tuimax,aif guessed
c xyz from https://learn.valur.com/wisconsin-income-tax/
      parameter (last=2026,las=2)
      implicit double precision(a-h,o-z)
      logical in,iselig,is62,spec67
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,wfcrd,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/wi50/hy,rent,agi,retded,twocrd,xitcrd,pcred,rcred,chcr,
     & crednon,wfcrd,earncr,propmax,ptax,postart,is62,iselig,aif
     & ,excess,por,stdmax,numold,retinc,tablea,pos,hcrd
      dimension d(255),c(255)
      dimension aif22(2022:last)
      dimension std22(3,4)
c frp, std ded tables topnumber,ylastequaltotop,ylastnonzero.
c actual table isn't linear, should find true formula or estimate
      data std22/
     & 11790d0,16750d0,114750d0,  21820d0,24250d0,134750d0,
     & 10370d0,11750d0, 63750d0,  15230d0,16750d0,114750d0/
c 2026: 1.1526 x 15,110/14,680 (first single bracket, 2026 Form 1-ES)
      data aif22/1d0,1.083d0,1.1223d0,1.1526,1.18636/

c Standard Deduction 
c https://taxsim.nber.org/historical_state_tax_forms/WI/0002%20-%20Individual%20Income%20Tax%20(Informational%20Paper%202).pdf
      dimension stdpoa(4)
      data stdpoa/.12d0,.19778d0,.19778d0,.22515/

c startofphaseout,maxstd,phaseoutrate
      dimension stda(3,4,2023:last),stdha(2023:last)
      data stda/
     3 18399, 12760, .12000d0, 
     j 26549, 23620, .19778d0, 
     d 12599, 11220, .19778d0,
     h 18399, 16480, .12000d0,
     4 19069, 13230, .12000d0,
     j 27519, 24490, .19778d0,
     d 13059, 11630, .19778d0,
     h 19069, 17090, .22515d0,
     5 19550, 13560, .12000d0,
     j 28210, 25110, .19778d0,  
     d 13390, 11930, .19778d0,
     h 19550, 17520, .12000d0,
c 2026: 2026 Form 1-ES instructions, "2026 Standard Deduction":
c single $13,960 less 12% of the amount over $20,120; joint $25,840
c less 19.778% over $29,040; separate $12,280 less 19.778% over $13,780;
c head of household $18,030 less 22.515% over $20,120 up to $58,827,
c then the single schedule
     6 20120, 13960, .12000d0,
     j 29040, 25840, .19778d0,  
     d 13780, 12280, .19778d0,
     h 20120, 18030, .12000d0/

       data stdha/54500,56500,57210,58827/

c msts for s,j,sep. msta for s,j,sep,h
      dimension msts(7),msta(7)
      data msts/1,2,3,1,1,3,1/
      data msta/1,2,3,4,1,1,1/

c Higher Education Tuition Expenses 2022 phaseouts are indexed.
      dimension tuia(2,3),tuimax(2022:last)
      data tuia/
     2 60380d0,72460d0,96600d0,120760d0,48300d0,60380/
c 2026: not yet published; 7,649 x 1.0293 (bracket indexing) = 7,873
      data tuimax/6976d0,6974d0,7161d0,7649,7873/

      dimension tab(3,4,3,2022:last)
c s is for separate, & for sngl, j for joint
      data tab/
     2   12760d0,3.54d0,     0d0,  25520d0,4.65d0,  141.64d0,
     &  280950d0,5.30d0,307.52d0,     1d20,7.65d0, 6909.84d0,
     j   17010d0,3.54d0,     0d0,  34030d0,4.65d0,  188.81d0,
     &  374600d0,5.30d0,410.01d0,     1d20,7.65d0, 9213.11d0, 
     s   8510d0, 3.54d0,     0d0,  17010d0,4.65d0,   94.46d0,
     &  187300d0,5.30d0,205.03d0,     1d20,7.65d0, 4606.58d0,
     3   13810d0,3.50d0,     0d0,  27630d0,4.40d0,  124.29d0,
     &  304170d0,5.30d0,372.96d0,     1d20,7.65d0, 7520.96d0,
     j   18410d0,3.50d0,     0d0,  36840d0,4.40d0,  165.78d0,
     &  405550d0,5.30d0,497.34d0,     1d20,7.65d0,10027.77d0,
     s    9210d0,3.50d0,     0d0,  18420d0,4.40d0,   82.89d9,
     &  202780d0,5.30d0,248.67d0,     1d20,7.65d0, 5014.00d0,
     4   14320d0,3.50d0,     0d0,  28640d0,4.40d0,  128.88d0,
     &  315310d0,5.30d0,386.64d0,     1d20,7.65d0, 7796.43d0,
     j   19090d0,3.50d0,     0d0,  38190d0,4.40d0,  171.81d0,
     &  420420d0,5.30d0,515.52d0,     1d20,7.65d0,10395.39d0,
     s    9550d0,3.50d0,     0d0,  19090d0,4.40d0,   85.95d0,
     &  210210d0,5.30d0,257.76d0,     1d20,7.65d0, 5197.70d0,
     5   14680d0,3.50d0,     0d0,  50480d0,4.40d0,  132.12d0,
     &  323290d0,5.30d0,586.44d0,     1d20,7.65d0, 8183.76d0,
     j   19580d0,3.50d0,     0d0,  67300d0,4.40d0,  176.22d0,
     &  431061d0,5.30d0,781.92d0,     1d20,7.65d0,10911.83d0,
     s    9790d0,3.50d0,     0d0,  33650d0,4.40d0,   88.11d0,
     &  215530d0,5.30d0,390.96d0,     1d20,7.65d0, 5455.92d0,
c 2026: 2026 Form 1-ES instructions, "2026 Tax Rate Schedules": single
c and head of household 3.5% to 15,110, 4.4% to 51,950, 5.3% to
c 332,720, then 7.65%; joint 20,150 / 69,260 / 443,630; separate
c 10,080 / 34,630 / 221,820 (subtractions keep the schedule continuous)
     6   15110d0,3.50d0,     0d0,  51950d0,4.40d0,  135.99d0,
     &  332720d0,5.30d0,603.54d0,     1d20,7.65d0, 8422.46d0,
     j   20150d0,3.50d0,     0d0,  69260d0,4.40d0,  181.35d0,
     &  443630d0,5.30d0,804.69d0,     1d20,7.65d0,11230.995d0,
     s   10080d0,3.50d0,     0d0,  34630d0,4.40d0,   90.72d0,
     &  221820d0,5.30d0,402.39d0,     1d20,7.65d0, 5615.16d0/
c Capital Loss Limit
      dimension cglim(2022:last)
      data cglim/500d0,4*3000d0/

      sep=d(3)
      aif=aif22(law)
      
c Retirement Income Subtraction 
c http://revenue.wi.gov/Pages/FAQS/pcs-retired.aspx

      retinc=d(20)+d(72)
      numold=0
      if(d(205).ge.67) then 
         numold=1
      endif
      if(d(206).ge.67) then 
         numold=numold+1
      endif
      if(numold.gt.0) then
         if(law.ge.2025.and.spec67) then 
            retded=min(24000d0*numold,retinc)
         elseif(c(2).lt.15000*numold) then
            retded=min(5000d0*numold,retinc)
         else
            retded=0
         endif
      else
         retded=0
      endif
c Unemployment compensation worksheet
      if(int(d(2)).eq.2) then 
         phos=18000d0
      else
         phos=12000d0
      endif
      ui=d(82)
      fagi=c(2)
      excess=max(0d0,fagi-(c(79)+phos+d(22)))
      excess2=.5d0*excess
      uided=ui-min(excess2,d(82))

c Higher Education Tuition Expenses
      tuition=d(143)+d(144)
      i=msts(int(d(2)))
      ratio=(agi/aif-tuia(1,i))/(tuia(2,i)-tuia(1,i))
      pof=twn(ratio,0d0,1d0)
      tuided=(1-pof)*min(tuition,tuimax(law))

c Child Care Deduction
      if(law.le.2021) then 
         chcrded=d(204)
      else
         chcrded=0d0
      endif

c Capital gains and losses
      agi=c(2)
      if(c(5).lt.0d0) then
          caplosus=abs(c(6))
          agipos=max(0d0,agi)
          caploswi=min(caplosus,cglim(law),agipos)
          agi=agi+caplosus-caploswi
       elseif(c(5).gt.0d0) then 
          capgn=min(d(70),c(5))
          capded=.3*capgn
          agi=agi-capded
        endif

c Personal Exemption
      exemp=700*c(68)+250*d(9)

c Taxable Income     
      sb=chcrded+uided+tuided+c(79)+retded
      agi=max(0d0,agi-sb)

c Sliding Scale Standard Deduction
      m=msta(int(d(2)))
      excess=max(0d0,agi-stda(1,m,law))
      if(m.eq.4.and.agi.lt.stdha(law)) then
         por=stdpoa(4)
         stdmax=stda(2,m,law)
         stded=max(0d0,stdmax-por*excess)
      else
         if(m.eq.4) then 
            por=stdpoa(1)
            stdmax=stda(2,1,law)
         else
            por=stdpoa(m)
            stdmax=stda(2,m,law)
         endif
         stded=max(0d0,stdmax-por*excess)
      endif

      taxinc=max(0d0,agi-exemp-stded) 

C Tax Calculation
      m=msts(int(d(2)))
      call tminus(tab(1,1,m,law),4,taxinc,tax,rt)
      tax=tax
      taxbc=tax

c Married Couple Tax Credit
      earnw=c(205)
      earnh=c(206)
      if(int(d(7)).eq.2) then 
         twocrd=twn(.03*min(earnh,earnw),0d0,480d0)
      else
         twocrd=0d0
      endif

c Itemized Deduction Tax Credit
      xitded=max(0d0,c(20)+c(21)+c(22)+d(56)-stded)
      xitcrd=.05*xitded

c Property Tax/Rent Credit
      ptax=min(1460d0,d(51)+.20*d(160))
      pcred=.12*min(300d0/sep,ptax)
      ptax=d(51)+.20*d(160)
      pcred=min(300d0,.12*d(51))
      rcred=max(0d0,min(300d0-pcred,.12*.20*d(160)))
      
c Credit for Child and Dependent Care Expenses
      if(in(law,2022,2023)) then 
        chcr=.5*c(176)
      elseif(law.ge.2024) then
         chcrexpmax=10000*min(d(207),2d0)
         if(d(7).gt.1) then
            earn=min(c(205),c(206))
         else
            earn=c(205)
         endif
         child=min(max(0d0,earn),chcrexpmax,d(64))
         chcrsub=ceiling(max(0d0,agi-15000d0)/2000d0)
         chr=.01*max(20.0d0,35d0-chcrsub)
c 2026+: 2026 Schedule WI-2441 line 11 follows IRC 21(a)(2) as amended
c by P.L. 119-21: .50 less .01 per $2,000 over $15,000 (not below .35),
c then less .01 per $2,000 ($4,000 joint) over $75,000 ($150,000
c joint), not below .20
         if(law.ge.2026) then
            if(int(d(7)).eq.2) then
               wicth=150000d0
               wicst=4000d0
            else
               wicth=75000d0
               wicst=2000d0
            endif
            wics2=ceiling(max(0d0,agi-wicth)/wicst)
            chr=.01*max(20d0,max(35d0,50d0-chcrsub)-wics2)
         endif
         chcr=chr*child
      else
        chcr=0d0
      endif
      crednon=xitcrd+pcred+rcred+twocrd+chcr
      pretax=max(0d0,taxbc-crednon)

c Working Family Credit
      thres=9000.d0*d(7)
      if(agi.lt.thres) then 
        wfcrd=max(0d0,pretax*(1d0-((agi-thres)/1000d0)))
      else
        wfcrd=0d0
      endif

c Total Non-refundable credits
      crednon=crednon+wfcrd

c Earned Income Tax Credit
      numkids=int(d(8)-d(209))
      if(numkids.le.0) then
         earncr=0d0
      elseif(numkids.eq.1) then 
         earncr=.04d0*c(59)
      elseif(numkids.eq.2) then 
         earncr=.11d0*c(59)
      elseif(numkids.ge.3) then
         earncr=.34d0*c(59)
      endif

c Homestead Credit
      hy=d(159)
      is62=(d(205).ge.62d0).or.(d(206).ge.62d0)
      iselig=((d(105).eq.0d0).and.(d(205).ge.18)).and.
     & (is62.or.(c(37).gt.0d0))
      if(iselig) then
         propmax=1460 
         ptax=min(propmax,d(51)+.2*d(160))
         pos=(aif/aif22(2025))*8060
         pos=8060
         tablea=.08785*max(0d0,(hy-500*d(8)-pos))
         hcrd=max(0d0,.8*(ptax-tablea))
      else
         hcrd=0d0
      endif
      gcred=hcrd
      if(law.eq.2025.and.spec67) then
         statax=taxbc
      elseif(law.ge.2026.and.spec67) then
c 2026: 2025 Wis. Act 174 sec. 7, 71.05(6)(b)54m.d.: the claimant "may
c not claim any credit ... listed under s. 71.07"; the homestead credit
c (s. 71.54) remains
         credref=hcrd
         statax=taxbc-credref
         credit=credref
      else
         credref=earncr+hcrd
         crednon=min(crednon,taxbc)
         statax=max(0d0,taxbc-crednon)-credref
         credit=crednon+credref
      endif

      rebate=0d0
      if(int(extnd(30)).eq.150) write(*,wi50)
      return
      end
