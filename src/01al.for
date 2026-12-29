      subroutine altax(d,c,statax,law)      
c law same in 2025 as 2023
c https://al-us.icalculator.com/income-tax-calculator/2024.html
      parameter(last=2025,las=2)
      implicit double precision (a-h,o-z)
      integer sep,i49
      common/cficachg/foasdi,femtx
      dimension payroll(255)
      logical in,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/alodc/odused
      dimension tab(2,4),tab82(2,3),xmp(2007:last,2)
      dimension std77(1977:2006,2),std07(2007:last,4,4)
      dimension d(255),c(255)                                          
      dimension ifile(7)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data tab /1000.0d0,1.5d0,3000.d0,3.d0,5000.d0,4.5d0,
     & 1.e20,5.d0/                                                             
      data ifile/1,2,4,3,2,4,1/
      data tab82/500.0d0, 2.0d0, 3000.0d0, 4.0d0, 1.e20, 5.0d0/        
      data std77/5*.1d0,25*.2d0,5*1000.d0,25*2000./
c  (single,joint,hoh,separate)(po start,po end,maxstd,minstd)
      data std07/
     s  12*20500d0,3*23500d0,2*26000d0,las*26000d0,
     b  12*30000d0,3*33000d0,2*35500d0,las*35500d0,
     x  15* 2500d0,   3000d0,   3000d0,las*3000d0,
     m  15* 2000d0,   2500d0,   2500d0,las*2500d0,
     j  12*20500d0,3*23500d0,2*26000d0,las*26000d0,
     2  12*30000d0,3*33000d0,2*35500d0,las*35500d0,
     x  15* 7500d0,   8500d0,   8500d0,las* 8500d0,
     m  15* 4000d0,   5000d0,   5000d0,las* 5000d0,
     h  12*20500d0,3*23500d0,2*26000d0,las*26000d0,
     2  12*30000d0,3*33000d0,2*35500d0,las*35500d0,
     x  15* 4700d0,   5200d0,   5200d0,las* 5200d0,
     m  15* 2000d0,   2500d0,   2500d0,las* 2500d0,
c Ala. Code 40-18-15(b)(2)b, (3)b and (4)b. Form 40, page 9.
     s  12*10000d0,3*10500d0,2*12750d0,las*12750d0,
     e  12*15000d0,3*15500d0,2*17750d0,las*17750d0,
     x  15* 3750d0,          2* 4250d0,las* 4250d0,
     m  15* 2000d0,          2* 2500d0,las* 2500d0/

c first row start agi of reduced xmp, 2nd row further reduction.
      data xmp/14*20000d0, 20000d0,2* 50000d0,las* 50000,
     &         14*100000d0,100000d0,2*100000d0,las*100000/
      rt=0.                                                                     
c statax supplies private copies. Skip omitted pensions and
c Schedule A expenses even on the independent itemized trial.
      i49=int(extnd(49))
      if(any(i49.eq.[20,51,56,66,72])) d(i49)=0d0
      mst = int(d(2))
c Rule 810-3-19-.02 excludes surviving spouses from head of family.
      if(law.ge.1990.and.mst.eq.4.and.mstsurv(mst).eq.5) mst=1
      sep = 1
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c AGI                                                                           
c no dividend exclusion                                                         
c Unemployment income is exempt from state taxes                                
c state tax refund is not taxable                                               
c Form 40 Part I takes business losses before federal Form 461.
c Use the federal year's exclusion. With option 49, leave
c out the income too. Retain only the CSV dividend marker.
      iexyr=int(d(101))
      if(i49.eq.14) d(14)=0d0
      if(i49.eq.12) d(12)=merge(0d0,.001d0/stflate(d),ispuf)
      agi=c(2)-c(226)+divexc(d,c,iexyr)-c(78)-d(22)

c Private pensions taxable???
      pension=d(20)+d(72)
      pent=0
      pens=0
      if(law.ge.2023.and.d(9).gt.0) then 
         if(d(7).eq.1.and.d(9).eq.1) then
            pent=twn(d(20)+d(72),0d0,6000d0)
         else
            call penalloc(d,pension,55,penta,pensa)
            if(d(205).ge.65) pent=twn(penta,0d0,6000d0)
            if(d(206).ge.65) pens=twn(pensa,0d0,6000d0)
         endif
      endif
      agi=agi-pent-pens

