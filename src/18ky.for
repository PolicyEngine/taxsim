      subroutine kytax77(d,c,statax,law)                                  
c str 8nov2024 provided 2024 stded and rate. aif* generated from fed 
c adjustment retire just extended as is.
      implicit double precision (A-H,O-Z)                                       
      double precision kygift
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      double precision gross(255)
      common/mrhc/mrh
      dimension d(255),c(255)                                           
      double precision lowcrd                                            
      common/uisplitc/uisplit
      common/newshr/comnew(255)
      dimension dd(255),cc(255),past(255)
      logical in,uisplit,stepfam,cleanagi,samecode,later,kyui,nohalf
      logical replay
      logical uiopen,uipart
      logical keepaid
      integer poverty(2,2005:2015),band(10)
      dimension gap1(2,11),gap2(2,11),gap3(2,11)                                
      dimension ch(1982:1986,2),ded(1977:last),retire(1995:last,2)
      dimension fam051(2,11),fam052(2,11), fam053(2,11), fam054(2,11)           
      dimension fam24(5,11,2024:2025),fam(2,11)
c Beginning with 1995 , part of most types of pension and                       
c retirement income is excluded from tax by Kentucky.                           
c     Year            Percent          Up to                                    
c                     excluded       Maximum of                                 
c     1995               25            $6250                                    
c     1996               50            $12500                                   
c     1997               75            $18750                                   
c     1998               100           $35000                                   
c     1999               100           $35700                                   
c     2000               100           $36414                                   
c     2001               100           $37500                                   
c     2002               100           $38775                                   
c     2003               100           $39400                                   
c     2004               100           $40200                                   
c     2005-2017          100           $41110                                   
c     2018-2024         100           $31110                                    
      dimension aiff1(2005:2024),aiff2(2005:2024),
     &          aiff3(2005:2024),aiff4(2005:2024)
c HHS contiguous-state guidelines, first person and increment.
c From 2016 use povertf. KRS 141.066(3) gives inclusive bands.
      data poverty/9570,3260,9800,3400,10210,3480,10400,3600,
     & 10830,3740,10830,3740,10890,3820,11170,3960,11490,4020,
     & 11670,4060,11770,4160/
      data band/100,104,108,112,116,120,124,127,130,133/
c use top of column numbers in form ITC by first number in fam05l1-4]
c to back calculate calculate aiff[1-4]              
      data aiff1/                                                               
     5              1.0d0,1.024d0,1.067d0,1.087d0,2*1.132d0,1.138d0,            
     2     1.1567d0, 1.2d0, 1.220d0,1.230d0,1.2413793d0,1.260188d0,             
     8     1.2685475d0,1.305d0,1.333d0,
     1     1.3458d0,1.4200d0,1.5234d0,1.57366d0/                                 
      data aiff2/                                                               
     5              1.0d0,1.029d0,1.067d0,1.091d0,2*1.136d0,1.1465d0,           
     2     1.179d0, 1.2d0, 1.226d0,1.242d0,1.248636d0,1.2657833d0,              
     8     1.2829306d0,1.318d0,1.3437d0,
     1     1.3577d0,1.4270d0,1.5370,las*1.59314d0/                                 
      data aiff3/                                                               
     5              1.0d0,1.0317d0,1.067d0,1.0938d0,2*1.138d0,1.1516d0,         
     2     1.1865d0,1.214d0, 1.23d0 ,1.249d0,1.2529521d0,1.2691112d0,           
     8     1.2914853d0,1.326d0,1.3499d0,
     1     1.3648d0,1.4313d0,1.5450d0,las*1.60472d0/                                
      data aiff4/                                                               
     5              1.0d0,1.0336d0,1.067d0,1.0996d0,2*1.13953d0,1.155d0,        
     2     1.191d0,1.217d0, 1.23d0 ,1.253d0,1.2558139d0,1.2713178d0,            
     8     1.2971d0,1.3310d0,1.3540d0,
     1     1.3694d0,1.4341d0,1.5503d0,las*1.61240d0/                                    
      data retire/                                                              
     1           6250.0d0, 12500.0d0, 18750.0d0, 35000.0d0, 35700.0d0,          
     1          36414.0d0, 37500.0d0, 38775.0d0, 39400.0d0, 40200.0d0,          
     1        13*41110.0d0,7*31110.d0,las*31110.d0,                                          
     2               .25d0,     .5d0,      .75d0,  27*1.0d0,las*1.d0/                    
c contains rates and limits for non-itemizer charitable deduction               
      data ch/                                                                  
     &           3*.25d0, 2*.5d0,  2*50.0d0, 75.0d0,  2*1.e20/                  
      data ded/                                                                 
     &        20* 650.0d0,  900.0d0, 1200.0d0, 1500.0d0, 1700.0d0,              
     &           1750.0d0, 1800.0d0, 1830.0d0, 1870.0d0, 1910.0d0,              
     &           1970.0d0, 2050.0d0, 2100.0d0, 2190.0d0, 2210.0d0,              
     &           2240.0d0, 2290.0d0, 2360.0d0, 2400.0d0, 2440.0d0,              
     &           2460.0d0, 2480.0d0, 2530.0d0, 2590.0d0, 2650.0d0,              
     1           2690.0d0, 2770.d0,  2980d0,   3160d0,   3270/                                                      
      data fam051 /                                                             
     &            9570.0d0, 1.0d0, 9953.0d0, .9d0, 10336.0d0, .8d0,             
     &           10718.0d0, .70d0,11101.0d0, .6d0, 11484.0d0, .5d0,             
     &           11867.0d0, .40d0,12154.0d0, .3d0, 12441.0d0, .2d0,             
     &           12728.0d0, .10d0,    1.e20, .0d0/                              
      data fam052 /                                                             
     &           12830.0d0, 1.0d0,13343.0d0, .9d0, 13856.0d0, .8d0,             
     &           14370.0d0, .70d0,14883.0d0, .6d0, 15396.0d0, .5d0,             
     &           15909.0d0, .40d0,16294.0d0, .3d0, 16679.0d0, .2d0,             
     &           17064.0d0, .10d0,    1.e20, .0d0/                              
      data fam053 /                                                             
     &           16090.0d0, 1.0d0,16734.0d0, .9d0, 17377.0d0, .8d0,             
     &           18021.0d0, .70d0,18664.0d0, .6d0, 19308.0d0, .5d0,             
     &           19952.0d0, .40d0,20434.0d0, .3d0, 20917.0d0, .2d0,             
     &           21400.0d0, .10d0,    1.e20, .0d0/                              
