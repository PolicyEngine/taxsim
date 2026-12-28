c IT-540 Schedule E, option 2 (1999 line 4J, 2021 line 4I).
c Truncate the percentage to two places in form mode only.
      double precision function exempt_share_la(d,c,law,subtr)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(law.ge.2003.and.law.le.2008) then
c The caller already removed the marker from both amounts.
         base=cleanfagi(d,c)
         exempt_share_la=min(1d0,subtr/base)
         if(int(extnd(88)).ne.1) return
         exempt=subtr
      else
         exempt_share_la=min(1d0,subtr/c(2))
         if(law.lt.1999.or.int(extnd(88)).ne.1) return
         base=cleanfagi(d,c)
         if(base.le.0d0) return
         exempt=subtr-max(0d0,(c(2)-base)-.001d0)
      endif
      tol=childtol(d,c,law,.false.,subtr)
      exempt_share_la=min(1d0,aint(1d4*(exempt+tol)/base)/1d4)
      end

c How much TAXSIM's $.001 dividend adds to the federal tax after
c credits. off is its share of AGI, with taxable Social Security.
c law87 leaves the $.001 out of both tax bases, but not the rest of
c off or its part in the AMT phase-outs. Schedule R is clean.
      double precision function dividtax(d,c,off)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/amtsepa/amtadd
      amill=agimill(int(d(101)))/stflate(d)
      dividtax=c(100)*(off-amill)
      if(c(70).gt.0d0) then
         up=off
         if(amtadd.gt.0d0.and.amtadd.lt.c(49)) up=1.25d0*up
         if(c(40).gt.0d0.and.c(69).gt.c(241)) up=1.25d0*up
         dividtax=min(c(70)+dividtax,c(99)*(up-amill))
      endif
      end

c Federal tax a claimed filer owes without the child care credit that
c TAXSIM still gives. Some of the tax it used goes to Schedule R.
      double precision function careoff_la(d,c,iyr)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      careoff_la=0d0
      if(d(105).le.0d0.or.iyr.lt.2005.or.d(8).le.0d0) return
c Apply the new tax limit to the clean tentative Schedule R.
      elder=min(c(54),max(0d0,c(52)+c(70)-d(34)))
      careoff_la=max(0d0,c(53)+c(240)-elder)
      end

      subroutine latax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)            
      parameter(last=2024)           
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,la_nonfiler,form,period,own
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255),tab77(2,3),eicr(2008:2022)                
      dimension tab80(2,3),stxmp(1977:2022,2),xmpd(1977:2022)                   
      dimension   tab83s(2,5),tab83m(2,5),tab03m(2,3),tab03s(2,3),               
     &tab03h(2,3),tab02h(2,3),
     &tab09m(2,3),tab09s(2,3),tab09h(2,3),
     &tab22s(2,3),tab22m(2,3),tab22h(2,4),tab22hp(3,3)
      integer txp,sep                                                           
      data eicr/11*.035d0,3*.05d0,.05d0/                                              
      data tab77/                                                               
     &          7500.0d0, 2.0d0,50000.0d0, 4.0d0,1.e20, 6.0d0/                  
      data tab80/                                                               
     &         10000.0d0, 2.0d0,50000.0d0, 4.0d0,1.e20, 6.0d0/                  
      data tab83s/                                                              
     &          5000.0d0, 2.0d0, 6000.0d0, 3.3d0, 45000.0d0, 4.0d0,             
     &         46000.0d0, 5.3d0,    1.e20, 6.0d0/                               
      data tab83m/                                                              
     &         10500.0d0, 2.0d0,11500.0d0, 3.3d0, 90500.0d0, 4.0d0,             
     &         91500.0d0, 5.3d0,    1.e20, 6.0d0/                               
      data tab03m/                                                              
     &         16000.0d0, 2.0d0,41000.0d0, 4.0d0,     1.e20, 6.0d0/             
c IT-540B: edges are 12500 and 25000 less 4500, or 9000 for heads.
      data tab03s/                                                              
     &          8000.0d0, 2.0d0,20500.0d0, 4.0d0,     1.e20, 6.0d0/
      data tab03h/                                                              
     &          3500.0d0, 2.0d0,16000.0d0, 4.0d0,     1.e20, 6.0d0/
      data tab02h/                                                              
     &          2000.0d0, 2.75d0,41000.0d0,4.0d0,     1.e20, 6.0d0/             
