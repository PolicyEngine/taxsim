      subroutine ndtax(d,c,statax,lawyr)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in,isexe,agevars,depvars,ispuf
      logical usetab,exemptss,printhead,surtax,older,nost,keepnd
      logical nogift
      logical business
      common/ndgiftc/nogift
      common/cficachg/foasdi,femtx
      dimension pay(255),pc(255)
      common/mtrstep/fdiff,mtr
      double precision ndtable
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      dimension d(255),c(255)                                           
      dimension tab77(2,7), tab79(2,6), tab83(2,8), tab87(2,8)                  
      dimension tab01s(2,5), tab01h(2,5), tab01m(2,5)                           
      dimension tab09(2,5)                                                      
      dimension tab09s(4), tab09h(4), tab09m(4)                                 
      dimension tab10s(4), tab10h(4), tab10m(4)                                 
      dimension tab11(2,5)                                                      
      dimension tab11s(4), tab11h(4), tab11m(4)                                 
      dimension tab12s(4), tab12h(4), tab12m(4)                                 
      dimension tab13(2,5)                                                      
      dimension tab13s(4), tab13h(4), tab13m(4)                                 
      dimension tab14s(4), tab14h(4), tab14m(4)                                 
      dimension tab15(2,5),tab15t(4,3,2015:2022),tab15s(2,5)
      dimension fedby(255,-1:3),shares(-1:3)
      dimension xmp(1977:1986), alt(1981:2000),aif(2001:2008)                   
      dimension crmax(2007:last),earmax(2007:last),timax(2007:last),            
     &ded(2007:last)                                                            
      double precision medexp                    
      data tab15s/8*0.d0,1.d20,2.9d0/                               
c marriage penalty credit worksheet in instructions
c for crmax earmax timax and ded
      data crmax/
     7   300.0d0,  305.0d0, 2*280.0d0,  234.0d0,  241.0d0, 198.0d0,
     4   200.0d0,  185.0d0,   186.0d0,  188.0d0,  192.0d0, 195.0d0,
     &   198.0d0,  201.0d0,   208.d0,   287d0,    303.0d0, 312.0d0/
      data earmax/
     7   30154d0, 30854d0,  32212d0,  32312d0,  32776d0,
     2   33575d0, 34494d0,  35045d0,  35555d0,  35705d0,
     7   35955d0, 38055d0,  38756d0,  39430d0,  39830d0,
     2   40979d0, 43980d0,  46275d0,  47550d0/
      data timax/
     7   53254d0, 54454d0,  56812d0,  56912d0,  57775d0,
     2   59175d0, 60744d0,  61950d0,  62705d0,  63005d0,
     7   63505d0, 64755d0,  66006d0,  67312d0,  67812d0,
     2   69812d0, 74862d0,  78836d0,  81036d0/
      data ded/
     7    8750d0,  8950d0, 2*9350d0,   9500d0,  9750d0,
     3   10000d0, 10150d0,  10300d0,  10350d0, 10400d0,
     8   12000d0, 12200d0,  12400d0,  12550d0, 12950d0,
     3   13850d0, 14600d0,  15750d0/

      data aif/                                                                 
     &       1.0d0, 1.033d0, 1.05d0, 1.073d0, 1.098d0, 1.133d0,                 
     &     1.177d0, 1.203d0/                                                    
c ND-1 schedules, 2001-06 p. 30, 2007-08 p. 32. The printed
c tables use the year's actual limits in place of aif.
c First three limits for single, head and joint (halve for MFS).
      dimension tab01(2,5),br01(3,3,2001:2008)