c 2025 Schedule ITC p.2 table: single 80% row ends at 16,902
c (108% of 15,650, KRS 141.066(2)(c)2)
      data fam24/
     & 15060, 20440, 25820, 31200, 100,
     & 15662, 21258, 26853, 32448,  90,
     & 16265, 22075, 27886, 33696,  80,
     & 16867, 22893, 28918, 34944,  70,
     & 17470, 23710, 29951, 36192,  60,
     & 18072, 24528, 30984, 37440,  50,
     & 18674, 25346, 32017, 38688,  40,
     & 19126, 25959, 32791, 39624,  30,
     & 19578, 26572, 33566, 40560,  20,
     & 20030, 27185, 34341, 41496,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     5 15650, 21150, 26650, 32150, 100,
     & 16276, 21996, 27716, 33436,  90,
     & 16902, 22842, 28782, 34722,  80,
     & 17528, 23688, 29848, 36008,  70,
     & 18154, 24534, 30914, 37294,  60,
     & 18780, 25380, 31980, 38580,  50,
     & 19406, 26226, 33046, 39866,  40,
     & 19876, 26861, 33846, 40831,  30,
     & 20345, 27495, 34645, 41795,  20,
     & 20815, 28130, 35445, 42760,  10,
     &  1d20,  1d20,  1d20,  1d20,   0/     
     
      data fam054 /                                                             
     &           19350.0d0, 1.0d0,20124.0d0, .9d0, 20898.0d0, .8d0,             
     &           21672.0d0, .70d0,22446.0d0, .6d0, 23220.0d0, .5d0,             
     &           23994.0d0, .40d0,24575.0d0, .3d0, 25155.0d0, .2d0,             
     &           25736.0d0, .10d0,    1.e20, .0d0/                              
      data gap1 /                                                               
     &            9570.0d0,  0.d0, 9953.0d0, 11.d0, 10336.0d0, 20.d0,           
     &           10718.0d0, 29.d0,11101.0d0, 37.d0, 11484.0d0, 45.d0,           
     &           11867.0d0, 51.d0,12154.0d0, 58.d0, 12441.0d0, 64.d0,           
     &           12728.0d0, 69.d0,    1.e20, .0d0/                              
      data gap2 /                                                               
     &           12830.0d0,  0.d0,13343.0d0,  7.d0, 13856.0d0, 13.d0,           
     &           14370.0d0, 18.d0,14883.0d0, 22.d0, 15396.0d0, 24.d0,           
     &           15909.0d0, 26.d0,16294.0d0, 27.d0, 16679.0d0, 28.d0,           
     &           17064.0d0, 28.d0,    1.e20, .0d0/                              
      data gap3 /                                                               
     &           16090.0d0, 0.d0,16734.0d0, 3.d0, 17377.0d0, 6.d0,              
     &           18021.0d0, 6.d0,18664.0d0, 6.d0, 19308.0d0, 4.d0,              
     &           19952.0d0, 0.d0,20434.0d0, 0.d0, 20917.0d0, 0.d0,              
     &           21400.0d0, 0.d0,    1.e20, .0d0/                               
c Former IRC 128 (ERTA sec. 302). Kentucky retained the 1981
c Code for 1985. The $3,000/$6,000 limit applies before the 15%.
      i49=int(extnd(49))
      excli=0d0
      if(law.eq.1985) then
c Former section 128(c)(2) nets deductible interest only.
         qualint=merge(0d0,d(14),i49.eq.14)-c(236)
         excli=.15d0*twn(qualint,0d0,merge(6000d0,3000d0,
     &                                    d(2).eq.2d0))
      endif
c KRS 141.010(10)(f)-(g). Only prior years' federal payments
c and refunds count in 1990. Neither is an input. Report zero
c for the federal deduction in the verbose calculation too.
      iyr=int(d(101))
c Keep the existing year pairs for splitting unemployment.
      later=law.le.1986.and.iyr.gt.law.and.iyr.ge.1982
      samecode=law.le.1989.and.(iyr.eq.law.or.later.or.
     &         (law.ge.1987.and.in(iyr,1977,1989)))
c Replay income separately from the child care year pairs.
c Before 1977 Law60 uses different gain and loss rules.
      replay=iyr.ne.law.and.(law.le.1986.or.
     &       (law.le.1989.and.iyr.lt.1977))
      mst=int(d(2))
      adjint=0d0
      cgloss=0d0
      if(in(law,1987,1989).and..not.replay) then
c Kentucky excluded dividends only. Federal 1981 pooled them
c with interest. Restore the difference before testing losses.
         if(law.ge.1987.and.iyr.eq.1981) then
            div=merge(0d0,d(12)-eicdiv(),i49.eq.12)
            div=max(0d0,div-100d0*max(1d0,d(7)))
            adjint=div+merge(0d0,d(14),i49.eq.14)-c(4)
         endif
         gainlt=merge(0d0,d(70),i49.eq.70)
         gainst=merge(0d0,d(68),i49.eq.68)
         cgnet=gainlt+gainst
         if(cgnet.lt.0d0) then
c Former IRC 1211(b). Net first, then count half the remaining
c long-term loss. Law79's income limit precedes unemployment.
            cgloss=cgnet-.5d0*max(cgnet,min(0d0,gainlt))
            cap=3000d0
            if(mst.eq.3.or.mst.eq.6) cap=cap/2d0
            cgloss=max(cgloss,-cap)
            avail=c(65)+adjint
            if(iyr.ge.1987) avail=cleanfagi(d,c)+c(17)-c(6)
     &         -c(78)-c(79)-min(100d0*max(1d0,d(7)),
     &                          max(0d0,c(4)-eicdiv()))
c Limit the Kentucky loss before benefits.
            if(wcent(avail+cgloss,d).lt.0d0) samecode=.false.
            cgloss=max(cgloss,-max(0d0,avail))-c(6)
         endif
      endif
      if(law.eq.1990) then
         fedtax=0d0
      else
c KRS 141.010(8) allows only tax on section 63 taxable income.
c Exclude minimum tax and net investment income tax.
c Self-employment tax is already outside c(1), in every year.
         fedtax=max(0d0,c(1)-c(63)-c(70)-c(173))
      endif
c Only the tax deducted belongs to the federal year. Take
c income from Kentucky's year. For 1981 use the 1980 calculation,
c including its IRA limits. It taxes all interest and excludes
c $100 of dividends per person instead of pooling the two.
c The 1981 dividend rule is unverified. See ky-dividend-exclusion.md.
c Itemized deductions, c(30), and the care credit, c(53), stay
c with the federal year.
      if(replay) then
         past=d
         if(i49.ge.1.and.i49.le.252) past(i49)=0d0
c From 2003 d(176) lacks the $.001 that law79 takes off.
         if(iyr.ge.2003) past(176:177)=[past(12),0d0]
c Law79 counts negative earnings as a negative IRA deduction.
c Use other income in a slot option 49 will keep.
         short=min(0d0,past(11)+max(0d0,past(17)+past(211)
     &             +past(212)+past(214)+past(215)))
         past(11)=past(11)-short
         k=merge(23,19,i49.eq.19)
         past(k)=past(k)+short
         iyr=merge(1980,law,law.eq.1981)
         if(law.ge.1987) iyr=1985
         call nlaw(past,iyr)
         comnew([30,53,215])=c([30,53,215])
         c=comnew
      endif
      rt=0.                                                                     
      gapcr=0.d0
      famcr=0.d0
      gcred=0.d0
c     AGI                                                                       
      fagi=c(2)
      ui=c(78)
c Kentucky 1982-85 used the federal code of December 31, 1981,
c before Public Law 97-248, section 611, lowered these limits.
c For a different federal year c already holds the law79 replay.
      kyui=in(law,1982,1985).and.iyr.ge.1982.and.d(82).gt.0d0
     &     .and.i49.ne.82.and.(replay.or.mst.ne.6)
      if(kyui) then
         uitop=20000d0
         if(mst.eq.2) uitop=25000d0
         if(mst.eq.6) uitop=0d0
c Section 85 precedes taxable Social Security and disregards
c the two-earner deduction. Law79 already removed the mill.
         uibase=fagi-ui-c(79)+c(32)+d(82)
         if(iyr.le.1983) uibase=uibase+c(82)
         uiky=.5d0*max(0d0,uibase-uitop)
         uiky=min(d(82),uiky)
         fagi=fagi-ui+uiky
         ui=uiky
      endif
      stepfam=law.ge.2005.and.int(extnd(88)).gt.0
      cleanagi=in(law,2004,2013).or.stepfam
      dd=d
