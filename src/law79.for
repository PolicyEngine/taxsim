c    ***************************************************************************
c             1979 to 1986 Law                                                  
c    ***************************************************************************
c                                                                               
      subroutine law79(d,lawyr)                                              
      implicit double precision (A-H,O-Z)
      parameter(last=2026)                                       
      dimension d(255)                                                       
      double precision ints,iramax,iralim,ira,keogh,kghmax,kghlim               
      double precision jobs,invest,uxemp1(7),uxemp2(7)                          
      integer nfile,lawyr,dyr,sepret                                         
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      dimension ebs(1977:1981),ebm(1977:1981),ebh(1977:1981),                   
     & ebsep(1977:1981)                                                         
      dimension eas(1977:1981),eam(1977:1981),eah(1977:1981),                   
     & easep(1977:1981)                                                         
      logical in                                                                
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/                                                           
     &tax,agi,zbr,divall,fullcg,capgn,capded,schede,c09,retlim,                 
     1iralim,ira,kghlim,keogh,c15,dislim,adjust,drugs,hins,edical,              
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earned,psinc,com39,com40,         
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,com49,altax,              
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7c71,rate,com73,statax,fica, c76,pretax,untax,ssagi,excess,                
     8chcred,disab,amex,ssa,c85, c86,capinc,c88,c89,bp,                         
     9 c91, c92, c93, c94, c95, c96, c97,c98,almrat,regrat,                     
     &c101,c102,c103,c104,pssa,rssa,pira,rira,pdical,rdical,                    
     &pchar,rchar,c113,c114,pchild,rchild,peic,reic,palm,ralm,                  
     &c121,c122,c123,c124,pcasu,rcasu,pdisab,rdisab,c129,c130,                  
     &c131,c132,punemp,runemp,pold,rold,c137,c138,petax,retax,                  
     &electrt,amtrt,c143,c144,red81,amtbc,divinc,c148,c149,c150,
     &c151,c152,c153,c154,taxnoa,c156,c157,c158,c159,c160,                      
     &c161,c162,c163,c164,c165,c166,c167,c168,c169,c170,                        
     &c171,c172,c173,c174,c175,chcrbc,zbrst,comadd(26),child,
     &comnadd1(51)                            
      data uxemp1   /20000.,25000.,3*20000.,0.,20000./                          
      data uxemp2   /12000.,18000.,3*12000.,0.,12000./                          
      data ebs/2*40200.,3*41500./                                               
      data ebm/2*55200.,3*60000./                                               
      data ebh/2*40200.,3*44700./                                               
      data ebsep/2*26000.,3*28300./                                             
      data eas/2*13290.,3*13392./                                               
      data eam/2*18060.,3*19678./                                               
      data eah/2*12240.,3*13961./                                               
      data easep/2*9030.,3*9839./                                               
      gencr = 0.                                                                
      xndx = 1.                                                                 
      if (lawyr.eq.1985) xndx = 1.04                                            
      if (lawyr.eq.1986) xndx = 1.08                                            
      if (lawyr.eq.1987) xndx = 1.10                                            
      if (lawyr.eq.1988) xndx = 1.14                                            
      if (lawyr.eq.1989) xndx = 1.24                                            
      dyr = int(d(103))                                                   
