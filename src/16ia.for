       double precision function amt_ia(xitded,stded,taxinc,ptax,btax,
     &                                 alt1,alt2,rate,room)
      implicit double precision (A-H,O-Z)
      if(xitded.gt.stded) then
         ainc = taxinc + ptax
      else
         ainc = taxinc
      endif
      if(ainc.gt.alt2) then
         exc = max(0.0d0,alt1-0.25*(ainc-alt2))
      else
         exc = alt1
      endif
      tentative=max(0d0,rate*(ainc-exc))
      room=max(0d0,btax-tentative)
      amt_ia=max(0d0,tentative-btax)
      return
      end
      subroutine iatax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)
      common/oneage/lone
      parameter(last=2024)                                       
      common/nreccom/nrec
      common/mrhc/mrh
      common/trate/trate(1960:last)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension tab(2,13),tab87(2,9),tab98(2,9),tab19(2,9),                     
     &chcr90(2,8),chcr93(2,6),chcr06(2,7),chcr21(2,7),
     &eicr(1977:2022,2)                     
      dimension aif(1977:2022),xmp(1977:2022)                                   
      dimension alt1(7),alt2(7),rat(1985:2022)                                  
      dimension d(255),c(255),stnd(1977:2022,3)                         
     &,exy(1977:2022,2),ssbp(2007:2013),pen(1995:2022)                          
      dimension exyr(1998:2022)
      dimension dedbf(2019:2022)
      dimension v(255),cc(255)
      data dedbf/2*.25d0,.5d0,.75d0/
      integer sep                                                               
      logical in,dependent,exempt,uiopen,uisplit,lowtest
      common/uisplitc/uisplit
      dimension qbifrac(2019:2024)
      data qbifrac/.25,.25,.5,.75,.75,.75/
      data exyr/21*.0898,3*.0853,.0853d0/                                               
      data ssbp /   2*.68d0,  .57d0,   .55d0, .67d0, .77d0, .89d0/              
      data pen /    3*3000.0d0,3*5000.0d0,21*6000.0d0,6000.d0/                          
      data alt1 /   26000.0d0,  35000.0d0,  17500.0d0,2*26000.0d0,              
     &              17500.0d0,  26000.0d0 /                                     
      data alt2 /  112500.0d0, 150000.0d0,  75000.0d0,2*112500.0d0,             
     &              75000.0d0, 112500.0d0 /                                     
      data rat/.09d0,12*.075d0,21*.067d0,4*.064d0/
      data eicr /13*1.e20, 20264.0d0 , 21250.0d0, 22370.0d0, 23050.0d0,         
     1           28*1.e20,1.e20,                                                      
     2           13*0.d0,.05d0,  .06d0,  15*.065d0,6*.07d0,              
     2            .14d0 ,8*.15d0,.15d0/                                               
      data tab /  1000.0d0,   .5d0,  2000.0d0, 1.25d0, 3000.0d0, 2.75d0,        
     &            4000.0d0,  3.5d0,  7000.0d0, 5.0d0 , 9000.0d0, 6.0d0 ,        
     &           15000.0d0,  7.0d0, 20000.0d0, 8.0d0 ,25000.0d0, 9.0d0 ,        
     &           30000.0d0, 10.0d0, 40000.0d0,11.0d0 ,75000.0d0,12.0d0 ,        
     &               1.e20, 13.0d0/                                             
      data tab87/ 1000.0d0,  .4d0 ,  2000.0d0,  .8d0,  4000.0d0,2.7d0,          
     &            9000.0d0, 5.0d0 , 15000.0d0, 6.8d0, 20000.0d0,7.2d0,          
     &           30000.0d0, 7.55d0, 45000.0d0, 8.8d0,     1.e20,9.98d0/         
c in 1998 tax rate was reduced on 10%                                           
      data tab98/ 1000.0d0,  .36d0, 2000.0d0, .72d0,  4000.0d0,2.43d0,          
     &            9000.0d0, 4.5d0 ,15000.0d0,6.12d0, 20000.0d0,6.48d0,          
     &           30000.0d0, 6.8d0 ,45000.0d0,7.92d0,     1.e20,8.98d0/          
