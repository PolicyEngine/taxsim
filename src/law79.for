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
      double precision min77,cr77(5)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension ebs(1977:1981),ebm(1977:1981),ebh(1977:1981),                   
     & ebsep(1977:1981)                                                         
      dimension eas(1977:1981),eam(1977:1981),eah(1977:1981),                   
     & easep(1977:1981)                                                         
      logical in,eok2,eok3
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
     &electrt,amtrt,red81,c144,reldri,amtbc,c147,c148,c149,c150,
     &c151,c152,c153,c154,taxnoa,c156,c157,c158,c159,c160,                      
     &c161,c162,c163,c164,c165,c166,c167,c168,c169,c170,                        
     &c171,c172,c173,c174,c175,chcrbc,zbrst,comadd(26),child,
     &comnadd1(25),schedmed,ungift,comnadd2(8),eldallow,tail(15)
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
      div = d(176)+d(177)
      if(div.le.0.d0) div = d(12)
c Remove the CLI offset before the exclusion on every pass.
c Option 49 can already have removed dividends entirely.
      if(.not.ispuf.and.div.gt.0.d0) div = div-.001d0
      if(lawyr.eq.1981) then
         divexc = 200.d0
         if(mstat.eq.2) divexc = 400.d0
         div = div+ints
         ints = 0.d0
      else if(lawyr.eq.1979.and.ispuf) then
         divexc = d(13)
      else
         divexc = 100.d0
         if(mstat.eq.2) divexc = 200.d0
      endif
      divall = max(0.d0,div-divexc)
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
         cgnet = min(max(0.d0,d(70)),fullcg)
         capded = caprat*cgnet
         capgn = fullcg-capded                                                  
      else                                                                      
         if (d(68).ge.0.) capgn = .5*fullcg                                  
         if (d(70).ge.0.) capgn = fullcg                                     
         if (d(68).lt.0..and.d(70).lt.0.)                                 
     &      capgn = d(68)+.5*d(70)                                        
         capgn = max(-clslim,capgn)                                             
         cgnet = 0.d0
         capded = 0.d0
      endif                                                                     
c                                                                               
c     Adjustments                                                               
c                                                                               
      kghmax = 7500.                                                            
      if (in(lawyr,1982,1983)) kghmax = 15000.                                  
      if (lawyr.ge.1984) kghmax = 30000.                                        
c Schedule C profits and losses enter both retirement limits and
c total income through d17. S corporation income stays separate.
      d17 = d(17)+d(211)+d(214)+d(212)+d(215)
      bus = d17+max(0.0d0,d(75))+max(0.0d0,d(79))+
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
      preagi = divall+capgn+schede+d(11)+ints+d17+d(18)+
     &            d(19)+d(20)+d(21)+d(22)+d(23)+                 
     &            d(24)-(ira+d(26)+d(27)+keogh+d(30)-               
     &            d(62))+d(72)+d(213)+d(224)
      disab = d(25)                                                          
      exagi = preagi-15000.                                                     
      if (exagi.lt.0.) exagi = 0.                                               
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      if (disab.gt.dislim) disab = dislim                                       
c                                                                               
c Schedule W takes up to $30,000 of the lower earner's wages
c and net self-employment income, as on Form 2441. At a tie
c another dollar of primary wages leaves the deduction unchanged.
      twoded = 0.
      dtwo = 0.
      if (lawyr.ge.1982.and.mstat.eq.2) then
         twopct = .1d0
         if(lawyr.eq.1982) twopct = .05d0
         primary = d(85)+d(17)-d(216)+d(211)+d(212)
         spouse = d(86)+d(216)+d(214)+d(215)
         twoded = twopct*min(30000.d0,careearn(d))
         if(primary.ge.0.d0.and.primary.lt.min(spouse,30000.d0))
     &      dtwo = twopct
      endif
      adjust = disab+ira+d(26)+d(27)+keogh+d(30)+d(62)+             
     &      twoded                                                              
c                                                                               
      ti = divall+schede+d(11)+ints+d17+((1.-caprat)*                   
     &     d(18))+d(19)+d(20)+d(21)+d(22)+                
     &     d(23)+d(24)+d(72)+d(213)+d(224)
c Treat active businesses as services unless separately identified
c as S corporation income. No capital share is supplied.
c The earned income credit excludes alimony and passive rents.
      earned = max(0.d0,d(11)+d17)
      cglim = min(clslim,max(ti,0.0d0))
      cgtol = 64.d0*epsilon(1.d0)*(abs(d(68))+abs(d(70))+abs(ti))
      if (capgn.lt.0.d0) then
         if (-capgn.ge.cglim-cgtol) then
            capgn = -cglim
         else
            capgn = -min(-capgn,max(ti,0.0d0))
         endif
      endif
      unearn = ti-earned+capgn                                                  
      agi = ti-adjust+capgn
c Section 85 tests unemployment without the section 221
c deduction or the former section 105(d) exclusion.
      uxemp = uxemp1(max(1,mstat))
      if (lawyr.ge.1982) uxemp = uxemp2(max(1,mstat))
      uibase = d(82)+agi+twoded
      if(lawyr.le.1983) uibase = uibase+disab
      untax = min(.5d0*max(uibase-uxemp,0.d0),d(82))
      if (lawyr.le.1978) untax = 0.
      punemp = 0.
      if(lawyr.ge.1979.and.uibase.ge.uxemp.and.
     &   untax.lt.d(82)) punemp = 1.
      agi = agi+untax
