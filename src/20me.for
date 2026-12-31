

      subroutine metax77(d,c,statax,law,beforeSS,basetol,stol,tis)
c 2024 from https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf
c guessed xmp,child,xitd,pended
      implicit double precision (A-H,O-Z)        
      parameter (last=2025,las=1)                               
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer txp,sep                                                           
      logical in,eicunder25,older
      dimension d(255),c(255)
      dimension xmp(1977:last),hylim(1977:1994,2),child(1977:last)
      dimension eicr(2000:last),expense(8)
      dimension tab(2,8),xitmax(2013:2021),tab77(2,8)
      double precision meitem,medepcredit,meunits,metrade,merelief
      double precision, parameter :: err=64d0*epsilon(1d0)
      dimension pended(2000:last),sft(1:3,2016:last),sfcr(1:4,2016:last)        
      double precision iratax
      dimension ptfcp(2014:last),ptbase(3,2017:2021)
      dimension ptfca(0:2,2014:last),ptfcd(2014:last)
      double precision nmsta(2,3)                          
      namelist/me20/agi,stded,xitded,deduc,exemp,
     &  y1t,y1s,y2,y3,y4,y5t,y5s,
     &  crdnon,chcrn,encred,eicnon,xmpcrd,depnon,
     &  refcrd,eldcr,chcrr,stfc,ptfc,eicref,depref,base,
     &  pent,pens
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
c 36 MRSA 5219-KK(1)(A), (A-1). Index each limit separately.
      data ptbase/
     7 2000,2600,3200,
     8 2050,2650,3250,
     9 2050,2650,3300,
     & 2100,2700,3350,
     1 2100,2750,3400/

      data ptfca/
     4  600.d0, 900.d0,.5d0,   600.d0,900.d0,.5d0,
     6  600.d0, 900.d0,.5d0,   600.d0,900.d0,.5d0,
     8  750.d0,1200.d0,1.d0,  750.d0,1200.d0,1.d0,
     &  750.d0,1200.d0,1.d0, 1000.d0,1500.d0,1.d0,
     2 1000.d0,1500.d0,1.d0, 1000d0,1500d0,1d0,
     4 1000.d0,2000.d0,1.d0, 1000d0,2000.d0,1d0/
      data ptfcp/6*.06d0,2*.05d0,3*.04d0,las*.04d0/
      data ptfcd/4*2.d0,7*1.d0,las*1d0/
      data eicr/
     & 3*.05d0,3*.0492d0,3*.05d0,2*.04d0,9*.05d0,.12d0,.2d0,.25d0,           
     3 .25d0,.25d0,las*.25/
c Sales Tax Fairness income limits from tables in PTFC/STFC instructions.
c               s        hoh      joint
      data sft/20000.d0,30000.d0,40000.d0,                                      
     7         20050.d0,30100.d0,40100.d0,                                      
     8         20350.d0,30550.d0,40750.d0,                                      
     9         20750.d0,31100.d0,41500.d0,                                      
     &         21100.d0,31650.d0,42200.d0,                                      
     1         21350.d0,32000.d0,42700.d0,
     2         21850.d0,32800.d0,43700.d0,
     3         23300d0,34950d0,46600d0,
     4         24750d0,37100d0,49500d0,
     5         25450d0,38200d0,50950d0/
c                 s      1dep   2dep   3+deps                                      
      data sfcr/  100.d0,140.d0,160.d0,180.d0,                                  
     7            125.d0,175.d0,200.d0,225.d0,                                  
     8            125.d0,175.d0,200.d0,225.d0,                                  
     9            125.d0,175.d0,200.d0,225.d0,                                  
     &            125.d0,180.d0,205.d0,230.d0,                                  
     1            130.d0,180.d0,205.d0,235.d0,
     2            130.d0,185.d0,210.d0,240.d0,                                  
     3            140.d0,200.d0,225.d0,255.d0,
     4            150d0,210d0,240d0,270d0,
     5            155d0,215d0,250d0,280d0/                                  
c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/14*6000.d0,8*10000.d0,25000d0,30000d0,45864d0,
     5 48216d0/ 

c Schedule 2, line 5. Later caps are in metax22.
      data xitmax/27500,27950,28350,28450,28600,29050,
     &            29550,30050,30400/

      data tab77/2000.d0,1.d0,4000.d0,2.d0,6000.d0,4.d0,8000.d0,6.d0,           
     & 10000.d0,7.d0,15000.d0,8.d0,25000.d0,9.d0,1.e20,10.d0/                   
      data xmp/                                                                
     7        1000,1200,9*1000,0,2000,2050,6*2100,
     7        2150,2400,2750,13*2850,
     4        5*0.d0,4150.d0,4200.d0,2*4300.d0,4450.d0,4700d0,5000d0,
     5        5150/
c    *** missing values for 85, 86 and 89: guessed                              
c PL 1981 ch. 538 applies the first increase to 1980 income.
      data hylim/4500d0,2*5000d0,5600d0,4*6200d0,
     & 3*7400d0,7*0d0,5000d0,2*6000d0,6700d0,
     & 4*7400d0,3*9200d0,7*0d0/
      data child/
     & 9*.15d0,.16d0,.2d0,15*.25d0,3*.215d0,18*.25d0,.25d0,
     5 .25d0/                 
c Section 5113 gives survivors joint rates and deductions.
      mst=mstsurv(int(d(2)))
      sep = 1                                                                   
      credit=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      txp=int(twn(d(7),1.0d0,2.0d0))                                         
c zero bracket amount for itemized deductions; 1988 law                         
      rt=0.                                                                     
c AGI                                                                           
      tol=basetol+err*abs(c(79))
      agi=c(2)
      if(law.ge.1984) agi=beforeSS
      if(law.ge.1979)agi=agi-d(22)
      workded=0d0
      if(law.ge.1981) workded=xjobs(d,law)
      agi=agi-workded
c fed and maine have different div and int exclusions in 1981                   
      if(law.eq.1981) then                                                      
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
        iexyr=int(d(101))
        if(int(extnd(49)).eq.14) iexyr=law
        agi=agi+divexc(d,c,iexyr)
c PL 1981 c. 463, Part C. Each individual gets the exclusion.
        agi=agi-min(d(12),100d0*txp)
      endif     
             
c Social Security benefits are not taxable in Maine                             
c New in 2000 : Pension Benefits Income Deduction up to $6000                   
c for taxpayer and his spouse; 2014+ up to $10000        
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens)
      if(d(205).lt.0.and.d(9).lt.1) then 
         y1t=0
      else
         y1t=min(10000d0,pent)
      endif
      if(d(206).lt.0.and.d(9).lt.2) then 
         y1s=0
      else
         y1s=min(10000d0,pens)
      endif
      y2=0d0
      if(law.ge.2000) y2=pended(law)
      y3=d(91)/max(1d0,d(7))
      y4=max(0d0,y2-y3)
      y5t=min(y1t,y4)
      y5s=min(y1s,y4)
      if(law.ge.2000)  then 
         agi=agi-y5s-y5t
      endif                                             

      agitol=basetol+err*(abs(y5t)+abs(y5s)+abs(workded))
      if(law.ge.1979.and.int(extnd(49)).eq.22)
     &   agitol=agitol+err*abs(d(22))
c divexc restores interest and dividends even after omission.
      if(law.eq.1981) then
         agitol=agitol+err*abs(d(12))
         if(int(extnd(49)).eq.14) agitol=agitol+err*abs(d(14))
      endif
c Standard Deductions and Exemptions                                            
      if(law.le.1982) then                                                      
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
         stded=twn(.16*agi,1700.0d0,2400.0d0)                                   
        else                                                                    
         stded=twn(.16*agi,2100.0d0/sep,2800.0d0/sep)                           
        endif                                                                   
      else if(law.ge.1983.and.law.le.1987) then                                 
        if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) then                               
           stded=twn(.16*agi,1700.0d0,2500.0d0)                                   
        else if(mst.eq.2.or.mst.eq.5) then                                      
c PL 1985 c. 535, sec. 15. See the 1986-87 schedules.
           cap=2900d0
           if(law.eq.1984) cap=3000d0
           if(law.ge.1985) cap=3100d0
           stded=twn(.16d0*agi,2100d0,cap)
        elseif(mst.eq.3.or.mst.eq.6) then                                       
           stded=twn(.16*agi,1100.0d0,1400.0d0)                                   
        endif                                                                   
      else if(law.eq.1988) then                                                 
c in 1988 only, the standard deduction is a credit                              
      stded=0.                                                                
      else
         call mestandard(d,c,law,mst,sep,stded)
      endif
c  no income taxes from ANY jurisdiction are allowed as itemized deds           
c  eventually decided not to subtract d(55)                                  
c Itemized Deductions                                                           
      if(c(26).gt.0.and.c(30).gt.0.d0) then                           
c In 1987-2017 slot 215 is Schedule A's income or sales tax
c after option 49. Earlier returns can deduct both separately.
         statit=d(50)
         if(in(int(d(101)),1987,2017)) statit=c(215)
         if(law.le.2012) then
            xitded=max(0d0,c(24)-statit)
