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
      double precision seinc(2),workinc(2),basis(2)
      logical idyears
      common/idworksheet/depearn,idyears
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      double precision filerage
      dimension ebs(1977:1981),ebm(1977:1981),ebh(1977:1981),                   
     & ebsep(1977:1981)                                                         
      dimension eas(1977:1981),eam(1977:1981),eah(1977:1981),                   
     & easep(1977:1981)                                                         
      logical in,eok2,eok3,eicok,eictab,spitem,mecared,forced
      common/meelect/xfull,xneed,melect,forced
      common /tab84/ toptab(49,1984:1986),tmrtab(49),
     &               acctab(50,1984:1986),ibeg(3)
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
     &comnadd1(10),sttax,c216,salt,c218to229(12),
     &schedmed,ungift,comnadd2(8),eldallow,tail(15)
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
      if (nfile.ne.2.or.mstat.eq.5) iramax = iramax/2.
      busnet = max(0.0d0,bus-keogh)                                             
      iralim = max(0d0,min(d(11)+busnet,iramax))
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
c Schedule W lines 1-5. Keep each spouse's profits and losses
c with their own wages. Unlike Form 2441, subtract adjustments
c attributable to those earnings before choosing the lower earner.
      twoded = 0.
      dtwo = 0.
      if (lawyr.ge.1982.and.mstat.eq.2) then
         twopct = .1d0
         if(lawyr.eq.1982) twopct = .05d0
         seinc(1) = d(17)-d(216)+d(211)+d(212)
         seinc(2) = d(216)+d(214)+d(215)
         workinc = d(85:86)+seinc
c Only return totals are available. Prorate Keogh by positive
c SE income, employee expenses and excluded disability by wages,
c and IRA by compensation up to each spouse's $2,000 limit.
         basis = max(0.d0,seinc)
         if (sum(basis).gt.0.d0)
     &      workinc = workinc-keogh*(basis/sum(basis))
         wageadj = d(27)
         if (lawyr.le.1983) wageadj = wageadj+disab
         basis = max(0.d0,d(85:86))
         if (sum(basis).gt.0.d0)
     &      workinc = workinc-wageadj*(basis/sum(basis))
         basis = min(2000.d0,max(0.d0,workinc))
         if (ira.gt.0.d0.and.sum(basis).gt.0.d0)
     &      workinc = workinc-ira*(basis/sum(basis))
c Lines 6-8. At a tie or the cap, extra primary wages do not
c increase the deduction.
         twoded = twopct*max(0.d0,min(30000.d0,minval(workinc)))
         if(workinc(1).ge.0.d0.and.
     &      workinc(1).lt.min(workinc(2),30000.d0))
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
c Earnings of a claimed filer for Idaho's 1987 worksheet.
      depearn=max(0d0,d(11)+d17+max(0d0,d(21)))
      cglim = min(clslim,max(ti,0.0d0))
      cgtol = 64.d0*epsilon(1.d0)*(abs(d(68))+abs(d(70))+abs(ti))
      if (capgn.lt.0.d0) then
         if (-capgn.ge.cglim-cgtol) then
            capgn = -cglim
         else
            capgn = -min(-capgn,max(ti,0.0d0))
         endif
      endif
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
         ssexcl = filing(jstat(mstat),25000.,32000.,25000.,0.)
         if(extnd(17).ne.0.0d0) ssexcl = ssexcl*xndxa(lawyr)/xndxa(1984)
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
      call pre87gifts(d,lawyr,agix,cash,asset,giftpct)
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
      allowedinv=min(d(57),10000d0/sepret+portfolio)
      dedint=d(56)+allowedinv
      deduc = edical+polcon+d(50)+d(51)+d(52)+
     &            d(53)+d(54)+d(55)+dedint+
     &            casu+d(63)+d(66)                                        
c The first threshold is the zero bracket amount.
      nsch = nfile
      zbr = 2300.d0
      if (nfile.eq.2) zbr = 3400.d0/sepret
      if (lawyr.ge.1984) zbr = toptab(ibeg(nsch)+1,lawyr)/sepret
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
c                                                                               
      cded = 0.                                                                 
      excess = 0.                                                               
      stdpct=0d0
      if(in(lawyr,1982,1984)) stdpct=.25d0
      if(lawyr.eq.1985) stdpct=.5d0
      if(extnd(55).gt.0) stdpct=0d0
      if(lawyr.eq.1986) stdpct=1d0
      charni=stdpct*char
      if(in(lawyr,1982,1984)) then
         giftlim=100d0/sepret
         if(lawyr.eq.1984) giftlim=300d0/sepret
         charni=stdpct*min(char,giftlim)
         if(char.ge.giftlim) stdpct=0d0
      endif
