
c
c   ****************************************************************************
c
c   FEDERAL TAX LAW  1960 to 1999            last modified 08/26/1999
c   by Andy Mitrusi, Inna Shapiro, et al
c   National Bureau of Economic Research
c
c    New for 1999:
c     - Two earner imputation
c     - Social Security payroll tax calculator (requires two earner imputation)
c     - Education Credit imputations (called within TRA86)
c
c   ****************************************************************************
c
      subroutine nlaw(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255)
      integer lawyr
      if (lawyr.lt.1960) then
        write (*,*) 'The value of LAWYR ',lawyr,' is out of bounds'
        write(*,*)  'Be sure that lawyr is properly initialized.'
        write (*,*) 'LAWYR must be at least 1960'
        write(*,*)  'NFILE is no longer used as an argument'
        write (*,*) 'The correct syntax is call NLAW(DATA,LAWYR)'
        stop 666
      endif
      if (lawyr.le.1978) call law60(data,lawyr)
      if (lawyr.ge.1979.and.lawyr.le.1986) call oldlaw(data,lawyr)
      if (lawyr.ge.1987) call tra86(data,lawyr)
c
      return
      end

c
c    *******************************************************************
c      Payroll Tax Calculator for tax Years 1960 to 1999
c      Depends of results of share from IMPUTE2
c      Employer contributions are fully borne by employee
c      1984 WILL BE FIXED AT A LATER DATE
c      Self Employment tax as an adjustment to AGI has to be
c         fixed for 1994, 1996, 1997, and 1999
c    *******************************************************************
c
      subroutine sstax(data,lawyr,share)
      dimension data(255)
      dimension ssmax(1960:1999),himax(1960:1999),trate(1960:1999)
      dimension hrate(1960:1999),strate(1960:1999),shrate(1960:1999)
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      data ssmax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300.,  53400.,  55500.,  57600.,  60600.,
     9  61200.,  62700.,  65400.,  68400.,  72600./
      data himax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300., 125000., 130200., 135000.,   9e29 ,
     9   9e29 ,   9e29 ,   9e29 ,   9e29 ,   9e29 /
c
c  trate is the total tax rate (OASDI plus HI)
c  hrate is the HI rate
c  note that in 1984, employer contribution was only 6.7%
c
      data trate/
     6  3.000, 3.000, 3.125, 3.625, 3.625,
     6  3.625, 4.200, 4.400, 4.400, 4.800,
     7  4.800, 5.200, 5.200, 5.850, 5.850,
     7  5.850, 5.850, 5.850, 6.050, 6.130,
     8  6.130, 6.650, 6.700, 6.700, 7.000,
     8  7.050, 7.150, 7.150, 7.510, 7.510,
     9  7.650, 7.650, 7.650, 7.650, 7.650,
     9  7.650, 7.650, 7.650, 7.650, 7.650/
      data hrate/
     6  0.000, 0.000, 0.000, 0.000, 0.000,
     6  0.000, 0.350, 0.500, 0.600, 0.600,
     7  0.600, 0.600, 0.600, 1.000, 0.900,
     7  0.900, 0.900, 0.900, 1.000, 1.050,
     8  1.050, 1.300, 1.300, 1.300, 1.300,
     8  1.350, 1.450, 1.450, 1.450, 1.450,
     9  1.450, 1.450, 1.450, 1.450, 1.450,
     9  1.450, 1.450, 1.450, 1.450, 1.450/
c
c  Self Employment rates, strate is total tax rate, shrate is HI rate
c  in 1984-1989, there was a non-refundable credit?
c  2.7%(1984), 2.3%(1985) and 2.0%(1986-9)
c
      data strate/
     6  4.500,  4.500,  4.700,  5.400,  5.400,
     6  5.400,  6.150,  6.400,  6.400,  6.900,
     7  6.900,  7.500,  7.500,  8.000,  7.900,
     7  7.900,  7.900,  7.900,  8.100,  8.100,
     8  8.100,  9.300,  9.350,  9.350, 11.300,
     8 11.800, 12.300, 12.300, 13.020, 13.020,
     9 15.300, 15.300, 15.300, 15.300, 15.300,
     9 15.300, 15.300, 15.300, 15.300, 15.300/
      data shrate/
     6  0.000, 0.000, 0.000, 0.000, 0.000,
     6  0.000, 0.350, 0.500, 0.600, 0.600,
     7  0.600, 0.600, 0.600, 1.000, 0.900,
     7  0.900, 0.900, 0.900, 1.000, 1.050,
     8  1.050, 1.300, 1.300, 1.300, 2.600,
     8  2.700, 2.900, 2.900, 2.900, 2.900,
     9  2.900, 2.900, 2.900, 2.900, 2.900,
     9  2.900, 2.900, 2.900, 2.900, 2.900/
c
c  Wages are allocated according to the "share" from Impute2
c
      bus = max(0.,data(17))
      busf = bus
      wages = data(11)
      wagef = wages
      earn = bus+wages
      earnf = earn
      bus1 = 0.
      bus2 = 0.
      wage1 = 0.
      wage2 = 0.
      earn1 = 0.
      earn2 = 0.
c
      fica = 0.
      fica1 = 0.
      fica2 = 0.
      fica1h = 0.
      fica2h = 0.
      ficaw = 0.
      ficab = 0.
      ficaw1 = 0.
      ficaw2 = 0.
      ficab1 = 0.
      ficab2 = 0.
c
c  Joint filers, 1 refers to higher earning spouse, 2 to lower earner
c
      if (data(02).eq.2.) then
         share1 = 1.-share
         share2 = share
         wage1 = wages*share1
         wage2 = wages*share2
         bus1 = bus*share1
         bus2 = bus*share2
         earn1 = wage1+bus1
         earn2 = wage2+bus2
         if (wage1.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn1.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*wage1
            ficab1 = 0.01*strate(lawyr)*(ssmax(lawyr)-wage1)
         else
            ficaw1 = 0.02*trate(lawyr)*wage1
            ficab1 = 0.01*strate(lawyr)*bus1
         endif
         if (wage1.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn1.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*wage1+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wage1)
         else
            fica1h = 0.02*hrate(lawyr)*wage1+0.01*shrate(lawyr)*bus1
         endif
         if (wage2.ge.ssmax(lawyr)) then
            ficaw2 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn2.ge.ssmax(lawyr)) then
            ficaw2 = 0.02*trate(lawyr)*wage2
            ficab2 = 0.01*strate(lawyr)*(ssmax(lawyr)-wage2)
         else
            ficaw2 = 0.02*trate(lawyr)*wage2
            ficab2 = 0.01*strate(lawyr)*bus2
         endif
         if (wage2.ge.himax(lawyr)) then
            fica2h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn2.ge.himax(lawyr)) then
            fica2h = 0.02*hrate(lawyr)*wage2+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wage2)
         else
            fica2h = 0.02*hrate(lawyr)*wage2+0.01*shrate(lawyr)*bus2
         endif
      endif
