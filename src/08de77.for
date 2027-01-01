
      subroutine detax77(d,c,statax,law,form,off,fedagi,adjust)
c guessed at 2024 chlim,xmp
c energy efficiency rebate (d(38)) should probably be ignored.
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024,las=1)
      integer sep                                                               
      logical in,mfs,sepcmb
      logical itemize,form,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/mrhc/mrh
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension tab98(2,7),tab99(2,7)
      dimension tab(2,17),tab77(17),tab79(17),tab80(17)
      dimension tab85(17),tab86(17),tab87(17),tab88(17),tab96(17)               
      dimension d(255),c(255),xmp(1977:last,3),ded(1977:1986),          
     & xcoef(1991:1997),aif92(1992:2012),chlim(1999:last),pns(1977:last)        
     &,aif13(2013:2017),vui(255)
      namelist/de08/ pent,pens,retyt,retys,retded,retdedt,retdeds,
     & agit,agis,agi,tage,sage,taxinh,taxinw,stath,statw,gcredt,gcreds,
     & eicref,eicnon
c 30 Del. C. 1106(b)(3). From age 60 the pension limit rose
c from $2,000 (60 Del. Laws ch. 269) to $3,000 in 1987 (65 ch.
c 203), $5,000 in 1999 (71 ch. 352) and $12,500 in 2000
c (72 ch. 246). Below age 60 it stayed at $2,000.
      data pns/10*2000d0,12*3000d0,5000d0,24*12500d0,las*12500d0/
      data chlim/4*720.0d0,18*1050.0d0,3*4000.d0,las*4000.d0/                                 
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data aif92/                                                               
     &  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.2120d0,             
     &  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.3950d0,             
     &  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.6680d0,             
     &2*1.6955d0, 1.7365d0/                                                     
      data xcoef/1.,1.05250d0,1.08450d0,1.1180d0,1.1470d0,1.17950d0,            
     & 1.2120d0/                                                                
c Rates change, brackets don't.  Later these rates will be substituted          
c  into the "tab" array(up to 1998).                                            
      data tab / 1000.0d0, 0.0d0,  2000.0d0, 0.0d0, 3000.0d0, 0.0d0,            
     &           4000.0d0, 0.0d0,  5000.0d0, 0.0d0, 6000.0d0, 0.0d0,            
     &           8000.0d0, 0.0d0, 10000.0d0, 0.0d0,15000.0d0, 0.0d0,            
     &          20000.0d0, 0.0d0, 25000.0d0, 0.0d0,30000.0d0, 0.0d0,            
     &          40000.0d0, 0.0d0, 50000.0d0, 0.0d0,75000.0d0, 0.0d0,            
     &         100000.0d0, 0.0d0,     1.e20, 0.0d0/                             
c 1977                                                                          
      data tab77/1.6d0,2.2d0,3.3d0, 4.4d0, 5.5d0, 6.6d0, 7.7d0,                 
     &         3*8.8d0,9.3d0,9.9d0,12.1d0,13.2d0,15.4d0,16.5d0, 19.8d0/         
c 1979                                                                          
      data tab79/1.5d0 , 2.1d0, 3.15d0, 4.3d0, 5.35d0, 6.4d0 ,                  
     &           7.45d0, 8.4d0, 8.5d0 , 8.6d0, 9.05d0, 9.65d0,                  
     &          11.55d0,12.8d0,14.45d0,15.5d0,16.65d0/                          
c 1980                                                                          
      data tab80/1.4d0, 2.0d0,3.0d0,4.2d0,5.2d0, 6.2d0, 7.2d0,                  
     &           8.0d0, 8.2d0,8.4d0,8.8d0,9.4d0,11.0d0,12.2d0,                  
     &        3*13.5d0/                                                         
c 1985                                                                          
      data tab85/1.3d0,1.8d0,2.7d0,3.8d0,4.7d0,5.6d0, 6.5d0,                    
     &           7.2d0,7.4d0,7.6d0,7.9d0,8.5d0,9.9d0,                           
     &        4*10.7d0/                                                         
