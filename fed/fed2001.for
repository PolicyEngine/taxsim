c   ****************************************************************************
c   FEDERAL TAX LAW  2001
c   Modified 3/03/2005                    National Bureau of Economic Research
c   ****************************************************************************
c
c    ******************************************************************
c      Payroll Tax Calculator for tax Year 2001
c      Share of husband/wives wages gotten from data(201)
c      Payroll tax value returned by comnew(75)
c      Employer contributions are fully borne by employee
c    *******************************************************************
      subroutine sstax(data)
      implicit double precision (A-H,O-Z)
      dimension data(255)
      common /newshr/ comnew(255)
      common /ssa/
     &fica,fica1,fica2,oas,oas1, oas2,oasw1,oasw2,oasb1,oasb2,
     1share1,share2,hi,hi1,hi2, hiw1,hiw2,hib1,hib2,earn,
     2earn1,earn2,hmax,wages, wage1,wage2,owrate,obrate,hwrate,
     3hbrate
c  trate is the total tax rate (OASDI plus HI)
c  hrate is the HI rate
      data trate/.07650/
      data hrate/.0145/
c  Self Employment rates, strate is total tax rate, shrate is HI rate
      data strate/ .153/
      data shrate/ .029/
      data smax / 80400./
c
      share = data(201)
      share1 = 1.-share
      share2 = share
      wages = data(11)
      wage1 = wages*share1
      wage2 = wages*share2
      bus = max(0.0d0,data(17))
      bus1 = bus*share1
      bus2 = bus*share2
      earn = bus+wages
      earn1 = wage1+bus1
      earn2 = wage2+bus2
c
      oas1 = 0.
      oas2 = 0.
      hi1 = 0.
      hi2 = 0.
      owrate = 2.*(trate-hrate)
      obrate = strate-shrate
      hwrate = 2.*hrate
      hbrate = shrate
c
      r1o=0.
      r1h=0.
      r2o=0.
      r2h=0.
      if (wage1.ge.smax) then
         oasw1 = owrate*smax
         oas1 = oasw1
      elseif (earn1.ge.smax) then
         oasw1 = owrate*wage1
         oasb1 = obrate*(smax-wage1)
         oas1 = oasw1+oasb1
         if(wage1.lt.smax) r1o = owrate
      else
         oasw1 = owrate*wage1
         oasb1 = obrate*bus1
         oas1 = oasw1+oasb1
         r1o = owrate
      endif
      hiw1 = hwrate*wage1
      hib1 = hbrate*bus1
      hi1 = hiw1+hib1
      r1h = hwrate
c
      if (wage2.ge.smax) then
         oasw2 = owrate*smax
         oas2 = oasw2
      elseif (earn2.ge.smax) then
         oasw2 = owrate*wage2
         oasb2 = obrate*(smax-wage2)
         oas2 = oasw2+oasb2
         if(wage2.lt.smax) r2o = owrate
      else
         oasw2 = owrate*wage2
         oasb2 = obrate*bus2
         oas2 = oasw2+oasb2
         r2o = owrate
      endif
      hiw2 = hwrate*wage2
      hib2 = hbrate*bus2
      hi2 = hiw2+hib2
      r2h = hwrate
c
      oas = oas1+oas2
      hi  = hi1+hi2
      fica1 = oas1+hi1
      fica2 = oas2+hi2
      fica = oas+hi
      comnew(75)  = fica
      comnew(148)  = r1o+r1h
      comnew(149)  = r2o+r2h
      comnew(150)  = comnew(148)*share1+comnew(149)*share2
c
      return
      end
c
c ******************************************************************************
c ******************************************************************************
c   Tax year 2001
c ******************************************************************************
c ******************************************************************************
c
      subroutine law01(data)
      implicit double precision (A-H,O-Z)
      common /alm/ almsp,almr1,almr2
      common /schd/ xl36d,xl27d,xl22d
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,com7,schede,com9,retlim,
     1iralim,ira,kghlim,keogh,ltg, dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,com25,cded,com27,regtax,taxinc,deducp,
     3dedint,com32,com33,dedphs,exded, pref,earny,psinc,exphs,exclnt,
     4com41,com42,com43,com44,com45,com46,com47,calt,excl,altax,
     5com51,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,
     7addprf,rate,chr,statax,fica,com86,pretax,untax,ssagi,excess,
     8chcred,disab,amex,ssa,com85,earned,capinc,tamt1,tamt2,bp,
     9com91,com92,chcr1,com94,com95,tenpct,misc,alminc,almrat,regrat,
     &comadd(155)