c
c     Ssa in agi                                                                
c                                                                               
      ssagi = 0.                                                                
      ssa = max(0.0d0,d(91))                                                 
      ssbase = 0.
      dss = 0.
      if (lawyr.ge.1984.and.ssa.gt.0.) then                                     
         ssbase = agi+.5*ssa+twoded                                             
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)                         
         if(extnd(17).ne.0.0d0) ssexcl =                                        
     &    filing(mstat,25000.,32000.,25000.,0.)*xndxa(lawyr)/xndxa(1984)        
         if(ssbase.ge.ssexcl.and.ssbase.lt.ssexcl+ssa) dss=.5d0
         ssbase = max(0.0d0,ssbase-ssexcl)
         ssagi = min(.5*ssa,.5*ssbase)                                          
         agi = agi+ssagi                                                        
      endif                                                                     
c Dollar scale of federal AGI, shared with the state cutoffs.
c nlaw starts c(166) with the components of retained totals.
c Use effective amounts after option 49 for the other inputs.
c Keep offsetting gains separate unless the loss limit binds.
c Only the allowed loss then reaches AGI and the share midpoint.
      cgscale = abs(d(68))+abs(d(70))
      if (fullcg.lt.0.d0.and.-capgn.ge.cglim-cgtol)
     &   cgscale = abs(capgn)
      if (lawyr.eq.1981) then
c Exclude 1981 interest/dividends eliminated by the zero floor.
         if (divall.gt.0.d0)
     &      c166 = c166+abs(div-d(14))+abs(d(14))
      else
         if (divall.gt.0.d0) c166 = c166+abs(div)
         c166 = c166+abs(d(14))
      endif
      c166 = c166+cgscale
     &   +sum(abs(d(18:24)))+abs(disab)+abs(ira)+abs(keogh)
     &   +abs(d(26))+abs(d(27))+abs(d(30))+abs(d(62))
     &   +sum(abs(d(72:78)))+sum(abs(d(213:215)))+abs(d(224))
      if (ispuf.and.lawyr.eq.1979) c166=c166+abs(d(13))
      if (extnd(89).le.0.d0.or.int(extnd(49)).eq.79)
     &   c166=c166+abs(d(79))+abs(d(211))+abs(d(212))
      if (lawyr.ge.1979) c166=c166+abs(d(82))
      if (lawyr.ge.1984) c166=c166+abs(ssa)
      if (int(extnd(49)).eq.11) c166=c166+abs(twoded)
c Itemized deductions                                                           
      agix = max(0.0d0,agi)                                                     
c Medical                                                                       
c Schedule A medical floors. Single precision can move a tie
c in the Form 6251 preference even with whole-dollar expenses.
      drugs = d(48)-.01d0*agix
      if (drugs.lt.0.) drugs = 0.                                               
      hins = .5*d(47)                                                        
      if (hins.gt.150.) hins = 150.                                             
      if (lawyr.le.1982) edical = drugs+d(47)-hins+d(49)-.03d0*agix
      if (lawyr.ge.1983) edical = drugs+d(47)+d(49)-.05*agix              
      if (edical.lt.0.) edical = 0.                                             
      if (lawyr.le.1982) edical = edical+hins                                   
      schedmed = edical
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
c Section 163(d) as amended by the Tax Reform Act of 1976.
      portfolio=pre87income(d,divall,ints,lawyr)
      dedint=d(56)+min(d(57),10000d0/sepret+portfolio)
      deduc = edical+polcon+d(50)+d(51)+d(52)+
     &            d(53)+d(54)+d(55)+dedint+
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
      ungift = 0d0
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
c D.C. and Kentucky can itemize full allowable gifts even
c when federal nonitemizers get only a share.
          if(int(abs(d(6))).eq.18.or.(int(abs(d(6))).eq.9.and.
     &       lawyr+int(extnd(79)).lt.1989)) deducp=deduc+char
c A state itemizer can still deduct these gifts when the
c 1982-86 federal return takes the nonitemizer allowance.
          ungift = char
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
         ungift = char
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
      rgrate = regrat*100
c The 1981 rate reduction credit is 1.25% of regular tax.
      regtx1 = regtax
      if (lawyr.eq.1981) then
         regtax = .9875d0*regtax
         rgrate = .9875d0*rgrate
      endif
      tax = regtax
c SS benefits marginal rate                                                     
      pssa=0.                                                                   
      rssa=0.                                                                   
      if(ssagi.gt.0.and.ssa.gt.ssbase.and.                                      
     &agi+.5*ssa+twoded.gt.filing(mstat,25000.,32000.,25000.,0.)) then          
        pssa=1.                                                                 
        rssa=.5*rgrate                                                          
      endif                                                                     
c IRA marginal rate                                                             
      rira=0.                                                                   
      pira=0.                                                                   
      if(d(11)+busnet.lt.iramax.and.d(29).gt.iralim) then
         pira=1.                                                                
         rira = -rgrate                                                         
      endif    
c Reg. 1.42A-1(a)(2), (b)(2). Taxinc already excludes the
c zero bracket. Separate returns get only $35 per exemption.
      if (lawyr.le.1978) gencr = general77(taxinc,exemps,sepret)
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
      if(dislim.gt.0.and.d(25).ge.dislim.and.preagi.ge.15000)then
         pdisab=1.                                                              
         rdisab=rgrate                                                          
      endif                                                                     
