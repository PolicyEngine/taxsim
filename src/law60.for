
c                                                                               
c                                                                               
c    ******************************************************************         
c              1960 to 1979 Law   (1979 law is not used)                        
c    ******************************************************************         
c                                                                               
      subroutine law60(d,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      dimension d(255)                                                       
      dimension ebs(1971:1979),ebm(1971:1979),ebh(1971:1979),                   
     & ebsep(1971:1979)                                                         
      dimension eas(1971:1979),eam(1971:1979),eah(1971:1979),                   
     & easep(1971:1979)                                                         
      integer sepret, lawyr                                                     
      double precision kghlim,ira,keogh,ints,iralim,iramax                      
      double precision invest                                                   
      common /newshr/                                                           
     &tax  ,agi,zbr,divall,fullcg, capgn,capded,schede,com09,retlim,            
     1iralim,ira,kghlim,keogh,com15, dislim,adjust,drugs,hins,edical,           
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earned,psinc,com39,com40,         
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,com49,altax,             
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7com71,rate,com73,statax,fica, com76,pretax,untax,ssagi,excess,            
     8chcred,disab,amex,ssa,com85, c86,capinc,c88,c89,bp,                       
     9 c91, c92, c93, c94, c95, c96, c97, c98,almrat,regrat,                    
     &c101,c102,c103,c104,c105,c106,pira,rira,pdical,rdical,                    
     &pchar,rchar,c113,c114,pchild,rchild,peic,reic,palm,ralm,                  
     &c121,c122,c123,c124,c125,c126,c127,c128,c129,c130,                        
     &c131,c132,punemp,runemp,pold,rold,pzbr,rzbr,petax,retax,                  
     &pgen,rgen,c143,c144,c145,c146,c147,c148,c149,c150,                        
     &c151,c152,c153,taxaft,taxnoa,c156,c157,c158,c159,c160,                    
     &c161,c162,c163,c164,c165,c166,c167,c168,c169,c170,                        
     &c171,c172,c173,c174,c175,chcrbc,zbrst,comadd(26),child,
     &comadd2(51)                            
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      data ebs/6*38000.,2*40200.,41500./                                        
      data ebm/6*52000.,2*55200.,60000./                                        
      data ebh/6*38000.,2*40200.,44700./                                        
      data ebsep/8*26000.,28300./                                               
      data eas/8*13290.,13392./                                                 
      data eam/8*18060.,19678./                                                 
      data eah/8*12240.,13961./                                                 
      data easep/8*9030.,9839./                                                 
c  Marital status and sepret                                                    
      mstat = int(d(2))                                                             
      sepret=1                                                                  
      nfile=2                                                                   
      if(mstat.eq.1) then                                                       
        nfile=1                                                                 
      elseif(mstat.eq.3.or.mstat.eq.6) then                                     
        sepret=2                                                                
      elseif(mstat.eq.4.or.mstat.eq.7) then                                     
        nfile=3                                                                 
      endif                                                                     
c   Taxable income                                                              
      div = d(12)
      if(d(176)+d(177).gt.0.d0) div = d(176)+d(177)
      divexc = 50.                                                              
      if(mstat.eq.2) divexc = 2*divexc                                          
      if(lawyr.ge.1964) divexc = 2*divexc
      divall = max(0.d0,div-divexc)
      ints=d(14)                                                             
      dedint=d(56)+d(57)
      ordinary=0d0
      if(lawyr.ge.1972.and.d(57).gt.0d0) then
         portfolio=pre87income(d,divall,ints,lawyr)
         if(lawyr.ge.1976) then
            dedint=d(56)+min(d(57),10000d0/sepret+portfolio)
         else
c 1969 Act section 221. Interest above the allowance first
c uses net long-term gain (then taxed as ordinary income).
c Half of any remaining excess is deductible.
            extra=max(0d0,d(57)-25000d0/sepret-portfolio)
            ordinary=min(extra,max(0d0,d(70)+min(0d0,d(68))))
            dedint=dedint-.5d0*(extra-ordinary)
         endif
      endif
c  capgn- taxable capital gains and losses  Schedule D                          
      capded = 0.                                                               
      caprat = .6                                                               
      if(lawyr.lt.1978) caprat = .5d0                                           
      if(lawyr.eq.1978) caprat = .167d0*.6d0+.833d0*.5d0                        
      if(lawyr.ge.1978) clslim = -3000.d0/sepret                                
      if(lawyr.eq.1977) clslim = -2000.d0/sepret                                
      if(lawyr.le.1976.and.lawyr.ge.1971) clslim = -1000.d0/sepret              
      if(lawyr.le.1970) clslim = -1000.d0                                       
      fullcg=d(68)+d(70)                                                  
      capgn = fullcg                                                            
      if(fullcg.gt.0.) then                                                     
        if(d(70).gt.0.) then                                                 
          capded=caprat*d(70)                                                
          if(d(68).lt.0.)                                                    
     &       capded= max(0.0d0,fullcg*caprat)                                   
c 1972-75 section 163(d)(5) removes the gain used for interest
c from the section 1202 exclusion and alternative gains tax.
          capded=capded-.5d0*ordinary
          capgn=fullcg-capded
        endif                                                                   
      else                                                                      
        if(lawyr.le.1976) then                                                  
           capgn =max(clslim,fullcg)                                            
        else                                                                    
          if(d(70).lt.0.) capgn = 0.5*fullcg                                 
          if((d(68).lt.0).and.(d(70).lt.0.))                              
     &       capgn=.5*d(70)+d(68)                                         
          capgn = max(clslim,capgn)                                             
        endif                                                                   
      endif                                                                     
c schedule e income                                                             
      schede=d(72)+d(73)+d(74)+d(75)+d(77)+d(79)              
c  ti - total income after exclusions    
      d17 = d(17)+d(211)+d(214)+d(212)+d(215)                                       
      ti=divall+capgn+schede+d(11)+ints+d17+                            
     &(1.-caprat)*d(18)+                                                     
     &d(19)+d(20)+d(21)+d(22)+d(23)+d(24)+                     
     &d(211)+d(212)+d(213)+d(214)+d(215)+d(224)
      earned = d(11)+
     & max(0.0d0,d(17)+d(211)+d(212)+d(214)+d(215))                                     
      unearn = ti-earned                                                        
c  Adjustments to income 1960-79                                                
      bus=d(17)+d(75)+d(79)+d(21)                                   
      retlim=max(0.0d0,.15*bus)                                                 
c     kghlim=min(retlim,7500.0d0)*d(7)                                       
      kghlim=7500*d(7)                                                       
      keogh=min(d(28),kghlim)                                                
      ira=0.                                                                    
      busnet=0.                                                                 
      iramax=0.                                                                 
      iralim=0.                                                                 
      if(lawyr.ge.1975) then                                                    
        iramax=3000.d0/sepret                                                   
        busnet=max(0.0d0,bus-keogh)                                             
        iralim=min(d(11)+busnet,iramax)                                      
        ira=min(d(29),iralim)                                                
      endif                                                                     
      preagi = divall+capgn+schede+d(11)+ints+d(17)+(1.-caprat)*          
     & d(18)+ d(19)+d(20)+d(21)+d(22)+d(23)+d(24)-         
     &           (ira+d(26)+d(27)+keogh+d(30)-d(62))                
      exagi  = max(0.0d0,preagi - 15000.)                                       
      untax = 0.                                                                
      dislim = max(0.0d0,5200. - exagi)                                         
      disab  = min(dislim,d(25))                                             
      twoded = 0.                                                               
      if (mstat.eq.2.and.lawyr.ge.1982) then                                    
         wife     =  min(d(85),d(86))                                     
         twoded   =  min(3000.0d0,.1*wife)                                      
         if (lawyr.eq.1982) twoded = min(1500.0d0,.05*wife)                     
      endif                                                                     
      adjust=ira+d(25)+d(26)+d(27)+keogh+d(30)+twoded               
      if(lawyr.ge.1977) adjust = adjust + d(62)                              
c   AGI                                                                         
      agi = ti-adjust                                                           
      agix = max(0.0d0,agi)                                                     
c   Schedule A                                                                  
c medical deductions                                                            
      drugs = max(0.0d0,d(48)-.01*agix)                                      
      hins = min(150.0d0,.5*d(47))                                           
      edical = max(0.0d0,drugs+d(49)-.03*agix)                               
      if (lawyr.ge.1977)                                                        
     &edical = max(0.0d0,drugs+d(49)-.03*agix+d(47)-hins)                 
      edical=edical+hins                                                        
c charity                                                                       
      alim50 = .5*agix
      unchar = 0.
      cash = d(58)
      asset=d(59)+d(60)                                                          
      if(agi.lt.0) then                                                         
        cash = 0.                                                               
        asset = 0.                                                              
      else                                                                      
        if(cash.gt.alim50) then                                                 
          cash = alim50                                                         
          asset = 0.                                                            
        else                                                                    
          unchar = alim50-cash                                                  
          asset = min(asset,alim50,unchar)                                      
          asset = max(0.0d0,asset)                                              
        endif                                                                   
      endif                                                                     
      char = cash + asset                                                       
c  casualty or theft loss                                                       
      cas = d(61)                                                            
c  political contributions                                                      
      if (lawyr.le.1974) then                                                   
          polcon = min(50.0d0,d(65))                                         
          if(mstat.eq.2) polcon =  min(100.0d0,d(65))                        
      else                                                                      
          polcon = min(100.0d0,d(65))                                        
          if(mstat.eq.2) polcon =  min(200.0d0,d(65))                        
      endif                                                                     

      deduc=edical+polcon+char+d(50)+d(51)+d(52)+                      
     &d(53)+d(54)+d(55)+dedint+                                        
     &cas+d(63)+d(66)                                                     
c      if(lawyr.eq.1973.or.lawyr.eq.1975) deduc = deduc+d(62)                
      if(lawyr.le.1976) deduc = deduc+d(62)                                  
      if(lawyr.le.1975) deduc = deduc+d(64)                                  
c zbr for [1977,1979]                                                           
      if(lawyr.eq.1978.or.lawyr.eq.1977) then                                   
        zbr = 2200.d0                                                           
        if(nfile.eq.2) zbr = 3200.d0/sepret                                     
      endif                                                                     
      if (lawyr.eq.1979) then                                                   
        zbr = 2300.d0                                                           
        if(nfile.eq.2) zbr = 3400.d0/sepret                                     
      endif                                                                     
c Exemptions for 1960-1976                                                      
      exemps=d(7)+d(8)+d(9)+d(10)                                   
c      if(mstat.eq.6.and.(lawyr.ge.1969.and.lawyr.le.1971))                      
c     & exemps = exemps + 1                                                      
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
      if (lawyr.eq.1976) then                                                   
        if(nfile.eq.2) then                                                     
          zbr=max(min(2800.0d0/sepret,.16d0*agix),2100.0d0/sepret)              
        else                                                                    
          zbr=max(min(2400.0d0,.16*agix),1700.0d0)                              
        endif                                                                   
      elseif (lawyr.eq.1975) then                                               
        if(nfile.eq.2)then                                                      
          zbr=max(min(2600.0d0/sepret,.16*agix),1900.0d0/sepret)                
        else                                                                    
          zbr=max(min(2300.0d0,.16*agix),1600.0d0)                              
        endif                                                                   
      elseif((lawyr.le.1974).and.(lawyr.ge.1972)) then                          
        zbr=max(min(2000.0d0/sepret,.15*agix),1300.0d0/sepret)                  
      elseif (lawyr.eq.1971) then                                               
        zbr=max(min(1500.0d0/sepret,.13*agix),1050.0d0/sepret)                  
      elseif (lawyr.le.1970.and.lawyr.ge.1964) then                             
        zbr=max(min(1000.0d0/sepret,.1*agix),min(1000.0d0/sepret,               
     &     200.d0/sepret+100.*exemps))                                          
      elseif (lawyr.le.1963) then                                               
        zbr=min(1000.0d0/sepret,.1*agix)                                        
      endif                                                                     
      if(lawyr.eq.1970) then
        zbradd=900.d0-100d0*exemps
        zbrpo=max(0.d0,.5d0*(agi-(1100.d0+625d0*exemps)))
        zbr=zbr+max(0.d0,zbradd-zbrpo)
      endif 
c zbrst for state purposes                                                      
      zbrst = zbr                                                               
c  deduc calculated to be the greater of total allowed                          
c  itemized deductions or the standard deduction                                
c  d(4) fixes the itemizer status of the individual for marginal             
c  tax rate calculations if the value is -1 or -2                               
      cded = 0.                                                                 
      excess = 0.                                                               
c      if(d(4).eq.-1.) zbr = 0.                                              
c      if(d(4).eq.-2.) deduc = 0.                                            
      taxy=0.                                                                   
      pzbr=0                                                                    
      if (lawyr.ge.1977) then                                                   
        if (deduc.gt.zbr) then                                                  
          cded=1.                                                               
          excess = deduc - zbr                                                  
        endif                                                                   
        add105 = 0.                                                             
        if (d(105).gt.0..and.unearn.ge.1000.) then                           
c subtract ira so that when ira is limited by earnings, tax be smooth           
           tmp105 = earned - ira                                                
           if (cded.gt.0.) tmp105 = max(tmp105,deduc)                           
           add105 = max(0.0d0,zbr-tmp105)                                       
        endif                                                                   
        yad = agi - deduc + zbr                                                 
        taxy = agi - excess - amex + add105                                     
        if(taxy.lt.0) zbr = max(0.0d0,zbr + taxy)                               
        if(taxy.lt.0.and.zbr.gt.0) pzbr=1                                       
        taxy = max(0.0d0,taxy)                                                  
        taxinc = max(0.0d0, agi - excess - zbr - amex)                          
      else                                                                      
        yad = agi - deduc                                                       
        if (deduc.gt.zbr) then                                                  
          cded = 1.                                                             
          taxinc = max(0.0d0,agi-deduc-amex)                                    
        else                                                                    
          deduc=0.                                                              
          cded=0.                                                               
          taxinc = max(0.0d0,agi-zbr-amex)                                      
        endif                                                                   
      endif                                                                     
c                                                                               
      deducp = deduc                                                            
      dedphs = 0.                                                               
      if(lawyr.le.1970.and.sepret.eq.2) then                                    
         nfile1 = 1                                                             
      else                                                                      
         nfile1 = nfile                                                         
      endif                                                                     
c Don't itemize unless this is a benefit                                        
      if(cded.gt.0.and.taxinc.le.0.and.agi-amex-zbr.le.0) then                  
         cded = 0.                                                              
         deduc= 0.                                                              
         excess =0.                                                             
      endif                                                                     
c  Tax table calls                                                              
      if (lawyr .le. 1963)                                                      
     &    call tax62(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.eq.1964)                                                        
     &    call tax64(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.ge.1965.and.lawyr.le.1970)                                      
     &    call tax70(regtax,regrat,nfile1,taxinc)                               
      if (lawyr.ge.1971.and.lawyr.le.1976)                                      
     &    call tax74(regtax,regrat,nfile1,sepret,taxinc)                        
      if(lawyr.eq.1977.or.lawyr.eq.1978)                                        
     &    call rtax77(regtax,regrat,nfile1,sepret,taxy)                         
      if(lawyr.eq.1979)                                                         
     &    call rtax79(regtax,regrat,nfile1,sepret,taxy)                         
      if(taxinc.eq.0) regrat=0.                                                 
      rgrate   =  regrat*100                                                    
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      garb=0.                                                                   
      garb1=0.                                                                  
      garb2=0.                                                                  
      if (fullcg.gt.0..and.lawyr.le.1978) then                                  
        cg1 = max(taxinc - capded,0.0d0)                                        
        if (lawyr.eq.1977.or.lawyr.eq.1978) then                                
            cg1 = max(taxy - capded,0.0d0)                                      
            call rtax77(cgtx1,garb1,nfile1,sepret,cg1)                          
        else if(lawyr.ge.1971.and.lawyr.le.1976) then                           
            call tax74   (cgtx1,garb1,nfile1,sepret,cg1)                        
        else if(lawyr.ge.1965.and.lawyr.le.1970) then                           
            call tax70   (cgtx1,garb1,nfile1,cg1)                               
        else if(lawyr.eq.1964) then                                             
            call tax64   (cgtx1,garb1,nfile1,cg1)                               
        else                                                                    
            call tax62   (cgtx1,garb1,nfile1,cg1)                               
        endif                                                                   
        cgtx2 = .5*capded                                                       
        cgtx3 = 0.                                                              
        if(min(d(70),fullcg)-ordinary.gt.50000d0/sepret) then
         if(lawyr.eq.1970) then                                                 
c year 1970                                                                     
          call tax70(xl32,garb,nfile1,max(taxinc,capded))                       
          call tax70(xl33,garb,nfile1,                                          
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = min(max(0.0d0,xl32 - xl33),                                   
     &               .295*max(0.0d0,                                            
     &           min(d(70),d(68)+d(70))-50000.d0/sepret))              
          call tax70(cgtx1,garb1,nfile1,cg1)                                    
          cgtx3 =  .25*50000.d0/sepret                                          
         else if (lawyr.eq.1971) then                                           
c year 1971                                                                     
          call tax74(xl32,garb,nfile1,sepret,max(taxinc,capded))                
          call tax74(xl33,garb,nfile1,sepret,                                   
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = min(max(0.0d0,xl32 - xl33),                                   
     &               .325*max(0.0d0,                                            
     &       min(d(70),d(68)+d(70))-50000.d0/sepret))                  
          call tax74(cgtx1,garb1,nfile1,sepret,cg1)                             
          cgtx3 =  .25*50000.d0/sepret                                          
         else if (lawyr.ge.1972.and.lawyr.le.1975) then                         
c year 1972-1975                                                                
          call tax74(xl32,garb,nfile1,sepret,max(taxinc,capded))                
          call tax74(xl33,garb,nfile1,sepret,                                   
     &         max(taxinc - capded + 25000.d0/sepret,0.0d0))                    
          cgtx2 = max(0.0d0,xl32 - xl33)                                        
          call tax74(cgtx1,garb1,nfile1,sepret,cg1)                             
          cgtx3 =  .25*50000.d0/sepret                                          
         endif                                                                  
        endif                                                                   
        if(lawyr.ge.1976.and.lawyr.le.1978) then                                
c years 1976-1978                                                               
         if(lawyr.ge.1977) then                                                 
c years 1977-1978                                                               
           if (capded * 2..le.50000.d0/sepret) go to 424                        
           call rtax77(cgtx31,garb,nfile1,sepret,taxinc)                        
           call rtax77(cgtx32,garb2,nfile1,sepret,cg1+25000.d0/sepret)          
c  Computation of cgtx3 in Alternative Tax  1975 (Sch.D)                        
         else                                                                   
c years 1976                                                                    
c Refund half tax on sale of principal residence                                
           subd = d(71)                                                      
           cg3  = max(taxinc,capded)                                            
           if (subd.le.50000.d0/sepret) go to 424                               
           subd = 50000.d0/sepret                                               
           call tax74   (cgtx31,garb,nfile1,sepret,cg3)                         
           call tax74   (cgtx32,garb2,nfile1,sepret,cg1+subd*0.5)               
         endif                                                                  
         cgtx2 = max(12500.0d0/sepret,cgtx2)                                    
         cgtx3  = max(0.0d0,cgtx31 - cgtx32)                                    
        endif                                                                   
 424    acgtax = cgtx1 + cgtx2 + cgtx3                                          
      endif                                                                     
c  Preference Income                                                            
      pref = 0.                                                                 
      if (lawyr.le.1978) then                                                   
        exded  = deduc - edical - d(62)-.6*agi                               
        if (exded.gt.agi*.4) exded = agi *.4                                    
        if (exded.lt.0..or.cded.lt.1.) exded = 0.                               
        pref = capded + d(18)+d(81)+d(82)-d(83)+                    
     &         d(84)-d(87)+exded+d(95)                                 
      endif                                                                     
      pref = max(0.0d0,pref)                                                    
      if (lawyr.eq.1979) then                                                   
        prfded = 0.                                                             
        prfddy = 0.                                                             
        prfded = deduc - edical - d(61) - d(50)                           
        prfddy = agi -   edical - d(61) - d(50)                           
        prfddy = max(0.0d0,prfddy)                                              
        exded  = prfded - .6*prfddy                                             
        if (exded.lt.0..or.cded.lt.1.) exded = 0.                               
      endif                                                                     
c  Maximum tax on earned income, d94 is personal service income              
      etax = -1.                                                                
      if (lawyr.le.1979.and.lawyr.ge.1971) then                                 
        if(mstat.eq.1) then                                                     
           ebot = ebs(lawyr)                                                    
           eacc = eas(lawyr)                                                    
        else if(mstat.eq.2.or.mstat.eq.5) then                                  
           ebot = ebm(lawyr)                                                    
           eacc = eam(lawyr)                                                    
        else if(mstat.eq.4.or.mstat.eq.7) then                                  
           ebot = ebh(lawyr)                                                    
           eacc = eah(lawyr)                                                    
        else                                                                    
           ebot = ebsep(lawyr)                                                  
           eacc = easep(lawyr)                                                  
        endif                                                                   
        psinc = earned + max(0.0d0,d(75))+                                   
     &           d(20)+d(72)-d(138)                                    
        if(agi.gt.0) psinc = twn(psinc,0.0d0,agi)                               
        if (sepret.eq.2) go to 444                                              
        if (agi.ne.0.) go to 4422                                               
        eratio = 1.0                                                            
        go to 4424                                                              
 4422   eratio = min(psinc/agi,1.0d0)                                           
        if (agi.le.0.) go to 444                                                
        if (eratio.le.0..or.agi.le.0.) goto 444                                 
 4424   if(lawyr.le.1976) then                                                  
            eti = taxinc*eratio - (max(0.0d0,pref-30000.))                      
            etinc = eti                                                         
        else if(lawyr.ge.1977.and.lawyr.le.1978) then                           
            eti = taxy*eratio-pref                                              
            etinc = eti - zbr                                                   
        else                                                                    
            eti = taxinc*eratio-pref                                            
            etinc = eti                                                         
        endif                                                                   
        etop = eti - ebot                                                       
        if (etop.le.0.) go to 444                                               
        if (lawyr.ge.1971.or.lawyr.le.1976)                                     
     &  call tax74(partax,z,nfile1,sepret,etinc)                                
        if (lawyr.eq.1977.or.lawyr.eq.1978)                                     
     &  call tax77(etinc,sepret,nfile,z,partax)                                 
        if (lawyr.eq.1979) call tax79(etinc,sepret,nfile,z,partax)              
        if(lawyr.ge.1972) etax = regtax - partax + .5*etop +eacc                
        if(lawyr.eq.1971) etax = regtax - partax + .6*etop +eacc                
      endif                                                                     
 444  continue                                                                  
c   Income Averaging 1960-79                                                    
      if (lawyr.lt.1965)  go to 462                                             
      if (d(96).lt.0.) go to 462                                             
      avrinc = taxinc - .3*d(96)                                             
      if (avrinc.lt.3000.) go to 462                                            
c    Income Averaging  1965 - 1970 only                                         
      if (lawyr.ge.1965.and.lawyr.le.1970) then                                 
        call tax70(atax1,arate1,nfile1,.3*d(96)+.2*avrinc)                   
        call tax70(atax2,arate2,nfile1,.3*d(96))                             
      endif                                                                     
c  Income Averaging 1971 - 1976 only                                            
      if (lawyr.ge.1971.and.lawyr.le.1976) then                                 
        call tax74(atax1,arate1,nfile1,sepret,.3*d(96)+.2*avrinc)            
        call tax74(atax2,arate2,nfile1,sepret,.3*d(96))                      
      endif                                                                     
c  Income Averaging 1977 - 1978 only                                            
      if (lawyr.ge.1977.and.lawyr.le.1978) then                                 
        call rtax77(atax1,arate1,nfile1,sepret,.3*d(96)+.2*avrinc)           
        call rtax77(atax2,arate2,nfile1,sepret,.3*d(96))                     
      endif                                                                     
c  Income Averaging 1979 only                                                   
      if (lawyr.eq.1979) then                                                   
        call rtax79(atax1,arate1,nfile1,sepret,.3*d(96)+.2*avrinc)           
        call rtax79(atax2,arate2,nfile1,sepret,.3*d(96))                     
      endif                                                                     
c                                                                               
      avrtax = 4.*(atax1 - atax2) + atax1                                       
      go to 464                                                                 
 462  avrtax = -1.                                                              
 464  continue                                                                  
c  Combine alternative tax                                                      
c        calt = 0 regtax                                                        
c             = 1 alternative tax on gains                                      
c             = 2 maximum tax                                                   
c             = 3 (1) and (2)                                                   
c             = 4 average tax                                                   
      altax  = regtax                                                           
      calt   = 0.                                                               
      acgsav = 0.                                                               
      if(acgtax.gt.0) then                                                      
        acgsav  =  max(0.0d0,regtax-acgtax)                                     
        altax = regtax-acgsav                                                   
        calt    = 1.                                                            
      endif                                                                     
      if (etax.gt.0) then                                                       
        if (etax.lt.altax) then                                                 
            altax = etax                                                        
            calt  = 2.                                                          
        endif                                                                   
        if(lawyr.eq.1974.and.capded.gt.0d0) then
c Form 4726 lines 19-34. Line 20 is cg1 after the Schedule D
c adjustment. Lines 28 and 32 together are cgtx2 + cgtx3.
c Line 29 taxes the overlap with earned income at 50 percent.
            tax29=cgtx1
            if(eti.gt.cg1) tax29=partax-.5d0*(eti-cg1)
            tax33=etax-(regtax-tax29)+cgtx2+cgtx3
            altax=min(etax,tax33)
            calt=2
            if(tax33.lt.etax) calt=3
        else if (etax.lt.regtax.and.acgsav.gt.0) then
            altax = etax - acgsav                                               
            calt  = 3.                                                          
        endif                                                                   
      endif                                                                     
      if (avrtax.gt.-1.and.avrtax.lt.altax) then                                
          altax = avrtax                                                        
          calt  = 4.                                                            
      endif                                                                     
      tax = altax                                                               
c IRA marginal rate                                                             
      rira=0.                                                                   
      pira=0.                                                                   
      if(ira.gt.0.and.d(11)+busnet.lt.iramax.and.                            
     &d(29).gt.iralim) then                                                  
         pira=1.                                                                
         rira = -rgrate                                                         
      endif                                                                     
c Charitable contributions marginal rate                                        
      rchar=0.                                                                  
      pchar=0.                                                                  
      if(cded.gt.0..and.char.gt.0.and.agi.gt.0.) then                           
        if(cash.gt..5*agi) then                                                 
         rchar=.5*rgrate                                                        
         pchar=1.                                                               
        else                                                                    
         if(.5*agi.lt.d(59)+d(60).or.                                     
     &    (unchar.lt.d(59)+d(60).and.unchar.gt.0.))then                   
          rchar=.5*rgrate                                                       
          pchar=1.                                                              
         endif                                                                  
        endif                                                                   
      endif                                                                     
c Marginal rate for zbr for years before 1976                                   
      rzbr=0                                                                    
      if(cded.lt.1.and.int(calt).ne.2.and.pira.eq.0) then                            
       if (lawyr.eq.1976.and.                                                   
     &     ((nfile.eq.2.and.2800./sepret.gt..16*agix.and.                       
     &   .16*agix.gt.2100./sepret).or.(nfile.ne.2.and.                          
     &   2400.gt..16*agix.and..16*agix.gt.1700))) then                          
            pzbr=1                                                              
            rzbr=rgrate*.16                                                     
       elseif (lawyr.eq.1975.and.                                               
     &     ((nfile.eq.2.and.2600./sepret.gt..16*agix.and.                       
     &   .16*agix.gt.1900./sepret).or.(nfile.ne.2.and.                          
     &   2300.gt..16*agix.and..16*agix.gt.1600))) then                          
            pzbr=1                                                              
            rzbr=rgrate*.16                                                     
       elseif(lawyr.le.1974.and.lawyr.ge.1972.and.                              
     &         2000./sepret.gt..15*agix.and.                                    
     &   .15*agix.gt.1300./sepret) then                                         
            pzbr=1                                                              
            rzbr=rgrate*.15                                                     
       elseif (lawyr.eq.1971.and.                                               
     &         1500./sepret.gt..13*agix.and.                                    
     &   .13*agix.gt.1050./sepret) then                                         
            pzbr=1                                                              
            rzbr=rgrate*.13                                                     
       elseif (lawyr.le.1970.and.lawyr.ge.1964.and.                             
     &         1000./sepret.gt..1*agix.and.                                     
     &   .1*agix.gt.min(1000.0d0/sepret,200./sepret+100.*exemps)) then          
            pzbr=1                                                              
            rzbr=rgrate*.1                                                      
       elseif (lawyr.le.1962.and.1000./sepret.gt..1*agix) then                  
            pzbr=1                                                              
            rzbr=rgrate*.1                                                      
       endif                                                                    
      endif                                                                     
c Medical deduction marginal rate                                               
      pdical=0.                                                                 
      rdical=0.                                                                 
      if(cded.gt.0.) then                                                       
       if(edical-hins.gt.0) then                                                
        pdical=1.                                                               
        if(rate.gt.0.) then                                                     
         rdical=.03*rgrate                                                      
         if(d(48).gt..01*agix) rdical=.04*rgrate                             
        endif                                                                   
       endif                                                                    
      endif                                                                     
      rate=rgrate+rira+rdical-rchar-rzbr                                        
      if(lawyr.le.1981.and.int(calt).eq.1.and.acgtax.lt.regtax.                      
     & and.pira.eq.0) then                                                      
         rate=garb1*100*(1+pdical*.03-pchar*.5)                                 
         if(lawyr.ge.1977)                                                      
     &    rate=(garb1+garb-garb2)*100*(1+pdical*.03-pchar*.5)                   
      endif                                                                     
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
      if((int(calt).eq.2.or.int(calt).eq.3).and.agi.gt.0) then                            
         petax=1.                                                               
c        f= (taxinc+psinc)/agi -taxinc*psinc/(agi*agi)                          
c        retax=(f*(regrat-z+.5)+(1-f)*regrat)*100                               
c        retax=100*(regrat-z+.5+(agi-psinc)*(agi-taxinc)*(z-.5)/                
c    &(agi*agi))                                                                
         rpref=0.                                                               
         if(lawyr.le.1978.and.exded.gt.0) then                                  
           rpref=-.6                                                            
           if(edical.gt.0) rpref=-.57                                           
           if(exded.gt..4*agi) rpref=.4                                         
         endif                                                                  
         retax=100*(regrat-z+.5+(z-.5)*((agi-psinc)*(agi-taxinc)/               
     &(agi*agi)+rpref))                                                         
c        if(lawyr.eq.1979.and.regrat.eq.z) retax=100*(regrat-z+.5)              
         if(int(calt).eq.3)                                                          
     &  retax=retax-100*max(0.0d0,regrat-garb1)                                 
         if(pira.eq.0) rate=retax*(1+pdical*.03-pchar*.5)                       
         if(pira.eq.1) rate=retax+rira                                          
      endif                                                                     
c Tax Surcharge                                                                 
      if(lawyr.eq.1968) then                                                    
         tax = 1.075 * tax                                                      
         rate = 1.075 *rate                                                     
      else if(lawyr.eq.1969) then                                               
        tax = 1.1   * tax                                                       
        rate = 1.1  * rate                                                      
      else if(lawyr.eq.1970) then                                               
        tax = 1.025 * tax                                                       
        rate = 1.025 *rate                                                      
      endif                                                                     
      taxbc = tax                                                               
c   General tax credit 1976-1978 or                                             
c   $30 personal exemption credit for 1975                                      
      gencr = 0.                                                                
      if(lawyr.eq.1975) then                                                    
        gencr = 30.*exemps                                                      
      else if(lawyr.ge.1976.and.lawyr.le.1978) then                             
        gencr = max (35.*exemps, min(180.0d0,.02*taxinc))                       
      endif                                                                     
c  Credits                                                                      
c  Child care credit   chr = 20% for 1976-1979                                  
      chcr = 0.                                                                 
      chwage = 0.                                                               
      chmax = 0.                                                                
      ncccr = min(2,nfedcare(d))
      if(sepret.eq.2) ncccr=0
      if (lawyr.ge.1976) then                                                   
          if (ncccr.eq.1) chmax = 2000.                                         
          if (ncccr.eq.2) chmax = 4000.                                         
          chwage = careearn(d)
          child = min(chmax,chwage,d(64))                                    
          chr = 0.2                                                             
          chcr = child * chr                                                    
      endif
      chcrbc=min(chcr,taxbc)                                                                     
c   Limits for elderly                                                          
      exagi=0.                                                                  
      eldlim = 0.                                                               
      if (lawyr.ge.1976) then                                                   
        exagi = agi - 10000./sepret                                             
        if (nfile.eq.2) exagi = agi - 7500.                                     
        if (exagi.lt.0) exagi = 0.                                              
            eldlim = 2500.                                                      
        if(nfile.eq.2.and.d(9).gt.1.and.sepret.eq.1) eldlim = 3750.d0        
        if(nfile.eq.2.and.d(9).eq.1.and.sepret.eq.2) eldlim = 1875.d0        
        eldlim = .15*(eldlim - .5*exagi)                                        
        if (eldlim.lt.0) eldlim = 0.                                            
        elder = min(d(32),eldlim)                                            
      else                                                                      
        elder = d(32)                                                        
      endif                                                                     
c Credit for contributions to candidates for public office                      
      if (lawyr.ge.1972) then                                                   
         canlim=25    
         if(lawyr.eq.1979) canlim = 50.d0                                       
         if (mstat.eq.2.) canlim = 2*canlim                                     
         candid = min(canlim,d(35)/2)                                        
      else                                                                      
         candid = 0.                                                            
      endif                                                                     
c Investment Credit                                                             
      invest =d(33)                                                          
c Foreign Tax Credit                                                            
      forgn = 0.                                                                
      if (lawyr.gt.1962) forgn = d(34)                                       
c Win Credit                                                                    
      win = 0.                                                                  
      if (lawyr.gt.1971)  win =d(36)                                         
c Retirement income credit or Jobs Credit                                       
      if (lawyr.eq.1960.or.lawyr.eq.1969.or.lawyr.eq.1976) then                 
         jobs = 0                                                              
      else                                                                      
         jobs =int(d(37))                                                         
      endif                                                                     
c Residential Energy Credit                                                     
      energy = 0.                                                               
      if (lawyr.gt.1974) energy =d(38)                                       
c Dividends received credit, 1954 Code sec. 34, repealed for 1965.
c Limit by taxable income and tax after the foreign credit.
      divcr = 0.d0
      if(lawyr.le.1964) then
         divpct = .04d0
         if(lawyr.eq.1964) divpct = .02d0
c Keep taxsim.for's $0.001 in AGI but out of eligible dividends
c and, when those are positive, out of the taxable-income limit.
         divbase = max(0.d0,div-.001d0-divexc)
         divtin = max(0.d0,taxinc-.001d0)
         divcr = min(divpct*min(divbase,divtin),
     &               max(0.d0,taxbc-forgn))
      endif
      credit = chcr+candid+elder+gencr+win+energy+invest+divcr+
     &         forgn+jobs+d(40)                                              
      if(credit.ge.tax) rate=0.                                                 
      crdnoa = credit                                                           
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
      credit = max(0.0d0,min(credit,tax))                                       
      tax    = max(0.0d0,tax-credit)                                            
      taxaft = tax                                                              
c Marginal Tax Rate for Child Care Credit                                       
      pchild = 0.                                                               
      rchild = 0.                                                               
      if(chcr.gt.0.and.chwage.lt.chmax.and.chwage.lt.d(64).                  
     & and.tax.gt.0)  then                                                      
         pchild=1                                                               
         rchild=20.                                                             
      endif                                                                     
c  Marginal rate for elderly credit                                             
      pold=0.                                                                   
      rold=0.                                                                   
      if(taxbc.gt.credit.and.eldlim.gt.0.and.eldlim.lt.d(32).                
     &   and.exagi.gt.0) then                                                   
        pold=1.                                                                 
        rold=.15*.5*100                                                         
        if(pira.eq.1) rold=0.                                                   
      endif                                                                     
c Marginal rate for General Tax Credit                                          
      pgen=0                                                                    
      rgen=0                                                                    
      if (lawyr.ge.1976.and.lawyr.le.1978.and.tax.gt.0) then                    
        if(mstat.eq.2.or.mstat.eq.5) then                                       
            if(.02*(taxinc-3200.).lt.180.and.gencr.gt.35.*exemps) then          
               pgen=1                                                           
               rgen=.02*100*(1.-pchar*.5)                                       
            endif                                                               
        else                                                                    
            if(.02*(taxinc-2200.).lt.180.d0/sepret.and.gencr.gt.                
     &  35*exemps) then                                                         
               pgen=1                                                           
               rgen=.02*100*(1.-pchar*.5)                                       
            endif                                                               
        endif                                                                   
      endif                                                                     
      rate=rate+rold-rgen-rchild                                                
c  Earned Income Tax Credit                                                     
      earncr = 0.                                                               
      crmax = 400.                                                              
      ymax = 4000.                                                              
      rtbase = .1                                                               
      rtless = .1                                                               
c     amax = 8000.                                                              
      if(lawyr.eq.1979) then                                                    
         crmax = 500.                                                           
         ymax = 6000.                                                           
         rtbase = .1                                                            
         rtless = .125                                                          
c        amax = 10000.                                                          
      endif                                                                     
      peic=0                                                                    
      reic=0.                                                                   
      if(lawyr.ge.1975) then                                                    
         earncr = min(crmax,rtbase*earned)                                      
         ncr=0                                                                  
         if(earncr.lt.crmax) ncr=1                                              
         if (agi.gt.ymax.or.earned.gt.ymax)                                     
     &  earncr = max(0.0d0,earncr-rtless*(max(earned,agi)-ymax))                
         if (sepret.eq.2.or.d(8).eq.0.or.d(105).gt.0) earncr=0.           
         if(d(202).lt.0) earncr = 0.                                         
         if(earncr.le.0) earncr = 0.                                            
         if(earncr.gt.0..and.earncr.lt.crmax)then                               
            reic=-rtbase                                                        
            peic=1.                                                             
            if((agi.gt.ymax.or.earned.gt.ymax).and.earncr.gt.0) then            
              if(ncr.eq.1)reic=-rtbase+rtless                                   
              if(ncr.eq.0)reic=rtless                                           
              if(agi.gt.earned) then                                            
                if(ncr.eq.1)reic=(-rtbase+rtless)*(1+.5*punemp)                 
                if(ncr.eq.0)reic=rtless*(1+.5*punemp)                           
              endif                                                             
            endif                                                               
         endif                                                                  
         reic=reic*100                                                          
      endif                                                                     
      rate=rate+reic                                                            
c  Minimum tax 1970-79                                                          
      almtax = 0.                                                               
      addmin = 0.                                                               
      if(taxbc.le.chcr + candid + elder) then                                   
         credm = chcr + candid + elder - taxbc                                  
      else                                                                      
         credm = 0.                                                             
      endif                                                                     
c      credm  = chcr + candid + elder + d(38)                                
      if(lawyr.le.1975) then                                                    
       offset = 30000.d0/sepret+                                                
     &      tax+d(39)+d(40)+d(42)+d(80)-credit                      
c Form 4625 line 1j (1976 line 1k). Section 57(a)(9) uses
c the excluded half of net long-term gain. In 1972-75 capded
c already excludes the amount reclassified by section 163(d).
       if(lawyr.ge.1972) then
         addmin=max(0d0,(d(81)+capded-offset)*.10d0-credm-gencr)
       else
         addmin=max(0d0,(d(81)+capgn-offset)*.10-credm-gencr)
       endif
      else                                                                      
       offset = .5*(tax+d(39)+d(40)+d(42) - credit)                    
       if (offset.lt.10000./sepret) offset= 10000./sepret                       
       if(lawyr.eq.1976) then
         addmin=max(0d0,(d(81)+capded-offset)*.15d0-credm)
       else if(lawyr.le.1978) then
         addmin = max(0.0d0,(d(81) + capgn - offset)*.15 - credm)            
       else                                                                     
c Capital Gains are preferance items for the AMT since 1979                     
         addmin = max(0.0d0,(d(81) - offset)*.15 - credm)                    
       endif                                                                    
      endif                                                                     
      ralm=0.                                                                   
      palm=0.                                                                   
      if (lawyr.ge.1979) then                                                   
            alminy = agi-amex-excess-zbr+capded+(1.-caprat)*                    
     &                  d(18)+d(116)                                      
            almtax = .1*(max(alminy-20000./sepret,0.0d0))+                      
     &               .1*(max(alminy-60000./sepret,0.0d0))+                      
     &               .05*(max(alminy-100000./sepret,0.0d0))                     
           almtax = max(0.0d0,almtax-d(39)-addmin-tax)                       
           almtax = max(0.0d0,almtax - d(34))                                
           if(almtax.gt.0) palm=1.                                              
           tax = tax+almtax+addmin                                              
           almrat=0.0d0                                                         
           if(almtax.gt.0..and.alminy.gt.20000/sepret) almrat=.1d0              
           if(almtax.gt.0..and.alminy.gt.60000/sepret) almrat=.2d0              
           if(almtax.gt.0..and.alminy.gt.100000/sepret) almrat=.25d0            
           ralm=almrat*100                                                      
           if(pira.eq.1) ralm=0                                                 
           if(taxy.eq.0.and.excess.gt.0.and.zbr.gt.0) ralm=0.                   
           if(pdical.eq.1) then                                                 
               rdical=.03*almrat                                                
               if(d(48).gt..01*agix) rdical=.04*almrat                       
           endif                                                                
           if(palm.gt.0.and.(rate.eq.0.or.addmin.eq.0.or.                       
     & (addmin.gt.0.and.offset.eq.10000/sepret)))  rate=ralm+reic               
           if(palm.gt.0.and.addmin.gt.0.and.offset.gt.10000/sepret)             
     &rate=ralm+100*rdical                                                      
           if(palm.gt.0.and.pchar.gt.0) rate=.5*ralm                            
           if(pzbr.gt.0.and.palm.gt.0) rate=reic                                
      endif                                                                     
      if (lawyr.ge.1969.and.lawyr.le.1978) tax = tax + addmin                   
      if (lawyr.ge.1969.and.lawyr.le.1979.and.addmin.gt.0.                      
     & and.almtax.lt.1) then                                                    
        if(offset.gt.10000/sepret) rate=rate-rate*.5*.15                        
        if(chcr.gt.0) rate=rate-rchild                                          
      endif                                                                     
c     almtax = max(0.0d0,tax - taxaft)                                          
      almpay = 0.                                                               
      if (almtax.gt.0.) almpay = 1.                                             
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
      eitc = earncr                                                             
      if (tax.lt.eitc) then                                                     
         if (tax.gt.0.) eitc = tax                                              
         if (tax.le.0.) eitc = 0.                                               
      endif                                                                     
      taxsoi = taxaft - eitc                                                    
      taxnoa = taxbc - crdnoa - earncr                                          
      tax = tax - earncr                                                        
      pretax = max(regtax,altax,almtax,avrtax,(tax+eitc+credit))                
      if(palm.gt.0) ralm = ralm - rgrate                                        
      return                                                                    
      end                                                                       