c Former IRC 63(e),(g). Only explicit mode 2 means the other
c spouse itemizes. The default also tries d(4)=-1.
      spitem=sepret.eq.2.and.int(extnd(51)).eq.2.and.d(4).eq.-1d0
      fullitem=deduc+char
c The state tax on Schedule A is in cents. With Maine's care credit
c a fraction of one could lift it over the zero bracket amount.
      ztest=fullitem
      if(mecared(d,lawyr)) ztest=anint(1d2*fullitem+1d-6)/1d2
c Keep exact ties on the boundary despite roundoff in sums.
c Only earnings enter the dependent's separate earnings test.
      ztol=64d0*epsilon(1d0)*(zbr+abs(deduc)+abs(char))
      if(abs(fullitem-zbr).le.ztol) fullitem=zbr
      unused=0d0
      if(spitem) unused=max(0d0,zbr-fullitem)
      if(d(105).gt.0d0) then
         earnscale=abs(d(11))+abs(d(17))+sum(abs(d(211:212)))
     &            +sum(abs(d(214:215)))
         if(abs(earned-zbr).le.64d0*epsilon(1d0)*earnscale)
     &      earned=zbr
         unused=max(0d0,zbr-max(earned,fullitem))
      endif
c For Maine's choice in tcalc2: Schedule A and what it has to pass.
      forced=spitem.or.unused.gt.0d0
      xfull=fullitem
      xneed=zbr
      if(d(4).ge.0d0) xneed=zbr+charni
c Test eligibility against the full Schedule A. In automatic
c mode compare it with the nonitemizer gift allowance as well.
      ungift=0d0
      deducp=fullitem
      if(spitem.or.unused.gt.0d0.or.
     &   (melect.eq.1.and.d(4).ge.-1d0).or.
     &   (melect.eq.3.and.d(4).ge.-1d0).or.
     &   (d(4).eq.-1d0.and.min(fullitem,ztest).gt.zbr).or.
     &   (d(4).ge.0d0.and.min(fullitem,ztest).gt.zbr+charni+ztol)) then
         cded=1d0
         deduc=fullitem
c Slot 80 is the net reduction. Apply the unused amount once
c in both the regular and minimum tax calculations.
         excess=max(0d0,deduc-zbr)-unused
         charni=0d0
      else
         if(lawyr.ge.1982) then
c Retain full gifts for the D.C., Kentucky and Virginia trials,
c Hawaii through 2017 and Arkansas 1987-97. Arkansas replaces
c the same full gift even if itemization is canceled below.
            istate=int(abs(d(6)))
            if(istate.ne.18.and.istate.ne.47.and.
     &         (istate.ne.4.or..not.in(lawyr+int(extnd(79)),1987,
     &                            1997)).and.
     &         (istate.ne.12.or.lawyr+int(extnd(79)).ge.2018).and.
     &         (istate.ne.9.or.lawyr+int(extnd(79)).ge.1989))
     &         deducp=deduc
            ungift=char
            char=charni
         endif
         deduc=0d0
      endif
      dedphs=0d0
c Section 151(b) through 1986. Leave the unused ZBA untouched.
      exemps=d(7)+d(8)+d(9)+d(10)
      if(d(105).gt.0d0.and.d(7).eq.0d0) exemps=exemps+1d0
      amex = 750.*exemps                                                        
c Form 1040 line 36, 1985 and 1986.
      if (lawyr.ge.1979) amex = 1000.d0*exemps
      if (lawyr.eq.1985) amex = 1040.d0*exemps
      if (lawyr.eq.1986) amex = 1080.d0*exemps
      taxy = agi-excess-amex-charni
      taxinc = agi-excess-amex-zbr-charni
      if (taxy.lt.0.) taxy = 0.                                                 
      if (taxinc.lt.0.) taxinc = 0.                                             
