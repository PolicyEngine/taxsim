

      subroutine metax77(d,c,statax,law)                                  
c 2024 from https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf
c guessed xmp,child,xitd,pended
      implicit double precision (A-H,O-Z)        
      parameter (last=2025,las=1)                               
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/data51/d51
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer txp,sep                                                           
      logical in,eicunder25
      dimension d(255),c(255),std(7)
      dimension xmp(1977:last),hylim(1977:1994,2),child(1977:last)
      dimension xmp18(2018:last),tab88(2,4),eicr(2000:last)
      dimension tab(2,8),xitmax(2013:last),tab77(2,8)
      double precision meitem,metrade
      dimension pended(2000:last),sft(1:3,2016:last),sfcr(1:4,2016:last)        
      double precision mxmp(2,3), sxmp(2,3), hxmp(2,3),iratax                   
      dimension ptfcp(2014:last),ptfcb(2014:last)
      dimension ptfca(0:2,2014:last),ptfcd(2014:last)
      double precision nmsta(2,3)                          
      dimension phaseda(2021:last)
      namelist/me20/x1,x2,x3,x4,x5,x7,x8,stded2,
     &  y1t,y1s,y2,y3,y4,y5t,y5s,
     &  crdnon,chcrn,encred,eicnon,xmpcrd,depnon,
     &  refcrd,eldcr,chcrr,stfc,ptfc,eicref,depref,base,
     &  pent,pens
c phaseda is line2 of itemized deduction worksheet over 83850.
      data phaseda/1.d0,1.0238d0,1.0915d0,las*1.1586d0,1.1926/
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
      data ptfcb/4*2000.d0,2*2050.d0,2*2100.d0,2200.d0,2300d0,
     4 2450d0,2550d0/

      data ptfca/
     4  600.d0, 900.d0,.5d0,   900.d0,600.d0,.5d0,
     6  600.d0, 900.d0,.5d0,   600.d0,600.d0,.5d0,
     8  750.d0,1200.d0,1.d0,  750.d0,1200.d0,1.d0,
     &  750.d0,1200.d0,1.d0, 1000.d0,1500.d0,1.d0,
     2 1000.d0,1500.d0,1.d0, 1000d0,1500d0,1d0,
     4 1000.d0,2000.d0,1.d0, 1000d0,2000.d0,1d0/
      data ptfcp/6*.06d0,2*.05d0,3*.04d0,las*.04d0/
      data ptfcd/4*2.d0,7*1.d0,las*1d0/
      data eicr/
     & 3*.05d0,3*.0492d0,3*.05d0,2*.04d0,9*.05d0,.12d0,.2d0,.25d0,           
     3 .25d0,.25d0,las*.25/
c Take value from worksheet for standard/itemized deduction line2
c and divide by 80000.               
      data xmp18/1.d0, 1.018d0,1.03625d0,1.048125d0,1.073,1.1491d0,
     4  1.215d0,1.25d0/                            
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
     4         24558d0,36837d0,49116d0,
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
     4            150d0,210d0,237d0,270d0,                                  
     5            155d0,215d0,250d0,280d0/                                  
c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/14*6000.d0,8*10000.d0,25000d0,30000d0,45864d0,
     5 48216d0/ 

c Maine itemized deductions are limited to (from quick facts in tax booklet) 
      data xitmax/27500.d0,27950.d0,28350.d0,28450.d0,28600.d0,29050.d0,          
     & 29550.d0,30050.d0,30400.d0,31150d0,33200d0,35000d0,36300d0/                                              

      data tab77/2000.d0,1.d0,4000.d0,2.d0,6000.d0,4.d0,8000.d0,6.d0,           
     & 10000.d0,7.d0,15000.d0,8.d0,25000.d0,9.d0,1.e20,10.d0/                   
      data tab88/6000.d0,2.d0,10000.d0,4.d0,16250.d0,6.d0,1.e20,8.0d0/          
      data mxmp/ 40000.0d0, 55.0d0, 50000.0d0, 65.0d0, 1.e20, 30.0d0/           
      data sxmp/ 20000.0d0, 55.0d0, 25000.0d0, 65.0d0, 1.e20, 30.0d0/           
      data hxmp/ 30000.0d0, 55.0d0, 37500.0d0, 65.0d0, 1.e20, 30.0d0/           
      data std/60.0d0,100.0d0,50.0d0,88.0d0,100.0d0,50.0d0,88.0d0/              
      data xmp/                                                                
     7        1000,1200,9*1000,0,2000,2050,6*2100,
     7        2150,2400,2750,13*2850,
     4        5*0.d0,4150.d0,4200.d0,2*4300.d0,4450.d0,4700d0,5000d0,
     5        5150/
