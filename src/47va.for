      double precision function pby(iya,vals,n,law)
c returns a parameter value for a specified year 
c law - year of value required
c iya - list years parameter changes (first year of new value)
c vals - list of parameter values through time
      implicit double precision(a-h,o-z)
      dimension iya(n),vals(n)
      if(law.lt.iya(1)) then
         pby=0d0
         return
      endif
      do i=1,n-1
         if(law.ge.iya(i).and.law.lt.iya(i+1)) then 
            pby=vals(i)
            return
         endif
      enddo
      pby=vals(n)
      return    
      end

c Virginia Tax Bulletin 87-3, former 58.1-322(D)(1)(b)
c and Va. Code 58.1-322.03(1)(b), Form 760 line 11.
      double precision function vastded(d,c,law,sep)
      implicit double precision(a-h,o-z)
      integer sep
      dimension d(255),c(255),single(2005:2025)
      data single /14*3000d0,3*4500d0,2*8000d0,8500d0,8750d0/

c In 1987-88 only separate filers get half the joint amount.
      if(law.eq.1987) then
         vastded=2000d0/sep
      elseif(law.eq.1988) then
         vastded=2700d0/sep
      elseif(law.le.2004) then
         vastded=sorm(int(d(2)),3000d0,5000d0/sep)
      else
         vastded=single(law)
         if(d(2).eq.2d0) vastded=2d0*vastded
      endif
c A dependent gets the single amount limited to earned income.
      if(d(105).gt.0d0) vastded=min(vastded,max(0d0,c(211)))
      end

c Virginia Tax, July 2019 law changes and Appropriation Acts
c 2022 item 3-5.22, 2023 item 3-5.28 and 2025 item 258.
      double precision function varebate(law,mst,liability)
      implicit double precision(a-h,o-z)
      double precision liability
c rebatef selects the eligibility or payment year. In payment mode
c this return's tax after credits stands in for prior-year liability.
      varebate=rebatef(110d0,law,2018,2019)
     &        +rebatef(250d0,law,2021,2022)
     &        +rebatef(200d0,law,2022,2023)
     &        +rebatef(200d0,law,2024,2025)
      if(mst.eq.2) varebate=2d0*varebate
      varebate=min(varebate,max(0d0,liability))
      end

c Scale the federal income sum before cancellation. nlaw masks
c option 49 after wages and Schedule C have already been combined.
      subroutine vaincome(d,c,iyear,net,scale)
      implicit double precision(a-h,o-z)
      double precision net,loss
      dimension d(255),c(255),u(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer omit
      u=d
      omit=int(extnd(49))
      if(omit.gt.0) u(omit)=0d0
      if(omit.eq.12) u(176)=0d0
      wage=abs(d(85))+abs(d(86))
      if(omit.eq.11) wage=0d0
      profit=abs(d(17)-d(216))+abs(d(216))
      if(omit.eq.17) profit=0d0
      bus=abs(u(211))+abs(u(212))+abs(u(214))+abs(u(215))
      prop=abs(u(79))+abs(u(213))
c Option 89 puts the two primary business amounts in otherprop too.
      if(extnd(89).gt.0d0.and.omit.ne.79) prop=abs(u(213))
     &   +abs(d(79)-d(211)-d(212))+abs(d(211))+abs(d(212))
      prop=prop+abs(u(74))+abs(u(75))+abs(u(76))
     &   +abs(u(77))+abs(u(78))
      other=u(21)
      otherscale=abs(other)
      business=u(17)+u(211)+u(214)+u(212)+u(215)+c(8)
      if(iyear.le.1986) then
         prop=prop+abs(u(73))
      else
c Slot 151 is rent after the passive loss limit. Option 86
c replaces Schedule E, including rent, with slot 142.
         prop=prop+abs(c(151))
         if(extnd(86).gt.0d0) prop=abs(u(142))
         if(iyear.ge.2021.and.c(226).gt.0d0) then
c Only the allowed Form 461 loss reaches income. Both law87 and
c law24 cap d(17), the four business fields and Schedule E via
c form461, keeping slot 21 outside the cap.
            bus=0d0
            business=business+c(226)
            profit=abs(business)
            prop=0d0
         endif
      endif
c Schedule D. Preserve offsetting components until the loss
c limit binds. In law79 only half a net long-term loss counts,
c and the allowed loss cannot exceed income before adjustments.
      gains=abs(u(68))+abs(u(70))
      if(iyear.ge.1997) gains=gains+abs(u(18))
      if(c(5).lt.0d0) then
         loss=c(5)
         if(iyear.le.1986.and.u(70).lt.0d0)
     &      loss=.5d0*(c(5)+min(0d0,u(68)))
         if(c(6).gt.loss) gains=abs(c(6))
      endif
      if(iyear.le.1986) gains=gains+abs(u(18))
      scale=wage+profit+bus+prop+otherscale+abs(u(20))+gains
     &   +abs(c(17))+abs(u(19))
     &   +abs(u(22))+abs(u(23))+abs(u(24))+abs(u(72))
     &   +abs(u(224))
      if(iyear.eq.1981) then
c Interest and dividends can offset before the shared exclusion.
         if(c(4).gt.0d0) then
            div=u(176)+u(177)
            if(div.le.0d0) div=u(12)
            scale=scale+abs(div)+abs(u(14))
         endif
      else
         scale=scale+abs(c(4))+abs(u(14))
      endif
      cash=0d0
      if(iyear.eq.2020.and.c(26).eq.0d0)
     &   cash=min(300d0/d(3),max(0d0,u(58)))
      scale=scale+abs(cash)

c Virginia removes taxable unemployment and Social Security.
c Subtracting them from AGI loses cents when benefits are large.
c After 1986 no slot holds AGI before both additions. Instead
c sum the federal components without them, keeping the federal
c capital gain, Schedule E, adjustments and business loss limit.
      net=c(2)
      if(c(78).eq.0d0.and.c(79).eq.0d0) return
      if(iyear.le.1986) then
c law79 keeps total income before both additions in slot 65.
         net=c(65)-c(17)+c(6)
      else
         net=u(11)+c(4)+u(14)+u(20)+u(22)+u(23)+u(72)
     &      +c(6)+other+u(24)+u(19)+u(224)+business-c(17)-cash
      endif
      end

c Smooth the worksheet percentage unless option 88 selects
c half-up rounding. Test exact-mode midpoints in dollars.
      double precision function vafrac(cut,base,scale)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).ne.1) then
         vafrac=cut/base
         return
      endif
      n=int(1000d0*cut/base)
      half=(n+.5d0)*base/1000d0
      if(cut-half.ge.-64d0*epsilon(1d0)*scale) n=n+1
      vafrac=n/1000d0
      end

c Reuse federal limits on a private copy. saletx writes hy.
      subroutine vaprobe(trial,iyear,result)
      implicit double precision(a-h,o-z)
      dimension trial(255),result(255),saved(255)
      common/newshr/fed(255)
      common/calc/hy,st(24)
      saved=fed
      oldhy=hy
      call nlaw(trial,iyear)
      result=fed
      fed=saved
      hy=oldhy
      end

c Former IRC 63(g). Count deductions law79 actually allows and
c the amounts behind the candidate Virginia payment. A tie has
c zero excess, even if the federal trial forced itemization.
      double precision function vaexcess(d,c,iyear,total,paid,
     &                                   tscale,mask)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),u(255)
      integer mask
      u=d
      if(mask.gt.0) u(mask)=0d0
      casualty=max(0d0,u(61)-100d0)
      if(iyear.ge.1983)
     &   casualty=max(0d0,casualty-.1d0*max(0d0,c(2)))
      scale=abs(c(3))+abs(c(20))+abs(c(23))+abs(c(25))
     &   +abs(u(51))+abs(u(52))+abs(u(53))+abs(u(54))
     &   +abs(u(55))+abs(u(56))+abs(u(57))+casualty
     &   +abs(u(63))+abs(u(66))
      if(mask.ne.50) scale=scale+abs(paid)+tscale
      vaexcess=max(0d0,total-c(3))
      if(vaexcess.le.64d0*epsilon(1d0)*scale) vaexcess=0d0
      end