c      data tab09s/                                                              
c     &          7500.0d0, 2.0d0,45500.0d0, 4.0d0,     1.e20, 6.0d0/             
c      data tab09h/                                                              
c     &          3500.0d0, 2.0d0,41000.0d0, 4.0d0,     1.e20, 6.0d0/             
c      data tab09m/                                                              
c     &         16000.0d0, 2.0d0,91000.0d0, 4.0d0,     1.e20, 6.0d0/             
   
c tax-brackdts.org claims this is for 2002-2022     
c      data tab19s/12500.d0,2.d0,50000.d0,4.d0,1.e20,6.d0

c https://revenue.louisiana.gov/individualincometax
c note that we have to subtract exemption from these thresholds.
       data tab09s/ 8000.d0,2.00d0, 45500.d0,4.00d0,1.d20,6.00d0/
       data tab09m/16000.d0,2.00d0,91000.d0,4.00d0,1.d20,6.00d0/
       data tab09h/ 3500.d0,2.00d0, 41000.d0,4.00d0,1.d20,6.00d0/
       data tab22s/ 8000.d0,1.85d0, 45500.d0,3.50d0,1.d20,4.25d0/
       data tab22m/16000.d0,1.85d0, 91000.d0,3.50d0,1.d20,4.25d0/
       data tab22h/9000.d0,0.d0,12500.d0,1.85d0,914500.d0,3.50d0,
     & 1.d20,4.25d0/
       data tab22hp/8000.d0,1.85d0,0.d0,50000.d0,3.5d0,-206.25d0,
     &  1.d20,4.25d0,-581.25d0/                  

c Louisiana combines standard deduction and exemptions                          
      data stxmp/                                                               
     &             3*3500.0d0,3* 6000.0d0,39*4500.0d0,
     &             4500.d0,                          
     &             3*6000.0d0,3*12000.0d0,39*9000.0d0,
     &             9000.d0/                          
     
      data xmpd/                                                                
     &             3*400.0d0,42*1000.0d0,1000.d0/                                       
      rt=0.                                                                     
      period=in(law,2003,2008)
      form=int(extnd(88)).gt.0
      iyr=int(d(101))
      mst=int(d(2))                                                          
c IT-540 boxes 2 and 5 share the joint table and allowance.
      if(law.ge.2003.and.mst.eq.4) mst=mstsurv(mst)
c From 2005 a claimed filer has no dependents (IRC 152(b)(1)).
      own=d(105).le.0d0.or.iyr.lt.2005.or.d(8).le.0d0
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
c Outside 2003-08, subtr already removes taxable benefits.
      agi=c(2)-agimill(iyr)/stflate(d)
c Annual retirement income exemption for taxpayers 65 and over.                 
      penexc = 0.                                                               
      if(law.ge.1981)penexc = twn(d(20)+d(72),0.0d0,6000.*d(9))        
c Taxable social security benefits                                              
      ssi = 0                                                                   
      if(law.ge.1985) ssi = c(79)                                          
c Option 49 restores the omitted pension after federal tax.
c With option 79, 2009+, a claimed filer's dependents keep both
c older faults: repairing one alone moves the tax further off.
      if(law.ge.2003.and.(own.or.law.le.2008.or.law.eq.iyr)) then
         if(int(extnd(49)).eq.20) penexc=twn(d(72),0d0,6000*d(9))
         if(int(extnd(49)).eq.72) penexc=twn(d(20),0d0,6000*d(9))
      endif
      if(period) then
         agi=cleanfagi(d,c)
         if(ssi.gt.0d0)
     &      ssi=ssi-max(0d0,c(2)-agi-agimill(iyr)/stflate(d))
      endif
      subtr = ssi + penexc                                                      
c IT-540 Schedule E uses the federal deduction before refundable
c credits. In 2020 this is Form 1040 line 22 plus NIIT: AMT is
c included before subtracting nonrefundable credits.
      if(law.le.1979) then
         fedtax = max(0d0,c(28))
      else
         fedtax = max(0d0,c(52)+c(70)-c(58))+c(173)
      endif
