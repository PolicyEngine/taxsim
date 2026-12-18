      double precision function pby(iya,vals,n,law)
c returns a parameter value for a specified year 
c law - year of value required
c iya - list years parameter changes (first year of new value)
c vals - list of parameter values through time
      implicit double precision(a-h,o-z)
      dimension iya(n),vals(n)
      if(law.lt.iya(1)) then
         pby=0d0
         return
      endif
      do i=1,n-1
         if(law.ge.iya(i).and.law.lt.iya(i+1)) then 
            pby=vals(i)
            return
         endif
      enddo
      pby=vals(n)
      return    
      end

c Va. Code 58.1-322.03(1)(b), Form 760 line 11 (2018-2025).
      double precision function vastded(d,c,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),single(2018:2025)
      data single /3000d0,3*4500d0,2*8000d0,8500d0,8750d0/

      if(d(105).gt.0d0) then
c A dependent who does not itemize can deduct only earned income.
         vastded=0d0
         if(c(26).eq.0d0)
     &      vastded=min(single(law),max(0d0,c(211)))
      else
         vastded=single(law)*d(7)
      endif
      end

c Virginia Tax, July 2019 law changes and Appropriation Acts
c 2022 item 3-5.22, 2023 item 3-5.28 and 2025 item 258.
      double precision function varebate(law,mst,liability)
      implicit double precision(a-h,o-z)
      double precision liability
c rebatef selects the eligibility or payment year. In payment mode
c this return's tax after credits stands in for prior-year liability.
      varebate=rebatef(110d0,law,2018,2019)
     &        +rebatef(250d0,law,2021,2022)
     &        +rebatef(200d0,law,2022,2023)
     &        +rebatef(200d0,law,2024,2025)
      if(mst.eq.2) varebate=2d0*varebate
      varebate=min(varebate,max(0d0,liability))
      end

      subroutine vatax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      common/mrhc/mrh
      common/sttaxc/sttax
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ylow,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxww
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      logical in,limited
      dimension d(255),c(255),u(255)
      double precision tab(2,4), most(1977:last), socmax(1977:1994)             
c most(law) has to be updated every year                                        
      dimension aif92(1991:2012),aif13(2013:2017)                               
      dimension oldded(1977:1987), xmp(1977:last),xph19(7),                     
     & vagis(1977:2004),vagim(1977:2004),vagi(2005:last)                        
      dimension cli(2000:last),cli1(2000:last),aifded(2019:last)                
      dimension eldera(1989:last),ylimita(2)
      dimension ichild(5),vchild(5)
      dimension eicr(2022:last)
c 
      data eicr/3*.15d0,.2d0/

      data ichild/  1979,  1983,  2003,  2021,  2022/
      data vchild/2000d0,2400d0,3000d0,8000d0,3000d0/
c "age 65 and older deduction worksheet" in instructions
      data eldera/3*12000d0,12472d0,2*12944d0,10000d0,29*12000d0,
     & las*12000d0/
      data ylimita/50000d0,75000d0/
                                                                                
      data xph19/271700.d0,326050.d0,163025.d0,298850.d0,326050.d0,             
     &  163025.d0,298850.d0/                                                    
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
c "limited deduction worksheet" on schedule a single/278450
      data aifded/2*1.0d0,1.0248d0,1.0548d0,1.13142d0,1.1623d0,
     5 1.1948d0/        
                                                                                
      data tab /3000.d0,2.d0,5000.d0,3.d0,17000.d0,5.d0,1.e20,5.75d0/               
c most is threshold of top tax bracket
      data most/
     & 10*12000.d0,14000.d0,15000.d0,16000.d0,35*17000.d0,las*17000.d0/         
      data vagis/28*5000.d0/                                                    
      data vagim/28*4000.d0/                                                    
c "and your VAGI is" in instructions   
      data vagi 
     & /3*7000.d0,2*11250.d0,2*11650.d0,13*11950.d0,las*11950.d0/                   
      data socmax/                                                              
     &     4952.0d0,   5518.0d0, 6640.0d0, 6864.0d0, 8124.0d0, 9035.0d0,        
     &     8508.0d0,   8436.0d0, 8926.0d0, 9120.0d0, 9468.0d0,10056.0d0,        
     &    10788.0d0,5*11100.0d0/                                                
      data oldded/10*400.0d0, 200.0d0/                                          
c :poverty guideline table" in instructions
      data cli /                                                                
     &     8350.0d0, 8590.0d0, 8860.0d0,   8980.0d0, 9310.0d0, 9570.0d0,        
     &     9800.0d0,10210.0d0,10400.0d0,2*10830.0d0,10890.0d0,11170.0d0,        
     &    11490.0d0,11670.0d0,11770.0d0,  11880.0d0,12060.0d0,12140.0d0,        
     &    12490.0d0,12760.0d0,12880.0d0,13950.d0,14580d0,15367d0,
     5    15650.d0/                                        
      data cli1/                                                                
     &     2900.0d0, 3020.0d0, 3080.0d0,   3140.0d0, 3180.0d0, 3260.0d0,        
     &     3400.0d0, 3480.0d0, 3600.0d0, 2*3740.0d0, 3820.0d0, 3960.0d0,        
     &     4020.0d0, 4060.0d0,2*4160.d0,   4180.0d0, 4320.0d0, 4420.0d0,        
     &     4480.0d0, 4540.0d0, 4720.d0,    5140d0,    5418d0, 5500d0/                                                  