c Form 40 allows cash gifts only on Schedule A.
      agi=agi+c(235)

c Form 40 Part II omits SE tax. Schedule A line 6 takes it below
c AGI. Reverse the federal deduction using the year before option 79.
c Federal returns before 1990 have no such deduction (IRC 164(f)).
      if(in(int(d(101)),2011,2012)) then
         agi=agi+c(214)
      else if(int(d(101)).ge.1990) then
         agi=agi+.5d0*(c(175)+d(44))
      endif

c Capital gains are treated as on the federal return, except that all
c gains are taxable and all losses are deductible in their year.
c Rule 810-3-8-.01: "The entire amount of gain or loss" counts, before
c and after 1985. Federal returns through 1986 left part of a long-
c term gain out.
      if(c(6).lt.0.or.int(d(101)).le.1986) agi = agi + c(5) - c(6)
      if(law.le.1981) then                                                      
c Before 1982 Alabama excluded receipts and disallowed payments.
        agi=agi-d(23)
        if(int(extnd(49)).ne.62) agi=agi+d(62)
        agi=agi+c(12)+c(14)                                           
      endif 
c The federal deduction for two earners. Option 79 can part the
c federal year from the state's.
      if(in(int(d(101)),1982,1986)) agi=agi+c(32)
c All social security income is exempt from state taxes                         
      if(law.ge.1984) agi=agi-c(79)                                         
      if(law.ge.1987) agi=agi-d(26)

c Standard Deduction
      if(law.le.2006) then
c Only joint returns double the cap, and only from 1982. Act 1965-748
c allowed $1,000 on every return. A dependent files single. Rule 810-3-15-.19(1) (1982-2006).
c https://file.admincode.legislature.state.al.us/JCARR/JCARR-JUN-22/
c REV%20810-3-15-.19.pdf#page=3
         cap=std77(law,2)
         if(law.ge.1982) cap=cap*max(1d0,d(7))
         stded=twn(std77(law,1)*agi,0d0,cap)
      else
         j=ifile(mst)
         law2=law
         stdpos=std07(law2,1,j)
         stdpoe=std07(law2,2,j)
         stdmax=std07(law2,3,j)
         stdmin=std07(law2,4,j)
c Form 40 uses whole dollars. Rounding to cents first can
c move income just below a half dollar into the next band.
c Alabama keeps the dividend marker even when option 49 is 12.
         ragi=agi
         if(int(extnd(88)).eq.1) then
            divmark=.001d0/stflate(d)
            if(ispuf) divmark=0d0
c When large dividends cancel losses, one spacing can exceed
c rndup's allowance for lost precision at a half dollar.
            clean=agi-divmark
            if(spacing(d(12)).gt.1d-6.and.d(12).gt.abs(agi))
     &         clean=clean+spacing(d(12))
            ragi=wdollar(clean,d)
         endif
         if(j.eq.4) then
c Separate returns lose $88 per full $250, then $78 at the floor.
c Interpolate between chart entries unless option 88 requests steps.
            steps=(twn(ragi,stdpos,stdpoe)-stdpos)/250d0
            if(int(extnd(88)).eq.1) steps=aint(steps)
            stded=stdmax-88d0*steps
            if(steps.gt.19d0) stded=stdmin+78d0*(20d0-steps)
         else if(int(extnd(88)).eq.1) then
c Form 40, page 9: the first cut comes at the start itself, then
c one more for every $500, 20 in all.
            nsteps=0
            if(ragi.ge.stdpos) nsteps=int(min(20d0,
     &         (ragi-stdpos)/500d0+1d0))
            stded=stdmax-nsteps*(stdmax-stdmin)/20d0
         else
            stdpor=((stdmax-stdmin)/(stdpoe-stdpos))
            excess=max(0d0,agi-stdpos)
            stded=stdmax-min(excess,stdpoe-stdpos)*stdpor
         endif
      endif

c XITDED
      ag=max(0d0,agi)
