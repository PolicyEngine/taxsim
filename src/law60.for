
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
      logical hasbiz,usetab
      double precision medpct,medlim
      integer sepret, lawyr                                                     
      logical idyears
      common/idworksheet/depearn,idyears
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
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
     &comadd2(10),sttax,c216,salt,c218to239(22),eldallow,tail(15)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
c Reg. 1.1348-2, tables B (1971, 60%) and A (1972 on, 50%).
      data ebs/50000.,5*38000.,2*40200.,41500./
      data ebm/100000.,5*52000.,2*55200.,60000./
      data ebh/70000.,5*38000.,2*40200.,44700./
      data ebsep/8*26000.,28300./
      data eas/20190.,7*13290.,13392./
      data eam/45180.,7*18060.,19678./
      data eah/30260.,7*12240.,13961./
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
c Exclude the CLI offset once, before AGI and the credit limits.
      divall = max(0.d0,div-merge(0.d0,.001d0,ispuf)-divexc)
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
c Schedule C profits and losses are already in d17 below.
      d17 = d(17)+d(211)+d(214)+d(212)+d(215)
      hasbiz = d(211).ne.0.or.d(212).ne.0.or.
     &         d(214).ne.0.or.d(215).ne.0
      ti=divall+capgn+schede+d(11)+ints+d17+                            
     &(1.-caprat)*d(18)+                                                     
     &d(19)+d(20)+d(21)+d(22)+d(23)+d(24)+                     
     &d(213)+d(224)
      earned = d(11)+max(0.d0,d17)
c Net Schedule C losses against wages (1976 Form 1040, line 23c).
      if (lawyr.ge.1975.or.hasbiz) earned = max(0.d0,d(11)+d17)
c Earnings of a claimed filer for Idaho's 1987 worksheet.
      depearn=max(0d0,d(11)+d17+max(0d0,d(21)))
      unearn = ti-earned                                                        
c  Adjustments to income 1960-79                                                
      bus=d17+d(75)+d(79)+d(21)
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
        iralim=max(0d0,min(d(11)+busnet,iramax))
        ira=min(d(29),iralim)                                                
      endif                                                                     
c Income before the disability exclusion. The section 105(d)
c phaseout did not generally take effect until 1977 (PL 95-30).
      preagi = ti-(ira+d(26)+d(27)+keogh+d(30)-d(62))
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
c Former section 151(b). A dependent still claims one personal
c exemption. Keep the original filer count for state calculations.
      basic=d(7)+d(8)
      if(d(105).gt.0d0.and.d(7).eq.0d0) basic=basic+1d0
c Reg. 1.213-1(a)-(c). Attribute pooled expenses to the
c taxpayer and spouse. Only the drug floor survives for
c seniors in 1960-63. Premium relief starts in 1967.
      medpct=.03d0
      drugpct=.01d0
      if(lawyr.lt.1967.and.d(9).gt.0d0) then
         medpct=0d0
         if(lawyr.ge.1964) drugpct=0d0
      endif
      drugs=max(0d0,d(48)-drugpct*agix)
      hins=0d0
      if(lawyr.ge.1967) hins=min(150d0,.5d0*d(47))
      edical=hins+max(0d0,drugs+d(49)+d(47)-hins-medpct*agix)
c Change in deductible expenses as AGI rises, before the cap.
      if(drugs.gt.0d0) medpct=medpct+drugpct
      if(edical.le.hins) medpct=0d0
      if(lawyr.le.1966) then
         medlim=merge(2500d0,5000d0,lawyr.lt.1962)
         medlim=medlim*min(basic,merge(2d0,4d0,
     &                         nfile.eq.1.or.sepret.eq.2))
         if(edical.gt.medlim) medpct=0d0
         edical=min(edical,medlim)
      endif
      call pre87gifts(d,lawyr,agix,cash,asset,giftpct)
      char = cash + asset                                                       
c Reg. 1.165-7(b)(4). Treat the loss as a single casualty.
      cas=d(61)
      if(lawyr.ge.1964) cas=max(0d0,cas-100d0)
