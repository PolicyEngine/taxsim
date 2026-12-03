

      subroutine metax77(d,c,statax,law)                                  
c 2024 from https://www.maine.gov/revenue/sites/maine.gov.revenue/files/inline-files/ind_tax_rate_sched_2024.pdf
c guessed xmp,child,xitd,pended
      implicit double precision (A-H,O-Z)        
      parameter (last=2026,las=2)                               
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer txp,sep                                                           
      logical in
      dimension d(255), c(255), std(7),aif93(1993:2012)                 
      dimension xmp(1977:last),hylim(1977:1994,2),child(1977:last)              
     &,aif17(2017:2023),xmp18(2018:last)
      dimension tab88(2,4),tab89(2,4),tab91(2,5),eicr(2000:last)                
      dimension tab(2,8),tab93(2,4),tab13(2,3),tab16(2,3),tab17(2,3),           
     & stdm(2003:2017), old(2003:2017),olds(2016:2017),
     & xitmax(2013:last),tab77(2,8),tab22(2,3),tab24(2,3)                                                               
c no need to make a change in stdm in 2012 because state std = federal std      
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
c metax77 runs only for law<=2021; its 2026 entries repeat 2025.
c phaseda is line2 of itemized deduction worksheet over 83850.
      data phaseda/1.d0,1.0238d0,1.0915d0,1.1586d0,2*1.1926/
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
      data ptfcb/4*2000.d0,2*2050.d0,2*2100.d0,2200.d0,2300d0,
     4 2450d0,2*2550d0/

      data ptfca/
     4  600.d0, 900.d0,.5d0,   900.d0,600.d0,.5d0,
     6  600.d0, 900.d0,.5d0,   600.d0,600.d0,.5d0,
     8  750.d0,1200.d0,1.d0,  750.d0,1200.d0,1.d0,
     &  750.d0,1200.d0,1.d0, 1000.d0,1500.d0,1.d0,
     2 1000.d0,1500.d0,1.d0, 1000d0,1500d0,1d0,
     4 1000.d0,2000.d0,1.d0, 1000d0,2000.d0,1d0,
     6 1000d0,2000.d0,1d0/
      data ptfcp/6*.06d0,2*.05d0,3*.04d0,las*.04d0/
      data ptfcd/4*2.d0,7*1.d0,las*1d0/
      data eicr/
     & 3*.05d0,3*.0492d0,3*.05d0,2*.04d0,9*.05d0,.12d0,.2d0,.25d0,           
     3 .25d0,.25d0,las*.25/
      data aif17/1.d0, 1.0155d0, 1.052d0, 1.052d0, 1.0635d0,1.089d0,
     3 1.161d0/       
c Take value from worksheet for standard/itemized deduction line2
c and divide by 80000.               
      data xmp18/1.d0, 1.018d0,1.03625d0,1.048125d0,1.073,1.1491d0,
     4  1.215d0,2*1.25d0/                            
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
     5         25450d0,38200d0,50950d0,
     6         25450d0,38200d0,50950d0/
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
     5            155d0,215d0,250d0,280d0,
     6            155d0,215d0,250d0,280d0/                                  
c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/14*6000.d0,8*10000.d0,25000d0,30000d0,45864d0,
     5 2*48216d0/ 

c Maine itemized deductions are limited to (from quick facts in tax booklet) 
      data xitmax/27500.d0,27950.d0,28350.d0,28450.d0,28600.d0,29050.d0,          
     & 29550.d0,30050.d0,30400.d0,31150d0,33200d0,35000d0,2*36300d0/                                              

      data aif93/                                                               
     &        9*1.0375d0,1.05d0  ,1.0625d0,1.0875d0,1.125d0,                    
     &          1.1375d0,1.1875d0,1.2125d0,1.2625d0,1.2375d0,                   
     &          1.25d0  ,1.275d0 /                                              
