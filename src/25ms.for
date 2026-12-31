      subroutine mstax77(d,c,statax,law,repair)
c 2024 rates https://www.dor.ms.gov/individual/tax-rates
c guessed xmp,old,aif13                        
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mrhc/mrh
      common/msoption/saved49
      common/times/zitem,ptax,txrate,h                                          
      common/xcom/x(55)
      common/dindiv/raw(255)
      common/mtrstep/fdiff,mtr
      dimension d(255),c(255)                            
c All updates from instructions               
      dimension xmp(1977:last,2),old(1977:last),dep(1977:last)                  
      dimension aif92(1991:2012),aif13(2013:2025)                               
      dimension tab77(2,2),tab83(2,3),tab18(2,4),tab19(2,4)                     
      dimension tab20(2,4),tab21(2,4),tab22(2,3),tab23(2,2,2023:2024)                                
      dimension tab25(2,2,2025:last)
      integer sep                                                               
      double precision msuipay
      logical in,fix,overcent,adjust,repair,sefix,uiopen,keepse,msclear
      data aif92/                                                               
     &        1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,         
     &      1.212d0,  1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,         
     &      1.395d0,  1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0,         
     &      1.668d0,2*1.6955d0, 1.7365d0/                                       
      data aif13/
     & 1.0d0,1.0168d0,1.033d0,1.0376d0,1.046d0,7*0.0d0,las*0.d0/               
c Filing Status and Exemptions from form 80-100
      data xmp/
     & 2* 4500.0d0,2*5250.0d0,44*6000.0d0,las*6000.d0,                             
     & 2* 6500.0d0,2*8000.0d0,17*9500.0d0,10000.0d0,11000.0d0,          
     &        25*12000.0d0,las*12000.d0/                                                     
      data old/   2*750.0d0, 46*1500.0d0,las*1500.d0/
c Additional Exemptions from form 80-100                                       
      data dep/   2*750.0d0, 46*1500.0d0,las*1500.d0/                                       
      data tab77/  5000.0d0, 3.0d0,    1.e20, 4.0d0/                            
      data tab83/  5000.0d0, 3.0d0,10000.0d0, 4.0d0,1.e20, 5.0d0/               
      data tab18/  1000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab19/  2000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab20/  3000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab21/  4000.0d0, 0.0d0, 5000.0d0, 3.0d0,10000.d0, 4.0d0,            
     & 1.e20, 5.0d0/                                                            
      data tab22/  5000.0d0, 0.0d0, 10000.d0, 4.0d0, 1.e20, 5.0d0/              
      data tab23/ 10000d0,0d0,1d20,5.0d0, 10000d0,0d0,1d20,4.7d0/
c Schedule of Tax Computation in form 80-100
      data tab25/10000d0,0d0, 1d20,4.4d0/
                                                                                
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2012)                                           
     &  phas92=100000.*aif92(law)/sep                                           
      if(law.ge.2013)                                                           
     & phas92 = aif13(law)*250000*filing(mst,1.,1.2,1.1,.6)                     
c AGI                                                                           
c Form 80-105 first allows SE tax in 2017. Reverse the deduction
c taken in the federal year before applying the state percentage.
      iyr=int(d(101))
      halfse=.5d0*c(175)
c Section 164(f) first applied in federal year 1990.
      if(iyr.lt.1990) halfse=0d0
      if(in(iyr,2011,2012)) halfse=c(214)
c Notice 80-19-001 allows current losses without the federal cap.
      agi=c(2)-c(226)+divexc(d,c,law)+halfse
c Returns to correct. Decide from the inputs, which a marginal rate
c run leaves alone, so both runs decide the same way. The law
c that taxed benefits and unemployment pay hasn't been read for the
c early years. Dependents get no standard deduction through 1979 and
c no pension exclusion through 1993. There one fault can offset
c another, except that the law of 1981 counted too much interest.
      i49=msomit(iyr,saved49)
