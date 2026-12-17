      subroutine latax(d,c,statax,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2020) then
         call latax77(d,c,statax,law)
      elseif(law.ge.2021) then
         call latax21(d,c,statax,law)
      endif
      return
      end

c taxsim.for increments nrec once per return and state, before the
c base calculation. Keep that filing decision for the marginal pass
c so the rate increment cannot turn a nonfiler into a filer.
      logical function la_nonfiler(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/nrecc/nrec
      integer, save :: lastrec=-1
      logical, save :: exempt
      logical la_base_nonfiler
      if(nrec.ne.lastrec) then
         exempt=la_base_nonfiler(d,c,law)
         lastrec=nrec
      endif
      la_nonfiler=exempt
      return
      end

c R.S. 47:101(A)(1) exempts federal nonfilers from Louisiana tax.
c Apply IRS Pub. 501, Tables 1-2, to nonblind singles under 65 with
c only wages and taxable interest. Other income can require filing.
      logical function la_base_nonfiler(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      la_base_nonfiler=.false.
      if(law.lt.2018.or.law.gt.2025) return
      if(d(2).ne.1d0.or.any(d(8:10).ne.0d0)) return
      if(min(d(11),d(14)).lt.0d0) return
      if(any(d(17:24).ne.0d0).or.any(d(211:216).ne.0d0)) return
      if(any(d((/41,68,70,72,79,82,91/)).ne.0d0)) return
c taxsim.for adds .001 to dividends even when none were received.
      if(d(12).ne.0.001d0) return
      gross=d(11)+d(14)
c Use the federal standard deduction before forced itemization.
c law87 saves it in zbrst. law24 applies the dependent cap to zbr.
c Option 79 shifts the state law year but leaves d(101) federal.
      threshold=c(177)
      if(int(d(101)).ge.2024) threshold=c(3)
      if(d(105).gt.0d0) then
         la_base_nonfiler=gross.le.threshold
      else
         la_base_nonfiler=gross.lt.threshold
      endif
      return
      end

      subroutine latax21(d,c,statax,law)
      implicit double precision (a-h,o-z)
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist /la19/agip,blindcr,earncr,frac,expense,taxbc,
     & credit,chcref,chcnoref,crdref,crdnoref,statax,pent,pens
      namelist/la19b/agi,subtr,penexc,ftadd,ftadd1,ftadd2,taxinc
      namelist/la19a/exc,taxinc,
     & aa,ab,ac1,ac2,ac3,ad,ae,af,aft,ag,agt,ah,aht,taxbc,tax1,tax2,tax3
      logical in,la_nonfiler
      dimension d(255),c(255)
      dimension xmpt(2021:last),xmpd(2021:last),xmpeld(2021:last)
      dimension tab21(2,3,2021:2024)
      dimension mstsep(7),msthoh(7)

c     Louisiana combines standard deduction and exemptions
      data xmpt /4*4500d0,las*4500d0/
      data xmpd/4*1000d0,las*1000d0/
      data xmpeld/4*6000,las*12000/
      dimension retmaxa(2021:last)
      data retmaxa/4*6000,las*12000/
 
      data tab21/
     1 12500d0,2.00d0,50000d0,4.00d0,1.d20,6.00d0,
     2 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0,
     3 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0,
     4 12500d0,1.85d0,50000d0,3.50d0,1.d20,4.25d0/

      data mstsep/1,1,2,1,1,2,1/
      data msthoh/1,2,2,3,1,2,1/
      sep=real(mstsep(int(d(2))))
      mst=d(2)
      chcref=0d0
      chcnoref=0d0
      frac=0d0
      expense=0d0


C Retirement Income Exemption for taxpayers over 65
      pension=d(20)+d(72)
      pent=0
      pens=0
      if(law.ge.1981.and.d(9).gt.0) then
         if(d(7).eq.1.and.d(9).eq.1) then
            pent=twn(d(20)+d(72),0d0,retmaxa(law))
         else
            call penalloc(d,pension,55,penta,pensa)
            if(d(205).ge.65) pent=twn(penta,0d0,retmaxa(law))
            if(d(206).ge.65) pens=twn(pensa,0d0,retmaxa(law))
         endif
      endif
      penexc=pent+pens

c Taxable Social Security Benefits
      ssben=c(79)

c Excess Itemized Deductions
      nfile=msthoh(int(d(2)))
      if(in(law,2021,2022)) then 
         xitded=max(0d0,c(20)-zbrack(nfile,law)/sep)
      elseif(law.ge.2023) then
         xitded=max(0d0,c(20)-zbrack(nfile,law)/sep)
      endif

c LA federal income tax deduction
      if(law.le.2021) then
         fedtax=c(52)+c(173)
         fedtax=c(01)+c(93)+c(59)+c(186)
c 2021 IT-540 Line 9 worksheet: Form 1040 line 22 (tax plus AMT less
c the nonrefundable credits c(58), incl. the credit for other
c dependents; the 2021 child care credit is refundable and is not in
c line 22) plus the NIIT c(173).
         fedtax=max(0d0,c(52)+c(70)-c(58))+c(173)
      else
         fedtax=0d0
      endif

c LA Schedule E limitation on federal deduction for exempt income
      subtr=0d0
      ftadd=0d0
      subtr=penexc+ssben
      ftadd=0d0
      if(law.le.2021) then
         if(min(c(2),fedtax,subtr).gt.0d0) then
            if(subtr.le.50000.d0) then
              ftadd1 = .25*max(0.d0,subtr-15000.d0)
            else
              ftadd1 = 8750.d0 + .4*(subtr - 50000.d0)
            endif
            perc = min(1.d0,subtr/c(2))
            ftadd2 = fedtax*perc
            if(extnd(30).gt.0) then 
               ftadd = min(ftadd1,ftadd2)
            else
               ftadd=ftadd2
            endif
         endif
      endif

c AGI
      agi=c(2)
      agi=agi-subtr+ftadd

c Tax Table Income Income
      if(law.le.2024) then 
         taxinc=max(0d0,agi-fedtax)
      else
         stded=12500
         if(mst.eq.2.or.mst.eq.4) stded=stded*2
         taxinc=max(0d0,agi-stded)
      endif
      if(int(extnd(30)).eq.119) write(*,la19b)

c Tax Table Tax from Form 540B Tax Computation Worksheet
c https://www.revenue.louisiana.gov/taxforms/6935(11_02)F.pdf
c From form IT-540b Non-Resident Tax
      if(law.le.2024) then
c IT-540 lines 6A-6B count the filer even when claimed elsewhere.
c Apply the combined allowance against the lowest bracket.
         units=max(1d0,d(7))
         aa=taxinc
         ab=min(tab21(1,1,law)*units,aa)
         ac1=xmpt(law)*units
         if(mst.eq.4) ac1=2*xmpt(law)
         ac2=xmpd(law)*(d(8)+d(9))
         ac3=ac1+ac2
         exemp=ac3
         ad=1
         ae=ac3*ad
         af=ab-ae
         aft=af*tab21(2,1,law)/100d0
         if(aa-ab.gt.0d0) then 
            ag=min(aa-ab,(tab21(1,2,law)-tab21(1,1,law))*units)
            agt=ag*tab21(2,2,law)/100d0
         else
            agt=0
         endif
         if(aa-tab21(1,2,law)*units.gt.0d0) then
            ah=aa-tab21(1,2,law)*units
            aht=ah*tab21(2,3,law)/100d0
         else
            aht=0
         endif
         taxbc=max(0d0,aft+agt+aht)
         if(int(extnd(30)).eq.119) write(*,la19a)
      else
         exemp=0d0
         taxbc=.03*taxinc
      endif
      if(la_nonfiler(d,c,law)) taxbc=0d0

c Nonrefundable Credits
      agip=max(c(2)-.02,0d0)
      if(agip.le.25000d0) then
         chcrnoref=0d0
      elseif(agip.gt.25000d0.and.agip.le.35000d0) then 
         chcrnoref=.3*c(53)
      elseif(agip.gt.35000d0.and.agip.le.60000d0) then
         chcrnoref=.1*c(53)
      elseif(agip.gt.60000d0) then
         chcrnoref=min(.1d0*c(53),25d0)
      endif
      blindcr=(1-mrh)*d(10)*100d0

c Refundable Credits 

c Earned Income
      earncr=.05*c(59)

c Child Care
      if(mst.eq.2) then 
         earnmin=min(c(205),c(206))
      else
         earnmin=c(205) 
      endif
      if(law.eq.2021) then 
         expense=min(d(64),8000d0*min(2,numlt(13,d)))
         if(mst.eq.6) expense=0
         if(c(2).le.25000) then 
            x8=.5
         else
            x8=0
         endif
         chcref=.5*x8*min(expense,earnmin)
      else
         if(agip.le.25000d0) then 
            excess=max(0d0,agip-15000d0)
            frac=.35d0-.05d0*excess/10000d0
            if(numlt(13,d).gt.0) then
               expense=c(204)
               chcref=min(earnmin,.5d0*frac*expense)
            endif
         else
            chcref=0d0
         endif
      endif  
      chcr=chcref+chcrnoref

c State Tax after credits      
      crdnoref=min(taxbc,blindcr+chcrnoref)
      crdref=earncr+chcref
      credit=crdnoref+crdref
      statax=taxbc-credit
      if(extnd(30).eq.119) write(*,la19)
      return
      end
******************************************************************************
c ******************************************************************************
c   Tax years 1986-2023, includes changes in the Tax Reform Acts of             
c   1986 and 97. (updated 04/15/21)                                             
c   diff between fed21a.for & fed21b.for: < $150k AGI limit for the unemployment
c   compensation exclusion                                                      
c ******************************************************************************
c ******************************************************************************
c                                                                               
      subroutine law24(d,lawyr)                                              
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /alm/ almsp,almr1,almr2                                            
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
     6bppamt,c162,crdlst,pwpay,rwpay,pmcare,rmcare,xl46,xl47,amtr5,           
     7amtr15,amtr25,dicare,tax3,setax,chcrbc,zbrst,taxltg,disqy,addmtx,         
     8ptded,ssearn,c183,c184,rmear,cares,rcare,eicme,addamt,tfica,         
     9ptcr,pptcr,rptcr,secded,c195,hagi,chcrst,c198,c199,c200,
     1sttaxr,t08crd,ssexcl,child,earnath,earnatw,c207,saletax,     
     2seficap,seficas,
     2totgh,totgw,sen,c214,sttax,dinc,salt,cglong,senett,senets,
     3addsen,taxin1,eip1,eip2,eip3,busdis,businc,ssbast,ssbass,
     &comadd(26) 
c 09.07.2016 please do not change the name c150 in law87                        
      dimension d(255),eapct(2001:last),exclds(1990:last)                    
      dimension bbrack(3,2024:last),almsep(2024:last),amtsep(2024:last)         
      dimension almspf(2024:last)            
      dimension phctcm(2018:last),phctch(2018:last)                                      
      dimension hopelm(1998:last)           

c pass-through income deduction threshold                                       
      dimension phin(2024:last,2),phout(2018:2023,2)
      dimension cphas(7)
c Premium Tax Credit -- form 8962 for yours 2014+
      dimension fpov(2014:last,2),apov(2014:last,2),hpov(2014:last,2)
      double precision  iramaxa(2024:last)
      dimension buslima(2021:last)
      data buslima/262000,270000,289000,305000,313000,313000/
      data iramaxa/6500d0,7000d0,7500d0/                                                             

      double precision iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg           
      double precision life,hope,newcr                                          
      integer dyr,sepret,amtage(1990:last)                                   
      logical in,agevars,depvars,isexe,ispuf,x12yn
      dimension topbrka(3,2024:last)
      dimension zbrmina(2024:last)
      data zbrmina/1300,1350,1350/                                                          

      data topbrka/518900,583750,551350,533400,600050,566700,
     6             545500,613700,579600/                                     
      namelist/qbinml/ptsst,ptfica,ptinc,ptstrt,ptexcs,perc,ptlim
     & ,ptded,taxinc
      namelist/nml2/ideps,chcmax,precrd,cphase,excess,xlin10,
     & ctcred,cssmax,ssmtax,chcr1,excess200K,chcr,earnch,earlim,
     & tenpct,xl5,xl8,refch
      namelist/ctc1/x1,x3,x4,chcmax,x5,x7,x8,x9,steps,x10,x11,x12,
     & x13,x14,chcred,chcr1,xb1,xb2,xb3,xb4,xb5,xb12,xb13,xb14,xb15,
     & xa4,xa5
c x16a,x16b,x17,x18a,x19,x20
c      namelist/ctc2/x21,x22,x23,x24,x25,x26,chcr1

c https://aspe.hhs.gov/topics/poverty-economic-mobility/poverty-guidelines/prior-hhs-poverty-guidelines-federal-register-references 
      data fpov/
     1  11490.d0,11670.d0,11770.d0,11880.d0,12060.d0,12140.d0,12490.d0,
     1  12880.d0,13590.d0,14580.d0,15060.d0,15426d0,15833d0,
     2  4020.d0,4060.d0,2*4160.d0,4180.d0,4320.d0,4420.d0,4540.d0,
     2  4720.d0,5140.d0,5380.d0,5510d0,5656d0/
c apov alaska, hpov hawaii
      data apov/
     1  14350.d0,14580.d0,14720.d0,14840.d0,15060.d0,15180.d0,15600.d0,
     1  6*15950.d0,
     2  5030.d0,5080.d0,2*5200.d0,5230.d0,5400.d0,5530.d0,6*5600.d0/
      data hpov/
     1  13230.d0,13420.d0,13550.d0,13670.d0,13860.d0,13960.d0,14380.d0,
     1  6*14860.d0,
     2  4620.d0,4670.d0,2*4780.d0,4810.d0,4970.d0,5080.d0,6*5150.d0/
      data eapct/3*.10d0,23*.150d0/                                             
      data phctch/9*200000.d0/                                                  
      data phctcm/9*400000.d0/                                                  
      data cphas /
     &75000.d0,110000.d0,55000.d0,75000.d0,110000.d0,55000.d0,75000.d0/
      data phin/
     4   191950.d0,197300d0,201800d0,                                                                
     4   383900.d0,394600d0,402200d0/                   

c https://www.irs.gov/pub/irs-drop/rp-25-32.pdf
c excess taxable income abovewhich the 28 percent tax rate applies is:          
      data almspf/
     4   232600.d0,239100d0,244500d0/              
                                  
c https://crsreports.congress.gov/product/pdf/RL/RL34498
c dependent standard deduction

      data bbrack /
     4 1950.,1550.,1950., 2000.,1600.,2000., 2050.,1650.,2050./                           

c Lifetime Learning Credit Form 8863
      data hopelm/8*1000.d0,2*1100.d0,1200.d0,2*2500.d0,16*2000.d0/             
      data exclds /6*1000.d0,2*1300.d0,5000.d0,5100.d0,5200.d0,5350.d0,         
     &       5500.d0,5600.d0,  5750.d0,5850.d0,6050.d0,6250.d0,6400.d0,         
     &     2*6700.d0,6800.d0,  6950.d0,7150.d0,7250.d0,7400.d0,7400.d0,         
     &       7500.d0,7600.d0,  7700.d0,7800.d0,7900.d0,5*8200.d0/                       
c https://www.irs.gov/pub/irs-pdf/i6251.pdf line 4 instruction
      data almsep/                                                              
     &        66650.d0,    68500.d0,    70100.d0/                  
c https://www.irs.gov/pub/irs-pdf/i6251.pdf line 4 instruction
c 2025: Form 6251 (2025) instructions line 4, $900,350
      data amtsep/                                                              
     4       875950.d0,   900350.d0,   920900.d0 /                               

      data amtage /16*14,2*18,10*24,9*0/                                        
c Public Law 116-94, Div O, section 501, suspended the special exemption limit  
c that would have applied in 2019 (and retroactively in 2018) to certain children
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
      exema  = exem(lawyr)                                                    
      zbr=zbrack(nfile,lawyr)/sepret
      hplm = hopelm(lawyr)                                  
      exds = exclds(lawyr)                                  
      almspr = almsep(lawyr)                                
      amtsp = amtsep(lawyr)                                 
      exemps=d(7)+d(8)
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
      fullcg = gshort+glong+d(18) 
      capgn = fullcg                                                            
      capgn = max(capgn,-3000.0d0/sepret)                                       
      ltg = 0.                                                                  
      if(fullcg.gt.0.) then                                   
         if(glong+d(18).gt.0..and.gshort.ge.0.) ltg = glong+d(18)         
         if(glong+d(18).gt.0..and.gshort.lt.0.) ltg = fullcg                 
      endif          
                                                           
c Qualified Dividends                                                                           
      if(d(176)+d(177).gt.0) then                                         
        divall = d(12)                                                       
        divq = d(12) - d(177)                                             
        divo = d(177)                                                        
      else                                                                      
        divall = d(12)                                                       
        divq = .67*d(12)                                                     
        divo = .33*d(12)                                                     
      endif                                                                     
      if(ltg.ge.0.0d0) then                                                   
         ltg = ltg + divq                                                      
      else                                                                    
         ltg = divq                                                            
      endif                                                                   

c  Schedule E is given without rent income or loss here    
c scorp losses are passive no material participaton
                          
      scorp=alosslim(d(79)+d(213),313000*d(7)*xndxa(lawyr)/xndxa(2025))
      scorp=d(213)
c otherprop d(79) is Schedule 1 line 5 income (Schedule E), as in
c law87
      schede = d(74)+d(75)+d(76)+d(77)+d(78)+d(79)+scorp
      rent = d(73)                                                           
      if(rent.ge.0) schede = schede+rent                                        
c extnd(86) : use d(142) instead of schede                                   
      if(extnd(86).gt.0.0d0) then                                               
         schede = d(142)                                                     
         rent = 0.                                                              
      endif
                                                                     
      untax = d(82)                                                          

c Form 461 Limitation on business losses
      d17 = d(17)+d(211)+d(214)+d(212)+d(215)
c Form 461 lines 2-14. Net the dependent's full Schedule C
c with Schedule E before applying the single-return limit.
      businc=d(17)+d(21)+schede
      if(d(105).gt.0) businc=d17+schede
c IRC 461(l)(3)(A)(ii)(II) doubles the threshold on joint returns.
      buslim=buslima(lawyr)*max(1d0,d(7))
      if(businc.lt.-buslim) then 
         buslos=-businc
         busallow=min(buslim,buslos)
         busdis=max(0d0,buslos-buslim)
      else
         busallow=businc
         busdis=0
      endif
c 1411(c)(1)(B) counts only deductions allowed by chapter 1, so the
c part of the 461(l) excess business loss (Form 461 line 16) that
c falls on the Schedule E losses in net investment income is not a
c Form 8960 deduction. Reg. 1.1411-4(g)(1) reasonable method: share
c the excess in proportion to the Schedule E losses (each item) over
c all business losses (each Schedule C and Schedule E item), as law87
      eblnii=0
      if(busdis.gt.0.and.extnd(86).eq.0) then
         eblinv=max(0d0,-d(79))+max(0d0,-d(213))
         eblbus=max(0d0,-d(74))+max(0d0,-d(75))+max(0d0,-d(76))
     &         +max(0d0,-d(77))+max(0d0,-d(78))+eblinv
         if(d(105).gt.0) then
            eblbus=eblbus+max(0d0,-(d(17)-d(216)+d(211)))
     &             +max(0d0,-(d(216)+d(214)))
     &             +max(0d0,-d(212))+max(0d0,-d(215))
         else
            eblbus=eblbus+max(0d0,-(d(17)-d(216)))
     &             +max(0d0,-d(216))+max(0d0,-d(21))
         endif
         if(eblbus.gt.0) eblnii=busdis*eblinv/eblbus
      endif
      ti = capgn+d(11)+divall+d(14)+d(20)+                             
     & d(22)+d(23)+d(72)+schede+d17+                       
     & d(21)+d(24)+d(19)+d(224)+untax+busdis

c  Keoughs & ira                                                                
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
      iramax = iramaxa(lawyr)                  
c for joint returns                                                             
      if(mstat.eq.2) then   
          iramax = d(7)*iramax                                               
      endif                                                                     
      ira = min(iramax,d(29))                                                

c Other adjustments
      exagi = max(0.0d0,ti-15000.)                                              
      dislim = 5200.-exagi                                                      
      if (dislim.lt.0.) dislim = 0.                                             
      disab = min(d(25),dislim)                                              
      pdisab =0.                                                                
      if(disab.lt.d(25).and.dislim.gt.0) pdisab=1.                           
      amov = d(26)                                         

c Earned income                                                                 
c Form 1040 dependent worksheet. Nonbusiness prizes (Schedule 1
c line 8i) belong in AGI, not earnings. States also use c(37).
      if(d(105).gt.0.and.lawyr.le.2025) then
         earny=max(0d0,d(11)+d17-.5d0*setax)
      else
         earny=max(0d0,d(11)+d17+d(21)-.5d0*setax)
      endif
      earned = earny

c Total adjustments
      adjust = disab+keogh+d(30)+d(62)+d(124)+amov+d(27)
      adjust = adjust+.5*setax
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
      phaira=filing(mstat,71000.,118000.,71000.,71000.)*xndx/xndxa(2016)        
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
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         xlin9 = max(0.0d0,ymod-ssexcl)
         xlin11 = max(0.0d0,xlin9 -                                         
     &       filing(mstat,9000.,12000.,9000.,0.))
         xlin13 = .5 *                                                      
     &        min(xlin9,filing(mstat,9000.,12000.,9000.,0.))
         xlin14 = min(xlin13, .5*ssa)
         ssagi = min(.85*ssa, xlin14 + .85*xlin11)
         agi = agi + ssagi            
         ti = ti + ssagi                                                        
         if(ssagi.gt.0.and..85*ssa.gt.xlin14 + .85*xlin11) pssa = 1           
         if(ssa.gt.ymod-ssexcl.and.ymod.gt.ssexcl) pssa=1                     
      endif        
      pssa1=0.                                                                  
      pssa2=0.                        
      if(pssa.eq.1.) then                                      
       if(xlin9.gt.filing(mstat,9000.,12000.,9000.,0.))then                     
          pssa1=1                                                               
       else if(xlin9.lt.filing(mstat,9000.,12000.,9000.,0.).and.                
     &   xlin13.lt..5*ssa) then                                                 
          pssa2=1.                                                              
        endif                                                                   
      endif                                                                     
      dagidw = 1. + pssa1*.85 + pssa2*.5 + pdisab                               
     &+ prent*abs(max(d(73),-25000.0d0/sepret))/(50000.0d0/sepret)           
      agix = max(0.0d0,agi)               
c Schedule 1-A, Part V, line 32 ($75,000 or $150,000 joint).
      if(lawyr.ge.2025) then
          excess=twn(agix-75000d0*max(1d0,d(7)),0d0,100000d0)
          po=excess*6000d0/100000d0
          addsen=(6000-po)*d(9)
          if(sepret.eq.2.and.d(8).gt.0) addsen=0
      else
          addsen=0 
      endif

c Itemized Deductions                                                           
c Charitable contributions                                                      
      pchar=0.                                                                  
      pchar1=0.                                                                 
      pchar2=0.                                                                 
      cash = d(58)                                                           
      asset = d(59)+d(60)                                                 
      alim50 = .5*agix                                                          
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
      misc = 0d0                                       
      pmisc=0                                                                   

c Medical Deduction                                                             
      edical = d(47)+d(48)+d(49)                                       
      edical = max(0.0d0,edical-.1*agix)                                     

c Casuaty or Theft Losses                                                       
      casu = max(0.0d0,d(61)-100.)                                           
      casu = max(0.0d0,casu-.1*agix)                                            

c Interest deduction                                                            
      persin = 0.                                                            

      busint = max(0.0d0,d(57)-persin)                                       
      xid = max(0.0d0,divall+d(14)+capgn)                                    
      dedint = min(xid,busint)                                                  
      sttaxr=0.d0                                                           
      xmov = 0                                               
      sttax=d(51)+d(50)+d(54)                                       
c 2018+ state and local taxes and Real estate property taxes                    
c and Personal property taxes are now capped at $10K on Sch A                   
      if(extnd(30).eq.0) then 
         d52=saletx(d,lawyr)
      else
         d52=0
      endif
      sttax=d(51)+max(d52,d(50))+d(54)
      salt=sttax 
c Schedule A line 5e worksheet lines 5-10: the threshold is $500,000
c ($250,000 if married filing separately), 164(b)(7)(B)(i)
      if(lawyr.ge.2025) then 
         excess=twn(agix-500000d0/sepret,0d0,100000d0)
         po=excess*30000d0/100000d0
         stxlim=(saltlimf(lawyr)-po)/sepret
      else
         stxlim= saltlimf(lawyr)/sepret
      endif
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
      deduc1 = sttax + d(56)+char+busint+persin+d(66)
      dedint = d(56)+busint+persin                                           
      deduc2 = casu+edical+d(53)
c deducp - total amount of item. deductions before phaseout.                    
c Needed for state tax calculator                                               
      deducp = deduc1+deduc2
c Deductions phase-out indicator                                                
      pded = 0.                                                                 
      dedphs = 0.                                                               
      dlim1 = 0.                                                                
      dlim2 = 0.   
      deduc = max(0.0d0,deduc1+deduc2)
      c141 = zbrack(1,lawyr)                                                   
c IRC 63(c)(5) limits only the basic standard deduction.
c Age and blindness amounts under 63(f) are additional.
      if(d(105).gt.0) then
         zbr=min(zbr,max(zbrmina(lawyr),earned+450d0))
      endif
      zbr=zbr+bbrack(nfile,lawyr)*blind
      zbrst=zbr
 
      excess=deduc-zbr
      if(int(d(4)).eq.-1) then
         taxin1=agi-deduc
         cded=1
      elseif(int(d(4)).eq.-2) then
         taxin1=agi-zbr
         cded=0
      else
         if(excess.gt.0) then 
            taxin1=agi-deduc
            cded=1
         else
            taxin1=agi-zbr
            cded=0
         endif
      endif
      ptded = 0.d0       
                                                      
c Pass-Through Deduction (QBI)
        ptbus=d(211)+d(214)+d(213)+d(17)
c 199A(d)(3) applies the same percentage to SSTB profits and losses.
        ptsst  =d(212)+d(215)
        ptstrt =phin(lawyr,max(1,int(d(7))))
        if(sepret.eq.2.and.lawyr.eq.2019) ptstrt=160725.d0
        ptexcs =max(0d0,taxin1-ptstrt)
c phase-in range is $50,000 ($100,000 joint), 199A(b)(3)(B) and
c (d)(3); Form 8995-A Part III. $75,000 ($150,000 joint) for
c 2026+, P.L. 119-21 sec. 70105(a)
        ptrng  =50000.d0*max(1,int(d(7)))
        if(lawyr.ge.2026) ptrng=75000.d0*max(1,int(d(7)))
        perc   =min(1.d0,max(0.d0,ptexcs/ptrng))
        ptcapgn=max(0d0,min(glong,glong+gshort))
        ptlim  =max(0.d0,.2d0*(taxin1-addsen-(ptcapgn+d(12))))
c        ptded  =.2d0*((ptsst)*(1.d0-perc)+ptbus-sen/2)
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
         
c Taxinc
        taxinc=max(0d0,taxin1-ptded-addsen)
c Zero intermediate itemizations if taking standard deduction                                        
      if(cded.eq.0) then                   
         deduc= 0.                                                              
         edical = 0.                                                            
      endif                                

c                                                                               
c Regular tax
c                                                                               
       call tax01                                                             
     &   (lawyr,taxinc,sepret,nfile,regrat,tax11,d,brac15,                   
     &   regtax,taxng,taxltg,ltg,sch10,sch20,sch25,addtax,cglong)                  
                                                                               
      taxbc = max(0.0d0,tax11)+d(46)                                        
      if(taxin1.lt.0) regrat=0.                                                 
      rgrate = regrat*100                                                       
c rexem- additional rate because of exemptions phaseout                         
      rexem= 0.                                                                 
      if(pexem.eq.1.) rexem =                                                   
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

c rcasu -additional rate because of casualty and theft losses                   
      rcasu = 0.                                                                
      pcasu = 0.                                                                
      if(d(61)-100.gt..1*agix.and.cded.gt.0) pcasu = 1                       
      if(pcasu.eq.1)  rcasu = .1*rgrate*dagidw                                  
c rdical -additional rate because of medical expenses amount                    
      rdical = 0.                                                               
      pdical = 0.                                                               
      if(d(47)+d(48)+d(49).gt.0.075*agix.and.cded.gt.0) then           
        pdical = 1                                                              
        rdical = .075*rgrate*dagidw                                             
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
     &ddeddw=(pdical*.075+.1*pcasu+.02*pmisc-.5*pchar1-.3*pchar2+               
     &.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw                                  
c                                                                               
c Alternative Minimum Tax                                                       
c TRA2001 provides for an additional $2000 in pers against the AMT              
c which we add to excl                                                          
c https://www.irs.gov/newsroom/irs-provides-tax-inflation-adjustments-for-tax-year-2024
c                                                                               
c  no regular tax, only amt                                                     
      almtax = 0.                                                               
c Form 6251 Exemption Worksheet lines 1 and 3 (exemption and the
c start of its phase-out); Rev. Proc. 2023-34 and 2024-40 sec. 3.11.
c Years after 2025 are indexed from 2025.
      if(lawyr.eq.2024) then
         excl = filing(mstat,85700.,133300.,85700.,66650.)
         phase = filing(mstat,609350.,1218700.,609350.,609350.)
      else
         excl = filing(mstat,88100.,137000.,88100.,68500.)
     &    *xndx/xndxa(2025)
         phase = filing(mstat,626350.,1252700.,626350.,626350.)
     &    *xndx/xndxa(2025)
      endif
c 2018+ for itemizers, only state and local taxes and foreign income taxes      
c need to be adjusted                                                           
      xitamt = deducp - sttax                                              
      if(cded.gt.0) then                                                        
          addprf = sttax - d(22)+d(81)                                  
          alminy = max(0.0d0,agi - deducp  + d(116) + addprf)           
          if(d(4).eq.-1.d0.and.deducp.eq.0.d0)                               
     &        alminy = max(0.0d0,agi-d(153)+d(116)+ addprf)                   
          if(almst.eq.1.0d0) alminy = alminy - d(50)                           
      else                                                                      
          if(d(4).eq.3.0d0.or.d(4).eq.-1.0d0) then                         
             addprf = d(81)                                                     
             alminy = max(0.0d0,agi - d(153) + d(116) + addprf)              
          else                                                                   
             if(almzbr.eq.1) then                                                  
                addprf = - d(22)+d(81)                                        
             else                                                                  
                addprf = zbr - d(22)+d(81)                                    
             endif                                                                 
             alminy = max(0.0d0,agi + d(116)+ addprf)                           
             if(d(4).eq.1.and.taxinc.eq.0.and.xitamt.gt.0) then                    
                almagi=agi-xitamt-d(22)+d(81)+d(116)
                alminy=max(0.0d0,almagi)
             endif 
          endif                                                                  
      endif                                                                     

c "d start here for update
c Separate return: additional income 1990 +                                     
      if(sepret.eq.2) then
         alminy = alminy + min(almspr,.25*max(0.0d0,alminy-amtsp))    
      endif
      if(almnpx.eq.1.0d0) alminy=max(0.0d0,alminy)                         
      if(extnd(68).ne.0) alminy = max(0.0d0,alminy + extnd(68))                 
c QBI deduction starts in 2018                                                  
      alminy=max(0.0d0,alminy-ptded)                         
      pref = max(0.0d0,addprf-zbr)                                              
c Exclusion Phase-out                                                           
      phaout = .25*max(0.0d0,alminy-phase)                                      
      exclnt = max(0.0d0,excl-phaout)                                           
      nagep = amtage(lawyr)                                                 
c 59(j) limit for a child: 55(d)(4)(A)(iii) says 59(j) does not
c apply after 2017 (amtage 0); Form 6251 Exemption Worksheet line 5
      if(d(105).gt.0.0d0.and.nagep.gt.0) then
          exclnt = max(0.0d0,min(exclnt,exds+earned))                          
      endif                                                                   
      alminc = max(0.0d0,alminy-exclnt)                                         
      almsp = almspf(lawyr)                                                  
      cglong =                                                               
     &   max(0.0d0,ltg-d(138)-d(115)-max(0.0d0,d(117)))                
      if(alminc-cglong.gt.almsp/sepret) then                                 
          almrat = almr2*amtmul                                             
          almbak = (almr2-almr1)*almsp*amtmul/sepret                        
      else                                                                   
          almrat = almr1*amtmul                             
          almbak = 0.                                                         
      endif                                                                  
      almrat = almrat*(1+extnd(77)/100)                                         
c                                                                               
c  Starting in 1997, tax capital gains for purposes of the minimum tax          
c  at no more than 20%.  We ignore the 10% rate due to complexity and           
c  low probability that anyone will benefit from this rate                      
c                                                                               
      if(ltg.gt.1) then                                                       
         xl37 = max(0.0d0,d(176)-d(138))+ ltg - d(176) -               
     &       min(d(115)+d(117),ltg - d(176))                        
         xl38 = d(115)                                                       
         xl39 = min(xl37+xl38,                                                  
     &         max(0.0d0,d(176)-d(138))+ ltg - d(176))                       
         xl40 = min(alminc,xl39)                                                
         xl41 = alminc - xl40                                                   
         amtnon = xl41                                                          
         if(amtnon.le.almsp/sepret) then                                        
            tamt1 = almr1*amtnon                                                 
         else                                                                   
            tamt1 = almr2*amtnon - almbak                                        
         endif                                                                  
c rates on capital gains in amt taxable income                                  
         cgrat1 = .0d0                                                     
c the Tax Increase Prevention and Reconciliation Act of 2005                    
         cgrate = .15*amtmul                                                  
         xl43 = brac15                                                          
c line14 from sch D worksheet                                                   
         if(d(138).gt.1.0d0) then                                           
            xl2d = d(176)                                                    
            xl3d = d(138)                                                    
            xl4d = 0                                                            
            xl5d = max(0.0d0,xl3d - xl4d)                                       
            xl6d = max(0.0d0,xl2d - xl5d)                                       
            xl7d = min(d(70),d(70)+d(68))+d(18)                     
            xl8d = min(xl3d,xl4d)                                               
            xl9d = max(0.0d0,xl7d-xl8d)                                         
            xl10d = xl6d + xl9d                                                 
         else                                                                  
            xl6d = d(176)                                                    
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
         amtr5 = cgrat1*xl47                                                    
         amtr15 = cgrate*(xl46 - min(xl45,xl46))                                
         amtr25=.25*(alminc-amtnon-xl47-(xl46-min(xl45,xl46)))              
         if(taxinc.le.0.0d0) amtr25 = 0.                                        
         tamt2 = amtr5 + amtr15 + amtr25   
         if(sepret.eq.2.and.d(8).gt.0) then
c Form 6251 Part III, same separate 15% limits as tax01.
            if(lawyr.eq.2024) topbrk=291850d0
            if(lawyr.eq.2025) topbrk=300000d0
         elseif(mstat.eq.4) then
            topbrk=topbrka(3,lawyr)
         elseif(mstat.eq.2) then 
            topbrk=topbrka(2,lawyr)
         else
            topbrk=topbrka(1,lawyr)
         endif
c amt income calculation (form 6251)                                            
         schd7 = max(0.0d0, taxinc - ltg)                                      
         almcg = min(alminc,ltg)                                               
         part15 = max(0.d0,brac15 - schd7)                                     
         alm0 = min(almcg,part15)                                              
         alm15 = min(almcg - alm0,max(0.d0,topbrk-schd7-part15))           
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
      amtftc = d(163)                                                     
      almtax = max(0.0d0,tamt - amtftc - max(taxbc-d(34),0.0d0))             
      if(extnd(50).gt.0) almtax = 0.                                            
      almpay = 0.                                                               
      if (almtax.gt.0.) almpay = 1.                                             
      taxbca = taxbc + almtax                                  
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
      ncccr = min(2,numlt(13,d))
c Section 21(e)(2) requires a joint return for married filers.
      if(sepret.eq.2) ncccr=0
      child = min(d(64),3000.0d0*ncccr)                                    
      if(mstat.ne.2) then                                                       
         child = max(0.0d0,min(child,earny))    
      else                                                                      
         earnh=d(85)+senett
         earnw=d(86)+senets
c Form 2441 lines 4-5 count each spouse's own self-employment loss.
c d(17) is psemp + ssemp and d(216) is ssemp.
         seh=d(17)-d(216)+d(211)+d(212)
         sew=d(216)+d(214)+d(215)
         if(seh.lt.0d0) earnh=d(85)+seh
         if(sew.lt.0d0) earnw=d(86)+sew
         child = max(0.0d0,min(child,earnh,earnw))                              
      endif
      chcrsub=ceiling(max(0d0,agi-15000d0)/2000d0)
      chr = .01*max(20.0d0,35d0-chcrsub) 
      if(int(extnd(88)).eq.1) chr=real(int((chr+.0001)*100))/100d0 
      chcr = chr*child
      chcrst = chcr

c Indicator for Child Care Credit Phaseout!                                     
      pchild = 0.                                                               
      rchild=0.                                                                 
      if(chr.gt..2.and.chr.lt..3.and.chcr.gt.0d0) pchild = 1.                            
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

c Elder credit                                                                  
      elder = 0.                                                                
      pold=0.                                                                   
      rold=0.                                                                   
      if(d(9).gt.0) then                                                     
       exagi = max(0.0d0,agi-10000/sepret)                                      
       eldlim = 7500/sepret                                                     
       if(d(9).eq.1.0d0.and.sepret.ne.2) then                                
         exagi = max(0.0d0,agi-7500)                                            
         eldlim = 5000.                                                         
       endif                                                                    
       a13=d(91)-ssagi
       elder = .15*max(0.0d0,eldlim-(.5*exagi+a13))                  
      endif                                                                     

c    EARNED INCOME TAX CREDIT  
      call eiccr(d,lawyr,agi,earny,earncr,rtbs)
      eicme=earncr
      call eicage(lawyr,d,eicf)
      earncr=earncr*eicf
c An age-ineligible filer gets no credit, so no phase-in or phase-out
c rate either, as for eiccr's other tests (peic and reic share
c storage with c(117) and c(118)). eicme keeps the pre-age credit
c for the states that waive the age test.
      if(eicf.eq.0d0) then
         peic=0d0
         reic=0d0
      endif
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
      xlin10 = max(0.0d0,taxbca-chcr-elder)                              
      ideps=nfedctc(d)
      chcmax=chmax(lawyr)                                                  

c Form 8812
      x1=agi
      x3=x1
      x4=ideps
      x7=500*(d(8)-x4)
c IRC 152(b)(1) and 24. A dependent cannot claim either credit.
      if(d(105).gt.0) then
         x4=0
         x7=0
      endif
      x5=x4*chcmax
      precrd=x5
      x8=x5+x7
      x9=200000d0*max(1d0,d(7))
      cphase=x9
      steps=max(0d0,ceil((x3-x9-.001)/1000))
      x10=steps*1000
      x11=.05*x10
      xb1=0
      xb2=0
      xb3=0
      xb4=0
      xb5=0
      xb12=0
      xb13=0
      xb14=0
      xb15=0
         x12=max(0d0,x8-x11)
         x12yn=.true.
c Credit limit worksheet
c Credit Limit Worksheet A: line 1 is Form 1040 line 18 (tax + AMT),
c line 2 adds Schedule 3 line 2 (child care) and 6d (elderly);
c line 3 = line 1 - line 2 (xlin10)
         xa3=xlin10
         xb1=x12
         xb2=x4*1700
         xb3=earny
         if(xb3.gt.2500) then 
            xb4=max(0d0,xb3-2500)
            xb5=.15*xb4
         else
            xb4=0
            xb5=0
            x12yn=.false.
         endif
         xb12=xb5
         xb13=min(xb2,xb12)
         xb14=max(0d0,xb1-xb13)
         xb15=0
c back to 8812 worksheet a
         xa4=xb15
         xa5=xa3-xa4
c back to 8812
         x13=xa5
         x14=min(x12,x13)
         chcred=x14
c         write(*,ctc1)
c         write(*,ctc2)

c Education Credit                                                              
      xlim = 10000.                                                        
      life = .2*min(d(144),xlim)                                        
      hope = d(143)                                                     
      if(sepret.eq.2) then                                                 
c You cannot claim edcred if filing status is married filing separately         
         hope = 0.                                                         
         life = 0.                                                         
      endif                                                                
      hoperf = 0.                                                          
      if(d(158).gt.0.0d0) hoperf = .4*hope            
      hope = hope - hoperf                                                 
      edcred = hope + life                                                 
      if(life.eq.0.0d0) hope = edcred                                      
      if(hope.eq.0.0d0) life = edcred                                      
      phase1 = 80000*d(7)                  
      phase2 = 90000*d(7)                     
      pedu = 0.                                                              
      redu = 0.                                                              
c ARRA 2009+ phaseouts only for American Opportunity Credit(refundable)         
c reflects lines from 2009 form 8863                                            
      hoptot = hope + hoperf                                               
      phaseh = 90000.                                                     
      delta =10000d0*max(1d0,d(7)) 
      if(mstat.eq.2) phaseh = 180000.                                              delta = 10000*d(7)                                                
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
         if(agi.gt.phash1.and.agi.lt.phaseh.and.hope.gt.0) then           
            pedu = 1.                                                       
            redu = 100*hope/delta                                           
         endif                                                             
         if(d(158).gt.0.0d0) hoperf = .4*hope                           
         hope = hope - hoperf                                              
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
            if(agi.gt.phase1.and.agi.lt.phase2.and.life.gt.0) then           
               pedu = 1.                                                       
               redu = 100*life/delta                                           
            endif                                                             
         endif
         edcred = hope+life
      endif  
                                                   
c  Stacking Credits: old credits first, child and education credits last        
      oldcr = elder+d(35)+d(38)+d(40)+d(37)+chcr                      
      newcr = edcred+chcred+famcr                                         
      totcr = newcr+oldcr                                                    
      if(taxbca.ge.oldcr.and.taxbca.lt.totcr) then                          
c tax after old ref + child + life credits                                      
            taxtmp = max(0.0d0,taxbca-totcr)                                     
      endif                                                                  
c total non-refundable credits                                                  
      chcrbc = chcr                                                             
      avail = taxbc+almtax                                                             
      chcr = min(chcr,avail)  
      avail = max(0.0d0,avail - chcr - elder - d(34))                      
      chcr=max(0d0,chcr)
      edcred = min(avail,edcred)                                             
      avail = avail - edcred                                                 
      avail = max(0.0d0,avail - d(38) - d(35) - d(40))                 
      credit = oldcr + edcred + famcr
c        write(*,*)'d1',int(chcred)
      chcred = min(avail,chcred)  
c       write(*,*)'d2',int(chcred),int(avail)                                           
      avail = avail - chcred                                                 
      credit = credit + chcred                                               
      crdlst = max(0.0d0,credit - taxbc - almtax)                             

c Phase-out Indicator for SS Benefits                                           
      rssa=0.                                                                   
      if(pssa.eq.1) then                                                        
         if(peic.gt.0.d0) then                                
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
     &       rira = min(iramax,d(29))/range*(rgrate-reic)+reic                     
         endif                                                                  
      endif                                                                    
      if(extnd(58).gt.0) then                                                  
         pira = 0                                                               
         rira = 0.                                                              
      endif                                                                    
c                                                                               
      rrate = rssa+rira+rrent+rchild+rold+rdisab                                
     &        +rgrate+rdical+(rsave+rxmp)*100+rded+rexem                                
     &        -rchar+rcasu+rmisc+redu                                                   
      rate = rrate + reic + rcht                                                
c Phase-out indicator for Almtax                                                
      palm = 0.                                                                 
      ralm = 0.                                                                 
      if(almtax.gt.0.and.d(105).ne.1) then                                   
         coeff=1.                                                               
         if(exclnt.gt.0.and.phaout.gt.0) coeff=1.25                             
         if(alminc.lt.ltg) almrat = 0.                        
         ralm=coeff*almrat*100*dagidw                                           
         if(cded.gt.0) then                                                     
            ralm=coeff*100*almrat*
     &        (dagidw+ddeddw-.02*pmisc*dagidw-                   
     &        (.03*pded+.3*.8*pded1+.5*.8*pded2)*dagidw)                               
            if(pdical.eq.1) then                                                  
               if(.025*agix.lt.edical) then                                        
                  ralm=ralm+coeff*.025*dagidw*100*almrat                             
               else                                                                
                  ralm=ralm-coeff*.075*dagidw*100*almrat                             
               endif                                                               
            endif
         endif                                                                 
      endif                                                                  
      if(taxbca.lt.credit) ralm=ralm-                                        
     &   rgrate*(dagidw-.5*pchar1-.3*pchar2)-rded-rmisc-rexem                     
      if(ltg.gt.alminc+100.) then                          
         if(amtr25.gt.0) then                                                
            ralm = .25*coeff*100*dagidw                                      
         else if(amtr15.gt.0.and.amtr25.eq.0) then                           
            ralm = cgrate*coeff*100*dagidw                                   
         else if(amtr5.gt.0.and.amtr15.eq.0.and.amtr25.eq.0) then            
               ralm = cgrat1*coeff*100*dagidw                                   
         endif                                                               
      endif                                                                  
      if(tamt.eq.0) ralm= rcht + rchild + rold             
      if(pchar1.eq.1.and.rgrate.eq.0) ralm=ralm*(1-pchar1*.5)                
      ralm = ralm - rrate                                                    
      if(ralm.gt.0) palm = 1.                                                
      rate = ralm + reic + rcht + rrate                                      
c  Starting in 2001, the Child Tax Credit is refundable to the extent           
c  of 10 percent of earned income in excess of $10,000                          
      earnch = max(0.0d0,earned)                                                
      earlim = ealim(lawyr)                                                   
      tenpct = eapct(lawyr)*max(0.0d0,earnch - earlim)                        
c max for aditional child tax credit -- refch	
      refch = refcha(lawyr)                                                       
      xl5 = min(precrd - chcred,refch*ideps)

      xl8 = tenpct  
      if(ideps*refch.lt.refchm(lawyr)) then            
         chcr1 = min(xl5,xl8)         
      else                                                                  
         if(xl8.lt.xl5) then
            xl14 = max(xl8,max(0.0d0,tfica-earncr))                           
            chcr1 = min(xl5,xl14)
         else                                                                
            chcr1 = xl5     
         endif                                                               
      endif

c Additional Child Tax Credit
c      if(x12.le.taxbc) chcr1=0
      x16a=max(0d0,x12-x14)
      x16b=x4*1700
      x17=min(x16a,x16b)
      x18a=earny
      if(x4.gt.0) then 
         x19=max(0d0,x18a-2500)
      else
         x19=0
      endif
      x20=.15*x19
      if(x4.ge.3) then 
c Sch 8812 line 21: withheld social security and Medicare taxes;
c line 22: Schedule 1 line 15, the deductible part of SE tax
         x21=tfica-setax
         x22=.5d0*setax
         x23=x21+x22
c Sch 8812 line 24: Form 1040 line 27 (27a in 2025), the EIC
         x24=earncr
         x25=x23-x24
         x26=max(x20,x25)
         x27=min(x17,x26)
         chcr1=x27
      else
         chcr1=min(x17,x20)
      endif
      raddcr = 0.                                                             
      chcr1 = (1 - extnd(15))*chcr1
      if(chcr1.gt.0) then 
         if(chcr1.eq.precrd-chcred.and.chcred.gt.0) then                        
            raddcr = rgrate                                                       
            if(almtax.gt.0.and.ralm.gt.0) raddcr = ralm         
            if(chcred.eq.xlin10)  raddcr = raddcr + rchild                        
            if(pcht.eq.1.or.(precrd.lt.ideps*chcmax.and.agi.gt.cphase))           
     &         raddcr = raddcr + 5.                                                  
         else if(chcr1.lt.precrd-chcred) then                                   
            raddcr = - eapct(lawyr)*100                                           
         else if(chcr1.eq.tfica-earncr) then                                   
            raddcr = -7.65 - reic                                                 
         endif                                                                  
         paddcr = 1                                                             
         rate=rate+raddcr                                                       
      endif                                                                   
      credit = credit+d(34)                                                  
      ptcr = 0
      pptcr = 0
      rptcr = 0
      if(d(105).lt.1.d0) then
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
          rptcr = -.0218 + (.07784/fedpov)*hagi
        else if(perc.lt.133) then
          figure = .02d0
          rptcr = figure*100
        endif
        if(perc.lt.400.d0) then
           premium = d(222)
           hiphase = figure*hagi
           ptcr = d(222) - hiphase 
           pptcr = 1
        endif
      endif
      rate = rate + rptcr                                                                           
c Credit if no AMT                                                              
      crdnoa =credit                                                            
      if(taxbc.le.crdnoa) crdnoa = taxbc                                        
      taxnoa = taxbc-crdnoa-earncr-chcr1-hoperf-wpaycr-rfchcr-ptcr
      pmcare = 0                                                                
      rmcare = 0
      dicare=0                                                                
c 2013+ Additional Medicare tax on "unearned" Investment Income                 
      thres = 200000.d0                                                    
      if(mstat.eq.2.or.sepret.eq.2) thres = 250000.d0/sepret
      if(agi.gt.thres) then                                                
c when d213 is available, schede won't include d213.                            
c  So leave only 'schede' then(06.18.2019)                                      
c otherprop (rents, passive income) is net investment income, Form
c 8960 line 4a, as in law87
          dinc=max(0d0,d(14)+d(12)+capgn+d(213)+d(79)+eblnii)
c The NIIT allows state and local income taxes attributable to                  
c the investment income to be deducted                                          
          if(cded.gt.0) then 
             expnse = min(d(50),10000.d0/sepret)*min(1.d0,dinc/agi)                                            
             dinc = max(0.0d0,dinc - expnse)                                  
          endif 
          dicare = .038*max(0d0,min(dinc,agi-thres))                                 
          if(agi-thres.lt.dinc.and.dicare.gt.0) then                                        
             pmcare = 1.d0                                                 
             rmcare = 3.8d0                                                
          endif                                                             
      endif
      rate = rate + rmcare + rmear                                      
      taxnoa = taxnoa + dicare                                             
      taxaft = max(0.0d0,taxbc+almtax+dicare-credit)
      if(crdlst.gt.0.or.(precrd.gt.0.and.                    
     &   precrd+chcr+elder+edcred+d(34).ge.taxbca)) then                       
         credit = taxbca                                      
         if(dagidw.ne.0.and.reic.gt.0) reic = reic/dagidw                       
         rate = reic + raddcr + rdical                        
      endif                                                                     
c d(182)  - first time home buyer credit                                     
      tax = taxaft - earncr - chcr1 - hoperf - wpaycr - rfchcr                  
     &      - d(182)
      cares = 0.d0                                                              
      rcare = 0.d0                                                              
      eip1 = 0.d0                                                               
      eip2 = 0.d0                                                               
      eip3 = 0.d0                                                               
      if(d(105).lt.1.d0) then                              
         ncare = 1                                                               
         if(mstat.eq.2) ncare = 2                                                
         if(extnd(22).eq.0.) then                                                
            cares = eip1 + eip2 + eip3
            rcare = rcare*100
            rate = rate + rcare                                              
         endif                                                                   
      endif     
      if(int(extnd(22)).eq.0) tax = tax - cares
c  taxsoi is the SOI definition of Total Tax, it does not include the           
c  refundable portion of the EITC                                               
c  d46 is computed other taxes, a residual                                   
c (earncr-eitc) refundable part of Earned Income Credit                         
      eitc = earncr                                                             
      if (taxaft.le.eitc) eitc = taxaft                                         
      taxsoi = taxaft - eitc                                                    
      pretax = max(regtax,almtax,(tax+credit+eitc+chcr1))                       
      crdnon=credit                                                             
      taxnon=max(0.0d0,taxbc+almtax-crdnon) 
      if(int(extnd(30)).eq.101) write(*,nml2)
      return                                      
      end                                                                       