c 1986                                                                          
      data tab86/1.2d0,1.6d0,2.5d0,3.5d0,4.3d0,5.1d0,  5.9d0,                   
     &           6.6d0,6.7d0,6.9d0,7.2d0,7.7d0,9.0d0,4*9.7d0/                   
c 1987                                                                          
      data tab87/1.0d0,1.4d0,2.3d0,3.2d0,3.9d0,4.6d0,  5.4d0,                   
     &           6.0d0,6.1d0,6.3d0,6.5d0,7.0d0,8.2d0,4*8.8d0/                   
c 1988                                                                          
      data tab88/2*0.0d0,3*3.2d0,3*5.0d0,2*6.0d0,                         
     &             6.6d0,7.0d0,  7.6d0,4*7.7d0/                                 
c 1996                                                                          
      data tab96/2*0.0d0,3*3.2d0,3*5.0d0,2*6.0d0,                   
     &           6.35d0,6.65d0,7.1d0,4*7.1d0/                                   
c 1997-98, 30 Del. C. 1102(a)(7)
      data tab98/ 2000.0d0, 0.0d0,  5000.0d0, 3.10d0,
     & 10000.0d0, 4.85d0, 20000.0d0, 5.80d0, 25000.0d0, 6.15d0,
     & 30000.0d0, 6.45d0, 1.e20, 6.90d0/
c 1999, 30 Del. C. 1102(a)(8)-(9)
      data tab99/ 2000.0d0, 0.0d0,  5000.0d0, 2.60d0,
     & 10000.0d0, 4.30d0, 20000.0d0, 5.20d0, 25000.0d0, 5.60d0,
     & 60000.0d0, 5.95d0, 1.e20, 6.40d0/
      data xmp/
     &  8*600.0d0,800.0d0,2*1000.0d0,8*1250.0d0,27*0.0d0,las*0.d0,                
     &  11*1.0d0,35*0.0d0,las*0.d0,                                     
     &  10*0.0d0,2*.250d0,37*.50d0,las*.5d0/                            
      data ded/10*.20d0/                                                        
      taxinh=0.
      taxinw=0.
      statw=1d20
      stath=1d20 
      do 20 i=1,17                                                              
         if(law.eq.1977.or.law.eq.1978) tab(2,i)=tab77(i)                       
         if(law.eq.1979) tab(2,i)=tab79(i)                                      
         if(law.ge.1980.and.law.le.1984) tab(2,i)=tab80(i)                      
         if(law.eq.1985) tab(2,i)=tab85(i)                                      
         if(law.eq.1986) tab(2,i)=tab86(i)                                      
         if(law.eq.1987) tab(2,i)=tab87(i)                                      
         if(law.ge.1988.and.law.le.1995) tab(2,i)=tab88(i)                      
         if(law.eq.1996) tab(2,i)=tab96(i)                                      
20    continue                                                                  
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)phas92=100000.*aif92(law)/sep              
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c   AGI                                                                         
c    can't add fed tax refund or subtract interest on US obligations            
c    adjustment for poor and elderly/can't calculate for disabled               

c Social Security Benefits and State Tax refund are not taxable                 
      refund=d(22)
      agi=c(2)-c(79)-refund

c 30 Del. C. 1106(b)(10): subtract only benefits in federal AGI.
      if(law.eq.2020) then
         agi=agi-c(78)
      else if(law.eq.2021) then
         if(mst.eq.2) then
c Option 79 can pair 2021 with a federal exclusion.
            agi=agi-c(78)
         else
            agi=agi-d(82)
         endif
      endif
      bexp=d(9)+d(10)                                                     
      pension=d(20)+d(72)
      penexc = 0.                                                               
      eri=0.d0

c A known spouse can already account for the age count.
      tage=d(205)
      sage=d(206)
      if(d(205).eq.0) then
         if(d(9).eq.2d0.or.(d(9).eq.1d0.and.sage.lt.65d0))
     &      tage=65d0
         if(d(9).eq.2d0) sage=65d0
      endif