c 1989 Special Session II ch. 3 (Virginia Tax 89-211).
c Only the band above $16,000 is phased in at half the
c normal subtraction. $40,000 still allows $4,000.
      double precision function varetsub(iage,pension)
      implicit double precision(a-h,o-z)
      varetsub=0d0
      if(iage.lt.55.or.pension.le.0d0) return
      tol=64d0*epsilon(1d0)*pension
      if(pension-16000d0.le.tol) then
         varetsub=pension
      elseif(pension-40000d0.le.tol) then
         varetsub=(64000d0-pension)/6d0
      endif
      end

c 1976 Acts ch. 781, former VR 630-2-330 A-C, 1984 Form 760
c Part VI. fagi excludes taxable Social Security, added back
c below in the same column as the gross benefits.
      subroutine vaage(d,c,law,fagi,fagiw,ageh,agew,ssscale)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),socmax(62:65,1977:1989)
      dimension own(2),gross(2),taxable(2),amount(2)
c Annual maximum at 62, 63, 64 and 65+. Keep the existing
c 65+ series. Younger ages use Virginia's 1983 examples and
c 1984 instructions or estimates from SSA maximum earnings.
c See doc/va-1989-retirement-age-credit.md.
      data socmax/
     &    3833,4212,4622,4952, 4255,4666,5094,5518,
     &    4667,5110,5561,6640, 4834,5557,6336,6864,
     &    5184,5984,6841,8124, 5695,6343,7250,9035,
     &    6312,6617,7591,8508, 6708,7680,8112,8436,
     &    7092,7620,8124,8926, 7560,8028,8580,9120,
     &    7944,8400,8880,9468, 8232,9072,9552,10056,
     &    8808,9384,10284,10788/
c Assume the sole spouse 62+ receives household Social Security.
c With two eligible spouses split both amounts equally.
      call penalloc(d,c(84),62,gross(1),gross(2))
      call penalloc(d,c(79),62,taxable(1),taxable(2))
      own(1)=fagi-fagiw
      own(2)=fagiw
      amount=0d0
      ssscale=0d0
      do i=1,merge(2,1,d(2).eq.2d0)
         iage=min(65,int(d(204+i)))
         if(iage.lt.62) cycle
         base=socmax(iage,law)
         excess=max(0d0,own(i)+taxable(i)-12000d0)
         amount(i)=.05d0*max(0d0,base-gross(i)-2d0*excess)
c Benefits beyond the credit ceiling cannot affect a tie.
         ssscale=ssscale+min(base,abs(gross(i)))
      enddo
      ageh=amount(1)
      agew=amount(2)
      end

c 1989 Special Session II ch. 3. A taxpayer with at most
c $2,000 of retirement income can choose the age credit instead.
c Test the subtraction first so it wins a tie.
      subroutine va89tax(d,c,tab,deduc,agiw,agiscale,splitamt,
     &                   retiry,statax,cred89)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),tab(2,4)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ylow,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxww
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer sep
      double precision income,joint
      logical electh,electw
      mst=int(d(2))
      sep=1
      if(mst.eq.3.or.mst.eq.6) sep=2
      eps=64d0*epsilon(1d0)
      prior=agi
c Assign pensions before computing either the FAGI test or
c the separate taxable incomes (58.1-324 C 1). Assume the
c only spouse age 55+ receives it, otherwise split equally.
      call penalloc(d,retiry,55,penh,penw)
      priorw=agiw
      fedw=0d0
      if(mst.eq.2) then
         priorw=agiw+.5d0*(penw-penh)
         fedw=priorw+.5d0*d(22)
      endif
      call vaage(d,c,1989,prior+d(22),fedw,ageh,agew,ssscale)
      subh=varetsub(int(d(205)),penh)
      subw=varetsub(int(d(206)),penw)
      electh=d(205).ge.62d0.and.penh-2000d0.le.eps*abs(penh)
      electw=mst.eq.2.and.d(206).ge.62d0.and.
     &       penw-2000d0.le.eps*abs(penw)
      if(.not.electh) ageh=0d0
      if(.not.electw) agew=0d0
      if(.not.(electh.or.electw)) ssscale=0d0
      nh=merge(1,0,subh.gt.0d0.and.electh)
      nw=merge(1,0,subw.gt.0d0.and.electw)
      best=huge(1d0)
      besttol=0d0
      do ih=0,nh
         do iw=0,nw
            dh=merge(subh,0d0,ih.eq.0)
            dw=merge(subw,0d0,iw.eq.0)
            ah=merge(ageh,0d0,dh.eq.0d0)
            aw=merge(agew,0d0,dw.eq.0d0)
            income=prior-(dh+dw)
            tol=eps*(agiscale+dh+dw)
            taxable=max(0d0,income-deduc-exemp)
            call look(tab,taxable,4,n,tax,1d0,0d0,rate,d)
            if(sorm(mst,5000d0,8000d0/sep)-income.gt.tol)
     &         tax=0d0
c Former 58.1-335 (1989 Acts ch. 590, 1990 Acts ch. 875).
c Proposed VR 630-2-335 sections 1 and 3 (later withdrawn).
c Apply the reform credit first, excluding extra exemptions.
            perex=0d0
            base=merge(34000d0,17000d0,mst.eq.2)
            step=merge(1d0,2d0,mst.eq.2)
            if(income-2d0*base.le.tol.and.d(105).eq.0d0) then
c Count started thousands under option 88, linear otherwise.
               bands=min(base,max(0d0,income-base))/1000d0
               whole=aint(bands)
               if(int(extnd(88)).eq.1.and.
     &            income-(base+1000d0*whole).le.tol) bands=whole
               perex=35d0-step*ceil(bands)
            endif
            reform=min(tax,perex*(d(7)+d(8)))
            used=min(tax,reform+ah)
            told=tol+eps*(splitamt+abs(exemp)+abs(deduc))
            baltol=told+eps*ssscale
            if(mst.eq.2.and.income.gt.0d0) then
c Split shared deductions by income. Keep age exemptions with
c their owner and assume the primary claims dependents.
               spouse=priorw-dw
               dedw=deduc*twn(spouse/income,0d0,1d0)
               exempw=merge(1600d0,800d0,d(206).ge.65d0)
               yw=max(0d0,spouse-dedw-exempw)
               yh=max(0d0,income-spouse-(deduc-dedw)
     &                -(exemp-exempw))
               if(yw.le.told) yw=0d0
               if(yh.le.told) yh=0d0
               call look2(tab,yh,4,n,th,1d0,0d0,rth,d)
               call look2(tab,yw,4,n,tw,1d0,0d0,rtw,d)
c Proposed VR 630-2-335 section 4. Cap each credit at its
c owner's remaining liability. On a joint return use those
c same limits unless only one spouse has taxable income
c (VR 630-2-330 B and Form 760 Part VI).
               hcr=min(th,perex*(1d0+d(8)))
               wcr=min(tw,perex)
               combined=min(ah,th-hcr)+min(aw,tw-wcr)
               joint=combined
               if(yw.eq.0d0) joint=ah
               if(yh.eq.0d0) joint=aw
               used=min(tax,reform+joint)
               baljoint=tax-used
               balcomb=max(0d0,th+tw-(hcr+wcr+combined))
               if(baljoint-balcomb.gt.baltol) then
                  tax=th+tw
                  used=min(tax,hcr+wcr+combined)
                  rate=max(rth,rtw)
               endif
            else
               yh=0d0
               yw=0d0
               th=0d0
               tw=0d0
            endif
c Retain all state outputs from the same election.
            if(best-(tax-used).gt.max(baltol,besttol)) then
               best=tax-used
               besttol=baltol
               agi=income
               taxinc=taxable
               rt=rate
               taxyh=yh
               taxyw=yw
               taxh=th
               taxww=tw
               statax=tax
               cred89=used
            endif
         enddo
      enddo
      end

c Form 760, age deduction by taxpayer. Keep separate amounts
c for combined returns through 1999 and the spouse worksheet.
      subroutine vaageded(d,law,afagi,gross,divinc,eldedt,eldeds,
     &                    filingadj)
      implicit double precision(a-h,o-z)
      dimension d(255),eldera(1990:2003),amount(2)
      logical tested(2)