c To 2008 a claimed filer's dependents bring no care credit, and
c no allowance below. The federal return still gives them the credit.
      elder=c(240)
      if(period.and..not.own) then
         off=careoff_la(d,c,iyr)
         elder=max(0d0,c(240)+c(53)-off)
c In 2021 the credit is refundable and was never taken off.
         if(iyr.ne.2021) fedtax=fedtax+off
      endif
      if(period) fedtax=max(0d0,fedtax-dividtax(d,c,c(2)-agi))
c Through 2000 the regular federal tax still includes tax on
c the marker. Remove it before deducting tax net of credits.
      if(in(iyr,1987,2000)) fedtax=max(0d0,
     &   fedtax-c(100)*agimill(iyr)/stflate(d))
      ftadd=0.d0
      if(agi.gt.0d0.and.fedtax.gt.0d0.and.subtr.gt.0d0)then
         if(subtr.le.50000.d0) then                                             
           ftadd1 = .25*max(0.d0,subtr-15000.d0)                                
         else                                                                   
           ftadd1 = 8750.d0 + .4*(subtr - 50000.d0)                             
         endif                                                                  
         perc = exempt_share_la(d,c,law,subtr)
         ftadd2 = fedtax*perc                                                   
         ftadd = min(ftadd1,ftadd2)                                             
      endif                                                                     
c (subtr-ftadd) <-- exempt income                                               
      agi = agi - (subtr - ftadd)                                               
      deduc = 0.                                                                
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) c(26)=0.                              
c Excess federal Itemized deductions                                            
      if(c(26).gt.0.and.law.ge.1980) then                                  
        if(mst.eq.1) then                                                       
          nfile = 1                                                             
        else if(mst.eq.4.or.mst.eq.7) then                                      
          nfile = 3                                                             
        else                                                                    
          nfile = 2                                                             
        endif                                                                   
c Option 79 shifts only the Louisiana deduction percentage. From
c 2009 claimed filers with dependents keep the state year.
        if(in(law,2007,2008).or.(law.ge.2009.and.own)) then
           fedbas=c(3)
           if(iyr.ge.1987) fedbas=zbrack(nfile,iyr)/sep
        else if(law.ge.1987) then
           fedbas = zbrack(nfile,law)/sep                                       
        else                                                                    
           fedbas = c(3)                                                   
        endif                                                                   
        if(in(law,1980,1999)) then                   
              deduc = max(0.0d0,c(24)-fedbas)                              
        else if(law.ge.2000.and.law.le.2001) then                               
              deduc = .5*max(0.0d0,c(24)-fedbas)                           
        else if(law.eq.2002) then                                               
              deduc = .57*max(0.0d0,c(24)-fedbas)                          
        else if(law.eq.2007) then                                               
              deduc = .575*max(0.0d0,c(24) - fedbas)                       
        else if(law.eq.2008) then                                               
c IT-540 lines 8A-D, R.S. 47:293(2). The threshold is the
c basic amount for the filing status.
              deduc = .65d0*max(0.0d0,c(24)-fedbas)
        else if(in(law,2009,2021)) then
              deduc = max(0.0d0,c(24)-fedbas)                              
        else if(law.ge.2022) then
              deduc = max(0.d0,c(20)-fedbas)
        endif                                                                   
      endif   
      taxinc = max(0.0d0,agi - deduc - fedtax)
c Round the income once, and use the IT-540B worksheet.
      if(period.and.form) taxinc=wdollar(taxinc,d)
c Exemptions                                                                    
c      txp = d(7)                                                            
c      if(mst.eq.4.or.mst.eq.7) txp = d(7)+1                                 
      txp = 1                                                                   
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7) txp = 2
      if(d(2).eq.4.and.mst.eq.5) txp=2
      taxinc = max(0.0d0,taxinc - stxmp(law,txp))                               
      exemp = stxmp(law,txp)                                                    
