      subroutine uttax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2020) then
         call uttax77(d,c,statax,law)
      else  
         call uttax21(d,c,statax,law)
      endif
      return
      end

c TC-40 line 17 (2009 line 16), single/separate, joint, head.
c A dependent uses the single threshold.
      double precision function utphase(law,mst)
      implicit double precision (A-H,O-Z)
      real phase(3,2008:2025)
      data phase/
     8 12000,24000,18000,
     9 12511,25022,18767,
     & 12535,25070,18802,
     1 12720,25440,19080,
     2 13029,26058,19543,
     3 13363,26726,20045,
     4 13590,27180,20385,
     5 13805,27610,20707,
     6 13867,27734,20801,
     7 13978,27956,20968,
     8 14256,28512,21384,
     9 14601,29202,21902,
     & 14879,29758,22318,
     1 15095,30190,22643,
     2 15548,31096,23322,
     3 16742,33484,25114,
     4 17652,35304,26478,
     5 18213,36426,27320/
      utphase=filing(mst,phase(1,law),phase(2,law),
     &               phase(3,law),phase(1,law))
      return
      end

c TC-40 line 14. Read the elected federal Schedule A, even when
c option 79 selects a different year for the Utah instructions.
      double precision function utline14(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      utline14=0d0
c A sales tax election or no payment leaves line 14 blank.
      if(c(208).gt.0d0.or.d(50).le.0d0) return

      if(d(101).ge.2018d0) then
c Schedule A lines 5b and 5c.
         realty=d(51)
         personal=d(54)
c The federal year can supply a higher sales tax than the state
c pass. Check line 5d, allowing for separate scaling in statax.
         total=realty+d(50)+personal
         if(abs(c(217)-total).gt.4d0*epsilon(total)*total) return
c For 2025 or a shift to HB 359, deduct only the income tax
c left in line 5e after property taxes.
         allowed=max(0d0,c(215)-realty-personal)
      else
c Before 2018, Schedule A line 5 excludes property. A larger
c c(215) than c(217) means actual sales tax won the election.
         if(c(215).ne.c(217)) return
         allowed=c(215)
c The line 14 worksheet prorates the itemized deduction limit.
         if(c(35).gt.0d0) allowed=allowed*(1d0-c(34)/c(35))
      endif

c Utah Code 59-10-1018(1) uses reported income tax up to $10,000
c for all filers in 2018-24, even when federal line 5e is smaller.
      if(law.ge.2018.and.law.le.2024) then
         utline14=min(10000d0,d(50))
      else
         utline14=allowed
      endif
      end

c IRC 63(c), in Utah's year under option 79. Only the credit
c includes the additional deduction for age or blindness.
      double precision function utstd(d,law,extra)
      implicit double precision (a-h,o-z)
      logical extra
      dimension d(255),flooramt(2021:2025),plus(2021:2025),
     &   married(2021:2025),single(2021:2025)
      double precision idearned,married
      data flooramt/1100,1150,1250,1300,1350/
      data plus/350,400,400,450,450/
      data married/1350,1400,1500,1550,1600/
      data single/1700,1750,1850,1950,2000/
      mst=mstsurv(int(d(2)))
      nf=int(filing(mst,1.,2.,3.,1.))
      utstd=zbrack(nf,law)
c Federal income before 1990 has no deduction for half of the
c self-employment tax, so the earnings keep it, too.
      learn=law
      if(d(101).lt.1990d0) learn=1989
      if(d(105).gt.0d0) utstd=min(zbrack(1,law),
     &   max(flooramt(law),idearned(d,learn)+plus(law)))
      if(extra) then
         add=filing(mst,single(law),married(law),
     &      single(law),married(law))
         utstd=utstd+add*(d(9)+d(10))
      endif
      end

c IRC 151(d)(5)(C), 2025 to 2028, in the state's year: 6000 from
c age 65, less 6 percent of income over 75000 (150000 joint).
      double precision function utsenior(d,c)
      implicit double precision (a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255)
      utsenior=0d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.lt.2025.or.iyear.gt.2028) return
      if(d(2).eq.3.or.d(2).eq.6) return
      flate=stflate(d)
      start=75000d0
      if(d(2).eq.2.or.d(2).eq.4) start=150000d0
      excess=max(0d0,cleanfagi(d,c)*flate-start)
      utsenior=max(0d0,6000d0-.06d0*excess)*d(9)/flate
      end

