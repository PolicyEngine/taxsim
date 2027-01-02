
      subroutine patax(d,c,statax,law)                                  
c property tax; rent rebate is separate and not modeled here. ???
c https://www.legis.state.pa.us/cfdocs/legis/li/uconsCheck.cfm?yr=2023&sessInd=0&act=7#
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical isexe,agevars,depvars,ispuf
      common/xcom/xa(55)
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mtrstep/fdiff,mtr
      dimension d(255),c(255)                                           
      dimension rate(1977:last)                                                 
      data rate/                                                                
     &    .02d0,5*.022d0 ,   .0245d0,  .024d0,.0235d0, .0216d0,4*.021d0,        
     &   .026d0,  .0295d0,11*.0280d0,21*.0307d0,las*.0307/                                
      parnd(x) = anint(anint(x*1d6)/1d6)

      rt=rate(law)        
      mst = int(d(2))
c Schedule SP counts dependent children of the claimant; with explicit
c ages, a dependent not younger than the claimant cannot be their child.
      if(agevars) then
         if(ispuf) then
            older=d(205)
            if(mst.eq.2) older=max(older,d(206))
         else
            older=xa(5)
            if(mst.eq.2) older=max(older,xa(6))
         endif
c From 1997 a dependent is any child whom the claimant can claim on
c the federal return, "a minor or adult child" (72 P.S. 7301(e.1),
c PA-40 instructions, Schedule SP, Section II). Without the
c claimant's age a dependent of 19 or older could be a parent.
         cap=19d0
         if(older.gt.0d0) then
            if(law.ge.1997) cap=1d3
            cap=min(cap,older)
         endif
         nkid=count(d(243:252).gt.0d0.and.d(243:252).lt.cap)
      else
         nkid = int(d(8)-d(209))
      endif
c IRC 152(b)(1): a dependent cannot claim dependents.
      if(d(105).gt.0d0.and.d(101).ge.2005d0) nkid=0
c AGI                                                                           
c no capital losses allowed                                                     
c PA allows a full pension income exclusion                                     
       d17 = d(17)+d(211)+d(214)+d(212)+d(215)                   
       proper=c(8)
c PA-40 line 4, 61 Pa. Code 121.15(d). Net by owner first.
       if(law.ge.2021) then
c Federal Schedule E includes scorp unless replaced by option 86.
          scorp=0d0
          if(extnd(86).le.0d0) then
             scorp=d(213)
             proper=proper-scorp
          endif
c The input gives no owner for scorp. Split it equally on
c joint returns. d(216) is the spouse's part of d(17).
          if(mst.eq.2) then
             prim=d(17)-d(216)+d(211)+d(212)+scorp/2
             spou=d(216)+d(214)+d(215)+scorp/2
             d17=max(0d0,prim)+max(0d0,spou)
          else
             d17=d17+scorp
          endif
       endif
c A fund's gain distribution is a dividend here, which no loss
c reduces. The federal law moves the marginal one into the gains.
       dist=d(18)
       gain=c(5)
       if(mtr.eq.18.and.d(101).ge.1977d0) then
          dist=fdiff
          gain=gain-fdiff
       endif
       agi=d(11)+d(12)+d(14)+max(0.d0,d17)+dist+
     & max(0.d0,d(19))+max(0.d0,gain)+max(0d0,proper)+
     & max(0.d0,d(24))
c README: nonprop is alimony, nonwage fellowships and state refunds.
c They fit no class of PA-40 lines 1-8 (61 Pa. Code 103.11-103.19).
c Schedule SP counts alimony (line 3) and fellowships (line 9).
       spextra=max(0d0,d(21))
       pension=d(20)+d(72)

c PA exlcudes all pensions from taxable income 
       pent=0
       pens=0
       if(pension.gt.0) then 
          call penalloc(d,pension,55,pent,pens)
          if(d(205).lt.60) agi=agi+pent
          if(d(206).lt.60) agi=agi+pens
       endif

c law allows deduction of emp bus exp for all years; TAXSIM                     
c variable does not begin until 1979                              
c      if(law.ge.1979)agi=agi-d(27)                                
c      if(law.ge.1982)agi=agi-d(26)                                           
      taxinc=max(0.0d0,agi)                                                     
      statax = taxinc * rt
      taxbc=statax
c Forgiveness Credit                                                            
      eligy=taxinc+d(23)+spextra
c     Can't determine if there are two earners in the family; count             
c     the spouse as a dependent, figuring if he/she weren't, the couple         
c     would still derive financial benefit by filing separately.                
c     These number check in 2022, add up to 16000/25000 in upper left
      if(law.le.1994) then                                                      
         ntxp = int(d(7))-1                                                   
         dep1 = 0.                                                               
         dep2 = 0.                                                               
         if(ntxp.eq.0) then                                                       
            if(nkid.eq.1) then                                                     
            dep1 = 1.                                                             
            dep2 = 0.                                                             
         else if(nkid.ge.2) then                                                
            dep1 = 1.                                                             
            dep2 = nkid-1.                                                        
         endif                                                                  
         else if(ntxp.gt.0) then                                                 
            dep1 = 1.                                                              
            dep2 = nkid                                                            
         endif                                                                   
      else if(law.ge.1995) then                                                 
         dep1 = d(7)                                                         
         dep2 = nkid                                                            
      endif                                                                     
