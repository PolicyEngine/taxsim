      subroutine detax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical form
      common/mrhc/mrh
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c Option 79 shifts state law only. The federal year determines
c the dividend in AGI and the limits on Schedule A deductions.
      iy=int(d(101))
      form=law.ge.2000.and.int(extnd(88)).eq.1.and.
     &     iy+int(extnd(79)).eq.law
      off=0d0
      fedagi=c(2)
      adjust=0d0
      if(.not.form) goto 10
      off=agimill(iy)
      fedagi=cleanfagi(d,c)
      if(fedagi.eq.c(2).and.law.lt.2023) goto 10

c Both the federal total and PIT-RSA include gifts. Reapply the
c caps without the dividend or its effect on taxable benefits.
c Law87 limits gifts before it takes the 2020 cash gift of Form 1040
c line 10b, c(235), off AGI.
      base=max(0d0,fedagi+c(235))
      fedold=max(0d0,c(2)+c(235))
      call stategifts(d,cash,asset)
      if(iy.le.2017) then
         asset=min(asset,.3d0*base)
         gifts=min(cash+asset,.5d0*base)
      else
         if(iy.eq.2020.or.iy.eq.2021) then
            call giftelect(base,cash,asset)
         else
            call giftlimit(base,cash,asset,pc1,pc2)
         endif
         gifts=cash+asset
      endif
c From 2023 pass PIT-RSA line 14 instead of a federal adjustment.
c Lines 11 and 12 round separately after applying the gift limits.
      if(law.ge.2023) then
         if(iy.le.2017) then
            cash=min(cash,gifts)
            asset=gifts-cash
         endif
         adjust=wdollar(max(0d0,cash-c(235)),d)
     &         +wdollar(asset,d)
         goto 10
      endif
      adjust=max(0d0,gifts-c(235))-max(0d0,c(23)-c(235))
c Schedule A medical floor (law87).
      if(mrh.eq.1.and.law.ge.2019.and.law.le.2023) goto 10
      expenses=0d0
      do i=47,49
         expenses=expenses+d(i)
      enddo
      floorpct=.075d0
      if(iy.ge.2013.and.iy.le.2016.and.d(9).lt.1d0)
     &   floorpct=.1d0
      adjust=adjust+max(0d0,expenses-floorpct*base)
     &   -max(0d0,expenses-floorpct*fedold)
c Through 2018 the federal total also supplies casualty losses.
      if(law.le.2018) then
         amount=d(61)-100d0
         if(iy.eq.2009) then
            adjust=adjust+max(0d0,d(61)-max(500d0,.1d0*base))
     &         -max(0d0,d(61)-max(500d0,.1d0*fedold))
         else
            adjust=adjust+max(0d0,amount-.1d0*base)
     &         -max(0d0,amount-.1d0*fedold)
         endif
      endif

   10 if(law.le.2023) then
         call detax77(d,c,statax,law,form,off,fedagi,adjust)
      else
         call detax24(d,c,statax,law,form,off,fedagi,adjust)
      endif
      end