c nlaw restores option 49's input. Keep the federal pension in
c both Schedule M and splitagi (no separate c slot for pensions).
      if(i49.eq.20.or.i49.eq.72) dd(i49)=0d0
      if(i49.eq.82) then
         dd(82)=0d0
         dd(180)=0d0
      endif
c Income that option 49 leaves out of AGI isn't in a spouse's
c column either. d(17) includes the spouse's share, d(216).
c At 216 the total stays in AGI and the spouse keeps the share.
c The omission also applies when option 79 changes the year.
      if(mst.eq.2) then
         if(i49.eq.11) dd(85:86)=0d0
         if(i49.eq.17) dd(216)=0d0
         if(any(i49.eq.[17,211,212,214,215])) dd(i49)=0d0
      endif
      if(cleanagi) then
c Kentucky excludes taxable benefits. The family-size test also
c needs federal AGI before that subtraction (see 34nc.for).
         call kyncagi(d,c,fagi,exss,famscale,ui)
      endif
      if(in(law,2004,2013)) then
c With no sui header splitagi halves gross UI. law87 sees a
c zero spouse amount instead. Use both recipients' exclusions
c in the KY copy when the federal 2020 exclusion applies.
         if(mst.eq.2.and..not.uisplit.and.d(101).eq.2020
     &      .and.ui.lt.dd(82)) then
            shared=2d0*max(0d0,dd(82)/2d0-10200d0)
            exss=exss+(shared-ui)
            fagi=fagi+(shared-ui)
            ui=shared
         endif
      endif
c ky agi becomes more like fed agi in 1990                                      
c self-employed health ins deduction is an addition to federal agi              
      addit=d(124)                                                           
      subtra=d(22)                                                           
c Before 1977 federal AGI leaves deductible alimony on Schedule A.
c The 1987-89 replay already deducts it in AGI.
      if(law.ge.1990.and.iyr.lt.1977.and.i49.ne.62)
     &   subtra=subtra+d(62)
c KRS 141.010(10), Schedule M line 14 (2017). Deduct post-tax
c premiums even on standard returns. HB 487 repealed this and
c the Schedule A medical deduction in 2018.
      premium=0d0
      if(law.eq.1999) premium=.70d0*d(47)
      if(in(law,2000,2017)) premium=d(47)
      subtra=subtra+premium
      if(cleanagi) then
         agi=exss+addit-subtra
      else
         agi=fagi
c taxsim.for adds .001 even at zero. law79 (<=1986) and law87
c (2001-02) already remove it federally. Keep it out of the
c column incomes as well as the historical credit calculation.
         if((law.le.2003.or.mst.eq.2).and.iyr.ge.1987.and.
     &      iyr.ne.2001.and.iyr.ne.2002) agi=agi-min(.001d0,c(4))
         if(law.le.1989) agi=agi-fedtax-excli
         if(law.ge.1990) agi=agi+addit-subtra
      endif
c Form 461-K, lines 1-16, before the 2022 Code update.
      if(law.ge.2018) agi=agi+(old461(d,law,1d0)-c(226))
c 2009 KY has not adopted federal $2400 for unemployment                        
      if(law.eq.2009.or.law.eq.2020) agi=agi-ui+dd(82)
      agi = agi + c(235)
      if(law.ge.1984.and..not.cleanagi) agi=agi-c(79)
c KRS 141.010(3) kept the 1985 Code until 1990 (Ky. Acts
c 1986 ch. 459, 1990 ch. 476). Pre-1987 federal AGI already
c applies IRC 116; subtract it only when federal law is 1987+.
      divexc=0d0
      if(iyr.ge.1987.and.law.le.1989) then
         div=c(4)
         if(iyr.ne.2001.and.iyr.ne.2002) div=div-min(.001d0,c(4))
         divexc=twn(div,0d0,100d0*max(1d0,d(7)))
         agi=agi-divexc
      endif
c Kentucky had no two-earner deduction (former IRC 221) in
c 1987-89 either. Restore it when the federal year is 1982-86.
      if((law.ge.1982.and.law.le.1986).or.
     &   (in(law,1987,1989).and.in(iyr,1982,1986))) agi=agi+c(32)
c ira contributions are not subject to federal limits after 1986                
      if(law.ge.1987)agi=agi-max(d(29),0.0d0)
c The deduction of half of self-employment tax came with federal
c years from 1990. Kentucky's laws of 1987-89 don't have it.
      nohalf=in(law,1987,1989).and.iyr.ge.1990
      if(nohalf) then
         half=.5d0*c(175)
         if(int(extnd(87)).gt.0.and.iyr.le.2023) half=.5d0*d(43)
c In 2011 and 2012 federal income leaves c(214) out in any case.
         if(in(iyr,2011,2012)) half=c(214)
         agi=agi+half
      endif
c Retirement income exclusion                                                   
      retexc = 0.
      pension=dd(20)+dd(72)
      exclh=0d0
      excls=0d0
      if(law.ge.1995) then
c Schedule M: cap each recipient's private pension separately.
c Use splitagi's ownership estimate (55 is not an age test).
         call penalloc(d,pension,55,pent,pens)
         exclh=min(retire(law,1),retire(law,2)*pent)
         excls=min(retire(law,1),retire(law,2)*pens)
         retexc=exclh+excls
      endif
      agi = agi-retexc
c Kentucky used the 1985 Code in 1987-89. It left out 60% of a
c net long-term gain (former IRC 1202). Federal AGI through 1986
c already leaves out 50% through 1977 or 60% from 1978.
      cgexc=0d0
      uitax=ui
      if(.not.replay.and.law.le.1989.and.c(6).gt.0d0) then
c Former IRC 1202 nets short-term losses. NLaw restores
c inputs omitted federally by option 49.
        gainlt=merge(0d0,d(70),i49.eq.70)
        gainst=merge(0d0,d(68),i49.eq.68)
        cgpct=merge(.5d0,.6d0,law.eq.1977)
        if(iyr.le.1986) cgpct=cgpct-merge(.5d0,.6d0,iyr.le.1977)
        cgexc=cgpct*max(0d0,min(gainlt,gainlt+gainst))
        agi=agi-cgexc
      endif
      agi=agi+cgloss+adjint
      if(in(law,1987,1989)) then
c It taxed unemployment benefits up to half of income over $12,000
c ($18,000 joint), as law79 does for 1982-86 (former IRC 85).
c That holds beside every later federal year, and also when a
c loss uses up all income.
        kyui=iyr.ge.1977
        if(kyui.and..not.in(iyr,1982,1986).and.
     &     d(82).gt.0d0.and.i49.ne.82) then
          uitop=12000d0
          if(mst.eq.2) uitop=18000d0
          if(mst.eq.6) uitop=0d0
          uiky=.5d0*max(0d0,agi+fedtax-c(78)+d(82)-uitop)
          uitax=min(d(82),uiky)
          agi=agi-c(78)+uitax
        endif
      endif
c Deductions                                                                    
      stded = ded(law)
      if(law.ge.1982.and.law.le.1986) then                                      
        char=merge(0d0,d(58),i49.eq.58)+d(59)
        stded=stded+(min(char*ch(law,1),ch(law,2)))                              
      endif                                                                     
c Itemized Deduction                                                            
      iyr=int(d(101))
      cc=c
      if(law.le.2017) then                                                      