c
      dimension data(255)
      dimension zbrack(3),bbrack(3)
      double precision iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg
      double precision life,hope,newcr,modagi
      integer datayr,sepret
      logical in
c
c    ***************************************************************************
c     EITC   Earned Income Tax Credit Parameters
c       crmax :  maximum eitc (adjusted for inflation)
c       ymax  :  beginning of eitc phaseout   (2001 levels are 2000 levels
c     phasein rate = rtbase         adjusted by assumed inflation
c       rtless:  phaseout rate = rtless        of 2 percent)
c    ***************************************************************************
c     (0=zero dependents,  1=one dependent,  2=two plus dependents)
c
      dimension  crmaxa(0:2),ymaxa(0:2)
      dimension rtbase(0:2), rtless(0:2)
      dimension amaxa(0:2)
c
      data crmaxa/  364., 2428., 4008. /
      data amaxa/  10710.,27450.,32121./
      data ymaxa/   5960.,13090.,13090./
      data rtbase/ .0765,.3400,.4000/
      data rtless/ .0765,.1598,.2106/
c
      data zbrmin/750./
      data exem / 2900./
c Maximum Child Care expenses for 1 kid
      data chcare /2400./
c Maximum child tax credit for 1 kid
      data chmax /600./
c Maximum Keogh
      data kghmax /30000./
c Maximum IRA
      data iramax /2000./
      data dy /2450./
      data zbrack/ 4550., 7600., 6650./
      data bbrack /1100.,900.,1100./
c Social Security Exclusion
      data ssexcs/25000./
      data ssexcm/32000./
c Rental Loss Phase-out
      data phren1 /100000./
      data phren2 /150000./
c Minimum Rental Loos
      data rloss/-25000./
c IRA Phase Out
      data phiram / 63000./
      data phiras / 43000./
c Itemized Deductions phase out
      data phas  /132950./
c Exemption Phase Out
      data exmphs/132950./
      data exmphm/199450./
      data exmphh/166200./
c Education credits phase-out
      data edphas /50000./
c Child Tax Credit Phase Out
      data phchtm /110000./
      data phchts /75000./
c ALMTAX calculations data
      data excls/35750./
      data exclm/49000./
      data phalms/112500./
      data phalmm/150000./
c initialization
      xl36d = 0
      xl27d = 0
      xl22d = 0
      sepret = data(03)
      datayr = int(data(103))
      earned = data(11)+max(0.0d0,data(17))
      earny = data(11)+data(17)
      divnet = data(12)
c  Long Term CAPITAL GAINS
      gshort = data(68)
      glong = data(70)
      fullcg = gshort+glong
      ltg = 0.
      if(glong.gt.0..and.gshort.ge.0.) ltg = glong
      if(glong.gt.0..and.gshort.lt.0.) ltg = fullcg
      capgn = fullcg
      capgn = max(capgn,-3000.0d0/sepret)
c
      capinc = divnet+data(14)+min(0.0d0,data(17))+data(18)+data(19)+
     &         data(20)+data(21)+data(23)+data(24)+data(68)+data(70)+
     &         data(73)+data(74)+data(75)-data(76)+data(77)+
     &         data(79)+data(91)
c
c  Marital status
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)
c  Where MSTAT is data(02)
c       V1    is the value of Filing if single
c       V2    is the value of Filing if filing jointly
c       V3    is the value of Filing if head of household
c       V4    is the value of Filing if filing separately
c
      mstat = data(02)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
c  Schedule E is given without rent income or loss here
c
      schede = data(74)+data(75)+data(76)+data(77)+data(78)
      rent = data(73)
      if(rent.ge.0) schede = schede+rent
      untax = data(82)
      ti = capgn+data(11)+divnet+data(14)+data(20)+
     &            data(22)+data(23)+data(72)+schede+data(17)+data(18)+
     &            data(21)+data(24)+data(19)+untax
