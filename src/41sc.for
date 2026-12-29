
c TAXSIM's own dividend of a tenth of a cent in South Carolina's
c income. From 1984 the state takes out all taxable Social Security,
c and with it what the dividend added there.
      double precision function scown(d,c,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      scown=c(2)-cleanfagi(d,c)
      if(law.ge.1984) scown=agimill(int(d(101)))/stflate(d)
      end

      subroutine sctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      double precision tx,dedgan,stdobbb
      call scmods
      if(law.le.2021) then
         call sctax77(d,c,statax,law,tx,dedgan)
      else
         call sctax22(d,c,statax,law,tx,dedgan,stdobbb)
      endif
      return

      contains
c SC1040 additions and capital gain subtraction, both schedules.
      subroutine scmods
      integer sep,fedyr
      i49=int(extnd(49))
      sep=1
      if(d(2).eq.3d0.or.d(2).eq.6d0) sep=2

c Act 189 sec. 62. Only from 1993 does a short loss reduce
c the base (IL 93-18). nlaw has restored the omitted input.
      glong=d(70)
      if(i49.eq.70) glong=0d0
      if(i49.ne.88) glong=glong-d(88)
      if(law.ge.1993.and.i49.ne.68) glong=glong+min(0d0,d(68))
      rate=0d0
      if(law.eq.1990) rate=.14d0
      if(law.ge.1991) rate=.29d0
      if(law.ge.1995) rate=.44d0
      dedgan=rate*max(0d0,glong)

      tx=0d0
      stdobbb=0d0
      if(law.lt.1995) return
      fedyr=int(d(101))
      mst=mstsurv(int(d(2)))
      if(law.eq.2025.and.fedyr.ge.2025)
     &   stdobbb=filing(mst,750.,1500.,1125.,750.)
      if(c(26).eq.0d0) return

c Section 12-6-1130(2). The itemized trial can zero c(3).
c c(177) retains the federal standard deduction including age.
      fsded=c(177)
      if(sep.eq.2) fsded=0d0
      prop=d(51)+d(54)
      if(i49.eq.51) prop=prop-d(51)
      if(i49.eq.54) prop=prop-d(54)
      paid=max(0d0,d(50))
      if(i49.eq.50) paid=0d0
      if(fedyr.ge.2018) then
c Schedule A line 5e already applies the federal year's cap
c and phaseout. Property uses the available room first.
c The larger of income and sales tax is added back.
         paid=max(0d0,c(215)-prop)
      elseif(fedyr.ge.1987) then
         paid=max(0d0,c(215))
c The worksheets of 2013-17 take Schedule A before the federal
c limit: the whole tax and the whole total.
         if(c(30).gt.0d0.and.(law.lt.2013.or.law.gt.2017))
     &      paid=paid*(1d0-c(34)/c(30))
      endif
      gross=c(24)
      if(law.ge.2013.and.law.le.2017.and.fedyr.le.2017)
     &   gross=c(24)+c(34)
      excess=max(0d0,gross-fsded)
      stdobbb=0d0
      tx=min(paid,excess)
c IL 26-4 item 6, SC1040 lines e and r. Restore only property
c deducted above the 2024 cap, net of unused deductions. The
c senior deduction c(221) counts: sctax22 adds it back whole.
      if(law.eq.2025.and.fedyr.ge.2025)
     &   tx=tx+max(0d0,min(prop,c(215))-10000d0/sep
     &             -max(0d0,c(24)+c(221)-c(2)))
      end subroutine scmods
      end

      subroutine sctax77(d,c,statax,law,tx,dedgan)
c 2024 xyz from ~https://dor.sc.gov/forms-site/Forms/SC1040ES_2024.pdf~
c xmp and earmax need updating for 2024
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension aif02(2002:2022)                
      dimension d(255),c(255)
      dimension aif(1977:2000),aif92(1991:2012),aif13(2013:2017)         
      dimension tab(2,6),tab85s(2,11),tab85j(2,7)                               
      dimension tab87(2,5),exs(1985:1986),exj(1985:1986)                        
      dimension gas(1977:1981),tab95(2,6),tab01(2,10)                       
     &,tab03(2,6),tab09(2,6),tab0721(2,6,2007:2021),
     & tab22(3,3,2022:2025)
      dimension tab90(2,6),eicr(2018:last),earmax(1987:last),                   
     & xmp(2018:last)
      dimension phase1(2013:2017),phasej(2013:2017),phaseh(2013:2017)
      data phase1/250000d0,254200d0,258250d0,259400d0,261500d0/
      data phasej/300000d0,305050d0,309900d0,311300d0,313800d0/
      data phaseh/275000d0,279650d0,284050d0,285350d0,287650d0/
      dimension pnsion(1977:last),pns65(1993:last),char(1977:1984)              
      double precision irales,keoles                                            
      logical roundsc,overcent,scform,sclose,nodiv
      common/scgapc/scgap
      integer sep                               
c Worksheet for South Carolina Dependent Exemption                                
      data xmp /4110.d0,4190.d0,4260.d0,4300.d0,4430.d0,
     3 4610d0,4790d0,las*4930d0/
c Worksheet for Two Wage Earner Credit
      data earmax/
     & 31*30000.d0,33333.d0,36667.d0,40000.d0,43333.d0,46667.d0,
     3 2*50000d0,las*50000d0/              
c SC Act 40 of 2017 sec. 16 (12-6-3632). SCDOR IL 17-15 p. 8
c gives the rounded percentages for 2018-23. See also sctax22.
      data eicr/.2083d0,.4167d0,.625d0,.8333d0,1.0417d0,2*1.25d0,
     4 las*1.25d0/                                  
      data aif13/1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0/                       
      data aif02/                                                               
     &    .9625d0,  2*1.d0,  1.025d0,  1.054d0,  1.0708d0, 1.0958d0,            
     9   1.1125d0,1.1417d0,  1.15d0 ,  1.167d0,  1.1875d0,2*1.2d0,              
     6   1.21666d0,1.22083d0,1.2375d0, 3*1.279d0, las*1.279d0/                            
      data aif92/1.d0,                                                          
     &           1.0525d0, 1.0845d0, 1.118d0, 1.147d0 , 1.1795d0,               
     &           1.212d0 , 1.245d0 , 1.266d0, 1.2895d0, 1.3295d0,               
     &           1.373d0 , 1.395d0 , 1.427d0, 1.4595d0, 1.505d0 ,               
     &           1.564d0 , 1.5995d0, 1.668d0,2*1.6955d0,1.7365d0/               
      data tab/     2000.0d0, 2.0d0,  4000.0d0, 3.0d0, 6000.0d0,4.0d0,          
     &              8000.0d0, 5.0d0, 10000.0d0, 6.0d0, 1.e20,7.0d0/             
      data tab85s/                                                              
     &     1600.0d0, 2.0d0 , 2600.0d0, 2.5d0, 3600.0d0, 3.0d0,                  
     &     4600.0d0, 3.6d0 , 5600.0d0, 4.0d0, 6600.0d0, 4.6d0,                  
     &     7600.0d0, 5.0d0 , 8600.0d0, 5.5d0, 9600.0d0, 6.0d0,                  
     &    10600.0d0, 6.4d0 ,    1.e20, 7.0d0/                                   
      data tab85j/                                                              
     &     2000.0d0, 2.0d0 , 4000.0d0, 3.0d0, 6000.0d0, 4.0d0,                  
     &     8000.0d0, 5.0d0 ,10000.0d0, 6.0d0,12000.0d0, 6.6d0,                  
     &        1.e20, 7.0d0/                                                     
      data tab87/                                                               
     &     4000.0d0, 3.0d0 ,  6000.0d0, 4.0d0, 8000.0d0, 5.0d0,                 
     &    10000.0d0, 6.0d0 ,     1.e20, 7.0d0/                                  
      data tab90/                                                               
     &     2030.0d0, 2.75d0,  4060.0d0, 3.0d0, 6090.0d0, 4.0d0,                 
     &     8120.0d0, 5.0d0 , 10150.0d0, 6.0d0,    1.e20, 7.0d0/                 
      data tab95/                                                               
     &     2000.0d0, 2.5d0 ,  4000.0d0, 3.0d0, 6000.0d0, 4.0d0,                 
     &     8000.0d0, 5.0d0 , 10000.0d0, 6.0d0,    1.e20, 7.0d0/                 
      data tab01/                                                               
     &     2000.0d0, 2.5d0 ,  3000.0d0, 2.8d0, 4000.0d0, 3.0d0,                 
     &     5000.0d0, 3.2d0 ,  6000.0d0, 4.0d0, 7000.0d0, 4.1d0,                 
     &     9000.0d0, 4.8d0 , 11000.0d0, 5.7d0,13000.0d0, 6.55d0,                
     &        1.e20, 7.0d0/                                                     
      data tab03/                                                               
     &     2400.0d0, 2.5d0 ,  4800.0d0, 3.0d0, 7200.0d0, 4.0d0,                 
     &     9600.0d0, 5.0d0 , 12000.0d0, 6.0d0,    1.e20, 7.0d0/                 
      data tab09/                                                               
     &     2400.0d0,  .0d0 ,  4800.0d0, 3.0d0, 7200.0d0, 4.0d0,                 
     &     9600.0d0, 5.0d0 , 12000.0d0, 6.0d0,    1.e20, 7.0d0/                 
c SC Code 12-6-515: the lowest bracket is free after 2006.
c SC1040 tax tables and rate schedules. The SC1041 line 8
c schedules give the individual brackets too (2017-21, p. 6).
      dimension scsub(2009:2019)
      data scsub /466d0,466d0,470d0,476d0,485d0,490d0,495d0,
     &            496d0,499d0,505d0,515d0/
      data tab0721/
     7   2630.d0,0.d0,  5260.d0,3.d0, 7890.d0,4.d0,
     &  10520.d0,5.d0, 13150.d0,6.d0,   1.d20,7.d0,
     8   2670.d0,0.d0,  5340.d0,3.d0, 8010.d0,4.d0,
     &  10680.d0,5.d0, 13350.d0,6.d0,   1.d20,7.d0,
     9   2740.d0,0.d0,  5480.d0,3.d0, 8220.d0,4.d0,
     &  10960.d0,5.d0, 13700.d0,6.d0,   1.d20,7.d0,
     &   2740.d0,0.d0,  5480.d0,3.d0, 8220.d0,4.d0,
     &  10960.d0,5.d0, 13700.d0,6.d0,   1.d20,7.d0,
     1   2760.d0,0.d0,  5520.d0,3.d0, 8280.d0,4.d0,
     &  11040.d0,5.d0, 13800.d0,6.d0,   1.d20,7.d0,
     2   2800.d0,0.d0,  5600.d0,3.d0, 8400.d0,4.d0,
     &  11200.d0,5.d0, 14000.d0,6.d0,   1.d20,7.d0,
     3   2850.d0,0.d0,  5700.d0,3.d0, 8550.d0,4.d0,
     &  11400.d0,5.d0, 14250.d0,6.d0,   1.d20,7.d0,
     4   2880.d0,0.d0,  5760.d0,3.d0, 8640.d0,4.d0,
     &  11520.d0,5.d0, 14400.d0,6.d0,   1.d20,7.d0,
     5   2910.d0,0.d0,  5820.d0,3.d0, 8730.d0,4.d0,
     &  11640.d0,5.d0, 14550.d0,6.d0,   1.d20,7.d0,
     6   2920.d0,0.d0,  5840.d0,3.d0, 8760.d0,4.d0,
     &  11680.d0,5.d0, 14600.d0,6.d0,   1.d20,7.d0,
     7   2930.d0,0.d0,  5870.d0,3.d0, 8800.d0,4.d0,
     &  11740.d0,5.d0, 14670.d0,6.d0,   1.d20,7.d0,
     8   2970.d0,0.d0,  5940.d0,3.d0, 8910.d0,4.d0,
     &  11880.d0,5.d0, 14860.d0,6.d0,   1.d20,7.d0,
     9   3030.d0,0.d0,  6060.d0,3.d0, 9090.d0,4.d0,
     &  12120.d0,5.d0, 15160.d0,6.d0,   1.d20,7.d0,
     &   3070.d0,0.d0,  6150.d0,3.d0, 9230.d0,4.d0,
     &  12310.d0,5.d0, 15400.d0,6.d0,   1.d20,7.d0,
     1   3110.d0,0.d0,  6220.d0,3.d0, 9330.d0,4.d0,
     &  12440.d0,5.d0, 15560.d0,6.d0,   1.d20,7.d0/
      data tab22/
     2 3199d0,0d0,0d0, 16039d0,3d0, 96.0d0, 1d20,6.5d0,658d0,
     3 3330d0,0d0,0d0, 16680d0,3d0, 99.9d0, 1d20,6.4d0,667d0,
     4 3460d0,0d0,0d0, 17330d0,3d0,104.0d0, 1d20,6.2d0,678d0,
     5 3560d0,0d0,0d0, 17830d0,3d0,106.8d0, 1d20,6.0d0,641.7d0/ 
      data pnsion/
     & 6*0.0d0, 2*1200.0d0, 2100.0d0, 39*3000.0d0,las*3000.d0/                   
      data pns65 /32*10000.0d0,las*10000.d0/                                                 
      data char/6*.3d0,.2d0,.1d0/                                               
      data aif/7*1.0d0,1.009d0,6*1.0d0,5*1.111d0,1.125d0,1.14d0,                
     &         3*1.155d0/                                                       
      data gas/3*78.0d0,91.0d0,101.0d0/                                         
      data exs/2400.0d0,2550.0d0/                                               
      data exj/3550.0d0,3700.0d0/                                               
c                                                                               
c brackets, deductions and exemptions are indexed.                              
c                                                                               
      mst = int(d(2))                                                        
      sep = 1
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     & phas92=100000.*aif92(law)/sep                                            
      if(law.ge.2013.and.law.le.2017)                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c AGI                                                                           
      if(law.le.1984) then                                                      
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
        iexyr=int(d(101))
        if(int(extnd(49)).eq.14) iexyr=law
        agi=c(2)+divexc(d,c,iexyr)+max(0.0d0,d(82)-
     &    c(78))
        call sccg(cg,d)        
        agi=agi-max(0.0d0,c(6))+max(0.0d0,cg)                              
        if(law.ge.1980)agi=agi-twn(d(38)*1.4,0.0d0,1000.0d0)                 
        if(law.eq.1982) then                                                    
          agi=agi+irales(d,c,1980)+keoles(d,c,1980)             
        endif                                                                   
        if(law.ge.1982)agi=agi-twn(d(12)+d(14),0.0d0,200.*d(7))        
      else if(law.ge.1985) then                                                 
        agi=c(29)                                                          
        agi=agi-xjobs(d,law)
      endif

c 2009 and 2020 unemployment compensation is taxed in full                      
      if(law.eq.2009.or.law.eq.2020) agi = agi - c(78) + d(82)          
      call stategifts(d,cash,asset)
      if(c(26).le.0.d0.and.cash.gt.0.d0) then                          
         if(law.eq.2020) agi = agi + min(300.d0/sep,cash)                   
         if(law.eq.2021) agi = agi + min(300.d0*d(7),cash)               
      endif            
      if(law.ge.1979)agi=agi-disab(d,c,law)         
c A dependent is one filer for both the retirement and standard
c deductions. Keep d(7) unchanged for exemptions and credits.
      filers=max(1d0,d(7))
c Act 171 of 1991, Part II sec. 3(A,D,F). Assume taxpayers
c age 65+ deferred the deduction when an election was required.
c https://www.scstatehouse.gov/sess109_1991-1992/bills/3650p10.htm
c https://www.dor.sc.gov/sites/dor/files/forms/Sc1040Instr_2020.pdf
      retded = 0.                                                               
c Sections 12-6-1170(A),(B). Limit each owner's income before
c reducing that person's age deduction, as in sctax22.
      if(law.ge.1983) then
c Option 49 can leave a pension out of income.
         pension=d(20)+d(72)
         i49=int(extnd(49))
         if(i49.eq.20.or.i49.eq.72) pension=pension-d(i49)
         call penalloc(d,pension,55,pent,pens)
         capt=pnsion(law)
         caps=pnsion(law)
         if(law.ge.1993) then
            if(d(205).ge.65) capt=pns65(law)
            if(d(206).ge.65) caps=pns65(law)
         endif
         pendt=twn(pent,0d0,capt)
         pends=twn(pens,0d0,caps)
c Age 65 and older: Act 155 of 1997, Part II sec. 2 gave $11,500
c from 1997, and Act 100 of 1999, Part II sec. 28 $15,000 from 1999.
         if(law.ge.1997) then
            agemax=merge(11500d0,15000d0,law.le.1998)
            if(d(205).ge.65) pendt=max(pendt,agemax)
            if(mst.eq.2.and.d(206).ge.65) pends=max(pends,agemax)
         endif
         retded=pendt+pends
      endif
      agi = agi - retded
c Social Security amount if taxed by Federal                                    
      if(law.ge.1984) agi=agi-c(79)

c QBI must be added back 2022+
      if(law.ge.2021) agi=agi+c(181)
      
c The 2022 rebate replays 2021 law. Subtract only a refund that
c is in federal income. Option 49 can leave it out.
      if(int(extnd(49)).ne.22) agi=agi-d(22)

      statax=0d0
      if(law.le.1983.and.d(9).gt.0) then
c Test whole cents without TAXSIM's $.001 dividend. From 1982 the
c exclusion above can already have taken it out.
        fdiv=.001d0
        if(ispuf) fdiv=0d0
        if(law.ge.1982.and.d(12)+d(14).le.200d0*d(7)) fdiv=0d0
        cents=wcent(agi-fdiv,d)
        if(d(8).gt.0) then
          if(cents.le.4000) return
        else
          if(cents.le.2800) return
        endif                                                                   
      endif 
 
      if(law.le.1984) then                                                      
        ag=max(0.0d0,agi)                                                       
c SC 12-7-710. Act 69 of 1981 doubled the cap from 1982.
c Act 463 secs. 2-3 double it for joint returns and index
c dollar amounts only. Indexing first applied in 1984.
c https://www.scstatehouse.gov/billsearch?billnumbers=284&session=104
c https://www.scstatehouse.gov/sess104_1981-1982/bills/695.htm
c https://www.scstatehouse.gov/sess105_1983-1984/bills/414.htm
c https://www.scstatehouse.gov/sess105_1983-1984/bills/3267q.htm
        stdcap=merge(1000d0,500d0,law.ge.1982)
        stded=min(.1d0*ag,dnint(stdcap*filers*aif(law)))
        xitded=max(0.d0,c(30)-c(34)-c(20))              
        jlaw=1980                                                               
        call nlaw(d,jlaw)                                                    
        fedtax=c(1)                                                        
        call nlaw(d,law)                                                     
c Law79 omits all gifts from c(30) for 1982-86 nonitemizers.
c Include current gifts in the state comparison before its cap.
        contr=d(58)+d(59)
        if(in(int(d(101)),1982,1986).and.c(26).eq.0d0) then
           xitded=xitded+contr
        else
           xitded=xitded-d(60)
        endif
        xitded=max(0.d0,xitded+twn(fedtax,0.0d0,500.*d(7)))
c assume 10,000 miles driven per taxpayer                                       
        if(law.le.1981) xitded=xitded + (gas(law)*d(7))                      
        ed=d(47)+d(48)+d(49)                                           
        if(law.le.1982)xitded=xitded+max(0.0d0,ed-ag*.05)                       
        if(law.ge.1983)xitded=xitded+max(0.0d0,ed-ag*.03)                       
        clim=char(law)*ag                                                       
        if(contr.gt.clim)xitded=max(0.d0,xitded-(contr-clim))                   
        chcr=min(d(64),((min(d(8),3.0d0)*1200.)+1200.))                   
        chcr=max(chcr-max(0.0d0,.5*(agi-18000.)),0.0d0)                         
        xitded=xitded+chcr                                                      
        deduc=max(stded,xitded)                                                 
c Exemptions                                                                    
        exemp =  c(68)*aif(law)*800.                                       
        if(mst.eq.4.or.mst.eq.7)exemp=exemp+aif(law)*800.                       
        if(mst.eq.5.and.d(8).gt.0)exemp=exemp+aif(law)*800.                  
        taxinc = max(0.0d0,agi - deduc - exemp)
        call look(tab,taxinc,6,n,statax,aif(law),0.0d0,rt,d)                 
        foodcr=0.                                                               
        if(law.eq.1984)foodcr=(d(8)+d(7))*12.5                            
        statax=statax-foodcr                                                    
        credit = foodcr                                                         
      else if(law.ge.1985) then                                                 
c Keep the earlier itemization and phaseout rules through 1994.
        if(law.lt.1995.and.c(26).gt.0d0) then
          tx=d(50)
          if(law.ge.1991) then
c c(34) is the federal year's reduction, zero below its limit. With
c option 79 that limit isn't the state year's.
            if((sep.eq.2.or.c(2).gt.phas92).and.c(30).gt.0)
     &        tx=d(50)-c(34)*d(50)/c(30)
c Separate itemizers have no standard deduction on the worksheet.
            fsded=c(177)
            if(sep.eq.2) fsded=0d0
            tx=min(tx,max(0d0,c(24)-fsded))
c From 2018 Schedule A line 5e caps the tax. Property goes first.
            if(sep.eq.2.and.int(d(101)).ge.2018) then
               prop=d(51)+d(54)
               if(int(extnd(49)).eq.51) prop=prop-d(51)
               if(int(extnd(49)).eq.54) prop=prop-d(54)
               tx=min(tx,max(0d0,c(215)-prop))
            endif
          endif
c Option 49 kept this tax out of the federal deduction.
          if(int(extnd(49)).eq.50) tx=0d0
        endif
c For 2003, this adjustment is necessary due to                                 
c a federal law change not adopted by South Carolina                            
        add = 0.                                                                
        if(law.eq.2003.and.c(26).lt.1..and.(mst.eq.2.or.sep.eq.2))         
     &    then                                                                  
          add =  min(c(3),max(c(2)-c(83),0d0))                   
          add =  max(0.0d0,add-7950)/sep                                        
        endif
c       if(law.ge.2008.and.d(51).gt.0)add = min(500*d(7),d(51))        
c SC Phase-out Adjustment                                                       
        adjust = 0.d0                                                           
c The exemption is the federal year's, as in c(83). A federal year
c without a phaseout has nothing to give back. South Carolina
c refused the federal phaseouts from 2013 (Act 10 of 2013). The
c code of 1987-90 adopted federal law from before they began.
        ify=int(d(101))
        if((in(law,1987,1990).or.in(law,2013,2017)).and.
     &     in(ify,1991,2017).and.c(26).gt.0.d0) then
c The state's SC1040 worksheets of 2014, 2016 and 2017 include
c separate filers here. With option 14 at 1, leave federal
c personal exemptions out of worksheet line 4.
           xl4 = c(30)
           if(extnd(14).ne.1d0) xl4=xl4+c(68)*exem(ify)
           xl7 = c(24)+c(83)
           adjust =  max(0.0d0,xl4 - xl7)
c Section 12-6-50(17) also applies without Schedule A. It names
c joint returns, surviving spouses, heads and the unmarried, but
c not separate filers. The limits are those of the state year.
        elseif(in(law,2013,2017).and.in(ify,1991,2017)
     &         .and.sep.eq.1.and.extnd(14).ne.1d0
     &         .and.c(39).gt.0d0) then
           xl4=phase1(law)
           if(mst.eq.4.or.mst.eq.7) xl4=phaseh(law)
           if(mst.eq.2.or.mstsurv(mst).eq.5) xl4=phasej(law)
c By default the phaseout is smooth: give back what it took.
           if(int(extnd(88)).le.0.or.overcent(cleanfagi(d,c),xl4)) then
c Option 85 can remove exemptions before the federal phaseout.
              adjust=c(39)
              if(extnd(85).gt.0d0)
     &           adjust=max(0d0,adjust-d(7)*exem(ify))
           endif
        endif
c From 2018 SC1040 line w allows one exemption per dependent.
        exemp = 0.d0            
c Section 12-6-1160 phases in a second exemption for each
c child under six. Option 79 selects the state year's amount.
c From 2005 a filer whom someone else can claim has no dependents
c (IRC 152(b)(1)).
        if(.not.(d(105).gt.0d0.and.ify.ge.2005)) then
           if(in(law,1994,2017))
     &        exemp=depage5(d)*exem(law)*min(1d0,.25d0*(law-1993))
           if(law.ge.2018)
     &        exemp=xmp(law)*(d(8)+depage5(d))
        endif
        taxinc=max(0.0d0,agi+tx-dedgan+add-exemp-adjust)
c Keep the federal trial smooth below the itemization floor.
        roundsc=dedgan.gt.0d0.or.(law.lt.1995.and.d(70).gt.0d0
     &          .and.int(extnd(49)).ne.70)
        if(c(26).eq.0d0.and.adjust.gt.0d0) roundsc=.true.
        if(law.ge.1995.and.c(26).gt.0d0) roundsc=tx.gt.0d0
c Separate itemizers round to dollars with option 88. Rounding to
c cents by default would spoil the marginal rate.
        if(in(law,1991,1994).and.c(26).gt.0d0.and.sep.eq.2.and.
     &     tx.gt.0d0.and.int(extnd(88)).gt.0) roundsc=.true.
        if(in(law,1991,1994).and.c(26).gt.0d0.and.tx.le.0d0)
     &     roundsc=.false.
c Round when state tax is added back or left out of deductions.
c Otherwise a dollar step can cycle with the federal deduction.
        if(law.ge.1987.and.int(extnd(88)).gt.0.and.(c(26).eq.0d0
     &     .or.tx.gt.0d0.or.int(extnd(49)).eq.50)) roundsc=.true.
c Use the corrected schedules in cents, or whole dollars on
c the form. Round straight from income without the dividend.
        scform=.false.
        sclose=.false.
        scgap=0d0
        if(in(law,2009,2019).and.law.ne.2014) then
           scform=int(extnd(88)).gt.0
c Keep the losing Schedule A trial smooth below the standard
c deduction. Otherwise a table step can cycle with that deduction.
c With option 49 at 50 no state tax is deducted, so nothing cycles.
           if(c(26).gt.0d0.and.tx.eq.0d0.and.c(24).lt.c(177)
     &        .and.int(extnd(49)).ne.50
     &        .and.int(extnd(51)).ne.2) then
              sclose=scform
              scform=.false.
           endif
           if(scform) roundsc=.true.
        endif
c By default keep parts of a cent, with either deduction: with the
c step of one cent, rounding would spoil the marginal rates. So would
c leaving out the dividend only with a gain or itemized deductions.
        nodiv=.not.sclose
        own=scown(d,c,law)
        if(nodiv) then
           taxinc=max(0d0,taxinc-own)
           if(roundsc.and.int(extnd(88)).gt.0) taxinc=wdollar(taxinc,d)
        endif
        if(law.eq.1985.or.law.eq.1986) then                                     
          if(mst.eq.1) then                                                     
           taxinc = max(0.0d0,taxinc - exs(law))                                
           call look(tab85s,taxinc,11,n,statax,1.0d0,0.0d0,rt,d)             
          else                                                                  
           taxinc = max(0.0d0,taxinc - exj(law)/sep)                            
           call look(tab85j,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)              
          endif                                                                 
        else if(law.ge.1987.and.law.le.1989) then                               
           call look(tab87,taxinc,5,n,statax,aif(law),0.0d0,rt,d)            
        else if(law.eq.1990) then                                               
           call look(tab90,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)               
        else if(law.ge.1991.and.law.le.2000) then                               
           call look(tab95,taxinc,6,n,statax,aif(law),0.0d0,rt,d)            
        else if(law.eq.2001) then                                               
           call look(tab01,taxinc,10,n,statax,1.0d0,0.0d0,rt,d)              
        else if(law.ge.2002.and.law.le.2006) then
           call look(tab03,taxinc,6,n,statax,aif02(law),0.0d0,rt,d)          
        else if(law.ge.2007.and.law.le.2021) then
c SC1040 line 6 uses the midpoint of each table row below
c $100,000 and the printed subtraction at $100,000 or more.
           amount=taxinc
           if(scform.and.taxinc.lt.100000d0) then
              width=50d0
              if(taxinc.ge.7000d0) width=100d0
              amount=(aint(taxinc/width)+.5d0)*width
           endif
           call look(tab0721(1,1,law),amount,6,n,statax,
     &               1.d0,0.d0,rt,d)
           if(scform) then
c Report the bracket of the income itself, not of the midpoint.
              call look(tab0721(1,1,law),taxinc,6,n,smooth,
     &                  1.d0,0.d0,rt,d)
              if(taxinc.ge.100000d0)
     &           statax=.07d0*taxinc-scsub(law)
              statax=wdollar(statax,d)
           elseif(sclose) then
c The other trial has the printed tax. scgap is what it would add
c to this one: tcalc.for counts it when it compares the two.
              whole=wdollar(max(0d0,taxinc-own),d)
              if(whole.lt.100000d0) then
                 width=50d0
                 if(whole.ge.7000d0) width=100d0
                 amount=(aint(whole/width)+.5d0)*width
                 call look(tab0721(1,1,law),amount,6,n,printed,
     &                     1.d0,0.d0,unused,d)
              else
                 printed=.07d0*whole-scsub(law)
              endif
              scgap=wdollar(printed,d)-statax
           endif
        else if(law.ge.2022) then                                               
           call sclook(tab22(1,1,law),taxinc,d,statax,rt)
        endif        
c Nudge only half-cent ties to avoid changing the federal trial.
        if(nodiv) then
           half=(aint(statax*100d0)+.5d0)/100d0
           if(abs(statax-half).le.rndup(statax)-statax)
     &      statax=rndup(statax)
        endif
        taxbc=statax

c CREDITS !!!                                                                   

c Child and dependent care Credit                                               
        chcr = 0.                                                               
        nccp = min(2,nfedcare(d))
c SC Code 12-6-3380. Keep the state caps even in 2021.
        expense=max(0d0,c(204))
        if(sep.eq.1) then               
          if (law.le.1986) then                                                 
            chcr = .07*min(2000.d0*nccp,expense)                               
          else if(law.ge.1987.and.law.le.2001) then                             
            chcr = .07*min(2400.d0*nccp,expense)                               
          else if(law.eq.2002) then                                             
            chcr = min(168.d0*nccp,.07*min(3000.d0*nccp,expense))              
          else if(law.ge.2003) then                                             
            chcr = min(210.d0*nccp,.07*min(3000.d0*nccp,expense))              
            endif                                                                 
          endif

c Elderly Credit                                                                
        eldcr = 0.                                                              
        if(law.le.1994) eldcr = min(.2*d(32),300.0d0)                        
c Energy Credit                                                                 
        ecred = 0.                                                              
        if(law.le.1986) ecred = d(38)*1.4                                    
c Two wage earner Credit (married couple)                                       
        twocrd = 0.                                                             
        if(law.ge.1987.and.mst.eq.2) then
           husb = d(85)
           wife = d(86)                                       
           bush = d(211)+d(212)+d(17)-d(216)                                    
           busw = d(214)+d(215)+d(216)
           bust = bush+busw
           secah=.5d0*c(209)
           secaw=.5d0*c(210)
           earnh=d(85)+bush-secah
           earnw=d(86)+busw-secaw
           earnls = min(earnh,earnw)
           twocrd = .007*twn(earnls,0.0d0,earmax(law))                            
        endif
c 2018+ new SC EITC non-refundable                                              
        earncr = 0.d0                                                           
        if(law.ge.2018) earncr = eicr(law)*c(59)                           
c Total non-refundable credits                             
c Credits that use up the tax use up the printed tax's surplus too.
        scfull=earncr+chcr+ecred+twocrd+eldcr
        if(scgap.ne.0d0) scgap=max(0d0,statax+scgap-scfull)
     &     -max(0d0,statax-scfull)
        earncr=min(statax,earncr)
        statax=statax-earncr
        chcr=min(statax,chcr)
        statax=statax-chcr                     
        credit = min(statax,ecred+twocrd+eldcr)                         
        statax = max(0.0d0,statax-credit)
      endif                              
      credit=credit+earncr+chcr                                       
c SC Act 228 sec. 6. Each return with tax after credits qualifies,
c including a dependent's return. DOR raised the cap to $800.
      rebate=rebatef(min(800d0,max(0d0,statax)),law,2021,2022)
      statax=statax-rebate
      return                             
      end                                                                       

      subroutine sctax22(d,c,statax,law,tx,dedgan,stdobbb)
c 2024 xyz from ~https://dor.sc.gov/forms-site/Forms/SC1040ES_2024.pdf~
c xmp and earmax need updating for 2024
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      dimension tab22(3,3,2022:last)
      dimension eicr(2022:last),earmax(2022:last),                   
     & xmp(2022:last)                                                         
      double precision irales,keoles                                            
      logical roundsc
      common/scgapc/scgap
      integer sep                               
      namelist/sc41/agi,pension,pent,pens,pendedt,pendeds,
     & pended,stdobbb,add,subtr,dedgan,exemp,age65x,ssben,
     & taxinc,tx,twocrd
c Worksheet for South Carolina Dependent Exemption                                
      data xmp/
     2 4430.d0,4610d0,4790d0,las*4930d0/

c Worksheet for Two Wage Earner Credit
      data earmax/
     2 46667.d0,2*50000d0,las*50000d0/              

c SC TC-60 for 2022 uses 104.17%, then 125% from 2023.
      data eicr/1.0417d0,2*1.25d0,las*1.25d0/

      data tab22/
     2 3199d0,0d0,0d0, 16039d0,3d0, 96.0d0, 1d20,6.5d0,658d0,
     3 3330d0,0d0,0d0, 16680d0,3d0, 99.9d0, 1d20,6.4d0,667d0,
     4 3460d0,0d0,0d0, 17330d0,3d0,104.0d0, 1d20,6.2d0, 659d0,
     5 3560d0,0d0,0d0, 17830d0,3d0,106.8d0, 1d20,6.0d0,641.7d0/ 

      dimension child6a(2022:last)
      data child6a/ 4430,4610,4790,4930/
c brackets, deductions and exemptions are indexed.                              

      mst = int(d(2))                                                        
      sep = 1
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     
      phas92=100000.d0/sep                                                      

c AGI is not used in state tax calculation                                                                          
c      agi=c(29)+c(181)                                                          
c      agi=agi-xjobs(d,law)
c      agi=agi-disab(d,c,law)         
       agi=c(2)+c(181)

c retirement exclusion 

c Option 49 can leave a pension out of income.
      pension=d(20)+d(72)
      i49=int(extnd(49))
      if(i49.eq.20.or.i49.eq.72) pension=pension-d(i49)
      call penalloc(d,pension,55,pent,pens)
      if(d(205).ge.65) then 
         pendedt=twn(pent,0d0,10000d0)
      else
         pendedt=twn(pent,0d0,3000d0)
      endif
      if(d(206).ge.65) then 
         pendeds=twn(pens,0d0,10000d0)
      elseif(d(206).gt.0) then 
         pendeds=twn(pens,0d0,3000d0)
      else
         pendeds=0
      endif
      pended = pendedt+pendeds                                                               

c Age 65 and older Exemption since 1997 (other than military income only)       
c 12-6-1170(B): each person 65+ gets $15,000 less the retirement
c deduction that person claims under (A), not the couple's total
      age65x=0
      if(d(205).ge.65) age65x=max(0d0,15000d0-pendedt)
      if(d(206).ge.65) age65x=age65x+max(0d0,15000d0-pendeds)
 
      statax=0d0
      if(law.le.1983.and.d(9).gt.0) then                                     
        if(d(8).gt.0) then                                                   
          if(agi.le.4000) return                                                
        else                                                                    
          if(agi.le.2800) return                                                
        endif                                                                   
      endif 
 
c IRC 152(b)(1) uses the federal year even with option 79.
      exemp=0d0
      child6x=0d0
      if(.not.(d(105).gt.0d0.and.int(d(101)).ge.2005)) then
         child6x=child6a(law)*ndeplt(6,d)
         exemp=xmp(law)*d(8)
      endif

c QBI,addsen,stded does not conform to OBBB.
      add=tx+c(181)+c(221)+stdobbb

c CapGain,SocSec,Pension,PE
      ssben=c(79)
c SC1040 line f, SC Code 12-6-1120(2): subtract a state income tax
c refund in federal income. Option 49 can leave it out of c(29).
      refund=d(22)
      if(int(extnd(49)).eq.22) refund=0d0
      subtr=dedgan+exemp+child6x+age65x+pended+ssben+refund
      taxinc=max(0.0d0,c(29)+add-subtr)
c Whole dollars on the form (SC1040 booklet, "Rounding"). By default
c keep parts of a cent, as through 2021: rounding would spoil the
c marginal rates. With option 88 only a Schedule A trial below the
c standard deduction stays smooth. A step there can cycle with the
c deduction for the state tax. 2025 has its own floor (stdobbb).
c scgap is what whole dollars would add to that trial: tcalc.for
c counts it when it compares the two.
      scgap=0d0
      roundsc=int(extnd(88)).le.0.or.c(26).eq.0d0.or.tx.gt.0d0.or.
     &        c(24).ge.c(177).or.i49.eq.50.or.
     &        int(extnd(51)).eq.2.or.
     &        (law.eq.2025.and.int(d(101)).ge.2025.and.
     &         sep.eq.1.and.wcent(c(24),d).lt.c(177))
      if(roundsc) then
         taxinc=max(0d0,taxinc-scown(d,c,law))
         if(int(extnd(88)).gt.0) taxinc=wdollar(taxinc,d)
      endif
      call sclook(tab22(1,1,law),taxinc,d,statax,rt)
      if(.not.roundsc) then
         whole=wdollar(max(0d0,taxinc-scown(d,c,law)),d)
         call sclook(tab22(1,1,law),whole,d,printed,unused)
         scgap=printed-statax
      endif
c Nudge only half-cent ties to avoid changing the federal trial.
      if(roundsc) then
         half=(aint(statax*100d0)+.5d0)/100d0
         if(abs(statax-half).le.rndup(statax)-statax)
     &      statax=rndup(statax)
      endif
      taxbc=statax

c Credits

c Child and dependent care Credit                                               
      chcr = 0.                                                               
      nccp = min(2,numlt(13,d))
c SC1040 line 11 starts with Form 2441 line 6.
      expense=max(0d0,c(204))
      if(sep.eq.1) then               
         chcr = min(210.d0*nccp,.07*min(3000.d0*nccp,expense))              
      endif

c Two wage earner Credit (married couple)                                       
      twocrd = 0.                                                             
      if(mst.eq.2) then
         husb = d(85)
         wife = d(86)                                       
         bush = d(211)+d(212)+d(17)-d(216)                                    
         busw = d(214)+d(215)+d(216)
         bust = bush+busw
         secah=.5d0*c(209)
         secaw=.5d0*c(210)
         earnh=d(85)+bush-secah
         earnw=d(86)+busw-secaw
         earnls = min(earnh,earnw)
         twocrd = .007*twn(earnls,0.0d0,earmax(law))                            
      endif
c 2018+ new SC EITC non-refundable                                              
      earncr = eicr(law)*c(59)                           

c Total non-refundable credits                             
      scfull=earncr+chcr+twocrd
      if(scgap.ne.0d0) scgap=max(0d0,statax+scgap-scfull)
     &     -max(0d0,statax-scfull)
      earncr=min(statax,earncr)
      chcr=min(statax,chcr)

c SC1040 lines 11-15. Report the nonrefundable credits used
c against line 10 tax, including TC-60 via SC1040TC (code 060).
      credit=min(taxbc,chcr+twocrd+earncr)
      statax=statax-credit
c priorrebate applies the 2021 refund after the 2022 SALT passes.
      rebate=0d0
      if(int(extnd(30)).eq.141) write(0,sc41)
      return                             
      end                                                                       

c Schedule from 2022: whole cents choose the bracket, because the
c printed brackets don't meet exactly. The tax itself keeps parts of
c a cent. Under the first taxed dollar the formula falls below zero.
      subroutine sclook(tab,taxinc,d,statax,rt)
      implicit double precision (A-H,O-Z)
      dimension tab(3,3),d(255)
      cents=wcent(taxinc,d)
      ii=1
      do while(ii.lt.3.and.cents.ge.tab(1,ii))
         ii=ii+1
      enddo
      rt=tab(2,ii)/100d0
      statax=max(0d0,taxinc*rt-tab(3,ii))
      end

c     no carryovers are allowed; I didn't include the carryover here
c      because people who had filed sc returns the previous year
c      would not have a carryover this year
      subroutine sccg(cg,d)
      implicit double precision (A-H,O-Z)
      dimension d(255)
      double precision lterm
      lterm=.5*d(70)
      cg=lterm+d(68)
      return
      end