c  Marital status and sepret                                                    
      mstat = int(d(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      nfile = int(filing(mstat,1.,2.,3.,2.))                                    
c                                                                               
      ints = d(14)                                                           
      if (lawyr.eq.1981) then                                                   
         divexc = 200.                                                          
         if (mstat.eq.2.) divexc = 400.                                         
      else if(lawyr.eq.1979.and.ispuf) then                                               
         divexc = d(13)                                                      
      else                                                                      
         divexc = 100.                                                          
         if (mstat.eq.2.) divexc = 200.                                         
      endif                                                                     
      if(lawyr.eq.1981) then                                                    
        if(d(176) + d(177).gt.0) then                                     
           divall = max(0.d0,d(176) + d(177) + ints - divexc)             
        else                                                                    
           divall = max(0.0d0,d(12) + ints - divexc)                         
        endif                                                                   
        ints = 0.                                                               
      else                                                                      
        if(d(176) + d(177).gt.0) then                                     
           divall = max(0.d0,d(176) + d(177) - divexc)                    
        else                                                                    
           divall = max(0.0d0,d(12) - divexc)                                
        endif                                                                   
      endif                                                                     
c                                                                               
c     Capital gains                                                             
c                                                                               
      caprat = .6d0                                                             
      if (lawyr.le.1977) caprat = .5d0                                          
      clslim = 2000./sepret                                                     
      if (lawyr.ge.1978) clslim =  3000./sepret                                 
      fullcg = d(68)+d(70)                                                
c      if(dyr.gt.1986.and.dyr.lt.1989) fullcg=fullcg+d(90)             
      capgn = fullcg                                                            
      if (fullcg.gt.0.) then                                                    
         capded = caprat*min(max(0.0d0,d(70)),fullcg)                        
         capgn = fullcg-capded                                                  
      else                                                                      
         if (d(68).ge.0.) capgn = .5*fullcg                                  
         if (d(70).ge.0.) capgn = fullcg                                     
         if (d(68).lt.0..and.d(70).lt.0.)                                 
     &      capgn = d(68)+.5*d(70)                                        
         capgn = max(-clslim,capgn)                                             
         capded = 0.                                                            
      endif                                                                     
c                                                                               
c     Adjustments                                                               
c                                                                               
      kghmax = 7500.                                                            
      if (in(lawyr,1982,1983)) kghmax = 15000.                                  
      if (lawyr.ge.1984) kghmax = 30000.                                        
c     bus = d(17)+d(75)+d(79)                                          
      bus = d(17)+max(0.0d0,d(75))+max(0.0d0,d(79))+                   
     &max(0.d0,d(21))                                                        
      retlim = max(0.0d0,.15*bus)                                               
      kghlim = min(retlim,kghmax)*d(7)                                       
      keogh = min(d(28),kghlim)                                              
      iramax = 3000./sepret                                                     
      if (lawyr.ge.1981) iramax = 4000./sepret                                  
      if (nfile.ne.2) iramax = iramax/2.                                        
      busnet = max(0.0d0,bus-keogh)                                             
      iralim = min(d(11)+busnet,iramax)                                      
      ira = min(d(29),iralim)                                                
c                                                                               
      schede = d(73)+d(74)+d(75)+d(76)+                             
     &         d(77)+d(78)+d(79)              
       d17 = d(17)+d(211)+d(214)+d(212)+d(215)                         
      preagi = divall+capgn+schede+d(11)+ints+d17+d(18)+             
     &            d(19)+d(20)+d(21)+d(22)+d(23)+                 
     &            d(24)-(ira+d(26)+d(27)+keogh+d(30)-               
     &            d(62))+d(72)                                            
      disab = d(25)                                                          
      exagi = preagi-15000.                                                     
      if (exagi.lt.0.) exagi = 0.                                               
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      if (disab.gt.dislim) disab = dislim                                       
c                                                                               
      twoded = 0.                                                               
      if (lawyr.ge.1982.and.mstat.eq.2) then                                    
         wife = max(0.0d0,min(d(85),d(86)))                               
         twoded = min(3000.0d0,.1*wife)                                         
         if (lawyr.eq.1982) twoded = min(1500.0d0,.05*wife)                     
      endif                                                                     
      adjust = disab+ira+d(26)+d(27)+keogh+d(30)+d(62)+             
     &      twoded                                                              
c                                                                               
      ti = divall+schede+d(11)+ints+d17+((1.-caprat)*                   
     &     d(18))+d(19)+d(20)+d(21)+d(22)+                
     &     d(23)+d(24)+d(72)+                                    
     &  d(211)+d(212)+d(213)+d(214)+d(215)+d(224)
      earned =  max(0.0d0,d(11)+d(17)+d(21))                           
      if (capgn.lt.0.) capgn = -min(-capgn,max(ti,0.0d0))                       
      unearn = ti-earned+capgn                                                  
      agi = ti-adjust+capgn                                                     
c                                                                               
c     Unemployment compensation                                                 
c                                                                               
      uxemp = uxemp1(mstat)                                                     
      if (lawyr.ge.1982) uxemp = uxemp2(mstat)                                  
      untax = min(.5*max(d(82)+agi-uxemp,0.0d0),d(82))                    
      if (lawyr.le.1978) untax = 0.                                             
      agi = agi+untax                                                           
c                                                                               
c     Ssa in agi                                                                
c                                                                               
      ssagi = 0.                                                                
      ssa = max(0.0d0,d(91))                                                 
      ssbase = 0.                                                               
      if (lawyr.ge.1984.and.ssa.gt.0.) then                                     
         ssbase = agi+.5*ssa+twoded                                             
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)                         
         if(extnd(17).ne.0.0d0) ssexcl =                                        
     &    filing(mstat,25000.,32000.,25000.,0.)*xndxa(lawyr)/xndxa(1984)        
         ssbase = max(0.0d0,ssbase-ssexcl)                                      
         ssagi = min(.5*ssa,.5*ssbase)                                          
         agi = agi+ssagi                                                        
      endif                                                                     
c Itemized deductions                                                           
      agix = max(0.0d0,agi)                                                     
c Medical                                                                       
      drugs = d(48)-.01*agix                                                 
      if (drugs.lt.0.) drugs = 0.                                               
      hins = .5*d(47)                                                        
      if (hins.gt.150.) hins = 150.                                             
      if (lawyr.le.1982) edical = drugs+d(47)-hins+d(49)-.03*agix         
      if (lawyr.ge.1983) edical = drugs+d(47)+d(49)-.05*agix              
      if (edical.lt.0.) edical = 0.                                             
      if (lawyr.le.1982) edical = edical+hins                                   
c Charity                                                                       
      unchar = 0.                                                               
      cash = d(58)                                                           
      asset = d(59)+d(60)                                                 
      if (agi.lt.0.) then                                                       
         cash = 0.                                                              
         asset = 0.                                                             
      else                                                                      
         if (cash.gt..5*agi) then                                               
            cash = .5*agi                                                       
            asset = 0.                                                          
         else                                                                   
            unchar = .5*agi - cash                                              
            asset = min(asset,.5*agi,unchar)                                    
            asset = max(0.0d0,asset)                                            
         endif                                                                  
      endif                                                                     
      char = cash+asset                                                         
c Political Contributions                                                       
      polcon = min(100.0d0,d(65))                                            
      if (mstat.eq.2.) polcon =min(200.0d0,d(65))                            
      if (lawyr.ge.1979) polcon = 0.                                            
c Casualty or Theft Losses                                                      
      casu = max(0.0d0,d(61)-100.)                                           
      if(lawyr.ge.1983) casu = max(0.0d0,casu-.1*agix)                          
      deduc = edical+polcon+d(50)+d(51)+d(52)+                         
     &            d(53)+d(54)+d(55)+d(56)+d(57)+                 
     &            casu+d(63)+d(66)                                        
      if (lawyr.le.1981) deduc = deduc+char                                     
      zbr = 2300.*xndx                                                          
      if (nfile.eq.2) zbr = (3400.*xndx)/sepret                                 
      if (lawyr.le.1978) zbr = 2200.                                            
      if (lawyr.le.1978.and.nfile.eq.2) zbr = 3200./sepret                      
c zbrst for state purposes                                                      
      zbrst = zbr                                                               
c Non-itemizer deduction for charitable contributions                           
c 1979-1981   no above the line contributions allowed                           
c 1982-1983   25% up to first $100 ($50 if sepret)                              
c 1984        25% up to first $300 ($150 if sepret)                             
c 1985        50% with no limit                                                 
c 1986        100%                                                              
c  Difference3                                                                  
c                                                                               
      cded = 0.                                                                 
      excess = 0.                                                               
      charni = 0.                                                               
      if (in(lawyr,1982,1983))                                                  
     &    charni = .25*min(100.0d0/sepret,char)                                 
      if (lawyr.eq.1984)                                                        
     &    charni = .25*min(300.0d0/sepret,char)                                 
      if (lawyr.eq.1985) charni = .5*char                                       
      if(extnd(55).gt.0) charni = 0.                                            
      if (lawyr.eq.1986) charni = char                                          
c     if(d(4).eq.-1) zbr = 0.                                                
c     if(d(4).eq.-2) deduc = 0.                                              
      deducp = deduc                                                            
      if (lawyr.le.1981) then                                                   
        if (deduc.gt.zbr.and.d(4).ne.-2) then
          cded = 1.                                                             
          excess = deduc-zbr                                                    
        else                                                                    
          deduc = 0.                                                            
        endif                                                                   
      else                                                                      
        if((deduc+char.gt.zbr+charni.and.d(4).ge.0).or.d(4).eq.-1)        
     &    then                                                                  
           cded = 1.                                                            
           deduc = deduc + char                                                 
           deducp = deduc                                                       
           excess = deduc - zbr                                                 
           charni = 0.                                                          
        else                                                                    
          char = charni                                                         
          deduc = 0.                                                            
        endif                                                                   
      endif                                                                     
      dedphs = 0.                                                               
c  dependent limitations                                                        
      add105 = 0.                                                               
      if (d(105).gt.0..and.unearn.ge.1000..and.cded.gt.0.) then              
         tmp105 = earned - ira                                                  
         tmp105 = max(tmp105,deduc)                                             
         add105 = max(0.0d0,zbr-tmp105)                                         
      endif                                                                     
      exemps = d(7)+d(8)+d(9)+d(10)                                 
      amex = 750.*exemps                                                        
      if (lawyr.ge.1979) amex = 1000.*exemps*xndx                               
      taxy = agi-excess-amex-charni+add105                                      
      taxinc = agi-excess-amex-zbr-charni+add105                                
      if (taxy.lt.0.) taxy = 0.                                                 
      if (taxinc.lt.0.) taxinc = 0.                                             
c Don't itemize unless this is a benefit...                                     
      if(cded.gt.0.and.taxinc.eq.0.and.agi-amex-zbr-charni.le.0) then           
         cded = 0                                                               
         deduc= 0                                                               
         char = charni                                                          
         excess=0.                                                              
      endif                                                                     
c     Regular tax                                                               
      if (lawyr.le.1978) call tax77(taxinc,sepret,nfile,regrat,regtax)          
      if (in(lawyr,1979,1981))                                                  
     &   call tax79(taxy,sepret,nfile,regrat,regtax)                            
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.ge.1984) call tax84(taxy,sepret,nfile,regrat,regtax)            
c Rate Reduction Credit for 1981                                                
      if (lawyr.eq.1981) then                                                   
         regtx1 = regtax                                                        
         regtax = .9875*regtax                                                  
         rgrate = .9875*regrat                                                  
      endif                                                                     
      tax = regtax                                                              
      rgrate = regrat*100                                                       