c Former 58.1-322(D)(5). VA Tax Bulletins 91-1, 92-3, 93-2
c and 94-11. Ages 62-64 get half the 65+ amount before offsets.
      data eldera/2*12000d0,12472d0,2*12944d0,10000d0,8*12000d0/
      amount=0d0
      tested=.false.
      filingadj=0d0
      nfilers=merge(2,1,d(2).eq.2d0)
      do i=1,nfilers
         iage=int(d(204+i))
         if(iage.lt.62) cycle
         if(law.le.2003) then
            amount(i)=eldera(law)
            if(iage.lt.65) amount(i)=amount(i)/2d0
c 1993 Form 760 Part I floors each deduction separately.
c TAXSIM has only a household gross benefit. Split it equally.
            if(law.le.1994)
     &         amount(i)=max(0d0,amount(i)-gross/nfilers)
         elseif(iage.lt.65) then
c Former 58.1-322(D)(5)(c)-(d). For midyear birthdays,
c ages 63-64 in 2004 and 64 in 2005 qualify independently.
            if(law-iage.le.1941) amount(i)=6000d0
         elseif(law-iage.lt.1939) then
c 58.1-322.03(5)(a). Born by Jan 1, 1939, no income test.
            amount(i)=12000d0
         else
            tested(i)=.true.
         endif
      enddo
c Form 760 age worksheet lines 8-15. AFAGI excludes taxable
c Social Security. For a separate filer the other spouse's
c income is unavailable. Apply the married limit to known AGI.
      nclaim=count(tested)
      if(nclaim.gt.0) then
         thresh=sorm(int(d(2)),50000d0,75000d0)
         base=12000d0*nclaim
         allowed=max(0d0,base-max(0d0,afagi-thresh))
c Split only when both claim the income-based deduction.
         where(tested) amount=allowed/nclaim
c Only the filing test removes TAXSIM's dividend increment.
         filingadj=max(0d0,base-max(0d0,afagi-divinc-thresh))
     &             -allowed
      endif
      eldedt=amount(1)
      eldeds=amount(2)
      end

c Form 760 Spouse Tax Adjustment Worksheet (2000 onward).
      subroutine vaspouse(d,c,tab,agi,eldedt,eldeds,personal,
     &                    taxinc,taxbc,spa,waive)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),tab(2,4)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/uisplitc/uisplit
      logical uisplit,waive
      namelist/vaspa/agit,dedt,agis,deds,taxint,taxins,taxymin,
     & eldedt,eldeds,taxyoth,halftaxy,taxyles,taxybig,taxbig,
     & taxles,spa
c Separate VAGI lines 14-19. Joint VAGI already excludes the age
c deductions, taxable Social Security and unemployment. Remove
c them from the same spouse's column in splitagi so none of
c these amounts enter the shared residual.
      call penalloc(d,c(79),55,sst,sss)
      exclt=eldedt+sst
      excls=eldeds+sss
      if(uisplit) then
         exclt=exclt+(d(82)-d(180))
         excls=excls+d(180)
      else
         exclt=exclt+d(82)/2d0
         excls=excls+d(82)/2d0
      endif
      call splitagi(agi,exclt,excls,d,c,agit,agis)
      dedt=personal
      deds=personal
      if(d(205).ge.65.and..not.waive) dedt=dedt+800d0
      if(d(206).ge.65.and..not.waive) deds=deds+800d0
c Part 1 line 3. Stop if either column is exhausted. Unused
c age relief cannot reduce the other spouse's separate income.
      spa=0d0
      taxint=max(0d0,agit-dedt)
      taxins=max(0d0,agis-deds)
      taxymin=min(taxint,taxins)
      if(taxymin.eq.0d0) return
      taxyoth=max(0d0,taxinc-taxymin)
      halftaxy=taxinc/2d0
      taxyles=min(taxymin,halftaxy)
      taxybig=max(taxyoth,halftaxy)
c v41 is the bracket on joint income, so drop these two rates.
      call look(tab,taxyles,4,n,taxles,1d0,0d0,rate,d)
      call look(tab,taxybig,4,n,taxbig,1d0,0d0,rate,d)
      spa=min(259d0,max(0d0,taxbc-(taxbig+taxles)))
      if(int(extnd(30)).eq.147) write(*,vaspa)
      end

c Va. Code 58.1-339.8(D): a couple or filer who claims the age
c deduction or an $800 exemption for age or blindness gets no low
c income or earned income credit. Work the return out both ways and
c keep the lower tax. With option 88 final cents break ties. Compare
c on Virginia income as the return shows it, without TAXSIM's $.001
c dividend. One cent of income is then at least $.0002 of tax. The
c return without the deduction takes the federal credit from vaeic.
c A filer with neither relief has nothing to choose.
      subroutine vapick(d,c,statax,law,lawyr,itemize,tscale,divinc)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),form(255)
      logical itemize,waive
      common /psubr/ dummy(13),extnd(0:100)
      waive=.false.
      claimed=0d0
      given=1d0
      bare=huge(1d0)
      relief=0d0
      eic=c(59)
      if(law.ge.2000) then
         call vaageded(d,law,c(2)-c(79),c(84),0d0,eldt,elds,adj)
         relief=eldt+elds+d(9)+d(10)
      endif
      if(relief.gt.0d0) then
         vagi=c(2)-c(78)-c(79)-d(22)
         change=vaform(vagi-divinc,law,d)-vagi
         form=c
         form(2)=c(2)+change
         form(4)=c(4)+change
         form(59)=vaeic(d,c)
         call vaboth(d,form,claimed,law,lawyr,itemize,tscale,0d0,
     &               .false.)
         call vaboth(d,form,given,law,lawyr,itemize,tscale,0d0,.true.)
         waive=given.lt.claimed-5d-5
c Whole-dollar income can tie while the reported tax differs.
         if(int(extnd(88)).eq.1.and.law.ge.2006.and.
     &      abs(given-claimed).le.5d-5) then
            form=c
            form(59)=vaeic(d,c)
            call vaboth(d,form,retain,law,lawyr,itemize,tscale,
     &                  divinc,.false.)
            call vaboth(d,form,drop,law,lawyr,itemize,tscale,
     &                  divinc,.true.)
            waive=wcent(drop,d).lt.wcent(retain,d)
         endif
         if(waive) c(59)=form(59)
c If both ways cost nothing, the dividend must not move the federal
c election. Work the tax out without it. Less than $.0001 is nothing.
         if(max(abs(given),abs(claimed)).le.5d-5) then
            form=c
            form(2)=c(2)-divinc
            form(4)=c(4)-divinc
            call vaboth(d,form,bare,law,lawyr,itemize,tscale,0d0,
     &                  .false.)
            if(bare.lt.1d-4) bare=0d0
         endif
      endif
      if(relief.eq.0d0.and.law.ge.2006) c(59)=vaeic(d,c)
      call vaboth(d,c,statax,law,lawyr,itemize,tscale,divinc,waive)
      c(59)=eic
      statax=min(statax,bare)
      end

      subroutine vaboth(d,c,statax,law,lawyr,itemize,tscale,divinc,
     &                  waive)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical itemize,waive
      if(law.le.2021) then
         call vatax77(d,c,statax,law,itemize,tscale,divinc,waive)
      else
         call vatax22(d,c,statax,law,lawyr,itemize,divinc,waive)
      endif
      end

