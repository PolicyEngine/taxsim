 
******************************************************************************
c ******************************************************************************
c   Tax years 1986-2023, includes changes in the Tax Reform Acts of             
c   1986 and 97. (updated 04/15/21)                                             
c   diff between fed21a.for & fed21b.for: < $150k AGI limit for the unemployment
c   compensation exclusion                                                      
c   lawend = 2021                                                               
c ******************************************************************************
c ******************************************************************************
c                                                                               
      subroutine law87(d,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024)
      logical depwork,amt0102
      dimension cphas(7)
      data saltlim/10000d0/

      data cphas /
     &75000.d0,110000.d0,55000.d0,75000.d0,110000.d0,55000.d0,75000.d0/
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /alm/ almsp,almr1,almr2                                            
c Real property taxes paid before the itemized inputs are cleared.
      common/data51/d51
      common/comexe/isexe,agevars,depvars,ispuf
      common /newshr/                                                           
     &tax,agi,zbr,divall,fullcg,  capgn,capded,schede,coeff,retlim,             
     1iralim,ira,kghlim,keogh,ltg, dislim,adjust,drugs,hins,edical,             
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,             
     3dedint,twoded,almpay,dedphs,exded, pref,earny,psinc,exphs,exclnt,         
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,excl,altax,               
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,         
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,            
     7addprf,rate,chr,statax,fica,c76,pretax,untax,ssagi,excess,                
     8chcred,disab,amex,ssa,tax2, telcr,capinc,tamt1,tamt2,bp,                  
     9dagidw,hoperf,chcr1,wpaycr,dyeic,tenpct,misc,alminc,almrat,regrat,        
     &pded,rded,pexem,rexem,pssa,rssa,pira,rira,pdical,rdical,                  
     1pchar,rchar,pcht,rcht,pchild,rchild,peic,reic,palm,ralm,                  
     2prent,rrent,pmisc,rmisc,pcasu,rcasu,pdisab,rdisab,psave,rsave,            
     3pxmp,rxmp,c133,c134,pold,rold,taxbca,xl38,xl39,xl40,                      
     4amtnon,oldcr,paddcr,raddcr,pedu,redu,xitamt,hope,life,c150,               
     5rent,ymod,taxng,taxaft,taxnoa,taxnon,sch10,sch20,sch25,pdedy,             
     6bppamt,bppeic,crdlst,pwpay,rwpay,pmcare,rmcare,xl46,xl47,amtr5,           
     7amtr15,amtr25,dicare,tax3,setax,chcrbc,zbrst,taxltg,disqy,addmtx,         
     8ptded,ssearn,c183,c184,rmear,cares,rcare,eicme,addamt,tfica,         
     9ptcr,pptcr,rptcr,secded,c195,hagi,chcrst,c198,c199,c200,
     &sttaxr,t08crd,ssexcl,child,earnath,earnatw,rpay,saletax,
     &seficap,seficas,
     1otgh,totgw,sen,c214,sttax,dinc,salt,xlin9,senett,senets,
     3addsen,taxin1,eip1,eip2,eip3,busdis,c227,ssbast,ssbass,
     &schedmed,comadd(8),busraw,eldallow,amtphase,propsd,autosd,
     &baseage,careold,capold,eicold,rawcare,raweic,rawrate,
     &comadd2(5)
c 09.07.2016 please do not change the name c150 in law87                        
      dimension d(255),eapct(2001:last),exclds(1990:last)                    
      dimension bbrack(3,1987:last),almsep(1990:last),amtsep(1990:last)         
      dimension pinta(1987:1991),dstded(1987:last),almspf(2013:last)            
      dimension phas(1991:2012),zbrmin(1987:last),                              
     & phctcm(2018:last),phctch(2018:last)                                      
      dimension edphls(1998:last),edphhs(1998:last),hopelm(1998:last)           
      dimension edphlm(1998:last),edphhm(1998:last),uithrs(1987:last)           
c pass-through income deduction threshold                                       
      dimension phin(2018:last,2),phout(2018:2023,2)
c Premium Tax Credit -- form 8962 for yours 2014+
      dimension fpov(2014:last,2),apov(2014:last,2),hpov(2014:last,2)
c
      double precision iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg           
      double precision life,hope,newcr                                          
      integer dyr,sepret,amtage(1990:last)                                   
      logical in,agevars,depvars,isexe,ispuf,oldkids
c https://aspe.hhs.gov/topics/poverty-economic-mobility/poverty-guidelines/prior-hhs-poverty-guidelines-federal-register-references 
      data fpov/
     1  11490.d0,11670.d0,11770.d0,11880.d0,12060.d0,12140.d0,12490.d0,
     1  12880.d0,13590.d0,14580.d0,15060.d0,
     2  4020.d0,4060.d0,2*4160.d0,4180.d0,4320.d0,4420.d0,4540.d0,
     2  4720.d0,5140.d0,5380.d0/
      data apov/
     1  14350.d0,14580.d0,14720.d0,14840.d0,15060.d0,15180.d0,15600.d0,
     1  4*15950.d0,
     2  5030.d0,5080.d0,2*5200.d0,5230.d0,5400.d0,5530.d0,4*5600.d0/
      data hpov/
     1  13230.d0,13420.d0,13550.d0,13670.d0,13860.d0,13960.d0,14380.d0,
     1  4*14860.d0,
     2  4620.d0,4670.d0,2*4780.d0,4810.d0,4970.d0,5080.d0,4*5150.d0/
      data eapct/3*.10d0,21*.150d0/                                             
      data phctch/7*200000.d0/                                                  
      data phctcm/7*400000.d0/                                                  
      data phin/                                                                
     8   157500.d0,160700.d0,163300.d0,164900.d0,170050.d0,182100.d0,                   
     4   191950.d0,
     8   315000.d0,321400.d0,326600.d0,329800.d0,340100.d0,364200.d0,
     4   383900.d0/                   
c phout is unused
      data phout/                                                               
     8   207500.d0,210700.d0,213300.d0,214900.d0,220500.d0,232100.d0,                            
     8   415000.d0,421400.d0,426600.d0,429800.d0,440100.d0,464200.d0/
      data zbrmin/4*500.d0,550.d0,3*600.d0,3*650.d0,3*700.d0,                     
     1 3*750.d0,2*800.d0,2*850.d0,  900.d0,4*950.d0,2*1000.d0,                  
     & 4*1050.d0, 3*1100,1150,1250,1300/                                                    
      data pinta    /.65d0,.40d0,.20d0,.10d0,0d0/
      data almspf    /179500.d0,182500.d0,185400.d0,186300.d0,187800.d0,        
     &                191100.d0,194800.d0,197900.d0,199900.d0,                  
     2                206100.d0,220700.d0,232617.d0/              
                                  
c https://crsreports.congress.gov/product/pdf/RL/RL34498
      data dstded   /      
     7           600.d0,  600.d0,  600.d0,  650.d0,
     1  650.d0,  700.d0,  700.d0,  750.d0,  750.d0,
     6  800.d0,  800.d0,  850.d0,  850.d0,  850.d0,
     1  900.d0,  900.d0,  950.d0,  950.d0, 1000.d0,
     6 1000.d0, 1000.d0, 1050.d0, 1100.d0, 1150.d0,
     1 1150.d0, 1150.d0, 1200.d0, 1200.d0, 1250.d0,
     6 1250.d0, 1250.d0, 1300.d0, 1300.d0, 1300.d0,
     1 1350.d0, 1400.d0, 1500.d0, 1550.d0/

      data phas  /100000.,105250.,108450.,111800.,114700.,117950.,              
     &            121200.,124500.,126600.,128950.,132950.,137300.,              
     &            139500.,142700.,145950.,150500.,156400.,159950.,              
     &         2* 166800.,2*169550./                                            
      data bbrack /750., 600., 750., 750., 600., 750., 750., 600., 750.,        
     &             800., 650., 800., 850., 650., 850., 900., 700., 900.,        
     &             900., 700., 900., 950., 750., 950., 950., 750., 950.,        
     &            1000., 800.,1000.,1000., 800.,1000.,1050., 850.,1050.,        
     &            1050., 850.,1050.,1100., 850.,1100.,1100., 900.,1100.,        
     &            1150., 900.,1150.,1150., 950.,1150.,1200., 950.,1200.,        
     &            1250.,1000.,1250.,1250.,1000.,1250.,1300.,1050.,1300.,        
     &            1350.,1050.,1350.,1400.,1100.,1400.,1400.,1100.,1400.,        
     &            1450.,1150.,1450.,1450.,1150.,1450.,1500.,1200.,1500.,        
     &            1550.,1200.,1550.,1550.,1250.,1550.,1550.,1250.,1550.,        
     &            1550.,1250.,1550.,1600.,1300.,1600.,1650.,1300.,1650.,        
     &            1650.,1300.,1650.,1700.,1350.,1700.,1750.,1400.,1750., 
     &            1850.,1500.,1850.,1950.,1550.,1950./                                            
      data edphls /4*40000.d0,2*41000.d0,42000.d0,43000.d0,45000.d0,            
     &    47000.d0,  48000.d0,2*50000.d0,51000.d0,52000.d0,53000.d0,            
     &    54000.d0,2*55000.d0,  56000.d0,57000.d0,58000.d0,5*59000.d0/          
      data edphhs /4*50000.d0, 2*51000.d0,52000.d0,53000.d0,55000.d0,           
     &    57000.d0,  58000.d0, 2*60000.d0,61000.d0,62000.d0,63000.d0,           
     &    64000.d0,2*65000.d0,   66000.d0,67000.d0,68000.d0,5*69000.d0/         
      data edphlm /4*80000.d0,   82000.d0,   83000.d0,   85000.d0,              
     &    87000.d0,  90000.d0,   94000.d0,   96000.d0,2*100000.d0,              
     &   102000.d0, 104000.d0,  107000.d0,  108000.d0,2*110000.d0,              
     &   112000.d0, 114000.d0,  116000.d0, 5*118000.d0/                         
      data edphhm /4*100000.d0, 102000.d0,  103000.d0,  105000.d0,              
     &   107000.d0,  110000.d0, 114000.d0,  116000.d0,2*120000.d0,              
     &   122000.d0,  124000.d0, 127000.d0,  128000.d0,  130000.d0,              
     &   131000.d0,  132000.d0, 134000.d0,  136000.d0,5*138000.d0/              
      data hopelm/8*1000.d0,2*1100.d0,1200.d0,2*2500.d0,14*2000.d0/             
      data exclds /6*1000.d0,2*1300.d0,5000.d0,5100.d0,5200.d0,5350.d0,         
     &       5500.d0,5600.d0,  5750.d0,5850.d0,6050.d0,6250.d0,6400.d0,         
     &     2*6700.d0,6800.d0,  6950.d0,7150.d0,7250.d0,7400.d0,7400.d0,         
     &       7500.d0,7600.d0,  7700.d0,7800.d0,7900.d0,3*8200.d0/                       
      data almsep/                                                              
     &     3* 20000.d0, 8* 22500.d0, 2* 24500.d0, 3* 29000.d0,                  
     &        31275.d0,    33125.d0,    34975.d0,    35475.d0,                  
     &        36225.d0,    37225.d0,    39375.d0,    40400.d0,                  
     &        41050.d0,    41700.d0,    41900.d0,    42250.d0,                  
     &        54700.d0,    55850.d0,    56700.d0,    57300.d0,
     &        59050.d0,    63250.d0,    66650.d0/                  
      data amtsep/                                                              
     &     3*155000.d0, 8*165000.d0, 2*173000.d0, 3*191000.d0,                  
     &       200100.d0,   207500.d0,   214900.d0,   216900.d0,                  
     &       219900.d0,   223900.d0,   232500.d0,   238550.d0,                  
     &       242450.d0,   246250.d0,   247450.d0,   249450.d0,                  
     &       718800.d0,   733700.d0,   745200.d0,   752800.d0,
     &       776100.d0,   831150.d0,   87603.d0 /                               
c      data amtage /16*14,2*18,14*24/                                           
      data amtage /16*14,2*18,10*24,7*0/                                        
      data uithrs /22*0.d0,2400.d0,10*0.d0,10200.d0,4*0.d0/                     