c TC-40 lines 11-20. Phase out against Utah taxable income.
      double precision function utcredit(d,c,law,exemp,taxinc)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common/xcom/x(55)
      common /psubr/ dummy(13),extnd(0:100)
      if(c(26).gt.0d0) then
         xl15=exemp+c(24)-utline14(d,c,law)
      else
         xl15=exemp+c(3)
      endif
      if(law.ge.2021.and.int(extnd(79)).ne.0)
     &   xl15=exemp+utown(d,c,law)
      mst=int(d(2))
      if(mst.eq.4.and.x(4).eq.5d0) mst=2
      xl17=utphase(law,mst)
      xl18=max(0d0,taxinc-xl17)
      utcredit=max(0d0,.06d0*xl15-.013d0*xl18)
      end

c Lines 12 to 14 under option 79: the deduction that a federal
c return of Utah's year would take, without the state income tax.
c tcalc prices an itemized trial, d(4)=-1, and then a standard one.
      double precision function utown(d,c,law)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      common/utitemc/utitem,utgross
      logical forced,old
      common/meelect/xfull,xneed,melect,forced
      i51=int(extnd(51))
      stand=utstd(d,law,.true.)
      utown=stand
      if(i51.eq.1) return
c All items with the state tax in them, then without it. From 1977
c to 1986 they can stay unused on the federal return.
      old=d(101).ge.1977d0.and.d(101).lt.1987d0
      gross=0d0
      own=0d0
      if(c(26).gt.0d0) then
         gross=c(24)
         own=gross-utline14(d,c,law)
      elseif(old) then
         gross=xfull
         own=gross-max(0d0,d(50))
      elseif(i51.eq.3.and.d(101).ge.1987d0) then
         gross=c(30)
         own=gross-utline14(d,c,law)
      endif
c Schedule A line 5a. The old federal return has no sales tax
c estimate for a filer with zero personal exemptions.
      if(gross.gt.0d0.and.d(101).lt.1987d0.and.d(105).gt.0d0) then
         sales=salefit(d,law,law,law)/stflate(d)
         if(sales.gt.d(50)) then
            own=own+sales
            gross=own
         endif
      endif
      own=max(0d0,own)
      if(i51.eq.2) then
         utown=own
      elseif(i51.ge.3) then
         if(gross.gt.stand) utown=own
      else
c Both trials give Utah the same deduction. The standard one has
c the items of the itemized trial before it.
         if(d(4).eq.-1d0) then
            utitem=own
            utgross=gross
         endif
         if(utitem.ge.stand) then
            utown=utitem
c Less than the standard deduction only after the state tax comes
c out: federal tax falls by about 12 percent of the excess, and
c Utah's credit by 6 percent of what is lacking.
         elseif(.12d0*(utgross-stand).gt..06d0*(stand-utitem)) then
            utown=utitem
         endif
      endif
      end

      subroutine uttax77(d,c,statax,law)                                  
c rate from str 13mar2024 guessed at aif21,xmp,ylow
      implicit double precision (A-H,O-Z)                                       
      common/oneage/lone
      integer sep                                                               
      logical in
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension share(2),ssben(2)
      dimension d(255),c(255),aif92(1991:2007)                          
      dimension tabs(2,7),tabm(2,6),tab82(2,6),tab88(2,6),tabm88(2,6)           
      dimension tab96(2,6),tabm96(2,6),tab97(2,6),tabm97(2,6)                   
      dimension tab01(2,6),tabm01(2,6)                                          
      dimension tab06(2,6),tabm06(2,6)
      dimension pnsion(1977:2007,2),percen(1977:2007),                          
     & xmp(2018:last),rate(2018:last)                                           
      dimension msi(7),ylow(3,2008:last)