c Income or a limit in the units of Form 760: whole cents, or whole
c dollars with option 88 (the 2006, 2012 and 2021-25 forms).
      double precision function vaform(x,law,d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      vaform=wcent(x,d)
      if(int(extnd(88)).gt.0.and.law.ge.2006) vaform=wdollar(x,d)
      end

c The federal earned income credit on Schedule ADJ line 14 in the
c return without the age deduction. With option 88 it comes from the
c federal $50 table, which c(59) reads on income in cents. The forms
c have whole dollars, so read the table again on those. Keep c(59)
c if the table doesn't give it back on cents (option 49 can do that).
      double precision function vaeic(d,c)
      implicit double precision(a-h,o-z)
      logical in
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      iyear=int(d(101))
      vaeic=c(59)
      if(int(extnd(88)).ne.1.or..not.in(iyear,2002,2025).or.
     &   c(59).le.0d0) return
      nkids=min(3,int(d(225)))
      if(iyear.le.2008) nkids=min(2,nkids)
      m=max(1,int(d(7)))
      flate=stflate(d)
      earned=rndup(c(255)*flate)
      agi=rndup(cleanfagi(d,c)*flate)
      call eictable(iyear,nkids,m,earned,agi,credit,phase)
      if(abs(credit-c(59)*flate).gt..005d0) return
      call eictable(iyear,nkids,m,anint(earned),anint(agi),credit,
     &              phase)
      vaeic=credit/flate
      end

c With waive the filer gives up the age deduction and the $800
c exemptions for age and blindness (called from vapick).
      subroutine vatax77(d,c,statax,law,itemize,tscale,divinc,waive)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ylow,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxww
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      common/uisplitc/uisplit
      logical in,limited,itemize,uisplit,ageclaim,waive
      dimension d(255),c(255),u(255)
      double precision tab(2,4),most(1977:last)
c most(law) has to be updated every year                                        
      dimension oldded(1977:1987),xmp(1977:last)
      dimension cli(2000:2015),cli1(2000:2015)
      dimension ifile(6),vfile(6),vjoint(6)
      dimension trial(255),work(255)
      integer mask
      dimension eicr(2022:last)
c 
      data eicr/3*.15d0,.2d0/

c Va. Code 58.1-321(A)(1)-(2), formerly 58-151.03 (1978 ch. 796).
      data ifile/1979,1987,2005,2008,2010,2012/
      data vfile/3000d0,5000d0,7000d0,11250d0,11650d0,11950d0/
      data vjoint/3000d0,8000d0,14000d0,22500d0,23300d0,23900d0/
      data tab /3000.d0,2.d0,5000.d0,3.d0,17000.d0,5.d0,1.e20,5.75d0/               
c most is threshold of top tax bracket
      data most/
     & 10*12000.d0,14000.d0,15000.d0,16000.d0,35*17000.d0,las*17000.d0/         
      data oldded/10*400.0d0, 200.0d0/                                          
c Form 760 poverty guidelines before povertf starts in 2016.
      data cli /                                                                
     &     8350.0d0, 8590.0d0, 8860.0d0,   8980.0d0, 9310.0d0, 9570.0d0,        
     &     9800.0d0,10210.0d0,10400.0d0,2*10830.0d0,10890.0d0,11170.0d0,        
     &    11490.0d0,11670.0d0,11770.0d0/
      data cli1/                                                                
     &     2900.0d0, 3020.0d0, 3080.0d0,   3140.0d0, 3180.0d0, 3260.0d0,        
     &     3400.0d0, 3480.0d0, 3600.0d0, 2*3740.0d0, 3820.0d0, 3960.0d0,        
     &     4020.0d0, 4060.0d0, 4160.0d0/
c on form 760
      data xmp/   
     & 10*600.0d0, 700.0d0, 17*800.0d0,3*900.0d0,17*930.0d0,las*930.d0/         

      namelist/va47/eldedt,eldeds,elder
      rt = 0.                                                                   
      statax = 0.
      taxinh=0d0
      taxinw=0d0
      taxh=0d0
      taxw=0d0
      mst = int(d(2))                                                        
c Option 79 shifts the state year. d(101) stays federal.
      lawyr=int(d(101))
      mask=int(extnd(49))
      call vaincome(d,c,lawyr,baseagi,fscale)
      vscale=fscale+abs(d(22))
      filingadj=0d0
      sep = 1                             
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c     AGI                                                                       
      agi=baseagi-d(22)
      if(law.lt.1984) then
         agi=agi+c(79)
         vscale=vscale+abs(c(79))
      endif
c 1999 Acts ch. 588 added the unemployment subtraction from 2000.
      if(law.lt.2000.and.law.ne.1989.and.c(78).ne.0d0) then
         agi=agi+c(78)
         vscale=vscale+abs(c(78))
      endif
c Former 58.1-322(B)(8). Restore the federal IRC 164(f)
c deduction included in AGI (law87, including option 87).
      if(in(law,1990,1993).and.lawyr.ge.1990) then
         seded=.5d0*c(175)
         if(in(lawyr,2011,2012)) seded=c(214)
         agi=agi+seded
         vscale=vscale+abs(seded)
      endif
      if(law.le.1987) then
         old=oldded(law)*d(9)
         if(law.eq.1987) old=old+oldded(law)*d(10)
         agi=agi-old
         vscale=vscale+abs(old)
      endif
c Two-earner deduction is an addition to federal AGI.
      if(in(law,1982,1986)) then
         agi=agi+c(32)
         vscale=vscale+abs(c(32))
      endif
      eldedt=0d0
      eldeds=0d0
      iaget=d(205)  
      iages=d(206)            
      ageclaim=law.le.1989.and.(iaget.ge.62.or.
     &   (mst.eq.2.and.iages.ge.62))
      if(law.le.1999) then
c nlaw restores the input removed by option 49. Use the same
c mask for the income calculation and its scale.
        i49=mask
        iyear=lawyr
        u=d
        if(i49.gt.0) u(i49)=0d0
        if(i49.eq.12) u(176)=0d0
        limited=.false.
        if(iyear.ge.2021) limited=c(226).gt.0d0
      endif
      if(law.eq.1989) then
        cash=0d0
        if(iyear.eq.2020.and.c(26).eq.0d0)
     &     cash=min(300d0/d(3),max(0d0,u(58)))
c Include unemployment in 1989 VAGI (1999 Acts ch. 588 starts in 2000).
        if(c(78).ne.0d0) agi=agi+c(78)
c Avoid adding then removing large amounts near credit limits.
c law79 saves income before Social Security in c(65). Later
c years include benefits in c(65), so use the components.
        if(c(79).ne.0d0.or.limited) then
           if(iyear.le.1986) then
              agi=c(65)-c(17)+c(6)+c(78)-d(22)
           else
c Recover the allowed loss using the same Form 461 group
c as law87 and law24. When Form 461 binds, total business
c income equals eblf(iyear,d) without loss cancellation.
              if(limited) then
                 business=eblf(iyear,d)+min(0d0,c(151))
              else
                 business=u(17)+u(211)+u(214)+u(212)+u(215)+c(8)
              endif
              agi=u(11)+c(4)+u(14)+u(20)+u(22)+u(23)+u(72)
     &           +c(6)+u(21)+u(24)+u(19)+u(224)
              agi=agi+business+c(78)-c(17)-cash-d(22)
           endif
        endif
      elseif(law.ge.1990.and..not.waive) then
c Restore taxable unemployment for the AFAGI test from 2004.
         call vaageded(d,law,baseagi+c(78),c(84),divinc,eldedt,
     &                 eldeds,filingadj)
      endif
      elder=eldedt+eldeds
      if(law.eq.1989.or.ageclaim) then
c Remove only the synthetic dividend still present in federal AGI.
         agi=agi-min(divinc,max(0d0,c(4)))
         filingagi=agi
      else
         filingagi=agi-divinc
      endif
      agi=agi-elder
c Keep the existing pre-age test for dependents from 2004.
      if(law.lt.2004.or.d(105).eq.0d0) then
         filingagi=filingagi-elder-filingadj
         vscale=vscale+abs(elder+filingadj)
      endif
c Standard Deductions                                                           
      if(law.le.1986) then                                                      
        stded = twn(.15*agi, 1300.d0/sep, 2000.d0/sep)                          
      else
        stded=vastded(d,c,law,sep)
      endif                      
c Va. Code 58.1-322.03(1), formerly 58-151.013(d). Rulings
c 82-92 and 89-225 require the federal election even when
c Virginia itemized deductions are less than the standard.
      xitded=0d0
      if(itemize) then
         stded=0d0
c Part B must use the same dividend-free return for both
c amounts, including any AGI-limited gifts and taxable benefits.
         agithd=filing(mstsurv(mst),271700.,326050.,298850.,
     &                 163025.)
         if(law.eq.2021)
     &      agithd=filing(mstsurv(mst),278450.,334150.,306300.,
     &                    167075.)
         if(in(law,1995,2009).or.in(law,2013,2017).or.
     &      law.ge.2019) then
            work=c
            if(divinc.gt.0d0.and.(c(34).gt.0d0.or.
     &         (law.ge.2019.and.c(2).gt.agithd))) then
               trial=d
               trial(12)=trial(12)-.001d0
               trial(176)=trial(12)
               call vaprobe(trial,lawyr,work)
            endif
            trial=d
            if(mask.gt.0) trial(mask)=0d0
            agiscale=fscale+abs(work(78))+abs(work(79))
            scale=agiscale+abs(work(23))+abs(trial(56))
     &         +abs(trial(66))
     &         +abs(work(97))
         endif
c Virginia removes only state and local income taxes, not elected
c federal general sales taxes (VA Tax Bulletin 05-1; VA Sch A line 18).
         vinc=d(50)
         if(c(208).gt.0d0.or.mask.eq.50) vinc=0d0
         if(law.le.2017) then
c c(24) is after federal section 68. Remove only the surviving
c share of income tax. c(34) includes the 2006-09 phase-down.
            tx=vinc
            if(in(law,1991,2009).or.in(law,2013,2017)) then
c Form 760 worksheet line 3. Federal c(35) already excludes
c medical, casualty and gambling losses and the investment
c interest allowed by Form 4952, which can be less than d(57).
               base=c(35)
               if(base.gt.0d0) then
                  frac=c(34)/base
c Form 760 worksheet, Part B (verified from 1995).
                  if(law.ge.1995.and.c(34).gt.0d0) then
                     denom=work(35)
                     scale=scale+abs(work(215))+abs(trial(51))
     &                    +abs(trial(54))
                     if(lawyr.eq.2009.or.lawyr.eq.2010)
     &                  scale=scale+abs(trial(55))
c Recover the phase threshold from the AGI-based reduction.
c At the 80% ceiling the ratio is independent of the threshold.
                     factor=1d0
                     if(in(lawyr,2006,2007)) factor=2d0/3d0
                     if(in(lawyr,2008,2009)) factor=1d0/3d0
c Retain the rate correction for pre-#457 builds. With double
c precision constants the multiplier is exactly one.
                     cut=min(.8d0*denom*factor,
     &                       work(34)*(.03d0/dble(.03)))
                     if(cut.lt..8d0*denom*factor)
     &                  scale=scale+abs(work(2)-cut/(.03d0*factor))
                     frac=0d0
                     if(denom.gt.0d0.and.cut.gt.0d0)
     &                  frac=vafrac(cut,denom,scale)
                  endif
                  tx=tx*(1d0-frac)
               endif
            endif
c Slot 30 retains full expenses for a prospective election
c even when this pass has not yet crossed the zero bracket.
            xitded=c(30)-vinc
            if(c(26).gt.0d0) xitded=min(c(24)-tx,xitded)
         elseif(law.eq.2018) then
c 2018 VA Sch A p. 2 assigns federal line 5e to property first.
            room=c(215)
            if(mask.ne.51) room=room-d(51)
            if(mask.ne.54) room=room-d(54)
            tx=min(vinc,max(0d0,room))
            xitded=c(30)-tx
         else
c From 2019 restore full property taxes (58.1-322.03(16)).
c VA Schedule A lines 5a and 18 cancel for income tax; elected
c sales tax stays on line 5a up to the Virginia SALT cap.
            vsales=0d0
            if(vinc.eq.0d0.and.c(208).gt.0d0)
     &         vsales=min(c(208),10000d0/sep)
            xitded=c(30)-c(215)+d(51)+d(54)+vsales
c Virginia's own limitation (58.1-301 B 5). The worksheet
c includes capped 5a separately, then removes its reduced share
c in Part B. Only line 11 rounds to three decimals.
            other=work(30)-work(215)+d(51)+d(54)+vsales
            other=max(0d0,other-work(20)-d(53)-work(236)-d(168))
            tx=min(vinc,10000d0/sep)
            base=other+tx
c The casualty deduction in work(30) has no separate result slot.
            casualty=max(0d0,trial(61)-100d0)
            casualty=max(0d0,casualty-.1d0*max(0d0,work(2)))
            if(lawyr.eq.2009) casualty=max(0d0,
     &         trial(61)-max(500d0,.1d0*work(2)))
            scale=scale+casualty
            scale=scale+abs(d(51))+abs(d(54))+abs(tx)+agithd
            tol=64d0*epsilon(1d0)*(agiscale+agithd)
            excess=max(0d0,work(2)-agithd)
            if(excess.gt.tol.and.base.gt.0d0) then
               cut=min(.8d0*base,.03d0*excess)
               frac=vafrac(cut,base,scale)
               xitded=xitded-max(0d0,cut-frac*tx)
            endif
         endif
         xitded=max(0d0,xitded)
      endif

c Va. Acts 1977 ch. 612, 1979 ch. 596 and 1982 ch. 633.
c Five times the allowed credit through 1981, then the federal
c expense base after age, dollar and per-spouse earnings limits.
      child=c(204)
c Former IRC 44A(b). The general credit (c(51)) has priority
c over care. law79 caps c(176) at tax before credits (c(52)).
      if(law.le.1981) then
         allowed=c(176)
         if(lawyr.le.1978)
     &      allowed=min(allowed,max(0d0,c(52)-c(51)))
         child=min(child,5d0*allowed)
      endif
      if(law.le.1978.and..not.itemize) child=0d0
      deduc=max(stded,xitded)+child
c Exemptions                                                                    
      aged=d(9)+d(10)
      if(waive) aged=0d0
c Virginia follows federal entitlement. A dependent could claim
c one self exemption through 1986. Leave d(7)=0 for later years.
c https://register.dls.virginia.gov/vol03/iss06/v03i06.pdf#page=54
c https://www.irs.gov/pub/irs-prior/f1040x--1988.pdf#page=2
      if(law.le.2004) then                                                      
       exemp = (d(7)+d(8)+aged)*xmp(law)                      
       if(law.le.1986.and.lawyr.le.1986.and.d(105).gt.0d0)
     &    exemp=exemp+xmp(law)
      else                                                                      
c A dependent's own $930 exemption is unverified. Keep d(7)=0.
       exemp = (d(7)+d(8))*xmp(law)+aged*800.               
      endif                                                                     

      ocred=0d0
      cred89=0d0
      if(law.eq.1989) then
c Count both original wages and both trial increments (mtr 11).
         wages=abs(x(11))+abs(x(12))+abs(d(85)-x(11))
     &      +abs(d(86)-x(12))
         if(i49.eq.11) wages=0d0
         profit=abs(d(17)-d(216))+abs(d(216))
         if(i49.eq.17) profit=0d0
         bus=abs(u(211))+abs(u(212))+abs(u(214))+abs(u(215))
         prop=abs(u(79))+abs(u(213))
c Option 89 also folds the primary's two amounts into otherprop.
         if(extnd(89).gt.0d0.and.i49.ne.79) prop=abs(u(213))
     &      +abs(d(79)-d(211)-d(212))+abs(d(211))+abs(d(212))
         prop=prop+abs(u(73))+abs(u(74))+abs(u(75))
     &      +abs(u(76))+abs(u(77))+abs(u(78))
         if(iyear.ge.1987.and.extnd(86).gt.0d0) prop=abs(u(142))
         otheramt=abs(u(21))
         if(limited) then
            profit=0d0
            bus=0d0
            prop=abs(business)
         endif
c law79 includes the four additional business fields twice.
         if(iyear.le.1986) bus=2d0*bus
c In 1981 interest and dividends share an exclusion.
         divscale=abs(c(4))+abs(u(14))
         if(iyear.eq.1981) then
            divamt=u(176)+u(177)
            if(divamt.le.0d0) divamt=u(12)
            divscale=abs(divamt)+abs(u(14))
            if(c(4).eq.0d0) divscale=0d0
         endif
c Keep offsetting gains separately until the loss limit binds.
c In law79 only half of a net long-term loss is deductible.
         gains=abs(u(68))+abs(u(70))
         if(iyear.ge.1997) gains=gains+abs(u(18))
         if(c(5).lt.0d0) then
            uncapped=c(5)
            if(iyear.le.1986.and.u(70).lt.0d0)
     &         uncapped=.5d0*(c(5)+min(0d0,u(68)))
            if(c(6).gt.uncapped) gains=abs(c(6))
         endif
         if(iyear.le.1986) gains=gains+abs(u(18))
c Each election adds its own subtraction to this scale.
         agiscale=wages+profit+bus+prop+divscale+gains+otheramt
     &      +abs(u(19))+abs(u(20))+abs(u(22))+abs(u(23))+abs(u(24))
     &      +abs(u(72))+abs(u(224))+abs(c(17))+abs(c(78))
     &      +cash+abs(d(22))
      endif
      tab(1,3)=most(law)
      agiw=0d0
      splitamt=0d0
      if(law.le.1999) then
         if(mst.eq.2.and.agi.gt.0d0) then
c 58.1-324 C 1. Split before individual age deductions. Move
c each owner's earnings and losses to their column, respecting
c the option 49 mask. Half the remainder stays with each spouse.
            total=agi+elder
            agiw=.5d0*(total-d(11))+d(86)
            if(i49.eq.11) agiw=.5d0*total
            bush=0d0
            busw=0d0
            if(i49.ne.17) then
               bush=d(17)-d(216)
               busw=d(216)
            endif
            busj=c(8)
            if(extnd(89).le.0d0) then
               if(i49.ne.211) bush=bush+d(211)
               if(i49.ne.212) bush=bush+d(212)
            else
               busj=busj+u(211)+u(212)
            endif
            if(i49.ne.214) busw=busw+d(214)
            if(i49.ne.215) busw=busw+d(215)
c Form 461 (2021+): allocate only allowed losses to each column.
c Use eblf for a single owner. Prorate multi-owner losses
c so disallowed amounts never enter splitamt.
            if(limited) then
               blossh=max(0d0,-bush)
               blossw=max(0d0,-busw)
               blossj=max(0d0,-busj)
               totloss=blossh+blossw+blossj
               if(totloss.gt.0d0) then
                  if(blossw.eq.0d0.and.blossj.eq.0d0) then
                     bush=eblf(iyear,d)-busw-busj
                  elseif(blossh.eq.0d0.and.blossj.eq.0d0) then
                     busw=eblf(iyear,d)-bush-busj
                  elseif(blossh.eq.0d0.and.blossw.eq.0d0) then
                     busj=eblf(iyear,d)-bush-busw
                  else
                     allowb=max(0d0,bush)+max(0d0,busw)
     &                  +max(0d0,busj)-eblf(iyear,d)
                     if(blossh.gt.0d0) bush=-allowb*(blossh/totloss)
                     if(blossw.gt.0d0) busw=-allowb*(blossw/totloss)
                     if(blossj.gt.0d0) busj=-allowb*(blossj/totloss)
                  endif
               endif
               splitamt=splitamt+abs(bush)+abs(busw)+abs(busj)
            endif
            agiw=agiw+.5d0*(busw-bush)
c IRC 164(f) (1990+): put each spouse's deductible SE tax
c in the same column as their profit.
c Virginia restored the deduction to income in 1990-93.
            if(iyear.ge.1990.and.extnd(87).le.0d0.and.
     &         .not.in(law,1990,1993)) then
               sedh=.5d0*c(209)
               sedw=.5d0*c(210)
               if(in(iyear,2011,2012)) then
                  hiseh=min(c(219),max(0d0,9d10-max(0d0,d(85))))
                  hisew=min(c(220),max(0d0,9d10-max(0d0,d(86))))
                  sedh=sedh+.096d0*max(0d0,c(209)-.029d0*hiseh)
                  sedw=sedw+.096d0*max(0d0,c(210)-.029d0*hisew)
               endif
               agiw=agiw+.5d0*(sedh-sedw)
               splitamt=splitamt+abs(sedh)+abs(sedw)
            endif
c 23 VAC 10-110-170 B 2. AGI splits taxable UI equally.
c Move half the difference to put it in the recipients' columns.
c c(78) is zero for fully excluded UI, including option 49=82.
            if((ageclaim.or.law.eq.1989).and.
     &         c(78).gt.0d0.and.d(82).gt.0d0) then
               uidiff=d(180)-x(35)
               if(iyear.eq.2009.or.iyear.eq.2020) then
c Split the unassigned gross benefits before applying IRC 85
c to each recipient. Limit exclusions to what AGI left out.
                  extra=.5d0*max(0d0,d(82)-(x(35)+d(180)))
                  uilim=2400d0
                  if(iyear.eq.2020) uilim=10200d0
                  exclp=min(x(35)+extra,uilim)
                  excls=min(d(180)+extra,uilim)
                  if(exclp+excls.gt.0d0) then
                     share=min(1d0,(d(82)-c(78))/(exclp+excls))
                     uidiff=uidiff+(exclp-excls)*share
                  endif
c Federal law87 assigns unnamed UI to the primary. If that
c excludes more, neither column can get more than the total.
                  uidiff=max(-c(78),min(c(78),uidiff))
               else
c The 1979-86 household exclusion has no per-recipient limit.
c Allocate the taxable fraction in proportion to gross UI.
                  uidiff=uidiff*(c(78)/d(82))
               endif
               agiw=agiw+.5d0*uidiff
            endif
            if(c(78).gt.0d0)
     &         splitamt=splitamt+max(0d0,d(82)-c(78))
         endif
      endif

      if(law.eq.1989) then
         prior=agi
         call va89tax(d,c,tab,deduc,agiw,agiscale,splitamt,
     &                u(20)+u(72),statax,cred89)
         vscale=vscale+abs(prior-agi)
      else
         if(ageclaim) then
c Start the age test from federal income before Virginia's
c age subtraction and two-earner addback. Restore taxable
c Social Security by recipient inside vaage.
            fagi=c(2)-c(79)-min(divinc,max(0d0,c(4)))
            fedw=0d0
            if(mst.eq.2) then
               fedw=agiw+.5d0*(fagi-agi)
c The age subtraction through 1987 belongs to its owner.
               if(law.le.1987) then
                  if(iaget.ge.65) agiw=agiw+.5d0*oldded(law)
                  if(iages.ge.65) agiw=agiw-.5d0*oldded(law)
               endif
            endif
            call vaage(d,c,law,fagi,fedw,ageh,agew,ssscale)
            ocred=ageh
         endif
         taxinc=max(0d0,agi-deduc-exemp)
         call look(tab,taxinc,4,n,statax,1d0,0d0,rt,d)
c Include the age modification (Form 760, line 9). Apply the
c filing exemption before computing credits and rebates.
c v41 reports the bracket on v36. srate reflects the exemption.
         if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then
            thresh=pby(ifile,vfile,6,law)
         elseif(mst.eq.2.or.(sep.eq.2.and.law.ge.1987)) then
            thresh=pby(ifile,vjoint,6,law)/sep
         else
c Before 1987 the separate test needs the absent spouse's income.
            thresh=0d0
         endif
         if(vaform(filingagi,law,d).lt.vaform(thresh,law,d)) statax=0d0
         if(mst.eq.2.and.law.le.1999.and.agi.gt.0d0) then
c Separate computations on one return (58.1-324 C 3-5).
c Keep personal and age exemptions with each spouse. With credits
c for age, share deductions by income and give the dependents to
c the primary filer.
            if(.not.ageclaim) then
c 23 VAC 10-110-170 B 2. Keep taxable UI with the recipient.
               if(c(78).gt.0d0.and.d(82).gt.0d0.and.uisplit) then
                  uidiff=(2d0*d(180)-d(82))*(c(78)/d(82))
                  agiw=agiw+.5d0*max(-c(78),min(c(78),uidiff))
               endif
            endif
            agih=total-agiw
c 1998 Form 760 line 31(c). Keep each age deduction in its column.
            dedw=deduc*twn(agiw/total,0d0,1d0)
            dedh=deduc-dedw
            exempw=xmp(law)
            if(iages.ge.65) exempw=2d0*xmp(law)
            exemph=exemp-exempw
            if(.not.ageclaim) then
c 58.1-324 C 3-5. The spouses divide these deductions and the
c dependents' exemptions as they agree. With one rate schedule the
c tax is least when both taxable incomes are as near as possible,
c if the deductions are at least one exemption.
               exemph=xmp(law)
               if(iaget.ge.65) exemph=2d0*xmp(law)
               pool=max(0d0,deduc+exemp-exemph-exempw)
               even=twn(.5d0*(pool+(agiw-eldeds-exempw)
     &                 -(agih-eldedt-exemph)),0d0,pool)
c Each dependent goes over whole, so try every number of them.
               dedw=even
               if(deduc.lt.xmp(law)) then
                  best=huge(1d0)
                  do k=0,nint((pool-deduc)/xmp(law))
                     part=twn(even,k*xmp(law),k*xmp(law)+deduc)
                     call look2(tab,max(0d0,agiw-eldeds-part-exempw),
     &                          4,n,taxw,1d0,0d0,rtw,d)
                     call look2(tab,max(0d0,agih-eldedt-exemph
     &                          -(pool-part)),4,n,taxh,1d0,0d0,rth,d)
                     if(taxh+taxw.lt.best) then
                        best=taxh+taxw
                        dedw=part
                     endif
                  enddo
               endif
               dedh=pool-dedw
            endif
            taxyw=max(0d0,agiw-eldeds-dedw-exempw)
            taxyh=max(0d0,agih-eldedt-dedh-exemph)
            if(ageclaim) then
               told=64d0*epsilon(1d0)*(vscale+splitamt+
     &              abs(deduc)+abs(exemp))
               if(taxyw.le.told) taxyw=0d0
               if(taxyh.le.told) taxyh=0d0
            endif
            call look2(tab,taxyh,4,n,taxh,1d0,0d0,rth,d)
            call look2(tab,taxyw,4,n,taxw,1d0,0d0,rtw,d)
            call pickrt(rt,rth,rtw,statax,taxh+taxw)
            statax=min(statax,taxh+taxw)
            if(ageclaim) then
               ocred=min(ageh,taxh)+min(agew,taxw)
               if(taxyw.eq.0d0) ocred=ageh
               if(taxyh.eq.0d0) ocred=agew
            endif
         endif
      endif

c CREDITS                                                                   
      taxbc=statax
      credit = 0.                                                               
      twocrd = 0.                                                               

c Spouse Tax Adjustment since 2000                                              
      if(law.ge.2000.and.taxinc.gt.3000.and.mst.eq.2) then                      
         call vaspouse(d,c,tab,agi,eldedt,eldeds,xmp(law),
     &                 taxinc,taxbc,twocrd,waive)
         statax=max(0d0,taxbc-twocrd)
      endif
c -- Energy credit for 1983-1986                                                
      encred = 0.                                                               
      if(law.ge.1983.and.law.le.1986) then                                      
        encred = min(d(38)*.6,1000.0d0)                                      
      endif                                                                     
      crlow = 0.                                                                
      earncr = 0.                                                               
c Credit for low income individuals since 2000                                  
      if(law.ge.2000) then  
         if(law.ge.2016) then
c In 2016 the increment varies with family size through eight.
            hymax=povertf(law,int(d(7)+d(8))-1)
         else
            hymax=cli(law)+(d(8)+d(7)-1)*cli1(law)
         endif
c The filing test already removed the synthetic dividend.
         if(vaform(filingagi,law,d).le.vaform(hymax,law,d))
     &      crlow=300d0*(d(8)+d(7))
      endif
      if(in(law,2006,2021)) then
         eicnot=0.20d0*c(59)
         eicref=0
      elseif(in(law,2022,2024)) then 
         eicnot=0.20d0*c(59)
         eicref=0.15d0*c(59)
      elseif(law.ge.2025) then 
         eicnot=0.20d0*c(59)
         eicref=0.20d0*c(59)
      else
         eicref=0
         eicnot=0
         credref=0
      endif
c Va. Code 58.1-339.8(D): claiming the age deduction or an $800
c age/blind exemption bars both CLI and the Virginia EITC. (B)(1)
c gives neither to a dependent.
      if(elder.gt.0.d0.or.aged.gt.0.d0.or.d(105).gt.0d0) then
         crlow = 0.d0
         eicnot = 0.d0
         eicref = 0.d0
      endif

c Schedule ADJ line 16 takes the larger credit, line 17 caps it at
c the tax after the spouse adjustment. earncr holds only the EITC.
      crednot=min(cred89+twocrd+ocred+encred,taxbc)
      due=taxbc-crednot
      earncr=0d0
      credref=0d0
      if(crlow.gt.eicnot.and.min(crlow,due).ge.eicref) then
         crednot=min(taxbc,crednot+crlow)
      elseif(min(eicnot,due).ge.eicref) then
         earncr=min(eicnot,due)
         crednot=crednot+eicnot
      else
         earncr=eicref
         credref=eicref
      endif
      rebate=varebate(law,mst,taxbc-crednot)
      crednot=min(taxbc,crednot+rebate)
      credit=crednot+credref
      statax = taxbc-credit

c The joint computation reads the original spouse wages even
c when option 49 suppresses combined wages in federal income.
      tscale=vscale+abs(exemp)+abs(child)+abs(credit)
      if(mst.eq.2.and.mask.eq.11.and.agi.gt.0d0)
     &   tscale=tscale+abs(d(85))+abs(d(86))

      if(int(extnd(30)).eq.147) write(*,va47)
      return                                                                    
      end                                                                       
  
      subroutine vatax(d,c,statax,law,lawyr)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),trial(255),work(255),saved(25)
      common/newshr/fed(255)
      common/calc/state(25)
      integer mask
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,itemize,spitem,ordinary
c Former IRC 63(e)(1)(A), (g)(3) and current 63(c)(6)(A).
c Option 51=2 on a separate return models an itemizing spouse.
c The default also tries d(4)=-1, but may choose the standard.
      spitem=int(extnd(51)).eq.2.and.
     &       (d(2).eq.3d0.or.d(2).eq.6d0)
      itemize=spitem.or.c(26).gt.0d0