c Ala. Code 40-18-15(a)(2), Act 88-954. Section 163 limit
c from 1988, including its transition amounts through 1990.
c Before 1988 all interest qualifies (Rule 810-3-15-.03).
      alint=d(57)
      if(law.ge.1988) alint=c(236)
c Form 4952A lines 4 and 6 (forms checked from 2006) count net
c capital gain and exclude qualified dividends. Item 63 cannot
c be stepped with item 57 in the CSV interface.
      if(law.ge.2006) then
         portinc=c(237)+max(0d0,c(5))
         alint=min(max(0d0,d(57)),max(0d0,portinc))
      endif
      if(int(extnd(49)).eq.57) alint=0d0
c Schedule A line 6 takes FICA and self-employment tax, c(190).
c Employers withhold the 0.9% of Form 8959 above $200,000 of each
c person's wages. Leave out only the tax on wages that nobody
c withheld: separate returns owe it above $125,000 and two earners
c together above $250,000. The 0.9% on self-employment income is
c self-employment tax and stays. So does the tax owed when a joint
c return gets part of the withholding back. One employer a person.
c Price only the state itemized deduction on remaining earnings.
c Keep federal payroll, the SE adjustment and the marginal bases.
      if(any(i49.eq.[11,17,211,212,214,215])) then
         d(i49)=0d0
         if(i49.eq.11) d(85:86)=0d0
         if(i49.eq.17) d(216)=0d0
         baseo=foasdi
         baseh=femtx
         call sstax(d,payroll,int(d(101)))
         foasdi=baseo
         femtx=baseh
         c(190)=payroll(190)
         c(180)=payroll(180)
      endif
      paytax=c(190)
      if(law.ge.2013.and.d(101).ge.2013d0) then
         wage1=max(0d0,d(85))
         wage2=max(0d0,d(86))
         paytax=paytax-max(0d0,addmedtax(d,wage1+wage2)
     &      -.009d0*(max(0d0,wage1-2d5)+max(0d0,wage2-2d5)))
c The 2013 booklet (p. 19) takes self-employment tax paid in 2013
c for 2012 or earlier. The 0.9% began in 2013, so none is in it.
         if(law.eq.2013) paytax=paytax
     &      -max(0d0,c(180)-addmedtax(d,wage1+wage2))
      endif
c In federal 1982-86 c(23) can be just the nonitemizer amount.
c Use the household's gifts on every trial, even with option 79.
c Rule 810-3-15-.17 uses Alabama AGI for each federal limit.
c Remove the marker before applying the percentage limits.
      gift=c(23)
      if(in(int(d(101)),1982,1986).or.in(law,2013,2025)) then
           giftagi=ag
           if(d(12).ne.0d0) giftagi=max(0d0,agi-.001d0)
           call stategifts(d,cash,asset)
           if(law.eq.2020.or.law.eq.2021) then
              call giftelect(giftagi,cash,asset)
           elseif(law.le.2017) then
c Cash up to 50% through 2017, gifts and property 30% within it.
              cash=min(cash,.5d0*giftagi)
              asset=min(asset,.3d0*giftagi,.5d0*giftagi-cash)
           else
              call giftlimit(giftagi,cash,asset,pc1,pc2)
           endif
           gift=cash+asset
      endif
      if(law.le.1982) then
        xitded = d(56)+alint+gift+d(61)
     &  +max(0.0d0,d(63)-.02*ag)+d(66)
      else
        xitded = d(56)+alint+gift+max(0.0d0,d(61)-.1*ag)
     &  +max(0.0d0,d(63)-.02*ag)+d(66)
      endif
      if(law.le.1991) then
         xitded=xitded+max(0.0d0,max(0.0d0,d(48)-.01*ag)+
     &       d(49)+min(150.0d0,d(47))-.03*ag)
      else if(law.ge.1992) then
         xitded=xitded+max(0.0d0,d(49)-.04*ag)
      endif
      if(law.ge.2025) then