c    *** missing values for 85, 86 and 89: guessed                              
      data hylim/4500.0d0, 3*5000.0d0, 5600.0d0, 3*6200.0d0,                    
     & 3*7400.0d0,7*0.0d0, 5000.0d0, 3*6000.0d0, 6700.0d0,                      
     & 3*7400.0d0,3*9200.0d0,7*0.0d0/                                           
      data child/
     & 9*.15d0,.16d0,.2d0,15*.25d0,3*.215d0,18*.25d0,.25d0,
     5 .25d0/                 
      mst = int(d(2))                                                        
      sep = 1                                                                   
      credit=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      txp=int(twn(d(7),1.0d0,2.0d0))                                         
c zero bracket amount for itemized deductions; 1988 law                         
      rt=0.                                                                     
c AGI                                                                           
      agi=c(2)  
      if(law.ge.1979)agi=agi-d(22)
      if(law.ge.1981)agi=agi-xjobs(d,law)                                    
c fed and maine have different div and int exclusions in 1981                   
      if(law.eq.1981) then                                                      
        agi=agi+divexc(d,c,law)                                         
c PL 1981 c. 463, Part C. Each individual gets the exclusion.
        agi=agi-min(d(12),100d0*txp)
      endif     
             
c Social Security benefits are not taxable in Maine                             
      ssben=c(79)
      if(law.ge.1984) agi=agi-c(79)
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
           stded=twn(.16*agi,2100.0d0,2900.0d0)                                   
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
         if(law.le.1988) then                                                     
            xitded=max(0.d0,c(24)-d(50))                                   
c  since everyone takes the standard credit, must subtract                      
c  standard deduc from itemized deducs in 1988                                  
            if(law.eq.1988) xitded=max(0.0d0,xitded- c(3))                    
         else if(law.ge.1989.and.law.le.2012) then                                
            xitded=max(0.0d0,c(24)-d(50))                                 
         elseif(law.ge.2018.and.d(105).gt.0d0) then
            xitded=meitem(d,c,xitmax(law))
         elseif(law.ge.2021) then
            xitded=min(xitmax(law),d(51)+d(54)+d(56))
         else
            statit=d(50)-d(50)*(c(30)-c(24))/c(30)
            xitded=min(xitmax(law),max(0d0,c(24)-statit))
         endif
         deduc = max(stded,xitded)                                                
      else                                                                      
         deduc = stded                                                            
      endif                     
c Remove sub-cent residue after netting the deduction (the same
c SE adjustment may occur in both). Preserve fractional changes
c from the Maine phaseouts for the one-cent marginal pass.
      full=deduc
      amount=agi-full
      if(law.ge.1989) amount=anint(100d0*amount)/100d0
      if(law.ge.2016.and.law.le.2017) then                                      
c Phase out of standard/itemized deductions for 2016 and 2017                   
        if(mst.eq.4.or.mst.eq.7) then                                           
          phased = 105000.d0                                                    
          thrsh = 112500.d0                                                     
        else                                                                    
          phased = 70000*max(1.d0,d(7))                                      
          thrsh = 75000*max(1.d0,d(7))                                       
        endif                                                                   
        if(agi.gt.phased)                                                       
     &  deduc = max(0.0d0,deduc - deduc*(agi-phased)/thrsh)                     
      endif                                                                     
      if(law.ge.2018) then                                                      

c Phase out of standard/itemized deductions for 2018                            
      phased = filing(mst,80000.,160000.,120000.,80000.)*xmp18(law)
         if(law.ge.2021) then
            phased = filing(mst,83850.,167700.,125750.,83850.)
            phased=phaseda(law)*phased
         endif
         if(agi.ge.phased) then
            x1=agi
            x2=phased
            x3=x1-x2
            x4=filing(mst,75000.,150000.,112500.,75000.)
            x5=min(1d0,x3/x4)
            x6=deduc
            x7=x6*x5
            x8=max(0d0,x6-x7)
            deduc=x8
            stded2=stded-stded*x5
         endif
      endif