c SS benefits marginal rate                                                     
      pssa=0.                                                                   
      rssa=0.                                                                   
      if(ssagi.gt.0.and.ssa.gt.ssbase.and.                                      
     &agi+.5*ssa+twoded.gt.filing(mstat,25000.,32000.,25000.,0.)) then          
        pssa=1.                                                                 
        rssa=.5*rgrate                                                          
      endif                                                                     
c Unemployment compensation marginal rate                                       
      runemp=0.                                                                 
      punemp=0.                                                                 
      if(untax.gt.0.and.untax.lt.d(82))then                                  
       punemp=1.                                                                
       runemp=.5*rgrate                                                         
      endif                                                                     
c IRA marginal rate                                                             
      rira=0.                                                                   
      pira=0.                                                                   
      if(ira.gt.0.and.d(11)+busnet.lt.iramax.and.                            
     &d(29).ge.iralim) then                                                  
         pira=1.                                                                
         rira = -rgrate                                                         
      endif    
      pgen=0.d0
      rgen=0.d0                                                                 
c General Credit
      if(lawyr.ge.1976.and.lawyr.le.1978) then
          gencr=max(35.*exemps,min(180.0d0,.02*taxinc))                                                               
      endif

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
c marginal rate on agi changes                                                  
      ragi=rgrate                                                               
c Medical deduction marginal rate                                               
      pdical=0.                                                                 
      rdical=0.                                                                 
      if(lawyr.le.1982.and.edical-hins.gt.0.) then                              
        pdical=1.                                                               
        if(rgrate.gt.0.and.cded.gt.0.and.pira.eq.0) then                        
         rdical=.03*rgrate                                                      
         if(d(48).gt..01*agix) rdical=.04*rgrate                             
        endif                                                                   
      elseif(lawyr.ge.1983.and.edical.gt.0.) then                               
        pdical=1.                                                               
        if(rgrate.gt.0.and.cded.gt.0.and.pira.eq.0) then                        
         rdical=.05*rgrate                                                      
         if(d(48).gt..01*agix) rdical=.06*rgrate                             
        endif                                                                   
      endif                                                                     