c Remove only the tax included federally. Option 49 can
c omit it. After the federal SALT cap, restore property taxes.
        sttax=merge(0d0,d(50),int(extnd(49)).eq.50)
        if(iyr.ge.1987) sttax=c(215)
        if(iyr.ge.2018) sttax=sttax
     &     -merge(0d0,d(51),int(extnd(49)).eq.51)
     &     -merge(0d0,d(54),int(extnd(49)).eq.54)
c Schedule A lines 1-4 use combined Kentucky AGI after
c Schedule M. In 1999 only 70% of premiums went on M.
c Keep the Kentucky amount for ky740's protected items too.
        if(law.ge.1999) then
           fedmed=c(230)
           if(iyr.lt.1977.and.c(30).gt.0d0) fedmed=c(20)
           pct=.075d0
           if(law.eq.2017.or.(law.ge.2014.and.d(9).lt.1))
     &        pct=.10d0
           cc(230)=max(0d0,(d(47)-premium)+d(48)+d(49)
     &                   -pct*max(0d0,agi))
           xitded=max(0d0,c(30)-fedmed-sttax)+cc(230)
        else
           xitded=max(0d0,c(30)-sttax)
        endif
        if(law.le.1989)then                                                     
c Kentucky deducted the expenses. c(254) is their amount up to
c earned income. Count children under 15 through 1988 (Public Law
c 92-178, section 210), then under 13 in 1989. Option 79 can
c put either age test beside a different federal cutoff.
c Keep the credit fallback for 1977-78 and the earlier
c mismatched pairs through 1986.
          child=0
          ytest=agi+fedtax
          if(law.ge.1987.or.(samecode.and.law.ge.1979))
     &       ytest=wcent(ytest,d)
          if(ytest.le.44600d0) then
            nkids=nfedcare(d)
            if(law.eq.1989) nkids=ndeplt(13,d)
            if(law.le.1988) nkids=max(nkids,count(d(243:252).gt.0d0
     &                      .and.d(243:252).lt.15d0))
            nkids=min(3,nkids)
            child=c(254)
c Use each earner's income before the federal SE deduction,
c including the special 2011-12 amounts. Restore option 49's
c omission before testing the cost and both earnings limits. At
c 85, 86, 180 and 216 each spouse keeps the share. The federal
c c(254) leaves it out, so don't use that beside any federal year.
            if(nohalf.or.any(i49.eq.[85,86,180,216])) then
               past=dd
               if(i49.ge.1.and.i49.le.252.and.
     &            all(i49.ne.[85,86,180,216])) past(i49)=0d0
               child=max(0d0,min(past(64),careearn(past)))
            endif
            if(mst.eq.3.or.mst.eq.6) child=0
            if(law.le.1978.or.(law.le.1986.and..not.samecode)) then
              nkids=min(3,int(d(8)))
              child=c(53)
            endif
            if(nkids.le.0) child=0
            child=min(1200d0*(nkids+1),child)
            if(ytest.gt.35000d0)
     &         child=max(0d0,child-(ytest-35000d0)/2d0)
          endif                                                                 
          xitded=xitded+child                                                   
        endif                                                                   
      else if(law.ge.2018) then                                                 
        xitded=merge(0d0,d(56),i49.eq.56)+kygift(d,agi)
     &        +merge(0d0,d(66),i49.eq.66)
c Form 740 Schedule A restored Form 4952 interest in 2019.
        if(law.ge.2019) xitded=xitded+c(236)
      endif                                                                     
      agih=0d0
      agiw=0d0
      if(mst.eq.2.and.agi.gt.0d0) then
c Kentucky 2009 restores gross UI. Otherwise give splitagi
c the taxable total and the spouse's own taxable amount.
         if(in(law,2004,2013).and.law.ne.2009) then
            if(d(101).le.1986) then
c The historical worksheet taxes part of household UI. Prorate
c that taxable share by each spouse's gross benefits (convention:
c equal halves without a spouse header; symmetric under exchange).
               if(uisplit.and.dd(82).gt.0d0) then
                  dd(180)=ui*(dd(180)/dd(82))
               else
                  dd(180)=.5d0*ui
               endif
            else
c With sui the primary receives the balance, including any
c excess in the federal 2009 household total (issue 479).
               uiexcl=0d0
               if(d(101).eq.2009.and.extnd(44).eq.0d0)
     &            uiexcl=2400d0
               if(d(101).eq.2020.and.ui.lt.dd(82))
     &            uiexcl=10200d0
               dd(180)=min(ui,max(0d0,dd(180)-uiexcl))
            endif
            dd(82)=ui
         endif
c Schedule M has already removed taxable benefits. Do not
c add them to pensions and subtract them again in each column.
         if(law.ge.1984) cc(79)=0d0
c Federal AGI leaves out half of self-employment tax only from
c 1990, so splitagi must not take it off a spouse's column.
         if(law.le.1989) then
            cc(209:210)=0d0
            cc(251:252)=0d0
         endif
c Give each spouse the taxable part of their own unemployment
c benefits, as the worksheet above does for 2004-13.
c So too with any other federal year before 1990, if the input says
c whose the pay is. Kentucky's 2009 and 2020 add the pay back.
         uipart=d(101).lt.1990d0.and..not.in(law,2004,2013).and.
     &      law.ne.2020.and..not.uiopen(d)
         if((samecode.or.kyui.or.replay.or.uipart).and.
     &      dd(82).gt.0d0) then
            dd(180)=uitax*(dd(180)/dd(82))
            dd(82)=uitax
         endif
         call splitagi(agi,exclh,excls,dd,cc,agih,agiw)
      endif

      scale=0d0
      if(law.le.2004) then
c NLaw restores option 49's omitted slot before the state runs.
c Match its income inputs without changing the return. The wage
c and SE totals were formed before the omission (taxsim.for).
        gross=d
        i49=int(extnd(49))
        if(i49.ge.1.and.i49.le.255) gross(i49)=0d0
        iyr=int(d(101))
c A joint wage trial adds a share to each original wage. Either
c share can nearly cancel its wage before the two are summed.
        if(i49.ne.11) scale=abs(x(11))+abs(x(12))
     &       +abs(d(85)-x(11))+abs(d(86)-x(12))
c The 1981 pool contributes nothing at its floor. Keep the two
c inputs when negative interest offsets a taxable dividend.
        if(iyr.eq.1981.and.c(4).gt.0d0.and.gross(14).lt.0d0) then
           div=gross(176)+gross(177)
           if(div.le.0d0) div=gross(12)
           scale=scale+abs(div-.001d0)+abs(gross(14))
        else
           scale=scale+abs(c(4)-min(.001d0,c(4)))
           if(iyr.ne.1981) scale=scale+abs(gross(14))
        endif
c Schedule D. Compare the loss before the dollar and income
c limits with the amount actually allowed, c(6). Law79 halves
c a net long-term loss before applying either limit.
        capnet=c(5)
        if(in(iyr,1977,1986).and.capnet.lt.0d0
     &       .and.gross(70).lt.0d0)
     &       capnet=capnet-.5d0*max(capnet,gross(70))
        if(capnet.lt.c(6).or.(iyr.le.1986.and.
     &       gross(68)*gross(70).ge.0d0)) then
           scale=scale+abs(c(6))
        else
           scale=scale+abs(gross(68))+abs(gross(70))
           if(iyr.ge.1997) scale=scale+abs(gross(18))
        endif