c law79 (<=1986) and law87 (2001-02) already remove the .001
c dividend offset federally.
      iyear=int(d(101))
      divinc=eicdiv()
      if(iyear.le.1986.or.in(iyear,2001,2002)) divinc=0d0
      if(lawyr.gt.law) then
c Use the same state-year dollars as statax.
         iflate=lawyr
         if(int(extnd(21)).gt.1) iflate=int(extnd(21))
         divinc=divinc*xndxa(law)/xndxa(iflate)
      endif
      if(law.le.2021) then
         mask=int(extnd(49))
c A dependent earning the full zero bracket has no unused
c amount. Test the ordinary election even on that return.
         ordinary=.not.spitem.and.(d(105).eq.0d0.or.mask.eq.105
     &            .or.c(37).ge.c(3))
c An itemized Virginia payment can itself put Schedule A over
c the zero bracket on the next pass. Test that payment first.
         if(ordinary.and.in(iyear,1982,1986).and.
     &      d(4).eq.-1d0.and.extnd(91).ne.1d0.and.
     &      c(30).le.c(3)) itemize=.true.
         call vapick(d,c,statax,law,lawyr,itemize,tscale,divinc)
c A mandatory itemizer cannot switch to the standard election.
         if(spitem.or.(in(iyear,1977,1986).and..not.ordinary)) return