c in 2019 tax rate was reduced                                                  
      data tab19/ 1000.0d0,  .33d0, 2000.0d0, .67d0,  4000.0d0,2.25d0,          
     &            9000.0d0, 4.14d0 ,15000.0d0,5.63d0,20000.0d0,5.96d0,          
     &           30000.0d0, 6.25d0 ,45000.0d0,7.44d0,    1.e20,8.53d0/          
      data chcr90/10000.0d0, .75d0, 20000.0d0, .65d0, 25000.0d0,.55d0,          
     &            35000.0d0, .50d0, 40000.0d0, .40d0, 45000.0d0,.30d0,          
     &            50000.0d0, .20d0,     1.e20,  .10d0/                          
      data chcr93/10000.0d0, .75d0, 20000.0d0, .65d0, 25000.0d0,.55d0,          
     &            35000.0d0, .50d0, 40000.0d0, .40d0,     1.e20,.0d0/           
      data chcr06/10000.0d0, .75d0, 20000.0d0, .65d0, 25000.0d0,.55d0,          
     &            35000.0d0, .50d0, 40000.0d0, .40d0, 45000.0d0,.30d0,          
     &                1.e20, .0d0/                                              
      data chcr21/10000.0d0, .75d0, 20000.0d0, .65d0, 25000.0d0,.55d0,          
     &            35000.0d0, .50d0, 40000.0d0, .40d0, 90000.0d0,.30d0,          
     &                1.e20, .0d0/                                              
      data xmp/2*10.0d0,11.0d0,12.0d0,13.0d0,14.0d0,12*15.0d0,                  
     &        27*40.0d0,40.d0/                                                        
      data aif/                                                                 
     &         2*1.0d0  , 8*1.023d0, 2*1.0d0, 1.016d0, 1.038d0,                 
     &         4*1.060d0,   1.068d0, 1.089d0, 1.112d0, 1.136d0,                 
     &           1.148d0,   1.162d0, 1.185d0, 1.211d0, 1.224d0,                 
     &           1.242d0,   1.269d0, 1.30d0 , 1.343d0, 1.379d0,                 
     &           1.407d0,   1.428d0, 1.439d0, 1.469d0, 1.494d0,                 
     &           1.515d0,   1.539d0, 1.554d0, 1.573d0, 1.598d0,                 
     &           1.638d0,   1.666d0, 1.676d0, 1.743d0/
      data stnd/ 2*.10d0,    8*.150d0,  35*1.0d0,1.d0,  
     s         2*1000.0d0, 8*1200.0d0, 3*1230.0d0, 1260.0d0, 1280.0d0,          
     i           1310.0d0,   1330.0d0,   1340.0d0, 1360.0d0, 1380.0d0,          
     n           1410.0d0,   1440.0d0,   1460.0d0, 1470.0d0, 1500.0d0,          
     g           1540.0d0,   1550.0d0,   1580.0d0, 1610.0d0, 1650.0d0,          
     l           1700.0d0,   1750.0d0,   1780.0d0, 1810.0d0, 1830.0d0,          
     e           1860.0d0,   1900.0d0,   1920.0d0, 1950.0d0, 1970.0d0,          
     &           2000.0d0,   2030.0d0,   2080.0d0, 2110.0d0, 2130.0d0,          
     &           2210.d0,
     m         2*1000.0d0, 8*3000.0d0, 3*3030.0d0, 3100.0d0, 3160.0d0,          
     a           3220.0d0,   3270.0d0,   3310.0d0, 3350.0d0, 3400.0d0,          
     r           3480.0d0,   3550.0d0,   3590.0d0, 3630.0d0, 3700.0d0,          
     r           3780.0d0,   3830.0d0,   3880.0d0, 3970.0d0, 4060.0d0,          
     i           4200.0d0,   4310.0d0,   4390.0d0, 4460.0d0, 4500.0d0,          
     e           4590.0d0,   4670.0d0,   4740.0d0, 4810.0d0, 4860.0d0,          
     &           4920.0d0,   5000.0d0,   5120.0d0, 5210.0d0, 5240.0d0,
     &           5450.d0/          
c y levels for other and single filers which exempt them from taxes             
      data exy/                                                                 
     & 2*4000.0d0, 13*5000.0d0,  7500.0d0, 29*9000.0d0,9000.d0, 
     & 2*4000.0d0,  8*5000.0d0,5*7500.0d0,   11500.0d0,  
     & 29*13500.0d0,13500.d0/                                                      
c only income brackets and a pnsion exclusion are indexed pre-1987.             
c indexing is contingent on a general fund surplus.
      xlin3 = 0.                                                                
      xlin5 = 0.                                                                
      rt = 0.                                                                   
      addph = 0.       
      mst = int(d(2))                                                        
      sep = 1                                                                   
      nkid=int(d(8))                                                         
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      nfile = int(filing(mst,1.,2.,3.,2.))                                      
c IA 104 uses the joint itemized limit for a surviving spouse.
      mlimit=mstsurv(mst)
      if(law.eq.2018)
     & phas92=filing(mlimit,266700.,320000.,293350.,160000.)
c Iowa Code 422.7 starts from federal AGI. Keep the IRC 164(f)
c deduction included there since 1990 (IA 1040, 2012 lines 17-26).
c https://revenue.iowa.gov/media/2888/download?inline=#page=18
      agi=c(2)

c Iowa retains the 2020 line 10b deduction in federal AGI.
c federal tax refunds are included in agi, but are not in the program           
      agi = agi - d(22)
c Iowa doesn't tax Social Security benefits in the same manner as IRS           
      pha = 0.                                                                  
      if(sep.eq.1) pha = 25000.                                                 
      if(mst.eq.2) pha = 32000.                                                 
      agi = agi - c(79)
c IRC 86 first taxed benefits in 1984. Iowa exempted all in 2014.
      if(law.ge.1984.and.law.le.2013.and.d(91).gt.0.d0) then
         exc = max(0.0d0,agi)                                                   
         ssb = min(.5* max(0.0d0,.5*d(91)+exc-pha),.5*d(91))              
c 2007-2013 -- Social Security Phase-out                                        
         if(law.ge.2007.and.law.le.2013) ssb = ssb - ssbp(law)*ssb              
         agi = agi + ssb                                                        
         addph = c(79) - ssb  
      endif                  
      if(law.le.1987)agi = agi-xjobs(d,law)               
      if(law.ge.1982.and.law.le.1984)agi = agi+c(32)     
c Iowa counts a dependent filing a return as one taxpayer.
      txp = max(1d0,d(7))
c 730 IAC 40.10 (1981) excludes $100 of dividends per person.
c https://www.legis.iowa.gov/docs/publications/IACS/802195.pdf#page=72
      if (law.eq.1981) then                                                     
c Replace federal combined interest and dividends less the exclusion.
        div = d(12)
        if(.not.ispuf) div = div-.001d0
        agi = agi-c(4)
c Only the 1981 federal return included interest in c(4).
        if(int(d(101)).eq.1981) agi = agi+d(14)
        agi = agi+max(0d0,div-100d0*txp)
      endif                                                                     
c Iowa pension exclusion (assuming spouses are same age)
      penexc = 0.d0
      pension=d(20)+d(72)
      if(max(d(205),d(206)).ge.55) then
         if(in(law,1995,2022)) then
c 701 IAC 40.47 gives the 1995, 1998 and 2001 caps by status.
c https://www.legis.iowa.gov/docs/iac/chapter/12-30-2009.701.40.pdf
c https://www.legis.iowa.gov/docs/code/2022/422.7.pdf#page=7
            penexc = min(txp*pen(law),pension)
         elseif(law.ge.2023) then
            penexc=pension
         endif
         agi = agi - penexc
      endif
c Iowa used the 2008 Code. Restore the actual federal exclusion
c for unemployment compensation (up to $2,400 per recipient).
c https://www.legis.iowa.gov/docs/code/2009/422.3.pdf
c https://revenue.iowa.gov/media/2859/download?inline=#page=7
      if(law.eq.2009) agi = agi + (d(82)-c(78))