c Before 1987 capital gain distributions enter separately.
        if(iyr.le.1986) scale=scale+
     &       merge(.5d0,.4d0,iyr.le.1977)*abs(gross(18))
        scale=scale+abs(gross(19))+abs(gross(20))
     &       +abs(gross(22))+abs(gross(23))+abs(gross(24))
     &       +abs(gross(72))+abs(gross(224))
c Form 461. Recover the allowed loss using the disallowed
c amount in c(226). Both law87 and law24 cap d17 and Schedule E.
        schedc=abs(gross(211))+abs(gross(212))
     &        +abs(gross(214))+abs(gross(215))
        if(i49.ne.21)
     &       scale=scale+abs(x(18))+abs(d(21)-x(18))
        if(iyr.ge.2021.and.c(226).gt.0d0) then
           business=gross(17)+gross(211)+gross(214)
     &             +gross(212)+gross(215)+c(8)
           scale=scale+abs(business+c(226))
        else
           if(i49.ne.17) scale=scale+abs(x(53))+abs(x(54))
     &        +abs(d(17)-(x(53)+x(54)))
           scale=scale+schedc
c Option 86 substitutes the Schedule E total from 1987 on.
           if(iyr.ge.1987.and.extnd(86).gt.0d0) then
              scale=scale+abs(c(8))
           else
c Option 89 also folded the two remapped inputs into d(79).
              if(extnd(89).gt.0d0.and.i49.ne.79) then
                 gross(79)=d(79)-x(17)-x(3)-x(23)
                 scale=scale+abs(x(17))+abs(x(3))+abs(x(23))
              endif
              if(iyr.ge.1987) gross(73)=c(151)
              scale=scale+abs(gross(73))+abs(gross(74))
     &             +abs(gross(75))+abs(gross(77))+abs(gross(79))
     &             +abs(gross(213))
              if(iyr.ge.1977) scale=scale+abs(gross(76))
     &             +abs(gross(78))
           endif
        endif
c The 2020 nonitemizer gift is the only AGI deduction outside
c c(17). Use the amount taken. Law87 can reset the itemizing
c flag after computing AGI (lines 703-706 and 872-877).
        if(iyr.eq.2020.and.gross(58).gt.0d0)
     &       scale=scale+max(0d0,c(65)-c(17)-c(2))
c Count actual federal adjustments and taxable UI; taxable Social
c Security enters and leaves AGI only through 2003 (2004 uses exss).
        scale=scale+abs(c(17))
        if(law.le.2003) then
           scale=scale+abs(c(78))+abs(c(79))
        else
           scale=scale+abs(ui)
        endif
        if(law.le.1989) scale=scale+fedtax+divexc
        if(law.eq.1985) scale=scale+abs(excli)
        if(law.ge.1987) scale=scale+max(d(29),0d0)+cgexc
        if(law.ge.1990) scale=scale+abs(addit)+abs(subtra)
        scale=scale+abs(retexc)
c The credit uses AGI. Only the bracket uses the deduction
c actually taken, never the expenses or sales-tax table inputs.
        tol=64d0*epsilon(agi)*scale
      endif
      call ky740(d,cc,law,ded(law),agih,agiw,scale,statax)
      lowcrd=0d0
      chcr=0d0
      credit=0d0
      if(law.le.1989) then
         if(law.ge.1984.and.law.le.1986) credit=min(d(38),1500d0)
         statax=max(statax-credit,0d0)
         credit=credit+gcred
      else
c KRS 141.067. Through 2018 Form 740 uses the tentative care
c credit (Form 2441 line 9 in 2013). Preserve the December 2006
c Code eligibility test in 2009-13. Law79 puts it in c(53).
         if(law.le.2018) then
            fedcare=c(176)
            if(in(law,2009,2013)) fedcare=c(245)
            if(iyr.le.1986) fedcare=c(53)
            chcr=.2d0*fedcare
         else if(law.eq.2021) then
c Form 2441-K lines 3-12. Kentucky kept the pre-ARPA caps,
c rates and tax limit. c(204) includes the earned income test.
            cost=min(c(204),3000d0*min(2,nfedcare(d)))
            base=cleanfagi(d,c)
            if(stepfam) then
               pct=cdccrate(2020,base,childtol(d,c,law,.false.,0d0))
            else
               pct=max(.20d0,.35d0-max(0d0,base-15000d0)/200000d0)
            endif
            pct=pct*max(0d0,1d0-extnd(57))
            if(extnd(73).gt.0d0) pct=0d0
            avail=max(0d0,c(52)+c(70)-d(34))
            chcr=.2d0*min(avail,cost*pct)
         else
c Form 740 switched to the limited credit (line 11) in 2019.
            chcr=min(max(0d0,c(52)+c(63)),c(53)*.2d0)
         endif
c Low Income Credit
c KRS 141.010 excludes nontaxable assistance from both AGIs.
         num=kyfsize(d,law)
         aid=0d0
         if(keepaid(d,law,num)) aid=d(41)
         agimod=max(fagi+aid,agi)
         if(in(law,2005,2015)) then
            fpl=poverty(1,law)+(num-1)*poverty(2,law)
         elseif(law.ge.2016) then
            fpl=povertf(law,num-1)
         endif
         if(law.ge.1990.and.law.le.2004) then                                    
c KRS 141.066(2)(c) includes the upper end of each band.
             if(agi.le.5000d0+tol) then
                lowcrd=statax
             else if(agi.le.10000d0+tol) then
                lowcrd=statax*.5d0
             else if(agi.le.15000d0+tol) then
                lowcrd=statax*.25d0
             else if(agi.le.20000d0+tol) then
                lowcrd=statax*.15d0
             else if(agi.le.25000d0+tol) then
                lowcrd=statax*.05d0
             endif
             credit=chcr+lowcrd                                                 
             statax=max(statax-credit,0.0d0)
             credit = credit + gcred                                            
         elseif(stepfam) then
c Use the annual Form 740 dollar limits, rounded once. Scaling
c the 2005 table can put a return in the next lower credit band.
             tol=64d0*epsilon(agi)*(famscale+abs(c(79))
     &           +abs(aid)+abs(addit)+abs(subtra)+abs(retexc))
             do ii=1,10
                if(agimod-nint(fpl*band(ii)/100d0).le.tol) then
                   famcr=statax*((11-ii)/10d0)
c The 2019-20 Schedule ITC gives both credits in this row.
                   if(in(law,2019,2020)) then
                      if(num.eq.1) gapcr=gap1(2,ii)
                      if(num.eq.2) gapcr=gap2(2,ii)
                      if(num.eq.3) gapcr=gap3(2,ii)
                   endif
                   exit
                endif
             enddo
             credit=credit+famcr+chcr+gcred+gapcr
             statax=max(0d0,statax-famcr-chcr-gapcr)
         elseif(in(law,2005,2023)) then
c Family Size Credit and Personal tax credit 2005+                             
c You may qualify for the Family Size Tax Credit even if you are claimed as a de
             famcr = 0.                                                         
             perc = 0.                       
             if(num.eq.1) perc=tablki(fam051,11,agimod/aiff1(law),d)         
             if(num.eq.2) perc=tablki(fam052,11,agimod/aiff2(law),d)         
             if(num.eq.3) perc=tablki(fam053,11,agimod/aiff3(law),d)         
             if(num.ge.4) perc=tablki(fam054,11,agimod/aiff4(law),d)
c The scaled table approximates the annual limits. End the
c interpolation at the inclusive Schedule ITC dollar amount.
             cap=nint(fpl*133d0/100d0)
             tested=wcent(agimod,d)
             if(tested.gt.cap) then
                perc=0d0
             elseif(tested.eq.cap.or.perc.eq.0d0) then
                perc=.1d0
             endif
             famcr = statax * perc