c Keep compulsory elections even if no regular tax is due.
c Through 1982 keep expenses against minimum tax preferences.
c The standard trial can have only state tax left to itemize.
c Maine prices both choices in tcalc2. Keep South Carolina's
c previous election until its separate choice starts in 1982.
      if(cded.gt.0d0.and.taxinc.eq.0d0.and.agi-amex-zbr-charni
     &   .le.0d0.and..not.spitem.and.unused.eq.0d0.and.
     &   melect.ne.3.and.(lawyr.ge.1983.or.capded+d(81).le.0d0
     &   .or.(d(4).ne.-1d0.and.int(extnd(51)).ne.3)
     &   .or.abs(d(6)).eq.20d0
     &   .or.(abs(d(6)).eq.41d0.and.lawyr+int(extnd(79)).le.1981)
     &   )) then
         cded = 0                                                               
         deduc= 0                                                               
         ungift = char
         char = charni                                                          
         excess=0.                                                              
      endif                                                                     
c As in pre-2018 law87, property is separate. The payment in
c slots 215 and 217 is uncapped and net of option 49.
      sttax=0d0
      if(cded.gt.0d0) sttax=d(50)
      salt=sttax
c     Regular tax                                                               
      if (lawyr.le.1978) call tax77(taxinc,sepret,nfile,regrat,regtax)          
      if (in(lawyr,1979,1981))                                                  
     &   call tax79(taxy,sepret,nfile,regrat,regtax)                            
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)            
      if (lawyr.ge.1984)
     &   call tax84(taxy,sepret,nsch,regrat,regtax,lawyr)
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
     &agi+.5*ssa+twoded.gt.
     &filing(jstat(mstat),25000.,32000.,25000.,0.)) then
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
c Nonitemizers get only the year's share of allowable gifts.
      giftall=giftpct
      if(cash+asset.eq.0d0) giftall=0d0
      if(cded.eq.0d0) giftpct=giftpct*stdpct
      if(char.eq.0d0) giftpct=0d0
      pchar=0d0
      if(giftpct.gt.0d0) pchar=1d0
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
      rchar=giftpct*rgrate*dagi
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
c 1981 Schedule D lines 29-35. Assume all sales after June 9.
c Keep the unreduced schedule tax for Form 4726 line 26.
      if(lawyr.eq.1981.and.cgnet.gt.0.d0) then
         cg1 = max(0.d0,taxy-.4d0*cgnet)
         call tax79(cg1,sepret,nfile,garb,cgtx1)
         cgtx2 = .2d0*cgnet
         acgtax = .9875d0*cgtx1+cgtx2
      endif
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
c The CSV cannot identify businesses subject to the 1977-78
c 30% limit for material capital. Keep the service assumption.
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
         call tax84(0.3*d(96)+0.2*avrinc,sepret,nsch,
     &              arate1,atax1,lawyr)
         call tax84(0.3*d(96),sepret,nsch,arate2,atax2,lawyr)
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
      alt3v = -1.d0
      flat81 = 0.d0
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
            alt3v = etax-acgsav
         else if (lawyr.eq.1981.and.etax.gt.0.d0) then
c Form 4726 lines 21-33. Line 22 caps service income at the
c ordinary income on Schedule D. When capped, lines 26 and 27
c cancel. The 1.25% reduction excludes both flat-rate amounts.
            if (cg1.ge.ebot) then
               flat81 = cgtx2+.5d0*(min(eti,cg1)-ebot)
               alt3v = flat81+.9875d0*(eacc+max(0.d0,cgtx1-partax))
               acgsav = max(0.d0,etax-alt3v)
            endif
         endif
         altax = min(acgtax,altax)                                              
         calt = 1                                                               
      endif                                                                     
      if(etax.gt.0) then                                                        
        if(etax.lt.altax) then                                                  
           altax = etax                                                         
           calt = 2                                                             
        endif                                                                   
        if(alt3v.ge.0.d0.and.alt3v.lt.altax) then
           altax = alt3v
           calt = 3                                                             
        endif                                                                   
      endif                                                                     
      if(avrtax.gt.-1..and.avrtax.lt.altax) then                                
         altax = avrtax                                                         
         calt = 4                                                               
      endif                                                                     
      taxbc = altax                                                             
      if(lawyr.le.1978.and.int(calt).eq.1.and.acgtax.lt.regtax.
     & and.pira.eq.0) rate=garb*100*(1+pdical*.03-giftpct+punemp*.5)
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
c The 1981 combined computation uses the line 22 slope below.
      if((int(calt).eq.2.or.(int(calt).eq.3.and.lawyr.le.1978))
     &   .and.agi.gt.0) then
         petax=1.                                                               
c Form 4726 uses the full taxable income, including the zero
c bracket. From 1978 under option 88 the rounded service share is
c fixed within each step; in 1977 and default mode it varies.
         dservice=eratio
         if(lawyr.eq.1977.or.int(extnd(88)).le.0)
     &      dservice=1d0-(agi-psinc)*(agi-taxy)/(agi*agi)