c Federal tax (before refund credits, less AddMedTax,SETax,ctc,chcr) is a deduction
c [Note: federal tax includes NIIT=c(173) & deds for ctc]
c IA 1040 lines 27-31 (2021 Expanded Instr. pp.40-42): federal income
c tax includes the NIIT (c(173)), which is not added back on line 28;
c c(52) holds neither it nor the Additional Medicare tax c(180).
c Line 27 (2021 p.39, 2022 p.39) does not add back refunds from the
c refundable credits (2021 CTC, ACTC, EITC, ...), so only the
c nonrefundable credits c(58) reduce the deduction.
      if(law.le.2022) then 
         fedded=max(0d0,c(52)+c(70)-c(58))+c(173)
         fedtax=fedded
      endif
          
c Standard Deduction                                                            
      stdlim=stnd(law,2)
      stdbase=agi
c Iowa Code 422.9(1). Keep the old treatment of heads and
c surviving spouses until their 1977-78 limit is known.
      if(law.le.1986.and.(law.ge.1979.or.mst.eq.1.or.
     &   mst.eq.2.or.sep.eq.2)) then
         if(law.le.1978) stdlim=500d0
c In 1981 Iowa already replaced the dividend line above.
         stdmill=c(2)-cleanfagi(d,c)
         if(law.eq.1981) stdmill=0d0
         after=max(0d0,agi-stdmill-fedded)
         stdbase=wcent(after,d)
         if(int(extnd(88)).eq.1) stdbase=wdollar(after,d)
      endif
      cap=stnd(law,3)
      if(mst.eq.1) cap=stnd(law,2)
      if(sep.eq.2) cap=stdlim
      stded=twn(stnd(law,1)*stdbase,0d0,cap)
c charitable contribution deduction for non-itemizers                           
      if(law.ge.1984.and.law.le.1986) then                                      
        stded = stded+twn(.25*(d(58)+d(59)+d(60)),0.0d0,75.0d0)        
      endif
c Itemized Deduct                                                               
      sit=d(50)
      feditems=c(30)
      cut=0d0
c Rule 701-41.11 requires Schedule A even on a federal standard
c return. Use the federal year and test AGI without the dividend.
c Slot 35 excludes medical expenses and other protected items.
      if(in(law,1991,2017).and.c(34).gt.0d0) then
         baseagi=cleanfagi(d,c)
         call peaselimit(int(d(101)),mlimit,baseagi,c(35),cut,cap)
         feditems=feditems-cut
         sit=sit*(1d0-cut/c(35))
      endif
c Cap Schedule A after the reduction, including a zero cut.
c Iowa compares both choices from 1992. Keep the 1991 election.
      if(extnd(61).gt.0d0.and.(in(law,1992,2017).or.
     &   (law.eq.1991.and.c(34).gt.0d0.and.c(26).gt.0d0)))
     &   feditems=min(feditems,extnd(61))
      xitded=max(0d0,feditems-sit)
      if(law.le.1985)xitded = xitded+min(.05*d(65),100.*d(7))             
      if(law.le.2017.and.c(235).gt.0d0)
     &   xitded=max(0d0,xitded-c(235))
      if(law.ge.2018.and.law.le.2019) then                                      
c Itemized Deductions                                                           
         agix = max(0.d0,agi)                                                   
c 2018 IA Schedule A line 2 and gift limits use federal AGI
c (IA 1040 instructions pp. 50, 54).
         baseagi=agix
         if(law.eq.2018) then
            baseagi=max(0d0,c(2))
            call stategifts(d,cash,asset)
            asset=min(.3d0*baseagi,asset)
            char=max(0d0,min(.5d0*baseagi,cash+asset))
         else
c 2019 IA 1040 instructions p. 48 allow federal gifts.
            char=c(23)
         endif
         if(c(235).gt.0d0) char=max(0d0,char-c(235))
         tmisc=max(0d0,d(63)-.02*agix)
         edical=max(0d0,d(47)+d(48)+d(49)-.1*baseagi)
         casu = max(0.0d0,max(0.0d0,d(61)-100.)-.1*agix)                     
c IA 1040 Schedule A line 12 uses federal allowed interest.
         deduc1=char+d(51)+d(54)+d(56)+tmisc+c(236)+d(66)+d(26)
         deduc2 = casu+edical+d(53)                                          
c 2018 IA Schedule A line 26 uses IA 104. In 2019 line 21
c sums deductions without the high-income reduction.
         if(law.eq.2018) then
c IA 104 includes income tax before allocating the cut.
            sit=d(50)
            if(c(208).gt.0d0) sit=0d0
            room=max(0d0,deduc1+sit-c(236)-d(168))
            cut=min(.8d0*room,.03d0*max(0d0,c(2)-phas92))
            if(cut.gt.0d0) then
               share=(room-cut)/room
               if(int(extnd(88)).eq.1)
     &            share=anint(1000d0*share)/1000d0
               deduc1=deduc1+sit-cut-sit*share
            endif
         endif
         xitded = max(0.0d0,deduc1+deduc2)                                      
      elseif(law.ge.2020) then
c IA 1040 Schedule A (2020-22). Iowa Code 422.9(2)(a),(i),(l).
c Lines 1-8 exclude Iowa income tax and ignore the federal SALT
c cap. Line 4b requires a federal itemizer electing sales tax.
         agix = max(0d0,c(2))
         edical = max(0d0,d(47)+d(48)+d(49)-.075d0*agix)
         taxes = d(51)+d(54)
         if(c(26).gt.0d0) taxes = taxes+c(208)
c Lines 9-13 use mortgage and allowed Form 4952 interest.
         dedint = d(56)+c(236)
c Lines 14-17. c(23) includes elected 2020-21 cash gifts.
c IA 1040 line 24 already accounts for federal line 10b in 2020.
         char = c(23)
c In 2022 cash alone can reach 60% (Pub. 526, Worksheet 2), also
c after a federal standard trial.
         call stategifts(d,cash,asset)
         if(law.eq.2022) char = max(char,min(cash,.6d0*agix))
         if(c(235).gt.0d0) char=max(0d0,char-c(235))