c 2019-2020 Income Gap Tax Credit for taxpayers who are eligible for Family tax 
c and have family size of three or less                                         
             gapcr = 0.d0                                                       
             if(in(law,2019,2020).and.famcr.gt.0d0) then
                if(num.eq.1) gapcr=tablki(gap1,11,agimod/aiff1(law),d)
                if(num.eq.2) gapcr=tablki(gap2,11,agimod/aiff2(law),d)
                if(num.eq.3) gapcr=tablki(gap3,11,agimod/aiff3(law),d)
c Between the scaled table's top and the annual limit, keep the
c last row's credit, as perc does above.
                if(gapcr.eq.0d0.and.agimod.gt.1.27d0*fpl) then
                   if(num.eq.1) gapcr=gap1(2,10)
                   if(num.eq.2) gapcr=gap2(2,10)
                endif
             endif
             credit=credit+famcr+chcr+gcred+gapcr
             statax=max(0d0,statax-famcr-chcr-gapcr)
         elseif(law.ge.2024) then
             do ii=1,11
                fam(1,ii)=fam24(num,ii,law)
                fam(2,ii)=fam24(5,ii,law)
             enddo
             if(agi.gt.fam(1,10)) then 
                famcr=0d0
             else
                famcr=.01*tablki(fam,11,c(2),d)*statax
             endif
             credit = credit + famcr + chcr + gcred + gapcr                     
             statax = max(0.0d0,statax - famcr - chcr)
         endif                                                                   
      endif
      ylow=gapcr+famcr+gcred
      rebate=0.
      return                                                                    
      end

c Form 740 lines 9-12. Compare joint and combined returns after
c personal credits, before the household income and care credits.
      subroutine ky740(d,c,law,base,agih,agiw,scale,statax)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension tab(2,5),tab05(2,6),rate(2018:2025)
      common /psubr/ dummy(13),extnd(0:100)
      integer limit(1991:2017)
      double precision itemh,itemw
      integer method
      data tab/3000,2,4000,3,5000,4,8000,5,1d20,6/
      data tab05/3000,2,4000,3,5000,4,8000,5,75000,5.8d0,1d20,6/
      data rate/5*.05d0,.045d0,2*.04d0/
c Schedule A Part II. Joint thresholds in dollars. No limitation
c in 2010-12 (Kentucky Tax Alert, July 2013) or from 2018.
      data limit/100000,105250,108450,111800,114700,117950,
     & 121200,124500,126600,128950,132950,137300,139500,142700,
     & 145950,150500,156400,159950,166800,3*0,
     & 178150,181150,184000,184850,186350/

      raw=xitded
      threshold=0d0
      if(law.ge.1991.and.law.le.2017) threshold=limit(law)
      factor=1d0
      if(law.eq.2006.or.law.eq.2007) factor=2d0/3d0
      if(law.eq.2008.or.law.eq.2009) factor=1d0/3d0
c Law87 c(35) excludes medical, investment interest, casualty
c and gambling losses from the 80% base. As in c(30), remove
c the federal deduction for state income or sales tax.
      subject=raw
      if(threshold.gt.0d0) then
         if(d(101).ge.1991.and.d(101).le.2017) then
            subject=twn(c(35)-c(215),0d0,raw)
         else
c Option 79 can select a federal year without a Pease worksheet.
            subject=max(0d0,raw-c(230)-c(236))
         endif
      endif

c A joint return takes one standard deduction or the limited
c household items. Separate returns use half the threshold.
      if(d(2).eq.3.or.d(2).eq.6) threshold=threshold/2d0
      xitded=schedulea(agi,1d0)
      taxinc=max(0d0,agi-max(stded,xitded))
c Start with the joint bracket. The marginal pass recomputes
c the whole election to measure srate.
      call bracket(taxinc,taxbc,rt)
c KRS 141.020 and 103 KAR 17:070. Each exemption is worth $20
c through 2013, $10 through 2017. Extra $40 for age or blindness.
      per=20d0
      if(law.ge.2014) per=10d0
      if(law.ge.2018) per=0d0
c Form 740, Section B, 1(a). Check Regular even if claimed
c on a parent's return. See also 2013 Ky. Acts ch. 119 sec. 16.
c https://apps.legislature.ky.gov/law/acts/13RS/actsmas.pdf#page=605
      gcred=per*(max(1d0,d(7))+d(8))+40d0*(d(9)+d(10))
      statax=max(0d0,taxbc-gcred)
      if(d(2).ne.2.or.agi.le.0d0) return

c Schedule A Parts I and II. CSV expenses are pooled. Use signed
c column AGI, bounding each share to keep the pool intact when
c one spouse has a loss. Apply the limit after apportionment.
      threshold=threshold/2d0
      itemh=schedulea(agih,twn(agih/agi,0d0,1d0))
      itemw=schedulea(agiw,twn(agiw/agi,0d0,1d0))
c KRS 141.081(4). Both columns take the standard deduction or
c both itemize. A larger total deduction can give a higher tax.
      do method=1,2
         if(method.eq.1) then
            taxableh=max(0d0,agih-base)
            taxablew=max(0d0,agiw-base)
         else
            if(itemh.le.base.and.itemw.le.base) exit
            taxableh=max(0d0,agih-itemh)
            taxablew=max(0d0,agiw-itemw)
         endif
         call bracket(taxableh,grossh,rh)
         call bracket(taxablew,grossw,rw)
         gross=grossh+grossw
c At a flat rate multiply once. Transferring a cent between
c columns must not change tax when both stay in the same band.
         if(law.ge.2018) gross=rate(law)*(taxableh+taxablew)
         credh=per
         credw=per
         if(d(205).ge.65d0) credh=credh+40d0
         if(d(206).ge.65d0) credw=credw+40d0
c Dependents may go in either column. A spouse's own unused
c credit cannot transfer to the other column.
         used=0d0
         do i=0,merge(int(d(8)),0,per.gt.0d0)
            used=max(used,min(grossh,credh+per*i)
     &              +min(grossw,credw+per*(d(8)-i)))
         enddo
         combined=max(0d0,gross-used)
c Prefer joint on numerical ties, then combined standard.
         tol=64d0*epsilon(1d0)*max(1d0,taxbc,gross,
     &                          .06d0*(abs(agih)+abs(agiw)))
         if(statax-combined.gt.tol) then
            statax=combined
            taxinh=taxableh
            taxinw=taxablew
            taxinc=taxinh+taxinw
c As in LOOK's separate calculation, report the higher bracket.
            rt=max(rh,rw)
            stath=grossh
            statw=grossw
            taxbc=gross
            gcred=taxbc-statax
            xitded=itemh+itemw
         endif
      enddo

      contains
      double precision function schedulea(income,share)
      double precision income,share
      schedulea=share*raw
      if(threshold.gt.0d0.and.income.gt.threshold) then
         schedulea=schedulea-factor*min(.8d0*share*subject,
     &             .03d0*(income-threshold))
      endif
      end function schedulea

      subroutine bracket(amount,tax,br)
      double precision amount,tax,br
      integer j,n
      if(law.le.2004) then
         call look(tab,amount,5,n,tax,1d0,0d0,br,d)