c "social security credit worksheet" single/30000
      dimension aif21(2021:last)
      data aif21/1d0,1.24d0,1.5d0,1.5d0,1.8d0/         
      data msi/1,2,2,3,1,2,3/
      data xmp/565.d0,579.d0,590.d0,1750.d0,1802.d0,1941d0,
     & 2046d0,las*2111d0/                                    
      data rate/4*.0495d0,.0485d0,.0465d0,.0455d0,las*.045d0/ 
      data aif92/                                                               
     &     1.0d0,  1.0525d0, 1.0845d0, 1.118d0 , 1.1470d0, 1.1795d0,            
     &   1.212d0,  1.245d0 , 1.2660d0, 1.2895d0, 1.3295d0, 1.373d0 ,            
     &   1.395d0,  1.427d0 , 1.4595d0, 1.5050d0, 1.5640d0/                      
      data tabs /                                                               
     &    750.0d0, 2.25d0, 1500.0d0, 3.25d0, 2250.0d0, 4.25d0,                  
     &   3000.0d0, 5.25d0, 3750.0d0, 6.25d0, 4500.0d0, 7.250d0,                 
     &      1.e20, 7.75d0 /                                                     
      data tab82/                                                               
     &    750.0d0, 2.75d0,  1500.0d0, 3.75d0,  2250.0d0, 4.75d0,                
     &   3000.0d0, 5.75d0,  3750.0d0, 6.75d0,     1.e20, 7.75d0/                
      data tabm/                                                                
     &   1500.0d0, 2.75d0,  3000.0d0, 3.75d0,  4500.0d0, 4.75d0,                
     &   6000.0d0, 5.75d0,  7500.0d0, 6.75d0,     1.e20, 7.75d0/                
      data tab88/                                                               
     &    750.0d0, 2.55d0,  1500.0d0, 3.5d0 ,  2250.0d0, 4.4d0,                 
     &   3000.0d0, 5.35d0,  3750.0d0, 6.25d0,     1.e20, 7.2d0/                 
      data tabm88/                                                              
     &   1500.0d0, 2.55d0,  3000.0d0, 3.5d0 ,  4500.0d0, 4.4d0,                 
     &   6000.0d0, 5.35d0,  7500.0d0, 6.25d0,     1.e20, 7.2d0/                 
      data tab96/                                                               
     &    750.0d0, 2.55d0,  1500.0d0, 3.5d0 ,  2250.0d0, 4.4d0,                 
     &   3000.0d0, 5.35d0,  3750.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tabm96/                                                              
     &   1500.0d0, 2.55d0,  3000.0d0, 3.5d0 ,  4500.0d0, 4.4d0,                 
     &   6000.0d0, 5.35d0,  7500.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tab97/                                                               
     &    750.0d0, 2.3d0 ,  1500.0d0, 3.3d0 ,  2250.0d0, 4.2d0,                 
     &   3000.0d0, 5.2d0 ,  3750.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tabm97/                                                              
     &   1500.0d0, 2.3d0 ,  3000.0d0, 3.3d0 ,  4500.0d0, 4.2d0,                 
     &   6000.0d0, 5.2d0 ,  7500.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tab01/                                                               
     &    863.0d0, 2.3d0 ,  1726.0d0, 3.3d0 ,  2588.0d0, 4.2d0,                 
     &   3450.0d0, 5.2d0 ,  4313.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tabm01/                                                              
     &   1726.0d0, 2.3d0 ,  3450.0d0, 3.3d0 ,  5176.0d0, 4.2d0,                 
     &   6900.0d0, 5.2d0 ,  8626.0d0, 6.0d0 ,     1.e20, 7.0d0/                 
      data tab06/                                                               
     &   1000.0d0, 2.3d0 ,  2000.0d0, 3.3d0 ,  3000.0d0, 4.2d0,                 
     &   4000.0d0, 5.2d0 ,  5500.0d0, 6.0d0 ,     1.e20, 6.98d0/                
      data tabm06/                                                              
     &   2000.0d0, 2.3d0 ,  4000.0d0, 3.3d0 ,  6000.0d0, 4.2d0,                 
     &   8000.0d0, 5.2d0 , 11000.0d0, 6.0d0 ,     1.e20, 6.980d0/               
c Utah SB 9 of 1979 raised the age 65 cap starting in 1980.
c https://tax.utah.gov/commission/decision/02-0902.pdf#page=7
c https://files.tax.utah.gov/tax/esu/history/history.pdf#page=201
      data pnsion/                                                              
     &   10*4800d0,2500d0,20*4800d0,
     &   3*4800d0,7*6000d0,3600d0,6000d0,
     &   19*7500.0d0/            
c Qualified Exempt Taxpayer Worksheet
      data ylow/
     8  5480.d0,10900.d0, 8000.d0,  5700.d0,11400.d0, 8350.d0,
     &  5700.d0,11400.d0, 8350.d0,  5950.d0,11900.d0, 8700.d0,
     2  5950.d0,11900.d0, 8700.d0,  6100.d0,12200.d0, 8950.d0,
     4  6200.d0,12400.d0, 9100.d0,  6300.d0,12600.d0, 9300.d0,
     6  6300.d0,12600.d0, 9300.d0,  6350.d0,12700.d0, 9350.d0,
     8 12000.d0,24000.d0,18350.d0, 12200.d0,24400.d0,18000.d0,
     & 12400.d0,24800.d0,18650.d0, 12500.d0,25100.d0,18800.d0,
     2 12950.d0,25900.d0,19400.d0, 13850d0 ,27700d0 ,20800d0,                                             
     4 14600d0,  29200d0, 21923.d0, 15750d0,31500,23625/
      data percen/10*1.0d0, .0d0, .33d0,19*.5d0/                                