c In 1981 lines 17-20 reduce only the schedule portion.
         schedrate=regrat-z*dservice
         giftrt=regrat-z*eratio
         if(lawyr.eq.1981) then
            schedrate=.9875d0*schedrate
            giftrt=.9875d0*giftrt
         endif
c The gift changes taxable income at the current service share.
         giftrt=100d0*(giftrt+.5d0*eratio)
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
               giftrt=retax
            else
               dcgtx1=0d0
               if(cg1.gt.0d0) dcgtx1=garb1
               savingrt=100d0*(regrat-dcgtx1-dcgtx3)
               retax=retax-savingrt
               giftrt=giftrt-savingrt
            endif
         endif
         if(pira.eq.0) rate=retax+pdical*rdical-giftpct*giftrt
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
         call tax84(taxy+ttol,sepret,nsch,regup,tdum,lawyr)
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
            if (int(calt).eq.1.and.acgtax.lt.regtax)
     &         rate=100.d0*r81fac*schdrt*(dagi*(1.d0-giftpct)
     &              +.03d0*pdical)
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
c Candidates 2 and 3: Form 4726 alone and with Schedule D.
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
         if (lawyr.eq.1981.and.acgtax.gt.0.d0.and.
     &       cg1.ge.ebot-ttol) then
c At the entry threshold line 33 equals Schedule D. Use the
c smaller slope on a line 22 tie. A gift reduces line 21 by
c its full amount and line 9 by the personal service share.
            if (alt3v.lt.0.d0) then
               alt3v = acgtax
               flat81 = cgtx2
            endif
            if (eti.gt.cg1+ttol) then
               dline22 = 1.d0
               sr81 = 0.d0
            else
               dline22 = deti
               if (eti.ge.cg1-ttol) dline22 = min(1.d0,deti)
               sr81 = schdrt-zup*dline22
            endif
            efedrt = r81fac*sr81+.5d0*dline22
            eok3 = alt3v.le.altax+ttol.and.efedrt.lt.bfedrt
            if (eok3) then
               bfedrt = efedrt
               electrt = sr81+.5d0*dline22
               flat = flat81
            endif
            if (int(calt).eq.3.or.eok3) then
               petax = 1.d0
               retax = 100.d0*efedrt
               giftrt = 50.d0
               if (eti.lt.cg1-ttol) giftrt = 100.d0*
     &            (r81fac*(schdrt-zup*eratio)+.5d0*eratio)
               rate = retax+pdical*rdical-giftpct*giftrt
               if (pira.eq.1.d0) rate = retax+rira
            endif
         else if (lawyr.le.1978.and.acgtax.gt.0.d0) then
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
            call tax84(0.3d0*d(96)+0.2d0*avrinc+ttol,sepret,nsch,
     &                 avrrt,tdum,lawyr)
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
      call savecare(d(64),chwage)
      child = min(chmax,chwage,d(64))                                        
      chr = 0.2
      rchild=0d0
      if(lawyr.ge.1982.and.min(chmax,d(64)).gt.0d0) then
         if(int(extnd(88)).eq.1) then
c AGI already excludes the CLI dividend marker.
            agitol=64d0*epsilon(agi)*c166
            chr=cdccrate(lawyr,stepcent(agi),agitol)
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
c Schedule R treats surviving spouses as single even though
c they use joint tax rates. The PUF can report the number
c of filers age 65 or older in d(9) without individual ages.
      eldbase = 7500.d0
      if (mstat.eq.2) eldbase = 10000.d0
      exagi = max(0.d0,agi-eldbase)
      eldlim = 2500.                                                            
      if (mstat.eq.2) then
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
c A reported credit can include Schedule RP through 1983 or
c taxable disability income from 1984.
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

c Through 1978 polcon is a potential Schedule A deduction.
c A nonitemizer can claim the credit instead. From 1979
c both kinds of return use the credit.
      candid=0d0
      if(cded.eq.0.or.polcon.eq.0) then
         canlim=25d0
         if(lawyr.ge.1979) canlim=50d0
         if(mstat.eq.2) canlim=2*canlim
         candid=min(canlim,(d(35)+d(65))/2)
      endif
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
      regmarg=rate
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
c IRC 43(c)(1), later 32(c)(1), requires a child. Test eligibility
c before taking the right-hand slope at zero net earnings.
        eicok=sepret.ne.2.and.d(8).ne.0.and.d(105).le.0.and.
     &        d(202).ge.0.and.d(197).ge.0
        if((agevars.or.depvars).and.d(225).eq.0d0) then