c Standard Deductions for married couples 2003+                                 
      data stdm/                                                                
     &        7950.d0, 8150.d0, 8300.d0, 8600.d0, 8900.d0,                      
     &        9100.d0, 9500.d0, 9550.d0, 9650.d0,2*10150.d0,                    
     &       12400.d0,12600.d0,2*23200.d0/                                      
      data old/4*1000.d0,2*1050.d0,2*1100.d0,1150.d0,3*1200.d0,                 
     &         3*1250.d0/                                                       
      data olds/2*1550.d0/                                                      
      data tab77/2000.d0,1.d0,4000.d0,2.d0,6000.d0,4.d0,8000.d0,6.d0,           
     & 10000.d0,7.d0,15000.d0,8.d0,25000.d0,9.d0,1.e20,10.d0/                   
      data tab88/6000.d0,2.d0,10000.d0,4.d0,16250.d0,6.d0,1.e20,8.0d0/          
      data tab89/4000.d0,2.d0,8000.d0,4.5d0,16000.d0,7.d0,1.e20,8.5d0/          
      data tab91/4150.d0,2.1d0,8250.d0,4.725d0,16500.d0,7.35d0,                 
     & 37500.d0,8.925d0,1.e20,9.89d0/                                           
      data tab93/4000.d0,2.d0,8000.d0,4.5d0,16000.d0,7.d0,1.e20,8.5d0/          
      data tab13 / 5200.0d0, 0.0d0,  20900.0d0, 6.5d0, 1.e20, 7.95d0/           
      data tab16 /21050.0d0, 5.8d0,  37500.0d0, 6.75d0, 1.e20, 7.15d0/          
      data tab17 /21100.0d0, 5.8d0,  50000.0d0, 6.75d0, 1.e20, 7.15d0/          
      data tab22/23000.d0,5.8d0 ,54450d0,6.75d0, 1.d20,7.15d0/
      data tab24/26060.d0,5.8d0, 61600d0,6.75d0, 1.d20,7.15d0/
      data mxmp/ 40000.0d0, 55.0d0, 50000.0d0, 65.0d0, 1.e20, 30.0d0/           
      data sxmp/ 20000.0d0, 55.0d0, 25000.0d0, 65.0d0, 1.e20, 30.0d0/           
      data hxmp/ 30000.0d0, 55.0d0, 37500.0d0, 65.0d0, 1.e20, 30.0d0/           
      data std/60.0d0,100.0d0,50.0d0,88.0d0,100.0d0,50.0d0,88.0d0/              
      data xmp/                                                                
     7          1000.0d0, 1200.0d0,9*1000.0d0,     .0d0, 4*2000.0d0,            
     3        4*2100.0d0, 2150.0d0,  2400.0d0, 2750.0d0,13*2850.0d0,            
     4        5*0.d0,4150.d0,4200.d0,2*4300.d0,4450.d0,4700d0,5000d0,
     5        2*5150/
