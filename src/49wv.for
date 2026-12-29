      subroutine wvtax77(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp*,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in,ssqual,ssqftc
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
c      dimension altmin(1977:1998)                                              
      common/xcom/x(55)
      logical wvitemok
      double precision, parameter :: eps=64*epsilon(1d0)
      integer, parameter :: business(4)=[211,212,214,215]
      integer, parameter :: gains(2)=[68,70]
      integer, parameter :: unearned(8)=[14,19,20,22,23,24,72,224]
      integer omit,fedyr
      double precision itemscale,mill,fd(255),newcut,wages,wtol
      logical payment
      dimension tab77(2,24)
      dimension tab84(2,17),tab84h(2,18)                                        
      dimension tab87(2,5),tab23(2,5,2023:2024),tab25(2,5,2025:last)                                                      
      dimension xmp(1977:last),surtax(1983:1985),sspctlo(2020:last)              
     &,sspcthi(2020:last)
      dimension fcp1(2007:last)                                                 
      dimension fcp2(2007:last)                                                 
      dimension fcp3(2007:last)                                                 
      dimension fcp4(2007:last)                                                 
      dimension fcp5(2007:last)                                                 
      dimension fcp6(2007:last)                                                 
      dimension fcp7(2007:last)                                                 
      dimension fcp8(2007:last)                                                 
c Social Security Benefits (IT140 line32 in 2022)
      data sspctlo/ .35d0,.65d0,3*1.d0,las* 1d0/
      data sspcthi/ .00d0,.00d0,3*0.d0,las*.65d0/
c family tax credit tables (start of phaseout) from form it140
      data fcp1/10210.0d0,10400.0d0,2*10830.0d0,10890.0d0,11170.0d0,            
     &          11490.0d0,11670.0d0,  11770.0d0,11880.0d0,12060.0d0,            
     &          12140.0d0,12490.0d0,  12760.0d0, 12880.d0,13590.d0,
     3          14580d0, 15060d0,15650 /
      data fcp2/13690.0d0,14000.0d0,2*14570.0d0,14710.0d0,15130.0d0,            
     &          15510.0d0,15730.0d0,  15930.0d0,16020.0d0,16240.0d0,            
     &          16460.0d0,16910.0d0,17240d0,17420d0,18310d0,19720d0,
     4          20440d0, 21150/ 
      data fcp3/17170.0d0,17600.0d0,2*18310.0d0,18530.0d0,19090.0d0,            
     &          19530.0d0,19790.0d0,  20090.0d0,20160.0d0,20420.0d0,            
     &          20780.0d0,21330.0d0,  21720.0d0,21960.0d0,23030.d0,
     3          24860d0,25820d0,26650/                      
      data fcp4/20650.0d0,21200.0d0,2*22050.0d0,22350.0d0,23050.0d0,            
     &          23550.0d0,23850.0d0,  24250.0d0,24300.0d0,24600.0d0,            
     &          25100.0d0,25750.0d0,  26200.0d0,26500.0d0,27750.d0,
     3          30000d0,31200d0,32150/                      
      data fcp5/24130.0d0,24800.0d0,2*25790.0d0,26170.0d0,27010.0d0,
     &          27570.0d0,27910.0d0,  28410.0d0,28440.0d0,28780.0d0,            
     &          29420.0d0,30170.0d0,  30680.0d0,31040.0d0,32470.d0,
     3          35140d0,36580d0,37650/   
      data fcp6/27610.0d0,28400.0d0,2*29530.0d0,29990.0d0,30970.0d0,            
     &          31590.0d0,31970.0d0,  32570.0d0,32580.0d0,32960.0d0,            
     &          33740.0d0,34590.0d0,  35160.0d0,35580.0d0,37190.d0,
     3          40280d0,41960d0,43150/                      
      data fcp7/31090.0d0,32000.0d0,2*33270.0d0,33810.0d0,34930.0d0,            
     &          35610.0d0,36030.0d0,2*36730.0d0,37140.0d0,38060.0d0,            
     &          39010.0d0,39640.0d0,            40120.0d0,41910.d0,
     3          45420d0,47340d0,48650/                                
      data fcp8/34570.0d0,35600.0d0,2*37010.0d0,37630.0d0,38890.0d0,            
     &          39630.0d0,40090.0d0,2*40890.0d0,41320.0d0,42380.0d0,            
     &          43430.0d0,44120.0d0,            44660.0d0,46630.d0,
     3          50560d0,52720d0,54150/                                
      data tab77/                                                               
     &      2000.0d0,  2.10d0,   4000.0d0,  2.3d0,  6000.0d0,  2.8d0,           
     2      8000.0d0,  3.20d0,  10000.0d0,  3.5d0, 12000.0d0,  4.0d0,           
     3     14000.0d0,  4.60d0,  16000.0d0,  4.9d0, 18000.0d0,  5.3d0,           
     4     20000.0d0,  5.40d0,  22000.0d0,  6.0d0, 26000.0d0,  6.1d0,           
     5     32000.0d0,  6.50d0,  38000.0d0,  6.8d0, 44000.0d0,  7.2d0,           
     6     50000.0d0,  7.50d0,  60000.0d0,  7.9d0, 70000.0d0,  8.2d0,           
     7     80000.0d0,  8.60d0,  90000.0d0,  8.8d0,100000.0d0,  9.1d0,           
     8    150000.0d0,  9.30d0, 200000.0d0,  9.5d0,     1.e20,  9.6d0 /          
      data tab84/                                                               
     &      2000.0d0, 2.10d0 ,   4000.0d0,  2.30d0 ,  6000.0d0, 2.8d0,          
     &      8000.0d0, 3.20d0 ,  10000.0d0,  3.50d0 , 12000.0d0, 4.0d0,          
     &     14000.0d0, 5.30d0 ,  16000.0d0,  5.90d0 , 18000.0d0, 6.8d0,          
     &     20000.0d0, 7.40d0 ,  22000.0d0,  8.20d0 , 26000.0d0, 9.2d0,          
     &     32000.0d0,10.50d0 ,  38000.0d0, 11.60d0 , 44000.0d0,12.6d0,          
     &     60000.0d0,12.90d0 ,      1.e20, 13.0d0/                              
      data tab84h/                                                              
     &      2000.0d0, 2.10d0 ,   4000.0d0,  2.30d0 , 6000.0d0, 2.8d0,           
     &      8000.0d0, 3.20d0 ,  10000.0d0,  3.50d0 ,12000.0d0, 3.8d0,           
     &     14000.0d0, 4.70d0 ,  16000.0d0,  5.30d0 ,18000.0d0, 6.1d0,           
     &     20000.0d0, 6.60d0 ,  22000.0d0,  7.40d0 ,26000.0d0, 8.2d0,           
     &     32000.0d0, 9.50d0 ,  38000.0d0, 10.40d0 ,44000.0d0,11.4d0,           
     &     60000.0d0,11.60d0 ,  70000.0d0, 11.70d0 ,    1.e20,13.0d0/           

      data tab87/                                                               
     7     10000.0d0,  3.0d0 ,  25000.0d0, 4.00d0  ,40000.0d0,4.50d0,          
     &     60000.0d0,  6.0d0 ,      1.e20, 6.50d0/
      data tab23/                              
     3     10000.0d0,2.36d0,  25000.0d0,3.15d0,  40000d0,3.540d0,          
     &     60000.0d0,4.72d0,      1.e20,5.12d0,     
     4       10000d0,2.36d0,    25000d0,3.15d0,  40000d0,3.540d0,
     &       60000d0,4.72d0,       1d20,5.12d0/
      data tab25/
     5 10000,2.22d0,25000,2.96d0,40000,3.33d0,60000,4.44d0,1d20,4.82d0/
c "exemption allowance is" in instructions
      data xmp/6*600.0d0,700.0d0,3*800.0d0,38*2000.0d0,las*2000.d0/                      
      data surtax/ 1.090d0, 1.120d0, 1.060d0/                                   
      mst = int(d(2))                                                        
c Joint rates under W. Va. Code 11-21-4c(b) and 11-21-4d(c),
c 1983 SB 310.
      if(mst.eq.4) mst=mstsurv(mst)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
      fagi= c(2)
      agi = fagi
c Option 79 shifts WV law, but nlaw used the federal year.
      fedyr=int(d(101))
      omit=int(extnd(49))
c Keep the dividend marker out of the WV deduction and tax base.
      if(law.le.1982.and.in(fedyr,1987,1990)) agi=cleanfagi(d,c)
      if(in(law,1983,1986)) then
c WV 1984 SB 82 excludes taxable benefits back to 1983.
c Remove only the taxable part of taxsim's artificial dividend.
        fd=d
        if(omit.gt.0) fd(omit)=0d0
c law79 (<=1986) and law87 (2001-02) already remove the .001
c CLI dividend offset federally.
        mill=0d0
        if(fedyr.ge.1987.and.fedyr.ne.2001.and.fedyr.ne.2002)
     &    mill=min(.001d0,max(0d0,c(4)))
        ssremoved=0d0
        if(fedyr.le.1986) then
c Law79 retains income before UI and taxable Social Security.
          agi=c(65)-c(17)+c(6)-mill
          ui=c(78)
c IRC 85. Correct the mill's indirect effect only in years of
c partial inclusion, using the same bases as law79.
          if(fedyr.ge.1979.and.mill.gt.0d0.and.ui.gt.0d0) then
            base=20000d0
            if(mst.eq.2) base=25000d0
            if(fedyr.ge.1982) then
              base=12000d0
              if(mst.eq.2) base=18000d0
            endif
            if(mst.eq.6) base=0d0
            uibase=agi+c(32)+fd(82)
            if(fedyr.le.1983) uibase=uibase+c(82)
            ui=min(ui,max(0d0,(uibase-base)/2))
          endif
          agi=agi+ui
        else if(fedyr.ge.2021.and.c(226).gt.0d0) then
c Form 461 binds. Both law87 and law24 cap d17 and Schedule E
c via form461, keeping nonprop (21) outside the cap. Use eblf
c directly so dependent filers (d(7)=0) keep their single cap.
          allowed=eblf(fedyr,fd)
          agi=fd(11)+fd(21)+allowed+sum(fd(unearned))+(c(4)-mill)
     &       +c(6)+c(78)-c(17)
        else if(c(37).gt.0d0.and.c(226).eq.0d0.and.
     &          fedyr.ne.2020) then
c Law87 and law24 add benefits to both AGI and total income.
c Positive federal earnings retain wages and business income
c before benefits. Undo the SE adjustment in earnings before
c applying federal adjustments. The remaining CSV income outside
c the federal subtotals is interest and pensions.
          seded=c(175)/2
          if(in(fedyr,2011,2012)) seded=c(214)
          agi=c(37)+(seded-c(17))+(c(4)-mill)+c(6)+c(8)+c(78)
     &        +sum(d(unearned),mask=unearned.ne.omit)
        else
c Floored earnings or the separate 2020 charitable
c adjustment can break that identity. Remove the mill
c before subtracting the taxable benefits in these cases.
          ssremoved=c(79)
          agi=(fagi-mill)-ssremoved
        endif
      endif

c 2earner deduc                                                                 
      if(law.ge.1982.and.law.le.1986)agi = agi+c(32)
c Schedule M and FTC-1 test income before the refund subtraction.
      ssqual=.false.
      if(law.ge.2020) then
         call wvbenefits(d,c,flate,agi,ss,err,ssqual)
         ftcagi=agi
      else if(law.ge.2008) then
         call wvbenefits(d,c,flate,ftcagi,ssftc,err,ssqftc)
      else
         ftcagi=agi
         err=0d0
      endif
c State Income Tax Refund
      if(law.ge.1984) agi = agi-d(22)
c Schedule M applies the annual share before the senior offset.
      ssexmp=0d0
      if(ssqual) ssexmp=sspctlo(law)*ss
c Senior citizen or disability deduction                                        
      pen=d(20)+d(72)
      olded = 0.         
      oldedt=0d0
      oldeds=0d0           
      pent=0d0
      pens=0d0
      ssbent=0
      ssbens=0                   
      if(d(9).gt.0d0) then
         if(d(205).ge.65.and.d(206).ge.65) then
           pent=pen/2
           pens=pen/2
           ssbent=c(79)/2
           ssbens=c(79)/2
         else
            if(d(205).gt.65) then 
               pent=pen
               ssbent=c(79)
            endif
            if(d(206).gt.65) then 
               pens=pen
               ssbens=c(79)
            endif
         endif
c         agi=agi-ssexmp
         call splitagi(agi,pent,pens,d,c,agit,agis)
         if(d(205).ge.65d0) then 
            oldedt=max(0d0,min(8000d0,agit)-ssbent)
         endif
         if(d(206).ge.65d0) then 
            oldeds=max(0d0,min(8000d0,agis)-ssbens)
         endif
         olded=oldedt+oldeds
      endif

       if(d(205).ge.65.or.d(206).ge.65.or.d(9).gt.0) then
         if(law.le.1979) then
c 1976 HB 904 11-21-12(c)(6): 1977-79 senior subtraction covers
c qualifying pensions/annuities up to $8,000 per person (before
c 1980 HB 1384 broadened the deduction to other income).
c Only pensions included in federal income qualify.
            if(omit.eq.20) pen=d(72)
            if(omit.eq.72) pen=d(20)
            sendedt=0d0
            sendeds=0d0
            if(d(205).eq.0d0.and.d(206).eq.0d0.and.d(9).gt.0d0) then
               sended=twn(pen,0d0,8000d0*d(9))
            else
               call penalloc(d,pen,65,pent,pens)
               if(d(205).ge.65d0) sendedt=twn(pent,0d0,8000d0)
               if(d(206).ge.65d0) sendeds=twn(pens,0d0,8000d0)
               sended=sendedt+sendeds
            endif
            ssded=0d0
            subtr=sended
         else
            if(law.ge.2020) then
               call wvbenalloc(d,c,agi,ss,65,flate,
     &            agit,agis,ssbent,ssbens)
            else
               call splitagi(agi,0d0,0d0,d,c,agit,agis)
            endif
            ssdedt=0d0
            ssdeds=0d0
            if(ssqual) then
               ssdedt=sspctlo(law)*ssbent
               ssdeds=sspctlo(law)*ssbens
            endif
            ssded=ssdedt+ssdeds
c Schedule M line 45: only the income of a spouse aged 65 or
c older qualifies for the senior citizen deduction.
            sendedt=0d0
            sendeds=0d0
            if(d(205).ge.65d0)
     &         sendedt=max(twn(agit,0d0,8000d0)-ssdedt,0d0)
            if(d(206).ge.65d0)
     &         sendeds=max(twn(agis,0d0,8000d0)-ssdeds,0d0)
            sended=sendedt+sendeds
            subtr=ssded+sended
         endif
      else
         subtr=ssexmp
      endif
      agi=agi-subtr
       

c W. Va. Code 11-21-14 and -15 (1961 SB 106). A federal
c itemizer may elect WV itemization without any income taxes.
      stded=0d0
      xitded=0d0
      if(law.le.1982) then
         stded=min(.1*max(0d0,agi),1000d0)
c Option 49 may already have removed an income tax.
         fd=d
         if(omit.gt.0) fd(omit)=0d0
c Law87 saves uncapped items in c(30) and omits d(55).
c Apply option 61 only after excluding state income tax.
         if(in(fedyr,1987,1990)) then
            xitded=max(0d0,c(30)-fd(50))
            if(extnd(61).gt.0d0) xitded=min(xitded,extnd(61))
         else
c After 1990 limits or sales tax can change the state payment.
            othtax=fd(55)
            if(fedyr.le.1986) othtax=othtax+fd(50)
            xitded=max(0d0,c(24)-othtax)
         endif
         xitded=xitded*c(26)
      else if(law.le.1986) then
c Option 49 clears one slot for nlaw, then restores it before
c the state call. Slots 11 and 17 already combine spouses.
         wages=0d0
c The joint trial can move both wages by large amounts in
c opposite directions. Count each increment before it offsets.
         if(omit.ne.11) wages=abs(x(11))+abs(x(12))
     &        +abs(d(85)-x(11))+abs(d(86)-x(12))
         sescale=0d0
         if(omit.ne.17) sescale=abs(d(17)-d(216))+abs(d(216))
         pay=wages+abs(fd(21))
         earnscale=wages+sescale+sum(abs(fd(business)))
c Only the allowed capital loss reaches AGI at a binding limit.
         cgscale=sum(abs(d(gains)),mask=gains.ne.omit)
c IRC 1211(b). Law79 uses $2,000 in 1977, then $3,000.
         cglim=merge(2000d0,3000d0,fedyr.eq.1977)/sep
         if(c(5).lt.0d0.and.(c(6).le.-cglim.or.
     &      (fedyr.le.1986.and.c(6).eq.-max(c(65),0d0))))
     &      cgscale=abs(c(6))
c Law79 still includes rents and S corporations under option 86.
c Later routines substitute d(142) for all of Schedule E.
         buscale=sescale+sum(abs(d(business)),mask=business.ne.omit)
         if(fedyr.ge.1987.and.extnd(86).gt.0d0) then
            buscale=buscale+abs(c(8))
         else
            if(omit.ne.213) buscale=buscale+abs(d(213))
            if(omit.ne.79) then
               if(extnd(89).gt.0d0) then
c The original state and rent survive in 79 even if 49 clears
c their direct business slots. Include any marginal step on 79.
                  step79=d(79)-(x(17)+x(3)+x(23))
                  buscale=buscale+abs(x(17))+abs(x(3))
     &                    +abs(x(23))+abs(step79)
               else
                  buscale=buscale+abs(d(79))
               endif
            endif
         endif
c Both law87 and law24 add only the allowed business loss when
c Form 461 binds.
         if(fedyr.ge.2021.and.c(226).gt.0d0) then
            buscale=abs(allowed)
         endif
         agiscale=pay+buscale+cgscale+abs(c(4)-mill)+abs(c(78))
     &      +abs(c(17))+abs(subtr)
     &      +abs(ssremoved)
         if(fedyr.ge.1987) then
            agiscale=agiscale+sum(abs(d(unearned)),
     &                            mask=unearned.ne.omit)
         else
            if(omit.ne.20) agiscale=agiscale+abs(d(20))
            if(omit.ne.14) then
               if(fedyr.ne.1981) then
                  agiscale=agiscale+abs(d(14))
               else if(c(4)-mill.gt.0d0) then
c In 1981 negative interest can offset dividends inside c(4).
                  agiscale=agiscale+2*max(0d0,-d(14))
               endif
            endif
         endif
         stded=min(.1d0*max(0d0,agi),1000d0)
         stdscale=stded
         if(stded.lt.1000d0) stdscale=agiscale
         payment=omit.ne.50.and.int(extnd(91)).ne.1
         call wvitems(fd,c,fedyr,sep,mill,gross,room,sales,
     &                subject,phlim,phrate)
         cutback=phrate*min(phlim,.8d0*max(0d0,subject))
         nprice=0
      endif

c WV 11-21-16(a). The selected federal year determines entitlement.
c WV sets its value, including the substitute in 1988 HB 4472.
      exemp=c(68)*xmp(law)
c Section 11-21-16(c) adds an exemption without raising family size.
      if(law.ge.1987.and.mst.eq.5) exemp = exemp + xmp(law)                     
      if(law.ge.1987.and.fedyr.ge.1987.and.d(105).gt.0d0)
     &   exemp=500d0

c Price the itemized return first. WV keeps deductible sales
c tax but excludes income taxes from federal items.
c Section 11-21-15 requires federal itemization. A forced
c standard return can still have gifts in c(21) and c(22).
    5 if(in(law,1983,1986).and.d(4).ne.-2d0) then
         xitded=gross+min(sales,room)-cutback
c Separate signed otheritem from the nonnegative payments.
         itemscale=abs(gross-fd(66))+abs(fd(66))
     &            +min(sales,room)+cutback
         if(phlim.gt.0d0.and.
     &      cutback.lt.phrate*.8d0*max(0d0,subject))
     &      itemscale=itemscale+phrate*.03d0*agiscale
         if(fedyr.ge.2025.and.fagi.gt.500000d0/sep.and.
     &      fagi.lt.600000d0/sep)
     &      itemscale=itemscale+(.3d0/sep)*agiscale
         if(xitded-stded.le.eps*(itemscale+stdscale)) xitded=0d0
      endif
   10 deduc=max(stded,xitded)
      taxinc=max(0d0,agi-exemp-deduc)

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c Round Schedule SE cents only after removing the dividend marker.
      exclagi=ftcagi
      if(law.lt.2008) exclagi=cleanfagi(d,c)
c The booklets round every entry to whole dollars, so option 88
c rounds once, with an allowance for a half dollar held short.
c For 1996 exactly half a dollar or half a cent rounds up.
      if(law.eq.1996.and.int(extnd(88)).ge.1) then
         exclagi=wdollar(exclagi,d)
      elseif(law.eq.1996) then
         exclagi=wcent(exclagi,d)
      elseif(int(extnd(88)).ge.1) then
         exclagi=dnint(exclagi+8d0*spacing(exclagi))
      else
         exclagi=dnint(100d0*exclagi)/100d0
      endif
c Section 11-21-10(c) counts compensation and net SE earnings.
c Use federal EIC earnings before eligibility, excluding nonprop.
      if(law.ge.1996.and.exclagi.le.10000.d0/sep) then
         earned=c(255)
         if(d(101).lt.1987d0) earned=c(37)
         earned=min(10000d0/sep,earned)
c 1996 SB 17, 11-21-10(a): half cap, receipts after June 30.
c Without receipt dates assume earnings spread evenly.
         if(law.eq.1996) earned=max(0d0,earned)/2
         taxinc=max(0d0,taxinc-earned)
      endif
c State Tax Calculation                                                         
      taxy = taxinc                                                             
      if(mst.eq.2.or.mst.eq.5)taxy=taxinc/2.                                    
      if(law.le.1982) then                                                      
        call look(tab77,taxy,24,n,statax,1.0d00,0.0d0,rt,d)                  
        if(mst.eq.2.or.mst.eq.5)statax=statax*2.                                
      else if(law.le.1986) then
c Keep the continuous tax base intact, including at a band edge.
        taxscale=agiscale+abs(exemp)
        if(xitded.gt.0d0) then
          taxscale=taxscale+itemscale
        else
          taxscale=taxscale+stded
        endif
        tol=eps*taxscale
        wtol=tol
        if(mst.eq.2.or.mst.eq.5) wtol=tol/2
        if(mst.eq.4.or.mst.eq.7) then
          call wvlook(tab84h,18,taxy,wtol,statax,rt,d)
        else
          call wvlook(tab84,17,taxy,wtol,statax,rt,d)
        endif
c Sections 11-21-4c through -4e. Prorate the two tentative taxes
c at April 1, 1983 without first rounding the blended rates.
        if(law.eq.1983) then
          call wvlook(tab77,24,taxy,wtol,first,rt1,d)
          statax=(first+3*statax)/4
          rt=(rt1+3*rt)/4
        endif
        if(mst.eq.2.or.mst.eq.5) statax=statax*2
      elseif(in(law,1987,2022)) then                                                 
        taxy=taxinc*sep                                                         
        call look(tab87,taxy,5,n,stat,1.0d00,0.0d0,rt,d)                     
        statax = stat/sep                                                       
      elseif(in(law,2022,2024)) then 
        taxy=taxinc*sep
        call look(tab23(1,1,law),taxy,5,n,stat,1d0,0d0,rt,d)
        statax=stat/sep
      elseif(law.ge.2025) then
        taxy=taxinc*sep
        call look(tab25,taxy,5,n,stat,1d0,0d0,rt,d)
        statax=stat/sep
      endif       
                                                                     
c 1983 SB 310, section 11-21-3(a)(2). No supplement at the cutoff.
c https://code.wvlegislature.gov/11-21-3/ (Signed Bills, 1983)
      if(in(law,1983,1985)) then
        cut=10000d0
        if(mst.eq.2) cut=20000d0
        if(taxinc-cut.gt.tol) statax=surtax(law)*statax
      endif

c Section 11-21-3(a)(3). 2009 HB 2401 ends the minimum tax after
c 2009. Its start on April 1, 1983 leaves the 1983 amount open.
c Federal years before 1983 can also have the add-on tax, c(63).
c Through 1982 law79 drops an itemizer's deductions when no regular
c tax is due, from the minimum tax too. That tax is too high, so
c leave West Virginia's out. State tax alone doesn't count here: it
c would switch this test on and off from pass to pass.
      othded=c(30)
      if(omit.ne.50) othded=othded-d(50)
      if(in(law,1984,2009).and..not.(fedyr.le.1982.and.
     &   c(26).eq.0d0.and.c(29).le.0d0.and.othded.gt.c(3))) then
        amt=max(0d0,.25d0*(c(63)+c(70))-statax)
        statax=statax+amt
      endif

c Price the federal election with this candidate's WV tax.
      if(in(law,1983,1986).and.xitded.gt.0d0) then
        statepaid=0d0
        electtol=eps*itemscale
        if(payment) then
c Replacing sales by income tax can only increase WV tax.
          if(sales.gt.0d0.and.statax-sales.gt.tol) then
            sales=0d0
            goto 5
          endif
          if(sales.eq.0d0) then
            statepaid=min(statax,room)
            if(statax.gt.0d0.and.statax.lt.room) then
              electtol=tol
            else
              electtol=electtol+eps*statepaid
            endif
          endif
        endif
c IRC 68. Start without the payment. The reduction can only
c increase, bounded by the AGI limit. Between supplement cliffs
c its slope is at most .80 * .1456. Stop on an unchanged amount
c or after 40 monotone refinements. No prior election is read.
        newcut=phrate*min(phlim,.8d0*max(0d0,subject+statepaid))
        if(newcut.gt.cutback.and.nprice.lt.40) then
          cutback=newcut
          nprice=nprice+1
          goto 5
        endif
c Law79 includes other income taxes only on the federal side.
        total=xitded+statepaid
        if(fedyr.le.1986) then
          total=total+fd(55)
          electtol=electtol+eps*abs(fd(55))
        endif
        if(.not.wvitemok(d,c,fedyr,sep,total,
     &                   electtol,eps*earnscale)) then
          xitded=0d0
          goto 10
        endif
      endif

c Credits
      taxbc=statax
      credit=0.                                                                 
      pcred =0.                                                                 
      famcrd =0.                                                                
      nsteps=0
      perc=0d0

c Child Care Credit
      if(law.le.2023) then 
         chcr=0d0
      else
         chcr=.5d0*c(53)
      endif

c Family Tax Credit is a new credit in 2007                                     
      nexemp = int(c(68))                                                  
      if(statax.gt.0.and.law.ge.2007.and.nexemp.gt.0) then                      
         if(nexemp.eq.1) fcp = fcp1(law)/sep                                     
         if(nexemp.eq.2) fcp = fcp2(law)/sep                                     
         if(nexemp.eq.3) fcp = fcp3(law)/sep                                     
         if(nexemp.eq.4) fcp = fcp4(law)/sep                                     
         if(nexemp.eq.5) fcp = fcp5(law)/sep                                     
         if(nexemp.eq.6) fcp = fcp6(law)/sep                                     
         if(nexemp.eq.7) fcp = fcp7(law)/sep                                     
         if(nexemp.ge.8) fcp = fcp8(law)/sep
c 2008-2021 FTC-1, WV 11-21-22b. Apply $300 steps only
c under option 88/30. Smooth only within the eligible range.
         if(law.ge.2008) then
            if(int(extnd(88)).ge.1) then
               excess=max(0d0,wdollar(ftcagi,d)-fcp)
               nsteps=ceiling(min(10d0,excess*sep/300d0))
               famcrd=statax*(10-nsteps)/10d0
            else
               excess=max(0d0,ftcagi-fcp)
               perc=.01d0*max(0d0,100d0-10d0*excess/(300d0/sep))
               if(wcent(ftcagi,d).gt.wcent(fcp+2700d0/sep,d)) perc=0d0
               famcrd=perc*statax
            endif
         else if(fagi.le.fcp) then
            famcrd = .5*statax
         else
            perc = .01*max(0.0d0,50-5*(fagi-fcp)/(300.d0/sep))
            famcrd = perc * statax
         endif
c Section 11-21-22 bars federal AMT payers starting in 2009. The
c minimum tax of federal years before 1987 can miss deductions,
c so it doesn't take the credit away.
         if(law.ge.2009.and.d(101).ge.1987d0.and.
     &      wcent(c(70),d).gt.0d0) famcrd=0d0
         if(d(105).gt.0.d0) famcrd = 0.d0                                     
         statax = max(0.d0,statax - famcrd-chcr)
      endif

      pcred=wvhomestead(d,c,statax,law,flate,ftcagi,err)
      statax = statax - pcred                         
      credit = credit + famcrd + pcred                                          
      return                                                                    
      end                                                                       
      
      subroutine wvlook(table,n,y,tol,tax,rate,d)
c Look returns the rate above an exact breakpoint. Correct only
c that display when cancellation leaves y just below the boundary.
      implicit double precision(a-h,o-z)
      dimension table(2,n),d(255)
      call look(table,y,n,k,tax,1d0,0d0,rate,d)
      do i=1,n-1
        if(y.ge.table(1,i)) cycle
        if(table(1,i)-y.le.tol) rate=table(2,i+1)/100
        exit
      enddo
      end

      subroutine wvitems(d,c,fedyr,sep,mill,gross,room,sales,
     &                   subject,phlim,phrate)
c Federal potential deductions before the candidate payment.
c d reflects any suppression by option 49, as in the federal run.
      implicit double precision(a-h,o-z)
      integer fedyr,sep
      double precision mill
      dimension d(255),c(255),phase(1991:2009)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,st(24)
      data phase/100000,105250,108450,111800,114700,117950,
     &     121200,124500,126600,128950,132950,137300,
     &     139500,142700,145950,150500,156400,159950,166800/
      room=huge(1d0)
      sales=0d0
      subject=0d0
      phlim=0d0
      phrate=0d0
      if(fedyr.le.1986) then
c Law79 can drop charity from both c(23) and c(30) on the
c automatic trial. Its allowed cash and assets survive in 21/22.
        casu=max(0d0,d(61)-100)
        if(fedyr.ge.1983) casu=max(0d0,casu-.1d0*max(0d0,c(2)))
        gross=c(20)+c(25)+sum(d(51:54))+d(56)+d(57)
     &       +casu+d(63)+d(66)+c(21)+c(22)
        return
      endif

c Federal AGI for the limits. c(91) includes the effect of the
c artificial dividend on taxable benefits in law87 and law24.
      fagi=c(2)-mill*c(91)
      if(fedyr.ge.2018) then
c Schedule A line 5. c(147) excludes the entire allowed SALT
c amount. Restore property first, then only the available room.
        cap=saltlimf(fedyr)/sep
        if(fedyr.ge.2025) cap=cap-.3d0/sep*
     &     min(100000d0,max(0d0,fagi-500000d0/sep))
        if(extnd(8).gt.0d0) cap=max(10000d0,extnd(11),
     &     extnd(8)-extnd(10)/100*(fagi-extnd(9)))/sep
        if(extnd(8).eq.-1d0) cap=0d0
        prop=min(cap,d(51)+d(54))
        gross=c(147)+prop
        room=max(0d0,cap-prop)
        if(room.gt.0d0) then
          saved=hy
          sales=saletx(d,fedyr)
          hy=saved
        endif
        return
      endif
      gross=c(30)-d(50)
      if(fedyr.ge.2004.and.fedyr.le.2013) then
        sales=d(52)
        gross=c(30)-max(d(50),sales)
      endif

c IRC 68. Law87 retains only the smaller of the two limits,
c evaluated at the preceding payment. Reprice the eligible
c portion (deduc1 less investment interest) at this payment.
      if(fedyr.lt.1991.or.(fedyr.ge.2010.and.fedyr.le.2012))return
      subject=c(23)+d(51)+d(54)+c(31)+c(97)+d(66)-d(57)-d(168)
      if(fedyr.le.1993) subject=subject+d(26)
      if(fedyr.eq.2009) subject=subject+d(55)
      phrate=1d0
      if(fedyr.ge.2006.and.fedyr.le.2007) phrate=2d0/3
      if(fedyr.ge.2008.and.fedyr.le.2009) phrate=1d0/3
c Section 68 gives surviving spouses the joint threshold.
      mst=mstsurv(int(d(2)))
      select case(fedyr)
      case(1991:2009)
        start=phase(fedyr)/sep
      case(2013)
        start=filing(mst,250000.,300000.,275000.,150000.)
      case(2014)
        start=filing(mst,254200.,305050.,279650.,152525.)
      case(2015)
        start=filing(mst,258250.,309900.,284050.,154950.)
      case(2016)
        start=filing(mst,259400.,311300.,285350.,155650.)
      case(2017)
        start=filing(mst,261500.,313800.,287650.,156900.)
      end select
      phlim=.03d0*max(0d0,fagi-start)
      end

      logical function wvitemok(d,c,fedyr,sep,total,itemtol,earntol)
c Use the federal election regime even when WV law differs.
      implicit double precision(a-h,o-z)
      integer fedyr,sep,omit
      double precision itemtol
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c nlaw gives a surviving spouse the joint bracket (IRC 1(a)).
      mst=mstsurv(int(d(2)))
      direct=0d0
      omit=int(extnd(49))
c IRC 63. The automatic trial compares full items against the
c standard alternative, including any direct charitable deduction.
      if(fedyr.ge.1987) then
        if(fedyr.eq.2021.and.omit.ne.58)
     &    direct=min(d(58),merge(600d0,300d0,mst.eq.2))
        wvitemok=(d(4).eq.-1d0.and.omit.ne.4).or.
     &           total-(c(3)+direct).gt.itemtol
        return
      endif
      if(d(4).ne.-1d0.or.omit.eq.4) then
        gift=c(21)+c(22)
        if(fedyr.eq.1982.or.fedyr.eq.1983)
     &    direct=.25d0*min(100d0/sep,gift)
        if(fedyr.eq.1984) direct=.25d0*min(300d0/sep,gift)
        if(fedyr.eq.1985) direct=.5d0*gift
        if(extnd(55).gt.0d0) direct=0d0
        if(fedyr.eq.1986) direct=gift
      endif
c Law79 saves the printed bracket through 1984. For 1985-86
c replace its indexed estimate with the Schedule A amounts.
      zba=c(177)
      if(fedyr.eq.1985) zba=filing(mst,2390.,3540.,2390.,1770.)
      if(fedyr.eq.1986) zba=filing(mst,2480.,3670.,2480.,1835.)
      gap=total-(zba+direct)
      wvitemok=gap.gt.itemtol
c IRC 63(e),(g)(3). A dependent must itemize if both earnings
c and items fall short. The filing threshold does not apply.
      if(d(105).gt.0d0.and.zba-total.gt.itemtol.and.
     &   zba-c(37).gt.earntol) wvitemok=.true.
      end

      subroutine wvtax(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      common/cficachg/foasdi,femtx
      dimension payroll(255)
      if(law.ge.2009) call wvfederalamt()
c Keep restored pay out of splitagi and gross benefits out
c of homestead income when omitted from the return.
      i49=int(extnd(49))
      if(any(i49.eq.[11,17,20,72,82,91,211,212,214,215]))
     &   d(i49)=0d0
      if(i49.eq.11) d(85:86)=0d0
      if(i49.eq.17) d(216)=0d0
      if(i49.eq.82) d(180)=0d0
c Before the federal deduction began, WV's historical split
c uses half the SE tax to allocate income between spouses.
c Reprice only that split, keeping the actual payroll bases.
      if(d(101).lt.1990.and.d(2).eq.2d0.and.
     &   any(i49.eq.[11,17,211,212,214,215])) then
         baseo=foasdi
         baseh=femtx
         call sstax(d,payroll,int(d(101)))
         foasdi=baseo
         femtx=baseh
         c(209:210)=payroll(209:210)
      endif
      if(law.le.2021) then
         call wvtax77(d,c,statax,law,flate)
      else
         call wvtax22(d,c,statax,law,flate)
      endif
      contains
c Reprice Form 6251 for WV only. Keep the federal election,
c gain rates, exemption phase-out and regular tax comparison.
      subroutine wvfederalamt()
      implicit double precision(a-h,o-z)
      dimension fd(255),saved(255)
      common/newshr/fed(255)
      common/cficachg/foasdi,femtx
      common/psubr/ dummy(13),extnd(0:100)
      logical isexe,agevars,depvars,ispuf,waspuf
      common/comexe/isexe,agevars,depvars,ispuf
      ifed=int(d(101))
      if(ifed.lt.1987.or.c(70).le.0d0) return
c Undo statax scaling before applying federal law and option 49.
      fd=d
      fd(11:99)=d(11:99)*flate
      fd(111:199)=d(111:199)*flate
      fd(211:216)=d(211:216)*flate
      fd(224)=d(224)*flate
c As for Maine Schedule R, remove the dividend once, including
c from the exemption phase-out, before testing cents of AMT.
      waspuf=ispuf
      if(.not.ispuf) then
         fd(12)=fd(12)-.001d0
         if(extnd(86).le.0d0.or.d(176).eq.d(12)) fd(176)=fd(12)
         ispuf=.true.
      endif
      saved=fed
      soasdi=foasdi
      semtx=femtx
      call nlaw_salt(fd,ifed,c(208)*flate)
      c(70)=fed(70)/flate
      fed=saved
      foasdi=soasdi
      femtx=semtx
      ispuf=waspuf
      end subroutine wvfederalamt
      end subroutine wvtax

c W. Va. Code 11-21-12(c)(8), Schedule M. The dividend added by
c taxsim affects both AGI and the section 86 benefits worksheet.
      subroutine wvbenefits(d,c,flate,fagi,taxable,err,ssqual)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255),dd(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      logical ssqual,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
c nlaw restores the input it cleared. Match its federal pass,
c including the actual marginal trial, without changing d.
      dd=d
      i49=int(extnd(49))
      if(i49.ge.1.and.i49.le.255) dd(i49)=0d0
      iyr=int(d(101))
      offset=.001d0/flate
c Option 49, PUF, law60/law79 (<=1986) and law87 (2001-02)
c already removed the dividend offset.
      if(ispuf.or.i49.eq.12.or.iyr.le.1986.or.iyr.eq.2001.or.
     &   iyr.eq.2002) offset=0d0
      fagi=c(2)-offset
      taxable=c(79)
      ui=c(78)
c The dividend cannot affect benefits supplied under option 86.
c law87 flags that override in c(227) on the federal pass.
      if(taxable.gt.0d0.and.c(227).eq.0d0.and.offset.gt.0d0) then
c tax01 reuses c(152). Recover provisional income from AGI,
c taxable and gross benefits. Pub. 915 Worksheet 1 includes UI
c before the 2020 exclusion and precedes the 2020 line 10b
c cash gift c(235). Use the federal base in c(203).
         provisional=fagi-c(79)+.5d0*c(84)
         if(iyr.eq.2020) then
            ui=dd(82)
            provisional=provisional+ui-c(78)+c(235)
         endif
         excess=max(0d0,provisional-c(203))
         if(iyr.le.1993) then
            taxable=.5d0*min(excess,c(84))
         else
            band=filing(int(d(2)),9000.,12000.,9000.,0.)/flate
            taxable=min(.85d0*c(84),.5d0*min(excess,band,c(84))
     &              +.85d0*max(0d0,excess-band))
         endif
         fagi=fagi-c(79)+taxable
      endif
c law87 and law24 total income. Count only the taxable benefit
c and the UI used above. Slots 19,22,23,24,72 are trial inputs.
      scale=abs(c(4)-offset)+abs(dd(14))+abs(dd(19))+abs(dd(20))
     &     +abs(dd(21))+abs(dd(22))+abs(dd(23))+abs(dd(24))
     &     +abs(dd(72))+abs(ui)+abs(taxable)
c Wages and SE are combined before option 49. Count base spouse
c wages and mtr=11 trial increments before cancellation.
      if(i49.ne.11) scale=scale+(abs(x(11))+abs(x(12)))/flate
     &     +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
c Schedule D: a binding loss limit replaces the whole sum.
      if(c(5).lt.c(6)) then
         scale=scale+abs(c(6))
      else
         scale=scale+abs(dd(68))+abs(dd(70))+abs(dd(18))
      endif
c law87 adds only the allowed business loss. Recover it from
c Schedule C, Schedule E and the Form 461 disallowance. law24
c instead adds the gross terms and the add-back to total income.
      if(iyr.le.2023.and.c(226).gt.0d0) then
         schedc=dd(17)+dd(211)+dd(214)+dd(212)+dd(215)
         scale=scale+abs(schedc+c(8)+c(226))
      else
         if(i49.ne.17) scale=scale+abs(d(17)-d(216))+abs(d(216))
         if(extnd(86).gt.0d0) then
c Schedule E total replaces all of its components.
            scale=scale+abs(c(8))
         else
c Option 89 also folded 211 and 212 into 79 before the clear.
c Count each once if it survives by either route.
            other=dd(79)
            if(extnd(89).gt.0d0.and.i49.ne.79) then
               other=other-d(211)-d(212)
               dd(211)=d(211)
               dd(212)=d(212)
            endif
            scale=scale+abs(c(151))+abs(dd(74))+abs(dd(75))
     &           +abs(dd(76))+abs(dd(77))+abs(dd(78))
     &           +abs(other)+abs(dd(213))
         endif
         scale=scale+abs(dd(211))+abs(dd(212))
     &        +abs(dd(214))+abs(dd(215))
      endif
c Adjustments: allowed disability, Keogh, IRA, two-earner and
c half SE tax (payroll precedes option 49), plus direct trials.
      scale=scale+abs(c(82))+abs(c(14))+abs(c(12))+abs(c(32))
     &     +.5d0*abs(c(175))+abs(dd(26))+abs(dd(27))
     &     +abs(dd(30))+abs(dd(62))
c In 2020 law87 subtracts Form 1040 line 10b cash gift c(235).
      if(iyr.eq.2020) scale=scale+abs(c(235))
      err=64d0*epsilon(fagi)*scale
c A dependent gets the single limit on
c IT-140 Schedule M, line 33 in 2020 and line 32 in 2021-23.
c https://tax.wv.gov/Documents/TaxForms/2020/it140.schedule-M.pdf
c https://tax.wv.gov/Documents/TaxForms/2021/it140.schedule-M.pdf
c https://tax.wv.gov/Documents/PIT/2023/it140.2023.pdf
c Above the limit, see https://code.wvlegislature.gov/11-21-12/
c (c)(8)(C)-(F) for the 2024-25 shares.
      limit=50000*max(1,int(d(7)))
c IT-140 uses whole dollars. Allow for roundoff at half a dollar.
      if(int(extnd(88)).ge.1) then
         ssqual=dnint(fagi+err).le.limit
      else
         ssqual=fagi-limit.le.err
      endif
      end

c Split AGI using the same benefit allocation as Schedule M.
c splitagi includes c(79) with pensions at age 55. Replace only
c that component with TAXSIM's WV allocation (to the senior
c through 2021, equally from 2022). Otherwise a spouse can
c subtract benefits that were assigned to the other spouse.
      subroutine wvbenalloc(d,c,agi,ss,iage,flate,agit,agis,sst,sss)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/uisplitc/uisplit
      logical uisplit
      call penalloc(d,c(79),55,fedt,feds)
      call penalloc(d,ss,iage,sst,sss)
c ARPA 9042 (2020): attribute each spouse's up-to-$10,200 UI exclusion
c to that recipient before splitting residual joint income.
      uexh=0d0
      uexs=0d0
      if(int(d(2)).eq.2.and.int(d(101)).eq.2020.and.
     &   d(82).gt.c(78)) then
         if(uisplit) then
            pui=d(82)-d(180)
            sui=d(180)
         else
            pui=.5d0*d(82)
            sui=.5d0*d(82)
         endif
         exh=min(max(0d0,pui),10200d0/flate)
         exs=min(max(0d0,sui),10200d0/flate)
         if(exh+exs.gt.0d0) then
            share=min(1d0,(d(82)-c(78))/(exh+exs))
            uexh=exh*share
            uexs=exs*share
         endif
      endif
      call splitagi(agi,fedt-sst+uexh,feds-sss+uexs,d,c,agit,agis)
      end

      double precision function wvhomestead(d,c,statax,law,flate,
     &                                      fagi,err)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/data51/d51
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c W. Va. Code 11-21-23(e) bars federal AMT payers starting in 2009.
c Test in reported cents after undoing statax's deflation. The
c $0.001 added to dividends can otherwise create sub-cent AMT.
      wvhomestead=0d0
      if(law.lt.2008.or.int(extnd(49)).eq.51) return
      if(law.ge.2009.and.wcent(c(70),d).gt.0d0) return
c Section 11-21-23(g),(h)(2). HEPTC-1 Part I uses federal AGI
c including equality. wvbenefits removes the dividend marker.
c Use HHS even in 2016 when the form's flat increment understates
c the guideline for seven or more people (81 FR 4036).
      if(law.ge.2012) then
         nextra=int(d(8))
         if(d(2).eq.2d0) nextra=nextra+1
         testagi=fagi
         if(int(extnd(88)).ge.1) testagi=dnint(fagi+err)
         if(testagi-3d0*povertf(law,nextra).gt.err) return
      endif
c TAXSIM lacks the inputs for the separate senior credit.
c Section 11-21-23(a) limits the credit to tax above 4% of income.
      xlin4=max(0d0,c(2)+d(91)-c(79))
      wvhomestead=min(1000d0,max(0d0,d51-.04d0*xlin4))
c Section 11-21-23(b) bars refunds below $10. Keep the part
c offsetting tax after other credits, even if it is under $10.
      refund=(wvhomestead-statax)*flate
      if(dnint(refund*100d0).lt.1000d0)
     &   wvhomestead=min(wvhomestead,statax)
      end

      subroutine wvtax22(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp*,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in,aged,ssqual
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)                                           
      dimension tab(2,5,2022:last)                                                      
      dimension xmp(2022:last)            
     &,sspcthi(2022:last)
      dimension fcpa(8,2022:last)                                                 
      namelist/wv49/ssbent,ssbens,agit,agis,ssdedt,ssdeds,ssexmp
     &, ssded,sendedt,sendeds,sended,subtr,x49t,x49s,ssagit,ssagis
     & ,x46t,x46s,ssfrac
      data ssdeds,ssexmp,ssdedt,ssdeds,ssexmp,ssded,sendedt,
     & sendeds,sended,subtr/10*0d0/
c family tax credit tables (start of phaseout) from form it140
      data fcpa/
     2 13590,18310,23030,27750,32470,37190,41910,46630,
     3 14580,19720,24860,30000,35140,40280,45420,50560,
     4 15060,20440,25820,31200,36580,41960,47340,52720,
     5 15650,21150,26650,32150,37650,43150,48650,54150/

      data tab/
     2      5000,3.00d0,  12500,4.00d0,  20000,4.5d0,
     &     30000,6.00d0,  1.e20,6.5d0,
     3      5000,2.36d0,  12500,3.15d0,  20000,3.54d0,
     &     30000,4.72d0,  1.e20,5.12d0,
     4      5000,2.36d0,  12500,3.15d0,  20000,3.54d0,
     &     30000,4.72d0,   1d20,5.12d0,
     5      5000,2.22d0,  12500,2.96d0,  20000,3.33d0,
     &     30000,4.44d0,   1d20,4.82d0/
    
      dimension ssfraca(2,2021:last)
      data ssfraca/.65d0,0, 1,0, 1,0, 1,.35d0, 1,.65d0/

c "exemption allowance is" in instructions
      mst = int(d(2))                                                        
      if(mst.eq.4) mst=mstsurv(mst)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
c Schedule M tests federal AGI before subtracting state refunds.
      call wvbenefits(d,c,flate,agi,ss,err,ssqual)
      ftcagi=agi
      agi=agi-d(22)
      if(ssqual) then
         ssfrac=ssfraca(1,law)
      else
         ssfrac=ssfraca(2,law)
      endif
      ssexmp=ssfrac*ss
      x46t=0
      x46s=0
      ssagit=0
      ssagis=0
      if(d(205).ge.65.or.d(206).ge.65.or.d(9).gt.0) then
         call wvbenalloc(d,c,agi,ss,0,flate,
     &      agit,agis,ssbent,ssbens)
         ssagit=ssfrac*ssbent
         ssagis=ssfrac*ssbens
         if(d(205).ge.65)x46t=max(0d0,min(agit,8000d0)-ssagit)   
         if(d(206).ge.65)x46s=max(0d0,min(agis,8000d0)-ssagis)
         x49t=x46t+ssagit
         x49s=x46s+ssagis
         subtr=x49t+x49s
      else
         subtr=ssexmp
      endif
      agi=agi-subtr
c The standard deduction as well as all itemized deductions gone
      stded=0.                                                                
      xitded=0                                                                    

c Exemptions                                                                    
      exemp = c(68)*2000                                               
      if(mst.eq.5) exemp = exemp + 2000                    
c Only federal years from 1987 need the substitute exemption.
      if(d(105).gt.0d0.and.d(101).ge.1987d0) exemp=500d0

c Taxable Income         
      taxinc = max(0.0d0,agi-exemp) 

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c wvbenefits already removed the marker before state subtractions.
      exclagi=dnint(100d0*ftcagi)/100d0
      if(int(extnd(88)).ge.1) exclagi=dnint(ftcagi+8d0*spacing(ftcagi))
c Section 11-21-10(c) counts compensation and net SE earnings.
c Use federal EIC earnings before eligibility, excluding nonprop.
      if(exclagi.le.10000.d0/sep) then
         earned=c(255)
         if(d(101).lt.1987d0) earned=c(37)
         taxinc=max(0d0,taxinc-min(10000d0/sep,earned))
      endif

c State Tax Calculation (tab() is for married-separate)
      kfac=2
      if(sep.eq.2) kfac=1
      taxy=taxinc/kfac
      call look(tab(1,1,law),taxy,5,n,stat,1d0,1d0,rt,d)
      statax=stat*kfac
                                                                     
c Credits
      taxbc=statax
      credit=0.                                                                 
      pcred =0.                                                                 
      famcrd =0.                                                                
      nsteps=0
      perc=0d0

c Child Care Credit
      if(law.le.2023) then 
         chcr=0d0
      else
         chcr=.5d0*c(53)
      endif

c Family Tax Credit is a new credit in 2007                                     
      nexemp = min(8,int(c(68)))                                                  
c Section 11-21-22 bars those owing federal AMT in whole cents.
      if(statax.gt.0..and.nexemp.gt.0.and.d(105).lt.1
     &   .and.(d(101).lt.1987d0.or.wcent(c(70),d).eq.0d0)) then
         fcp = fcpa(nexemp,law)/sep                                     
         if(int(extnd(88)).ge.1) then
            excess=max(0d0,wdollar(ftcagi,d)-fcp)
            nsteps=ceiling(min(10d0,excess*sep/300d0))
            famcrd=statax*(10-nsteps)/10d0
         else
            excess=max(0d0,ftcagi-fcp)
            perc=.01d0*max(0d0,100d0-10d0*excess/(300d0/sep))
            if(wcent(ftcagi,d).gt.wcent(fcp+2700d0/sep,d)) perc=0d0
            famcrd=perc*statax
         endif
      endif
      statax = max(0.d0,statax - famcrd-chcr)
         
      pcred=wvhomestead(d,c,statax,law,flate,ftcagi,err)
      statax = statax - pcred                
      credit = credit + famcrd + pcred                                          
      if(int(extnd(30)).eq.149) write(*,wv49)
      return                                                                    
      end                                                                       