c PL 1987 c. 819, sec. 7. Subtract the standard amount
c available before the federal itemization election.
            if(law.eq.1988) xitded=max(0d0,xitded-c(177))
         elseif(law.ge.2018) then
            xitded=meitem(d,c,xitmax(law),int(extnd(49)))
         else
c Schedule 2 line 2a. Federal law87 lines 565-570,623 use
c deduc1 less d(57) and d(168). In 2013-17 busint cancels
c d(57), persin and xmov are zero. Keep otheritem, charity
c and miscellaneous deductions. Skip restored option 49 inputs.
            if(c(34).gt.0d0) then
               iomit=int(extnd(49))
               expense=(/c(23),statit,d(56),c(97),d(66),
     &                   d(51),d(54),-d(168)/)
               if(iomit.eq.51) expense(6)=0d0
               if(iomit.eq.54) expense(7)=0d0
               if(iomit.eq.168) expense(8)=0d0
               subject=sum(expense)
               sharetol=err*sum(abs(expense))
               if(subject.gt.sharetol) then
                  share=statit/subject
c Only the exact worksheet rounds the share to four decimals.
                  if(int(extnd(88)).eq.1) then
                     scaled=10000d0*statit/subject
                     half=aint(scaled)+.5d0
                     if(abs(10000d0*statit-half*subject)
     &                  .le.10000d0*sharetol) scaled=half
                     share=anint(scaled)/10000d0
                  endif
                  statit=max(0d0,statit-share*c(34))
               endif
            endif
            xitded=min(xitmax(law),max(0d0,c(24)-statit))
         endif
         deduc = max(stded,xitded)                                                
      else                                                                      
         deduc = stded                                                            
      endif                     
c  Exemptions                                                                   
c PL 1987 c. 504, secs. 11-12, and c. 772, sec. 37.
c Maine kept an exemption per age or blindness box. Through
c 1986 federal c(68) already includes those boxes (option 79).
      if(law.le.2012) then                                                      
         excount=c(68)
         if(law.le.1987.and.d(101).ge.1987)
     &      excount=excount+d(9)+d(10)
         exemp=excount*xmp(law)
      else if(law.ge.2013.and.law.le.2017) then                                 
         exemp=c(83)
         if(int(d(101)).ne.law) then
c Section 5126 uses IRC 151 as in effect for the Maine year.
c Keep federal exemptions and AGI, including option adjustments.
            exemp=c(68)*exem(law)
            if(mst.eq.2.and.c(68).gt.0d0)
     &         exemp=max(0d0,exemp-extnd(74)*exem(law))
            if(extnd(14).eq.1d0.or.d(105).gt.0d0) exemp=0d0
            if(extnd(14).ne.2d0) then
               if(law.eq.2013) threshold=
     &            filing(mst,250000.,300000.,275000.,150000.)
               if(law.eq.2014) threshold=
     &            filing(mst,254200.,305050.,279650.,152525.)
               if(law.eq.2015) threshold=
     &            filing(mst,258250.,309900.,284050.,154950.)
               if(law.eq.2016) threshold=
     &            filing(mst,259400.,311300.,285350.,155650.)
               if(law.eq.2017) threshold=
     &            filing(mst,261500.,313800.,287650.,156900.)
               steps=ceil(min(50d0,meunits(c(2)-threshold,2500d0/sep,
     &                               tol)))
               exemp=exemp*max(0d0,1d0-steps*.02d0)
            endif
         endif
      else if(in(law,2018,last)) then                                                 
         exemp = xmp(law)*txp     
         if(d(105).gt.0.d0) exemp = 0.d0 
      else
         exemp=0d0                                    
      endif                                                                     

      if(law.ge.2016) call mephase(law,mst,sep,agi,deduc,exemp)
      taxinc=max(0d0,agi-deduc-exemp)
      taxtol=agitol+err*(abs(deduc)+abs(exemp))
c PL 1987 c. 504, sec. 8. Maine taxable income is zero
c through the federal filing floor. Section 5125 adjusts
c the itemized amount for Maine.
      if(law.eq.1987) then
         fedfloor=c(3)+c(83)
         if(c(26).gt.0d0) fedfloor=xitded+c(83)
         if(agi-fedfloor.le.agitol+err*abs(fedfloor)) taxinc=0d0
      endif                                                                     
      if(law.le.1983) then
          tab=tab77
          if(law.eq.1978) then                                                  
             tab(2,3) = 3.5                                                     
             tab(2,7) = 9.1                                                     
          else if(law.ge.1979.and.law.le.1982) then                             
             tab(2,3) = 3.                                                      
             tab(2,7) = 9.2                                                     
          else if(law.eq.1983) then                                             
             tab(2,3) = 3.                                                      
             tab(2,4) = 5.85                                                    
             tab(2,5) = 6.85                                                    
             tab(2,6) = 7.96                                                    
             tab(2,7) = 9.16                                                    
          endif
         texp=filing(mst,1.,2.,1.5,1.)
c PL 1977 c. 686 first gives heads a schedule in 1978.
         if(law.eq.1977) texp=filing(mst,1.,2.,1.,1.)
c LOOK compares directly. At a lower bound, clamp only the
c lookup excess to zero. Test in dollars before status scaling.
         tinc=taxinc/texp
         do i=1,7
            if(taxinc-texp*tab(1,i).lt.-taxtol) exit
            tinc=max(tinc,tab(1,i))
         enddo
         call look(tab,tinc,8,n,stat,1d0,0d0,rt,d)
         statax=stat*texp
      else
         call meschedule(law,mst,taxinc,rt,statax,taxtol)
      endif
c ---------------------------------------------------                           
c    Extra Tax                                                                  
      amt=0.                                                                    
c PL 1977 c. 424, section 5203. Form 4625 is an add-on,
c separate from both the regular tax and the general credit.
      if(in(law,1977,1978).and.in(int(d(101)),1977,1978)) then
         amt=.15d0*c(63)
      elseif(law.le.1985) then
         if(c(70).gt.0d0) amt=.15d0*max(0d0,c(70)-c(28))
      elseif(law.le.2011.and.extnd(50).le.0d0) then
         amt=max(0d0,meminimum()-statax)
      endif
      iratax=0.0d0                                                              
      if(law.ge.1986)iratax=.15*d(42)                                        
      statax=statax+amt+iratax                                                  
      taxbc = statax
c  Credits                                                                      
c The Maine EITC is nonrefundable 2000-2015 and 2016+ refundable                
c 36 M.R.S. 5219-S(1). In 2020 the childless rate is 25%.
c In 2021 all filers use 20%. Either spouse aged 18-24 can use
c the federal amount before the age test in both years.
      earncr=0d0
      if(law.ge.2000) then
         eicrate=eicr(law)
         if(law.eq.2020.and.d(225).eq.0d0) eicrate=.25d0
         fedeic=c(59)
         if(law.ge.2020.and.eicunder25(d,18)) fedeic=c(188)
         earncr=eicrate*fedeic
      endif
      depcrd=medepcredit(d,law,mst,agi,agitol)
      ctc=depcrd
c PL 1977 c. 686, sec. 11 and PL 1987 c. 504, sec. 32.
c Take 20% of the federal credit received, capped at Maine tax.
      eldcr=0d0
      if(in(law,1978,2015)) eldcr=.2d0*c(240)
c  Energy System Credit                                                         
      encred=0.                                                                 
      if(law.ge.1979.and.law.le.1988)encred=min(d(38)*1.3,100.0d0)           
c Child Care Credit (up to $500 refundable)                                     
c Section 5218 uses care allowed on this federal trial. Option
c 79 shifts the Maine schedule only. In law79 c(53) is tentative.
      if(in(int(d(101)),1977,1983)) then
c Form 1040 through 1983 puts the general credit (1977-78),
c Schedule R and political gifts first.
         room=c(52)-c(51)-c(240)-c(57)
         chcr=child(law)*min(c(53),max(0d0,room))
      elseif(in(int(d(101)),1984,1986)) then
c Care comes first, so law79's limit to tax is enough.
         chcr=child(law)*c(176)
      elseif(law.eq.2021) then
         chcr=child(law)*c(176)
c         chcr=child(law)*c(81)
      else
         chcr=child(law)*c(53)            
c         chcr=child(law)*c(81)            
      endif
c refundable part                                                               
      chcrr = min(500.0d0,chcr)                                                 
c PL 1977 c. 424 and PL 1987 c. 504, sec. 32 stop the credit at
c zero tax. PL 1999 c. 401, NNN-5 and NNN-8 allow refunds from 2001.
      if(in(law,1977,2000)) chcrr=0d0
c non-refundable part                                                           
      chcrn = chcr - chcrr      
      credit = eldcr + encred + chcrn + depcrd
       if(law.ge.2000.and.law.le.2015) credit = credit + earncr

c Property tax credit                                                           
      pcred=0.                                                                  