c  political contributions                                                      
      if (lawyr.lt.1972) then
          polcon = 0d0
      else if (lawyr.le.1974) then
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
c Section 214 and Form 2441. Assume qualifying work-related
c expenses, with no disability or living-apart exception.
      careded=0d0
      ncccr=nfedcare(d)
      if(lawyr.lt.1964) ncccr=numlt(12,d)
      if(sepret.eq.2) ncccr=0
      carepct=0d0
      if(lawyr.le.1975.and.ncccr.gt.0.and.d(64).gt.0d0) then
         if(lawyr.le.1971) then
            carecap=600d0
            if(lawyr.ge.1964.and.ncccr.gt.1) carecap=900d0
            carelim=merge(4500d0,6000d0,lawyr.lt.1964)
            if(mstat.eq.2) carepct=1d0
         else
c No monthly or location breakdown. Spread costs evenly,
c assuming any outside-the-home limits were applied by the
c caller. The $35,000 threshold excludes calendar 1975.
            carecap=12*400d0
            carelim=18000d0
            carepct=.5d0
         endif
         careamt=min(carecap,d(64))-carepct*max(0d0,agi-carelim)
         careded=max(0d0,careamt)
         deduc=deduc+careded
         if(agi.lt.carelim.or.careamt.le.0d0) carepct=0d0
      endif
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
      exemps=basic+d(9)+d(10)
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
c Section 141(e), PL 92-178 sec. 301. From 1972 a dependent
c bases the percentage on earned income and cannot take a
c low-income allowance above earnings.
      stdslope=0d0
      if(lawyr.ge.1972.and.lawyr.le.1976) then
         stdmin=1300d0/sepret
         stdmax=2000d0/sepret
         stdpct=.15d0
         if(lawyr.eq.1975) then
            stdmin=merge(1900d0/sepret,1600d0,nfile.eq.2)
            stdmax=merge(2600d0/sepret,2300d0,nfile.eq.2)
            stdpct=.16d0
         else if(lawyr.eq.1976) then
            stdmin=merge(2100d0/sepret,1700d0,nfile.eq.2)
            stdmax=merge(2800d0/sepret,2400d0,nfile.eq.2)
            stdpct=.16d0
         endif
         stdbase=agix
         if(d(105).gt.0d0) then
            stdbase=min(agix,max(0d0,earned))
            if(earned.lt.stdmin.and.earned.ge.0d0) stdslope=1d0
            stdmin=min(stdmin,max(0d0,earned))
         endif
         zbr=max(stdmin,min(stdmax,stdpct*stdbase))
         if(stdmin.gt.0d0.and.stdpct*stdbase.ge.stdmin.and.
     &      stdpct*stdbase.lt.stdmax) stdslope=stdpct
      elseif (lawyr.eq.1971) then                                               
        zbr=max(min(1500.0d0/sepret,.13*agix),1050.0d0/sepret)                  
      elseif (lawyr.le.1970) then
        stdmin=0d0
        if(lawyr.ge.1964) stdmin=min(1000d0/sepret,
     &                              200d0/sepret+100d0*exemps)
        zbr=max(min(1000d0/sepret,.1d0*agix),stdmin)
      endif                                                                     
c Section 141(c)(4). Separate filers get only the basic allowance.
      if(lawyr.eq.1970.and.sepret.eq.1) then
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
c Use actual Schedule A expenses on the itemized trial, even
c when a separate filer has less than the standard deduction.
c Alimony through 1976 belongs on Schedule A only.
c Hawaii elects on its own expenses, and had a credit for care.
      hided=deduc-careded
      if(d(4).eq.-2d0) deduc=0d0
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
        if (d(4).eq.-1d0.or.deduc.gt.zbr) then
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
      if(int(abs(d(6))).eq.12) deducp=hided