c Line 18 follows Form 4684. As in law87, count d(53) once
c and keep allowed gambling losses within d(66) on line 19.
         casu = max(0d0,d(61)-100d0-.1d0*agix)
         xitded = max(0d0,edical+taxes+dedint+char+casu
     &                   +d(53)+d(66))
      endif
c Deductions                                                                    
      ided = int(d(4))                                                       
c      if(ided.eq.-2) xitded = 0                                                 
      deduc = max(stded,xitded)                 
      if(law.ge.2019) then 
          ptded=qbifrac(law)*c(181)
      else
          ptded=0
      endif

c Taxable Income             
      taxinc = max(0.0d0,agi-deduc-fedded-ptded)                                           
c Tax Calculation   
      if(mst.eq.2.and.agi.gt.0) then 
c In 2009 the add-back belongs to the recipient too.
         if(law.eq.2009) then
            v=d
         else
            call uiowned(d,c,v)
c Keep the federal exclusion with each recipient. Pay that
c the input gives to nobody stays with the first spouse.
            if(c(78).lt.d(82)) then
               call uitaxed(d,c,v(82),v(180))
            endif
         endif
         cc=c
c With option 79, keep later federal benefits out of both shares.
         if(law.lt.1984) cc(79)=0d0
         if(law.ge.2018) then
c Keep Social Security and exempt pensions out of both shares.
            cc(79)=0d0
            v(20)=pension-penexc
            v(72)=0d0
         elseif(lone.gt.0) then
c The joint exclusion reduces the recipient's column only.
            v(20)=pension-penexc
            v(72)=0d0
         endif
         call splitagi(agi,0d0,0d0,v,cc,agih,agiw)
c IA Schedule A line 24. Round it under option 88.
         share = max(0d0,agih/agi)
c Leave out the .001 dividend. An exact half step rounds up. Both
c incomes carry the roundoff of the total, about 1d-15 of it,
c whatever the share. A share closer than that to a half step can't
c be told from it.
         if(int(extnd(88)).eq.1) then
            bump=agimill(int(d(101)))
            if(agi.gt.bump)
     &         share=max(0d0,(agih-.5d0*bump)/(agi-bump))
            share=anint(1000d0*(share+2d-15))/1000d0
         endif
c IA 1040 line 32 (2021-22): divide QBI by business ownership.
c As in splitagi, keep SE income and its tax with the earner.
c Split S corporation income equally. Option 86 leaves it out
c of federal QBI. Slots 198 and 199 adjust for Form 461 before
c the section 199A(d)(3) phaseout. Only positive adjusted QBI
c earns a share. If rounding leaves a deduction but no positive
c weight, keep the existing residual in the second column.
         ptdedh=0d0
         if(ptded.gt.0d0) then
            shared=0d0
            if(extnd(86).le.0d0) shared=d(213)/2d0
            qbih=max(0d0,shared+d(17)-d(216)+d(211)+d(212)
     &                   -c(209)/2d0-c(198))
            qbiw=max(0d0,shared+d(216)+d(214)+d(215)
     &                   -c(210)/2d0-c(199))
            if(qbih+qbiw.gt.0d0) ptdedh=ptded*(qbih/(qbih+qbiw))
         endif
         ptdedw=ptded-ptdedh
         if(agiw.gt.0) then
            feddh = fedded*agih/agi
            feddw = fedded - feddh
            if(law.le.1986) then
c Splitagi divides unassigned income equally.
               ah=max(0d0,agih-.5d0*stdmill-feddh)
               aw=max(0d0,agiw-.5d0*stdmill-feddw)
               if(int(extnd(88)).eq.1) then
                  ah=wdollar(ah,d)
                  aw=wdollar(aw,d)
               else
                  ah=wcent(ah,d)
                  aw=wcent(aw,d)
               endif
               stdedh=min(stdlim,stnd(law,1)*ah)
               stdedw=min(stdlim,stnd(law,1)*aw)
            else
               stdedh=twn(stnd(law,1)*agi,0d0,stdlim)
               stdedw=stdedh
            endif
            if(law.lt.2018) then
               xitdh = xitded*agih/agi
               xitdw = xitded-xitdh
               dedh = max(stdedh,xitdh)
               dedw = max(stdedw,xitdw)
c IA Schedule A lines 22-26 and Iowa Code 422.9(4). Both
c spouses use the same method.
            elseif(xitded.gt.stdedh+stdedw) then
               dedh = xitded*share
               dedw = xitded-dedh
            else
               dedh = stdedh
               dedw = stdedw
            endif
            taxinh = max(0.0d0,agih-dedh-feddh-ptdedh)
            taxinw = max(0.0d0,agiw-dedw-feddw-ptdedw)
         else 
            stdedh = stded                                                         
            stdedw = 0                                                             
            xitdh = xitded                                                         
            xitdw = 0                                                              
            dedh = max(stdedh,xitdh)                                               
            dedw = 0                                                               
            taxinh=taxinc                                                          
            taxinw=0                                                               
         endif
      endif                          
                                     
      stath=1d20
      statw=1d20
      if(law.le.1986) then                                                      
        call look(tab,taxinc,13,n,statax,aif(law),0.0d0,rt,d)                
        if(agi.gt.0.and.mst.eq.2) then                                          