c Charitable contributions marginal rate                                        
      rchar=0.                                                                  
      pchar=0.                                                                  
      if(cded.gt.0..and.char.gt.0.and.agi.gt.0.) then                           
        if(d(58).gt..5*agi) then                                             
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
c Disability marginal rate                                                      
      pdisab=0.                                                                 
      rdisab=0.                                                                 
      if(disab.gt.0.and.disab.lt.d(25).and.exagi.gt.0)then                   
         pdisab=1.                                                              
         rdisab=rgrate                                                          
      endif                                                                     
c Casualty marginal rate                                                        
      pcasu = 0.                                                                
      rcasu = 0.                                                                
      if(lawyr.ge.1983.and.d(61)-100.gt..1*agix) pcasu = 1.                  
      if(pcasu.eq.1.) rcasu = .1*rgrate                                         
      rate = rgrate+rira+runemp+rssa+rdical-rchar-rcasu+rdisab                  
      addtax=0.                                                                 
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      garb=0.                                                                   
      garb1=0.                                                                  
      garb2=0.                                                                  
      if (fullcg.gt.0..and.lawyr.le.1978) then                                  
         cg1 = taxinc-capded                                                    
         if (cg1.lt.0.) cg1 = 0.                                                
         call tax77(cg1,sepret,nfile,garb1,cgtx1)                               
         cgtx2 = 0.5*capded                                                     
         cgtx3 = 0.                                                             
         if (capded*2.0.le.50000./sepret) goto 424                              
         subd = d(71)                                                        
         if (subd.lt.50000./sepret) subd = 50000./sepret                        
         if (subd.ge.capded*2.) goto 424                                        
         cgtx2 = 0.25*subd                                                      
         cg3 = taxinc                                                           
         if (capded.gt.taxinc) cg3 = capded                                     
         call tax77(cg3,sepret,nfile,garb,cgtx31)                               
         call tax77(cg1+subd*0.5,sepret,nfile,garb2,cgtx32)                     
         cgtx3 = cgtx31-cgtx32                                                  
424      acgtax = cgtx1+cgtx2+cgtx3                                             
      endif                                                                     
      if(lawyr.eq.1981.and.min(d(70),d(68)+d(70)).gt.0) then           
        cg1 = max(0.0d0,taxy - .4*min(d(70),d(68)+d(70)))              
        call tax79(cg1,sepret,nfile,garb,cgtx1)                                 
        cgtx1 = .9875*cgtx1                                                     
        cgtx2 = .2*min(d(70),d(68)+d(70))                              
        acgtax = cgtx1+cgtx2                                                    
      endif                                                                     
c     Preference income                                                         
      pref = 0.                                                                 
      prfded = 0.                                                               
      prfddy = 0.                                                               
      exded = 0.                                                                
      if (cded.gt.0.) then                                                      
         if (lawyr.le.1978) then                                                
            exded = max(0.0d0,deduc-edical-d(61)-.60*agi)                    
            if (exded.gt.agi*.4) exded = agi*.4                                 
            pref = capded+d(18)+d(81)+d(82)+d(83)+                  
     &             d(84)+d(11)+d(87)+exded                             
            pref = max(0.0d0,pref)                                              
         else                                                                   
            prfded = max(0.0d0,deduc-edical-d(61)-d(50))                  
            prfddy = max(0.0d0,agi-edical-d(61)-d(50))                    
            exded = max(0.0d0,prfded-0.6*prfddy)                                
            pref = max(0.0d0,d(164))                                         
         endif                                                                  
      endif                                                                     
c Maximum tax on earned income                                                  
      etax = -1.                                                                
      if (lawyr.le.1981) then                                                   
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
         if (sepret.eq.2) goto 444                                              
         if (agi.ne.0.) goto 4422                                               
         eratio = 1.0                                                           
         goto 4424                                                              
4422     eratio = min(psinc/agi,1.0d0)                                          
         if (eratio.le.0..or.agi.le.0.) goto 444                                
4424     if(lawyr.ge.1979) then                                                 
            eti = taxy*eratio-pref                                              
         else                                                                   
            eti = taxinc*eratio-pref                                            
         endif                                                                  
         etop = eti - ebot                                                      
         if (etop.le.0.) go to 444                                              
         if (lawyr.le.1978) call tax77(eti,sepret,nfile,z,partax)               
         if (in(lawyr,1979,1981))                                               
     &      call tax79(eti,sepret,nfile,z,partax)                               
         if(lawyr.eq.1981) then                                                 
           etax = .9875*(regtx1-partax+eacc) + .5*etop                          
         else                                                                   
           etax = regtax-partax+eacc + .5*etop                                  
         endif                                                                  
         if(capgn.gt.0.and.lawyr.gt.1981) then                                  
           etax = max(0.0d0,.5*(min(cg1,eti)-ebot))+                            
     &            cgtx2+.9875*(eacc+max(0.0d0,cgtx1-partax))                    
         endif                                                                  
      endif                                                                     