c Through 1986 Kentucky adds its own care amount. Remove any
c federal care already in the elected Schedule A total.
      if(int(abs(d(6))).eq.18.and.lawyr.le.1975.and.
     &   lawyr+int(extnd(79)).le.1986.and.careded.gt.0d0)
     &   deducp=max(0d0,deduc-careded)
c Kentucky elects independently even on the federal standard
c trial. It handles care separately, deducts alimony in AGI
c and disallows political gifts.
      if(int(abs(d(6))).eq.18.and.lawyr.lt.1977.and.
     &   lawyr+int(extnd(79)).ge.1987) deducp=hided-d(62)-polcon
c Arkansas elects on its own expenses too (option 79, trial of
c tcalc.for for the state alone). law79 keeps them from 1977.
c With option 51 at 3 there is no such trial. The laws of 1987-97 can
c still use the state's own items.
      if(int(abs(d(6))).eq.4) then
         lawar=lawyr+int(extnd(79))
         if(d(254).eq.1d0.or.(int(extnd(51)).eq.3.and.
     &      lawar.ge.1987.and.lawar.le.1997)) deducp=hided
      endif
      dedphs = 0.                                                               
      if(lawyr.le.1970.and.sepret.eq.2) then                                    
         nfile1 = 1                                                             
      else                                                                      
         nfile1 = nfile                                                         
      endif                                                                     
c Don't itemize unless this is a benefit                                        
      if(d(4).ne.-1d0.and.cded.gt.0.and.taxinc.le.0.and.
     &   agi-amex-zbr.le.0) then
         cded = 0.                                                              
         deduc= 0.                                                              
         excess =0.                                                             
      endif                                                                     
c Uncapped Schedule A income tax, as in law79.
      sttax=0d0
      if(cded.gt.0d0) sttax=d(50)
      salt=sttax
c IRC 3 (1963-64 Form 1040 line 10). Use the AGI band only for
c regular tax. Credit limits still use actual taxable income.
c Allow for binary roundoff at inclusive lower edges.
      tabagi=agix+64d0*epsilon(agix)*agix
      usetab=int(extnd(88)).eq.1.and.lawyr.le.1969.and.
     &       cded.eq.0d0.and.tabagi.lt.5000d0
      schedinc=taxinc
      if(usetab) then
         width=merge(25d0,50d0,tabagi.lt.3000d0)
         tabmid=width*(aint(tabagi/width)+.5d0)
c For separate returns assume both spouses can elect the
c larger deduction (lower tax in Tables IV and V).
         tabded=max(.1d0*tabmid,stdmin)
         schedinc=max(0d0,tabmid-tabded-amex)
c The 1960-63 table shares the joint column from four
c exemptions up, including $416 at $4,950 with four.
         if(lawyr.le.1963.and.exemps.ge.4d0) nfile1=2
      endif
      if (lawyr .le. 1963)                                                      
     &    call tax62(regtax,regrat,nfile1,schedinc)
      if (lawyr.eq.1964)                                                        
     &    call tax64(regtax,regrat,nfile1,schedinc)
      if (lawyr.ge.1965.and.lawyr.le.1970)                                      
     &    call tax70(regtax,regrat,nfile1,schedinc)
      if (lawyr.ge.1971.and.lawyr.le.1976)                                      
     &    call tax74(regtax,regrat,nfile1,sepret,taxinc)                        
      if(lawyr.eq.1977.or.lawyr.eq.1978)                                        
     &    call rtax77(regtax,regrat,nfile1,sepret,taxy)                         
      if(lawyr.eq.1979)                                                         
     &    call rtax79(regtax,regrat,nfile1,sepret,taxy)                         
      if(usetab) then
c The table is flat within each band. The CLI measures steps
c separately by differencing the two returns.
         regtax=anint(regtax)
         regrat=0d0
c Reg. 1.1-2(a). Only the 1960-63 schedules can reach 87%.
      else if(lawyr.le.1970.and.regtax.ge..87d0*taxinc) then
         regtax=.87d0*taxinc
         regrat=.87d0
      endif
      if(taxinc.eq.0) regrat=0.                                                 
      rgrate   =  regrat*100                                                    