c  Exemptions                                                                   
c  exemptions are a credit in 1988; xmp(1988)=0                                 
      if(law.le.2012) then                                                      
         exemp=c(68)*xmp(law)+xif(law.eq.1988,((d(9)+d(10))          
     &    *xmp(law)))                                                           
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
               excess=max(0d0,anint(c(2)*100d0)/100d0-threshold)
               steps=ceil(excess/(2500d0/sep))
               exemp=exemp*max(0d0,1d0-steps*.02d0)
            endif
         endif
      else if(in(law,2018,last)) then                                                 
         exemp = xmp(law)*txp     
         phasex = filing(mst,266700.,320000.,293350.,160000.)*xmp18(law)        
         if(agi.gt.phasex) then                                                 
            exemp=exemp*(1d0-min(1.d0,(agi-phasex)/(125000d0/sep)))        
         endif
         if(d(105).gt.0.d0) exemp = 0.d0 
      else
         exemp=0d0                                    
      endif                                                                     

      taxinc=max(0d0,amount+(full-deduc)-exemp)
c before 1978, heads of household are taxed at the single rate                  
      if(law.ge.1977.and.law.le.1987) then                                      
         do 1000 i=1,8                                                          
         do  999 j=1,2                                                          
            tab(j,i) = tab77(j,i)                                               
999      continue                                                               
1000     continue                                                               
      endif                                                                     
      if(law.le.1987.and.law.ge.1978) then                                      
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
          else if(law.eq.1984) then                                             
             tab(2,2) = 1.975                                                   
             tab(2,3) = 2.95                                                    
             tab(2,4) = 5.75                                                    
             tab(2,5) = 6.85                                                    
             tab(2,6) = 7.92                                                    
             tab(2,7) = 9.14                                                    
          else if(law.eq.1985) then                                             
             tab(2,3) = 2.9                                                     
             tab(2,4) = 5.6                                                     
             tab(2,5) = 6.75                                                    
             tab(2,6) = 7.88                                                    
             tab(2,7) = 9.1                                                     
          else if(law.eq.1986) then                                             
             tab(2,3) = 2.85                                                    
             tab(2,4) = 5.45                                                    
             tab(2,5) = 6.7                                                     
             tab(2,6) = 7.84                                                    
             tab(2,7) = 9.08                                                    
          else if(law.eq.1987) then                                             
             tab(2,3) = 2.8                                                     
             tab(2,4) = 5.3                                                     
             tab(2,5) = 6.65                                                    
             tab(2,6) = 7.82                                                    
             tab(2,7) = 9.05                                                    
          endif                                                                 
      endif                                                                     
      if(law.le.1988) then
         texp=filing(mst,1.,2.,1.5,1.)
         tinc=taxinc/texp
         if(law.eq.1988) then
            call look(tab88,tinc,4,n,stat,1d0,0d0,rt,d)
         else
            call look(tab,tinc,8,n,stat,1d0,0d0,rt,d)
         endif
         statax=stat*texp
      else
         call meschedule(law,mst,taxinc,rt,statax)
      endif
c ---------------------------------------------------                           
c    Extra Tax                                                                  
      amt=0.                                                                    
      if(c(70).gt.0.) then                                                 
       if(law.le.1985) then                                                     
          amt=.15*max(0.0d0,c(70)-c(28))                              
       else if (law.ge.1986.and.law.le.1990) then                               
          amt=max(0.0d0,.03*c(69)-statax)                                  
       else if (law.ge.1991.and.law.le.2011) then                               
c The Maine minimum tax on individuals is eliminated for tax years beginning aft
          amt=.27*max(0.0d0,c(70)-c(28))                              
       endif                                                                    
      endif                                                                     
      iratax=0.0d0                                                              
      if(law.ge.1986)iratax=.15*d(42)                                        
      statax=statax+amt+iratax                                                  
      taxbc = statax
c  Credits                                                                      
c The Maine EITC is nonrefundable 2000-2015 and 2016+ refundable                
c 2020 Maine eic eligibility includes childless people 18-24 y.o.               
      earncr = 0d0                                                               
      if(law.ge.2000.) then
         earncr = eicr(law)*c(59)
      endif
      if(in(law,2020,2021).and.eicunder25(d,18)) then
         earncr=eicr(law)*c(188)
      endif                                     
