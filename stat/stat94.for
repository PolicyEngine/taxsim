      subroutine statax94(data,lawyr,comnew)
      dimension data(100),comnew(100)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      k=lawyr-1976
      law=lawyr
      if(k.lt.1..or.k.gt.18)write(6,524)k
524   format(' lawyr out of range.',i12)
500   continue
      id=abs(data(6))
      agi=0.
      exemp =0.
      stded =0.
      xitded=0.
      taxinc=0.
      pcred =0.
      chcr  =0.
      gcred =0.
      credit=0.
      stax=0.
      rt=0.
      comnew(74)=0.
      call impute(data,comnew,law)
      if (id.lt.1.or.id.gt.50) return
      go to (1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,
     @  21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,
     @  41,42,43,44,45,46,47,48,49,50),id
    1 continue
      call altax94(data,comnew,stax,law)
      go to 80
    2 continue
      call aktax94(data,comnew,stax,law)
      go to 80
    3 continue
      call aztax94(data,comnew,stax,law)
      go to 80
    4 continue
      call artax94(data,comnew,stax,law)
      go to 80
    5 continue
      call catax94(data,comnew,stax,law)
      go to 80
    6 continue
      call cotax94(data,comnew,stax,law)
      go to 80
    7 continue
      call cttax94(data,comnew,stax,law)
      go to 80
    8 continue
      call detax94(data,comnew,stax,law)
      go to 80
    9 continue
      call dctax94(data,comnew,stax,law)
      go to 80
   10 continue
      go to 80
   11 continue
      call gatax94(data,comnew,stax,law)
      go to 80
   12 continue
      call hitax94(data,comnew,stax,law)
      go to 80
   13 continue
      call idtax94(data,comnew,stax,law)
      go to 80
   14 continue
      call iltax94(data,comnew,stax,law)
      go to 80
   15 continue
      call intax94(data,comnew,stax,law)
      go to 80
   16 continue
      call iatax94(data,comnew,stax,law)
      go to 80
   17 continue
      call kstax94(data,comnew,stax,law)
      go to 80
   18 continue
      call kytax94(data,comnew,stax,law)
      go to 80
   19 continue
      call latax94(data,comnew,stax,law)
      go to 80
   20 continue
      call metax94(data,comnew,stax,law)
      go to 80
   21 continue
      call mdtax94(data,comnew,stax,law)
      go to 80
   22 continue
      call matax94(data,comnew,stax,law)
      go to 80
   23 continue
      call mitax94(data,comnew,stax,law)
      go to 80
   24 continue
      call mntax94(data,comnew,stax,law)
      go to 80
   25 continue
      call mstax94(data,comnew,stax,law)
      go to 80
   26 continue
      call motax94(data,comnew,stax,law)
      go to 80
   27 continue
      call mttax94(data,comnew,stax,law)
      go to 80
   28 continue
      call netax94(data,comnew,stax,law)
      go to 80
   29 continue
      goto 80
   30 continue
      call nhtax94(data,comnew,stax,law)
      go to 80
   31 continue
      call njtax94(data,comnew,stax,law)
      go to 80
   32 continue
      call nmtax94(data,comnew,stax,law)
      go to 80
   33 continue
      call nytax94(data,comnew,stax,law)
      go to 80
   34 continue
      call nctax94(data,comnew,stax,law)
      go to 80
   35 continue
      call ndtax94(data,comnew,stax,law)
      go to 80
   36 continue
      call ohtax94(data,comnew,stax,law)
      go to 80
   37 continue
      call oktax94(data,comnew,stax,law)
      go to 80
   38 continue
      call ortax94(data,comnew,stax,law)
      go to 80
   39 continue
      call patax94(data,comnew,stax,law)
      go to 80
   40 continue
      call ritax94(data,comnew,stax,law)
      go to 80
   41 continue
      call sctax94(data,comnew,stax,law)
      go to 80
   42 continue
      goto 80
   43 continue
      call tntax94(data,comnew,stax,law)
      goto 80
   44 continue
      go to 80
   45 continue
      call uttax94(data,comnew,stax,law)
      go to 80
   46 continue
      call vttax94(data,comnew,stax,law)
      go to 80
   47 continue
      call vatax94(data,comnew,stax,law)
      go to 80
   48 continue
      goto 80
   49 continue
      call wvtax94(data,comnew,stax,law)
      go to 80
   50 continue
      call witax94(data,comnew,stax,law)
   80 continue
      comnew(74)=stax
      return
      end

c   ALABAMA
c   State 1
c
c   Updated through 1994
c
      subroutine altax94(data,comnew,statax,law)
      common/calc/hy,rent,
     & agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real tab(2,4),tab82(2,3),fedtax

c     tab arrays hold data on tax increments and rates
      real data(100), comnew(100)
      data tab / 1000., 1.5, 3000., 3., 5000., 4.5, 1.e20,5./
      data tab82/1000., 2.0, 6000., 4., 1.e20, 5./


      rt=0.
c   AGI
c   no dividend exclusion
      agi=comnew(2)+divexc(data,comnew,law)-comnew(78)                                   !untax
c   no capital gain treatment- use entire capital gain
      agi=agi+(comnew(5)-comnew(6))                                                  !fullcg/capgn
      if(law.le.1981) then
        alimony=data(23)+data(62)
        agi=agi-alimony
        agi=agi+comnew(12)+comnew(14)                                                !ira/kghlim
      endif
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)                             !twoded
      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi
      if(law.ge.1987) agi=agi-data(26)                                               !moving expen

      if(law.le.1981) then
        stded=twn(.1*agi,0.,data(7)*1000.)                                        !taxpayer exem
      else if(law.ge.1982) then
        stded=twn(.2*agi,0.,data(7)*2000.)
      endif


c     XITDED
      xitded=comnew(24)-data(50)                                                     !deduc/state&local tax
      if(law.ge.1982) xitded=xitded+socsec(data,law)+data(43)+data(44)              !selfempl/SSontips
      xitded=xitded-comnew(20)                                                       !medical
      ag=max(0.,agi)
      xitded=xitded+max(0.,data(48)+data(49)+data(47)-(.04*ag))                           !drugs/dental
      if(law.le.1981)xitded=xitded-max(0.,comnew(23)-ag*.15)                         !char
      if(law.le.1987)xitded=xitded-data(26)                                          !moving expens

c   accounts for deduction of fed inc tax
c   tax based on withholding; don't account for credits
      fedtax=max(comnew(1)-comnew(64)+comnew(58)+comnew(59),0.)                      !tax/addtax/credit/earncr
      deduc=max(stded,xitded)+fedtax


c     EXEMPTIONS
      if(data(2).eq.4.or.data(2).eq.7.or.data(2).eq.2)then
        exemp=3000.
      else
        exemp=1500.
      endif
      exemp=exemp+300*data(8)
      taxinc=max(0.,agi-deduc-exemp)
      if(law.le.1981) then
        call look(tab, taxinc,4,n,statax,1.,0.,rt)
      else if(law.ge.1982) then
        taxy=taxinc
        if(data(2).eq.2)taxy=taxinc/2.
        call look(tab82,taxy,3,n,statax,1.,0.,rt)
        if(data(2).eq.2)statax=statax*2.
      endif
c    deduction for solar energy credit; non-refundable
      solcrd=0.
      if(law.ge.1981.and.law.le.1986)solcrd=data(38)                                 !energy crdt
      statax=max(0.,statax-solcrd)

      return
      end


c   ALASKA
c   State 2
c
c
c
c   EAC revised Summer 1994
c
c     tax abolished for 1979 on
c     maximum tax on earned income not included
c     alternative tax on captial gains not included
c     aktab (x,1) for single people
c     aktab (x,2) for married filing jointly, surviving spouses
c     aktab (x,3) for heads of household
c
      subroutine aktax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension aktab1(2,25),aktab2(2,25),aktab3(2,25),cred(1977:1988)
      real dum1a(30), dum1b(20), dum2a(30), dum2b(20), dum3a(30),
     &  dum3b(20)
      equivalence (aktab1(1,1),dum1a(1)), (aktab1(1,16),dum1b(1))
      equivalence (aktab2(1,1),dum2a(1)), (aktab2(1,16),dum2b(1))
      equivalence (aktab3(1,1),dum3a(1)), (aktab3(1,16),dum3b(1))
      data dum1a  / 2000., 3., 4000., 3.5, 6000., 4.,   8000., 5.,
     & 10000.,2.5, 12000., 6.,14000., 7., 16000., 7.5, 18000., 8.,
     & 20000.,8.5, 22000., 9., 26000.,9.5,32000., 10., 38000., 10.5,
     & 44000., 11. /
      data dum1b /
     &  50000., 11.5,  60000., 12., 70000., 12.5, 80000., 13.,
     &  90000., 13.5, 100000., 14.,150000., 14.,   1.e20, 14.5,
     &      0.,  0.,       0.,  0. /
      data dum2a /
     &   4000., 3.,  8000., 3.5, 12000., 4.,  16000., 5.,   20000.,5.5,
     &  24000., 6., 28000., 7.,  32000., 7.5, 36000., 8.,   40000.,8.5,
     &  44000., 9., 52000., 9.5, 64000., 10., 76000., 10.5, 88000.,11./
      data dum2b /
     &  100000., 11.5, 120000., 12., 140000., 12.5, 160000., 13.,
     &  180000., 13.5, 200000., 14., 300000., 14.,    1.e20, 14.5,
     &       0.,  0.,       0.,  0. /
      data dum3a /
     &    2000., 3.,   4000., 3.5,  6000., 4.,   8000., 4.5, 10000.,5.,
     &   12000., 5.5, 14000., 6.,  16000., 6.5, 18000., 7.,  20000.,7.,
     &   22000., 7.5, 24000., 8.,  28000., 8.5, 32000., 9., 38000.,9.5/
      data dum3b /
     &   44000., 10., 50000., 10.5,  60000., 11., 70000., 11.5,
     &   80000., 12., 90000., 12.5, 100000.,13., 150000., 13.5,
     &   200000., 14., 1.e20, 14.5 /
      data cred/0.,100.,200.,300.,8*0./
      statax=0.
      rt=0.
      if(law.ge.1979)return
      agi = comnew (2)
c    1978 0 bracket used instead of 1974
      stded=2200.
      if(data(2).eq.2..or.data(2).eq.5.) stded=3200.
      if(data(2).eq.3..or.data(2).eq.6.) stded=1600.
      deduc=stded
      taxinc = agi - deduc
      m = 1
      if(data(2).eq.2..or.data(2).eq.5.) m=2
      if(data(2).eq.7..or.data(2).eq.4.) m=3
      if (m.eq.1) call look(aktab1,taxinc, 23,n, statax,1.,0.,rt)
      if (m.eq.2) call look(aktab2,taxinc, 23,n, statax,1.,0.,rt)
      if (m.eq.3) call look(aktab3,taxinc, 25,n, statax,1.,0.,rt)
c   minimum tax
      statax=statax+.16*.15*data(81)
      txcred=cred(law)
      if(data(2).eq.2.)  txcred=txcred*2.
      credit=min(50.,data(35))                                                       !political contibutions
      statax=max(0.,statax-credit-txcred)
1     format(1x,10f8.0)
      return
      end


c     ARIZONA
c     State 3
c  missing 1986--1989 tax forms so can't check
c  problem with property tax???

c    Updated through 1994

      subroutine aztax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,rcred,cred,credit,rt
      real data(100),comnew(100),tab(2,7),proptb(2,22), fctr
      real taba(2,5), tabb(2,5), tab94m(2,5), tab94s(2,5)
c    real ptabb(2,20), ptaba(2,20)
      real aif(1977:1994),rtab(1977:1994),rfrac(1977:1994)
      real brkif(1977:1994), fedtax, ptab(2,22)
      data proptb /  1750., 225., 1850., 215., 1950., 206., 2050.,250.,
     &  2150., 185., 2250., 175., 2350., 165., 2450., 155., 2550.,145.,
     &  2650., 135., 2750., 125., 2850., 115., 2950., 105., 3050., 95.,
     &  3150.,  86., 3250.,  75., 3350.,  65., 3450.,  55., 3550.,45.,
     &  3650.,  35., 3750.,  25., 1.e20,   0./
      data ptab/     1750.,   0., 1850.,   0., 1950.,   0., 2050.,  0.,
     &  2150.,   0., 2250.,   0., 2350.,   0., 2450.,   0., 2550.,  0.,
     &  2650.,   0., 2750.,   0., 2850.,   0., 2950.,   0., 3050.,  0.,
     &  3150.,   0., 3250.,   0., 3350.,   0., 3450.,   0., 3550.,  0.,
     &  3650.,   0., 3750.,   0., 1.e20,   0./
c NOT SURE WHAT PTABA OR PTABB DO. THEY ARE NEVER USED?
c     data ptaba/     1750.,  502.,  1850., 479., 1950.,  457.,  2050.,  435.,
c    &  2150.,  412., 2250.,  390.,  2350., 368., 2450.,  348.,  2550.,  323.,
c    &  2650.,  301., 2750.,  279.,  2850., 256., 2950.,  234.,  3050.,  212.,
c    &  3150.,  189., 3250.,  167.,  3350., 145., 3450.,  123.,  3550.,  100.,
c    &  3650.,  78.,  3750.,  56.,   1.e20,   0./
c     data ptabb/   2500.,   502.,  2650., 479., 2800.,  457.,  2950.,  435.,
c    &  3100., 412., 3250.,   390.,  3400., 368., 3550.,  348.,  3700.,  323.,
c    &  3850., 301., 4000.,   279.,  4150., 256., 4300.,  234.,  4450.,  212.,
c    &  4600., 189., 4750.,   167.,  4900., 145., 5050.,  123.,  5200.,  100.,
c    &  5350., 78.,  5500.,   56.,   1.e20,   0./
      data tab/      1000.,   2., 2000.,   3., 3000.,   4., 4000.,  5.,
     &  5000.,   6., 6000.,   7., 1.e20,   8./
      data taba/      10000.,   3.8, 25000.,   4.4, 50000.,   5.25,
     &                150000.,  6.5,  1.e20,   7./
      data tabb/      20000.,   3.8, 50000.,   4.4,  100000.,   5.25,
     &                300000.,  6.5,  1.e20,   7./
      data tab94s/     10000.,  3.25, 25000.,   4., 50000., 5.05,
     &                150000., 6.4, 1.e20, 6.9/
      data tab94m/ 20000., 3.25, 50000., 4., 100000., 5.05, 300000.,
     &            6.4, 1.e20, 6.9/
      data rtab/50.,83.,92.,107.,120.,130.,132.,4*100.,85.,6*70./
      data aif/1.0, 1.101, 1.226, 1.422, 1.589, 1.729, 1.759, 1.834,
     &       1.941, 1.996, 2.045, 2.125, 2.229, 5*1./
      data rfrac/7*.1,11*.05/
      data brkif/6*1., 1.1017, 1.061, 1.123, 1.155, 1.183, 1.229, 1.29,
     &           5*1./

c indexing covers everything.
c
      rt=0.
c     AGI
      agi=comnew(2)+data(22)                                                         !alimony
      if(law.le.1980)agi=agi+divexc(data,comnew,law)
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)                             !2earner ded
      if(law.ge.1984)agi=agi-comnew(79)                                              !SS
c     federal tax deduction is only for withholding and estimated
c       tax payments; don't include credits for this reason
      fedtax=max(0.,comnew(1)-comnew(64)+comnew(59)+comnew(58))                      !fedtx-addtax+earncr+credit
      if(law.le.1989)agi=agi-fedtax                                                  !fedtax no longer deduct


c     EXEMP
      mst=data(2)
      txp=data(7)
      if(law.le.1989)then
        if(mst.eq.4.or.mst.eq.7)txp=txp+1.
        exemp=(((txp+data(9))*1000.)+(data(8)*600.)+(data(10)*500.))*                !exemp indexed for inflation
     &     aif(law)
      endif
      if(law.le.1978)exemp=exemp-xif(mst.eq.4.or.mst.eq.7,
     &  min(data(8),1.)*600.*aif(law))
      if(law.ge.1990)exemp=((txp+data(8))*2000.)+                                    !exemp no longer indexed
     &  ((data(9)+data(10))*1500.)
      if(law.ge.1992)exemp=((txp+data(8))*2100.)+                                    !exemp no longer indexed
     &  (data(9)*1750.)+(data(10)*1500.)
      if(law.ge.1993)exemp=((txp+data(9))*2100.)+
     & (data(8)*2300.)+(data(10)*1500.)

c     DEDUCTIONS
      if(law.le.1983) then                                                           !double indexing
        fctr=nint(aif(law)*10.)/10.
      else if(law.eq.1984.or.law.eq.1985) then
        fctr=nint(aif(law)*100.)/100.
      else if(law.ge.1986) then
        fctr=aif(law)
      endif
      if(law.le.1989)stded=twn(.1*fctr*agi,0.,txp*500.*aif(law))
      if(law.ge.1990)stded=txp*3500.                                                 !no more indexing
      ag=max(0.,comnew(2))

c what is the difference here between this & medical expenses--see 1992?????????
      health=data(47)+data(48)+data(49)                                               !healinsu+dental+med-meddeduc
      xitded=comnew(24)+health-data(50)-comnew(20)                                    !dedud-stat/loc tax
      if(law.ge.1980)xitded=xitded+min(100.*data(7),data(65))                         !political contrib
      if(hy.lt.6000./data(3)) xitded=xitded+min(data(64),1200.)                       !childcare
      if(law.le.1979)xitded=xitded-data(60)                                           !carryover contrib
      char=data(58)+data(59)+data(60)                                                 !chari+noncash+carryover contrib
      if(law.le.1981)xitded=xitded-max(char-(.2*ag),0.)
c itemized deduction=federal itemized deduct
      if(law.ge.1990)xitded=comnew(24)
      if(law.eq.1992)xitded=comnew(24)-comnew(20)+health-.06*comnew(2)
      if(law.eq.1993)xitded=comnew(24)-comnew(20)+health-.04*comnew(2)
      if(law.eq.1994)xitded=comnew(24)-comnew(20)+health-.02*comnew(2)
      statax=0.

c     state income tax is an allowable deduction after 1980
      do 120 iter=1,2
        if(law.ge.1980)xitded=xitded+statax
        deduc=max(stded,xitded)
        taxinc=max(agi - deduc - exemp,0.)
        if(law.le.1989) then
          call look(tab,taxinc,7,n,statax,brkif(law),0.,rt)
        else if(law.ge.1990.and.law.le.1993)then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.7)then
            call look(taba,taxinc,5,n,statax,brkif(law),0.,rt)
          else
            call look(tabb,taxinc,5,n,statax,brkif(law),0.,rt)
          endif
        else if(law.ge.1994) then
          if(data(2).eq.2.or.data(2).eq.4) then
            call look(tab94m,taxinc,5,n,statax,1.,0.,rt)
          else
            call look(tab94s,taxinc,5,n,statax,1.,0.,rt)
          endif
        endif
        comnew(90)=statax                                                            !what is comnew(90)????
120   continue
c      this continue statement was originally located farther down
c      in the program, but it should go here because the state tax
c      deduction is based on withholding;  the credits would not
c      be accounted for in the withholding equation.



c res energy credit; non-refundable;  appears to follow approx fed %
      solcrd=min(data(38),1000.)
      statax=max(0.,statax-solcrd)

c refundable property tax credit
c after 1989 no longer indexes
      pcred=0.
      rcred=0.
      more=0.
      pens=data(72)+data(20)+data(91)                                                !partax pens/fully tax/gross SS
      if(data(2).ne.1..or.data(8).ne.0.)more=1.
      if(data(9).gt.0.or.pens.gt.0) then
          do 20 i=1,21
             ptab(1,i)=proptb(1,i) + (750.*more)
             ptab(2,i)=proptb(2,i)*aif(law)
20        continue
          pcred=tablk(ptab,22,hy,data)
      endif

c renters credit; changes after 1989
      if(law.le.1989)rcred=twn(rfrac(law)*rent,0.,rtab(law))
      if(law.ge.1990)then
          if(agi.le.25000.)rcred=min(twn(rfrac(law)*rent,0.,
     &     rtab(law)),55.)
          if(agi.gt.25000.)rcred=0
      endif
      if(law.ge.1992)rcred=0                                                         !renters credit no longer deduct

      credit=max(pcred,rcred)
      statax=max(0.,statax-credit)
      return
      end



c  ARKANSAS
c  State 4

c  Updated through 1994
c
      subroutine artax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension tab(2,6)
      data tab / 3000., 1., 6000., 2.5, 9000., 3.5, 15000., 4.5,
     &  25000., 6., 1.e20, 7. /

      rt=0.
c     AGI
      capgn=comnew(5)-comnew(6)                                                      !no exclusion-cg
      divs=data(12)-comnew(4)                                                        !no exclusion-divs
      intinc=min(xif(law.le.1986,150.*data(7)),data(14))
      alimony=data(62)-data(23)
      pension=data(20)+data(72)
      pendis=pension+comnew(82)                                                      !disab pay
      agi=comnew(2)+capgn+divs-intinc-data(22)+data(26)-                             !statax refund
     & comnew(78)                                                                    !disab
      if(law.eq.1982) then
        agi=agi+max((comnew(12)-1500.-xif(data(2).eq.2,875.)),0.)                    !ira
        agi=agi+max((comnew(14)-7500.),0.)                                           !keough
      endif
      if(law.lt.1983) agi=agi+alimony
      if(law.eq.1983)agi=agi-min(1000.,pension)
      if(law.eq.1984)agi=agi-min(2000.*data(7),pension)
      if(law.ge.1985)agi=agi-min(6000.*data(7),pendis)
      if(law.ge.1989)agi=agi-data(26)                                                !moving exp
      if(law.ge.1990)agi=agi+xif(pendis.ge.6000.,pendis-6000.)

c     DEDUCTIONS
      stded=twn(.1*agi,0.,1000./data(3))
c     non-itemizer charitable contribution
      if(law.ge.1983.and.law.le.1986)stded=stded+comnew(81)                          !charni
      xitded=comnew(24)-data(50)                                                     !deduc/state&local tax
      mst=data(2)
      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc)
      call look(tab,taxinc,6,n,statax,1.,0.,rt)


c low income tax table before 1991
      if(data(10).eq.0.and.data(9).eq.0.and.data(8).le.2) then
        if(law.le.1990)then
          if(mst.eq.1.and.taxinc.le.3100.) then
            statax=aint((taxinc-2990.)/10)
            if(taxinc.lt.3010.)statax=0.
          else if(mst.eq.2.and.data(8).eq.0.and.agi.le.4100.) then
            statax=aint(((taxinc-3990.)/10))*1.2
            if(taxinc.lt.4008.)statax=0.
          else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) then
            if(data(8).eq.1.and.agi.le.4600.) then
              statax=aint(((taxinc-4490.)/10))*1.7
              if(taxinc.lt.4505.)statax=0.
            endif
            if(data(8).eq.2.and.agi.le.5100.) then
              statax=aint(((taxinc-4990.)/10))*1.1
              if(taxinc.lt.5004.)statax=0.
            endif
          endif
        endif
      endif

c low income tax table after 1991:numbers approximate w/in $10
      if(data(10).eq.0.and.data(9).eq.0.and.data(8).le.2.and.
     & data(2).ne.6.and.data(2).ne.3.and.law.ge.1991)then
        if(mst.eq.1..and.taxinc.le.11400.) then
          if(taxinc.lt.5500.)statax=0.
          if(taxinc.ge.5500.)statax=(taxinc-3000.)*.001                           !extrapolated from low inc tax table
          if(taxinc.ge.8400.)statax=(taxinc-3000.)*.002                           !no exact formulas given
          if(taxinc.ge.10600.)statax=(taxinc-2500.)*.002
        else if((mst.eq.2.or.mst.eq.5).and.taxinc.lt.16200.) then
          if(taxinc.lt.10000.)statax=0.
          if(taxinc.ge.10000.)statax=(taxinc-3000.)*.001
          if(taxinc.ge.11000.)statax=(taxinc-2000.)*.001
          if(taxinc.ge.13000.)statax=(taxinc-1500.)*.002
          if(taxinc.ge.14000.)statax=(taxinc-500.)*.002
        else if((mst.eq.4.or.mst.eq.7).and.taxinc.lt.16200.) then
          if(taxinc.lt.7200.)statax=0.
          if(taxinc.ge.7200.)statax=(taxinc-3000.)*.001
          if(taxinc.ge.11600.)statax=(taxinc-2000.)*.002
          if(taxinc.ge.13000.)statax=(taxinc-1500.)*.002
          if(taxinc.ge.14000.)statax=(taxinc-500.)*.002
        endif
      endif

c EXEMPTIONS
      gcred=17.50*(data(7)+data(9)+data(10))+6.*data(8)
      if(law.ge.1987) then
        gcred=20.*(data(7)+data(9)+data(10)+data(8))
        if(mst.eq.4.or.mst.eq.7)gcred=gcred+20.
      endif
      dep=min(data(8),2.)
      chcr=.1*comnew(53)
      if(law.eq.1982)chcr=min(chcr,40.*dep)
      credit=chcr+gcred+data(55)
      statax=max(statax-credit,0.)
      if(law.ge.1990)statax=statax-xif(data(9).gt.0.and.pendis.lt.6000.
     & ,20.*data(9))
70    continue
      return
      end


c   CALIFORNIA
c   State 5
c
c   Updated to 1994

      subroutine catax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(103),comnew(100),aif(1977:1994), ira, iralim, iramax
      real tab77s(2,11),tab77h(2,11),tab87s(2,6),tab87h(2,6), keogh
      real tab82s(2,12),tab82h(2,12),tab3s(2,12),tab3h(2,12)
      real tab1s(2,11), tab1h(2,11), tab2s(2,6), tab2h(2,6), kghlim
      dimension rtabm(1977:1994),rtabs(1977:1994), xmpaif(1977:1994)
      real lowtab(2,6), ltab2(2,6), lowcr, aiftab(1977:1994), kghmax
      real noncr, amtaxh(2,12), amtaxs(2,12), aiflow(1977:1994),
     & aifrent(1991:1994)
      real tab91h(2,8), tab91s(2,8), tab4h(2,8), tab4s(2,8)
c   need to multiply tax brackets by infl. adj. factor
      data tab77s/2000.,  1.,  3500.,  2.,  5000.,  3.,  6500.,  4.,
     &            8000.,  5.,  9500.,  6., 11000.,  7., 12500.,  8.,
     &           14000.,  9., 15500., 10.,  1.e20, 11./
      data tab77h/4000.,  1.,  6000.,  2.,  7500.,  3.,  9000.,  4.,
     &           10500.,  5., 12000.,  6., 13500.,  7., 15000.,  8.,
     &           16500.,  9., 18000., 10.,  1.e20, 11./
      data tab82s/1580., 0., 4680., 1., 7080., 2., 9380., 3., 11680.,
     &           4., 14080., 5., 16480., 6., 18680., 7., 21180., 8.,
     &           23380., 9., 25780., 10., 1.e20, 11./
      data tab82h/3070., 0., 9270., 1., 12270., 2., 14670., 3., 16970.,
     &           4., 19270., 5., 21570., 6., 23970., 7., 26170., 8.,
     &           28570., 9., 30870., 10., 1.e20, 11./
      data tab87s/3650.,  1.,  8650.,  2., 13650.,  4., 18950.,  6.,
     &           24050.,  8.,  1.e20, 9.3/
      data tab87h/7300.,  1., 17300.,  2., 22300.,  4., 27600.,  6.,
     &           32599.,  8.,  1.e20, 9.3/
      data tab91s/4394., 1., 10414., 2., 16435., 4., 22816., 6.,
     &           28835., 8., 100000., 9.3, 200000., 10., 1.e20, 11./
      data tab91h/8789., 1., 20829., 2., 26848., 4., 33229., 6.,
     &           39249., 8., 136115., 9.3, 272230., 10., 1.e20, 11./
      data lowtab/10900., 1., 12600.,  .8, 14300., .6, 16000.,  .4,
     &            17700., .2,  1.e20,  0./
      data ltab2/     0., 1.,     0., .8,      0., .6,     0.,  .4,
     &                0., .2,  1.e20,  0./
      data tab1s/0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0., 6., 0.,7.,
     &           0., 8., 0., 9., 0.,10., 1.e20,11./
      data tab1h/0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0., 6., 0.,7.,
     &           0., 8., 0., 9., 0.,10., 1.e20,11./
      data tab3s/0., 0., 0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0.,6.,
     &           0., 7., 0., 8., 0., 9., 0., 10., 1.e20, 11./
      data tab3h/0., 0., 0., 1., 0., 2., 0., 3., 0., 4., 0., 5., 0.,6.,
     &           0., 7., 0., 8., 0., 9., 0., 10., 1.e20, 11./
      data tab2s/0., 1., 0., 2., 0., 4., 0., 6., 0., 8., 1.e20, 9.3/
      data tab2h/0., 1., 0., 2., 0., 4., 0., 6., 0., 8., 1.e20, 9.3/
      data tab4s/0.,1.,0.,2.,0.,4.,0.,6.,0.,8.,0.,9.3,0.,10.,1.e20,11./
      data tab4h/0.,1.,0.,2.,0.,4.,0.,6.,0.,8.,0.,9.3,0.,10.,1.e20,11./
      data rtabm/2*37.,12*137.,2*120., 2*0./
      data rtabs/2*37.,5*137.,9*60., 2*0./
      data xmpaif/10*0., 1.02, 1.04, 1.1, 1.16, 1.2, 1.24, 1.28, 1.3/
c     in order to get correct revenue estimates, must take account of
c     the fact that the inflation factors vary slightly
      data aif/1., 1.052, 1.1, 1.29, 1.4, 1.53, 1.51, 1.58, 1.65,
     & 1.71, 1.88, 1.996, 2.07, 2.169, 2.262, 2.343, 2.402, 2.431/
      data aiftab/ 1., 1.052, 1.1, 1.319, 1.43, 1., .987, 1.032,
     & 1.0857, 1.125, 1.,1.048,1.1014,1.153,1.,1.036,1.062, 1.075/
      data aiflow/8*0., 1., 1.035, 1.072, 1.12, 6*1.18/
      data amtaxh/8000., 0.0, 10000., 0.5, 11500., 1.0, 13000., 1.5,
     &           14500., 2.0, 16000., 2.5, 17500., 3.0, 19000., 3.5,
     &           20500., 4.0, 22000., 4.5, 23500., 5.0,  1.e20, 5.5/
      data amtaxs/4000., 0.0,  5500., 0.5,  7000., 1.0,  8500., 1.5,
     &           10000., 2.0, 11500., 2.5, 13000., 3.0, 14500., 3.5,
     &           16000., 4.0, 17500., 4.5, 19000., 5.0,  1.e20, 5.5/
      data aifrent/1., 3*1.036/
c
c     standard deduction, exemptions and tax barackets are indexed

c
      rt=0.
      mst=data(2)
      nfile = int(filing(mst,1.,2.,3.,2.))
c
      txp=data(7)
      if(mst.eq.4.or.mst.eq.5.or.mst.eq.7)txp=2.
      sep=data(3)
      if(law.le.1978) then
        stded=1000.*txp
      else
        stded=1000.*aif(law)*txp
      if(law.ge.1988.and.data(103).ge.1987.and.data(4).eq.1)stded=500.+
     & xif(law.ge.1991,50.)+xif(law.ge.1992,50.)
      endif
      if(law.le.1986) then
        totinc=data(11)+data(14)+data(12)+data(73)+data(74)+data(75)+
     &   data(77)-data(78)+data(21)+data(20)+data(23)+data(24)+
     &   xif(law.le.1982,data(71))+data(79)-data(80)+data(17)
        kghmax=2500.
        einc=data(17)+data(75)+data(79)-data(80)+data(24)+data(21)+
     &   data(11)
        kghlim=min(.1*einc,kghmax)
        if(law.le.1978) then
          iralim=min(.1*einc,2500.)
        else if(law.le.1981) then
          iralim=min(.15*einc,2500.)
        else
          iramax=(1500.+xif(nfile.eq.2,250.))/sep
          iralim=min(.15*einc,iramax)
        endif
        ira=min(data(29),iralim)
        keogh=min(data(28),kghlim)
        adj=data(25)+data(26)+data(27)+data(30)+data(62)+ira+keogh+
     &   xif(law.ge.1979,data(22)+comnew(78))
        xitded=comnew(24)-data(50)-xif(law.ge.1982,stded)
        deduc=max(stded,xitded)
        cg=data(68)+.65*(data(70)+xif(law.ge.1983,data(71)))-data(67)-
     &   data(69)
        if(cg.lt.0.) then
          taxy=totinc-adj-deduc-1510.*txp
          cg=-1.*min(abs(cg),taxy,1000./sep)
        endif
        if(law.eq.1985.or.law.eq.1986) then
          oldex=max(1000.*data(9)-.5*max(totinc-adj-25000.*data(9)/
     &     sep,0.),0.)
          adj=adj+oldex
        endif
        totinc=totinc+cg
        agi=max(totinc-adj,0.)
        charni=0
        if(deduc.eq.stded) then
          if(law.eq.1984)charni=comnew(81)
          if(law.eq.1985)charni=min(.5*data(58),.2*agi)
          if(law.eq.1986)charni=min(data(58),.2*agi)
        endif
        taxinc=max(agi-deduc-charni,0.)
      else
        agi=comnew(2)
        addit=0
        subtrat=data(22)+data(82)+data(92)
        cg=data(68)+data(70)-data(67)-data(69)
        if(cg.lt.0.) then
          cacg=-1*min(abs(cg),3000./sep)
        else
          cacg=cg
        endif
        adjcg=comnew(6)-cacg
        if(adjcg.gt.0.) then
          subtrat=subtrat+adjcg
        else
          addit=addit+adjcg
        endif
        agi=agi+addit-subtrat
        xitded=comnew(24)-data(50)+data(27)
        if(law.ge.1991) then
          if(agi.ge.filing(mstat,100000.,200000.,150000.,100000.)) then
            diff=xitded-.075*comnew(2)-data(49)+data(53)+data(61)
            if(diff.gt.0.) then
              testinc=comnew(2)-filing(mstat,100.,200.,150.,100.)*1000.
              if(testinc.gt.0.) then
                xitded=xitded-min(diff*.8,testinc*.06)
              endif
            endif
          endif
        endif
        deduc=max(stded,xitded)
        taxinc=agi-deduc
      endif
      ajnt=1.
      if(mst.eq.2.or.mst.eq.5)ajnt=2.
      if(law.le.1981) then
        do 20 i=1,10
          tab1s(1,i)=nint(tab77s(1,i)*aiftab(law)/10)*10.*ajnt
          tab1h(1,i)=nint(tab77h(1,i)*aiftab(law)/10)*10.
20      continue
      else if(law.le.1986.and.law.ge.1982) then
        do 25 i=1,11
          tab3s(1,i)=tab82s(1,i)*aiftab(law)*ajnt
          tab3h(1,i)=tab82h(1,i)*aiftab(law)
25      continue
      else if(law.ge.1987.and.law.le.1990) then
        do 30 i=1,5
          tab2s(1,i)=tab87s(1,i)*aiftab(law)*ajnt
          tab2h(1,i)=tab87h(1,i)*aiftab(law)
30      continue
      else if(law.ge.1991) then
        do 35 i=1,7
          tab4s(1,i)=tab91s(1,i)*aiftab(law)*ajnt
          tab4h(1,i)=tab91h(1,i)*aiftab(law)
35      continue
      endif
      hoh=0.
      if(mst.eq.4.or.mst.eq.7)hoh=1.
      if(law.le.1981) then
        if(hoh.ne.1)call look(tab1s,taxinc,11,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab1h,taxinc,11,n,statax,1.,0.,rt)
      else if(law.ge.1982.and.law.le.1986) then
        if(hoh.ne.1)call look(tab3s,taxinc,12,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab3h,taxinc,12,n,statax,1.,0.,rt)
      else if(law.ge.1987.and.law.le.1990) then
        if(hoh.ne.1)call look(tab2s,taxinc,6,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab2h,taxinc,6,n,statax,1.,0.,rt)
      else if(law.ge.1991) then
        if(hoh.ne.1)call look(tab4s,taxinc,8,n,statax,1.,0.,rt)
        if(hoh.eq.1)call look(tab4h,taxinc,8,n,statax,1.,0.,rt)
      endif
      if(law.le.1986) then
        dep=data(8)
        if(mst.eq.4.or.mst.eq.7.or.mst.eq.5)dep=max(0.,dep-1.)
        blnd=data(10)
        exemp=(nint(25.*aif(law))*txp)
        exemp=exemp + (nint(8.*aif(law))*(dep+blnd))
        if(law.eq.1978)exemp=(100*txp) + (8*(dep+blnd))
      else if(law.ge.1987) then
        exemp=50.*xmpaif(law)*(txp+data(9)+data(10)+dep)
      endif
c     low income credit; starts out as an amnt, later a % of tax
      lowcr=0.
      if(law.le.1983) then
        if(hy.le.(10000*txp).and.data(81).lt.1) then
          lowcr=40.*xif(law.ge.1979,aif(law))
          lowcr=nint(max(0.,lowcr-((agi-5000.)*.5)))
        endif
      else if(law.ge.1985.and.law.le.1991) then
        div=1.
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)div=2.
        do 40 i=1,5
           ltab2(1,i)=(lowtab(1,i)*aiflow(law))/div
40      continue
        lowcr=statax*tablk(ltab2,6,agi,data)
      endif
c     child care credit
      chcr=0.
      if(law.le.1984) then
        chmax=min(2000.*data(8),4000.)
        chwage=max(0.,data(11)+data(17))
        chcr=.03*min(chmax,chwage,data(64))
      else if(law.eq.1985.or.law.eq.1986) then
        chcr=.1*comnew(53)
        if(agi.ge.20000)chcr=.05*comnew(53)
      else if(law.ge.1987.and.law.le.1990) then
        chcr=.3*comnew(53)
      else if(law.ge.1991.and.law.le.1992) then
        fagi=comnew(2)
        if(fagi.le.40000.)chcr=.3*comnew(53)
        if(fagi.gt.40000..and.fagi.le.70000.)chcr=comnew(53)/4
        if(fagi.gt.70000..and.fagi.le.100000.)chcr=comnew(53)/5
        if(fagi.gt.100000.)chcr=.15*comnew(53)
      endif
c     credit for elderly
      eld=0.
      if(law.ge.1978.and.law.le.1983) then
        eld=min(data(32),comnew(54))
      else if(law.ge.1984.and.law.le.1991) then
        eld=.5*min(data(32),comnew(54))
      endif
      polcr=0.
      if(law.ge.1987)polcr=min(.25*data(65),25.*txp)
c     energy credit; not related to federal credit, but d38 was best
c       estimate
      encred=data(38)
      noncr=exemp+lowcr+chcr+eld+polcr+encred
c     none of these credits are refundable
      statax=max(0.,statax-noncr)
      iratax=data(42)/4
c     alternative minimum tax
      amt=0.
      prefs=max(0.,data(81)+min(data(17),0.)+data(80))
      pref2=prefs/ajnt
      if(hoh.eq.1)call look(amtaxh,prefs,12,n,amt,1.,0.,art)
      if(hoh.eq.0)call look(amtaxs,pref2,12,n,amt,1.,0.,art)
      amt=amt*ajnt
      amt=max(0.,amt-statax)
      statax=statax+iratax+amt