c  Keoughs & ira
      retlim = max(0.0d0,.15*(data(17)+data(76)+data(21)))
      keogh = min(retlim,kghmax*data(7),data(28))
      wife =min(data(119),data(120))
      husb =max(data(119),data(120),earned-wife)
      husmax = min(husb,iramax)
      wifmax = min(wife,iramax)
      if (wifmax.lt.250.) wifmax = 250.
      if (data(2).eq.2.) iramax = husmax + wifmax
      ira = min(iramax,data(29))
c Other adjustments
      exagi = max(0.0d0,ti-15000.)
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      disab = min(data(25),dislim)
      amov = data(26)
      adjust = disab+keogh+data(30)+data(62)+data(124)+amov+data(27)
      adjust = adjust+.5*data(43)
      agi = ti-adjust
c
c  Passive loss limitations apply only to rental losses
c  Non-rental losses are considered allowable if reported by the SOI
c  Pensions in AGI:  data(20)+data(72)   Total pensions:  data(139), not used
c
c     Rental loss phaseout
c
      if(rent.lt.0) then
         phase1 = phren1/sepret
         phase2 = phren2/sepret
         rent = max(rloss/sepret,rent)
         if (agi.ge.phase2) rent = 0.
         if (agi.lt.phase2.and.agi.ge.phase1) then
            rent = rent*(phase2-agi)/(50000./sepret)
         endif
         ti = ti + rent
         agi = agi + rent
         schede = schede + rent
      endif
c Ssa in agi
      ssa = max(0.0d0,data(91))
      ssagi = 0.
      if (ssa.gt.0.) then
         ymod = agi+data(41)+.5*ssa
         ssexcl = 0.
         if(data(2).eq.2.or.data(2).eq.5) then
            ssexcl = ssexcm
         else if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
            ssexcl = ssexcs
         endif
         xlin9 = max(0.0d0,ymod-ssexcl)
         xlin11 = max(0.0d0,xlin9 -
     &    filing(mstat,9000.,12000.,9000.,0.))
         xlin13 = .5 *
     &        min(xlin9,filing(mstat,9000.,12000.,9000.,0.))
         xlin14 = min(xlin13, .5*ssa)
         ssagi = min(.85*ssa, xlin14 + .85*xlin11)
c Next formulas have economics sense
c           ssexcl1 =  ssexcl+filing(mstat,9000.,12000.,9000.,0.)
c           if(ymod.ge.ssexcl.and.ymod.le.ssexcl1) then
c            ssagi = .5*(ymod-ssexcl,ssa)
c           else if(ymod.gt.ssexcl1) then
c            ssagi = min(.85*(ymod-ssexcl1)+.5(ssexcl1-ssexcl),.85*ssa)
c           endif
         agi = agi+ssagi
      endif
c  Phaseout of ira
      if(data(2).eq.2.or.data(2).eq.5) then
        phira = phiram*data(7)
      else
        phira = phiras
      endif
      if (agi.gt.phira) then
         ira = 0.
      else
         if(phira-agi.lt.10000) ira = max(200.0d0,.2*(phira-agi))
         ira = min(earned,ira,iramax)
      endif
      agi = agi-ira
      adjust = adjust+ira
      agix = max(0.0d0,agi)
c Deductions
      cash = data(58)
      asset = data(59)+data(60)
      if (agi.lt.0.) then
         cash = 0.
         asset = 0.
      else
         if (cash.gt..5*agi) then
            cash = .5*agi
            asset = 0.
         else
            unchar = .5*agi - cash
            asset = min(asset,.3*agi,unchar)
            asset = max(0.0d0,asset)
         endif
      endif
      char = cash + asset
      misc = max(0.0d0,data(63))
      misc = max(0.0d0,misc-.02*agix)
      edical = data(47)+data(48)+data(49)
      edical = max(0.0d0,edical-.075*agix)
      casu = data(61)
      casu = max(0.0d0,casu-.1*agix)