c Casualty marginal rate                                                        
      pcasu = 0.                                                                
      rcasu = 0.                                                                
      if(lawyr.ge.1983.and.d(61)-100.gt..1*agix) pcasu = 1.                  
      if(pcasu.eq.1.) rcasu = .1*rgrate                                         
c Both benefit tests precede Schedule W. A dollar earned by
c the lower earner can add 50 cents of taxable unemployment
c while increasing the two-earner deduction by 5 or 10 cents.
      dagi = 1.d0-pira
      dui = .5d0*punemp*dagi
      runemp = rgrate*dui
      dagi = dagi*(1.d0+pdisab)+dui
      dss = dss*dagi
      rssa = rgrate*dss
      dagi = dagi+dss-dtwo
      rate = dagi*rgrate+rdical-rchar-rcasu
      addtax=0.                                                                 
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      cg1 = 0.d0
      cg3 = 0.d0
      cgfirst = 0.d0
      cgtx1 = 0.d0
      cgtx2 = 0.d0
      cgtx3 = 0.d0
      garb=0.                                                                   
      garb1=0.                                                                  
      garb2=0.
c Schedule D and Form 4726 lines 16-27/28.  Only the taxable part
c comes off taxable income.  The 25% rate applies to the first
c $50,000 of net long-term gain, before the section 1202 deduction.
c d(18) is a gross distribution outside Schedule D.
      cgnet = cgnet+max(0.d0,d(18))
      cgded = capded+caprat*max(0.d0,d(18))
      if (cgnet.gt.0.and.lawyr.le.1978) then
         cg1 = taxinc-(cgnet-cgded)
         call tax77(max(0.d0,cg1),sepret,nfile,garb1,cgtx1)
         cgfirst = min(cgnet,50000.d0/sepret)
         cgtx2 = .25d0*cgfirst
         cgtx3 = 0.d0
c The full schedule rate for large gains is already in regrat.
         if (2.d0*capded.gt.max(50000.d0/sepret,d(71))) garb = regrat
         if (cgnet.gt.cgfirst) then
            cg3 = max(0.d0,cg1+cgfirst*(1.d0-caprat))
            call tax77(cg3,sepret,nfile,garb2,cgtx32)
            cgtx3 = regtax-cgtx32
         endif
         acgtax = cgtx1+cgtx2+cgtx3
      endif
      if(lawyr.eq.1981.and.min(d(70),d(68)+d(70)).gt.0) then           
        cg1 = max(0.d0,taxy-.4d0*min(d(70),d(68)+d(70)))
        call tax79(cg1,sepret,nfile,garb,cgtx1)                                 
        cgtx1 = .9875d0*cgtx1
        cgtx2 = .2d0*min(d(70),d(68)+d(70))
        acgtax = cgtx1+cgtx2                                                    
      endif                                                                     
c Section 57.  Only the adjusted itemized deduction depends
c on itemizing.  Wages and unemployment are not preferences.
c c(169) carries the dollar scale of c(36). Only include
c deductions when they enter the preference.
      c169 = 0.d0
      c170 = 0.d0
      pref = 0.d0
      prfddy = 0.d0
      exded = 0.d0
      if (lawyr.le.1978) then
c Form 4625 lines 1(a), 1(k) and 2.  d(81), when reported, is
c already the total.  CSV returns supply the components instead.
         if (cded.gt.0.) exded = max(0.d0,
     &      min(agi,deduc-edical-casu)-.6d0*agix)
         pref = cgded+exded
         c169=abs(d(68))+abs(d(70))+abs(d(18))
         if (exded.gt.0.d0) then
            c169=c166
c Form 4625 caps eligible deductions at AGI.
            if (deduc-edical-casu.lt.agi)
     &         c169=c169+abs(edical)+abs(casu)+abs(polcon)
     &               +abs(char)+sum(abs(d(50:57)))
     &               +abs(d(63))+abs(d(66))
         endif
         if (d(81).gt.0.) then
            pref = d(81)
            c169 = pref
         endif
      else if (lawyr.le.1982) then
c Form 6251 line 4a excludes taxes, medical and casualty deductions
c from both amounts.  Line 4b adds capital gains separately.
         if (cded.gt.0.) then
            excl = edical+casu+d(50)+d(51)+d(52)+d(54)+d(55)
c CSV otheritem pools taxes, medical and miscellaneous expenses.
c Assume taxes or medical here and interest in mortgage. The CSV
c has no separate amounts for the other uses of either field.
            if (.not.ispuf) excl = excl+d(66)
c Sum the included items directly. Subtracting large excluded
c taxes from total deductions loses precision even when the
c reduced AGI has already reached its floor.
            prfded = d(53)+d(56)+d(57)+d(63)+char
            if (ispuf) prfded=prfded+d(66)
            prfded = max(0.d0,prfded)
c New York adjusts the excluded taxes before applying this floor.
            c168 = agi-excl
            prfddy = max(0.d0,c168)
            exded = max(0.d0,prfded-.6d0*prfddy)
         endif
c Oregon includes Form 6251 line 4b. Only short-term losses
c can reduce the gain. Use inputs before nlaw restores option 49.
         cgscale=max(0.d0,d(18))
         if (capded.gt.0.d0) cgscale=cgscale+d(70)+max(0.d0,-d(68))