c rent cred independent of income or rent paid
      if(txp.eq.1)rcred=rtabs(law)*renter(data,comnew)
      if(txp.eq.2)rcred=rtabm(law)*renter(data,comnew)
      if(law.ge.1991.and.agi.gt.(20000.*txp*aifrent(law)))rcred=rcred*.5
      if(law.ge.1991.and.agi.gt.(20500.*txp*aifrent(law)))rcred=0.
      statax=statax-rcred
      return
      end




c  COLORADO
c  State 6
c
c  Updated through 1994

c one change 1992: question on itmzd deduction: addback?????????????

      subroutine cotax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real foodcr,foody,fuelcr,minex,itc,noncr
      integer ym,dm
      dimension data(100), comnew(100), crtab(2,3)
      dimension pmax(1977:1994,4),ylim(1977:1994,2),fmax(1977:1994,4),
     & pnsion(1977:1994)
      dimension tab77(2,11),aif(1977:1994),tab79(2,11)
      dimension surtax(1977:1994)
      data tab77/  1000., 2.5, 2000., 3.0, 3000., 3.5, 4000., 4.0,
     & 5000., 4.5, 6000., 5.0, 7000., 5.5, 8000., 6.0, 9000., 6.5,
     & 10000.,7.0, 1.e20, 7.5/
      data tab79/  1000., 2.5, 2000., 3.0, 3000., 3.5, 4000., 4.0,
     & 5000., 4.5, 6000., 5.0, 6500., 5.5, 8000., 6.0, 9000., 6.5,
     7 10000.,7.5, 1.e20, 8.0/
      data surtax/2*1.,.9,.8,.84,13*1./
      data aif/1.,1.06,1.1342,1.236278,1.33518,4*1.415291,1.42,8*1./
c pmax,fmax,ylim,aif,pnsion, and surtax not used after 1986
c pmax contains variables used in computing the property tax credit:
c   max credit, income exemption for married & single, rent percent
      data pmax/3*410.,15*500., 4300.,2*6700.,15*8700.,  3000.,2*3300.,
     &  15*5000.,  3*.1,15*.2/
c fmax contains the same for fuel tax credit
      data fmax/18*160., 4300.,2*6700.,15*8700.,3000.,2*3300.,15*5000.,
     &  .04,17*.064/
c ylim contains income limits for the property tax & fuel credit
      data ylim/8300.,10800.,16*11200.,  2*7300.,16*7500./
      data crtab / 3000., 16., 4000., 11., 1.e20, 7. /
      data pnsion/3000.,4000.,3*5000.,13*20000./
      if(law.le.1986) then
c       indexing from 1978 to 1982. legislative discretion.

        rt=0.
c       AGI
        agi=comnew(2)-data(22)                                                       !alimony
        if(law.le.1979)agi=agi-(6.65*data(38))                                       !res energy crdt
        if(law.ge.1978)agi=agi-comnew(76)                                            !total child care crdt
        if(law.ge.1979.and.law.le.1983)agi=agi-xjobs(data,law)
        if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)                            !2 earner deduc
c       interest and dividend exclusions
        if(law.ge.1980) then
          agi=agi+divexc(data,comnew,law)
          agi=agi-twn(data(14),0.,200.*data(7))
          agi=agi-twn(data(12),0.,200.*data(7))
        endif
c pnsion exclusions
        agi=agi-twn(data(20)+data(72),0.,pnsion(law)*data(7))                        !fully&part taxable pensions
        fedded=0.
        fedded=max(comnew(1)-comnew(59),0.)                                          !fed inc tax, earned inc crdt
        if(law.le.1981) then
          if(data(20).gt.0.and.(data(20)+data(72)).lt.comnew(2))fedded=
     &     max(0., fedded*((data(20)+data(72))/max(1.,comnew(2))))
        endif
        taxmax=fedded
        if(agi.gt.0.and.comnew(2).gt.0) then
          fedded=twn(fedded*(agi/comnew(2)),0.,taxmax)
        endif


c       Standard Deduction
        if(law.le.1979) then
            if(data(2).ne.3.or.data(2).ne.6) then
                ag=max(0.,agi)
                minex=(1000.*aif(law))/data(3)
                stded=min(.1*ag,(1000.*aif(law))/data(3))
                sub=(comnew(68)*100.)                                                !exemps
                sub=sub+.5*max(0.,(ag-(1000.+comnew(68)*750.)))
                sub=max(0., 800.-sub)
                allow = 200. +(100.*comnew(68))+sub
                allow=min(1000.*aif(law),allow)
                stded=max(stded,allow)
              elseif(data(2).eq.3.or.data(2).eq.6) then
                allow=aif(law)*min(500.,100.+(comnew(68)*100.))
                minex=500.*aif(law)
                stded = min(500.*aif(law),.1*ag)
                stded=max(stded,allow)
             endif
          elseif(law.ge.1980) then
           stded=(1000.*aif(law))/data(3)
           minex=stded
        endif


c       Itemized Deductions
c state and loc var left out on purpose
        xitded=(comnew(24)-data(50))*comnew(26)                                      !deduc,state&loc inc tax,flag itmzd deduc
c gasoline tax: arbitary distance assumed
        xitded=xitded+(49*data(7))+(26*data(8))
        deduc=max(xitded,stded)


c       Exemptions
        if(law.eq.1977) then
            exemp=750*comnew(68)
          elseif(law.ge.1978) then
            exemp = 850.*aif(law)*comnew(68)
        endif
        minex=minex+exemp
c        if(agi.le.minex) return
        taxinc = max(0.,agi - deduc - exemp - fedded)
        if(law.le.1978)call look(tab77,taxinc,11,n,statax,aif(law),
     &     0.,rt)
        if(law.gt.1978)call look(tab79,taxinc,11,n,statax,aif(law),
     &      0.,rt)
c  surtax
        statax=statax*surtax(law)
        if(law.le.1978) then
          statax=statax+.02*max(data(12)+data(14)-5000.*data(7),0.)
         elseif(law.ge.1979) then
          statax=statax+.02*max(data(12)+data(14)-15000.*data(7),0.)
        endif
      else if(law.ge.1987) then
        taxinc=comnew(29)-data(22)
c       pnsion exclusions
        taxinc=taxinc-twn(data(20)+data(72),0.,20000.*data(7))
        statax=taxinc*.05
        altax=.0375*comnew(69)
        statax=statax + max(altax-statax,0.)
      endif
c
c
c     Credits
      credit=0.
      noncr=0.
      if(law.le.1986) then
        fuelcr=0.
        foodcr=0.
        foody=0.
        propcr=0.
        ag=max(0.,agi)
        foody=(ag/(data(7)+data(8)))
        mst=data(2)
        if(law.le.1979) then
          foodcr=(data(7)+data(8))*nint(tablk(crtab,3,foody,data)*
     &     aif(law))
          if(law.ge.1978) then
            if(mst.eq.3.or.mst.eq.6)foodcr=crtab(2,3)*(data(7)+data(8))
          endif
        endif
        encr=0.
        if(law.ge.1980.and.law.le.1986)encr=min(data(38),3400.)                                        !res energy crdt
        itc=0.
        itc=.1*data(33)                                                                !invst crdt
        if(law.le.1978) then
          itc=0.
        else if(law.eq.1979) then
          itc=min(itc,5000./data(3))
        else if(law.eq.1980.or.law.eq.1981) then
          if(law.eq.1981)itc=.15*data(33)
          itc=min(itc,37000./data(3))
        else if(law.ge.1982.and.law.le.1986) then
          itc=min(itc,10000./data(3))
        endif
        ym=0.
        dm=0.
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
          dm= 3.
          ym=2.
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          dm=2.
          ym=1.
        endif
c  income for property credit purposes is larger than agi
        propcr=0.
        fuelcr=0.
        if(data(9).gt.0.or.data(10).gt.0.or.data(2).eq.5) then
          hhy=hy
          if(data(2).eq.3.or.data(2).eq.6) hhy=hy*2.
          if(hhy.le.ylim(law,ym)) then
            propcr=data(09)*((pmax(law,1)-(hhy-pmax(law,dm)))*
     &       pmax(law,4))
            propcr=min(propcr,(data(51)+.2*rent))
            if(law.eq.1977)propcr=propcr+.1*(data(51)+.15*rent)                        !real estate crdt
c           rent used as proxy for heat expense.
            if(law.ge.1979.and.law.le.1986)then
              fuelcr=data(9)*((fmax(law,1)-(hhy-fmax(law,dm)))*
     &         fmax(law,4))
              fuelcr=min(fuelcr,(.1*rent))
            endif
         endif
        endif
        noncr=itc+encr
        credit=propcr+fuelcr+foodcr
      endif
      statax=max(0.,statax-noncr)
      statax=max(0.,statax-credit)
1     format(6(1x,f8.0))
2     format(6(1x,a8))
      return
      end


c
c  CONNECTICUT
c  State 7
c  Updated through 1994
c  until 1991 Conneticut just had tax on cap gains,interest & dividends.
c  In 1991 Conneticut enacted a flat rate income tax

      subroutine cttax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,10),tab84(2,6),tab85(2,13),tab86(2,12),
     & tab89(2,14), tab91(2,14)
      dimension Bsin(2,5),Bhead(2,5),Bjoin(2,5)
      dimension data(100),comnew(100)

c arrays for Tax Table B:Personal Tax Credit Percentages
      data Bsin/15000.,.75,20000.,.35,25000.,.15,48000.,.10,48001.,0./
      data Bhead/24000.,.75,34000.,.35,44000.,.15,74000.,.10,74001.,0./
      data Bjoin/30000.,.75,40000.,.35,50000.,.15,96000.,.10,96001.,0./

c  arrays for conn cap gains,interest,& dividends
      data tab/20000.,0.,22000.,.01,24000.,.02,28000.,.03,
     &     30000.,.04,35000.,.05,40000.,.06,
     &     50000.,.075,100000.,.08,1.e20,.09/
      data tab84/50000.,0.,60000.,.06,70000.,.08,80000.,.1,100000.,.12,
     & 1.e20,.13/
      data tab85/50000., 0.,54000.,.01,58000.,.02,62000.,.03,66000.,.04,
     &           70000.,.05,74000.,.06,78000.,.07,82000.,.08,
     &           86000.,.09,90000.,.10,100000.,.12,1.e20,.13/
      data tab86/54000., 0.,58000.,.01,62000.,.02,66000.,.03,70000.,.04,
     &           74000.,.05,78000.,.06,82000.,.07,86000.,.08,90000.,.09,
     &           100000.,.11,1.e20,.12/
      data tab89/54000., 0.,  56000., .01, 58000., .02, 60000., .03,
     &           62000.,.04,  66000., .05, 70000., .06,
     &           74000.,.07,  78000., .08, 82000., .09,
     &           86000.,.10,  90000., .11, 100000.,.13, 1.e20,  .14/
      data tab91/54000.,  0., 56000., .075,58000., .015, 60000., .02,
     &           62000., .028,66000., .035,70000., .04,  74000., .048,
     &           78000., .055,82000., .06, 86000., .068, 90000., .075,
     &           100000.,.088,  1.e20, .095/
      rt=0.
c  AGI
      subract=data(22)+xif(law.le.1993,data(26))                                                            !ssagi+divexclusion+moving+stat/localtax
      agi=comnew(2)
      if(law.ge.1985)agi=agi-comnew(79)
      if(law.ge.1991)agi=agi-subract

c Exemptions
      if(law.le.1990)exemp=(data(7)+data(9)+data(10))*100.
c exemptions after 1991 based on agi and marital status
c  single exemption 1991
      if(law.ge.1991.) then
        if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)then
          nagi=int((agi-24000.)/1000.)+1
          if(agi.le.24000.) exemp=12000.
          if(agi.ge.24001.) exemp=12000.-(nagi*1000.)
          if(agi.ge.35000.) exemp=0.
        endif
      endif
c head of household exemption 1991
      if(law.ge.1991.and.(data(2).eq.4.or.data(2).eq.7))then
        nagi=int((agi-38000.)/1000.)+1
        if(agi.le.38000.) exemp=19000.
        if(agi.ge.38001.) exemp=19000.-(nagi*1000)
        if(agi.ge.56001.) exemp=0.
      endif
c married filing jointly or widower exemption 1991
      if(law.ge.1991.and.(data(2).eq.2.or.data(2).eq.5))then
        nagi=int((agi-48000.)/1000.)+1
        if(agi.le.48000.) exemp=24000.
        if(agi.ge.48001.) exemp=24000.-(nagi*1000.)
        if(agi.ge.71001.) exemp=0.
      endif
c Cap Gains, Dividends, and Interest Liability
      gain=comnew(6)+data(18)
      cgtax=max(0.,(gain-exemp)*.07)
      divint=data(12)+data(14)                                                    !dividends+interest
      if(law.lt.1983)call cttab(tab  ,10,agi,data(12),divtax,rt)
      if(law.ge.1983)call cttab(tab  ,10,agi,divint,divtax,rt)
      if(law.eq.1984)call cttab(tab84,6,agi,divint,divtax,rt)
      if(law.eq.1985)call cttab(tab85,13,agi,divint,divtax,rt)
      if(law.ge.1986)call cttab(tab86,12,agi,divint,divtax,rt)
      if(law.ge.1989)call cttab(tab89,14,agi,divint,divtax,rt)
      if(law.ge.1991)call cttab(tab91,14,agi,divint,divtax,rt)

c Calculation of Tax
      if(law.le.1990)then
        statax=cgtax+divtax
      else if(law.ge.1991)then
        xtax=(agi-exemp)*.045
        rt=.045
        if(data(2).eq.1) credp=tablk(Bsin,5,agi,data)
        if(data(2).eq.4) credp=tablk(Bhead,5,agi,data)
        if(data(2).eq.2.or.data(2).eq.5) credp=tablk(Bjoin,5,agi,data)
        ytax=xtax*credp
        inctax=xtax-ytax
        statax=xif(law.eq.1991,cgtax+divtax)+inctax
        sep=data(3)
        if(law.ge.1993.and.data(81).gt.0.) then
          xprefs=comnew(69)-subract
          if(data(2).eq.3.or.data(2).eq.6.and.xprefs.gt.165000.) then
            if(xprefs.gt.255000.)then
              xprefs=xprefs+22500.
            else
              xprefs=xprefs+.25*(xprefs-165000.)
            endif
          endif
          xemp=sorm(data(2),33750.,45000./sep)
          xln9=max(0.,xprefs-sorm(data(2),112500.,150000./sep))*.25
          xemp=max(0.,xemp-xln9)
          xln11=max(0.,xprefs-xemp)
          if(xln11.gt.0.) then
            if(xln11.gt.(175000./sep)) then
              xln12=(45500./sep)+(xln11-175000.)*.28-xif(law.ge.1994,
     &         3500./sep)
            else
              xln12=xln11*.26
            endif
            if(law.le.1993) then
              amt=max((xln12*.23)-statax,0.)
            else if(law.ge.1994) then
              amt=max(min(xln12*.19,xprefs*.05)-statax,0.)
            endif
          else
            amt=0.
          endif
          statax=statax+amt
        endif
      endif
      return
      end
c
c     DELAWARE
c     State 8
c
c     Updated through 1994

      subroutine detax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,17),tab77(17),tab79(17),tab80(17)
      dimension tab85(17),tab86(17),tab87(17),tab88(17)
      dimension data(100),comnew(100),xmp(1977:1994,3),ded(1977:1994)
      data tab /     1000., 0.,  2000., 0.,  3000., 0.,  4000., 0.,
     &  5000., 0.,   6000., 0.,  8000., 0., 10000., 0., 15000., 0.,
     & 20000., 0.,  25000., 0., 30000., 0., 40000., 0., 50000., 0.,
     & 75000., 0., 100000., 0.,  1.e20, 0./
c Rates change, brackets don't.  Later these rates will be substituted
c  into the "tab" array.
      data tab77/1.6,2.2,3.3,4.4,5.5,6.6,7.7,3*8.8,9.3,9.9,
     &           12.1,13.2,15.4,16.5,19.8/
      data tab79/1.5,2.1,3.15,4.3,5.35,6.4,7.45,8.4,8.5,8.6,
     &           9.05,9.65,11.55,12.8,14.45,15.5,16.65/
      data tab80/1.4,2.0,3.0,4.2,5.2,6.2,7.2,8.0,8.2,8.4,8.8,9.4,
     &           11.,12.2,3*13.5/
      data tab85/1.3,1.8,2.6,3.8,4.7,5.6,6.5,7.2,7.4,7.6,7.9,8.5,
     &           9.9,11.0,3*12.2/
      data tab86/1.2,1.6,2.4,3.5,4.3,5.1,5.9,6.6,6.7,6.9,7.2,7.7,
     &           9.0,4*9.7/
      data tab87/1.0,1.4,2.2,3.2,3.9,4.6,5.4,6.0,6.1,6.3,6.5,7.0,8.2,
     &           4*8.8/
      data tab88/0.,0.,3.1,2*3.2,3*5.0,2*6.,6.6,7.0,7.6,
     &           4*7.7/
      data xmp/8*600.,800.,2*1000.,7*1250., 11*1.0,7*0., 10*0.,2*.25,
     & 6*.5/
      data ded/10*.2,8*1.e20/
      do 20 i=1,17
         if(law.eq.1977.or.law.eq.1978) tab(2,i)=tab77(i)
         if(law.eq.1979) tab(2,i)=tab79(i)
         if(law.ge.1980.and.law.le.1984) tab(2,i)=tab80(i)
         if(law.eq.1985) tab(2,i)=tab85(i)
         if(law.eq.1986) tab(2,i)=tab86(i)
         if(law.eq.1987) tab(2,i)=tab87(i)
         if(law.ge.1988) tab(2,i)=tab88(i)
20    continue

      rt=0.
c   AGI
c    can't add fed tax refund or subtract interest on US obligations
c    adjustment for poor and elderly/can't calculate for disabled
      agi=comnew(2)
      texp=data(7)
      bexp=data(9)+data(10)
      eary=data(11)+data(17)+data(21)                                                !wages+businc+farminc
      pension=data(20)+data(72)                                                      !full+part tax pensions

      if(agi.le.(10000.*texp).and.eary.le.(2500.*texp))
     &  agi=agi-(2000.*bexp)
c     under 60 pnsion exclusion
      agi=agi-(min((2000.*texp),pension))-data(22)                                   !alimony
c     additional pnsion exclusion for those over 60
      if(law.ge.1984) then
        agi=agi-twn((pension-2000.),0.,1000.*data(9))
        agi=agi-comnew(79)                                                           !ssagi
      endif


c     DEDUCTIONS
c     when 1987 data is in use; after 1988 separate filers are allowed
c     different passive real estate losses than fed
      mst=data(2)
      if(law.le.1987) then
        stded=min(1000./data(3),.1*max(0.,agi))
      else if(law.ge.1988) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) then
          stded=1300.
        else
          stded=(1600./data(3))
        endif
      endif
      if(law.ge.1987)stded=stded+(bexp*1000.)

      xitded=comnew(24)-data(50)                                                     !ded-state/local inc tax
      if(law.ge.1981)xitded=xitded+data(34)                                          !foriegn tax crd
      ylimi=ded(law)
      char=data(58)+data(59)+data(60)                                                !char+cash+noncash contribut
      xitded=xitded-max((char-(ylimi*max(0.,agi))),0.)
      if(law.eq.1987) xitded=xitded * 1.12
c limits put on xitded like federal limits
      if(law.eq.1991.and.mst.eq.2)limit =100000.                                     !1991 limit of xitded
      if(law.eq.1991.and.mst.ne.2)limit=50000.
      if(law.eq.1992.and.mst.eq.2)limit =105250.
      if(law.eq.1992.and.mst.ne.2)limit=52625.
      if(law.ge.1991.and.agi.gt.limit)then                                           !problem xitded does not inc all
        xitded=min(.80*xitded,(agi-limit)*.03)                                      !no misc deductions or moving exp
      endif
      deduc=max(stded,xitded)

c     EXEMPTIONS
      num=comnew(68)                                                                 !exemps
      if(law.eq.1989)num=num+data(9)
      if(law.le.1987) then
        exemp=(num*xmp(law,1))+twn(comnew(1),0.,300.*texp)
      else if(law.ge.1988) then
        exemp=(num*xmp(law,1))
      endif

      taxinc = max(0.,agi - deduc - exemp)
      call look(tab,taxinc,17,n,statax,1.,0.,rt)
      cred=comnew(53)*xmp(law,3)                                                     !child care cred
      if(law.ge.1977)cred=cred+ min(5.*data(38),200.)                                !res energy cred
      statax=max(0.,statax-cred)
1     format(1x,10f8.0)
      return
      end


c  DISTRICT OF COLUMBIA
c  State 9
c
c  Status: Updated through 1994


      subroutine dctax94(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
c     xmp and ylowrt should be dimensioned through 1993?
      dimension tab77(2,10), tab87(2,3), xmp(1977:1994)
      dimension prop1(2,7), prop2(2,5), xtra(1987:1994)
      dimension ylowj(0:4,1987:1994)
      dimension ylows(0:2,1987:1994), ylowh(0:2,1987:1994)
      dimension data(100),comnew(100)
      integer dx2
      data tab77 /  1000., 2.,  2000., 3.,  3000., 4.,  4000.,  5.,
     &  5000., 6., 10000., 7., 13000., 8., 17000., 9., 25000., 10.,
     &  1.e20, 11./
      data tab87/  10000., 6., 20000., 8., 1.e20, 10./
      data xmp/10*750.,885.,1025.,1160.,1270.,4*1370/
      data prop1 / 3000., .015, 5000., .02, 7000., .025, 10000.,
     &  .03, 15000., .035, 20000., .04, 1.e20, 100. /
      data prop2 / 5000., .01, 10000., .015 , 15000., .02, 20000.,
     &  .025, 1.e20, 100. /
c     starting points for low income credit
      data ylowj/227.4,  284.7,  267.6,  250.5,  233.4,
     &           293.0,  266.,   242.0,  215.0,  191.0,
     &           293.0,  260.,   227.0,  194.0,  158.0,
     &           302.0,  263.,   227.0,  191.0,  152.0,
     &           317.0,  272.,   230.0,  188.0,  143.0,
     &           353.0,  311.,   272.0,  233.0,  191.0,
     &           371.0,  329.,   290.0,  251.0,  209.0,
     &           392.0,  353.,   317.0,  281.0,  242.0/
      data ylows/93.3, 112.8, 104.7,  116.0, 101.,  83.0,
     &           116., 92.0,   68.0,  122.,  95.0,  65.0,
     &           131., 101.,   68.0,  152.,  125.,  95.0,
     &           161., 134.,  104.0,  173.,  149.,  122./
      data ylowh/40.2, 143.7, 135.6,  140.0, 122.0, 107.,
     &           134., 110.0,  86.0,  137.0, 107.0,  80.,
     &           146., 113.0,  83.0,  170.0, 140.0, 113.,
     &           185., 155.0, 128.0,  200.,  173.,  149./
c     ylowrt for 1989 should be 51
       data xtra/ 60., 56., 51., 2*49., 56., 60., 64./

      rt=0.
      if(law.ge.1988) tab87(2,3)=9.5
C     AGI
      if(law.le.1981) then
        addit=divexc(data,comnew,law)+comnew(12)+comnew(14)+data(30)                   !ira,keogh,other adjust
        subtra=comnew(78)+data(22)+data(26)                                        !estate loss,state inctax refunds,moving expenses
        agi=comnew(2)+addit-subtra
      else if(law.ge.1982) then
        agi=comnew(2)-data(22)                                                     !state inc tax refund
        if(law.ge.1982.and.law.le.1986) then
          agi=agi+ comnew(32)                                                      !2earner deduct
        endif
        if(law.ge.1984)agi=agi-comnew(79)                                          !ssagi benefits
c       government employee pnsion exclusion
        if(law.ge.1986)agi=agi-min(3000.,data(72))                                 !part taxable pensions
      endif


c  Standard Deduction
      if(law.le.1981) then
        stded=twn(.1*agi,0.,1000./data(3))
      else if(law.ge.1982.and.law.le.1986) then
        stded=1000./data(3)
      else if(law.ge.1987) then
        stded=2000./data(3)
      endif

c  Itemized Deductions
      if(law.le.1981) then
        xitded=(comnew(24)-max(comnew(23)-.15*max(agi,0.),0.)-data(60)-             !deduct, charit deduct, carry over contributions
     &   data(65))*comnew(26)                                                       !political contribu, moving expense adjustment
      else if (law.ge.1982) then
        xitded=(comnew(24)-data(50)-data(60))*comnew(26)                            !deduct, stat&local inc tax, carry over, moving expense adjust
      endif
      deduc=max(stded,xitded)
c

c     Exemptions
c  exemptions equal to exemptions of irs code with modifications
      amnt=xmp(law)
      exemp=(data(7)+data(8)+data(9)+data(10))*amnt
      if(data(2).eq.4..or.data(2).eq.7.)exemp= exemp+ amnt

      taxinc=max(0.,agi-deduc-exemp)
      if(law.le.1986) then
        call look(tab77,taxinc,10,n,statax,1.,0.,rt)
      else if(law.ge.1987) then
        call look(tab87,taxinc,3,n,statax,1.,0.,rt)
      endif


c
c     Credits
      polcr=0.
      if(law.le.1983)polcr=twn(comnew(25),0.,25*data(7))                             !flag for itemized deduct
      if(law.eq.1984.or.law.eq.1985)polcr=twn(comnew(25),0.,150*data(7))
      if(law.eq.1986)polcr=comnew(25)
      chcr=0.
      if(law.le.1982) chcr=comnew(76)*.06                                            !total child care credit
      if(law.ge.1983.and.law.le.1988) chcr=comnew(53)*.3                             !child care credit
c     if(law.ge.1989) chcr=comnew(53)*.32

c   refund credit
      pcred=0.
      ptax=0.
      if(hy.le.20000.) then
        qu=data(9)+data(10)
        ptax=max(.15*rent,data(51))                                                  !real estate taxes
        if(qu.ge.1) then
          pcred=max(0.,(ptax-tablk(prop2,5,hy,data)*hy))
        else if(qu.eq.0) then
          pcred=max(0.,(ptax-tablk(prop1,7,hy,data)*hy))
          if(hy.lt.3000)pcred=.95*pcred
          if(hy.ge.3000)pcred=.75*pcred
        endif
        credit=twn(pcred,0.,750.)
      endif

c     low income tax credit
c tables change in 1988, 1989, 1990 is this a correct way of doing it???
c what is dx1 doing???
      ycr=0.
      if(comnew(1).lt.1..and.law.ge.1987) then
        allow=data(7)+data(8)+data(9)+data(10)-1.
        dx2=data(9)+data(10)
        if(data(2).ne.2) dx2=min(data(9)+data(10),2.)
        if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6) then
          ycr=ylowj(dx2,law)/data(3)
          ycr=ycr + xtra(law)*allow
        else if(data(2).eq.1) then
          ycr=ylows(dx2,law) + xtra(law)*allow
        else if(data(2).eq.4.or.data(2).eq.7) then
          ycr=ylowh(dx2,law) + xtra(law)*allow
        endif
      endif
      statax=max(0.,statax-chcr-ycr-polcr)
      statax=max(0.,statax-credit)
      return
      end


c  GEORGIA
c  State 11

c  Updated through 1994
c
      subroutine gatax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension tabs(2,6),tabm(2,6),gmp(7),fmp(7),rtmax(1977:1994)
      dimension xmp(1977:1994)
      data tabs/   750.,   1.,  2250.,  2.,  3750.,  3.,  5250.,  4.,
     &  7000., 5., 1.e20,  6./
      data tabm/  1000.,   1.,  3000.,  2.,  5000.,  3.,  7000.,  4.,
     & 10000., 5., 1.e20,  6./
c     Georgia unemployment income limits
      data gmp/ 20000., 25000., 3*20000., 0., 20000./
c     Federal unemployment income limits
      data fmp/ 12000., 18000., 3*20000., 0., 12000./
c     Retirement income exclusion maximums; not limited to pnsions
      data rtmax/ 5*0., 4*2000, 3*4000.,4*8000.,10000.,11000./
c     exemptions for dependents, age and blindness,& + for hohs w/ deps
      data xmp/ 10*700., 7*1500., 2000./
c
      rt=0.
      mstat=data(2)
      nfile   =    int(filing(mstat,1.,2.,3.,2.))
c     AGI
      agi=comnew(2)                                                                  !like fedagi
      if(law.le.1986)agi=agi-data(22)                                                !state inc tax refunds

c   for years 1982-1986 (inclusive) Georgia used 1981 federal law
      if(law.ge.1982.and.law.le.1986) then                                           !GA has lower ira/keough limit
         stira=twn(data(29)-(comnew(11)-500.),0.,500.)                               !ira, ira limit
         stklim=min(data(28),7500.)                                                  !keough
         if(law.eq.1985.or.law.eq.1986)stklim=min(stklim,.15*comnew(37))             !earned income
         stkeo=max(comnew(14)-stklim,0.)
         agi=agi+stira+stkeo
         agi=agi+comnew(32)                                                          !no two earner deduct
         if(law.eq.1982) then                                                        !div exclu= fed+$200
           agi=agi-twn(data(13),0.,(200./data(3)))                                   !div exclusion, sepret
         endif

         m=data(2)                                                                   !higher inc base for umemploy compensation
         gemp=gmp(m)
         femp=fmp(m)
         stutx=min(.5*max(data(82)+agi-gemp,0.),data(82))
         fdutx=min(.5*max(data(82)+agi-femp,0.),data(82))
         agi=agi+(stutx-fdutx)

         if(data(9).gt.0) then                                                       !lower inc exclus for primary resid sale for old
           if(data(71).ge.(100000/data(3))) then
             glim=(25000/data(3))
             flim=data(71)-(100000./data(3))
             agi=agi+twn(flim,0,glim)
           endif
         endif
      endif

      old=data(9)+data(10)                                                           !retirement limits
      rtexc=0.
      if(old.gt.0) then
        rtexc=min(comnew(2),rtmax(law)*old)
        if(law.ge.1986.and.law.le.1988) then
          if(comnew(37).gt.(1200.*data(7))) rtexc=0.
        endif
        if(law.eq.1989) then
          rter=min(comnew(37),(4000.*data(7)))
          rtexc=min(comnew(2),(rtmax(law)-rter))
        endif
        agi=agi-rtexc
      endif
c

      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi
c     if(law.ge.1982.and.law.le.1986) then
c       jlaw=1981.
c       call nlaw(data,nfile)
c       write(*,*)'after calling fed, jlaw=',jlaw,' law=',law
c       agi=comnew(2)
c     endif

c    EXEMPTIONS
      exemp=(data(7)*1500.)+(data(8)*xmp(law))+                                      !taxpayer & dependent exemp
     & xif(law.le.1986,old*xmp(law))
      if(nfile.eq.3.and.data(8).gt.0) exemp=exemp+800.                               !special exemp: hoh w/ dependent
c
c    STANDARD DEDUCTIONS
      if(law.le.1982) then
        stded=twn(.15*agi,1300./data(3),2000./data(3))                             !sepret
      else if(law.ge.1983.and.law.le.1986) then
        stded=twn(.15*agi,1500.,2000.)
        if(nfile.eq.2) then
          stded=twn(.18*agi,(1700./data(3)),(3000./data(3)))
        endif
      else if(law.ge.1987) then
        stded=2300. + (old*700.)
        if(nfile.eq.2)stded=(3000./data(3)) + (old*700.)
      endif

c    ITEMIZED DEDUCTIONS
      xitded=comnew(24)*comnew(26)                                                   !other inc + moving expens
      if(law.le.1986) then
        schedA=data(50)+data(55)                                                     !state&local inc&other taxes
        xitded=(comnew(24)-schedA)*comnew(26)
c       GA uses 1982 fed medical and casualty provisions, 1983-86
        agix=max(agi,0.)
        gins=min(.5*data(47),150.)                                                   !health insur premium
        gmed=((data(48)-(.01*agix))+data(47)-gins+data(49)-(.03*agix))+              !drugs, health insur prem, other medical
     &    gins
        gxit=max((gmed-comnew(20)),0.)                                               !medical deduct
        if(law.ge.1983)xitded=xitded+gxit
      endif
      deduc=max(xitded,stded)

      taxinc=max(0.,agi-deduc-exemp)
      if(nfile.eq.1) then
          call look(tabs,taxinc,6,n,statax,1.,0.,rt)
        elseif(nfile.ne.1) then
          call look(tabm,taxinc,6,n,statax,1.,data(2),rt)
      endif
c
c   CREDITS
c
      credit=0.
      chcr=0.                                                                        !child care credit
      if(law.ge.1978.and.law.le.1986) then
        chmax=twn(data(8)*2000.,2000.,4000.)
        chexp=min(data(64),chmax,(max(data(11)+data(17),0.)))                        !child care, wages, business net inc
        chcr=chexp*.02
        if(chcr.gt.80.)write(*,*)'Ga child care credit out of range.'
      endif

      ycred=0.                                                                       !low inc credit
      txp=twn(data(7),1.,2.)
      if(nfile.eq.3)txp=2.
      if(agi.le.6029.)then
        ycred=1.
        ycred=max(0.,min((15.*txp),(15.*txp-(agi-(3000.*txp)))))
      endif
      solar=0.
      solar=min(data(38),1000.)                                                      !resident energy credit
      credit=chcr+ycred+solar
      statax=max(0., statax-credit)                                                  !credits cannot exceed liabil
      return
      end