c 36 MRSA chs. 901 and 907 use tax on the homestead.
c The standard trial saves the payment outside Schedule A.
      paid51=d51
      if(int(extnd(49)).eq.51) paid51=0d0
      ptax=max(paid51,.25*d(160))
c Sections 6103 and 6111 count dependents and either spouse.
      if(law.le.1988) then
        older=max(d(205),d(206)).ge.62d0
        if(d(8).gt.0) txp=2
c Maine AGI plus the items in PL 1971 ch. 503, sec. 6103(5), and
c PL 1987 ch. 516, sec. 6201(9). Alimony counts, dividends left
c out of AGI don't, and a net capital loss counts up to its limit.
c Business losses and the two-earner deduction lower AGI too.
        divtax=c(4)
        if(int(d(101)).ge.1987) divtax=max(0d0,c(4)-.001d0)
c In federal 1981 c(4) also holds the interest that d(159) counts.
        if(int(d(101)).eq.1981.and.int(extnd(49)).ne.14)
     &    divtax=c(4)-d(14)
        if(law.eq.1981)
     &    divtax=max(0d0,d(12)-.001d0-100d0*max(1d0,d(7)))
        hy=d(159)-d(12)+divtax+max(0d0,d(21))+min(0d0,c(6))
     &     -c(32)+min(0d0,sum(d(211:215)))
        hy=wcent(max(0d0,hy),d)
        if(law.eq.1977) then
          if(older.and.hy.le.hylim(law,txp))
     &      pcred=twn(ptax-.1d0*max(0d0,hy-3000d0),0d0,400d0)
        else if(older.or.d(10).gt.0) then
          if(law.le.1987) then
            if(hy.le.hylim(law,txp)) pcred=twn(ptax,0d0,400d0)
          else if(txp.eq.1) then
            if(hy.le.7400) pcred=min(100d0,.25d0*ptax)
            if(hy.le.7200) pcred=min(200d0,.50d0*ptax)
            if(hy.le.7000) pcred=min(300d0,.75d0*ptax)
            if(hy.le.6800) pcred=min(400d0,ptax)
          else
            if(hy.le.9200) pcred=min(100d0,.25d0*ptax)
            if(hy.le.8800) pcred=min(200d0,.50d0*ptax)
            if(hy.le.8500) pcred=min(300d0,.75d0*ptax)
            if(hy.le.8100) pcred=min(400d0,ptax)
          endif
        endif
      endif
c 2013+ Refundable Property Tax Fairness Credit (PTFC)                          
c      tix = max(0.d0,c(65)+d(91)-c(79)+d(41)                   
c     &  - min(0.d0,c(6))-min(0.d0,d(17))-min(0.d0,c(8)))          
      ti = max(0.d0,c(65)+d(91))                                        
      nexem = int(c(68))
      base = 0d0
      ptfc = 0.
      agix = max(0.d0,agi)                                                   
      if(law.eq.2013.and.nexem.gt.0) then                                       
         bagix = .1*agix                                                        
c 36 MRSA 5219-II includes property tax paid on the home.
         base = paid51 + .25*.85*d(160)
         if(law.ge.2021)base = paid51 + .15d0*d(160)
         ptol=agitol+err*(abs(paid51)+abs(d(160)))
         if(agix-40000d0.le.agitol.and.base-bagix.gt.ptol) then
           ptfc = min(300.d0/sep,.4*(base - bagix))                             
           if(d(9).gt.0) ptfc = min(400.d0/sep,.4*(base - bagix))            
         endif                                                                  
      else if(law.ge.2014) then                
c 36 MRSA 5219-KK includes homestead tax in the benefit base.
         ptax=paid51+.15d0*d(160)
         if(law.ge.2017) then
           base=ptbase(1,law)
c In 2017 the base still counts actual exemptions.
           mp=int(d(2))
           if(law.ge.2018.and.mst.ne.mp) mp=2
           if(mp.eq.4.and.d(8).eq.1.d0) base=ptbase(2,law)
           if(mp.eq.4.and.d(8).gt.1.d0) base=ptbase(3,law)
           if(mp.eq.2.and.d(8).eq.0.d0) base=ptbase(2,law)
           if(mp.eq.2.and.d(8).ge.1.d0) base=ptbase(3,law)
         elseif(in(law,2014,2016)) then
           base=2000d0
c PL 2013 ch. 551 sec. 3 uses half the hypothetical joint base.
           mp=int(d(7)+d(8))+sep-1
           if(mst.ne.1.and.mp.le.2) base=base*1.3/sep
           if(mst.ne.1.and.mp.gt.2) base=base*1.6/sep
         endif
          if(law.ge.2024.and.d(9).ge.1d0) base=4000d0
         base=min(ptax,base)
c Even if trades net to a profit, one spouse's loss can leave
c AGI negative before restoring the other spouse's SE deduction.
c Keep the earlier worksheets' other adjustments on loss-free rows.
         if(law.ge.2021.or.c(6).lt.0d0.or.c(8).lt.0d0.or.
     &      bizme(d).lt.0d0) then
            agix=max(0d0,tis)
         else
c Restore the SE deduction before flooring income under option 49.
            agix=max(0d0,c(2)+d(91)-c(79)+.5d0*c(175))
         endif
         base=max(0.d0,base-ptfcp(law)*agix)
          base=base*ptfca(2,law)
         ptfc=min(ptfca(0,law),base)
         if(d(9).gt.0d0) ptfc=min(ptfca(1,law),base)
      endif

c 2017+ married filing separate are prohibited from claiming PTFC               
      if(law.ge.2017.and.sep.eq.2) ptfc = 0.     


c 2016+ refundable Sales Tax Fairness Credit ,not separate (STFC)               
      stfc = 0.                                                                 
      nmst = 0      

      if(mst.eq.1) then                                                         
           nmst = 1                                                             
      else if(mst.eq.4.or.mst.eq.7) then                                        
           nmst = 2                                                             
      else if(mst.eq.2.or.mst.eq.5) then                                        
           nmst = 3                                                             
      endif          
      step=0d0
      steps=0d0
      pout=0d0
      poamt=0d0       
      if((law.ge.2016).and.nexem.gt.0.and.nmst.gt.0)                            
     & then                                                                     
         nexem = min(nexem,4)
c From 2018 the joint credit table starts at two exemptions.
         if(law.ge.2018.and.mst.ne.int(d(2))) nexem=min(nexem+1,4)
         exc=max(0d0,tis-sft(nmst,law))           
        if(exc.gt.0d0) then 
            step=nmsta(1,nmst)
            pout=nmsta(2,nmst)
            steps=ceil(min(sfcr(nexem,law)/pout,
     &         meunits(exc,step,stol)))
            poamt=steps*pout
         endif
         stfc=max(0d0,sfcr(nexem,law)-poamt)
      endif
      if(d(105).gt.0.d0) stfc=0                       
      xmpcrd=0d0
c Section 5131 uses the same count as the 1987 deduction.
      if(law.eq.1987) xmpcrd=9d0*excount
      if(law.eq.1978) then                                                      
c 36 MRSA 6148-6149 (1978) cap owner relief at tax or $64.
        xmpcrd=max(0.0d0,min(d(160),32.0d0),                          
     &   min(64.0d0,paid51))
      endif   
 
c PL 1987 c. 819, sec. 6. Itemizers also get this credit.
c Only filers without a federal exemption face the earnings cap.
      stdcrd=0d0                                           
      if(law.eq.1988) then                
         stdcrd=filing(mst,60.,100.,88.,50.)
         if(d(101).lt.1987) nexem=nexem-int(d(9)+d(10))
         if(nexem.eq.0) then
c Use the dependent worksheet's earnings before the 1990
c deduction for half the self-employment tax.
            iomit=int(extnd(49))
            earned=metrade(d,iomit)
            if(iomit.ne.11) earned=earned+d(11)
            if(iomit.ne.21) earned=earned+max(0d0,d(21))
            stdcrd=twn(.02d0*earned,10d0,stdcrd)
         endif                                                                   
c PL 1987 c. 892, sec. 2. Allow at least one personal credit
c plus one per age or blindness box. The middle band pays more.
         scale=filing(mst,1.,2.,1.5,1.)
         amount=55d0
         if(agi-20000d0*scale.ge.-agitol) amount=65d0
         if(agi-25000d0*scale.ge.-agitol) amount=30d0
         xmpcrd=amount*(max(1,nexem)+d(9)+d(10))
      endif    
      if(law.ge.2016) then                                                      
c 2016+ the Earned Income Credit is refundable                                  
         statax = statax - earncr                                               
         credit = credit + earncr
      endif
      if(law.le.2015) then
         eicnon=earncr
         eicref=0d0
      else
         eicref=earncr
         eicnon=0d0
      endif
      if(law.le.2023) then 
         depnon=depcrd
         depref=0
      elseif(law.ge.2024) then 
         depref=depcrd
         depnon=0
      endif