c Section 5219-SS follows IRC 24. A dependent cannot claim
c another dependent (IRC 152(b)(1)).
      depcrd=0d0
      if(law.ge.2018.and.d(105).eq.0d0) then
         xcess=max(0d0,agi-200000d0*d(7))
         depcrd=max(0d0,300d0*d(8)-xcess*7.5d0/1000d0)
      endif
      ctc=depcrd
c Section 5219-A. Limit the credit to tax due on the 1989+
c returns. Keep the earlier calculation and stop after repeal.
      eldcr=0d0
      if(in(law,1978,1988)) eldcr=.2*c(54)
      if(in(law,1989,2015)) eldcr=.2d0*c(54)
c  Energy System Credit                                                         
      encred=0.                                                                 
      if(law.ge.1979.and.law.le.1988)encred=min(d(38)*1.3,100.0d0)           
c Child Care Credit (up to $500 refundable)                                     
      if(law.eq.2021) then
         chcr=child(law)*c(176)
c         chcr=child(law)*c(81)
      else
         chcr=child(law)*c(53)            
c         chcr=child(law)*c(81)            
      endif
c refundable part                                                               
      chcrr = min(500.0d0,chcr)                                                 
c non-refundable part                                                           
      chcrn = chcr - chcrr      
      credit = eldcr + encred + chcrn + depcrd
       if(law.ge.2000.and.law.le.2015) credit = credit + earncr

c Property tax credit                                                           
      pcred=0.                                                                  
      ptax=max(d(51),.25*d(160))                                          
      qual=0.                                                                   
      if(d(25).gt.0)qual=1.                                                  
      if(law.le.1987) then
        hy=max(0d0,d(159))                                                      
        if(hy.le.hylim(law,txp)) then                                    
          if(law.eq.1977) then                                                  
            pcred=twn(ptax-.1*max(0.0d0,d(159)-3000.),0.0d0,400.0d0)         
            pcred=pcred*twn(d(9),0.0d0,1.0d0)                                
          else if(law.ge.1978.and.law.le.1987) then                             
            pcred=twn(ptax,0.0d0,400.0d0)                                       
            pcred=pcred*twn(d(9)+d(10)+qual,0.0d0,1.0d0)                  
          endif                                                                 
        endif                                                                   
      else if(law.eq.1988) then                                                 
        if(d(9)+d(10).gt.0) then                                          
          if(txp.eq.1) then                                                     
            if(d(159).le.6800)pcred=min(400.0d0,ptax)                        
            if(d(159).gt.6800.and.d(159).le.7000)                         
     &                 pcred=min(300.0d0,.75*ptax)                              
            if(d(159).gt.7000.and.d(159).le.7200)                         
     &                 pcred=min(200.0d0,.50*ptax)                              
            if(d(159).gt.7200.and.d(159).le.7400)                         
     &                 pcred=min(100.0d0,.25*ptax)                              
          else if(txp.eq.2) then                                                
            if(d(159).le.8100)pcred=min(400.0d0,ptax)                        
            if(d(159).gt.8100.and.d(159).le.8500)                         
     &                 pcred=min(300.0d0,.75*ptax)                              
            if(d(159).gt.8500.and.d(159).le.8800)                         
     &                 pcred=min(200.0d0,.50*ptax)                              
            if(d(159).gt.8800.and.d(159).le.9200)                         
     &                 pcred=min(100.0d0,.25*ptax)                              
          endif                                                                 
        endif                                                                   
c          there is a table for people with hy.lt.28000                         
      else if(law.ge.1989) then                                                 
        pcred=0.                                                                
      endif                                                                     
      pcred=pcred*twn(d(9)+d(10),0.0d0,1.0d0) 
c 2013+ Refundable Property Tax Fairness Credit (PTFC)                          
c      tix = max(0.d0,c(65)+d(91)-c(79)+d(41)                   
c     &  - min(0.d0,c(6))-min(0.d0,d(17))-min(0.d0,c(8)))          
      ti = max(0.d0,c(65)+d(91))                                        
      nexem = int(c(68))                                                   
      ptfc = 0.                                                                 
      agix = max(0.d0,agi)                                                   
      if(law.eq.2013.and.nexem.gt.0) then                                       
         bagix = .1*agix                                                        
         base = d(51) + .25*.85*d(160)                                    
         if(law.ge.2021)base = d(51) + .15d0*d(160)
         if(agix.le.40000.and.base.gt.bagix) then                               
           ptfc = min(300.d0/sep,.4*(base - bagix))                             
           if(d(9).gt.0) ptfc = min(400.d0/sep,.4*(base - bagix))            
         endif                                                                  
      else if(law.ge.2014) then                
         base=ptfcb(law)
         ptax=d(51)+.15d0*d(160)