c The fourth head-of-household limit follows the federal
c schedule in bloc01.for through bloc08.for.
      dimension top01(2001:2008)
      data top01/297350,307050,311950,319100,
     &           326450,336550,349700,357700/
      data br01/
     1 27050,65550,136750, 36250, 93650,151650, 45200,109250,166500,
     2 27950,67700,141250, 37450, 96700,156600, 46700,112850,171950,
     3 28400,68800,143500, 38050, 98250,159100, 47450,114650,174700,
     4 29050,70350,146750, 38900,100500,162700, 48500,117250,178650,
     5 29700,71950,150150, 39800,102800,166450, 49600,119950,182800,
     6 30650,74200,154800, 41050,106000,171650, 51200,123700,188450,
     7 31850,77100,160850, 42650,110100,178350, 53200,128500,195850,
     8 32550,78850,164550, 43650,112650,182400, 54400,131450,200300/
      data alt/   2*.075d0, 4*.105d0, 14*.14d0/                                 
      data xmp/   4*750.0d0, 4*1000.0d0, 1040.0d0, 1080.0d0/                    
      data tab77/                                                               
     &    1000.0d0, 1.0d0  ,  3000.0d0,  2.0d0, 5000.0d0, 3.0d0,                
     &    6000.0d0, 3.0d0  ,  7000.0d0,  5.0d0, 8000.0d0, 7.5d0,                
     &       1.e20,10.0d0/                                                      
      data tab79/                                                               
     &    3000.0d0, 1.0d0  ,  5000.0d0,  2.0d0, 8000.0d0, 3.0d0,                
     &   12000.0d0, 4.0d0  , 30000.0d0,  5.0d0,    1.e20, 7.5d0/                
      data tab83/                                                               
     &    3000.0d0, 2.0d0  ,  5000.0d0,  3.0d0,  8000.0d0, 4.0d0,               
     &   15000.0d0, 5.0d0  , 25000.0d0,  6.0d0, 35000.0d0, 7.0d0,               
     &   50000.0d0, 8.0d0  ,  1.e20,  9.0d0/                                    
      data tab87/                                                               
     &    3000.0d0, 2.67d0 ,  5000.0d0,  4.0d0,  8000.0d0, 5.33d0,              
     &   15000.0d0, 6.67d0 , 25000.0d0,  8.0d0, 35000.0d0, 9.33d0,              
     &   50000.0d0,10.67d0 ,     1.e20, 12.0d0/                                 
      data tab01s/                                                              
     &   27050.0d0, 2.1d0  ,  65550.0d0, 3.92d0, 136750.0d0, 4.34d0,            
     &  297350.0d0, 5.04d0 ,      1.e20, 5.54d0/                                
      data tab01h/                                                              
     &   36250.0d0, 2.1d0  ,  93650.0d0, 3.92d0, 151650.0d0, 4.34d0,            
     &  297350.0d0, 5.04d0 ,      1.e20, 5.54d0/                                
      data tab01m/                                                              
     &   45200.0d0, 2.1d0  , 109250.0d0, 3.92d0, 166500.0d0, 4.34d0,            
     &  297350.0d0, 5.04d0 ,      1.e20, 5.54d0/                                
c 2009-2010                                                                     
      data tab09/0.d0,1.84d0,0.d0,3.44d0,0.d0,3.81d0,0.d0,4.42d0,               
     & 1.e20, 4.86d0/                                                           
      data tab09s/33950.d0, 82250.d0,171550.d0,372950.d0/                       
      data tab09h/45500.d0,117450.d 0,190200.d0,372950.d0/                      
      data tab09m/56750.d0,137050.d0,208850.d0,372950.d0/                       
      data tab10s/34000.d0, 82400.d0,171850.d0,373650.d0/                       
      data tab10h/45550.d0,117650.d0,190550.d0,373650.d0/                       
      data tab10m/56850.d0,137300.d0,209250.d0,373650.d0/                       
c 2011-2012                                                                     
      data tab11/0.d0,1.51d0,0.d0,2.82d0,0.d0,3.13d0,0.0d0,3.63d0,              
     & 1.e20, 3.99d0/                                                           
      data tab11s/34500.d0, 83600.d0,174400.d0,379150.d0/                       
      data tab11h/46250.d0,119400.d0,193350.d0,379150.d0/                       
      data tab11m/57700.d0,139350.d0,212300.d0,379150.d0/                       
      data tab12s/35350.d0, 85650.d0,178650.d0,388350.d0/                       
      data tab12h/47350.d0,122300.d0,198050.d0,388350.d0/                       
      data tab12m/59100.d0,142700.d0,217450.d0,388350.d0/                       
c 2013-2014                                                                     
      data tab13/0.d0,1.22d0,0.d0,2.27d0,0.d0, 2.52d0,398350.d0,2.93d0,         
     & 1.e20, 3.22d0/                                                           
      data tab13s/36250.d0, 87850.d0,183250.d0,398350.d0/                       
      data tab13h/48600.d0,125450.d0,203150.d0,398350.d0/                       
      data tab13m/60650.d0,146400.d0,223050.d0,398350.d0/                       
      data tab14s/36900.d0, 89350.d0,186350.d0,405100.d0/                       
      data tab14h/49400.d0,127550.d0,206600.d0,405100.d0/                       
      data tab14m/61700.d0,148850.d0,226850.d0,405100.d0/                       
c 2015+                                                                     
      data tab15/0.d0,1.1d0,0.d0,2.04d0,0.d0,2.27d0,0.d0,2.64d0,                
     & 1.e20,2.9d0/ 