c Apply section 5218 last so v38 shows only the care used
c after the elderly, earned income and low-income credits.
      if(in(law,1977,2000)) chcrn=0d0
      crdnon=chcrn+encred+eicnon+xmpcrd+depnon
      crdnon=crdnon+eldcr+stdcrd
c Section 5219-N. Same limit for all statuses. No credit for
c dependents or minimum-tax filers. Keep tax before credits.
      if(in(law,1997,2012).and.d(105).eq.0d0.and.amt.eq.0d0
     &   .and.taxinc-2000d0.le.taxtol) crdnon=taxbc
      crdnon=twn(crdnon,0d0,taxbc)
      if(in(law,1977,2000)) then
         chcrn=min(chcr,taxbc-crdnon)
         crdnon=crdnon+chcrn
      endif
      refcrd=chcrr+stfc+ptfc+eicref+depref
      statax=max(0d0,taxbc-crdnon)
      statax=statax-refcrd
      credit=crdnon+refcrd
      rebate=merelief(d,law,c(2),tol)
      statax=statax-rebate
      chcr=chcrr+chcrn
      pcred=pcred+ptfc    
      if(int(extnd(30)).eq.120) write(*,me20)
      return                                                                    

      contains
c Maine minimum before the offset for regular Maine tax.
      double precision function meminimum()
      integer ifed
      double precision income,low,excluded,exempt,split,phase
      double precision base,tentative,extra,ordinary,gain,pref
      double precision room,cheap,high
      ifed=int(d(101))
      income=c(69)
c PL 1985 c. 691. Law79 saves the exemption in slot 62.
      if(law.le.1990) then
         exempt=c(40)
         if(ifed.lt.1987) exempt=c(62)
c Before 1983 slot 62 holds the add-on tax offset instead.
         if(ifed.lt.1983) exempt=20000d0/sep
         meminimum=.03d0*max(0d0,income-exempt)
         return
      endif
      excluded=c(79)
      if(law.ge.2000) excluded=excluded+y5t+y5s
      split=175000d0/sep
c PL 2003 cc. 479 and 673 freeze the pre-2003 exemption law.
      if(law.ge.2003) then
         if(law.ge.2004) income=income-excluded
         exempt=filing(mst,35750.,49000.,35750.,24500.)
         if(law.ge.2005)
     &      exempt=filing(mst,33750.,45000.,33750.,22500.)
         phase=filing(mst,112500.,150000.,112500.,75000.)
         exempt=max(0d0,exempt-.25d0*max(0d0,income-phase))
         if(law.ge.2004) then
            base=max(0d0,income-exempt)
            meminimum=.07d0*base+.006d0*max(0d0,base-split)
            return
         endif
      endif
c PL 1991 c. 591. Use tentative tax even without federal AMT.
c Statax preserves the rate in c(99) when scaling dollars.
      meminimum=0d0
      if(income.le.0d0) return
      if(ifed.lt.1987) then
c Option 79. Law79 saves the tentative tax in slot 146.
         tentative=c(146)
      elseif(ifed.lt.1997) then
         tentative=c(98)*c(99)
         if(ifed.ge.1993.and.c(98).gt.split)
     &      tentative=tentative-3500d0/sep
      else
         tentative=c(88)+c(89)
      endif
      if(law.eq.2003) then
c Keep any smaller federal child limit. Only tax the portion
c of the exemption difference actually used against income.
         extra=max(0d0,min(income,c(40))-exempt)
         ordinary=c(98)
         if(c(15).gt.0d0.and.ifed.ge.1997) then
c Law87 saves eligible gains in c(139). Fill the remaining
c gain bands first, using the 2003 Schedule D low-rate room.
            gain=min(extra,max(0d0,c(139)-c(98)))
            low=filing(mst,28400.,56800.,38050.,28400.)
            pref=max(0d0,c(139)-c(138))
            room=max(0d0,low-max(0d0,c(29)-pref)-c(98))
            cheap=min(gain,room,max(0d0,pref-c(98)))
            high=min(gain,max(0d0,pref-c(98)))-cheap
            tentative=tentative+.05d0*cheap+.15d0*high
     &               +.25d0*(gain-cheap-high)
            extra=extra-gain
            ordinary=max(0d0,c(98)-c(139))
         endif
         tentative=tentative+.26d0*extra
     &      +.02d0*max(0d0,extra-max(0d0,split-ordinary))
      endif
c Allocate tentative tax in proportion to taxable AMTI.
      meminimum=.27d0*tentative*
     &          max(0d0,min(1d0,1d0-excluded/income))
      end function meminimum
      end                                                                       
c Express excess dollars in worksheet steps. Resolve ties in
c dollars, keeping all real fractional excess.
      double precision function meunits(excess,width,tol)
      implicit double precision(a-h,o-z)
      meunits=max(0d0,excess)/width
      whole=anint(meunits)
      if(abs(excess-whole*width).le.tol) meunits=whole
      end

c Earlier federal routines already remove the dividend increment.
c The state year, including option 79, determines eligibility.
      logical function meschedr(d,law)
      implicit double precision(a-h,o-z)
      logical in
      dimension d(255)
      meschedr=int(abs(d(6))).eq.20.and.in(law,1978,2015)
     &         .and.d(9).gt.0d0.and.d(101).ge.1987d0
      end

c Could itemizing raise the federal minimum tax of 1977-82? Interest,
c gifts and other items above 60 percent of income were a preference.
c Law79's gain deduction, c(7), already nets short losses, uses
c the year's exclusion and respects option 49. Test the entire
c preference in cents, including any marginal step in gains.
      logical function mepref(d,c,iyear,iomit,flate)
      implicit double precision(a-h,o-z)
      double precision items
      dimension d(255),c(255)
      common/mtrstep/fdiff,mtr
      mepref=.false.
      if(iyear.gt.1982) return
c As for the zero bracket test, use items before the imputed
c state payment. Otherwise denying the election can itself
c create a deduction that brings AMTI back under the limit.
      sched=c(30)
      if(iomit.ne.50) sched=sched-d(50)
      free=1d4/flate
      if(d(2).eq.3d0.or.d(2).eq.6d0) free=free/2
      if(iyear.le.1978) then
c Form 4625 line 1(a) caps eligible items at AGI. Slot 81
c supplies a total instead. Leave out a probe of that total.
         prefs=d(81)
         if(mtr.eq.81) prefs=prefs-fdiff/flate
         if(prefs.le.1d-6) then
            items=sched-c(20)
            if(iomit.ne.61) items=items-max(0d0,d(61)-100d0/flate)
            prefs=c(7)+max(0d0,min(items,c(2))-.6d0*max(0d0,c(2)))
         endif
      else
c Form 6251 lines 4a-b. Exclude taxes, medical and casualty
c expenses from both items and AGI. CSV otheritem counts as
c excluded, as in law79. Other preferences have a separate tax.
         items=c(31)+c(21)+c(22)
         if(iomit.ne.53) items=items+d(53)
         if(iomit.ne.63) items=items+d(63)
         reduced=max(0d0,c(2)-(sched-items))
         extra=max(0d0,items-.6d0*reduced)
         prefs=c(2)-sched-c(83)+c(7)+extra
         free=2*free
      endif
      mepref=wcent(prefs,d).gt.free+1d-6.or.d(164).gt.0d0
      end

      subroutine metax(d,c,statax,law,flate)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      double precision metrade,eblf
      common/calc/state(25)
      double precision saved(25)
      common/xcom/x(55)
      integer, parameter :: direct(*)=(/11,14,19,20,22,23,24,
     &                                  72,224/)
      integer, parameter :: trades(*)=(/211,212,214,215/)
      integer, parameter :: gains(*)=(/68,70/)
      integer, parameter :: sched(*)=(/74,75,76,77,78/)
      double precision separt(6),epart(7)
      logical capped,replaceE,isexe,agevars,depvars,ispuf,meschedr,in
      logical mepref,over,back
      logical, save :: elect0(2)=.false.
      double precision, save :: saving(2)=0d0
      dimension dcopy(255),ccopy(255)
      common/mtrstep/fdiff,mtr
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c statax deflated d(11:99), d(111:199) and the federal results.
c Put the remaining income slots in the same law-year dollars.
      d(211:216)=d(211:216)/flate
      d(224)=d(224)/flate
      iyear=int(d(101))
c statax passes private copies. Remove taxsim's dividend increment
c once, before any Maine worksheet. c(4) reflects the federal
c dividend exclusion and option 49. In 1981 divexc reverses the
c federal exclusion before applying Maine's own.
c Option 49=12, PUF, law60/law79 (<=1986) and law87 (2001-02)
c already removed the dividend offset federally.
      iomit=int(extnd(49))
      offset=min(.001d0/flate,max(0d0,c(4)))
      if(ispuf.or.iomit.eq.12.or.iyear.le.1986.or.iyear.eq.2001
     &   .or.iyear.eq.2002.or.meschedr(d,law)) offset=0d0
      c(2)=c(2)-offset
c nlaw restores the omitted input. Match the pension components
c included in AGI and the expenses included on Schedule A.
      select case(iomit)
      case(50,51,56,66,72)
         d(iomit)=0d0
      case(12)