c Wage and unemployment components leave the total in place.
c They cannot create a gift deduction in 1977-78.
      fix=repair.and.(msclear(i49).or.iyr.eq.1981.or.
     &    (law.le.1978.and.any(i49.eq.[68,85,86,180])))
      if(law.le.1983.and.law.ne.iyr.and.i49.ne.82.and.
     &   max(x(21),x(35)+x(36)).gt.0d0) fix=.false.
      if(law.ne.1981) then
        if(law.le.1983.and.i49.ne.91.and.x(20).gt.0d0) fix=.false.
        if(d(105).gt.0d0.and.(law.le.1979.or.
     &     (law.le.1993.and.i49.ne.20.and.x(19).gt.0d0)))
     &     fix=.false.
      endif
      if(law.le.1978) then
c raw has the gifts even when tcalc hides them from a federal
c standard deduction. Take out the step of a marginal rate run.
        gifts=sum(raw(58:60))
        if(in(i49,58,59)) gifts=gifts-raw(i49)
        if(in(mtr,58,60).and.mtr.ne.i49) gifts=gifts-fdiff
c The federal standard deduction hides expenses. Option 51 can set
c it, and it can save the minimum tax on large untaxed gains.
        if(iyr.lt.1977.or.int(extnd(51)).eq.1) fix=.false.
        if(iyr.le.1978) then
          untaxd=.6d0
          if(iyr.eq.1977) untaxd=.5d0
          gain=min(x(16),x(15)+x(16))
          if(i49.eq.68) gain=x(16)
          if(i49.eq.70) gain=0d0
          if(overcent(untaxd*gain,5d3/sep)) fix=.false.
        else
c In 1979-82 it can also save the minimum tax on large interest.
          if(iyr.gt.1986.or.gifts.gt.0d0.or.
     &       (i49.ne.66.and.x(25).ne.0d0).or.
     &       (i49.ne.51.and.x(24).ne.0d0).or.
     &       (i49.ne.56.and.x(27).ne.0d0)) fix=.false.
        endif
      endif
c Select the federal exclusion on cross-year interest returns.
c For 1977-78 check the gift cap below before changing income.
      adjust=fix.and.law.ne.iyr.and.
     &       (law.eq.1981.or.iyr.eq.1981)
      twoern=0d0
      if(in(iyr,1982,1986)) twoern=c(32)
      change=0d0
      if(adjust.or.(fix.and.law.le.1978)) then
c divexc restores gross dividends including the CSV marker.
        change=divexc(d,c,iyr)-divexc(d,c,law)
     &         -eicdiv()/stflate(d)+twoern
      endif
      if(law.gt.1978) agi=agi+change
      if(law.eq.2017) agi = agi - .17*c(175)                               
      if(law.eq.2018) agi = agi - .34*c(175)                               
      if(law.ge.2019) agi = agi - .5*c(175)                                
c Generally, retirement income, pensions, annuities are not subject to MS Income
c if recipient has met the retirement plan requirements.                        
c Early distributions are not considered retirement income and may be subject to
c mstax has already removed any omitted pension.
      retiry=d(20)+d(72)
      if(law.le.1989) then                                                      
        agi=agi-min(retiry,5000.*d(7))                                       
      else if(law.ge.1990.and.law.le.1993) then                                 
        agi=agi-min(retiry,6000.*d(7))                                       
      else if(law.ge.1994) then                                                 
        agi=agi-retiry                                                          
      endif                  
      if(law.le.1978) agi=agi+d(62)-d(23)+d(26)                        
      if(law.le.1979) agi=agi+c(12)+c(14)+d(30)                    
      agi = agi - d(22)                                                      
      if(law.ge.1982.and.law.le.1986) agi=agi+c(32)                        
c SS benefits and pensions are not taxable in MS                                
      if(law.ge.1984) then                                                      
         agi=agi-c(79)                                                     
      else                                                                      
         agi = agi + (d(91)-c(79))                                      
      endif                                                                     