c   Alternative computation of tax (for capital gains)                          
      acgtax = -1.                                                              
      garb1=0d0
      cgrate=0d0
      cg1=0d0
c Include capital gain distributions reported outside Schedule D.
c The section 163(d) adjustment is already reflected in capded.
      cgded=capded+caprat*max(0d0,d(18))
c Reg. 1.1201-1(b). The alternative replaces section 1 only.
      if(cgded.gt.0d0.and.lawyr.le.1978.and..not.usetab) then
        cg1=max(taxinc-cgded,0d0)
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
            call tax62(cgtx1,garb1,nfile1,cg1)
c The ceiling also applies to the partial tax on ordinary income.
            if(cg1.gt.0d0.and.cgtx1.ge..87d0*cg1) then
               cgtx1=.87d0*cg1
               garb1=.87d0
            endif
        endif                                                                   
c Reg. 1.1201-1(b),(e),(f). From 1970 the 25% rate applies
c to the first $50,000 ($25,000 MFS). No grandfathered sales.
c Tax the remaining half-gain at the top of the schedule,
c subject to transitional maximum rates in 1970 and 1971.
        cgtx2=.5d0*cgded
        cgtx3=0d0
        firstcg=25000d0/sepret
        if(lawyr.ge.1970.and.cgded.gt.firstcg) then
           cgtx2=.5d0*firstcg
           cgbase=max(0d0,taxinc-cgded+firstcg)
           if(lawyr.eq.1970) then
              call tax70(basetax,basert,nfile1,cgbase)
           else
              call tax74(basetax,basert,nfile1,sepret,cgbase)
           endif
           cgtx3=max(0d0,regtax-basetax)
           cgrate=regrat-basert
           if(lawyr.le.1971) then
              cgmax=merge(.295d0,.325d0,lawyr.eq.1970)
     &              *2d0*(cgded-firstcg)
              if(cgtx3.ge.cgmax) cgrate=0d0
              cgtx3=min(cgtx3,cgmax)
           endif
        endif
        acgtax=cgtx1+cgtx2+cgtx3
      endif
c Current-year preferences for Forms 4625 and 4726. There is
c no input history for the multi-year average on Form 4726.
      exded=0d0
      pref=0d0
      if(lawyr.ge.1970) then
         pref=cgded+d(81)
         if(lawyr.le.1971.and.cded.gt.0d0.and.d(57).gt.0d0) then
c Former section 57(a)(1) before the section 163(d) limit.
            portfolio=pre87income(d,divall,ints,lawyr)
            pref=pref+max(0d0,d(57)-portfolio)
         endif
         if(lawyr.eq.1976.and.cded.gt.0d0) then
c PL 94-455 sec. 301. Exclude medical and casualty deductions.
            adjded=deduc-edical-cas
            exded=max(0d0,min(agix,adjded)-.6d0*agix)
            pref=pref+exded
         endif
         pref=max(0d0,pref)
      endif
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
c Form 4726 takes a service loss off all earned income.
        psinc = d(11) + d17 + max(0.0d0,d(75))
c PL 94-455 sec. 302 includes pensions starting in 1977.
        if(lawyr.ge.1977) psinc = psinc+d(20)+d(72)
        psinc = psinc-d(138)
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
c Form 4726: use the same maximum rate for tax and its slope.
        earnedrt=merge(.6d0,.5d0,lawyr.eq.1971)
        etax=regtax-partax+earnedrt*etop+eacc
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
c Reg. 1.1348-2(d)(1), Form 4726. For the alternative tax,
c cap earned taxable income at ordinary taxable income. Only
c the ordinary income above that amount pays schedule rates.
        if(cgded.gt.0d0.and.cg1.gt.ebot) then
           combined=eacc+earnedrt*(min(eti,cg1)-ebot)
     &              +max(0d0,cgtx1-partax)+cgtx2+cgtx3
           if(combined.lt.altax) then
              altax=combined
              calt=3
           endif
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
c Only itemizers deduct gifts in these years.
      if(cded.eq.0d0) giftpct=0d0
      pchar=0d0
      if(giftpct.gt.0d0) pchar=1d0
      rchar=giftpct*rgrate*(1d0-pira)