c In other years the old credit replaces gross dividends with
c taxable dividends itself. In 1981 Maine has its own exclusion.
         if(law.eq.1981) then
            d(159)=d(159)-d(12)
            d(12)=0d0
         endif
c At 216 the couple's total stays, so the spouse's share does too.
      case(11,14,17,20,68,70,79,82,91,211:215)
         d(iomit)=0d0
         if(iomit.eq.11) d(85:86)=0d0
         if(iomit.eq.17) d(216)=0d0
c The old homestead worksheet starts from pre-omission income.
         if(law.le.1988) d(159)=hhincome(d)
      end select
c From 2021 law87 and law24 call form461, capping Schedule C plus
c Schedule E at eblf(iyear,d) while keeping nonprop d(21) outside
c the cap. Use the allowed loss directly, even with taxable benefits.
c Adding a huge loss and c(226) later would lose cents of AGI.
      capped=iyear.ge.2021.and.c(226).gt.0d0
      replaceE=iyear.ge.1987.and.extnd(86).gt.0d0
      other=0d0
      if(iomit.ne.21) other=d(21)
      beforeSS=c(2)
      if(capped.or.c(79).ne.0d0) then
         if(iyear.lt.1987) then
c law79 saves the subtotal before gains and unemployment.
            beforeSS=c(65)/flate+c(6)+c(78)-c(17)-offset
         else
            if(capped) then
               allowed=eblf(iyear,d)/flate
               if(iomit.eq.2.and.d(2).eq.2d0) allowed=.5d0*allowed
c Passive rent losses are allowed after the Form 461 test.
               business=allowed+other+min(0d0,c(151))
            else
               business=metrade(d,iomit)+c(8)+other
            endif
            beforeSS=sum(d(direct),mask=direct.ne.iomit)
     &           +business+(c(4)-offset)+c(6)+c(78)-c(17)
c Keep rounding error from huge disallowed losses out of federal
c AGI comparisons in the Maine copy too.
            if(capped) c(2)=beforeSS+c(79)
         endif
      endif
c The federal charity amounts already reflect option 49 and
c the selected trial. Reapply the percentage ceilings with
c mill-free AGI before using Schedule A or the Schedule 2 share.
c Federal 2020-21 suspends the combined ceiling only.
      if(c(26).gt.0d0.and.c(23).gt.0d0) then
         agix=max(0d0,c(2))
         gift=c(23)
         if(d(101).ge.1987d0)
     &      gift=min(gift,c(21)+.3d0*agix)
         if(d(101).ne.2020d0.and.d(101).ne.2021d0) then
            total=.5d0*agix
c IRC 170(b)(1)(G). Cash alone can reach 60% from 2018.
            if(d(101).ge.2018d0)
     &         total=max(total,min(c(21),.6d0*agix))
            gift=min(gift,total)
         endif
         c(24)=max(0d0,c(24)-(c(23)-gift))
         c(23)=gift
      endif
c Count operands actually summed. For a binding Schedule D
c limit or income floor, only the allowed loss reaches AGI.
      scale=sum(abs(d(direct(2:))),mask=direct(2:).ne.iomit)
     &     +abs(c(4)-offset)+abs(c(17))+abs(c(78))
      if(iomit.ne.11) scale=scale+(abs(x(11))+abs(x(12)))/flate
     &     +abs(d(85)-x(11)/flate)+abs(d(86)-x(12)/flate)
      glimit=c(5)
      if(iyear.lt.1987.and.c(5).lt.0d0.and.iomit.ne.70
     &   .and.d(70).lt.0d0) then
c law79 discounts long losses before applying the limit.
         glimit=.5d0*c(5)
         if(iomit.ne.68) glimit=glimit+.5d0*min(0d0,d(68))
      endif
      if(glimit.lt.0d0.and.glimit.lt.c(6)) then
         scale=scale+abs(c(6))
      else
         scale=scale+sum(abs(d(gains)),mask=gains.ne.iomit)
         if(iyear.ge.1997.and.iomit.ne.18) scale=scale+abs(d(18))
      endif
      if(iyear.lt.1987.and.iomit.ne.18) scale=scale+abs(d(18))
c Count both spouses before SE netting. law79 includes the
c four business slots in both d17 and the final subtotal.
      sescale=abs(d(17)-d(216))+abs(d(216))
      gross=sum(abs(d(trades)),mask=trades.ne.iomit)
      if(iyear.lt.1987) scale=scale+gross
      if(.not.capped) scale=scale+gross
      scale=scale+abs(other)
      if(capped) then
         scale=scale+abs(allowed)+abs(min(0d0,c(151)))
      else
         if(iomit.ne.17) scale=scale+sescale
         if(replaceE) then
            if(iomit.ne.142) scale=scale+abs(d(142))
         else
            scale=scale+sum(abs(d(sched)),mask=sched.ne.iomit)
            if(iomit.ne.73) then
               if(iyear.lt.1987) scale=scale+abs(d(73))
               if(iyear.ge.1987) scale=scale+abs(c(151))
            endif
            if(iomit.ne.213) scale=scale+abs(d(213))
            if(iomit.ne.79) then
               if(extnd(89).gt.0d0) then
c taxsim forms d(79) before option 49, even if it omits
c d(211) or d(212). Include a marginal trial on d(79) too.
                  prop=x(17)+x(3)+x(23)
                  scale=scale+abs(d(79)-prop/flate)
     &                 +(abs(x(17))+abs(x(3))+abs(x(23)))/flate
               else
                  scale=scale+abs(d(79))
               endif
            endif
         endif
      endif
c The 2020 nonitemizer deduction comes after the benefit test.
      if(iyear.eq.2020.and.c(235).gt.0d0) then
         scale=scale+c(235)
         if(c(79).ne.0d0) beforeSS=beforeSS-c(235)
      endif
      if(law.eq.1981) then
         c(4)=c(4)-offset
         if(.not.ispuf) d(12)=max(0d0,d(12)-.001d0/flate)
      endif
      basetol=64d0*epsilon(1d0)*scale
c 36 MRSA 5213-A and 5219-KK. Net trades separately from
c Schedule E, which already includes allowed passive losses.
      trade=metrade(d,iomit)
      estate=c(8)
      if(capped.and.law.ge.2014) then
c Form 461 prorates the cut over loss activities. Compute the
c retained fraction directly for losses much larger than the cap.
         separt=(/d(17)-d(216),d(216),d(trades)/)
         if(iomit.eq.17) separt(1:2)=0d0
         where(trades.eq.iomit) separt(3:6)=0d0
         epart=(/d(74:79),d(213)/)
         if(iomit.ge.74.and.iomit.le.79) epart(iomit-73)=0d0
         if(iomit.eq.213) epart(7)=0d0
         if(replaceE) then
            epart=0d0
            epart(1)=estate
         endif
         seprof=sum(max(0d0,separt))
         eprof=sum(max(0d0,epart))+max(0d0,c(151))
         seloss=-bizme(d)
         eloss=sum(max(0d0,-epart))
         share=(seprof+eprof-allowed)/(seloss+eloss)
         trade=seprof-share*seloss
         estate=eprof-share*eloss+min(0d0,c(151))
         scale=scale+seprof+eprof+abs(allowed)
      endif
      bloss=min(0d0,trade)+min(0d0,estate)
      tis=beforeSS-bloss+c(17)+d(91)-min(0d0,c(6))
      scale=scale+abs(d(91))
      stol=64d0*epsilon(1d0)*scale
      if(law.le.2021) then
c Former IRC 63(g), Maine section 5125. Law79 clears a
c voluntary election when neither choice leaves taxable income.
c Slot 30 still holds Schedule A. Restore it only on Maine's
c copy, never on a standard trial or a nonitemizer gift return.
c Through 1982 much of the itemized amount was a tax preference.
c Tcalc2 prices items that can change minimum tax federally.
c Restore only elections safe to make on the state copy.
c Schedule A must be over the zero bracket amount, in cents, without
c state tax: the input doesn't have the tax paid in the year. Where
c the return itself itemizes only by this rule, elect0, the marginal
c pass keeps that. Any other return chooses again after the step.
         k=1
         if(d(4).eq.-1d0) k=2
         paid=d(50)
         if(iomit.eq.50) paid=0d0
         over=wcent(c(30)-paid,d).gt.wcent(c(3),d)+1d-6
         back=.false.
         if(fdiff.eq.0d0) then
            elect0(k)=.false.
            saving(k)=0d0
         elseif(elect0(k)) then
            over=.true.