c Form 80-105 has no adjustment for federal line 10b gifts.
      agi=agi+c(235)
c Count gross unemployment from state year 2007.
      agi=agi+msuipay(iyr,law,i49,d,c)
c Compare gifts and the limit in cents before computing deductions.
      if(law.le.1978.and.fix) then
        cap=wcent(.2d0*max(0d0,agi+change),d)
        adjust=.not.overcent(gifts,cap)
        if(adjust) agi=agi+change
      endif
c Keep the comparison return and unresolved 1977-78 gift cases.
c In other years a missing two-earner add-back can offset SE.
      sefix=iyr.lt.1990.and.c(175).gt.0d0.and..not.adjust
c Preserve unresolved omissions and the offset for missing 1981
c interest when another state year still excludes it.
      keepse=.not.msclear(i49).or.
     &       (iyr.eq.1981.and.law.ne.1981.and..not.adjust)
c The marginal run's extra cent is no second income.
      if(sefix.and.(law.le.1978.or.(overcent(twoern-.1d0*fdiff,
     &   0d0).and..not.in(law,1982,1986).and.i49.ne.17))) then
         agi=agi+.5d0*c(175)
         sefix=.false.
      endif
c Exemptions
      if(mst.ne.1) then                                                         
        exemp = xmp(law,2)                                                      
        if(mst.eq.4.or.mst.eq.7)exemp = 8000.                                   
      else                                                                      
        exemp = xmp(law,1)                                                      
      endif                                                                     
c Miss. Code 27-7-21(d): head of family gets $8,000 in 1979-80
c and $9,500 thereafter, plus dependents beyond the first.
c From 1981, $8,000 plus $1,500 for every dependent is equivalent.
      depnum=d(8)
      if(in(law,1979,1980).and.(mst.eq.4.or.mst.eq.7))
     &   depnum=max(0d0,depnum-1d0)
      exemp = exemp+depnum*dep(law)+(d(9)+d(10))*old(law)
      if(sep.eq.2) exemp = exemp/2                                              
c Standard deduction                                                            
      txp = d(7)                                                             
      if(law.le.1978)stded = min(750.*txp,.15*max(0.0d0,agi))                   
      if(law.eq.1979)stded = min(1500.*txp,.15*max(0.0d0,agi))                  
      if(law.ge.1980)then                                                       
        stded = 2300.d0                                                         
        if(mst.ne.1) stded = 3400.d0/sep                                        
        if(law.eq.1998.and.(mst.eq.2.or.sep.eq.2)) stded = 4200.d0/sep          
        if(law.ge.1999.and.(mst.eq.2.or.sep.eq.2)) stded = 4600.d0/sep          
      endif          

c Only the comparison cases above keep the itemizer add-back.
c The standard trial hides the expenses. Count them there too, so
c the choice between the two trials doesn't move.
      given=sum(raw(51:61))+raw(63)+raw(66)
      if(any(i49.eq.[51,56,58,59,66])) given=given-raw(i49)
      if(keepse.and.sefix.and.law.le.1991.and.d(50).gt.0d0.and.
     &   max(c(30),d(50)+given).gt.stded) then
         agi=agi+.5d0*c(175)
         sefix=.false.
      endif
      if(sefix) agi=agi-eicdiv()/stflate(d)
c Itemized Deduction                                                            
c State Income Taxes have not been deductible on MS itemized deductions Sched   
c since 1992                                                                    
      if(law.le.1991) then                                                      
        xitded = c(30)                                                     
      elseif(law.ge.2021.or.(law.ge.2018.and.d(254).eq.1)) then
         xitded=amsitm(d,c,law,dble(sep))
      else
        xitded = max(0.d0,c(30)-d(50))                                  
        if(overcent(agi,phas92).and.c(30).gt.0.and.law.le.2017)
     &   xitded = max(0.d0,c(30)-c(34) -                              
     &   (d(50) - d(50)*c(34)/c(30)))