c on form 760
      data xmp/   
     & 10*600.0d0, 700.0d0, 17*800.0d0,3*900.0d0,17*930.0d0,las*930.d0/         
      data aif92/                                                               
     &     1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,            
     &  1.2120d0,  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,            
     &  1.3950d0,  1.4270d0, 1.4595d0, 1.505d0 , 1.5640d0, 1.5995d0,            
     &  1.6680d0,2*1.6955d0, 1.7365d0/                                          
 
      dimension reta(1990:2003)
      data reta/2*6000,6174,6468,6472,5000,8*6000/

      namelist/va47/x1,x7t,x7s,x8t,x8s,x8,x9,x10t,x10s,x11,x12,x14,elder
      rt = 0.                                                                   
      statax = 0.
      taxinh=0d0
      taxinw=0d0
      taxh=0d0
      taxw=0d0
      mst = int(d(2))                                                        
      sep = 1                             
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     & phas92=100000.*aif92(law)/sep                                            
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c     AGI                                                                       
      agi = c(2)-d(22)                                                  
c Additional deduction of r400 or $200 for each "65 or over"                    
      if(law.le.1987) agi = agi-oldded(law)*d(9)                             
c Additional deduction of r200 for "blind" exemption                            
      if(law.eq.1987) agi = agi-oldded(law)*d(10)                            
c Two-earner deduction is an addition to Federal AGI                            
      if(law.ge.1982.and.law.le.1986)agi = agi+c(32)                       
c Social security benefits in AGI - are not taxable in Virginia                 
      if(law.ge.1984) agi = agi-c(79)                                      
c Include unemployment in 1989 VAGI. The subtraction in
c 1999 Acts ch. 588 could first apply in 2000. Other years
c retain the existing treatment.
      if(law.ne.1989) agi=agi-c(78)
c We read Va. Code 58.1-321(A)(1) to test income before the age
c deduction. Printed Form 760 line 9 tests income after it.
      filingagi=agi
c Qualifying Retirement income sutraction for 1989                              
      retiry = d(20)+d(72)
      elder=0d0 
      x14=0d0
      iaget=d(205)  
      iages=d(206)            
      if(law.eq.1989) then
c nlaw restores the input removed by option 49. Use the same
c mask for the income calculation and its scale.
        i49=int(extnd(49))
        iyear=int(d(101))
        u=d
        if(i49.gt.0) u(i49)=0d0
        cash=0d0
        if(iyear.eq.2020.and.c(26).eq.0d0)
     &     cash=min(300d0/d(3),max(0d0,u(58)))
c Avoid adding then removing large amounts near credit limits.
c law79 saves income before Social Security in c(65). Later
c years include benefits in c(65), so use the components.
        limited=.false.
        if(iyear.ge.2021) limited=c(226).gt.0d0
        if(c(79).ne.0d0.or.limited) then
           if(iyear.le.1986) then
              agi=c(65)-c(17)+c(6)+c(78)-d(22)
           else
c Recover the allowed loss using the same Form 461 group
c as law87 or law24. Only that amount enters household AGI.
              business=u(17)+u(211)+u(214)+u(212)+u(215)+c(8)
              other=u(21)
              if(limited) then
                 if(iyear.ge.2024) then
                    business=u(17)+u(21)+c(8)
                    other=u(211)+u(214)+u(212)+u(215)
                 endif
                 business=business+c(226)
              endif
              agi=u(11)+c(4)+u(14)+u(20)+u(22)+u(23)+u(72)
     &           +c(6)+other+u(24)+u(19)+u(224)
              agi=agi+business+c(78)-c(17)-cash-d(22)
           endif
        endif
c Remove only the synthetic dividend included in federal AGI.
c c(4) reflects option 49 and law79's dividend exclusion,
c including the shared exclusion with interest in 1981.
        agi=agi-min(.001d0,c(4))
c 1989 Special Session II ch. 3 requires age 55. Attribute
c household retirement income to an eligible spouse if present.
        if(i49.eq.20) retiry=d(72)
        if(max(iaget,iages).lt.55) retiry=0d0
        prior=agi
        if(retiry.le.16000.) then
          agi=agi-max(0d0,retiry)
        else if(retiry.ge.16001.and.retiry.le.40000) then                     
          agi = agi-twn(((64000-retiry)/6),0.0d0,7992.0d0)
        endif                                                                 