c   HAWAII
c   State 12
c
c   Updated through 1994
c
      subroutine hitax94(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension stab77(2,12),stab87(2,8),stab88(2,8), stab89(2,8)
      dimension htab77(2,12),htab87(2,8),htab88(2,8), htab89(2,8)
      dimension ex77(2,11),ex80(2,11),ex88(2,7)
c    all are Ok,  except hh(pre 1987) -I kept the old value in
      dimension data(100), comnew(100), std(1977:1994,7),
     &   xmp(1977:1994),gencrd(1977:1994),rtab(1977:1994)
      real nover

c   separate tax rates for single&married and heads of households

      data stab77/      500.,  2.25,  1000.,  3.25,   1500.,  4.50,
     &  2000.,  5.00,  3000.,  6.50,  5000.,  7.50,  10000.,  8.50,
     & 14000.,  9.50, 20000., 10.00, 30000., 10.50, 100000., 11.00,
     &  1.e20, 11.00/
      data stab87/     1000.,  2.23,  2000.,  4.25,   3000.,  6.25,
     &  5000.,  7.25, 10000.,  8.25, 14000.,  9.25,  20000.,  9.75,
     &  1.e20, 10.00/
      data stab88/     1200.,  2.25,  2200.,  4.25,   3200.,  6.25,
     &  5200.,  7.25, 10200.,  8.25, 14200.,  9.25,  20200.,  9.75,
     &  1.e20, 10.00/
      data stab89/     1500.,  2.00,  2500.,  4.00,   3500.,  6.00,
     &  5500.,  7.25, 10500.,  8.00, 15500.,  8.75,  20500.,  9.5,
     &  1.e20, 10.00/

      data htab77/      500.,  2.25,  1000.,  2.75,   1500.,  3.90,
     &  2000.,  4.10,  3000.,  5.50,  5000.,  6.60,  10000.,  7.90,
     & 20000.,  9.15, 30000., 10.05, 40000., 10.50,  60000., 10.75,
     &  1.e20, 11.00/
      data htab87/     1000.,  2.25,  2000.,  3.25,   3000.,  5.25,
     &  5000.,  6.25, 10000.,  7.25, 20000.,  8.90,  40000.,  9.80,
     &  1.e20, 10.00/
      data htab88/     1200.,  2.25,  2200.,  3.25,   3200.,  5.25,
     &  5200.,  6.25, 10400.,  7.25, 20400.,  8.90,  40400.,  9.80,
     &  1.e20, 10.00/
      data htab89/     1500.,  2.00,  2500.,  3.00,   3500.,  4.50,
     &  5500.,  5.90, 11000.,  7.25, 21000.,  8.60,  41000.,  9.60,
     &  1.e20, 10.00/


c    arrays for changing excise tax exemption amounts
      data ex77/       5000.,   40.,  6000.,   32.,   7000.,   28.,
     &  8000.,  26.,   9000.,   22., 10000.,   20.,  11000.,   17.,
     & 12000.,  14.,  13000.,   11., 14000.,    8.,  20000.,    6./
      data ex80/       5000.,   48.,  6000.,   39.,   7000.,   34.,
     &  8000.,  32.,   9000.,   27., 10000.,   24.,  11000.,   20.,
     & 12000.,  17.,  13000.,   14., 14000.,   10.,  20000.,    8./
      data ex88/       6000.,   55.,  8000.,   45.,  10000.,   35.,
     & 12000.,  25.,  15000.,   20., 20000.,   15.,  30000.,   10./

      data std/   5*1000., 5*800.,2*1000.,6*1500., 10*1000.,2*1700.,
     &  6*1900.,  10*500., 2*850.,6*950.,  5*1000.,5*800.,2*1500.,
     &  6*1650.,  10*1000.,2*1700.,6*1900.,  10*500., 2*850.,6*950.,
     &  5*1000.,  5*800.,  8*1500./

      data xmp/3*750.,5*1000.,10*1040./
      data gencrd/4*0.,100.,25.,6*1.,125.,60.,4*0./
      data rtab/4*20.,14*50./

      rt=0.
c     AGI
      agi = comnew(2)

c    EXEMPTIONS
      exemp=(data(7)+data(8)+data(9))*xmp(law)
c    disability exemption is exclusive of other exemptions
      if(data(10).gt.0.) then
        exemp=7000.*data(10)
        if(data(10).eq.1.and.data(9).eq.2)exemp=9080.
        if(data(10).eq.1.and.data(9).eq.1)exemp=8040.
      endif

c     DEDUCTIONS
      mst=data(2)
      stded=min(max(0.,.1*agi),std(law,mst))
c    some years non-itemizers deduct a portion of charitable gifts
      if(law.ge.1982.and.law.le.1986)stded=stded+comnew(81)                          !charitable
      xitded=(comnew(24)-data(50))*comnew(26)                                        !(deduct-statloc income tax)*cded
      statax=0.
      do 100 iter=1,2
        xitded=xitded+statax
        deduc=max(xitded,stded)
        taxinc=max(0.,agi - exemp - deduc)
        if (mst.eq.4.or.mst.eq.7) then
             if(law.le.1986)then
                 call look(htab77,taxinc,12,n,statax,1.,0.,rt)
               else if(law.eq.1987) then
                 call look(htab87,taxinc,8,n,statax,1.,0.,rt)
               elseif(law.ge.1988) then
                 call look(htab88,taxinc,8,n,statax,1.,0.,rt)
               elseif(law.ge.1989) then
                 call look(htab89,taxinc,8,n,statax,1.,0.,rt)
             endif
        elseif(mst.ne.4.and.mst.ne.7) then
             taxy=taxinc
             if(mst.eq.2)taxy=taxinc/2.
             if(law.le.1986)then
                 call look(stab77,taxy,12,n,statax,1.,0.,rt)
               else if(law.eq.1987) then
                 call look(stab87,taxy,8,n,statax,1.,0.,rt)
               else if(law.eq.1988) then
                 call look(stab88,taxy,8,n,statax,1.,0.,rt)
               else if(law.ge.1989) then
                 call look(stab89,taxy,8,n,statax,1.,0.,rt)
             endif
             if(mst.eq.2)statax=statax*2.
        endif
100   continue


c   CREDITS
c   credits which can not exceed total tax amount
c     lose 1% for each 2K income over 10000.
      nover=min(5.,aint((agi-10000.)/2000.))
      child=0.
      if(law.le.1989)child=comnew(76)*(.15-(nover*.01))                                             !total child care crdt
      if(law.ge.1990)child=comnew(76)*(.25-(nover*.01))                                             !total child care crdt
c child care never previously included???
      credit=(gencrd(law)*(data(7)+data(8))) + child
      if(law.ge.1979)credit=credit+data(34)                                          !foriegn tax crdt
      if(law.le.1979) credit=credit+.5*data(35)                                      !political contributions
      if(law.ge.1981.and.law.le.1986)credit=credit+(.6*data(38))                     !res energy credit
c not able to calc energy conservation credit (1990):not in PC Tax files
c not able to calc new employee credit(1990):not in PC Tax files
      statax=twn(statax-credit,0.,statax)

c   credits which can be included in a refund
c   actual law treats surviving spouse as joint return
      xnum=comnew(68)+xif(mst.eq.5,1.)                                               !exemps
      rcred=xif(law.le.1988.and.agi.lt.20000..and.rent.gt.1000.,
     &                  rtab(law)*xnum)
      rcred=xif(law.ge.1989.and.agi.lt.30000..and.rent.gt.1000.,
     &                  rtab(law)*xnum)
c renters credit 30% of fed credit (1990), but can't find variable for low inc rent credit
      rcred=rcred*max(data(9),1.)
      if(law.le.1979)then
          exc=tablk(ex77,11,agi,data)*max(data(9),1.)
        else if(law.ge.1980.and.law.le.1987) then
          exc=tablk(ex80,11,agi,data)*max(data(9),1.)
        elseif(law.ge.1988) then
          exc=tablk(ex88,7,agi,data)*max(data(9),1.)
      endif
      foodcr=0
      if(law.ge.1987)foodcr=45.*(data(7)+data(8))
      if(law.ge.1990)foodcr=55.*(data(7)+data(8))
      refcr=exc+foodcr
      statax=max(0.,statax - refcr)


c     if(law.eq.1981.and.agi.lt.12000.and.data(8).eq.2) then
c      write(*,*)'    agi,  stded, xitded,  exemp, taxinc, statax, credit,
c     &  rcred,  foodcr'
c      write(*,1)agi,stded,xitded,exemp,taxinc,statax,credit,rcred,foodcr
c      endif
c1     format(1x,10f8.0)
      return
      end


c  IDAHO
c  State 13
c

c  Updated through 1994
c
      subroutine idtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(100),comnew(100),itc,aif92(1991:1994)
c    & xmp(1977:1993);
      real tabs77(2,6),tabs87(2,8),tabm77(2,6),tabm87(2,8)
      data aif92/1., 1.05, 1.0845, 1.118/
      data tabs77 /1000., 2., 2000., 4., 3000., 4.5, 4000., 5.5, 5000.,
     &  6.5, 1.e20, 7.5 /
      data tabm77 /2000., 2., 4000., 4., 6000., 4.5, 8000., 5.5, 10000.,
     &  6.5, 1.e20, 7.5 /
      data tabs87 /1000., 2., 2000., 4., 3000., 4.5, 4000., 5.5, 5000.,
     &  6.5,  7500., 7.5, 20000., 7.8, 1.e20, 8.2 /
      data tabm87 /2000., 2., 4000., 4., 6000., 4.5, 8000., 5.5, 10000.,
     &  6.5, 15000., 7.5, 40000., 7.8, 1.e20, 8.2 /
c XMP NEVER USED IN PROGRAM?
c     data xmp/3*750.,5*1000.,1040.,1080.,1900.,1950.,2000., 2050.,
c    &  2150., 2300., 2350./

      sep=data(3)
      rt=0.
c     AGI
c  basically federal agi definition
      agi=comnew(2)
      if(law.ge.1978) then
c       state tax refunds,child care costs,alt energy costs
        agi=agi-data(22)-comnew(76)-data(38)                                         !alimony,1st yr depreciations,res energy crdt
c  wages from jobs credit
        if(law.ge.1979.and.law.le.1986) agi=agi-xjobs(data,law)
        if(law.ge.1984)agi=agi-comnew(79)                                            !ssagi
c       continuing long-term gains exclusion
        if(law.ge.1987)agi=agi-(.6*data(70))                                         !long term gains
      endif


c     Deductions
c State Tax Declaration Phaseout
      tx=data(50)+data(55)
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*(data(50)+data(55))
          endif
        endif
      endif
      xitded=max(0.,comnew(24)-tx)
c standard deduction equals fed standard deduction most years
      if(law.eq.1977) then
        if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
          stded=twn(.16*agi,1700.,2400.)
        else
          stded=twn(.16*agi,2100.,2800.)
        endif
      else if(law.ge.1978) then
        stded=comnew(3)
        if(law.ge.1982.and.law.le.1986)stded=stded+comnew(81)
      endif
      deduc=max(xitded,stded)


c     Exemptions
c  all exemptions given, all years
      if(law.ne.1979)exemp=comnew(83)                                                !exemption amnt
      if(law.eq.1979)exemp=(data(7)+data(8)+data(9)+data(10))*750.
      if(law.eq.1988)exemp=(data(7)+data(8)+data(9)+data(10))*1900.
      taxinc=max(0.,agi-deduc-exemp)

c  different tax scales for joint filers, and single hoh.s
      m=0
      if(data(2).eq.2.or.data(2).eq.4.or.data(2).eq.7)m=1
      if(data(2).eq.5.and.data(8).gt.0.)m=1
      if(law.le.1986) then
        if(m.eq.1)call look(tabm77,taxinc,6,n,statax,1.,0.,rt)
        if(m.ne.1)call look(tabs77,taxinc,6,n,statax,1.,0.,rt)
      else if(law.ge.1987) then
        if(m.eq.1)call look(tabm87,taxinc,8,n,statax,1.,0.,rt)
        if(m.ne.1)call look(tabs87,taxinc,8,n,statax,1.,0.,rt)
      endif

c     Credits
c  grocery credit
      grcred=(data(7)+data(8)+data(9))*15.
      if(law.eq.1977)grcred=grcred-(data(9)*10.)
      itc=min(data(33),.5*statax)
      polc=0.
      if(law.ge.1979)polc=min(.5*data(65),5.*data(7))                                !political contribut
      charc=0.
      if(law.ge.1979.and.law.le.1981) then
        charc=min(.2*statax,.5*(data(58)+data(59)),50.*data(7))                    !cash&noncash contribut
c  doubled because another identical credit is added for youth
      else if(law.ge.1982.and.law.le.1987) then
        charc=min(.4*statax,.5*(data(58)+data(59)),150.*data(7))
      endif
      credit=itc+polc+charc
c     permanent builing fund tax
      lim=0.
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7) then
        lim=2300.+xif(law.ge.1981,1000.)+(data(9)*1000.)
      else if(data(2).eq.2.or.data(2).eq.5) then
        lim=3400.+xif(law.ge.1981,2000.)+(data(9)*1000.)
      else if(data(2).eq.3.or.data(2).eq.6) then
        lim=750.+xif(law.ge.1981,250.)
      endif
      if(law.ge.1978) then
        if(agi.gt.lim.and.data(10).eq.0)statax=statax+10.
      endif
      statax=max(0.,statax-credit)
      credit=credit+grcred
      statax = statax - grcred
      return
      end


c   ILLINOIS
c   State 14
c
c   Updated through 1993


      subroutine iltax94(data,comnew, statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension rate(1977:1994)
      data rate/6*.025,.03,.0275,4*.025,.0275,5*.03/                                 !flat inc tax rate

      rt=rate(law)
c AGI
c illinois agi does not include federal div or cap gns exclusions
      agi=comnew(2)+divexc(data,comnew,law)+comnew(7)                                    !capded
c illinois does not tax retirement plans
      pension=data(20)+data(72)
      if(law.ge.1982)agi=agi-pension                                                 !full + part taxed pension
      if(law.ge.1986)agi=agi-data(22)

c     EXEMPTIONS
      exemp=comnew(68)*1000.                                                         !alimony
      ptax=0.
      if(law.ge.1983) ptax=data(51)                                                  !real estate taxes
      taxinc=max(0.,agi-exemp-ptax)

      statax=taxinc*rate(law)
      gcred=data(34)
      statax=statax-gcred                                                            !foriegn tax credit
c   grant for elderly's property taxes allowed?
      return
      end


c  INDIANA
c  State 15

c  Updated through 1994
c
      subroutine intax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100),eld1(2,4), eld2(2,4)
      dimension ptab(2,8),rate(1977:1994)
      data eld1/ 1000., 65.,3000., 35.,10000., 25.,1.e20,0./
      data eld2/ 1000.,100.,3000., 50.,10000., 40.,1.e20,0./
      data ptab/ 500., .75, 1000., .7, 1500., .5, 2000., .4, 2500.,
     &      .3, 3000., .25, 4000., .2, 5000., .1 /
      data rate/3*.02,3*.019,4*.03,.032,7*.034/

      rt=rate(law)
c     AGI
      agi=comnew(2)-data(22)                                                         !alimony
      if(law.ge.1979)agi=max(0.,agi-min(rent,1500.))
      if(law.eq.1981)agi=agi+divexc(data,comnew,law)-min(data(12),100.*
     & data(7))

c     Exemptions
      exemp=0.
c     additional exemptions for elderly are correct
      if(law.le.1979) then
        exemp=(data(7)+data(9))*1000.+(data(8)+data(10))*500.
      else if(law.ge.1980.and.law.le.1984) then
        exemp=(comnew(68)+data(9))*500.
        if(data(2).eq.2) then
          xtra1=twn((agi/3)-500.,0.,500.)
          xtra2=twn(((agi*2)/3)-500.,0.,500.)
          xtra=xtra1+xtra2
        else if(data(2).ne.2) then
          xtra=twn(agi-500.,0.,500.)
        endif
        exemp=exemp+xtra
      else if(law.eq.1985.or.law.eq.1986) then
        exemp=comnew(68)*1000.
      else if(law.ge.1987) then
        exemp=(comnew(68)+data(9)+data(10))*1000.
      endif

c     Calculation of Tax
      taxinc=max(0.,agi-exemp)
      statax=taxinc*rate(law)
      if(law.eq.1979)statax=statax*.85

c     Credits
c credit before 1981
      ptax=data(51)+.2*rent
      pcred=0.
      if(law.le.1980.and.data(9).gt.0)pcred=twn(tablk(ptab,8,hy,data)*
     & ptax,0.,500.)
c elderly credits for all years
      ecred=0.
      if(data(9).gt.0.) then
        if(law.lt.1981)ecred=xif(hy.lt.15000.,25.)
        if(law.le.1979)ecred=ecred+2./15.*comnew(54)                               !tot pens & annuities
        if(law.eq.1980)ecred=ecred+19./150.*comnew(54)
        if(law.ge.1981.and.law.le.1984) then
          ecred=tablk(eld1,4,agi,data)
          if(data(9).ge.2.and.data(2).eq.2) ecred=ecred+25.
        endif
        if(law.ge.1985) then
          ecred=tablk(eld2,4,agi,data)
          if(data(9).ge.2.and.data(2).eq.2)ecred=ecred + 50.
        endif
      endif
60    continue
      collcr=0.
c      collcr=min(.5*data(58),100.*data(7))
      credit=pcred+ecred+collcr
c  negative tax is refunded; 2/13/91 new accounting for refundbl credits
      statax=max(0.,statax - credit)
      if(law.ge.1980)statax=statax-min(data(38),max(statax,0.))
c      if(agi.ge.9000.and.agi.lt.15000.and.law.eq.1985.and.data(8).
c     & eq.2) then
c       write(*,*)'agi,stded,xitded,exemp,taxinc,pcred,ecred,statax'
c       write(*,1)agi,stded,xitded,exemp,taxinc,pcred,ecred,statax
c      endif
c1     format(1x,10f8.0)
      return
      end


c  IOWA
c  State 16
c
c  Updated through 1994
c
      subroutine iatax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension tab(2,13),tab87(2,9),tab89(2,9),tab90(2,9),tab91(2,9)
      dimension aif(1977:1994),xmp(1977:1994)
      real dagi
      dimension data(100),comnew(100),stnd(1977:1994,3),exy(1977:1994,2)
      data tab /   1000.,  .5,  2000., 1.25,  3000., 2.75,  4000., 3.5,
     & 7000., 5.,  9000.,  6., 15000.,   7., 20000.,   8., 25000.,  9.,
     &30000.,10., 40000., 11., 75000.,  12.,  1.e20,  13. /
      data tab87/  1000.,  .4,  2000.,   .8,  4000. , 2.7,  9000., 5.,
     &            15000., 6.8, 20000.,  7.2, 30000., 7.55, 45000., 8.8,
     &             1.e20, 9.98/
      data tab89/  1016.,  .4,  2032.,   .8,  4064. , 2.7,  9144., 5.0,
     &            15240., 6.8, 20320.,  7.2, 30480., 7.55, 45720., 8.8,
     &             1.e20, 9.98/
      data tab90/  1038.,  .4,  2076.,   .8,  4153. , 2.7,  9342., 5.0,
     &            15570., 6.8, 20760.,  7.2, 31140., 7.55, 46710., 8.8,
     &             1.e20, 9.98/
      data tab91/  1060.,  .4,  2120.,   .8,  4240. , 2.7,  9540., 5.0,
     &            15900., 6.8, 21200.,  7.2, 31800., 7.55, 47700., 8.8,
     &             1.e20, 9.98/


      data xmp/2*10.,11.,12.,13.,14.,12*15./
      data aif/1.,1.,8*1.023,8*1./
      data stnd/ 2*.1,    8*.15,   8*1.,
     &     2*1000., 8*1200., 3*1230., 1260., 1280.,1310.,1330.,1340.,
     &     2*1000., 8*3000., 3*3030., 3100., 3160.,3220.,3270.,3310./
c y levels for other and single filers which exempt them from taxes
      data exy/2*4000.,13*5000.,7500.,2*9000.,2*4000.,8*5000.,5*7500.,
     &         11500.,2*13500./
c only income brackets and a pnsion exclusion are indexed pre-1987.
c indexing is contingent on a general fund surplus.

      rt=0.
      mst=data(2)
      nfile = int(filing(mst,1.,2.,3.,2.))
c     AGI
      agi=comnew(2)-data(22)
c federal tax refunds are included in agi, but are not in the program
      if(law.le.1987)agi=agi-xjobs(data,law)
      if(law.ge.1982.and.law.le.1984)agi=agi+comnew(32)                              !2earner deduc
      txp=data(7)
      if (law.eq.1981) then
        agi=agi+divexc(data,comnew,law)-twn(data(12)+data(14),0.,100.               !divds,intrst incm
     &   *txp)
      endif

c     Standard Deduct
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
        stded=twn(stnd(law,1)*agi,0.,stnd(law,2))
      else
        stded=twn(stnd(law,1)*agi,0.,stnd(law,3))
      endif
c charitable contribution deduction for non-itemizers
      if(law.ge.1984.and.law.le.1986) then
        stded=stded+twn(.25*(data(58)+data(59)+data(60)),0.,75.)                    !chrtble,noncash contribut,carry over contribut
      endif


c     Itemized Deduct
      xitded=max(0.,comnew(24)-data(50))                                             !deduc,state&local inc tax
      if(law.le.1985)xitded=xitded+min(.05*data(65),100.*data(7))                    !political contribut
      xitded=xitded*comnew(26)                                                       !flag itmzd deduct

      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc+data(43)-max(0.,comnew(1)))                            !social security tax on tips
      if(law.le.1986) then
        call look(tab,taxinc,13,n,statax,aif(law),0.,rt)
      else if(law.ge.1987.and.law.lt.1989) then
        call look(tab87,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1989) then
        call look(tab89,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.eq.1990) then
        call look(tab90,taxinc,9,n,statax,aif(law),0.,rt)
      else if(law.ge.1991) then
        call look(tab91,taxinc,9,n,statax,aif(law),0.,rt)
      endif
      if(data(2).eq.1)then
        if(taxinc-statax.le.exy(law,1))statax=max(0.,taxinc-exy(law,1))
      else
        if(taxinc-statax.le.exy(law,2))statax=max(0.,taxinc-exy(law,2))
      endif

c alternate tax computation
      if(law.lt.1987) altax=0.
      if(data(2).ne.1)then
        if(law.ge.1987) altax=(agi-exy(law,2))*.0998
        if(altax.gt.0.and.altax.lt.statax)statax=altax
      else
        if(law.ge.1987) statax=max(min(agi-exy(law,1),statax),0.)
      endif

c low income have 0 tax 1992 and after
      if(law.eq.1992)then
        if(data(2).eq.1.and.comnew(2).le.7500.)statax=0.
        if(data(2).gt.1.and.comnew(2).le.11500.)statax=0.
      endif
      if(law.ge.1993)then
        if(data(2).eq.1.and.comnew(2).le.9000.)statax=0.
        if(data(2).gt.1.and.comnew(2).le.13500.)statax=0.
      endif

c  Credits
c  1987 tax break for low income filers

      gcred=(xmp(law)+5.)*(data(7)+data(9)+data(10))+(xmp(law)*data(8))
      if(nfile.eq.3)gcred=gcred+xmp(law)+5.
      gcred=gcred+data(34)                                                           !foriegn tax crdt
c child care credit
      child=comnew(53)*.05                                                           !child care crdt
      if(law.ge.1982.and.law.le.1984)child=comnew(76)*.1                             !total child care crdt
      if(law.ge.1985.and.law.le.1989)child=comnew(76)*.45
c yuck this needs to be made more concise---becomes a sliding scale
      if(law.ge.1990)then
        dagi=comnew(2)
        if(dagi.lt.10000.)child=comnew(76)*.75
        if(dagi.ge.10000.and.dagi.lt.20000.)child=comnew(76)*.65
        if(dagi.ge.20000.and.dagi.lt.25000.)child=comnew(76)*.55
        if(dagi.ge.24000.and.dagi.lt.35000.)child=comnew(76)*.50
        if(dagi.ge.35000.and.dagi.lt.40000.)child=comnew(76)*.40
        if(dagi.ge.40000.and.dagi.lt.45000.)child=comnew(76)*.30
        if(dagi.ge.45000.and.dagi.lt.50000.)child=comnew(76)*.20
        if(dagi.ge.50000.)child=comnew(76)*.10
      endif
      if(law.ge.1993.and.dagi.gt.40000.)child=0.

c earned income credit began in 1990
      if(law.lt.1990) earncr=0.
      if(law.eq.1990.and.comnew(2).lt.20264.) earncr=.05*comnew(59)
      if(law.eq.1991.and.comnew(2).lt.21250.) earncr=.06*comnew(59)
      if(law.eq.1992.and.comnew(2).lt.22370.) earncr=.065*comnew(59)
      if(law.eq.1993.and.comnew(2).lt.23050.) earncr=.065*comnew(59)
      credit=gcred+child+earncr
      statax = max(0., statax-credit)

c alternative minimum tax
      alty=0
      if(law.eq.1982)alty=comnew(70)*.25                                                          !altern min inc tax
      if(law.eq.1983.or.law.eq.1984)alty=comnew(70)*.7
      if(law.ge.1985.and.law.le.1988)alty=.09*comnew(69)
      if(law.ge.1989)alty=comnew(70)
c extra lump-sum distribution tax can not be calculated
      statax=statax + alty
      return
      end


c  KANSAS
c  State 17

c  Updated through 1993

c     looks like it's done for 1989, but prop and food are off
      subroutine kstax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/temp/ct
      real tabs(2,8), tabm(2,8), tabs88(2,2), tabj88(2,2), fedded
      real tabs90(2,2), tabj90(2,2), tabs92(2,3), tabj92(2,3)
      real socmax(1977:1993),selfmx(1977:1993)
      real data(103),comnew(100),xmp(1977:1993),child(2,11)
      real ftabm(2,4), ftabs(2,5), fedtax
      data tabs /    2000., 2.0,   3000., 3.5,  5000., 4., 7000., 5.,
     & 10000., 6.5, 20000., 7.5,  25000., 8.5,  1.e20, 9. /
      data tabm /    4000., 2.0,   6000., 3.5, 10000., 4., 14000., 5.,
     & 20000., 6.5, 40000., 7.5,  50000., 8.5,  1.e20, 9. /
      data tabs88/  27500., 4.8,   1.e20, 6.10/
      data tabj88/  35000., 4.05,  1.e20, 5.30/
      data tabs90/  27500., 4.5,   1.e20, 5.95/
      data tabj90/  35000., 3.65,  1.e20, 5.15/
      data tabs92/  20000., 4.4, 30000., 7.5,  1.e20, 7.75/
      data tabj92/  30000., 3.5, 60000., 6.25, 1.e20, 6.45/
      data ftabm/   20000., 4.75, 35000., 5.0, 45000., 8.5, 1.e20,8.75/
      data ftabs/    2000., 4.75, 10000., 5.6, 20000., 5.75,
     &              30000., 8.5,   1.e20, 8.75/
      data xmp/  2*750., 9*1000., 1950., 5*2000./
      data child/   5000., 1.0,  6000., .9,  7000., .8,  8000., .7,
     &  9000., .6, 10000.,  .5, 11000., .4, 12000., .3, 13000., .2,
     & 14000., .1,  1.e20,  .0/
      data socmax/965.25,1070.8,1403.8,1587.7,1975.05,2170.8,2391.9,
     & 2532.6, 9*1.e20/
      data selfmx/1303.5,1433.7,1854.9,2097.9,2405.7,3029.4,3337.95,
     & 4271.4, 9*1.e20/

      rt=0.
c     AGI
      agi = comnew(2)-data(22)                                                       !stat inc tax refund
      if(law.le.1987)agi=agi-xjobs(data,law)                                             !WHAT IS XJOBS?

c     Standard Deduction
      mst=data(2)
      if(law.le.1987) then
        if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then
          stded=twn(.16*agi,1700.,2400.)
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          stded=twn(.16*agi,2100./data(3),2800./data(3))
        endif
      else if(law.ge.1988) then
        stded=filing(int(data(2)),3000.,5000.,4400.,2500)
        if(data(103).ge.1987.and.data(4).eq.1)
     &               stded=twn(comnew(37),500.,comnew(3))                           !earny,zero bracket amt
        xstd=data(9)+data(10)                                                       !age&blind exempt
        xstd=xstd*sorm(mst,750.,600.)
        stded=stded+xstd
      endif


c Itemized Deductions
      fedded=0.
      fedtax=0.
      fedtax=max(0.,comnew(1))
      fedded=fedtax
      if(law.le.1984) then
        fedded=min(fedtax,5000.*data(7))
        if(law.eq.1983.or.law.eq.1984)then
          if(fedtax.gt.5000*data(7))fedded=max(fedtax*.5,5000*data(7))
        endif
      endif
      edm=max(0.,data(49)+data(48)+data(47)-50.)                                     !med&dental,drugs,health insur premium
      soc=twn(socsec(data,law),0.,socmax(law)*data(7))
      addtx=twn(data(43)+data(44),0.,selfmx(law)*data(7))
      if(law.le.1986) then
        xitded=comnew(24)-data(50)-comnew(20)+edm+soc+addtx                          !deduct,state&loc inc tax,medical deduc
        if(law.ge.1979) then
          xitded=xitded+min(comnew(25),100.*data(7))                                !political contribut
        endif
      else if(law.eq.1987) then
        xitded=comnew(24)+edm+soc+addtx-comnew(20)-data(50)                       !deduc,medical,state&loc inc tax
        if(data(103).le.1986)xitded=xitded+data(52)                                  !general sales tax
      else if(law.ge.1988) then
        xitded=(comnew(24)-data(50))                                               !deduc, state&loc inc tax
      endif
      xitded=xitded*comnew(26)                                                       !cded
      deduc=max(stded,xitded)

      exemp = comnew(68)*xmp(law)                                                    !exemps

c     Calculation of Tax
      taxinc=max(0.,agi-deduc-exemp-fedded)
      if (law.le.1987) then
         if(mst.eq.2)call look(tabm,taxinc,8,n,statax,1.,0.,rt)
         if(mst.ne.2)call look(tabs,taxinc,8,n,statax,1.,0.,rt)
      else if(law.eq.1988.or.law.eq.1989)then
        if(mst.ne.2)call look(tabs88,taxinc,2,n,statax,1.,0,rt)
        if(mst.eq.2)call look(tabj88,taxinc,2,n,statax,1.,0.,rt)
      else if(law.ge.1990) then
        if(mst.ne.2)call look(tabs90,taxinc,2,n,statax,1.,0,rt)
        if(mst.eq.2)call look(tabj90,taxinc,2,n,statax,1.,0.,rt)
      else if(law.ge.1992) then
        if(mst.ne.2)call look(tabs92,taxinc,2,n,statax,1.,0,rt)
        if(mst.eq.2)call look(tabj92,taxinc,2,n,statax,1.,0.,rt)
c if claiming a deduct for fed inc tax....only lasts through 1991
      else if(law.ge.1989.and.law.le.1991) then
        taxy=max(0.,taxinc-fedtax)
        if(mst.ne.2)call look(ftabs,taxy,5,n,ftax,1.,0.,rt)
        if(mst.eq.2)call look(ftabm,taxy,4,n,ftax,1.,0.,rt)
        statax=min(statax,ftax)
      endif


c    Credits
c  food credit
      pcred=0
      if(law.eq.1977.and.hy.le.8150.)pcred=min(data(51),.12*rent,400.)               !real estate taxes
      if(law.eq.1978.and.hy.le.9200.)pcred=min(data(51),.12*rent,400.)
      if(law.ge.1979.and.law.le.1988.and.hy.le.12800.)then
        pcred=min(data(51),.15*rent,400.)
      endif
      if(law.ge.1989.and.hy.le.15000.)pcred=min(data(51),.15*rent,400.)

      fd=0.
      if(law.le.1985) then
        if(hy.le.10000.)fd=20.*twn(data(9)+data(10),0.,data(7)+data(8))
      else if(law.ge.1986) then
        if(hy.le.5000.) fd=40.+30.*(data(7)+data(8)-1.)
        if(hy.gt.5000..and.hy.le.10000.)fd=40.+25.*(data(7)+data(8)-1.)
        if(hy.gt.10000..and.hy.le.13000.)then
          fd=40.+15.*(data(7)+data(8)-1.)
        endif
      endif
c  child care credit
      if(law.ge.1978.and.law.le.1987)chcr=comnew(53)*tablk(child,11,agi,             !child care credit
     & data)
      if(law.ge.1988)chcr=.25*comnew(53)

c federal and kansas solar energy credits expire after 1986, but
c   carryover should still be counted by data(38)
      encred=0.
      if(law.le.1979)encred=min(1000.,data(38))                                      !res energy crdt
      if(law.ge.1980)encred=min(1500.,data(38))
c   credit for taxes paid to other states not included
      statax=max(0.,statax-chcr)
      statax=statax-encred
c   new accounting for refundable credits
      statax=max(0.,statax-pcred-fd)
      return
      end


c  KENTUCKY
c  State 18

c  Updated 1994

      subroutine kytax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      real tab(2,5),ch(1982:1986,2)
      data tab/3000.,2.,4000.,3.,5000.,4.,8000.,5.,1.e20,6./

c contains rates and limits for non-itemizer charitable deduction
      data ch/3*.25,2*.5,  2*50.,75.,2*1.e20/
      excli=.15*twn(data(14)-data(57),0.,450*data(7))
      fedtax=max(0.,comnew(1)-data(43)-max(0.,comnew(70)-comnew(28)))                !fedinc tax,slf emply tax,almtax,regtax

      rt=0.
c     AGI
c ky agi becomes more like fed agi in 1990
      addit=data(75)                                                                 !partnership inc,missing NOL deduct&deprectn
      subtract=comnew(1)+data(22)                                                    !fedtax,statinc tax refund,intrst inc,pensions
      if(law.le.1989) agi=comnew(2)-fedtax-xif(law.eq.1985,excli)                    !worried about 'comnew2' ky not like fed exactly
      if(law.ge.1990) agi=comnew(2)+addit-subtract
      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi
c fed also has $100 dividend exclusion before 1986; ky keeps after 86
      agi=agi+divexc(data,comnew,law)
      agi=agi-twn(data(12),0,100.*data(7))                                           !dividends received, taxpayer exemp
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)                              !2earner deduct
c ira contributions are not subject to federal limits after 1986
      if(law.ge.1987)agi=agi-max(data(29)-comnew(11),0.)                             !pay ira,iralim

c     DEDUCTIONS
      stded = 650.
      if(law.ge.1982.and.law.le.1986) then
        char=data(58)+data(59)                                                       !charitable+noncash contrib
        stded=stded+min(char*ch(law,1),ch(law,2))
      endif
      xitded=(comnew(24)-data(50))*comnew(26)                                        !deduc,state&local inc tax,cded
      if(law.le.1989)then                                                            !before 1989 child treated as deduct
        child=0
        ytest=agi+fedtax
        if(ytest.le.44600.) then
          if(data(8).eq.1) then
            child=min(2400.,comnew(76))                                              !child care crdt
          else if(data(8).eq.2) then
            child=min(3600.,comnew(76))
          else if(data(8).ge.3) then
            child=min(4800.,comnew(76))
          endif
          if(ytest.ge.35000.)child=max(0.,child-((ytest-35000)/2.))
        endif
        xitded=xitded+child
      endif

c fed reduces misc deducs by 2% of agi and consumer int by 35% after 86
c      what was I doing here?
c      if(law.ge.1987) then
c        xitded=xitded+data(66)+(.02*max(0.,agi))                                    !other deduct
c        xitded=xitded+data(57)*.35                                                  !other intrst
c      endif
      deduc=max(stded,xitded)


c   ignore additional deduc. for separate returns w/ dep. spouse y=0.
      taxinc=max(0.,agi-deduc)
      call look(tab,taxinc,5,n,statax,1.,0.,rt)
      gcred=0.
c   elderly and blind get 2 credits for each condition
      count=data(7)+data(8)+(2*data(9))+(2*data(10))
      gcred=20.*count
      if(law.le.1989)credit=gcred
      if(law.ge.1984.and.law.le.1986)credit=credit+min(data(38),1500.)               !res energy crdt
      if(law.ge.1990)then
        if(agi.le.5000.)lowcrd=statax*1.
        if(agi.gt.5000..and.agi.le.10000.)lowcrd=statax*.5
        if(agi.gt.10000..and.agi.le.15000.)lowcrd=statax*.25
        if(agi.gt.15000..and.agi.le.20000.)lowcrd=statax*.15
        if(agi.gt.20000..and.agi.le.25000.)lowcrd=statax*.05
        childcrd=comnew(53)*.2                                                      !child care crdt (comnew76?)
        credit=childcrd+lowcrd+gcred
      endif
      statax=statax-credit
      return
      end


c     LOUISIANA
c     State 19

c     Updated through 1994
c
      subroutine latax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      real tab(2,3),stxmp(1977:1994,2),xmpd(1977:1994)
      integer txp
      data tab/10000., 2.,50000., 4.,1.e20, 6./
c     Louisiana combines standard deduction and exemptions
      data stxmp/3*3500.,3*6000.,12*4500., 3*6000.,3*12000.,12*9000./
      data xmpd/3*400.,15*1000./

      rt=0.
      mstat=data(2)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c     AGI
      agi=comnew(2)-max(0.,comnew(1))                                                !federal inc tax
      if(law.ge.1981)agi=agi-twn(data(20)+data(72),0.,6000.*data(9))                 !taxable &partially taxable pensions/annuities,
      if(law.ge.1985)agi=agi-comnew(79)                                              !ssagi
      if(law.ge.1980)agi=agi-max(0.,comnew(24)-comnew(3))                            !deduc,zero bracket amt


c     Exemptions
      txp=data(7)
      if(nfile.eq.3)txp=2.
      depx=(data(8)+data(9)+data(10))*xmpd(law)
      exemp=stxmp(law,txp)/data(3) + depx
      taxinc=max(0.,agi-exemp)
      call look(tab,taxinc,3,n,statax,1.,data(2),rt)


c     Credits
c     credit for child education
      edcr=0.
      if(law.ge.1979.and.law.le.1985) then
       edcr=25.*data(8)
      endif
c     10% of federal credits given
      fedcr=.1*comnew(58)                                                            !crdt-no incld earned inc crdt
      if(law.ge.1986)fedcr=min(fedcr,25.)
c     credits for blindness and other disabilties
      bcr=data(10)*100.
c     credits can not exceed tax amounts
      statax=max(statax-fedcr-edcr-bcr,0.)
1     format(1x,10f8.0)
      return
      end



c   MARYLAND
c   State 21
c
c   Updated through 1994

      subroutine mdtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(100),comnew(100)
      real aif92(1991:1994),tabm92(2,5),tabs92(2,5)
      real tab(2,4),pex(1977:1992)
      real xmp(1977:1992)
      data tabm92/1000.,2.,2000.,3.,3000.,4.,150000.,5.,1.e20,6./
      data tabs92/1000.,2.,2000.,3.,3000.,4.,100000.,5.,1.e20,6./
      data tab / 1000., 2., 2000., 3., 3000., 4., 1.e20,5. /
      data aif92/1., 1.05, 1.0845, 1.118/
c pnsion exclusion
      data pex/ 3200., 5200., 5700., 6400., 7400., 8700.,
     &        3*8500., 8600., 9100., 9500.,  10100.,10800.,2*11800./
      data xmp/10*800., 2*1000., 4*1100./

      rt=0.
c     AGI
      agi=comnew(2)+max(comnew(36)-10000.,0.)-data(22)                               !prefrncs, state&loc tax
      agi=agi-twn(data(20)+data(72),0.,pex(law)*data(9))                             !partially & taxable pensions
      if(law.le.1984.and.data(17).ne.0.) agi=agi+data(53)                            !business net inc, person property tax
      if(law.le.1986)agi=agi+divexc(data,comnew,law)
      if(law.ge.1978)agi=agi-comnew(76)                                              !total child care crdt
      if(law.eq.1980)agi=agi-twn(data(14),0.,200.*data(7))                           !inrst income
      if(law.ge.1980.and.law.le.1986)agi=agi-min(comnew(25),50.*data(7))             !political cntributions
c 2earner deduction
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)                              !2earner deduct
      if(law.ge.1992.and.(data(2).eq.2.or.data(2).eq.3))then
        if(comnew(2).le.150000.) twoearn=1200.
        if(comnew(2).gt.150000.) twoearn=1000.
        agi=agi-twoearn
      endif

      if(law.ge.1984) agi=agi-xjobs(data,law)
c     1985 is correct; not 1984:comptroller ask some to withhold until law
c          is passed on ssagi & whether or not taxable
      if(law.ge.1985)agi=agi-comnew(79)                                              !ssagi
c capital gains stuff:discontinued in 1992
      if(law.ge.1987.and.law.le.1990)agi=agi-(.4*comnew(5))                              !full cap gains
      if(law.eq.1991)then
        if(data(2).eq.2)astep=min(.3*comnew(5),15000.)
        if(data(2).ne.2)astep=min(.3*comnew(5),7500.)
        if(data(2).eq.2)bstep=max((comnew(2)-comnew(5))-100000.,0.)*.5
        if(data(2).ne.2)bstep=max((comnew(2)-comnew(5))-50000.,0.)*.5
        capded=max(astep-bstep,0.)
        agi=agi-capded
      endif

c Standard Deduction
      txp=data(7)
      sep=data(3)
      mst=int(data(2))
      if(law.le.1978) then
        stded=min(txp*500.,.1*max(0.,agi))
      else if(law.ge.1979.and.law.le.1986) then
        stded=min(txp*1500.,.13*max(0.,agi))
      else if(law.ge.1987.and.law.le.1989) then
        stded=twn(.15*agi,txp*1000.,txp*2000.)
        stded=stded+(data(9)+data(10))*800.
      else if(law.ge.1990) then
        stded=twn(.15*agi,txp*1500.,txp*2000.)
      endif


c Itemized Deductions
      tx=data(50)
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*data(50)
          endif
        endif
      endif
      xitded=comnew(24)-tx                                                          !deduct,state&local inc tax
      if(law.le.1986) then
        if(comnew(26).eq.0.) xitded=min(xitded,comnew(3))                         !moving expens adjust,zero bracket amt
      else if(law.ge.1987) then
        xitded=xitded*comnew(26)                                                  !flag itemized deduct
      endif
      deduc=max(xitded,stded)

c Tax Calculation
      if(law.le.1989)exemp=comnew(68)*xmp(law)                                       !exemps
      if(law.ge.1990)then
        blage=data(9)+data(10)
        exemp= (blage*1000.)+((comnew(68)-blage)*1200.)
      endif
      taxinc=max(0.,agi-deduc-exemp)
      if(law.le.1991) then
        call look(tab,taxinc,4,n,statax,1.,0.,rt)
      else
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs92,taxinc,5,n,statax,1.,0.,rt)
        else
          call look(tabm92,taxinc,5,n,statax,1.,0.,rt)
        endif
      endif
c Credits
      tcred=0.
      ecred=0.
      if(law.ge.1987)ecred=.5*comnew(59)                                           !earned inc crdt
      tcred=0.
      if(law.le.1984.and.data(17).ne.0.)tcred=data(53)                             !business inc crdt,personal prop tax
      credit=ecred+tcred
      statax=statax-credit
      return
      end

c  MAINE
c  State 20
c
c  Updated through 1994


      subroutine metax94(data,comnew,statax,law)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      integer txp
      real data(103), comnew(100), std(7)
      real xmp(1977:1994), hylim(1977:1994,2), child(1977:1994)
c     real yindx(3), fed(7), aif(1977:1993)
      real tabs(2,8), tabm(2,8), tabh(2,8)
      real tabm88(2,4), tabs88(2,4), tabh88(2,4)
      real tabm89(2,4), tabs89(2,4), tabh89(2,4)
      real tabm91(2,5), tabs91(2,5), tabh91(2,5)
      real tabm93(2,4), tabs93(2,4), tabh93(2,4)
      real mxmp(2,3), sxmp(2,3), hxmp(2,3)
      data tabs/     2000., 1.,  4000., 2.,  6000., 3., 8000., 6.,
     &  10000., 7., 15000., 8., 25000., 0.,  1.e20, 10. /
      data tabm/     4000., 1.,  8000., 2., 12000., 3.,16000., 6.,
     &  20000., 7., 30000., 8., 50000., 0., 1.e20, 10. /
      data tabh/     3000., 1.,  6000., 2.,  9000., 3.,12000., 6.,
     &  15000., 7., 22500., 8., 37500., 0., 1.e20, 10. /
      data tabm88/  13000., 2., 20000., 4., 30000., 6., 1.e20, 8./
      data tabs88/   6000., 2., 10000., 4., 16250., 6., 1.e20, 8./
      data tabh88/  10000., 2., 15150., 4., 22000., 6., 1.e20, 8./
      data tabm89/   8000., 2., 16000., 4.5, 32000., 7., 1.e20, 8.5/
      data tabs89/   4000., 2.,  8000., 4.5, 16000., 7., 1.e20, 8.5/
      data tabh89/   6000., 2., 12000., 4.5, 24000., 7., 1.e20, 8.5/
      data tabm91/   8250., 2.1, 16500., 4.725, 33000., 7.35,
     &             75000.,  8.925,  1.e20,  9.89/
      data tabs91/   4150., 2.1,  8250., 4.725, 16500., 7.35,
     &             37500., 8.925,   1.e20, 9.89/
      data tabh91/   6200., 2.1, 12400., 4.725, 24750., 7.35,
     &             56250., 8.925,   1.e20, 9.89/
      data tabm93/ 8250., 2., 16500., 4.5, 33000., 7., 1.e20, 8.5/
      data tabs93/ 4150., 2., 8250., 4.5, 16500., 7., 1.e20, 8.5/
      data tabh93/ 6200., 2., 12400., 4.5, 24750., 7., 1.e20,8.5/
      data mxmp/ 40000., 55., 50000., 65., 1.e20, 30./
      data sxmp/ 20000., 55., 25000., 65., 1.e20, 30./
      data hxmp/ 30000., 55., 37500., 65., 1.e20, 30./
      data std/60., 100., 50., 88., 100., 50., 88./
      data xmp / 1000.,1200.,9*1000.,0.,4*2000.,2*2100./