c Federal AGI and the federal income tax deduction both exclude
c any deduction for SE tax before 1990. There is no add-back.
          seadd=c(175)
          if(d(101).lt.1990.and..not.(uiopen(d).and.uisplit))
     &       seadd=0d0
          taxinh=max(0d0,agih-dedh+seadd*agih/agi-fedded*agih/agi)
          taxinw=max(0d0,agiw-dedw+seadd*agiw/agi-fedded*agiw/agi)
          call look(tab,taxinh,13,n,stath,aif(law),0.0d0,rth,d)
          call look(tab,taxinw,13,n,statw,aif(law),0.0d0,rtw,d)
        endif                                                                   
      else if(law.ge.1987.and.law.le.1997) then                                 
        call look(tab87,taxinc,9,n,statax,aif(law),0.0d0,rt,d)               
        if(agi.gt.0.and.mst.eq.2) then                                          
          call look(tab87,taxinh,9,n,stath,aif(law),0.0d0,rth,d)
          call look(tab87,taxinw,9,n,statw,aif(law),0.0d0,rtw,d)
        endif                     
      else if(law.ge.1998.and.law.le.2018) then                                 
        call look(tab98,taxinc,9,n,statax,aif(law),0.0d0,rt,d)               
        if(agi.gt.0.and.mst.eq.2) then                                          
          call look(tab98,taxinh,9,n,stath,aif(law),0.0d0,rth,d)
          call look(tab98,taxinw,9,n,statw,aif(law),0.0d0,rtw,d)
        endif                                                                   
      elseif(law.ge.2019) then                                                                       
        call look(tab19,taxinc,9,n,statax,aif(law),0.0d0,rt,d)               
        if(agi.gt.0.and.mst.eq.2) then                                          
          call look(tab19,taxinh,9,n,stath,aif(law),0.0d0,rth,d)
          call look(tab19,taxinw,9,n,statw,aif(law),0.0d0,rtw,d)
        endif
      endif
      tabj=statax
      rtj=rt
c Keep the joint rate on ties. For separate schedules use the
c higher earner's rate, with the primary filer first on ties.
      if(agi.gt.0.and.mst.eq.2) then
         rts=merge(rth,rtw,agih.ge.agiw)
         if(stath+statw.lt.statax) then
            statax=stath+statw
            rt=rts
         endif
      endif
c IA 41-145 line 1 and the low-income test use the same income.
c Count pensions before exclusion and replace federal taxable
c benefits with the reportable share before Iowa's phase-out.
      if(in(law,2005,2017)) then
         exinc=c(2)-c(79)-d(22)-agimill(int(d(101)))
         if(d(91).gt.0d0) exinc=exinc+
     &      .5d0*min(d(91),max(0d0,exinc+.5d0*d(91)-pha))
c The 2009 Social Security worksheet uses only taxable unemployment
c on line 3. Restore the federal exclusion for both income tests.
         if(law.eq.2009) exinc=exinc+d(82)-c(78)
      endif
c Iowa Alternate Tax may reduce tax liability
      exempt=.false.
      taxcap=1d20
      if(law.ge.1987.and.mst.ne.1) then
        if(law.le.1997) then
           altax = max(0.0d0,(agi-exy(law,2))*.0998)
        else
           subtr = exy(law,2)
           if(d(9).gt.0.and.law.ge.2007) then
              if(law.le.2008) subtr = 24000.
              if(law.ge.2009) subtr = 32000.
           endif
c Reportable Social Security. From 2018 follow the step 4 worksheet
c of the IA 1040 instructions. It adds half of all benefits before it
c takes off the threshold. Leave out the .001 dividend.
           if(in(law,2005,2017)) then
              subat=exinc-subtr
           else
              bump=0d0
              if(law.ge.2018) bump=agimill(int(d(101)))
              repssb = 0.d0
              if(d(91).gt.0.d0) then
                 xinc = c(2) - c(79)
                 thd = 25.d3
                 if(mst.eq.2) thd = 32.d3
                 if(law.ge.2018) xinc=xinc-bump+.5d0*d(91)
                 repssb = 0.5d0 * min(d(91),max(0.d0,xinc-thd))
              endif
              subat=agi+penexc+repssb-subtr
           endif
           altax = max(0.0d0,subat*exyr(law))
c Iowa Code 422.5(3) and (3B): no tax at all up to this income, so
c no minimum tax. Above it the tax can't take more than the income
c over the limit. A separate filer's test needs the spouse's income.
c Whole cents, rounded once, without the .001 dividend.
           if(law.ge.2018.and.mst.ne.6) then
              exinc=anint(100d0*rndup(agi+penexc+repssb-bump))
              exempt=exinc.le.100d0*subtr
              taxcap=max(0d0,exinc-100d0*subtr)/100d0
           endif
        endif
        if(mst.eq.2.and.altax.lt.statax.and.law.le.2020) then
           rt=.0998d0
           if(law.ge.1998) rt=exyr(law)
        endif
        statax = min(statax,altax)
      endif
c Iowa Code 422.5. Separate and claimed filers need information
c from another return. From 2018 use the later worksheets.
      lowtest=in(law,2005,2017).and.d(105).eq.0d0.and.
     &   (mst.eq.1.or.mst.eq.2.or.mst.eq.4.or.mst.eq.5)
      if(lowtest) then
         if(mst.eq.1) then
            threshold=exy(law,1)
            if(d(205).ge.65d0.and.law.ge.2007) then
               threshold=18000d0
               if(law.ge.2009) threshold=24000d0
            endif
         else
            threshold=subtr
         endif
         exempt=wcent(exinc,d).le.threshold
         exlimit=max(0d0,exinc-threshold)
      endif
c Iowa AMT (Alternative Minimum Tax)
      alty=0d0
      if(law.eq.1982) then
         alty = c(70)*.25
         statax = statax + alty
      else if(law.eq.1983.or.law.eq.1984) then
         alty = c(70)*.7
         statax = statax + alty
      else if(in(law,1985,2017).and..not.exempt) then
c        for years 1985+ AMT is calculated using Iowa Form 6251
c        rat(law) is only a guess for 1986-1995 because of the absence
c        of Form 6251 for these years
         addprf=d(81)
c Only Iowa itemizers add back Schedule A items, less the cut.
         if(xitded.gt.stded) addprf=addprf+d(51)+c(97)+c(20)-cut
         alminy = taxinc+addprf
         exclnt = alt1(mst)
         if(alminy.gt.alt2(mst)) then
            exclnt = max(0.0d0,alt1(mst)-0.25*(alminy-alt2(mst)))
         endif
         alty=max(0d0,rat(law)*(alminy-exclnt)-statax)
         statax=statax+alty
      endif
      taxbc=statax