c In the 2016 repeal year use the original tax on the home
c for this credit only, including on the federal standard trial.
         if(law.eq.2016) ptax=d51+.15d0*d(160)
         if(law.ge.2017) then 
           if(mst.eq.4.and.d(8).eq.1.d0) base=base*1.31d0
           if(mst.eq.4.and.d(8).gt.1.d0) base=base*1.62d0
           if(mst.eq.2.and.d(8).eq.0.d0) base=base*1.31d0
           if(mst.eq.2.and.d(8).ge.1.d0) base=base*1.62d0
         elseif(in(law,2014,2016)) then
           if(mst.ne.1.and.d(7)+d(8).le.2.d0) base=base*1.3/sep
           if(mst.ne.1.and.d(7)+d(8).gt.2.d0) base=base*1.6/sep
         endif
          if(law.ge.2024.and.d(9).ge.1d0) base=4000d0
         base=min(ptax,base)
         agix=max(0d0,c(2)+d(91)-c(79))+.5d0*c(175)
c Section 5219-KK(1)(D). Add back the capital and Schedule E
c losses in AGI, trade losses and deductions including half SE
c tax. There was no excess business loss limit in 2016.
         if(law.eq.2016) agix=max(0d0,c(2)+c(17)+d(91)-c(79)
     &      -min(0d0,c(6))-min(0d0,c(8))
     &      -min(0d0,metrade(d,int(extnd(49)))))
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
      bloss=min(0d0,d(17)+d(211)+d(212)+d(213)+d(214)+d(215))            
      tis=c(2)-bloss+c(17)+d(91)-c(79)-min(0.0d0,c(6))         
      if(law.eq.2020) then                                                      
        tis = tis + d(82) - c(78)                                       
      endif                                                                     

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
         exc=max(0d0,tis-sft(nmst,law))           
        if(exc.gt.0d0) then 
            step=nmsta(1,nmst)
            pout=nmsta(2,nmst)         
            steps=ceil(exc/step)
            poamt=steps*pout
         endif
         stfc=max(0d0,sfcr(nexem,law)-poamt)
      endif
      if(d(105).gt.0.d0) stfc=0                       
      xmpcrd=0d0
      if(law.eq.1987)xmpcrd=(d(7)+d(8)+d(9)+d(10))*9.        
      if(law.eq.1978) then                                                      
        xmpcrd=max(0.0d0,min(d(160),32.0d0),                          
     &   min(64.0d0,d(51)))   
      endif   
 
c standard deduction credit for 1988 
      stdcrd=0d0                                           
      if(law.eq.1988) then                
         agip=max(agi,0d0)                                      
         stdcrd=twn(.02*c(37),10.0d0,std(mst))                       
         if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                               
           stdcrd=tablki(sxmp,3,agip,d)
         else if(mst.eq.4.or.mst.eq.7) then                                      
           stdcrd=tablki(hxmp,3,agip,d)                                 
         else                                                                    
           stdcrd=tablki(mxmp,3,agip,d)                                 
         endif                                                                   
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
      crdnon=chcrn+encred+eicnon+xmpcrd+depnon
      if(law.ge.1989) crdnon=crdnon+eldcr
c Section 5219-N. Same limit for all statuses. No credit for
c dependents or minimum-tax filers. Keep tax before credits.
      if(in(law,1997,2012).and.d(105).eq.0d0.and.amt.eq.0d0
     &   .and.anint(100d0*taxinc).le.200000d0) crdnon=taxbc
      crdnon=twn(crdnon,0d0,taxbc)
      refcrd=chcrr+stfc+ptfc+eicref+depref
      if(law.lt.1989) refcrd=eldcr+refcrd
      statax=max(0d0,taxbc-crdnon)
      statax=statax-refcrd
      credit=crdnon+refcrd