c Form 4726 line 8 excludes gains even for a reported total.
         if (lawyr.le.1981.and.d(164).gt.0.d0) then
            pref=d(164)
            pscale=pref
         else
            if (lawyr.le.1981) pref=exded+max(0.d0,d(81))
            pscale=max(0.d0,d(81))
            if (exded.gt.0.d0) then
               pscale=pscale+abs(d(53))+abs(d(56))+abs(d(57))
     &              +abs(d(63))+abs(char)
               if (ispuf) pscale=pscale+abs(d(66))
               if (prfddy.gt.0.d0) then
c The scale of AGI already includes the gain inputs.
                  cgscale=0.d0
                  pscale=pscale+c166+abs(edical)+abs(casu)
     &                 +abs(d(50))+abs(d(51))+abs(d(52))
     &                 +abs(d(54))+abs(d(55))
                  if (.not.ispuf) pscale=pscale+abs(d(66))
               endif
            endif
         endif
c Keep the federal scale unchanged. Oregon uses both through 1982.
         if (lawyr.le.1981) c169=pscale
         c170=pscale+cgscale
      endif
c Maximum tax on personal service income
      etax = -1.
      etop = -1.d0
      eti = 0.d0
      eacc = 0.d0
      eratio = 0.d0
      rawps = 0.d0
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
c IRC 1348, Reg. 1.1348-3. Taxable alimony enters AGI but is
c not personal service income on Form 4726. Negative d(21)
c amounts are adjustments, not alimony.
         psinc = max(0.d0,earned-max(0.d0,d(21)))+max(0.d0,d(75))
     &           +d(20)+d(72)-d(138)
         rawps = psinc
         if(agi.gt.0) psinc = twn(psinc,0.0d0,agi)                              
         if (sepret.eq.2.or.agi.le.0.or.psinc.le.0.) goto 444
c Keep the share continuous in 1977 and in default mode; under
c option 88 from 1978, round to 0.01% on Form 4726 (line 3 in 1978,
c line 5 in 1979-81).
         eratio = psinc/agi
         if (lawyr.ge.1978.and.int(extnd(88)).gt.0) then
c Gains and taxable unemployment can leave fractions of a cent.
c Test the midpoint in dollars, allowing for cancellation in AGI
c and service income. Keep both wages and both SE amounts separate.
            pscale = c166+abs(d(138))
            ptol = 64.d0*epsilon(1.d0)*pscale
            units = aint(10000.d0*eratio)
            if (units.lt.10000.d0.and.
     &          psinc-(units+.5d0)*agi/10000.d0.ge.-ptol)
     &         units = units+1.d0
            eratio = units/10000.d0
         endif
c Form 4726 lines 3-7.  The 1978 60% deduction assumes sales
c after October 31.  Exclude it here (PL 95-600 sec. 441),
c but retain it on Form 4625.  No minimum-tax floor applies here.
         pspref = pref
         if (lawyr.eq.1978) then
            pspref = max(0.d0,pref-cgded)
         endif
c Line 4 includes the zero bracket.  Only tax77's lookup omits it.
         eti = taxy*eratio-pspref
         etop = eti - ebot
         if (etop.le.0.) go to 444
         if (lawyr.le.1978)
     &      call tax77(eti-zbr,sepret,nfile,z,partax)
         if (in(lawyr,1979,1981))                                               
     &      call tax79(eti,sepret,nfile,z,partax)                               
         if(lawyr.eq.1981) then                                                 
           etax = .9875d0*(regtx1-partax+eacc) + .5*etop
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
         if (lawyr.eq.1981) atax1 = .9875d0*atax1
         call tax79(0.3*d(96),sepret,nfile,arate2,atax2)                     
c Rate Reduction Credit for 1981                                                
         if (lawyr.eq.1981) atax2 = .9875d0*atax2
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
      acgraw = -1.d0
      if(acgtax.gt.0) then                                                      
c Form 4726 line 27 (1977) or 28 (1978) combines both savings.
c In 1978 line 24 limits the tax removed if line 7 exceeds 18.
         if (lawyr.le.1978.and.etax.gt.0.) then
            acgraw = regtax-acgtax
            if (lawyr.eq.1978.and.eti.gt.cg1+zbr) then
               acgraw = regtax-partax+.5d0*(eti-cg1-zbr)
     &                  -cgtx2-cgtx3
            endif
            acgsav = max(0.d0,acgraw)
         endif
         altax = min(acgtax,altax)                                              
         calt = 1                                                               
      endif                                                                     
      if(etax.gt.0) then                                                        
        if(etax.lt.altax) then                                                  
           altax = etax                                                         
           calt = 2                                                             
        endif                                                                   
        if(etax-acgsav.lt.altax) then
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
c Form 4726 uses the full taxable income, including the zero
c bracket. From 1978 under option 88 the rounded service share is
c fixed within each step; in 1977 and default mode it varies.
         dservice=eratio
         if(lawyr.eq.1977.or.int(extnd(88)).le.0)
     &      dservice=1d0-(agi-psinc)*(agi-taxy)/(agi*agi)
c In 1981 lines 17-20 reduce only the schedule portion.
         schedrate=regrat-z*dservice
         if(lawyr.eq.1981) schedrate=.9875d0*schedrate
         retax=100d0*(schedrate+.5d0*dservice)
         if(int(calt).eq.3) then
            dcgtx3=0d0
            if(cgnet.gt.cgfirst) then
               dcgtx3=regrat
               if(cg3.gt.0d0) dcgtx3=regrat-garb2
            endif
            if(lawyr.eq.1978.and.eti.gt.cg1+zbr) then