c 60 or over pension exclusion (line 34 in 2006)

c retirement exclusion for those 60 and over  (line 39 in 2006)                            
      eldexc = 0.d0
      pension=d(20)+d(72)
c From age 60 count interest and dividends from 1997 (71 Del.
c Laws ch. 131) and positive net gains from 2000 (72 ch. 243).
c Split investment income equally on joint returns.
      shift=0d0
      if(law.lt.2000) then
         call penalloc(d,pension,60,pent,pens)
         cret=0d0
         if(law.ge.1997) then
            cret=d(12)+d(14)
            if(.not.ispuf) cret=cret-.001d0
         endif
c Keep the dividend marker out of the low-income test in deage.
         if(tage.ge.60d0.or.(mst.eq.2.and.sage.ge.60d0))
     &      agi=agi-agimill(int(d(101)))
c When only one spouse is 60, put the pension in the column
c claiming it. splitagi otherwise halves it at ages 55 to 59.
         if(mst.eq.2.and.
     &      ((d(205).ge.60d0).neqv.(d(206).ge.60d0))) then
            call penalloc(d,pension,55,colt,cols)
            shift=pent-colt
         endif
      else
c Match splitagi's ownership before applying each age limit.
         call penalloc(d,pension,55,pent,pens)
         cret=d(12)+d(14)+max(0d0,c(6))
         if(form.and..not.ispuf) cret=cret-.001d0
      endif
      crett=cret
      crets=0d0
      if(d(7).gt.1) then
          crett=cret/2
          crets=cret/2
      endif
      if(tage.ge.60d0) pent=pent+crett
      if(mst.eq.2.and.sage.ge.60d0) pens=pens+crets
      if(tage.ge.60d0) then 
         retdedt=min(pent,pns(law))
      else
         retdedt=min(pent,2000d0)
      endif
      if(mst.eq.2) then 
         if(sage.ge.60d0) then 
            retdeds=min(pens,pns(law))
         else
            retdeds=min(pens,2000d0)
         endif
      else
         retdeds=0
      endif
      retded=retdedt+retdeds
c Married Filing Combined Return
      if(mst.eq.2) then
c PIT-RES line 6 subtracts each spouse's exclusion in that spouse's
c column before line 12 Delaware AGI (filing status 4). Remove
c taxable Social Security from the same column as splitagi.
         call benalloc(d,c(79),55,ssbent,ssbens)
         call uiowned(d,c,vui)
c Section 1106(b)(10) leaves neither spouse any taxable UI.
         if(law.eq.2020.or.law.eq.2021) then
            vui(82)=0d0
            vui(180)=0d0
         else if(law.eq.2009.and.int(d(101)).eq.2009.and.
     &           c(78).lt.d(82)) then
c IRC 85(c): keep each recipient's first $2,400 out of the split.
            call uitaxed(d,c,vui(82),vui(180))
         endif
         call splitagi(agi-retded,retdedt+ssbent-shift,
     &                 retdeds+ssbens+shift,vui,c,agit,agis)
         cinc=agi-(agit+agis)
      else
         agit=0
         agis=0
      endif
      agi=agi-retded
      call deage(d,tage,sage,agi,agit,agis,off)

c     DEDUCTIONS                                                                
c     when 1987 data is in use; after 1988 separate filers are allowed          
c     different passive real estate losses than fed 
      if(law.le.1987) then                                                      
c Former 30 Del. C. 1108 (57 Del. Laws ch. 737). Joint and
c single returns share the $1,000 limit. Separate returns use
c each spouse's modified AGI and a $500 limit apiece.
c https://www.legis.delaware.gov/SessionLaws/Chapter?id=28246
        stded=min(1000d0/sep,.1d0*max(0d0,agi))
        stdedh=min(500d0,.1d0*max(0d0,agit))
        stdedw=min(500d0,.1d0*max(0d0,agis))
      else