c LOOK uses the upper rate at an exact bracket edge.
         brktol=64d0*epsilon(1d0)*(scale+abs(max(stded,xitded)))
         do j=1,4
            if(abs(amount-tab(1,j)).le.brktol)
     &         br=tab(2,j+1)/100d0
         enddo
      else if(law.le.2017) then
         call look(tab05,amount,6,n,tax,1d0,0d0,br,d)
c Sharing fractional dollars can put an exact column boundary
c just below the next bracket, including the $75,000 break.
         if(d(2).eq.2d0) then
            brktol=64d0*epsilon(1d0)*(abs(agih)+abs(agiw)
     &             +abs(max(stded,xitded)))
            do j=1,5
               if(abs(amount-tab05(1,j)).le.brktol)
     &            br=tab05(2,j+1)/100d0
            enddo
         endif
      else
         br=rate(law)
         tax=br*amount
c Removing the dividend marker exposes exact half-cent ties.
         if(int(extnd(49)).eq.12.and.tax.gt.0d0) tax=rndup(tax)
      endif
      end subroutine bracket
      end

      logical function keepaid(d,law,num)
c True if the family or the income for the credit isn't sure. Then
c the assistance stays in the test. Only students and the disabled
c count from 19 on, and the input doesn't show who they are. Nor
c does it show the income of a separate filer's spouse, which counts
c if they live together. From 2014 a child must be younger than the
c filer, so a dependent of 18 needs a filer's age above 18.
      implicit none
      integer law,num,mst,ndeplt,nyoungky
      double precision d(255),x(55),older,other
      logical isexe,agevars,depvars,ispuf
      common/xcom/x
      common/comexe/isexe,agevars,depvars,ispuf
      mst=int(d(2))
c Status 66 is a separate return that can come here as a head.
      keepaid=mst.eq.3.or.mst.eq.6.or.d(3).eq.2d0.or.x(4).eq.66d0.or.
     &   min(4,nyoungky(d)+max(1,int(d(7)))).lt.num
      if(keepaid.or.law.lt.2014.or.num.le.max(1,int(d(7)))) return
c On a joint return one spouse who is older is enough. If an age is
c missing, the one that is there has to show it.
      older=x(5)
      other=x(6)
      if(ispuf) older=d(205)
      if(ispuf) other=d(206)
      if(mst.ne.2) other=older
      if(max(older,other).ge.19d0) return
      if(agevars) then
         if(min(older,other).gt.0d0) return
         older=max(older,other)
         if(older.le.0d0.or.older.gt.18d0) older=18d0
         keepaid=ndeplt(int(older),d).lt.ndeplt(19,d)
      else
         keepaid=.true.
      endif
      end

      integer function nyoungky(d)
c Dependents who are surely under 19: by age, by dep18, or else at
c least as many as the narrower counts say.
      implicit none
      double precision d(255)
      integer ndeplt
      logical isexe,agevars,depvars,ispuf,has6,has13,has17,has18
      common/comexe/isexe,agevars,depvars,ispuf
      common/depcols/has6,has13,has17,has18
      if(agevars.or.has18) then
         nyoungky=ndeplt(19,d)
      elseif(depvars) then
         nyoungky=int(max(d(210),d(207),d(208)))
      else
         nyoungky=0
      endif
      end

      integer function kyfsize(d,law)
c KRS 141.066(1)(b). Keep the under-24 student estimate.
c Kentucky adopted the IRC 152(c)(3) relative-age test in 2014.
      implicit none
      integer law,nkids,ndeplt
      double precision d(255),x(55),primary,spouse,cap
      logical isexe,agevars,depvars,ispuf
      common/xcom/x
      common/comexe/isexe,agevars,depvars,ispuf
      if(agevars.and.law.ge.2014) then
         if(ispuf) then
            primary=d(205)
            spouse=d(206)
         else
c Use supplied ages before taxsim.for defaults the spouse to 40.
            primary=x(5)
            spouse=x(6)
         endif
         cap=24d0
         if(d(2).ne.2) spouse=primary
         if(primary.gt.0d0.and.spouse.gt.0d0)
     &      cap=min(cap,max(primary,spouse))
c The federal age array raises excluded children to at least 19,
c which would still pass the student test. Use original ages.
         nkids=count(d(243:252).gt.0d0.and.d(243:252).lt.cap)
      else
         nkids=ndeplt(24,d)
      endif
c Schedule ITC, section C. A dependent still counts as a filer.
      kyfsize=min(4,nkids+max(1,int(d(7))))
      end