c Age 65 and older deduction worksheet
      elseif(in(law,1990,2003)) then 
         if(in(iaget,62,64))   x14=x14+reta(law)
         if(iaget.ge.65)       x14=x14+reta(law)
         if(in(iages,62,64))   x14=x14+reta(law)
         if(iages.ge.65)       x14=x14+reta(law)
         if(in(law,1990,1994)) x14=x14-c(79)
      elseif(law.ge.2004) then 
         x1=0
         ibyrt=law-d(205)
         if(d(206).gt.0) then 
             ibyrs=law-d(206)
         else
             ibyrs=0
         endif
         if(max(d(205),d(206)).ge.65) then
             if(ibyrt.ge.1939.and.iaget.ge.65) x1=x1+1
             if(ibyrs.ge.1939.and.iages.ge.65) x1=x1+1
c 2021 Form 760 instr. p.18: born on or before Jan 1, 1939, each
c spouse may claim $12,000 with no income test
             x1f=0
             if(ibyrt.lt.1939.and.iaget.ge.65) x1f=x1f+1
             if(ibyrs.lt.1939.and.iages.ge.65) x1f=x1f+1
             if(x1.eq.0) then 
                x14=12000*x1 
             else
c Age deduction worksheet line 8 AFAGI: FAGI less taxable social
c security (58.1-322.03 5 b). agi has c(79) and Virginia
c subtractions removed already, so start again from c(2).
                 x8=c(2)-c(79)
                 if(mst.eq.2) then 
                     x9 = 75.d3
                 else
                     x9 = 50.d3
                 endif
                 if(x8.lt.x9) then
                     x10t=12000
                     x10s=0
                     if(mst.eq.2) x10s=12000
                     x11=0
                 else
                     x10t=0
                     x10s=0
                     x11=x8-x9
                 endif
                 x12=12000*x1
                 if(x11.ge.x12) then
                     x14=0
                 else
                     x14=(x12-x11)
                 endif
             endif                                        ! end income related
             x14=x14+12000*x1f
             agi = agi-x14
         endif                                            ! end age65
      endif                                               ! end age deduction
      elder=x14                   
c Standard Deductions                                                           
      if(law.le.1986) then                                                      
        stded = twn(.15*agi, 1300.d0/sep, 2000.d0/sep)                          
      else if(law.eq.1987) then                                                 
        if(mst.eq.2) then                                                       
           stded = 2000.d0                                                      
        else                                                                    
           stded = 1000.d0                                                      
        endif                                                                   
      else if(law.eq.1988) then                                                 
        if(mst.eq.2) then                                                       
           stded = 2700.d0                                                      
        else                                                                    
           stded = 1350.d0                                                      
        endif                                                                   
      else if(law.ge.1989.and.law.le.2004) then                                 
        stded = sorm(mst,3000.0d0,5000.0d0/sep)                                 
      else if(law.le.2017) then
        stded = 3000.*d(7)                                                  
      else
        stded = vastded(d,c,law)
      endif                      
c Itemized Deductions                                                           
      if(law.le.2017) then                                                      
        xitded = (c(24)-d(50))*c(26)                               
c     if(law.le.1978)xitded = xitded+(c(76)*c(26))                    
        ag = max(0.0d0,c(2))                                               
        if(c(26).gt.0.d0.and.(law.ge.1991.and.law.le.2017)) then           
         if(ag.ge.phas92) then                                                  
          xlin4 = max(0.0d0,d(49)-.075*ag)                                   
          xlin8 = d(50)+d(51)+d(46)                                    
          xlin11 = d(53)                                                     
          xlin12 = d(56)+d(53)+d(57)                                   
          xlin16 = d(58)+d(59)+d(60)                                   
          xlin17 = max(0.0d0,d(61)-.1*ag)                                    
          xlin18 = d(26)                                                     
          xlin24 = max(d(27)+d(63)-.02*ag,0.0d0)                          
          xlin25 = d(66)                                                     
          xtot = xlin4+xlin8+xlin12+xlin16+xlin17+xlin18+xlin24+                
     &     xlin25                                                               
          xdiff = xtot-xlin4-xlin11-xlin17                                      
          if(xdiff.gt.0.) then                                                  
            xdiff2 = ag - phas92                                                
            if(xdiff2.gt.0.) then                                               
              xconst = min(.8*xdiff,.03*xdiff2)                                 
              xlin26 = xtot-xconst                                              
              xprop = (xdiff-(xtot-xlin26))/xdiff                               
              tx = xprop*d(50)                                               
              xitded = max(0.d0,c(24)-tx)                                  
            endif                                                               
          endif                                                                 
         endif                                                                  
        endif                                                                   
      endif                                                                     
      if(law.eq.2018.and.c(26).gt.0.d0) then                               
        sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                    
        stt = min(d(50),sttax - (d(51)+d(54)))                         
        xitded = c(30) - stt                                               
      endif
      if(law.ge.2019.and.c(26).gt.0.d0) then                          
         stx = min(d(50),max(0.d0,10.d3/sep-d(51)))
         xlin1 = stx+d(51)+d(54)+d(56)+d(66)+
     &        c(23)+c(97)
         casu = max(0.d0,d(61)-100.d0)
         agix = max(0.d0,agi)
         casu = max(0.d0,casu-0.1d0*agix)
         xlin2 = casu+c(20)+d(53)
         xitded = xlin1+xlin2
         agithd = xph19(mst)*aifded(law)
         if(law.eq.2021) then
            agithd = filing(mst,278450.,334150.,306300.,167075.)
         endif
         if(c(2).gt.agithd) then
            xlin3 = xlin1-xlin2
            if(xlin3.gt.0.d0) then
               xlin4 = 0.8d0*xlin3
               xlin8 = 0.03d0*(c(2)-agithd)
               xlin9 = min(xlin4,xlin8)
               xlin11 = xlin9/xlin3
               alin17 = xlin1-xlin9
               alin18 = stx
               if(xlin9.gt.0.d0) then
                  xlin13 = stx
                  xlin14 = xlin13*xlin11
                  alin18 = xlin13-xlin14
               endif
               xitded = max(0.d0,alin17-alin18)
            endif
         else
            xitded = xitded-d(50)
         endif
      endif                                                                     
      if(int(c(26)).eq.0) xitded=0