c https://www.maine.gov/governor/mills/relief-checks
      rebate=0.d0        
      if(law.ge.2021.and.d(105).eq.0.d0) then
         agilim=100000.d0*d(7)
         if(d(2).eq.4) agilim=150000.d0 
         if(c(2).lt.agilim) then
            rebate=850.d0*d(7)
         else
            rebate=0.d0
         endif
      endif
      rebate=rebatef(rebate,law,2021,2022)
      statax=statax-rebate
      chcr=chcrr+chcrn
      pcred=pcred+ptfc    
      if(int(extnd(30)).eq.120) write(*,me20)
      return                                                                    
      end                                                                       
      subroutine metax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call metax77(d,c,statax,law)
      else
         call metax22(d,c,statax,law)
      endif
      return
      end
      subroutine metax22(d,c,statax,law)                                  
c 2024 from https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf
c guessed xmp,child,xitd,pended
      implicit double precision (A-H,O-Z)        
      parameter (last=2025,las=1)                               
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/me20/agi,ssagi,p1,p2,p3,p4,p5,excpen,p6,p7,p8,
     &  mst,m124,numd,agix,is65,x3,x5a,x5c,x5d,x5e,x6,x8,x9,x10,x11,
     & x12,pcred,chcrr,nexem,nmst,stfc,poamt,earncr,phased,
     & deduc, ssben,ssbs,ssbt,crdnon,crdref,rebate,penex,
     & x3p,x4p,x5p

      integer txp,sep                                                           
      logical in,eicunder25
      dimension d(255), c(255)               
      dimension xmp(2022:last),xmp18(2022:last)                
      dimension xitmax(2022:last)
      double precision meitem
      dimension pended(2022:last),sft(1:3,2022:last),sfcr(0:3,2022:last)        
      double precision iratax                   
      dimension ptfcp(2022:last),ptfcb(2022:last)
      dimension ptfca(0:2,2022:last)
      double precision nmsta(2,3)                          
      dimension phaseda(2022:last)
c phaseda is line2 of itemized deduction worksheet over 83850.
      data phaseda/1.0238d0,1.0915d0,1.1586d0,1.1926/
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
      data ptfcb/2200.d0,2300d0,2450d0,2550d0/

      dimension m124a(7)                                                  
      data m124a/1,3,1,2,1,1,1/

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

c Take value from worksheet for standard/itemized deduction line2
c and divide by 80000.               
      data xmp18/1.073,1.1491d0,1.215d0,1.25d0/                            

c Sales Tax Fairness income limits from tables in PTFC/STFC instructions.
c               s        hoh      joint
      data sft/                                      
     2         21850.d0,32800.d0,43700.d0,
     3         23300d0,34950d0,46600d0,
     4         24558d0,36837d0,49116d0,
     5         25450d0,38200d0,50950d0/
c                 s      1dep   2dep   3+deps                                      
      data sfcr/                                  
     2            130.d0,185.d0,210.d0,240.d0,                                  
     3            140.d0,200.d0,225.d0,255.d0,
     4            150d0,210d0,237d0,270d0,                                  
     5            155d0,215d0,250d0,280d0/                                  

      dimension penmax(2022:last)
      data penmax/25000,30000,45864,48216/

c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/ 25000d0,30000d0,45864d0,48216d0/ 

c Maine itemized deductions are limited to (from quick facts in tax booklet) 
      data xitmax/31150d0,33200d0,35000d0,36300d0/                                              

      data xmp/4450,4700,5000,5150/
      mst = int(d(2))                                                        
      sep = 1                                  
      gcred=0                                 
      credit=0.d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      txp=int(twn(d(7),1.0d0,2.0d0))                                         
c zero bracket amount for itemized deductions; 1988 law                         
      rt=0.    


c AGI                                                                           
      fagi=c(2)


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
      fullpen=penex
c Section 5122(2)(M-3), Schedule 1S. Thresholds first index
c after 2025. Separate returns phase out over $50,000.
      if(law.ge.2025) then
         thres=filing(mst,125000.,250000.,187500.,125000.)
         frac=twn((fagi-thres)/(100000d0/sep),0d0,1d0)
         penex=penex-frac*penex
      endif


c AGI
      agi=fagi-c(79)-d(22)-penex

c Maine may use its standard amount even on a federal itemizer.
      call mestandard(d,c,law,mst,sep,stded)
      xitded=0d0
      if(int(c(26)).eq.1.and.c(30).gt.0d0) then
         if(d(105).gt.0d0) then
            xitded=meitem(d,c,xitmax(law))
         else
            xitded=min(xitmax(law),d(51)+d(54)+d(56))
         endif
      endif
      deduc=max(stded,xitded)
      full=deduc