c  Interest deduction
      persin = 0.
      busint = max(0.0d0,data(57)-persin)
      xid = max(0.0d0,divnet+data(14)+capgn)
      dedint = min(xid,busint)
      xmov = 0
      deduc1 = char+data(50)+data(51)+data(54)+data(56)+misc+busint+
     &         persin+data(66)+xmov
      dedint = data(56)+busint+persin
      deduc2 = casu+edical+data(53)
c deducp - total amount of item. deductions before phaseout.
c Needed for state tax calculator
      deducp = deduc1+deduc2
c Deductions phase-out indicator
      dedphs = 0
      dlim1 = .03*max(0.0d0,agi-phas/sepret)
      dlim2 = .8*max(0.0d0,deduc1-data(57)-data(168))
      dedphs = min(dlim1,dlim2)
      deduc1 = deduc1 - dedphs
      deduc = max(0.0d0,deduc1+deduc2)
      blind = data(09)+data(10)
      zbr= zbrack(nfile)/sepret+bbrack(nfile)*blind
c Zero bracket amount, includes calculations for dependent returns
      earnkd = data(11)+max(0.0d0,data(17)-data(124))+250.
      if (data(105).eq.1.)zbr = min(zbr,max(zbrmin,earnkd))
c Itemized Deductions
      cded = 0.
      yad = agi
      excess = 0.
c      if(data(4).eq.-1) zbr = 0.
c      if(data(4).eq.-2.or.data(4).eq.3) deduc = 0.
      if ((deduc.gt.zbr.and.data(4).ge.0).or.data(4).eq.-1) then
         cded = 1.
         yad = yad-deduc+zbr
         excess = deduc-zbr
      else
c        edical = 0.
         deduc = 0.
      endif
      exemps = data(7)+data(8)
      amex = exem*exemps
c No exemption for dependent returns
      if (data(105).eq.1.) amex = 0.
c Exemption phaseout
      ratio = 0.
      if(data(2).eq.4.or.data(2).eq.7) then
        exmphl = exmphh
      else if(data(2).eq.1) then
        exmphl = exmphs
      else
        exmphl = exmphm/sepret
      endif
      if (agi.gt.exmphl) then
         ratio = 0.02*max(0.0d0,(agi-exmphl)/(2500./sepret))
         amex = max(amex*(1.-ratio),0.0d0)
      endif
      amex = max(0.0d0,(1.-ratio)*amex)
      exphs=exem*exemps-amex
c taxable income
      if (data(105).ne.1.) then
        taxin1 = yad-amex-zbr
      else
        depstd = dstdea
        taxin1 = agi-min(zbr,max(depstd,earned+250.))
      endif
      taxinc = max(0.0d0,taxin1)
c Don't itemize unless this is a benefit
      if((cded.eq.1.and.taxinc.eq.0.and.agi-amex-zbr.lt.0).or.
     &             data(4).eq.-1) then
         cded = 0
         deduc= 0
         edical = 0
      endif
c Regular tax.  Use taxin3 to avoid changing the value of taxinc
c during tax table calculations.
      taxin3 = taxinc
      tax11=0.
      call tax01(taxin3,sepret,nfile,regrat,tax11,data,brac15,
     &                  regtax,taxng,taxltg,ltg)
      taxbc = max(0.0d0,tax11)
      if(taxin1.lt.0) regrat=0.
      rgrate = regrat*100
      addtax=0.
c Credits
c Child care credit
      child = min(data(64),chcare*min(data(8),2.0d0))
      if(data(2).eq.2)
     &child = max(0.0d0,min(child,data(85),data(86)))
      chr = .01*max(20.0d0,30.-max((agi- 9000.)/2000.,0.0d0))
      chcr = chr*child
c Elder credit
      elder = data(32)
      exagi = agi-10000./sepret
c     if (nfile.ne.2) exagi = agi-5000.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.*2.
      if (nfile.ne.2) goto 504
      eldlim = 3750.*2.
      if (data(9).eq.1.) eldlim = 2500.*2.
      if (sepret.eq.2.) eldlim = 1875.*2.
