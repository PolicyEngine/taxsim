      subroutine wvtax77(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp* pbase,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in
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
      double precision, parameter :: losscap(2021:2025)=
     &   [262000d0,270000d0,289000d0,305000d0,313000d0]
      integer omit,fedyr
      double precision itemscale,mill,fd(255),newcut
      logical payment
      dimension tab77(2,24)
      dimension tab84(2,17),tab84h(2,18)                                        
      dimension tab87(2,5),tab23(2,5,2023:2024),tab25(2,5,2025:last)                                                      
      dimension xmp(1977:last),surtax(1983:1985),sspctlo(2020:last)              
     &,sspcthi(2020:last),pbase(2008:last),pdep(2008:last)                                         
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
c Homestead Excess Property Tax Credit 1 person
c "determine if your income falls" in instructions
      data pbase /                                                              
     &    15600.d0, 2*16245.d0, 16335.d0,33510.d0,34470.d0,35010.d0,            
     &    35310.d0,  35640.d0,  36180.d0,36420.d0,37470.d0,38280.d0,            
     &    38649.d0,  40770.d0,  43740d0,46102d0,46950/                                                             
c Homestead Excess Property Tax Credit each additional person                                                 
      data pdep /                                                               
     &    5400.d0, 2*5610.d0, 5730.d0,11880.d0,12060.d0,12180.d0,               
     &    12480.d0,  12420.d0, 12540.d0,12960.d0,13260.d0,13440.d0,             
     &    13620.d0,  14160.d0, 15420d0, 16253d0,16500/                                                           
c family tax credit tables (start of phaseout) from form it140
      data fcp1/10210.0d0,10400.0d0,2*10830.0d0,10890.0d0,11170.0d0,            
     &          11490.0d0,11670.0d0,  11770.0d0,11880.0d0,12060.0d0,            
     &          12140.0d0,12490.0d0,  12760.0d0, 12880.d0,13590.d0,
     3          14580d0, 15060d0,15650 /
      data fcp2/13690.0d0,14000.0d0,2*14570.0d0,14710.0d0,15130.0d0,            
     &          15510.0d0,15730.0d0,  15930.0d0,16020.0d0,16240.0d0,            
     &          16460.0d0,16910.0d0,2*17420.0d0,18310.d0,19720d0,
     4          20440d0, 21150/ 
      data fcp3/17170.0d0,17600.0d0,2*18310.0d0,18530.0d0,19090.0d0,            
     &          19530.0d0,19790.0d0,  20090.0d0,20160.0d0,20420.0d0,            
     &          20780.0d0,21330.0d0,  21720.0d0,21960.0d0,23030.d0,
     3          24860d0,25820d0,26650/                      
      data fcp4/20650.0d0,21200.0d0,2*22050.0d0,22350.0d0,23050.0d0,            
     &          23550.0d0,23850.0d0,  24250.0d0,24300.0d0,24600.0d0,            
     &          25100.0d0,25750.0d0,  26200.0d0,26500.0d0,27750.d0,
     3          30000d0,31200d0,32150/                      
      data fcp5/24130.0d0,24800.0d0,2*25790.0d0,28170.0d0,27010.0d0,            
     &          27570.0d0,27910.0d0,  28410.0d0,28440.0d0,28780.0d0,            
     &          29420.0d0,36580.0d0,  30680.0d0,31040.0d0,32470.d0,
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
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
      fagi= c(2)
      agi = fagi
c Option 79 shifts WV law, but nlaw used the federal year.
      fedyr=int(d(101))
      omit=int(extnd(49))
      if(in(law,1983,1986)) then
c WV 1984 SB 82 excludes taxable benefits back to 1983.
c Remove only the taxable part of taxsim's artificial dividend.
        fd=d
        if(omit.gt.0) fd(omit)=0d0
        mill=min(.001d0,max(0d0,c(4)))
        if(fedyr.eq.1981) then
c Law79 pools dividends with interest before the exclusion.
c Remove the mill before combining large offsetting amounts.
          div=fd(176)+fd(177)
          if(div.le.0d0) div=fd(12)
          pool=div-.001d0+fd(14)-merge(400d0,200d0,mst.eq.2)
          mill=c(4)-max(0d0,pool)
        endif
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
            ui=min(ui,max(0d0,(agi+d(82)-base)/2))
          endif
          agi=agi+ui
        else if(fedyr.ge.2021.and.c(226).gt.0d0) then
c Form 461 binds. Neither law87 nor law24 saves the allowed
c loss before benefits. Use the cap directly to avoid losing
c the wage increment to the disallowed loss or large benefits.
          allowed=-losscap(min(fedyr,2025))*fd(7)
          agi=fd(11)+allowed+sum(fd(unearned))+(c(4)-mill)
     &       +c(6)+c(78)-c(17)
          if(fedyr.le.2023) then
            agi=agi+fd(21)
          else
            agi=agi+sum(fd(business))
          endif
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
c State Income Tax Refund                                                       
      if(law.ge.1984) agi = agi-d(22) 
      ssexmp=0d0
      schdm=0
      if(law.ge.2020) then 
         if(c(2).le.50000.d0*d(7)) then
            schdm=min(c(2),8000d0)*d(9)                    
            ssexmp=schdm+sspctlo(law)*c(79)
         else
            ssexmp=schdm+sspcthi(law)*c(79)
         endif    
      endif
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
         call penalloc(d,c(79),65,ssbent,ssbens)
         call splitagi(agi,0d0,0d0,d,c,agit,agis)
         if(law.ge.2020.and.c(2).le.50000*d(7)) then 
            ssdedt=min(agit,ssbent)
            ssdeds=min(agis,ssbens)
            ssexmp=c(79)
         else
            ssdedt=0
            ssdeds=0
            ssexmp=0
         endif
         if(law.ge.2025.and.agi.gt.50000*d(7)) then
            ssdedt=ssdedt*.65
            ssdeds=ssdeds*.65
            ssexmp=ssexmp*.65
         endif
         ssded=ssdedt+ssdeds
c Schedule M line 45: only the income of a spouse aged 65 or
c older qualifies for the senior citizen deduction.
         sendedt=0d0
         sendeds=0d0
         if(d(205).ge.65d0)
     &      sendedt=max(twn(agit,0d0,8000d0)-ssdedt,0d0)
         if(d(206).ge.65d0)
     &      sendeds=max(twn(agis,0d0,8000d0)-ssdeds,0d0)
         sended=sendedt+sendeds
         subtr=ssexmp+sended
      else
         subtr=0
      endif
      agi=agi-subtr
       

c W. Va. Code 11-21-14 and -15 (1961 SB 106). A federal
c itemizer may elect WV itemization without any income taxes.
      stded=0d0
      xitded=0d0
      if(law.le.1982) then
         stded=min(.1*max(0d0,agi),1000d0)
         xitded=(c(24)-d(55))*c(26)
      else if(law.le.1986) then
c Option 49 clears one slot for nlaw, then restores it before
c the state call. Slots 11 and 17 already combine spouses.
         pay=0d0
c The joint trial can move both wages by large amounts in
c opposite directions. Count each increment before it offsets.
         if(omit.ne.11) pay=abs(x(11))+abs(x(12))
     &        +abs(d(85)-x(11))+abs(d(86)-x(12))
         sescale=0d0
         if(omit.ne.17) sescale=abs(d(17)-d(216))+abs(d(216))
         if(fedyr.lt.2024.or.c(226).eq.0d0) pay=pay+abs(fd(21))
         earnscale=pay+sescale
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
c Law87 adds only the allowed business loss when Form 461 binds.
         if(in(fedyr,2021,2023).and.c(226).gt.0d0) then
            buscale=abs(allowed)
         else if(fedyr.ge.2024.and.c(226).gt.0d0) then
c Law24 limits 17, 21 and Schedule E together. The four
c additional business amounts enter total income separately.
            buscale=abs(allowed)+sum(abs(fd(business)))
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
      if(law.ge.1983.and.fedyr.lt.1987.and.d(105).gt.0d0)
     &   exemp=exemp+xmp(law)
      if(law.ge.1987.and.mst.eq.5) exemp = exemp + xmp(law)                     
      if(law.ge.1987.and.fedyr.ge.1987.and.d(105).gt.0d0)
     &   exemp=500d0

c Price the itemized return first. WV keeps deductible sales
c tax but excludes income taxes from federal items.
    5 if(in(law,1983,1986)) then
         xitded=gross+min(sales,room)-cutback
c Separate signed otheritem from the nonnegative payments.
         itemscale=abs(gross-fd(66))+abs(fd(66))
     &            +min(sales,room)+cutback
         if(xitded-stded.le.eps*(itemscale+stdscale)) xitded=0d0
      endif
   10 deduc=max(stded,xitded)
      taxinc=max(0d0,agi-exemp-deduc)

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c For dependents, round away the $0.001 added to dividends in taxsim.
      exclagi = fagi
      if(d(105).gt.0d0) exclagi = dnint(100d0*fagi)/100d0
      if(law.ge.1997.and.exclagi.le.10000.d0/sep)
     &  taxinc = max(0.0d0,taxinc - min(10000.d0/sep,c(37)))               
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
        if(mst.eq.4.or.mst.eq.7) then
          call wvlook(tab84h,18,taxy,tol,statax,rt,d)
        else
          call wvlook(tab84,17,taxy,tol,statax,rt,d)
        endif
c Sections 11-21-4c through -4e. Prorate the two tentative taxes
c at April 1, 1983 without first rounding the blended rates.
        if(law.eq.1983) then
          call wvlook(tab77,24,taxy,tol,first,rt1,d)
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
                                                                     
c Section 11-21-3(a)(2). No supplement at the cutoff.
      if(in(law,1983,1985)) then
        cut=10000d0
        if(mst.eq.2) cut=20000d0
        if(taxinc-cut.gt.tol) statax=surtax(law)*statax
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
            if(statax.lt.room) then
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
         if(fagi.le.fcp) then                                                     
            if(law.eq.2007)famcrd = .5*statax                                    
            if(law.ge.2008)famcrd = statax                                       
         endif                                           
         if(law.eq.2007.and.fagi.gt.fcp) then                                     
            perc = .01*max(0.0d0,50-5*(fagi-fcp)/(300.d0/sep))                     
            famcrd = perc * statax
         else if(law.ge.2008.and.fagi.gt.fcp) then
            if(extnd(88).eq.1) then 
               nsteps=int(ceiling((fagi-fcp)/(300d0/sep)))
               perc=max(0d0,1d0-.1d0*nsteps)
            else   
               perc=.01*max(0d0,100-10*(fagi-fcp)/(300d0/sep))
            endif
            famcrd = perc * statax  
         endif                     
         if(d(105).gt.0.d0) famcrd = 0.d0                                     
         statax = max(0.d0,statax - famcrd-chcr)
      endif

c Homestead excess property tax credit income limit
      if(law.ge.2008) then
         pagi = pbase(law)+d(8)*pdep(law)                                     
         if(mst.eq.2) pagi = pagi + pdep(law)                                    
         if(c(2).lt.pagi) pcred=wvhomestead(d,c,statax,law,flate)
c Senior citizens refundable credit can't be modeled without more info.
      endif                                                                     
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
      mst=int(d(2))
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
      mst=int(d(2))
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
      if(d(105).gt.0d0.and.gap.lt.-itemtol.and.
     &   zba-c(37).gt.earntol) wvitemok=.true.
      end

      subroutine wvtax(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call wvtax77(d,c,statax,law,flate)
      else
         call wvtax22(d,c,statax,law,flate)
      endif
      return
      end

      double precision function wvhomestead(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/data51/d51
c W. Va. Code 11-21-23(e) bars federal AMT payers starting in 2009.
c Test in reported cents after undoing statax's deflation. The
c $0.001 added to dividends can otherwise create sub-cent AMT.
      wvhomestead=0d0
      if(law.ge.2009.and.dnint(c(70)*flate*100d0).gt.0d0) return
c Use the payment saved before tcalc clears itemized deductions.
      xlin4=max(0d0,c(2)+d(91)-c(79))
      wvhomestead=min(1000d0,max(0d0,d51/flate-.04d0*xlin4))
c Section 11-21-23(b) bars refunds below $10. Keep the part
c offsetting tax after other credits, even if it is under $10.
      refund=(wvhomestead-statax)*flate
      if(dnint(refund*100d0).lt.1000d0)
     &   wvhomestead=min(wvhomestead,statax)
      end

      subroutine wvtax22(d,c,statax,law,flate)
c 2024 rates from https://learn.valur.com/west-virginia-income-tax/
c guessed at fcp* pbase,ssperc,xmp
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in,aged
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
     &,sspcthi(2022:last),pbase(2022:last),pdep(2022:last)                                         
      dimension fcpa(8,2022:last)                                                 
      namelist/wv49/ssbent,ssbens,agit,agis,ssdedt,ssdeds,ssexmp
     &, ssded,sendedt,sendeds,sended,subtr,x49t,x49s,ssagit,ssagis
     & ,x46t,x46s,ssfrac
      data ssdeds,ssexmp,ssdedt,ssdeds,ssexmp,ssded,sendedt,
     & sendeds,sended,subtr/10*0d0/
c Social Security Benefits (IT140 line32 in 2022)
c Homestead Excess Property Tax Credit 1 person
c "determine if your income falls" in instructions
      data pbase/40770, 43740,46102,46950/                                                             
c Homestead Excess Property Tax Credit each additional person                                                 
      data pdep/14160, 15420, 16253,16500/                                                           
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
      data ssfraca/.65,0, 1,0, 1,0, 1,.35, 1,.65/ 

c "exemption allowance is" in instructions
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
c     AGI                                                                       
      fagi= c(2)
      agi = fagi

c State Income Tax Refund                                                       
      agi = agi-d(22) 

c Senior citizen or disability deduction                                        

      ssexmp=0d0
      if(c(2).le.50000.d0*d(7)) then                    
         ssexmp=c(79)
      else
         if(law.ge.2025) then 
            ssexmp=.65*c(79)
         endif
      endif
      if(agi.gt.50000*d(7)) then 
         ssfrac=ssfraca(2,law)
      else
         ssfrac=ssfraca(1,law)
      endif
      x46t=0
      x46s=0
      ssagit=0
      ssagis=0
      if(d(205).ge.65.or.d(206).ge.65.or.d(9).gt.0) then
         call penalloc(d,c(79),0,ssbent,ssbens)
         call splitagi(agi,0d0,0d0,d,c,agit,agis)
         if(c(79).gt.1) then
            if(c(2).gt.50000*d(7)) then
               ssagit=ssfrac*c(79)*(ssbent/c(79))
               ssagis=ssfrac*c(79)*(ssbens/c(79))
            else
               ssagit=c(79)*(ssbent/c(79))
               ssagis=c(79)*(ssbens/c(79))
            endif
         endif
         if(d(205).ge.65)x46t=max(0d0,min(agit,8000d0)-ssagit)   
         if(d(206).ge.65)x46s=max(0d0,min(agis,8000d0)-ssagis)
         x49t=x46t+ssagit
         x49s=x46s+ssagis
         if(.false.) then 
         endif
         subtr=x49t+x49s
      else
         subtr=c(79)*ssfrac
      endif
      agi=agi-subtr
c The standard deduction as well as all itemized deductions gone
      stded=0.                                                                
      xitded=0                                                                    

c Exemptions                                                                    
      exemp = c(68)*2000                                               
      if(mst.eq.5) exemp = exemp + 2000                    
      if(d(105).gt.0d0) then
        if(int(d(101)).lt.1987) then
          exemp=exemp+2000d0
        else
          exemp=500d0
        endif
      endif

c Taxable Income         
      taxinc = max(0.0d0,agi-exemp) 

c Low Income Earned Income Exclusion (W. Va. Code 11-21-10(b))
c For dependents, round away the $0.001 added to dividends in taxsim.
      exclagi = fagi
      if(d(105).gt.0d0) exclagi = dnint(100d0*fagi)/100d0
      if(exclagi.le.10000.d0/sep) then
         taxinc = max(0.0d0,taxinc - min(10000.d0/sep,c(37)))               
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
      if(statax.gt.0..and.nexemp.gt.0.and.d(105).lt.1) then                      
         fcp = fcpa(nexemp,law)/sep                                     
         if(fagi.le.fcp) then                                                     
            famcrd = statax                                       
         endif                                           
         if(fagi.gt.fcp) then
            if(extnd(88).eq.1) then 
               nsteps=int(ceiling((fagi-fcp)/(300d0/sep)))
               perc=max(0d0,1d0-.1d0*nsteps)
            else   
               perc=.01*max(0d0,100-10*(fagi-fcp)/(300d0/sep))
            endif
            famcrd = perc * statax  
         endif                     
      endif
      statax = max(0.d0,statax - famcrd-chcr)
         
c Homestead excess property tax credit income limit
      pagi = pbase(law)+d(8)*pdep(law)                                     
      if(mst.eq.2) pagi = pagi + pdep(law)                                    
      if(c(2).lt.pagi) pcred=wvhomestead(d,c,statax,law,flate)

c Senior citizens refundable credit can't be modeled without more info      
      if(.false..and.d(9).gt.0d0.and.pcred.gt.0) then 
         agilim=1.5*povertf(law,int(c(68)-1))
         if(agi.le.agilim) then
            pcred=pcred+min(pcred,300d0)
         endif
      endif
      statax = statax - pcred                
      credit = credit + famcrd + pcred                                          
      if(int(extnd(30)).eq.149) write(*,wv49)
      return                                                                    
      end                                                                       