c Line 24 cap: altax = eacc + .5*(cg1+zbr-ebot) + cgtx2 + cgtx3.
               retax=100d0*(.5d0+dcgtx3)
            else
               dcgtx1=0d0
               if(cg1.gt.0d0) dcgtx1=garb1
               retax=retax-100d0*(regrat-dcgtx1-dcgtx3)
            endif
         endif
         if(pira.eq.0) rate=retax+pdical*rdical-pchar*.5*retax                  
         if(pira.eq.1.0d0) rate=retax+rira                                      
      endif                                                                     
c Pre-credit wage bracket for state percentage taxes (c(141)) and
c IRC 6428 1981 reduction (c(143)). Hold the state deduction fixed.
c Among all federal computations tied within ttol of altax (including
c Form 4726 / combined Form 4726 entering at etop == 0), pick the one
c with the lowest right-hand federal wage slope so v41 and red81 match
c the next wage dollar without boundary cliffs.
      tscale = max(c166+abs(deduc)+abs(exemps)+abs(zbr),1.d0)
      ttol = 64.d0*epsilon(1.d0)*tscale
      r81fac = 1.d0
      if (lawyr.eq.1981.and.regtx1.gt.0.d0) r81fac = regtax/regtx1
      if (lawyr.le.1978) then
         call tax77(taxy-zbr+ttol,sepret,nfile,regup,tdum)
      else if (in(lawyr,1979,1981)) then
         call tax79(taxy+ttol,sepret,nfile,regup,tdum)
      else if (lawyr.eq.1982) then
         call tax82(taxy+ttol,sepret,nfile,regup,tdum)
      else if (lawyr.eq.1983) then
         call tax83(taxy+ttol,sepret,nfile,regup,tdum)
      else
         call tax84(taxy+ttol,sepret,nfile,regup,tdum)
      endif
      bfedrt = 1.d9
      electrt = regup
      flat = 0.d0
c Candidate 0: regular schedule.
      if (regtax.le.altax+ttol) then
         bfedrt = r81fac*regup
         electrt = regup
         flat = 0.d0
      endif
c Candidate 1: Schedule D alternative tax on gains (1977-78, 1981).
      schdrt = regup
      g1up = regup
      g2up = regup
      if (lawyr.le.1981.and.acgtax.gt.0.d0) then
         if (lawyr.eq.1981) then
            call tax79(cg1+ttol,sepret,nfile,schdrt,tdum)
         else
            call tax77(max(0.d0,cg1)+ttol,sepret,nfile,g1up,tdum)
            if (cg1.lt.-ttol) g1up = 0.d0
            schdrt = g1up
            if (cgtx3.gt.0.d0) then
               call tax77(cg3+ttol,sepret,nfile,g2up,tdum)
               if (cg1+cgfirst*(1.d0-caprat).lt.-ttol) g2up = 0.d0
               schdrt = schdrt+regup-g2up
            endif
         endif
         if (acgtax.le.altax+ttol.and.r81fac*schdrt.lt.bfedrt) then
            bfedrt = r81fac*schdrt
            electrt = schdrt
            flat = 0.d0
            if (lawyr.eq.1981) flat = cgtx2
         endif
      endif
c Candidates 2 and 3: Form 4726 max tax and 1977-78 combined Form 4726.
      if (lawyr.le.1981.and.sepret.ne.2.and.agi.gt.0.d0.and.
     &    psinc.gt.0.d0.and.(etax.gt.0.d0.or.abs(etop).le.ttol)) then
         if (lawyr.le.1978) then
            call tax77(eti-zbr+ttol,sepret,nfile,zup,tdum)
         else
            call tax79(eti+ttol,sepret,nfile,zup,tdum)
         endif
         dpsinc = 0.d0
         if (d(11)+d17-max(0.d0,d(21)).ge.-ttol) dpsinc = 1.d0
         deti = eratio
         if (lawyr.eq.1977.or.int(extnd(88)).le.0) then
            if (rawps.le.agi+ttol)
     &         deti = deti+taxy*(dpsinc*agi-psinc)/(agi*agi)
         endif
         if (exded.gt.ttol) then
            if (lawyr.le.1978.and.d(81).le.0.d0) then
               deti = deti+.6d0
            else if (lawyr.ge.1979.and.d(164).le.0.d0.and.
     &               prfddy.gt.0.d0) then
               deti = deti+.6d0
            endif
         endif
         etaxrt = regup-(zup-.5d0)*deti
         efedrt = r81fac*(regup-zup*deti)+.5d0*deti
         eok2 = (etax.gt.0.d0.and.etax.le.altax+ttol).or.
     &          (etax.le.0.d0.and.deti.gt.0.d0.and.
     &           regtax.le.altax+ttol)
         if (eok2.and.efedrt.lt.bfedrt) then
            bfedrt = efedrt
            electrt = etaxrt
            flat = 0.d0
            if (lawyr.eq.1981) flat = .5d0*max(0.d0,etop)
         endif
         if (lawyr.le.1978.and.acgtax.gt.0.d0) then
            if (etax.gt.0.d0) then
               eok3 = acgraw.ge.-ttol.and.etax-acgsav.le.altax+ttol
            else
               acgraw = regtax-acgtax
               if (lawyr.eq.1978.and.eti.gt.cg1+zbr) then
                  acgraw = regtax-eacc+.5d0*(eti-cg1-zbr)
     &                     -cgtx2-cgtx3
               endif
               alt3v = regtax-max(0.d0,acgraw)
               eok3 = deti.gt.0.d0.and.acgraw.ge.-ttol.and.
     &                alt3v.le.altax+ttol
            endif
            if (eok3) then
               alt3rt = etaxrt-max(0.d0,regup-g1up)
               if (lawyr.eq.1978.and.(eti.gt.cg1+zbr+ttol.or.
     &             (abs(eti-cg1-zbr).le.ttol.and.deti.gt.1.d0)))
     &            alt3rt = .5d0
               if (cgtx3.gt.0.d0) alt3rt = alt3rt+regup-g2up
               if (alt3rt.lt.bfedrt) then
                  bfedrt = alt3rt
                  electrt = alt3rt
                  flat = 0.d0
               endif
            endif
         endif
      endif
