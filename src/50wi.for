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

      subroutine witax(raw,c,statax,law)
      implicit double precision(a-h,o-z)
      logical spec67
      common /psubr/ dummy(13),extnd(0:100)
      dimension raw(255)
      dimension d(255),c(255),cf(255)
      dimension statev(25),sf(25)
      common/calc/statev
c Both Form 1 routines read amounts restored after federal tax.
c Use the same omissions for both retirement elections.
      d=raw
      i49=int(extnd(49))
      if(any(i49.eq.[51,56,58,66,72])) d(i49)=0d0
      if(any(i49.eq.[11,12,14,17,20,68,70,79,82,91,
     &   211,212,213,214,215])) then
         d(i49)=0d0
c The 1997-99 age credit uses a total made before option 49.
         if(law.ge.1997.and.law.le.1999) d(159)=hhincome(d)
      endif
      if(law.le.2022) then 
         call witax77(d,c,statax,law)
      else 
         spec67=.false.
         call witax23(d,c,taxf,law,spec67)
         statax=taxf
         cf=c
         sf=statev
         if(law.ge.2025.and.(d(205).ge.67.or.
     &      (int(d(2)).eq.2.and.d(206).ge.67))) then 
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

      subroutine wicouple(d,primary,spouse)
c Schedule 2 counts each net loss in full. Payroll earnings
c already include profits, on a different basis from 2023.
c The caller leaves out what option 49 names.
      implicit none
      double precision d(255),primary,spouse,pse,sse
c d(17) includes both spouses.
      pse=d(17)-d(216)+d(211)+d(212)
      sse=d(216)+d(214)+d(215)
      if(pse.lt.0d0) primary=max(0d0,d(85)+pse)
      if(sse.lt.0d0) spouse=max(0d0,d(86)+sse)
      end

      logical function wihage(d)
c Homestead claims, Wis. Stat. 71.09(7)(r)-(s), then 71.53(2)(c)-(d).
c Either spouse may claim. Zero means unknown. Use the original
c spouse age because taxsim imputes 40 for ages below one year.
      implicit none
      double precision d(255),x(55)
      common/xcom/x
      wihage=d(205).eq.0d0.or.d(205).ge.18d0
      if(d(2).eq.2d0.and.(x(6).eq.0d0.or.x(6).ge.18d0))
     &   wihage=.true.
      if(d(105).gt.0d0) wihage=d(205).ge.62d0
      end

      subroutine wimfsd(law,d101,agi,stepped,stded,stdmax,por,excess)
c Wisconsin separate returns. Wis. Stat. 71.02(2)(km)2m (1986),
c then 71.05(22). Index each dollar parameter to the nearest $10.
      implicit none
      integer law
      logical stepped
      double precision d101,agi,stded,stdmax,por,excess,base,y,edge,lo
      double precision eicdiv,fdiv
      double precision start(1986:2025),cap(1986:2025)
      data start/
     & 13*4750,4830,
     & 6920,7160,7350,7480,7640,7850,8130,8440,8610,9070,
     & 8940,9040,9380,9540,9690,9850,10140,10250,10450,10730,
     & 10920,11060,11640,12600,13060,13390/
      data cap/
     & 3420,3590,11*4230,4300,
     & 6160,6370,6540,6660,6810,6990,7240,7520,7660,8080,
     & 7960,8050,8350,8490,8620,8770,9030,9130,9300,9550,
     & 9720,9850,10370,11220,11630,11930/
      stdmax=cap(law)
      base=start(law)
      por=.19778d0
      if(law.eq.1986) por=.10667d0
      if(law.eq.1987) por=.125d0
c Remove the CSV dividend marker without rounding sub-cent steps
c in default continuous mode.
      fdiv=0d0
      if(int(d101).ge.1987) fdiv=eicdiv()
      y=agi-fdiv