c NDCC 57-38-30.3(1). The commissioner indexes each limit.
c ND-1 schedules, 2023 tables p. 9, 2024 tables p. 8 and
c 2025 booklet p. 27. Single, joint, separate, head of household.
      dimension tab23(2,3),br23(2,4,2023:last)
      data tab23/0d0,0d0,0d0,1.95d0,1d20,2.5d0/
      data br23/
     3 44725,225975, 74750,275100, 37375,137550, 59950,250550,
     4 47150,238200, 78775,289975, 39375,144975, 63175,264100,
     5 48475,244825, 80975,298075, 40475,149025, 64950,271450/

      data tab15t/
     5 37450.d0, 90750.d0,189300.d0,411500.d0,                       
     h 50200.d0,129600.d0,209850.d0,411500.d0,                       
     m 62600.d0,151200.d0,230450.d0,411500.d0,                       
     6 37650.d0, 91150.d0,190150.d0,413350.d0,                       
     h 50400.d0,130150.d0,210800.d0,413350.d0,                       
     m 62900.d0,151900.d0,231450.d0,413350.d0,                       
     7 37950.d0, 91900.d0,190650.d0,416700.d0,                       
     h 50800.d0,131200.d0,212500.d0,416700.d0,                       
     m 63400.d0,153100.d0,233350.d0,416700.d0,                       
     8 38700.d0, 93700.d0,195450.d0,424950.d0,                       
     h 51850.d0,133850.d0,216700.d0,424950.d0,                       
     m 64650.d0,156150.d0,237950.d0,424950.d0,                       
     9 39450.d0, 95500.d0,199250.d0,433200.d0,                       
     h 52850.d0,136450.d0,220900.d0,433200.d0,                       
     m 65900.d0,159200.d0,242550.d0,433200.d0,                       
     s 40125.d0, 97150.d0,202650.d0,440600.d0,                       
     h 53750.d0,138800.d0,224700.d0,440600.d0,                       
     m 67050.d0,161950.d0,246700.d0,440600.d0,                       
     1 40525.d0, 98100.d0,204675.d0,445000.d0,                       
     h 54300.d0,140200.d0,226950.d0,445000.d0,                       
     m 67700.d0,163550.d0,249150.d0,445000.d0,
     2 41775.d0,101050.d0,210825.d0,458350.d0,
     h 55900.d0,144400.d0,233750.d0,458350.d0,
     m 69700.d0,168450.d0,256650.d0,458350.d0/                       
c                                                                               
c statax resets option 21 to the year passed by the caller.
c Use the 1987 schedules when requested, leaving other years alone.
      law=lawyr
      surtax=law.eq.1987
      if(int(extnd(21)).gt.1) surtax=int(extnd(21)).eq.1987
      if(surtax) law=1987
c With any other year in option 21 the long form below keeps the
c older federal tax and the older credit for gifts.
      older=.false.
      if(int(extnd(21)).gt.1)
     &   older=int(extnd(21)).ne.1987.and.int(extnd(21)).ne.lawyr
c A dependent counts once for interest, Social Security and the
c resident credit. Long-form personal exemptions still use c(68).
c https://www.tax.nd.gov/income-tax-update-special-session-2021
      txp = max(1d0,d(7))
      usetab=law.ge.2001.and.int(extnd(88)).ge.1
      mst = int(d(2))                                                        
      if(mst.eq.5) mst=1
c NDCC 57-38-30.3(1)(b) includes survivors in the joint schedule.
      if(law.ge.2001.and.mst.eq.4) mst=mstsurv(mst)
      costcr=0.d0
      relief=0.d0                                                                          
      crdmar=0.
      taxin3=0.
      taxin4 =0.
      tax3=0.
      tax4=0.
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      exemp = 0.                                                                
      deduc = 0.                                                                
      stded = 0.                                                                
      xitded = 0.                                                               
      earncr = 0.                                                               
      rt=0                                                                      

c Federal Tax deduction for years =<2000                                        
      fded = 0.                                                                 
c      pcn = 1                                                                  
c      fded=(max(0.0d0,c(1)+d(34)-d(44))) * pcn                      
c      if(c(2).gt.0.0d0) pcn=twn(agi/c(2),0.0d0,1.0d0)                
c Take the tax after the lower rates on gains, with the minimum tax,
c from 1987 (1987 ch. 692). c(77) taxes gains at ordinary rates.
      fedbase=c(77)
c The state tax to add back stays whole where the federal limit cuts
c the itemized deductions. Option 49 at 50 keeps that tax out of the
c federal deduction, so then it is none. Before 2000 the credit below
c takes every gift of an itemizer for one to a school. With option 49
c don't lower the tax any further for that: there keepnd leaves all
c as it was. A marginal step follows the gifts of the return itself,
c and the trial without the credit (nogift) has nothing to keep.
      nost=int(extnd(49)).eq.50
      gifts=d(58)+d(59)+d(60)
      if(in(mtr,58,60)) gifts=gifts-fdiff
      keepnd=nost.and.law.le.1999.and.c(26).gt.0d0.and..not.surtax
     &   .and.gifts.gt.1d-3.and..not.nogift
      if(law.ge.1987.and..not.older.and..not.keepnd) then
         fedbase=c(52)+c(70)