c 30 Del. C. 1108(a). 66 Del. Laws ch. 95 (1988), 71 ch. 347
c (1999), 72 ch. 241 (2000). Dependents get the single amount.
        stdedh=800d0
        if(law.eq.1999) stdedh=2000d0
        if(law.ge.2000) stdedh=3250d0
        stdedw=stdedh
        stded=1300d0
        if(law.ge.1999) stded=3250d0
        if(sep.eq.2) stded=stdedh
        if(mst.eq.2) stded=stdedh+stdedw
      endif

c Section 1108(b). The age addition began in 1987 (66 ch. 93).
      stdx=0d0
      if(law.ge.1987) stdx=1000d0
      if(law.ge.1999) stdx=2500d0
      stded=stded+stdx*bexp
      if(tage.ge.65d0) stdedh=stdedh+stdx
      if(sage.ge.65d0) stdedw=stdedw+stdx
c Before 1988, the two limits can sum to less than the joint
c deduction. Report their sum when separate filing wins.
      stdsep=stdedh+stdedw
c Itemized deductions. 2020 PIT-RSA line 11 excludes gifts
c already on Form 1040 line 10b, which is c(235).
c Schedule A lines 5d and 5e use the paired federal year's cap.
c Take out only the state income tax that the cap let in.
      if(law.le.2018) then
         own=d(50)
         own=max(0d0,own-max(0d0,c(217)-c(215)))
         xitded=c(30)-own-c(235)
         if(law.le.2017) xitded=max(0d0,xitded)
      else
         sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                   
         allowed = min(10000.d0/sep,d(51)+d(50)+d(54))                   
c PIT-RSA line 5f caps SALT at $10,000 ($5,000 if married filing separately).
         gifts=max(0d0,giftded(d,c)-c(235))
         xitded = c(230)+min(10000d0/sep,d(51)+d(52)+d(54)+d(55))
     & +d(56)+c(236)+d(53)+gifts+max(0d0,d(61)-.1d0*fedagi)
         if(mrh.eq.1) xitded=min(10000d0/sep,d(51))+d(54)+d(56)
     &                       +c(236)+gifts
c PIT-RSA line 16 counts other deductions outside the SALT cap.
         xitded=xitded+d(66)
      endif                                                                     
      if(law.ge.1981) xitded = xitded+d(34)                                  
      if(form.and.law.ge.2023) then
c For the whole-dollar schedule adjust holds line 14.
         xitded=dersa(d,c,fedagi,10000d0/sep,adjust,law)
      else if(form) then
         xitded=xitded+adjust
      endif
      if(law.le.1986) then                                                      
          ylimi = ded(law)                                                      
          char = d(58)+d(59)+d(60)                                     
c From 1982 use the full gift saved for Delaware even when the
c federal filer took less.
          if(in(int(d(101)),1982,1986)) char=giftded(d,c)
          xitded = xitded-max(char-ylimi*max(0.0d0,agi),0.0d0)                  
      endif                                                                     
      if(law.eq.1987) xitded = xitded * 1.12                                    
      if(law.ge.1991.and.law.le.2017) then                                      
          phase=agi-off
          testagi=phase
          if(form) testagi=wcent(phase,d)
          if(testagi.gt.phas92) then
c Section 68(c)(2) protects the investment interest in c(30).
            subject=max(0d0,xitded-c(236))
            reduce=min(.8d0*subject,.03d0*(phase-phas92))
            if(law.eq.2006.or.law.eq.2007) reduce = 2*reduce/3                  
            if(law.eq.2008.or.law.eq.2009) reduce = reduce/3                    
            if(law.ge.2010.and.law.le.2012) reduce = 0                          
            xitded = xitded-reduce                                              
          endif                                                                 
      endif     
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999.and.mst.ne.2) xitded=0
      deduc=max(stded,xitded)
c A taxpayer can elect to use the standard deduction even he uses               
c itemized deductions in the Federal law.                                       
c EXEMPTIONS                                                                    
      num=int(c(68))                                                       