c      dimension ssbencra(2,2021:last)
c      data ssbencra/
c     1 30000,50000, 37000,62000, 31,000,45000,	
c     4 75000,37500, 54000,90000/

      rt=0.                                                                     
      retded=0.
      fedtax=0.
      exemp=0.
      deduc=0.
      tx=0.
      xcred=0d0
      encr=0d0
      credtx=0d0
      ssbcrd=0d0
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      deduc = 0.                                                                
      phas92=100000.d0/sep                                                      
      if(law.ge.1992.and.law.le.2007)                                           
     & phas92=100000.*aif92(law)/sep                                            
c Algorithm mirors structure on actual tax form                                 
      agi=c(2)                                                             
c Exemptions                                                                    
      if(law.lt.1987) then                                                      
         exemp = 750*c(68)                                                 
      else if(law.ge.1988.and.law.le.2017) then                                 
         exemp = c(83)*.75d0                                               
      else if(law.ge.2018) then                                                 
         exemp  = d(8)*xmp(law)
         if(d(105).gt.0d0.and.d(101).ge.2005d0) exemp=0d0
      endif                                                                     
      if (law.le.2007) then                                                     
c Deductions                                                                    
         xitded=max(0.0d0,c(24)*c(26)-d(50))                       
         if(law.le.1986) then                                                   
            stded=twn(.15*agi,1300.d0/sep,2000.d0/sep)*                         
     &      (xif(law.gt.1980,-c(26)) + 1.)                                 
         elseif(in(law,1987,2024)) then 
            if(c(26).gt.0.0d0) then                                        
              stded=0                                                           
            else
              stded=c(3)                                                   
            endif                                                               
         elseif(law.ge.2025) then                                                                    
            if(c(26).gt.0.0d0) then                                        
              stded=0                                                           
            else
              stded=c(177)                                                   
            endif                                                               
         endif                                                                  
         deduc=max(xitded,stded)                                                
c Federal Tax deduction                                                         
         fedtax=max(0.0d0,c(70)+d(42)+d(39)+c(52)-              
     &    c(58))*percen(law)                                               
c State Tax refund included in Federal Income                                   
         stref=d(22)                                                         
c Retirement limits are per filer. A dependent has d(7)=0.
c UT HB 103 (1987) and UT Code 59-10-114(3)(a).
c https://files.tax.utah.gov/tax/esu/history/history.pdf#page=205
c https://le.utah.gov/~2005/bills/hbillenr/HB0102.pdf#page=23
         filers = max(1.d0,d(7))
         retded = 0.                                                            
         nold = int(d(9))                                                    
         divren = d(12)+d(14)+d(73)                                    
         retinc = d(20)+d(72)+c(79)+divren*min(1.0d0,d(9))        
c Under 65 only the recipient has the pension. Both may have
c taxable Social Security. The age deduction stays per person.
         cap=pnsion(law,1)
         own=min(cap,d(20)+d(72)+c(79)/2)+min(cap,c(79)/2)
         if(law.ge.1988) then                                                   
            if(mst.eq.1.or.mst.eq.5) then                                       
               phase = 25000.d0                                                 
            else                                                                
               phase = 32000.d0/sep                                             
            endif                                                               
            ret = max(0.0d0,c(2) - phase)                                  
            if(nold.eq.0.and.retinc.gt.0) then                                  
c if a taxpayer or both a taxpayer and his wife are under the age 65,           
c they are eligible for retirement income deduction only if they have           
c qualifying income                                                             
               quainc = min(retinc,pnsion(law,1))                               
               retded = max(0.0d0,-.5*ret + filers*quainc)
               if(lone.gt.0.and.d(20)+d(72).gt.0d0)
     &            retded=max(0d0,own-.5d0*ret)
            else if(nold.eq.1) then                                             
               retded = max(0.0d0,-.5*ret + pnsion(law,2))                      
            else if(nold.eq.2) then                                             
               retded = max(0.0d0,-.5*ret + 2*pnsion(law,2))                    
            endif                                                               