c The 1976 general credit uses taxable income after the
c standard deduction. Its percentage starts at the floor and
c stops at the ceiling on the next dollar of income.
      rzbr=0
      if(cded.lt.1.and.int(calt).ne.2.and.pira.eq.0) then
       if(lawyr.ge.1972.and.lawyr.le.1976) then
            if(stdslope.gt.0d0) pzbr=1
            rzbr=rgrate*stdslope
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
      if(cded.eq.0d0) medpct=0d0
      pdical=merge(1d0,0d0,medpct.gt.0d0)
      rdical=medpct*(rgrate+rira)
      if(cded.eq.0d0) carepct=0d0
      rate=(rgrate+rira)*(1d0+carepct)+rdical-rchar-rzbr
      if(lawyr.le.1981.and.int(calt).eq.1.and.acgtax.lt.regtax.                      
     & and.pira.eq.0) then                                                      
         rate=(garb1+cgrate)*100*(1+medpct-giftpct+carepct)
      endif
c Marginal Tax Rate on Maximum Tax on Earned Income                             
      petax=0                                                                   
      retax=0.                                                                  
      if((int(calt).eq.2.or.int(calt).eq.3).and.agi.gt.0) then                            
         petax=1.                                                               
         rpref=0.                                                               
         if(exded.gt.0d0.and.pref.gt.30000d0) then
            rpref=giftpct-.6d0
            if(adjded.gt.agi) rpref=.4d0
         endif
         retax=100*(regrat-z+earnedrt+(z-earnedrt)*
     &         ((agi-psinc)*(agi-taxinc)/(agi*agi)+rpref))
c The extra deduction reduces taxable income at a fixed
c earned-income share. Only the wage changes that share.
         giftrt=100d0*(regrat+(earnedrt-z)*eratio)
         if(int(calt).eq.3) then
            if(eti.gt.cg1) then
               retax=100d0*(earnedrt+cgrate)
               giftrt=retax
            else
               savingrt=100d0*(regrat-garb1-cgrate)
               retax=retax-savingrt
               giftrt=giftrt-savingrt
            endif
         endif
         if(pira.eq.0) rate=retax*(1+medpct)-giftpct*giftrt
         if(pira.eq.1) rate=retax+rira                                          
      endif                                                                     
c IRC 51(b). The surcharge tables use tax less the retirement
c credit allowed before surcharge (1968 Schedule B, Part V,
c and 1969 Schedule R). Income averaging uses section 1.
      if(usetab.and.lawyr.ge.1968.and.calt.eq.0d0) then
         surbase=tax-min(d(32),max(0d0,tax-d(34)))
         tax=tax+tabsurcharge(lawyr,nfile1,surbase)
      else if(lawyr.eq.1968) then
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
c General tax credit
      gencr = 0.
      pgen = 0.
      rgen = 0.
      if(lawyr.eq.1975) then
        gencr = 30.*exemps
      else if(lawyr.eq.1976) then
c Form 1040 line 6d excludes age and blindness exemptions.
c Assume separate filers take the larger credit and their
c spouses also choose line 17b whenever they do.
        flat = 35.d0*basic
        pct = .02d0*taxinc
        gencr = max(flat,min(180.d0/sepret,pct))
        if(pct.ge.flat.and.pct.lt.180.d0/sepret.and.
     &     rgrate.gt.0) then
          pgen = 1.
          rgen = 2.d0*(rgrate+rira+rdical-rchar-rzbr)/rgrate
        endif
      endif