c The add-on minimum tax of federal years through 1982 (option 79).
         if(int(d(101)).le.1982) fedbase=fedbase+c(63)
      endif
      if(law.le.2000)                                                           
     & fded = fedbase-c(58)+d(34)+d(39)+d(42)-c(59)
c The refundable part of the child credit lowers that tax as well.
      if(law.ge.1987.and.d(101).ge.1998.and..not.older.and.
     &   .not.keepnd) fded=fded-c(93)
      fded=max(0d0,fded)
c      fded = max(0.0d0,fded) * pcn                                             
                                                                                
c Tax before credits for years 1977-1986                                        
      if(law.le.1986) then                                                      
c  AGI                                                                          
        agi=c(2)                                                           
        if(law.le.1980) then                                                    
          agi = agi + (c(7)/6.) - xif(law.eq.1980,d(22))                
        else if(law.eq.1981.or.law.eq.1982) then                                
          agi = agi - d(22)                                                  
c  interest exclusion is in addition to federal int/div excl                    
c  can't exclude the same interest twice                                        
c https://ndlegis.gov/assembly/sessionlaws/1981/pdf/TAXES.pdf#page=74
          agi = agi - min(d(14),200.0d0*txp)
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
          iexyr=int(d(101))
          if(int(extnd(49)).eq.14) iexyr=law
          if(law.eq.1982) agi = agi + divexc(d,c,iexyr)
        else if(law.ge.1983) then                                               
          if(law.eq.1985)agi = agi - c(79)                                 
c https://ndlegis.gov/assembly/sessionlaws/1983/pdf/TAXES.pdf#page=186
          agi=agi-d(22)-min(d(14),300.*txp)                               
        endif                                                                   
c  Itemized Deductions                                                          
        xitded=max(0.0d0,                                                       
     &  c(24)+d(47)+d(48)+d(49)-c(20))                       
        if(law.le.1980) then                                                    
          if(mst.eq.1.or.mst.eq.7.or.mst.eq.4) then                             
            stded=twn(.16*agi,1700.0d0,2400.0d0)                                
          else                                                                  
            stded=twn(.16*agi,2100.0d0/sep,2800.0d0/sep)                        
          endif                                                                 
        else                                                                    
          stded=c(3)                                                       
        endif                                                                   
c must itemize if federal itemizer                                              
        if(c (26).gt.0.0d0) then                                           
          deduc = xitded+fded                                                   
        else                                                                    
          deduc = max(stded,xitded)+fded                                        
        endif                                                                   
c Exemptions                                                                    
        exemp=c(68)*xmp(law)                                               
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7)                        
     &  exemp = exemp + 300.                                                    
        taxinc = max(0.0d0,agi-deduc-exemp)                                     
        if(law.eq.1977) then                                                    
          call look(tab77,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)               
        else if(law.ge.1978.and.law.le.1982) then                               
          call look(tab79,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)               
        else if(law.ge.1983.and.law.le.1986) then                               
          call look(tab83,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)               
        endif                                                                   
c Tax before credits for years 1987-2000                                        
      else if(law.ge.1987.and.law.le.2000) then                                 
c Since 1987 Federal Taxable Income has become a base for imputing              
c North Dakota Taxable Income                                                   
c                                                                               
c addex - additional exemption amount for Married Filing joint or               
c Head of household or Qualifying widow.                                        
        medexp = 0.                                                             
        addex = 0.                                                              
        if(mst.eq.2.or.mst.eq.4.or.mst.eq.5.or.mst.eq.7) addex = 300.           
        if(d(49).gt..075*c(2).and.c(26).gt.0.0d0)                  
     &     medexp = d(49) - .075*c(2)                                   