c I can't distinguish if one of the spouses is 65 and older and                 
c another one is under 65 with a qualifying income. So I got only               
c a case when one spouse is 65 and older and another without                    
c qualifying income                                                             
         else                                                                   
            divren = d(12)+d(14)+d(73)                                 
            retinc = d(20)+d(72)+c(79)+                              
     &       divren*min(1.0d0,d(9))                                          
            if(nold.eq.0) then                                                  
               retded=twn(retinc,0.0d0,filers*pnsion(law,1))
               if(lone.gt.0.and.d(20)+d(72).gt.0d0) retded=own
            else if(nold.eq.1) then                                             
               retded=twn(retinc,0.0d0,pnsion(law,2)+(filers-1)
     &          *pnsion(law,1))                                                 
            else                                                                
               retded=twn(retinc,0.0d0,filers*pnsion(law,2))
            endif                                                               
         endif                                                                  
c State Tax Declaration Phaseout                                                
         tx=0                                                                   
c TC-40 line 5 adds back only the state tax actually deducted.
c Use the federal proration once on the 2001 worksheet return.
         if(law.eq.2001.and.d(101).eq.2001d0.and.
     &      d(105).gt.0d0) then
            xitded=max(0d0,c(24)*c(26)-utline14(d,c,law))
            deduc=max(xitded,stded)
         elseif(xitded.gt.stded) then
            if(law.ge.1993) then                                                
               ag=max(0.0d0,c(2))                                          
               xlin4=max(0.0d0,d(49)-.075*ag)                                
               xlin8=d(50)+d(51)+d(46)                                 
               xlin11=d(53)                                                  
c Section 68(c)(2) excludes investment interest from the
c deductions used to prorate the state income tax reduction.
               xlin12=d(56)+d(53)
               xlin16=d(58)+d(59)+d(60)                                
               xlin17=max(0.0d0,d(61)-.1*ag)                                 
               xlin18=d(26)                                                  
               xlin24=max(d(27)+d(63)-.02*ag,0.0d0)                       
               xlin25=d(66)                                                  
               xtot=xlin4+xlin8+xlin12+xlin16+xlin17+xlin18+xlin24+             
     &          xlin25                                                          
               xdiff=xtot-xlin4-xlin11-xlin17                                   
               if(xdiff.gt.0.) then                                             
                  xdiff2=c(2)-phas92                                       
                  if(xdiff2.gt.0.) then                                         
                     xconst=min(.8*xdiff,.03*xdiff2)                            
                     xlin26=xtot-xconst                                         
                     xprop=(xdiff-(xtot-xlin26))/xdiff                          
                     tx=d(50) - xprop*d(50)                               
                  endif                                                         
               endif                                                            
            endif                                                               
         endif                                                                  
         taxinc=max(0.0d0,agi-retded-stref-fedtax-exemp-deduc+tx)
         if(mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) then                  
           if(law.lt.1988) then                                                 
             call look(tabm,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)              
           else if(law.ge.1988.and.law.le.1995) then                            
             call look(tabm88,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)            
           else if(law.eq.1996) then                                            
             call look(tabm96,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)            
           else if(law.ge.1997.and.law.le.2000) then                            
             call look(tabm97,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)            
           else if(law.ge.2001.and.law.le.2005) then                            
             call look(tabm01,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)            
           else if(law.ge.2006.and.law.le.2007) then                            
             call look(tabm06,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)            
           endif                                                                
         else                                                                   
           if(law.lt.1982) then                                                 
             call look(tabs,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)              
           else if(law.ge.1982.and.law.le.1987) then                            
             call look(tab82,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)             
           else if(law.ge.1988.and.law.le.1995) then                            
             call look(tab88,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)             
           else if(law.eq.1996) then                                            
             call look(tab96,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)             
           else if(law.ge.1997.and.law.le.2000) then                            
            call look(tab97,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)              
           else if(law.ge.2001.and.law.le.2005) then                            
            call look(tab01,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)              
           else if(law.ge.2006.and.law.le.2007) then                            
            call look(tab06,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)              
           endif                                                                
         endif                                                                  
c 2007 alternative single rate tax                                              
         if(law.eq.2007) then                                                   
           stax = max(0.0d0,agi - stref)*.0535                                  
           statax = min(stax,statax)                                            
         endif   
         if(law.ge.2008) then 
            if(agi.lt.ylow(msi(mst),law)/sep) statax=0.d0
         endif
         taxbc=statax