c PL 95-600 sec. 104(e): no child age limit from 1979.
c Estimate the relationship: 19 to 24 and at least 15 years
c younger than either reported filer. TAXSIM chose the limit of 25,
c so older sons and daughters are missed. Use x to avoid the default
c spouse age 40. Status 66 is a separate return too, with d(3) = 2.
c Option 49 at 3 clears d(3), so ask the CSV's status as well.
c Option 49 at 225 takes out the children, so none of 19 counts.
           if(agevars.and.lawyr.ge.1979.and.d(3).ne.2d0.and.
     &        x(4).ne.66d0.and.int(extnd(49)).ne.225) then
              filerage=x(5)
              if(mstat.eq.2) filerage=max(filerage,x(6))
              filerage=min(filerage-15d0,25d0-1d-6)
              eicok=eicok.and.any(d(243:252).ge.19d0.and.
     &                            d(243:252).le.filerage)
           else
              eicok=.false.
           endif
        endif
        highinc=max(agi,earned)
        eictab=lawyr.ge.1979.and.int(extnd(88)).eq.1
c Compare cents for the worksheet, retaining the full income
c change (including Schedule W) in the continuous calculation.
        if(lawyr.le.1978.or.eictab)
     &     eicok=eicok.and.anint(highinc*100d0).lt.amax*100d0
        if(eicok) then
           if(lawyr.le.1978) then
c Through 1978 the reduction applies to the earned credit.
              phase=rtless*max(0d0,highinc-ymax)
              earncr=max(0d0,min(crmax,rtbase*earned)-phase)
              if(earncr.gt.0.and.earncr.lt.crmax) then
                 peic=1d0
                 if(rtbase*earned.lt.crmax) reic=-rtbase
                 if(phase.gt.0) reic=reic+rtless
              endif
           else if(eictab) then
              call eictable(lawyr,1,1,earned,agi,earncr,eicpo)
           else
c PL 95-600 sec. 104 and PL 98-369 sec. 1042. Phase out the
c maximum, even when the earned credit is still rising.
              eiccap=max(0d0,crmax-rtless*max(0d0,highinc-ymax))
              earncr=min(rtbase*earned,eiccap)
c At a tie follow the limit on the next dollar. Allow for
c roundoff in comparisons only, never in the amount of credit.
              eictol=8d0*epsilon(amax)*amax
              if(earncr.lt.eiccap-eictol) then
                 if(d(11)+d17.ge.0d0.and.int(extnd(49)).ne.11)
     &              reic=-rtbase
              else if(earncr.gt.eictol.and.
     &                highinc.ge.ymax-eictol) then
c The larger income controls. At equality use the larger slope.
                 slope=1d0
                 if(agi.gt.earned+eictol) slope=dagi
                 if(abs(agi-earned).le.eictol) slope=max(1d0,dagi)
                 reic=rtless*slope
              endif
              if(reic.ne.0d0) peic=1d0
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
c IRC 55(b)(1), PL 96-222 sec. 104(a)(4)(A). Expenses don't count
c as far as they make a net operating loss, which can be carried.
c Under IRC 172(d)(4) that loss is the business loss, or all of
c the negative income if smaller. Count rents and S corporations.
      carry = 0.d0
      if (in(lawyr,1979,1982).and.exded.gt.0.d0)
     &   carry = max(0.d0,min(excess+zbr-agi-cgded,
     &                -(d(11)+d17+d(213)+schede)))
      if (lawyr.le.1981) then
         offset = .5*(tax+d(39)+d(40)+d(42))
         if (offset.lt.10000./sepret) offset = 10000./sepret                    
         if (lawyr.le.1978) then
c Form 4625 lines 8-19. Restore preferences to income before
c flooring at zero. Only a gain deduction changes Schedule R AGI.
            if (pref.gt.offset) then
               base = agi-amex-excess-zbr
               rise = max(0.d0,agi+cgded-eldbase)-exagi
               eldfull = min(elder,max(0.d0,eldlim-.075d0*rise))
               cr77 = (/gencr,elder,candid,chcr,energy/)
               if (lawyr.eq.1977) cr77(5) = 0.d0
               addmin = min77(base,pref,offset,exemps,cr77,
     &                     eldfull,taxbc,regtax,sepret,nfile)