c Phase out of standard/itemized deductions for 2018                            
      phased = filing(mst,83850.,167700.,125750.,83850.)
      phased=phaseda(law)*phased
      if(agi.ge.phased) then
         x4 = filing(mst,75000.,150000.,112500.,75000.)
         excess=max(0d0,agi-phased)
         deduc = deduc*(1.d0 - min(1.d0,excess/x4))
      endif

c  Exemptions                                                                   
      exemp = xmp(law)*txp     
      phasex = filing(mst,266700.,320000.,293350.,160000.)*xmp18(law)        
      if(agi.gt.phasex) then                                                 
         exemp=exemp*(1d0-min(1.d0,(agi-phasex)/(125000d0/sep)))        
      endif
      if(d(105).gt.0.d0) exemp = 0.d0 

c As in metax77, keep the phaseout changes at full precision.
      amount=fagi-c(79)-d(22)-fullpen-full
      amount=anint(100d0*amount)/100d0
      taxinc=max(0d0,amount+(fullpen-penex)+(full-deduc)-exemp)
      call meschedule(law,mst,taxinc,rt,statax)
c    Extra Tax                                                                  
      iratax=.15*d(42)                                        
      statax=statax+iratax                                                  
      taxbc = statax

c  Credits                                                                      
c 36 M.R.S. 5219-S extends the childless credit to ages 18-24.
      if(numlt(19,d).gt.0) then
         earncr=.25d0*c(59)
      elseif(eicunder25(d,18)) then
         earncr=.5d0*c(188)
      else
         earncr=.5d0*c(59)
      endif

c Dependent Exemption Tax Credit (small children count twice for 600 each) 
c Form 1040ME line 13a counts every dependent for the federal child tax
c credit or the credit for other dependents: all depx, not only dep17
c As in metax77, dependents cannot claim the credit.
      if(d(105).gt.0d0) then
         ctc=0d0
      elseif(law.le.2024) then
         depmax=300*d(8)
         exc=max(0d0,agi-200000d0*d(7))
         ctc = max(0.d0,depmax-exc*(7.5d0/1000.d0))
      else
c 2025 worksheet lines 1-4: $305, $610 if under 6 at year end
c (5219-SS sub-5); lines 7-10: less $20 per $500 or fraction over
c 100,000 single, 125,000 HOH, 150,000 joint, 75,000 separate
         depmax=305*(d(8)+numlt(6,d))
         thres=filing(mst,100000.,150000.,125000.,75000.)
         exc=max(0d0,agi-thres)
         ctc = max(0.d0,depmax-ceil(exc/500d0)*20d0)
      endif
      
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
         numd=min(2,int(d(8)))
         x5a=d(160)
         x5c=0
         x5d=x5a-x5c
         x5e=.15*x5d
         x6=d(51)+x5e
         is65=min(int(d(9)),1)
         if(law.ge.2024.and.is65.ge.1) then 
            x8=4100
         else
            x8=ptbase(numd,m124,law)
         endif
         x9=min(x6,x8)
         agix=max(0d0,c(2))+d(91)-c(79)+.5d0*c(175)+c(17)
     & +max(0d0,-(sum(d(211:215))+d(17)))
         x3=max(0d0,c(2)+d(91)-c(79)+c(17))
         x10=.04*x3
         x11=max(0d0,x9-x10)
         x12=ptfca(is65,law)
         pcred=min(x11,x12)
      else
         pcred=0d0
      endif

c 2016+ refundable Sales Tax Fairness Credit ,not separate (STFC)               
      stfc = 0.                                                                 
      nmst = 0      
      bloss=min(0d0,d(17)+d(211)+d(212)+d(213)+d(214)+d(215))            
      tis=c(2)-bloss+c(17)+d(91)-c(79)-min(0.0d0,c(6))         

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
         exc=max(0d0,tis-sft(nmst,law))           
         if(exc.gt.0d0) then 
            step=nmsta(1,nmst)
            pout=nmsta(2,nmst)         
            steps=ceil(exc/step)
            poamt=steps*pout
         endif

         ichild=max(0d0,c(68)-d(7))
         if(mst.eq.4) then
            stfcmax=sfcr(min(3,max(ichild,1)),law)
         elseif(mst.eq.2) then 
            stfcmax=sfcr(min(3,ichild+1),law)
         else
            stfcmax=sfcr(0,law)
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
c https://www.maine.gov/governor/mills/relief-checks
c https://spectrumlocalnews.com/me/maine/news/2026/04/23/maine-checks
      rebate=0.d0        
      if(d(105).eq.0d0) then 
         if(in(law,2021,2022)) then
            agilim=100000.d0*d(7)
            if(d(2).eq.4) agilim=150000.d0 
            if(c(2).lt.agilim) then
               rebate=850.d0
            else
               rebate=0.d0
            endif
            rebate=rebatef(rebate,law,2021,2022)
         elseif(in(law,2025,2026)) then 
            if(d(2).eq.4) then 
               if(c(2).lt.75000) rebate=300
            else
               if(c(2).lt.50000*d(7)) rebate=300*d(7)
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