c Credits
c 701 IAC 42.2 and Iowa Code 422.12(1)(a)-(e). xmp is the credit
c per dependent. 1995 Acts ch. 206, secs. 2, 4 raised it from
c $15 to $40 retroactive to 1995. Personal credits stayed at $20.
c https://www.legis.iowa.gov/docs/publications/IACS/802424.pdf#page=189
c https://www.legis.iowa.gov/docs/publications/IACS/802635.pdf#page=86
c https://www.legis.iowa.gov/DOCS/IACODE/1997/422/12.html
      ndep=d(8)
c Iowa Code 422.12(1)(a) takes the Internal Revenue Code's dependents.
      if(int(d(101)).ge.2005.and.d(105).gt.0d0) ndep=0
      if(law.lt.1998) then
         xm = 20d0
         if(law.le.1994) xm = xmp(law)+5d0
         gcred = xm*(txp+d(9)+d(10))+ndep*xmp(law)
      else                                                                      
         xm=xmp(law)
         xma=xmp(law)/2
         gcredh=xm
         if(d(205).ge.65) gcredh=gcredh+xma
         if(mst.eq.2) then 
            gcredw=xm
            if(d(206).ge.65) gcredw=gcredw+xma
         else
            gcredw=0
         endif
         gcred=min(taxbc,gcredh+gcredw+ndep*xmp(law))
      endif
c A head of household gets a second personal credit.
      mcredit=mstsurv(mst)
      if(nfile.eq.3.and.mcredit.ne.5) gcred=gcred+xm

c IA 6251 compares tentative tax with regular tax after credits.
c Itemizers add back the taxes on Schedule A line 8, less the 2018
c cut (line 5). No line adds back medical expenses. From 2020 line 8
c includes the general sales tax on line 4b.
      if(law.ge.2018) then
         pref=0d0
         if(law.le.2020) pref=c(97)+d(81)
         ptax=d(51)+d(54)-cut
         if(law.ge.2020) ptax=taxes
         if(exempt) then
            pref=0d0
            ptax=0d0
         endif
         regnet=max(0d0,statax-gcred)
         alty=amt_ia(xitded,stded,taxinc+pref,ptax,regnet,
     &               alt1(mst),alt2(mst),rat(law),room)
         if(exempt) alty=0d0
         if(mst.eq.2.and.agi.gt.0d0) then
c Compare the two schedules after credits and AMT. Each spouse on
c the separate schedule fills in an IA 6251 (its instructions).
c Where the alternate tax is lower, the joint schedule never costs
c more, so the spouses' amounts leave it out.
            statj=min(tabj,altax)
            if(altax.lt.tabj) rtj=exyr(law)
            credj=min(statj,gcredh+gcredw+ndep*xm)
            altyj=amt_ia(xitded,stded,taxinc+pref,ptax,statj-credj,
     &                   alt1(2),alt2(2),rat(law),room)
            stdsep=stdedh+stdedw
c IA 6251 line 1 (2020-22) uses the Schedule A line 24 ratio.
c The 2018-19 forms name none, so they use it too.
            ptaxh=0d0
            if(xitded.gt.stdsep) ptaxh=ptax*dedh/xitded
            gcredh=min(stath,gcredh)
            gcredw=min(statw,gcredw)
            altyh=amt_ia(xitded,stdsep,taxinh+pref*agih/agi,ptaxh,
     &                   stath-gcredh,alt1(3),alt2(3),rat(law),roomh)
            altyw=amt_ia(xitded,stdsep,taxinw+pref*agiw/agi,
     &                   ptax-ptaxh,statw-gcredw,
     &                   alt1(3),alt2(3),rat(law),roomw)
c One split of the dependents sets both the credits and the minimum
c tax. Of splits that save the same, take the one with more credits.
            dcred=0d0
            usable=-1d0
            do k=0,ndep
               crh=min(k*xm,stath-gcredh)
               crw=min((ndep-k)*xm,statw-gcredw)
               saved=min(crh,roomh)+min(crw,roomw)
               if(saved.gt.usable.or.
     &            (saved.eq.usable.and.crh+crw.gt.dcred)) then
                  usable=saved
                  dcred=crh+crw
               endif
            enddo
            creds=gcredh+gcredw+dcred
            altys=altyh+altyw+max(0d0,dcred-usable)
c Equal earners, or couples with no exemption left, can have equal
c totals. Don't let floating-point noise decide. When credits cover
c all the tax, keep the schedule with less tax before credits.
            totj=statj+altyj-credj
            tots=stath+statw+altys-creds
            if(tots.lt.totj-1d-7.or.
     &         (max(tots,totj).lt.1d-7.and.stath+statw.lt.statj)) then
               rt=merge(rth,rtw,agih.ge.agiw)
               statax=stath+statw
               gcred=creds
               alty=altys
               if(law.ge.2019) stded=stdsep
            else
               rt=rtj
               statax=statj
               gcred=credj
               alty=altyj
            endif
            taxbc=statax
         endif
c Preserve reported credits on returns without minimum tax.
         if(alty.gt.0d0) then
            gcred=min(statax,gcred)
            taxbc=statax+alty
            statax=taxbc
         endif
      endif
c The limit covers the regular and the minimum tax together, before
c the refundable credits.
      statax=max(0d0,statax-gcred)
      if(statax.gt.taxcap) then
         taxbc=taxcap+gcred
         statax=taxcap
      endif

c child care credit is refundable for 1990+                                     
      posagi = max(agi,0.d0)
      if(law.le.1981) then                                                      
        chcr = c(176)*.05                                                  
      else if(law.ge.1982.and.law.le.1985) then                                 
        chcr = d(64)*.1                                                      
      else if(law.ge.1986.and.law.le.1989) then                                 
        chcr = c(176)*.45                                                  
      else if(law.ge.1990.and.law.le.1992) then                                 
        chcr = c(176)*tablki(chcr90,8,c(2),d)                      
      else if(law.ge.1993.and.law.le.2005) then                                 
        chcr = c(176)*tablki(chcr93,6,posagi,d)                         
      else if(in(law,2006,2020)) then                                                 