504   eldlim = 0.15*(eldlim-0.5*exagi)
      eldlim = max(eldlim,0.0d0)
      if (elder.gt.eldlim) elder = eldlim
c
c EARNED INCOME TAX CREDIT
c crmaxa = credit max      ymaxa = beginning of phaseout range
c rtbase = credit rate    rtless = phaseout rate
c ieic = 0, 1, or 2 dependents.
c
      earncr = 0.
      eic = min(data(8),2.0d0)
      ieic = int(max(0.0d0,min(eic,data(8)-data(107)-data(108))))
      modagi = agi
      if(capgn.lt.0) modagi = modagi - capgn
      if(schede.lt.0) modagi = modagi - schede
      if(data(17).lt.0) modagi = modagi - .75*data(17)
      if (modagi.ge.0.)then
         earncr=min(rtbase(ieic)*earned,crmaxa(ieic))
         if (modagi.gt.ymaxa(ieic).or.
     &           earned.gt.ymaxa(ieic)) then
            eicpo =  rtless(ieic)*max(0.0d0,
     &                max(modagi,earned)- ymaxa(ieic))
            earncr= min(earncr,max(0.0d0,crmaxa(ieic)- eicpo))
         endif
         if (modagi.gt.ymaxa(ieic)+
     &        crmaxa(ieic)/rtless(ieic).
     &         or.earned.gt.ymaxa(ieic)+
     &        crmaxa(ieic)/rtless(ieic))  earncr = 0.
         if ((modagi.gt.amaxa(ieic)+20.or.
     &        earned.gt.amaxa(ieic)+20).and.earncr.gt.10) then
c        stop 144
         endif
         if(data(93).lt.0) earncr = 0.
c Disqualified Income
         disqy =  max(0.0d0,capgn)+data(12)+data(14)+max(0.0d0,schede)
         dylim = dy
         if(disqy.gt.dylim) earncr = 0.
c EITC only for people under the age of 65
         if(data(9).gt.0) earncr = 0.
       endif
c
c  New credits from TRA97
c   Child Tax Credit, Additional Child Tax Credit, and Education Credits
c   Education credit
c      educred incorporates non-refundability and stacking rules
c      (older credits applied first, child tax & education credits last)
c   Nonrefundability limits are apportioned evenly between Child and
c      Education credits whenever stacking becomes an issue.
c
      xlin10 = max(0.0d0,taxbc-chcr-elder)
      ideps=data(208)
c Accelerated Increase in Child Tax Credit
      precrd = chmax*ideps
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
        cphase = phchts
      else
        cphase = phchtm/sepret
      endif
      if (agi.gt.cphase) then
         excess = agi-cphase
         reduc = (excess/1000.)*50.
         precrd = max(0.0d0,precrd-reduc)
      endif
      chcred = min(precrd,xlin10)
c education credit
      hope = 0.
      life = .2*data(144)
      if(data(110).gt.0) then
         if(data(143)/data(110).le.1000.) then
             hope = data(143)
         else
             hope = (data(143)+1000*data(110))/2.
         endif
      endif
      edcred = hope+life
      if (agi.ge.edphas*data(7).or.data(03).eq.2.) then
            edcred = 0.
      elseif (agi.lt.edphas*data(7).and.
     &          edphas*data(7)-agi.lt.10000*data(7)) then
            edcred = edcred*(edphas*data(7) - agi)/(10000.*data(07))
      endif
c  Stacking Credits: old credits first, child and education credits last
      newcr = edcred+chcred
      oldcr = chcr+elder+data(33)+data(35)+data(37)+data(40)
      totcr = newcr+oldcr
c
      if (taxbc.lt.oldcr) then
         chcred = 0.
         edcred = 0.
         hope = 0.
         life = 0.
      endif
      if (taxbc.ge.oldcr.and.taxbc.lt.totcr) then
         split = (taxbc-oldcr)/newcr
         chcred = split*chcred
         edcred = split*edcred
         hope = split*hope
         life = split*life
      endif
      credit = oldcr+chcred+edcred