c tax calculation                                                               
      if(law.ge.1977.and.law.le.1979) then                                      
           call look(tab77,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)              
      else if(law.ge.1980.and.law.le.1982) then                                 
           call look(tab80,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)              
      else    
         if(mst.eq.1.or.sep.eq.2) then                                          
          if(law.le.2002)                                                       
     &  call look(tab83s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
          if(law.ge.2003.and.law.le.2008)                                       
     &  call look(tab03s,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)
          if(law.ge.2009.and.law.le.2021)                                                       
     &  call look(tab09s,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)
          if(law.ge.2022)
     &  call look(tab22s,taxinc,3,n,statax,1.0d0,0.d0,rt,d)                
         else if(mst.eq.2.or.mst.eq.5) then                                     
          if(law.le.2002)                                                       
     &  call look(tab83m,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
          if(law.ge.2003.and.law.le.2008)                                       
     &  call look(tab03m,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)                
           if(law.ge.2009.and.law.le.2021)                                                      
     &  call look(tab09m,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)                
          if(law.ge.2022)
     &  call look(tab22m,taxinc,3,n,statax,1.0d0,0.d0,rt,d)                
         else                                                                   
c 1983-2002 ,hoh                                                                
          if(law.le.2002) then                                                  
           call look(tab02h,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
           statax=max(0.0d0,                                                    
     &     statax-xmpd(law)*(.02*min(1.0d0,d(8)+d(9)+d(10))+           
     & .04*max(0.0d0,d(8)+d(9)+d(10)-1)))                              
          endif                                                                 
c 2003+ , hoh                                                                   
          if(law.ge.2003) then                                                  
           if(law.le.2008)                                                      
     & call look(tab03h,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)
           if(law.ge.2009.and.law.le.2021)
     & call look(tab09h,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)
           if(law.ge.2022)
     & call look(tab22h,taxinc,3,n,statax,1.0d0,0.d0,rt,d)
c     &  call tplus(tab22hp,taxinc,3,n,statax,1.d0,0.d0,rt,d)
c The fourth dependent straddles the 2% edge.
           units=d(8)+d(9)+d(10)
           statax=max(0d0,statax-xmpd(law)*(.02d0*min(3d0,units)
     &       +.03d0*min(1d0,max(0d0,units-3d0))
     &       +.04d0*max(0d0,units-4d0)))
          endif                                                                 
         endif                                                                  
      endif                                                                     
c R.S. 47:79 and 47:294. Apply the allowance once in the
c lowest bracket. From 1983 the HOH tables price it above.
      if(law.le.1982.or.mst.eq.1.or.sep.eq.2.or.
     &   mst.eq.2.or.mst.eq.5) then
         units=d(8)
c IT-540 line 6C lists the dependents claimed on the federal return.
         if(.not.own.and.int(extnd(49)).ne.105) units=0d0
         if(law.ge.1980) units=units+d(9)+d(10)
         if(period.and..not.own) units=units-d(8)
c From 2003 the 2% bracket holds eight units, or 16 on a joint
c return. The rest comes off the 4% bracket (IT-540B, line G).
         past=0d0
         room=8d0
         if(mst.eq.2.or.mst.eq.5) room=16d0
         if(law.ge.2003.and.(sep.eq.2.or.own))
     &      past=max(0d0,units-room)
         statax=max(0d0,statax-.02d0*xmpd(law)*(units+past))
      endif
c Keep continuous marginal rates on the smoothed worksheet.
      if(period.and..not.form) taxinc=wcent(taxinc,d)
      if(la_nonfiler(d,c,law)) statax=0d0
      if(law.ge.1999.and.(statax.eq.0d0.or.
     &   anint(100d0*taxinc).eq.0d0)) rt=0d0
      if(period.and.statax.gt.0d0) statax=rndup(statax)
      taxbc=statax
c Credits                                                                       
c credit for child education                                                    
      edcr=0.                                                                   
      if(((law.ge.1979.and.law.le.1985).or.                                     
     &    (law.ge.1996.and.law.le.1999)).and.d(8).ge.1) then                 
       edcr=25*d(8)                                                          
      endif                                                                     
c R.S. 47:297(D), 2006-14, school for at least part of the year.
c Ages 5-18 stand in for kindergarten through 12th grade. The
c child must be on federal line 6C, and a filer claimed
c by someone else has none there (IRC 152(b)(1), from 2005).
      if(in(law,2006,2014).and.
     &   (d(105).le.0d0.or.iyr.lt.2005)) then
         nschool=0
         if(agevars) nschool=ndeplt(19,d)-ndeplt(5,d)
         if(depvars) nschool=max(0,
     &      int(max(d(203),d(207),d(208)))-ndeplt(6,d))
         edcr=25d0*min(d(8),dble(nschool))
      endif
      if((law.eq.2015.or.law.eq.2016).and.d(8).ge.1) edcr=18*d(8)         
c 2017+ education credit is no longer available                                 
c The $18 is for kindergarten through 12th grade (2015 IT-540 line
c 13, 2016 line 12). Leave out ages under 5 and over 18.
      if(in(law,2015,2016).and.d(8).ge.1.and.
     &   (d(105).le.0d0.or.iyr.lt.2005)) edcr=edcr-18d0*
     &   count(d(243:252).ge.19d0.or.
     &        (d(243:252).gt.0d0.and.d(243:252).lt.5d0))
      if(in(law,2015,2016).and..not.agevars.and.
     &   (d(105).le.0d0.or.iyr.lt.2005))
     &   edcr=18d0*ndeplt(19,d)
c Special Allowable Credit (part 4 schedule A 1980)
      fedcr=0d0
      if(in(law,1980,1984)) then
         fedcr=.1d0*(c(58)+c(59))
      else if(in(law,2003,2019).and.(own.or.period)) then
c R.S. 47:297(B). Count the elderly, foreign, candidate, jobs and
c energy credits only to the extent used. Care comes first, but is
c refundable in 2021. From 2009 leave the credit out for claimed
c filers with dependents, whose tax is already too low (see own).
         room=c(52)+c(70)
         if(own.and.iyr.ne.2021) room=room-c(53)
         used=elder+d(34)+d(35)+d(37)+d(38)
         used=max(0d0,min(room,used))
         if(form) used=wcent(used,d)
         if(law.le.2014) then
            fedcr=min(25d0,.10d0*used)
         else if(law.le.2016) then
            fedcr=min(18d0,.072d0*used)
         else
            fedcr=min(18d0,.07d0*used)
         endif
      endif

c credits for blindness and other disabilties                                   
      bcr=d(10)*100.                                                         
c child care credit since 2003                                                  
      chcr = 0.                                                                 
      chcref = 0.                                                               
      if(law.ge.2003.and.(own.or..not.period)) then
c R.S. 47:297.4 includes each limit in the band below it.
c Take the federal credit before the tax limit from 2006.
        base=cleanfagi(d,c)
        if(form) then
           base=wdollar(base,d)
        else
           base=wcent(base,d)
        endif
        if(base.le.25000d0) then
          care=c(53)
c The federal 2021 credit was already refundable.
          if(law.ge.2006.and.iyr.ne.2021.and.sep.eq.1
     &       .and.(d(105).le.0d0.or.iyr.lt.2005)) then
c Before 1987 c(53) is already unreduced. For stepped rates
c use the whole-dollar income on the form.
             if(iyr.ge.1987) care=c(176)
             if(form.and.in(iyr,1982,1986))
     &          care=c(204)*cdccrate(iyr,base,0d0)
             if(form.and.iyr.ge.1987.and.c(73).gt.0d0)
     &          care=care*cdccrate(iyr,base,0d0)/c(73)
          endif
          chcref=.5d0*care
          if(law.eq.2006) chcref=.25d0*care
        elseif(base.le.35000d0) then
          chcr = .3*c(53)
        elseif(base.le.60000d0) then
          chcr = .1*c(53)
        else
          chcr = min(.1*c(53),25.0d0)
        endif
      endif                                                                     
c credits can not exceed tax amounts - non-refundable                           
      credit = fedcr+edcr+bcr+chcr                                              
      statax=max(statax-credit,0.0d0)                                           
c Earned income credit --  refundable and  since 2008                           
      earncr = 0.                                                               
      if(law.ge.2008) earncr = eicr(law) * c(59)                           
      credit = credit + earncr + chcref                                         
      statax = statax - earncr - chcref                
c1     format(1x,10f8.0)                                                        
c next line is only for chcr comparison                                         
      if(law.ge.2003.and.chcref.gt.0) chcr = chcref
      rebate=0.
      return                                                                    
      end                                                                       