c PIT-RSA lines 1-17. Add whole-dollar entries, including the
c separate taxes before line 5f. Keep option 30's 2023 inputs.
      double precision function dersa(d,c,agi,cap,gifts,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/mrhc/mrh
      taxes=wdollar(d(51),d)
      if(law.eq.2023.and.mrh.eq.1) then
         expenses=min(taxes,cap)+wdollar(d(54),d)
      else
         paid=wdollar(sum(d(47:49)),d)
         flooramt=wdollar(.075d0*wdollar(agi,d),d)
         taxes=taxes+wdollar(d(52),d)+wdollar(d(54),d)
     &              +wdollar(d(55),d)
         expenses=max(0d0,paid-flooramt)+wdollar(min(cap,taxes),d)
     &           +wdollar(d(53),d)
     &           +wdollar(max(0d0,d(61)-.1d0*agi),d)
      endif
      dersa=expenses+wdollar(d(56),d)+wdollar(c(236),d)+gifts
     &     +wdollar(d(66),d)+wdollar(d(34),d)
      end

      subroutine detax24(d,c,statax,law,form,off,fedagi,rsa14)
c energy efficiency rebate (d(38)) should probably be ignored.
c salt seems confused
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      common/comexe/isexe,agevars,depvars,ispuf
      logical itemize,form,isexe,agevars,depvars,ispuf
      
       namelist/de08/agi,agih,agiw,agip,agin,agit,agis,
     & x1t,x1s,x5,x7,x8t,x8s
     & taxinc,taxbc,ssbent,ssbens,
     & xitded,deduch,deducw,taxinh,taxinw,stath,statw,
     & sepcaft,sjntbc,eicnon,eicref,stataxnon,stataxref
      dimension d(255),c(255),vui(255)

      taxinh=0.
      taxinw=0.
      statw=1d20
      stath=1d20
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
c Pension exclusion
      pension=d(20)+d(72)
      bexp=d(9)+d(10)
      call penalloc(d,pension,55,x1t,x1s)
c PIT-RES line 6 counts net gains. A loss stays in federal AGI
c and cannot reduce the exclusion for other retirement income.
      x5=d(12)+d(14)+max(0d0,c(6))
      if(form) x5=x5-eicdiv()
      x5=x5/max(1d0,d(7))
      x7=12500
      if(d(205).lt.60) then 
         x8t=min(x1t,2000d0)
      else
         x6t=x1t+x5
         x8t=min(x6t,x7)
      endif
      if(d(206).lt.60) then 
         x8s=min(x1s,2000d0)
      else
         x6s=x1s+x5
         x8s=min(x6s,x7)
      endif
      penex=x8t+x8s

c Social Security Benefits
      call benalloc(d,c(79),55,ssbent,ssbens)
c PIT-RES line 7. Remove the Delaware refund before splitting
c joint income for the two separate columns.
      agi=c(2)
      agi=agi-d(22)
      call uiowned(d,c,vui)
c Option 79 keeps the federal year's exclusion per recipient.
      if(d(101).ge.2009d0.and.c(78).lt.d(82)) then
         call uitaxed(d,c,vui(82),vui(180))
      endif
      call splitagi(agi,0d0,0d0,vui,c,agip,agin)
      agit=agip-x8t-ssbent
      agis=agin-x8s-ssbens
c   AGI                     
      agi=agi-c(79)-penex
      call deage(d,d(205),d(206),agi,agit,agis,off)

c Standard Deduction                                                                
c 30 Del. C. 1108(a)(3) gives a dependent the single deduction.
      stded=3250d0*max(1d0,d(7))
c      if(int(d(2)).eq.4) stded=6500
      stded=stded+(bexp*2500.)                                               
c Itemized deductions                                                           
c On PIT-RSA omit Delaware income tax before applying the federal
c SALT limit. For 2024 the limit is $10,000. In 2025 it is
c $40,000 less 30% of MAGI over $500,000, with a $10,000 floor.
c Separate filers use a $250,000 threshold in 2025 and halve
c the resulting limit in both years.
c Gifts are limited as on the federal Schedule A.
      saltlm=10000d0
      if(law.ge.2025) then
         excess=max(0d0,fedagi-500000d0/sep)
         if(form.and.wcent(fedagi,d).le.500000d0/sep) excess=0d0
         saltlm=max(10000d0,40000d0-.3d0*excess)
      endif
      sttax = min(saltlm/sep,d(51)+d(52)+d(54)+d(55))
      gifts=max(0d0,giftded(d,c)-c(235))
c PIT-RSA line 16 counts other deductions outside the SALT cap.
      xitded = c(230)+sttax+d(66)
     & +d(56)+c(236)+d(53)+gifts+max(0d0,d(61)-.1d0*fedagi)
      xitded = xitded+d(34)
      if(form) xitded=dersa(d,c,fedagi,saltlm/sep,rsa14,law)
      deduc = max(stded,xitded)

c Taxable Income
      taxinc = max(0.0d0,agi-deduc)

c Tax
      yj=taxinc
c PIT-RES lines 12 and 13 round separately before subtraction.
      if(form) yj=max(0d0,wdollar(agi-off,d)-wdollar(deduc,d))
      taxinc=yj
      call delook(d,law,form,yj,sjntbc,rt)

c Personal Exemption Credit (part 1)
      pcr=110d0
      numd=d(8)
      if(d(105).gt.0d0.and.d(101).ge.2005d0) numd=0
      numt=1
c 30 Del. C. 1110(b)-(c) preserves the separate age credit.
      if(d(105).gt.0d0) numt=0
      if(d(205).ge.60d0) numt=numt+1
      nums=0
      if(int(d(7)).eq.2) nums=1
      if(d(206).ge.60d0) nums=2
      gcred=min(sjntbc,(numd+numt+nums)*pcr)

c PIT-RES lines 31-33. Limit care to tax left after line 27.
      care=min(3000d0,.5d0*c(53))
      if(form) care=dnint(rndup(care))
      chcr=min(care,sjntbc-gcred)
      taxbc=sjntbc
      statax=taxbc-gcred-chcr

c Line 34 compares refundable and nonrefundable EITC.
      eicref=.045d0*c(59)
      eicnon=.20d0*c(59)
      if(form) then
         eicref=dnint(rndup(eicref))
         eicnon=dnint(rndup(eicnon))
      endif

c Combined separate filing. Line 13 apportions joint expenses
c by each spouse's share of positive Delaware income.
      agih=max(0d0,agit-.5d0*off)
      agiw=max(0d0,agis-.5d0*off)
      sepcaft=0d0
      if(mst.eq.2) then
c Try both common methods after credits. On ties keep the
c previous choice. Without positive income there is no split.
         itemize=xitded.gt.stded.and.agih+agiw.gt.0d0
         bestsep=1d20
         do method=1,2
            if(method.eq.2.and.agih+agiw.le.0d0) exit
            if(itemize) then
               wth=agih
               wtw=agiw
c The form divides by its whole-dollar incomes.
               if(form) then
                  wth=wdollar(agih,d)
                  wtw=wdollar(agiw,d)
               endif
               if(wth+wtw.le.0d0) exit
               dh=xitded*wth/(wth+wtw)
               dw=xitded*wtw/(wth+wtw)
c Schedule RSA totals whole dollars, and the two columns add to it.
               if(form) then
                  dh=wdollar(wdollar(xitded,d)*wth/(wth+wtw),d)
                  dw=wdollar(xitded,d)-dh
               endif
            else
               dh=3250
               dw=3250
               if(d(205).ge.65) dh=dh+2500
               if(d(206).ge.65) dw=dw+2500
            endif
            baseh=max(0d0,agit-dh)
            basew=max(0d0,agis-dw)
            yh=baseh
            yw=basew
            if(form) then
               yh=max(0d0,wdollar(agih,d)-wdollar(dh,d))
               yw=max(0d0,wdollar(agiw,d)-wdollar(dw,d))
            endif
            call delook(d,law,form,yh,dueh,rth)
            call delook(d,law,form,yw,duew,rtw)
            call desep(yh,yw,dueh,duew,numt*pcr,nums*pcr,
     &                 numd,pcr,care,stats,sepcare,eicnon,
     &                 eicref,sepcap)
            separate=stats-max(eicref,sepcap)
c Keep the winning columns for the detailed report.
            if(separate.lt.bestsep.or.
     &         (separate.eq.bestsep.and.stats.lt.sepcaft)) then
               bestsep=separate
               bestcap=sepcap
               bestcare=sepcare
               bestrt=max(rth,rtw)
               taxinh=yh
               taxinw=yw
               stath=dueh
               statw=duew
               deduch=dh
               deducw=dw
               sepcaft=stats
            endif
            itemize=.not.itemize
         enddo
         due=statax-max(eicref,min(statax,eicnon))
         if(bestsep.lt.due.or.
     &      (bestsep.eq.due.and.sepcaft.lt.statax)) then
            eicnon=bestcap
            agi=agit+agis
            taxinc=taxinh+taxinw
            taxbc=stath+statw
            statax=sepcaft
            chcr=bestcare
            gcred=taxbc-statax-chcr
c Report the higher of the two elected brackets in either order.
            rt=bestrt
         endif
      endif
      eicnon=min(statax,eicnon)
      stataxnon=max(0d0,statax-eicnon)
      stataxref=statax-eicref
      if(stataxnon.lt.stataxref) then 
         earncr=eicnon
      else
         earncr=eicref
      endif
      statax=statax-earncr
      rebate=0.d0            
      if(int(extnd(30)).eq.108) write(*,de08)
      return                                                                    
      end                 

c 30 Del. C. 1106(b)(2), PIT-RES line 11. Test wages plus
c signed business profits. Line 10 already deducts the federal
c SE tax adjustment and the retirement exclusion.
      subroutine deage(d,tage,sage,agi,agit,agis,off)
      implicit double precision(a-h,o-z)
      dimension d(255)
      earnt=d(85)+d(17)-d(216)+d(211)+d(212)
      earns=d(86)+d(216)+d(214)+d(215)
      if(d(2).eq.2d0) then
         agi=agi-deageamt(min(tage,sage),earnt+earns,agi-off,2)
c Filing status 4 uses a separate worksheet in each column.
         agit=agit-deageamt(tage,earnt,agit-.5d0*off,1)
         agis=agis-deageamt(sage,earns,agis-.5d0*off,1)
      else
         agi=agi-deageamt(tage,earnt+earns,agi-off,1)
      endif
      return
      end

c Compare cents so the .001 dividend marker cannot disqualify
c a return at the line 10 limit. Line 12 can be negative.
      double precision function deageamt(age,earned,base,n)
      implicit double precision(a-h,o-z)
      deageamt=0d0
      if(age.ge.60d0.and.dnint(100d0*earned)/100d0.lt.2500d0*n
     &   .and.dnint(100d0*base)/100d0.le.10000d0*n)
     &   deageamt=2000d0*n
      end

c 30 Del. C. 1102(a)(10)-(14). Since 2000 only the rate above
c $60,000 varies. Keep the existing continuous schedules.
c With option 88 y is taxable income in whole dollars.
      subroutine delook(d,law,form,y,tax,rt)
      implicit double precision(a-h,o-z)
      dimension d(255),tab(2,7),tab14(3,7)
      logical form
      data tab/
     &  2000d0,0d0,  5000d0,2.2d0, 10000d0,3.9d0,
     & 20000d0,4.8d0, 25000d0,5.2d0, 60000d0,5.55d0,
     &    1d20,6.6d0/
      data tab14/
     &  2000d0,   0d0,    0d0,  5000d0, 2.2d0,    44d0,
     & 10000d0, 3.9d0,  129d0, 20000d0, 4.8d0,   219d0,
     & 25000d0, 5.2d0,  299d0, 60000d0,5.55d0, 386.5d0,
     &    1d20, 6.6d0,1016.5d0/

c PIT-RES pp. 4, 8. Below $60,000 use the middle of the table row.
c Projected years use the last schedule in constant dollars.
      base=y
      if(form.and.y.lt.60000d0) base=50*int(y/50d0)+25

      if(law.ge.2014.and.law.le.2023) then
         call tminus(tab14,7,base,tax,rt)
      else
         tab(2,7)=6.6d0
         if(law.le.2013) tab(2,7)=6.75d0
         if(law.le.2011) tab(2,7)=6.95d0
         if(law.le.2009) tab(2,7)=5.95d0
         call look(tab,base,7,n,tax,1d0,0d0,rt,d)
      endif
c PIT-RES p. 4. Round the tax from the table and the schedule.
      if(form) tax=dnint(tax)
      return
      end

c Combined separate PIT-RES, lines 27 and 31-33. Try each whole
c dependent split. Care can offset only the lower-income spouse's
c remaining tax. On equal incomes either column can take it.
      subroutine desep(y1,y2,t1,t2,p1,p2,ndep,pcr,care,net,used,
     &                 eicnon,eicref,sepcap)
      implicit double precision(a-h,o-z)
      double precision net
      net=t1+t2
      sepcap=0d0
      best=net
      used=0d0
c The form compares whole-dollar taxable incomes.
      whole1=dnint(rndup(y1))
      whole2=dnint(rndup(y2))
      do i=0,ndep
         a=max(0d0,t1-p1-i*pcr)
         b=max(0d0,t2-p2-(ndep-i)*pcr)
         avail=max(a,b)
         if(whole1.lt.whole2) avail=a
         if(whole2.lt.whole1) avail=b
         take=min(care,avail)
c The nonrefundable EITC is for the spouse with the higher taxable
c income, care for the other one. On equal incomes the larger balance
c after care can absorb it. Compare splits after line 34.
         if(whole1.gt.whole2) then
            cap=min(eicnon,a)
         elseif(whole2.gt.whole1) then
            cap=min(eicnon,b)
         elseif(avail.eq.a) then
            cap=min(eicnon,max(a-take,b))
         else
            cap=min(eicnon,max(a,b-take))
         endif
c With equal incomes try care against the smaller balance too.
         if(whole1.eq.whole2.and.eicnon.gt.0d0) then
            other=min(care,a,b)
            altcap=min(eicnon,max(a,b))
            if(other+altcap.gt.take+max(eicref,cap)) then
               take=other
               cap=altcap
            endif
         endif
         due=a+b-take-max(eicref,cap)
         if(due.lt.best.or.(due.eq.best.and.a+b-take.lt.net)) then
            best=due
            sepcap=cap
            net=a+b-take
            used=take
         endif
      enddo
      return
      end