c Alternative Minimum Tax
      almtax = 0.
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
         excl = excls
         phase = phalms
      else
         excl = exclm/sepret
         phase = phalmm/sepret
      endif
      if(cded.eq.1) then
          addprf = data(50)+data(51)+misc+min(.025*agix,edical)-
     &    data(22)+data(81)
          alminy = max(0.0d0,agi - deduc - dedphs+data(116)+ addprf)
      else
         if(data(4).eq.3) then
          addprf = data(81)
          alminy = max(0.0d0,agi -data(153)-data(116) +addprf)
         else
          addprf = zbr - data(22)+data(81)
          alminy = max(0.0d0,agi + data(116)+ addprf)
         endif
      endif
      pref = max(0.0d0,addprf-zbr)
c Exclusion Phase-out
      phaout = .25*max(0.0d0,alminy-phase)
      exclnt = max(0.0d0,excl-phaout)
      alminc = max(0.0d0,alminy-exclnt)
c
      if(alminc-ltg.gt.almsp/sepret) then
            almrat = almr2
            almbak = (almr2-almr1)*almsp/sepret
      else
            almrat = almr1
            almbak = 0.
      endif
c  Starting in 1997, tax capital gains for purposes of the minimum tax
c  at no more than 20%.  We ignore the 10% rate due to complexity and
c  low probability that anyone will benefit from this rate
c
c        xl36d = max(0.0d0,
c    &      min(taxinc,brac15)-max(0.0d0,taxinc-ltg))
c        xl38al= max(0.0d0,min(alminc,ltg,xl36d))
c        xl42al= max(0.0d0,min(ltg,alminc)-xl38al)
c        tamt1= max(0.0d0,almrat*(alminc-ltg)-almbak)
c
c        xl38al = min(alminc,data(164),xl36d)
      xl38al = min(alminc,xl27d,xl36d)
      xl42al = max(0.0d0,min(xl27d,alminc)-xl38al)
      nongan = max(0.0d0,alminc - min(xl27d + data(115),xl22d))
      xl46al = max(0.0d0,alminc-nongan-xl38al-xl42al)
      tamt1= max(0.0d0,almrat*nongan-almbak)

      cgrat1 = .1
      cgrate = .2
      tamt2= cgrat1*xl38al + cgrate*xl42al + .25*xl46al
      tamt = tamt1+tamt2
      tamt = max(0.0d0,tamt-data(163))
      almtax = max(0.0d0,tamt-max(taxbc-data(34),0.0d0))
c  Child Tax Credit is refundable to the extent
c  of 10 percent of earned income in excess of $10,000
      chcr1 = 0.
      tenpct = max(0.0d0,0.1*(earned-10000.))
      chcr1 = min(precrd-chcred,tenpct)
      if(ideps.gt.2.and.tenpct.lt.precrd-chcred)
     &  chcr1 = min(precrd-chcred,max(tenpct,max(0.0d0,ssmtax-earncr)))
      credit = credit+data(34)
      if(taxbc+almtax.le.credit) credit = taxbc +almtax
      taxaft = taxbc+almtax-credit
      tax = taxaft-earncr-chcr1
c  taxsoi is the SOI definition of Total Tax, it does not include the
c  refundable portion of the EITC
c  data46 is computed other taxes, a residual
c
c (earncr-eitc) refundable part of Earned Income Credit
      eitc = earncr
      if (taxaft.le.eitc) eitc = taxaft
      taxsoi = taxaft - eitc
      pretax = max(regtax,almtax,(tax+credit+eitc+chcr1))
      crdnon=credit
      taxnon=max(0.0d0,taxbc+almtax-crdnon)
c
      return
      end
c   ****************************************************************************
c      TRA2001
c   ****************************************************************************
c
      subroutine tax01 (taxinc,sepret,nfile,rate,tax,data,brac15,
     &                  regtax,taxng,taxltg,cglong)
      implicit double precision (A-H,O-Z)
      dimension data(255)
      common/newshr/comnew(255)
      common /schd/ xl36d,xl27d,xl22d
      dimension ibeg(3),toptab(21),tmrtab(21)
      integer sepret
      data ibeg /15,1,8/
      data topt2 /12000./
      data topt3 /45200./
      data topt4 /109250./
      data topt5 /166500./
      data topta /297350./
      data toptb /1.e29/
      data topt9 /10000./
      data topt10 /36250./
      data topt11 /93650./
      data topt12 /151650./
      data topt16 /6000./
      data topt17 /27050./
      data topt18 /65550./
      data topt19 /136750./
      data tmrt2 / .1/
      data tmrt3 / .15/
      data tmrt4 / .275/
      data tmrt5 / .305/
      data tmrt6 / .355/
      data tmrt7 / .391/
      at28 = 0.
      do 12 i=1,21
      toptab(i) = 0.