c
c  Single filers
c
      if (data(02).ne.2.) then
         share1 = 1.
         wage1 = wages
         bus1 = bus
         earn1 = wage1+bus1
         if (wages.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*ssmax(lawyr)
         elseif (earn.ge.ssmax(lawyr)) then
            ficaw1 = 0.02*trate(lawyr)*wages
            ficab1 = 0.01*strate(lawyr)*(ssmax(lawyr)-wages)
         else
            ficaw1 = 0.02*trate(lawyr)*wages
            ficab1 = 0.01*strate(lawyr)*bus
         endif
         if (wages.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*himax(lawyr)
         elseif (earn.ge.himax(lawyr)) then
            fica1h = 0.02*hrate(lawyr)*wages+
     &               0.01*shrate(lawyr)*(himax(lawyr)-wages)
         else
            fica1h = 0.02*hrate(lawyr)*wages+0.01*shrate(lawyr)*bus
         endif
      endif
      ficaw = ficaw1+ficaw2
      ficab = ficab1+ficab2
      fica1 = ficaw1+ficab1
      fica2 = ficaw2+ficab2
      fica = fica1+fica2
      ficah = fica1h+fica2h
c
      return
      end
c
c
c    ******************************************************************
c              1960 to 1979 Law   (1979 law is not used)
c    ******************************************************************
c
      subroutine law60(data,lawyr)
      dimension data(255)
      integer sepret, lawyr
      real kghlim,ira,keogh,ints,iralim,iramax
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
c  Marital status and sepret
c
      mstat=data(2)
      sepret=1
      nfile=2
      if(mstat.eq.1) then
        nfile=1
      elseif((mstat.eq.3).or.(mstat.eq.6)) then
        sepret=2
      elseif(mstat.eq.4.or.mstat.eq.7) then
        nfile=3
      endif
c
c   Taxable income
c
      div=data(12)
      if(div.gt.0.)then
        divexc=100.
        if((nfile.eq.2).and.(sepret.eq.1)) divexc=divexc*2.
        divexc=min(div,divexc)
        divnet=div-divexc
      else
        divnet=0.
      endif
c
      ints=data(14)
c
c  capgn- taxable capital gains and losses.  Schedule D.
c
      capded=0.
      caprat = 0.6
      if(lawyr.le.1978) caprat=0.5
      if(lawyr.ge.1978) clslim = -3000./sepret
      if(lawyr.eq.1977) clslim = -2000./sepret
      if(lawyr.le.1976) clslim=-1000./sepret
      fullcg = max(0.,data(68)+data(70))
      capgn = fullcg
      if(fullcg.gt.0.) then
        if(data(70).gt.0.) then
          capded=caprat*data(70)
          if(data(68).lt.0.) capded= max(0.,fullcg*caprat)
          capgn=fullcg-capded
        endif
      else
        if(data(70).lt.0.) capgn = 0.5*fullcg
        if((data(68).gt.0).and.(data(70).lt.0.))
     &    capgn=.5*data(70)+data(68)
        capgn = max(clslim,capgn)
      endif
c
c    schedule e income
c
      schede=data(72)+data(73)+data(74)+(data(75)-data(76))+
     &       (data(77)-data(78))+(data(79)-data(80))
c
c  ti - total income after exclusions
c
      ti=divnet+capgn+schede+data(11)+ints+
     &data(17)+(1.-caprat)*data(18)+
     &data(19)+data(20)+data(21)+data(22)+data(23)+data(24)
      earny = data(11)+max(0.,data(17))
      unearn = ti-earny
c
c  Adjustments to income 1960-79
c
      bus=data(17)+data(75)+data(79)-data(80)
      retlim=max(0.,.15*bus)
      kghlim=min(retlim,7500.)
      keogh=min(data(28),kghlim)
      if(lawyr.le.1974) then
        ira=0.
      else
        iramax=3000./sepret
        if (nfile.eq.2) iramax=iramax/2.
        busnet=max(0.,bus-keogh)
        iralim=min(data(11)+busnet,iramax)
        ira=min(data(29),iralim)
      endif
c
      preagi = divnet+capgn+schede+data(11)+ints+data(17)+data(18)+
     &         data(19)+data(20)+data(21)+data(22)+data(23)+data(24)-
     &           (ira+data(26)+data(27)+keogh+data(30)-data(62))
      exagi  = max(0.,preagi - 15000.)
      dislim = max(0.,5200. - exagi)
      disab  = min(dislim,data(25))
      adjust=ira+data(25)+data(26)+data(27)+keogh+data(30)+data(62)
c
c   AGI - ADJUSTED GROSS INCOME
c
      agi = ti-adjust
      agix = max(0.,agi)
c
c   ITEMIZED DEDUCTIONS SCHEDULE A
c           MEDICAL
c
      drugs = max(0.,data(48)-.01*agix)
      hins = min(150.,.5*data(47))
      edical = max(0.,drugs+data(47)-hins+data(49)-.03*agix)
      edical=edical+hins
      if ((lawyr.ge.1972.and.lawyr.le.1975).or.
     &    (lawyr.ge.1977.and.lawyr.le.1979).or.
     &    (lawyr.eq.1969).or.(lawyr.le.1966).or.(lawyr.eq.1970)) then
        edical=data(49)
      endif
c
c    CHARITY
c
      unchar = 0.
      cash = data(58)
      asset=data(59)+data(60)
      if(agi.lt.0) then
        cash = 0.
        asset = 0.
      else
        if(cash.gt..5*agi) then
          cash = 0.5*agi
          asset = 0.
        else
          unchar = 0.5*agi-cash
          asset = min(asset,0.3*agi,unchar)
          asset = max(0.,asset)
        endif
      endif
      char = cash+asset
c
c   CASUALTY OR THEFT LOSS
c
      cas = data(61)
      if(cas.gt.100.) cas = cas-100.
c
c  POLITICAL CONTRIBUTIONS
c
      polcon = min(50.,data(65))
      if((nfile.eq.2).and.(sepret.eq.2)) polcon = min(100.,data(65))
      dedint = data(56)+data(57)
      deduc=edical+polcon+char+data(50)+data(51)+data(52)+
     &data(53)+data(54)+data(55)+dedint+
     &cas+data(63)+data(66)+data(64)
      zitem = max(0.,deduc)
c   ZBR for [1977,1979]
      if(lawyr.eq.1978.or.lawyr.eq.1977) then
        zbr = 2200.
        if(nfile.eq.2) zbr = 3200./sepret
      endif
      if (lawyr.eq.1979) then
        zbr = 2300.
        if(nfile.eq.2) zbr = 3400./sepret
      endif
c
c   Standard deductions for 1960-1976
c
      exemps=data(7)+data(8)+data(9)+data(10)
      if (lawyr.eq.1976) then
        if(nfile.eq.2) then
          stded=max(min(2800./sepret,.16*agix),2100./sepret)
        else
          stded=max(min(2400.,.16*agix),1700.)
        endif
      elseif (lawyr.eq.1975) then
        if(nfile.eq.2)then
          stded=max(min(2600./sepret,.16*agix),1900./sepret)
        else
          stded=max(min(2300.,.16*agix),1600.)
        endif
      elseif((lawyr.le.1974).and.(lawyr.ge.1972)) then
        stded=max(min(2000./sepret,.15*agix),1300./sepret)
      elseif (lawyr.eq.1971) then
        stded=max(min(1500./sepret,.13*agix),1050./sepret)
      elseif (lawyr.eq.1970) then
        stded=1000./sepret
      elseif (lawyr.le.1969) then
        stded=max(min(1000./sepret,.10*agix),min(1000./sepret,
     &     200./sepret+100.*exemps))
      endif
c
c      Exemptions
c
      if((lawyr.le.1978).and.(lawyr.ge.1972)) then
        amex=750.*exemps
      else if(lawyr.eq.1971) then
        amex=675.*exemps
      else if(lawyr.eq.1970) then
        amex=625.*exemps
      else if(lawyr.le.1969) then
        amex=600.*exemps
      else
        amex=1000.*exemps
      endif
c
c  deduc calculated to be the greater of total allowed
c  itemized deductions or the standard deduction
c
      cded = 0.
      excess = 0.
      if (lawyr.ge.1977) then
        if (deduc.gt.zbr) then
          cded=1.
          excess = deduc - zbr
        endif
        add105 = 0.
        if (data(105).eq.1..and.unearn.ge.1000.) then
           tmp105 = earny
           if (cded.eq.1.) tmp105 = max(tmp105,deduc)
           add105 = max(0.,zbr-tmp105)
        endif
        yad = agi - deduc + zbr
        taxy = max(0.,agi - excess - amex + add105)
        taxinc = max(0., agi - excess -zbr -amex)
      else
        yad = agi - deduc
        if (deduc .gt. stded) then
          cded = 1
        else
          deduc=stded
          cded = 0
        endif
        taxinc = max(0.,agi-deduc-amex)
      endif
c
      if (lawyr.ge.1979) then
          gencr = 0.
      else
          gencr = max (35.*exemps, min(180.,.02*taxinc))
          if (sepret.eq.2) gencr = 35.* exemps
      endif
      if(lawyr.le.1970.and.sepret.eq.2) then
         nfile1 = 1
      else
         nfile1 = nfile
      endif
c
c  Tax table calls
c
      if (lawyr .le. 1963)
     &    call tax62(regtax,regrat,nfile1,sepret,taxinc)
      if (lawyr.eq.1964)
     &    call tax64(regtax,regrat,nfile1,sepret,taxinc)
      if (lawyr.ge.1965.and.lawyr.le.1970)
     &    call tax70(regtax,regrat,nfile1,sepret,taxinc)
      if ((lawyr.ge.1971).and.(lawyr.le.1976))
     &    call tax74(regtax,regrat,nfile1,sepret,taxinc)
      if(lawyr.eq.1977.or.lawyr.eq.1978)
     &    call regtax77(regtax,regrat,nfile1,sepret,taxy)
      if(lawyr.eq.1979)
     &    call regtax79(regtax,regrat,nfile1,sepret,taxy)
      taxbc  =  regtax
      rate   =  regrat
c
c   Alternative computation of tax (for capital gains)
c   (Schedule D Tax)
c
      acgtax = -1.
      if (fullcg.gt.0..and.lawyr.le.1978) then
        cg1 = max(taxinc - capded,0.)
        if (lawyr.eq.1977.or.lawyr.eq.1978) then
            call regtax77(cgtx1,garb,nfile1,sepret,cg1)
        else if(lawyr.ge.1971.and.lawyr.le.1976) then
            call tax74   (cgtx1,garb,nfile1,sepret,cg1)
        else if(lawyr.ge.1965.and.lawyr.le.1970) then
            call tax70   (cgtx1,garb,nfile1,sepret,cg1)
        else if(lawyr.ge.1964) then
            call tax64   (cgtx1,garb,nfile1,sepret,cg1)
        else
            call tax62   (cgtx1,garb,nfile1,sepret,cg1)
        endif
        cgtx2 = .5*capded
        cgtx3 = 0.
c  Computation of cgtx3 and cgtx2 in Alternative Tax 1977 (Sch.D)
        if(lawyr.ge.1971.and.lawyr.le.1978) then
         if(lawyr.ge.1977) then
c  cgtx2 - line 27 part 4 Sch.D 1977
           cgtx2 = max(12500./sepret,cgtx2)
           if (capded * 2..le.50000./sepret) go to 424
           call regtax77(cgtx31,garb,nfile1,sepret,taxinc)
           call regtax77(cgtx32,garb,nfile1,sepret,cg1+25000./sepret)
c  Computation of cgtx3 in Alternative Tax  1975 (Sch.D)
         else
           subd = data(71)
           cg3  = max(taxinc,capded)
           if (subd.le.50000./sepret) go to 424
           subd = 50000./sepret
           call tax74   (cgtx31,garb,nfile1,sepret,cg3)
           call tax74   (cgtx32,garb,nfile1,sepret,cg1+subd*0.5)
         endif
        cgtx3  = cgtx31 - cgtx32
        endif
 424    acgtax = cgtx1 + cgtx2 + cgtx3
      endif
c
c  Preference Income
c
      if (lawyr.le.1978) then
        exded  = deduc - edical - data(62)-.6*agi
        if (exded.gt.agi*.4) exded = agi *.4
        if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
        pref = capded + data(18)+data(81)+data(82)+data(83)+
     &         data(84)+data(85)+data(86)+data(87)+exded
      endif
      if (lawyr.eq.1979) then
        prfded = 0.
        prfddy = 0.
        prfded = deduc - edical - data(61) - data(50)
        prfddy = agi -   edical - data(61) - data(50)
        prfddy = max(0.,prfddy)
        exded  = prfded - .6*prfddy
        if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
      endif
c
c  Maximum tax on earned income
c
      etax = -1.
      if (lawyr.le.1979.and.lawyr.ge.1965) then
        earny = data(94)
        if (earny.ge.0.) earny = data(11) + .3*(data(17)+data(75)+
     &      data(76)+data(77)+data(78)+data(79)+data(80))
        if (earny.lt.0.) earny = 0.
        psinc = earny +data(20)+data(72)
        if (sepret.eq.2) go to 444
        if (agi.ne.0.) go to 4422
        eratio = 1.0
        go to 4424
 4422   eratio = min((psinc-data(138))/agi,1.0)
        if (eratio.le.0..or.agi.le.0.) go to 444
 4424   eti = taxinc*eratio - pref
        if(nfile1.eq.1) then
            if(lawyr.le.1970) ebot = 26000.
            if(lawyr.ge.1971.and.lawyr.le.1976) ebot = 38000.
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 40200.
            if(lawyr.eq.1979) ebot = 41500.
            if(lawyr.le.1970) eacc =  9030.
            if(lawyr.ge.1971.and.lawyr.le.1978) eacc = 13290.
            if(lawyr.eq.1979) eacc = 13392.
        endif
        if (nfile1.eq.2) then
            if(lawyr.le.1976) ebot = 52000./sepret
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 55200./sepret
            if(lawyr.eq.1979) ebot = 60000./sepret
            if(lawyr.le.1978) eacc = 18060./sepret
            if(lawyr.eq.1979) eacc = 19678./sepret
        endif
        if (nfile1.eq.3) then
            if(lawyr.le.1976) ebot = 38000.
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 40200.
            if(lawyr.eq.1979) ebot = 44700.
            if(lawyr.le.1970) eacc = 13360.
            if(lawyr.ge.1971.and.lawyr.le.1978) eacc = 12240.
            if(lawyr.eq.1979) eacc = 13961.
        endif
        etop = eti - ebot
        if (etop.le.0.) go to 444
        if (lawyr.le.1970) call tax70(partax,z,nfile1,sepret,eti)
        if (lawyr.ge.1971.or.lawyr.le.1976) call tax74(partax,z,
     &    nfile1,sepret,eti)
        if (lawyr.eq.1977.or.lawyr.eq.1978) call regtax77(partax,z,
     &    nfile1,sepret,eti)
        if (lawyr.eq.1979) call regtax79(partax,z,nfile1,sepret,eti)
        etax = regtax - partax +0.5*etop +eacc
      endif
 444  continue
c
c   Income Averageing 1960-79
c
      if (lawyr.lt.1965)  go to 462
      if (data(96).lt.0.) go to 462
      avrinc = taxinc - .3*data(96)
      if (avrinc.lt.3000.) go to 462
c
c    Income Averageing  1965 - 1970 only
c
      if (lawyr.ge.1965.and.lawyr.le.1970) then
        call tax70(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call tax70(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c
c  Income Averageing 1971 - 1976 only
c
      if (lawyr.ge.1971.and.lawyr.le.1976) then
        call tax74(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call tax74(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c
c  Income Averageing 1977 - 1978 only
c
      if (lawyr.ge.1977.and.lawyr.le.1978) then
        call regtax77(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call regtax77(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c
c  Income Averageing 1979 only
c
      if (lawyr.eq.1979) then
        call regtax79(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call regtax79(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c
      avrtax = 4.*(atax1 - atax2) + atax1
      go to 464
 462  avrtax = -1.
 464  continue
c
c  Combine alternative tax
c        calt = 0 regtax
c             = 1 alternative tax on gains
c             = 2 maximum tax
c             = 3 (1) and (2)
c             = 4 average tax
c
      altax  = taxbc
      calt   = 0.
      acgsav = 0.
      if(acgtax.gt.0.) then
        acgsav  =  max(0.,regtax-acgtax)
        altax = regtax-acgsav
        calt    = 1.
      endif
      if (etax.gt.0.) then
        if (etax.lt.altax) then
            altax = etax
            calt  = 2.
        endif
        if (etax.lt.regtax.and.acgsav.gt.0.) then
            altax = etax - acgsav
            calt  = 3.
        endif
      endif
      if ( avrtax.gt.-1.and.avrtax.lt.altax) then
          altax = avrtax
          calt  = 4.
      endif
      tax = altax
c
c           Credits
c
c  Child care credit   chr = 20% for 1976-1979
c
      if (lawyr.ge.1976) then
          chmax = 0.
          if (data(08).eq.1) chmax = 2000.
          if (data(08).eq.2) chmax = 4000.
          chwage = max(0.,data(11)+data(17))
          child = min(chmax,chwage,data(64))
          chr = 0.2
          chcr = child * chr
      else
          chcr = 0
      endif
c
c   Limits for elderly
c
      if (lawyr.ge.1976) then
        exagi = agi - 10000./sepret
        if (nfile.eq.2) exagi = agi - 7500.
        if (exagi.lt.0) exagi = 0.
            eldlim = 2500.
        if ((nfile .eq. 2).and.(data(09).gt.1).and.(sepret.eq.1))
     &       eldlim = 3750.
        if ((nfile .eq. 2).and.(data(09).eq.1).and.(sepret.eq.2))
     &       eldlim = 1875.
        eldlim = .15*(eldlim - .5*exagi)
        if (eldlim.lt.0) eldlim = 0.
        elder = min(data(32),eldlim)
      else
        elder=0.
      endif
c
c   Credit for contributions to candidates for public office
c
      if (lawyr.ge.1972) then
         canlim =25.
         if(lawyr.eq.1979) canlim = 50.
         if (data(02).eq.2.) canlim = 2*canlim
         candid = min(canlim,data(35)/2)
      else
         candid = 0.
      endif
c
c  Other Credits
c
      invest =data(33)
      forgn  =data(34)
      win    =data(36)
      jobs   =data(37)
      energy =data(38)
c
      credit = chcr+candid+elder+gencr+win+energy+invest+forgn+jobs
      credit = max(0.,min(credit,tax))
c
      tax    = max(0.,tax-credit)
      taxaft = tax
c
c    Earned Income Credit
c
      earncr = 0.
      earny  = data(94)
      if (earny.le.0) earny = data(11) + .3*(data(17)+data(75)+
     &data(76)+data(77)+data(78)+data(79)+data(80))
      if(earny.lt.0) earny = 0.
c
      earncr = 0.
      if(mstat.ne.3.and.mstat.ne.6.and.data(8).gt.0..and.lawyr.ge.1975)
     *  call earn(400.,4000.,earny,.1,.1,earncr)
      if (data(5).eq.8) earncr = 0.
      if (data(105).eq.1) earncr = 0.
c
c  Minimum tax 1960-79
c
      almtax = 0.
      addmin = 0.
      offset = .5*(tax+data(39)+data(40)+data(42) - credit)
      if (offset.lt.10000./sepret) offset= 10000./sepret
        credm  = chcr + candid + elder + data(38)
        addmin = max (0.,(data(81)-offset)*.15-credm)
        if (lawyr.eq.1979) then
            alminy = agi-amex-excess-zbr+capded+exded+
     &               (1.-caprat)*data(18)
            almtax = .1*(max(alminy-20000.,0.))+
     &      .1*(max(alminy-60000.,0.))+
     &      .05*(max(alminy-100000.,0.))
            tax = tax +addmin
            if(almtax.gt.tax.and.almtax.gt.0.) then
              tax = almtax - min(data(34),almtax)
        endif
      endif
      if (lawyr.le.1978) tax = tax +addmin
      almtax = max(0.,tax - taxaft)
      almpay = 0.
      if (almtax.gt.0.) almpay = 1.
      eictax = max(0.,min(tax,earncr))
      taxsoi = tax - eictax
      tax    = tax -earncr
      pretax = max(regtax,altax,almtax,avrtax,(tax+earncr+credit))
      return
      end
c
c   Calculate regular taxes 1960-63
c
      subroutine tax62(tax,rate,nfile,sepret,taxinc)
      common /tab62/ ibeg(3),toptab(77),tmrtab(77),acctab(78)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c   Calculate regular taxes 1964
c
      subroutine tax64(tax,rate,nfile,sepret,taxinc)
      common /tab64/ ibeg(3),toptab(91),tmrtab(91),acctab(92)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c   Calculate regular taxes 1965-1970
c
      subroutine tax70(tax,rate,nfile,sepret,taxinc)
      common /tab70/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c   Calculate regular taxes 1971-1976
c
      subroutine tax74(tax,rate,nfile,sepret,taxinc)
      common /tab74/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret

      return
      end
c
c   Calculate regular taxes 1977-78
c
      subroutine regtax77(tax,rate,nfile,sepret,taxinc)
      common /law6077/ ibeg(3),toptab(89),tmrtab(89),acctab(90)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c   Calculate regular taxes 1979
c
      subroutine regtax79(tax,rate,nfile,sepret,taxinc)
      common /law6079/ ibeg(3),toptab(52),tmrtab(52),acctab(53)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c    *********************************************************************
c             1979 to 1986 Law
c    *********************************************************************
c
      subroutine oldlaw(data,lawyr)
      dimension data(255)
      real ints,iramax,iralim,ira,keogh,kghmax,kghlim
      real jobs,invest,uxemp1(7),uxemp2(7),trunc,temp
      integer nfile,lawyr,datayr
      logical in
      common /psubr/  xndx, xnd(11)
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      data uxemp1   /20000.,25000.,3*20000.,0.,20000./
      data uxemp2   /12000.,18000.,3*12000.,0.,12000./
c
      xndx = 1.
      if (lawyr.eq.1985) xndx = 1.04
      if (lawyr.eq.1986) xndx = 1.08
      if (lawyr.eq.1987) xndx = 1.10
      if (lawyr.eq.1988) xndx = 1.14
      if (lawyr.eq.1989) xndx = 1.24
c
      datayr = int(data(103))
      mstat = data(02)
      sepret = data(03)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
      div = data(12)
      ints = data(14)
      divexc = 100.
      if (data(2).eq.2.) divexc = 200.
      divexc = min(div,divexc)
      divnet = div-divexc
      if (lawyr.eq.1981) then
         divexc = 200.
         if (data(02).eq.2.) divexc = 400.
         divexc = min(div+ints,divexc)
         divnet = div+ints-divexc
         ints = 0.
      endif
c
c     Capital gains
c
      caprat = .6
      if (lawyr.le.1977) caprat = .5
      clslim = -2000./sepret
      if (lawyr.ge.1978) clslim = -3000./sepret
      capded = 0.
      fullcg = data(68)+data(70)
      if(datayr.gt.1986.and.datayr.lt.1989) fullcg=fullcg+data(90)
      capgn = fullcg
      if (fullcg.gt.0.) then
         if (data(70).gt.0.) then
            capded = data(70)*caprat
            if (data(68).lt.0.)
     &         capded = max(0.,(data(70)+data(68))*caprat)
            capgn = fullcg-capded
         endif
      else
         if (data(70).lt.0.) capgn = 0.5*fullcg
         if ((data(68).lt.0.).and.(data(70).lt.0.))
     &      capgn = data(68)+0.5*data(70)
         capgn = max(clslim,capgn)
      endif
c
c     Adjustments
c
      kghmax = 7500.
      if (in(lawyr,1982,1983)) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)-data(80)
      retlim = max(0.,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if (nfile.ne.2) iramax = iramax/2.
      busnet = max(0.,bus-keogh)
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
c
      schede = data(72)+data(73)+data(74)+(data(75)-data(76))+
     &            (data(77)-data(78))+(data(79)-data(80))
      preagi = divnet+capgn+schede+data(11)+ints+data(17)+data(18)+
     &            data(19)+data(20)+data(21)+data(22)+data(23)+
     &            data(24)-(ira+data(26)+data(27)+keogh+data(30)-
     &            data(62))
      disab = data(25)
      exagi = preagi-15000.
      if (exagi.lt.0.) exagi = 0.
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      if (disab.gt.dislim) disab = dislim
c
      twoded = 0.
      if (lawyr.ge.1982.and.data(02).eq.2.) then
         wife = min(data(85),data(86))
         twoded = min(3000.,.1*wife)
         if (lawyr.eq.1982) twoded = min(1500.,.05*wife)
      endif
      adjust = disab+ira+data(26)+data(27)+keogh+data(30)+data(62)+
     &            twoded
c
      ti = divnet+schede+data(11)+ints+data(17)+((1.-caprat)*
     &            data(18))+data(19)+data(20)+data(21)+data(22)+
     &            data(23)+data(24)
      earny =  data(11)+max(0.,data(17))
      unearn = ti-earny
c
      if (capgn.lt.0.) capgn = -min(-capgn,max(ti,0.))
      capded = max(0.,min(capded,ti+capgn))
      agi = ti-adjust+capgn
c
c     Unemployment compensation
c
      uxemp = uxemp1(mstat)
      if (lawyr.ge.1982) uxemp = uxemp2(mstat)
      untax = min(.5*max(data(82)+agi-uxemp,0.),data(82))
      if (lawyr.le.1978) untax = 0.
      agi = agi+untax
c
c     Ssa in agi
c
      ssagi = 0.
      ssa = max(0.,data(91))
      if (lawyr.ge.1984.and.ssa.gt.0.) then
         ssbase = agi+.5*ssa+twoded
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         ssbase = max(0.,ssbase-ssexcl)
         ssagi = min(.5*ssa,.5*ssbase)
         agi = agi+ssagi
      endif
c
c     Itemized deductions
c
      agix = max(0.,agi)
c
c     Medical
c
      drugs = data(48)-.01*agix
      if (drugs.lt.0.) drugs = 0.
      hins = .5*data(47)
      if (hins.gt.150.) hins = 150.
      if (lawyr.le.1982) edical = drugs+data(47)-hins+data(49)-.03*agix
      if (lawyr.ge.1983) edical = drugs+data(47)+data(49)-.05*agix
      if (edical.lt.0.) edical = 0.
      if (lawyr.le.1982) edical = edical+hins
c
c     Charity
c
      unchar = 0.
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
            asset = max(0.,asset)
         endif
      endif
      char = cash+asset
c
      polcon = min(100.,data(65))
      if (data(02).eq.2.) polcon = min(200.,data(65))
      if (lawyr.ge.1979) polcon = 0.
c
      deduc = edical+polcon+data(50)+data(51)+data(52)+
     &            data(53)+data(54)+data(55)+data(56)+data(57)+
     &            data(61)+data(63)+data(66)
      if (lawyr.le.1981) deduc = deduc+char
      zitem = max(0.,deduc)
      zbr = 2300.*xndx
      if (nfile.eq.2) zbr = (3400.*xndx)/sepret
      if (lawyr.le.1978) zbr = 2200.
      if (lawyr.le.1978.and.nfile.eq.2) zbr = 3200./sepret
c
c     Non-itemizer dedution for charitable contributions
c     1979-1981   no above the line contributions allowed
c     1982-1983   25% up to first $100 ($50 if sepret)
c     1984        25% up to first $300 ($150 if sepret)
c     1985        50% with no limit
c     1986        100%
c
      cded = 0.
      excess = 0.
      charni = 0.
      if (lawyr.le.1981) then
        if (deduc.gt.zbr) then
          cded = 1.
          excess = deduc-zbr
        else
          deduc = 0.
        endif
      else
        if (deduc.gt.zbr) then
           cded = 1.
           excess = deduc-zbr
           deduc = deduc+char
        else
          if (in(lawyr,1982,1983))
     &        charni = min(25./sepret,char)
          if (lawyr.eq.1984)
     &        charni = min(75./sepret,.25*char)
          if (lawyr.eq.1985) charni = .5*char
          if (lawyr.eq.1986) charni = char
          char = charni
          deduc = 0.
        endif
      endif
c
c  depended limitations
c
      add105 = 0.
      if (data(105).eq.1..and.unearn.ge.1000.) then
         tmp105 = earny
         if (cded.eq.1.) tmp105 = max(tmp105,deduc)
         add105 = max(0.,zbr-tmp105)
      endif
c
      exemps = data(7)+data(8)+data(9)+data(10)
      amex = 750.*exemps
      if (lawyr.ge.1979) amex = 1000.*exemps*xndx
      taxy = agi-excess-amex-charni+add105
      taxinc = agi-excess-amex-zbr-charni+add105
      if (taxy.lt.0.) taxy = 0.
      if (taxinc.lt.0.) taxinc = 0.
c
c     Regular tax
c
      if (lawyr.le.1978) call tax77(taxy,sepret,nfile,regrat,regtax)
      if (in(lawyr,1979,1981))
     &   call tax79(taxy,sepret,nfile,regrat,regtax,lawyr)
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.ge.1984) call tax84(taxy,sepret,nfile,regrat,regtax)
      tax = regtax
      rate = regrat
      addtax=0.
c
c     Alternative computation of tax (for capital gains)
c
      acgtax = -1.
      if (fullcg.gt.0..and.lawyr.le.1978) then
         cg1 = taxinc-capded
         if (cg1.lt.0.) cg1 = 0.
         call tax77(cg1,sepret,nfile,garb,cgtx1)
         cgtx2 = 0.5*capded
         cgtx3 = 0.
         if (capded*2.0.le.50000./sepret) goto 424
         subd = data(71)
         if (subd.lt.50000./sepret) subd = 50000./sepret
         if (subd.ge.capded*2.) goto 424
         cgtx2 = 0.25*subd
         cg3 = taxinc
         if (capded.gt.taxinc) cg3 = capded
         call tax77(cg3,sepret,nfile,garb,cgtx31)
         call tax77(cg1+subd*0.5,sepret,nfile,garb,cgtx32)
         cgtx3 = cgtx31-cgtx32
424      acgtax = cgtx1+cgtx2+cgtx3
      endif
c
c     Preference income
c
      pref = 0.
      if (lawyr.le.1978) then
         exded = deduc-edical-data(61)-.60*agi
         if (exded.gt.agi*.4) exded = agi*.4
         if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
         pref = capded+data(18)+data(81)+data(82)+data(83)+
     &               data(84)+data(85)+data(86)+data(87)+exded
      endif
c
      if (lawyr.ge.1979) then
         prfded = 0.
         prfddy = 0.
         prfded = deduc-edical-data(61)-data(50)
         prfddy = agi-edical-data(61)-data(50)
         prfddy = max(0.,prfddy)
         exded = prfded-0.6*prfddy
         if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
      endif
c
c     Maximum tax on earned income
c
      etax = -1.
      earny = max(data(94), data(11)+max(0.,data(17)))
      if (lawyr.le.1981) then
         if (earny.ge.0.) earny = data(11)+.3*(data(17)+data(75)+
     &      data(76)+data(77)+data(78)+data(79)+data(80))
         if (earny.lt.0.) earny = 0.
         psinc = earny+data(20)+data(72)
         if (sepret.eq.2.) goto 444
         if (agi.ne.0.) goto 4422
         eratio = 1.0
         goto 4424
4422     eratio = min((psinc-data(138))/agi,1.)
         if (eratio.le.0..or.agi.le.0.) goto 444
4424     eti = taxinc*eratio-pref
         if (nfile.eq.1) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 41500.
            if (lawyr.le.1978) eacc = 13290.
            if (lawyr.ge.1979) eacc = 13392.
         endif
         if (nfile.eq.2) then
            if (lawyr.eq.1977) ebot = 52000./sepret
            if (lawyr.eq.1978) ebot = 55200./sepret
            if (lawyr.ge.1979) ebot = 60000./sepret
            if (lawyr.le.1978) eacc = 18060./sepret
            if (lawyr.ge.1979) eacc = 19678./sepret
         endif
         if (nfile.eq.3) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 44700.
            if (lawyr.le.1978) eacc = 12240.
            if (lawyr.ge.1979) eacc = 13961.
         endif
         etop = eti-ebot
         if (etop.le.0.) go to 444
         if (lawyr.le.1978) call tax77(eti,sepret,nfile,z,partax)
         if (in(lawyr,1979,1981))
     &      call tax79(eti,sepret,nfile,z,partax,lawyr)
         if (lawyr.eq.1982) call tax82(eti,sepret,nfile,z,partax)
         if (lawyr.eq.1983) call tax83(eti,sepret,nfile,z,partax)
         if (lawyr.ge.1984) call tax84(eti,sepret,nfile,z,partax)
         etax = regtax-partax+0.5*etop+eacc
      endif
444   continue
c
c     Income averageing
c     Data(96): sum of taxinc for base period (4 years previous to 1984)
c     .3 is equal to 120%/4
c     .3*data(96) is 120% of average income in base period
c     avrinc      is excess of this period income over base
c     atax1       is tax on base plus .2 of excess for this year
c     atax2       is tax on base income
c     4*(atax1-atax2) is tax on excess spread over 4 years
      if (data(96).lt.0.) goto 462
      avrinc = taxinc-0.3*data(96)
      if (lawyr.ge.1979) avrinc = taxy-0.3*data(96)
      if (avrinc.le.3000.) goto 462
      if (lawyr.le.1978) then
         call tax77(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax77(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (in(lawyr,1979,1981)) then
         call tax79(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1,
     &      lawyr)
         call tax79(0.3*data(96),sepret,nfile,arate2,atax2,lawyr)
      endif
      if (lawyr.eq.1982) then
         call tax82(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax82(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.eq.1983) then
         call tax83(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax83(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.ge.1984) then
         call tax84(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax84(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      avrtax = 4.*(atax1-atax2)+atax1
      goto 464
462   avrtax = -1.
464   continue
c
c     Combine alternative taxes -- amended 2/27/98 by Dan Feenberg
c     This section selects the lowest among the following 5 alternative taxes
c        calt = 0 regtax                                  comnew(28)
c        calt = 1 alternative tax on gains     (acgtax)   comnew(45)
c        calt = 2 maximum tax on earned income (etax)     comnew(43)
c        calt = 3 (1) and (2)                  (altax3)   comnew(46)
c        calt = 4 average tax                  (avrtax)   comnew(47)
c        calt (combined alternative taxes indicator)      comnew(48)
c        altax (combined alternative taxes)               comnew(50)
c
      altax = regtax
      calt = 0.
      acgsav = 0.
      if(acgtax.gt.0.) then
         acgsav = max(0.,regtax-acgtax)
         altax = regtax - acgsav
         calt = 1
      endif
      if(etax.gt.0.) then
        if(etax.lt.altax) then
           altax = etax
           calt = 2
        endif
        if(etax.lt.regtax.and.acgsav.gt.0) then
           altax = etax - acgsav
           calt = 3
        endif
      endif
      if(avrtax.gt.-1..and.avrtax.lt.altax) then
         altax = avrtax
         calt = 4
      endif
      taxbc = altax
c
c     Credits:  general tax credit
c
      gencr = max(35.*exemps,min(180.,.02*taxinc))
      if (sepret.eq.2.) gencr = 35.*exemps
      if (lawyr.ge.1979) gencr = 0.
c
c     Child care credit
c
      chmax = 0.
      if (data(08).eq.1.) chmax = 2000.
      if (data(08).ge.2.) chmax = 4000.
      if (lawyr.ge.1982) chmax = 1.2*chmax
      chwage = max(0.,data(11)+data(17))
      child = min(chmax,chwage,data(64))
      chr = 0.2
      if (lawyr.ge.1982) then
         temp = trunc(agi,2000.)
         chr = 0.3-max((temp-8000.)/200000.,0.)
      endif
      chcr = max(0.,child*chr)
c
c     Limits for elderly
c
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-7500.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.
      if (nfile.eq.2) then
         eldlim = 3750.
         if (data(09).eq.1.) eldlim = 2500.
         if (sepret.eq.2.) eldlim = 1875.
      endif
      if (lawyr.ge.1984) eldlim = 2.*eldlim
      eldlim = 0.15*(eldlim-0.5*exagi)
      if (eldlim.lt.0.) eldlim = 0.
      elder = min(eldlim,data(32))
c
c     Polical campaign credit
c
      canlim = 25.
      if (lawyr.ge.1979) canlim = 50.
      if (data(02).eq.2.) canlim = 2.*canlim
      candid = min(canlim,data(35)/2.)
      if (polcon.eq.0.) candid = min(canlim,(data(65)+data(35))/2.)
c
      invest = data(33)
      forein = data(34)
      win = data(36)
      jobs = data(37)
      energy = data(38)
      if (lawyr.ge.1982) win = 0.
      if (lawyr.ge.1986) energy = 0.
      credit = chcr+candid+elder+gencr+win+energy+invest+forein+jobs
      credit = min(credit,taxbc)
c
c     Earned income credit
c
      earncr = 0.
      if(mstat.ne.3.and.mstat.ne.6.and.data(8).gt.0) then
        if (lawyr.le.1984) then
           call earn(500.,6000.,earny,.1,.125,earncr)
        else
           call earn(550.,6500.,earny,.1,.1222,earncr)
        endif
      else
        earncr=0.
      endif
      if (data(5).eq.8.) earncr = 0.
      if (data(105).eq.1.) earncr = 0.
      tax = taxbc-credit
      taxaft = tax
c
c     Minimum tax
c
      almtax = 0.
      addmin = 0.
      if (lawyr.le.1981) then
         offset = 0.50*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset)*.15-credm)
         if (lawyr.ge.1979) then
            alminy = agi-amex-excess-zbr+capded+exded+(1.-caprat)*
     &                  data(18)
            almtax = .10*(max(alminy-20000.,0.))+
     &                  .10*(max(alminy-60000.,0.))+
     &                  .05*(max(alminy-100000.,0.))
            tax = tax+addmin
            if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &         tax = almtax-min(forein,almtax)
         endif
         if (lawyr.le.1978) tax = tax+addmin
      endif
      if (lawyr.eq.1982) then
         offset = .5*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset-data(94))*.15-credm)
         tax = tax+addmin
         alminy = agi-excess-zbr-amex
c
c     Almoff is the amount of tax which credits can offset
c
         almoff = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         alminy = alminy + exded + capded + (1.-caprat)*data(18)
         almtax = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         almerr = almtax-min(almoff,credit-earncr-data(34))
         almerr = almtax-min(almerr,data(34))
         almerr = max(almerr,0.)
         if (almerr.gt.tax+earncr.and.almerr.gt.0.)
     &      tax = almerr-earncr
      endif
      if (lawyr.ge.1983) then
         offset = 30000.
         if (data(07).eq.2.) offset = 40000./sepret
         prfded = edical+char+data(61)+data(56)+data(57)
         pref = capded+data(81)+(1.-caprat)*data(18)
         altagi = agi
c        if (lawyr.ge.1984.and.data(94).gt.1.) altagi = data(95)
         alminy = altagi-prfded+capded+data(81)+(1.-caprat)*data(18)
         almtax = .2*max(0.,alminy-offset)
         if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &      tax = almtax - min(almtax,forein)
      endif
      almtax = max(0.,tax-taxaft)
      almpay = 0
      if(almtax.gt.0) almpay = 1
c
c  taxsoi is the SOI definition of Total Tax, does not include the refunded
c  portion of the EITC
c
      tax = tax + data(46)
      eictax = max(0.,min(tax,earncr))
      taxsoi = tax - eictax
      tax = tax - earncr
      pretax = max(regtax,altax,almtax,avrtax,(tax+earncr+credit))
      return
      end
c
c *****************************************************************************
c *****************************************************************************
c   Tax years 1986-2001, includes changes in the Tax Reform Acts of 1986 and 97
c   For 1999 brackets, we use projections from Commerce Clearing House
c   For 2000 brackets and beyond, we assume 3 percent inflation
c *****************************************************************************
c *****************************************************************************
c
      subroutine tra86(data,lawyr)
      common /psubr/  xndx,apars(10), xndx99
c
c  DO NOT MODIFY THIS COMMON BLOCK WITHOUT MOFIFYING OTHERS SIMILARLY
c
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,retire,retlim,
     1iralim,ira,kghlim,keogh,com15,  dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon,  cded,taxy,regtax,taxinc,small,
     3dedint,twoded,almpay,com34,exded,  pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi,  edcred,candid,credit,earncr,taxsoi,
     6reducy,offset,addmin,addtax,ti, com66,yad,exemps,alminy,almtax,
     7com71,rate,com73,com74,com75, xchild,pretax,untax,ssagi,excess,
     8com81,disab,amex,ssa,zitem, fica, earnf, ficaw, wagef, educ98,
     9hope,life,getho,getli,studa, studc,student,lifea,lifec,gethoa,
     &gethoc,chi18,chi19,chi20,chi21, chi22,chi23,ficab,busf,fica1,
     1earn1,fica2,earn2,ficaw1,wage1, ficaw2,wage2,ficab1,bus1,ficab2,
     2bus2,ficah,fica1h,fica2h,life1, life2,life3,life4,life18,life19,
     3life20,life21,life22,life23,ho18, ho19,ho20,ho21,ho22,adu1,
     4adu2,adu3,adu4,o65,chi17, populate,adults,children,adu0,edcredit,
     5chicred,comadd(104)
c
      dimension data(255),zbrack(7),zbr87(7),xndxa(1987:2001)
      dimension pinta(1987:1991),dstded(1987:2000)
      real iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg
      real life,life1,life2,life3,life4,life20,life21
      real life22,life23,hope
      integer nfile,datayr,lawyr
      logical in
c
c    *********************************************************************
c     EITC   Earned Income Tax Credit Parameters
c       crmax :  maximum eitc (adjusted for inflation)
c       ymax  :  beginning of eitc phaseout   (1999 levels = 1998 for now)
c       rtbase:  phasein rate = rtbase        (1999 levels = 1998 for now)
c       rtless:  phaseout rate = rtless       (1999 levels = 1998 for now)
c       (line1=0 dependents;  line2=1 dependents;  line3=2 dependents)
c    *********************************************************************
c
      dimension crmax(1987:1999,0:2),ymax(1987:1999,0:2)
      dimension rtbase(1987:1999,0:2),rtless(1987:1999,0:2)
      real line10
      data crmax
     &   /7*0., 306., 318., 331., 332., 341., 347.,
     &   851.,874.,910.,953.,1192.,1324.,1434.,2038.,2122.,2206.,2210.,
     &  2271.,2312.,
     &   851.,874.,910.,953.,1235.,1384.,1511.,2528.,3193.,3688.,
     &  3656.,3756.,3816./
      data ymax
     &  /7*0., 5000., 5200., 5410., 5450., 5600., 5600.,
     &   6920.,9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     &   11440.,11900., 11950., 12300., 12300.,
     &   6920.,9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     &   11440.,11900., 11950., 12300., 12300./
      data rtbase
     &  / 7*0.,                  6*.0765,
     &   .14,3*.14,.167,.176,.185,.26,5*.34,
     &   .14,3*.14,.1703,.184,.185,.30,.36,4*.40/
      data rtless
     & / 7*0.,                   6*.0765,
     & .1,3*.1,2*.126,.1321,6*.16,
     & .1,3*.1,2*.126,.1321,.1768,.2022,.2106,.2108,.2111,.2111/
      data iramax   /2000./
      data zbrack   /3000.,5000.,2500.,4400.,5000.,2500.,4400./
      data zbr87    /2540.,3760.,1880.,2540.,3760.,1880.,2540./
c
c  Inflation Indexing Parameters, estimates based on ratio of bracket amounts
c  for 2000, 2001 and later years, we use 3.0% to determine xndx
c
      data xndxa    /1.,1.,1.0414,1.0908,1.1435,1.2043,1.2406,1.2785,
     &1.3117,1.3471,1.36,1.397,1.421,1.463,1.507/
      data pinta    /.65,.40,.20,.10,.0/
      data dstded   /4*500.,550.,3*600.,3*650.,3*700./
      xndx = xndxa(lawyr)
      if (lawyr.ge.2002) xndx = xndxa(2001)*1.03**(lawyr-2001)
      sepret = data(03)
      datayr = int(data(103))
c
c  Marital status
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)
c  Where MSTAT is data(02)
c       V1    is the value of Filing if single
c       V2    is the value of Filing if filing jointly
c       V3    is the value of Filing if head of household
c       V4    is the value of Filing if filing separately
c
      if (data(2).lt.1..or.data(2).gt.7.) then
         write(10,*) data(2)
         data(2) = 1.
      endif
      mstat = data(02)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
c  Capital gains
c    1987-1996  Gains are treated as ordinary income with a top rate of
c                28 percent for long term gains
c    1997-2001  New preferential treatment:
c       -  long term gains have max rate of 20% after May 3, 1997
c          and 10% for those in 15% bracket
c       -  starting in 2001, gains have a max rate of 18%
c          (8% for 15% bracket) for assets held more than 5 years
c     for 1997, 1/3 of LTG changed to short
c     (imputation for transition year changes)
c     (Holding period of 18 months after Jun97
c      and collectibles are ignored.)
c
      gains = data(68)
      gainl = data(70)
      if (lawyr.eq.1997) then
         gains = gains + gainl/3.
         gainl = 2.*gainl/3.
      endif
c
      if (in(datayr,1981,1989)) then
         glong = gainl+data(90)
      else
         glong = gainl
      endif
      fullcg = gains+glong
      ltg = 0.
      if (lawyr.ge.1997.and.fullcg.gt.0.)
     *   ltg = max(0.,min(fullcg,gainl))
      capgn = fullcg
      capgn = max(capgn,-3000./sepret)
c
c
c     Limiting losses -- passive losses are included only for rental income
c                        all other items are allowable losses if negative
      bus = data(74)+data(77)-data(78)+data(79)-data(80)+
     &            data(75)-data(122)
      rent = data(73)
      divnet = data(12)
      untax = data(82)
      ti = capgn+data(11)+data(12)+data(14)+data(20)+
     &            data(22)+data(23)+data(72)+bus+data(17)+data(18)+
     &            data(21)+data(24)+data(19)+data(123)+data(82)
c
c     Rental loss phaseout
c
      agiaa = ti-data(30)-data(62)-data(113)-data(124)
      phase1 = 100000./sepret
      phase2 = 150000./sepret
      rneg = max(-25000./sepret,rent)
      if (agiaa.ge.phase2) rneg = 0.
      if (agiaa.lt.phase2.and.agiaa.ge.phase1)
     *              rneg = rneg*(phase2-agiaa)/(50000./sepret)
      if (rent.ge.0) ti = ti+rent
      if (rent.lt.0) then
        ti = ti+rneg
        rendis = rent-rneg
      else
        rendis=0.
      endif
      schede = bus + data(72) -data(122) - rendis
c
c     Keoughs & ira
c
      retlim = max(0.,.15*(data(11)+data(17)+data(76)))
      kghmax = 30000.
      keogh = min(retlim,kghmax,data(28))
      ira = 0.
c
      earny = data(11)+max(0.,data(17))
      earned = data(11)+data(17)
      wife = min(data(119),data(120))
      husb = max(data(119),data(120),earned-wife)
      husmax = min(husb,2000.)
      wifmax = min(wife,2000.)
      if (wifmax.lt.250.) wifmax = 250.
      iramax = 2000.
      if (data(02).eq.2.) iramax = husmax + wifmax
      ira = min(iramax,data(29))
c
c     Other adjustments
c
      exagi = max(0.,ti-15000.)
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      disab = min(data(25),dislim)
      amoving = data(26)
      if(lawyr.lt.1994) amoving = 0.
      adjust = disab+data(28)+data(30)+data(62)+data(124)+amoving
      adjust = adjust+0.5*data(43)
      agi = ti-adjust
c
c     Ssa in agi
c
      ssa = max(0.,data(91))
      ssagi = 0.
      if (ssa.gt.0.) then
         ymod = agi+data(41)+.5*ssa
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         if (lawyr.le.1993) ssagi = min(ssa,max(0.,ymod-ssexcl))*.5
         if (lawyr.ge.1994) then
             xlin9 = max(0.,ymod-ssexcl)
             xlin11 = max(0.,xlin9 -
     &       filing(mstat,9000.,12000.,9000.,0.))
             xlin13 = .5 * min(xlin9,xlin11)
             xlin14 = min(xlin13, .5*ssa)
             ssagi = min(.85*ssa, xlin14 + .85*xlin11)
         endif
         agi = agi+ssagi
      endif
c
765   format (3f7.0,f10.0,3f7.0,f12.0,2f7.0)
c
c     Phaseout of ira
c
      phase = filing(mstat,25000.,40000.,25000.,20000.)*xndx
      range = 10000.
      if (agi.gt.phase) then
         ira = ira*(1.-(agi-phase)/(range))
         if (ira.lt.0.) ira = 0.
      endif
      agi = agi-data(29)
      adjust = adjust+data(29)
      agix = max(0.,agi)
c
c     Deductions
c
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
            asset = max(0.,asset)
         endif
      endif
      char = cash + asset
      misc = data(27)+max(0.,data(63))
      misc = max(0.,misc-.02*agix)
      edical = data(47)+data(48)+data(49)
      edical = max(0.,edical-.075*agix)
      casu = data(61)
      casu = max(0.,casu-.1*agix)
c
c     Interest deduction
c
      persin = min(data(57),2000.)
      if (datayr.ge.1987) persin=data(121)
      if (lawyr.ge.1987.and.lawyr.lt.1991) then
         persin = pinta(lawyr)*persin
      else
         persin = 0.
      endif
      busint = max(0.,data(57)-persin)
      xid = max(0.,data(12)+data(14)+capgn)
      dedint = min(xid,busint)
      xmoving = data(26)
      if(lawyr.ge.1994) xmoving = 0
      deduc1 = char+data(50)+data(51)+data(56)+misc+busint+persin+
     &            data(66)+xmoving
      dedint = data(56)+busint+persin
      deduc2 = casu+edical+data(53)
c
c     Deduction phaseout  100,000   105,250   108,450   111,800
c                         1.1435    1.183     1.2406    1.2785
c
      dedphs = 0
      if (lawyr.ge.1991) then
         if (in(lawyr,1991,1996)) phase = (xndx/1.1435)*100000./sepret
         if (lawyr.eq.1997) phase = 121200./sepret
         if (lawyr.eq.1998) phase = 124500./sepret
         if (lawyr.eq.1999) phase = 126600./sepret
         if (lawyr.ge.2000) phase = xndx*(126600./sepret)
         dlim1 = .03*max(0.,agi-phase)
         dlim2 = .8*deduc1
         dedphs = min(dlim1,dlim2)
         deduc1 = deduc1 - dedphs
      endif
      deduc = deduc1+deduc2
c
      blind = data(09)+data(10)
      blind = 750.*blind*xndx
      blind = filing(mstat,blind,.8*blind,blind,blind)
      blind = trunc(blind,50.)
c
c   Zero bracket amount, includes calculations for dependent returns
c
      if (in(lawyr,1987,1996)) then
         zbr = trunc(zbrack(mstat)*xndx,50.)+blind
         if (lawyr.eq.1987) zbr = zbr87(mstat)+blind
         zbrmin = 500.
         if (lawyr.eq.1991) zbrmin = 550.
         if (lawyr.ge.1992) zbrmin = 600.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(5).eq.8..or.data(105).eq.1.)
     *      zbr = max(zbrmin,min(zbr,earnkd))
      endif
c
      if (lawyr.ge.1997) blind = data(09)+data(10)
      if (lawyr.eq.1997) then
         if (mstat.eq.1) zbr = 4150.+1000.*blind
         if (mstat.eq.2) zbr = 6900./sepret+800.*blind
         if (mstat.eq.3) zbr = 6050.+1000.*blind
      endif
c
      if (lawyr.eq.1998) then
         if (mstat.eq.1) zbr = 4250.+1050.*blind
         if (mstat.eq.2) zbr = 7100./sepret+850.*blind
         if (mstat.eq.3) zbr = 6250.+1050.*blind
      endif
c
      if (lawyr.eq.1999) then
         if (mstat.eq.1) zbr = 4300.+1050.*blind
         if (mstat.eq.2) zbr = 7200./sepret+850.*blind
         if (mstat.eq.3) zbr = 6350.+1050.*blind
      endif
c
      if (lawyr.ge.2000) then
         if (mstat.eq.1) zbr = trunc(xndx*4300.,50.)+1050.*blind
         if (mstat.eq.2) zbr = trunc(xndx*7200.,50.)/sepret+850.*blind
         if (mstat.eq.3) zbr = trunc(xndx*6350.,50.)+1050.*blind
      endif
      if (lawyr.ge.1997) then
         zbrmin = 650.
         if (lawyr.ge.1998) zbrmin = 700.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(5).eq.8..or.data(105).eq.1.)
     *       zbr = max(zbrmin,min(zbr,earnkd))
      endif
c
c  Itemized Deductions
c
      cded = 0.
      yad = agi
      zitem = max(deduc,0.)
      excess = 0.
      if (deduc.gt.zbr) then
         cded = 1.
         yad = yad-deduc+zbr
         excess = deduc-zbr
      else
         edical = 0.
         deduc = 0.
      endif
c
c     Exemptions (round down to next lowest $50)
c     No exemption for dependent returns
c     Exemption amount increased by $50 each year after 1996, not by xndx
c
      xmp = data(07)+data(08)
      amex = trunc(xmp*2000.*xndx/1.038,50.)
      if (lawyr.ge.1997) amex = xmp*2650.+50.*(lawyr-1997)
      if (data(5).eq.8..or.data(105).eq.1.) amex = 0.
c
c     Exemption phaseout  (after 1998 amounts are projections)
c
      ratio = 0.
      if (in(lawyr,1991,1996)) then
         exemphl =
     *     filing(mstat,100000.,150000.,125000.,75000.)*xndx/1.143
         if (agi.gt.exemphl) then
           ratio = 0.02*max(0.,(agi-exemphl)/(2500./sepret))
           amex = max(amex*(1.-ratio),0.)
         endif
      elseif (lawyr.ge.1997) then
         if (lawyr.eq.1997.or.lawyr.eq.1998)
     *      exemphl = filing(mstat,124500.,186800.,155650.,93400.)
         if (lawyr.eq.1999)
     *      exemphl = filing(mstat,126600.,189950.,158300.,94975.)
         if (lawyr.ge.2000) exemphl =
     *     trunc(xndx*filing(mstat,126600.,189950.,158300.,94975.),50.)
         if (agi.gt.exemphl) then
           ratio = 0.02*trunc(max(0.,agi-exemphl)/(2500./sepret),1.)
           amex = max(0.,(1.-ratio)*amex)
         endif
      endif
c
c taxable income
c
      if (data(105).ne.1.) then
        taxinc = max(0.,yad-amex-zbr)
      else
        if (lawyr.le.1997) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny)))
        elseif (in(lawyr,1998,2000)) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny+250.)))
        else
           depstd = dstded(2000)*1.03**(lawyr-2000)
           taxinc = max(0.,agi-min(zbr,max(depstd,earny+250.)))
        endif
      endif
c
c  surtax on 15% rate savings, only for 1988-90
c
      tax2 = 0.
      saving = 0.
      if (in(lawyr,1988,1990)) then
         phase = filing(mstat,43150.,71900.,61650.,35950.)*xndx
         if (taxinc.gt.phase) then
            saving = filing(mstat,2320.5,3867.5,3107.0,3867.5)*xndx
            tax2 = .05*(taxinc-phase)
            if (tax2.gt.saving) then
               tax2 = saving
            endif
         endif
      endif
c
c     Exemption surtax, only for 1988-1996
c
      tax3 = 0.
      if (in(lawyr,1988,1996)) then
         phase = filing(mstat,89560.,149250.,123790.,113300.)*xndx
         if (taxinc.gt.phase) then
            tax3 = .05*(taxinc-phase)
            if (tax3.gt.amex*.28) tax3 = amex*.28
         endif
      endif
      exemps = data(7)+data(8)
c
c     Regular tax.  Use taxin3 to avoid changing the value of taxinc
c     during tax table calculations.
c
      surtax = 0.
      taxin3 = taxinc
      if (lawyr.eq.1987) then
         call tax87(taxin3,sepret,nfile,regrat,regtax,data)
      elseif   (in(lawyr,1988,1990)) then
         call tax88(taxin3,sepret,nfile,regrat,regtax)
      elseif (in(lawyr,1991,1992)) then
         call tax91(taxin3,sepret,nfile,regrat,regtax,data)
      elseif(lawyr.eq.1993) then
         data68=data(68)
         data70=data(70)
         data(68)=0.
         data(70)=0.
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
         data(68)=data68
         data(70)=data70
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(in(lawyr,1994,1996)) then
         call tax94
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(lawyr.ge.1997) then
         call tax97
     &   (taxin3,sepret,nfile,regrat,regtax,ltg,lawyr)
      endif
c
      regtax = regtax+tax2+tax3
      taxbc = regtax
      tax = max(0.,regtax)
      rate = regrat
c
c     Child care credit
c
      child = data(64)
      if ((data(8).le.1.).and.(child.gt.2400.)) child = 2400.
      if ((data(8).gt.1.).and.(child.gt.4800.)) child = 4800.
      chr = max(20,int(30-max((agi-10000.)/2000.,0.)))/100.
      chcr = chr*child
c
c    Elder credit
c
      elder = data(32)
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-5000.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.*2.
      if (nfile.ne.2) goto 504
      eldlim = 3750.*2.
      if (data(9).eq.1.) eldlim = 2500.*2.
      if (sepret.eq.2.) eldlim = 1875.*2.
504   eldlim = 0.15*(eldlim-0.5*exagi)
      eldlim = max(eldlim,0.)
      if (elder.gt.eldlim) elder = eldlim
c
c    EARNED INCOME TAX CREDIT
c    (data from Liebman note of 9/17/93 and xeroxed page from green book)
c    crmax = credit max      ymax = beginning of phaseout range
c    rtbase = credit rate    rtless = pahseout rate
c    ieic = 0, 1, or 2 dependents.
c    after 1999, income limits are indexed by 3% but rates are left unchanged
c
      earncr = 0.
      ieic = min(data(8),2.)
      if (datayr.ge.1995) ieic = min(ieic,int(data(106)))
      wages = data(11)+max(0.,data(17))
      if(mstat.ne.3.and.mstat.ne.6.) then
         if (lawyr.le.1999) then
            crxmax = crmax(lawyr,ieic)
            yxmax  = ymax(lawyr,ieic)
            rtxbas = rtbase(lawyr,ieic)
            rtxles = rtless(lawyr,ieic)
         else
            crxmax = 1.03**(lawyr-1999)*crmax(1999,ieic)
            yxmax  = 1.03**(lawyr-1999)*ymax(1999,ieic)
            rtxbas = 1.03**(lawyr-1999)*rtbase(1999,ieic)
            rtxles = 1.03**(lawyr-1999)*rtless(1999,ieic)
         endif
         call earn(crxmax,yxmax,wages,rtxbas,rtxles,earncr)
      else
         earncr=0.
      endif
      if (data(5).eq.8.) earncr = 0.
      if (data(105).eq.1.) earncr = 0.
c
c  Education credit, call EDUCATE for HOPE and LIFE values, phase out below
c  Need to calculate this credit before the child tax credit
c  Education routine is called in 1995 and later,  to compute population and
c  other statistics, but is not credited toward taxes until 1998.
c
      edcred = 0.

c
c  Child Tax Credit, part of the 1997 reforms
c  and Additional Child Tax Credit
c    $400 per child in 1998, $500 per child starting in 1999
c    imputation of children under 17 as a percent of all dependents:
c      chpute = (under17)/(all dependents) from (Statistical abstract)/(SOI)
c    chicred is the amount of credit that can be applied against taxes
c
      ctcred = 0.
      addcrd = 0.
      chicred = 0.
      if (lawyr.ge.1998) then
         line10 = max(0.,tax-chcr-elder)
         chpute = 0.828
         childs = chpute*data(8)
         if (lawyr.eq.1998) precrd = 400.*childs
         if (lawyr.ge.1999) precrd = 500.*childs
         cphase = 110000./sepret
         if (nfile.eq.1.or.nfile.eq.3) cphase = 75000.
         if (agi.gt.cphase) then
            excess = agi-cphase
            reduc = int(excess/1000.+0.999)*50.
            precrd = max(0.,precrd-reduc)
         endif
         ctcred = min(precrd,line10)
         if (childs.gt.2.*chpute) then
           ptax = .0765*min(68400.,data(11)+max(0.,data(17)))
           line5 = max(0.,ptax-earncr)
           line8 = max(0.,precrd-ctcred)
           addcrd = min(line5,line8)
         endif
      endif
      chicred = ctcred+addcrd
c
      credit = chcr+elder+data(34)+data(37)
      if (lawyr.ge.1998) then
        if (tax.le.credit) chicred = 0.
        if (tax.gt.credit) chicred = min(chicred,tax-credit)
        credit = credit+chicred
      endif
c
      if (lawyr.ge.1998) then
        edcredit = edcred
        if (tax.le.credit) then
           edcredit = 0.
           hope = 0.
           life = 0.
        endif
        if (tax.gt.credit.and.edcred.gt.0.) then
           edcredit = min(edcred,tax-credit)
           if (tax-credit.lt.edcred) then
              edusplit = (tax-credit)/edcred
              life = edusplit*life
              hope = edusplit*hope
           endif
        endif
        credit = credit+edcredit
      endif
      tax = max(0.,tax-credit)
c
c    Alternative Minimum Tax
c
      if(lawyr.ge.1993) then
         excl = filing(mstat,33750.,45000.,33750.,22500.)
      else
         excl = filing(mstat,30000.,40000.,30000.,20000.)
      endif
      phase = filing(mstat,112500.,150000.,112500.,75000.)
c
      if(lawyr.ge.1994) then
         if(agi.gt.175000./sepret) then
            almrat = .28
            almbak = 3500./sepret
         else
            almrat = .26
            almbak = 0.
         endif
      elseif(lawyr.eq.1993) then
         almrat=.26
         almbak = 0.
      elseif(lawyr.eq.1991.or.lawyr.eq.1992) then
         almrat=.24
         almbak = 0.
      else
         almrat=.21
         almbak = 0.
      endif
      if(cded.eq.1) then
        addprf = data(50)+data(51)+misc+data(66)+min(.25*agix,edical)
      else
        addprf = zbr
      endif
      alminy = taxin3+ amex + dedphs + data(116) -.9*data(116) + addprf
      phaseout = .25*max(0.,alminy-phase)
      exclnet = max(0.,excl-phaseout)
      prealm = almrat*(alminy-exclnet)-almbak
      prealm = max(0.,prealm)
      almtax = max(0.,prealm-tax)
      tax = tax+almtax
c
      almpay = 0.
      if (almtax.gt.0.) almpay = 1.
c
      eictax = max(0.,min(tax,earncr))
      tax = tax + data(46)
      taxsoi = tax - eictax
      tax = tax - earncr
      pretax = max(regtax,almtax,(tax+credit+eictax))
c
      return
      end
c
c   *********************************************************************
c    Clinton tax increases for tax year 1993
c   *********************************************************************
c
      subroutine tax93
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/ xndx, apars(10), xndx99
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      cglong = min(data(70),data(68)+data(70))
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      taxncg = (acc+rate*(faster-toptab(itab-1)))/sepret
      excess = taxin2 - taxin3
      comnew(102)=excess
      tax = taxncg+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      tax36=0.
      surtax=0.
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .036*taxinbk
      else
         tax36=0.
         surtax=0.
      endif
      if (tax.le.0.) rate = 0.
      return
      end
c
c   *********************************************************************
c    Clinton tax increases for years beginning in 1994
c   *********************************************************************
c
      subroutine tax94
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(10), xndx99
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      blowup = xndx/1.2785
      cglong = min(data(70),data(68)+data(70))/blowup
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      tax = tax+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .0360*taxinbk
      endif
      tax = blowup*tax
      surtax = blowup*surtax
      tax36 = blowup*tax36
      short = blowup*short
      if (tax.le.0.) rate = 0.
      return
      end
c
c   *********************************************************************
c      TRA97
c   *********************************************************************
c
      subroutine tax97 (taxinc,sepret,nfile,rate,tax,ltg,lawyr)
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(10), xndx99
      common/newshr/comnew(255)
      real ltg,ltgtax
      taxin9 = max(0.,taxinc-ltg)
      xnd = 1.
      if (lawyr.eq.1998) xnd = 1.0275
      if (lawyr.eq.1999) xnd = 1.045
      if (lawyr.ge.1999) xnd = 1.045*xndx
      itab = ibeg(nfile)
      acc = 0.
      faster = taxin9*sepret
10    itab = itab+1
      if (faster.le.xnd*toptab(itab)) goto 200
      rate = tmrtab(itab)
      acc = acc+rate*xnd*(toptab(itab)-toptab(itab-1))
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acc+rate*(faster-xnd*toptab(itab-1)))/sepret
c
c  long term gains
c
      ltgtax = 0.
      if (rate.eq.0.15) then
         brack15 = xnd*toptab(itab)
         ltgtax = 0.1*ltg
         if (taxin9.lt.brack15.and.taxinc.gt.brack15)
     *      ltgtax = 0.1*(brack15-taxin9)+0.2*(taxinc-brack15)
         if (taxin9.ge.brack15) ltgtax = ltgtax+0.2*ltg
      elseif (rate.ge.0.28) then
         ltgtax = 0.2*ltg
      endif
      tax = tax+ltgtax
c
      return
      end
c
c   *********************************************************************
c    Earned Income Tax Credit done as a subroutine
c   *********************************************************************
c
      subroutine earn (crmax,ymax,wages,rtbase,rtless,ecr)
      common /newshr/ comnew(255)
      agi = comnew(2)
      topy = max(wages,agi)
      if (rtless.eq.0.) then
         ecr = 0.
         return
      endif
      phaseout = ymax-crmax/rtless
      if (topy.ge.phaseout) then
         ecr = 0.
         return
      endif
      if (topy.le.ymax) ecr = min(rtbase*wages,crmax)
      if (topy.gt.ymax) ecr = crmax-rtless*(topy-ymax)
      return
      end
c
c   *********************************************************************
c    Estate Tax Imputation = comnew(201)
c   *********************************************************************
c      combined estate and gift taxes imputed to capital income over $30,000
c      only for those 65 and over
c      1985=6.422, 1986=6.658, 1987=7.493, 1988=7.594, 1989=8.745
c      1990=11.500, 1991=11.138, 1992=11.143, 1993=12.577, 1994=15.225
c      NOTE this module is calibrated only for actual year data 1985-94
c
      subroutine estate(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255),factor(1985:1994)
      real muni,int
      data factor /0.18778,0.14226,0.20178,0.19880,0.19890,
     *             0.12190,0.11285,0.12272,0.13201,0.15536/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(201) = 0.
         return
      endif
      int = data(14)
      rent = data(73)
      royal = data(74)
      div = data(12)
      muni = data(41)
      gains = data(68)+data(70)+data(18)+data(19)
      trust = data(77)-data(78)
      part = data(75)
      scorp = data(79)-data(80)
      capinc = div+muni+gains+trust+part+scorp+int+rent+royal
      egtax = 0.
      if (capinc.ge.30000.) egtax = factor(lawyr)*(capinc-30000.)
      if (data(09).eq.0.) egtax = 0.
      comnew(201) = egtax
      return
      end
c
c   *******************************************************************
c    Corporate Tax Imputation  (comnew202 is the imputed CIT)
c   *******************************************************************
c
c      based on the Feldstein/Jung algorithm
c      AT THIS TIME, tested only 1985 and 1991
c      x1 to x4 have been recalculated by Dan Feenberg from 1985 to 1994
c      x1 (not used) reduction in dividends caused by CIT, per $ of dvds
c      x2 (not used) reduction in retained earnings per dollar of dvds
c      x3  additional corporate tax liability per $ of real int inc
c      x4  additional corporate tax liability per $ of dividends and ren
c      expect (not used) is the avrg inflation rate over the prior 5 yrs
c      Actual CIT in billions, Fiscal year
c        1985=61.33, 1986=63.14, 1987=83.93, 1988=94.51, 1989=103.3
c        1990=93.51, 1991=98.09, 1992=100.3, 1993=117.5, 1994=140.4
c
      subroutine cit(data,lawyr)
      common /newshr/ comnew(255)
      common /misc/ inreal,x1,x2
      dimension data(255),x(4,1985:1994)
      dimension expect(1985:1994),rint(1985:1994),pint(1985:1994)
      real inreal,intnet
c
c  x1,x2,x3,x4 for 1985 to 1994
c
      data x / 0.491, 0.226, 0.127, 0.605,
     6         0.449, 0.206, 0.150, 0.601,
     7         0.573, 0.394, 0.171, 0.804,
     8         0.571, 0.393, 0.167, 0.830,
     9         0.466, 0.321, 0.149, 0.640,
     *         0.411, 0.283, 0.146, 0.602,
     1         0.350, 0.240, 0.602, 0.338,
     2         0.343, 0.236, 0.117, 0.386,
     3         0.339, 0.233, 0.121, 0.397,
     4         0.397, 0.273, 0.130, 0.436/
      data expect / 5.48, 3.81, 3.32, 3.50, 3.60,
     *              3.97, 4.44, 4.31, 4.08, 3.63/
      data rint / 6.22, 5.72, 5.89, 6.08, 6.18,
     *              6.24, 5.97, 5.64, 5.34, 5.86/
      data pint /12.57,13.34,13.28,13.30,13.42,
     *             13.32,13.17,12.92,12.79,12.77/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(202) = 0.
         return
      endif
      recrat = (rint(lawyr)-expect(lawyr))/rint(lawyr)
      payrat = (pint(lawyr)-expect(lawyr))/pint(lawyr)
      recint = data(14)+data(41)
      payint = data(56)+data(57)
      intnet = recint-payint
c
c   net real interest calculation ala Jun/Feldstein
c
      recvd = recrat*recint/(.82)
      payed = payrat*payint/(.82)
      inreal = recvd-payed
c
      div = data(12)
      x1 = x(1,lawyr)
      x2 = x(2,lawyr)
      x3 = x(3,lawyr)
      x4 = x(4,lawyr)
c
c  Retax is picked up from the CEX (data160) for non-itemizers when available
c
      retax = data(51)
      deduc = data(48)+data(49)+data(50)+data(51)+data(52)+
     *        data(53)+data(54)+data(55)+data(56)+data(57)+
     *        data(58)+data(59)+data(60)+data(61)+data(63)+
     *        data(65)+data(66)
      if (deduc.lt.2000..and.data(51).eq.0.) retax = data(160)
      tax3 = x3*div
      tax4 = x4*(intnet+0.8407*retax)
      citax = tax3+tax4
      comnew(202) = citax
c
      return
      end
c
c   *********************************************************************
c    Functions
c   *********************************************************************
c
c  twn returns upper bound, lower bound or actual value ("a")
c  if actual value falls between the two bounds
c
      function twn(a,amin,amax)
      if (amin.gt.amax) write(6,100) amin,amax
100   format(' Error in TWN',3G12.5)
      twn = max(amin,min(amax,a))
      return
      end
c
c    this function rounds down to next lowest $50
c
      real function trunc(value,modder)
      real value,modder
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
      function filing(mstat,single,joint,hoh,separ)
      real single,joint,hoh,separ
      integer mstat
      filing = single
      if (mstat.eq.2.or.mstat.eq.5) filing = joint
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh
      if (mstat.eq.3.or.mstat.eq.6) filing = separ
      return
      end
c
c     In(lawyr,year1,year2) returns a value of .true. if the year
c     Contained in LAWYR is between year1 and year2, INCLUSIVE.
c     Year1 must be smaller than year2.
c
      logical function in(lawyr,year1,year2)
      integer year1,year2,lawyr
      in = .false.
      if (lawyr.ge.year1.and.lawyr.le.year2) in = .true.
      return
      end
c
c   *********************************************************************
c    Miscellaneous Subroutines
c   *********************************************************************
c
c   This subroutine is necessary since V94, the table generator, uses
c   it to call nlaw, the federal law routine.
c
      subroutine newtax(data,lawyr)
      dimension data(255)
      real data
      call nlaw(data,lawyr)
      return
      end
c
c   These subroutines prevent error messages in some earlier programs
c
      subroutine behave
      return
      end
      subroutine setup
      return
      end
      subroutine setage
      return
      end
      subroutine lawus
      return
      end
c
c   *********************************************************************
c     TAX TABLES AND TAX TABLE COMPUTATIONS
c   *********************************************************************
c
c     Tax table lookup for 1977 and 1978
c
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),
     &                     acctab(83)
      ttax = 0.
      atab = 0.
      btab = 0.
      faster = taxinc*sepret
      itab = ibeg(nfile) - 1