c Form 4625 line 1(a). Gifts raise the preference while
c the 60% floor rises with AGI. Above AGI, the cap binds.
               if(addmin.gt.0.and.d(81).le.0.and.exded.gt.0) then
                  rpref=giftpct-.6d0
                  if(deduc-edical-casu.gt.agi) rpref=.4d0
                  if(base.lt.0) rpref=rpref+1d0-giftpct
                  if(offset.gt.10000d0/sepret) rate=.925d0*rate
                  rate=rate+15d0*dagi*rpref
               endif
               tax = tax+addmin
            endif
         else
            credm = max(0.d0,chcr+candid+elder+energy-taxbc)
c From 1979 gains and adjusted deductions move to Form 6251.
           if(d(155).gt.0) addmin =
     &        max(0.d0,.15d0*(d(81)-offset)-credm)
           alminy = agi-amex-excess-zbr+cgded+exded+carry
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
         alminy = agi - excess - zbr - amex + cgded + exded + carry
         almtax = amt79(alminy,sepret,lawyr)
         almtax=max(0.d0,almtax-taxaft-addmin-d(39)-amtcr)
         tax=tax+almtax                                                         
      endif                                                                     
      if (lawyr.ge.1983) then                                                   
         if (mstat.eq.1.or.mstat.eq.4.or.mstat.eq.7) then
          offset = 30000.                                                       
         else                                                                   
          offset = 40000./sepret                                                
         endif                                                                  
c Form 6251 line 2d applies even without regular itemization.
c Treat CSV mortgage interest as qualified. The standard trial
c in tcalc moves it to slot 253. Keep the PUF amount separate.
         prfded = d(56)
         if(isexe.and.d(56).eq.0d0) prfded = d(253)
         if(ispuf) prfded = d(116)
         if(int(extnd(49)).eq.56) prfded = 0d0
c Form 6251 line 2(e), former section 55(e)(3),(5). Limit
c Schedule A nonhousing interest to qualified investment
c income. Include excluded dividends and net portfolio gains.
c Above-the-line expenses are already netted in income.
         if(allowedinv.gt.0d0) then
            qualified=max(0d0,ints+max(0d0,div)+portprop(d,lawyr)
     &                +max(0d0,fullcg+d(18)))
            prfded=prfded+min(allowedinv,qualified)
         endif
         if(cded.gt.0) then
           prfded = prfded+max(0d0,edical-.05*agix)+char+d(61)
         else
c Schedule A gifts count "whether or not you completed it" for
c the regular tax (1984 Form 6251, instructions for line 2).
           prfded = prfded+cash+asset
         endif                                                                  
         c169=abs(d(68))+abs(d(70))+abs(d(18))+abs(d(81))
         pref = capded+d(81)+(1.-caprat)*max(0.0d0,d(18))                 
         if(fullcg.lt.0) pref = fullcg-capgn+d(81)+                          
     & (1.-caprat)*max(0.0d0,d(18))                                          
         alminy = max(0.0d0,agi-prfded+pref)                                    
         almtax = .2*max(0.0d0,alminy-offset)                                   
         if(almtax.gt.0) almrat=.2d0                                            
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
c Another dollar also frees a dollar of expenses that were carried.
               slope=1.d0
               if (carry.gt.amtol) slope=0.d0
               if (c168+amtol.ge.0.d0) slope=slope-.6d0
               amtrt=slope*amtrt
            endif
         endif
      endif
      palm=0                                                                    
      ralm=0.                                                                   
      if(almtax.gt.0) palm= 1                                                   
      if(palm.gt.0.) then                                                       
c Form 6251 counts Schedule A gifts from 1983, itemized or not.
c Through 1982 the adjusted deduction preference
c adds back the increase in gifts when it binds. amtrt already
c includes the corresponding reduction for adjusted AGI.
        if(lawyr.le.1982) almrat=amtrt
        rach=0d0
        if(lawyr.ge.1983) then
           rach=giftall
        elseif(cded.gt.0d0.and.exded.le.amtol) then
           rach=giftpct
        endif
        ralm=almrat*dagi*100
        rate=ralm
        if(lawyr.lt.1985) rate=rate+reic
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
c dagi already includes the IRA and unemployment adjustments.
      if(palm.gt.0) rate=rate-ralm*rach
c IRC 32(h). If AMT absorbs only part of the credit, each new
c dollar of AMT also reduces the remaining credit by a dollar.
      if(lawyr.ge.1985.and.palm.gt.0.and.earncr.gt.0d0) then
         reic=reic+(rate-regmarg)
         peic=merge(1d0,0d0,reic.ne.0d0)
         rate=rate+reic
      endif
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