c Section 1110(a) gives another to each spouse aged 60 or over.
      exgap=0d0
      if(in(law,1989,1995)) then
         ntold=merge(1,0,d(205).ge.60d0)
         nsold=merge(1,0,mst.eq.2.and.d(206).ge.60d0)
         num=num+ntold+nsold
         exgap=.5d0*(ntold-nsold)*xmp(law,1)
      endif
      exemp = 0.                                                                
      if(law.le.1987) then                                                      
c Former 1107(b) allows the federal tax deduction even for a
c dependent. Section 1110 ties exemptions to the federal count.
c https://www.legis.delaware.gov/SessionLaws/Chapter?id=27138
       filers=max(1d0,d(7))
       exemp=(num*xmp(law,1))+twn(c(1),0.0d0,300.d0*filers)
c since 1996 only personal exemption credit exists, no exemptions               
      else if(law.ge.1988.and.law.le.1995) then                                 
        exemp=(num*xmp(law,1))                                                  
      endif           

      taxinc = max(0.0d0,agi-deduc-exemp) 
      yj=taxinc
      if(form) yj=wdollar(max(0d0,taxinc-off),d)
c PIT-RES lines 12 and 13 round separately before subtraction.
      if(form.and.law.ge.2023) then
         yj=max(0d0,wdollar(agi-off,d)-wdollar(deduc,d))
         taxinc=yj
      endif
      if(law.le.1996) then
         call look(tab,yj,17,n,statax,1d0,0d0,rt,d)
      else if(law.le.1998) then
         call look(tab98,yj,7,n,statax,1d0,0d0,rt,d)
      else if(law.eq.1999) then
         call look(tab99,yj,7,n,statax,1d0,0d0,rt,d)
      else
         call delook(d,law,form,yj,statax,rt)
      endif
      taxbc=statax
      sepcmb=.false.
c allocate person exemption credit
      if(law.le.1995) then
         pcrd=0d0 
      elseif(in(law,1996,1999)) then
         pcrd=100d0
      elseif(law.ge.2000) then
         pcrd=110d0
      endif

      gcred=pcrd*(d(7)+d(8))
      if(d(105).gt.0d0.and.d(101).ge.2005d0) gcred=0d0
      gcredt=pcrd
      gcreds=pcrd
      if(tage.ge.60d0) then
         gcred=gcred+pcrd
         gcredt=gcredt+pcrd
      endif
      if(sage.ge.60d0) then
         gcred=gcred+pcrd 
         gcreds=gcreds+pcrd
      endif
c Limit nonrefundable credits before comparing filing statuses.
      care=c(53)*xmp(law,3)
      if(law.ge.1999) care=min(care,chlim(law))
      if(form) care=dnint(rndup(care))
      gcred=min(gcred,taxbc)
      chcr=min(care,taxbc-gcred)
      statax=taxbc-gcred-chcr
c 30 Del. C. 1117(b). Compare filing methods after the EITC.
c Only the higher taxable income column can use it in desep.
      eicnon=0d0
      eicref=0d0
      if(law.ge.2006) then
         if(law.ge.2021) eicref=.045d0*c(59)
         eicnon =.2d0*c(59)
         if(form) then
            eicref=dnint(rndup(eicref))
            eicnon=dnint(rndup(eicnon))
         endif
      endif

      if(mst.eq.2.and.agi.gt.0) then
c Prorate itemized expenses on the same positive income basis
c in both columns. A spouse with a loss gets no deduction.
         agih=max(0d0,agit-.5d0*off)
         agiw=max(0d0,agis-.5d0*off)
c Try both common methods after credits. On ties keep the
c previous choice. Without positive income there is no split.
         itemize=xitded.gt.stdsep.and.agih+agiw.gt.0d0
         bestsep=1d20
         sepcaft=0d0
         do method=1,2
            if(method.eq.2.and.agih+agiw.le.0d0) exit
            if(itemize) then
               wth=agih
               wtw=agiw
c The form divides by its whole-dollar incomes.
               if(form.and.law.ge.2023) then
                  wth=wdollar(agih,d)
                  wtw=wdollar(agiw,d)
               endif
               if(wth+wtw.le.0d0) exit
               deduch=xitded*wth/(wth+wtw)
               deducw=xitded*wtw/(wth+wtw)