10    itab = itab+1
      atab = toptab(itab)
      if (faster.le.atab) goto 200
      trate = tmrtab(itab)
      ttax = ttax+trate*(atab-btab)
      btab = atab
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (ttax+rate*(faster-btab))/sepret
      return
      end
c
c     Tax table lookup for 1979-1981
c
      subroutine tax79(taxinc,sepret,nfile,rate,tax,lawyr)
      common /tab79/  ibeg(3),toptab(52),tmrtab(52),acctab(53)
      integer lawyr
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      if (lawyr.eq.1981) then
         tax = .9875*tax
         rate = .9875*rate
      endif
      return
      end
c
c     Tax table lookup for 1982
c
      subroutine tax82(taxinc,sepret,nfile,rate,tax)
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1983
c
      subroutine tax83(taxinc,sepret,nfile,rate,tax)
      common /tab83/  ibeg(3),toptab(46),tmrtab(46),acctab(47)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1984-1986
c
      subroutine tax84(taxinc,sepret,nfile,rate,tax)
      common /tab84/  ibeg(3),toptab(49),tmrtab(49),acctab(50)
      common /psubr/  xndx, xnd(11)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      return
      end
c
c     Tax table lookup for 1987 incorporates 28% max rate on gains.
c
      subroutine tax87(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab87/  ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/  xndx, xnd(11)
      real cgflag
      itab = ibeg(nfile)
      ttab = toptab(itab+3)/sepret
      cglong = min(data(70),data(68)+data(70))
      cglong = max(cglong,0.)
c
      if (taxinc.ge.ttab.and.taxinc-cglong.le.ttab) then
c
c     Tax on income up to 28% bracket plus 28% of excess.
c
         t28 = (taxinc-ttab)
         tax = acctab(itab+4)/sepret+.28*t28
      else
c
c     Tax on non-cg income plus 28% of cg income.
c
         if (taxinc.lt.ttab) then
            faster = taxinc*sepret
            cgflag = 0.
         else
            faster = (taxinc-cglong)*sepret
            cgflag = 1.
         endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         goto 10
200      continue
         rate = tmrtab(itab)
         tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/
     &               sepret
         if (tax.le.0.) rate = 0.
         tax = tax+.28*cglong*cgflag
      endif
      return
      end
c
c     Tax table lookup for 1988 to 1990
c
      subroutine tax88(taxinc,sepret,nfile,rate,tax)
      common /tab88/   ibeg(3),toptab(9),tmrtab(9),acctab(10)
      common /psubr/  xndx, xnd(11)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      if (tax.le.0.) rate = 0.
      return
      end
c
c     Tax table lookup for 1991 incorporates 28% max rate on gains.
c
      subroutine tax91(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      common /psubr/  xndx, xnd(11)
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      bot28 = toptab(itab+1)/sepret
      top28 = toptab(itab+2)/sepret
      acc = 0
c
c index to 1991 levels
c
      blowup = xndx/1.124
      cglong = min(data(70),data(68)+data(70))/blowup
      taxin2 = taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..
     &               and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
        faster = taxin3*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      comnew(102) = excess
      tax = tax+.28*excess
      tax = tax*blowup
      if (tax.le.0.) rate = 0.
      return
      end
c
c  Tax table lookups for 1993 and 1994 are done in the main subroutine
c  Block data containing tax table information
c  Check second block77 and block79
c
      block data bl62
      common /tab62/ ibeg(3),toptab(77),tmrtab(77),acctab(78)
      data ibeg /1,26,51/
      data toptab /0.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,
     &               44000.,50000.,60000.,70000.,80000.,
     &               90000.,100000.,150000.,200000.,1.e29,
     &        0.,4000.,8000.,12000.,16000.,20000.,24000.,
     &               28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               300000.,400000.,1.e29,
     &        0.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,
     &               28000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,
     &               100000.,150000.,200000.,
     &               300000.,1.e29/
      data tmrtab  / 0.,.2,.22,.26,.3,
     &                  .34,.38,.43,.47,.5 ,.53,
     &              .56,.59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.22,.26,.3 ,.34,
     &              .38,.43,.47,.5 ,.53,.56,
     &              .59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.21,.24,.26,.3 ,
     &              .32,.36,.39,.42,.43,.47,
     &              .49,.52,.54,.58,
     &              .62,.66,.68,.71,.74,.76,
     &              .8 ,.83,.87,.9 ,.91/
      data acctab /0.0,
     &                0.,400., 840.,1360.,1960.,2640.,
     &                  3400.,4260.,5200.,6200.,7260.,
     &                  8380.,10740.,14460.,18360.,22500.,
     &                  26820.,34320.,42120.,50220.,58620.,67320.,
     &                  111820.,156820,1.e29,
     &                0.,800.,1680.,2720.,3920.,5280.,6800.,
     &                  8520.,10400.,12400.,
     &                 14520.,16760.,21480.,28920.,36720.,45000.,
     &                 53640.,68640.,84240.,100440.,117240.,134640.,
     &                 223640.,313640.,1.e29,
     &                0.,400.,820.  ,1300.,1820.,2420.,3060.,
     &                  3780.,4560 .,5400.,6260.,7200.,8180.,
     &                 10260.,12420.,15900.,19620.,23580.,
     &                 30380.,37480.,44880.,52480.,
     &                 60480.,101980.,145480.,
     &                 235480.,1.e29/
      end
c
      block data bl64
      common /tab64/ ibeg(3),toptab(91),tmrtab(91),acctab(92)
      data ibeg /1,28,55/
      data toptab  /0.,500.,1000.,1500.,2000.,4000.,
     &                6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,26000.,32000.,
     &                38000.,44000.,50000.,60000.,70000.,80000.,
     &                90000.,100000.,200000.,1.e29,
     &              0.,1000.,2000.,3000.,4000.,8000.,12000.,
     &               16000.,20000.,24000.,28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               400000.,1.e29,
     &              0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,50000.,
     &               52000.,60000.,64000.,70000.,76000.,80000.,88000.,
     &               90000.,100000.,120000.,140000.,160000.,180000.,
     &               200000.,1.e29/
      data tmrtab /0.,.16,.165,.175,.18,.2,.235,.27,.305,
     &                 .34,.375,.41, .445,.475,.505,
     &                .535,.56,.585,.61,.635,.66,.685,.71,
     &                .735,.75,.765,.77,
     &              0.,.16,.165,.175,.18,.2,.235,.27,.305,.34,
     &                .375,.41,.445,.475,.505,.535,.56,
     &                .585,.61,.635,.66,.685,.71,.735,.75,
     &                .765,.77,
     &              0.,.16,.175,.19,.22,.23,.27,.29,
     &                .32,.34,.375,.39,.425,.435,.455,.47,
     &                .485,.515,.53,.54,.56,.585,.595,
     &                .61,.62,.635,.65,.66,.67,.69,.695,
     &                .71,.725,.74,.75,.755,.77/

      data acctab /0.0,
     &                0.,80., 162.5,250.,340.,740.,
     &                  1210.,1750.,2360.,3040.,3790.,
     &                  4610.,5500.,6450.,7460.,9600.,
     &                  12960.,16470.,20130.,23940.,30540.,37390.,
     &                  44490.,51840,59340.,135840.,1.e29,
     &                0.,160.,325.,500.,680.,1480.,2420.,
     &                  3500.,4720.,6080.,7580.,9220.,
     &                 11000.,12900.,14920.,19200.,25920.,32940.,
     &                 40260.,47880.,61080.,74780.,88980.,103680.,
     &                 118680.,271680.,1.e29,
     &                0.,160.,335.,715.,1155.,1615.,2155.,
     &                  2735.,3375.,4055.,4805.,5585.,6435.,
     &                  7305.,8215.,9155.,11095.,13155.,14215.,
     &                 15295.,17535.,21045.,22235.,
     &                 27115.,29595.,33405.,37305.,39945.,45305.,
     &                 46685.,53635.,67835.,82335.,97135.,112135.,
     &                 127235.,1.e29/
      end

c
      block data bl70
      common /tab70/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &          0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &          0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,
     &                .36,.39,.42,.45,.48,.5,.53,.55,
     &                .58,.6,.62,.64,.66,.68,.69,.7,
     &             0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &             0.,.14,.16,.18,.2,.22,.25,.27,
     &                .31,.32,.35,.36,.4,.41,.43,.45,
     &                .46,.48,.5,.52,.53,.55,.56,.58,.59,.61,
     &                .62,.63,.64,.66,.67,.68,.69,.7/

      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1130.,1630.,2190.,2830.,3550.,
     &                  4330.,5170.,6070.,7030.,9030.,
     &                 12210.,15510.,18990.,22590.,28790.,35190.,
     &                 41790.,48590.,55490.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1060.,1500.,2000.,
     &                  2540.,3160.,3800.,4500.,5220.,6020.,
     &                  6840.,7700.,8600.,10440.,12360.,13360.,
     &                 14400.,16520.,19820.,20940.,
     &                 27900.,31440.,35100.,37580.,42620.,50300.,
     &                 63500.,76900.,90500.,104300.,
     &                 1.e29/
      end
c
      block data bl74
      common /tab74/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &            0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &            0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                 .29,.31,.34,.36,.38,.4,.45,.5,
     &                 .55,.6,.62,.64,.66,.68,.69,.7,
     &           0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &           0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &              .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &              .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &              .66,.67,.68,.69,.7/
      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bloc77
      common /tab77/ ibeg(3),iend(3),toptab(83),tmrtab(83),acctab(83)
      data ibeg /1,26,51/
      data iend /25,50,83/
      data toptab /500.,1000.,1500.,2000.,4000.,6000.,8000.,
     &               10000.,12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &               1000.,2000.,3000.,4000.,8000.,12000.,16000.,
     &               20000.,24000.,28000.,32000.,36000.,40000.,
     &               44000.,52000.,64000.,76000.,88000.,100000.,
     &               120000.,140000.,160000.,180000.,200000.,
     &               1.e29,1000.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,22000.,
     &               24000.,26000.,28000.,32000.,36000.,38000.,
     &               40000.,44000.,50000.,52000.,64000.,70000.,
     &               76000.,80000.,88000.,100000.,120000.,
     &               140000.,160000.,180000.,1.e29/
      data tmrtab/0.14,0.15,0.16,0.17,0.19,0.21,0.24,0.25,0.27,0.29,
     *0.31,0.34,0.36,0.38,0.40,0.45,0.50,0.55,0.60,0.62,0.64,0.66,0.68,
     *0.69,0.70,
     *0.14,0.15,0.16,0.17,0.19,0.22,0.25,0.28,0.32,0.36,0.39,0.42,0.45,
     *0.48,0.50,0.53,0.55,0.58,0.60,0.62,0.64,0.66,0.68,0.69,0.70,
     *0.14,0.16,0.18,0.19,0.22,0.23,0.25,0.27,0.28,0.31,0.32,0.35,0.36,
     *0.38,0.41,0.42,0.45,0.48,0.51,0.52,0.55,0.56,0.58,0.59,0.61,0.62,
     *0.63,0.64,0.66,0.67,0.68,0.69,0.70/
      data acctab/0.,70.,145.,225.,310.,690.,1110.,1590.,2090.,2630.,
     *3210.,3830.,4510.,5230.,5990.,7590.,10290.,13290.,16590.,20190.,
     *26390.,32790.,39390.,46190.,53090.,
     *0.,140.,290.,450.,620.,1380.,2260.,3260.,4380.,5660.,7100.,8660.,
     *10340.,12140.,14060.,18060.,24420.,31020.,37980.,45180.,57580.,
     *70380.,83580.,97180.,110980.,
     *0.,140.,300.,660.,1040.,1480.,1940.,2440.,2980.,3540.,4160.,4800.,
     *5500.,6220.,6980.,7800.,9480.,11280.,12240.,13260.,15340.,18640.,
     *19760.,26720.,30260.,33920.,36400.,41440.,49120.,62320.,75720.,
     *89320.,103120./
c
      end
c
      block data bloc79
      common /tab79/   ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /35,1,18/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,215400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,161300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,108300.,1.e29/
      data tmrtab   /
     1 2*0.,.14,.16,.18,.21,.24,.28,.32,.37,.43,.49,.54,.59,.64,.68,.7,
     2 2*.0,.14,.16,.18,.22,.24,.26,.31,.36,.42,.46,.54,.59,.63,.68,.70,
     3 2*0.,.14,.16,.18,.19,.21,.24,.26,.30,.34,.39,.44,.49,.55,.63,
     4 .68,.70/
      data acctab   /0.0,
     1 2*0.,294.,630.,1404.,2265.,3273.,4505.,6201.,8162.,12720.,
     2 19678.,33502.,47544.,81464.,117504.,999.e29,
     3 2*0.,294.,630.,1026.,1708.,2476.,3308.,4951.,6859.,9085.,13961.,
     4 22547.,35055.,51750.,87790.,999.e29 ,
     5 2*0.,154.,314.,692.,1072.,1555.,2059.,2605.,3565.,5367.,
     6 7434.,9766.,13392.,20982.,37677.,55697.,999.e29/
c
      end
c
      block data bl77
      common /law6077/ ibeg(3),toptab(89),tmrtab(89),acctab(90)
      data ibeg /1,28,55/
      data toptab /0.,2200.,2700.,3200.,3700.,
     &                4200.,6200.,8200.,10200.,12200.,14200.,16200.,
     &               18200.,20200.,22200.,
     &               24200.,28200.,34200.,40200.,46200.,
     &               52200.,62200.,72200.,82200.,92200.,
     &               102200,1.e29,
     &          0.,3200.,4200.,5200.,6200.,7200.,11200.,15200.,19200.,
     &               23200.,27200.,31200.,35200.,39200.,43200.,47200.,
     &               55200.,67200.,79200.,91200.,103200.,123200.,
     &               143200.,163200.,183200.,203200.,1.e29,
     &          0.,2200.,3200.,4200.,6200.,8200.,10200.,12200.,14200.,
     &                16200.,18200.,20200.,22200.,24200.,26200.,
     &               28200.,30200.,34200.,38200.,40200.,
     &               42200.,46200.,52200.,54200.,66200.,72200.,
     &               78200.,82200.,90200.,102200.,122200.,142200.,
     &               162200.,182200.,1.e29/
      data tmrtab /2*0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                .29,.31,.34,.36,.38,.4,.45,.5,
     &                .55,.6,.62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &                   .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &                  .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &                  .66,.67,.68,.69,.7/
      data acctab /0.0,
     &               2*0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &               2*0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &               2*0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bl79
      common /law6079/ ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /1,19,36/
      data toptab /0.,2300.,3400.,4400.,6500.,8500.,
     &                10800.,12900.,15000.,18200.,23500.,
     &                28800.,34100.,41500.,55300.,81800.,108300.,
     &               1.e29,
     &             0.,3400.,5500.,7600.,11900.,16000.,20200.,
     &               24600.,29900.,35200.,45800.,60000.,85600.,
     &               109400.,162400.,215400.,1.e29,
     &             0.,2300.,4400.,6500.,8700.,11800.,15000.,18200.,
     &              23500.,28800.,34100.,44700.,
     &               60600.,81800.,108300.,161300.,1.e29/
      data tmrtab /2*0.,.14,.16,.18,.19,.21,.24,.26,
     &                .30,.34,.39,.44,.49,.55,
     &                .63,.68,.7,
     &              2*0.,.14,.16,.18,.21,.24,.28,.32,.37,
     &                .43,.49,.54,.59,.64,.68,.7,
     &              2*0.,.14,.16,.18,.22,.24,.26,
     &                .31,.36,.42,.46, .54,.59,.63,.68,.7/
      data acctab /0.0,
     &               2*0.,154., 314.,692.,1072.,1555.,
     &                   2059.,2605.,3565.,5367.,7434.,
     &                   9766.,13392.,20982.,37677.,55697., 1.e29,
     &               2*0.,294.,630.,1404.,2265.,3273.,4505.,
     &                   6201.,8162.,12720.,19678.,33502.,
     &                   47544.,81464.,117504., 1.e29,
     &               2*0.,294.,630.,1026.,1708.,2476.,3308.,
     &                   4951.,6859.,9085.,13961.,22547.,35055.,
     &                  51750.,87790., 1.e29/
c
      end
c
      block data bloc82
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      data ibeg /29,1,15/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,1.e29/
      data tmrtab   /
     1 2*0.,.12,.14,.16,.19,.22,.25,.29,.33,.39,.44,.49,.50,
     2 2*0.,.12,.14,.16,.20,.22,.23,.28,.32,.38,.41,.49,.50,
     3 2*0.,.12,.14,.16,.17,.19,.22,.23,.27,.31,.35,.40,.44,.50/
      data acctab   /0.0,
     1 2*0.,252.,546.,1234.,2013.,2937.,4037.,5574.,7323.,11457.,17705.,
     2 30249.,999.e29,
     3 2*0.,252.,546.,898.,1518.,2222.,2958.,4442.,6138.,8152.,12498.,
     4 20289.,999.e29,
     5 2*0.,132.,272.,608.,948.,1385.,1847.,2330.,3194.,4837.,6692.,
     6 8812.,12068.,999.e29/
c
      end
c
      block data bloc83
      common /tab83/ ibeg(3),toptab(46),tmrtab(46),acctab(47)
      data ibeg /31,1,16/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,.999e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,999.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,999.e29/
      data tmrtab /
     1 2*0.,.11,.13,.15,.17,.19,.23,.26,.30,.35,.40,.44,.48,.5,
     2 2*0.,.11,.13,.15,.18,.19,.21,.25,.29,.34,.37,.44,.48,.50,
     3 2*0.,.11,.13,.15,.15,.17,.19,.21,.24,.28,.32,.36,.40,.45,.50/
      data acctab /0.0,
     1 2*0.,231.,504.,1149.,1846.,2644.,3656.,5034.,6624.,10334.,16014.,
     2 27278.,38702.,999.e29,
     3 2*0.,231.,504.,834.,1392.,2000.,2672.,3997.,5534.,7336.,11258.,
     4 18254.,28430.,999.e29,
     5 2*0.,121.,251.,566.,866.,1257.,1656.,2097.,2865.,4349.,6045.,
     6 7953.,10913.,17123.,999.e29/
c
      end
c
      block data bloc84
      common /tab84/ ibeg(3),toptab(49),tmrtab(49),acctab(50)
      data ibeg /33,1,17/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,1.e29/
      data tmrtab   /
     1 2*0.,.11,.12,.14,.16,.18,.22,.25,.28,.33,.38,.42,.45,
     $ 0.49,0.50,
     2 2*0.,.11,.12,.14,.17,.18,.20,.24,.28,.32,.35,.42,.45,
     $ 0.48,0.50,
     3 2*0.,.11,.12,.14,.15,.16,.18,.20,.23,.26,.30,.34,.38,.42,
     $ 0.48,0.50/
      data acctab   /0.0,
     1 2*0.,231.,483.,1085.,1741.,2497.,3465.,4790.,6274.,9772.,15168.,
     2 25920.,36630.,62600.,1.e29,
     3 2*0.,231.,483.,791.,1318.,1894.,2534.,3806.,5290.,6986.,10696.,
     4 17374.,26914.,39634.,1.e29,
     5 2*0.,121.,241.,535.,835.,1203.,1581.,2001.,2737.,4115.,5705.,
     6 7507.,10319.,16115.,28835.,1.e29/
c
      end
c
      block data bloc87
      common /tab87/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab /
     1 0.,3000.,28000.,45000.,90000.,1.e29,
     3 0.,2500.,23000.,38000.,80000.,1.e29,
     5 0.,1800.,16800.,27000.,54000.,1.e29/
      data tmrtab /
     1 0.,.11,.15,.28,.35,.385,
     2 0.,.11,.15,.28,.35,.385,
     3 0.,.11,.15,.28,.35,.385/
      data acctab /0.0,
     1 0.,330,4080.,8840.,24590.,1.e29,
     3 0.,275,3350.,7550.,22250.,1.e29,
     5 0.,198,2448.,5304.,14754.,1.e29/
c
      end
c
      block data bloc88
      common /tab88/ ibeg(3),toptab(9),tmrtab(9),acctab(10)
      data ibeg /7,1,4/
      data toptab /
     1 0.,29750.,1.e29,
     3 0.,23900.,1.e29,
     5 0.,17850.,1.e29/
      data tmrtab /
     1 0.,.15,.28,
     2 0.,.15,.28,
     3 0.,.15,.28/
      data acctab /0.0,
     1 0.,4462.5,1.e29,
     3 0.,3585.,1.e29,
     5 0.,2677.5,1.e29/
c
      end
c
      block data bloc91
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      data ibeg /9,1,5/
      data toptab /
     1 0.,34000.,82150.,1.e29,
     2 0.,27300.,70450.,1.e29,
     3 0.,20350.,49300.,1.e29/
      data tmrtab   /
     1 0.,.15,.28,.31,
     2 0.,.15,.28,.31,
     3 0.,.15,.28,.31/
      data acctab   /0.0,
     1 0.,5100,18582,1.e29,
     2 0.,4095.,16177,1.e29,
     3 0.,3052.5,11158.5,1.e29/
c
      end
c
c     Tax table lookup Clinton 17 Feb 1993 plan
c     This table is used only for 1993, because some brackets are
c     indexed and some are not.
c
      block data bloc93
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab  /
     1 0.,36900.,89150.,140000.,250000.,1.e29,
     2 0.,29600.,76400.,127500.,250000.,1.e29,
     3 0.,22100.,53500.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
      data acctab /0.0,
     1 0.,5100.,18582.,32775.,68962.,1.e29,
     2 0.,4095.,16177.,26914.,71326.,1.e29,
     3 0.,3052.5,11158.5,19670.,74280.,1.e29/
c
      end
c
      block data bloc94
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,38000.,91850.,140000.,250000.,1.e29,
     2 0.,30500.,78700.,127500.,250000.,1.e29,
     3 0.,22750.,55100.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
c
c  tax brackets for 1997 and beyond
c
      block data bloc97
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,41200.,99600.,151750.,271050.,1.e29,
     2 0.,33050.,85350.,138200.,271050.,1.e29,
     3 0.,24650.,59750.,124650.,271050.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