c  Credits                                                                      
c  Child care credit   chr = 20% for 1976-1979                                  
      chcr = 0.                                                                 
      chwage = 0.                                                               
      chmax = 0.                                                                
      ncccr=min(2,ncccr)
      if(lawyr.le.1975.and.int(abs(d(6))).eq.12)
     &   call savecare(d(64),careearn(d))
      if (lawyr.ge.1976) then                                                   
          if (ncccr.eq.1) chmax = 2000.                                         
          if (ncccr.eq.2) chmax = 4000.                                         
          chwage = careearn(d)
          call savecare(d(64),chwage)
          child = min(chmax,chwage,d(64))                                    
          chr = 0.2                                                             
          chcr = child * chr                                                    
      endif
      chcrbc=min(chcr,taxbc)                                                                     
c Section 37 from 1976. All Social Security is nontaxable.
      exagi=0.                                                                  
      eldlim = 0.
      eldrate = 0.
c Schedule RP and former section 37 share an earnings test.
      if(lawyr.eq.1976.and.ispuf) then
        pension = max(0.d0,d(20)+d(72))
        cut = 0.
        cutrate = 0.
        if(d(205).lt.62) then
          cut = max(0.d0,earned-900.d0)
          if(earned.ge.900) cutrate = 15.d0
        else if(d(205).lt.72) then
          cut = max(0.d0,.5d0*(earned-1200),earned-1450)
          if(earned.ge.1200) cutrate = 7.5d0
          if(earned.ge.1700) cutrate = 15.d0
        endif
      endif
c Spouses filing separately lived together during the year.
c A reported credit implies the 1976 election of former section
c 37 (PL 95-30 sec. 403), earnings history and qualifying income.
      if(lawyr.eq.1976.and.sepret.eq.2) then
        elder = 0.
        if(ispuf.and.d(32).gt.0) then
          rpbase = max(0.d0,1524.d0-d(91)-cut)
          eldrate = cutrate
c Before age 65 only public retirement income qualifies.
          if(d(9).eq.0.and.pension.lt.rpbase) then
            rpbase = pension
            eldrate = 0.
          endif
          eldlim = .15d0*rpbase
          elder = min(eldlim,d(32))
        endif
      else if(lawyr.eq.1976) then
        eldbase = 10000.d0
        if (nfile.ne.2.or.mstat.eq.5) eldbase = 7500.d0
        exagi = max(0.d0,agi-eldbase)
        if(agi.ge.eldbase.and.pira.eq.0) eldrate = 7.5d0
        eldlim = 2500.
        if(nfile.eq.2.and.d(9).gt.1) eldlim = 3750.
        eldlim = .15d0*max(0.d0,eldlim - .5*exagi - d(91))
        if(ispuf) then
c Schedule RP lines 1-6 limit a public retiree's credit by
c taxable pension and earnings. The reported amount identifies
c qualifying pensions and the spouses' allocation on joint returns.
          if(mstat.eq.2.and.d(9).lt.2) then
            rpbase = min(3750.d0,pension)
            if(d(9).eq.1.and.pension.gt.0) rpbase = 3750.d0
            if(d(9).eq.0.or..15d0*rpbase.gt.eldlim) then
              eldlim = .15d0*rpbase
              eldrate = 0.
            endif
          else if(d(9).eq.0) then
            rpbase = max(0.d0,2500.d0-d(91)-cut)
            eldrate = cutrate
            if(pension.lt.rpbase) eldrate = 0.
            eldlim = .15d0*min(pension,rpbase)
          endif
          elder = min(d(32),eldlim)
        else if(d(9).gt.0) then
          elder = eldlim
        else
c CSV cannot identify qualifying public retirement income.
          elder = 0.
        endif
      else                                                                      
        elder = d(32)                                                        
      endif                                                                     
c The age credit starts in 1976. Schedule R line 7 uses Form 1040
c line 18, after the general credit. Earlier retirement income
c credits are not elderly credits. CSV has ages but no claimed
c credit in d(32). As in law79, use Schedule R for these filers.
      eldallow=0d0
      if(lawyr.eq.1976) then
         eldroom=taxbc-gencr
         if(d(32).gt.0d0) eldroom=min(eldroom,d(32))
         eldallow=eldschr(d,lawyr,agi,0d0,eldroom)
      endif