c Maine standard deduction before phase-out, 1989-2025.
c Use the state law year in both federal deduction trials.
      subroutine mestandard(d,c,law,mst,sep,stded)
      implicit double precision(a-h,o-z)
      integer sep
      logical in
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision metrade
      dimension d(255),c(255),joint(2003:2013),depmin(1989:2024)
      dimension unmarried(1989:2025),married(1989:2025)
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
c SE tax. Remove nonprop (e.g. a state refund) unless option 49
c excluded it. No deduction for half the SE tax before 1990.
            iomit=int(extnd(49))
            earned=c(37)
            if(iomit.ne.21) earned=earned-d(21)
            if(d(101).lt.1990) earned=earned+.5d0*c(175)
c Negative nonprop can push federal earnings down to the zero
c floor. In that case keep the signed Maine worksheet instead.
            if(c(37).eq.0d0.and.d(21).lt.0d0.and.iomit.ne.21) then
               earned=metrade(d,iomit)
               if(iomit.ne.11) earned=earned+d(11)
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

c Section 5125. Start with federal itemization, including otheritem
c (d(66)). Replace the federal SALT deduction with property taxes.
c Before 2018 c(215) excludes property already included in c(24).
      double precision function meitem(d,c,cap)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      amount=c(24)-c(215)
      if(d(101).ge.2018) amount=amount+d(51)+d(54)
      meitem=min(cap+c(20),max(0d0,amount))
      end

c Section 5111. The printed columns are single/MFS, head and joint.
c See doc/maine/me-rates.md. Use each new bracket at equality.
      subroutine meschedule(law,mst,taxinc,rt,tax)
      implicit double precision(a-h,o-z)
      dimension tab93(3,3,2001:2012),rate93(4)
      dimension tab90(3,3,1989:1990),tab91(2,4,3),rate91(5)
      dimension tab15(2,2,3,2015:2025),rate15(3),rate16(3)
      dimension bounds(4),bases(4),rates(5)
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

      j=int(filing(mst,1.,3.,2.,1.))
      if(law.ge.2013) then
         n=2
         bounds(:2)=tab15(1,:,j,max(2015,law))
         bases(:2)=tab15(2,:,j,max(2015,law))
         rates(:3)=rate15
         if(law.ge.2016) rates(:3)=rate16
      elseif(law.eq.1991.or.law.eq.1992) then
         n=4
         bounds=tab91(1,:,j)
         bases=tab91(2,:,j)
         rates=rate91
      else
         n=3
         if(law.le.1990) then
            bounds(:3)=tab90(:,j,law)
         else
            bounds(:3)=tab93(:,j,max(2001,law))
         endif
         rates(:4)=rate93
c In these years every printed base rounds each completed
c bracket to whole dollars before adding the next.
         bases(1)=anint(bounds(1)*rates(1)/100d0)
         do i=2,n
            width=bounds(i)-bounds(i-1)
            bases(i)=bases(i-1)+anint(width*rates(i)/100d0)
         enddo
      endif

c Use the same taxable income for selection and taxable excess.
c Keep fractional cents of tax for the marginal-rate calculation.
      bottom=0d0
      base=0d0
      do i=1,n
         if(taxinc.lt.bounds(i)) exit
         bottom=bounds(i)
         base=bases(i)
      enddo
      rt=rates(i)/100d0
      tax=base+(taxinc-bottom)*rates(i)/100d0
c CSV uses ties-to-even. Multiplying and adding can put a half
c cent just below the tie. Recover it within machine precision
c and choose the next value so the printed tax rounds up.
      cents=100d0*tax
      if(abs(mod(cents,1d0)-.5d0).le.2d0*spacing(cents))
     &   tax=nearest(anint(2d0*cents)/200d0,1d0)
      end