c    *** missing values for 85, 86 and 89: guessed                              
      data hylim/4500.0d0, 3*5000.0d0, 5600.0d0, 3*6200.0d0,                    
     & 3*7400.0d0,7*0.0d0, 5000.0d0, 3*6000.0d0, 6700.0d0,                      
     & 3*7400.0d0,3*9200.0d0,7*0.0d0/                                           
      data child/
     & 9*.15d0,.16d0,.2d0,15*.25d0,3*.215d0,18*.25d0,.25d0,
     5 2*.25d0/                 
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
        agi=agi-min(d(12),100.*d(7))                                      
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
      y2=pended(law)
      y3=d(91)/d(7)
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
c stded for 2018+ rewritten below!
      stded=0.                                                                
      else                                                                      
        stded=12550
        if(mst.eq.2) stded=25100
        if(mst.eq.4) stded=18800
        if(law.eq.2024) then 
           stded=14600+1950*d(9)
           if(mst.eq.2) stded=29200+1550*d(9)
           if(mst.eq.4) stded=21900+1950*d(9)
        elseif(law.eq.2025) then 
           stded=15000+2000*d(9)
           if(mst.eq.2) stded=30000+1600*d(9)
           if(mst.eq.4) stded=22500+2000*d(9)
        endif
        if((law.ge.2003.and.law.le.2011).or.                                    
     &          (law.ge.2013.and.law.le.2017)) then                             
         if(mst.eq.5.or.mst.eq.2.or.sep.eq.2)                                   
     &     stded = stdm(law)/sep+(d(9)+d(10))*old(law)                    
        endif                                                                   
        if(law.ge.2016.and.law.le.2017) then                                    
          if(mst.eq.4.or.mst.eq.7)                                              
     &    stded = 17400+(d(9)+d(10))*olds(law)                            
          if(mst.eq.1) stded = 11600+(d(9)+d(10))*olds(law)               
        endif                                                                   
      endif
      if(law.ge.2018) then 
         stded=c(3)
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
         else if(law.ge.2013) then                                                
            statit = d(50)-d(50)*(c(30)-c(24))/c(30)         
            if(mrh.eq.1) then
               xitded=min(xitmax(law),max(0.d0,c(24)-statit))
            else 
               xitded=max(0d0,c(24)-statit)
               xitded=min(xitmax(law),xitded)
            endif
            if(law.ge.2021) then
               nelder = 0
               if(d(205).ge.65) nelder = nelder + 1
               if(d(206).ge.65) nelder = nelder + 1
               sdbase = filing(mst,12550.,25100.,18800.,12550.)
               sdeldr = filing(mst, 1700., 1350., 1700., 1350.)
               stded = sdbase + nelder * sdeldr
               xitded=0.d0
               if(int(c(26)).eq.1) then
                  xitded=min(xitmax(law),d(51)+d(54)+d(56))
               endif
            endif
         endif                                                                    
         deduc = max(stded,xitded)                                                
      else                                                                      
         deduc = stded                                                            
      endif                     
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
         exemp = c(83)                                                     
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

      taxinc = max(0.0d0,agi - deduc - exemp)                                   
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
      texp = 1.                                                                 
      if(mst.eq.4.or.mst.eq.7) texp = 1.5                                       
      if(mst.eq.2.or.mst.eq.5) texp = 2.                                        
      tinc = taxinc/texp                                                        
      if(law.ge.1977.and.law.le.1987) then                                      
        call look(tab,tinc,8,n,stat,1.0d00,0.0d0,rt,d)                       
      else if(law.eq.1988) then                                                 
        call look(tab88,tinc,4,n,stat,1.0d00,0.0d0,rt,d)                     
      else if(law.ge.1989.and.law.le.1990) then                                 
         call look(tab89,tinc,4,n,stat,1.0d00,0.0d0,rt,d)                    
      else if(law.ge.1991.and.law.le.1992) then                                 
         call look(tab91,tinc,5,n,stat,1.0d00,0.0d0,rt,d)                    
      else if(law.ge.1993.and.law.le.2012) then                                 
         call look(tab93,tinc,4,n,stat,aif93(law),0.0d0,rt,d)                
      else if(law.ge.2013.and.law.le.2015) then                                 
         call look(tab13,tinc,3,n,stat,1.0d0,0.0d0,rt,d)                     
      else if(law.eq.2016) then                                                 
         call look(tab16,tinc,3,n,stat,1.0d0,0.0d0,rt,d)                     
      else if(law.ge.2017.and.law.le.2023) then                                                 
         call look(tab17,tinc,3,n,stat,aif17(law),0.0d0,rt,d)                
      else if(law.ge.2024) then
         call look(tab24,tinc,3,n,stat,1.d0,0.d0,rt,d)
      endif                                                                     
c      if(law.ge.1989) statax = stat*texp                                       
      statax = stat*texp                                                       
c Low-Income Tax Credit 1997-2012                                               
      if((law.ge.1997.and.law.le.2002).and.taxinc.le.2000.) statax=0.           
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
      if(in(law,2020,2021)) then
         iaget=int(d(205))                                         
         if(d(203).eq.0.and.in(iaget,18,24)) earncr=eicr(law)*c(188)
      endif                                     