c Political gifts can be credited only if not deducted.
      candid=0d0
      if(lawyr.ge.1972.and.(cded.eq.0.or.polcon.eq.0)) then
         canlim=25d0
         if(lawyr.le.1974) canlim=12.5d0
         if(lawyr.eq.1979) canlim=50d0
         if(mstat.eq.2) canlim=2*canlim
         candid=min(canlim,(d(35)+d(65))/2)
      endif
c Investment Credit                                                             
      invest =d(33)                                                          
c Foreign Tax Credit                                                            
c 1954 Code sections 33 and 34(b). Apply this credit first.
      forgn=d(34)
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
         divcr = min(divpct*min(divall,max(0.d0,taxinc)),
     &               max(0.d0,taxbc-forgn))
      endif
      credit = chcr+candid+elder+gencr+win+energy+invest+divcr+
     &         forgn+jobs+d(40)                                              
      crdnoa = credit                                                           
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
      credit = max(0.0d0,min(credit,tax))                                       
      tax    = max(0.0d0,tax-credit)                                            
      taxaft = tax                                                              
c Form 4625 lines 3-10 use regular tax after credits. Line 17
c applies the unused general, elderly, political, home purchase
c and child care credits, in that order, against minimum tax.
      addmin = 0.
      if(lawyr.eq.1976) then
        offset = max(10000.d0/sepret,
     &               .5d0*(tax+d(39)+d(40)+d(42)))
        credm = max(0.d0,gencr+elder+candid+energy+chcr-taxbc)
        addmin=max(0d0,.15d0*(pref-offset)-credm)
      endif
c While unused credits offset minimum tax, the regular tax
c and credit slopes still affect total liability.
      if(tax+addmin.eq.0) then
        rate=0.
        pgen=0.
        rgen=0.
      endif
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
      if(tax+addmin.gt.0.and.elder.gt.0.and.eldrate.gt.0.and.
     &   (.not.ispuf.or.eldlim.le.d(32))) then
        pold=1.
        rold=eldrate
      endif
      rate=rate+rold-rgen-rchild                                                
c  Earned Income Tax Credit                                                     
      earncr = 0.                                                               
      crmax = 400.                                                              
      ymax = 4000.                                                              
      rtbase = .1d0
      rtless = .1d0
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
c IRC 43(c)(1) requires a child. Use the federal under-19 count
c when ages or counts are supplied. Legacy records have only d(8).
         if((agevars.or.depvars).and.d(225).eq.0d0) earncr=0d0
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
      if(lawyr.ge.1970.and.lawyr.le.1975) then
c Form 4625 uses tax after credits once. Only credits left
c over after regular tax can offset minimum tax (1975 line 20).
         credm=max(0d0,gencr+elder+candid+energy-taxbc)
         offset=30000d0/sepret+tax+d(39)+d(40)+d(42)+d(80)
         addmin=max(0d0,.10d0*(pref-offset)-credm)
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
           if(palm.gt.0.and.pchar.gt.0) rate=(1-giftpct)*ralm
           if(pzbr.gt.0.and.palm.gt.0) rate=reic                                
      endif                                                                     
      if(lawyr.ge.1970.and.lawyr.le.1978) tax=tax+addmin
      if(lawyr.ge.1970.and.addmin.gt.0.and.almtax.lt.1) then
         if(lawyr.le.1975) then
            rate=rate-.10d0*(rate-reic)
         else if(offset.gt.10000d0/sepret) then
            rate=rate-rate*.5d0*.15d0
         endif
        if(chcr.gt.0) rate=rate-rchild
c The preference falls by 60% of additional AGI unless the
c adjusted deductions grow or are limited to AGI.
        if(lawyr.eq.1976.and.exded.gt.0.and.pira.eq.0) then
          rpref = giftpct-.6d0
          if(adjded.gt.agi) rpref = .4d0
          rate = rate+15.d0*rpref
        endif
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