c Public Law 116-94, Div O, section 501, suspended the special exemption limit  
c that would have applied in 2019 (and retroactively in 2018) to certain children
c please change lawend to 2024 when 2024 update comes up  
      amt0102 = in(lawyr,2001,2002)
      lawend = lawyr                                                            
      if(lawyr.gt.2024) lawend = 2024                                           
      gencr = 0.                                                                
      xndx = xndxa(lawyr)                                                       
      dyr = int(d(103))                                                   
      blind = d(09)+d(10)                                                 
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)                     
c  Where MSTAT is d(2)                                                       
c       V1    is the value of Filing if single                                  
c       V2    is the value of Filing if filing jointly                          
c       V3    is the value of Filing if head of household                       
c       V4    is the value of Filing if filing separately                       
c                                                                               
c  Marital status and sepret                                                    
      mstat = int(d(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      nfile = int(filing(mstat,1.,2.,3.,2.))                                    
      propsd=0d0
      autosd=0d0
      if(lawyr.le.lawend) then                                                  
        exema  = exem(lawyr)                                                    
        zbrmia = zbrmin(lawyr)                                                  
        zbr = zbrack(nfile,lawyr)/sepret
        agesd = bbrack(nfile,lawyr)*blind
c IRC 63(c)(7) allows $500 of real property tax ($1,000 joint).
        if(in(lawyr,2008,2009).and.int(extnd(49)).ne.51)
     &    propsd=min(max(0d0,d51),max(1d0,d(7))*500d0)
c Schedule L includes qualified new motor vehicle taxes.
        if(in(lawyr,2009,2010)) autosd=max(0d0,d(55))
        if(lawyr.ge.1998) hplm = hopelm(lawyr)                                  
        if(lawyr.ge.1991.and.lawyr.le.2012) phasa  = phas(lawyr)                
        dstdea = dstded(lawyr)                                                  
        if(lawyr.ge.1990) exds = exclds(lawyr)                                  
        if(lawyr.ge.1990) almspr = almsep(lawyr)                                
        if(lawyr.ge.1990) amtsp = amtsep(lawyr)                                 
      else                                                                      
        exema  = exem(lawend)*xndx/xndxa(lawend)                                
        zbrmia = zbrmin(lawend)*xndx/xndxa(lawend)                              
        zbr = zbrack(nfile,lawend)/sepret*xndx/lawend
        agesd = bbrack(nfile,lawend)*blind*xndx/lawend
        dstdea = dstded(lawend)*xndx/xndxa(lawend)                              
        hplm = hopelm(lawend)*xndx/xndxa(lawend)                                
        exds = exclds(lawend)*xndx/xndxa(lawend)                                
        almspr = almsep(lawend)*xndx/xndxa(lawend)                              
        amtsp = amtsep(lawend)*xndx/xndxa(lawend)                               
      endif      
      capded = 0.                             
c  Income terms used in imputation modules (see taxsim.ndx)                     
c  Long Term CAPITAL GAINS                                                      
c  1987-1996 gains treated as ordinary income, 28% top rate                     
c  1997-2000 20% maximum rate after 5/3/97 (10% for 15% bracket)                
c  Beginning 2001, 18% maximum rate (8% for 15% bracket) for assets             
c  held 5 years or more                                                         
c  For 1997, 1/3 of LTG changed to short to reflect transition year             
c  and holding period of 18 months after Jun97; ignore collectibles             
c                                                                               
      gshort = d(68)                                                         
      glong = d(70)                                                          
      fullcg = gshort+glong                                                     
      if(lawyr.ge.1997) fullcg = fullcg + d(18)                              
      capgn = fullcg                                                            
      capgn = max(capgn,-3000.0d0/sepret)                                       
      ltg = 0.                                                                  
      if(lawyr.ge.1997.and.fullcg.gt.0.) then                                   
         if(glong+d(18).gt.0..and.gshort.ge.0.) ltg = glong+d(18)         
         if(glong+d(18).gt.0..and.gshort.lt.0.) ltg = fullcg                 
      endif                                                                     
c HDP                                                                           
      if(d(176)+d(177).gt.0) then                                         
        divall = d(12)                                                       
        divq = d(12) - d(177)                                             
        divo = d(177)                                                        
      else                                                                      
        divall = d(12)                                                       
        divq = .67*d(12)                                                     
        divo = .33*d(12)                                                     
      endif                                                                     
c For the 2001-02 exemption worksheet and the regular income
c limit in AMT, remove TAXSIM's input offset before computing AGI.
c Option 49 may already have zeroed the entire dividend.
      if(amt0102.and..not.ispuf.and.int(extnd(49)).ne.12)
     &   divall = divall-.001d0
      if(lawyr.ge.2003) then                                                    
        if(ltg.ge.0.0d0) then                                                   
          ltg = ltg + divq                                                      
        else                                                                    
          ltg = divq                                                            
        endif                                                                   
      endif                                                                     
c  Schedule E is given without rent income or loss here                         
      schede = d(74)+d(75)+d(76)+d(77)+d(78)+d(79)            
     & +d(213)                                                               
      rent = d(73)                                                           
      if(rent.ge.0) schede = schede+rent                                        
c extnd(86) : use d(142) instead of schede                                   
      if(extnd(86).gt.0.0d0) then                                               
         schede = d(142)                                                     
         rent = 0.                                                              
      endif                                                                     
      untax = d(82)                                                          
c ARRA section 1007. Form 1040 line 19 excludes $2,400 per recipient.
c The primary gets the balance of d(82), including any mtr=82 step.
      if(lawyr.eq.2009.and.extnd(44).eq.0d0.and.untax.gt.0d0) then
         sui=0d0
         if(mstat.eq.2) sui=d(180)
         untax=max(0d0,untax-sui-uithrs(lawyr))
     &        +max(0d0,sui-uithrs(lawyr))
      endif
      call form461(d,lawyr,schede,extnd(86).gt.0d0,d17,busdis,
     &             eblnii,ptbus,ptsst)
      busraw = d17+schede
      ti = d(11)+divall+d(14)+d(20)+
     & d(22)+d(23)+d(72)+capgn+                      
     & d(21)+d(24)+d(19)+d(224)
      ti=ti+(d17+schede+busdis)
      if(lawyr.ne.2020) ti = ti + untax
c  Keoughs & ira                                                                
c  next 2 c lines is for heritage                                               
c Section 404(a)(8). Nonbusiness income (d(21)) cannot
c support the dependent filer's self-employed plan deduction.
      if(d(105).gt.0) then
         retlim=.15d0*max(0d0,d17)
      else
         retlim=max(0d0,.15*(d17+d(76)+d(21)))
     &          +.15*max(d(145)-d(114),0d0)
      endif
c IRC 404 and 415(c) apply per participant, including dependents.
      kghmax = 30000.d0*max(1d0,d(7))
      keogh = min(retlim,kghmax,d(28))                                       
      if(extnd(86).gt.0.0d0)  keogh = d(28)                                  
      ira = 0.                                                                  
      iramax = 2000.                                                            
      if(lawyr.ge.2002.and.lawyr.le.2004) iramax = 3000.                        
      if(lawyr.ge.2005.and.lawyr.le.2007) iramax = 4000.                        
      if(lawyr.ge.2008.and.(lawyr.le.2012.or.extnd(2).eq.1))                    
     & iramax = 5000.                                                           
      if(lawyr.ge.2013.and.lawyr.le.2015) iramax = 5500.                        
      if(lawyr.gt.2015) iramax = 5500*xndxa(lawyr)/xndxa(2015)                  
c for joint returns                                                             
      if(mstat.eq.2) then                                                       
        if(lawyr.le.1996) then                                                  
          wife =min(d(119),d(120))                                        
          husb =max(d(119),d(120),d(11)+d17-wife)                      
          husmax = min(husb,iramax)                                             
          wifmax = min(wife,iramax)                                             
          if (wifmax.lt.250.) wifmax = 250.                                     
          iramax = husmax + wifmax                                              
        else                                                                    
          iramax = d(7)*iramax                                               
        endif                                                                   
      endif                                                                     
      ira = min(iramax,d(29))                                                
c Other adjustments
      exagi = max(0.0d0,ti-15000.)                                              
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      disab = min(d(25),dislim)                                              
      pdisab =0.                                                                
      if(disab.lt.d(25).and.dislim.gt.0) pdisab=1.                           
      amov = 0.                                                                 
      if(lawyr.ge.1994) amov = d(26)                                         
c Save the SE tax included in tfica before option 87 replaces setax.
      actc_seca = setax
      if(extnd(87).gt.0) setax = d(43)
c sstax computes the 2011-2012 SE deduction separately by spouse.
      seded = .5d0*setax
      if(lawyr.eq.2011.or.lawyr.eq.2012) seded = c214
c Earned income (sec. 32(c)(2)): d17 already excludes S corporations.
c Keep nonprop in earnings, including taxable fellowships.
      earny=max(0d0,d(11)+d17+d(21)-seded)
      earned = earny
c Total adjustments
      adjust = disab+keogh+d(30)+d(62)+d(124)+amov+d(27)
      if(lawyr.ge.1990) adjust = adjust+seded
      agi = ti-adjust
c rate (such as .2 times secondary earnings) (extnd(69))                        
c maximum earning eligible for deduction     (extnd(70))                        
c rate of clawback per 1000 of AGI           (extnd(71))                        
c threshold to start clawback                (extnd(72))                        
      twoded = 0.                                                               
      if (mstat.eq.2) then                                                      
         wife = max(0.d0,min(d(85),d(86)))                                
         sed1 = max(0.d0,                                                       
     &   extnd(69)-max(0.d0,extnd(71)*(agi-extnd(72))/1e3))                     
         twoded = max(0.d0,sed1*min(wife,extnd(70)))                            
      endif                                                                     
      adjust = adjust + twoded                                                  
      agi = agi - twoded                         
c Passive loss limitations apply only to rental losses                          
c Non-rental losses are considered allowable if reported by the SOI             
c Pensions in AGI:  d(20)+d(72)   Total pensions:  d(139), not used    
c Rental loss phaseout                                                          
      prent=0.                                                                  
      if(rent.lt.0) then                                                        
         phase1 = 100000./sepret                                                
         phase2 = 150000./sepret                                                
         if(agi.lt.phase1)  rent = max(-25000.0d0/sepret,rent)                  
         if (agi.ge.phase2) rent = 0.                                           
         if (agi.lt.phase2.and.agi.ge.phase1) then                              
c rent = rent*(phase2-agi)/(50000./sepret) -- old calculations                  
c form 8582 Passive activity loss limitations (Part II)                         
            excess = phase2 - agi                                               
            alimit = min(.5*excess,25000.d0/sepret)                             
            arent = -rent                                                       
c 'arent' and 'alimit' are positive amounts                                     
            rent = -min(arent,alimit)                                           
            prent=1                                                             
         endif                                                                  
         if(extnd(58).gt.0) prent = 0                                           
         ti = ti + rent                                                         
         agi = agi + rent                                                       
         schede = schede + rent                                                 
      endif    
c Phaseout of ira                                                               
      phaira = filing(mstat,25000.,40000.,25000.,20000.)*xndx                   
      if(lawyr.eq.1997) phaira=filing(mstat,35000.,50000.,35000.,35000.)        
      if(lawyr.eq.1998) phaira=filing(mstat,40000.,60000.,40000.,40000.)        
      if(lawyr.eq.1999) phaira=filing(mstat,41000.,61000.,41000.,41000.)        
      if(lawyr.eq.2000) phaira=filing(mstat,42000.,62000.,42000.,42000.)        
      if(lawyr.eq.2001) phaira=filing(mstat,43000.,63000.,43000.,43000.)        
      if(lawyr.eq.2002) phaira=filing(mstat,44000.,64000.,44000.,44000.)        
      if(lawyr.eq.2003) phaira=filing(mstat,50000.,70000.,50000.,50000.)        
      if(lawyr.eq.2004) phaira=filing(mstat,55000.,75000.,55000.,55000.)        
      if(lawyr.eq.2005) phaira=filing(mstat,60000.,80000.,60000.,60000.)        
      if(lawyr.eq.2006) phaira=filing(mstat,60000.,85000.,60000.,85000.)        
      if(lawyr.eq.2007)phaira=filing(mstat,62000.,103000.,62000.,62000.)        
      if(lawyr.eq.2008)phaira=filing(mstat,63000.,105000.,63000.,63000.)        
      if(lawyr.eq.2009)phaira=filing(mstat,65000.,105000.,65000.,65000.)        
      if(lawyr.eq.2010)phaira=filing(mstat,66000.,109000.,66000.,66000.)        
      if(lawyr.eq.2011)phaira=filing(mstat,66000.,110000.,66000.,66000.)        
      if(lawyr.eq.2012)phaira=filing(mstat,68000.,112000.,68000.,68000.)        
      if(lawyr.eq.2013)phaira=filing(mstat,69000.,115000.,69000.,69000.)        
      if(lawyr.eq.2014)phaira=filing(mstat,70000.,116000.,70000.,70000.)        
      if(lawyr.ge.2015.and.lawyr.le.2016)                                       
     &                 phaira=filing(mstat,71000.,118000.,71000.,71000.)        
      if(lawyr.ge.2017) then                                                    
      phaira=filing(mstat,71000.,118000.,71000.,71000.)*xndx/xndxa(2016)        
      endif                                                                     
      range = 10000.                                                            
      agira=agi                                                                 
      if (agi.gt.phaira) then                                                   
         agira=agi                                                              
         ira = ira*(1.-(agi-phaira)/range)                                      
         if (ira.lt.0.) ira = 0.                                                
      endif                                                                     
      if(extnd(86).gt.0.0d0)  ira = d(29)                                    
      agi = agi - ira          
      adjust = adjust + ira                                                     
c SSB in agi                                                                    
      ssa = max(0.0d0,d(91))                                                 
      ssagi = 0.                                                                
      pssa=0.                                                                   
      if (ssa.gt.0.) then                                                       
c d(41) holds nontaxable transfers. They do not count as income
c for the Social Security benefits worksheet under section 86.
         ymod = agi+.5*ssa
         if(lawyr.eq.2020) ymod = ymod + d(82)                               
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)                         
         if(extnd(17).ne.0.0d0) ssexcl =                                        
     &    filing(mstat,25000.,32000.,25000.,0.)*xndxa(lawyr)/xndxa(1984)        
         if (lawyr.le.1993) ssagi = min(ssa,max(0.0d0,ymod-ssexcl))*.5          
         if (lawyr.ge.1994) then                                                
             xlin9 = max(0.0d0,ymod-ssexcl)                                     
             xlin11 = max(0.0d0,xlin9 -                                         
     &       filing(mstat,9000.,12000.,9000.,0.))   
             xlin13 = .5 *                                                      
     &        min(xlin9,filing(mstat,9000.,12000.,9000.,0.))  
             xlin14 = min(xlin13, .5*ssa)
             ssagi = min(.85d0*ssa, xlin14 + .85d0*xlin11)
c Next formulas have economics sense                                            
c           ssexcl1 =  ssexcl+filing(mstat,9000.,12000.,9000.,0.)               
c           if(ymod.ge.ssexcl.and.ymod.le.ssexcl1) then                         
c              ssagi = .5*(ymod-ssexcl,ssa)                                       
c           else if(ymod.gt.ssexcl1) then                                       
c        ssagi2 = min(.85*(ymod-ssexcl1)+.5*min(ssexcl1-ssexcl,.85*ssa))         
c           endif        
         endif                                                                  
         if(extnd(86).gt.0.0d0.and.sepret.eq.2) then
            ssagi = d(92)
c Flag the supplied c(79) for state calculations.
            c227 = 1d0
         endif
         agi = agi + ssagi                                                      
         ti = ti + ssagi                                                        
         if(lawyr.ge.1994) then                                                 
           if(ssagi.gt.0.and..85d0*ssa.gt.xlin14+.85d0*xlin11)
     &        pssa = 1
         else                                                                   
           if(ssa.gt.ymod-ssexcl.and.ymod.gt.ssexcl) pssa=1                     
         endif                                                                  
      endif                                                                     
      pssa1=0.                                                                  
      pssa2=0.                                                                  
      if(pssa.eq.1.and.lawyr.ge.1994) then                                      
       if(xlin9.gt.filing(mstat,9000.,12000.,9000.,0.))then                     
          pssa1=1                                                               
       else if(xlin9.lt.filing(mstat,9000.,12000.,9000.,0.).and.                
     &   xlin13.lt..5*ssa) then                                                 
          pssa2=1.                                                              
        endif                                                                   
      endif                                                                     
      if(lawyr.le.1993) pssa2=pssa                                              
      dagidw = 1. + pssa1*.85 + pssa2*.5 + pdisab                               
     &+ prent*abs(max(d(73),-25000.0d0/sepret))/(50000.0d0/sepret)           
c 2020 CARES has $10200 unemployment exemption for a taxpayer(and spouse) if mod
      if(lawyr.eq.2020.and.untax.gt.0.d0) then
        call agiclean(d,lawyr,uioff,uiagi)
        call phasescale(d,lawyr,uioff,.false.,uiscale)
        uitol=64d0*epsilon(uiagi)*uiscale
        if(uiagi-150000.d0.lt.-uitol) then
           exclw = min(d(180),uithrs(lawyr))
           exclh = max(0.d0,min(untax - d(180),uithrs(lawyr)))
           excl = exclw + exclh
           untax = untax - excl
        endif
        agi = agi + untax
        ti = ti + untax
      endif  
      agix = max(0.0d0,agi)               
      if(lawyr.ge.1998.or.int(extnd(88)).eq.1)
     &   call phasebase(d,lawyr,phagi,agitol)
c Itemized Deductions                                                           
c Charitable contributions                                                      
      pchar=0.                                                                  
      pchar1=0.                                                                 
      pchar2=0.                                                                 
      cash = d(58)                                                           
      asset = d(59)+d(60)                                                 
      alim50 = .5*agix                                                          
c Pub. 526 (2020 and 2021), p. 15: elected cash is limited to
c AGI less other deductible contributions.
      if(lawyr.eq.2020.or.lawyr.eq.2021) then
         alim50 = agix
         othergift = min(.3*agix,max(0d0,asset))
         cash = min(max(0d0,cash),agix-othergift)
      endif
      unchar = 0.                                                               
      if (agi.lt.0.) then                                                       
         cash = 0.                                                              
         asset = 0.                                                             
      else                                                                      
         if (cash.gt.alim50) then                                               
            cash = alim50                                                       
            asset = 0.                                                          
            pchar1=1                                                            
         else                                                                   
            unchar = alim50 - cash                                              
            if(asset.gt..3*agi.and.unchar.gt..3*agi) pchar2=1                   
            if(unchar.lt.asset.and.unchar.lt..3*agi) pchar1=1                   
c            asset = min(asset,.3*agi,unchar)                                   
c            asset = max(0.0d0,asset)                                           
         endif                                                                  
      endif                                                                     
      asset = min(.3*agix,asset)                                                
      char = min(alim50,cash+asset)                                             
      char = max(0.0d0,char)                                                    
      pchar=pchar1+pchar2                                                       
c Miscelleneous deduction                                                       
      misc = d(63)                                                           
      misc = max(0.0d0,misc-.02*agix)                                           
c TCJA eliminates misc ded subject to 2% floor                                  
      if(lawyr.ge.2018.and.lawyr.le.2025) misc = 0.d0                           
      pmisc=0                                                                   
      if(misc.gt.0) pmisc=1                                                     
c Schedule A lines 1-4. In 2013-16 the 7.5% floor applies only
c if the taxpayer or spouse was at least 65 (IRC 213).
      efloor = .075d0
      if(in(lawyr,2013,2016).and.d(9).lt.1) efloor = .1d0
      edical = max(0d0,d(47)+d(48)+d(49)-efloor*agix)
c Form 6251 uses 10% for all ages through 2016, then the same
c floor as Schedule A (IRC 56(b)(1)(B)).
      amedadd = 0d0
      if(lawyr.le.2016.and.efloor.eq..075d0)
     &   amedadd = min(.025d0*agix,edical)
c Casuaty or Theft Losses                                                       
      casu = max(0.0d0,d(61)-100.)                                           
      casu = max(0.0d0,casu-.1*agix)                                            
      if(lawyr.eq.2009) casu = max(0.0d0,d(61)-max(500.0d0,.1*agix))         
c Form 4952. Separate gross personal interest first. The
c miscellaneous expense above the 2% floor reduces line 6.
      persin=min(d(57),2000d0)
      if(dyr.ge.1987) persin=d(121)
      busint=max(0d0,d(57)-persin)
      xid=form4952income(d,lawyr,divo,fullcg)
      dedint=min(busint,max(0d0,xid-misc))
      if(lawyr.le.1990) then
c TRA 1986 section 511. Only the first $10,000 ($5,000 MFS)
c of excess interest qualifies for the transition percentage.
         dedint=dedint+pinta(lawyr)*
     &          min(busint-dedint,10000d0/sepret)
         persin=pinta(lawyr)*persin
      else
         persin=0d0
      endif
c Section 56(b)(1)(C). Refigure for AMT without miscellaneous
c expenses or the transition allowance.
      amtadj=dedint-min(busint,xid)
      busint=dedint
      dedint=d(56)+busint+persin
      xmov = d(26)
      sttaxr=0.d0                                                           
      if (lawyr.ge.1994) xmov = 0                                               
      sttax=d(51)+d(50)+d(54)                                       
      deduc1=0
      if(lawyr.le.2017) then          
         sttax = d(50)       
         salt=sttax                                                
         if(lawyr.ge.2004.and.lawyr.le.2013) sttax = max(sttax,d(52))        
         deduc1 = char+sttax+d(51)+d(54)+d(56)+
     &            misc+busint+persin+d(66)+xmov
      else                                                                      
c 2018+ state and local taxes and Real estate property taxes                    
c and Personal property taxes are now capped at $10K on Sch A                   
c         sttax = min(saltlim/sepret,d(51)+d(50)+d(54))               

         d52=saletx(d,lawyr)
         sttax=d(51)+max(d52,d(50))+d(54)
         salt=sttax 
         stxlim= saltlim/sepret
         sttaxr=max(0.d0,sttax-stxlim)
         if(extnd(8).gt.0) then 
            saltcap=extnd( 8)
            saltpob=extnd( 9)
            saltpor=extnd(10)/100d0
            saltmin=extnd(11)
            stxcap=max(saltmin,saltcap-saltpor*(agi-saltpob))
            stxcap=max(10000d0,stxcap)
            stxlim=stxcap/sepret
         endif 
         if(extnd(8).eq.-1) stxlim=0
         sttax=min(stxlim,sttax)
         deduc1 = sttax+d(56)+char+busint+d(66)
      endif

c Motor Vehicle tax is a part of itemized deductions                            
      if(lawyr.eq.2009.or.lawyr.eq.2010) deduc1 = deduc1+d(55)               

      deduc2 = casu+edical+d(53)
c deducp - total amount of item. deductions before phaseout.                    
c Needed for state tax calculator                                               
      deducp = deduc1+deduc2
c Schedule A medical deduction in gross items, even when the
c federal return takes the standard deduction.
      schedmed = edical
c Deductions phase-out indicator                                                
      pded = 0.                                                                 
      dedphs = 0.                                                               
      dlim1 = 0.                                                                
      dlim2 = 0.   
      if (lawyr.ge.1991.and.lawyr.le.2017) then                                 
c Pease Limitations; no limitations 2018+                                       
         if(lawyr.le.2012) then                                                 
            phase = phasa/sepret                                                
         else if (lawyr.eq.2013) then                                           
            phase = filing(mstat,250000.,300000.,275000.,150000.)               
         else if (lawyr.eq.2014) then                                           
            phase = filing(mstat,254200.,305050.,279650.,152525.)               
         else if (lawyr.eq.2015) then                                           
            phase = filing(mstat,258250.,309900.,284050.,154950.)               
         else if (lawyr.eq.2016) then                                           
            phase = filing(mstat,259400.,311300.,285350.,155650.)               
         else if (lawyr.eq.2017) then                                           
            phase = filing(mstat,261500.,313800.,287650.,156900.)               
         endif            
         dlim1 = .03*max(0.0d0,agi-phase)
c Section 68(c)(2) protects only the deductible amount.
c Save the amount subject to limitation for the UT worksheet.
         exded=max(0d0,deduc1-busint-d(168))
         dlim2 = .8*exded
         if(lawyr.eq.2006.or.lawyr.eq.2007)then                                 
            dlim1 = 2*dlim1/3                                                   
            dlim2 = 2*dlim2/3                                                   
         endif                                                                  
         if(lawyr.eq.2008.or.lawyr.eq.2009) then                                
            dlim1 = dlim1/3                                                     
            dlim2 = dlim2/3                                                     
         endif                                                                  
         if(lawyr.ge.2010.and.lawyr.le.2012) then                               
            dlim1 = 0.                                                          
            dlim2 = 0.                                                          
         endif                     
         dedphs = min(dlim1,dlim2)                                              
         deduc1 = deduc1 - dedphs                                               
         if(dedphs.gt.0.and.dedphs.lt.dlim2) pded = 1                           
         if(dedphs.gt.0.and.dedphs.lt.dlim2) pdedy = 1                          
         if((pchar.eq.1.or.pmisc.eq.1).and.dedphs.eq.dlim2.                     
     &    and.dedphs.gt.0) pded=1                                               
      endif                                                                     
      deduc = max(0.0d0,deduc1+deduc2)
c MSF wants a limit for itemized deductions                                     
      if(extnd(61).gt.0) deduc = min(deduc,extnd(61))                           
      if(lawyr.le.lawend) then                                                  
       c141 = zbrack(1,lawyr)                                                   
       if(gjtrra.ne.0.0d0.and.(mstat.eq.2.or.sepret.eq.2)) then                 
        if(lawyr.eq.2003) zbr=7950.d0/sepret
        if(lawyr.eq.2004) zbr=8100.d0/sepret
       endif              
      else                                                                      
       c141 = zbrack(1,lawend) *xndx/xndxa(lawend)                              
      endif   
c IRC 63(c)(5) limits only the basic standard deduction.
c Earned income includes wages and net self-employment income,
c minus deductible SE tax from 1990 (Form 1040 dependent worksheet).
      depwork=.false.
      if(d(105).gt.0.) then
         depadd=0d0
         if(in(lawyr,1998,2005)) depadd=250d0
         if(in(lawyr,2006,2012)) depadd=300d0
         if(in(lawyr,2013,2021)) depadd=350d0
         if(lawyr.ge.2022) depadd=400d0
         depwork=lawyr.ge.2021.or.in(lawyr,2008,2009)
         earnkd=d(11)+d17
         if(lawyr.ge.1990) earnkd=earnkd-seded
         if(depwork) then
            earnkd=min(d(11)+max(0d0,d17-d(124)),
     &                 max(earned,earnkd))
         endif
         earnkd=max(0d0,earnkd)
         zbr=min(zbr,max(zbrmia,earnkd+depadd))
         depbasic=zbr
      endif
c States may allow the basic and age or blindness amounts
c even when the taxpayer itemizes on the federal return.
      baseage=zbr+agesd
      zbr=baseage+propsd+autosd
      if(depwork) depcap=max(dstdea,earned+depadd)+(zbr-depbasic)
      if(extnd(39).gt.0.) then                                                  
       if(mstat.eq.1.or.mstat.eq.3.or.mstat.eq.6)zbr = zbr + extnd(39)          
       if(mstat.eq.2.or.mstat.eq.5) zbr = zbr + 2*extnd(39)                     
       if(mstat.eq.4.or.mstat.eq.7) zbr = zbr + 1.5*extnd(39)                   
      endif                  
      if(extnd(42).gt.0.and.extnd(43)-extnd(42).gt.0) zbr =                     
     & zbr*(1-twn((agi-extnd(42)/extnd(43)-extnd(42)),0.0d0,1.0d0))
c zbrst for state purposes   
      zbrst = zbr            
c  Itemized Deductions                                                          
      cded = 0.                                                                 
      yad = agi                                                                 
      excess = 0.                                                               
      if(d(4).eq.-1.or.d(4).eq.3) zbr = 0.                                
      if(d(4).eq.-2.or.d(4).eq.3) deduc = 0.                              
      if(d(4).eq.1.and.sepret.eq.2) zbr = 0.                                 
      if(d(4).eq.2.and.sepret.eq.2) then                                     
         deduc = 0.                                                             
         deducp = 0
         schedmed = 0d0
      endif                                                                     
      zbr = max(0.0d0,zbr+extnd(75))
      cas = 0.d0                                                                
c 2021 Form 1040 line 12b, IRC 170(p), $300 ($600 joint).
      if(lawyr.eq.2021) cas = min(300d0*max(1d0,d(7)),d(58))
      if ((deduc.gt.zbr+cas.and.d(4).ge.0).or.d(4).eq.-1) then            
         cded = 1.                                                              
         yad = yad-deduc+zbr
         excess = deduc-zbr-cas 
      else if(d(4).eq.-3) then                                               
c Always take deductions as max(item,zbr+cas) if d(4)=-3                     
         ded = max(deduc,zbr+cas)                                               
         if(ded.ne.zbr+cas) then                                                
           cded = 1.                                                            
         else                                                                   
           cded = 0.                                                            
         endif                                                                  
         yad = agi-ded+zbr
      else                                                                      
         deduc = 0.                                                             
         yad = yad-cas                                                          
      endif                                                                     
c 2020 take up to $300/sepret cash contributions if you take stded              
      if(cded.eq.0.and.lawyr.eq.2020.and.d(58).gt.0.d0) then                 
c States read Form 1040 line 10b in c(235).
         comadd(5) = min(300.d0/sepret,d(58))
         agi  = agi - comadd(5)
         yad = yad - comadd(5)
c Form 2441 and the CTC/ODC worksheet use line 11 AGI, after line 10b.
         phagi=phagi-comadd(5)
         if(int(extnd(88)).eq.1)
     &      agitol=agitol+64d0*epsilon(phagi)*comadd(5)
      endif
      exemps = d(7)+d(8)                                                  
c No exemption for dependent returns                                            
      xmp = 1 + d(08)                                                        
c extnd(74) -- no exemption for a spouse                                        
      if(mstat.eq.2) xmp = xmp + (1-extnd(74))                                  
c      xmp = d(07)+d(08)                                                  
      amex = exema*xmp                                                          
      if(extnd(85).gt.0) then                                                   
         amex = max(0.0d0,amex - d(7)*exema)                                 
         exemps = exemps - d(7)                                              
      endif                                                                     
      if(lawyr.ge.2018) amex = 0.                                               
c Exemption phaseout                                                            
      ratio = 0.                                                                
      exmphl = 0.                                                               
      if (in(lawyr,1991,1996)) then                                             
         exmphl =                                                               
     &     filing(mstat,100000.,150000.,125000.,75000.)*xndx/1.143              
         if (agi.gt.exmphl) then                                                
           ratio = 0.02*max(0.0d0,(agi-exmphl)/(2500./sepret))                  
           amex = max(amex*(1.-ratio),0.0d0)                                    
         endif                                                                  
      elseif (lawyr.ge.1997.and.lawyr.le.2017)then                              
         if (lawyr.le.1998)                                                     
     &exmphl = filing(mstat,124500.,186800.,155650.,93400.)                     
         if (lawyr.eq.1999)                                                     
     &exmphl = filing(mstat,126600.,189950.,158300.,94975.)                     
         if (lawyr.eq.2000)                                                     
     &exmphl = filing(mstat,128950.,193400.,161150.,96700.)                     
         if (lawyr.eq.2001)                                                     
     &exmphl = filing(mstat,132950.,199450.,166200.,99725.)                     
         if (lawyr.eq.2002)                                                     
     &exmphl = filing(mstat,137300.,206000.,171650.,103000.)                    
         if (lawyr.eq.2003)                                                     
     &exmphl = filing(mstat,139500.,209250.,174400.,104625.)                    
         if (lawyr.eq.2004)                                                     
     &exmphl = filing(mstat,142700.,214050.,178350.,107025.)                    
         if (lawyr.eq.2005)                                                     
     &exmphl = filing(mstat,145950.,218950.,182450.,109475.)                    
         if (lawyr.eq.2006)                                                     
     &exmphl = filing(mstat,150500.,225750.,188150.,112875.)                    
         if(lawyr.eq.2007)                                                      
     &exmphl = filing(mstat,156400.,234600.,195500.,117300.)                    
         if(lawyr.eq.2008)                                                      
     &exmphl = filing(mstat,159950.,239950.,199950.,119975.)                    
         if(lawyr.eq.2009.or.lawyr.eq.2010)                                     
     &exmphl = filing(mstat,166800.,250200.,208500.,125000.)                    
         if(lawyr.eq.2011.or.lawyr.eq.2012)                                     
     &exmphl = filing(mstat,169550.,254350.,211950.,127300.)                    
         if(lawyr.eq.2013)                                                      
     &exmphl = filing(mstat,250000.,300000.,275000.,150000.)                    
         if(lawyr.eq.2014)                                                      
     &exmphl = filing(mstat,254200.,305050.,279650.,152525.)                    
          if(lawyr.eq.2015)                                                     
     &exmphl = filing(mstat,258250.,309900.,284050.,154950.)                    
          if(lawyr.eq.2016)                                                     
     &exmphl = filing(mstat,259400.,311300.,285350.,155650.)                    
          if(lawyr.eq.2017)                                                     
     &exmphl = filing(mstat,261500.,313800.,287650.,156900.)                    
         if (agi.gt.exmphl) then                                                
          if(amt0102) then
c IRC 151(d)(3), Form 1040 exemption worksheet, 2001-02.
             ratio=min(1d0,.02d0*phaseunits(phagi,exmphl,
     &                                      2500d0/sepret,agitol))
          elseif(lawyr.ge.2010.and.lawyr.le.2012) then
             ratio=0.                                                           
          else                                                                  
             ratio = min(1.0d0,.02*max(0.0d0,agi-exmphl)/(2500/sepret))         
          endif                                                                 
          amphs =  ratio * amex                                                 
          if(lawyr.le.2005.or.lawyr.ge.2011) then                               
            amphs =  ratio * amex                                               
          else if(lawyr.eq.2006.or.lawyr.eq.2007) then                          
            amphs =  ratio * amex * 2/3                                         
          else if(lawyr.eq.2008.or.lawyr.eq.2009) then                          
            amphs =  ratio * amex * 1/3                                         
          endif                                                                 
c a flag to turn off the personal exemptions phaseout                           
          if(extnd(14).eq.2.0d0) amphs = 0.                                     
          amex = amex - amphs                                                   
         endif                                                                  
      endif                                                                     
      if (d(105).gt.0.) then                                                 
         amex = 0.d0                                                            
         exemps = 0.d0                                                          
      endif                                                                     
      exphs=exema*xmp-amex                                                      
c a flag to turn off the personal exemption                                     
      if(extnd(14).eq.1.0d0) amex = 0.                                          
      pexem = 0.                                                                
      if(amex.gt.0.and.exphs.gt.0.and.agi-exmphl.le.122500/sepret)              
     & pexem=1.                            
c taxable income                                                                
      if (d(105).eq.0.) then                                                 
        taxin1 = yad-amex-zbr
      else if(depwork) then
c The dependent worksheet above already limits the basic
c deduction. Do not cap the additional amounts a second time.
        taxin1=agi-deduc
        if(cded.eq.0) taxin1=agi-min(zbr,depcap)-cas
      else                                                                      
        taxin1 = agi-max(deduc,zbr)
      endif
      taxinc = taxin1
      ptded = 0.d0                                                             
c 2018+ pass-through income qualifies for 20% deduction                         
c income after fica and phaseout for sstb + scorp only
      if(lawyr.ge.2018) then 
        ptstrt =phin(lawyr,max(1,int(d(7))))
c Rev. Procs. 2018-57 and 2020-45, section 3.27.
        if(sepret.eq.2.and.lawyr.eq.2019) ptstrt=160725.d0
        if(sepret.eq.2.and.lawyr.eq.2021) ptstrt=164925.d0
        ptexcs =max(0d0,taxinc-ptstrt)
c phase-in range is $50,000 ($100,000 joint), 199A(b)(3)(B) and
c (d)(3); Form 8995-A Part III
        ptrng  =50000.d0*max(1,int(d(7)))
        perc   =min(1.d0,max(0.d0,ptexcs/ptrng))
        ptcapgn=max(0d0,min(glong,glong+gshort))
        ptlim  =max(0.d0,.2d0*(taxinc-(ptcapgn+d(12))))
c deductible part of SE tax (Schedule 1 line 15) reduces QBI: split
c each spouse's SE tax by SE income between SSTB and other QBI,
c Reg. 1.199A-3(b)(1)(vi); Form 8995-A instr. "Determining your QBI"
        seih=max(0d0,d(17)-d(216))+max(0d0,d(211))+max(0d0,d(212))
        seis=max(0d0,d(216))+max(0d0,d(214))+max(0d0,d(215))
        sesst=0d0
        if(seih.gt.0d0) sesst=seficap*max(0d0,d(212))/seih
        if(seis.gt.0d0) sesst=sesst+seficas*max(0d0,d(215))/seis
        sesst=sesst/2d0
        sebus=sen/2d0-sesst
        ptded  =.2d0*((ptsst-sesst)*(1.d0-perc)+ptbus-sebus)
        ptded  =max(0.d0,min(ptded,ptlim))
        taxinc=max(0d0,taxinc-ptded)
      endif
      secded = 0.                                                               
      if (mstat.eq.2) then                                    
         wife = max(0.0d0,min(d(85),d(86)))                               
         secded = min(extnd(23),extnd(24)*wife)                                         
      endif                                                                     
      taxinc = max(0.d0, taxinc - secded) 
c Don't itemize unless this is a benefit                                        
      if((cded.gt.0.and.taxinc.eq.0.and.agi-amex-zbr.lt.0).or.                  
     &             d(4).eq.-2)then                                           
         cded = 0.                                                              
         deduc= 0.                                                              
         edical = 0.                                                            
      endif                                
c Only standard filers claim the property and vehicle additions
c in c(242) and c(243). The amount in c(244) is pre-election.
      if(cded.gt.0.or.zbr.le.0d0) then
         propsd=0d0
         autosd=0d0
      endif
c  surtax on 15% rate savings, only for 1988-90                                 
c  difference4                                                                  
      rsave = 0.                                                                
      psave = 0.                                                                
      tax2 = 0.                                                                 
      saving = 0.                                                               
      if (in(lawyr,1988,1990)) then                                             
         phase = filing(mstat,43150.,71900.,61650.,35950.)*xndx                 
         if (taxinc.gt.phase) then                                              
            saving = filing(mstat,2320.5,3867.5,3107.0,3867.5)*xndx             
            tax2 = .05*(taxinc-phase)                                           
            rsave = .05*dagidw                                                  
            if (tax2.gt.saving) then                                            
               tax2 = saving                                                    
               rsave = 0.                                                       
            endif                                                               
         endif                                                                  
         if(rsave.gt.0) psave = 1.                                              
      endif                                                                     
c                                                                               
c     Exemption surtax, only for 1988-1996                                      
c                                                                               
c  difference5                                                                  
      tax3 = 0.                                                                 
      rxmp = 0.                                                                 
      pxmp = 0.                                                                 
      if (in(lawyr,1988,1996)) then                                             
         phase = filing(mstat,89560.,149250.,123790.,113300.)*xndx              
         if (taxinc.gt.phase) then                                              
            tax3 = .05*(taxinc-phase)                                           
            rxmp = .05*dagidw                                                   
            if (tax3.ge.amex*.28) then                                          
              rxmp = 0.                                                         
              if(pexem.eq.1)                                                    
     &    rxmp=-.28*.02*exema*xmp/(2500./sepret)*dagidw                         
            endif                                                               
            if (tax3.gt.amex*.28) tax3 = amex*.28                               
         endif                                                                  
         if(rxmp.ne.0) pxmp = 1.                                                
      endif                                                                     
c                                                                               
c Regular tax.  Use taxin3 to avoid changing the value of taxinc                
c during tax table calculations.                                                
c                                                                               
      brac15=0.                                                                 
      surtax = 0.                                                               
      taxin3 = taxinc                                                           
      tax11=0.                                                                  
      if (lawyr.eq.1987) then                                                   
         call tax87(taxin3,sepret,nfile,regrat,tax11,d)                      
         regtax=tax11                                                           
      elseif   (in(lawyr,1988,1990)) then                                       
         call tax88(taxin3,sepret,nfile,regrat,tax11)                           
         regtax=tax11                                                           
      elseif (in(lawyr,1991,1992)) then                                         
         call tax91(taxin3,sepret,nfile,regrat,tax11,d,regtax)               
      elseif(lawyr.eq.1993) then                                                
         d68=d(68)                                                        
         d70=d(70)                                                        
         d(68)=0.                                                            
         d(70)=0.                                                            
         call tax93                                                             
     &(taxin3,sepret,nfile,regrat,tax11,d,tax36,surtax,short,regtax)         
         d(68)=d68                                                        
         d(70)=d70                                                        
         call tax93                                                             
     &(taxin3,sepret,nfile,regrat,tax11,d,tax36,surtax,short,regtax)         
      elseif(in(lawyr,1994,1996)) then                                          
         call tax94                                                             
     & (taxin3,sepret,nfile,regrat,tax11,d,tax36,surtax,short,lawyr,         
     & regtax)                                                                  
      elseif(in(lawyr,1997,2000)) then                                          
         call tax97                                                             
     &   (taxin3,sepret,nfile,regrat,tax11,d,lawyr,brac15,                   
     &                  regtax,taxng,taxltg,ltg)                                
      elseif(lawyr.ge.2001) then                                                
        if(egtrra.eq.1.0d0) then                                                
         call tax01                                                             
     &   (lawyr,taxin3,sepret,nfile,regrat,tax11,d,brac15,                   
     &   regtax,taxng,taxltg,ltg,sch10,sch20,sch25,addtax,cglong)                  
        else                                                                    
         call tax97                                                             
     &   (taxin3,sepret,nfile,regrat,tax11,d,lawyr,brac15,                   
     &                  regtax,taxng,taxltg,ltg)                                
        endif                                                                   
      endif                                                                     
c                                                                               
      taxbc = max(0.0d0,tax11+tax2+tax3)                                        
      if(lawyr.ge.2000) taxbc = taxbc + d(46)                                
c      write(0,*) 'taxinc taxbc',taxinc,taxbc                                   
      if(taxin1.lt.0) regrat=0.                                                 
      rgrate = regrat*100                                                       
c rexem- additional rate because of exemptions phaseout                         
      rexem= 0.                                                                 
      if(pexem.eq.1.and..not.(amt0102.and.int(extnd(88)).eq.1))
     & rexem =
     &  dagidw*rgrate*.02*exema*xmp/(2500./sepret)                              
c rded- additional rate because of itemized deduction phaseout                  
      rded = 0.                                                                 
      pded1=0                                                                   
      pded2=0                                                                   
      if(pded.eq.1.and.cded.gt.0) rded = .03*rgrate                             
      if(pded.eq.1.and.cded.gt.0.and.dedphs.eq.dlim2.and.pchar2.eq.1)           
     & then                                                                     
        rded=.3*.8*rgrate                                                       
        pded1=1                                                                 
      endif                                                                     
      if(pded.eq.1.and.cded.gt.0.and.dedphs.eq.dlim2.and.pchar1.eq.1)           
     &  then                                                                    
         rded=.5*.8*rgrate                                                      
         pded2=1                                                                
      endif                                                                     
      if(lawyr.eq.2006.or.lawyr.eq.2007) then                                   
        rded = .66*rded                                                         
        rexem = .66*rexem                                                       
      else if(lawyr.eq.2008.or.lawyr.eq.2009) then                              
        rded = .33*rded                                                         
        rexem = .33*rexem                                                       
      else if(lawyr.eq.2010) then                                               
        rded = 0.                                                               
        rexem = 0.                                                              
      endif                                                                     
c rcasu -additional rate because of casualty and theft losses                   
      rcasu = 0.                                                                
      pcasu = 0.                                                                
      if(d(61)-100.gt..1*agix.and.cded.gt.0) pcasu = 1                       
      if(pcasu.eq.1)  rcasu = .1*rgrate*dagidw                                  
c rdical -additional rate because of medical expenses amount                    
      rdical = 0.                                                               
      pdical = 0.                                                               
      if(edical.gt.0.and.cded.gt.0) then
        pdical = 1
        rdical = efloor*rgrate*dagidw
      endif                                                                     
c rchar - additional rate because of charitable contributions                   
      rchar = 0.                                                                
      if(cded.gt.0) then                                                        
        if(pchar1.eq.1)  then                                                   
         rchar=.5*rgrate*dagidw                                                 
        elseif(pchar2.eq.1) then                                                
         rchar=.3*rgrate*dagidw                                                 
        endif                                                                   
      endif                                                                     
c rmisc -additional rate because of miscelleneous deductions                    
      rmisc=0                                                                   
      if(cded.gt.0.and.pmisc.eq.1) rmisc=.02*rgrate*dagidw                      
c Marginal rate for disability                                                  
      rdisab =0.                                                                
      if(pdisab.eq.1)  rdisab=rgrate                                            
      ddeddw=0                                                                  
      if(cded.gt.0)                                                             
     &ddeddw=(pdical*efloor+.1*pcasu+.02*pmisc-.5*pchar1-.3*pchar2+
     &.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw                                  
c                                                                               
c Alternative Minimum Tax                                                       
c TRA2001 provides for an additional $2000 in pers against the AMT              
c which we add to excl                                                          
c https://www.irs.gov/newsroom/irs-provides-tax-inflation-adjustments-for-tax-year-2024
c                                                                               
c  no regular tax, only amt                                                     
      if(extnd(16).gt.0.and.lawyr.ge.2000) taxbc = 0.                           
      amtpi2=amtpi**(lawyr-2001.0d0)                                            
      almtax = 0.                                                               
      if(lawyr.gt.lawend) then                                                  
         excl = filing(mstat,85700.,133300.,85700.,66650.) 
c     & *xndx/xndxa(lawend)
      else if(lawyr.eq.2024) then
         excl = filing(mstat,85700.,133300.,85700.,66650.) 
      else if(lawyr.eq.2023) then                                               
         excl = filing(mstat,81300.,126500.,81300.,63250.)                      
      else if(lawyr.eq.2022) then                                               
         excl = filing(mstat,75900.,118100.,75900.,59050.)                      
      else if(lawyr.eq.2021) then                                               
         excl = filing(mstat,73600.,114600.,73600.,57300.)                      
      else if(lawyr.eq.2020) then                                               
         excl = filing(mstat,72900.,113400.,72900.,56700.)                      
      else if(lawyr.eq.2019) then                                               
         excl = filing(mstat,71700.,111700.,71700.,55850.)                      
      else if(lawyr.eq.2018) then                                               
         excl = filing(mstat,70300.,109400.,70300.,54700.)                      
      else if(lawyr.eq.2017) then                                               
         excl = filing(mstat,54300.,84500.,54300.,42250.)                       
      else if(lawyr.eq.2016) then                                               
         excl = filing(mstat,53900.,83800.,53900.,41900.)                       
      else if(lawyr.eq.2015) then                                               
         excl = filing(mstat,53600.,83400.,53600.,41700.)                       
      else if(lawyr.eq.2014) then                                               
         excl = filing(mstat,52800.,82100.,52800.,41050.)                       
      else if(lawyr.eq.2013) then                                               
         excl = filing(mstat,51900.,80800.,51900.,40400.)                       
      else if(lawyr.eq.2012) then                                               
         excl = filing(mstat,50600.,78750.,50600.,39375.)                       
      else if(lawyr.eq.2011) then                                               
         excl = filing(mstat,48450.,74450.,48450.,37225.)                       
      else if(lawyr.eq.2010) then                                               
         excl = filing(mstat,47450.,72450.,47450.,36225.)                       
      else if(lawyr.eq.2009) then                                               
         excl = filing(mstat,46700.,70950.,46700.,35475.)                       
      else if(lawyr.eq.2008) then                                               
         excl = filing(mstat,46200.,69950.,46200.,34975.)                       
      else if(lawyr.eq.2007) then                                               
         excl = filing(mstat,44350.,66250.,44350.,33125.)                       
      else if(lawyr.eq.2006) then                                               
         excl = filing(mstat,42500.,62550.,42500.,31275.)                       
      else if(lawyr.ge.2003.and.lawyr.le.2005) then                             
         excl = filing(mstat,40250.,58000.,40250.,29000.)                       
      else if(lawyr.ge.2001.and.lawyr.le.2002) then                             
         excl = filing(mstat,35750.,49000.,35750.,24500.)                       
      else if(lawyr.ge.1993.and.lawyr.le.2000) then                             
         excl = filing(mstat,33750.,45000.,33750.,22500.)                       
      else                                                                      
         excl = filing(mstat,30000.,40000.,30000.,20000.)                       
      endif                                                                     
      if(gjtrra.ne.0.0d0.and.(lawyr.eq.2003.or.lawyr.eq.2004))                  
     &    excl = filing(mstat,35750.,49000.,35750.,24500.)                      
c AMT Exclusion Base Phaseout                                                   
      phase = filing(mstat,112500.,150000.,112500.,75000.)                      
      if(lawyr.eq.2013)                                                         
     & phase = filing(mstat,115400.,153900.,115400.,76950.)                     
      if(lawyr.eq.2014)                                                         
     & phase = filing(mstat,117300.,156500.,117300.,78250.)                     
      if(lawyr.eq.2015)                                                         
     & phase = filing(mstat,119200.,158900.,119200.,79450.)                     
      if(lawyr.eq.2016)                                                         
     & phase = filing(mstat,119700.,159700.,119700.,79850.)                     
      if(lawyr.eq.2017)                                                         
     & phase = filing(mstat,120700.,160900.,120700.,80450.)                     
      if(lawyr.eq.2018)                                                         
     & phase = filing(mstat,500000.,1000000.,500000.,500000.)                   
      if(lawyr.eq.2019)                                                         
     & phase = filing(mstat,510300.,1020600.,510300.,510300.)                   
      if(lawyr.eq.2020)                                                         
     & phase = filing(mstat,518400.,1036800.,518400.,518400.)                   
      if(lawyr.eq.2021)                                                         
     & phase = filing(mstat,523600.,1047200.,523600.,523600.)                   
      if(lawyr.eq.2022)                                                         
     & phase = filing(mstat,539900.,1079800.,539900.,539900.)                   
      if(lawyr.eq.2023)                                                         
     & phase = filing(mstat,578150.,1156300.,578150.,578150.)
      if(lawyr.eq.2024)  
     & phase = filing(mstat,609350.,1218700.,609350.,609350.)                  
      if(lawyr.gt.lawend)                                                       
     & phase = filing(mstat,609350.,1218700.,609350.,609350.)                  
     & *xndx/xndxa(lawend)                                                       
      if(lawyr.lt.2018) then                                                    
           xitamt = deducp - amtadj -
     &    (d(50)+d(51)+misc+amedadd+d(54))
      else                                                                      
c 2018+ for itemizers, only state and local taxes and foreign income taxes      
c need to be adjusted                                                           
           xitamt = deducp - sttax                                              
      endif         
      if(cded.gt.0) then                                                        
        if(lawyr.lt.1990) then                                                  
          addprf = d(50) + d(51) + misc + amedadd + d(54) + amtadj
     &     - d(22) +  d(81) + amex                                        
          if(lawyr.le.1987) addprf = addprf + .4*d(121)                      
          alminy = max(0.0d0,agi - deduc - amex + d(116) + addprf)           
        else                                                                    
          if(lawyr.le.2017) then                                                
            addprf = d(50)+d(51)+misc+d(54)-d(22)+d(81)+amtadj
          else                                                                  
            addprf = sttax - d(22)+d(81)                                  
          endif                                                                 
          addprf = addprf + amedadd
c         if(lawyr.gt.2005) addprf = addprf - misc                              
c Form 6251 line 3 (1991-92) reverses the Schedule A limit.
c deducp already contains deductions before that reduction.
          alminy = max(0.0d0,agi - deducp +d(116)+ addprf)
          if(in(lawyr,1983,1986)) alminy=alminy-d(54)                   
          if(d(4).eq.-1.d0.and.deducp.eq.0.d0)                               
     &    alminy = max(0.0d0,agi-d(153)+d(116)+ addprf)                   
        endif                                                                   
        if(almst.eq.1.0d0) alminy = alminy - d(50)                           
      else                                                                      
        if(lawyr.le.1990) then                                                  
         if(d(4).ne.3) then                                                  
          addprf = zbr + amex + d(81) - d(22)                             
          alminy = max(0.0d0,agi - zbr - amex + d(116) + addprf)             
         else                                                                   
          addprf = d(81) + amex                                              
          alminy = max(0.0d0,                                                   
     &    agi - d(153)  - deducp - amex + d(116)  + addprf)               
         endif                                                                  
        else                                                                    
         if(d(4).eq.3.0d0.or.d(4).eq.-1.0d0) then                         
          addprf = d(81)                                                     
c          alminy = max(0.0d0,agi -deducp -d(153)+d(116) +addprf)         
          alminy = max(0.0d0,agi - d(153) + d(116) + addprf)              
         else                                                                   
          if(almzbr.eq.1) then                                                  
            addprf = - d(22)+d(81)                                        
          else                                                                  
            addprf = zbr - d(22)+d(81)                                    
          endif                                                                 
          alminy = max(0.0d0,agi + d(116)+ addprf)                           
          if(cded.eq.0.and.autosd.gt.0d0)
     &       alminy = max(0.0d0,alminy - autosd)
          if (d(4).eq.1.and.taxinc.eq.0.and.xitamt.gt.0)                     
     &    alm iny = max(0.0d0,agi-xitamt-d(22)+d(81)+d(116))            
         endif                                                                  
        endif                                                                   
      endif                                                                     
c Alternative tax net operating loss deduction                                  
      if(d(116).gt.0) then                                                   
       if(lawyr.le.1993.and.lawyr.ne.1989.and.lawyr.ne.1988) then               
            alminy = alminy - min(.9*alminy,d(116))                          
       else if (lawyr.eq.1989.or.lawyr.eq.1988) then                            
            alminy = max(0.0d0,alminy - d(166))                              
       endif                                                                    
      endif                                                                     
c Separate return: additional income 1990 +                                     
      if(lawyr.ge.1990) then                                                    
        if(sepret.eq.2)                                                         
     &  alminy = alminy + min(almspr,.25*max(0.0d0,alminy-amtsp))               
      endif                                                                     
      if(almnpx.eq.1.0d0) alminy=max(0.0d0,alminy-amex)                         
      if(extnd(68).ne.0) alminy = max(0.0d0,alminy + extnd(68))                 
c QBI deduction starts in 2018                                                  
      if(lawyr.ge.2018) alminy=max(0.0d0,alminy-ptded)                         
      pref = max(0.0d0,addprf-zbr)                                              
c Preserve the Form 6251 phase-out start in c(241) for states.
      amtphase=phase
      phaout = .25*max(0.0d0,alminy-phase)                                      
      exclnt = max(0.0d0,excl-phaout)                                           
      if(lawyr.ge.1990) then                                                    
        if(lawyr.le.lawend)  then                                               
          nagep = amtage(lawyr)                                                 
        else                                                                    
          nagep = amtage(lawend)                                                
        endif                                                                   
        n205 = int(d(205))                                                        
        if(n205.gt.0) then                                                      
c reported older taxpayer age                                                   
           if(n205.lt.nagep)                                                    
     &     exclnt = max(0.0d0,min(exclnt,exds+earned))                          
        else                                                                    
c not reported primary taxpayer age but is a dependent                          
c (no 59(j) limit after 2017, 55(d)(4)(A)(iii): amtage is 0)
           if(d(105).gt.0.0d0.and.nagep.gt.0)
     &     exclnt = max(0.0d0,min(exclnt,exds+earned))                          
        endif                                                                   
      endif                                                                     
      alminc = max(0.0d0,alminy-exclnt)                                         
      almsp = 175000.0d0                                                        
      if(lawyr.ge.2013.and.lawyr.le.lawend) then                                
         almsp = almspf(lawyr)                                                  
      elseif (lawyr.gt.lawend) then                                             
         almsp = almspf(lawend)*xndx/xndxa(lawend)                              
      endif                                                                     
      if (lawyr.ge.1997) then                                                   
c        g1250 = 0.                                                             
c        if(d(115).gt.0) g1250 = d(115)                                   
c         cglong = max(0.0d0,ltg - g1250)                                       
         cglong =                                                               
     &   max(0.0d0,ltg-d(138)-d(115)-max(0.0d0,d(117)))                
         if(alminc-cglong.gt.almsp/sepret) then                                 
            almrat = almr2                                                      
            almbak = (almr2-almr1)*almsp/sepret                                 
            if(lawyr.ge.2001) then                                              
              almrat = almr2*amtmul                                             
              almbak = (almr2-almr1)*almsp*amtmul/sepret                        
            endif                                                               
         else                                                                   
            almrat = almr1                                                      
            if(lawyr.ge.2001) almrat = almr1*amtmul                             
            almbak = 0.                                                         
         endif                                                                  
      else if(lawyr.ge.1993.and.lawyr.le.1996) then                             
         if(alminc.gt.almsp/sepret) then                                        
            almrat = almr2                                                      
            almbak = (almr2-almr1)*almsp/sepret                                 
         else                                                                   
            almrat = almr1                                                      
            almbak = 0.                                                         
         endif                                                                  
      elseif(lawyr.eq.1991.or.lawyr.eq.1992) then                               
         almrat=.24d0                                                           
         almbak = 0.                                                            
      else                                                                      
         almrat=.21d0                                                           
         almbak = 0.                                                            
      endif                                                                     
      almrat = almrat*(1+extnd(77)/100)                                         
c                                                                               
c  Starting in 1997, apply preferential capital gain rates for AMT.
c                                                                               
      if (lawyr.le.1996) then                                                   
         tamt = almrat*alminc-almbak                                            
      elseif (lawyr.ge.1997) then                                               
c IRC 55(b)(3). Form 6251 has no $1 minimum for net gains.
        if(ltg.gt.0d0) then
c Form 6251 splits out only dividends included in ltg. Before
c 2003 all dividends stay in the ordinary AMT brackets.
         amtdiv = 0d0
         if(lawyr.ge.2003) amtdiv = d(176)
         xl37 = max(0d0,amtdiv-d(138)) + ltg - amtdiv -
     &          min(d(115)+d(117),ltg-amtdiv)
         xl38 = d(115)                                                       
         xl39 = min(xl37+xl38,                                                  
     &              max(0d0,amtdiv-d(138)) + ltg - amtdiv)
c        xl37 = max(0.0d0,ltg-d(138)-d(115))                              
c        xl37 = ltg - max(0.0d0,min(d(115),capgn))                           
c        xl38 = d(198)+d(115)                                             
c        xl39 = min(xl37+xl38,ltg)                                              
         xl40 = min(alminc,xl39)                                                
         xl41 = alminc - xl40                                                   
         amtnon = xl41                                                          
         if(lawyr.le.2000) then                                                 
c line-by-line 2000Form6251                                                     
            xl20d = ltg                                                         
            xl21d = d(138)                                                   
            xl22d = max(0.0d0,xl20d - xl21d)                                    
            xl23d = max(0.0d0,d(68) + d(117))                             
            xl24d = max(0.0d0,min(d(117),xl23d))                             
            xl25d = d(115)                                                   
            xl26d = xl24d + xl25d                                               
            xl27d = max(0.0d0,xl22d - xl26d)                                    
            xl28d = max(0.0d0,taxinc - xl27d)                                   
            xl29d = min(brac15,taxinc)                                          
            xl30d = min(xl28d,xl29d)                                            
            xl31d = max(0.0d0,taxinc - xl22d)                                   
            xl32d = max(xl30d,xl31d)                                            
            xl34d = xl29d                                                       
            xl35d = xl30d                                                       
            xl36d = xl34d - xl35d                                               
            xl29 = alminc                                                       
            xl30 = xl27d                                                        
            xl31 = xl25d                                                        
            xl32 = xl30 + xl31                                                  
            xl33 = xl22d                                                        
            xl34 = min(xl32,xl33)                                               
            if(d(18).gt.0.0d0) then                                          
              amtnon = max(0.0d0,alminc - d(18))                             
            else                                                                
              amtnon = max(0.0d0,alminc - xl34)                                 
            endif                                                               
         endif                                                                  
         if(amtnon.le.almsp/sepret) then                                        
           tamt1 = almr1*amtnon                                                 
         else                                                                   
           tamt1 = almr2*amtnon - almbak                                        
         endif                                                                  
c rates on capital gains in amt taxable income                                  
         cgrat1 = .1*amtmul                                                     
         cgrate = .2*amtmul                                                     
c the Tax Increase Prevention and Reconciliation Act of 2005                    
         if(lawyr.ge.2003) then                                                 
           cgrat1 = .05*amtmul                                                  
           if(lawyr.ge.2008) cgrat1 = 0.                                        
           cgrate = .15*amtmul                                                  
         endif                                                                  
         xl43 = brac15
c Form 6251 uses the regular Schedule D lower-rate amount.
c Line 26 limits the bracket to regular taxable income.
         if(amt0102) then
            xl43 = min(brac15,taxinc)
            cgrat1 = .1d0*amtmul
            cgrate = .2d0*amtmul
         endif
c line14 from sch D worksheet                                                   
          if(d(138).gt.1.0d0) then                                           
            xl2d = amtdiv
            xl3d = d(138)                                                    
c            xl4 = max(0.0d0,d(176)-d(138))+                              
c     &   max(0.0d0,min(d(70),d(70)+d(68))-d(185))                  
            xl4d = 0                                                            
            xl5d = max(0.0d0,xl3d - xl4d)                                       
            xl6d = max(0.0d0,xl2d - xl5d)                                       
            xl7d = min(d(70),d(70)+d(68))+d(18)                     
            xl8d = min(xl3d,xl4d)                                               
            xl9d = max(0.0d0,xl7d-xl8d)                                         
            xl10d = xl6d + xl9d                                                 
          else                                                                  
            xl6d = amtdiv
            xl9d = ltg - xl6d                                                   
            xl10d = ltg                                                         
          endif                                                                 
          xl11d = max(0.0d0,d(115))                                          
          xl12d = min(xl11d,xl9d)                                               
          xl13d = xl10d - xl12d                                                 
          xl14d = max(0.0d0,taxinc - xl13d)                                     
         xl44 =  xl14d                                                          
         xl45 = max(0.0d0,xl43 - xl44)                                          
         xl46 = min(xl37,alminc)                                                
         xl47 = min(xl45,xl46)                                                  
c        write(0,*) 'xl47',xl47                                                 
         amtr5 = cgrat1*xl47                                                    
         amtr15 = cgrate*(xl46 - min(xl45,xl46))                                
c         amtr25 = .25*(min(ltg,alminc) - xl46)                                 
         amtr25 = .25*(alminc-amtnon-xl47-(xl46 - min(xl45,xl46)))              
         if(lawyr.le.2000) then                                                 
            xl37 = xl36d                                                        
            xl38 = min(alminc,xl30,xl37)                                        
            amtr5 = cgrat1*xl38                                                 
            xl40 = min(alminc,xl30)                                             
            xl41 = xl38                                                         
            xl42 = xl40 - xl41                                                  
            amtr15 = cgrate*xl42                                                
            xl44 = alminc                                                       
            xl45 = amtnon +xl38 + xl42                                          
            xl46 = max(0.0d0,xl44 - xl45)                                       
            amtr25 = .25*xl46                                                   
         endif                                                                  
         if(taxinc.le.0.0d0) amtr25 = 0.                                        
         tamt2 = amtr5 + amtr15 + amtr25                                        
c xxxxxxxxxxxxxxxx                                                              
c        if(lawyr.ge.2013) tamt2 = tamt2 + addtax                               
         if(lawyr.ge.2013.and.ltg.gt.0.d0) then                                 
          if(nfile.eq.1) then                                                   
            if(lawyr.eq.2013)topbrk = 400000.d0                                 
            if(lawyr.eq.2014)topbrk = 406750.d0                                 
            if(lawyr.eq.2015)topbrk = 413200.d0                                 
            if(lawyr.eq.2016)topbrk = 415050.d0                                 
            if(lawyr.eq.2017)topbrk = 418400.d0                                 
            if(lawyr.eq.2018)topbrk = 425800.d0                                 
            if(lawyr.eq.2019)topbrk = 434550.d0                                 
            if(lawyr.eq.2020)topbrk = 441450.d0                                 
            if(lawyr.eq.2021)topbrk = 445850.d0                                 
            if(lawyr.eq.2022)topbrk = 459750.d0
            if(lawyr.ge.2023)topbrk = 492300*xndx/xndxa(2023)
          else if(nfile.eq.3) then                                              
            if(lawyr.eq.2013)topbrk = 425000.d0                                 
            if(lawyr.eq.2014)topbrk = 432200.d0                                 
            if(lawyr.eq.2015)topbrk = 439000.d0                                 
            if(lawyr.eq.2016)topbrk = 441000.d0                                 
            if(lawyr.eq.2017)topbrk = 444550.d0                                 
            if(lawyr.eq.2018)topbrk = 452400.d0                                 
            if(lawyr.eq.2019)topbrk = 461700.d0                                 
            if(lawyr.eq.2020)topbrk = 469050.d0                                 
            if(lawyr.eq.2021)topbrk = 473750.d0                                 
            if(lawyr.eq.2022)topbrk = 488500.d0
            if(lawyr.ge.2023)topbrk = 523050*xndx/xndxa(2023)                     
          else                                                                  
            if(lawyr.eq.2013)topbrk = 450000.d0/sepret                          
            if(lawyr.eq.2014)topbrk = 457600.d0/sepret                          
            if(lawyr.eq.2015)topbrk = 464850.d0/sepret                          
            if(lawyr.eq.2016)topbrk = 466950.d0/sepret                          
            if(lawyr.eq.2017)topbrk = 470700.d0/sepret                          
            if(lawyr.eq.2018)topbrk = 479000.d0/sepret                          
            if(lawyr.eq.2019)topbrk = 488850.d0/sepret                          
            if(lawyr.eq.2020)topbrk = 496600.d0/sepret                          
            if(lawyr.eq.2021)topbrk = 501600.d0/sepret                          
            if(lawyr.eq.2022)topbrk = 517200.d0/sepret
            if(lawyr.ge.2023)topbrk = (553850.d0/sepret)*xndx/
     &   xndxa(2023)         
c Form 6251 (2023) line 25: $276,900 if married filing separately
c (Rev. Proc. 2022-38 sec. 3.03), not half the joint amount
            if(lawyr.ge.2023.and.sepret.eq.2)
     &      topbrk = 276900.d0*xndx/xndxa(2023)
          endif                                                                 
c amt income calculation (form 6251)                                            
          schd7 = max(0.0d0, taxinc - ltg)                                      
          almcg = min(alminc,ltg)                                               
          part15 = max(0.d0,brac15 - schd7)                                     
          alm0 = min(almcg,part15)                                              
          alm15 = min(almcg - alm0,max(0.d0,topbrk - schd7 - part15))           
          alm20 = max(0.d0,almcg - (alm0+alm15))                                
          alm25 = max(0.d0,alminc-(amtnon+alm0+alm15+alm20))                    
c amt tax calculation with ltg income (form 6251)                               
          amtr5 = cgrat1*alm0                                                   
          amtr15 = cgrate*alm15                                                 
          amtr20 = .2*alm20                                                     
          amtr25 = .25*alm25                                                    
          tamt2a = amtr5+amtr15+amtr20+amtr25                                   
c additional amt (5%) -- addamt                                                 
          amtra = cgrate*(alm15+alm20)                                          
          addamt = .05*alm20                                                    
          tamt2 = tamt2+addamt                                                  
         endif                                                                  
c xxxxxxxxxxxx                                                                  
         tamt = tamt1 + tamt2                                                   
        else                                                                    
         if(alminc.le.almsp/sepret) then                                        
           tamt1 = almr1*alminc                                                 
         else                                                                   
           tamt1 = almr2*alminc - almbak                                        
         endif                                                                  
         tamt2 = 0.                                                             
         tamt = tamt1 + tamt2                                                   
        endif                                                                   
      endif                                                                     
      if(lawyr.le.1993) then                                                    
         amtftc = d(34)                                                      
      else                                                                      
         amtftc = d(163)                                                     
      endif                                                                     
      almtax = max(0.0d0,tamt - amtftc - max(taxbc-d(34),0.0d0))             
      if(extnd(50).gt.0) almtax = 0.                                            
      almpay = 0.                                                               
      if (almtax.gt.0.) almpay = 1.                                             
      if(lawyr.le.1999)taxbca = taxbc                                           
      if(lawyr.ge.2000)taxbca = taxbc + almtax                                  
      bpamt = 0.                                                                
      if(almtax.gt.0) then                                                      
         if(alminc.le.almsp) then                                               
            bpamt = alminc                                                      
         else                                                                   
            bpamt = alminc - almsp                                              
         endif                                                                  
      endif                                                                     
      bppamt = taxinc - (alminc - bpamt)                                        
c Credits                                                                       
c Child care credit                                                             
      ncccr = min(2,nfedcare(d))
c Section 21(e)(2) requires a joint return for married filers.
      if(sepret.eq.2) ncccr=0
      if(lawyr.le.2002) then                                                    
        child = min(d(64),2400.0d0*ncccr)                                    
      else if(lawyr.ge.2003.and.lawyr.le.2020) then                             
        child = min(d(64),3000.0d0*ncccr)                                    
      else if(lawyr.eq.2021) then                                               
        child = min(d(64),8000.0d0*ncccr)                                    
      else if(lawyr.ge.2022) then
        child = min(d(64),3000.0d0*ncccr)                                    
      endif
      if(mstat.ne.2) then
c The deduction for SE tax begins in 1990 (section 164(f)).
c Form 2441 includes wages and business earnings; alimony is unearned.
         if(lawyr.lt.1990) then
            careinc=d(11)+d17
         else
            careinc=d(11)+d17-seded
         endif
         carelim=careinc
         child=max(0.d0,min(child,careinc))
      else
c Form 2441 counts each spouse's profit or loss less that spouse's
c SE tax deduction. d(17) is psemp + ssemp and d(216) is ssemp.
         seh=d(17)-d(216)+d(211)+d(212)
         sew=d(216)+d(214)+d(215)
         earnh=d(85)+seh
         earnw=d(86)+sew
         if(lawyr.ge.1990) then
            earnh=earnh-.5d0*seficap
            earnw=earnw-.5d0*seficas
         endif
c Schedule SE line 13 allows 59.6% of Social Security tax in
c 2011-12. Subtract Medicare tax to isolate the capped portion.
         if(in(lawyr,2011,2012)) then
            earnh=earnh-.096d0*max(0d0,seficap-.029d0*senett)
            earnw=earnw-.096d0*max(0d0,seficas-.029d0*senets)
         endif
         carelim=min(earnh,earnw)
         child = max(0.0d0,min(child,earnh,earnw))
      endif
c Form 2441 uses the smaller earned income on a joint return.
c For the rate, only the primary earner's wages increase.
      if(lawyr.lt.1998) then
         careup=min(d(64),2400d0*ncccr)
         if(mstat.eq.2) then
            careup=max(0d0,min(careup,earnh+1d0,earnw))
         else
            careup=max(0d0,min(careup,careinc+1d0))
         endif
      endif
      chr = 0.                                                                  
      if(int(extnd(88)).eq.1) then
         chr=cdccrate(lawyr,phagi,agitol)
         if(lawyr.lt.1998)
     &      careup=careup*cdccrate(lawyr,phagi+dagidw,agitol)
      else if(lawyr.lt.1998) then
c Exclude the CSV dividend adjustment from the table comparison.
         careagi=agi
         if(.not.ispuf.and.int(extnd(49)).ne.12)
     &      careagi=agi-.001d0
         step=min(10d0,max(0d0,(careagi-10000d0)/2000d0))
         stepup=min(10d0,max(0d0,(careagi+dagidw-10000d0)/2000d0))
         chr=(30d0-step)/100d0
         careup=careup*(30d0-stepup)/100d0
      else if(lawyr.le.2002) then
        chr = .01*max(20.0d0,30.-max((agi-10000.)/2000.,0.0d0))                 
      else if(lawyr.ge.2003.and.lawyr.le.2020) then                             
        chr = .01*max(20.0d0,35.-max((agi-15000.)/2000.,0.0d0))                 
      else if(lawyr.eq.2021) then                                               
        if(agi.le.125000.d0) then                                               
           chr = .5                                                             
        else if(agi.le.183000.d0) then                                          
           chr = .01*(50.-max((agi-125000.)/2000.,0.0d0))                       
        else if(agi.le.400000.d0) then                                          
           chr = .2d0                                                           
        else if(agi.le.438000.d0) then                                          
           chr = .01*(20.-max((agi-400000.)/2000.,0.0d0))                       
        endif                                                                   
      else if(lawyr.ge.2022) then
        chr = .01*max(20.0d0,35.-max((agi-15000.)/2000.,0.0d0))                 
      endif
c 2021 chcr is refundable       
      chcr = chr*child
      chcrst = chcr
c Indicator for Child Care Credit Phaseout!                                     
      pchild = 0.                                                               
      rchild=0.                                                                 
      if(chr.gt..2.and.chr.lt..3.and.chcr.gt.0.and.                             
     & (lawyr.le.2002.or.lawyr.ge.2013)) pchild = 1.                            
      if(chr.gt..2.and.chr.lt..35.and.chcr.gt.0.and.                            
     & (lawyr.gt.2002.and.lawyr.lt.2013)) pchild = 1.                           
      if(pchild.eq.1) rchild = 100*.01*dagidw*child/2000.                       
      chcr = max(0.0d0,1 - extnd(57))*chcr  
      rfchcr = 0                                                                
      if(extnd(73).gt.0) then                                                   
        rfchcr = chcr                                                           
        chcr = 0                                                                
      endif
      if(child.gt.0.and.chcr.gt.0) then 
        if(extnd(57).gt.0.and.extnd(57).lt.1) then                              
         pchild = 1                                                             
         rchild = 100*(1 - extnd(57))*dagidw                                    
        else if(extnd(57).eq.1) then                                            
         pchild = 0                                                             
         rchild = 0                                                             
        endif                                                                   
      endif
      if(lawyr.lt.1998) then
         rchild=100d0*max(0d0,1d0-extnd(57))*(chcrst-careup)
         pchild=0d0
         if(rchild.ne.0d0) pchild=1d0
      endif
c Elder credit                                                                  
c      elder = d(32)                                                         
      elder = 0.                                                                
      pold=0.                                                                   
      rold=0.                                                                   
c Schedule R, lines 10 and 15. Section 22(e) requires spouses
c living together to file jointly. The joint AGI threshold
c applies even when only one spouse is 65 or older.
      if(d(9).gt.0.and.sepret.eq.1) then
       eldlim = 5000d0
       if(d(9).gt.1) eldlim = 7500d0
       exagi = max(0d0,agi-7500d0)
       if(mstat.eq.2) exagi = max(0d0,agi-10000d0)
       elder = .15*max(0.0d0,eldlim-(.5*exagi+d(91)-ssagi))                  
      endif                                                                     
c    EARNED INCOME TAX CREDIT
c Section 32(c)(2) earned income excludes taxable alimony d(21).
      eicinc = max(0.0d0,d(11)+d17)
      if(lawyr.ge.1990) eicinc = max(0.0d0,d(11)+d17-seded)
c Iowa 2009 uses the old qualifying-child test. Compute c(247)
c first so the ordinary call sets the federal rate outputs.
      lawst=lawyr+int(extnd(79))
      if(int(extnd(21)).gt.1) lawst=int(extnd(21))
      nfedeic=int(d(225))
      oldkids=.false.
      if(lawyr.ge.2009.and.lawst.eq.2009.and.agevars.and.
     &   int(extnd(49)).ne.225.and.int(extnd(49)).ne.203) then
         nold=int(raweic)
         oldkids=nold.gt.nfedeic
         if(oldkids) then
            nrate=int(rawrate)
            call eiccount(d,lawyr,eicinc,eicold,rtbs,nold,nrate,
     &                    .true.)
         endif
      endif
      call eiccount(d,lawyr,eicinc,earncr,rtbs,nfedeic,nfedeic,.false.)
      eicme=earncr
      call eicage(lawyr,d,eicf)
      earncr=earncr*eicf
c Only childless filers need eicage. A larger count above
c always includes at least one qualifying child.
      if(.not.oldkids) eicold=earncr
c An age-ineligible filer gets no credit, so no phase-in or phase-out
c rate either, as for eiccr's other tests (peic and reic share
c storage with c(117) and c(118)). eicme keeps the pre-age credit
c for the states that waive the age test.
      if(eicf.eq.0d0) then
         peic=0d0
         reic=0d0
      endif
c  New credits from TRA97                                                       
c   Child Tax Credit, Additional Child Tax Credit, and Education Credits        
c   Child Tax Credit is $400 per child in 1998, $500 per child in 1999          
c      children under 17 are imputed based on figures from the SOI and          
c      and the Statistical Abstract of the US                                   
c   chpute = under 17 year old dependents                                       
c   Education credit                                                            
c      educred incorporates non-refundability and stacking rules                
c      (older credits applied first, child tax & education credits last)        
c   Nonrefundability limits are apportioned evenly between Child and            
c   Education credits whenever stacking becomes an issue.                       
      chcred = 0.                                                               
      edcred = 0.                                                               
c Phase-out indicator for Child Tax Credit                                      
      pcht = 0.                                                                 
      rcht = 0.                                                                 
      chcr1 = 0.                                                                
      ctcred = 0.                                                               
      paddcr = 0.
      odcred = 0.
      life = 0.                                                                 
      hope = 0.                                                                 
      precrd = 0.                                                               
      famcr = 0.                                                                
      if (lawyr.ge.1998) then                                                   
         xlin10 = max(0.0d0,taxbca-chcr-elder)                              
         if(lawyr.eq.2021) xlin10 = max(0.0d0,taxbca-elder)                     
         ideps = nfedctc(d)
         if(egtrra.eq.0) then                                                   
           precrd = 500*ideps
           if(lawyr.eq.1998.and.sepret.eq.2) precrd=chmax(lawyr)*ideps
         else                                                                   

c Accelerated Increase in Child Tax Credit                                      
           chcmax=chmax(lawyr)                                                  
c maximum child tax credit is $800 for each kid after 2010                      
           if(extnd(7).eq.1.and.lawyr.ge.2010) chcmax = 800.                    
           if(gjtrra.ne.0.0d0) then                                             
              if(lawyr.eq.2003.or.lawyr.eq.2004) chcmax = 600.                  
           endif                                                                
           precrd = chcmax*ideps    
         endif
c TCJA 2018+ $500 credit for qualifying                                         
c dependents other than qualifying children                                     
         if(lawyr.ge.2018) then                                                
            odcred = 500*max(0.d0,d(8)-ideps)
         else
            odcred=0
         endif
         precrd=precrd+odcred
c For the 2022-23 Schedule 8812 calculation below, a dependent
c cannot claim dependents for either credit (IRC 152(b)(1), 24).
         if(lawyr.ge.2022.and.d(105).gt.0) precrd=0d0
         if(lawyr.eq.2021) then                                               
c 2021 Biden's American Rescue Plan Act                                         
c d(210) - number of children under 6 y.o.                                   
c ideps-d(210) - number of children between 6 y.o. and 17 y.o.               
             ccrmax = d(210)*3600 + (ideps-d(210))*3000                   
             crmx17 = ccrmax - ideps*2000.d0                                    
             crfile = filing(mstat,6250.,12500.,4375.,6250.)                    
             crmx17 = min(crmx17,crfile)                                        
c phaseouts                                                                     
             thresh = filing(mstat,75000.,150000.,112500.,75000.)               
             excess=1000d0*phaseunits(phagi,thresh,1000d0,agitol)
             ccr17 = ccrmax - min(crmx17,.05*excess)
c marginal tax rate for 2021 additional part of CTC                             
             if(ccr17.gt.0.and.ccr17.lt.crmx17) then                            
                rcht = .05                                                      
                pcht = 1.                                                       
             endif                                                              
             precrd = ccr17                                            
c                write(0,*) '0 precrd ',precrd                                  
         endif
         if(lawyr.le.2017) then 
            cphase = cphas(max(1,mstat))
c From 2018 the second threshold is $400,000 joint, $200,000
c otherwise. In 2021 the enhancement phases out separately above.
         else                                                 
            cphase = phctch(lawyr)                                                
            if(mstat.eq.2) cphase = phctcm(lawyr)                                 
         endif                                                                  
         if(int(extnd(88)).eq.1) then
            excess=1000d0*phaseunits(phagi,cphase,1000d0,agitol)
         else
            excess=max(0d0,phagi-cphase)
         endif
         reduc = .05d0*excess
         if(lawyr.eq.2021) then 
            chcr1 = max(0.0d0,precrd-reduc)
            if(precrd.ge.reduc) then 
                availod=0
                chcr1=precrd-reduc
            else
                availod=reduc-precrd
                odcred=max(0d0,odcred-availod)
            endif
            ctcred=0 
            chcred=chcr1
          else
c CTC worksheet line 6: if line 5 is not less than line 1, no credit
             ctcred=max(0d0,precrd-reduc)
             chcred=ctcred
          endif
         if(precrd.gt.0.and.precrd.lt.xlin10) then                              
            pcht = 1.d0                                                        
            rcht = .05d0                                                       
         endif                                                                  
c 2021 CTC is refundable and does not depend on taxbc                           
c Additional Child Tax Credit                                                   
c Sec. 24(d)(2) counts employee FICA plus half of SE tax even
c in 2011-2012. tfica includes the full SE tax.
         ssmtax=tfica-.5d0*actc_seca
           
         chcred = (1-extnd(15))*chcred 
         if(lawyr.ge.2022) then 
c Schedule 8812 lines 9-10. Only joint returns double $200,000.
            excess200K=1000d0*phaseunits(phagi,200000d0*max(1d0,d(7)),
     &                                  1000d0,agitol)
            ctcred=max(0d0,precrd-.05d0*excess200K)
            chcred=ctcred
c Lines 13-14: only tax limits the nonrefundable credit (avail, below).
c The $4,500 ($4,800 in 2023) test on line 16b only decides who may
c use Part II-B for the refundable part.
         endif

c Education Credit                                                              
         if(lawyr.eq.1998)  then                                                
           edcred = d(143)+.2*d(144)                                      
         else if(lawyr.ge.1999) then                                            
           xlim = 10000.                                                        
           if(lawyr.le.2002) xlim = 5000.                                       
           life = .2*min(d(144),xlim)                                        
c           if(d(110).gt.0.and.                                              
c     &            (lawyr.le.2008.or.lawyr.gt.2017)) then                       
c             if(d(143)/d(110).le.hplm) then                              
c                hope = d(143)                                               
c             else                                                              
c                colc = min(2*hplm*d(110),d(143))                         
c                cold = min(hplm*d(110),colc)                                
c                hope = .5*(colc + cold)                                        
c             endif                                                             
c           endif                                                               
c ARRA 2009 - American Opportunity Credit                                       
c           if(lawyr.ge.2009.and.lawyr.le.2017) hope = d(143)                
           hope = d(143)                                                     
           if(sepret.eq.2) then                                                 
c You cannot claim edcred if filing status is married filing separately         
              hope = 0.                                                         
              life = 0.                                                         
           endif                                                                
           hoperf = 0.                                                          
           if(lawyr.ge.2009.and.d(158).gt.0.0d0) hoperf = .4*hope            
           hope = hope - hoperf                                                 
           edcred = hope + life                                                 
           if(life.eq.0.0d0) hope = edcred                                      
           if(hope.eq.0.0d0) life = edcred                                      
         endif                                                                  
         phase1 = edphls(lawend)*xndxa(lawyr)/xndxa(lawend)                     
         phase2 = edphhs(lawend)*xndxa(lawyr)/xndxa(lawend)                     
         if(mstat.eq.2) then                                                    
           phase1 = edphlm(lawend)*xndxa(lawyr)/xndxa(lawend)                   
           phase2 = edphhm(lawend)*xndxa(lawyr)/xndxa(lawend)                   
         endif                                                                  
         pedu = 0.                                                              
         redu = 0.                                                              
         if(lawyr.le.2008) then                                                 
           if (agi.ge.phase2) edcred = 0.                                       
           if (agi.gt.phase1.and.agi.lt.phase2.and.edcred.gt.0) then            
             pedu = 1.                                                          
             redu = 100*edcred/(10000.*d(07))                                
             edcred = edcred*(phase2-agi)/(10000.*d(07))                     
           endif                                                                
         else                                                                   
c ARRA 2009+ phaseouts only for American Opportunity Credit(refundable)         
c reflects lines from 2009 form 8863                                            
           hoptot = hope + hoperf                                               
           phaseh = 90000.                                                      
           if(mstat.eq.2) phaseh = 180000.                                      
           delta = 10000*d(7)                                                
           phash1 = phaseh - delta                                              
           excess = phaseh - agi                                                
           if(excess.le.0.0d0) then                                             
              hope = 0                                                          
              hoperf = 0                                                        
              life = 0                                                          
              edcred = 0                                                        
           else                                                                 
              if(excess.ge.delta) then                                          
                 pcnt = 1.                                                      
              else                                                              
                 pcnt = excess/delta                                            
              endif                                                             
              hope = hoptot*pcnt                                                
              if (agi.gt.phash1.and.agi.lt.phaseh.and.hope.gt.0) then           
                pedu = 1.                                                       
                redu = 100*hope/delta                                           
              endif                                                             
              if(d(158).gt.0.0d0) hoperf = .4*hope                           
              hope = hope - hoperf                                              
           endif                                                                
c Phaseouts for the Lifetime Learning Credit (non-refundable) 2009+             
           excess = phase2 - agi                                                
           if(excess.le.0.0d0) then                                             
              life = 0                                                          
           else                                                                 
              if(excess.ge.delta) then                                          
                 pcnt = 1.                                                      
              else                                                              
                 pcnt = excess/delta                                            
              endif                                                             
              life = life*pcnt                                                  
              if (agi.gt.phase1.and.agi.lt.phase2.and.life.gt.0) then           
                pedu = 1.                                                       
                redu = 100*life/delta                                           
              endif                                                             
           endif                                                                
           edcred = hope+life                                                   
         endif                                                                  
c  Stacking Credits: old credits first, child and education credits last        
c           oldcr =                                                             
c     &    chcr+elder+d(33)+d(35)+d(37)+d(38)+d(40)              
         oldcr = elder+d(35)+d(38)+d(40)+d(37)                      
         if(lawyr.ne.2021) oldcr = chcr+oldcr                                   
         if(lawyr.eq.2021)  then                                                
            newcr = edcred+famcr+odcred
         else                                                                   
            newcr = edcred+chcred+famcr                                         
         endif                                                                  
         totcr = newcr+oldcr
         if (taxbca.ge.oldcr.and.taxbca.lt.totcr) then                          
c tax after old ref + child + life credits                                      
           taxtmp = max(0.0d0,taxbca-totcr)                                     
c           edcred = taxbca - taxtmp                                            
         endif                                                                  
      endif  
c total non-refundable credits                                                  
      chcrbc = chcr                                                             
      avail = taxbc                                                             
      if(lawyr.ge.2000) avail = avail + almtax
c Pre-P.L. 110-351 section 21. Reuse the Form 2441 rate,
c earnings and tax limits. c(245) is before the liability
c limit, like c(176). c(246) is after it, like c(53).
      careold=chcrbc
      if(lawyr.ge.2009.and.in(lawst,2009,2013)) then
         if(sepret.eq.1.and.int(extnd(49)).ne.207) then
            nold=min(2,int(rawcare))
            if(nold.gt.ncccr.and.extnd(73).le.0d0) then
               carecap=merge(8000d0,3000d0,lawyr.eq.2021)
               cost=max(0d0,min(d(64),carecap*nold,carelim))
               careold=max(0d0,1-extnd(57))*(chr*cost)
            endif
         endif
      endif
      if(lawyr.eq.2021) then
         capold=careold
      else if(lawyr.lt.1998) then
         capold=min(careold,max(0d0,taxbc-tamt))
      else
         capold=max(0d0,min(careold,avail))
      endif
c Schedule R, separate from the federal credit totals. Before
c 1998 subtract Form 6251 tentative tax before the AMT foreign
c credit, even when no AMT is payable. In 1998-99 only care
c precedes Schedule R. From 2000 include AMT and subtract FTC.
      eldroom=taxbca
      if(lawyr.lt.1998) eldroom=taxbc-tamt
c 1997 Form 6251 Part IV uses 10% on gain within the regular
c lower bracket. Reuse taxng in double precision so tax97's
c single-precision .10 cannot move the zero-credit boundary.
      if(lawyr.eq.1997.and.ltg.gt.0d0.and.d(9).gt.0d0) then
         amgain=min(alminc,ltg)
         amlow=min(amgain,taxinc)
         eldtmt=.26d0*(alminc-amgain)+.10d0*amlow+
     &          .20d0*(amgain-amlow)
         eldroom=taxng+.10d0*min(taxinc,ltg)-eldtmt
      endif
      if(lawyr.ge.2000) eldroom=eldroom-d(34)
      if(lawyr.eq.2001.and.d(9).gt.0d0) then
c Form 1040 line 42 precedes the line 47 rate reduction.
c All Schedule R incomes are in the 15% bracket. Schedule D
c taxes the eligible gain at 10%. Dependents retain the 10%
c initial bracket. Use the same AMT floor as Form 6251.
         ordinc=max(0d0,taxinc-ltg)
         eldtax=.15d0*ordinc+.10d0*(taxinc-ordinc)
         if(d(105).gt.0d0)
     &      eldtax=eldtax-.05d0*min(6000d0,ordinc)
         eldroom=eldtax+d(46)-d(34)
         if(extnd(50).le.0d0) eldroom=max(eldroom,tamt-amtftc)
      endif
c Use the care amount before clipping it to taxbc. Care is
c refundable in 2021. Education follows Schedule R.
      if(lawyr.ne.2021) eldroom=eldroom-chcrbc
      eldallow=eldschr(d,lawyr,agi,ssagi,eldroom)
c Section 26(a), Form 2441 and Schedule R. Subtract tentative
c minimum tax before the AMT foreign tax credit, even if no AMT
c is due. Care comes first, then Schedule R, then other credits.
c Keep the tentative Schedule R amount for state calculations.
      if(lawyr.lt.1998) then
         avail=max(0d0,taxbc-tamt)
         chcr=min(chcrbc,avail)
         eldok=min(elder,avail-chcr)
         othercr=d(35)+d(37)+d(38)+d(40)
         oldcr=chcr+eldok+
     &         min(othercr,avail-chcr-eldok)
         crdlst=max(0d0,chcrbc+elder+othercr-avail)
      else if(lawyr.ne.2021) then
        chcr = min(chcr,avail)                                                  
        avail = max(0.0d0,avail - chcr - elder - d(34))                      
       chcr=max(0d0,chcr)
      endif
      if(lawyr.ge.1998)  then                                                   
         edcred = min(avail,edcred)                                             
         avail = avail - edcred                                                 
      endif                          
      if(lawyr.eq.2021) then 
         odcred=min(avail,odcred)
         avail=avail-odcred
       endif                                           
      avail = max(0.0d0,avail - d(38) - d(35) - d(40))                 
      credit = oldcr + edcred + famcr
      if(lawyr.eq.2021) credit=credit+odcred
      if(lawyr.ge.1998.and.lawyr.ne.2021)  then                                 
         chcred = min(avail,chcred)                                             
         avail = avail - chcred                                                 
         credit = credit + chcred                                               
      endif
c                                   
      if(lawyr.ge.2000) then                                                    
        crdlst = max(0.0d0,credit - taxbc - almtax)                             
      else if(lawyr.ge.1998) then
        crdlst = max(0.0d0,chcr + elder + ctcred - taxbc)
c In 1998-99 oldcr includes care before the Form 2441 limit.
c Form 1040 line 49 caps credits at regular tax even with no CTC.
c Apply the cap before ralm to avoid subtracting that rate twice.
        if(lawyr.ge.1998.and.credit.gt.taxbc) then
           crdlst = max(crdlst,credit-taxbc)
           credit = taxbc
        endif
      endif                          
c Phase-out Indicator for SS Benefits                                           
      rssa=0.                                                                   
      if(pssa.eq.1) then                                                        
         if(lawyr.ge.1994.and.peic.gt.0.d0) then                                
            if(reic.ne.rtbs) then                                               
               if(pssa1.eq.1)  then                                             
                  rssa= .85*rgrate                                              
               else if(pssa2.eq.1) then                                         
                  rssa=.5*rgrate                                                
               endif                                                            
            else                                                                
               if(pssa1.eq.1) then                                              
                  rssa= .85*(rgrate-reic)+reic                                  
               else if(pssa2.eq.1) then                                         
                  rssa=.5*(rgrate-reic)+reic                                    
               endif                                                            
            endif                                                               
         else                                                                   
           rssa=.5*rgrate                                                       
         endif                                                                  
      endif                                                                     
c Phase out indicator for elderly credit                                        
      if(exagi.gt.0.and.elder.gt.0) then                                        
        pold=1.                                                                 
        rold=max(0.0d0,.15*dagidw*(50-rssa))                                    
      endif                                                                     
c Phase-out Indicator for Rental Loss                                           
      rrent=0.                                                                  
       if(prent.eq.1.)                                                          
     & rrent= abs(max(d(73),-25000.0d0/sepret))/(50000.0d0/sepret)*          
     & (rgrate-reic)+reic                                                       
c Phase-out Indicator for ira                                                   
       pira = 0                                                                 
       rira=0.                                                                  
       if(agira.gt.phaira.and.d(29).gt.0.and.ira.gt.0) then                  
         pira = 1                                                               
         rira= min(iramax,d(29))/range*rgrate                                
         if(peic.gt.0.0d0) then                                                 
           if(reic.ne.rtbs)                                                     
     & rira = min(iramax,d(29))/range*(rgrate-reic)+reic                     
         endif                                                                  
       endif                                                                    
       if(extnd(58).gt.0) then                                                  
         pira = 0                                                               
         rira = 0.                                                              
       endif                                                                    
c                                                                               
      rrate = rssa+rira+rrent+rchild+rold+rdisab                                
     &+rgrate+rdical+(rsave+rxmp)*100+rded+rexem                                
     &-rchar+rcasu+rmisc+redu                                                   
      rate = rrate + reic + rcht                                                
c Phase-out indicator for Almtax                                                
      palm = 0.                                                                 
      ralm = 0.                                                                 
c The credit limit can put tax on the AMT schedule without AMT.
      if((almtax.gt.0.or.(lawyr.lt.1998.and.crdlst.gt.0.and.
     &    tamt.gt.0)).and.d(105).ne.1) then
         coeff=1.                                                               
         if(exclnt.gt.0.and.phaout.gt.0) coeff=1.25                             
         if(lawyr.ge.1997.and.alminc.lt.ltg) almrat = 0.                        
         ralm=coeff*almrat*100*dagidw                                           
         if(cded.gt.0) then                                                     
          ralm=coeff*100*almrat*(dagidw+ddeddw-.02*pmisc*dagidw)                
          if(lawyr.gt.1993.or.lawyr.lt.1989)                                    
     & ralm=coeff*100*almrat*(dagidw+ddeddw-.02*pmisc*dagidw-                   
     & (.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw)                               
          if(amedadd.gt.0d0) then
            if(.025d0*agix.lt.edical) then
             ralm=ralm+coeff*.025d0*dagidw*100*almrat
            else
             ralm=ralm-coeff*efloor*dagidw*100*almrat
            endif                                                               
          endif                                                                 
         endif                                                                  
         if(taxbca.lt.credit) ralm=ralm-                                        
     & rgrate*(dagidw-.5*pchar1-.3*pchar2)-rded-rmisc-rexem                     
        if((lawyr.eq.1997.and.ltg.gt.alminc).or.
     &     (lawyr.ge.1998.and.ltg.gt.alminc+100.)) then
            if(amtr25.gt.0) then                                                
               ralm = .25*coeff*100*dagidw                                      
            else if(amtr15.gt.0.and.amtr25.eq.0) then                           
               ralm = cgrate*coeff*100*dagidw                                   
            else if(amtr5.gt.0.and.amtr15.eq.0.and.amtr25.eq.0) then            
               ralm = cgrat1*coeff*100*dagidw                                   
            endif                                                               
         endif                                                                  
         if(lawyr.ge.1998.and.tamt.eq.0) ralm= rcht + rchild + rold             
         if(pchar1.eq.1.and.rgrate.eq.0) ralm=ralm*(1-pchar1*.5)                
         ralm = ralm - rrate                                                    
         if(ralm.gt.0) palm = 1.                                                
         rate = ralm + reic + rcht + rrate                                      
      endif                                                                     
c  Starting in 2001, the Child Tax Credit is refundable to the extent           
c  of 10 percent of earned income in excess of $10,000                          
      earnch = max(0.0d0,earned)
      if(ideps.gt.2.and.in(lawyr,1998,2000)) then                                                   
         xline5 = max(0.0d0,ssmtax-earncr)                                 
c Form 8812 line 8: unused credit after the CTC phaseout.
         xline8 = max(0d0,ctcred-chcred)
         chcr1 = min(xline5,xline8)
         if(chcr1.eq.xline8) raddcr = rgrate                                  
      elseif(lawyr.ge.2001.and.lawyr.ne.2021) then                                 
c Part II-B: nlaw put the payroll component in rpay (c(207))
c before option 49. Subtract the EIC even if another limit binds.
         if(ideps.gt.2) rpay = rpay - reic
         earlim = ealim(lawyr)                                                   
c 2019 through 2023 eapct set to 2018 value. Please fix when actual numbers come
         tenpct = eapct(lawyr)*max(0.0d0,earnch - earlim)                        
         if(lawyr.le.2017) then                                                  
c Schedule 8812 line 1 is the credit after the phaseout (ctcred)
            xl5 = ctcred-chcred
            chcr1 = min(xl5,tenpct)
            if(ideps.gt.2.and.tenpct.lt.xl5) then
               chcr1=min(xl5,max(tenpct,max(0d0,ssmtax-earncr)))
            endif          
         else
c Schedule 8812: cap the unused credit after phaseout per child
c (2022-2023 lines 16a-17, starting with line 12 minus line 14).
            refch = refcha(lawyr)
            xl5 = min(max(0d0,ctcred-chcred),refch*ideps)
            xl8 = tenpct  
            if(ideps*refch.lt.refchm(lawyr)) then            
               chcr1 = min(xl5,xl8)
            else                                                                  
               if(xl8.lt.xl5) then
                  xl14 = max(xl8,max(0.0d0,ssmtax-earncr))                           
                  chcr1 = min(xl5,xl14)
               else                                                                
                  chcr1 = xl5         
               endif                                                               
            endif                                                                 
         endif
       
         raddcr = 0.                                                             
         chcr1 = (1 - extnd(15))*chcr1
         if(chcr1.gt.0) paddcr = 1
c Under AMT, nlaw measures the refund change directly.
         if(paddcr.eq.1.and.(almtax.eq.0.or.d(105).eq.1)) then
c If the refund uses the entire phased-down balance, another
c dollar of wages shifts credit from refundable to nonrefundable.
            if(chcr1.eq.ctcred-chcred.and.chcred.gt.0) then
               raddcr = rgrate
               if(chcred.eq.xlin10)  raddcr = raddcr + rchild
               zz=ideps*chcmax                        
               if(pcht.eq.1.or.(precrd.lt.zz.and.agi.gt.cphase))           
     &            raddcr = raddcr + 5.                                                  
c At the per-child cap the refund is flat. Below it, use the
c earnings rate or the Part II-B payroll tax rate, as applicable.
            else if(chcr1.lt.xl5) then
               if(chcr1.eq.tenpct) then
                  raddcr = -eapct(lawyr)*100
               else if(chcr1.eq.ssmtax-earncr) then
                  raddcr = rpay
               endif
            endif                                                                  
            rate=rate+raddcr                                                       
         endif                                                                   
      endif                                                                     
c 2009-2010 Making Work Pay and Government Retiree Credits                      
c (refundable line 63 of 2009 Form 1040)                                         
      wpaycr = 0                                                                
      pwpay = 0                                                                 
      rwpay = 0                                                                 
      if((lawyr.eq.2009.or.lawyr.eq.2010).and.                                  
     &d(105).lt.1.and.earny.gt.0.and.agi.lt.95000*d(7)) then              
         crwpay = 400.                                                          
         wpaycr = max(0.0d0,min(crwpay*d(7),.062*earny) -                    
     &   .02*max(0.0d0,agi-d(7)*75000))                                      
         if(wpaycr.gt.0.and.agi.gt.d(7)*75000) then                          
           rwpay = 2.                                                           
           pwpay = 1                                                            
           rate = rate + rwpay                                                  
         endif                                                                  
c        if(d(91).gt.0.and.earnch.eq.0.)                                     
         if(d(91).gt.0)                                                      
     & wpaycr = max(0.0d0,wpaycr - min(d(91),d(7)*250))                   
      endif                                                                     
      credit = credit+d(34)
c            write(0,*) '3 credit', int(credit) 
c 2014+ Premium Tax Credit (form 8962)
      ptcr = 0
      pptcr = 0
      rptcr = 0
      if(lawyr.ge.2014.and.d(105).lt.1.d0) then
        family = d(7)+d(8)
        fedpov = fpov(lawyr,1)+fpov(lawyr,2)*(family-1)
        if(d(6).eq.2.d0) 
     &    fedpov = apov(lawyr,1)+apov(lawyr,2)*(family-1)
        if(d(6).eq.12.d0) 
     &    fedpov = hpov(lawyr,1)+hpov(lawyr,2)*(family-1)
c IRC 36B(d)(2)(B) adds untaxed Social Security and excludes
c generic transfers (d(41)).
        hagi = agi+d(91)-ssagi+d(221)
        perc = 100*hagi/fedpov
        if(perc.gt.300.d0.and.perc.lt.400) then
          figure = .095d0
          rptcr = figure*100
        else if(perc.le.300.d0.and.perc.ge.133) then
          figure = .03d0+(perc-133.d0)*.065d0/167.d0
c         rptcr = figure*perc*.065d0/167.d0
          rptcr = -.0218 + (.07784/fedpov)*hagi
        else if(perc.lt.133) then
          figure = .02d0
          rptcr = figure*100
        endif
c       write(0,*) 'perc hagi figure',perc,hagi,figure
        if(perc.lt.400.d0) then
           premium = d(222)
           hiphase = figure*hagi
           ptcr = d(222) - hiphase 
c          write(0,*) 'hiphase',hiphase
c          write(0,*) 'premium',premium
c          write(0,*) 'ptcr',ptcr
           pptcr = 1
        endif
c       write(0,*) 'premium tax credit',ptcr
c       write(0,*) 'marginal rate for premium tax credit',rptcr
      endif
      rate = rate + rptcr                                                                           
c Credit if no AMT                                                              
      crdnoa =credit                                                            
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
c      if(extnd(15).ne.0.0d0) chcr1 = 0.                                        
      taxnoa = taxbc-crdnoa-earncr-chcr1-hoperf-wpaycr-rfchcr-ptcr
c 2021 Child and Dependent care credit is refundable                            
      if(lawyr.eq.2021) taxnoa = taxnoa - chcr                                  
c      write(0,*) 'taxnoa taxbc crdnoa chcr1 chcr earncr',                      
c     & taxnoa,taxbc,crdnoa,chcr1,chcr,earncr                                   
      pmcare = 0                                                                
      rmcare = 0
      dicare=0                                                                
      if(lawyr.ge.2000) then                                                    
         dicare = 0.                                                            
c 2013+ Additional Medicare tax on "unearned" Investment Income                 
         if(lawyr.ge.2013) then                                                 
            thres = 200000.d0                                                    
            if(mstat.eq.2.or.sepret.eq.2) thres = 250000.d0/sepret               
            agi8960=agi-min(.001d0,max(0d0,d(12)))
            if(agi8960.gt.thres) then
c Form 8960 line 4a uses the Schedule E income on Schedule 1.
               dinc=max(0.0d0,d(14)+max(0d0,d(12)-.001d0)+capgn)
c pbusinc/sbusinc pay SECA (sstax), so 1411(c)(6) keeps them out of
c net investment income (Form 8960), as law24
               if(extnd(31).eq.0)dinc=dinc+schede+eblnii
              
c Form 8960 lines 9a-b. Allocate income tax on gross income.
c The sales tax election excludes only the line 9b deduction.
               expnse=0d0
               if(cded.eq.1) then
                  if(saletax.eq.0d0) then
                     expnse=d(50)
                     if(lawyr.ge.2018) expnse=min(expnse,stxlim)
                     expnse=expnse*min(1d0,dinc/agi8960)
                  endif
                  expnse=expnse+busint
               endif
               dinc=max(0d0,dinc-expnse)
               dicare = .038d0*min(dinc,agi8960-thres)
               if(agi8960-thres.lt.dinc) then
                  pmcare = 1.d0                                                 
                  rmcare = 3.8d0                                                
               endif                                                             
               rate = rate + rmcare + rmear                                      
            endif                                                                
            taxnoa = taxnoa + dicare                                             
         endif                                                                  
         taxaft = max(0.0d0,taxbc+almtax+dicare-credit)
      else                                                                      
         taxaft = max(0.0d0,taxbc-credit)+almtax                                       
      endif
      if(lawyr.lt.1998) then
c While regular tax less credits is below tentative minimum tax,
c the next dollar bears the minimum tax rate plus any EIC slope.
c A care percentage step can cross the limit in that dollar.
         if(crdlst.gt.0.and.almtax.eq.0) then
            floorate=0d0
            if(tamt.gt.0) floorate=rrate+ralm
            rate=reic+max(floorate,rrate-100d0*crdlst)
         endif
c From 1998 only the phased-down credit can exhaust tax.
c taxbca includes AMT starting in 2000.
      else if(crdlst.gt.0.or.
     & (lawyr.ne.2021.and.ctcred.gt.0.and.
     &   ctcred+chcr+elder+edcred+d(34).ge.taxbca).or.
     & (lawyr.eq.2021.and.                                                      
     &   elder+edcred+d(34).ge.taxbca)) then                                 
         credit = taxbca
         if(dagidw.ne.0.and.reic.gt.0) reic = reic/dagidw                       
         if(lawyr.ge.2000) rate = reic + raddcr + rdical                        
         if(lawyr.lt.2000) rate = reic + raddcr + ralm                          
      endif                                                                     
c d(182)  - first time home buyer credit                                     
      tax = taxaft - earncr - chcr1 - hoperf - wpaycr - rfchcr                  
     &      - d(182)
c 2021 Child and Dependent care credit is refundable                            
      if(lawyr.eq.2021) tax = tax - chcr
c 2006 Refundable Credit for Federal Telephone Excise Tax Paid                  
      telcr = 0.                                                                
      if(lawyr.eq.2006.and.exemps.gt.0)telcr = 10*(min(exemps,4.0d0)+2.)        
      tax = tax - telcr
c 2020-1 Refundable Recovery Rebate Credit                                      
      cares = 0.d0                                                              
      rcare = 0.d0                                                              
      eip1 = 0.d0                                                               
      eip2 = 0.d0                                                               
      eip3 = 0.d0                                                               
      if(lawyr.ge.2020.and.d(105).lt.1.d0) then                              
        ncare = 1                                                               
        if(mstat.eq.2) ncare = 2                                                
c Sections 6428, 6428A and 6428B. A separate return keeps d(3)=2
c even when dependents make mstat head of household in taxsim.
        phmult = ncare
        if(d(3).ne.2.and.(mstat.eq.4.or.mstat.eq.7)) phmult = 1.5d0
        phcare = 75000.d0 * phmult
        if(lawyr.eq.2020) then                                                  
c Sections 6428 and 6428A use the same under-17 count as the CTC.
          eip1 = 1200.d0*ncare + 500*ideps
          eip2 =  600.d0*ncare + 600*ideps
          if(agi.gt.phcare) then                                                
            eip1 = max(0.0d0,eip1 - .05*(agi - phcare))                         
            eip2 = max(0.0d0,eip2 - .05*(agi - phcare))                         
            if(eip1+eip2.gt.0.d0) rcare = .05                                   
          endif                                                                 
        endif                                                                   
        if(lawyr.eq.2021) then                                                  
          phmax = 80000.d0 * phmult
          if(agi.lt.phmax) then                                                 
            eip3 = 1400.d0*ncare + 1400.d0*d(8)                              
            if(agi.gt.phcare) then                                              
              rcare = (phmax-agi)/(phmax-phcare)                                
              eip3 = eip3*rcare                                                 
            endif                                                               
          endif                                                                 
        endif                                                                   
        if(extnd(22).eq.0.) then                                                
           cares = eip1 + eip2 + eip3
           rcare = rcare*100
           rate = rate + rcare                                              
        endif                                                                   
      endif     
      if(int(extnd(22)).eq.0)tax = tax - cares
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
c  d46 is computed other taxes, a residual                                   
c (earncr-eitc) refundable part of Earned Income Credit                         
      eitc = earncr                                                             
      if (taxaft.le.eitc) eitc = taxaft                                         
      taxsoi = taxaft - eitc 
c      taxsoi = taxaft - eitc + rrcred                                          
      pretax = max(regtax,almtax,(tax+credit+eitc+chcr1))                       
      if(lawyr.eq.2021)                                                         
     & pretax = max(regtax,almtax,(tax+credit+eitc+chcr1+chcr))                 
      crdnon=credit             
      taxnon=max(0.0d0,taxbc+almtax-crdnon) 
c      if(extnd(53).eq.d(100).and.d(100).ne.0) call prntdc(d)           
c 2008 recovery rebate pages 62-63 of 
c https://www.irs.gov/pub/irs-prior/i1040gi--2008.pdf
      t08crd=0.d0
      if(lawyr.eq.2008.and.d(105).lt.1.d0) then
c Worksheet lines 5-9 add the allowed CTC back to tax after credits.
        b08crd=min(taxnon+chcred,600.d0*d(7))
c Lines 10-11: positive net tax and gross income above the limit.
c TAXSIM lacks gross receipts. Approximate Schedule C line 7,
c Schedule E lines 3-4 and K-1 gross income with the positive
c part of each separately reported amount.
        grossc08=max(0d0,d(17)-d(216))+max(0d0,d(211))+max(0d0,d(212))
     &          +max(0d0,d(216))+max(0d0,d(214))+max(0d0,d(215))
        if(extnd(86).gt.0d0) then
c Option 86 supplies only the Schedule E total.
          grosse08=max(0d0,schede)
        else
c Option 89 folds d(211) and d(212) into otherprop. Count them
c only in grossc08.
          prop08=d(79)
          if(extnd(89).gt.0d0) prop08=prop08-d(211)-d(212)
          grosse08=max(0d0,rent)+sum(max(0d0,d(74:78)))
     &            +max(0d0,prop08)+max(0d0,d(213))
        endif
c Subtract the final Schedule E total including any rental loss
c allowed into ti. Other losses cannot offset positive amounts.
        gross08=max(0d0,ti-d17-schede-capgn-min(0d0,d(21)))
     &         +grossc08+grosse08+max(0d0,d(68))+max(0d0,d(70))
c Compare cents to ignore the dividend offset.
        gross08=dnint(100d0*gross08)/100d0
        limit08=filing(mstat,8950.,17900.,11500.,8950.)
        if(mstat.eq.5) limit08=14400
        if(d(3).eq.2) limit08=8950
c Lines 12-22: qualifying income can also trigger both the minimum
c and the child supplement. Otherwise line 9 goes straight to 22.
c Worksheet B line 4b includes SE losses and excludes alimony
c (d(21)). Add Social Security only after netting the losses.
        c08y=d(11)+d17-seded+d(91)
        if(c08y.ge.3000d0.or.
     &     (dnint(100d0*b08crd).gt.0d0.and.gross08.gt.limit08)) then
           b08crd=max(b08crd,300d0*d(7))+300d0*ideps
        endif
c Lines 23-29: only joint returns double the phaseout threshold.
c Assume no prior stimulus payment.
        b08po=.05d0*max(0.d0,agi-75000.d0*d(7))
        t08crd=max(0.d0,b08crd-b08po)
        tax=tax-t08crd
      endif
      return                                      
      end                                                                       

c Both ACTC probes start with the same payroll inputs as nlaw.
      subroutine actcprobe(d,lawyr,step,base,wages,paytax)
      implicit double precision (a-h,o-z)
      dimension d(255),base(255),wages(255),paytax(255)
      wages = d
      wages(85) = d(85) + step
      wages(11) = d(11) + step
      wages(159) = d(159) + step
      paytax = 0d0
      call sstax(wages,paytax,lawyr)
c Schedule 8812 worksheet (2023, p. 9) counts half of Form 8959
c line 13. Slot 180 includes both lines 7 and 13. Remove half
c the change in line 13 from the probe, leaving base tax intact.
      if(lawyr.ge.2013) then
         pay = max(0d0,d(85)) + max(0d0,d(86))
         extra = max(0d0,wages(85)) + max(0d0,wages(86))
         sebase = base(180) - addmedtax(d,pay)
         seprobe = paytax(180) - addmedtax(wages,extra)
         paytax(190) = paytax(190) - .5d0*(seprobe-sebase)
      endif
      end

c Schedule 8812 Part II-B: employee tax plus half of regular SE
c tax. Measure the change before option 87 can replace setax.
      double precision function actcpayrate(d,lawyr,base)
      implicit double precision (a-h,o-z)
      dimension d(255),base(255),wages(255),paytax(255)
      parameter (step=.01d0)
      call actcprobe(d,lawyr,step,base,wages,paytax)
      actcpayrate = 100d0*((paytax(190)-base(190))
     &              -.5d0*(paytax(175)-base(175)))/step
      end

c The AMT bracket alone misses preferential gains, the QBI income
c limit and changes in eligible care expenses. Recompute the ACTC
c at one cent more primary wages, holding the state deduction fixed.
      subroutine actcamtrate(d,lawyr,i)
      implicit double precision (a-h,o-z)
      common /newshr/ c(255)
      dimension d(255),wages(255),base(255)
      parameter (step=.01d0)
      base = c
      call actcprobe(d,lawyr,step,base,wages,c)
c Apply option 49 after payroll, as on the base return.
      if(i.gt.0) wages(i) = 0d0
      if(i.eq.12) wages(176) = 0d0
      c(208) = base(208)
      call law87(wages,lawyr)
c With combined wages suppressed, only indirect changes such
c as the SE tax deduction can move the EIC. Replace its slope
c in both total tax and the Part II-B payroll alternative.
      if(i.eq.11) then
         reic = 100d0*(base(59)-c(59))/step
         change = reic - base(118)
         base(118) = reic
         base(72) = base(72) + change
         if(lawyr.ge.2001.and.lawyr.ne.2021.and.nfedctc(d).ge.3)
     &      base(207) = base(207) - change
      endif
c Without AMT, the total already includes an analytical ACTC rate.
      if(base(143).eq.1) then
         raddcr = 100d0*(base(93)-c(93))/step
         base(72) = base(72) + raddcr - base(144)
         base(144) = raddcr
      endif
      c = base
      end

c Form 2441, IRC 21(a)(2) and (g). Under option 88 subtract
c one percentage point per $2,000 or fraction of excess AGI.
      double precision function cdccrate(lawyr,base,tol)
      implicit none
      integer lawyr
      double precision base,tol,pct,phaseunits
      if(lawyr.le.2002) then
         pct=max(20d0,30d0-phaseunits(base,10000d0,2000d0,tol))
      else if(lawyr.eq.2021) then
c The 20% floor itself phases out above $400,000.
         pct=max(20d0,50d0-phaseunits(base,125000d0,2000d0,tol))
         pct=max(0d0,pct-phaseunits(base,400000d0,2000d0,tol))
      else
         pct=max(20d0,35d0-phaseunits(base,15000d0,2000d0,tol))
      endif
      cdccrate=pct/100d0
      end

c IRC 21, 24(b) and 151(d)(3). Count a started interval only under
c option 88. A tiny positive remainder at a tie costs no step.
      double precision function phaseunits(base,limit,width,tol)
      implicit none
      double precision base,limit,width,tol,units,whole,ceil
      units=max(0d0,base-limit)/width
      whole=aint(units)
      if((units-whole)*width.le.tol) units=whole
c Only the fraction needs ceil, even for very large inputs.
      phaseunits=whole+ceil(units-whole)
      end

c AGI for credit and exemption worksheets, immediately after
c computing taxable benefits and unemployment compensation.
c nlaw has already cleared option 49's input on this pass.
      subroutine phasebase(d,lawyr,base,tol)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      call agiclean(d,lawyr,off,base)
      tol=0d0
      if(int(extnd(88)).ne.1) return
      call phasescale(d,lawyr,off,.true.,scale)
      tol=64d0*epsilon(base)*scale
      end

c Federal AGI c(2) with TAXSIM's synthetic $.001 dividend marker
c (and any resulting SS phase-in shift) removed.
      subroutine agiclean(d,lawyr,off,base)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/newshr/c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf,supplied
      common/comexe/isexe,agevars,depvars,ispuf
      i49=int(extnd(49))
      off=0d0
      if(.not.ispuf.and.i49.ne.12.and.lawyr.ne.2001.and.
     &   lawyr.ne.2002) off=min(.001d0,max(0d0,c(4)))
      base=c(2)-off
c The same increment may also enter taxable Social Security
c through provisional income (c152). Respect supplied benefits.
      supplied=lawyr.lt.2024.and.extnd(86).gt.0d0.and.
     &         (d(2).eq.3.or.d(2).eq.6)
      if(off.gt.0d0.and.c(79).gt.0d0.and..not.supplied) then
         ssa=c(84)
         prov=max(0d0,c(152)-off-c(203))
         if(lawyr.le.1993) then
            ss=.5d0*min(ssa,prov)
         else
            span=filing(int(d(2)),9000.,12000.,9000.,0.)
            ss=min(.85d0*ssa,.5d0*min(prov,span,ssa)
     &         +.85d0*max(0d0,prov-span))
         endif
         base=base+(ss-c(79))
      endif
      end

c Gross dollar scale of inputs reaching federal AGI in law87/law24.
c nlaw has already cleared option 49's input on this pass.
      subroutine phasescale(d,lawyr,off,incui,scale)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/newshr/c(255)
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical incui,supplied,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      i49=int(extnd(49))
      supplied=lawyr.lt.2024.and.extnd(86).gt.0d0.and.
     &         (d(2).eq.3.or.d(2).eq.6)
      a12=abs(c(4)-off)
      a14=abs(d(14))
      a20=abs(d(20))
      a21=abs(d(21))
      a68=abs(d(68))
      a70=abs(d(70))
      a79=abs(d(79))
      a82=abs(d(82))
      a91=abs(d(91))
      if(.not.ispuf) then
         if(i49.ne.12) a12=abs(x(13))+abs((c(4)-off)-x(13))
         if(i49.ne.14) a14=abs(x(14))+abs(d(14)-x(14))
         if(i49.ne.20) a20=abs(x(19))+abs(d(20)-x(19))
         if(i49.ne.21) a21=abs(x(18))+abs(d(21)-x(18))
         if(i49.ne.68) a68=abs(x(15))+abs(d(68)-x(15))
         if(i49.ne.70) a70=abs(x(16))+abs(d(70)-x(16))
         if(i49.ne.79) a79=abs(x(17))+abs(d(79)-x(17))
         if(i49.ne.82) then
            ui=max(x(21),x(35)+x(36))
            a82=abs(ui)+abs(d(82)-ui)
         endif
         if(i49.ne.91) a91=abs(x(20))+abs(d(91)-x(20))
      endif
c TI plus allowed adjustments, taxable UI and taxable benefits.
      scale=a12+a14+abs(d(19))+a20+a21+sum(abs(d(22:24)))
     &     +abs(d(72))+abs(d(224))+abs(c(17))
      if(incui) scale=scale+abs(c(78))
      if(supplied) then
         scale=scale+abs(c(79))
      else if(c(79).gt.0d0) then
         scale=scale+a91
         if(lawyr.eq.2020.and..not.incui) scale=scale+a82
      endif
c Joint wage trials split the increment before recombining it.
c Clearing slot 85 or 86 leaves the previously summed 11 intact.
      if(i49.ne.11) then
         wp=d(85)
         ws=d(86)
         if(i49.eq.85) wp=d(11)-ws
         if(i49.eq.86) ws=d(11)-wp
         if(.not.ispuf) then
            scale=scale+abs(x(11))+abs(x(12))
     &           +abs(wp-x(11))+abs(ws-x(12))
         else
            scale=scale+max(abs(d(11)),abs(wp)+abs(ws))
         endif
      endif
c Schedule D and Form 461. Use only the allowed loss when
c capped, otherwise count offsetting components separately.
      if(c(5).lt.c(6)) then
         scale=scale+abs(c(6))
      else
         scale=scale+a68+a70+abs(d(18))
      endif
      if(c(226).gt.0d0) then
         scale=scale+abs(eblf(lawyr,d))
      else
         if(i49.ne.17) then
            if(.not.ispuf) then
               scale=scale+abs(x(53))+abs(x(54))
     &              +abs(d(17)-(x(53)+x(54)))
            else
               scale=scale+abs(d(17))
            endif
         endif
         scale=scale+abs(d(211))+abs(d(212))+abs(d(214))
     &      +abs(d(215))
         if(extnd(86).gt.0d0) then
            scale=scale+abs(d(142))
         else
            scale=scale+abs(c(151))+sum(abs(d(74:78)))+abs(d(213))
            if(.not.ispuf.and.extnd(89).gt.0d0.and.i49.ne.79) then
c Option 89 copies 211 and 212 into 79 before option 49.
c Count their inputs once, even if one copy was cleared.
               scale=scale+abs(x(17))
     &            +abs(d(79)-(x(17)+x(3)+x(23)))
               if(i49.eq.211) scale=scale+abs(x(3))
               if(i49.eq.212) scale=scale+abs(x(23))
            else
               scale=scale+a79
            endif
         endif
      endif
      end