c     Determine if filer is independent                                         
      if(law.le.1986) then                                                      
         allow=3000.+(dep1*1200.)+(dep2*750.)                                   
      else if(law.eq.1987) then                                                 
         allow=4500.+(dep1*1500.)+(dep2*1000.)                                  
      else if(law.ge.1988.and.law.le.1993) then                                 
         allow=6300.+(dep1*1500.)+(dep2*1000.)                                  
      else if(law.eq.1994) then                                                 
         if(mst.ne.2) then                                                       
            allow=6300.+3000.*d(8)                                              
         else                                                                    
c Joint claim for tax forgiveness                                               
            allow=9300.+3000.*d(8)                                              
         endif                                                                   
      else if(law.ge.1995.and.law.le.1996) then                                 
         allow = 6300.+(dep1-1+dep2)*3000.                                      
      else if(law.eq.1997) then                                                 
         allow = 6300.*dep1+dep2*4000.                                          
      else if(law.eq.1998) then                                                 
         if(mst.ne.2) then                                                        
           allow = 6500*(dep1+min(1d0,dep2))+max(0d0,dep2-1)*6000           
         else                                                                     
           allow = 6500.*dep1+dep2*6000.                                          
         endif                                                                    
      else if(law.eq.1999) then                                                 
         allow = 6500.*(dep1+dep2)                                              
      elseif(law.eq.2000) then                                                  
         allow = 6500.*dep1+7500.*dep2                                          
      elseif(law.eq.2001) then                                                  
         allow = 6500.*dep1+8500.*dep2                                          
      elseif(law.ge.2002.and.law.le.2003) then                                  
         allow = 6500.*dep1+9000.*dep2                                          
      elseif(law.ge.2004) then                                                  
         allow = 6500.*dep1+9500.*dep2                                          
      endif                                                                     
c PA-40 line 9 adds whole-dollar income entries. Schedule SP
c uses that sum for its inclusive limits, before rounding tax.
      if(law.ge.2008) then
         divmill=.001d0
         if(ispuf) divmill=0d0
         if(int(extnd(88)).ne.0) then
            comp=d(11)
            if(d(205).lt.60) comp=comp+pent
            if(d(206).lt.60) comp=comp+pens
c Dividends exclude the artificial mill in taxsim.for.
            spinc=parnd(comp)+parnd(d(12)-divmill+dist)+parnd(d(14))
     &           +parnd(max(0d0,d17))
     &           +parnd(max(0d0,d(19)))+parnd(max(0d0,gain))
     &           +parnd(max(0d0,proper))+parnd(max(0d0,d(24)))
            eligy=max(0d0,spinc)+parnd(d(23))+parnd(spextra)
         else
            eligy=max(0d0,agi-divmill)+d(23)+spextra
         endif
c Before 2008 the steps test whole cents, without the $.001 mill.
      else if(int(extnd(88)).ne.0) then
         eligy=wcent(eligy,d)
      endif
      remain=max(0d0,eligy-allow)
      if(law.le.1997) then                                                      
         steps=rup(remain,100.d0)/100.d0                                     
      else                                                                      
         steps=rup(remain,250.d0)/250.d0                                     
      endif                                                                     
      porate=min(1.d0,.1d0*steps)
      perc=statax*(1.d0-porate)
c 72 P.S. 7301(c.2) excludes dependents. The input cannot show
c whether the parents qualify for the PA-40 exception.
      if(d(105).gt.0d0) perc=0d0

c Section 1603-W(a) requires a federal credit (2441 line 11).
c Schedule DC, Section III uses line 9a for the amount even
c when line 10 limits the credit. Option 73 makes it refundable.
      chcr=0d0
      allowed=c(53)
      if(extnd(73).gt.0d0)
     &   allowed=c(197)*max(0d0,1d0-extnd(57))
c The synthetic dividend cannot by itself yield a cent of credit.
      if(int(extnd(88)).eq.1) allowed=parnd(allowed)
      if(law.ge.2022.and.anint(100d0*allowed).gt.0d0) then
         chcr=c(197)
c The allowed credit tests eligibility only. Scale line 9a too.
         chcr=chcr*max(0d0,1d0-extnd(57))
         if(int(extnd(88)).eq.1) chcr=parnd(chcr)
         if(law.eq.2022) chcr=.30d0*chcr
         if(int(extnd(88)).eq.1) chcr=parnd(chcr)
      endif

c Earned income credit
      if(law.ge.2025) then 
         earncr=.1*c(59)
      else
         earncr=0
      endif
      credit = perc+chcr+earncr
      statax = statax - credit   
      return                                                                    
      end                    