c Form 40 limits property taxes using Alabama AGI. Payroll
c tax is separate and state income tax uses none of the cap.
         excess=max(0d0,agi-eicdiv()/stflate(d)-500000d0/sep)
         cap=max(10000d0,saltlimf(law)-.30d0*excess)/sep
         xitded=xitded+min(d(51)+d(54),cap)+paytax
      else if(law.ge.1982) then
         xitded=xitded+d(51)+d(54)+paytax
      else
c Act 1979-618 raised the limit from 15 to 20 percent.
c Replace the gift counted above.
         if(law.ge.1979) then
            call stategifts(d,cash,asset)
            xitded=xitded-gift+min(cash+asset,.20d0*ag)
         else
            xitded=xitded-max(0d0,gift-.15d0*ag)
         endif
      endif 
c   accounts for deduction of fed inc tax                                       
c   tax based on withholding; don't count for credits                           
      if(law.le.1999) then 
         fedtax=max(c(1),0.0d0)                                
      elseif(in(law,2000,2008)) then 
         fedtax =max(0d0,c(52)+c(70)-c(58))
c 2009+ Federal Income Tax deduction worksheet                                  
      elseif(law.ge.2009) then 
c Form 40 worksheet. Form 1040 line 22 is net of nonrefundable
c credits. In 2022-25 subtract the ACTC on line 4b as well.
         base=max(0d0,c(52)+c(70)-c(58))
         fedtax=max(0d0,base+c(173)+c(63)-c(93)-c(59))
      endif

c Child Tax credit, eic recomputed for 2020                  
      if(law.eq.2021.and..false.) then
         d101 = law                                                              
         d103 = law                                                              
         d(101) = 2020                                                        
         d(103) = 2020                                                        
         call nlaw(d,2020)                                                    
         fedtax=max(0d0,c(52)+c(63)-(c(81)+c(59)+c(53)))
         d(101) = d101                                                        
         d(103) = d103                                                        
         call nlaw(d,2021)                                                    
      endif 
      deduc=max(stded,xitded)
      if(law.eq.2021) then 
c 2021 Federal Income Tax Deduction Worksheet (Form 40 booklet p.31):
c the greater of Part I and Part II (Act 2022-37).
c Part I: line 22 tax plus NIIT, less EIC and the refundable child tax
c credit. The 2021 child care credit is refundable (Schedule 3 line
c 13g), so it is in neither line 22 nor lines 4a-4d.
c Line 22 is after nonrefundable credits, including other dependents.
         part1=max(0d0,c(52)+c(70)-c(58)+c(173)+c(63)
     &      -c(81)-c(59))
c Part II: tax recomputed with 2020 child tax, child care and earned
c income credits. Line 1e: tax before these credits.
         base=max(0d0,c(52)+c(70))
c For federal 2021, line 21 includes other dependents but not
c refundable child or care credits. Restore only the amount used
c for other dependents before recomputing line 3 below.
         if(d(101).eq.2021d0) then
            base=max(0d0,c(52)+c(70)+odused-c(58))
         endif
c Line 4: 2020 Form 2441 credit, 20-35% of up to $3,000 per person
         nkcc=min(2,numlt(13,d))
         if(sep.eq.2) nkcc=0
         ccx20=min(d(64),3000d0*nkcc)
         if(int(d(2)).eq.2) then
            ccx20=max(0d0,min(ccx20,c(205),c(206)))
         else
c Earnings without nonprop. Federal years before 1987 (option 79)
c don't set c(255).
            eicearn=c(255)
            if(d(101).lt.1987d0) eicearn=c(37)
            ccx20=max(0d0,min(ccx20,eicearn))
         endif
         chr20=.01*max(20.0d0,35.-max((c(2)-15000.)/2000.,0.0d0))
         if(int(extnd(88)).eq.1) chr20=real(int((chr20+.00001)*100))/100d0
         cc20=min(base,chr20*ccx20)
c Line 3: the 2020 worksheet phases out the combined child and other
c dependent credits. Only individual ages separate 17 from 16 in
c the 2021 dep17 count. Only children under 17 enter the ACTC cap.
         if(int(d(2)).eq.2) then
            ctcth=400000d0
         else
            ctcth=200000d0
         endif
         nctc20=numlt(17,d)
         ctc20=max(0d0,2000d0*nctc20
     &      +500d0*max(0d0,d(8)-nctc20)
     &      -50d0*dble(ceiling(max(0d0,c(2)-ctcth)/1000d0)))
         ctcnr=min(ctc20,max(0d0,base-cc20))
         eicearn=c(255)
         if(d(101).lt.1987d0) eicearn=c(37)