c     *** missing values for 85, 86 and 89: guessed
      data hylim/4500., 3*5000., 5600., 3*6200.,3*7400.,7*0.,
     &           5000., 3*6000., 6700., 3*7400.,3*9200.,7*0./
c     data aif/6*1.,1.022,1.04,1.06,1.5,1.2,7*1./
c     data yindx/15000.,30000.,22500./
      data child/ 9*.15, .16, .20, 7*.25/
c zero bracket amount for itemized deductions; 1988 law
c     data fed/3000., 5000., 2500., 4400., 5000., 2500., 4400./


      rt=0.
c     AGI
      agi=comnew(2)
      if(law.ge.1979)agi=agi-data(22)                                                !alimony
      if(law.ge.1981)agi=agi-xjobs(data,law)
c fed and maine have different div and int exclusions in 1981
      if(law.eq.1981) then
        agi=agi+divexc(data,comnew,law)
        agi=agi-min(data(12),100.*data(7))                                           !divs
      endif
      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi



c indexing applies only to lower income brackets before 1988
c      supposedly went into effect for one year only; repealed
c      if(law.eq.1983) then
c        do 2 i=1,8
c          if(tabs(1,i).lt.yindx(1))tabs(1,i)=tabs(1,i)*aif(law)
c          if(tabh(1,i).lt.yindx(3))tabh(1,i)=tabh(1,i)*aif(law)
c          if(tabm(1,i).lt.yindx(2))tabm(1,i)=tabm(1,i)*aif(law)
c2       continue
c      endif
c


c     Standard Deductions and Exemptions
      mst=int(data(2))
      sep=data(3)
      if(law.le.1982) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
          stded=twn(.16*agi,1700.,2400.)
        else
          stded=twn(.16*agi,2100./sep,2800./sep)
        endif
      else if(law.ge.1983.and.law.le.1987) then
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
          stded=twn(.16*agi,1700.,2500.)
        else if(mst.eq.2.or.mst.eq.5) then
          stded=twn(.16*agi,2100.,2900.)
        elseif(mst.eq.3.or.mst.eq.6) then
          stded=twn(.16*agi,1100.,1400.)
        endif
      else if(law.eq.1988) then
c in 1988, the standard deduction becomes a credit
        stded=0.
      else if(law.ge.1989) then
        stded=comnew(3)                                                            !zero bracket amnt
      endif
c  no income taxes from ANY jurisdiction are allowed as itemized deductions
c  eventually decided not to subtract data(55)



c     Itemized Deductions
      xitded=(comnew(24)-data(50))*comnew(26)                                        !deduc, state&loc inc tax, flag for itmzd deduc
c  since everyone takes the standard credit, must subtract
c  standard deduc from itemized deducs in 1988
      if(law.eq.1988)xitded=max(0.,xitded- comnew(3))
      deduc=max(stded,xitded)


c     Exemptions
c  exemptions are a credit in 1988; xmp(law)=0.
      exemp=comnew(68)*xmp(law)+xif(law.ge.1987,((data(9)+data(10))
     &    *xmp(law)))
      taxinc = max(0.,agi - deduc - exemp)
c
      if(law.le.1978) then
        tabs(2,7)=9.
        tabm(2,7)=9.
        tabh(2,7)=9.
      else if(law.ge.1979) then
        tabs(2,7)=9.2
        tabm(2,7)=9.2
        tabh(2,7)=9.2
      endif
c before 1978, heads of household are taxed at the single rate
      if(law.le.1987) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs,taxinc,8,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          if(law.eq.1977)call look(tabs,taxinc,8,n,statax,1.,0.,rt)
          if(law.ne.1977)call look(tabh,taxinc,8,n,statax,1.,0.,rt)
        else
          call look(tabm,taxinc,8,n,statax,1.,0.,rt)
        endif
      else if(law.eq.1988) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs88,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh88,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm88,taxinc,4,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1989.and.law.le.1990) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs89,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh89,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm89,taxinc,4,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1991.and.law.le.1992) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs91,taxinc,5,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh91,taxinc,5,n,statax,1.,0.,rt)
        else
          call look(tabm91,taxinc,5,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1993) then
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          call look(tabs93,taxinc,4,n,statax,1.,0.,rt)
        else if(mst.eq.4.or.mst.eq.7) then
          call look(tabh93,taxinc,4,n,statax,1.,0.,rt)
        else
          call look(tabm93,taxinc,4,n,statax,1.,0.,rt)
        endif
      endif
c
c
c     Extra Tax
      if(comnew(70).gt.0) then
        if(law.le.1985) then
          txm=.15*max(0.,comnew(70)-comnew(28))                                       !altern min tax inc, regular tax
        else if(law.ge.1986) then
          txm=.03*comnew(69)                                                          !base for alt min inc tax
c in 1991 alt min tax becomes more like federal computation:but a little unclear???????
c       else if(law.ge.1991) then
c         txm=comnew(70)
        endif
      endif
      iratax=0.
      if(law.ge.1986)iratax=.15*data(42)                                             !tax on premature distribution of ira
      statax=statax+txm+iratax
c     not required to file me return, if not required to file fed
      if(comnew(29).le.0)statax=0.                                                   !taxable income



c     Credits
      eldcr=0.
      if(law.ge.1978)eldcr=.2*comnew(54)                                             !credit for elderly
      encred=0.
      if(law.ge.1979)encred=min(data(38)*1.3,100.)                                   !res energy crdt
      chcr=child(law)*comnew(53)                                                     !child care crdt
      credit=eldcr+chcr+encred
c property tax credit
      txp=twn(data(7),1.,2.)
      pcred=0.
      ptax=max(data(51),.25*rent)                                                    !real estate tax
      qual=0.
      if(data(25).gt.0)qual=1.
      if(law.le.1987) then
        if(hy.le.hylim(law,txp)) then
          if(law.eq.1977) then
            pcred=twn(ptax-.1*max(0.,hy-3000.),0.,400.)
            pcred=pcred*twn(data(9),0.,1.)
          else if(law.ge.1978.and.law.le.1987) then
            pcred=twn(ptax,0.,400.)
            pcred=pcred*twn(data(9)+data(10)+qual,0.,1.)
          endif
        endif
      else if(law.eq.1988) then
        if(data(9)+data(10).gt.0) then
          if(txp.eq.1) then
            if(hy.le.6800)pcred=min(400.,ptax)
            if(hy.gt.6800.and.hy.le.7000)pcred=min(300.,.75*ptax)
            if(hy.gt.7000.and.hy.le.7200)pcred=min(200.,.50*ptax)
            if(hy.gt.7200.and.hy.le.7400)pcred=min(100.,.25*ptax)
          else if(txp.eq.2) then
            if(hy.le.8100)pcred=min(400.,ptax)
            if(hy.gt.8100.and.hy.le.8500)pcred=min(300.,.75*ptax)
            if(hy.gt.8500.and.hy.le.8800)pcred=min(200.,.50*ptax)
            if(hy.gt.8800.and.hy.le.9200)pcred=min(100.,.25*ptax)
          endif
        endif
c          there is a table for people with hy.lt.28000
      else if(law.ge.1989) then
        pcred=0.
      endif
      pcred=pcred*twn(data(9)+data(10),0.,1.)
      if(law.eq.1987)credit=credit+(data(7)+data(8)+data(9)+data(10))*9.
      if(law.eq.1978) then
        credit=credit+max(0.,min(rent,32.),min(64.,data(51)))
      endif


c standard deduction for 1988
      if(law.eq.1988) then
        if(data(103).le.1986) then
          credit=credit+std(mst)
        else if(data(103).ge.1987) then
          if(data(4).eq.1) then
            credit=credit+min(std(mst),twn(.02*comnew(37),10.,std(mst)))
          else
            credit=credit+std(mst)
          endif
        endif
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then
          credit=credit+tablk(sxmp,3,agi,data)
        else if(mst.eq.4.or.mst.eq.7) then
          credit=credit+tablk(hxmp,3,agi,data)
        else
          credit=credit+tablk(mxmp,3,agi,data)
        endif
      endif
      statax=max(0.,statax-credit)
c     new accounting for refundable property tax credit
      statax=max(0.,statax-pcred)
c      if(data(8).eq.2..and.count.eq.1) then
c        write(*,3)
c        p=pcred
c        a=comnew(2)
c        write(*,1)a,agi,stded,xitded,exemp,taxinc,credit,statax,txm,p
c3       format(' fed agi,    agi,  stded, xitded,  exemp, taxinc, credit
c     &, statax, alttax, prop cre')
c      endif
c1     format(1x,10f8.0)
      return
      end




c  MASSACHUSETTS
c  State 22

c  Updated through 1993

      subroutine matax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(100), comnew(100)
      real blind, bus, ch, fica, rnt, scred, s, ntscr
      dimension xmps(1977:1993),xmplim(1977:1993),surtax(1977:1993)
      dimension sec(1977:1993),xmpd(1977:1993), xmpo(1977:1993)
      dimension gnx(1977:1993),sslim(1977:1993)
      dimension nts(1977:1993,2), tab89(1977:1993)
      data xmps/5*2000.,12*2200./
      data xmpd/600., 9*700., 7*1000./
      data xmpo/600., 16*700./
      data sec/600.,700.,3*800.,5*1000.,7*0./
      data xmplim/4400., 4500., 3*4600., 4800., 11*4400./
      data surtax/9*1.075,8*1./
      data gnx/3*0., .2, .4, .6, 11*.5/
      data sslim/5*1.e20, 2170.8, 11*2000./
      data nts/ 7*3000., 3600., 4400.,  6000.,  7*8000.,
     &          7*5000., 6100., 7200., 10000., 7*12000./
      data tab89/ 12*.05, .05375,.0595,.0625,2*.0595/
c   condition for receiving extra exemptions
      blind=0.
      bus=0.
      ch=0.
      fica=0.
      ntscr=0.
      rnt=0.
      scred=0.
      s=0.
      txcr=0.
      x=0.
      rt=0.

c   AGI
      if(law.le.1984.and.data(2).eq.2)x=1.
      if(law.ge.1985.and.data(2).ne.3.or.data(2).ne.6)x=1.
c   calculate A INCOME; taxed at 10%; after 1990 taxed at 12%
c   assume int gt 5000 implies principal gt 100000
c   int and divs from savings w/ principal lt 100000 are exempt
      if(data(14).gt.5000.) then
        vint=max(data(14)-5000.,0.)
        sint=5000.
      else if(data(14).le.5000.) then
        vint=0.
        sint=data(14)
      endif
      cg=0.
c   calculc cap gain using massachusetts exclusion,limit loss carryforward
      cfd=0.
      ccg=data(67)+data(69)                                                          !short & long term loss carryover
c   carryovers already included in gains figures
      if(law.le.1982)cg=data(70)-max(data(70)*gnx(law),0.)+data(68)+ccg              !long term gains,short term gains
      if(law.ge.1983)cg=data(70)+data(68)
     &  -max((data(70)+data(68))*gnx(law),0.)+ccg
      if(ccg.le.cg) then
        cg=cg-ccg
        cfd=0.
      else if(ccg.gt.cg) then
        cfd=min(1000.,ccg-cg)
        cg=max(0.,cg-ccg)
      endif
      ainc=cg + max(0.,vint+data(12)-cfd)                                            !dividends


c  calculate B INCOME; taxed at approximately 5%
c  uses federal agi definitions (w/adjustments) from previous years
      b1inc=data(11)+data(17)                                                        !wages,business net income
      b2inc=data(72)+data(23)+(sint-twn(100.*data(7),0.,sint))                       !partially tax pensions,alimony
      if(law.eq.1977) then
        b1inc=b1inc+(comnew(8)-data(72))                                           !schedule E,partially tax pensions
        edical=comnew(20)                                                          !medical deduct
      else if(law.ge.1978.and.law.le.1982) then
        jlaw=1979
        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        if(law.eq.1982)b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.ge.1983.and.law.le.1985) then
        jlaw=1983
        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.eq.1986.or.law.eq.1987) then
        jlaw=1985
        call nlaw(data,jlaw)
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      else if(law.ge.1988) then
        b1inc=b1inc+(comnew(8)-data(72))
        b2inc=b2inc+comnew(78)
        edical=comnew(20)
      endif
      comnew(69)=.0   ! make sure alminy is zero
      call nlaw(data,law)
      agi=ainc+b1inc+b2inc


c     Deductions
c     deductions from 5(ish)% income
      fica=min(socsec(data,law),sslim(law))
c     assumes dependents are less than 12 years old
      if(data(64).eq.0.) then
        if(data(8).gt.0.)ch=600.
      else if(data(64).gt.0.) then
        ch=data(64)
        if(law.eq.1982)ch=min(ch,2000.*data(8))
      endif
      if(law.eq.1981)rnt=rent*.5
      if(law.ge.1982)rnt=min(rent*.5,2500.)
c     provision actually starts earlier;TAXSIM var does not until 1982
      if(law.ge.1982)bus=data(27)
      bded=fica+ch+rnt+bus+data(26)+data(30)+data(62)
c
c     Exemptions
      txp=xmps(law)/data(3)
      if(data(2).eq.2) then
        if(law.le.1986) then
          spy=min(data(85),data(86))                                               !inc for 2earner deduc, nontax pension
          txp=txp+(spy+sec(law))
          txp=min(txp,xmplim(law))
        else if(law.ge.1987) then
          txp=min(data(7)*xmps(law),xmplim(law))
        endif
      endif
      edical=edical*x
      blind=data(10)*2200.
      exemp=(data(8)*xmpd(law))+(data(9)*xmpo(law))+txp+edical+blind
c     SPECIFIC ORDER in which deductions/exemptions must be taken
      binc=b1inc+b2inc
      loss1=0.
      loss2=0.
      if(b1inc.lt.0.)loss1=b1inc
      if(b2inc.lt.0.)loss2=b2inc
      if(law.le.1988) then
        binc=max(0.,binc-bded)
        xtra=max(0.,exemp-binc)
        binc=max(0.,binc-exemp)
c  special conditions for exemps against 10% income
        ainc=max(0.,ainc-(x*xtra))
      else if(law.ge.1989) then
c  calculate 5.375% taxable income
        b1inc=max(0.,b1inc+loss2)
        xded=max(0.,min(bded,bded-b1inc))
        b1inc=max(0.,b1inc-bded)
        xex=max(0.,exemp-b1inc)
        b1inc=max(0.,b1inc-exemp)
c  calculate 5% taxable income
        b2inc=max(0.,b2inc+loss1)
        b2inc=max(0.,b2inc-xded)
        xex2=max(0.,xex-b2inc)
        b2inc=max(0.,b2inc-xex)
c  'x' is  marital status binary variable
        ainc=max(0.,ainc-(x*xex2))
      endif



c     Tax Calculation
      taxinc=ainc+b1inc+b2inc
      if(law.le.1988) then
        statxb=.05*binc
        rt=.05
      else if(law.ge.1989) then
        statxb=(.05*b2inc)+(tab89(law)*b1inc)
        rt=tab89(law)
      endif
      if(law.le.1989)statxa=.10*ainc
      if(law.ge.1990)statxa=.12*ainc                                                 !*********is this right????
      statax=(statxa+statxb) * surtax(law)                                           !type income C 10% to 12%
c      if(statax.lt.0.)write(*,*)'statax',statax,' a',statxa,' b',statxb
c     only single and joint filers can receive credits
      if(data(2).ne.2.and.data(2).ne.3.and.data(2).ne.6) then
         s=1.
      else if(data(2).eq.2) then
         s=2.
      else if(data(2).eq.3.or.data(2).eq.6) then
         s=0.
      endif
c     no tax status determination and sales tax credit
      if(s.eq.1.) then
        if(agi.le.nts(law,1)) ntscr=statax
      else if (s.eq.2.) then
        if(agi.le.nts(law,2)) then
          ntscr=statax
          if(law.le.1983) then
            scred=(8.*data(7))+(4.*data(8))
          else if(law.ge.1984) then
            scred=0.
          endif
        else if(s.eq.0) then
          ntscr=0.
        endif
      endif
c   tax can not reduce income below a certain point
      if(law.le.1986) then
        if(s.eq.1.and.agi.gt.nts(law,1)) then
          if(agi-statax.lt.nts(law,1))txcr=twn(statax-
     &     (agi-nts(law,1)),0.,statax)
        else if(s.eq.2..and.agi.gt.nts(law,2)) then
          if(agi-statax.lt.nts(law,2))txcr=twn(statax-
     &     (agi-nts(law,2)),0.,statax)
        else if(s.eq.0.) then
          txcr=0.
        endif
      else if(law.ge.1987) then
        if(s.eq.1.) then
          if(agi.le.14000..and.agi.gt.8000.) then
            txcr=twn(statax-((agi-8000.)*.1),0.,statax)
          endif
        else if(s.eq.2.) then
          if(agi.le.21000..and.agi.gt.12000.) then
            txcr=twn(statax-((agi-12000.)*.1),0.,statax)
          endif
        else if(s.eq.0.) then
          txcr=0
        endif
      endif
c     Credits
      credit=ntscr + txcr + scred + min(data(38),1000.)
c      if(credit.ne.0..and.ntscr.ne.0..and.txcr.ne.0.) then
c        write(*,*)'cr',credit,' nts',ntscr,' txcr',txcr,'tx ',statax
c      endif
      statax=statax-credit
      return
      end


c  MICHIGAN
c  State 23
c
c  Updated through 1994

      subroutine mitax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(100),comnew(100)
      dimension proptb(2,5),fuelcr1(0:6),rate(1977:1994),cin(1977:1994)
      dimension xmp(1977:1994,2),pallow(1977:1994),fuelcr2(0:6)
      dimension cin2(1977:1994)
      data rate/5*.046,.051,.0635,.0585,.0533,8*.046,.0447/
      data xmp/10*1500.,1600.,1800.,2000.,5*2100.,
     &         10*0.,1400.,1200.,1000.,5*900./
      data pallow/5*1.e20, 65000., 68500., 70950., 10*73650./
      data proptb / 3000., 0., 4000.,.01,5000.,.02,6000.,.03,
     @  1.e20,.035/
      data fuelcr1 / 0.,200., 240., 280., 310., 340., 370. /
      data fuelcr2/ 0.,272., 326., 379., 421., 480., 550./
c     inflation factor for fuel credit; uneven in later years
      data cin/0.,2*1.,1.13,1.16,1.27,2*1.36,2*1.,1.05,1.09,6*1.13 /
c     alternate inflation factor for some backets, fuel credit
      data cin2/8*0., 2*1., 1.03, 1.07, 6*1.11/
c
      mstat=data(2)
      nfile = int(filing(mstat,1.,2.,3.,2.))
      rt=rate(law)

c     AGI
      agi=comnew(2)+min(data(65),data(7)*50.)                                        !political contribu
      if(nfile.ne.2)then
        agi=agi-min(data(20)+data(72),7500.)                                       !fully&part taxable pensions
      else if(nfile.eq.2) then
        agi=agi-min(((data(20)+data(72))/data(3)),10000.)
      endif
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)                              !2earner deduc
      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi
      if(law.ge.1987)agi=agi-data(22)                                                !alimony
c

c     Exemptions
      x=data(7)+data(8)+data(9)+data(10)
      old=data(9)+data(10)
      if(law.lt.1987) then
        exemp=x*xmp(law,1)
      else if(law.ge.1987) then
c     extra exemption for the unemployed
        ump=0.
        if(data(82).ge.comnew(2)*.5)ump=1.                                         !unemploy compensation
        exemp=((x-old)*xmp(law,1))+((old+ump)*xmp(law,2))
      endif


c     Credits
      taxinc=max(agi-exemp,0.)
      regtax=rate(law)*taxinc
c     solar energy credit
      solar=0.
      if(law.ge.1979)solar=data(38)                                                  !resid energy crdt
c  regular property tax
      ptax=0.
      pcred=0.
      all=0.
      all=pallow(law)
      if(hy.lt.all+10000.) then
        ptax=data(51)+xif(law.le.1993,.17*rent)+xif(law.ge.1994,.2*rent)               !real estate tax
        if(old.eq.0) then
          pcred=min(1200.,max(.6*(ptax-.035*hy),0.))
        else if(data(9).gt.0.and.data(10).eq.0.) then
c         special old age property tax credit
c           assume state equalized value of homestead less than $3500.
          if(law.lt.1980) then
            pcred=ptax
          else if(law.ge.1980) then
            pcred=max(ptax-tablk(proptb,5,hy,data)*hy,0.)
          endif
        else if(data(10).gt.0) then
c         special blind or veteran's property tax credit
          pcred=ptax
        endif
c       reduction of credit for hy over a certain amount
        if(hy.gt.all) then
          over=(max(hy-all,0.))/1000.
          deg=over+1.
          credit=max(0.,(pcred-(.1*pcred*deg)))
        endif
        pcred=min(pcred,1200.)
      endif


c fuel credit
      fuel=0.
      nexemp=0.
      xemp=0.
      nexemp=min(data(7)+data(8)+data(9)+data(10),6.)
      xemp=max(0.,data(7)+data(8)+data(9)+data(10) - 6.)
      if(law.le.1984) then
        fuel=max(0.,(fuelcr1(nexemp)*cin(law))-.035*hy)
      else if(law.ge.1985) then
c       fuel credits are unevenly adjusted after 1985
        fc=fuelcr2(nexemp)
        if(fc.gt.450.)fc=fc*cin(law)
        if(fc.gt.400.and.fc.lt.450)fc=fc*cin2(law)
        if(fc.gt.370.and.fc.lt.390.and.law.eq.1989)fc=fc*1.03
        fuel=max(0.,(fc-.035*hy+(xemp*cin(law)*70.)))
      endif
      credit=solar
      credit=credit+fuel+pcred
c     changed for new accounting of refundable credits; solar was the
c       only regularly non-refundable credit
      statax=max(0.,regtax-credit)
50    continue
      return
      end


c  MINNESOTA
c  State 24
c
c  Updated through 1994

      subroutine mntax94(data,comnew,statax,law)
      real data(100),comnew(100)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      integer deps
c      real ptab(2,22),ptab85(4,41)
      real cred(1977:1994),plmax(1977:1994),hcred,cded(1977:1994)
      real stnd(1988:1994,5)
c     real pmn1(1977:1985),pmx1(1977:1985), rfrac(1977:1985)
      real stdaif(1977:1994), cmax(1977:1994,2), seless(1977:1994)
      real pnsion (1977:1994,2),semax(1977:1994)
      real eld(4,3),ylow(6,4),cymax(1977:1994,2)
      data stnd/3000.,3100.,3250.,3400.,3600.,3700.,3800.,
     &          5000.,5200.,5450.,5700.,6000.,6200.,6350.,
     &          4400.,4550.,4750.,5000.,5250.,5450.,5600.,
     &          2*750.,800.,850.,2*900.,950.,
     &          2*600.,2*650.,2*700.,750./
      data ylow  /4400.,5200.,6000.,6700.,  7300., 7800.,
     &            4800.,5800.,6900.,7800.,  8400., 8900.,
     &            5500.,7000.,8000.,8900.,  9600.,10000.,
     &            5800.,7400.,8800.,10000.,10500.,11000./
c      data ptab/3000.,.005,4000.,.006,5000.,.007,6000.,.008,
c     $ 7000.,.009,8000.,.01,9000.,.011,10000.,.012,11000.,.013,
c     $ 12000.,.014,20000.,.015,23000.,.016,26000.,.018,31000.,.02,
c     $ 36000.,.022,41000.,.024,45000.,.026,53000.,.028,65000.,.03,
c     $ 82000.,.032,100000.,.035,1.e20,.04/
c      data ptab85/
c     $  3000.,1.0, 5.,1125., 3500.,1.0, 6.,1125., 4000.,1.0, 7.,1125.,
c     $  4500.,1.0, 8.,1125., 5000.,1.0, 9.,1125., 6000.,1.0,10.,1125.,
c     $  7000.,1.0,11.,1125., 8000.,1.0,12.,1125., 9000.,1.1,13.,1125.,
c     $ 10000.,1.2,14.,1125.,11000.,1.3,15.,1125.,12000.,1.4,16.,1125.,
c     $ 13000.,1.5,17.,1125.,14000.,1.5,18.,1125.,15000.,1.5,19.,1125.,
c     $ 16000.,1.5,20.,1125.,17000.,1.5,21.,1125.,18000.,1.5,22.,1125.,
c     $ 19000.,1.5,23.,1125.,20000.,1.5,24.,1125.,21000.,1.6,25.,1125.,
c     $ 22000.,1.6,27.,1125.,23000.,1.6,29.,1125.,24000.,1.8,31.,1125.,
c     $ 25000.,1.8,33.,1105.,26000.,1.8,35.,1080.,27000.,2.0,38.,1050.,
c     $ 28000.,2.0,41.,1020.,29000.,2.0,44., 990.,30000.,2.0,47., 960.,
c     $ 31000.,2.0,50., 930.,32000.,2.2,50., 900.,33000.,2.2,50., 800.,
c     $ 34000.,2.2,50., 700.,35000.,2.2,50., 600.,36000.,2.2,50., 500.,
c     $ 37000.,2.4,50., 400.,38000.,2.4,50., 300.,39000.,2.4,50., 200.,
c     $ 40000.,2.4,50., 100.,1.e20 ,2.4,50.,   0./
      data pnsion/0.,  7200., 10000., 7*11000., 8*0.,
     &                     0., 13000., 8*17000., 8*0./
      data eld/35000., 32000., 28000., 17500.,
     &         10000., 10000.,  8000.,  5000.,
     &         15000., 12000., 12000.,  7500./
      data seless/ 2*.75, 2*.76, 2*1., 3*.75, .6,8*1./
      data semax/  1.e20, 358.43, 445.18, 503.5, 14*1.e20/
c      data arate /  .35,   .5,   .5,   .5,   .5,   .5,   .5,   .5,   .5/
      data cred  /  21.,  40.,  55.,  60.,  66.,  67.,  68.,  70.,  70.,
     &              73.,  0.,    0.,   0.,   0.,   0.,  3*0./
      data plmax /  25.,  25.,  50.,  50.,  50.,  50.,  50.,  50.,  50.,
     &              50.,   0.,   0.,   0.,   0.,   0.,  3*0./
c      data pmn1  / 325., 325., 500., 500., 500., 500., 700., 700.,   0./
c      data pmx1  / 800., 800.,1000.,1000.,1000.,1000.,1125.,1125.,   0./
c      data rfrac /  .22,  .22,  .23,  .23,  .23,  .23,  .23,  .23,  .23/
c      data std   /1000.,1000.,2000.,2000.,2206.,2250.,2270.,2300., 2400,
c    &             2500., 3*0./
      data cded/4*12000., 2*15000., 14000., 5*10000., 6*13351./
      data cymax/ 4*18000., 2*23000., 6*24000.,4*27000.,28830.,29290.,
     &            4*15000., 2*31000., 6*24000.,4*27000.,28830.,29290./
      data cmax/ 4*1800., 1.e20, 400., 480., 11*720.,
     &           4*3600., 1.e20, 800., 960., 11*1440./
      data stdaif/4*1.,1.103, 1.125, 1.135, 1.15, 1.2, 1.25, 8*0./
c      data tiaf  /   1.,   1.,   1.,   1.,1.004,1.006,1.009,1.013,   1./
c
c indexing covers brackets,standard deduction and general credit.

      rt=0.
c
c
c     AGI
      agi = comnew(2)-data(22)                                                       !alimony
      if(law.le.1982)agi=agi-data(33)                                                !alimony received
      if(law.le.1984)agi=agi-xjobs(data,law)
c     lower capital gains deduction
      if(law.ge.1979.and.law.le.1982)agi=agi + (.1*comnew(7))                        !cap gains deduct
      if(law.ge.1979.and.law.le.1986)agi=agi-comnew(78)                              !unemply tax in agi
      if(law.ge.1982.and.law.le.1985)agi=agi+comnew(32)                              !two earner deduc
      if(law.eq.1984)agi=agi-comnew(79)
c     pnsion exclusion                                                               !ssagi
      taxpen=data(20)+data(72)
      tlim=max(0.,comnew(2)-pnsion(law,2))
      penexcl=min(taxpen,max(0.,pnsion(law,1) - tlim))
c     true after 1987**********************
      if(law.eq.1985.or.law.eq.1986) then
        if(data(9).eq.0.and.data(10).eq.0.)penexcl=0.
      endif
      agi=agi-penexcl
c     use old ira and keough limits for some years
      if(law.ge.1982.and.law.le.1984) then
        agi=agi+keoless(data,comnew,1981)
        agi=agi+iraless(data,comnew,1981)
      endif
c federal tax deduction
      fedtax=max(0.,comnew(1)-(data(43)*seless(law)))                                !self employ tax
      fedtax=max(0.,fedtax-max(((1.-seless(law))*data(43))-semax(law),
     & 0.))
c     pro rated by minnesota ago / federal agi
      if(comnew(2).gt.0.and.agi.ge.0) then
        fedtax=fedtax*min(1.,((agi+data(22))/comnew(2)))
      endif
      if(law.le.1984)agi=agi-fedtax
c
c  deduction for the elderly and disabled
      eldded=0.
      mst=data(2)
      num=data(9)+data(10)
      if(law.ge.1988.and.num.gt.0) then
        if(mst.eq.2.and.num.ge.2)ndx=4
        if(mst.eq.2.and.num.eq.1)ndx=3
        if(mst.ne.2.and.mst.ne.3.and.mst.ne.6)ndx=2
        if(mst.eq.3.or.mst.eq.6)ndx=1
c       income limits
        if(comnew(2).le.eld(ndx,1)) then
          eldded=eld(ndx,2)-(comnew(84)-comnew(79))                                  !gross ss benefits,ssagi
          yless=max(0.,comnew(2)-eld(ndx,3))/2.
          eldded=max(0.,eldded-yless)
        endif
      endif
c
c
c     Exemptions are deductions only after 1987
      exemps=0.
      if(law.ge.1987) exemps=comnew(83)                                              !exemp amt
c deductions. percentage standard deduction or itemized.
      txp=data(7)
      sep=data(3)
      ag=max(0.,agi)
      if(law.le.1978) then
        stded=min(1000.*stdaif(law),.1*ag)
      else if(law.ge.1979.and.law.le.1984) then
        stded=min(2000*stdaif(law),.1*ag)
      else if(law.eq.1985.or.law.eq.1986) then
        stded=min((2000*stdaif(law))/sep,.1*ag)
      else if(law.ge.1987) then
        stded=comnew(3)
      endif
c

c     Itemized Deductions
      xitded=comnew(24)-data(50)                                                     !deduc, stat&loc inc tax
      if(law.le.1981)xitded=xitded-comnew(20)+data(47)+data(48)+data(49)             !med deduc,health insur, medicine, medical&dental
      if(law.le.1982)xitded=xitded + min(data(65),100.*txp)                          !polit contribut
      if(law.le.1984)xitded=xitded-max(comnew(23)-.3*ag,0.)                          !charitible deduc
      if(law.ge.1987)xitded=xitded*comnew(26)                                        !flag for itmzd
      deduc=max(stded,xitded)
      taxinc=max(0.,agi-deduc-exemps)

      if(law.ge.1988) then
        old=data(9)+data(10)
        mst=data(2)
        nfile=filing(mst,1.,2.,3.,2.)
        taxinc=comnew(29)
        oldd=stnd(law,5)*old
        if(nfile.eq.1.or.nfile.eq.3) oldd=old*stnd(law,4)
        add=min(max(comnew(24)-stnd(law,nfile)/sep-oldd,0.),data(50))
        subract=data(22)+eldded
        taxinc=taxinc-subract+add
      endif
      call mnrate(mst,taxinc,fedtax,law,statax,rt)
c MARK
      polcr=0.
      if(law.le.1986) then
c       IGNORE this section if you are trying to get a simple idea of the
c         minn tax system
c       calculate credit value of political contributions deduction; can
c       take either deduction or credit
        xitded=xitded+min(data(65),100.*txp)
        deduc=max(stded,xitded)
        taxinc=max(0.,agi-deduc-exemps)
c       calculate tax with political deduction
        call mnrate(mst,taxinc,fedtax,law,poltax,prt)
c       credit value is difference between tax w/ & w/out the deduction
        polcr1=max(0.,statax-poltax)
c       credit value can not be greater than statax
        polcr2=min(.5*data(65),plmax(law)*txp,statax)
c
        if(polcr1.gt.polcr2) then
          statax=poltax
        else if(polcr2.ge.polcr1) then
          xitded=xitded-min(data(65),100.*txp)
          deduc=max(stded,xitded)
          taxinc=max(0.,agi-deduc-exemps)
          call mnrate(mst,taxinc,fedtax,law,statax,rt)
          polcr=min(.5*data(65),plmax(law)*txp)
        endif
      endif
c
c     Non Refundable Credits
      if(law.eq.1977) then
        gcred=(data(7)+data(8)+data(9))*cred(law)
        gcred=gcred + (data(10)*25.)
      else if(law.eq.1978) then
c         taxpayer exemption is $40; additional taxpayer exemptions for
c         age and blindness are $20 for the first exemption for each
c         taxpayer, and $30 for the next exemption for each taxpayer.
c         Dependent exemptions are $40 each.
c
        gcred=(40.*data(7))+(20.*data(9))+(20*data(10))
        gcred=gcred+(10.*max(0.,data(10)+data(9)-data(7)))
        gcred=gcred+(40.*data(8))
      else if(law.ge.1979) then
        gcred=comnew(68)*cred(law)                                                       !exemps
      endif
c
c  homemaker credit
c  credit for homemakers with at least one dependent
      hcred=0.
      if(law.ge.1978.and.law.le.1984) then
        hcred=50.
        if(txp.eq.1.) then
          if(data(11).gt.0.or.data(17).ne.0)hcred=0.                                 !bus net incm
        endif
        if(data(85).ne.0.or.data(86).ne.0)hcred=0.                                 !taxpayer&spouse earned income crdt
        if(mst.eq.3.or.mst.eq.6)hcred=0.
        if(data(8).eq.0)hcred=0.
        if(law.ge.1979.and.comnew(2).gt.(25000./sep))hcred=0.
      endif
c
c residential energy credit
      encred=0.
      if(law.ge.1979.and.law.le.1984)encred=.7*data(38)                              !residential energy crdt
c
c credit for elderly and disabled
      eldcr=0.
      if(law.eq.1987)eldcr=comnew(54)*.4                                             !credit for elderly
      credit=gcred+polcr+hcred+encred+eldcr
c
c low income alternative tax
c
      altax=0.
      if(law.le.1984.and.comnew(2).le.20000.) then
        npop=min(data(7)+data(8),6.)
        ndx=nint(min(law-1976.,4.))
        ytest=max(0.,hy-ylow(npop,ndx))
        altax=max(0.,statax-credit-ytest)
      endif
      credit=credit+altax


c 1991 credit for working families
      if(law.ge.1991.and.data(11).le.21250.and.data(8).ge.1) then
        work=xif(law.le.1992,.10*comnew(59))
        work=work+xif(law.ge.1993,.05*comnew(59))
        credit=credit+work
      endif
c
c child care credit: refundable
c
      chcr=0.
      deps=min(data(8),2.)
      deps=max(deps,1)
      if(comnew(2).le.cymax(law,int(deps))) then
        cost=0.
        if(law.le.1980) then
          cost=comnew(53)/2.                                                       !child care crdt
        else if(law.eq.1982.or.law.eq.1983) then
          cost=.2*comnew(76)                                                       !child care crdt
        else if(law.ge.1984) then
          cost=comnew(53)
        endif
        cost=min(cost,cmax(law,deps))
        over=max(0.,comnew(2)-cded(law))
        if(law.le.1982) then
          chcr=max(0.,cost-(.05*over))
        else if(law.ge.1983) then
          chcr=max(0.,cost-(.05*deps*over))
        endif
      endif
      statax=max(0.,statax-credit)
      almtax=0.
c      almtax=.04*data(63)                                                           !union due
      statax=statax-chcr + almtax
c
c property tax credit
c
c      ptax=data(51)+rfrac(k)*rent                                                   !real estate tax
c      offset=tablk(ptab,22,hy,data)
cc 100% rebate of ptax over offset*agi up to first maximum.
cc arate fraction of ptax in excess of pmax1 up to second maximum
c      if(k.lt.9) then
c         h2=max(hy-20000.,0.)
c         h6=max(hy-26000.,0.)
c         pmax1=max(0.,pmx1(k)-h2*.1667)-h6*.050
c         pmax1=max(pmn1(k),pmax1)+xif(data(9).ne.0.,200.)
c         if(k.lt.7) then
c            if(data(9)+data(10).eq.0.) then
c               pmax2=max(0., 800.-h2*.25-h6*.325)
c            else
c               pmax2=max(0.,1000.-h2*.125-h6*.2)
c            endif
c         elseif(k.ge.7) then
c           if(data(8)+data(9).gt.0) then
c              pmax2=max(0.,1000.-h2*.25-h6*.3)
c           else
c             pmax2=max(0.,1000.-h2*.0833-h6*.2)
c           endif
c        endif
c        pcred=twn(twn(ptax-offset*hy,0.,pmax1)+
c     $        max(0.,(ptax-pmax1))*arate(k),0.,pmax2)
c      elseif(k.ge.9) then
c        call mnlook(ptab85,4,40,hy,i)
c        pcred=twn((ptax-ptab85(2,i)*hy)*ptab85(3,i),0.,ptab85(4,i))
c      endif
c      if(k.ge.7) pcred=pcred*disap(agi,36000.,40000.)
c
c       credit=credit+pcred+chcr
c      2/13/91 this section was commented out before accounting changes
c      check almtax, etc.: added ptax=0., above
c      statax=max(0.,statax-pcred-chcr+almtax)
      statax=max(0.,statax-pcred)
c      if(count.ne.0)write(6,2)
c      if(count.ne.0)write(6,1)stded,xitded,agi,taxinc,exemp,statax
c      if(count.ne.0)write(6,3)
c      if(count.ne.0)write(6,1)gcred,altax,hcred,elder,chcr
c1     format(1x,10f8.0)
c2     format('    stded, xitded,    agi, taxinc,  exemp,  statax')
c3     format('   gcred,  altax, homecr,  elder,    chcr')
      return
      end
c

c  MISSISSIPPI
c  State 25
c
c  Updated through 1994

      subroutine mstax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      dimension data(100),comnew(100)
      dimension xmp(1977:1994,2),old(1977:1994),dep(1977:1994)
      dimension tab77(2,2),tab83(2,3)
      data xmp/2*4500.,2*5250.,14*6000.,  2*6500.,2*8000.,14*9500./
      data old/2*750., 16*1500./
      data dep/2*750., 16*1500./
      data tab77/5000., 3., 1.e20, 4./
      data tab83/5000., 3.,10000., 4.,1.e20, 5./

      rt=0.