c Dependent Exemption Tax Credit                                
c 2018+ a tax credit up to $300 for each qualifying child and dependent of the  
c taxpayer for whom the federal child tax credit (non-ref)                      
      depcrd = 0.d0                                                             
      if(law.ge.2018) then 
         nctc=numlt(17,d)
         nctc=d(8)
         xcess  = max(0d0,agi-200000.d0*d(7))
         depcrd = max(0.d0,300.d0*nctc-xcess*7.5d0/1000.d0)
      endif
      ctc=depcrd
c  Credit for elderly                                                           
      eldcr=0.                                                                  
c Credit for the elderly and disabled is repealed for 2016+                     
      if(law.ge.1978.and.law.le.2016)eldcr=.2*c(54)                        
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
      crdnon=twn(crdnon,0d0,taxbc)
      statax=max(0d0,taxbc-crdnon)
      refcrd=eldcr+chcrr+stfc+ptfc+eicref+depref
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
      parameter (last=2026,las=2)                               
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/mrhc/mrh
      common/temp/count                                                         
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/me20/agi,ssagi,p1,p2,p3,p4,p5,excpen,p6,p7,p8,
     &  mst,m124,numd,agix,is65,x3,x5a,x5c,x5d,x5e,x6,x8,x9,x10,x11,
     & x12,pcred,chcrr,nexem,nmst,stfc,poamt,earncr,phased,
     & deduc, ssben,ssbs,ssbt,crdnon,crdref,rebate,penex,
     & x3p,x4p,x5p

      integer txp,sep                                                           
      logical in
      dimension d(255), c(255)               
      dimension xmp(2022:last),xmp18(2022:last)                
      dimension aif17(2022:2023),tab17(2,3),tab24(2,3,2024:last)
      data aif17/1.089d0,1.161d0/
      data tab17/21100,5.8d0,50000,6.75d0,1.e20,7.15d0/
c 2026: MRS 2026 rate schedule (36 MRSA 5111 sub-1-F, 5403 sub-1)
      data tab24/26060,5.8d0,61600,6.75d0,1d20,7.15d0,
     &           26799,5.8d0,63499,6.75d0,1d20,7.15d0,
     &           27400,5.8d0,64850,6.75d0,1d20,7.15d0/
      
      dimension tab(2,8),xitmax(2022:last)                                                              
c no need to make a change in stdm in 2012 because state std = federal std      
      dimension pended(2022:last),sft(1:3,2022:last),sfcr(0:3,2022:last)        
      double precision iratax                   
      dimension ptfcp(2022:last),ptfcb(2022:last)
      dimension ptfca(0:2,2022:last)
      double precision nmsta(2,3)                          
      dimension phaseda(2022:last)
c phaseda is line2 of itemized deduction worksheet over 83850.
c 2026: MRS phase-out start $102,250 single (5124-C sub-2, 5403
c sub-4) over 83850
      data phaseda/1.0238d0,1.0915d0,1.1586d0,1.1926,1.2194d0/
      data nmsta/500d0,10d0,750d0,15d0,1000d0,20d0/                        
      data ptfcb/2200.d0,2300d0,2450d0,2550d0,2600d0/

      dimension m124a(7)                                                  
      data m124a/1,3,1,2,1,1,1/

c 2026: 5219-KK sub-2-D, $1,500 under 65 from 2026, $2,000 65+
      data ptfca/
     2 1000.d0,1500.d0,1.d0, 1000d0,1500d0,1d0,
     4 1000.d0,2000.d0,1.d0, 1000d0,2000.d0,1d0,
     6 1500d0,2000d0,1d0/
      data ptfcp/3*.04d0,las*.04d0/
      
      dimension ptbase(0:2,3,2022:last)
      data ptbase/
     2 2200,2200,2200, 2800,2800,3450, 2800,3450,3450,
     3 2300,2300,2300, 3000,3000,3700, 3000,3700,3700,
     4 2450,2450,2450, 3200,3200,3900, 3200,3900,3900,
     5 2550,2550,2550, 3300,3300,4050, 3300,4050,4050,