c  Non-refundable Credits                                                        
c  Credit for energy systems installation                                       
         encr=0.                                                                
         if(law.ge.1980.and.law.le.1985) then                                   
            encr = twn(d(38)*.6,0.0d0,1000.0d0)                              
         else if(law.ge.1986) then                                              
            encr = twn(d(38)*1.4,0.0d0,1500.0d0)                             
         endif                                                                  
         statax = max(0.0d0,statax-encr)                                        
         if(law.eq.1988.and.statax.le.80)                                       
     &     xcred=twn(.125*statax,0.0d0,10.0d0)                                  
         statax = max(0.0d0,statax-xcred) 
         credit=encr+xcred
      else if(law.ge.2008) then                                                 
c 2008+ Utah tax law changed. The dual tax calculation no longer applies        
c  xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx                                          
         taxinc = max(0.0d0,agi-d(22))                                       
         rt = .05d0                                                             
         if(law.ge.2018) rt = rate(law)                                         
         statax = rt * taxinc                                                   
c TC-40 line 21: no Utah tax when the federal AGI isn't over the
c federal standard deduction and, through 2017, the exemptions.
         if(wcent(cleanfagi(d,c),d).le.
     &      wcent(utexempt(d,c,law),d)) statax=0d0
         taxbc=statax
         credtx=utcredit(d,c,law,exemp,taxinc)

c Retirement credit
c Utah Code 59-10-1019, TC-40C parts 2-4. Born by 1952.
c Split shared income between eligible filers before each cap.
         if(law.le.2016) then
            retinc=d(20)+d(72)
            call penalloc(d,retinc,law-1952,share(1),share(2))
c Retirement benefits of Social Security start at 62.
            call benalloc(d,c(79),62,ssben(1),ssben(2))
            do i=1,2
               if(d(204+i).ge.62) share(i)=share(i)+ssben(i)
            enddo
c The input doesn't say who gets a pension or benefits. If one
c spouse is 65 or older and the other isn't, they are the older's.
            if(max(d(205),d(206)).ge.65d0.and.
     &         min(d(205),d(206)).lt.65d0) then
               do i=1,2
                  if(d(204+i).lt.65d0) share(i)=0d0
               enddo
            endif
         endif
         crdmax=0d0
         do i=1,merge(2,1,mst.eq.2)
            age=d(204+i)
            if(law-age.gt.1952) cycle
            if(age.ge.65) then
               crdmax=crdmax+450d0
            else if(law.le.2016) then
               crdmax=crdmax+min(288d0,.06d0*max(0d0,share(i)))
            endif
         enddo
         retcrd = 0.d0
         if(crdmax.gt.0d0) then
           if(mst.eq.1) then                                                    
              phase = 25000.d0                                                  
           else                                                                 
              phase = 32000.d0/sep                                              
           endif                                                                
           phsout = max(0.0d0,agi - phase)*.025                                 
           retcrd = max(0.0d0,crdmax - phsout)
         endif

c ignore age 62 requirement.
c UT social security benefits credit (ignoring tax-exempt interest)
c Why does taxact not include this credit?
         ssbcrd = 0.d0
         if(law.ge.2021.and.c(79).gt.0) then
            aif=aif21(law)/aif21(2021)
            x06 = agi
            x07 = c(79) * rate(law)
            x08 = aif*50000.d0 / sep
            if(mst.eq.1) x08 = aif*30000.d0
            x09 = max(0.d0,x06-x08)
            x10 = x09 * 0.025d0
            ssbcrd = max(0.d0,x07-x10)
         endif
         if(c(79).gt.0) then                                               
           crdmax = 288 * (d(7)-d(9))   
         endif
         credit = max(retcrd,ssbcrd)
      endif

c Earned Income Credit
      earncr=0d0                                                     
      if(law.ge.2022) then 
         earncr=.2*c(59)
      endif

c Child Tax Credit 
      if(law.ge.2024) then 
         if(numlt(4,d).ge.1) then
            if(d(7).eq.2) then 
               exc=max(0d0,agi-54000d0)
            else
               exc=max(0d0,agi-45000d0)
            endif 
            ctc=max(0d0,1000*numlt(4,d)-.1*exc)
         endif
      endif
      credit=credit+earncr+ctc+credtx
      statax=max(0d0,statax-credit)
      return                                                                    
      end                                                                       