c     AGI
      agi=comnew(2)-comnew(6)+data(70)+data(68)+divexc(data,comnew,law)                  !taxable capgn,lng&short term gains
      retiry=data(20)+data(72)                                                       !fully&part tax pensions
      if(law.le.1978)retiry=retiry+comnew(84)                                        !deductions
      if(law.le.1993) then
        agi=agi-min(retiry,5000.*data(7))
      else
        agi=agi-retiry
      endif
      if(law.le.1978) agi=agi+data(62)-data(23)+data(26)                             !alimony paid-received, moving expense
      if(law.le.1979) agi=agi+comnew(12)+comnew(14)+data(30)                         !ira,keogh,interest penalty/early withdrawl
      if(law.le.1980) agi=agi-data(22)                                               !state inc tax refunds
      if(law.ge.1982.and.law.le.1986) agi=agi+comnew(32)                             !2earner deduc
      if(law.ge.1984)agi=agi-comnew(79)                                              !ssagi
c capgns treated like federal: is this right???????
      if(law.ge.1992)agi=agi+comnew(6)-comnew(7)                                     !taxable capgains, capgn ded

c     Exemptions
      mst=data(2)
      if(mst.ne.1)exemp=(xmp(law,2))/data(3)
      if(mst.eq.1)exemp=xmp(law,1)
      exemp=exemp+(data(8)*dep(law))+((data(9)+data(10))*old(law))


c     Standard Deduction
      txp=data(7)
      if(law.le.1978)stded=min(750.*txp,.15*max(0.,agi))
      if(law.eq.1979)stded=min(1500.*txp,.15*max(0.,agi))
      if(law.ge.1980)then
        stded=2300.
        if(mst.ne.1) stded=3400./data(3)
      endif


c     Itemized Deduction
      xitded=(comnew(24)*comnew(26)) -data(50)                                      !polit cntrib,flag:itemz,state&local inc tax,home mort intrst
      if(law.le.1978) then
        taxded=data(55)+data(52)                                                      !state&loc tax deduc,general sales tax
        contri=data(58)+data(59)+data(60)-(.2*max(0.,agi))                            !cash,noncash,carryover contribut
        medical=comnew(20)-max(data(47)+data(48)+data(49)-2000.,0.)                   !medical ded,healthinsur,drugs,other medical
        xitded=xitded-taxded-contri-medical
      endif
c in 1992 you can choose to use federal or ms way of itemizing
      if(law.eq.1992)xitded=max(xitded,comnew(85))                                   !zitem
c originally missed personal interest paid: is this right??????
c     if(law.le.1986)pinrt=?
c     if(law.eq.1987)homint=*.65
c     if(law.eq.1988)homint=*.40
c     if(law.eq.1989)homint=*.20
c     if(law.eq.1990)homint=*.10

c     Tax Calculation
      statax=0.
c  statax deduct until 1992
      do 100 iter=1,2
        if(law.ge.1979.and.law.le.1991) xitded=xitded+statax
        deduc=max(stded,xitded)
        taxinc=max((agi-deduc-exemp),0.)
c       married couples must compute tax seperately before & incl 1983
        if(law.le.1982)call look(tab77,taxinc,2,n,statax,1.,-data(2),rt)
        if(law.eq.1983)call look(tab83,taxinc,3,n,statax,1.,-data(2),rt)
        if(law.ge.1984)call look(tab83,taxinc,3,n,statax,1.,0.,rt)
100   continue
      return
      end


c  MISSOURI
c  State 26
c
c  Status: Updated through 1994

      subroutine motax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(100), comnew(100)
      dimension proptb(2,24),basadj(1977:1994),aif92(1991:1994)
      real motab (2,10),ymax(1977:1994),pmax(1977:1994),ss(1977:1994)
      real addm (1977:1994)
      data aif92/ 1., 1.05, 1.0845, 1.118/
      data motab /  1000., 1.5,  2000., 2. ,  3000., 2.5,  4000., 3.,
     &  5000., 3.5, 6000., 4.,   7000., 4.5,  8000., 5.,   9000., 5.5,
     &  1.e20, 6./
      data ss/  965., 1071., 1404., 1588., 1975., 2170., 2391., 2533.,
     &  2791., 3003., 3132., 3380., 3605., 3925., 5123., 3411.,3571.,
     &  3757./
      data proptb /   2400., 0.00, 2600.,  .125,  2800.,  .250,
     2  3000.,  .375, 3200., 0.50, 3400.,  .675,  3600.,  .750,
     3  3800.,  .875, 4000., 1.00, 4200., 1.125,  4400., 1.25,
     4  4600., 1.375 ,4800., 1.50, 5000., 1.625,  5200., 1.755,
     5  5400., 1.875, 5600., 2.25, 6000., 2.5,    6200., 2.75,
     6  6400., 3.,    6600., 3.25, 6800., 3.5,    7000., 3.75,
     8  8500., 4. /
      data basadj/  3*0.,     200.,   400.,  2*600.,  1000.,
     &             1300.,    1500.,  1700.,   1900.,  2600.,
     &             2700.,    2700.,  3*2700./
      data addm/ 12*500.,    6*2000./
      data ymax/ 5*8500., 2*10000., 11000.,  11500.,
     &   12000.,  12500.,   13000., 13500.,  14000.,
     &   14500.,  3*15000./
      data pmax/  8*500.,  10*750./

      sep=data(3)
      rt=0.
c     AGI
c     almost exactly federal definition of agi
      agi=comnew(2)-data(22)                                                         !alimony


c     Exemptions
      s=1.
      if(data(2).eq.1)s=1.
      if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6)s=2.
      if(data(2).eq.5.and.data(8).ge.1)s=3.
      if(data(2).eq.4.or.data(2).eq.7)s=4.
      exemp=0.
      if(s.eq.1.or.s.eq.2) then
          exemp=(data(7)*1200.) + (data(8)*400.)
        elseif(s.eq.3.or.s.eq.4) then
          exemp=2000. + (data(8)*400.)
      endif
c pension exemp if gov not private pension:assume it is public
      if(law.ge.1990)then
        magi=agi-comnew(79)                                                          !ssagi
        if(data(2).ne.1)slim=25000.
        if(data(2).eq.1)slim=16000.
        if(magi.ge.slim)scred=0.
        if(magi.le.slim)scred=min(6000.,slim-magi)
        exemp=exemp+scred
      endif

c     Standard Deduction
      stded=0.
      stded=comnew(3)                                                                !zero bracket amnt


c     Itemized Deductions
      xitded=0.
      xitded=comnew(24)                                                              !deduct
      fica=min(socsec(data,law),ss(law)*data(7))
c this is a little uncler
      stax= data(50)+data(55)                                                       !all state&loc tax
c State Tax Declaration Phaseout
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            stax=xprop*stax
          endif
        endif
      endif
      septx=data(43)
      if(law.eq.1993)septx=min(11058.*data(7),data(43))
      xitded=xitded+fica-stax+septx                                                  !self employ tax
c
      deduc=max(stded,xitded)
c  extra federal tax deductions for non- and itemezers
c  subtract other taxes because they are included in comnew(1);
c  don't want to double count for itemizers
      fedtax=max(0.,comnew(1)-septx)
      if(law.ge.1994)fedtax=min(fedtax,10000./sep)
      deduc=deduc+fedtax
      taxinc=max(0.,agi-deduc-exemp)




c     mo prov taxing separately may mean lower taxes
c     if(data(85).gt.0.and.data(86).gt.0.)then                                       !earn inc for 2earner deduc,imputed earn inc
c         hs=data(85)/(data(85)+data(86))
c         wf=data(86)/(data(85)+data(86))
c         hstaxy=hs*taxinc
c         wftaxy=wf*taxinc
c         if(hstaxy.lt.9000.)hstaxy=(aint(hstaxy/100.))*100.
c         if(wftaxy.lt.9000.)wftaxy=(aint(wftaxy/100.))*100.
c         call look(motab,hstaxy,10,n,hsttx,1.,-data(2),prt)
c         call look(motab,wftaxy,10,n,wsttx,1.,-data(2),prt)
c         statax=hsttx+wsttx
c       else
          call look(motab,taxinc,10,n,statax,1.,0.,rt)
c     endif
      m=0.
      if(data(2).eq.2)m=1.
      if(data(9).gt.0..and.hy.lt.(ymax(law)+m*addm(law))) then
c       1979 law - propr tax credit - f refundable
         ptax=min(data(51)+.2*rent,pmax(law))                                        !real estate tax
c        for the purposes of this table, credit is computed on
c          the midpoints of $25 brackets


         ptax=(aint(ptax/25.)*25.)+12.5
         do 60 i=1,24
            base=proptb(1,i)+basadj(law)
            ded=hy*(proptb(2,i)/100.)
            if(hy.lt.base) go to 65
60       continue
         i=24
         ded=hy*(proptb(2,i)/100.)
65       pcred=max(ptax-ded,0.)
      else
         pcred=0.
      endif
      if(law.le.1978) pcred=min(pcred,statax)
      credit=pcred
c  changed for new accounting of prop tax
      statax=max(0.,statax-credit)
      return
      end


c  MONTANA
c  State 27

c  Updated through 1994

      subroutine mttax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/zitem,ptax,txrate,h
      real data(255),comnew(255),ptab(2,12)
      real aif(1977:1994),xmp(1977:1994),surtax(1977:1994),ccr(3)
      real tab(2,10),st(1977:1994)
      data tab / 1000., 2., 2000., 3., 4000., 4., 6000., 5., 8000.,
     & 6., 10000., 7., 14000., 8., 20000., 9., 35000., 10., 1.e20, 11./
      data xmp/650.,650.,1050.,1250.,752.,940.,960.,1000.,1040.,1060.,
     &   1100.,1140.,1200.,1260.,1320.,1360.,1400.,1430./
      data st/2*500., 2*1000., 1640., 1760., 1800., 1880., 1950., 1990.,
     &        2060., 2140., 2*2250.,2470.,2540.,2620.,2690./
      data ptab/2000.,0.,3000.,.006,4000.,.016,5000.,.024,6000.,.028,
     &          7000.,.032,8000.,.035,9000.,.039,10000.,.042,
     &          12000.,.045,14000.,.048,1.e20,.05/
      data aif/4*1.,1.1,1.17,1.2,1.25,2*1.3,1.37,1.43,3*1.5,1.6,1.7,1.8/
      data surtax/4*1.1, 6*1., 2*1.1, 1*1.,1.05,1.,1.023,1.047,1./
      data ccr/2400.,3600.,4800./
c
c indexing covers brackets,exemptions and standard deduction.
c
      rt=0.
c     AGI
      agi = comnew(2)-data(22)
      if(law.ge.1981.and.law.le.1986)agi=agi-min(360.,data(72))
      if(law.ge.1981.and.data(9).gt.0)agi=agi-
     &   min(data(14),800.*data(9))
      if(law.ge.1983.and.law.le.1986.and.data(3).eq.1.)
     &   agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-data(82)
      if(law.ge.1985.and.data(3).eq.1)agi=agi+max(comnew(7)-1500.,0.)
c  social security benefits are taxed on a different agi base
      ssagi=0.
      ssa=comnew(84)
      if(law.ge.1984.and.ssa.gt.0) then
        ssbase=agi+.5*ssa+comnew(32)
        ssexcl=25000.
        if(data(2).eq.2.or.data(2).eq.5) ssexcl=32000.
        if(data(2).eq.3.or.data(2).eq.6) ssexcl=0.
        if(law.ge.1994.and.ssexcl.eq.0.) ssexcl=16000.
        ssbase=max(0.,ssbase-ssexcl)
        ssagi=min(.5*ssa,.5*ssbase)
        mst=data(2)
        sep=data(3)
        if(law.ge.1994) then
          ssagi2=ssagi
          xlin24=min(ssagi2,sorm(mst,4500.,6000./sep))+.85*
     &     (agi+.5*ssa+comnew(32)-sorm(mst,4500.,6000./sep))
          ssagi=min(.85*ssa,xlin24)
        endif
      endif
      agi=agi+(ssagi-comnew(79))
c TAXATION OF RETIREMENT INCOME  1991 ?????????? copy of 1099r need to get.

c     Standard Deduction
c indexed to inflation, but not in the same way as the brackets
      txp=data(7)
      if(data(2).eq.3)txp=2
      if(law.le.1978) stded=min(500.*txp,.1*max(0.,agi))
      if(law.eq.1979.or.law.eq.1980)stded=min(1000.*txp,.15*max(0.,agi))
      if(law.ge.1981)stded=min(st(law)*txp,.2*max(0.,agi))
      if(law.ge.1990)stded=max(stded,comnew(1))


c     Itemized Deduction
      xitded=max(0.,comnew(24))-data(50)-data(55)+max(0.,comnew(1))
c   child care expense goes under itemized deduction
      ich=0.
      chexp=0.
      if(data(8).gt.0) then
        ich=twn(0.+data(8),1.,3.)
        chexp=min(data(64),ccr(ich))
        chexp=max(0.,chexp-.5*max(0.,agi-18000.))
      endif
      xitded=xitded+chexp
      deduc=max(stded,xitded)


c     Tax Calculation
c     blindness and age exemptions apply to all years
      exemp=(data(7)+data(8)+data(9)+data(10))*xmp(law)
      taxinc=max(0.,agi-deduc-exemp)
      call look(tab,taxinc,10,n,statax,aif(law),0.,rt)
      statax=statax*surtax(law)
      if(law.eq.1981) then
          ptax=max(data(51),.15*rent)
        else
          ptax=data(51)+.15*rent
      endif
      pcred=0.
      if(data(9).gt.0) then
        if(law.ge.1981.and.law.lt.1983) then
            pcred=twn(ptax-hy*tablk(ptab,12,hy,data),0.,150.)
          elseif(law.ge.1983) then
            pcred=twn(ptax-hy*tablk(ptab,12,hy,data),0.,400.)
        endif
      endif


c     Credits
c     investment credit
      if(law.le.1982)crinv=.2*data(33)
      if(law.ge.1983)crinv=.05*data(33)
      ecred=data(38)
      credit=crinv+ecred
      statax=statax-credit
c     changed for new accounting of property tax credit
      statax=max(0.,statax-pcred)
1     format(1x,10f8.0)
      return
      end


c  NEBRASKA
c  State 28
c surcharge for business depreciation? 1991-- can't find in comnew/data
c
c   Updated through 1994


      subroutine netax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      real data(255),comnew(255)
      dimension rate(1977:1994),cred(1977:1994)
      dimension xmp(1987:1994),arate(1977:1994)
      dimension tabs(2,4), tabm(2,4), tabh(2,4), tabj(2,4)
      dimension tab93s(2,4),tab93j(2,4),tab93h(2,4)
      dimension brack94s(4),brack94j(4),brack94h(4)
      real surtabj(2,4),surtabh(2,4),surtabs(2,4),suraif(1991:1994)
      data suraif/1.,1.05,1.0845,1.118/
      data rate /.18,.16,.18,2*.15,.18,.20,.19,.20,.19,8*0./
      data arate/10*0., 3*.2205,.2401,2*.259,2*.296/
      data cred/3*20.,3*28.,21.,9*0.,65.,69./
c     the fractions below are multiplied by a primary rate, contained
c       in the adj array
      data tabj/ 3000., .64, 28000., .98, 45000., 1.59, 1.e20, 1.87/
      data tabm/ 1500., .64, 14000., .98, 22500., 1.59, 1.e20, 1.87/
      data tabs/ 1800., .64, 16800., .98, 27000., 1.59, 1.e20, 1.87/
      data tabh/ 2500., .64, 23000., .98, 38000., 1.59, 1.e20, 1.87/
      data tab93s/2460., 2.65, 17060., 3.65, 26560., 5.3, 1.e20, 6.99/
      data tab93j/4060., 2.65, 30010., 3.65, 46710., 5.3, 1.e20, 6.99/
      data tab93h/3960., 2.65, 24060., 3.65, 35010., 5.3, 1.e20, 6.99/
      data brack94s/111800., 135800., 281800., 376800./
      data brack94j/111800., 151800., 411800., 579300./
      data brack94h/111800., 149800., 351800., 461800./
      data surtabs/108450., 0., 132450., .437, 278450., .334,
     &             373450., .175/
      data surtabj/108450., 0., 148450., .437, 408450., .334,
     &             575950., .175/
      data surtabh/108450., 0., 146450., .437, 348450., .334,
     &             458450., .175/
      data xmp/ 1100., 1130., 1180.,1230., 1290., 1360., 2*0. /

      if(law.eq.1994) then
        do 1  i= 1,4
          surtabs(1,i)=brack94s(i)
          surtabj(1,i)=brack94j(i)
1         surtabh(1,i)=brack94h(i)
      endif
      credit=0.
      mst=int(data(2))
      rt=0.
      stcred=0.
      sep=data(3)
      stxcr=cred(law)*(data(7)+data(8))
      xcred = 0.
      if(law.ge.1993) then
        if(law.eq.1993) then
          agdiff=max(0.,comnew(2)-filing(mst,54000.,90000.,75000.,
     &     45000.))
        else
          agdiff=max(0.,comnew(2)-filing(mst,56000.,93000.,78000.,
     &     46500.))
        endif
        if(agdiff.gt.0.)xcred=cred(law)-5*(int(agdiff/(5000./sep))+1.)
        stxcr=xcred*comnew(68)
      endif
      ocred=0.
c     elderly credit
      if(law.ge.1981.and.law.le.1988) then
        ocred=comnew(54)*.5
      else if(law.ge.1989) then
        ocred=comnew(54)
      endif
      ecred=0.
      if(law.ge.1982.and.law.le.1987)ecred=data(38)
      chcr=0.
      if(law.ge.1989)chcr=.25*comnew(53)
      credit=stxcr+ecred
      stcred=ocred+chcr
      if(law.le.1986) then
        fedtax=max(comnew(77),0.)
        statax=max(0.,(rate(law)*fedtax))
        rt=rate(law)
      else if(law.ge.1987) then
        agi=comnew(2)
        if(law.ge.1988) agi=agi-data(22)
        xitded=(comnew(24)-data(50)-data(55))*comnew(26)
        stded=comnew(3)
        if(law.ge.1993) then
          diff=max(0.,comnew(2)-100000.*suraif(law)/sep)
          stded=max(0.,comnew(3)-.1*diff)
        endif
        if(law.eq.1987)stded=stded-10.
        taxinc=max(0.,agi-(comnew(68)*xmp(law))-max(xitded,stded))
        if(law.le.1992) then
          if(data(2).eq.1) then
            call netab(taxinc,tabs,statax,law,rt)
          else if(data(2).eq.2) then
            call netab(taxinc,tabj,statax,law,rt)
          else if(data(2).eq.3.or.data(2).eq.6) then
            call netab(taxinc,tabm,statax,law,rt)
          else if(data(2).eq.4.or.data(2).eq.5.or.data(2).eq.7) then
            call netab(taxinc,tabh,statax,law,rt)
          endif
        else
          dagi=comnew(2)
          if(data(2).eq.1) then
            call netab(taxinc,tab93s,statax,law,rt)
            call look(surtabs,dagi,4,n,surtx,1.,0.,surrt)
            statax=statax+surtx
          else if(data(2).eq.2.or.data(2).eq.3.or.data(2).eq.6) then
            if(data(2).ne.2) then
              taxy=taxinc*2
              dagi=comnew(2)*2
              call netab(taxy,tab93j,stax,law,rt)
              call look(surtabj,dagi,4,n,srtx,1.,0.,surrt)
              statax=stax/2+srtx/2
            else
              call netab(taxinc,tab93j,statax,law,rt)
              call look(surtabj,dagi,4,n,surtx,1.,0.,surrt)
              statax=statax+surtx
            endif
          else
            call netab(taxinc,tab93h,statax,law,rt)
            call look(surtabh,dagi,4,n,surtx,1.,0.,surrt)
            statax=statax+surtx
          endif
        endif
      endif
c     no change 2/13/91
c     some credits can not exceed state tax, other can
      amt=arate(law)*comnew(70)
      statax=statax+amt
      statax=max(statax-stcred,0.)
      if(law.ge.1993) then
        statax=min(statax,comnew(77))
      endif
      statax=statax-credit
      return
      end


c   NEW HAMPSHIRE
c   State 30
c
c   Updated through 1994


      subroutine nhtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
c This line is in here to avoid unused variable error
      if(comnew(2).eq.-76587.87)write(*,*) 'unused variable'

      if(law.ge.1981) then
        statax=max(.05*(data(12)+data(14)-(data(7)+data(9)+data(10))*
     &   1200.),0.)
      else if(law.le.1980) then
        statax=max(.05*(data(12)+data(14)-(data(7)+data(9)+data(10))*
     &   600.),0.)
      endif
      rt=.05
      return
      end


c  NEW JERSEY
c  State 31
c
c  Updated though 1994

      subroutine njtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
c   different rates apply for commutrs to penn or ny
      dimension tab(2,3),tabown(2,3),pexcl(7),tabs91(2,5),tabm91(2,6)
      dimension data(255), comnew(255), rate94s(5), rate94m(6)
      data rate94s/1.9,2.375,4.75,6.175,6.65/
      data rate94m/1.9,2.375,3.325,4.75,6.175,6.65/
      data tab/20000., 2., 50000., 2.5, 1.e20, 0./
      data tabs91/ 20000., 2., 35000., 2.5, 40000., 5., 75000., 6.5,
     &             1.e20, 7./
      data tabm91/ 20000., 2., 50000., 2.5, 70000., 3.5, 80000., 5.,
     &            150000., 6.5, 1.e20, 7./
      data tabown/20000.,3250.,50000.,2600.,1.e20,1857./
      data pexcl/7500., 10000., 5000., 2*7500., 5000., 7500./

      if(law.ge.1994) then
        do 1  i=1,5
1          tabs91(2,i)=rate94s(i)
        do 2   i=1,6
2          tabm91(2,i)=rate94m(i)
      endif
      rt=0.
c     AGI
      subract=comnew(78)+comnew(79)+data(62)
      agi=data(11)+data(12)+data(14)+data(17)+data(18)+data(19)+
     & data(21)+data(23)+data(24)+comnew(5)+comnew(8)-
     & xif(law.ge.1992,subract)
      pnsion=data(20)+data(72)
      retiry=data(11)+data(17)+data(75)


c     Deductions
      mst=data(2)
c     pnsion and retirement income exclusion
      deduct=pexcl(mst)
      xtra=max(0.,deduct-pnsion)
      if(data(9).gt.0.or.data(10).gt.0.) then
        agi=agi-twn(pnsion,0.,deduct)
        if(retiry.le.3000.) then
          agi=agi-min(xtra,max(0.,agi))
        endif
      endif


c     Exemptions
      if(law.le.1990)exemp=(data(7)+data(8)+data(9)+data(10))*1000.
      if(law.ge.1991)exemp=(data(7)+data(9)+data(10))*1000.+
     &                  (data(8)*1500.)
      edical=max(0.,(data(47)+data(48)+data(49)-.02*max(0.,agi)))
      taxinc=max(0.,agi-exemp-edical)

c     Credits
      sep=data(3)
      rescred=0.
      rded = 0.
      pded = 0.
      if(law.ge.1985.and.agi.gt.3000/sep) then
        floor=tablk(tabown,3,taxinc,data)/sep
        rded=xif(rent.gt.0.,max(floor*.54,.18*rent))*renter(data,comnew)
        pded=xif(data(51).gt.0.,max(floor    , data(51)))
        if(law.ge.1990) then
          pded=0.
          rded=0.
c new homestead property tax rebate implement 1990,
c but does not offset income tax
        endif
        xtra=pded+rded-taxinc
        if(xtra.gt.0) rescred=.02*xtra
      endif
      taxinc=max(0.,taxinc-rded-pded)
      if(law.le.1982) then
        tab(2,3)=2.5
      else if(law.ge.1983) then
        tab(2,3)=3.5
      endif
      if(law.le.1990) then
        call look(tab,taxinc,3,n,statax,1.,0.,rt)
      else
        if(data(2).eq.2.or.data(2).eq.4)then
          call look(tabm91,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tabs91,taxinc,5,n,statax,1.,0.,rt)
        endif
      endif

      if(agi.lt.3000/sep)statax=0.
      if(law.ge.1994.and.agi.lt.7500./sep)statax=0.
      if(law.le.1984) then
        if(rent.gt.0) then
          pcred=65.
          if(data(9).gt.0.or.data(10).gt.0)pcred=pcred+35.
        endif
      else if(law.ge.1985.and.law.le.1989) then
        if(agi.le.3000) then
          if(rent.gt.0)pcred=35.
          if(rent.eq.0)pcred=65.
        endif
      endif
c  changed 2/13/91 for new accounting of pcred
      credit=rescred+pcred
      statax=max(0.,statax-credit)
      return
      end


c  NEW MEXICO
c  State 32
c
c  Updated through 1994

      subroutine nmtax94(data,comnew,statax,law)
      common/temp/count
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255), comnew(255)
      real food(1977:1994)
      real adf(1977:1994), tabs(2,19), tabm(2,19), tabsp(2,19)
      real proptb(2,17),xmp(1977:1994),amed(1977:1994), l77(2,19)
      real tab77m(2,19),tb77sp(2,19),tab77s(2,19), low77(0:6,19)
      real tab87m(2,7), tab87s(2,7), tab87h(2,7), low81(0:6,21)
      real eldm85(2,7), eldm87(2,9), elds85(2,7), elds87(2,9)
      real eldp85(2,7), eldp87(2,9), std86(1:7), l81(2,21)
      real std90(1:7), tab94m(2,7), tab94s(2,7), tab94h(2,7)
      data tab77m/  2000., 0.8,  4000., 1.0,  6000., 1.4,  8000., 1.8,
     &10000., 2.2, 12000., 2.6, 14000., 3.0, 16000., 3.5, 20000., 4.0,
     &24000., 4.5, 28000., 5.0, 32000., 5.5, 36000., 6.0, 40000., 6.5,
     &50000., 7.0, 70000., 7.5,100000., 8.0,200000., 8.5,  1.e20, 9.0/
      data tab77s/  1000., 0.8,  2000., 0.8,  3000., 0.9,  4000., 1.1,
     & 5000., 1.3,  6000., 1.5,  7000., 1.8,  8000., 2.3, 10000., 2.9,
     &12000., 3.5, 14000., 4.2, 16000., 4.9, 18000., 5.6, 20000., 6.3,
     &25000., 7.0, 35000., 7.5, 50000., 8.0,100000., 8.5, 1.e20,  9.0/
      data tb77sp/ 1000., 0.8,  2000., 1.0,  3000., 1.4,  4000., 1.8,
     & 5000., 2.2,  6000., 2.6,  7000., 3.0,  8000., 3.5, 10000., 4.0,
     &12000., 4.5, 14000., 5.0, 16000., 5.5, 18000., 6.0, 20000., 6.5,
     &25000., 7.0, 35000., 7.5, 50000., 8.0,100000., 8.5,  1.e20, 9.0/
      data tabm/    2000., 0.0,  4000., 0.0,  6000., 0.0,  8000., 0.0,
     &10000., 0.0, 12000., 0.0, 14000., 0.0, 16000., 0.0, 20000., 0.0,
     &24000., 0.0, 28000., 0.0, 32000., 0.0, 36000., 0.0, 40000., 0.0,
     &50000., 0.0, 70000., 0.0,100000., 0.0,200000., 0.0,  1.e20, 0.0/
      data tabs/    1000., 0.0,  2000., 0.0,  3000., 0.0,  4000., 0.0,
     & 5000., 0.0,  6000., 0.0,  7000., 0.0,  8000., 0.0, 10000., 0.0,
     &12000., 0.0, 14000., 0.0, 16000., 0.0, 18000., 0.0, 20000., 0.0,
     &25000., 0.0, 35000., 0.0, 50000., 0.0,100000., 0.0, 1.e20,  0.0/
      data tabsp/   1000., 0.0,  2000., 0.0,  3000., 0.0,  4000., 0.0,
     & 5000., 0.0,  6000., 0.0,  7000., 0.0,  8000., 0.0, 10000., 0.0,
     &12000., 0.0, 14000., 0.0, 16000., 0.0, 18000., 0.0, 20000., 0.0,
     &25000., 0.0, 35000., 0.0, 50000., 0.0,100000., 0.0,  1.e20, 0.0/
      data tab87m/  8000., 2.4, 16000., 3.8, 24000., 4.8, 36000., 5.9,
     &             48000., 6.9, 64000., 7.7,  1.e20, 8.5/
      data tab87h/  5200., 1.8, 10400., 3.0, 18000., 4.5, 28000., 5.8,
     &             40000., 6.9, 52000., 7.7,  1.e20, 8.5/
      data tab87s/  5200., 1.8, 10400., 3.0, 15600., 4.5, 23400., 5.8,
     &             31200., 6.9, 41600., 7.7,  1.e20, 8.5/
      data tab94m/  8000., 2.2, 16100., 3.2, 24000., 4.7, 36000., 6.0,
     &             48100., 7.1, 64000., 7.9,  1.e20, 8.5/
      data tab94s/  5500., 1.7, 11000., 3.0, 16000., 4.7, 27000., 6.0,
     &             31200., 7.1, 41600., 7.9,  1.e20, 8.5/
      data tab94h/  7000., 1.7, 14000., 3.2, 20000., 4.7, 33000., 6.0,
     &             48100., 7.1, 64000., 7.9,  1.e20, 8.5/
      data eldm85/    30000., 6000., 33000., 5000., 36000., 4000.,
     & 39000., 3000., 42000., 2000., 45000., 1000.,  1.e20,    0./
      data elds85/    18000., 6000., 19500., 5000., 21000., 4000.,
     & 22500., 3000., 24000., 2000., 25500., 1000.,  1.e20,    0./
      data eldp85/    15000., 6000., 16500., 5000., 18000., 4000.,
     & 19500., 3000., 21000., 2000., 22500., 1000.,  1.e20,    0./
      data eldm87/    30000., 8000., 33000., 7000., 36000., 6000.,
     & 39000., 5000., 42000., 4000., 45000., 3000., 48000., 2000.,
     & 51000., 1000.,  1.e20,    0./
      data elds87/    18000., 8000., 19500., 7000., 21000., 6000.,
     & 22500., 5000., 24000., 4000., 25500., 3000., 27000., 2000.,
     & 28500., 1000.,  1.e20,    0./
      data eldp87/    15000., 8000., 16500., 7000., 18000., 6000.,
     & 19500., 5000., 21000., 4000., 22500., 3000., 24000., 2000.,
     & 25500., 1000.,  1.e20,    0./
      data proptb /    1000.,  40.,   2000.,   50.,  3000.,   60.,
     &  4000.,   70.,  5000.,  80.,   6000.,   90.,  7000.,  100.,
     &  8000.,  110.,  9000., 120.,  10000.,  150., 11000.,  180.,
     & 12000.,  210., 13000., 240.,  14000.,  270., 15000.,  300.,
     & 16000.,  360.,  1.e20, 500./
      data low77/ 500.,  87., 103., 115., 125., 132., 209.,
     &           1000., 102., 131., 152., 172., 187., 307.,
     &           1500.,  91., 127., 156., 184., 204., 347.,
     &           2000.,  68., 111., 146., 183., 209., 362.,
     &           2500.,  39.,  89., 128., 173., 203., 363.,
     &           3000.,  10.,  60., 106., 157., 192., 354.,
     &           3500.,   5.,  29.,  79., 137., 177., 336.,
     &           4000.,   3.,   5.,  49., 115., 158., 314.,
     &           4500.,   0.,   4.,  17.,  89., 136., 288.,
     &           5000.,   0.,   3.,   8.,  62., 113., 255.,
     &           5500.,   0.,   0.,   4.,  33.,  89., 220.,
     &           6000.,   0.,   0.,   3.,  13.,  62., 183.,
     &           6500.,   0.,   0.,   0.,   7.,  34., 143.,
     &           7000.,   0.,   0.,   0.,   3.,  15., 112.,
     &           7500.,   0.,   0.,   0.,   0.,   8.,  83.,
     & 8000., 0., 0., 0., 0., 4.,52., 8500., 0.,0.,0.,0.,0.,21.,
     & 9000., 0., 0., 0., 0., 0., 5.,1.e20,  0.,0.,0.,0.,0.,0./
      data low81/  500., 105., 120., 130., 140., 150., 230.,
     &            1000., 130., 155., 180., 205., 225., 325.,
     &            1500., 120., 160., 195., 230., 250., 355.,
     &            2000., 110., 155., 190., 235., 265., 370.,
     &            2500.,  80., 135., 180., 225., 260., 375.,
     &            3000.,  50., 110., 160., 215., 245., 365.,
     &            3500.,  30.,  80., 135., 200., 240., 345.,
     &            4000.,  20.,  50., 105., 185., 230., 320.,
     &            4500.,  10.,  30.,  75., 160., 210., 290.,
     &            5000.,   5.,  15.,  50., 135., 190., 270.,
     &            5500.,   0.,  10.,  30., 115., 160., 230.,
     &            6000.,   0.,   5.,  15.,  80., 140., 190.,
     &            6500.,   0.,   0.,  10.,  50., 120., 150.,
     &            7000.,   0.,   0.,   5.,  35.,  95., 120.,
     &            7500.,   0.,   0.,   0.,  25.,  65.,  90.,
     & 8000., 0., 0., 0.,15.,40., 60.,8500.,0.,0.,0.,5.,25.,45.,
     & 9000., 0., 0., 0., 0.,15.,30., 9500.,0.,0.,0.,0., 5.,20.,
     &10000., 0., 0., 0., 0., 0.,10., 1.e20,0.,0.,0.,0., 0.,0./
      data l77/38*0./
      data l81/42*0./
c      data std84/2230.,3400.,1700.,2230.,3400.,1700.,2230./
c      data std85/2390.,3540.,1770.,2390.,3540.,1770.,2390./
      data std86/3000.,4000.,2000.,3500.,4000.,2000.,3500./
      data std90/3250.,5450.,2725.,4750.,5450.,2725.,4750./
      data xmp/2*750.,5*1000.,2*0.,4*2000.,2050.,4*0./
      data food/2*0.,2*40.,5*45,4*52.5,5*0./
      data amed/4*5.,9*7.5,5*0/
      data adf/4*1.,.7441,.6641,4*.867,8*1./
c
      rt=0.
      if(law.le.1986) then
        do 10 i=1,19
          tabs(2,i)=(nint(10.*tab77s(2,i)*adf(law)))/10.
          tabm(2,i)=(nint(10.*tab77m(2,i)*adf(law)))/10.
         tabsp(2,i)=(nint(10.*tb77sp(2,i)*adf(law)))/10.
10      continue
        if(law.ge.1983) then
          tabs(2,14)=5.6
          tabm(2,14)=5.6
          tabsp(2,14)=5.6
        endif
      endif
c


c     AGI
      mst=data(2)
      sep=data(3)
      elded = 0.
      if(mst.eq.1)mstat=1
      if(mst.eq.3.or.mst.eq.6)mstat=2
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)mstat=3
      agi = comnew(2)
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.ge.1981.and.law.le.1984) then
        elded=6000*data(9)
      else if(law.eq.1985.or.law.eq.1986) then
        if(mstat.eq.2)elded=tablk(eldp85,7,agi,data)*data(9)
        if(mstat.eq.1)elded=tablk(elds85,7,agi,data)*data(9)
        if(mstat.eq.3)elded=tablk(eldm85,7,agi,data)*data(9)
      else if(law.ge.1987) then
        nold=min(data(10)+data(9),data(7))
        if(mstat.eq.2)elded=tablk(eldp87,9,agi,data)*nold
        if(mstat.eq.1)elded=tablk(elds87,9,agi,data)*nold
        if(mstat.eq.3)elded=tablk(eldm87,9,agi,data)*nold
      endif
      agi=agi-elded


c     Itemized Deductions
      xitded=comnew(24)


c     Standard Deduction
      if(law.le.1985) then
        stded=comnew(3)
      else if(law.ge.1986.and.law.le.1989) then
        stded=std86(mst)
      else if(law.eq.1990) then
        stded=std90(mst)
      else if(law.ge.1991) then
        stded=comnew(3)
      endif
      if(law.ge.1982.and.law.le.1985)stded=stded+comnew(81)


c     Exemptions
      exemp=xmp(law)*comnew(68)
      if(law.eq.1984.or.law.eq.1985.or.law.ge.1991)exemp=comnew(83)
      taxinc = max(0.,agi-xitded-stded-exemp)
      if(law.le.1986) then
        if(mstat.eq.1)call look(tabs,taxinc,19,n,statax,1.,0.,rt)
        if(mstat.eq.2)call look(tabsp,taxinc,19,n,statax,1.,0.,rt)
        if(mstat.eq.3)call look(tabm,taxinc,19,n,statax,1.,0.,rt)
      else if(law.ge.1987.and.law.le.1993) then
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)mstat=3
        if(mst.eq.4)mstat=2
        if(mst.eq.1)mstat=1
        if(mstat.eq.1)call look(tab87s,taxinc,7,n,statax,1.,0.,rt)
        if(mstat.eq.2)call look(tab87h,taxinc,7,n,statax,1.,0.,rt)
        if(mstat.eq.3) then
          taxy=taxinc*sep
          call look(tab87m,taxy,7,n,statax,1.,0.,rt)
          statax=statax/sep
        endif
      else if(law.ge.1994) then
        if(mst.eq.2.or.mst.eq.3.or.mst.eq.6)mstat=3
        if(mst.eq.4)mstat=2
        if(mst.eq.1)mstat=1
        if(mstat.eq.1)call look(tab94s,taxinc,7,n,statax,1.,0.,rt)
        if(mstat.eq.2)call look(tab94h,taxinc,7,n,statax,1.,0.,rt)
        if(mstat.eq.3) then
          taxy=taxinc*sep
          call look(tab94m,taxy,7,n,statax,1.,0.,rt)
          statax=statax/sep
        endif
      endif

c     Credits
c  all credits are refundable
      credit=0.
c low income credit
      ncred=min(data(7)+data(8)+data(9)+data(10),6.)
c     actually starts in 1984?
      if(law.ge.1985)ncred=min(ncred+data(9)+data(10),6.)
      ycred=0.
      if(law.le.1980) then
        do 15 i=1,19
          l77(1,i)=low77(0,i)
          l77(2,i)=low77(ncred,i)
15      continue
        ycred=tablk(l77,19,hy,data)
      else if(law.ge.1981) then
        do 25 i=1,21
          l81(1,i)=low81(0,i)
          l81(2,i)=low81(ncred,i)
25      continue
        ycred=tablk(l81,21,hy,data)
      endif
      if(law.ge.1990.and.agi.gt.10000.)ycred=0

c  low income food and medical crdt
      xtra=(food(law)*ncred) + min(amed(law)*ncred,.04*comnew(20))
      if((law.ge.1985.and.ycred.eq.0).or.law.ge.1990) xtra=0.
      if(law.ge.1990.and.agi.gt.16000.) xtra=0.
      credit=ycred+xtra

c child care credit
      child=0.
      exp=0.
      chcr=0.
      if(law.ge.1981.and.hy.lt.13936) then
        child=min(data(8),2.5)
        exp=min(comnew(76),480.*child)
        chcr=.4*exp
      endif
      if(law.ge.1990.and.agi.gt.15808.)chcr=0.
      credit=credit+chcr
c
c  property credit
c has this always just been for elderly?
      pcred=0.
      pmax=tablk(proptb,17,hy,data)
      if(law.ge.1981) pmax=pmax/2
      if(law.ge.1985) pmax=pmax/data(3)
      ptax=data(51)+.06*rent
      pcred=twn(ptax-pmax,0.,250.)
      if(data(9).eq.0.or.(law.ge.1990.and.agi.gt.16000.).or.
     & (law.ge.1990.and.data(9).eq.0.)) pcred=0.

      statax=statax-credit