c Schedule RSA totals whole dollars, and the two columns add to it.
               if(form.and.law.ge.2023) then
                  deduch=wdollar(wdollar(xitded,d)*wth/(wth+wtw),d)
                  deducw=wdollar(xitded,d)-deduch
               endif
            else
               deduch=stdedh
               deducw=stdedw
            endif
            baseh=max(0.d0,agit-deduch-.5d0*exemp-exgap)
            basew=max(0.d0,agis-deducw-.5d0*exemp+exgap)
            yh=baseh
            yw=basew
            if(form.and.law.ge.2023) then
               yh=max(0d0,wdollar(agih,d)-wdollar(deduch,d))
               yw=max(0d0,wdollar(agiw,d)-wdollar(deducw,d))
            else if(form) then
               yh=wdollar(max(0d0,baseh-.5d0*off),d)
               yw=wdollar(max(0d0,basew-.5d0*off),d)
            endif
            if(law.le.1996) then
               call look(tab,yh,17,n,dueh,1d0,0d0,rth,d)
               call look(tab,yw,17,n,duew,1d0,0d0,rtw,d)
            else if(law.le.1998) then
               call look(tab98,yh,7,n,dueh,1d0,0d0,rth,d)
               call look(tab98,yw,7,n,duew,1d0,0d0,rtw,d)
            else if(law.eq.1999) then
               call look(tab99,yh,7,n,dueh,1d0,0d0,rth,d)
               call look(tab99,yw,7,n,duew,1d0,0d0,rtw,d)
            else
               call delook(d,law,form,yh,dueh,rth)
               call delook(d,law,form,yw,duew,rtw)
            endif
            call desep(yh,yw,dueh,duew,gcredt,gcreds,
     &                 int(d(8)),pcrd,care,stats,chcrs,eicnon,
     &                 eicref,sepcap)
            separate=stats-max(eicref,sepcap)
c Keep the winning columns for the detailed report.
            if(separate.lt.bestsep.or.
     &         (separate.eq.bestsep.and.stats.lt.sepcaft)) then
               bestsep=separate
               sepcaft=stats
               bestcap=sepcap
               bestcare=chcrs
               bestrt=max(rth,rtw)
               taxinh=baseh
               taxinw=basew
               if(form.and.law.ge.2023) then
                  taxinh=yh
                  taxinw=yw
               endif
               stath=dueh
               statw=duew
            endif
            itemize=.not.itemize
         enddo
         due=statax-max(eicref,min(statax,eicnon))
         if(bestsep.lt.due.or.
     &      (bestsep.eq.due.and.sepcaft.lt.statax)) then
            eicnon=bestcap
            sepcmb=.true.
            agi=agit+agis
            stded=stdsep
            taxinc=taxinh+taxinw
            taxbc=stath+statw
            statax=sepcaft
            chcr=bestcare
            gcred=taxbc-statax-chcr
c Report the higher bracket only if separate filing wins.
            rt=bestrt
         endif
      endif

c since 2006, EITC - non-refundable                                             
      earncr = 0.                                                               
      if(law.ge.2006.and.law.le.2020) then                                      
         earncr=eicnon
         statax=max(0.0d0,statax-earncr)
         credit = earncr
      else if(law.ge.2021) then                                                 
c ref crdt of 4.5% of the fed eic or a nonref crdt of 20% of the fed eic        
         statax1=statax-eicref
         statax2=max(0d0,statax-eicnon)
         if(statax1.lt.statax2) then 
           statax=statax1
           credit=credit+eicref
           earncr=eicref
         else
           earncr=min(statax,eicnon)
           statax=statax2
           credit=credit+eicnon
         endif
      endif           

c 83 Del. Laws ch. 290 includes eligible dependent filers.
      rebate=rebatef(300d0*max(1d0,d(7)),law,2020,2022)
      statax=statax-rebate
      if(int(extnd(30)).eq.108) write(*,de08)
      return                                                                    
      end    
