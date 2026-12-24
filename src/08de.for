        subroutine detax(d,c,statax,law)
        implicit double precision(a-h,o-z)
        dimension d(255),c(255)
        if(law.le.2023) then 
           call detax77(d,c,statax,law)
        elseif(law.ge.2024) then 
           call detax24(d,c,statax,law)
        endif
        return 
        end

        subroutine detax24(d,c,statax,law)                                  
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
      logical form,isexe,agevars,depvars,ispuf
      
       namelist/de08/agi,agih,agiw,agip,agin,agit,agis,
     & x1t,x1s,x5,x7,x8t,x8s
     & taxinc,taxbc,ssbent,ssbens,
     & xitded,deduch,deducw,taxinh,taxinw,stath,statw,
     & sepcaft,sjntbc,eicnon,eicref,stataxnon,stataxref
      dimension d(255),c(255)

      taxinh=0.
      taxinw=0.
      statw=1d20
      stath=1d20
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
c With option 88 the PIT-RES in whole dollars applies (delook).
c off is the $.001 dividend that taxsim.for adds, still in AGI.
      form=int(extnd(88)).eq.1.and.
     &     int(d(101))+int(extnd(79)).eq.law
      off=0d0
      if(form) off=agimill(int(d(101)))

c Pension exclusion
      pension=d(20)+d(72)
      bexp=d(9)+d(10)
      call penalloc(d,pension,55,x1t,x1s)
c PIT-RES line 6 counts net gains. A loss stays in federal AGI
c and cannot reduce the exclusion for other retirement income.
      x5=d(12)+d(14)+max(0d0,c(6))
      if(form.and..not.ispuf) x5=x5-.001d0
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
      call penalloc(d,c(79),55,ssbent,ssbens)
c PIT-RES line 7. Remove the Delaware refund before splitting
c joint income for the two separate columns.
      agi=c(2)
      if(int(extnd(49)).ne.22) agi=agi-d(22)
      call splitagi(agi,0d0,0d0,d,c,agip,agin)
      agit=agip-x8t-ssbent
      agis=agin-x8s-ssbens
c   AGI                     
      agi=agi-c(79)-penex
      call deage(d,d(205),d(206),agi,agit,agis)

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
      if(law.ge.2025) saltlm=max(10000d0,40000d0-.3d0*max(0d0,
     &   c(2)-500000d0/sep))
      sttax = min(saltlm/sep,d(51)+d(52)+d(54)+d(55))
      gifts=max(0d0,giftded(d,c)-c(235))
      xitded = c(230)+sttax
     & +d(56)+c(236)+d(53)+gifts+max(0d0,d(61)-.1d0*c(2))
      xitded = xitded+d(34)
      deduc = max(stded,xitded)

c Taxable Income
      taxinc = max(0.0d0,agi-deduc)

c Tax
      yj=taxinc
      if(form) yj=wdollar(max(0d0,taxinc-off),d)
      call delook(d,law,form,yj,sjntbc,rt)

c Personal Exemption Credit (part 1)
      pcr=110d0
      numd=d(8)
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

c Combined separate filing. Line 13 apportions joint expenses
c by each spouse's share of positive Delaware income.
      agih=max(0d0,agit-.5d0*off)
      agiw=max(0d0,agis-.5d0*off)
      sepcaft=0d0
      if(mst.eq.2) then
         if(xitded.gt.stded.and.agih+agiw.gt.0d0) then
            deduch=xitded*agih/(agih+agiw)
            deducw=xitded*agiw/(agih+agiw)
         else
            deduch=3250
            deducw=3250
            if(d(205).ge.65) deduch=deduch+2500
            if(d(206).ge.65) deducw=deducw+2500
         endif
         taxinh=max(0d0,agit-deduch)
         taxinw=max(0d0,agis-deducw)
         yh=taxinh
         yw=taxinw
         if(form) then
            yh=wdollar(max(0d0,taxinh-.5d0*off),d)
            yw=wdollar(max(0d0,taxinw-.5d0*off),d)
         endif
         call delook(d,law,form,yh,stath,rth)
         call delook(d,law,form,yw,statw,rtw)
         call desep(yh,yw,stath,statw,numt*pcr,nums*pcr,
     &              numd,pcr,care,sepcaft,sepcare)
         if(sepcaft.lt.statax) then
            agi=agit+agis
            taxinc=taxinh+taxinw
            taxbc=stath+statw
            statax=sepcaft
            chcr=sepcare
            gcred=taxbc-statax-chcr
c Report the higher of the two elected brackets in either order.
            rt=max(rth,rtw)
         endif
      endif
c Line 34 compares refundable and nonrefundable EITC.
      eicref=.045d0*c(59)
      eicnon=.20d0*c(59)
      if(form) then
         eicref=dnint(rndup(eicref))
         eicnon=dnint(rndup(eicnon))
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
      subroutine deage(d,tage,sage,agi,agit,agis)
      implicit double precision(a-h,o-z)
      dimension d(255)
      earnt=d(85)+d(17)-d(216)+d(211)+d(212)
      earns=d(86)+d(216)+d(214)+d(215)
      if(d(2).eq.2d0) then
         agi=agi-deageamt(min(tage,sage),earnt+earns,agi,2)
c Filing status 4 uses a separate worksheet in each column.
         agit=agit-deageamt(tage,earnt,agit,1)
         agis=agis-deageamt(sage,earns,agis,1)
      else
         agi=agi-deageamt(tage,earnt+earns,agi,1)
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
      subroutine desep(y1,y2,t1,t2,p1,p2,ndep,pcr,care,net,used)
      implicit double precision(a-h,o-z)
      double precision net
      net=t1+t2
      used=0d0
      do i=0,ndep
         a=max(0d0,t1-p1-i*pcr)
         b=max(0d0,t2-p2-(ndep-i)*pcr)
         avail=max(a,b)
         if(y1.lt.y2) avail=a
         if(y2.lt.y1) avail=b
         take=min(care,avail)
         if(a+b-take.lt.net) then
            net=a+b-take
            used=take
         endif
      enddo
      return
      end