c Add back state income tax only if the federal return deducted
c it, NDCC 57-38-01.2(1). A standard filer deducted none.
c https://ndlegis.gov/assembly/sessionlaws/1979/pdf/TAXES.pdf#page=55
c Option 49 at 50 keeps the tax out of the federal deduction too.
        addback = d(50)
        if(c(26).le.0d0.or.nost.and..not.keepnd) addback = 0d0
        if(older) addback = d(50)
        taxinc = max(0.0d0,c(29)+addback-fded-addex-medexp)
        call look(tab87,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                 
c Tax before credits for years 2001+                                            
      else if(law.ge.2001) then                                                 
c 30% of the excess of net long-term capital gain over a net short-term capital 
c 2013+, it became 40%                                                          
c Federal taxable income omits the slot restored by nlaw.
        gshort = d(68)                                                       
        glong = d(70)                                                        
        if(int(extnd(49)).eq.68) gshort = 0d0
        if(int(extnd(49)).eq.70) glong = 0d0
        fullcg = gshort+glong                                                   
        cgltg = 0.                                                              
        if(fullcg.gt.0.) then                                                   
            if(glong.gt.0..and.gshort.ge.0.) cgltg = glong                      
            if(glong.gt.0..and.gshort.lt.0.) cgltg = fullcg                     
        endif                                                                   
        cgltg = cgltg + d(18)                                                
        offset=0d0
        if(law.lt.2009) then
           taxinc = c(29) - .3*max(0d0,cgltg)
        else
c Use the same double precision percentage for both exclusions.
           qrate = .3d0
           if(law.ge.2013) qrate = .4d0
           taxinc = c(29) - qrate*max(0d0,cgltg)
c ND-1 line 13 uses federal qualified dividends. Option 49 can
c suppress dividends in c(4) even though d(176) was restored.
c Option 79 may pair ND with a federal year that has already
c removed the offset. Deflate in projected years and skip PUF.
           lawst=int(d(101))+int(extnd(79))
           lawf=lawst
           if(int(extnd(21)).gt.1) lawf=int(extnd(21))
           flate=1d0
           if(lawst.gt.last) flate=xndxa(lawf)/xndxa(last)
           divoff=0d0
           if(.not.ispuf) divoff=.001d0/flate
c Only older federal years still include the offset in slot 176.
           qdiv = d(176)
           if(d(101).lt.2003) qdiv = qdiv-divoff
           qdiv = min(c(4),max(0d0,qdiv))
           if(d(101).ge.1987.and.c(4).eq.d(12)) offset=divoff
           taxinc=taxinc-offset
           taxinc = taxinc - qrate*qdiv
        endif
        taxinc = max(0d0,taxinc)
c 2019-20 taxable ssb deductible if fed agi le 50k or 100k for married          
c Remove TAXSIM's dividend marker at the inclusive AGI limit.
        exemptss=law.ge.2021
        if(in(law,2019,2020)) then
           tol=childtol(d,c,law,.false.,0d0)
           exemptss=cleanfagi(d,c)-50000d0*txp.le.tol
        endif
        if(exemptss) taxinc=max(0d0,taxinc-c(79))
c ND-1 lines 19-20. Keep cents when choosing the row. Remove
c the dividend marker only once, including its effect on taxable
c Social Security when ND does not subtract the entire benefit.
c Keep the printed head schedule when the table ends.
        printhead=usetab.and.law.le.2008.and.
     &            (mst.eq.4.or.mst.eq.7)
        if(usetab) then
           y=taxinc
           if(law.le.2008.or.(.not.exemptss.and.c(79).gt.0d0))
     &        y=max(0d0,y+(cleanfagi(d,c)-c(2)+offset))
c Snap only arithmetic noise at a boundary (including $100,000).
           tol=childtol(d,c,law,.false.,abs(c(2)-y))
           if(abs(y-dnint(y)).le.tol) y=dnint(y)
c No table row depends on it from $100,000, and a rate needs the
c income as it is.
           if(printhead.and.y.lt.100000d0) y=wcent(y,d)
           usetab=y.lt.100000d0
           if(usetab.or.printhead) taxinc=y
        endif
        if(law.le.2008.and.(usetab.or.printhead)) then
           m=3
           if(mst.eq.1) m=1
           if(mst.eq.4.or.mst.eq.7) m=2
           tab01=tab01s
           tab01(1,1:3)=br01(:,m,law)/sep
           if(printhead) tab01(1,4)=top01(law)
           call look(tab01,taxinc,5,n,statax,1d0,0d0,rt,d)
           if(usetab) tabletax=ndtable(tab01,taxinc,law,mst)
        else if(law.le.2008) then
c 2001-8                                                                        
         if(mst.eq.1) then                                                      
           call look(tab01s,taxinc,5,n,statax,aif(law),0.0d0,rt,d)           
         else if(mst.eq.4.or.mst.eq.7) then                                     
           call look(tab01h,taxinc,5,n,statax,aif(law),0.0d0,rt,d)           
         else                                                                   
         if(mst.eq.2.or.mst.eq.5)
     &     call look(tab01m,taxinc,5,n,statax,aif(law),0.0d0,rt,d)           
          if(mst.eq.3.or.mst.eq.6) then                                         
            taxy = taxinc*2                                                            
            call look(tab01m,taxy,5,n,stax,aif(law),0.0d0,rt,d)              
            statax = stax/2                                                            
          endif                                                                        
         endif                                                                  
        else if(law.ge.2009.and.law.le.2010) then                               
c 2009-10                                                                       
         if(law.eq.2009) then                                                   
            do 2009 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab09(1,i) = tab09s(i)                                          
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab09(1,i) = tab09h(i)                                          
              else                                                              
                tab09(1,i) = tab09m(i)/sep                                      
              endif                                                             
2009        continue                                                            
         else if(law.eq.2010) then                                              
            do 2010 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab09(1,i) = tab10s(i)                                          
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab09(1,i) = tab10h(i)                                          
              else                                                              
                tab09(1,i) = tab10m(i)/sep                                      
              endif                                                             
2010        continue                                                            
         endif                                                                  
         call look(tab09,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                 
         if(usetab) tabletax=ndtable(tab09,taxinc,law,mst)
        else if(law.ge.2011.and.law.le.2012) then                               
c 2011-2                                                                        
         if(law.eq.2011) then                                                   
            do 2011 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab11(1,i) = tab11s(i)                                          
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab11(1,i) = tab11h(i)                                          
              else                                                              
                tab11(1,i) = tab11m(i)/sep                                      
              endif                                                             
2011        continue                                                            
         else if(law.eq.2012) then                                              
            do 2012 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab11(1,i) = tab12s(i)
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab11(1,i) = tab12h(i)                                          
              else                                                              
                tab11(1,i) = tab12m(i)/sep                                      
              endif                                                             
2012        continue                                                            
         endif                                                                  
         call look(tab11,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                 
         if(usetab) tabletax=ndtable(tab11,taxinc,law,mst)
       else if(law.ge.2013.and.law.le.2014) then                                
c 2013-4                                                                        
         if(law.eq.2013) then                                                   
            do 2013 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab13(1,i) = tab13s(i)                                          
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab13(1,i) = tab13h(i)                                          
              else                                                              
                tab13(1,i) = tab13m(i)/sep                                      
              endif                                                             
2013        continue                                                            
         else if(law.eq.2014) then                                              
            do 2014 i=1,4                                                       
              if(mst.eq.1) then                                                 
                tab13(1,i) = tab14s(i)                                          
              else if(mst.eq.4.or.mst.eq.7) then                                
                tab13(1,i) = tab14h(i)                                          
              else                                                              
                tab13(1,i) = tab14m(i)/sep                                      
              endif                                                             
2014        continue                                                            
         endif                                                                  
         call look(tab13,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                 
         if(usetab) tabletax=ndtable(tab13,taxinc,law,mst)
        else if(in(law,2015,2022)) then                                               
c 2015-2022
            do 2015 i=1,4
              if(mst.eq.1) then
                tab15(1,i) = tab15t(i,1,law)
              else if(mst.eq.4.or.mst.eq.7) then
                tab15(1,i) = tab15t(i,2,law)
              else
                tab15(1,i) = tab15t(i,3,law)/sep
              endif
2015        continue
            call look(tab15,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)
            if(usetab) tabletax=ndtable(tab15,taxinc,law,mst)
         elseif(law.ge.2023) then 
            m=mst
            if(mst.gt.4)m=1
            if(mst.eq.5)m=2
            if(sep.eq.2) m=3
            tab23(1,1:2)=br23(:,m,law)
            call look(tab23,taxinc,3,n,statax,1d0,0d0,rt,d)
            if(usetab) tabletax=ndtable(tab23,taxinc,law,mst)
        endif
      endif
c Keep look's rate at actual income and its schedule tax for
c line 10 of the marriage penalty worksheet (ND-1 p. 14).
      schedtax=statax
      if(usetab) statax=tabletax
      taxbc=statax
      credit = 0                                                                
c 1987 Session Laws ch. 696 (HB 1686). The surtax is part of the tax
c on both forms, before the credit and its limit of 40% of the tax.
      if(surtax) then
        statax=1.1d0*statax
        taxbc=statax
      endif
c  Contribution Credit                      
      contcr = 0.                                                               
c  credit is actually allowed only against educational contributions;           
c  I am assuming rational citizens, if they choose to contribute,               
c  they will see it is profitable to give to education.                         
      if(law.le.1999) then                                                      
        contcr = min(.5*(d(58)+d(59)+d(60)),.4*statax)                 
        if(law.le.1980)contcr = min(contcr,100.0d0)                             
        if(law.ge.1981)contcr = min(contcr,250.0d0)                             
c The input doesn't say who got a gift. In 2019 at most 1,250 returns
c claimed the credits, and 15,180 itemizers alone had gifts. Someone
c with the standard deduction gets none, whatever option 51 says,
c unless option 21 names another year (older).
        if(law.ge.1987.and.c(26).le.0d0.and..not.older) contcr=0d0
c TAXSIM ends the credit with 1999, also with option 21 at 1987.
        if(lawyr.ge.2000.and..not.older) contcr=0d0
c tcalc leaves the credit out where it compares the two deductions.
        if(nogift) contcr=0d0
      endif                                                                     
      statax = max(0.0d0,statax-contcr-(d(38)/3.5))
      credit = credit + contcr + (d(38)/3.5)                                
c alternate tax calculation  Form 37-S (Short form) 1981-2000                   
c The majority of taxpayers will benefit by using Form 37-S                     
      if(law.ge.1981.and.law.le.2000) then                                      
c Form 37-S includes the alternative minimum tax. The federal
c add-on minimum tax, c(63), ended after 1982.
        fedtax = c(52)+c(70)
        if(law.le.1982) fedtax = fedtax+c(63)
        tax2 = alt(law)*fedtax
        if(surtax) tax2=1.1d0*tax2
        if(tax2.lt.statax) then                                                 
          statax = tax2
          taxbc=statax                                                         
c The change in that federal tax for another cent of wages
          call wagegrid(d,fedby,3,step)
          shares=fedby(52,:)+fedby(70,:)
          if(law.le.1982) shares=shares+fedby(63,:)
          rt=alt(law)*(100d0*sharerate(shares,step))/100d0
        endif    
        if(surtax) rt=1.1d0*rt
c "Energy Cost Relief Credit" up to a maximum of r100 only                      
c  in 1981 and 1982                                                             
        costcr = 0.                                                             
        if(law.eq.1981.or.law.eq.1982) costcr=twn(statax,0.0d0,100.0d0)         
        statax = max(0.0d0,statax - costcr)                                     
        credit = credit + costcr                                                
      endif  
c 2007 + Marriage Credit -- non-refundable.                                     
      do 1000 i=1,4
c Single tax rate schedule
        if(law.eq.2009) tab09(1,i) = tab09s(i)
        if(law.eq.2010) tab09(1,i) = tab10s(i)
        if(law.eq.2011) tab11(1,i) = tab11s(i)
        if(law.eq.2012) tab11(1,i) = tab12s(i)
        if(law.eq.2013) tab13(1,i) = tab13s(i)
        if(law.eq.2014) tab13(1,i) = tab14s(i)
        if(in(law,2015,2022)) then 
          tab15(1,i) = tab15t(i,2,law)
          tab15s(1,i)=tab15t(i,1,law)
          tab15s(2,i)=tab15(2,i)
        endif
1000    continue
c tax3 tax on single sched for lessor earner less stdded line7
c taxin4 all other income  line8
c tax4  tax on taxin4 on single sched line 9
c schedtax is the joint schedule tax on line 10
      pension=d(20)+d(72)
      if(law.ge.2007.and.mst.eq.2) then
          iomit=int(extnd(49))
          if(law.ge.2021) then
             if(iomit.eq.20) pension=d(72)
             if(iomit.eq.72) pension=d(20)
          endif
          call penalloc(d,pension,55,pent,pens)
          tqual=c(205)+pent
          squal=c(206)+pens
          testti=taxinc
          testq=min(tqual,squal)
c ND-1 marriage worksheet, NDCC 57-38-01.28(4)(a).
          business=any(iomit.eq.[17,211,212,214,215,216])
          if(law.ge.2021.or.business) then
             pay=d
             pc(209:210)=c(209:210)
c Match nlaw: 17 removes both shares, 216 only the spouse's.
c Keep the return's Schedule SE deduction for each spouse.
             if(business) then
                if(iomit.eq.216) pay(17)=pay(17)-pay(216)
                if(iomit.eq.17) pay(216)=0d0
                pay(iomit)=0d0
             elseif(any(iomit.eq.[11,85,86])) then
                pay(iomit)=0d0
                if(iomit.eq.11) pay(85:86)=0d0
                pay(11)=pay(85)+pay(86)
c Recompute each wage cap without changing the FICA rate probe.
                saveoas=foasdi
                savehi=femtx
                call sstax(pay,pc,int(d(101)))
                foasdi=saveoas
                femtx=savehi
             endif
c Schedule SE line 3 less Schedule 1 line 15, losses in full.
             tnet=pay(17)-pay(216)+pay(211)+pay(212)
             snet=pay(216)+pay(214)+pay(215)
             thalf=.5d0*pc(209)
             shalf=.5d0*pc(210)
             if(in(int(d(101)),2011,2012)) then
                thalf=c(251)
                shalf=c(252)
             endif
             tqual=max(0d0,pay(85))+pent+tnet-thalf
             squal=max(0d0,pay(86))+pens+snet-shalf
             testq=wcent(min(tqual,squal),d)
             testti=wcent(taxinc,d)
          endif
          emin=min(tqual,squal)
          if(testti.gt.timax(law).and.testq.gt.earmax(law)) then
             taxin3=max(0d0,emin-ded(law))
             if(law.le.2008)                                                    
     &  call look(tab01s,taxin3,5,n,tax3,aif(law),0.0d0,rt3,d)               
             if(law.eq.2009.or.law.eq.2010)                                     
     &  call look(tab09,taxin3,5,n,tax3,1.0d0,0.0d0,rt3,d)                   
             if(law.eq.2011.or.law.eq.2012)                                     
     &  call look(tab11,taxin3,5,n,tax3,1.0d0,0.0d0,rt3,d)                   
             if(law.eq.2013.or.law.eq.2014)                                     
     &  call look(tab13,taxin3,5,n,tax3,1.0d0,0.0d0,rt3,d)                   
             if(in(law,2015,2022))                                                    
     &  call look(tab15s,taxin3,5,n,tax3,1.0d0,0.0d0,rt3,d)
             if(law.ge.2023) then
c ND-1 marriage penalty credit lines 7 and 9 both use single rates.
                tab23(1,1:2)=br23(:,1,law)
                call look(tab23,taxin3,3,n,tax3,1d0,0d0,rt3,d)
             endif
             taxin4 = max(taxinc-taxin3,0.0d0) 
             if(law.le.2008)                                                    
     &  call look(tab01s,taxin4,5,n,tax4,aif(law),0.0d0,rt4,d)               
             if(law.eq.2009.or.law.eq.2010)                                     
     &  call look(tab09,taxin4,5,n,tax4,1.0d0,0.0d0,rt4,d)                   
             if(law.eq.2011.or.law.eq.2012)                                     
     &  call look(tab11,taxin4,5,n,tax4,1.0d0,0.0d0,rt4,d)                   
             if(law.eq.2013.or.law.eq.2014)                                     
     &  call look(tab13,taxin4,5,n,tax4,1.0d0,0.0d0,rt4,d)                   
             if(in(law,2015,2022))                                                    
     &  call look(tab15s,taxin4,5,n,tax4,1.0d0,0.0d0,rt4,d)
             if(law.ge.2023)
     &  call look(tab23,taxin4,3,n,tax4,1d0,0d0,rt4,d)
             crdmar = max(0.0d0,schedtax-tax3-tax4)
             crdmar = min(crmax(law),crdmar)                                    
             credit = credit + crdmar
             statax = max(0.0d0,statax - crdmar)
          endif                                                                 
      endif

c 2021-22 not refundable tax relief income tax credit for ND residents          
      if(law.eq.2021.or.law.eq.2022) then
        gcred = 350.d0*txp
        statax = max(0.0d0,statax - gcred)
        credit = credit + gcred
      endif
      return                                                                    
      end                                                                       

c NDCC 57-38-30.3 and 57-38-75. ND-1 tax tables below $100,000.
      double precision function ndtable(tab,y,law,mst)
      implicit double precision (a-h,o-z)
      double precision mid
      dimension tab(2,*)
c At least the lower bound, less than the upper. From 2023
c the tables omit or combine the initial zero rows.
      if(y.lt.5d0) then
         ndtable=0d0
         return
      else if(y.lt.15d0) then
         mid=10
      else if(y.lt.25d0) then
         mid=20
      else if(y.lt.3000d0) then
         mid=25*int(y/25d0)+12.5d0
      else
         mid=50*int(y/50d0)+25
      endif
c Work in basis points to keep half-cent and half-dollar ties
c exact. The schedule base at the last limit is printed in cents.
      base=0d0
      lower=0
      i=1
      do while(mid.gt.tab(1,i))
         base=base+(tab(1,i)-lower)*nint(100d0*tab(2,i))
         lower=int(tab(1,i))
         i=i+1
      enddo
      tax=100d0*dnint(base/100d0)+(mid-lower)*nint(100d0*tab(2,i))
c 2001-02 print cents. The first whole-dollar table (2003)
c rounds cents first. Later tables round directly to dollars.
      if(law.le.2003) tax=100d0*dnint(tax/100d0)
      ndtable=dnint(tax/10000d0)
      if(law.le.2002) ndtable=tax/10000d0
c Isolated printed cells (2002 pp. 24-25, 2005 p. 21,
c 2014 p. 27 and 2017 p. 26) differ from the midpoint formula.
      if(law.eq.2002.and.(mst.eq.4.or.mst.eq.7)) then
         if(mid.eq.58325) ndtable=1604.57d0
         if(mid.eq.66775) ndtable=1935.09d0
      endif
      if(law.eq.2005.and.(mst.eq.3.or.mst.eq.6).and.
     &   mid.eq.29025) ndtable=866d0
      if(law.eq.2014.and.mst.eq.1.and.mid.eq.59875) ndtable=971d0
      if(law.eq.2017.and.(mst.eq.4.or.mst.eq.7).and.
     &   mid.eq.50775) ndtable=558d0
      end