c Candidate 4: income averaging (IRC 1301).
      if (avrtax.gt.-1.d0.and.avrtax.le.altax+ttol) then
         if (lawyr.le.1978) then
            call tax77(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nfile,
     &                 avrrt,tdum)
         else if (in(lawyr,1979,1981)) then
            call tax79(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nfile,
     &                 avrrt,tdum)
         else if (lawyr.eq.1982) then
            call tax82(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nfile,
     &                 avrrt,tdum)
         else if (lawyr.eq.1983) then
            call tax83(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nfile,
     &                 avrrt,tdum)
         else
            call tax84(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nfile,
     &                 avrrt,tdum)
         endif
         if (r81fac*avrrt.lt.bfedrt) then
            bfedrt = r81fac*avrrt
            electrt = avrrt
            flat = 0.d0
         endif
      endif
c IRC 6428. Save the 1981 reduction on the elected computation
c for states using pre-credit tax (c(143)). Exclude flat taxes.
      red81 = 0.d0
      if (lawyr.eq.1981.and.regtax.gt.0.d0) then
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
      rchild=0d0
      if(lawyr.ge.1982.and.min(chmax,d(64)).gt.0d0) then
         if(int(extnd(88)).eq.1) then
c AGI already excludes the CLI dividend marker. Use its input
c scale to distinguish roundoff from a real fraction of a cent.
            agitol=64d0*epsilon(agi)*c166
            chr=cdccrate(lawyr,agi,agitol)
         else
c Keep dividends in cents for the continuous calculation.
            careagi=ti-adjust+capgn-divall+anint(100d0*divall)/100d0
            careui=d(82)+careagi+twoded
            if(lawyr.le.1983) careui=careui+disab
            careagi=careagi+min(.5d0*max(careui-uxemp,0d0),d(82))
            if(lawyr.ge.1984.and.ssa.gt.0d0) then
               caress=careagi+.5d0*ssa+twoded-ssexcl
               careagi=careagi+.5d0*min(ssa,max(0d0,caress))
            endif
            cents=careagi*100d0
            steps=max(0d0,cents-1000000d0)/200000d0
            chr=max(20d0,30d0-steps)/100d0
            if(careagi.ge.10000d0-1d-9.and.careagi.lt.30000d0-1d-9)
     &         rchild=child*dagi/2000d0
         endif
      endif
      chcr=child*chr
      chcrbc=min(chcr,taxbc)
      pchild=0d0
      if(child.gt.0) pchild=1d0
c A wage increase can raise eligible costs only when the primary
c earner limits the expense. At a tie the spouse's limit holds.
      if(chwage.lt.min(chmax,d(64))) then
         if(d(2).eq.2) then
            primary=d(85)+d(17)-d(216)+d(211)+d(212)
            spouse=d(86)+d(216)+d(214)+d(215)
            if(primary.ge.0d0.and.primary.lt.spouse)
     &         rchild=rchild-100d0*chr
         else if(d(11)+d(17)+d(211)+d(212).ge.0d0) then
            rchild=rchild-100d0*chr
         endif
      endif
c Limits for elderly                                                            
      eldbase = 10000.d0
      if (nfile.ne.2) eldbase = 7500.d0
      exagi = max(0.d0,agi-eldbase)
      eldlim = 2500.                                                            
      if (nfile.eq.2) then                                                      
         eldlim = 3750.                                                         
         if (int(d(9)).eq.1) eldlim = 2500.                                  
      endif                                                                     
      if (lawyr.ge.1984) eldlim = 2.*eldlim                                     
      eldlim = .15d0*(eldlim-(.5*exagi+d(91)-ssagi))
      if (eldlim.lt.0.) eldlim = 0.
c Schedule R requires a joint return for spouses who lived
c together at any time, as assumed for both benefit tests.
      if(sepret.eq.2) then
         elder = 0.
      else if(ispuf) then
         elder = min(eldlim,d(32))                                              
      else if(d(9).gt.0) then
         elder = eldlim
      else
c CSV cannot identify qualifying public pensions or disability.
         elder = 0.
      endif 

