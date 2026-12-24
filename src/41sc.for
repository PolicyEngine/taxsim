
      subroutine sctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then 
         call sctax77(d,c,statax,law)
      else
         call sctax22(d,c,statax,law)
      endif
      return
      end
      subroutine sctax77(d,c,statax,law)  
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
      dimension aif02(2002:2022)                
      dimension d(255),c(255)
      dimension aif(1977:2000),aif92(1991:2012),aif13(2013:2017)         
      dimension tab(2,6),tab85s(2,11),tab85j(2,7)                               
      dimension tab87(2,5),exs(1985:1986),exj(1985:1986)                        
      dimension gas(1977:1981),tab95(2,6),tab01(2,10)                       
     &,tab03(2,6),tab09(2,6),tab0921(2,6,2009:2021),
     & tab22(3,3,2022:2025)
      dimension tab90(2,6),eicr(2018:last),earmax(1987:last),                   
     & xmp(2018:last), child6(2003:2022)                                                           
      dimension pnsion(1977:last),pns65(1993:last),char(1977:1984)              
      double precision irales,keoles                                            
      integer sep                               
c Worksheet for South Carolina Dependent Exemption                                
      data xmp /4110.d0,4190.d0,4260.d0,4300.d0,4430.d0,
     3 4610d0,4790d0,las*4930d0/
      data child6/
     &                         3400.d0,3400.d0,
     & 3400.d0,3400.d0,3400.d0,3500.d0,3650.d0,
     1 3650.d0,3700.d0,3700.d0,3900.d0,3950.d0,
     & 4000.d0,4050.d0,4050.d0,4110.d0,4190.d0,
     2 4260.d0,4300.d0,las*4430.d0/
     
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
      data tab0921/
     9   2760.d0,0.d0,  5520.d0,3.d0, 8280.d0,4.d0,
     &  11040.d0,5.d0, 13800.d0,6.d0,   1.d20,7.d0,
     &   2800.d0,0.d0,  5600.d0,3.d0, 8400.d0,4.d0,
     &  11200.d0,5.d0, 14000.d0,6.d0,   1.d20,7.d0,
     1   2850.d0,0.d0,  5700.d0,3.d0, 8550.d0,4.d0,
     &  11400.d0,5.d0, 14250.d0,6.d0,   1.d20,7.d0,
     2   2880.d0,0.d0,  5760.d0,3.d0, 8640.d0,4.d0,
     &  11520.d0,5.d0, 14400.d0,6.d0,   1.d20,7.d0,
     3   2880.d0,0.d0,  5760.d0,3.d0, 8640.d0,4.d0,
     &  11520.d0,5.d0, 14400.d0,6.d0,   1.d20,7.d0,
     4   2880.d0,0.d0,  5760.d0,3.d0, 8640.d0,4.d0,
     &  11520.d0,5.d0, 14400.d0,6.d0,   1.d20,7.d0,
     5   2920.d0,0.d0,  5840.d0,3.d0, 8760.d0,4.d0,
     &  11680.d0,5.d0, 14600.d0,6.d0,   1.d20,7.d0,
     6   2930.d0,0.d0,  5860.d0,3.d0, 8790.d0,4.d0,
     &  11720.d0,5.d0, 14650.d0,6.d0,   1.d20,7.d0,
     7   2970.d0,0.d0,  5940.d0,3.d0, 8910.d0,4.d0,
     &  11880.d0,5.d0, 14860.d0,6.d0,   1.d20,7.d0,
     8   3070.d0,0.d0,  6150.d0,3.d0, 9230.d0,4.d0,
     &  12310.d0,5.d0, 15400.d0,6.d0,   1.d20,7.d0,
     9   3070.d0,0.d0,  6150.d0,3.d0, 9230.d0,4.d0,
     &  12310.d0,5.d0, 15400.d0,6.d0,   1.d20,7.d0,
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
        agi=c(2)+divexc(d,c,law)+max(0.0d0,d(82)-               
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
      if(law.ge.1983.and.law.le.1992)                                           
     &   retded = twn(d(20)+d(72),0d0,pnsion(law)*filers)
      if(law.ge.1993) then                                                      
         if(int(d(9)).eq.0)  then
            retded = twn(d(20)+d(72),0d0,pnsion(law)*filers)
         else if(d(9).gt.0.) then                                            
            retded = twn(d(20)+d(72),0d0,pns65(law)*filers)
            if(d(9).lt.2.and.d(9).gt.0.and.mst.eq.2)                       
     &        retded = twn(d(20)+d(72),0.0d0,pns65(law)+pnsion(law))        
         endif                                                                  
      endif        
c Age 65 and older deduction since 1997 (other than military income only)       
      if(d(9).gt.0) then                                                     
         if (law.ge.1999) then                                                  
           retmax = 15000.d0*d(9)                                            
           retd2 = retmax - retded                                              
           retded = retd2 + retded                                              
         endif                                                                  
      endif     
c 12-6-1170(A),(B): per person as in sctax22 (2021)
      if(law.ge.2021) then
         call penalloc(d,d(20)+d(72),55,pent,pens)
         pendt=twn(pent,0d0,3000d0)
         if(d(205).ge.65) pendt=twn(pent,0d0,10000d0)
         pends=0d0
         if(d(206).gt.0) pends=twn(pens,0d0,3000d0)
         if(d(206).ge.65) pends=twn(pens,0d0,10000d0)
         retded=pendt+pends
         if(d(205).ge.65) retded=retded+max(0d0,15000d0-pendt)
         if(d(206).ge.65) retded=retded+max(0d0,15000d0-pends)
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
        if(d(8).gt.0) then                                                   
          if(agi.le.4000) return                                                
        else                                                                    
          if(agi.le.2800) return                                                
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
        tx = 0.                                                                 
c if you deducted state and local income taxes while itemizing                  
c on your federal return , you are required to add all or part of               
c this amount                                                                   
        if(c(26).gt.0.) then                                               
          if(law.le.2017) then                                                  
            tx = d(50)                                                       
            xtot = c(24)                                                   
            if(law.ge.1991.and.law.le.2017) then                                
              if(c(2).gt.phas92.and.c(30).gt.0)                       
     &        tx=d(50)-c(34)*d(50)/c(30)                        
              tx = min(tx,xtot-c(3))                                       
            endif                                                               
          else                                                                  
c 2018+ state tax addback if itemizing on federal return
            fsded=c(3)
            if(law.ge.2021) then
               fsded=filing(mst,12550.,25100.,18800.,12550.)
               xsded=filing(mst, 1700., 1350., 1700., 1700.)
               fsded=fsded+xsded*d(9)
            endif                        
            exc1 = max(0.0d0,c(24)-fsded)                              
            exc2 = max(0.0d0,10000.d0/sep-d(51)-d(54))                    
            exc3 = min(exc1,exc2)                                               
            tx = min(d(50),exc3)                                             
          endif
        endif                                                                   
c Net gain on assets held two or more years has been allowed subtraction        
c since 1990 : 14% in 1990, 29% in 1991-1994 and 44% since 1995                 
c Federal taxable income omits the slot restored by nlaw.
        gshort = d(68)
        glong = d(70)
c TAXSIM subtracts all of the net gain in 1985-89. Leaving out a
c short-term loss there would only enlarge that, so keep the loss.
        if(law.ge.1990.and.int(extnd(49)).eq.68) gshort = 0d0
        if(int(extnd(49)).eq.70) glong = 0d0
        dedgan = max(0d0,glong-d(88)+min(0d0,gshort))
        if(law.eq.1990) then                                                    
           dedgan = .14*dedgan                       
        elseif(in(law,1991,1992)) then                               
           dedgan = .29*dedgan               
        elseif(in(law,1993,1994)) then          
           dedgan = .29*max(0d0,glong-gshort-d(88)-d(83))
c A short-term loss alone is no net capital gain.
           if(int(extnd(49)).eq.70) dedgan = 0d0
        elseif(law.ge.1995) then                                               
           dedgan = .44*dedgan              
        endif       
c Married filers claiming standard deduction in 2003                            
c For 2003, this adjustment is necessary due to                                 
c a federal law change not adopted by South Carolina                            
        add = 0.                                                                
        if(law.eq.2003.and.c(26).lt.1..and.(mst.eq.2.or.sep.eq.2))         
     &    then                                                                  
          add =  min(c(3),max(c(2)-c(83),0d0))                   
          add =  max(0.0d0,add-7950)/sep                                        
          elseif(law.ge.2025) then 
             if(mst.eq.4) then 
                add=1125
             else
                add=750*d(7)
             endif                                                                 
        endif                                                                   
c       if(law.ge.2008.and.d(51).gt.0)add = min(500*d(7),d(51))        
c SC Phase-out Adjustment                                                       
        adjust = 0.d0                                                           
        if((law.ge.1987.and.law.le.2017).and.c(26).gt.0.d0) then           
           xl4 = c(30)+c(68)*exem(law)
           xl7 = c(24)+c(83)                                          
           adjust =  max(0.0d0,xl4 - xl7)                                       
        endif                   
c 2018+ new SC DEPENDENT EXEMPTION (line w of the SC1040) ? $4,110              
c is allowed for each eligible dependent.                                       
        exemp = 0.d0            
        child6x=0.d0
        if(in(law,2003,2022)) child6x=child6(law)
        if(law.ge.2018) exemp = xmp(law)*(d(8)+depage5(d))
        taxinc=max(0.0d0,agi+tx-dedgan+add-exemp-adjust)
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
        else if(law.ge.2002.and.law.le.2008) then                               
           call look(tab03,taxinc,6,n,statax,aif02(law),0.0d0,rt,d)          
        else if(law.ge.2009.and.law.le.2021) then                                               
           call look(tab0921(1,1,law),
     &               taxinc,6,n,statax,1.d0,0.0d0,rt,d)          
        else if(law.ge.2022) then                                               
           call tminus(tab22(1,1,law),3,taxinc,statax,rt)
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
      subroutine sctax22(d,c,statax,law)  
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

      pension=d(20)+d(72)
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
 
c if you deducted state and local income taxes while itemizing                  
c on your federal return , you are required to add all or part of               
c this amount                                                                   
c 2018+ state tax addback if itemizing on federal return
      fsded=c(3)
      fsded=filing(mst,12550.,25100.,18800.,12550.)
      xsded=filing(mst, 1700., 1350., 1700., 1700.)
      fsded=fsded+xsded*d(9)
      exc1 = max(0.0d0,c(24)-fsded)                              
      exc2 = max(0.0d0,10000.d0/sep-d(51)-d(54))                    
      exc3 = min(exc1,exc2)                                               
      tx = min(d(50),exc3)        
                                     
c Difference in standard deduction from OBBB
      if(law.ge.2025) then 
         stdobbb=filing(mst,750.,1500.,1125.,750.)
      else
         stdobbb=0
      endif
c Net gain on assets held two or more years has been allowed subtraction        
c since 1990 : 14% in 1990, 29% in 1991-1994 and 44% since 1995                 
c Federal taxable income omits the slot restored by nlaw.
      gshort = d(68)
      glong = d(70)
      if(int(extnd(49)).eq.68) gshort = 0d0
      if(int(extnd(49)).eq.70) glong = 0d0
      dedgan = max(0d0,glong-d(88)+min(0d0,gshort))
      dedgan = .44*dedgan              

c Married filers claiming standard deduction in 2003                            
c For 2003, this adjustment is necessary due to                                 
c a federal law change not adopted by South Carolina                            
c 2018+ new SC DEPENDENT EXEMPTION (line w of the SC1040) ? $4,110              
c is allowed for each eligible dependent.                                       
      exemp = 0.d0            
      child6x=child6a(law)*ndeplt(6,d)
      exemp = xmp(law)*d(8)        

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
      call tminus(tab22(1,1,law),3,taxinc,statax,rt)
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