c From 1982 this pass can lose the gifts, c(231), if the federal
c return falls back to the standard deduction. Put them back.
c They are out only if all of Schedule A is within the zero bracket
c amount and a nonitemizer's own gifts.
            back=c(26).eq.0d0.and.c(231).gt.0d0.and.
     &         c(30)+c(231).le.c(3)+c(23)+1d-6
            if(back) c(30)=c(30)+c(231)
         endif
         if(law.le.1986.and.in(iyear,1977,1986).and.
     &      ((fdiff.ne.0d0.and.elect0(k).and.mtr.ne.70).or.
     &       .not.mepref(d,c,iyear,iomit,flate)).and.
     &      d(4).ne.-2d0.and.c(26).eq.0d0.and.c(29).eq.0d0
     &      .and.(back.or.c(23).eq.0d0).and.over) then
            if(fdiff.eq.0d0) then
               saved=state
               dcopy=d
               ccopy=c
               call metax77(dcopy,ccopy,saving(k),law,beforeSS,basetol,
     &                      stol,tis)
               state=saved
               elect0(k)=.true.
            endif
            c(26)=1d0
            c(24)=c(30)
            call metax77(d,c,statax,law,beforeSS,basetol,stol,tis)
            if(fdiff.eq.0d0) saving(k)=saving(k)-statax
            return
         endif
         call metax77(d,c,statax,law,beforeSS,basetol,stol,tis)
c A large step in gains can bring the federal minimum tax, and which
c deduction is cheaper then isn't worked out here. The rate is then
c the one of the standard deduction at both ends, so take off what
c itemizing saves the return itself.
         if(fdiff.ne.0d0.and.mtr.eq.70.and.c(26).eq.0d0)
     &      statax=statax-saving(k)
      else
         call metax22(d,c,statax,law,beforeSS,basetol,stol,tis)
      endif
      return
      end
      subroutine metax22(d,c,statax,law,beforeSS,basetol,stol,tis)
c 2024 from https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf
c guessed xmp,child,xitd,pended
      implicit double precision (A-H,O-Z)        
      parameter (last=2025,las=1)                               
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/me20/agi,ssagi,p1,p2,p3,p4,p5,excpen,p6,p7,p8,
     &  mst,m124,numd,agix,is65,x3,x5a,x5c,x5d,x5e,x6,x8,x9,x10,x11,
     & x12,pcred,chcrr,nexem,nmst,stfc,poamt,earncr,
     & deduc, ssben,ssbs,ssbt,crdnon,crdref,rebate,penex,
     & x3p,x4p,x5p

      integer txp,sep                                                           
      logical in,eicunder25
      dimension d(255), c(255)               
      dimension xmp(2022:last)
      dimension xitmax(2022:last)
      double precision meitem,medepcredit,meunits,merelief
      double precision, parameter :: err=64d0*epsilon(1d0)
      dimension pended(2022:last),sft(1:3,2022:last),sfcr(0:3,2022:last)        
      double precision iratax                   
      dimension ptfcp(2022:last),ptfcb(2022:last)
      dimension ptfca(0:2,2022:last)
      double precision nmsta(2,3)                          
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
      data ptfcb/2200.d0,2300d0,2450d0,2550d0/

      dimension m124a(7)                                                  
      data m124a/1,3,1,2,3,1,1/

      data ptfca/
     2 1000.d0,1500.d0,1.d0, 1000d0,1500d0,1d0,
     4 1000.d0,2000.d0,1.d0, 1000d0,2000.d0,1d0/
      data ptfcp/3*.04d0,las*.04d0/
      
      dimension ptbase(0:2,3,2022:last)
      data ptbase/
     2 2200,2200,2200, 2800,2800,3450, 2800,3450,3450,
     3 2300,2300,2300, 3000,3000,3700, 3000,3700,3700,
     4 2450,2450,2450, 3200,3200,3900, 3200,3900,3900,
     5 2550,2550,2550, 3300,3300,4050, 3300,4050,4050/

c Sales Tax Fairness income limits from tables in PTFC/STFC instructions.
c               s        hoh      joint
      data sft/                                      
     2         21850.d0,32800.d0,43700.d0,
     3         23300d0,34950d0,46600d0,
     4         24750d0,37100d0,49500d0,
     5         25450d0,38200d0,50950d0/
c                 s      1dep   2dep   3+deps                                      
      data sfcr/                                  
     2            130.d0,185.d0,210.d0,240.d0,                                  
     3            140.d0,200.d0,225.d0,255.d0,
     4            150d0,210d0,240d0,270d0,
     5            155d0,215d0,250d0,280d0/                                  

      dimension penmax(2022:last)
      data penmax/25000,30000,45864,48216/

c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/ 25000d0,30000d0,45864d0,48216d0/ 

c Schedule 2, line 5. Medical and dental expenses are separate.
      data xitmax/31150,33200,35250,36300/

      data xmp/4450,4700,5000,5150/
      mst=mstsurv(int(d(2)))
      sep = 1                                  
      gcred=0                                 
      credit=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      txp=int(twn(d(7),1.0d0,2.0d0))                                         
c zero bracket amount for itemized deductions; 1988 law                         
      rt=0.    


c AGI                                                                           
      fagi=c(2)
      tol=basetol+err*abs(c(79))


c Workshet for pension income deduction
      pension=d(20)+d(72)
      call penalloc(d,pension,55,pent,pens) 
      call penalloc(d,d(91)  ,55,ssbt,ssbs)