c Form 1 tables from 2002. Use the midpoint of the printed $500
c band, including any short first band. The first reduced band
c can begin before the Form 1-ES phaseout, especially in 2022.
      if(stepped.and.law.ge.2002) then
         y=anint(y)
         edge=base
         if(law.eq.2020.or.law.eq.2021.or.law.eq.2023)
     &      edge=base-1d0
         if(law.eq.2022.or.law.eq.2024) edge=500d0*aint(base/500)
         if(y.ge.edge) then
            lo=500d0*aint(y/500)
            y=(max(edge,lo)+lo+500d0)/2d0
         endif
      endif
      excess=max(0d0,y-base)
      stded=max(0d0,stdmax-por*excess)
      if(stepped.and.law.ge.2002) stded=anint(stded)
c The 1986 statute also has a cutoff just before the formula zero.
      if(stepped.and.law.eq.1986.and.y.gt.36810d0) stded=0d0
      end

      double precision function wiform(law,m,agi,stepped)
c Wis. Stat. 71.05(22)(dp). Form 1 bands use the midpoint
c of each $500 row, truncating the final joint row.
c The Legislative Fiscal Bureau's Informational Paper 2, January
c 2009, Table 13, gives the 2007 amounts.
      implicit none
      logical stepped
      integer law,m,tab(5,2000:2025)
      double precision agi,y,single,top
c      start S,H  max S  max H  start J  max J
      data tab/
     .     10380,  7200,  9300,  14570, 12970,
     1     10730,  7440,  9620,  15070, 13410,
     2     11020,  7650,  9880,  15470, 13770,
     3     11220,  7790, 10060,  15760, 14030,
     4     11470,  7950, 10270,  16100, 14330,
     5     11770,  8170, 10550,  16520, 14710,
     6     12200,  8460, 10930,  17120, 15240,
     7     12670,  8790, 11350,  17780, 15830,
     8     12920,  8960, 11570,  18130, 16140,
     9     13610,  9440, 12190,  19100, 17010,
     .     13410,  9300, 12010,  18820, 16750,
     1     13560,  9410, 12150,  19040, 16940,
     2     14070,  9760, 12610,  19750, 17580,
     3     14310,  9930, 12820,  20090, 17880,
     4     14530, 10080, 13020,  20390, 18150,
     5     14780, 10250, 13240,  20740, 18460,
     6     14800, 10270, 13260,  21360, 19010,
     7     14960, 10380, 13400,  21590, 19210,
     8     15250, 10580, 13660,  22010, 19580,
     9     15660, 10860, 14030,  22600, 20110,
     .     15940, 11050, 14280,  23000, 20470,
     1     16150, 11200, 14470,  23300, 20730,
     2     16990, 11790, 15230,  24520, 21820,
     3     18400, 12760, 16480,  26550, 23620,
     4     19070, 13230, 17090,  27520, 24490,
     5     19550, 13560, 17520,  28210, 25110/
      y=agi
      if(stepped) y=500d0*aint(anint(agi)/500d0)+250d0
      if(stepped.and.m.eq.2) then
         top=anint(tab(4,law)+tab(5,law)/.19778d0)
         if(anint(agi).ge.top) y=top
         if(anint(agi).lt.top) y=min(y,(y-250d0+top)/2d0)
      endif
      if(m.eq.2) then
         wiform=tab(5,law)-.19778d0*max(0d0,y-tab(4,law))
      else
         y=max(0d0,y-tab(1,law))
         wiform=tab(2,law)-.12d0*y
         single=wiform
         if(m.eq.3) wiform=max(single,tab(3,law)-.22515d0*y)
      endif
      if(stepped) wiform=anint(wiform)
      wiform=max(0d0,wiform)
      end

      subroutine witax23(d,c,statax,law,spec67)
c https://docs.legis.wisconsin.gov/misc/lfb/informational_papers/january_2023/0002_individual_income_tax_informational_paper_2.pdf
c chcr from str 13mar2024 tuimax,aif guessed
c xyz from https://learn.valur.com/wisconsin-income-tax/
      parameter (last=2025,las=1)
      implicit double precision(a-h,o-z)
      logical in,iselig,is62,spec67,wihage,wiretlow
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,wfcrd,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/wi50/hy,rent,agi,retded,twocrd,xitcrd,pcred,rcred,chcr,
     & crednon,wfcrd,earncr,propmax,ptax,postart,is62,iselig,aif
     & ,excess,por,stdmax,numold,retinc,tablea,pos,hcrd
      dimension d(255),c(255),filed(255)
      dimension hd(255),pay(255),hc(255)