c Child and Dependent Care expenses                                             
      child = 0.                                                                
      chexp=d(64)
      if(d(2).eq.6) chexp=0
      kids=min(2,numlt(13,d))
      if(law.ge.1979.and.law.le.1982) then                                      
         child = min(chexp,sern(d),kids*2000d0)                         
      else if(law.gt.1982.and.law.le.2002) then                                 
         child = min(chexp,sern(d),kids*2400d0)                         
      else if(in(law,2004,2020)) then                                                 
         child = min(chexp,sern(d),kids*3000d0)
      else if(law.eq.2021) then 
         child = min(chexp,sern(d),kids*8000d0)
      else if(in(law,2022,last)) then  
         child = min(chexp,sern(d),kids*3000d0)
      endif                                
      childmax=pby(ichild,vchild,5,law)
      child2 = min(chexp,sern(d),min(d(8),2.0d0)*childmax)
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc = max(stded,xitded)+child 
c Exemptions                                                                    
c A dependent's own $930 exemption is unverified. Keep d(7)=0.
      if(law.le.2004) then                                                      
       exemp = (d(7)+d(8)+d(9)+d(10))*xmp(law)                      
      else                                                                      
       exemp = (d(7)+d(8))*xmp(law)+(d(9)+d(10))*800.               
      endif                                                                     

c Taxable Income                                                                
      taxinc = max(0.0d0,agi - deduc - exemp)