12    tmrtab(i) = 0.
      if(data(2).eq.2.or.data(2).eq.5.or.data(3).eq.2) then
         toptab(2) = topt2
         toptab(3) = topt3
         toptab(4) = topt4
         toptab(5) = topt5
      else if(data(2).eq.1) then
         toptab(16) = topt16
         toptab(17) = topt17
         toptab(18) = topt18
         toptab(19) = topt19
      else
         toptab(9) = topt9
         toptab(10) = topt10
         toptab(11) = topt11
         toptab(12) = topt12
      endif
      do 13 i= 2,16,7
13      tmrtab(i) = tmrt2
      do 14 i= 3,17,7
14      tmrtab(i) = tmrt3
      do 15 i= 4,18,7
15      tmrtab(i) = tmrt4
      do 16 i= 5,19,7
16      tmrtab(i) = tmrt5
      do 17 i= 6,20,7
        toptab(i) = topta
17      tmrtab(i) = tmrt6
      do 18 i= 7,21,7
        toptab(i) = toptb
18      tmrtab(i) = tmrt7
      acc = 0.
c
      cglong = max(0.0d0,cglong-data(138)-data(115))
      taxin9 = max(0.0d0,taxinc-cglong)
c
      itab = ibeg(nfile)
      faster = taxinc*sepret
101   itab = itab+1
      if (faster.le.toptab(itab)) goto 100
      rate = tmrtab(itab)
      acc = acc+rate*(toptab(itab)-toptab(itab-1))
      goto 101
100   continue
      regrat = tmrtab(itab)
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret
      bp = toptab(itab-1)
      if(taxinc.le.0) regrat = 0.
      if(regtax.le.0) regtax = 0.
c
      acc = 0.
      itab = ibeg(nfile)
      faster = taxin9*sepret
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      rate = tmrtab(itab)
      if(rate.eq..28) at28 = (faster-toptab(itab-1))/sepret
      acc = acc+rate*(toptab(itab)-toptab(itab-1))
      goto 10
200   continue
      rate = tmrtab(itab)
      if(rate.eq..28) at28 = (faster-toptab(itab-1))/sepret
      taxng = (acc+rate*(faster-toptab(itab-1)))/sepret
      bpng = toptab(itab-1)
      if(taxin9.le.0) rate = 0.
      if(taxng.le.0) taxng = 0.

c  if rate eq .15, then taxin9 is below the 15% bracket
c
      taxltg = 0.
      if(taxinc.gt.0.and.cglong.gt.0) then
       if(data(2).eq.1) then
          brac15=toptab(17)
       else if(data(2).eq.4.or.data(2).eq.7) then
          brac15=toptab(10)
       else
          brac15=toptab(3)/sepret
       endif
       cgrat1 = .1
       cgrate = .2
        taxltg=cgrat1*(max(0.0d0,min(taxinc,brac15)-taxin9))+
     & cgrate*max(0.0d0,
     &(min(taxinc,cglong)-max(0.0d0,min(taxinc,brac15)-taxin9)))+
     &.25*data(115)
c
ccccccc
       call schd97(data,taxinc,brac15,xl32,taxltg)
       faster = xl32*sepret
       acc = 0.
       itab = ibeg(nfile)
1000   itab = itab+1
       if (faster.le.toptab(itab)) goto 2000
       rate = tmrtab(itab)
       acc = acc+rate*(toptab(itab)-toptab(itab-1))
       goto 1000
2000   continue
       rate = tmrtab(itab)
       taxng = (acc+rate*(faster-toptab(itab-1)))/sepret
       if(taxng.le.0) rate=0.
ccccccc
      endif