c In 1977-78 only itemizers deduct care. Lower Virginia tax
c can put federal deductions back below the zero bracket.
c Replay that tax through law79 to test the actual election.
c Keep the optional standard election only on an exact cycle.
c Option 91 requests the original fixed sequence of passes.
         if(law.le.1978.and.in(iyear,1977,1978).and.itemize
     &      .and.statax.lt.d(50).and.extnd(91).le.0d0) then
            trial=d
            paid=statax
            trial(50)=paid
            call nlaw(trial,iyear)
c law79 saves the total before testing the election in c(30).
            excess=vaexcess(trial,fed,iyear,fed(30),paid,
     &                      tscale,mask)
            if(fed(26).eq.0d0.or.excess.eq.0d0) then
c A floating point excess can leave the federal block itemized.
c Request the complete standard computation on the real inputs.
               trial=d
               trial(50)=statax
               trial(4)=-2d0
c Slot 4 in the private run is our override, not the input.
               opt49=extnd(49)
               if(mask.eq.4) extnd(49)=0d0
               call nlaw(trial,iyear)
               extnd(49)=opt49
               call vapick(trial,fed,statax,law,lawyr,.false.,
     &                     tscale,divinc)
               if(statax.eq.d(50)) then
                  c=fed
                  return
               endif
            endif
            call vapick(d,c,statax,law,lawyr,itemize,tscale,divinc)