c Gifts from 2018, limited by Kentucky AGI (Schedule A:
c "60 percent of Kentucky Adjusted Gross Income"). The 2020 Form
c 740 packet, p. 1, doesn't adopt the federal election to deduct
c cash up to all of AGI.
      double precision function kygift(d,agi)
      implicit none
      double precision d(255),agi,cash,asset,pc1,pc2
      call stategifts(d,cash,asset)
      call giftlimit(max(0d0,agi),cash,asset,pc1,pc2)
      kygift=cash+asset
      end

      subroutine kytax(d,c,statax,law)
      implicit double precision (A-H,O-Z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call kytax77(d,c,statax,law)
      else
         call kytax22(d,c,statax,law)
      endif
      return
      end

      subroutine kytax22(d,c,statax,law)                                  
c str 8nov2024 provided 2024 stded and rate. aif* generated from fed 
      implicit double precision (A-H,O-Z)                                       
      double precision kygift
      parameter(last=2025,las=1)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      dimension d(255),c(255)                                           
      double precision lowcrd                                            
      dimension vui(255)
      dimension ded(2022:last),dd(255),cc(255)
      dimension fam22(5,11,2022:last),fam(2,11)
      data ded/                                                                 
     2  2770.d0,  2980d0,   3160d0,   3270/                                                      

c 2025 Schedule ITC p.2 table: single 80% row ends at 16,902
c (108% of 15,650, KRS 141.066(3)(c))
      data fam22/
     2 13590, 18310, 23030, 27750, 100,
     & 14134, 19042, 23951, 28860,  90,
     & 14677, 19775, 24872, 29970,  80,
     & 15221, 20507, 25794, 31080,  70,
     & 15764, 21240, 26715, 32190,  60,
     & 16308, 21972, 27636, 33300,  50,
     & 16852, 22704, 28557, 34410,  40,
     & 17259, 23254, 29248, 35243,  30,
     & 17667, 23803, 29939, 36075,  20,
     & 18075, 24352, 30630, 36908,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     3 14580, 19720, 24860, 30000, 100,
     & 15163, 20509, 25854, 31200,  90,
     & 15746, 21298, 26849, 32400,  80,
     & 16330, 22086, 27843, 33600,  70,
     & 16913, 22875, 28838, 34800,  60,
     & 17496, 23664, 29832, 36000,  50,
     & 18079, 24453, 30826, 37200,  40,
     & 18517, 25044, 31572, 38100,  30,
     & 18954, 25636, 32318, 39000,  20,
     & 19391, 26228, 33064, 39900,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     4 15060, 20440, 25820, 31200, 100,
     & 15662, 21258, 26853, 32448,  90,
     & 16265, 22075, 27886, 33696,  80,
     & 16867, 22893, 28918, 34944,  70,
     & 17470, 23710, 29951, 36192,  60,
     & 18072, 24528, 30984, 37440,  50,
     & 18674, 25346, 32017, 38688,  40,
     & 19126, 25959, 32791, 39624,  30,
     & 19578, 26572, 33566, 40560,  20,
     & 20030, 27185, 34341, 41496,  10,
     &  1d20,  1d20,  1d20,  1d20,   0,     
     5 15650, 21150, 26650, 32150, 100,
     & 16276, 21996, 27716, 33436,  90,
     & 16902, 22842, 28782, 34722,  80,
     & 17528, 23688, 29848, 36008,  70,
     & 18154, 24534, 30914, 37294,  60,
     & 18780, 25380, 31980, 38580,  50,
     & 19406, 26226, 33046, 39866,  40,
     & 19876, 26861, 33846, 40831,  30,
     & 20345, 27495, 34645, 41795,  20,
     & 20815, 28130, 35445, 42760,  10,
     &  1d20,  1d20,  1d20,  1d20,   0/     
     
c nlaw restores the input that option 49 omitted federally.
      fed(i)=merge(0d0,d(i),i.eq.int(extnd(49)))
      fedabs(i)=abs(fed(i))

      fedtax=max(0.0d0,c(1)-c(175)-                                   
     & max(0.0d0,c(70)-c(28)))                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      famcr=0d0
c     AGI                                                                       
      addit=d(124)                                                           
      subtra=d(22)                                                           
c Deduct qualifying alimony omitted from pre-1977 federal AGI.
      if(d(101).lt.1977d0) subtra=subtra+fed(62)
      agi=c(2)+addit-subtra+c(235)
      agi=agi-c(79)
      agi=agi-max(d(29),0.0d0)
      fagi=c(2)+d(41)      

c Retirement income exclusion                                                   
      dd=d
      dd(20)=fed(20)
      dd(72)=fed(72)
c Give splitagi the same earnings and benefits as federal AGI.
      i49=int(extnd(49))
      if(i49.eq.11) dd(85:86)=0d0
      if(i49.eq.17) dd(216)=0d0
      if(i49.eq.82) dd(180)=0d0
      if(any(i49.eq.[17,82,211,212,214,215])) dd(i49)=0d0
      if(mst.eq.2) then
         iyr=int(d(101))
         if(iyr.ge.1987.and.iyr.ne.2001.and.iyr.ne.2002)
     &      agi=agi-min(.001d0,c(4))
      endif
      pension=dd(20)+dd(72)
      call penalloc(d,pension,55,penta,pensa)
      pentd=min(31110d0,penta)
      pensd=min(31110d0,pensa)
      retexc=pentd+pensd
      agi = agi-retexc

c Deductions                                                                    
      stded = ded(law)

c Itemized Deduction                                                            
      xitded=fed(56)+c(236)+kygift(d,agi)+fed(66)
      agih=0d0
      agiw=0d0
      if(mst.eq.2.and.agi.gt.0d0) then
         cc=c
         cc(79)=0d0
         call uiowned(dd,c,vui)
         call splitagi(agi,pentd,pensd,vui,cc,agih,agiw)
      endif
      call ky740(d,c,law,ded(law),agih,agiw,0d0,statax)
      lowcrd = 0.                                      
      chcr = 0.                                                                 
      credit = 0.                                                               

c Child Care Credit
      chcr = min(max(0d0,c(52)+c(63)),c(53)*.2)
c Schedule ITC, section C. A dependent still counts as a filer.
      num=kyfsize(d,law)
c Family Size Credit
      do ii=1,11
         fam(1,ii)=fam22(num,ii,law)
         fam(2,ii)=fam22(5,ii,law)
      enddo
      if(d(105).gt.0.or.int(extnd(88)).gt.0) then
c 740 instructions, modified gross income worksheet. No separate
c municipal bond or lump-sum distribution input. Remove TAXSIM's
c dividend unless option 49 has already excluded dividends.
         i49=int(extnd(49))
         agimod=max(c(2),agi)
         if(i49.ne.12) agimod=agimod-.001d0
c law24 adds back the disallowed loss after summing income.
c Apply that offset inside Form 461 for the credit comparison.
         if(d(101).ge.2024.and.c(226).gt.0) then
            allowed=c(239)+c(226)+min(0d0,c(151))
            divs=c(4)
            if(i49.ne.12) divs=divs-.001d0
            other=fed(21)
            agimod=fed(11)+divs+fed(14)+fed(20)+fed(23)+fed(72)
     &            +c(6)+other+fed(24)+fed(19)+fed(224)
     &            +allowed-c(17)+fed(22)+c(78)+c(79)
     &            +max(0d0,agi-c(2))
         endif
c Schedule ITC section C includes each upper endpoint. Allow
c for offsetting AGI components, including business losses.
c Federal wages and SE use totals formed before option 49.
         wages=0d0
         if(i49.ne.11) wages=abs(d(85))+abs(d(86))
         schedc=fedabs(211)+fedabs(212)+fedabs(214)+fedabs(215)
         if(i49.ne.17) schedc=schedc+abs(d(17)-d(216))+abs(d(216))
c Schedule E uses the allowed rental amount. Option 86
c supplies the total instead. Under 89, the two amounts folded
c into 79 survive there even if 49 clears one on Schedule C.
         business=schedc+abs(c(8))
         if(extnd(86).le.0) then
            business=schedc+abs(c(151))+fedabs(74)+fedabs(75)
     &              +fedabs(76)+fedabs(77)+fedabs(78)+fedabs(213)
            if(i49.ne.79) then
               other=d(79)
               if(extnd(89).gt.0) then
                  other=other-d(211)-d(212)
                  if(i49.eq.211.or.i49.eq.212)
     &               business=business+abs(d(i49))
               endif
               business=business+abs(other)
            endif
         endif
c Only the allowed loss and subsequent rent reach this sum.
         separate=fedabs(21)
         if(c(226).gt.0) then
            business=abs(c(239)+c(226))+max(0d0,-c(151))
         endif
         gains=fedabs(68)+fedabs(70)+fedabs(18)
         if(c(5).lt.c(6)) gains=abs(c(6))
         scale=wages+business+gains+fedabs(14)+fedabs(19)
     &        +fedabs(20)+separate+fedabs(23)+fedabs(24)
     &        +fedabs(72)+fedabs(224)+abs(c(17))
         if(i49.ne.12) scale=scale+abs(c(4)-.001d0)
         scale=scale+fedabs(22)+abs(c(78))+abs(c(79))
c Count state adjustments only when state AGI wins the maximum.
         if(agi.gt.c(2)) scale=scale+abs(addit)+abs(subtra)
     &        +max(d(29),0d0)+abs(retexc)
         tol=64d0*epsilon(1d0)*scale
         if(int(extnd(88)).gt.0) then
            do ii=1,10
               if(agimod-fam(1,ii).le.tol) then
                  famcr=statax*fam(2,ii)/100d0
                  exit
               endif
            enddo
         else
c Use the usual tablki interpolation at the corrected income.
c Resolve numerical ties before its strict endpoint test.
            do ii=1,10
               if(abs(agimod-fam(1,ii)).le.tol) then
                  agimod=fam(1,ii)
                  exit
               endif
            enddo
            if(agimod.eq.fam(1,10)) then
               famcr=.1d0*statax
            else
               famcr=.01d0*tablki(fam,11,agimod,d)*statax
            endif
         endif
      elseif(wcent(max(agi,c(2)),d).gt.fam(1,10)) then
         famcr=0d0
      elseif(max(c(2),agi).ge.fam(1,10)) then
         famcr=.1d0*statax
      else
         famcr=.01*tablki(fam,11,max(c(2),agi),d)*statax
      endif
      statax=max(0d0,statax-famcr-chcr)
      gcred=gcred+famcr
      credit=chcr+gcred
      rebate=0.
      return                                                                    
      end                                                                       