c     changed 2/13/91 for new accounting of property tax credit
      statax=max(0.,statax-pcred)

c credit for state and local taxes not included
      return
      end


c   NEW YORK
c   state 33
c   Updated through 1994

      subroutine nytax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/rates/mrate
      real mrate
      dimension data(255),comnew(255)
      real famded, lowfam(2,9), hifam1(2,7), hifam2(2,9), famtab(2,4)
      real tab(2,15), tab86(2,13), tab87m(2,8), tab87s(2,8),tab87h(2,8)
      real tab88m(2,7), tab88s(2,7), tab88h(2,7), ptab85(2,8)
      real tab89m(2,5), tab89s(2,5), tab89h(2,5)
      real pmxt78(2,4), eldmax78(2,4), ptab78(2,4), eldtab78(2,4)
      real eldmax81(2,3), ptab81(2,4), eldtab81(2,5), ptab82(2,5)
      real max78(2,3),max80(2,4),max81(2,5),max85(2,6),max86(2,6)
      dimension stdr(1977:1994),stdm(1977:1994),stds(1977:1994)
      dimension stdh(1977:1994),stdmax(1977:1994),xded(7),xmp(1977:1994)
      dimension htab1(2,5),htabs(2,7),htabm(2,8),htabd(2,4)
      data lowfam/    31000.,    0., 32000.,  500., 33000., 1000.,
     & 34000., 1500., 35000., 2000., 36000., 2500., 37000.,    0.,
     & 38000.,  0.,  1.e20,  1.e20/
      data hifam1/    31000., 3000., 32000., 2500., 33000., 2000.,
     & 34000., 1500., 35000., 1000., 36000.,  500.,  1.e20,    0./
      data hifam2/    31000., 4000., 32000., 3500., 33000., 3000.,
     & 34000., 2500., 35000., 2000., 36000., 1500., 37000., 1000.,
     & 38000.,  500.,  1.e20,    0./
      data tab/      1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 13000.,  8., 15000.,  9., 17000., 10.,
     & 19000., 11., 21000., 12., 23000., 13., 25000.,  0., 30000.,  0.,
     &  1.e20,  0./
      data tab86/    1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 13500.,  8., 16000.,  9., 18500., 10.,
     & 21000., 11., 23500., 12., 26000., 13.,  1.e20, 13.5/
      data tab87m/   1700.,  2.,  5000.,  3.,  8300.,  4., 11700.,  5.,
     & 15000.,  6., 18300.,  7., 23300.,  8.,  1.e20,  8.5/
      data tab87s/   1000.,  2.,  3000.,  3.,  5000.,  4.,  7000.,  5.,
     &  9000.,  6., 11000.,  7., 14000.,  8.,  1.e20,  8.5/
      data tab87h/   1300.,  2.,  3400.,  3.,  5600.,  4.,  7800.,  5.,
     & 10100.,  6., 12400.,  7., 15400.,  8.,  1.e20,  8.5/
      data tab88m/   6000.,  3., 10200.,  4., 14600.,  5., 18800.,  6.,
     & 24800.,  7., 34000.,  8.,  1.e20,  8.375/
      data tab88s/   3000.,  3.,  5100.,  4.,  7300.,  5.,  9400.,  6.,
     & 12400.,  7., 17000.,  8.,  1.e20,  8.375/
      data tab88h/   3800.,  3.,  6000.,  4.,  8300.,  5., 10500.,  6.,
     & 13600.,  7., 18300.,  8.,  1.e20,  8.375/
      data tab89m/  11000.,  4., 16000.,  5., 22000.,  6., 26000.,  7.,
     & 1.e20,  7.875/
      data tab89s/   5500.,  4.,  8000.,  5., 11000.,  6., 13000.,  7.,
     & 1.e20,  7.875/
      data tab89h/   7500.,  4., 11000.,  5., 15000.,  6., 17000.,  7.,
     & 1.e20,  7.875/
      data famtab/   1000.,  2.,  3000.,  3.,  4000.,  4.,  1.e20,9999./
      data htab1/5000.,65., 6000.,50., 7000.,40.,25000.,35.,  1.e20,0./
      data htabs/5000.,75., 6000.,60., 7000.,50.,20000.,45., 25000.,40.,
     &          28000.,20., 1.e20,0./
      data htabm/5000.,75., 6000.,60., 7000.,50.,20000.,45., 25000.,40.,
     &          28000.,35.,32000.,15., 1.e20,0./
      data htabd/20000., 15., 25000., 10., 32000., 5., 1.e20, 0./
c     not 77
      data max78/ 21000.,  0., 23000.,   1.,  1.e20,  2./
      data max80/ 19000.,  0., 21000.,   1., 23000.,  2., 1.e20,   3./
      data max81/ 17000.,  0., 19000.,   1., 21000.,  2.,
     &            23000.,  3.,  1.e20,   4./
      data max85/ 15000,   0., 17000.,   .5, 19000., 1.5, 21000., 2.5,
     &            23000., 3.5,  1.e20, 4.25/
      data max86/ 16000.,  0., 18500.,   .5, 21000., 1.5, 23500., 2.5,
     &           26000., 3.5,  1.e20,  4./
      data xmp/2*650.,700.,2*750.,3*800.,2*850.,900.,7*1000./
      data stdr/.15,3*.16,4*.17,10*0./
      data stdm/1500.,3*1900.,4*2000.,2750.,3000.,5300.,8500.,6*9500./
      data stds/1000.,3*1400.,4*1500.,2500.,2600.,3600.,5000.,6*6000./
      data stdh/10*0., 4600., 6000., 6*7000./
      data stdmax/2000.,3*2400.,4*2500.,10*0./
      data pmxt78/  5400.,  20.,  7200., 15., 12000., 10.,  1.e20, 0./
      data eldmax78/7200., 200., 10000., 40., 12000., 15.,  1.e20, 0./
      data ptab78/  5400.,  .05, 10000., .06, 12000., .07,  1.e20,1.e20/
      data eldtab78/3600.,  .04,  5400., .05,  7200., .06,  1.e20,1.e20/
      data eldmax81/7200., 250., 13500.,100.,  1.e20,  0./
      data ptab81/  5400.,  .05, 10000., .06, 13500., .07,  1.e20,1.e20/
      data eldtab81/3600.,  .04,  5400., .05,  7200., .06,  13500,  .07,
     &              1.e20,1.e20/
      data ptab82/  3600.,  .04,  5400.,.045, 10000.,.055, 16000., .065,
     &            2*1.e20/
      data ptab85/  3000., .035,  5000., .04,  7000.,.045,  9000.,  .05,
     &             11000., .055,  14000.,.06, 18000.,.065,  1.e20,   0./
      data xded/ 100000., 200000., 100000.,150000., 200000., 100000.,
     & 150000./
c
c     The federal disability income exclusion figure in to the NY pnsion
c       exclusion, but it's not worth calculating since we have no
c       SOI variable post-84, when
      rt=0.
      rt2=0.
      famded = 0.
c     AGI
      agi=comnew(2)-data(22)
      if(law.eq.1977)  agi=agi+(.2*max(0.,comnew(5)))
      if(law.ge.1978.and.law.le.1982)agi=agi+(.1*max(0.,comnew(5)))
c  should be the combination of pnsion, disab excl, but can't
c  calculate accurately at this point
c     if(law.ge.1982.or.law.eq.1983) then
        agi=agi - min(data(20)+data(72),data(9)*20000.)
c     else if(law.ge.1984) then
c       agi=agi - min(data(20)+data(72),(data(9)*20000.)-disx)
c     endif
      if(law.ge.1984)agi=agi-comnew(79)


c     Standard Deduction
      mst=data(2)
      if(law.le.1984) then
        if(mst.eq.1)stded=twn(stdr(law)*agi,stds(law),stdmax(law))
        if(mst.ne.1) then
          stded=twn(stdr(law)*agi,stdm(law),stdmax(law))
          stded=stded/data(3)
        endif
      else if(law.ge.1985) then
        if(mst.eq.1)stded=stds(law)
        if(mst.eq.4.or.mst.eq.7)stded=stdh(law)
        if(mst.ne.1.and.mst.ne.4.and.mst.ne.7)stded=stdm(law)/data(3)
c  dependent return
        if(data(103).ge.1987.and.law.ge.1987.and.data(4).eq.1)
     &   stded=2800.
      endif

c     Itemized Deductions
      xitded=(comnew(24)-data(50))*comnew(26)
c  reduced itemized deducs for high income taxpayers
      if(law.ge.1988) then
        if(agi.le.475000)xover=(twn(agi-xded(mst),0.,50000.))/50000.
        if(agi.gt.475000.and.agi.le.525000)xover=(agi-475000.)/50000.
        if(agi.gt.525000)xover=2.
        if(law.eq.1988)reduce=xover*.1
        if(law.eq.1989)reduce=xover*.25
        xitded=max(0.,xitded-(xitded*reduce))
      endif
      deduc=max(stded,xitded)
      if(law.le.1987)exemp=comnew(68)*xmp(law)
      if(law.ge.1988)exemp=data(8)*xmp(law)
c     Tax Calculation
      taxinc=max(0.,agi-deduc-exemp)
      taxy = taxinc
c  family adjustment; allows deduction of income taxed at usual rates,
c       taxing it at lower rates instead
      if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
c  based on combined income of seperate filers
        if(mst.eq.3.or.mst.eq.6)taxy=taxinc*2.
        if(law.eq.1985) then
          lowfam(2,7)=1.e20
          lowfam(2,8)=1.e20
          if(taxy.le.6000) then
            famded=max(0.,(.5*taxy)-tablk(lowfam,9,agi,data))
          else if(taxy.gt.6000.and.taxy.le.36000.) then
            famded=tablk(hifam1,7,agi,data)
          endif
        else if(law.eq.1986) then
          lowfam(2,7)=1000.
          lowfam(2,8)=500.
          if(taxy.le.8000) then
            famded=max(0.,(.5*taxy)-tablk(lowfam,9,agi,data))
          else if(taxy.gt.8000.and.taxy.le.38000.) then
            famded=tablk(hifam2,9,agi,data)
          endif
        endif
      endif
      if(famded.gt.4000)write(*,*)'ERROR IN NYTAX, FAMADJ.>4,000'
      taxinc=max(0.,taxinc-famded)
c  real property tax deduction
      realded=0.
      if(law.eq.1979.and.data(9).gt.0) then
        renttx=0.
        if(rent.le.300)renttx=.25*rent
        ptax=0.
c  estimated value of property tax to keep home w/in pr. value limit
        if(data(51).le.2000)ptax=data(51)
        ptax=max(renttx,ptax)
        if(hy.lt.5400)then
          realded=0.
        else if(hy.ge.5400.and.hy.lt.7200) then
          if(ptax.gt.(.06*hy))realded=450.
        else if(hy.ge.7200.and.hy.lt.10000) then
          if(ptax.gt.(.06*hy))realded=300.
        else if(hy.ge.10000.and.hy.lt.12000) then
          if(ptax.gt.(.07*hy))realded=250.
        else if(hy.ge.12000) then
          realded=0.
        endif
      endif
      taxinc2=taxinc-realded
c
c
      if(law.eq.1977) then
        tab(2,13)=14.
        tab(2,14)=15.
        tab(2,15)=15.
      else if(law.eq.1978) then
        tab(2,13)=14.
        tab(2,14)=14.
        tab(2,15)=15.
      else if(law.ge.1979.and.law.le.1984) then
        tab(2,13)=14.
        tab(2,14)=14.
        tab(2,15)=14.
      else if(law.eq.1985) then
        tab(2,13)=13.75
        tab(2,14)=13.75
        tab(2,15)=13.75
      endif
c     marital status for tax rates schedules
      if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6)mri=1.
      if(data(2).eq.4.or.data(2).eq.7)mri=2.
      if(data(2).eq.2.or.data(2).eq.5)mri=3.
      if(taxinc2.eq.taxinc)stax2=1.e20
      if(law.le.1985) then
        call look(tab,taxinc,15,n,statax,1.,0.,rt)
c CREDEQU NOT USED FOR ANYTHING??? MISTAKE?
c       credequ=famded*rt
        if(taxinc2.ne.taxinc)call look(tab,taxinc2,15,n,stax2,1.,0.,rt2)
      else if(law.eq.1986) then
        call look(tab86,taxinc,13,n,statax,1.,0.,rt)
      else if(law.eq.1987) then
        if(mri.eq.1)call look(tab87s,taxinc,8,n,statax,1.,0.,rt)
        if(mri.eq.2)call look(tab87h,taxinc,8,n,statax,1.,0.,rt)
        if(mri.eq.3)call look(tab87m,taxinc,8,n,statax,1.,0.,rt)
      else if(law.eq.1988) then
        if(mri.eq.1)call look(tab88s,taxinc,7,n,statax,1.,0.,rt)
        if(mri.eq.2)call look(tab88h,taxinc,7,n,statax,1.,0.,rt)
        if(mri.eq.3)call look(tab88m,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1989) then
        if(mri.eq.1)call look(tab89s,taxinc,5,n,statax,1.,0.,rt)
        if(mri.eq.2)call look(tab89h,taxinc,5,n,statax,1.,0.,rt)
        if(mri.eq.3)call look(tab89m,taxinc,5,n,statax,1.,0.,rt)
      endif
c     tax on shifted 'family adjustment' income
c     write(*,*) 'ny taxinc,statax,rt',taxinc,statax,rt
      famtax=0.
      if(famded.gt.0)call look(famtab,famded,4,n,famtax,1.,0.,frt)
c     maximum tax on personal service income
      psinc=max(data(94),data(11)+data(17)+data(20)+data(72)+
     &  .3*(data(75)+data(79)-data(80)),0.)
      psinc=max(0.,psinc-data(26)-comnew(12)-comnew(14))
      if(agi.ne.0)percen=psinc/agi
      if(agi.eq.0)percen=0.
      pstaxinc=percen*taxy
      pstaxinc=max(0.,pstaxinc-max(data(81),comnew(36)))
c     subtract the 'extra' tax on personal income over a certain level
      if(law.eq.1978.or.law.eq.1979) then
        call look(max78,pstaxinc,3,n,save,1.,0.,psrt)
      else if(law.eq.1980) then
        call look(max80,pstaxinc,4,n,save,1.,0.,psrt)
      else if(law.ge.1981.and.law.le.1984) then
        call look(max81,pstaxinc,5,n,save,1.,0.,psrt)
      else if(law.eq.1985) then
        call look(max85,pstaxinc,6,n,save,1.,0.,psrt)
      else if(law.eq.1986) then
        call look(max86,pstaxinc,5,n,save,1.,0.,psrt)
      else if(law.eq.1977.or.law.ge.1987) then
        save=0.
      endif
c     after 1986, the maximum tax on personl service income is replaced
c       with an extra tax on unearned income
      unearny=data(12)+data(14)+comnew(5)+data(82)
c     unearned income also includes certain lump sum distributions, but
c       can't measure
      sep=data(3)
      unytax = 0.
      if(law.eq.1987.or.law.eq.1988) then
        if(law.eq.1987)pcent=.03
        if(law.eq.1988)pcent=.02
        if(agi.gt.100000/sep.and.agi.le.200000/sep) then
          unytax=(max(0.,(comnew(2)-100000./sep))/(100000./sep))*
     &    pcent*unearny
        else if(agi.gt.200000) then
          unytax=pcent*unearny
        endif
      endif
c     alternative minimum tax
c need to find evidence for this
      xtinc=data(81)         +data(83)
     &  +data(87)+data(88)+data(89)
      ded=5000.
      if(data(2).eq.3..or.data(2).eq.6.) ded=2500.
c     write(*,*) 'ded before +statax', ded,statax
      ded=ded+statax
      xtinc=max(xtinc-ded,0.)
c     write(*,*) 'statax,ded', statax,ded
      statax=statax+(.06*xtinc)-save+famtax+unytax
c     write(*,*) 'statax after famtax,unytax',statax,xtinc,
c    & save,famtax,unytax
      if(mst.eq.1.and.agi.lt.2500)statax=0.
      if(mst.ne.1.and.agi.lt.5000/data(3))statax=0.
c     credits
c     child care is refundable in 1977 only
      chcr=.2*comnew(53)
      encred=0.
      if(law.eq.1984.or.law.eq.1985)encred=min(data(38),2750.)
c     household credit: not refundable
      hcred=0.
      if(mst.ne.3.and.mst.ne.6)hhy=hy
      if(mst.eq.3.or.mst.eq.6)hhy=hy*2.
      if(law.ge.1978.and.law.le.1985) then
        hcred=tablk(htab1,5,hhy,data)+xif(law.ge.1982,5.)
      else if(law.ge.1986) then
        if(mst.eq.1)hcred=tablk(htabs,7,hhy,data)
        if(mst.ne.1)hcred=tablk(htabm,8,hhy,data)+(comnew(68)*
     &   tablk(htabd,4,hhy,data))
      endif
c elderly have bigger deductions.
      if(law.le.1980) then
        ptax=(.25*rent)+(.5*data(51))
      else
        ptax=.25*rent+data(51)
      endif
      if(law.eq.1977) then
        pcred=0.
      else if(law.ge.1978.and.law.le.1980) then
        if(data(9).eq.0) then
          pmax=tablk(pmxt78,4,hy,data)
          pcred=twn(ptax-(hy*tablk(ptab78,4,hy,data)),0.,pmax)
        else if(data(9).gt.0) then
          pmax=tablk(eldmax78,4,hy,data)
          pcred=twn(ptax-(hy*tablk(eldtab78,4,hy,data)),0.,pmax)
        endif
      else if(law.eq.1981) then
        if(data(9).eq.0) then
          pmax=45.
          pcred=twn(ptax-(hy*tablk(ptab81,4,hy,data)),0.,pmax)
        else if(data(9).gt.0) then
          pmax=tablk(eldmax81,3,hy,data)
          pcred=twn(ptax-(hy*tablk(eldtab81,5,hy,data)),0.,pmax)
        endif
      else if(law.ge.1982.and.law.le.1984) then
        if(data(9).eq.0) then
          pmax=45.
        else if(data(9).gt.0) then
          if(hy.le.7200)pmax=250
          if(hy.gt.7200.and.hy.le.16000)pmax=100.
        endif
        pcred=twn(ptax-(hy*tablk(ptab82,5,hy,data)),0.,pmax)
      else if(law.ge.1985) then
        if(data(9).eq.0.) pmax=86.+disap(hy,0.,18000.)*289.
        if(data(9).gt.0.) pmax=41.+disap(hy,0.,18000.)*34.
        pcred=twn(ptax-max(0.,hy)*tablk(ptab85,4,hy,data),0.,pmax)
      endif
      if(rent.gt.300)pcred=0.
      credit=chcr+encred+hcred+xif(law.ge.1994,.075*comnew(59))
      statax=max(statax-credit,0.)
c     write(*,*) 'statax after credit',statax,credit
      stax2=max(stax2-credit,0.)
c     if(db.eq.1)write(*,*) 'stax2 after credit', stax2,credit
c     changed 2/13/91 for new accounting of property tax credit
      statax=max(0.,statax-pcred)
c     write(*,*) 'statax after pcred', statax,pcred
      statax=min(statax,stax2)
      if(statax.eq.stax2) rt=rt2
      return
      end


c  NORTH CAROLINA
c  State 34
c
c  Updated through 1993

      subroutine nctax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      real tab77(2,5), tabs89(2,2), tabh89(2,2), tabm89(2,2)
      real xemp(1990:1993)
      dimension xmp(1977:1993),xmp2(1977:1993),xmpc(1977:1993)
      real h,w,hcred,wcred,lcred
      data tab77 /2000.,3.,4000.,4.,6000.,5.,10000.,6.,1.e20,7. /
      data tabs89/12750., 6., 1.e20, 7./
      data tabh89/17000., 6., 1.e20, 7./
      data tabm89/21750., 6., 1.e20, 7./
      data xmp / 3*2000., 9*2100., 5*0. /
      data xmp2/ 3*1000., 9*1100., 5*0. /
      data xmpc/ 3*600.,700.,8*800., 5*0./
      data xemp/ 50., 150., 300., 350./

      rt=0.
c     AGI
      agi=comnew(2)
      if(law.le.1988)agi=agi+ data(62)
      if(law.ge.1984)agi=agi-comnew(79)
      if(law.le.1986) then
        agi=agi+max(0.,comnew(5)-comnew(6))+max(0.,data(12)-comnew(4))+
     &   (data(82)-comnew(78))
        if(law.ge.1983.and.law.le.1986)agi=agi+comnew(32)
      endif
      if(law.ge.1989) then
        agi=agi-data(22)
        agi=max(0.,agi-min(data(20)+data(72),0.,data(9)*2000.))
      endif
c need to check this see page 8 1991 form??????????
      if(law.ge.1991) then
        agi=agi-data(56)
      endif
c no carryover contributions allowed
      char=min((data(58)+data(59)),.15*max(0.,agi))

c     Itemized Deductions
c itemized deductions somewhat different from federal deductions
      if(law.le.1988) then
        propert=data(51)+data(53)+data(56)
        health=data(47)+data(48)+data(49)
        xitded=char+propert+data(57)+data(61)+
     &          data(62)+data(63)+max(health-.05*max(0.,agi),0.)
      else if(law.ge.1989) then
        xitded=max(0.,comnew(24)-data(50)-data(55))
      endif
      ch=0.
      if(data(8).eq.1.)ch=1
      if(data(8).ge.2)ch=2
      if(law.le.1978) then
        xitded=xitded+min(data(64),4800.)
      else if(law.eq.1979.or.law.eq.1980) then
        xitded=xitded+min(data(64),ch*2000.)
      endif
c

c     Standard Deduction
c tax (not agi) calculation changes dramatically in 1989
      if(law.ge.1989) then
        if(data(2).eq.1) then
          stded=3000.
        else if(data(2).eq.4.or.data(2).eq.7) then
          stded=4400.
        else
          stded=5000./data(3)
        endif
        xndx=data(9)+data(10)*sorm(int(data(2)),750.,600.)
        stded=stded+xndx
        deduc=max(stded,xitded)

c  no exemptions until 1990
         if(law.ge.1990) then
           exemp=comnew(68)*xemp(law)
           deduc=deduc+exemp
         endif

         taxinc=max(0.,agi-deduc)
         if(data(2).eq.2.or.data(2).eq.5) then
           call look(tabm89,taxinc,2,n,statax,1.,data(2),rt)
         else if(data(2).eq.4.or.data(2).eq.7) then
           call look(tabh89,taxinc,2,n,statax,1.,0.,rt)
         else if(data(2).eq.1.) then
           call look(tabs89,taxinc,2,n,statax,1.,0.,rt)
         else
           call look(tabm89,taxinc,2,n,statax,1.,-data(2),rt)
         endif
      endif
c before 1989, no joint filing allowed
c     must divide up income, deductions, etc
      if(law.le.1988.) then
        if(data(2).eq.2) then
c           calculate proportion of income for husbands and wives first
c           with the figures given for certain credits; if there is no
c           information in these, assign arbitrary fraction.
          if(data(85).gt.0.) then
            h=data(85)/(data(85)+data(86))
            w=data(86)/(data(85)+data(86))
          else if(data(85).eq.0) then
            x=1
            h=x/3
            w=(x*2)/3
          endif
          yh=h*max(0.,agi)
          yw=w*max(0.,agi)
c  interest exclusion
          if(law.ge.1980.and.law.le.1982) then
            yh=max(0.,yh-min(100.,data(14)*h))
            yw=max(0.,yw-min(100.,data(14)*w))
          endif
c  have to figure deductions and exemptions separately
          xh=h*xitded
          xw=w*xitded
          if(h.gt.w) then
            eh=xmp2(law)
            ew=xmp(law)
          else
            ew=xmp2(law)
            eh=xmp(law)
          endif
          if(data(9).gt.1) then
            oh=1.
            ow=1.
          else if(data(9).eq.1) then
            oh=1.
            ow=0.
          else
            oh=0.
            ow=0.
          endif
          if(data(10).gt.1) then
            bh=1.
            bw=1.
          else if(data(9).eq.1) then
            bh=1.
            bw=0.
          else
            bh=0.
            bw=0.
          endif
c  also divided dependent exemptions
          ch=nint(data(8)*h)
          cw=data(8)-ch
          eh=eh+((oh+bh)*xmp(law))+(ch*xmpc(law))
          ew=ew+((ow+bw)*xmp(law))+(cw*xmpc(law))
          if(law.le.1979) then
            sth=min(.1*yh,500.)
            stw=min(.1*yw,500.)
          else if(law.ge.1980.and.law.le.1988) then
            sth=min(.1*yh,550.)
            stw=min(.1*yw,550.)
          endif
c  husband and wife required to deduct the same way
          if((xh+xw).gt.(sth+stw))then
            dedh=xh
            dedw=xw
          else
            dedh=sth
            dedw=stw
          endif
          taxyh=max(0.,yh-dedh-eh)
          taxyw=max(0.,yw-dedw-ew)
          call look(tab77,taxyh,5,n,staxh,1.,0.,hrt)
          call look(tab77,taxyw,5,n,staxw,1.,0.,wrt)
        else if(data(2).ne.2) then
          if(law.ge.1980.and.law.le.1982) then
            agi=(max(0.,agi-min(100.,data(14))))
          endif
          if(law.le.1979) then
            stded=min(.1*max(0.,agi),500.)
          else if(law.ge.1980.and.law.le.1988) then
            stded=min(.1*max(0.,agi),550.)
          endif
          deduc=max(stded,xitded)
          if(data(2).eq.1) then
            exemp=xmp(law)+(data(9)+data(10))*xmp2(law)+
     &            (data(8)*xmpc(law))
          else if(data(2).ne.1.and.data(2).ne.2) then
            exemp=(data(9)+data(10))*xmp2(law)+(data(8)*xmpc(law))
     &               +xmp(law)
          endif
          taxinc=max(0.,agi-deduc-exemp)
          call look(tab77,taxinc,5,n,statax,1.,0.,rt)
        endif
      endif
      lcred=0.
      hcred=0.
      wcred=0.
c  first credit to be taken, low income credit
      if(law.eq.1986.or.law.eq.1987.or.law.eq.1988) then
        if(data(2).ne.2)then
          if(agi.le.5000)lcred=25.
          if(agi.le.10000.and.agi.gt.5000.)lcred=20.
          if(agi.le.15000.and.agi.gt.10000.)lcred=15.
          statax=max(statax-lcred,0.)
        else if(data(2).eq.2)then
          if(yh.le.5000)hcred=25.
          if(yh.le.10000.and.yh.gt.5000.)hcred=20.
          if(yh.le.15000.and.yh.gt.10000.)hcred=15.
          staxh=max(staxh-hcred,0.)
          if(yw.le.5000)wcred=25.
          if(yw.le.10000.and.yw.gt.5000.)wcred=20.
          if(yw.le.15000.and.yw.gt.10000.)wcred=15.
          staxw=max(staxw-wcred,0.)
        endif
      endif
c  child care credit
      chcr=0.
      if(law.ge.1981.and.law.le.1984) then
        chcr=.07*min(ch*2000.,data(64))
      else if(law.ge.1985.and.law.le.1989) then
        chcr=.07*min(ch*2200.,data(64))
      else if(law.ge.1990) then
        chcr=.07*min(ch*2400.,data(64))
      endif
      ecred=min(1000.,data(38))
      if(law.le.1988) then
        if(data(2).eq.2) then
          if(staxh.gt.staxw)staxh=max(staxh-chcr,0.)
          if(staxw.ge.staxh)staxw=max(staxw-chcr,0.)
          if(staxh.gt.staxw)staxh=max(staxh-ecred,0.)
          if(staxw.ge.staxh)staxw=max(staxw-ecred,0.)
          statax=staxh+staxw
          rt=(hrt+wrt)/2.
        else if(data(2).ne.2)then
          statax=max(0.,statax-chcr-ecred)
        endif
      endif
      if(law.ge.1989) then
        statax=max(0.,statax-ecred-chcr)
      endif
      return
      end


c  NORTH DAKOTA
c  State 35
c
c  Updated through 1993
c
      subroutine ndtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/taxpar/dum(3),zbrack(7)
      common/times/zitem,ptax,txrate,h
      dimension data(255),comnew(255)
      dimension tab77(2,7), tab79(2,6), tab83(2,8), tab87(2,8)
      dimension xmp(1977:1993), alt(1977:1993)
      real int
      data alt/4*0., 2*.075, 4*.105, 7*.14/
c looks like exemption discontinued in 1992?????????????????
      data xmp/4*750., 4*1000., 1040., 1080., 1900., 1950., 2000.,
     &  2050., 2150., 2*0./
      data tab77/ 1000., 1.  ,  3000.,  2.,  5000., 3.,
     &            6000., 3.  ,  7000.,  5.,  8000., 7.5,
     &            1.e20,10./
      data tab79/ 3000., 1.  ,  5000.,  2.,  8000., 3.,
     &           12000., 4.  , 30000.,  5.,  1.e20, 7.5/
      data tab83/ 3000., 2.  ,  5000.,  3.,  8000., 4.,
     &           15000., 5.  , 25000.,  6., 35000., 7.,
     &           50000., 8.  ,  1.e20,  9./
      data tab87/ 3000., 2.67,  5000.,  4.,  8000., 5.33,
     &           15000., 6.67, 25000.,  8., 35000., 9.33,
     &           50000.,10.67,  1.e20, 12./
      txp=data(7)

      rt=0.
c     AGI
      if(law.le.1980) then
        agi=comnew(2) + (comnew(7)/6.) - xif(law.eq.1980,data(22))
        xitded=comnew(24)
      else if(law.eq.1981.or.law.eq.1982) then
        jlaw=1980
        call nlaw(data,jlaw)
        agi=comnew(2)
        div=data(12)
        int=data(14)
c  interest exclusion is in addition to federal int/div excl
c          can't exclude the same interest twice
        if(law.eq.1981) then
          agi=agi+divexc(data,comnew,law)
          agi=agi-min(int,200*txp)
          int=max(0.,int-200*txp)
          agi=agi-min(int+div,200*txp)
        else if(law.eq.1982) then
          agi=agi-min(data(14),200.*data(7))
        endif
        agi=agi-data(22)
        xitded=comnew(24)
      else if(law.ge.1983) then
        agi=comnew(2)
        if(law.eq.1983)xitded=comnew(24)
        if(law.eq.1984) then
          jlaw=1983
          call nlaw(data,jlaw)
          agi=comnew(2)
          xitded=comnew(24)
        endif
        if(law.eq.1985.or.law.eq.1986) then
          jlaw=1984
          call nlaw(data,jlaw)
          agi=comnew(2)
          xitded=comnew(24)
          if(law.eq.1985)agi=agi-comnew(79)
        endif
        if(law.eq.1987.or.law.eq.1988) then
          jlaw=1986
          call nlaw(data,jlaw)
          agi=comnew(2)
          xitded=comnew(24)
        endif
        call nlaw(data,law)
        if(law.ge.1989) then
          agi=comnew(2)
          xitded=comnew(24)
        endif
        agi=agi-data(22)-min(data(14),300.*data(7))
      endif
      agi=agi+data(50)
      call nlaw(data,law)
      pcn=1.
      if(comnew(2).gt.0) pcn=twn(agi/comnew(2),0.,1.)
      fded=(max(0.,comnew(1)+data(34)-data(44))) * pcn



c     Itemized Deductions
      xitded=max(0.,xitded+data(47)+data(48)+data(49)-comnew(20))
      if(law.le.1980) then
        if(data(2).eq.1..or.data(2).eq.7..or.data(2).eq.4.) then
          stded=twn(.16*agi,1700.,2400.)
        else
          stded=twn(.16*agi,2100.,2800.)/data(3)
        endif
      else if(law.ge.1981) then
        stded=comnew(3)
      endif
c  must itemize if federal itemizer
      if(comnew(26).eq.1) then
        deduc=xitded+fded
      else if(comnew(26).eq.0) then
        deduc=max(stded,xitded)+fded
      endif


c     Exemptions
      exemp=comnew(68)*xmp(law)
c  supposed to be for joint filers too, but they will file
c     separately in this program
c     later revised to include joint
      if(data(2).ne.1.or.data(2).ne.3.or.data(2).ne.6)exemp=exemp+300.
c   after 1989 people are required to file in the same way in which
c       they file on their federal returns; can return deduc to joint
c       later replaced
      taxinc=max(0.,agi-deduc-exemp)
      if(law.eq.1977) then
        call look(tab77,taxinc,7,n,tax1,1.,0.,rt)
      else if(law.ge.1978.and.law.le.1982) then
        call look(tab79,taxinc,6,n,tax1,1.,0.,rt)
      else if(law.ge.1983.and.law.le.1986) then
        call look(tab83,taxinc,8,n,tax1,1.,0.,rt)
      else if(law.eq.1987.or.law.eq.1988) then
        call look(tab87,taxinc,8,n,tax1,1.,0.,rt)
      else if(law.ge.1989) then
        call look(tab87,taxinc,8,n,tax1,1.,0.,rt)
      endif
c     tax1=tax1+max(0.,.01*(data(17)-2000.))
      contcr=0.
c   credit is actually allowed only against educational contributions;
c   I am assuming rational citizens, if they choose to contribute,
c   they will see it is profitable to give to education.
      contcr=min(.5*(data(58)+data(59)+data(60)),.4*max(0.,agi))
      if(law.le.1980)contcr=min(contcr,100.)
      if(law.ge.1981)contcr=min(contcr,250.)
      tax1=max(0.,tax1-contcr-(data(38)/3.5))
      costcr=0.
      if(law.eq.1981.or.law.eq.1982) costcr=twn(tax1,0.,100.)
      tax1=max(0.,tax1-costcr)
      statax=tax1

c  alternate tax calculation
      fedtax=max(0.,comnew(1)+comnew(56)+comnew(57)-data(39)-data(43)-
     & data(44))
      tax2=alt(law)*fedtax
      rt2=alt(law)
      costcr=0.
      if(law.eq.1981.or.law.eq.1982) costcr=twn(tax2,0.,100.)
      tax2=tax2-costcr
      if(law.ge.1981) then
        statax=min(tax1,tax2)
        if(statax.eq.tax2) rt=rt2
      endif
      hy=0
      exemp=0
      return
      end


c  OHIO
c  State 36
c
c  Updated through 1994
c
      subroutine ohtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/z,p,txrate,h
      common/x/ct
      dimension data(255),comnew(255),tab(2,8),tab77(2,6)
      dimension tab83(8,8),sentab(2,6),tab93(2,9)
      data tab77 /5000., .5, 10000.,  1., 15000.,  2.,
     &  20000.,  2.5, 40000.,  3., 1.e20, 3.5/
c                       1982,    1983, 1984,  1985,  1986,  1987,  1988
      data tab83/5000.,  .625,  .9165,  .95,  .903,  .855,  .751,  .743,
     &          10000., 1.25,  1.833,  1.9,  1.805, 1.71,  1.502, 1.486,
     &          15000., 2.5,   3.666,  3.8,  3.61,  3.42,  3.004, 2.972,
     &          20000., 3.125, 4.5825, 4.75, 4.513, 4.275, 3.755, 3.715,
     &          40000., 3.75,  5.499,  5.7,  5.415, 5.13,  4.506, 4.457,
     &          80000., 4.375, 6.4155, 6.65, 6.318, 5.985, 5.257, 5.201,
     &         100000., 5.0,   7.332,  7.6,  7.22,  6.84,  6.008, 5.943,
     &           1.e20, 6.25,  9.165,  9.5,  9.025, 8.55,  6.9,   6.9/
      data tab/ 5000.,  0.,  10000., 0.,  15000., 0., 20000., 0.,
     &         40000.,  0.,  80000., 0., 100000., 0.,  1.e20, 0./
      data tab93/ 5000.,0.,10000.,0.,15000.,0.,20000.,0.,40000.,0.,
     &         80000.,0.,100000.,0.,200000.,0.,1.e20, 7.5/
      data sentab/500., 0., 1500., 25., 3000., 50., 5000., 80.,
     & 8000., 130., 1.e20, 200./


      rt=0.
c     AGI
c     state y tx refunds and disability are always subtracted from agi
      agi=comnew(2)-data(22)-comnew(82)
      if(law.le.1982.and.data(9).gt.0) then
        agi=agi-min(data(20)+data(72),4000.)
      endif
      if(law.ge.1980) agi = agi-xjobs(data,law)
      if(law.ge.1984) agi = agi-comnew(79)

c     Exemptions; no deductions
      exemp=650.*(data(7)+data(8))
      taxinc = max(0.,agi-exemp)
      regcred=0.
c     energy credit
      ecred=0.
      if(law.le.1985)ecred=min(1000.,data(38))


c     child care credit
      child=0.
      if(law.ge.1988) child=comnew(76)*.25
      if(law.ge.1989)then
        child=min(child,360.)
        if(agi.gt.30000.)child=0
      endif
      if(law.ge.1990.and.agi.ge.40000) child=0
      if(law.ge.1993)then
        if(agi.le.20000.) child=comnew(76)*.35
        if(agi.ge.20000.) child=comnew(76)*.25
      endif

c     retirement credits
      snrcr=0.
      retcr=0.
      if(data(9).gt.0.) then
        if(law.le.1982)snrcr=25.
        if(law.ge.1983) then
          snrcr=50.
          retcr=tablk(sentab,6,data(20)+data(72),data)
          if(law.ge.1990) retcr=min(200.,retcr)
        endif
      endif

      regcred=ecred+child+snrcr+retcr
      if(law.ge.1982) then
        do 20 i=1,8
          if(law.eq.1982)tab(2,i)=tab83(2,i)
          if(law.eq.1983)tab(2,i)=tab83(3,i)
          if(law.eq.1984)tab(2,i)=tab83(4,i)
          if(law.eq.1985)tab(2,i)=tab83(5,i)
          if(law.eq.1986)tab(2,i)=tab83(6,i)
          if(law.eq.1987)tab(2,i)=tab83(7,i)
          if(law.ge.1988.and.law.le.1992)tab(2,i)=tab83(8,i)
          if(law.ge.1993)tab93(2,i)=tab83(8,i)
20      continue

      endif


      dedy=0.
      dedtx=0.
      y=taxinc
      if(law.le.1981) then
        call look(tab77,taxinc,6,n,statax,1.,0.,rt)
        statax=statax-regcred
        call ohjoin(data,statax,comnew,law)
      else if(law.eq.1982) then
        call look(tab,taxinc,8,n,statax,1.,0.,rt)
        statax=statax-regcred
        call ohjoin(data,statax,comnew,law)
c          two extra deduction yield different results; must calculate
c           both ways
      else if(law.ge.1983.and.law.le.1988) then
c         method 1
        dedy=350*(data(7)+data(8))
        y=max(0.,y-dedy)
        call look(tab,y,8,n,stax1,1.,0.,rt)
        dedy=int(dedy*txrate)
        if(law.eq.1983)stax1=stax1-regcred
        if(law.ne.1983)stax1=max(0.,stax1-regcred)
c         this is calculated after credits are subtracted
        call ohjoin(data,stax1,comnew,law)
c         method 2
        dedtx=20.*(data(7)+data(8))
        call look(tab,taxinc,8,n,stax2,1.,0.,rt2)
        if(law.eq.1983)stax2=stax2-regcred-dedtx
        if(law.ne.1983)stax2=max(0.,stax2-regcred-dedtx)
        call ohjoin(data,stax2,comnew,law)
        statax=min(stax1,stax2)
        if(statax.eq.stax2) rt=rt2
      else if(law.ge.1989.and.law.le.1992) then
        call look(tab,taxinc,8,n,statax,1.,0.,rt)
        statax=statax-regcred
        call ohjoin(data,statax,comnew,law)
      else if(law.ge.1993) then
        call look(tab93,taxinc,9,n,statax,1.,0.,rt)
        statax=statax-regcred
        call ohjoin(data,statax,comnew,law)
      endif