c Calculation of State Tax                                                      
      tab(1,3) = most(law)                                                      
      call look(tab,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                  
      if(law.ge.2018.and.d(105).gt.0d0) then
         if(filingagi.lt.vagi(law)) statax=0d0
      endif
c Former 58.1-335 (1989 Acts ch. 590, 1990 Acts ch. 875).
c Proposed VR 630-2-335, 6 VA.R. 884-886 (later withdrawn).
c Section 1 excludes extra age/blind exemptions. Section 3 A
c counts each started $1,000. Section 3 E excludes dependent
c filers and applies this credit first, up to the tax after
c the 58.1-321 filing exclusion.
      reform=0d0
      if(law.eq.1989) then
c Wages and self-employment were combined before the mask.
c Count each spouse's inputs separately when the total is used.
         wages=abs(d(85))+abs(d(86))
         if(i49.eq.11) wages=0d0
         profit=abs(d(17)-d(216))+abs(d(216))
         if(i49.eq.17) profit=0d0
         bus=abs(u(211))+abs(u(212))+abs(u(214))+abs(u(215))
         prop=abs(u(79))+abs(u(213))
c Option 89 also folds the primary's two amounts into otherprop.
         if(extnd(89).gt.0d0.and.i49.ne.79) prop=abs(u(213))
     &      +abs(d(79)-d(211)-d(212))+abs(d(211))+abs(d(212))
         prop=prop+abs(u(73))+abs(u(74))+abs(u(75))
     &      +abs(u(76))+abs(u(77))+abs(u(78))
         if(iyear.ge.1987.and.extnd(86).gt.0d0) prop=abs(u(142))
         otheramt=abs(u(21))
         splitamt=0d0
         if(limited) then
c The spouse split below still uses individual business amounts.
            splitamt=profit
            profit=0d0
            prop=abs(business)
            if(iyear.ge.2024) then
               otheramt=0d0
            else
               splitamt=splitamt+abs(u(214))+abs(u(215))
               if(extnd(89).le.0d0) splitamt=splitamt+
     &            abs(u(211))+abs(u(212))
               bus=0d0
            endif
         endif
c law79 includes the four additional business fields twice.
         if(iyear.le.1986) bus=2d0*bus
c In 1981 interest and dividends share an exclusion.
         divscale=abs(c(4))+abs(u(14))
         if(iyear.eq.1981) then
            divamt=u(176)+u(177)
            if(divamt.le.0d0) divamt=u(12)
            divscale=abs(divamt)+abs(u(14))
            if(c(4).eq.0d0) divscale=0d0
         endif
c Keep offsetting gains separately until the loss limit binds.
c In law79 only half of a net long-term loss is deductible.
         gains=abs(u(68))+abs(u(70))
         if(iyear.ge.1997) gains=gains+abs(u(18))
         if(c(5).lt.0d0) then
            uncapped=c(5)
            if(iyear.le.1986.and.u(70).lt.0d0)
     &         uncapped=.5d0*(c(5)+min(0d0,u(68)))
            if(c(6).gt.uncapped) gains=abs(c(6))
         endif
         if(iyear.le.1986) gains=gains+abs(u(18))
c Use actual adjustments, taxable UI and retirement subtraction.
         agiscale=wages+profit+bus+prop+divscale+gains+otheramt
     &      +abs(u(19))+abs(u(20))+abs(u(22))+abs(u(23))+abs(u(24))
     &      +abs(u(72))+abs(u(224))+abs(c(17))+abs(c(78))
     &      +cash+abs(d(22))+abs(prior-agi)
         tol=64d0*epsilon(1d0)*agiscale
         if(sorm(mst,5000d0,8000d0/sep)-agi.gt.tol) statax=0d0
         agecap=statax
         base=17000d0
         step=2d0
         if(mst.eq.2) then
            base=34000d0
            step=1d0
         endif
c Compare each excess directly. Rounding the tolerance into the
c last cutoff can admit one more band than the schedule allows.
         if(agi-2d0*base.le.tol.and.d(105).eq.0d0) then
            iband=0
            do while(agi-(base+1000d0*iband).gt.tol)
               iband=iband+1
            enddo
            perex=35d0-step*iband
            reform=min(statax,perex*(d(7)+d(8)))
         endif
      endif
      if(mst.eq.2) then                                                         
        agimod  = agi - d(11)                                                
        agiw = .5*agimod + d(86) + elder/2d0                                             
        if(law.eq.1989) then
c 58.1-324 C 1. Each spouse's tax caps their credit, so
c put their own wages and business profit in that column.
c Option 49 restores the input after omitting it from AGI.
           if(i49.eq.11) agiw=.5d0*agi
           if(i49.ne.17) agiw=agiw+d(216)-.5d0*d(17)
c Option 89 repurposes the primary's two business fields.
           if(extnd(89).le.0d0) then
              if(i49.ne.211) agiw=agiw-.5d0*d(211)
              if(i49.ne.212) agiw=agiw-.5d0*d(212)
           endif
           if(i49.ne.214) agiw=agiw+.5d0*d(214)
           if(i49.ne.215) agiw=agiw+.5d0*d(215)
c 23 VAC 10-110-170 B 2. AGI splits taxable UI equally.
c Move half the difference to put it in the recipients' columns.
c c(78) is zero for fully excluded UI, including option 49=82.
           if(c(78).gt.0d0.and.d(82).gt.0d0) then
              uidiff=d(180)-x(35)
              if(iyear.eq.2009.or.iyear.eq.2020) then
c Split the unassigned gross benefits before applying IRC 85
c to each recipient. Limit exclusions to what AGI left out.
                 extra=.5d0*max(0d0,d(82)-(x(35)+d(180)))
                 uilim=2400d0
                 if(iyear.eq.2020) uilim=10200d0
                 exclp=min(x(35)+extra,uilim)
                 excls=min(d(180)+extra,uilim)
                 if(exclp+excls.gt.0d0) then
                    share=min(1d0,(d(82)-c(78))/(exclp+excls))
                    uidiff=uidiff+(exclp-excls)*share
                 endif
c Federal law87 assigns unnamed UI to the primary. If that
c excludes more, neither column can get more than the total.
                 uidiff=max(-c(78),min(c(78),uidiff))
              else
c The 1979-86 household exclusion has no per-recipient limit.
c Allocate the taxable fraction in proportion to gross UI.
                 uidiff=uidiff*(c(78)/d(82))
              endif
              agiw=agiw+.5d0*uidiff
           endif
        endif
        agih = agi-agiw
      endif                    
      if(mst.eq.2.and.law.le.1999.and.agi.gt.0) then                            
c Proposed VR 630-2-335 section 4 ties each credit to the
c exemptions claimed. Keep personal exemptions with their
c owners (58.1-324 C 5). Assume the primary claims dependents.
        if(law.eq.1989) then
c Split the full deduction, including child care, by income.
           dedw=deduc*twn(agiw/agi,0d0,1d0)
           dedh=deduc-dedw
           exempw=xmp(law)
           if(iages.ge.65) exempw=2d0*xmp(law)
           exemph=exemp-exempw
           taxyw=max(0d0,agiw-dedw-exempw)
           taxyh=max(0d0,agih-dedh-exemph)
c Only the allowed deduction (including capped care) enters
c these tests. Gross UI matters here only for the taxable split.
           if(c(78).gt.0d0)
     &        splitamt=splitamt+max(0d0,d(82)-c(78))
           told=tol+64d0*epsilon(1d0)*(splitamt+exemp+deduc)
           if(taxyw.le.told) taxyw=0d0
           if(taxyh.le.told) taxyh=0d0
c VR 630-2-330 B. If just one spouse has taxable income,
c that spouse alone owes the joint tax for the age credit.
           if(taxyw.eq.0d0.and.iaget.lt.62) agecap=0d0
           if(taxyh.eq.0d0.and.iages.lt.62) agecap=0d0
        else
           dedw=max(stded,xitded)*agiw/agi
           exempw=exemp*agiw/agi
           taxyw=max(0d0,agiw-dedw-exempw)
           taxyh=taxinc-taxyw
        endif
        call look2(tab,taxyh,4,n,taxh,1.0d0,0.0d0,rt,d)                      
        call look2(tab,taxyw,4,n,taxw,1.0d0,0.0d0,rt,d)                      
        if(reform.gt.0d0) then
c Use combined VAGI but cap each spouse's share separately.
c Choose joint or combined by the tax remaining after credit.
           combcr=min(taxh,perex*(1d0+d(8)))+min(taxw,perex)
           if(taxh+taxw-combcr.lt.statax-reform) then
              statax=taxh+taxw
              reform=combcr
c The later age credit can only use the claimant's balance.
              if(iaget.lt.62) agecap=max(0d0,taxw-perex)
              if(iages.lt.62)
     &           agecap=max(0d0,taxh-perex*(1d0+d(8)))
           endif
        else
           statax=min(statax,taxh+taxw)
        endif
      endif                         

c CREDITS                                                                   
      taxbc=statax
      credit = 0.                                                               
      twocrd = 0.                                                               

c Spouse Tax Adjustment since 2000                                              
      if(law.ge.2000.and.taxinc.gt.3000.and.mst.eq.2) then                      
c No exclusions are assigned to either spouse here. exclt and
c excls were never set, so pass zeros as other states do.
         call splitagi(agi,0d0,0d0,d,c,agit,agis)
         dedt=930
         deds=930
         if(d(205).ge.65) dedt=dedt+800
         if(d(206).ge.65) deds=deds+800
         taxint=agit-dedt
         taxins=agis-deds
         taxymin=min(taxint,taxins)
         taxyoth=max(0d0,taxinc-taxymin)
         halftaxy=taxinc/2d0
         taxyles=min(taxymin,halftaxy)
         taxybig=max(taxyoth,halftaxy)
         call look(tab,taxyles,4,n,taxles,1.0d00,0.0d0,rt,d)                  
         call look(tab,taxybig,4,n,taxbig,1.0d00,0.0d0,rt,d)
         spa=max(0d0,taxbc-(taxbig+taxles))
         twocrd=spa
         twocrd = min(259.d0,twocrd)   
         statax = max(0.d0,taxbc - twocrd) 
      endif        
c -- Old Age Credit  was repealed in 1990                                       
      ocred = 0.                                                                
      if(law.le.1989) then                                                      
        resid = max(0.0d0,agi-12000)                                            
        bens = c(84)                                                       
        ocred = .05*(max(0.0d0,((socmax(law)*d(9))-bens -resid*2.)))         
        if(law.eq.1989.and.retiry.ge.2000)  ocred = 0.                          
        if(law.eq.1989) ocred=min(ocred,agecap)
      endif                                                                     
c -- Energy credit for 1983-1986                                                
      encred = 0.                                                               
      if(law.ge.1983.and.law.le.1986) then                                      
        encred = min(d(38)*.6,1000.0d0)                                      
      endif                                                                     
      crlow = 0.                                                                
      earncr = 0.                                                               
c Credit for low income individuals since 2000                                  
      if(law.ge.2000) then  
         if(agi.le.cli(law)+(d(8)+d(7)-1)*cli1(law)) then
           crlow = 300.* (d(8)+d(7))
         endif
       endif
c Low-Income Individuals: You cannot claim the 65 or older or Blind exemptions  
c if you also claimed a Credit for Low-Income Individuals on Line 24 of Form 760
      if(elder.gt.0.d0) crlow = 0.d0
      if(in(law,2006,2021)) then
         eicnot=0.20d0*c(59)
         eicref=0
      elseif(in(law,2022,2024)) then 
         eicnot=0.20d0*c(59)
         eicref=0.15d0*c(59)
      elseif(law.ge.2025) then 
         eicnot=0.20d0*c(59)
         eicref=0.20d0*c(59)
      else
         eicref=0
         eicnot=0
         credref=0
      endif

c Form 760ADJ  
      crednot=min(reform+twocrd+ocred+encred,taxbc)
      stax1=max(0d0,taxbc-crednot-crlow)
      stax2=max(0d0,taxbc-crednot-eicnot)
      stax3=taxbc-crednot-eicref
      if(stax1.lt.min(stax2,stax3)) then 
         earncr=0
         gcred=min(crlow,taxbc)
         crednot=gcred
         credref=0
      elseif(stax2.le.min(stax1,stax3)) then
         earncr=min(eicnot,taxbc)
         gcred=0
         crednot=crednot+eicnot
         credref=0
      elseif(stax3.le.min(stax1,stax2)) then
         gcred=o
         earncr=eicref
         crednot=crednot
         credref=eicref
      endif
      rebate=varebate(law,mst,taxbc-crednot)
      crednot=min(taxbc,crednot+rebate)
      credit=crednot+credref
      statax = taxbc-credit

c Who must file                   
c      if(statax.gt.0d0) then                                              
c        if(law.ge.1979.and.law.le.1986) then                                      
c          if(agi.lt.3000) statax=0d0
c        else if(law.ge.1987.and.law.le.2004) then                                 
c          thres = sorm(mst,5000.0d0,8000.0d0)                                     
c          if(agi.lt.thres/sep) statax=0d0                                              
c        else if(law.ge.2005) then                                                 
c          thres = 7000.*d(7)                                                   
c          if(agi.lt.thres/sep) statax=0d0                                         
c        endif
c      endif                    
      if(int(extnd(30)).eq.147) write(*,va47)
      return                                                                    
      end                                                                       
  
      subroutine vatax(d,c,statax,law,lawyr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call vatax77(d,c,statax,law)
      else
         call vatax22(d,c,statax,law,lawyr)
      endif
      return
      end

      subroutine vatax22(d,c,statax,law,lawyr)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      common/mrhc/mrh
      common/sttaxc/sttax
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ylow,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxww
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in
      dimension d(255),c(255)                                           
      double precision tab(2,4)             
      dimension ixph(7),xphy(4,2022:last)
      dimension cli(2022:last),clidep(2022:last)
      dimension ylimita(2)
      dimension eicr(2022:last)
      namelist/va47/ylimit,penagi,agit,agis,eldedt,eldeds,crlow,
     & hymax,agi,x8t,x8s,x9,x10,x11,x12,x13,x14,x15,x15t,x15s,
     & x16a,x16b,x17
      namelist/vaspa/
     & agit,dedt,agis,deds,taxint,taxins,taxymin,elded,
     & taxyoth,halftacy,taxyles,taxybig,taxbig,taxles,spa

      data eicr/3*.15d0,.2d0/

c "age 65 and older deduction worksheet" in instructions
      data ylimita/50000d0,75000d0/
                                                                                
c Schedule A instructions, Line 17 (Pease) thresholds by federal
c status: single, joint or QSS, head of household, separate
      data xphy/286600d0,343950d0,315300d0,171975d0,
     3 307400d0,368900d0,338150d0,184450d0,
     4 323650d0,388400d0,356000d0,194200d0,
     5 332700d0,399200d0,365950d0,199600d0/
c xphy column for mst 1-7 (6 = separate, 5 = QSS, 7 = HOH)
      data ixph/1,2,4,3,2,4,3/
                                                                                
      data tab /3000.d0,2.d0,5000.d0,3.d0,17000.d0,5.d0,1.e20,5.75d0/               

c :poverty guideline table" in instructions
      data cli /                                                                
     2 13950.d0,14580d0,15060d0,15650.d0/                                        
      data clidep/                                                                
     2 4720.d0,5140d0,5418d0,5500d0/                                                  

c on form 760
      rt = 0.                                                                   
      statax = 0.
      taxinh=0d0
      taxinw=0d0
      taxh=0d0
      taxw=0d0
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c     AGI                                                                       
      agi = c(2)-d(22)                                                  
      fagi=agi
c Social security benefits in AGI - are not taxable in Virginia                 
      agi = agi-c(79)        
c Unemployment Compensation Benefits are not taxable                            
      agi = agi - c(78)
c Qualifying Retirement income sutraction for 1989                              
c Age deduction for 1990 and onward                                             
      retiry = d(20)+d(72)

      ylimit=ylimita(max(1,int(d(7))))
      fagi=agi-c(79)
      x8=0
      x8t=0
      x8s=0
      x9=0
      x10=0
      x11=0
      x12=0
      x13=0
      x14=0
      x15=0 
      x15t=0
      x15s=0
      if(d(9).gt.0) then      
c Form 760 instr. (2022 p.17): born on or before Jan 1, 1939, each
c spouse may claim $12,000 with no income test; the worksheet
c counts only those born Jan 2, 1939 or later
         nfull=0
         if(d(205).ge.65.and.law-int(d(205)).lt.1939) nfull=nfull+1
         if(d(206).ge.65.and.law-int(d(206)).lt.1939) nfull=nfull+1
         if(d(7).gt.1) then
            call splitagi(c(2),0d0,0d0,d,c,agit,agis)
            call penalloc(d,c(79),55,ssbent,ssbens)
            x9=ylimita(int(d(7)))
            x8t=agit-ssbent
            x8s=agis-ssbens
            x8=x8t+x8s                                                    
            if(x8.lt.x9) then 
               x10t=12000
               x10s=12000
               x11=0
            else
               x11=x8-x9
            endif
            x12=(d(9)-nfull)*12000
            x13=max(0d0,x12-x11)
            x15t=x13/2
            x15s=x13/2
            elded=x15t+x15s+12000*nfull
         else
            x8=c(2)-c(79)
            x9=ylimita(1)
            if(x8.lt.x9) then 
               x10=12000
            else
               x11=x8-x9
            endif   
            x12=12000
            x13=max(0d0,x12-x11)
            elded=x13
            if(nfull.gt.0) elded=12000
         endif
      else
         elded=0
      endif      
      agi = agi-elded

c Standard Deductions      
      if(int(c(26)).eq.1) then 
         stded=0d0                                                     
      else
         stded=vastded(d,c,law)
      endif                      

c Itemized Deductions                                                           
      if(c(26).gt.0.d0) then                          
         stx = min(d(50),max(0.d0,saltlimf(law)/sep-d(51)))
         xlin1 = stx+d(51)+d(54)+d(56)+d(66)+
     &        c(23)+c(97)
         casu = max(0.d0,d(61)-100.d0)
         agix = max(0.d0,agi)
         casu = max(0.d0,casu-0.1d0*agix)
         xlin2 = casu+c(20)+d(53)
         xitded = xlin1+xlin2
         agithd = xphy(ixph(mst),law)
         if(c(2).gt.agithd) then
            xlin3 = xlin1-xlin2
            if(xlin3.gt.0.d0) then
               xlin4 = 0.8d0*xlin3
               xlin8 = 0.03d0*(c(2)-agithd)
               xlin9 = min(xlin4,xlin8)
               xlin11 = xlin9/xlin3
               alin17 = xlin1-xlin9
               alin18 = stx
               if(xlin9.gt.0.d0) then
                  xlin13 = stx
                  xlin14 = xlin13*xlin11
                  alin18 = xlin13-xlin14
               endif
               xitded = max(0.d0,alin17-alin18)
            endif
         else
            xitded = xitded-d(50)
         endif
      endif                                                                     

c Child and Dependent Care expenses                                             
      child = 0.                                                                
      chexp=d(64)
      if(d(2).eq.6) chexp=0
      kids=min(2,numlt(13,d))
      child = min(chexp,sern(d),kids*3000d0)
      childmax=3000d0
      child2 = min(chexp,sern(d),min(d(8),2.0d0)*childmax)
      ided = int(d(4))                                                       
      deduc = max(stded,xitded)+child 

c Exemptions                                                                    
c A dependent's own $930 exemption is unverified. Keep d(7)=0.
      exemp = (d(7)+d(8))*930d0+(d(9)+d(10))*800d0               

c Taxable Income                                                                
      taxinc = max(0.0d0,agi - deduc - exemp)

c Calculation of State Tax                                                      
      call look(tab,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                  


c For dependents, add back the age deduction under our reading
c of 58.1-321(A)(1). Printed Form 760 line 9 tests income after it.
      if(d(105).gt.0d0) then
         if(agi+elded.lt.11950d0) statax=0d0
      elseif(agi.lt.11950d0*d(7)) then
         statax=0d0
      endif

c CREDITS
      taxbc=statax

      credit = 0.                                                               
      twocrd = 0.                                                               

c Spouse Tax Adjustment since 2000 
      if(taxinc.gt.3000.and.mst.eq.2) then                      
         call splitagi(agi+c(78),x15t,x15s,d,c,agit,agis)
         dedt=930
         deds=930
         if(d(205).ge.65) dedt=dedt+800
         if(d(206).ge.65) deds=deds+800
         taxint=agit-dedt
         taxins=agis-deds
         taxymin=min(taxint,taxins)
         taxyoth=max(0d0,taxinc-taxymin)
         halftaxy=taxinc/2d0
         taxyles=min(taxymin,halftaxy)
         taxybig=max(taxyoth,halftaxy)
         call look(tab,taxyles,4,n,taxles,1.0d00,0.0d0,rt,d)                  
         call look(tab,taxybig,4,n,taxbig,1.0d00,0.0d0,rt,d)
         sum=taxbig+taxles
         spa=max(0d0,taxbc-sum)
         twocrd=spa
         twocrd = min(259.d0,twocrd)   
         statax = max(0.d0,taxbc - twocrd)
         if(int(extnd(30)).eq.147)write(*,vaspa) 
      endif        

c Credit for low income individuals since 2000                                  
      crlow = 0.                                                                
      earncr = 0.                                                               
      staxax1=1d20
      statax2=1d20
      earncr=0d0
      hymax=cli(law)+(d(8)+d(7)-1)*clidep(law) 
      if(agi.le.hymax) then
         x13=300.*(d(8)+d(7))
      else
         x13=0
      endif
      x13=min(x13,taxbc-twocrd)

c Low-Income Individuals: You cannot claim the 65 or older or Blind exemptions  
c if you also claimed a Credit for Low-Income Individuals on Line 24 of Form 760
      if(elded.gt.0.d0) crlow = 0.d0
      x14=c(59)
      x15=.2*x14
      x16a=max(x13,x15)
c Schedule ADJ line 16b: refundable 15% of federal EIC, 20% for
c 2025 (2025 Form 760 instr. p.31: "Line 16b Multiply Line 14 by 20%")
      x16b=eicr(law)*x14
      x17=max(min(taxbc-twocrd,x15),x16b)
      earncr=max(x13,x17)
      encred=0
      ocred=0
      statax=statax-earncr
      credit=earncr+twocrd+crlow
c Use the requested state year so projections do not repeat a
c one-time rebate from the last year of the tax tables.
      rebate=varebate(lawyr,mst,statax)
      statax=statax-rebate
      if(int(extnd(30)).eq.147) write(*,va47)
      return                                                                    
      end                                                                       