c statax passes a copy of the original federal results in c.
            fed=c
         endif
c Former IRC 63(g)(2)-(3). Test the full expenses in slot 30
c including any increase in deductible state tax.
         if(itemize.and.in(iyear,1982,1986)) then
            paid=statax
            work=c
            trial=d
            change=paid-d(50)
            if(mask.eq.50) change=0d0
            total=work(30)+max(0d0,change)
            excess=vaexcess(trial,work,iyear,total,max(paid,d(50)),
     &                      tscale,mask)
            if(excess.eq.0d0) then
               call vapick(d,c,statax,law,lawyr,.false.,tscale,
     &                     divinc)
            elseif(d(4).eq.-1d0.and.extnd(91).le.0d0.and.
     &         mask.ne.50.and.statax.lt.d(50).and.
     &         vaexcess(trial,work,iyear,work(30)+change,paid,
     &                  tscale,mask).eq.0d0) then
c A forced trial can alternate across the bracket. Retain the
c original odd pass only if the lower payment reproduces the
c standard tax and the itemized computation repeats exactly.
               trial=d
               trial(50)=statax
               call nlaw(trial,iyear)
               call vapick(trial,fed,paid,law,lawyr,.true.,
     &                     tscale,divinc)
               excess=vaexcess(trial,fed,iyear,fed(30),trial(50),
     &                         tscale,mask)
               if(excess.eq.0d0.and.paid.eq.trial(50)) then
                  call vapick(trial,fed,statax,law,lawyr,.false.,
     &                        tscale,divinc)
                  if(statax.eq.d(50)) then
                     c=fed
                     return
                  endif
               endif
               call vapick(d,c,statax,law,lawyr,itemize,tscale,divinc)
               fed=c
            endif
         endif
      else
         call vapick(d,c,statax,law,lawyr,itemize,tscale,divinc)
      endif
      return
      end

      subroutine vatax22(d,c,statax,law,lawyr,itemize,divinc,waive)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      common/mrhc/mrh
      common/sttaxc/sttax
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,ylow,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxww
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,itemize,waive
      dimension d(255),c(255)                                           
      double precision tab(2,4)             
      dimension ixph(7),xphy(4,2022:last)
      dimension eicr(2022:last)
      namelist/va47/eldedt,eldeds,crlow,hymax,agi,x13,x14,x15,
     & x16a,x16b,x17

      data eicr/3*.15d0,.2d0/