c      if(ct.eq.1.and.law.ge.1983) then
c        write(*,5)dedy,dedtx
c5       format(' value of income deduction, in credit terms:',f8.0,
c     &   'value of credit:',f8.0)
c      endif
c      if(data(8).eq.2) then
c      write(*,*)'d2,agi,taxinc,xmps:y ded,tax cr;stax1,stax2,statax,rt'
c      write(*,3)data(2),agi,taxinc,dedy,dedtx,stax1,stax2,statax,txrate
c3     format(10f8.0)
c      endif
c1     format(1x,10f8.0)
      return
      end

c  OKLAHOMA
c  State 37
c
c  Status: Updated through 1994
c
      subroutine oktax94(data,comnew,statax,law)
      common/x/ct
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/times/z,p,txrate,h
      dimension data(255),comnew(255)
      real fedtax, five
      real tabs79(2,18),tabm79(2,18),tabs77(2,7),tabh77(2,7),tabm77(2,7)
      real tabss90(2,8),tabmm90(2,8)
      real ymax(1977:1994), tabs88(2,11), tabm88(2,11)
      real tabs90(2,11), tabm90(2,11)
      data tabs77/ 1000., .5, 2500., 1., 3750., 2., 5000., 3.,
     & 6250., 4.,  7500., 5., 1.e20, 6./
      data tabh77/ 1500., .5, 3750., 1., 5625., 2., 7500., 3.,
     & 9375., 4., 11250., 5., 1.e20, 6./
      data tabm77/ 2000., .5, 5000., 1., 7500., 2., 10000., 3.,
     & 12500., 4.,15000., 5., 1.e20, 6./
      data tabss90/ 1000., .5, 2500., 1., 3750., 2., 4900., 3.,
     & 6200., 4.,  7700., 5., 10000., 6., 1.e20, 7./
      data tabmm90/ 2000., .5, 5000., 1., 7500., 2., 9800., 3.,
     & 12200., 4.,15000., 5., 21000., 6., 1.e20, 6./
      data tabs79/  1000.,.5,2500.,1.,3750.,2.,  5000.,3.,
     &   6250.,4.,  7500.,5.,9250.,6.,11250.,7.,13250.,8.,
     &  15250.,9., 17500.,10.,21000.,11.,27000.,12.,
     &  33000.,13.,39000.,14.,43000.,15.,49000.,16.,
     &  1.e20,17./
      data tabm79/  2000.,  .5,  5000.,  1.,  7500.,  2.,  9000.,  3.,
     &  10500., 4.,12000.,  5., 13500.,  6., 15000.,  7., 17000.,  8.,
     &  23000., 9.,29000., 10., 38000., 11., 48000., 12., 58000., 10.,
     &  69000.,14.,81000., 15., 94000., 16.,  1.e20, 17./
      data tabs88/  1000.,  .5,  2500.,  1.,  3750.,  2.,  5000.,  3.,
     &  6250., 4.,  7500.,  5.,  9250.,  6., 11250.,  7., 13250.,  8.,
     & 15250., 9.,  1.e20, 10./
      data tabm88/  2000.,  .5,  5000.,  1.,  7500.,  2.,  9000.,  3.,
     & 10500., 4., 12000.,  5., 13500.,  6., 15000.,  7., 17000.,  8.,
     & 23000., 9.,  1.e20, 10./
      data tabs90/  1000.,  .5,  2500.,  1.,  3750.,  2.,  4900.,  3.,
     &  6100., 4.,  7500.,  5.,  9000.,  6., 10500.,  7., 12500.,  8.,
     & 16000., 9.,  1.e20, 10./
      data tabm90/  2000.,  .5,  5000.,  1.,  7500.,  2.,  8900.,  3.,
     & 10400., 4., 12000.,  5., 13250.,  6., 15000.,  7., 18000.,  8.,
     & 24000., 9.,  1.e20, 10./
      data ymax/3*6600., 4*7200., 5*8500., 6*10000./

      rt=0.
c     AGI
      agi=comnew(2)+divexc(data,comnew,law)
      if(law.le.1987) then
          agi=agi-twn(data(12)+data(14),0.,100*data(7))
        elseif(law.ge.1988) then
          agi=agi-twn(data(14),0.,100*data(7))
      endif
      if(law.ge.1978)agi=agi-min(100.*data(7),data(65))
      if(law.ge.1981.and.law.le.1986)agi=agi-comnew(81)
      if(law.ge.1985)agi=agi-comnew(79)


c     Exemptions
      if(law.le.1981) then
          exemp=(data(7)+data(8)+data(9)+data(10))*750.
       elseif(law.ge.1982.and.law.le.1986) then
          exemp=(data(7)+data(8)+data(9)+data(10))*1000.
       elseif(law.ge.1987) then
          exemp=(data(7)+data(8)+data(10))*1000.
          old=0.
          if(data(2).ne.1.and.data(2).ne.4.and.data(2).ne.7.and
     &      .hy.le.25000/data(3)) old=1.
          if(data(2).eq.1.and.hy.lt.15000.) old=1.
          if(data(2).eq.4.or.data(2).eq.7.and.hy.lt.19000.)old=1.
          exemp=exemp+(data(9)*old*1000.)
      endif


c     Deductions
      xitded=comnew(24)*comnew(26)
      stded=twn(.15*agi,(1000./data(3)),(2000/data(3)))
      deduc=max(xitded,stded)
      fedtax=0.
      if(law.le.1978) then
          five=max(0.,comnew(1)-500.)
          if(five.eq.0.)fedtax=max(0.,comnew(1))
          if(five.ne.0)fedtax=500. + (five*.05)
          fedtax=min(fedtax,1700.)
        elseif(law.ge.1979) then
          fedtax=max(0.,(comnew(1)-data(43)+data(34)))
      endif

      taxya=max(0.,agi-deduc-exemp)
      taxyb=max(0.,taxya-fedtax)
      if(law.le.1978) then
          if(data(2).eq.2.or.data(2).eq.5) then
              call look(tabm77,taxyb,7,n,statax,1.,0.,rt)
            elseif(data(2).eq.4.or.data(2).eq.7) then
              call look(tabh77,taxyb,7,n,statax,1.,0.,rt)
            else
              call look(tabs77,taxyb,7,n,statax,1.,0.,rt)
          endif
        elseif(law.ge.1979.and.law.le.1987) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabs77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabs79,taxyb,18,n,stax2,1.,0.,rt2)
            else
              call look(tabm77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabm79,taxyb,18,n,stax2,1.,0.,rt2)
          endif
          statax=min(stax1,stax2)
          if(statax.eq.stax2) rt=rt2
        elseif(law.ge.1988) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabs77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabs88,taxyb,11,n,stax2,1.,0.,rt2)
            else
              call look(tabm77,taxya,7,n,stax1,1.,0.,rt)
              call look(tabm88,taxyb,11,n,stax2,1.,0.,rt2)
          statax=min(stax1,stax2)
          if(statax.eq.stax2) rt=rt2
          endif
        elseif(law.ge.1990) then
          if(data(2).eq.1.or.data(2).eq.3.or.data(2).eq.6) then
              call look(tabss90,taxya,8,n,stax1,1.,0.,rt)
              call look(tabs90,taxyb,11,n,stax2,1.,0.,rt2)
            else
              call look(tabmm90,taxya,8,n,stax1,1.,0.,rt)
              call look(tabm90,taxyb,11,n,stax2,1.,0.,rt2)
          endif
          statax=min(stax1,stax2)
          if(statax.eq.stax2) then
              rt=rt2
              taxinc=taxyb
          else
              taxinc=taxya
          endif
      endif

c     Credits
      chcr=0.
      chcr=comnew(53)*.2
c what about solar energy credit?????? decreasing % over time
      ecred=data(38)
      pcred=0.
      if(hy.lt.ymax(law).and.data(9).gt.0) then
        pcred=max(0.,data(51)-(.01*hy))
        pcred=min(pcred,200.)
      endif
      credit=chcr+ecred
c sales tax credit for those who have agi<12000. 1990+

      statax=max(0.,statax-credit)
c     changed 2/13/91; new accounting for property tax credit
      statax=max(0.,statax-pcred)
c      if(ct.eq.1..and.agi.lt.50000) then
      return
      end


c  OREGON
c  State 38
c
c  Updated through 1994
c
c
c     compared to 1981 tax form 1 feb 82
c     min.tax not modelled. acir,ffgf claim indexing for 81 but not form
c     property tax refund not depend on y, like fl and nj. not modeled
c
      subroutine ortax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/temp/count
      dimension data(255),comnew(255), aif92(1991:1994)
      real tabm77(2,7), tabm82(2,7), tabm87(2,3), tabmin(2,5)
      real tabs77(2,7), tabs82(2,7), tabs87(2,3)
      dimension xmp(1977:1994),fed(1977:1994),xcred(1977:1994)
      dimension surtax(1977:1994),  stand(1:7), old(1:7)
      dimension unex(1:7), care(2,1:7)
      data aif92/ 1., 1.0525, 1.0845, 1.118/
      data tabm77/  1000.,  4.,   2000.,  5.,  4000.,  6.,
     & 6000.,  7.,  8000.,  8.,  10000.,  9.,  1.e20,  10./
      data tabs77/   500.,  4.,   1000.,  5.,  2000.,  6.,
     & 3000.,  7.,  4000.,  8.,   5000.,  9.,  1.e20,  10./
      data tabm82/  1000., 4.2,   2000., 5.3,  4000., 6.5,
     & 6000., 7.6,  8000., 8.7,  10000., 9.8,  1.e20,  10.8/
      data tabs82/   500., 4.2,   1000., 5.3,  2000., 6.5,
     & 3000., 7.6,  4000., 8.7,   5000., 9.8,  1.e20,  10.8/
      data tabm87/  4200.,  5.,  10300.,  7.,  1.e20,   9./
      data tabs87/  2000.,  5.,   5000.,  7.,  1.e20,   9./
      data tabmin/  5000.,  1.,   7000., 1.5,  9000.,   2.,
     & 12000., 2.5, 1.e20,  3./
      data xmp /2*750.,4*1000.,12*0./
      data fed /2*5000.,8*7000.,8*3000/
      data xcred/6*0.,4*85., 86., 89., 94., 98.,104.,109.,113.,116. /
      data surtax/8*1.,.923,1.,.834,1.,3*.902,3*1./
      data unex/20000., 25000., 3*20000., 0., 20000./
      data stand/1800., 3000., 1500., 2640., 3000., 1500., 2640./
      data old/ 1200., 2*1000., 1200., 2*1000., 1200./
      data care/ 5000., .3, 10000., .15, 15000., .08, 25000., .06,
     &  35000., .05, 45000., .04, 1.e20, 0./
c
c indexing never went into effect.
      rt=0.
      sing=0.
      sep=data(3)
      mstat=data(2)
      if(mstat.eq.1.or.mstat.eq.3.or.mstat.eq.6)sing=1.

c     AGI
      agi=comnew(2) - data(22)
      if(law.ge.1982.and.law.le.1986) then
        agi=agi+comnew(32)
        agi=agi-max(0.,min((comnew(4)+data(14)),100.*data(7)))
      endif
c     code follows different federal laws
      if(law.ge.1981.and.law.le.1984) then
        unx=unex(mstat)
        untax=min(.5*max(agi-unx,0.),data(82))
        agi=agi+comnew(78)-untax
      endif
      if(law.ge.1984) agi=agi-comnew(79)
      agi=max(agi,0.)

c     federal tax deduction
      fedtax=max(0.,comnew(1)-data(43)-data(44)-comnew(59))
      if(law.ge.1980)fedtax=fedtax+data(34)
      if(law.ge.1981)fedtax=fedtax+data(42)
      fedtax=twn(fedtax,0.,fed(law)/sep)


c     Standard Deduction
      if(law.le.1986) then
        stded=twn(.13*agi,(1050./sep),(1500./sep))
      else if(law.ge.1987) then
        stded=stand(mstat)
        stded=stded+((data(9)+data(10))*old(mstat))
        if(data(7).eq.0)stded=500
      endif
c State Tax Declaration Phaseout
      tx=data(50)+data(55)
      if(law.ge.1991) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*(data(50)+data(55))
          endif
        endif
      endif

c     Itemized Deductions
      xitded=comnew(24)-tx
      if(law.ge.1992.and.data(9).gt.0) then
        xitded=comnew(24)-comnew(20)+min(data(47)+data(48)+data(49),
     &   .075*comnew(2))
      endif
      deduc=max(stded,xitded)


c     Exemptions
      exemp=comnew(68)*xmp(law)
      taxinc=max(0.,agi-deduc-exemp-fedtax)
c     adjust for different size brackets
      if (law.le.1981) then
         if(sing.eq.0) call look(tabm77,taxinc,7,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs77,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1982.and.law.le.1986) then
         if(sing.eq.0) call look(tabm82,taxinc,7,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs82,taxinc,7,n,statax,1.,0.,rt)
      else if(law.ge.1987) then
         if(sing.eq.0) call look(tabm87,taxinc,3,n,statax,1.,0.,rt)
         if(sing.eq.1) call look(tabs87,taxinc,3,n,statax,1.,0.,rt)
      endif

c     Alternative Minimum Tax
      altax=0.
      if(law.le.1986) then
        prefs=comnew(36)
        if(data(3).eq.1.or.mstat.eq.3.or.mstat.eq.6) prefs=prefs*2
        qual=0.
        if(prefs.gt.10000) qual=1.
        if(agi.gt.20000.and.prefs.gt.3000)qual=1.
        if(qual.eq.1.)call look(tabmin,prefs,5,n,altax,1.,0.,art)
      endif
      statax=statax+altax
      statax=max(0.,statax)
c Retirement income credit
      txp=data(7)
      rcred=0.
      if(law.ge.1991.and.data(9).gt.0) then
        if(agi.le.(22500.*txp)) then
          rcred=.09*(min(data(20)+data(72),max(0.,max((7500.*txp)-
     &     comnew(84),0.)-max(agi-(15000.*txp),0.))))
        endif
        if(law.eq.1994.and.comnew(84).gt.(7500.*txp))rcred=0.
      endif
      if(law.le.1978) then
        ecred=.15*comnew(32)
        chcr=.4*comnew(53)
      else if(law.ge.1979.and.law.le.1987) then
        taxmax=max(0.,(comnew(1)-comnew(58)))
        ecred=min(.15*taxmax,.15*comnew(32))
        chcr=min(.4*taxmax,.4*comnew(53))
      else if(law.eq.1987.or.law.eq.1988) then
        ecred=.4*comnew(32)
        chcr=.4*comnew(53)
      else if(law.ge.1989) then
        ecred=.4*comnew(32)
        y=max(0.,comnew(29))
        chcr=tablk(care,7,y,data)*data(64)
      endif
c     law covers 1977-1989, variables do not
      polit=0.
      if(law.ge.1978.and.law.le.1986) then
        polit=min(.5*comnew(25),25.*data(7))
      else if(law.ge.1987) then
        polit=min(comnew(25),50.*data(7))
      endif
      altcr=min(data(38),1000.)
      gcred=xcred(law)*comnew(68)
      credit=twn((polit+ecred+chcr+altcr+gcred+rcred),0.,statax)
      statax=statax-credit
      if(statax.gt.0)statax=statax*surtax(law)
c     changed 2/13/91 as part of accounting for property tax
      return
      end
c   PENNSYLVANIA
c   State 39

c   Updated through 1994 (modifications 03/23/99)
c
      subroutine patax94a(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension rate(1977:1994)
      data rate/.02,5*.022,.0245,.024,.0235,.0216,4*.021,.026,.0295,
     &          2*.028/

      rt=rate(law)
c     AGI
c     no capital losses allowed
      agi=data(11)+data(12)+data(14)+data(17)+max(0.,data(18))+
     & max(0.,data(19))+max(0.,comnew(5))+comnew(8)+data(21)+data(24)
c     law allows deduction of emp bus exp for all years; TAXSIM
c       variable does not begin until 1979
      if(law.ge.1979)agi=agi-data(27)
      if(law.ge.1982)agi=agi-data(26)
      taxinc=max(0.,agi)
      eligy=taxinc+data(23)


c     Can't determine if there are two earners in the family; count
c     the spouse as a dependent, figuring if he/she weren't, the couple
c     would still derive financial benefit by filing separately.
      excl=0.
      txp=data(7)-1.
      dep1=0.
      dep2=0.
      if(txp.eq.0.)then
        if(data(8).eq.1) then
          dep1=1.
          dep2=0.
        else if(data(8).ge.2) then
          dep1=1.
          dep2=data(8)-1.
        endif
      else if(txp.gt.0) then
        dep1=1.
        dep2=data(8)
      endif


c     Determine if filer is independent
      if(txp.ge.0.) then
        if(law.le.1986) then
          allow=3000.+(dep1*1200.)+(dep2*750.)
        else if(law.eq.1987) then
          allow=4500.+(dep1*1500.)+(dep2*1000.)
        else if(law.ge.1988) then
          allow=6300.+(dep1*1500.)+(dep2*1000.)
        endif
        remain= max(0.,eligy-allow)
        pincl = twn(remain/900.,0.,1.)
      endif
      statax=rate(law)*max(0.,agi*pincl)
      return
      end


c   PENNSYLVANIA    /old version. excl is wrong for remain ]0,900]/
c   State 39

c   Updated through 1994
c
      subroutine patax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension rate(1977:1994)
      data rate/.02,5*.022,.0245,.024,.0235,.0216,4*.021,.026,.0295,
     &          2*.028/

      rt=rate(law)
c     AGI
c     no capital losses allowed
      agi=data(11)+data(12)+data(14)+data(17)+max(0.,data(18))+
     & max(0.,data(19))+max(0.,comnew(5))+comnew(8)+data(21)+data(24)
c     law allows deduction of emp bus exp for all years; TAXSIM
c       variable does not begin until 1979
      if(law.ge.1979)agi=agi-data(27)
      if(law.ge.1982)agi=agi-data(26)
      taxinc=max(0.,agi)
      eligy=taxinc+data(23)


c     Can't determine if there are two earners in the family; count
c     the spouse as a dependent, figuring if he/she weren't, the couple
c     would still derive financial benefit by filing separately.
      excl=0.
      txp=data(7)-1.
      dep1=0.
      dep2=0.
      if(txp.eq.0.)then
        if(data(8).eq.1) then
          dep1=1.
          dep2=0.
        else if(data(8).ge.2) then
          dep1=1.
          dep2=data(8)-1.
        endif
      else if(txp.gt.0) then
        dep1=1.
        dep2=data(8)
      endif


c     Determine if filer is independent
      if(txp.ge.0.) then
        if(law.le.1986) then
          allow=3000.+(dep1*1200.)+(dep2*750.)
        else if(law.eq.1987) then
          allow=4500.+(dep1*1500.)+(dep2*1000.)
        else if(law.ge.1988) then
          allow=6300.+(dep1*1500.)+(dep2*1000.)
        endif
        remain=max(0.,eligy-allow)
        if(remain.eq.0.) then
          excl=1.
        else if(remain.gt.0..and.remain.le.900.) then
          excl=1-(aint((remain/1000)+.049))
        else if(remain.gt.900.) then
          excl=0.
        endif
      endif
c      write(*,*)'agi,allow,remain,excl,txp,dep1,dep2'
c      write(*,*)agi,allow,remain,excl,txp,dep1,dep2
      statax=rate(law)*max(0.,(agi-(excl*agi)))
      return
      end


c   RHODE ISLAND
c   State 40
c
c   Updated through 1994
c   no changes yet I am not sure this was calc correctly to begin with??
c   tax table changes in 1992
c
      subroutine ritax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),rate(1977:1994)
      dimension tabs77(2,6),tabm77(2,5),tabs84(2,6),tabm84(2,5)
      data rate/4*.19,.1924,.219,.2675,.255,.2315,.2221,.2346,4*.2296,
     & 3*.275/
      data tabs77/  1000., .03,  1500., .04,  2000., .05,
     & 2500., .06,  8000., .07, 1.e20, 100./
      data tabm77/  1500., .03,  2000., .04,  2500., .05,
     &  8000., .06, 1.e20, 100./
      data tabs84/  1200., .03,  2000., .04,  2500., .05,  3000., .06,
     & 11000., .07, 1.e20, 100./
      data tabm84/  2000., .03,  2500., .04,  3000., .05,  12500., .06,
     & 1.e20, 100./

      rt=rate(law)*comnew(66)
      agi=comnew(2)
      fedtax=max(0.,comnew(1)-data(43))
      statax=rate(law) * fedtax
      crinv=.5*data(33)
      ecred=twn(.5*data(38),0.,1000.)
      pcred=0.
      ptax=0.
      frac=0.

c property tax
      if(data(9).ge.1.) then
        ptax=data(51)+rent*.2
        if(law.le.1983) then
          if(data(7).ge.2..or. data(8).ge.1.) frac=tablk(tabm77,5,hy,
     &     data)
          if(data(7).eq.1..and.data(8).eq.0.) frac=tablk(tabs77,6,hy,
     &     data)
          if(law.le.1978)pcred=twn(ptax-frac*hy,0.,150.)
          if(law.ge.1979)pcred=twn(ptax-frac*hy,0.,175.)
        else if(law.ge.1984) then
          if(data(7).gt.1..or. data(8).ge.1.) frac=tablk(tabm84,5,hy,
     &     data)
          if(data(7).eq.1..and.data(8).eq.0.) frac=tablk(tabs84,6,hy,
     &     data)
          pcred=twn(ptax-frac*hy,0.,200.)
        endif
      endif
      if(statax.ge.100)statax=twn(statax-crinv,100.,statax)
      statax=max(0.,statax-ecred)

c refunds allowed
c     changed 2/13/91; property tax accounting
      statax=max(0.,statax-pcred)
      return
      end


c   SOUTH CAROLINA
c   State 41

c   Updated through 1994

c  need to find label for retirement income
c  update to fed tax law in 1990
c
      subroutine sctax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255),aif92(1992:1994)
      dimension tab(2,6),tab85s(2,7),tab85j(2,7),tab85m(2,7)
      dimension tab86s(2,7),tab86j(2,7),tab86m(2,7),tab87(2,5)
      dimension aif(1977:1994), gas(1977:1994)
      dimension pnsion(1977:1994),char(1977:1994)
      data aif92/1., 1.0845, 1.118/
      data tab/     2000., 2.,  4000., 3.,  6000.,4.,
     &  8000., 5., 10000., 6.,  1.e20, 7./
      data tab85s/  2390., 0.,  4410., 2.,  6430., 3.,  8450., 4.,
     & 10470., 5., 12490., 6.,  1.e20, 7./
      data tab86s/  2550., 0.,  4500., 2.,  6500., 3.,  8500., 4.,
     & 10500., 5., 12600., 6.,  1.e20, 7./
      data tab85j/  3540., 0.,  5560., 2.,  7580., 3.,  9600., 4.,
     & 11620., 5., 13840., 6.,  1.e20, 7./
      data tab86j/  3650., 0.,  5800., 2.,  7700., 3.,  9700., 4.,
     & 11700., 5., 14000., 6.,  1.e20, 7./
      data tab85m/  1770., 0.,  3790., 2.,  5810., 3.,  7830., 4.,
     &  9850., 5., 11870., 6.,  1.e20, 7./
      data tab86m/  1850., 0.,  3900., 2.,  5800., 3.,  7900., 4.,
     &  9800., 5., 12000., 6.,  1.e20, 7./
      data tab87/   4000., 3.,  6000., 4.,  8000., 5., 10000., 6.,
     &  1.e20, 7./
      data pnsion/6*0., 2*1200., 2100., 9*3000./
      data char/6*.3,.2,.1,10*100./
      data aif/7*1.,1.009,4*1.,6*1.005/
      data gas/3*78,91,101,13*0./
c
c brackets, deductions and exemptions are indexed.
c
      sep=data(3)
      rt=0.
c     AGI
      if(law.le.1984) then
        agi=comnew(2)+divexc(data,comnew,law)+max(0.,data(82)-
     &    comnew(78))
        call sccg(cg,data)
        agi=agi-comnew(6)+cg
        if(law.ge.1980)agi=agi-twn(data(38)*1.4,0.,1000.)
        if(law.eq.1982) then
          agi=agi+iraless(data,comnew,1980)+keoless(data,comnew,1980)
        endif
        if(law.ge.1982)agi=agi-twn(data(12)+data(14),0.,200.*data(7))
      else if(law.ge.1985) then
        agi=comnew(29)
        agi=agi-xjobs(data,law)
      endif
      agi=agi-data(22)
      if(law.ge.1979)agi=agi-disab(data,comnew,law)
      if(law.ge.1983)agi=agi-twn(data(20)+data(72),0.,pnsion(law)
     & *data(7))
      if(law.ge.1984) agi=agi-comnew(79)
      if(law.le.1983.and.data(9).gt.0) then
        if(data(8).eq.0.and.agi.le.2800) return
        if(data(8).gt.0.and.agi.le.4000) return
      endif
      if(law.le.1984) then
        ag=max(0.,agi)
        stded=min(.1*ag*aif(law),aif(law)*500.*data(7))
        xitded=comnew(24)-comnew(20)-data(50)
        jlaw=1980
        call nlaw(data,jlaw)
        fedtax=comnew(1)
        call nlaw(data,law)
        xitded=xitded-data(60)+twn(fedtax,0.,500.*data(7))
c       assume 10,000 miles driven per taxpayer
        xitded=xitded + (gas(law)*data(7))
        ed=data(47)+data(48)+data(49)
        if(law.le.1982)xitded=xitded+max(0.,ed-ag*.05)
        if(law.ge.1983)xitded=xitded+max(0.,ed-ag*.03)
        contrib=data(58)+data(59)
        clim=char(law)*ag
        if(contrib.gt.clim)xitded=xitded-(contrib-clim)
c       no exclusion from casualty loss
        if(data(61).gt.0)xitded=xitded+100.
        if(law.ge.1982)xitded=xitded+max(0.,(data(61)-ag*.1))-data(61)
        chcr=min(data(64),((min(data(8),3.)*1200.)+1200.))
        chcr=max(chcr-max(0.,.5*(agi-18000.)),0.)
        xitded=xitded+chcr
        deduc=max(stded,xitded)


c       Exemptions
        exemp =  comnew(68)*aif(law)*800.
        if(data(2).eq.4.or.data(2).eq.7)exemp=exemp+aif(law)*800.
        if(data(2).eq.5.and.data(8).gt.0)exemp=exemp+aif(law)*800.
        taxinc = max(0.,agi - deduc - exemp)
        call look(tab,taxinc,6,n,statax,aif(law),0.,rt)
        foodcr=0.
        if(law.eq.1984)foodcr=(data(8)+data(7))*12.5
        statax=statax-foodcr
      else if(law.ge.1985) then
c       State Tax Declaration Phaseout
        tx=data(50)
        if(law.ge.1992) then
          xline4=max(0.,data(49)-.075*comnew(2))
          xline8=data(50)+data(51)+data(46)
          xline11=data(53)
          xline12=data(56)+data(53)+data(57)
          xline16=data(58)+data(59)+data(60)
          xline17=data(61)
          xline18=data(26)
          xline24=max(data(27)+data(63)-.02*comnew(2),0.)
          xline25=data(66)
          xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &     xline25
          xdiff=xtot-xline4-xline11-xline17
          if(xdiff.gt.0.) then
            xdiff2=comnew(2)-(100000*aif92(law)/sep)
            if(xdiff2.gt.0.) then
              xconst=min(.8*xdiff,.03*xdiff2)
              xline26=xtot-xconst
              xprop=(xdiff-(xtot-xline26))/xdiff
              tx=xprop*data(50)
            endif
          endif
        endif
        taxinc=max(0.,agi-tx)
        mst=data(2)
        if(mst.eq.1.) then
          if(law.eq.1985)call look(tab85s,taxinc,7,n,statax,1.,0.,rt)
          if(law.eq.1986)call look(tab86s,taxinc,7,n,statax,1.,0.,rt)
          if(law.ge.1987)call look(tab87,taxinc,5,n,statax,
     &           aif(law),0.,rt)
        else if(mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then
          if(law.eq.1985)call look(tab85j,taxinc,7,n,statax,1.,0.,rt)
          if(law.eq.1986)call look(tab86j,taxinc,7,n,statax,1.,0.,rt)
          if(law.ge.1987)call look(tab87,taxinc,5,n,statax,
     &          aif(law),0.,rt)
        else if(mst.eq.3..or.mst.eq.6.) then
          if(law.eq.1985)call look(tab85m,taxinc,7,n,statax,1.,0.,rt)
          if(law.eq.1986)call look(tab86m,taxinc,7,n,statax,1.,0.,rt)
          if(law.ge.1987)call look(tab87,taxinc,5,n,statax,
     &         aif(law),0.,rt)
        endif
        chcr=.07*comnew(53)
        eldcred=.2*data(32)
        ecred=data(38)*1.4
        twocrd=0.
        if(law.ge.1987) then
          earnles=min(data(85),data(86))
          if(data(2).eq.2)twocrd=twn(earnles*.007,0.,210.)
        endif
        credit=chcr+ecred+twocrd+eldcred
        statax=max(0.,statax-credit)
      endif
c   other credits from 1954 fed law not included
      return
      end
c
c     no carryovers are allowed; I didn't include the carryover here
c      because people who had filed sc returns the previous year
c      would not have a carryover this year


c   TENNESSEE
c   State 43
c
c   Updated through 1994

c  we assume all dividends from out of state.
c
      subroutine tntax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)

c This line is in here to avoid unused variable error
      if(comnew(2).eq.-65435.876)write(*,*) 'unused var'

c     Calculating Taxinc
      if(law.le.1985) then
          taxinc=data(12)+data(14)
          statax=.06*taxinc
          if(data(2).ne.2.and.data(9).gt.0.and.hy.le.6000)statax=0.
          if(data(2).eq.2.and.data(9).gt.0.and.hy.le.10000)statax=0.
          if(data(10).gt.0)statax=0.
          if(taxinc.le.(25*data(7)))statax=0.
      else if(law.ge.1986) then
          taxinc=max(0.,data(12)+data(14)-(1250*data(7)))
          if(data(2).eq.2.and.data(10).eq.1)taxinc=taxinc*.5
          statax=taxinc*.06
          if(data(2).ne.2.and.data(9).gt.0.and.hy.lt.9000)statax=0.
          if(data(2).eq.2.and.data(9).gt.0.and.hy.lt.15000)statax=0.
          if(data(10).gt.0.)then
            if(data(2).ne.2) statax=0.
            if(data(2).eq.2.and.data(10).eq.2)statax=0.
          endif
      endif
      rt=.06
      return
      end



c   UTAH
c   State 45
c   Updated through 1994

      subroutine uttax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      real aif92(1991:1994)
      dimension tabs(2,7),tabm(2,6),tab82(2,6),tab88(2,6),tabm88(2,6)
      dimension pnsion(1977:1994,2),percen(1977:1994)
      data aif92/1., 1.05, 1.0845, 1.1185/
      data tabs /     750.,  2.25,  1500.,  3.25,  2250., 4.25,
     & 3000., 5.25,  3750.,  6.25,  4500.,  7.25,  1.e20, 7.75 /
      data tab82/    750.,  2.75,  1500.,  3.75,  2250., 4.75,
     & 3000., 5.75,  3750.,  6.75,  1.e20,  7.75/
      data tabm/    1500.,  2.75,  3000.,  3.75,  4500., 4.75,
     & 6000., 5.75,  7500.,  6.75,  1.e20,  7.75/
      data tab88/    750., 2.55, 1500., 3.5, 2250., 4.4, 3000., 5.35,
     & 3750., 6.25, 1.e20, 7.2/
      data tabm88/  1500.,2.55,3000.,3.5,4500., 4.4, 6000., 5.35,
     & 7500., 6.25, 1.e20, 7.2/
      data pnsion/10*4800.,2500.,7*4800.,  10*6000.,3600.,6000.,6*7500./
      data percen/10*1., 0., .33, 6*.5/

      rt=0.
c
c Algorithm mirors structure on actual tax form
c
      agi=comnew(2)

c
c Deductions
c
      xitded=comnew(24)*comnew(26)
      if(law.le.1986) then
        stded=twn(.15*agi,1300./data(3),2000./data(3))*
     &   (xif(law.gt.1980,-comnew(26)) + 1.)
      else if(comnew(26).eq.1) then
        stded=0
      else
        stded=comnew(3)
      endif
      deduc=max(xitded,stded)
c
c Exemptions
c
      sep=data(3)
      if(law.lt.1987) then
        exemp = 750*comnew(68)
      else if(law.ge.1987) then
        exemp = comnew(83)*.75
      endif
      fedtax=max(0.,comnew(70)+data(42)+data(39)+comnew(28)-comnew(53)-
     & comnew(54))*percen(law)
      stateref=data(22)
c
c Retirement income deduction
c
      ssagi=xif(law.ge.1984,data(92))
      divrent=xif(law.lt.1988,data(12)+data(14)+data(73))
      if(law.ge.1988) then
        phase=max(0.,.5*(xif(data(2).eq.1.or.data(2).eq.5,agi-25000) +
     &   xif((data(2).ne.1).and.(data(2).ne.5),agi-(32000/data(3)))))
      else
        phase=0
      endif
      retinc = data(20)+data(72)+ssagi-phase+divrent*min(1.,data(9))
      if(data(9).eq.0) then
        retded=twn(retinc,0.,data(7)*pnsion(law,1))
      else if(data(9).eq.1) then
        retded=twn(retinc,0.,pnsion(law,2)+(data(7)-1)*pnsion(law,1))
      else
        retded=twn(retinc,0.,data(7)*pnsion(law,2))
      endif
c State Tax Declaration Phaseout
      tx=data(50)
      if(law.ge.1993) then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*data(50)
          endif
        endif
      endif

      taxinc=max(0.,agi-retded-stateref-fedtax-exemp-deduc+tx)
      if(data(2).eq.2.or.data(2).eq.4.or.data(2).eq.7.or.data(2).eq.5)
     & then
        if(law.lt.1988) then
          call look(tabm,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tabm88,taxinc,6,n,statax,1.,0.,rt)
        endif
      else
        if(law.lt.1982) then
          call look(tabs,taxinc,7,n,statax,1.,0.,rt)
        else if(law.lt.1988) then
          call look(tab82,taxinc,6,n,statax,1.,0.,rt)
        else
          call look(tab88,taxinc,6,n,statax,1.,0.,rt)
        endif
      endif
      encr=0.
      if(law.ge.1980.and.law.le.1985) then
        encr=twn(data(38)*.6,0.,1000.)
      else if(law.ge.1986) then
        encr=twn(data(38)*1.4,0.,1500.)
      endif
      statax=statax-encr
      xcred=0.
      if(law.eq.1988.and.statax.le.80)xcred=twn(.125*statax,0.,10.)
      statax=statax-xcred
      credit=encr+xcred
      return
      end


c  VERMONT
c  State 46
c  Updated through 1994
c
c     sales and use tax credit not implemented
c
      subroutine vttax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
      real lowcr,yl(1977:1994)
      dimension tab77(2,7),rate(1977:1994),ntab(1977:1994),tab85(2,9)
      dimension tab87(2,4), tab86(2,5), phone(1977:1994), sur(2,3)
      data tab77 / 4000., .04, 8000., .045, 12000., .05, 16000.,
     &    .055, 20000., .06,25000., .07, 1.e20,0./
      data tab85/ 4000., .035, 8000., .04, 12000., .045, 16000.,
     & .05, 20000., .055, 24000., .06, 28000., .065, 32000., .07,
     & 1.e20, 0./
      data tab86/ 4000., .035, 8000., .04, 12000., .045, 32000., .05,
     & 1.e20, 0./
      data tab87/ 4000., .035, 8000., .04, 12000., .045, 1.e20, .05/
      data rate/2*.25,3*.23,.24,2*.26,2*.265,.258,.23,2*.25,3*.28,.25/
      data ntab/6*6, 2*7, 9, 5, 8*4/
      data phone/9*0., 72., 2*86.4,6*108./
      data sur/3400.,0.,13100,3.0, 1.e20,6.0/
      data yl/ 9*0, 4*13000.,14735.,2*15096.,16500.,17200./

      rt=rate(law)*comnew(66)
      taxinc=max(0.,comnew(1)+data(36)+data(37)+data(35)+data(38))
      statax=taxinc*rate(law)
c Does this look right???????????????
      if(law.ge.1991.and.law.le.1994)then
        call look(sur,comnew(1),3,n,stax,1.,0.,surrt)
        statax=statax+stax
        rt=rt+surrt
      endif
c     non refundable credits
      lowcr=0.
      qualify=0.
      if(law.eq.1977.and.data(9).gt.0.and.hy.lt.6000.)qualify=1.
      if(law.ge.1978.and.hy.lt.7000..and.law.le.1990)qualify=1.
      if(qualify.eq.1.) then
        if(law.le.1981)lowcr=statax*(1.-aint(disap(statax,50.,185.)))
        if(law.ge.1982)lowcr=statax*(1.-aint(disap(statax,52.,195.)))
        lowcr=max(lowcr,0.)
      endif
      studcr=0.
      if(data(7).eq.0.and.law.le.1989)studcr=min(10.,statax)


c     Refundable Credits
      frac=0.
      ptax=.2*rent+data(51)
      credit=0.
      if(data(9).gt.0.) then
        if(law.le.1984) then
          frac=tablk(tab77,ntab(law),hy,data)
          credit=twn(ptax-frac*hy,0.,500.)
        else if(law.eq.1985) then
          frac=tablk(tab85,ntab(law),hy,data)
          credit=twn(ptax-frac*hy,0.,750.)
        else if(law.eq.1986) then
          frac=tablk(tab86,ntab(law),hy,data)
          credit=twn(ptax-frac*hy,0.,750.)
        else if(law.ge.1987.and.law.le.1990) then
          frac=tablk(tab87,ntab(law),hy,data)
          ptax=data(51) + .24*rent
          if(law.ge.1990)then
            if(agi.ge.60001) ptax=0.
            ptax=min(ptax,2000.)
          endif
        else if(law.ge.1991) then
          frac=tablk(tab87,ntab(law),hy,data)
          ptax=data(51) + .20*rent
          if(agi.ge.45000) ptax=0.
          ptax=min(ptax,1350.)
        endif
        credit=max(ptax-frac*hy,0.)
      endif

c  old age telephone credit
      telcr = 0.
      if(data(9).gt.0.and.hy.lt.yl(law).and.law.ge.1986)telcr=phone(law)
c  earned income credit
      earncr = 0.
      if(law.eq.1988)earncr=max(0.,.23*comnew(59))
      if(law.ge.1989)earncr=max(0.,.25*comnew(59))
      statax=max(statax-lowcr-studcr,0.)
      statax=statax-credit-telcr-earncr
      return
      end


c  VIRGINIA
c  State 47