c Iowa Code 422.3(5), 422.12B-C. 2011 Acts ch. 41 section 6
c updates the January 2008 Code only from tax year 2010.
c Select by eligible people even below the expense limit.
        if(law.eq.2009.and.min(2d0,c(248)).gt.nfedcare(d)) then
           iyr=int(d(101))
           bump=0d0
           if(.not.ispuf.and.iyr.gt.1986.and.
     &        iyr.ne.2001.and.iyr.ne.2002) bump=.001d0
           if(bump.gt.0d0) then
              ssadj=0d0
              if(d(91).gt.0d0) then
                 exc0=max(0d0,c(2)-bump-d(22)-c(79))
                 ssb0=min(.5d0*max(0d0,.5d0*d(91)+exc0-pha),
     &                    .5d0*d(91))
                 ssb0=ssb0-ssbp(law)*ssb0
                 ssadj=ssb-ssb0
              endif
              posagi=max(0d0,agi-bump-ssadj)
           endif
c Section 422.12C uses fixed percentages, including the
c lower endpoint. Count the six boundaries reached.
           cuterr=childtol(d,c,law,.false.,abs(penexc))
           iband=1+count(posagi.ge.chcr06(1,1:6)-cuterr)
           chcr=c(245)*chcr06(2,iband)
        else
           chcr=c(176)*tablki(chcr06,7,posagi,d)
        endif
      else if(law.ge.2021) then                                                 
        chcr = c(176)*tablki(chcr21,7,posagi,d)                         
      endif
c Earned Income Credit started in 1990                                          
      earncr = 0.                                                               
      earned = c(37)                                                       
      if(law.eq.2009) then
         earncr=eicr(law,2)*c(247)
      elseif(c(2).lt.eicr(law,1)) then
         earncr=eicr(law,2)*c(59)
      endif
c worksheet if additional calculation required                                  
      if(law.eq.2009.and.mst.eq.2.and.earncr.gt.0) then                         
c       write(*,*)'never',law,mst,earncr
         if(nkid.eq.0) xlin2 = 10590.                                           
         if(nkid.ge.1.and.d(8).le.2) xlin2 = 19540.                          
         if(nkid.ge.3) xlin2 = 16420.                                           
         xlin3 = max(0.0d0,earned - xlin2)                                      
         if(nkid.eq.0) xlin5 = max(0.0d0,457. - xlin3*.0765)                    
         if(nkid.eq.1) xlin5 = max(0.0d0,3043. - xlin3*.1598)                   
         if(nkid.ge.2) xlin5 = max(0.0d0,5028. - xlin3*.2106)                   
         earncr = .07*xlin5                                                     
      endif
c Taxpayers may be eligible for Federal EITC, but not eligible for IA           
      eitc=earncr
      if(law.eq.2010.and.mst.eq.2.and.earncr.gt.0) then                         
          if(int(d(8)).eq.1.and.                                             
     &  (earned.gt.16590.or.agi.gt.16590)) earncr = 0                           
                if(int(d(8)).eq.2.and.                                       
     &  (earned.gt.38665.or.agi.gt.38665)) earncr = 0                           
                if(int(d(8)).eq.2.and.                                       
     &  (earned.gt.43493.or.agi.gt.43493)) earncr = 0                           
      endif
c can't find evidence for following code
       if(mrh.eq.1) then
                if(int(d(8)).eq.0.and.                                       
     &  (earned.gt.13460.or.agi.gt.13460)) earncr = 0                           
                if(d(8).eq.1.and.                                            
     &  (earned.gt.35535.or.agi.gt.35535)) earncr = 0                           
                if(d(8).ge.2..and.                                           
     &  (earned.gt.40363.or.agi.gt.40363)) earncr = 0
      endif       
      if(law.ge.2021) earncr=eitc
      credit = gcred+chcr+earncr                                            
      if(law.le.1989) statax = max(0.0d0, statax-chcr-earncr)
      if(in(law,1990,2006)) then
         statax=max(0d0,statax-earncr)
         if(.not.lowtest) statax=statax-chcr
      endif
c Tax reducing income for single taxpayers                                      
c      if(mst.eq.1) statax = max(min(agi-exy(law,1),statax),0.0d0)
c Iowa single-filer tax reduction worksheet
c IA 1040 instructions (2018 p. 42, 2019 and 2022 p. 37, 2021
c p. 38). Dependents test net income and cannot use the single
c tax reduction.
      dependent=d(105).gt.0.and.law.ge.2018
      if(lowtest) then
c Include minimum tax. Only refundable credits follow the cap.
         statax=min(statax,exlimit)
         if(law.le.2006) statax=statax-chcr
      else if(dependent) then
         if(agi.lt.5000d0) statax=0d0
      else if(mst.eq.1.and.(law.ge.2017.or.mrh.eq.1)) then
         repssb = 0.d0
         if(d(91).gt.0.d0) then
            xinc = c(2) - c(79)
c Step 4 adds half the benefits. Removing federal taxable
c benefits already cancels their share of the dividend marker.
            if(law.ge.2018) then
               bump=agimill(int(d(101)))
               xinc=xinc-bump+.5d0*d(91)
            endif
            thd = 25.d3
            repssb = 0.5d0 * min(d(91),max(0.d0,xinc-thd))
         endif
         xmodinc = agi + penexc + repssb
         if(law.ge.2018.and.d(91).gt.0d0)
     &      xmodinc=rndhi(xmodinc-bump)
         threshold = exy(law,1)
         if(int(d(205)).ge.65) threshold = 24.d3
         statax = min(max(0.d0,xmodinc-threshold),statax)
      endif
c Test Iowa income in cents before refundable credits. Leave out
c the .001 dividend. Add the 2009 unemployment pay Iowa taxed.
      if(.not.lowtest.and.statax.gt.0.and.law.ge.1992) then
         fedinc=cleanfagi(d,c)
         if(law.eq.2009) fedinc=fedinc+(d(82)-c(78))
         fedinc=wcent(fedinc,d)
         if(mst.eq.1.and.d(105).le.0d0.and.fedinc.le.exy(law,1))
     &      statax=0d0
         if(mst.gt.1.and.fedinc.le.exy(law,2)) statax=0d0
      endif
      if(law.ge.2007) statax = statax - earncr - chcr
c Claimed dependents before 2018 keep the older test for now.
      if(statax.gt.0.and.in(law,1992,2017).and.d(105).gt.0d0.and.
     &   mst.eq.1.and.c(2).le.exy(law,1)) statax=0d0