c Schedule A instructions, Line 17 (Pease) thresholds by federal
c status: single, joint or QSS, head of household, separate
      data xphy/286600d0,343950d0,315300d0,171975d0,
     3 307400d0,368900d0,338150d0,184450d0,
     4 323650d0,388400d0,356000d0,194200d0,
     5 332700d0,399200d0,365950d0,199600d0/
c xphy column for mst 1-7 (6 = separate, 5 = QSS, 7 = HOH)
      data ixph/1,2,4,3,2,4,3/
                                                                                
      data tab /3000.d0,2.d0,5000.d0,3.d0,17000.d0,5.d0,1.e20,5.75d0/               

c on form 760
      rt = 0.                                                                   
      statax = 0.
      taxinh=0d0
      taxinw=0d0
      taxh=0d0
      taxw=0d0
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c     AGI                                                                       
      agi = c(2)-d(22)                                                  
      agi=agi-c(79)-c(78)
      call vaageded(d,law,c(2)-c(79),c(84),divinc,eldedt,
     &              eldeds,filingadj)
      aged=d(9)+d(10)
      if(waive) then
         eldedt=0d0
         eldeds=0d0
         aged=0d0
         filingadj=0d0
      endif
      elded=eldedt+eldeds
      agi=agi-elded
      filingagi=agi-divinc-filingadj

c Standard Deductions      
      if(itemize) then
         stded=0d0                                                     
      else
         stded=vastded(d,c,law,sep)
      endif                      

c Itemized Deductions
c VA Sch A lines 5a, 5b/5c, 18: SALT cap applies to line 5a (income
c or elected general sales tax), not property taxes; line 18 removes
c only state/local income tax, leaving elected sales tax deductible.
      if(itemize) then
c Revised 2025 Schedule A instructions, line 5a. Phase down
c the federal limit before halving it for separate filers.
         fedagi=cleanfagi(d,c)
         cap=saltlimf(law)
         if(law.ge.2025) cap=cap-.3d0*
     &      min(100000d0,max(0d0,fedagi-500000d0/sep))
         cap=cap/sep
         if(c(208).gt.0d0) then
            stx = min(c(208),cap)
            stxinc = 0d0
         else
            stx = min(d(50),cap)
            if(int(extnd(49)).eq.50) stx=0d0
            stxinc = stx
         endif
         xlin1 = stx+d(51)+d(54)+d(56)+d(66)+
     &        c(23)+c(97)
         casu = max(0.d0,d(61)-100.d0)
         agix = max(0.d0,agi)
         casu = max(0.d0,casu-0.1d0*agix)
c Schedule A line 9 is exempt from the overall limitation.
         xlin2 = casu+c(20)+d(53)+c(236)
c Lines 17-18. Income tax cancels except for its share of the
c overall reduction. Exempt expenses stay outside that ratio.
         xitded = xlin1+xlin2-stxinc
         agithd = xphy(ixph(mstsurv(mst)),law)
         xlin3 = xlin1-d(168)
         if(fedagi.gt.agithd.and.xlin3.gt.0d0) then
            xlin9=min(.8d0*xlin3,.03d0*(fedagi-agithd))
            scale=fedagi+agithd+xlin1+abs(d(168))
            xlin11=vafrac(xlin9,xlin3,scale)
            xitded=max(0d0,xitded-max(0d0,xlin9-xlin11*stxinc))
         endif
      endif

c Form 760 Schedule ADJ code 101 uses Form 2441 expenses after
c each spouse's earnings limit. Keep the 2022+ cap even when
c option 79 pairs Virginia law with the larger 2021 federal cap.
      child=min(c(204),3000d0*min(2,numlt(13,d)))
      if(sep.eq.2) child=0d0
      deduc=max(stded,xitded)+child

c Exemptions                                                                    
c A dependent's own $930 exemption is unverified. Keep d(7)=0.
      exemp = (d(7)+d(8))*930d0+aged*800d0               

c Taxable Income                                                                
      taxinc = max(0.0d0,agi - deduc - exemp)

c Calculation of State Tax                                                      
      call look(tab,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                  


c For dependents, add back the age deduction under our reading
c of 58.1-321(A)(1). Printed Form 760 line 9 tests income after it.
      if(d(105).gt.0d0) filingagi=agi+elded-divinc
      if(vaform(filingagi,law,d).lt.
     &   vaform(11950d0*max(1d0,d(7)),law,d)) statax=0d0

c CREDITS
      taxbc=statax

      credit = 0.                                                               
      twocrd = 0.                                                               

c Spouse Tax Adjustment since 2000 
      if(taxinc.gt.3000.and.mst.eq.2) then                      
         call vaspouse(d,c,tab,agi,eldedt,eldeds,930d0,
     &                 taxinc,taxbc,twocrd,waive)
         statax=max(0d0,taxbc-twocrd)
      endif

c Credit for low income individuals since 2000                                  
      crlow = 0.                                                                
      earncr = 0.                                                               
c Form 760, Schedule ADJ line 11 uses the HHS poverty guidelines.
      hymax=povertf(law,int(d(7)+d(8))-1)
      if(vaform(filingagi,law,d).le.vaform(hymax,law,d)) then
         x13=300.*(d(8)+d(7))
      else
         x13=0
      endif

c Va. Code 58.1-339.8(D): claiming the age deduction or an $800
c age/blind exemption bars both CLI and the Virginia EITC. (B)(1)
c gives neither to a dependent.
      if(elded.gt.0.d0.or.aged.gt.0.d0.or.d(105).gt.0d0) then
         crlow = 0.d0
         x13 = 0.d0
         x14 = 0.d0
      else
         x14 = c(59)
      endif
      x15=.2*x14
c Schedule ADJ line 16b: refundable 15% of federal EIC, 20% for
c 2025 (2025 Form 760 instr. p.31: "Line 16b Multiply Line 14 by 20%")
      x16b=eicr(law)*x14
c Line 17: the larger of lines 13 and 15 up to the tax, or line 16b.
c Only an earned income credit goes to earncr (v39).
      x16a=min(max(x13,x15),taxbc-twocrd)
      x17=max(x16a,x16b)
      if(x13.gt.x15.and.x16a.ge.x16b) then
         crlow=x17
      else
         earncr=x17
      endif
      encred=0
      ocred=0
      statax=statax-x17
      credit=x17+twocrd
c Use the requested state year so projections do not repeat a
c one-time rebate from the last year of the tax tables.
      rebate=varebate(lawyr,mst,statax)
      statax=statax-rebate
      if(int(extnd(30)).eq.147) write(*,va47)
      return                                                                    
      end                                                                       