c
      if(regtax.lt.taxng+taxltg) then
         tax = regtax
      else
         tax = taxng+taxltg
         bp = bpng
      endif
      comnew(96) =regtax-tax
      comnew(90) = bp
      comnew(145) = at28
c
      return
      end
c
c   ****************************************************************************
c    Functions
c   ****************************************************************************
c
c  twn returns upper bound, lower bound or actual value ("a")
c  if actual value falls between the two bounds
c
      double precision function twn(a,amin,amax)
      implicit double precision(A-H,O-Z)
      common /dindiv/ data(255)
      if (amin.gt.amax) write(6,100) a,amin,amax,data(100),data(6)
100   format(' Error in TWN',5G12.5)
      twn = max(amin,min(amax,a))
      return
      end
c
c    this function rounds down to next lowest $50
c
      double precision function trunc(value,modder)
      implicit double precision(A-H,O-Z)
      double precision value,modder
      trunc = value-mod(value,modder)
      return
      end
c
c     This function returns appropriate values based on marital status.
c     First variable is MARITAL STATUS [data(02]
c     Second variable is value for filing as a SINGLE
c     Third variable is value for filing JOINTLY
c     Fourth variable is value for filing as HEAD of HOUSEHOLD
c     Fifth variable is value for filing MARRIED but SEPARATELY
c
      double precision function filing(mstat,single,joint,hoh,separ)
      implicit double precision (A-H,O-Z)
      real single,joint,hoh,separ
      integer mstat
      filing = single
      if (mstat.eq.2.or.mstat.eq.5) filing = joint
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh
      if (mstat.eq.3.or.mstat.eq.6) filing = separ
      return
      end
c
c  initialization comnew
c
      block data comout
      implicit double precision (A-H,O-Z)
      common /newshr/ comnew(255)
      data comnew/255*1.0d0/
c
      end
c
c  parameter initialization for AMT
c
      block data almdat
      implicit double precision (A-H,O-Z)
      common /alm/ almsp,almr1,almr2
      data almsp/175000./
c almr1 - lower rate
      data almr1/.26/
c almr2 - higher rate
      data almr2/.28/
c
      end
c
      subroutine schd97(data,taxinc,brac15,xl32,taxltg)
      implicit double precision (A-H,O-Z)
c This code reflects lines from SchD Tax Computation  using Maximum
c Capital Gains Rates
      common /schd/ xl36,xl27,xl22
      dimension data(255)
c lines 20-32 for non-gain taxable income
c line 20:Long-Term Gain in AGI
      xl20 = max(0.0d0,min(data(70),data(70)+data(68)))
c line 22:Long-Term Gain in AGI less Investment Interest Deduction
      xl22 = max(0.0d0,xl20 - data(138))
c
      xl23 = max(0.0d0,data(68) + data(117))
c line 24:Allow Short-Term Loss against LT Gains at 28% rate
      xl24 = max(0.0d0,min(data(117),xl23))
c line 26: 1250 Gain + allowed lt28
      xl26 = data(115) + xl24
      xl27 = max(0.0d0,xl22 - xl26)
c line 28: non-ltgain taxablr income
      xl28 = max(0.0d0,taxinc - xl27)
      xl29 = min(taxinc,brac15)
      xl30 = min(xl28,xl29)
      xl31 = max(0.0d0,taxinc - xl22)
      xl32 = max(xl30,xl31)
c lines 36-50 for gain taxable income
      xl36 = max(0.0d0,xl29 - xl28)
c 10% tax
      tax10 = .1*xl36
      xl38 = min(taxinc,xl27)
      xl40 = xl38 - xl36
c 20% tax
      schd20 = .2*xl40
      xl42 = min(data(115),xl22)
      xl43 = xl22 + xl32
      xl45 = max(0.0d0,xl43 - taxinc)
      xl46 = max(0.0d0,xl42 - xl45)
c 25% tax
      schd25 = .25*xl46
      xl50 = taxinc - (xl32 + xl36 + xl40 + xl46)
c 28% tax
      schd28 = .28*xl50
      taxltg = tax10 + schd20 + schd25 + schd28
      return
      end