c Surcharge on section 3 returns. All table amounts fall below
c the direct percentage cutoffs ($734 in 1968, $735 in 1969).
c IRS instructions, 1968 p. 10 and 1969 p. T-1.
      double precision function tabsurcharge(lawyr,nfile,adjusted)
      implicit none
      integer lawyr,nfile
      double precision adjusted,base,amount,pct
      base=145d0
      if(nfile.eq.2) base=290d0
      if(nfile.eq.3) base=220d0
      amount=aint(adjusted)
      pct=.1d0
      if(lawyr.eq.1968) then
c The 1968 thresholds follow the midpoint of each dollar,
c except that Table 1 starts its $23 row at $298.
         if(nfile.eq.1.and.amount.ge.298d0.and.amount.lt.300d0) then
            tabsurcharge=23d0
            return
         endif
         amount=amount+.5d0
         pct=.075d0
      endif
      tabsurcharge=anint(pct*max(0d0,min(amount,2d0*(amount-base))))
      end

c PL 91-172 sec. 201, Reg. 1.170A-8(d). Both property slots
c are appreciated property. Apply their shared limit from 1970,
c then allow only the room left after cash under the total cap.
      subroutine pre87gifts(d,lawyr,agix,cash,asset,giftpct)
      implicit none
      integer lawyr
      double precision d(255),agix,cash,asset,giftpct,limit,tol
      double precision totalpct
c Treat gifts as made to public charities. Through 1969
c section 170(b)(1) allows 20% plus another 10% for them.
      totalpct=merge(.3d0,.5d0,lawyr.lt.1970)
      limit=totalpct*agix
      cash=min(d(58),limit)
      asset=max(0d0,d(59)+d(60))
c giftpct is the increase in allowable gifts per extra AGI
c dollar. At a tie the smaller increase controls. Allow for
c roundoff in the comparison without rounding the deduction.
      tol=64d0*epsilon(agix)*agix
      giftpct=0d0
      if(lawyr.ge.1970) then
         if(asset.gt..3d0*agix+tol) giftpct=.3d0
         asset=min(asset,.3d0*agix)
      endif
      if(d(58)+asset.gt.limit+tol) giftpct=totalpct
      asset=min(asset,limit-cash)
      if(agix.le.0d0) giftpct=0d0
      end

c Schedule R for states. Use federal AGI, nontaxable benefits
c and the room left by that year's credit worksheet. Consistent with
c federal c(54) (IRC 22(e)(1) lived-together MFS convention), married
c separate returns (d(2) = 3 or 6) receive zero credit.
      double precision function eldschr(d,lawyr,agi,ssagi,room)
      implicit double precision (a-h,o-z)
      dimension d(255)
      eldschr=0d0
      if(d(9).le.0d0.or.room.le.0d0) return
      if(d(2).eq.3d0.or.d(2).eq.6d0) return
      initial=5000
      threshold=7500d0
      if(d(2).eq.2d0) then
         if(d(9).ge.2d0) initial=7500
         threshold=10000d0
      endif
      if(lawyr.lt.1984) initial=initial/2
      excess=max(0d0,agi-threshold)
      base=max(0d0,initial-(d(91)-ssagi)-.5d0*excess)
      eldschr=min(room,.15d0*base)
      end

c Arkansas 1987-97 beside a federal year before 1977, option 51 at 3:
c the state's own items count except for the couples of arkeep.
c Leave the marginal step out of the pension test.
      logical function aritem3(d,law)
      implicit double precision (A-H,O-Z)
      dimension d(255)
      common/mtrstep/fdiff,mtr
      p=d(20)+d(72)-merge(fdiff,0d0,mtr.eq.20.or.mtr.eq.72)
      aritem3=law.ge.1987.and.law.le.1997
     &   .and..not.(d(2).eq.2d0.and.anint(1d2*p).gt.6d5
     &   .and.((d(205).ge.55d0).eqv.(d(206).ge.55d0)))
      end