c So do separate and claimed filers whose added unemployment
c pay puts them over the limit in 2009.
      if(.not.lowtest.and.law.eq.2009.and.statax.gt.0.and.
     &   d(82)-c(78).gt..005d0) then
         if(mst.eq.1.and.c(2).le.exy(law,1)) statax=0d0
         if(mst.gt.1.and.c(2).le.exy(law,2)) statax=0d0
      endif
      credit=taxbc+amt-statax
      return                                                                    
      end                                                                       
c A couple's taxable unemployment pay, and the spouse's part of it.
c The worksheets of 2009 and 2020 leave out a fixed amount for each
c spouse. Without a spouse's amount each has half. Earlier federal
c law taxed a share of the couple's total.
      subroutine uitaxed(d,c,total,spouse)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/uisplitc/uisplit
      logical uisplit
      total=c(78)
      spouse=.5d0*total
      if(.not.uisplit) return
      iyr=int(d(101))
      if(iyr.eq.2009.or.iyr.eq.2020) then
         off=merge(2400d0,10200d0,iyr.eq.2009)
         spouse=min(total,max(0d0,d(180)-off))
      else
         spouse=total*(d(180)/d(82))
      endif
      end

      subroutine iatax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2022) then
         call iatax77(d,c,statax,law)
      elseif(law.ge.2023) then
         call iatax23(d,c,statax,law)
      endif
      return
      end

      subroutine iatax23(d,c,statax,law)
c Section 422.12 follows federal dependent eligibility.
      parameter (last=2025,las=1)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      dimension altrate(2023:last)
      dimension xmp(2,2023:last)
      logical isold1,isold2
      common/xcom/t(55)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw

      data xmp/   40d0,20d0,  40d0,20d0,  40d0,20d0/
      data altrate/ 6d0,5.7d0,4.3d0/
c Tax Brackets from "2023 Tax Calculation Worksheet 41-026"
c for 2024 from str 8oct2023 page 9
      dimension tt(2,9,2021:2024)
      data tt/
     1  1676d0, .33d0,  3352d0, .67d0,  6704d0,2.25d0,
     & 15084d0,4.14d0, 25140d0,5.63d0, 33520d0,5.96d0,
     & 50280d0,6.25d0, 75420d0,7.44d0,    1d20,8.53d0,
     2  1743d0, .33d0,  3486d0, .67d0,  6972d0,2.25d0,
     & 15687d0,4.14d0, 26145d0,5.63d0, 34860d0,5.96d0,
     & 52290d0,6.25d0, 78435d0,7.44d0,    1d20,8.53, 
     3  6000d0,4.40d0, 30000d0,4.82d0, 75000d0,5.7d0,
     &    1d20,6.00d0, 10*1d10,
     4  6210d0,4.40d0, 31050d0,4.82d0,1d20,5.70d0,12*1d10/


c Child and Dependent Care parameters from TaxBook
      dimension chcra(2,7)
      data chcra/
     3 10000d0, .75d0, 20000d0, .65d0, 25000d0, .55d0,
     3 35000d0, .50d0, 40000d0, .40d0, 90000d0, .30d0,
     3     1.d20, 0d0/

      altax=0d0
      m=int(d(2))

c IA 1040 step 3 allows the $40 credit to dependent filers.
c https://www.legis.iowa.gov/docs/code/2024/422.12.pdf
      deps=d(8)
      if(d(105).gt.0d0.and.d(101).ge.2005d0) deps=0d0
      exemp=xmp(1,law)*(max(1d0,d(7))+deps)+xmp(2,law)*d(9)
      if(mstsurv(m).eq.4) exemp=exemp+xmp(1,law)

c Step 4 Iowa Taxable Income

      agi=c(2)
c IA allows a fraction of the qbid
      agi=agi
      pensions=d(20)+d(72)
      pended=0d0
      if(law.ge.2023) then
         if(t(5).ge.55.or.t(6).ge.55.or.int(d(9)).eq.1) then
            pended=pensions
         endif
      endif
      addsen=c(221)
c Iowa Code 422.7 starts with federal taxable income, which already
c includes a taxable state refund. Schedule 1 doesn't adjust it.
      taxinc=c(29)-pended-c(79)
      taxinc=max(0d0,taxinc)

c Step 5 Tax with income splitting

      if(law.le.2024) then 
         call look(tt(1,1,law),taxinc,4,n,regtax,1d0,-d(2),rt,d)
      else
         rt=.038
         regtax=rt*taxinc
      endif
c Alternate Tax (See Instructions for Step 5)
      
      deduc=max(c(24),c(3))
      if(m.eq.2.or.m.eq.4) then
         altagi=taxinc+deduc+c(181)
         altagi=taxinc+deduc+c(221)+c(181)
         if(d(9).ge.1d0) then 
            altinc=max(0d0,altagi-32000d0) 
         else
            altinc=max(0d0,altagi-13500d0)
         endif
         altax=(altrate(law)/100d0)*altinc
c IA 1040 instructions (2023 p. 12, 2024 p. 10, 2025 line 4).
c Use taxable income without addbacks for a dependent.
      else if(d(105).gt.0) then
         if(taxinc.ge.5000d0) altax=regtax
      else
         y=taxinc+deduc+c(181)+c(221)
         if(d(9).ge.1d0) then
            altax=max(0d0,y-24000d0)
         else  
            altax=max(0d0,y-9000d0)
         endif
      endif

c Non-refundable Credits

c Refundable Credits
c Joint and head of household alternate tax is on line 5, before
c the credits. The single filer's reduction caps line 12, after them.
      if(m.eq.2.or.m.eq.4) then
         taxbc=max(0d0,min(regtax,altax)-exemp)
      else
         taxbc=min(max(0d0,regtax-exemp),altax)
      endif
      chcr = c(176)*tablki(chcra,7,taxinc,d)
      earncr=.15*c(59)
      crdref=chcr+earncr
      statax=max(0d0,taxbc)-crdref
      credit=exemp+crdref
      gcred=exemp
      return
      end