c  Updated through 1994
c
      subroutine vatax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(100),comnew(100)
      dimension tab(2,4), most(1977:1994), socmax(1977:1994)
      dimension aif92(1992:1994)
      dimension oldded(1977:1994), xmp(1977:1994), poll(1977:1994)
      data tab /  3000.,  2., 5000.,  3., 0.,  5.,  1.e20,  5.75 /
      data most/ 10*12000., 14000., 15000., 16000., 5*17000./
      data socmax/4952., 5518., 6640., 6864., 8124., 9035., 8508.,
     &     8436., 8926., 9120., 9468., 10056., 10788.,5*11100./
      data oldded/10*400., 200., 7*0./
      data xmp/   10*600., 700., 7*800./
      data poll/4*5., 14*25./
      data aif92/1., 1.0845, 1.118/

      rt=0.
c     AGI
      agi=comnew(2)-data(22)-(oldded(law)*data(9))
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
      if(law.ge.1984) agi=agi-comnew(79)
      if(law.eq.1987) agi=agi-(200*data(10))
      if(law.ge.1989.and.data(9).gt.0) then
        retiry=data(20)+data(72)
        if(retiry.le.16000.) then
          agi=agi-twn(data(20)+data(72),0.,16000.)
        else if(retiry.ge.16001.and.retiry.le.40000) then
          agi=agi-twn(((64000-retiry)/6),0.,7992.)
        endif
      endif
      if(law.ge.1979.and.law.le.1986) then
        if(agi.lt.3000)return
      else if(law.ge.1987) then
        thres=sorm(int(data(2)),5000.,8000.)
        if(agi.lt.thres/data(3))return
      endif
      if(law.ge.1990) then
        if(data(9).ge.1) elder=min(comnew(2),12000.)
        if(law.ge.1991.and.data(9).ge.1) elder=min(comnew(2),12467.)
        agi=agi+data(43)-elder
      endif


c     Standard Deductions
      if(law.le.1986) then
        stded=twn(.15*agi, 1300./data(3), 2000./data(3))
      else if(law.eq.1987) then
        if(data(2).eq.2)stded=2000.
        if(data(2).ne.2)stded=1000.
      else if(law.eq.1988) then
        if(data(2).eq.2)stded=2700.
        if(data(2).ne.2)stded=1350.
      else if(law.ge.1989) then
        stded=sorm(int(data(2)),3000.,5000/data(3))
      endif


c     Itemized Deducitons
      sep=data(3)
      xitded=(comnew(24)-data(50))*comnew(26)
      if(law.le.1978)xitded=xitded+(comnew(76)*comnew(26))
      if(law.ge.1992) then
       if(comnew(2).ge.(100000.*aif92(law)/sep))then
        xline4=max(0.,data(49)-.075*comnew(2))
        xline8=data(50)+data(51)+data(46)
        xline11=data(53)
        xline12=data(56)+data(53)+data(57)
        xline16=data(58)+data(59)+data(60)
        xline17=data(61)
        xline18=data(26)
        xline24=max(data(27)+data(63)-.02*comnew(2),0.)
        xline25=data(66)
        xtot=xline4+xline8+xline12+xline16+xline17+xline18+xline24+
     &   xline25
        xdiff=xtot-xline4-xline11-xline17
        if(xdiff.gt.0.) then
          xdiff2=comnew(2)-(100000*aif92(law)/sep)
          if(xdiff2.gt.0.) then
            xconst=min(.8*xdiff,.03*xdiff2)
            xline26=xtot-xconst
            xprop=(xdiff-(xtot-xline26))/xdiff
            tx=xprop*data(50)
            xitded=comnew(24)-tx
          endif
        endif
       endif
      endif
      child=0.
      if(law.ge.1979)child=comnew(76)
      deduc=max(stded,xitded)+child

c     Exemptions
      exemp = (data(7)+data(8)+data(9)+data(10))*xmp(law)
      taxinc = max(0.,agi - deduc - exemp)
      if(law.le.1994) then
         tab(1,3)=most(law)
         call look(tab,taxinc,4,n,statax,1.,0.,rt)
      endif

c     Credits and Additional Taxes
c     litter tax; picked arbitrary number to determine size of bus
c       don't want to include simple consulting for pollution tax
      if(abs(data(17)).gt.5000) statax=statax+poll(law)
c  old age credit
      resid=max(0.,agi-12000)
      bens=comnew(84)
      ocred=0.
      if(law.le.1989) then
        ocred=.05*(max(0.,((socmax(law)*data(9))-bens -resid*2.)))
        if(law.eq.1989) then
          if(retiry.ge.2000)ocred=0.
        endif
      endif
      encred=0.
      if(law.ge.1983.and.law.le.1986) then
        encred=min(data(38)*.6,1000.)
      endif

      credit=ocred+encred
      statax=statax-credit
      return
      end



c   WEST VIRGINIA
c   State 49
c
c   Updated through 1994
c
      subroutine wvtax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(103),comnew(100),altmin(1977:1994)
      dimension tab77(2,24),tab83h(2,24),tab83(2,24)
      dimension tab84(2,17),tab84h(2,18)
      dimension tab87(2,5),tab87p(2,5)
      dimension xmp(1977:1994),surtax(1977:1994)
      data tab77/        2000.,  2.1,   4000.,  2.3,  6000.,  2.8,
     2    8000.,  3.2,  10000.,  3.5,  12000.,  4.,
     3   14000.,  4.6,  16000.,  4.9,  18000.,  5.3,
     4   20000.,  5.4,  22000.,  6.,   26000.,  6.1,
     5   32000.,  6.5,  38000.,  6.8,  44000.,  7.2,
     6   50000.,  7.5,  60000.,  7.9,  70000.,  8.2,
     7   80000.,  8.6,  90000.,  8.8, 100000.,  9.1,
     8  150000.,  9.3, 200000.,  9.5,   1.e20,  9.6 /
      data tab83/        2000.,  2.1,    4000.,   2.3, 6000.,2.8,
     &   8000.,  3.2,   10000.,  3.5,   12000.,   4.,
     &  14000.,  5.12,  16000.,  5.65,  18000.,  6.42,
     &  20000.,  6.9,   22000.,  7.65,  26000.,  8.42,
     &  32000.,  9.5,   38000., 10.4,   44000., 11.25,
     &  50000., 11.55,  60000., 11.65,  70000., 11.8,
     &  80000., 11.9,   90000., 11.95, 100000., 12.02,
     & 150000., 12.025,200000., 12.125, 1.e20,  12.15/
      data tab83h/        2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &   8000.,  3.2,    10000.,  3.5,   12000.,  3.85,
     &  14000.,  4.67,   16000.,  5.2,   18000.,  5.9,
     &  20000.,  6.3,    22000.,  7.05,  26000.,  7.67,
     &  32000.,  8.75,   38000.,  9.5,   44000., 10.35,
     &  50000., 10.57,   60000., 10.67,  70000., 10.82,
     &  80000., 11.9,    90000., 11.95, 100000., 12.02,
     & 150000., 12.025, 200000., 12.125, 1.e20,  12.15/
      data tab84/         2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &    8000., 3.2,    10000.,  3.5,   12000.,  4.,
     &  14000.,  5.3,    16000.,  5.9,   18000.,  6.8,
     &  20000.,  7.4,    22000.,  8.2,   26000.,  9.2,
     &  32000., 10.5,    38000., 11.6,   44000., 12.6,
     &  60000., 12.9,     1.e20, 13.0/
      data tab84h/        2000.,  2.1,    4000.,  2.3, 6000.,2.8,
     &    8000., 3.2,    10000.,  3.5,   12000.,  3.8,
     &  14000.,  4.7,    16000.,  5.3,   18000.,  6.1,
     &  20000.,  6.6,    22000.,  7.4,   26000.,  8.2,
     &  32000.,  9.5,    38000., 10.4,   44000., 11.4,
     &  60000., 11.6,    70000., 11.7,    1.e20, 13.0/
      data tab87/        10000.,  3.0,   25000.,  4.0,
     &  40000.,  4.5,    60000.,  6.0,   1.e20,   6.5/
      data tab87p/        5000.,  3.0,   12500.,  4.0,
     &  20000.,  4.5,    30000.,  6.0,   1.e20,   6.5/
      data xmp   /6*600.,700.,3*800.,8*2000./
      data surtax/6*1., 1.09, 1.12, 1.06, 9*1./
      data altmin/6*0., .1875, 11*.25/

      rt=0.
c     AGI
      agi=comnew(2)
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-data(22)
      if(law.ge.1984.and.law.le.1987)agi=agi-comnew(79)
      if(law.ge.1981) then
        agi=agi-twn(agi,0.,8000.*data(65))
        if(data(65).eq.0.and.data(2).eq.5)agi=agi-twn(agi,0.,8000.)
      endif


c     Standard Deduction
      if(law.le.1986) then
        stded = min(.1*max(0.,agi), 1000.)
      else if(law.ge.1987) then
        stded=0.
      endif

c     Itemized Deductions
      if(law.le.1986) then
        xitded=(comnew(24)-data(55))*comnew(26)
      else if(law.ge.1987) then
        xitded=0.
      endif
      deduc=max(stded,xitded)

c     Exemptions
      exemp = comnew(68)*xmp(law)
      if(law.ge.1987.and.data(2).eq.5) exemp = exemp + xmp(law)
      if(data(103).ge.1987.and.law.ge.1987) then
        if(data(4).eq.1)exemp=500.
      endif

c     Tax Calc
      m=data(2)
      taxinc = max(0.,agi - deduc - exemp)
      taxy=taxinc
      if(m.eq.2.or.m.eq.5)taxy=taxinc/2.
      if(law.le.1982) then
        call look(tab77,taxy,24,n,statax,1.,0.,rt)
        if(m.eq.2.or.m.eq.5)statax=statax*2.
      else if(law.eq.1983) then
        if(m.ne.4.and.m.ne.7) then
          call look(tab83,taxy,24,n,statax,1.,0.,rt)
          if(m.eq.2.or.m.eq.5)statax=statax*2.
        else if(m.eq.4.or.m.eq.7) then
          call look(tab83h,taxy,24,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1984.and.law.le.1986) then
        if(m.ne.4.and.m.ne.7) then
          call look(tab84,taxy,17,n,statax,1.,0.,rt)
          if(m.eq.2.or.m.eq.5)statax=statax*2.
        else if(m.eq.4.or.m.eq.7) then
          call look(tab84h,taxy,17,n,statax,1.,0.,rt)
        endif
      else if(law.ge.1987) then
        if(m.eq.3.or.m.eq.6)call look(tab87p,taxinc,5,n,statax,1.,0.,rt)
        if(m.ne.3.and.m.ne.6)call look(tab87,taxinc,5,n,statax,1.,0.,rt)
      endif
      if(taxinc.gt.10000.*data(7)) statax=surtax(law)*statax
c     alttax=altmin(law)*(comnew(70)+comnew(50))
c     statax=max(0.,alttax-statax)+statax

c     Credits
c  Business credit
      credit=0.
c     decided not to include because this credit is a refund against the
c       business tax.
c      if(data(17).gt.0.and.agi.gt.0.and.law.le.1986) then
c        frac=max(0.,data(17)/agi)
c        credit=frac*statax
c      endif
      statax=statax-credit
      return
      end

c   WISCONSIN
c   State 50
c
c   Updated through 1994

      subroutine witax94(data,comnew,statax,law)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      dimension data(255),comnew(255)
c     tab names denote /S ingle or M arried/,/# of people over 65/,
c       and the /year/
      real s077(8,11),s177(5,14),m077(9,17),m177(5,21),m277(9,17),hcred
      real s079(3,10),s179(3,14),m079(3,12),m179(3,15),m279(3,19),lowinc
      real deptb77(2,7), deptb79(2,9), aif(1977:1994)
c     real ltg(1977:1994)
c     real farmreg(2,9), farmsep(2,9)
      real tabj87(2,3),tabp87(2,3),tabs87(2,3)
      real tab77(2,15),tab79(2,8),tabj86(2,4),tabp86(2,4),tabs86(2,4)
      real tab(2,8), rentab(1977:1994), rmax(1977:1994), tb2(2,26)
      real reach(1977:1994), teach(1977:1994), requ(1977:1994,3)
      data tab77/1000.,  3.1,  2000.,  3.4,  3000.,  3.6,  4000.,  4.8,
     &           5000.,  5.4,  6000.,  5.9,  7000.,  6.5,  8000.,  7.6,
     &           9000.,  8.2, 10000.,  8.8, 11000.,  9.3, 12000.,  9.9,
     &          13000., 10.5, 14000., 11.1,  1.e20, 11.4/
      data tab79/3000.,  3.4,  6000.,  5.2,  9000.,  7.0, 12000.,  8.2,
     &          15000.,  8.7, 20000.,  9.1, 40000.,  9.5,  1.e20, 10.0/
      data   tab/   0.,  3.4,     0.,  5.2,     0.,  7.0,     0.,  8.2,
     &              0.,  8.7,     0.,  9.1,     0.,  9.5,     0., 10.0/
      data tabj86/ 10000., 5.0, 20000., 6.60, 40000., 7.5,  1.e20,  7.9/
      data tabp86/  5000., 5.0, 10000., 6.60, 20000., 7.5,  1.e20,  7.9/
      data tabs86/  7500., 5.0, 15000., 6.60, 30000., 7.5,  1.e20,  7.9/
      data tabj87/ 10000., 4.9, 20000., 6.55,  1.e20, 6.93/
      data tabp87/  5000., 4.9, 10000., 6.55,  1.e20, 6.93/
      data tabs87/  7500., 4.9, 15000., 6.55,  1.e20, 6.93/
      data deptb77/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
     &             9000., 400., 9669., 300., 1.e20,   0./
      data deptb79/5000., 800., 6000., 700., 7000., 600., 8000., 500.,
     &             9000., 400.,10000., 300.,11000., 200.,12000., 100.,
     &             1.e20,   0./
      data s077/  3200., 2600., 3200., 3200., 3200., 3200., 3200., 3200,
     &            3300., 2500., 3300., 3300., 3300., 3300., 3300., 3300,
     &            3400., 2200., 3000., 3400., 3400., 3400., 3400., 3400,
     &            3500., 1900., 2700., 3500., 3500., 3500., 3500., 3500,
     &            3600., 1550., 2350., 3150., 3600., 3600., 3600., 3600,
     &            5000., 1300., 2100., 2900., 3700., 4500., 5000., 5000,
     &            6000., 1300., 2000., 2700., 3400., 4100., 4800., 5500,
     &            7000., 1300., 1900., 2500., 3100., 3700., 4300., 4900,
     &            8000., 1300., 1800., 2300., 2800., 3300., 3800., 4300,
     &            8667., 1300., 1700., 2100., 2500., 2900., 3300., 3700,
     &            1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000/
      data s177/  4200., 3450., 4200., 4200., 4200.,
     &            4300., 3350., 4150., 4300., 4300.,
     &            4400., 3000., 3800., 4400., 4400.,
     &            4500., 2650., 3450., 4250., 4500.,
     &            4600., 2350., 3150., 3950., 4600.,
     &            4700., 2050., 2850., 3650., 4450.,
     &            4800., 1700., 2500., 3300., 4100.,
     &          4900., 1500., 2300., 3100., 3900.,
     &            5000., 1300., 2100., 2900., 3700.,
     &            6000., 1300., 2000., 2700., 3400.,
     &            7000., 1300., 1900., 2500., 3100.,
     &            8000., 1300., 1800., 2300., 2800.,
     &            8667., 1300., 1700., 2100., 2500.,
     &             1.e20,-3000.,-3000.,-3000.,-3000./
      data m077/
     & 5200., 4000., 4700., 5200., 5200., 5200., 5200., 5200., 5200.,
     & 5300., 3900., 5300., 5300., 5300., 5300., 5300., 5300., 5300.,
     & 5400., 3600., 3600., 4300., 5000., 5400., 5400., 5400., 5400.,
     & 5500., 3300., 4000., 4700., 5400., 5500., 5500., 5500., 5500.,
     & 5600., 3000., 3700., 4400., 5100., 5600., 5600., 5600., 5600.,
     & 5700., 2750., 3450., 4150., 4850., 5550., 5700., 5700., 5700.,
     & 5800., 2500., 3200., 3900., 4600., 5300., 5800., 5800., 5800.,
     & 5900., 2300., 3000., 3700., 4400., 5100., 5800., 5900., 5900.,
     & 6000., 2100., 2800., 3500., 4200., 4900., 5600., 6000., 6000.,
     & 6100., 1900., 2500., 3100., 3700., 4300., 4900., 5500., 6100.,
     & 6200., 1700., 2300., 2900., 3500., 4100., 4700., 5300., 5900.,
     & 6300., 1550., 2150., 2750., 3350., 3950., 4550., 5150., 5750.,
     & 6400., 1350., 1950., 2550., 3150., 3750., 4350., 4950., 5550.,
     & 7000., 1300., 1900., 2500., 3100., 3700., 4300., 4900., 5500.,
     & 8000., 1300., 1800., 2300., 2800., 3300., 3800., 4300., 4800.,
     & 8667., 1300., 1700., 2100., 2500., 2900., 3300., 3700., 4100.,
     & 1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000./
      data m177/  6200., 4800., 5400., 6000., 6200.,
     &            6300., 4750., 5350., 5950., 6300.,
     &            6400., 4450., 5050., 5650., 6250.,
     &            6500., 4150., 4750., 5350., 5950.,
     &            6600., 3850., 4450., 5050., 5650.,
     &            6700., 3600., 4200., 4800., 5400.,
     &            6800., 3350., 3950., 4550., 5150.,
     &            6900., 3150., 3750., 4350., 4950.,
     &            7000., 2950., 3550., 4150., 4750.,
     &            7100., 2800., 3300., 3800., 4300.,
     &            7200., 2600., 3100., 3600., 4100.,
     &            7300., 2450., 2950., 3450., 3950.,
     &            7400., 2250., 2750., 3250., 3750.,
     &            7500., 2100., 2600., 3100., 3600.,
     & 7600.,1950.,2450.,2950.,3450.,7700.,1750.,2250.,2750.,3250.,
     & 7800.,1600.,2100.,2600.,3100.,7900.,1450.,1950.,2450.,2950.,
     & 8000.,1300.,1800.,2300.,2800.,8677.,1300.,1700.,2100.,2500.,
     &            1.e20,-3000.,-3000.,-3000.,-3000./
       data m277/
     & 7300., 5600., 6100., 6600., 7100., 7300., 7300., 7300., 7300.,
     & 7500., 4950., 5450., 5950., 6450., 6950., 7450., 7500., 7500.,
     & 7700., 4450., 4950., 5450., 5950., 6450., 6950., 7450., 7700.,
     & 7900., 4050., 4550., 5050., 5550., 6050., 6550., 7050., 7550.,
     & 8100., 3650., 4050., 4450., 4850., 5250., 5650., 6050., 6450.,
     & 8300., 3300., 3700., 4100., 4500., 4900., 5300., 5700., 6100.,
     & 8500., 2950., 3350., 3750., 4150., 4550., 4950., 5350., 5750.,
     & 8700., 2600., 3000., 3400., 3800., 4200., 4600., 5000., 5400.,
     & 8800., 2450., 2850., 3250., 3650., 4050., 4450., 4850., 5250.,
     & 8900., 2300., 2700., 3100., 3500., 3900., 4300., 4700., 5100.,
     & 9000., 2150., 2550., 2950., 3350., 3750., 4150., 4550., 4950.,
     & 9100., 2000., 2300., 2600., 2900., 3200., 3500., 3800., 4100.,
     & 9300., 1800., 2100., 2400., 2700., 3000., 3300., 3600., 3900.,
     & 9400., 1700., 2000., 2300., 2600., 2900., 3200., 3500., 3800.,
     & 9500., 1550., 1850., 2150., 2450., 2750., 3050., 3350., 3650.,
     & 9670., 1450., 1750., 2050., 2350., 2650., 2950., 3250., 3550.,
     & 1.e20,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000.,-3000./
      data s079/3200., 2600., 3400.,
     &          3300., 2500., 3300.,
     &          5000., 2300., 3100.,
     &          6000., 2300., 3000.,
     &          7000., 2300., 2900.,
     &          8000., 2300., 2800.,
     &          9000., 2300., 2700.,
     &         11000., 2300., 2500.,
     &         12000., 2300., 2400.,
     &          1.e20, 2300., 2300./
      data s179/4200., 3450., 4250.,
     &          4300., 3350., 4150.,
     &          4400., 3000., 3800.,
     &          4500., 2650., 3450.,
     &          4600., 2350., 3150.,
     &          5000., 2300., 3100.,
     &          6000., 2300., 3000.,
     &          7000., 2300., 2900.,
     &          8000., 2300., 2800.,
     &          9000., 2300., 2700.,
     &         10000., 2300., 2600.,
     &         11000., 2300., 2500.,
     &         12000., 2300., 2400.,
     &          1.e20, 2300., 2300./
      data m079/5000., 4000., 4800.,
     &          5200., 4000., 4700.,
     &          5300., 3900., 4600.,
     &          5400., 3600., 4300.,
     &          6000., 3400., 4100.,
     &          7000., 3400., 4000.,
     &          8000., 3400., 3900.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data m179/5000., 4800., 5600.,
     &          6000., 4800., 5500.,
     &          6200., 4800., 5400.,
     &          6300., 4750., 5350.,
     &          6400., 4450., 5050.,
     &          6500., 4150., 4750.,
     &          6600., 3850., 4450.,
     &          6700., 3600., 4200.,
     &          7000., 3400., 4000.,
     &          8000., 3400., 3900.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data m279/5000., 5700., 6500.,
     &          6000., 5700., 6400.,
     &          7000., 5700., 6300.,
     &          7200., 5700., 6200.,
     &          7300., 5600., 6100.,
     &          7400., 5300., 5800.,
     &          7500., 4950., 5450.,
     &          7600., 4650., 5150.,
     &          7700., 4450., 4950.,
     &          7800., 4200., 4700.,
     &          7900., 4050., 4500.,
     &          8000., 3850., 4350.,
     &          8100., 3650., 4050.,
     &          8200., 3450., 3850.,
     &          9000., 3400., 3800.,
     &         10000., 3400., 3700.,
     &         11000., 3400., 3600.,
     &         12000., 3400., 3500.,
     &          1.e20, 3400., 3400./
      data aif/3*1., 1.1, 1.2, 4*1.3, 9*1./
c     data ltg/.5, 4*.6, .4, .2, 3*0., 8*-.6/
      data rentab/6*.25,.2,3*.25,8*.22/
      data rmax/  9*0., 158., 138., 170., 6*200./
      data teach/ 9*0., .785, .69, .85, 6*1./
      data reach/ 9*0., 1.58, 1.38, 1.7, 6*2/
c     data farmreg/ 55000.,  1.e20,  75000., 20000., 100000., 17500.,
c    &             150000., 15000., 200000., 12500., 250000., 10000.,
c    &             300000.,  7500., 400000.,  5000.,   1.e20,     0./
c     data farmsep/ 27500.,  1.e20,  37500., 10000.,  50000.,  8750.,
c    &              75000.,  7500., 100000.,  6250., 125000.,  5000.,
c    &             150000.,  3750., 200000.,  2500.,   1.e20,     0./
      data requ/  9*3200., 9*5200.,
     &            9*5200., 7200., 5*7560., 3*8900.,
     &            9*1000., 500., 8*510./
      data tb2/ 52*0./
c
c only brackets are indexed.  for 1987 on standard deduction also.
c
      do 20 i=1,8
        tab(1,i)=tab79(1,i)*aif(law)
20    continue


      rt=0.
c     AGI
      agi=comnew(2)
      txp=data(7)
c     wicg=comnew(6)
c     different capital loss rules
      if(comnew(5).lt.0) then
        if(law.le.1981) then
c           capital losses are deductable in full (vs.50% for fed) up
c           to $1,000 per taxpayer
          if(data(68).lt.0) then
            if(data(70).gt.(-2000*txp).and.data(70).lt.0) then
              caploss=max(data(70),-1000*txp)
              agi=agi + min(caploss-(.5*data(70)),0.)
c             wicg=comnew(6)+min(caploss-(.5*data(70)),0.)
            endif
          else if(data(68).ge.0) then
            xnet=data(70)+data(68)
            if(xnet.gt.(-2000*txp).and.xnet.lt.0)then
              caploss=max(xnet,-1000*txp)
              agi=agi + min(caploss-(.5*xnet),0.)
c             wicg=comnew(6)+min(caploss-(.5*xnet),0.)
            endif
          endif
        else if(law.ge.1987) then
c             all capital losses limited to $500
          caploss=max(comnew(5),-500.)
          agi=agi-min(comnew(5)-caploss,0.)
        endif
      else if(comnew(5).gt.0) then
c       long term gains taxable in full before 1982, have a different exc
c       from fed 82 and 83, and have an exclusion in 87, 88, 89
c       if(data(68).ge.0.) then
c         agi=agi+(ltg(law)*max(data(70),0.))
c         else if(data(68).lt.0) then
c           agi=agi+(ltg(law)*max(data(70)+data(68),0.))
c         endif
          agi=agi+comnew(7)
c         wicg=comnew(6)+comnew(7)
      endif
      if(law.ge.1980)agi=agi-data(22)
      if(law.ge.1982.and.law.le.1986)agi=agi+comnew(32)
      if(law.ge.1984)agi=agi-comnew(79)
c     disability income exclusion continues when fed ends
      if(law.ge.1985.and.data(103).le.1980) then
        jlaw=1984
        call nlaw(data,jlaw)
        agi=agi-comnew(82)
        call nlaw(data,law)
      endif
c     limits on farm losses after 1987; farm not sep from rent
c     keep arrays w/ limits on losses in case they are measured separat
c
      mar=sorm(int(data(2)),1.,2.)
      mst=data(2)
      sep=data(3)
      if(law.le.1978)depadd=tablk(deptb77,7,agi,data)
      if(law.ge.1979)depadd=tablk(deptb79,9,agi,data)
c



c     Standard Deduction
c
      if(law.le.1978) then
          stded=twn(.15*agi,0.,2000.)+depadd
      else if(law.ge.1979.and.law.le.1985) then
c       get stded from low inc tables
        stded=0.
      else if(law.ge.1986) then
        if(mar.eq.1)stded=max(0.,5200.-(max(0.,agi-7500.)*.12))
        if(mar.eq.2) then
          if(mst.eq.2)stded=max(0.,7200.-(max(0.,agi-10000.)*.1066))
          if(mst.ne.2)stded=max(0.,3420.-(max(0.,agi-4750.)*.10667))
        endif
      endif


c  low income allowance
      old=data(9)
      idep=data(8)+2.
      if(law.le.1978) then
        if(mar.eq.1.and.old.eq.0.) then
          lowinc=witab(s077,tb2,8,11,agi,idep,depadd)
        else if(mar.eq.1.and.old.eq.1.) then
          lowinc=witab(s177,tb2,5,14,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.0.) then
          lowinc=witab(m077,tb2,9,17,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.1.) then
          lowinc=witab(m177,tb2,5,21,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.2.) then
          lowinc=witab(m277,tb2,9,26,agi,idep,depadd)
        endif
      else if(law.ge.1979.and.law.le.1985) then
        if(mar.eq.1.and.old.eq.0.) then
          lowinc=witab(s079,tb2,3,10,agi,idep,depadd)
        else if(mar.eq.1.and.old.eq.1.) then
          lowinc=witab(s179,tb2,3,14,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.0.) then
          lowinc=witab(m079,tb2,3,12,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.1.) then
          lowinc=witab(m179,tb2,3,15,agi,idep,depadd)
        else if(mar.eq.2.and.old.eq.2.) then
          lowinc=witab(m279,tb2,3,19,agi,idep,depadd)
        endif
      else if(law.ge.1986) then
        lowinc=0.
      endif
      stded=max(stded,lowinc)




c    Itemized Deductions
c       become credit after 1986
      inrst=data(56)+data(57)
      health=data(47)+data(48)+data(49)
      contrib=data(58)+data(59)+data(60)
      if(law.le.1985) then
        xitded=comnew(24)
        if(law.le.1983)xitded=xitded+comnew(76)
        if(law.ge.1979.and.law.le.1985) then
          xitded=xitded+min(data(65),100.*txp)
          xitded=xitded-data(50)-data(51)-data(55)
          if(data(103).le.1986)xitded=xitded-data(52)-data(53)
        endif
      else if(law.ge.1986) then
        xitded=health+contrib+inrst
        if(data(103).ge.1987)xitded=xitded+data(52)+data(53)
        if(law.ge.1987)xitded=xitded+data(26)+data(63)+data(66)
      endif
      xitded=max(0.,xitded)
      deduc=max(xitded,stded)


c     Calculation of Tax
      if(law.le.1985) then
        taxinc=max(0.,agi-deduc)
        xcred=0.
      else if(law.ge.1986) then
        taxy=max(0.,agi-deduc)
        if(law.eq.1986) then
          if(mst.eq.2)rate=tablk(tabj86,4,taxy,data)
          if(mst.eq.3.or.mst.eq.6)rate=tablk(tabp86,4,taxy,data)
          if(mar.eq.1)rate=tablk(tabs86,4,taxy,data)
        else if(law.ge.1987) then
          if(mst.eq.2)rate=tablk(tabj87,3,taxy,data)
          if(mst.eq.3.or.mst.eq.6)rate=tablk(tabp87,3,taxy,data)
          if(mar.eq.1)rate=tablk(tabs87,3,taxy,data)
        endif
          stcred=(rate/100)*stded
          xcred=.05*xitded
          if(xcred.gt.stcred) then
            taxinc=max(0.,agi)
          else if(stcred.ge.xcred) then
            taxinc=max(0.,agi-stded)
            xcred=0.
          endif
      endif
c  joint filing not allowed pre-86
      if(law.le.1978) then
        call look(tab77,taxinc,15,n,statax,1.,-data(2),rt)
      else if(law.ge.1979.and.law.le.1985) then
        call look(tab,taxinc,8,n,statax,1.,-data(2),rt)
c        write(*,*)'statax when look called:',statax
c        xsave=rt
      else if(law.eq.1986) then
        if(mst.eq.2)call look(tabj86,taxinc,4,n,statax,1.,0.,rt)
        if(mst.eq.3.or.mst.eq.4)call look(tabp86,taxinc,4,n,statax,1.,
     &       0.,rt)
        if(mar.eq.1)call look(tabs86,taxinc,4,n,statax,1.,0.,rt)
      else if(law.ge.1987) then
        if(mst.eq.2)call look(tabj87,taxinc,3,n,statax,1.,0.,rt)
        if(mst.eq.3.or.mst.eq.6)call look(tabp87,taxinc,3,n,statax,1.,
     &       0.,rt)
        if(mar.eq.1)call look(tabs87,taxinc,3,n,statax,1.,0.,rt)
      endif
      if(law.eq.1979)statax=statax-min(statax*.16,900.)
      if(law.eq.1983)statax=statax*1.1
c
c     Credits
c  non-refundable credits, taken pre-amnt, ira tax
c  exemption credit
      if(law.le.1985) then
          exemp=(20*txp) + (5*data(9)) + (20*data(8))
          if(mst.eq.4.or.mst.eq.7) exemp = exemp + 20.
      elseif(law.ge.1986) then
          exemp=(25*data(9)) + (50*data(8))
      endif
      earncr=0.
      chcr=0.

c in 1991 earncr is based on "federal basic crdt" from EIC
      if(law.eq.1984.or.law.eq.1985) then
         earncr=.3*comnew(59)
         chcr=.3*comnew(53)
      endif
c
c  property tax credit for everyone
      pcred=0.
      rcred=0.
      tcred=0.
      if(law.eq.1978) then
        if(data(51).eq.0)rcred=40.
        tcred=twn(.1*data(51),40.,100.)
c         some years can take both
      else if(law.ge.1979.and.law.le.1982) then
        if(data(51).eq.0.)rcred=(.024*rent)
        tcred=.12*data(51)
      else if(law.ge.1983.and.law.le.1985) then
        if(data(51).eq.0)rcred=(.02*rent)
        tcred=.1*data(51)
      else if(law.ge.1986) then
        cmax=rmax(law)/sep
        rstep=reach(law)
        if(data(51).eq.0)rcred=trent(100.,rstep,0.,1.,1.,rent,cmax)
        tstep=teach(law)
        tcred=trent(25.,tstep,0.,1.,1.,data(51),cmax)
      endif
      rcred=rcred*renter(data,comnew)
      statax=max(0.,statax-xcred-exemp-earncr-tcred-rcred-chcr)
c     write(*,*)'statax after - of non ref cr:',statax
c two-earner credit
      twocrd=0.
      if(law.ge.1986.and.law.le.1988) then
        twocrd=.025*min(18000.,min(data(85),data(86)))
      else if(law.ge.1989) then
        twocrd=.02*min(15000.,min(data(85),data(86)))
      endif
c     write(*,*)'earn:',earncr,'xmp:',exemp,'2cr:',twocrd,'chld:',chcr
c     non-refundable pre-amt and ira for one year; 1987 and after non-
c     refundable post-amt
      if(law.eq.1986)statax=max(0.,statax-twocrd)


c    Additional Taxes
c alternative minimum tax
      amt=0.
      if(law.ge.1981.and.law.le.1985) then
        xtra=(contrib+inrst+data(66)-(.6*max(0.,agi)))
        xtra=max(0.,xtra)
        amt=max(0.,(data(81)+comnew(7)+data(18))+xtra-10000.)*.05
      else if(law.eq.1986) then
        amt=max(0.,(.55*comnew(70)))
      else if(law.ge.1987) then
        alminy=comnew(69)
        if(mar.eq.1) then
          if(law.le.1988)phsout=.25*(max(0.,alminy-112500.))
          if(law.ge.1989)phsout=.25*(max(0.,alminy-155000.))
          alminy=alminy-20000.
        else if(mar.eq.2) then
          if(law.le.1988)phsout=.25*(max(0.,alminy-(150000./sep)))
          if(law.ge.1989)phsout=.25*(max(0.,alminy-(155000./sep)))
          alminy=alminy-max(0.,((40000./data(3))-phsout))
        endif
        amt=max(0.,(alminy*.065))
      endif
      statax=max(0.,statax-amt)
      statax=statax+amt
c      write(*,*)'statax after + of amt:',statax
      if(law.ge.1987)statax=max(0.,statax-twocrd)
      iratax=0.
      if(law.ge.1983)iratax=.33*data(42)
      statax=statax+iratax
c
c  filing requirements
      if(mst.ne.2.and.mst.ne.3.and.mst.ne.6) then
        if(hy.lt.(requ(law,1) + requ(law,3)*data(9)))statax=0.
      else
        if(hy.lt.(requ(law,2) + requ(law,3)*data(9)))statax=0.
      endif
c      write(*,*)'statax after filing req:',statax
c


c     Refundable Credits
c homestead credit and homeowner's and renter's credits.
      ptax=data(51)+ (rentab(law)*rent)
      if(law.le.1978) then
        hhy=hy
        if(law.eq.1977.and.data(9).gt.0)hhy=max(0.,hy-600.)
        tax=max(0.,min(ptax,800.)-trent(40.,6.,4000.,3.,1.,hhy,800.))
c        a=trent(40.,6.,4000.,3.,1.,hhy,800.)
        cr=trent(5.,4.,15.,10.,1.,tax,640.)
      else if(law.ge.1979.and.law.le.1982) then
        tax=min(ptax,1000.)-trent(40.,4.44,5000.,2.,1.,hy,1000.)
        tax=max(0.,tax)
        cr=trent(5.,4.,15.,10.,1.,tax,800.)
c        if(hy.lt.5000) then
c          cr2=.8*ptax
c        else if(hy.ge.5000.and.hy.lt.14000) then
c          cr2=max(0.,.8*ptax-((1./9.)*hy))
c        else if(hy.ge.14000) then
c          cr2=0.
c        endif
c        cr2=min(cr,1000.)
c        write(*,*)' pcred, my way:',cr,' other:',cr2
      else if(law.eq.1983) then
        tax=min(ptax,1100.)-trent(60.,7.49,7000.,4.,1.,hy,1100.)
        tax=max(0.,tax)
        cr=trent(10.,8.,20.,12.,1.,tax,880.)
      else if(law.ge.1984.and.law.le.1988) then
        tax=min(ptax,1200.)-trent(60.,7.78,7400.,4.,1.,hy,1200.)
        tax=max(0.,tax)
        cr=trent(10.,8.,20.,12.,1.,tax,960.)
      else if(law.ge.1989) then
        hhy=max(0.,hy-data(8)*250.)
        tax=min(ptax,1200.)-trent(60.,7.36,7400.,4.,1.,hhy,1350.)
        tax=max(0.,tax)
        cr=trent(10.,8.,20.,12.,1.,tax,1080.)
      endif
      hcred=cr
c     changed 2/13/91
      statax=max(0.,statax-hcred)
c      write(*,*)'statax after hcred:',statax
c      if(data(8).eq.2) then
c      write(*,3)
c      write(*,4)comnew(2),data(2),data(8),data(9),comnew(6),wicg,
c     & data(70),data(68),comnew(7)
cc      write(*,2)
cc      write(*,1)agi,lowinc,xitded,taxinc,tcred,rcred,temp2,hcred,amt,
cc     & statax
c      endif
c1     format(1x,10f8.0)
c2     format('     agi, lowinc, xitded, taxinc,  tcred,  rcred,  stax1,
c     &hcred,   amt, statax')
c4     format(1x,10f8.0)
c3     format(' fed agi,    mst,   deps,    old,  fed cg,  wi cg,  d70, d
c     &68,fed ded')
      return
      end

      block data initpce92
      common/pce92/gnpd(1973:1997)
c     gnpd - gross domestic product
      data gnpd
     * /      22.14,23.97,26.11,29.13,32.46,36.69,40.96,44.59,49.90,
     *  51.92,56.28,62.49,66.95,70.82,75.14,80.87,87.10,91.98,94.75,
     *  100. ,105.02,111.25,116.42,122.69,129.89/
      end
      subroutine impute(data,comnew,law)
c        this subroutine imputes rent based on income and year.
      common/pce92/gnpd
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     & gcred,credit,rt

c
c from table b-3 economic report of president Jan 1993.
c pce (total) deflator.
c gnpd(1) for 1973
c     benefit in 1979=287/month per table 108 of ssb ass
      dimension gnpd(1973:1997),data(100),comnew(100)
      hy=data(11)+data(12)+data(14)+max(0.,data(17))+
     $       max(0.,data(20)+data(72))+max(0.,data(21))+max(0.,data(22))
     $     + data(23)+data(25)+max(0.,data(68))+max(0.,data(70))
     $     +data(73)+data(74)+data(77)+max(0.,data(79))
     $     +data(82)+data(24)
      hy=hy+comnew(84)
c 287 is average monthly ss benefitin 1979
c rent regression based on 1973 Consumer Expenditure Survey
c     if(rent.gt.0) return
      if(data(51).eq.0.) then
          rent=1750.*(gnpd(law)/gnpd(1992))+.1*hy
      else
          rent=0.
      endif
      return
      end
c
      function keoless(data,comnew,lawyr)
c     adjusts keogh deductions to requested year levels
      dimension data(255),comnew(255)
      real kghlim, kghmax
      kghmax = 7500.
      if (lawyr.eq.1982.or.lawyr.eq.1983) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)-data(80)
      retlim = max(0.,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      keoless=max(0.,comnew(14)-keogh)
      return
      end
c
      function iraless(data,comnew,lawyr)
c     adjusts ira deductions tp requested year levels
      dimension data(255),comnew(255)
      real iramax, iralim
      sepret=data(3)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if(data(2).eq.1.or.data(2).eq.4.or.data(2).eq.7)iramax = iramax/2.
      bus = data(17)+data(75)+data(79)-data(80)
      busnet = max(0.,bus-comnew(14))
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
      iraless=max(0.,comnew(12)-ira)
      return
      end
c