c Line 9e: 2020 additional child tax credit (Form 8812 line 15)
         actc20=.15d0*max(0d0,eicearn-2500d0)
c Line 8b: 2020 earned income credit. Earnings include net self-
c employment, and a filer without a child must be aged 25-64.
         call eiccount(d,2020,eicearn,eic20,rtbs,int(d(225)),
     &                 int(d(225)),.false.,.true.,.true.)
         call eicage(2020,d,eicf)
         eic20=eic20*eicf
c With three or more children payroll tax less the earned income
c credit can be the larger limit, as on the federal form.
         if(nctc20.ge.3) actc20=max(actc20,c(253)-eic20)
         actc20=min(ctc20-ctcnr,1400d0*nctc20,actc20)
c Lines 6, 7, 13, 14
         part2=max(0d0,max(0d0,base-cc20-ctcnr)+c(173)+c(63)
     &      -(eic20+actc20))
         fedtax=max(part1,part2)
      endif

c     EXEMPTIONS         
      if(mst.eq.2.or.mst.eq.4) then
        exemp=3000.                                                             
      else                                                                      
        exemp=1500.                                                             
      endif                                                                     
c Dependent Exemptions                                                          
      if(law.le.2005) then 
         exemp=exemp+300*d(8)
      else if(law.eq.2006) then
c see 
c https://codes.findlaw.com/al/title-40-revenue-and-taxation/al-code-sect-40-18-19/
c for 300 number in 2006 - don't know where 500 came from.
c         exemp=exemp+500*d(8)
          exemp=exemp+300*d(8)
      else      
        e88 = 1.d0 - extnd(88)
c Both limits include their tops. ragi is whole dollars without the
c dividend marker in option 88, where the exemption steps.
        if(ragi.le.xmp(law2,1)) then
           xmpdep = 1000.d0 - e88*agi/xmp(law2,1)*500.d0
        elseif(ragi.le.xmp(law2,2)) then
           po = e88*(agi-xmp(law2,1))/(xmp(law2,2)-xmp(law2,1))
           xmpdep = 500.d0-200.d0*po
        else   
           xmpdep =  300.d0 
        endif
        xmpdep = max(xmpdep,0.d0)
        exemp=exemp + xmpdep*d(8) 
      endif          
      taxinc = max(0.0d0,agi-deduc-exemp-fedtax)
      if(law.le.1981) then                                                      
        call look(tab, taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                  
      else if(law.ge.1982) then                                                 
        taxy = taxinc             
        if(mst.eq.2) taxy = taxinc/2                                            
        call look(tab82,taxy,3,n,stat,1.0d00, 0.0d0,rt,d)                    
        statax = stat
        if(mst.eq.2) statax =stat*2
      endif                                                                     
c Schedule OC has no individual child and dependent care credit.
      chcr=0d0
c deduction for solar energy credit; non-refundable                             
      solcrd=0.                                                                 
      if(law.ge.1981.and.law.le.1986)solcrd=d(38)                            
      taxbc=statax
      statax=max(0.0d0,statax-solcrd)
      credit = solcrd                                                           

c Act 2023-511, sec. 2: refundable grocery tax rebate paid in 2023.
c Assume a timely 2021 resident return and use this record's filing
c and dependent status as proxies for 2021.
      rebate=0d0
      if(d(105).eq.0d0) then
         rbamt=merge(300d0,150d0,mst.eq.2)
         rebate=rebatef(rbamt,law,2021,2023)
      endif
      statax=statax-rebate
      return                                                                    
      end                                                                       
      double precision function alosslim(x,xlim)
c returns x, but not less than maximum loss xlim (expressed as positive)
      double precision x,xlim
      if(x.ge.0) then 
         alosslim=x
      else
         alosslim=max(x,-xlim)
      endif
      return
      end