c 2026: 5219-KK sub-1 A-1 2050/2650/3250 x COLA 1.279 (5403 sub-6),
c rounded down to $50
     6 2600,2600,2600, 3350,3350,4150, 3350,4150,4150/

c Take value from worksheet for standard/itemized deduction line2
c and divide by 80000.               
c 2026: COLA from MRS 2026 phase-out starts (102,250/80,000 etc.)
      data xmp18/1.073,1.1491d0,1.215d0,1.25d0,1.2786d0/                            

c Sales Tax Fairness income limits from tables in PTFC/STFC instructions.
c               s        hoh      joint
      data sft/                                      
     2         21850.d0,32800.d0,43700.d0,
     3         23300d0,34950d0,46600d0,
     4         24558d0,36837d0,49116d0,
     5         25450d0,38200d0,50950d0,
c 2026: 5213-A sub-4 20000/30000/40000 x 1.303 (5403 sub-5 C), down $50
     6         26050d0,39050d0,52100d0/
c                 s      1dep   2dep   3+deps                                      
      data sfcr/                                  
     2            130.d0,185.d0,210.d0,240.d0,                                  
     3            140.d0,200.d0,225.d0,255.d0,
     4            150d0,210d0,237d0,270d0,                                  
     5            155d0,215d0,250d0,280d0,
c 2026: 5213-A A-1 125, 175(+25,+50) x 1.279 (5403 sub-5 A), down $5
     6            155d0,220d0,255d0,285d0/                                  

      dimension penmax(2022:last)
c 2026: 5122 sub-2 M-2(2)(d)(iv), SSA maximum benefit at full
c retirement age as of January 2026, 12 x $4,152
      data penmax/25000,30000,45864,48216,49824/

c Maximum Allowable Deduction from Maine Schedule 1S line P2
      data pended/ 25000d0,30000d0,45864d0,48216d0,49824d0/

c Maine itemized deductions are limited to (from quick facts in tax booklet) 
c 2026: 5125 sub-4 $28,350 x COLA 1.310 (5402 sub-1-B), down $50
      data xitmax/31150d0,33200d0,35000d0,36300d0,37100d0/                                              

c 2026: 5126-A $4,150 x 1.279 = 5,300 (MRS 2026 rate schedule)
      data xmp/4450,4700,5000,5150,5300/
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
      if(d(205).le.54) pent=0
      if(d(206).le.54) pens=0
      penex=min(pent,max(0d0,penmax(law)-ssbt))
     &     +min(pens,max(0d0,penmax(law)-ssbs))    
      if(law.ge.2025) then 
         if(mst.eq.4) then 
            thres=187500
         else
            thres=125000*d(7)
         endif
c 2026: 5122 sub-2 M-3 amounts x COLA 1.0236 (5403 sub-11), down $50
         if(law.ge.2026) then
            if(mst.eq.4) then
               thres=191900
            else
               thres=127950*d(7)
            endif
         endif
         frac=twn((fagi-thres)/100000d0,0d0,1d0)
         penex=penex-frac*penex
      endif


c AGI
      agi=fagi-c(79)-d(22)-penex

c Standard Deductions and Exemptions                                            
      stded=c(3)
      if(law.eq.2024) then 
         stded=14600+1950*d(9)
         if(mst.eq.2) stded=29200+1550*d(9)
         if(mst.eq.4) stded=21900+1950*d(9)
      elseif(law.eq.2025) then 
         stded=15000+2000*d(9)
         if(mst.eq.2) stded=30000+1600*d(9)
         if(mst.eq.4) stded=22500+2000*d(9)