c Form 1 dependent standard deduction worksheet.
      double precision depmin(2023:last),depinc(2023:last)
      data depmin/1250,1300,1350/,depinc/400,450,450/
      dimension aif22(2022:last)
      data aif22/1d0,1.083d0,las*1.1223d0,1.1526/

c Start of phaseout, maximum and rate. Separate returns use wimfsd.
      dimension stda(3,3,2023:last)
      data stda/
     3 18399, 12760, .12000d0, 
     j 26549, 23620, .19778d0, 
     h 18399, 16480, .22515d0,
     4 19069, 13230, .12000d0,
     j 27519, 24490, .19778d0,
     h 19069, 17090, .22515d0,
     5 19550, 13560, .12000d0,
     j 28210, 25110, .19778d0,  
     h 19550, 17520, .22515d0/

c msts for s,j,sep. msta for s,j,h with zero for separate.
      dimension msts(7),msta(7)
      data msts/1,2,3,1,1,3,1/
      data msta/1,2,0,3,1,0,1/

c Higher Education Tuition Expenses 2022 phaseouts are indexed.
      dimension tuia(2,3),tuimax(2022:last)
      data tuia/
     2 60380d0,72460d0,96600d0,120760d0,48300d0,60380/
      data tuimax/6976d0,6974d0,7161d0,7649/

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
     j   18420d0,3.50d0,     0d0,  36840d0,4.40d0,  165.78d0,
     &  405550d0,5.30d0,497.34d0,     1d20,7.65d0,10027.77d0,
     s    9210d0,3.50d0,     0d0,  18420d0,4.40d0,   82.89d0,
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
     &  431060d0,5.30d0,781.92d0,     1d20,7.65d0,10911.83d0,
     s    9790d0,3.50d0,     0d0,  33650d0,4.40d0,   88.11d0,
     &  215530d0,5.30d0,390.96d0,     1d20,7.65d0, 5455.92d0/
      sep=d(3)
      aif=aif22(law)

c From 2023 Schedule WD line 28 and IRC 1211(b) have the same
c limit. Undo any excess federal loss from a head of household
c recode before computing Wisconsin subtractions.
      caplim=3000d0/sep
      fagi=c(2)+max(0d0,-c(6)-caplim)
      
c Retirement Income Subtraction 
c http://revenue.wi.gov/Pages/FAQS/pcs-retired.aspx