c Schedule R (option 79). Through 1983 use tax after the
c general credit. From 1984 care comes first. The CSV has ages
c but no claim for an under-65 disability.
      eldroom=taxbc-gencr
      if(lawyr.ge.1984) eldroom=taxbc-chcr
      if(ispuf) eldroom=min(eldroom,d(32))
      eldallow=eldschr(d,lawyr,agi,ssagi,eldroom)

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
c The next dollar starts the withdrawal at the threshold.
c Only the untaxed part of Social Security reduces the base.
      if(elder.gt.0.and.(.not.ispuf.or.eldlim.lt.d(32))) then
        if(agi.ge.eldbase) rold=7.5d0*dagi
        rold=rold-15.d0*dss
      endif
c Rhode Island allows Schedule R even when the 1977-78 general
c credit absorbs the remaining federal tax. Keep its slope first.
      reldri = rate+rold+rchild
      if(taxbc.le.credit) rold=0.
      if(rold.ne.0) pold=1.
      rate=rate+rold+rchild
c At the zero bracket boundary with no credits, the next
c cent is taxable under the 1983-86 schedules.
      if(taxbc.le.credit.and.(credit.gt.0.or.lawyr.lt.1983))
     &   rate=0.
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
         rtbase = .1d0
         rtless = .1d0
         amax = 8000.                                                           
        else if (lawyr.ge.1979.and.lawyr.le.1984) then                          
         crmax = 500.                                                           
         ymax = 6000.                                                           
         rtbase = .1d0
         rtless = .125                                                          
         amax = 10000.                                                          
        else if (lawyr.ge.1985) then                                            
         crmax = 550.                                                           
         ymax = 6500.                                                           
         rtbase = .11d0
c IRC 32(b)(2), 1985-86. Phase out $550 over $4,500 at 12 2/9%.
         rtless = 11d0/90d0
         amax = 11000.                                                          
        endif                                                                   
c Both earned income and AGI must be below the EIC limit.
        highinc=max(agi,earned)
c The 1985-86 worksheet compares income in dollars and cents.
        if(lawyr.ge.1985) highinc=anint(highinc*100d0)/100d0
        if(anint(highinc*100d0).lt.amax*100d0) then
           earncr=min(crmax,rtbase*earned)
c Through 1978 the reduction applies to the earned credit.
c From 1979 it limits the maximum credit (PL 95-600, sec. 104).
           phase=rtless*max(0d0,highinc-ymax)
           if(lawyr.le.1978) then
              earncr=earncr-phase
           else if(lawyr.ge.1985.and.int(extnd(88)).eq.1) then
c The 1985-86 table uses $50 bands, upper endpoint included, and
c whole dollars of credit at the midpoint of each band.
              emid=50d0*ceil(anint(earned*100d0)/5000d0)-25d0
              hmid=50d0*ceil(anint(highinc*100d0)/5000d0)-25d0
              earncr=anint(min(rtbase*emid,crmax,
     &                         (amax-hmid)*11d0/90d0))
           else
              earncr=min(earncr,crmax-phase)
           endif
        endif
c IRC 43(c)(1), later 32(c)(1), requires a child. As in law60,
c use the federal under-19 count when ages or counts are supplied.
        if((agevars.or.depvars).and.d(225).eq.0d0) earncr=0d0
        if (sepret.eq.2.or.d(8).eq.0.or.d(105).gt.0) earncr=0.            
        if(d(202).lt.0.or.d(197).lt.0.) earncr = 0.                       
        if(earncr.le.0) earncr = 0.                                             
        if(earncr.gt.0..and.earncr.lt.crmax)then                                
          peic=1.
c Within a 1985-86 table band the credit is constant.
          if(.not.(lawyr.ge.1985.and.int(extnd(88)).eq.1)) then
c From 1979 only the binding limit determines the marginal rate.
            if(rtbase*earned.lt.crmax) reic=-rtbase
            if(phase.gt.0.and.
     &         (lawyr.le.1978.or.earncr.eq.crmax-phase)) then
               if(lawyr.ge.1979) reic=0.d0
               slope=rtless
               if(agi.gt.earned) slope=rtless*(1+.5*pssa+.5*punemp)
               reic=reic+slope
            endif
          endif
        endif
        reic=reic*100                                                           
        rate=rate+reic
      endif                                                                     
c     Alternative Minimum tax                                                   
      almtax = 0.                                                               
      almrat = 0.                                                               
      addmin = 0.                                                               
c IRC 55(c)(1)(A), PL 96-603 sec. 4. Form 6251 Part II caps
c nonforeign credits at the tax on AMTI less the full net gain
c and the adjusted itemized deduction preference.
      amtcr = 0.d0
c Section 4(c) applies from 1980 despite the printed 1980 form.
      if (in(lawyr,1980,1982)) then
         crbase = agi-amex-excess-zbr+cgded-cgnet
         crlimit = amt79(crbase,sepret,lawyr)
         amtcr = min(crlimit,max(0.d0,credit-d(34)))
      endif
      if (lawyr.le.1981) then                                                   
         offset = .5*(tax+d(39)+d(40)+d(42))                           
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if (lawyr.le.1978) then
c Form 4625 lines 8-19. Restore preferences to income before
c flooring at zero. Only a gain deduction changes Schedule R AGI.
            if (pref.gt.offset) then
               base = agi-amex-excess-zbr+add105
               eldbase = 10000.d0/sepret
               if (nfile.ne.2) eldbase = 7500.d0
               rise = max(0.d0,agi+cgded-eldbase)-exagi
               eldfull = min(elder,max(0.d0,eldlim-.075d0*rise))
               cr77 = (/gencr,elder,candid,chcr,energy/)
               if (lawyr.eq.1977) cr77(5) = 0.d0
               addmin = min77(base,pref,offset,exemps,cr77,
     &                     eldfull,taxbc,regtax,sepret,nfile)
               tax = tax+addmin
            endif
         else
            credm = max(0.d0,chcr+candid+elder+energy-taxbc)