c Qualified Exempt Taxpayer Worksheet, TC-40 line 21, from 2008. A
c filer whose federal AGI isn't over this amount owes no Utah tax.
c https://files.tax.utah.gov/tax/forms/2025/tc-40inst.pdf#page=9
      double precision function utexempt(d,c,law)
      implicit double precision (a-h,o-z)
      integer sep
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      common /data51/ d51
c The federal amount for age or blindness of an unmarried filer.
      double precision ageadd(1987:2025)
      data ageadd/3*750,800,850,2*900,2*950,2*1000,2*1050,2*1100,
     &   2*1150,1200,2*1250,1300,1350,2*1400,2*1450,1500,4*1550,
     &   1600,2*1650,1700,1750,1850,1950,2000/
      mst=int(d(2))
      iyr=int(d(101))
      sep=1
      if(mst.eq.3.or.mst.eq.6) sep=2
c The federal standard deduction without the part for age or
c blindness.
      nf=int(filing(mstsurv(mst),1.,2.,3.,2.))
      utexempt=zbrack(nf,law)/sep
c "If your standard deduction was limited, enter the amount
c allowed on your federal return": IRC 63(c)(5), a filer whom
c somebody else claims. From 2021 use the credit's basic amount
c even beside a federal year before zbrack begins.
      if(law.ge.2021.and.int(extnd(79)).ne.0) then
         utexempt=utstd(d,law,.false.)
      elseif(d(105).gt.0d0.and.iyr.ge.1987) then
         old=d(9)+d(10)
         allowed=c(177)-ageadd(min(iyr,2025))*old
c Federal 2008 and 2009 add property tax to the standard deduction.
         if(iyr.eq.2008.or.iyr.eq.2009)
     &      allowed=allowed-min(max(0d0,d51),max(1d0,d(7))*500d0)
c Federal 1987 has the full amount of 1988 for the old or blind.
         ifull=iyr
         if(iyr.eq.1987.and.old.gt.0d0) ifull=1988
         if(allowed.lt.zbrack(nf,ifull)/sep) utexempt=allowed
      endif
c Separate filer whose spouse itemizes.
      if(sep.eq.2.and.int(extnd(51)).eq.2) utexempt=0d0
c Line 3 from 2025: the deduction for seniors, federal Schedule
c 1-A, line 37. Federal years before 2025 have none (option 79).
      if(law.ge.2025) then
         if(int(extnd(79)).eq.0) then
            utexempt=utexempt+c(221)
         else
            utexempt=utexempt+utsenior(d,c)
         endif
      endif
c Through 2017 the worksheet adds the federal personal exemptions.
c A filer whom somebody else claims has none (d(7) is zero), and
c from 2005 none for children either (IRC 152(b)(1)).
      if(law.le.2017) then
         ndep=int(d(8))
         if(d(105).gt.0d0.and.iyr.ge.2005) ndep=0
         utexempt=utexempt+(d(7)+ndep)*exem(law)
      endif
      end

      subroutine uttax21(d,c,statax,law)                                  
c rate from str 13mar2024 guessed at aif21,xmp,ylow
      implicit double precision (A-H,O-Z)                                       
      integer sep                                                               
      logical in
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)
      logical claimed
      dimension xmp(2021:last),rate(2021:last)
c "social security credit worksheet" single/30000
      dimension aif21(2021:last)
      data aif21/1d0,1.24d0,1.5d0,1.5d0,1.8d0/         
      data xmp/
     1 1750.d0,1802.d0,1941d0,2046d0,las*2111d0/                                    
      data rate/.0495d0,.0485d0,.0465d0,.0455d0,las*.045d0/ 

      rt=0.                                                                     
      retded=0.
      fedtax=0.
      exemp=0.
      deduc=0.
      tx=0.
      xcred=0d0
      encr=0d0
      credtx=0d0
      ssbcrd=0d0
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      deduc = 0.                                                                

c Algorithm mirors structure on actual tax form                                 
      agi=c(2)                                                             

c Exemptions                                                                    
      exemp  = d(8)*xmp(law)                                              
c TC-40 line 2c, from 2023: a dependent born in the year counts
c twice. An age between 0 and 1 is a child born in the year.
      if(law.ge.2023) exemp=exemp+xmp(law)*
     &   count(d(243:252).gt.0d0.and.d(243:252).lt.1d0)
c A claimed filer has none (IRC 152(b)(1)).
      claimed=d(105).gt.0d0.and.d(101).ge.2005d0
      if(claimed) exemp=0d0

c Compare whole cents, without the $.001 that the CLI adds to
c dividends. Keep unrounded federal AGI for the credit worksheets.
      fagi=cleanfagi(d,c)