c 2026: 5124-C sub-1-C basic $15,700 (x1.5 HOH, x2 joint) plus
c IRC 63(c)(3) additional amount (Rev. Proc. 2025-32 sec. 4.14)
      elseif(law.eq.2026) then
         stded=15700+2050*d(9)
         if(mst.eq.2) stded=31400+1650*d(9)
         if(mst.eq.4) stded=23550+2050*d(9)
      endif

c Itemized Deductions                                                           
      if(c(26).gt.0.and.c(30).gt.0.d0) then                           
         statit = d(50)-d(50)*(c(30)-c(24))/c(30)         
         if(mrh.eq.1) then
            xitded=min(xitmax(law),max(0.d0,c(24)-statit))
         else 
            xitded=max(0d0,c(24)-statit)
            xitded=min(xitmax(law),xitded)
         endif
         nelder = 0
         if(d(205).ge.65) nelder = nelder + 1
         if(d(206).ge.65) nelder = nelder + 1
         sdbase = filing(mst,12550.,25100.,18800.,12550.)
         sdeldr = filing(mst, 1700., 1350., 1700., 1350.)
         stded = sdbase + nelder * sdeldr
         if(int(c(26)).eq.1) then
            xitded=min(xitmax(law),d(51)+d(54)+d(56))
         else
            xitded=0d0
         endif
         deduc = max(stded,xitded)                                                
      else                                                                      
         deduc = stded                                                            
      endif                     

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

      taxinc = max(0.0d0,agi - deduc - exemp)                                   

c before 1978, heads of household are taxed at the single rate                  
      texp = 1.                                                                 
      if(mst.eq.4.or.mst.eq.7) texp = 1.5                                       
      if(mst.eq.2.or.mst.eq.5) texp = 2.                                        
      tinc = taxinc/texp                                                        
      if(law.ge.2022.and.law.le.2023) then                                                 
         call look(tab17,tinc,3,n,stat,aif17(law),0.0d0,rt,d)                
      else if(law.ge.2024) then
         call look(tab24(1,1,law),tinc,3,n,stat,1.d0,0.d0,rt,d)
      endif                                                                     
      statax = stat*texp                  
c 5111 sub-7: 2% surcharge on taxable income over $1,000,000
c single, $1,500,000 joint or HOH, $750,000 separate (2026+)
      if(law.ge.2026) then
         surthr=filing(mst,1.e6,1.5e6,1.5e6,7.5e5)
         statax=statax+.02d0*max(0d0,taxinc-surthr)
      endif
c    Extra Tax                                                                  
      iratax=.15*d(42)                                        
      statax=statax+iratax                                                  
      taxbc = statax

c  Credits                                                                      
      if(d(203).ge.1) then 
         earncr=.25d0*c(59)
      else
         if(in(int(d(205)),18,25).and.d(203).le.0d0) then 
            earncr=.5d0*c(188)
         else
            earncr=.5d0*c(59)
         endif
      endif

c Dependent Exemption Tax Credit (small children count twice for 600 each) 
      if(law.le.2024) then 
         depmax=300*d(208)
         exc=max(0d0,agi-200000d0*d(7))
         ctc = max(0.d0,depmax-exc*(7.5d0/1000.d0))
      elseif(law.eq.2025) then
         depmax=305*(d(208)+numlt(5,d))
         thres=filing(mst,125000.,150000.,125000.,75000.)
         exc=max(0d0,agi-thres)
         ctc = max(0.d0,depmax-exc*(20d0/500.d0))
      else
c 2026: 5219-SS $300 x 1.0537 (5403 sub-9) = $315, doubled under
c age 6 (sub-5); less $20 per $500 or fraction over 100,000 single,
c 125,000 HOH, 150,000 joint x 1.0236 (5403 sub-10), down $50
         depmax=315*(d(208)+numlt(6,d))
         thres=filing(mst,102350.,153500.,127950.,76750.)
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
c 2026: 5219-KK A-1(4) $4,000 x 1.0537 (5403 sub-6 B), down $50
            if(law.ge.2026) x8=4200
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