c From 1979 gains and adjusted deductions move to Form 6251.
           if(d(155).gt.0) addmin =
     &        max(0.d0,.15d0*(d(81)-offset)-credm)
           alminy = agi-amex-excess-zbr+cgded+exded
           almtax = amt79(alminy,sepret,lawyr)
c 1981 Form 6251 lines 22-27, ERTA sec. 102(b). No sale dates
c in TAXSIM. Treat all gains and losses as after June 9, as for
c the regular alternative tax. PL 97-448 sec. 101(aa) limits
c line 26 to AMTI. Line 23 still removes the full net gain.
           if (lawyr.eq.1981.and.cgnet.gt.0.) then
              ceiling = amt79(alminy-cgnet,sepret,lawyr)
     &                + .20d0*max(0.d0,min(cgnet,alminy))
              almtax = min(almtax,ceiling)
           endif
           almtax = max(0.0d0,almtax-d(39)-addmin-tax)                       
           almtax = max(0.d0,almtax-d(34)-amtcr)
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
         alminy = agi - excess - zbr - amex + cgded + exded
         almtax = amt79(alminy,sepret,lawyr)
         almtax=max(0.d0,almtax-taxaft-addmin-d(39)-amtcr)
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
         c169=abs(d(68))+abs(d(70))+abs(d(18))+abs(d(81))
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
c IRC 32(h), 1985-86 (PL 98-369 sec. 1042(c)): reduce EIC by AMT.
      if(lawyr.ge.1985.and.almtax.gt.0d0) then
         earncr=max(0d0,earncr-almtax)
         if(earncr.le.0d0) then
            peic=0.
            reic=0.
         endif
      endif
c Direct tentative minimum tax bracket (c(142)), before
c zero-bracket and credit adjustments to the federal rate.
      amtrt = 0.d0
      amtbc = 0.d0
      if (lawyr.ge.1979) then
         amtol=64.d0*epsilon(1.d0)*max(c166+abs(deduc)+abs(exemps)
     &         +abs(zbr)+abs(amex)+abs(capded)+abs(c169)+abs(alminy),
     &         1.d0)
         if (lawyr.le.1982) then
            amtex=20000.d0/sepret
         else
            amtex=offset
         endif
         if (almtax.gt.0.d0.or.alminy+amtol.ge.amtex) then
            amtinc=alminy
            if (lawyr.le.1982) then
c Form 6251. Use gross tax before the Part II credit limit.
               amtbc=.1d0*(max(0.d0,amtinc-20000.d0/sepret)
     &                    +max(0.d0,amtinc-60000.d0/sepret))
               if (lawyr.le.1981)
     &            amtbc=amtbc+.05d0*max(0.d0,amtinc-100000.d0/sepret)
            else
               amtbc=.2d0*max(0.d0,amtinc-amtex)
            endif
            amtrt = .20d0
c At a break use the rate on the next dollar.
            if (lawyr.le.1982.and.amtinc.lt.60000.d0/sepret-amtol)
     &         amtrt=.10d0
            if (lawyr.le.1981.and.amtinc+amtol.ge.100000.d0/sepret)
     &         amtrt=.25d0
c ERTA sec. 102(b), as corrected by PL 97-448 sec. 101(aa).
c Form 6251 lines 22-27. At equality take the lower slope.
            if (lawyr.eq.1981.and.capded.gt.0.and.amtrt.eq..25d0) then
               ordinary=amtinc-capded/.6d0
               capamt=.2d0*min(amtinc,capded/.6d0)
     &            +.1d0*max(0.d0,ordinary-20000.d0/sepret)
     &            +.1d0*max(0.d0,ordinary-60000.d0/sepret)
     &            +.05d0*max(0.d0,ordinary-100000.d0/sepret)
               if (capamt.le.amtbc+amtol) then
                  amtbc=min(amtbc,capamt)
                  amtrt=0.d0
                  if (ordinary+amtol.ge.20000.d0/sepret) amtrt=.1d0
                  if (ordinary+amtol.ge.60000.d0/sepret.or.
     &                ordinary.lt.-amtol) amtrt=.2d0
                  if (ordinary+amtol.ge.100000.d0/sepret) amtrt=.25d0
               endif
            endif
c IRC 55, 57. Above the adjusted itemized deduction threshold
c each extra dollar cuts the preference by sixty cents.
            if (lawyr.le.1982.and.exded.gt.amtol) then
c With a positive preference, prfddy floors adjusted AGI at zero.
               if (c168+amtol.ge.0.d0) amtrt=.4d0*amtrt
            endif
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

c Form 6251, 1979-82. Tentative tax before credits or regular tax.
      double precision function amt79(income,sepret,lawyr)
      double precision income
      integer sepret,lawyr
      amt79 = .10d0*max(income-20000.d0/sepret,0.d0)
     &      + .10d0*max(income-60000.d0/sepret,0.d0)
      if (lawyr.le.1981)
     &   amt79 = amt79+.05d0*max(income-100000.d0/sepret,0.d0)
      end