444   continue                                                                  
c                                                                               
c     Income averageing                                                         
c     Data(96): sum of taxinc for base period (4 years previous to 1984)        
c     .3 is equal to 120%/4                                                     
c     .3*d(96) is 120% of average income in base period                      
c     avrinc      is excess of this period income over base                     
c     atax1       is tax on base plus .2 of excess for this year                
c     atax2       is tax on base income                                         
c     4*(atax1-atax2) is tax on excess spread over 4 years                      
      if (d(96).lt.0.) goto 462                                              
      avrinc = taxinc-0.3*d(96)                                              
      if (lawyr.ge.1979) avrinc = taxy-0.3*d(96)                             
      if (avrinc.le.3000.) goto 462                                             
      if (lawyr.le.1978) then                                                   
         call tax77(0.3*d(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax77(0.3*d(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (in(lawyr,1979,1981)) then                                             
         call tax79(0.3*d(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
c Rate Reduction Credit for 1981                                                
         if (lawyr.eq.1981) atax1 = .9875*atax1                                 
         call tax79(0.3*d(96),sepret,nfile,arate2,atax2)                     
c Rate Reduction Credit for 1981                                                
         if (lawyr.eq.1981) atax2 = .9875*atax2                                 
      endif                                                                     
      if (lawyr.eq.1982) then                                                   
         call tax82(0.3*d(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax82(0.3*d(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (lawyr.eq.1983) then                                                   
         call tax83(0.3*d(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax83(0.3*d(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      if (lawyr.ge.1984) then                                                   
         call tax84(0.3*d(96)+0.2*avrinc,sepret,nfile,arate1,atax1)          
         call tax84(0.3*d(96),sepret,nfile,arate2,atax2)                     
      endif                                                                     
      avrtax = 4.*(atax1-atax2)+atax1                                           
      goto 464                                                                  
462   avrtax = -1.                                                              
464   continue                                                                  
c                                                                               
c   Combine alternative taxes -- amended 2/27/98 by Dan Feenberg                
c   Select the lowest among the following 5 alternative taxes                   
c        calt = 0 regtax                                  c(28)            
c        calt = 1 alternative tax on gains     (acgtax)   c(45)            
c        calt = 2 maximum tax on earned income (etax)     c(43)            
c        calt = 3 (1) and (2)                  (altax3)   c(46)            
c        calt = 4 average tax                  (avrtax)   c(47)            
c        calt (combined alternative taxes indicator)      c(48)            
c        altax (combined alternative taxes)               c(50)            
c                                                                               
      altax = regtax                                                            
      calt = 0.                                                                 
      acgsav = 0.                                                               
      if(acgtax.gt.0) then                                                      
c        acgsav = max(0.0d0,regtax-acgtax)                                      
c        altax = regtax - acgsav                                                
         altax = min(acgtax,altax)                                              
         calt = 1                                                               
      endif                                                                     
      if(etax.gt.0) then                                                        
        if(etax.lt.altax) then                                                  
           altax = etax                                                         
           calt = 2                                                             
        endif                                                                   
        if(etax.lt.regtax.and.acgsav.gt.0) then                                 
           altax = etax - acgsav                                                
           calt = 3                                                             
        endif                                                                   
      endif                                                                     
      if(avrtax.gt.-1..and.avrtax.lt.altax) then                                
         altax = avrtax                                                         
         calt = 4                                                               
      endif                                                                     
      taxbc = altax                                                             
      if(lawyr.le.1981.and.int(calt).eq.1.and.acgtax.lt.regtax.                      
     & and.pira.eq.0) rate=garb*100*(1+pdical*.03-pchar*.5+punemp*.5)           
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
      if((int(calt).eq.2.or.int(calt).eq.3).and.agi.gt.0) then                            
         petax=1.                                                               
         retax=100*(regrat-z+.5+(z-.5)*(agi-psinc)*(agi-taxinc)/                
     &(agi*agi))                                                                
         if(int(calt).eq.3)                                                          
     &  retax=retax-100*max(0.0d0,regrat-garb1)                                 
         if(pira.eq.0) rate=retax+pdical*rdical-pchar*.5*retax                  
         if(pira.eq.1.0d0) rate=retax+rira                                      
      endif                                                                     
c Pre-credit wage bracket for state percentage taxes (c(141)).
c Hold the state deduction fixed. Keep the unreduced 1981 rate.
      electrt = regrat
c Save the taxable part of the CSV dividend increment (c(147)).
c Form 4726 may already use the original, unadjusted amount.
      divinc = 0.d0
      if (isexe) then
         if (d(176).eq.x(13)+.001d0.or.d(12).eq.x(13)+.001d0)
     &      divinc=min(.001d0,divall)
      endif
c Schedule X, Y or Z. tax77 returns zero at the zero bracket,
c including when the unfloored income is exactly at its end.
      if (lawyr.le.1978) then
         above = taxy-divinc-zbr
c Allow for cancellation when deducting nearly all of AGI.
         tol=8.d0*spacing(max(abs(agi),deduc))
         if (above.lt.-tol) electrt=0.d0
         if (abs(above).le.tol) electrt=.14d0
      endif
      if (calt.eq.4) then
c IRC 1301. Five times the tax on one fifth of the increment.
         electrt = arate1
      else if (petax.gt.0) then
c IRC 1348. Retax uses taxinc in the personal-service fraction.
c Form 4726 applies it to taxy, including the zero bracket.
         electrt = retax/100.d0
     &      - (z-.5d0)*(agi-psinc)*(taxy-taxinc)/(agi*agi)
c A falling preference raises the personal-service portion.
         if (exded.gt.0) electrt = electrt+.6d0*(.5d0-z)
c Combined Form 4726. In 1978 line 24 can replace the tax
c on ordinary income by the maximum-tax calculation.
         if (calt.eq.3) then
            if (lawyr.eq.1978.and.eti.gt.cg1+zbr) electrt=.5d0
            if (cgtx3.gt.0) electrt=electrt+regrat-garb2
         endif
      else if (calt.eq.1.and.acgtax.lt.regtax) then
         if (lawyr.eq.1981) then
            electrt = garb
         else
c Schedule D. The flat gain slice has no wage slope. Above
c the ceiling, retain the difference of the two schedule rates.
            electrt = garb1
            if (cgtx3.gt.0.and.cg1.gt.0)
     &         electrt = electrt+regrat-garb2
         endif
      endif
c IRC 6428. Save the 1981 reduction on the elected computation
c for states using pre-credit tax (c(145)). Exclude flat taxes.
      red81 = 0.d0
      if (lawyr.eq.1981.and.regtax.gt.0.d0) then
         flat = 0.d0
         if (calt.eq.2) flat=.5d0*etop
         if (calt.eq.1.and.acgtax.lt.regtax) flat=cgtx2
         red81 = (taxbc-flat)*(regtx1-regtax)/regtax
      endif
c Child care credit                                                             
      ncccr = min(2,nfedcare(d))
      if(sepret.eq.2) ncccr=0
      if(lawyr.le.1981) then                                                    
        chmax=2000.*ncccr                                                       
      else                                                                      
        chmax=2400.*ncccr                                                       
      endif                                                                     
      chwage = careearn(d)
      child = min(chmax,chwage,d(64))                                        
      chr = 0.2                                                                 
      if(lawyr.ge.1982) chr =max(.2d0,.3-max((agi-8000.)/200000.,0.0d0))        
      chcr = child*chr
      chcrbc=min(chcr,taxbc)                                                          
c Indicator for Child Care Credit Phaseout                                      
      pchild = 0.                                                               
      rchild=0.                                                                 
      if(child.gt.0) pchild = 1.                                                
      if(chr.gt..2.and.chr.lt..3.and.pchild.eq.1) rchild=child/2000.            
      if(chwage.lt.chmax.and.chwage.lt.d(64).and.pchild.eq.1) then           
       if(chr.lt..3) then                                                       
         rchild=-(rchild+20.)                                                   
       else                                                                     
         rchild=-30.                                                            
       endif                                                                    
      endif                                                                     
c Limits for elderly                                                            
      exagi = agi-10000./sepret                                                 
      if (nfile.ne.2) exagi = agi-7500.                                         
      if (exagi.lt.0.) exagi = 0.                                               
      eldlim = 2500.                                                            
      if (nfile.eq.2) then                                                      
         eldlim = 3750.                                                         
         if (int(d(9)).eq.1) eldlim = 2500.                                  
         if (sepret.eq.2) eldlim = 1875.                                        
      endif                                                                     
      if (lawyr.ge.1984) eldlim = 2.*eldlim                                     
      eldlim = .15*(eldlim-(.5*exagi+d(91)-ssagi))                           
      if (eldlim.lt.0.) eldlim = 0.                                             
      if(ispuf) then 
         elder = min(eldlim,d(32))                                              
      else
         elder=eldlim
      endif 

c     Polical campaign credit                                                   
      canlim = 25.                                                              
      if (lawyr.ge.1979) canlim = 50.                                           
      if (mstat.eq.2) canlim = 2.*canlim                                        
      candid = min(canlim,d(35)/2.)                                          
      if (polcon.eq.0.) candid = min(canlim,(d(65)+d(35))/2.)             
      invest = d(33)                                                         
      jobs = d(37)                                                           
      energy = d(38)                                                         
      if (lawyr.le.1983) then                                                   
         credit = chcr+candid+elder+d(36)+energy+invest+                     
     &            d(34)+jobs+d(40)+gencr                                        
      else                                                                      
         credit = chcr+elder+d(34)+energy+candid+d(40)+invest+jobs        
      endif                                                                     
      crdnoa = credit                                                           
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
c  Marginal rate for elderly credit                                             
      pold=0.                                                                   
      rold=0.                                                                   
      if(taxbc.gt.credit.and.eldlim.gt.0.and.eldlim.lt.d(32).                
     & and.rate.gt.0) then                                                      
        pold=1.                                                                 
        rold=.15*.5*100                                                         
        if(pdisab.gt.0) rold=2*.15*.5*100                                       
      endif                                                                     
      rate=rate+rold+rchild                                                     
      if(taxbc.le.credit) rate=0.                                               
      credit = min(credit,taxbc)                                                
      tax = taxbc-credit                                                        
      taxaft = tax                                                              
c     Earned income credit                                                      
      earncr = 0.                                                               
      peic=0                                                                    
      reic=0.                                                                   
      if(lawyr.ge.1975) then                                                    
        if (lawyr.le.1978) then                                                 
         crmax = 400.                                                           
         ymax = 4000.                                                           
         rtbase = .1                                                            
         rtless = .1                                                            
         amax = 8000.                                                           
        else if (lawyr.ge.1979.and.lawyr.le.1984) then                          
         crmax = 500.                                                           
         ymax = 6000.                                                           
         rtbase = .1                                                            
         rtless = .125                                                          
         amax = 10000.                                                          
        else if (lawyr.ge.1985) then                                            
         crmax = 550.                                                           
         ymax = 6500.                                                           
         rtbase = .11                                                           
         rtless = .1222                                                         
         amax = 11000.                                                          
        endif                                                                   
        if(max(agi,earned).le.amax) then                                        
           earncr =  min(crmax,rtbase*earned)                                   
           if(max(agi,earned).gt.ymax)                                          
     &       earncr = max(0.0d0,earncr - rtless*(max(agi,earned)-ymax))         
        endif                                                                   
        ncr=0                                                                   
        if(earncr.lt.crmax) ncr=1                                               
        if (sepret.eq.2.or.d(8).eq.0.or.d(105).gt.0) earncr=0.            
        if(d(202).lt.0.or.d(197).lt.0.) earncr = 0.                       
        if(earncr.le.0) earncr = 0.                                             
        if(earncr.gt.0..and.earncr.lt.crmax)then                                
          reic=-rtbase                                                          
          peic=1.                                                               
          if((agi.gt.ymax.or.earned.gt.ymax).and.earncr.gt.0) then              
           if(ncr.eq.1)reic=-rtbase+rtless                                      
           if(ncr.eq.0)reic=rtless                                              
           if(agi.gt.earned) then                                               
            if(ncr.eq.1)reic=(-rtbase+rtless)*(1+.5*pssa+.5*punemp)             
            if(ncr.eq.0)reic=rtless*(1+.5*pssa+.5*punemp)                       
           endif                                                                
          endif                                                                 
        endif                                                                   
        reic=reic*100                                                           
        if(credit.lt.taxbc) then                                                
         rate=rate+reic                                                         
        else                                                                    
         rate=reic                                                              
        endif                                                                   
      endif                                                                     
c     Alternative Minimum tax                                                   
      almtax = 0.                                                               
      almrat = 0.                                                               
      addmin = 0.                                                               
      if (lawyr.le.1981) then                                                   
         offset = .5*(tax+d(39)+d(40)+d(42))                           
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if(taxbc.le.chcr + candid + elder + d(38)) then                     
            credm = chcr + candid + elder +d(38)- taxbc                      
         else                                                                   
            credm = 0.                                                          
         endif                                                                  
c        credm  = chcr + candid + elder + d(38)                              
         if(d(155).gt.0)addmin = max(0.0d0,(d(81)-offset)*                
     &    .15-credm)                                                            
         if (lawyr.ge.1979) then                                                
           alminy = agi-amex-excess-zbr+capded+(1.-caprat)*                     
     &                  d(18)+d(116)                                      
           almtax = .1*(max(alminy-20000./sepret,0.0d0))+                       
     &              .1*(max(alminy-60000./sepret,0.0d0))+                       
     &              .05*(max(alminy-100000./sepret,0.0d0))                      
                                                                                
           almtax = max(0.0d0,almtax-d(39)-addmin-tax)                       
           almtax = max(0.0d0,almtax - d(34))                                
           tax = tax+almtax+addmin                                              
           if(almtax.gt.0) then                                                 
              if(alminy.gt.20000/sepret) almrat=.1d0                            
              if(alminy.gt.60000/sepret) almrat=.2d0                            
              if(alminy.gt.100000/sepret) almrat=.25d0                          
           endif                                                                
           rach=0.                                                              
           raed=0.                                                              
           raira=0.                                                             
           if(cded.lt.1.and.taxinc.eq.0.                                        
     & and.((asset.gt.0.and.asset.lt.d(59)+d(60)).or.                     
     & d(58).gt..5*agi.and.agi.gt.0)) rach=-.5*almrat                        
           if(pdical.eq.1.and.cded.lt.1.and.taxinc.eq.0) then                   
              raed=.03*almrat                                                   
              if(d(48).gt..01*agix) raed=.04*almrat                          
           endif                                                                
c          if(iralim.gt.0.and.taxinc.eq.0) raira=-almrat                        
           almrat=almrat+rach+raed+raira                                        
         else                                                                   
           tax = tax+addmin                                                     
         endif                                                                  
         if(addmin.gt.0.and.d(81).gt.offset.and.                             
     &  offset.gt.10000/sepret) rate=rate*(1-.15*.5)                            
      endif                                                                     
      if (lawyr.eq.1982) then                                                   
         offset = .5*(tax+d(39)+d(40)+d(42))                           
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if(taxbc.le.chcr + candid + elder + d(38)) then                     
            credm = chcr + candid + elder +d(38)- taxbc                      
         else                                                                   
            credm = 0.                                                          
         endif   
c         credm = chcr+candid+elder+d(38)                                    
         if(d(155).gt.0) then                                                
          addmin = max(0.0d0,(d(81)-offset)*.15)                             
          addmin = max(0.0d0,addmin - min(.15*d(116),addmin))                
          addmin = max(0.0d0,addmin-credm)                                      
          if(addmin.gt.0.and.d(81).gt.offset.and.                            
     &  offset.gt.10000/sepret) rate=rate*(1-.15*.5)                            
         endif                                                                  
         tax = tax+addmin                                                       
         alminy = agi - excess - zbr - amex + capded + exded                    
         almtax = .1*(max(alminy-20000./sepret,0.0d0))+                         
     &            .1*(max(alminy-60000./sepret,0.0d0))                          
         almtax=max(0.0d0,almtax-taxaft-addmin-d(39))                        
         tax=tax+almtax                                                         
         almr=0.                                                                
         if(almtax.gt.0..and.alminy.gt.20000/sepret) almr=.1                    
         if(almtax.gt.0..and.alminy.gt.60000/sepret) almr=.2                    
         pexc = 0.                                                              
         if(excess.gt.0) pexc = 1.                                              
         pexded=0.                                                              
         if(exded.gt.0.and.prfddy.gt.0) pexded = 1.                             
         almrat=almr*(1-pexc*(pchar*.5-pdical*.03)                              
     &         +pexded*(pchar*.5-.6*(1+pdical*.03)))                            
         if(zbr.gt.0)  almrat=almrat-almr*(1+pdical*.03)                        
      endif                                                                     
      if (lawyr.ge.1983) then                                                   
         if(mstat.eq.1.or.mstat.eq.4.or.mstat.eq.7) then                        
          offset = 30000.                                                       
         else                                                                   
          offset = 40000./sepret                                                
         endif                                                                  
         if(cded.gt.0) then                                                     
           prfded = max(0.0d0,edical-.05*agix)+char+d(61)+d(116)          
         else                                                                   
           prfded = d(116)                                                   
           if(lawyr.eq.1986) prfded = charni+d(116)                          
         endif                                                                  
         pref = capded+d(81)+(1.-caprat)*max(0.0d0,d(18))                 
         if(fullcg.lt.0) pref = fullcg-capgn+d(81)+                          
     & (1.-caprat)*max(0.0d0,d(18))                                          
         alminy = max(0.0d0,agi-prfded+pref)                                    
         almtax = .2*max(0.0d0,alminy-offset)                                   
         if(almtax.gt.0) almrat=.2d0                                            
         if(cded.lt.1.and.zbr.gt.0) almrat = 0.                                 
         if ((almtax-d(34)).gt.tax.and.almtax.gt.0.) then                    
            tax = almtax -min(almtax,d(34))                                  
         endif                                                                  
      endif                                                                     
      if(lawyr.ge.1983) almtax = max(0.0d0,tax-taxaft)                          
c Direct tentative minimum tax bracket (c(142)), before
c zero-bracket and credit adjustments to the federal rate.
      amtrt = 0.d0
      amtbc = 0.d0
      if (almtax.gt.0.) then
c Save tentative tax before credits for states (c(146)).
c The dividend increment also reaches the state deduction
c on the next pass. Remove its taxable part before the lookup.
         amtinc=alminy-divinc
c Allow for cancellation of large gains against losses.
         tol=8.d0*spacing(max(abs(agi),abs(alminy),capded))
         if (in(lawyr,1981,1982)) then
c Form 6251. Use gross tax before the Part II credit limit.
c Keep all bands in double precision for deduction feedback.
            if (lawyr.eq.1982.and.exded.gt.0)
     &         amtinc=amtinc+.6d0*min(divinc,prfddy)
            amtbc=.1d0*(max(0.d0,amtinc-20000.d0/sepret)
     &                 +max(0.d0,amtinc-60000.d0/sepret))
            if (lawyr.eq.1981)
     &         amtbc=amtbc+.05d0*max(0.d0,amtinc-100000.d0/sepret)
         else
c Reverse the actual Form 6251 offsets before subtracting EITC.
            amtbc=tax+d(34)
            if (lawyr.le.1980) amtbc=amtbc+d(39)
         endif
         amtrt = .20d0
c At a break use the rate on the next dollar.
         if (lawyr.le.1982.and.amtinc.lt.60000.d0/sepret)
     &      amtrt=.10d0
         if (lawyr.le.1981.and.amtinc.ge.100000.d0/sepret)
     &      amtrt=.25d0
c ERTA sec. 102(b), as corrected by PL 97-448 sec. 101(aa).
c Form 6251 lines 22-27. At equality take the lower slope.
         if (lawyr.eq.1981.and.capded.gt.0.and.amtrt.eq..25d0) then
            ordinary=amtinc-capded/.6d0
            capamt=.2d0*min(amtinc,capded/.6d0)
     &         +.1d0*max(0.d0,ordinary-20000.d0/sepret)
     &         +.1d0*max(0.d0,ordinary-60000.d0/sepret)
     &         +.05d0*max(0.d0,ordinary-100000.d0/sepret)
            if (capamt.le.amtbc+tol) then
               amtbc=min(amtbc,capamt)
               amtrt=0.d0
               if (ordinary+tol.ge.20000.d0/sepret) amtrt=.1d0
               if (ordinary+tol.ge.60000.d0/sepret.or.
     &             ordinary.lt.-tol) amtrt=.2d0
               if (ordinary+tol.ge.100000.d0/sepret) amtrt=.25d0
            endif
         endif
c IRC 55, 57. Above the adjusted itemized deduction threshold
c each extra dollar cuts the preference by sixty cents.
         if (lawyr.le.1982.and.exded.gt.0) then
c With a positive preference, deduc-prfded is the excluded
c amount. prfddy floors negative adjusted AGI to zero.
            if (agi-divinc+tol.ge.deduc-prfded) amtrt=.4d0*amtrt
         endif
      endif
      palm=0                                                                    
      ralm=0.                                                                   
      if(almtax.gt.0) palm= 1                                                   
      if(palm.gt.0.) then                                                       
        ralm=almrat*(1+.5*pssa)*100                                             
        if(punemp+pssa.le.0.and.pira.gt.0.and.pchar+pdical.le.0..and.           
     &   cded.gt.0) ralm=0.                                                     
        rate=ralm+reic                                                          
        if(zbr.gt.0.and.lawyr.lt.1982)then                                      
              rate=0.                                                           
              if(peic.eq.1) rate=reic                                           
        endif                                                                   
        if(zbr.eq.0)rate=ralm+reic                                              
        if(cded.gt.0.and.char.gt.0.and.agi.gt.0.and.lawyr.ne.1982)then          
         if(d(58).gt..5*agi)  rate=.5*rate                                   
         if(d(58).lt..5*agi.and.                                             
     &      (.5*agi.lt.d(59)+d(60).or.                                    
     &        (unchar.lt.d(59)+d(60).and.unchar.gt.0.)))                  
     &     rate=.5*rate                                                         
        endif                                                                   
      endif                                                                     
      if(palm.gt.0.and.cded.gt.0..and.pdical.gt.0.and.agi.gt.0.) then           
          if(lawyr.ge.1983) then                                                
             if(d(48).lt..01*agix) rate=rate*(1+.05)                         
             if(d(48).gt..01*agix) rate=rate*(1+.06)                         
          else                                                                  
             if(d(48).lt..01*agix) rate=rate*(1+.03)                         
             if(d(48).gt..01*agix) rate=rate*(1+.04)                         
          endif                                                                 
      endif                                                                     
      if(palm.gt.0.and.pira.gt.0) rate=reic                                     
      if(palm.gt.0.and.punemp.gt.0.and.agi.gt.0.) rate=1.5*ralm                 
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