c Schedule SB lines 16-17 (Wis. Stat. 71.05(1)(ae) and (6)(b)54m):
c age 65+ income-restricted $5,000 subtraction (FAGI < $15k, or
c < $30k combined for married; MFS tests filer's single record);
c age 67+ $24,000 credits-restricted election from 2025.
      retinc=d(20)+d(72)
      num65=0
      num67=0
      if(d(205).ge.65) num65=1
      if(d(205).ge.67) num67=1
      if(int(d(2)).eq.2) then
         if(d(206).ge.65) num65=num65+1
         if(d(206).ge.67) num67=num67+1
      endif
      numold=num65
      if(law.ge.2025.and.spec67) numold=num67
      agimax=15000d0
      if(int(d(2)).eq.2.or.sep.eq.2) agimax=30000d0
      retded=0d0
      if(law.ge.2025.and.spec67.and.num67.gt.0) then
         retded=min(24000d0*num67,retinc)
      endif
c Test AGI without TAXSIM's $.001 dividend, which also moves the
c taxable benefits.
      agitest=fagi-(c(2)-cleanfagi(d,c))
      if(num65.gt.0.and.wiretlow(d,agitest,agimax)) then
         retded=retded+min(5000d0*num65,max(0d0,retinc-retded))
      endif
c Unemployment compensation worksheet
      if(int(d(2)).eq.2) then 
         phos=18000d0
      else
         phos=12000d0
      endif
      ui=d(82)
c Schedule SB line 1 is excluded here and on Form 1.
      refund=d(22)
      if(int(extnd(49)).eq.22) refund=0d0
      excess=max(0d0,fagi-(c(79)+phos+refund))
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
      sb=chcrded+uided+tuided+c(79)+retded+refund
      agi=fagi
      if(c(5).lt.0d0) then
c Schedule WD limits the loss to ordinary income before losses.
          caplosus=min(-c(6),caplim)
          agipos=max(0d0,agi+caplosus-sb)
          caploswi=min(caplosus,agipos)
          agi=agi+caplosus-caploswi
       elseif(c(5).gt.0d0) then 
          capgn=max(0d0,min(d(70),c(5)))
          capded=.3*capgn
          agi=agi-capded
        endif

c Personal Exemption
      exemp=700*c(68)+250*d(9)
c The age exemption requires the personal exemption.
      if(d(105).gt.0d0) exemp=0d0

c Taxable Income     
      agi=max(0d0,agi-sb)

c Sliding Scale Standard Deduction
      m=msta(int(d(2)))
      if(m.eq.0) then
         call wimfsd(law,d(101),agi,extnd(88).gt.0d0,stded,stdmax,por,
     &               excess)
      else if(extnd(88).gt.0d0) then
         stded=wiform(law,m,agi,.true.)
      else
         excess=max(0d0,agi-stda(1,m,law))
         stded=max(0d0,stda(2,m,law)-stda(3,m,law)*excess)
c Head of household: not less than the single filer's deduction.
         if(m.eq.3)
     &      stded=max(stded,stda(2,1,law)-stda(3,1,law)*excess)
      endif

      if(d(105).gt.0d0) then
c Form 1 worksheet: a scholarship isn't earned income.
         earned=c(255)
         if(d(101).lt.1987d0) earned=c(37)
         stded=min(stded,max(depmin(law),earned+depinc(law)))
      endif
      taxinc=max(0d0,agi-exemp-stded) 

C Tax Calculation
      m=msts(int(d(2)))
      call wischedule(tab(1,1,m,law),4,taxinc,d,extnd(88),tax,rt)

      taxbc=tax

c Married Couple Tax Credit
      if(int(d(7)).eq.2) then
         earnw=c(205)
         earnh=c(206)
c Payroll precedes option 49. Rebuild only Schedule 2 earnings.
         i49=int(extnd(49))
         pay=d
         if(any(i49.eq.[11,17,211,212,214,215])) then
            if(i49.eq.11) pay(85:86)=0d0
            if(i49.eq.17) pay(216)=0d0
            earnw=max(0d0,pay(85))+.9235d0*max(0d0,
     &         pay(17)-pay(216)+pay(211)+pay(212))
            earnh=max(0d0,pay(86))+.9235d0*max(0d0,
     &         pay(216)+pay(214)+pay(215))
         endif
         call wicouple(pay,earnw,earnh)
         twocrd=twn(.03*min(earnh,earnw),0d0,480d0)
      else
         twocrd=0d0
      endif

c Itemized Deduction Tax Credit
c Schedule 1 line 2 includes Schedule A investment interest.
      health=c(20)
      if(d(254).eq.1) health=c(230)
      gifts=max(0d0,giftded(d,c)-c(235))
      xitded=max(0d0,health+gifts+d(56)+c(236)-stded)
      xitcrd=.05*xitded

c Property Tax/Rent Credit
c Form 1 lines 16a and 16b share a $300 limit, $150 if separate.
      schoolmax=300d0/sep
c The saved property tax survives a federal standard deduction.
      prop=d51
      if(int(extnd(49)).eq.51) prop=0d0
      ptax=prop+.20*d(160)
      pcred=min(schoolmax,.12d0*prop)
      rcred=max(0d0,min(schoolmax-pcred,.024d0*d(160)))
      
c Credit for Child and Dependent Care Expenses
      if(in(law,2022,2023)) then 
        chcr=.5*c(176)
      elseif(law.ge.2024.and.d(2).ne.6) then
         chcrexpmax=10000d0*min(2,numlt(13,d))
c Schedule WI-2441 lines 7-9 use the federal earnings test.
         child=min(c(254),chcrexpmax)
c WI-2441 lines 10-11 use federal AGI and inclusive upper bounds.
c Line 10 copies it from Form 1040, before Schedule I (wischedi).
c Keep the statutory steps in both modes and stop at the 20% floor.
         filed=c
         filed(2)=c(232)
         filed(79)=c(233)
         filed(218)=c(234)
         careagi=cleanfagi(d,filed)
         tol=childtol(d,filed,law,.false.,0d0)
         careex=twn(careagi-15000d0-tol,0d0,30000d0)
         chr=.01d0*(35-ceiling(careex/2000d0))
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
c Form 1 uses the federal EIC qualifying-child count.
      numkids=int(d(225))
c A separate return cannot establish the federal living-apart
c exception with the available inputs. sep comes from d(3).
      if(numkids.le.0.or.sep.eq.2) then
         earncr=0d0
      elseif(numkids.eq.1) then 
         earncr=.04d0*c(59)
      elseif(numkids.eq.2) then 
         earncr=.11d0*c(59)
      elseif(numkids.ge.3) then
         earncr=.34d0*c(59)
      endif

c Schedule H, Wis. Stat. 71.52(1e),(6). As in witax77, add
c disqualified losses back but retain the Schedule SE deduction.
      call hhprofits(d,hd,pse)
      i49=int(extnd(49))
c A share is not a second source of household income. Keep the
c total and use the original split for loss floors and payroll.
      if(i49.eq.85.or.i49.eq.86) then
         hd(11)=d(11)
         hd(85:86)=d(85:86)
      elseif(i49.eq.216) then
         hd(216)=d(216)
         hd(17)=max(0d0,pse)+max(0d0,hd(216))
      endif
      hse=.5d0*c(175)
c Payroll precedes option 49. Recompute on signed earnings when
c pay is omitted or the spouse's separate amount can change.
      if(any(i49.eq.[11,17,85,86,211,212,214,215,216]).or.
     &   hd(216).ne.0d0) then
         pay=d
         if(in(i49,1,255)) pay(i49)=0d0
         pay(85:86)=hd(85:86)
         pay(11)=0d0
         pay(17)=0d0
         pay(216)=0d0
         pay(211)=pay(211)+pse
         pay(214)=pay(214)+hd(216)
         hc=c
         call sstax(pay,hc,law)
         hse=.5d0*hc(175)
      endif
c Option 86 supplies Schedule E in place of its components.
      if(extnd(86).gt.0d0) then
         hd(73:78)=0d0
         hd(79)=max(0d0,c(8))
         hd(213)=0d0
      endif
c Include maintenance and taxable adjustments as in 2022.
      hd(70)=hd(70)+hd(18)
      hy=hhincome(hd)-eicdiv()/stflate(d)+max(0d0,hd(21))
     &   +hd(24)+sum(hd(72:78))-hd(26)-hd(27)-hd(30)-hd(62)-hse
      if(extnd(88).gt.0d0) hy=wihdollar(hy,
     &   64d0*epsilon(1d0)*(abs(hy)+abs(hse)))
      is62=(d(205).ge.62d0).or.(d(206).ge.62d0)
      iselig=wihage(d).and.(is62.or.c(37).gt.0d0)
      if(iselig) then
         propmax=1460 
c Schedule H line 13 uses net tax on the homestead.
         ptax=min(propmax,prop+.2*d(160))
         pos=(aif/aif22(2025))*8060
         pos=8060
         tablea=.08785*max(0d0,(hy-500*d(8)-pos))
         hcrd=max(0d0,.8*(ptax-tablea))
      else
         hcrd=0d0
      endif
      gcred=hcrd
      if(law.ge.2025.and.spec67) then
         statax=taxbc
      else
         credref=earncr+hcrd
         crednon=min(crednon,taxbc)
         statax=max(0d0,taxbc-crednon)-credref
         credit=crednon+credref
      endif

      rebate=0d0
      if(int(extnd(30)).eq.150) write(*,wi50)
      return

c The legacy return has already set taxinc in /calc/.
      entry wirates(d,law,statax)
      call wilegacy(law,msts(int(d(2))),taxinc,d,extnd(88),
     &              statax,rt)
      return

      contains

      subroutine wilegacy(law,m,y,d,form,tax,rt)
c Form 1 brackets in single (including heads), joint, separate order.
c 2000-08: Legislative Fiscal Bureau, Informational Paper 2,
c January 2009, Table 12.
      implicit double precision(a-h,o-z)
      dimension d(255),tab(3,5),tops(4,3,2000:2022)
      data tops/
     & 7790,15590,116890,0,10390,20780,155850,0,5200,10390,77930,0,
     & 8060,16130,116330,0,10750,21500,155100,0,5380,10750,77550,0,
     & 8280,16560,124200,0,11040,22080,165600,0,5520,11040,82800,0,
     & 8430,16860,126420,0,11240,22480,168560,0,5620,11240,84280,0,
     & 8610,17220,129150,0,11480,22960,172200,0,5740,11480,86100,0,
     & 8840,17680,132580,0,11780,23570,176770,0,5890,11780,88390,0,
     & 9160,18320,137410,0,12210,24430,183210,0,6110,12210,91600,0,
     & 9510,19020,142650,0,12680,25360,190210,0,6340,12680,95100,0,
     & 9700,19400,145460,0,12930,25860,193950,0,6470,12930,96980,0,
     & 10220,20440,153280,225000,13620,27250,
     & 204370,300000,6810,13620,102190,150000,
     & 10070,20130,151000,221660,13420,26850,
     & 201340,295550,6710,13420,100670,147770,
     & 10180,20360,152740,224210,13580,27150,
     & 203650,298940,6790,13580,101820,149470,
     & 10570,21130,158500,232660,14090,28180,
     & 211330,310210,7040,14090,105660,155110,
     & 10750,21490,236600,0,14330,28650,315460,0,7160,14330,157730,0,
     & 10910,21820,240190,0,14540,29090,320250,0,7270,14540,160130,0,
     & 11090,22190,244270,0,14790,29580,325700,0,7400,14790,162850,0,
     & 11120,22230,244750,0,14820,29640,326330,0,7410,14820,163170,0,
     & 11230,22470,247350,0,14980,29960,329810,0,7490,14980,164900,0,
     & 11450,22900,252150,0,15270,30540,336200,0,7630,15270,168100,0,
     & 11760,23520,258950,0,15680,31360,345270,0,7840,15680,172630,0,
     & 11970,23930,263480,0,15960,31910,351310,0,7980,15960,175660,0,
     & 12120,24250,266930,0,16160,32330,355910,0,8080,16160,177960,0,
     & 12760,25520,280950,0,17010,34030,374600,0,8510,17010,187300,0/
      n=4
      if(law.le.2008) then
         tab(2,1:4)=(/4.6d0,6.15d0,6.5d0,6.75d0/)
         if(law.eq.2000) tab(2,1:4)=(/4.73d0,6.33d0,6.55d0,6.75d0/)
      else if(law.le.2012) then
         n=5
         tab(2,:)=(/4.6d0,6.15d0,6.5d0,6.75d0,7.75d0/)
      else if(law.le.2018) then
         tab(2,1:4)=(/4d0,5.84d0,6.27d0,7.65d0/)
         if(law.eq.2013) tab(2,1)=4.4d0
      else if(law.eq.2019) then
         tab(2,1:4)=(/3.86d0,5.04d0,6.27d0,7.65d0/)
      else
         tab(2,1:4)=(/3.54d0,4.65d0,5.3d0,7.65d0/)
         if(law.eq.2020) tab(2,3)=6.27d0
      endif
c Convert successive marginal slices to worksheet subtractions.
      tab(1,1:n-1)=tops(1:n-1,m,law)
      tab(1,n)=1d20
      tab(3,1)=0d0
      do i=2,n
         tab(3,i)=tab(3,i-1)
     &      +tab(1,i-1)*(tab(2,i)-tab(2,i-1))/100d0
      enddo
      call wischedule(tab,n,y,d,form,tax,rt)
      end subroutine wilegacy

      subroutine wischedule(tab,n,y,d,form,tax,rt)
      implicit double precision(a-h,o-z)
      dimension tab(3,n),d(255)
c Inclusive tops. Compare cents so the added mill cannot change
c the bracket. Keep the marginal rate even on a table return.
      x=wcent(y,d)
      do i=1,n-1
         if(x.le.wcent(tab(1,i),d)+1d-6) exit
      enddo
      rt=tab(2,i)/100d0
      tax=y*rt-tab(3,i)
      if(form.le.0d0) return
c State inputs already use 2025 dollars for projected years.
      whole=anint(x+1d-7)
      if(whole.ge.100000d0) return
      if(whole.lt.20d0) then
         tax=0d0
         return
      else if(whole.lt.40d0) then
         mid=30
      else if(whole.lt.100d0) then
         mid=70
      else
         mid=100*int(whole/100d0)+50
      endif
      do i=1,n-1
         if(mid.le.tab(1,i)) exit
      enddo
      tax=anint(mid*tab(2,i)/100d0-tab(3,i)+1d-8)
      end subroutine wischedule
      end subroutine witax23

c Schedule I. Wisconsin doesn't limit business losses (section
c 461(l)). Take the disallowed loss off federal AGI, then refigure
c what depends on it: taxable Social Security, medical expenses,
c gifts and the earned income credit. All are in federal dollars.
      subroutine wischedi(d,c)
      implicit double precision (a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),v(255)