c TC-40 line 21 counts dividends (and 1981 interest) excluded
c by the federal year under option 79. Keep fagi for the tax.
      exemptagi=fagi
      if(in(int(d(101)),1964,1986)) then
         paid=max(0d0,d(12)-eicdiv())
         divexc=100d0
         if(d(101).eq.1981d0) then
            paid=paid+max(0d0,d(14))
            divexc=200d0
         endif
         if(mst.eq.2) divexc=2d0*divexc
         exemptagi=fagi+min(paid,divexc)
      endif
      if(wcent(exemptagi,d).le.
     &   wcent(utexempt(d,c,law),d)) then
         statax=0.d0
         return
      endif
c Use unrounded income without the CLI dividend for both tax
c and the taxpayer credit.
      taxinc = max(0.0d0,fagi-d(22))
      rt = rate(law)                                         
      statax = rt * taxinc                                                   
      taxbc=statax
      gcred=utcredit(d,c,law,exemp,taxinc)

c Retirement credit
      ibyr1=99999
      ibyr2=99999
      if(d(205).gt.0) ibyr1=law-d(205)
      if(d(206).gt.0) ibyr2=law-d(206)
      retcrd = 0.d0
      if(ibyr1.le.1952.or.ibyr2.le.1952) then
         crdmax=0
         if(ibyr1.le.1952) crdmax=450
         if(ibyr2.le.1952) crdmax=crdmax+450           
         if(mst.eq.1) then                                                    
            phase = 25000.d0                                                  
         else                                                                 
            phase = 32000.d0/sep                                              
         endif                                                                
         phsout = max(0.0d0,fagi - phase)*.025
         retcrd = max(0.0d0,crdmax - phsout)
      endif

c ignore age 62 requirement.
c UT social security benefits credit (ignoring tax-exempt interest)
c Why does taxact not include this credit?
      ssbcrd = 0.d0
      if(c(79).gt.0) then
         aif=aif21(law)/aif21(2021)
c Remove the dividend from worksheet income. The rest of the
c change in AGI is the change in taxable Social Security.
         x06 = fagi
         divmark = agimill(int(d(101)))/stflate(d)
         ss = c(79) + (x06-(agi-divmark))
         x07 = max(0d0,ss) * rate(law)
         x08 = aif*50000.d0 / sep
         if(mst.eq.1) x08 = aif*30000.d0
c TC-40 for 2022, Social Security credit worksheet, line 8d.
         if(mst.eq.1.and.law.eq.2022) x08 = 37000.d0
         x09 = max(0.d0,x06-x08)
         x10 = x09 * 0.025d0
         ssbcrd = max(0.d0,x07-x10)
      endif
      credit = max(retcrd,ssbcrd)

c Earned Income Credit
      if(law.eq.2022) then 
         earncr=.15d0*c(59)
      elseif(law.ge.2023) then 
         earncr=.2*c(59)
      else
         earncr=0d0
      endif

c Child Tax Credit 
c 59-10-1047(1)(e): 2024 ages 1-3 (2023 ch 462), 2025 under 6
c (2025 ch 407, retrospective to 2025).
c A claimed filer has no dependents for IRC 24 (IRC 152(b)(1)).
      if(law.ge.2024.and..not.claimed) then
         ncage=4
         if(law.ge.2025) ncage=6 
c A section 24(h)(4) other dependent also meets the credit
c requirement. Apply Utah's age limit to the original ages.
         nkids=ndeplt(ncage,d)
c Only individual ages identify babies. Keep the dep6 estimate.
         if(law.eq.2024) nkids=nkids-
     &      count(d(243:252).gt.0d0.and.d(243:252).lt.1d0)
         if(nkids.ge.1) then
c 59-10-1047(4): joint 54000, single or HOH 43000, separate 27000
c TC-40 child credit worksheet: surviving spouses use 43000
c in 2024 (8e) and 54000 in 2025 (8f).
            if(law.eq.2025.and.mstsurv(mst).eq.5) then
               exc=0d0
               if(wcent(fagi,d).gt.54000d0)
     &            exc=fagi-54000d0
            elseif(mst.eq.2) then
               exc=max(0d0,fagi-54000d0)
            elseif(mst.eq.3.or.mst.eq.6) then
               exc=max(0d0,fagi-27000d0)
            else
               exc=max(0d0,fagi-43000d0)
            endif 
            ctc=max(0d0,1000*nkids-.1*exc)
         endif
      else
         ctc=0d0
      endif
      credit=max(retcrd,ssbcrd)+earncr+ctc+gcred
      statax=max(0d0,statax-credit)
      return                                                                    
      end                                                                       