c In 1982-86 law79 keeps nonitemizers' gifts outside c(30).
         if(d(254).eq.1.and.in(int(d(101)),1982,1986))
     &      xitded=xitded+giftded(d,c)
      endif
      if(law.le.1978) then                                                      
        taxded = d(55)+d(52)                                              
        contri=sum(d(58:60))-.2d0*max(0d0,agi)
        if(adjust) contri=max(0d0,sum(d(58:60))-cap)
        edical=c(20)-max(d(47)+d(48)+d(49)-2000d0,0d0)
        xitded=max(0d0,xitded-taxded-contri-edical)
      endif
c Tax Calculation                                                               
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999.and.d(254).eq.0) xitded=0
      deduc=max(stded,xitded)                                                   
      taxinc=max(agi-deduc-exemp,0.0d0)                                         
      if(law.le.1982)                                                            
     &call look(tab77,taxinc,2,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.ge.1983.and.law.le.2017)                                           
     &call look(tab83,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2018)                                                           
     &call look(tab18,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2019)                                                           
     &call look(tab19,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2020)                                                           
     &call look(tab20,taxinc,4,n,statax,1.d0,0.0d0,rt,d)                     
      if(law.eq.2021)                                                           
     &call look(tab21,taxinc,4,n,statax,1.d0,0.0d0,rt,d)
      if(law.eq.2022)                                                           
     &call look(tab22,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      if(in(law,2023,2024)) then                                                            
         call look(tab23(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2025) then 
         call look(tab25(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      endif                   
      if(mst.eq.2.and.agi.gt.0) then                                            
c Adjust the federal deduction to Mississippi's percentage.
c Before 1990 splitagi now takes nothing off either column.
         seh=0d0
         ses=0d0
c Keep the unresolved pre-1990 comparison returns above.
         if(law.lt.2019.and.(iyr.ge.1990.or.adjust.or.sefix)) then
            undo=.5d0
            if(law.eq.2017) undo=.33d0
            if(law.eq.2018) undo=.16d0
            seh=undo*c(209)
            ses=undo*c(210)
c As in splitagi, 2011 and 2012 have their own amounts.
            if(in(iyr,2011,2012)) then
c Option 79 may still allow a partial state deduction.
               seh=c(251)-(0.5d0-undo)*c(209)
               ses=c(252)-(0.5d0-undo)*c(210)
            endif
         endif
         if(iyr.lt.1990.and..not.uiopen(d)) then
c Also preserve the comparison returns above where the half-tax
c add-back offsets another adjustment.
            seh=seh-.5d0*c(209)
            ses=ses-.5d0*c(210)
         endif
         d20=d(20)
         d72=d(72)
c Form 80-100 keeps each spouse's income in that spouse's column.
c Give splitagi only the retirement amounts left in state AGI.
         c79=c(79)
         if(law.ge.1984) c(79)=0d0
         d(20)=0d0
         d(72)=0d0
         if(law.le.1989) d(20)=max(0d0,retiry-5d3*d(7))
         if(in(law,1990,1993)) d(20)=max(0d0,retiry-6d3*d(7))
         d82=d(82)
         d180=d(180)
         if(adjust.and.law.lt.2007.and.d82.gt.0d0) then
            d(180)=d(180)*c(78)/d(82)
            d(82)=c(78)
         endif
         call splitagi(agi,-seh,-ses,d,c,agih,agiw)
         d(82)=d82
         d(180)=d180
         c(79)=c79
         d(20)=d20
         d(72)=d72
c ms allows optimal assignment of exemp
         call optalloc(exemp+deduc,agih,agiw,xmpdedh,xmpdedw)
         taxyh = max(agih-xmpdedh,0.0d0)                                        
         taxyw = max(agiw-xmpdedw,0.0d0)
         if(in(law,1977,1982)) then
            call look2(tab77,taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab77,taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.ge.1983.and.law.le.2017) then                              
            call look2(tab83,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab83,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2018) then                                              
            call look2(tab18,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab18,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2019) then                                              
            call look2(tab19,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab19,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2020) then                                              
            call look2(tab20,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab20,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2021) then                                              
            call look2(tab21,taxyh,4,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab21,taxyw,4,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(law.eq.2022) then                                              
            call look2(tab22,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab22,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(in(law,2023,2024)) then                                              
            call look2(tab23(1,1,law),taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab23(1,1,law),taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         elseif(law.ge.2025) then 
            call look2(tab25(1,1,law),taxyh,2,n,taxh,1d00,0d0,rth,d)
            call look2(tab25(1,1,law),taxyw,2,n,taxw,1d00,0d0,rtw,d)
         endif
         call pickrt(rt,rth,rtw,statax,taxh+taxw)
         statax = min(statax,taxh+taxw)                                         
      endif
c Keep half cents through the split, then round each output once.
      if(adjust.or.sefix) then
         agi=wcent(agi,d)
         taxinc=wcent(taxinc,d)
      endif
      if(sefix.and.statax.gt.0d0) statax=rndup(statax)
      taxbc=statax                                                                     
      if(law.ge.2023.and.
     & .not.overcent(cleanfagi(d,c),50000d0)) then
         chcr=.25d0*c(53)
      else
         chcr=0d0
      endif
      crdnon=min(taxbc,chcr)
      statax=statax-crdnon
      credit=crdnon
      rebate=0.d0
      return                                                                    
      end                                                                       
c Test the original input before the marginal run adds a cent
c or the CSV reader adds its dividend marker.
      integer function msomit(iyr,saved49)
      implicit double precision(a-h,o-z)
      common/xcom/x(55)
      msomit=int(saved49)
c A federal omission of one spouse's share leaves the total
c intact. Keep the ordinary state adjustments as well as the split.
      if(msomit.eq.216) msomit=0
      if(x(4).eq.2.and.any(msomit.eq.[85,86,180])) msomit=0
      if(iyr.ne.1981) return
      if(msomit.eq.12.and.x(13).eq.0d0) msomit=0
      if(msomit.eq.14.and.x(14).eq.0d0) msomit=0
      if(msomit.eq.82.and.max(x(21),x(35)+x(36)).eq.0d0)
     &   msomit=0
      if(msomit.eq.180.and.x(36).eq.0d0) msomit=0
      end

c Restore only the federal exclusion. Option 49 can omit the
c entire payment. Keep the existing 2020 state adjustment once.
      double precision function msuipay(iyr,law,i49,d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      msuipay=0d0
      if(law.ge.2007.and.i49.ne.82) msuipay=d(82)-c(78)
      end

      logical function msclear(i)
c These omissions are reflected in the state inputs below.
      msclear=any(i.eq.[0,11,12,14,17,20,51,56,58,59,66,70,72,82,91,
     &                  211,212,213,214,215])
      end

      subroutine mstax(data,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension data(255),d(255),c(255)
      common/msoption/saved49
      common/calc/st(25)
      dimension corrected(25),without(255)
      logical overcent,msclear
c nlaw restores the omitted amount. Keep it out of the Schedule A
c worksheet, federal exclusion add-backs and both spouses' columns.
c Slot 216 splits the total in 17. Slot 180 splits the total in 82.
      d=data
      i=int(saved49)
      if(i.ne.0.and.msclear(i)) d(i)=0d0
      if(i.eq.11) d(85:86)=0d0
      if(i.eq.17) d(216)=0d0
      if(i.eq.82) d(180)=0d0
      if(law.le.2021) then
         call mstax77(d,c,statax,law,.true.)
c For self-employed itemizers the old excess income can offset
c the deduction of state tax. Keep the old return only when it
c is closer if Mississippi did not allow that deduction.
         if(law.le.1978.and.c(175).gt.0d0.and.d(50).gt.0d0
     &      .and.st(6).gt.st(5)) then
            corrected=st
            call mstax77(d,c,prior,law,.false.)
            if(overcent(prior,statax)) then
               without=c
               without(30)=max(0d0,c(30)-d(50))
               call mstax77(d,without,full,law,.true.)
               if(abs(full-prior).lt.abs(full-statax)) then
                  call mstax77(d,c,statax,law,.false.)
                  return
               endif
            endif
            st=corrected
         endif
      else
         call mstax22(d,c,statax,law)
      endif
      return
      end
      subroutine mstax22(d,c,statax,law)          
c 2024 rates https://www.dor.ms.gov/individual/tax-rates
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxyh,taxyw,taxh,taxw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/mrhc/mrh
      common/msoption/saved49
      common/mtrstep/fdiff,mtr
      common/times/zitem,ptax,txrate,h                                          
      namelist/ms25cmb/agih,agiw,taxyh,taxyw,taxh,taxw,
     & exch,excw,dedxmph,dedxmpw
      dimension d(255),c(255)                            
c All updates from instructions               
      dimension tab22(2,3),tab23(2,2,2023:2024)                                
      dimension tab25(2,2,2025:last)
      integer sep                                                               
      double precision msuipay
      logical in,overcent,sefix,uiopen,interest
    

      data tab22/  5000.0d0, 0.0d0, 10000.d0, 4.0d0, 1.e20, 5.0d0/              
      data tab23/ 10000d0,0d0,1d20,5.0d0, 10000d0,0d0,1d20,4.7d0/

c Schedule of Tax Computation in form 80-100
      data tab25/10000d0,0d0, 1d20,4.4d0/
                                                                                
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c AGI                                                                           
c Form 80-105 takes the full current loss (Notice 80-19-001).
      agi=c(2)-c(226)+divexc(d,c,law)-d(22)
      agi=agi-d(20)
      agi=agi-d(72)
      agi=agi-c(79)
      iyr=int(d(101))
c In 1981 federal AGI left out interest and dividends together.
      i49=msomit(iyr,saved49)
      agi=agi+msuipay(iyr,law,i49,d,c)
      interest=iyr.eq.1981
      if(interest)
     &   agi=agi+d(14)-eicdiv()/stflate(d)
c Mississippi allows half even if federal AGI predates 164(f).
c Leave the offsetting two-earner deduction unresolved.
      sefix=iyr.lt.1990.and.c(175).gt.0d0
      if(in(iyr,1982,1986).and.overcent(c(32)-.1d0*fdiff,0d0))
     &   sefix=.false.
      if(sefix) then
         agi=agi-.5d0*c(175)
         if(.not.interest)
     &      agi=agi-eicdiv()/stflate(d)
      endif
c Option 79 can pair 2020's line 10b gift with a later state year.
      agi=agi+c(235)
c Option 79 can pair a 2011-12 federal return with the 50% limit.
      if(in(int(d(101)),2011,2012)) agi=agi+c(214)-.5d0*c(175)
      d20=d(20)
      d72=d(72)
      d(20)=0
      d(72)=0
c Like pensions, excluded Social Security belongs in neither column.
      c79=c(79)
      c(79)=0d0
c Form 80-105 deducts half in each column even when option 79
c pairs this state return with a federal year before 1990.
      if(iyr.lt.1990.and..not.uiopen(d)) then
         call splitagi(agi,.5d0*c(209),.5d0*c(210),d,c,agih,agiw)
      else
         call splitagi(agi,0d0,0d0,d,c,agih,agiw)
      endif
      c(79)=c79
      d(20)=d20
      d(72)=d72

c Generally, retirement income, pensions, annuities are not subject to MS Income
c if recipient has met the retirement plan requirements.                        
c Early distributions are not considered retirement income and may be subject to
c SS benefits and pensions are not taxable in MS                                

c Exemptions                                                                    
      if(mst.eq.2) then                                                         
         exemp = 12000 
      elseif(mst.eq.4.or.mst.eq.7) then
         exemp = 8000.                                   
      else                                                                      
         exemp = 6000                                                     
      endif                                                                     
      exemp = exemp+1500d0*(d(8)+d(9)+d(10))/sep            

c Standard deduction                                                            
      txp = d(7)                                                             
      stded = 2300.d0                                                         
      if(mst.ne.1) stded = 3400.d0/sep                                        
      if(mst.eq.2.or.sep.eq.2) stded = 4600.d0/sep          

c Itemized Deduction                                                            
      xitded=amsitm(d,c,law,dble(sep))

c Tax Calculation                                                               
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
      deduc=max(stded,xitded)                                                   
      taxinc=max(agi-deduc-exemp,0.0d0)                                         
      if(law.eq.2022) then                                                           
         call look(tab22,taxinc,3,n,statax,1.d0,0.0d0,rt,d)                     
      elseif(in(law,2023,2024)) then                                                            
         call look(tab23(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      elseif(law.ge.2025) then 
         call look(tab25(1,1,law),taxinc,2,n,statax,1d0,0d0,rt,d)
      endif                   
      if(mst.eq.2.and.agi.gt.0) then                                            
c ms allows optimal assignment of exemp
         exch=max(0d0,agih-5000)
         excw=max(0d0,agiw-5000)
         dedxmph=min(deduc+exemp,exch)
         dedxmpw=max(0d0,deduc+exemp-exch)
         taxyh = max(agih-dedxmph,0.0d0)                                        
         taxyw = max(agiw-dedxmpw,0.0d0)
         call dedalloc(agih,agiw,deduc+exemp,taxyh,taxyw)
         if(law.eq.2022) then                                              
            call look2(tab22,taxyh,3,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab22,taxyw,3,n,taxw,1.0d00,0.0d0,rtw,d)
         else if(in(law,2023,2024)) then                                              
            call look2(tab23(1,1,law),taxyh,2,n,taxh,1.0d00,0.0d0,rth,d)
            call look2(tab23(1,1,law),taxyw,2,n,taxw,1.0d00,0.0d0,rtw,d)
         elseif(law.ge.2025) then 
            call look2(tab25(1,1,law),taxyh,2,n,taxh,1d00,0d0,rth,d)
            call look2(tab25(1,1,law),taxyw,2,n,taxw,1d00,0d0,rtw,d)
         endif
         call pickrt(rt,rth,rtw,statax,taxh+taxw)
         statax = min(statax,taxh+taxw)         
         if(int(extnd(30)).eq.125) write(*,ms25cmb)                                
      endif
      if(sefix) then
         agi=wcent(agi,d)
         taxinc=wcent(taxinc,d)
      endif
      if(sefix.and.statax.gt.0d0) statax=rndup(statax)
      taxbc=statax                             
      chcr=0                                        
      if(law.ge.2023.and.
     & .not.overcent(cleanfagi(d,c),50000d0)) then
         chcr=.25d0*c(53)
      else
         chcr=0d0
      endif
      crdnon=min(taxbc,chcr)
      statax=statax-crdnon
      credit=crdnon
      rebate=0.d0
      return                                                                    
      end                                                                       

      double precision function amsitm(d,c,law,sep)
c Form 80-108 tells a filer with the federal standard deduction to
c use the federal Schedule A as a worksheet. Line 3b removes state
c income tax before the limit on the other taxes.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      agi=max(0d0,cleanfagi(d,c))
      cap=saltlimf(law)
c From 2025 the limit falls by 30% of AGI over $500,000.
      if(law.ge.2025) cap=cap
     &   -30000d0*twn((agi-500000d0/sep)/100000d0,0d0,1d0)
      amsitm=max(0d0,sum(d(47:49))-.075d0*agi)
     &   +min(cap/sep,d(51)+d(54))+d(56)+c(236)+d(53)
     &   +giftded(d,c)+max(0d0,d(61)-100d0-.1d0*agi)+d(66)
      end