c Keep the filed return's AGI and benefits for the care credit.
      c(232)=c(2)
      c(233)=c(79)
      c(234)=c(218)
c Keep its medical deduction for the 1981-85 minimum tax. No state
c reads the federal payment that was in 225.
      c(225)=c(230)
      if(c(226).le.0d0) return
c These are federal rules, so option 79 doesn't move their year.
      lawf=int(d(101))
      v=d
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) v(i49)=0d0
      fagi=c(2)
      c(2)=c(2)-c(226)
      if(c(84).gt.0d0.and.c(227).eq.0d0) then
         m=int(v(2))
         prov=c(2)-c(79)+.5d0*c(84)
         call ssbenefits(lawf,m,c(84),prov,c(203),over,ss,slope)
         c(218)=over
         c(2)=c(2)-c(79)+ss
         c(79)=ss
      endif
      if(c(69).gt.0d0) c(69)=max(0d0,c(69)+c(2)-fagi)
      base=max(0d0,c(2))
      edical=max(0d0,sum(v(47:49))-.075d0*base)
      c(20)=edical
      c(230)=edical
      call stategifts(d,cash,asset)
      if(d(12).ne.0d0) base=max(0d0,c(2)-.001d0)
      if(lawf.eq.2021) then
         call giftelect(base,cash,asset)
      else
         call giftlimit(base,cash,asset,pc1,pc2)
      endif
      c(23)=cash+asset
c Self-employment losses count in full against earnings.
      earny=v(11)+v(17)+v(211)+v(214)+v(212)+v(215)-.5d0*c(175)
      nkids=int(d(225))
      call eiccalc(d,c,lawf,max(0d0,earny),earncr,rtbs,nkids,nkids,
     &             .false.,.true.,1d0,.true.)
      c(59)=earncr
      end

      logical function wiretlow(d,fagi,agimax)
c Is federal AGI below the limit for the $5,000 retirement
c subtraction? Test whole cents. Form 1 enters whole dollars, so
c option 88 rounds first, with a half dollar going up. Projected
c years round the return's own dollars.
      implicit none
      double precision d(255),fagi,agimax,test,flate,stflate,rndup
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical overcent
      flate=stflate(d)
c Round once, straight to cents or to dollars.
      if(int(extnd(88)).eq.1) then
         test=anint(rndup(fagi*flate))
      else
         test=anint(100d0*rndup(fagi*flate))/100d0
      endif
      wiretlow=overcent(agimax*flate,test)
      end