c No general age test: Schedule 1S excludes only 457(b) amounts before
c age 55 and distributions subject to the federal 10% early tax, and
c TAXSIM treats pensions as ordinary pensions federally (#42).
c     if(d(205).le.54) pent=0
c     if(d(206).le.54) pens=0
      penex=min(pent,max(0d0,penmax(law)-ssbt))
     &     +min(pens,max(0d0,penmax(law)-ssbs))    
c Section 5122(2)(M-3), Schedule 1S. Thresholds first index
c after 2025. Separate returns phase out over $50,000.
      if(law.ge.2025) then
         thres=filing(mst,125000.,250000.,187500.,125000.)
         frac=twn((fagi-thres)/(100000d0/sep),0d0,1d0)
         penex=penex-frac*penex
      endif


c AGI
      agi=beforeSS-d(22)-penex
      agitol=basetol+err*abs(penex)
      if(int(extnd(49)).eq.22) agitol=agitol+err*abs(d(22))

c Maine may use its standard amount even on a federal itemizer.
      call mestandard(d,c,law,mst,sep,stded)
      xitded=0d0
      if(int(c(26)).eq.1.and.c(30).gt.0d0) then
         xitded=meitem(d,c,xitmax(law),int(extnd(49)))
      endif
      deduc=max(stded,xitded)
      exemp=xmp(law)*txp
      if(d(105).gt.0d0) exemp=0d0

      call mephase(law,mst,sep,agi,deduc,exemp)
      taxinc=max(0d0,agi-deduc-exemp)
      taxtol=agitol+err*(abs(deduc)+abs(exemp))
      call meschedule(law,mst,taxinc,rt,statax,taxtol)
c    Extra Tax                                                                  
      iratax=.15*d(42)                                        
      statax=statax+iratax                                                  
      taxbc = statax

c  Credits                                                                      
c 36 M.R.S. 5219-S extends the childless credit to ages 18-24.
      if(d(225).gt.0) then
         earncr=.25d0*c(59)
      elseif(eicunder25(d,18)) then
         earncr=.5d0*c(188)
      else
         earncr=.5d0*c(59)
      endif

      ctc=medepcredit(d,law,mst,agi,agitol)
      
c Child Care Credit (up to $500 refundable)                                     
      chcr=.25d0*c(53)            
c refundable part                                                               
      chcrr = min(500.0d0,chcr)                                                 
c non-refundable part                                                           
      chcrn = chcr - chcrr      

c Property tax credit (Line numbers from 2025 Form ptfc)
c Assume renter pays own utilities.
      if(sep.eq.1) then 
         m124=m124a(mst)
         if(d(2).eq.5d0) m124=1
         numd=min(2,int(d(8)))
         x5a=d(160)
         x5c=0
         x5d=x5a-x5c
         x5e=.15*x5d
c Schedule PTFC lines 4-6 count property tax and rent equivalent.
         x6=x5e
         if(int(extnd(49)).ne.51) x6=d51+x5e
         is65=min(int(d(9)),1)
         if(law.ge.2024.and.is65.ge.1) then
c Schedule PTFC line 8 indexes the senior base after 2024.
            x8=4000
            if(law.ge.2025) x8=4100
         else
            x8=ptbase(numd,m124,law)
         endif
         x9=min(x6,x8)
c Both fairness credits use Schedule PTFC/STFC line 3.
         agix=tis
         x3=max(0d0,agix)
         x10=.04d0*x3
         x11=max(0d0,x9-x10)
         x12=ptfca(is65,law)
         pcred=min(x11,x12)
      else
         pcred=0d0
      endif

c 2016+ refundable Sales Tax Fairness Credit ,not separate (STFC)               
      stfc = 0.                                                                 
      nmst = 0      

      if(mst.eq.1) then                                                         
           nmst = 1                                                             
      else if(mst.eq.4.or.mst.eq.7) then                                        
           nmst = 2                                                             
      else if(mst.eq.2. or.mst.eq.5) then                                        
           nmst = 3                                                             
      endif          
      step=0d0
      steps=0d0
      pout=0d0
      poamt=0d0  
      if(nmst.eq.3.or.nmst.eq.4) then 
         nexem=min(int(c(68)),2)
      elseif(nmst.eq.2) then 
         nexem=min(int(c(68)),3)
      else
         nexem=1
      endif     
      if(nexem.gt.0.and.nmst.gt.0) then
         ichild=max(0d0,c(68)-d(7))
         if(mst.eq.4) then
            stfcmax=sfcr(min(3,max(ichild,1)),law)
         elseif(mst.eq.2.or.(mst.eq.5.and.d(2).eq.4d0)) then
            stfcmax=sfcr(min(3,ichild+1),law)
         else
            stfcmax=sfcr(0,law)
         endif
         exc=max(0d0,tis-sft(nmst,law))
         if(exc.gt.0d0) then
            step=nmsta(1,nmst)
            pout=nmsta(2,nmst)
            steps=ceil(min(stfcmax/pout,meunits(exc,step,stol)))
            poamt=steps*pout
         endif
         stfc=max(0d0,stfcmax-poamt)
      endif

      if(d(105).gt.0.d0) stfc=0                       
 
      crdnon=chcrn
      crdref=chcrr+stfc+pcred+earncr
      if(law.le.2023) then 
         crdnon=crdnon+ctc
      elseif(law.ge.2024) then 
         crdref=crdref+ctc
      endif
c https://spectrumlocalnews.com/me/maine/news/2026/04/23/maine-checks
      rebate=0.d0        
      if(d(105).eq.0d0) then 
         if(in(law,2021,2022)) then
            rebate=merelief(d,law,c(2),tol)
         elseif(in(law,2025,2026)) then 
            if(d(2).eq.4) then 
               if(c(2)-75000d0.lt.-tol) rebate=300
            else
               if(c(2)-50000d0*d(7).lt.-tol) rebate=300*d(7)
            endif
            rebate=rebatef(rebate,law,2025,2026)
         endif
      endif
      credit=crdref+min(taxbc,crdnon)+rebate
      gcred=stfc
      statax=statax-credit
      if(int(extnd(30)).eq.120) write(*,me20)
      return                                                                    
      end                                                                       

c PL 2021 ch. 635 Part L. Each eligible resident receives $850.
c A surviving spouse uses the joint limit but gets one payment.
      double precision function merelief(d,law,fagi,tol)
      implicit double precision (a-h,o-z)
      dimension d(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      merelief=0d0
      if(law.lt.2021.or.d(105).ne.0d0) return
      mst=int(d(2))
      if(isexe.and.mst.eq.4.and.x(4).eq.5d0) mst=5
      agilim=filing(mst,100000.,200000.,150000.,100000.)
      if(fagi-agilim.lt.-tol)
     &   merelief=rebatef(850d0*d(7),law,2021,2022)
      end

c Section 5219-SS. Count all qualifying dependents on line 13a.
c A dependent cannot claim another dependent (IRC 152(b)(1)).
      double precision function medepcredit(d,law,mst,agi,tol)
      implicit double precision(a-h,o-z)
      dimension d(255)
      double precision meunits
      medepcredit=0d0
      if(law.lt.2018.or.d(105).gt.0d0.or.d(8).le.0d0) return
      if(law.le.2024) then
c Schedule A takes $7.50 per $1,000 or part above the threshold.
         thres=200000d0
         if(mst.eq.2) thres=400000d0
         steps=ceil(min(40d0*d(8),meunits(agi-thres,1000d0,tol)))
         medepcredit=max(0d0,300d0*d(8)-7.5d0*steps)
      else
c 2025 worksheet lines 1-10. Children under six count twice.
         depmax=305*(d(8)+ndeplt(6,d))
         thres=filing(mst,100000.,150000.,125000.,75000.)
         steps=ceil(min(depmax/20d0,meunits(agi-thres,500d0,tol)))
         medepcredit=max(0d0,depmax-steps*20d0)
      endif
      end

c Maine standard deduction before phase-out, 1989-2025.
c Use the state law year in both federal deduction trials.
      subroutine mestandard(d,c,law,mst,sep,stded)
      implicit double precision(a-h,o-z)
      integer sep
      logical in
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision metrade
      double precision joint(2003:2013),married(1989:2025)
      dimension d(255),c(255),depmin(1989:2024),unmarried(1989:2025)
c Maine did not adopt marriage penalty relief in 2003-11 or 2013.
      data joint/7950,8150,8300,8600,8900,9100,9500,9550,9650,
     &           11900,10150/
c IRC 63(c)(5) and (f). See doc/maine/me-deductions.md.
      data depmin/2*500,550,3*600,3*650,3*700,3*750,2*800,2*850,
     &            900,4*950,2*1000,4*1050,3*1100,1150,1250,1300/
      data unmarried/750,800,850,2*900,2*950,2*1000,2*1050,2*1100,
     & 2*1150,1200,2*1250,1300,1350,2*1400,2*1450,1500,
     & 4*1550,1600,2*1650,1700,1750,1850,1950,2000/
      data married/600,2*650,2*700,2*750,2*800,3*850,2*900,2*950,
     & 2*1000,2*1050,2*1100,2*1150,2*1200,3*1250,3*1300,
     & 1350,1400,1500,1550,1600/

      nfile=int(filing(mst,1.,2.,3.,2.))
      extra=unmarried(law)
      if(nfile.eq.2) extra=married(law)
c Sections 5124-B and 5124-C(1-B) set Maine basic amounts.
      if(in(law,2016,2017)) then
         basic=filing(mst,11600.,23200.,17400.,11600.)
      elseif(law.eq.2025) then
         basic=filing(mst,15000.,30000.,22500.,15000.)
      else
         basic=zbrack(nfile,law)/sep
         if(nfile.eq.2.and.in(law,2003,2013)) basic=joint(law)/sep
         if(d(105).gt.0d0) then
c Federal earnings already net Schedule C losses and deductible
c SE tax. Count positive nonprop as taxable fellowships (Pub.
c 501). A negative adjustment is not a loss of earnings.
            iomit=int(extnd(49))
            earned=c(37)
            if(iomit.ne.21) earned=earned-min(0d0,d(21))
c Before 1990 payroll is not deductible. Adding it back after
c law87 floors earnings can resurrect omitted profits. Rebuild
c signed earnings then, and if a negative adjustment hit zero.
            if(d(101).lt.1990.or.(c(37).eq.0d0.and.
     &         d(21).lt.0d0.and.iomit.ne.21)) then
               earned=metrade(d,iomit)
               if(iomit.ne.11) earned=earned+d(11)
               if(iomit.ne.21) earned=earned+max(0d0,d(21))
               if(in(int(d(101)),2011,2012)) then
                  earned=earned-c(214)
               elseif(d(101).ge.1990) then
                  earned=earned-.5d0*c(175)
               endif
            endif
            if(in(law,1998,2005)) earned=earned+250d0
            if(in(law,2006,2012)) earned=earned+300d0
            if(in(law,2013,2021)) earned=earned+350d0
            if(in(law,2022,2023)) earned=earned+400d0
            if(law.eq.2024) earned=earned+450d0
            basic=min(basic,max(depmin(law),earned))
         endif
      endif
      stded=basic+(d(9)+d(10))*extra
      end

c Signed trade inputs for the Maine worksheets. Exclude S corps
c (Schedule E) and the entry removed on the federal trial.
      double precision function metrade(d,iomit)
      implicit double precision(a-h,o-z)
      dimension d(255)
      integer, parameter :: trade(5)=(/17,211,212,214,215/)
      metrade=sum(d(trade),mask=trade.ne.iomit)
      end

c Form 1040ME, lines 17 and 18. See doc/maine/me-round-3.md.
c Filing order is single, joint, head, separate. For deductions,
c separate follows single. Before 2018 exemptions follow IRC 151.
      subroutine mephase(law,mst,sep,agi,deduc,exemp)
      implicit double precision(a-h,o-z)
      integer sep
      dimension dstart(3,2016:2025),estart(4,2018:2025)
      data dstart/
     6  70000,140000,105000,
     7  70000,140000,105000,
     8  80000,160000,120000,
     9  81450,162950,122200,
     &  82900,165800,124350,
     1  83850,167700,125750,
     2  85850,171700,128750,
     3  91500,183050,137300,
     4  97150,194300,145750,
     5 100000,200050,150000/
      data estart/
     8 266700,320000,293350,160000,
     9 271650,325950,298800,162975,
     & 276350,331600,304000,165800,
     1 279500,335400,307450,167700,
     2 286200,343400,314800,171700,
     3 305150,366100,335650,183050,
     4 323900,388650,356300,194325,
     5 333450,400100,366750,200050/

      j=int(filing(mst,1.,2.,3.,1.))
c With the dividend offset removed, keep the same precision
c on both sides of each threshold. The SE adjustment shared
c by AGI and dependent earnings cancels before any rounding.
      excess=agi-dstart(j,law)
      width=filing(mst,75000.,150000.,112500.,75000.)
      deduc=deduc*(1d0-twn(excess/width,0d0,1d0))

      if(law.ge.2018) then
         if(sep.eq.2) j=4
         excess=agi-estart(j,law)
         exemp=exemp*(1d0-twn(excess/(125000d0/sep),0d0,1d0))
      endif
      end

c Section 5125(3)(A) and (A-1). From 2018 Schedule 2 removes
c Schedule A line 5e (including income or sales tax) and restores
c lines 5b and 5c in full, even above the federal SALT cap.
      double precision function meitem(d,c,cap,iomit)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c Option 79 can pair Maine with an earlier federal return.
c Before 1987 slot 215 excludes the separate sales tax in d(52).
      if(d(101).lt.1987) then
         amount=c(24)
         if(iomit.ne.50) amount=amount-d(50)
         if(iomit.ne.52) amount=amount-d(52)
      else
         amount=c(24)-c(215)
      endif
c Before 2018 property is already separate from c(215).
      if(d(101).ge.2018) then
c Do not restore property omitted federally by option 49.
         if(iomit.ne.51) amount=amount+d(51)
         if(iomit.ne.54) amount=amount+d(54)
      endif
      meitem=min(cap+c(20),max(0d0,amount))
      end

c Section 5111. The printed columns are single/MFS, head and joint.
c See doc/maine/me-rates.md. Use each new bracket at equality.
      subroutine meschedule(law,mst,taxinc,rt,tax,tol)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical exact
      dimension tab93(3,3,2001:2012),rate93(4)
      dimension tab90(3,3,1989:1990),tab91(2,4,3),rate91(5)
      dimension tab15(2,2,3,2015:2025),rate15(3),rate16(3)
      dimension bounds(7),bases(4),rates(8)
      dimension tab87(7,3,1984:1987),tab88(3,3)
c Indexed schedules 1-3, PL 1983 c. 571 through PL 1987 c. 430.
      data tab87/
     & 2000,4200,6200, 8300,10400,15600,25000,
     & 3200,6200,9400,12500,15600,23400,37500,
     & 4200,8300,12500,16700,20800,31300,50000,
     & 2000,4300,6300, 8500,10600,15900,25000,
     & 3300,6300,9600,12700,15900,23900,37500,
     & 4300,8500,12700,17000,21200,31900,50000,
     & 2000,4400,6400, 8600,10800,16100,25000,
     & 3300,6400,9700,12900,16100,24300,37500,
     & 4400,8600,12900,17300,21500,32400,50000,
     & 2000,4500,6500, 8700,10900,16300,25000,
     & 3300,6500,9800,13100,16300,24600,37500,
     & 4500,8700,13100,17500,21800,32800,50000/
c PL 1987 c. 819, sec. 2.
      data tab88/6000,10000,16250,10000,15000,22000,
     &           13000,20000,30000/
      data tab90/
     9 4000,8000,16000, 6000,12000,24000, 8000,16000,32000,
     & 4050,8100,16200, 6100,12150,24300, 8100,16200,32400/
c 1991-92 surcharge. The joint schedule prints 5524 at 75000.
      data tab91/
     & 4150, 87, 8250,281,16500, 887,37500,2761,
     & 6200,130,12400,423,24750,1331,56250,4142,
     & 8250,173,16500,563,33000,1776,75000,5524/
      data rate91/2.1d0,4.725d0,7.35d0,8.925d0,9.89d0/
c 36 M.R.S. 5111. Maine uses the 2001 schedule back to 1993.
c See doc/maine/me-rates.md for the printed cutoffs and base taxes.
c             single/MFS          head             joint
      data tab93/
     1 4150, 8250,16500,  6200,12400,24750,  8250,16500,33000,
     2 4200, 8350,16700,  6300,12500,25050,  8400,16700,33400,
     3 4250, 8450,16950,  6400,12700,25450,  8500,16950,33950,
     4 4350, 8650,17350,  6550,13000,26050,  8700,17350,34700,
     5 4450, 8850,17700,  6650,13250,26600,  8900,17700,35450,
     6 4550, 9100,18250,  6850,13650,27400,  9150,18250,36550,
     7 4750, 9450,18950,  7150,14200,28450,  9500,18950,37950,
     8 4850, 9700,19450,  7300,14550,29200,  9750,19450,38900,
     9 5050,10050,20150,  7600,15100,30250, 10150,20150,40350,
     & 4950, 9850,19750,  7450,14800,29650,  9950,19750,39550,
     1 5000, 9950,19950,  7500,14900,29900, 10000,19950,39900,
     2 5100,10150,20350,  7650,15200,30500, 10200,20350,40700/
      data rate93/2d0,4.5d0,7d0,8.5d0/
c 2013-15 share the same schedule. Each pair is cutoff, base.
      data tab15/
     5  5200,   0,20900,1021,   7850,   0,31350,1528,
     & 10450,   0,41850,2041,
     6 21050,1221,37500,2331,  31550,1830,56250,3497,
     & 42100,2442, 75000,4663,
     7 21100,1224,50000,3175,  31650,1836,75000,4762,
     & 42250,2451,100000,6349,
     8 21450,1244,50750,3222,  32150,1865,76150,4835,
     & 42900,2488,101550,6447,
     9 21850,1267,51700,3282,  32750,1900,77550,4924,
     & 43700,2535,103400,6565,
     & 22200,1288,52600,3340,  33300,1931,78900,5009,
     & 44450,2578,105200,6679,
     1 22450,1302,53150,3374,  33650,1952,79750,5064,
     & 44950,2607,106350,6752,
     2 23000,1334,54450,3457,  34500,2001,81700,5187,
     & 46000,2668,108900,6914,
     3 24500,1421,58050,3686,  36750,2132,87100,5531,
     & 49050,2845,116100,7371,
     4 26050,1511,61600,3911,  39050,2265,92450,5870,
     & 52100,3022,123250,7825,
     5 26800,1554,63450,4028,  40200,2332,95150,6041,
     & 53600,3109,126900,8057/
      data rate15/0d0,6.5d0,7.95d0/
      data rate16/5.8d0,6.75d0,7.15d0/

      exact=int(extnd(88)).eq.1
      j=int(filing(mst,1.,3.,2.,1.))
      if(law.ge.2013) then
         n=2
         bounds(:2)=tab15(1,:,j,max(2015,law))
         if(exact) bases(:2)=tab15(2,:,j,max(2015,law))
         rates(:3)=rate15
         if(law.ge.2016) rates(:3)=rate16
      elseif(law.eq.1991.or.law.eq.1992) then
         n=4
         bounds(:4)=tab91(1,:,j)
         if(exact) bases=tab91(2,:,j)
         rates(:5)=rate91
      elseif(law.ge.1984.and.law.le.1987) then
         n=7
         bounds=tab87(:,j,law)
         rates=(/1d0,2d0,3d0,6d0,7d0,8d0,9.2d0,10d0/)
      elseif(law.eq.1988) then
         n=3
         bounds(:3)=tab88(:,j)
         rates(:4)=(/2d0,4d0,6d0,8d0/)
      else
         n=3
         if(law.le.1990) then
            bounds(:3)=tab90(:,j,law)
         else
            bounds(:3)=tab93(:,j,max(2001,law))
         endif
         rates(:4)=rate93
      endif

c Use the same taxable income for selection and taxable excess.
c Income within tolerance below a bound counts as at the bound.
c Keep fractional cents of tax for the marginal-rate calculation.
      bottom=0d0
      base=0d0
      do i=1,n
         if(taxinc-bounds(i).lt.-tol) exit
c As in LOOK, accumulate completed bands continuously by
c default. Exact schedules use printed bases, or a whole
c dollar per completed bracket in 1984-90 and 1993-2012.
         width=bounds(i)-bottom
         if(.not.exact) then
            base=base+width*(rates(i)/100d0)
         elseif(n.eq.3.or.n.eq.7) then
            base=base+anint(width*rates(i)/100d0)
         else
            base=bases(i)
         endif
         bottom=bounds(i)
      enddo
      rt=rates(i)/100d0
      excess=max(0d0,taxinc-bottom)
      if(.not.exact) then
         tax=base+excess*rt
         return
      endif
      tax=base+excess*rates(i)/100d0
c CSV uses ties-to-even. Multiplying and adding can put a half
c cent just below the tie. Recover it within machine precision
c and choose the next value so the printed tax rounds up.
      cents=100d0*tax
      if(abs(mod(cents,1d0)-.5d0).le.100d0*tol)
     &   tax=nearest(anint(2d0*cents)/200d0,1d0)
      end

      double precision function bizme(d)
c Gross trade losses for Form 461, excluding any omitted input.
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255)
      integer, parameter :: trades(*)=(/211,212,214,215/)
      i49=int(extnd(49))
      bizme=sum(min(0d0,d(trades)),mask=trades.ne.i49)
      if(i49.ne.17) bizme=bizme+min(0d0,d(17)-d(216))
     &                        +min(0d0,d(216))
      end
